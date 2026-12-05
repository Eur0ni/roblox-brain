# Bones don't bend a skinned mesh in Edit mode (or in a ViewportFrame)

**What happened:** Tidewright, 2026-12-05. To check a banner's wind axes, a script set `Bone.Transform` in Edit mode and
took screenshots: the cloth never moved, which looked like wrong axes. It was Studio: in Edit mode `Bone.Transform` does
not deform the skinned mesh. Later the shop preview's banner (drawn in a ViewportFrame) also stayed still, for the same
kind of reason.

**Fix:**
- In Edit mode, check bone math with numbers: read `bone.TransformedWorldCFrame` or the child bones' world positions
  after setting `Transform`, and compare with the Blender values.
- To see the cloth move, use a playtest (the client sees it at once).
- Code that animates bones (wind, idle loops) should only start once the model is a descendant of the Workspace; a
  model in a ViewportFrame is drawn still. Queue it and let `Destroying` remove it from the queue, so nothing leaks.

**Rule:** a still mesh in Edit mode or in a ViewportFrame says nothing about the animation code. Judge bones by numbers
in Edit mode and by eye only in Play.

Related: [[blender-bones-to-keyframesequence]], [[check-an-animation-without-uploading]].
