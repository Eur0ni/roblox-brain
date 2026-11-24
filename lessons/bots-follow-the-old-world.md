# Test bots planned their walk for the old field: check the world on every leg

**What happened:** Grass game, 2026-11-24. Test bots walk a route of waypoints worked out from the field's size, and
work out a new route only when the old one is finished. The field's size changes between rounds (96 to 512 studs).
After a 512 field, a 192 one started: half the bots spent the round 250 studs out on the lawn, walking the old field's
rows and cutting nothing. The timed round looked like slow cutters, not like a bug; only their positions gave it away.

**Fix:** a bot keeps the layout its route was made for and drops the route (on every leg and every check while
walking) as soon as the field's size is different (`not FieldMath.same(planned, Field.layout)`).

**Rule:** anything that plans a path from the world's shape (bots, a scripted test player, NPCs) checks that the world
is still the one it planned for, and plans again when it changed. Before trusting a timed test, look where the bots
are. Related: `moveto-stops-after-8-seconds`, `time-the-first-minutes`.
