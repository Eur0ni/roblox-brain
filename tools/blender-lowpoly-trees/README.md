# blender-lowpoly-trees: stylised low-poly trees from a Blender script

Smooth (not brick) low-poly trees, built entirely in code, so anyone can rebuild and tweak them. First used in
Airplanes (2026-11-11): `trees.py` (three plain leafy trees the game recolours) and `spirittrees.py` (four magic
blossom trees from a concept sheet, with glowing lanterns and particle markers). Pictures: `*-preview.png`.

Run headless: `blender --background --factory-startup --python spirittrees.py`. It writes a `.glb` (all trees in one
file), a `.blend` and a preview `.png` next to the script.

## Ways of building (copy the helpers from `spirittrees.py`)
| Helper | What it makes | Cheap because |
|---|---|---|
| `tube(group, points, radii, sides, twist, groove)` | Trunks, branches, roots: a tube along a smooth (Catmull-Rom) curve | `twist` turns the ring as it climbs and `groove` pushes every other side in: spiral bark with no extra geometry |
| `roots(...)` | Root flares: short tubes from inside the trunk out to just under the ground | A few tapered tubes instead of sculpting |
| `puff(c, r, h, scheme)` | A round leaf cluster: 3 stacked "skirts" on a dome, each hem a zig-zag of petal tips hanging over the skirt below, turned half a tip | Reads as hundreds of shingled petals; ~200 triangles. Darker underside disc + lighter top skirt = a gradient with no texture |
| `blob(...)` | Lumpy low-poly balls (rocks, plain canopies, glow dots) | 7x4 segments with jitter |
| `flower(...)` | A glowing five-petal blossom | A 10-sided tube with `groove` 0.55 is a star |
| `lantern(...)` | A hanging lantern: cord, cap, glowing body | Separate `LanternGlow` piece, Neon in Roblox |
| `G.mark(name, pos)` | A `Point_<name>` marker | Becomes an Attachment in Roblox (see below) |

## Into Roblox
- Each piece is one mesh, named `C_<hex>[_glow]__<treeId>__<Piece>`. The game's importer (Airplanes
  `tools/ModelImport.pack`) paints it from the hex and makes `_glow` pieces Neon. Recolour in code by `__<Piece>`
  (Airplanes `Props.tree` paints Trunk/Leaves/Top with a random leaf pair).
- `Point_Pivot` = the ground under the trunk. Other `Point_<Name>` markers become Attachments: hang ParticleEmitters
  on them in the map builder (falling petals at `Petals<n>`, rising glow at `Wisp<n>`, twinkles at `Lantern<n>`).
  Keep rates low (1/s): a stage has dozens of trees.
- Sizes: 11-16 studs at scale 1. Scale with `Model:ScaleTo` and turn at random (`PivotTo` with a random Y angle), so
  one model never looks copied. Check in Studio that no crown reaches over the walkway (measure each part's box).
- Budget: 250-450 triangles for a plain tree, 1,750-3,250 for a fancy one.
- Flat shading (`face.smooth = False`) to sit next to a brick map.
- Preview colours: convert hex to linear first (lesson `blender-hex-colours-linear`).
