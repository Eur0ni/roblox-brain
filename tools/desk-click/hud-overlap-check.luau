-- Run in the Client datamodel during a playtest: lists HUD pieces that overlap each other or leave the screen box
-- (the DEV phone preview's box, or the whole screen). Paste into the Studio connection's execute_luau.
local player = game:GetService("Players").LocalPlayer
local gui = player.PlayerGui
local hud = gui:WaitForChild("Hud")
local screen = hud.Screen
local function shown(o: Instance): boolean
	local at: Instance? = o
	while at and not at:IsA("LayerCollector") do
		if at:IsA("GuiObject") and not at.Visible then
			return false
		end
		at = at.Parent
	end
	return at ~= nil and (at :: any).Enabled ~= false
end
local items = {}
local function add(o: GuiObject, name: string?)
	if shown(o) and o.AbsoluteSize.X > 8 and o.AbsoluteSize.Y > 8 then
		table.insert(items, { o = o, name = name or o.Name, p = o.AbsolutePosition, s = o.AbsoluteSize })
	end
end
local NAMED = { ChargeBar = true, HoldButton = true, TaskBar = true, Bubble = true, Pointer = true, Thumbstick = true, Jump = true, FriendsPill = true, WinsBoostPill = true, Hint = true, LevelBar = true, Stage = true, Distance = true, BossPill = true, Pill = true, HoldHint = true }
for _, root in { hud, gui:FindFirstChild("Tutorial") } do
	if root then
		for _, d in root:GetDescendants() do
			if d:IsA("GuiObject") and not d:FindFirstAncestor("Center") then
				if d:IsA("GuiButton") then
					-- a brick's button fills its body: name it after the brick
					local holder = d.Parent and d.Parent.Parent
					add(d, (holder and holder.Name or d.Name))
				elseif NAMED[d.Name] then
					add(d)
				elseif d.Parent and d.Parent.Name == "Top" and d:IsA("Frame") then
					add(d)
				end
			end
		end
	end
end
local out = {}
local box = { p = screen.AbsolutePosition, s = screen.AbsoluteSize }
table.insert(out, ("screen box %dx%d, %d pieces"):format(box.s.X, box.s.Y, #items))
local function inside(a, b) -- a is a descendant of b or the other way round
	return a.o:IsDescendantOf(b.o) or b.o:IsDescendantOf(a.o)
end
local seen = {}
for i = 1, #items do
	local a = items[i]
	-- out of the box? (the top row may sit in the top bar's row above it: 60 px)
	local l, t, r, b = a.p.X - box.p.X, a.p.Y - box.p.Y, a.p.X + a.s.X - box.p.X - box.s.X, a.p.Y + a.s.Y - box.p.Y - box.s.Y
	if l < -1 or t < -60 or r > 1 or b > 1 then
		table.insert(out, ("OUT   %s: left %d top %d right %d bottom %d"):format(a.name, l, t, r, b))
	end
	for j = i + 1, #items do
		local c = items[j]
		if not inside(a, c) and a.name ~= c.name then
			local w = math.min(a.p.X + a.s.X, c.p.X + c.s.X) - math.max(a.p.X, c.p.X)
			local h = math.min(a.p.Y + a.s.Y, c.p.Y + c.s.Y) - math.max(a.p.Y, c.p.Y)
			if w > 3 and h > 3 then
				local key = a.name .. "|" .. c.name
				if not seen[key] then
					seen[key] = true
					table.insert(out, ("OVER  %s x %s: %dx%d"):format(a.name, c.name, w, h))
				end
			end
		end
	end
end
-- the smallest tap target
local small, smallName = math.huge, ""
for _, a in items do
	if a.o:IsA("GuiButton") and math.min(a.s.X, a.s.Y) < small then
		small, smallName = math.min(a.s.X, a.s.Y), a.name
	end
end
table.insert(out, ("smallest button: %s, %d px on its short side"):format(smallName, small))
return table.concat(out, "\n")
