# Brick models: symmetric grids for turned copies, and no two meshes in one spot

**What happened:** the Airplanes gate kit (2026-11-17/18, `art/gates/gatekit.py`) turns boxes into Brick Toon bricks
and exports ONE pillar; the import copies it turned half round for the other side. Three faults, found one by one:
1. Cells were picked with `y0 <= centre < y1`. A box with edges on cell centres (-5..5) then got a brick more at the
   back than at the front, so the turned copy's glowing strip ended up flush with the bricks and flickered.
2. The small decoration bricks (0.5 studs) were centred like the big ones (1 stud), so their edges fell a quarter stud
   off the big bricks' faces: decorations floated off the pillars.
3. Each mesh family (glow, frame, decorations; big or small bricks) is built separately, so where two boxes overlap
   both meshes draw a face in the same place. Ropes crossing a glowing strip and plants sunk into a base step flickered.

**Fix:** pick edge cells by the side facing away from the middle (`y0 < c <= y1` for c > 0, `y0 <= c < y1` below), so
every piece is as deep in front as behind. Shift the small grid half a brick so its edges land on the big grid's faces.
Settle overlaps in the builder: families in a priority order (glow, sign, beam, pillars, decorations; big before
small) and a later brick that hits a taken half-stud cube is left out; then a check cuts every brick into half-stud
cubes (the pillar side also turned round) and stops the build if two families share one.

**Rule:** a kit that mirrors or turns half a model needs a grid that is symmetric about the turning axis, and a check
that compares the copy with the original. Never trust separately built meshes not to overlap: let the builder decide
who keeps each spot, and test it by counting cubes, not by looking at renders.
