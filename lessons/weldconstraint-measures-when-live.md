# A WeldConstraint measures its offset late: weld a cloned model with Welds

**What happened:** Snow Day Shovelers, 2026-11-26. The client clones each player's backpack model, welds every piece to
the model's Root with WeldConstraints, welds the Root to the UpperTorso with a Weld, and parents it to the character.
The Root sat on the back, but the mitten's pieces were 30-60 studs away (about the player's distance from the world
origin), so only the code-made snow fill showed. A WeldConstraint records the pieces' relative position when it goes
live in the workspace, and by then the Root had already jumped onto the player while the pieces were still at the
asset's origin. The same code was waiting in the toy-truck ride.

**Fix:** use plain `Weld`s and set the offset yourself before parenting:
`weld.C0 = root.CFrame:ToObjectSpace(piece.CFrame)` (Part0 = root, Part1 = piece). Measure anything else you need
from the model (its bounding box centre relative to the Root) at the same moment, before it moves.

**Also:** a backpack built with its body behind its `Back` point (+Z) needs no half-turn on the back: my turn pushed it
into the torso. Read the model's bounding box centre relative to the attach point before choosing a rotation.

**Rule:** for a model cloned and attached at runtime, weld its parts with `Weld` + C0 measured before parenting,
never WeldConstraints. Look at it from behind and from the side once (a code check that the weld exists proves
nothing). Code: `SnowDayShovelers/src/client/Fx/Gear.luau`.
