# Hide a whole area on the client while a mode runs, and put it back exactly

**What happened:** Tidewright, 2026-12-06. The strategy board floats over the sea, but the spawn harbor (about 230
detailed parts), the moored ship and the player's own character still showed at the edge of five of the six seat
views and at the widest zoom. Moving the harbor or the board would have changed the map and the server.

**Fix:** a small client module (`Match/SceneSplit` in Tidewright) that runs only while the match camera is on:
- For each root (`Dock`, `MooredShipV2`): every BasePart and Decal/Texture gets `LocalTransparencyModifier = 1`;
  lights, particles, beams, trails, fire, smoke, sparkles, highlights, prompts, Billboard and Surface GUIs get
  `Enabled = false`. The original value of each is saved in a table first.
- `DescendantAdded` on each root and `Workspace.ChildAdded` catch pieces that stream in later.
- Characters: `LocalTransparencyModifier` resets every frame, so set it again on `RenderStepped`.
- `leave()` puts every saved value back and disconnects everything.
Collisions, `Transparency`, replication and the server are untouched, so nothing else in the game can notice.

**Check it with numbers, not by eye:** a test probe listed the drawn non-board instances in view by root
(`ProbeIntrude`): before, Dock ~230, the character 22, the ship 4; after, 0 in all six seats, at the widest zoom and
next to the harbor edge. After the match ended the counts came back the same.

**Rule:**
- To keep one mode's view clean, hide on the client with `LocalTransparencyModifier` / `Enabled`, never by changing
  `Transparency`, `Parent` or the server's map.
- Save and restore the exact old values (a light that was already off must stay off).
- Watch for late pieces (streaming) and re-apply on characters every frame.
- Prove it with a count of drawn parts per root, in every camera you ship.

Related: [[see-through-sea-layers-cost-gpu]], [[client-numbers-through-a-test-remote]].
