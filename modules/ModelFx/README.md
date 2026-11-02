# ModelFx: sparkles, orbit rings and bobbing parts, drawn by each client

The server only **tags** a model (`FxMarkers`: a CollectionService tag plus a few attributes);
every client draws the effect itself (`ModelFx`). So nothing moves on the server, nothing costs
network traffic, effects exist only near the camera, and sparkles thin out on low graphics.
First used for the Airplanes targets (tiers 1-5 get more sparkles and rings).

| Tag | Put on | Effect | Attributes |
|---|---|---|---|
| `FxSparkles` | an invisible box Part | four-point star sparkles floating inside the box | `Color`, `Rate` |
| `FxOrbitRing` | an Attachment | a glowing ring (two curved Beams + 3 Neon beads) turning around it, slightly tilted | `Radius`, `Color`, `Tilt`, `Speed` |
| `FxBob` | any Part | floats up and down around its resting place | `Amplitude`, `Speed` |

## Install
1. Copy `FxMarkers.luau` to `src/shared/` and `ModelFx.luau` to `src/client/`.
2. In the client start script: `require(script.ModelFx).init()`.
3. Settings are at the top of `ModelFx.luau`: `NEAR` (studs from the camera, default 180),
   ring width and beads.

## Use
On the server (or wherever the model is built), **before** the model is moved into place:
```lua
local FxMarkers = require(ReplicatedStorage.Shared.FxMarkers)

FxMarkers.sparkles(model, Color3.fromHex("#fff27a"), 4) -- 2-5 a second is plenty
FxMarkers.orbitRing(model.PrimaryPart, Vector3.new(0, 1.5, 0), 7, Color3.fromHex("#6ff7ff"))
FxMarkers.orbitRing(model.PrimaryPart, Vector3.new(0, 4, 0), 5.5, Color3.fromHex("#ff47f5"), -14, -35)
FxMarkers.bob(shardPart, 0.35)
```
A one-off emitter on the client (e.g. sparkles behind a flying plane):
```lua
local sparkles = ModelFx.sparkles(color, 10)
sparkles.Parent = plane.PrimaryPart -- a moving part leaves sparkles behind
```

## Notes
- Rings are Beams bent with `CurveSize` (lessons/glowing-rings-from-beams); a ring of small
  parts reads as loose dots. The beads make the turning visible.
- Bobbing works from each part's recorded resting place, never the model's live pivot
  (lessons/client-motion-drift). Don't also move that part from other client code.
- The sparkle texture is the built-in `rbxasset://textures/particles/sparkles_main.dds` (no upload).
- Neon turns pale colours almost white: use saturated glow colours (tools/blender-brickkit).
- The markers are ordinary instances, so they also work on imported meshes: tag after cloning.
- **Status:** written for Airplanes on 2026-11-02, not yet playtested there. The first game that
  playtests it should fix anything here.
