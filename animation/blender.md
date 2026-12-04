# Animating from a Blender script

Everything here was run on Blender 5.2.3 on 2026-11-16 unless it says "docs". The helper is
[tools/blender-anim](../tools/blender-anim/) (`animkit.py`): use it instead of writing these by hand.

## Check the version first
`bpy.app.version`. The animation API changed in 4.4 (slotted actions) and again in 5.0 (the old way was removed).

## The Blender 5 way (slotted actions)
An Action now holds **slots** (one per thing it animates), **layers**, **strips** and **channelbags** (the curves of
one slot). What that means for a script:

- `keyframe_insert` still does everything by itself: set the value, then
  `bone.keyframe_insert("rotation_euler", frame=12)`. It makes the action (`<Object>Action`), the slot (`OB<Object>`),
  the layer, the strip and the curves, and assigns them. This is the easy, safe way.
- **`action.fcurves`, `action.groups` and `action.id_root` are gone** (5.0). Get the curves like this:
  ```python
  from bpy_extras import anim_utils
  data = obj.animation_data
  bag = anim_utils.action_get_channelbag_for_slot(data.action, data.action_slot)   # None if there is none
  for curve in bag.fcurves: ...
  ```
  `animkit.fcurves(obj)` does it, and falls back to `action.fcurves` before 4.4.
- **An action without its slot moves nothing.** `obj.animation_data.action = action` alone left `action_slot` empty
  in our test, and the object stood still with no error. Also set
  `obj.animation_data.action_slot = obj.animation_data.action_suitable_slots[0]`, or use `animkit.assign(obj, action)`
  (lesson: `blender-action-needs-its-slot`).
- Building an action by hand (rarely needed):
  ```python
  action = bpy.data.actions.new("Spin")
  slot = action.slots.new(id_type="OBJECT", name="Cube")
  strip = action.layers.new("Layer").strips.new(type="KEYFRAME")
  bag = strip.channelbag(slot, ensure=True)
  curve = bag.fcurves.new("location", index=2, group_name="Object Transforms")   # group_name, not action_group
  ```
  Or `anim_utils.action_ensure_channelbag_for_slot(action, slot)` for the layer, strip and bag in one call.
- New keys are `BEZIER` with `AUTO_CLAMPED` handles. Other choices: `CONSTANT` (held), `LINEAR`, and easing kinds
  (`SINE`, `QUAD`, `CUBIC`, `BACK`, `BOUNCE`, `ELASTIC` ...) on `keyframe_point.interpolation`.
- `curve.evaluate(frame)` gives a channel's value on any frame: use it for checks instead of stepping the scene.
- Also changed in 5.0 (docs): a bone is hidden through its pose bone (`pose.bones[...].hide`); `select` moved off
  `Bone`; in the Dope Sheet use `context.active_action`.
- Other Blender 5 traps we already hit: `blender5-compositor-and-resets`.

Good habits: `bpy.data.objects.get(name)` and check for `None`; never keep Blender data across
`read_factory_settings`; run without a window with
`blender --background file.blend --python script.py -- <your arguments>`.

## The checks (run them every time)
```python
import sys; sys.path.append(r"<RobloxGames>/roblox-brain/tools/blender-anim")
import animkit

animkit.loop_errors(rig, 1, 61)        # [] = the loop is clean; else the channels that pop
animkit.close_loop(rig, 1, 61)         # key the last frame with the first frame's values
animkit.contact_sheet(r"C:\...\sheet.png", count=10, columns=5, size=320)   # then look at the picture
```
For follow-through on a loop: `animkit.make_cyclic(rig)` then `animkit.overlap(rig, ["Hand", "Tail3"], 3)`. The
curves repeat for ever, so shifting a child's keys 3 frames later leaves no hole, and the export bakes it.

**A video preview in Blender 5:** `image_settings.file_format = "FFMPEG"` alone fails (enum "FFMPEG" not found):
set `image_settings.media_type = "VIDEO"` first, then `file_format = "FFMPEG"`, and set `media_type = "IMAGE"` again
before the next still (`render_banner_v3.py` in Tidewright, 2026-12-04).

## Exporting an FBX for Roblox's Animation Editor
`animkit.export_fbx(path, armature, meshes, start, end)` sets all of this:

| Setting (window name) | Python | Value | Source |
|---|---|---|---|
| Limit to Selected Objects | `use_selection` | on | Roblox docs |
| Apply Scalings | `apply_scale_options` | `FBX_SCALE_UNITS` ("FBX Units Scale") | Roblox docs |
| Forward / Up | `axis_forward`, `axis_up` | `Z` / `Y` | Roblox docs (Blender's default is `-Z`) |
| Add Leaf Bones | `add_leaf_bones` | off (Blender's default is on) | Roblox docs |
| Bake Animation | `bake_anim` | on | Roblox docs |
| NLA Strips | `bake_anim_use_nla_strips` | off (default on) | Roblox docs |
| All Actions | `bake_anim_use_all_actions` | off (default on) | Roblox docs |
| Force Start/End Keyframes | `bake_anim_force_startend_keying` | off (default on) | Roblox docs |
| Simplify | `bake_anim_simplify_factor` | 0 (default 1) | Roblox docs |
| Path Mode, Embed Textures | `path_mode`, `embed_textures` | `COPY`, on | Roblox docs (only matters with a mesh) |

Before it:
- Apply rotation and scale on the armature and meshes (Ctrl+A). Bones: scale 1, no leftover rotation.
- The action is on the armature, with its slot.
- The timeline's start and end cover every key: the export bakes that range, constraints and IK included (Roblox
  reads only bone motion).
- **One animation per file.** A file with several actions usually imports only the first.
- No mesh may share a name with a bone (Roblox may drop the bone). `export_fbx` stops if one does.
- At most 4 bones pull on one vertex; nothing is weighted to the root bone; the root sits at 0, 0, 0 (Roblox docs).

Read back into Blender, our test file kept its bones and motion; the frames came back one later (2 to 62 for 1 to
61), which is the FBX format counting from 0, not a fault.

## Starting from Roblox's own rig
Don't rebuild R15. In Studio: Avatar tab, Rig Generator, insert the rig. Get that same rig into Blender (we haven't
done this step yet: Roblox's docs offer rig files to download, and the community add-on below sends a rig over) and
animate that exact rig. Keep every bone name: `HumanoidRootPart`, `LowerTorso`, `UpperTorso`, `Head`, and on each side `UpperArm`, `LowerArm`, `Hand`,
`UpperLeg`, `LowerLeg`, `Foot`.

## Community tools (not tried by us)
- **RBXMonkey** (by CAUTIONED; it was "Blender Animations (ultimate edition)"): a free Studio plugin plus a Blender
  add-on. It sends a Roblox rig to Blender and the animation back as keyframes, without the FBX window. People with
  broken FBX imports in 2026 said this route still showed their animation correctly. Worth trying first if the FBX
  import fights back. Scan it like any plugin before use.
- **Moon Animator 2**: animating (and camera moves) inside Studio. By hand only: Claude can't drive it.
