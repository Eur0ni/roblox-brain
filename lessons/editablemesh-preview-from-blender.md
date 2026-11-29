# Blender models in Studio with no upload: data through Rojo, meshes in code (and centre the points yourself)

**What happened:** Tidewright, 2026-11-28. Jakub was away and wanted a Phase 3 prototype (an island, a dock, a ship from
Blender) to look at in Studio. Open Cloud refused the upload (the folder wasn't approved for uploads; don't move files
to get round it), Import 3D needs the shared mouse, and the real bay had to stay untouched.

**How it worked:**
- The Blender script (run headless: `blender -b --factory-startup --python harbor.py`) builds each model as plain
  lists (points, faces) per colour and material, then writes them twice: a `.glb` for Import 3D later, and a
  generated Luau module in `tools/` (`Phase3HarborData.luau`, ~57 KB) that Rojo brings into Studio by itself. Points
  and triangles are long strings (`"x y z x y z ..."`), parsed with `string.gmatch`: no huge table literals.
- A builder (`tools/Prototypes/Phase3Harbor.luau`) makes one `EditableMesh` per piece, `AddTriangle`, one
  `AddNormal` + `SetFaceNormals` per face (flat, faceted look), box-projected `AddUV`/`SetFaceUVs` (so Slate, Wood and
  Fabric show their grain), then `AssetService:CreateMeshPartAsync(Content.fromObject(mesh))`. 2,756 triangles in
  0.75 s, in Edit mode, in an unpublished place.
- Axes: Blender (x, y, z), front -Y -> Roblox (-x, z, y), front -Z. A proper turn, so faces keep their outside.

**The trap:** the MeshPart keeps the points where they were given; it does not move them to their middle. Setting
`part.CFrame = at * CFrame.new(middle)` (as for an imported mesh) put every piece shifted up by its own centre: the
roof floated over the walls, the pines over the turf, the quay stood twice as tall. `GetBoundingBox` and `Size` looked
right, so only a picture showed it. **Fix:** subtract the middle from every point before `AddVertex`, then place the
part at the middle.

**Also:**
- Code-made meshes are **not saved with the place**: remove the folder before saving and rebuild with one command.
- In Edit mode, setting `Camera.CFrame` alone kept the old turn (the Assistant resets the camera type after each
  command): set `Camera.Focus` with it.
- A one-sided mesh (a sail) needs a second copy of its faces reversed, **with its own points**: reusing the same
  points makes the `.glb` export warn "mesh is not valid".

**Rule:** to show own models in Studio without an upload, generate a data module from Blender, build EditableMeshes
from it in Edit mode, centre each piece's points yourself, and check one picture before trusting the numbers.
Related: `editablemesh-blocked-in-playtest`, `model-packs-by-open-cloud`, `glb-import-faces-backwards`.
