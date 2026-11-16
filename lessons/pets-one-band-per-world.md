# Pets: one band of strength per world, and the bands never overlap

**What happened:** Airplanes, 2026-11-16. Players went back to an earlier world, bought its cheap eggs and got better
pets than the world they were in. The old rule was "a new world's weakest pet is close to the last world's best",
and each egg's rare pets reached well into the next world's range: World 1's last egg (5,000 Wins) gave +95% and
+130% pets at 11.5% and 0.5%, while World 2's first egg (40,000 Wins) gave +50% to +70%. World 2's last egg (1.3M)
matched World 3's first (21M).

**Rule:** every pet of world N+1 is stronger than every pet of world N, paid eggs and gift pets included. Then no
earlier egg can ever give a pet as strong as the world you're in, whatever its odds, and "which egg should I buy" has
one answer: the dearest one in your world. Inside a world, eggs may overlap (a cheap egg's rare ≈ the next egg's
common), as long as the cheap egg isn't a cheaper way to that strength: price ÷ chance of a pet at least as strong as
the next egg's common pet must not be under the next egg's price.

**How to fix an overlap without redoing the economy:** leave prices, chances and egg contents alone; pull the earlier
world's rare tops down and push the later world's bottom up until the bands part. Check the result against the boosts
the pacing was timed with (`pacing-counts-pets`): three of a world's common pets should sit near the low end of that
world's assumed boost.

**Keep it checked:** a small script that reads the config and fails on an overlap (Airplanes: `scripts/pets-check.js`:
bands per world, chances add up to 100, no pet in two eggs, the paid egg about 1.3x the best free egg). Run it
whenever a pet or a world is added.
