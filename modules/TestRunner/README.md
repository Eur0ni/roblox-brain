# TestRunner: automated tests of the game rules

From Snow Day Shovelers (2026-11-25). A tiny runner (Roblox's built-in unit-test harness, no Wally package) plus a
fresh-save helper, so every system gets a `.spec` file and one dev command runs them all in a Studio playtest. On its
first day its 65 tests found a real bug that hand testing had missed.

**Files:** `TestRunner.luau` → `src/server/Tests/TestRunner.luau`; your specs next to it as `src/server/Tests/<System>.spec.luau`
(Rojo makes them ModuleScripts named `<System>.spec`). Needs PlayerData (`Data/PlayerData`, `Data/DataTemplate`) and
DevTools (`Util/DevTools`). Start it in `init.server.luau` after DevTools: `require(script.Tests.TestRunner).init()`.

**Run:** in a playtest, Server side: `game.ServerStorage.DevTools:Invoke("runTests")` (or `"runTests", nil, "Shop"`
for one spec). It returns `65 run, 65 passed, 0 failed` (plus each failure), and prints `[PASS]`/`[FAIL]` lines.
Run it before every pull request.

**A spec:**
```lua
--!strict
-- The shop's rules.
local ShopService = require(script.Parent.Parent.Economy.ShopService)

return function(t)
	local expect = t.expect
	-- Buying the next tool takes exactly its price.
	t.test("buying the next tool takes its price", function()
		local data = t.fresh() -- the first player gets a brand-new save for this case
		data.Coins = 1000
		expect.truthy(ShopService.buy(t.player, "BeachSpade"))
		expect.equal(data.Coins, 850)
	end)
end
```

**Game hooks:** `TestRunner.onFresh(function(player, data) ... end)` runs after each `t.fresh()` (republish the
attributes your systems mirror, empty the backpack, set a faked clock back to now). `TestRunner.onRestore(...)` runs
after the run has put the tester's save back. Snow Day Shovelers' own copy does both inline.

**How to write them** (the rbx-unit-test skill, short):
- Test the contract (the design's numbers, the comment above a function), never "what it returns now".
- Make randomness and time injectable: `rollRarity(rng?, luck?)` with `Random.new(seed)`; `openUpTo(data, at?)`;
  `plausible(player, pos, at?)`; a `Clock` with an offset (`one-clock-for-every-date-rule`). A stub Random
  (`{ NextNumber = function() return 0.99999 end }`) forces "never lucky".
- Odds: count 400,000 seeded rolls and allow 4 standard deviations.
- Pure functions that take a save (`proven(data)`, `openUpTo(data, at)`) test without any player.
- A test that fakes the clock moves the game's once-a-second loops too (snowfall, events): put the clock back at the
  end of that test and wait a little over a second, or the next spec sees the faked date's state. Snow Day Shovelers
  hit this: the Thaw test stopped the snowfall and the snowfall test after it failed. Run the suite twice in a row to
  catch leftovers.
- Something players feel (tiles per swing while walking) needs a test that does what a player does, with the real
  systems (`lessons/walking-dig-meets-fewer-tiles`): the numbers in a config can be right and the game still short.
