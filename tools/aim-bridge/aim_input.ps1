# The input half of aim_bridge.js: reads command lines on stdin and sends real mouse/keyboard input.
# Function names avoid PowerShell aliases (MV is Move-Item, and an alias wins over a function of the same name).
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class AB { [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, UIntPtr e);
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint f, UIntPtr e);
[DllImport("user32.dll")] public static extern uint MapVirtualKey(uint c, uint t); }
"@
function Get-VKey([string]$k) { if ($k -eq 'SPACE') { return [byte]0x20 } return [byte][char]$k.ToUpper() }
function Send-KeyDown([string]$k) { $v = Get-VKey $k; [AB]::keybd_event($v, [byte][AB]::MapVirtualKey($v, 0), 0, [UIntPtr]::Zero) }
function Send-KeyUp([string]$k) { $v = Get-VKey $k; [AB]::keybd_event($v, [byte][AB]::MapVirtualKey($v, 0), 2, [UIntPtr]::Zero) }
# Start-Sleep -Milliseconds 2 really sleeps ~15 ms (Windows timer): an 80 px move took 0.3 s and the queue fell
# seconds behind the game. A 1 ms busy-wait per 4 px step keeps up.
$sw = [System.Diagnostics.Stopwatch]::new()
function Send-Move([int]$dx, [int]$dy) {
  $n = [math]::Max([math]::Ceiling([math]::Max([math]::Abs($dx), [math]::Abs($dy)) / 4), 1)
  $ax = 0.0; $ay = 0.0
  for ($i = 0; $i -lt $n; $i++) {
    $ax += $dx / $n; $ay += $dy / $n
    $mx = [int][math]::Round($ax); $my = [int][math]::Round($ay); $ax -= $mx; $ay -= $my
    [AB]::mouse_event(1, $mx, $my, 0, [UIntPtr]::Zero)
    $sw.Restart(); while ($sw.Elapsed.TotalMilliseconds -lt 1) { }
  }
}
[Console]::Out.WriteLine("input ready")
while ($true) {
  $l = [Console]::In.ReadLine()
  if ($null -eq $l -or $l -eq 'q') { break }
  $p = $l.Split(' ')
  switch ($p[0]) {
    'm' { Send-Move ([int]$p[1]) ([int]$p[2]) }
    'd' { [AB]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero) }
    'u' { [AB]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero) }
    'c' { [AB]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 50; [AB]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero) }
    'kd' { Send-KeyDown $p[1] }
    'ku' { Send-KeyUp $p[1] }
    'k' { Send-KeyDown $p[1]; Start-Sleep -Milliseconds 60; Send-KeyUp $p[1] }
  }
}
foreach ($k in 'W', 'A', 'S', 'D', 'SPACE') { Send-KeyUp $k }
[AB]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
