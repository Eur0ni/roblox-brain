# A brick floor cut cleanly along a diagonal

**What happened:** Airplanes, 2026-11-18, the Chrono Rex's arena: its floor is four era quarters (sand, ice, jungle,
neon), and the quarters' edges had to run along the diagonals (they are also where its Frost Breath freezes, so the
floor must show exactly where the line is). Square tiles coloured by their middle make a staircase along a diagonal,
and a thin gold line on top doesn't hide 10-stud steps.

**Fix:** put the tiles' middles on the diagonal (an odd number of tiles across, middles on every 10 studs from -100 to
100). Then a diagonal runs exactly corner to corner through its tiles, so each of those tiles is two right triangles:
two `Wedge` bricks laid on their side, each coloured by its own quarter (test the triangle's middle, a third of the way
from the tile's middle to its right-angle corner).
```lua
local flatWedge = CFrame.Angles(0, 0, math.pi / 2) -- on its side: the right angle at +X, +Z
local turnFor = { ["1,1"] = 0, ["1,-1"] = math.pi / 2, ["-1,-1"] = math.pi, ["-1,1"] = -math.pi / 2 }
-- a tile on the x = z diagonal has its corners at (1,-1) and (-1,1); on x = -z at (1,1) and (-1,-1)
Brick.new(Vector3.new(1.2, tile, tile), CFrame.new(at) * CFrame.Angles(0, turnFor[key], 0) * flatWedge, color, { shape = "Wedge", snap = false })
```
Checked in Studio with rays: each wedge covers its own corner and never the opposite one.

**And one rule for "which quarter":** the server (who gets frozen), the client (where the ice is drawn) and the map
builder (the floor's colours) all call one shared function (`Bosses.quarterOf`). Three copies of the same maths drift.

**Rule:** to split a brick floor along a line, line the tile grid up with it and cut the tiles it crosses into wedges;
keep the rule that decides the sides in one shared module.
