# A follower NPC freezes when you stand on furniture: path to the floor next to you

**What happened:** Odyssey 9's Commander (a companion that follows you) was once seen standing still for ~12 s after a
run reset. A timed repro (reset, hold the player somewhere, measure until he moves) showed he reacted in 1.5 s on open
floor, but **never** when the player stood on the Galley bench: `PathfindingService` answers `NoPath` when the goal is
on top of something the agent can't stand on (a bench, bed, table, crate), and his code only had a fallback for a
closed keypad door. Kids stand on furniture all the time. (2026-11-28)

**Fix:** when the path to the player fails, try four spots on the floor around them (4 studs out, 2 down) before the
door logic, and take the first that has a path. Bench: next to you in 5.7 s; table: 7.9 s. **Only spots with a clear
line from the player** (a raycast from them to the spot, characters excluded): 4 studs out can be the far side of a
wall or a shut door, and then he stood outside instead of opening the door or waiting at it. The enemy (the Kie) got
the same fallback, or furniture becomes a safe spot.

**Rule:** a follower's "no path" has more causes than doors: test with the player on every kind of furniture, and in a
repro hold the player on open floor first (my first test stood them on the bench by accident and looked like a much
bigger bug). Related: [story-parts-with-dev-jumps](story-parts-with-dev-jumps.md).
