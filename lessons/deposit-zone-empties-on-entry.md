# A deposit zone empties when you walk in, not every check while you stand there

**What happened:** Grass game, 2026-11-22 (the bag loop: cut grass, walk into a container's zone, the bag empties
for money). The server checked every 0.2 s and emptied anyone in a zone with something in their bag. A player who
kept cutting from inside the zone (it reached the field's edge, and the scissors reach 6 studs) emptied 1-4 cells
every check: the log showed dozens of tiny "bags", the per-round bag count (needed for a completion reward) went up
by one each time, and the effect and coin sound played again and again.

**Fix:** remember who was in a zone at the last check. Walking in empties the bag; standing in a zone empties only a
full bag (so cutting from inside a zone still works). Moved the containers 2 studs further out, so the zone ends just
outside the field.

**Rule:** a deposit, pickup or reward zone fires on entering it, plus on a clear condition (a full bag) while inside,
never "whenever something is there". If a count of deposits matters for a reward, decide a minimum too.
Related: `genres/simulator.md` ("Bag loops").
