# Blocks that keep you in must clear a running jump: 16-18 studs, not "a bit above the railing"

**What happened:** Odyssey 9, 2026-12-06. Two keep-in edges were tested with running jumps (walk, then `Humanoid.Jump`
every frame, `Humanoid:Move` from `BindToRenderStep`) and both leaked:
- the perimeter fence's invisible blocks, 10 high: 10 of 10 jumps got over; at 13 high still 4 of 10;
- the launch tower's top deck (62 studs up): its rail blocks matched the 3-stud art railing, 54 of 60 runs fell off; at 9
  high still 19 of 72. One edge beside the boarding arm had no rail at all, found only by sliding along a side rail.

**Why:** an R15 jump lifts the root about 7 studs, and when the body meets a block's edge near the top of the jump the
Humanoid's automatic step-up (anything under hip height is "a stair", see [[low-blocks-are-stairs]]) lifts it the rest
of the way. So a block roughly jump + hip height (7.2 + 3.1 here, about 10-13) is a ledge to climb, not a wall. The
highest root seen in the tests was 14.7 above the ground it jumped from.

**Fix:** keep-in blocks reach 16 (tower rails) to 18 (fence) studs above the floor they guard, invisible
(`Transparency` 1; `CanQuery` off where cameras or clicks must ignore them), starting at the floor so nothing passes
under. The art railing keeps its real height. After: 0 of 72 runs fell off the tower, 0 of 26 jumps crossed the fence.

**Rules:**
- Size a block that must keep the player IN (edges of high decks, fences, map borders) from the jump, not from the art:
  at least 16 above the floor for default R15 jump settings; more if the game raises JumpPower/JumpHeight.
- Test it by running AND jumping at it, from several spots and in 12 directions, and count falls or crossings; walking
  alone misses it. Also slide along every rail toward each corner: open corners hide there.
- A soft net behind a border (dip to black, back to the last safe spot) catches whatever still gets past.
