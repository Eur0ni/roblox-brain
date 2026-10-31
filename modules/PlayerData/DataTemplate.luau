--!strict
-- What each player saves in THIS game. Edit this file per game; PlayerData.luau stays the same.
-- Every field in TEMPLATE is filled in for old saves too (ProfileStore's Reconcile), so adding a
-- field is safe. Renaming or changing the meaning of a field needs a migrate step.

export type Data = {
	version: number,
	coins: number, -- the main currency (rename per game)
	purchaseHistory: { string }, -- needed by Purchases: recent developer product PurchaseIds
	passes: { [string]: boolean }, -- needed by Purchases: game passes owned, last known from Roblox
	lastOnline: number, -- os.time() of the last save
}

local DataTemplate = {}

-- Changing STORE_NAME starts everyone from zero. Only change it before launch.
DataTemplate.STORE_NAME = "PlayerData_v1"
DataTemplate.VERSION = 1

local TEMPLATE: Data = {
	version = DataTemplate.VERSION,
	coins = 0,
	purchaseHistory = {},
	passes = {},
	lastOnline = 0,
}
DataTemplate.TEMPLATE = TEMPLATE

-- Runs once on every load. When VERSION goes up, add a step, e.g.:
--   if data.version < 2 then data.coins = math.floor(data.coins) end
function DataTemplate.migrate(data: Data)
	data.version = DataTemplate.VERSION
end

return DataTemplate
