# Making it look good

Roblox characters are small on the screen and our players are children on phones. So: **big clear poses, short
timings, one idea per animation.** Realism matters much less than whether a 5-year-old can read it.

## Before the first key
Settle these, in one line each:
- **What rig?** R15, R6, a skinned creature, or a model of separate pieces. It decides the route
  ([README.md](README.md)) and the bone names.
- **Loop or once?** How long? Which priority?
- **What is the one idea?** "The boss lifts its hammer, then slams." If it needs "and", it is two animations.
- **From where is it seen?** Pose for the game's camera, not for Blender's front view.

## Work in passes
Never polish before the timing is right. Each pass ends with a look at a contact sheet
(`animkit.contact_sheet`).

1. **Blocking.** Only the key poses, held (`animkit.set_interpolation(obj, "CONSTANT")`).
   - A cycle: contact, down, passing, up.
   - A one-off: get ready (anticipation), do it, settle (recovery).
   - Check each pose as a black shape: can you tell what it is doing?
2. **Timing.** Move the poses in time until the beat is right. No new detail yet.
3. **Smooth.** Switch to curves (`"BEZIER"`). Ease in and out of holds. A hit goes in fast and out slow.
4. **Polish.**
   - **Arcs:** hands, feet and the head travel on curves, never straight lines.
   - **Follow-through:** a child trails its parent by 1 to 3 frames: body, upper arm, lower arm, hand. Tails, ears
     and wings trail more (`animkit.overlap`).
   - **Weight:** the hips drop when a foot lands. Heavy things hold their low pose longer and start slowly.
   - **Not a mirror:** left and right 1 or 2 frames apart, or one a little bigger. Perfect symmetry looks like a robot.
   - **Never frozen:** an idle always breathes (chest) and the head drifts a little.
   - **Push it:** make the pose bigger than feels right, then look from the game's camera.
   - **Smears:** 1 or 2 stretched frames on a very fast move are fine.
5. **Clean up.** Delete keys that do nothing. Fix rotation flips (use quaternions, or Blender's Euler filter).
6. **Look again** after the first clean result and do one more polish pass. The first pass is never the best one.

## Timing numbers (30 frames a second)

| What | Get ready | Do it | Settle | Notes |
|---|---|---|---|---|
| A player's own action (throw, tap, jump) | 2-5 frames | 2-4 | 8-15 | The start must feel instant: under 0.15 s before something visibly happens |
| A boss attack the player must dodge | 18-30 (0.6-1 s) | 3-6 | 15-30 | The wind-up IS the warning. Hold the top pose 6+ frames. Pair it with a sound and a mark on the floor |
| A hit reaction | 0 | 2-3 | 8-12 | Snap to the hit pose, ease back |
| A pickup or reward pop | 0 | 4-6 up, past its size | 6-8 back | Overshoot 10-20%, settle once |
| A door, lid or chest | 3-4 back first | 8-12 | 6-10 with a small bounce | Going a little the wrong way first sells the weight |

Rules of thumb:
- **Fast in, slow out** for anything that hits. **Slow in, slow out** for anything that floats.
- **A hold reads.** A pose held under 4 frames is not seen. Hold the poses that matter 6 or more.
- **Hit stop:** freezing everything for 2 or 3 frames on a big impact makes it feel twice as strong.
- **Odd lengths for loops that run together.** An idle of 90 frames beside a tail of 40 looks alive; two loops of
  the same length look like a machine. But inside ONE animation every part's cycle must divide the loop's length.

## Starting templates (30 frames a second)
- **Walk, on the spot, about 32 frames:** contacts at 0 and 16, downs at 4 and 20, passing at 8 and 24, ups at 12 and
  28. `LowerTorso` dips on the downs. Arms swing against the legs, `UpperTorso` turns against `LowerTorso`.
- **Run, about 20 frames:** both feet off the ground for a moment, more forward lean, a bigger bounce, arms bent
  tighter.
- **Idle, 60 to 120 frames, looping:** breathing, a shift of weight, a small head move, all small.
- **Fly or hover (pets, planes):** a slow bob of the body, wings and tail bobbing later. The loop's length is a
  multiple of every part's own cycle. A strong flap: down in a third of the beat, up slower, a small overshoot at the
  bottom, the body rising with the push and the nose dipping just after (`flap-clips-for-welded-meshes`).
- **Boss slam:** lift (20 frames, easing out), hold at the top (8), down (3), squash and shake (4), recover (20).
- **Flag or banner in the wind (a bone chain along the cloth):** a sine wave travelling from the hoist to the fly end,
  the amplitude growing along the chain, plus a small ripple at twice the speed near the tip, a little twist and lift.
  Three states as separate loops: calm 3 s (fly end swings ~11% of the length), breeze 2 s (~22%), fresh 1.5 s (~28%).
  Each flag its own phase and wave length, so a fleet never moves in step. Check every loop: cloth edge stretch and
  squash at most 3% against the rest pose, the hoist edge never moves, and a strip from straight above (the cloth
  edge-on shows kinks). Too much stretch: make the wave LONGER (neighbouring bones turn together), not smaller; a
  short-wave fresh state stretched 4.8%, the long-wave one 2.0% at almost the same swing (Tidewright
  `art/production/banners/banner_anim_v3.py`, Q14). For a wind that changes with the ship, prefer the code route:
  the same formula per bone each frame (`Bone.Transform`), so states blend and nothing is uploaded.
- **Drape or sag on a flag: drop the bones, don't bend them.** A banner hangs as a vertical sheet, so turning its bones
  downward bends the cloth in its own plane: one edge stretches, the other squashes (a 5% drop stretched it 3.6%).
  Real cloth sags by shearing: lower each bone a little more toward the fly end (total drop x (k/n)^2, as increments
  down the chain). 3% of the length kept stretch at 2.1-2.4%. In Blender a connected bone ignores its location, so
  disconnect the chain (edit mode, `use_connect = False`; nothing moves at rest) to key or measure it; Roblox bones
  have no such lock (`Bone.Transform` takes the offset). For the code route, keep the phase as an angle that only
  moves forward and blend the numbers (the wave speed as a frequency), so a state change never jumps. Prove the
  formula against the approved clips in Blender first (Tidewright `art/production/banners/wind_script_check.py` and
  `banners/wind-script/`, Q21: within 0.00025 rad on all six banners).

## The camera (cutscenes)
- **One move per shot:** push in, or pull out, or pan, or circle. Not two at once.
- **Ease in and out** of every move. A camera that starts at full speed feels like a mistake.
- **Short:** a shot 1.5 to 4 seconds, a whole cutscene under 8 to 10. Children skip anything longer.
- **Wide for size, narrow for faces:** a field of view of 70 to 90 makes a boss or a world look big; 30 to 50 for a
  character or an item.
- **Keep the horizon level** and turn slowly. Fast spins make people feel sick, most of all on a phone.
- **Cut on the action** (as the hammer lands), not before or after it.
- **Stay on one side** of two things that face each other, or they seem to swap places.
- **Leave room** in front of whatever is moving or looking.
- Nothing important in the outer tenth of the picture: phones have notches and rounded corners.

## How Claude looks at motion
Claude can't play the timeline. So after every pass:
- render a **contact sheet**: 8 to 12 frames from the game's camera angle, in one picture, and look at it;
- for a loop, run `animkit.loop_errors` (it must be empty) and compare the first and last pictures;
- look at the feet on contact frames: not sliding, not under the ground;
- in the game, watch it at real speed from the player's camera before calling it done (`playtest-the-feel`), and ask
  the person: only they can say if it feels right.

Blender through a script is good at poses, timing and offsets. It is weak at hand-tuning curves in the Graph Editor.
Make up for it with more key poses and the checks above.

## Handing it over
Say: the file, the frame range, the frame rate, loop or once, the priority, the export settings, and send the
contact sheet.
