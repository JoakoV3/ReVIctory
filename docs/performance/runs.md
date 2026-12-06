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


## diag-stats

- **Log:** `play-1796450669.log`
- **Ventana:** 03:04:36.892 → 03:05:59.478 (1.4 min)
- **Muestras:** 16 totales; 8 con draws ≥ 500; 8 con `pipe=0`
- **Notas:** VICTORY_STATS_LOG=1; VICTORY_THIN_THREADS=12; VICTORY_WIDE_THREADS=6

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 21.30 / 1.40 / 18.95 |
| Draws medios | 5693.38 |
| prep / thin / idle | 16.60 / 61.04 / 11.84 ms |
| prep/draw / thin/draw | 2.92 / 10.72 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 21.30 / 19.30 |
| prep/draw / thin/draw limpio | 1.61 / 1.38 µs |
| GPU | 0.08 ms |
| Pipelines | 1787 desde caché del driver, 906 recompiladas por el driver, 1 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3299 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:05:22.965 | 1.40 | 725.20 | 61.90 | 427.60 | 30.00 | 1445 |
| 03:05:43.823 | 19.30 | 51.80 | 13.40 | 8.30 | 5.50 | 7190 |
| 03:05:33.494 | 20.00 | 50.10 | 2.90 | 5.30 | 25.80 | 558 |
| 03:05:49.050 | 20.80 | 48.00 | 11.20 | 9.00 | 7.40 | 6587 |
| 03:05:59.478 | 21.30 | 47.00 | 10.60 | 8.40 | 7.30 | 6420 |


## diag-stats

- **Log:** `play-1796451045.log`
- **Ventana:** 03:10:58.850 → 03:13:51.030 (2.9 min)
- **Muestras:** 34 totales; 25 con draws ≥ 500; 25 con `pipe=0`
- **Notas:** VICTORY_STATS_LOG=1; VICTORY_THIN_THREADS=12; VICTORY_WIDE_THREADS=6

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 25.50 / 20.70 / 24.00 |
| Draws medios | 5815.72 |
| prep / thin / idle | 15.04 / 27.38 / 11.69 ms |
| prep/draw / thin/draw | 2.59 / 4.71 µs |
| Hitches ≥100 ms | 2 |
| FPS p50 / p10 limpio | 26.10 / 22.00 |
| prep/draw / thin/draw limpio | 1.64 / 1.21 µs |
| GPU | 0.18 ms |
| Pipelines | 4336 desde caché del driver, 1 recompiladas por el driver, 12 creadas desde caché, **3 frescas** (7.70 s, la más larga 3707.00 ms) |
| First binds | 3758 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:11:37.210 | 0.90 | 1115.10 | 149.30 | 516.90 | 26.40 | 5555 |
| 03:13:45.860 | 7.70 | 130.20 | 13.10 | 9.90 | 8.90 | 9271 |
| 03:12:13.128 | 20.70 | 48.20 | 12.30 | 7.60 | 5.70 | 6103 |
| 03:13:34.936 | 20.90 | 47.90 | 15.30 | 9.50 | 7.90 | 8639 |
| 03:13:29.797 | 22.00 | 45.40 | 14.20 | 7.80 | 9.60 | 8354 |


## diag-stats

- **Log:** `play-1796451464.log`
- **Ventana:** 03:17:51.916 → 03:23:27.432 (5.6 min)
- **Muestras:** 65 totales; 56 con draws ≥ 500; 48 con `pipe=0`
- **Notas:** VICTORY_STATS_LOG=1; VICTORY_THIN_THREADS=12; VICTORY_WIDE_THREADS=6

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 17.10 / 13.70 / 17.24 |
| Draws medios | 10258.73 |
| prep / thin / idle | 21.29 / 28.16 / 11.07 ms |
| prep/draw / thin/draw | 2.08 / 2.74 µs |
| Hitches ≥100 ms | 2 |
| FPS p50 / p10 limpio | 17.40 / 14.00 |
| prep/draw / thin/draw limpio | 1.69 / 1.32 µs |
| GPU | 0.02 ms |
| Pipelines | 4477 desde caché del driver, 4 recompiladas por el driver, 49 creadas desde caché, **17 frescas** (128.30 s, la más larga 15374.00 ms) |
| First binds | 4477 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:18:36.085 | 0.70 | 1456.80 | 206.30 | 531.60 | 23.70 | 7023 |
| 03:18:51.963 | 4.00 | 252.80 | 19.30 | 200.10 | 6.60 | 14236 |
| 03:20:56.589 | 11.80 | 85.10 | 28.50 | 13.20 | 11.70 | 13159 |
| 03:20:46.387 | 13.60 | 73.30 | 23.10 | 21.90 | 9.40 | 12738 |
| 03:20:51.482 | 13.70 | 72.80 | 24.00 | 6.20 | 10.40 | 13733 |


## miss-reasons

- **Log:** `play-1796453078.log`
- **Ventana:** 03:44:51.924 → 03:48:59.255 (4.1 min)
- **Muestras:** 49 totales; 40 con draws ≥ 500; 37 con `pipe=0`
- **Notas:** VICTORY_STATS_LOG=1; VICTORY_THIN_THREADS=12; VICTORY_WIDE_THREADS=6

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 22.40 / 18.40 / 23.15 |
| Draws medios | 7279.22 |
| prep / thin / idle | 13.34 / 7.41 / 11.26 ms |
| prep/draw / thin/draw | 1.83 / 1.02 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 22.40 / 18.40 |
| prep/draw / thin/draw limpio | 1.83 / 1.02 µs |
| GPU | 0.15 ms |
| Pipelines | 4458 desde caché del driver, 4 recompiladas por el driver, 6 creadas desde caché, **1 frescas** (1.20 s, la más larga 1176.00 ms) |
| First binds | 4267 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:48:33.594 | 13.10 | 76.50 | 19.20 | 12.80 | 30.20 | 7740 |
| 03:48:54.178 | 16.60 | 60.10 | 20.50 | 14.00 | 11.40 | 9734 |
| 03:48:49.058 | 17.50 | 57.10 | 20.20 | 9.30 | 9.70 | 12358 |
| 03:46:19.878 | 17.70 | 56.60 | 16.50 | 12.70 | 9.30 | 10136 |
| 03:47:21.316 | 18.40 | 54.20 | 19.70 | 10.50 | 8.60 | 8933 |


## ab-base

- **Log:** `play-1796453504.log`
- **Ventana:** 03:51:51.247 → 03:53:10.081 (1.3 min)
- **Muestras:** 16 totales; 3 con draws ≥ 500; 2 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 22.90 / 26.45 |
| Draws medios | 4940.50 |
| prep / thin / idle | 9.90 / 6.15 / 15.30 ms |
| prep/draw / thin/draw | 2.00 / 1.24 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 30.00 / 22.90 |
| prep/draw / thin/draw limpio | 2.00 / 1.24 µs |
| GPU | 0.00 ms |
| Pipelines | 4315 desde caché del driver, 0 recompiladas por el driver, 3 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3068 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:52:39.457 | 17.60 | 56.70 | 8.10 | 13.60 | 20.70 | 6161 |
| 03:52:44.516 | 22.90 | 43.70 | 12.20 | 12.20 | 7.80 | 8186 |
| 03:52:34.250 | 30.00 | 33.30 | 7.60 | 0.10 | 22.80 | 1695 |


## ab-base

- **Log:** `play-1796453595.log`
- **Ventana:** 03:53:23.256 → 03:55:23.904 (2 min)
- **Muestras:** 24 totales; 15 con draws ≥ 500; 15 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 20.10 / 18.10 / 20.45 |
| Draws medios | 11737.53 |
| prep / thin / idle | 12.77 / 16.92 / 10.06 ms |
| prep/draw / thin/draw | 1.09 / 1.44 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 20.10 / 18.10 |
| prep/draw / thin/draw limpio | 1.09 / 1.44 µs |
| GPU | 0.21 ms |
| Pipelines | 4280 desde caché del driver, 0 recompiladas por el driver, 1 creadas desde caché, **1 frescas** (0.20 s, la más larga 239.00 ms) |
| First binds | 2931 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:54:17.115 | 17.50 | 57.20 | 13.10 | 28.90 | 6.00 | 12411 |
| 03:54:48.023 | 18.10 | 55.20 | 13.90 | 21.40 | 11.50 | 12313 |
| 03:54:37.719 | 18.60 | 53.70 | 12.70 | 20.20 | 10.80 | 12387 |
| 03:54:53.118 | 18.70 | 53.40 | 13.20 | 22.70 | 7.90 | 12333 |
| 03:55:03.419 | 19.60 | 51.10 | 12.90 | 18.30 | 7.80 | 12381 |


## ab-pc

- **Log:** `play-1796453732.log`
- **Ventana:** 03:55:41.379 → 03:57:53.252 (2.2 min)
- **Muestras:** 26 totales; 18 con draws ≥ 500; 18 con `pipe=0`
- **Notas:** VICTORY_LOD_SCALE=0.85; VICTORY_SMALL_CULL=1.35

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 20.80 / 19.70 / 20.80 |
| Draws medios | 11574.17 |
| prep / thin / idle | 12.72 / 16.30 / 10.26 ms |
| prep/draw / thin/draw | 1.10 / 1.41 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 20.80 / 19.70 |
| prep/draw / thin/draw limpio | 1.10 / 1.41 µs |
| GPU | 0.21 ms |
| Pipelines | 4273 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2986 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:56:30.950 | 13.80 | 72.20 | 11.70 | 27.40 | 9.70 | 11221 |
| 03:57:01.729 | 19.70 | 50.80 | 12.30 | 16.10 | 8.80 | 11896 |
| 03:57:37.864 | 19.80 | 50.50 | 16.70 | 16.00 | 9.50 | 12028 |
| 03:57:22.354 | 20.00 | 50.10 | 13.10 | 15.70 | 11.80 | 11918 |
| 03:57:27.517 | 20.30 | 49.20 | 14.30 | 16.40 | 10.80 | 12190 |


## ab-agresivo

- **Log:** `play-1796453883.log`
- **Ventana:** 03:58:12.040 → 04:00:36.189 (2.4 min)
- **Muestras:** 29 totales; 20 con draws ≥ 500; 19 con `pipe=0`
- **Notas:** VICTORY_LOD_SCALE=0.5; VICTORY_SMALL_CULL=2.5

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.30 / 21.90 / 23.74 |
| Draws medios | 9241.42 |
| prep / thin / idle | 10.92 / 10.31 / 12.74 ms |
| prep/draw / thin/draw | 1.18 / 1.12 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.30 / 21.90 |
| prep/draw / thin/draw limpio | 1.18 / 1.12 µs |
| GPU | 0.47 ms |
| Pipelines | 4300 desde caché del driver, 0 recompiladas por el driver, 4 creadas desde caché, **2 frescas** (2.60 s, la más larga 1690.00 ms) |
| First binds | 2990 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 03:59:55.284 | 20.80 | 48.00 | 12.80 | 12.80 | 11.40 | 10529 |
| 03:59:29.571 | 21.90 | 45.60 | 11.70 | 13.30 | 12.40 | 10593 |
| 03:59:34.653 | 22.00 | 45.50 | 12.00 | 12.20 | 10.90 | 10046 |
| 04:00:36.189 | 22.00 | 45.50 | 11.60 | 10.80 | 16.20 | 9885 |
| 03:59:09.175 | 22.60 | 44.30 | 11.00 | 16.00 | 9.00 | 9999 |


## ab-calidad

- **Log:** `play-1796454280.log`
- **Ventana:** 04:04:48.235 → 04:07:10.638 (2.4 min)
- **Muestras:** 28 totales; 18 con draws ≥ 500; 18 con `pipe=0`
- **Notas:** VICTORY_TITLE_QUALITY=treeQuality=0,decalQuality=0,particleQuality=0,localShadowQuality=1,directionalShadowQuality=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.20 / 22.00 / 23.41 |
| Draws medios | 8995.22 |
| prep / thin / idle | 10.81 / 9.88 / 14.23 ms |
| prep/draw / thin/draw | 1.20 / 1.10 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.20 / 22.00 |
| prep/draw / thin/draw limpio | 1.20 / 1.10 µs |
| GPU | 0.39 ms |
| Pipelines | 4264 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2928 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 04:05:48.893 | 21.30 | 47.00 | 10.90 | 17.70 | 9.90 | 9259 |
| 04:06:29.813 | 22.00 | 45.50 | 10.80 | 11.00 | 13.20 | 9219 |
| 04:06:55.378 | 22.20 | 45.10 | 12.80 | 12.60 | 13.70 | 9590 |
| 04:06:50.257 | 22.40 | 44.60 | 11.00 | 11.20 | 11.10 | 9679 |
| 04:05:53.975 | 22.60 | 44.30 | 9.40 | 12.40 | 14.30 | 9453 |


## ab-hilos-max

- **Log:** `play-1796454742.log`
- **Ventana:** 04:12:30.258 → 04:14:19.820 (1.8 min)
- **Muestras:** 22 totales; 15 con draws ≥ 500; 15 con `pipe=0`
- **Notas:** VICTORY_THIN_THREADS=12; VICTORY_WIDE_THREADS=6

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 22.30 / 16.00 / 20.81 |
| Draws medios | 8382.53 |
| prep / thin / idle | 22.37 / 69.73 / 17.28 ms |
| prep/draw / thin/draw | 2.67 / 8.32 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 22.40 / 21.20 |
| prep/draw / thin/draw limpio | 1.16 / 0.91 µs |
| GPU | 0.55 ms |
| Pipelines | 4303 desde caché del driver, 0 recompiladas por el driver, 2 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2949 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 04:13:07.997 | 0.50 | 1934.60 | 192.00 | 934.10 | 30.60 | 2264 |
| 04:13:18.226 | 16.00 | 62.60 | 9.10 | 11.60 | 16.20 | 6047 |
| 04:13:59.235 | 21.20 | 47.10 | 11.40 | 8.50 | 16.60 | 9982 |
| 04:14:09.557 | 21.20 | 47.20 | 12.60 | 9.30 | 14.30 | 9651 |
| 04:14:04.409 | 21.40 | 46.60 | 10.90 | 9.00 | 15.10 | 9809 |


## ab-hilos-menos

- **Log:** `play-1796454868.log`
- **Ventana:** 04:14:36.417 → 04:16:46.153 (2.2 min)
- **Muestras:** 26 totales; 18 con draws ≥ 500; 18 con `pipe=0`
- **Notas:** VICTORY_THIN_THREADS=6; VICTORY_WIDE_THREADS=3

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 21.30 / 19.70 / 21.30 |
| Draws medios | 9369.89 |
| prep / thin / idle | 12.37 / 16.71 / 9.68 ms |
| prep/draw / thin/draw | 1.32 / 1.78 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 21.30 / 19.70 |
| prep/draw / thin/draw limpio | 1.32 / 1.78 µs |
| GPU | 0.56 ms |
| Pipelines | 4267 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3072 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 04:15:24.391 | 15.90 | 62.70 | 13.20 | 25.50 | 8.60 | 7344 |
| 04:16:05.270 | 19.70 | 50.80 | 14.60 | 19.20 | 6.80 | 10280 |
| 04:15:55.104 | 19.90 | 50.30 | 12.70 | 19.80 | 10.70 | 10341 |
| 04:15:50.023 | 20.40 | 49.10 | 14.20 | 19.00 | 6.10 | 10206 |
| 04:15:34.628 | 20.70 | 48.40 | 12.80 | 18.50 | 6.20 | 9812 |


## vbs-off

- **Log:** `play-1796455750.log`
- **Ventana:** 04:29:17.625 → 04:32:15.179 (3 min)
- **Muestras:** 35 totales; 21 con draws ≥ 500; 21 con `pipe=0`
- **Notas:** VBS/HVCI off; focused=false; 0 hitches; sin ganancia vs ab-agresivo

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.20 / 21.80 / 23.22 |
| Draws medios | 9037.10 |
| prep / thin / idle | 9.81 / 10.51 / 14.62 ms |
| prep/draw / thin/draw | 1.09 / 1.16 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.20 / 21.80 |
| prep/draw / thin/draw limpio | 1.09 / 1.16 µs |
| GPU | 0.37 ms |
| Pipelines | 4204 desde caché del driver, 0 recompiladas por el driver, 3 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3002 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 04:30:38.310 | 18.70 | 53.40 | 8.30 | 12.20 | 17.80 | 6072 |
| 04:31:34.215 | 21.60 | 46.20 | 9.60 | 12.60 | 12.10 | 9536 |
| 04:30:43.417 | 21.80 | 45.90 | 10.00 | 15.10 | 10.80 | 9550 |
| 04:31:44.462 | 22.20 | 45.10 | 11.00 | 11.80 | 13.70 | 9907 |
| 04:32:04.924 | 22.30 | 44.90 | 9.90 | 9.90 | 16.10 | 9814 |


## vbs-off-focus

- **Log:** `play-1796456012.log`
- **Ventana:** 04:33:40.303 → 04:35:14.752 (1.6 min)
- **Muestras:** 19 totales; 8 con draws ≥ 500; 8 con `pipe=0`
- **Notas:** VBS/HVCI off; focused=false; 1 hitch 1.7 s (transición); sin ganancia vs ab-agresivo

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.40 / 0.60 / 20.76 |
| Draws medios | 7688.38 |
| prep / thin / idle | 25.19 / 128.75 / 18.25 ms |
| prep/draw / thin/draw | 3.28 / 16.75 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 23.40 / 21.50 |
| prep/draw / thin/draw limpio | 1.18 / 1.15 µs |
| GPU | 0.53 ms |
| Pipelines | 4269 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2978 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 04:34:38.906 | 0.60 | 1706.10 | 132.50 | 962.50 | 36.00 | 2938 |
| 04:34:49.185 | 21.50 | 46.60 | 8.90 | 13.20 | 14.40 | 7136 |
| 04:35:14.752 | 21.80 | 45.90 | 10.70 | 13.10 | 14.00 | 10196 |
| 04:35:09.653 | 21.90 | 45.60 | 12.40 | 9.70 | 16.70 | 10109 |
| 04:34:54.299 | 23.40 | 42.70 | 9.30 | 10.90 | 15.20 | 9859 |


## prio0

- **Log:** `play-1796481476.log`
- **Ventana:** 11:38:04.301 → 12:08:07.683 (30.1 min)
- **Muestras:** 353 totales; 326 con draws ≥ 500; 317 con `pipe=0`
- **Notas:** VICTORY_TITLE_PRIORITY_MAX=0

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.60 / 19.70 / 24.23 |
| Draws medios | 5201.96 |
| prep / thin / idle | 9.36 / 7.25 / 17.73 ms |
| prep/draw / thin/draw | 1.80 / 1.39 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.60 / 19.70 |
| prep/draw / thin/draw limpio | 1.80 / 1.39 µs |
| GPU | 0.47 ms |
| Pipelines | 4648 desde caché del driver, 1 recompiladas por el driver, 81 creadas desde caché, **19 frescas** (57.40 s, la más larga 8902.00 ms) |
| First binds | 5657 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:06:10.181 | 15.60 | 64.00 | 16.20 | 16.70 | 13.60 | 9664 |
| 11:58:55.482 | 17.50 | 57.30 | 11.40 | 15.40 | 19.20 | 11981 |
| 12:01:13.586 | 17.50 | 57.20 | 13.20 | 18.90 | 17.50 | 8900 |
| 12:07:47.194 | 17.80 | 56.10 | 10.10 | 8.80 | 23.80 | 9194 |
| 11:58:50.285 | 17.90 | 55.70 | 11.20 | 15.70 | 22.60 | 11457 |


## prio0-dense

- **Log:** `play-1796483344.log`
- **Ventana:** 12:09:15.405 → 12:11:34.265 (2.3 min)
- **Muestras:** 28 totales; 19 con draws ≥ 500; 19 con `pipe=0`
- **Notas:** VICTORY_TITLE_PRIORITY_MAX=0

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 21.50 / 18.30 / 21.47 |
| Draws medios | 9243.58 |
| prep / thin / idle | 9.93 / 12.87 / 16.15 ms |
| prep/draw / thin/draw | 1.07 / 1.39 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 21.50 / 18.30 |
| prep/draw / thin/draw limpio | 1.07 / 1.39 µs |
| GPU | 0.83 ms |
| Pipelines | 4344 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3137 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:10:01.932 | 14.80 | 67.70 | 12.70 | 36.70 | 4.80 | 14065 |
| 12:10:07.085 | 18.30 | 54.60 | 10.70 | 18.30 | 17.50 | 13992 |
| 12:11:34.265 | 18.90 | 53.00 | 14.00 | 13.70 | 11.10 | 11062 |
| 12:10:53.259 | 21.10 | 47.30 | 9.80 | 12.00 | 17.60 | 9353 |
| 12:11:08.718 | 21.20 | 47.10 | 9.70 | 10.90 | 19.40 | 9352 |


## prio1-dense

- **Log:** `play-1796483513.log`
- **Ventana:** 12:11:59.775 → 12:14:33.595 (2.6 min)
- **Muestras:** 31 totales; 21 con draws ≥ 500; 21 con `pipe=0`
- **Notas:** VICTORY_TITLE_PRIORITY_MAX=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 22.00 / 20.30 / 21.25 |
| Draws medios | 8810.14 |
| prep / thin / idle | 11.38 / 28.41 / 20.07 ms |
| prep/draw / thin/draw | 1.29 / 3.22 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 22.00 / 20.40 |
| prep/draw / thin/draw limpio | 0.99 / 1.13 µs |
| GPU | 0.80 ms |
| Pipelines | 4409 desde caché del driver, 0 recompiladas por el driver, 1 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3177 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:12:51.367 | 1.50 | 652.00 | 60.80 | 392.90 | 20.80 | 4429 |
| 12:12:56.478 | 19.00 | 52.80 | 9.50 | 17.30 | 19.00 | 13572 |
| 12:14:13.021 | 20.30 | 49.20 | 9.30 | 11.20 | 21.90 | 10705 |
| 12:14:07.920 | 20.40 | 48.90 | 9.40 | 11.40 | 22.10 | 10701 |
| 12:13:22.026 | 21.30 | 46.90 | 9.80 | 11.70 | 19.10 | 10058 |


## gpu-ro-dense

- **Log:** `play-1796483758.log`
- **Ventana:** 12:16:04.940 → 12:18:32.258 (2.5 min)
- **Muestras:** 29 totales; 22 con draws ≥ 500; 21 con `pipe=0`
- **Notas:** VICTORY_GPU_RO_SKIP=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.70 / 20.90 / 22.50 |
| Draws medios | 8610.38 |
| prep / thin / idle | 9.79 / 22.76 / 12.08 ms |
| prep/draw / thin/draw | 1.14 / 2.64 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 23.70 / 21.20 |
| prep/draw / thin/draw limpio | 1.02 / 1.89 µs |
| GPU | 0.63 ms |
| Pipelines | 4343 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3154 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:16:44.958 | 3.10 | 319.80 | 23.30 | 139.40 | 25.50 | 1863 |
| 12:16:50.091 | 19.20 | 52.00 | 10.90 | 25.30 | 11.10 | 14205 |
| 12:18:32.258 | 20.90 | 48.00 | 10.40 | 19.10 | 12.10 | 12347 |
| 12:18:22.027 | 21.20 | 47.20 | 10.40 | 19.10 | 12.50 | 12495 |
| 12:18:27.176 | 21.40 | 46.80 | 10.50 | 20.40 | 9.90 | 12397 |


## cardsteps-dense

- **Log:** `play-1796483993.log`
- **Ventana:** 12:20:00.298 → 12:23:06.375 (3.1 min)
- **Muestras:** 37 totales; 30 con draws ≥ 500; 30 con `pipe=0`
- **Notas:** VICTORY_CARD_STEPS=2

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.20 / 20.80 / 22.54 |
| Draws medios | 8168.20 |
| prep / thin / idle | 9.66 / 23.02 / 14.10 ms |
| prep/draw / thin/draw | 1.18 / 2.82 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 23.20 / 20.80 |
| prep/draw / thin/draw limpio | 1.04 / 1.85 µs |
| GPU | 0.61 ms |
| Pipelines | 4339 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3150 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:20:38.544 | 1.80 | 563.80 | 38.40 | 243.90 | 28.70 | 3822 |
| 12:20:43.620 | 19.50 | 51.40 | 11.30 | 25.30 | 6.20 | 14035 |
| 12:22:20.235 | 20.60 | 48.50 | 10.00 | 22.70 | 10.20 | 12415 |
| 12:22:15.099 | 20.80 | 48.00 | 9.70 | 21.30 | 10.80 | 12469 |
| 12:22:25.339 | 20.90 | 47.80 | 9.60 | 18.60 | 15.50 | 12281 |


## texstage-dense

- **Log:** `play-1796484300.log`
- **Ventana:** 12:25:07.344 → 12:28:31.715 (3.4 min)
- **Muestras:** 41 totales; 29 con draws ≥ 500; 29 con `pipe=0`
- **Notas:** VICTORY_TEXTURE_STAGE_MS=24

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 24.50 / 20.20 / 23.78 |
| Draws medios | 8134.38 |
| prep / thin / idle | 8.52 / 16.47 / 11.30 ms |
| prep/draw / thin/draw | 1.05 / 2.02 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 24.50 / 20.20 |
| prep/draw / thin/draw limpio | 1.05 / 2.02 µs |
| GPU | 0.74 ms |
| Pipelines | 4339 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3102 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:26:09.025 | 16.50 | 60.60 | 12.20 | 33.30 | 5.00 | 13883 |
| 12:26:14.175 | 19.20 | 52.10 | 12.60 | 23.10 | 6.90 | 14435 |
| 12:27:56.124 | 20.20 | 49.50 | 11.50 | 17.80 | 12.20 | 12277 |
| 12:27:45.994 | 20.50 | 48.90 | 9.80 | 21.20 | 11.70 | 12414 |
| 12:28:01.180 | 20.80 | 48.10 | 10.00 | 18.20 | 13.70 | 12243 |


## cardmin-dense

- **Log:** `play-1796484675.log`
- **Ventana:** 12:31:22.363 → 12:42:06.377 (10.7 min)
- **Muestras:** 127 totales; 105 con draws ≥ 500; 105 con `pipe=0`
- **Notas:** VICTORY_CARD_BUFFERS_MIN_KB=64

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 26.00 / 22.70 / 25.95 |
| Draws medios | 7521.81 |
| prep / thin / idle | 9.72 / 10.89 / 9.59 ms |
| prep/draw / thin/draw | 1.29 / 1.45 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 26.00 / 22.70 |
| prep/draw / thin/draw limpio | 1.29 / 1.45 µs |
| GPU | 0.38 ms |
| Pipelines | 4336 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3146 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:33:15.804 | 12.50 | 80.30 | 19.20 | 45.40 | 3.80 | 14169 |
| 12:33:20.906 | 19.90 | 50.20 | 12.10 | 21.80 | 8.50 | 13877 |
| 12:39:12.794 | 20.70 | 48.20 | 12.80 | 15.80 | 9.20 | 8705 |
| 12:37:41.128 | 21.60 | 46.30 | 12.60 | 16.50 | 9.90 | 10352 |
| 12:41:40.842 | 21.90 | 45.60 | 12.70 | 16.20 | 9.70 | 10307 |


## cardall-dense

- **Log:** `play-1796485421.log`
- **Ventana:** 12:43:49.206 → 12:46:59.937 (3.2 min)
- **Muestras:** 38 totales; 31 con draws ≥ 500; 31 con `pipe=0`
- **Notas:** VICTORY_CARD_ALL=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 29.60 / 23.20 / 27.15 |
| Draws medios | 6397.94 |
| prep / thin / idle | 9.70 / 10.00 / 13.62 ms |
| prep/draw / thin/draw | 1.52 / 1.56 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 29.70 / 23.30 |
| prep/draw / thin/draw limpio | 1.40 / 0.97 µs |
| GPU | 0.20 ms |
| Pipelines | 4342 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3050 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:44:26.668 | 3.90 | 254.10 | 24.80 | 118.50 | 25.50 | 1351 |
| 12:44:36.890 | 19.70 | 50.80 | 5.50 | 3.90 | 26.70 | 1532 |
| 12:44:31.788 | 20.20 | 49.60 | 13.90 | 16.60 | 6.80 | 11777 |
| 12:45:58.692 | 23.20 | 43.00 | 10.70 | 14.60 | 7.80 | 10380 |
| 12:46:59.937 | 23.30 | 42.90 | 12.10 | 13.00 | 10.10 | 10342 |


## lanecore-dense

- **Log:** `play-1796485686.log`
- **Ventana:** 12:48:13.530 → 12:50:53.049 (2.7 min)
- **Muestras:** 32 totales; 23 con draws ≥ 500; 23 con `pipe=0`
- **Notas:** VICTORY_LANE_CORE=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 25.20 / 20.90 / 25.08 |
| Draws medios | 6617.96 |
| prep / thin / idle | 9.44 / 12.60 / 8.03 ms |
| prep/draw / thin/draw | 1.43 / 1.90 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 25.20 / 20.90 |
| prep/draw / thin/draw limpio | 1.43 / 1.90 µs |
| GPU | 0.03 ms |
| Pipelines | 4343 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2978 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:49:00.660 | 10.50 | 95.20 | 18.60 | 49.60 | 11.70 | 12112 |
| 12:49:05.824 | 19.70 | 50.80 | 12.50 | 17.10 | 9.40 | 11587 |
| 12:49:56.903 | 20.90 | 47.80 | 10.20 | 18.60 | 8.10 | 8862 |
| 12:50:02.001 | 21.80 | 46.00 | 9.80 | 12.90 | 11.40 | 8953 |
| 12:49:10.927 | 24.00 | 41.70 | 9.60 | 13.60 | 5.00 | 5648 |


## lodagr-dense

- **Log:** `play-1796485913.log`
- **Ventana:** 12:52:00.375 → 12:54:06.268 (2.1 min)
- **Muestras:** 25 totales; 18 con draws ≥ 500; 18 con `pipe=0`
- **Notas:** VICTORY_LOD_SCALE=0.45; VICTORY_SMALL_CULL=2.8

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 20.90 / 27.46 |
| Draws medios | 5619.61 |
| prep / thin / idle | 10.00 / 15.18 / 19.34 ms |
| prep/draw / thin/draw | 1.78 / 2.70 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 30.00 / 26.20 |
| prep/draw / thin/draw limpio | 1.47 / 0.50 µs |
| GPU | 0.09 ms |
| Pipelines | 4337 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 2948 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 12:52:39.206 | 2.30 | 440.70 | 35.50 | 224.20 | 23.50 | 2681 |
| 12:52:44.328 | 20.90 | 47.80 | 11.20 | 15.70 | 8.20 | 11636 |
| 12:54:06.268 | 26.20 | 38.20 | 10.00 | 9.10 | 10.70 | 7396 |
| 12:54:01.157 | 27.00 | 37.00 | 11.40 | 9.30 | 6.10 | 7380 |
| 12:52:49.429 | 27.40 | 36.50 | 5.40 | 3.20 | 20.60 | 2360 |


## postmerge-dense

- **Log:** `play-1796487660.log`
- **Ventana:** 13:21:07.562 → 13:22:16.231 (1.1 min)
- **Muestras:** 14 totales; 5 con draws ≥ 500; 5 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 21.80 / 1.20 / 17.46 |
| Draws medios | 5715.40 |
| prep / thin / idle | 31.32 / 86.44 / 14.42 ms |
| prep/draw / thin/draw | 5.48 / 15.12 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 22.10 / 18.70 |
| prep/draw / thin/draw limpio | 2.10 / 1.79 µs |
| GPU | 0.00 ms |
| Pipelines | 2025 desde caché del driver, 0 recompiladas por el driver, 676 creadas desde caché, **596 frescas** (441.80 s, la más larga 18980.00 ms) |
| First binds | 2966 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:21:50.610 | 1.20 | 845.00 | 102.70 | 386.40 | 35.50 | 2929 |
| 13:21:55.719 | 18.70 | 53.50 | 13.70 | 18.30 | 8.60 | 10269 |
| 13:22:11.111 | 21.80 | 45.80 | 12.50 | 11.20 | 11.70 | 5407 |
| 13:22:06.025 | 22.10 | 45.20 | 16.10 | 7.70 | 7.10 | 5034 |
| 13:22:16.231 | 23.50 | 42.50 | 11.60 | 8.60 | 9.20 | 4938 |


## postmerge2-dense

- **Log:** `play-1796488202.log`
- **Ventana:** 13:30:09.790 → 13:32:18.889 (2.2 min)
- **Muestras:** 26 totales; 12 con draws ≥ 500; 12 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 28.60 / 29.73 |
| Draws medios | 4351.75 |
| prep / thin / idle | 8.97 / 1.45 / 19.71 ms |
| prep/draw / thin/draw | 2.06 / 0.33 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 30.00 / 28.60 |
| prep/draw / thin/draw limpio | 2.06 / 0.33 µs |
| GPU | 0.00 ms |
| Pipelines | 4348 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **1 frescas** (0.20 s, la más larga 196.00 ms) |
| First binds | 2871 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:31:43.130 | 27.80 | 35.90 | 10.90 | 4.00 | 16.30 | 4604 |
| 13:32:13.802 | 28.60 | 34.90 | 10.10 | 5.40 | 9.50 | 5630 |
| 13:32:03.594 | 29.90 | 33.40 | 9.40 | 2.40 | 17.80 | 5415 |
| 13:31:27.726 | 29.90 | 33.40 | 4.80 | 0.90 | 26.10 | 692 |
| 13:31:58.456 | 30.00 | 33.30 | 9.60 | 0.40 | 20.80 | 5522 |


## visual-stock

- **Log:** `play-1796488425.log`
- **Ventana:** 13:33:53.830 → 13:35:02.714 (1.1 min)
- **Muestras:** 14 totales; 6 con draws ≥ 500; 6 con `pipe=0`
- **Notas:** VICTORY_TEXTURE_STAGE_MS=250; VICTORY_CARD_ALL=0; VICTORY_CARD_BUFFERS_MIN_KB=256; VICTORY_INPLACE=0; VICTORY_THIN_SPLIT=0

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 27.50 / 2.00 / 23.63 |
| Draws medios | 4147.00 |
| prep / thin / idle | 16.63 / 37.90 / 12.65 ms |
| prep/draw / thin/draw | 4.01 / 9.14 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 27.50 / 26.00 |
| prep/draw / thin/draw limpio | 2.06 / 2.36 µs |
| GPU | 0.00 ms |
| Pipelines | 4337 desde caché del driver, 0 recompiladas por el driver, 0 creadas desde caché, **1 frescas** (0.40 s, la más larga 431.00 ms) |
| First binds | 2847 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:34:32.091 | 2.00 | 488.20 | 49.80 | 170.10 | 28.20 | 634 |
| 13:35:02.714 | 26.00 | 38.50 | 10.40 | 19.80 | 2.10 | 5792 |
| 13:34:52.548 | 26.30 | 38.00 | 10.40 | 20.00 | 1.40 | 6565 |
| 13:34:57.647 | 27.50 | 36.40 | 10.80 | 16.60 | 2.40 | 5938 |
| 13:34:47.434 | 30.00 | 33.40 | 10.10 | 0.90 | 19.20 | 4224 |


## visual-taaoff

- **Log:** `play-1796488610.log`
- **Ventana:** 13:36:57.167 → 13:39:26.814 (2.5 min)
- **Muestras:** 30 totales; 17 con draws ≥ 500; 12 con `pipe=0`
- **Notas:** VICTORY_TITLE_QUALITY=taa=0; VICTORY_DOF=0; VICTORY_LOD_SCALE=0.5; VICTORY_SMALL_CULL=2.5

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 24.00 / 21.70 / 22.79 |
| Draws medios | 5229.42 |
| prep / thin / idle | 18.71 / 39.63 / 10.57 ms |
| prep/draw / thin/draw | 3.58 / 7.58 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 24.00 / 21.80 |
| prep/draw / thin/draw limpio | 2.40 / 1.27 µs |
| GPU | 0.00 ms |
| Pipelines | 4463 desde caché del driver, 0 recompiladas por el driver, 5 creadas desde caché, **8 frescas** (10.50 s, la más larga 5398.00 ms) |
| First binds | 3625 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:38:04.717 | 1.20 | 803.30 | 76.40 | 397.50 | 31.20 | 1171 |
| 13:39:16.548 | 20.90 | 47.90 | 16.90 | 9.50 | 10.10 | 6911 |
| 13:38:45.586 | 21.70 | 46.20 | 13.30 | 12.00 | 6.20 | 5421 |
| 13:39:06.094 | 21.80 | 45.90 | 16.40 | 8.00 | 7.10 | 7529 |
| 13:38:35.404 | 22.30 | 44.80 | 15.30 | 9.10 | 7.10 | 6511 |


## drive-lodbias

- **Log:** `play-1796488884.log`
- **Ventana:** 13:41:30.932 → 13:43:45.642 (2.2 min)
- **Muestras:** 27 totales; 17 con draws ≥ 500; 13 con `pipe=0`
- **Notas:** VICTORY_VEHICLE_LOD_BIAS=1.5

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 20.90 / 17.70 / 21.31 |
| Draws medios | 6923.85 |
| prep / thin / idle | 17.68 / 11.13 / 7.38 ms |
| prep/draw / thin/draw | 2.55 / 1.61 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 20.90 / 17.70 |
| prep/draw / thin/draw limpio | 2.55 / 1.61 µs |
| GPU | 0.03 ms |
| Pipelines | 4469 desde caché del driver, 0 recompiladas por el driver, 1 creadas desde caché, **6 frescas** (11.30 s, la más larga 4598.00 ms) |
| First binds | 3717 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:43:25.153 | 12.70 | 78.70 | 23.70 | 20.70 | 9.60 | 9109 |
| 13:43:19.959 | 14.70 | 68.20 | 25.90 | 21.00 | 9.30 | 10170 |
| 13:43:45.642 | 17.70 | 56.40 | 21.70 | 14.90 | 7.50 | 9243 |
| 13:42:59.370 | 19.60 | 51.00 | 20.80 | 8.00 | 9.00 | 7258 |
| 13:43:04.597 | 19.60 | 50.90 | 18.60 | 13.60 | 6.70 | 7480 |


## prs-dense

- **Log:** `play-1796489605.log`
- **Ventana:** 13:53:31.992 → 13:55:46.836 (2.2 min)
- **Muestras:** 27 totales; 14 con draws ≥ 500; 11 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.50 / 20.00 / 24.19 |
| Draws medios | 5950.00 |
| prep / thin / idle | 14.56 / 7.67 / 8.43 ms |
| prep/draw / thin/draw | 2.45 / 1.29 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.50 / 20.00 |
| prep/draw / thin/draw limpio | 2.45 / 1.29 µs |
| GPU | 0.14 ms |
| Pipelines | 583 desde caché del driver, 0 recompiladas por el driver, 3887 creadas desde caché, **6 frescas** (11.00 s, la más larga 4978.00 ms) |
| First binds | 3606 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:54:45.350 | 18.80 | 53.20 | 15.80 | 12.40 | 8.40 | 7604 |
| 13:55:10.890 | 20.00 | 50.00 | 18.50 | 9.60 | 9.30 | 6996 |
| 13:55:26.259 | 21.50 | 46.50 | 17.10 | 10.40 | 6.10 | 7208 |
| 13:55:16.040 | 22.80 | 43.90 | 18.90 | 7.30 | 5.40 | 7040 |
| 13:55:31.465 | 23.20 | 43.10 | 16.40 | 10.30 | 5.70 | 7361 |


## inplace2-dense

- **Log:** `play-1796490103.log`
- **Ventana:** 14:01:50.070 → 14:09:59.805 (8.2 min)
- **Muestras:** 96 totales; 10 con draws ≥ 500; 9 con `pipe=0`
- **Notas:** VICTORY_INPLACE=2

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 24.60 / 21.80 / 25.07 |
| Draws medios | 6393.11 |
| prep / thin / idle | 15.22 / 7.38 / 7.58 ms |
| prep/draw / thin/draw | 2.38 / 1.15 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 24.60 / 21.80 |
| prep/draw / thin/draw limpio | 2.38 / 1.15 µs |
| GPU | 0.14 ms |
| Pipelines | 4422 desde caché del driver, 0 recompiladas por el driver, 9 creadas desde caché, **1 frescas** (2.20 s, la más larga 2219.00 ms) |
| First binds | 3340 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 14:09:34.111 | 21.80 | 45.80 | 20.80 | 7.80 | 6.60 | 6855 |
| 14:09:28.955 | 23.00 | 43.50 | 17.20 | 8.90 | 4.60 | 6923 |
| 14:09:59.805 | 23.40 | 42.70 | 18.70 | 9.20 | 7.40 | 8110 |
| 14:09:54.651 | 23.70 | 42.30 | 16.70 | 9.00 | 6.80 | 8224 |
| 14:09:13.552 | 23.80 | 42.00 | 5.30 | 1.60 | 23.30 | 1175 |


## mapranges-dense

- **Log:** `play-1796491258.log`
- **Ventana:** 14:21:10.034 → 14:23:44.665 (2.6 min)
- **Muestras:** 31 totales; 22 con draws ≥ 500; 18 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 23.70 / 20.20 / 23.96 |
| Draws medios | 6310.83 |
| prep / thin / idle | 16.31 / 7.28 / 7.33 ms |
| prep/draw / thin/draw | 2.58 / 1.15 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 23.70 / 20.20 |
| prep/draw / thin/draw limpio | 2.58 / 1.15 µs |
| GPU | 0.06 ms |
| Pipelines | 4459 desde caché del driver, 0 recompiladas por el driver, 33 creadas desde caché, **8 frescas** (19.80 s, la más larga 5994.00 ms) |
| First binds | 3681 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 14:22:37.869 | 18.80 | 53.10 | 19.20 | 10.20 | 6.90 | 8063 |
| 14:23:24.231 | 18.80 | 53.30 | 22.10 | 8.70 | 7.70 | 7125 |
| 14:23:19.119 | 19.80 | 50.60 | 22.30 | 12.30 | 2.70 | 6950 |
| 14:23:29.349 | 20.20 | 49.60 | 16.10 | 10.40 | 12.40 | 5667 |
| 14:22:43.051 | 20.60 | 48.50 | 19.50 | 10.10 | 6.60 | 6632 |



## pgo-dense

- **Log:** `play-1796493459.log`
- **Ventana:** 14:57:46.767 → 15:06:38.284 (8.9 min)
- **Muestras:** 105 totales; 85 con draws ≥ 500; 84 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 26.50 / 24.80 / 25.90 |
| Draws medios | 7601.37 |
| prep / thin / idle | 14.88 / 7.90 / 9.37 ms |
| prep/draw / thin/draw | 1.96 / 1.04 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 26.50 / 24.80 |
| prep/draw / thin/draw limpio | 1.77 / 0.79 µs |
| GPU | 0.37 ms |
| Pipelines | 4446 desde caché del driver, 0 recompiladas por el driver, 7 creadas desde caché, **2 frescas** (2.70 s, la más larga 2561.00 ms) |
| First binds | 3297 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 14:59:29.651 | 1.30 | 752.70 | 121.60 | 160.70 | 30.00 | 934 |
| 15:06:22.919 | 16.70 | 60.00 | 22.80 | 4.50 | 11.20 | 6257 |
| 15:05:37.130 | 23.10 | 43.40 | 18.60 | 6.30 | 8.30 | 7988 |
| 15:05:31.957 | 23.40 | 42.70 | 15.00 | 6.40 | 10.80 | 8231 |
| 15:00:05.829 | 23.40 | 42.80 | 14.80 | 7.90 | 7.30 | 8107 |



## sync-dense

- **Log:** `play-1796574748.log`
- **Ventana:** 13:32:35.746 → 13:47:54.736 (15.3 min)
- **Muestras:** 179 totales; 102 con draws ≥ 500; 2 con `pipe=0`
- **Notas:** sin overrides

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 28.30 / 24.30 / 26.30 |
| Draws medios | 6390.00 |
| prep / thin / idle | 15.45 / 8.85 / 5.70 ms |
| prep/draw / thin/draw | 2.42 / 1.38 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 28.30 / 24.30 |
| prep/draw / thin/draw limpio | 2.42 / 1.38 µs |
| GPU | 0.00 ms |
| Pipelines | 1551 desde caché del driver, 559 recompiladas por el driver, 766 creadas desde caché, **1564 frescas** (3759.50 s, la más larga 26871.00 ms) |
| First binds | 3386 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:47:29.009 | 21.00 | 47.50 | 18.10 | 15.90 | 5.50 | 7787 |
| 13:47:13.573 | 21.20 | 47.30 | 20.20 | 8.00 | 12.40 | 6384 |
| 13:47:44.519 | 21.70 | 46.00 | 20.00 | 12.00 | 6.20 | 6337 |
| 13:33:28.446 | 22.20 | 45.00 | 13.20 | 9.00 | 7.40 | 6429 |
| 13:47:39.363 | 23.00 | 43.50 | 17.40 | 12.50 | 6.40 | 7510 |


## sync-bench

- **Log:** `play-1796576345.log`
- **Ventana:** 13:59:14.013 → 14:00:43.724 (1.5 min)
- **Muestras:** 18 totales; 12 con draws ≥ 500; 12 con `pipe=0`
- **Notas:** VICTORY_BENCH=builtin:cruise

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 27.40 / 20.20 / 24.08 |
| Draws medios | 2696.75 |
| prep / thin / idle | 77.12 / 462.08 / 15.02 ms |
| prep/draw / thin/draw | 28.60 / 171.35 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 27.40 / 20.80 |
| prep/draw / thin/draw limpio | 4.81 / 1.98 µs |
| GPU | 0.00 ms |
| Pipelines | 1763 desde caché del driver, 495 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3303 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 13:59:47.288 | 0.10 | 7773.20 | 798.30 | 5492.60 | 42.70 | 5928 |
| 14:00:18.104 | 20.20 | 49.40 | 17.60 | 5.90 | 14.50 | 2533 |
| 14:00:43.724 | 20.80 | 48.10 | 18.40 | 6.30 | 10.40 | 1736 |
| 13:59:57.553 | 20.90 | 47.90 | 8.40 | 11.30 | 21.60 | 1030 |
| 13:59:52.430 | 23.70 | 42.20 | 13.80 | 5.60 | 6.10 | 6632 |


## sync-bench-wait

- **Log:** `play-1796576482.log`
- **Ventana:** 14:01:36.649 → 14:05:27.333 (3.8 min)
- **Muestras:** 45 totales; 38 con draws ≥ 500; 38 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 25.40 / 29.23 |
| Draws medios | 3198.63 |
| prep / thin / idle | 11.12 / 1.19 / 18.63 ms |
| prep/draw / thin/draw | 3.48 / 0.37 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 30.00 / 25.40 |
| prep/draw / thin/draw limpio | 3.48 / 0.37 µs |
| GPU | 0.00 ms |
| Pipelines | 3480 desde caché del driver, 410 recompiladas por el driver, 0 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3188 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 14:05:27.333 | 18.90 | 53.00 | 20.20 | 11.60 | 11.20 | 5523 |
| 14:02:12.265 | 21.80 | 45.90 | 13.30 | 11.00 | 10.90 | 7715 |
| 14:05:22.119 | 25.10 | 39.90 | 13.20 | 4.80 | 13.70 | 2523 |
| 14:05:01.613 | 25.40 | 39.40 | 16.10 | 4.60 | 13.00 | 3113 |
| 14:05:16.995 | 29.60 | 33.80 | 10.40 | 0.40 | 19.90 | 2626 |


## batch1-bench

- **Log:** `play-1796577417.log`
- **Ventana:** 14:17:06.808 → 14:20:57.513 (3.8 min)
- **Muestras:** 44 totales; 38 con draws ≥ 500; 38 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 25.90 / 28.00 |
| Draws medios | 3604.95 |
| prep / thin / idle | 16.09 / 29.29 / 17.46 ms |
| prep/draw / thin/draw | 4.46 / 8.12 µs |
| Hitches ≥100 ms | 2 |
| FPS p50 / p10 limpio | 30.00 / 29.00 |
| prep/draw / thin/draw limpio | 3.57 / 0.22 µs |
| GPU | 0.00 ms |
| Pipelines | 3611 desde caché del driver, 189 recompiladas por el driver, 295 creadas desde caché, **1 frescas** (0.70 s, la más larga 650.00 ms) |
| First binds | 3250 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 14:17:37.550 | 0.90 | 1135.10 | 137.30 | 674.90 | 33.70 | 1548 |
| 14:17:51.484 | 2.20 | 448.30 | 20.70 | 410.70 | 8.20 | 8597 |
| 14:17:42.931 | 16.50 | 60.70 | 26.90 | 7.50 | 6.60 | 6978 |
| 14:20:57.513 | 25.90 | 38.70 | 18.20 | 8.70 | 3.60 | 5104 |
| 14:20:52.370 | 29.00 | 34.50 | 13.40 | 2.80 | 12.10 | 2596 |

## pin2-batch1

- **Log:** `play-1796580863.log`
- **Ventana:** 15:14:32.517 → 15:18:21.488 (3.8 min)
- **Muestras:** 45 totales; 40 con draws ≥ 500; 37 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 25.50 / 29.19 |
| Draws medios | 3822.24 |
| prep / thin / idle | 11.86 / 1.08 / 18.52 ms |
| prep/draw / thin/draw | 3.10 / 0.28 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 30.00 / 25.50 |
| prep/draw / thin/draw limpio | 3.10 / 0.28 µs |
| GPU | 0.00 ms |
| Pipelines | 4390 desde caché del driver, 5 recompiladas por el driver, 5 creadas desde caché, **1 frescas** (0.80 s, la más larga 807.00 ms) |
| First binds | 3497 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 15:17:55.899 | 20.40 | 48.90 | 23.40 | 10.20 | 8.10 | 5608 |
| 15:18:16.358 | 20.70 | 48.20 | 19.90 | 7.00 | 10.60 | 7976 |
| 15:15:06.560 | 21.80 | 45.90 | 5.70 | 1.50 | 25.40 | 982 |
| 15:18:01.006 | 21.90 | 45.60 | 22.20 | 8.90 | 8.50 | 7889 |
| 15:15:01.432 | 24.50 | 40.80 | 16.30 | 12.00 | 6.10 | 8314 |


## pin2-pgo2

- **Log:** `play-1796581107.log`
- **Ventana:** 15:18:37.140 → 15:22:26.062 (3.8 min)
- **Muestras:** 45 totales; 41 con draws ≥ 500; 41 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 23.10 / 28.23 |
| Draws medios | 3898.71 |
| prep / thin / idle | 12.59 / 5.65 / 19.00 ms |
| prep/draw / thin/draw | 3.23 / 1.45 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 30.00 / 25.10 |
| prep/draw / thin/draw limpio | 3.06 / 0.28 µs |
| GPU | 0.00 ms |
| Pipelines | 4389 desde caché del driver, 5 recompiladas por el driver, 5 creadas desde caché, **2 frescas** (0.50 s, la más larga 228.00 ms) |
| First binds | 3461 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 15:19:00.945 | 3.50 | 284.30 | 28.40 | 186.90 | 27.80 | 515 |
| 15:22:05.457 | 18.00 | 55.40 | 24.20 | 3.90 | 10.30 | 7761 |
| 15:19:11.240 | 21.30 | 47.00 | 7.40 | 3.60 | 24.00 | 1727 |
| 15:22:00.317 | 21.60 | 46.30 | 24.30 | 6.50 | 7.60 | 5685 |
| 15:22:20.858 | 23.10 | 43.40 | 20.60 | 5.50 | 9.30 | 7562 |


## pgo-record-pin

- **Log:** `play-1796581628.log`
- **Ventana:** 15:27:19.032 → 15:31:15.466 (3.9 min)
- **Muestras:** 47 totales; 38 con draws ≥ 500; 38 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml; VICTORY_FRAME_INTERVAL_MS=0; VICTORY_BENCH_CLEAN_EXIT=1

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 26.80 / 22.40 / 26.24 |
| Draws medios | 3772.34 |
| prep / thin / idle | 17.31 / 5.72 / 6.62 ms |
| prep/draw / thin/draw | 4.59 / 1.52 µs |
| Hitches ≥100 ms | 0 |
| FPS p50 / p10 limpio | 26.80 / 22.40 |
| prep/draw / thin/draw limpio | 4.59 / 1.52 µs |
| GPU | 0.00 ms |
| Pipelines | 4389 desde caché del driver, 0 recompiladas por el driver, 6 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3149 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 15:28:01.389 | 17.90 | 55.80 | 23.20 | 15.30 | 9.20 | 7900 |
| 15:30:54.994 | 19.90 | 50.20 | 23.90 | 9.90 | 6.50 | 6449 |
| 15:30:49.832 | 21.70 | 46.10 | 24.70 | 6.90 | 5.70 | 5420 |
| 15:31:05.189 | 22.40 | 44.70 | 12.70 | 11.90 | 10.00 | 4785 |
| 15:31:15.466 | 23.90 | 41.80 | 16.60 | 9.20 | 7.10 | 3543 |


## pin2-pgo2b

- **Log:** `play-1796582294.log`
- **Ventana:** 15:38:23.260 → 15:42:12.122 (3.8 min)
- **Muestras:** 45 totales; 41 con draws ≥ 500; 41 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 24.50 / 28.30 |
| Draws medios | 5863.05 |
| prep / thin / idle | 23.69 / 81.35 / 18.57 ms |
| prep/draw / thin/draw | 4.04 / 13.87 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 30.00 / 25.40 |
| prep/draw / thin/draw limpio | 2.06 / 0.31 µs |
| GPU | 0.00 ms |
| Pipelines | 4416 desde caché del driver, 2 recompiladas por el driver, 8 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3543 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 15:38:47.368 | 0.20 | 4508.20 | 518.30 | 3267.30 | 13.10 | 20359 |
| 15:41:51.671 | 21.10 | 47.30 | 20.90 | 8.60 | 9.00 | 8464 |
| 15:42:07.006 | 21.70 | 46.20 | 20.60 | 6.50 | 8.40 | 8146 |
| 15:38:52.520 | 24.40 | 41.00 | 12.10 | 11.00 | 14.40 | 11270 |
| 15:38:57.652 | 24.50 | 40.90 | 3.30 | 6.70 | 28.80 | 988 |


## pin2-pgo2b-2

- **Log:** `play-1796582556.log`
- **Ventana:** 15:42:45.504 → 15:46:33.932 (3.8 min)
- **Muestras:** 45 totales; 41 con draws ≥ 500; 40 con `pipe=0`
- **Notas:** VICTORY_BENCH=C:\Games\ReVIctory-Src\tools\bench-cruise-wait.toml

| Métrica | Valor |
|---|---:|
| FPS p50 / p10 / medio | 30.00 / 24.70 / 28.38 |
| Draws medios | 3826.78 |
| prep / thin / idle | 13.26 / 12.88 / 19.25 ms |
| prep/draw / thin/draw | 3.47 / 3.37 µs |
| Hitches ≥100 ms | 1 |
| FPS p50 / p10 limpio | 30.00 / 24.70 |
| prep/draw / thin/draw limpio | 3.08 / 0.22 µs |
| GPU | 0.00 ms |
| Pipelines | 4392 desde caché del driver, 6 recompiladas por el driver, 3 creadas desde caché, **0 frescas** (0.00 s, la más larga 0.00 ms) |
| First binds | 3481 |

**Peores frames:**

| Hora | FPS | ms | prep | thin | idle | draws |
|---|---:|---:|---:|---:|---:|---:|
| 15:43:08.815 | 1.40 | 695.20 | 62.60 | 481.70 | 29.50 | 1392 |
| 15:43:19.028 | 21.70 | 46.00 | 6.80 | 1.70 | 22.80 | 1440 |
| 15:46:08.337 | 22.50 | 44.40 | 25.40 | 3.40 | 7.40 | 5839 |
| 15:43:13.889 | 24.60 | 40.70 | 12.80 | 9.10 | 8.50 | 8224 |
| 15:46:33.932 | 24.70 | 40.50 | 20.10 | 4.60 | 8.80 | 5424 |

