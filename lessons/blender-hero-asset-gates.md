# Hero assets from Blender: grey shape, materials, Roblox, each with its own yes

**What happened:** Odyssey 9, 2026-11-29. The environments moved from Roblox Parts to Blender-modelled hero assets
(the keyhole pressure door, then a modular corridor kit), each passing three approvals: the shape in plain grey, the
baked PBR materials, and how it looks in Roblox. The door went from first render to fully approved in one day.

**What worked:**
- **Build from a script** (`art/ship/<asset>/build_*.py`, run headless: `blender --background --factory-startup
  --python build.py -- norender | <shot prefixes>`). Every fix is a re-run, the `.blend` is saved for editing, and
  renders take seconds. Headless Blender at BelowNormal priority with `--threads 2-3` runs fine next to a game.
- **Clay review renders:** Workbench, material colours, cavity, `studio_light = "basic.sl"` (the Default studio light
  tints dark parts brown). Inside a closed room or corridor use the `basic_grey.exr` matcap without shadows (the
  sun can't get in, and the studio light tints walls that face sideways).
- **A review page per step** (private Artifact): the concept next to our view from the same angle, a front, side and
  three-quarter view, close-ups of every detail the brief lists, the counts, and "say approved or what to change".
- **A clearance test for anything that moves:** lift the moving parts in 0.05 steps and check BVH overlaps against
  every static part (`mathutils.bvhtree`, `overlap`), plus "nothing pokes out of the wall where the player would see
  it". It caught a handle and lock fittings running into the frame; the fix was a rule (static parts end at y -0.04,
  moving fittings start at y 0.035), not guesswork.
- **Export groups:** join the many Blender objects into a few meshes by what moves and what shares a texture (the door:
  8 MeshParts from 120 objects; the corridor: 6 per module). Bolts as linked copies in Blender; wall rivets kept apart
  to bake into the normal map.
- **Modules that tile:** one fixed cross-section, the rib at each module's x = 0, variants of the SAME system
  (standard, doorway, equipment, maintenance) with per-module `variant` settings so floors, ceilings and fittings
  never repeat identically. Shoot the variants inside a run of modules: through an open module end a far rib arch
  looks like a floating frame.
- **In Roblox:** the asset is a `.rbxm` in `assets/Props` with a `Root` part at its pivot; a builder clones it onto the
  game's existing gameplay parts (the door's Panel stays the invisible collider that slides; the slab meshes are welded
  to it). Gameplay code didn't change.

**Rule:** no next asset before the current one's Roblox yes, unless the person says to work in parallel (Jakub did:
"start working on the next thing"); then keep each asset's own gates.
