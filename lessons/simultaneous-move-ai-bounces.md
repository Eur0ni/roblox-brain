# AI for "everyone moves at once" games: greedy bots all pick the same shared target and bounce forever

**What happened:** Tidewright (turn-based, Diplomacy-like), 2026-11-26. Each AI captain scored the free islands next to
its ships and sailed to the best one. The bay is symmetric, so every free island was the best pick for two neighbours:
both moved in, tied, and neither got in. 40 AI-only matches: 125 bounces and only 4.6 captures per match.

**Fix:** (1) a free island that enemy ships can also reach scores less (`- 2 per enemy ship next to it`) and the random
part of the score grows (0-5 instead of 0-2), so neighbours often pick different islands; (2) a contested move asks for
help: an idle ship next to the target supports it, or half the time a ship with its own contested move gives it up to
support (one move at strength 2 beats two bounces at strength 1); (3) an attack on a ship with no help is usually called
off. Result: 19 captures, 12 new ships and 7 ships pushed or sunk per match, wins spread over all six seats.

**Rule:** for any game where all players act at once, test the AI with a spec that plays many whole matches with fixed
seeds and prints the counts (captures, fights, bounces, wins per seat); symmetric maps make greedy bots deadlock.
Related: `game-length-play-it-dont-guess`.
