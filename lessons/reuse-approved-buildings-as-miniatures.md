# Close zoom shows blocks? Reuse the approved detailed buildings as miniatures

**What happened (Tidewright Q26, 6 Dec 2026):** the owner zoomed the strategy camera to 30 studs and saw box houses
with black windows. The board islands had only ever had generated boxes (~145 triangles a house). The detailed
Blender architecture (nine approved harbor buildings, baked and textured) existed only at the spawn harbor. A
"LOD0" made earlier was the same boxes on denser terrain, so it would not have helped.

**Fix:** rebuild the close-up island from its own seed (same plots, paths and trees as the board), and put the
approved buildings' LOD1 on the plots at miniature scale (Tidewright: 0.075-0.115 of true size, fitted to each plot).
New Blender geometry only for the things the kit never had (quay wall, pier, lanes, garden walls, rocks). In Roblox
the buildings are clones of the already-uploaded harbor MeshParts, scaled in code:
`c.Size = p.Size * k; c.CFrame = target * CFrame.new(rel.Position * k) * rel.Rotation` (rel = the part in the source
building's frame). No new building upload, no new texture memory. Show it only near the camera (an LOD0 switch).

Result: ~110k triangles for one home island, +0.6 ms render CPU and +0.8 ms GPU at 30 studs on an Intel HD 520.

**Traps on the way:**
- Appended baked materials can multiply their image by an object attribute (Tidewright: `tw_tint_<SET>`). Append
  the object without its custom properties and the building renders black. Copy the `tw_*` properties too.
- Image paths in an appended material are relative to the source .blend (`//..\bake\...`): fix them to absolute.
- A miniature building is placed by its lowest vertex; check it against the terrain mesh in the same coordinates as
  the plan (island-local), or every ray misses and the check says nothing.

**Rule:** before modelling "more detail" for a zoom level, list what detailed models the game already has uploaded
and try them at the new scale first. Check the camera distance where the switch happens (the strategy view must keep
its own LOD).

Related: `import-turn-hits-world-placed-packs`, `glb-import-loses-colours`, `raycasts-hit-the-collision-shape`.
