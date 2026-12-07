# Import 3D fails with a red cross and no message: "Rate limit exceeded for Mesh uploads"

**What happened:** Snow Day Shovelers, 2026-12-07/08. One pack of 65 meshes (Creator = the ZAZR group) failed in the
Import Queue with only a red cross: nothing in the Output, no `Workspace.Scene`. A 22-mesh file failed the same way,
three times in ten minutes. Studio's log file (`%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log`) had the reason,
hundreds of times: `statusCode: 429 ... "Rate limit exceeded for Mesh uploads and will reset at <2 seconds later>"`.
The importer sends every mesh at once and gives up when the retries run out. On 3 Dec a 39-mesh pack had still gone
through.

**Fix:** one small file per model (4 to 11 meshes each) imported one after another, about 40 s apart: all ten went
through, no 429 lines. Export them from the pack collection in Blender (`use_selection`, one model's pieces per file);
`import_pack.luau` doesn't care how many `Scene`s the pieces came in (move every MeshPart into one `PackProps` model).
Pictures in the files (a knit colour and normal map) are uploaded once per file: point every SurfaceAppearance at one
pair afterwards (settable from the MCP in Edit) so the game loads two pictures, not ten.

**How to see it:** `grep -a -c "Rate limit exceeded" <log>` before and after each import; never
`get_console_output` on a window that was resized oddly (it returned thousands of "Unable to resize DXGI swapchain"
lines). A `LogService.MessageOut` listener sees nothing of this: the error is only in the log file.

**Driving the importer without the person's keyboard (they were in a game on another screen):**
- Open it with the MCP's `open_plugin` (MeshImporter / Toggle / Standalone / Feature); close it the same way before
  each new file. A mouse click on the ribbon's Import button did nothing, and the blind clicks after it landed on the
  Toolbox: stop the script when the "Open 3D File" window isn't found.
- File name: `GetDlgItem(dialog, 0x47C)` + `WM_SETTEXT`, read it back with `WM_GETTEXT`, then `PostMessage(dialog,
  WM_COMMAND, IDOK)`. No focus, no SendKeys (an Enter key went to the person's game). UI Automation's id 1148 is the
  combo box there, not the edit.
- **Creator falls back to "Me" for every new file.** Click the Scene row, the Creator box, the group; then compare a
  small screenshot of the Creator box with a saved picture of it reading the group's name (pixel difference 0 when
  right) and only then click Import. Afterwards check `MarketplaceService:GetProductInfo(meshId).Creator`.
- A screen scaled 300% takes clicks in logical points (`SetCursorPos(x / 3, y / 3)` from its corner) while
  `CopyFromScreen` uses real pixels. `ShowWindow(h, 9)` on a maximised Studio made it 8,304 px wide across three
  screens: move it back with `MoveWindow` and `ShowWindow(h, 3)`.

Related: `autonomous-asset-import`, `models-under-a-group`, `import-3d-by-desktop-clicks`, `glb-pbr-import-makes-surfaceappearance`.
