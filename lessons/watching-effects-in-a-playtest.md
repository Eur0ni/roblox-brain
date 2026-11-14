# Watching fast effects in a playtest (and what they really look like)

**What happened:** on 2026-11-15 (Airplanes) three planes got trails and moving parts. "No errors" said nothing about how
they looked, and looking was hard: a flight lasts 5 seconds at 180 studs a second, and a screenshot takes a few seconds.

**How to look:**
- In Play, the screenshot tool's camera position is ignored. Hold the camera yourself on the Client side:
  `RunService:BindToRenderStep("Look", Enum.RenderPriority.Last.Value + 1, function() camera.CFrame = ... end)`, and
  unbind it afterwards. The game's own scripted camera (a flight camera) can still win: then use that view.
- Hide the ScreenGuis for the picture, remember their names in an attribute, and turn them back on.
- For anything fast, build a slow copy to look at: on the Client side `require` the game's loader, make the model, start
  its effect, and move it round a wide circle for a minute with the camera flying beside it. Swap the model through a
  Workspace attribute, so one loop shows every variant.
- To find what an odd shape on the screen is, don't use `GetPartBoundsInRadius`: it skips parts with `CanQuery = false`,
  which is every effect part. List the effect's folder instead.
- Prove motion with numbers too: read a weld's `C0` twice, 0.3 s apart.

**What the first try looked like, and the fix:**
- See-through Neon cubes read as dull loose bricks next to the camera. Sparks: small, solid, flicker by size.
- One see-through white ball read as a soap bubble, not steam. A steam puff: three solid white balls close together,
  growing, then fading. (For real bubbles the see-through ball is right.)
- A PointLight inside a small model washed out pale ground under it. Keep it soft (Brightness about 0.9).
- Bits that lose the plane's speed drift back past a camera that follows from behind, so they pass very close to it:
  judge their size from that view, not from the side.

**Rule:** after adding an effect, look at it from where the player's camera is, in motion, before calling it done.
