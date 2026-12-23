"""Zone runs' pictures: a road through a whole zone, painted in parts.

A zone at three units to the yard (zone_layouts.py) is far larger than a
picture may be, and most of it is never on the screen: the karts keep to the
road's corridor and the camera to the karts. So `cover` works out which
ground a camera can show and covers it with pictures of at most 1024 a
side, and each is painted on its own (`paint_part`), a margin wider than
itself, by the painters of a battleground's sprint (battleground_paint.py).
Everything that repeats or varies goes by the world's own coordinates
(city_paint.WINDOW), so two parts painted apart meet without a seam.

The woods (`woods`) are laid out here, by the layout's `woods`: great trees
along both sides of the road, thick woods behind them, and the forest floor's
undergrowth. A tree whose crown reaches over ground a kart can drive on is
drawn above the karts: it stands in the course's `canopy` (Zones.lua: where
each stands and which cell of Canopy.tga it is) and only its foot and its
shadow are painted on the ground. Every other tree is in the pictures.

A long road goes through country that changes. A layout may name its
`stretches` (each from a point of the road on): which of the trees grow
there and how close, what grows on the ground, and its mood (`Moods`: how the
light falls off beside the road, its colour, the air's), one passing into
the next. Without them the whole zone is of one kind (`gloom`).

A road need not keep to the terrain. It may run through the rock
(`burrows`: the ground's picture shows the way inside, dark between its
mouths; the rock over it and the arches at its mouths are one of the
canopy's pieces, which fades as the player's kart goes in under it) and over
a gulf (`causeways`: a bridge of rock from bank to bank, the ground far
below it in a haze: `chasms`).

Standard library only; runs under Python 3.9+ and, some six times faster,
under PyPy.
"""
from array import array
from math import ceil, floor, sqrt
from pathlib import Path

import city_paint
from battleground_paint import (Picture, Survey, Tileset, _Noise, _bilinear, _bridges, _mix, _put, _shade, _tile,
                                paint_circuit_finish, paint_circuit_water, paint_cliffs, paint_ground,
                                paint_sprint_bridges, paint_sprint_course, relief_light, survey_heights)
from city_layouts import KART
from city_paint import Street, sprite_for
from paintkit import hash2
from wc3render import forget_textures

SCRIPTS = Path(__file__).resolve().parent
MARGIN = 128                        # a part is painted this much wider than its picture, every way
VIEW = (800 / 1.5, 480 / 1.5)       # what the camera shows, world units (UI.lua's canvas at its zoom)
LOOK_AHEAD = 60                     # how far ahead of the kart it looks (Presentation.follow)


class LaneField:
    """The distance from the course's middle, on a grid of `cell` units, out
    to `reach` (farther: `reach`): read between its cells."""

    def __init__(self, line, width, height, reach=720, cell=8):
        self.cell, self.reach = cell, float(reach)
        self.cols, self.rows = width // cell + 1, height // cell + 1
        cols, rows = self.cols, self.rows
        far = float(reach) * reach
        field = array("d", [far]) * (cols * rows)
        self.segment = segment = array("i", [-1]) * (cols * rows)
        for k in range(1, len(line)):
            (ax, ay), (bx, by) = line[k - 1], line[k]
            dx, dy = bx - ax, by - ay
            length = dx * dx + dy * dy
            if length == 0.0:
                continue
            c0, c1 = max(0, int((min(ax, bx) - reach) // cell)), min(cols - 1, int((max(ax, bx) + reach) // cell) + 1)
            r0, r1 = max(0, int((min(ay, by) - reach) // cell)), min(rows - 1, int((max(ay, by) + reach) // cell) + 1)
            for r in range(r0, r1 + 1):
                y = r * cell
                base = r * cols
                for c in range(c0, c1 + 1):
                    x = c * cell
                    t = ((x - ax) * dx + (y - ay) * dy) / length
                    t = 0.0 if t < 0.0 else (1.0 if t > 1.0 else t)
                    ex, ey = x - ax - t * dx, y - ay - t * dy
                    d = ex * ex + ey * ey
                    if d < field[base + c]:
                        field[base + c] = d
                        segment[base + c] = k
        for i in range(cols * rows):
            field[i] = sqrt(field[i])
        self.field = field

    def at(self, x, y):
        cell, cols = self.cell, self.cols
        u, v = x / cell, y / cell
        c, r = int(u // 1), int(v // 1)
        c = 0 if c < 0 else (cols - 2 if c > cols - 2 else c)
        r = 0 if r < 0 else (self.rows - 2 if r > self.rows - 2 else r)
        fu, fv = min(1.0, max(0.0, u - c)), min(1.0, max(0.0, v - r))
        i = r * cols + c
        f = self.field
        a = f[i] + (f[i + 1] - f[i]) * fu
        b = f[i + cols] + (f[i + cols + 1] - f[i + cols]) * fu
        return a + (b - a) * fv

    def along(self, x, y):
        """The segment of the line nearest (x, y) (k joins points k - 1 and
        k), by the nearest cell; 1 where the line is out of reach."""
        c = min(self.cols - 1, max(0, int((x + self.cell / 2) // self.cell)))
        r = min(self.rows - 1, max(0, int((y + self.cell / 2) // self.cell)))
        return max(1, self.segment[r * self.cols + c])


def _smooth(t):
    return t * t * (3.0 - 2.0 * t)


class Moods:
    """The stretches of a road (d["stretches"], in its order: each {"name",
    "from": a point of the road (the first has none), "mood", ...}) and, by
    segment of its line, the light there: a mix of the two moods it lies
    between, over d["blend"] units round where one gives way to the next.

    A mood (d["moods"][name]): `light` ((distance from the road's middle,
    light of 1), ...); `flecks` (the light between the patches of sun on the
    road, and in them); `tint` and `tone`, what stays of each colour in full
    light and in none; `air`, the colour that dark ground and dark trees
    fade to; `under`, how thick the undergrowth is, and `packed`, how much of
    the street's packed snow lies there (of 1; without it none)."""

    PARTS = ("flecks", "tint", "tone", "air")

    def __init__(self, d, line):
        self.stretches = d["stretches"]
        arcs = [0.0]
        for i in range(1, len(line)):
            arcs.append(arcs[-1] + sqrt((line[i][0] - line[i - 1][0]) ** 2 + (line[i][1] - line[i - 1][1]) ** 2))
        self.starts = [0.0]
        for stretch in self.stretches[1:]:
            x, y = stretch["from"]
            k = min(range(len(line)), key=lambda i: (line[i][0] - x) ** 2 + (line[i][1] - y) ** 2)
            self.starts.append(arcs[k])
        assert self.starts == sorted(self.starts), "the stretches follow the road"
        self.arcs = arcs
        reach = int(max(m["light"][-1][0] for m in d["moods"].values())) + 2
        curves = {name: [_curve(m["light"], v) for v in range(reach)] for name, m in d["moods"].items()}
        half = d["blend"] / 2.0
        self.curve, self.parts, made = [None], [None], {}
        for k in range(1, len(line)):
            arc = (arcs[k - 1] + arcs[k]) / 2
            i = self.at(arc)
            a, b, f = i, i, 0.0
            if i and arc - self.starts[i] < half:
                a, f = i - 1, _smooth(0.5 + (arc - self.starts[i]) / (2 * half))
            elif i + 1 < len(self.starts) and self.starts[i + 1] - arc < half:
                b, f = i + 1, _smooth(0.5 - (self.starts[i + 1] - arc) / (2 * half))
            key = (a, b, round(f, 2))
            if key not in made:
                f = key[2]
                one, two = self.stretches[a]["mood"], self.stretches[b]["mood"]
                ma, mb = d["moods"][one], d["moods"][two]
                made[key] = ([u + (v - u) * f for u, v in zip(curves[one], curves[two])],
                             tuple(u + (v - u) * f for part in self.PARTS for u, v in zip(ma[part], mb[part]))
                             + (ma.get("under", 1.0) + (mb.get("under", 1.0) - ma.get("under", 1.0)) * f,
                                ma.get("packed", 0.0) + (mb.get("packed", 0.0) - ma.get("packed", 0.0)) * f))
            curve, parts = made[key]
            self.curve.append(curve)
            self.parts.append(parts)

    def at(self, arc):
        """Which stretch the road is in `arc` units along it."""
        i = 0
        while i + 1 < len(self.starts) and self.starts[i + 1] <= arc:
            i += 1
        return i

    STEP, LEAP = 32, 1500.0

    def settle(self, lane, width, height):
        """How far along the road each place lies (`where`), evened out:
        inside a bend the road's nearest point leaps from one side of it to
        the other, and the light would with it. Two legs of the road (more
        than LEAP apart along it) keep their own."""
        step = self.STEP
        cols, rows = width // step + 2, height // step + 2
        field = [self.arcs[lane.along(min(width, c * step), min(height, r * step))]
                 for r in range(rows) for c in range(cols)]
        for _ in range(4):
            after = list(field)
            for r in range(rows):
                for c in range(cols):
                    own, total, n = field[r * cols + c], 0.0, 0
                    for rr in range(max(0, r - 2), min(rows, r + 3)):
                        for near in field[rr * cols + max(0, c - 2):rr * cols + min(cols, c + 3)]:
                            if -self.LEAP < near - own < self.LEAP:
                                total += near
                                n += 1
                    after[r * cols + c] = total / n
            field = after
        self.cols, self.rows, self.field = cols, rows, field
        self.segments, k = [], 1
        for arc in range(0, int(self.arcs[-1]) + 17, 8):
            while k + 1 < len(self.arcs) and self.arcs[k] < arc:
                k += 1
            self.segments.append(k)

    def where(self, x, y):
        """The segment of the line whose light falls on (x, y)."""
        u, v, cols, f = x / float(self.STEP), y / float(self.STEP), self.cols, self.field
        c, r = min(cols - 2, max(0, int(u))), min(self.rows - 2, max(0, int(v)))
        fu, fv, i = u - c, v - r, r * cols + c
        a, b, p, q = f[i], f[i + 1], f[i + cols], f[i + cols + 1]
        if max(a, b, p, q) - min(a, b, p, q) > self.LEAP:
            arc = f[i + (fu > 0.5) + cols * (fv > 0.5)]
        else:
            low, high = a + (b - a) * fu, p + (q - p) * fu
            arc = low + (high - low) * fv
        return self.segments[min(len(self.segments) - 1, max(0, int(arc / 8.0 + 0.5)))]

    def grade(self, k, v, shine=1.0):
        """How a sprite `v` units from the road's middle beside segment k is
        lit: (r, g, b multipliers of 256, r, g, b added)."""
        curve, (_, _, r0, g0, b0, r1, g1, b1, ar, ag, ab) = self.curve[k], self.parts[k][:11]
        light = min(1.0, 0.34 + 0.8 * curve[min(len(curve) - 1, int(v))])
        return graded((r0, g0, b0), (r1, g1, b1), (ar, ag, ab), light, shine)


def graded(tint, tone, air, light, shine=1.0):
    dark = 1.0 - light
    return tuple(int(256 * min(1.6, light * shine * (a + (b - a) * dark))) for a, b in zip(tint, tone)) + \
        tuple(int(c * dark) for c in air)


# ---------------------------------------------------------------------------
# Which ground a camera can show, and the pictures that cover it.


def shown(maps, width, height, slack=16):
    """The ground a camera can show while a kart stands anywhere it can:
    a grid of 32-unit squares, row 0 south (columns, rows, bytes)."""
    cell, cols, rows, open_ = maps["cell"], maps["columns"], maps["rows"], maps["grass"]
    half_w, half_h = VIEW[0] / 2 + LOOK_AHEAD + slack, VIEW[1] / 2 + LOOK_AHEAD + slack
    block = 32
    bcols, brows = width // block, height // block
    # The squares a kart can stand in, then those within the camera's reach
    # of one (the camera stops at the world's edge, so what it shows there
    # reaches a whole view in from it).
    stand = bytearray(bcols * brows)
    for r in range(rows):
        base, brow = r * cols, (r * cell // block) * bcols
        for c in range(cols):
            if open_[base + c]:
                stand[brow + c * cell // block] = 1
    seen = bytearray(bcols * brows)
    for br in range(brows):
        for bc in range(bcols):
            if not stand[br * bcols + bc]:
                continue
            x0, x1 = bc * block - half_w, (bc + 1) * block + half_w
            y0, y1 = br * block - half_h, (br + 1) * block + half_h
            if x0 < 0:
                x1 = max(x1, VIEW[0] + slack)
            if x1 > width:
                x0 = min(x0, width - VIEW[0] - slack)
            if y0 < 0:
                y1 = max(y1, VIEW[1] + slack)
            if y1 > height:
                y0 = min(y0, height - VIEW[1] - slack)
            for r in range(max(0, int(y0 // block)), min(brows, int(-(-y1 // block)))):
                base = r * bcols
                for c in range(max(0, int(x0 // block)), min(bcols, int(-(-x1 // block)))):
                    seen[base + c] = 1
    return bcols, brows, seen


def _pieces(length):
    """Picture widths (powers of two, 256 to 1024) covering `length` with
    the least left over, then the fewest pictures."""
    best = None
    for a in range(0, length // 1024 + 2):
        for b in range(0, 3):
            for c in range(0, 3):
                total = a * 1024 + b * 512 + c * 256
                if total >= length and (best is None or (total, a + b + c) < best[0]):
                    best = ((total, a + b + c), [1024] * a + [512] * b + [256] * c)
    return best[1]


def cover(maps, width, height, band=1024):
    """The course's pictures as world boxes (x0, y0, width, height), south to
    north and west to east: bands `band` tall, each the ground shown in it
    covered by pictures side by side, none over another."""
    bcols, brows, seen = shown(maps, width, height)
    block = 32
    out = []
    y0 = 0
    while y0 < height:
        tall = band
        while tall > height - y0:
            tall //= 2
        r0, r1 = y0 // block, (y0 + tall) // block
        used = [any(seen[r * bcols + c] for r in range(r0, r1)) for c in range(bcols)]
        runs, c = [], 0
        while c < bcols:
            if used[c]:
                start = c
                while c < bcols and used[c]:
                    c += 1
                if runs and start - runs[-1][1] < 4:
                    runs[-1][1] = c
                else:
                    runs.append([start, c])
            else:
                c += 1
        placed, right = [], width                    # from the east: what a run's pictures may reach to
        for a, b in reversed(runs):
            sizes = _pieces((b - a) * block)
            total = sum(sizes)
            x = a * block - (total - (b - a) * block) // 2 // block * block
            x = max(0, min(right - total, x))
            assert x <= a * block and x + total >= b * block, "a band's pictures lie side by side in the world"
            placed.append((x, sizes))
            right = x
        for x, sizes in reversed(placed):
            for size in sizes:
                out.append((x, y0, size, tall))
                x += size
        y0 += tall
    return out


# ---------------------------------------------------------------------------
# Sprites, as flat bytes.


class Flat:
    """A model's sprite (wc3render.render) as flat rows of bytes, and where
    its drawn body lies about the ground point it stands on: `box` (x0, y0,
    x1, y1: whole texels, world units) and `rim`, body texels all round its
    outline (for clearances)."""

    __slots__ = ("w", "h", "ox", "oy", "r", "g", "b", "a", "body", "box", "rim", "plan", "textures")

    def __init__(self, sprite):
        self.w, self.h, self.ox, self.oy = sprite["width"], sprite["height"], sprite["ox"], sprite["oy"]
        n = self.w * self.h
        self.r, self.g, self.b, self.a, self.body = (bytearray(n) for _ in range(5))
        i = 0
        for line, cover_ in zip(sprite["pixels"], sprite["body"]):
            for (r, g, b, a), body in zip(line, cover_):
                self.r[i], self.g[i], self.b[i], self.a[i], self.body[i] = r, g, b, a, body
                i += 1
        self.plan, self.textures = sprite["plan_points"], sprite["textures"]
        left, right, top, bottom = {}, {}, {}, {}
        for i, j in sprite["body_points"]:
            if i < left.get(j, 1 << 30):
                left[j] = i
            if i > right.get(j, -1):
                right[j] = i
            if j < top.get(i, 1 << 30):
                top[i] = j
            if j > bottom.get(i, -1):
                bottom[i] = j
        cols, rows_ = sorted(top), sorted(left)
        self.box = (cols[0] - self.ox, self.oy - 1 - rows_[-1], cols[-1] - self.ox + 1, self.oy - rows_[0])
        rim = {(left[j], j) for j in rows_[::5]} | {(right[j], j) for j in rows_[::5]}
        rim |= {(i, top[i]) for i in cols[::5]} | {(i, bottom[i]) for i in cols[::5]}
        self.rim = [(i - self.ox, self.oy - 1 - j) for i, j in sorted(rim)]


def flat_for(wc3, d, item, cache):
    key = ("flat", item["model"], item["sequence"], item["yaw"], item["scale"], item.get("tint"),
           tuple(item.get("recolor") or ()), item.get("alpha_shadow"), item.get("bare"), item.get("lift"),
           item.get("supersample"), item.get("plan_below"), tuple(sorted((item.get("replaceables") or {}).items())))
    if key not in cache:
        own = {}                                    # the row lists are heavy: only the flat bytes are kept
        city = dict(d, supersample=item["supersample"]) if item.get("supersample") else d
        cache[key] = Flat(sprite_for(wc3, city, item, own))
        forget_textures(1)
    return cache[key]


def lay(pic, s, X, Y, light=256, part="all", grade=None):
    """A flat sprite standing at (X, Y): its body at `light` (of 256) and its
    shadow, or only one `part` ("body", "shadow"). `grade`: instead of
    `light`, Moods.grade's six numbers."""
    w, h = pic.w, pic.h
    col0, row0 = X - s.ox, h - Y - s.oy
    c0, c1 = max(0, -col0), min(s.w, w - col0)
    if c0 >= c1:
        return
    pr, pg, pb = pic.r, pic.g, pic.b
    sr, sg, sb, sa, body = s.r, s.g, s.b, s.a, s.body
    for j in range(max(0, -row0), min(s.h, h - row0)):
        base, src = (row0 + j) * w + col0, j * s.w
        for c in range(c0, c1):
            k = src + c
            a = sa[k]
            if not a:
                continue
            solid = body[k] > 40
            if part == "body" and not solid or part == "shadow" and body[k]:
                continue
            i = base + c
            r, g, b = sr[k], sg[k], sb[k]
            if grade is not None:
                if solid:
                    r = min(255, (r * grade[0] >> 8) + grade[3])
                    g = min(255, (g * grade[1] >> 8) + grade[4])
                    b = min(255, (b * grade[2] >> 8) + grade[5])
            elif solid and light != 256:
                r, g, b = min(255, r * light >> 8), min(255, g * light >> 8), min(255, b * light >> 8)
            if a >= 255:
                pr[i], pg[i], pb[i] = r, g, b
            else:
                m = 255 - a
                pr[i] = (r * a + pr[i] * m + 127) // 255
                pg[i] = (g * a + pg[i] * m + 127) // 255
                pb[i] = (b * a + pb[i] * m + 127) // 255


# ---------------------------------------------------------------------------
# The woods.


class Ground:
    """What the layout asks of the ground: its water, its slope, the lane."""

    def __init__(self, d, g):
        self.w, self.h = g["width"], g["height"]
        self.sv = sv = Survey(SCRIPTS / d["survey"], d.get("mounds", ()))
        missing = sorted(set(sv.planes) - set(d["ground"]))
        if missing:
            raise SystemExit("LAYOUT: no tile for the client's ground %s" % ", ".join(missing))
        if d.get("tunnels"):            # a hole in the terrain filled from all of its rim, not from what one part sees
            sv.heights = survey_heights(sv, 0)
        self.lane = LaneField(g["centerline"], self.w, self.h, d.get("lane_reach", 720))
        self.pools = d["water"].get("pools", ())
        self._brooks(d, g)
        hts = self.heights = survey_heights(sv, 1)
        self.span = (min(hts), max(hts))
        self.chasms = d.get("chasms", ())
        cols, rows, gs = sv.cols, sv.rows, sv.grid
        steep = array("f", [0.0]) * (cols * rows)
        for r in range(rows):
            for c in range(cols):
                i = r * cols + c
                gx = hts[i + 1 if c + 1 < cols else i] - hts[i - 1 if c else i]
                gy = hts[i - cols if r else i] - hts[i + cols if r + 1 < rows else i]
                steep[i] = sv.scale * sqrt(gx * gx + gy * gy) / (2.0 * gs)
        self.steep = steep

    def _brooks(self, d, g):
        """The client's water, made to suit the course: beside the road it
        keeps a bank's width from the street; under each bridge the brook
        (d["course"]["bridge"]["river"]) runs from bank to bank the corridor
        wide, `depth` yards deep, its banks `inset` units inside the deck's
        ends, its own ends running out over `fade` units or into the water
        that is there."""
        sv, gs = self.sv, self.sv.grid
        spec = d["course"]["bridge"]
        river, wing = spec["river"], spec["wing"]
        if sv.water is None:
            sv.water = [0.0] * (sv.cols * sv.rows)
        near, wide, bank = g["roadRadius"] + 6.0, 34.0, _Noise(58, 991)
        wander, shore = river.get("wander", 0), _Noise(34, 993)          # how far a brook's banks bend in and out
        for i, depth in enumerate(sv.water):
            if depth > 0:
                r, c = divmod(i, sv.cols)
                x, y = (c + 0.5) * gs, self.h - (r + 0.5) * gs
                v = self.lane.at(x, y) - 44.0 * bank.at(int(x), int(y))     # a bank that wanders
                if v < near + wide:
                    sv.water[i] = depth * max(0.0, (v - near) / wide)
        for ax, ay, ux, uy, length in _bridges(d, g):
            mx, my = ax + ux * length / 2, ay + uy * length / 2
            reach = wing + length
            for r in range(max(0, int((self.h - my - reach) // gs)), min(sv.rows, int((self.h - my + reach) // gs) + 1)):
                y = self.h - (r + 0.5) * gs
                for c in range(max(0, int((mx - reach) // gs)), min(sv.cols, int((mx + reach) // gs) + 1)):
                    x = (c + 0.5) * gs
                    t, across = (x - ax) * ux + (y - ay) * uy, abs(-(x - ax) * uy + (y - ay) * ux)
                    edge = min(t - river["inset"], length - river["inset"] - t) + 6.0 * (hash2(c // 2, r // 2, 61) % 100) / 100.0
                    if wander:
                        edge += wander * (shore.at(int(x), int(y)) - 0.5)
                    if edge <= -6.0 or across > wing:
                        continue
                    f = min(1.0, max(0.0, (edge + 6.0) / 18.0)) * min(1.0, (wing - across) / float(river["fade"]))
                    i = r * sv.cols + c
                    sv.water[i] = max(sv.water[i], river["depth"] * f)

    def pool(self, x, y):
        """Which of the layout's own waters (d["water"]["pools"], each in its
        box of the world) lies at (x, y), counted from 1; 0: the zone's."""
        for k, spec in enumerate(self.pools, 1):
            x0, y0, x1, y1 = spec["box"]
            if x0 <= x < x1 and y0 <= y < y1:
                return k
        return 0

    def _texel(self, x, y):
        sv = self.sv
        row = min(sv.rows - 1, max(0, (self.h - 1 - int(y)) // sv.grid))
        return row * sv.cols + min(sv.cols - 1, max(0, int(x) // sv.grid))

    def wet(self, x, y, reach=0):
        if self.sv.water is None:
            return False
        for dx, dy in ((0, 0),) if not reach else ((0, 0), (reach, 0), (-reach, 0), (0, reach), (0, -reach)):
            if self.sv.water[self._texel(x + dx, y + dy)] > 0:
                return True
        return False

    def slope(self, x, y):
        return self.steep[self._texel(x, y)]

    def sunk(self, x, y):
        """How far (0 to 1) the ground at (x, y) has sunk into a gulf's haze."""
        for spec in self.chasms:
            x0, y0, x1, y1 = spec["box"]
            if x0 <= x < x1 and y0 <= y < y1:
                deep = spec["level"] - spec["from"] - self.heights[self._texel(x, y)]
                return max(0.0, min(1.0, deep / float(spec["full"])))
        return 0.0


def _touches(a, b):
    return a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]


def _at(box, x, y, grow=0):
    return box[0] + x - grow, box[1] + y - grow, box[2] + x + grow, box[3] + y + grow


def woods(d, g, wc3, cache, log=print):
    """The zone's scenery (see the module's notes): {"props": the models
    painted on the ground (each a layout prop with its `light`, or its part),
    "canopy": the trees drawn above the karts, [variant, x, y]}. Landmarks
    (`building`) stand where the layout puts them; nothing else is drawn
    over one, over the street or over a bridge's brook, or stands in water."""
    spec = d["woods"]
    ground = g["ground"] = Ground(d, g)
    lane = ground.lane
    line = g["centerline"]
    grip, corridor = g["roadRadius"], d["maps"]["corridor"]
    bridge = d["course"]["bridge"]
    brooks = [(b, bridge["wing"] + 20, 26) for b in _bridges(d, g)]

    def in_brook(x, y, slack=0):
        for (ax, ay, ux, uy, length), reach, near in brooks:
            t, c = (x - ax) * ux + (y - ay) * uy, abs(-(x - ax) * uy + (y - ay) * ux)
            if -near - slack <= t <= length + near + slack and c <= reach:
                return True
        return False

    def far_down(item, x, y):
        """An item as it is drawn at (x, y): as it is, or (in a gulf) `below`,
        as small as so far down, its light with it; None on a gulf's wall."""
        sunk = ground.sunk(x, y)
        if sunk <= 0.04:
            return item
        if sunk < 0.8:
            return None
        far = next(q["far"] for q in ground.chasms if q["box"][0] <= x < q["box"][2] and q["box"][1] <= y < q["box"][3])
        item = dict(item, below=True, scale=round(item["scale"] * far, 3))
        item.pop("blocks_karts", None)
        if item.get("glow"):
            item["glow"] = (int(item["glow"][0] * far), item["glow"][1])
        if item.get("flame"):
            item["flame"] = tuple(max(2, int(q * far)) for q in item["flame"][:2]) + tuple(item["flame"][2:])
        return item
    props, kept_clear = [], []
    # The places: where they are put, or (one with `out`, a unit direction
    # away from the road) stepped out from the road until its ground plan is
    # off the street and its drawing off the road.
    verge = d["course"]["road_half"] + 14
    moods = g["moods"] = Moods(d, line) if d.get("stretches") else None
    if moods is not None:
        moods.settle(lane, ground.w, ground.h)
    for item in d["landmarks"]:
        s = flat_for(wc3, d, item, cache)
        x, y = int(round(item["x"])), int(round(item["y"]))
        for step in range(0, 400, 4):
            ux, uy = item.get("out") or (0.0, 0.0)
            tx, ty = int(round(x + ux * step)), int(round(y + uy * step))
            near = min((lane.at(tx + dx, ty + dy) for dx, dy in s.plan[::5]), default=lane.reach)
            if near >= grip + 6 and (item.get("plan_below") or       # an arch: over the road, its feet beside it
                                     min(lane.at(tx + dx, ty + dy) for dx, dy in s.rim) >= verge):
                break
            if not item.get("out"):
                raise SystemExit("LAYOUT: %s stands on the street (%d from its middle)" % (item["name"], near))
        else:
            raise SystemExit("LAYOUT: no room for %s beside the road" % item["name"])
        kept_clear.append(_at(item.get("clear") or s.box, tx, ty, -8))
        props.append(dict(item, x=tx, y=ty, light=item.get("shine", 236)))
    placed_first = len(kept_clear)
    # What lies at the bottom of a gulf (`below`), in its haze.
    for item in d.get("below", ()):
        props.append(dict(item, below=True))
        kept_clear.append(_at(flat_for(wc3, d, item, cache).box, item["x"], item["y"]))
    # The rock over a burrow: nothing else stands on its roof (roof_for has
    # stones of its own), and the arches at its mouths stand on the ground:
    # their shadows, their feet in the karts' way.
    for way in d.get("burrows", ()):
        kept_clear.append(_at(roof_box(wc3, d, way, cache), *_middle(way)))
        for arch in way["arches"]:
            props.append(dict(arch, name=way["name"], part="shadow", blocks_karts="plan"))
    # The client's own lamps and fires (d["lamps"]: their `names`, the
    # `model` drawn for one (its `flame`: how high over its foot, half its
    # width, its colour), how near the road's middle it may stand (`lane`),
    # how far from the next (`apart`)): where the client has them
    # (or `at` the layout's own spots), or stepped out from there to clear
    # the street; in the karts' way.
    lit = []
    for lamp in d.get("lamps", ()):
        s = flat_for(wc3, d, lamp["model"], cache)
        spots = [("own_lamp", x, y) for x, y in lamp.get("at", ())] + \
            [(p[1], p[2], p[3]) for p in ground.sv.placements if p[1].startswith(lamp["names"])]
        for model, x, y in spots:
            if lane.at(x, y) > lamp.get("reach", 420):
                continue
            (ax, ay), (bx, by) = (line[lane.along(x, y) + q] for q in (-1, 0))
            t = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) /
                             float((bx - ax) ** 2 + (by - ay) ** 2)))
            ux, uy = x - ax - (bx - ax) * t, y - ay - (by - ay) * t
            far = sqrt(ux * ux + uy * uy) or 1.0
            for step in range(0, 200, 2):
                tx, ty = int(round(x + ux / far * step)), int(round(y + uy / far * step))
                if min((lane.at(tx + dx, ty + dy) for dx, dy in s.plan), default=0) >= lamp["lane"]:
                    break
            else:
                continue
            if not (8 <= tx < ground.w - 8 and 8 <= ty < ground.h - 8) or \
                    model != "own_lamp" and ground.wet(tx, ty, 6) or \
                    any((tx - qx) ** 2 + (ty - qy) ** 2 < lamp["apart"] ** 2 for qx, qy in lit) or \
                    any(_touches(_at(s.box, tx, ty), other) for other in kept_clear[:placed_first]):
                continue
            item = far_down(dict(lamp["model"], x=tx, y=ty, name=model, light=236, blocks_karts="plan"), tx, ty)
            if item is None:
                continue
            lit.append((tx, ty))
            kept_clear.append(_at(s.box, tx, ty))
            props.append(item)
    # Along the banks of the bridges' brooks (`banks`: what, how large, one
    # every so many units), where the karts' way is shut already.
    banks = spec.get("banks")
    if banks:
        for b, (ax, ay, ux, uy, length) in enumerate(_bridges(d, g)):
            reach, edge = bridge["wing"] - 24, bridge["half"] + bridge["parapet"] + 12
            for end in (0, 1):
                for side in (1, -1):
                    c = float(edge)
                    while c < reach:
                        roll = hash2(int(c) + 1000 * b, 2 * end + side + 5, 211)
                        t = 5.0 + roll % 9
                        t = t if end == 0 else length - t
                        x, y = int(round(ax + ux * t - uy * side * c)), int(round(ay + uy * t + ux * side * c))
                        item = dict(banks["models"][roll // 16 % len(banks["models"])])
                        item["scale"] = banks["sizes"][roll // 512 % len(banks["sizes"])]
                        item["yaw"] = roll // 2048 % 4 * 90
                        if 8 <= x < ground.w - 8 and 8 <= y < ground.h - 8 and lane.at(x, y) >= edge - 4:
                            props.append(dict(item, x=x, y=y))
                        c += banks["every"] * (0.7 + (roll // 8192 % 64) / 100.0)
    # Stones along both edges of a causeway (its `edge`: what, how large, one
    # every so many units, how far inside its edge): where the karts are held.
    for b, way in enumerate(d.get("causeways", ())):
        ax, ay, ux, uy, length = _frame(way)
        edge = way["edge"]
        for side in (1, -1):
            t = 10.0
            while t < length - 6:
                roll = hash2(int(t) + 1000 * b, side + 5, 217)
                c = way["half"] - edge["in"] - roll % 7
                item = dict(edge["models"][roll // 16 % len(edge["models"])])
                item["scale"] = edge["sizes"][roll // 512 % len(edge["sizes"])]
                item["yaw"] = roll // 2048 % 8 * 45
                props.append(dict(item, x=int(round(ax + ux * t - uy * side * c)),
                                  y=int(round(ay + uy * t + ux * side * c))))
                t += edge["every"] * (0.75 + (roll // 16384 % 50) / 100.0)
    # The great trees beside the road: down both its sides, each as near as
    # its crown may come (`lane`: how near the road's middle, drawn at
    # random between two bounds), its foot beyond the street's grip.
    front, variants = spec["front"], spec["trees"]
    canopy, feet = [], []
    arcs = [0.0]
    for i in range(1, len(line)):
        arcs.append(arcs[-1] + sqrt((line[i][0] - line[i - 1][0]) ** 2 + (line[i][1] - line[i - 1][1]) ** 2))

    def on_line(arc):
        lo, hi = 1, len(line) - 1
        while lo < hi:
            mid = (lo + hi) // 2
            if arcs[mid] < arc:
                lo = mid + 1
            else:
                hi = mid
        (ax, ay), (bx, by) = line[lo - 1], line[lo]
        length = arcs[lo] - arcs[lo - 1] or 1.0
        t = (arc - arcs[lo - 1]) / length
        return ax + (bx - ax) * t, ay + (by - ay) * t, (bx - ax) / length, (by - ay) / length
    sizes = [None if v.get("roof") else flat_for(wc3, d, v, cache) for v in variants]
    everywhere = list(range(len(variants)))
    kin = {}
    for k, v in enumerate(variants):
        kin.setdefault(v.get("kin"), []).append(k)

    def growing(arc):
        """The kinds of tree that grow `arc` units along the road (one named
        twice, twice as often), and that stretch."""
        if moods is None:
            return everywhere, {}
        stretch = moods.stretches[moods.at(arc)]
        return [k for name in stretch["trees"] for k in kin[name]], stretch
    # A gate's posts stand clear of the crowns: where the course crosses its
    # line, out to the corridor's either edge.
    posts, at = [], 1
    for _name, axis, value in d["gate_cuts"]:
        for i in range(at, len(line)):
            (ax, ay), (bx, by) = line[i - 1], line[i]
            a, b = (ay, by) if axis[0] == "y" else (ax, bx)
            if (a - value) * (b - value) <= 0 and (b - a) * (1 if axis in ("y", "x+") else -1) > 0:
                at = i
                break
        way = _on_way(d, bx, by)                    # there the posts stand by the walls
        far = way["reach"] + 10 if way else corridor
        for out in (-far, far):
            x, y = (bx + out, value) if axis[0] == "y" else (value, by + out)
            posts.append((x - 26, y - 14, x + 26, y + 60, way in d.get("burrows", ())))
    # A tree with spreading roots keeps them off the street (`roots`: how far
    # from the road's middle whatever of it lies at the ground's level stays).
    roots, low = front.get("roots", 0), 12 if front.get("roots") else -1 << 30
    n = 0
    for side in (1, -1):
        arc = float(front["first"]) + (front["every"][0] / 2.0 if side < 0 else 0.0)
        while arc < arcs[-1]:
            n += 1
            px, py, ux, uy = on_line(arc)
            nx, ny = -uy * side, ux * side
            kinds, stretch = growing(arc)
            if not kinds:                           # open ground
                arc += 24.0
                continue
            first = hash2(int(arc), side + 7, 73) % len(kinds)
            least = front["lane"][0] + hash2(int(arc), side + 7, 71) % (front["lane"][1] - front["lane"][0] + 1)
            placed = None
            # The kind drawn for this spot, or the next that finds room there.
            stride = next(q for q in (5, 3, 7, 11, 13) if len(kinds) % q)
            for turn in range(len(kinds)):
                k = kinds[(first + stride * turn) % len(kinds)]
                s = sizes[k]
                for out in range(grip + front["foot"], 470, 6):
                    x, y = int(round(px + nx * out)), int(round(py + ny * out))
                    if lane.at(x, y) < grip + front["foot"]:
                        continue
                    if any(lane.at(x + dx, y + dy) < (least if dy > low else roots) for dx, dy in s.rim):
                        continue
                    break
                else:
                    continue
                if not (8 <= x < ground.w - 8 and 8 <= y < ground.h - 8) or ground.wet(x, y, 14) or in_brook(x, y):
                    continue
                box = _at(s.box, x, y)
                if any(_touches(box, other) for other in kept_clear) or any(_touches(box, other) for other in posts):
                    continue
                if any((x - fx) ** 2 + (y - fy) ** 2 < front["apart"] ** 2 for fx, fy in feet):
                    continue
                placed = (k, x, y)
                break
            if placed is None:                      # a place, a gate or water: on to where there is room
                arc += 24.0
                continue
            k, x, y = placed
            feet.append((x, y))
            canopy.append([k, x, y, arc])
            # South of the road only the tops of the crowns show beside it,
            # narrower than their middles: closer together there.
            near, far = stretch.get("every") or front["every"]
            step = near + hash2(int(arc), side + 7, 79) % (far - near + 1)
            arc += step * (1.0 - front["south"] * max(0.0, -ny))
            props.append(dict(variants[k], x=x, y=y, name="great_tree", part="trunk", blocks_karts="trunk"))
    # What spans the road (`spans`: a kind of its own among the trees, and
    # where it stands): drawn above the karts with the crowns, its shadow on
    # the ground, what of it stands on the ground in the karts' way.
    for name, x, y in spec.get("spans", ()):
        k, = kin[name]
        near = min(lane.at(x + dx, y + dy) for dx, dy in sizes[k].plan)
        if near < grip + 6:
            raise SystemExit("LAYOUT: %s stands on the street (%d from its middle)" % (name, near))
        canopy.append([k, x, y, arcs[lane.along(x, y)]])
        props.append(dict(variants[k], x=x, y=y, name=name, part="shadow", blocks_karts="plan"))
        kept_clear.append(_at(sizes[k].box, x, y))
    for k, tree in enumerate(variants):
        if tree.get("roof"):
            x, y = _middle(tree["roof"])
            canopy.append([k, x, y, arcs[lane.along(x, y)]])
    # The woods behind them: a great tree to a square of `every` units,
    # jittered, wholly off the ground a kart can drive on.
    fill = spec["fill"]
    maps = {"cell": 32, "columns": ground.w // 32, "rows": ground.h // 32}
    near = bytearray(maps["columns"] * maps["rows"])
    for r in range(maps["rows"]):
        for c in range(maps["columns"]):
            if lane.at(c * 32 + 16, r * 32 + 16) <= corridor + 16:
                near[r * maps["columns"] + c] = 1
    bcols, brows, seen = shown(dict(maps, grass=near), ground.w, ground.h)

    def visible(box):
        for br in range(max(0, int(box[1]) // 32), min(brows, int(box[3]) // 32 + 1)):
            for bc in range(max(0, int(box[0]) // 32), min(bcols, int(box[2]) // 32 + 1)):
                if seen[br * bcols + bc]:
                    return True
        return False
    every, deep = fill["every"], 0
    for r in range(ground.h // every + 3):
        for c in range(-1, ground.w // every + 2):
            x = c * every + hash2(c, r, 83) % every
            y = (r - 2) * every + hash2(c, r, 89) % every
            kinds = everywhere
            if moods is not None:
                kinds, stretch = growing(moods.arcs[lane.along(x, y)])
                if not kinds or hash2(c, r, 103) % 1000 >= stretch.get("deep", 1000):
                    continue
            k = kinds[hash2(c, r, 97) % len(kinds)]
            s = sizes[k]
            box = _at(s.box, x, y)
            if not visible(box) or lane.at(x, y) < corridor + 8:
                continue
            if ground.wet(x, y, 14) or in_brook(x, y) or ground.slope(x, y) > fill["steep"]:
                continue
            if any(lane.at(x + dx, y + dy) < corridor + 6 for dx, dy in s.rim):
                continue
            if any(_touches(box, other) for other in kept_clear):
                continue
            if any((x - fx) ** 2 + (y - fy) ** 2 < fill["apart"] ** 2 for fx, fy in feet):
                continue
            item = far_down(dict(variants[k], x=x, y=y, name="deep_tree"), x, y)
            if item is None:
                continue
            feet.append((x, y))
            deep += 1
            props.append(item)
    # The forest floor: undergrowth by chance (`floor`: what, how many in a
    # thousand of a square of `every` units, between which lanes), and the
    # client's own rocks, ruins and stumps at their places (`dressing`).
    floor = 0

    def stands(item, x, y, low):
        s = flat_for(wc3, d, item, cache)
        box = _at(s.box, x, y)
        if not visible(box) or ground.wet(x, y, 10) or in_brook(x, y) or ground.slope(x, y) > 1.4:
            return False
        if any(lane.at(x + dx, y + dy) < low for dx, dy in s.rim):
            return False
        if any(_touches(box, other) for other in kept_clear):
            return False
        return not any((x - fx) ** 2 + (y - fy) ** 2 < 30 ** 2 for fx, fy in feet)
    for group, kind in enumerate(spec["floor"]):
        every = kind["every"]
        for r in range(ground.h // every):
            for c in range(ground.w // every):
                if hash2(c, r, 101 + group) % 1000 >= kind["share"]:
                    continue
                x = c * every + hash2(c, r, 131 + group) % every
                y = r * every + hash2(c, r, 151 + group) % every
                if not kind["lanes"][0] <= lane.at(x, y) <= kind["lanes"][1]:
                    continue
                if kind.get("where") and moods.stretches[moods.at(moods.arcs[lane.along(x, y)])]["name"] not in kind["where"]:
                    continue
                roll = hash2(x, y, 31)
                item = dict(kind["models"][roll % len(kind["models"])])
                item["scale"] = kind["sizes"][hash2(x, y, 43) % len(kind["sizes"])]
                item["yaw"] = hash2(x, y, 37) % 4 * 90
                if not stands(item, x, y, kind.get("low", grip + 6)):
                    continue
                item = far_down(item, x, y)
                if item is None:
                    continue
                floor += 1
                props.append(dict(item, x=x, y=y))
    dressed = 0
    for _kind, model, x, y, _height, yaw, _scale in ground.sv.placements:
        x, y = int(round(x)), int(round(y))
        found = next((k for k in spec["dressing"] if model.startswith(k["names"])), None)
        if found is None or not (8 <= x < ground.w - 8 and 8 <= y < ground.h - 8) or \
                hash2(x, y, 41) % 1000 >= found.get("share", 1000):
            continue
        item = dict(found["models"][hash2(x, y, 31) % len(found["models"])])
        item["scale"] = found["sizes"][hash2(x, y, 43) % len(found["sizes"])]
        item["yaw"] = int(round(yaw / 45)) % 8 * 45
        if not stands(item, x, y, grip + 6):
            continue
        if found.get("blocks"):
            item["blocks_karts"] = found["blocks"]
        item = far_down(item, x, y)
        if item is None:
            continue
        dressed += 1
        props.append(dict(item, x=x, y=y, name=model))
    log("  woods: %d great trees beside the road (of %d tried), %d behind them, %d plants, %d of the client's own, "
        "%d landmarks%s" % (len(canopy), n, deep, floor, dressed, len(d["landmarks"]),
                            ", %d of its lamps" % len(lit) if d.get("lamps") else ""))
    # In the order the road passes them (UI.lua draws them from the north down).
    canopy.sort(key=lambda t: (t[3], t[1], t[2]))
    return {"props": props, "canopy": [t[:3] for t in canopy], "posts": posts}


# ---------------------------------------------------------------------------
# Ways that do not run on the terrain: through the rock, and over a gulf.
#
# A burrow (d["burrows"]: {"name", "a", "b": the middles of its mouths,
# "arches": what stands at a mouth that is seen, a model where it stands};
# d["burrow"]: what all have) is a straight stretch of the road under the
# rock. The ground's picture shows its floor; the rock over it, cut from the
# same ground painted without the road, is a piece of the canopy (`Roof`), so
# that the ground is whole while it hides the way and the kart is seen once
# it is in. A mouth that faces north shows nothing from here but the brow of
# the rock; one that faces the south has its arch, and the dark under it.
#
# A causeway (d["causeways"]) is a bridge of rock over a gulf: snow over
# stone, its edges ragged, wider where it meets the banks.


def _frame(way):
    """A way's middle line: (its first end's x and y, its direction, its length)."""
    (ax, ay), (bx, by) = way["a"], way["b"]
    length = sqrt((bx - ax) ** 2 + (by - ay) ** 2)
    return ax, ay, (bx - ax) / length, (by - ay) / length, length


def _around(way, reach, w, h):
    """The texels of a w x h picture within `reach` of a way's ends' box:
    (x, y, how far along the way, how far across it to its left)."""
    ax, ay, ux, uy, length = _frame(way)
    bx, by = ax + ux * length, ay + uy * length
    for y in range(max(0, int(min(ay, by) - reach)), min(h, int(max(ay, by) + reach) + 1)):
        for x in range(max(0, int(min(ax, bx) - reach)), min(w, int(max(ax, bx) + reach) + 1)):
            dx, dy = x + 0.5 - ax, y + 0.5 - ay
            yield x, y, dx * ux + dy * uy, dy * ux - dx * uy


def _on_way(d, x, y, slack=40):
    """The burrow or causeway whose middle line passes within 60 units of
    (x, y), `slack` beyond its ends too, or None."""
    for way in list(d.get("burrows", ())) + list(d.get("causeways", ())):
        ax, ay, ux, uy, length = _frame(way)
        t, c = (x - ax) * ux + (y - ay) * uy, (y - ay) * ux - (x - ax) * uy
        if -slack <= t <= length + slack and -60 <= c <= 60:
            return way
    return None


def _level(light, d, sv, height):
    """The relief's light, but level ground's where a way leaves the terrain."""
    gs, light = sv.grid, list(light)
    for ways, half in ((d.get("burrows", ()), None), (d.get("causeways", ()), "half")):
        for way in ways:
            ax, ay, ux, uy, length = _frame(way)
            wide = (way[half] + way["flare"] if half else d["burrow"]["half"]) + gs
            lead = way.get("lead", 0) + gs
            for r in range(sv.rows):
                dy = height - (r + 0.5) * gs - ay
                for c in range(sv.cols):
                    dx = (c + 0.5) * gs - ax
                    if -lead <= dx * ux + dy * uy <= length + lead and -wide <= dy * ux - dx * uy <= wide:
                        light[r * sv.cols + c] = 256
    return light


def _off_ways(street, d):
    """Beside a way there is no street: the round ends of the road either
    side of it reach past its walls. The ground there is off the street."""
    for way in list(d.get("burrows", ())) + list(d.get("causeways", ())):
        half, edge = way.get("half") or d["burrow"]["half"], _Edge(way) if way.get("half") else None
        reach = street.wall + street.kart + 2
        length = _frame(way)[4]
        for x, y, t, c in _around(way, reach, street.w, street.h):
            c = abs(c)
            if 0 <= t <= length and c > half - 24:
                most = min(half, edge.at(x, y, t) - 5.0) if edge else half      # nor past a causeway's ragged edge
                if c > most:
                    i = (street.h - 1 - y) * street.w + x
                    street.gap[i] = max(street.gap[i], c - most)


class _Edge:
    """How far from its middle a causeway's edge lies: ragged, and wider
    where it meets the banks."""

    def __init__(self, way):
        self.half, self.flare, self.length, self.lead = way["half"], way["flare"], _frame(way)[4], way["lead"]
        self.broad, self.fine = _Noise(30, 951), _Noise(9, 953)

    def at(self, x, y, t):
        into = min(t, self.length - t)                       # how far out from the nearer bank
        flare = self.flare * max(0.0, 1.0 - (into + self.lead) / (self.lead + 80.0)) ** 2
        rim = self.half + 26.0 * (self.broad.at(x, y) - 0.5) + 10.0 * (self.fine.at(x, y) - 0.5) + flare
        if into < 40.0:                                      # on the bank the street is wider than the bridge
            least = self.half + 24.0
            rim += max(0.0, least - rim) * (1.0 if into <= 0.0 else 1.0 - _smooth(into / 40.0))
        return rim


def paint_causeways(pic, d, tiles):
    """The bridges of rock: snow on top, worn to the stone in patches, most
    of all toward the edge; the brink lit on the light's side and dark on the
    other; and `thick` units of its flank going down into the gulf."""
    lx, ly = d["relief"]["light"][:2]
    for way in d.get("causeways", ()):
        _, _, ux, uy, length = _frame(way)
        edge, patch, thick, lead = _Edge(way), _Noise(17, 957), float(way["thick"]), float(way["lead"])
        for x, y, t, c in _around(way, way["half"] + way["flare"] + lead + 30, pic.w, pic.h):
            if not -lead <= t <= length + lead:
                continue
            a, rim = abs(c), edge.at(x, y, t)
            if a > rim + thick:
                continue
            side = 1.0 if c > 0 else -1.0
            lit = side * (ux * ly - uy * lx)                 # how far this side of it faces the light
            i = (pic.h - 1 - y) * pic.w + x
            if a <= rim:
                bare = patch.at(x, y) + 0.24 * max(0.0, 1.0 - (rim - a) / 44.0)
                rgb = _tile(tiles, way["rock"] if bare > 0.78 else way["top"], x, y, 53)
                k = 226 + 40 * edge.broad.at(x, y)
                if rim - a < 11.0:
                    k += (74.0 * lit - 8.0) * (1.0 - (rim - a) / 11.0)
            else:
                rgb = _tile(tiles, way["rock"], x, y, 53)
                k = (150.0 + 70.0 * lit) * (1.0 - 0.82 * (a - rim) / thick)
            f = min(1.0, (t + lead) / 36.0, (length + lead - t) / 36.0)       # into the banks
            _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), _shade(rgb, max(0, int(k))), int(256 * _smooth(f))))


def paint_below(pic, wc3, d, cache, x0, y0):
    """What stands at the bottom of a gulf (`below`): part of its floor, so a
    causeway over it hides it, and its haze lies over it."""
    down = [q for q in d["props"] if q.get("below")]
    for item in sorted(down, key=lambda q: (-q["y"], q["x"], q["model"])):
        lay(pic, flat_for(wc3, d, item, cache), item["x"] - x0, item["y"] - y0, 256)


def paint_chasms(pic, d, sv):
    """The gulfs (d["chasms"], each in its `box` of the world): ground more
    than `from` yards below `level` sinks into a haze of `colour`, all of it
    `full` yards farther down, with streaks of `mist` drifting over it (their
    colour, how thick); and the shadow of a causeway over it, cast `cast`
    units away from the light."""
    specs = d.get("chasms", ())
    if not specs:
        return
    heights = survey_heights(sv, 1)
    lx, ly = d["relief"]["light"][:2]
    ways = [(way, _Edge(way), _frame(way), float(way["lead"])) for way in d.get("causeways", ())]
    w, h, gs, cols, rows = pic.w, pic.h, sv.grid, sv.cols, sv.rows
    drift, wisp, fray, south = _Noise(118, 961), _Noise(47, 963), _Noise(17, 967), city_paint.WINDOW[1]
    bend, sway = _Noise(38, 969), _Noise(52, 973)
    for spec in specs:
        x0, y0, x1, y1 = spec["box"]
        level, start, full, strength = spec["level"], float(spec["from"]), float(spec["full"]), spec["strength"]
        cr, cg, cb = spec["colour"]
        (mr, mg, mb), thick = spec["mist"]
        for y in range(max(0, y0), min(h, y1)):
            row = h - 1 - y
            for x in range(max(0, x0), min(w, x1)):
                deep = level - _bilinear(heights, cols, rows, gs, x, row) - start
                if deep <= 0.0:
                    continue
                k, high = 256.0, False
                for way, edge, (ax, ay, ux, uy, length), lead in ways:
                    dx, dy = x + 0.5 - ax, y + 0.5 - ay
                    t, c = dx * ux + dy * uy, dy * ux - dx * uy
                    if -lead <= t <= length + lead:
                        if abs(c) <= edge.at(x, y, t) + way["thick"]:
                            high = True
                            break
                        off = abs(c + (way["cast"] if ux * ly - uy * lx > 0 else -way["cast"])) - way["half"] * 0.6
                        if off < 80.0:                       # up a bank it fades out
                            ends = _smooth(max(0.0, min(1.0, (min(t, length - t) + 10.0) / 90.0)))
                            k *= 1.0 - 0.45 * ends * _smooth(min(1.0, (80.0 - off) / 80.0))
                if high:
                    continue
                sunk = _smooth(min(1.0, deep / full))
                f = strength * sunk
                u, v = x + int(40.0 * bend.at(x, y)), 2 * y + south + int(60.0 * sway.at(x, y))    # half as high as wide
                n = 0.5 * drift.at(u, v) + 0.32 * wisp.at(u, v) + 0.18 * fray.at(u, v)
                m = thick * sunk * _smooth(max(0.0, min(1.0, (n - 0.44) / 0.3)))
                i = row * w + x
                for plane, colour, white in ((pic.r, cr, mr), (pic.g, cg, mg), (pic.b, cb, mb)):
                    v = plane[i] * (1.0 - f) + colour * f
                    plane[i] = min(255, int((v + (white - v) * m) * k) >> 8)


class _Walls:
    """How far from its middle a burrow's wall stands: ragged."""

    def __init__(self, d):
        self.half, self.noise = d["burrow"]["half"], _Noise(15, 941)

    def at(self, x, y):
        return self.half - 7.0 * self.noise.at(x, y)


def paint_burrows(pic, d, tiles):
    """The floor under the rock, wall to wall and a little out of the mouths
    (the road goes over it), and the foot of its walls."""
    spec = d.get("burrow")
    rough = _Noise(9, 943)
    for way in d.get("burrows", ()):
        walls, length = _Walls(d), _frame(way)[4]
        for x, y, t, c in _around(way, spec["half"] + 30, pic.w, pic.h):
            a, wall = abs(c), walls.at(x, y)
            if not -10.0 <= t <= length + 10.0 or a > wall:
                continue
            k = 214 + 54 * rough.at(x, y)
            if wall - a < 16.0:
                k *= 0.4 + 0.6 * (wall - a) / 16.0
            i = (pic.h - 1 - y) * pic.w + x
            f = 1.0 if 0.0 <= t <= length else _smooth(1.0 - (-t if t < 0 else t - length) / 10.0)
            floor_ = _shade(_tile(tiles, spec["floor"], x, y, 47), int(k))
            _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), floor_, int(256 * f)))


def shade_burrows(pic, d):
    """The dark in them: the day comes in at a mouth and is gone `day` units
    in; then `dark` of the light is left, in the colours `tone`, less by the
    walls. A burrow the road does not leave again (`shut`) has one mouth."""
    spec = d.get("burrow")
    for way in d.get("burrows", ()):
        walls, length = _Walls(d), _frame(way)[4]
        dark, day, (tr, tg, tb) = spec["dark"], float(spec["day"]), spec["tone"]
        for x, y, t, c in _around(way, spec["half"] + 30, pic.w, pic.h):
            a, wall = abs(c), walls.at(x, y)
            if not 0.0 <= t <= length or a > wall:
                continue
            into = t if way.get("shut") else min(t, length - t)
            left = 1.0 - _smooth(min(1.0, into / day))
            k = (dark + (1.0 - dark) * left) * (1.0 - 0.5 * (1.0 - left) * (a / wall) ** 3)
            i = (pic.h - 1 - y) * pic.w + x
            pic.r[i] = int(pic.r[i] * k * (tr + (1.0 - tr) * left))
            pic.g[i] = int(pic.g[i] * k * (tg + (1.0 - tg) * left))
            pic.b[i] = int(pic.b[i] * k * (tb + (1.0 - tb) * left))


def _middle(way):
    (ax, ay), (bx, by) = way["a"], way["b"]
    return int(round((ax + bx) / 2)), int(round((ay + by) / 2))


def roof_box(wc3, d, way, cache):
    """What a burrow's roof covers, about its middle: the rock over the way
    and the arches at its mouths (whole texels: x0, y0, x1, y1), as much of
    them as is in the world (one may lead out of it)."""
    wide = d["burrow"]["half"] + d["burrow"]["lap"]
    ax, ay, ux, uy, length = _frame(way)
    mx, my = _middle(way)
    xs = [ax + ux * t - uy * c for t in (-6, length + 6) for c in (-wide, wide)]
    ys = [ay + uy * t + ux * c for t in (-6, length + 6) for c in (-wide, wide)]
    for arch in way["arches"]:
        box = _at(flat_for(wc3, d, arch, cache).box, arch["x"], arch["y"])
        xs += [box[0], box[2]]
        ys += [box[1], box[3]]
    wide, high = d["size"]
    return (max(0, int(floor(min(xs)))) - mx, max(0, int(floor(min(ys)))) - my,
            min(wide, int(ceil(max(xs)))) - mx, min(high, int(ceil(max(ys)))) - my)


class _Bare:
    """The street of a ground without one (Street's `gap`)."""

    def __init__(self, w, h):
        self.w, self.h, self.gap = w, h, array("f", [1000.0]) * (w * h)


class _Beyond:
    """The lane, but never nearer the road's middle than `least`: over a
    burrow the light is the ground's beside it."""

    def __init__(self, lane, least):
        self.lane, self.least = lane, float(least)

    def at(self, x, y):
        v = self.lane.at(x, y)
        return v if v > self.least else self.least


class _Ring:
    """Which ground lies inside a ring of world corners, by cells of 4."""

    def __init__(self, ring):
        self.x0, self.y0 = min(x for x, _ in ring) // 4 * 4, min(y for _, y in ring) // 4 * 4
        self.cols = (max(x for x, _ in ring) - self.x0) // 4 + 1
        self.rows = (max(y for _, y in ring) - self.y0) // 4 + 1
        self.cells = bytearray(self.cols * self.rows)
        sides = list(zip(ring, ring[1:] + ring[:1]))
        for r in range(self.rows):
            y = self.y0 + 4 * r + 2
            across = sorted(ax + (bx - ax) * (y - ay) / float(by - ay) for (ax, ay), (bx, by) in sides if (ay > y) != (by > y))
            for a, b in zip(across[::2], across[1::2]):
                for c in range(max(0, int((a - self.x0 + 2) // 4)), min(self.cols, int((b - self.x0 + 2) // 4))):
                    self.cells[r * self.cols + c] = 1

    def holds(self, x, y):
        c, r = int(x - self.x0) >> 2, int(y - self.y0) >> 2
        return 0 <= c < self.cols and 0 <= r < self.rows and self.cells[r * self.cols + c]


class _Courts:
    """The lane as the light sees it: inside a walled town (d["courts"]) the
    ground, and what stands on it, is lit as if it lay beside the road, a
    `share` of its own distance beyond `near`."""

    def __init__(self, lane, courts):
        self.lane = lane
        self.courts = [(_Ring(q["ring"]), float(q["near"]), float(q["share"])) for q in courts]

    def at(self, x, y):
        v = self.lane.at(x, y)
        for ring, near, share in self.courts:
            if v > near and ring.holds(x, y):
                return near + (v - near) * share
        return v


def roof_for(wc3, d, g, way, cache):
    """A burrow's roof as the canopy draws it (a Flat about the burrow's
    middle): the ground over it as it is painted without the road, some of
    d["burrow"]["rocks"] on it, open where a mouth's arch stands open, and
    the arches."""
    key = ("roof", way["name"])
    if key in cache:
        return cache[key]
    spec = d["burrow"]
    x0, y0, x1, y1 = roof_box(wc3, d, way, cache)
    mx, my = _middle(way)
    x0, y0, x1, y1 = x0 + mx, y0 + my, x1 + mx, y1 + my
    wide = spec["half"] + spec["lap"]
    ax, ay, ux, uy, length = _frame(way)
    # Rocks on it, one to a square, clear of its edges.
    rocks, on = [], spec["rocks"]
    for r in range(y0 // on["every"], y1 // on["every"] + 1):
        for c in range(x0 // on["every"], x1 // on["every"] + 1):
            x, y = c * on["every"] + hash2(c, r, 231) % on["every"], r * on["every"] + hash2(c, r, 233) % on["every"]
            t, off = (x - ax) * ux + (y - ay) * uy, abs((y - ay) * ux - (x - ax) * uy)
            if hash2(c, r, 239) % 1000 < on["share"] and 26 < t < length - 26 and off < wide - 26:
                rocks.append(dict(on["models"][hash2(x, y, 31) % len(on["models"])], x=x, y=y,
                                  scale=on["sizes"][hash2(x, y, 43) % len(on["sizes"])], yaw=hash2(x, y, 37) % 8 * 45))
    grid = 32                                        # the light's own squares: a part keeps to them
    px, py = x0 // grid * grid, y0 // grid * grid
    pw, ph = -(-(x1 - px) // grid) * grid, -(-(y1 - py) // grid) * grid
    pic, ox, oy = paint_part(wc3, d, g, (px, py, pw, ph), cache, log=lambda *_: None, roof=(wide, rocks))
    s = Flat.__new__(Flat)
    s.w, s.h, s.ox, s.oy = x1 - x0, y1 - y0, mx - x0, y1 - my
    n = s.w * s.h
    s.r, s.g, s.b, s.a = (bytearray(n) for _ in range(4))
    s.box, s.rim, s.plan, s.textures = (x0 - mx, y0 - my, x1 - mx, y1 - my), [], [], set()
    # Where a mouth's arch stands open the rock starts behind it: over each
    # of its columns, how high its lowest stone is above the line between
    # its feet (an arch across a slanting way stands with one foot nearer).
    opens = []
    for arch in way["arches"]:
        m = flat_for(wc3, d, arch, cache)
        left, right = [q for q in m.plan if q[0] < 0], [q for q in m.plan if q[0] >= 0]
        (lx, ly), (rx, ry) = [(sum(q[0] for q in foot) / float(len(foot)), sum(q[1] for q in foot) / float(len(foot)))
                              for foot in (left, right)]
        for i in range(m.w):
            low = next((j for j in range(m.h - 1, -1, -1) if m.body[j * m.w + i] > 40), None)
            if low is not None and m.oy - 1 - low - (ly + (ry - ly) * (i - m.ox - lx) / (rx - lx)) > 14:
                opens.append((arch["x"] + i - m.ox, arch["y"] + m.oy - 1 - low))
    under = {}
    for x, y in opens:
        under[x] = max(under.get(x, y), y)
    ragged = _Noise(13, 947)
    wx, wy = ox + x0 - px, oy + y0 - py              # the roof's corner in the part's picture
    for j in range(s.h):
        y = y1 - 1 - j
        row = pic.h - 1 - (y - y0 + wy)
        for i in range(s.w):
            x = x0 + i
            dx, dy = x + 0.5 - ax, y + 0.5 - ay
            t, c = dx * ux + dy * uy, dy * ux - dx * uy
            if abs(c) > wide or y < under.get(x, y0 - 1):
                continue
            slip = 9.0 * (ragged.at(x, y) - 0.5)
            if t < slip or t > length + slip:
                continue
            q, p = j * s.w + i, row * pic.w + i + wx
            s.r[q], s.g[q], s.b[q], s.a[q] = pic.r[p], pic.g[p], pic.b[p], 255
    for arch in sorted(way["arches"], key=lambda e: -e["y"]):
        m, grade = flat_for(wc3, d, arch, cache), crown_grade(d, arch) or (256, 256, 256, 0, 0, 0)
        x2, y2, x3, y3 = m.box                       # its drawn body: what is fainter is left out
        for j in range(m.oy - y3, m.oy - y2):
            row = y1 - (arch["y"] + m.oy) + j
            for i in range(x2 + m.ox, x3 + m.ox):
                a = m.body[j * m.w + i]
                if not a:
                    continue
                q, k = row * s.w + arch["x"] - m.ox + i - x0, j * m.w + i
                was = s.a[q]
                for plane, colour, by, more in zip((s.r, s.g, s.b), (m.r[k], m.g[k], m.b[k]), grade[:3], grade[3:]):
                    v = min(255, (colour * by >> 8) + more)
                    plane[q] = v if not was else (v * a + plane[q] * (255 - a)) // 255
                s.a[q] = max(was, a)
    s.body = s.a
    cache[key] = s
    return s


def crown_for(wc3, d, g, tree, cache):
    """A piece of the canopy as it is drawn: a tree's or an arch's sprite, or a burrow's roof."""
    return roof_for(wc3, d, g, tree["roof"], cache) if tree.get("roof") else flat_for(wc3, d, tree, cache)


# ---------------------------------------------------------------------------
# One part of the zone.


class Part:
    """The survey inside one part of the world (Survey's shape; `span` the
    whole zone's lowest and highest ground)."""

    def __init__(self, sv, span, x0, y0, w, h, height):
        gs = sv.grid
        assert not (x0 % gs or y0 % gs or w % gs or h % gs), "a part keeps to the survey's texels"
        self.grid, self.scale, self.span = gs, sv.scale, span
        self.cols, self.rows = w // gs, h // gs
        top, left = (height - y0 - h) // gs, x0 // gs

        def cut(values, empty):
            out = empty
            for r in range(self.rows):
                start = (top + r) * sv.cols + left
                out += values[start:start + self.cols]
            return out
        self.planes = {name: cut(plane, b"") for name, plane in sv.planes.items()}
        self.heights = cut(sv.heights, [])
        self.water = cut(sv.water, []) if sv.water is not None else None
        self.placements = []


def _moved(d, g, x0, y0, w, h):
    """The layout and the geometry about a part's own corner."""
    line = [(x - x0, y - y0) for x, y in g["centerline"]]
    gates = [dict(gt, ax=gt["ax"] - x0, bx=gt["bx"] - x0, ay=gt["ay"] - y0, by=gt["by"] - y0) for gt in g["gates"]]
    water = d["water"]
    if water.get("pools"):
        water = dict(water, pools=[dict(q, box=(q["box"][0] - x0, q["box"][1] - y0, q["box"][2] - x0, q["box"][3] - y0))
                                   for q in water["pools"]])
    ways = {}
    for key in ("burrows", "causeways"):
        if d.get(key):
            ways[key] = [dict(q, a=(q["a"][0] - x0, q["a"][1] - y0), b=(q["b"][0] - x0, q["b"][1] - y0)) for q in d[key]]
    if d.get("paths"):
        ways["paths"] = [dict(q, line=[(x - x0, y - y0) for x, y in q["line"]]) for q in d["paths"]]
    if d.get("chasms"):
        ways["chasms"] = [dict(q, box=(q["box"][0] - x0, q["box"][1] - y0, q["box"][2] - x0, q["box"][3] - y0))
                          for q in d["chasms"]]
    return (dict(d, decks=[((ax - x0, ay - y0), (bx - x0, by - y0)) for (ax, ay), (bx, by) in d["decks"]], water=water,
                 **ways, ground={name: spec for name, spec in d["ground"].items() if name in g["ground"].sv.planes}),
            dict(g, width=w, height=h, centerline=line, gates=gates))


def _curve(points, v):
    for (a, ka), (b, kb) in zip(points, points[1:]):
        if v <= b:
            return ka + (kb - ka) * (v - a) / float(b - a) if v > a else ka
    return points[-1][1]


def paint_gloom(pic, d, lane, wet, x0, y0):
    """The light under the woods (d["gloom"]): by how far from the road's
    middle the ground lies (`light`: ((units, light), ...)), the road itself
    flecked by the sun through the crowns (`flecks`: the light between the
    patches and in them; the patches fade out toward the trunks), and its
    tone where it is dark (`tone`: how much of each colour stays). Water
    never goes darker than `water`: it holds the sky's light."""
    spec = d["gloom"]
    curve = [_curve(spec["light"], v) for v in range(int(spec["light"][-1][0]) + 2)]
    dim, bright = spec["flecks"]
    broad, fine = _Noise(74, 971), _Noise(23, 977)
    tr, tg, tb = spec["tone"]
    shine = spec["water"]
    w, h = pic.w, pic.h
    pr, pg, pb = pic.r, pic.g, pic.b
    last = len(curve) - 1
    for row in range(h):
        y = h - 1 - row
        base = row * w
        for x in range(w):
            v = lane.at(x + x0 + 0.5, y + y0 + 0.5)
            k = curve[min(last, int(v))]
            n = 0.62 * broad.at(x, y) + 0.38 * fine.at(x, y)
            t = (n - 0.32) / 0.36
            t = 0.0 if t < 0.0 else (1.0 if t > 1.0 else t)
            t = t * t * (3.0 - 2.0 * t)
            fleck = dim + (bright - dim) * t
            if v > 70.0:                                # past the road the patches fade out
                f = min(1.0, (v - 70.0) / 70.0)
                fleck += (0.86 - fleck) * f
            k *= fleck
            i = base + x
            if wet[i] and k < shine:
                k = shine
            dark = 1.0 - k if k < 1.0 else 0.0
            pr[i] = min(255, int(pr[i] * k * (1.0 - (1.0 - tr) * dark)))
            pg[i] = min(255, int(pg[i] * k * (1.0 - (1.0 - tg) * dark)))
            pb[i] = min(255, int(pb[i] * k * (1.0 - (1.0 - tb) * dark)))


def paint_moods(pic, d, moods, lane, wet, x0, y0):
    """The light along a road whose country changes (Moods): as paint_gloom,
    its curve, its colours and the air's by where along the road the ground
    lies. A pool that shines (`shine` in d["water"]["pools"]) keeps its own
    light."""
    pools = d["water"].get("pools", ())
    shine = d["water"].get("shine", 0.62)
    broad, fine = _Noise(74, 971), _Noise(23, 977)
    w, h = pic.w, pic.h
    pr, pg, pb = pic.r, pic.g, pic.b
    curves, parts, along, at = moods.curve, moods.parts, moods.where, lane.at
    for row in range(h):
        y = h - 1 - row
        base = row * w
        last = None
        for x in range(w):
            i = base + x
            if last is None or x & 3 == 0:                       # the lane's cells are eight wide
                last = along(x + x0, y + y0)
            curve = curves[last]
            dim, bright, r0, g0, b0, r1, g1, b1, ar, ag, ab = parts[last][:11]
            v = at(x + x0 + 0.5, y + y0 + 0.5)
            k = curve[min(len(curve) - 1, int(v))]
            n = 0.62 * broad.at(x, y) + 0.38 * fine.at(x, y)
            t = (n - 0.32) / 0.36
            t = 0.0 if t < 0.0 else (1.0 if t > 1.0 else t)
            fleck = dim + (bright - dim) * t * t * (3.0 - 2.0 * t)
            if v > 70.0:                                        # past the road the patches fade out
                fleck += (0.86 - fleck) * min(1.0, (v - 70.0) / 70.0)
            k *= fleck
            if wet[i]:
                if wet[i] > 1:
                    own = pools[wet[i] - 2].get("shine")
                    if own:
                        pr[i], pg[i], pb[i] = (min(255, int(c * own)) for c in (pr[i], pg[i], pb[i]))
                        continue
                if k < shine:
                    k = shine
            dark = 1.0 - k if k < 1.0 else 0.0
            pr[i] = min(255, int(pr[i] * k * (r0 + (r1 - r0) * dark) + ar * dark))
            pg[i] = min(255, int(pg[i] * k * (g0 + (g1 - g0) * dark) + ag * dark))
            pb[i] = min(255, int(pb[i] * k * (b0 + (b1 - b0) * dark) + ab * dark))


def paint_glows(pic, glows, x0, y0, burrows=None):
    """Pools of light on the ground (x, y, radius, (r, g, b)): added to it,
    brightest at their middle. `burrows` (a layout about the picture's own
    corner): only between the walls of its burrows."""
    w, h = pic.w, pic.h
    ways = [_frame(way) for way in burrows.get("burrows", ())] if burrows else []
    walls = _Walls(burrows) if ways else None

    def inside(x, y):
        for ax, ay, ux, uy, length in ways:
            dx, dy = x + 0.5 - ax, y + 0.5 - ay
            if 0.0 <= dx * ux + dy * uy <= length and abs(dy * ux - dx * uy) <= walls.at(x, y):
                return True
        return False
    for gx, gy, radius, (cr, cg, cb) in glows:
        gx, gy = gx - x0, gy - y0
        for y in range(max(0, int(gy - radius)), min(h, int(gy + radius) + 1)):
            base = (h - 1 - y) * w
            for x in range(max(0, int(gx - radius)), min(w, int(gx + radius) + 1)):
                d2 = ((x + 0.5 - gx) ** 2 + (y + 0.5 - gy) ** 2) / float(radius * radius)
                if d2 >= 1.0:
                    continue
                if ways and not inside(x, y):
                    continue
                f = (1.0 - d2) ** 2
                i = base + x
                # Light on the ground takes the ground's own colour, and a haze of its own.
                pic.r[i] = min(255, int(pic.r[i] * (1.0 + f * cr / 90.0) + f * cr * 0.22))
                pic.g[i] = min(255, int(pic.g[i] * (1.0 + f * cg / 90.0) + f * cg * 0.22))
                pic.b[i] = min(255, int(pic.b[i] * (1.0 + f * cb / 90.0) + f * cb * 0.22))


def paint_sparks(pic, sparks, x0, y0):
    """Small lights in the air (x, y, radius, (r, g, b)): a bright heart a
    texel or two across in a soft halo: wisps, sparks; the smallest (under
    six) a soft point: embers."""
    w, h = pic.w, pic.h
    for gx, gy, radius, colour in sparks:
        gx, gy = gx - x0, gy - y0
        for y in range(max(0, gy - radius), min(h, gy + radius + 1)):
            base = (h - 1 - y) * w
            for x in range(max(0, gx - radius), min(w, gx + radius + 1)):
                d2 = ((x - gx) ** 2 + (y - gy) ** 2) / float(radius * radius)
                if d2 >= 1.0:
                    continue
                near = (x - gx) ** 2 + (y - gy) ** 2
                heart = (1.0 if near <= 2 else 0.0) if radius >= 6 else max(0.0, 1.0 - sqrt(near) / 1.7)
                f, i = 0.55 * (1.0 - d2) ** 4 + heart, base + x
                pic.r[i] = min(255, int(pic.r[i] + colour[0] * f))
                pic.g[i] = min(255, int(pic.g[i] + colour[1] * f))
                pic.b[i] = min(255, int(pic.b[i] + colour[2] * f))


def paint_wells(pic, wells, x0, y0):
    """The shining water in a moonwell (its middle, half its width and
    height, its colour): Reforged's model has the basin and no water."""
    w, h = pic.w, pic.h
    planes = (pic.r, pic.g, pic.b)
    for gx, gy, wide, high, colour in wells:
        gx, gy = gx - x0, gy - y0
        for y in range(max(0, gy - 2 * high), min(h, gy + 2 * high + 1)):
            base = (h - 1 - y) * w
            for x in range(max(0, gx - 2 * wide), min(w, gx + 2 * wide + 1)):
                d = sqrt(((x - gx) / float(wide)) ** 2 + ((y - gy) / float(high)) ** 2)
                if d >= 2.0:
                    continue
                i, halo = base + x, 0.3 * (1.0 - 0.5 * d) ** 2
                water, heart = min(1.0, 5.0 * (1.0 - d)) if d < 1.0 else 0.0, max(0.0, 1.0 - d) ** 1.5
                for plane, c in zip(planes, colour):
                    lit = c * 0.62 + (255 - c * 0.62) * 0.72 * heart
                    plane[i] = min(255, int(plane[i] + (lit - plane[i]) * water * 0.94 + c * halo))


def paint_flames(pic, flames, x0, y0):
    """A flame over each lamp and fire (its foot's x, y, half its width, its
    colour): a tongue leaning a little to one side, white hot at its heart,
    in a halo of its colour."""
    w, h = pic.w, pic.h
    planes = (pic.r, pic.g, pic.b)
    for gx, gy, half, colour in flames:
        tall, sway = 2.6 * half, (hash2(gx, gy, 223) % 101 - 50) / 100.0
        gx, gy = gx - x0, gy - y0
        reach = int(2.4 * half)
        for y in range(max(0, gy - reach), min(h, int(gy + tall) + reach)):
            up = (y - gy + 0.5 * half) / tall
            base = (h - 1 - y) * w
            for x in range(max(0, gx - reach), min(w, gx + reach + 1)):
                far = ((x - gx) ** 2 + (y - gy - 0.35 * tall) ** 2) / float(reach * reach)
                halo = 0.34 * (1.0 - far) ** 2 if far < 1.0 else 0.0
                heat = 0.0
                if 0.0 < up < 1.0:
                    width = half * 2.1 * sqrt(up) * (1.0 - up) ** 0.8
                    off = abs(x - gx - sway * half * up * up * 1.6) / (width + 0.01)
                    heat = min(1.0, 1.7 * (1.0 - off)) if off < 1.0 else 0.0
                if halo <= 0.0 and heat <= 0.0:
                    continue
                i, core = base + x, heat * heat * (1.0 - 0.75 * max(0.0, up))
                for plane, c in zip(planes, colour):
                    value = plane[i] + (c - plane[i]) * heat * 0.9 if heat else plane[i]
                    plane[i] = min(255, int(value + c * halo + (255 - c) * core * 0.85))


def paint_floor(pic, d, sv, tiles, light, lane, wet, x0, y0, moods=None):
    """The forest floor off the street: the ground under the undergrowth
    (d["course"]["thicket"]: its tile, `from` how far from the road's middle,
    at full `strength` `over` units on, ragged and in clumps); steep rock
    and water stay as they are."""
    spec = d["course"]["thicket"]
    w, h, gs, cols, rows = pic.w, pic.h, sv.grid, sv.cols, sv.rows
    start, over, strength = spec["from"], float(spec["over"]), spec["strength"]
    hts = survey_heights(sv, 1)
    units, steep = float(sv.scale), d["cliffs"]["from"] * 0.9
    rock = bytearray(cols * rows)
    for r in range(rows):
        for c in range(cols):
            i = r * cols + c
            gx = (hts[i + 1 if c + 1 < cols else i] - hts[i - 1 if c else i]) / (2.0 * gs)
            gy = (hts[i - cols if r else i] - hts[i + cols if r + 1 < rows else i]) / (2.0 * gs)
            if units * sqrt(gx * gx + gy * gy) > steep:
                rock[i] = 1
    ragged, clump = _Noise(22, 931), _Noise(11, 933)
    for row in range(h):
        y = h - 1 - row
        base = row * w
        srow = min(rows - 1, row // gs) * cols
        for x in range(w):
            i = base + x
            past = lane.at(x + x0 + 0.5, y + y0 + 0.5) - start - 30 * (ragged.at(x, y) - 0.5)
            if past <= 0.0 or wet[i] or rock[srow + min(cols - 1, x // gs)]:
                continue
            f = min(1.0, past / over) * strength * (0.55 + 0.9 * clump.at(x, y))
            if moods is not None:
                f *= moods.parts[moods.where(x + x0, y + y0)][11]
            k = int(_bilinear(light, cols, rows, gs, x, row))
            under = _shade(_tile(tiles, spec, x, y, 29), k)
            _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), under, min(256, int(256 * f))))


def paint_paths(pic, d, sv, tiles, light, x0, y0):
    """The ground inside a walled town (d["courts"]: its `ring` in the world,
    its `tile`, how thickly that lies, `strength`), then the paths trodden
    off the road (d["paths"], each along its `line`, `half` its width, of a
    `tile`): ragged at the edges, snow lying on in patches. The karts' way
    knows nothing of either."""
    ragged, patch = _Noise(19, 981), _Noise(26, 983)
    for court in d.get("courts", ()):
        ring = _Ring(court["ring"])
        for y in range(max(0, ring.y0 - y0), min(pic.h, ring.y0 + 4 * ring.rows - y0)):
            row = pic.h - 1 - y
            for x in range(max(0, ring.x0 - x0), min(pic.w, ring.x0 + 4 * ring.cols - x0)):
                if not ring.holds(x + x0, y + y0):
                    continue
                f = court["strength"] * (1.0 - 0.7 * _smooth(max(0.0, min(1.0, (patch.at(x, y) - 0.6) / 0.14))))
                i = row * pic.w + x
                rgb = _shade(_tile(tiles, court["tile"], x, y, 61),
                             int(_bilinear(light, sv.cols, sv.rows, sv.grid, x, row)))
                _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), rgb, int(256 * f)))
    for path in d.get("paths", ()):
        line, half, soft = path["line"], float(path["half"]), 14.0
        reach = half + soft + 12.0
        legs = list(zip(line, line[1:]))
        west, east = min(x for x, _ in line) - reach, max(x for x, _ in line) + reach
        south, north = min(y for _, y in line) - reach, max(y for _, y in line) + reach
        for y in range(max(0, int(south)), min(pic.h, int(north) + 1)):
            row = pic.h - 1 - y
            for x in range(max(0, int(west)), min(pic.w, int(east) + 1)):
                near = reach * reach
                for (ax, ay), (bx, by) in legs:
                    dx, dy = bx - ax, by - ay
                    t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / float(dx * dx + dy * dy)))
                    near = min(near, (ax + dx * t - x) ** 2 + (ay + dy * t - y) ** 2)
                past = sqrt(near) - half + 22.0 * (ragged.at(x, y) - 0.5)
                if past >= soft:
                    continue
                f = path["strength"] * (1.0 if past <= 0.0 else _smooth(1.0 - past / soft))
                f *= 1.0 - 0.5 * _smooth(max(0.0, min(1.0, (patch.at(x, y) - 0.6) / 0.12)))
                i = row * pic.w + x
                rgb = _shade(_tile(tiles, path["tile"], x, y, 59),
                             int(_bilinear(light, sv.cols, sv.rows, sv.grid, x, row)))
                _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), rgb, int(256 * f)))


def _off_bridges(street, d, g):
    """Beside a bridge there is no street: the ends of the road either side
    of it, round as they are, reach over the brook. Its texels there are off
    the street, by how far from the deck's edge they lie."""
    spec = d["course"]["bridge"]
    edge = spec["half"] + spec["parapet"]
    reach = street.wall + street.kart + 2
    for ax, ay, ux, uy, length in _bridges(d, g):
        bx, by = ax + ux * length, ay + uy * length
        for y in range(max(0, int(min(ay, by) - reach)), min(street.h, int(max(ay, by) + reach) + 1)):
            base = (street.h - 1 - y) * street.w
            for x in range(max(0, int(min(ax, bx) - reach)), min(street.w, int(max(ax, bx) + reach) + 1)):
                t = (x + 0.5 - ax) * ux + (y + 0.5 - ay) * uy
                c = abs(-(x + 0.5 - ax) * uy + (y + 0.5 - ay) * ux)
                if 0 <= t <= length and c > edge:
                    street.gap[base + x] = max(street.gap[base + x], c - edge)


def paint_part(wc3, d, g, box, cache, margin=MARGIN, log=print, roof=None):
    """The world's `box` (x0, y0, width, height) as it is painted, a margin
    round it: (picture, the box's own x0 and y0 in it). `roof` (roof_for's):
    the ground without the road and its ways, lit no nearer the road than so
    many units, with the stones of a roof."""
    ground, moods = g["ground"], g["moods"]
    assert d["relief"]["occlusion"]["reach"] + 4 * ground.sv.grid <= margin, "a part sees as far as its light reaches"
    bx, by, bw, bh = box
    x0, y0 = max(0, bx - margin), max(0, by - margin)
    x1, y1 = min(g["width"], bx + bw + margin), min(g["height"], by + bh + margin)
    w, h = x1 - x0, y1 - y0
    city_paint.WINDOW[:] = (x0, y0)
    try:
        tiles = cache.get("tiles")
        fresh = Tileset(wc3)
        if tiles is not None:
            fresh.cache, fresh.strata = tiles.cache, tiles.strata
        tiles = cache["tiles"] = fresh
        sv = Part(ground.sv, ground.span, x0, y0, w, h, g["height"])
        dd, gg = _moved(d, g, x0, y0, w, h)
        if roof:
            street = _Bare(w, h)
        else:
            street = Street(gg, KART, d["street_reach"], d["street_far"])
            _off_bridges(street, dd, gg)
            _off_ways(street, dd)
        lane = _Beyond(ground.lane, roof[0]) if roof else _Courts(ground.lane, d["courts"]) if d.get("courts") else ground.lane
        pic = Picture(w, h)
        light = relief_light(sv, d["relief"])
        paint_ground(pic, dd, sv, tiles, light)
        wet = paint_circuit_water(pic, dd, sv, street, light)
        paint_cliffs(pic, dd, sv, street, tiles, wet)
        paint_floor(pic, dd, sv, tiles, light, lane, wet, x0, y0, moods)
        walls = {}
        if not roof:
            if d.get("chasms"):
                paint_below(pic, wc3, d, cache, x0, y0)
            if d.get("burrows") or d.get("causeways"):
                paint_causeways(pic, dd, tiles)
                paint_burrows(pic, dd, tiles)
                light = _level(light, dd, sv, h)
            if (d["course"].get("packed") or {}).get("share"):
                share = moods.parts
                dd["course"] = dict(dd["course"], packed=dict(dd["course"]["packed"], share=lambda x, y: int(
                    256 * share[moods.where(x + x0, y + y0)][12])))
            paint_sprint_course(pic, dd, gg, street, sv, tiles, light)
            paint_paths(pic, dd, sv, tiles, light, x0, y0)
            walls = paint_sprint_bridges(pic, dd, gg, tiles, light, sv)
        if moods is not None:
            paint_moods(pic, dd, moods, lane, wet, x0, y0)
        else:
            paint_gloom(pic, d, lane, wet, x0, y0)
        paint_chasms(pic, dd, sv)
        if not roof:
            shade_burrows(pic, dd)
            paint_circuit_finish(pic, street, gg["gates"][-1])
        paint_glows(pic, [q for q in g["glows"] if x0 - q[2] < q[0] < x1 + q[2] and y0 - q[2] < q[1] < y1 + q[2]], x0, y0)
        if not roof and g["inner"]:
            paint_glows(pic, [q for q in g["inner"] if x0 - q[2] < q[0] < x1 + q[2] and y0 - q[2] < q[1] < y1 + q[2]],
                        x0, y0, dd)
        curve = d["gloom"]["light"] if moods is None else None
        by_row = {}
        for item in d["props"] + (roof[1] if roof else []):
            if item.get("below") or roof and item.get("part") == "shadow":        # an arch's, on the ground under it
                continue
            s = flat_for(wc3, d, item, cache)
            X, Y = item["x"] - x0, item["y"] - y0
            if X - s.ox >= w or X - s.ox + s.w <= 0 or Y + s.oy <= 0 or Y + s.oy - s.h >= h:
                continue
            by_row.setdefault(Y, []).append((X, item, s))
        drawn = 0
        lit = [y for y in walls]
        for y in sorted(set(by_row) | set(lit), reverse=True):
            if y in walls:
                city_paint.paint_wall_row(pic, dd, y, walls[y])
            for X, item, s in sorted(by_row.get(y, ()), key=lambda e: (e[0], e[1]["model"])):
                k, grade = item.get("light"), None
                if moods is not None:                        # a place by the road stands in its light
                    v = lane.at(item["x"], item["y"]) * (0.5 if k is not None else 1.0)
                    grade = moods.grade(moods.where(item["x"], item["y"]), v, item.get("shine", 1.0))
                elif k is None:
                    v = ground.lane.at(item["x"], item["y"])
                    k = int(256 * min(1.0, 0.34 + 0.8 * _curve(curve, v)) * item.get("shine", 1.0))
                if item.get("part") == "shadow":
                    lay(pic, s, X, y, 256, "shadow")
                elif item.get("part") == "trunk":            # its crown is the canopy's
                    lay(pic, s, X, y, 256, "shadow")
                    trunk = dict(item, bare=True, scale=round(item["scale"] * d["woods"]["front"]["trunk"], 3))
                    lay(pic, flat_for(wc3, d, trunk, cache), X, y, k, "body", grade)
                else:
                    lay(pic, s, X, y, k, "all", grade)
                drawn += 1
        paint_sparks(pic, [q for q in g.get("sparks", ()) if x0 - q[2] < q[0] < x1 + q[2] and y0 - q[2] < q[1] < y1 + q[2]],
                     x0, y0)
        paint_wells(pic, [(item["x"], item["y"] + item["well"][0]) + tuple(item["well"][1:]) for item in d["props"]
                          if item.get("well") and x0 - 60 < item["x"] < x1 + 60 and y0 - 90 < item["y"] < y1 + 60], x0, y0)
        paint_flames(pic, [(item["x"], item["y"] + item["flame"][0]) + tuple(item["flame"][1:]) for item in d["props"]
                           if item.get("flame") and x0 - 60 < item["x"] < x1 + 60 and y0 - 90 < item["y"] < y1 + 60], x0, y0)
        log("  part %d x %d at (%d, %d): %d models" % (bw, bh, bx, by, drawn))
        return pic, bx - x0, by - y0
    finally:
        city_paint.WINDOW[:] = (0, 0)


def crown_grade(d, tree):
    """The colours a kind of the canopy's trees is drawn in for good (Moods'
    six numbers): its `mood`'s, at the light it stands in (`lit`)."""
    if not tree.get("mood"):
        return None
    mood = d["moods"][tree["mood"]]
    return graded(mood["tint"], mood["tone"], mood["air"], tree.get("lit", 0.8))


def crowns_over(pic, wc3, d, g, cache, x0, y0, alpha=256):
    """The canopy's trees over a picture whose corner is (x0, y0), as the
    game draws them above the karts (for reviews, the preview and the
    overview)."""
    for k, X, Y in sorted(g["canopy"], key=lambda t: -t[2]):
        tree = d["woods"]["trees"][k]
        lay(pic, crown_for(wc3, d, g, tree, cache), X - x0, Y - y0, 256, "body", crown_grade(d, tree))


# ---------------------------------------------------------------------------
# The course's data.


def canopy_cells(wc3, d, kinds, cache, wide=1024):
    """The canopy's picture laid out: the drawn body of each kind of tree in
    it (`kinds`: which of the layout's) in a cell of its own, row by row,
    or, where that would make it taller than 2048, each in the highest place
    left that takes it, in whichever order (by height, width, or size) fills
    the least (where none of them fits, that order shuffled a little at a
    time toward one that does): ([{"x", "y", "w", "h", "ox", "oy"}],
    height): texels from the picture's top left, and where in the cell, from
    its top left, the tree's ground point is."""
    trees = [d["woods"]["trees"][k] for k in kinds]
    boxes = [roof_box(wc3, d, tree["roof"], cache) if tree.get("roof") else flat_for(wc3, d, tree, cache).box
             for tree in trees]
    order = sorted(range(len(boxes)), key=lambda k: (boxes[k][1] - boxes[k][3], k))      # tallest first
    cells, x, y, tall = [None] * len(boxes), 1, 1, 0
    for k in order:
        x0, y0, x1, y1 = boxes[k]
        w, h = x1 - x0, y1 - y0
        if x + w + 1 > wide:
            x, y, tall = 1, y + tall + 2, 0
        cells[k] = {"x": x, "y": y, "w": w, "h": h, "ox": -x0, "oy": y1}
        x, tall = x + w + 2, max(tall, h)
    if y + tall + 1 > 2048:
        def packed(order):
            filled, places, tall = [1] * wide, [], 0     # how far down each column is taken
            for k in order:
                w, h = cells[k]["w"], cells[k]["h"]
                down, x = min((max(filled[left:left + w + 2]), left) for left in range(1, wide - w - 2))
                places.append((k, x, down))
                filled[x:x + w + 2] = [down + h + 2] * (w + 2)
                tall = max(tall, down + h)
            return tall, places
        found = []
        for size in (lambda c: (c["h"], c["w"]), lambda c: (c["w"], c["h"]), lambda c: (c["w"] * c["h"], c["h"])):
            order = sorted(range(len(cells)), key=lambda k: size(cells[k]) + (k,), reverse=True)
            tall, places = packed(order)
            found.append((tall, len(found), places, order))
        (tall, _, places, order), y = min(found), 0
        for turn in range(1, 2001):
            if tall + 1 <= 2048:
                break
            other = list(order)
            for q in range(1 + hash2(turn, 1, 7) % 3):
                a, b = hash2(turn, 2 + q, 11) % len(other), hash2(turn, 5 + q, 13) % len(other)
                if hash2(turn, 9 + q, 17) % 2:
                    other[a], other[b] = other[b], other[a]
                else:
                    other.insert(b, other.pop(a))
            lower, laid = packed(other)
            if lower <= tall:
                tall, places, order = lower, laid, other
        for k, x, down in places:
            cells[k].update(x=x, y=down)
    high = 256
    while high < y + tall + 1:
        high *= 2
    return cells, high


def lights(d, g):
    """(the zone's glows beside its places' and its posts', its sparks): a
    pool that shines lights its banks (`glow`: how far, its colour, one
    every so many units of it); and small lights in the air (d["sparks"]:
    in which stretches, one to a square of `every` units by `share` in a
    thousand, how large, their colours, `water`: only over it)."""
    ground, moods, lane = g["ground"], g["moods"], g["ground"].lane
    glows, sparks = [], []
    for k, spec in enumerate(ground.pools, 1):
        if not spec.get("glow"):
            continue
        radius, colour, every = spec["glow"]
        for r in range(ground.h // every):
            for c in range(ground.w // every):
                x, y = c * every + hash2(c, r, 171) % every, r * every + hash2(c, r, 173) % every
                if ground.pool(x, y) == k and ground.wet(x, y):
                    glows.append((x, y, radius, colour))
    for group, spec in enumerate(d.get("sparks", ())):
        every = spec["every"]
        for r in range(ground.h // every):
            for c in range(ground.w // every):
                if hash2(c, r, 181 + group) % 1000 >= spec["share"]:
                    continue
                x, y = c * every + hash2(c, r, 191 + group) % every, r * every + hash2(c, r, 193 + group) % every
                if lane.at(x, y) < spec.get("lane", 70) or \
                        moods.stretches[moods.at(moods.arcs[lane.along(x, y)])]["name"] not in spec["where"] or \
                        spec.get("water") and not ground.wet(x, y):
                    continue
                low, high = spec["radius"]
                sparks.append((x, y, low + hash2(x, y, 197) % (high - low + 1),
                               spec["colours"][hash2(x, y, 199) % len(spec["colours"])]))
    return glows, sparks


def geometry(d, wc3, cache, log=print):
    """A zone run's runtime definition: a sprint's (battleground_sprint), its
    woods, its canopy and its pictures."""
    from battleground_sprint import WALL_INSET, sprint_gates, sprint_heights, sprint_maps
    from build_city_tracks import narrow_segments
    width, height = d["size"]
    line = list(d["centerline"])
    g = {"kind": "sprint", "id": d["id"], "name": d["name"], "version": d["version"], "width": width,
         "height": height, "wallInset": WALL_INSET, "roadRadius": d["road_radius"], "wallRadius": d["wall_radius"],
         "fullSpeedToWalls": bool(d.get("full_speed_to_walls")), "kart": KART, "centerline": line,
         "open": True, "laps": d["laps"], "narrows": narrow_segments(d, line), "branches": [], "plazas": [],
         "solids": [], "spawn": tuple(d["spawn"])}
    assert g["spawn"][:2] in line, "the spawn stands on a centerline point"
    g["elevation"] = sprint_heights(d, g)
    placed = woods(d, g, wc3, cache, log)
    d["props"], g["canopy"] = placed["props"], placed["canopy"]
    g["glows"] = [(item["x"], item["y"]) + tuple(item["glow"]) for item in d["props"] if item.get("glow")]
    # The light of the gates' braziers on the ground; what shines inside a
    # tunnel (`inner`: a gate's there, the layout's own `glows`) does not
    # fall on the rock over it.
    g["inner"] = [tuple(q) for q in d.get("glows", ())]
    if d.get("post_glow"):
        for x0, y0, x1, _, inside in placed["posts"]:
            g["inner" if inside else "glows"].append(((x0 + x1) // 2, y0 + 14) + tuple(d["post_glow"]))
    more, g["sparks"] = lights(d, g)
    g["glows"] += more
    lane = g["ground"].lane
    reach = d["maps"]["corridor"] + 160
    near = dict(d, props=[item for item in d["props"] if lane.at(item["x"], item["y"]) < reach])
    g["maps"] = sprint_maps(near, g, wc3, cache, log, plan_of=lambda item: flat_for(wc3, d, item, cache).plan)
    g["gates"] = sprint_gates(d, g, g["maps"], log)
    k = line.index(g["spawn"][:2])
    g["route"] = line[k::2] + ([line[-1]] if (len(line) - 1 - k) % 2 else [])
    g["tiles"] = cover(g["maps"], width, height)
    g["kinds"] = sorted({k for k, _, _ in g["canopy"]})      # one that stands nowhere beside the road takes no room
    g["cells"], g["canopy_height"] = canopy_cells(wc3, d, g["kinds"], cache)
    log("  pictures: %d, %.1f million texels; canopy: %d trees of %d kinds, 1024 x %d" % (
        len(g["tiles"]), sum(t[2] * t[3] for t in g["tiles"]) / 1e6, len(g["canopy"]), len(g["cells"]),
        g["canopy_height"]))
    more = ["    -- Its pictures, Background1 on: each its box of the world."]
    more.append("    tiles={")
    for k in range(0, len(g["tiles"]), 4):
        more.append("        " + " ".join("{x0=%d,y0=%d,x1=%d,y1=%d}," % (x, y, x + w, y + h)
                                          for x, y, w, h in g["tiles"][k:k + 4]))
    more += ["    },", "    -- The trees drawn above the karts: each kind's cell of Canopy.tga (its",
             "    -- ground point `ox`, `oy` from the cell's top left), then every tree's",
             "    -- kind and place, in the order the road passes them.",
             "    canopy={width=1024, height=%d," % g["canopy_height"], "        cells={"]
    for c in g["cells"]:
        more.append("            {x=%d,y=%d,w=%d,h=%d,ox=%d,oy=%d}," % tuple(c[n] for n in ("x", "y", "w", "h", "ox", "oy")))
    more += ["        },", "        trees={"]
    trees = g["canopy"]
    for k in range(0, len(trees), 8):
        more.append("            " + " ".join("{%d,%d,%d}," % (g["kinds"].index(kind) + 1, x, y)
                                              for kind, x, y in trees[k:k + 8]))
    more += ["        },", "    },"]
    g["more"] = more
    return g


# ---------------------------------------------------------------------------
# The files.


def paint_canopy(wc3, d, g, cache):
    """Canopy.tga: each great tree in its cell, its body alone (what is
    round it is clear, in the colour of its nearest leaves' dark)."""
    from battleground_paint import Layer
    layer = Layer(1024, g["canopy_height"])
    n = layer.w * layer.h
    layer.r, layer.g, layer.b = bytearray([10]) * n, bytearray([14]) * n, bytearray([8]) * n
    for tree, cell in zip([d["woods"]["trees"][k] for k in g["kinds"]], g["cells"]):
        s, grade = crown_for(wc3, d, g, tree, cache), crown_grade(d, tree) or (256, 256, 256, 0, 0, 0)
        for row in range(cell["h"]):
            j = s.oy - cell["oy"] + row
            for col in range(cell["w"]):
                k = j * s.w + s.ox - cell["ox"] + col
                if s.body[k]:
                    i = (cell["y"] + row) * layer.w + cell["x"] + col
                    layer.r[i] = min(255, (s.r[k] * grade[0] >> 8) + grade[3])
                    layer.g[i] = min(255, (s.g[k] * grade[1] >> 8) + grade[4])
                    layer.b[i] = min(255, (s.b[k] * grade[2] >> 8) + grade[5])
                    layer.a[i] = s.body[k]
    return layer.tga()


def _painted(wc3, d, g, cache, k, log):
    """Picture k's file, and the same ground an eighth the size with the
    canopy over it (the overview's piece)."""
    from battleground_paint import _tga_part
    x, y, w, h = g["tiles"][k]
    pic, ox, oy = paint_part(wc3, d, g, (x, y, w, h), cache, log=log)
    data = _tga_part(pic, ox, oy, w, h)
    crowns_over(pic, wc3, d, g, cache, x - ox, y - oy)
    small = pic.rows(8, (ox, pic.h - oy - h, w, h))
    return data, b"".join(bytes(v for texel in row for v in texel[:3]) for row in small)


_JOB = {}


def _job(k):
    lines = []
    data, small = _painted(*_JOB["args"], k, lines.append)
    path = _JOB["folder"] / ("Background%d.tga" % (k + 1))
    return k, _settle(path, data, _JOB["check"]) + "".join("\n" + line for line in lines), small


def _settle(path, data, check):
    import hashlib
    relative = path.relative_to(SCRIPTS.parent).as_posix()
    if check:
        if not path.is_file() or path.read_bytes() != data:
            raise SystemExit("STALE: %s; run without --check" % relative)
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    return "%s: %s; BGRA32; %d bytes; sha256=%s" % ("CHECK PASS" if check else "WROTE", relative, len(data),
                                                    hashlib.sha256(data).hexdigest())


def build(wc3, d, g, cache, check=False, preview=False, jobs=1, log=print):
    """Every picture of a zone run: its ground (Background1.tga on), its
    canopy (Canopy.tga) and the track screen's (Preview.tga: the square
    d["preview"] of the world, canopy and all, half its size). `jobs`:
    pictures painted side by side (where the system can fork)."""
    import gc
    import time
    from paintkit import encode_png, encode_tga
    started = time.time()
    forget_textures()                   # what laying the zones out left behind, gone before the painters fork
    gc.collect()
    folder = SCRIPTS.parent / "addon" / "AzerothKart" / "Assets" / "Tracks" / d["folder"]
    count = len(g["tiles"])
    if not check:
        for old in folder.glob("Background*.tga"):
            if int(old.stem[len("Background"):]) > count:
                old.unlink()
    _JOB.update(args=(wc3, d, g, cache), folder=folder, check=check)
    small = [None] * count
    if jobs > 1:
        import multiprocessing
        with multiprocessing.get_context("fork").Pool(jobs, maxtasksperchild=6) as pool:
            for k, text, piece in pool.imap_unordered(_job, range(count)):
                small[k] = piece
                log(text)
    else:
        for k in range(count):
            _, text, small[k] = _job(k)
            log(text)
    log(_settle(folder / "Canopy.tga", paint_canopy(wc3, d, g, cache), check))
    x, y, size = d["preview"]
    pic, ox, oy = paint_part(wc3, d, g, (x, y, size, size), cache, log=log)
    crowns_over(pic, wc3, d, g, cache, x - ox, y - oy)
    log(_settle(folder / "Preview.tga", encode_tga(pic.rows(size // 512, (ox, pic.h - oy - size, size, size))), check))
    log("  pictures %.0fs" % (time.time() - started))
    _JOB.clear()
    if preview:
        docs = SCRIPTS.parent / "docs" / "art" / "tracks"
        docs.mkdir(parents=True, exist_ok=True)
        wide, high = g["width"] // 8, g["height"] // 8
        rows = [[[12, 13, 10, 255] for _ in range(wide)] for _ in range(high)]
        for (x, y, w, h), piece in zip(g["tiles"], small):
            for j in range(h // 8):
                row = rows[high - (y + h) // 8 + j]
                for i in range(w // 8):
                    o = (j * (w // 8) + i) * 3
                    row[x // 8 + i] = [piece[o], piece[o + 1], piece[o + 2], 255]
        (docs / ("%s-overview.png" % d["id"])).write_bytes(encode_png(rows))
        (docs / ("%s-sources.txt" % d["id"])).write_bytes(sources(wc3, d, g, cache).encode("utf-8"))


def sources(wc3, d, g, cache):
    """The Warcraft III files the course's pictures are made of."""
    counts, textures = {}, set()
    for item in d["props"]:
        counts[item["model"]] = counts.get(item["model"], 0) + 1
        for path in flat_for(wc3, d, item, cache).textures:
            textures.add(path.replace("war3.w3mod/", "war3.w3mod:", 1).replace("_de.w3mod/", "_de.w3mod:", 1))
    for spec in list(d["ground"].values()) + [d["course"][k] for k in ("road", "deck", "thicket")]:
        textures.add(spec["tile"])
    textures.add(d["cliffs"]["face"][0])
    lines = ["# %s: Warcraft III Reforged files used by %s/Background1.tga to Background%d.tga, Canopy.tga and "
             "Preview.tga" % (d["name"], d["folder"], len(g["tiles"])),
             "# Generated by scripts/build_zone_tracks.py --preview. Archive paths as the client stores them.",
             "# The road, the ground's layout, its relief and water, and the client's own rocks and ruins are measured",
             "# from the World of Warcraft client's own map (%s, scripts/wow_map_survey.py): numbers only," % d["survey"],
             "# no client file. The trees and the undergrowth are laid out by scripts/zone_paint.py.",
             "", "## Models (placements)"]
    lines += ["%4d  %s" % (counts[k], k) for k in sorted(counts)]
    lines += ["", "## Textures"] + sorted(textures)
    return "\n".join(lines) + "\n"
