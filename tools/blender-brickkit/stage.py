# Scene helpers shared by every model script: the "stage" backdrop look (dark purple, soft
# light from the upper left, 3/4 camera from the upper right), a trail preview and .glb export.
import bpy
import math
from mathutils import Vector

from brickkit import hex_linear

PREVIEW = "Preview (not exported)"


def collection(name: str):
    col = bpy.data.collections.get(name)
    if col:
        for obj in list(col.objects):
            bpy.data.objects.remove(obj, do_unlink=True)
    else:
        col = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(col)
    return col


def clear_default_scene():
    for name in ("Cube", "Light", "Camera"):
        obj = bpy.data.objects.get(name)
        if obj:
            bpy.data.objects.remove(obj, do_unlink=True)


def setup_stage(target_size: float):
    scene = bpy.context.scene
    col = collection(PREVIEW)
    for engine in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            scene.render.engine = engine
            break
        except TypeError:
            pass
    world = scene.world or bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (*hex_linear("2E2A40"), 1.0)
    bg.inputs["Strength"].default_value = 1.0
    try:  # punchy toy colours instead of the washed-out default view
        scene.view_settings.view_transform = "Standard"
    except TypeError:
        pass

    sun = bpy.data.lights.new("Key", "SUN")
    sun.energy = 4.5
    sun.angle = math.radians(25)  # soft shadows
    key = bpy.data.objects.new("Key", sun)
    key.rotation_euler = (math.radians(40), 0, math.radians(-35))  # from the upper left
    col.objects.link(key)
    fill_data = bpy.data.lights.new("Fill", "SUN")
    fill_data.energy = 1.2
    fill_data.angle = math.radians(60)
    fill = bpy.data.objects.new("Fill", fill_data)
    fill.rotation_euler = (math.radians(70), 0, math.radians(150))  # weak light from behind
    col.objects.link(fill)

    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = target_size * 1.5
    cam = bpy.data.objects.new("Cam", cam_data)
    direction = Vector((1.0, -1.0, 0.9)).normalized()  # upper right, 3/4 view
    cam.location = direction * target_size * 3
    cam.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
    col.objects.link(cam)
    scene.camera = cam
    scene.render.resolution_x = 1200
    scene.render.resolution_y = 900
    return col


def trail_preview(col, width: float, length: float, z: float, back_y: float, colors, start_alpha=0.7):
    """A ribbon like the Roblox Trail: full width at the plane, thin and faded at the end."""
    import bmesh
    bm = bmesh.new()
    steps = 12
    rows = []
    for i in range(steps + 1):
        t = i / steps
        w = width * (1 - t) + width * 0.15 * t
        y = back_y - length * t
        zz = z - 0.6 * t * t  # sags a little as it trails behind
        rows.append((bm.verts.new((-w / 2, y, zz)), bm.verts.new((w / 2, y, zz)), t))
    for (a0, a1, _), (b0, b1, _) in zip(rows, rows[1:]):
        bm.faces.new((a0, a1, b1, b0))
    mesh = bpy.data.meshes.new("TrailPreview")
    bm.to_mesh(mesh)
    bm.free()
    # colour and fade along the ribbon (vertex colour + alpha)
    attr = mesh.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    c0, c1 = hex_linear(colors[0]), hex_linear(colors[1])
    n = steps + 1
    for i in range(n):
        t = i / steps
        rgb = tuple(c0[k] * (1 - t) + c1[k] * t for k in range(3))
        alpha = start_alpha * (1 - t)
        for side in range(2):
            attr.data[i * 2 + side].color = (*rgb, alpha)
    mat = bpy.data.materials.get("TrailPreview") or bpy.data.materials.new("TrailPreview")
    mat.use_nodes = True
    nt = mat.node_tree
    for node in list(nt.nodes):
        nt.nodes.remove(node)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    vc = nt.nodes.new("ShaderNodeVertexColor")
    vc.layer_name = "Col"
    nt.links.new(vc.outputs["Color"], emit.inputs["Color"])
    nt.links.new(vc.outputs["Alpha"], mix.inputs["Fac"])
    nt.links.new(transp.outputs[0], mix.inputs[1])
    nt.links.new(emit.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    try:
        mat.surface_render_method = "BLENDED"
    except AttributeError:
        pass
    mesh.materials.append(mat)
    obj = bpy.data.objects.new("TrailPreview", mesh)
    col.objects.link(obj)
    return obj


def face_roblox_front(root):
    """Models are drawn with the nose at +Y. Roblox's 3D importer turns a .glb around (its front
    is the other end), so turn the model 180 degrees: the nose then points -Z in Roblox."""
    root.rotation_euler = (0.0, 0.0, math.pi)


def export_glb(root, path: str):
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    for child in root.children_recursive:
        child.select_set(True)
    bpy.context.view_layer.objects.active = root
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_cameras=False,
        export_lights=False,
    )
