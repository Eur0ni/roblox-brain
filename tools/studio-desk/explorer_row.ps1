# Find the selected (blue) row in Studio's Explorer: scans a screen column for the selection colour.
#   . .\desk.ps1; . .\explorer_row.ps1; SelectedRowY -X 1845 -Top 110 -Bottom 380
function SelectedRowY([int]$X = 1845, [int]$Top = 110, [int]$Bottom = 380) {
  $h = $Bottom - $Top
  $bmp = New-Object System.Drawing.Bitmap 1, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($X, $Top, 0, 0, (New-Object System.Drawing.Size 1, $h))
  $ys = @()
  for ($y = 0; $y -lt $h; $y++) {
    $c = $bmp.GetPixel(0, $y)
    if ($c.B -gt 200 -and $c.R -lt 120 -and $c.G -gt 90 -and $c.G -lt 180) { $ys += ($y + $Top) }
  }
  $g.Dispose(); $bmp.Dispose()
  if ($ys.Count -eq 0) { return -1 }
  return [int](($ys[0] + $ys[-1]) / 2)
}
