# A field bigger than a phone can draw: real parts near the camera from a pool, one flat tile per far chunk

**What happened:** Grass game, 2026-11-24. The field had to grow from 256 to 512 studs (65,536 grass cells), but every
device drew one MeshPart per cell, and a phone was only ever tested at 16,384. Four times the parts was not an option.

**Fix (`Grass-game/src/client/GrassField.luau`):**
- Cut the field into chunks (16x16 cells = 32 studs). A chunk whose middle is within `DrawRadius` (120 studs) of the
  camera gets its parts; it gives them back past `DropRadius` (132: a gap, so a chunk on the edge doesn't flicker).
  At most one chunk is drawn a frame, nearest first; dropping is cheap and done at once.
- Parts come from a pool, one pool per kind of part (a MeshPart's mesh can't be changed by a script, so plain and
  flower tufts each have their own). A dropped chunk's folder is taken out of the world first, then its parts are
  unparented into the pool; a new chunk is filled while its folder is still out of the world, then parented once.
- Every chunk without parts is one flat Part (a tile) whose height and colour show how much grass it has left, in 16
  steps, so it changes only now and then. From up high you see where grass is left.
- Per-cell data the whole field needs stays in buffers (health, one byte a cell); per-part data (CFrame, height,
  animation) lives in tables keyed by cell, only for drawn cells.
- Keep the tiles in their own folder: a test script that looked for grass by scanning the tuft folder would have
  taken far tiles for grass.

**Result:** at most 12,672 tufts drawn on a 512 field while walking across it (11,680 standing in it), 13,248 parts
made in all; the same FPS as a 256 field at the same spot (130-147 vs 108-135 on a PC); the grass script 0.03 ms a
frame standing, up to 0.5 ms while walking.

**Rule:** when the world grows past what a phone can draw, draw by distance from the camera with reused parts and a
cheap stand-in for the rest that still shows the game's state; never let the part count follow the world's size.
Related: `thousands-of-moving-parts`, `part-count`, `count-triangles-before-placing-many`.

**Second use (Snow Day Shovelers, 2026-11-25, `src/client/SnowRenderer.luau`):** snow tiles in chunks of 4x4; the
chunks within 2.5 chunks of the player (square distance; dropped past 3.5) get a kit of 16 tile parts from a pool,
filled while out of the world and parented once; every other chunk is one block as tall as its tiles' average depth.
A dev command `stress` (fresh snow on every street + 6 fake diggers moving and digging on the server) logs parts,
memory and frame time on the server and each client. Result: 1,440 -> 330-378 parts. **Studio on a PC sits at its
240 FPS cap, so frame time looked the same before and after:** compare the part count and the script's own time
(os.clock around its work: 0.3-1.2 ms a second), and get the frame time from a real phone. Studio's total memory is
all of Studio, not the game: use `Stats:GetMemoryUsageMbForTag` (Instances, PhysicsParts, GraphicsParts).
