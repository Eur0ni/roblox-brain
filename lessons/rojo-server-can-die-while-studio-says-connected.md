# The Rojo server can die while Studio's panel still says "connected"

**What happened:** Airplanes, 2026-11-22. A new `assets/Pets/*.rbxm` never showed up in Studio. Studio's Rojo panel said
connected to `localhost:34874`, but nothing was listening on that port any more (only the live game's 34872 was): the
updates folder's `rojo serve` had stopped some time before, silently. Script edits from before still looked synced, so it
was easy to miss.

**Fix:** when a change doesn't arrive, ask the port first: `curl -s -o /dev/null -w "%{http_code}" localhost:<port>/api/rojo`
(200 = alive) or `Get-NetTCPConnection -State Listen`. If it is down, start `rojo serve --port <port>` in its own window
(`Start-Process cmd /k ...` in the game folder), then in Studio dismiss the "Connect?" popup (it may offer the other
game's port), press Okay on the error, check the port box says this folder's port, Connect. Check a changed file arrived
before playtesting; a playtest started before the sync runs the old code.

**Rule:** a change that doesn't show up is a dead Rojo until the port answers. Related: `rojo-connect-with-a-desktop-click`.

**Also (Snow Day Shovelers, 2026-11-27):** with a game and two Studios open, free memory fell under 1 GB and the
`rojo serve` started with `Start-Process rojo.exe ... -WindowStyle Minimized` from Claude's PowerShell died twice
within minutes. `Start-Process cmd.exe -ArgumentList '/c', 'start "Game Rojo" /min rojo serve' -WorkingDirectory
<project>` (its own console window) stayed up. Writing the files into Studio another way (a local file server plus
setting `Source` from the MCP) is blocked by Claude Code's auto mode as undermining the Rojo-only rule: don't.
