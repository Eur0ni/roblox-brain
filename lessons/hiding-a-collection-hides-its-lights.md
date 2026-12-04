# Hiding a prototype's collection in a render script also hides its lamps

**What happened:** Odyssey 9 vents kit (2026-12-04). The production script hid every object in the prototype's
"After" collection (the originals, so only the baked copies render). That collection also held the amber bulkhead
lamps that lit the duct. The baked kit rendered nearly black and colourless, and it looked like a material problem.

**Fix:** skip LIGHT objects when hiding sources (an opt-in `keep_lights` per prop). Interiors are lit by their own
lamps, as in the game.

**Rule:** when a bake "looks wrong" after a scene change, compare the light list before and after first.
