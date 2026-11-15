# Far-away objects vanish in Atmosphere

**What happened:** a red moon made from a Neon ball 1600 studs away was swallowed by the night
Atmosphere and never showed.

**Fix:** swap the Sky's `MoonTextureId` (drawn behind the fog) for our own picture and grow it
with `MoonAngularSize`.

**Rule:** sky things go on the Sky object, not as far-away parts.

## A thick fog also hides a background (2026-11-15)

**What happened:** a world in thick fog (Atmosphere density 0.58, haze 2.6) got a background of
big shapes behind its boundary cliffs, 101 studs from the lane's middle. In a playtest nothing
further than about 100 studs showed at all. Tried and failed: Neon lights on the shapes (gone at
160 studs, and a blinding flat panel when made big enough to see up close) and a SurfaceGui
picture on an invisible part (fogged like everything else). "Written and pushed" had been reported
as "shows through the fog" before anyone had looked.

**Rule:** in a fog that thick, scenery only exists inside about 100 studs: put the detail near the
path, not on the horizon. A background needs a thinner fog, and that is the owners' decision.
Measure before building: stand in the lane, look sideways, and list the parts on screen with their
distance.
