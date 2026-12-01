# MCP uploads only work from approved folders, and sounds belong to the uploader

**What happened:** uploading audio with the MCP's `open_cloud_invoke` failed: "is not inside a
directory approved for uploads... Do not copy or move the file to work around this." General access
wasn't enough: the folder itself had to be on the list. (Airplanes, 2026-11-05)

**Fix:** the user adds the exact folder in Studio: **Assistant Settings → MCP Permissions**, the
approved upload directories. Then `POST /assets/v1/assets` with `fileContent`, and poll
`GET /assets/v1/operations/{operationId}` until `done` is true for the asset id. New audio starts
with a moderation state of "Reviewing", but it loaded and played in Studio straight away.

**Rule:** ask for the exact folder path the first time, and don't move files around the check. An
upload belongs to the account that made it, so it only plays in that account's experiences unless
it's shared. Check `game.CreatorId` before uploading, and upload to whoever owns the published game.

**After the folder is added (Snow Day Shovelers, 2026-11-27):** Studio reloads its plugins: the MCP's `studio_id`
changes (call `list_roblox_studios` again) and Rojo disconnects, so it has to be connected again before code changes
arrive. Six PNG uploads in parallel all came back "Approved" within seconds.

**Where the setting is, and when it isn't (2026-12-01):** Roblox's docs: click **MCP** in Studio's bottom-right corner
→ **MCP Permissions** (or Assistant → … → Settings → MCP Permissions). These permissions exist only in a **published**
game's place, never in a local `.rbxl`. On Zrzy69's PC that Studio had no Upload folders setting at all, even after
updating, so the check could never pass: fall back to the person's Import 3D (`models-under-a-group`).

**Images still upload (2026-12-01, same PC):** `upload_image` from a localhost server (`mcp-upload-image-localhost`) has
no approved-folder check: 3 sky pictures came back as ids at once. Only `open_cloud_invoke` uploads need the folder.
