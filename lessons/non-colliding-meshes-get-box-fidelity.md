# MeshParts that never collide: give them CollisionFidelity Box

**What happened:** Odyssey 9, 2026-12-06, the Earth memory check (+120 MB after the valley). 1469 art MeshParts, kit
clones, forest meshes and building shells had CanCollide, CanQuery and CanTouch all off (separate invisible blocks are
the collision), but kept the default CollisionFidelity, so Roblox can build convex hulls for them from their triangles.

**Fix:** in Edit (a builder run by BuildWorld), give every MeshPart with all three off `CollisionFidelity = Box`
(Odyssey 9: `tools/QuietMeshes.luau`, over the Earth maps only). Nothing you see or collide with changes. Leave out parts
whose collision the game switches on at run time (doors, desks, props). A running game can't set CollisionFidelity
(`collision-fidelity-only-in-studio`), so it must be in the saved place or the pack's `.rbxm`.

**Measuring memory in Studio Edit** (what worked and what didn't):
- `Stats:GetMemoryUsageMbForTag` per tag, one change per call, a few seconds' wait. Terrain: TerrainVoxels +
  GraphicsTerrain (Odyssey 9's 5.7 x 8 km valley shell: about 165 + 110 MB, by far the biggest piece).
- Texture and mesh memory does NOT drop when you move a folder out of Workspace or clear the terrain in Edit: assets stay
  cached. Use a client measurement for those.
- `Terrain:Clear()` on a big terrain, or stopping Play, can make the Studio connection's call time out ("Target is not
  reachable") while the code still runs: check the state before running it again.
- A thinner terrain shell whose depth follows the slope saved 16 MB of voxels but added 16 MB of terrain rendering (the
  hidden underside gets more steps): no gain. A constant shell depth is the better trade.
Also checked and small: identical flat maps (all-black metalness, flat normal) uploaded once per area, about 4 MB in all.
And a re-import uploads its texture again under a new id: keep the old id on the swapped part (one texture, not two).
