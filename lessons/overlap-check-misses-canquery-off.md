# An overlap check with GetPartBoundsInBox misses decorations

**What happened:** Airplanes, 2026-11-19. Claude placed 16 Blender props round World 4's spawn and checked them with
`workspace:GetPartBoundsInBox`: "no prop within a stud of anything". A Studio picture then showed a water trough hidden
behind a tree and a gear sculpture standing on the spawn's flower boxes. Decorations are walk-through and often have
`CanQuery = false` (the map builder's props, `Shapes4.big`), and spatial queries (`GetPartBoundsInBox`, `Raycast`,
`GetPartsInPart`) skip every part with `CanQuery` off. Server-built stands (eggs, plane stands) only exist in a playtest,
so an Edit-mode check misses them too.

**Fix:** loop over the parts yourself and compare boxes: every visible `BasePart` (`Transparency < 1`) under `Map` near
the spot, plus, in a playtest, everything outside `Map` (the server-built stands), against each new prop's
`GetBoundingBox()` with a margin. A small search on a 1-stud grid then finds the nearest clear spot for any prop that
fails. A spawn's own decorations come from a seeded `Random`, so the clear spots stay clear after a rebuild.

**Rule:** for "does it touch anything", never trust a spatial query alone: walk the parts and compare boxes, in Edit mode
and again in a playtest. Then take one picture: the picture is what caught it.
