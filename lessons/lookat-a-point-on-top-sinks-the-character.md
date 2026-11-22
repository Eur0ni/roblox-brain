# Turning a character towards a point right on top of it sinks it through the floor

**What happened:** Airplanes, 2026-11-22, the big test before a release. A boss fight player standing still was
knocked out the moment the walking Maestro Mantis trampled them: they sank through the arena floor (a stack of very
thin, very wide cylinder parts) and fell out. The Gorilla and the Rex never did it. Suspects that were ruled out by
measuring, one at a time: the hit's push (sideways and up only; pushing by hand moved nothing), the boss's solid
invisible Hitbox (made non-solid: still fell), the floor (present and collidable on the server and on the screen).
Logging the Humanoid's state on the client showed it: Running -> FallingDown and the character dropping with almost
zero velocity, so it was being *moved*, not pushed.

**Cause:** a client helper turned the character towards the boss every frame it stood still:
`root.CFrame = root.CFrame:Lerp(CFrame.lookAt(position, Vector3.new(target.X, position.Y, target.Z)), 0.15)`. The Mantis
tramples from right on top of the player, so the target was a hair away: `lookAt` towards (almost) the same point gives
a wild or NaN rotation, the root spun over, and the character fell through the floor. The Rex stops further away.

**Fix:** turn only on the level and skip when the target is close:
`local flat = Vector3.new(target.X - position.X, 0, target.Z - position.Z); if flat.Magnitude < 4 then return end;
local goal = CFrame.lookAt(position, position + flat)`.

**Rule:** every `CFrame.lookAt(a, b)` that runs every frame needs a guard for `b` close to `a`. When a character
"falls through the floor", log its Humanoid state and velocity on the client: near-zero velocity while dropping means
code is moving it.
