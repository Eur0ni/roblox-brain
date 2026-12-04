# Game foliage: dense card textures, measured overdraw, LOD distance from pixel size

**What happened:** Tidewright, Q13 (2026-12-04). A pine for Roblox had to drop from the detailed version (1,700-2,000
triangles, flat star tufts close up) to something lighter without looking like stars, blocks or cones.
- **Realistic sparse needle sprays vanished.** At 18 m one pixel is about 1.6 cm and a needle is 7 mm: the sprays
  dissolved into haze and the tree became its dark cores. Roblox's smaller mip levels do the same.
- **Rings of fronds round a core looked like palm leaves.** A cloud of sprays over the whole pad (golden-angle spread,
  pointing out and up) read as a clump.
- **Cards were not cheaper.** Counting shaded layers per pixel in Cycles: alpha cards 4.6 after the depth test,
  opaque cores with spikes 0.99, a hybrid (core plus rim sprays) 2.5. The cards had the fewest triangles and the
  highest fill cost. Phone GPUs hide opaque surfaces cheaply and pay for every blended layer.
- **LOD2 (a few masses, 140 triangles) put beyond 125 m read as flat grey slabs.** An 11 m tree at 125 m is still
  about 45 pixels tall in a 70 degree vertical FOV at 720p.

**How:**
- Draw the needle atlas as dense brushes, see-through only at their spiky edges (numpy strokes, no bake; Tidewright
  `art/production/vegetation/needles.py`).
- Cards two-sided as real geometry (a reversed copy 1.5 mm away), so they don't depend on DoubleSided. Crown-radial
  custom normals.
- Overdraw in Cycles with emission-counting materials into an EXR: pass 1 every front face (Add Transparent + Emission
  x (1 - Backfacing)), pass 2 depth-tested (opaque = emission only, which stops the ray; cards stay see-through).
  Code: `vegetation/proto_pines.py` (`overdraw_pass`, `heat`).
- A material helper that returns an existing material of the same name reused the blank placeholder the composed
  .blend already had (same slot name): the first full harbor render showed white paper cards. Give the textured
  material its own name, and check a 30% / 8-sample preview before a 5-minute full render.
- Before choosing a LOD distance, work out the object's height in pixels there: `h / (2 d tan(FOVy/2)) x screen
  height`.

**Rule:** for foliage, measure the fill cost against an opaque version before choosing cards. Make card textures
dense enough to survive the viewing distance. Keep the detailed version as the benchmark on every comparison sheet.
Still to verify in Studio: alpha sorting inside one MeshPart, shadows, real phone cost, custom normals on import.
