# A left click that only lands in YOUR window (lesson: click-only-in-your-own-window).
#   safe-click.ps1 <window title part> <x> <y>     : bring that window (or its dialog) to the front, check the
#                                                    foreground title, then click; refuses (exit 1) otherwise
#   safe-click.ps1 <window title part> -1 -1       : only bring it to the front and say what is in front
# A dialog the window opened (e.g. "Import Preview", "Open 3D File") counts as yours: pass its title in -AlsoOk.
param([string]$Title, [int]$X, [int]$Y, [string[]]$AlsoOk = @('Import Preview', 'Open 3D File'))
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class SC {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
[SC]::SetProcessDPIAware() | Out-Null
function Get-FgTitle { $sb = New-Object System.Text.StringBuilder 512; [SC]::GetWindowText([SC]::GetForegroundWindow(), $sb, 512) | Out-Null; $sb.ToString() }
$mine = { param($t) ($t -like "*$Title*") -or ($AlsoOk | Where-Object { $t -like "*$_*" }) }
$fg = Get-FgTitle
if (-not (& $mine $fg)) {
  $p = Get-Process | Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*$Title*" } | Select-Object -First 1
  if ($p) { [SC]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep -Milliseconds 600 }
  $fg = Get-FgTitle
}
if (-not (& $mine $fg)) { "REFUSED: in front is '$fg', not '$Title'"; exit 1 }
if ($X -lt 0) { "front: '$fg'"; exit 0 }
[SC]::SetCursorPos($X, $Y) | Out-Null; Start-Sleep -Milliseconds 80
[SC]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero); [SC]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
"clicked $X,$Y in '$fg'"
