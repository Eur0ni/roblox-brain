# A baked tile that shows a grid: remove its broadest brightness waves

**What happened:** Tidewright, Q12 (2026-12-03). Shared 1024 wall tiles were baked from procedural materials, made
seamless by image quilting and evened out with a blur-based gain. The reviewer still saw a faint checker in the
dressed-stone wall. Each tile was slightly brighter on one side than the other, over the size of the tile itself.
Repeated along a wall, that drift lines up into rows and columns. A stronger blur gain only took the drift from
0.041 to 0.030: a blur of a fraction of the tile cannot see a wave as long as the tile.

**Fix:** measure the drift in frequency space. Take the luminance, FFT it, keep only the lowest components
(`max(|kx|, |ky|) <= 3`, without the mean), and turn that back into an image. That is the drift. Divide the colour map
by `(mean + drift)` as a gain. Stones, joints, stains and their contrast stay; the drift fell to 0.002.
Code: Tidewright `art/production/harbor/bake/bake_sets.py` (`flatten_gain`), check with `bake/tile_check.py`
(low-pass spread and 8 x 8 block means), before/after with `bake/tile_compare.py` (5 x 5 repeats).

**Rule:** judge a repeating texture on a 5 x 5 repeat, not on one tile or one house; a single wall hides the grid.
Fix tile-scale drift in the frequency domain. Rebake only the maps that drift (here colour), keep the source
material.
