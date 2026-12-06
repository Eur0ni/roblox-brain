# Solve a crew pose by forward kinematics, not by eye

**What happened:** Odyssey 9, 2026-12-07. Clips had to put a hand somewhere exact: ANVIL's hand on the Rookie's
shoulder (4.5 studs up, 2 in front), hands on his knees while catching his breath, a Kie's head tapping a locker door
1.5 studs out without going through it. Guessed angles missed by a stud or more (one tap went 4.3 studs, through the
door), and Edit mode doesn't show `Motor6D.Transform`, so checking each guess cost a screenshot.

**Fix:** compute the pose in Luau. Walk the joint chain from the root:
`cf[Part1] = cf[Part0] * C0 * T * C1:Inverse()` with `T = CFrame.Angles(x, y, z)` (the same CFrame a Pose holds).
Grid-search the few angles that matter (waist, shoulder x/y/z, elbow) for the smallest distance to the target point,
with a small penalty on big angles; for a crouch, search hip and knee so the foot stays where it was (ankle = minus
the sum, so it stays flat). Measure from the floor: `HRP.Size.Y / 2 + Humanoid.HipHeight` below the root.
It's pure math on the rig in ServerStorage: no parts move, so it runs in Edit, and can read the rig while someone else
plays. Then preview only the final key poses (`C0 = C0 * pose` on a copy, restored after).

**Watch:** a result on the edge of the search range means the range is too small: widen it and search again. Axes
on R15: X+ swings a hanging limb forward but tips an upright part back; Z+ moves the right arm out and the left arm in.
The person standing in front faces you, so your right hand lands on their left shoulder.
Code: Odyssey 9 `art/crew_v2/anims/crew_moment_anims.luau` (anvil_shoulder, anvil_catch_breath).
