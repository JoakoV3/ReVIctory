# Summarises a play-*.log the same way for every A/B test.
#   .\analyze-run.ps1 -Log "$env:LOCALAPPDATA\revictory\logs\play-XXXX.log"
param([Parameter(Mandatory = $true)][string]$Log)

$rx = '^(?<t>\d\d:\d\d:\d\d\.\d+) INFO  \[gpu\] (?<fps>[\d.]+) fps \| (?<ms>[\d.]+)ms \(prep (?<prep>[\d.]+)ms, gpu (?<gpu>[\d.]+)ms, present (?<present>[\d.]+)ms, idle (?<idle>[\d.]+)ms, thin (?<thin>[\d.]+)ms, readback (?<readback>[\d.]+)ms\) \| focused=(?<focus>\w+) \| draws=(?<draws>\d+)'

$rows = @()
foreach ($m in (Select-String -Path $Log -Pattern $rx)) {
    $x = $m.Matches[0]
    $rows += [pscustomobject]@{
        t = $x.Groups['t'].Value
        fps = [double]$x.Groups['fps'].Value
        ms = [double]$x.Groups['ms'].Value
        prep = [double]$x.Groups['prep'].Value
        gpu = [double]$x.Groups['gpu'].Value
        idle = [double]$x.Groups['idle'].Value
        thin = [double]$x.Groups['thin'].Value
        draws = [int]$x.Groups['draws'].Value
    }
}

function Pct($a, $q) {
    $s = @($a | Sort-Object)
    if ($s.Count -eq 0) { return 0 }
    $i = [math]::Min($s.Count - 1, [math]::Floor($s.Count * $q))
    return [math]::Round($s[$i], 2)
}
function Mean($a) {
    if (@($a).Count -eq 0) { return 0 }
    return [math]::Round((($a | Measure-Object -Average).Average), 2)
}
function Report($name, $r) {
    if (@($r).Count -eq 0) { "  $name`: sin muestras"; return }
    $d = Mean ($r.draws)
    "  {0}: n={1} fps p50={2} p10={3} mean={4} | draws={5} prep={6} thin={7} idle={8} gpu={9} | prep/draw={10}us thin/draw={11}us" -f `
        $name, @($r).Count, (Pct $r.fps 0.5), (Pct $r.fps 0.1), (Mean $r.fps), [math]::Round($d, 0), `
        (Mean $r.prep), (Mean $r.thin), (Mean $r.idle), (Mean $r.gpu), `
        [math]::Round((Mean $r.prep) * 1000 / [math]::Max(1, $d), 2), `
        [math]::Round((Mean $r.thin) * 1000 / [math]::Max(1, $d), 2)
}

$game = @($rows | Where-Object { $_.draws -ge 500 })
$steady = @($game | Where-Object { $_.t -ge '00:01:00' })

"=== $(Split-Path $Log -Leaf) ==="
if ($rows.Count -gt 0) {
    "  desde {0} hasta {1} ({2} muestras, {3} con draws>=500)" -f $rows[0].t, $rows[-1].t, $rows.Count, $game.Count
}
Report 'todo' $game
Report 'estable (>=1 min)' $steady

"  --- por draws (todo) ---"
foreach ($b in @(@('0-3k', 500, 3000), @('3-6k', 3000, 6000), @('6-8k', 6000, 8000), @('8-10k', 8000, 10000), @('10k+', 10000, 9999999))) {
    $x = @($game | Where-Object { $_.draws -ge $b[1] -and $_.draws -lt $b[2] })
    if ($x.Count -gt 0) {
        "  {0}: n={1} fps p50={2} prep={3} thin={4} idle={5}" -f $b[0], $x.Count, (Pct $x.fps 0.5), (Mean $x.prep), (Mean $x.thin), (Mean $x.idle)
    }
}

"  --- peores 8 ---"
$game | Sort-Object fps | Select-Object -First 8 | ForEach-Object {
    "  {0} fps={1} ms={2} prep={3} thin={4} idle={5} draws={6}" -f $_.t, $_.fps, $_.ms, $_.prep, $_.thin, $_.idle, $_.draws
}

$binds = @(Select-String -Path $Log -Pattern 'first bind pipeline')
"  first binds: $($binds.Count)"
$hostLine = Select-String -Path $Log -Pattern 'host pipelines since the start' | Select-Object -Last 1
if ($hostLine) { "  pipelines: $($hostLine.Line.Trim())" }
$pipeMaking = Select-String -Path $Log -Pattern 'pipe=\d+ making' | Select-Object -Last 1
if ($pipeMaking) { "  ultimo pipe-making: $($pipeMaking.Line.Trim())" }
