# A MeshPart texture's see-through pixels draw pale, not in the part's Color

**What happened:** Grass game, 2026-11-22. The flower tuft (blades + flower heads, one mesh) got a 32x32 texture: the
blades' half see-through, so each tuft's own green (`MeshPart.Color`, set per tuft by the game) would show there, and
coloured patches for the petals. Imported through Import 3D (OBJ + MTL `map_Kd`: the importer uploads the texture with
the mesh and sets `TextureID`). In the game the blades came out a pale bluish white, not green.

**Fix:** paint real colours: the blades' half of the texture is an opaque green. A textured part keeps the texture's
colours, so those tufts all have the one green (the plain tufts round them still vary) and a colour change from code
(a glow) doesn't show on them.

**Rule:** don't count on `MeshPart.Color` showing through a texture. Colour textured meshes in the texture itself;
for per-part tinting use untextured meshes. An OBJ with UVs and an MTL `map_Kd` PNG does import with its texture.
Related: `surfaceappearance-hides-color`.
