--!strict
-- One window for anything with slots (items, pets, tools); a menu is only its words and pictures:
--   top: the slots (green = something is in it; tap it to take it out), your bonus from what's in
--        the slots (at most 2 stats fit), and a "best" button
--   below: one big card per thing. Green = in a slot, purple = yours (tap to use it), grey + lock =
--        not found yet. Every card says where it comes from.
-- Every tap only asks the server; the server checks you own it and changes the attributes this
-- reads. SlotKit.luau holds the rules.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local UiKit = require(script.Parent.UiKit)

local player = Players.LocalPlayer

local CHECK = "✅"
local STAR = "🌟"
local LOCK = "🔒"

-- A picture of a thing: its frame, and set(thing or nil). nil = an empty slot.
export type Picture = { frame: GuiObject, set: (any) -> () }

export type Options = {
	name: string, -- the window's name
	title: string, -- with its emoji: "🐾 PETS"
	hint: string,
	summary: string, -- over the bonus lines
	listTitle: string, -- over the cards
	bestText: string, -- "Wear best"
	bestDoneText: string, -- "Best on"
	useText: string, -- on a card you can use: "Wear"
	usingText: string, -- on a card in a slot: "Wearing"
	lockedText: string, -- on a card you don't have: "Not found yet"
	emptySlotToast: string,
	toast: (text: string) -> (), -- shows a short message
	list: { any }, -- the things, in card order
	kit: any, -- their SlotKit
	ownedAttribute: string,
	pickedAttribute: string,
	equipRemote: string,
	unequipRemote: string,
	bestRemote: string,
	picture: (Instance, UDim2, UDim2, Vector2, number) -> Picture, -- parent, size, position, anchor, zIndex
	cardLine: (entry: any) -> string, -- under the bonus: where it comes from
	lockedToast: (entry: any) -> string, -- when you tap a card you don't have
}

export type Menu = {
	canImprove: () -> boolean,
	update: () -> (),
	open: () -> (),
	close: () -> (),
	toggle: () -> (),
}

type Slot = { body: Frame, picture: Picture, label: TextLabel }
type Card = { body: Frame, status: TextLabel, count: TextLabel }

local CARD_SIZE = Vector2.new(205, 286)
local CARD_GAP = Vector2.new(16, 18)

local function percent(multiplier: number): string
	return `+{math.floor((multiplier - 1) * 100 + 0.5)}%`
end

local SlotMenu = {}

function SlotMenu.new(parent: Frame, options: Options): Menu
	local kit = options.kit
	local slots: { Slot } = {}
	local cards: { [string]: Card } = {}
	local menu = {} :: Menu

	local function owned()
		return kit.decodeOwned(player:GetAttribute(options.ownedAttribute))
	end

	local function picked(): { string }
		return kit.decodeWorn(player:GetAttribute(options.pickedAttribute))
	end

	-- Would the "best" button make things better? (the "!" badge on the menu's button)
	function menu.canImprove(): boolean
		return kit.totalScore(kit.best(owned())) > kit.totalScore(picked()) + 0.001
	end

	local body, window = UiKit.box(parent, {
		name = options.name,
		size = UDim2.fromOffset(940, 600),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		colors = UiKit.Colors.Panel,
		radius = 26,
		stroke = 5,
	})
	window.Visible = false
	window.ZIndex = 10
	UiKit.addPop(window)

	UiKit.text(window, {
		text = options.title,
		size = UDim2.fromOffset(360, 76),
		position = UDim2.fromOffset(28, -40),
		align = Enum.TextXAlignment.Left,
		maxSize = 70,
		stroke = 5,
		zIndex = 6,
	})
	UiKit.text(body, {
		text = options.hint,
		size = UDim2.new(1, -120, 0, 30),
		position = UDim2.fromOffset(30, 34),
		align = Enum.TextXAlignment.Left,
		color = Color3.fromRGB(255, 245, 170),
		maxSize = 27,
	})

	function menu.close()
		UiKit.popOut(window)
	end

	local close, closeHolder = UiKit.button(window, {
		name = "Close",
		size = UDim2.fromOffset(70, 70),
		position = UDim2.new(1, 16, 0, -16),
		anchor = Vector2.new(1, 0),
		colors = UiKit.Colors.Red,
		radius = 16,
		stroke = 4,
	}, menu.close)
	closeHolder.ZIndex = 5 -- above the window's body
	UiKit.text(close.Parent :: Frame, { text = "X", size = UDim2.fromScale(0.7, 0.7), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), stroke = 4 })

	-- The slots, then my bonus and the "best" button on the right.
	for index = 1, kit.SLOTS do
		local button = UiKit.button(body, {
			name = `Slot{index}`,
			size = UDim2.fromOffset(150, 150),
			position = UDim2.fromOffset(30 + (index - 1) * 166, 78),
			colors = UiKit.Colors.Grey,
			radius = 20,
			stroke = 4,
		}, function()
			if picked()[index] then
				Remotes.get(options.unequipRemote):FireServer(index)
			else
				options.toast(options.emptySlotToast)
			end
		end)
		local slotBody = button.Parent :: Frame
		local picture = options.picture(slotBody, UDim2.fromOffset(92, 92), UDim2.new(0.5, 0, 0, 10), Vector2.new(0.5, 0), 3)
		local label = UiKit.text(slotBody, {
			text = "Empty",
			size = UDim2.new(1, -14, 0, 30),
			position = UDim2.new(0.5, 0, 1, -8),
			anchor = Vector2.new(0.5, 1),
			maxSize = 22,
			stroke = 3,
		})
		slots[index] = { body = slotBody, picture = picture, label = label }
	end
	local right = 30 + kit.SLOTS * 166 + 20
	UiKit.text(body, {
		text = options.summary,
		size = UDim2.fromOffset(340, 28),
		position = UDim2.fromOffset(right, 80),
		align = Enum.TextXAlignment.Left,
		maxSize = 24,
	})
	local statColors = { Color3.fromRGB(255, 235, 120), Color3.fromRGB(150, 255, 140) }
	local statLines: { TextLabel } = {}
	for index = 1, math.min(#kit.STATS, #statColors) do
		statLines[index] = UiKit.text(body, {
			text = "",
			size = UDim2.fromOffset(340, 34),
			position = UDim2.fromOffset(right, 106 + (index - 1) * 34),
			align = Enum.TextXAlignment.Left,
			color = statColors[index],
			maxSize = 32,
			stroke = 3,
		})
	end
	local best = UiKit.button(body, {
		name = "Best",
		size = UDim2.fromOffset(240, 52),
		position = UDim2.new(1, -30, 0, 180),
		anchor = Vector2.new(1, 0),
		colors = UiKit.Colors.Yellow,
		radius = 16,
		stroke = 4,
	}, function()
		Remotes.get(options.bestRemote):FireServer()
	end)
	local bestBody = best.Parent :: Frame
	local bestLabel = UiKit.text(bestBody, {
		text = "",
		size = UDim2.new(1, -16, 0.7, 0),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		maxSize = 30,
		stroke = 3,
	})

	UiKit.text(body, {
		text = options.listTitle,
		size = UDim2.fromOffset(300, 34),
		position = UDim2.fromOffset(30, 238),
		align = Enum.TextXAlignment.Left,
		maxSize = 30,
		stroke = 3,
	})

	-- One card per thing (it scrolls once there are more than fit).
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Size = UDim2.new(1, -24, 1, -282)
	grid.Position = UDim2.fromOffset(12, 274)
	grid.ZIndex = 3
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.CanvasSize = UDim2.new()
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.ScrollBarThickness = 14
	grid.ScrollBarImageColor3 = Color3.new(1, 1, 1)
	grid.ScrollBarImageTransparency = 0.2
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(CARD_SIZE.X, CARD_SIZE.Y)
	layout.CellPadding = UDim2.fromOffset(CARD_GAP.X, CARD_GAP.Y)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6) -- room for the cards' outline
	padding.PaddingBottom = UDim.new(0, 12)
	padding.Parent = grid
	grid.Parent = body

	-- Tapping a card: use one more copy, or put it away when every copy is in a slot.
	local function onCard(entry: any)
		local have = owned()[entry.Id] or 0
		if have == 0 then
			options.toast(options.lockedToast(entry))
			return
		end
		local current = picked()
		if kit.wornCount(current, entry.Id) < have then
			Remotes.get(options.equipRemote):FireServer(entry.Id)
			return
		end
		for slot = #current, 1, -1 do
			if current[slot] == entry.Id then
				Remotes.get(options.unequipRemote):FireServer(slot)
				return
			end
		end
	end

	for index, entry in options.list do
		local rarity = kit.rarity(entry)
		local button = UiKit.button(grid, {
			name = entry.Id,
			size = UDim2.fromOffset(CARD_SIZE.X, CARD_SIZE.Y),
			colors = UiKit.Colors.Grey,
			radius = 18,
			layoutOrder = index,
		}, function()
			onCard(entry)
		end)
		local cardBody = button.Parent :: Frame
		UiKit.text(cardBody, {
			text = string.upper(rarity.Name),
			size = UDim2.fromOffset(150, 28),
			position = UDim2.fromOffset(10, 8),
			align = Enum.TextXAlignment.Left,
			color = rarity.Color:Lerp(Color3.new(1, 1, 1), 0.25),
			maxSize = 24,
			stroke = 3,
		})
		local count = UiKit.text(cardBody, {
			text = "",
			size = UDim2.fromOffset(60, 28),
			position = UDim2.new(1, -10, 0, 8),
			anchor = Vector2.new(1, 0),
			align = Enum.TextXAlignment.Right,
			color = Color3.fromRGB(255, 235, 120),
			maxSize = 24,
			stroke = 3,
		})
		options.picture(cardBody, UDim2.fromOffset(104, 104), UDim2.new(0.5, 0, 0, 40), Vector2.new(0.5, 0), 3).set(entry)
		UiKit.text(cardBody, {
			text = entry.Name,
			size = UDim2.new(1, -14, 0, 30),
			position = UDim2.fromOffset(7, 150),
			maxSize = 25,
		})
		UiKit.text(cardBody, {
			text = kit.bonusText(entry),
			size = UDim2.new(1, -14, 0, 26),
			position = UDim2.fromOffset(7, 182),
			color = Color3.fromRGB(255, 235, 120),
			maxSize = 23,
		})
		UiKit.text(cardBody, {
			text = options.cardLine(entry),
			size = UDim2.new(1, -14, 0, 22),
			position = UDim2.fromOffset(7, 210),
			maxSize = 19,
			stroke = 2,
		})
		local status = UiKit.text(cardBody, {
			text = "",
			size = UDim2.new(1, -20, 0, 32),
			position = UDim2.new(0.5, 0, 1, -8),
			anchor = Vector2.new(0.5, 1),
			maxSize = 26,
			stroke = 3,
		})
		cards[entry.Id] = { body = cardBody, status = status, count = count }
	end

	function menu.update()
		local mine = owned()
		local current = picked()

		for index, slot in slots do
			local entry = kit.get(current[index])
			slot.picture.set(entry)
			slot.label.Text = if entry then entry.Name else "Empty"
			UiKit.setColors(slot.body, if entry then UiKit.Colors.Green else UiKit.Colors.Grey)
		end
		for index, line in statLines do
			local stat = kit.STATS[index]
			line.Text = `{stat.Emoji} {stat.Name} {percent(kit.multiplier(current, stat.Field))}`
		end

		local improve = menu.canImprove()
		UiKit.setColors(bestBody, if improve then UiKit.Colors.Yellow else UiKit.Colors.Grey)
		bestLabel.Text = if improve then `{STAR} {options.bestText}` else `{CHECK} {options.bestDoneText}`

		for _, entry in options.list do
			local card = cards[entry.Id]
			local have = mine[entry.Id] or 0
			local on = kit.wornCount(current, entry.Id)
			card.count.Text = if have > 0 then `x{have}` else ""
			if have == 0 then
				UiKit.setColors(card.body, UiKit.Colors.Grey)
				card.status.Text = `{LOCK} {options.lockedText}`
			elseif on > 0 then
				UiKit.setColors(card.body, UiKit.Colors.Green)
				card.status.Text = if have > 1 then `{CHECK} {options.usingText} {on}` else `{CHECK} {options.usingText}`
			else
				UiKit.setColors(card.body, UiKit.Colors.Purple)
				card.status.Text = options.useText
			end
		end
	end

	function menu.open()
		menu.update()
		UiKit.popIn(window)
	end

	function menu.toggle()
		if window.Visible then
			menu.close()
		else
			menu.open()
		end
	end

	for _, name in { options.ownedAttribute, options.pickedAttribute } do
		player:GetAttributeChangedSignal(name):Connect(menu.update)
	end
	menu.update()
	return menu
end

return SlotMenu
