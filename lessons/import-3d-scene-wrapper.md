# Import 3D wraps models in a "Scene"; one .glb can carry a whole batch

**What happened:** after Import 3D, the Airplanes plane wasn't in the Workspace under its own
name: the importer put it inside a model called `Scene` (Workspace.Scene.galaxy). Scripts that
looked for `workspace.galaxy` found nothing.

**Fix:** look inside `Scene` and move the models out (then delete the empty `Scene`). This also
means a `.glb` with several root objects imports as `Scene` with one model per root, named after
the Blender objects. Airplanes uses that for batches: 5 planes in one `.glb`, one Import 3D,
prepare them through the MCP, put them in a Folder, and one Save to File for the whole Folder
(`assets/Planes/pack-folds-1.rbxm`). The loader looks one level into such Folders.

three.js exports land in `Workspace.AuxScene` instead (`threejs-glb-quirks`). Not every import gets
a `Scene`: Airplanes' Target 1 `.obj` (from `tools/voxels-to-obj`) had none (2026-11-03), and the
user had to look for the model by the file's name instead.

The imported copy stays in the Workspace after Save to File. In Airplanes (2026-11-11) old and new
target packs and egg packs piled up there and floated over World 1 ("the new models are in the first
world, floating"). Once the `.rbxm` is copied into `assets/` and Studio shows it in
`ReplicatedStorage.Assets`, delete the Workspace copies (in one ChangeHistory recording, so Ctrl+Z works).

**Rule:** after an import, search `Workspace.Scene` (or `AuxScene`) first, then the Workspace for
the file's name (in the Explorer: imports can sit under the ground). Batch own models into one `.glb` and
one pack `.rbxm` so the user clicks Import and Save once per batch, not once per model. When the pack
is saved and synced, remove the import copies from the Workspace.
