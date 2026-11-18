# blender-brickkit: toy-brick models from a Blender script

Builds "Brick Toon" models (studded micro bricks, no outlines) in Blender from a plain grid of
cells, so a model is a small Python script anyone can rebuild and tweak. First used for the
Airplanes paper planes (`Airplanes/art/planes/scribble.py` is a single model,
`art/planes/pack_folds_1.py` a batch of 5).

| File | What it does |
|---|---|
| `brickkit.py` | `build(cells, parent, collection, glow, tag="")`: `cells` is `{(x, y, z): "RRGGBB"}` (1 unit wide, z in plates). One mesh per colour named `C_<hex>` / `C_<hex>_glow` (plus `__<tag>` when given), studs only on open tops, a thin seam between bricks |
| `stage.py` | Preview look (dark purple stage, soft key + fill light, 3/4 ortho camera), `trail_preview`, `face_roblox_front` (turns the model 180°), `export_glb` (only the model, no camera/lights) |
| `planekit.py` | For batches: drawing helpers (`put` mirrors a cell to the other wing, `column` fills the steps of a steep V wing, `keel`, `hashed` fixed scatter), `preview(module, png)` renders one model alone, `export_pack(modules, glb)` puts a whole batch into one `.glb` |
| `refcrop.py` | Crops a reference picture with a pixel grid, enlarged: read outline points off it (step 1 of `lessons/copy-the-reference-picture-measured.md`) |
| `refsheet.py` | Renders models in a neutral grey studio from three views, each under its reference picture, on one sheet (uses the game's `modelkit.py`) |
| `studkit.py` | Shapes in studs for big props and creatures (Airplanes World 4): a `Grid` with `ellipsoid`, `tube`/`path`, `cone`, `cylinder`, `box`, `line`, `fill`/`carve`/`paint`, toy `eye`s, and `stamp` (a piece built on its own, turned and scaled into the model); scenery: `base_plate`, `rock`, `fern`, `palm_crown`. See `lessons/concept-sheets-to-brick-models.md` |

## Use (one model)
1. Copy the files into the game's `art/blender/`, write `art/<kind>/<id>.py` with `cells()` and
   `make(export_path)` (copy the plane example).
2. Run it in Blender (Scripting tab, or the Blender MCP), with `art/blender` on `sys.path`.
3. Studio: Import 3D the `.glb` (it lands inside `Workspace.Scene`), then paint it from the
   `C_<hex>` names (Airplanes has `tools/PrepareImport.luau`: colours, Neon for `_glow`,
   PrimaryPart, no collisions).
4. Right-click → Save to File into the game's `assets/` folder (check where it really landed:
   Studio remembers the last folder).

## Use (a batch: fewer clicks for the user)
A model module has `ID`, `LENGTH`, `GLOW`, `TRAIL`, `TRAIL_WIDTH` and `cells()`. A batch script
lists 5 modules and calls `planekit.preview` for each picture, then `planekit.export_pack`.
**Always pass a `tag`** (planekit does it with the id): without it, two models in one Blender
file share mesh names like `C_FFFFFF`, and rebuilding one deletes the other's mesh.
In Studio: one Import 3D (`Scene` holds one model per plane), prepare them through the MCP, put
them in a Folder named like the pack, one Save to File → `assets/Planes/<pack>.rbxm`. The game's
loader must look one level into such Folders (Airplanes `AssetLoader.custom`). Rojo drops the
PrimaryPart from `.rbxm` files, so the loader picks it again: the part holding the pivot, else
the biggest part (`lessons/rojo-rbxm-loses-primarypart`).

## Numbers that worked
A 30-brick-long plane: 519 bricks → 5 meshes, ~15k triangles (Roblox allows 20k per mesh).
The chunkiest (2-layer cardboard, 1004 bricks): ~20k triangles over 7 meshes, biggest mesh 6.6k.
Plates 0.4 tall, studs r 0.3 / h 0.2 with 8 sides. Steep V wings: 2 plates up per brick out.
Glow colours must be saturated: Neon turns pale colours white.
