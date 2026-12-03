# Two faces at the same depth inside one mesh: fine in Blender, black from an angle in Roblox

**What happened:** Odyssey 9, 2026-12-01. A pressure gauge on a hero pipe looked right in every Blender render and
from straight in front in Roblox. From the repair's close-up (about 3 studs away, 25 degrees to the side) most of the
dial was black with a jagged edge, and the pattern changed with the angle. First guess: Roblox was swapping in a
simpler mesh at graphics level 1. Setting `RenderFidelity = Precise` on all 18 meshes changed nothing. Reading the
mesh did: the white dial (radius 0.19) and the dark housing plate behind it (radius 0.24) both sat at exactly
z = -0.735. Two faces in one plane flip between each other (z-fighting); Blender's renderers hide it, a game doesn't.

**How to find it without Blender open:** in Studio, read the mesh itself:

```lua
local em = game:GetService("AssetService"):CreateEditableMeshAsync(Content.fromUri(meshPart.MeshId))
for _, face in em:GetFaces() do
	local v = em:GetFaceVertices(face) -- em:GetPosition(v[1]) ... in mesh space; scale by Size / MeshSize
	local uv = em:GetFaceUVs(face) -- em:GetUV(uv[1])
end
```

Sort the faces near the fault by which way they point and by depth (rounded to 0.005). Two groups pointing the same
way at the same depth, overlapping, is the answer. It took one call.

**Fix:** at the source: move one face clearly in front (0.01 studs was enough for a needle 3 studs away) and
re-export. When a re-import has to wait: lay the same picture just in front from code. A thin transparent part with a
SurfaceGui and an ImageLabel that shows the mesh's own texture, cut to the dial (`ImageRectOffset` and
`ImageRectSize` from the faces' UVs times the picture's size, `Rotation` from how the UVs run against the positions,
a UICorner for the round edge, `LightInfluence = 1`). Anything that must stay in front of it (the needle) moves
forward too. Write the texture's id into a config: a game script may not read `SurfaceAppearance.ColorMap`
("lacking capability Plugin"), only Studio's own tools may.

**The same fault, seen in Blender first (Tidewright, 2026-12-03):** a path tracer shows it too, as BLACK squares, not
flicker. Every window of the harbor houses had black squares where the glazing bars crossed and met the frame: the
frame, the upright bars and the cross bars were separate boxes whose outer faces lay in one plane where they overlap.
A Cycles ray leaving one face hits the coincident face of the other box at once, so shadow, AO and bounce rays are all
blocked: pure black, in renders and in texture bakes. Fix in the builder: the stiles run between the rails, the bars
stop at the frame and sit 4 and 7 mm back (real joinery does that anyway).
Then a checker found three more, all **hidden construction tails**: pieces sunk into the wall "to be safe" whose sunk
part lies in the plane of an opening. Window sills started 5 cm inside the wall, so their top was the reveal floor's
plane; door jamb stones started 2 cm inside, so their side was the reveal's side plane; and roof slabs cut square at the
ridge put their end face exactly in the other slab's top plane, but only at 45 degrees. Fixes: sills and jambs start at
the wall face, the slabs meet in a vertical mitre. **Nothing visible moved**, and a per-material fingerprint of every
triangle (Tidewright `art/production/tools/geomprint.py`) before and after proved that only the fixed material changed,
with the same counts and bounding box. That matters on approved models.
**Check it before export:** Tidewright's `art/production/tools/export_glb.py` lists visible same-plane overlaps per
pair of materials, with the position in studs (`debug=1` prints every face pair). What made it trustworthy instead of
noisy: group faces by plane with the normal direction (back-to-back faces are not a fault); flatten every face of one
plane with the same projection (choosing it per face made faces on opposite sides of a tower "overlap"); judge the
overlap at points inside both triangles, and skip it when the space in front is inside another closed piece (test each
loose piece on its own: ray parity over the whole asset fails where solids overlap) or when it faces down on the base
plane. That took the harbor house from about 340 flagged pairs to the 46 real ones, and to 0 after the fixes.

**Rule:** inside a model, no two visible faces in the same plane: dials, labels, screens and stickers sit at least
0.01 studs in front of what they lie on. Before calling a hero prop done, look at it in Roblox from the side and from
the distance the player will have, not only from the front. When a picture looks wrong, measure before guessing: the
mesh can be read in Studio.
Related: [flicker-coplanar-tops](flicker-coplanar-tops.md) (the same fault between parts in the map).
