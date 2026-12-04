# Scenery that is wrong in one state: stow it, don't delete it

**What happened:** Odyssey 9 Galley (2026-12-04). After the crash, Europa's lit ice plain outside showed through the
Galley window whenever the eye rose above the sill, cutting the approved Jupiter view. The owner wanted the ice kept
for later scenes.

**Fix:** move the model into `ServerStorage.StowedScenery` when the state starts (after the Incident) and back when a
later state needs it, with one module for both. The client stops rendering it, nothing is lost, and tests can check it.
The backdrop then needed one more tile row underneath (same camera, lens shifted one tile) so a steep look down ends in
stars, not a straight cut.

**Rule:** for "remove this view" requests, prefer visibility management per game state over deleting scenery. Prove it
with first-person before/after screenshots from the exact eye heights (standing, bench, counter).
