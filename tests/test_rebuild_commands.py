"""The surveyed tracks' rebuild commands fetch what their builds read.

Each surveyed track's sheet (docs/art/tracks/) gives the scripts/wc3casc.py
commands that fetch its pictures' Warcraft III files. A build loads the model
of every piece of scenery its layout places, drawn or not (a piece left out
over the road is loaded first), so the commands must name every model the
layout can ask for, not only those the sources list says were drawn. Reads
the layouts and the sheets; no Warcraft III file is needed.
Run with `python tests/test_rebuild_commands.py -q` (about ten seconds).
"""
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
TRACKS = ROOT / "docs" / "art" / "tracks"
SHEETS = {"warsong_gulch": "warsong-gulch.md", "arathi_basin": "arathi-basin.md",
          "alterac_valley": "alterac-valley.md", "felwood": "felwood.md", "mount_hyjal": "mount-hyjal.md",
          "winterspring": "winterspring.md"}
ZONES = ("felwood", "mount_hyjal", "winterspring")


def patterns(sheet):
    text = (TRACKS / sheet).read_text("utf-8")
    return [re.compile(p, re.I) for p in re.findall(r'wc3casc\.py %W3% extract "([^"]+)" WC3', text)]


def courses():
    import battleground_layouts
    import zone_layouts
    return {d["id"]: d for d in list(battleground_layouts.BATTLEGROUNDS) + list(zone_layouts.ZONES)}


def placed(d):
    """Every model a layout can ask for: a battleground's scenery as it lists
    it; a zone's places, its lamps, whatever its woods are grown from, and
    what stands by its tunnels, along its bridges of rock and in its gulfs
    (zone_paint.py). The project's own meshes are not files."""
    if "woods" not in d:
        items = d["props"]
    else:
        woods = d["woods"]
        items = list(d["landmarks"]) + list(woods["trees"]) + [lamp["model"] for lamp in d.get("lamps", ())]
        for group in list(woods["floor"]) + list(woods["dressing"]) + [woods.get("banks") or {"models": ()}]:
            items += group["models"]
        items += list(d.get("below", ())) + [arch for way in d.get("burrows", ()) for arch in way["arches"]]
        items += [m for way in d.get("causeways", ()) for m in way["edge"]["models"]]
        items += (d.get("burrow") or {"rocks": {"models": ()}})["rocks"]["models"]
    return sorted({item["model"] for item in items if item.get("model") and not item["model"].startswith("mesh:")})


class RebuildCommands(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.courses = courses()

    def test_every_surveyed_course_has_its_sheet(self):
        self.assertEqual(sorted(self.courses), sorted(SHEETS))
        for sheet in SHEETS.values():
            self.assertGreaterEqual(len(patterns(sheet)), 2, sheet)

    def test_the_commands_fetch_every_model_the_layout_places(self):
        for course, sheet in SHEETS.items():
            found = patterns(sheet)
            models = placed(self.courses[course])
            self.assertGreater(len(models), 20, course)
            missing = [m for m in models if not any(p.search(m) for p in found)]
            self.assertEqual(missing, [], f"{sheet}: its extraction commands leave out models its layout places")

    def test_the_commands_fetch_every_file_the_sources_list_names(self):
        for course, sheet in SHEETS.items():
            found = patterns(sheet)
            lines = (TRACKS / f"{course}-sources.txt").read_text("utf-8").splitlines()
            used = [line.split()[-1] for line in lines if "w3mod:" in line and not line.startswith("#")]
            self.assertGreater(len(used), 40, course)
            missing = [name for name in used if not any(p.search(name) for p in found)]
            self.assertEqual(missing, [], f"{sheet}: its extraction commands leave out files its pictures use")

    def test_a_layout_s_ground_tiles_and_replaceable_textures_are_fetched(self):
        # The zone runs' (built with this test): every terrain tile and replaceable texture their painting
        # data names, the whole zone's or one tree's own.
        for zone in ZONES:
            found = patterns(SHEETS[zone])
            d = self.courses[zone]
            names = set(d.get("replaceables", {}).values())

            def walk(value):
                if isinstance(value, str) and value.startswith("war3.w3mod:") and value.endswith(".dds"):
                    names.add(value)
                elif isinstance(value, dict):
                    for inner in value.values():
                        walk(inner)
                elif isinstance(value, (list, tuple)):
                    for inner in value:
                        walk(inner)
            for key in ("ground", "cliffs", "course", "water", "survey_roads", "woods", "landmarks", "lamps", "burrow",
                        "burrows", "causeways", "below"):
                walk(d.get(key))
            self.assertGreater(len(names), 15, zone)
            missing = sorted(n for n in names if not any(p.search(n) for p in found))
            self.assertEqual(missing, [], zone)


if __name__ == "__main__":
    unittest.main()
