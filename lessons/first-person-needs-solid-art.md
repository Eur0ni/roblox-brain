# First person shows every piece of art without collision: make it solid for the local player only

**What happened:** Odyssey 9, 2026-11-29. Our rule "decorations don't collide" (the simple invisible blockout stops
you, so NPC path-finding stays simple) was invisible in third person. In first person the player pushed their view
into a corridor rib that stands 0.6 studs out of the wall and the screen went black: the lens was inside the mesh.
A camera "lens guard" by raycast can't help: `ShipKit.part` and `AssetLoader` set `CanQuery = false` on decoration, so
raycasts and box queries never see it.

**Fix (`Shared/Solids`):** the builders add invisible blocks round the art that sticks out at head height (ribs,
door-frame columns, wall equipment; for a prop, one block from its bounding box), tagged `FirstPersonSolid`, with
`CanCollide = false` on the server. Each client sets `CanCollide = true` on the tagged blocks locally. The player's
own character is simulated on their client, so the blocks stop them; on the server nothing changed, so NPCs, sight
raycasts and tests behave as before. Start the blocks just outside door openings (8 wide opening, columns from 4.05).

**Rule:** before switching a game to first person, list every non-colliding piece deeper than about 0.3 studs at head
height and give it a block. The eye should sit inside the body's footprint (0.1 ahead of the root, body 0.5 deep), so a
real wall stays 0.4 from the lens (the near cut is 0.1).
