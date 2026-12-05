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

## Próximas pruebas

- `WARM ALL` (o `WARM USED` después de visitar la transición) y repetir la
  misma ruta para ver si el lagazo de 743 ms baja.
- Tuning de streaming: `VICTORY_DSTORAGE_WORKERS`, `_PRIORITY`,
  `VICTORY_TITLE_TEX_JOB_CAPS`, staging, para los picos de ~60 ms.
- `VICTORY_THIN_ORDER=0` con caché caliente y misma ruta.
- `VICTORY_THIN_THREADS=12` + `VICTORY_WIDE_THREADS=6` (`threads=max`).
- LOD/cull más decidido o A/B controlado (`LOD_SCALE=0.85`,
  `SMALL_CULL=1.35`), midiendo pop-in.
- `VICTORY_STATS_LOG=1` en una corrida corta para desglosar `prep`.
- Después: optimizar `State::tables`/`mirror_inner` (batch de descriptores,
  memoizar `readable`, reducir trabajo por entrada).
