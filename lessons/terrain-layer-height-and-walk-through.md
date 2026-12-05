# A thin layer of Terrain at an exact height, that players walk through

**What happened:** Snow Day Shovelers, 2026-11-26. The snow grid (4-stud tiles, depth in digs) needed a smooth Terrain
look next to the parts look: knee-high snow (1.2 studs) on a Part street whose top is at y = 0, drawn on each device,
and it must never block or lift a player (no getting stuck in a dug pit). Two things weren't obvious.

**1. Where the surface ends up.** Measured with raycasts (`WriteVoxels`, resolution 4): over a full voxel, a voxel
filled to `f` puts the smooth surface at **2 + 4 x f studs above that voxel's floor**. One voxel on the street
(floor at 0) can't go below 2 studs, so a low layer needs a column under the street:
- voxel y -8..-4 full, voxel y -4..0 filled to `f = (height + 2) / 4` (0.8 for 1.2 studs; 0.5 sits on the street
  and flickers with it, so keep a minimum height of about 0.25);
- a dug tile is air in both voxels; the street Part (2 studs thick) hides the rest.
- Tile = voxel only when the area's corner is on the 4-stud grid; the street's yaw can be any multiple of 90 (map
  each voxel's centre back to a tile with `corner:PointToObjectSpace`).
- One `WriteVoxels` per batch, a box around the tiles that changed: about 2,000-2,600 voxels for 3 streets, cheaper on
  the client than moving 300 parts.

**2. Walking through it.** Terrain always collides (feet at 1.20 on the snow). Put Terrain in a collision group that
touches nothing: `RegisterCollisionGroup("SnowTerrain")`, `CollisionGroupSetCollidable` false with every registered
group, `workspace.Terrain.CollisionGroup = "SnowTerrain"`. **Only the server** may set groups up; it replicates, and
the terrain the client writes uses it (feet stayed at 0.00). The map must have no terrain of its own. Raycasts skip
it too (their `CollisionGroup` is Default), so read the height with `ReadVoxels`, not a raycast.

**Rule:** for a terrain layer at an exact height, use two voxels and `f = (height - floor of the upper voxel - 2) / 4`.
For terrain that shows but never blocks, a server-made collision group that touches nothing.

**Again, from a height field (Odyssey 9, 2026-12-06):** a valley builder wrote each column with
`occupancy = clamp((h - voxelFloor) / 4, 0, 1)`, as if the surface sat at the fill height, and put the flat
facility at h = -0.5, "under the floors". In the game it showed at **+1.5** (the 2-stud offset above) and grass came up
through 19 floors, the player standing on it. Fix: write every column at `h - 4` (surface = written height + 2, so the
facility shows at -2) and check it: raycast the terrain under every flat floor part and count the floors whose top is
below it (must be 0). A height field already made for "surface = h" just moves down 4 as a whole, so slopes stay
smooth.
