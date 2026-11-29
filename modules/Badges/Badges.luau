--!strict
-- The one place a game awards Roblox badges. First used in Odyssey 9 (2026-11-28). Copy to src/server/Badges.luau; see README.md here.
--
-- Setup (server): Badges.setup(require(ReplicatedStorage.Shared.Config.Badges)) before your systems start. The config
-- is { [key] = { id = <badge id>, name = ..., description = ... } }, id 0 until the badge exists on the dashboard.
-- Use:
--   Badges.award(player, "welcome")   -- safe anywhere: never yields or errors; each badge is tried once per visit
--   Badges.awarded(player)            -- the keys awarded (or that would be) this visit, sorted: tests and DEV
--   Badges.forget(player)             -- forget this visit's awards (tests); done by itself when a player leaves
--   Badges.setSender(fn)              -- tests: fn(player, id) instead of Roblox, also in Studio; nil puts it back
--
-- A badge with id 0 is only recorded. In Studio nothing is sent (Roblox doesn't award badges in Studio tests): the
-- award is recorded and printed. Making badges: 5 per game per day (GMT) are free, the 6th costs 100 Robux.

local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

export type BadgeInfo = { id: number, name: string, description: string }

local Badges = {}

local config: { [string]: BadgeInfo } = {}
local given: { [Player]: { [string]: boolean } } = {}
local testSender: ((Player, number) -> ())? = nil
local isStudio = RunService:IsStudio()

local function send(player: Player, id: number)
	local okHas, has = pcall(function()
		return BadgeService:UserHasBadgeAsync(player.UserId, id)
	end)
	if okHas and has then
		return
	end
	local ok, err = pcall(function()
		BadgeService:AwardBadge(player.UserId, id)
	end)
	if not ok then
		warn(`[Badges] badge {id} for {player.Name}: {err}`)
	end
end

function Badges.setup(list: { [string]: BadgeInfo })
	config = list
end

function Badges.award(player: Player, key: string)
	local info = config[key]
	if not info then
		warn(`[Badges] no badge "{key}" in the config`)
		return
	end
	if player.Parent ~= Players then
		return
	end
	local mine = given[player]
	if not mine then
		mine = {}
		given[player] = mine
	end
	if mine[key] then
		return
	end
	mine[key] = true
	if testSender then
		task.spawn(testSender :: any, player, info.id)
	elseif isStudio then
		print(`[Badges] {player.Name} earned "{info.name}" (not sent from Studio{if info.id == 0 then ", no id yet" else ""})`)
	elseif info.id ~= 0 then
		task.spawn(send, player, info.id)
	end
end

function Badges.awarded(player: Player): { string }
	local keys = {}
	for key in given[player] or {} do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end

function Badges.forget(player: Player)
	given[player] = nil
end

function Badges.setSender(fn: ((Player, number) -> ())?)
	testSender = fn
end

Players.PlayerRemoving:Connect(function(player)
	given[player] = nil
end)

return Badges
