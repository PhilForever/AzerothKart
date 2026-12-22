# Mount Hyjal (Road to Hyjal)

The last of the Road to Hyjal and its longest: a **sprint** along the whole of Mount Hyjal on the zone's one road at its real length, bottom to top: out of the tunnel from Winterspring in the south-east corner, west through the Tainted Foothills and over the slime of the Felblood Scar, north through the ruins of Mourning's Rest, east through Dae'gun, and round under the World Tree to the door of the Hyjal Summit raid. One run, eight gates, four bridges. It is a zone run of [Felwood](felwood.md)'s kind, by the same rules and the same generator; what is the same is described there.

![Mount Hyjal: the whole road, north at the top, and eight places on it at the race window's scale](mount_hyjal-review.png)

**Status:** version 1, by Claude (the addon's maintainer) on `claude/front-page`, registered for solo, two-player and party races with the flat courses' Physics12. **In version 1.1.0.** The owner looked at it in the live client on 2026-12-22 and asked for no change ([what that shows and what it does not](../../evidence/2026-12-22-release-1.1.0-in-the-client.md)). Point by point nothing is recorded: the canopy and the arches fading over the kart, the pictures' seams, memory and frame cost, the handling and the length in play are open ([checklist](../../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-mount-hyjal-check-proposed)). The picture above is put together from the shipped files as the game's code puts them together; it is not a screenshot.

## What the owner asked

The owner (2026-12-21): **"Any new map ideas? Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top"**. Then (2026-12-22): **"get started on the Hyjal map"**, and, with the new Felwood in front of him, **"get started on Hyjal please"**. What he had said of Felwood holds here too: **"felwood road should be long. Trees big."**

| Asked | Built |
|---|---|
| "a Mt hyjal run juSt following the path" | The zone's one road from its way in to its end, traced on the client's own road texture; the course's world is the zone itself at three units to the yard. |
| "Ending at the raid entrance" | The finish, *Hyjal Summit*, is before the raid's door: the green portal under its rock arch. |
| "bottom>top" | The grid is at the map's bottom, in the southern valley, the finish north of every other gate. The road climbs 2,334 units (778 yards) from its lowest ground to its highest. |
| A long road | **19,744 units**, near a quarter longer than Felwood's. A test driver that keeps to the road's middle takes **about 94 seconds** (Felwood: 78). |
| Big trees | Pines some 200 units across and 300 tall as drawn (the race window shows 533 × 320), 153 of them beside the road, their crowns over its verge, and the woods packed behind them. |

## How it was made

`scripts/wow_map_survey.py` measures the zone (map `kalimdor`, tiles 34 to 41 by 19 to 25) from the owner's client files, read without modification by `scripts/wowcasc.py`. The numbers are in `scripts/hyjal_survey.json`: the ground textures' weights, the terrain's height and the water's depth every eight units over 960 × 608 texels, and 5,647 placements; no client file is copied. A placement at (px, pz) yards stands at X = (px − 18488) × 3, Y = (12947 − pz) × 3, over **7680 × 4864 units**.

**The route** follows the client's road (`alphahyjalroad_s`), traced over the survey by least cost, evened and cut into 181 control points (`HY_ROUTE`), no bend tighter than a radius of 129. The client paints no road across the Felblood Scar and through Mourning's Rest: there the route takes the way the ground and the bridge leave. In three places it is not the client's to the yard: two turns swing wider (onto the elven bridge, and off the World Tree's), and the last stretch turns north to face the raid's door as it is come to, where the client's runs on east to it. The four bridges stand where the client's do.

**What is new in the generator** (`scripts/zone_paint.py` unless said), none of it changing Felwood's or another course's files:

- **The country changes along the road** (`stretches`, `moods`): each stretch has its own trees, how close they stand, what grows on the ground, and its own light: how it falls off beside the road, its colour, the colour that dark ground fades to. One gives way to the next over 420 units.
- **What stands over the road** (`spans`): the canopy holds more than trees. The tunnel's mouth, a rock arch and two of the World Tree's roots are drawn above the karts and fade as the player's kart comes under them, as the crowns do; their feet stand off the street, in the karts' way.
- **The client's own lamps and fires** (`lamps`): a brazier, a torch, a lamp or a campfire where the client has one, stepped out from the street where it stood on it, each with its flame and its light on the ground.
- **Slime that shines** (`water.pools`): the foothills' pools and the Scar's river are green and light their banks; the lakes are clear water.
- **Reforged's own models** (`_de`): Felwood is painted from Warcraft III's classic models; Hyjal from the remade ones, whose leaves, bark and roofs are painted at up to 2048 texels a side. `wc3render.py` reads such a texture at 1024 (`texture_limit`), leaves out what of a model lies under the ground (`ground_level`), and takes a tree's leaves from its replaceable texture. The remade moonwell has no water in its basin; the painter puts it there.
- `city_meshes.py`: two pieces of this project's own, a risen root (`root_arch`) and the raid's whirling green door (`raid_door`).
- `battleground_sprint.py`: a road's height where the client's terrain has a hole for a tunnel (`tunnels`).

## The course

**One run,** from the grid on the road just outside the tunnel, facing down it (west-north-west):

1. **Down into the Tainted Foothills,** past a sentinel's statue: gate *Tainted Foothills*, crossed westwards.
2. **Over the first bridge** and along the southern valley by the flight master's roost, then north: a long left turn onto the elven bridge over the Scar's river of slime, the cultists' green torches on its far bank: gate *Felblood Scar*, just beyond it.
3. **West between the braziers** into Malorne's Retreat, then north by the Barkskin furbolgs' burrow and huts: gate *Malorne's Retreat*, crossed northwards.
4. **North through a broken gate into Mourning's Rest,** what the Legion left of the Alliance's base: gate *Mourning's Rest*.
5. **East round the Cradle of Tranquility,** a keeper in stone and a moonwell on its bank; the third bridge, and north up the pass under a rock arch: gate *Cradle of Tranquility*.
6. **East through Dae'gun,** the Horde's old base: gate *Dae'gun*, crossed eastwards, then between its fortress and war mill, tents and great hall.
7. **The Summit of Eternity:** round the elves' ruined towers, south of the World Tree's lake, an ancient on either side: gate *Summit of Eternity*, crossed eastwards.
8. **Over the World Tree's stream,** the fourth bridge, north under two of its roots, and up between two ancients to the raid's door: the finish, *Hyjal Summit*.

| Measure | Value |
|---|---|
| World | 7680 × 4864 units (one texel per unit), the zone at three units to the yard |
| The street | the road 52 either side of its middle; full grip to 112 (two kart lengths beyond the road's edge); no walls |
| Off the street | ground at grass speed (`grassMap`, 8-unit cells, 960 × 608), out to 176 from the road's middle |
| The run | 19,744 units of centerline (1,215 points), the route 596 points (every other, from the grid) |
| Gates | 8: *Tainted Foothills* (336 across), *Felblood Scar* (320), *Malorne's Retreat* (320), *Mourning's Rest* (384), *Cradle of Tranquility* (224), *Dae'gun* (304), *Summit of Eternity* (344), *Hyjal Summit* (232, the finish); the test driver crosses them at 12, 27, 41, 48, 61, 68, 85 and 94 seconds |
| Narrows | 4, the bridges: the karts' reach 42 over each deck and 24 units of road either side; the brook under each shut from bank to bank, the corridor wide |
| Ice | none |
| Heights | 0 (just out of the tunnel) to 2,334 world units (778 yards, at the Summit of Eternity); 2,240 at the raid's door (inert) |

## How it plays

As [Felwood](felwood.md#how-it-plays): an open course run once, full grip on the street, slow ground beyond it, shut at the corridor's edge, at every building, rock, lamp, arch's foot and great tree's trunk (30 units here), at steep ground and deep water. 76,358 of 583,680 cells are open. Off the street the HUD says "Rough ground". The street is open at least 80 units either side of the road's middle everywhere but on the bridges.

**Times stay on the player's own board,** as Felwood's and for the same reason: the score exchange has no slot for a course added after 1.0.0 (`ScoreSync.Carries`).

**Racing it with others needs this version on every client.** Its codes are appended (the two-player invitation's `G`, the party room's sixteenth track); no other course's code moves. A client on an older version reads neither an invitation to it nor a room's notices while its host has it chosen.

## Rendering

As Felwood's, by the same code; nothing in the addon's code was added for it. (Since Winterspring the canopy is drawn [from the north down](winterspring.md#rendering).)

- **The ground:** `Background1.tga` to `Background40.tga`, the whole of the tile pool.
- **The canopy:** `Canopy.tga` (1024 × 2048): thirteen kinds of great tree, two of them scorched, and the three that stand over the road (the root twice). 157 stand along it; at most fifteen show at once from anywhere a kart can stand.
- **`Preview.tga`** (512 × 512): a 1024-square part of the road over the stream and under the World Tree's roots.
- **Gate markers:** braziers with a moon-blue light (`Presentation.GATE_STYLES.mount_hyjal`).

## Look

- **The tunnel's mouth** behind the grid, a rock arch between two purple braziers, the road dark until it is out of it.
- **The Tainted Foothills:** night-blue woods, tall pines in olive, teal and dead brown, mushrooms glowing under them.
- **The Felblood Scar:** bare burnt ground under a green light; the slime, the cultists' tents and torches, crystals, bones, scorched trees; four elven braziers at the bridge's corners.
- **Malorne's Retreat:** deep green woods with flowers, the furbolgs' burrow and three huts.
- **Mourning's Rest:** ash. A ruined city's houses, a burnt inn, tower, farm, granary and windmill, the wrecks of carts, bare trees.
- **The Cradle of Tranquility:** blue woods, wisps, a lake, a keeper's statue, a moonwell, a ruined house.
- **Dae'gun:** open country, the Horde's fortress, war mill, burrows, watchtowers, great hall, spirit lodge, kennel and tauren tents, abandoned.
- **The Summit of Eternity:** a violet haze full of wisps; blue-leaved trees and violet pines; the elves' roost, ruined towers, a hunter's hall, moonwell and four ancients; **the World Tree in its lake**, its roots over the road; the raid's green door under its arch.
- **The ground is the zone's own,** every texel the Warcraft III tile standing for one of the client's ground textures, picked by the measured weights; its cliffs where the ground is steep.

The places are the Warcraft III buildings that stand for the client's, brought in from where it has them to where they can be seen from the road. The World Tree stands some 170 units (58 yards) from its place in the client, in its lake.

## Files

| File | What |
|---|---|
| `addon/AzerothKart/Zones.lua` | The course's data beside Felwood's (generated). |
| `addon/AzerothKart/Assets/Tracks/MountHyjal/Background1.tga` to `Background40.tga` | The ground a camera can show: 33.2 million texels (133 MB; 17 MB as the release package's BLPs); BGRA32, opaque. |
| `addon/AzerothKart/Assets/Tracks/MountHyjal/Canopy.tga` | The trees and the arches, 1024 × 2048 with alpha. |
| `addon/AzerothKart/Assets/Tracks/MountHyjal/Preview.tga` | The track screen's picture, 512 × 512. |
| `scripts/hyjal_survey.json` | The survey's numbers (ground weights, relief, water, placements). |
| [`mount_hyjal-overview.png`](mount_hyjal-overview.png) | Every picture in its place under the canopy, reduced 8× (960 × 608), for review. |
| [`mount_hyjal-review.png`](mount_hyjal-review.png) | The whole road and eight places at the race window's scale. |
| [`mount_hyjal-sources.txt`](mount_hyjal-sources.txt) | Every Warcraft III model and texture the pictures use, with placement counts. |

## Rebuilding

The survey (once, with the client; its output is checked in):

```
python scripts/wowcasc.py "%WOW%" extract KAL 782779=world/maps/kalimdor/kalimdor.wdt --product wowf
python scripts/wdt_tiles.py KAL/world/maps/kalimdor/kalimdor.wdt kalimdor 34..41 19..25
python scripts/wowcasc.py "%WOW%" extract KAL <the arguments it printed> --product wowf
python scripts/wow_map_survey.py KAL community-listfile.csv scripts/hyjal_survey.json --map kalimdor --origin 18488 12947 --size 7680 4864 --relief 0 0.2 --wide-relief --scale 3 --grid 8 --ground-inside
```

The pictures need these Warcraft III files (430, some 500 MB), and [Felwood's](felwood.md#rebuilding) and [Winterspring's](winterspring.md#rebuilding) beside them (`build_zone_tracks.py` lays out every zone before it paints one). With PyPy on two cores it took thirteen minutes, nine of them drawing each model once at every size and turn it is used in; a job needs some 4 GB of memory ([on a machine with 8](felwood.md#rebuilding)):

```
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:_de\.w3mod:(buildings/(nightelf/(ancientoflore|ancientofwind|ancientprotector|chimaeraroost|huntershall|moonwell)|orc/(beastiary|greathall|orcbarracks|spiritlodge|trollburrow|warmill|watchtower)|other/(elvenfishvillagebuildingruined[01]|fountainof(life|mana)|furbolghut2?|taurentent2?|tent[12]?))|doodads/(ashenvale/(plants/(ashenbush0|ashencattail|ashenshrooms)|props/(ashenhollowstump|ashenlogangled|ashenlogstraight|brazier|keeperstatue|sentinelstatue)|rocks/ashenrock|structures/(arockarch|ashenbrokencolumn|ashenrubble|ashenruinsblocks|worldtree))|barrens/props/barrens_bones|cityscape/(props/crystallamp|structures/(archway1|citybuildinglarge_0|citybuildingsmall(0_0|45_0|90_1))_ruined)|icecrown/rocks/icecrown_crystal|lordaeronsummer/(plants/(corn|grasstuft)|props/(brazier|haycartbroken|weapons)|structures/(farmscorched|granaryburned|innscorched|towerscorched|windmillburned)|terrain/barricade)|northrend/props/firepit|ruins/(plants/(ruins_flower|ruins_shrub|vinyplant)|props/ruinsbrazier)|terrain/(icecrowntree|lordaerontree|scorchedtree))|replaceabletextures/(lordaerontree|scorchedtree))/[a-z0-9_-]+(\.mdx|_diffuse[a-z_]*\.dds)$" WC3
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:terrainart/(ashenvale|felwood|lordaeronwinter)/" WC3
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course mount_hyjal --preview --jobs 2
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course mount_hyjal --check --jobs 2
python scripts/build_track_thumbs.py
```

- **`scripts/zone_layouts.py`,** from "Mount Hyjal" on: the route (`HY_ROUTE`), the bridges, the gates, the grid; the ground's tiles (`HY_GROUND`) and the rest of the painting; the stretches and their moods; the trees (`HY_TREES`) and what grows under them; the lamps, the wisps and the places.

## Provenance and rights

**Pictures:** Blizzard Entertainment's Warcraft III: Reforged, build 3.0.1.24371, from the owner's own install, read without modification by `scripts/wc3casc.py`, used under [ADR 0009](../../adr/0009-warcraft-iii-asset-reuse.md): [the sources list](mount_hyjal-sources.txt). Modifications: models posed and rendered as sprites with the project's light, shadows and lean (the pines, bushes, ferns, grass, flowers and crystals with their hues moved, buildings and stumps darkened); terrain atlases halved and shaded, picked and mixed by the generator, Ashenvale's cliff texture laid in strata over the steep ground; everything else painted by the generator (the water and slime, the road and ruts, the bridges' decks, rails and shadows, the light, the flames and wisps, the finish) and composited. The World Tree's risen roots and the raid's door are this project's own meshes.

**Layout and ground pattern:** measured from World of Warcraft's Mount Hyjal (Blizzard Entertainment) in the owner's own client, read without modification by `scripts/wowcasc.py`: numbers only (placements, heights, texture weights, water depths), no World of Warcraft file or picture is stored or shipped. A tracing of the zone's layout, as the battlegrounds' and Felwood's; recorded here for the release review.

**Author:** Blizzard Entertainment. **Redistribution rights are not established** and stay open for release review.
