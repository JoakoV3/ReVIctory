# Waits for the running title to close, then warms the pipelines it used.
# The environment mirrors what the launcher gives a play run (launcher.txt):
#   pc_quality=0, fast=1, stream=1, soft=1, gpu_opt=1, borderless=1,
#   ray_tracing=0, nvidia=0, inplace=1, threads=auto, output=native, cap=33.333,
#   extra="VICTORY_THIN_SPLIT=1; VICTORY_PLANE_NOW=0".
param(
    [int]$GamePid = 0,
    [int]$WaitMinutes = 45,
    # Remake them all again (after the driver's cache lost pipelines).
    [switch]$Again
)

$ErrorActionPreference = 'Continue'
$exe = 'C:\Games\ReVIctory-Src\target\release\victory.exe'
$logDir = Join-Path $env:LOCALAPPDATA 'revictory\logs'
$launcherTxt = Join-Path $env:LOCALAPPDATA 'revictory\launcher.txt'
$game = ((Get-Content $launcherTxt | Where-Object { $_ -match '^exe=' } | Select-Object -First 1) -replace '^exe=', '').Trim()
$gameDir = if ($game) { Split-Path $game } else { '' }
$log = Join-Path $logDir ("warm-used-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + ".log")

function Say($text) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $text
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Output $line
}

New-Item -ItemType Directory -Force -Path $logDir | Out-Null

# If no PID was given, pick the victory `run` process.
if ($GamePid -eq 0) {
    $run = Get-CimInstance Win32_Process -Filter "Name='victory.exe'" |
        Where-Object { $_.CommandLine -match '\brun\b' } |
        Sort-Object CreationDate -Descending | Select-Object -First 1
    if ($run) { $GamePid = [int]$run.ProcessId }
}

Say "waiting for game pid=$GamePid to exit (limit ${WaitMinutes}m)"
$deadline = (Get-Date).AddMinutes($WaitMinutes)
while ($GamePid -ne 0 -and (Get-Process -Id $GamePid -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 5
}

$still = $GamePid -ne 0 -and (Get-Process -Id $GamePid -ErrorAction SilentlyContinue)
if ($still) {
    Say "game pid=$GamePid still running after ${WaitMinutes}m; not warming"
    exit 2
}

Say "game closed; letting the caches flush"
Start-Sleep -Seconds 5

# --- launcher.txt choices -> the play run's environment ---------------------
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
# SOFT
$env:VICTORY_SOFT_PAGES = '1'
$env:VICTORY_SOFT_TITLE_MAPS = '2'
$env:VICTORY_SOFT_WRITE_PAGES = '1'
# GPU_OPT + GPU_OPT_NO_RT
$env:VICTORY_JOIN_BARRIERS_MORE = '1'
$env:VICTORY_JOIN_CLAMP_BARRIERS = '1'
$env:VICTORY_TARGET_BARRIERS = '1'
$env:VICTORY_CARD_BUFFERS_MIN_KB = '256'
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
# NO_NVIDIA / NO_DLSS / NO_DLSS_FRAMEGEN / FSR off
$env:VICTORY_NVIDIA = '0'
$env:VICTORY_DLSS = '0'
$env:VICTORY_DLSS_FRAMEGEN = '0'
$env:VICTORY_FSR_4K = '0'
$env:VICTORY_FSR_VERSION = '3'
$env:VICTORY_FSR_FRAMEGEN = '0'
# threads=auto on 12 logical CPUs, inplace=1, output=native
$env:VICTORY_WIDE_THREADS = '4'
$env:VICTORY_INPLACE = '1'
$env:VICTORY_OUTPUT = 'native'
# extra=
$env:VICTORY_THIN_SPLIT = '1'
$env:VICTORY_PLANE_NOW = '0'
# job_env always sets this for children
$env:VICTORY_GAME_DIR = $gameDir
# headless jobs never init DLSS
$env:VICTORY_DLSS = '0'
$env:VICTORY_DLSS_FRAMEGEN = '0'

$extra = @(); if ($Again) { $extra += '--again' }
Say "starting: victory warm --used --progress $extra"
$start = Get-Date
& $exe warm --used --progress @extra *>> $log
$code = $LASTEXITCODE
$elapsed = [math]::Round(((Get-Date) - $start).TotalMinutes, 1)
Say "warm exited code=$code after ${elapsed}m"
exit $code
