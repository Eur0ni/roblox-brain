# The MCP can't do "Save to File": the person saves imported models

> **Out of date since 4 Dec 2026:** the localhost POST works now (Odyssey 9 wrote 20 model files this way). Use
> `autonomous-asset-import` and `tools/studio-desk/receive_rbxm.js`. If the POST is refused again, this lesson's
> fix (the person's Save to File) is the fallback.

**What happened:** Airplanes, 2026-11-13. A stand pack was imported and packed in Workspace, but not saved to an `.rbxm`.
`SerializationService:SerializeInstancesAsync` works from the MCP (it gives the binary `.rbxm` in a buffer), but there's
no way to get it onto the disk: `HttpService:PostAsync` to a localhost receiver is refused ("not in the Assistant HTTP
allowlist"), and pasting kilobytes of base64 back through a file write is too error-prone.

**Fix:** asked the person to right-click the folder → Save to File (one step). Don't try other routes around the block.

**Rule:** Import 3D and Save to File are the person's steps. Give the exact path (`assets/<Folder>/<name>.rbxm`), then find
the file (often in `Documents\MyRobloxGame\assets`, see [save-to-file-remembers-folder](save-to-file-remembers-folder.md))
and move and commit it yourself. Check before testing art: an unsaved pack means the game still loads the old one.

**A way round it with no file (Odyssey 9, 2026-11-28):** for your own uploaded models, `InsertService:LoadAsset(id)` works
in Edit mode from the MCP, so a builder script can rebuild the models into the place (ServerStorage) every time BuildWorld
runs, and the place keeps them like the map. No Save to File, no `.rbxm`, rebuildable from the repo plus one asset id
(`blender-characters-to-r15-rigs`).
