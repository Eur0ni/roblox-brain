# A dark baked recess reads as a black hole in a dark Roblox room: paint the inside light

**What happened:** Odyssey 9, 2026-12-01. The generator's fuse compartment was baked in a "dark recess" paint (sRGB
40, 41, 44: about 2% reflectance). In Blender's studio light it looked right. In the game's power-out deck it was a
flat black void behind the sockets: a PointLight of brightness 8 right in front of it changed nothing, and lifting
the darkest values of the whole map to about 60 still left it black. Removing the part's SurfaceAppearance showed a
lit grey box, so the paint was the problem, not the light or the mesh.

**The fix:** real electrical enclosures are light grey inside so a technician can see. Only the compartment's 10
interior faces were repainted (128, 130, 131), keeping the bake's grime: a Node script reads the exported `.glb`,
picks the faces inside the compartment's box, rasterises their UV triangles into a mask (dilated 3 px into the
padding) and recolours only those pixels (`Odyssey9/art/ship/hero_props/generator/tools/repaint_compartment.js`, with
a small GLB reader `glb.js`). No re-bake, one image re-upload. Keep the original bake beside it, and give the area its
own colour zone in the bake script before the next re-bake, or the dark paint comes back.

**Rule:** anything the player must read inside a recess (sockets, switches, labels) sits on a surface of at least
about 20% reflectance (sRGB 120+), even if the outside is dark. Check in the game's darkest lighting at graphics level
1, not in the Blender render. To find out whether a black area is paint or lighting, remove the part's
SurfaceAppearance for a moment: lit grey means the paint is too dark.
Related: [small-lights-vanish-at-low-graphics](small-lights-vanish-at-low-graphics.md).
