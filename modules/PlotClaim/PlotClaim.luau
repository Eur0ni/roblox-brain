--!strict
-- Plot claiming for tycoons and base builders: each plot is a Model in Workspace.Plots with a
-- "ClaimPad" part (step on it to claim) and an optional "Spawn" part (where the owner arrives).
-- A player gets one plot. If they haven't claimed one after AUTO_CLAIM_SECONDS, they get the
-- free plot nearest to them. When they leave, the plot is released (the game clears it in
-- onReleased). Progress should be saved per player, not per plot, so any plot can rebuild it.
-- Attributes: Player "PlotId" (number, 0 = none); plot Model "PlotId" and "OwnerId".
-- From roblox-brain/modules/PlotClaim.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local AUTO_CLAIM_SECONDS = 30
local TOUCH_COOLDOWN = 0.5

type Callback = (Player, Model) -> ()

local plots: { Model } = {}
local owners: { [Model]: Player } = {}
local plotOf: { [Player]: Model } = {}
local claimPads: { [Model]: BasePart } = {}
local lastTouch: { [Player]: number } = {}
local claimedCallbacks: { Callback } = {}
local releasedCallbacks: { Callback } = {}

local PlotClaim = {}

local function livingPlayer(hit: BasePart): Player?
	local character = hit:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

function PlotClaim.getPlot(player: Player): Model?
	return plotOf[player]
end

function PlotClaim.getOwner(plot: Model): Player?
	return owners[plot]
end

function PlotClaim.byId(plotId: number): Model?
	return plots[plotId]
end

-- fn(player, plot) runs after a claim (build the player's saved base here; their data may still
-- be loading, so wait for it there if needed).
function PlotClaim.onClaimed(fn: Callback)
	table.insert(claimedCallbacks, fn)
end

-- fn(player, plot) runs when the owner leaves, before the plot becomes free (clear it here).
function PlotClaim.onReleased(fn: Callback)
	table.insert(releasedCallbacks, fn)
end

-- Moves the player to their plot's Spawn part (streams the area in first, so they don't fall
-- through a floor their client hasn't loaded).
function PlotClaim.teleportHome(player: Player)
	local plot = plotOf[player]
	local character = player.Character
	if not plot or not character then
		return
	end
	local spawn = plot:FindFirstChild("Spawn")
	local target = if spawn and spawn:IsA("BasePart") then spawn.CFrame + Vector3.new(0, 3, 0) else plot:GetPivot() + Vector3.new(0, 5, 0)
	pcall(player.RequestStreamAroundAsync, player, target.Position)
	if player.Character == character then
		character:PivotTo(target)
	end
end

function PlotClaim.claim(player: Player, plot: Model): boolean
	if plotOf[player] or owners[plot] or player.Parent ~= Players then
		return false
	end
	owners[plot] = player
	plotOf[player] = plot
	plot:SetAttribute("OwnerId", player.UserId)
	player:SetAttribute("PlotId", plot:GetAttribute("PlotId"))
	local pad = claimPads[plot]
	if pad then
		pad.Parent = nil -- hidden while owned
	end
	for _, fn in claimedCallbacks do
		task.spawn(fn, player, plot)
	end
	return true
end

local function release(player: Player)
	local plot = plotOf[player]
	if not plot then
		return
	end
	for _, fn in releasedCallbacks do
		local ok, err = pcall(fn, player, plot)
		if not ok then
			warn(`[PlotClaim] onReleased failed: {err}`)
		end
	end
	plotOf[player] = nil
	owners[plot] = nil
	plot:SetAttribute("OwnerId", 0)
	local pad = claimPads[plot]
	if pad then
		pad.Parent = plot
	end
end

local function nearestFreePlot(position: Vector3?): Model?
	local best: Model? = nil
	local bestDistance = math.huge
	for _, plot in plots do
		if not owners[plot] then
			local distance = if position then (plot:GetPivot().Position - position).Magnitude else 0
			if distance < bestDistance then
				best, bestDistance = plot, distance
			end
		end
	end
	return best
end

local function autoClaim(player: Player)
	if player.Parent ~= Players or plotOf[player] then
		return
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	local plot = nearestFreePlot(if root then root.Position else nil)
	if plot and PlotClaim.claim(player, plot) then
		PlotClaim.teleportHome(player)
	end
end

function PlotClaim.init()
	local folder = Workspace:WaitForChild("Plots")
	for _, child in folder:GetChildren() do
		if child:IsA("Model") then
			table.insert(plots, child)
		end
	end
	table.sort(plots, function(a, b)
		return a.Name < b.Name
	end)

	for id, plot in plots do
		plot:SetAttribute("PlotId", id)
		plot:SetAttribute("OwnerId", 0)
		local pad = plot:FindFirstChild("ClaimPad")
		if pad and pad:IsA("BasePart") then
			claimPads[plot] = pad
			pad.Touched:Connect(function(hit)
				local player = livingPlayer(hit)
				if not player then
					return
				end
				local now = os.clock()
				if now - (lastTouch[player] or 0) < TOUCH_COOLDOWN then
					return
				end
				lastTouch[player] = now
				PlotClaim.claim(player, plot)
			end)
		else
			warn(`[PlotClaim] {plot:GetFullName()} has no ClaimPad part`)
		end
	end

	local function onPlayerAdded(player: Player)
		player:SetAttribute("PlotId", 0)
		task.delay(AUTO_CLAIM_SECONDS, autoClaim, player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		release(player)
		lastTouch[player] = nil
	end)
end

return PlotClaim
