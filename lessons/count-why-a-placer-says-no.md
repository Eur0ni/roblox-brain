# Count why a procedural placer says no

**What happened (Tidewright island kit v4, 5 Dec 2026):** a town planner placed 2-3 houses where 15 were wanted. Four
rounds of guessing (slope limit, steepness, a bigger area) changed little. Two real causes:
1. **A queue that blocks itself:** the "specials" (warehouses) were tried first at every plot until one fitted; when a
   warehouse fitted nowhere, every later plot also tried a warehouse, so nothing else was placed.
2. **Checking the wrong ground:** plots on the quay were tested against the terrain *before* the quay was added, so the
   waterfront looked like water and was refused.
And a third: the space between buildings plus too small a town area meant most plots overlapped. The planner's own
rejection counts showed that at once (`{"overlap": 143, "height/coast": 20, "slope": 5}`).

**Rule:**
- Give every placer a reason counter from the start (`why[reason] += 1`) and print it with the result. Read it before
  changing a threshold.
- A special item that does not fit must not hold up the queue: try it, then fall back to an ordinary one at the same
  spot, and only try specials where they belong (near the quay).
- Test plots against the final ground (with quays, pads and roads), not the raw terrain.
- A harbor town needs a waterfront row placed along the quay first (long side along the quay, doors to the water);
  then fill the slope above.
