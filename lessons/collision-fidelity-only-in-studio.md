# Detailed hitboxes (CollisionFidelity) are set in Studio and saved into the model file

**What happened:** Airplanes, 2026-11-22: Jakub wanted the Thanksgiving decorations solid "with detailed hitboxes". Their
MeshParts came in as `Box` (ModelImport). `CollisionFidelity` can't be changed by a running game's scripts, and setting it
on the Rojo-synced copy in Studio alone would be undone by Rojo's next sync from the file.

**Fix:** in Edit mode (the Studio connection can do it), set every MeshPart of the pack to
`PreciseConvexDecomposition`, then Save to File over the pack's `.rbxm` (it grew from 21 KB to 148 KB: the collision shapes
are in the file now) and check after Rojo's reload that the setting stayed. The game then only sets `CanCollide = true`.
Check every path with `PathfindingService` (AgentCanJump = false) from the spawn to each stand, pad and portal afterwards:
solid decorations can close a walkway.

**Rule:** collision shapes belong to the model file; a script can only switch collision on or off.
