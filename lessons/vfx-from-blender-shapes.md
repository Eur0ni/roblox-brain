# Effects ("VFX") from glowing Blender shapes, animated in code

**What happened:** Airplanes, Update Two (2026-11-21). Jakub: "make sure that everything has crazy vfx ... learn to do
vfx in blender than make something magnificent for planes, targets, eggs". The game's rule bans stock particles,
smoke and fire ("only little bricks").

**What worked:**
- **Shapes in Blender, motion in Luau.** One script draws ten effect shapes out of small glowing bricks, all white
  (`art/vfx/vfx5.py`): ring, dashed ring, note, two notes, a 12-ray burst, a 5-point star, sound waves, a light
  pillar, a spiral, an equalizer bar. One Import 3D, one MeshPart each. A client module (`src/shared/Vfx5.luau`)
  clones them from a pool, sets the colour, then grows, spins, flies and fades them every Heartbeat. One shape
  serves every colour and every size. No crosses: bursts get 12 rays, stars 5 points.
- **Cap and distance:** at most ~170 pieces alive, nothing made more than ~420 studs from the camera, used parts back
  to a pool. 100 pieces alive cost nothing noticeable.
- **Recipes on top:** `hit(at, normal, colours, scale, big)` = two rings + a burst + notes + stars; big adds a light
  pillar from the ground, a spiral and a second ring wave. Targets call it on a hit and run a small loop while near
  (a ring on the beat, notes, waves). Eggs, plane stands and a hatch celebration use the same pieces.
- **A see-through light pillar** (start transparency ~0.6) round an egg; a solid one hid the egg.

**Mistakes and fixes:**
- **Effects left behind by a fast plane:** spawned at fixed spots, they fell behind the follow camera and were never
  seen. Fix: every effect made during a flight drifts at 0.8 x the plane's speed (`carry`), so it trails out
  beside it. Size them from the plane's bounding box, not a guess.
- **Stage music jumping during a flight:** music picked by the camera's stage switched every 2 s as the plane
  passed stages. Fix: a new track only after the camera has stayed 3 s in a stage (`DWELL`), and faded-out tracks
  pause (keeping their place) instead of restarting.
- Studio's right-click menu once didn't open when clicked from a script: take a picture, click the row first, then
  right-click. "Convert to Package" sits right above "Save / Export": never click it blind.

Related: `one-model-many-colours`, `import-3d-by-desktop-clicks`, `moving-scenery-on-one-beat`.
