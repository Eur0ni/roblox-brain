# A dev jump kept the companion's old state: stuck at a door, "can't be grabbed"

**What happened:** in Odyssey 9 (4 Dec 2026), ANVIL (the companion) stood frozen at the Med Bay door after a few
dev jumps between parts. The live tests did the same: `runLive Part4` alone passed 10/10, but after
`runLive OwnerPlaytest` both failed at `Commander.grab()` returning false.

**Why:** the companion module keeps its state in module-level variables (the grab cooldown, the door he waits at).
Only `Commander.reset()` cleared them, and the story's jump (`Story.go`) called reset only when he had no body. A
jump back to an earlier part kept the last run's cooldown and door, so he waited for a door from another run and a
Kie couldn't grab him. Playing straight through never shows it, which is why it looked like a map problem.

**Fix:** `Story.go` resets him on every jump that isn't the natural next part
(`table.find(PARTS, previous) == i - 1`). Proof: after 8 jumps, Part4 10/10 and OwnerPlaytest 6/6, twice each.

**Rule:** a dev jump or a test must start from the same state as a fresh run. Reset every singleton (companion, enemy,
doors) on any jump that isn't the natural next step. Run the live specs one after the other, twice: a spec that
passes alone and fails after another spec is a state leak, not a flaky test. Before blaming the map for "stuck at a
door", reproduce it on a build without your changes and read the NPC's state (`commander` dev command).
Related: [one-clock-for-every-date-rule](one-clock-for-every-date-rule.md).
