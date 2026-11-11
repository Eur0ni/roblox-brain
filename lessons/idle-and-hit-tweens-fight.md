# An idle loop and a hit tween on the same value fight

**What happened:** Airplanes' target effects (2026-11-11) swayed a lantern with a looping tween on its `rz` value and
knocked it back on a hit with another tween on the same `rz`. Both tweens write the value every frame, so the hit
jittered and the sway jumped when it ended.

**Fix:** give each moving piece separate channels: the idle loop uses `rz` and `oz`, hits use `rx`. Where a piece
needs both (a dragon's wings shift on `rz`, fold on `ry` and `oz`), pick channels the loop never touches. For a small
random twitch (a gauge needle), skip it while a hit's swing is still settling (`os.clock() - lastHit > 2.5`).

**Rule:** one tween per value at a time. Plan each piece's channels before writing its idle and hit motion.
