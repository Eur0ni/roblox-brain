# Import 3D drops bones that move no vertices, and may mirror the rig's sides

**What happened:** Tidewright, 7 Dec 2026. The Kraken came out of Blender with 42 bones; after Import 3D the model had
41. `Krk_Front`, a helper bone that only marked the front and had no vertex weights, was gone ("Keep Zero Influence
Bones" is off by default). The code-driven rig used it to find the body's forward direction, so `Rig.new` would have
crashed. The same import also put the two long tentacles on **-X** where the Blender script said +X, so arm
directions written into the code by hand would have bent every arm the wrong way.

**Fix:**
- Don't name a helper bone in code. Find forward from two weighted bones (here opposite arms, `Krk_A01_1` and
  `Krk_A05_1`), or pass a fixed rest direction.
- Read directions from the imported rest pose at runtime: right after cloning, before any pose,
  `rig.bodyInv * pivot:PointToObjectSpace(bone.WorldPosition)` for each limb's tip gives its outward direction in
  the body frame, whatever the import did to the axes.
- After every import, count the bones in Studio against the Blender facts file (`life2-facts.json`) and list any
  missing names.

**Rule:** Bones without weights don't survive Import 3D unless you tick the box. Code must not depend on them, and
must never assume left/right from the Blender script: measure the imported model.
