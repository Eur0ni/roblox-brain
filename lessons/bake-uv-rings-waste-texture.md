# Baked hero textures were soft: rings and hidden faces ate the UV space

**What happened:** Odyssey 9, 2026-11-29. The keyhole door's baked 1024 textures looked soft up close in Roblox.
Smart UV Project had used only 21% (frame) and 30% (slab) of each texture: every octagonal ring (frames, lips, seals,
rims) and the room-side plate with its hole became one island with an empty middle, and faces pressed against the
wall or the floor got texture space nobody sees.

**Fix (Blender, before baking):**
- Mark UV seams where a swept ring turns a corner (in the sweep builder: the profile edges at each path vertex) and on
  the joins between coplanar boolean pieces of a holed plate; in the bake script split those seams
  (`bmesh.ops.split_edges`) before Smart UV Project. Flat-shaded hard-surface meshes look the same, but each ring
  becomes straight strips. Then `uv.pack_islands(shape_method="CONCAVE", rotate=True)`. Result: 44% and 52%.
- Delete faces nobody can see before unwrapping: faces lying on the wall face outside the opening, and faces on the
  floor facing down.
- Give each side its own meshes and texture set when one side matters more (the door's corridor side and room side:
  SlabFront/SlabBack, Frame/RoomPlate): the side players see got 67% of its own 1024 map, about 1.4x sharper.

**Also learned on the same asset:**
- A warm-grey paint with long vertical grime streaks read as **dark wood** under warm orange lights in Roblox. Use a cool
  gunmetal grey for dark painted steel, keep grime runs short and broad (noise stretched 4:4:1.5, not 7:7:0.7), and add a
  faint orange-peel bump so painted metal reads as metal.
- Procedural wear that bakes well in Cycles (EMIT bakes, 16 samples): an edge mask from `1 - dot(Bevel normal,
  geometry normal)`, dirt from the AO node, grime rising from the floor from the position's Z, blotches and two sizes
  of thin scratch lines (a noise through a narrow black-white-black colour ramp). Pack roughness and metalness into one
  EMIT bake (R and G) and split them with numpy afterwards.

**Rule:** after unwrapping, print each mesh's UV coverage (sum of UV face areas) and aim for 50% or more before baking.
