# A burst of quick screen pictures of one area, each file named by its time in Unix milliseconds, for checking a moment
# that is over before the Studio connection's screen_capture comes back (a 3-second cutscene shot, a flash).
# Run it in the background, start the moment, and have a client script note when the moment began and ended in
# DateTime.now().UnixTimestampMillis: the pictures between those two numbers are the ones to look at.
# (lessons/timed-moments-need-a-burst.md)
#   burst.ps1 -Dir <folder> -Left 290 -Top 125 -Width 1105 -Height 880 [-Count 70] [-EveryMs 350] [-Small 640]
# Left/Top/Width/Height: Studio's 3D view in screen points (take one `screen.ps1 shot` first and measure it).
param([string]$Dir, [int]$Left, [int]$Top, [int]$Width, [int]$Height, [int]$Count = 70, [int]$EveryMs = 350,
      [int]$Small = 640)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
New-Item -ItemType Directory -Force $Dir | Out-Null
$smallH = [int]($Height * $Small / $Width)
for ($i = 0; $i -lt $Count; $i++) {
    $ms = [DateTimeOffset]::Now.ToUnixTimeMilliseconds()
    $bmp = New-Object System.Drawing.Bitmap $Width, $Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($Left, $Top, 0, 0, $bmp.Size)
    $out = New-Object System.Drawing.Bitmap $bmp, $Small, $smallH
    $out.Save((Join-Path $Dir "$ms.jpg"), [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $g.Dispose(); $bmp.Dispose(); $out.Dispose()
    Start-Sleep -Milliseconds $EveryMs
}
"done: $Count pictures in $Dir"
