# The MCP's walk tool leaves the camera Scriptable (not a game bug)

**What happened:** in an Odyssey 9 walkthrough the first-person camera froze at the spawn while the character walked
on. It looked like a game bug in the suit locker. It was the Studio MCP:
1. `character_navigation` switches `Camera.CameraType` to Scriptable and doesn't switch it back.
2. A client `execute_luau` call puts back the camera type it saw when it started: setting `Custom` inside the call is
   undone when the call ends.

Both were reproduced on purpose. The game's own cutscenes and close-ups handed the camera back cleanly every time.

**Fix for tests:** after a walk with the tool, hand the camera back from a delayed thread that outlives the call:
`task.delay(0.4, function() workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)`. Or walk with real keys
(W/A/S/D, arrow keys to turn).

**Rule:** before reporting a "stuck camera", log `CameraType` changes with timestamps and line them up with your own
tool calls. A change exactly when a tool ran is the tool.
Related: [mcp-prompt-test-camera](mcp-prompt-test-camera.md), [mcp-movement-from-client](mcp-movement-from-client.md).
