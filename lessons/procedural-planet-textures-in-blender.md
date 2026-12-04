# Preliminary planet textures in Blender: numpy equirectangular maps on spheres whose UVs you set yourself

**What happened:** Odyssey 9, 2026-12-02. The first preliminary planets were faces cut out of a UV sphere (land where a
noise was high). The coasts came out as stair-steps, the size of one face (16 studs on a 250-radius Earth), and it
looked like Minecraft. The Earth shot also saw only ice cap and ocean, because a sphere's pole points straight up, and
that is exactly where a camera above the set looks. Then a continent added as "+1.6 near the shot's centre" landed
in a deep basin of the noise (about −1.6) and disappeared.

**Fix (`Odyssey9 art/earth/cinematic/build_cinematic.py`):**
- Make one equirectangular map per planet (1024 × 512) with numpy inside Blender:
  - a direction per texel;
  - noise = a sum of about 50 plane waves `sin(D·k·f + φ)/f^fall` in random directions (no seam, no pinch at the poles);
  - colour by thresholds and `np.interp` over colour stops.
  - Jupiter reused the approved Galley belt and zone stops, plus a Great Red Spot ellipse in (longitude × cos latitude, latitude), and bands that bend round it.
- Set the UVs yourself from each vertex's direction: u = atan2(y, x)/2π + 0.5, v = asin(z)/π + 0.5. Fix the faces that cross the seam (add 1 to small u), and give pole vertices their face's mean u. Then the texture and the 3D directions agree exactly, so you can place a feature where a camera looks.
- Workbench shows image textures with `shading.color_type = "TEXTURE"`: the image node must be the material's active node.
- To art-direct a feature into a shot, blend instead of adding: `cont = cont·(1 − 0.85w) + 1.3w` with a Gaussian w around the shot's centre (in the planet's own, rotated frame). Tilt the pole away from the camera.
- Save the maps as PNG next to the builder. They are the preliminary textures for a textured sphere MeshPart (a Ball part can't take a map).

- A feature placed at the shot's middle can still be out of its first frame (the camera turns and pulls back during the
  shot). Centre it between where the first frame looks and the mid-shot view, and check both frames.

**Rule:** a planet from a script gets a texture map, not face patches. Place what the shot must show in the planet's own frame, after the rotation, and blend it in, because adding to noise can lose. Look at the actual frame each time: in two passes I believed the land was in view, and it wasn't.
Related: `blender-hex-colours-linear`, `texture-alpha-shows-pale-not-color`, `vfx-from-blender-shapes`.
