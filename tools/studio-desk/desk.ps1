# Desk automation for the signed-in Roblox Studio (Agent 2, Phase 3). Ordinary input only: screenshots, clicks, keys,
# Windows UI Automation. Never types passwords or PINs, never touches security prompts.
#   . .\desk.ps1   then:
#   Shot <png> [maxWidth]            full-screen screenshot (DPI-aware), scaled down to maxWidth (default 1600)
#   Click <x> <y> [-Right] [-Double] click at real screen pixels
#   Keys <sendkeys text>             SendKeys to the focused window
#   Uia <titlePart> [depth]          list UI Automation elements of a top window (name, type, rect)
#   UiaFind <titlePart> <namePart>   first element whose Name contains namePart -> its rect centre
#   Front <titlePart>                bring a top window to the front
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
if (-not ('DeskNative' -as [type])) {
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class DeskNative {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
}
"@
}
[void][DeskNative]::SetProcessDPIAware()

function Shot([string]$out, [int]$maxWidth = 1600) {
  $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Left, $b.Top, 0, 0, $bmp.Size)
  $scale = [Math]::Min(1.0, $maxWidth / $b.Width)
  $w = [int]($b.Width * $scale); $h = [int]($b.Height * $scale)
  $small = New-Object System.Drawing.Bitmap $bmp, $w, $h
  $small.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose(); $small.Dispose()
  "screen $($b.Width)x$($b.Height) saved ${w}x${h} (multiply picture coords by $([Math]::Round(1/$scale,4)))"
}

function Click([int]$x, [int]$y, [switch]$Right, [switch]$Double) {
  [void][DeskNative]::SetCursorPos($x, $y)
  Start-Sleep -Milliseconds 120
  $down = if ($Right) { 0x0008 } else { 0x0002 }
  $up = if ($Right) { 0x0010 } else { 0x0004 }
  $n = if ($Double) { 2 } else { 1 }
  for ($i = 0; $i -lt $n; $i++) {
    [DeskNative]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 40
    [DeskNative]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80
  }
}

function Keys([string]$text) { [System.Windows.Forms.SendKeys]::SendWait($text) }

function TopWindow([string]$titlePart) {
  $root = [System.Windows.Automation.AutomationElement]::RootElement
  $all = $root.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition)
  foreach ($w in $all) { if ($w.Current.Name -like "*$titlePart*") { return $w } }
  return $null
}

function Front([string]$titlePart) {
  $w = TopWindow $titlePart
  if (-not $w) { return "no window like $titlePart" }
  $h = [IntPtr]$w.Current.NativeWindowHandle
  [void][DeskNative]::ShowWindow($h, 9); [void][DeskNative]::SetForegroundWindow($h)
  "front: $($w.Current.Name)"
}

function Uia([string]$titlePart, [int]$depth = 3) {
  $w = TopWindow $titlePart
  if (-not $w) { return "no window like $titlePart" }
  $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
  $lines = New-Object System.Collections.Generic.List[string]
  function Walk($e, $d) {
    $r = $e.Current.BoundingRectangle
    $lines.Add(("{0}{1} [{2}] ({3},{4} {5}x{6})" -f ('  ' * $d), $e.Current.Name, $e.Current.ControlType.ProgrammaticName.Replace('ControlType.', ''), [int]$r.X, [int]$r.Y, [int]$r.Width, [int]$r.Height))
    if ($d -ge $depth) { return }
    $c = $walker.GetFirstChild($e)
    while ($c) { Walk $c ($d + 1); $c = $walker.GetNextSibling($c) }
  }
  Walk $w 0
  $lines -join "`n"
}

function UiaFind([string]$titlePart, [string]$namePart) {
  $w = TopWindow $titlePart
  if (-not $w) { return $null }
  $all = $w.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
  foreach ($e in $all) {
    if ($e.Current.Name -like "*$namePart*") {
      $r = $e.Current.BoundingRectangle
      return [pscustomobject]@{ Name = $e.Current.Name; Type = $e.Current.ControlType.ProgrammaticName; X = [int]($r.X + $r.Width / 2); Y = [int]($r.Y + $r.Height / 2); El = $e }
    }
  }
  return $null
}
