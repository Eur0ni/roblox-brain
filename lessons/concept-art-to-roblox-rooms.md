# From AI concept art to real Roblox rooms without moving the gameplay (Odyssey 9 reskin)

**What happened:** Odyssey 9, 2026-11-28. ChatGPT made 16 environment concepts from our room briefs
([map-briefs-for-concept-art](map-briefs-for-concept-art.md)). Jakub wanted the real ship to look like them: worn
panels, grime, bolts, warm orange lights against cool shadows, layered walls and ceilings. The rule was not to move a
door, prop, prompt or path. The corridor and Galley went first, for approval with same-angle screenshots, then the
other six areas. Jakub: "looks great, carry on".

**What worked:**
- **Make the materials yourself.** Node + sharp generates tiling PBR maps: color, normal from a height map, roughness,
  metalness. Periodic value noise, seams and bolts drawn into the height map, grime that gathers along the seams and
  low on panels, rust streaks, scratches. Upload them with Studio MCP `upload_image` from a localhost server, then use
  them as MaterialVariants (`O9_HullPanel`, `O9_FloorPlate`...) set with `StudsPerTile`. Part.Color tints the colour
  map, so white = as painted. Six materials covered the whole ship. Script: `Odyssey9/art/ship/tools/gen-textures.js`.
- **Never touch the greybox: dress it.** One `Dress<Room>` builder per room runs after the room's builder. It reskins the
  shell and furniture by name inside the room's box, and adds non-colliding decoration in its own folder. Steel ribs,
  sloped upper panels, light troughs, pipes, frames, signs and props. Every gameplay spot (from the config) and every
  prompt stays clear. The tests run unchanged. A shared kit holds the parts that repeat: wall lamp, vent, CRT screen,
  rib post, ceiling light, crate, and a CFrame helper whose LookVector points into the room.
- **Lighting carries the mood:** cool dark ambient, warm SpotLights in ceiling troughs, small warm PointLights in
  wall lamps, ColorCorrection contrast, bloom, light haze. If the game recolours lights (alarm, power cut, flicker), keep
  each light's calm colour in an attribute, and let one client module find lights of any class
  (`FindFirstChildWhichIsA("Light")`, not `FindFirstChildOfClass("PointLight")`).
- **Neon reads much brighter than its colour.** Use deep oranges (about 206, 102, 52) for panels and dim green or red
  for status lamps, or they read as yellow or white blobs.

**Traps:**
- **Glass hides see-through things behind it.** A planet picture (a SurfaceGui on a transparent part) behind a Glass
  window didn't render at all. Use a near-transparent SmoothPlastic pane instead.
- **A Reflectance on a see-through pane veils what's behind it** (the sky's reflection turned the planet milky white).
  Set Reflectance to 0.
- **A big picture far behind a short window shows only one band of it.** Put it close behind the glass, sized so the
  interesting part fills the opening.
- **One strong coloured light floods a small room.** The airlock's green PointLight turned the room and the corridor end
  green. Coloured lights are accents: low brightness, short range, shadows on.
- **Lua `string.find` treats `-` as a pattern character.** A check like `src:find("NZ - 7.5")` failed although the text
  was there. Use `find(text, 1, true)` for plain text.
- **Scaled text stops at 100 px.** A 4-stud-tall sign at 60 pixels per stud still gets text under 2 studs tall. Give the
  SurfaceGui about 90 px across the face's height: PixelsPerStud = 90 / that height (coarser for big signs).
- **Text on a floor (a Top face) reads with its top toward the part's -X and its right toward -Z.** To read it while
  walking +X, turn the part 180 degrees round Y and make its Z size the text's width.
- **A game script may repaint a part you dressed** (zero-g rings: orange, green once passed). Making it Neon turned both
  colours pale yellow. Leave the material of parts the game recolours.
- **Check which concept pictures you really have before claiming you follow them.** Only 5 of 16 arrived; the rest were
  built from the briefs, and the code comments first said otherwise. List the files in the concepts folder at the start.
- **A cutscene loop that sleeps, then sets a colour, can undo the cleanup when the cutscene is skipped.** Check the
  "still playing" token again after every wait.

Related: [ai-mockup-to-textures](ai-mockup-to-textures.md), [material-maps-are-plugin-only](material-maps-are-plugin-only.md),
[horror-corridor-lighting](horror-corridor-lighting.md).
