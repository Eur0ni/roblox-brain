# World 2's Blossom Forest trees, from Zrzy69's sheet References/SpiritblossomTrees.jpg (2026-11-11). Four designs:
# - spiritgrand:   a thick twisted trunk with root flares, four branches, a big dome of pink leaf puffs.
# - spiritbent:    a slim purple trunk in an S-curve on a pile of rocks, pink and lilac puffs on long branches.
# - spiritlantern: a wide gnarled trunk with long spreading roots, pink/peach/lilac puffs, glowing hanging lanterns.
# - spiritorb:     a small twisted tree with a round magenta crown and glowing blossoms on its branches.
#
# Run headless:   blender --background --factory-startup --python art/props/spirittrees.py
# It saves spirittrees.blend, exports spirittrees.glb (all four in one file) and renders spirittrees.png.
#
# Units: 1 Blender unit = 1 stud. Game terms -> Blender: x across = X, up = Z, forward = Blender +Y. Each tree's pivot
# (Point_Pivot) is on the ground under its trunk.
#
# How the look is made (low-poly, no textures):
# - Trunks and branches: a tube swept along a smooth curve. The ring of 8 sides turns as it goes up (twist) and every
#   other side is pushed in (groove), which draws the spiral grooves without extra geometry.
# - Roots: short tubes from inside the trunk out to the ground, thick to thin.
# - Leaf puffs: three stacked "skirts" whose bottom edge is a zig-zag of petal tips; each skirt hangs over the one
#   below, turned half a tip, so the edges read as shingled petals. The underside is a darker disc (a cheap gradient:
#   dark under, main on the sides, light on the top), each colour its own piece.
# - Glowing bits (lanterns, blossoms, orbs) are "_glow" pieces: the importer makes them Neon.
# - Point_<Name> markers become Attachments in Roblox: Petals<n> (falling petals), Wisp<n> (spirit wisps) and
#   Lantern<n> (lantern sparkles). The map builder hangs ParticleEmitters on them (tools/MapBuilder/Props2.luau).
import bpy
import bmesh
import math
import os
import random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else r"C:\Users\vojzz\Documents\RobloxGames\Airplanes\art\props"

# The sheet's colours. Every piece keeps its colour in the game (the importer paints it from the name).
HEX = {
    "Trunk": "5c2f48",       # plum brown (grand, orb)
    "TrunkPurple": "57407a",  # the bent tree's purple bark
    "TrunkBrown": "5e3838",   # the lantern tree's dark brown
    "Rock": "4a3a5e",
    "Pink": "ff8cc6", "PinkTop": "ffb8dd", "PinkUnder": "d65f9f",
    "Lilac": "b996f2", "LilacTop": "d9c2ff", "LilacUnder": "8c68c9",
    "Peach": "ffa996", "PeachTop": "ffcdbd", "PeachUnder": "dd7d76",
    "Rose": "f377d6", "RoseTop": "ffa6ec", "RoseUnder": "bd4aa9",
    "Glow": "ffb0f2",
    "LanternFrame": "3f2234",
    "LanternGlow": "ff9fd2",
}
GLOW = {"Glow", "LanternGlow"}
SPACING = 18.0


def hexc(h: str):
    """The hex colour in Blender's linear colour space (so the preview shows the real colour)."""
    def lin(v):
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4)) + (1,)


def P(x: float, up: float, dz: float) -> Vector:
    return Vector((x, dz, up))


class Groups:
    def __init__(self):
        self.parts = {}
        self.markers = []

    def add(self, group, verts, faces, inside=None):
        self.parts.setdefault(group, []).append((verts, faces, inside))

    def mark(self, name, pos):
        self.markers.append((name, pos))


G = Groups()
RNG = random.Random(1)


def catmull(points, steps=4):
    """A smooth curve through the points."""
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[i + 1], pts[i + 2]
        for s in range(steps):
            t = s / steps
            t2, t3 = t * t, t * t * t
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3))
    out.append(points[-1])
    return out


def tube(group, points, radii, sides=8, twist=0.0, groove=0.0, steps=4):
    """A tube along a smooth curve through `points`, radius going through `radii`; twisting spiral grooves."""
    path = catmull(points, steps) if len(points) > 2 else list(points)
    n = len(path)
    # The radius at each path point, spread evenly over the control radii.
    def radius_at(i):
        f = i / (n - 1) * (len(radii) - 1)
        a = int(min(f, len(radii) - 2))
        return radii[a] + (radii[a + 1] - radii[a]) * (f - a)
    tangents = []
    for i in range(n):
        a, b = path[max(i - 1, 0)], path[min(i + 1, n - 1)]
        tangents.append((b - a).normalized())
    normal = tangents[0].cross(Vector((0, 0, 1)))
    if normal.length < 1e-3:
        normal = tangents[0].cross(Vector((1, 0, 0)))
    normal.normalize()
    verts = []
    length = 0.0
    for i in range(n):
        if i > 0:
            normal = tangents[i - 1].rotation_difference(tangents[i]) @ normal
            length += (path[i] - path[i - 1]).length
        binormal = tangents[i].cross(normal)
        r = radius_at(i)
        for k in range(sides):
            ang = k / sides * math.tau + twist * length
            rr = r * (1 - groove if k % 2 else 1)
            verts.append(path[i] + (normal * math.cos(ang) + binormal * math.sin(ang)) * rr)
    faces = []
    for i in range(n - 1):
        for k in range(sides):
            k1 = (k + 1) % sides
            faces.append((i * sides + k, i * sides + k1, (i + 1) * sides + k1, (i + 1) * sides + k))
    verts.append(path[0])
    verts.append(path[-1])
    c0, c1 = len(verts) - 2, len(verts) - 1
    for k in range(sides):
        k1 = (k + 1) % sides
        faces.append((c0, k1, k))
        faces.append((c1, (n - 1) * sides + k, (n - 1) * sides + k1))
    G.add(group, verts, faces)


def blob(group, c, rx, ry, rz, segments=7, rings=4, jitter=0.15):
    verts = [c + P(0, -ry, 0)]
    spin = RNG.uniform(0, math.tau)
    for i in range(1, rings):
        lat = -math.pi / 2 + math.pi * i / rings
        for k in range(segments):
            lon = spin + (k + (0.5 if i % 2 else 0)) / segments * math.tau
            j = 1 + RNG.uniform(-jitter, jitter)
            verts.append(c + P(math.cos(lat) * math.cos(lon) * rx * j, math.sin(lat) * ry * j, math.cos(lat) * math.sin(lon) * rz * j))
    verts.append(c + P(0, ry, 0))
    top = len(verts) - 1
    faces = [(0, 1 + (k + 1) % segments, 1 + k) for k in range(segments)]
    for i in range(rings - 2):
        o0, o1 = 1 + i * segments, 1 + (i + 1) * segments
        for k in range(segments):
            k1 = (k + 1) % segments
            faces += [(o0 + k, o0 + k1, o1 + k1), (o0 + k, o1 + k1, o1 + k)]
    last = 1 + (rings - 2) * segments
    faces += [(last + k, last + (k + 1) % segments, top) for k in range(segments)]
    G.add(group, verts, faces, inside=c)


def puff(c, r, h, scheme="Pink", layers=3, tips=11):
    """A round leaf puff: stacked skirts following a dome, each with a petal-tip hem hanging over the one below
    (main colour), a lighter rounded cap on top, a darker underside."""
    off = RNG.uniform(0, 1)
    h *= 1.55  # the skirts only cover part of the dome's height: this makes a puff about 0.7 as tall as wide
    # Where each skirt's hem sits, from -0.5 (bottom of the dome) to 0.5 (top); the dome's width at that height.
    us = [-0.3 + L * (0.62 / (layers - 1)) for L in range(layers)] if layers > 1 else [-0.3]

    def width(u):
        return max(0.25, math.sqrt(max(0.0, 1 - (2 * u) ** 2))) * 1.05

    for L, u in enumerate(us):
        last = L == layers - 1
        group = scheme + ("Top" if last else "")
        rl = r * width(u) * RNG.uniform(0.96, 1.04)
        hem = c.z + u * h
        # A skirt rises to just above the next hem (tucked under it); the cap rounds off to the dome's top.
        u_top = 0.5 if last else us[L + 1] + 0.12
        top_y = c.z + u_top * h
        top_r = r * 0.12 if last else r * width(u_top) * 0.9
        mid_u = u + (u_top - u) * 0.45
        mid_y = c.z + mid_u * h
        mid_r = max(r * width(mid_u), rl * 0.92) * (0.97 if last else 1.0)
        o = off + L * 0.5  # each skirt turned half a tip: shingles
        ring_hem, ring_mid, ring_top = [], [], []
        for i in range(tips):
            a_tip = (i + o) / tips * math.tau
            a_notch = (i + 0.5 + o) / tips * math.tau
            dip = h * 0.11 * RNG.uniform(0.7, 1.3)
            tip_r = rl * 1.06
            ring_hem.append(Vector((c.x + math.cos(a_tip) * tip_r, c.y + math.sin(a_tip) * tip_r, hem - dip)))
            ring_hem.append(Vector((c.x + math.cos(a_notch) * rl * 0.86, c.y + math.sin(a_notch) * rl * 0.86, hem + h * 0.03)))
            ring_mid.append(Vector((c.x + math.cos(a_tip) * mid_r, c.y + math.sin(a_tip) * mid_r, mid_y)))
            ring_top.append(Vector((c.x + math.cos(a_notch) * top_r, c.y + math.sin(a_notch) * top_r, top_y)))
        verts = ring_hem + ring_mid + ring_top + [Vector((c.x, c.y, top_y + (h * 0.03 if last else 0)))]
        H, M, T, C = 0, 2 * tips, 3 * tips, 4 * tips
        faces = []
        for i in range(tips):
            i1 = (i + 1) % tips
            tip, notch, tip_next = H + 2 * i, H + 2 * i + 1, H + 2 * i1
            faces.append((tip, notch, M + i))
            faces.append((notch, tip_next, M + i1))
            faces.append((notch, M + i1, M + i))
            faces.append((M + i, M + i1, T + i))
            faces.append((M + i1, T + i1, T + i))
            faces.append((T + i, T + i1, C))
        G.add(group, verts, faces, inside=Vector((c.x, c.y, c.z - h * 0.2)))
        if L == 0:
            disc = ring_hem + [Vector((c.x, c.y, hem + h * 0.12))]
            n = 2 * tips
            G.add(scheme + "Under", disc, [(n, (k + 1) % n, k) for k in range(n)], inside=Vector((c.x, c.y, hem + h)))


def flower(c, axis, r=0.45):
    """A glowing five-petal blossom: a thin star facing along `axis`."""
    tube("Glow", [c, c + axis.normalized() * 0.18], [r, r], sides=10, groove=0.55, steps=1)


def lantern(hang, drop, index):
    """A lantern hanging `drop` studs under the point `hang` (on a branch): cord, cap, glowing body, knob."""
    top = hang - Vector((0, 0, drop))
    tube("LanternFrame", [hang, top + Vector((0, 0, 0.2))], [0.07, 0.07], sides=4, steps=1)
    tube("LanternFrame", [top - Vector((0, 0, 0.05)), top + Vector((0, 0, 0.3))], [0.5, 0.15], sides=6, steps=1)
    tube("LanternGlow", [top - Vector((0, 0, 0.95)), top], [0.3, 0.42], sides=6, steps=1)
    tube("LanternFrame", [top - Vector((0, 0, 1.15)), top - Vector((0, 0, 0.9))], [0.1, 0.25], sides=6, steps=1)
    G.mark(f"Lantern{index}", top - Vector((0, 0, 0.5)))


def roots(trunk_r, count, reach, start=0.0, high=1.6, rise=0.0):
    for i in range(count):
        ang = start + i / count * math.tau + RNG.uniform(-0.25, 0.25)
        d = Vector((math.cos(ang), math.sin(ang), 0))
        far = reach * RNG.uniform(0.85, 1.15)
        mid = P(0, 0, 0) + d * far * 0.5 + Vector((0, 0, 0.35 + rise))
        tube(G_trunk, [P(0, high, 0), mid, d * far + Vector((0, 0, -0.25))], [trunk_r * 0.55, trunk_r * 0.35, 0.18], sides=6, groove=0.12, steps=3)


G_trunk = "Trunk"


def tree_grand():
    global G_trunk
    G_trunk = "Trunk"
    tube("Trunk", [P(0, -0.3, 0), P(0.4, 3, 0.2), P(-0.2, 6, 0), P(0, 7.6, 0)], [1.7, 1.25, 1.0, 0.85], twist=0.45, groove=0.2)
    roots(1.7, 4, 3.0, 0.4)
    ends = [P(-4.2, 9.6, 0.6), P(4.3, 9.7, -0.5), P(0.6, 10.2, -3.3), P(-0.4, 10.0, 3.2)]
    for e in ends:
        mid = P(0, 6.6, 0) + (e - P(0, 6.6, 0)) * 0.5 + Vector((0, 0, -0.4))
        tube("Trunk", [P(0, 6.4, 0), mid, e], [0.6, 0.45, 0.3], twist=0.3, groove=0.15, steps=3)
    tube("Trunk", [P(0, 7.0, 0), P(0.2, 10.5, 0)], [0.6, 0.35], steps=1)
    for e in ends:
        puff(e + P(0, 0.6, 0), 3.1, 3.2, "Pink")
    puff(P(0, 12.0, 0), 4.3, 4.0, "Pink", tips=13)
    for i, p in enumerate([P(-3.5, 8.6, 1.5), P(3.4, 8.7, -1.2), P(0.5, 9.0, 0)]):
        G.mark(f"Petals{i + 1}", p)


def tree_bent():
    global G_trunk
    G_trunk = "TrunkPurple"
    for (x, z, r) in [(-1.2, 0.6, 1.4), (1.3, -0.4, 1.2), (0.3, 1.4, 0.9), (1.0, 1.1, 0.7)]:
        blob("Rock", P(x, 0.3, z), r, r * 0.7, r * 0.9, segments=6, rings=3, jitter=0.2)
    tube("TrunkPurple", [P(0, -0.3, 0), P(0.9, 3, 0), P(-0.6, 6.5, 0.2), P(0.6, 9.5, 0), P(0.1, 11.6, 0)], [1.3, 1.0, 0.85, 0.7, 0.55], sides=7, twist=0.06, groove=0.1)
    branches = [
        (P(0.1, 11.0, 0), P(-3.4, 12.6, 0.4), 2.9, "Pink"),
        (P(0.3, 10.6, 0), P(3.2, 12.0, -0.5), 2.9, "Lilac"),
        (P(0.4, 8.0, 0), P(4.6, 9.0, 0.6), 2.1, "Lilac"),
        (P(-0.4, 6.4, 0.2), P(-3.8, 7.8, -0.3), 2.2, "Lilac"),
        (P(0.1, 11.4, 0), P(-0.6, 14.4, 0), 2.6, "Pink"),
    ]
    for a, b, r, scheme in branches:
        mid = a + (b - a) * 0.5 + Vector((0, 0, 0.5))
        tube("TrunkPurple", [a, mid, b], [0.45, 0.32, 0.22], sides=6, steps=3)
        puff(b + P(0, 0.4, 0), r, r * 0.95, scheme, tips=10)
    G.mark("Wisp1", P(-4.5, 13.2, 0.4))
    G.mark("Wisp2", P(4.4, 12.4, -0.5))
    G.mark("Wisp3", P(-2.4, 8.0, -0.3))
    G.mark("Petals1", P(0.5, 11.0, 0))


def tree_lantern():
    global G_trunk
    G_trunk = "TrunkBrown"
    tube("TrunkBrown", [P(0, -0.3, 0), P(0.5, 2.8, 0), P(-0.2, 5.6, 0.2), P(0, 6.8, 0)], [2.0, 1.5, 1.25, 1.0], twist=0.35, groove=0.25)
    roots(2.0, 5, 4.6, 0.2, high=1.4, rise=0.5)
    limbs = [
        (P(-5.8, 7.0, 0.5), "Peach", 3.0),
        (P(5.4, 7.4, -0.4), "Pink", 2.9),
        (P(-3.0, 10.4, 1.6), "Pink", 3.3),
        (P(3.2, 10.6, -1.6), "Peach", 3.3),
        (P(2.4, 9.8, 3.1), "Rose", 2.7),
        (P(-2.2, 9.6, -3.1), "Rose", 2.7),
    ]
    hangs = []
    for e, scheme, r in limbs:
        start = P(0, 5.6, 0)
        mid = start + (e - start) * 0.5 + Vector((0, 0, 0.6 if e.z < 8 else -0.2))
        tube("TrunkBrown", [start, mid, e], [0.75, 0.5, 0.32], twist=0.25, groove=0.15, steps=3)
        puff(e + P(0, 0.7, 0), r, r * 0.95, scheme)
        if e.z < 8:
            hangs.append(start + (e - start) * 0.62 + Vector((0, 0, 0.45)))
    puff(P(0, 12.3, 0), 4.0, 3.6, "Pink", tips=13)
    hangs += [P(-1.6, 8.2, 2.0), P(1.6, 8.4, -2.0)]
    for i, h in enumerate(hangs):
        lantern(h, 1.0 + 0.3 * (i % 2), i + 1)
    G.mark("Petals1", P(-4.0, 6.0, 0.5))
    G.mark("Petals2", P(3.5, 8.6, -1.0))


def tree_orb():
    global G_trunk
    G_trunk = "Trunk"
    tube("Trunk", [P(0, -0.3, 0), P(0.5, 2.4, 0), P(-0.3, 4.4, 0), P(0, 5.4, 0)], [1.0, 0.7, 0.55, 0.45], twist=0.6, groove=0.25)
    roots(1.0, 3, 1.7, 0.7, high=1.0)
    tips = []
    for i in range(5):
        ang = i / 5 * math.tau + 0.3
        e = P(math.cos(ang) * 2.3, 6.9 + 0.3 * (i % 2), math.sin(ang) * 2.3)
        mid = P(0, 5.0, 0) + (e - P(0, 5.0, 0)) * 0.5 + Vector((0, 0, -0.2))
        tube("Trunk", [P(0, 4.8, 0), mid, e], [0.32, 0.22, 0.14], sides=6, twist=0.4, steps=3)
        tips.append((mid, e))
    puff(P(0, 9.0, 0), 3.8, 3.8, "Rose", tips=12)
    for ang in (0.6, 2.7, 4.6):
        puff(P(math.cos(ang) * 3.0, 7.9, math.sin(ang) * 3.0), 2.3, 2.3, "Lilac", tips=9)
    # Glowing blossoms on the branches and on the trunk, glowing dots in the crown.
    for mid, e in tips:
        out = (e - P(0, 6, 0))
        flower(mid + Vector((0, 0, 0.3)), out + Vector((0, 0, 0.6)), 0.4)
        flower(e + Vector((0, 0, -0.35)), out + Vector((0, 0, -0.5)), 0.5)
    flower(P(0.55, 3.4, 0.5), P(1, 0.4, 1), 0.35)
    flower(P(-0.5, 1.8, -0.4), P(-1, 0.3, -0.8), 0.3)
    for i in range(7):
        ang = i / 7 * math.tau
        r = 3.5 if i % 2 else 2.6
        y = 8.4 + 1.2 * (i % 3)
        blob("Glow", P(math.cos(ang) * r, y, math.sin(ang) * r), 0.28, 0.28, 0.28, segments=5, rings=3, jitter=0)
    G.mark("Petals1", P(0, 7.2, 0))
    G.mark("Wisp1", P(0, 6.5, 0))


TREES = [("spiritgrand", tree_grand), ("spiritbent", tree_bent), ("spiritlantern", tree_lantern), ("spiritorb", tree_orb)]


def material(name, color, glow):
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
            if glow:
                bsdf.inputs["Emission Color"].default_value = color
                bsdf.inputs["Emission Strength"].default_value = 2.0
    return mat


def marker(name, pos, parent, col):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=0.1)
    me = bpy.data.meshes.new(parent.name + name)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = pos
    obj.parent = parent
    col.objects.link(obj)


def build(tree_id, index, col):
    root = bpy.data.objects.new(tree_id, None)
    root.location = Vector((index * SPACING, 0, 0))
    col.objects.link(root)
    total = 0
    for group, parts in G.parts.items():
        bm = bmesh.new()
        closed = []
        for verts, faces, inside in parts:
            vs = [bm.verts.new(v) for v in verts]
            made = []
            for f in faces:
                try:
                    face = bm.faces.new([vs[i] for i in f])
                except ValueError:
                    continue
                made.append(face)
                if inside is not None:
                    face.normal_update()
                    if face.normal.dot(face.calc_center_median() - inside) < 0:
                        face.normal_flip()
            if inside is None:
                closed += made
        if closed:
            bmesh.ops.recalc_face_normals(bm, faces=closed)
        for f in bm.faces:
            f.smooth = False
        glow = group in GLOW
        name = f"C_{HEX[group]}{'_glow' if glow else ''}__{tree_id}__{group}"
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        total += sum(len(p.vertices) - 2 for p in me.polygons)
        obj = bpy.data.objects.new(name, me)
        color = hexc(HEX[group])
        obj.color = color
        me.materials.append(material(name, color, glow))
        obj.parent = root
        col.objects.link(obj)
    marker("Point_Pivot", Vector((0, 0, 0)), root, col)
    for name, pos in G.markers:
        marker("Point_" + name, pos, root, col)
    print(f"{tree_id}: {total} triangles, {len(G.parts)} pieces, markers {[m[0] for m in G.markers]}")
    return root


def render():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "OBJECT"
    scene.display.shading.show_cavity = True
    scene.render.resolution_x, scene.render.resolution_y = 1600, 800
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.color = (0.3, 0.3, 0.32)
    cam_data = bpy.data.cameras.new("Cam")
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    mid = SPACING * 1.5
    cam.location = P(mid + 4, 16, 74)
    cam_data.lens = 32
    cam.rotation_euler = (P(mid, 7, 0) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(HERE, "spirittrees.png")
    bpy.ops.render.render(write_still=True)


def main():
    global G, RNG
    if bpy.app.background:
        bpy.ops.wm.read_factory_settings(use_empty=True)
    col = bpy.data.collections.new("SpiritTrees")
    bpy.context.scene.collection.children.link(col)
    roots_ = []
    for index, (tree_id, make) in enumerate(TREES):
        G = Groups()
        RNG = random.Random(index + 11)
        make()
        roots_.append(build(tree_id, index, col))
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for root in roots_:
        root.select_set(True)
        for child in root.children_recursive:
            child.select_set(True)
    bpy.context.view_layer.objects.active = roots_[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "spirittrees.glb"), export_format="GLB", use_selection=True,
                              export_apply=True, export_yup=True, export_cameras=False, export_lights=False)
    if bpy.app.background:
        render()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "spirittrees.blend"))
    print("saved spirittrees.blend")


main()
