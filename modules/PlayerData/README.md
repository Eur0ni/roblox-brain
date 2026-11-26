# PlayerData: saving with session locking

Saves each player's data with **ProfileStore** (by MAD Studio). Session locking means only one
server can hold a player's data at a time, so items can't be duplicated by joining two servers.
It autosaves, saves when the player leaves and when the server shuts down, kicks with a friendly
message if data can't load, and records developer product purchases safely.

## Files
- `PlayerData.luau`: the same in every game. Don't change it per game.
- `DataTemplate.luau`: this game's saved fields, store name, version and migrations. Edit this.

## Install
1. In `wally.toml` add under `[server-dependencies]`:
   `ProfileStore = "lm-loleris/profilestore@1.0.3"`, and make sure `default.project.json` maps
   `ServerPackages` to `ServerScriptService.ServerPackages` (the brain's project template does).
   Run `wally install`.
2. Copy both files to `src/server/Data/`.
3. In `src/server/init.server.luau`, start every other module first and call
   `require(script.Data.PlayerData).init()` **last**.

## Use
```lua
local PlayerData = require(script.Parent.Parent.Data.PlayerData)

PlayerData.onLoaded(function(player, data)
	player:SetAttribute("Coins", data.coins) -- show the balance to the client
end)

local data = PlayerData.get(player) -- nil while loading or after leaving: always check
if data then
	data.coins += 10
end
```
- `PlayerData.processPurchase(player, purchaseId, grantFn)` is used by `modules/Purchases`. A receipt that arrives
  while the player's data still loads (Roblox sends waiting receipts right at join; after a fast rejoin the old server
  must let go first) waits for it instead of being turned away until the next join.
- `PlayerData.track(player, profile?)`: makes a loaded profile the player's (nil forgets it). Tests use it with a
  stand-in player (`{ Parent = Players, UserId = -1, Kick = ... }`) and a profile from
  `ProfileStore.New(name, template).Mock`, so saving rules can be tested without touching real saves. Example: the
  7 cases in SnowDayShovelers `src/server/Tests/Saving.spec.luau` (receipt twice, leaving mid-purchase, receipt while
  loading, fast rejoin, another server taking over, shutdown, a pass bought during the join check).
- `PlayerData.onReleasing(fn)`: last chance to write into the data when a player leaves (no yielding).
- `PlayerData.forEach(fn)`: every loaded player, e.g. for an income tick.

## Rules
- Mirror values the client must see as Player attributes; never let the client write them.
- Saving in Studio needs a published place + "Enable Studio Access to API Services".
- Changing `STORE_NAME` wipes everyone. Add new fields to `TEMPLATE` instead.
- Shutdown needs no BindToClose of your own: ProfileStore's saves every session. A shutdown doesn't kick players with
  the "loaded on another server" message any more.
- Warnings go to the live game's Error Report: never put a player's name, UserId or a PurchaseId in one.
