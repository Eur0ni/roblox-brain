# blender-brickkit: toy-brick models from a Blender script

Builds "Brick Toon" models (studded micro bricks, no outlines) in Blender from a plain grid of
cells, so a model is a small Python script anyone can rebuild and tweak. First used for the
Airplanes paper planes (`Airplanes/art/planes/scribble.py` is a full example).

| File | What it does |
|---|---|
| `brickkit.py` | `build(cells, parent, collection, glow)`: `cells` is `{(x, y, z): "RRGGBB"}` (1 unit wide, z in plates). One mesh per colour named `C_<hex>` / `C_<hex>_glow`, studs only on open tops, a thin seam between bricks |
| `stage.py` | Preview look (dark purple stage, soft key + fill light, 3/4 ortho camera), `trail_preview`, `face_roblox_front` (turns the model 180°), `export_glb` (only the model, no camera/lights) |

## Use
1. Copy both files into the game's `art/blender/`, write `art/<kind>/<id>.py` with `cells()` and
   `make(export_path)` (copy the plane example).
2. Run it in Blender (Scripting tab, or the Blender MCP), with `art/blender` on `sys.path`.
3. Studio: Import 3D the `.glb`, then paint it from the `C_<hex>` names (Airplanes has
   `tools/PrepareImport.luau`: colours, Neon for `_glow`, PrimaryPart, no collisions).
4. Right-click → Save to File into the game's `assets/` folder (check the folder: Studio
   remembers the last one).

## Numbers that worked
A 30-brick-long plane: 519 bricks → 5 meshes, ~15k triangles (Roblox allows 20k per mesh).
Plates 0.4 tall, studs r 0.3 / h 0.2 with 8 sides.
