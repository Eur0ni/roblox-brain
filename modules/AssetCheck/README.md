# AssetCheck: every asset id the game uses, and whether it loads

From Snow Day Shovelers (2026-11-26), for launch day. Run one dev command in a playtest of the published (group) game
and see at a glance what still needs a real id or permission.

**Files:** `AssetCheck.luau` and `AssetCheckClient.client.luau` → `src/server/Tests/` (the client half is a LocalScript
that never runs there; the command clones it into the player's PlayerGui, where it does). Needs DevTools
(`Util/DevTools`), `Config/Monetization` from [Purchases](../Purchases/) (`PASSES`, `PRODUCTS`: `name`, `assetId`,
`price`) and a `Config/Badges` with `LIST` of `{ name, badgeId }`. A game without badges: delete the badge loop.
Start it in `init.server.luau` after DevTools: `require(script.Tests.AssetCheck).init()`.

**Run:** in a playtest, Server side: `game.ServerStorage.DevTools:Invoke("assetCheck")`.
- Returned (server): each badge, game pass and product: `no id yet`, `doesn't load`, `isn't on sale`, `costs N R$ on
  the dashboard, Config says M`, `switched off`, or `ok`, plus `N ready, M to do`.
- A few seconds later in the Output (client), and on the LocalPlayer's `AssetCheck` attribute:
  `[AssetCheck] 306 assets (image 4, mesh 302): 306 load, 0 don't, 0 to share with the group game`. Below that comes a
  `DOESN'T LOAD` line for each failure, with its name, its maker and where it's used. In a copy owned by a person it
  also prints `share with the ZAZR game` for each sound or animation a person made.

**What it finds:** images, meshes, sounds and animations on instances in Workspace, ReplicatedStorage, Lighting,
MaterialService, SoundService and the player's PlayerGui (players' avatars are skipped; held tools count), plus
"rbxassetid://" strings inside the tables that `ReplicatedStorage.Shared`'s modules return. An id that only lives in a
script's local variable, with nothing made from it yet, is invisible: export such ids from the module
(`SoundLevels.IDS = IDS`) or move them into Config.

Why it loads the way it does: `lessons/preload-text-ids-images-and-sounds-only`. Change the group name in the "share
with" text for another team.
