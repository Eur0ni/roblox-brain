# Blender models into Studio without Import 3D: one .glb pack per category, uploaded through Open Cloud

**What happened:** Snow Day Shovelers, 2026-11-25. 28 models made from Blender scripts had to reach the game while
Jakub was away. Per-model uploads would mean 28 assets and 28 Save to Files.

**How:**
- Each model is a Python script using a shared kit (`SnowDayShovelers/art/models/kit.py`): bevelled shapes, pieces
  joined by colour and named `C_<hex>` / `N_<hex>` (Studio drops material colours). `pack.py` rebuilds all of them
  and exports one `.glb` per category; pieces are named `<Id>__C_<hex>`, plus a tiny `<Id>__Point_Origin` marker at
  each model's origin. All models sit at the same origin; the names keep them apart.
- Upload each pack with the Studio connection's `open_cloud_invoke` (`POST /assets/v1/assets`, assetType Model,
  scopes `asset:read`/`asset:write`; the export folder must be approved in Assistant Settings -> MCP Permissions),
  poll the operation, then `insert_asset`. Approved within seconds.
- `import_pack.luau` splits the pack: one Model per id with an invisible `Root` part (pivot at the marker, a
  non-identity PivotOffset so loaders can find it), colours painted from the names, invisible collider boxes for
  solid things (no mesh collisions), SurfaceGui sign text, `Grip`/`Back` attachments.
- Save to File once per category (`assets/Props.rbxm`...): 4 saves instead of 28.
- Orientation: build in Blender with the front at -Y; it arrives facing -Z, 1 Blender unit = 1 stud.
  Roblox (x, y, z) = Blender (-x, z, y).

**Biggest trap: insert_asset turns the pack.** Roblox inserted the two packs turned by 3 and -28 degrees round the
vertical. The split used only the marker positions, so every model sat turned against its Root: colliders and sign text
(placed straight from the Root) missed the geometry ("HOT COCOA" hung half off its board). Fix in `import_pack.luau`:
measure the turn as the most common yaw of the pieces (folded into -45..45, our pieces are mostly boxes) and turn them
back round the origin. Check: a board at its designed spot, a tool's blade at -Z.

**Traps:** the inserted pack is a package, and moving its parts out pops a "modifying packages" dialog (press OK,
never Revert). Removing the last folder under a Rojo `$path` (here `assets/`) crashed `rojo serve`: keep a `.gitkeep`.

**Adding models to a category that already has some (2026-11-26, third batch):** clone
`ReplicatedStorage.Assets.<Category>` into the staging folder first, import only the new packs into it, then Save to
File the whole folder. A Blender object left in another scene (the badge renderer's stage) was exported into every
pack and doubled a tool's pieces; the import step stopped half way on "no Point_Origin marker". Now it skips an id
without a marker, and the stray pieces (their model names end in `.001`) were deleted from the inserted packs.

**Rule:** for many own models, pack by category, upload through Open Cloud and split in Studio by name; keep the
model scripts in the repo so any model can be rebuilt. Related: `glb-import-loses-colours`,
`glb-import-faces-backwards`, `rojo-rbxm-loses-primarypart`, `explorer-search-stale-after-rename`.
