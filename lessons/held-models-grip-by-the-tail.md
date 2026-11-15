# A thick held model can't sit in the fist

**What happened:** paper planes are flat, so welding their middle (or a `Grip` point) into the
hand looks held. Three creature planes (a fish, a manta ray, a flapping machine) had their `Grip`
under the belly: the hand ended up inside the body, the wings went through the leg, and the little
companions circling them flew through the torso. Checking the welds in code said "all fine": a
weld that the client sets every frame always matches itself.

**Fix:** such planes have `HoldByTail` in the config: the end of the tail (the back of the plane's
own box, 0.25 studs in) sits in the front of the fist and the whole plane is in front of it. One
shared module decides the hold for players and for film bots. Look at it with a camera pinned next
to the hand (bind it at `RenderPriority.Last + 5`, the game's camera script fights a plain set).

**Rule:** before putting a new model in a hand, compare its box with the hand: thicker than about
half a stud, or with parts that move, means it goes in front of the fist, not through it. Measure
from the model's own box, without the extras flying round it. And look at it: numbers that the
code itself keeps true prove nothing.
