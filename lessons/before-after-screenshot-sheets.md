# Before / after screenshot sets: one Studio window to PNG, the same spots every step, one sheet per spot

**What happened:** Snow Day Shovelers, 2026-12-01. A graphics pass in four steps needed the same 3 spots shot after every
step, saved as files for a pull request. The MCP's capture only comes back to Claude, a desktop grab shows the person's
other screens, and the game's camera script kept pulling the camera back to the character.

**How:**
1. **Capture one window, not the desktop:** PowerShell `PrintWindow(hwnd, hdc, 2)` (2 = PW_RENDERFULLCONTENT, it gets the
   3D view) on the Studio process whose `MainWindowTitle` matches the place, into a `System.Drawing.Bitmap`, cropped
   to the viewport and saved as PNG. Maximize that window once, so every shot has the same size and crop. Crop below
   Roblox's top-left buttons (scripts can't hide them).
2. **A spot helper in the test place** (an unsynced ModuleScript, `ReplicatedStorage.ShotSpot(n)`): ScreenGuis off,
   the character's root anchored at the camera spot, and `BindToRenderStep(..., Enum.RenderPriority.Last.Value + 10)`
   that sets `CameraType = Scriptable` and the camera CFrame every frame and sets `LocalTransparencyModifier = 1` on
   the character. Setting the camera once is not enough: game camera code takes it back.
3. **Rebuild between steps without restarting Studio:** the one-`.rbxm` swap from
   `refresh-a-team-create-place-from-the-repo` (a new file name every push, so nothing is cached), then the map builder.
4. **Sheets:** `System.Drawing` draws each spot's shots top to bottom with a label, saved as JPEG quality 86 (about
   350 KB a sheet). Commit only the sheets (`art/review/<pass>/`), not 15 PNGs.
5. **Numbers that mean something:** Studio caps the frame rate (about 54 FPS here), so frame time hardly moves. Read
   `Stats.SceneDrawcallCount`, `SceneTriangleCount`, `PrimitivesCount` and `InstanceCount` on the Client from the
   same camera spot after each step. Memory grows across swaps in one session: treat it as rough.

**Rule:** for review pictures, capture the Studio window itself, hold the camera every frame, and compare steps by
draw calls, triangles and parts. Related: `audit-screenshots-in-play`, `screenshot-needs-visible-studio`.
