# Purchases: game passes and developer products

Safe Robux purchases. **Developer products** (buy again and again) go through one
`ProcessReceipt` that grants each purchase at most once and only tells Roblox "done" after the
purchase is saved. **Game passes** (buy once) are checked on join and granted the moment they're
bought. Needs `modules/PlayerData` (its data needs `purchaseHistory` and `passes`). A pass bought while the join
check still waits for Roblox is kept (that answer is from before the purchase); a refunded pass still goes. When
Roblox's check fails 3 times, one warning says so (no player id in it).

## Files and where they go
- `Monetization.luau` → `src/shared/Config/Monetization.luau`: every pass and product, with
  `assetId = 0` until it's created on the Creator Dashboard.
- `ReceiptProcessor.luau` → `src/server/Monetization/`
- `PassService.luau` → `src/server/Monetization/`

## Use (server)
```lua
local ReceiptProcessor = require(script.Monetization.ReceiptProcessor)
local PassService = require(script.Monetization.PassService)

-- One handler per product group. Change the data only; don't yield.
ReceiptProcessor.handle("coins", function(player, data, product)
	local perSecond = 10 -- this game's income for the player, worked out now
	data.coins += math.max(product.minAmount or 0, math.floor((product.minutes or 0) * 60 * perSecond))
end)
ReceiptProcessor.onGranted(function(player, product) print(player.Name, "bought", product.key) end)
PassService.onGranted(function(player, pass) print(player.Name, "got", pass.key) end)

PassService.init()
ReceiptProcessor.init()
-- ... and PlayerData.init() last
```
Game code checks a pass with `PassService.owns(player, "double_coins")`. The client reads the
`Pass_<key>` attributes and prompts with `MarketplaceService:PromptGamePassPurchase` /
`PromptProductPurchase` (hide anything with `assetId == 0`).

## Before switching on a free trial for a pass
Roblox's free trials (from 2026-12-02, switched on per pass in Creator Hub) give a player the pass for one session.
`PassService` was written for "owned once = owned for ever": it saves `data.passes` and grants on
`PromptGamePassPurchaseFinished`. With a trial on, that signal also fires when a trial starts, so `onGranted`
callbacks run for a player who has not paid. The join check puts `data.passes` right again on the next visit, but
anything a callback saved (an item, currency, an unlock) stays. Read
`lessons/pass-free-trials-need-live-checks.md` and change the game first. Trials stay off until then.

## Test without Robux (DevTools)
```lua
DevTools.register("buyProduct", function(player, key, purchaseId)
	local product = Monetization.product(tostring(key))
	return if product then ReceiptProcessor.grant(player, product, tostring(purchaseId or os.clock())).Name else "unknown"
end)
DevTools.register("setPass", function(player, key, owned)
	return if owned == false then PassService.revoke(player, key) else PassService.grant(player, key)
end)
```
`buyProduct` twice with the same purchaseId must only pay once.

## Rules
The `roblox-monetization` skill has the full rules (paid random items, fair design, prices).
