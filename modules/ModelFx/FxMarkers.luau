--!strict
-- Marks models for the client effects in ModelFx: sparkles floating in a box, glowing orbit
-- rings, and parts that bob up and down. It only adds CollectionService tags and attributes, so
-- nothing moves on the server and nothing costs network traffic after the model is sent.
-- Call these while building the model, before it is moved into place: the markers move with it.

local CollectionService = game:GetService("CollectionService")

local FxMarkers = {}

FxMarkers.Tags = {
	Sparkles = "FxSparkles", -- a BasePart: sparkles float inside its box (attributes Color, Rate)
	OrbitRing = "FxOrbitRing", -- an Attachment: a ring turns around it (Radius, Color, Tilt, Speed)
	Bob = "FxBob", -- a BasePart that floats up and down around its rest place (Amplitude, Speed)
}

-- Sparkles around the whole model: an invisible box `padding` studs bigger than the model on
-- every side. Keep `rate` low (2-5 a second); the client scales it down on low graphics.
function FxMarkers.sparkles(model: Model, color: Color3, rate: number, padding: number?): BasePart
	local box, size = model:GetBoundingBox()
	local pad = padding or 1
	local zone = Instance.new("Part")
	zone.Name = "SparkleZone"
	zone.Anchored = true
	zone.CanCollide = false
	zone.CanQuery = false
	zone.CanTouch = false
	zone.CastShadow = false
	zone.Transparency = 1
	zone.Size = size + Vector3.one * (pad * 2)
	zone.CFrame = box
	zone:SetAttribute("Color", color)
	zone:SetAttribute("Rate", rate)
	CollectionService:AddTag(zone, FxMarkers.Tags.Sparkles)
	zone.Parent = model
	return zone
end

-- A glowing ring around `root`, centred at `offset` (in the root part's space). `tilt` degrees
-- make it sway as it turns; `speed` is degrees a second (negative = the other way).
function FxMarkers.orbitRing(root: BasePart, offset: Vector3, radius: number, color: Color3, tilt: number?, speed: number?): Attachment
	local ring = Instance.new("Attachment")
	ring.Name = "OrbitRing"
	ring.Position = offset
	ring:SetAttribute("Radius", radius)
	ring:SetAttribute("Color", color)
	ring:SetAttribute("Tilt", tilt or 10)
	ring:SetAttribute("Speed", speed or 25)
	CollectionService:AddTag(ring, FxMarkers.Tags.OrbitRing)
	ring.Parent = root
	return ring
end

-- A part that floats gently up and down (crystal shards, gems, floating stars).
function FxMarkers.bob(part: BasePart, amplitude: number, speed: number?)
	part:SetAttribute("Amplitude", amplitude)
	part:SetAttribute("Speed", speed or 1.6)
	CollectionService:AddTag(part, FxMarkers.Tags.Bob)
end

return FxMarkers
