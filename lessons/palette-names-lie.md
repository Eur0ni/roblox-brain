# A palette name isn't its colour: read the value

**What happened (Airplanes, 2026-11-16):** World 4's stone arch was built from the palette's "Rock" and "TempleStone",
and the shipwreck's ribs from "Bark". In the first picture the arch was light blue and the ribs purple: in that game's
palette "Rock" is a lavender-blue mountain rock, "TempleStone" a pale blue and "Bark" a plum-brown, chosen long before
for other worlds.

**Fix:** added warm `JungleStone` colours and used `Trunk`/`Brown` for wood. Took one rebuild and a picture.

**Rule:** before building with a game's palette, read the values (`rgb(...)`), not the names, and look at the first
build in a picture. Add a new named colour rather than reuse one that only sounds right.
