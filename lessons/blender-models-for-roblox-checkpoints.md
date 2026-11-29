# Blender models for Roblox: prove the source, count parts by material, render the real textures

From Tidewright's main ship (Nov 2026). Jakub and ChatGPT reviewed it in checkpoints: geometry first, then textures
and LODs, then a technical review. What held up, and the mistakes that cost a round.

## What works
- **Model through Blender's Python API if the result is good**, and keep the build script next to the saved
  `.blend`. Never call a model "Blender-made" unless the `.blend` exists. Prove it is usable with a check script
  that opens it, counts objects, slots and empties, edits a mesh, saves a copy and re-opens it.
- **Stop at checkpoints:** untextured geometry (front, side, rear, top, three-quarter, wireframe), then textures and
  LODs, then import. Each one needs a clear "approved".
- **Tileable textures from shader nodes:** feed 4D noise with a point on a torus (cos/sin of u and of v) and the map
  repeats with no seam. Let the render swatch reach past the frame so the edge pixels are not filtered against black.
- **Match a reference by measuring it.** Sample the painting's colour and your render's colour in the same spot. A
  "crimson" cloth looked orange-red until the numbers were compared; a warm sun shifted it further.
- **ChatGPT cannot open claude.ai artifacts.** Give a PDF of the page plus one-image sheets to upload.

## Mistakes to avoid
- **A Roblox MeshPart shows one material.** A mesh with several material slots imports as several MeshParts, so count
  parts by material. A 2,000-triangle board piece was 11 parts per ship. Baking its tiling materials into one atlas
  (a second UV layer, Cycles diffuse-colour bake) made it 3. Do not promise that the engine batches or instances
  them; measure in Studio.
- **Render every LOD with the textures it will really use.** A LOD preview with full-size textures proves nothing.
  Size maps by what they show: flat maps tiny, roughness and metal maps half size.
- **Read the rules before testing a board state.** A test placed two ships on one island and "found" that one hides
  the other. The rules allow one ship per island, so the bug was invented.
- **Use the game's real camera and HUD numbers.** Take the start view from the camera module and the HUD rectangles
  from the layout code, draw them over the render and count what is covered. "Start closer on phones" sounded right
  and was wrong.
- **A cosmetic nobody can see is not a product.** A copper bottom that ended a hand above the waterline was invisible
  from the shop camera. Move the paint line, or preview the hull heeled.
- **Long Blender jobs on a small laptop:** a background job can be stopped for low memory. Run the steps in the
  foreground, commit between them, and do not restart a stopped job without asking.
