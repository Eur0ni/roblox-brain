# Pay that comes over time must stop when the stat is reset

**What happened:** in Airplanes a flight pays Power every second, at a rate fixed when the plane
was thrown. A player threw at max level, rebirthed while the plane was in the air (Power back to
0), and the rest of the flight paid into the fresh rebirth: a free head start, every rebirth.

**Fix:** whoever sets Power back to 0 says so in one place (`Stats.powerReset(player)`), and the
flight loop listens: that plane stops paying Power. It still lands and pays its Wins, because Wins
are kept through a rebirth. The landing text leaves the Power out, so nothing on screen lies.

**Rule:** anything paid later or bit by bit (a flight, a timer, a queue) was priced with the old
numbers. When a reset happens (rebirth, prestige, wipe), cancel what is still on its way. Blocking
the reset while something is in the air is the wrong fix when the game can throw for the player
(Auto Throw): they could never rebirth.
