# Humanoid:MoveTo stops after 8 seconds: long walks need asking again

**What happened:** Grass game, 2026-11-22. Test bots mow a field in rows. With bags (walk to a container when full)
a round never ended: 61 of the last 65 uncut cells were at the field's edges, and the rest were whole lines between
two bots' strips. Three causes: a 130-stud row takes a bot 9.3 s, but `Humanoid:MoveTo` gives up after 8 s and the
bot stands still short of the edge (the loop's own 10 s timeout then moved it on); the rows turned 2 studs inside the
edge; and each bot worked out its own strip, so the last row of one strip and the first of the next left a line
between them.

**Fix:** call `MoveTo` again every few seconds until the point is reached, with a time limit from the distance
(`distance / WalkSpeed * 1.6 + 3`), not a fixed one. Work out every row of the field once and hand each bot a share
of that list, so strips always meet. Let the rows run 1 stud past the field's edge. A bot that leaves its row (to
empty a bag) walks back to where it left before going on.

**Rule:** any NPC walk longer than 8 seconds needs `MoveTo` repeated. When several NPCs share an area, split one list
of paths between them instead of letting each compute its own. Related: `mcp-movement-from-client`.
