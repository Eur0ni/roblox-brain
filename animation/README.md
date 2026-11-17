# Animation and cutscenes: Blender to Roblox

How we make things move: characters, pets, bosses, props and the camera. Started from Jakub's own research
(2026-11-15), checked and built on by Claude on 2026-11-16 with Blender 5.2.3 and Roblox Studio. The skill
`roblox-animation` points here.

| File | Read it when |
|---|---|
| [craft.md](craft.md) | making the motion look good: the passes, timing numbers, templates, what to check |
| [blender.md](blender.md) | writing a Blender script that animates: the Blender 4.4/5.x API, checks, the FBX export |
| [roblox.md](roblox.md) | getting it into Studio and playing it: import, priorities, who sees it, events, when it won't play |
| [cutscenes.md](cutscenes.md) | a camera move or a whole scene: how to build it, play it for everyone, skip it |
| [../tools/blender-anim](../tools/blender-anim/) | the Blender helper: loop check, contact sheet, FBX export, camera and prop export |
| [../modules/Cutscene](../modules/Cutscene/) | the Luau player for a camera and props exported from Blender |

## First: pick the route

| What moves | Route | Why |
|---|---|---|
| A player's avatar or an R15 NPC (bones, a Humanoid) | **Animation asset**: animate Roblox's own rig in Blender, FBX, Studio's Animation Editor, publish, play with the Animator | Blends with walking and jumping, has priorities, shows for other players by itself |
| A skinned creature (one mesh bent by bones) | **Animation asset** too (rig type Custom) | Only an Animator can bend a skinned mesh |
| A player's avatar move that must follow a game value (a throw that winds up with a charge bar, seen by everyone) | **Code-driven** on the avatar's joints: key poses as numbers, a smooth curve between them, each joint lagging its parent, blended over the Animator in `PreSimulation` (Airplanes `src/client/ThrowAnim/`). Other players' screens get the start time from an attribute (the server's clock) | An Animation asset can't follow a bar that goes up and down, and needs an upload; this works on every avatar at once ([animation-constraint-joints](../lessons/animation-constraint-joints.md)) |
| A model of separate pieces (our planes, pets, bosses, targets, doors, lids) | **Code-driven**: poses or keys as data, a small player in code ([LimbRig](../modules/LimbRig/), `flap-clips-for-welded-meshes`, or [Cutscene](../modules/Cutscene/) with one track per piece) | No upload, no owner problems, tried side by side with the old motion, runs on each screen for free |
| The camera | **Code-driven**: [Cutscene](../modules/Cutscene/) from a Blender camera, from a shot list of numbers (`Shots.luau`: a tour of straight moves built from the game's config), or a few tweens for a simple move | Roblox has no camera animation asset |
| A short one-off (a button pop, a door swing) | `TweenService` in code | Not worth Blender |

An Animation asset needs clicks in Studio (the import window and Publish) and must belong to whoever owns the game.
The code-driven route needs neither, so Claude can do it start to finish. When both would work, use code-driven.

## The facts that decide everything

- **Axes.** Blender: Z up, a thing's front at -Y. Roblox: Y up, front at -Z. A point `(x, y, z)` becomes `(-x, z, y)`.
  That is the FBX export's "Z Forward, Y Up" (what Roblox's docs say to use). Blender's own default ("-Z Forward")
  gives `(x, z, -y)`: the same model turned half round. Never turn the rig by hand to make up for it.
- **A camera needs no turn of its own.** A Blender camera looks down its own -Z with +Y up, and so does Roblox's.
- **Field of view.** Roblox's `FieldOfView` is the up-and-down angle, 1 to 120, default 70. Blender's lens is in
  millimetres and its `angle` is across the wider side. `animkit.export_tracks` converts it. Checked: the same points
  land on the same spots of the screen in Blender and in Roblox, to a third of a pixel.
- **Size.** Roblox's own number is 1 stud = 0.28 m. Our own models don't use metres, so the scale is whatever the model
  was built at: measure one thing in both and use that.
- **Frame rate.** 30 a second in Roblox's Animation Editor and in our Blender files. The code-driven player runs on the
  clock, so the game's frame rate doesn't matter.
- **Loops.** Roblox does not blend the last frame into the first. The last frame must equal the first on every
  channel (`animkit.loop_errors`).
- **A Humanoid moves the character itself.** Walk and run cycles are made on the spot. Never animate
  `HumanoidRootPart` to travel; the bounce of the hips goes on `LowerTorso`.
- **Priority** (who wins on a joint), highest first: Action4, Action3, Action2, Action, Movement, Idle, Core. Roblox's
  default animations are Core, so ours are Idle or higher: idle = Idle, walk/run/fly = Movement, attacks, emotes and
  boss moves = Action or higher.

## What was tested, and what was not

Tested on 2026-11-16 (Blender 5.2.3, Studio in Edit mode):
- every `animkit` function, in a Blender run without a window;
- an FBX written by `animkit.export_fbx`, read back into Blender: bones, the action and the motion were all there;
- a Blender camera and a moving, spinning prop exported and read in Studio: screen positions within 0.0004 of the
  screen's height, the prop's place within 0.0001 studs;
- `Cutscene.play`: events on time, the prop ends where Blender has it, a skip to the end, a loop at double speed, hard
  cuts between two cameras, the camera given back;
- **a real cutscene in a real playtest** (Airplanes' Clockwork Titan entrance, a prototype): 4.01 s at 45 frames a
  second, the camera exact on every frame, a skip, the camera and the HUD given back
  ([cutscenes.md](cutscenes.md), "What the first real one taught us").

Not tested yet (do it the first time one is needed, and write here what happened):
- **an FBX through Studio's own import window.** It needs clicks in Studio. Roblox changed that window in August 2026
  and people reported broken imports of custom rigs for weeks after ([roblox.md](roblox.md) has the settings and
  the workaround);
- the cutscene player in a published game, on a phone and with several players;
- an R15 character animated in Blender, start to finish.
