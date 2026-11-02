# Glowing orbit rings: two curved Beams, not a ring of dots

**What happened:** the Airplanes Galaxy Folder got "orbit rings" made of 10 small neon balls each.
In the hand they read as loose confetti around the legs, not as rings.

**Fix:** draw each ring with two `Beam`s bent into half circles. Put two attachments at
`(+r, 0, 0)` and `(-r, 0, 0)` on an invisible hub part, both with their Axis (X axis) along +Z
(`CFrame.fromMatrix(pos, Vector3.zAxis, Vector3.yAxis)`). Beam 1: `CurveSize0 = 4/3 * r`,
`CurveSize1 = -4/3 * r`; beam 2 the same with the signs flipped. (4/3 x radius makes a Bezier
curve close to a half circle.) Add 2-3 neon balls riding on the ring so you can see it spin.
Spin the hub with a `Weld` whose `C0` the client turns every frame (CollectionService tag), so it
costs no network traffic. Example: Airplanes `src/shared/PlaneEffects.luau` +
`src/client/PlaneOrbits.luau`. Ready-made for any model: [modules/ModelFx](../modules/ModelFx/)
(`FxMarkers.orbitRing`).

**Rule:** for smooth glowing curves (rings, arcs, halos) use Beams with CurveSize, not rows of
parts. Hide them with `Beam.Enabled`, since Beams have no Transparency like parts.
