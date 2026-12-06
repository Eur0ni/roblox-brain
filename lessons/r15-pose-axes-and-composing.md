# R15 pose values: which way X turns, and composing instead of adding

**What happened:** Odyssey 9, 2026-12-06. Twelve combat clips for ANVIL (R15 crew rig holding a carbine) were written
as joint angles in a Luau file, from memory. On a posed row of rigs the first picture showed every "aim" with the arms
spread sideways and the carbine pointing at the ceiling. The game already had approved carbine hold/aim animations.

## The traps
1. **X+ is not "forward" everywhere.** On a standard R15 rig (C0/C1 with no rotation), `CFrame.Angles(x, 0, 0)` with
   x > 0 swings a **hanging** part (upper arm, thigh) forward, but tips an **upright** part (Root/LowerTorso, Waist,
   Neck) **back**. Lean forward = Waist X-, chin down = Neck X-, lie on your back = Root X+. Z+ moves the right arm out
   and the left arm in. Y+ turns left.
2. **Shoulder + elbow add up.** Shoulder 62 + elbow 96 puts the forearm 158 degrees from hanging: pointing up and back.
   A level forearm is shoulder + elbow = 90. And a gun welded along the hand's -Z points where the forearm's end points:
   with a level forearm it points UP unless the wrist turns it back.
3. **Adding Euler angles breaks on real poses.** `{43,7,-43} + {-30,0,0}` is not "the same arm, 30 degrees lower" once
   the base has big Y/Z. Compose instead: `CFrame.new(pa + pb) * rotB * rotA` (rotB turns rotA about the parent's
   axes), then `ToEulerAnglesXYZ` back to numbers. A small offset then means the same thing on any base.
4. **Start from what's approved.** `KeyframeSequenceProvider:GetKeyframeSequenceAsync("rbxassetid://<id>")` (Edit, the
   owner's own animations) gives the approved poses back as Pose CFrames: copy them as the bases, with their
   translations (those shoulders were moved 0.8 studs forward). Don't remake a hold/fire the weapon already plays.
5. **Measure floor contact, don't eyeball it.** The HumanoidRootPart stays at standing height in play, so a lying or
   sitting pose needs a Root drop that reaches the floor. Pose a rig, then read the Y of LowerTorso and both feet:
   standing feet are the reference (0.23 above the floor on this rig). A big rig is taller than the default numbers.

## The preview that works (Edit mode, no upload)
`Motor6D.C0 = C0 * pose` gives exactly what `Transform` does in play. Parent the rig to the Workspace **before**
posing and wait a frame: joints don't solve outside the Workspace, so a held gun placed from the hand's CFrame lands in
the wrong spot. One row of rigs, one keyframe each, far from the map, with a neutral wall and two or three dim point
lights (a dark space sky makes an unlit row look empty). Odyssey 9 script: `art/crew_v2/anims/preview_lineup.luau`
(set `_G.PoseReviewList = { {draft, keyframeIndex, yaw?} }`). Then upload (`autonomous-asset-import` step 7), check
with GetProductInfo, and load every id on the rig in a playtest (`track.Length` > 0, no "failed to load" line).

**Rule:** write poses with these axes, compose offsets, base combat clips on the game's approved poses, and look at a
posed row before uploading. Related: `check-an-animation-without-uploading`, `pose-solver-on-the-roblox-rig`,
`held-item-aim-during-a-pose`.
