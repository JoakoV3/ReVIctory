# etlprof — perfil de CPU desde una traza WPR

El `xperf` del Windows Performance Toolkit instalado (10.0.19041, 2020) no puede
procesar las trazas que graba el `wpr` de Windows 11 actual: falla con
`0x80070032` en un evento del proveedor `a669021c…`. `etlprof` lee la traza con
la API de consumo de ETW (`OpenTrace`/`ProcessTrace`) y resuelve símbolos con
`dbghelp`, sin depender de WPA/xperf.

## Uso

1. Grabar con `tools\profile-run.ps1` (PowerShell como administrador; el juego
   lanzado **sin** elevar, ver ese script). Deja la traza y una copia del
   `victory.exe`/`.pdb` que corrió en `C:\Games\victory-prof\`.
2. Compilar y correr (desde esta carpeta):

```powershell
cargo build --release
.\target\release\etlprof.exe C:\Games\victory-prof\<traza>.etl victory.exe C:\Games\victory-prof\victory.exe 60 folded.txt > perfil.txt
```

Argumentos: traza, nombre del exe, ruta del exe **idéntico** al que corrió (sus
símbolos), cuántas filas por tabla, y opcionalmente un archivo de pilas
"folded" (`raíz;...;hoja cuenta`). Procesar 4–8 GB tarda unos minutos.

## Qué imprime

- Núcleos ocupados por segundo y, en los segundos de juego (≥ 6 núcleos), cada
  hilo: % de un núcleo (media y p90), % en kernel y su función raíz.
- Cambios de contexto por segundo por motivo (`WrYieldExecution`,
  `WrAlertByThreadId`, …) y por hilo.
- Pilas de los `yield` (`WrYieldExecution`) agrupadas por los primeros frames
  del motor.
- Exclusivo por módulo, por función y por línea de código; inclusivo por
  función; y lo mismo por grupo de hilos.
- Kernel: módulo (`k:ntoskrnl.exe`, `k:amdkmdag.sys`, …) y, para `ntoskrnl`, la
  exportación más cercana (`nt!…`; sin el PDB del kernel, aproximada).

## Consultas sobre las pilas (`q.py`)

```powershell
python q.py folded.txt children "victory_gpu::draw::State::tables" 30   # en qué gasta
python q.py folded.txt within   "victory_gpu::draw::State::tables" 30   # hojas bajo ella
python q.py folded.txt callers  "[kernel]" 20                          # quién entra al kernel
```

## Límites

- Las muestras de kernel incluyen el coste del propio perfilado (armar las
  pilas: `RtlWalkFrameChain`, `RtlVirtualUnwind`): ~40% del kernel medido.
- ~30% de las muestras llegan sin pila; los porcentajes inclusivos están por
  debajo de lo real en esa proporción.
- Los nombres `nt!` son exportaciones cercanas, no las funciones internas.
