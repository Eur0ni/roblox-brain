# Pick a camera angle from one 2x2 video, recorded with ffmpeg

**What happened:** Airplanes, 2026-11-19. Jakub wanted the flight camera to show the planes off. Four angles were added
behind a player attribute (the game kept the old one), the same PERFECT throw was filmed with each, and the four clips
were put side by side in one 17-second video, a special plane and a big one. The owners picked two in one look, and
players now choose between them in Settings.

**How:**
- The angles live in one small client module, picked by a player attribute, so the server can switch them in a
  playtest (`p:SetAttribute(...)` replicates) between throws.
- No Node or OBS on that PC: ffmpeg records the Studio game view straight from the screen:
  `ffmpeg -f gdigrab -framerate 30 -draw_mouse 0 -offset_x X -offset_y Y -video_size WxH -t 105 -i desktop ...`
  (X and Y in virtual-screen pixels; find them from a screenshot). Note the clock (`[DateTimeOffset]::Now`) when it
  starts and `DateTime.now().UnixTimestampMillis` on the server at each throw: the difference is where each clip starts.
- `xstack=inputs=4:layout=0_0|w0_0|0_h0|w0_h0` with a `drawtext` label per cell makes the grid.
- Check frames 1 s and 3 s into every clip on one sheet before sending.

**Mistakes on the way:**
- A side view from far out ran through the lane's gate pillars: keep a follow camera close to the plane's line.
- A model's bounding box counts invisible helper parts: it came out about 12 studs for a 4-stud plane and pushed the
  camera far away. Measure only parts with `Transparency < 1`.
- A long plane held by its tail filled half the screen at the same offsets: give such planes a bigger distance by a
  flag they already have (`HoldByTail`), not by their size.
- Anything on the same monitor (the terminal) can come to the front mid-recording: bring Studio to the front right
  before starting, and ask the person to leave that screen alone for the minute.
