# New avatar joints: set Transform every frame, not C0 or the attachment

**What happened:** in Airplanes, a scripted throw had to swing the right arm. Try 1 changed
`RightShoulder.C0`: nothing moved, because Roblox's newer avatar joints are `AnimationConstraint`
instances, not `Motor6D`s. Try 2 turned the constraint's `Attachment0.CFrame` instead. That
"worked" in code but the hand never moved: the attachment's axes point along the arm, so turning
it only **twists the arm along its own length**. Recording the hand position every frame through
the Studio MCP showed it stayed at the hip. Two sessions were lost to "it still looks wrong".

**Fix:** set the joint's `Transform` every frame in `RunService.PreSimulation` (it runs after the
Animator, so the Animator doesn't overwrite it). `Motor6D` and `AnimationConstraint` both have
`Transform`. Read `joint.Transform` at the start of the frame (that's the Animator's pose) and
blend: `joint.Transform = joint.Transform:Lerp(CFrame.Angles(angle, 0, 0), weight)`, with the
weight easing in and out so the swing starts and ends on the normal pose.
Measured on an R15 avatar (shoulder, X angle): 0 = arm down, 1.57 = forward, 3.14 = straight
up, more = behind the head. Elbow X: 0 = straight, positive = bent. Example: `swingArm` /
`stepSwings` in Airplanes `src/client/TargetStations.luau`.

**Rule:** to move a body part from code, set `Transform` in `PreSimulation`, for both joint
classes. Never turn an `AnimationConstraint`'s attachments. Check that something visibly moves:
record the hand's position relative to the HumanoidRootPart over a few frames, not just "no error".

## A whole-body pose from code (Airplanes' throw, 2026-11-17)
Measured on an R15 avatar facing -Z, Transform built as `Ry * Rx * Rz` (y outermost):
- `Root` (LowerTorso) and `Waist`: y > 0 turns the body to its LEFT (right shoulder forward), x > 0 leans BACK.
  `Root` can also carry a position: `CFrame.new(0, -0.2, 0)` sinks the hips (the feet sink too: bend the knees).
- `Neck`: the same axes, so a Neck y opposite to the body's turn keeps the eyes forward.
- `RightShoulder`: x 1.57 forward, 3.14 up; z > 0 out to the side; y > 0 across the body. `LeftShoulder`: z < 0 is out,
  y > 0 swings it out. Elbows x > 0 bend; wrists x > 0 flick forward. Hips x > 0 leg forward; knees x < 0 bend; ankles
  x > 0 toes down.
- An arm's total angle is shoulder x + elbow x: about 4.2-4.6 keeps a hand by the ear, behind the head. Lean back
  (Waist x) adds to it, so a leaning pose needs a smaller shoulder x or the hand drops behind the back.

**A joint no animation track drives keeps the last Transform you wrote.** The Animator only rewrites the joints its
tracks move; an idle that leaves the wrist alone, say, leaves your last value on it. Then "blend from the Animator's
pose" (`joint.Transform:Lerp(mine, w)`) blends from your OWN last frame, and fading out leaves the limb stuck. Fix:
remember the CFrame you wrote; if the joint still holds it at the next PreSimulation, the base is `CFrame.identity`,
otherwise it is what the Animator wrote. At the end, write the base once. Airplanes `src/client/ThrowAnim/init.luau`
(`apply`).
