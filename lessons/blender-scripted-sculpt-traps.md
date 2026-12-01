# Scripted sculpts in Blender: three API traps

From building Tidewright's carved figureheads by script (1 Dec 2026). Each cost a rebuild.

1. **Metaball sizes.** A lone ellipsoid's surface sits at about 0.4 of its radius (threshold 0.6), so for a wanted
   half size h, use radius 1 and `size = h / 0.396`. A CUBE element's `size_x/y/z` is its core half size in metres,
   **not** scaled by the radius (the radius only rounds it): treating it like the ellipsoid made one head 4.5 m
   long instead of 1.7.
2. **`BVHTree.FromObject` works in the object's own frame.** A figurehead stored relative to its mount (25 deg
   turned) "never touched" the ship until both trees were built from world-space vertices with
   `BVHTree.FromPolygons`. Check a clearance test with a case that must hit (the piece let into the stem must report
   contact).
3. **Re-making an object under the same name gives `.001`.** If a helper builds the new mesh before removing the old
   object, the new one is saved as `Name.001`, and a later script looking for `Name` finds nothing. Set the name
   again after the old one is gone.

**Also worth keeping:**
- Small details (a beak, eyes, teeth) melt in a voxel remesh plus smoothing. Add them after the fuse as separate
  shells.
- Keep pieces clear of rigging by construction: a boolean cut along each rope or spar, offset by the clearance,
  before reducing the mesh.
- A good side profile can come from a scale chart: trace the silhouette's top and bottom edge per pixel column
  (`System.Drawing`), then loft the body through it and draw the trace over the render as the comparison.
