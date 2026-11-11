# The map's leafy trees, three designs so a row of them never looks copied (Zrzy69, 2026-11-11):
# - treeround: a short thick trunk with root stubs under a big cloud of chunky leaf balls.
# - treetall: a slim trunk with four stacked leaf tiers that get smaller towards the top.
# - treebranchy: a trunk that forks into two leaning branches, each with its own leaf ball.
#
# Run headless:   blender --background --factory-startup --python art/props/trees.py
# It saves trees.blend, exports trees.glb (all three in one file) and renders trees.png.
#
# Units: 1 Blender unit = 1 stud. Game terms -> Blender: x across = X, up = Z, forward = Blender +Y. Each tree's
# pivot (Point_Pivot) is on the ground under its trunk. About 11 to 12 studs tall, at most about 10 across (like the
# old brick trees, so they fit the same spots).
#
# Three pieces per tree, one colour each, painted by the map builder (tools/MapBuilder/Props.luau, `Props.tree`):
# Trunk (trunk, roots, branches), Leaves (the main leaf colour), Top (the lighter top colour).
# Faceted low-poly (flat shading) to sit next to the brick map. Light: there are hundreds of trees in the map.
import bpy
import bmesh
import math
import os
import random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else r"C:\Users\vojzz\Documents\RobloxGames\Airplanes\art\props"

# Preview colours (Palette Trunk / Leaf / Grass); the game repaints them with the tree's leaf pair.
HEX = {"Trunk": "965f37", "Leaves": "28aa3c", "Top": "78dc50"}
SPACING = 14.0  # the trees stand this far apart in the file


def hexc(h: str):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)


def P(x: float, up: float, dz: float) -> Vector:
    return Vector((x, dz, up))


class Groups:
    def __init__(self):
        self.parts = {}

    def add(self, group, verts, faces):
        self.parts.setdefault(group, []).append((verts, faces))


G = Groups()
RNG = random.Random(1)


def limb(group, a: Vector, b: Vector, r0: float, r1: float, sides=6, twist=0.0):
    """A tapered log with `sides` sides from point a (r0 thick) to point b (r1 thick)."""
    axis = (b - a).normalized()
    side = axis.cross(Vector((0, 0, 1)))
    if side.length < 1e-4:
        side = Vector((1, 0, 0))
    side.normalize()
    other = axis.cross(side)

    def ring(c, r):
        out = []
        for k in range(sides):
            t = (k + 0.5) / sides * math.tau + twist
            out.append(c + side * (math.cos(t) * r) + other * (math.sin(t) * r))
        return out

    verts = ring(a, r0) + ring(b, r1)
    faces = [(k, (k + 1) % sides, sides + (k + 1) % sides, sides + k) for k in range(sides)]
    faces += [tuple(reversed(range(sides))), tuple(range(sides, sides * 2))]
    G.add(group, verts, faces)


def blob(group, c: Vector, rx: float, ry: float, rz: float, segments=8, rings=5, jitter=0.1):
    """A chunky faceted leaf ball: a low-poly sphere rx wide, ry tall, rz deep, a little lumpy."""
    verts = [P(0, -ry, 0)]
    spin = RNG.uniform(0, math.tau)
    for i in range(1, rings):
        lat = -math.pi / 2 + math.pi * i / rings
        for k in range(segments):
            lon = spin + (k + (0.5 if i % 2 else 0)) / segments * math.tau
            j = 1 + RNG.uniform(-jitter, jitter)
            verts.append(P(math.cos(lat) * math.cos(lon) * rx * j, math.sin(lat) * ry * j, math.cos(lat) * math.sin(lon) * rz * j))
    verts.append(P(0, ry, 0))
    verts = [v + c for v in verts]
    top = len(verts) - 1
    faces = []
    for k in range(segments):
        faces.append((0, 1 + (k + 1) % segments, 1 + k))
    for i in range(rings - 2):
        o0, o1 = 1 + i * segments, 1 + (i + 1) * segments
        for k in range(segments):
            k1 = (k + 1) % segments
            faces.append((o0 + k, o0 + k1, o1 + k1))
            faces.append((o0 + k, o1 + k1, o1 + k))
    last = 1 + (rings - 2) * segments
    for k in range(segments):
        faces.append((last + k, last + (k + 1) % segments, top))
    G.add(group, verts, faces)


def tree_round():
    # A short thick trunk, three root stubs, one branch stub, and a cloud of leaf balls with a lighter top.
    limb("Trunk", P(0, -0.3, 0), P(0, 6.2, 0), 0.95, 0.6)
    for ang in (0.4, 2.5, 4.4):
        limb("Trunk", P(0, 1.1, 0), P(math.cos(ang) * 1.6, -0.2, math.sin(ang) * 1.6), 0.5, 0.3, 5)
    limb("Trunk", P(0, 4.2, 0), P(1.9, 5.6, 0.4), 0.38, 0.26, 5)
    blob("Leaves", P(0, 7.3, 0), 3.5, 2.6, 3.5)
    blob("Leaves", P(-2.3, 6.5, 0.7), 2.3, 1.9, 2.3)
    blob("Leaves", P(2.1, 6.7, -0.9), 2.4, 2.0, 2.4)
    blob("Leaves", P(0.5, 6.3, 2.3), 2.1, 1.7, 2.1)
    blob("Top", P(0.3, 9.3, -0.3), 2.5, 1.9, 2.5)
    blob("Top", P(-1.4, 8.6, 1.4), 1.5, 1.2, 1.5, 7, 4)


def tree_tall():
    # A slim trunk through four stacked leaf tiers: two in the main colour, two lighter ones on top.
    limb("Trunk", P(0, -0.3, 0), P(0, 9.5, 0), 0.72, 0.35)
    limb("Trunk", P(0, 0.9, 0), P(1.2, -0.2, 0.6), 0.4, 0.25, 5)
    limb("Trunk", P(0, 0.9, 0), P(-1.0, -0.2, -0.9), 0.4, 0.25, 5)
    blob("Leaves", P(0, 4.6, 0), 3.6, 1.5, 3.6, 9, 4, 0.08)
    blob("Leaves", P(0.2, 6.9, -0.1), 2.9, 1.4, 2.9, 9, 4, 0.08)
    blob("Top", P(-0.1, 9.0, 0.1), 2.2, 1.3, 2.2, 8, 4, 0.08)
    blob("Top", P(0.1, 10.8, 0), 1.3, 1.1, 1.3, 7, 4, 0.08)


def tree_branchy():
    # A trunk that forks into two leaning branches, a leaf ball on each, a lighter ball in the middle.
    limb("Trunk", P(0, -0.3, 0), P(0, 3.8, 0), 0.9, 0.72)
    for ang in (1.0, 3.6):
        limb("Trunk", P(0, 1.0, 0), P(math.cos(ang) * 1.5, -0.2, math.sin(ang) * 1.5), 0.48, 0.28, 5)
    limb("Trunk", P(0, 3.4, 0), P(-2.2, 7.2, 0.6), 0.6, 0.34)
    limb("Trunk", P(0, 3.4, 0), P(2.0, 6.5, -0.6), 0.55, 0.32)
    limb("Trunk", P(0, 3.6, 0), P(0.3, 7.6, -0.1), 0.42, 0.25, 5)
    blob("Leaves", P(-2.4, 7.8, 0.6), 2.8, 2.1, 2.8)
    blob("Leaves", P(2.3, 7.0, -0.7), 2.5, 1.9, 2.5)
    blob("Top", P(0.1, 9.3, 0), 2.5, 1.8, 2.5)
    blob("Top", P(-2.5, 9.6, 0.8), 1.5, 1.1, 1.5, 7, 4)
    blob("Top", P(2.4, 8.7, -0.8), 1.3, 1.0, 1.3, 7, 4)


TREES = [("treeround", tree_round), ("treetall", tree_tall), ("treebranchy", tree_branchy)]


def material(name, color):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = color
    try:
        mat.use_nodes = True
    except Exception:
        pass
    tree = mat.node_tree
    if tree:
        bsdf = next((n for n in tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if bsdf:
            bsdf.inputs["Base Color"].default_value = color
    return mat


def build(tree_id, index, col):
    root = bpy.data.objects.new(tree_id, None)
    root.location = Vector((index * SPACING, 0, 0))
    col.objects.link(root)
    total = 0
    for group, parts in G.parts.items():
        bm = bmesh.new()
        for verts, faces in parts:
            vs = [bm.verts.new(v) for v in verts]
            made = []
            for f in faces:
                try:
                    made.append(bm.faces.new([vs[i] for i in f]))
                except ValueError:
                    pass
            bmesh.ops.recalc_face_normals(bm, faces=made)
        for f in bm.faces:
            f.smooth = False  # faceted, like the brick map
        name = f"C_{HEX[group]}__{tree_id}__{group}"
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        total += sum(len(p.vertices) - 2 for p in me.polygons)
        obj = bpy.data.objects.new(name, me)
        color = hexc(HEX[group])
        obj.color = color
        me.materials.append(material(name, color))
        obj.parent = root
        col.objects.link(obj)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=0.1)
    me = bpy.data.meshes.new(tree_id + "Point_Pivot")
    bm.to_mesh(me)
    bm.free()
    marker = bpy.data.objects.new("Point_Pivot", me)
    marker.parent = root
    col.objects.link(marker)
    print(f"{tree_id}: {total} triangles")
    return root


def render():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "OBJECT"
    scene.display.shading.show_cavity = True
    scene.render.resolution_x, scene.render.resolution_y = 1280, 720
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.color = (0.55, 0.7, 0.9)
    cam_data = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = P(SPACING + 6, 15, 46)
    cam_data.lens = 40
    cam.rotation_euler = (P(SPACING, 5.5, 0) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(HERE, "trees.png")
    bpy.ops.render.render(write_still=True)


def main():
    global G, RNG
    if bpy.app.background:
        bpy.ops.wm.read_factory_settings(use_empty=True)
    col = bpy.data.collections.new("Trees")
    bpy.context.scene.collection.children.link(col)
    roots = []
    for index, (tree_id, make) in enumerate(TREES):
        G = Groups()
        RNG = random.Random(index + 7)
        make()
        roots.append(build(tree_id, index, col))
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for root in roots:
        root.select_set(True)
        for child in root.children_recursive:
            child.select_set(True)
    bpy.context.view_layer.objects.active = roots[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "trees.glb"), export_format="GLB", use_selection=True,
                              export_apply=True, export_yup=True, export_cameras=False, export_lights=False)
    if bpy.app.background:
        render()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "trees.blend"))
    print("saved trees.blend")


main()
