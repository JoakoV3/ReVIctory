# Disables VBS/HVCI (Memory Integrity) and, unless -KeepHypervisor, the
# hypervisor. Needs an elevated PowerShell and a reboot. Revert with
# tools\vbs-on.ps1. Only for a PC without WSL2/Hyper-V/VMs.
param([switch]$KeepHypervisor)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$log = Join-Path $root 'vbs-off.log'
$backup = Join-Path $root 'vbs-off-backup.txt'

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
$beforeHvci = Get-ItemProperty -Path $hvci -ErrorAction SilentlyContinue
$beforeDg = Get-ItemProperty -Path $dg -ErrorAction SilentlyContinue

@(
    "date=$((Get-Date).ToString('s'))"
    "hvci_enabled=$($beforeHvci.Enabled)"
    "hvci_locked=$($beforeHvci.Locked)"
    "vbs_enabled=$($beforeDg.EnableVirtualizationBasedSecurity)"
) | Set-Content -Path $backup -Encoding UTF8

Say "Antes: HVCI=$($beforeHvci.Enabled) Locked=$($beforeHvci.Locked) VBS=$($beforeDg.EnableVirtualizationBasedSecurity)"

if ($beforeHvci.Locked -eq 1) {
    Say 'HVCI esta bloqueado por politica (Locked=1); no se puede desactivar desde aqui.'
    exit 2
}

if (-not (Test-Path $hvci)) { New-Item -Path $hvci -Force | Out-Null }
Set-ItemProperty -Path $hvci -Name Enabled -Value 0 -Type DWord
Say 'Memory Integrity / HVCI: Enabled=0'

if (Test-Path $dg) {
    Set-ItemProperty -Path $dg -Name EnableVirtualizationBasedSecurity -Value 0 -Type DWord -ErrorAction SilentlyContinue
    Say 'VBS: EnableVirtualizationBasedSecurity=0'
}

if (-not $KeepHypervisor) {
    $out = & bcdedit /set hypervisorlaunchtype off 2>&1
    Say ("bcdedit hypervisorlaunchtype off: {0}" -f ($out -join ' '))
} else {
    Say 'Hipervisor: se deja como esta (-KeepHypervisor).'
}

Say 'Listo. Reinicia Windows y verifica con tools\vbs-status.ps1.'
Say 'Para revertir: tools\vbs-on.ps1 (admin) y reiniciar.'
exit 0
