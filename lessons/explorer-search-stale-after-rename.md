# Explorer search shows the old item after a rename: check the selection before Save to File

**What happened:** Snow Day Shovelers, 2026-11-25. To Save to File four staging folders with desktop clicks, each one
in turn was renamed `ZZSaveNow` (so the Explorer search found just it) through the Studio connection. The second save
wrote the PREVIOUS folder (13 props) into `Tools.rbxm`: the Explorer kept showing the old search result after the
renames, and the right-click picked that row. The file sizes gave it away (Props 210 KB, "Tools" 210 KB).

**Fix:** after renaming, clear the search box and type it again (the filter recomputes), right-click, then ask the
Studio connection `Selection:Get()` and check it is the right folder (name and child count) BEFORE clicking Save to
File. After saving, check each file's size and what Rojo synced (`ReplicatedStorage.Assets.<Category>` children).
Overwriting asks "already exists, replace?" (Yes is left of the default No).

**Also (2026-11-26):** the Explorer panel showed only three rows, so a search result inside `AssetStaging` sat
below the edge. Parenting each folder straight under ServerStorage (unique names `SaveMe<Category>`) put it on the
second row every time, at the same screen spot. The Save window opens a second or two late: a long typed path lost its
first letters ("path does not exist"); the window was already in `assets`, so typing only `Finds.rbxm` worked. A
drag aimed at the divider under the Explorer grabbed the next panel's title and moved the panel instead.

**Rule:** a desk-click right-click acts on the row under the mouse, not on what you selected in code: verify the
selection through the Studio connection before every Save to File, and verify every saved file's contents.
Related: `import-3d-by-desktop-clicks`, `desk-typing-follows-caps-lock`, `save-to-file-remembers-folder`.
