# Flat water particles with a negative ZOffset sink under the sea

**What happened:** Tidewright, 2026-12-05. The whale's foam rings and wake (ParticleEmitters with
`Orientation = VelocityPerpendicular`, lying on the water) were invisible in the first Studio Play look from the board
camera (about 52 degrees down). They had `ZOffset = -1` (meant to draw them under the spout). ZOffset moves a particle
toward or away from the camera, so -1 pushed the flat foam 1 stud below the water plane, where the sea hid it. The
spout, seen end-on from above, also read as a solid white ball.

**Fix:** `ZOffset = 0` for flat water effects and the attachment lifted a little (0.25 studs above the waterline). For a
blow or column seen from above: more see-through (transparency 0.6-0.7 at the start), fewer particles, no
`LightEmission`. Check effects from the game's real camera in Play, not from a side view.

Related: [[playtest-the-feel]].
