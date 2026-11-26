# Studio's phone simulator reports touch AND mouse: read PreferredInput

**What happened:** Snow Day Shovelers, 2026-11-26. In Studio's Device Simulator on a Galaxy A06, the HUD was half phone,
half PC: the SHOVEL button (touch only) showed, but the menu buttons were in the PC column, and that column ran into the
thumbstick corner. `UserInputService.TouchEnabled` and `MouseEnabled` were both true there, so
`modules/DeviceLayout/Device.luau` ("touch and not mouse") called it a PC at some moments and a phone at others, and
each layout callback saw a different answer.

**Fix:** `Device.kind()` reads `UserInputService.PreferredInput` first (`Enum.PreferredInput.Touch` on phones and
tablets, even when a mouse is also reported), inside a pcall, and falls back to the old test on engines without it.
Updated in `modules/DeviceLayout/Device.luau`.

**What the small phone taught about the layout (705 x 338 points):** the top row (backpack, coins), a street sign top
right and the SHOVEL button above jump leave no room for timer pills: on touch the 2x boosts became small "2x" badges
on what they double (coins, backpack), and only one thin pill stayed. A "+n" that floats up from a pill at the top edge
goes off the screen: float it down. The idle thumbstick ring reaches higher than the bottom 30%: keep the menu grid
ending above it.

**How to test it:** set the device BEFORE pressing Play (`StudioDeviceSimulatorService:SetDeviceAsync`, the
`rbx-device-simulator-lua` skill), then screenshots. The MCP's Luau has its own require cache, so it can't call the
game's menu module: open menus by clicking their buttons with `user_mouse_input` and `instance_path`. Screenshots taken
right after a change can miss a 0.5 s update loop: check the state with a query before calling something broken.

**Rule:** decide touch layouts with PreferredInput, test on the smallest phone in the simulator, and stop the simulation
afterwards (`StopSimulationAsync`).
