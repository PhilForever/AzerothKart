# Winterspring (Road to Hyjal)

The first of the Road to Hyjal: a **sprint** from the flight path outside Everlook, round the goblins' town and south down the snow road, past Ice Thistle Hills and Owl Wing Thicket, over the bridge of rock that spans Frostwhisper Gorge, out of the snow into the burnt Darkwhisper Gorge, and from one of its canyons to the next through the tunnels between them. The finish is inside the last tunnel, the one [Mount Hyjal](mount-hyjal.md)'s run comes out of. One run, eight gates, one bridge, five tunnels. It is a zone run of [Felwood](felwood.md)'s kind, by the same rules and the same generator; what is the same is described there.

![Winterspring: the whole road at the left, north at the top, and eight places on it at the race window's scale](winterspring-review.png)

**Status:** version 1, by Claude (the addon's maintainer) on `claude/front-page`, in 1.2.0 (2026-12-22); **in 1.2.1 (prepared 2026-12-23) with Everlook as it is**, where 1.2.0 had igloos, a stall and racing signs along the road. The road, its length and its finish are the same, so the course keeps its version and times set on 1.2.0 stand. Registered for solo, two-player and party races with the flat courses' Physics12. **In the client:** the owner drove 1.2.0's to its finish on 2026-12-23 and saw that Everlook was wrong ([what is known of that run](../../evidence/2026-12-23-release-1.2.0-in-the-client.md)); **nothing of 1.2.1's is run.** Its look otherwise (how bright the snow and how dark the tunnels are on a real screen, the rock over a tunnel fading as a kart goes in), its pictures' seams, memory and frame cost, its handling and its length in play are not reported on ([checklist](../../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-winterspring-check-proposed)). The picture above is put together from the shipped files as the game's code puts them together; it is not a screenshot.

## What the owner asked

The owner (2026-12-22), with his line drawn on the zone's map: **"get started on Winterspring. Let's make it start at the flightpath outside Everlook, then down to Darkwhisper Gorge, ending in the tunnel at the end into hyjal. Add it at the top of Joruney to hyjal in the map selection. Stick to the theme as well."**

| Asked | Built |
|---|---|
| "start at the flightpath outside Everlook" | The grid stands on the road north-west of the town's gate, where the client has its Horde flight path: a wind riders' roost on the left, a goblin racing banner over the start. |
| "then down to Darkwhisper Gorge" | The zone's own road south, traced over the client's map; over Frostwhisper Gorge by the natural bridge the client has there. |
| "ending in the tunnel at the end into hyjal" | The finish, *Hyjal Tunnel*, is inside the last tunnel, 190 units from its mouth; the road runs on beyond it toward the light from Hyjal's side. |
| His line through the gorge | The client's gorge has two ways from its second canyon to its fifth. His line runs nearer the northern one, under the serpent's bones: that one is built. |
| "at the top of [the Road to Hyjal] in the map selection" | First of the cup's three, on the track screen, on the board and round the Track button. |
| "Stick to the theme" | Winterspring's snow, pines, yetis and owlbears, its goblins and its elves' ruins, then the burnt gorge's ash, bones and violet braziers; painted as the cup's other two. |

**Everlook** (2026-12-23), with a picture of the town, after version 1.2.0: **"Wrong structures for Everlook, and they should only be on the right side. It's literally a steamwheedle cartel city is it not? something like that, with walls all around it. It's snowy and we should see everlook wall and some buildings and entrance on the right hand side, and only a flight path on the outside somewhere at the start line. Remove the advert signs and remove buildings outside of the wall, look at the image"**

| Asked | Built |
|---|---|
| "walls all around it", "on the right side" | A wall of plaster under snow, round posts with caps of orange wood between its stretches, all round the town, in the bend on the right of the start. The karts cannot pass it. |
| "entrance on the right hand side" | The gate, two leaves of iron and crossed copper between stout posts under a great log, lit, a trodden way from the road to it. |
| "some buildings" | Inside the wall only: five round huts and a large round house of ice blocks under violet cloth, the four-sided inn, the workshop with a sign on a crane's arm, two blue stalls, pines. |
| "only a flight path on the outside" | The wind riders' roost and one of them, on the left by the start line. |
| "Remove the advert signs", "remove buildings outside of the wall" | All four signs, both igloos, the munitions store, the stall, the second nest, the snowmen, and the zeppelin farther down the road are gone. |

## How it was made

`scripts/wow_map_survey.py` measures the zone (map `kalimdor`, tiles 38 to 43 by 17 to 25) from the owner's client files, read without modification by `scripts/wowcasc.py`. The numbers are in `scripts/winterspring_survey.json`: the ground textures' weights, the terrain's height and the water's depth every eight units over 480 × 1024 texels, and 4,383 placements; no client file is copied. A placement at (px, pz) yards stands at X = (px − 20888) × 3, Y = (12864 − pz) × 3, over **3840 × 8192 units**.

**The route** follows the client's path (its `winterspringdirt` texture, in the gorge its `burningsteppsspireroad`), traced over the survey by least cost, evened, its corners opened to a radius of 117 or more, straight over the bridge and through the tunnels, and cut into 95 control points (`WS_ROUTE`). The bridge and the tunnels stand where the client's do.

**What is new in the generator** (`scripts/zone_paint.py` unless said), none of it changing another course's files:

- **A road need not keep to the terrain.** It may run through the rock (`burrows`): the ground's picture shows the way inside, wall to wall, dark between its mouths; the rock over it, cut from the same ground painted without the road, with stones on it and the arches at its mouths, is a piece of the canopy, so it hides the way until the player's kart goes in under it. A tunnel may lead out of the world, as the last does; the lights inside one stay between its walls.
- **A bridge of rock over a gulf** (`causeways`, `chasms`): snow worn to the stone, a ragged brink with a dark flank, stones along both edges; the ground far below in a blue haze with mist drifting over it, what stands down there small, the bridge's shadow on it.
- **Snow that ends** (`packed`, its `share` by the stretch): the street's hard-driven snow, and snow blown over the road itself between its ruts, give way to ash where the country does, and the road's dirt to burnt dirt (`battleground_paint.py`).
- **A road that runs south:** a gate may be crossed southwards (five of this road's are), and a gate's place is where the road crosses its line the gate's own way (`battleground_sprint.py`): this road crosses one of them three times.
- **A canopy sheet that is nearly full** is packed by trying orders until one fits (here 85% of 1024 × 2048).
- **A walled town** (`WS_WALL` in `zone_layouts.py`: the wall's corners, its gate first). The client's town is at this bend: its wall of four lobes with the gate in the west, three small igloos, a large round one, the square inn and a workshop with a sign on an arm, measured from its own files (numbers only). Here it is half as large again, so that a hut is more than a kart; its west and south walls stand in from the client's to leave the street its grip; its gate is turned from the west to the south-west, because a wall that faces west shows this camera only its top; its houses stand near the walls the road passes. `mounds` levels the hill under it, `courts` lays trodden snow inside and lights it as if it lay by the road, `paths` are the ways trodden to the gate and through the town. Off unless a layout asks.
- `city_meshes.py`: this project's own pieces, for what Warcraft III has no model of: the town (`town_wall`, `town_post`, `town_gate`, `town_hut`, `town_hall`, `town_inn`, `town_workshop`, `town_stall`), in plaster, ice blocks, snow, and the goblin laboratory's iron, copper and wood; and a great serpent's spine and ribs (`spine_arch`).

## The course

**One run,** from the grid by the wind riders' roost, facing down the road (south, a little west):

1. **Under the goblins' chequered banner** and along Everlook's wall on the right: gate *Everlook*, crossed southwards, just before the town's own gate.
2. **A long left turn below the town** and south-east onto the snow road, between tall pines: gate *Ice Thistle Hills*, crossed southwards between two yetis, and on under an arch of ice.
3. **South-west into the dusk of Owl Wing Thicket:** gate *Owl Wing Thicket*, then a trappers' camp and two owlbears.
4. **Over Frostwhisper Gorge:** the bridge of rock, narrow and without rails: gate *Frostwhisper Gorge*, in the middle of it.
5. **Through what the frost left of an elven town,** and down out of the snow: gate *Darkwhisper Gorge*.
6. **Under the first broken gate and through the first tunnel,** then sharp west: gate *The Broken Gate*, crossed westwards, under the second.
7. **North through the second tunnel,** round under a dead serpent's ribs: gate *The Serpent's Spine*, and back south through the third.
8. **West through the fourth tunnel** to the last canyon and into the mountain: the finish, *Hyjal Tunnel*.

| Measure | Value |
|---|---|
| World | 3840 × 8192 units (one texel per unit), the zone at three units to the yard |
| The street | the road 52 either side of its middle; full grip to 112 (two kart lengths beyond the road's edge); no walls |
| Off the street | ground at grass speed (`grassMap`, 8-unit cells, 480 × 1024), out to 176 from the road's middle |
| The run | 11,206 units of centerline (713 points), the route 354 points (every other, from the grid) |
| Gates | 8: *Everlook* (280 across, to the town's wall), *Ice Thistle Hills* (352), *Owl Wing Thicket* (336), *Frostwhisper Gorge* (136), *Darkwhisper Gorge* (224), *The Broken Gate* (224), *The Serpent's Spine* (320), *Hyjal Tunnel* (168, the finish); a test driver on the road's middle crosses them at 2, 12, 20, 28, 34, 40, 45 and 54 seconds |
| Narrows | 6: the bridge, 428 units long, the karts' reach 66 either side of its middle; five tunnels, 228 to 467 long, reach 72. Beside each nothing is open, right across the corridor |
| Ice | none: the frozen ground is paint |
| Heights | 0 (below Everlook) to 742 world units (247 yards, in the last tunnel): the road runs down the map and up in height (inert) |

## How it plays

As [Felwood](felwood.md#how-it-plays): an open course run once, full grip on the street, slow ground beyond it, shut at the corridor's edge, at every building, rock, lamp, arch's foot and great tree's trunk, at steep ground and deep water. 42,382 of 491,520 cells are open. Off the street the HUD says "Rough ground". The street is open at least 80 units either side of the road's middle everywhere but on the bridge and in the tunnels.

It is the shortest of the cup's three (**about 54 seconds** for the test driver; Felwood 78, Mount Hyjal 95) and the most winding: its first four gates are open road, its last four the canyons' turns.

**Times stay on the player's own board,** as the other two's and for the same reason: the score exchange has no slot for a course added after 1.0.0 (`ScoreSync.Carries`).

**Racing it with others needs this version on every client.** Its codes are appended (the two-player invitation's `H`, the party room's seventeenth track); no other course's code moves. A client on an older version reads neither an invitation to it nor a room's notices while its host has it chosen.

## Rendering

As Felwood's, but for one change in `UI.lua` that all three zone runs share: **what the canopy shows is drawn from the north down,** so that what stands nearer covers what stands behind it. Until now each tree kept one of the pool's textures by its number along the road, and where the road does not run north a trunk could be drawn over the crown in front of it (83 of Mount Hyjal's 209 overlapping pairs, 56 of Felwood's 312).

- **The ground:** `Background1.tga` to `Background21.tga`.
- **The canopy:** `Canopy.tga` (1024 × 2048), twenty pieces: seven kinds of pine, a scorched tree, two spires of rock; the start's banner, the arch of ice, two broken gates and the serpent's spine; the rock over the five tunnels. 64 stand along the road, ten of them over it; at most twelve show at once from anywhere a kart can stand.
- **`Preview.tga`** (512 × 512): a 1024-square part of the zone, the bridge over Frostwhisper Gorge.
- **Gate markers:** braziers with a violet light (`Presentation.GATE_STYLES.winterspring`): a pale one is lost on snow.

## Look

- **Everlook:** the zone's lavender evening on the snow; on the right the walled town, its posts' orange caps, its lit gate, violet-skirted domes of ice blocks, blue stalls, a six-sided sign held over the wall; on the left the wind riders' roost, and a wyvern at rest.
- **The snow road and Ice Thistle Hills:** pines some 200 units across and 300 tall as drawn, deep in snow, right up to the verge; frosted bushes, dry grass, ice; yetis.
- **Owl Wing Thicket:** the same woods in a violet dusk, wisps between them; trappers' tents, owlbears, broken columns.
- **Frostwhisper Gorge:** a bridge edged with ice over a blue depth, mist, and lamps still burning at the bottom.
- **The ledge beyond it:** a ruined elven tower and house, a keeper in stone; then the snow gives out.
- **Darkwhisper Gorge:** ash and glowing cracks under layered rock, embers in the air, spires and burnt trees; skull altars, a demon gate, a boneyard; two violet braziers at every tunnel's mouth.
- **The last tunnel:** violet at the finish, and a green light farther in, from Hyjal's side.
- **The ground is the zone's own,** every texel the Warcraft III tile standing for one of the client's ground textures, picked by the measured weights; its cliffs where the ground is steep.

The places are the Warcraft III models that stand for the client's or for what lives there, set where they can be seen from the road; Everlook is this project's own meshes in Warcraft III's textures.

## Files

| File | What |
|---|---|
| `addon/AzerothKart/Zones.lua` | The course's data beside the other two's (generated). |
| `addon/AzerothKart/Assets/Tracks/Winterspring/Background1.tga` to `Background21.tga` | The ground a camera can show: 17.6 million texels (70 MB; 9 MB as the release package's BLPs); BGRA32, opaque. |
| `addon/AzerothKart/Assets/Tracks/Winterspring/Canopy.tga` | The trees, the arches and the rock over the tunnels, 1024 × 2048 with alpha. |
| `addon/AzerothKart/Assets/Tracks/Winterspring/Preview.tga` | The track screen's picture, 512 × 512. |
| `scripts/winterspring_survey.json` | The survey's numbers (ground weights, relief, water, placements). |
| [`winterspring-overview.png`](winterspring-overview.png) | Every picture in its place under the canopy, reduced 8× (480 × 1024), for review. |
| [`winterspring-review.png`](winterspring-review.png) | The whole road and eight places at the race window's scale. |
| [`winterspring-sources.txt`](winterspring-sources.txt) | Every Warcraft III model and texture the pictures use, with placement counts. |

## Rebuilding

The survey (once, with the client; its output is checked in):

```
python scripts/wowcasc.py "%WOW%" extract KAL 782779=world/maps/kalimdor/kalimdor.wdt --product wowf
python scripts/wdt_tiles.py KAL/world/maps/kalimdor/kalimdor.wdt kalimdor 38..43 17..25
python scripts/wowcasc.py "%WOW%" extract KAL <the arguments it printed> --product wowf
python scripts/wow_map_survey.py KAL community-listfile.csv scripts/winterspring_survey.json --map kalimdor --origin 20888 12864 --size 3840 8192 --relief 0 0.2 --wide-relief --scale 3 --grid 8 --ground-inside
```

The pictures need these Warcraft III files (355, some 260 MB), and [Felwood's](felwood.md#rebuilding) and [Mount Hyjal's](mount-hyjal.md#rebuilding) beside them (`build_zone_tracks.py` lays out every zone before it paints one). A job needs some 4 GB of memory ([on a machine with 8](felwood.md#rebuilding)):

```
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:_de\.w3mod:(buildings/(demon/demongate|other/(ammodump|elvenfishvillagebuildingruined[01]|harpynest2|sacrificialaltar|tent[12])|undead/boneyard)|doodads/(ashenvale/(plants/ashenbush0|props/(ashenhollowstump|ashenlogangled|ashenlogstraight|keeperstatue)|structures/(ashenbrokencolumn|ashenrubble|ashenruinsblocks))|barrens/props/barrens_bones|cityscape/(props/crystallamp|structures/citybuildingsmall0_0_ruined)|dungeon/(rocks/(cave_fierycrator|dungeonrock|dungeonstalagmite)|structures/(drockarch|dungeonarchway1))|icecrown/(rocks/(glacier|ice_rock|ice_snowrock)|structures/(ic_icearch|igloo))|lordaeronsummer/(plants/(corn|grasstuft)|props/(brazier|goblinracingcheckerbanner|lanternpost))|northrend/(props/firepit|rocks/north_iceclaw|structures/nrockarch)|outland/rocks/(outland_magmarock|outland_spires)|terrain/(lordaerontree|scorchedtree))|replaceabletextures/(lordaerontree|scorchedtree)|units/(creeps/(owlbear|wendigo)|orc/riderlesswyvern))/[a-z0-9_-]+(\.mdx|_diffuse[a-z_]*\.dds)$" WC3
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:terrainart/(ashenvale|dungeon|felwood|lordaeronwinter|northrend)/" WC3
python scripts/wc3casc.py %W3% extract "^war3\.w3mod:textures/(ghost2|gutz)\.dds$" WC3
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course winterspring --preview --jobs 2
pypy3 scripts/build_zone_tracks.py --wc3 WC3 --course winterspring --check --jobs 2
python scripts/build_track_thumbs.py
```

- **`scripts/zone_layouts.py`,** from "Winterspring" on: the route (`WS_ROUTE`), the bridge and the tunnels, the gates, the grid; the ground's tiles (`WS_GROUND`) and the rest of the painting; the stretches and their moods; the tunnels' rock and arches; the gulf; the trees (`WS_TREES`) and what grows under them; the lamps, the embers and the places.

## Provenance and rights

**Pictures:** Blizzard Entertainment's Warcraft III: Reforged, build 3.0.1.24371, from the owner's own install, read without modification by `scripts/wc3casc.py`, used under [ADR 0009](../../adr/0009-warcraft-iii-asset-reuse.md): [the sources list](winterspring-sources.txt). Modifications: models posed and rendered as sprites with the project's light, shadows and lean (the pines, bushes, grass, ice and crystals with their hues moved, ruins, stumps and rocks tinted); terrain atlases halved and shaded, picked and mixed by the generator, Lordaeron's winter cliff laid in strata over the steep ground; everything else painted by the generator (the snow blown over the road, the bridge, the gulf's haze and mist, the tunnels' dark, the light, the flames, wisps and embers, the finish) and composited. The serpent's spine is this project's own mesh.

**Layout and ground pattern:** measured from World of Warcraft's Winterspring (Blizzard Entertainment) in the owner's own client, read without modification by `scripts/wowcasc.py`: numbers only (placements, heights, texture weights, water depths), no World of Warcraft file or picture is stored or shipped. A tracing of the zone's layout, as the battlegrounds' and the other zone runs'; recorded here for the release review.

**Author:** Blizzard Entertainment. **Redistribution rights are not established** and stay open for release review.
