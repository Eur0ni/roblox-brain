# AssetLoader: custom models with code-built placeholders

Build every model the game needs as a simple placeholder in code, and let real models replace
them later with no code changes. If `ReplicatedStorage.Assets.<Category>.<Id>` exists, the loader
clones and prepares it; otherwise it calls your placeholder function.

## Install
1. Copy `AssetLoader.luau` to `src/shared/`.
2. In `default.project.json`, under `ReplicatedStorage`, add:
   `"Assets": { "$path": "assets" }`
3. Make the folders, one per category, each with an empty `.gitkeep` so Git keeps them:
   `assets/Planes/.gitkeep`, `assets/Targets/.gitkeep`, ...
4. Restart `rojo serve` and reconnect (a new project folder needs a restart).

## Use
```lua
local AssetLoader = require(ReplicatedStorage.Shared.AssetLoader)

-- A held or moving thing: welded to its PrimaryPart, 6 studs long, with a Grip attachment.
local plane = AssetLoader.get("Planes", planeId, function()
	return PlaneModel.build(planeId, 1)
end, { moving = true, longest = 6, attachments = { Grip = Vector3.zero } })

-- A prop that stands still: anchored, no collisions, with a HitPoint attachment.
local target = AssetLoader.get("Targets", targetId, function()
	return TargetModel.build(targetId)
end, { attachments = { HitPoint = Vector3.new(0, 5, -1) } })
```
Make the placeholder follow the same rules as a custom model (PrimaryPart, front = -Z, the same
attachments), so the rest of the game never has to care which one it got.

## Adding a real model (write this into the game's docs/ASSETS.md)
- Name the model exactly like the id. Right-click it in Studio → **Save to File...** →
  `assets/<Category>/<Id>.rbxm`. Rojo copies it in. Don't drop it into `ReplicatedStorage.Assets`
  by hand: Rojo removes things it has no file for, and teammates never get it.
- A Model with a **PrimaryPart**, the front facing **-Z** (lessons/props-face-minus-z), the
  **pivot at the bottom centre** for things that stand on the ground, and the attachments the
  game uses (e.g. Grip, HitPoint). Missing attachments are added on the PrimaryPart.
- Anchored/CanCollide don't matter: the loader sets them. Scripts inside are deleted.
- One person per `.rbxm` at a time (lessons/binary-files-dont-merge). Imported `.glb` files lose
  their colours (lessons/glb-import-loses-colours).

## Notes
- Scaling uses `ScaleTo(GetScale() * ...)` (lessons/scaleto-is-relative).
- Move a prepared moving model with `PivotTo` (whole model) before it enters the world: its
  WeldConstraints keep whatever offsets the parts have at that moment.
