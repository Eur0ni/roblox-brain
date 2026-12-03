# Putting existing models under the team's group: cut, import by hand, check in a local copy

**What happened:** Snow Day Shovelers, 2026-12-01. The four house models were uploaded on an artist's own account
and had to belong to the ZAZR group, unchanged. Several traps on the way:
- **The Studio MCP's Open Cloud permissions exist only for a published game** ("Permissions are saved per game, so
  unpublished local places can't use them"). In a local test place the person found no MCP Permissions to switch on.
- **In the group's game the asset scopes were already on, but the upload still failed**: "not inside a directory
  approved for uploads". That Studio version had no Upload folders setting anywhere (also after updating), so the
  approval couldn't be given. Nothing was sent; no asset was created.
- **Import 3D by hand worked** (Upload to Roblox on, Creator = the group, Scale Unit Stud): 65 meshes owned by the
  group. But the person ran it in the group game's own window, a **Team Create** place, so the loose model sat in the
  shared place until removed. Ask for the import in a local test place, or remove the model right after reading it.

**How:**
1. Cut only the wanted models out of a pack `.glb` (Node: keep the nodes named `<Id>__...`, their meshes, accessors and
   buffer bytes, repack; 488 KB for 4 houses). Count triangles from the file before uploading.
2. Read each MeshPart's `MeshId`, size and offset from the import, and check the owner with
   `GetProductInfo(meshId).Creator` (Group, its name and id).
3. In a local test place, rebuild the pieces with `AssetService:CreateMeshPartAsync(Content.fromUri(id))` and run the
   repo's own import script unchanged: add it to a scratch Rojo project (absolute `$path`s copied from
   `default.project.json`, plus `ServerStorage.ImportPack` → the script), `rojo build`, open, `require(...:Clone())`.
4. Compare with the models in use: piece names, colours, materials, colliders, offsets (0.03 studs here), then build
   the map with them and look once.
5. Save them as `.rbxm` without clicks (`rojo-syncback-saves-models`) outside the repo when the models file is another
   person's; they swap it in.

**Rule:** for group ownership, the person's Import 3D with Creator = the group is the reliable route today; do it in a
local place, verify by rebuilding from the new mesh ids, and never leave an import in a Team Create place.
Related: `mcp-upload-approved-folders`, `sounds-belong-to-the-uploader`, `rojo-syncback-saves-models`.

**Again on 2026-12-03 (the house kit):** the person said the upload folder was approved, but `open_cloud_invoke` still
answered "not inside a directory approved for uploads" in every Studio window. Import 3D with Creator = ZAZR worked,
and it landed in the group game's Team Create window again (three Studios were open). Nothing lost: the pieces' mesh
ids and offsets were read there, the import removed, and the pieces rebuilt in the test copy with
`CreateMeshPartAsync`. Name the window by its title bar when asking for the import ("the window called
GraphicsPass.rbxl"), and check `GetProductInfo(meshId).Creator` before using the ids.

**Import 3D in a local place file defaults to "Me" (Snow Day Shovelers, 2026-12-04, the Snow Truck):** the person
imported in the test copy (a local `.rbxl`) and the meshes came out owned by their own account. Always check
`MarketplaceService:GetProductInfo(meshId).Creator` on one piece before using an import; if it is a User, remove the
import and ask again, naming the box: "in the Import 3D window open the **Creator** box and choose the group". The
second import in the same local file was owned by the group, so the Team Create window is not needed.
