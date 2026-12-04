# A copy of a hidden Blender object is hidden too: unhide the render copies

**What happened:** Odyssey 9 weapons (2026-12-04). The exported GLB-frame originals stood at the world origin and
cluttered the studio shots, so the script set `hide_render = True` on them. The studio set placed **copies** of those
objects, and the copies came out invisible too: a whole round of empty product shots.

**Fix:** `obj.copy()` copies the visibility flags. Set `c.hide_render = False` (and `hide_viewport`) on every copy you
place, right where it is made.

**Rule:** after hiding anything in a render script, check that the shots still contain what they should (one quick
look at a small render) before a long batch.
