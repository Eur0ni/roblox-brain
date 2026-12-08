# Look at small animals from the player's closest zoom, and say the distance of every shot

**What happened (Tidewright Q28, 8 Dec 2026):** the dolphins (2.7 studs after scaling) looked fine in renders and in
close shots, but from the strategy camera's closest zoom (30 studs) a pod mostly showed as small dashes: they spend
most of the time under a dark evening sea, and only their leaps read. A basking shark shows only two fin tips, as a
real one does. On the evidence side, three settlement clips had been filmed at 22-24 studs and a dolphin clip at 20
(the Studio-only dev camera allows 20) and were first labelled as if seen by a player.

**Rule:**
- Check every animal from the player's closest zoom, in the game's light, before calling it visible; report it
  honestly if it is not (it is a design choice to make bigger or brighter, not a quiet fix).
- For close shots a brief asks for, use a test-only camera in the probe (bound after the game camera,
  `RenderPriority.Last + 5`, a few studs from one animal) and say so on the sheet: the game itself never moves the
  camera toward an animal.
- Put the camera distance in the file name or title of every shot (`-at-24-studs`), and say when it is closer than a
  player can zoom.
- To show scale, frame the creature with the nearest ship (midpoint focus, distance fitted to both) and also give the
  measured sizes from the models' bounding boxes.

Related: [[recordings-without-a-video-tool]], [[shared-ambient-on-the-server-clock]].
