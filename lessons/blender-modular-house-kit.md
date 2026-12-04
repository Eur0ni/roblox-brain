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

**The same method for one prop (the Snow Truck, 2026-12-03/04):** a concept picture on top of every review sheet
(front, side, back, top + the angle of the person's in-game screenshot). What the person corrected, in order: tread
that sticks out of the tyre reads as gear teeth (keep the blocks inside the tyre's outline, so the edge stays round);
low-poly icospheres as snow drips read as grey blobs (use an extruded curved lip with smooth shading and a few cone
icicles); sign text belongs in the review render even when Studio writes it in the game (a Blender text object in the
review script only). Live `rojo serve` swapped the changed `Props.rbxm` into the open test copy with no empty meshes
this time, but the map still held the old model until `BuildWorld` ran again. A stress run in a throttled Studio
(28 FPS, window not in front) says nothing: compare with and without the model in the same run, and give triangle
counts (old 4,544, new 7,900) as the solid number.

**A held tool by the same method (the Toy Spoon, 2026-12-04):** a hollow needs real geometry: turn it from a profile
(a small `lathe(profile, segments)` helper: rings of vertices round one axis, a fan where the radius is 0, then a
scale for an oval), with the hollow's faces looking inward, because Roblox draws a face only from its front. Check it
with numbers, not by eye: the area-weighted normal of the hollow piece must point up. **A white inside on a bright
render reads as a hole** ("a magnifying glass"): lower the exposure until the hollow shows shading, and keep a
contrasting rim thin, or it reads as a ring round a lens. For the in-game picture of a swing, hold the remote
(`Swing:FireServer(true)`), lock the camera to the character's root in RenderStepped, and take five captures at an
odd spacing: at least one lands mid-swing. The dev account may own the gold pass: switch it off for the plain shot.
