# Blender: a new object's matrix_world is the identity until the view layer updates

**What happened:** Airplanes (2026-11-17), the World Portal v3 export. The script turned its `Point_` marker empties
into tiny cubes for the `.glb`, reading each marker's `matrix_world.translation`. They were all created a moment
before, so Blender hadn't computed their matrices yet: every marker came out at the origin. In Studio the portal's
`Center` sat on the ground, so the swirl would have spun round the floor and the walk-in zone was too low. It cost
the person a second Save to File (fixed in Studio from the geometry: the middle of the swirl pieces' box).

**Fix:** `bpy.context.view_layer.update()` before reading `matrix_world` of anything made in the same run (or read
`location` when the parent sits at the origin unturned).

**Rule:** after an import, check every marker point in Studio (its offset from the pivot) before asking for Save to
File: a marker at exactly (0, 0, 0) is this bug.
