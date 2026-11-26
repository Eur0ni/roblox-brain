# A tap on the 3D world: `InputObject.Position` needs `ScreenPointToRay`, not `ViewportPointToRay`

**What happened:** Tidewright, 2026-11-26. Clicking an island on the strategy map selected the wrong place: the ray hit
58 pixels too high, so a click right on an island missed it. The tap handler passed `input.Position` to
`camera:ViewportPointToRay`. `InputObject.Position` (and the MCP's `user_mouse_input` x/y) leave out Roblox's top bar,
while "viewport" points include it (`UserInputService:GetMouseLocation()` read 58 more than `input.Position`).

**Fix:** `camera:ScreenPointToRay(input.Position.X, input.Position.Y)`, the same for the ground-plane pick used for
drag-panning. Test with a real click: put the target's `camera:WorldToScreenPoint(...)` into `user_mouse_input`, then
read what got selected.

**Rule:** positions from input events go with `ScreenPointToRay` / `WorldToScreenPoint`; `GetMouseLocation()` goes with
`ViewportPointToRay` / `WorldToViewportPoint`. Never mix the two. Related: `mcp-mouse-y-and-kept-globals`.
