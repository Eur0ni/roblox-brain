# Spreading an item ladder through a world: cycles follow what you own, not the stages

**What happened (Airplanes, 2026-11-16):** World 4 got 10 new planes (each x1.35 Power). At the old rule (each costs 2x
the one before) a player arrived with so many saved Wins that all ten were bought in the world's first two hours. Making
them dearer (x2.6 each) spread them out, but the longest rebirth cycle went from 44 to 60 minutes, and lowering the
stages' Power (PowerX) didn't help it at all.

**Why:** a rebirth cycle is the time to reach max level, and that depends only on how fast Power grows: the plane you
own (and pets, targets, rebirths). The stages' Power only moves how far throws fly, so it changes when you reach each
stage and the Rift, never how long a cycle takes. A plane bought an hour later means every cycle in that hour is longer
by its whole multiplier.

**What worked:** a gentler ladder (x2.3 each from a higher first price) that still spreads the planes through about
two thirds of the world, checked with the balancing model; then less stage Power (PowerX) to bring the Rift back to the
agreed time. Result: the same Rift time as the approved plan, and the longest cycle shorter than before (39 minutes).

**Rule:** when you move when items are bought, run the cycle report as well as the timeline. Fix long cycles with the
items' prices or strength; fix stage and Rift times with the stage Power. Keep a world-only price ladder in the
economy numbers (Airplanes: `PlaneFirst`/`PlaneRatio` per world in `scripts/economy/numbers.ps1`).
