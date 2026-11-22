# The brick Grid's fill hands your shape a bigger box: bound every axis yourself

**What happened:** Airplanes, 2026-11-22, a new plane and stand in Blender (`w4kit.Grid`). A record meant to be one brick
thin came out four bricks thick, and the little records on the wings the same: their colour functions only checked the
distance from the middle (x and y), never the height.

**Why:** `Grid.fill(lo, hi, colour_of)` walks `keys_in(lo, hi)`, which adds a cell of margin on every side (and z of a
cell's middle is `(key + 0.5) * unit`). Anything `colour_of` doesn't reject is drawn, margin included. `box`, `cylinder`,
`ellipsoid` and `tube` check their own bounds; a hand-written `fill` function must too.

**Rule:** in every `fill` colour function, return None outside the wanted range on all three axes. When a part looks too
thick, print the cells of one column (`sorted(k for k in cells if k[0] == x and k[1] == y)`) before guessing.
Also: `Grid.put` drops cells below z = 0, so a preview's ground under the model goes straight into the cells dict.
