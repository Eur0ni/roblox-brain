# A loose pack folder in Workspace may be an import nobody saved yet

**What happened:** Airplanes, 2026-11-13. A `pack-stands3` folder sat at World 1's spawn, so a World 3 stand showed
up in World 1. Claude deleted it as an import leftover. But it was the only copy of the newest import: the
`.rbxm` in `assets/Stands/` was older and missing one of its models (the Fossil Dais). Studio's undo list is gone
after a playtest, so Ctrl+Z couldn't bring it back, and the person had to import it again.

**Fix:** the person did Import 3D again → `ModelImport.pack(...)` → Save to File, then Claude copied the file in.

**Rule:** before deleting a pack folder from Workspace, compare its models with the synced one in
`ReplicatedStorage.Assets.<Folder>` (names and counts). If Workspace has more or newer models, it's an unsaved import:
ask for Save to File first ([mcp-cant-save-to-file](mcp-cant-save-to-file.md)), then delete it. If they match, it's
a leftover: delete it and remind them to save the place.
