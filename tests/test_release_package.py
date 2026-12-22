"""The release package's compressed pictures and its one rewritten file
(scripts/blp.py, scripts/build_release.py). Run with `python tests/test_release_package.py -q`.

Needs numpy; the Courses.lua comparison also needs lupa and the check against
an independent BLP reader needs Pillow (each is skipped without it). Offline:
nothing here shows that the game client loads these files or how they look in it.
"""
import struct
import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import blp  # noqa: E402
import build_release  # noqa: E402

ADDON = ROOT / "addon" / "AzerothKart"


def write_tga(path, rgba, top_first, depth=32):
    height, width = rgba.shape[:2]
    rows = rgba if top_first else rgba[::-1]
    pixels = rows[..., [2, 1, 0, 3]] if depth == 32 else rows[..., [2, 1, 0]]
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, depth,
                         (8 if depth == 32 else 0) | (0x20 if top_first else 0))
    Path(path).write_bytes(header + np.ascontiguousarray(pixels).tobytes())


def painting(size=64, seed=7):
    """A small picture with what the track pictures have: gradients, texture and hard edges."""
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    picture = np.stack((90 + x * 2, 120 + y, 60 + (x + y) / 2), axis=-1)
    picture += rng.normal(0, 6, picture.shape)
    picture[size // 4:size // 2, size // 4:size // 2] = (200, 40, 30)
    picture[size // 2:, : size // 8] = (20, 20, 24)
    return np.clip(picture, 0, 255).astype(np.uint8)


class Dxt1Tests(unittest.TestCase):
    def test_a_painting_survives_closely_and_never_uses_the_transparent_index(self):
        picture = painting()
        blocks = blp.encode_bc1(picture)
        self.assertEqual(len(blocks), 64 * 64 // 2)
        decoded = blp.decode_bc1(blocks, 64, 64)
        self.assertGreater(blp.psnr(picture, decoded), 33.0)
        self.assertFalse(blp.uses_three_colour_form(blocks))

    def test_more_effort_is_never_worse(self):
        picture = painting(seed=11)
        quick = blp.psnr(picture, blp.decode_bc1(blp.encode_bc1(picture, passes=0), 64, 64))
        careful = blp.psnr(picture, blp.decode_bc1(blp.encode_bc1(picture, passes=4), 64, 64))
        self.assertGreaterEqual(careful, quick)

    def test_two_colours_a_block_are_exact_when_16_bits_hold_them(self):
        picture = np.zeros((8, 8, 3), dtype=np.uint8)
        picture[::2, ::2] = picture[1::2, 1::2] = 255          # a checkerboard of black and white
        self.assertTrue((blp.decode_bc1(blp.encode_bc1(picture), 8, 8) == picture).all())

    def test_one_flat_colour_lands_within_two_steps_whatever_it_is(self):
        # Every grey, and colours whose 16-bit neighbours are far apart: the
        # mixed pair reaches between the 32 and 64 levels.
        worst = 0
        for value in range(256):
            picture = np.full((4, 4, 3), value, dtype=np.uint8)
            picture[..., 1] = 255 - value
            blocks = blp.encode_bc1(picture)
            self.assertFalse(blp.uses_three_colour_form(blocks))
            worst = max(worst, int(np.abs(blp.decode_bc1(blocks, 4, 4).astype(int) - picture).max()))
        self.assertLessEqual(worst, 2)

    def test_equal_colours_use_index_zero_only(self):
        picture = np.zeros((4, 8, 3), dtype=np.uint8)           # two flat black blocks: both colours are 0
        blocks = np.frombuffer(blp.encode_bc1(picture), dtype=np.uint8).reshape(-1, 8)
        self.assertTrue((blocks[:, :4] == 0).all() and (blocks[:, 4:] == 0).all())

    def test_blocks_run_in_reading_order(self):
        picture = np.zeros((8, 8, 3), dtype=np.uint8)
        picture[:4, 4:] = (255, 0, 0)                           # the second block is red
        picture[4:, :4] = (0, 0, 255)                           # the third is blue
        blocks = np.frombuffer(blp.encode_bc1(picture), dtype=np.uint8).reshape(-1, 8)
        colour = lambda b: int(b[0]) | int(b[1]) << 8
        self.assertEqual([colour(b) for b in blocks], [0, 0xF800, 0x001F, 0])
        self.assertTrue((blp.decode_bc1(blocks.tobytes(), 8, 8) == picture).all())

    def test_sides_must_be_multiples_of_four(self):
        with self.assertRaises(ValueError):
            blp.encode_bc1(np.zeros((6, 8, 3), dtype=np.uint8))


class FileTests(unittest.TestCase):
    def test_tga_rows_are_read_top_first_from_either_origin_and_depth(self):
        rgba = np.dstack((painting(16), np.full((16, 16), 255, dtype=np.uint8)))
        rgba[0, 0] = (1, 2, 3, 255)
        with tempfile.TemporaryDirectory() as folder:
            for top_first in (False, True):
                for depth in (24, 32):
                    path = Path(folder) / f"{top_first}-{depth}.tga"
                    write_tga(path, rgba, top_first, depth)
                    self.assertTrue((blp.read_tga(path) == rgba).all(), (top_first, depth))

    def test_blp2_layout_is_the_client_s_own(self):
        picture = painting(32)
        blocks = blp.encode_bc1(picture)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "picture.blp"
            blp.write_blp2_dxt1(path, 32, 32, blocks)
            raw = path.read_bytes()
            # As the client's own opaque DXT pictures: BLP2, type 1, DXT, alpha
            # depth 0, DXT1; here without smaller copies, the data straight
            # after the 1,172-byte header.
            self.assertEqual(raw[:4], b"BLP2")
            self.assertEqual(struct.unpack_from("<IBBBBII", raw, 4), (1, 2, 0, 0, 0, 32, 32))
            self.assertEqual(struct.unpack_from("<16I", raw, 20), (1172,) + (0,) * 15)
            self.assertEqual(struct.unpack_from("<16I", raw, 84), (len(blocks),) + (0,) * 15)
            self.assertEqual(len(raw), 1172 + len(blocks))
            info = blp.read_blp2(path)
            self.assertEqual((info["width"], info["height"], info["data"]), (32, 32, blocks))
            with self.assertRaises(ValueError):
                blp.write_blp2_dxt1(path, 48, 32, blocks)       # not a power of two

    def test_an_independent_reader_sees_the_same_picture(self):
        try:
            from PIL import Image  # noqa: F401
        except ImportError:
            self.skipTest("Pillow is not installed")
        picture = painting(64, seed=3)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "picture.blp"
            blp.write_blp2_dxt1(path, 64, 64, blp.encode_bc1(picture))
            self.assertEqual(build_release.check_with_pillow(path), "read the same")
            # A file whose rows are upside down is told apart.
            flipped = Path(folder) / "flipped.blp"
            blp.write_blp2_dxt1(flipped, 64, 64, blp.encode_bc1(picture[::-1].copy()))
            with Image.open(flipped) as image:
                self.assertGreater(np.abs(np.asarray(image).astype(int) - picture).max(), 60)


class PolicyTests(unittest.TestCase):
    def pictures(self):
        files = sorted(str(p.relative_to(ADDON)).replace("\\", "/") for p in ADDON.rglob("*.tga"))
        return files, [name for name in files if build_release.PICTURE.match(name)]

    def test_only_track_backgrounds_are_candidates(self):
        files, chosen = self.pictures()
        self.assertEqual(len(files), 160)
        self.assertEqual(len(chosen), 110)     # Winterspring's 21, Felwood's 32, Mount Hyjal's 40 and seventeen others
        for name in files:
            self.assertEqual(name in chosen, name.startswith("Assets/Tracks/") and "/Background" in name, name)
        for name in build_release.KEEP_ORIGINAL:
            self.assertIn(name, chosen)

    def test_every_candidate_is_opaque_with_power_of_two_sides(self):
        for name in self.pictures()[1]:
            raw = (ADDON / name).read_bytes()
            width, height, depth = struct.unpack_from("<HHB", raw, 12)
            self.assertEqual(depth, 32, name)
            self.assertTrue(width & (width - 1) == 0 and height & (height - 1) == 0, name)
            alpha = np.frombuffer(raw, dtype=np.uint8, count=width * height * 4, offset=18)[3::4]
            self.assertEqual(int(alpha.min()), 255, name)

    def test_courses_lua_names_every_candidate_and_changes_in_those_names_only(self):
        source = (ADDON / "Courses.lua").read_text("utf-8")
        converted = [name for name in self.pictures()[1] if name not in build_release.KEEP_ORIGINAL]
        rewritten, counts = build_release.rewrite_courses(source, converted)
        self.assertEqual(sum(counts.values()), 20)              # Alterac's first tile is named twice
        self.assertEqual(rewritten.count(".blp"), 20)
        self.assertEqual(rewritten.count(".tga"), source.count(".tga") - 20)
        self.assertIn('"SaltFlats\\\\Background.tga"', rewritten)
        self.assertEqual(rewritten.replace(".blp", ".tga"), source)
        with self.assertRaises(SystemExit):
            build_release.rewrite_courses(source, ["Assets/Tracks/Nowhere/Background.tga"])
        # A zone run's pictures past its first are named after it, so Courses.lua
        # names none of them; they need the first beside them, and only a zone
        # run's pictures are named so.
        for folder, number in (("Winterspring", 21), ("Felwood", 32), ("MountHyjal", 40)):
            zone = [name for name in converted if f"/{folder}/" in name]
            self.assertEqual(len(zone), number)
            self.assertEqual([counts[name] for name in zone if name.endswith("/Background1.tga")], [1])
            self.assertEqual({counts[name] for name in zone if not name.endswith("/Background1.tga")}, {0})
        for stray in (["Assets/Tracks/Felwood/Background2.tga"],
                      ["Assets/Tracks/Felwood/Background1.tga", "Assets/Tracks/Nowhere/Background2.tga"],
                      ["Assets/Tracks/AlteracValley/Background1.tga", "Assets/Tracks/AlteracValley/Background9.tga"]):
            with self.assertRaises(SystemExit):
                build_release.rewrite_courses(source, stray)

    def test_the_rewritten_catalogue_is_the_same_catalogue(self):
        try:
            from lupa import lua51
        except ImportError:
            self.skipTest("lupa is not installed")
        order = []
        for line in (ADDON / "AzerothKart.toc").read_text("utf-8").splitlines():
            if line.strip().endswith(".lua"):
                order.append(line.strip())
                if line.strip() == "Courses.lua":
                    break
        source = (ADDON / "Courses.lua").read_text("utf-8")
        converted = [name for name in self.pictures()[1] if name not in build_release.KEEP_ORIGINAL]
        rewritten, _ = build_release.rewrite_courses(source, converted)

        def catalogue(courses_text):
            lua = lua51.LuaRuntime(unpack_returned_tuples=True)
            load = lua.eval("""function(paths, text)
                local ns = {}
                for i = 1, #paths do assert(loadfile(paths[i]))("AzerothKart", ns) end
                assert(loadstring(text, "Courses.lua"))("AzerothKart", ns)
                local out = {}
                local function walk(value, key)
                    if type(value) == "table" then
                        local keys = {}
                        for k in pairs(value) do keys[#keys + 1] = tostring(k) end
                        table.sort(keys)
                        for _, k in ipairs(keys) do
                            local v = value[k]
                            if v == nil then v = value[tonumber(k)] end
                            walk(v, key .. "." .. k)
                        end
                    elseif type(value) ~= "function" then out[#out + 1] = key .. "=" .. tostring(value) end
                end
                walk(ns.Courses.LIST, "LIST")
                return table.concat(out, "\\n")
            end""")
            paths = lua.table(*[str(ADDON / name) for name in order[:-1]])
            return load(paths, courses_text)

        before, after = catalogue(source), catalogue(rewritten)
        self.assertGreater(before.count("Background"), 20)
        self.assertNotEqual(before, after)
        self.assertEqual(after.replace(".blp", ".tga"), before)
        self.assertEqual(after.count(".blp"), 113)              # every tile of the zone runs' among them


if __name__ == "__main__":
    unittest.main()
