# Roblox's touch jump button isn't where the old numbers say: read it

**What happened:** Snow Day Shovelers, 2026-11-28. The big SHOVEL button was placed "right above Roblox's jump
button" with fixed numbers (70 points, 90 up from the bottom, from older phone tests). In Studio's device emulator it
covered the jump button on an iPad (Roblox's jump there: 120 points, its top 268 points from the bottom) and on a
Galaxy S22 (70 points, its top 148 up). The HUD's own overlap check said "layout OK": it only measured our pieces and
let SHOVEL into the bottom-right corner on purpose.

**Fix:** read the real button: `PlayerGui.TouchGui:FindFirstChild("JumpButton", true)`, its `AbsolutePosition` plus
the `TouchGui`'s own `AbsolutePosition` (and subtract your ScreenGui's, so both are in screen points). Put your button
above it when there's room, beside it on the left when the screen is short. Re-place it when the jump button is added
(`PlayerGui.DescendantAdded`) and when its `AbsolutePosition` or `Visible` changes. Add the jump button to the overlap
check as a box nothing may cover.

**Rule:** never hard-code where Roblox's own controls are; measure them. Check touch layouts on a small phone and a
tablet in the emulator (the device menu at the top of the viewport: the phone icon, then pick a device), not only one
phone. Code: Snow Day Shovelers `src/client/Ui/SwingButton.luau`, `Ui/Hud/Overlap.luau`.
