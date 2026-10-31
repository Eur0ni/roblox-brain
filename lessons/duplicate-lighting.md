# The Baseplate template doubles the lighting

**What happened:** Lighting had two Atmospheres and two Blooms (the project's from
`default.project.json` plus the Baseplate template's), so the look was too foggy and bright.
Some parts also had several lights of the same kind stacked.

**Fix:** a cleanup that keeps one of each effect (the project's copy wins) and removes stacked
lights on one part, run by the world builder and on server start.

**Rule:** after building in a new Baseplate, check that Lighting has one of each effect.
