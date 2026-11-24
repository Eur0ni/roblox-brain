# Thousands of parts that move: one BulkMoveTo a frame, only for what moves near the camera

**What happened:** Grass game, 2026-11-22. Each device draws one grass tuft per field cell (4,096 to 16,384 anchored
MeshParts, all clones of one mesh) and sinks a tuft when it's cut. Cutting was cheap (0.1 ms a frame), but the regrow
wave, every tuft rising from the middle out over 1.8 s, cost 10.8 ms a frame on a PC with 16,384 tufts (FPS 46). Every
waiting tuft sat in the per-frame list, and every tuft animated, even 200 studs away. Also: `Enum.BulkMoveMode` has
`FireCFrameChanged` and `FireAllEvents`; there is no `FireNoEvents` (that error ran every frame).

**Fix:**
- One `Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)` a frame, for the parts that move.
- A wave keeps a list sorted by start time (worked out once when the field is built) and lets each cell into the
  moving list only when the wave reaches it.
- Parts far from the camera (over about 45 studs) jump to their end place in one move instead of animating.
  Result: 2.9 ms at the peak instead of 10.8, and it no longer grows with the field.

**On a phone:** the same 4,096 tufts (320 triangles each, 1.31M in all, 10 bots cutting) ran at 120 FPS on Zrzyman's
phone in a published test place, the phone's top rate, exactly the same as plain blocks. One cloned MeshPart per cell
is fine for a field of this size; no EditableMesh or chunk meshes needed. Past 16,384 cells (a 512 field), draw only
near the camera: `big-field-draw-near-the-camera`.

**Rule:** for many anchored parts that move, keep a list of the moving ones, move them together once a frame, and only
animate what the camera can see up close. Identical meshes are drawn together by the engine, so thousands of clones
cost little to draw while they stand still. Related: `count-triangles-before-placing-many`.
