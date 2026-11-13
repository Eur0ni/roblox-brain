--!strict
-- Phone, tablet or PC, so the HUD can lay itself out per screen (from Airplanes, 2026-11-13: src/client/Ui/Device.luau).
--   phone:  a touch screen whose short side is under 500 points (phones held sideways are about 315-430 high under the
--           Roblox top bar)
--   tablet: any other touch screen
--   pc:     mouse and keyboard (and consoles)
-- A DEV "Phone preview" fakes a phone on a PC (setPreview): the HUD shrinks to a phone's size in the middle of the screen
-- (see README.md). `slot(name)` gives a button's place per kind: fill SLOTS in for your game.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

export type Kind = "phone" | "tablet" | "pc"
export type Preview = { kind: Kind, size: Vector2 }

local PHONE_SHORT_SIDE = 500

local Device = {}

-- Where each button of a side column sits, per kind (positions inside that column's container). Example from Airplanes'
-- right column: one column on a PC, a 2x2 grid under the boss pill on a phone (with gaps measured on screen: the pill's
-- real height with its shadow, each button's depth and the picture sticking up above it, see README "Gaps").
local SLOTS: { [Kind]: { [string]: UDim2 } } = {
	pc = {
		first = UDim2.new(1, -4, 0, 128),
		second = UDim2.new(1, -4, 0, 236),
		third = UDim2.new(1, -4, 0, 340),
		fourth = UDim2.new(1, -4, 0, 444),
	},
	phone = {
		first = UDim2.new(1, 0, 0, 121),
		second = UDim2.new(1, -176, 0, 121),
		third = UDim2.new(1, 0, 0, 236),
		fourth = UDim2.new(1, -176, 0, 236),
	},
}
SLOTS.tablet = SLOTS.pc

local preview: Preview? = nil
local changed = Instance.new("BindableEvent")
local lastKind: Kind? = nil

local function screenSize(): Vector2
	local camera = Workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(1280, 720)
end

function Device.kind(): Kind
	if preview then
		return preview.kind
	end
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		local size = screenSize()
		return if math.min(size.X, size.Y) < PHONE_SHORT_SIDE then "phone" else "tablet"
	end
	return "pc"
end

function Device.preview(): Preview?
	return preview
end

-- The DEV phone preview on a PC: nil turns it off.
function Device.setPreview(new: Preview?)
	preview = new
	lastKind = Device.kind()
	changed:Fire()
end

-- Runs `fn` whenever the kind or the preview changes (a turned tablet, a new window size). Call it once yourself too.
function Device.onChanged(fn: () -> ())
	changed.Event:Connect(fn)
end

function Device.slot(name: string): UDim2
	local slots = SLOTS[Device.kind()]
	return slots[name] or SLOTS.pc[name] or UDim2.new()
end

local function check()
	local kind = Device.kind()
	if kind ~= lastKind then
		lastKind = kind
		changed:Fire()
	end
end

lastKind = Device.kind()
local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(check)
end
UserInputService.LastInputTypeChanged:Connect(check)

return Device
