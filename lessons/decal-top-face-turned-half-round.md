# A Decal on a part's Top face is turned half round from the picture file

**What happened:** Tidewright, 2026-11-29. A 1024 x 1024 "painted sea" (one pixel per stud, shallows and sand under
each of 21 islands) went on the Top face of an unrotated 1024-stud part. The six-fold ring of islands lined up, so it
looked right, but the three great ports' sand sat mirrored beside them, and painted rocks missed their 3D rocks. The
first guess (pixel column i = world x, row j = world z) was wrong.

**Fix:** paint with `x = 511.5 - i`, `z = 511.5 - j`: on an unrotated part's Top face the picture's left column is at
+X and its top row at +Z (the file turned 180 degrees). Re-upload, check again in a playtest.

**Rule:** before painting a ground map, test the orientation with something lopsided (a letter, an off-centre dot), not
a symmetric layout that hides mirroring. A ground map as one Decal on one big flat part is cheap and stays drawn on low
graphics. Seamless tiles for a Texture need every noise term to repeat exactly once per tile (stretching the noise
coordinates breaks it: blocky seams).
