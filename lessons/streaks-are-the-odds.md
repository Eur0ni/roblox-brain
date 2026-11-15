# "We keep getting the same item": roll it 1,000 times before changing the roll

**What happened:** playtesters got the same boss item several times in a row and it looked like
a broken random roll (a seed, a cache). The roll was right: three items at 60 / 30 / 10%.

**The numbers:** with a 60% item, the same item three times in a row happens about once in five
tries (0.6³ + 0.3³ + 0.1³ = 24%). In 1,000 simulated boxes the shares came out 59.6 / 29.7 /
10.7% and the longest run of one item was 10.

**Fix:** a dev command that opens a box many times without giving anything and prints each item's
share next to the chance it is set to, plus the longest run (`rollBossDrop`, like `rollEgg`).

**Rule:** every random reward gets a "roll it N times" dev command. When someone says the odds
feel wrong, run it and show the shares before touching the code. If the streaks themselves are
the complaint, that is a design choice (for example: never the same item twice in a row), not a
bug fix: ask before changing the odds.
