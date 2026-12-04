# Imports and animation uploads with no clicks from the person

**What happened:** Odyssey 9, 4 Dec 2026. Phase 3 needed 15 models imported (45.8 MB, one .glb) and five ANVIL
animations uploaded. A whole "owner session" checklist had been written for Jakub. He said he doesn't want routine
imports, uploads or exports, and authorized free development uploads. Agent 2 did all of it in about 8 minutes
(20:07-20:15): no sign-in, no security prompt, no price. Then the builders, a first-person playtest and the tests ran
on the real models.

## What the MCP could and couldn't do (checked 4 Dec 2026; check again, it changes)
- `open_cloud_invoke` for assets: "Scope 'asset:read' / 'asset:write' / 'universe:read' has not been granted". It also
  only works with a **published** place open, never a local .rbxl. This is a permission: don't work round it.
  - The one-time setting that would allow it: open the published game in Studio, then **Assistant > Settings > MCP
    Permissions > Publish & manage assets** (asset:read and asset:write), plus the exact upload folder. Optional:
    the route below doesn't need it.
  - Limits even with it: 20 MB per file. Models upload as packages (strip `PackageLink` before use). Animations as
    .rbxm/.rbxmx.
- `AssetImportService` is nil from the MCP. `insert_asset` only inserts assets that already exist.
- `upload_image` works without the scopes (an image served from localhost: `mcp-upload-image-localhost`).
- **`SerializationService:SerializeInstancesAsync` + `HttpService:PostAsync` to 127.0.0.1 now works** in MCP Edit.
  In Nov 2026 the POST was refused (`mcp-cant-save-to-file`). So a model file needs no Save to File any more.
- `loadstring(HttpService:GetAsync("http://127.0.0.1:<port>/<File>.luau"))()` runs a long script file in Edit
  (never in a playtest).

## The route (tools in `tools/studio-desk/`)
1. **Crash copy first.** The pack and its sources stay on disk; after every pack step, serialize the result to a
   `backup/` folder (not committed). A Studio crash then costs a re-run, not a re-import.
2. **Open the importer from the MCP:** `open_plugin` with plugin_id `MeshImporter`, item_id `Toggle`, data_model
   `Standalone`, plugin_type `Feature`. The window "Open 3D File (FBX, OBJ, GLB, GLTF)" opens as a child of Studio.
3. **Fill the file box with UI Automation** (`desk.ps1`): the Edit with AutomationId `1148`, `ValuePattern.SetValue`
   with the full path, then `SetFocus` and Enter. The Open button has no InvokePattern; Enter works.
4. **Import Preview:** check by picture that Creator is **Me** (the game's owner) and Scale Unit is **Stud** (both are
   remembered). Click Import (read its place from the picture; the window moves when Studio is maximized or not).
   Wait for `Workspace.Scene` through the MCP, not with pictures.
5. **Pack through the MCP.** The importer (Dec 2026) wraps an empty-named root as Model `<Asset>_Root` > MeshPart
   `Root`: map a part named `Root` to its parent Model's name. A second run of the pack script first gives the parts
   of the last run back to the scene.
6. **Write the model files:** serialize each model, hex the buffer (`buffer.tostring` > hex), POST it to
   `receive_rbxm.js <outDir> <port>`, one port per destination folder (`assets/Props`, `backup`, the prototype). Rojo
   builds them like any `.rbxm`.
7. **Animations:** put the KeyframeSequences in the place, `Selection:Set({ks})` (the Explorer scrolls to it), find
   the blue row with `explorer_row.ps1`, right-click it > **Save / Export** (click it, hover doesn't open it) > **Save
   to Roblox...**. The Asset Configuration window: Title = the name, Creator = **Me**, Off Sale. Save. Read the "ID:"
   line from a cropped picture, then Close.
8. **Check every id** with `MarketplaceService:GetProductInfo(id)`: AssetTypeId 24 (Animation) and the Creator =
   the game's owner (`game.CreatorId`). An animation only plays in games of the account that owns it.
9. Builders, first-person playtest, tests twice, register.

## Stop rules (any one: stop and tell the person)
- A sign-in window, a security or consent prompt, a 2-step check, the lock screen (never type a PIN).
- Any price, Robux, checkout, "advertise", "sell" or "on sale" setting.
- A creator other than **Me** / the game's owner in the import or upload window (a group needs the person).
- "Publish" or "Save to Roblox" on a **place**, or any save of a cloud place: test in a local .rbxl only.
- **One upload per file.** A pending or slow state is not a failure: wait and read the id; never click Save twice.

## A real bug only first person found
The new exit grille stood 0.47 studs behind the old dark placeholder plate (the prompt holder), so the player saw a
black wall. Every Studio overview looked fine. When a model replaces a placeholder that must stay (prompt, collision),
make the placeholder invisible in the builder, and walk the route in first person before calling it done.

## A check that could never fail
The weapon pack built its pivot and attachments from the imported Root's frame, which the importer had turned 180
degrees. Its "muzzle ahead" check compared the Muzzle attachment with that same frame, so it passed while the guns were
backwards: the coil in front of the player's eye, ANVIL holding the stock forward (found by Agent 1 in play). Fix:
turn the Root's frame by `CFrame.Angles(0, math.pi, 0)` before deriving anything, and **check against the mesh**: the
Body's centre and a side detail (the charge lamps) must sit where the attachments say. A model already packed can be
fixed in its `.rbxmx` without a new import (turn the PivotOffsets, attachments and WorldPivot about the pivot's Y).
Pack welds into the file as `Weld` with an exact C0: a WeldConstraint written outside Studio stores no offset.

**Rule:** with the person's go for free development uploads, do imports and animation uploads yourself this way; the
person is needed only for a stop rule above. Related: `import-3d-by-desktop-clicks` (the older click route),
`import-3d-scene-wrapper`, `mcp-upload-approved-folders`, `glb-import-faces-backwards`. Works the same in every game
(Tidewright included): copy `tools/studio-desk/`.
