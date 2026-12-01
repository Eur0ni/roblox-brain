# A fresh import's textures rendered grey in Play: wait before blaming the bake

**What happened:** Odyssey 9, 2026-12-01. After File > Import of a character, the head's SurfaceAppearance showed
untextured grey in Play, while the upper body and beard (uploaded in the same import) looked right. All four head
map ids were set, and `CreateEditableImageAsync` read every one at full size. `ContentProvider:PreloadAsync`
said "Failure" even for maps that rendered fine, so it proves nothing. About 45 minutes later the same ids rendered
correctly.

**Fix:** used the previous working maps on the model for the tests; re-checked the new ids later (they worked) and
then switched.

**Rule:** right after an upload, grey textures in Play can just be processing. Check the ids read back, keep the last
working maps as a fallback, and look again later before re-baking or re-uploading anything.
