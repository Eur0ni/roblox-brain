--!strict
-- Moves the limbs of an anchored model made of separate pieces, on this screen only. Each piece
-- hangs on a joint, and the joints' places come from attachments in the model. You say where the
-- limbs should be (a pose), and it smooths towards that every frame. See README.md.

local Workspace = game:GetService("Workspace")

local LimbRig = {}
LimbRig.__index = LimbRig

local DEFAULT_SMOOTHING = 22 -- how fast limbs reach their pose (higher = snappier)

-- One joint. List parents before their children.
export type JointSpec = {
	name: string,
	attachment: string, -- the attachment that marks where the joint turns
	prefix: string, -- pieces whose names start with this hang on the joint
	parent: string?, -- the joint it hangs on, if any
}

-- Joint name -> X, Y, Z angles in radians. A joint left out goes back to rest.
export type Pose = { [string]: Vector3 }

type Joint = {
	spec: JointSpec,
	pivot: CFrame,
	unpivot: CFrame,
	parts: { BasePart },
	rests: { CFrame },
	angles: Vector3,
	transform: CFrame,
}

export type LimbRig = typeof(setmetatable(
	{} :: {
		model: Model,
		joints: { Joint },
		byName: { [string]: Joint },
		points: { [string]: { place: Vector3, joint: string } },
		pose: Pose,
		smoothing: number,
		allParts: { BasePart },
		allFrames: { CFrame },
	},
	LimbRig
))

-- Builds a rig from the model as it stands now, which must be its rest pose. Returns nil when the
-- model lacks a joint's attachment, so placeholders are simply left alone.
-- `points` (optional): effect attachment name -> the joint that carries it, for :point().
function LimbRig.new(model: Model, specs: { JointSpec }, points: { [string]: string }?, smoothing: number?): LimbRig?
	local base = model:GetPivot()
	local attachments: { [string]: Attachment } = {}
	local pieces: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Attachment") then
			attachments[item.Name] = item
		elseif item:IsA("BasePart") then
			table.insert(pieces, item)
		end
	end
	local joints: { Joint } = {}
	local byName: { [string]: Joint } = {}
	for _, spec in specs do
		local attachment = attachments[spec.attachment]
		if not attachment then
			return nil
		end
		local place = base:PointToObjectSpace(attachment.WorldPosition)
		local joint: Joint = {
			spec = spec,
			pivot = CFrame.new(place),
			unpivot = CFrame.new(-place),
			parts = {},
			rests = {},
			angles = Vector3.zero,
			transform = CFrame.identity,
		}
		for _, piece in pieces do
			if string.sub(piece.Name, 1, #spec.prefix) == spec.prefix then
				table.insert(joint.parts, piece)
				table.insert(joint.rests, base:ToObjectSpace(piece.CFrame))
			end
		end
		table.insert(joints, joint)
		byName[spec.name] = joint
	end
	local found: { [string]: { place: Vector3, joint: string } } = {}
	for name, jointName in points or {} do
		local attachment = attachments[name]
		if attachment then
			found[name] = { place = base:PointToObjectSpace(attachment.WorldPosition), joint = jointName }
		end
	end
	return setmetatable({
		model = model,
		joints = joints,
		byName = byName,
		points = found,
		pose = {},
		smoothing = smoothing or DEFAULT_SMOOTHING,
		allParts = {},
		allFrames = {},
	}, LimbRig)
end

-- Where the limbs should go. They get there over the next frames.
function LimbRig.setPose(self: LimbRig, pose: Pose)
	self.pose = pose
end

-- Call this every frame (RunService.RenderStepped). It moves the pieces relative to the model's
-- pivot, so moving the whole model with PivotTo at the same time works.
function LimbRig.step(self: LimbRig, deltaTime: number)
	if not self.model.Parent then
		return
	end
	local blend = 1 - math.exp(-deltaTime * self.smoothing)
	local base = self.model:GetPivot()
	local count = 0
	for _, joint in self.joints do
		joint.angles = joint.angles:Lerp(self.pose[joint.spec.name] or Vector3.zero, blend)
		local a = joint.angles
		local parentName = joint.spec.parent
		local parent = if parentName then self.byName[parentName] else nil
		local above = if parent then parent.transform else CFrame.identity
		joint.transform = above * joint.pivot * CFrame.Angles(a.X, a.Y, a.Z) * joint.unpivot
		local world = base * joint.transform
		for index, part in joint.parts do
			count += 1
			self.allParts[count] = part
			self.allFrames[count] = world * joint.rests[index]
		end
	end
	Workspace:BulkMoveTo(self.allParts, self.allFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Where an effect point is now (a fist, a mouth), or nil if the model doesn't have it.
function LimbRig.point(self: LimbRig, name: string): Vector3?
	local point = self.points[name]
	local joint = point and self.byName[point.joint]
	if not point or not joint then
		return nil
	end
	return (self.model:GetPivot() * joint.transform):PointToWorldSpace(point.place)
end

return LimbRig
