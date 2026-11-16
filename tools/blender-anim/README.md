# blender-anim: animating in Blender for Roblox, from a script

`animkit.py` is one file of helpers for Blender 4.4 and newer (tested on 5.2.3, 2026-11-16). It hides the Blender 5
animation API, checks loops, makes a picture Claude can look at, writes the FBX Roblox wants, and writes cameras and
props as a Luau table for [modules/Cutscene](../../modules/Cutscene/). Background: [animation/](../../animation/).

## Use
In a script run with `blender --background file.blend --python my_anim.py`, or through the Blender MCP:
```python
import sys
sys.path.append(r"C:\Users\<you>\Documents\RobloxGames\roblox-brain\tools\blender-anim")
import animkit
```

| Function | What it does |
|---|---|
| `fcurves(obj)` | Every curve that animates `obj`, on any Blender version. Raises if the action has no slot |
| `assign(obj, action)` | Gives `obj` an action **and its slot** (without the slot nothing moves, with no error) |
| `set_interpolation(obj, "CONSTANT" / "LINEAR" / "BEZIER", bones=None)` | Held poses for blocking, curves for the smooth pass |
| `make_cyclic(obj)` | The curves repeat for ever (do it before `overlap` on a loop) |
| `overlap(obj, ["Hand", "Tail2"], 3)` | Those bones' keys 3 frames later: follow-through |
| `loop_errors(obj, start, end)` | The channels whose last frame isn't their first. `[]` = a clean loop |
| `close_loop(obj, start, end)` | Keys the last frame with the first frame's values |
| `contact_sheet(path, count=10, columns=5, size=320, camera=None)` | Evenly spaced frames in one PNG, frame numbers on them, in the scene's own shape (set the render size to 1280 x 720 for a cutscene). Workbench render, about a second a frame |
| `set_vertical_fov(camera, degrees, frame=None)` | Roblox's kind of field of view (up and down) on a Blender camera, the same on any screen shape; `frame` keys it, for a zoom |
| `look_at(camera, target)` | Keeps a camera pointed at an Empty you can move; the horizon stays level |
| `export_fbx(path, armature, meshes=(), start=None, end=None)` | One animation in one FBX with Roblox's settings; stops if a mesh and a bone share a name |
| `export_tracks(path, tracks, start, end, origin, step, scale)` | Cameras, objects and bones as a Luau module |

## export_tracks
```python
animkit.export_tracks(
    r"C:\...\Airplanes\src\shared\Cutscenes\BossIntro.luau",
    {"Camera": animkit.SCENE_CAMERA,      # or one camera object
     "Gate": bpy.data.objects["Gate"],
     "Claw": (rig, "Claw")},              # a bone
    origin=bpy.data.objects["Origin"],    # an Empty: a known part of the map, its front at -Y
    step=2,                               # every 2nd frame; the player blends in between
    scale=1.0)                            # studs per Blender unit
```
- Everything is written relative to the origin, turned into Roblox's axes (`x, y, z` to `-x, z, y`).
- A camera also gets Roblox's `FieldOfView` per sample, worked out from the lens and the render size.
- `SCENE_CAMERA` follows the scene's camera: cameras bound to timeline markers give hard cuts.
- Other timeline markers become events: `Boom` or `Sound:roar` (name, value).
- Scale and stretch are not written: only where a thing is and how it is turned.
- It warns when the file nears the 200,000 characters Studio keeps in one script.

## sheet.py: game pictures into one sheet
For pictures captured in a playtest (the Studio MCP's `screen_capture` saves them as files):
`blender --background --factory-startup --python sheet.py -- out.png <columns> <width of each> a.jpg b.jpg ...`

## Self-test (after a Blender update)
`blender --background --factory-startup --python selftest.py -- <an empty folder>` builds a small scene and runs every
function. On Blender 5.2.3 it printed:
```
TEST fcurves cam/cube/rig: 6 6 6
TEST loop_errors before: [('pose.bones["Arm"].rotation_euler', 0, 0.0, 0.1), ('pose.bones["Hand"].rotation_euler', 0, 0.0, 0.1)]
TEST loop_errors after close_loop: []
TEST stepped: Arm x at 8 = 0.0 (0 = held)
TEST bezier: Arm x at 8 = 0.27
TEST overlap: Arm peak at 16 = 0.6 | Hand at 16 = 0.566 | Hand at 19 = 0.6
TEST loop_errors after overlap on a cyclic curve: []
TEST assign: slot = OBOther | curves: 3
TEST contact_sheet frames: [1, 8, 14, 21, 28, 34, 41, 48, 54, 61] exists: True
TEST export_tracks samples: 31 chars: 6138
TEST fbx back: bones ['Root', 'Arm', 'Hand'] | actions ['Rig|Scene'] | slot OBSlot
TEST fbx back: Arm turn angle at 1/16/31: {1: 0.0, 16: 0.596, 31: 0.06} | range (2.0, 62.0) ...
```
(The FBX comes back one frame later, 2 to 62: the format counts from 0.) It also writes `Expected.luau`: where five
points land on Blender's screen, to compare in Studio after a change to the axis or field-of-view sums.

## Tested
A scene with a moved and turned origin, a camera that moves, turns and zooms, a spinning box and a bone: the same
five points landed on the same spots of the screen in Blender and in Roblox (worst 0.0004 of the screen's height), the
box within 0.0001 studs. The FBX was read back into Blender with its bones and motion. Not tested: that FBX through
Studio's own import window ([animation/roblox.md](../../animation/roblox.md)).
