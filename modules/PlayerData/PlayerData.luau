--!strict
-- Loads, holds and saves each player's data with ProfileStore: session locked (only one server
-- can hold a player's data at a time), autosaved, saved on leave and on shutdown. Without
-- DataStore access (an unpublished place in Studio) ProfileStore uses an in-memory mock, so the
-- game still runs but nothing is kept; this module warns about that once.
--
-- From roblox-brain/modules/PlayerData (first used in HauntedHouseBLOX). The game's own fields
-- live in DataTemplate.luau next to this file.

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local DataTemplate = require(script.Parent.DataTemplate)

export type Data = DataTemplate.Data
type Callback = (Player, Data) -> ()

local PURCHASE_HISTORY_SIZE = 50 -- recent developer product PurchaseIds kept per player
local PURCHASE_SAVE_TIMEOUT = 30 -- seconds to wait for a purchase to be saved

local store = ProfileStore.New(DataTemplate.STORE_NAME, DataTemplate.TEMPLATE)
type Profile = typeof(assert(store:StartSessionAsync(""))) -- type only; never called

local profiles: { [Player]: Profile } = {}
local loadedCallbacks: { Callback } = {}
local releasingCallbacks: { Callback } = {}

local PlayerData = {}

-- The player's data while their session is active, otherwise nil. Always handle nil.
function PlayerData.get(player: Player): Data?
	local profile = profiles[player]
	if profile and profile:IsActive() then
		return profile.Data
	end
	return nil
end

-- Calls fn for every player whose data is loaded.
function PlayerData.forEach(fn: Callback)
	for player, profile in profiles do
		if profile:IsActive() then
			fn(player, profile.Data)
		end
	end
end

-- fn runs (in its own thread) after a player's data has loaded.
function PlayerData.onLoaded(fn: Callback)
	table.insert(loadedCallbacks, fn)
end

-- fn runs right before a leaving player's data is saved for the last time. It must not yield.
function PlayerData.onReleasing(fn: Callback)
	table.insert(releasingCallbacks, fn)
end

-- Developer product receipts (the ProfileStore pattern): grants a purchase at most once, and
-- only says PurchaseGranted once its PurchaseId is saved. `grant` changes the data and must not
-- yield; if it errors, nothing is granted and Roblox retries later. Yields until the save is done.
function PlayerData.processPurchase(player: Player, purchaseId: string, grant: (Data) -> ()): Enum.ProductPurchaseDecision
	-- Roblox sends a waiting receipt as soon as a player joins, while their data may still be loading (after a fast
	-- rejoin the old server has to let go first): wait for it instead of turning the receipt away until next time.
	while profiles[player] == nil and player.Parent == Players do
		task.wait()
	end
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local history = profile.Data.purchaseHistory
	if not table.find(history, purchaseId) then
		while #history >= PURCHASE_HISTORY_SIZE do
			table.remove(history, 1)
		end
		table.insert(history, purchaseId)
		local ok, err = pcall(grant, profile.Data)
		if not ok then
			warn(`[PlayerData] Granting a purchase failed: {err}`) -- (no ids: the live Error Report counts equal texts as one)
			table.remove(history, table.find(history, purchaseId) :: number)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
	end

	local function saved(): boolean
		local last = profile.LastSavedData
		return last ~= nil and table.find(last.purchaseHistory or {}, purchaseId) ~= nil
	end
	if saved() then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local done = false
	local connection = profile.OnAfterSave:Connect(function()
		done = saved()
	end)
	profile:Save()
	local deadline = os.clock() + PURCHASE_SAVE_TIMEOUT
	while not done and profile:IsActive() and os.clock() < deadline do
		task.wait()
	end
	connection:Disconnect()
	return if done then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
end

-- Makes a loaded profile the player's (nil: forgets it). If another server takes the data over (session lock), this
-- server stops using it (get() returns nil) and sends the player away; a shutdown kicks everyone by itself. Tests use
-- it with a stand-in player and a profile from a mock store.
function PlayerData.track(player: Player, profile: Profile?)
	profiles[player] = profile
	if profile then
		profile.OnSessionEnd:Connect(function()
			if player.Parent == Players and not ProfileStore.IsClosing then
				player:Kick("Your data was loaded on another server. Please rejoin.")
			end
		end)
	end
end

local function onPlayerAdded(player: Player)
	local profile = store:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		if player.Parent == Players then
			player:Kick("Your data couldn't be loaded. Please rejoin.")
		end
		return
	end

	profile:AddUserId(player.UserId) -- GDPR: lets Roblox find this player's data
	profile:Reconcile() -- fills in fields added to TEMPLATE since this save was made
	profile.OnSave:Connect(function()
		profile.Data.lastOnline = os.time()
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	DataTemplate.migrate(profile.Data)
	PlayerData.track(player, profile)
	for _, fn in loadedCallbacks do
		task.spawn(fn, player, profile.Data)
	end
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile == nil then
		return
	end
	profiles[player] = nil
	for _, fn in releasingCallbacks do
		local ok, err = pcall(fn, player, profile.Data)
		if not ok then
			warn(`[PlayerData] Releasing callback failed: {err}`)
		end
	end
	if profile:IsActive() then
		profile:EndSession()
	end
end

-- Call LAST in the server's start script, after every other module registered its callbacks.
-- (ProfileStore saves everyone on shutdown by itself, so no BindToClose is needed here.)
function PlayerData.init()
	if ProfileStore.DataStoreState ~= "Access" then
		task.delay(5, function()
			if ProfileStore.DataStoreState ~= "Access" then
				warn(
					"[PlayerData] DataStores are unavailable, so progress is NOT saved this session. "
						.. "To enable: publish the place, then Game Settings > Security > "
						.. '"Enable Studio Access to API Services".'
				)
			end
		end)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlayerData
