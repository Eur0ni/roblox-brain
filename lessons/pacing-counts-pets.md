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
