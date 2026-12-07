# A big .glb needs a longer wait before Import is clicked

**What happened:** Tidewright, 7 Dec 2026. The desktop import helper waited 30 s after opening a file, then clicked
**Import**. Small files (0.3-1.5 MB animals) worked. The 24 MB island batch was still loading in Import Preview, so
the click did nothing: the dialog stayed open, the queue row stayed "pending", and `Workspace.Scene` never came.
Nothing reported an error.

**Fix:** For files over ~10 MB wait 60 s (`q26_import_slow.ps1`). Then never trust the click: ask through the Studio
connection how many MeshParts `Workspace.Scene` holds, and compare with the export report (30 objects per batch
here). If it is 0 after the upload time, take one screenshot. If Import Preview is still open, click Import again.

**Rule:** After a desktop click, check the result, not the click: count what arrived.
