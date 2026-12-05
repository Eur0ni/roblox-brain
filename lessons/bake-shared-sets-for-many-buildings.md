# Many buildings, one texture library: bake repeating sets, trim strips and a detail atlas per palette

**What happened:** Tidewright, 2026-12-03. Five approved harbor houses had procedural (Cycles) materials. Baking each
house its own maps would have cost five times the texture memory and never tiled. Instead:
- **Seven repeating sets** at 1024 px, plus worn iron at 512: rubble wall, limewash, plaster, dressed stone, slate,
  structural timber, worn iron. Each set is 3 maps (colour, normal, roughness); the iron has a fourth, a metal map.
- **One TRIM strip set** for the wall bottoms (footing stones, damp bands).
- **One detail atlas per palette** (shutters, doors, frames, glass with the room behind, plants, pots, ring).
- **A tint per set per house** (SurfaceAppearance.Color) keeps each house's own stone and slate tone.

Result: 33 maps at 1024 px plus 4 at 512 for all five houses, 6-9 material parts per house. Same cameras as the
approved procedural renders, and at three-quarter distance the two are hard to tell apart.

**How (all in `Tidewright/art/production/harbor/bake/`):**
- **Bake repeating tiles on a flat plane, not on the building.** Bake in a calm patch of procedural space with the
  recipe's height fixed. Flat-plane shortcuts (one projection plane, AO = 1, edge wear = 0) took one map from more than
  17 CPU-minutes to about 90 s.
- **Make the tile seamless by image quilting.** Bake it a little larger than the tile. Fold the overlap back with a
  minimum-error cut (dynamic programming along the strip), so the seam runs where the stones differ least. Then even
  out the brightness with a broad Gaussian, so no single dark stone marks the repeat.
- **The damp band continues the wall tile.** Each trim strip is the wall tile's own bottom rows with the damp added.
  On the building, the wall is cut at the band's top and the band's V follows height, so wall and band meet without a
  seam.
- **Detail atlas: bake real pieces in place.**
  - Take the largest piece of each type from a real approved house. Lift it into its own object with the same
    matrix, so object-space noise and height wear stay as they are. Give it region UVs and remove it from the house,
    so nothing coincides with it during the bake.
  - Give flat parts a card unwrap (front, long edges, ends).
  - Then every shutter of that palette, on every house, maps onto the one shutter picture. The trade-off: no small
    differences between shutters any more.
- **Bake the base colour through an emission rewire, not a DIFFUSE colour pass.** A metal's diffuse albedo is zero,
  so the DIFFUSE colour pass bakes brass and iron black. Route the Base Color input into an Emission shader for one EMIT
  bake (same trick for the metal map).
- **Two-UV-layer recipes** (timber grain reads UVs in metres): give the recipe a second, render-active layer in metres
  and bake through the 0-1 layer. With a single layer the tile came out as black stripes.
- **Judge the bake against the approved procedural render with the same camera, light and samples.** Count triangles
  per set (see [blender-materials-clear-resets-face-slots](blender-materials-clear-resets-face-slots.md)).

**Still to verify in Studio:** that SurfaceAppearance.Color tints like Blender's multiply, and the real
GraphicsTexture memory.

**Bigger pieces (Tidewright, 2026-12-05):** landmark buildings had pieces bigger than the house atlas regions (doors,
big window frames, shop windows, awnings, a forecourt). Squeezing them into the atlas stretched the texture. Four more
shared tiling sets (PAINTED, GLASS, CANVAS, COBBLES) fixed it without touching the approved houses' maps. Shop windows
use a glass set with a dim room behind, not a curtain tile (repeated curtains looked like wallpaper).
