# Colliders for an imported town: write them from the same Blender script as the art

**What happened:** Tidewright, 2026-11-28. The harbor-town lobby (a quay, six houses, a table with six chairs, stalls,
a bell, a net, a crane; 4,222 triangles) came in through Import 3D as 34 MeshParts, one per material. Each MeshPart
holds pieces from all over the town (every house's walls are one "stone" mesh), so a MeshPart's own collision is
useless: Box fidelity makes one huge block, and anything finer is baked at import and can't be fixed from a script.
All the pieces were set to CanCollide false.

**Fix:** the Blender script that builds the town (`prototypes/harbor-town/lobby.py`) calls `solid(size, loc, yaw,
shape)` next to the boxes it draws, and writes the list as a Luau module (`tools/LobbyColliders.luau`: shape, size,
position, yaw, already in Roblox axes). The map builder makes invisible anchored parts from it (Block, WedgePart for each
roof slope, an upright Cylinder for the round table). The art and its colliders come from the same numbers, so changing
the town and running the script again moves both. 38 colliders cover the quay and its walls (from under the water
line, so a player on the water bumps into the wall), the steps, every house and both roof slopes, the table, the chairs,
the stalls, the bell, the board, the net and the crane's post. Crates, barrels, lanterns and pots stay walk-through.

**Check it in one picture:** make the colliders half-transparent red for a screenshot, look for red that misses the
art, then hide them again. Then walk it: `Humanoid:MoveTo` down the steps, back up, into a wall (it should stop at the
wall's face), and read where the character ended up.

**Rule:** for an imported scene, keep the colliders in the script that makes the art, not by hand in Studio. Blender
(x, y, z) is Roblox (-x, z, y) with the front at -Y becoming -Z (a proper turn); a turn of `a` degrees about Blender's Z
is `CFrame.Angles(0, math.rad(a), 0)`. A Roblox cylinder lies along X: stand it up with `CFrame.Angles(0, 0, math.rad(90))`
and size (height, diameter, diameter). A WedgePart is low at its -Z side. Watch for: a big avatar steps up about 3 studs,
so it walks onto a 3-stud table; a 1.75-stud chair needs a jump.
