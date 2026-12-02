# M0 / Z0.2 - pokretanje benchmarka prema MDD Prilogu A.
# Svako mjerenje tri puta; medijan se uzima u BASELINE.md.
# NAPOMENA: datoteka je namjerno bez dijakritike (Windows PowerShell 5.1
# cita .ps1 bez BOM-a kao ANSI pa bi UTF-8 znakovi razbili parser).
$ErrorActionPreference = 'Stop'

$exe = 'C:\Users\svenm\Downloads\Kolosej\Output\Build\Kolosej.exe'
$pdp = 'C:\Users\svenm\AppData\LocalLow\DefaultCompany\ProjektniZadatakKolosej'
$out = 'C:\Users\svenm\Downloads\Kolosej\Output\Mjerenja'
$log = Join-Path $pdp 'Player.log'

New-Item -ItemType Directory -Force -Path $out | Out-Null

function Invoke-Benchmark([string]$flag, [string]$label, [int]$run, [int]$timeoutSec) {
    Write-Host "=== $label pokusaj $run ==="

    Get-ChildItem -Path $pdp -Filter 'benchmark_*.csv' -ErrorAction SilentlyContinue | Remove-Item -Force

    $argList = @($flag, '-screen-width', '1920', '-screen-height', '1080', '-screen-fullscreen', '1', '-logFile', $log)
    $p = Start-Process -FilePath $exe -ArgumentList $argList -PassThru
    if (-not $p.WaitForExit($timeoutSec * 1000)) {
        Write-Host "TIMEOUT nakon $timeoutSec s - gasim proces."
        try { $p.Kill() } catch { }
        Start-Sleep -Seconds 3
    }
    Start-Sleep -Seconds 3

    $logCopy = Join-Path $out ("Player_" + $label + "_" + $run + ".log")
    Copy-Item $log $logCopy -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path $pdp -Filter 'benchmark_*.csv' -ErrorAction SilentlyContinue | ForEach-Object {
        Copy-Item $_.FullName (Join-Path $out ($label + "_" + $run + "_" + $_.Name)) -Force
    }

    if (Test-Path $logCopy) {
        $hits = Select-String -Path $logCopy -Pattern 'Benchmark' -SimpleMatch
        if ($hits) { $hits | ForEach-Object { $_.Line } } else { Write-Host "(nema Benchmark redaka)" }
    }
}

for ($i = 1; $i -le 3; $i++) { Invoke-Benchmark '-benchmark' 'frames' $i 240 }
for ($i = 1; $i -le 3; $i++) { Invoke-Benchmark '-benchmark-runde' 'rounds' $i 1200 }

Write-Host "=== GOTOVO ==="
Get-ChildItem $out | Select-Object Name, Length | Format-Table -AutoSize | Out-String -Width 200
