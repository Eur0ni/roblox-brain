# A SurfaceAppearance hides the MeshPart's Color

**What happened:** to make models look like glossy plastic (Airplanes, 2026-11-11), each untextured MeshPart got
an empty `SurfaceAppearance` (no pictures). A SurfaceAppearance replaces the part's own Color and Material look,
so the colour must be copied into `SurfaceAppearance.Color` (game scripts may set that). Effects that recolour a
part (rainbow shimmers) or turn it Neon then need a `GetPropertyChangedSignal` to keep it in step.

**What it looks like:** with no pictures it adds only a light sky sheen (colours a bit softer), not sharp
highlights. Real low roughness needs a RoughnessMap picture, and game scripts can't set the picture properties
(ColorMap, RoughnessMap...): make one SurfaceAppearance in Studio and clone it at runtime.

**Rule:** copy Color into the SurfaceAppearance and follow Color and Material changes; skip Neon, textured meshes
and avatars. Compare on and off in one screenshot before calling it glossy.
