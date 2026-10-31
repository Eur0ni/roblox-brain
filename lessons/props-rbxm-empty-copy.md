# Saving props from Studio can save an empty copy

**What happened:** after editing `ServerStorage.Props` in Studio, Rojo made a second "Props"
folder with every MeshId empty, and that one got saved over `Props.rbxm` (3 MB became 129 KB,
new models gone). Another time, on reconnect, Rojo deleted the newest prop that wasn't in the
saved file yet.

**Fix:** keep new props in an untracked backup folder (`ServerStorage._NewPropsBackup`), restore
the `.rbxm` from Git, delete all Props folders, reconnect Rojo, add the props back, save again.
Remove duplicates by name afterwards (Rojo may copy hand-added props twice).

**Rule:** back up new props before every reconnect. Before committing an `.rbxm`, check its size
against the last good one and that the new prop names are inside.
