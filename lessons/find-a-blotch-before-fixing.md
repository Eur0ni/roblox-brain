# A blotchy baked texture: crop the same spot in source, bake and fix before changing anything

**What happened:** Tidewright, 2026-12-03. A reviewer saw a blotchy floor inside a baked brass lantern and asked
whether the source material, the UVs or the bake caused it. Re-baking at a higher resolution or repacking the UVs
would have cost hours and changed nothing.

**How it was found:** one sheet with the same crop (same camera, same pixels) of three renders: the procedural material
before any bake, the baked v1 and the corrected bake. The blotches were already in the procedural render, so the bake
and the UVs were innocent. The cause was in the recipe: its "rain and salt on surfaces facing up" mask also hit the
floor inside the lantern, which no rain reaches.

**Fix:** a sky test in the weathering. An Ambient Occlusion node with a long distance (0.8 m, local only) tells
sheltered surfaces from open ones; the rain, salt and streak masks are multiplied by it, and sheltered spots get a
little soot and darkening instead. The recipe became an option (`weathering="v2"`), so the other assets stayed
unchanged and only the two affected lanterns were re-baked.

**Rule:** for any visual fault in a baked asset, crop the same spot from the unbaked render, the bake and the fix
side by side before touching the UVs or the bake settings. A small `crop.ps1` (same rectangle from several images,
labelled) makes that one command. And weathering that depends on "facing up" needs a sky test, or it rains indoors.
