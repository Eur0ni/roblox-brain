# Making a world shorter: its prices and unlocks were built for the old length

**What happened:** Airplanes, 2026-11-21. The owner wanted World 1 to take 25 minutes instead of 2 hours. Lowering the
Power its stages need did that, but everything else in the world was still tuned for 2 hours: the world now paid about
3,500 Wins instead of 68,000 (stage Wins double per stage, so most Wins came from the long last stages), so the last
plane arrived 20 seconds before the end and the best egg was out of reach; the 5th target needed 10 rebirths and the
world now ended at 6. The owner asked "are you sure the pets, items and planes are optimized?" and they weren't.

**Fix:** measured the world's income minute by minute with the length script, then set every price to about 2 minutes
of income at the moment the thing should arrive (planes one every 2 to 4 minutes, each egg its own window), moved the
target unlocks inside the rebirths the world really has, and checked the next world still takes as long as before.
The rebirth thresholds were moved only to values the rebirth table already had, so no player's bonus changed.

**Rule:** a world's length, income, prices and unlocks are one system. When one moves, print a timeline (when each
stage, plane, egg, target and boss box arrives) and fix what falls off the end or bunches up, in the same change.
A good check: the whole shop of a world costs about what the world pays. And tell the owner what the next world's
start looks like after it.
