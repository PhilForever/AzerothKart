"""Zone runs: sprints along a whole zone's own road (build_zone_tracks.py).

A zone run is a sprint as Alterac Valley's (battleground_sprint.py: an open
Circuit.lua course run once, its street the karts' full grip, slower ground
beyond it), on a zone of the continent instead of a battleground:

- the world is the zone at three units to the yard, as the battlegrounds: a
  road a zone long is a long road (the survey, scripts/wow_map_survey.py
  --scale 3 --grid 8 --wide-relief, says so, and the generator and the
  painter take the scale from it). The wire carries places up to 11,663
  units (LiveProtocol.lua, Telemetry.lua), which bounds the world;
- no picture holds such a world, and most of it is never on the screen: the
  karts keep to a corridor either side of the road (`maps.corridor`: beyond
  it the woods are too thick to drive) and the camera to the karts. Only
  what a camera can show is painted, in pictures of at most 1024 a side
  (zone_paint.cover);
- the woods stand up to the road: great trees along both its sides, those
  whose crowns reach over ground a kart can drive drawn above the karts
  (`woods.front`: the course's canopy), the rest in the pictures.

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
NE, DEMON, OTHERB = B3 + "nightelf/", B3 + "demon/", B3 + "other/"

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


def _spawn(line, x, y):
    """The grid: the centerline's point nearest (x, y), heading up the road."""
    start = min(line, key=lambda p: (p[0] - x) ** 2 + (p[1] - y) ** 2)
    k = line.index(start)
    return start + (round(atan2(line[k + 1][1] - line[k - 1][1], line[k + 1][0] - line[k - 1][0]), 6),)


def _beside(line, x, y, lane):
    """The place `lane` units from the `line`'s middle, straight out from its
    point nearest (x, y) on (x, y)'s own side (a place too far from the road
    to be seen from it, brought beside it), and the way out."""
    best = None
    for k in range(1, len(line)):
        (ax, ay), (bx, by) = line[k - 1], line[k]
        dx, dy = bx - ax, by - ay
        length = dx * dx + dy * dy
        t = 0.0 if length == 0 else max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / length))
        px, py = ax + dx * t, ay + dy * t
        d = (px - x) ** 2 + (py - y) ** 2
        if best is None or d < best[0]:
            best = (d, px, py)
    d, px, py = best
    d = sqrt(d) or 1.0
    ux, uy = (x - px) / d, (y - py) / d
    return int(round(px + ux * lane)), int(round(py + uy * lane)), (round(ux, 4), round(uy, 4))


def _landmark(model, x, y, scale, yaw=270, sequence="Stand", name=None, glow=None, **kw):
    """A place's building: it stands where it is put, in the karts' way.
    `glow`: a pool of light round its foot (how far, its colour)."""
    item = prop(model, x, y, yaw=yaw, scale=scale, sequence=sequence, name=name, **kw)
    if glow:
        item["glow"] = glow
    item["blocks_karts"] = "plan"
    item["building"] = True
    return item


# ---------------------------------------------------------------------------
# Felwood: from the Ashenvale border to Timbermaw Hold.
#
# The owner (2026-12-21): "Alright, lets make some maps. Start with Felwood.
# Bottom to top." And of its first picture, the zone at one unit to the yard
# (2026-12-22): "Nah, felwood road should be long. Trees big. It's literally
# the deep dark woods and the road through is long". The zone's one road,
# south to north, as long as it is in the game: in from Ashenvale's
# Nightsong Woods, past Morlos'Aran and the Emerald Sanctuary, over the
# stream below the Ruins of Constellas, north under Jaedenar, over the
# Bloodvenom River at its falls, round Shatter Scar Vale, east through
# Jadefire Run and Irontree Woods, and up to Timbermaw Hold's gate.
#
# Measured from the owner's WoW Forever client (felwood_survey.json: the
# Kalimdor map's tiles 31-37 x 17-26, build 1.60.1.71542): a placement at
# (px, pz) yards stands at X = (px - 17544) * 3, Y = (13939 - pz) * 3, over
# 5248 x 11392 units. The route is the client's road (its felwoodroad
# texture) traced over the survey by least cost, evened, and cut into
# control points 160 units apart, its two sharpest corners rounded.
FW_SIZE = (5248, 11392)
FW_ORIGIN = (17544.0, 13939.0)
FW_ROUTE = [
    # In from Ashenvale (Nightsong Woods), north past Morlos'Aran.
    (3783, 67), (3677, 184), (3541, 268), (3402, 347), (3272, 440), (3170, 563), (3134, 717), (3125, 877),
    (3123, 1036), (3110, 1196), (3117, 1356), (3104, 1515), (3031, 1656), (3014, 1814), (2912, 1936), (2799, 2049),
    # West past the Emerald Sanctuary, Deadwood Village to the south.
    (2686, 2162), (2553, 2247), (2407, 2313), (2258, 2364), (2098, 2376), (1956, 2392), (1850, 2468), (1796, 2606),
    (1732, 2752), (1641, 2880), (1528, 2994), (1420, 3112), (1310, 3228),
    # Over the stream, north below the Ruins of Constellas.
    (1203, 3343), (1138, 3438), (1124, 3560), (1122, 3681), (1124, 3801), (1122, 3961), (1112, 4119), (1100, 4278),
    (1044, 4414), (959, 4550), (914, 4701),
    # Under Jaedenar.
    (863, 4850), (808, 5000), (800, 5159), (796, 5319), (796, 5478), (815, 5637), (828, 5796), (808, 5955),
    (782, 6114), (734, 6254),
    # Over the Bloodvenom River at its falls, round Shatter Scar Vale.
    (718, 6390), (708, 6530), (617, 6700), (516, 6825), (419, 6950), (374, 7106), (336, 7254), (322, 7414),
    (340, 7573), (410, 7709), (485, 7846), (529, 8002), (562, 8158), (602, 8310), (632, 8469), (672, 8622),
    (708, 8777), (724, 8930), (754, 9078), (838, 9200),
    # East through Jadefire Run and Irontree Woods.
    (950, 9282), (1080, 9336), (1223, 9372), (1369, 9414), (1493, 9502), (1583, 9635), (1642, 9778), (1735, 9909),
    (1830, 10039), (1939, 10155), (2059, 10258), (2192, 10345), (2332, 10421), (2483, 10460), (2642, 10476),
    (2796, 10504), (2946, 10541), (3102, 10522), (3244, 10449), (3386, 10376), (3525, 10306), (3659, 10219),
    (3800, 10170), (3959, 10166), (4116, 10183), (4273, 10210), (4421, 10253),
    # Past Felpaw Village, north to Timbermaw Hold.
    (4569, 10285), (4690, 10340), (4774, 10440), (4806, 10574), (4816, 10733), (4818, 10892), (4836, 11048),
]
# The two bridges (the client's darkshorebridge01 at each): the deck from
# bank to bank, straight, walled at FW_BRIDGE_RADIUS and FW_APPROACH beyond.
FW_BRIDGE_RADIUS = 42
FW_APPROACH = 24
FW_BRIDGES = [("Constellas bridge", (1196, 3351), (1140, 3424)),
              ("Bloodvenom bridge", (717, 6412), (711, 6508))]
# The road is a road's width (52 either side of its middle) and the karts
# hold their full grip two kart lengths beyond it; between the trunks beyond
# that the ground is slow, and past the corridor the woods shut it.
FW_ROAD_HALF = 52
FW_GRIP = FW_ROAD_HALF + 60
FW_CORRIDOR = 176

FELWOOD_LINE = _line(FW_ROUTE, FW_BRIDGES, FW_APPROACH)
# The gates, in the course's order, each a straight cut across the corridor
# near a place (battleground_sprint.sprint_gates): ("y", Y) crossed
# northwards, ("x", X) westwards, ("x+", X) eastwards. The last is the finish.
FW_GATES = [
    ("Emerald Sanctuary", "x", 2330),
    ("Ruins of Constellas", "y", 3960),
    ("Jaedenar", "y", 5240),
    ("Bloodvenom Falls", "y", 6640),
    ("Shatter Scar Vale", "y", 8080),
    ("Jadefire Run", "x+", 1150),
    ("Irontree Woods", "x+", 3010),
    ("Timbermaw Hold", "y", 10900),
]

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
    "spawn": _spawn(FELWOOD_LINE, 3541, 268),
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
FELWOOD["maps"] = {"cell": 8, "steep": 1.1, "smooth": 1, "trunk": 14, "corridor": FW_CORRIDOR, "water": 1.5}
ZONES.append(FELWOOD)

# ---------------------------------------------------------------------------
# Felwood's painting (zone_paint.py).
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
    "relief": {"light": (-0.5, 0.6, 0.62), "exaggerate": 1.3, "ambient": 0.5, "smooth": 1, "height_tint": 0.1,
               "occlusion": {"step": 4, "reach": 96, "strength": 0.45}},
    "cliffs": {"from": 0.95, "full": 1.6, "smooth": 1, "strata": 1.6, "light": (-0.6, 0.8, 0.95),
               "face": (FEL + "felwood_cliff0.dds", (0, 0, 192, 63), (1.55, 1.45, 1.25, 0.4)),
               "flatten": 0.3, "dark": 0.34, "bright": 0.9, "brink": (150, 158, 96), "lip": 0.5, "foot": 0.45,
               "shadow": (16, 0.42)},
    # The street: a dirt road down its middle in its tile's plain
    # variations, the relief's light on it evened (`flatten` of 256: the
    # valley's sides are steep under it), and the forest's own floor out to
    # the grip's edge. A bridge: a deck of planks (a dirt tile browned, a
    # joint every 8 units), wooden rails, and the brook it spans from bank to
    # bank the corridor wide (`river`: how far inside the shut band its banks
    # lie, how deep it is, over how much its ends run out; the band is shut
    # to karts, battleground_sprint.sprint_maps).
    # `thicket`: beyond the corridor the ground goes under dark undergrowth
    # (a tile, how dark, over how many units), ragged.
    "course": {
        "road": {"tile": FEL + "felwood_dirt.dds", "shade": (2.3, 1.96, 1.42, 0.35), "variations": _PLAIN},
        "packed": None,                           # the verge: the forest's own floor
        "deck": {"tile": FEL + "felwood_dirt.dds", "shade": (2.2, 1.55, 0.95, 0.45), "variations": _PLAIN,
                 "planks": (8, 172)},
        "bridge": {"half": 50, "parapet": 6, "post": 32, "height": 8, "post_height": 13, "shadow": (18, 0.6),
                   "wing": FW_CORRIDOR + 60, "wing_height": 6, "depth": (12, 60),
                   "river": {"inset": 14, "depth": 4.0, "fade": 70}},
        "thicket": {"tile": FEL + "felwood_vines.dds", "shade": (0.72, 0.8, 0.5, 0.7), "from": FW_GRIP + 18,
                    "over": 60, "strength": 0.8},
        "road_half": FW_ROAD_HALF, "grip": FW_GRIP, "rut": (24, 3), "flatten": 216,
    },
    "wall_styles": {"bridge": ((96, 70, 44), (150, 112, 70), (52, 36, 24))},
    "street_reach": 24, "street_far": FW_CORRIDOR + 80,
    "decks": [(a, b) for _name, a, b in FW_BRIDGES],
    "wall": {"thickness": 4},
    # The track screen's picture: a square of the world, half its size.
    "preview": (2560, 1024, 1024),
    "water": {"shallow": (62, 104, 66), "deep": (30, 66, 52), "bank": (104, 128, 78), "shore": 0.3,
              "full": 6.0, "rim": 0.7, "smooth": 1},
    # The woods' gloom (zone_paint.paint_gloom): the light on the ground by
    # how far from the road's middle it lies ((units, light of 1), ...),
    # and the flecks of sun that come through the crowns onto the road.
    "gloom": {"light": ((0, 1.0), (46, 0.96), (84, 0.66), (130, 0.44), (220, 0.34), (420, 0.26)),
              "flecks": (0.74, 1.1), "tone": (0.92, 1.0, 0.86), "water": 0.62},
    "post_glow": (110, (34, 84, 26)),
})

# ---------------------------------------------------------------------------
# Felwood's woods and its places.
#
# The trees are Warcraft III's: its Ashenvale canopy trees, the tallest it
# has, and its forest trees, with Felwood's bark and leaves, drawn as great
# trees (a crown some 230 units across; the road is 104 wide). Their leaves
# go from the texture's teal toward dark green, olive, a sick yellow-green
# and, here and there, rust.
_CROWN = D3 + "ashenvale/plants/ashencanopytree/ashencanopytree%d.mdx"
_FOREST = D3 + "terrain/ashentree/ashentree%d.mdx"
_LEAVES = {"deep": ((75, 260, 100, 0.12, 0.5, 0.95),), "olive": ((75, 260, 76, 0.12, 0.55, 1.05),),
           "sick": ((75, 260, 60, 0.12, 0.62, 1.15),), "rust": ((75, 260, 34, 0.12, 0.6, 1.1),)}


def _tree(model, yaw, scale, leaves):
    return prop(model, 0, 0, yaw=yaw, scale=scale, recolor=_LEAVES[leaves], alpha_shadow=True)


FW_TREES = [
    _tree(_CROWN % 0, 270, 0.7, "deep"), _tree(_CROWN % 0, 0, 0.7, "olive"), _tree(_CROWN % 0, 90, 0.7, "olive"),
    _tree(_CROWN % 0, 180, 0.68, "deep"), _tree(_CROWN % 1, 0, 0.74, "olive"), _tree(_CROWN % 1, 90, 0.74, "sick"),
    _tree(_CROWN % 1, 180, 0.74, "deep"), _tree(_CROWN % 1, 270, 0.72, "olive"), _tree(_CROWN % 2, 90, 0.7, "sick"),
    _tree(_CROWN % 2, 270, 0.7, "deep"), _tree(_CROWN % 2, 0, 0.7, "olive"), _tree(_CROWN % 2, 180, 0.7, "rust"),
    _tree(_FOREST % 0, 270, 0.98, "olive"), _tree(_FOREST % 0, 90, 0.96, "rust"), _tree(_FOREST % 7, 0, 1.06, "deep"),
    _tree(_FOREST % 7, 180, 1.06, "olive"),
]
FELD = D3 + "felwood/"


def _kind(paths, **kw):
    return [prop(path, 0, 0, **kw) for path in paths]


_SHROOMS = _kind([FELD + "plants/felwoodshrooms/felwoodshrooms%d.mdx" % n for n in range(4)])
_BUSHES = _kind([FELD + "plants/felwoodbush/felwoodbush%d.mdx" % n for n in (0, 1)], recolor=_LEAVES["deep"]) + \
    _kind([FELD + "plants/felwoodbush/felwoodbush%d.mdx" % n for n in (0, 1)], recolor=_LEAVES["olive"])
_THORNS = _kind([FELD + "plants/felwood_thorns/felwood_thorns%d.mdx" % n for n in range(7)], recolor=_LEAVES["olive"])
_ROCKS = _kind([FELD + "rocks/felwoodrock/felwoodrock%d.mdx" % n for n in range(10)])
_RUINS = _kind([FELD + "structures/felwoodbrokencolumn/felwoodbrokencolumn0.mdx",
                FELD + "structures/felwoodbrokencolumn/felwoodbrokencolumn1.mdx",
                FELD + "structures/felwoodrubble/felwoodrubble0.mdx",
                FELD + "structures/felwoodrubble/felwoodrubble1.mdx",
                FELD + "structures/felwoodrubble/felwoodrubble2.mdx",
                FELD + "structures/felwoodruinsblocks/felwoodruinsblocks.mdx"])
_STUMPS = _kind([FELD + "props/felwoodhollowstump/felwoodhollowstump.mdx",
                 FELD + "props/felwoodlogangled/felwoodlogangled.mdx",
                 FELD + "props/felwoodlogstraight/felwoodlogstraight.mdx"])
_CYAN = (58, (24, 92, 84))                    # a mushroom's glow: how far, its colour
FELWOOD["woods"] = {
    "trees": FW_TREES,
    # Down both sides of the road, one every so many units: its crown to
    # within `lane` units of the road's middle (a number between the two,
    # drawn for each), its foot `foot` units beyond the street's grip and
    # `apart` from the next; closer by `south` where it stands south of the
    # road, its crown's top toward it. `trunk`: how much stouter than the
    # model's the trunk is that is painted on the ground, under the crown the
    # game draws.
    "front": {"first": 60, "every": (112, 156), "lane": (58, 94), "foot": 24, "apart": 60, "trunk": 1.35,
              "south": 0.42},
    # Behind them: one to a square of `every` units.
    "fill": {"every": 118, "apart": 74, "steep": 1.7},
    "floor": [
        {"models": [dict(m, glow=_CYAN, shine=1.7) for m in _SHROOMS], "sizes": (0.7, 0.95, 1.25), "every": 64,
         "share": 150, "lanes": (124, 330)},
        {"models": _BUSHES, "sizes": (0.5, 0.65, 0.8), "every": 48, "share": 420, "lanes": (120, 420)},
        {"models": _THORNS, "sizes": (0.45, 0.6, 0.75), "every": 72, "share": 330, "lanes": (126, 420)},
        {"models": _STUMPS, "sizes": (0.5, 0.6), "every": 160, "share": 260, "lanes": (130, 400)},
    ],
    # The client's own rocks and ruins, at their places.
    "dressing": [
        {"names": ("elwynncliffrock", "darkshorerock", "burningsteppesboulders", "th_wmo_rock"), "models": _ROCKS,
         "sizes": (0.6, 0.75, 0.9), "blocks": "plan"},
        {"names": ("azrclassicalelfruin", "nightelfruins", "darkshoreruinpillar", "wallpostruined", "wallpieceruin"),
         "models": _RUINS, "sizes": (0.6, 0.72), "blocks": "plan"},
        {"names": ("felwoodmushroom", "elwynnmushroom"), "models": [dict(m, glow=_CYAN, shine=1.7) for m in _SHROOMS],
         "sizes": (0.8, 1.0)},
    ],
}


def _fw(model, x, y, scale, lane, **kw):
    """A place by its spot in the zone (yards from the first survey's
    corner), brought to `lane` units from the road's middle, or as much
    farther as it needs to stand clear of the street."""
    x, y, out = _beside(FELWOOD_LINE, (x - 150) * 3, (y - 95) * 3, lane)
    return dict(_landmark(model, x, y, scale, **kw), out=out)


_FEL_FIRE = (120, (40, 120, 30))
_FIRE = (120, (120, 74, 26))
_MOON = (110, (40, 80, 130))
FELWOOD["landmarks"] = [
    # The Emerald Sanctuary: the Cenarion Circle's camp north of the road.
    _fw(NE + "bearden/bearden.mdx", 1000, 1052, 0.55, 218, yaw=270, name="emerald_sanctuary"),
    _fw(NE + "moonwell/moonwell.mdx", 900, 1060, 0.5, 178, name="emerald_sanctuary_well", glow=_MOON),
    _fw(OTHERB + "taurentent/taurentent.mdx", 840, 1050, 0.48, 190, yaw=270, name="emerald_sanctuary_tepee",
        glow=_FIRE),
    # Deadwood Village: the furbolgs' huts south of the road.
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 700, 960, 0.5, 200, yaw=45, name="deadwood_hut", glow=_FIRE),
    _fw(OTHERB + "furbolghut2/furbolghut2.mdx", 640, 1060, 0.5, 196, yaw=45, name="deadwood_hut_2"),
    # Jaedenar: the Shadow Council's hold west of the road.
    _fw(DEMON + "demongate/demongate.mdx", 200, 1826, 0.36, 226, yaw=315, name="shadow_hold", glow=_FEL_FIRE),
    _fw(DEMON + "corruptedancientofwar/corruptedancientofwar.mdx", 110, 1910, 0.56, 214, yaw=315,
        name="jaedenar_ancient", glow=_FEL_FIRE),
    _fw(DEMON + "corruptedmoonwell/corruptedmoonwell.mdx", 64, 1980, 0.5, 178, name="jaedenar_well", glow=_FEL_FIRE),
    # Bloodvenom Post, on the near bank.
    _fw(OTHERB + "taurentent/taurentent.mdx", 44, 2110, 0.48, 192, yaw=0, name="bloodvenom_post", glow=_FIRE),
    _fw(B3 + "orc/taurentotem/taurentotem.mdx", 60, 2150, 0.5, 160, name="bloodvenom_post_totem"),
    # Irontree Woods: the corrupted tree and the cavern's mouth.
    _fw(DEMON + "corruptedtreeoflife/corruptedtreeoflife.mdx", 1000, 3700, 0.6, 236, yaw=270, name="irontree",
        glow=_FEL_FIRE),
    # Talonbranch Glade, south of the road's last stretch.
    _fw(NE + "ancientofwind/ancientofwind.mdx", 1500, 3270, 0.52, 330, yaw=315, name="talonbranch_glade"),
    _fw(NE + "moonwell/moonwell.mdx", 1420, 3380, 0.5, 236, name="talonbranch_well", glow=_MOON),
    # Felpaw Village, north of it.
    _fw(OTHERB + "furbolghut2/furbolghut2.mdx", 1560, 3700, 0.5, 178, yaw=270, name="felpaw_hut", glow=_FIRE),
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 1630, 3684, 0.48, 180, yaw=270, name="felpaw_hut_2"),
    # Timbermaw Hold: the tunnel's mouth beyond the finish.
    _landmark(D3 + "dungeon/terrain/cavegate/cavegate.mdx", 4836, 11190, 0.62, yaw=270, name="timbermaw_hold"),
    _fw(OTHERB + "furbolghut/furbolghut.mdx", 1900, 3640, 0.5, 196, yaw=225, name="timbermaw_hut", glow=_FIRE),
    _fw(OTHERB + "furbolghut2/furbolghut2.mdx", 1600, 3650, 0.5, 200, yaw=315, name="timbermaw_hut_2", glow=_FIRE),
]
