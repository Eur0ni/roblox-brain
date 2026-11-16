# Self-test for animkit: run it after a Blender update. Every TEST line should look like the ones in README.md.
# Run: blender --background --factory-startup --python selftest.py -- <an empty folder for the output>
import math
import os
import sys

import bpy
from bpy_extras import object_utils
from mathutils import Euler, Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import animkit

OUT = sys.argv[sys.argv.index("--") + 1]
os.makedirs(OUT, exist_ok=True)
scene = bpy.context.scene
scene.render.fps = 30
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
scene.frame_start, scene.frame_end = 1, 61
SCALE = 2.0

# the origin: an Empty, moved and turned
origin = bpy.data.objects.new("Origin", None)
origin.location = (3, -2, 1)
origin.rotation_euler = Euler((0, 0, math.radians(40)))
scene.collection.objects.link(origin)

# a camera that moves, turns and zooms
cam_data = bpy.data.cameras.new("Cam")
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
for frame, loc, rot, lens in [
    (1, (8, -10, 4), (math.radians(75), 0, math.radians(30)), 35),
    (31, (2, -12, 6), (math.radians(65), math.radians(8), math.radians(5)), 50),
    (61, (-5, -9, 3), (math.radians(80), 0, math.radians(-25)), 70),
]:
    cam.location, cam.rotation_euler, cam_data.lens = loc, Euler(rot), lens
    cam.keyframe_insert("location", frame=frame)
    cam.keyframe_insert("rotation_euler", frame=frame)
    cam_data.keyframe_insert("lens", frame=frame)

# a cube that moves and spins
bpy.ops.mesh.primitive_cube_add(size=1.5, location=(0, 0, 1))
cube = bpy.context.object
cube.name = "Crate"
for frame, loc, rot in [(1, (0, 0, 1), (0, 0, 0)), (31, (1, 2, 3), (0.4, 0.2, 1.5)), (61, (0, 0, 1), (0, 0, 3.1))]:
    cube.location, cube.rotation_euler = loc, Euler(rot)
    cube.keyframe_insert("location", frame=frame)
    cube.keyframe_insert("rotation_euler", frame=frame)

# a rig: Root > Arm > Hand, a looping wave
arm_data = bpy.data.armatures.new("RigData")
rig = bpy.data.objects.new("Rig", arm_data)
rig.location = (-3, 1, 0)
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")
prev = None
for i, name in enumerate(["Root", "Arm", "Hand"]):
    bone = arm_data.edit_bones.new(name)
    bone.head, bone.tail, bone.parent = (0, 0, i), (0, 0, i + 1), prev
    prev = bone
bpy.ops.object.mode_set(mode="POSE")
for name in ("Arm", "Hand"):
    pb = rig.pose.bones[name]
    pb.rotation_mode = "XYZ"
    for frame, angle in [(1, 0.0), (16, 0.6), (31, 0.0), (46, -0.6), (61, 0.1)]:  # 0.1: a loop error on purpose
        pb.rotation_euler = Euler((angle, 0, 0))
        pb.keyframe_insert("rotation_euler", frame=frame)
bpy.ops.object.mode_set(mode="OBJECT")
scene.timeline_markers.new("Boom", frame=31)
scene.timeline_markers.new("Sound:crash", frame=46)

print("TEST fcurves cam/cube/rig:", len(animkit.fcurves(cam)), len(animkit.fcurves(cube)), len(animkit.fcurves(rig)))
errors = animkit.loop_errors(rig, 1, 61)
print("TEST loop_errors before:", errors)
animkit.close_loop(rig, 1, 61)
print("TEST loop_errors after close_loop:", animkit.loop_errors(rig, 1, 61))
animkit.set_interpolation(rig, "CONSTANT")
print("TEST stepped: Arm x at 8 =", round(animkit.fcurves(rig)[0].evaluate(8), 3), "(0 = held)")
animkit.set_interpolation(rig, "BEZIER")
print("TEST bezier: Arm x at 8 =", round(animkit.fcurves(rig)[0].evaluate(8), 3))
animkit.make_cyclic(rig)
animkit.overlap(rig, ["Hand"], 3)
hand = [c for c in animkit.fcurves(rig) if "Hand" in c.data_path and c.array_index == 0][0]
arm = [c for c in animkit.fcurves(rig) if "Arm" in c.data_path and c.array_index == 0][0]
print("TEST overlap: Arm peak at 16 =", round(arm.evaluate(16), 3), "| Hand at 16 =", round(hand.evaluate(16), 3),
      "| Hand at 19 =", round(hand.evaluate(19), 3))
print("TEST loop_errors after overlap on a cyclic curve:", animkit.loop_errors(rig, 1, 61))

# assign(): a hand-made action
act = bpy.data.actions.new("Spin")
other = bpy.data.objects.new("Other", None)
scene.collection.objects.link(other)
other.rotation_euler = (0, 0, 1)
other.keyframe_insert("rotation_euler", frame=1)
made = other.animation_data.action
other2 = bpy.data.objects.new("Other2", None)
scene.collection.objects.link(other2)
animkit.assign(other2, made)
print("TEST assign: slot =", other2.animation_data.action_slot.identifier, "| curves:", len(animkit.fcurves(other2)))

# contact sheet
frames = animkit.contact_sheet(os.path.join(OUT, "sheet.png"), count=10, columns=5, size=240)
print("TEST contact_sheet frames:", frames, "exists:", os.path.exists(os.path.join(OUT, "sheet.png")))

# tracks
count = animkit.export_tracks(os.path.join(OUT, "TestScene.luau"),
                              {"Camera": cam, "Crate": cube, "Hand": (rig, "Hand")},
                              origin=origin, step=2, scale=SCALE)
print("TEST export_tracks samples:", count, "chars:", os.path.getsize(os.path.join(OUT, "TestScene.luau")))

# what Blender itself sees: fixed points on the screen, for the check in Roblox
points = [Vector(p) for p in [(0, 0, 0), (2, 1, 3), (-3, 4, 1), (1, -2, 0.5), (-1, 2, 5)]]
aspect = scene.render.resolution_x / scene.render.resolution_y
lines = ["return {", f"\taspect = {aspect:g},", "\tpoints = {"]
for p in points:
    local = animkit.TO_ROBLOX @ (origin.matrix_world.inverted() @ p) * SCALE
    lines.append(f"\t\tVector3.new({local.x:.5f}, {local.y:.5f}, {local.z:.5f}),")
lines.append("\t},")
lines.append("\tframes = {")
for frame in (1, 16, 31, 47, 61):  # 16 and 47... 47 is a blended sample at step 2 (frames 1,3,5..): 47 is a sample; 16 is between
    scene.frame_set(frame)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    row = []
    for p in points:
        v = object_utils.world_to_camera_view(scene, cam, p)
        row.append(f"{(v.x - 0.5) * aspect:.5f}, {v.y - 0.5:.5f}, {v.z * SCALE:.4f}")
    crate = animkit.TO_ROBLOX @ (origin.matrix_world.inverted() @ cube.evaluated_get(depsgraph).matrix_world.translation) * SCALE
    # the crate's own +X axis (Blender) is Roblox -X of the part; its top (+Z) is Roblox +Y
    top = (origin.matrix_world.inverted() @ cube.evaluated_get(depsgraph).matrix_world).to_3x3() @ Vector((0, 0, 1))
    top = animkit.TO_ROBLOX.to_3x3() @ top
    lines.append(f"\t\t{{ time = {(frame - 1) / 30:.5f}, screen = {{ {', '.join(row)} }}, "
                 f"crate = Vector3.new({crate.x:.4f}, {crate.y:.4f}, {crate.z:.4f}), "
                 f"crateUp = Vector3.new({top.x:.4f}, {top.y:.4f}, {top.z:.4f}) }},")
lines += ["\t},", "}"]
with open(os.path.join(OUT, "Expected.luau"), "w", newline="\n") as handle:
    handle.write("\n".join(lines) + "\n")

# FBX: export the rig, then read it back in an empty scene
fbx = os.path.join(OUT, "wave.fbx")
before = {f: round(rig.pose.bones["Arm"].matrix_basis.to_euler().x, 3) for f in (1, 16, 31) if not scene.frame_set(f)}
animkit.export_fbx(fbx, rig, start=1, end=61)
print("TEST fbx written:", os.path.getsize(fbx), "bytes | Arm x before:", before)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=fbx)
scene = bpy.context.scene
back = next(o for o in bpy.data.objects if o.type == "ARMATURE")
print("TEST fbx back: bones", [b.name for b in back.data.bones], "| actions", [a.name for a in bpy.data.actions],
      "| slot", back.animation_data.action_slot and back.animation_data.action_slot.identifier)
after = {}
for f in (1, 16, 31):
    scene.frame_set(f)
    bone = back.pose.bones["Arm"]
    q = bone.matrix_basis.to_quaternion()
    after[f] = round(q.angle, 3)
print("TEST fbx back: Arm turn angle at 1/16/31:", after, "| range", tuple(back.animation_data.action.frame_range),
      "| rig scale", tuple(round(s, 3) for s in back.scale), "| rig rot", tuple(round(a, 3) for a in back.rotation_euler))
