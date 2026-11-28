# Judge a map's look from the game's own camera, at its real distance

**What happened:** Tidewright, 2026-11-28. The Phase 3 harbor prototype looked great in a close three-quarter view at
dusk. From the game's strategy camera (600 studs away, 52 degrees down, field of view 50) the island was a few dozen
pixels on a black sea: dark turf on dark cliffs, almost invisible. The real bay had the same problem at ClockTime 17.7.

**How it was checked:** a camera preset that copies the game camera's numbers exactly, then the same models under five
lights (dusk 17:45, blue hour, golden 17:20, moonlit, afternoon 16:35), one picture each up close and from the game
camera, on one sheet. Only golden and afternoon read from the game camera; dusk, blue hour and moonlit stayed dark,
however the ambient light was raised (with the sun on the horizon, very little lights a scene from above).

**Fix that worked:** something light on the top of each island: a pale stone rim along the cliff edge gave the island
an outline from the game camera (up close it reads as a stone lip), plus an owner-coloured banner that faces the
camera. +96 triangles.

**Traps:**
- After a light change or a rebuild, Studio's screenshot can show the sea as an orange smear for several seconds (the
  reflection updating): wait 3-8 s before capturing, and compare pictures taken the same way.
- The sky is never seen from a camera looking 52 degrees down, so a sky picture changes nothing up there: the sea's
  colour and reflectance do.

**Rule:** for any art or light change, look from the game's own camera at its default zoom (copy its numbers into a
preset) before judging it. Up-close beauty shots come second. Related: `clocktime-dusk-goes-black`,
`far-objects-in-fog`, `preview-light-saved-on-lighting`.
