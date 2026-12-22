"""Name a map's tiles for scripts/wowcasc.py from the map's own WDT.

python scripts/wdt_tiles.py WDT MAP X0..X1 Y0..Y1

Prints one `FileDataID=name` argument for `wowcasc.py extract` per file: each
tile's root, _obj0 and _tex0 ADT (the three scripts/wow_map_survey.py reads)
for tile columns X0..X1 and rows Y0..Y1, named
world/maps/MAP/MAP_XX_YY[_obj0|_tex0].adt. The numbers come from the WDT's
MAID chunk, the client's own table for that build: 64 x 64 tiles, row by row,
eight FileDataIDs each (root, obj0, obj1, tex0, lod, two map textures,
minimap). A tile the map does not have (a root of 0) is left out.

A continent's tiles are not all in the community listfile under one build's
numbers; the WDT's are that client's. Get the WDT itself by its FileDataID
(Kalimdor's is 782779):

python scripts/wowcasc.py "%WOW%" extract KAL 782779=world/maps/kalimdor/kalimdor.wdt --product wowf
python scripts/wdt_tiles.py KAL/world/maps/kalimdor/kalimdor.wdt kalimdor 31..37 17..26

Reads the one file and writes nothing. Standard library only.
"""
import struct
import sys

SIDE = 64                                   # tiles a side
FIELDS = 8                                  # FileDataIDs a tile
WANTED = ((0, ""), (1, "_obj0"), (3, "_tex0"))


def maid(data):
    """The MAID chunk's FileDataIDs (SIDE * SIDE * FIELDS of them)."""
    offset = 0
    while offset + 8 <= len(data):
        tag, size = data[offset:offset + 4], struct.unpack_from("<I", data, offset + 4)[0]
        if tag == b"DIAM":                  # chunk names are stored reversed
            if size != SIDE * SIDE * FIELDS * 4 or offset + 8 + size > len(data):
                raise SystemExit(f"MAID: {size} bytes, not a {SIDE} x {SIDE} table of {FIELDS}")
            return struct.unpack_from("<%dI" % (size // 4), data, offset + 8)
        offset += 8 + size
    raise SystemExit("no MAID chunk: not a WDT that names its tiles by FileDataID")


def span(text):
    """'31..37' or '31' as an inclusive range of tile numbers."""
    first, _, last = text.partition("..")
    first, last = int(first), int(last or first)
    if not 0 <= first <= last < SIDE:
        raise SystemExit(f"tiles {text}: from 0 to {SIDE - 1}, low..high")
    return range(first, last + 1)


def arguments(ids, name, columns, rows):
    """['FileDataID=world/maps/name/name_XX_YY.adt', ...] by column, then row."""
    out = []
    for x in columns:
        for y in rows:
            tile = ids[(y * SIDE + x) * FIELDS:(y * SIDE + x + 1) * FIELDS]
            if tile[0] == 0:
                continue
            for field, suffix in WANTED:
                if tile[field] == 0:
                    raise SystemExit(f"tile {x}, {y} has no {suffix or 'root'} file")
                out.append("%d=world/maps/%s/%s_%02d_%02d%s.adt" % (tile[field], name, name, x, y, suffix))
    return out


def main(argv):
    if len(argv) != 4:
        raise SystemExit(__doc__)
    with open(argv[0], "rb") as handle:
        ids = maid(handle.read())
    names = arguments(ids, argv[1].lower(), span(argv[2]), span(argv[3]))
    if not names:
        raise SystemExit("the map has none of those tiles")
    print(" ".join(names))


if __name__ == "__main__":
    main(sys.argv[1:])
