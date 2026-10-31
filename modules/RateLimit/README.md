# RateLimit: stop remote spam

A per-player token bucket. Each limiter allows `burst` calls at once and refills `perSecond`
calls per second. Use one limiter per client → server remote (or per group of remotes).

## Install
Copy `RateLimit.luau` to `src/server/Util/`.

## Use
```lua
local RateLimit = require(script.Parent.Parent.Util.RateLimit)
local buyLimit = RateLimit.new(5, 10) -- 5 per second, bursts of 10

Remotes.get("RequestPurchase").OnServerEvent:Connect(function(player, itemId)
	if not buyLimit.allow(player) then return end           -- rate limit
	if typeof(itemId) ~= "string" or #itemId > 50 then return end -- type and length
	-- then: does the item exist, does the player own the plot, can they afford it?
end)
```
Rejections stay silent (no error spam); `warn` only while debugging.
