# An MCP call that opens a close-up ends it when the call returns; phone shots need desktop screenshots

**What happened:** Odyssey 9, 2026-12-01, testing the generator repair on the device simulator.
1. Opening the close-up from inside an `execute_luau` call (the prompt's `InputHoldBegin`) worked, but it shut by
   itself a moment after the call returned. The MCP puts the camera back after a call that changed it, and the
   close-up's guard treats a camera it didn't set as "the player left". A close-up opened with a real key press
   (`user_keyboard_input` E) stays open across calls.
2. Under the device simulator, `screen_capture` returned old frames (the standing view while the close-up was open)
   and doesn't show BillboardGuis such as ProximityPrompts.
3. The simulated mouse can't press a touch ProximityPrompt under the simulator, neither by coordinates nor by
   `instance_path`.
4. Grey discs in the middle of the phone screenshots were the simulator's own finger marks where the mouse had been.
   They moved when the mouse moved.

**What works:** start the desktop screenshots in the background first (`desk-click/screen.ps1 shot`, timed), then one
long `execute_luau` that opens the close-up and does each step while they fire; crop the phone frame. Open with a real
key press when the next steps are separate calls. For a touch prompt, its own `InputHoldBegin`/`InputHoldEnd` fires
the same Triggered event a tap does: say so in the report.

**Rule:** don't read a close-up that shut after a call, or a stale or blank simulator screenshot, as a game bug
until a real key press or a desktop screenshot shows it too.
Related: [mcp-prompt-test-camera](mcp-prompt-test-camera.md), [watching-effects-in-a-playtest](watching-effects-in-a-playtest.md).
