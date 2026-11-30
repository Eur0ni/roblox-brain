# Seamless tiling textures from Blender procedural noise: a 4D torus

**What happened:** Odyssey 9's Galley needed a shared "shell set" (ivory panel, gunmetal, deck plate, orange band,
rubber) that every room can reuse with box UVs, inside a 25 MB texture budget. Plain 3D noise baked on a plane does
not tile.

**How:** in the material, take the plane's UV (0..1), turn u and v into angles (x 2 pi) and feed Noise Texture in
**4D** with vector = (Ru cos u, Ru sin u, Rv cos v) and W = Rv sin v. Every noise then repeats exactly once per tile.
R = features-per-stud x tile-size / (2 pi) keeps the same frequency as the world-space version (anisotropic: different
Ru/Rv). Bake Color/rough-metal with EMIT and the normal with NORMAL on a 1 x 1 plane at 512; use box UVs of
`studs / tile` on the room meshes. Five 512 sets at 4 studs a tile = 128 px per stud for about 7 MB. Code:
Odyssey9 `art/ship/_lib/pbr.py` (`Graph(mat, "tile")`, `box_uv`).
