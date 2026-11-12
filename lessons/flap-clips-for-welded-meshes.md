# Wing flaps on welded meshes: a keyframe table, not an Animation

**What happened:** Airplanes' Pteranodon (2026-11-12) needed a better wing flap. Its wings are separate MeshParts
hinged to the body with Welds (`PlaneWings.luau`), turned every frame from code (`PlaneFlaps.luau`). An AnimationClip
needs a rig with Motor6Ds and an upload, and can't be compared side by side easily.

**Fix:** one beat as a few keyframes in a module (`FlapClips.luau`): at each point of the beat (0..1) the wing angle,
the body's lift and its nose tip. A Catmull-Rom curve through all keys, wrapping from the last to the first, gives a
smooth loop with no seam. A strong flap: the downstroke in about a third of the beat, the upstroke slower, a small
overshoot at the bottom, the body rising with the push and the nose dipping just after it (follow-through). The
flapper plays a clip when the wing's Weld has a `FlapClip` attribute, so the new flap can be tried on one copy
while the game keeps the old one. A DEV button put both side by side, with slow motion.

**Rule:** for code-driven motion, keep the motion as data (keys) and the player as code; preview a new clip next to
the old one before switching. A head nod needs the head as its own piece in the model.
