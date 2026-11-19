# A moving attack must check everything it passed since the last check

**What happened:** Airplanes, 2026-11-19. The Chrono Rex's Tail Sweep did no damage to a player standing in it. The
server tested, 20 times a second, whether the player was within the tail's width of where the tail was at that
moment. The tail turns 200 degrees in 1.8 s: 40 studs out it moves about 5 studs between two checks, but the strip
that hurts was 4 studs wide, so it stepped right over anyone not close to the boss (20 studs: hit; 40, 60, 70: no
hit). A sweeping laser had the same bug 95+ studs out. Nobody noticed in tests done near the boss.

**Fix:** remember where the thing was at the last check and test the whole piece it moved through since: for a
sweep, "is the player's angle between the last angle and this one (plus the strip's half width)"; for a growing ring,
"between the last radius and this one"; for a ball, the line it flew (which the cannonballs already did).

**How to test it:** the boss told to do one attack at a time; a client script listens to the attack's remote and
puts the character at a spot worked out from the attack's own numbers (the middle, just inside each edge, just
outside each edge, far away); the server reads the health before and after. For jump tests use
`humanoid:ChangeState(Enum.HumanoidStateType.Jumping)` on the client: `humanoid.Jump = true` is overwritten by the
player's control script every frame. The server sees a jump about 0.1 s late, so a test jump only 0.2 s before the
hit is "too late" and proves nothing: jump 0.45 s before.

**Rule:** anything that moves faster than its own width per server check needs a swept test. Test every attack at
its far edge as well as near the boss, inside and just outside the warned area. Related: `playtest-the-feel`.
