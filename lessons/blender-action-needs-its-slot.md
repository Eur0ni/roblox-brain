# Blender 5: an action without its slot moves nothing, and `action.fcurves` is gone

**What happened:** testing animation scripts on Blender 5.2.3 (2026-11-16). A hand-made action given to an object
with `obj.animation_data.action = action` did nothing: the object stood still on every frame, with no error.
`animation_data.action_slot` was `None`. And any older script that reads `action.fcurves`, `action.groups` or
`action.id_root` crashes: they were removed in 5.0.

**Why:** since Blender 4.4 an action holds one "slot" per thing it animates, and an object uses an action AND one of
its slots. Blender's notes say giving the action also picks a slot when it can; in our test it didn't.

**Fix:**
- The safe way is `keyframe_insert` (set the value, then `thing.keyframe_insert("location", frame=10)`): it makes
  and assigns the action, the slot and the curves by itself.
- When giving an existing action to an object, set the slot too:
  `data.action_slot = data.action_suitable_slots[0]`.
- Curves: `bpy_extras.anim_utils.action_get_channelbag_for_slot(action, slot).fcurves`.
- `tools/blender-anim/animkit.py` has all three: `assign(obj, action)`, `fcurves(obj)` (it raises when the slot is
  missing, so the mistake is loud).

**Rule:** in Blender 4.4 and newer, an action always goes with its slot, and curves come from the slot's
channelbag. After assigning, step to a frame and check that the thing really moved.
