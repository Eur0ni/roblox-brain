# Where Import 3D puts a MeshPart: the centre of its world-space vertex box

**What happened:** Tidewright, 6 Dec 2026. New texture-atlas islands had to replace the meshes inside 21 packed island
models, exactly where the old meshes sat. The first guess, the glTF node's translation plus the accessor's min/max,
was off by up to 2 studs, and the size by 6: every island node in the export carries a rotation (130 degrees here).

**What the importer does (checked on 4 islands, to 0.001 stud):** it bakes the node's rotation into the mesh, then
- `MeshPart.Size` = the extent of the **actual vertices** in world axes,
- `MeshPart.Position` = the centre of that box (glTF Y-up axes = Roblox axes: x = x, y = up, z = glTF z),
- `Orientation` = (0, 180, 0) on every part (the importer's turn; positions stay in world coordinates).
So a corner-of-the-accessor-box calculation is wrong for any rotated node.

**Fix:** `tools/glb-box/glbbox.js <file.glb> [out.json]` reads every vertex, applies the node transforms and prints each
mesh's world box (centre and size). For a replacement: put the new MeshPart at its `centre`, keep the imported
orientation, and check the old part's numbers against the same tool on the old file first (they must match).
Node names may come back with a Blender suffix (`C1_LOD1.001`): strip `%.%d+$`.

Related: [[import-3d-scene-wrapper]], [[imported-model-pivot-not-body-frame]], [[import-turn-hits-world-placed-packs]].
