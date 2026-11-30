# A builder's "fits" check is not a look: rays test collision shapes, and old spots can be outside the room

**What happened:** Odyssey 9, 2026-11-30. A builder put a keypad on every coded door and checked each mount with
rays: four corners on a surface, nothing poking through. All eight said "ok". Looking at them found three wrong:

1. **A mesh's collision shape is not its picture.** Rays and `GetPartsInPart` test a MeshPart's simplified collision
   shape (a few convex blocks at the default fidelity). The corridor kit's end frame reaches 1.2 studs into the next
   room and covered the wall strip the keypad sat on; the rays went straight through that part of the mesh and
   reported a clean wall. The same rays also said a keypad that sits cleanly on a kit jamb was "inside" it (the blocks
   fill the mesh's recesses). Switching the mesh to `PreciseConvexDecomposition` for the check hung Studio for over
   two minutes on a big kit piece and dropped the MCP call: don't.
2. **A spot the old builder made was outside the room.** The armory door is as wide as its corridor, and the old flat
   keypad's spot was "door width / 2 + 1.2" to the side: behind the corridor's wall, in the void. Nobody noticed for
   the whole project, because the old keypad opened from the door's prompt and nobody had to see it.
3. **A spot can be too small for the new thing.** A 0.9-wide keypad on a 0.6-wide jamb column hung over both edges
   (this one the corner rays did catch).

**Fix:** keep the ray check (it is exact for plain Parts and catches overhang), but give the builder a table of
hand-placed mounts for the spots that fail, and then look at every placement from the player's eye height: in a
playtest, teleport, turn the camera to it, one capture each. In Edit mode the capture tool takes a camera position
and a look-at point; the white lines with ticks in those pictures are Studio's weld markers, not the game.

**Rule:** "the builder says ok" covers Parts, not meshes and not whether a player can see the thing. When a prop
moves from "opened by a prompt" to "something you look at and touch", look at every instance once. A room that is
black by design (a flashlight drill) can't be photographed even with a test light: say so in the report.
Related: [overlap-checks-skip-decorations](overlap-checks-skip-decorations.md),
[collision-fidelity-only-in-studio](collision-fidelity-only-in-studio.md).
