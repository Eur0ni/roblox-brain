# A moving piece in several colours is several meshes: move them as one

**What happened:** in Airplanes the micro-brick exporter makes one mesh per colour, so one sky lantern (`__Float_3`) is
three parts, and an ear with a dark tip is two. Animating each part with its own phase (from its index) or its own
hinge (from its own size) would pull one lantern or ear apart. The pets' ears hit this first; the Lantern Boardwalk's sky
lanterns nearly did again (2026-11-12).

**Fix:** group the parts by the name the exporter gives them (`__Float_<n>`, `__EarA`): take the phase from the number in
the name, and the hinge from the box round all of that group's parts.

**Rule:** never animate an exported piece per part. Find its group by name and give the whole group one motion.
