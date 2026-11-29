# Fit windows to the space under Roblox's top bar, not the camera's viewport

**What happened:** Snow Day Shovelers, 2026-11-29. Every menu window scaled itself to fit the phone's height:
`(camera.ViewportSize.Y - 24) / windowHeight`. But the windows' ScreenGui had `IgnoreGuiInset = false`, so the GUI
area starts under Roblox's top bar: on an iPhone 7 the viewport is 374 points and the GUI area only 316. The 400-point
Shop window came out 350 tall, 17 points cut off at the top and 17 at the bottom; the 410-point windows worse. The HUD's
overlap check didn't see it (it measures HUD pieces, not windows), and a PC never shows it.

**Fix:** fit to `camera.ViewportSize.Y - GuiService:GetGuiInset().Y` (or to the window's parent frame's `AbsoluteSize`)
when the ScreenGui doesn't ignore the inset. Change only the window fit if other code is already tuned on the old number.

**Check it:** in the Device Simulator (set the device before Play), open each window and compare its `AbsolutePosition`
and `AbsoluteSize` with the GUI height (`ViewportSize.Y - GetGuiInset().Y`): top below 0 or bottom past it is a cut.

**Rule:** "the screen's height" for a GUI is the height of its ScreenGui's area. Related: `phone-layout-and-preview`,
`modules/DeviceLayout`.
