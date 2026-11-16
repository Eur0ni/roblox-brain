# Screenshots hang when Studio is minimized

**What happened:** the MCP screen capture hung, and RenderStepped effects didn't run in
playtests, while the Studio window was minimized or hidden. Code calls still worked.

**Also:** in Airplanes' playtests (2026-11-05), when several captures were sent together, the first
came back and at least one of the others ran past 120 s and failed when play stopped. Code calls kept
working. The cause wasn't found: it may be the sending together, or the window.

**Also (Airplanes, 2026-11-16):** right after a playtest was stopped, Studio stopped drawing altogether: captures came
back black or hung, and in the next playtest `RenderStepped` fired 0 times a second (`Heartbeat` still 60), so thrown
planes never moved and no client effect ran. Restoring the minimized window and bringing it to the front did not bring
it back. Code calls, the server and tweens kept working. Restarting Studio would have needed the person to save first.
Check it in one call: count `RenderStepped` for a second from the Client side; 0 means nothing visual can be tested.
Then test the logic from code (run each effect's setup, count the parts it makes, read what the UI shows) and tell the
person exactly what wasn't seen yet.

**Rule:** before screenshots or visual tests, ask the user to bring Studio to the front. Send one
capture at a time, the most important first, and don't let a test depend on one: measure from the
Client side, and tell the person what you never saw.
