# A brick model with no studs, and one too big to import: budget both

**What happened:** Airplanes, 2026-11-19. Three landmarks drawn in 1-stud bricks came out of `modelkit` with
`studs: 0`, and Jakub said they "dont fit to our style ... neither made from studs". The stud budget (`STUD_TARGET`)
counts every triangle of the model, the bricks too: their 3,000-4,000 triangles were already over the 2,500 budget,
so nothing was left for studs. Shading every 4th brick another colour made it worse: each odd brick breaks the merged
faces into small pieces (a checkerboard roof alone took the pagoda to 20,800 triangles and 0 studs). The same day a
far-away volcano, 80 studs tall in 1-stud bricks, had one mesh of 48,000 triangles: Roblox takes at most 20,000 in one
mesh.

**Fix:**
- Set `STUD_TARGET` to the bricks' triangles plus what the studs should get (the landmarks: 32,000 each, giving 300-850
  studs). Read the export line: `tris`, `studs` and `biggest` for every model.
- Shade fewer bricks (every 9th, not every 4th) and run patterns in rows, not checkerboards.
- A model seen only from far away: draw it in 2-stud bricks (`UNIT = 2`, all numbers halved). A quarter of the
  triangles (the volcano: 48,000 to 10,000 in its biggest mesh), and it still reads as bricks from the lane.

**Rule:** after every export check each model's `studs` (more than 0 where tops show) and `biggest` (under 20,000).
Related: `count-triangles-before-placing-many`, `moving-groups-one-mesh-per-colour`.
