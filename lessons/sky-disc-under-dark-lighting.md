# A planet in a dark scene's sky: an unlit picture; and backdrops outside the hull show in other cameras

**What happened:** Odyssey 9, 2026-12-06, the Europa scene (ECHO on the ice, Jupiter behind him) under the ship's dark
lighting (Brightness 0). A lit 3D Jupiter would be black there, and space lighting would light the ice too. The owner's
"placeholder Jupiter" turned out to be the Galley window's backdrop: 18 picture tiles hanging outside the hull, which
the camera under the ship saw as a giant planet. Later the disc's bottom was cut flat: the far ice gets no light, so it
reads as black sky, and the disc had sunk just below the horizon.

**Fix:** an unlit, camera-facing sheet (SurfaceGui, LightInfluence 0, north kept up) with a planet picture made for it
(phase and terminator painted in, transparent outside), about the right angular size, above the far ground. While the
scene runs, the window backdrop's SurfaceGuis are disabled (and the old ball hidden with LocalTransparencyModifier),
then given back when the cutscene ends **and** on stop/skip: the module's cleanups only ran when the next scene started.

**Rule:** window backdrops and sky props outside a room are part of every camera's world: check other cutscenes near
them. Give back anything a scene hides when it ends, not only when the next one starts. Related:
`space-lighting-for-planets`.
