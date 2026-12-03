# The Studio MCP undoes a camera-type change made by execute_luau

**What happened:** Odyssey 9, 2026-11-30. For matched screenshots a client-side BindToRenderStep held the camera
(CameraType Scriptable). Afterwards one execute_luau unbound it and set `CameraType = Custom`. The first-person camera
then froze in place while the body walked on. The Output said: "The execute_luau changed camera type. Resetting from
Custom back to Scriptable": the Assistant restores the camera type the call started with.

**Fix:** hand the camera back after the call ends: `task.delay(1.5, function() workspace.CurrentCamera.CameraType =
Enum.CameraType.Custom end)` inside the call. The next call saw Custom and the first-person camera followed again.

**Rule:** to change `CameraType` from the MCP, schedule it with `task.delay` so it lands after the call. If a camera
"freezes" during an MCP test, read the Output for this message before suspecting the game.

**Also at the end of a call (Snow Day Shovelers, 2026-12-03):** a client call set `CameraType = Scriptable` and the
camera for a screenshot; when the call ended the Output said "Resetting from Enum.CameraType.Scriptable back to
Enum.CameraType.Custom" and the window capture showed the follow camera. For matched shots: hold the camera inside
one long call (`RenderStepped` sets the type, FOV and CFrame every frame, `task.wait(12-25)`, then disconnect) and
take the picture from a background job that waits a few seconds first (PrintWindow of the Studio window). To match an
old frame from a window whose viewport is a different height, scale the FOV: `tan(fov/2) = tan(old/2) * newRows /
oldRows`, then crop to the old size.
