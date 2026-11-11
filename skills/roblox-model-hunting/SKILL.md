---
name: roblox-model-hunting
description: Roblox projects only. Use when a Roblox game needs a 3D model or prop (a creature, furniture, decoration) from the Creator Store or the team's library - finding, comparing, scanning for malware, preparing and recording asset ids. Not for non-Roblox projects.
---

# Find a good model

Needs the Roblox Studio MCP connected and Studio in front (screenshots hang when it's
minimized). The brain is the `roblox-brain` folder next to the game folders (`../roblox-brain`).

## 1. Check the library first
- `roblox-brain/assets/models.md`: is there a model that fits (name, style tag, notes)?
- `roblox-brain/assets/blocked.md`: never use anything listed there.
- The game's own props library (usually `ServerStorage.Props`) and
  `roblox-brain/assets/props/*.rbxm` (already vetted and prepared).
If one fits the game's style, use it and skip to step 6.

## 2. Search
Search the Creator Store through the MCP's asset search/insert tools. Prefer verified creators
and models with good ratings. Skip: keyword-stuffed names, "free model pack" bundles, anything
from a creator on the blocked list, and things that must move in pieces but are one mesh (wings,
doors, jaws: see `lessons/one-piece-meshes-cant-animate.md`). If nothing good exists, say so and
suggest a generated mesh or the user's own model (`tools/slim-glb`).

## 3. Insert 2-3 candidates into a test folder
Put them in `Workspace._ModelTest`, side by side, away from the map, standing on a small
floor, lit. Never straight into the map.

## 4. Scan every candidate
Run in Edit mode:
```lua
local found = {}
for _, d in workspace._ModelTest:GetDescendants() do
	if d:IsA("LuaSourceContainer") or d:IsA("BaseRemoteEvent") or d:IsA("RemoteFunction")
		or d:IsA("BindableEvent") or d:IsA("BindableFunction") or d:IsA("Sound")
		or d:IsA("LayerCollector") or d:IsA("TextBox") or d:IsA("ProximityPrompt")
		or d:IsA("ClickDetector") or d:IsA("Tool") then
		table.insert(found, d.ClassName .. "  " .. d:GetFullName())
	end
end
print(#found .. " suspicious objects\n" .. table.concat(found, "\n"))
```
- Any script you didn't expect, a remote, a GUI, or a name like "Runtime", "ScreenBuilder",
  "Crash", "CoreValidation": **delete the whole candidate** and add it to `assets/blocked.md`.
- Harmless leftovers (a weld script in a chair, a seat): delete them; keep the model.
- Also check size (parts and triangles): huge models hurt phones.

## 5. Compare, one screenshot
Take **one** screenshot of all candidates together from a player's eye height. Pick the one that
fits the game's style best (the same look as the other props), show the user, and say why.

## 6. Prepare it
- Strip every script, sound, seat and hitbox you don't need. Anchor all parts.
- Turn it to face -Z at yaw 0, pivot at the bottom center, `Height` attribute:
  `PropKit.prepare(model, yawFix)` (`roblox-brain/modules/PropKit`).
- Decorations: `CanCollide`, `CanQuery`, `CanTouch` off on the visual parts; for big props add one
  invisible "Collider" box. Recolour if the style needs it.
- Give it a clear PascalCase name and move it into the props library.
- If the game keeps props in an `.rbxm` (see `roblox-brain/assets/README.md`), ask the user to
  right-click Props → Save to File and overwrite the file, then check its size before committing.

## 7. Clean up and record
- Delete `Workspace._ModelTest`.
- Add the id and a one-line description to the game's asset config (e.g. `Config/Assets.Models`).
- New good model? Add a row to `roblox-brain/assets/models.md` (id, creator, what,
  style, notes) and new bad ones to `assets/blocked.md`. Write them to the brain yourself, without asking (Jakub, 2026-11-11).
