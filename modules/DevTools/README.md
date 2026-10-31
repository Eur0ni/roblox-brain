# DevTools: test commands for playtests

A Studio-only `ServerStorage.DevTools` BindableFunction. The Studio MCP (and the command bar
during a playtest, on the Server side) calls it to give currency, skip time or fake purchases,
so every system can be tested without grinding. Live servers never get it.

## Install
Copy `DevTools.luau` to `src/server/Util/`. It needs `modules/PlayerData` at
`src/server/Data/PlayerData`. In `init.server.luau` call `require(script.Util.DevTools).init()`
(before `PlayerData.init()`).

## Use
In any server module:
```lua
local DevTools = require(script.Parent.Parent.Util.DevTools)
DevTools.register("addCoins", function(player, amount)
	Wallet.add(player, tonumber(amount) or 0)
	return true
end)
```
From the MCP, in a running playtest (server side):
```lua
local p = game.Players:GetPlayers()[1]
return game.ServerStorage.DevTools:Invoke("addCoins", p, 5000)
```
Built in: `help`, `getData`, `setField`, `firstPlayer`. If the player argument is nil, the first
player is used. Write the game's commands into its CLAUDE.md so later sessions know them.

## Good commands to add per game
Currency, unlock everything up to an item, set rebirths, jump the day/night clock, spawn an NPC
or event now, pretend the player was away for N seconds, own a pass, fake a product receipt.
