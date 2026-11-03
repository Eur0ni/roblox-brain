# voxels-to-obj: Brick Toon meshes without Blender

Turns a voxel layout (one brick per cell) into **one low-poly studded mesh** for Studio's 3D
Importer: an `.obj` + `.mtl` + a small palette `.png` that holds the colours. Pure Windows
PowerShell (5.1), nothing to install: no Python, Node or Blender. First used for the Airplanes
Target 1 (`Airplanes/models/src/target1.ps1`, copied here as `example-target.ps1`).

| File | What it does |
|---|---|
| `voxels_to_obj.ps1` | Reads a generator `.ps1`, a voxel list `.txt` or a MagicaVoxel `.vox`. Drops faces hidden between bricks, merges flat faces of one colour (greedy meshing), adds a 6-sided stud on every open top, puts Neon colours in their own objects (`Neon_rrggbb`), adds `Point_<Name>` marker objects for attachments, and splits anything over 20,000 triangles |
| `preview_obj.ps1` | Draws the `.obj` as a PNG from the upper right, to check a model without Studio |
| `ModelImport.luau` | Studio Command Bar helper that finishes the import: Neon parts, attachments from the markers, pivot, PrimaryPart, Anchored, no collisions, CollisionFidelity Box |
| `example-target.ps1` | A full example layout (a target on a grass base with a splash of loose bricks) |

**This tool or [blender-brickkit](../blender-brickkit/)?** Both make the same Brick Toon look.
Blender gives nicer previews and thin seams between bricks, and exports one mesh per colour.
This one runs anywhere Windows does, makes one mesh for all colours (one texture), and does
attachment points too. Use whichever the game already uses.

## Install (into a game)
- `voxels_to_obj.ps1` and `preview_obj.ps1` → the game's `scripts/`.
- `ModelImport.luau` → the game's `tools/` (synced to `ServerStorage.Tools`).
- Layouts go in `models/src/`; the tool writes `models/out/<name>/`. Put `models/out/` in
  `.gitignore` (it can be made again any time).

## Layout format
One command per line, `--` starts a comment. Y is up, the model's **front faces -Z**, and voxel
`(x, y, z)` fills the cube from `(x, y, z)` to `(x+1, y+1, z+1)`. Put the bottom centre at
`(0, 0, 0)`: that becomes the pivot.
```
color red #f2382c
color glow #6ff7ff neon        -- a Neon colour (its own MeshPart)
box   -3 0 -3 2 0 2 red         -- filled box, both corners included
voxel 0 1 0 glow
clear 0 0 0 0 0 0               -- remove voxels
point HitPoint 0 22 -1.4        -- an attachment (any name), can be fractional
```
A generator `.ps1` just outputs those lines (see `example-target.ps1`: loops, a seeded
`System.Random` for scatter, `Put "voxel $x $y $z green"`). A MagicaVoxel `.vox` works too
(Z-up is turned to Y-up; emissive materials become Neon; only the first model is used).

## Use
1. `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/voxels_to_obj.ps1 models/src/<name>.ps1`
   (options: `-BrickSize 0.5` studs, `-HeightRatio 1`, `-MaxTriangles 20000`, `-NoStuds`,
   `-NoImporterTurn`). The `.obj` is stored turned 180° on purpose: Studio's importer turns it
   back, so the front faces -Z in Studio (lessons/glb-import-faces-backwards).
2. Check it: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/preview_obj.ps1 models/out/<name>/<name>.obj`
   (it turns the model back, so you see the front).
3. Studio, Edit mode: **Home → Import 3D** → the `.obj` (keep the 3 files together; scale unit
   studs). It lands inside `Workspace.Scene` or straight in the Workspace under the file's name,
   sometimes under the ground: look in the Explorer (lessons/import-3d-scene-wrapper).
4. Select it, then in the Command Bar: `require(game.ServerStorage.Tools.ModelImport:Clone()).prepare("<id>")`
5. Right-click → **Save to File...** → `assets/<Category>/<id>.rbxm` (lessons/save-to-file-remembers-folder).
   Rojo drops the PrimaryPart from `.rbxm` files, so the game's loader should pick the biggest
   part (lessons/rojo-rbxm-loses-primarypart); ModelImport makes that the same part.

## Numbers that worked
- 1 brick = 0.5 studs, cubes, studs r 0.3 / h 0.18 bricks, 16 triangles each.
- The example target: 2,709 bricks → 660 merged faces + 521 studs = 9,656 triangles, about
  15 × 16.5 × 11 studs, made in ~9 s. Studs are most of the triangles: a big flat top costs more
  than a tall wall.
- Palette PNG: 16 × 16 pixels per colour, each face's UV on its colour's centre (no bleeding).
- **Not yet imported into Studio** (as of 2026-11-02). Whoever imports the first one: write down
  here what the importer did (names, materials, scale) and fix anything.

## PowerShell traps (they cost time here)
- **Variable names ignore case:** `$prims` and `$Prims` are the same variable, so a loop
  variable can wipe out a list (and in functions, callers' variables are visible). Use clearly
  different names.
- **Decimals follow the PC's language:** on a Czech PC `1.5` prints as `1,5`. Format and parse
  with `[Globalization.CultureInfo]::InvariantCulture` for files other programs read.
- **Windows PowerShell breaks quotes inside arguments to programs** (e.g. a `git commit -m`
  message with `"` in it splits into several arguments). Write the text to a file and use
  `git commit -F file`.
- `powershell -File x.ps1 | Select-Object -First 10` stops the child early and it reports exit
  code 255: that's not a real failure.
