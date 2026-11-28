# A sign that stacks by index breaks when the content grows

**What happened:** Snow Day Shovelers, 2026-11-28. The Town Square signpost put board `i` at `12.2 - i * 2.4` studs.
That was fine for 4 streets, but with 12 streets boards 5-12 sat underground (down to -16.6). Nobody saw it because the
map looked fine from above, and the code didn't error. The polish scan found it as one "floating" model whose bottom was
17 studs underground.

**Fix:** stack by group, not by index: boards pointing the same way (a street and the ones that continue it) stack
under each other, boards pointing other ways share the heights. 12 boards in 4 directions = 3 heights.

**Rule:** anything laid out by `i * step` (signs, shelves, list rows built in 3D) needs a check when the list grows:
the last item must still fit. In a polish scan, treat a model's bounding box going far below the ground as a bug to
look at, not a false "floating" alarm. (Props sunk a little into the floor are the usual false alarm: a ray that
starts inside the floor part doesn't hit it.)
