param([string]$outDir, [double]$seconds = 12, [string]$title = '*Roblox Studio*', [int]$width = 960,
      [double]$fx = 0.0, [double]$fy = 0.185, [double]$fw = 0.905, [double]$fh = 0.585)
# Real-time clip of a Studio window WITHOUT bringing it to the front (PrintWindow, PW_RENDERFULLCONTENT): the person's
# screen is untouched. Grabs as fast as it can (about 9-11 frames a second on an 8 GB laptop), crops to the 3D view
# (fractions of the window; the defaults fit a maximized Studio with the Output below), saves 0000.jpg...,
# times.txt (index, ms since frame 0) and start.txt (wall clock of frame 0, HH:mm:ss.fff).
# Then: node cut_clips.js <outDir> none <clipsDir> name=HH:MM:SS.mmm-HH:MM:SS.mmm ...  (by times the play script printed)
#       blender -b --factory-startup --python frames_to_mp4.py -- <clipDir> <out.mp4> <fps it printed>
# Lesson: lessons/recordings-without-a-video-tool.md ("Real time").
Add-Type -AssemblyName System.Drawing
if (-not ('BgClip' -as [type])) {
Add-Type @"
using System; using System.Runtime.InteropServices;
public class BgClip {
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
}
[void][BgClip]::SetProcessDPIAware()
New-Item -ItemType Directory -Force $outDir | Out-Null
Get-ChildItem $outDir -Filter *.jpg -ErrorAction SilentlyContinue | Remove-Item -Force
$p = Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like $title } | Select-Object -First 1
if (-not $p) { "no Studio window like '$title'"; exit 1 }
$h = $p.MainWindowHandle
$enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 86L
$r = New-Object BgClip+RECT
[void][BgClip]::GetWindowRect($h, [ref]$r)
$w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
$src = New-Object System.Drawing.Rectangle ([int]($w * $fx)), ([int]($ht * $fy)), ([int]($w * $fw)), ([int]($ht * $fh))
$oh = [int]($src.Height * $width / $src.Width); if ($oh % 2) { $oh++ }
$bmp = New-Object System.Drawing.Bitmap $w, $ht
[DateTime]::Now.ToString("HH:mm:ss.fff") | Set-Content (Join-Path $outDir "start.txt")
$sw = [Diagnostics.Stopwatch]::StartNew()
$n = 0; $log = New-Object System.Collections.Generic.List[string]
while ($sw.Elapsed.TotalSeconds -lt $seconds) {
  $t = $sw.ElapsedMilliseconds
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc(); [void][BgClip]::PrintWindow($h, $hdc, 2); $g.ReleaseHdc($hdc); $g.Dispose()
  $s = New-Object System.Drawing.Bitmap $width, $oh
  $g2 = [System.Drawing.Graphics]::FromImage($s); $g2.InterpolationMode = 'Bilinear'
  $g2.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0, 0, $width, $oh), $src, 'Pixel'); $g2.Dispose()
  $s.Save((Join-Path $outDir ('{0:D4}.jpg' -f $n)), $enc, $ep); $s.Dispose()
  $log.Add("$n $t"); $n++
}
$bmp.Dispose()
$log | Set-Content (Join-Path $outDir 'times.txt')
"frames $n in $([math]::Round($sw.Elapsed.TotalSeconds,1)) s = $([math]::Round($n / $sw.Elapsed.TotalSeconds,1)) fps"
