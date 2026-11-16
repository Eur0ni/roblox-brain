# Pets: every egg has its own band of strength, and no band overlaps

**What happened:** Airplanes, 2026-11-16. A player with a lot of Wins didn't buy the egg of the world he was in. He
went back to a cheap egg and rolled it hundreds of times for its rare pet: "with as much Wins as he had it didn't
matter how many times he rolled". The old rule was "a new world's weakest pet is close to the last world's best", and
every egg's rare pets reached well into the next egg's range: World 1's last egg (5,000 Wins) gave +95% and +130% pets
at 11.5% and 0.5%, while World 2's first egg (40,000 Wins) gave +50% to +70%.

**The way to think about it:** to a rich player the price and the odds of a cheap egg are nothing. What an egg is
worth to them is **the best pet it can ever give**, not its average. So compare the BEST pet of every cheaper egg
with the WORST pet of the egg they should be buying.

**Rule:** every pet of a dearer egg is stronger than every pet of every cheaper egg, in the same world and in earlier
ones, paid eggs and gift pets included (a paid egg sits above its world's best free egg). Then no amount of rolling a
cheap egg replaces a dear one, and "which egg should I buy" has one answer: the dearest one you can pay for.

**The first try was not enough:** bands per WORLD (World 1 +10..80%, World 2 +85..360%, World 3 +380..1000%) closed
it between worlds, and a simulation of normal players said "no advantage". But inside a world a cheap egg's legendary
(+60% at 4%) still beat the next egg's common (+30%). A simulation of typical players doesn't find that: test the
rich player on purpose (best cheaper pet against worst dearer pet).

**How to fix an overlap without redoing the economy:** leave prices, chances and egg contents alone; pull the cheaper
egg's rare tops down and push the dearer egg's bottom up until the bands part. Check the result against the boosts the
pacing was timed with (`pacing-counts-pets`), and look at each egg's step (three average pets against the egg
before): under about +25% players who do the sums skip that egg.

**Keep it checked:** scripts that read the config (Airplanes: `scripts/pets-check.js` fails on any overlap, chances
that don't add up to 100, a pet in two eggs; `scripts/egg-progression.js` plays 1,000 players through the game and
prints every egg's step and the rich player's best roll before it). In a playtest, roll each egg 20,000 times with a
dev command and compare the shares with the set chances.
