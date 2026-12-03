# A ground with real depth under terrain snow, and textures uploaded from a local server

**What happened:** Snow Day Shovelers, 2026-12-04. The street under the snow was one flat part with a cobblestone
picture. Zrzy69 wanted a gravel road with a crown, ruts, raised edges, stones, snow dust and wet patches, that still
works with the snow (dug holes show it, nothing pokes through, nothing blocks walking) and costs phones nothing.

**What worked:**
- **Keep one flat part as the floor, and put the shape on top without collisions.** The base (still named `Road`) is
  the ruts' floor; two wedges make the crown, two more the shoulders, lying cylinders the rounded edges. 9 parts a
  street, everything under half a stud, so 2.5 studs of fresh snow hide it and a character walks at one height.
- **Small things on the client, pooled, placed by a seeded Random.** Stones, dust and wet patches come from
  `Random.new(road position, cell number)`, so they are the same for everyone with nothing replicated. A fixed pool
  per kind shows the nearest ones round `camera.Focus`; the pool scales with the device and low graphics gets no
  stones. A half-buried, randomly turned block reads as a low-poly stone with no mesh upload.
- **Textures:** Poly Haven's API (`api.polyhaven.com/files/<id>`) gives direct 1k jpg links (CC0). Tune colour and
  contrast with ffmpeg. Studio MCP's `upload_image` only takes http links: serve the folder with a 10-line Node
  server on 127.0.0.1 and pass `http://127.0.0.1:<port>/file.png` (a port already in use fails silently as "Unable
  to read file": check the server started).

**Traps:**
- **A builder module that is required as a clone has no `script.Parent`:** `require(Tools.X:Clone())` runs with
  the clone unparented, so `script.Parent:WaitForChild` is nil. Go through `ServerStorage.Tools`.
- **Flat round patches look like stickers.** A glassy translucent disc reads as a blue coin, a single white disc as a
  dot. Use the road's own wet texture in a slightly darker colour, and 2-3 overlapping rounds for a snow blob.
- **A dev command's first argument is the player:** `DevTools:Invoke("snowClear", player, x, z, radius, street)`;
  without the player every argument shifts by one ("no snow on street 0").
- **Studio was stuck at about 28 FPS for a whole evening, also with its window in front.** Stress numbers from
  different runs then say little: hide the new parts in the same run and compare.
- **A test written in the same breath as the code had the wrong bound** (it measured a disc's width as its height).
  Run the new spec once before the screenshots, not after.

**Rule:** depth under terrain snow = a flat colliding floor plus low non-colliding shapes; small details are
client-side, seeded and pooled; and compare cost inside one run. Related: `part-count`,
`blender-modular-house-kit`, `mcp-resets-camera-type`.

**Round 2, after the person's notes (same day):** what read as fake and what fixed it.
- Flat dark stripes with hard edges were not ruts: build the surface from **slabs turned to follow one cross-section**
  (a list of x:y points; each slab's top runs from one point to the next), so a rut is a real dip with slopes.
- Discs were not puddles or snow: use a **Decal on the top of an invisible thin part**, with a picture drawn by a
  small Node script (an irregular blob, soft alpha edge, value noise). A puddle laid level in a dip gets its edge
  cut by the slopes for free.
- Blocks were not stones: a Part with a **SpecialMesh sphere** takes the part's size, so uneven sizes give pebbles.
- A lying cylinder as a raised edge read as a plastic pipe: a low box with a **Texture of two kerb stones** tiled
  along it reads as a stone kerb with one part a side.
- The cross-section goes to the client as one string attribute, so builder and effect cannot drift apart.
