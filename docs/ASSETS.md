# Art, sound, track tools, and license provenance

Current reviewed integration (2026-10-26): [Scarlet-v3, race screens and Gryphon
wings](reviews/2026-10-26-claude-visual-integration.md). Production explicit pool
90frames/91textures/150fontStrings; all created once. Gryphon raw sheet/outline
growth15MiB plus0.5MiB Celebration atlas; native residency/hitch checks NOT RUN.
New path/resized atlas require a full restart. Earlier counts below describe
their dated source stages, not the current combined build.

Current combined source,2026-10-26: the three reviewed Scarlet additions bring
the production catalogue to eleven courses. Test Oval is retired from all
player-facing paths; old fallback/default statements below describe earlier
sources. The three new background/preview pairs require a full client restart
after installation. Runtime allocation counts stay89frames/69textures/136font
strings in the production mock; native loading/performance remains pending.

## Accepted direction and current status

The first production map is **Mirage Raceway**, depicting the dry, pre-flood Shimmering Flats. Vehicles should be recognizable Warcraft III-like fantasy machines and riders, rather than modern go-karts. [ADR 0008](adr/0008-mirage-raceway-art-direction.md) records the owner's direction; [the map brief](art/MIRAGE_RACEWAY.md) and [source ledger](art/ASSET_SOURCES.md) carry the working references.

Mirage now has one original geometry-registered background at `addon/AzerothKart/Assets/Tracks/SaltFlats/Background.tga`, [scenery v1](art/mirage-background.md), selected on the track screen or through the stopped Track button. It paints crusted salt, a dirt lane with apex kerbs and start checkers, both engineering camps and set dressing, with nothing on the road. The default kart is the [Goblin Mortar Trike](art/karts/goblin-mortar-trike.md), rendered from a Warcraft III model, with the primitive kart as automatic fallback; a stopped-only Kart button cycles [six karts](art/karts/roster.md). The kart and the pooled gates/walls remain separate from the background. Test Oval stays the default until a track is chosen (the [front end](art/ui/front-end.md) remembers the choice) and the fallback; its 96 road bands are **Texture regions**, not 96 Frames, and are hidden while Mirage is selected. The combined build includes two pooled Test Oval solid markers (hidden on Mirage): explicit UI allocations are 11 frames/151 textures/13 font strings, with the Kart and Close results buttons as one frame each and 38 of the textures pooled [drift and boost effects](art/effects/drift-boost.md). The front end brings them to 65/160/79, and the integrated Capital Cities Cup plus staging background to 71/165/80. Two pooled background slots may retain up to32MiB of raw city pixels (plus previews/native overhead); native memory and switching performance remain unmeasured. Earlier 9/151/13, 9/113/13 and 9/111/13 counts describe previous sources. Mirage's closer north-up follow camera fills the canvas using cropped background UVs; it does not require a larger texture or more regions. Foreground/preview art, interactive props, further VFX and the remaining karts remain planned. The owner's screenshot confirms earlier whole-map loading/orientation. A separate stopped build-70450 check confirmed the close UV crop, larger kart, aligned Start strip and clipped West strip; the owner's [in-game screenshot](evidence/2026-10-20-mirage-scenery-owner-check.md) shows the sprite and scenery v1 at spawn, and he later [approved the trike and the shadow pass](evidence/2026-10-20-trike-and-shadows-owner-approval.md); camera motion and edges remain **NOT RUN**. See [the short camera probe](FEASIBILITY.md#mirage-blockout-first-load-probe).

**Capital Cities Cup (2026-10-21, `claude/capital-cup`):** [Stormwind City Circuit](art/tracks/stormwind.md) adds `Assets/Tracks/Stormwind/Background.tga`, a 2048×2048 opaque BGRA32 picture (16 MiB raw pixels, four times Mirage's) at one texel per world unit, and its 512×512 `Preview.tga` for the track screen. They are composited from Warcraft III Reforged models and terrain by `scripts/build_city_tracks.py`; [the source ledger](art/ASSET_SOURCES.md) records provenance and the unresolved redistribution status. One scenery picture is loaded at a time, so Mirage's and Stormwind's are never both held by the addon. Whether the client loads a 2048-square TGA, and its memory and frame-time cost, are **NOT RUN**; if it refuses, the track refuses to select and Test Oval stays available. A block-compressed BLP would cut the file to a quarter but needs its own encoder and client check. [Ironforge Grand Prix](art/tracks/ironforge.md) adds the second, `Assets/Tracks/Ironforge/Background.tga` with its `Preview.tga`, the same size and format; still only one is held at a time. [Orgrimmar Canyon Rush](art/tracks/orgrimmar.md) (integrated) adds the third, `Assets/Tracks/Orgrimmar/Background.tga` with its `Preview.tga`, the same size and format. [Darnassus Canopy Run](art/tracks/darnassus.md) and [Undercity Slime Circuit](art/tracks/undercity.md) (proposed on `claude/darnassus-undercity`) add the fourth and fifth, `Assets/Tracks/Darnassus/` and `Assets/Tracks/Undercity/`, each a `Background.tga` and a `Preview.tga` of the same size and format: 34 MiB more in the package, still at most two backgrounds resident. [Thunder Bluff Skyway](art/tracks/thunder-bluff.md) (proposed on `claude/thunder-bluff`) adds the sixth, `Assets/Tracks/ThunderBluff/`, the same size and format: 17 MiB more.

**Scarlet Crusade Cup (2026-10-25, `claude/scarlet-graveyard`, proposed):** [Scarlet Graveyard](art/tracks/scarlet-graveyard.md) adds `Assets/Tracks/ScarletGraveyard/`:

- `Background.tga`, a 2048×1024 opaque BGRA32 picture (8 MiB raw pixels, half a city's), at one texel per world unit;
- `Preview.tga`, 512×256, for the track screen.

`scripts/build_dungeon_tracks.py` composites them from Warcraft III Reforged models and terrain, including Reforged's Scarlet Crusade banners and soldiers. It shares the city painter's tiles, sprites and compositing. [The source ledger](art/ASSET_SOURCES.md) records provenance and the unresolved redistribution status. Collision comes from the generated rooms and boxes in `ScarletCrusade.lua`, never from the picture. Loading the 2048×1024 TGA in the client is **NOT RUN**.

[Scarlet Library](art/tracks/scarlet-library.md) (proposed on `claude/scarlet-library`) adds `Assets/Tracks/ScarletLibrary/`:

- `Background.tga`, 2048×2048 (16 MiB raw pixels, as a city);
- `Preview.tga`, 512×512.

The same painter draws it, with Reforged's Scarlet huntsmen, cleric and invoker hero, its dark hound and Lordaeron statue and pillar, and the classic dungeon bookshelves. One scenery picture is held at a time, and at most two are resident through the staging texture. Loading it in the client is **NOT RUN**.

[Scarlet Armory](art/tracks/scarlet-armory.md) (proposed on `claude/scarlet-armory`) adds `Assets/Tracks/ScarletArmory/`:

- `Background.tga`, 2048×2048 (16 MiB raw pixels);
- `Preview.tga`, 512×512.

The same painter draws it, with Reforged's Scarlet footmen, Dagren the Orcslayer in crimson as Herod (Renault Mograine on `claude/scarlet-armory`), Lordaeron's smithy tools, furniture and statues, and the classic archery targets, armour stands and weapon racks. Version 2 (`claude/scarlet-fixes`) paves the Training Grounds with octagonal flagstones and replaces version 1's scarecrows with procedural training dummies (`scripts/city_meshes.py`, painted with Reforged's hitching post wood), adding Reforged's plank boards, hay and flower beds. Loading it in the client is **NOT RUN**.

[Scarlet Cathedral](art/tracks/scarlet-cathedral.md) (proposed on `claude/scarlet-cathedral`) adds `Assets/Tracks/ScarletCathedral/`:

- `Background.tga`, 1024×2048 (8 MiB raw pixels, as the Graveyard);
- `Preview.tga`, 256×512.

The same painter draws it, with its new pools (Warcraft III's water, tinted), the falls and a wooden parquet, and Reforged's Renault Mograine, Sally Whitemane, Scarlet clerics, city fountain and Lordaeron lions, pillars, bookshelves and furniture. Version 2 (`claude/scarlet-fixes`) raises the statues' platforms as plinths, painted with cobbled tops, dressed rims and faces. Loading it in the client is **NOT RUN**.

[Warsong Gulch](art/tracks/warsong-gulch.md) adds `Assets/Tracks/WarsongGulch/`, the first course with two pictures. Version 3 (`claude/warsong-v3`, not installed; version 2 is installed) repaints them:

- `Background.tga`, 1024×2048 (8 MiB raw pixels): the battleground from above, and under each tunnel's cover the tunnel;
- `Roofs.tga`, 1024×2048 with alpha (8 MiB raw pixels), world-aligned: the ground over each tunnel, drawn by two of four pooled textures over the karts on the ground;
- `Preview.tga`, 256×512.

`scripts/battleground_paint.py` paints them from Warcraft III's Ashenvale, Barrens, Lordaeron, cityscape and ruins terrain, trees, bushes, rocks and props, the night elf and orc huts and buildings, Lordaeron's banners, lanterns, braziers and crates, Silvermoon towers, an orc catapult and Reforged's palisade. The layout, the ground's pattern and relief and the scenery's places are measured from World of Warcraft's Warsong Gulch in the owner's own client (`scripts/wow_map_survey.py`, `scripts/warsong_gulch_survey.json`): numbers only, no World of Warcraft file or picture is stored or shipped; recorded for the release review. It also draws `Assets/UI/GuideArrow.tga` (128×128 with alpha, 64 KiB, original). The covers load with the course and the arrow with the course's `guideArrow`; neither loads on any other course. Loading them in the client is **NOT RUN**.

[Arathi Basin](art/tracks/arathi-basin.md) (`claude/arathi-basin`; installed as version 1 by Codex; version 2 on `claude/arathi-v2`, not installed) adds `Assets/Tracks/ArathiBasin/`:

- `Background.tga`, 2048×2048 (16 MiB raw pixels): the basin from above, one picture (no roofs);
- `Preview.tga`, 512×512.

`scripts/battleground_paint.py` (`build_circuit`) paints them from Warcraft III's Lordaeron summer and village terrain, Lordaeron trees, rocks, banners, graves, hay carts, wheelbarrows, lanterns and crates, its barn, windmill and granary, an Ashenvale bush (tinted olive) and hollow stump, the human farm, lumber mill, blacksmith and town hall, the gold mine and barrels; version 2 adds Lordaeron's cliff texture over the steep ground and, in the side roads, human footmen, riflemen and priests, orc grunts, Ashenvale logs and a broken hay cart. The layout, the ground's pattern, relief and water and the scenery's places are measured from World of Warcraft's Arathi Basin in the owner's own client (`scripts/wow_map_survey.py`, `scripts/arathi_basin_survey.json`): numbers only, no World of Warcraft file or picture is stored or shipped; recorded for the release review. Version 1 reused `Assets/UI/GuideArrow.tga`; version 2 has no arrow. Loading version 2 in the client is **NOT RUN**.

[Alterac Valley](art/tracks/alterac-valley.md) (`claude/alterac-valley`, proposed, coming soon) adds `Assets/Tracks/AlteracValley/`:

- `Background1.tga`, `Background2.tga` and `Background3.tga`, 2048×2048 (16 MiB raw pixels each), and `Background4.tga`, 2048×1024 (8 MiB): the valley (2048 × 7168 units) from above in four bands, south to north, drawn as tiles (a course's picture stays at most 2048 a side); all four are held while the course is selected (56 MiB raw), beside the staging texture's previous picture;
- `Preview.tga`, 512×512: the Field of Strife.

`scripts/battleground_paint.py` (`build_sprint`) paints them from Warcraft III's Lordaeron winter, Northrend, Icecrown and village terrain, Northrend pines (their replaceable bark and needles), rocks, thorns, bones and gravestones, Ashenvale hollow stumps, Lordaeron lanterns and crates, tents and barrels, the human castle, keep, towers, barracks, lumber mill, gryphon aviary, farms and blacksmith, the orc great halls, watchtowers, barracks, war mill and kennel, and gold mines. The layout, the ground's pattern, relief and water and the scenery's places are measured from World of Warcraft's Alterac Valley in the owner's own client (`scripts/wow_map_survey.py`, `scripts/alterac_valley_survey.json`): numbers only, no World of Warcraft file or picture is stored or shipped; recorded for the release review. Loading the four pictures, their seams, memory and frame time in the client are **NOT RUN**.

[Felwood](art/tracks/felwood.md) (`claude/front-page`, 2026-12-22) adds `Assets/Tracks/Felwood/`:

- `Background1.tga` to `Background32.tga`, 256 to 1024 a side (26.6 million texels: 106 MB raw, 13 MB as the release package's BLPs): the ground a camera can show along the road (the zone is 5248 × 11392 units, three to the yard), drawn as tiles; all are held while the course is selected;
- `Canopy.tga`, 1024×1024 with alpha: sixteen great trees, drawn above the karts; shipped as it is;
- `Preview.tga`, 512×512: a part of the road under its trees.

`scripts/build_zone_tracks.py` paints them with `scripts/zone_paint.py` from Warcraft III's Felwood, Ashenvale and Lordaeron winter terrain, Ashenvale's canopy and forest trees in Felwood's bark and leaves, Felwood's bushes, mushrooms, thorns, stumps, logs, rocks and ruins, a cave gate, night elf and corrupted buildings, furbolg huts and tauren tents. The road, the ground's pattern, the relief, the water and the client's own rocks and ruins are measured from the owner's World of Warcraft Forever client (`scripts/felwood_survey.json`: numbers only). `Assets/UI/TrackThumbs.tga` gains its fifteenth cell.

[Mount Hyjal](art/tracks/mount-hyjal.md) (`claude/front-page`, 2026-12-22) adds `Assets/Tracks/MountHyjal/`, as Felwood's:

- `Background1.tga` to `Background40.tga`, 256 to 1024 a side (33.2 million texels: 133 MB raw, 17 MB as the release package's BLPs);
- `Canopy.tga`, 1024×2048 with alpha: thirteen kinds of great tree, and the tunnel's mouth, a rock arch and the World Tree's root that stand over the road;
- `Preview.tga`, 512×512: the road under the World Tree's roots.

The same scripts paint them, for the most part from Warcraft III: Reforged's remade models (`_de`): Lordaeron pines, scorched trees and Icecrown's leafy trees, Ashenvale's, the ruins' and Lordaeron's plants, rocks, ruins and stumps, lamps and braziers, the night elf, orc, furbolg and tauren buildings, ruined and burnt human ones, Ashenvale's World Tree; on Ashenvale, Felwood and Lordaeron winter terrain. The layout is measured from the same client (`scripts/hyjal_survey.json`: numbers only). `Assets/UI/TrackThumbs.tga` gains its sixteenth cell.

[Winterspring](art/tracks/winterspring.md) (`claude/front-page`, 2026-12-22, in 1.2.0) adds `Assets/Tracks/Winterspring/`, as Felwood's:

- `Background1.tga` to `Background21.tga`, 256 to 1024 a side (17.6 million texels: 70 MB raw, 9 MB as the release package's BLPs);
- `Canopy.tga`, 1024×2048 with alpha: seven kinds of pine, a burnt tree and two spires of rock beside the road; the start's banner, an arch of ice, two broken gates and a serpent's spine over it; and the rock over its five tunnels;
- `Preview.tga`, 512×512: the bridge of rock over Frostwhisper Gorge.

The same scripts paint them from the same remade models: Lordaeron's pines under snow, Icecrown's and Northrend's rocks and ice, the goblins' racing banner, a wyvern roost, trappers' tents, a yeti and an owlbear, ruined elven houses; Everlook, since 1.2.1 this project's own meshes in Warcraft III's textures (`scripts/city_meshes.py`); for the burnt gorge dungeon and Outland rock, arches, altars, a demon gate and a boneyard; on Lordaeron winter, Northrend, Felwood, dungeon and Ashenvale terrain. The layout is measured from the same client (`scripts/winterspring_survey.json`: numbers only). `Assets/UI/TrackThumbs.tga` gains its seventeenth cell, the fifteenth in the menu's order.

Menu art: [the front end](art/ui/front-end.md) adds one original atlas, `addon/AzerothKart/Assets/UI/TrackPreviews.tga` (1024×512, opaque, 2 MiB), loaded on the first visit to the track screen. Its Mirage cell is scenery v1 halved; its Test Oval cell is painted from `Track.lua` geometry by `scripts/build_ui_art.py`. The dialogs, buttons, fonts and sounds are the client's own (`BACKDROP_*_DIALOG_32_32`, `DialogHeaderTemplate`, `MainMenuFrameButtonTemplate`, `Fancy*Font`, `SOUNDKIT`), referenced by name and not shipped. The kart turntable reuses the race's kart sheets. The kart screen's stat bars (`claude/kart-stat-bars`) add a second original atlas, `addon/AzerothKart/Assets/UI/StatBars.tga` (512×64 with alpha, 128 KiB), painted by `scripts/build_stat_bars.py` and loaded on the first visit to the kart screen ([its section](art/ui/front-end.md#new-art-kart-stat-bars)). The results' celebrations (`claude/race-screens`) add a third, `addon/AzerothKart/Assets/UI/Celebration.tga` (512×256 with alpha, 512 KiB: a sunburst, gold, silver and bronze medals and a laurel wreath), painted by `scripts/build_celebration_art.py` and loaded at the first celebration ([its section](art/ui/front-end.md#race-screens-and-score-celebrations)); their sounds are the client's `SOUNDKIT` `UI_EPICLOOT_TOAST` and `IG_QUEST_LIST_COMPLETE`, referenced by name. Client appearance is NOT RUN.

The [minimap button](art/ui/minimap-button.md) (2026-12-21) adds `addon/AzerothKart/Assets/UI/MinimapIcon.tga` (32×32, 4 KiB): the Steam Tank's own sprite frame side on, without its shadow, averaged down by `scripts/build_minimap_icon.py`. Its ring, dark disc and hover glow are the client's own minimap textures, named by file ID; none is stored here.

## Precomposed track pipeline

1. Keep editable art and PNG masters under `docs/art/concepts/`, outside the installed addon. Retain source layers, attribution and export settings so the map can be revised without repainting runtime files.
2. Compose static terrain, the road, markings, buildings and fixed scenery into `Background.tga`. Use optional `Foreground.tga` only for deliberate occlusion above racers, and `Preview.tga` for track selection. Keep vehicles, interactive props and VFX separate and pooled. Start with one background and an optional foreground, without introducing a tiled-world framework.
3. Author against explicit map bounds and register road edges, walls, gates and spawns in separate Lua geometry. Painted pixels never supply collision or checkpoint decisions; simulation stays deterministic at fixed steps. Export a common coordinate origin, dimensions and transform with the art.
4. A square PNG master at 1024×1024 or 2048×2048 is a candidate authoring format. The current scenery-v1 export is an uncompressed 1024×1024 RGBA32 TGA: its raw pixel payload is 4 MiB per image, excluding headers, mipmaps and runtime overhead. This is not a verified client limit. Two such layers would carry 8 MiB of raw pixels before sprites and previews.
5. Preserve the authored aspect ratio with a uniform world-to-canvas transform. Mirage play uses scale 1.5 and a clamped north-up camera with 60 world units of heading look-ahead; cropped background UVs fill the 800×480 canvas. Positions and dimensions share the transform, with gate/wall regions clipped to the visible rectangle. The whole-map 0.46875 fit remains an authoring overview, not the play camera.
6. Validate texture loading, alpha, dimensions, UV orientation and rotation in the actual installed client before promoting exports. Opaque whole-map loading/orientation is observed in the owner's screenshot; the close camera's static crop and marker alignment/clipping were separately observed on build 70450. Camera motion/edges, transparent sprites and production-facing/rotation remain **NOT RUN**. Keep file paths/casing and an asset manifest explicit; claim performance only from measured results.

## Vehicle sprites

The planned eight archetypes preserve both tank variants: **Siege Tank**, **Steam Tank**, **Goblin Mortar Trike**, **Gyrocopter**, **Gryphon Rider**, **Gnome Drag Car**, **Goblin Drag Car**, and optional **Shredder**. They began as a concept roster, not balance classes. On `claude/track-ui` the Steam Tank, Goblin Mortar Trike, Gyrocopter, Gryphon Rider and Goblin Drag Car, plus a Dwarven Biker, are now selectable cosmetic karts with identical handling (below); the Siege Tank, Gnome Drag Car and Shredder remain planned.

For a single sprite rotated by the UI, use a strict 90-degree overhead orthographic view, front facing north, with neutral steering and a consistent pivot/scale. A Warcraft III-like angled three-quarter view needs directional frames; rotating one angled billboard does not create a valid view from every heading. Test the chosen orientation/UV mapping rather than assuming it matches the current placeholder.

**First runtime sprite (2026-10-20, `claude/track-ui`; retired 2026-10-23):** `Assets/Karts/GoblinDragCar.tga` was an original, procedurally painted 64×128 straight-alpha TGA drawn as a 20×40 world-unit quad. Its visible body stays inside the 17×31 footprint. `Presentation.KART_SPRITES` registers it; UI loads it with a guarded `SetTexture` and keeps the primitive if loading fails. Since 2026-10-21 it is chosen with the Kart button and no longer tinted per phase. Format, reproduction, provenance and the pending client check are in [its asset sheet](art/karts/goblin-drag-car.md). The owner's screenshot shows clean alpha and north facing at spawn; rotation while driving remains **NOT RUN**.

**Goblin Pod Racer (2026-10-23, `claude/podracer-arrows-outline`):** at the owner's request, `Assets/Karts/GoblinPodRacer.tga` replaces the drag car in its slot (id `goblin_drag_car` kept). It is a 1024×1024 sheet of 64 three-quarter headings rendered from World of Warcraft's own goblin rocket car (Blizzard Entertainment), Mirage Raceway's, read from the owner's WoW Forever client by `scripts/wowcasc.py` and `scripts/wowmodel.py`. The drag car's sprite and painter are removed. Every kart sheet also has a half-resolution [outline sheet](art/karts/outlines.md) for the **Outline my kart** setting. See [its asset sheet](art/karts/goblin-pod-racer.md).

**Default kart since 2026-10-20 (`claude/track-ui`):** `Assets/Karts/GoblinMortarTrike.tga` is a 1024×1024 sheet of 64 three-quarter-view headings. It is rendered from the Warcraft III Goblin Mortar Trike model by erwtenpeller and Chriz (Vast Graphics), with no mesh or texture edits, and lit and shadowed like the Mirage scenery. UI shows the nearest heading unrotated, and the Goblin Drag Car stays registered as a single-image kart. [Its asset sheet](art/karts/goblin-mortar-trike.md) records the source, the Read Me terms, the owner's direction, credits and the unresolved redistribution status. The owner [approved it](evidence/2026-10-20-trike-and-shadows-owner-approval.md) as installed on 2026-10-20.

**Kart roster since 2026-10-21 (`claude/track-ui`):** four more 1024×1024 sheets of 64 three-quarter headings, `SteamTank.tga`, `DwarvenBiker.tga`, `GryphonRider.tga` and `Gyrocopter.tga`, are rendered the same way from Warcraft III models of the wc3c ITE project (authors unknown), archived on WC3Vault. The stopped-only Kart button cycles them with the trike and the drag car, and every kart drives the same 17×31 body. The Gryphon Rider and Gyrocopter hover with detached shadows; the Gyrocopter's rotor is an original translucent disc. Since 2026-10-26 (`claude/gryphon-wings`, proposed) `GryphonRider.tga` holds four poses of every heading, its wingbeat and glide from the model's own flying loops, at 2048×2048 (16 MiB raw; its outline 1024×1024, 4 MiB) ([the wingbeat](art/karts/roster.md#the-gryphon-riders-wingbeat)). At the owner's direction, loaded karts are no longer tinted: the drift and boost effects carry the phase. [The roster](art/karts/roster.md) records sources, hashes, stand-ins and the unresolved redistribution status. Client appearance is **NOT RUN**.

Aircraft initially use cosmetic hover and the same ground collision rules as other vehicles. Shadows are separate 2D sprites; no flight physics or altitude-dependent shortcuts are added. Keep drift sparks, exhaust, collisions and celebration VFX in bounded pools, with no per-tick widget creation. The first such pools are the [drift and boost effects](art/effects/drift-boost.md) (2026-10-21, `claude/track-ui`): 38 textures created once, two original atlases, sparks in the meter's tier colours, tyre dust, and exhaust flames and soot while boosting. Client appearance is **NOT RUN**.

## Provenance and sound

Original art and Warcraft III game/community assets are accepted project sources under [ADR 0009](adr/0009-warcraft-iii-asset-reuse.md). Local research, conversion and visual work may proceed without repeating the owner's art-source approval. Prefer referencing suitable textures already present in the installed WoW client rather than bundling copies. Record `asset path | author/source | terms | permission status | date | intended use | modifications/credits` for every imported file, honor community author conditions and retain unresolved rights for release review. Archives, OpenRealm tooling, attribution and another addon's use do not establish a general redistribution grant. Mario Kart/CTR and unrelated commercial racing art/music remain excluded.

Use owned or appropriately licensed audio for engines, pickups, checkpoints, drift charge, impacts and fanfare; honor mute and verify the supported audio API before integration. The source ledger records unresolved candidates without presenting them as rights-cleared assets. Neither the scenery-v1 background nor the kart sprite imports archived models or game textures, and neither establishes production art or milestone acceptance.
