# Hero-prop effects: emit from a marker in the model, and judge thin jets from the side

**What happened:** Odyssey 9, 2026-11-29. The leaking pipe and the sparking panel became Blender hero props. The
review asked for the mist "precisely at the crack" and the sparks "at the torn cable, not in the centre of the
cabinet". Then, in Roblox, the subtle jet that looked right on paper was almost invisible: thin white mist against
an ivory wall, and from the front the jet points at the camera. The sparks at size 0.07 vanished entirely.

**Fix:**
- In Blender, an Empty marks the effect's origin and direction (LeakPoint, SparkPoint). The export adds a tiny cube
  there with the Empty's rotation, so after Import 3D the marker is a MeshPart inside the model. The game puts a
  small invisible holder part on it (`CFrame.lookAt(marker, marker + direction)`) and parents the ParticleEmitter,
  the light and the ProximityPrompt to the holder. The holder keeps the old part's name, so the rest of the code
  (prompts, step logic) didn't change. Without the asset, the old placeholder parts come back.
- Mist that reads but stays subtle: start transparency 0.12, size 0.14 to 1.4, spread 7 degrees, a little
  LightEmission (0.15), plus a second emitter of fine fast droplets (size 0.04, gravity) that shows the spray even
  where the mist fades. Sparks: size 0.12, Brightness 3, LightInfluence 0, the sparkle texture, a short-range light.
- Judge a jet from the side (it crosses the frame) and with something darker behind it; take effects-on and
  effects-off pictures from the same camera so the model can be judged on its own.

**Mind:** hide the marker and Root cubes in Blender's own preview renders (they showed as white boxes in the first
renders), and keep the effect on only during its story step.
