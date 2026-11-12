--!strict
-- The rules for anything you own in stacks ("x4") and pick a few of: items, pets, tools. One kit per
-- kind of thing, shared by the server and the client, so the menus show exactly what the server does.
--
-- Owned things are counts by Id ({ paperclip = 3 }), so the save never grows. Picked things are a
-- list of up to `slots` Ids, the same Id more than once if you own it more than once. The server
-- mirrors both to Player attributes for the client: owned as "id:count,id:count", picked as
-- "id,id,id" (encodeOwned, encodeWorn; the client reads them with decodeOwned, decodeWorn).
-- Bonuses of picked things add up (+10% and +50% = x1.6), so they never explode the way multiplying
-- would. Different kits multiply with each other.
--
-- local Pets = SlotKit.new(PetConfig.Pets, 3, PetConfig.Rarities, {
--     { Field = "Coins", Emoji = "🪙", Name = "Coins" },
--     { Field = "Speed", Emoji = "⚡", Name = "Speed" },
-- })

export type Owned = { [string]: number }
export type RarityInfo = { Id: string, Name: string, Color: Color3 }
-- A stat the things can boost: each thing has a number in Field (0.1 = +10%).
export type Stat = { Field: string, Emoji: string, Name: string }

-- T is your own type. It needs Id, Name and Rarity, plus a number for each Stat's Field.
export type Kit<T> = {
	SLOTS: number,
	STATS: { Stat },
	get: (id: any) -> T?,
	rarity: (entry: T) -> RarityInfo,
	score: (entry: T) -> number,
	multiplier: (picked: { string }, field: string) -> number,
	wornCount: (picked: { string }, id: string) -> number,
	best: (owned: Owned) -> { string },
	totalScore: (picked: { string }) -> number,
	tidy: (owned: Owned, picked: { string }) -> { string },
	wear: (owned: Owned, picked: { string }, id: string) -> string,
	bonusText: (entry: T) -> string,
	encodeOwned: (owned: Owned) -> string,
	decodeOwned: (text: any) -> Owned,
	encodeWorn: (picked: { string }) -> string,
	decodeWorn: (text: any) -> { string },
}

local SlotKit = {}

local function percent(share: number): string
	return `+{math.floor(share * 100 + 0.5)}%`
end

function SlotKit.new<T>(list: { T }, slots: number, rarities: { RarityInfo }, stats: { Stat }): Kit<T>
	local entries = list :: { any }
	local kit = {} :: any
	kit.SLOTS = slots
	kit.STATS = stats

	function kit.get(id: any): any
		if typeof(id) ~= "string" then
			return nil
		end
		for _, entry in entries do
			if entry.Id == id then
				return entry
			end
		end
		return nil
	end

	function kit.rarity(entry: any): RarityInfo
		for _, rarity in rarities do
			if rarity.Id == entry.Rarity then
				return rarity
			end
		end
		return rarities[1]
	end

	-- 1 for the commonest rarity, up to #rarities for the best.
	local function rarityRank(entry: any): number
		for index, rarity in rarities do
			if rarity.Id == entry.Rarity then
				return index
			end
		end
		return 1
	end

	-- How good it is (its bonuses together): "best" and picking up new ones use it.
	function kit.score(entry: any): number
		local total = rarityRank(entry) * 0.0001 -- equal bonuses: rarer first
		for _, stat in stats do
			total += entry[stat.Field] or 0
		end
		return total
	end

	-- x this stat from the picked ones: their bonuses add up.
	function kit.multiplier(picked: { string }, field: string): number
		local bonus = 0
		for _, id in picked do
			local entry = kit.get(id)
			if entry then
				bonus += entry[field] or 0
			end
		end
		return 1 + bonus
	end

	-- How many copies of `id` are picked.
	function kit.wornCount(picked: { string }, id: string): number
		local count = 0
		for _, pickedId in picked do
			if pickedId == id then
				count += 1
			end
		end
		return count
	end

	-- The best ones to pick from what you own: up to `slots` Ids, the best first.
	function kit.best(owned: Owned): { string }
		local copies = {}
		for _, entry in entries do
			for _ = 1, math.min(owned[entry.Id] or 0, slots) do
				table.insert(copies, entry)
			end
		end
		table.sort(copies, function(a, b)
			return kit.score(a) > kit.score(b)
		end)
		local best = {}
		for index = 1, math.min(#copies, slots) do
			table.insert(best, copies[index].Id)
		end
		return best
	end

	-- The picked ones' bonuses together (to compare with kit.best).
	function kit.totalScore(picked: { string }): number
		local total = 0
		for _, id in picked do
			local entry = kit.get(id)
			if entry then
				total += kit.score(entry)
			end
		end
		return total
	end

	-- Cleans saved data on load: drops unknown Ids (removed from the config) and bad counts from
	-- `owned`, and returns the picked list without unknown Ids, copies you don't own or more than
	-- `slots` entries.
	function kit.tidy(owned: Owned, picked: { string }): { string }
		for id, count in owned do
			if not kit.get(id) or typeof(count) ~= "number" or count ~= count or count < 1 then
				owned[id] = nil
			else
				owned[id] = math.floor(count)
			end
		end
		local kept = {}
		for _, id in picked do
			if #kept < slots and kit.get(id) and kit.wornCount(kept, id) < (owned[id] or 0) then
				table.insert(kept, id)
			end
		end
		return kept
	end

	-- Picks one more copy of `id`: in a free slot, or in place of the weakest picked one if this
	-- one is better. Changes `picked`. Returns "worn", "full" (every slot holds something as good)
	-- or "none" (no copy left to pick).
	function kit.wear(owned: Owned, picked: { string }, id: string): string
		local entry = kit.get(id)
		if not entry or kit.wornCount(picked, id) >= (owned[id] or 0) then
			return "none"
		end
		if #picked < slots then
			table.insert(picked, id)
			return "worn"
		end
		local weakest, lowest = nil, math.huge
		for index, pickedId in picked do
			local other = kit.get(pickedId)
			local score = if other then kit.score(other) else -1
			if score < lowest then
				weakest, lowest = index, score
			end
		end
		if weakest and kit.score(entry) > lowest then
			picked[weakest] = id
			return "worn"
		end
		return "full"
	end

	-- One stat: "+10% ⚡ Speed". Several: "+50% ⚡  +50% 🪙".
	function kit.bonusText(entry: any): string
		local parts = {}
		local only: Stat? = nil
		for _, stat in stats do
			local share = entry[stat.Field] or 0
			if share > 0 then
				table.insert(parts, `{percent(share)} {stat.Emoji}`)
				only = stat
			end
		end
		if #parts == 1 and only then
			return `{parts[1]} {only.Name}`
		end
		return table.concat(parts, "  ")
	end

	function kit.encodeOwned(owned: Owned): string
		local parts = {}
		for _, entry in entries do
			local count = owned[entry.Id]
			if count and count > 0 then
				table.insert(parts, `{entry.Id}:{count}`)
			end
		end
		return table.concat(parts, ",")
	end

	function kit.decodeOwned(text: any): Owned
		local owned: Owned = {}
		if typeof(text) == "string" then
			for id, count in string.gmatch(text, "([^:,]+):(%d+)") do
				owned[id] = tonumber(count) or 0
			end
		end
		return owned
	end

	function kit.encodeWorn(picked: { string }): string
		return table.concat(picked, ",")
	end

	function kit.decodeWorn(text: any): { string }
		local picked = {}
		if typeof(text) == "string" then
			for id in string.gmatch(text, "[^,]+") do
				table.insert(picked, id)
			end
		end
		return picked
	end

	return kit :: Kit<T>
end

return SlotKit
