# A crew from a concept sheet: one character first, judged in grey beside the concept

**What happened:** Odyssey 9, 2026-11-30. Six crew characters were built at once from one shared body generator and
handed in as "greyboxes". Rejected: "generic blocky Roblox robots with different heads"; the same mistakes had spread
over all six (balls for a beard, plastic strips for hair, a puppet face of sliding pieces). Rebuilt ANVIL alone as a
scripted sculpt, it took three rounds and was approved (round 3).

**What worked:**
- **One character first**, all the way to approval, then the next two with different body types, then the rest.
- **Grey clay beside the concept at the same camera and scale.** One full camera matched to the concept's crop; every
  close-up is that camera zoomed and shifted (Blender `shift_x/shift_y`, lens times the crop factor) onto the same
  crop box as the concept tile, so face, arms and head turns always compare 1:1. Outline-only pictures too.
- **Sculpt-style shapes from scripts:** big volumes melted together (`fuse` = voxel remesh of ellipsoids), eye
  openings cut into the skin (`carve`, a boolean) so lids belong to the face, padded suit blocks with clean seams
  (`pad`), arms as one smooth sleeve per segment narrowing into a creased elbow (`sleeve`), not stacked barrels.
  Odyssey 9 `art/crew_v2/sculpt.py`, ANVIL in `art/crew_v2/anvil/build_anvil.py`.
- **Faces:** a lower inner lid corner and a frown crease read as angry; level lids, big open eyes, brows in a soft
  arch with level inner ends, fuller cheeks read calm. Slightly asymmetric brows add life.
- **Details that sit on a surface** (stripes, lettering, emblems, stitches, irises) stay in the sculpt and come back
  in the game mesh's baked textures; never spend triangles on screws while the shape is wrong.

**Rule:** characters from a concept: one at a time, shapes in grey beside the concept at matched cameras until the
owner says it is the same character, then the next. Never one generator for every body. Related:
`hair-as-cored-locks`, `turning-helmet-level-ring`, `skinned-r15-import`, `compare-renders-in-one-sheet`.
