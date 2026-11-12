--!strict
-- The cartoon UI style in one place: thick dark outlines, rounded corners, top-to-bottom
-- gradients, a chunky rounded font with a dark text outline, drop shadows, and bouncy buttons.
-- Everything is designed at 1280x720: put it in a frame with a UIScale that fits it to the screen
-- (for phones and big screens).

local TweenService = game:GetService("TweenService")

local UiKit = {}

UiKit.FONT = Font.fromEnum(Enum.Font.FredokaOne)
UiKit.DARK = Color3.fromRGB(32, 28, 48)
UiKit.WHITE = Color3.fromRGB(255, 255, 255)

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Gradient pairs, top colour then bottom colour.
-- Kid-clear states: Green = active/done, Purple = available, Grey (+ lock) = locked.
UiKit.Colors = {
	Yellow = { rgb(255, 232, 90), rgb(255, 150, 35) },
	Green = { rgb(140, 245, 110), rgb(40, 180, 70) },
	Purple = { rgb(205, 150, 255), rgb(130, 70, 225) },
	Blue = { rgb(120, 215, 255), rgb(40, 130, 235) },
	Red = { rgb(255, 115, 115), rgb(215, 40, 55) },
	Grey = { rgb(205, 205, 215), rgb(130, 130, 150) },
	Panel = { rgb(125, 200, 255), rgb(70, 135, 235) },
	Pink = { rgb(255, 160, 215), rgb(235, 80, 160) },
}

export type BoxProps = {
	name: string?,
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	colors: { Color3 }?,
	radius: number?,
	stroke: number?,
	shadow: boolean?,
	layoutOrder: number?,
}

export type TextProps = {
	name: string?,
	text: string,
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	color: Color3?,
	stroke: number?,
	align: Enum.TextXAlignment?,
	maxSize: number?,
	zIndex: number?,
}

function UiKit.corner(parent: GuiObject, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 14)
	corner.Parent = parent
end

function UiKit.stroke(parent: GuiObject, thickness: number?, color: Color3?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 3.5
	stroke.Color = color or UiKit.DARK
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = parent
	return stroke
end

function UiKit.gradient(parent: GuiObject, colors: { Color3 }): UIGradient
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90 -- top to bottom
	gradient.Color = ColorSequence.new(colors[1], colors[2])
	gradient.Parent = parent
	return gradient
end

function UiKit.setColors(body: GuiObject, colors: { Color3 })
	local gradient = body:FindFirstChildOfClass("UIGradient")
	if gradient then
		gradient.Color = ColorSequence.new(colors[1], colors[2])
	end
end

-- A label in the game font with a dark outline around the letters.
function UiKit.text(parent: Instance, props: TextProps): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = props.name or "Text"
	label.BackgroundTransparency = 1
	label.Size = props.size
	label.Position = props.position or UDim2.new()
	label.AnchorPoint = props.anchor or Vector2.zero
	label.FontFace = UiKit.FONT
	label.Text = props.text
	label.TextColor3 = props.color or UiKit.WHITE
	label.TextScaled = true
	label.TextXAlignment = props.align or Enum.TextXAlignment.Center
	label.ZIndex = props.zIndex or 3
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = props.maxSize or 64
	limit.Parent = label
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Thickness = props.stroke or 2.5
	stroke.Color = UiKit.DARK
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = label
	label.Parent = parent
	return label
end

-- A rounded, outlined, gradient box with a drop shadow. Returns (body, holder): put content in
-- the body; move or scale the holder.
function UiKit.box(parent: Instance, props: BoxProps): (Frame, Frame)
	local holder = Instance.new("Frame")
	holder.Name = props.name or "Box"
	holder.BackgroundTransparency = 1
	holder.Size = props.size
	holder.Position = props.position or UDim2.new()
	holder.AnchorPoint = props.anchor or Vector2.zero
	holder.LayoutOrder = props.layoutOrder or 0
	local radius = props.radius or 14

	if props.shadow ~= false then
		local shadow = Instance.new("Frame")
		shadow.Name = "Shadow"
		shadow.BackgroundColor3 = Color3.new(0, 0, 0)
		shadow.BackgroundTransparency = 0.6
		shadow.BorderSizePixel = 0
		shadow.Size = UDim2.fromScale(1, 1)
		shadow.Position = UDim2.fromOffset(0, 6)
		shadow.ZIndex = 1
		UiKit.corner(shadow, radius)
		shadow.Parent = holder
	end

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundColor3 = UiKit.WHITE
	body.BorderSizePixel = 0
	body.Size = UDim2.fromScale(1, 1)
	body.ZIndex = 2
	UiKit.corner(body, radius)
	UiKit.stroke(body, props.stroke)
	UiKit.gradient(body, props.colors or UiKit.Colors.Panel)
	body.Parent = holder
	holder.Parent = parent
	return body, holder
end

-- Grows a little on hover and squishes on press. Works on the holder so the shadow moves too.
function UiKit.bounce(holder: GuiObject, button: GuiButton)
	local scale = Instance.new("UIScale")
	scale.Name = "Bounce"
	scale.Parent = holder
	local hovering = false
	local function to(value: number)
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	button.MouseEnter:Connect(function()
		hovering = true
		to(1.05)
	end)
	button.MouseLeave:Connect(function()
		hovering = false
		to(1)
	end)
	button.MouseButton1Down:Connect(function()
		to(0.95)
	end)
	button.MouseButton1Up:Connect(function()
		to(if hovering then 1.05 else 1)
	end)
end

-- A box that is also a button. Returns (button, holder); content goes into the button.
function UiKit.button(parent: Instance, props: BoxProps, onClick: (() -> ())?): (TextButton, Frame)
	local body, holder = UiKit.box(parent, props)
	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.Size = UDim2.fromScale(1, 1)
	button.ZIndex = 4
	button.Parent = body
	UiKit.bounce(holder, button)
	if onClick then
		button.Activated:Connect(onClick)
	end
	return button, holder
end

-- A red circle with "!" in the top-right corner (hidden until needed).
function UiKit.badge(parent: GuiObject): Frame
	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.Size = UDim2.fromOffset(34, 34)
	badge.Position = UDim2.new(1, 8, 0, -8)
	badge.AnchorPoint = Vector2.new(1, 0)
	badge.BackgroundColor3 = UiKit.WHITE
	badge.ZIndex = 6
	badge.Visible = false
	UiKit.corner(badge, 17)
	UiKit.stroke(badge, 3)
	UiKit.gradient(badge, UiKit.Colors.Red)
	local mark = UiKit.text(badge, { text = "!", size = UDim2.fromScale(1, 0.9), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), zIndex = 7 })
	mark.ZIndex = 7
	badge.Parent = parent
	return badge
end

-- Pops a popup open with a Back ease (needs a UIScale named "Pop" on the holder).
function UiKit.popIn(holder: GuiObject)
	local pop = holder:FindFirstChild("Pop") :: UIScale?
	holder.Visible = true
	if pop then
		pop.Scale = 0.4
		TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
end

function UiKit.popOut(holder: GuiObject)
	local pop = holder:FindFirstChild("Pop") :: UIScale?
	if not pop then
		holder.Visible = false
		return
	end
	local tween = TweenService:Create(pop, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.4 })
	tween.Completed:Connect(function()
		holder.Visible = false
	end)
	tween:Play()
end

function UiKit.addPop(holder: GuiObject)
	local pop = Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Parent = holder
end

return UiKit
