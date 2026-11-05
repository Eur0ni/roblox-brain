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
