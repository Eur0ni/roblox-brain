# A cutscene camera that flies through a planet: Roblox draws no inside faces, so the planet vanishes

**What happened:** Odyssey 9, 2026-12-02, cinematic set prep in Blender. The game's montage flies the camera past the
Moon on a straight, eased line (`Shots.build`: `from:Lerp(to, ease(s))`), from (170, 230, 1220) to (420, 200, 1560)
around a Moon of radius 60 at (300, 200, 1400). The line passes **14 studs from the centre**: the camera is inside the
Ball from 15.2 to 15.9 s. Roblox culls back faces, so from inside, the Moon is simply gone, and with haze 0 the camera
looked straight down at the launch map 2,800 studs below (the set hangs high above the real level). Nobody had seen
it in play because it lasts 0.7 s. A second shot ended looking down past the Earth ball at the same map.

**Fix:**
- Rebuild the cutscene from the game's own numbers (the same lerp and ease) and test it in code: for each shot, sample
  s from 0 to 1, check the distance from every set ball's centre, and cast rays through the screen (or the GUI window
  over it) to see what each frame shows: planet, space, or the real map below.
- Render with back-face culling on (Blender Workbench `shading.show_backface_culling`) so the stills show what Roblox
  shows from inside a part.
- Proposed path: the same slide moved 150 studs sideways, so it clears the surface by 89 (moving it up made the camera
  look straight down at the map).

**Rule:** a scripted camera path that goes near set pieces must be checked against them (camera inside a part = that
part disappears). A set hung above the real level needs every frame checked for the level showing through, unless
something dark sits under the set. Check in code when the set is built: Odyssey's space set only exists from the
montage start, so a planet that showed up in my lift-off render was my mistake, not the game's.
Related: `play-capture-stale-frame`, `compare-camera-angles-on-video`, `studio-map-to-blender`.
