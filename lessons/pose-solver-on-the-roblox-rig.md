# Two-handed holds for a chunky avatar: solve the pose on the Roblox rig itself

**What happened:** Odyssey 9, 2026-12-04. ANVIL (a broad R15 crew rig, scale 0.85, huge head and beard) had to hold a
2-stud carbine with both fists, and his proportions were approved and could not change. Hand-posed tries in Blender left
his mitten hands "resting against the grips".
A reach check settled it: from a square stance the left fist cannot get to a handguard in front of the chest. The torso
and the beard are in the way, and the arm is about 2 studs from shoulder to fist. Every square-stance pose stayed
about 60 degrees off, at any grip angle.

**Fix:** a small solver in Luau, run from Edit through the MCP, on the game's own rig (forward kinematics from each
Motor6D's `C0`/`C1`):
- Unknowns: rotations of Root (only in the aim pose), Waist, Neck, both shoulders, elbows and wrists. The shoulders may
  also slide (up to 0.8 forward, 0.4 inward). That is a joint offset in the animation; no part changes size.
- Cost: grip position and angle against a goal (weight 10), up-vector, left fist to the handguard point (40), arm, fist
  and gun points inside slightly shrunk torso, belly and head boxes (×60), joint limits (×80), chest lean past 12 degrees
  (×20, or he hunches), a small pull back to rest.
- Search: random multi-joint nudges with an adaptive step, then coordinate descent, 12 restarts. A pose that follows
  another (move after ready, kick after aim) starts from it with 3 restarts.
- Poses that work for a chunky rig: **port arms** (gun across the chest, muzzle up and out to the left past the beard)
  for ready, move and recharge, and a **bladed stance** (hips turned about 25 degrees) for aim and fire.
- Write KeyframeSequences straight from the solved joints. Pose `Weight` 0 on parents that aren't keyed, so a keyed
  hand doesn't drag its parents back to rest.
- The game's grip point is part of the answer: the gun is welded to the hand's `RightGripAttachment`, so its angle
  (here -15 degrees about the hand's X) gets solved with the pose and then added to the rig.

**Rule:** for a held item on a rig whose size you can't change, measure the reach before designing the pose. Then let a
solver find the joints on the real rig, and check it with [[check-an-animation-without-uploading]].
Code: Odyssey9 `art/crew_v2/anvil/poses/anvil_carbine_poses.luau`.

Related: [[held-item-aim-during-a-pose]], [[animation-constraint-joints]].
