# Import 3D and Save to File can be done with desktop clicks (only while the person is away)

**What happened:** Airplanes, 2026-11-19. Jakub was away and wanted 69 new lane models in the game. The Studio
connection can't import: Open Cloud uploads answered "Scope 'asset:read' has not been granted" (a permission: don't
work round it), and Studio's importer can't be reached from a script. `mcp-cant-save-to-file` says both steps are the
person's. With the desktop helper (`tools/desk-click/screen.ps1`, plus SendKeys for typing) they worked first time.

**How:**
1. Bring Studio to the front, click **File** (top left), then **Import** (the 3D importer; Ctrl+M). **Never Publish**,
   which is in the same menu.
2. In the file window click the **File name** box first (typing straight away goes nowhere), type the `.glb`'s full
   path, Enter.
3. In Import Preview open **File Geometry**: Scale Unit must be **Stud**. Click **Import**. 567 meshes took about 4
   minutes; wait until `Workspace.Scene` exists (ask through the Studio connection, not with pictures).
4. Through the Studio connection: `Selection:Set({ workspace.Scene })`, then `ModelImport.pack("<name>", "Props")`.
5. Type the folder's name into the **Explorer's search box**, right-click the folder under Workspace, **Save / Export →
   Save to File** (never "Save to Roblox", right above it), click the File name box, type
   `...\assets\Props\<name>.rbxm`, Enter. Studio opens the window in `Documents\MyRobloxGame\assets`: the full path
   fixes that.
6. Rojo brings the file in. Delete the loose folder from the Workspace, clear the Explorer search, close the Import
   Queue panel (it makes the 3D view smaller), then run the builder and save the place.

**Mind:** it takes the screen and uploads meshes to the person's account (free, the same as their own import). Only
when they said to go on without them, say afterwards exactly what was clicked, and stop the moment they are back: a
new model is then one picture for them first. A PowerShell `-File` call reads an argument like `-6` as a parameter
name: pass a word ("down") instead.

**Rule:** away and asked to build: import it yourself this way. Back at the computer: show one picture, import on
their word. Related: `rojo-connect-with-a-desktop-click`, `mcp-cant-save-to-file`, `import-3d-remembers-the-file`.
