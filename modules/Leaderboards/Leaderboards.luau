--!strict
-- The leaderboards (Jakub, 2026-11-15): the most Power, Rebirths and Wins anyone has ever had, the same in every server.
-- GameConfig.Leaderboards has the boards and where they stand.
--
-- How it works:
--   * Each board is one of Roblox's OrderedDataStores: UserId -> number. A player's numbers are written every
--     `Save` seconds and when they leave, only the ones that grew, and never lower than what's stored (so a rebirth or
--     buying a plane never takes anyone off a board).
--   * Every `Refresh` seconds the top `Rows` of each board are read. The players in this server are mixed in with what
--     they have right now, so a board is never behind for the people looking at it (and it works in Studio, where
--     DataStores are usually off: then a board shows this server's players only).
--   * The rows go to the clients as text (JSON) in ReplicatedStorage.Leaderboards.<board Id>; LeaderboardsView.luau
--     draws them on the boards' faces (tagged "LeaderboardFace", attribute Board).
--   * A number that can pass what a store can hold (Power, Wins) is stored as its logarithm (Leaderboard.Log).
-- Studio playtests use their own stores, like the player data does.
-- Dev commands: `topRefresh` (read the boards now), `topFake n` (n made-up rows on every board, 0 = gone: for looking).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService")
local Workspace = game:GetService("Workspace")

local Brick = require(ReplicatedStorage.Shared.World.Brick)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Owners = require(ReplicatedStorage.Shared.Config.Owners)
local PlayerData = require(script.Parent.Data.PlayerData)
local DevTools = require(script.Parent.Util.DevTools)

type Board = GameConfig.Leaderboard
type Row = { u: number, n: string, v: number } -- UserId (0 or less: a made-up row), name, the number

local config = GameConfig.Leaderboards

local LOG_SCALE = 1e9 -- a logarithm is stored as a whole number: 9 digits of it
local PUBLISH_EVERY = 15 -- seconds between sending this server's own players' numbers to the boards
local FACE_TAG = "LeaderboardFace"

-- The board itself, in studs (the face's size is what LeaderboardsView draws on).
local LEG_HEIGHT = 4
local FRAME = Vector3.new(20, 23, 1.6)
local FACE = Vector3.new(18, 21, 0.4)
local FACE_COLOR = Color3.fromRGB(38, 34, 66)

local FAKE_NAMES = {
	"PaperAce", "SkyNoodle", "FoldMaster", "LilGlider", "CaptainCrease", "Zoomy", "WingNut", "AirBear", "TurboFold",
	"CloudHopper", "Dartzilla", "MegaToss", "PilotPip", "SwoopKing", "NoodleArm", "GlideGuy", "PlaneJane", "FlapJack",
}

local Leaderboards = {}

local stores: { [string]: OrderedDataStore } = {}
local storesOff = false -- DataStores can't be reached (Studio without API access): stop asking
local fetched: { [string]: { [number]: number } } = {} -- board Id -> UserId -> the number, from Roblox
local fakes: { [string]: { Row } } = {}
local names: { [number]: string } = {}
local written: { [Player]: { [string]: number } } = {} -- what was last stored for each player in this server
local values: { [string]: StringValue } = {}

local function encode(board: Board, value: number): number
	value = math.max(0, value)
	if value ~= value or value == math.huge then
		return 0
	end
	return if board.Log then math.floor(math.log10(value + 1) * LOG_SCALE + 0.5) else math.floor(value)
end

local function decode(board: Board, stored: number): number
	if not board.Log then
		return stored
	end
	local value = 10 ^ (stored / LOG_SCALE) - 1
	return if value < 1e12 then math.round(value) else value -- exact while 9 digits can say it
end

local function hidden(player: Player): boolean
	return config.HideOwners and not RunService:IsStudio() and Owners[player.UserId] ~= nil
end

local function store(board: Board): OrderedDataStore?
	if storesOff then
		return nil
	end
	local found = stores[board.Id]
	if found then
		return found
	end
	local name = `Airplanes_Top_{board.Id}_v1` .. (if RunService:IsStudio() then "_Studio" else "")
	local ok, made = pcall(function()
		return DataStoreService:GetOrderedDataStore(name)
	end)
	if not ok then
		storesOff = true
		return nil
	end
	stores[board.Id] = made
	return made
end

-- A DataStore call that failed. In Studio without API access every call fails: say so once and stop asking.
local function failed(what: string, problem: any)
	local text = tostring(problem)
	local lower = string.lower(text)
	-- "502: API Services rejected request with error. Error code: 11 Reason: Studio access to APIs is not allowed."
	if RunService:IsStudio() and (string.find(lower, "studio access", 1, true) or string.find(lower, "studioaccess", 1, true) or string.find(lower, "publish", 1, true)) then
		if not storesOff then
			storesOff = true
			warn("[Leaderboards] DataStores are off in this Studio session: the boards show this server's players only.")
		end
		return
	end
	warn(`[Leaderboards] {what} failed: {text}`)
end

local function budget(kind: Enum.DataStoreRequestType): boolean
	local ok, left = pcall(function()
		return DataStoreService:GetRequestBudgetForRequestType(kind)
	end)
	return not ok or left >= 2
end

---------------------------------------------------------------------------------------------
-- Writing

-- Stores what grew. `numbers`: board Id -> the encoded number. Yields.
local function write(userId: number, numbers: { [string]: number }, done: { [string]: number }?)
	for _, board in config.Boards do
		local value = numbers[board.Id]
		local target = store(board)
		if not target or not value or value <= 0 or (done and (done[board.Id] or 0) >= value) then
			continue
		end
		if not budget(Enum.DataStoreRequestType.UpdateAsync) then
			continue -- next round
		end
		local ok, problem = pcall(function()
			target:UpdateAsync(tostring(userId), function(old)
				return math.max(tonumber(old) or 0, value) -- never lower: a board is "the most you've ever had"
			end)
		end)
		if ok then
			if done then
				done[board.Id] = value
			end
		else
			failed(`saving {board.Id}`, problem)
		end
	end
end

local function numbersOf(data: PlayerData.Data): { [string]: number }
	local numbers = {}
	for _, board in config.Boards do
		local value = (data :: any)[board.Field]
		numbers[board.Id] = if typeof(value) == "number" then encode(board, value) else 0
	end
	return numbers
end

local function saveAll()
	local list: { { player: Player, numbers: { [string]: number } } } = {}
	PlayerData.forEach(function(player, data)
		if not hidden(player) then
			table.insert(list, { player = player, numbers = numbersOf(data) })
		end
	end)
	for _, item in list do
		if storesOff then
			return
		end
		local done = written[item.player]
		if not done then
			done = {}
			written[item.player] = done
		end
		write(item.player.UserId, item.numbers, done)
		task.wait(0.2)
	end
end

---------------------------------------------------------------------------------------------
-- Reading

local function learnNames(ids: { number })
	local unknown = {}
	for _, id in ids do
		if id > 0 and not names[id] and not table.find(unknown, id) then
			table.insert(unknown, id)
		end
	end
	if #unknown == 0 then
		return
	end
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(unknown)
	end)
	if ok and typeof(infos) == "table" then
		for _, info in infos do
			names[info.Id] = if info.DisplayName ~= "" then info.DisplayName else info.Username
		end
	end
end

local function fetch()
	local ids = {}
	for _, board in config.Boards do
		local target = store(board)
		if not target or not budget(Enum.DataStoreRequestType.GetSortedAsync) then
			continue
		end
		local ok, page = pcall(function()
			return target:GetSortedAsync(false, config.Rows):GetCurrentPage()
		end)
		if ok and typeof(page) == "table" then
			local found = {}
			for _, entry in page do
				local id = tonumber(entry.key)
				if id and typeof(entry.value) == "number" then
					found[id] = decode(board, entry.value)
					table.insert(ids, id)
				end
			end
			fetched[board.Id] = found
		elseif not ok then
			failed(`reading {board.Id}`, page)
		end
	end
	learnNames(ids)
end

-- Sends each board's rows to the clients: what Roblox has, this server's players as they are now, and any made-up rows.
local function publish()
	for _, board in config.Boards do
		local best: { [number]: number } = table.clone(fetched[board.Id] or {})
		local label: { [number]: string } = {}
		PlayerData.forEach(function(player, data)
			if hidden(player) then
				best[player.UserId] = nil
				return
			end
			local value = (data :: any)[board.Field]
			if typeof(value) == "number" then
				value = decode(board, encode(board, value)) -- the same rounding as a stored number
				best[player.UserId] = math.max(best[player.UserId] or 0, value)
				label[player.UserId] = player.DisplayName
			end
		end)
		local rows: { Row } = {}
		for id, value in best do
			if value > 0 then
				table.insert(rows, { u = id, n = label[id] or names[id] or "Player", v = value })
			end
		end
		for _, row in fakes[board.Id] or {} do
			table.insert(rows, row)
		end
		table.sort(rows, function(a, b)
			if a.v ~= b.v then
				return a.v > b.v
			end
			return a.u < b.u
		end)
		for index = #rows, config.Rows + 1, -1 do
			rows[index] = nil
		end
		local holder = values[board.Id]
		local ok, text = pcall(HttpService.JSONEncode, HttpService, rows)
		if holder and ok and holder.Value ~= text then
			holder.Value = text
		end
	end
end

---------------------------------------------------------------------------------------------
-- The boards in the world

local function build(parent: Instance, world: GameConfig.World, index: number, board: Board)
	local ground = world.Origin.Y + GameConfig.Lane.GroundY
	local spot = world.Origin + config.Spot + config.Step * (index - 1)
	local looks = world.Origin + config.Faces
	local at = Vector3.new(spot.X, ground, spot.Z)
	local base = CFrame.lookAt(at, Vector3.new(looks.X, ground, looks.Z)) -- its front is its -Z

	local model = Instance.new("Model")
	model.Name = `{world.Id}_{board.Id}`
	local function brick(size: Vector3, offset: Vector3, color: string | Color3, name: string, studs: boolean): BasePart
		return Brick.new(size, base * CFrame.new(offset), color, { parent = model, snap = false, name = name, studs = studs })
	end
	local middle = LEG_HEIGHT + FRAME.Y / 2
	for _, side in { -1, 1 } do
		brick(Vector3.new(2, LEG_HEIGHT, 2), Vector3.new(side * 6, LEG_HEIGHT / 2, 0), board.Color, "Leg", false)
		brick(Vector3.new(4, 0.4, 4), Vector3.new(side * 6, 0.2, 0), "Dark", "Foot", true)
	end
	brick(FRAME, Vector3.new(0, middle, 0), "Dark", "Frame", false)
	brick(Vector3.new(FRAME.X + 2, 1.2, FRAME.Z + 1.6), Vector3.new(0, LEG_HEIGHT + FRAME.Y + 0.6, 0), board.Color, "Cap", true)
	local face = brick(FACE, Vector3.new(0, middle, -(FRAME.Z + FACE.Z) / 2), FACE_COLOR, "Face", false)
	face:SetAttribute("Board", board.Id)
	face:AddTag(FACE_TAG)
	model.PrimaryPart = face
	model.Parent = parent
end

---------------------------------------------------------------------------------------------

function Leaderboards.init()
	local holder = Instance.new("Folder")
	holder.Name = "Leaderboards"
	for _, board in config.Boards do
		local value = Instance.new("StringValue")
		value.Name = board.Id
		value.Value = "[]"
		value.Parent = holder
		values[board.Id] = value
	end
	holder.Parent = ReplicatedStorage

	local folder = Instance.new("Folder")
	folder.Name = "Leaderboards"
	for _, world in GameConfig.Worlds do
		for index, board in config.Boards do
			build(folder, world, index, board)
		end
	end
	folder.Parent = Workspace

	PlayerData.onLoaded(function()
		publish()
	end)
	-- Leaving: one last write, with the numbers as they are now (this callback must not yield, so it's handed off).
	PlayerData.onReleasing(function(player, data)
		if hidden(player) then
			return
		end
		local numbers = numbersOf(data)
		local done = written[player]
		task.spawn(write, player.UserId, numbers, done)
	end)
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			written[player] = nil
			publish()
		end)
	end)

	task.spawn(function()
		while true do
			fetch()
			publish()
			task.wait(config.Refresh)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(config.Save)
			saveAll()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(PUBLISH_EVERY)
			publish()
		end
	end)

	DevTools.register("topRefresh", function()
		fetch()
		publish()
		return if storesOff then "DataStores are off: this server's players only" else "read"
	end)
	-- Made-up rows for looking at a full board (they're only in this server and are never stored).
	DevTools.register("topFake", function(_player, count)
		local random = Random.new(11)
		for _, board in config.Boards do
			local rows: { Row } = {}
			for index = 1, math.clamp(tonumber(count) or config.Rows, 0, config.Rows) do
				local value = if board.Log then 10 ^ random:NextNumber(2, 14) else random:NextInteger(1, 80)
				table.insert(rows, { u = -index, n = FAKE_NAMES[(index - 1) % #FAKE_NAMES + 1], v = decode(board, encode(board, value)) })
			end
			fakes[board.Id] = rows
		end
		publish()
		return true
	end)
end

return Leaderboards
