"""Procedural scenery models for city, dungeon and zone tracks: what Warcraft
III has no model for (the Great Forge's Great Anvil and its pumps, the
Scarlet Armory's training dummies, the World Tree's root over Hyjal's road,
the light in a raid's door, a serpent's spine over Winterspring's road, the
goblins' walled town at its start),
built from simple solids (boxes, prisms, cylinders, tubes) and painted with
Warcraft III textures.

A mesh is posed like a Warcraft III model for wc3render.render: world-unit
triangles round its origin on the ground, a stand-in model whose materials
are texture regions (or flat colours), so it takes the scenery's north-west
sun, height lean and soft shadow exactly as the models round it do. A
texture paint names a rectangle of a Warcraft III texture, a tint and how it
covers a face: stretched once, repeated a fixed number of times, or every
so many world units. Standard library only; the same IEEE arithmetic as the
renderer (no library cos or sin), so the pictures stay reproducible.

build(name, yaw, scale, wc3) -> (loaded, triangles); MESHES lists the names.
"""
from math import floor, pi, sqrt

import wc3render as R


def _cos_sin(a):
    """cos and sin of `a` radians by + - * / alone (a quadrant and a Taylor
    series), so every platform's float arithmetic gives the same bits;
    a library's cos and sin may differ in the last place."""
    q = int(floor(a / (pi / 2) + 0.5))
    r = a - q * (pi / 2)
    r2 = r * r
    c, s, term_c, term_s = 1.0, r, 1.0, r
    for k in range(1, 12):
        term_c = -term_c * r2 / ((2 * k - 1) * (2 * k))
        term_s = -term_s * r2 / ((2 * k) * (2 * k + 1))
        c += term_c
        s += term_s
    return ((c, s), (-s, c), (-c, -s), (s, -c))[q % 4]


# ---------------------------------------------------------------------------
# Paints: a colour (r, g, b) 0-255; a texture region, tex(); or a pattern
# ("bands" | "emblem", paint, paint) choosing between two paints over a face.


def tex(path, region, tint=(1.0, 1.0, 1.0), period=(None, None), repeat=(1, 1)):
    """A rectangle (x0, y0, x1, y1 texels, y down) of a Warcraft III texture,
    multiplied by `tint`. Across a face it repeats every `period` world units
    on that axis (None: `repeat` times, by default once, stretched). Round a
    prism the repeat is rounded to whole times so the seam matches."""
    return ("tex", path, tuple(region), tuple(tint), tuple(period), tuple(repeat))


def _texture(paint):
    return isinstance(paint, tuple) and paint[0] == "tex"


def _tiled(paint):
    """A paint laid so many times across a face and up it: ("tile", across,
    up, paint)."""
    return isinstance(paint, tuple) and paint[0] == "tile"


def _washed(paint):
    """A paint under a wash of one colour: ("wash", how much, colour, paint)."""
    return isinstance(paint, tuple) and paint[0] == "wash"


def _dyed(paint):
    """A paint's light and dark alone, in one colour: ("dye", colour, how
    strong they are, how light it is without them, paint)."""
    return isinstance(paint, tuple) and paint[0] == "dye"


def _bands(u, v):
    """Paint 1 on bands at the top and foot of a face, paint 0 between."""
    return 1 if v < 0.14 or v > 0.86 else 0


def _emblem(u, v):
    """Paint 1 on a lozenge in the middle of a face (the anvil's top)."""
    return 1 if abs(u - 0.45) * 2.6 + abs(v - 0.5) < 0.30 else 0


def _zigzag(u, v):
    """Paint 1 under a line of teeth, paint 0 over it."""
    return 1 if v < 0.24 + 0.52 * abs(2.0 * u - 1.0) else 0


def _frame(u, v):
    """Paint 0 on a door's border and its middle rail, paint 1 inside them."""
    return 0 if u < 0.13 or u > 0.87 or v < 0.09 or v > 0.91 or 0.46 < v < 0.54 else 1


def _lattice(u, v):
    """Paint 0 on bars crossing both ways, paint 1 between them."""
    a, b = 3.0 * u + 4.0 * v, 3.0 * u - 4.0 * v
    return 0 if a - floor(a) < 0.3 or b - floor(b) < 0.3 else 1


def _rings(u, v):
    """Paint 1 on a pipe's band and at its joint, paint 0 on it."""
    return 1 if v < 0.16 or 0.48 < v < 0.52 else 0


PATTERNS = {"bands": _bands, "emblem": _emblem, "zigzag": _zigzag, "frame": _frame, "lattice": _lattice,
            "rings": _rings}


def _swirl(u, v):
    """How far between its two colours a whirling light is at (u, v) of its
    disc: three arms winding in, brighter toward its heart."""
    x, y = 2.0 * u - 1.0, 2.0 * v - 1.0
    r2 = x * x + y * y
    r = sqrt(r2)
    if r < 0.02:
        return 1.0
    a, b = x * x * x - 3.0 * x * y * y, 3.0 * x * x * y - y * y * y        # (x + iy) cubed: three times its angle
    c, s = _cos_sin(7.0 * r)
    arms = 0.5 + 0.5 * (a * c - b * s) / (r2 * r)
    heart = max(0.0, 1.0 - 1.7 * r)
    return min(1.0, 0.12 + 0.62 * arms * (1.0 - 0.45 * r) + 0.9 * heart)


def _folds(u, v):
    """Cloth hung in folds, `u` counting them: dark in each, lighter on its
    back and toward its foot."""
    t = abs(2.0 * (u - floor(u)) - 1.0)
    return t * (0.55 + 0.45 * (1.0 - v))


GRADIENTS = {"swirl": _swirl, "folds": _folds}      # as a pattern, but mixing its two paints


class Mesh:
    """Triangles in wc3render's posed form: ((p0, p1, p2), (n0, n1, n2),
    (uv0, uv1, uv2), material), with one material per paint. Face UVs run
    0..1 across each face; a texture paint with a period scales them by the
    face's size in world units."""

    def __init__(self):
        self.paints = []
        self.triangles = []

    def material(self, paint):
        if paint not in self.paints:
            self.paints.append(paint)
        return self.paints.index(paint)

    def face(self, points, paint, normals=None, uvs=None, extent=None, whole=(False, False)):
        """A convex planar polygon, its outward side counter-clockwise, as a
        fan. `extent`: the face's width and height in world units (for a
        paint's period); `whole`: round the repeat to whole times per axis."""
        m = self.material(paint)
        if _washed(paint) or _dyed(paint):
            paint = paint[-1]
        if normals is None:
            normal = _normal(points)
            normals = [normal] * len(points)
        uvs = uvs or [(0.0, 0.0)] * len(points)
        if _texture(paint) and extent is not None:
            scale = []
            for axis in (0, 1):
                period = paint[4][axis]
                if period is None:
                    scale.append(1.0)
                else:
                    times = extent[axis] / period
                    scale.append(max(1.0, float(floor(times + 0.5))) if whole[axis] else times)
            uvs = [(u * scale[0], v * scale[1]) for u, v in uvs]
        for k in range(1, len(points) - 1):
            self.triangles.append(((points[0], points[k], points[k + 1]),
                                   (normals[0], normals[k], normals[k + 1]),
                                   (uvs[0], uvs[k], uvs[k + 1]), m))

    def prism(self, cx, cy, z0, z1, r0, r1, sides, side, top=None, smooth=True, turn=0.0):
        """An upright frustum of `sides` sides (radius r0 at z0, r1 at z1),
        its top capped. Smooth sides shade as a cylinder; u runs round it
        (whole repeats), v up it; the cap's texture is laid across it."""
        top = top or side
        ring0, ring1, normals = [], [], []
        slope = (r0 - r1) / (z1 - z0) if z1 != z0 else 0.0
        for k in range(sides + 1):
            c, s = _cos_sin(turn + 2.0 * pi * k / sides)
            ring0.append((cx + r0 * c, cy + r0 * s, z0))
            ring1.append((cx + r1 * c, cy + r1 * s, z1))
            length = sqrt(1.0 + slope * slope)
            normals.append((c / length, s / length, slope / length))
        extent = (pi * (r0 + r1), sqrt((z1 - z0) ** 2 + (r0 - r1) ** 2))
        for k in range(sides):
            quad = [ring0[k], ring0[k + 1], ring1[k + 1], ring1[k]]
            uvs = [(k / sides, 0.0), ((k + 1) / sides, 0.0), ((k + 1) / sides, 1.0), (k / sides, 1.0)]
            if smooth:
                self.face(quad, side, [normals[k], normals[k + 1], normals[k + 1], normals[k]], uvs,
                          extent, (True, False))
            else:
                self.face(quad, side, None, uvs, extent, (True, False))
        if r1 > 0:
            cap = ring1[:-1]
            self.face(cap, top, [(0.0, 0.0, 1.0)] * len(cap),
                      [(0.5 + 0.5 * (p[0] - cx) / r1, 0.5 + 0.5 * (p[1] - cy) / r1) for p in cap],
                      (2 * r1, 2 * r1))

    def block(self, x0, y0, x1, y1, z0, z1, side, top=None, inset=0.0, top_box=None):
        """An axis-aligned block, its top `inset` smaller all round or the
        rectangle `top_box` (x0, y0, x1, y1): a frustum."""
        top = top or side
        tx0, ty0, tx1, ty1 = top_box or (x0 + inset, y0 + inset, x1 - inset, y1 - inset)
        b = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)]
        t = [(tx0, ty0, z1), (tx1, ty0, z1), (tx1, ty1, z1), (tx0, ty1, z1)]
        square = [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]
        for k in range(4):
            (ax, ay, _), (bx, by, _) = b[k], b[(k + 1) % 4]
            self.face([b[k], b[(k + 1) % 4], t[(k + 1) % 4], t[k]], side, uvs=square,
                      extent=(sqrt((bx - ax) ** 2 + (by - ay) ** 2), z1 - z0))
        self.face(t, top, uvs=square, extent=(tx1 - tx0, ty1 - ty0))

    def horn(self, x0, x1, half_width, z0, z1, tip_z, paint, top=None):
        """An anvil's horn: from the rectangle x = x0 (y +-half_width, z0..z1)
        to a point at (x1, 0, tip_z), pointing +x."""
        top = top or paint
        a, b = (x0, -half_width, z0), (x0, half_width, z0)
        c, d = (x0, half_width, z1), (x0, -half_width, z1)
        tip = (x1, 0.0, tip_z)
        side = (x1 - x0, z1 - z0)
        self.face([a, tip, d], paint, uvs=[(0.0, 0.0), (1.0, 0.5), (0.0, 1.0)], extent=side)   # south
        self.face([b, c, tip], paint, uvs=[(0.0, 0.0), (0.0, 1.0), (1.0, 0.5)], extent=side)   # north
        self.face([d, tip, c], top, uvs=[(0.0, 0.0), (1.0, 0.5), (0.0, 1.0)],
                  extent=(x1 - x0, 2 * half_width))                                           # top
        self.face([a, b, tip], paint, uvs=[(0.0, 0.0), (0.0, 1.0), (1.0, 0.5)], extent=side)   # underside


    def tube(self, points, radii, sides, paint):
        """A round tube along `points` (x, y, z) with a radius at each: u runs
        round it (whole repeats), v along it."""
        rings, dirs = [], []
        for k in range(len(points)):
            a, b = points[max(0, k - 1)], points[min(len(points) - 1, k + 1)]
            d = [b[i] - a[i] for i in range(3)]
            n = sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]) or 1.0
            dirs.append([v / n for v in d])
        up, along = (0.0, 0.0, 1.0), [0.0]
        for k in range(1, len(points)):
            along.append(along[-1] + sqrt(sum((points[k][i] - points[k - 1][i]) ** 2 for i in range(3))))
        side = None
        for k, (p, d, r) in enumerate(zip(points, dirs, radii)):
            ref = side or (up if abs(d[2]) < 0.9 else (0.0, 1.0, 0.0))
            dot = ref[0] * d[0] + ref[1] * d[1] + ref[2] * d[2]
            a = [ref[i] - dot * d[i] for i in range(3)]              # carried along: the tube does not twist
            n = sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]) or 1.0
            a = [v / n for v in a]
            side = a
            b = (d[1] * a[2] - d[2] * a[1], d[2] * a[0] - d[0] * a[2], d[0] * a[1] - d[1] * a[0])
            ring = []
            for j in range(sides + 1):
                c, s = _cos_sin(2.0 * pi * j / sides)
                nrm = tuple(a[i] * c + b[i] * s for i in range(3))
                ring.append((tuple(p[i] + r * nrm[i] for i in range(3)), nrm))
            rings.append(ring)
        around = 2.0 * pi * sum(radii) / len(radii)
        for k in range(1, len(points)):
            for j in range(sides):
                quad = [rings[k - 1][j], rings[k - 1][j + 1], rings[k][j + 1], rings[k][j]]
                v0, v1 = along[k - 1] / along[-1], along[k] / along[-1]
                self.face([q[0] for q in quad], paint, [q[1] for q in quad],
                          [(j / sides, v0), ((j + 1) / sides, v0), ((j + 1) / sides, v1), (j / sides, v1)],
                          (around, along[-1]), (True, False))


def _normal(points):
    (ax, ay, az), (bx, by, bz), (cx, cy, cz) = points[0], points[1], points[2]
    ux, uy, uz = bx - ax, by - ay, bz - az
    vx, vy, vz = cx - ax, cy - ay, cz - az
    nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    length = sqrt(nx * nx + ny * ny + nz * nz) or 1.0
    return nx / length, ny / length, nz / length


# ---------------------------------------------------------------------------
# Samplers.


def _region_sampler(texture, paint):
    """Bilinear samples of a texture rectangle, repeating inside it (never
    reading its neighbours), times the paint's tint and repeat. A texture
    read at a smaller stored size has its rectangle made smaller with it."""
    _, _, (x0, y0, x1, y1), tint, _, (ru, rv) = paint
    (width, _, texels), whole = texture
    if whole != width:
        x0, y0, x1, y1 = (v * width // whole for v in (x0, y0, x1, y1))
    span_x, span_y = x1 - x0, y1 - y0

    def fetch(x, y):
        x = x0 + (x - x0) % span_x
        y = y0 + (y - y0) % span_y
        return texels[y * width + x]

    def sample(u, v):
        u, v = u * ru, v * rv
        fu, fv = u - floor(u), v - floor(v)
        fx = x0 + fu * span_x - 0.5
        fy = y0 + (1.0 - fv) * span_y - 0.5        # v runs up a face; texture rows run down
        ix, iy = int(floor(fx)), int(floor(fy))
        tx, ty = fx - ix, fy - iy
        out = [0.0, 0.0, 0.0]
        for dy, wy in ((0, 1.0 - ty), (1, ty)):
            for dx, wx in ((0, 1.0 - tx), (1, tx)):
                texel, w = fetch(ix + dx, iy + dy), wx * wy
                out[0] += texel[0] * w
                out[1] += texel[1] * w
                out[2] += texel[2] * w
        return [min(1.0, out[0] * tint[0]), min(1.0, out[1] * tint[1]), min(1.0, out[2] * tint[2]), 1.0]
    return sample


def _sampler(paint, textures):
    if _texture(paint):
        return _region_sampler(textures[paint[1]], paint)
    if _tiled(paint):
        across, up, one = paint[1], paint[2], _sampler(paint[3], textures)
        return lambda u, v: one(u * across, v * up)
    if _washed(paint):
        much, colour, under = paint[1], [c * paint[1] / 255.0 for c in paint[2]], _sampler(paint[3], textures)

        def washed(u, v):
            c = under(u, v)
            return [c[0] * (1.0 - much) + colour[0], c[1] * (1.0 - much) + colour[1], c[2] * (1.0 - much) + colour[2], 1.0]
        return washed
    if _dyed(paint):
        (r, g, b), strong, plain, under = paint[1], paint[2], paint[3], _sampler(paint[4], textures)

        def dyed(u, v):
            c = under(u, v)
            k = (plain + strong * (0.3 * c[0] + 0.6 * c[1] + 0.1 * c[2])) / 255.0
            return [min(1.0, r * k), min(1.0, g * k), min(1.0, b * k), 1.0]
        return dyed
    if paint[0] in GRADIENTS:
        mix, one, two = GRADIENTS[paint[0]], paint[1], paint[2]
        return lambda u, v: [(a + (b - a) * mix(u, v)) / 255.0 for a, b in zip(one, two)] + [1.0]
    if isinstance(paint[0], str):
        choose = PATTERNS[paint[0]]
        pair = (_sampler(paint[1], textures), _sampler(paint[2], textures))

        def sample(u, v):
            return pair[choose(u - floor(u), v - floor(v))](u, v)
        return sample
    color = [paint[0] / 255.0, paint[1] / 255.0, paint[2] / 255.0, 1.0]
    return lambda u, v: color


def _paths(paint):
    if _texture(paint):
        return [paint[1]]
    if _tiled(paint) or _washed(paint) or _dyed(paint):
        return _paths(paint[-1])
    if paint[0] in GRADIENTS:
        return []
    if isinstance(paint[0], str):
        return _paths(paint[1]) + _paths(paint[2])
    return []


def _loaded(mesh, wc3, limit=None):
    """A stand-in for wc3render.load's (model, samplers, team): the textures
    read from the extracted files as wc3render reads a model's."""
    paths = sorted({p for paint in mesh.paints for p in _paths(paint)})
    textures, files = {}, []
    for path in paths:
        found = R.archive_file(wc3, path)
        data = found.read_bytes()
        textures[path] = R.read_dds(data, limit), int.from_bytes(data[16:20], "little")
        files.append(found.relative_to(wc3).as_posix())
    model = {"textures": [{"replaceable": 0, "file": "", "flags": 0} for _ in mesh.paints],
             "materials": [[{"texture": k, "filter": 0}] for k in range(len(mesh.paints))],
             "sequences": {"Stand": (0, 0)}, "texture_files": files}
    return model, {k: _sampler(p, textures) for k, p in enumerate(mesh.paints)}, (0.0, 0.0, 0.0)


# ---------------------------------------------------------------------------
# The Great Forge, in Warcraft III's dwarven metals: the steam tank's riveted
# plates and brass straps, the power generator's copper coils, brass rail,
# rune-cut iron, pipe and round hatch, the mine cart's dark iron.

STEAM = "war3.w3mod:textures/steamtank.dds"
POWER = "war3.w3mod:buildings/other/powergenerator/powergenerator.dds"
CART = "war3.w3mod:textures/minecart.dds"

DARK_IRON = tex(CART, (0, 0, 60, 31), period=(30, 15))
RIVETED_DARK = tex(STEAM, (2, 184, 62, 254), tint=(0.85, 0.82, 0.80), period=(26, 26))
RUNES = tex(POWER, (0, 147, 106, 191), period=(36, None))
BRASS = tex(POWER, (0, 131, 106, 145), period=(30, None))
BRASS_STRAP = tex(STEAM, (154, 100, 174, 178), period=(None, None))
PLATES = tex(STEAM, (82, 98, 240, 180), tint=(0.62, 0.58, 0.56), period=(76, None))
COILS = tex(POWER, (0, 0, 50, 80), tint=(0.95, 0.85, 0.80), period=(16, 14))
PIPE = tex(POWER, (55, 0, 88, 128))
HATCH = tex(POWER, (93, 2, 201, 110))
RED_PLATE = tex(STEAM, (96, 100, 150, 178), tint=(1.05, 0.36, 0.28), period=(26, None))
RED_TOP = tex(STEAM, (96, 100, 150, 178), tint=(0.98, 0.34, 0.27), repeat=(2, 1))
GOLD = tex(STEAM, (154, 100, 174, 178), repeat=(3, 1))


def great_anvil(mesh):
    """The Great Anvil: a red and gold anvil on a low base of rune-cut dark
    iron. Its long side faces the camera with the classic profile: the
    flared foot, the narrow waist, the tall face with the horn to the east
    and the heel to the west; a gold lozenge on its face."""
    mesh.block(-36, -20, 36, 20, 0, 6, RUNES, RIVETED_DARK, inset=1)
    mesh.block(-26, -11, 26, 11, 6, 14, DARK_IRON, DARK_IRON, top_box=(-13, -8, 13, 8))   # the flared foot
    mesh.block(-11, -7, 11, 7, 14, 34, ("bands", RED_PLATE, BRASS), RED_PLATE)            # the waist
    mesh.block(-40, -9, 24, 9, 34, 48, ("bands", RED_PLATE, BRASS), ("emblem", RED_TOP, GOLD))
    mesh.block(-50, -7, -40, 7, 39, 48, RED_PLATE, RED_TOP)                                # the heel
    mesh.horn(24, 64, 9, 35, 48, 44, RED_PLATE, RED_TOP)


def great_pump(mesh):
    """One of the forge's great pumps: a vat of riveted plates and brass
    straps on a brass ring, a brass shoulder, a round hatch and a pipe."""
    mesh.prism(0, 0, 0, 7, 27, 26, 24, BRASS, DARK_IRON)
    mesh.prism(0, 0, 7, 46, 25, 22, 24, PLATES, DARK_IRON)
    mesh.prism(0, 0, 46, 52, 23, 16, 24, BRASS, DARK_IRON)
    mesh.prism(0, 0, 52, 55, 16, 15, 24, DARK_IRON, HATCH)
    mesh.prism(0, 0, 55, 74, 6, 5.5, 16, PIPE, DARK_IRON)
    mesh.prism(0, 0, 74, 77, 7.5, 7, 16, DARK_IRON, DARK_IRON)


def pump(mesh):
    """A small pump: an octagonal drum of copper coils with a brass band on
    a dark iron base, a round hatch, a steel piston and its rocking beam."""
    mesh.prism(0, 0, 0, 3, 12, 12, 8, DARK_IRON, DARK_IRON, smooth=False, turn=pi / 8)
    mesh.prism(0, 0, 3, 7, 10, 10, 8, COILS, COILS, smooth=False, turn=pi / 8)
    mesh.prism(0, 0, 7, 9, 10.6, 10.6, 8, BRASS, BRASS, smooth=False, turn=pi / 8)
    mesh.prism(0, 0, 9, 15, 10, 10, 8, COILS, COILS, smooth=False, turn=pi / 8)
    mesh.prism(0, 0, 15, 17, 11, 9, 8, DARK_IRON, HATCH, smooth=False, turn=pi / 8)
    mesh.prism(0, 0, 17, 28, 1.8, 1.8, 10, PIPE)
    mesh.block(-3, -3, 3, 3, 26, 30, DARK_IRON)
    mesh.block(-14, -1.5, 14, 1.5, 28, 31, DARK_IRON)
    mesh.prism(-12, 0, 17, 29, 1.4, 1.4, 8, DARK_IRON)                # the beam's far post


# ---------------------------------------------------------------------------
# The Scarlet Armory's Training Grounds: training dummies, which Warcraft III
# has no model for, in the hitching post's weathered wood, iron and cloth.

HITCH = "war3.w3mod:_de.w3mod:doodads/lordaeronsummer/props/hitchingpost/ls_props_posthitching_diffuse.dds"
POST_WOOD = tex(HITCH, (330, 280, 430, 560))
BEAM_WOOD = tex(HITCH, (40, 610, 760, 690))
LOG_END = tex(HITCH, (150, 136, 250, 232))
IRON = (60, 58, 62)
CLOTH = (206, 198, 178)
ROPE = (148, 116, 70)


def training_dummy(mesh):
    """A wooden training dummy: a stout post bound with two iron bands, a
    beam through it for arms, its ends shod in iron."""
    mesh.prism(0, 0, 0, 30, 3.6, 3.2, 10, POST_WOOD, LOG_END)
    mesh.prism(0, 0, 7, 9, 3.9, 3.9, 10, IRON, IRON)
    mesh.prism(0, 0, 16, 18, 3.7, 3.7, 10, IRON, IRON)
    mesh.block(-13, -1.6, 13, 1.6, 20, 23.5, BEAM_WOOD)
    mesh.block(-14.5, -2, -11, 2, 19.5, 24, IRON)
    mesh.block(11, -2, 14.5, 2, 19.5, 24, IRON)


def sack_dummy(mesh):
    """A padded training dummy: a cloth sack bound with rope on a post, a
    smaller sack for its head."""
    mesh.prism(0, 0, 0, 12, 1.4, 1.4, 8, POST_WOOD)
    mesh.prism(0, 0, 10, 24, 5.5, 4.6, 12, CLOTH, CLOTH)
    mesh.prism(0, 0, 15, 16.5, 5.6, 5.6, 12, ROPE, ROPE)
    mesh.prism(0, 0, 24, 31, 3.6, 2.4, 12, CLOTH, CLOTH)


# ---------------------------------------------------------------------------
# Mount Hyjal: the World Tree's bark (Reforged's own model of it has roots
# that lie, none that rises over a road), and the light in the raid's door.

BARK = tex("war3.w3mod:_de.w3mod:doodads/ashenvale/structures/worldtree/worldtree_diffuse.dds", (0, 0, 2048, 2048),
           tint=(0.76, 0.67, 0.77), period=(190, 260))


def _arch(width, height, sway, n=22, foot=60.0):
    """Points of an arch across x, `height` tall over the ground at its
    middle, its feet `width` apart, running on `foot` units down into it."""
    points = []
    for k in range(n + 1):
        t = k / float(n)
        x = (t - 0.5) * width
        z = 4.0 * height * t * (1.0 - t)
        points.append((x, sway * (_cos_sin(5.0 * t)[1]), z))
    a, b = points[0], points[-1]
    return [(a[0] - 0.35 * foot, a[1], -foot)] + points + [(b[0] + 0.35 * foot, b[1], -foot)]


def _taper(n, first, middle, last):
    out = []
    for k in range(n):
        t = k / float(n - 1)
        a = 1.0 - 2.0 * t if t < 0.5 else 0.0
        b = 2.0 * t - 1.0 if t > 0.5 else 0.0
        out.append(middle + (first - middle) * a * a + (last - middle) * b * b)
    return out


def root_arch(mesh):
    """One of the World Tree's roots, risen over the road: from its thick
    foot in the west over to the east, a thinner one twined beside it, and
    small ones running off its feet."""
    main = _arch(420.0, 158.0, 16.0)
    mesh.tube(main, _taper(len(main), 62.0, 31.0, 44.0), 18, BARK)
    twin = [(x * 0.93 + 8.0, y - 26.0 + 0.10 * x, z * 0.84) for x, y, z in _arch(420.0, 158.0, -20.0)]
    mesh.tube(twin, _taper(len(twin), 26.0, 13.0, 20.0), 12, BARK)
    for x, y, dx, dy, r in ((-206, -20, -64, -96, 20), (-214, 22, -120, 40, 24), (208, -14, 60, -84, 17), (212, 18, 96, 34, 18),
                            (-190, 30, -20, 92, 17), (196, 26, 26, 80, 14)):
        line = [(x + dx * t, y + dy * t, 26.0 * (1.0 - t) * (1.0 - t) - 10.0 * t) for t in (0.0, 0.2, 0.4, 0.6, 0.8, 1.0)]
        mesh.tube(line, [r, r * 0.92, r * 0.8, r * 0.66, r * 0.5, r * 0.3], 10, BARK)


FEL_DARK, FEL_BRIGHT = (18, 78, 22), (190, 255, 120)


def raid_door(mesh):
    """The light in a raid's door: a tall disc of green, whirling, standing
    across x and facing the camera."""
    n, half, tall = 40, 98.0, 104.0
    lit = (R.kart.LX, R.kart.LY, R.kart.LZ)                  # turned full to the light: it is one
    rim = []
    for k in range(n):
        c, s = _cos_sin(2.0 * pi * k / n)
        rim.append(((half * c, 0.0, tall + tall * s), (0.5 + 0.5 * c, 0.5 + 0.5 * s)))
    paint = ("swirl", FEL_DARK, FEL_BRIGHT)
    for k in range(n):
        (a, ua), (b, ub) = rim[k], rim[(k + 1) % n]
        mesh.face([(0.0, 0.0, tall), a, b], paint, [lit] * 3, [(0.5, 0.5), ua, ub])


BONE, BONE_DARK = (196, 182, 150), (142, 126, 100)


def spine_arch(mesh):
    """A great serpent's spine, risen over the road: vertebra on vertebra in
    an arch across x, a thorn on the back of each, and its ribs, spread to
    both sides and curved down round what was the snake."""
    line = _arch(372.0, 150.0, 14.0, n=26, foot=40.0)
    last = len(line) - 1
    mesh.tube(line, [13.0 + 5.0 * (1.0 - abs(2.0 * k / last - 1.0)) for k in range(len(line))], 10, BONE_DARK)
    for k in range(1, last):
        (ax, ay, az), (x, y, z), (bx, by, bz) = line[k - 1], line[k], line[k + 1]
        dx, dz = bx - ax, bz - az
        size = sqrt(dx * dx + dz * dz)
        ux, uz = dx / size, dz / size                       # along the spine; (-uz, ux) is out of its back
        big = 0.72 + 0.28 * (1.0 - abs(2.0 * k / last - 1.0))
        r = 25.0 * big
        mesh.tube([(x - ux * 6.5, y, z - uz * 6.5), (x - ux * 3.0, y, z - uz * 3.0), (x + ux * 3.0, y, z + uz * 3.0),
                   (x + ux * 6.5, y, z + uz * 6.5)], [r * 0.7, r, r, r * 0.7], 10, BONE)
        mesh.tube([(x - uz * q, y, z + ux * q) for q in (r * 0.7, r * 1.5, r * 2.3)], [6.0 * big, 4.4 * big, 0.8], 6, BONE)
        if z < 92.0:                                       # none so low that a kart would meet it
            continue
        for side in (1.0, -1.0):
            rib = []
            for t in (0.0, 0.25, 0.5, 0.75, 1.0):
                out, down = side * (r * 0.7 + 58.0 * big * t * (1.0 - 0.32 * t)), 52.0 * big * t * t
                rib.append((x + uz * (down + 4.0), y + out, z - ux * (down + 4.0)))
            mesh.tube(rib, [6.4 * big, 6.0 * big, 5.2 * big, 3.8 * big, 1.4], 6, BONE)


# ---------------------------------------------------------------------------
# Winterspring: the goblins' walled town in the snow. Warcraft III has no
# such wall, gate or huts; these are plaster, ice blocks, violet cloth, snow,
# and the goblin laboratory's iron, copper and wood.

STUCCO = ("war3.w3mod:_de.w3mod:doodads/cityscape/structures/citybuildingsmall0_0_ruined/"
          "cs_structures_citybuildingsmallruined_v1_diffuse.dds")
GOBLIN = "war3.w3mod:_de.w3mod:buildings/other/ammodump/neutral_goblinlaboratory_diffuse.dds"
IGLOO = "war3.w3mod:_de.w3mod:doodads/icecrown/structures/igloo/nr_destructibles_igloo_diffuse.dds"

PLASTER = ("wash", 0.45, (214, 184, 180), tex(STUCCO, (866, 664, 1020, 782), tint=(1.5, 1.27, 1.24), period=(96, 60)))
ICE_BLOCKS = ("dye", (176, 174, 200), 0.95, 0.5, tex(IGLOO, (486, 874, 846, 1000), period=(84, 27)))
ICE_ROOF = ("dye", (152, 156, 194), 1.0, 0.48, tex(IGLOO, (486, 874, 846, 1000), period=(96, 30)))
GOBLIN_IRON = tex(GOBLIN, (1490, 680, 1670, 860), tint=(1.15, 1.12, 1.2), period=(40, 40))
GOBLIN_LOG = ("wash", 0.5, (150, 88, 48), tex(GOBLIN, (20, 530, 460, 680), tint=(1.6, 1.2, 1.0), period=(None, 60)))
CAP_WOOD = tex(GOBLIN, (420, 110, 620, 330), tint=(0.95, 0.78, 0.66))
_SNOWFALL = "war3.w3mod:terrainart/lordaeronwinter/lordw_snow.dds"
SNOW = tex(_SNOWFALL, (260, 4, 318, 62), tint=(0.88, 0.86, 0.87), period=(52, 52))
SNOW_SHADE = tex(_SNOWFALL, (260, 4, 318, 62), tint=(0.76, 0.75, 0.78), period=(52, 52))
CAP_RIBS = ("tile", 9, 1, ("folds", (112, 54, 26), (206, 122, 58)))
CAP_BAND = (74, 44, 34)
VIOLET = ("folds", (74, 44, 104), (158, 110, 186))
VIOLET_HEM = (54, 34, 72)
TEAL_TRIM = ("zigzag", (184, 184, 204), (70, 122, 140))
LEATHER = (112, 84, 78)
ICICLE = (178, 200, 226)
SOOT = (30, 24, 34)
COPPER = (196, 126, 74)
COPPER_PIPE = ("rings", (188, 124, 78), (128, 178, 200))
BLUE_CLOTH = ("folds", (44, 82, 150), (92, 142, 214))
LAMPLIGHT = (255, 214, 132)


def _lathe(mesh, cx, cy, rings, sides, turn=0.0, square=None):
    """A round body turned on its axis at (cx, cy): `rings` from its foot up,
    each (radius, height, the paint of the band up to the next one; None:
    nothing there). It shades round and, where two bands meet at less than
    some fifty degrees, up. `square`: instead of round, four-sided with
    rounded corners, so many times as wide and as deep."""
    circle = [_cos_sin(turn + 2.0 * pi * k / sides) for k in range(sides + 1)]
    facing = circle
    if square:
        out, facing = [], []
        for c, s in circle:                                    # on c^4 + s^4 = 1, and which way that faces
            q = 1.0 / sqrt(sqrt(c * c * c * c + s * s * s * s))
            c, s = c * q, s * q
            out.append((c * square[0], s * square[1]))
            nx, ny = c * c * c / square[0], s * s * s / square[1]
            size = sqrt(nx * nx + ny * ny)
            facing.append((nx / size, ny / size))
        circle = out
    flat = []
    for (r0, z0, _), (r1, z1, _) in zip(rings, rings[1:]):
        length = sqrt((z1 - z0) ** 2 + (r1 - r0) ** 2) or 1.0
        flat.append(((z1 - z0) / length, (r0 - r1) / length, length))
    for b, (nr, nz, length) in enumerate(flat):
        r0, z0, paint = rings[b]
        r1, z1, _ = rings[b + 1]
        if paint is None:
            continue
        ends = []
        for other in (b - 1, b + 1):
            n = (nr, nz)
            if 0 <= other < len(flat) and flat[other][0] * nr + flat[other][1] * nz > 0.62:
                a, c = nr + flat[other][0], nz + flat[other][1]
                size = sqrt(a * a + c * c)
                n = (a / size, c / size)
            ends.append(n)
        (r_low, z_low), (r_high, z_high) = ends
        for k in range(sides):
            (c0, s0), (c1, s1) = circle[k], circle[k + 1]
            quad = [(cx + r0 * c0, cy + r0 * s0, z0), (cx + r0 * c1, cy + r0 * s1, z0),
                    (cx + r1 * c1, cy + r1 * s1, z1), (cx + r1 * c0, cy + r1 * s0, z1)]
            (c0, s0), (c1, s1) = facing[k], facing[k + 1]
            normals = [(r_low * c0, r_low * s0, z_low), (r_low * c1, r_low * s1, z_low),
                       (r_high * c1, r_high * s1, z_high), (r_high * c0, r_high * s0, z_high)]
            uvs = [(k / sides, 0.0), ((k + 1) / sides, 0.0), ((k + 1) / sides, 1.0), (k / sides, 1.0)]
            mesh.face(quad, paint, normals, uvs, (pi * (r0 + r1), length), (True, False))


def _ridge(mesh, a, b, profile, paint, step=12.0, uneven=1.2, seed=0):
    """Snow lying along a straight top from `a` to `b` (x, y, z): `profile`
    across it, from its one side to the other ((out, up) each), a little
    higher and wider here than there."""
    dx, dy, dz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    length = sqrt(dx * dx + dy * dy)
    ox, oy = dy / length, -dx / length
    n = max(2, int(length / step))
    normals = []
    for k in range(len(profile)):
        (p, q), (r, s) = profile[max(0, k - 1)], profile[min(len(profile) - 1, k + 1)]
        size = sqrt((r - p) ** 2 + (s - q) ** 2) or 1.0
        o, z = (q - s) / size, (r - p) / size
        normals.append((ox * o, oy * o, z))
    rows, across = [], [0.0]
    for (p, q), (r, s) in zip(profile, profile[1:]):
        across.append(across[-1] + sqrt((r - p) ** 2 + (s - q) ** 2))
    for i in range(n + 1):
        t = i / float(n)
        lump = uneven * (((i * 37 + seed * 53) % 11) / 5.0 - 1.0) if 0 < i < n else 0.0
        wide = 1.0 + 0.045 * (((i * 29 + seed * 31) % 7) / 3.0 - 1.0)
        rows.append([(a[0] + dx * t + ox * o * wide, a[1] + dy * t + oy * o * wide,
                      a[2] + dz * t + z + lump * (1.0 if 0 < k < len(profile) - 1 else 0.3))
                     for k, (o, z) in enumerate(profile)])
    for i in range(n):
        for k in range(len(profile) - 1):
            u0, u1 = length * i / n + 7.0 * seed, length * (i + 1) / n + 7.0 * seed
            mesh.face([rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]], paint,
                      [normals[k], normals[k + 1], normals[k + 1], normals[k]],
                      [(u0, across[k]), (u0, across[k + 1]), (u1, across[k + 1]), (u1, across[k])], (1.0, 1.0))


WALL_TALL = 48.0
WALL_SNOW = ((-12.5, -5.0), (-12.8, 1.0), (-8.5, 5.5), (0.0, 7.5), (8.5, 5.5), (12.8, 1.0), (12.5, -5.0))


def town_wall(mesh, dx, dy):
    """A straight stretch of the town's wall, (dx, dy) long, the town on its
    left: battered plaster, snow along its top and drifted at its foot."""
    length = sqrt(dx * dx + dy * dy)
    ox, oy = dy / length, -dx / length
    foot, top = 16.0, 9.5
    size = sqrt(WALL_TALL ** 2 + (foot - top) ** 2)
    for side in (1.0, -1.0):
        a, b = (-0.5, 0.5) if side > 0 else (0.5, -0.5)
        n = (side * ox * WALL_TALL / size, side * oy * WALL_TALL / size, (foot - top) / size)
        for z0, z1, o0, o1, paint in ((0.0, WALL_TALL, foot, top, PLASTER), (0.0, 6.0, foot + 4.0, foot - 0.4, SNOW_SHADE)):
            quad = [(dx * t + side * ox * o, dy * t + side * oy * o, z)
                    for t, o, z in ((a, o0, z0), (b, o0, z0), (b, o1, z1), (a, o1, z1))]
            mesh.face(quad, paint, [n if z1 > 8.0 else (0.6 * n[0], 0.6 * n[1], 0.8)] * 4,
                      [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)], (length, z1 - z0))
    seed = int(abs(dx) + 3 * abs(dy))
    _ridge(mesh, (-0.5 * dx, -0.5 * dy, WALL_TALL), (0.5 * dx, 0.5 * dy, WALL_TALL), WALL_SNOW, SNOW, seed=seed)
    for side in (1.0, -1.0):                                  # icicles along its eaves
        t, k = 5.0, seed
        while t < length - 5.0:
            k = (k * 73 + 41) % 1009
            wide, long = 1.3 + (k % 5) * 0.25, 3.5 + (k % 11) * 0.75
            o, z = side * 12.6, WALL_TALL - 4.4
            x, y = dx * (t / length - 0.5) + ox * o, dy * (t / length - 0.5) + oy * o
            ux, uy = dx / length * wide * side, dy / length * wide * side
            tip = (x - 0.12 * side * ox, y - 0.12 * side * oy, z - long)
            mesh.face([(x - ux, y - uy, z), tip, (x + ux, y + uy, z)], ICICLE, [(0.7 * side * ox, 0.7 * side * oy, 0.7)] * 3)
            t += 4.5 + (k % 7) * 1.7


def town_post(mesh):
    """One of the round posts the wall runs between: plaster, a collar of
    snow, a ribbed cap of orange wood."""
    r, z = 16.0, 56.0
    _lathe(mesh, 0.0, 0.0, [(r + 5.0, 0.0, SNOW_SHADE), (r + 0.4, 6.0, PLASTER), (r - 1.5, z - 7.0, SNOW_SHADE),
                            (r + 2.6, z - 5.0, SNOW), (r + 3.0, z, SNOW), (r, z + 4.4, SNOW), (r - 5.4, z + 5.6, CAP_BAND),
                            (r - 5.2, z + 8.4, CAP_RIBS), (r - 1.6, z + 13.0, CAP_RIBS), (r - 1.8, z + 18.0, CAP_BAND),
                            (r - 3.6, z + 20.0, CAP_RIBS), (r - 9.0, z + 24.0, CAP_BAND), (r - 12.5, z + 27.0, CAP_BAND),
                            (0.2, z + 27.6, None)], 18)


def _leaf(mesh, hinge, way, wide, tall, paint, edge):
    """A door's leaf hung at `hinge` (x, y), running `wide` units along
    `way`: its face, its back, its top."""
    (x, y), (ux, uy) = hinge, way
    ox, oy = uy, -ux
    square = [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]
    front = [(x, y, 2.0), (x + ux * wide, y + uy * wide, 2.0), (x + ux * wide, y + uy * wide, tall), (x, y, tall)]
    back = [(p[0] - 5.0 * ox, p[1] - 5.0 * oy, p[2]) for p in front]
    mesh.face(front, paint, [(ox, oy, 0.0)] * 4, square, (wide, tall))
    mesh.face([back[1], back[0], back[3], back[2]], paint, [(-ox, -oy, 0.0)] * 4, square, (wide, tall))
    mesh.face([front[3], front[2], back[2], back[3]], edge, [(0.0, 0.0, 1.0)] * 4, square, (wide, 5.0))
    mesh.face([front[1], back[1], back[2], front[2]], edge, [(ux, uy, 0.0)] * 4, square, (5.0, tall))


def town_gate(mesh, dx, dy):
    """The town's gate across (dx, dy), the town on its left: two stout posts
    shod with iron, a great log over them under snow, two leaves of iron and
    crossed copper ajar outward, a lamp on each post."""
    length = sqrt(dx * dx + dy * dy)
    ux, uy = dx / length, dy / length
    ox, oy = uy, -ux
    ends = [(-0.5 * dx, -0.5 * dy), (0.5 * dx, 0.5 * dy)]
    for x, y in ends:
        _lathe(mesh, x, y, [(23.0, 0.0, SNOW_SHADE), (19.6, 5.0, GOBLIN_IRON), (19.2, 20.0, CAP_BAND), (18.0, 21.0, PLASTER),
                            (16.8, 74.0, CAP_BAND), (18.6, 75.0, GOBLIN_IRON), (18.6, 92.0, CAP_BAND), (0.2, 93.0, None)], 18)
        lx, ly = x + 20.0 * ox, y + 20.0 * oy
        _lathe(mesh, lx, ly, [(3.0, 40.0, CAP_BAND), (5.6, 42.0, LAMPLIGHT), (6.2, 50.0, LAMPLIGHT), (5.4, 57.0, CAP_BAND),
                              (7.2, 57.5, CAP_BAND), (0.6, 66.0, COPPER), (0.2, 68.0, None)], 12)
    a = (ends[0][0] - 23.0 * ux, ends[0][1] - 23.0 * uy, 103.0)
    b = (ends[1][0] + 23.0 * ux, ends[1][1] + 23.0 * uy, 103.0)

    def on(t, z=0.0):
        return a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + z
    mesh.tube([on(0.0), on(0.25), on(0.5), on(0.75), on(1.0)], [12.0, 11.6, 11.4, 11.6, 12.0], 16, GOBLIN_LOG)
    for t in (0.0, 1.0):                                       # its ends, shod in copper; three bands
        s = 1.0 if t == 0.0 else -1.0
        mesh.tube([on(t - 0.012 * s), on(t), on(t + 0.09 * s), on(t + 0.1 * s)], [9.0, 14.4, 14.4, 11.0], 16, COPPER)
    for t in (0.32, 0.5, 0.68):
        mesh.tube([on(t - 0.02), on(t - 0.018), on(t + 0.018), on(t + 0.02)], [11.0, 13.0, 13.0, 11.0], 16, CAP_BAND)
    _ridge(mesh, on(0.12, 10.0), on(0.88, 10.0), ((-9.0, -4.0), (-7.6, 1.0), (0.0, 4.6), (7.6, 1.0), (9.0, -4.0)), SNOW,
           uneven=0.8, seed=5)
    door = ("frame", GOBLIN_IRON, ("lattice", COPPER, SOOT))
    wide = 0.5 * (length - 36.0) * 1.02
    c, s = _cos_sin(0.3)
    _leaf(mesh, (ends[0][0] + 18.0 * ux + 6.0 * ox, ends[0][1] + 18.0 * uy + 6.0 * oy), (c * ux + s * ox, c * uy + s * oy),
          wide, 80.0, door, COPPER)
    x, y = ends[1][0] - 18.0 * ux + 6.0 * ox, ends[1][1] - 18.0 * uy + 6.0 * oy
    way = (-c * ux + s * ox, -c * uy + s * oy)                 # hung at its far end: drawn from its free edge
    _leaf(mesh, (x + way[0] * wide, y + way[1] * wide), (-way[0], -way[1]), wide, 80.0, door, COPPER)
    dark = [(ends[0][0] - 6.0 * ox, ends[0][1] - 6.0 * oy, 0.0), (ends[1][0] - 6.0 * ox, ends[1][1] - 6.0 * oy, 0.0),
            (ends[1][0] - 6.0 * ox, ends[1][1] - 6.0 * oy, 92.0), (ends[0][0] - 6.0 * ox, ends[0][1] - 6.0 * oy, 92.0)]
    mesh.face(dark, SOOT, [(ox, oy, 0.0)] * 4)


def _dome(mesh, x, y, r, z, high, blocks, sides=28):
    """The upper half of a hut: a dome of ice blocks on a radius `r` at the
    height `z`, `high` tall, snow on its top, a soot-black hole with flaps of
    leather round it."""
    rings = [(r, z, ("tile", 18, 1, TEAL_TRIM)), (1.01 * r, z + 0.13 * r, blocks)]
    base = z + 0.13 * r
    for k in range(1, 7):
        c, s = _cos_sin(0.5 * pi * k / 7.6)
        rings.append((1.01 * r * c, base + high * s, blocks if k < 4 else SNOW))
    top_r, top_z = rings[-1][0], rings[-1][1]
    rings[-1] = (top_r, top_z, None)
    _lathe(mesh, x, y, rings, sides)
    _lathe(mesh, x, y, [(top_r * 1.04, top_z - 1.0, LEATHER), (top_r * 1.1, top_z + 0.05 * r, LEATHER),
                        (top_r * 0.72, top_z + 0.17 * r, SOOT), (top_r * 0.5, top_z + 0.1 * r, SOOT),
                        (0.2, top_z + 0.09 * r, None)], 16)
    for k in range(9):
        c, s = _cos_sin(2.0 * pi * (k + 0.5) / 9)
        c0, s0 = _cos_sin(2.0 * pi * (k + 0.24) / 9)
        c1, s1 = _cos_sin(2.0 * pi * (k + 0.76) / 9)
        z1 = top_z + 0.06 * r
        far = top_r * 1.5
        mesh.face([(x + top_r * c0, y + top_r * s0, z1), (x + far * c, y + far * s, z1 - 0.13 * r),
                   (x + top_r * c1, y + top_r * s1, z1)], LEATHER, [(0.45 * c, 0.45 * s, 0.89)] * 3)


def _doorway(mesh, x, y, wide, tall, lit=(255, 190, 104)):
    """A low door that faces south at (x, y): a frame of orange wood, the
    fire's light inside."""
    half = 0.5 * wide
    mesh.face([(x - half, y, 0.0), (x + half, y, 0.0), (x + half, y, tall), (x - half, y, tall)], SOOT, [(0.0, -1.0, 0.0)] * 4)
    mesh.face([(x - 0.6 * half, y - 0.5, 0.0), (x + 0.6 * half, y - 0.5, 0.0), (x + 0.5 * half, y - 0.5, 0.72 * tall),
               (x - 0.5 * half, y - 0.5, 0.72 * tall)], lit, [(R.kart.LX, R.kart.LY, R.kart.LZ)] * 4)
    for side in (-1.0, 1.0):
        mesh.block(x + side * half - 2.4, y - 5.0, x + side * half + 2.4, y + 2.0, 0.0, tall + 2.0, CAP_BAND, COPPER)
    mesh.block(x - half - 5.0, y - 6.0, x + half + 5.0, y + 2.0, tall, tall + 5.0, GOBLIN_LOG, COPPER)


def town_hut(mesh, r=46.0):
    """A goblin's round hut: a wall of ice blocks with a trim of teal teeth,
    a skirt of violet cloth, a dome over it."""
    _lathe(mesh, 0.0, 0.0, [(0.98 * r, 0.0, SNOW_SHADE), (0.9 * r, 0.1 * r, ICE_BLOCKS),
                            (0.88 * r, 0.46 * r, ("tile", 20, 1, TEAL_TRIM)), (0.88 * r, 0.62 * r, ICE_BLOCKS),
                            (0.88 * r, 0.8 * r, None)], 28)
    _lathe(mesh, 0.0, 0.0, [(1.05 * r, 0.7 * r, VIOLET_HEM), (1.08 * r, 0.78 * r, ("tile", 26, 1, VIOLET)),
                            (0.9 * r, 1.0 * r, None)], 28)
    _dome(mesh, 0.0, 0.0, 0.9 * r, 0.97 * r, 0.6 * r, ICE_BLOCKS)
    _doorway(mesh, 0.0, -0.93 * r, 0.44 * r, 0.42 * r)


def town_hall(mesh, r=76.0):
    """The town's largest round house: the hut's build, poles leaning on it
    all round."""
    town_hut(mesh, r)
    for k in range(12):
        c, s = _cos_sin(2.0 * pi * (k + 0.5) / 12)
        mesh.tube([(q * r * c, q * r * s, z * r) for q, z in ((1.24, 0.0), (1.02, 0.86), (0.96, 1.12))], [3.2, 2.8, 1.6], 8,
                  GOBLIN_LOG)


def town_inn(mesh, wide=176.0, deep=140.0):
    """The inn: a four-sided house of ice blocks as large as four huts, its
    walls leaning in under a violet hem to a low roof with a crown, the ends
    of its rafters out of it."""
    x, y = 0.5 * wide, 0.5 * deep
    box = (1.0, deep / wide)
    _lathe(mesh, 0.0, 0.0, [(x + 7.0, 0.0, SNOW_SHADE), (x + 1.0, 6.0, ("tile", 30, 1, TEAL_TRIM)), (x - 1.0, 18.0, ICE_BLOCKS),
                            (0.82 * x, 50.0, None)], 48, square=box)
    _lathe(mesh, 0.0, 0.0, [(0.96 * x, 43.0, VIOLET_HEM), (0.985 * x, 47.0, ("tile", 44, 1, VIOLET)), (0.84 * x, 60.0, None)],
           48, square=box)
    _lathe(mesh, 0.0, 0.0, [(0.84 * x, 58.0, ("tile", 26, 1, TEAL_TRIM)), (0.82 * x, 66.0, ICE_ROOF), (0.66 * x, 82.0, ICE_ROOF),
                            (0.5 * x, 91.0, SNOW), (0.34 * x, 96.0, SNOW), (0.2 * x, 98.0, None)], 48, square=box)
    _lathe(mesh, 0.0, 0.0, [(0.25 * x, 95.0, LEATHER), (0.26 * x, 101.0, LEATHER), (0.18 * x, 110.0, SOOT), (0.12 * x, 104.0, SOOT),
                            (0.2, 103.0, None)], 18)
    for k in range(9):
        c, s = _cos_sin(2.0 * pi * (k + 0.5) / 9)
        c0, s0 = _cos_sin(2.0 * pi * (k + 0.24) / 9)
        c1, s1 = _cos_sin(2.0 * pi * (k + 0.76) / 9)
        r = 0.255 * x
        mesh.face([(r * c0, r * s0, 101.0), (1.5 * r * c, 1.5 * r * s, 97.0), (r * c1, r * s1, 101.0)], LEATHER,
                  [(0.45 * c, 0.45 * s, 0.89)] * 3)
    for px in (-0.66, -0.4, 0.4, 0.66):                        # the ends of its rafters
        mesh.tube([(px * x, -0.8 * y, 40.0), (px * x, -y - 8.0, 34.0)], [4.6, 4.6], 10, GOBLIN_LOG)
        mesh.tube([(px * x, -y - 7.6, 34.0), (px * x, -y - 8.6, 33.9)], [4.6, 0.4], 10, COPPER)
    for side in (-1.0, 1.0):
        for py in (-0.5, 0.0, 0.5):
            mesh.tube([(side * 0.8 * x, py * y, 40.0), (side * (x + 8.0), py * y, 34.0)], [4.6, 4.6], 10, GOBLIN_LOG)
            mesh.tube([(side * (x + 7.6), py * y, 34.0), (side * (x + 8.6), py * y, 33.9)], [4.6, 0.4], 10, COPPER)
    _doorway(mesh, 0.0, -y - 2.0, 34.0, 28.0)
    _awning(mesh, 0.0, -y - 3.0, 60.0, 24.0, 38.0)


def _awning(mesh, x, y, wide, out, high):
    """Blue cloth stretched from a wall that faces south at (x, y), out over
    two poles."""
    half = 0.5 * wide
    back, front = high, high - 9.0
    n = 6
    for k in range(n):
        a, b = x - half + wide * k / n, x - half + wide * (k + 1) / n
        mesh.face([(a, y - out, front), (b, y - out, front), (b, y, back), (a, y, back)], BLUE_CLOTH,
                  [(0.0, -0.33, 0.94)] * 4, [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)])
        mesh.face([(a, y - out, front - 5.0), (b, y - out, front - 5.0), (b, y - out, front), (a, y - out, front)], BLUE_CLOTH,
                  [(0.0, -1.0, 0.0)] * 4, [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)])
    for px in (x - half + 2.0, x + half - 2.0):
        mesh.prism(px, y - out + 1.0, 0.0, front, 1.8, 1.6, 8, GOBLIN_LOG, COPPER)


def town_stall(mesh):
    """A trader's stall inside the wall: blue cloth on poles, crates and a
    barrel under it."""
    for px in (-28.0, 28.0):
        mesh.prism(px, 12.0, 0.0, 36.0, 2.0, 1.8, 8, GOBLIN_LOG, COPPER)
    _awning(mesh, 0.0, 14.0, 62.0, 34.0, 38.0)
    mesh.block(-22.0, -8.0, -4.0, 8.0, 0.0, 15.0, GOBLIN_LOG, CAP_WOOD)
    mesh.block(-19.0, -4.0, -7.0, 7.0, 15.0, 25.0, GOBLIN_LOG, CAP_WOOD)
    mesh.block(16.0, -14.0, 31.0, -1.0, 0.0, 13.0, GOBLIN_LOG, CAP_WOOD)
    _lathe(mesh, 6.0, -3.0, [(6.4, 0.0, GOBLIN_LOG), (8.0, 8.0, GOBLIN_LOG), (6.6, 16.0, CAP_WOOD), (0.2, 16.4, None)], 12)


def town_workshop(mesh, r=54.0):
    """The tinkers' workshop: a hut on a drum of iron, and a crane's arm of
    copper pipe that holds a six-sided sign high over the wall."""
    _lathe(mesh, 0.0, 0.0, [(1.08 * r, 0.0, SNOW_SHADE), (1.0 * r, 0.1 * r, GOBLIN_IRON), (0.97 * r, 0.34 * r, CAP_BAND),
                            (0.93 * r, 0.36 * r, ICE_BLOCKS), (0.9 * r, 0.8 * r, None)], 28)
    _lathe(mesh, 0.0, 0.0, [(1.03 * r, 0.7 * r, VIOLET_HEM), (1.06 * r, 0.78 * r, ("tile", 28, 1, VIOLET)),
                            (0.9 * r, 1.0 * r, None)], 28)
    _dome(mesh, 0.0, 0.0, 0.9 * r, 0.97 * r, 0.55 * r, ICE_BLOCKS)
    _doorway(mesh, 0.0, -1.02 * r, 0.42 * r, 0.42 * r)
    arm = [(0.58 * r, 0.12 * r, 0.9 * r), (0.78 * r, 0.1 * r, 1.5 * r), (0.72 * r, 0.05 * r, 2.05 * r), (0.4 * r, 0.0, 2.5 * r),
           (0.02 * r, -0.06 * r, 2.78 * r)]
    for k in range(4):
        mesh.tube([arm[k], tuple(0.5 * (p + q) for p, q in zip(arm[k], arm[k + 1])), arm[k + 1]],
                  [11.5 - 1.4 * k, 11.0 - 1.4 * k, 10.2 - 1.4 * k], 12, COPPER_PIPE)
        _lathe(mesh, arm[k][0], arm[k][1], [(4.0, arm[k][2] - 12.0, GOBLIN_IRON), (14.0 - 1.4 * k, arm[k][2] - 5.0, GOBLIN_IRON),
                                            (14.0 - 1.4 * k, arm[k][2] + 5.0, GOBLIN_IRON), (4.0, arm[k][2] + 12.0, None)], 12)
    x, y, z, big = -0.42 * r, -0.2 * r, 2.95 * r, 0.82 * r
    rim, face = [], []
    for k in range(6):
        c, s = _cos_sin(2.0 * pi * k / 6 + pi / 6)
        rim.append((c, s))
    for k in range(6):
        (c0, s0), (c1, s1) = rim[k], rim[(k + 1) % 6]
        outer = [(x + big * c0, y, z + big * s0), (x + big * c1, y, z + big * s1)]
        inner = [(x + 0.74 * big * c0, y, z + 0.74 * big * s0), (x + 0.74 * big * c1, y, z + 0.74 * big * s1)]
        mesh.face([inner[0], outer[0], outer[1], inner[1]], CAP_WOOD, [(0.0, -1.0, 0.25)] * 4,
                  [(0.1, 0.1), (0.1, 0.9), (0.9, 0.9), (0.9, 0.1)])
        mesh.face([(x, y + 1.0, z), (inner[0][0], y + 1.0, inner[0][2]), (inner[1][0], y + 1.0, inner[1][2])],
                  ("folds", (54, 66, 44), (116, 132, 82)), [(0.0, -1.0, 0.0)] * 3, [(0.5, 0.2), (0.0, 1.0), (1.0, 1.0)])
        n = (0.5 * (c0 + c1), 0.0, 0.5 * (s0 + s1))
        mesh.face([outer[0], (outer[0][0], y + 9.0, outer[0][2]), (outer[1][0], y + 9.0, outer[1][2]), outer[1]],
                  SNOW if n[2] > 0.5 else CAP_BAND, [n] * 4)
        _lathe(mesh, outer[0][0] * 0.985 + x * 0.015, y - 1.0, [(0.5, outer[0][2] - 4.0, COPPER), (4.4, outer[0][2], COPPER),
                                                                (0.5, outer[0][2] + 4.0, None)], 8)


MESHES = {"town_wall": town_wall, "town_post": town_post, "town_gate": town_gate, "town_hut": town_hut,
          "town_hall": town_hall, "town_inn": town_inn, "town_stall": town_stall, "town_workshop": town_workshop,
          "great_anvil": great_anvil, "great_pump": great_pump, "pump": pump,
          "training_dummy": training_dummy, "sack_dummy": sack_dummy,
          "root_arch": root_arch, "raid_door": raid_door, "spine_arch": spine_arch}


def build(name, yaw=270, scale=1.0, wc3=None, limit=None):
    """(loaded, triangles) for wc3render.render: the named mesh at `scale`
    world units per mesh unit, turned `yaw` degrees counter-clockwise from
    its authored facing (270, as a model's default, leaves it unturned);
    its textures read from the extracted Warcraft III files under `wc3`, at
    most `limit` texels a side (wc3render.read_dds). A mesh that is made to
    measure takes its numbers after its name: "town_wall:-92,30"."""
    mesh = Mesh()
    base, _, numbers = name.partition(":")
    MESHES[base](mesh, *(float(v) for v in numbers.split(",") if numbers))
    c, s = R.YAWS[(yaw - 270) % 360]
    triangles = []
    for pts, normals, uvs, m in mesh.triangles:
        posed = tuple((scale * (x * c - y * s), scale * (x * s + y * c), scale * z) for x, y, z in pts)
        turned = tuple((nx * c - ny * s, nx * s + ny * c, nz) for nx, ny, nz in normals)
        triangles.append((posed, turned, uvs, m))
    return _loaded(mesh, wc3, limit), triangles
