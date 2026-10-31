# PropKit: one way to prepare and place props

Every prop in a library folder follows one convention: **faces -Z at yaw 0, pivot at the bottom
center, a `Height` attribute**. Then placing is always "stand it here, this tall, turned this
much", and facing mistakes are fixed once in the library, not at every placement.

## Install
Copy `PropKit.luau` to `tools/` (for builder scripts) or `src/shared/` (if the game places props
at runtime too). The props library usually lives in `ServerStorage.Props`, synced by Rojo from an
`.rbxm` file (see the HauntedHouseBLOX setup in `assets/README.md`).

## Use
```lua
local PropKit = require(game.ServerStorage.Tools.PropKit:Clone())
local Props = game.ServerStorage.Props

-- Once, for a new vetted model (in Studio, Edit mode), then move it into Props:
PropKit.prepare(workspace._ModelTest.Gargoyle, 90) -- turn 90° so it faces -Z

-- In a builder script:
PropKit.placeSized(Props, roomFolder, "Gargoyle", Vector3.new(10, 0, -20), 6, 180) -- 6 studs tall, facing +Z
PropKit.deco(Props, roomFolder, "Candles", Vector3.new(4, 3.2, -18), 1.5) -- non-colliding decor
```

## Lessons built in
- `ScaleTo` is relative to the import size, so scaling uses `GetScale()` (`lessons/scaleto-is-relative.md`).
- Decorations don't collide (`lessons/part-count.md`); give big props one invisible "Collider" box instead.
