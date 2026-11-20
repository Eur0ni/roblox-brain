# A phone's first load: send less, and lift the loading screen only when the world looks right

**What happened:** Airplanes, 2026-11-20. On an iPhone 12 the first load took about 10 seconds, then the sky was black
and the player had no body for about 5 more. StreamingEnabled was off, so the phone downloaded the whole map (39,331
pieces, 2,259 different meshes) before it could start. The custom loading screen lifted once the game and the HUD
were there, but never waited for the sky's pictures or the avatar.

**Fix:**
- Things only needed sometimes wait in **ServerStorage** (never sent to a player) and go into Workspace when needed.
  The three boss arenas (8,783 pieces) go in from the boss's JOIN banner (30 s to download before anyone stands on
  them) until everyone is home. A one-player cutscene that shows one gets a copy in that player's **PlayerGui**
  (sent to them alone), which their client moves into the map. The load went from about 10 s to about 4 s.
- The loading screen also waits for `player:HasAppearanceLoaded()` (the body) and
  `ContentProvider:PreloadAsync({ sky })` (a sky with no pictures yet is drawn black), with a time limit.
- A client script that hid arenas locally checked a `moving` flag in `AncestryChanged`. Signals are **deferred**:
  they arrive after the flag was cleared, so the script forgot the arena and players fell through the floor.
  Remember where you last put the instance and compare with that instead.

**Rule:** count a map before launch: instances and *different* MeshIds per folder (each different mesh is its own
download). Anything big that only some moments need lives in ServerStorage. Never trust a flag around a property
change in a signal handler: signals are deferred.
