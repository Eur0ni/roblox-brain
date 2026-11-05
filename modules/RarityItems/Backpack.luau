--!strict
-- Items on the server: the backpack, the item slots and boxes. The server rolls every box and
-- checks every request; the client only says what it wants.
-- From roblox-brain/modules/RarityItems (first used in Airplanes, boss boxes).
--
--   Backpack.openBox(player)      roll a box: the item goes in the backpack, worn right away if a
--                                 slot is free or it beats the weakest worn item; "BoxOpened"
--                                 (itemId, worn) tells the player
--   Backpack.give(player, id, n)  put items in the backpack (rewards, tests)
--   Backpack.onChanged(fn)        fn(player, data) after any change: recalculate your stats here
-- Remotes (add them to Remotes.luau): "BoxOpened" (server -> client), "EquipItem" (itemId),
-- "UnequipItem" (slot), "EquipBestItems" ().
-- Player attributes for the client: "Items" and "EquippedItems" (Items.encodeOwned/encodeWorn).
-- Data fields (DataTemplate): items = {} (Id -> count), equippedItems = {} (worn Ids).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Items)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerData = require(script.Parent.Data.PlayerData)
local RateLimit = require(script.Parent.Util.RateLimit)
local DevTools = require(script.Parent.Util.DevTools)

type Data = PlayerData.Data

local Backpack = {}

local random = Random.new()
local changedCallbacks: { (Player, Data) -> () } = {}

function Backpack.onChanged(fn: (Player, Data) -> ())
	table.insert(changedCallbacks, fn)
end

local function changed(player: Player, data: Data)
	player:SetAttribute("Items", Items.encodeOwned(data.items))
	player:SetAttribute("EquippedItems", Items.encodeWorn(data.equippedItems))
	for _, fn in changedCallbacks do
		task.spawn(fn, player, data)
	end
end

local function notify(player: Player, text: string)
	Remotes.get("Notify"):FireClient(player, text)
end

-- Wears one more copy of `itemId`: in a free slot, or in place of the weakest worn item if this
-- one is better. Returns "worn", "full" (every slot holds something as good) or "none" (no copy
-- left in the backpack).
local function wear(data: Data, itemId: string): string
	local item = Items.get(itemId)
	if not item or Items.wornCount(data.equippedItems, itemId) >= (data.items[itemId] or 0) then
		return "none"
	end
	if #data.equippedItems < Items.SLOTS then
		table.insert(data.equippedItems, itemId)
		return "worn"
	end
	local slot, lowest = nil, math.huge
	for index, id in data.equippedItems do
		local worn = Items.get(id)
		local score = if worn then Items.score(worn) else -1
		if score < lowest then
			slot, lowest = index, score
		end
	end
	if slot and Items.score(item) > lowest then
		data.equippedItems[slot] = itemId
		return "worn"
	end
	return "full"
end

function Backpack.give(player: Player, itemId: string, count: number?): boolean
	local data = PlayerData.get(player)
	if not data or not Items.get(itemId) then
		return false
	end
	data.items[itemId] = (data.items[itemId] or 0) + (count or 1)
	wear(data, itemId)
	changed(player, data)
	return true
end

-- Opens one box for this player. `rarityId` forces the rarity (tests only). Returns the item's Id.
function Backpack.openBox(player: Player, rarityId: string?): string?
	local data = PlayerData.get(player)
	if not data then
		return nil
	end
	local itemId = Items.roll(random, rarityId)
	data.items[itemId] = (data.items[itemId] or 0) + 1
	local worn = wear(data, itemId) == "worn"
	changed(player, data)
	Remotes.get("BoxOpened"):FireClient(player, itemId, worn)
	return itemId
end

function Backpack.equip(player: Player, itemId: string)
	local data = PlayerData.get(player)
	local item = Items.get(itemId)
	if not data or not item then
		return
	end
	local result = wear(data, itemId)
	if result == "full" then
		notify(player, `All {Items.SLOTS} slots are full! Tap a worn item to take it off.`)
	elseif result == "none" then
		notify(player, if (data.items[itemId] or 0) > 0
			then `You're already wearing every {item.Name} you have.`
			else `You don't have the {item.Name} yet!`)
	end
	changed(player, data)
end

function Backpack.unequip(player: Player, slot: number)
	local data = PlayerData.get(player)
	if not data or not data.equippedItems[slot] then
		return
	end
	table.remove(data.equippedItems, slot)
	changed(player, data)
end

function Backpack.equipBest(player: Player)
	local data = PlayerData.get(player)
	if not data then
		return
	end
	data.equippedItems = Items.best(data.items)
	changed(player, data)
end

function Backpack.init()
	PlayerData.onLoaded(function(player, data)
		data.equippedItems = Items.tidy(data.items, data.equippedItems)
		changed(player, data)
	end)

	local limit = RateLimit.new(5, 8)
	Remotes.get("EquipItem").OnServerEvent:Connect(function(player, itemId)
		if limit.allow(player) and typeof(itemId) == "string" and #itemId <= 40 then
			Backpack.equip(player, itemId)
		end
	end)
	Remotes.get("UnequipItem").OnServerEvent:Connect(function(player, slot)
		if not limit.allow(player) or typeof(slot) ~= "number" or slot ~= slot then
			return
		end
		if slot % 1 == 0 and slot >= 1 and slot <= Items.SLOTS then
			Backpack.unequip(player, slot)
		end
	end)
	Remotes.get("EquipBestItems").OnServerEvent:Connect(function(player)
		if limit.allow(player) then
			Backpack.equipBest(player)
		end
	end)

	-- Tests (Studio only, through ServerStorage.DevTools)
	DevTools.register("openBox", function(player, rarityId)
		return Backpack.openBox(player, if typeof(rarityId) == "string" then rarityId else nil) or false
	end)
	DevTools.register("giveItem", function(player, itemId, count)
		return Backpack.give(player, tostring(itemId), math.clamp(math.floor(tonumber(count) or 1), 1, 1000))
	end)
	DevTools.register("equipItem", function(player, itemId)
		Backpack.equip(player, tostring(itemId))
		return player:GetAttribute("EquippedItems")
	end)
	DevTools.register("unequipItem", function(player, slot)
		Backpack.unequip(player, tonumber(slot) or 1)
		return player:GetAttribute("EquippedItems")
	end)
	DevTools.register("equipBestItems", function(player)
		Backpack.equipBest(player)
		return player:GetAttribute("EquippedItems")
	end)
end

return Backpack
