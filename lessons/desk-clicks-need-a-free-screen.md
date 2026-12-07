# Desk clicks need a free screen: check before the first click, not after

**What happened:** Tidewright, 6 Dec 2026, just before midnight. The import helper (`desk.ps1`: raise Studio, click the
Home tab's Import button, fill the file box) ran while Jakub was watching a stream full screen. Windows refused to
bring Studio to the front, the click at (752, 109) landed on the stream's page, and UI Automation then hung for 90 s
searching the whole desktop for the file box. Nothing was imported; the person's video got a stray click.

**Fix:** before any `Click` / `Keys`, look first:
1. `GetLastInputInfo` idle time. Someone pressed a key or moved the mouse in the last few minutes = the screen is
   theirs. (Watching a video can show a long idle time, so also do step 2.)
2. A screenshot (`Shot`, it doesn't take the focus). A full-screen video, a game, a call: stop.
3. After raising Studio, check `GetForegroundWindow` is Studio **and** the spot you click shows Studio in a fresh
   picture (`import-clicks-miss-on-a-busy-desktop`).

```powershell
Add-Type @"
using System; using System.Runtime.InteropServices;
public class Idle { [StructLayout(LayoutKind.Sequential)] public struct LII { public uint cbSize; public uint dwTime; }
[DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LII p); }
"@
$l = New-Object Idle+LII; $l.cbSize = 8; [void][Idle]::GetLastInputInfo([ref]$l)
[math]::Round(([Environment]::TickCount - $l.dwTime) / 1000)   # seconds since the person's last input
```

**While the screen is busy, a lot still works without it:** the Studio MCP (`run_code` in Edit,
`run_script_in_play_mode` with a client, reading a test probe's lines), `rojo build`, Blender in the background,
offline Luau tests, docs, commits. Leave the imports, screenshots, recordings and frame-time measurements (a busy
GPU spoils them) for when the person says the screen is free. Say what happened if a click went astray.

Related: [[import-clicks-miss-on-a-busy-desktop]], [[autonomous-asset-import]], [[desk-click-gotchas]].

## Again on 7 Dec 2026 (Tidewright Q28), and what now prevents it
An old helper (`q26_import_slow.ps1`) that waited only for **15 s** of idle ran while Jakub was on a Discord video call
sharing his screen; two clicks landed in Discord's chat area (nothing typed or sent). The checks above were not in
that script. What works now (Tidewright `LocalTools`/session scripts, copy them):
- **A call:** Discord's CPU over 4-5 s (`Get-Process Discord`, CPU sum difference). A video call with screen share is
  well over 0.08 of a core; idle Discord is ~0.01. Discord's UDP sockets were *not* a reliable sign (they come and go
  even without a call). The microphone consent registry did not show Discord either.
- **Idle:** 120-180 s without input before the first raise; and during a long wait (an import parse), stop if any
  input arrives - but only start that check a few seconds after your own last key, or your own Enter stops you.
- **Raising Studio:** Windows' foreground lock refused `SetForegroundWindow` while OBS's projector was in front. A
  single Alt press first (`keybd_event(0x12, ...)` down and up) lets it through.
- **Looking without the screen:** `PrintWindow(hwnd, hdc, 2)` (PW_RENDERFULLCONTENT) saves the Studio window's
  picture, 3D view included, **without bringing it to the front** - the person's screen is untouched. Use it for
  checks and edit-mode comparisons; it fails only when the window is minimised.
- **Import 3D now has an Import Queue panel** (Dec 2026): after a preview is cancelled or left, the file waits in
  the queue with a "Start Import" button. UI Automation can't see that panel (Qt), so it needs a real click.

Related: [[park-pooled-rigs-dont-unparent]], [[import-3d-by-desktop-clicks]].
