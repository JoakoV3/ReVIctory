# Perfil de CPU en zona densa (diag-stats, 2026-12-05 03:20)

Corrida `diag-stats` (`play-1796451464.log`): build `e6c8218`, caché de
pipelines caliente (4 recompiladas), `threads=max` (12 thin / 6 wide),
`VICTORY_STATS_LOG=1`. Perfil WPR de 60 s en zona densa
(`C:\Games\victory-prof\diag-stats-20261205-032054.etl`), analizado con
[`tools/etlprof`](../../tools/etlprof/README.md).

## 1. La CPU está saturada

Durante los 92 s de juego denso `victory.exe` usó **10,5 de 12 hilos lógicos**
sin pausa (Ryzen 5 7500X3D: 6 núcleos físicos). Cualquier ahorro de CPU se
traduce en FPS; agregar hilos no.

| Dónde | % del proceso |
|---|---:|
| Código del juego recompilado (`victory-image-*.dll`) | 27 |
| Traducción de listas (`thin`; casi todo `draw::State::tables`) | 20–23 |
| Kernel (`ntoskrnl`; ~40% de eso es el propio perfilado) | 14 |
| Driver AMD en modo usuario + D3D12 | ~8 |
| Descompresión (zlib/bcpack) + audio (Opus/XMA) | ~6 |

Ningún hilo pasa de ~50% de un núcleo: hilo principal del juego ~48%, cada
hilo thin ~25–29%, el lane ~27%.

## 2. Las listas esperan un hilo libre

Estadísticas del motor a mitad de la corrida (por frame):

- Listas enviadas antes de traducirse: 114, con 1.993 ms de demora sumada;
  **1.857 ms de eso esperando un hilo thin libre**. No es lentitud de una
  lista: los hilos thin compiten por CPU con los del juego.
- El lane esperó **12,2 ms** listas sin traducir y 10,2 ms al juego.
- Locks en los hilos thin: mapa de buffers del juego 6,6 ms, slots 4,7 ms,
  cola de texturas 2,4 ms.
- Memo por draw: entradas de tabla 85% (141.856 de 167.635), argumentos raíz
  solo **21%** (7.473 de 35.397).
- Copias de ventanas de memoria del juego: 62 MB, 22,5 ms (suma de hilos); es
  memoria del page pool (sección `SEC_RESERVE`), que `VICTORY_INPLACE` no puede
  abrir (limitación documentada en `inplace.rs`).

## 3. Kernel y cambios de contexto

- 68.500 cambios de contexto/s. Motivos: `WrYieldExecution` 27.900/s,
  interrupciones 17.500/s, `WrAlertByThreadId` 11.600/s, `UserRequest` 9.100/s.
- **93% de los yields son del motor**: `watch::Claims::wait_for` (gira con
  `yield_now` esperando el `VirtualProtect` de otro hilo sobre el mismo bloque),
  llamado desde `open_faulted` (74%) y `open_range_shared` (19%). Lo sufren los
  hilos del juego cuando escriben en páginas vigiladas.
- Coste en CPU medido de todo `watch::` = 2,6% del proceso (`wait_for` 0,3%): el
  yield cede a trabajo útil. Lo que cuesta es **latencia** de los hilos del
  juego y ~0,06–0,08 núcleos de cambios de contexto.
- El resto del kernel: `Sleep` (`KeDelayExecutionThread`) y mapeos
  (`NtMapViewOfSection`), además del coste del perfilado.

## Conclusiones

1. No hay un desperdicio grande escondido: la CPU la consumen el juego y la
   traducción de listas.
2. Palancas reales, por impacto esperado:
   - **Menos draws** (LOD/cull): baja el trabajo de thin y de prep a la vez.
   - **Coste por draw en `State::tables`**: el código ya tiene varias capas de
     memo; quedan mejoras de pocos %. La memo de argumentos raíz (21%) es el
     hueco más visible.
   - **Latencia del lane**: espera 12 ms/frame listas sin traducir porque los
     hilos thin están ocupados o sin CPU.
3. `threads=max` no empeora (p50 23,4 vs 22,2), pero con la CPU saturada más
   hilos no pueden ayudar mucho.

## Seguimiento: por qué fallan las memos de `State::tables`

- **Argumentos raíz** (21% de aciertos): todo lo que `bind` hace fuera de
  `tables` en driver + D3D12 es 0,32% del proceso y `HostArgs::holds` 0,11%.
  Subir esa tasa no se nota; no se tocó.
- **Entradas de tabla**: corrida `miss-reasons` (`play-1796453078.log`,
  185 líneas de stats con más de 50.000 entradas por frame). Acierta el
  **83%** (107.268 de 128.942 por frame). De los ~21.700 fallos por frame,
  **21.031 (97%) son entradas que la lista ve por primera vez**; el resto:
  epoch de la lista 194, copias cambiadas 397, frame o décima 49.
- La memo es por lista y hay ~114 listas por frame: está en su piso. El
  contador global de copias no es el problema. Bajar más el coste de
  `tables` requiere compartir trabajo entre listas, y `readable` anota
  estados de recursos por lista: es un rediseño, no un ajuste.

## A/B de LOD/cull (quieto en el mismo punto)

Misma partida, ~90 s sin tocar nada, misma vista. Medias de las líneas
`[gpu]` con más de 3.000 draws, sin las dos primeras ni las que compilaban
pipelines.

| Corrida | LOD / small cull | fps | draws | prep ms | thin ms |
|---|---|---:|---:|---:|---:|
| `ab-base` (`play-1796453595`) | 1.0 / 1.0 | 19,8 | 12.466 | 13,2 | 17,4 |
| `ab-pc` (`play-1796453732`) | 0.85 / 1.35 | 20,6 | 12.228 | 13,3 | 16,4 |
| `ab-agresivo` (`play-1796453883`) | 0.5 / 2.5 | **23,0** | **10.098** | 11,3 | **11,0** |

- El preset del launcher (0.85/1.35) casi no cambia nada: −2% de draws.
- 0.5/2.5: −19% de draws, **+16% fps**, `thin` −37%. Es la palanca más grande
  medida hasta ahora; el coste es visual (modelos detallados hasta 525 m en vez
  de 1.000 m, objetos chicos que desaparecen antes).
- **Adoptada**: el usuario vio la agresiva aceptable. Desde 2026-12-05 va en
  `extra=` de `launcher.txt` (respaldo `launcher.txt.bak-before-lodcull`) y en
  `test-run.ps1`: las corridas desde entonces no son comparables 1:1 con las
  anteriores (tienen ~19% menos draws).
- Ojo: base y pc corrieron con la ventana sin foco (`focused=false`), la
  agresiva con foco. No debería cambiar el coste de CPU, pero no es idéntico.

## Incidente: gráficos rotos al lanzar como administrador

Un `victory.exe` elevado no encuentra la caché de shaders del driver de AMD:
recompiló 906 pipelines (486 s) y descartó draws (520 + 1.141 indirectos por
frame). Las recompilaciones desalojaron entradas de la caché normal y la
siguiente corrida sin elevar también se vio rota (2.417 pipelines en cola).
Se arregló con `.\warm-used-after-exit.ps1 -GamePid 0 -WaitMinutes 1 -Again`
(`warm --used --again`). `tools/profile-run.ps1` ahora se niega a perfilar un
juego elevado.
