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
