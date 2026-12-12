# Trimming a model without it looking worse: bevels, hidden faces, small round things

**What happened:** Snow Day Shovelers, 2026-12-13. Eight script-built Blender models were over their own triangle
lines (a medium prop 1,500, a big building 5,000). The task: trim them only if they don't look worse. Six got under
their lines (a book stand 2,788 to 1,456; three gates to under 1,500; two houses to under 5,000) and two carts lost
27% and 46% but stayed over. Side by side, old and new could not be told apart.

**Where the triangles were** (print them per piece before joining, not per model):
- **Bevels on small boxes:** a box is 12 triangles, a bevelled one 44. Books, posts, shelves, awning stripes, wheel
  hubs: a 0.1 stud bevel can't be seen from 15 studs. Keep bevels on big pieces at eye level (pillars, bodies).
- **Small round things:** a scalloped hem tongue 92 to 20 (5 steps, no bevel), a snow lump 80 to 40 (a dome with no
  bottom instead of a ball), a drip 108 to 56, a marshmallow in a mug 140 to 28, a thin ring 120 to 64.
- **Faces nobody can see:** rings on the inner face of cart wheels (384 triangles under the cart).
- **Long thin tubes:** a wavy piped line with a ring every 0.35 studs and 8 sides: every 0.5 studs and 6 sides halves it.

**What can't be trimmed for free:** the model's own shape (wheels, roof slabs, snow blankets). When what is left is
shape, stop and say the model stays over its line: going on is a remodel, and that shows.

**How:**
- Add the cheap form as an option on the shared helper (`steps=`, `detail=0`, `lite=True`) and keep the old values
  as defaults. Other models that use the helper then rebuild exactly as they were.
- Build old and new side by side in Blender (the old from the main checkout, the new from the branch) and look at
  them from a player's distance before any upload. One upload per model: decide in Blender, not in Studio.
- After the swap into a shared models file, prove the other models didn't change (a hash over every part's name,
  size, position, colour, material and mesh id, before and after).
- Mind a kit switch that travels: exporting a model through another kit's script used that kit's `kit.MERGE`, so a
  cart that was 6 colour meshes came out as one vertex-coloured mesh. Fine here (fewer parts), but check nothing
  looks for the old piece names.

**Rule:** count per piece, cut what the player can't see first, compare side by side, and say plainly which models
are still over. Related: `count-triangles-before-placing-many`, `vertex-colours-one-mesh-per-model`,
`blender-text-triangle-bloat`.
