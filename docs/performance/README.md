# Diario de rendimiento

Esta carpeta guarda el análisis reproducible de cada corrida del juego y las
decisiones que se tomaron. La idea es que cualquiera (o otra AI) pueda ver
**qué se probó, con qué entorno, qué números dio y qué conclusión se sacó**,
sin depender del historial del chat.

## Contenido

- [`runs.csv`](runs.csv) — una fila por corrida, con las mismas métricas.
- [`runs.md`](runs.md) — la misma información en detalle, con los peores frames.
- [`mirror-cache-fix.md`](mirror-cache-fix.md) — el análisis del arreglo de
  `MirrorCache`/`ListViews` y el perfil de CPU que lo motivó.
- [`research-2026-12-05.md`](research-2026-12-05.md) — investigación Darner +
  D3D12 + código de ReVIctory, palancas nuevas y plan de pruebas.
- [`cpu-profile-diag.md`](cpu-profile-diag.md) — perfil de CPU en zona densa
  (CPU saturada), por qué fallan las memos de `State::tables` y el A/B de
  LOD/cull que quedó adoptado.
- `tools/profile-run.ps1` y [`tools/etlprof`](../../tools/etlprof/README.md) —
  grabar un perfil WPR del juego ya lanzado y leerlo sin WPA/xperf.
- `tools/record-run.ps1` — genera/actualiza `runs.csv` y `runs.md` a partir de
  un `play-*.log`.
- `tools/compare-runs.ps1` — compara dos corridas del diario y avisa si hay
  compilaciones frescas o draws distintos que invaliden la comparación.
- `tools/hitch-report.ps1` — lista los lagazos (frames ≥100 ms) y los
  correlaciona con first binds, shaders, Bink, streaming y VRAM.

## Cómo registrar una corrida

1. Correr el juego con el entorno que se quiera probar (idealmente con
   `test-run.ps1`, que no toca `launcher.txt`). Si usás `test-run.ps1`, la
   corrida se registra sola al salir del juego.
2. Al salir, registrar el log:

```powershell
.\tools\record-run.ps1 `
  -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log" `
  -Label "order0" `
  -Notes "VICTORY_THIN_ORDER=0; misma ruta; caché caliente"
```

El script calcula todo con el mismo criterio y agrega la fila/sección. No
sobrescribe corridas anteriores.

## Métricas

- **prep**: tiempo de CPU preparando submissions (copias de memoria del
  título, refrescos de texturas, tablas).
- **thin**: espera del hilo principal a que se traduzcan las listas.
- **idle**: tiempo de la cola/tarjeta detrás de nosotros.
- **draws**: draws del frame.
- **prep/draw** y **thin/draw**: coste por draw en microsegundos. Es la
  métrica clave para comparar corridas con distinta cantidad de draws.
- **pipe=0**: frames sin pipelines creándose. Las corridas con muchas
  compilaciones frescas no sirven para comparar FPS: el coste de compilar
  contamina `prep`/`thin`. El script separa `warm` (pipe=0) de `gameplay`
  (draws ≥ 500).
- **hitch**: frame de gameplay con `ms ≥ 100` (lagazo de carga/transición).
- **limpio**: frames `pipe=0` con `ms < 100`. Es la comparación de rendimiento
  estable; un solo hitch de 743 ms no debe arrastrar la media.

## Protocolo de comparación

- Misma ruta y duración similar (5–10 min).
- Caché de pipelines caliente: después de un build nuevo, jugar una vez y
  correr `warm-used-after-exit.ps1` (o **WARM USED** del launcher).
- Comparar `pipe=0` y `prep/draw`/`thin/draw`, no solo FPS medios.
- Descartar el primer minuto (carga del mundo) y los frames con `pipe>0`.
- La GPU está casi idle (0,1–0,4 ms): cualquier mejora tiene que venir de CPU
  (menos draws o menos coste por draw).

## Resumen de las corridas registradas

| Corrida | Contexto | FPS p50 | FPS p50 limpio | Draws | prep/draw limpio | thin/draw limpio | Frescas | Hitches |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| base-preintegracion | main + PR52, build previo | 25,20 | 25,70 | 5.666 | 1,75 µs | 1,03 µs | 352 | 8 |
| integracion-fria | build integrado, caché fría | 21,70 | 21,70 | 7.436 | 1,67 µs | 1,58 µs | 41 | 1 |
| integracion-warm | build integrado, warm | 20,50 | 20,50 | 8.595 | 1,69 µs | 1,36 µs | 10 | 0 |
| split8 | `THIN_SPLIT_PARTS=8` | 20,00 | 20,40 | 7.684 | 1,81 µs | 1,57 µs | 54 | 2 |
| lodcull | `LOD_SCALE=0.9`, `SMALL_CULL=1.15` | 19,00 | 19,00 | 8.150 | 1,63 µs | 1,57 µs | 4 | 1 |
| mirrorcache | fix `e6c8218` | 22,20 | 22,50 | 7.480 | 1,50 µs | 1,55 µs | 8 | 1 |

### A/B de LOD/cull (2026-12-05, quieto en el mismo punto)

Misma partida, ~90 s sin tocar nada, misma vista; medias de la ventana
quieta sin frames con pipelines compilándose (detalle en
[`cpu-profile-diag.md`](cpu-profile-diag.md)).

| Corrida | LOD / small cull | FPS | vs. base | Draws | prep | thin |
|---|---|---:|---:|---:|---:|---:|
| ab-base | 1.0 / 1.0 | 19,8 | — | 12.466 | 13,2 ms | 17,4 ms |
| ab-pc (preset del launcher) | 0.85 / 1.35 | 20,6 | +4% | 12.228 | 13,3 ms | 16,4 ms |
| **ab-agresivo** | **0.5 / 2.5** | **23,0** | **+16%** | **10.098** | 11,3 ms | 11,0 ms |

| ab-calidad (agresiva + calidades) | 0.5 / 2.5 + árboles, decals y partículas 0, sombras 1 | 23,2 | +17% | 9.450 | 11,2 ms | 9,8 ms |

`ab-calidad` (`play-1796454280`, `VICTORY_TITLE_QUALITY=treeQuality=0,decalQuality=0,particleQuality=0,localShadowQuality=1,directionalShadowQuality=1`)
casi no suma sobre la agresiva: +0,2 FPS (dentro del ruido), −6% draws. No
compensa lo que se pierde en la imagen: **no adoptada**.

### A/B de hilos de traducción (con LOD agresivo, quieto)

| Corrida | thin / wide | FPS | Draws | prep | thin | idle (espera al juego) |
|---|---|---:|---:|---:|---:|---:|
| ab-hilos-menos (`play-1796454868`) | 6 / 3 | 21,1 | 10.012 | 12,6 ms | 17,3 ms | 9,4 ms |
| **ab-agresivo** (`play-1796453883`) | **9 / 4** (auto) | **23,0** | 10.098 | 11,3 ms | 11,0 ms | 12,2 ms |
| ab-hilos-max (`play-1796454742`) | 12 / 6 (max) | 22,1 | 9.685 | 10,7 ms | 8,4 ms | 15,8 ms |

Con 12/6 las listas se traducen más rápido (`thin` 8,4 ms) pero el lane espera
más al juego (`idle` 15,8 ms): los hilos de más le quitan CPU a los del
título y el saldo es peor. Con 6/3 falta traducción. **9/4 (auto) es el mejor
punto**. Salvedad: las dos de hilos corrieron con la ventana sin foco y la de
9/4 con foco.
**Adoptado**: `threads=auto` en `launcher.txt` (antes `max`; respaldo
`launcher.txt.bak-before-threads-auto`).

**Adoptada la agresiva** (visualmente aceptable): va en `extra=` de
`launcher.txt` (respaldo `launcher.txt.bak-before-lodcull`) y en
`test-run.ps1`. Las corridas desde entonces dibujan ~19% menos draws que las
de la tabla de arriba.

"Limpio" = frames con `pipe=0` y `ms < 100`. "Hitches" = frames de gameplay con `ms ≥ 100`.

## Conclusiones

1. **CPU-bound.** La GPU está a 0,1–0,4 ms. El coste escala con los draws.
2. **El build integrado no empeoró el coste por draw.** En caliente,
   `prep/draw` bajó de 1,90 a 1,69 µs y `thin/draw` quedó igual (1,40 vs
   1,36). El p50 más bajo de `integracion-warm` se explica por más draws
   (8.595 vs 5.666), no por una regresión.
3. **El primer run tras un build paga compilaciones de pipelines.** Hay que
   hacer warm antes de medir; si no, `thin` se dispara y aparecen picos de
   100–400 ms.
4. **`THIN_SPLIT_PARTS` y el LOD/cull suave no mostraron una mejora clara**
   en estas corridas. Las dos quedaron contaminadas por compilaciones y/o
   rutas distintas. Para decidir hay que repetir la misma ruta con la caché
   caliente.
5. **El arreglo de `MirrorCache` es correcto pero pequeño** (~1% del proceso,
   sobre todo picos). La corrida `mirrorcache` dio p50 22,2 (22,5 limpio),
   `prep/draw` 1,50 µs y `thin/draw` 1,55 µs, sin regresión. El objetivo
   grande sigue siendo `State::tables` (~22% del proceso, ~75% del tiempo de
   los hilos thin).
6. **Los lagazos que quedan son transiciones/carga, no el coste estable.**
   El pico de 743 ms de `mirrorcache` tuvo 2.356 first binds, 64 shaders,
   2 Bink movies y streaming en los 5 s previos. Los otros dos picos (~60 ms)
   coincidieron con ráfagas de streaming (dstorage con requests de hasta
   ~265 ms). `WARM ALL`/warm tras visitar esas zonas y el tuning de
   DirectStorage son las palancas para eso, no `MirrorCache`.

7. **La CPU está saturada** (10,5 de 12 hilos lógicos en zona densa) y no
   hay un desperdicio grande escondido; el 14% de kernel es en buena parte el
   propio perfilado. La memo de entradas de `State::tables` acierta 83% y el
   97% de sus fallos son entradas nuevas en cada lista: está en su piso sin un
   rediseño. La memo de argumentos raíz no vale la pena (<0,3% del proceso).
8. **La palanca que sí movió los FPS fue dibujar menos**: LOD 0.5 + small cull
   2.5 dio +16% FPS y −37% de `thin`.
9. **VBS/HVCI apagado no movió los FPS**: p50 23,2–23,4 vs 23,3 de
   `ab-agresivo`, con el mismo `prep/draw`/`thin/draw`. No compensa el costo
   de seguridad; revertido.
10. **Capar la prioridad de los hilos del título empeora**: `prio0` 21,5 fps
    y `prio1` 22,0 a ~9k draws vs **23,3 sin cap**. Los hilos del título
    necesitan su prioridad; `VICTORY_TITLE_PRIORITY_MAX` queda default off.
11. **`VICTORY_GPU_RO_SKIP=1` no hizo nada en la escena medida**: notó los
    rangos GPU-read-only pero **0 escrituras recortadas**; p50 23,7 vs 23,3
    (ruido/ruta). Queda default off; no hay evidencia para adoptarlo.
12. **`VICTORY_CARD_STEPS` es un switch muerto**: no se lee en ningún lado
    (`stage()` se decide con `VICTORY_RELAY`, que ya está **on por default**).
    `cardsteps-dense` = 23,2 fps y `prep/draw` 1,18 igual que `ab-agresivo`;
    no midió nada nuevo. Sirve como calibración de ruido: p50 varía ~0,1–0,4.
    Los "card steps" ya estaban activos en todas las corridas anteriores.
13. **`VICTORY_TEXTURE_STAGE_MS=24` se adopta** para los lagazos de
    streaming: `texstage-dense` 24,5 fps p50 (vs 23,3), 0 hitches, `prep`
    8,5 ms (−2,4 ms). El efecto de mecanismo es claro: la espera **más larga**
    por textura bajó de 5→2 frames y el título pasó de ~550 a ~300 ms sin
    volver a mirar; a cambio la textura aparece 0,72 frames después (vs 0,50)
    y el usuario no vio pop-in. Queda como base del harness y de `launcher.txt`.
14. **`VICTORY_CARD_BUFFERS_MIN_KB=64` se adopta**: `cardmin-dense` fue una
    corrida **quieto 11 min** (105 frames): p50 **26,0**, p10 22,7, 0 hitches.
    En buckets emparejados por draws gana ~+1,3 fps (6-8k: 26,0 vs 24,7;
    8-10k: 24,8 interpolado vs ~23,5). Costo conocido: `readback` sube a
    ~2 ms/frame (vs ~0,3). Aun así el frame neto es más rápido y el p10
    mejora; revisar el readback si en otra escena molesta.
15. **`VICTORY_CARD_ALL=1` se adopta**: todos los buffers del título con copia
    de dos lados en VRAM, sin importar tamaño. `cardall-dense` p50 29,6
    (6.398 draws). En buckets emparejados gana +1,4 fps en 4-6k (29,9 vs
    28,5) y +0,4 en 10k+ (23,3 vs 22,9); `thin` cae a la mitad (3,9 vs
    7,7 ms en 4-6k) y el p10 sube a 23,2. VRAM máx 7.270 MB, sin artefactos.
16. **`VICTORY_LANE_CORE=1` empeora**: en 4-6k, 27,0 fps y `thin` 10,0 ms vs
    29,9 / 3,9 de `cardall`. Reservar un núcleo al lane deja a los 9 hilos de
    `thin` con menos CPU; el `idle` baja pero el frame neto sube. Default off.
17. **LOD/cull 0,45/2,8 se adopta**: `lodagr-dense` quitó ~12% de draws y en
    4-6k dio **30,0 constantes** (p10 30,0, thin 0,9 ms, idle 21,5 ms). Como
    el juego está capeado a 30, el ahorro se ve como frames clavados y más
    `idle`, no como p50 >30. El p10 global bajó porque se movió la cámara, no
    por el LOD. Sin pop-in reportado. En 10k+ sigue ~21 fps.
18. **El shimmer/vidrios parpadeando es preexistente**, no del merge: en
    `visual-stock` (con `TEXTURE_STAGE_MS=250`, `CARD_ALL=0`, `MIN_KB=256`,
    `INPLACE=0`, `THIN_SPLIT=0`) se ve **igual**, y rinde peor (27,5 fps,
    `thin` 20 ms). Es un track aparte (posible TAA a 30 fps o pop-in de LOD),
    no se persigue tocando los switches de memoria.
19. **Perfil visual adoptado**: `TAA off` (`VICTORY_TITLE_QUALITY=taa=0`),
    `VICTORY_DOF=0` y LOD/cull `0,5/2,5`. En `visual-taaoff` el usuario
    reportó **sin shimmer, sin parpadeo y mejor calidad**; zonas normales
    fluidas. Queda de default en `test-run.ps1` y `launcher.txt`. Pendiente:
    los bajones al **manejar/chocar** (probablemente compilaciones frescas de
    efectos + streaming de zona nueva; re-medir con el caché ya caliente).
20. **`VICTORY_VEHICLE_LOD_BIAS=1.5` se descarta**: en `drive-lodbias` se
    sintió **peor en general** (manejar, mover cámara, caminar), con el
    detalle de vehículos más notorio y sin ganar fluidez. No adoptar; el
    perfil visual queda sin vehicle bias.
21. **PRs de upstream adoptados**: #108 (`VICTORY_COPY_FILTER`, salta bloques
    de 256 B sin cambios al copiar), #116 (corta el scan de `named_in_upload`
    al final del request) y #103 (biblioteca de pipelines keyed por adaptador).
    #85 (SlotBits) se revirtió por conflicto con `claim_free_runs_in` y
    beneficio marginal. En `prs-dense` (manejando) se sintió bien y `prep/draw`
    2,45 vs 3,58; sin regresión percibida.
22. **`VICTORY_INPLACE=2` se adopta** (ventanas + buffers del título en VRAM
    directa), con el fix de #128: `inplace2-dense` p50 24,6 vs 23,5, p10 21,8
    vs 20,0, `prep/draw` 2,38 vs 2,45, `thin/draw` 1,15 vs 1,29, y sin flash de
    cielo negro ni artefactos. Default en `test-run.ps1` (`inplace=2`).
23. **#107 (`VICTORY_MAPPING_RANGES`) queda ON** (su default): locks de mapeo
    por rango en vez de uno global, apuntando a la contención mientras
    streamea. `mapranges-dense` se sintió bien, sin flicker ni artefactos, 0
    hitches (`thin/draw` 1,15). `=0` restaura el lock global si hiciera falta.
24. **PGO adoptado localmente** (`-Cprofile-use`): mismo código, mejor layout.
    `pgo-dense` p50 26,5 vs 24,6, **p10 24,8 vs 21,8**, `prep/draw` 1,96 vs
    2,38; en 6-8k p50 26,7 vs 24,6. Exe activo en `target\release\victory.exe`
    (114,3 MB), backup en `victory.pre-pgo.exe`. Perfil en `target\pgo-data`.
    Caveats del script #99 en Windows: (a) `ErrorActionPreference=Stop` aborta
    con el stderr de cargo — correr el cargo a mano; (b) el bench salía por
    `ExitProcess` y no escribía el `.profraw` — parchear el `Exit` para llamar
    `__llvm_profile_write_file()`; (c) `llvm-profdata` debe ser el de la
    toolchain **1.98.1** (el de `stable` no lee el formato v10).
25. **#134/#133 (AVX-512) revertidos**: en `avx-dense` el cull espacial
    AVX-512 dropeó geometría (`draws=1271` vs ~6k, `indirect_dropped=1375`) y
    disparó recompilaciones masivas de pipeline. No adoptar en este build/CPU
    (Zen 4); quedan revertidos en `integration`.
26. **Sync a `origin/main` `dff5d31` (27 commits, #192/#194/#195/#201/#204/
    #206/#208/#213/#214/#215 y "warm antes de jugar")**: traductor sin cambios
    (`fp=782412e7150451c9`) y warm intacto (`used_missing=0`,
    `known_missing=0`), así que sin re-traducir. Conflicto solo en
    `title_settings.rs` (imports: se conservan `setting_feedback_name` y
    `taa`). El `extra=` de `launcher.txt` estaba **vacío**: las partidas por la
    GUI no usaban LOD 0.5/2.5, TAA off ni DOF off. Ahora `extra=` lleva el
    perfil medido (incluye `VICTORY_DIRECT_ALIAS=1` para no perder el alias
    zero-copy que el RX 6800 venía usando; #175 lo apaga por default).
27. **Lote #175/#190/#173/#198 adoptado** (host/GPU, sin tocar el traductor).
    Bench `cruise-wait` con 150 s de asentamiento: `spawn_idle` 30,00 (tope),
    `cruise_out` 28,94 vs 28,53, `cruise_back` 29,03 vs 26,81; limpio
    `prep/draw` 3,57 vs 3,48 µs, `thin/draw` 0,22 vs 0,37 µs. Arranque: 3.611
    pipelines desde la biblioteca en 2,3 s (antes 3.480 en 14,6 s). Sin
    regresión; se queda.
28. **PGO rehecho sobre el árbol nuevo** (`target\pgo-data\merged.profdata`,
    `target\fullrelease`, exe activo 114,4 MB; backup `victory.batch1.exe`).
    Bench con ruta fijada (`teleport` + headings fijos en
    `tools/bench-cruise-wait.toml`; antes la ruta derivaba con el autosave y
    los draws variaban 3.6k–6.5k): `spawn_idle` 30,00/30,00, `cruise_out`
    24,28 → **24,62**, `cruise_back` 24,09 → **24,42**, `prep/draw` limpio
    3,10 → 3,06 µs. ~+1,4 % en movimiento (menos que el +2 fps del PGO viejo,
    cuyo perfil se grabó con el bench uncapped de 6.600 draws). La salida del
    bench escribe el `.profraw` con `VICTORY_BENCH_CLEAN_EXIT=1` +
    `__llvm_profile_write_file()` (parche temporal, revertido).
29. **Revisión de `iceboerg00/larp-amd`**: lo único aplicable es
    `heap_first_lane` (= PR #205) para el "device removed" de RDNA 2; su rama
    `strides-keep` avisa que en compute hay que dejarlo solo donde el índice
    es non-uniform (rompía efectos de daño/cutscenes). `LARP_QUAD_LIVE` lo
    retiraron (personajes "solo el pelo"). Fallbacks wave64/WaveSize(32),
    LUT/decoration sin budget-drop, indirect sin llenar y strides retenidos ya
    están en el árbol. Heap de 1M views, BVH fences y DSP gain no aplican
    (replacement shaders/RT off/audio). Se deja #205 pendiente: sin crashes,
    cuesta re-traducción + warm completos.
30. **PGO re-grabado sobre la ruta fija (el build activo)**: con el perfil
    viejo daba solo +1,4 % (24,62/24,42 vs 24,28/24,09); grabando el perfil en
    la ruta fija (uncapped, `VICTORY_BENCH_CLEAN_EXIT=1`) sube a
    **26,60/25,53 y 25,97/26,11** (+7–8 % en la zona densa). Perfil en
    `target\pgo-data2\merged.profdata`, build `target\fullrelease`; exe activo
    114.404.352 B. Backups: `victory.pgo2a.exe` (perfil viejo),
    `victory.batch1.exe` (sin PGO), `victory.sync.exe`.

## Próximas pruebas

- **Merge de `origin/main` hecho el 2026-12-05** (23 commits): fugas VRAM/RAM,
  timestamp profiler, revert de `thin`, overlays nuevos. Se adoptó el
  launcher/overlay/UI de upstream (se perdió KeyHint/pad/i18n, cosmético).
  El traductor cambió a `fp=957a3c72932a0eea`: **re-warm obligatorio**
  (`victory.exe warm --used`) antes de volver a medir.
- **VBS/HVCI**: medido (`vbs-off` y `vbs-off-focus`): p50 23,2–23,4 vs 23,3
  de `ab-agresivo`, **sin ganancia**. Revertido con `tools\vbs-on.ps1`;
  **falta reiniciar** para que vuelva a estar activo. Detalle en
  [`vbs-off.md`](vbs-off.md).
- ~~`VICTORY_TITLE_PRIORITY_MAX=0/1`~~: probado quieto; peor que sin cap
  (21,5 / 22,0 vs 23,3 fps). No adoptar.
- ~~`VICTORY_GPU_RO_SKIP=1`~~: probado; **0 escrituras recortadas** en la
  escena densa y sin ganancia. Queda default off.
- ~~`VICTORY_CARD_STEPS=2`~~: switch muerto; `stage()` depende de
  `VICTORY_RELAY` (on por default). Ya estaba activo; no probar más.
- ~~`VICTORY_TEXTURE_STAGE_MS=24`~~: **adoptado** como default (suaviza los
  lagazos de streaming sin pop-in notorio).
- ~~`VICTORY_CARD_BUFFERS_MIN_KB=64`~~: **adoptado** (+1,3 fps en buckets
  emparejados, p10 22,7); costo `readback` ~2 ms/frame, revisar si molesta.
- `VICTORY_CARD_ALL=1` por separado (tras el min KB).
- `VICTORY_LANE_CORE=1`.
- `WARM ALL` (o `WARM USED` después de visitar la transición) y repetir la
  misma ruta para ver si el lagazo de 743 ms baja.
- Tuning de streaming: `VICTORY_DSTORAGE_WORKERS`, `_PRIORITY`,
  `VICTORY_TITLE_TEX_JOB_CAPS`, staging, para los picos de ~60 ms.
- `VICTORY_THIN_ORDER=0` con caché caliente y misma ruta.
- ~~`threads=max` (12/6)~~: probado quieto, peor que auto (9/4).
- ~~LOD/cull A/B~~: hecho, adoptado 0.5/2.5.
- ~~`VICTORY_STATS_LOG=1` y memos de `State::tables`~~: hecho, en su piso.
- ~~Calidad del título (`VICTORY_TITLE_QUALITY`)~~: probado árboles, decals,
  partículas y sombras bajos; +0,2 FPS, no vale la pena.
- `VICTORY_VEHICLE_LOD_BIAS` (sin probar).
- ~160 draws descartados por frame en las tres corridas A/B con `pipe=0`:
  ver por qué (puede ser algo visual que falta, no solo rendimiento).
