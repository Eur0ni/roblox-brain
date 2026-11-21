# One Blender model, many colours: TINT bricks recoloured in the game

**What happened:** Airplanes, Update Two (2026-11-21): the brick stand-ins of a world's stage instruments were replaced
by detailed Blender models. The stages pick colours per placement (a drum's shell from six colours, a shop's wall and
awning, a pipe's body). One model per colour would have been six times the uploads.

**Fix:** draw the parts that change in placeholder colours that nothing else uses: TINT FF00FE, TINT2 FE00FF, and a
glowing TINTG FD00FF (in the model's GLOW set). modelkit names each mesh after its colour (`C_FF00FE_...`), and
ModelImport colours MeshParts from those names, so `MeshPart.Color` is what shows. In the builder, after cloning:
`string.match(part.Name, "^C_(%x%x%x%x%x%x)")` and set `part.Color` from the stage's palette name (Airplanes:
`Props5.pack(parent, id, name, frame, scale, { shell, awning, light })`). A glowing TINTG part keeps its Neon material.

**More from the same day:**
- **Lengths, not stretching:** `Model:ScaleTo` is uniform, so a tall organ pipe scaled from a short one gets fat. Draw a few
  lengths (pipes 6/10/16/24/36, chime tubes 8/12/18) and pick the nearest by `math.abs(math.log(want / drawn))`.
- **The pivot is the drawing's origin** (bottom middle), but a mover's hinge doesn't have to be: `Props5.mover` puts the
  hinge on the PrimaryPart's PivotOffset anywhere. A piano lid's origin is its hinge edge; a chime tube hangs from a
  point above its origin.
- **A brick fallback** in every builder (`if Props5.pack(...) then ... return end`) keeps the map building before the
  pack is imported and on a branch without the file.
- **Gates**: keep the game's solid feet (now invisible), glow trims and sign around the model, and carve the flight
  opening in the Blender script itself (`G.carve(...)`) so nothing can ever hang into it.
- **A contact sheet render** of all models before the import (one Blender picture) caught missing truss towers (rails
  thinner than half a grid cell vanish) and guitar horns that read as cat ears. Cheaper than an import round.

Related: `stud-budget-and-big-meshes`, `import-3d-by-desktop-clicks`, `moving-scenery-on-one-beat`, `scaleto-is-relative`.
