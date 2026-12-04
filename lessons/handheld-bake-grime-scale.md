# A hand-held prop baked near black: the grime was set for rooms

**What happened:** Odyssey 9, 2026-12-04. The two energy weapons read as black shapes in first person in the red
emergency light. Two fixes helped only a little:
1. Dark, fully metallic steel (RGB 40, metal 0.92) is black in a dark room: a metal shows only what it reflects.
   Lighter gunmetal paint at metal 0 was measured best (see "Test materials in Roblox first" below).
2. A matte frame (metal 0.15).
The sidearm's lower frame was still black, even in Roblox daylight with shadows off. Without its SurfaceAppearance
the mesh lit evenly, so shape and normals were fine. The baked Color map was the problem: the housing sides sampled
RGB ~70 and the frame under the overhang ~27, where the material says 119-132.

**Cause:** the shared procedural material darkens corners with an AO node that looks for geometry within 0.2 studs.
That suits a room prop. The gun is 0.18 studs wide, so every face is "a dirty corner" and gets full grime.

**Fix:** `zone_material(..., ao_dist=, grime=)` in the bake library (defaults unchanged for rooms). Hand-held
objects bake with `ao_dist` about 0.025 and grime 0.4. After: housing ~130, frame 118-143, rubber grip still ~27.

**Rules:**
- Scale the AO and grime distance to the object. Anything you hold, wear or that is smaller than a shoe needs its
  own small distance.
- Check a bake by sampling the baked map (the UV centre of each big face, then read the pixel), not by reading the
  material settings. A short Blender script does it in seconds.
- Test materials in Roblox first: on the client, `AssetService:CreateEditableImage` with a 4x4 flat colour,
  `Content.fromObject(img)` into `SurfaceAppearance.ColorMapContent`, `MetalnessMapContent` and
  `RoughnessMapContent`, on copies at the real spot in the real light. No uploads, a minute per try.
- For imports, use a near-empty local place (built with rojo from the game's project so the packages are there)
  instead of the full game: less memory, fast to open and close.
