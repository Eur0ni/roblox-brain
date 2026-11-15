# A pacing check without pets and items is far too slow

**What happened (Airplanes, 2026-11-15):** the pacing simulator said World 3 takes 2h 40m. A player finished it in about
5 minutes. The simulator counted targets, rebirths and planes, but not pets or items. Those were guessed at "20-40%
faster". Really, three pets out are about x8 Power and items add more, all multiplied on top. On top of that, each target
doubled Power (x2 per station), and a new one unlocked every 2-3 minutes.

**Fix:** the simulator got a boost per world: the pets and items a typical player has out there (Airplanes: x1.7, x4.5,
x20). Then targets were nerfed to x1.5 per station, with more rebirths each. Also check a no-pet player and a strong one
(best pets + x2 pass). A second bug hid in the same run: the simulator "bought" a Robux plane (Price 0) with Wins, took its
"x1.2 on top of your best" as the whole multiplier, and never finished.

**Rule:** time the economy for three players: no pets, typical pets and items, and the best gear plus passes. Every
multiplier that stacks goes into the check, with real numbers from the config, never a guess. Leave Robux-only things out
of anything the simulated player buys with the soft currency.

**Long worlds drag at the end (same day, making World 3 take 3 hours):** each rebirth costs about 1.34x the one before
(the level curve), while targets and planes only partly keep up. Late in a world the player owns every plane, so the last
few rebirths, and the step to the Rift (always about 3 rebirths after the last stage), took over an hour. What fixed it:
- Let the simulated pets grow through the world ("10-40"): players buy the world's better eggs as they go, so the end is
  faster than with one flat number.
- Make a long world slower at the start (weaker first targets), not at the end, and give the last target a bigger jump.
- A steeper stage ratio makes the Rift step longer too. Check the longest stage step, not just the world's total.

**How far apart can rebirth unlocks be? (same day: "targets 25 rebirths apart"):** work out what one rebirth costs
compared with the one before. Airplanes' max level rose 10 per rebirth, with each level 1.03x the last, so each rebirth
cost 1.03^10 = 1.34x more, and 25 rebirths cost 1.34^25, about 1,500x more. No target can make up for that. Raising the
max level by 3 per rebirth made it about 1.1x per rebirth (25 rebirths: about 10x). There were then about 3x more
rebirths, and targets 25 apart worked with a x2-x5 jump each. Keep the first rebirth's level the same, so the
"first rebirth" moment of the funnel doesn't move. Then put the early unlocks at whatever rebirth counts land on the
same minutes as before.

**Hundreds of rebirths, one by one (same day):** when a rebirth resets the stat that sets your progress (Airplanes:
Power = throw distance), every rebirth costs a climb back up, so:
- **There's a floor on how fast rebirths can come:** one short throw after the reset (it flies nowhere), one real throw,
  the press: about 19 seconds. Count it before promising rebirth numbers: ~935 rebirths can't fit in a 3.5-hour world;
  ~650 can. Show the owner the trade-off (closer unlocks, a longer world, or several rebirths per press).
- **Cheaper rebirths alone don't speed anything up:** the climb back is the cost, so raise income (targets) instead and
  let the max level rise less per rebirth (Airplanes: 8 levels per rebirth in World 1, 0.82 in World 2, 0.42 in World 3).
- **Never let one wasted throw pay a whole rebirth.** Each rebirth should need about two throws' worth. If the throw
  from zero already fills the bar, a kid who presses Rebirth whenever it lights up never throws far again. Simulate the
  player rebirthing as soon as it can, so this shows up as "never".
- **Several rebirths per press** (+10, +25 later) also works, and keeps a paid "skip a rebirth" worth the same. Airplanes
  tried it, then the owner chose one by one.
