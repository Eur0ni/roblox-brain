# At the lowest graphics quality Roblox doesn't draw far models: check a high camera at quality 1 and 2

**What happened:** Tidewright, 2026-11-28. The strategy camera looks at the bay from ~600 studs. In the device
simulator, a phone-sized match showed the HUD over a plain dark colour: no sea, no islands. Studio on Jakub's weak
laptop runs at graphics quality 1 (automatic). Tested from the MCP's Client context:
- quality 1: with the Atmosphere off the sea came back, but **no island showed**: models ~470+ studs from the camera
  weren't drawn. With the Atmosphere on (density 0.28) even the sea went dark.
- quality 2: the near islands showed, the farthest row (~900 studs) was missing.
- quality 4 and 8: the whole bay.
Cheap phones on automatic quality can drop to 1, so a game seen from far away can show an empty sea on them.

**How to test:** in a playtest, from the MCP's **Client** context (Edit isn't available in Play):
`settings().Rendering.QualityLevel = Enum.QualityLevel.Level01`, wait 2 s, take a screenshot. Notes:
- It **changes Studio's own saved setting**. Read it first, put it back after, and tell the person (Jakub's went from
  1 to 2 and wouldn't go back to 1 from a script: File > Studio Settings > Rendering > Quality Level).
- Studio's automatic quality pushes the level around (set 1, read 2 a second later), so a clean quality-1 picture
  needs a quick screenshot right after setting it.
- Always-on-top BillboardGuis aren't in the MCP's screenshots, though players see them.

**Rule:** for anything players must see from far away (strategy boards, overviews, big maps), check quality 1 and 2
in the first playable build. Keep what matters within ~450 studs of the camera (a closer or steeper camera brings the
far edge of the screen nearer), or show it in 2D: BillboardGuis draw at any quality (even on an invisible part).
Check on a real cheap phone through a published test place before building more on top of it.
