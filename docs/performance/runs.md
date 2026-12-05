# Corridas de rendimiento

Generado por `tools/record-run.ps1`. Cada sección son las mismas métricas para comparar.


## base-preintegracion

- **Log:** `play-1796440836.log`
- **Ventana:** 00:20:43.540 → 00:59:11.818 (38.5 min)
- **Muestras:** 449 totales; 361 con draws ≥ 500; 287 con `pipe=0`
- **Notas:** main + PR52, build previo; referencia con caché caliente

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 25.20 / 18.70 / 24.49 |
| Draws medios | 5666.34 |
| prep / thin / idle | 10.74 / 7.91 / 19.70 ms |
| prep/draw / thin/draw | 1.90 / 1.40 µs |
| Hitches ≥100 ms | 8 |
| FPS p50 / p10 limpio | 25.70 / 19.40 |
| prep/draw / thin/draw limpio | 1.75 / 1.03 µs |
| GPU | 0.34 ms |
| Pipelines | 4245 desde caché del driver, 2 recompiladas por el driver, 680 creadas desde caché, **352 frescas** (1134.50 s, la más larga 36129.00 ms) |
| First binds | 7167 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 00:52:55.091 | 1.60 | 609.50 | 14.90 | 563.40 | 15.50 | 7341 |
| 00:52:28.472 | 2.90 | 350.10 | 15.00 | 5.40 | 288.80 | 5473 |
| 00:54:05.744 | 4.20 | 239.90 | 16.00 | 12.80 | 18.80 | 7968 |
| 00:54:27.923 | 4.50 | 222.80 | 31.60 | 52.90 | 124.70 | 7873 |
| 00:53:17.048 | 4.80 | 208.60 | 13.40 | 11.00 | 177.20 | 6324 |


## integracion-fria

- **Log:** `play-1796445046.log`
- **Ventana:** 01:30:52.268 → 01:39:09.403 (8.3 min)
- **Muestras:** 97 totales; 88 con draws ≥ 500; 72 con `pipe=0`
- **Notas:** primer run del build integrado; caché de pipelines fría

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 21.70 / 17.90 / 21.84 |
| Draws medios | 7435.72 |
| prep / thin / idle | 14.10 / 17.38 / 10.45 ms |
| prep/draw / thin/draw | 1.90 / 2.34 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 21.70 / 18.20 |
| prep/draw / thin/draw limpio | 1.67 / 1.58 µs |
| GPU | 0.14 ms |
| Pipelines | 4610 desde caché del driver, 2 recompiladas por el driver, 40 creadas desde caché, **41 frescas** (185.20 s, la más larga 16146.00 ms) |
| First binds | 4988 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 01:31:31.624 | 1.10 | 951.00 | 128.00 | 413.80 | 25.60 | 5328 |
| 01:33:25.235 | 11.70 | 85.60 | 11.80 | 32.70 | 9.70 | 8780 |
| 01:38:54.081 | 15.50 | 64.60 | 17.70 | 15.00 | 14.90 | 9757 |
| 01:38:49.001 | 15.90 | 62.80 | 21.00 | 15.30 | 12.10 | 9849 |
| 01:32:13.176 | 15.90 | 62.90 | 16.90 | 28.60 | 10.00 | 9231 |


## integracion-warm

- **Log:** `play-1796445919.log`
- **Ventana:** 01:45:27.064 → 01:50:41.360 (5.2 min)
- **Muestras:** 62 totales; 46 con draws ≥ 500; 41 con `pipe=0`
- **Notas:** build integrado, warm aplicado

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 20.50 / 17.50 / 20.68 |
| Draws medios | 8595.12 |
| prep / thin / idle | 14.55 / 11.69 / 8.19 ms |
| prep/draw / thin/draw | 1.69 / 1.36 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 20.50 / 17.50 |
| prep/draw / thin/draw limpio | 1.69 / 1.36 µs |
| GPU | 0.14 ms |
| Pipelines | 4206 desde caché del driver, 1 recompiladas por el driver, 26 creadas desde caché, **10 frescas** (11.30 s, la más larga 4729.00 ms) |
| First binds | 4169 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 01:45:53.339 | 14.80 | 67.40 | 18.90 | 26.40 | 5.10 | 12093 |
| 01:48:27.631 | 15.70 | 63.80 | 17.50 | 15.90 | 9.40 | 10734 |
| 01:49:24.386 | 16.40 | 61.10 | 17.80 | 20.40 | 8.80 | 10747 |
| 01:49:29.475 | 16.90 | 59.20 | 17.20 | 16.20 | 10.40 | 10576 |
| 01:49:14.104 | 16.90 | 59.30 | 17.40 | 19.70 | 7.80 | 12942 |


## split8

- **Log:** `play-1796446336.log`
- **Ventana:** 01:52:24.608 → 02:01:20.269 (8.9 min)
- **Muestras:** 105 totales; 82 con draws ≥ 500; 65 con `pipe=0`
- **Notas:** VICTORY_THIN_SPLIT_PARTS=8; 54 pipelines frescas contaminan la medida

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 20.00 / 16.20 / 20.58 |
| Draws medios | 7683.80 |
| prep / thin / idle | 16.40 / 13.68 / 10.02 ms |
| prep/draw / thin/draw | 2.13 / 1.78 µs |
| Hitches ≥100 ms | 2 |
| FPS p50 / p10 limpio | 20.40 / 16.70 |
| prep/draw / thin/draw limpio | 1.81 / 1.57 µs |
| GPU | 0.23 ms |
| Pipelines | 4343 desde caché del driver, 6 recompiladas por el driver, 39 creadas desde caché, **54 frescas** (222.40 s, la más larga 18132.00 ms) |
| First binds | 5024 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 01:53:21.497 | 3.10 | 322.30 | 37.70 | 122.20 | 30.10 | 1664 |
| 01:54:07.888 | 6.80 | 147.20 | 143.20 | 0.00 | 0.00 | 9715 |
| 02:00:18.796 | 12.60 | 79.60 | 43.80 | 16.60 | 8.70 | 3447 |
| 01:55:04.601 | 13.90 | 71.70 | 25.30 | 23.80 | 9.90 | 7648 |
| 01:55:35.731 | 14.10 | 71.00 | 16.70 | 32.70 | 6.00 | 8647 |


## lodcull

- **Log:** `play-1796447000.log`
- **Ventana:** 02:03:26.784 → 02:07:47.379 (4.3 min)
- **Muestras:** 51 totales; 28 con draws ≥ 500; 26 con `pipe=0`
- **Notas:** VICTORY_LOD_SCALE=0.9; VICTORY_SMALL_CULL=1.15

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 19.00 / 15.30 / 18.68 |
| Draws medios | 8150.12 |
| prep / thin / idle | 14.11 / 15.44 / 11.55 ms |
| prep/draw / thin/draw | 1.73 / 1.89 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 19.00 / 15.90 |
| prep/draw / thin/draw limpio | 1.63 / 1.57 µs |
| GPU | 0.00 ms |
| Pipelines | 4301 desde caché del driver, 8 recompiladas por el driver, 0 creadas desde caché, **4 frescas** (6.30 s, la más larga 4403.00 ms) |
| First binds | 4081 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 02:05:22.545 | 5.70 | 176.60 | 22.80 | 69.40 | 28.10 | 844 |
| 02:05:27.781 | 14.20 | 70.70 | 14.10 | 25.10 | 11.10 | 12938 |
| 02:06:19.150 | 15.30 | 65.30 | 15.80 | 12.50 | 17.70 | 8938 |
| 02:06:50.316 | 15.90 | 63.00 | 19.10 | 15.20 | 12.90 | 9125 |
| 02:07:21.577 | 16.50 | 60.50 | 13.90 | 20.70 | 9.90 | 8965 |


## mirrorcache

- **Log:** `play-1796448733.log`
- **Ventana:** 02:32:20.246 → 02:39:04.608 (6.7 min)
- **Muestras:** 79 totales; 45 con draws ≥ 500; 43 con `pipe=0`
- **Notas:** fix e6c8218; 1 hitch de 743 ms en transición (2.356 first binds + 64 shaders + 2 Bink + streaming); 8 pipelines frescas

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 22.20 / 18.70 / 22.07 |
| Draws medios | 7480.12 |
| prep / thin / idle | 13.31 / 18.68 / 11.58 ms |
| prep/draw / thin/draw | 1.78 / 2.50 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 22.50 / 19.00 |
| prep/draw / thin/draw limpio | 1.50 / 1.55 µs |
| GPU | 0.20 ms |
| Pipelines | 4345 desde caché del driver, 7 recompiladas por el driver, 12 creadas desde caché, **8 frescas** (22.90 s, la más larga 6708.00 ms) |
| First binds | 4177 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 02:33:41.251 | 1.30 | 743.30 | 96.40 | 309.00 | 29.10 | 3856 |
| 02:36:15.382 | 15.70 | 63.80 | 16.60 | 21.10 | 16.50 | 11185 |
| 02:36:10.143 | 16.40 | 61.10 | 14.60 | 15.30 | 8.80 | 7344 |
| 02:36:41.137 | 17.50 | 57.20 | 19.10 | 11.70 | 12.50 | 8671 |
| 02:36:20.508 | 17.90 | 55.80 | 16.30 | 15.30 | 11.20 | 11070 |

