--!strict
-- Client-only model effects, driven by tags the server puts on models (FxMarkers):
--   FxSparkles  (a BasePart)   four-point star sparkles floating inside its box
--   FxOrbitRing (an Attachment) a glowing ring (two curved Beams and beads) turning around it
--   FxBob       (a BasePart)   floats gently up and down around its resting place (shards)
-- Effects run only within NEAR studs of the camera (made when near, destroyed when far), and
-- sparkles thin out on low graphics quality. ModelFx.sparkles() also makes a one-off emitter,
-- e.g. behind a flying plane. Call ModelFx.init() once from the client start script.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local FxMarkers = require(ReplicatedStorage.Shared.FxMarkers)

-- Settings
local NEAR = 180 -- studs from the camera
local CHECK_EVERY = 0.5 -- seconds between "who is near" checks
local SPARKLE_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds" -- a four-point star
local RING_WIDTH = 0.25
local RING_BEADS = 3 -- glowing balls riding on each ring, so you can see it turn

local ModelFx = {}

type Ring = { hub: BasePart, angle: number, speed: number, tilt: number }
-- Bobbing starts from the part's own resting place, never the live model pivot
-- (roblox-brain lessons/client-motion-drift).
type Bob = { rest: CFrame, amplitude: number, speed: number, phase: number }

local folder: Folder
local sparkleZones: { [BasePart]: ParticleEmitter | false } = {}
local rings: { [Attachment]: Ring | false } = {}
local bobs: { [BasePart]: Bob | false } = {}

-- 1 on high graphics quality, down to 0.3 on the lowest ("Automatic" counts as high).
function ModelFx.rateScale(): number
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if not ok or typeof(level) ~= "EnumItem" or level == Enum.SavedQualitySetting.Automatic then
		return 1
	end
	return math.clamp(level.Value / 10, 0.3, 1)
end

-- A sparkle emitter (not parented). Parented to a part it fills the part's box; parented to a
-- moving part it leaves sparkles behind.
function ModelFx.sparkles(color: Color3, rate: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Sparkles"
	emitter.Texture = SPARKLE_TEXTURE
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.55, 0.25), -- 0.3 to 0.8 studs
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(1, 2)
	emitter.Rate = rate * ModelFx.rateScale()
	emitter.Speed = NumberRange.new(0.2, 0.8)
	emitter.SpreadAngle = Vector2.new(360, 360)
	emitter.RotSpeed = NumberRange.new(-40, 40)
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter:SetAttribute("BaseRate", rate)
	return emitter
end

local function number(instance: Instance, name: string, default: number): number
	local value = instance:GetAttribute(name)
	return if typeof(value) == "number" then value else default
end

local function color(instance: Instance, name: string): Color3
	local value = instance:GetAttribute(name)
	return if typeof(value) == "Color3" then value else Color3.new(1, 1, 1)
end

-- A smooth glowing ring: two Beams bent into half circles (4/3 x radius makes a Bezier curve
-- close to a half circle), plus a few Neon beads riding on it. A row of small parts reads as
-- loose dots, not a ring (roblox-brain lessons/glowing-rings-from-beams).
local function makeRing(anchor: Attachment): Ring
	local radius = number(anchor, "Radius", 6)
	local tint = color(anchor, "Color")
	local hub = Instance.new("Part")
	hub.Name = "OrbitRing"
	hub.Anchored = true
	hub.CanCollide = false
	hub.CanQuery = false
	hub.CanTouch = false
	hub.Transparency = 1
	hub.Size = Vector3.one * 0.2
	hub.CFrame = anchor.WorldCFrame

	-- Both ends with their Axis (X) along +Z, so CurveSize bends the beams around the hub.
	local ends: { Attachment } = {}
	for _, side in { 1, -1 } do
		local point = Instance.new("Attachment")
		point.CFrame = CFrame.fromMatrix(Vector3.new(side * radius, 0, 0), Vector3.zAxis, Vector3.yAxis)
		point.Parent = hub
		table.insert(ends, point)
	end
	for _, sign in { 1, -1 } do
		local beam = Instance.new("Beam")
		beam.Attachment0 = ends[1]
		beam.Attachment1 = ends[2]
		beam.CurveSize0 = sign * radius * 4 / 3
		beam.CurveSize1 = -sign * radius * 4 / 3
		beam.Color = ColorSequence.new(tint)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0 = RING_WIDTH
		beam.Width1 = RING_WIDTH
		beam.FaceCamera = true
		beam.Segments = 24
		beam.Parent = hub
	end

	for i = 1, RING_BEADS do
		local angle = i / RING_BEADS * 2 * math.pi
		local bead = Instance.new("Part")
		bead.Name = "Bead"
		bead.Shape = Enum.PartType.Ball
		bead.Anchored = false
		bead.Massless = true
		bead.CanCollide = false
		bead.CanQuery = false
		bead.CanTouch = false
		bead.CastShadow = false
		bead.Material = Enum.Material.Neon
		bead.Color = tint
		bead.Size = Vector3.one * 0.6
		bead.CFrame = hub.CFrame * CFrame.Angles(0, angle, 0) * CFrame.new(radius, 0, 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hub
		weld.Part1 = bead
		weld.Parent = bead
		bead.Parent = hub
	end
	hub.Parent = folder
	return {
		hub = hub,
		angle = 0,
		speed = math.rad(number(anchor, "Speed", 25)),
		tilt = math.rad(number(anchor, "Tilt", 10)),
	}
end

local function makeBob(part: BasePart): Bob
	return {
		rest = part.CFrame,
		amplitude = number(part, "Amplitude", 0.3),
		speed = number(part, "Speed", 1.6),
		phase = math.random() * math.pi * 2,
	}
end

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Attachment") then
		return instance.WorldPosition
	end
	return nil
end

-- Turns effects on near the camera and off further away (and for things that left the world).
local function refresh()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local scale = ModelFx.rateScale()
	local function isNear(instance: Instance): boolean
		local position = positionOf(instance)
		return position ~= nil and instance:IsDescendantOf(Workspace) and (position - eye).Magnitude < NEAR
	end

	for zone, emitter in sparkleZones do
		local near = isNear(zone)
		if near and not emitter then
			local made = ModelFx.sparkles(color(zone, "Color"), number(zone, "Rate", 3))
			made.Parent = zone
			sparkleZones[zone] = made
		elseif not near and emitter then
			emitter:Destroy()
			sparkleZones[zone] = false
		elseif emitter then
			emitter.Rate = number(emitter, "BaseRate", 3) * scale
		end
	end
	for anchor, ring in rings do
		local near = isNear(anchor)
		if near and not ring then
			rings[anchor] = makeRing(anchor)
		elseif not near and ring then
			ring.hub:Destroy()
			rings[anchor] = false
		end
	end
	for part, bob in bobs do
		local near = isNear(part)
		if near and not bob then
			bobs[part] = makeBob(part)
		elseif not near and bob then
			part.CFrame = bob.rest
			bobs[part] = false
		end
	end
end

local function step(dt: number)
	local t = os.clock()
	for anchor, ring in rings do
		if ring then
			ring.angle += ring.speed * dt
			-- Tilted a little, and the tilt turns too, so the ring sways as it spins.
			ring.hub.CFrame = anchor.WorldCFrame * CFrame.Angles(0, ring.angle, 0) * CFrame.Angles(ring.tilt, 0, 0)
		end
	end
	for part, bob in bobs do
		if bob then
			part.CFrame = bob.rest * CFrame.new(0, math.sin(t * bob.speed + bob.phase) * bob.amplitude, 0)
		end
	end
end

local function watch(tag: string, store: { [any]: any }, check: (Instance) -> boolean, cleanup: (any) -> ())
	local function added(instance: Instance)
		if check(instance) and store[instance] == nil then
			store[instance] = false
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance)
		local current = store[instance]
		if current then
			cleanup(current)
		end
		store[instance] = nil
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		added(instance)
	end
end

function ModelFx.init()
	local existing = Workspace:FindFirstChild("LocalFx")
	if existing then
		existing:Destroy()
	end
	folder = Instance.new("Folder")
	folder.Name = "LocalFx"
	folder.Parent = Workspace

	local tags = FxMarkers.Tags
	watch(tags.Sparkles, sparkleZones, function(i)
		return i:IsA("BasePart")
	end, function(emitter)
		emitter:Destroy()
	end)
	watch(tags.OrbitRing, rings, function(i)
		return i:IsA("Attachment")
	end, function(ring)
		ring.hub:Destroy()
	end)
	watch(tags.Bob, bobs, function(i)
		return i:IsA("BasePart")
	end, function() end)

	RunService.RenderStepped:Connect(step)
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh)
			if not ok then
				warn(`[ModelFx] {err}`)
			end
			task.wait(CHECK_EVERY)
		end
	end)
end

return ModelFx
