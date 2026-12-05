# Sculpt features on the measured surface, not inside the blend

**What happened (Tidewright, 2026-12-05):** a figurehead lady's head was one metaball sculpt: a big cranium and face
plus small elements for the nose, lips, brow and chin. The render showed a blank egg. Metaballs add their fields, so
the big overlapping elements swelled the head outwards past the small ones, and the features ended up inside it.
The same build had a cloak shell whose top sloped gently over the shoulders: 20 mm thick sideways, but only about 7 mm
measured square to the surface, under a 8 mm voxel remesh. It came out full of holes and loose crumbs.

**Fix:**
- Build the big mass first, then measure where its surface really is (a BVH ray cast from the front or from the
  centre). Place each feature relative to that point (nose tip = surface + 13 mm forward, lips sunk half their
  radius) as its own piece: small tubes or metaballs. Join everything and voxel-remesh: the remesh unites the pieces
  (it does not blend them away), and 1-2 smoothing passes soften the joins.
- Hollows (eye sockets) can stay negative metaballs, but place them from a measured probe build too.
- A shell must be at least about 1.5 voxels thick square to its surface. Where it lies nearly flat, add thickness
  upwards as well as outwards.

**Rule:** never trust a blended sculpt to keep elements smaller than the masses around them; measure, then place.
Look at a close-up render of the face before calling it done. Tools: `Tidewright/art/production/figureheads/`
(`build_lady_fig.py`: `front_hit`, `on_face`, the probe build; `figkit.tag_parts`). Related:
[blender-hero-asset-gates](blender-hero-asset-gates.md).
