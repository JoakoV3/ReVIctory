# Compares two recorded runs from docs/performance/runs.csv.
#   .\tools\compare-runs.ps1 -A integracion-warm -B mirrorcache
# With no arguments it compares the last two rows.
param(
    [string]$A = '',
    [string]$B = '',
    [string]$Csv = 'docs/performance/runs.csv'
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Csv)) { throw "No existe $Csv; registrá corridas con tools/record-run.ps1" }
$rows = @(Import-Csv $Csv)
if ($rows.Count -lt 2) { throw "Hacen falta al menos dos corridas en $Csv" }
if (-not $A) { $A = $rows[-2].label }
if (-not $B) { $B = $rows[-1].label }

$ra = $rows | Where-Object { $_.label -eq $A } | Select-Object -Last 1
$rb = $rows | Where-Object { $_.label -eq $B } | Select-Object -Last 1
if (-not $ra) { throw "No encuentro la corrida '$A'" }
if (-not $rb) { throw "No encuentro la corrida '$B'" }

$inv = [System.Globalization.CultureInfo]::InvariantCulture
function N($s) { return [double]::Parse($s, $inv) }
function D($x, $y) { return $y - $x }
function S($x) { return ([double]$x).ToString('+0.00;-0.00;0.00', $inv) }

function Line($name, $a, $b, $unit = '') {
    $d = D (N $a) (N $b)
    return ("{0,-18} {1,10}{3} {2,10}{3}   {4}{3}" -f $name, (N $a).ToString('0.00', $inv), (N $b).ToString('0.00', $inv), $unit, (S $d))
}

"=== $A  vs  $B ==="
"  A: $($ra.log)  ($($ra.minutes) min)  $($ra.notes)"
"  B: $($rb.log)  ($($rb.minutes) min)  $($rb.notes)"
""
"{0,-18} {1,10} {2,10}   {3}" -f 'metrica', 'A', 'B', 'delta (B-A)'
"-" * 58
Line 'FPS p50' $ra.fps_p50 $rb.fps_p50
Line 'FPS p10' $ra.fps_p10 $rb.fps_p10
Line 'FPS medio' $ra.fps_mean $rb.fps_mean
Line 'Draws medios' $ra.draws_mean $rb.draws_mean
Line 'prep/draw' $ra.prep_us_per_draw $rb.prep_us_per_draw ' us'
Line 'thin/draw' $ra.thin_us_per_draw $rb.thin_us_per_draw ' us'
Line 'prep total' $ra.prep_ms $rb.prep_ms ' ms'
Line 'thin total' $ra.thin_ms $rb.thin_ms ' ms'
Line 'idle' $ra.idle_ms $rb.idle_ms ' ms'
Line 'GPU' $ra.gpu_ms $rb.gpu_ms ' ms'
"{0,-18} {1,10} {2,10}   {3}" -f 'pipelines frescas', $ra.fresh_compiles, $rb.fresh_compiles, (S ((N $rb.fresh_compiles) - (N $ra.fresh_compiles)))
""
$freshB = N $rb.fresh_compiles
$freshA = N $ra.fresh_compiles
if ($freshB -gt 10 -or ($freshB - $freshA) -gt 10) {
    Write-Host "AVISO: la corrida B tiene $freshB pipelines frescas; prep/thin quedan contaminados. Hace warm y repetí para comparar." -ForegroundColor Yellow
}
$dA = N $ra.draws_mean
$dB = N $rb.draws_mean
if ($dA -gt 0 -and [math]::Abs($dB - $dA) / $dA -gt 0.10) {
    Write-Host ("AVISO: los draws medios cambian {0:P0}; compara sobre todo prep/draw y thin/draw, no FPS absolutos." -f (($dB - $dA) / $dA)) -ForegroundColor Yellow
}
