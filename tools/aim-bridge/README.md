# aim-bridge: real mouse and keys from a Studio playtest (Windows)

For checking first-person aiming and weapons with the real controls. Read
[lessons/real-mouse-aim-from-a-playtest.md](../../lessons/real-mouse-aim-from-a-playtest.md) first.

```
node aim_bridge.js 8791 30      # port, minutes (everything is let go when the time runs out)
```
POST plain-text lines to `http://127.0.0.1:8791/`: `m dx dy`, `d`, `u`, `c`, `kd W`, `ku W`, `k E` (A-Z, 0-9, SPACE).

Game side (temporary, never committed): a server Script that, in Play only and with `HttpService.HttpEnabled`, forwards
a RemoteEvent's string to the bridge with `HttpService:PostAsync`. The MCP's Luau VM can't do the HTTP itself in Play.

Before starting: Studio maximised and in front (`wait_still.ps1`, `fg_max.ps1`), the screen unlocked, and nobody using
the PC. OS input goes to the window in front.
