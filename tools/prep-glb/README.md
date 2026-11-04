# prep-glb: get a brick .glb ready for Import 3D (keeps the studs)

For our own toy-brick models made in three.js or Blender as a `.glb`. Studio's importer drops
plain material colours (`lessons/glb-import-loses-colours`). [slim-glb](../slim-glb/) fixes that
too, but it also simplifies the shapes, which melts the studs on a brick model. This script
keeps every triangle and only:

- writes each piece's colour into its name: `<piece>_C_rrggbb`, glowing (emissive) pieces
  `<piece>_Neon_rrggbb`. Linear glTF colours become normal sRGB hex, snapped to the game's
  `Palette.luau` colour when one is very close.
- splits a piece coloured by vertex colours (`COLOR_0`, several colours in one piece) into one
  piece per colour, each named after its colour (`<piece>_1_C_rrggbb`, ...). Studio would show
  those colours almost black (`lessons/glb-import-loses-colours`). Grey vertex colours are only
  shading and are left alone.
- scales the model (`-Scale`, default 0.5: a 1-unit brick in the file becomes a 0.5-stud micro
  brick), and drops any plain scale on the top node (three.js exports often have one, like
  0.008: `lessons/threejs-glb-quirks`).
- adds tiny marker pieces: `Point_Pivot` at the origin (the bottom centre) and `Point_HitPoint`
  in the front middle of the glowing pieces (a target's bullseye). `-Points "Name=x,y,z;..."`
  adds or moves markers (file units, before scaling); `-NoAutoHitPoint` skips the automatic one.
- builds each piece's own move/turn into its own copy of the mesh (three.js exports loose
  bricks this way, often sharing one mesh), and turns an empty node that is only moved (like a
  `HitPoint` node) into that `Point_` marker. Mirrored pieces stop it.
- prints the triangles per piece and warns over 20,000 (Roblox's limit per MeshPart).

Pure Windows PowerShell 5.1, nothing to install. First used for the Airplanes Targets 2 and 3 (vertex colours: Target 5).

## Use
Copy `prep_glb.ps1` into the game's `scripts/`, then in a terminal **in the game folder**:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/prep_glb.ps1 models/src/target2.glb
```
It writes `models/out/target2/target2.glb` (keep `models/out/` git-ignored). The palette is read
from `src/shared/World/Palette.luau` (`-Palette` for another file; without one, colours are
kept as they are).

## The model needs
- The bottom centre at the origin, Y up. Any units: pick `-Scale` from the height you want
  (file height × scale = studs). Bricks of 1 unit → `-Scale 0.5`; Airplanes Target 3 was
  0.188 units tall → `-Scale 88` for 16.5 studs.
- The front facing +Z in the file (glTF's front): the importer turns it to Roblox's -Z.
- Pieces may be moved and turned (they get baked), but not mirrored.
- One colour per piece (a material colour, or vertex colours, which get split by colour). Name
  pieces clearly (`board_frame`, `neon_centre`): the names survive.
- Keep the original in `models/src/`, not in `models/out/`: next to the prepped file it gets
  imported by mistake.
- **About 10,000 triangles.** The heavy part is the studs: 16-sided studs made the first
  Target 2 55,000 triangles; with low-sided studs the same model was 11,000.

## After importing in Studio
Import 3D (scale unit studs) lands it in `Workspace.AuxScene` (three.js) or `Workspace.Scene`.
Run [ModelImport](../voxels-to-obj/ModelImport.luau) on it: it unwraps the scene, paints the `C_`
pieces, makes the `Neon_` pieces glow, turns the markers into the pivot and attachments, and
sets Anchored, no collisions, CollisionFidelity Box. Then Save to File as `.rbxm`.
