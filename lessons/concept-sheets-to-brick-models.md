# From an image tool's concept sheet to a brick model

**What happened:** for Airplanes' World 4 (2026-11-17), the owner made 12 concept sheets with an image tool from
Claude's written descriptions (front, side and 3/4 views), and Claude turned them into Brick Toon models in Blender in
one batch. The first sheets came back as photos of a real toy kit on a table: mixed brick sizes, curved and
see-through pieces, printed cartoon faces with eyelashes, fine fern leaves. The owner felt "he still doesn't get the
style". The models themselves then went wrong in the same few ways, every time.

**Fix (the pictures):** give the image tool one of our own finished renders as the style example ("in exactly the
style of this picture"), and say what it is not: "a 3D model from a blocky video game, rendered in a game engine, NOT a
photo of a real toy or brick set; only identical small cubes, each with one stud; no curved, long or see-through
pieces; faces made of cubes: square eyes with one white square for the shine". Even the toy-photo sheets were good
enough to build from: what matters is the outline, the pose and the colours.

**Fix (the models)** (Airplanes `art/props/w4kit.py`, copied to `tools/blender-brickkit/studkit.py`):
- **Shapes in studs**, not in bricks: ellipsoids, tubes along a path, cones, boxes, a fill with a colour function.
  A colour function sees where on the shape a brick is (the underside, the throat, a stripe), so one call paints too.
- **Proportions are where it goes wrong**: our first heads were too small (a sphinx, a dragon prow, a dinosaur), a
  robot too thin, a skull lying the wrong way round. Build that piece in its own grid and `stamp` it into the model
  turned and scaled (`stamp(dst, src, pivot, yaw, scale=1.3)`); a small model gets a finer grid, stamped up to size,
  so it keeps its detail at the same brick size.
- **Look from the concept's own three views**, and render ours from the same three, the concept on top: the side view
  shows what the 3/4 hides (a frill seen edge-on, a headcloth hiding the face).
- **Warm the colours**: under the test render's blue sky, cream, sand, wood and leather read grey-green. Pick them
  warmer and more saturated than the concept looks.
- **Triangles go on single-brick lines**: ferns, leaflets and crowds cost the most; big plain shapes merge into cheap
  faces. When the faces alone use the budget, there is nothing left for studs: cut the fiddly bits first.

**Rule:** a concept sheet is for the outline, the pose and the colours, never the brick style (when the owner asks
for the picture itself, copy it measured: `copy-the-reference-picture-measured.md`). Render our model from
the concept's own views beside it, compare head size, limb thickness and what the side view shows, and fix with a
turned or scaled piece before the details. The owner still OKs the pictures before any import.
