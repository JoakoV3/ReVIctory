# Takes a CPU profile (WPR) of a game already running. Needs an ELEVATED
# PowerShell, but the GAME MUST NOT run elevated: an elevated victory.exe does
# not find the driver's shader cache, recompiles hundreds of pipelines and drops
# the draws waiting for them (broken graphics; diag-stats, 2026-12-05: 906
# pipelines compiled again by the driver, 486 s). So:
#   1. In a NORMAL PowerShell (not administrator), start the game, e.g.:
#        .\test-run.ps1 -Name diag-stats -Set 'VICTORY_STATS_LOG=1','VICTORY_THIN_THREADS=12','VICTORY_WIDE_THREADS=6'
#   2. In an ELEVATED PowerShell, when you are in a dense area:
#        .\tools\profile-run.ps1            (60 s)
#        .\tools\profile-run.ps1 -Seconds 90 -Name diag2
# The trace goes to C:\Games\victory-prof\<name>-<stamp>.etl, next to the copy
# of victory.exe/.pdb its symbols need.
param(
    [string]$Name = 'diag-stats',
    [int]$Seconds = 60
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$prof = 'C:\Games\victory-prof'
$exe = Join-Path $root 'target\release\victory.exe'

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Write-Host 'Este script necesita PowerShell como administrador (WPR). El juego, en cambio, lanzalo desde una PowerShell normal.' -ForegroundColor Yellow
    exit 1
}

$run = Get-CimInstance Win32_Process -Filter "Name='victory.exe'" | Where-Object { $_.CommandLine -match '\brun\b' } | Select-Object -First 1
if (-not $run) {
    Write-Host 'El juego no está corriendo. Lanzalo primero desde una PowerShell NORMAL (no administrador):' -ForegroundColor Yellow
    Write-Host "  .\test-run.ps1 -Name diag-stats -Set 'VICTORY_STATS_LOG=1','VICTORY_THIN_THREADS=12','VICTORY_WIDE_THREADS=6'"
    exit 1
}
# An elevated game is the broken-graphics case above: refuse to profile it.
$elevatedGame = $false
try {
    Add-Type -Namespace W -Name T -MemberDefinition @'
[DllImport("advapi32.dll", SetLastError=true)] public static extern bool OpenProcessToken(System.IntPtr h, uint a, out System.IntPtr t);
[DllImport("advapi32.dll", SetLastError=true)] public static extern bool GetTokenInformation(System.IntPtr t, int c, out int v, int l, out int r);
'@ -ErrorAction SilentlyContinue
    $tok = [IntPtr]::Zero
    if ([W.T]::OpenProcessToken((Get-Process -Id $run.ProcessId).Handle, 8, [ref]$tok)) {
        $v = 0; $r = 0
        if ([W.T]::GetTokenInformation($tok, 20, [ref]$v, 4, [ref]$r)) { $elevatedGame = $v -ne 0 }
    }
} catch {}
if ($elevatedGame) {
    Write-Host 'El juego está corriendo ELEVADO (como administrador): así no encuentra la caché de shaders del driver y los gráficos se rompen.' -ForegroundColor Red
    Write-Host 'Cerralo y lanzalo desde una PowerShell normal.' -ForegroundColor Red
    exit 1
}

# Symbols: the trace is only readable with the very exe/pdb that ran.
New-Item -ItemType Directory -Force -Path $prof | Out-Null
$saved = Join-Path $prof 'victory.exe'
if (-not (Test-Path $saved) -or (Get-FileHash $saved).Hash -ne (Get-FileHash $exe).Hash) {
    Write-Host 'Guardando copia de victory.exe/.pdb para los símbolos...'
    Copy-Item $exe, (Join-Path $root 'target\release\victory.pdb') $prof -Force
}

# A profile already running (an earlier run cut short) would make -start fail.
# (It writes to stderr when none is: not an error here.)
$ErrorActionPreference = 'Continue'
try { & wpr -cancel 2>&1 | Out-Null } catch {}
$ErrorActionPreference = 'Stop'

Write-Host "Juego corriendo (pid $($run.ProcessId))." -ForegroundColor Cyan
Read-Host 'Cuando estés en una zona DENSA (16-20 fps), apretá Enter acá para empezar a grabar'

& wpr -start CPU -filemode
if ($LASTEXITCODE -ne 0) { Write-Host 'wpr -start falló.' -ForegroundColor Red; exit 1 }
$t0 = Get-Date
Write-Host "Grabando $Seconds s: jugá normal por la zona densa, sin menús ni pausa." -ForegroundColor Green
for ($i = $Seconds; $i -gt 0; $i -= 5) {
    Write-Host ("  quedan {0} s" -f $i)
    Start-Sleep -Seconds ([math]::Min(5, $i))
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$etl = Join-Path $prof "$Name-$stamp.etl"
Write-Host 'Guardando la traza (tarda un poco)...'
& wpr -stop $etl | Out-Null
$size = [math]::Round((Get-Item $etl).Length / 1MB)
Write-Host ("Perfil: {0} ({1} MB), {2:hh\:mm\:ss} de grabación." -f $etl, $size, ((Get-Date) - $t0)) -ForegroundColor Green
Write-Host 'Podés seguir jugando o salir; al salir, test-run registra la corrida en el diario.'
