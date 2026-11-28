# Rojo live sync leaves MeshParts empty: rebuild them with CreateMeshPartAsync

**What happened:** Snow Day Shovelers, 2026-11-28. `assets/Tools.rbxm` was replaced by a text `Tools.rbxmx` (written
by a script, with `MeshContent` uris). After Rojo live-synced it into a running Studio, **every** tool (all 9, not
only the new ones) was invisible in a playtest. `MeshId` still read right, but the parts had no geometry: plugins and
scripts can't write a MeshPart's mesh, so Rojo's live sync can't either. `rojo build` writes the file correctly.

**Fix in the running place** (Edit mode, through the Studio connection), then save the place:
```lua
local AssetService = game:GetService("AssetService")
for _, old in folder:GetDescendants() do
	if old:IsA("MeshPart") then
		local new = AssetService:CreateMeshPartAsync(Content.fromUri(old.MeshId))
		new.Name, new.Size, new.CFrame = old.Name, old.Size, old.CFrame
		new.Color, new.Material, new.Transparency = old.Color, old.Material, old.Transparency
		new.Anchored, new.CanCollide, new.CanQuery, new.CanTouch = true, false, false, false
		new.Parent = old.Parent
		old:Destroy()
	end
end
```
59 parts took a second. Better than swapping in staging copies (that only covers the models you just imported).

**Mind:** after any change to a models file, look at a model in a playtest, not only at `MeshId`. Tell the other
person to rebuild with `rojo build` or run the same fix.
