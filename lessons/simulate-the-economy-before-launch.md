# Simulate the economy before launch: savings pile up between drops, and flat rewards cap the paid lead

**What happened:** Snow Day Shovelers, 2026-11-25. A pacing simulator (`src/server/Tests/EconomySim.luau`, dev command
`simEconomy`, 0.07 s a run) played the rules from Config for 9 imaginary players (15/30/90 minutes a day; free, a 2x
pass, the pass + a 2x boost product) through the 40-day season. The first run missed 5 of 13 targets:
- **Every player bought every new tool the day it came out.** With nothing to buy between content drops, coins pile
  up, so a tool priced against a few days of income is already paid for when it arrives. To make a regular free
  player wait 1-3 days, a drop's price has to be about the savings at release plus two days of income (here 5-7
  days of income: 260,000 instead of 10,000 for the 8 Dec tool).
- **A new tool was a downgrade:** the 10,000-coin Snow Blower dug 12 tiles a second, the 2,500 Wide Pusher 16. Nobody
  had put the tools' per-second rates side by side.
- **The pass + boost earned 2.84x a free player**, because every coin came from selling snow, which both multiply.
  Making the street-finish bonus (flat, not multiplied) 6x bigger brought the worst case to 2.2x without touching
  the products, and it rewards finishing streets together. Shortening the boost (15 to 5 minutes) also worked, but
  changes what the player paid for.

**How the tuning went:** `EconomySim.run(configs)` takes the Config tables, so from the Studio MCP, in Edit mode, a
script requires a Clone of the module and passes changed copies. No file edits, no rebuild per try. Prices were
searched one item at a time in date order (a coarse x1.3 scan, then bisection, then rounded) with later items priced
out of reach. Watch for interplay: with "buy the cheaper item first", a same-day backpack always goes before the tool,
so tune them as a pair. Each search call yields (`task.wait()`) between runs and stays short: a long call without
yields dropped the MCP connection. A spec runs the simulator and fails if a target is missed, so a later Config
change can't quietly break the pacing.

**Then the streets were too quick (same day):** from the Wide Pusher on, a street cleared in a minute alone and in
seconds with 6 players; the design wanted a session. Without bigger maps: a tile's depth counts digs (one dig = one
level = 1 snow), each street has a depth sized so one player with that street's tool needs ~17 minutes, later snow
sells for more (a per-street value), and each extra player on a street adds 1/7 more snow (6 players dig 1.71x, so
they take about a third of the time, not a sixth; players arriving mid-round top up the snow still lying). Finish
bonuses had to grow to about the street's snow coins, or snow became 92% of income and passes 4.5x. Two things the
simulator showed: a 15-minute player alone can't finish a 17-minute street (so read the paid target "with friends",
the way the game is played, and show "alone" next to it), and depth follows the time target, so it isn't strictly
rising (a big early map needs fewer digs a tile).

**Rule:** before launch, simulate the whole season per player type from Config and read three things: when each
player can buy each item, whether every tier beats the one before per second, and paid against free coins. Put a share
of the income in rewards that passes don't multiply. Write the assumptions next to the table (dig efficiency, solo
play, session times): it's a model, not a measurement.
