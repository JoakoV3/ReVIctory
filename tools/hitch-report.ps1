# Finds frame spikes (lagazos) in a play-*.log and correlates them with the
# log lines just before them: first binds, shader translations, Bink movies,
# dstorage bursts, VRAM budget changes and evictions.
#   .\tools\hitch-report.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log"
param(
    [Parameter(Mandatory = $true)][string]$Log,
    [double]$MinMs = 60,
    [int]$WindowSeconds = 5
)

$ErrorActionPreference = 'Stop'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$logPath = (Resolve-Path $Log).Path

$rx = '^(?<t>\d\d:\d\d:\d\d\.\d+) INFO  \[gpu\] (?<fps>[\d.]+) fps \| (?<ms>[\d.]+)ms \(prep (?<prep>[\d.]+)ms, gpu (?<gpu>[\d.]+)ms, present (?<present>[\d.]+)ms, idle (?<idle>[\d.]+)ms, thin (?<thin>[\d.]+)ms, readback (?<readback>[\d.]+)ms\) \| focused=(?<focus>\w+) \| draws=(?<draws>\d+)(?: \| pipe=(?<pipe>\d+) making)?'

$frames = @()
foreach ($m in (Select-String -Path $logPath -Pattern $rx)) {
    $x = $m.Matches[0]
    $frames += [pscustomobject]@{
        t = $x.Groups['t'].Value
        time = [datetime]::ParseExact($x.Groups['t'].Value, 'HH:mm:ss.fff', $null)
        fps = [double]::Parse($x.Groups['fps'].Value, $inv)
        ms = [double]::Parse($x.Groups['ms'].Value, $inv)
        prep = [double]::Parse($x.Groups['prep'].Value, $inv)
        thin = [double]::Parse($x.Groups['thin'].Value, $inv)
        idle = [double]::Parse($x.Groups['idle'].Value, $inv)
        draws = [int]$x.Groups['draws'].Value
        pipe = if ($x.Groups['pipe'].Success) { [int]$x.Groups['pipe'].Value } else { 0 }
    }
}
if ($frames.Count -eq 0) { throw "No fps lines in $logPath" }

$game = @($frames | Where-Object { $_.draws -ge 500 })
$times = @($game | ForEach-Object { $_.ms } | Sort-Object)
function Pct($s, $q) {
    if ($s.Count -eq 0) { return 0.0 }
    $i = [math]::Min($s.Count - 1, [math]::Floor($s.Count * $q))
    return [double]$s[$i]
}
$median = Pct $times 0.5
$p95 = Pct $times 0.95
$p99 = Pct $times 0.99

# Timestamped events for the correlation window.
$events = @()
foreach ($line in [System.IO.File]::ReadLines($logPath)) {
    if ($line -match '^(?<t>\d\d:\d\d:\d\d\.\d+) ') {
        $events += [pscustomobject]@{
            time = [datetime]::ParseExact($Matches['t'], 'HH:mm:ss.fff', $null)
            text = $line
        }
    }
}

$hitches = @($game | Where-Object { $_.ms -ge $MinMs } | Sort-Object ms -Descending)

"=== $(Split-Path $logPath -Leaf) ==="
"  frames gameplay={0}  mediana={1:0.0} ms  p95={2:0.0} ms  p99={3:0.0} ms" -f $game.Count, $median, $p95, $p99
"  lagazos >= {0} ms: {1} ({2:0.0}% de los frames)" -f $MinMs, $hitches.Count, (100.0 * $hitches.Count / [math]::Max(1, $game.Count))
""
if ($hitches.Count -gt 0) {
    "| hora | ms | fps | prep | thin | idle | draws | pipe | first binds | shaders | Bink | dstorage req/s | longest req | evicted |"
    "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|"
    foreach ($h in $hitches) {
        $from = $h.time.AddSeconds(-$WindowSeconds)
        $near = @($events | Where-Object { $_.time -gt $from -and $_.time -le $h.time })
        $binds = @($near | Where-Object { $_.text -match 'first bind pipeline' }).Count
        $shaders = @($near | Where-Object { $_.text -match 'shader translated' }).Count
        $bink = @($near | Where-Object { $_.text -match 'Bink movie' }).Count
        $budget = @($near | Where-Object { $_.text -match "system changed the budget" }).Count
        $ds = @($near | Where-Object { $_.text -match '\[stream\] dstorage: last' } | Select-Object -Last 1)
        $dsReq = ''
        $dsLong = ''
        if ($ds.Count -gt 0 -and $ds[0].text -match 'requests=(\d+) per_s=(\d+).*longest_request=([\d.]+) ms') {
            $dsReq = $Matches[2]
            $dsLong = $Matches[3]
        }
        $vr = @($near | Where-Object { $_.text -match '\[vram\]' } | Select-Object -Last 1)
        $evicted = ''
        if ($vr.Count -gt 0 -and $vr[0].text -match 'evicted=(\d+) \((\d+) MB\)') {
            $evicted = "$($Matches[1]) ($($Matches[2]) MB)"
        }
        if ($budget -gt 0) { $evicted = "$evicted; budget x$budget" }
        "| {0} | {1:0.0} | {2:0.0} | {3:0.0} | {4:0.0} | {5:0.0} | {6} | {7} | {8} | {9} | {10} | {11} | {12} | {13} |" -f `
            $h.t, $h.ms, $h.fps, $h.prep, $h.thin, $h.idle, $h.draws, $h.pipe, $binds, $shaders, $bink, $dsReq, $dsLong, $evicted
    }
}
