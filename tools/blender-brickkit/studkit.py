# studkit: micro-brick models drawn with shapes in studs (from Airplanes' art/props/w4kit.py, World 4's big props,
# 2026-11-17). A model's cells() fills a Grid; modelkit/brickkit (Airplanes art/blender) build the merged mesh from it.
# Lesson: lessons/concept-sheets-to-brick-models.md
#
# Frame: x right, y forward (the model's face looks at +y), z up, 1 unit = 1 stud. A cell (x, y, z) is a brick of UNIT
# studs whose middle is (x, y, z + 0.5) * UNIT. The pivot (0, 0, 0) is on the ground under the model's middle.
#
# Colours: a hex string, or a function. Ellipsoids call it with (point, n): n is the point in the ellipsoid's own
# units (-1..1 on each axis), so n.z < -0.3 is the underside. Tubes call it with (point, t, off): t runs 0..1 along
# the tube, off is the point minus the nearest point on its axis. A function may return None: no brick there.
import math

from mathutils import Vector

UNIT = 0.5


def frac(v: float) -> float:
    return v - math.floor(v)


def hashed(x: float, y: float, z: float, mod: int, salt: int = 0) -> int:
    """A fixed pseudo-random number: the same on every rebuild."""
    return int(abs(math.sin(x * 12.9898 + y * 78.233 + z * 37.719 + salt * 4.137)) * 43758.5453) % mod


class Grid:
    def __init__(self, unit: float = UNIT):
        self.u = unit
        self.c: dict = {}
        self.g: dict = {}

    # --- cells -------------------------------------------------------------------------------
    def centre(self, key) -> Vector:
        x, y, z = key
        return Vector((x * self.u, y * self.u, (z + 0.5) * self.u))

    def key(self, p) -> tuple:
        return (round(p[0] / self.u), round(p[1] / self.u), math.floor(p[2] / self.u))

    def keys_in(self, lo, hi):
        u = self.u
        for x in range(math.floor(lo[0] / u) - 1, math.ceil(hi[0] / u) + 2):
            for y in range(math.floor(lo[1] / u) - 1, math.ceil(hi[1] / u) + 2):
                for z in range(max(0, math.floor(lo[2] / u) - 1), math.ceil(hi[2] / u) + 2):
                    yield (x, y, z)

    def put(self, key, colour: str, group: str):
        if key[2] < 0:
            return
        self.c[key] = colour
        self.g[key] = group

    def cell(self, p, colour: str, group: str):
        self.put(self.key(p), colour, group)

    def fill(self, lo, hi, colour_of, group: str):
        """colour_of(point in studs) -> hex or None, for every cell in the box lo..hi."""
        for key in self.keys_in(lo, hi):
            col = colour_of(self.centre(key))
            if col:
                self.put(key, col, group)

    def carve(self, lo, hi, inside):
        for key in list(self.keys_in(lo, hi)):
            if key in self.c and inside(self.centre(key)):
                del self.c[key]
                del self.g[key]

    def paint(self, lo, hi, colour_of):
        """Recolours bricks that are already there: colour_of(point, old hex) -> new hex, or None to keep it."""
        for key in self.keys_in(lo, hi):
            if key in self.c:
                col = colour_of(self.centre(key), self.c[key])
                if col:
                    self.c[key] = col

    # --- shapes ------------------------------------------------------------------------------
    def ellipsoid(self, c, r, colour, group: str):
        c = Vector(c)
        r = Vector((r, r, r)) if isinstance(r, (int, float)) else Vector(r)

        def f(p):
            q = p - c
            n = Vector((q.x / r.x, q.y / r.y, q.z / r.z))
            if n.length_squared > 1:
                return None
            return colour(p, n) if callable(colour) else colour
        self.fill(c - r, c + r, f, group)

    def ball(self, c, r: float, colour, group: str):
        self.ellipsoid(c, (r, r, r), colour, group)

    def tube(self, a, b, ra: float, rb: float, colour, group: str, squash: float = 1.0):
        """A round tube from a to b, radius ra to rb. squash < 1 flattens it up and down."""
        a, b = Vector(a), Vector(b)
        d = b - a
        dd = max(d.length_squared, 1e-9)
        r = max(ra, rb)
        lo = tuple(min(a[i], b[i]) - r for i in range(3))
        hi = tuple(max(a[i], b[i]) + r for i in range(3))

        def f(p):
            t = min(1.0, max(0.0, (p - a).dot(d) / dd))
            axis = a + d * t
            off = p - axis
            rad = ra + (rb - ra) * t
            if off.x ** 2 + off.y ** 2 + (off.z / squash) ** 2 > rad ** 2:
                return None
            return colour(p, t, off) if callable(colour) else colour
        self.fill(lo, hi, f, group)

    def path(self, points, radii, colour, group: str, squash: float = 1.0):
        """Tubes through points, the radius going through radii. A callable colour gets t along the whole path."""
        n = len(points) - 1
        for i in range(n):
            if callable(colour):
                def col(p, t, off, i=i):
                    return colour(p, (i + t) / n, off)
            else:
                col = colour
            self.tube(points[i], points[i + 1], radii[i], radii[i + 1], col, group, squash)

    def box(self, lo, hi, colour, group: str):
        lo, hi = Vector(lo), Vector(hi)

        def f(p):
            if all(lo[i] <= p[i] <= hi[i] for i in range(3)):
                return colour(p) if callable(colour) else colour
            return None
        self.fill(lo, hi, f, group)

    def cylinder(self, c, r, h: float, colour, group: str):
        """Upright, from c (the middle of its bottom) up h studs. r: a radius, or (rx, ry)."""
        c = Vector(c)
        rx, ry = (r, r) if isinstance(r, (int, float)) else r

        def f(p):
            if not c.z <= p.z <= c.z + h:
                return None
            if ((p.x - c.x) / rx) ** 2 + ((p.y - c.y) / ry) ** 2 > 1:
                return None
            return colour(p) if callable(colour) else colour
        self.fill((c.x - rx, c.y - ry, c.z), (c.x + rx, c.y + ry, c.z + h), f, group)

    def cone(self, c, r0: float, r1: float, h: float, colour, group: str):
        """Upright, radius r0 at the bottom (c) to r1 at the top."""
        c = Vector(c)
        r = max(r0, r1)

        def f(p):
            if not c.z <= p.z <= c.z + h:
                return None
            rad = r0 + (r1 - r0) * (p.z - c.z) / h
            if (p.x - c.x) ** 2 + (p.y - c.y) ** 2 > rad ** 2:
                return None
            return colour(p) if callable(colour) else colour
        self.fill((c.x - r, c.y - r, c.z), (c.x + r, c.y + r, c.z + h), f, group)

    def line(self, points, colour: str, group: str):
        """Single bricks along lines through points (studs), with no gaps."""
        keys = [self.key(p) for p in points]
        for p0, p1 in zip(keys, keys[1:]):
            steps = max(1, max(abs(b - a) for a, b in zip(p0, p1)))
            for i in range(steps + 1):
                t = i / steps
                self.put(tuple(round(a + (b - a) * t) for a, b in zip(p0, p1)), colour, group)

    # --- features ----------------------------------------------------------------------------
    def eye(self, c, normal, r: float, group: str, white="FAFAF5", pupil="2B2230", look=(0.0, 0.0, 0.0)):
        """A toy eye on a surface: a white disc, a black square pupil one brick out, one white brick of shine.
        look: moves the pupil (studs) to make the eye look that way."""
        c, n = Vector(c), Vector(normal).normalized()
        u = self.u

        def disc(centre, rad, colour):
            def f(p):
                q = p - centre
                along = q.dot(n)
                if abs(along) > u * 0.55:
                    return None
                if (q - n * along).length > rad:
                    return None
                return colour
            self.fill(centre - Vector((rad, rad, rad)), centre + Vector((rad, rad, rad)), f, group)
        disc(c, r, white)
        pc = c + n * u + Vector(look)
        disc(pc, max(u * 0.75, r * 0.5), pupil)
        side = n.cross(Vector((0, 0, 1)))
        if side.length < 0.1:
            side = Vector((1, 0, 0))
        side.normalize()
        self.cell(pc + n * u * 0.6 + Vector((0, 0, r * 0.25)) - side * r * 0.2, white, group)


def stamp(dst: Grid, src: Grid, pivot, yaw: float, move=(0.0, 0.0, 0.0), scale: float = 1.0):
    """Copies a piece built in its own grid into dst, turned yaw degrees round the upright line through pivot (counter-
    clockwise seen from above), scaled round pivot and moved by move. Every brick of dst is looked up once, so no
    holes appear."""
    if not src.c:
        return
    pivot, move = Vector(pivot), Vector(move)
    a = math.radians(yaw)
    ca, sa = math.cos(a), math.sin(a)
    pts = [src.centre(k) for k in src.c]
    corners = []
    for p in pts:
        q = (p - pivot) * scale
        corners.append(pivot + move + Vector((q.x * ca - q.y * sa, q.x * sa + q.y * ca, q.z)))
    lo = tuple(min(c[i] for c in corners) - 1 for i in range(3))
    hi = tuple(max(c[i] for c in corners) + 1 for i in range(3))
    for key in dst.keys_in(lo, hi):
        q = (dst.centre(key) - pivot - move) / scale
        back = pivot + Vector((q.x * ca + q.y * sa, -q.x * sa + q.y * ca, q.z))
        k = src.key(back)
        if k in src.c:
            dst.put(key, src.c[k], src.g[k])


# --- scenery -----------------------------------------------------------------------------------

def base_plate(G: Grid, centre, half, layers, group: str = "Base", wobble: float = 0.06, seed: int = 0):
    """A flat ground piece: layers [(colour or f(p), scale)], one brick each, the first at the bottom."""
    cx, cy = centre
    hx, hy = half
    u = G.u
    for z, (colour, scale) in enumerate(layers):
        for x in range(math.floor((cx - hx) / u) - 2, math.ceil((cx + hx) / u) + 3):
            for y in range(math.floor((cy - hy) / u) - 2, math.ceil((cy + hy) / u) + 3):
                px, py = x * u, y * u
                a = math.atan2(py - cy, px - cx)
                w = 1.0 + wobble * math.sin(a * 5 + z + seed) + wobble * 0.7 * math.sin(a * 9 + 2 + seed)
                if ((px - cx) / hx) ** 2 + ((py - cy) / hy) ** 2 <= (scale * w) ** 2:
                    p = G.centre((x, y, z))
                    col = colour(p) if callable(colour) else colour
                    G.put((x, y, z), col, group)


def rock(G: Grid, c, size: float, light: str, dark: str, group: str = "Base", flat: float = 0.6):
    c = Vector(c)
    G.ellipsoid(c, (size * 0.8, size * 0.65, size * flat), lambda p, n: light if n.z > -0.15 else dark, group)


def fern(G: Grid, base, size: float, dark: str, light: str, group: str = "Plants", fronds: int = 5, turn: float = 0.0):
    """Long arching fronds with leaflets every other brick (the T-rex's ferns)."""
    base = Vector(base)
    for k in range(fronds):
        yaw = k * math.tau / fronds + turn
        d = Vector((math.cos(yaw), math.sin(yaw), 0))
        frond = [base, base + d * 0.9 * size + Vector((0, 0, 1.9 * size)), base + d * 2.4 * size + Vector((0, 0, 2.6 * size)),
                 base + d * 3.6 * size + Vector((0, 0, 1.8 * size)), base + d * 4.2 * size + Vector((0, 0, 0.9 * size))]
        G.line(frond, dark, group)
        perp = Vector((-d.y, d.x, 0))
        for j, (a, b) in enumerate(zip(frond[1:], frond[2:])):
            for t in (0.0, 0.5):
                p = a + (b - a) * t
                width = 0.75 * size * (1.0 - 0.25 * j)
                G.line([p - perp * width, p + perp * width], light, group)
                G.cell(p, dark, group)


def palm_crown(G: Grid, top, length: float, count: int, dark: str, light: str, group: str, lift: float = 3.0,
               turn: float = 0.0):
    """Fronds out of a trunk's top: up and out, then drooping, with leaflets (cycads, palms)."""
    top = Vector(top)
    for k in range(count):
        yaw = k * math.tau / count + turn
        d = Vector((math.cos(yaw), math.sin(yaw), 0))
        frond = [top, top + d * length * 0.3 + Vector((0, 0, lift * 0.9)), top + d * length * 0.7 + Vector((0, 0, lift * 0.8)),
                 top + d * length + Vector((0, 0, lift * 0.15))]
        G.line(frond, dark, group)
        perp = Vector((-d.y, d.x, 0))
        for j, (a, b) in enumerate(zip(frond, frond[1:])):
            for t in (0.4, 0.9):
                p = a + (b - a) * t
                width = length * 0.2 * (1.0 - 0.3 * j)
                G.line([p - perp * width + Vector((0, 0, -0.4)), p, p + perp * width + Vector((0, 0, -0.4))], light, group)
