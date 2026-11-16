"""animkit: helpers for animating in Blender for Roblox. Tested on Blender 5.2.3 (2026-11-16).

Works on Blender 4.4 and newer (slotted actions); older versions fall back to action.fcurves.
Use it from a script run with:  blender --background file.blend --python my_anim.py
or through the Blender MCP:     import sys; sys.path.append(r"<roblox-brain>/tools/blender-anim"); import animkit

What is in here (README.md has the how-to):
    fcurves(obj)                    every F-curve that animates obj (the Blender 5 way)
    assign(obj, action)             give obj an action AND its slot (without the slot nothing moves)
    set_interpolation(obj, mode)    CONSTANT for blocking, BEZIER for the smooth pass
    make_cyclic(obj)                the curves repeat for ever (needed before overlap on a loop)
    overlap(obj, bones, frames)     shift some bones' keys a few frames later (follow-through)
    loop_errors(obj, start, end)    every channel whose last frame doesn't match its first
    close_loop(obj, start, end)     copy the first frame's values onto the last frame
    contact_sheet(path, ...)        one picture with evenly spaced frames, to look at the motion
    export_fbx(path, armature, ...) the FBX settings Roblox wants, one animation per file
    export_tracks(path, tracks, ...) cameras, objects and bones as a Luau table, for modules/Cutscene
"""

import math
import os
import tempfile

import bpy
from mathutils import Matrix

SLOTTED = bpy.app.version >= (4, 4, 0)

# Blender (Z up, a thing's front at -Y) to Roblox (Y up, front at -Z): x, y, z -> -x, z, y. A turn, not a mirror.
# It is the FBX exporter's "Z Forward, Y Up", the setting Roblox's own docs give.
TO_ROBLOX = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
FROM_ROBLOX = TO_ROBLOX.inverted()

# The longest text Studio keeps in one script. export_tracks warns before it.
SOURCE_LIMIT = 200_000

# In export_tracks: "follow whichever camera the scene is using". Bind cameras to timeline markers in Blender
# (Marker > Bind Camera to Markers) and the camera cuts from one to the next; the export writes where the cuts are.
SCENE_CAMERA = "SCENE_CAMERA"


# ---------------------------------------------------------------- actions and curves

def fcurves(obj):
    """Every F-curve that animates obj. Raises if the action has no slot (then nothing moves)."""
    data = obj.animation_data
    if data is None or data.action is None:
        return []
    if not SLOTTED:
        return list(data.action.fcurves)
    if data.action_slot is None:
        raise RuntimeError(f"{obj.name}: action '{data.action.name}' is assigned without a slot, so nothing moves. "
                           "Use animkit.assign(obj, action).")
    from bpy_extras import anim_utils
    bag = anim_utils.action_get_channelbag_for_slot(data.action, data.action_slot)
    return list(bag.fcurves) if bag else []


def assign(obj, action):
    """Give obj this action and a slot of it. On 5.2, `animation_data.action = action` alone leaves the slot empty."""
    data = obj.animation_data or obj.animation_data_create()
    data.action = action
    if SLOTTED and data.action_slot is None:
        suitable = list(data.action_suitable_slots)
        data.action_slot = suitable[0] if suitable else action.slots.new(id_type=obj.id_type, name=obj.name)
    return data


def _wanted(curve, bones):
    if bones is None:
        return True
    return any(curve.data_path.startswith(f'pose.bones["{name}"]') for name in bones)


def set_interpolation(obj, mode="BEZIER", bones=None):
    """CONSTANT = stepped (blocking), LINEAR, BEZIER (smooth; handles become AUTO_CLAMPED: no overshoot)."""
    for curve in fcurves(obj):
        if not _wanted(curve, bones):
            continue
        for key in curve.keyframe_points:
            key.interpolation = mode
            if mode == "BEZIER":
                key.handle_left_type = key.handle_right_type = "AUTO_CLAMPED"
        curve.update()


def make_cyclic(obj, bones=None):
    """Add a Cycles modifier: the curve repeats before its first key and after its last."""
    for curve in fcurves(obj):
        if _wanted(curve, bones) and not any(m.type == "CYCLES" for m in curve.modifiers):
            curve.modifiers.new("CYCLES")


def overlap(obj, bones, frames):
    """Follow-through: move these bones' keys `frames` later (a child trails its parent by 1 to 3 frames).
    On a loop call make_cyclic first, or the shifted start is a hole."""
    for curve in fcurves(obj):
        if not _wanted(curve, bones):
            continue
        for key in curve.keyframe_points:
            key.co.x += frames
            key.handle_left.x += frames
            key.handle_right.x += frames
        curve.update()


def loop_errors(obj, start, end, tolerance=1e-4):
    """Channels whose value on `end` is not the value on `start`: each would pop when Roblox loops the animation.
    Returns [(data_path, index, first, last)]. An empty list is a clean loop."""
    bad = []
    for curve in fcurves(obj):
        first, last = curve.evaluate(start), curve.evaluate(end)
        if abs(first - last) > tolerance:
            bad.append((curve.data_path, curve.array_index, round(first, 5), round(last, 5)))
    return bad


def close_loop(obj, start, end):
    """Key every channel on `end` with its value on `start`. Roblox doesn't blend the last frame into the first."""
    for curve in fcurves(obj):
        curve.keyframe_points.insert(end, curve.evaluate(start), options={"REPLACE"})
        curve.update()


# ---------------------------------------------------------------- looking at the motion

def contact_sheet(path, start=None, end=None, count=10, columns=5, size=320, camera=None, engine=None):
    """Render `count` evenly spaced frames into one PNG (frame numbers stamped on), so the motion can be looked at.
    Returns the frames used, row by row. `engine`: default Workbench (fast, works without lights)."""
    import numpy

    scene = bpy.context.scene
    render = scene.render
    start = scene.frame_start if start is None else start
    end = scene.frame_end if end is None else end
    frames = sorted({round(start + (end - start) * i / max(count - 1, 1)) for i in range(count)})

    keep = (render.engine, render.resolution_x, render.resolution_y, render.resolution_percentage, render.filepath,
            render.image_settings.file_format, render.use_stamp, scene.camera, scene.frame_current)
    if engine is None:
        engine = "BLENDER_WORKBENCH"
    try:
        render.engine = engine
    except TypeError:
        pass  # keeps the scene's own engine
    # The pictures keep the scene's own shape (16:9 for a cutscene), `size` wide.
    height = max(8, round(size * keep[2] / keep[1]))
    render.resolution_x, render.resolution_y = size, height
    render.resolution_percentage = 100
    render.image_settings.file_format = "PNG"
    render.use_stamp = True
    for name in ("date", "time", "render_time", "camera", "lens", "filename", "scene", "marker", "note", "memory",
                 "hostname", "frame_range", "sequencer_strip"):
        if hasattr(render, "use_stamp_" + name):
            setattr(render, "use_stamp_" + name, False)
    render.use_stamp_frame = True
    render.stamp_font_size = max(12, size // 14)
    if camera is not None:
        scene.camera = camera

    rows = math.ceil(len(frames) / columns)
    sheet = numpy.zeros((rows * height, columns * size, 4), dtype=numpy.float32)
    sheet[..., 3] = 1
    folder = tempfile.mkdtemp(prefix="animkit_")
    for index, frame in enumerate(frames):
        scene.frame_set(frame)
        render.filepath = os.path.join(folder, f"f{frame:05d}.png")
        bpy.ops.render.render(write_still=True)
        image = bpy.data.images.load(render.filepath)
        pixels = numpy.empty(size * height * 4, dtype=numpy.float32)
        image.pixels.foreach_get(pixels)
        bpy.data.images.remove(image)
        row, column = divmod(index, columns)
        top = (rows - 1 - row) * height  # image rows run bottom to top
        sheet[top:top + height, column * size:(column + 1) * size] = pixels.reshape(height, size, 4)

    out = bpy.data.images.new("animkit_sheet", columns * size, rows * height, alpha=True)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw = path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)

    (render.engine, render.resolution_x, render.resolution_y, render.resolution_percentage, render.filepath,
     render.image_settings.file_format, render.use_stamp, scene.camera) = keep[:8]
    scene.frame_set(keep[8])
    return frames


# ---------------------------------------------------------------- cameras

def set_vertical_fov(camera, degrees, frame=None):
    """Give a camera Roblox's kind of field of view: the up-and-down angle (Roblox's FieldOfView, 1 to 120).
    The camera is set to fit by height, so the angle stays the same on a wide screen and on a tall phone, as it does
    in Roblox. `frame`: also key it there (for a zoom)."""
    data = camera.data
    data.sensor_fit = "VERTICAL"
    data.lens = data.sensor_height / 2 / math.tan(math.radians(degrees) / 2)
    if frame is not None:
        data.keyframe_insert("lens", frame=frame)


def look_at(camera, target):
    """Keep a camera pointed at an object (an Empty you can animate), its top up. The export bakes it."""
    constraint = camera.constraints.new("TRACK_TO")
    constraint.target = target
    constraint.track_axis = "TRACK_NEGATIVE_Z"
    constraint.up_axis = "UP_Y"
    return constraint


# ---------------------------------------------------------------- FBX for Roblox's Animation Editor

def export_fbx(path, armature, meshes=(), start=None, end=None, forward="Z"):
    """One animation (the armature's current action) in one FBX, with the settings Roblox's docs give.
    `forward="Z"` is Roblox's "Z Forward"; Blender's own default is "-Z" (the rig then faces the other way)."""
    scene = bpy.context.scene
    if armature.animation_data is None or armature.animation_data.action is None:
        raise RuntimeError(f"{armature.name} has no action: the FBX would hold one frozen frame")
    fcurves(armature)  # raises when the slot is missing
    if start is not None:
        scene.frame_start = start
    if end is not None:
        scene.frame_end = end
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    for obj in bpy.context.view_layer.objects:
        obj.select_set(False)
    for obj in (armature, *meshes):
        obj.select_set(True)
    bpy.context.view_layer.objects.active = armature
    clash = {m.name for m in meshes} & {b.name for b in armature.data.bones}
    if clash:
        raise RuntimeError(f"a mesh and a bone share a name (Roblox may drop the bone): {sorted(clash)}")
    bpy.ops.export_scene.fbx(
        filepath=path,
        use_selection=True,
        object_types={"ARMATURE", "MESH"},
        apply_scale_options="FBX_SCALE_UNITS",  # "Apply Scalings: FBX Units Scale"
        axis_forward=forward,
        axis_up="Y",
        add_leaf_bones=False,
        bake_anim=True,
        bake_anim_use_all_bones=True,
        bake_anim_use_nla_strips=False,
        bake_anim_use_all_actions=False,
        bake_anim_force_startend_keying=False,
        bake_anim_step=1.0,
        bake_anim_simplify_factor=0.0,
        path_mode="COPY",
        embed_textures=True,
    )
    return path


# ---------------------------------------------------------------- tracks for modules/Cutscene

def _world(target, depsgraph):
    """World matrix of an object, or of (armature, "BoneName")."""
    if isinstance(target, (tuple, list)):
        armature = target[0].evaluated_get(depsgraph)
        return armature.matrix_world @ armature.pose.bones[target[1]].matrix
    return target.evaluated_get(depsgraph).matrix_world.copy()


def _numbers(values, digits):
    return ", ".join(f"{round(v, digits):g}" for v in values)


def export_tracks(path, tracks, start=None, end=None, origin=None, step=1, scale=1.0):
    """Write cameras, objects and bones as a Luau module that modules/Cutscene plays. No upload, no Animation asset.

    tracks: {"Camera": camera_object, "Door": door_object, "Claw": (armature, "ClawBone")}
            A camera also gets its field of view per sample (Roblox's vertical FieldOfView, in degrees).
            {"Camera": animkit.SCENE_CAMERA} follows the scene's camera, so cameras bound to markers give hard
            cuts (the player doesn't blend across a cut).
    origin: an object (an Empty) that stands for a part in the Roblox map; everything is written relative to it,
            with its front at Blender -Y. None = the Blender world origin.
    step:   write every `step`th frame (2 = half the text; the player blends between samples).
    scale:  studs per Blender unit. Roblox's own number is 1 stud = 0.28 m (scale 3.571 for a scene in metres).
    Timeline markers between start and end become events: a marker "Boom" or "Sound:crash" -> name, value
    (markers that only switch the camera are left out).
    Returns the number of samples.
    """
    scene = bpy.context.scene
    start = scene.frame_start if start is None else start
    end = scene.frame_end if end is None else end
    fps = scene.render.fps / scene.render.fps_base
    frames = list(range(start, end + 1, step))
    if frames[-1] != end:
        frames.append(end)  # the last sample is always the last frame
        if (end - start) % step:
            raise ValueError(f"step {step} doesn't divide {end - start} frames: the samples wouldn't be evenly spaced")
    keep = scene.frame_current
    out = {name: {"cf": [], "fov": [], "cuts": []} for name in tracks}
    previous = {}
    shot = {}
    for sample, frame in enumerate(frames, start=1):
        scene.frame_set(frame)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        base = _world(origin, depsgraph).inverted() if origin is not None else Matrix.Identity(4)
        for name, target in tracks.items():
            if isinstance(target, str):
                if target != SCENE_CAMERA or scene.camera is None:
                    raise ValueError(f"track {name}: give an object, (armature, bone name) or animkit.SCENE_CAMERA")
                target = scene.camera
                if shot.get(name) not in (None, target):
                    out[name]["cuts"].append(sample)  # this sample is the first of a new shot
                    previous.pop(name, None)
                shot[name] = target
            local = base @ _world(target, depsgraph)
            is_camera = not isinstance(target, (tuple, list)) and target.type == "CAMERA"
            # A Blender camera already looks down its own -Z with +Y up, like Roblox's. Everything else has its
            # front at -Y, so its own axes are turned too.
            converted = TO_ROBLOX @ local if is_camera else TO_ROBLOX @ local @ FROM_ROBLOX
            position = converted.translation * scale
            quaternion = converted.to_3x3().normalized().to_quaternion()
            last = previous.get(name)
            if last is not None and quaternion.dot(last) < 0:
                quaternion.negate()  # the same turn; keeps neighbours close for blending
            previous[name] = quaternion.copy()
            out[name]["cf"].extend((position.x, position.y, position.z,
                                    quaternion.x, quaternion.y, quaternion.z, quaternion.w))
            if is_camera:
                render = scene.render
                projection = target.evaluated_get(depsgraph).calc_matrix_camera(
                    depsgraph, x=render.resolution_x, y=render.resolution_y,
                    scale_x=render.pixel_aspect_x, scale_y=render.pixel_aspect_y)
                out[name]["fov"].append(math.degrees(2 * math.atan(1 / projection[1][1])))
    scene.frame_set(keep)

    rate = fps / step
    lines = [
        f"-- Made by roblox-brain/tools/blender-anim (animkit.export_tracks), Blender {bpy.app.version_string}, from",
        f"-- {os.path.basename(bpy.data.filepath) or 'an unsaved file'}, frames {start}-{end}. Don't edit: export it again.",
        "-- cf: x, y, z, qx, qy, qz, qw for each sample, relative to the origin. Played by modules/Cutscene.",
        "return {",
        f"\trate = {rate:g}, -- samples a second",
        f"\tcount = {len(frames)},",
        f"\tlength = {(len(frames) - 1) / rate:g}, -- seconds",
        "\ttracks = {",
    ]
    for name, data in out.items():
        lines.append(f'\t\t["{name}"] = {{')
        lines.append(f"\t\t\tcf = {{ {_numbers(data['cf'], 4)} }},")
        if data["fov"]:
            lines.append(f"\t\t\tfov = {{ {_numbers(data['fov'], 3)} }},")
        if data["cuts"]:
            cuts = ", ".join(f"[{sample}] = true" for sample in data["cuts"])
            lines.append(f"\t\t\tcuts = {{ {cuts} }}, -- samples that start a new shot: no blending into them")
        lines.append("\t\t},")
    lines.append("\t},")
    lines.append("\tevents = {")
    for marker in sorted(scene.timeline_markers, key=lambda m: m.frame):
        if start <= marker.frame <= end and marker.camera is None:
            name, _, value = marker.name.partition(":")
            lines.append(f'\t\t{{ time = {(marker.frame - start) / fps:g}, name = "{name}", value = "{value}" }},')
    lines.append("\t},")
    lines.append("}")
    text = "\n".join(lines) + "\n"
    if len(text) > SOURCE_LIMIT * 0.9:
        print(f"animkit WARNING: {len(text):,} characters; Studio keeps about {SOURCE_LIMIT:,} in one script. "
              "Use a bigger step, or split the cutscene into shots.")
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)
    return len(frames)
