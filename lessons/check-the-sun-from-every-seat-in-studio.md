# Check the sun from every seat in Studio: the render sun was not the game's sun

**What happened:** Tidewright, 2026-12-06. A review of Blender renders said the sun glare at seat 1 was too strong.
The renders used a sun 48 degrees up. The game's Lighting (ClockTime 16.6, GeographicLatitude 41.733) puts it at
19.9 degrees: `Lighting:GetSunDirection()` gave (-0.887, 0.340, 0.313). Six captures in Studio showed the glare at
**seat 2**, the seat that faces the sun, and not at seat 1.

**Cause:** the sea is one big SmoothPlastic part, and the white sheen is the sun's highlight on it. Tests on seat 2:
- Reflectance 0.08: no change.
- Atmosphere.Glare 0: no change, and the warm look was gone.
- A lower sun (14 degrees): the sheen only moved to the top edge.
- Material **Plastic** (rougher): the sheen was gone. The warm look, the sun and the camera stayed the same.

**How the check was done (Edit mode, no playtest):**
1. Set the camera from the game's own camera numbers by code: `CameraType = Scriptable`, the same pitch, FOV,
   distance and focus for each seat.
2. Bring Studio to the front and maximize it, then capture the screen with PowerShell `CopyFromScreen` (no MCP
   capture needed).
3. Crop the 3D view and put the six seats on one sheet.

**Rule:**
- Before judging light from renders, ask the game for its sun (`GetSunDirection`) and set the render sun to match.
- Check glare from every seat in Studio, not from one render.
- For water glare, try a rougher material before you change the sun, the camera or the atmosphere.
- Edit mode has no HUD, and far detail can blur there (`strategy-camera-haze`), so finish with a playtest and a phone.

Related: `compose-board-pieces-for-every-seat`, `edit-mode-captures-and-graphics-memory`, `judge-art-from-the-game-camera`.
