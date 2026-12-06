# Real mouse aiming in a first-person playtest: an input bridge, and five traps on the way

**What happened:** Odyssey 9, 2026-12-06. The owner wanted the boss fight recorded "with normal first-person controls",
and normal mouse aiming and weapon hits checked. The MCP's `user_mouse_input` moves the pointer to a spot. It doesn't
send the relative mouse movement that turns a locked first-person camera, so the shots never aimed. Faking the camera
from code doesn't count: the owner asked for the real controls.

**Fix: `tools/aim-bridge/`.** Real OS input, driven by the playtest itself:
- `node aim_bridge.js 8791 30` listens on 127.0.0.1:8791 for 30 minutes and pipes command lines into one long-running
  PowerShell (`aim_input.ps1`). It calls `mouse_event`/`keybd_event`, so there's no 1 s PowerShell start per move.
- Commands: `m dx dy` (relative move), `d`/`u` (left button down/up), `c` (click), `kd K`/`ku K`/`k K` (key down/up/press).
  When the time runs out or the process stops, every button and key is let go.
- In the game, a temporary server Script (Play only, `HttpService.HttpEnabled` on, never committed) gets a
  RemoteEvent from the client and POSTs the lines to the bridge. The client side reads the camera and the target each
  frame, works out the turn in pixels and fires the remote.
- Measured in Odyssey 9 (default sensitivity): about **7 pixels per degree**, and a negative dy looks up.

**The traps:**
1. **`Start-Sleep -Milliseconds 2` sleeps about 15 ms** (the Windows timer). An 80 px move in 4 px steps took 0.3 s, the
   queue fell seconds behind, and the aim "went the wrong way" (it was still running old moves). Fix: a 1 ms
   `Stopwatch` busy-wait per step. Steps of about 4 px: bigger ones trip the pointer acceleration.
2. **A PowerShell alias beats your function.** A helper called `mv` ran `Move-Item`. Use Verb-Noun names (`Send-Move`).
3. **The MCP's own Luau VM can't make HTTP calls in Play.** The `pcall` hid the error and nothing reached the bridge. The
   HTTP has to come from a real game Script (the temporary one above), and the MCP only fires the remote from the
   Client side.
4. **Low ceilings cut jumps short.** The boss's floor slam lets you dodge by being in the air, but a low room ceiling
   left only 0.16 s of airtime. A bot jumping on the slam's animation missed every time. That's a game defect, not a
   bot problem: test a "jump to dodge" against the real room height.
5. **The window must be in front and the screen unlocked.** OS input goes to whatever has focus. Run
   `wait_still.ps1` and `fg_max.ps1` first, and stop the bridge (or let it time out) before anyone touches the PC.

**Rule:** to check real aiming, drive the real mouse; don't set the camera from code. Keep the bridge's time limit
short, and delete the temporary HTTP script before saving the place. Related:
[first-person-mouse-locked](first-person-mouse-locked.md), [mcp-prompt-test-camera](mcp-prompt-test-camera.md),
[desk-clicks-need-a-free-screen](desk-clicks-need-a-free-screen.md).
