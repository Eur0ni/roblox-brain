# LimbRig: moves the limbs of a model made of separate pieces

For an anchored model whose pieces are named by limb (`UpperArm_L_1`, `Forearm_L_2`, ...), with
attachments marking the joints, such as a rig flattened by `tools/prep-glb`. It needs no Humanoid or
Animator. It runs on each screen, so the server never moves anything and nothing costs network
traffic. A model without the attachments gets `nil`, so brick placeholders are left alone.

Lesson: a model in one piece can't do this (`lessons/one-piece-meshes-cant-animate`).

## Install
Copy `LimbRig.luau` to `src/client/`.

## Use
```lua
local LimbRig = require(script.Parent.LimbRig)

-- Parents come before their children.
local rig = LimbRig.new(model, {
	{ name = "Waist", attachment = "Root", prefix = "Torso_" },
	{ name = "Neck", attachment = "Neck", prefix = "Head_", parent = "Waist" },
	{ name = "ShoulderL", attachment = "Shoulder_L", prefix = "UpperArm_L_", parent = "Waist" },
	{ name = "ElbowL", attachment = "Elbow_L", prefix = "Forearm_L_", parent = "ShoulderL" },
}, { FX_Fist_L = "ElbowL" }) -- effect points, and the joint that carries each

if rig then
	local connection = RunService.RenderStepped:Connect(function(deltaTime)
		rig:setPose({ ShoulderL = Vector3.new(2.5, 0, 0), ElbowL = Vector3.new(0.5, 0, 0) })
		rig:step(deltaTime)
	end)
	model.Destroying:Once(function()
		connection:Disconnect()
	end)
end

local fist = rig and rig:point("FX_Fist_L") -- where to put flames, or a rock in its hands
```
Build the rig once the model's pieces have arrived on the client, while it's in its rest pose (the
game waits 0.2 s after the model appears). Moving the whole model with `PivotTo` still works.

## Poses
A pose is joint name -> X, Y, Z angles in radians, applied as `CFrame.Angles(x, y, z)`. For a model
facing -Z, with its arm hanging down:
- **X** on an arm or leg: + swings it forward and up (about 3 is straight up).
- **X** on a waist or neck: + leans back or looks up, - leans forward.
- **X** on a jaw hinged at the back: - opens the mouth.
- **Y** turns an arm in or out, and **Z** lifts it sideways. Mirror the right arm by flipping Y and Z.

The moves themselves are functions of time that return a pose. Smoothing does the blending, so a
move only has to say where the limbs should be.

**Touching something exactly** (a fist on its chest): don't guess angles. Read the joint and fist
positions from the model, then search the angles in plain Luau for the fist nearest the target
(a coarse grid, then finer steps), and add a penalty if the elbow goes through the body. It takes a
few seconds in the MCP's code tool and needs no game modules.

## Status
Made general from the Fire Gorilla's `BossRig` in Airplanes, which ran in playtests: punching its
chest, smashing, galloping and throwing a rock, with no errors. This general version hasn't run
yet, so the first game that uses it should playtest it once and fix anything here.
