# Runs the title with the same environment the launcher gives a play run,
# plus overrides, and logs to a play-<stamp>.log we can analyse.
#   .\test-run.ps1 -Name split8 -Set 'VICTORY_THIN_SPLIT_PARTS=8'
#   .\test-run.ps1 -Name order0 -Set 'VICTORY_THIN_ORDER=0'
param(
    [Parameter(Mandatory = $true)][string]$Name,
    [string[]]$Set = @(),
    [string]$Exe = 'C:\Games\ReVIctory-Src\target\release\victory.exe'
)

$ErrorActionPreference = 'Continue'
$exe = $Exe
$launcherTxt = Join-Path $env:LOCALAPPDATA 'revictory\launcher.txt'
$game = ((Get-Content $launcherTxt | Where-Object { $_ -match '^exe=' } | Select-Object -First 1) -replace '^exe=', '').Trim()
if (-not $game -or -not (Test-Path $game)) { throw "No encuentro el ejecutable del juego en $launcherTxt" }
$logDir = Join-Path $env:LOCALAPPDATA 'revictory\logs'
$stamp = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$logFile = Join-Path $logDir ("play-$stamp.log")
$note = Join-Path $logDir ("test-$Name-$stamp.txt")

if (Get-CimInstance Win32_Process -Filter "Name='victory.exe'" | Where-Object { $_.CommandLine -match '\brun\b' }) {
    Write-Host 'El juego ya esta corriendo; cerralo antes de lanzar una prueba.' -ForegroundColor Yellow
    exit 2
}

New-Item -ItemType Directory -Force -Path $logDir | Out-Null

# --- launcher.txt choices -> the play run's environment (same as the warm script) ---
# BASE
$env:VICTORY_TEXTURE_NO_WAIT = '1'
$env:VICTORY_RELAY_COPY = '1'
$env:VICTORY_AMBIENT = '0.8'
$env:VICTORY_FRAME_INTERVAL_MS = '33.333'
# NOT_SAFE (fast, not safe mode)
$env:VICTORY_THIN = '1'
$env:VICTORY_JOIN_PARTS = '8'
$env:VICTORY_UPLOAD_AHEAD = '1'
# BORDERLESS
$env:VICTORY_BORDERLESS = '1'
# FAST
$env:VICTORY_PORT_GUARD = '1'
$env:VICTORY_PORT_JOURNAL = '1'
$env:VICTORY_PORT_DESCRIPTORS = '1'
$env:VICTORY_PORT_CONSTANTS = '1'
$env:VICTORY_CARD_BUFFERS_MIN_KB = '1024'
$env:VICTORY_UP_QUEUE = '1'
$env:VICTORY_JOIN_BARRIERS = '1'
$env:VICTORY_WIDE_SPIN = '200'
$env:VICTORY_THIN_THREADS = '9'
$env:VICTORY_PLACED_ORDER = '1'
$env:VICTORY_GPU_ONLY = '1'
$env:VICTORY_ASYNC_ALIAS = '1'
$env:VICTORY_PIPELINE_WAIT_MS = '5'
$env:VICTORY_PIPELINE_BOOK = '1'
$env:VICTORY_DSTORAGE_PRIORITY = 'below'
$env:VICTORY_PICKED_WRITES = '2'
$env:VICTORY_PRECISE_BARRIERS = '1'
$env:VICTORY_TITLE_CBV_ALIGN = '256'
$env:VICTORY_TITLE_RING_PAGES = '64'
$env:VICTORY_TITLE_PUMP_RETIRE = '1'
$env:VICTORY_TITLE_PUMP_POLL = '1'
$env:VICTORY_TITLE_PUMP_WAIT_US = '1500'
$env:VICTORY_TITLE_POLL_MID = '1'
$env:VICTORY_SEND_STAGE = '1'
$env:VICTORY_TITLE_SUBMIT_MERGE = '1'
# FAST_SOFT
$env:VICTORY_INDIRECT_BATCH_WIDE = '1'
$env:VICTORY_CLAMP_SCAN = '1'
$env:VICTORY_JOIN_SEND = '1'
# STREAM
$env:VICTORY_TITLE_STREAM_RING = '32'
$env:VICTORY_TITLE_TEX_JOB_CAPS = '2'
# Texture staging budget: 24 ms spreads uploads over more frames (adopted
# after texstage-dense: longest texture wait 5 -> 2 frames, no visual issue).
$env:VICTORY_TEXTURE_STAGE_MS = '24'
# SOFT
$env:VICTORY_SOFT_PAGES = '1'
$env:VICTORY_SOFT_TITLE_MAPS = '2'
$env:VICTORY_SOFT_WRITE_PAGES = '1'
# GPU_OPT + GPU_OPT_NO_RT
$env:VICTORY_JOIN_BARRIERS_MORE = '1'
$env:VICTORY_JOIN_CLAMP_BARRIERS = '1'
$env:VICTORY_TARGET_BARRIERS = '1'
$env:VICTORY_CARD_BUFFERS_MIN_KB = '64'
# Every title buffer gets a two-sided card copy regardless of size
# (VICTORY_CARD_ALL): cut `thin` ~half in cardall-dense, +1.4 fps matched.
$env:VICTORY_CARD_ALL = '1'
$env:VICTORY_LEGACY_MUL = 'data'
$env:VICTORY_SUBMIT_PREP = 'full'
$env:VICTORY_PORT_CBV = '1'
$env:VICTORY_WINDOWS_BAR_MB = '1024'
$env:VICTORY_SHADER_OPT = '255'
$env:VICTORY_FAST_MATH = '1'
$env:VICTORY_NATIVE_FP16 = '1'
$env:VICTORY_MESH_SPLIT = '0'
$env:VICTORY_JOIN_BORROW = '1'
$env:VICTORY_POOL_BLOCK_MB = '16'
$env:VICTORY_RIPE_BLOCKS = '4'
$env:VICTORY_RECOMP = '2'
$env:VICTORY_RT_PRESET = 'nort'
# #175 defaults the zero-copy R32_UINT -> R9G9B9E5 alias off (some drivers
# reject the view and lose the device). The RX 6800 took it for every run, so
# keep the measured path on until it is shown to cost or break.
$env:VICTORY_DIRECT_ALIAS = '1'
# NO_NVIDIA / NO_DLSS / NO_DLSS_FRAMEGEN / FSR off
$env:VICTORY_NVIDIA = '0'
$env:VICTORY_DLSS = '0'
$env:VICTORY_DLSS_FRAMEGEN = '0'
$env:VICTORY_FSR_4K = '0'
$env:VICTORY_FSR_VERSION = '3'
$env:VICTORY_FSR_FRAMEGEN = '0'
# threads=auto on 12 logical CPUs, inplace=1, output=native
$env:VICTORY_WIDE_THREADS = '4'
$env:VICTORY_INPLACE = '2'
$env:VICTORY_OUTPUT = 'native'
# extra= (launcher.txt)
$env:VICTORY_THIN_SPLIT = '1'
$env:VICTORY_PLANE_NOW = '0'
# LOD/cull: 0.5/2.5 keeps quality and removes most pop-in (visual-taaoff,
# 2026-12-05). TAA off + DOF off removed the shimmer and glass flicker.
$env:VICTORY_LOD_SCALE = '0.5'
$env:VICTORY_SMALL_CULL = '2.5'
$env:VICTORY_TITLE_QUALITY = 'taa=0'
$env:VICTORY_DOF = '0'
# job_env always sets this for children
$env:VICTORY_GAME_DIR = Split-Path $game
$env:VICTORY_LOG_FILE = $logFile

# Overrides (one variable per test)
foreach ($s in $Set) {
    $i = $s.IndexOf('=')
    if ($i -le 0) { throw "Override invalido: $s" }
    $k = $s.Substring(0, $i).Trim()
    $v = $s.Substring($i + 1).Trim()
    Set-Item -Path "Env:$k" -Value $v
}

$desc = @()
$desc += "test=$Name"
$desc += "log=$logFile"
$desc += "started=$((Get-Date).ToString('s'))"
foreach ($s in $Set) { $desc += "set=$s" }
$desc | Set-Content -Path $note -Encoding UTF8
Write-Host ("Prueba: {0}" -f $Name) -ForegroundColor Cyan
Write-Host ("Log:    {0}" -f $logFile)
foreach ($s in $Set) { Write-Host ("Env:    {0}" -f $s) }
Write-Host 'Jugá la misma ruta y salí del juego cuando termines...' -ForegroundColor Cyan

$start = Get-Date
Push-Location (Split-Path $exe)
try {
    & $exe run $game --execute
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}
$elapsed = [math]::Round(((Get-Date) - $start).TotalMinutes, 1)
Add-Content -Path $note -Value ("ended={0}" -f (Get-Date).ToString('s'))
Add-Content -Path $note -Value ("exit={0} minutes={1}" -f $code, $elapsed)
Write-Host ("Terminó code={0} en {1} min" -f $code, $elapsed) -ForegroundColor Green
$notes = if ($Set.Count -gt 0) { $Set -join '; ' } else { 'sin overrides' }
try {
    & (Join-Path $PSScriptRoot 'tools\record-run.ps1') -Log $logFile -Label $Name -Notes $notes
} catch {
    Write-Host ("No se pudo registrar la corrida: {0}" -f $_.Exception.Message) -ForegroundColor Yellow
}
exit $code
