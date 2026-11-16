---
name: roblox-animation
description: Roblox projects only. Use when making or fixing an animation or a cutscene for a Roblox game - animating a character, pet, boss, plane or prop in Blender (by script or the Blender MCP), a walk, idle, attack or flap, a camera move or cutscene, exporting FBX from Blender, importing an animation into Roblox Studio, or working out why an animation won't play, loop or show for other players. Not for non-Roblox projects.
---

# Animations and cutscenes for Roblox

The knowledge is in `roblox-brain/animation/` (next to the game folders). Read the file for the step you are on;
don't work from memory, Blender's and Roblox's animation tools both changed in 2026.

| Step | Read |
|---|---|
| Choosing how to do it | `animation/README.md` (the route table and the facts) |
| Making it look good | `animation/craft.md` |
| Writing the Blender script | `animation/blender.md`, and use `tools/blender-anim/animkit.py` |
| Import, play, "it won't play" | `animation/roblox.md` |
| A camera move or a cutscene | `animation/cutscenes.md`, `modules/Cutscene` |

## The order of work
1. **Say the plan in one line each:** what moves, loop or once, how long, where it is seen from, the route.
   - Bones and a Humanoid, or a skinned mesh: an Animation asset (FBX, Studio's import window, publish under the
     game's owner). The person must do the clicks in Studio.
   - A model of separate pieces, or the camera: code-driven (data + a small player). No upload. Prefer this when
     both work.
2. **Big visual work gets a prototype first** and waits for the person's yes (a contact sheet is enough to show).
3. **Blender:** check `bpy.app.version`. Key poses first, held; then timing; then smooth; then polish
   (`craft.md`). Use `animkit` for curves: in Blender 5 `action.fcurves` is gone and an action without its slot
   moves nothing.
4. **Look at it** after every pass: `animkit.contact_sheet(...)`, then read the picture. A loop:
   `animkit.loop_errors` must be `[]`.
5. **Export:** `animkit.export_fbx` (an Animation asset) or `animkit.export_tracks` (camera and props, played by
   `modules/Cutscene`).
6. **In the game:** test in a playtest, at real speed, from the player's camera. Check it shows for other players
   if it should, that a loop has no jump, and that a cutscene gives the camera and the HUD back when skipped.
7. **Report:** the file, frame range, frame rate, loop or once, priority, and the contact sheet. Say what you could
   not check (how it feels is the person's call).

## Never
- Turn a rig by hand to fix the axes: the export does it (`Z Forward`, `Y Up`).
- Animate `HumanoidRootPart` to travel: cycles are made on the spot.
- Open a game with a cutscene, or make one that can't be skipped.
- Call an animation done from "no error": look at the frames.

## When you learn something new
Add it to `roblox-brain/animation/` (and a lesson if it cost time), most of all the first real FBX import through
Studio's window and the first cutscene in a published game: neither was tested when this was written (2026-11-16).
A first cutscene was made and played in a Studio playtest the same day: copy `Airplanes/prototypes/titan-intro/` and
read "What the first real one taught us" in `animation/cutscenes.md`.
