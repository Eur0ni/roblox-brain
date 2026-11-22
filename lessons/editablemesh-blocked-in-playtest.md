# Local preview meshes can be blocked in a playtest

**What happened:** in Airplanes, we draw Blender models in Studio with local meshes (`EditableMesh`) to check them
before anyone does Import 3D. That worked in Edit mode. In a playtest, the same code on the Client side failed with:
`EditableMesh is not accessible. Go to the Security Tab in Experience Settings to enable this API.`
So a model that isn't imported yet can't be previewed in play that way, and its effects can't be tried on it.

**Fix:** a stand-in made of plain parts, one thin part per merged face, each with the real piece's name and the real
hinge attachments (`MeshPreview.standIn` in Airplanes `tools/MeshPreview.luau`). Put it where the real model goes, tag it,
and the real game code drives it, with the game's real glow and no upload. We didn't try the Security setting, since
plain parts need no settings changed.

**Limits:** a stand-in has thousands of parts and no studs, so **never measure a frame rate on it**. It also doesn't prove
the import works: test that step separately, and still play the real meshes afterwards.

**Rule:** test effects before the import with stand-ins that keep the real piece names, and say clearly in the report
what ran on stand-ins and what ran on real meshes.

**But it worked in an unpublished place (Grass game, 2026-11-22):** in a local place file never published (made with
`rojo build`), MCP code on the Client side of a playtest built an EditableMesh (`AssetService:CreateEditableMesh()`,
`AddVertex`/`AddTriangle`/`SetFaceNormals`) and turned it into a MeshPart
(`AssetService:CreateMeshPartAsync(Content.fromObject(mesh))`); clones share the one mesh. Airplanes is a published
place with the Security setting off, which is likely the difference. That gave a real-triangle frame-rate test of a
not-yet-imported grass tuft: the vertex list in a temporary StringValue in Edit mode (removed afterwards), the mesh
built on the Client side, the MeshPart dropped where the game's loader looks (`ReplicatedStorage.Assets.GrassTuft`, a
loader that looks again while it only has its fallback), then the game made to draw again. A one-piece mesh is a fair
frame-rate test, unlike a stand-in of parts; still play the imported mesh afterwards (it gets automatic levels of
detail, the preview doesn't).
