# Chunky avatars can't reach a two-handed prop held low: search the pose, don't force it

**What happened:** Odyssey 9 (2026-12-04), ANVIL holding the carbine for a presentation render. ANVIL is a stylised big
crew member with short thick arms. With the carbine across his body at belly height, his left hand fell 1.17 x arm
length short of the fore grip; IK stretched it into a broken pose.

**Fix:** a small grid search: try carry positions (side offset, height, forward/up tilt, including port arms with the
muzzle up toward the left shoulder), solve two-bone IK for both arms, score each pose by the worst reach ratio, keep
the muzzle in front of the torso, take the best. Port arms worked: both hands on the grips.

**Rule:** a prop hold for a stylised character is chosen from what its arms reach. Measure arm length first, then
choose the carry; mitten hands rest on grips (a real wrap needs a posed rig).
Related: [held-item-aim-during-a-pose](held-item-aim-during-a-pose.md), [prop-pose-as-data](prop-pose-as-data.md).
