--!strict
-- Draws the leaderboards' rows (Jakub, 2026-11-15). The server builds the boards and sends each one's rows as text
-- (src/server/Leaderboards.luau: ReplicatedStorage.Leaderboards.<board Id>, JSON); this draws them on every board face
-- (tagged "LeaderboardFace", attribute Board): a title, the top players with their picture, and a last line with my
-- own number as it is now. My own row is green. The screens live in my PlayerGui and point at the faces (Adornee).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Icons = require(ReplicatedStorage.Shared.Icons)

type Board = GameConfig.Leaderboard
type Row = { u: number, n: string, v: number }
type RowUi = { frame: Frame, rank: TextLabel, picture: ImageLabel, name: TextLabel, value: TextLabel }
type Screen = { board: Board, rows: { RowUi }, mine: TextLabel }

local player = Players.LocalPlayer
local config = GameConfig.Leaderboards

local FACE_TAG = "LeaderboardFace"
local PIXELS = 30 -- per stud: an 18 x 21 stud face is 540 x 630
local INK = Color3.fromRGB(30, 30, 45)
local FONT = Font.fromEnum(Enum.Font.FredokaOne)
local TITLE_HEIGHT = 86
local MINE_HEIGHT = 60
local RANK_COLORS = { Color3.fromRGB(255, 215, 60), Color3.fromRGB(214, 224, 238), Color3.fromRGB(238, 156, 96) }
local MINE_COLOR = Color3.fromRGB(70, 200, 110) -- green = it's you
-- The player attribute that mirrors each data field (src/server/Stats.luau).
local ATTRIBUTES: { [string]: string } = { power = "Power", wins = "Wins", rebirths = "Rebirths" }

local LeaderboardsView = {}

local screens: { [string]: { Screen } } = {} -- board Id -> its screens (one per world)
local latest: { [string]: { Row } } = {}

local function text(parent: Instance, words: string, size: number, color: Color3, position: UDim2, box: UDim2, align: Enum.TextXAlignment): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = position
	label.Size = box
	label.FontFace = FONT
	label.Text = words
	label.TextSize = size
	label.TextColor3 = color
	label.TextXAlignment = align
	label.TextTruncate = Enum.TextTruncate.AtEnd
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = math.max(2, size / 11)
	stroke.Color = INK
	stroke.Parent = label
	label.Parent = parent
	return label
end

local function round(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function show(screen: Screen)
	local rows = latest[screen.board.Id] or {}
	for index, ui in screen.rows do
		local row = rows[index]
		local me = row ~= nil and row.u == player.UserId
		ui.frame.BackgroundColor3 = if me then MINE_COLOR else Color3.new(1, 1, 1)
		ui.frame.BackgroundTransparency = if me then 0.25 elseif index % 2 == 1 then 0.88 else 0.94
		ui.name.Text = if row then row.n else ""
		ui.value.Text = if row then Format.number(row.v) else ""
		ui.rank.TextTransparency = if row then 0 else 0.6
		ui.picture.Visible = row ~= nil and row.u > 0
		if row and row.u > 0 then
			ui.picture.Image = `rbxthumb://type=AvatarHeadShot&id={row.u}&w=48&h=48`
		end
	end
end

local function showMine(screen: Screen)
	local attribute = ATTRIBUTES[screen.board.Field]
	local mine = attribute and player:GetAttribute(attribute)
	screen.mine.Text = if typeof(mine) == "number" then Format.number(mine) else "0"
end

local function makeScreen(face: BasePart)
	local id = face:GetAttribute("Board")
	local board: Board? = nil
	for _, candidate in config.Boards do
		if candidate.Id == id then
			board = candidate
		end
	end
	if not board then
		return
	end
	local width, height = face.Size.X * PIXELS, face.Size.Y * PIXELS

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Leaderboard_" .. board.Id
	gui.ResetOnSpawn = false
	gui.Adornee = face
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0 -- readable in World 3's fog and at night
	gui.MaxDistance = 260
	gui.ClipsDescendants = true

	-- The title: the stat's icon and the words, in the board's colour.
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(64, 64)
	icon.Position = UDim2.fromOffset(16, 11)
	local picture = (Icons :: any)[board.Icon]
	icon.Image = if picture then picture.Image else ""
	icon.Parent = gui
	text(gui, board.Title, 58, board.Color, UDim2.fromOffset(90, 0), UDim2.fromOffset(width - 100, TITLE_HEIGHT), Enum.TextXAlignment.Left)

	local rowHeight = (height - TITLE_HEIGHT - MINE_HEIGHT - 8) / config.Rows
	local rows: { RowUi } = {}
	for index = 1, config.Rows do
		local frame = Instance.new("Frame")
		frame.BorderSizePixel = 0
		frame.Position = UDim2.fromOffset(10, TITLE_HEIGHT + (index - 1) * rowHeight + 2)
		frame.Size = UDim2.fromOffset(width - 20, rowHeight - 4)
		round(frame, 10)
		local rank = text(frame, tostring(index), 32, RANK_COLORS[index] or Color3.new(1, 1, 1), UDim2.fromOffset(0, 0), UDim2.new(0, 48, 1, 0), Enum.TextXAlignment.Center)
		local head = Instance.new("ImageLabel")
		head.BackgroundColor3 = Color3.fromRGB(70, 66, 110)
		head.BorderSizePixel = 0
		head.Size = UDim2.fromOffset(rowHeight - 12, rowHeight - 12)
		head.Position = UDim2.fromOffset(52, 4)
		round(head, 100)
		head.Parent = frame
		local name = text(frame, "", 31, Color3.new(1, 1, 1), UDim2.fromOffset(52 + rowHeight, 0), UDim2.new(1, -(52 + rowHeight) - 150, 1, 0), Enum.TextXAlignment.Left)
		local value = text(frame, "", 32, board.Color, UDim2.new(1, -150, 0, 0), UDim2.new(0, 138, 1, 0), Enum.TextXAlignment.Right)
		frame.Parent = gui
		rows[index] = { frame = frame, rank = rank, picture = head, name = name, value = value }
	end

	-- The last line: my own number, as it is now.
	local mineFrame = Instance.new("Frame")
	mineFrame.BorderSizePixel = 0
	mineFrame.BackgroundColor3 = MINE_COLOR
	mineFrame.BackgroundTransparency = 0.15
	mineFrame.Position = UDim2.fromOffset(10, height - MINE_HEIGHT - 4)
	mineFrame.Size = UDim2.fromOffset(width - 20, MINE_HEIGHT - 6)
	round(mineFrame, 12)
	text(mineFrame, "YOU", 34, Color3.new(1, 1, 1), UDim2.fromOffset(18, 0), UDim2.new(0.5, 0, 1, 0), Enum.TextXAlignment.Left)
	local mine = text(mineFrame, "0", 36, Color3.new(1, 1, 1), UDim2.new(0.5, 0, 0, 0), UDim2.new(0.5, -18, 1, 0), Enum.TextXAlignment.Right)
	mineFrame.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")
	local screen: Screen = { board = board, rows = rows, mine = mine }
	local list = screens[board.Id]
	if not list then
		list = {}
		screens[board.Id] = list
	end
	table.insert(list, screen)
	face.Destroying:Connect(function()
		local at = table.find(list, screen)
		if at then
			table.remove(list, at)
		end
		gui:Destroy()
	end)
	show(screen)
	showMine(screen)
end

local function refresh(id: string)
	for _, screen in screens[id] or {} do
		show(screen)
	end
end

function LeaderboardsView.init()
	task.spawn(function()
		local holder = ReplicatedStorage:WaitForChild("Leaderboards", 30)
		if not holder then
			return
		end
		for _, board in config.Boards do
			local value = holder:WaitForChild(board.Id, 10)
			if not value or not value:IsA("StringValue") then
				continue
			end
			local function read()
				local ok, rows = pcall(HttpService.JSONDecode, HttpService, value.Value)
				latest[board.Id] = if ok and typeof(rows) == "table" then rows else {}
				refresh(board.Id)
			end
			value.Changed:Connect(read)
			read()
			-- my own line follows my number
			local attribute = ATTRIBUTES[board.Field]
			if attribute then
				player:GetAttributeChangedSignal(attribute):Connect(function()
					for _, screen in screens[board.Id] or {} do
						showMine(screen)
					end
				end)
			end
		end
	end)
	for _, face in CollectionService:GetTagged(FACE_TAG) do
		if face:IsA("BasePart") then
			task.spawn(makeScreen, face)
		end
	end
	CollectionService:GetInstanceAddedSignal(FACE_TAG):Connect(function(face)
		if face:IsA("BasePart") then
			makeScreen(face)
		end
	end)
end

return LeaderboardsView
