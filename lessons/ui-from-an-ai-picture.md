# Rebuilding an AI-made UI picture: use its own pixels, not a redraw

**What happened:** Odyssey 9, 2026-11-28. Jakub made the RECOVERED FILES window in ChatGPT and loved it. Claude's first
Figma rebuild redrew it with vector shapes, gradients and noise: right layout, but "flatter, cleaner, more generic,
less atmospheric", rejected. The second rebuild cut the picture itself into pieces and got "perfect love it".

**Fix (tools: Odyssey9 `art/ui/files-window/tools/`, Node + sharp, no Python):**
1. Measure every piece on the picture (connected regions of amber, grey, dark glass; corners on a zoomed pixel grid).
2. Remove the baked-in text with exemplar inpainting: patches copied from the same piece, so grain, dirt and scanlines
   continue. Find text by dense rows (stains are sparse) and protect pictures and their contact shadows.
3. Make the empty background: flat surfaces (glass, plates) = smooth colour field + grain of the measured strength;
   regular shapes (a progress track) = mirror the cap, repeat clean slices. Patch-copying big flat areas smears.
4. Cut each element with difference matting against that empty background (alpha 1 where it differs), so glows and
   contact shadows come along exactly; check by re-compositing (aim for a mean difference under 1/255).
5. Live text on top in a font the game can use, fitted to the measured ink boxes (size from height, spacing from width,
   then position). Figma's `absoluteRenderBounds` includes effects: fit with glows off, then put them back. A thin
   outline in the text's own colour matches heavier AI lettering (Roblox: UIStroke).
6. QC with numbers and pictures: side by side, 50% overlay (no doubled edges), x4 diff heat map, zoom sheets, text box
   deltas. Phone version: shorten the approved frame by removing a plain band, keep pieces at full size, swipe row.

**Rule:** when the person has approved a picture, reproduce it from its pixels inside separate components; never
redraw it. Related: [figma-to-roblox-ui](figma-to-roblox-ui.md), [icons-drawn-as-svg](icons-drawn-as-svg.md).
