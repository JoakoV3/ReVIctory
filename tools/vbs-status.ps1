# Shows the VBS/HVCI state after a reboot. Read-only.
$hvci = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
$dg = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'
$h = Get-ItemProperty -Path $hvci -ErrorAction SilentlyContinue
$d = Get-ItemProperty -Path $dg -ErrorAction SilentlyContinue
"HVCI Enabled = $($h.Enabled)  (Locked = $($h.Locked))"
"VBS EnableVirtualizationBasedSecurity = $($d.EnableVirtualizationBasedSecurity)"
$g = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard -ErrorAction SilentlyContinue
"VirtualizationBasedSecurityStatus = $($g.VirtualizationBasedSecurityStatus)"
"SecurityServicesRunning = $($g.SecurityServicesRunning -join ',')"
"SecurityServicesConfigured = $($g.SecurityServicesConfigured -join ',')"
"HypervisorPresent = $((Get-CimInstance Win32_ComputerSystem).HypervisorPresent)"
try {
    $b = bcdedit /enum '{current}' 2>&1 | Select-String -Pattern 'hypervisorlaunchtype'
    if ($b) { $b.Line.Trim() } else { 'hypervisorlaunchtype = (default/auto)' }
} catch { 'bcdedit no disponible sin admin' }
