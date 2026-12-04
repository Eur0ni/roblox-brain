# A cutscene camera path that passes through a set piece: check it continuously, and check what the window shows

**What happened:** Odyssey 9, 2026-12-02, cinematic set prep in Blender. The game's launch montage moves the camera
on straight, eased lines (`Shots.build`: `from:Lerp(to, ease(s))`, the look point and FOV lerped with the same ease).
Rebuilding those numbers outside the game showed two problems, **found by geometry, not yet seen in Studio**:
- The Moon shot's line passes **14 studs from the centre** of a Moon of radius 60: the camera is inside the Ball from
  15.2 to 15.9 s after lift-off. Roblox draws only the outside of a part, so from inside, the Moon should vanish for
  0.7 s. Nobody had noticed it in play, probably because it is so short. A Blender render with back-face culling
  showed exactly that, and through the gap the launch map 2,600 studs below.
- The montage set hangs above the real level. At the end of the Earth shot, the window's lower corners look down past
  the Earth ball, onto the training map and its mountains.

**Keep these apart when you report it:**
1. *Geometry* (sure): distances along the path, time inside a ball, which rays hit what.
2. *Roblox's rendering* (expected, not seen): no inside faces, the map visible without haze. Say "predicted" until
   someone has watched it in Studio.
3. *Sampling vs continuous*: a few still frames can miss a 0.7 s problem. Sample at 240 Hz or more, with the game's
   own lerp and ease, or solve the closest approach exactly.
4. *Composition*: clearing the surface is not enough. Check how much of the window the planet fills (keep its edge in
   view), the turn rate (650 deg/s inside the Moon, 80 after the fix) and the cuts in and out.
5. *Background*: cast rays through the actual visible area (here the capsule window frame, not the whole screen)
   against everything below the set, including mountains.

**Fix:**
- `art/earth/cinematic/camera_check.js` in Odyssey 9: the shots table and the set as data. It reports, per shot: time
  inside a ball, the smallest surface clearance, how much of the window a planet covers, window rays that reach the
  map, sizes, speed and turn rate. Run it on every candidate before rendering anything.
- The Moon slide moved 120 studs to the side: 59 over the surface, at most 78 % of the window, the same timing and
  ease. 150 studs cleared it by more but made the pass smaller; moving it up made the camera look down at the map.
- No camera tweak removed the map from the Earth shot without changing the shot. Moving the whole client-side set
  8000 studs east (one constant) did: nothing under it, every shot unchanged relative to the set. 4000 east still
  caught the mountain ring.
- Preview clips and filmstrips with the window overlay, original and fixed side by side, for the review and for the
  Studio check.

**Rule:** a scripted camera path near set pieces gets a continuous check in code (inside a part = that part
disappears) and a ray check through the visible window for anything behind the set. Report geometry as geometry and
Roblox behaviour as a prediction until it is seen in Studio. Check in code when the set exists: Odyssey's space set is
only built at the montage start, so a planet in my lift-off render was my mistake, not the game's.
Related: `play-capture-stale-frame`, `compare-camera-angles-on-video`, `studio-map-to-blender`.
