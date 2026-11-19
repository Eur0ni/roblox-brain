# How long is the game? Play it with made-up players, don't guess a multiplier

**What happened:** Airplanes, 2026-11-16. The timing script gave pets and items as one guessed multiplier per world
("x6 to x11 in World 3") and said the game takes 7h 51m. Jakub asked for "natural progression of pets, items,
rebirths, planes, and 5 percent friend bonus". A second script that plays made-up players through the real numbers
said **5h 47m**. The guess was about half of what players really wear, and it was wrong in a way nobody had looked
at: **boss items alone were x3 to x4 Power** from the first world on, more than the pets everyone had been tuning.
Without bosses the same player needs 12h 40m.

**Rule:** when someone asks "how long does the game take", simulate what a player does, with the game's real tables:
- buy the best plane they can pay for; rebirth when the button lights up;
- buy eggs with a share of the currency and **roll them by their real chances**; wear the best three;
- meet the timed events on their real clock (a boss every 15 minutes, a box for a win, its real drop table; time
  rewards; the wheel);
- the small permanent bonuses (one friend in the server).
Run a few hundred players of three kinds (typical, good, casual) and give the middle and the fastest/slowest 10%.

**Check the copy:** the new script has its own copy of the throw, level and rebirth formulas. Give it a switch that
feeds it the old script's guess (`--check "1.2-2.4,3-5.9,6-11"`): it must print the old script's times to the
minute. Ours did, with pets and without. Only then believe the new numbers.

**Say the guesses out loud:** what is still assumed (share of currency spent on eggs, how long a boss fight takes away
from playing, how often it is won, session length) goes in the report and is an option on the command line.

**Careful with the check case:** the "no pets, no items" run printed 53 hours and the owner read it as the game's
length. Label a test run as a test run, or don't show it.

**A side effect worth knowing:** splitting currency between eggs and planes from second 0 pushed "plane 2" from 20 s
to 55 s. A new player buys planes first; eggs only get a share once an egg is within reach (or the tutorial sends them
there).

**When a rule changes who gets what, change the sim too** (2026-11-19): when each world got its own boss, the sim still
gave every player every boss in turn, so World 1 players "won" World 3's best item. Fixed, it showed that the new rule
had made World 1 about 34 minutes slower (1h 36m to 2h 10m), which nobody had noticed. After any change to where rewards
come from (bosses, eggs, events), re-run the sim the same day.

Script: `Airplanes/scripts/game-length.js`. Related: `pacing-counts-pets`, `pets-one-band-per-world`.
