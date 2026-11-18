# Game-page thumbnails: cartoon look, not in-game renders

**What happened:** for Airplanes (2026-11-13/14) the first thumbnails were careful Blender renders of the real boss
arena and the real map, with planes and big words. Jakub stopped them: "this is not really how thumbnails look...
they are mostly like animated". He sent screenshots of the popular "+1" games (+1 Stone Skipping, Throw Food For
Animals, ...) and the cartoon versions built from them were liked straight away. Then several smaller misses cost a
round each: the same planes in every picture ("we have 31, use some other ones"), targets stacked on each other,
a change to "the 2nd plane" spread to every panel, and hand-built Roblox avatars that never looked right.

**What works (the look of the popular simulator thumbnails):**
- A bright sky or a cartoon sunburst in one strong colour per picture; the subject huge in the middle.
- Our real models (built from their own Blender scripts), each with a thick dark outline round its shape.
- Chunky tilted words with a dark outline (Lilita One, OFL), 2-3 words at most: HATCH PETS!, BOSS FIGHTS!,
  LEVEL 1 / LEVEL 100 / LEVEL 999 panels with a better item in each.
- A swoosh behind a thrown or flying thing; a few white twinkles. No big star bursts on the subject.
- "Who's that?" mystery: a boss as a flat black silhouette, an avatar throwing at it.
- One kind of promise per thumbnail (bosses, pets, worlds, friends, the core action), so personalization can test them.

**Rules:**
- Show one quick sketch of the look before building a set; then one thumbnail at a time, not a burst.
- Every thumbnail uses different items (planes, pets) from the others; keep a list of what's used.
- Nothing in a picture covers anything else; check the corners and the title.
- Change exactly the thing that's named ("the 2nd plane" = that one plane).
- No made-up numbers or claims (a 2,700-stud lane is not "1,000,000"); no odds or paid-egg promises on pet pictures.
- Avatars: build the scene and the pose with a stand-in, and let the person redo the character with an image AI
  (Jakub used Gemini). Our own copies of the classic bacon-hair avatar never looked like it.
- A second type to test against these: the cinematic "GFX action" thumbnail, made from one Gemini prompt with
  reference pictures: [templates/thumbnail-gfx-prompt.md](../templates/thumbnail-gfx-prompt.md).
- The scripts to copy: `Airplanes/prototypes/marketing/` (`thumbs_cartoon.py` and `thumb_*.py`, `textkit.py` for
  the words, `outline.js`, `plusone.js`, `panels.js`; README there has every remake command).
