# New avatar joints are AnimationConstraints, not Motor6Ds

**What happened:** in Airplanes, a scripted throw swung the right arm by changing
`RightShoulder.C0`. Nothing moved: Roblox's newer avatar joints are `AnimationConstraint`
instances (with `Attachment0`, `Attachment1` and `Transform`), so `joint:IsA("Motor6D")` was
false and the code silently skipped the arm. Studio showed no error.

**Fix:** find the joint by name, then handle both classes. For a `Motor6D`, turn its `C0`. For an
`AnimationConstraint`, turn its `Attachment0.CFrame` (the same rest frame). Save the original
frame in an attribute once and always turn relative to it, so swings never drift. Example:
`swingArm` / `shoulder` in Airplanes `src/client/TargetStations.luau`.

**Rule:** any code that reads or turns a character joint (procedural arm swings, head looks,
ragdolls) must support both `Motor6D` and `AnimationConstraint`. Test it in a playtest with the
current default avatar, and check that something visibly moves.
