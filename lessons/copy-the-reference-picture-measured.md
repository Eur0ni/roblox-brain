# When the owner sends a reference picture, copy it: measure it, list its details, build piece by piece

**What happened:** for Airplanes' World 4 (2026-11-18) Jakub sent reference pictures (front, side, 3/4) of 5 targets
and 10 planes and said "make a super detailed version". Three times the first build was wrong, each time the same way,
and each time the fix was the same method:
- **Targets, round 1 and 2:** built from the written description and my own idea of the shapes, squeezed round the
  game's usual rule (a bullseye 11 studs across, 11.25 up, stations 17 studs apart). A tall obelisk became a stub, wide
  wings became sticks, big dragon heads became blobs. Jakub: "only target that's good is the fossil, all the other are
  weird like if a schizo made them and missing whole lotta detail". The fossil was the only one whose picture already
  matched the game's rule, so it was the only one copied faithfully.
- **Targets, round 3:** each picture measured in pixels and copied at its own proportions. Jakub: "looks great".
- **Planes:** outlines were measured, but the details were not listed first. Two came back ("need to be shaped more
  like the reference", then "the ship still needs more detail"). The ship was right only after zooming in and writing
  down every part of the picture.
- Jakub: "Why didn't you do it like this the first time".

**The method (do this the FIRST time):**
1. **The picture is the plan.** Not the written description, not the game's usual sizes, not "outline, pose and
   colours only". If the owner sends a picture, the model is a copy of that picture.
2. **Crop each view with a pixel grid and look at it big** (`tools/blender-brickkit/refcrop.py`: a grid line every 50
   pixels, enlarged 1.5x). One crop per view; read coordinates off the grid.
3. **One scale for the whole picture.** Find the cube size in pixels, the middle line and the ground line. Put a tiny
   converter in the model's file (`T(dx, dy)` -> studs or bricks) and keep outline points as the picture's pixels in
   the script (`WING = [T(385, 35), T(402, 70), ...]`). Then every part is where the picture has it.
4. **Proportions come from the picture.** Work out what size the picture implies (its bullseye may be 7 studs, not
   11). If that breaks a game rule, check by hand that it still works (does the plane fly to the HitPoint wherever it
   is? do the neighbours' models clear it at every height?), build it the picture's way, and tell the owner the
   difference in a small table. Never squeeze the picture to the rule silently: that is what made them "weird".
5. **Write the detail list before building.** Zoom into the picture and write every part into the file's header: what
   it is, where, how big, which colours (a hull in three bands of wood, eight-brick rings for cannon ports, a rail of
   posts, a lantern on a bracket, a parrot with a beak and a tail). Build every line of the list. "Missing detail"
   always meant a line that was never written down.
6. **Surfaces read as the picture's cubes.** Finer bricks are fine, but give big surfaces two or three close tones in
   blocks the size of the picture's cubes (`cubes()` / `speckle()`), or the model looks smooth and empty next to it.
7. **Compare in the picture's own light and views** (`tools/blender-brickkit/refsheet.py`): the reference row on top,
   our render under it from the same three views, a neutral grey studio (a blue test sky washes the colours out),
   the camera close. Know which row is which: I once praised the reference rows as my own renders.
8. **When the picture's views disagree** (image tools do that: a sail short from above and long from the side), follow
   the top and 3/4 views and say so.
9. **What not to copy:** anything the game bans (a cross made by straight wings through a body, an arm through a
   post, a plus sign inside a gem, a country's flag colours). Change only that, and say what and why.
10. **Report honestly:** which ones are close, which are weaker, what differs from the picture on purpose.

**Cost to know about:** copying at half-size bricks made the targets 17,000 to 44,000 triangles each (the older ones
are about 10,000). Say it; the owner decides. A stud on every brick roughly triples a small model's triangles.

**Rule:** a reference picture from the owner is a measured plan, not an inspiration. Grid-crop it, set one scale,
write the detail list, build each line, render beside it in the same views, and only then show it. This replaces
"a concept sheet is for the outline, the pose and the colours" in `concept-sheets-to-brick-models.md` whenever the
owner asks for the picture itself.
