# At low graphics quality, a big camera jump leaves lamp-lit rooms dark for about 255 frames

**What happened:** Odyssey 9, 2026-12-02. After the launch montage (camera about 11000 studs away), the cut to the
Bunks showed a black room for about 15 s. Studio was at graphics quality level 1, the same as Jakub's.

**Measured** (Studio on Jakub's laptop, December 2026, one engine version):
- The room was fully loaded 0.6 s after the cut (683 parts near, 43 lights on, nothing streaming).
- A bright `Lighting.Ambient` showed the geometry at once. Only the lamps' light was missing.
- The dark time counts **frames, not seconds**: about 255 frames at 17 fps and about 256 at 9.5 fps.
- Quality levels 1, 3 and 6 were slow. Level 15 and higher drew the lamps at once.
- Holding `Camera.Focus` on the room while the camera was far away kept it lit on return. But holding Focus on the
  room for a whole montage did not help: the rebuild follows the camera.
- Ruled out: streaming, asset loading, Atmosphere, the lamps' settings.

**Not proven:**
- The mechanism. Our guess: at low quality Roblox bakes the lamps into a lighting grid around the camera and rebuilds
  it a little each frame after a jump.
- The numbers come from one PC and one engine version.
- Phones choose low levels by themselves, so they are probably affected, but not yet seen on a real phone.

**When it bites:** a room lit only by its lamps (`Lighting.Brightness` about 0, a dark ambient) plus a camera cut of
hundreds of studs (a cutscene end, a teleport).

**What Odyssey 9 did (project-specific): a light bridge, `client/Camera/LightBridge`.**
- Trigger: a cut of more than 300 studs into the dark ship.
- It lifts `Ambient` and `OutdoorAmbient` toward a dim warm 140/128/116. Each channel only goes up, never darker.
- 300 frames at full strength, then a 150-frame fade.
- Never on bright scenes.
- Tuning: 100/92/84 was still too dark; 150 flattened the high-quality look.
- **It hides the rebuild; it doesn't fix it.** At high quality it visibly softens the dark look for a few seconds. That
  trade-off is the owner's call.

**Rule:**
- If a cut into a lamp-lit room looks black, count frames and check the quality level before blaming streaming.
- Any bridge must end by itself.
- It must also let go before other code saves Lighting:
  [temporary-light-override-gets-saved](temporary-light-override-gets-saved.md).
