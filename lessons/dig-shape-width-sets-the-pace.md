# A digging tool's width sets its pace while walking: size its shape by simulating the walk

**What happened:** Snow Day Shovelers, 2026-11-30. A Robux tool, the Toasty Torch, had to dig like the Wide Pusher
(8 tiles every 0.5 s) but "in a long thin line". The game's test `every tool digs its full tiles per swing while
walking` walks a player at 16 studs/s down the street and checks each swing still finds that many snowy tiles. A narrow
cone (24 studs, 15 degrees each side) found only 4-6 of 8: walking moves the player 2 tiles per swing, so a tool can only
keep digging `tiles per swing / tiles moved per swing` tiles of width. 8 / 2 = a swath at least 4 tiles wide, whatever
the shape looks like.

**Fix:** a 40-line Node copy of the scoop (the same tile centres, radius and cone test, nearest first) tried shapes in
seconds instead of a Studio rebuild per guess: 28 studs and 22 degrees each side is about the narrowest that holds 8;
the Dragon Melter (the Snow Blower's 5 tiles every 0.25 s) as a wide fan: 12 studs, 70 degrees. Then the real test,
extended to the Robux tools, passed in Studio. The look of a "line" is the effect's job (Jakub's warm stream), not the
dig's.

**Also: paid tools that never beat the free ladder.** Keep Robux tools outside the coin list (their own list and a
pass each, so the bought-in-order save number doesn't change), give each a `like = "<coin tool>"`, and test that its
tiles per second are at most that tool's and its day is not earlier (the Dragon Melter waits for the Snow Blower's
8 Dec). A test keeps a later tweak from making a pass pay-to-win.

**Rule:** tiles per second while walking = swath width x walking speed. Pick a dig shape by simulating the walking test
first; a "thin" tool can't out-dig its width.
