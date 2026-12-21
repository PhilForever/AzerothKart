"""Build the minimap button's icon from a kart's own sprite sheet.

python scripts/build_minimap_icon.py            # write Assets/UI/MinimapIcon.tga
python scripts/build_minimap_icon.py --check    # verify its exact bytes, write nothing
python scripts/build_minimap_icon.py --preview OUT.png   # also a PNG to review

The icon is 32 x 32 texels: the Steam Tank side on (its sheet's frame for a
heading of 0 degrees, facing right), without its soft shadow (texels under
alpha SHADOW: the shadow is alpha 96 to 111, the body 240 and over), cropped
to a square round what is left, averaged down so that square spans SPAN
texels (each texel the coverage-weighted mean of the texels under it, over
premultiplied alpha, in plain arithmetic: every machine agrees) and centred.
No new art: the pixels are the sheet's. Of the karts tried inside the ring
at the sizes below, the brass tank side on read best: a vehicle, with
wheels, that stands out from the dark disc.

MinimapButton.lua draws it 18 x 18 inside the client's own minimap ring, on
the client's dark disc. A TGA stores no smaller copies (mipmaps), so the
texture is made about the size it is drawn: 18 UI units are 22 screen pixels
at the usual 1080p scale, and 34 at 1440p with UI scale 1.

The preview shows the icon at 1x, 2x and 8x on a plain dark disc (drawn
here, not the client's).
"""
import argparse
import hashlib
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from build_kart_icons import ADDON, karts, read_tga  # noqa: E402  (the same kart list and TGA reader)

OUTPUT = ADDON / "Assets" / "UI" / "MinimapIcon.tga"
KART = "steam_tank"
HEADING = 0         # degrees: side on, facing right
SIZE = 32           # texels a side
SPAN = 30           # the kart's square, in texels, inside the icon
SHADOW = 128        # texels under this alpha are the shadow and are left out


def frame(entry):
    """The kart's frame for HEADING as top-down [r, g, b, a] rows, shadow left out."""
    file = ADDON / entry["path"].replace("Interface\\AddOns\\AzerothKart\\", "").replace("\\", "/")
    width, height, data = read_tga(file)
    frames, columns = int(entry["frames"]), int(entry["columns"])
    index = int(math.floor(math.radians(HEADING) % (2 * math.pi) / (2 * math.pi) * frames + 0.5)) % frames
    size = width // columns
    x0, y0 = (index % columns) * size, (index // columns) * size      # y0 from the top
    rows = []
    for y in range(y0, y0 + size):
        offset = 18 + ((height - 1 - y) * width + x0) * 4
        line = []
        for x in range(size):
            b, g, r, a = data[offset + 4 * x:offset + 4 * x + 4]
            line.append([r, g, b, a] if a >= SHADOW else [0, 0, 0, 0])
        rows.append(line)
    return rows


def extent(rows):
    xs = [x for row in rows for x, p in enumerate(row) if p[3]]
    ys = [y for y, row in enumerate(rows) for p in row if p[3]]
    return min(xs), min(ys), max(xs), max(ys)


def averaged(rows, left, top, side, span):
    """The square at (left, top), `side` texels a side, averaged down to
    span x span. Beyond the rows is transparent."""
    size = len(rows)
    step = side / span
    out = []
    for j in range(span):
        y0, y1 = top + j * step, top + (j + 1) * step
        line = []
        for i in range(span):
            x0, x1 = left + i * step, left + (i + 1) * step
            red = green = blue = weight = 0.0
            for y in range(math.floor(y0), math.ceil(y1)):
                wy = min(y + 1, y1) - max(y, y0)
                if wy <= 0 or not 0 <= y < size:
                    continue
                for x in range(math.floor(x0), math.ceil(x1)):
                    wx = min(x + 1, x1) - max(x, x0)
                    if wx <= 0 or not 0 <= x < size:
                        continue
                    r, g, b, a = rows[y][x]
                    w = wx * wy * a
                    red, green, blue, weight = red + r * w, green + g * w, blue + b * w, weight + w
            alpha = weight / (step * step)
            if alpha < 0.5:
                line.append([0, 0, 0, 0])
            else:
                line.append([min(255, int(red / weight + 0.5)), min(255, int(green / weight + 0.5)),
                             min(255, int(blue / weight + 0.5)), min(255, int(alpha + 0.5))])
        out.append(line)
    return out


def icon():
    entry = dict(karts())[KART]
    rows = frame(entry)
    x0, y0, x1, y1 = extent(rows)
    side = max(x1 - x0, y1 - y0) + 1
    left, top = (x0 + x1 + 1 - side) / 2, (y0 + y1 + 1 - side) / 2
    kart = averaged(rows, left, top, side, SPAN)
    margin = (SIZE - SPAN) // 2
    pixels = [[[0, 0, 0, 0] for _ in range(SIZE)] for _ in range(SIZE)]
    for y, row in enumerate(kart):
        pixels[margin + y][margin:margin + SPAN] = row
    return pixels, entry["name"]


def preview(pixels):
    """The icon at 1x, 2x and 8x, each on a dark disc, on a slate card."""
    scales, gap = (1, 2, 8), 12
    width = sum(SIZE * s for s in scales) + gap * (len(scales) + 1)
    height = SIZE * max(scales) + 2 * gap
    card = [[[38, 42, 52, 255] for _ in range(width)] for _ in range(height)]
    x = gap
    for scale in scales:
        y = (height - SIZE * scale) // 2
        centre, radius = SIZE * scale / 2, SIZE * scale * 0.47
        for j in range(SIZE * scale):
            for i in range(SIZE * scale):
                inside = math.hypot(i + 0.5 - centre, j + 0.5 - centre) <= radius
                base = [12, 12, 14] if inside else card[y + j][x + i][:3]
                texel = pixels[j // scale][i // scale]
                alpha = texel[3]
                card[y + j][x + i] = [(texel[k] * alpha + base[k] * (255 - alpha) + 127) // 255
                                      for k in range(3)] + [255]
        x += SIZE * scale + gap
    return card


def main():
    from paintkit import encode_png, encode_tga
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--preview")
    args = parser.parse_args()
    pixels, name = icon()
    data = encode_tga(pixels)
    relative = OUTPUT.relative_to(ROOT).as_posix()
    if args.check:
        if not OUTPUT.is_file() or OUTPUT.read_bytes() != data:
            raise SystemExit(f"STALE: {relative}; run without --check")
        print(f"CHECK PASS: {relative}")
    else:
        OUTPUT.write_bytes(data)
        print(f"WROTE: {relative}")
    print(f"{name}; {len(data)} bytes; sha256={hashlib.sha256(data).hexdigest()}")
    if args.preview:
        Path(args.preview).write_bytes(encode_png(preview(pixels)))
        print(f"preview: {args.preview}")


if __name__ == "__main__":
    main()
