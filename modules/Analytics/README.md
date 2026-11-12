# Analytics

The one place a game talks to Roblox's `AnalyticsService`, so the Creator Dashboard shows where new players quit
(funnels), where the currency comes from and goes (economy) and anything else worth counting (custom events).
What the dashboard shows and Roblox's limits: [platform/analytics.md](../../platform/analytics.md).

**Goes to:** `src/server/Analytics.luau`. Needs nothing else. Start it first: `require(script.Analytics).init()`.

**Set up:** edit `Analytics.ONBOARDING` (the new-player funnel, in the usual order: never rename or reorder later, only
add at the end) and `Analytics.CURRENCY` / `BALANCE_ATTRIBUTE` (the soft currency and the Player attribute with its
balance). Log "Joined" when the player's data loads.

**Use** (server only, after the action really happened):
```lua
Analytics.onboarding(player, "First purchase")
local go = Analytics.newSession()                   -- one boss round, one shop visit, one purchase prompt
Analytics.funnel(player, "Boss fight", go, 2, "Joined")
Analytics.currencyIn(player, coins, "Gameplay")     -- frequent: added up and sent once a minute
Analytics.currencyIn(player, 50, "TimedReward")
Analytics.currencyOut(player, price, "Shop", itemId) -- after the balance attribute is updated
Analytics.event(player, "Boss result", 1, bossId, "win")
```

**Testing:** nothing is sent from Studio (Roblox only takes events from a published game's server). Add a dev command that
returns `Analytics.recent()` and calls `Analytics.setPrinting(true)`, then play: each event should show once, where
expected. Live: Creator Hub → Analytics → Funnels / Economy / Custom events → **View Events** (charts come a day later).

**Airplanes' version** (`Airplanes/src/server/Analytics.luau`) adds a throw counter (Throws, Perfect throws) to the
once-a-minute batch and its own `analytics` dev command; its events are listed in `Airplanes/docs/ANALYTICS.md`.
