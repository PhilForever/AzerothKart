# Felwood (Road to Hyjal)

The first zone run, and the first course of a fifth cup, the Road to Hyjal: a **sprint** up the whole of Felwood on the zone's own road, south to north, from the Ashenvale border to Timbermaw Hold. Measured from the owner's own World of Warcraft Forever client as the battlegrounds were. One run, eight gates, no fences: the karts keep full grip a few kart lengths either side of the road and run on, slowed, through the undergrowth to the valley's steep sides; two bridges cross brooks that are shut from bank to bank.

![Felwood: the whole zone, south at the bottom, and four places at the game's scale](felwood-review.png)

**Status:** version 1, by Claude (the addon's maintainer) on `claude/front-page`, registered for solo, two-player and party races with the flat courses' Physics12. **NOT RUN in the client:** its look, its two pictures' seam, memory and frame cost, its handling and its length in play are all unchecked ([checklist](../../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-felwood-check-proposed)).

## What the owner asked

Asked for new map ideas, the owner (2026-12-21): **"Any new map ideas? Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top Felwood is another one like that."** Then: **"Alright, lets make some maps. Start with Felwood. Bottom to top."**

| Asked | Built |
|---|---|
| Felwood, just following the path | The zone's one road, traced on the client's own road texture from the Ashenvale border to Timbermaw Hold; the course's world is the zone itself. |
| Bottom to top | One run (`laps` 1) of 5,451 units from the picture's south edge to its north: the grid is south of every gate, the finish north of every other. About 27 seconds at the karts' top speed of 200, more with the bends (Alterac Valley's run is 8,232 units). |
| A cup of such runs (his Hyjal idea) | A fifth cup, **Road to Hyjal**, with Felwood its first course. Winterspring and Mount Hyjal, the road's next two legs, are not built. The cup's name is a proposal: his to change. |

## How it was made

`scripts/wow_map_survey.py` measures the zone (map `kalimdor`, tiles 31 to 37 by 17 to 26) from the owner's client files, read without modification by `scripts/wowcasc.py`. The numbers are in `scripts/felwood_survey.json`: 45 ground textures' weights, the terrain's height (0.2-yard steps, two bytes a texel) and the water's depth every four units over 512 × 1024 texels, and 12,603 placements; no client file is copied. The course's world is the zone at **one unit to the yard**: a placement at (px, pz) yards stands at X = px − 17394, Y = 14034 − pz, over **2048 × 4096 units**.

**Why one unit to the yard** (the battlegrounds are three): the road swings 1,528 yards from its westmost point (north of the Bloodvenom River) to its eastmost (Timbermaw Hold). A picture is at most 2048 a side and a course's pictures are bands the full width of its world, so one unit to the yard is the largest whole scale the road fits. The zone is therefore drawn small against the karts: the road is 104 units wide for the karts' sake, where the client's is about eight yards. The alternative, not built, is the road in legs at a larger scale.

The route follows the client's road (its `felwoodroad_s` texture: 97% of the traced way lies on it), traced over the survey by least cost and smoothed into 56 control points (`FW_ROUTE`), made straight across the two bridges, which stand where the client's own two bridges do.

The shared generators took these additions, all off unless a course asks for them (the three battlegrounds' data and pictures rebuild byte for byte under them: [the test plan](../../TEST_PLAN.md#felwood-and-the-road-to-hyjal-claudefront-page-2026-12-22)):

- `wow_map_survey.py`: `--scale` (units to the yard; 3 before), `--wide-relief` (two bytes a height: the zone spans 1,592 yards of height, the battlegrounds a few hundred), `--ground-inside` (only the ground textures used inside the world are listed: a continent's tiles reach far past it); and only the world's chunks are weighed, which a continent's tiles need for memory. Re-run with the changed tool, Alterac Valley's survey holds the same 19 ground planes, heights, water and placements as the checked-in one, and Felwood's is the checked-in file byte for byte.
- `battleground_sprint.py`: a **corridor** (`maps.corridor`: ground further than this from the road's middle is shut), **deep water** shut (`maps.water`), a course **without ice**, gates crossed **eastwards** (`x+`), and a bridge's sides shut the corridor wide.
- `battleground_paint.py`: the survey's own scale in the relief and the cliffs; the street's light evened (`flatten`); water grown round (`water.grow`); the undergrowth at the corridor's edge (`thicket`); a bridge over a **brook** (`river`) with a deck of **planks**; a preview of the **whole** world.
- `scripts/wdt_tiles.py` (new): names a map's tiles for `wowcasc.py` from the map's own WDT.

## The course

**One run,** from the grid on the road just inside the Ashenvale border, facing up the road (west-north-west):

1. **North-west past the Emerald Sanctuary:** gate *Emerald Sanctuary*, crossed westwards.
2. **Over the first bridge** and north by the elven ruins: gate *Ruins of Constellas*.
3. **North past Jaedenar,** its demon gate and corrupted ancients west of the road: gate *Jaedenar*.
4. **Over the Bloodvenom River's bridge:** gate *Bloodvenom Falls*, just beyond it.
5. **North by Shatter Scar Vale:** gate *Shatter Scar Vale*.
6. **The road swings east:** gate *Jadefire Run*, crossed eastwards.
7. **East through Irontree Woods:** gate *Irontree Woods*, crossed eastwards.
8. **North-east past Talonbranch Glade and Felpaw Village to Timbermaw Hold:** the finish, *Timbermaw Hold*, before the hold's gate.

| Measure | Value |
|---|---|
| World | 2048 × 4096 units (one texel per unit), the zone at one unit to the yard |
| The street | the road 52 either side of its middle; full grip to 145 (three kart lengths beyond the road's edge); no walls |
| Off the street | open ground at grass speed (`grassMap`, 8-unit cells, 256 × 512), out to the natural walls and the corridor's edge |
| The run | 5,451 units of centerline (331 points), the route 159 points (every other) |
| Gates | 8: *Emerald Sanctuary* (248 across), *Ruins of Constellas* (360), *Jaedenar* (248), *Bloodvenom Falls* (256), *Shatter Scar Vale* (328), *Jadefire Run* (504), *Irontree Woods* (344), *Timbermaw Hold* (240, the finish) |
| Narrows | 2, the bridges: the karts' reach 42 over each deck and 24 units of road either side; the brook under each shut from bank to bank, the corridor wide |
| Ice | none |
| Heights | 0 (by the border) to 459 world units (459 yards, at Timbermaw Hold): the road climbs the whole way (inert) |

## How it plays

`Circuit.new` builds it from the generated `Zones.lua` (`Courses` geometry `circuit`, `source="Zones"`: a circuit's data comes from `Battlegrounds.lua` or from the file its `source` names). It is an open course run once, as Alterac Valley, with the flat courses' Physics12.

- **The passability grid** (`grassMap`): a bit per 8-unit cell where a kart's centre may stand. Shut: ground steeper than 1.1 yards per yard (the survey's terrain evened twice), water deeper than 1.5 yards, every building's and rock's plan and each tree's trunk (7 units), all grown by the karts' inset (18); ground further than **300 units from the road's middle** (the corridor: beyond it the wood is too thick to drive); the two brooks; the world's edge. Always open: the street's grip (but under a building). 25,643 of 131,072 cells are open, nearly all of them the street: the valley's sides are steep, and only pockets of slow ground lie open beyond the grip.
- **The bridges:** a kart crosses on the deck or not at all. The brook is shut from one bank to the other right across the corridor (so no way leads round a bridge), and the road leads straight onto the deck: a kart that keeps to the road crosses.
- **Gates** are straight cuts across the open ground near each place, wall to wall; the generator shuts each gate's cells and floods the grid to check no way leads round it.
- **The heights** (`elevation`, inert, [ADR 0015](../../adr/0015-track-elevation.md)), one per centerline point: drawn, not felt.
- **The scenery stands in the way where it should:** buildings, ruins, rocks and tree trunks are in the grid; bushes, mushrooms, thorns and stumps are not. Scenery from the survey that would be drawn over the street, stands in the client's water or in a brook is left out of both the picture and the grid (122 pieces).
- **Off the street** the HUD says "Undergrowth".
- Collision comes from the generated data, never from a pixel.

**Times stay on the player's own board, for now.** The score exchange greets with a fixed row of fifteen slots, fourteen of them the released courses' boards, and a 1.0.0 client refuses any other count: a fifteenth course cannot be added to it without cutting 1.0.0 players off from every board. So Felwood's times are saved as every course's are (`AzerothKartDB.highscores`), shown on its board ("Saved on this computer | Not shared with other players yet"), and a best is placed and celebrated on that board ("#1 of 1 on your own board"); they are not sent. `ScoreSync.Carries(trackId)` says which boards travel. Sharing Felwood's needs a message of its own that 1.0.0 ignores: not built.

**Racing it with others needs this version on every client.** Felwood has its codes on the wire (the two-player invitation's `F`, the party room's fifteenth track), appended so that no other course's code moves. A racer still on 1.0.0 reads neither a Felwood invitation nor a party room's notices while its host has Felwood chosen (measured with 1.0.0's own files: its decoders refuse both, and read every other course's as before). In a room, such a member's client takes the host for gone after 13 seconds.

## Rendering

All of it reads the simulation's copied state and writes none of it.

- **Two pictures:** `Background1.tga` (the south half) and `Background2.tga` (the north), 2048 × 2048 each, bands of the world from south to north (`Courses` `tiles`), drawn as Alterac Valley's four are; the first is the course's `background`.
- **`Preview.tga`** (256 × 512): the whole run from above, bottom to top, for the track screen (shown 160 × 320, as Warsong Gulch's).
- **No guiding arrow:** the road is the way. The reviewed route stays in the data for the tests.
- **Gate markers** are the existing pool (eight of eight): braziers with a fel-green light (`Presentation.GATE_STYLES.felwood`).

## Look

- **The ground is the zone's own:** every texel the Warcraft III tile standing for one of the client's 45 ground textures (Felwood's grass, leaves, vines, dirt, rock and poison; Ashenvale's for Nightsong Woods at the south; Lordaeron's winter snow and rock for Winterspring's edge by Timbermaw Hold), picked by the measured weights; lit by the relief from the north-west, the hollows darker.
- **Cliffs** where the ground is steeper than about a yard per yard, which is most of the picture: Felwood's cliff texture laid in strata, a mossy brink at their top. The road runs in a narrow valley between them.
- **The street:** a pale dirt road down its middle (about 104 wide, ragged soft edges, two worn ruts), trodden earth out to the grip's edge, both in their tiles' plain variations (no stones or tufts); the relief's light on it evened, since the valley's sides are steep under it.
- **The bridges:** a deck of planks along the karts' lane with wooden rails and posts; the brook from bank to bank in the zone's murky green, its banks wandering, darker in midstream, the bridge's shadow on it, thinning out under the trees at the corridor's edge. The banks are drawn a kart's half length inside the shut band, so a kart's nose stops at the water.
- **Water** elsewhere (the client's ponds and brooks) by its measured depth, in the same green.
- **The places,** as the Warcraft III buildings that stand for them, at the client's places: the Emerald Sanctuary (a bear den, a tent, a moonwell), the Deadwood furbolgs' huts, Jaedenar (a demon gate for Shadow Hold, a corrupted ancient of war, a corrupted ancient protector, a corrupted moonwell), Bloodvenom Post (a tauren tent and totem), Irontree Woods (a cave gate and a corrupted tree of life), Talonbranch Glade (an ancient of wind and a moonwell), Felpaw Village's huts, and Timbermaw Hold (a cave gate and a hut); a cave gate at the south for the tunnel from Ashenvale.
- **The client's scenery** where its map has it, thinned: Felwood's trees (Warcraft III's Ashenvale trees in Felwood's own bark and leaves, tinted a sick yellow-green; greener for Ashenvale's; Northrend's bare pines by Timbermaw Hold), mushrooms, bushes, thorns, rocks, ruined columns and stumps; a line of trees at the corridor's edge.
- **The finish:** a chequered band across Timbermaw Hold's gate's line.

## Files

| File | What |
|---|---|
| `addon/AzerothKart/Zones.lua` | The course's data (generated): open centerline, `laps` 1, narrows, gates, spawn, heights, route and `routeGates`, `grassMap`. |
| `addon/AzerothKart/Assets/Tracks/Felwood/Background1.tga`, `Background2.tga` | The zone from above in two bands south to north: 2048 × 2048 (16,777,234 bytes) each; BGRA32, opaque. |
| `addon/AzerothKart/Assets/Tracks/Felwood/Preview.tga` | The whole zone, reduced 8× (256 × 512), for the track screen; 524,306 bytes. |
| `scripts/felwood_survey.json` | The survey's numbers (ground weights, relief, water, placements). |
| [`felwood-overview.png`](felwood-overview.png) | The whole zone, reduced 8× (256 × 512), for review. |
| [`felwood-review.png`](felwood-review.png) | The zone and the course at the game's scale: the grid, the two bridges and the finish. |
| [`felwood-sources.txt`](felwood-sources.txt) | Every Warcraft III model and texture the pictures use, with placement counts. |

## Rebuilding

The survey (once, with the client; its output is checked in). A continent's tiles are named from its own WDT:

```
python scripts/wowcasc.py "%WOW%" extract KAL 782779=world/maps/kalimdor/kalimdor.wdt --product wowf
python scripts/wdt_tiles.py KAL/world/maps/kalimdor/kalimdor.wdt kalimdor 31..37 17..26
python scripts/wowcasc.py "%WOW%" extract KAL <the arguments it printed> --product wowf
python scripts/wow_map_survey.py KAL community-listfile.csv scripts/felwood_survey.json --map kalimdor --origin 17394 14034 --size 2048 4096 --relief 0 0.2 --wide-relief --scale 1 --ground-inside
```

The pictures need these Warcraft III files, then build (about ten minutes):

```
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:(buildings/(demon/(corruptedancientofwar|corruptedancientprotector|corruptedmoonwell|corruptedtreeoflife|demongate)|nightelf/(ancientofwind|bearden|moonwell)|orc/taurentotem|other/(furbolghut|furbolghut2|taurentent))/|doodads/(dungeon/terrain/(cavegate|cavegate2)|felwood/(plants/(felwood_thorns|felwoodbush|felwoodshrooms)|props/felwoodhollowstump|rocks/felwoodrock|structures/(felwoodbrokencolumn|felwoodrubble|felwoodruinsblocks))|terrain/(ashentree|northrendtree))/)" WC3
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:(terrainart/(felwood|ashenvale|lordaeronwinter)/|replaceabletextures/(ashenvaletree|northrendtree|splats)/|textures/)" WC3
python scripts/build_zone_tracks.py --wc3 WC3 --preview
python scripts/build_zone_tracks.py --wc3 WC3 --check
python scripts/build_track_thumbs.py
```

- **`scripts/zone_layouts.py`:** Felwood: the route's control points on the real road (`FW_ROUTE`), the two bridges, the street's widths, the corridor, the gates (each a place and the axis it is cut along), the grid; the passability rules (`FELWOOD["maps"]`); the painting data (the ground's tiles, relief, cliffs, water, the street's surfaces, the bridges, the two tiles, the preview); the scenery by hand (the places' buildings, `FW_PROPS`), from the survey (`_fw_dressing`, by the client's model names, `FW_KINDS`) and at the corridor's edge (`_fw_thicket`).
- **`scripts/build_zone_tracks.py`:** builds `Zones.lua` and the pictures with the battlegrounds' own generators (`battleground_sprint.sprint_geometry`, `validate_sprint`, `battleground_paint.build`).

## Provenance and rights

**Pictures:** Blizzard Entertainment's Warcraft III: Reforged, build 3.0.1.24371, from the owner's own install, read without modification by `scripts/wc3casc.py`, used under [ADR 0009](../../adr/0009-warcraft-iii-asset-reuse.md): [the sources list](felwood-sources.txt). Modifications: models posed and rendered as sprites with the project's light, shadows and lean (the trees with Felwood's and Northrend's replaceable bark and leaves, tinted); terrain atlases halved and shaded, picked and mixed by the generator (the street's in their plain variations), Felwood's cliff texture laid in strata over the steep ground; everything else painted by the generator (the water and the brooks, the roads and ruts, the bridges' decks, rails and shadows, the undergrowth, the finish) and composited.

**Layout and ground pattern:** measured from World of Warcraft's Felwood (Blizzard Entertainment) in the owner's own client, read without modification by `scripts/wowcasc.py`: numbers only (placements, heights, texture weights, water depths), no World of Warcraft file or picture is stored or shipped. A tracing of the zone's layout, as the battlegrounds'; recorded here for the release review.

**Author:** Blizzard Entertainment. **Redistribution rights are not established** and stay open for release review.
