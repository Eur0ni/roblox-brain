--!strict
-- Dev command assetCheck (Studio, in a playtest): every asset id the game uses and whether it works, for launch day
-- (docs/DESIGN.md 11, runbook B and step 8: run it in the ZAZR group's game once that exists).
--   Here, on the server: the ids in Config. Badges (made, switched on?), game passes and developer products (made, on
--   sale, the price Config says?). 0 = no real id yet.
--   AssetCheckClient, a LocalScript cloned into the player's PlayerGui, does the rest where pictures and sounds load:
--   every image, mesh, sound and animation in the map, ReplicatedStorage, Lighting, MaterialService, SoundService and
--   the player's menus, plus "rbxassetid://" ids written in Shared's modules. It loads each one, asks Roblox who made
--   the sounds and animations (a person's sounds and animations play only in games they're shared with), and prints its
--   list in the Output as [AssetCheck] lines a few seconds later.
--   An id that only lives inside a script outside Shared, with nothing made from it yet, can't be seen.

local BadgeService = game:GetService("BadgeService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Badges = require(ReplicatedStorage.Shared.Config.Badges)
local Monetization = require(ReplicatedStorage.Shared.Config.Monetization)
local DevTools = require(script.Parent.Parent.Util.DevTools)

local OK = "ok"

local AssetCheck = {}

local function badgeState(badgeId: number): string
	if badgeId == 0 then
		return "no id yet"
	end
	local ok, info = pcall(BadgeService.GetBadgeInfoAsync, BadgeService, badgeId)
	if not ok then
		return `{badgeId} doesn't load ({info})`
	end
	return if info.IsEnabled then OK else `{badgeId} is switched off on the dashboard`
end

local function saleState(assetId: number, price: number, infoType: Enum.InfoType): string
	if assetId == 0 then
		return "no id yet"
	end
	local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, assetId, infoType)
	if not ok then
		return `{assetId} doesn't load ({info})`
	elseif infoType == Enum.InfoType.GamePass and not info.IsForSale then
		return `{assetId} isn't on sale`
	elseif info.PriceInRobux ~= price then
		return `{assetId} costs {info.PriceInRobux} R$ on the dashboard, Config says {price}`
	end
	return OK
end

-- The Config ids' lines (and how many aren't ready).
function AssetCheck.config(): ({ string }, number)
	local lines, todo = {}, 0
	local function add(kind: string, name: string, state: string)
		if state ~= OK then
			todo += 1
		end
		table.insert(lines, `{kind} {name}: {state}`)
	end
	for _, badge in Badges.LIST do
		add("badge", badge.name, badgeState(badge.badgeId))
	end
	for _, pass in Monetization.PASSES do
		add("pass", pass.name, saleState(pass.assetId, pass.price, Enum.InfoType.GamePass))
	end
	for _, product in Monetization.PRODUCTS do
		add("product", product.name, saleState(product.assetId, product.price, Enum.InfoType.Product))
	end
	return lines, todo
end

function AssetCheck.init()
	DevTools.register("assetCheck", function(player)
		local lines, todo = AssetCheck.config()
		table.insert(lines, 1, `[AssetCheck] badges, passes, products: {#lines - todo} ready, {todo} to do`)
		local client = script.Parent:FindFirstChild("AssetCheckClient")
		if client and player then
			client:Clone().Parent = player:WaitForChild("PlayerGui")
			table.insert(lines, "[AssetCheck] pictures, meshes, sounds, animations: loading on the player's side, the list follows in the Output")
		end
		local text = table.concat(lines, "\n")
		print(text)
		return text
	end)
end

return AssetCheck
