# A picture of a short effect: draw one moment of it in Edit mode

**What happened:** on 2026-11-17 (Airplanes, Rome's fountain arches over the lane) the effect had to be seen, not only
counted. In the playtest every way of holding the camera failed: after each `execute_luau` call the MCP itself puts the
camera type back (the Output says "The execute_luau changed camera type. Resetting from ... back to ..."), the game's
camera scripts fight a `BindToRenderStep` hold, and `screen_capture` showed an empty sky, then a night sky with the map a
dot on the horizon. Three tries, three useless pictures.

**What worked, first time:** stop the playtest. In Edit mode, draw one moment of the effect as plain anchored parts in a
temporary Folder, with exactly the effect's own math (here: the drops along each arc, `from:Lerp(to, s) + up * 4 * h * s
* (1 - s)`, from the real props' attachments), take `screen_capture` with `camera_position` and `look_at_position` (they
work in Edit mode), then destroy the Folder (don't save the place with it). It showed at once that the arches read as
dotted lines, so the drops got bigger.

**When to use it:** any effect whose shape matters (arcs, rings, trails laid in the world) and lasts a few seconds.
Check the timing and the counts in the playtest from code (count the parts every 0.1 s), and the look in Edit mode.
For an effect that follows a moving plane, the old way still applies (`watching-effects-in-a-playtest`).
