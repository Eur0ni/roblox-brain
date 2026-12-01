# A small prop's texture can be drawn straight into its UV layout with numpy: no bake, no seams, tint it in Roblox

**What happened:** Odyssey 9, 2026-12-01. The leaking pipe's repair tape had to stop looking like plain white bands
("overlapping layers with visible edges, a slightly textured industrial surface, roughness and subtle wear"). Three
wrapped bands were built in Blender by script (`art/ship/hero_props/leak_pipe/tape.py`), each with UVs laid out by the
script itself: u = arc length along the tape, v = across it, the same studs per pixel both ways, one strip per band
in a 1024 x 512 picture. Because the script knows exactly which pixel is which spot on the tape (the free end, the
step over its own start, the long edges), the maps were drawn with numpy in UV space instead of baked: a fabric weave
(two sines), creases (a few short ridges, more near the overlaps), hand smudges (value noise), darker worn edges and a
few frayed pixels; the normal map from the height field's gradient (OpenGL, green = +v), the colour with light from
above multiplied in so the creases still read where normal maps don't draw. A 30-line PNG writer (zlib + struct)
saves them. The whole thing runs in under a second inside Blender's Python (numpy comes with Blender).

In Roblox the tape read too white under the corridor's warm light. Instead of redrawing and re-uploading,
`SurfaceAppearance.Color` (a tint over the colour map) went to 0.78 / 0.80 / 0.84: silver-grey in one line, saved with
the model.

**Rule:** for a small prop whose UVs you generate yourself, draw its maps in UV space with numpy: exact, repeatable
(seeded), no bake time, no seams at the UV edges. Keep the studs-per-pixel equal in u and v. Bake only for detail that
needs the real 3D surface (ambient occlusion from neighbours). Tint with `SurfaceAppearance.Color` before re-uploading
a texture that is only too bright or too dark; check it in Studio's own light, not only in Blender.
Related: [glb-import-loses-colours](glb-import-loses-colours.md), [same-depth-faces-inside-a-mesh](same-depth-faces-inside-a-mesh.md).
