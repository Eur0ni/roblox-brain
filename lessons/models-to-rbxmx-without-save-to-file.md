# Saving models to the repo without Save to File: write an .rbxmx, but Rojo's live sync can't create meshes

**What happened:** Snow Day Shovelers, 2026-11-28. Four new hats had to go into `assets/Cosmetics.rbxm`. The usual
way is a desktop right-click in the Explorer, then Save / Export, then Save to File. That day the context menu never
opened (two Studios on two screens; the click landed but no menu came), and another session was working in the second
Studio.

**Fix:**
- Read every MeshPart's CFrame, size, colour, material, `MeshId` and `MeshSize` through the Studio connection as one
  compact line each, and write the text model file with a small Node script (`SnowDayShovelers/art/models/write_rbxmx.js`).
  Rojo reads `.rbxmx` like `.rbxm`, and Git can diff it.
- In XML the mesh is `<Content name="MeshContent"><uri>rbxassetid://...</uri></Content>`. Rojo 7.7 migrates `MeshId`
  to `MeshContent`; a plain `MeshId` came through empty. Check by `rojo build` of a tiny project around the old and the
  new file, then compare the XML.
- **Rojo's live sync can't put a mesh on a MeshPart it creates** (scripts can't write `MeshId`: "lacking capability
  NotAccessible"). In the running Studio the new models arrived with no mesh. `rojo build` writes them fine, so a
  copy built from the repo is right. For the open place, swap the synced models for the staging copies that have
  their meshes and save the place: later connects keep the meshes. That's how the older models got there too.
- A pack inserted by `insert_asset` came turned 90 degrees. `import_pack`'s turn check reads box-shaped pieces, and
  round hats gave it nothing to go on. Check one front detail's position (a beak at -Z) and turn the pieces back.
- The "Modifying packages" box can block Studio from closing: press OK, never Revert Changes.

**Rule:** if a desktop click fails twice, write the model file from code. Always check a synced model's `MeshId` in
Studio, not only that the model exists.
