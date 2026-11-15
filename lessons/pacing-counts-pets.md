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

**Thousands of rebirths: make later presses give more, don't make rebirths tiny (same day, "500/750/1000/1250"):** when
a rebirth resets the stat that sets your progress (Airplanes: Power = throw distance), there's a floor on how short a
rebirth cycle can be. ~1,000 rebirths in a 3.5-hour world with +1 per press means a press every ~13 seconds and no long
throws ever. The fix: one press gives +1, then +10 (from 30), then +25 (from 350), and the max level grows per press,
not per rebirth. Presses keep a steady few-minutes rhythm, the counts reach the thousands, and the paid "skip a rebirth"
item gives the same amount, so it keeps its value. Keep every rebirth unlock on a count the steps actually land on, and
make the menu show the whole jump ("REBIRTH +25", what the jump unlocks), not just +1.
