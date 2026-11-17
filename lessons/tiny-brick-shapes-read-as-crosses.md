# Small brick diamonds and thin poles read as crosses

**What happened:** background models drawn in big bricks had "floating gems" (a diamond 1 to 2
bricks in radius) and crystal tips (an octagon narrowing to a pole of single bricks). At that size
a diamond is a plus sign from every side, an octagon of radius 1 is a plus sign from above, and a
one-brick pole on a three-brick layer is a cross. The game's rule is no crosses and no religious
symbols, and nobody meant to draw one.

**Fix:** floating debris is a block with one corner brick knocked off and one stuck on; a spike
ends in a single brick (no pole) and switches to a square cross-section when it gets thin.

**Rule:** look at every small shape from the front after it is drawn in bricks. Under about 3
bricks across, use blocks and chips, never diamonds, octagons or a pole on a wider layer. The same
goes for a thin chimney on a pitched roof (it reads as a spire): make it stubby and thick.

**Again with balls (Airplanes, 2026-11-17):** a brick ball of radius about 1.3 (a glowing orb, chimney
smoke, a cactus flower) is a plus sign too: the usual "inside the ellipsoid" test keeps only the middle
and its six neighbours. Fix in the drawing helper, once for every model: let small balls keep more of
their edges, `inside if (dx/rx)^2 + (dy/ry)^2 + (dz/rz)^2 <= 1 + 0.6 / max(1, min(rx, ry, rz))`, so a
small ball becomes a rounded block and a big one barely changes. And check old code props as well: a
"star" made of two crossed bricks (a wide bar and a tall bar) is a cross; make it one part turned 45°
(a diamond).
