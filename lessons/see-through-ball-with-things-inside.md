# A see-through ball with things inside (a snow globe): three traps

**What happened:** Snow Day Shovelers, 2026-12-12. The Town Square's landmark is a glass ball with a tiny town,
falling snow inside, a snow cap on top and gold rings. Three things looked wrong on the first build.

**Rules:**
- **The glass is see-through SmoothPlastic, not `Enum.Material.Glass`.** Glass hides the particles inside
  (`glass-hides-surfaceguis-behind-it`). Transparency 0.6, Reflectance about 0.12, `CastShadow = false`.
- **Open shells need `MeshPart.DoubleSided = true`.** A snow cap that is a shell without a bottom was invisible from
  below and through the glass. The glass ball too: with DoubleSided its far side shows, which reads as a soft rim.
- **Reflectance on a coloured toy part mirrors the sky.** Gold with `Reflectance = 0.2` under a pale winter sky came
  out beige. 0.06 gives a little shine and keeps the colour. Look at it in the game's light, not in Blender.
- Snow on top of something: one soft blanket with a wavy edge and a few broad swells reads as snow. Separate round
  blobs read as popcorn.
