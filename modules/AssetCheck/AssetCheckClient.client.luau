--!strict
-- Studio only: the player's half of the dev command assetCheck (Tests/AssetCheck clones this into PlayerGui; a
-- LocalScript in ServerScriptService never runs). Finds every image, mesh, sound and animation id in use on this side,
-- loads them all, prints what doesn't work and which sounds and animations a person made, then removes itself.
-- Avatars are skipped (Roblox's and the players' own); held tools and backpacks (models inside a character) count.

local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

type Asset = { id: number, url: string, kind: string, where: string, uses: number, holder: Instance? }

-- Which properties hold which kind of asset, by class.
local PROPERTIES: { [string]: { [string]: string } } = {
	MeshPart = { MeshId = "mesh", TextureID = "image" },
	SpecialMesh = { MeshId = "mesh", TextureId = "image" },
	Decal = { Texture = "image" },
	Texture = { Texture = "image" },
	ImageLabel = { Image = "image" },
	ImageButton = { Image = "image", HoverImage = "image", PressedImage = "image" },
	Sound = { SoundId = "sound" },
	Animation = { AnimationId = "animation" },
	ParticleEmitter = { Texture = "image" },
	Beam = { Texture = "image" },
	Trail = { Texture = "image" },
	Sky = {},
	MaterialVariant = {},
	SurfaceAppearance = {},
}
for _, name in { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SunTextureId", "MoonTextureId" } do
	PROPERTIES.Sky[name] = "image"
end
for _, name in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
	PROPERTIES.MaterialVariant[name] = "image"
	PROPERTIES.SurfaceAppearance[name] = "image"
end
-- A person's sounds and animations play only in games they're shared with (lessons/sounds-belong-to-the-uploader).
local SHARED_ONLY = { sound = true, animation = true }
local KIND_BY_TYPE = { [1] = "image", [3] = "sound", [4] = "mesh", [13] = "image", [24] = "animation", [40] = "mesh" }
local MAX_LOOKUPS = 40 -- GetProductInfo calls (sounds, animations, ids in code and failures)

local player = Players.LocalPlayer
local assets: { [number]: Asset } = {}
local unreadable: { [string]: number } = {} -- class -> properties a game script isn't allowed to read

local function idOf(url: string): number?
	return tonumber(string.match(url, "^rbxassetid://(%d+)") or string.match(url, "roblox%.com/asset/%?id=(%d+)"))
end

local function add(url: unknown, kind: string, where: string, holder: Instance?)
	local id = if type(url) == "string" then idOf(url) else nil
	if not id then
		return
	end
	local asset = assets[id]
	if asset then
		asset.uses += 1
	else
		assets[id] = { id = id, url = url :: string, kind = kind, where = where, uses = 1, holder = holder }
	end
end

-- Not a player's avatar (body, accessories, Roblox's animations); a model or tool they hold is ours.
local function ours(item: Instance): boolean
	for _, other in Players:GetPlayers() do
		local character = other.Character
		if character and item:IsDescendantOf(character) then
			local top = item
			while top.Parent ~= character do
				top = top.Parent :: Instance
			end
			return top:IsA("Model") or top:IsA("Tool")
		end
	end
	return true
end

local function scan(root: Instance)
	for _, item in root:GetDescendants() do
		local properties = PROPERTIES[item.ClassName]
		if properties and ours(item) then
			for property, kind in properties do
				local ok, value = pcall(function()
					return (item :: any)[property]
				end)
				if ok then
					add(value, kind, item:GetFullName(), item)
				else -- MaterialVariant and SurfaceAppearance maps: only plugins may read them
					unreadable[item.ClassName] = (unreadable[item.ClassName] or 0) + 1
				end
			end
		end
	end
end

-- "rbxassetid://" strings in Shared's modules (Config and the shared code).
local function walk(value: any, where: string, seen: { [any]: boolean })
	if type(value) == "string" then
		add(value, "in code", where, nil)
	elseif type(value) == "table" and not seen[value] then
		seen[value] = true
		for _, inner in value do
			walk(inner, where, seen)
		end
	end
end

for _, root in { workspace, ReplicatedStorage, Lighting, MaterialService, SoundService, player:WaitForChild("PlayerGui") } do
	scan(root)
end
for _, module in ReplicatedStorage:WaitForChild("Shared"):GetDescendants() do
	if module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok then
			walk(result, module:GetFullName(), {})
		end
	end
end

-- Roblox's facts about an id (name, type, maker), asked once; nil when it doesn't know the id or the lookups ran out.
local infos: { [number]: any } = {}
local lookups = 0
local function info(id: number): any
	if infos[id] == nil and lookups < MAX_LOOKUPS then
		lookups += 1
		local ok, result = pcall(MarketplaceService.GetProductInfo, MarketplaceService, id, Enum.InfoType.Asset)
		infos[id] = if ok and type(result) == "table" then result else false
	end
	return infos[id] or nil
end

-- An id written in code has no instance: learn its kind from Roblox and make one, so it loads the right way (a mesh id
-- loaded as plain text always fails).
local HOLDERS = {
	image = { "Decal", "Texture" },
	mesh = { "SpecialMesh", "MeshId" },
	sound = { "Sound", "SoundId" },
	animation = { "Animation", "AnimationId" },
}
for _, asset in assets do
	if asset.kind == "in code" then
		local facts = info(asset.id)
		asset.kind = if facts then KIND_BY_TYPE[facts.AssetTypeId] or "in code" else "in code"
		local holder = HOLDERS[asset.kind]
		if holder then
			local made: any = Instance.new(holder[1])
			made[holder[2]] = asset.url
			asset.holder = made
		end
	end
end

-- Load everything: each holder once (it loads all its ids), the rest as text. A failure gets a second try (loading 300
-- at once once failed a picture that loads fine alone).
local status: { [number]: Enum.AssetFetchStatus } = {}
local function load(only: { [number]: boolean }?)
	local list: { any } = {}
	local listed: { [Instance]: boolean } = {}
	for id, asset in assets do
		local holder = asset.holder
		if only and not only[id] then
			continue
		elseif holder and not listed[holder] then
			listed[holder] = true
			table.insert(list, holder)
		elseif not holder then
			table.insert(list, asset.url)
		end
	end
	ContentProvider:PreloadAsync(list, function(contentId: string, fetchStatus: Enum.AssetFetchStatus)
		local id = idOf(contentId)
		if id and (not only or only[id]) then
			status[id] = fetchStatus
		end
	end)
end
local started = os.clock()
load()
local again: { [number]: boolean } = {}
for id in assets do
	if status[id] ~= Enum.AssetFetchStatus.Success then
		again[id] = true
	end
end
if next(again) then
	load(again)
end
local seconds = math.floor((os.clock() - started) * 10) / 10

local function about(asset: Asset): (string, boolean)
	local facts = info(asset.id)
	if not facts then
		return if infos[asset.id] == false then " (Roblox doesn't know this id)" else "", false
	end
	local creator = facts.Creator or {}
	-- 1 = Roblox itself; public-domain audio (APMOfficial, ProSoundEffects, DistrokidOfficial) plays in any game
	local person = creator.CreatorType == "User" and creator.CreatorTargetId ~= 1 and not facts.IsPublicDomain
	return ` "{facts.Name}" by {if creator.CreatorType == "User" then "the person" else "the group"} {creator.Name}`, person
end

local sorted: { Asset } = {}
for _, asset in assets do
	table.insert(sorted, asset)
end
table.sort(sorted, function(a, b)
	return if a.kind == b.kind then a.id < b.id else a.kind < b.kind
end)

local lines, counts, failed, toShare = {}, {}, 0, 0
local groupGame = game.CreatorType == Enum.CreatorType.Group
for _, asset in sorted do
	local loads = status[asset.id] == Enum.AssetFetchStatus.Success
	local checkCreator = not loads or SHARED_ONLY[asset.kind] or asset.kind == "in code"
	local text, byPerson = "", false
	if checkCreator then
		text, byPerson = about(asset)
	end
	counts[asset.kind] = (counts[asset.kind] or 0) + 1
	local where = `{asset.where}{if asset.uses > 1 then ` (+{asset.uses - 1} more)` else ""}`
	if not loads then
		failed += 1
		local state = if status[asset.id] then status[asset.id].Name else "no answer"
		table.insert(lines, `DOESN'T LOAD ({state}): {asset.kind} {asset.id}{text}, at {where}`)
	elseif SHARED_ONLY[asset.kind] and byPerson and not groupGame then
		toShare += 1
		table.insert(lines, `share with the ZAZR game: {asset.kind} {asset.id}{text}, at {where}`)
	end
end

local kinds = {}
for kind, n in counts do
	table.insert(kinds, `{kind} {n}`)
end
table.sort(kinds)
table.insert(lines, 1, `[AssetCheck] {#sorted} assets ({table.concat(kinds, ", ")}): {#sorted - failed} load, {failed} don't`
	.. `, {toShare} to share with the group game; loading took {seconds} s{if lookups >= MAX_LOOKUPS then "; creator lookups stopped at " .. MAX_LOOKUPS else ""}`)
local skipped = {}
for class, n in unreadable do
	table.insert(skipped, `{class}: {n} maps`)
end
if #skipped > 0 then
	table.sort(skipped)
	table.insert(lines, 2, `NOT CHECKED: pictures a game script may not read ({table.concat(skipped, ", ")}); play the game`
		.. ` in Studio and look for "Failed to load" or "not authorized" lines instead`)
end
local text = table.concat(lines, "\n[AssetCheck] ")
print(text)
player:SetAttribute("AssetCheck", text)
script:Destroy()
