--!strict
-- Every game pass and developer product in this game. `assetId` is the id from the Creator
-- Dashboard; 0 means it isn't created yet: the shop should hide it, and it can't be bought.
-- Shared (src/shared/Config/Monetization.luau): the shop UI reads it, the server grants purchases.
-- From roblox-brain/modules/Purchases. Replace the examples with this game's items.

export type Pass = {
	key: string, -- the player attribute "Pass_<key>" is true when owned
	assetId: number,
	name: string,
	icon: string,
	price: number, -- Robux, shown before the prompt (the real price comes from Roblox)
	text: string,
}

export type Product = {
	key: string,
	assetId: number,
	group: string, -- which ReceiptProcessor handler grants it, e.g. "coins"
	name: string,
	icon: string,
	price: number,
	text: string,
	minutes: number?, -- example field: coin packs pay this many minutes of the player's income
	minAmount: number?, -- example field: never less than this
}

local Monetization = {}

local PASSES: { Pass } = {
	{ key = "double_coins", assetId = 0, name = "2x Coins", icon = "💰", price = 399, text = "All coin income x2." },
}

local PRODUCTS: { Product } = {
	{ key = "coins_small", assetId = 0, group = "coins", name = "Pocket of Coins", icon = "💰", price = 49, text = "20 minutes of income", minutes = 20, minAmount = 500 },
	{ key = "coins_big", assetId = 0, group = "coins", name = "Chest of Coins", icon = "💎", price = 449, text = "4 hours of income", minutes = 240, minAmount = 8000 },
}

Monetization.PASSES = PASSES
Monetization.PRODUCTS = PRODUCTS

function Monetization.pass(key: string): Pass?
	for _, pass in PASSES do
		if pass.key == key then
			return pass
		end
	end
	return nil
end

function Monetization.product(key: string): Product?
	for _, product in PRODUCTS do
		if product.key == key then
			return product
		end
	end
	return nil
end

function Monetization.productByAssetId(assetId: number): Product?
	if assetId == 0 then
		return nil
	end
	for _, product in PRODUCTS do
		if product.assetId == assetId then
			return product
		end
	end
	return nil
end

return Monetization
