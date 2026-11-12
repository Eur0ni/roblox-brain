# Screenshots hang when Studio is minimized

**What happened:** the MCP screen capture hung, and RenderStepped effects didn't run in
playtests, while the Studio window was minimized or hidden. Code calls still worked.

**Also:** in Airplanes' playtests (2026-11-05), when several captures were sent together, the first
came back and at least one of the others ran past 120 s and failed when play stopped. Code calls kept
working. The cause wasn't found: it may be the sending together, or the window.

**Rule:** before screenshots or visual tests, ask the user to bring Studio to the front. Send one
capture at a time, the most important first, and don't let a test depend on one: measure from the
Client side, and tell the person what you never saw.
