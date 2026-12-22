"""Zone runs: sprints along a whole zone's own road (build_zone_tracks.py).

A zone run is a sprint as Alterac Valley's (battleground_sprint.py: an open
Circuit.lua course run once, its street the karts' full grip, slower ground
beyond it), on a zone of the continent instead of a battleground:

- the world is the zone at ONE unit to the yard (a battleground's is three),
  so a road a zone long fits the pictures a course may have; the survey
  (scripts/wow_map_survey.py --scale 1 --wide-relief) says so, and the
  generator and the painter take the scale from it;
- the road is still a kart's road (52 units either side of its middle) and
  the scenery still stands as tall as on any course: the zone is drawn as a
  map the karts drive over, its brooks widened to be seen and its landmarks
  at their places beside the road;
- the drivable ground keeps to a corridor either side of the road
  (`maps.corridor`): a forest has no walls of its own, so beyond the
  corridor the undergrowth is drawn too thick to drive and the ground is
  shut; water deeper than `maps.water` yards is no ground either.

World units, bottom-left origin, one texel per unit in the pictures.
"""
import json
from math import atan2, sqrt
from pathlib import Path

from city_layouts import catmull_rom, prop, straighten

TA = "war3.w3mod:terrainart/"
D3 = "war3.w3mod:doodads/"
B3 = "war3.w3mod:buildings/"
FEL, ASH, LW = TA + "felwood/", TA + "ashenvale/", TA + "lordaeronwinter/"

ZONES = []


def _open_arc(line, x, y):
    """Arc length along the open `line` where it passes nearest (x, y)."""
    best, at, total = None, 0.0, 0.0
    for i in range(1, len(line)):
        (ax, ay), (bx, by) = line[i - 1], line[i]
        dx, dy = bx - ax, by - ay
        length = sqrt(dx * dx + dy * dy)
        t = 0.0 if length == 0 else max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / (length * length)))
        d = (ax + dx * t - x) ** 2 + (ay + dy * t - y) ** 2
        if best is None or d < best:
            best, at = d, total + length * t
        total += length
    return round(at, 1)


def _line(route, bridges, approach):
    """The route's control points as a centerline, straight across each
    bridge and its approaches."""
    line = catmull_rom(route, closed=False, step=16.0)
    for _name, a, b in bridges:
        at = (_open_arc(line, *a) + _open_arc(line, *b)) / 2
        length = sqrt((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2)
        line = straighten(line, at, length + 2 * approach)
    return line


class _Reach:
    """Distance from a point to a centerline, by a bucket grid."""

    def __init__(self, line, bucket=256):
        self.line, self.bucket, self.cells = line, bucket, {}
        for k in range(1, len(line)):
            (ax, ay), (bx, by) = line[k - 1], line[k]
            for j in range(int(min(ay, by) // bucket) - 2, int(max(ay, by) // bucket) + 3):
                for i in range(int(min(ax, bx) // bucket) - 2, int(max(ax, bx) // bucket) + 3):
                    self.cells.setdefault((i, j), []).append(k)

    def distance(self, x, y):
        """To the line, or 1e9 more than two buckets from it."""
        best = None
        for k in self.cells.get((int(x // self.bucket), int(y // self.bucket)), ()):
            (ax, ay), (bx, by) = self.line[k - 1], self.line[k]
            dx, dy = bx - ax, by - ay
            length = dx * dx + dy * dy
            t = 0.0 if length == 0 else max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / length))
            d = (ax + dx * t - x) ** 2 + (ay + dy * t - y) ** 2
            if best is None or d < best:
                best = d
        return sqrt(best) if best is not None else 1e9


# ---------------------------------------------------------------------------
# Felwood: from the Ashenvale border to Timbermaw Hold.
#
# The owner (2026-12-21): "Alright, lets make some maps. Start with Felwood.
# Bottom to top." The zone's one road, south to north: in from Ashenvale's
# Nightsong Woods, past Morlos'Aran and the Emerald Sanctuary, over the
# stream below the Ruins of Constellas, north under Jaedenar, over the
# Bloodvenom River at its falls, round Shatter Scar Vale, east through
# Jadefire Run and Irontree Woods, and up to Timbermaw Hold's gate.
#
# Measured from the owner's WoW Forever client (felwood_survey.json: the
# Kalimdor map's tiles 31-37 x 17-26, build 1.60.1.71542): a placement at
# (px, pz) yards stands at X = px - 17394, Y = 14034 - pz, over 2048 x 4096
# units. The route is the client's road (its felwoodroad texture) traced over
# the survey by least cost from the world's south edge to the hold, evened,
# and cut into control points a hundred units apart.
FW_SIZE = (2048, 4096)
FW_ORIGIN = (17394.0, 14034.0)
FW_ROUTE = [
    # In from Ashenvale (Nightsong Woods), north past Morlos'Aran.
    (1449, 31), (1407, 122), (1330, 187), (1247, 238), (1197, 322), (1190, 422), (1189, 522), (1172, 622),
    (1142, 714),
    # West past the Emerald Sanctuary, Deadwood Village to the south.
    (1073, 788), (994, 846), (902, 883), (802, 885), (748, 958), (703, 1048), (633, 1122),
    # Over the stream, north below the Ruins of Constellas.
    (565, 1194), (524, 1282), (523, 1382), (522, 1482), (492, 1578), (453, 1666),
    # Under Jaedenar.
    (420, 1762), (415, 1862), (420, 1962), (423, 2058),
    # Over the Bloodvenom River at its falls, round Shatter Scar Vale.
    (404, 2157), (389, 2254), (345, 2342), (289, 2422), (261, 2518), (261, 2618), (310, 2706), (333, 2802),
    (357, 2902), (382, 2998), (389, 3098),
    # East through Jadefire Run and Irontree Woods.
    (427, 3180), (522, 3211), (618, 3237), (681, 3310), (729, 3398), (790, 3474), (870, 3537), (958, 3578),
    (1058, 3589), (1154, 3610), (1246, 3569), (1338, 3524), (1422, 3481),
    # Past Felpaw Village, north to Timbermaw Hold.
    (1522, 3489), (1618, 3514), (1717, 3524), (1755, 3606), (1754, 3706), (1784, 3793),
]
# The two bridges (the client's darkshorebridge01 at each): the deck from
# bank to bank, straight, walled at FW_BRIDGE_RADIUS and FW_APPROACH beyond.
# The brooks under them are a few yards wide: drawn wider (`water.grow`).
FW_BRIDGE_RADIUS = 42
FW_APPROACH = 24
FW_BRIDGES = [("Constellas bridge", (560, 1202), (526, 1274)),
              ("Bloodvenom bridge", (399, 2199), (380, 2276))]
# The karts' full grip, as Alterac Valley's: the road and three kart
# lengths beyond its edge. The ground is drivable (slow) out to the
# corridor's edge; beyond it the undergrowth shuts it.
FW_ROAD_HALF = 52
FW_MARGIN = 93
FW_GRIP = FW_ROAD_HALF + FW_MARGIN
FW_CORRIDOR = 300

FELWOOD_LINE = _line(FW_ROUTE, FW_BRIDGES, FW_APPROACH)
_FW_REACH = _Reach(FELWOOD_LINE)


# The gates, in the course's order, each a straight cut across the corridor
# near a place (battleground_sprint.sprint_gates): ("y", Y) crossed
# northwards, ("x", X) westwards, ("x+", X) eastwards. The last is the finish.
FW_GATES = [
    ("Emerald Sanctuary", "x", 900),
    ("Ruins of Constellas", "y", 1400),
    ("Jaedenar", "y", 1820),
    ("Bloodvenom Falls", "y", 2330),
    ("Shatter Scar Vale", "y", 2700),
    ("Jadefire Run", "x+", 560),
    ("Irontree Woods", "x+", 1150),
    ("Timbermaw Hold", "y", 3733),
]
# The grid: on the road in Nightsong Woods, a quarter of a thousand units in,
# heading up the road (north-west).
_FW_START = min(FELWOOD_LINE, key=lambda p: (p[0] - 1287) ** 2 + (p[1] - 211) ** 2)
_k = FELWOOD_LINE.index(_FW_START)
FW_SPAWN = _FW_START + (round(atan2(FELWOOD_LINE[_k + 1][1] - FELWOOD_LINE[_k - 1][1],
                                    FELWOOD_LINE[_k + 1][0] - FELWOOD_LINE[_k - 1][0]), 6),)

FELWOOD = {
    "id": "felwood",
    "name": "Felwood",
    "version": 1,
    "kind": "sprint",
    "size": FW_SIZE,
    "laps": 1,
    "centerline": FELWOOD_LINE,
    "branches": [],
    "plazas": [],
    "narrows": [{"name": name, "from": round(_open_arc(FELWOOD_LINE, *a) - FW_APPROACH, 1),
                 "to": round(_open_arc(FELWOOD_LINE, *b) + FW_APPROACH, 1), "wall_radius": FW_BRIDGE_RADIUS}
                for name, a, b in FW_BRIDGES],
    "gate_cuts": FW_GATES,
    "spawn": FW_SPAWN,
    "solids": [],
    "full_speed_to_walls": True,
    "road_radius": FW_GRIP, "wall_radius": FW_GRIP,
    "survey": "felwood_survey.json",
}

# The ground a kart may stand on (battleground_sprint.sprint_maps): shut
# where it is steeper than `steep` yards a yard (the survey's terrain evened
# `smooth` times), under water `water` yards deep, on a landmark's or a
# rock's plan or a tree's trunk, and beyond the `corridor`; the street's
# grip is always open. No ice.
FELWOOD["maps"] = {"cell": 8, "steep": 1.1, "smooth": 2, "trunk": 7, "corridor": FW_CORRIDOR, "water": 1.5}
ZONES.append(FELWOOD)

# ---------------------------------------------------------------------------
# Felwood's painting (battleground_paint.build_sprint).
#
# The ground is the zone's own, each of the client's textures as a Warcraft
# III tile: Felwood's sick earth as Felwood's grass turned olive, its orange
# ferns as its leaves, its corrupted roots as its vines, its slime as its
# poison; Ashenvale's and Darkshore's forest (south and west) as Ashenvale's
# tiles; Hyjal's slopes (east) as Ashenvale's rock and grass; Winterspring's
# snow (north-east) as Lordaeron's winter; the burnt ground of Shatter Scar
# Vale as Felwood's rough dirt darkened.
_ROCK = (1.5, 1.4, 1.28, 0.4)
_BURNT = (0.85, 0.78, 0.74, 0.25)
FW_GROUND = {
    "felwooddirt_s": {"tile": FEL + "felwood_grass.dds", "shade": (1.72, 1.42, 0.7, 0.6)},
    "felwoodfernsorange2alpha_s": {"tile": FEL + "felwood_leaves.dds", "shade": (2.1, 1.35, 0.6, 0.5)},
    "felwoodrootscorrupt_s": {"tile": FEL + "felwood_vines.dds", "shade": (1.5, 1.55, 0.8, 0.6)},
    "felwoodroots_s": {"tile": FEL + "felwood_vines.dds", "shade": (1.45, 1.3, 0.8, 0.5)},
    "felwoodroad_s": {"tile": FEL + "felwood_dirt.dds", "shade": (2.3, 2.0, 1.5, 0.3), "boost": 1.6},
    "greenslime_s": {"tile": FEL + "felwood_poison.dds", "shade": (0.9, 1.05, 0.7, 0.9)},
    "duskwoodrockbase_s": {"tile": FEL + "felwood_rock.dds", "shade": _ROCK},
    "darkshorerock_s": {"tile": FEL + "felwood_rock.dds", "shade": _ROCK},
    "alteracrockbase_s": {"tile": FEL + "felwood_rock.dds", "shade": _ROCK},
    "kalidarrock_s": {"tile": FEL + "felwood_rock.dds", "shade": (1.4, 1.42, 1.3, 0.45)},
    "ironforgerock08brown_s": {"tile": FEL + "felwood_rock.dds", "shade": _ROCK},
    "winterspringrock_s": {"tile": FEL + "felwood_rock.dds", "shade": (1.5, 1.52, 1.6, 0.3)},
    "hyjaldirtrock_s": {"tile": ASH + "ashen_dirtrough.dds", "shade": (1.0, 0.98, 0.9, 0.6)},
    "hyjalrocksmooth_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.92, 0.92, 0.9, 0.45)},
    "hyjalrocka_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.88, 0.88, 0.86, 0.4)},
    "hyjalrockc_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.88, 0.88, 0.86, 0.4)},
    "hyjalrockf_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.84, 0.84, 0.84, 0.4)},
    "hyjalrockcracked_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.8, 0.8, 0.8, 0.35)},
    "hyjalgrassa_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.95, 1.0, 0.85, 0.8)},
    "hyjalgrassbase_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.95, 1.0, 0.85, 0.8)},
    "kalidarferns_s": {"tile": ASH + "ashen_grasslumpy.dds", "shade": (0.92, 1.0, 0.9, 0.85)},
    "kalidarleaf_s": {"tile": ASH + "ashen_leaves.dds", "shade": (1.0, 1.0, 0.9, 0.85)},
    "kalidarroots_s": {"tile": ASH + "ashen_vines.dds", "shade": (0.95, 1.0, 0.9, 0.8)},
    "kalidarroad_s": {"tile": ASH + "ashen_dirt.dds", "shade": (1.25, 1.15, 0.95, 0.5), "boost": 1.6},
    "darkshoredirt_s": {"tile": ASH + "ashen_dirt.dds", "shade": (0.9, 0.9, 0.88, 0.5)},
    "darkshoregrass_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.8, 0.9, 0.86, 0.6)},
    "darkshoregrassleaf_s": {"tile": ASH + "ashen_leaves.dds", "shade": (0.84, 0.9, 0.86, 0.6)},
    "darkshoremossgrass_s": {"tile": ASH + "ashen_grasslumpy.dds", "shade": (0.8, 0.92, 0.84, 0.6)},
    "ashzaradirt_s": {"tile": ASH + "ashen_dirt.dds", "shade": (1.0, 0.96, 0.9, 0.6)},
    "ashzaragrass_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.95, 1.0, 0.85, 0.8)},
    "alphawestfallleaf_s": {"tile": ASH + "ashen_leaves.dds", "shade": (1.0, 0.98, 0.86, 0.7)},
    "alphahyjalroad_s": {"tile": ASH + "ashen_dirt.dds", "shade": (1.3, 1.2, 1.0, 0.5)},
    "ironforgesnow01solid_s": {"tile": LW + "lordw_snow.dds", "shade": (0.98, 1.0, 1.04, 0.22)},
    "winterspringsnowripple_s": {"tile": LW + "lordw_snow.dds", "shade": (0.95, 0.98, 1.04, 0.3)},
    "winterspringrocksnow_s": {"tile": LW + "lordw_snow.dds", "shade": (0.9, 0.93, 1.0, 0.3)},
    "ironforgesnow05scrapebrown_s": {"tile": LW + "lordw_rock.dds", "shade": (0.9, 0.9, 0.96, 0.35)},
    "winterspringdirt_s": {"tile": LW + "lordw_dirt.dds", "shade": (1.08, 0.98, 0.9, 0.45)},
    "burningsteppsash01_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _BURNT},
    "burningsteppsrock01_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _BURNT},
    "burningsteppsrock02_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _BURNT},
    "cooledlavac_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (0.7, 0.62, 0.6, 0.2)},
    "li_volcanicrocka_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (0.7, 0.62, 0.6, 0.2)},
    "hf_sootb_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (0.6, 0.56, 0.56, 0.2)},
    "blastedlandsblack_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (0.5, 0.48, 0.48, 0.2)},
    "black_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (0.36, 0.36, 0.38, 0.2)},
}
# A tile's plain variations (its first column of whole cells: no stones, no
# tufts), for the street.
_PLAIN = (16, 20, 24, 28)

FELWOOD.update({
    "folder": "Felwood", "builder": "build_zone_tracks.py",
    "lean": 0.6, "team": (0.5, 0.5, 0.52), "supersample": 3,
    # Warcraft III's Ashenvale trees take their bark and leaves from
    # replaceable texture 31 or 32 (here Felwood's own), Northrend's from 34.
    "replaceables": {31: "war3.w3mod:replaceabletextures/ashenvaletree/felwoodtree.dds",
                     32: "war3.w3mod:replaceabletextures/ashenvaletree/felwoodtree.dds",
                     34: "war3.w3mod:replaceabletextures/northrendtree/northtree.dds"},
    "ground": FW_GROUND,
    "relief": {"light": (-0.5, 0.6, 0.62), "exaggerate": 1.3, "ambient": 0.5, "smooth": 2, "height_tint": 0.1,
               "occlusion": {"step": 4, "reach": 96, "strength": 0.45}},
    "cliffs": {"from": 0.95, "full": 1.6, "smooth": 1, "strata": 0.55, "light": (-0.6, 0.8, 0.95),
               "face": (FEL + "felwood_cliff0.dds", (0, 0, 192, 63), (1.55, 1.45, 1.25, 0.4)),
               "flatten": 0.3, "dark": 0.34, "bright": 0.9, "brink": (150, 158, 96), "lip": 0.5, "foot": 0.45,
               "shadow": (16, 0.42)},
    # The street: a pale dirt road down its middle, trodden earth out to the
    # grip's edge, both in their tiles' plain variations, the relief's light
    # on them evened (`flatten` of 256: the valley's sides are steep under
    # it). A bridge: a deck of planks (a dirt tile browned, a joint every 8
    # units), wooden rails, and the brook it spans drawn from bank to bank
    # the corridor wide (`river`: how far inside the shut band its banks lie,
    # their shallows, how far they wander and how its ends thin out;
    # battleground_sprint shuts the band to karts).
    # `thicket`: beyond the corridor the ground goes under dark undergrowth
    # (a tile, how dark, over how many units), ragged.
    "course": {
        "road": {"tile": FEL + "felwood_dirt.dds", "shade": (2.45, 2.1, 1.55, 0.3), "variations": _PLAIN},
        "packed": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.75, 1.5, 0.95, 0.45), "variations": _PLAIN},
        "deck": {"tile": FEL + "felwood_dirt.dds", "shade": (2.2, 1.55, 0.95, 0.45), "variations": _PLAIN,
                 "planks": (8, 172)},
        "bridge": {"half": 50, "parapet": 6, "post": 32, "height": 8, "post_height": 13, "shadow": (18, 0.6),
                   "wing": FW_CORRIDOR + 28, "wing_height": 6, "depth": (12, 60),
                   "river": {"inset": 14, "bank": 12, "wobble": 5, "fade": 44}},
        "thicket": {"tile": FEL + "felwood_vines.dds", "shade": (0.62, 0.7, 0.46, 0.7), "from": FW_CORRIDOR - 8,
                    "over": 36, "strength": 0.86},
        "road_half": FW_ROAD_HALF, "grip": FW_GRIP, "rut": (24, 3), "flatten": 216,
    },
    "wall_styles": {"bridge": ((96, 70, 44), (150, 112, 70), (52, 36, 24))},
    "street_reach": 24, "street_far": FW_CORRIDOR + 80,
    "decks": [(a, b) for _name, a, b in FW_BRIDGES],
    "wall": {"thickness": 4},
    "tiles": [(0, 2048), (2048, 2048)],
    # The track screen's picture: the whole zone, bottom to top (256 x 512).
    "preview": "whole",
    "water": {"shallow": (62, 104, 66), "deep": (30, 66, 52), "bank": (104, 128, 78), "shore": 0.3,
              "full": 6.0, "rim": 0.7, "smooth": 3, "grow": (4, 1.0)},
    "survey_roads": {"plane": "felwoodroad_s", "smooth": 2, "threshold": 0.36, "ragged": 0.05, "least": 40},
})

# ---------------------------------------------------------------------------
# Felwood's scenery: its places by hand, as the Warcraft III buildings that
# stand for them, at the client's spots or, where that is on the street,
# beside it; and the survey's trees, mushrooms, bushes, rocks and ruins,
# thinned (the zone is drawn at a third of a battleground's scale and its
# scenery at the full one). A landmark's and a rock's plan and a tree's
# trunk stand in the karts' way; mushrooms and bushes do not.

NE, DEMON, OTHERB = B3 + "nightelf/", B3 + "demon/", B3 + "other/"
FELD = D3 + "felwood/"


def _fw(model, x, y, scale, yaw=270, sequence="Stand", name=None, **kw):
    item = prop(model, x, y, yaw=yaw, scale=scale, sequence=sequence, name=name, **kw)
    item["blocks_karts"] = "plan"
    item["building"] = True
    return item


FW_PROPS = [
    # The tunnel in the hillside west of the road in.
    _fw(D3 + "dungeon/terrain/cavegate/cavegate.mdx", 1028, 192, 0.4, yaw=0, name="nightsong_tunnel"),
    # The Emerald Sanctuary: the Cenarion Circle's camp north of the road.
    _fw(NE + "bearden/bearden.mdx", 1000, 1052, 0.4, yaw=270, name="emerald_sanctuary"),
    _fw(OTHERB + "taurentent/taurentent.mdx", 930, 1070, 0.34, yaw=270, name="emerald_sanctuary_tepee"),
    _fw(NE + "moonwell/moonwell.mdx", 1066, 1010, 0.36, name="emerald_sanctuary_well"),
    # Deadwood Village: the furbolgs' huts south of the road.
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 890, 668, 0.4, yaw=270, name="deadwood_hut"),
    _fw(OTHERB + "furbolghut2/furbolghut2.mdx", 800, 690, 0.38, yaw=315, name="deadwood_hut_2"),
    # Jaedenar: the Shadow Council's hold west of the road.
    _fw(DEMON + "demongate/demongate.mdx", 200, 1826, 0.26, yaw=315, name="shadow_hold"),
    _fw(DEMON + "corruptedancientofwar/corruptedancientofwar.mdx", 110, 1890, 0.42, yaw=315, name="jaedenar_ancient"),
    _fw(DEMON + "corruptedmoonwell/corruptedmoonwell.mdx", 64, 1806, 0.36, name="jaedenar_well"),
    _fw(DEMON + "corruptedancientprotector/corruptedancientprotector.mdx", 196, 1990, 0.4, yaw=315,
        name="jaedenar_protector"),
    # Bloodvenom Post, on the far bank.
    _fw(OTHERB + "taurentent/taurentent.mdx", 44, 2066, 0.34, yaw=315, name="bloodvenom_post"),
    _fw(B3 + "orc/taurentotem/taurentotem.mdx", 92, 2110, 0.34, name="bloodvenom_post_totem"),
    # Irontree Woods: the cavern's mouth and the corrupted tree.
    _fw(D3 + "dungeon/terrain/cavegate2/cavegate2.mdx", 1237, 3372, 0.4, yaw=90, name="irontree_cavern"),
    _fw(DEMON + "corruptedtreeoflife/corruptedtreeoflife.mdx", 900, 3330, 0.44, yaw=315, name="irontree"),
    # Talonbranch Glade, south of the road's last stretch.
    _fw(NE + "ancientofwind/ancientofwind.mdx", 1566, 3270, 0.4, yaw=315, name="talonbranch_glade"),
    _fw(NE + "moonwell/moonwell.mdx", 1640, 3300, 0.36, name="talonbranch_well"),
    # Felpaw Village, north of it.
    _fw(OTHERB + "furbolghut2/furbolghut2.mdx", 1560, 3700, 0.38, yaw=270, name="felpaw_hut"),
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 1478, 3684, 0.36, yaw=225, name="felpaw_hut_2"),
    # Timbermaw Hold: the tunnel's mouth beyond the finish.
    _fw(D3 + "dungeon/terrain/cavegate/cavegate.mdx", 1793, 3896, 0.5, yaw=270, name="timbermaw_hold"),
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 1960, 3760, 0.36, yaw=225, name="timbermaw_hut"),
]

FEL_TREES = [D3 + "terrain/ashentree/ashentree%d.mdx" % n for n in range(10)]
SNOW_TREES = [D3 + "terrain/northrendtree/northrendtree%d.mdx" % n for n in range(10)]
FEL_SHROOMS = [FELD + "plants/felwoodshrooms/felwoodshrooms%d.mdx" % n for n in range(4)]
FEL_BUSHES = [FELD + "plants/felwoodbush/felwoodbush%d.mdx" % n for n in (0, 1)]
FEL_THORNS = [FELD + "plants/felwood_thorns/felwood_thorns%d.mdx" % n for n in range(7)]
FEL_ROCKS = [FELD + "rocks/felwoodrock/felwoodrock%d.mdx" % n for n in range(10)]
FEL_RUINS = [FELD + "structures/felwoodbrokencolumn/felwoodbrokencolumn0.mdx",
             FELD + "structures/felwoodbrokencolumn/felwoodbrokencolumn1.mdx",
             FELD + "structures/felwoodrubble/felwoodrubble0.mdx",
             FELD + "structures/felwoodrubble/felwoodrubble1.mdx",
             FELD + "structures/felwoodrubble/felwoodrubble2.mdx",
             FELD + "structures/felwoodruinsblocks/felwoodruinsblocks.mdx"]
FEL_STUMPS = [FELD + "props/felwoodhollowstump/felwoodhollowstump.mdx",
              FELD + "props/felwoodlogangled/felwoodlogangled.mdx",
              FELD + "props/felwoodlogstraight/felwoodlogstraight.mdx"]
_GREEN = {"tint": (0.72, 1.12, 0.72)}          # Ashenvale's, Darkshore's and Hyjal's trees: Felwood's bark, greener
_SICK = {"tint": (1.22, 1.06, 0.58)}           # Felwood's own: its teal leaves gone a sick yellow-green
# (the client's model names starting so, the Warcraft III models that stand
# for them, sizes (small, medium, large), round (turned at random), options,
# what stands in the karts' way, how many in a thousand are kept).
FW_KINDS = [
    (("felwoodtree", "burntstonetree"), FEL_TREES, (0.22, 0.27, 0.32), True, dict(_SICK, alpha_shadow=True),
     "trunk", 520),
    (("darkshoretree", "kalidartree", "hyjaltree", "ashenvaletree", "ashenvalecuttree"), FEL_TREES,
     (0.22, 0.27, 0.32), True, dict(_GREEN, alpha_shadow=True), "trunk", 460),
    (("ironforgesnowtree", "winterspringtree", "wintertree"), SNOW_TREES, (0.22, 0.28, 0.34), True,
     {"alpha_shadow": True}, "trunk", 600),
    (("felwoodmushroom", "elwynnmushroom"), FEL_SHROOMS, (0.34, 0.44, 0.56), True, {}, None, 230),
    (("felwoodbush", "darkshorebush", "kalidarbush", "dustwallowshrub", "arathiplant"), FEL_BUSHES,
     (0.24, 0.3, 0.36), True, {}, None, 240),
    (("felwoodroots", "kalidarroots"), FEL_THORNS, (0.24, 0.3, 0.36), True, {}, None, 200),
    (("elwynncliffrock", "darkshorerock", "burningsteppesboulders", "th_wmo_rock"), FEL_ROCKS, (0.26, 0.32, 0.38),
     True, {}, "plan", 700),
    (("azrclassicalelfruin", "nightelfruins", "darkshoreruinpillar", "wallpostruined", "wallpieceruin",
      "snowclassicalelfruin"), FEL_RUINS, (0.3, 0.36, 0.42), True, {}, "plan", 1000),
    (("felwoodtreesub", "felwoodstump", "darkshorestump", "darkshorefallentree"), FEL_STUMPS, (0.22, 0.26, 0.3),
     True, {}, None, 500),
]
# Scenery that stands in the karts' way keeps this far from the course's
# middle (beyond the karts' full grip); the rest, clear of the road itself.
FW_CLEAR = FW_GRIP + 34


def _fw_dressing():
    """The survey's placements as scenery: each as its kind's model
    (FW_KINDS), thinned by its place, away from the street. The build
    leaves out any drawn over the street or standing in the client's water
    (battleground_sprint.sprint_props)."""
    from paintkit import hash2
    survey = json.loads(Path(__file__).with_name(FELWOOD["survey"]).read_text(encoding="utf-8"))
    out = []
    for kind, model, x, y, height, yaw, scale in survey["placements"]:
        xi, yi = int(round(x)), int(round(y))
        if not (24 <= xi < FW_SIZE[0] - 24 and 24 <= yi < FW_SIZE[1] - 24):
            continue
        found = next((k for k in FW_KINDS if model.startswith(k[0])), None)
        if found is None:
            continue
        _, models, sizes, round_, options, blocks, keep = found
        if hash2(xi, yi, 41) % 1000 >= keep:
            continue
        if _FW_REACH.distance(xi, yi) < (FW_CLEAR if blocks else FW_GRIP + 12):
            continue
        path = models[hash2(xi, yi, 31) % len(models)]
        size = sizes[0] if scale < 0.85 else (sizes[1] if scale <= 1.25 else sizes[2])
        turn = hash2(xi, yi, 37) % 4 * 90 if round_ else int(round(yaw / 45)) % 8 * 45
        item = prop(path, xi, yi, yaw=turn, scale=size, name=model, **options)
        if blocks:
            item["blocks_karts"] = blocks
        out.append(item)
    return out


def _fw_thicket():
    """The corridor's edge made plain: a ragged row of trees just beyond it
    on both sides of the road, every third centerline point, where that is
    not nearer another stretch of the road."""
    from paintkit import hash2
    out = []
    for i in range(2, len(FELWOOD_LINE) - 1, 3):
        (ax, ay), (bx, by) = FELWOOD_LINE[i - 1], FELWOOD_LINE[i + 1]
        length = sqrt((bx - ax) ** 2 + (by - ay) ** 2) or 1.0
        nx, ny = -(by - ay) / length, (bx - ax) / length
        cx, cy = FELWOOD_LINE[i]
        for side in (1, -1):
            jitter = hash2(i, side + 5, 53) % 40
            along = hash2(i, side + 5, 59) % 24 - 12
            x = int(round(cx + side * nx * (FW_CORRIDOR + 22 + jitter) + along * (bx - ax) / length))
            y = int(round(cy + side * ny * (FW_CORRIDOR + 22 + jitter) + along * (by - ay) / length))
            if not (40 <= x < FW_SIZE[0] - 40 and 40 <= y < FW_SIZE[1] - 40):
                continue
            if _FW_REACH.distance(x, y) < FW_CORRIDOR + 12:
                continue
            path = FEL_TREES[hash2(x, y, 31) % len(FEL_TREES)]
            out.append(prop(path, x, y, yaw=hash2(x, y, 37) % 4 * 90, scale=(0.27, 0.32, 0.36)[hash2(x, y, 43) % 3],
                            name="thicket_tree", alpha_shadow=True, **_SICK))
    return out


FELWOOD["props"] = FW_PROPS + _fw_dressing() + _fw_thicket()
