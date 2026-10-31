# Far-away objects vanish in Atmosphere

**What happened:** a red moon made from a Neon ball 1600 studs away was swallowed by the night
Atmosphere and never showed.

**Fix:** swap the Sky's `MoonTextureId` (drawn behind the fog) for our own picture and grow it
with `MoonAngularSize`.

**Rule:** sky things go on the Sky object, not as far-away parts.
