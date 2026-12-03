# Procedural masks read object space: keep object space meaningful

**What happened:** Tidewright, 2026-12-03. Three times in one day, a material looked wrong because its height or
position mask read the wrong coordinates, not because the recipe was wrong:
1. **Swatch board:** every swatch was a 1 m cube standing at z = 0. The paint recipes wear the paint back "low down"
   (object height under about 0.5 m), so every shutter and door swatch showed half bare wood: the board judged the
   foot of the wall, not a shutter 1.4 m up.
2. **Plinth finder:** the footing mask (larger stones and joints on the plinth) first took "the lowest big upward
   Dressed face", which was the front steps, not the plinth.
3. **A whole layout:** the layout builder bakes every house into place (`mesh.transform`), so object space is the
   layout's world space. A house on the raised back lane (1.2 m up) would get its "damp foot of the wall" band 1.2 m
   too low, and every house would share one noise space.

**The fix:**
1. Lift each swatch to the height where that material is used: move the mesh up by `z0` and the object down by
   `-z0`, so object z is the real height (shutter 1.4 m, door 0.4 m, glass 1.4 m).
2. Pick the plinth as the height level (rounded to 1 cm, under 1.6 m) with the **most upward Dressed area**, then
   take its footprint from the big faces at that level.
3. Before giving a layout materials, move each building's pieces back to an origin at its own foot
   (`data.transform(Translation(-base))`, `matrix_world = Translation(base)`). The builder now tags every piece with
   `tw_building` and `tw_base` so the dressing script knows which house it belongs to and where its foot is.

**Rule:** a recipe that uses object coordinates (height wear, damp, salt, a footing mask, noise) is only right if
the object's origin is where the recipe assumes. For swatches, scenes and layouts, set the origin first and render
second. When a mask is chosen from geometry, pick by the largest area, not by an extreme (lowest, highest).

**Related, from the same day's LODs:** simplify repeated small things one by one, not as a group. The flower-box
plants first became one convex hull per box for LOD1, and at 18 m the row of bumps above each box turned into a flat
bar. One 12-triangle shell per plant (its widest ring, top and foot) kept the silhouette and still saved two thirds.
Check a LOD with a crop at the distance where it is first used, beside LOD0.
