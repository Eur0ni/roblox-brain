# Measure UI overlaps in code: the numbers in the layout lie

**What happened:** Airplanes, 2026-11-13. A phone layout had "a 12 px gap" between the boss pill and the buttons under it,
and on Jakub's phone they overlapped. The pill was 64 high in the code but 78 on screen (depth layer and shadow), each
button's picture stuck up 19 above its brick, and a "!" badge stuck out of a corner. A screenshot at phone size didn't
show it clearly either.

**Fix:** a playtest check from the MCP (Client): for each child of a container, the min/max of the AbsolutePosition and
AbsoluteSize of all its visible descendants (its real box, everything sticking out included), then every pair's gap
(`max(b.left - a.right, a.left - b.right, b.top - a.bottom, a.top - b.bottom)`): below 0 is an overlap. Report the
overlaps and the smallest gap and which pair it is. Fix the layout constants with the real sizes, run it again, on every
screen size (DeviceLayout's phone preview: big phone, small phone).

**Rule:** for any "nothing overlaps" job, measure the boxes in code and say the smallest gap; don't trust the layout
numbers or a screenshot alone.
