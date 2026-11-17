# Effects round a fast plane: make them for the chase camera

**What happened:** on 2026-11-17/18 (Airplanes, World 4) the Time Express (a flying train on its own gold track) and
the era events took six rounds of "I can't see it". Counting parts from code said everything was there every time; the
pictures from the flight camera showed nothing, or a mess. The camera rides right behind the plane, a little above it.

**What the chase camera can't see, and the fix that worked:**
- **Anything level with the plane or beside it** is outside the view (a racing train neck and neck, pterodactyls at the
  plane's side). Put events **ahead** of the plane: the train's front 55 studs ahead, the birds in front.
- **Anything under the plane** is hidden by the plane, and a track lying straight behind it is seen edge-on: one thin
  line. Make it **wider than the plane** (the rails outside its outline) and let it **reach back to about the camera**
  (3.5 train lengths); a shorter tail stays hidden under the plane.
- **One short piece per step reads as loose blocks.** Rails as long pieces (a joint every few sleepers, rebuilt every
  frame), sleepers close together at any speed.
- **Time-based pools starve at speed:** pieces that live a fixed time pile up far behind a fast plane, fill the cap, and
  none can be made near it. Remove them by **distance behind the plane**, and keep part of the pool for the main effect.
- **Bits that drift back reach the lens** and fill the screen (smoke, sparkles at the end of a trail). Keep them with
  the plane (carry ~0.98 of its speed), fade them early, keep them small and few.
- **Pale Neon washes out to cream** in daylight: glowing gold has to be a deep gold (255, 176, 20).
- **Extra flight time lands at the end** with an ease-out curve (fast launch, long glide): 15 s instead of 7 gave the
  last stage 4.3 s and the first 1.1 s. A flatter ease (exponent 1.15 instead of 1.7) shares it out evenly.

**How to check:** a screenshot from the flight camera at full speed, at the start, the middle and the end of a flight
(`screen_capture` in Play shows the player's view; time it with `task.wait` after the throw). Count parts only to explain
what a picture shows, never instead of the picture.
