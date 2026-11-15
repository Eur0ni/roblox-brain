# Leaderboards

Boards of "the most X anyone has ever had", the same in every server (OrderedDataStores), with the players in this
server mixed in live. From Airplanes (2026-11-15): Most Power, Most Rebirths, Most Wins.

**Status: Airplanes' own files, not made general yet.** They ran in Studio playtests (boards, rows, your own row in
green, a "YOU" line). **The stores were never tested across servers** (DataStores are off in Studio): the first game
that ships this should test it with two accounts and fix anything here.

## What's in it
- `Leaderboards.luau` (server): the stores (a logarithm for numbers that pass 9e18, `UpdateAsync` + `math.max`),
  writing every `Save` seconds and on leaving, reading the top `Rows` every `Refresh` seconds, the rows sent to
  clients as JSON in `ReplicatedStorage.Leaderboards.<board Id>`, the boards built from bricks, dev commands
  `topRefresh` and `topFake [n]`.
- `LeaderboardsView.luau` (client): draws the rows on every board face (tag `LeaderboardFace`, attribute `Board`).

## Install
1. Copy `Leaderboards.luau` to `src/server/` and `LeaderboardsView.luau` to `src/client/`; call both `init()`s.
2. It needs from the game: `GameConfig.Leaderboards` (below), `GameConfig.Worlds` (an `Origin` each),
   `GameConfig.Lane.GroundY`, `World/Brick`, `Config/Owners` (UserIds kept off the boards), `Data/PlayerData`
   (`forEach`, `onLoaded`, `onReleasing`), `Util/DevTools`, `Format.number`, `Icons`. Swap these for the new
   game's own modules; a game with one world builds the boards once.
3. The client reads the player's own number from attributes (`Power`, `Wins`, `Rebirths`): change `ATTRIBUTES`.

```lua
GameConfig.Leaderboards = {
	Rows = 10, Refresh = 120, Save = 120, HideOwners = true,
	Spot = Vector3.new(-32, 0, 21), Step = Vector3.new(-24, 0, 0), Faces = Vector3.new(0, 0, 110),
	Boards = {
		{ Id = "power", Title = "MOST POWER", Field = "power", Icon = "Power", Color = Color3.fromRGB(255, 196, 40), Log = true },
	},
}
```

A board's `Id` is part of its store's name: never rename one. Lesson: `lessons/ordered-datastore-big-numbers.md`.
