# Rays pass through terrain in a non-colliding group: read the voxels

**What happened:** Snow Day Shovelers, 2026-11-28. Footprints were to appear only on fresh snow, found with a ray down
onto the Terrain. The snow is Terrain written on each client, and the server puts Terrain in a `SnowTerrain` collision
group that doesn't touch players (they wade through it). Every ray, even with `Include = { workspace.Terrain }`,
passed straight through it: no footprint ever showed. The test only noticed because it counted the prints.

**Fix:** `workspace.Terrain:ReadVoxels(region, 4)` on the one column under the spot (a 4 x 8 x 4 region on the voxel
grid). The top voxel's material says fresh / dip / dug, and its fill gives the height: over a full voxel the surface is
`voxel centre + 4 * fill`. Cheap enough to do once per footstep.

**Rule:** if terrain (or a part) sits in a collision group that doesn't collide with Default, raycasts with default
params ignore it. Read voxels, or set `RaycastParams.CollisionGroup` to a group that collides with it. Always count the
effect's results in a test (here: "prints shown = 0"), not only "no errors".
