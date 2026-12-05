# Finding see-through gaps: a bright plate behind the wall, and where it must sit

**What happened:** on 2026-12-06 (Odyssey 9) the owner saw pale triangles in both top corners of a door frame. The
first check put a magenta neon plate (client only) inside the wall's thickness: magenta showed in the two outer
corners and also as slivers at the door leaf's inner corners. Agent 2 doubted the slivers; redone with the plate
behind the wall's back plate, only the two outer corners showed. The slivers were the probe itself, poking through
the leaf's own shape.

**Cause of the real gaps:** the wall cladding had a rectangular hole, but the door frame's top corners were cut at 45
degrees, so two triangles had no wall behind them. Fixed in the wall mesh (plates under the cut corners); the ray test
went from 1732 see-through rays to 46, and those 46 were the leaf's own designed slots.

**How:**
- Put a client-only neon plate (bright magenta, `CanCollide`/`CanQuery` false) BEHIND the last solid layer of the
  wall, never inside it, and look from the player's approach and up close. Magenta = a real hole.
- Meshes with `CanQuery = false` ignore raycasts: set it true for the check, then back.
- A ray grid through the opening counts holes in numbers; know which holes are the design (slots, louvres) before
  you call them gaps.
- An artist's ray test in Blender is not the in-game check: re-test in Roblox after the import, from the approach and
  up close, and check the door still works (keypad, prompt, collision, opening).

- Blender's `BVHTree.FromObject` works in the object's LOCAL space: cast each ray as `matrix_world.inverted() @ origin`
  and the inverted 3x3 times the direction. With world rays the first test said every ray got through (Odyssey 9, 6 Dec).
- Look for hairlines too: a frame's outer edge 0.02 inside the wall's hole, and a sliding leaf's travel slot. Cut the
  wall's hole to the frame's real outline (chamfered corners), or tuck its edges 0.05+ under the frame.
