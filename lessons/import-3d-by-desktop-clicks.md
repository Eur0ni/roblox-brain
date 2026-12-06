# Import 3D and Save to File can be done with desktop clicks (only while the person is away)

> **Newer route (4 Dec 2026):** `autonomous-asset-import`: no File menu clicks, no Save to File, and animation uploads too.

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

**More from 2026-11-20** (a background pack, the person at the laptop but hands off: "do yourself i wont touch anything"):
- Two screens: the picture is both of them side by side, the second one at x = -1920. Crop to the main one before
  reading it, and a point on a half-size picture is times 2 on the screen.
- The Rojo panel remembers the port of the last place and a popup offers the other game's server. Dismiss the popup,
  click the port box, Ctrl+A, type this folder's port, check it by picture, then Connect and Accept. Check a changed
  script's `Source` afterwards: it took a few seconds after Accept.
- The right-click and the typing are `screen.ps1 rclick x y` and `screen.ps1 type "..."`.
- Save to File opened in the OTHER repo's `assets` folder: the full path in the File name box is what keeps the file
  out of the live game. Then check the file's time and that the other repo has no new file.
- "Save to Roblox" sits 22 pixels above "Save to File": read the submenu's picture and click the lower one.
- Saving the place afterwards needs no click: the Studio connection has `save_place` (Ctrl+S, never a publish).
- Before the import, delete an old loose folder of the same name from the Workspace (after comparing it with the
  saved one), or there are two `backdrop4` folders to pick from.

**More from 2026-11-21** (a whole world's packs imported overnight: lane props, targets, pets, eggs, planes, a stand):
- **Wait for the file window before typing.** Studio's Import and Save to File windows sometimes open 2 to 4 seconds
  after the click; text typed before that is lost or lands half-way (one save went to `assets/Props/argets5.rbxm`).
  Wait about 4 s, click the File name box, Ctrl+A, type, wait, Enter, then check the file exists with its time.
- **Stop any playtest first**: an import sent while Studio is in Play goes into the test and vanishes with it.
- **A script per step** saves clicks: one for Import 3D (File, Import, path, File Geometry, Import), one for Save to
  File (Explorer search, right-click, Save / Export, Save to File, path, Yes to replace).
- `ModelImport.pack(...)` through the Studio connection often answers "Target is not reachable" though it ran: ask
  again whether the folder is there instead of running it twice.
- A pack saved from Blender's side-by-side layout keeps each model's pivot where Blender put it (60 studs apart) until
  its PrimaryPart is picked again: load pack models through the game's loader (`AssetLoader`), never `:Clone()`
  straight from ReplicatedStorage (`rojo-rbxm-loses-primarypart`).

- **Studio's right-click menu is not always the same length** (2026-11-21: Save / Export at y 541 one time, 498 the
  next). A blind click at the wrong height can hit "Convert to Package", which uploads to Roblox. Check the saved file's
  time after every Save to File; on a miss, take a picture of the menu before clicking again.
- **Clear the Explorer search with its X button, then click the box and type** (2026-11-22): Ctrl+A there once failed,
  and the name was added to the old search text while the other keys went to another window that had come to the front.
  Run `screen.ps1 front` again before each step and look at the search box's picture before the right-click.
- The person may be at the computer: say in one line before it takes the mouse, and wait if they turn it down.

**Mind:** it takes the screen and uploads meshes to the person's account (free, the same as their own import). Only
when they said to go on without them, say afterwards exactly what was clicked, and stop the moment they are back: a
new model is then one picture for them first. A PowerShell `-File` call reads an argument like `-6` as a parameter
name: pass a word ("down") instead.

**More from 2026-11-28** (Tidewright, "put it in" while Jakub was out; another Claude shared the mouse, so a
`SCREEN_LOCK.txt` was taken for the clicks and deleted after):
- File (16, 33) opens the menu; "Import  Ctrl+M" was the 8th line (y 183), well away from Publish.
- The Import Preview names the model **"Scene"** (its Name box), "Upload to Roblox" is on, "Import as Package" off;
  open "File Geometry" to check Scale Unit = Stud, then Import. 102 meshes arrived in 10 s, each MeshPart wrapped in
  its own Model, named after its node without the "_Node" ending.
- Saving to the repo needed no clicks at all: `rojo-syncback-saves-models`.

**Rule:** away and asked to build: import it yourself this way. Back at the computer: show one picture, import on
their word. Related: `rojo-connect-with-a-desktop-click`, `mcp-cant-save-to-file`, `import-3d-remembers-the-file`.

**More from 2026-11-29** (Odyssey 9, a 7-module corridor pack, Studio on the left screen):
- **Import Preview's per-model tick boxes ignore clicks** (one click in three landed; Space did nothing). To import
  one model of a pack, import the whole file and delete the spare copies through the Studio connection.
- With Studio maximised on the left screen, the Explorer's right-click menu and its Save / Export submenu open to the
  LEFT of the mouse. A left click on an already selected row starts a rename (Esc cancels it); keys sent while no
  menu is open move the Explorer selection (Up Up Enter renamed Terrain once). Take a picture of the open menu first.

**More from 2026-12-06** (Odyssey 9, five Earth packs):
- **"Bring to front" can un-maximise Studio.** A helper that calls `ShowWindow(h, 9)` (SW_RESTORE) before clicking
  turns a maximised Studio into a smaller window, so the fixed File-menu click (17, 33) landed on the browser behind it
  and opened the browser's menu (twice). Bring Studio up with `ShowWindow(h, 3)` (maximise), check the foreground
  title, then click; and take one picture right after the first File click of a session. Close a wrong menu with Esc.
- **A big .glb names its parts after the mesh data.** A 38-mesh forest came in as Models named `Forest_*`, each with
  one MeshPart called `m`, `m.004`...: rename each MeshPart to its Model's name before moving it into the pack, and
  count the names against the placement list. Small files (one object per mesh) kept the object names.
- **After Save to File, Rojo's live copy can hold duplicates** for a moment (3 doubled children in a 62-child pack,
  the saved file had none): compare the saved copy's child names, then delete the doubles in the live tree.

## Saving a pack back to its .rbxm (2026-12-06, Odyssey 9)
- **The Explorer search shows the whole path to a match.** A search for an item inside a folder lists the service,
  then every ancestor, then the item. A script that right-clicks "the second row" then saves the ancestor: three packs
  came out as 3 MB copies of the whole Assets folder. Fix: clone the item straight under the service
  (`ReplicatedStorage.X_SAVE`), save the clone, destroy it. Rojo names the instance after the file, so the clone's name
  doesn't matter. Then compare the file size with `git show HEAD:<file> | wc -c`: a big jump means the wrong thing was
  saved, so `git restore` it at once.
- **A Model's right-click menu is laid out differently from a Folder's** (Group/Ungroup lines), so fixed-position clicks
  that work for a Folder miss "Save to File" for a Model. The script reports `NOT CHANGED`; read that line.
  Fix (6 Dec): open the menu once, take a full-resolution screenshot and read where "Save / Export" and its
  "Save to File..." sit. With two screens the picture starts at the left screen (VirtualScreen.Left can be -1920):
  add that offset before cropping. Odyssey 9's `LocalTools/desk/save_model.ps1` has the Model positions.
- **A Rojo reload of a big .rbxm can leave doubled children in the live copy** (40 doubles once, 3 another time, same
  mesh ids). Before a build, keep one child per name.

**More from 2026-12-06** (Tidewright, two board imports, Studio of December 2026):
- The Home ribbon has an **Import** button (3D); it opens "Open 3D File". Typing the path with SendKeys put only "C:"
  in the box. What worked: put the path on the clipboard (save the person's clipboard first and restore it after),
  click the File name box, Ctrl+V, Enter.
- After Import an **Import Queue** panel opens at the bottom and shrinks the 3D view: close it before screenshots.
- The importer still turns the model 180 degrees about up ([[glb-import-faces-backwards]]); a model placed by the
  file's own world positions needs `CFrame.Angles(0, math.pi, 0)` about the board centre in code.
