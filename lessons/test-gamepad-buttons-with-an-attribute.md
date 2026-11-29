# The Studio connection can't press controller buttons: test them through a Studio-only attribute

**What happened:** Tidewright, 2026-11-28. Controller support for the strategy screen (sticks pan and zoom, A chooses
under a crosshair, D-pad up into the buttons, X Ready, Y Rules, B back) was bound with ContextActionService. The test
through the MCP called `ContextActionService:CallFunction(...)` and every call failed: "The current thread cannot call
'CallFunction' (lacking capability RobloxScript)". Nothing happened, which looked like the bindings were broken.

**Fix:** the controls module listens, in Studio only, to a Workspace attribute and calls its own handler with a fake
input:

```lua
if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal("DevPadPress"):Connect(function()
		local value = Workspace:GetAttribute("DevPadPress") -- "ButtonA#3": the part after # makes a repeat press new
		if type(value) == "string" then
			local ok, key = pcall(function() return (Enum.KeyCode :: any)[string.split(value, "#")[1]] end)
			if ok and key then
				handle("Pad", Enum.UserInputState.Begin, { KeyCode = key } :: any)
			end
		end
	end)
end
```

The MCP's client code then sets `workspace:SetAttribute("DevPadPress", "ButtonY#1")` and reads the GUI (Rules card
open? Ready button text? `GuiService.SelectedObject`?). Every button was tested in a running match this way, including
X starting the Tide.

**Also:** the MCP's `user_keyboard_input` can press `ButtonX`, `ButtonY`... and InputBegan / ContextActionService
handlers get them (modules/DeviceLayout/README.md), but they count as keyboard input, so pad pictures don't show and
Roblox's own "A presses the selected button" doesn't happen. The attribute works when that tool isn't allowed.

**Rule:** for input only a device makes (a pad button, like a click: `mcp-separate-vm`), give the module a Studio-only
attribute or BindableEvent that runs the same handler. The sticks can't be faked this way (they're read from
`GetGamepadState` each frame); check those with a real controller. Strategy screens with a controller: a crosshair in
the middle (A taps what's under it, the same raycast as a mouse tap), D-pad up puts `GuiService.SelectedObject` on the
most important button, and Roblox's own selection does the rest; show the button pictures only while a pad is in use.
