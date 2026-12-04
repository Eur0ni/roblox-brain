# Getting an animation into Roblox and playing it

From Roblox's own docs (read 2026-11-16) and its Developer Forum. "Forum" marks what only people on the forum say.
We have not yet pushed an FBX through Studio's import window ourselves: write here what happens the first time.

## Importing an FBX animation
1. Studio: Avatar tab, **Animation Editor** (its full name is Animation Clip Editor). Click the rig.
2. In the editor: **From File**, pick the `.fbx`. Since August 2026 the window has these settings:
   - **Rig Type:** R15 or Custom.
   - **Rest Pose Source:** which pose counts as "at rest". Choices include "Imported Rig", "Imported Rig (Zeroed
     Rotations)" and "Animation Editor Rig".
   - **Rig Scale:** makes the motion fit studs (1 stud = 0.28 m).
   - **Animation Track:** which animation in the file.
3. Set **Looping** (the button by the play controls) and the priority ("⋯", Set Animation Priority).
4. "⋯", **Publish to Roblox**, and choose the **group** as Creator if the game belongs to a group. Copy the id.

The other way in: File, **Import 3D** takes `.fbx` and `.gltf` with animation in them. With the Animation Editor open
on the rig, the animation is saved under **AnimSaves** (a KeyframeSequence in ServerStorage, a link to it on the rig).
One animation per file.

**If the motion comes in twisted** (forum, August to September 2026, custom rigs most of all): set Rest Pose Source to
**"Animation Editor Rig"**. That fixed it for the person who reported it. Roblox said some cases were fixed and some
were not. People also said `.glb` was worse than `.fbx`, and that the RBXMonkey add-on ([blender.md](blender.md))
still gave the right motion.

The frame rate is 30 unless changed (right-click the timeline, Frame Rate). Roblox does not blend the last key into
the first: make them equal in Blender.

## A custom rig (not R15)
- A rig of separate parts joined with `Motor6D`s: the part that stays still must be the **AssemblyRootPart**.
  `PrimaryPart` does not decide that.
- A skinned mesh comes in with `Bone` instances.
- No Humanoid: give the model an `AnimationController` with an `Animator` inside, **made on the server** (an
  Animator made on a client doesn't show for anyone else).
- Avatars' newer joints are `AnimationConstraint`s; to move one from code see `animation-constraint-joints`.

## Playing it
```lua
local animator = humanoid:FindFirstChildOfClass("Animator") -- or the one in the AnimationController
local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://123"
local track = animator:LoadAnimation(animation) -- once, keep the track; the Animator must be in the Workspace
track.Priority = Enum.AnimationPriority.Action
track:Play(0.1, 1, 1) -- fade in seconds, weight, speed
```
- Use `Animator:LoadAnimation`. `Humanoid:LoadAnimation` and `AnimationController:LoadAnimation` are the old way.
- `LoadAnimation` makes a new track every call: load once and keep it. An Animator that gathers too many tracks stops
  taking new ones (the forum reports a limit of 256).
- `track:Play(fadeTime, weight, speed)`: the fade is 0.1 s unless given. `track:Stop(fadeTime)`.
  `track:AdjustSpeed(s)`: 0 pauses, below 0 plays backwards. `track.TimePosition` can be set while playing (to jump,
  or with speed 0 to hold a pose).
- `track.Length` is 0 until the animation has loaded: wait for it before doing sums with it.
- `track.Stopped` fires when it stops playing. `track.Ended` fires later, when the fade-out is over too.
- Load ahead of time so the first play isn't late: `ContentProvider:PreloadAsync({ animation })`.

**Priority** on each joint: the highest wins, the same priority blends by weight. Highest first: Action4, Action3,
Action2, Action, Movement, Idle, Core. Roblox's own walking and idling are Core.

## Who sees it
- On **the player's own character**: play it in a LocalScript and everyone sees it.
- On **anything else** (an NPC, a boss, a pet): it must be loaded and played **on the server** to be seen by
  everyone. Or play it on every client yourself (the server sends a remote, each client plays): smoother and free for
  the server, and what we do for effects.
- Code-driven motion ([Cutscene](../modules/Cutscene/), LimbRig, flap clips) always runs on each client.

## Events inside an animation
In the Animation Editor: the cog, Show Animation Events, move to the frame, Edit Animation Events, Add Event, a
name and an optional text. In code:
```lua
track:GetMarkerReachedSignal("FootStep"):Connect(function(text) ... end)
```
Use them for the moment a hit lands, a step sound, a spark. This keeps sound and effects in time with the motion
however fast the track plays.

## When it won't play
| What you see | Fix |
|---|---|
| Only the first frame, or frozen | Bake Animation was off, or the action or its slot was not assigned in Blender. Export again |
| Missing bones, parts don't move | Add Leaf Bones off; rename bones that share a name with a mesh; one armature only (merge them) |
| Turned or shifted parts | Apply rotation and scale in Blender; try another Rest Pose Source |
| Motion far too big or small | "FBX Units Scale" on export, or Rig Scale on import |
| Twisted after the August 2026 change | Rest Pose Source "Animation Editor Rig" (above) |
| A jump where the loop restarts | The last frame is not the first: `animkit.close_loop` |
| Plays in Studio, not in the game | The animation must belong to the game's owner: a group game needs it uploaded with the **group** as Creator. Upload again and use the new id |
| Plays, but walking covers it | Priority too low: Action or higher |
| Shows for me, not for others | It's on an NPC and was played on a client, or the Animator was made on a client |
| The first play is late | Preload it |
| Test in Studio is fine for one teammate only | A group role is missing (forum, 2026): check the group's roles for editing its experiences |

Always test in the running game, not only in the editor's preview.

## Sources
- Animation Editor, events, using animations, the Animator, AnimationTrack, AnimationPriority, the 3D Importer,
  export requirements, emote export settings, the camera: create.roblox.com/docs (add `.md` for the plain page)
- "Animation Import Improvements", Roblox staff, 2026-08-04: devforum.roblox.com/t/4775593
- "Animation Importer Malforms Animations", 2026-08-11, closed 2026-09-29: devforum.roblox.com/t/4804266
- Forum pages open as data when the normal page comes back empty: `https://devforum.roblox.com/t/<id>.json`

## Checking a script-made animation before the upload (2026-12-04)
In a playtest, server side: `KeyframeSequenceProvider:RegisterKeyframeSequence(ks)` gives an id that plays on a real rig for that session only. Measure and screenshot it there; an Edit-mode preview ignores `Motor6D.Transform`. See `lessons/check-an-animation-without-uploading.md` and, for held items on a rig you may not resize, `lessons/pose-solver-on-the-roblox-rig.md`.
