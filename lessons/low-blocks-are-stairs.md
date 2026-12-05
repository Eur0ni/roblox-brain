# A block lower than the character's hips is a stair, not a wall

**What happened:** Odyssey 9, 2026-12-05. The centrifuge's safety fence (a 1.45-high rail) got invisible collision
blocks the same height as the rail, so the player could no longer walk through it. In a playtest the player walked
straight over it, and over the 3.6-high desk and 3.7-high cabinets too. Only the 3.9-high drive base stopped them.

**Why:** a Humanoid steps up onto anything whose top is below roughly its hip height (HipHeight, plus a little), the
way it climbs stairs. The game's suited character has its root about 3.4 above the ground, so every block under that
was a step. The legs don't stop it: collisions come from the root and torso, and anything below them is "floor".

**Fix:** blocks that must stop the player reach above the hips (4.6 here). You still stop right at the rail or the
desk, you just can't step onto it. Low things you are meant to step on (a 0.6 platform) stay low.

**Rules:**
- Read the character's real hip height (`HumanoidRootPart.Position.Y` standing on flat ground, minus the ground) before
  sizing collision. A bigger suit or avatar scale changes it.
- Test collision by walking into it in a playtest (`Humanoid:Move` every frame from `BindToRenderStep`), from several
  sides, and read where the root stopped. A block that "is there" can still be walked over.
- If first person (or anything else) switches collision on during the test, start the walk after it is on, or the
  character can end up inside the block and pop out on top.
- Blocks that must keep the player IN (fences, high deck edges) also have to clear a running jump: see
  [[keep-in-blocks-clear-a-jump]].
