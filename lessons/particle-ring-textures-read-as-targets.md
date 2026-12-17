# Foam rings on flat particles read as targets from above: use scattered soft blobs

**What happened:** Tidewright, 2026-12-17 (Q29). Splashes for the whale, the humpback's breach and the Kraken's arms
used a foam-ring texture on flat (`Orientation = VelocityPerpendicular`) particles. From the strategy camera above, each
emit was a neat bright white circle, and two emits in a row made a double ring: it read like a target marker or a
selection ring, not water. Later, three slow-fading soft ovals in a row still read as "stamps".

**Fix:**
- Lingering foam uses the soft mist texture, not a ring: 1-3 patches scattered 0.6-2.4 studs from the hit, random
  rotation, a size range (`NumberSequenceKeypoint` envelope), and faint: transparency about 0.9 to 0.96, a grey-blue
  colour (168, 184, 188) rather than white.
- A splash that should be big gets its size from drops thrown up and outwards (speed, spread), not from one bright
  flat disc.
- Different events get different shapes: a breach is a long, uneven patch along the body, an arm going under a short
  slick, a blow an upright plume. If two of them look the same from above, one of them is wrong.

**Check:** look from the closest player zoom (30-60 studs) and the board zoom, and step through stills 2 s apart: a
foam patch must break up and fade, never hold a clean outline for more than a second.
