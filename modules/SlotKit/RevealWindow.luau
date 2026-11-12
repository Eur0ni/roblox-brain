--!strict
-- A popup for opening a box or an egg: the closed thing shakes in the middle of the screen with the
-- chances under it, then it bursts open into what was inside, with its rarity in its colour, its
-- name, its bonus and a line about where it went. "Nice!" (or 8 seconds) closes it. It can also offer
-- a second button ("Again"). It can wait first (waitWhile), for example until the player is back from
-- a fight. Several in a row open one after another.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local UiKit = require(script.Parent.UiKit)
local SlotMenu = require(script.Parent.SlotMenu)

local SHAKE_TIME = 1.4 -- seconds it shakes before it opens
local SHOW_TIME = 8 -- seconds the result stays if nobody taps "Nice!"
local MAX_WAIT = 12 -- at most this long for waitWhile

export type Options = {
	name: string,
	title: string, -- over the window: "🎁 BOSS BOX!"
	closedEmoji: string, -- the thing that shakes
	picture: (Instance, UDim2, UDim2, Vector2, number) -> SlotMenu.Picture,
	onBurst: (() -> ())?, -- when it bursts open: play your sound here
	waitWhile: (() -> boolean)?, -- don't start while this says true (at most MAX_WAIT seconds)
}

export type Entry = {
	inside: any, -- the Item or Pet, for the picture
	chances: string, -- shown under it while it shakes
	rarityName: string,
	rarityColor: Color3,
	name: string,
	bonus: string,
	where: string, -- "✅ You're wearing it!"
	againText: (() -> string?)?, -- the second button's words, or nil for no second button
	onAgain: (() -> ())?,
	onClosed: (() -> ())?, -- when the popup has gone
}

export type Window = { show: (entry: Entry) -> () }

local RevealWindow = {}

function RevealWindow.new(parent: Frame, options: Options): Window
	local queue: { Entry } = {}
	local busy = false
	local closed = false
	local again: (() -> ())? = nil

	local body, window = UiKit.box(parent, {
		name = options.name,
		size = UDim2.fromOffset(520, 440),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		colors = UiKit.Colors.Panel,
		radius = 26,
		stroke = 5,
	})
	window.Visible = false
	window.ZIndex = 12 -- above the menus
	UiKit.addPop(window)

	UiKit.text(window, {
		text = options.title,
		size = UDim2.fromOffset(380, 72),
		position = UDim2.new(0.5, 0, 0, -40),
		anchor = Vector2.new(0.5, 0),
		maxSize = 64,
		stroke = 5,
		zIndex = 6,
	})
	local rarityText = UiKit.text(body, {
		text = "",
		size = UDim2.new(1, -40, 0, 54),
		position = UDim2.new(0.5, 0, 0, 30),
		anchor = Vector2.new(0.5, 0),
		maxSize = 50,
		stroke = 4,
	})

	local closedThing = Instance.new("TextLabel")
	closedThing.Name = "Closed"
	closedThing.BackgroundTransparency = 1
	closedThing.Size = UDim2.fromOffset(160, 160)
	closedThing.Position = UDim2.new(0.5, 0, 0, 90)
	closedThing.AnchorPoint = Vector2.new(0.5, 0)
	closedThing.FontFace = UiKit.FONT
	closedThing.TextScaled = true
	closedThing.Text = options.closedEmoji
	closedThing.ZIndex = 4
	local closedScale = Instance.new("UIScale")
	closedScale.Parent = closedThing
	closedThing.Parent = body

	local picture = options.picture(body, UDim2.fromOffset(160, 160), UDim2.new(0.5, 0, 0, 90), Vector2.new(0.5, 0), 4)
	local pictureScale = Instance.new("UIScale")
	pictureScale.Parent = picture.frame
	picture.frame.Visible = false

	local nameText = UiKit.text(body, {
		text = "",
		size = UDim2.new(1, -40, 0, 42),
		position = UDim2.new(0.5, 0, 0, 258),
		anchor = Vector2.new(0.5, 0),
		maxSize = 40,
		stroke = 4,
	})
	local bonusText = UiKit.text(body, {
		text = "",
		size = UDim2.new(1, -40, 0, 30),
		position = UDim2.new(0.5, 0, 0, 302),
		anchor = Vector2.new(0.5, 0),
		maxSize = 28,
		stroke = 3,
	})
	local whereText = UiKit.text(body, {
		text = "",
		size = UDim2.new(1, -40, 0, 26),
		position = UDim2.new(0.5, 0, 0, 334),
		anchor = Vector2.new(0.5, 0),
		maxSize = 24,
		stroke = 3,
	})

	local nice, niceHolder = UiKit.button(body, {
		name = "Nice",
		size = UDim2.fromOffset(190, 56),
		position = UDim2.new(0.5, 0, 1, -14),
		anchor = Vector2.new(0.5, 1),
		colors = UiKit.Colors.Green,
		radius = 16,
		stroke = 4,
	}, function()
		closed = true
	end)
	UiKit.text(nice.Parent :: Frame, { text = "Nice!", size = UDim2.fromScale(0.8, 0.7), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), maxSize = 34, stroke = 3.5 })
	niceHolder.ZIndex = 5

	local againButton, againHolder = UiKit.button(body, {
		name = "Again",
		size = UDim2.fromOffset(220, 56),
		position = UDim2.new(1, -24, 1, -14),
		anchor = Vector2.new(1, 1),
		colors = UiKit.Colors.Purple,
		radius = 16,
		stroke = 4,
	}, function()
		closed = true
		if again then
			again()
		end
	end)
	local againLabel = UiKit.text(againButton.Parent :: Frame, { text = "", size = UDim2.new(1, -16, 0.7, 0), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), maxSize = 30, stroke = 3 })
	againHolder.ZIndex = 5
	againHolder.Visible = false

	-- The white burst when it opens (inside the window, over everything in it).
	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Size = UDim2.fromScale(1, 1)
	flash.ZIndex = 9
	UiKit.corner(flash, 26)
	flash.Parent = body

	local function shake()
		local started = os.clock()
		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			local t = os.clock() - started
			local ramp = math.clamp(t / SHAKE_TIME, 0, 1)
			closedThing.Rotation = math.sin(t * 28) * (6 + 14 * ramp)
			closedScale.Scale = 1 + 0.18 * ramp + math.abs(math.sin(t * 9)) * 0.06
			if t >= SHAKE_TIME then
				connection:Disconnect()
			end
		end)
		task.wait(SHAKE_TIME)
	end

	local function play(entry: Entry)
		-- Closed, shaking, with the chances under it.
		closed = false
		rarityText.Text = "Opening..."
		rarityText.TextColor3 = UiKit.WHITE
		closedThing.Visible = true
		closedThing.Rotation = 0
		closedScale.Scale = 1
		picture.frame.Visible = false
		nameText.Text = ""
		bonusText.Text = entry.chances
		bonusText.TextColor3 = UiKit.WHITE
		whereText.Text = ""
		niceHolder.Visible = false
		againHolder.Visible = false
		UiKit.popIn(window)
		shake()

		-- It bursts open.
		closedThing.Visible = false
		flash.BackgroundTransparency = 0
		TweenService:Create(flash, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
		picture.set(entry.inside)
		picture.frame.Visible = true
		pictureScale.Scale = 0.3
		TweenService:Create(pictureScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		if options.onBurst then
			options.onBurst()
		end
		rarityText.Text = `{string.upper(entry.rarityName)}!`
		rarityText.TextColor3 = entry.rarityColor:Lerp(Color3.new(1, 1, 1), 0.2)
		nameText.Text = entry.name
		bonusText.Text = entry.bonus
		bonusText.TextColor3 = Color3.fromRGB(255, 235, 120)
		whereText.Text = entry.where

		-- "Nice!" in the middle, or beside the second button.
		local againWords = if entry.againText then entry.againText() else nil
		again = entry.onAgain
		againHolder.Visible = againWords ~= nil
		if againWords then
			againLabel.Text = againWords
			niceHolder.AnchorPoint = Vector2.new(0, 1)
			niceHolder.Position = UDim2.new(0, 24, 1, -14)
		else
			niceHolder.AnchorPoint = Vector2.new(0.5, 1)
			niceHolder.Position = UDim2.new(0.5, 0, 1, -14)
		end
		niceHolder.Visible = true

		local shownAt = os.clock()
		while not closed and os.clock() - shownAt < SHOW_TIME do
			task.wait(0.1)
		end
		UiKit.popOut(window)
		task.wait(0.25)
		if entry.onClosed then
			entry.onClosed()
		end
	end

	local function showNext()
		if busy or #queue == 0 then
			return
		end
		busy = true
		task.spawn(function()
			local waited = 0
			while options.waitWhile and options.waitWhile() and waited < MAX_WAIT do
				task.wait(0.25)
				waited += 0.25
			end
			local entry = table.remove(queue, 1)
			if entry then
				local ok, problem = pcall(play, entry)
				if not ok then
					warn(`[RevealWindow] {problem}`)
					window.Visible = false
				end
			end
			busy = false
			showNext()
		end)
	end

	return {
		show = function(entry: Entry)
			table.insert(queue, entry)
			showNext()
		end,
	}
end

return RevealWindow
