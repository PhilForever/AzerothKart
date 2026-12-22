# Felwood (Road to Hyjal)

The first zone run, and the first course of a fifth cup, the Road to Hyjal: a **sprint** up the whole of Felwood on the zone's own road at its real length, south to north, from the Ashenvale border to Timbermaw Hold, through deep, dark woods. Great trees stand along both sides of the road and are drawn above the karts, so the road runs under their crowns. One run, eight gates, no fences: the karts keep full grip on the road and two kart lengths either side of it; between the trunks beyond, the ground is slow; past that the woods are shut. Two bridges cross brooks that are shut from bank to bank.

![Felwood: the whole road, south at the bottom, and six places on it at the race window's scale](felwood-review.png)

**Status:** version 1, by Claude (the addon's maintainer) on `claude/front-page`, registered for solo, two-player and party races with the flat courses' Physics12. **In version 1.1.0.** The owner looked at it in the live client on 2026-12-22 and asked for no change ([what that shows and what it does not](../../evidence/2026-12-22-release-1.1.0-in-the-client.md)). Point by point nothing is recorded: the canopy fading over the kart, the pictures' seams, memory and frame cost, the handling and the length in play are open ([checklist](../../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-felwood-check-proposed)). The picture above is put together from the shipped files as the game's code puts them together; it is not a screenshot.

## What the owner asked

Asked for new map ideas, the owner (2026-12-21): **"Any new map ideas? Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top Felwood is another one like that."** Then: **"Alright, lets make some maps. Start with Felwood. Bottom to top."**

The first version drew the zone at one unit to the yard, in two pictures: a run of 27 seconds, trees some 60 units across on a bare, bright valley floor. Shown it, the owner (2026-12-22): **"Nah, felwood road should be long. Trees big. It's literally the deep dark woods and the road through is long"**. This is the second version; the first was never released.

| Asked | Built |
|---|---|
| Felwood, just following the path | The zone's one road, traced on the client's own road texture from the Ashenvale border to Timbermaw Hold; the course's world is the zone itself. |
| Bottom to top | One run (`laps` 1): the grid is south of every gate, the finish north of every other. |
| "felwood road should be long" | Three units to the yard, as the battlegrounds: the road is as long as it is in the game, **15,968 units**. A test driver that keeps to the road's middle takes **about 78 seconds** (Alterac Valley's run, 8,232 units: 38). |
| "Trees big" | Great trees some 230 units across (the road is 104 wide, the race window shows 533 × 320) down both sides of the road, 208 of them, their crowns over its verge, and the woods packed behind them. |
| "the deep dark woods" | The light falls off a kart length from the road; the road is flecked by it and barred by the trees' shadows; mushrooms glow under the trunks. |
| A cup of such runs (his Hyjal idea) | A fifth cup, **Road to Hyjal**: Felwood was its first course, [Mount Hyjal](mount-hyjal.md) followed, and [Winterspring](winterspring.md) now stands before both. The cup's name is a proposal: his to change. |

## How it was made

`scripts/wow_map_survey.py` measures the zone (map `kalimdor`, tiles 31 to 37 by 17 to 26) from the owner's client files, read without modification by `scripts/wowcasc.py`. The numbers are in `scripts/felwood_survey.json`: the ground textures' weights, the terrain's height (0.2-yard steps, two bytes a texel) and the water's depth every eight units over 656 × 1424 texels, and 9,198 placements; no client file is copied. The course's world is the zone at **three units to the yard**: a placement at (px, pz) yards stands at X = (px − 17544) × 3, Y = (13939 − pz) × 3, over **5248 × 11392 units**. The wire carries places up to 11,663 units (`LiveProtocol.lua`, `Telemetry.lua`), so the zone fits at this scale and not at a larger one.

**No picture holds such a world,** and most of it is never on the screen: the karts keep to the road's corridor and the camera to the karts. So `scripts/zone_paint.py` works out from the passability grid which ground a camera can show, covers that with pictures of at most 1024 a side (`cover`: 32 of them, 45% of the world), and paints each on its own, 128 units wider than itself every way. The noise, the tiles' picks and the light go by the world's own coordinates, so two parts painted apart meet exactly.

The route follows the client's road (its `felwoodroad_s` texture: 99% of the traced way lies on it), traced over the survey by least cost, evened and cut into 104 control points (`FW_ROUTE`), its sharpest corners rounded (no bend is tighter than a radius of 180), straight across the two bridges, which stand where the client's own two bridges do.

The generators:

- `scripts/zone_paint.py` (new): the woods, the ground a camera can show and its pictures, the painting of one part, the gloom and the glows, the canopy's picture, the course's data.
- `scripts/battleground_paint.py`, `city_paint.py`: a part of a world can be painted by itself (`city_paint.WINDOW`); a street without a verge of its own (`packed` None); a bridge's brook is the zone's own water. `wc3render.py`: a tree's trunk without its leaves (`bare`).
- `scripts/battleground_sprint.py`: ground beyond a **corridor** shut, **deep water** shut, a course **without ice**, gates crossed **eastwards** (`x+`), a bridge's sides shut the corridor wide.
- `scripts/wow_map_survey.py`: `--scale`, `--grid` (units a texel), `--wide-relief`, `--ground-inside`.
- `scripts/wdt_tiles.py`: names a map's tiles for `wowcasc.py` from the map's own WDT.
- `build_zone_tracks.py` runs under CPython and, some six times faster, under PyPy (3.9 or later). The checked-in files are PyPy's; built again under CPython 3.13, `Zones.lua`, the canopy and the two ground pictures tried are the same to the byte. Build the battlegrounds with CPython: under PyPy some of Warsong Gulch's wall points come out differently.

## The course

**One run,** from the grid on the road just inside the Ashenvale border, facing up the road (north-west):

1. **North under the trees, then west past the Emerald Sanctuary:** gate *Emerald Sanctuary*, crossed westwards; Deadwood's huts south of the road.
2. **Over the first bridge** and north by the elven ruins: gate *Ruins of Constellas*.
3. **North past Jaedenar,** its demon gate and corrupted ancient west of the road: gate *Jaedenar*.
4. **Over the Bloodvenom River's bridge,** the falls' lake to the east: gate *Bloodvenom Falls*, just beyond it.
5. **North by Shatter Scar Vale:** gate *Shatter Scar Vale*.
6. **The road swings east:** gate *Jadefire Run*, crossed eastwards.
7. **East through Irontree Woods:** gate *Irontree Woods*, crossed eastwards.
8. **On past Talonbranch Glade and Felpaw Village, north to Timbermaw Hold:** the finish, *Timbermaw Hold*, before the hold's gate.

| Measure | Value |
|---|---|
| World | 5248 × 11392 units (one texel per unit), the zone at three units to the yard |
| The street | the road 52 either side of its middle; full grip to 112 (two kart lengths beyond the road's edge); no walls |
| Off the street | ground at grass speed between the trunks (`grassMap`, 8-unit cells, 656 × 1424), out to the corridor's edge |
| The run | 15,968 units of centerline (1,003 points), the route 492 points (every other, from the grid) |
| Gates | 8: *Emerald Sanctuary* (240 across), *Ruins of Constellas* (288), *Jaedenar* (240), *Bloodvenom Falls* (344), *Shatter Scar Vale* (296), *Jadefire Run* (296), *Irontree Woods* (296), *Timbermaw Hold* (224, the finish); the test driver crosses them at 14, 25, 32, 39, 47, 54, 66 and 78 seconds |
| Narrows | 2, the bridges: the karts' reach 42 over each deck and 24 units of road either side; the brook under each shut from bank to bank, the corridor wide |
| Ice | none |
| Heights | 0 (by the border) to 1,382 world units (461 yards, at Timbermaw Hold): the road climbs the whole way (inert) |

## How it plays

`Circuit.new` builds it from the generated `Zones.lua` (`Courses` geometry `circuit`, `source="Zones"`). It is an open course run once, as Alterac Valley, with the flat courses' Physics12.

- **The passability grid** (`grassMap`): a bit per 8-unit cell where a kart's centre may stand. Shut: ground further than **176 units from the road's middle** (the corridor: beyond it the woods are too thick to drive), ground steeper than 1.1 yards per yard, water deeper than 1.5 yards, every building's and rock's plan and each great tree's trunk (14 units), all grown by the karts' inset (18); the two brooks; the world's edge. Always open: the street's grip (but under a building). 69,948 of 934,144 cells are open. In the file each row is written without its empty ends (`grid` puts them back).
- **The bridges:** a kart crosses on the deck or not at all. The brook is shut from one bank to the other right across the corridor, and the road leads straight onto the deck.
- **Gates** are straight cuts across the open ground near each place, wall to wall; the generator shuts each gate's cells and floods the grid to check no way leads round it.
- **The heights** (`elevation`, inert, [ADR 0015](../../adr/0015-track-elevation.md)), one per centerline point: drawn, not felt.
- **The scenery stands in the way where it should:** buildings, ruins, rocks and the great trees' trunks are in the grid; bushes, mushrooms, thorns and stumps are not.
- **Off the street** the HUD says "Undergrowth".
- Collision comes from the generated data, never from a pixel.

**Times stay on the player's own board, for now.** The score exchange greets with a fixed row of fifteen slots, fourteen of them the released courses' boards, and a 1.0.0 client refuses any other count: a fifteenth course cannot be added to it without cutting 1.0.0 players off from every board. So Felwood's times are saved as every course's are (`AzerothKartDB.highscores`), shown on its board ("Saved on this computer | Not shared with other players yet"), and a best is placed and celebrated on that board ("#1 of 1 on your own board"); they are not sent. `ScoreSync.Carries(trackId)` says which boards travel. Sharing Felwood's needs a message of its own that 1.0.0 ignores: not built.

**Racing it with others needs this version on every client.** Felwood has its codes on the wire (the two-player invitation's `F`, the party room's fifteenth track), appended so that no other course's code moves. A racer still on 1.0.0 reads neither a Felwood invitation nor a party room's notices while its host has Felwood chosen (measured with 1.0.0's own files: its decoders refuse both, and read every other course's as before). In a room, such a member's client takes the host for gone after 13 seconds.

## Rendering

All of it reads the simulation's copied state and writes none of it.

- **The ground:** `Background1.tga` to `Background32.tga`, each at most 1024 a side, a box of the world (`Zones.felwood.tiles`; `Courses` makes the course's `tiles` from it, the files named after its `background`). Drawn as Alterac Valley's bands are, from the same pool, now of forty; only the pictures the camera is over are placed.
- **The canopy:** `Canopy.tga` (1024 × 1024) holds sixteen great trees; `Zones.felwood.canopy` says which stands where. `UI.lua` draws those near the camera above every kart, from a pool of twenty-four textures at the roofs' sublevel (at most thirteen show at once from anywhere a kart can stand), from the north down, so that what stands nearer covers what stands behind it, wherever the road turns. **A tree fades to three tenths** as the player's kart comes under its crown (`Presentation.canopyAlpha`) and comes back as it leaves. The crowns stay off the road itself: the nearest leaf is 55 units or more from its middle. Another racer under a crown the player is not under is hidden by it, as under Warsong Gulch's roofs.
- **`Preview.tga`** (512 × 512): a 1024-square part of the road under its trees, for the track screen.
- **No guiding arrow:** the road is the way. The reviewed route stays in the data for the tests.
- **Gate markers** are the existing pool (eight of eight): braziers with a fel-green light (`Presentation.GATE_STYLES.felwood`), the trees kept clear of them and their light painted on the ground.

## Look

- **The great trees** are Warcraft III's Ashenvale canopy trees, the tallest it has, and its big forest trees, in Felwood's own bark and leaves, the leaves moved from the texture's teal to dark green, olive, a sick yellow-green and, here and there, rust. Down both sides of the road one stands every 112 to 156 units, closer south of the road where only the tops of the crowns show, as near as its crown may come (58 to 94 units from the road's middle, drawn for each); then one to every 118-unit square, as far as the camera can see.
- **The gloom:** the ground's light falls from the road's to two thirds at the verge and a third under the trees, its tone going green; the road is flecked by the sun and crossed by the trees' shadows. The trees behind the first row darken with it.
- **The ground is the zone's own:** every texel the Warcraft III tile standing for one of the client's ground textures (Felwood's grass, leaves, vines, dirt, rock and poison; Ashenvale's for Nightsong Woods at the south; Lordaeron's winter snow for Winterspring's edge), picked by the measured weights; under the trees Felwood's vines in clumps; its cliff texture where the ground is steeper than about a yard per yard.
- **The street:** a dirt road down its middle (104 wide, ragged soft edges, two worn ruts); its verge is the forest's own floor.
- **Water** by the client's measured depth, in a murky green that keeps some light; beside the road it holds a bank's width off. The bridges: a deck of planks, wooden rails and posts, their shadow on the brook.
- **Light under the trees:** mushrooms' blue-green, the camps' fires, moonwells, and Jaedenar's and the gates' fel green.
- **The places,** as the Warcraft III buildings that stand for them, brought in from where the client has them to where they can be seen from the road: the Emerald Sanctuary (a bear den, a tent, a moonwell), the Deadwood furbolgs' huts, Jaedenar (a demon gate for Shadow Hold, a corrupted ancient of war, a corrupted moonwell), Bloodvenom Post (a tauren tent and totem), Irontree Woods (a corrupted tree of life), Talonbranch Glade (an ancient of wind and a moonwell), Felpaw Village's huts, and Timbermaw Hold (a cave gate and two huts).
- **The forest floor:** mushrooms, bushes, thorns, stumps and logs by chance; rocks, ruined columns and mushrooms where the client has its own.
- **The finish:** a chequered band across Timbermaw Hold's gate's line.

## Files

| File | What |
|---|---|
| `addon/AzerothKart/Zones.lua` | The course's data (generated, 107 KB): open centerline, `laps` 1, narrows, gates, spawn, heights, route and `routeGates`, `grassMap`, `tiles`, `canopy`. |
| `addon/AzerothKart/Assets/Tracks/Felwood/Background1.tga` to `Background32.tga` | The ground a camera can show: 256 to 1024 a side, 26.6 million texels (106 MB; 13 MB as the release package's BLPs); BGRA32, opaque. |
| `addon/AzerothKart/Assets/Tracks/Felwood/Canopy.tga` | The sixteen great trees, 1024 × 1024 with alpha. |
| `addon/AzerothKart/Assets/Tracks/Felwood/Preview.tga` | The track screen's picture, 512 × 512. |
| `scripts/felwood_survey.json` | The survey's numbers (ground weights, relief, water, placements). |
| [`felwood-overview.png`](felwood-overview.png) | Every picture in its place under the canopy, reduced 8× (656 × 1424), for review. |
| [`felwood-review.png`](felwood-review.png) | The whole road and six places at the race window's scale. |
| [`felwood-sources.txt`](felwood-sources.txt) | Every Warcraft III model and texture the pictures use, with placement counts. |

## Rebuilding

The survey (once, with the client; its output is checked in). A continent's tiles are named from its own WDT:

```
python scripts/wowcasc.py "%WOW%" extract KAL 782779=world/maps/kalimdor/kalimdor.wdt --product wowf
python scripts/wdt_tiles.py KAL/world/maps/kalimdor/kalimdor.wdt kalimdor 31..37 17..26
python scripts/wowcasc.py "%WOW%" extract KAL <the arguments it printed> --product wowf
python scripts/wow_map_survey.py KAL community-listfile.csv scripts/felwood_survey.json --map kalimdor --origin 17544 13939 --size 5248 11392 --relief 0 0.2 --wide-relief --scale 3 --grid 8 --ground-inside
```

The pictures need these Warcraft III files, and [Mount Hyjal's](mount-hyjal.md#rebuilding) and [Winterspring's](winterspring.md#rebuilding) beside them (the builder lays out every zone before it paints one), then build (about five minutes with PyPy on two cores; much longer with CPython):

```
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:(buildings/(demon/(corruptedancientofwar|corruptedmoonwell|corruptedtreeoflife|demongate)|nightelf/(ancientofwind|bearden|moonwell)|orc/taurentotem|other/(furbolghut|furbolghut2|taurentent))/|doodads/(ashenvale/plants/ashencanopytree|dungeon/terrain/cavegate|felwood/(plants/(felwood_thorns|felwoodbush|felwoodshrooms)|props/(felwoodhollowstump|felwoodlogangled|felwoodlogstraight)|rocks/felwoodrock|structures/(felwoodbrokencolumn|felwoodrubble|felwoodruinsblocks))|terrain/ashentree)/)" WC3
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:(terrainart/(felwood|ashenvale|lordaeronwinter)/|replaceabletextures/(ashenvaletree|northrendtree|splats)/|textures/)" WC3
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course felwood --preview --jobs 2
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course felwood --check --jobs 2
python scripts/build_track_thumbs.py
```

(`--jobs` needs a system that can fork, not Windows, and some 4 GB of memory a job. Without it, one picture at a time. On a machine with 8 GB: one zone at a time (`--course`), and one job unless the drawn models are kept from an earlier run (`CITY_SPRITE_CACHE=` a folder); Mount Hyjal is too big for two even then. A job killed for memory leaves the run waiting for it without end.)

- **`scripts/zone_layouts.py`:** Felwood: the route's control points on the real road (`FW_ROUTE`), the two bridges, the street's widths, the corridor, the gates (each a place and the axis it is cut along), the grid; the passability rules (`FELWOOD["maps"]`); the painting data (the ground's tiles, relief, cliffs, water, the street, the bridges, the gloom, the preview); the great trees (`FW_TREES`), how the woods are grown (`FELWOOD["woods"]`) and the places (`FELWOOD["landmarks"]`).
- **`scripts/build_zone_tracks.py`:** builds `Zones.lua` and the pictures with `zone_paint.py`.

## Provenance and rights

**Pictures:** Blizzard Entertainment's Warcraft III: Reforged, build 3.0.1.24371, from the owner's own install, read without modification by `scripts/wc3casc.py`, used under [ADR 0009](../../adr/0009-warcraft-iii-asset-reuse.md): [the sources list](felwood-sources.txt). Modifications: models posed and rendered as sprites with the project's light, shadows and lean (the trees and bushes in Felwood's replaceable bark and leaves, their hues moved); terrain atlases halved and shaded, picked and mixed by the generator, Felwood's cliff texture laid in strata over the steep ground; everything else painted by the generator (the water, the road and ruts, the bridges' decks, rails and shadows, the gloom and the glows, the finish) and composited.

**Layout and ground pattern:** measured from World of Warcraft's Felwood (Blizzard Entertainment) in the owner's own client, read without modification by `scripts/wowcasc.py`: numbers only (placements, heights, texture weights, water depths), no World of Warcraft file or picture is stored or shipped. A tracing of the zone's layout, as the battlegrounds'; recorded here for the release review.

**Author:** Blizzard Entertainment. **Redistribution rights are not established** and stay open for release review.
