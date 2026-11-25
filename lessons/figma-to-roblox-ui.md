# Figma to Roblox UI: real UI for the plain parts, pictures for the art

**What happened:** Snow Day Shovelers, 2026-11-25. The HUD was mocked up in Figma first
(`prototypes/hud/`), then had to become Roblox UI. We looked for a skill and found `figma-to-roblox-ui`
(xtrair, Skills Directory, 2 stars, safety grade A) and some Studio plugins (Figma Importer Assistant,
UILint, Bloxporter, which is paid). The plugins build the UI by hand inside the place, which Rojo doesn't keep,
and the skill puts everything in Scale, which made phone HUDs tiny in Airplanes
([phone-layout-and-preview](phone-layout-and-preview.md)). So we kept its good rules here instead of
installing it.

**Fix (the rules we keep):**
1. **Plain parts become real Roblox UI, built by code in `src/client/Ui/`.** Rectangles and pills with a flat fill
   or a linear gradient, one outline and a drop shadow → `Frame` + `UICorner` + `UIGradient` + `UIStroke`. All
   text (counters, prices, labels) → `TextLabel`, so scripts can change it and it stays sharp.
   **A shadow is a sibling, never a child:** a dark Frame 4 px lower, behind the pill (lower `ZIndex`) in a
   see-through holder. As a child it draws over the pill's own colour (in Figma too: the v3 HUD pills came out
   muddy until the shadow moved out).
2. **Art becomes pictures.** Anything that isn't a (rounded) rectangle or a circle (icons, stars, ribbons, badges,
   dashed or stacked outlines, inner shadows, radial gradients) → export from Figma as a PNG and use it in an
   `ImageLabel`/`ImageButton`. Crop tight with a see-through background, keep the outline inside the picture, and
   keep the longest side ≤ 1024 px (bigger blurs). Upload it the way [mcp-upload-image-localhost](mcp-upload-image-localhost.md) shows.
3. **One white picture, tinted by code.** Colour variants (button colours, rarities) → one light/white version and
   `ImageColor3`, not one upload per colour.
4. **Many small icons → one sheet** (up to 1024×1024), each `ImageLabel` picks its part with `ImageRectOffset` /
   `ImageRectSize`. One upload.
5. **Stretchy art → 9-slice:** a small version, `ScaleType = Slice`, `SliceCenter` at the corner inset.
6. **Fonts:** draw the Figma mockup in a font Roblox has. Figma "Fredoka Bold" = Roblox `FredokaOne`; Luckiest Guy
   and Bangers exist too. Text outline in Figma (stroke outside) = `UIStroke` on the `TextLabel`.
7. **Every picture gets a `UIAspectRatioConstraint`** (its width / height), so it never stretches.
8. **Positions and sizes: our way, not Scale everywhere.** Use [DeviceLayout](../modules/DeviceLayout/): its own phone
   layout, HUD pinned to its edge with the `AnchorPoint` on that edge, gaps measured in code
   ([measure-ui-overlaps-in-code](measure-ui-overlaps-in-code.md)). A Figma screen at 844×390 (phone sideways) and
   1280×720 (PC) gives the numbers for each layout.
9. **Name Figma layers like the Roblox instances** (`CoinsPill`, `ShopButton`, `img_coin` for pictures), and build
   each repeated piece as a Figma component, so one piece of Luau makes all copies.

**Rule:** the Figma file is the drawing, `src/` is the truth. Plain shapes and text are rebuilt in Luau, art is
exported as pictures, and placement goes through DeviceLayout. Never import a Figma screen as one big picture, and
never use a plugin that builds UI by hand inside the place.
