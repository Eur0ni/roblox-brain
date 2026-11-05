# Imported models face backwards (.glb and .obj)

**What happened:** Studio's 3D importer turns models 180° around the up axis, whatever the file
type.
- Airplanes, .glb: a paper plane made in Blender with its nose at +Y (glTF -Z, which should be
  Roblox's front) flew tail first, and its trail came off the nose.
- Airplanes, .obj (2026-11-03): Target 1 from `tools/voxels-to-obj`, with its front at -Z in the
  file, came in facing +Z, away from its pad. The clue was in the saved file: the `HitPoint`
  attachment (in front of the bullseye in the layout) sat 0.7 studs *behind* the board's middle.

**Fix, before importing:** store the model turned 180° so the importer turns it back.
- Blender: `tools/blender-brickkit`, `stage.face_roblox_front` (front at -Y before export).
- Voxels: `tools/voxels-to-obj` does it by itself now (`-NoImporterTurn` skips it).

**Fix, for a model already saved as .rbxm** (no new import needed):
1. Put the `.rbxm` in a scratch folder with the game's `rokit.toml` and a project file
   `{"name":"<id>","tree":{"$path":"<id>.rbxm"}}`, then `rojo build -o <id>.rbxmx`.
2. In the `.rbxmx`, on the part (the MeshPart): set `R00` and `R22` to `-1` in both its `CFrame`
   and its `PivotOffset`. Its attachments turn with it. The `PivotOffset` turn is what matters in
   the game: `model:PivotTo(...)` keeps the pivot straight, so only the offset turns the part.
3. Point the project at the `.rbxmx`, `rojo build -o <id>.rbxm`, and diff a `.rbxmx` build of the
   result against the first one: only those four numbers may change.

**Rule:** for anything with a front (planes, targets, creatures, machines), turn it 180° before
Import 3D, and check the facing in one playtest (or in the saved file's attachments) before making
more models the same way.
