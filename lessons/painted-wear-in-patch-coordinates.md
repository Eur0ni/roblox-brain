# Paint wear in patch coordinates, not in the wood grain's

**What happened (Tidewright, 2026-12-05):** painted figurehead carvings got a "worn to the wood" mask from a noise
texture. Fed with the wood grain's coordinates (stretched hard along the grain), the mask broke into thousands of
tiny specks. A second try, with warm wood in round patches on blue-grey paint, read as rust blotches.

**Fix:** drive the wear mask from its own coordinates, only mildly stretched along the grain (scale about 4,
stretch 0.6), plus the edge/cavity term so worn spots favour the high edges. Show pale grey weathered oak in the
worn streaks, not warm fresh wood, when the paint is cool.

**Rule:** a mask's look comes from its coordinates. Grain coordinates are for grain only; wear, dirt and chips get
their own, and look at a close render before baking. Code: `Tidewright/art/production/tools/matlib.py`
(`painted_carving`).
