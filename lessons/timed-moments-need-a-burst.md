# A moment that lasts 3 seconds: a burst of desktop pictures, timed by the client

**What happened:** Airplanes, 2026-11-19. A new 2.8-second shot in the new-world tour (the boss arena) had to be seen.
The Studio connection's `screen_capture` came back after the tour had ended: it only showed the player at the spawn
again. Holding the camera from a script doesn't help either: the shot's boss copy and its light are gone once the
tour ends.

**Fix:**
1. Start `tools/desk-click/burst.ps1` in the background (Studio in front, its 3D view's place measured from one
   `screen.ps1 shot`): about 70 small pictures, one every 0.35 s, each named by its time in Unix milliseconds.
2. Start the moment (here: `teleport` through DevTools into a world whose tour was reset).
3. A client script waits for the moment and returns when it began and ended, in `DateTime.now().UnixTimestampMillis`
   (here: the camera's Z passing the arena's).
4. Look only at the pictures named between those two numbers: one early, one late.

Both clocks are the same Windows clock, so the names and the client's numbers line up to a few milliseconds.

**Rule:** for anything shorter than about 5 seconds (a cutscene shot, a flash, a popup), don't try to hit it with
`screen_capture`: record a burst and let the client say which pictures matter. Related: `play-capture-stale-frame`,
`mcp-capture-works-in-playtest`.
