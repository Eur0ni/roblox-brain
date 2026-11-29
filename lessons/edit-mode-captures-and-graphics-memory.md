# Edit-mode screenshots and graphics memory: set the camera yourself, measure in a playtest

**What happened:** Tidewright, 2026-11-29. Making a showcase page without a playtest (the laptop had ~1.2 GB free):
1. `screen_capture` with `camera_position` / `look_at_position` in Edit mode ran past 120 s and was moved to the
   background; it had to be stopped.
2. To measure what 21 new board ships cost, clones were placed in Edit mode and `Stats:GetMemoryUsageMbForTag`
   was read before and after. `GraphicsTexture` stayed at 100.7 MB and `GraphicsMeshParts` read 0.0 MB, even with
   the camera on the ships for 6 s. Edit mode does not report rendering memory, so the numbers proved nothing.

**Fix:**
1. Set the camera with `execute_luau` (`CameraType = Scriptable`, `CFrame = CFrame.lookAt(eye, target)`), then call
   `screen_capture` with no camera arguments. Each shot took a few seconds. Put the camera back afterwards
   (`Fixed`, FOV 70).
2. Draw calls and graphics memory are measured in a playtest only (Developer Console / Ctrl+Shift+F2). Edit mode
   is good for checks that don't render: part positions, waterline heights, sizes, attributes, syncing.

**Rule:** in Edit mode, aim the camera from code and capture without camera arguments. Never report Edit-mode
graphics memory as a performance result. Temporary preview models get a `_` name and are destroyed in the same
session (check `workspace` for `_` leftovers before saving).
