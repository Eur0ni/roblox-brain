# Brick Toon kit for Blender: turns a dict of cells into studded micro-brick meshes.
# One mesh per colour, named C_<hex> (or C_<hex>_glow for neon), so the Roblox import can be
# painted back in (roblox-brain lesson: glb-import-loses-colours).
#
# Cell grid: 1 unit wide (x right, y forward = the plane's nose), z counts plates (PLATE tall).
import bpy
import bmesh
import math

PLATE = 0.4  # a thin "plate" brick: paper planes are flat
STUD_R = 0.3
STUD_H = 0.2
STUD_SEG = 8
GAP = 0.025  # tiny seam between bricks so they read as separate bricks


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hex_linear(h: str):
    return tuple(srgb_to_linear(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4))


def material(hexc: str, glow: bool = False):
    name = f"C_{hexc}" + ("_glow" if glow else "")
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    rgb = hex_linear(hexc)
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.45
    if glow:
        bsdf.inputs["Emission Color"].default_value = (*rgb, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 4.0
    mat.diffuse_color = (*rgb, 1.0)
    return mat


def _box(bm, x0, y0, z0, x1, y1, z1):
    v = [bm.verts.new(p) for p in (
        (x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
        (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))]
    for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        bm.faces.new([v[i] for i in f])


def _stud(bm, cx, cy, z):
    ring_lo, ring_hi = [], []
    for i in range(STUD_SEG):
        a = 2 * math.pi * i / STUD_SEG + math.pi / STUD_SEG
        x, y = cx + STUD_R * math.cos(a), cy + STUD_R * math.sin(a)
        ring_lo.append(bm.verts.new((x, y, z)))
        ring_hi.append(bm.verts.new((x, y, z + STUD_H)))
    for i in range(STUD_SEG):
        j = (i + 1) % STUD_SEG
        bm.faces.new((ring_lo[i], ring_lo[j], ring_hi[j], ring_hi[i]))
    bm.faces.new(ring_hi)


def build(cells: dict, parent, collection, glow: set = frozenset(), tag: str = ""):
    """cells: {(x, y, z): 'RRGGBB'}. Returns the created objects.
    tag: added to the mesh names (C_<hex>__<tag>) so several planes can live in one Blender file
    without a rebuild of one replacing the other's meshes. PrepareImport only reads the C_<hex>
    start and the _glow part, so tagged names import the same way."""
    groups: dict = {}
    for key, hexc in cells.items():
        groups.setdefault(hexc, []).append(key)
    objs = []
    for hexc, keys in sorted(groups.items()):
        bm = bmesh.new()
        for (x, y, z) in keys:
            zb = z * PLATE
            _box(bm, x - 0.5 + GAP, y - 0.5 + GAP, zb, x + 0.5 - GAP, y + 0.5 - GAP, zb + PLATE - GAP)
            if (x, y, z + 1) not in cells:
                _stud(bm, x, y, zb + PLATE - GAP)
        name = f"C_{hexc}" + ("_glow" if hexc in glow else "") + (f"__{tag}" if tag else "")
        old = bpy.data.meshes.get(name)
        if old:  # a rebuild: free the name so it doesn't become "C_xxx.001"
            bpy.data.meshes.remove(old)
        mesh = bpy.data.meshes.new(name)
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(material(hexc, hexc in glow))
        obj = bpy.data.objects.new(name, mesh)
        obj.parent = parent
        collection.objects.link(obj)
        objs.append(obj)
    return objs
