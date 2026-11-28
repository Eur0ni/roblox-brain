# A ray that starts inside a part never hits it: big targets need a point-blank check

**What happened:** Odyssey 9's Master Key boss (a key 8 studs across) slammed into the player, and the blaster kept
missing right when it mattered most: at 4-6 studs the shooter's head was inside the boss's bow, and `Workspace:Raycast`
does not hit a part the ray starts inside. A shut door between them (it had auto-closed) made the far shots miss too.

**Fix:** before the ray, `if distance <= <the target's radius + a little> then` count it as a hit. And keep the arena
open while the fight runs (the boss "unlocks" the door and holds it open).

**Rule:** for any big target (a boss, a vehicle, a wall-sized enemy), test the close range first: point-blank is a hit,
not a ray. When a ray test fails, check what's between the two ends (doors close on timers) before blaming the aim.
