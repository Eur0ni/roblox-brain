# Beards and hair from scripts: cored locks of combed strands over a solid mass

**What happened:** Odyssey 9, ANVIL's long beard (2026-11-30 / 12-01). Tries that failed: round tufts (read as a
pile of orange balls), twisted strand bundles (worms), strands without a mass under them (holes), lock tips lifting
off (dark pits), a random wave per strand (melted wax), fine shared waves (a knitted pattern), one smooth taper (a
shield). The owner wanted "irregular, overlapping locks of different lengths" that read in plain grey.

**What worked** (`build_anvil.py` `beard()` / `hair()`):
- A solid mass in the beard's outline first (no holes), the locks laid over it in three thatched layers.
- A lock = a rounded, flattened **core** (a tapered sweep) plus 4-8 strands side by side on top of it, the middle
  strands higher. All strands of a lock share **one** slow wave and meet at its tip. Core + hump is what makes each
  lock read as a raised clump with a groove beside it; strands alone only make stripes.
- Variety on purpose: random lock size, length and sweep; a blunt mass bottom with several fat clumps of different
  lengths instead of one point; locks that bulge past the outline, more on one side; the whole beard drifting a
  little to one side.
- Fuse everything (voxel 0.02) with one smooth pass; the fine fuzz is for the texture.
- Game mesh: QuadriFlow keeps a beard's shape well in clean quads, but it twisted a thin moustache and thinned the
  brows: decimate those.

**Rule:** hair and beards = mass + cored locks of combed strands with variety; check them in grey at the concept's
camera. Related: `characters-one-first-in-clay`.
