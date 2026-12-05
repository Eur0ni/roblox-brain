# Islands: a hill landscape cut by the coast, not a plateau with a wall

**What happened (Tidewright, 5-6 Dec 2026):** three passes of procedural board islands (v2, v3 and the Q7 benchmarks)
all came back from review as "circular elevated platforms". Each pass added strata, noise, a tilt and beaches, but the
height function was still the same idea: a flat top that runs almost to the coast, then one wall down to the sea. The
details never fixed that, because the reviewer was reading the silhouette.

**Fix (kit v4, `Tidewright/art/production/islands/landform_v4.py`):** build the land first, then let the coast cut it.
- Outline = a union of ellipse lobes (body, headlands, arms) minus cuts (harbor inlets, coves), plus noise and a few
  gully notches. Lobes and cuts give deep inlets and crescents that one polar radius cannot.
- Ground = gaussian hills (the summit off-centre, on the weather side) minus valleys that run down to the harbor or a
  beach. So where the coast cuts the land, the cut is tall on one side and low on another: cliff heights change all
  the way round (measured: 0 to 7 studs on a 9-stud island). Print that range; it is the number the review is about.
- Drop to the sea: steep where the land is high (a cliff), gentle where it is low (a beach). Terrace only the steep
  band, into tilted ledges whose step height varies.
- A town is pads cut and filled into the slope, with retaining walls where the fill is high: terraces read as "a
  town on a hill"; houses on a smooth slope read as stuck on.
- A pad's sloping edge must fade out over water, or it builds platforms into the sea.

**Rule:** when a reviewer says "platform", "tabletop" or "disc", change the height function's idea, not its details.
Check the shape from the game camera and from above before adding any material or prop.
