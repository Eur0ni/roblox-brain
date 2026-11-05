--!strict
-- Item rules shared by the server and the client, so the menu shows exactly what the server uses.
-- Owned items are counts by item Id ({ paperclip = 3 }); worn items are a list of up to
-- ItemConfig.Slots Ids (the same Id more than once if you own it more than once). The server
-- mirrors both to Player attributes: "Items" ("id:count,...") and "EquippedItems" ("id,id,id").
-- From roblox-brain/modules/RarityItems (first used in Airplanes, boss boxes).

local ItemConfig = require(script.Parent.Config.ItemConfig)

export type Owned = { [string]: number }

local Items = {}

Items.SLOTS = ItemConfig.Slots

function Items.get(id: any): ItemConfig.Item?
	if typeof(id) ~= "string" then
		return nil
	end
	for _, item in ItemConfig.Items do
		if item.Id == id then
			return item
		end
	end
	return nil
end

function Items.rarity(item: ItemConfig.Item): ItemConfig.Rarity
	for _, rarity in ItemConfig.Rarities do
		if rarity.Id == item.Rarity then
			return rarity
		end
	end
	return ItemConfig.Rarities[1]
end

-- 1 for the commonest rarity, up to #Rarities for the best.
function Items.rarityRank(item: ItemConfig.Item): number
	for index, rarity in ItemConfig.Rarities do
		if rarity.Id == item.Rarity then
			return index
		end
	end
	return 1
end

-- How good an item is: its bonuses together (equal bonuses: the rarer one first).
function Items.score(item: ItemConfig.Item): number
	local total = 0
	for _, share in item.Bonuses do
		total += share
	end
	return total + Items.rarityRank(item) * 0.0001
end

-- The % chance a box has this item: its rarity's chance, shared by the items of that rarity.
function Items.chance(item: ItemConfig.Item): number
	local same = 0
	for _, other in ItemConfig.Items do
		if other.Rarity == item.Rarity then
			same += 1
		end
	end
	return Items.rarity(item).Chance / math.max(same, 1)
end

-- x `stat` from these worn items: their bonuses add up (+10% and +50% = x1.6).
function Items.multiplier(worn: { string }, stat: string): number
	local bonus = 0
	for _, id in worn do
		local item = Items.get(id)
		if item then
			bonus += item.Bonuses[stat] or 0
		end
	end
	return 1 + bonus
end

function Items.wornCount(worn: { string }, id: string): number
	local count = 0
	for _, wornId in worn do
		if wornId == id then
			count += 1
		end
	end
	return count
end

-- The best items to wear from what you own: up to SLOTS Ids, the best first.
function Items.best(owned: Owned): { string }
	local copies: { ItemConfig.Item } = {}
	for _, item in ItemConfig.Items do
		for _ = 1, math.min(owned[item.Id] or 0, Items.SLOTS) do
			table.insert(copies, item)
		end
	end
	table.sort(copies, function(a, b)
		return Items.score(a) > Items.score(b)
	end)
	local best = {}
	for index = 1, math.min(#copies, Items.SLOTS) do
		table.insert(best, copies[index].Id)
	end
	return best
end

-- The worn items' scores together (compare with Items.best for a "Wear best" badge).
function Items.totalScore(worn: { string }): number
	local total = 0
	for _, id in worn do
		local item = Items.get(id)
		if item then
			total += Items.score(item)
		end
	end
	return total
end

-- Cleans saved items on load: drops unknown Ids and bad counts from `owned` (changes it), and
-- returns the worn list without unknown Ids, copies you don't own or more than SLOTS items.
function Items.tidy(owned: Owned, worn: { string }): { string }
	for id, count in owned do
		if not Items.get(id) or typeof(count) ~= "number" or count ~= count or count < 1 then
			owned[id] = nil
		else
			owned[id] = math.floor(count)
		end
	end
	local kept = {}
	for _, id in worn do
		if #kept < Items.SLOTS and Items.get(id) and Items.wornCount(kept, id) < (owned[id] or 0) then
			table.insert(kept, id)
		end
	end
	return kept
end

-- Opens a box: a rarity by its Chance, then one item of that rarity. `rarityId` forces the
-- rarity (tests). Server only: the client never rolls.
function Items.roll(random: Random, rarityId: string?): string
	local rarity: ItemConfig.Rarity? = nil
	for _, candidate in ItemConfig.Rarities do
		if candidate.Id == rarityId then
			rarity = candidate
		end
	end
	if not rarity then
		local total = 0
		for _, candidate in ItemConfig.Rarities do
			total += candidate.Chance
		end
		local roll = random:NextNumber() * total
		for _, candidate in ItemConfig.Rarities do
			roll -= candidate.Chance
			if roll < 0 then
				rarity = candidate
				break
			end
		end
		rarity = rarity or ItemConfig.Rarities[1]
	end
	local pool = {}
	for _, item in ItemConfig.Items do
		if item.Rarity == (rarity :: ItemConfig.Rarity).Id then
			table.insert(pool, item.Id)
		end
	end
	if #pool == 0 then
		return ItemConfig.Items[1].Id -- a rarity without items (a config mistake): never no item
	end
	return pool[random:NextInteger(1, #pool)]
end

-- The Player attributes ------------------------------------------------------------------

function Items.encodeOwned(owned: Owned): string
	local parts = {}
	for _, item in ItemConfig.Items do
		local count = owned[item.Id]
		if count and count > 0 then
			table.insert(parts, `{item.Id}:{count}`)
		end
	end
	return table.concat(parts, ",")
end

function Items.decodeOwned(text: any): Owned
	local owned: Owned = {}
	if typeof(text) == "string" then
		for id, count in string.gmatch(text, "([^:,]+):(%d+)") do
			owned[id] = tonumber(count) or 0
		end
	end
	return owned
end

function Items.encodeWorn(worn: { string }): string
	return table.concat(worn, ",")
end

function Items.decodeWorn(text: any): { string }
	local worn = {}
	if typeof(text) == "string" then
		for id in string.gmatch(text, "[^,]+") do
			table.insert(worn, id)
		end
	end
	return worn
end

return Items
