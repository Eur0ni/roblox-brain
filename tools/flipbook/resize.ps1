# Resize captured Studio frames for a flipbook: crops off the Studio window chrome (the same default region as the
# contact sheets) and saves small JPEGs. Usage: resize.ps1 -listFile <txt, one path per line> -outDir <dir> -width 760
param([string]$listFile, [string]$outDir, [int]$width = 760, [int]$cx = 10, [int]$cy = 175, [int]$cw = 1738, [int]$ch = 842, [int]$quality = 72)
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force $outDir | Out-Null
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$params = New-Object System.Drawing.Imaging.EncoderParameters 1
$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]$quality)
$h = [int]($width * $ch / $cw)
$i = 0
foreach ($p in Get-Content $listFile) {
  if (-not $p) { continue }
  $im = [System.Drawing.Image]::FromFile($p)
  $bmp = New-Object System.Drawing.Bitmap $width, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($im, (New-Object System.Drawing.Rectangle 0, 0, $width, $h), (New-Object System.Drawing.Rectangle $cx, $cy, $cw, $ch), [System.Drawing.GraphicsUnit]::Pixel)
  $name = '{0:D4}.jpg' -f $i
  $bmp.Save((Join-Path $outDir $name), $codec, $params)
  $g.Dispose(); $bmp.Dispose(); $im.Dispose()
  $i++
}
"resized $i"
