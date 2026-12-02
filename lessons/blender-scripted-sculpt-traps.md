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

## Polar grids face down (Tidewright islands, 3 Dec 2026)
A terrain built ring by ring outwards with faces `(a[i], a[i+1], b[i+1], b[i])` (b = the outer ring, angles
counter-clockwise) has its normals pointing **down**. Anything that classifies faces by `normal.z` (grass on flat
tops, rock on cliffs) then calls everything "rock". `bmesh.ops.reverse_faces` (or wind `(a[i], b[i], b[i+1], a[i+1])`)
before reading normals. Workbench still renders it, so it only shows as wrong colours.

## Review renders that read architecture
Workbench with `show_shadows` + cavity makes recesses and overhangs readable in clay; an orthographic elevation must
size `ortho_scale` for the frame's aspect (`max(width, height * aspect)`), or tall buildings are cropped.
