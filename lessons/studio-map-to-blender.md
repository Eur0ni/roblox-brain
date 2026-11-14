# Getting the real map out of Studio into Blender

**What happened:** for Airplanes' icon and thumbnails (2026-11-13/14) Jakub asked "why not use our actual map". The
Studio MCP can't save a place or model to a file, and the Assistant's HttpService can't reach localhost (its "HTTP
allowlist" blocks it), so there was no direct way to send the parts out.

**Fix:** a read-only Luau script walks the map's parts and `print`s them as compact records; Studio writes every
printed line to its log file (`%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log`). A printed line is cut at about
1000 characters, so the script packs records into numbered lines of up to 820 characters with a tag
(`MD|<n>|...`), and a `grep | sed | tr` turns the log into one CSV row per part: kind (block, wedge, ball,
cylinder, mesh), position, size, the 9 rotation numbers, colour hex, material, transparency, studs, and for meshes
their name (the node name in our own .glb files, so Blender can put the same model there). Blender rebuilds each
part: Roblox (X, Y up, Z) -> Blender (x, -z, y), the rotation turned with the same matrix.

**Rules:**
- Dump only the models you need (an `ONLY` list), with a new tag per dump so old lines in the log don't mix in.
- Our meshes come back by name from our own .glb files; anything else (Creator Store meshes) is skipped.
- The map's baseplates end somewhere: add your own ground out to the horizon, or the edge shows as sky.
- Model markers built by our Blender kits (`Point_HitPoint` etc.) are tiny boxes round the point with the object at
  the model's origin: take the middle of the box's corners, not the object's position.
- Copy from `Airplanes/prototypes/marketing/dump_map.luau` and `icon_realmap.py` (`build_map`).
