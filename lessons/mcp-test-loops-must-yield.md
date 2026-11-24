# A test loop run through the MCP must wait on every pass, or Studio freezes for good

**What happened:** Grass game, 2026-11-22. A script on a playtest's Client side (through the Studio MCP, in a
`task.spawn`) walked the player round the field for a 45-minute test. One path through its loop never waited: with a
full bag, standing on the spot it walks to for a container, `walkTo` returned at once, and so did the next step. The
loop spun without yielding and Studio stopped answering ("Not Responding" in Task Manager; every MCP call timed out).
Game scripts get Roblox's "Script timeout: exhausted allowed execution time" error and are stopped; code from the MCP
has no such limit, so nothing stopped it. Hours of test time were lost before anyone looked.

**Find it:** Studio writes a log per window in `%LOCALAPPDATA%\Roblox\logs` (`..._Studio_..._last.log`; search for the
process id). `[FLog::HangMonitor]` / `Hang Detected` gives the time the hang started; the game's own lines
(`[FLog::CreatorOutput]`) just before it say what the game was doing. No game error before it means the MCP's own code.

**Fix:** a `task.wait()` at the top of every loop in MCP test code, not only inside the branches that walk. Any wait
for a condition gets a time limit. Close a frozen test window by its title only (`close-only-your-own-studio`).

**Rule:** every loop in code sent through the MCP yields on every pass. Check long tests within a few minutes of
starting them (is the player moving, is the number going up?), not at the end. Related: `mcp-calls-run-one-at-a-time`.

**Again, 2026-11-24:** the pacing script's `walkTo` returned at once when the player already stood at its target (a
glowing patch it walked to and stopped on), so the loop spun and Studio froze 3 minutes in: the game's output stopped,
every MCP call timed out, Studio kept one CPU core busy. In auto mode the permission check refused closing Studio from
a command: ask the person to close it (taskbar, Close window, Close the program), reopen the place and press Rojo's
Connect.

**Waiting for a long test, 2026-11-24 (Grass, 10 tractor bots):** MCP calls on the Server side that waited 30+ seconds
started failing ("Target is not reachable ... DMN_ID_PLAYSERVER"), while calls without a wait still worked. Keep the
test's result in a Workspace attribute (it replicates) and wait on the **Client** side: waits of 110 s worked there.
