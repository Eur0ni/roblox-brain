# Playtest how it plays, not only that it works

**What happened:** in Airplanes (2026-11-12) five new boss attacks were reported done after a test that only checked
the logic: hits landed, the pull pulled, the valves turned. The owner played them. One was far too fast (about 1 s to
cross a 21-stud square). One "made no sense": two bars spinning on the floor did not read as clock hands. The gears
spawned inside a pillar and rolled through the boss, and the floor flickered.

**Fix:** each attack was watched from the player's own camera and from above. The timings were checked against how far
a player can run (16 studs a second, plus about half a second to react). The theme was made obvious on screen (the
clock got a face, marks and shaped hands).

**Rule:** before calling a gameplay feature done, watch it as a player. Is there time to react? Does it read as what
it's meant to be? Does anything spawn inside or pass through something? Say what was checked: "it runs" is not "it
plays well".
