# Models from Studio into the repo with `rojo syncback`, not Save to File clicks

**What happened:** Tidewright, 2026-11-28. After Import 3D (desktop clicks), eight models (102 MeshParts with fresh mesh
ids) had to become `.rbxm` files in `assets/` so Git carries them to the other copy of the game. The MCP can't save to
a file, and Save to File by desktop clicks is the riskiest part of `import-3d-by-desktop-clicks` (the menu sits next
to "Save to Roblox" and "Convert to Package", and its height changes).

**How (no clicks):**
1. Put the finished models in an unsynced folder, e.g. `ServerStorage.HarborKitImport/{Islands,Props,Ships}/<Id>`,
   and save the place with the MCP's `save_place`.
2. In a scratch folder (not the repo): copy the place file, copy the game's `rokit.toml` (Rokit refuses to run
   `rojo` outside a project that names it), and write a tiny project that maps only that folder:
   `{"name":"Sync","tree":{"$className":"DataModel","ServerStorage":{"$className":"ServerStorage","HarborKitImport":{"$path":"out"}}}}`
3. `echo Y | rojo syncback --input place.rbxl default.project.json` (it asks before writing).
4. It writes one `.rbxm` per model in a folder per category (plus `init.meta.json` files you don't need). Copy the
   `.rbxm` files into `assets/<Category>/`, one at a time while `rojo serve` runs.

**Checked:** Rojo brought all eight into `ReplicatedStorage.Assets` with their MeshIds, PointLights, Attachments and
even PrimaryPart. A warning about `Terrain.VoxelGridAssetContentMap` is harmless.

**Swapping models inside one big `.rbxm`, with no Studio at all (Snow Day Shovelers, 2026-12-01):** `assets/Props.rbxm`
held 57 models in one Folder; four had to be replaced by new `.rbxm` files. Scratch folder + `rokit.toml`:
1. Project A maps `ReplicatedStorage.Props` → the absolute path of `Props.rbxm`; `rojo build a.project.json -o a.rbxl`.
2. Project B maps the same spot → an empty `PropsDir`; `echo Y | rojo syncback --input a.rbxl b.project.json` writes
   `PropsDir/<Model>.rbxm`, one per model (a file's name becomes the model's name).
3. Copy the new files over the old ones, then `{"name":"Props","tree":{"$path":"PropsDir"}}` → `rojo build -o Props.rbxm`.
Checked by building a place with the old file in `ServerStorage.OldProps` and comparing every descendant's position,
size, colour, material, mesh and collider: the other 53 were the same. The only change: Rojo adds `Rojo_Id` (on the
PrimaryPart) and `Rojo_Target_PrimaryPart` (on the model) attributes to keep that link, harmless unless code walks
`GetAttributes()`.

**Rule:** to save Studio-made models into the repo, use a scratch syncback project on a copy of the saved place;
never point syncback at the game's own project (it would rewrite `src/`). Related: `import-3d-by-desktop-clicks`,
`mcp-cant-save-to-file`, `rojo-rbxm-loses-primarypart`.

**Test the real file, not the staging copy (Snow Day Shovelers, 2026-12-03):** after the swap, `rojo build` the
game's own project to a scratch `.rbxl` and open it with `Start-Process <file>.rbxl` (no clicks; its `studio_id`
shows in `list_roblox_studios` about half a minute later). Its `ReplicatedStorage.Assets` comes from the new
`.rbxm`, meshes included (live sync would leave them empty), so the map build, `runTests` and screenshots check what
the pull request ships, and the person's own test place stays as it was.
