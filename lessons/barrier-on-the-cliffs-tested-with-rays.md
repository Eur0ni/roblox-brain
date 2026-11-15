# A barrier round the map: on top of the cliffs, cut into lengths, tested with rays

**What happened:** testers got out of the playfield and the owner asked for a barrier with no
gaps. The map already ended in cliffs too high to jump (13 studs), so the hole was above them: a
prop to stand on, a fast jump, a knock.

**Fix:** a builder module puts a tall invisible wall on top of every edge cliff (characters only:
`CanCollide` on, `CanQuery` and `CanTouch` off, so clicks, cameras and touch events ignore it) and
a low visible kerb under it. It starts at the cliff top, so nobody on the ground ever touches it.
Two traps:
- **A part can't be longer than 2,048 studs.** A lane was 2,416 long: the wall is cut into lengths
  that overlap by a stud. One long part would have been clamped and left a gap at one end.
- **"No gaps" is a claim to test, not to read off the code.** Two ray tests from several points
  inside each world, all round: (1) against the walls only, every ray must hit one (the ring is
  closed); (2) at a height under the cliff tops, something solid must stand before the wall's line
  (nobody can walk under it). Switch `CanQuery` on for the test and off again.

**Rule:** build edges from the same numbers as the cliffs they stand on (ask the module that
builds the cliffs for its bounds), cut anything long, and prove a barrier with rays.
