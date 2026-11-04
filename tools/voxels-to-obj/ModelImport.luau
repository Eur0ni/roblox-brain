--!strict
-- Finishes a model imported with Studio's 3D Importer from voxels_to_obj.ps1, so it can be saved
-- into the game's assets/ folder. Copy it to the game's tools/ (synced to ServerStorage.Tools).
-- Select the imported model (it lands inside Workspace.Scene; selecting Scene is fine), then in
-- the Command Bar (Edit mode):
--   require(game.ServerStorage.Tools.ModelImport:Clone()).prepare("green")
--
-- It moves the model out of Scene and names it after the id; makes "Neon_rrggbb" parts Neon in
-- that colour (no texture); turns "Point_<Name>" marker parts into attachments (HitPoint, Grip,
-- TrailLeft, ...) and the pivot (Point_Pivot, else the bottom centre); sets the PrimaryPart (the
-- biggest brick part); and sets Anchored, CanCollide off, CollisionFidelity Box, CastShadow on.
-- Also for a .glb made ready with tools/prep-glb: "C_rrggbb" parts get that colour.
-- Then: right-click the model -> Save to File... -> assets/<Category>/<id>.rbxm.

local Selection = game:GetService("Selection")

local ModelImport = {}

-- The selected model. Import 3D puts imports inside a "Scene" model
-- (lessons/import-3d-scene-wrapper): selecting Scene picks the one model inside it, and the
-- model is moved out to the Workspace (an empty Scene is deleted). three.js .glb files call it
-- "AuxScene" instead.
local function isSceneWrapper(instance: Instance): boolean
	return instance:IsA("Model") and (instance.Name == "Scene" or instance.Name == "AuxScene")
end

local function selectedModel(): Model
	local picked = Selection:Get()[1]
	assert(picked, "Select the imported model first (click it in the Explorer, inside Workspace.Scene).")
	local model: Model? = if picked:IsA("Model") then picked else picked:FindFirstAncestorOfClass("Model")
	assert(model, "The selection isn't a model. Select the imported model in the Explorer.")
	local chosen = model :: Model
	if isSceneWrapper(chosen) then
		local inner = chosen:FindFirstChildWhichIsA("Model")
		if inner and #chosen:GetChildren() == 1 then
			chosen = inner
		end
	end
	local scene = chosen.Parent
	if scene and scene ~= workspace and isSceneWrapper(scene) then
		chosen.Parent = workspace
		if #scene:GetChildren() == 0 then
			scene:Destroy()
		end
	end
	return chosen
end

function ModelImport.prepare(id: string): string
	local model = selectedModel()
	local points: { [string]: Vector3 } = {}
	local primary: BasePart? = nil
	local biggest = 0
	local neon = 0
	for _, part in model:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end
		local pointName = string.match(part.Name, "Point_(%w+)")
		if pointName then
			points[pointName] = part.Position
			part:Destroy()
			continue
		end
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CastShadow = true
		pcall(function()
			(part :: any).CollisionFidelity = Enum.CollisionFidelity.Box
		end)
		-- "C_rrggbb": a plain colour piece from tools/prep-glb (the importer drops .glb colours).
		local colourHex = string.match(part.Name, "C_(%x%x%x%x%x%x)$")
		if colourHex then
			part.Color = Color3.fromHex(colourHex)
			part.Material = Enum.Material.Plastic
			pcall(function()
				(part :: any).TextureID = ""
			end)
			for _, child in part:GetChildren() do
				if child:IsA("SurfaceAppearance") then
					child:Destroy()
				end
			end
		end
		local hex = string.match(part.Name, "Neon_(%x%x%x%x%x%x)")
		if hex then
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromHex(hex)
			part.CastShadow = false
			pcall(function()
				(part :: any).TextureID = ""
			end)
			for _, child in part:GetChildren() do
				if child:IsA("SurfaceAppearance") then
					child:Destroy()
				end
			end
			neon += 1
		else
			local volume = part.Size.X * part.Size.Y * part.Size.Z
			if volume > biggest then
				biggest = volume
				primary = part
			end
		end
	end
	assert(primary, "No brick parts found in the model.")
	local root = primary :: BasePart

	model.Name = id
	-- Rojo drops PrimaryPart from .rbxm files (lessons/rojo-rbxm-loses-primarypart). The root is
	-- the biggest brick part, but a Neon piece can be bigger, so a loader must pick the part
	-- holding the pivot (set below), not simply the biggest part.
	model.PrimaryPart = root
	local pivot = points.Pivot
	if not pivot then
		local box, size = model:GetBoundingBox()
		pivot = box.Position - Vector3.new(0, size.Y / 2, 0)
	end
	root.PivotOffset = root.CFrame:ToObjectSpace(CFrame.new(pivot :: Vector3))

	local made = {}
	for name, position in points do
		if name ~= "Pivot" then
			local old = root:FindFirstChild(name)
			if old then
				old:Destroy()
			end
			local attachment = Instance.new("Attachment")
			attachment.Name = name
			attachment.Position = root.CFrame:PointToObjectSpace(position)
			attachment.Parent = root
			table.insert(made, name)
		end
	end
	table.sort(made)

	Selection:Set({ model })
	return `Done: {id} ({neon} Neon parts, attachments: {if #made > 0 then table.concat(made, ", ") else "none"}). `
		.. `Now right-click it -> Save to File... -> assets/<Category>/{id}.rbxm`
end

return ModelImport
