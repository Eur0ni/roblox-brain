# Exporting several modules in one .glb: update before parenting, name the mesh data

**What happened:** Odyssey 9, 2026-11-29: seven corridor modules in one `.glb`, each an Empty with its MeshParts and a
small `Root` cube at the module's origin. After Import 3D every Root sat one module-origin away from its meshes
(200 to 254 studs off), and the parts were called `A0_Structure`, `Root_A0` instead of `Structure`, `Root`.

**Why:**
- The script set the Empty's location, then parented the meshes with `ob.parent = empty; ob.matrix_world = mw`. The
  Empty's `matrix_world` was still the identity (no depsgraph update yet), so every mesh got its world position as
  its local offset, and was moved by the Empty's location a second time once Blender updated.
- Import 3D names each MeshPart after the **mesh data**, not the object. Renaming the object did nothing.
- Each glTF node becomes a wrapper Model with a MeshPart of the same name inside it
  (`A1 > Floor (Model) > Floor (MeshPart)`), so `FindFirstChild("Floor", true)` can return the wrapper.

**Fix:** `bpy.context.view_layer.update()` right after placing the Empty and before parenting; set `ob.data.name` as
well as `ob.name`; after the import, lift each MeshPart out of its wrapper (`part.Parent = model`) and delete the empty
wrappers. To repair an import without a re-export: move each Root by the missing offset (the meshes are right
relative to each other).

**Rule:** check one module straight after the import: the floor's edge should meet the Root, and the names should be
the group names. See `import-3d-scene-wrapper` for the `Scene` model around it all.

**And .001 suffixes:** naming every module's mesh data "Floor", "Structure"... makes Blender rename the duplicates
("Floor.005"), and Import 3D keeps the suffix. Strip it after the import: `part.Name = part.Name:gsub("%.%d+$", "")`.
