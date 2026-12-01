# A .blend keeps absolute texture paths: they break on another computer

**What happened (Tidewright, 1 Dec 2026):** the approved ship `tidewright_ship.blend` was opened on the second
laptop. 62 of its 76 pictures were missing.
- 56 were generated textures that are git-ignored on purpose (`textures/*.png`, rebuilt by `make_textures.py`).
- 6 (the LOD2 atlases `body_*.png`) are in Git, but the .blend stored them as `C:\Users\jakub\...\body_blue.png`.
  On a computer with another user name, that path points nowhere.

The geometry and the LOD counts were fine. Only textured renders and bakes are affected.

**Fix:**
- Before committing a .blend, run `bpy.ops.file.make_paths_relative()` and then save.
- In a script, load pictures with `bpy.data.images.load(path)` and set `image.filepath = bpy.path.relpath(path)`.
- To check it, list the missing pictures:
  `[i.filepath for i in bpy.data.images if i.source == 'FILE' and not os.path.exists(bpy.path.abspath(i.filepath))]`.

**Rule:** a .blend in Git points at textures only by `//` relative paths. Its README says which textures are made by
a script (and the command to rebuild them) and which are kept.
