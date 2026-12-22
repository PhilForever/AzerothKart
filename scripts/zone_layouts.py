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

from city_layouts import catmull_rom, mesh_prop, prop, straighten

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


# ---------------------------------------------------------------------------
# Mount Hyjal: from the Darkwhisper tunnel to the raid's door.
#
# The owner (2026-12-21): "Maybe a Mt hyjal run juSt following the path?
# Ending at the raid entrance bottom>top"; and of Felwood (2026-12-22): "Trees
# big", the road through "long". The zone's one road from its way in to its
# end: out of the tunnel from Winterspring's Darkwhisper Gorge, west through
# the Tainted Foothills, north by the slime of the Felblood Scar and over its
# elven bridge, west under Malorne's Retreat, north through the ruins of
# Mourning's Rest, east round the Cradle of Tranquility and up its pass, east
# through Dae'gun, the Horde's old base, and round the Summit of Eternity
# under the World Tree to the door of the Hyjal Summit raid.
#
# Measured from the owner's WoW Forever client (hyjal_survey.json: the
# Kalimdor map's tiles 34-41 x 19-25, build 1.60.1.71542): a placement at
# (px, pz) yards stands at X = (px - 18488) * 3, Y = (12947 - pz) * 3, over
# 7680 x 4864 units. The route is the client's road (its alphahyjalroad
# texture; it paints none across the Felblood Scar and Mourning's Rest)
# traced over the survey by least cost, evened, its corners opened to a
# radius of 129 or more, and cut into control points some 120 units apart.
# Two of its turns swing wider than the client's: onto the elven bridge, and
# off the World Tree's. Its last stretch turns north, to face the raid's
# door as it is come to; the client's runs on east to it.
HY_SIZE = (7680, 4864)
HY_ORIGIN = (18488.0, 12947.0)
HY_ROUTE = [
    # Out of the Darkwhisper tunnel, west and down into the Tainted Foothills.
    (7566, 1330), (7466, 1394), (7362, 1451), (7259, 1511), (7151, 1558), (7039, 1598), (6922, 1605), (6808, 1573),
    (6704, 1522), (6618, 1440), (6564, 1335), (6489, 1243), (6382, 1197), (6264, 1186), (6152, 1151), (6076, 1060),
    (5975, 1002), (5872, 944), (5765, 897), (5647, 893), (5528, 900), (5415, 931), (5313, 991), (5196, 1003),
    (5088, 957), (4993, 886), (4906, 806), (4796, 763),
    # Over the gully, west along the south valley.
    (4775, 751), (4685, 698), (4664, 686), (4573, 606), (4485, 521), (4361, 500), (4237, 503), (4113, 490),
    (3988, 482), (3864, 482),
    # The Felblood Scar: north through the burnt plain, a long left over the elven bridge.
    (3790, 490), (3722, 492), (3657, 505), (3603, 543), (3567, 599), (3557, 665), (3574, 729), (3641, 825),
    (3708, 921), (3745, 1035), (3751, 1107), (3725, 1174), (3673, 1223), (3604, 1244), (3580, 1246), (3356, 1262),
    (3332, 1264), (3230, 1252), (3130, 1214), (3004, 1172),
    # West under Malorne's Retreat, then north.
    (2844, 1155), (2727, 1156), (2628, 1222), (2516, 1254), (2401, 1221), (2285, 1193), (2165, 1197), (2046, 1196),
    (1926, 1198), (1812, 1170), (1707, 1114), (1587, 1106), (1476, 1143), (1364, 1182), (1244, 1182), (1125, 1195),
    (1015, 1239), (952, 1339), (906, 1449), (856, 1557), (773, 1643), (695, 1733), (659, 1847), (601, 1952),
    (547, 2058),
    # Through the ruins of Mourning's Rest.
    (565, 2173), (610, 2284), (654, 2394), (719, 2493), (805, 2574), (923, 2589), (1034, 2628), (1123, 2707),
    (1214, 2785), (1309, 2857), (1368, 2961), (1448, 3049), (1535, 3131),
    # Round the Cradle of Tranquility and north up its pass.
    (1644, 3174), (1755, 3134), (1829, 3044), (1908, 2954), (2013, 2899), (2131, 2884), (2250, 2900), (2369, 2909),
    (2489, 2916), (2608, 2913), (2715, 2961), (2807, 3037), (2867, 3139), (2890, 3256), (2860, 3371), (2846, 3390),
    (2783, 3475), (2769, 3494), (2681, 3557), (2628, 3666), (2597, 3783), (2586, 3903), (2648, 4005), (2745, 4077),
    (2860, 4115),
    # East through Dae'gun.
    (2955, 4189), (3050, 4262), (3168, 4289), (3289, 4292), (3410, 4280), (3529, 4260), (3645, 4227), (3766, 4227),
    (3867, 4166), (3927, 4061), (4003, 3967), (4106, 3904), (4225, 3889), (4344, 3869), (4424, 3780), (4477, 3671),
    (4531, 3562), (4602, 3466), (4711, 3414), (4831, 3404), (4950, 3425), (5036, 3508), (5110, 3603), (5220, 3653),
    (5334, 3692), (5447, 3739), (5560, 3779),
    # The Summit of Eternity: round the elves' ruins and south of the lake.
    (5679, 3760), (5761, 3675), (5781, 3556), (5758, 3438), (5779, 3319), (5853, 3226), (5970, 3201), (6084, 3235),
    (6179, 3312), (6276, 3383), (6381, 3422), (6480, 3413), (6589, 3399),
    # Over the World Tree's stream, north under its roots, and up to the raid's door.
    (6613, 3398), (6718, 3395), (6742, 3394), (6790, 3402), (6833, 3426), (6864, 3464), (6879, 3511), (6877, 3560),
    (6852, 3632), (6826, 3735), (6832, 3835), (6864, 3930), (6921, 4034), (7006, 4120), (7110, 4172), (7216, 4222),
    (7305, 4290), (7360, 4386), (7376, 4480), (7376, 4545),
]
# The four bridges, where the client's stand (its darkshorebridge03 at
# three, its nightelfbridge over the Felblood Scar's river).
HY_BRIDGES = [("Foothills bridge", (4775, 751), (4685, 698)),
              ("Felblood bridge", (3546, 1249), (3392, 1260)),
              ("Cradle bridge", (2846, 3390), (2783, 3475)),
              ("Summit bridge", (6613, 3398), (6718, 3395))]
HYJAL_LINE = _line(HY_ROUTE, HY_BRIDGES, FW_APPROACH)
HY_GATES = [
    ("Tainted Foothills", "x", 5246),
    ("Felblood Scar", "x", 3171),
    ("Malorne's Retreat", "y", 1731),
    ("Mourning's Rest", "y", 2794),
    ("Cradle of Tranquility", "y", 3760),
    ("Dae'gun", "x+", 3621),
    ("Summit of Eternity", "x+", 6230),
    ("Hyjal Summit", "y", 4440),
]

HYJAL = {
    "id": "mount_hyjal",
    "name": "Mount Hyjal",
    "version": 1,
    "kind": "sprint",
    "size": HY_SIZE,
    "laps": 1,
    "centerline": HYJAL_LINE,
    "branches": [],
    "plazas": [],
    "narrows": [{"name": name, "from": round(_open_arc(HYJAL_LINE, *a) - FW_APPROACH, 1),
                 "to": round(_open_arc(HYJAL_LINE, *b) + FW_APPROACH, 1), "wall_radius": FW_BRIDGE_RADIUS}
                for name, a, b in HY_BRIDGES],
    "gate_cuts": HY_GATES,
    "spawn": _spawn(HYJAL_LINE, 7215, 1535),
    "solids": [],
    "full_speed_to_walls": True,
    "road_radius": FW_GRIP, "wall_radius": FW_GRIP,
    "survey": "hyjal_survey.json",
    "tunnels": 16,
}
HYJAL["maps"] = {"cell": 8, "steep": 1.1, "smooth": 1, "trunk": 30, "corridor": FW_CORRIDOR, "water": 1.5}
ZONES.append(HYJAL)

# ---------------------------------------------------------------------------
# Mount Hyjal's painting.
#
# The ground is the mountain's own, each of the client's textures as a
# Warcraft III tile: Hyjal's rocky earth, rock, grass and leaves as
# Ashenvale's (Warcraft III's Hyjal is Ashenvale's tileset); the burnt ground
# of the Felblood Scar, Mourning's Rest and Dae'gun as Felwood's rough dirt
# darkened; the peaks' snow as Lordaeron's winter.
_HY_STONE = (0.9, 0.9, 0.88, 0.42)
_HY_ASH = (1.7, 1.56, 1.46, 0.25)
HY_GROUND = {
    "hyjaldirtrock_s": {"tile": ASH + "ashen_dirtrough.dds", "shade": (1.0, 0.98, 0.9, 0.6)},
    "hyjalrocksmooth_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.92, 0.92, 0.9, 0.45)},
    "hyjalrocka_s": {"tile": ASH + "ashen_rock.dds", "shade": _HY_STONE},
    "hyjalrockc_s": {"tile": ASH + "ashen_rock.dds", "shade": _HY_STONE},
    "hyjalrockf_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.84, 0.84, 0.84, 0.4)},
    "hyjalrockcracked_s": {"tile": ASH + "ashen_rock.dds", "shade": (0.8, 0.8, 0.8, 0.35)},
    "kalidarrock_s": {"tile": ASH + "ashen_rock.dds", "shade": _HY_STONE},
    "duskwoodrockbase_s": {"tile": ASH + "ashen_rock.dds", "shade": _HY_STONE},
    "alteracrockbase_s": {"tile": ASH + "ashen_rock.dds", "shade": _HY_STONE},
    "hyjalgrassbase_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.94, 1.0, 0.85, 0.62)},
    "hyjalgrassa_s": {"tile": ASH + "ashen_grass.dds", "shade": (0.94, 1.0, 0.85, 0.62)},
    "hyjalflowerbase_s": {"tile": ASH + "ashen_grasslumpy.dds", "shade": (0.98, 1.02, 0.9, 0.66)},
    "alphawestfallleaf_s": {"tile": ASH + "ashen_leaves.dds", "shade": (1.0, 0.98, 0.86, 0.7)},
    "alphahyjalroad_s": {"tile": ASH + "ashen_dirt.dds", "shade": (1.1, 1.05, 0.92, 0.5)},
    "6zg_redmud1024_s": {"tile": ASH + "ashen_dirt.dds", "shade": (1.25, 1.0, 0.86, 0.5)},
    "felwooddirt_s": {"tile": FEL + "felwood_grass.dds", "shade": (1.72, 1.42, 0.7, 0.6)},
    "felwoodfernsorange2alpha_s": {"tile": FEL + "felwood_leaves.dds", "shade": (2.1, 1.35, 0.6, 0.5)},
    "felwoodrootscorrupt_s": {"tile": FEL + "felwood_vines.dds", "shade": (1.5, 1.55, 0.8, 0.6)},
    "greenslime_s": {"tile": FEL + "felwood_poison.dds", "shade": (0.9, 1.05, 0.7, 0.9)},
    "burningsteppsash01_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _HY_ASH},
    "burningsteppsashcracks_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _HY_ASH},
    "burningsteppsrock01_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _HY_ASH},
    "burningsteppsrock02_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": _HY_ASH},
    "burningsteppscharcoal01_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.45, 1.34, 1.3, 0.2)},
    "burningsteppsspireroad01_s": {"tile": FEL + "felwood_dirt.dds", "shade": (1.3, 1.1, 0.95, 0.3)},
    "cooledlavac_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.5, 1.36, 1.28, 0.2)},
    "li_volcanicrocka_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.5, 1.36, 1.28, 0.2)},
    "hf_sootb_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.45, 1.34, 1.3, 0.2)},
    "blastedlandsblack_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.3, 1.22, 1.18, 0.2)},
    "blastedlandsrockcrackhighlight_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.45, 1.32, 1.26, 0.2)},
    "black_s": {"tile": FEL + "felwood_dirtrough.dds", "shade": (1.0, 0.96, 0.96, 0.2)},
    "ironforgesnow01solid_s": {"tile": LW + "lordw_snow.dds", "shade": (0.98, 1.0, 1.04, 0.22)},
    "ironforgesnow05scrapebrown_s": {"tile": LW + "lordw_rock.dds", "shade": (0.9, 0.9, 0.96, 0.35)},
}

_SLIME = {"shallow": (84, 150, 36), "deep": (38, 98, 22), "bank": (60, 84, 36), "shine": 0.9,
          "glow": (130, (1, 6, 1), 44)}
HYJAL.update({
    "folder": "MountHyjal", "builder": "build_zone_tracks.py",
    "lean": 0.6, "team": (0.5, 0.5, 0.52), "supersample": 3,
    # Reforged's own trees, plants and buildings (`_de`): their big textures
    # read at 1024 a side, what of them lies under the ground cut off.
    "texture_limit": 1024, "ground_level": 0.0,
    "ground": HY_GROUND,
    "relief": {"light": (-0.5, 0.6, 0.62), "exaggerate": 1.3, "ambient": 0.5, "smooth": 1, "height_tint": 0.1,
               "occlusion": {"step": 4, "reach": 96, "strength": 0.45}},
    "cliffs": {"from": 0.95, "full": 1.6, "smooth": 1, "strata": 1.6, "light": (-0.6, 0.8, 0.95),
               "face": (ASH + "ashen_cliff0.dds", (0, 0, 192, 63), (1.1, 1.1, 1.06, 0.4)),
               "flatten": 0.3, "dark": 0.34, "bright": 0.9, "brink": (150, 158, 120), "lip": 0.5, "foot": 0.45,
               "shadow": (16, 0.42)},
    "course": {
        "road": {"tile": ASH + "ashen_dirt.dds", "shade": (1.5, 1.36, 1.1, 0.3), "variations": _PLAIN},
        "packed": None,
        "deck": {"tile": ASH + "ashen_dirt.dds", "shade": (1.5, 1.12, 0.78, 0.45), "variations": _PLAIN,
                 "planks": (8, 172)},
        "bridge": {"half": 50, "parapet": 6, "post": 32, "height": 8, "post_height": 13, "shadow": (18, 0.6),
                   "wing": FW_CORRIDOR + 60, "wing_height": 6, "depth": (12, 60),
                   "river": {"inset": 12, "depth": 4.0, "fade": 70, "wander": 24}},
        "thicket": {"tile": ASH + "ashen_vines.dds", "shade": (0.72, 0.86, 0.66, 0.7), "from": FW_GRIP + 18,
                    "over": 60, "strength": 0.8},
        "road_half": FW_ROAD_HALF, "grip": FW_GRIP, "rut": (24, 3), "flatten": 216,
    },
    "wall_styles": {"bridge": ((96, 70, 44), (150, 112, 70), (52, 36, 24))},
    "street_reach": 24, "street_far": FW_CORRIDOR + 80,
    "decks": [(a, b) for _name, a, b in HY_BRIDGES],
    "wall": {"thickness": 4},
    "preview": (6304, 3264, 1024),
    # The lakes are clear; the foothills' pools and the Felblood Scar's river
    # and lakes are slime, and light their banks.
    "water": {"shallow": (72, 132, 150), "deep": (30, 74, 116), "bank": (118, 142, 118), "shore": 0.3,
              "full": 6.0, "rim": 0.7, "smooth": 1, "shine": 0.74,
              "pools": [dict(_SLIME, box=(2560, 320, 4240, 1720)), dict(_SLIME, box=(4840, 1080, 6160, 1640))]},
    "post_glow": (110, (22, 56, 92)),
})

# The stretches of the road, bottom to top, and their moods: the tunnel's
# dark, the foothills' night-blue woods and glowing slime, the Scar's bare
# burnt ground under a green sky, deep woods, the ash of Mourning's Rest,
# woods again round the Cradle, the open country of Dae'gun, and the
# violet haze under the World Tree.
_DEEP = ((0, 1.0), (46, 0.96), (84, 0.68), (130, 0.47), (220, 0.37), (420, 0.29))
_OPEN = ((0, 1.0), (46, 0.97), (84, 0.86), (130, 0.74), (220, 0.60), (420, 0.46))
HYJAL.update({
    "blend": 420,
    "moods": {
        "tunnel": {"light": ((0, 0.36), (46, 0.30), (84, 0.14), (130, 0.05), (220, 0.02), (420, 0.0)),
                   "flecks": (0.9, 1.0), "tint": (0.9, 0.95, 1.1), "tone": (0.8, 0.9, 1.1), "air": (4, 5, 9),
                   "under": 0.0},
        "tainted": {"light": _DEEP, "flecks": (0.74, 1.08), "tint": (0.90, 0.98, 1.04), "tone": (0.72, 0.94, 1.12),
                    "air": (12, 20, 30), "under": 1.0},
        "burnt": {"light": _OPEN, "flecks": (0.84, 1.04), "tint": (0.98, 1.04, 0.90), "tone": (0.86, 1.06, 0.74),
                  "air": (12, 24, 8), "under": 0.0},
        "deep": {"light": _DEEP, "flecks": (0.74, 1.1), "tint": (1.0, 1.0, 0.96), "tone": (0.84, 1.0, 0.94),
                 "air": (8, 18, 18), "under": 1.0},
        "ash": {"light": ((0, 0.84), (46, 0.84), (84, 0.84), (130, 0.76), (220, 0.62), (420, 0.48)),
                "flecks": (0.84, 1.04), "tint": (0.96, 0.93, 0.92), "tone": (0.96, 0.98, 0.84),
                "air": (24, 26, 17), "under": 0.0},
        "calm": {"light": _DEEP, "flecks": (0.74, 1.1), "tint": (0.98, 1.0, 1.04), "tone": (0.80, 0.96, 1.12),
                 "air": (10, 20, 30), "under": 1.0},
        "camp": {"light": ((0, 1.0), (46, 0.97), (84, 0.84), (130, 0.68), (220, 0.54), (420, 0.42)),
                 "flecks": (0.8, 1.08), "tint": (1.04, 1.0, 0.94), "tone": (1.0, 0.95, 0.88),
                 "air": (18, 16, 14), "under": 0.6},
        "summit": {"light": ((0, 1.0), (46, 0.97), (84, 0.80), (130, 0.62), (220, 0.50), (420, 0.40)),
                   "flecks": (0.78, 1.1), "tint": (1.02, 0.96, 1.12), "tone": (0.94, 0.84, 1.24),
                   "air": (32, 20, 54), "under": 1.0},
    },
    "stretches": [
        {"name": "tunnel", "mood": "tunnel", "trees": ()},
        {"name": "foothills", "from": (7360, 1452), "mood": "tainted", "every": (112, 156),
         "trees": ("olive", "murk", "olive", "murk", "teal", "dead")},
        {"name": "scar", "from": (3570, 720), "mood": "burnt", "every": (170, 270), "deep": 420,
         "trees": ("scorched", "scorched", "dead")},
        {"name": "retreat", "from": (2640, 1215), "mood": "deep", "every": (108, 148),
         "trees": ("green", "teal", "green", "olive", "teal")},
        {"name": "rest", "from": (560, 2150), "mood": "ash", "every": (190, 300), "deep": 360,
         "trees": ("dead", "scorched", "dead")},
        {"name": "cradle", "from": (1600, 3165), "mood": "calm", "every": (108, 148),
         "trees": ("teal", "green", "blue", "teal")},
        {"name": "daegun", "from": (2950, 4185), "mood": "camp", "every": (170, 270), "deep": 700,
         "trees": ("green", "olive", "green", "teal")},
        {"name": "summit", "from": (5710, 3730), "mood": "summit", "every": (128, 190),
         "trees": ("blue", "violet", "blue", "leaf", "teal", "violet", "leaf")},
    ],
})

# The great trees: Reforged's tall pines, their needles from the texture's
# bright green toward dark teal, olive, blue and violet; its scorched trees
# where the Legion burnt the mountain; and, under the World Tree, blue
# leaves. `lift`: how far up its model a tree stands (it reaches under the
# ground); `mood` and `lit`: the light its crown is drawn in for good.
DE = "war3.w3mod:_de.w3mod:"
_PINE = DE + "doodads/terrain/lordaerontree/lordaerontree%d.mdx"
_SCORCHED = DE + "doodads/terrain/scorchedtree/scorchedtree%d.mdx"
_LEAF = DE + "doodads/terrain/icecrowntree/icecrowntree%d.mdx"
_NEEDLES, _BLACK = DE + "replaceabletextures/lordaerontree/lordaeronsummertree_diffuse.dds", \
    DE + "replaceabletextures/scorchedtree/scorchedtree_diffuse.dds"
_WOOD = (8, 54, 20, 0.15, 0.62, 0.55)          # the trunk's bright brown, darkened


def _pine(kin, n, yaw, scale, needles, mood, lit=0.86):
    return dict(prop(_PINE % n, 0, 0, yaw=yaw, scale=scale, recolor=((55, 200) + needles, _WOOD), alpha_shadow=True),
                kin=kin, lift=112, replaceables={31: _NEEDLES}, mood=mood, lit=lit)


HY_TREES = [
    _pine("olive", 6, 270, 2.95, (98, 0.1, 0.55, 0.55), "tainted"),
    _pine("murk", 7, 90, 2.8, (165, 0.1, 0.5, 0.52), "tainted"),
    _pine("teal", 1, 270, 3.1, (158, 0.1, 0.60, 0.66), "deep"),
    _pine("teal", 2, 180, 3.0, (166, 0.1, 0.58, 0.62), "calm"),
    _pine("green", 9, 270, 3.2, (128, 0.1, 0.60, 0.64), "deep"),
    _pine("green", 0, 90, 3.2, (118, 0.1, 0.58, 0.62), "deep"),
    _pine("dead", 3, 270, 2.95, (30, 0.1, 0.36, 0.46), "ash"),
    _pine("blue", 4, 0, 3.05, (194, 0.1, 0.52, 0.72), "summit"),
    _pine("blue", 5, 270, 3.2, (208, 0.1, 0.5, 0.70), "calm"),
    _pine("violet", 8, 90, 3.0, (256, 0.1, 0.44, 0.74), "summit"),
    dict(prop(_LEAF % 0, 0, 0, yaw=270, scale=0.72, alpha_shadow=True), kin="leaf", lift=122, mood="summit", lit=0.8),
    dict(prop(_SCORCHED % 1, 0, 0, yaw=270, scale=4.5, alpha_shadow=True), kin="scorched", lift=13,
         replaceables={34: _BLACK}, mood="burnt", lit=0.9),
    dict(prop(_SCORCHED % 8, 0, 0, yaw=270, scale=4.3, alpha_shadow=True), kin="scorched", lift=15,
         replaceables={34: _BLACK}, mood="burnt", lit=0.9),
    dict(prop(_SCORCHED % 4, 0, 0, yaw=90, scale=4.7, alpha_shadow=True), kin="scorched", lift=13,
         replaceables={34: _BLACK}, mood="ash", lit=0.9),
    # What spans the road: the tunnel's mouth, a rock arch in the Cradle's pass, and the World Tree's risen roots.
    dict(prop(DE + "doodads/ashenvale/structures/arockarch/arockarch.mdx", 0, 0, yaw=315, scale=0.76),
         kin="tunnel_arch", plan_below=36, mood="tunnel", lit=0.95),
    dict(prop(DE + "doodads/ashenvale/structures/arockarch/arockarch.mdx", 0, 0, scale=0.74),
         kin="rock_arch", plan_below=36, mood="calm", lit=0.95),
    dict(mesh_prop("root_arch", 0, 0, scale=1.06), kin="root_arch", plan_below=36, mood="summit", lit=0.95),
]


def _de(path, **kw):
    return prop(DE + path + ".mdx", 0, 0, **kw)


_ASHV = "doodads/ashenvale/"
_HSHROOMS = [_de(_ASHV + "plants/ashenshrooms/ashenshrooms%d" % n) for n in range(4)]
_HBUSHES = [_de(_ASHV + "plants/ashenbush0/ashenbush0", recolor=((80, 200, hue, 0.1, 0.7, k),))
            for hue, k in ((140, 0.8), (118, 0.8), (160, 0.75))]
_LUSH = ((60, 200, 128, 0.1, 0.72, 0.66),)
_HFERNS = [_de("doodads/ruins/plants/vinyplant/vinyplant%d" % n, recolor=((40, 200, 128, 0.1, 0.62, 0.58),))
           for n in range(3)]
_HTUFTS = [_de("doodads/lordaeronsummer/plants/grasstuft/grass%d" % n, recolor=_LUSH) for n in (0, 2, 3)] + \
    [_de("doodads/ruins/plants/ruins_shrub/ruins_shrub%d" % n, recolor=_LUSH) for n in (0, 3)]
_HFLOWERS = [_de("doodads/ruins/plants/ruins_flower/ruins_flower%d" % n, recolor=_LUSH) for n in (0, 2, 3, 4)]
_HREEDS = [_de(_ASHV + "plants/ashencattail/ashencattail", recolor=_LUSH)]
_HROCKS = [_de(_ASHV + "rocks/ashenrock/ashenrock%d" % n) for n in range(1, 10)]
_HRUINS = [_de(_ASHV + "structures/" + n) for n in (
    "ashenbrokencolumn/ashenbrokencolumn0", "ashenbrokencolumn/ashenbrokencolumn1", "ashenrubble/ashenrubble0",
    "ashenrubble/ashenrubble1", "ashenrubble/ashenrubble2", "ashenruinsblocks/ashenruinsblocks")]
_HSTUMPS = [_de(_ASHV + "props/" + n, tint=(0.62, 0.58, 0.56)) for n in (
    "ashenhollowstump/ashenhollowstump", "ashenlogangled/ashenlogangled", "ashenlogstraight/ashenlogstraight")]
_HBONES = [_de("doodads/barrens/props/barrens_bones/barrens_bones%d" % n) for n in range(10)]
_HCRYSTALS = [dict(_de("doodads/icecrown/rocks/icecrown_crystal/icecrown_crystal%d" % n,
                       recolor=((140, 230, 104, 0.03, 1.7, 0.9),)), shine=1.35, glow=(90, (12, 60, 8)))
              for n in (0, 3, 5, 7)]
_HWRECKS = [_de("doodads/lordaeronsummer/props/haycartbroken/haycartbroken", tint=(0.66, 0.6, 0.56)),
            _de("doodads/lordaeronsummer/terrain/barricade/barricade0", tint=(0.7, 0.64, 0.6)),
            _de("doodads/lordaeronsummer/terrain/barricade/barricade1", tint=(0.7, 0.64, 0.6)),
            _de("doodads/lordaeronsummer/props/weapons/weapons", tint=(0.7, 0.66, 0.62))]
_HCYAN = (58, (20, 84, 92))
_WOODED, _BURNED = ("foothills", "retreat", "cradle", "daegun", "summit"), ("scar", "rest")
HYJAL["woods"] = {
    "trees": HY_TREES,
    "front": {"first": 60, "every": (108, 150), "lane": (58, 94), "foot": 24, "apart": 60, "trunk": 1.0,
              "south": 0.42, "roots": 104},
    "fill": {"every": 118, "apart": 74, "steep": 1.7},
    # Rocks and reeds along the banks of the bridges' brooks.
    "banks": {"models": _HROCKS + _HREEDS * 3, "sizes": (0.3, 0.4), "every": 30},
    "spans": [("tunnel_arch", 7496, 1360), ("rock_arch", 2592, 3770),
              ("root_arch", 6812, 3716), ("root_arch", 6856, 3932)],
    "floor": [
        {"models": [dict(m, glow=_HCYAN, shine=1.3) for m in _HSHROOMS], "sizes": (0.42, 0.56, 0.7), "every": 64,
         "share": 170, "lanes": (124, 330), "where": ("foothills", "retreat", "cradle", "summit")},
        {"models": _HFERNS, "sizes": (0.75, 1.0), "every": 42, "share": 320, "lanes": (112, 420), "where": _WOODED},
        {"models": _HTUFTS, "sizes": (0.6, 0.8), "every": 40, "share": 420, "lanes": (72, 400), "low": 64,
         "where": _WOODED},
        {"models": _HFLOWERS, "sizes": (0.85,), "every": 54, "share": 300, "lanes": (72, 260), "low": 64,
         "where": ("retreat", "cradle", "summit")},
        {"models": _HBUSHES, "sizes": (0.3, 0.4), "every": 70, "share": 240, "lanes": (130, 420), "where": _WOODED},
        {"models": _HROCKS, "sizes": (0.4, 0.55, 0.7), "every": 110, "share": 300, "lanes": (128, 420)},
        {"models": _HSTUMPS, "sizes": (0.36, 0.44), "every": 190, "share": 260, "lanes": (130, 400)},
        {"models": _HBONES, "sizes": (0.26, 0.36), "every": 80, "share": 300, "lanes": (120, 380), "where": _BURNED},
        {"models": _HWRECKS, "sizes": (0.9, 1.1), "every": 90, "share": 420, "lanes": (124, 330), "where": ("rest",)},
    ],
    "dressing": [
        {"names": ("elwynncliffrock", "hyjalrock", "karazahnrockrubble", "burningsteppesboulders",
                   "burningsteppscliffrock", "th_wmo_rock", "outlandrubble"),
         "models": _HROCKS, "sizes": (0.6, 0.75, 0.9), "blocks": "plan"},
        {"names": ("azrclassicalelfruin", "azrelfruin", "nightelfruins", "nd_nightelfruins", "darkshoreruin",
                   "wallpostruined", "wallpieceruin", "duskwoodruins"), "models": _HRUINS, "sizes": (0.6, 0.72),
         "blocks": "plan"},
        {"names": ("diamondcrystal", "icecrown_teslacoil"), "models": _HCRYSTALS, "sizes": (0.26, 0.36, 0.46),
         "blocks": "plan"},
        {"names": ("nightelf_barricade", "worc_barricade", "westfallwagon", "meatwagonwrecked", "ballistawheel"),
         "models": _HWRECKS, "sizes": (0.9, 1.1), "blocks": "plan"},
        {"names": ("skeleton", "10xp_skeleton", "westfallskeleton", "mallskull", "blastedlandsbone",
                   "blastedlandsskull", "trollskullpile", "massgrave", "om_bones", "kotobeastbone"),
         "models": _HBONES, "sizes": (0.26, 0.36)},
        {"names": ("stonetreestump", "stonetreelog", "hyjalfallentree"), "models": _HSTUMPS, "sizes": (0.44, 0.54)},
    ],
}


def _lamp(path, scale, up, half, flame, glow, **kw):
    """A lamp: `up`, how high over its foot its flame burns as it is drawn,
    `half` its width."""
    return dict(_de("doodads/" + path, scale=scale, **kw), flame=(up, half, flame), glow=glow)


_FLAME, _FEL_FLAME, _MOON_FLAME, _DUSK_FLAME = (255, 150, 50), (110, 255, 60), (110, 190, 255), (190, 90, 255)
_FIRELIGHT = (110, (58, 34, 12))
# The client's own lamps and fires, each kind with its like among Reforged's:
# the four purple braziers of the Darkwhisper tunnel, the cultists' green
# torches in the Scar, the elves' lamps, the camps' fires, and the braziers
# either side of the road into Malorne's Retreat.
HYJAL["lamps"] = [
    {"names": ("mediumbrazierpurple",), "at": ((7282, 1386), (7376, 1604)), "lane": 120, "apart": 56,
     "model": _lamp("lordaeronsummer/props/brazier/brazierpurple", 0.84, 34, 9, _DUSK_FLAME, (130, (40, 14, 62)))},
    {"names": ("bu_brazier",), "at": ((3563, 1173), (3375, 1336)), "lane": 60, "apart": 40,
     "model": _lamp("ruins/props/ruinsbrazier/brazier0", 0.66, 15, 8, _FLAME, _FIRELIGHT)},
    {"names": ("orcbrazierstreetlamp",), "lane": 120, "apart": 62,
     "model": _lamp("ashenvale/props/brazier/brazier", 0.36, 22, 10, _FLAME, _FIRELIGHT)},
    {"names": ("shadowcouncil_torch",), "lane": 120, "apart": 70,
     "model": _lamp("lordaeronsummer/props/brazier/braziergreen", 0.76, 31, 8, _FEL_FLAME, (110, (9, 40, 6)))},
    {"names": ("elwynncampfire", "om_campfire", "g_bonfire"), "lane": 124, "apart": 90,
     "model": _lamp("northrend/props/firepit/firepit", 0.44, 3, 11, _FLAME, (120, (70, 40, 14)))},
    {"names": ("darnassusstreetlamp", "darnassuswreckedstreetlamp", "kalidarstreetlamp", "nightelflantern"),
     "lane": 120, "apart": 90,
     "model": _lamp("cityscape/props/crystallamp/crystallamp", 0.62, 16, 6, _MOON_FLAME, (110, (12, 40, 74)))},
]
# Wisps, over the World Tree's lake most of all, and by the road up to it.
_WISPS = ((90, 210, 235), (120, 190, 255), (170, 235, 255))
HYJAL["sparks"] = [
    {"where": ("summit",), "every": 42, "share": 420, "radius": (7, 13), "colours": _WISPS, "water": True},
    {"where": ("summit",), "every": 60, "share": 300, "radius": (6, 11), "colours": _WISPS},
    {"where": ("cradle",), "every": 90, "share": 220, "radius": (6, 10), "colours": _WISPS},
]


def _hy(path, x, y, scale, lane, **kw):
    """A place by its spot in the world, brought to `lane` units from the
    road's middle, or as much farther as it needs to stand clear of it."""
    x, y, out = _beside(HYJAL_LINE, x, y, lane)
    return dict(_landmark(DE + path + ".mdx", x, y, scale, **kw), out=out)


def _stand(path, x, y, scale, **kw):
    extra = {k: kw.pop(k) for k in ("plan_below", "supersample", "clear") if k in kw}
    return dict(_landmark(DE + path + ".mdx", x, y, scale, **kw), **extra)


_NE, _OT, _OR = "buildings/nightelf/", "buildings/other/", "buildings/orc/"
_LS, _CS = "doodads/lordaeronsummer/structures/", "doodads/cityscape/structures/"
_WORN, _CHARRED = {"tint": (0.82, 0.78, 0.74)}, {"tint": (0.66, 0.6, 0.56)}
_GREEN_FIRE = (110, (12, 54, 8))
_WELL = (110, 196, 255)                       # a moonwell's water
HYJAL["landmarks"] = [
    # The Tainted Foothills: the flight master's roost and her tent.
    _hy(_NE + "chimaeraroost/chimaeraroost", 4245, 800, 0.62, 205, name="foothills_roost", **_WORN),
    _hy(_OT + "tent1/tent1", 4090, 820, 0.62, 205, name="foothills_tent", glow=_FIRE),
    _hy(_ASHV + "props/sentinelstatue/sentinelstatue", 5520, 1100, 0.62, 176, name="foothills_sentinel"),
    # The Felblood Scar: the cultists' camp in the bend.
    _hy(_OT + "tent2/tent2", 3870, 1330, 0.66, 196, name="scar_tent", glow=_GREEN_FIRE, **_CHARRED),
    _hy(_OT + "tent/tent", 3820, 1000, 0.6, 196, name="scar_tent_2", glow=_GREEN_FIRE, **_CHARRED),
    _hy(_OT + "tent1/tent1", 3700, 1480, 0.62, 200, yaw=315, name="scar_tent_3", **_CHARRED),
    # Malorne's Retreat: the Barkskin furbolgs' burrow west of the road, their huts east of it.
    _hy(_OT + "fountainoflife/fountainofhealth", 693, 1450, 0.72, 215, yaw=315, name="barkskin_burrow", glow=_FIRE),
    _hy(_OT + "furbolghut/furbolghut", 1010, 1640, 0.66, 200, yaw=225, name="retreat_hut", glow=_FIRE),
    _hy(_OT + "furbolghut2/furbolghut2", 860, 1880, 0.66, 205, yaw=225, name="retreat_hut_2", glow=_FIRE),
    _hy(_OT + "furbolghut/furbolghut", 1760, 1300, 0.62, 205, yaw=270, name="retreat_hut_3"),
    # Mourning's Rest: what the Legion left of the Alliance's base, the road through its broken gate.
    _stand(_CS + "archway1_ruined/archway1_ruined", 634, 2342, 0.74, name="rest_gate", plan_below=60, **_WORN),
    _hy(_CS + "citybuildinglarge_0_ruined/citybuildinglarge_0_ruined", 640, 2800, 0.52, 250,
        name="rest_hall", **_WORN),
    _hy(_CS + "citybuildingsmall45_0_ruined/citybuildingsmall45_0_ruined", 980, 2850, 0.5, 245,
        name="rest_house", **_WORN),
    _hy(_LS + "innscorched/innscorched", 850, 2130, 0.6, 235, name="rest_inn"),
    _hy(_LS + "towerscorched/towerscorched", 1130, 2540, 0.78, 200, name="rest_tower"),
    _hy(_LS + "farmscorched/farmscorched", 1350, 2700, 0.72, 215, name="rest_farm"),
    _hy(_CS + "citybuildingsmall0_0_ruined/citybuildingsmall0_0_ruined", 1180, 3060, 0.52, 240,
        name="rest_house_2", **_WORN),
    _hy(_LS + "granaryburned/granaryburned", 1560, 2930, 0.68, 210, name="rest_granary"),
    _hy(_LS + "windmillburned/windmillburned", 1290, 3240, 0.72, 225, name="rest_windmill"),
    # The Cradle of Tranquility: a ruined house by the lake's way, a keeper in stone, a moonwell.
    _hy(_CS + "citybuildingsmall90_1_ruined/citybuildingsmall90_1_ruined", 1780, 3420, 0.5, 240,
        name="cradle_ruin", **_WORN),
    _hy(_ASHV + "props/keeperstatue/keeperstatue", 2140, 3120, 0.5, 190,
        name="cradle_keeper", glow=_MOON, tint=(0.62, 0.64, 0.7)),
    dict(_hy(_NE + "moonwell/moonwell", 2380, 3110, 1.0, 176,
             name="cradle_well", glow=_MOON), well=(6, 18, 12, _WELL)),
    # Dae'gun: the Horde's old base, abandoned.
    _hy(_OR + "watchtower/watchtower", 3460, 4060, 0.8, 196, name="daegun_tower", **_WORN),
    _hy(_OR + "watchtower/watchtower", 3530, 4460, 0.8, 200, name="daegun_tower_2", **_WORN),
    _hy(_OR + "trollburrow/trollburrow", 3720, 4440, 0.78, 205, name="daegun_burrow", glow=_FIRE, **_WORN),
    _hy(_OR + "orcbarracks/orcbarracks", 3700, 4000, 0.72, 235, name="daegun_fortress", **_WORN),
    _hy(_OR + "warmill/warmill", 4160, 4220, 0.76, 225, name="daegun_mill", glow=_FIRE, **_WORN),
    _hy(_OT + "taurentent/taurentent", 4180, 3660, 0.8, 200, name="daegun_tepee", glow=_FIRE),
    _hy(_OT + "taurentent2/taurentent2", 4330, 3560, 0.8, 215, name="daegun_tepee_2"),
    _hy(_OR + "greathall/greathall", 4760, 3760, 0.74, 250, name="daegun_great_hall", glow=_FIRE, **_WORN),
    _hy(_OR + "spiritlodge/spiritlodge", 4420, 3340, 0.74, 220, name="daegun_lodge", **_WORN),
    _hy(_OR + "beastiary/beastiary", 4680, 3150, 0.7, 240, name="daegun_kennel", **_WORN),
    _hy(_OR + "watchtower/watchtower", 4870, 3660, 0.8, 200, name="daegun_tower_3", **_WORN),
    _hy(_OT + "taurentent/taurentent", 5080, 3850, 0.8, 215, name="daegun_tepee_3", glow=_FIRE),
    _hy(_OR + "trollburrow/trollburrow", 5330, 3480, 0.76, 210, name="daegun_burrow_2", **_WORN),
    # The Summit of Eternity: the elves' roost and ruins, their ancients, the World Tree in its lake.
    _hy(_NE + "chimaeraroost/chimaeraroost", 5560, 3480, 0.66, 210, name="summit_roost", glow=_MOON),
    _hy(_OT + "elvenfishvillagebuildingruined1/elvenfishvillagebuildingruined1", 5640, 3120, 0.68, 215,
        name="summit_tower"),
    _hy(_OT + "elvenfishvillagebuildingruined0/elvenfishvillagebuildingruined0", 5830, 2990, 0.7, 215,
        name="summit_ruin"),
    _hy(_NE + "ancientoflore/ancientoflore", 6080, 3580, 0.84, 200, name="summit_ancient", glow=_MOON),
    dict(_hy(_NE + "moonwell/moonwell", 6130, 3060, 1.05, 180,
             name="summit_well", glow=_MOON), well=(6, 19, 13, _WELL)),
    _hy(_NE + "ancientprotector/ancientprotector", 6420, 3210, 0.76, 205, name="summit_protector"),
    _hy(_NE + "huntershall/huntershall", 7120, 3500, 0.72, 215, name="summit_lodge", glow=_MOON),
    _hy(_ASHV + "props/keeperstatue/keeperstatue", 7340, 4100, 0.56, 190,
        name="summit_keeper", glow=_MOON, tint=(0.62, 0.64, 0.72)),
    _stand(_ASHV + "structures/worldtree/worldtree", 6338, 4186, 0.40, yaw=90,
           name="nordrassil", supersample=2, tint=(0.80, 0.70, 0.80),
           clear=(-150, -60, 150, 900)),
    _hy(_NE + "ancientprotector/ancientprotector", 7140, 4400, 0.8, 200, name="door_ancient", glow=_MOON),
    _hy(_NE + "ancientofwind/ancientofwind", 7560, 4320, 0.84, 205, name="door_ancient_2", glow=_MOON),
    # The Hyjal Summit raid's door.
    dict(mesh_prop("raid_door", 7376, 4588),
         name="raid_light", building=True, plan_below=1, shine=1.5, glow=(170, (30, 120, 24))),
    _stand(_ASHV + "structures/arockarch/arockarch", 7376, 4570, 0.62, name="hyjal_summit_door", plan_below=36),
]
