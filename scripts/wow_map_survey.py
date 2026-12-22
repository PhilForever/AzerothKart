"""Survey a World of Warcraft battleground for a Battlegrounds Cup course.

python scripts/wow_map_survey.py MAPDIR LISTFILE OUT.json [--map pvpzone03] [--origin 15430 16182]
    [--size 1024 2048] [--relief 290 0.6] [--wide-relief] [--scale 3] [--grid 4] [--ground-inside]

MAPDIR holds the map's files as the owner's client stores them, extracted
read-only by scripts/wowcasc.py (MAPDIR/world/maps/<map>/: the WDT and each
tile's root, _obj0 and _tex0 ADT). LISTFILE is the community listfile
("FileDataID;path" lines) that names the ground textures and the models
placed. Nothing is read from anywhere else and no client file is copied:
the output is numbers about the map.

The course's world is the map's ground at --scale units to the yard (three,
the battlegrounds', by default; a whole zone takes fewer): a point at
(px, pz) in the ADTs' placement space (yards; px east, pz south) stands at
X = (px - ox) * scale, Y = (oz - pz) * scale (--origin ox oz), over a world
--size wide and high (units; Warsong Gulch's 1024 x 2048 by default). OUT.json holds, over the world in --grid-unit texels (4 by default; row
0 north):

- "ground": per texel, the blend weight (0-15) of each ground texture of the
  map (each tile's _tex0 layers, their alpha maps composed in order as the
  client composes them), one plane per texture, zlib then base64. Every
  texture the tiles read name has its plane, all zero if it lies only
  outside the world (a battleground's layout names them all); with
  --ground-inside only those some chunk inside the world uses (a zone cut
  from a continent's tiles, which reach far past it);
- "relief": per texel, the terrain's height (the root ADTs' MCVT vertices,
  interpolated over each cell's four triangles) in `step`-yard steps above
  `base` (--relief base step; 290 and 0.6 by default), 255 where the terrain
  has a hole or none; zlib, base64. With --wide-relief ("wide": true) each
  texel is two bytes, low byte first, 65535 a hole: a zone's heights span
  far more than 254 steps fine enough to tell a slope by;
- "water" (only where the map has any): per texel, the depth of the liquid
  over the terrain (the root ADTs' MH2O instances: each cell's surface from
  its vertices, or the instance's level) in WATER_STEP-yard steps, 0 where
  there is none; zlib, base64;
- "placements": every doodad (MDDF) and building (MODF) inside the world
  (with a margin): its model file's name, X, Y, height (yards), yaw (degrees
  counter-clockwise from east: the placement's turn less 90, as the props'
  yaw) and scale.

Standard library only.
"""
import argparse
import base64
import json
import os
import struct
import zlib
from array import array
from pathlib import Path

TILE = 1600.0 / 3.0                 # yards per ADT tile
CHUNK = TILE / 16                   # per map chunk (16 x 16 a tile)
UNIT = CHUNK / 8                    # per terrain cell (8 x 8 a chunk)
SCALE = 3                           # world units per yard
WIDTH, HEIGHT, GRID = 1024, 2048, 4          # the defaults: Warsong Gulch's world
RELIEF_BASE, RELIEF_STEP = 290.0, 0.6
WATER_STEP = 0.5
MARGIN = 120                        # placements kept this far outside the world


def chunks(data, start=0, end=None):
    """(tag, offset, size) of each chunk; tags read as stored, reversed."""
    end = len(data) if end is None else end
    p = start
    while p + 8 <= end:
        tag = data[p:p + 4][::-1].decode("latin-1")
        size = struct.unpack_from("<I", data, p + 4)[0]
        yield tag, p + 8, size
        p += 8 + size


def tiles(mapdir, name):
    folder = Path(mapdir) / "world" / "maps" / name
    for path in sorted(folder.glob(name + "_??_??.adt")):
        tx, ty = (int(v) for v in path.stem[len(name) + 1:].split("_"))
        yield tx, ty, path


def mphd_flags(mapdir, name):
    data = (Path(mapdir) / "world" / "maps" / name / (name + ".wdt")).read_bytes()
    for tag, off, size in chunks(data):
        if tag == "MPHD":
            return struct.unpack_from("<I", data, off)[0]
    return 0


# ---------------------------------------------------------------------------
# The terrain: each chunk's heights and holes (root ADT).


def terrain(mapdir, name):
    """{(chunk column, chunk row): (flags, holes 8x8 bits, 9x9 outer, 8x8 inner heights)},
    columns along px, rows along pz, over the whole map."""
    out = {}
    for tx, ty, path in tiles(mapdir, name):
        data = path.read_bytes()
        for tag, off, size in chunks(data):
            if tag != "MCNK":
                continue
            flags, ix, iy = struct.unpack_from("<III", data, off)
            if flags & 0x10000:                       # high-resolution holes: 8 x 8 bits
                holes = struct.unpack_from("<Q", data, off + 0x14)[0]
            else:                                     # 4 x 4 bits, each a 2 x 2 block
                low = struct.unpack_from("<H", data, off + 0x3C)[0]
                holes = 0
                for b in range(16):
                    if low & (1 << b):
                        r, c = divmod(b, 4)
                        for rr in (2 * r, 2 * r + 1):
                            for cc in (2 * c, 2 * c + 1):
                                holes |= 1 << (rr * 8 + cc)
            base = struct.unpack_from("<3f", data, off + 0x68)[2]
            heights = None
            for t2, o2, s2 in chunks(data, off + 128, off + size):
                if t2 == "MCVT":
                    heights = struct.unpack_from("<145f", data, o2)
            if heights is None:
                continue
            outer, inner, k = [], [], 0
            for r in range(17):
                if r % 2 == 0:
                    outer.append([base + h for h in heights[k:k + 9]])
                    k += 9
                else:
                    inner.append([base + h for h in heights[k:k + 8]])
                    k += 8
            out[(tx * 16 + ix, ty * 16 + iy)] = (flags, holes, outer, inner)
    return out


def height_at(land, px, pz):
    """The terrain's height at (px, pz), or None (a hole, or no terrain)."""
    ci, cj = int(px // CHUNK), int(pz // CHUNK)
    found = land.get((ci, cj))
    if found is None:
        return None
    flags, holes, outer, inner = found
    u, v = (px - ci * CHUNK) / UNIT, (pz - cj * CHUNK) / UNIT
    c, r = min(7, int(u)), min(7, int(v))
    if holes >> (r * 8 + c) & 1:
        return None
    fu, fv = u - c, v - r
    a, b = outer[r][c], outer[r][c + 1]
    cc, d = outer[r + 1][c], outer[r + 1][c + 1]
    m = inner[r][c]
    # The cell's four triangles meet at its centre vertex.
    if fv <= fu and fv <= 1 - fu:                    # north
        p0, p1, q = (a, 0, 0), (b, 1, 0), (fu, fv)
    elif fv >= fu and fv >= 1 - fu:                  # south
        p0, p1, q = (cc, 0, 1), (d, 1, 1), (fu, fv)
    elif fu < fv:                                    # west
        p0, p1, q = (a, 0, 0), (cc, 0, 1), (fu, fv)
    else:                                            # east
        p0, p1, q = (b, 1, 0), (d, 1, 1), (fu, fv)
    (h0, x0, y0), (h1, x1, y1), (x, y) = p0, p1, q
    x2, y2, h2 = 0.5, 0.5, m
    det = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    l0 = ((y1 - y2) * (x - x2) + (x2 - x1) * (y - y2)) / det
    l1 = ((y2 - y0) * (x - x2) + (x0 - x2) * (y - y2)) / det
    return l0 * h0 + l1 * h1 + (1 - l0 - l1) * h2


# ---------------------------------------------------------------------------
# Water: each chunk's liquid (root ADT, MH2O).


def water(mapdir, name):
    """{(chunk column, chunk row): {(cell column, cell row): (surface at the
    cell's four corners: north-west, north-east, south-west, south-east)}},
    over the whole map: every cell an MH2O instance covers and marks."""
    out = {}
    for tx, ty, path in tiles(mapdir, name):
        data = path.read_bytes()
        for tag, off, size in chunks(data):
            if tag != "MH2O":
                continue
            for k in range(256):
                first, count, _ = struct.unpack_from("<III", data, off + 12 * k)
                if not count or not first:
                    continue
                iy, ix = divmod(k, 16)
                cells = out.setdefault((tx * 16 + ix, ty * 16 + iy), {})
                for j in range(count):
                    (kind, lvf, low, high, x0, y0, w, h, bits, verts) = struct.unpack_from(
                        "<HHffBBBBII", data, off + first + 24 * j)
                    n = (w + 1) * (h + 1)
                    heights = None
                    if verts and lvf in (0, 1, 3):
                        heights = struct.unpack_from("<%df" % n, data, off + verts)
                    elif verts and lvf >= 42:          # a liquid object: heights first when they are plausible
                        guess = struct.unpack_from("<%df" % n, data, off + verts)
                        if all(low - 1 <= v <= high + 1 for v in guess):
                            heights = guess
                    mask = None
                    if bits:
                        nbytes = (w * h + 7) // 8
                        raw = data[off + bits:off + bits + nbytes]
                        mask = [raw[i // 8] >> (i % 8) & 1 for i in range(w * h)]
                    for r in range(h):
                        for c in range(w):
                            if mask is not None and not mask[r * w + c]:
                                continue
                            if heights is None:
                                corners = (high, high, high, high)
                            else:
                                corners = (heights[r * (w + 1) + c], heights[r * (w + 1) + c + 1],
                                           heights[(r + 1) * (w + 1) + c], heights[(r + 1) * (w + 1) + c + 1])
                            cells[(x0 + c, y0 + r)] = corners
    return out


def water_at(liquid, px, pz):
    """The liquid's surface at (px, pz), or None."""
    ci, cj = int(px // CHUNK), int(pz // CHUNK)
    cells = liquid.get((ci, cj))
    if not cells:
        return None
    u, v = (px - ci * CHUNK) / UNIT, (pz - cj * CHUNK) / UNIT
    c, r = min(7, int(u)), min(7, int(v))
    corners = cells.get((c, r))
    if corners is None:
        return None
    fu, fv = u - c, v - r
    nw, ne, sw, se = corners
    return (nw * (1 - fu) + ne * fu) * (1 - fv) + (sw * (1 - fu) + se * fu) * fv


# ---------------------------------------------------------------------------
# The ground's textures: each chunk's layers and alpha maps (_tex0 ADT).


def alpha_map(mcal, offset, flags, big, fix):
    """A layer's 64 x 64 alpha (0-255), rows along pz."""
    if flags & 0x200:                                # compressed (8-bit, run-length)
        out, p = [], offset
        while len(out) < 4096:
            control = mcal[p]
            p += 1
            count = control & 0x7F
            if control & 0x80:
                out += [mcal[p]] * count
                p += 1
            else:
                out += list(mcal[p:p + count])
                p += count
        values = out[:4096]
    elif big:                                        # 8-bit, 4096 bytes
        values = list(mcal[offset:offset + 4096])
    else:                                            # 4-bit, 2048 bytes, low nibble first
        values = []
        for byte in mcal[offset:offset + 2048]:
            values += [(byte & 15) * 17, (byte >> 4) * 17]
    rows = [values[r * 64:(r + 1) * 64] for r in range(64)]
    if fix:                                          # the 64th row and column repeat the 63rd
        for row in rows:
            row[63] = row[62]
        rows[63] = list(rows[62])
    return rows


def ground(mapdir, name, land, names, bounds=None, inside=False):
    """({(chunk column, chunk row): {texture: 64 x 64 weights 0-1, row-major}}, texture names).
    `bounds` (first column, first row, last column, last row): only those
    chunks are weighed (the world's; the tiles reach past it). A chunk
    outside them still names its textures, unless `inside`."""
    big = bool(mphd_flags(mapdir, name) & 0x84)
    out, textures = {}, set()
    for tx, ty, path in tiles(mapdir, name):
        tex = path.with_name(path.stem + "_tex0.adt")
        if not tex.is_file():
            continue
        data = tex.read_bytes()
        ids, k = [], 0
        for tag, off, size in chunks(data):
            if tag == "MDID":
                ids = list(struct.unpack_from("<%dI" % (size // 4), data, off))
            if tag != "MCNK":
                continue
            iy, ix = divmod(k, 16)
            k += 1
            layers, mcal = [], b""
            for t2, o2, s2 in chunks(data, off, off + size):
                if t2 == "MCLY":
                    layers = [struct.unpack_from("<IIIi", data, o2 + 16 * j) for j in range(s2 // 16)]
                elif t2 == "MCAL":
                    mcal = data[o2:o2 + s2]
            if not layers:
                continue
            key = (tx * 16 + ix, ty * 16 + iy)
            if bounds and not (bounds[0] <= key[0] <= bounds[2] and bounds[1] <= key[1] <= bounds[3]):
                if not inside:
                    for tid, _, _, _ in layers:
                        textures.add(names.get(ids[tid], str(ids[tid])).rsplit("/", 1)[-1].rsplit(".", 1)[0])
                continue
            fix = not (land.get(key, (0,))[0] & 0x8000)
            weights = {}
            for index, (tid, flags, offset, _) in enumerate(layers):
                texture = names.get(ids[tid], str(ids[tid])).rsplit("/", 1)[-1].rsplit(".", 1)[0]
                textures.add(texture)
                if index == 0:
                    weights = {texture: array("d", [1.0]) * 4096}
                    continue
                a = [v for row in alpha_map(mcal, offset, flags, big, fix) for v in row]
                for plane in weights.values():
                    for i in range(4096):
                        plane[i] *= 1 - a[i] / 255
                plane = weights.get(texture)
                if plane is None:
                    plane = weights[texture] = array("d", [0.0]) * 4096
                for i in range(4096):
                    plane[i] += a[i] / 255
            out[key] = weights
    return out, sorted(textures)


# ---------------------------------------------------------------------------
# Placements (_obj0 ADT).


def placements(mapdir, name, names, ox, oz, width=WIDTH, height=HEIGHT, units=SCALE):
    out, seen = [], set()
    for tx, ty, path in tiles(mapdir, name):
        obj = path.with_name(path.stem + "_obj0.adt")
        if not obj.is_file():
            continue
        data = obj.read_bytes()
        for tag, off, size in chunks(data):
            if tag == "MDDF":
                for k in range(size // 36):
                    fid, uid, px, py, pz, rx, ry, rz, scale, flags = struct.unpack_from("<II3f3fHH", data, off + 36 * k)
                    if ("m", uid) not in seen:
                        seen.add(("m", uid))
                        out.append(("doodad", fid, px, py, pz, ry, scale / 1024))
            elif tag == "MODF":
                for k in range(size // 64):
                    fid, uid, px, py, pz, rx, ry, rz = struct.unpack_from("<II3f3f", data, off + 64 * k)
                    if ("w", uid) not in seen:
                        seen.add(("w", uid))
                        out.append(("building", fid, px, py, pz, ry, 1.0))
    rows = []
    for kind, fid, px, py, pz, ry, scale in out:
        x, y = (px - ox) * units, (oz - pz) * units
        if -MARGIN <= x <= width + MARGIN and -MARGIN <= y <= height + MARGIN:
            model = names.get(fid, str(fid)).rsplit("/", 1)[-1].rsplit(".", 1)[0]
            rows.append([kind, model, round(x, 1), round(y, 1), round(py, 1), round((ry - 90) % 360, 1),
                         round(scale, 3)])
    rows.sort(key=lambda r: (r[0], r[1], r[2], r[3]))
    return rows


# ---------------------------------------------------------------------------
# The world's texels.


def pack(values):
    return base64.b64encode(zlib.compress(bytes(values), 9)).decode("ascii")


def survey(mapdir, listfile, name, ox, oz, width=WIDTH, height=HEIGHT, relief_base=RELIEF_BASE,
           relief_step=RELIEF_STEP, units=SCALE, wide=False, inside=False, grid=GRID):
    names = {}
    for line in open(listfile, encoding="utf-8", errors="replace"):
        fid, _, path = line.rstrip("\r\n").partition(";")
        if fid.isdigit():
            names[int(fid)] = path
    land = terrain(mapdir, name)
    liquid = water(mapdir, name)
    bounds = (int(ox // CHUNK), int((oz - height / units) // CHUNK),
              int((ox + width / units) // CHUNK), int(oz // CHUNK))
    blend, textures = ground(mapdir, name, land, names, bounds, inside)
    cols, rows = width // grid, height // grid
    relief = [0] * (cols * rows)
    top = 65534 if wide else 254
    depth = bytearray(cols * rows)
    planes = {t: bytearray(cols * rows) for t in textures}
    for row in range(rows):
        y = height - (row + 0.5) * grid
        pz = oz - y / units
        for col in range(cols):
            x = (col + 0.5) * grid
            px = ox + x / units
            i = row * cols + col
            h = height_at(land, px, pz)
            relief[i] = top + 1 if h is None else max(0, min(top, int(round((h - relief_base) / relief_step))))
            surface = water_at(liquid, px, pz)
            if surface is not None and h is not None and surface > h:
                depth[i] = max(1, min(254, int(round((surface - h) / WATER_STEP))))
            ci, cj = int(px // CHUNK), int(pz // CHUNK)
            weights = blend.get((ci, cj))
            if weights is None:
                continue
            c = min(63, int((px - ci * CHUNK) / CHUNK * 64))
            r = min(63, int((pz - cj * CHUNK) / CHUNK * 64))
            for texture, plane in weights.items():
                planes[texture][i] = max(0, min(15, int(round(plane[r * 64 + c] * 15))))
    out = {
        "map": name, "origin": [ox, oz], "scale": units, "grid": grid, "columns": cols, "rows": rows,
        "relief": {"base": relief_base, "step": relief_step,
                   "texels": pack(struct.pack("<%dH" % len(relief), *relief) if wide else relief)},
        "ground": {t: pack(planes[t]) for t in textures},
        "placements": placements(mapdir, name, names, ox, oz, width, height, units),
    }
    if wide:
        out["relief"]["wide"] = True
    if any(depth):
        out["water"] = {"step": WATER_STEP, "texels": pack(depth)}
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("mapdir")
    parser.add_argument("listfile")
    parser.add_argument("out", type=Path)
    parser.add_argument("--map", default="pvpzone03")
    parser.add_argument("--origin", type=float, nargs=2, default=(15430.0, 16182.0))
    parser.add_argument("--size", type=int, nargs=2, default=(WIDTH, HEIGHT), help="the world, units")
    parser.add_argument("--relief", type=float, nargs=2, default=(RELIEF_BASE, RELIEF_STEP),
                        help="the relief's base height and step, yards")
    parser.add_argument("--wide-relief", action="store_true", help="two bytes a height")
    parser.add_argument("--scale", type=float, default=SCALE, help="world units per yard")
    parser.add_argument("--grid", type=int, default=GRID, help="world units per texel of the output")
    parser.add_argument("--ground-inside", action="store_true",
                        help="leave out ground textures that no chunk inside the world uses")
    args = parser.parse_args()
    units = int(args.scale) if args.scale == int(args.scale) else args.scale
    data = survey(args.mapdir, args.listfile, args.map, *args.origin, *args.size, *args.relief, units=units,
                  wide=args.wide_relief, inside=args.ground_inside, grid=args.grid)
    text = json.dumps(data, indent=0, separators=(",", ":")) + "\n"
    args.out.write_bytes(text.encode("utf-8"))
    print("WROTE: %s; %d placements; ground %s; %d bytes" % (args.out, len(data["placements"]),
                                                            ",".join(sorted(data["ground"])), len(text)))


if __name__ == "__main__":
    main()
