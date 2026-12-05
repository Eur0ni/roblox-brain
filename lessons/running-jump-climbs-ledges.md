# A running jump climbs any ledge under about 12 studs

**What happened:** in Odyssey 9's Earth valley, players climbed onto the zero-g plane, the launch gantry's rails, the
HQ roof and the hide-yard fence. Every route used something we thought was harmless: the plane's collision slabs
stuck out past the hull (each slab edge was a step), invisible roof boxes, a 6-stud tree trunk block next to a fence.
A measured running jump (default Humanoid, JumpPower 50) caught an edge about **12.3 studs** above where it started.

**Fix:**
- Plane: a "skirt" of thin solid spans round every slab corner below 17 studs, so no slab edge sticks out to stand
  on. Under a raised tail (hull bottom above head height, 5.5) a span starts at the hull's underside, so you still
  walk under it: no invisible wall where you see open space.
- Gantry: a roof box over the rails and the whole arm, at its real height.
- Trees: the trunk block reaches into the crown (up to 14 studs) instead of stopping at 6.

**Rule:** any collider top, invisible box, slab edge or trunk block within about 12 studs of a walkable floor is a
climb step. Before calling collision done, list every top below 12.5 near a walkway. Each one either leads somewhere
meant to be reached, or goes higher than the reach, or slopes. Test with a real running jump, setting `Humanoid.Jump`
inside a `BindToRenderStep` every frame (set once, the controls clear it).
Related: [prompt-at-eye-height-first-person](prompt-at-eye-height-first-person.md).
