# The Studio MCP undoes a camera-type change made by execute_luau

**What happened:** Odyssey 9, 2026-11-30. For matched screenshots a client-side BindToRenderStep held the camera
(CameraType Scriptable). Afterwards one execute_luau unbound it and set `CameraType = Custom`. The first-person camera
then froze in place while the body walked on. The Output said: "The execute_luau changed camera type. Resetting from
Custom back to Scriptable": the Assistant restores the camera type the call started with.

**Fix:** hand the camera back after the call ends: `task.delay(1.5, function() workspace.CurrentCamera.CameraType =
Enum.CameraType.Custom end)` inside the call. The next call saw Custom and the first-person camera followed again.

**Rule:** to change `CameraType` from the MCP, schedule it with `task.delay` so it lands after the call. If a camera
"freezes" during an MCP test, read the Output for this message before suspecting the game.
