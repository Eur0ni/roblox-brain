# A tool's "tiles per swing" is only true if a walking player meets that many tiles

**What happened:** Snow Day Shovelers, 2026-11-25. The Snow Blower was set to 3 tiles every 0.25 s ("12 a second")
and a config test passed. Measured in the game, walking down fresh snow: 2 a swing, 8.7 a second. A simulation of the
dig (tiles whose middle is within `reach` of a spot one tile ahead, nearest first) showed the same for every tool but
the spoon: the Wide Pusher dug 6 of 8 when the player wasn't in the exact middle, the Snow Shovel sometimes 2 of 4.
At 16 studs a second a player moves `16 x swingEvery` studs between swings, and only the crescent of new tiles in the
reach circle is still snowy.

**Fix:** a 40-line Node simulation (walk at many sideways positions and starting offsets, smallest reach where every
swing after the first two gets the full count) gave the reach: Beach Spade 4 → 4.5, Snow Shovel 5 → 6.5, Wide Pusher
7 → 9, Snow Blower 8. In the game afterwards: 8 of 8 and 3 of 3 every swing. A spec now walks every tool down a real
street with the real `SnowGrid.scoop`, off the middle too.

**Later tools (same day):** the same simulation picked the Cocoa Cannon's cone (32 studs long, 35 degrees each side,
one shot a second: 25 tiles every shot) and showed the Toy Plow Truck's 60 tiles a second only works at a driving
speed of 28 with a 24-stud plow; walking speed could never meet 60 new tiles.

**Rule:** for any "amount per action" that depends on where the player is (tiles, ore, grass), test it the way a
player does it (moving, off-centre, at real speed), not only the config numbers. Simulate offline to choose the
numbers, then confirm in the game. Related: `hold-actions-server-paced`, `time-the-first-minutes`.
