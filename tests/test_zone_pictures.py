"""A zone run's pictures against its data (Zones.lua): the canopy's trees and
the ground's pictures, as the game puts them together.

Reads the shipped files only; no Warcraft III file is needed. Needs numpy.
Run with `python tests/test_zone_pictures.py -q`.
"""
import re
import struct
import unittest
from pathlib import Path

try:
    import numpy as np
except ImportError:
    np = None

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "addon" / "AzerothKart"
FOLDERS = {"winterspring": "Winterspring", "felwood": "Felwood", "mount_hyjal": "MountHyjal"}
# The kinds that stand over the road, and the rock over Winterspring's tunnels: no trees.
SPANS = {"mount_hyjal": (14, 15, 16), "winterspring": tuple(range(11, 21))}
ROCK = {"winterspring": tuple(range(16, 21))}     # those of them that are rock over a tunnel, their edges ragged
FEWEST = {"winterspring": 40}                     # trees beside the road: over 140 but where it runs through a gorge
ROAD = 52                                         # the road's half width


def tga(path):
    """A BGRA32 bottom-left TGA as rows from the top, RGBA."""
    raw = path.read_bytes()
    width, height, depth, descriptor = struct.unpack_from("<HHBB", raw, 12)
    assert depth == 32 and descriptor == 8 and len(raw) == 18 + width * height * 4, path
    pixels = np.frombuffer(raw, dtype=np.uint8, offset=18).reshape(height, width, 4)
    return pixels[::-1, :, [2, 1, 0, 3]]


def zones():
    text = (ADDON / "Zones.lua").read_text("utf-8")
    out = {}
    for zone, body in re.findall(r'^Zones\["(\w+)"\] = \{$(.*?)^\}$', text, re.M | re.S):
        def boxes(source, *names):
            pattern = r"\{" + ",".join(name + r"=(-?\d+)" for name in names) + r"\}"
            return [tuple(int(v) for v in found) for found in re.findall(pattern, source)]
        line = body[body.index("    centerline={"):body.index("    branches={")]
        trees = body[body.index("        trees={"):]
        out[zone] = {
            "line": np.array([(float(x), float(y)) for x, y in re.findall(r"\{x=([-\d.]+),y=([-\d.]+)\}", line)]),
            "tiles": boxes(body, "x0", "y0", "x1", "y1"), "cells": boxes(body, "x", "y", "w", "h", "ox", "oy"),
            "trees": [tuple(int(v) for v in found) for found in re.findall(r"\{(\d+),(\d+),(\d+)\}", trees)]}
    return out


def from_road(line, points):
    """Each point's distance from the centerline."""
    best = np.full(len(points), np.inf)
    a, b = line[:-1], line[1:]
    low, high = points.min(0) - 700, points.max(0) + 700
    near = ((np.maximum(a, b) >= low) & (np.minimum(a, b) <= high)).all(1)
    for (ax, ay), (bx, by) in zip(a[near], b[near]):
        dx, dy = bx - ax, by - ay
        length = dx * dx + dy * dy
        t = np.clip(((points[:, 0] - ax) * dx + (points[:, 1] - ay) * dy) / length, 0, 1) if length else 0
        best = np.minimum(best, np.hypot(points[:, 0] - ax - t * dx, points[:, 1] - ay - t * dy))
    return best


@unittest.skipIf(np is None, "numpy is not installed")
class ZonePictures(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.zones = zones()

    def test_every_zone_is_known_here(self):
        self.assertEqual(sorted(self.zones), sorted(FOLDERS))

    def test_the_ground_s_pictures_are_opaque_and_their_boxes_sizes(self):
        for zone, data in self.zones.items():
            self.assertGreater(len(data["tiles"]), 8, zone)
            for number, (x0, y0, x1, y1) in enumerate(data["tiles"], 1):
                picture = tga(ADDON / "Assets/Tracks" / FOLDERS[zone] / ("Background%d.tga" % number))
                self.assertEqual(picture.shape[:2], (y1 - y0, x1 - x0), (zone, number))
                self.assertEqual(int(picture[..., 3].min()), 255, (zone, number))

    def test_the_canopy_s_cells_hold_one_whole_tree_each(self):
        for zone, data in self.zones.items():
            picture = tga(ADDON / "Assets/Tracks" / FOLDERS[zone] / "Canopy.tga")
            alpha = picture[..., 3].copy()
            for kind, (x, y, w, h, ox, oy) in enumerate(data["cells"], 1):
                cell = alpha[y:y + h, x:x + w] > 40
                slack = 12 if kind in ROCK.get(zone, ()) else 1
                self.assertTrue(cell[:, :slack].any() and cell[:, -slack:].any() and cell[:slack].any()
                                and cell[-slack:].any(), ("a cell fits its tree", zone, kind))
                # a crown most of its cell, a bare tree or an arch a good part of it
                self.assertTrue(0.15 < cell.mean() < 0.95, (zone, x, y, round(float(cell.mean()), 2)))
                alpha[y:y + h, x:x + w] = 0
            self.assertEqual(int(alpha.max()), 0, "nothing is drawn outside the cells")

    def test_no_crown_hangs_over_the_road(self):
        # The owner: "Trees big." Great trees right up to the road, and the road itself always in sight.
        for zone, data in self.zones.items():
            alpha = tga(ADDON / "Assets/Tracks" / FOLDERS[zone] / "Canopy.tga")[..., 3]
            rims = []
            for x, y, w, h, ox, oy in data["cells"]:
                solid = np.pad(alpha[y:y + h, x:x + w] > 40, 1)
                inner = solid[1:-1, :-2] & solid[1:-1, 2:] & solid[:-2, 1:-1] & solid[2:, 1:-1]
                rows, cols = np.nonzero(solid[1:-1, 1:-1] & ~inner)
                rims.append(np.stack([cols - ox + 0.5, oy - rows - 0.5], 1)[::3])
            trees = [tree for tree in data["trees"] if tree[0] not in SPANS.get(zone, ())]
            self.assertGreater(len(trees), FEWEST.get(zone, 140), zone)
            nearest = [from_road(data["line"], rims[kind - 1] + (x, y)).min() for kind, x, y in trees]
            self.assertGreater(min(nearest), ROAD + 3, zone)
            # and most of them reach over the verge a kart can drive on
            self.assertGreater(np.mean(np.array(nearest) < 112), 0.9, zone)


if __name__ == "__main__":
    unittest.main()
