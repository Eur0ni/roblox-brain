# Upload effect pictures through one Import 3D file

**What happened:** Tidewright, 2026-12-05. The whale's four particle pictures (mist, foam, droplet, wake) needed image
ids under the game's owner. Uploading pictures one by one needs a window per file, and the MCP's own image upload was
not set up on this laptop.

**Fix:** a tiny Blender script made four flat planes, each with one picture as its base colour (and alpha), and
exported them as one GLB (keep PNG for alpha). One Import 3D of that file uploaded all four pictures with the mesh: each
MeshPart's `TextureID` is the picture's image id (`rbxassetid://...`, AssetTypeId 1 = Image in
`MarketplaceService:GetProductInfo`). Copy the ids into the code and delete the imported cards.

**Mind:** this is one upload per file (the autonomous-import rule); the pictures belong to the creator chosen in Import
3D (pick the game's owner). Studio may print "Asset content representation is being generated" for new ids the first
minutes: wait, it fixes itself.

Code: Tidewright `art/production/ambient-whale/export_fx_cards_glb.py`.
Related: [[autonomous-asset-import]], [[mcp-upload-image-localhost]], [[glb-pbr-import-makes-surfaceappearance]].
