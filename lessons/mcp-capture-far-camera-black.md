# Edit-mode screenshots came out black after a long camera jump

**What happened:** Odyssey 9, 2026-11-29. `screen_capture` with `camera_position` / `look_at_position` 3,000 studs
from where the editor camera was gave a black picture with only Neon parts showing, twice. Studio's own viewport looked
fine, the lights were on, and Lighting was normal.

**Fix:** move the camera first with `execute_luau` (Edit), wait about 3 seconds so Studio rebuilds the lighting
around the new spot, then call `screen_capture` with no camera arguments:
```lua
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(eye, at)
cam.Focus = CFrame.new(at)   -- without this the editor camera turns back to its old focus
task.wait(3)
```
Setting only `CFrame` kept the position but turned the view back toward the old focus point (a close-up came out
aimed straight ahead instead of at the target).

**Also:** close Studio's Import Queue panel after Import 3D (its X, top right of the panel): it makes the viewport,
and so every capture, wide and short. In Play the game's own camera script can override a `BindToRenderStep` camera;
then the shot is the real gameplay camera: place the player instead of the camera.
