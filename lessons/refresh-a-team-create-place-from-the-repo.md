# Refreshing a group's Team Create place from the repo, without publishing and without clicks

**What happened:** Snow Day Shovelers, 2026-12-01. The group game's place (Team Create, opened with
`RobloxStudioBeta.exe -task EditPlace -placeId <id> -universeId <id>`) still had code from three days earlier and an
older map. It needed all of `main`, but:
- **Live Rojo sync leaves MeshParts empty** (a plugin can't set `MeshId`), so `rojo serve` into it would break every model.
- **Publish to Roblox As** from a fresh local build works, but it publishes, and it was the night before launch.

**How (the MCP, no clicks):**
1. A scratch project whose root is one Folder holding every synced container of `default.project.json`, with absolute
   `$path`s, named `<Service>__<Name>` (a small Node script reads the game's project) → `rojo build -o Rebuild.rbxm`.
2. Copy it into the running Studio's `content` folder (`Split-Path (Get-Process RobloxStudioBeta).Path` + `\content`).
3. From the MCP: `game:GetObjects("rbxasset://Rebuild.rbxm")[1]`: MeshParts arrive with their MeshIds (0 empty). Check
   counts, destroy each old container, rename and parent the new one, `task.wait()` between.
4. Run the map builder, check it (e.g. every house mesh's owner with `GetProductInfo`), playtest `runTests` and
   `assetCheck`, stop, then `save_place`: for a Team Create place that is "Saved to Roblox" as a new place version,
   **not published**. Delete the copy from `content`.

**Traps:** the MCP can't read `Lighting.Technology` ("lacking capability RobloxScript"); a read like that at the end of
a script errors after the work is done, so check the state again instead of re-running. `assetCheck` counts more meshes
in a published place than in a local copy (the player's own avatar loads).

**Rule:** to bring a cloud place up to `main` without publishing, load one rojo-built `.rbxm` with `GetObjects` from
Studio's `content` folder and `save_place`; never live-sync models into it. Related: `rojo-syncback-saves-models`,
`models-under-a-group`, `mcp-cant-save-to-file`.
