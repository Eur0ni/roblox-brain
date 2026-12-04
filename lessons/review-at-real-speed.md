# "The walk animation doesn't play": the review walk was 0.4 seconds long

**What happened:** in Odyssey 9 (4 Dec 2026), the owner's review said ANVIL's carbine "move" pose was never shown.
The pose worked. The review command walked him 5 studs at the rig's default WalkSpeed (about 13.6 studs/s), so the
walk lasted 0.4 s, and in the earlier try he walked into a wall.

**Fix:** the review command uses the companion's real speeds from the game's config (walk 11, hurry 14), checks the
room with a Spherecast and walks 9 studs out and back twice. It logs each pose change with the speed
("2.6 hold+move (11.0 studs/s)"), so the log proves the pose plays while he walks. A second command makes him
follow you like the real companion.

**Rule:** a review or demo command uses the game's real numbers (speed, distances, timing), not the rig's defaults,
and lasts long enough to see (several seconds per state). Log what played, with times, so "it didn't show" can be
told apart from "it isn't there". Record it from the player's view.
