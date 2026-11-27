# Realistic people: start from a real human base mesh (MPFB), not from script shapes

**What happened:** Odyssey 9, 2026-11-27. Jakub wanted realistic models. A realistic monster (the Kie) built from
script shapes with good PBR materials and lighting worked first time. A realistic person built the same way (a Skin
modifier body, a sphere pushed into a face, shells for hair and beard) looked like a clay toy, and more tweaking
wouldn't fix it.

**What works:** MPFB, the free MakeHuman add-on (extensions.blender.org, id `mpfb`) plus its CC0 system asset pack
(267 MB zip from static.makehumancommunity.org; skins, eyes, brows, lashes, short hair, teeth). From a script:
`HumanService._create_default_human_info_dict()`, fill `phenotype` (gender, age, muscle, weight, height, proportions,
race: 0..1) and `targets` (`[{"target": "head-fat-incr", "value": 0.7}, ...]`, names = files in `data/targets/*`), body
parts as `"high-poly/high-poly.mhclo"`, skin `"middleage_caucasian_male/middleage_caucasian_male.mhmat"`, then
`HumanService.deserialize_from_dict(info, HumanService.get_default_deserialization_settings())`. Our own face from
sliders, never a real person's. Then add your own clothes and props placed from MPFB's `joint-*` vertex groups
(`joint-l-eye`, `joint-mouth`, `joint-neck`, `joint-l-hand`, `joint-l-knee`...): the centre of each group on the shaped
body is a landmark. For Roblox: FBX, then Avatar Auto Setup rigs it to R15.

**Traps on the way:**
- Read shaped vertex positions with the body's modifiers switched off (MPFB's Mask and Subdivision change the vertex
  count), so index i is still vertex i. Skip `HelperGeometry` vertices (helpers float round the head).
- Particle hair (a beard): roughness and kink are in metres (0.3 = 30 cm flyaway fuzz), tens of thousands of strands
  take minutes per frame on a 4 GB card, and Roblox can't use strands anyway. Make beards as a mesh shell on the face
  area (grown out, thicker at the chin, a stretched-noise strand texture, soft clumps).
- Never build a Python object per vertex (`type(...)()` for ~200k points ate the laptop's memory and froze Blender for
  15 minutes). Plain `Vector`s.
- A newly enabled extension is lost if Blender is force-closed before it saves preferences: run
  `bpy.ops.wm.save_userpref()` after enabling.
- MCP calls over 2 minutes lose their answer while the render carries on: render to a file, and check for the file.
