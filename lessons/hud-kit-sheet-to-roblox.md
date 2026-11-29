# A ChatGPT HUD kit sheet becomes the real HUD: cut, clear the baked text, stretch only plain metal

**What happened:** Odyssey 9, 2026-11-29. Jakub had a ChatGPT HUD "kit" sheet: every frame drawn separately on a dark
background (commander card in 5 states, objective, counters, battery, key hints, dialogue, round touch buttons), with
the text baked in. "THE UI AIN'T REWORKED" meant: make the game's HUD look exactly like it. Scripts:
`Odyssey9/art/ui/hud/tools/` (`find-pieces.js`, `extract.js`), Luau: `client/Ui/HudFrame`, `Config/HudKit`.

**What worked:**
- **Find the pieces automatically:** difference from the sheet's corner colour, a 4-px grid, connected blobs → boxes.
- **Matte only what's outside.** The CRT glass is nearly the sheet's background colour, so a plain difference matte
  makes the glass see-through (and letters you refill stay solid: ghost letters). Flood-fill "background-like" pixels
  from the piece's border; only those get the soft matte (glows and shadows); everything the frame encloses is solid.
- **Find the glass from inside:** seed = the dark pixel nearest the middle whose 11×11 neighbourhood is all dark; flood
  through dark pixels (the metal frame walls it in, glyphs become holes). Per row the glass span is first..last glass
  pixel. Where a portrait or dark detail touches the glass, bound the flood with a box or it leaks out.
- **Clear text:** inside each row's span, mask pixels brighter than the row's glass median + 6, dilate 5 px (the letters'
  glow halo), refill with the row's far-from-text clean mean + grain copied from a random clean pixel of that row.
  Protect icons with keep boxes. A red-glow variant whose glass is tinted: paste the normal variant's clean glass.
- **Stretch without bending:** frames get a 5-slice in Luau: left cap, a 2-px column of plain metal stretched, the
  decorated middle, another plain column, right cap (ImageRectOffset/Size on one uploaded picture). On phones the
  middle squeezes (down to 40%) instead of the caps. Pick the columns with a ruler overlay; both top and bottom edges
  must be plain there.
- **Live text over the glass** in picture coordinates × scale; frames keep their aspect, sizes are set by height.
  Keep the round buttons' baked labels (they are pictures); show state with a ring or by dimming.
- **Subtitles that fade:** put the picture frame in a CanvasGroup and tween GroupTransparency.

**Traps:** scaled text stops at 100 px (big signs need fewer pixels per stud); rebuilding a frame destroys the labels
parented inside it (move them out first); a placeholder TextLabel shows "Label" if you only make it Visible.

Related: [ai-mockup-to-textures](ai-mockup-to-textures.md), [concept-art-to-roblox-rooms](concept-art-to-roblox-rooms.md).
