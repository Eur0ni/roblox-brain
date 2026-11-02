# Shared helpers for the fold planes: drawing cells (mirrored wings, stair-stepped V wings, keels),
# building one plane for its preview picture, and building a whole batch ("pack") into one .glb
# so Studio needs only one Import 3D and one Save to File per batch.
#
# A plane module has: ID, LENGTH (rows, for the camera), GLOW (set of glowing colours, may be
# empty), TRAIL (two hex colours for the preview ribbon), TRAIL_WIDTH, and cells() -> dict.
import math

import bpy

import brickkit
import stage


# --- drawing -------------------------------------------------------------------------------

def put(c: dict, x: int, y: int, z: int, col: str, mirror: bool = True):
    """One cell, and its mirror on the other wing."""
    c[(x, y, z)] = col
    if mirror and x != 0:
        c[(-x, y, z)] = col


def column(c: dict, x: int, y: int, z_from: int, z_to: int, col: str, mirror: bool = True):
    """A stack of cells from z_from up to z_to (inclusive): fills the step between two wing
    columns that sit at different heights, so a steep V wing has no gaps."""
    for z in range(min(z_from, z_to), max(z_from, z_to) + 1):
        put(c, x, y, z, col, mirror)


def keel(c: dict, y_from: int, y_to: int, depth_of, col_of):
    """The folded body under the centre: depth_of(y) plates deep, col_of(k, depth) per plate."""
    for y in range(y_from, y_to + 1):
        depth = depth_of(y)
        for k in range(1, depth + 1):
            c[(0, y, -k)] = col_of(k, depth)


def hashed(x: int, y: int, mod: int, salt: int = 0) -> int:
    """A fixed pseudo-random number (the same on every rebuild), mirrored for both wings."""
    return (abs(x) * 73 + y * 151 + salt * 37) % mod


# --- building ------------------------------------------------------------------------------

def _hide_other_planes(keep: str):
    for col in bpy.data.collections:
        if col.name.startswith("Plane_"):
            hidden = col.name != keep
            col.hide_viewport = hidden
            col.hide_render = hidden


def build_plane(module, offset_x: float = 0.0):
    """Builds the plane into its own collection (Plane_<id>) and returns (root, parts)."""
    col = stage.collection("Plane_" + module.ID)
    col.hide_viewport = False
    col.hide_render = False
    root = bpy.data.objects.new(module.ID, None)
    col.objects.link(root)
    parts = brickkit.build(module.cells(), root, col, glow=module.GLOW, tag=module.ID)
    stage.face_roblox_front(root)
    root.location.x = offset_x
    return root, parts


def preview(module, picture_path: str | None = None):
    """Builds the plane alone on the stage (with a trail preview) and renders its picture."""
    stage.clear_default_scene()
    root, parts = build_plane(module)
    _hide_other_planes("Plane_" + module.ID)
    cells = module.cells()
    span = max(abs(x) for (x, _, _) in cells) * 2 + 1
    back = stage.setup_stage(target_size=max(module.LENGTH, span))
    # the plane runs from the tail (y = 0) to the nose (y = -LENGTH after turning it round):
    # aim the camera at its middle, not at the tail
    bpy.context.scene.camera.location.y -= module.LENGTH / 2
    trail = stage.trail_preview(
        back,
        width=module.TRAIL_WIDTH * 0.35,
        length=max(20, module.LENGTH * 0.8),
        z=0.5,
        back_y=-0.6,
        colors=module.TRAIL,
        start_alpha=0.6,
    )
    stage.face_roblox_front(trail)
    if picture_path:
        scene = bpy.context.scene
        scene.render.filepath = picture_path
        scene.render.image_settings.file_format = "PNG"
        bpy.ops.render.render(write_still=True)
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in parts)
    worst = max(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in parts)
    print(f"{module.ID}: {len(cells)} bricks, {len(parts)} colour meshes, {tris} triangles (biggest mesh {worst})")
    return root


def export_pack(modules, glb_path: str):
    """Builds every plane of the batch side by side and exports them into one .glb. In Studio
    the import gives one model per plane (named by its id)."""
    roots = []
    x = 0.0
    for module in modules:
        root, _ = build_plane(module, offset_x=x)
        roots.append(root)
        x += 60.0
    bpy.ops.object.select_all(action="DESELECT")
    for root in roots:
        root.select_set(True)
        for child in root.children_recursive:
            child.select_set(True)
    bpy.context.view_layer.objects.active = roots[0]
    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_cameras=False,
        export_lights=False,
    )
    for module in modules:  # back to the preview spot
        bpy.data.objects[module.ID].location.x = 0.0
    print("exported", [m.ID for m in modules], "->", glb_path)
