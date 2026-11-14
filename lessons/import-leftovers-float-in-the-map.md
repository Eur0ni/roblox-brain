# Imported packs left in the Workspace show up in the game

**What happened:** on 2026-11-15 (Airplanes) the owner imported two packs (Import 3D, `ModelImport.pack`, Save to File)
and then saw "stands floating in the first world". The real stands were fine. The floaters were the import's own Folders
still in the place's Workspace: Import 3D drops a model where the camera looks (19 studs up; another pack was under the
ground), and Save to File leaves the original where it is.

**Fix:** after Save to File, delete the pack's Folder from the Workspace (compare its part counts with the copy in
`ReplicatedStorage.Assets` first), then the owner saves the place. Wrap the delete in a ChangeHistoryService recording so
Ctrl+Z brings it back.

**Rule:** the import steps end with "delete the imported Folder from the Workspace". Before a playtest after an import,
list `workspace:GetChildren()`: in Edit mode it should hold only the map.
