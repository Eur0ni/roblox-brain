# "The spot is free" was wrong: overlap checks don't see decorations

**What happened:** Airplanes, 2026-11-22. A new board had to stand left of the World Portal. To check the spot was
free, the Studio connection ran `workspace:GetPartBoundsInBox(...)` over it in all three worlds: only the far cliff
came back, so the board went there. In the playtest its leg stood in a flower patch (Jakub: "its right leg in some
flowers and its buggy").

**Why:** the map's decorations are made with `Brick`'s `decor = true`: no collision, no touch and **`CanQuery =
false`**. Spatial queries (`GetPartBoundsInBox`, `GetPartsInPart`, `Raycast`) skip every part with `CanQuery` off,
so flowers, bushes, lamps and other walk-through props are invisible to them.

**Fix:** walk the map instead: `for _, part in workspace.Map:GetDescendants()` and compare each part's `Position`
(and half its size) with the box. 30,000 parts take a moment; `task.wait()` every 20,000. That found the patch at
once: 9 bricks, built by one `Props.flowers` line in the map builder, the same in every world.

**Rule:** before putting anything new in the map, check the spot by walking the parts, never with an overlap query.
Look in the builder for what puts props there too (`grep` the coordinates), and write a "keep props out of X..Z"
note beside the new thing's spot.

**Also from this fix:** when a server-built thing needs map props gone, let it clear its own small box when the
server starts (walk-through bricks of that prop's size only, checked read-only first against the real place for
what it would remove) and take the prop out of the builder. Then nothing has to be rebuilt or saved, and every copy
of the place gets it.
