# A dark sea goes black on screen: measure the colour in a screenshot, not in the source

**What happened:** Tidewright, 2026-12-17 (Q29). The open sea's vertex colours were a deep blue-green (#102D3A-ish
in Blender) and looked right in the renders. In the game the open water read near-black: measured screen pixels about
(24, 30, 29). The warm sunset lighting (low sun, ColorCorrection contrast and a darker exposure) pushes everything
under about 15% brightness towards black, so the source colour was correct and the screen colour was not.

**Fix:** pick the sea colours by measuring the screen. Three variants side by side (A = the old one, B lighter, C
deeper but with more cloud reflection and variation), stills from all six seats at 600 / 300 / 140 / 30 studs, then the
average colour of boxes of open water and shelf water (`px.ps1`-style: average RGB in fractions of the frame). The
chosen variant measured (12-35, 43-57, 57-68) for open sea and (20-37, 76-77, 77-78) for shelves: blue-green, never
black, still darker than the islands.

**Rules:**
- The target is the colour on the player's screen under the game's own lighting, not the texture or vertex colour.
- Keep the old variant one attribute away (`DevSea = "A"`) so the comparison and the rollback cost nothing.
- Check a phone too (the device simulator's smaller view) and against the concept art, labelled separately: a
  reference picture is not a screenshot.
