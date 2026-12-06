# ReVIctory — Contexto de traspaso (2026-12-05)

## 1. Objetivo

Hacer que **un juego (build de consola Xbox Series X) + ReVIctory** corra lo más fluido posible en:

- **GPU:** AMD RX 6800 (RDNA2, 16 GB)
- **CPU:** Ryzen 5 7500X3D (12 hilos lógicos)
- **RAM:** 32 GB DDR5
- **Juego:** el ejecutable configurado en `%LOCALAPPDATA%\revictory\launcher.txt` (campo `exe=`)
- **Salida:** 1440p nativa, borderless, tope 30 fps
- **Calidad:** preset High del juego, FSR off, AF 16x, motion blur/sharpening off, `pc_quality=0`

El problema original: **lag severo en mundo abierto** aunque se baje la calidad. Ya se demostró que es **CPU-bound**, no GPU-bound.

---

## 2. Repo, fork y build

- **Repo local:** `C:\Games\ReVIctory-Src`
- **Upstream:** https://github.com/ReTerryDavis/ReVIctory
- **Fork:** https://github.com/JoakoV3/ReVIctory
- **Rama local:** `integration`, trackeando `fork/integration`
- **HEAD:** `2bf5ad7 perf: pin the bench route, redo PGO on the synced tree; review larp-amd`
- **Fork ya pusheado:** `2bf5ad7` (sync a `origin/main` `dff5d31` + #175/#190/#173/#198)
- **Exe:** `C:\Games\ReVIctory-Src\target\release\victory.exe` (114.404.352 B, PGO con perfil de ruta fija; backups `victory.pgo2a.exe`, `victory.batch1.exe`, `victory.sync.exe`)

### Build

```powershell
cd C:\Games\ReVIctory-Src
cargo check --workspace
cargo build --release -p victory
```

Compila OK. Warnings inofensivos:

- `PINK` y `B` sin usar en `crates/victory-gpu/src/overlay/keyhint.rs`
- `mismatch_note` sin usar en `apps/victory/src/launcher/agility.rs`

No se corrieron tests unitarios después del merge; solo `cargo check --workspace` y build release.

---

## 3. PRs mergeados en `integration`

| PR | Qué aporta |
|---|---|
| #52 | Lista de comparación RDNA2 en su propio `ExecuteCommandLists` |
| #74 | Heap de streaming de Series S en Series X (`VICTORY_TILE_HEAP_MB`) |
| #49 | Interfaz escalada por tamaño raíz por debajo de 4K |
| #42 | `VICTORY_THIN_ORDER` (orden de listas de culling; ON por defecto) |
| #67 | `VICTORY_LOOPS_WAVE` para shaders compute (opt-in, default off) |
| #76 | **AMD Anti-Lag 2.0** (latencia, no FPS) |
| #79 | Plano de UI 4K separado a 1080p |
| #82 | Controles de luz interior de Darner (opt-in, default off) |
| #83 | Aire/vidrio de ventanas acotado (`VICTORY_AMBIENT_WINDOW_AIR`, ON por defecto) |
| #75 | Exportar/importar partidas desde el cajón F1 |
| #73 | Discord Rich Presence |
| #57 | Leyenda de controles in-game |
| #40 | i18n (inglés/chino) en launcher y menús |

### PR excluido

- **#80 (ray tracing por hardware):** ~14.000 líneas, detrás de `VICTORY_HW_RT=1`, RT apagado en este setup y no ataca el cuello de botella (prep de CPU). Se puede integrar en una rama aparte si se quiere experimentar.

---

## 4. Conflictos resueltos (importante si se vuelve a mergear)

### #42 (`VICTORY_THIN_ORDER`) + `THIN_SPLIT`

En `crates/victory-gpu/src/list/thin.rs`:

- `Front::hand_over` calcula `marks` (orden) y `number` (`older::handed()`) y los empuja junto al chunk **en el target final** (puede ser un hijo de split).
- `Recording::run` hace la espera de orden antes de sacar el chunk, y luego saca `marks`/`numbers` junto con el chunk.
- `Recording::split` ahora mueve también `marks` y `numbers` con `split_off(from)`; sin esto se desincronizaban.
- `Front::close` conserva el fast-path de listas vacías y además pone `self.closing = true`.

### #79 + #49

En `crates/victory-loader/src/resolution.rs`:

- Si `split_ui` está activo, **no** se aplica `root_scale` de #49.
- `map_cursor_ui_transform` se aplica con `!map_own_interface && !split_ui`.

### #40 (i18n) + main

- `live::Entry` ahora usa `label_id`/`description_id`. Se convirtieron las entradas nuevas de main (`THIN_SPLIT_CHECK`, `THIN_SPLIT`, `AMBIENT_WINDOW_AIR`) y se añadieron sus claves i18n.
- `title_cheats.rs`: se conservaron los comentarios `// SAFETY` de main y se adoptó `Message`/claves de #40.
- `title_stream.rs`: se restauró `mean(self.retiring)` que faltaba en el `message_format!`.
- `launcher/window.rs`: `status(window, format!(...))` (String), no `&format!` (Message no implementa `From<&String>`).
- `WIDGETS` pasó a 58 entradas (se añadió el selector de idioma de #40).
- Claves i18n añadidas en `en` y `zh-CN` para: Anti-Lag 2.0, Button prompts, Clear caches, Check updates, perfil FSR Native, Thin split/check, ambient window air, overlay native AA / quit / restart.

---

## 5. Configuración actual del launcher

`%LOCALAPPDATA%\revictory\launcher.txt`:

```
exe=<ruta del ejecutable del juego, configurada en el launcher>
dlss=0
framegen_3=0
dlss_fg=0
output=native
ultrawide=0
series_s=0
borderless=1
ray_tracing=0
pc_quality=0
amd_antilag2=0
fast=1
stream=1
soft=1
gpu_opt=1
nvidia=0
adapter=
inplace=1
threads=auto
log=1
skip_intro=1
prepare=1
prompts=
save_profile=
extra=VICTORY_THIN_SPLIT=1; VICTORY_PLANE_NOW=0; VICTORY_LOD_SCALE=0.5; VICTORY_SMALL_CULL=2.5
```

- `threads=auto` en 12 lógicos = **9 thin / 4 wide**. Adoptado tras el A/B
  quieto: 9/4 **23,0 fps**, 12/6 22,1, 6/3 21,1. Respaldo:
  `launcher.txt.bak-before-threads-auto`.
- **LOD 0.5 + small cull 2.5** adoptados (+16% fps vs 1.0/1.0, −19% draws).
  Respaldo: `launcher.txt.bak-before-lodcull`.
- `prepare=1`: auto-warm antes de jugar. `skip_intro=1`.
- `threads=max` = 12 thin / 6 wide (probado, no adoptado).
- **No editar `launcher.txt` con el launcher abierto**: lo reescribe al cerrar.

### Saves

`C:\Users\joaco\AppData\Local\revictory\data\7952987A\saves` (perfil `Default`). No tocar.

---

## 6. Hallazgos de rendimiento

### Diagnóstico base

- GPU a **0,1–0,4 ms** por frame: no es el límite.
- Coste escala con **cantidad de draws**, no con preset gráfico.
- Coste dominante: `prep` (preparación de submissions en CPU) + `thin` (espera del hilo principal a la traducción de listas).
- A ~8k draws: `prep + thin ≈ 20–24 ms`; a 10k+: ~28–35 ms.

### Números de referencia

| Log | Contexto | Resultado |
|---|---|---|
| `play-1796440836.log` | main + PR52, caché caliente | p50 **24,2 fps**, draws 5.903, `prep` 1,94 µs/draw, `thin` 1,38 µs/draw |
| `play-1796445046.log` | primer run build integrado, caché de pipelines FRÍA | p50 21,3 fps; 4.988 first binds; ventanas sin compilar: **24,9 fps**, `thin` 1,43 µs/draw; pico malo 1,1 fps / 414 ms thin al entrar al mundo |
| `play-1796445919.log` | segundo run, warm aplicado, 5,4 min | p50 20 fps, draws 8.574, `prep` 1,71 µs/draw, `thin` 1,41 µs/draw; 4.206 pipelines desde caché del driver, 10 compiladas frescas (una de 4,7 s) |
| `play-1796448733.log` | fix `e6c8218`, 7 min | p50 22,2 (22,5 limpio), `prep` 1,50 µs/draw, `thin` 1,55 µs/draw limpio; 1 hitch de 743 ms en transición, 8 pipelines frescas |

### Conclusión clave

- **No hay regresión** por el build integrado: `prep`/draw incluso bajó (1,71–1,86 vs 1,94) y `thin`/draw está igual (1,41 vs 1,38).
- El primer run tras recompilar paga **recompilación de ~5.000 pipelines** porque cambia la huella de caché. Se resolvió con warm.
- `VICTORY_THIN_ORDER` **no** está costando: en ventanas sin compilaciones el rendimiento es igual/mejor.
- El muro real sigue siendo CPU en zonas densas: 16–21 fps a 10k+ draws.
- **Los lagazos que quedan son transiciones/carga**, no el coste estable: el pico de 743 ms tuvo 2.356 first binds, 64 shaders, 2 Bink movies y streaming en los 5 s previos. Los otros (~60 ms) coincidieron con ráfagas de streaming. `WARM ALL`/warm tras visitar esas zonas y el tuning de DirectStorage son la palanca, no `MirrorCache`.

### Warm de pipelines

- Script: `warm-used-after-exit.ps1` (o botón **WARM USED** del launcher).
- Último warm: huella `bbfebf452ea1158a/kept`; 5.223 ya hechas, 113 añadidas (112 desde caché del driver, 1 compilada), 0 malas.
- El log de gameplay muestra `pipe=0 making` cuando está caliente.

### Arreglo de `MirrorCache` (commit `e6c8218`)

Perfil ETW de 215,8 s: los 9 hilos thin suman ~2,2 núcleos (no saturados), y
`State::tables` es ~22% del proceso (~75% de thin). `MirrorCache.made` se
vaciaba con `mem::take`, dejando capacidad 0 y provocando una docena de
rehashes/page faults por reset (~1% del proceso, en picos).

El arreglo usa `begin_anew()` con `HashMap::drain` + `Vec::with_capacity` y
libera las entradas viejas en `later`, conservando la capacidad. Se corrigieron
**6 sitios**: 5 de `MirrorCache` y 1 de `ListViews` (el quinto reset de
`MirrorCache` y el de `ListViews` faltaban en la primera versión).

Detalle completo: [`docs/performance/mirror-cache-fix.md`](docs/performance/mirror-cache-fix.md).

### Diario de rendimiento

- [`docs/performance/README.md`](docs/performance/README.md) — metodología,
  métricas y conclusiones.
- [`docs/performance/runs.csv`](docs/performance/runs.csv) — todas las
  corridas, una fila por log.
- [`docs/performance/runs.md`](docs/performance/runs.md) — detalle y peores
  frames por corrida.
- `tools/record-run.ps1` — registra un `play-*.log` nuevo en el diario.

---

## 7. Herramientas creadas

En `C:\Games\ReVIctory-Src`:

- **`test-run.ps1`** — lanza el juego con el mismo entorno que el launcher más overrides, sin tocar `launcher.txt`.
  ```powershell
  .\test-run.ps1 -Name split8 -Set 'VICTORY_THIN_SPLIT_PARTS=8'
  .\test-run.ps1 -Name order0 -Set 'VICTORY_THIN_ORDER=0'
  .\test-run.ps1 -Name lod -Set 'VICTORY_LOD_SCALE=0.9','VICTORY_SMALL_CULL=1.15'
  .\test-run.ps1 -Name threadsmax -Set 'VICTORY_THIN_THREADS=12','VICTORY_WIDE_THREADS=6'
  ```
  Genera `play-<epoch>.log` y `test-<name>-<epoch>.txt` en `%LOCALAPPDATA%\revictory\logs`, y al salir del juego registra la corrida en `docs/performance/`.

- **`analyze-run.ps1`** — resume cualquier log:
  ```powershell
  .\analyze-run.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log"
  ```
  Devuelve p50/p10/mean fps, draws, `prep`/`thin`/`idle`, µs por draw, buckets por draws, peores frames, first binds y estado de pipelines.

- **`warm-used-after-exit.ps1`** — espera a que cierre el juego y hace `warm --used` con el entorno del launcher. Con el juego cerrado:
  ```powershell
  .\warm-used-after-exit.ps1 -GamePid 0 -WaitMinutes 1
  ```

- **`tools/record-run.ps1`** — registra una corrida en
  `docs/performance/runs.csv` y `runs.md`:
  ```powershell
  .\tools\record-run.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log" `
      -Label "order0" -Notes "VICTORY_THIN_ORDER=0; misma ruta; caché caliente"
  ```

- **`tools/compare-runs.ps1`** — compara dos corridas registradas:
  ```powershell
  .\tools\compare-runs.ps1 -A integracion-warm -B mirrorcache
  ```
  Avisa si hay pipelines frescas o draws distintos que invaliden la comparación.

- **`tools/hitch-report.ps1`** — lista los lagazos (frames ≥100 ms) y los
  correlaciona con first binds, shaders, Bink, streaming y VRAM:
  ```powershell
  .\tools\hitch-report.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log"
  ```

- **`tools/vbs-off.ps1` / `vbs-on.ps1` / `vbs-status.ps1`** — apagan,
  revierten y verifican VBS/HVCI. `vbs-off` requiere admin y reinicio; los
  valores originales quedan en `vbs-off-backup.txt`. Detalle:
  [`docs/performance/vbs-off.md`](docs/performance/vbs-off.md).

---

## 8. Estado actual y pruebas pendientes

### Completado

- **Prueba `split8`** (`play-1796446336.log`, 9,2 min):
  `VICTORY_THIN_SPLIT_PARTS=8`. Quedó contaminada por **54 pipelines frescas**
  (222 s de compilación, una de 18 s). No se puede concluir que ayude.
- **Prueba `lodcull`** (`play-1796447000.log`, 4,6 min):
  `VICTORY_LOD_SCALE=0.9` + `VICTORY_SMALL_CULL=1.15`. Sin mejora clara:
  p50 19,0 vs 20,5 y `thin/draw` 1,89 vs 1,36 en la corrida anterior.
- **Warm** tras `split8`: 168 pipelines (166 desde caché del driver, 2 compiladas).
- **Arreglo `MirrorCache`/`ListViews`** commiteado (`e6c8218`) y release
  recompilado (02:24:39).
- **Prueba `mirrorcache`** (`play-1796448733.log`, 7 min) con el fix:
  p50 22,2 (22,5 limpio), `prep/draw` 1,50 µs, `thin/draw` 1,55 µs limpio,
  8 pipelines frescas. **1 lagazo de 743 ms** en una transición (2.356 first
  binds, 64 shaders, 2 Bink, streaming) y 2 de ~60 ms por streaming. No es el
  reset de `MirrorCache`; los lagazos restantes son de carga.
- **VBS/HVCI apagado** (04:24, reinicio 04:25): `HVCI=0`, `VBS=0`,
  `VirtualizationBasedSecurityStatus=0`, `HypervisorPresent=False`. Medido:
  `vbs-off` p50 23,2 y `vbs-off-focus` 23,4 vs 23,3 de `ab-agresivo`, mismo
  `prep/draw`/`thin/draw`; **sin ganancia**. El hitch de 1,7 s fue una
  transición (1.741 first binds + streaming). Revertido con `tools/vbs-on.ps1`;
  **falta reiniciar** para que vuelva a estar activo.
- **Investigación Darner + D3D12 + código**: resumen y plan en
  [`docs/performance/research-2026-12-05.md`](docs/performance/research-2026-12-05.md).
- **Nuevos switches implementados**:
  `VICTORY_TITLE_PRIORITY_MAX` (`crates/victory-hle/src/modules/kernel.rs`) y
  el override `VICTORY_GPU_RO_SKIP=1` en AMD
  (`crates/victory-gpu/src/shadow.rs`). El cap de prioridad se probó en zona
  densa y **empeora** (`prio0` 21,5 y `prio1` 22,0 vs 23,3 sin cap); queda
  default off. `GPU_RO_SKIP` se probó: **0 escrituras recortadas** en la
  escena densa y sin ganancia; queda default off.
- **`VICTORY_CARD_STEPS` es un switch muerto**: no se lee; `stage()` usa
  `VICTORY_RELAY` (on por default). `cardsteps-dense` dio 23,2 fps y
  `prep/draw` 1,18 igual que `ab-agresivo`: los card steps ya estaban activos
  en todas las corridas. No volver a "probarlo".
- **`VICTORY_TEXTURE_STAGE_MS=24` adoptado** (default en `test-run.ps1` y
  `launcher.txt`): `texstage-dense` 24,5 fps p50, 0 hitches, `prep` 8,5 ms;
  la espera máxima por textura bajó 5→2 frames, sin pop-in notorio.
- **`VICTORY_CARD_BUFFERS_MIN_KB=64` adoptado** (default en `test-run.ps1` y
  `launcher.txt`): `cardmin-dense` (quieto 11 min, 105 frames) p50 26,0,
  p10 22,7, 0 hitches; +1,3 fps en buckets emparejados. Costo: `readback`
  ~2 ms/frame; revisar si molesta.
- **`VICTORY_CARD_ALL=1` adoptado** (default en `test-run.ps1` y
  `launcher.txt`): `cardall-dense` +1,4 fps en 4-6k (29,9 vs 28,5) y +0,4 en
  10k+; `thin` cae a la mitad; p10 23,2. VRAM máx 7.270 MB, sin artefactos.
- **`VICTORY_LANE_CORE=1` descartado**: en 4-6k 27,0 fps vs 29,9 de
  `cardall`; reservar un núcleo al lane encarece `thin`. Default off.
- **LOD/cull 0,5/2,5 + TAA off + DOF off adoptado** (default en
  `test-run.ps1` y `launcher.txt`): `visual-taaoff` eliminó el **shimmer** y
  el **parpadeo de vidrios** y subió la calidad percibida, con zonas normales
  fluidas. `VICTORY_TITLE_QUALITY=taa=0`, `VICTORY_DOF=0`. Pendiente: bajones
  al manejar/chocar (re-medir con el caché de efectos ya caliente).
- **PRs de upstream adoptados**: #108 (`VICTORY_COPY_FILTER`), #116 (`upload`
  scan) y #103 (pipeline library por adaptador); #85 (SlotBits) revertido por
  conflicto. `prs-dense` manejando se sintió bien. Ramas propias listas para
  PR: `pr/mirror-cache` y `pr/gpu-ro-skip-amd` (pusheadas al fork).
- **`VICTORY_INPLACE=2` adoptado** (con el fix de #128): `inplace2-dense`
  p50 24,6 vs 23,5, p10 21,8 vs 20,0, `prep/draw` 2,38, `thin/draw` 1,15;
  sin flash de cielo negro. Default `inplace=2`.
- **#107 (`VICTORY_MAPPING_RANGES`) ON por default**: locks de mapeo por rango
  (no uno global) para la contención al streamear. `mapranges-dense` se sintió
  bien, sin artefactos; `=0` restaura el lock global.
- **PGO adoptado localmente** (`-Cprofile-use`): `pgo-dense` p50 26,5 vs 24,6,
  p10 24,8 vs 21,8, `prep/draw` 1,96 vs 2,38. Exe activo 114,3 MB; backup en
  `target\release\victory.pre-pgo.exe`; perfil en `target\pgo-data`. Para
  rehacerlo: ver caveats en `docs/performance/README.md` (#99 en Windows
  necesita cargo a mano, write explícito del perfil y `llvm-profdata` 1.98.1).
- **#134/#133 (AVX-512) revertidos**: el cull espacial AVX-512 dropeó
  geometría (`draws=1271`, `indirect_dropped=1375`) y disparó recompilaciones
  de pipeline. No adoptar en Zen 4 con este build.
- **Sync a `origin/main` `985d218` (59 commits, 2026-12-06)**: nuevos recomps
  quirúrgicos (Wave 2, +20), dual-CCD L3, table writes, dstorage, y ya incluye
  #133/#131/#129/#52/#93/#95/#96/#98/#114/#90/#73/#83/#176/#178/#182/#185/#187.
  Traductor nuevo (`fp=782412e7150451c9`), re-warm de 5812 (used) hecho.
  `sync-dense` p50 28,3 pero con 1564 pipelines frescos (compilación por
  contenido nuevo): pendiente re-medir con todo caliente y decidir WARM ALL.
- **Merge de `origin/main` (23 commits, 2026-12-05)**: trae fixes de fugas
  VRAM/RAM, GPU timestamp profiler, el revert de `thin` y overlays nuevos
  (velocímetro/phone/free-cam). Se tomó de upstream el subsistema
  launcher/overlay/UI; se perdió KeyHint/pad/i18n (cosmético). El traductor
  cambió (`fp=957a3c72932a0eea`), así que **hay que re-warm**
  (`victory.exe warm --used`) antes de medir.
- **Shimmer/vidrios parpadeando = preexistente**, no del merge: con settings
  casi stock (`visual-stock`) se ve igual y rinde peor (27,5 fps). Track
  aparte (TAA a 30 fps o pop-in de LOD); no se persigue con switches de
  memoria.

Todas las corridas están en
[`docs/performance/runs.md`](docs/performance/runs.md) y
[`runs.csv`](docs/performance/runs.csv).

### Pendientes (una variable por vez)

1. `WARM ALL`/`WARM USED` tras visitar la transición; tuning de DirectStorage
   (los lagazos que quedan son de transición, no de steady-state).
2. `VICTORY_JOIN_LISTS=96` (con `JOIN_PARTS>=2`, que el harness ya pone).
3. Código: `TAKE_BLOCKS`, `VIEW_SHAPES`+`FxHasher`, `SHARED_TABLES`,
   `PLACED_FILLS`/`DUE_INDEX` para hitches; después `State::tables`/`mirror_inner`.

### Criterio de comparación

- Usar la **misma ruta** y duración similar (~5 min).
- Comparar `analyze-run.ps1`: p50/p10 fps, µs/draw de `prep` y `thin`, buckets 6-8k / 8-10k / 10k+.
- Descartar ventanas con `pipe=N making` > 0 o con compilaciones frescas; no son representativas.

### Si se quiere ir más allá de los envs

- Optimizar el coste por draw en `prep` (`crates/victory-gpu/src/host.rs`, `PREPARING`, `SUBMISSION_US`, copias de memoria del título, refresh de texturas).
- Optimizar `thin` (`crates/victory-gpu/src/list/thin.rs`): más paralelismo, split, traducción de listas de culling.
- Reducir draws de forma selectiva (LOD/cull) sin tocar sombras/volumétricos como hacía el preset PC High.

---

## 9. Gotchas

- **No editar `launcher.txt` mientras el launcher está abierto.**
- **Después de cada rebuild**, la caché de pipelines se invalida: jugar una vez y correr `WARM USED` (o activar auto-warm) antes de medir.
- El primer frame al entrar al mundo puede tener un pico de 100–400 ms (`thin`) por streaming/pipelines; no cuenta como rendimiento estable.
- Los logs `play-*.log` tienen una línea `[gpu] N fps | ...` cada ~5 s.
- `pipe=N making` en esa línea indica pipelines creándose en ese frame; `0` = caliente.
- La GPU está casi idle; cualquier mejora debe venir de CPU (menos draws o menos coste por draw).
- `VICTORY_AMD_ANTILAG2=1` solo reduce latencia de entrada; **no** sube FPS.
- `VICTORY_LOOPS_WAVE` es para correctitud de compute (agua/luces), no para FPS; default off.
- No hay proceso `gh`; el fork se creó vía API con la credencial de git. El remoto `fork` ya está configurado.
- Los scripts `test-run.ps1`, `analyze-run.ps1`, `warm-used-after-exit.ps1`, `tools/record-run.ps1`, `HANDOFF.md` y `docs/performance/` quedaron commiteados. `LAUNCH-NEW.cmd` y `_test-parse.ps1` siguen sin trackear.

---

## 10. Comandos rápidos

```powershell
# estado
cd C:\Games\ReVIctory-Src
git status -sb
git log --oneline -15

# build
cargo build --release -p victory

# warm (juego cerrado)
.\warm-used-after-exit.ps1 -GamePid 0 -WaitMinutes 1

# prueba
.\test-run.ps1 -Name order0 -Set 'VICTORY_THIN_ORDER=0'

# bench determinista (teleport + rumbos fijos, espera 150 s)
.\test-run.ps1 -Name bench -Set 'VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml'

# rehacer PGO (perfil nuevo; el bench debe salir con escritura de .profraw)
#   1) parchear bench.rs Exit para llamar __llvm_profile_write_file() con
#      VICTORY_BENCH_CLEAN_EXIT=1, build -Cprofile-generate=target\pgo-data2
#   2) grabar: .\test-run.ps1 -Name pgo-record -Exe target\release\victory.exe `
#        -Set 'VICTORY_BENCH=...bench-cruise-wait.toml','VICTORY_FRAME_INTERVAL_MS=0','VICTORY_BENCH_CLEAN_EXIT=1'
#   3) revertir bench.rs; llvm-profdata merge; build -Cprofile-use=... --target-dir target\fullrelease
#   4) copiar target\fullrelease\release\victory.exe a target\release\victory.exe y validar

# análisis
$l = (Get-ChildItem "$env:LOCALAPPDATA\revictory\logs" -Filter 'play-*.log' |
      Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
.\analyze-run.ps1 -Log $l
```
