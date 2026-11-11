# Flicker: two surfaces at the same height

**What happened:** in Airplanes (2026-11-12) the floor of a boss arena "moved" when the camera turned. Two causes:
attack warnings (thin red squares and rings) lay 0.02 studs over the floor, and a ring of molten metal round the
arena was 40 boxes that overlap a stud each (so there are no gaps), all with their tops at exactly the same height.
Where two surfaces share a plane, the screen flips between them as the camera moves (z-fighting).

**Fix:** warnings and other flat effects sit clearly above the floor (0.9 studs there, over the start area and the
boss platform too). Overlapping pieces of a ring get different heights: every other one 0.1 higher.

**Rule:** never put two visible faces in the same plane where they overlap. Flat effects go at least a few tenths of a
stud over what they lie on; overlapping neighbours are offset in height. A static scan for overlaps won't find effects
that only exist during a fight: watch the attack itself from a distance while the camera moves.
