# Remotes: all RemoteEvents in one place

Creates every RemoteEvent in one `ReplicatedStorage.Remotes` folder, from one list, and fetches
them by name (a typo errors right away instead of hanging).

## Install
Copy `Remotes.luau` to `src/shared/Remotes.luau`. In `init.server.luau` call
`require(ReplicatedStorage.Shared.Remotes).init()` first, before other modules.

## Use
```lua
local Remotes = require(ReplicatedStorage.Shared.Remotes)
Remotes.get("Notify"):FireClient(player, "Hello!")      -- server
Remotes.get("RequestPurchase"):FireServer("cauldron")   -- client
```
Add a remote by adding its name (with direction and arguments in a comment) to `EVENT_NAMES`.
Clients send only what they want to do (an item id), never amounts, prices or positions.
If two people work on the game, this file is shared: add remotes in small separate commits.
