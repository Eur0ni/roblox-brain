# Badge pictures and icons: toon renders of our real models, composed in SVG

**What happened:** Snow Day Shovelers, 2026-11-26. Ten badge pictures and an icon sketch were needed while Jakub was
away. Drawing each object by hand in SVG (`icons-drawn-as-svg`) is slow for houses and machines, and plain Blender
renders look like screenshots ("not how thumbnails look", `thumbnails-cartoon-not-renders`). A middle way worked on
the first try and kept every picture "our real game": the real models, drawn like a cartoon.

**How (scripts: `SnowDayShovelers/art/badges/badge_render.py` and `badges.js`, the icon in `art/icon/`):**
- Blender (Eevee, transparent film, view transform Standard): **linked copies** of the packed models in a separate
  scene, so the packs stay untouched. Each colour gets a toon material: Diffuse -> Shader to RGB -> a constant colour
  ramp (shade = 0.66/0.66/0.78, a little blue-lilac, lit = white) -> multiply with the colour -> Emission. One sun.
- Outline in Blender: an inverted hull (Solidify, flipped normals, material offset to a dark backface-culled
  emission material), its thickness a share of the framed size so every picture gets the same line.
- Ortho camera framed on the real vertices from the chosen direction. Thin flat tools (spoon, spade) must be shot
  from above at a diagonal: from the side they are a stick.
- Node + `@resvg/resvg-js`: the coloured disc, falling snow, a snow drift, a few twinkles and a ring; the render goes
  in with an SVG "sticker" filter (`feMorphology dilate` on the alpha, flood dark, a dropped shadow), which gives the
  thick outer outline of the "+1" style. A review sheet shows each at 256 px and at 64 px.
- An icon is two layers rendered separately (the background scene, the hero item) and placed in SVG: one camera can't
  make a tool huge and keep the house beside it. A camera shift option moves the subject off centre, so nothing
  covers anything.

**Traps:**
- Matrices of objects in another scene are stale until that scene's own view layer updates
  (`scene.view_layers[0].update()`); `bpy.context.view_layer.update()` updates the open scene only. The first framing
  was off by the parents' turns.
- Objects left in the render scene got exported by the next `pack.py` run (glTF `use_selection`) and doubled one
  model's pieces in every pack: empty the stage when done (see `model-packs-by-open-cloud`).
- A pack run limited to some scripts (`PACK_ONLY`) clears the other packs' models in Blender: rebuild all before
  rendering pictures of old models.

**Rule:** for badges, icons and thumbnails, start from toon renders of the real models plus an SVG layer for discs,
words and twinkles. Keep both scripts in the repo; one change and one run redraw the whole set.
Related: `icons-drawn-as-svg`, `thumbnails-cartoon-not-renders`, `icons-and-thumbnails-taste`.
