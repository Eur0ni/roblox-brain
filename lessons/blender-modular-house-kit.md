# A modular house kit in Blender by script, judged in review rounds

**What happened:** Snow Day Shovelers, 2026-12-02/03. The houses had been boxes with new textures, and Zrzy69 wanted
real models: chunky toy houses with thick snow caps, icicles, deep windows, a door with steps, porch, lantern, chimney.
One script (`art/models/houses.py`) builds 3 wall shapes x 3 roofs on Jakub's `kit.py` shapes, 4 rounds of renders
from 3 angles, then Import 3D under the group. Approved after round 4; in the game the next day.

**What worked:**
- **One face helper for all four walls.** A `Face(origin, yaw)` that maps wall-local (x along the wall, out = -y,
  z up) to world lets the same `window()`, `door()`, `banks()` code dress the front, sides and back. Modular = one
  `build(name, walls, roof)` that calls a body, a front, the sides, a roof; any mix is one line.
- **Snow that reads as snow:** an extruded profile, not a slab: it stops short of the gable ends so the roof colour
  frames it, bulges a little, and rolls over each eave in a fat rounded lip with a row of small icospheres as drips.
  A flat white slab hid the roof colour (round 1); round blobs along the walls looked like snowballs: use long
  rounded banks instead.
- **Review sheet per round:** EEVEE, Standard view (Filmic washes the toy colours), a low warm sun plus a weak
  no-shadow fill from behind (back views were murky without it), the street colours painted on the TINT pieces for
  the picture only, cells front 3/4, the player's street view (34 studs out, eye height 7), back 3/4, joined with
  numpy into one PNG, then ffmpeg to JPG (16 MB → 1.6 MB). A Blender street mock of the real lots before any import.
- **Budget pass without a visible change** (round 4, 5,300-6,400 → 3,820-3,892 triangles): 1-stud clapboards, no
  bevel on long trim (the 40° bevel limit doubles every long edge), no snow on sheltered or side sills, fewer back
  drips, 3-vert wires, icospheres of detail 1. 12 colours = 12 MeshParts per house (the old ones had 17).

**Traps:**
- **Each Blender MCP call is a fresh Python namespace:** a helper defined in one call is gone in the next
  (`NameError: preview_mat`). Put helpers in the script files and `exec` them, or define them again.
- **Keep the old ids' contract:** same id, pivot at the bottom centre, front -Y, TINT names, the chimney cap colour a
  smoke script searches for (`C_8A4A40`, under 1 stud). Then the map builder needs no change.
- **A kit swap changes every street:** the ids are shared, so "swap Mitten Lane's houses" changed all 88 houses on
  12 streets. Say so before, or give that street new ids.
- **Modelled boards + a siding MaterialVariant double up:** the in-game tint had to drop the wood-siding/shingle
  textures for plain colours.

**Rule:** build the kit as one script with a face helper, judge it from one sheet per round (3 angles + the street
view), cut triangles last with a sheet to prove nothing changed, and keep the old ids' contract so the swap is a file
change. Related: `blender-models-for-roblox-checkpoints`, `compare-renders-in-one-sheet`, `one-model-many-colours`,
`models-under-a-group`.
