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

**Rule:** inside a model, no two visible faces in the same plane: dials, labels, screens and stickers sit at least
0.01 studs in front of what they lie on. Before calling a hero prop done, look at it in Roblox from the side and from
the distance the player will have, not only from the front. When a picture looks wrong, measure before guessing: the
mesh can be read in Studio.
Related: [flicker-coplanar-tops](flicker-coplanar-tops.md) (the same fault between parts in the map).
