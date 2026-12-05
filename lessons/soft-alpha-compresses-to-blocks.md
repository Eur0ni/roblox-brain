# Soft see-through edges in a texture come out blocky; paint them into an opaque map

**What happened:** Odyssey 9, 2026-12-06. Earth's clouds were a second shell (MeshParts, SurfaceAppearance with a 4096
RGBA map, soft alpha). In the game every cloud edge was blocky, with grey steps round it. The source alpha was smooth at
full size and at 1024. Roblox compresses textures in 4x4 blocks with only a few alpha levels per block, so a soft alpha
ramp turns into steps.

**Fix:** clouds painted into Earth's own colour map (RGB, no alpha), and no shell. Smooth edges, and one big see-through
layer fewer to draw on phones. If a layer must stay see-through, keep its alpha range small (e.g. never above 0.2): the
compressed levels then sit closer together and the steps are finer.

**Rule:** don't rely on soft alpha gradients in big Roblox textures (clouds, haze, smoke cards). Bake them into an opaque
map where you can, and check the result in the game, not in the PNG. Related: `texture-alpha-shows-pale-not-color`.
