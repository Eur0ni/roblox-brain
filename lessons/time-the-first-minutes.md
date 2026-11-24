# Time a new player's first minutes with a server log and a scripted player

**What happened:** Grass game, 2026-11-22. The brief set pacing targets (first full bag in 20-30 s, first upgrade
within 1-2 minutes, something new every minute) and wanted the times written down. Guessing from the config would
have missed how fast the shared field runs out.

**How:**
1. The server keeps a pacing log per player: seconds since joining for each event, and prints the first of each kind
   ("first full bag at 16.4 s"). A dev command `resetPlayer` makes anyone fresh again and restarts the clock; another,
   `pacing`, returns the log.
2. In Studio (Server & Clients, two players, no bots), a script on each player's Client side holds the cut button
   (`user_mouse_input` `mouseButtonDown`, with an x and y) and walks with `Humanoid:MoveTo`: one player mows rows, the
   other wanders to random spots like a newcomer. When the bag is full it walks to the nearest container; when money
   is enough it walks to the shop and buys the cheapest upgrade through the real remote, so the server's range
   check applies.
3. `resetPlayer` for both at once, run 4 minutes, read `pacing`.

**Result:** first full bag 16-17 s, first money 19-20 s, first upgrade 47-50 s, a bigger bag 1:46-2:16. Scripted
players never stop or look around, so they are a best case: a real newcomer was estimated at about 70% of that rate.

**Rule:** build the pacing log and a fresh-player reset with the first economy, measure with scripted players on a
shared map, write down both the measured and the estimated human numbers, and get one real new player to confirm
before tuning prices. Related: `mcp-calls-run-one-at-a-time`, `test-as-a-new-player-not-an-owner`.

**Tools (2026-11-24):** for "when can a new player afford each tool", the script buys each tool the moment the money
is enough, and the time is read from the log's "(money n)" when it first reached the price (the walk to the stall
added 5-40 s). The wheel's luck moved the tractor by minutes: one Purple Field right after the lawn mower paid 70% of
it. Make the random pick follow its own average order for the run (a `nextField` from a server loop at each new
round) and say how much luck is still in the numbers. A Client-side script must move with `Humanoid:Move`, not MoveTo,
if the game reacts to walking (`moveto-leaves-movedirection-zero`).
