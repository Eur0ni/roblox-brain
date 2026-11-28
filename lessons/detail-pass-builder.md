# Detail goes in its own builder pass: decoration only, with keep-clear zones

**What happened:** Odyssey 9's Habitat deck was a greybox the owner called too plain. Adding detail inside the deck's
builder would have mixed gameplay geometry (walls, doors the Kie paths through) with decoration, and every later
mission prop (a crew monitor on one wall, a sparking panel on another) could end up buried in a panel.

**Fix:** a second builder (`tools/BuildDeckDetail`) that runs after the shell and adds 350+ pieces into its own folder:
- every part `CanCollide`, `CanQuery` and `CanTouch` off, so paths, line-of-sight checks (a flash, a boss's bolt) and
  prompts work exactly as before (one line in the build checks it: zero colliding or queryable parts);
- a `KEEP_CLEAR` list of x ranges per wall (doorways, keypads, the missions' wall props) that panels skip;
- coordinates checked against the furniture first (a `GetPartBoundsInBox` query from the MCP), then one screenshot
  per room to catch what the numbers missed (a blanket under a file, boxes inside a solid shelf block).
Collectibles placed by builders go through one helper (`tools/FileProp`), and a test checks every placed id exists in
the config.

**Rule:** decoration is a separate pass with nothing physical in it; give it a keep-clear list for every spot a later
system uses, and look at each room once before calling it done.
Related: [overlap-checks-skip-decorations](overlap-checks-skip-decorations.md).
