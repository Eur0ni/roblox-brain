# Moving scenery: one beat from the server's clock, hinges on a part, only near the camera

**What happened:** Airplanes, Update Two (2026-11-21): a whole world (World 5, "Rhythm Land") whose scenery moves to
music: drums bounce, piano keys press in waves, mirror balls spin, about 780 movers. Two things went wrong first:
1. **Nothing moved**: the map builder builds a world round (0, 0, 0) and moves it into place with `Model:TranslateBy`.
   That moves the parts, but a nested model's `WorldPivot` (the hinge set with `model.WorldPivot = ...`) stays behind at
   the old spot, so every mover swung round a point thousands of studs away.
2. Movers on free sines looked random; on one beat the lane looks alive.

**Fix:**
- A beat from the server's clock: `beats = Workspace:GetServerTimeNow() * bpm / 60` (shared/Beat.luau). Every screen is
  in time without any network traffic.
- Each mover's hinge on one of its own parts: `root.PivotOffset = root.CFrame:ToObjectSpace(hinge)`,
  `model.PrimaryPart = root` (see `primarypart-pivot-beats-worldpivot`). Read it back with `model:GetPivot()`.
- How it moves in attributes (`Move` = bounce, press, slide, sway, swing, spin, twang, rise, flash; `Amount`, `Beats`,
  `Phase` for a wave along a row, `Axis`), tagged `BeatMover`. One client module moves them all.
- Only within ~450 studs of the camera (half on low quality), re-checked twice a second; one `Workspace:BulkMoveTo` a
  frame for all the parts; parts put back at rest when they leave the range.
- Each mover stays inside its own stage; flying events (things round the player's plane) clamp their Z to the stage's
  range, so nothing drifts into the next one.

**Rule:** a world that moves: one shared clock, hinges on parts not WorldPivot, distance-gated and batched. Test that a
mover really moves (sample a part's position over a second) before calling it done. Related:
`primarypart-pivot-beats-worldpivot`, `rojo-rbxm-loses-primarypart`, `client-motion-drift`.
