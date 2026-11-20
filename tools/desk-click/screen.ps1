# Desktop helper for driving Studio's own (non-game) buttons, which the Studio connection can't press.
#   screen.ps1 shot <out.png> [scale]        : a picture of the whole screen
#   screen.ps1 front <window title part>     : bring that window to the front (and maximise it)
#   screen.ps1 click <x> <y>                 : a left click at that screen point
#   screen.ps1 rclick <x> <y>                : a right click there (the Explorer's menu: Save / Export)
#   screen.ps1 type <SendKeys text>          : types into whatever has the keyboard ("^a" = Ctrl+A, "{ENTER}")
#   screen.ps1 windows                       : every visible window's title and place
param([string]$Action, [string]$A = '', [string]$B = '', [string]$C = '')
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class Win {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
}
"@
[Win]::SetProcessDPIAware() | Out-Null
switch ($Action) {
  'shot' {
    $scale = if ($B) { [double]$B } else { 1 }
    $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap $area.Width, $area.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($area.Left, $area.Top, 0, 0, $bmp.Size)
    if ($scale -ne 1) {
      $small = New-Object System.Drawing.Bitmap ([int]($area.Width * $scale)), ([int]($area.Height * $scale))
      $g2 = [System.Drawing.Graphics]::FromImage($small)
      $g2.InterpolationMode = 'HighQualityBicubic'
      $g2.DrawImage($bmp, 0, 0, $small.Width, $small.Height)
      $small.Save($A, [System.Drawing.Imaging.ImageFormat]::Png)
    } else { $bmp.Save($A, [System.Drawing.Imaging.ImageFormat]::Png) }
    "screen $($area.Width)x$($area.Height) at $($area.Left),$($area.Top) -> $A (scale $scale)"
  }
  'front' {
    $p = Get-Process | Where-Object { $_.MainWindowTitle -like "*$A*" } | Select-Object -First 1
    if (-not $p) { "no window like '$A'"; break }
    # Windows only lets a program take the front right after a key press: tap Alt first.
    [Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [Win]::ShowWindow($p.MainWindowHandle, 6) | Out-Null
    [Win]::ShowWindow($p.MainWindowHandle, 3) | Out-Null
    [Win]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
    Start-Sleep -Milliseconds 800
    $r = New-Object Win+RECT; [Win]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null
    "front: $($p.MainWindowTitle) at $($r.L),$($r.T) to $($r.R),$($r.B); foreground now: $([Win]::GetForegroundWindow() -eq $p.MainWindowHandle)"
  }
  'click' {
    [Win]::SetCursorPos([int]$A, [int]$B) | Out-Null
    Start-Sleep -Milliseconds 150
    [Win]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 60; [Win]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    "clicked $A,$B"
  }
  'rclick' {
    [Win]::SetCursorPos([int]$A, [int]$B) | Out-Null
    Start-Sleep -Milliseconds 150
    [Win]::mouse_event(8, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 60; [Win]::mouse_event(16, 0, 0, 0, [UIntPtr]::Zero)
    "right-clicked $A,$B"
  }
  'type' {
    [System.Windows.Forms.SendKeys]::SendWait($A)
    "typed"
  }
  'windows' {
    Get-Process | Where-Object { $_.MainWindowTitle } | ForEach-Object {
      $r = New-Object Win+RECT; [Win]::GetWindowRect($_.MainWindowHandle, [ref]$r) | Out-Null
      "{0,-18} {1}  [{2},{3} to {4},{5}]" -f $_.ProcessName, $_.MainWindowTitle, $r.L, $r.T, $r.R, $r.B
    }
    "foreground: " + (Get-Process | Where-Object { $_.MainWindowHandle -eq [Win]::GetForegroundWindow() } | Select-Object -First 1).ProcessName
  }
}
