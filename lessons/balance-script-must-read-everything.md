# A balance script that reads the config with patterns can silently miss things

**What happened:** Airplanes, 2026-11-19. `scripts/game-length.js` plays made-up players through the real config to
say how long each world takes. Two folders with the same World 1-3 numbers gave 2h 30m and 2h 59m for World 3. Three
quiet mistakes: its pattern for the item list needed a tab before the next entry, so the **last item of the list was
never read** (the strongest item of the last boss); it didn't know planes can be **locked to a later world**, so
players bought them early; and its copy of the rebirth formula **lacked a rule added later** for the new world. The
written-down "World 3 takes 2h 58m" was wrong because of the first one.

**Fix:** corrected the three, and gave the script a report of what it actually read and did (`--stages`: time per
stage, when each target, egg and plane comes, the longest rebirth cycle, what the player has on arriving).

**Rule:** a script that copies the game's formulas or reads its config by pattern must be checked whenever the config
gains a field or a rule: print how many planes, items, eggs and bosses it read, and compare one number with the game
(a playtest throw: distance, Wins, Power). When two runs that should agree don't, find out why before using either
number. And when a world's pets or items change, re-time that world: its length can change several times over
(World 4 went from 2h 39m to 12h 47m when its pets came down to the band rule).

**Again, 2026-11-21 (Airplanes, the live folder):** the plane-lock fix above had gone into one folder's copy of the
script only, and the lock then shipped in the live game: the live folder's script still let players buy locked planes
and said World 1 took 1h 33m when it took 1h 57m. Two more quiet ones the same day: a comment put between two config
fields made the pattern skip two eggs (the script printed 39 of the cheapest egg and none of the others), and the
made-up player saved Wins for an egg from the first throw once that egg got cheap, so plane 2 came on the 6th throw
instead of the 3rd. **Rule added:** when a rule ships, teach every copy of the script in the same change; keep config
notes behind a value on its own line, not between fields; and compare the script's first minute with a hand playtest.
