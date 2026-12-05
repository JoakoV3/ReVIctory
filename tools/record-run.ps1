# Records one play-*.log in the performance journal.
#   .\tools\record-run.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log" `
#       -Label "split8" -Notes "VICTORY_THIN_SPLIT_PARTS=8; ranura contaminada por 54 pipelines frescas"
#
# It appends a row to docs/performance/runs.csv and a section to
# docs/performance/runs.md. The numbers are computed the same way for every
# run, so the comparison is honest across builds.
param(
    [Parameter(Mandatory = $true)][string]$Log,
    [Parameter(Mandatory = $true)][string]$Label,
    [string]$Notes = '',
    [string]$Csv = 'docs/performance/runs.csv',
    [string]$Markdown = 'docs/performance/runs.md'
)

$ErrorActionPreference = 'Stop'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$logPath = (Resolve-Path $Log).Path

$rx = '^(?<t>\d\d:\d\d:\d\d\.\d+) INFO  \[gpu\] (?<fps>[\d.]+) fps \| (?<ms>[\d.]+)ms \(prep (?<prep>[\d.]+)ms, gpu (?<gpu>[\d.]+)ms, present (?<present>[\d.]+)ms, idle (?<idle>[\d.]+)ms, thin (?<thin>[\d.]+)ms, readback (?<readback>[\d.]+)ms\) \| focused=(?<focus>\w+) \| draws=(?<draws>\d+)(?: \| pipe=(?<pipe>\d+) making)?'

$rows = @()
foreach ($m in (Select-String -Path $logPath -Pattern $rx)) {
    $x = $m.Matches[0]
    $pipe = if ($x.Groups['pipe'].Success) { [int]$x.Groups['pipe'].Value } else { 0 }
    $rows += [pscustomobject]@{
        t = $x.Groups['t'].Value
        fps = [double]::Parse($x.Groups['fps'].Value, $inv)
        ms = [double]::Parse($x.Groups['ms'].Value, $inv)
        prep = [double]::Parse($x.Groups['prep'].Value, $inv)
        gpu = [double]::Parse($x.Groups['gpu'].Value, $inv)
        idle = [double]::Parse($x.Groups['idle'].Value, $inv)
        thin = [double]::Parse($x.Groups['thin'].Value, $inv)
        draws = [int]$x.Groups['draws'].Value
        pipe = $pipe
        focus = $x.Groups['focus'].Value
    }
}
if ($rows.Count -eq 0) { throw "No fps lines in $logPath" }

function Mean($a) {
    if (@($a).Count -eq 0) { return 0.0 }
    return (($a | Measure-Object -Average).Average)
}
function Pct($a, $q) {
    $s = @($a | Sort-Object)
    if ($s.Count -eq 0) { return 0.0 }
    $i = [math]::Min($s.Count - 1, [math]::Floor($s.Count * $q))
    return $s[$i]
}
function F2($n) { return ([double]$n).ToString('0.00', $inv) }

$game = @($rows | Where-Object { $_.draws -ge 500 })
$warm = @($game | Where-Object { $_.pipe -eq 0 })
if ($warm.Count -eq 0) { $warm = $game }

$start = $rows[0].t
$end = $rows[-1].t
$t0 = [datetime]::ParseExact($start, 'HH:mm:ss.fff', $null)
$t1 = [datetime]::ParseExact($end, 'HH:mm:ss.fff', $null)
$minutes = [math]::Round(($t1 - $t0).TotalMinutes, 1)

$draws = Mean $warm.draws
$prep = Mean $warm.prep
$thin = Mean $warm.thin
$idle = Mean $warm.idle
$gpu = Mean $warm.gpu
$prepPerDraw = if ($draws -gt 0) { $prep * 1000.0 / $draws } else { 0 }
$thinPerDraw = if ($draws -gt 0) { $thin * 1000.0 / $draws } else { 0 }

# Frames >= 100 ms are lagazos (loading/transition spikes). Keep a clean view
# so one 743 ms transition does not hide the steady-state cost.
$hitches = @($game | Where-Object { $_.ms -ge 100 })
$clean = @($warm | Where-Object { $_.ms -lt 100 })
if ($clean.Count -eq 0) { $clean = $warm }
$cleanDraws = Mean $clean.draws
$cleanPrep = Mean $clean.prep
$cleanThin = Mean $clean.thin
$cleanPrepPerDraw = if ($cleanDraws -gt 0) { $cleanPrep * 1000.0 / $cleanDraws } else { 0 }
$cleanThinPerDraw = if ($cleanDraws -gt 0) { $cleanThin * 1000.0 / $cleanDraws } else { 0 }

$binds = @(Select-String -Path $logPath -Pattern 'first bind pipeline').Count

# Last pipeline summary of the run.
$fresh = 0
$freshSeconds = 0.0
$freshLongest = 0.0
$loaded = 0
$recompiled = 0
$driverMade = 0
$pipeLine = Select-String -Path $logPath -Pattern 'host pipelines since the start' | Select-Object -Last 1
if ($pipeLine) {
    $line = $pipeLine.Line
    if ($line -match '(\d+) loaded from our library with the driver.s cache holding their code') { $loaded = [int]$Matches[1] }
    if ($line -match '(\d+) loaded from our library but compiled again by the driver') { $recompiled = [int]$Matches[1] }
    if ($line -match '(\d+) created from the driver.s cache') { $driverMade = [int]$Matches[1] }
    if ($line -match '(\d+) compiled fresh \(([\d.]+) ms each, ([\d.]+) s in all, the longest ([\d.]+) ms\)') {
        $fresh = [int]$Matches[1]
        $freshSeconds = [double]::Parse($Matches[3], $inv)
        $freshLongest = [double]::Parse($Matches[4], $inv)
    }
}

# --- CSV -------------------------------------------------------------------
$dir = Split-Path $Csv -Parent
if ($dir) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$header = 'label,log,start,end,minutes,samples,gameplay,warm,fps_p50,fps_p10,fps_mean,draws_mean,prep_ms,thin_ms,idle_ms,gpu_ms,prep_us_per_draw,thin_us_per_draw,fresh_compiles,fresh_seconds,fresh_longest_ms,first_binds,hitches_100ms,fps_p50_clean,fps_p10_clean,draws_clean,prep_us_per_draw_clean,thin_us_per_draw_clean,notes'
$fields = @(
    $Label,
    (Split-Path $logPath -Leaf),
    $start,
    $end,
    (F2 $minutes),
    $rows.Count,
    $game.Count,
    $warm.Count,
    (F2 (Pct $warm.fps 0.5)),
    (F2 (Pct $warm.fps 0.1)),
    (F2 (Mean $warm.fps)),
    (F2 $draws),
    (F2 $prep),
    (F2 $thin),
    (F2 $idle),
    (F2 $gpu),
    (F2 $prepPerDraw),
    (F2 $thinPerDraw),
    $fresh,
    (F2 $freshSeconds),
    (F2 $freshLongest),
    $binds,
    $hitches.Count,
    (F2 (Pct $clean.fps 0.5)),
    (F2 (Pct $clean.fps 0.1)),
    (F2 $cleanDraws),
    (F2 $cleanPrepPerDraw),
    (F2 $cleanThinPerDraw),
    $Notes
)
# Quote every field so notes with commas stay in one column.
$row = ($fields | ForEach-Object { '"' + ([string]$_ -replace '"', '""') + '"' }) -join ','
if (-not (Test-Path $Csv)) {
    Set-Content -Path $Csv -Value $header -Encoding UTF8
}
Add-Content -Path $Csv -Value $row -Encoding UTF8

# --- Markdown --------------------------------------------------------------
if (-not (Test-Path $Markdown)) {
    Set-Content -Path $Markdown -Value "# Corridas de rendimiento`n`nGenerado por ``tools/record-run.ps1``. Cada sección son las mismas métricas para comparar.`n" -Encoding UTF8
}
$md = @()
$md += ""
$md += "## $Label"
$md += ""
$md += "- **Log:** ``$(Split-Path $logPath -Leaf)``"
$md += "- **Ventana:** $start → $end ($minutes min)"
$md += "- **Muestras:** $($rows.Count) totales; $($game.Count) con draws ≥ 500; $($warm.Count) con ``pipe=0``"
if ($Notes) { $md += "- **Notas:** $Notes" }
$md += ""
$md += '| Métrica | Valor |'
$md += '|---|---:|'
$md += "| FPS p50 / p10 / medio | $(F2 (Pct $warm.fps 0.5)) / $(F2 (Pct $warm.fps 0.1)) / $(F2 (Mean $warm.fps)) |"
$md += "| Draws medios | $(F2 $draws) |"
$md += "| prep / thin / idle | $(F2 $prep) / $(F2 $thin) / $(F2 $idle) ms |"
$md += "| prep/draw / thin/draw | $(F2 $prepPerDraw) / $(F2 $thinPerDraw) µs |"
$md += "| Hitches ≥100 ms | $($hitches.Count) |"
$md += "| FPS p50 / p10 limpio | $(F2 (Pct $clean.fps 0.5)) / $(F2 (Pct $clean.fps 0.1)) |"
$md += "| prep/draw / thin/draw limpio | $(F2 $cleanPrepPerDraw) / $(F2 $cleanThinPerDraw) µs |"
$md += "| GPU | $(F2 $gpu) ms |"
$md += "| Pipelines | $loaded desde caché del driver, $recompiled recompiladas por el driver, $driverMade creadas desde caché, **$fresh frescas** ($(F2 $freshSeconds) s, la más larga $(F2 $freshLongest) ms) |"
$md += "| First binds | $binds |"
$md += ""
$md += '**Peores frames:**'
$md += ''
$md += '| Hora | FPS | ms | prep | thin | idle | draws |'
$md += '|---|---:|---:|---:|---:|---:|---:|'
$game | Sort-Object fps | Select-Object -First 5 | ForEach-Object {
    $md += "| $($_.t) | $(F2 $_.fps) | $(F2 $_.ms) | $(F2 $_.prep) | $(F2 $_.thin) | $(F2 $_.idle) | $($_.draws) |"
}
$md += ""
Add-Content -Path $Markdown -Value ($md -join "`n") -Encoding UTF8

Write-Host "Registrado $Label ($(Split-Path $logPath -Leaf)): p50=$(F2 (Pct $warm.fps 0.5)) fps, draws=$(F2 $draws), prep/draw=$(F2 $prepPerDraw)us, thin/draw=$(F2 $thinPerDraw)us, fresh=$fresh, hitches=$($hitches.Count), limpio p50=$(F2 (Pct $clean.fps 0.5)) pre/draw=$(F2 $cleanPrepPerDraw)us thin/draw=$(F2 $cleanThinPerDraw)us"
