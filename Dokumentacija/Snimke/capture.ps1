# M0 / Z0.3 - snimke ekrana iz builda (dokaz pokretanja).
# Snima cijeli zaslon dok build radi.
# Datoteka je namjerno bez dijakritike (PowerShell 5.1 cita .ps1 kao ANSI).
param(
    [string]$Prefix = 'arena',
    [int]$Count = 3,
    [int]$IntervalSec = 12,
    [int]$DelaySec = 0
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

$out = 'C:\Users\svenm\Downloads\Kolosej\Output\Snimke'
New-Item -ItemType Directory -Force -Path $out | Out-Null

if ($DelaySec -gt 0) { Start-Sleep -Seconds $DelaySec }

for ($i = 1; $i -le $Count; $i++) {
    $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
    $path = Join-Path $out ("{0}_{1:d2}.png" -f $Prefix, $i)
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    Write-Host "snimljeno: $path"
    if ($i -lt $Count) { Start-Sleep -Seconds $IntervalSec }
}
