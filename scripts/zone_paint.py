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

Standard library only; runs under Python 3.9+ and, some six times faster,
under PyPy.
"""
from array import array
from math import sqrt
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
    covered by pictures side by side."""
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
        for a, b in runs:
            sizes = _pieces((b - a) * block)
            total = sum(sizes)
            x = a * block - (total - (b - a) * block) // 2 // block * block
            x = max(0, min(width - total, x))
            assert x >= 0, "a band of pictures fits the world"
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
           tuple(item.get("recolor") or ()), item.get("alpha_shadow"), item.get("bare"))
    if key not in cache:
        own = {}                                    # the row lists are heavy: only the flat bytes are kept
        cache[key] = Flat(sprite_for(wc3, d, item, own))
        forget_textures()
    return cache[key]


def lay(pic, s, X, Y, light=256, part="all"):
    """A flat sprite standing at (X, Y): its body at `light` (of 256) and its
    shadow, or only one `part` ("body", "shadow")."""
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
            if solid and light != 256:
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
        self.sv = sv = Survey(SCRIPTS / d["survey"])
        missing = sorted(set(sv.planes) - set(d["ground"]))
        if missing:
            raise SystemExit("LAYOUT: no tile for the client's ground %s" % ", ".join(missing))
        self.lane = LaneField(g["centerline"], self.w, self.h)
        self._brooks(d, g)
        hts = survey_heights(sv, 1)
        self.span = (min(hts), max(hts))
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
                    if edge <= -6.0 or across > wing:
                        continue
                    f = min(1.0, max(0.0, (edge + 6.0) / 18.0)) * min(1.0, (wing - across) / float(river["fade"]))
                    i = r * sv.cols + c
                    sv.water[i] = max(sv.water[i], river["depth"] * f)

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
    props, kept_clear = [], []
    # The places: where they are put, or (one with `out`, a unit direction
    # away from the road) stepped out from the road until its ground plan is
    # off the street and its drawing off the road.
    verge = d["course"]["road_half"] + 14
    for item in d["landmarks"]:
        s = flat_for(wc3, d, item, cache)
        x, y = int(round(item["x"])), int(round(item["y"]))
        for step in range(0, 400, 4):
            ux, uy = item.get("out") or (0.0, 0.0)
            tx, ty = int(round(x + ux * step)), int(round(y + uy * step))
            if min(lane.at(tx + dx, ty + dy) for dx, dy in s.plan[::5]) >= grip + 6 and \
                    min(lane.at(tx + dx, ty + dy) for dx, dy in s.rim) >= verge:
                break
            if not item.get("out"):
                raise SystemExit("LAYOUT: %s stands on the street" % item["name"])
        else:
            raise SystemExit("LAYOUT: no room for %s beside the road" % item["name"])
        kept_clear.append(_at(s.box, tx, ty, -8))
        props.append(dict(item, x=tx, y=ty, light=item.get("shine", 236)))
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
    sizes = [flat_for(wc3, d, v, cache) for v in variants]
    # A gate's posts stand clear of the crowns: where the course crosses its
    # line, out to the corridor's either edge.
    posts, at = [], 1
    for _name, axis, value in d["gate_cuts"]:
        for i in range(at, len(line)):
            (ax, ay), (bx, by) = line[i - 1], line[i]
            a, b = (ay, by) if axis == "y" else (ax, bx)
            if (a - value) * (b - value) <= 0 and a != b:
                at = i
                break
        for out in (-corridor, corridor):
            x, y = (bx + out, value) if axis == "y" else (value, by + out)
            posts.append((x - 26, y - 14, x + 26, y + 60))
    n = 0
    for side in (1, -1):
        arc = float(front["first"]) + (front["every"][0] / 2.0 if side < 0 else 0.0)
        while arc < arcs[-1]:
            n += 1
            px, py, ux, uy = on_line(arc)
            nx, ny = -uy * side, ux * side
            first = hash2(int(arc), side + 7, 73) % len(variants)
            least = front["lane"][0] + hash2(int(arc), side + 7, 71) % (front["lane"][1] - front["lane"][0] + 1)
            placed = None
            # The kind drawn for this spot, or the next that finds room there.
            for turn in range(len(variants)):
                k = (first + 5 * turn) % len(variants)
                s = sizes[k]
                for out in range(grip + front["foot"], 470, 6):
                    x, y = int(round(px + nx * out)), int(round(py + ny * out))
                    if lane.at(x, y) < grip + front["foot"]:
                        continue
                    if any(lane.at(x + dx, y + dy) < least for dx, dy in s.rim):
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
            step = front["every"][0] + hash2(int(arc), side + 7, 79) % (front["every"][1] - front["every"][0] + 1)
            arc += step * (1.0 - front["south"] * max(0.0, -ny))
            props.append(dict(variants[k], x=x, y=y, name="great_tree", part="trunk", blocks_karts="trunk"))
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
            k = hash2(c, r, 97) % len(variants)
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
            feet.append((x, y))
            deep += 1
            props.append(dict(variants[k], x=x, y=y, name="deep_tree"))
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
                roll = hash2(x, y, 31)
                item = dict(kind["models"][roll % len(kind["models"])])
                item["scale"] = kind["sizes"][hash2(x, y, 43) % len(kind["sizes"])]
                item["yaw"] = hash2(x, y, 37) % 4 * 90
                if not stands(item, x, y, kind.get("low", grip + 6)):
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
        dressed += 1
        props.append(dict(item, x=x, y=y, name=model))
    log("  woods: %d great trees beside the road (of %d tried), %d behind them, %d plants, %d of the client's own, "
        "%d landmarks" % (len(canopy), n, deep, floor, dressed, len(d["landmarks"])))
    # In the order the road passes them (UI.lua keeps each on one texture by it).
    canopy.sort(key=lambda t: (t[3], t[1], t[2]))
    return {"props": props, "canopy": [t[:3] for t in canopy], "posts": posts}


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
    return (dict(d, decks=[((ax - x0, ay - y0), (bx - x0, by - y0)) for (ax, ay), (bx, by) in d["decks"]],
                 ground={name: spec for name, spec in d["ground"].items() if name in g["ground"].sv.planes}),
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


def paint_glows(pic, glows, x0, y0):
    """Pools of light on the ground (x, y, radius, (r, g, b)): added to it,
    brightest at their middle."""
    w, h = pic.w, pic.h
    for gx, gy, radius, (cr, cg, cb) in glows:
        gx, gy = gx - x0, gy - y0
        for y in range(max(0, int(gy - radius)), min(h, int(gy + radius) + 1)):
            base = (h - 1 - y) * w
            for x in range(max(0, int(gx - radius)), min(w, int(gx + radius) + 1)):
                d2 = ((x + 0.5 - gx) ** 2 + (y + 0.5 - gy) ** 2) / float(radius * radius)
                if d2 >= 1.0:
                    continue
                f = (1.0 - d2) ** 2
                i = base + x
                # Light on the ground takes the ground's own colour, and a haze of its own.
                pic.r[i] = min(255, int(pic.r[i] * (1.0 + f * cr / 90.0) + f * cr * 0.22))
                pic.g[i] = min(255, int(pic.g[i] * (1.0 + f * cg / 90.0) + f * cg * 0.22))
                pic.b[i] = min(255, int(pic.b[i] * (1.0 + f * cb / 90.0) + f * cb * 0.22))


def paint_floor(pic, d, sv, tiles, light, lane, wet, x0, y0):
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
            k = int(_bilinear(light, cols, rows, gs, x, row))
            under = _shade(_tile(tiles, spec, x, y, 29), k)
            _put(pic, i, _mix((pic.r[i], pic.g[i], pic.b[i]), under, min(256, int(256 * f))))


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


def paint_part(wc3, d, g, box, cache, margin=MARGIN, log=print):
    """The world's `box` (x0, y0, width, height) as it is painted, a margin
    round it: (picture, the box's own x0 and y0 in it)."""
    ground = g["ground"]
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
        street = Street(gg, KART, d["street_reach"], d["street_far"])
        _off_bridges(street, dd, gg)
        pic = Picture(w, h)
        light = relief_light(sv, d["relief"])
        paint_ground(pic, dd, sv, tiles, light)
        wet = paint_circuit_water(pic, dd, sv, street, light)
        paint_cliffs(pic, dd, sv, street, tiles, wet)
        paint_floor(pic, dd, sv, tiles, light, ground.lane, wet, x0, y0)
        paint_sprint_course(pic, dd, gg, street, sv, tiles, light)
        walls = paint_sprint_bridges(pic, dd, gg, tiles, light, sv)
        paint_gloom(pic, d, ground.lane, wet, x0, y0)
        paint_circuit_finish(pic, street, gg["gates"][-1])
        paint_glows(pic, [q for q in g["glows"] if x0 - q[2] < q[0] < x1 + q[2] and y0 - q[2] < q[1] < y1 + q[2]], x0, y0)
        curve = d["gloom"]["light"]
        by_row = {}
        for item in d["props"]:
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
                k = item.get("light")
                if k is None:
                    v = ground.lane.at(item["x"], item["y"])
                    k = int(256 * min(1.0, 0.34 + 0.8 * _curve(curve, v)) * item.get("shine", 1.0))
                if item.get("part") == "trunk":              # its crown is the canopy's
                    lay(pic, s, X, y, 256, "shadow")
                    trunk = dict(item, bare=True, scale=round(item["scale"] * d["woods"]["front"]["trunk"], 3))
                    lay(pic, flat_for(wc3, d, trunk, cache), X, y, k, "body")
                else:
                    lay(pic, s, X, y, k)
                drawn += 1
        log("  part %d x %d at (%d, %d): %d models" % (bw, bh, bx, by, drawn))
        return pic, bx - x0, by - y0
    finally:
        city_paint.WINDOW[:] = (0, 0)


def crowns_over(pic, wc3, d, g, cache, x0, y0, alpha=256):
    """The canopy's trees over a picture whose corner is (x0, y0), as the
    game draws them above the karts (for reviews, the preview and the
    overview)."""
    for k, X, Y in sorted(g["canopy"], key=lambda t: -t[2]):
        s = flat_for(wc3, d, d["woods"]["trees"][k], cache)
        lay(pic, s, X - x0, Y - y0, 256, "body")


# ---------------------------------------------------------------------------
# The course's data.


def canopy_cells(wc3, d, cache, wide=1024):
    """The canopy's picture laid out: each great tree's drawn body in a cell
    of its own, row by row: ([{"x", "y", "w", "h", "ox", "oy"}], height):
    texels from the picture's top left, and where in the cell, from its top
    left, the tree's ground point is."""
    boxes = [flat_for(wc3, d, tree, cache).box for tree in d["woods"]["trees"]]
    order = sorted(range(len(boxes)), key=lambda k: (boxes[k][1] - boxes[k][3], k))      # tallest first
    cells, x, y, tall = [None] * len(boxes), 1, 1, 0
    for k in order:
        x0, y0, x1, y1 = boxes[k]
        w, h = x1 - x0, y1 - y0
        if x + w + 1 > wide:
            x, y, tall = 1, y + tall + 2, 0
        cells[k] = {"x": x, "y": y, "w": w, "h": h, "ox": -x0, "oy": y1}
        x, tall = x + w + 2, max(tall, h)
    high = 256
    while high < y + tall + 1:
        high *= 2
    return cells, high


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
    if d.get("post_glow"):                          # the light of the gates' braziers on the ground
        g["glows"] += [((x0 + x1) // 2, y0 + 14) + tuple(d["post_glow"]) for x0, y0, x1, _ in placed["posts"]]
    lane = g["ground"].lane
    reach = d["maps"]["corridor"] + 160
    near = dict(d, props=[item for item in d["props"] if lane.at(item["x"], item["y"]) < reach])
    g["maps"] = sprint_maps(near, g, wc3, cache, log, plan_of=lambda item: flat_for(wc3, d, item, cache).plan)
    g["gates"] = sprint_gates(d, g, g["maps"], log)
    k = line.index(g["spawn"][:2])
    g["route"] = line[k::2] + ([line[-1]] if (len(line) - 1 - k) % 2 else [])
    g["tiles"] = cover(g["maps"], width, height)
    g["cells"], g["canopy_height"] = canopy_cells(wc3, d, cache)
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
        more.append("            " + " ".join("{%d,%d,%d}," % (kind + 1, x, y) for kind, x, y in trees[k:k + 8]))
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
    for tree, cell in zip(d["woods"]["trees"], g["cells"]):
        s = flat_for(wc3, d, tree, cache)
        for row in range(cell["h"]):
            j = s.oy - cell["oy"] + row
            for col in range(cell["w"]):
                k = j * s.w + s.ox - cell["ox"] + col
                if s.body[k]:
                    i = (cell["y"] + row) * layer.w + cell["x"] + col
                    layer.r[i], layer.g[i], layer.b[i], layer.a[i] = s.r[k], s.g[k], s.b[k], s.body[k]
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
    import time
    from paintkit import encode_png, encode_tga
    started = time.time()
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
