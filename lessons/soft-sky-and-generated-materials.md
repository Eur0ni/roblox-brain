# A soft skybox that can't have seams, and textures from the material generator

**What happened:** Snow Day Shovelers, 2026-12-01, a graphics pass. The Creator Store's winter skyboxes were mostly
rips of other games' skies ("not mine"), and Roblox's default sky is a hard saturated blue.

**Sky:** draw it yourself, with its colour depending only on the height above the horizon (pale blue overhead, warm
cream at the horizon). Then the four side faces are one picture and the top and bottom are round, so no face can be
turned or flipped wrong: Roblox's face directions don't matter. A Node script writes the PNGs with `zlib` (deflate +
`zlib.crc32`, no packages), 1024 px, ±0.5 random dither against banding. Try it before uploading by copying the PNGs
into Studio's `content` folder and setting `rbxasset://<folder>/side.png`; then upload them with `upload_image`
(`mcp-upload-image-localhost`). Add Roblox's `Clouds` (under Terrain) for moving soft clouds: no pictures needed.
Example: Snow Day Shovelers `art/sky/gensky.js`, `tools/MapLighting.luau`.

**Materials:** the MCP's `generate_material` (async) makes 4 versions of each MaterialVariant in
`MaterialService.AssistantMaterials`; their map ids can be read from the MCP in Edit. Put the chosen ones in a Rojo
`.model.json` (the builder copies them into MaterialService) and delete the generator's folder. Ask for "very light,
near-white" textures so a part's Color still tints them (street colours). They tile fine even on MeshParts with no
UVs (Blender `bmesh.ops.create_cube` without `calc_uvs`): Roblox projects materials on its own.

**Rule:** make skies whose colour depends only on height, and generated materials light so the game's colours stay.
Related: `material-maps-are-plugin-only`, `mcp-upload-image-localhost`.
