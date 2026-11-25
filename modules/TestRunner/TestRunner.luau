--!strict
-- Automated tests of a game's rules, run in a Studio playtest. From Snow Day Shovelers (2026-11-25), whose 65 tests
-- found a real bug on their first day (tools dug fewer tiles than designed while walking).
-- Each <Name>.spec ModuleScript next to this one returns function(t), and uses:
--   t.test(name, fn)   one case; a failing expect (or any error) fails only that case
--   t.expect           equal, near, truthy, falsy, throws, deepEqual, contains
--   t.player           the first player in the playtest (rules that need a character or a save)
--   t.fresh()          gives that player a brand-new save (DataTemplate.TEMPLATE) for one case and returns it
-- Dev command: runTests [filter] -> "N run, P passed, F failed" (+ the failures); [PASS]/[FAIL] lines in the Output.
-- After the run the player's save is put back. Games add their own reset/restore steps with onFresh / onRestore
-- (republish attributes, empty the backpack, set a faked clock back...).
-- Harness: the built-in one from Roblox's unit-test guide (the Studio MCP's rbx-unit-test skill); no package needed.

local Players = game:GetService("Players")

local DataTemplate = require(script.Parent.Parent.Data.DataTemplate)
local PlayerData = require(script.Parent.Parent.Data.PlayerData)
local DevTools = require(script.Parent.Parent.Util.DevTools)

type Hook = (Player, any) -> ()

local freshHooks: { Hook } = {}
local restoreHooks: { Hook } = {}

local TestRunner = {}

-- fn(player, data) runs after t.fresh() has reset the save: put the game's attributes and state in line with it.
function TestRunner.onFresh(fn: Hook)
	table.insert(freshHooks, fn)
end

-- fn(player, data) runs after the run has put the tester's save back.
function TestRunner.onRestore(fn: Hook)
	table.insert(restoreHooks, fn)
end

local function fmt(v: any): string
	return if type(v) == "string" then string.format("%q", v) else tostring(v)
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepCopy(v)
	end
	return copy
end

local expect = {}
function expect.equal(actual: any, expected: any)
	if actual ~= expected then
		error(`expected {fmt(expected)}, got {fmt(actual)}`, 2)
	end
end
function expect.near(actual: any, expected: number, tolerance: number?)
	if type(actual) ~= "number" or math.abs(actual - expected) > (tolerance or 1e-6) then
		error(`expected {fmt(expected)} (within {tolerance or 1e-6}), got {fmt(actual)}`, 2)
	end
end
function expect.truthy(value: any)
	if not value then
		error(`expected something truthy, got {fmt(value)}`, 2)
	end
end
function expect.falsy(value: any)
	if value then
		error(`expected nothing (falsy), got {fmt(value)}`, 2)
	end
end
function expect.throws(fn: () -> ()): string
	local ok, err = pcall(fn)
	if ok then
		error("expected an error, but it returned normally", 2)
	end
	return tostring(err)
end
function expect.deepEqual(actual: any, expected: any)
	local function eq(a: any, b: any): boolean
		if a == b then
			return true
		end
		if type(a) ~= "table" or type(b) ~= "table" then
			return false
		end
		for k, v in a do
			if not eq(v, b[k]) then
				return false
			end
		end
		for k in b do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	if not eq(actual, expected) then
		error("tables are not deeply equal", 2)
	end
end
function expect.contains(list: { any }, value: any)
	if not table.find(list, value) then
		error(`expected the list to contain {fmt(value)}`, 2)
	end
end

-- Runs every spec (or those whose name contains filter). Returns the summary line and any failures.
function TestRunner.run(filter: string?): string
	local player = Players:GetPlayers()[1]
	local data = player and PlayerData.get(player)
	local saved = data and deepCopy(data)

	local run, passed, failures = 0, 0, {}
	local function fresh(): any
		assert(player and data, "this test needs a player whose data has loaded")
		for key, value in deepCopy(DataTemplate.TEMPLATE) do
			if key ~= "purchaseHistory" then
				(data :: any)[key] = value
			end
		end
		for _, fn in freshHooks do
			fn(player, data)
		end
		return data
	end

	local specs = {}
	for _, module in script.Parent:GetChildren() do
		if module:IsA("ModuleScript") and module.Name:sub(-5) == ".spec" and (not filter or module.Name:find(filter, 1, true)) then
			table.insert(specs, module)
		end
	end
	table.sort(specs, function(a, b)
		return a.Name < b.Name
	end)

	for _, module in specs do
		local t = { expect = expect, player = player, fresh = fresh }
		function t.test(name: string, fn: () -> ())
			run += 1
			local ok, err = pcall(fn)
			if ok then
				passed += 1
				print(`[PASS] {module.Name} > {name}`)
			else
				table.insert(failures, `{module.Name} > {name}: {err}`)
				warn(`[FAIL] {module.Name} > {name} | {err}`)
			end
		end
		local ok, spec = pcall(require, module)
		local built, err = false, spec
		if ok and type(spec) == "function" then
			built, err = pcall(spec, t)
		end
		if not built then
			run += 1
			table.insert(failures, `{module.Name}: {err}`)
			warn(`[FAIL] {module.Name} | could not run: {err}`)
		end
	end

	if player and data and saved then
		for key, value in saved do
			(data :: any)[key] = value
		end
		for _, fn in restoreHooks do
			fn(player, data)
		end
	end

	local summary = `{run} run, {passed} passed, {#failures} failed`
	print(`[SUMMARY] {summary}`)
	return if #failures == 0 then summary else summary .. "\n" .. table.concat(failures, "\n")
end

function TestRunner.init()
	DevTools.register("runTests", function(_, filter: string?)
		return TestRunner.run(filter)
	end)
end

return TestRunner
