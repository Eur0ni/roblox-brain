# The game's simple walls fill the art kit's recesses: keep them as invisible collision

**What happened:** Odyssey 9, 2026-11-29. The Blender corridor kit went over the game's simple corridor (BuildHabitat:
walls 1 stud thick, their faces where the kit's wall panels start). Two kit details are recessed 0.9 studs into the
wall: an open maintenance cavity and a service cabinet. In Roblox the cavity showed the old painted wall and an old
orange stripe part, not its pipes and junction box.

**Fix (tools/HeroCorridor `skinWalls`):** for each corridor wall, an invisible copy with the same size and CFrame keeps
the collision (CanCollide, CanQuery copied, Transparency 1); the visible wall shrinks to a 0.1 skin on the room side,
so the rooms look exactly as before and the corridor side is all kit. Old decoration on the wall face (the `Stripe`
parts) is hidden. An attribute marks a wall as done, so running the builder again changes nothing.

**Rule:** before placing art over the game's blockout, check every recess, hole and window in the art against the
blockout behind it. Collision stays the simple shape (the brief's "keep the invisible collision"); only its look goes.

**The floor too (same day):** close-ups showed big stepped dark blocks on the floor grates. They looked like jagged
shadow edges, but they stayed with every light's shadows off: the game's floor slab (top y 0) and the kit's floor plates
(top y 0) z-fought, the screen flickering between the two in blocks. The perforated plates in the first screenshots were
the old slab showing through. Fix: the slab keeps its collision with Transparency 1. Test for z-fighting first when
"shadows" have stair steps: turn shadows off, then hide the blockout part under the art.
