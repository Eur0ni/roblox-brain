# A world volume (haze) in EEVEE turned the whole render black

**What happened:** Airplanes, 2026-11-16. For a "view from the lane with the era's hazy light", a Principled Volume
(density 0.0016) was plugged into the World's Volume input. Every EEVEE render came out pure black: sky, ground and
model. The same scene without the volume rendered fine in 0.4 s.

**Fix:** took the volume out and gave the world background the haze's colour instead (a pale sky reads as haze).

**Rule:** for preview renders in EEVEE, fake haze with the world colour (or a mist pass), never a world volume. When
a render is suddenly all black, look for a world volume first. Remove any old volume node when a script re-uses the
World, or the next scene inherits it.
