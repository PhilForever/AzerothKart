"""scripts/wdt_tiles.py: a map's tiles named for wowcasc.py from a WDT's own
table. A WDT made here; no client file is read. Standard library only.
Run with `python tests/test_wdt_tiles.py -q`."""
import contextlib
import io
import struct
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import wdt_tiles  # noqa: E402


def chunk(tag, body):
    return tag[::-1] + struct.pack("<I", len(body)) + body


def wdt(tiles, table=True):
    """A WDT with `tiles`: {(x, y): eight FileDataIDs}."""
    ids = [0] * (64 * 64 * 8)
    for (x, y), fields in tiles.items():
        ids[(y * 64 + x) * 8:(y * 64 + x) * 8 + 8] = fields
    data = chunk(b"MVER", struct.pack("<I", 18)) + chunk(b"MPHD", bytes(32)) + chunk(b"MAIN", bytes(64 * 64 * 8))
    if table:
        data += chunk(b"MAID", struct.pack("<%dI" % len(ids), *ids))
    return data + chunk(b"MAI2", bytes(16))


TILES = {(31, 17): (100, 101, 102, 103, 104, 105, 106, 107),
         (32, 17): (200, 201, 202, 203, 0, 0, 0, 0),
         (31, 18): (300, 301, 302, 303, 304, 0, 0, 0),
         (63, 63): (900, 901, 902, 903, 0, 0, 0, 0)}


class WdtTiles(unittest.TestCase):
    def test_names_root_obj0_and_tex0_by_column_then_row(self):
        ids = wdt_tiles.maid(wdt(TILES))
        self.assertEqual(len(ids), 64 * 64 * 8)
        self.assertEqual(wdt_tiles.arguments(ids, "kalimdor", range(31, 33), range(17, 19)), [
            "100=world/maps/kalimdor/kalimdor_31_17.adt",
            "101=world/maps/kalimdor/kalimdor_31_17_obj0.adt",
            "103=world/maps/kalimdor/kalimdor_31_17_tex0.adt",
            "300=world/maps/kalimdor/kalimdor_31_18.adt",
            "301=world/maps/kalimdor/kalimdor_31_18_obj0.adt",
            "303=world/maps/kalimdor/kalimdor_31_18_tex0.adt",
            "200=world/maps/kalimdor/kalimdor_32_17.adt",
            "201=world/maps/kalimdor/kalimdor_32_17_obj0.adt",
            "203=world/maps/kalimdor/kalimdor_32_17_tex0.adt",
        ])

    def test_a_tile_the_map_lacks_is_left_out_and_single_digits_are_padded(self):
        tiles = dict(TILES)
        tiles[(5, 7)] = (50, 51, 52, 53, 0, 0, 0, 0)
        ids = wdt_tiles.maid(wdt(tiles))
        self.assertEqual(wdt_tiles.arguments(ids, "azeroth", range(4, 7), range(7, 8)), [
            "50=world/maps/azeroth/azeroth_05_07.adt",
            "51=world/maps/azeroth/azeroth_05_07_obj0.adt",
            "53=world/maps/azeroth/azeroth_05_07_tex0.adt",
        ])
        self.assertEqual(wdt_tiles.arguments(ids, "azeroth", range(40, 42), range(0, 2)), [])
        self.assertEqual(len(wdt_tiles.arguments(ids, "azeroth", range(63, 64), range(63, 64))), 3)

    def test_a_tile_without_one_of_its_three_files_stops(self):
        ids = wdt_tiles.maid(wdt({(1, 1): (10, 11, 12, 0, 0, 0, 0, 0)}))
        with self.assertRaises(SystemExit) as stop:
            wdt_tiles.arguments(ids, "kalimdor", range(1, 2), range(1, 2))
        self.assertIn("_tex0", str(stop.exception))

    def test_spans(self):
        self.assertEqual(list(wdt_tiles.span("31..33")), [31, 32, 33])
        self.assertEqual(list(wdt_tiles.span("7")), [7])
        self.assertEqual(list(wdt_tiles.span("0..63"))[-1], 63)
        for bad in ("33..31", "0..64", "-1..3"):
            with self.assertRaises(SystemExit):
                wdt_tiles.span(bad)

    def test_a_wdt_without_the_table_or_with_a_short_one_is_refused(self):
        with self.assertRaises(SystemExit) as stop:
            wdt_tiles.maid(wdt(TILES, table=False))
        self.assertIn("MAID", str(stop.exception))
        short = chunk(b"MVER", struct.pack("<I", 18)) + chunk(b"MAID", bytes(64))
        with self.assertRaises(SystemExit):
            wdt_tiles.maid(short)
        cut = wdt(TILES)[:5000]
        with self.assertRaises(SystemExit):
            wdt_tiles.maid(cut)

    def test_the_command_prints_one_line_of_arguments_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "kalimdor.wdt"
            path.write_bytes(wdt(TILES))
            before = sorted(p.name for p in Path(folder).iterdir())
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                wdt_tiles.main([str(path), "Kalimdor", "31..32", "17"])
            words = out.getvalue().split()
            self.assertEqual(out.getvalue().count("\n"), 1)
            self.assertEqual(words, ["100=world/maps/kalimdor/kalimdor_31_17.adt",
                                     "101=world/maps/kalimdor/kalimdor_31_17_obj0.adt",
                                     "103=world/maps/kalimdor/kalimdor_31_17_tex0.adt",
                                     "200=world/maps/kalimdor/kalimdor_32_17.adt",
                                     "201=world/maps/kalimdor/kalimdor_32_17_obj0.adt",
                                     "203=world/maps/kalimdor/kalimdor_32_17_tex0.adt"])
            self.assertEqual(sorted(p.name for p in Path(folder).iterdir()), before)
            with self.assertRaises(SystemExit):
                wdt_tiles.main([str(path), "kalimdor", "40..41", "0..1"])     # none of those tiles
            with self.assertRaises(SystemExit):
                wdt_tiles.main([str(path), "kalimdor"])                       # usage


if __name__ == "__main__":
    unittest.main()
