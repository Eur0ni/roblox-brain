# Planets in space: EnvironmentDiffuseScale 1, fog pushed away, one sun

**What happened:** Odyssey 9, 2026-12-05/06, the launch montage with real NASA-map planets (SurfaceAppearance on two
MeshParts each). Three things made them look wrong, one after the other:
- With `Lighting.EnvironmentDiffuseScale = 0` Roblox falls back to an old two-sided fill: the side away from the sun is
  lit again, with a dark stripe along the terminator.
- With no Atmosphere, the place's own fog (FogEnd 100000, grey) greyed the night side of far planets.
- A ViewportFrame version adds its own flat grey fill that can't be turned off.

**Fix:** a "space" lighting set, applied for the scene and undone after (`SpaceSet.light` in Odyssey 9):
`EnvironmentDiffuseScale = 1` with a black star skybox (so the "environment" adds nothing), `EnvironmentSpecularScale = 0`,
`Ambient`/`OutdoorAmbient` almost black, `FogStart = FogEnd = 1e6`, Atmosphere and the old Sky unparented,
ColorCorrection and SunRays off, terrain clouds off. The sun direction comes from ClockTime and GeographicLatitude
(aim it from the wanted vector). `GlobalShadows` makes no difference out there. Dark night sides, soft terminator.

**Rule:** for planets lit by one sun, never set EnvironmentDiffuseScale to 0; use 1 with a black skybox, and push the fog
out of range. Don't use ViewportFrames for lit 3D planets. Related: `planet-limb-glow-sheet`, `sky-disc-under-dark-lighting`.
