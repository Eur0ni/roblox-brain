--!strict
-- The items, their rarities and the number of slots. The only file a game changes.
-- Item and rarity ids are saved in player data: never rename one.
-- Emoji: Unicode 12 or older (newer ones render blank in Roblox).
-- Boxes must be EARNED. Selling a box (or anything that changes the chances) for Robux makes it a
-- paid random item with extra Roblox rules: show every chance, block it where PolicyService says
-- ArePaidRandomItemsRestricted (see the roblox-monetization skill).

export type Rarity = {
	Id: string,
	Name: string,
	Chance: number, -- % chance a box has this rarity (all of them add up to 100)
	Color: Color3,
}

export type Item = {
	Id: string,
	Name: string,
	Emoji: string, -- shown until the item has its own picture
	Image: string, -- "rbxassetid://..." or ""
	Rarity: string, -- a Rarities Id
	-- Stat name -> +share while worn (0.1 = +10%). The worn items' bonuses ADD UP per stat
	-- (3 x +100% = x4), so they never explode the way multiplying would.
	Bonuses: { [string]: number },
}

local ItemConfig = {}

ItemConfig.Slots = 3 -- items worn at once (the same item more than once if you own copies)

-- Commonest first, best last.
ItemConfig.Rarities = {
	{ Id = "rare", Name = "Rare", Chance = 50, Color = Color3.fromRGB(60, 160, 255) },
	{ Id = "epic", Name = "Epic", Chance = 30, Color = Color3.fromRGB(175, 85, 255) },
	{ Id = "legendary", Name = "Legendary", Chance = 15, Color = Color3.fromRGB(255, 180, 30) },
	{ Id = "mythic", Name = "Mythic", Chance = 5, Color = Color3.fromRGB(255, 60, 150) },
} :: { Rarity }

-- Example items (Airplanes' first four). Use your game's own stat names.
ItemConfig.Items = {
	{ Id = "paperclip", Name = "Paper Clip Charm", Emoji = "📎", Image = "", Rarity = "rare", Bonuses = { Power = 0.1 } },
	{ Id = "foldedstar", Name = "Folded Star", Emoji = "⭐", Image = "", Rarity = "epic", Bonuses = { Wins = 0.25 } },
	{ Id = "firefeather", Name = "Fire Feather", Emoji = "🔥", Image = "", Rarity = "legendary", Bonuses = { Power = 0.5, Wins = 0.5 } },
	{ Id = "goldenwings", Name = "Golden Wings", Emoji = "🦅", Image = "", Rarity = "mythic", Bonuses = { Power = 1, Wins = 1 } },
} :: { Item }

return ItemConfig
