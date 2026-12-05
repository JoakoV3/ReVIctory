# Fix: conservar la capacidad de `MirrorCache`/`ListViews` al vaciarlos

Commit: **`e6c8218`** — `gpu: keep the view mirror caches' room when begun anew`

## Síntoma y perfil

Perfil ETW de una sesión de mundo abierto (215,8 s, 1,87 M muestras;
`victory.exe`: 1,57 M muestras, 7,29 núcleos ocupados):

- Los 9 hilos `victory_gpu::list::thin` sumaban **~2,2 núcleos**. No estaban
  saturados: el cuello es la **latencia de cada lista**, no la cantidad de
  hilos. Por eso subir `THIN_THREADS` o `THIN_SPLIT_PARTS` no movía la aguja.
- `list::thin::Recording::run` (todos los hilos thin): **32,7%** del proceso.
- `draw::State::tables`: **22,2%** del proceso (~68–75% de thin).
- Dentro de `State::tables` (inclusivo):
  - `HostHeap::mirror_inner`: **8,48%**
  - `HostHeap::make_twinned`: **4,05%**
  - `draw::readable`: **3,76%**
  - `HostHeap::mirror_inner_locked`: **3,15%**
  - `draw::table_entry`: **2,45%**
  - `recomp_bind_gfx_descriptor_tables_alt`: **0,90%**
- `hashbrown::RawTable::reserve_rehash` del `HashMap` de `MirrorCache`:
  **0,83%** (el 1,4% citado incluye page faults del kernel).

Las líneas más calientes de `State::tables` en el perfil:

| Línea | % exclusivo | Qué hay |
|---|---:|---|
| `draw.rs:6013` | 1,16% | llamada a `table_entry` |
| `draw.rs:6199` | 1,08% | `host.make_listed` |
| `draw.rs:6077` | 0,30% | `table_key` |
| `draw.rs:5943` | 0,29% | `constants_in_place` |
| `draw.rs:6201` | 0,21% | `listed_ready` |

## Causa

`MirrorCache.made` es un `HashMap` por hilo con hasta `SLOTS = 65.536`
entradas. Al reiniciarse (cambio de `MIRROR_ROUND`, caché llena o
`FRAMES = 240`), el código hacía:

```rust
let old = std::mem::take(&mut cache.made);
crate::host::later(move || drop(old));
```

`mem::take` deja el mapa con **capacidad 0**. Al volver a llenarse, el mapa
crecía y rehasheaba una docena de veces, con page faults de las tablas nuevas,
todo en el hilo thin y en el camino crítico de la lista.

`ListViews.made` (8.192 slots, por grabación) tenía el mismo patrón en el
camino de "caché llena".

## Arreglo

Nuevo método en ambos tipos:

```rust
pub(super) fn begin_anew(&mut self) {
    if self.made.is_empty() {
        return;
    }
    let mut old = Vec::with_capacity(self.made.len());
    old.extend(self.made.drain().map(|(_, entry)| entry));
    crate::host::later(move || drop(old));
}
```

- `HashMap::drain` vacía el mapa pero **conserva su capacidad**, así que no
  hay que rehashear ni hacer page faults de tablas nuevas.
- Las entradas se mueven a un `Vec` (una sola asignación, con
  `with_capacity`) y se liberan en el hilo de `later`, fuera del hilo thin,
  igual que antes.
- Con `VICTORY_LATER=0` se liberan en el hilo actual, como antes.

### Sitios corregidos (6)

`MirrorCache`:

1. `descriptor/host.rs` — cambio de `round` en el camino de submissions.
2. `descriptor/host.rs` — caché llena o `FRAMES` en el camino de submissions.
3. `descriptor/host.rs` — cambio de `round` en `mirror_cached_buffer_fill`
   (el quinto reset, que faltaba en la primera versión del arreglo).
4. `descriptor/host/templates.rs` — `made_view_with`, cambio de `round`.
5. `descriptor/host/templates.rs` — `made_view_with`, caché llena o `FRAMES`.

`ListViews`:

6. `descriptor/host.rs` — camino de "caché llena"
   (`views.begin_anew()`).

`ListViews::clear()` ya usaba `self.made.clear()`, que conserva la capacidad;
se dejó igual porque suelta las entradas en el hilo actual y es el camino de
cambio de grabación.

## Impacto esperado

- Elimina el `reserve_rehash` y los page faults de las tablas: ~1% del proceso,
  concentrado en picos. **No** es la solución del muro de 20 fps.
- Debería suavizar los picos de `thin` cuando la caché se llena, no cambiar el
  FPS medio de forma apreciable.

## Cómo verificarlo

1. Compilar: `cargo build --release -p victory`.
2. Correr una sesión con la caché de pipelines caliente y registrar el log:
   `.\tools\record-run.ps1 -Log ... -Label mirrorcache -Notes "fix e6c8218"`.
3. Comparar `pipe=0` contra `integracion-warm` (`prep/draw`, `thin/draw`,
   p50/p10 y peores frames).
4. Opcional: repetir el perfil ETW y comprobar que
   `RawTable::reserve_rehash` del `HashMap` de `MirrorCache` desaparece.

## Resultado en juego (2026-12-05 02:32, 7 min)

Corrida `mirrorcache` con `e6c8218`, caché de pipelines caliente:

- FPS p50 22,2 (22,5 en frames limpios), p10 17,9.
- `prep/draw` 1,50 µs y `thin/draw` 1,55 µs en frames limpios (sin hitches).
- 8 pipelines frescas (22,9 s en total, la más larga 6,7 s).
- **1 hitch ≥100 ms**: 743 ms a las 02:33:41, con 2.356 first binds, 64
  shaders, 2 Bink movies y streaming en los 5 s previos. No es el reset de
  `MirrorCache`; es una transición/carga.
- 2 hitches de ~60 ms a las 02:36:10/15, con ráfagas de streaming
  (`longest_request` 237–265 ms).

Conclusión: no hay regresión y el coste estable mejoró un poco, pero **los
lagazos que quedan son de carga/transición**. El siguiente paso es `WARM ALL`
(o warm tras visitar esas zonas) y tuning de DirectStorage, no tocar más
`MirrorCache`.

## Próximos pasos

- Si el `drain` en el hilo thin se nota (la caché se llena cada ~14 frames con
  4.500 vistas/frame), cambiar a un **pool de mapas vacíos con capacidad**:
  `mem::replace` O(1) en thin y limpieza del mapa viejo en `later`.
- Atacar `State::tables`/`mirror_inner` (22% del proceso): copiar rangos
  contiguos de descriptores en bloque, memoizar `readable` por vista/epoch,
  evitar el `Vec<u32>` de `selected` por grupo y cachear `table_key` en tablas
  grandes.
