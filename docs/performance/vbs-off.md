# VBS/HVCI apagado (2026-12-05)

## Por qué

La CPU está saturada (10,5 de 12 hilos en zona densa) y el juego es CPU-bound.
En este PC estaban activos:

- `VirtualizationBasedSecurityStatus = 2`
- `SecurityServicesRunning = {2}` → HVCI / Integridad de memoria
- `HypervisorPresent = True`

WSL, Hyper-V, Virtual Machine Platform y Containers están **desinstalados**
(`InstallState = 2`), así que no hay VMs ni WSL que dependan del hipervisor.
HVCI/VBS suele costar 3–10% de CPU en juegos CPU-bound.

## Qué se cambió

Con `tools\vbs-off.ps1` (PowerShell elevado):

- `HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity\Enabled = 0`
- `HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\EnableVirtualizationBasedSecurity = 0`
- `bcdedit /set hypervisorlaunchtype off`

Valores originales guardados en `vbs-off-backup.txt` (raíz del repo):

```
hvci_enabled=1
hvci_locked=
vbs_enabled=1
```

## Revertir

```powershell
# PowerShell elevado
.\tools\vbs-on.ps1
# reiniciar
```

Vuelve a poner HVCI=1, VBS=1 y `hypervisorlaunchtype auto`.

## Verificar después del reinicio

```powershell
.\tools\vbs-status.ps1
```

Esperado:

- `HVCI Enabled = 0`
- `VirtualizationBasedSecurityStatus = 0`
- `SecurityServicesRunning` vacío
- `HypervisorPresent = False`

Antes del reinicio el estado sigue mostrando VBS corriendo; es normal.

## Costo

- Se pierde la protección de Integridad de memoria/HVCI contra malware de
  kernel. Es una decisión del usuario; se puede revertir en cualquier momento.
- No afecta WSL/Hyper-V porque no están instalados. Si algún juego o
  anti-cheat pide hipervisor, revertir con `vbs-on.ps1`.

## Resultado tras el reinicio (2026-12-05 04:25:49)

```
HVCI Enabled = 0
VBS EnableVirtualizationBasedSecurity = 0
VirtualizationBasedSecurityStatus = 0
SecurityServicesRunning = 0
SecurityServicesConfigured = 0
HypervisorPresent = False
```

El cambio quedó aplicado.

## Resultados

| Corrida | FPS p50 | prep/draw | thin/draw | Hitches | Foco |
|---|---:|---:|---:|---:|---|
| `vbs-off` (`play-1796455750`) | 23,2 | 1,09 µs | 1,16 µs | 0 | false |
| `vbs-off-focus` (`play-1796456012`) | 23,4 | 1,18 µs | 1,15 µs | 1 (1,7 s) | false |
| `ab-agresivo` (VBS on) | 23,3 | 1,18 µs | 1,12 µs | 0 | true |

- **No hay ganancia medible:** p50 y coste por draw quedaron iguales.
- El hitch de 1,7 s de `vbs-off-focus` tuvo 1.741 first binds, 5 shaders y
  streaming: es una transición/carga, no VBS.
- Las dos corridas quedaron `focused=false`; aun así el p50 coincide con
  `ab-agresivo`, que sí tenía foco.
- **Conclusión:** VBS/HVCI off no compensa el costo de seguridad.
  **Revertido** el 2026-12-05 04:44 con `tools\vbs-on.ps1`; falta reiniciar
  para que vuelva a estar activo. No parece necesaria otra corrida de
  confirmación.

## Medición

Ya hecha con `test-run.ps1 -Name vbs-off` y `vbs-off-focus`; ambas usan
`threads=auto` (9/4) y LOD 0.5 / cull 2.5.
