# Re-enables VBS/HVCI and the hypervisor. Needs an elevated PowerShell and a
# reboot. This undoes tools\vbs-off.ps1.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$log = Join-Path $root 'vbs-on.log'

function Say($text) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $text
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Write-Host 'Este script necesita PowerShell como administrador.' -ForegroundColor Red
    exit 1
}

$hvci = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity'
$dg = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'

if (-not (Test-Path $hvci)) { New-Item -Path $hvci -Force | Out-Null }
Set-ItemProperty -Path $hvci -Name Enabled -Value 1 -Type DWord
Say 'Memory Integrity / HVCI: Enabled=1'

if (Test-Path $dg) {
    Set-ItemProperty -Path $dg -Name EnableVirtualizationBasedSecurity -Value 1 -Type DWord -ErrorAction SilentlyContinue
    Say 'VBS: EnableVirtualizationBasedSecurity=1'
}

$out = & bcdedit /set hypervisorlaunchtype auto 2>&1
Say ("bcdedit hypervisorlaunchtype auto: {0}" -f ($out -join ' '))

Say 'Listo. Reinicia Windows para volver a activar VBS/HVCI.'
exit 0
