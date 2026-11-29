# An AI UI mockup becomes real textures: cut them from its style sheet, 9-slice them

**What happened:** Tidewright, 2026-11-28. Jakub brought two ChatGPT pictures for the match HUD: the PC screen and a
"style sheet" (wood plate, parchment card, wax seal, button states, icons on paper tiles). He wanted the look kept
exactly ("visual fidelity is extremely important"), first in Figma, then in Roblox. Flat Roblox frames can't give
wood grain and worn brass, so the materials had to come from the picture itself.

**Fix (what worked):**
1. **Ask for a style sheet with the mockup.** Each piece shown alone on a plain background is what makes cutting
   possible. The screen mockup is only for places and sizes. ChatGPT ignores the asked size (1366x768 came back
   1844x853); compare at the size it gave.
2. **Cut with Node + ffmpeg** (no Python on Jakub's PC): ffmpeg turns any picture into raw RGBA and back, JS does the
   pixels (`Tidewright/prototypes/hud-chart-table/tools/img.js`, `cut.js`).
3. **Remove a paper background by colour family, not one colour.** The tiles have a vignette and soft shadows, so
   "within 30 of the border colour" left beige patches. What worked: background = warm (R >= G >= B, R-B 14..115),
   saturation <= ~0.46, brightness >= ~95, flood-filled from the edges; soft edges by distance to the nearest
   background pixels, colour un-mixed from it. Tune per icon: grey icons (coin, padlock) take a higher saturation limit
   (eats the brown shadow); cream sails need a top brightness limit (~200) or they vanish; closed holes (a padlock's
   shackle) need "also remove inner background patches over ~40 px".
4. **Buttons with words baked in:** keep the left and right ends, make the middle a smooth blend between the two end
   columns (a copied strip leaves a seam), and 9-slice with that middle. Words and icons go back as real text.
5. **Tall panels:** a short plate stretched tall blurs the grain. Bake a tall version: a seamless tile (the plate's
   clean middle, cross-faded at the wrap) under the frame with a see-through middle.
6. **Colour per player:** make the piece light grey (luminance scaled so the middle tone is ~0.9) and tint with
   `ImageColor3`. One upload for every captain's wax seal.
7. **A 9-slice in Figma** (Figma has none): 9 rectangles with `scaleMode: 'CROP'` image fills,
   `imageTransform: [[w/iw, 0, x/iw], [0, h/ih, y/ih]]` (the part of the image, normalised), constraints MIN / STRETCH
   / MAX. The component then resizes like a Roblox 9-slice. Upload the textures with `upload_assets` (multipart, the
   file name becomes the layer name) and reuse the returned `imageHash`.
8. **Roblox:** `ScaleType.Slice` + `SliceCenter` + `SliceScale`. UIScale scales the slice corners too; shrink
   `SliceScale` when the piece gets shorter than its two corners (else they overlap).
9. **No memory for a playtest?** Clone the style modules into a Folder in ServerStorage, `require` them in Edit and
   build a mock ScreenGui in StarterGui: `screen_capture` shows it over the scene. It checks textures and sizes, not
   game logic; say so.

**Also:** port 8765 was taken by another session's server: pick another port for the upload server
([mcp-upload-image-localhost](mcp-upload-image-localhost.md)).

**Rule:** for a picture-perfect UI from an AI mockup, cut the materials out of its style sheet and 9-slice them; rebuild
text, icons and states as real UI on top ([figma-to-roblox-ui](figma-to-roblox-ui.md)); compare part by part with the
mockup at its own size.
