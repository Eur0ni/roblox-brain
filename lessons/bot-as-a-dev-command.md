# A scripted new player as a dev command: the brain on the server, the legs cloned into PlayerGui

**What happened:** Snow Day Shovelers, 2026-11-26. "A fake new player that plays the first 15 minutes like a real one."
Pasting a pilot script into the MCP each time (`time-the-first-minutes`) can't see the server's snow grid. On the client,
the sell zones and the shop may not have streamed in yet. So the bot lives in the repo and starts with one dev command:
`firstSession [minutes] [seed]`.

**How:**
- **Brain (server module):** knows the world (each tile's snow from the grid, the truck zones, the shop) and decides
  what a person would do next. It talks to the legs only through player attributes: `BotGoal` (a Vector3), `BotSwing`,
  `BotBuy` ("<id>#<n>", so the same item again still fires a change).
- **Legs (a LocalScript kept in `src/server/Tests/`):** there it never runs. The command clones it into the player's
  `PlayerGui`, where it does run. It walks with `Humanoid:Move` from a render step after Roblox's controls and fires
  the game's real remotes, so every server check still applies. It removes itself when `BotRunning` goes false.
- **Like a person:** 2-4 s of looking before the first press, about 1 s to react, a few seconds' pause about once a
  minute, a seeded Random. The report gives the bot's times and "a person" = bot / 0.7.
- The pacing log needs a restart hook (`Tutorial.restart`: clock, log, new-player spawn). The command refuses to run
  unless the save and the snow are fresh (start a new playtest), instead of trying to reset everything.

**What it found:** first sale on target (a person ~27 s), but the first upgrade at 150 coins came at ~3:15 for a person
against a target of ~60 s. **Priced at 2 starting bags (50)** it came at ~1:02. A street meant to take 3 minutes took
a person ~5, because the economy sim had no walks to the truck.

**Rule:** keep a test bot in the repo behind a dev command, with its brain where the knowledge is and its input on the
client through the real remotes. The same clone-into-PlayerGui trick gives any dev tool a client half (`modules/AssetCheck`).
Related: `time-the-first-minutes`, `moveto-leaves-movedirection-zero`, `test-as-a-new-player-not-an-owner`.
