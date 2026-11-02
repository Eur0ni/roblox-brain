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
