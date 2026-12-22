#!/usr/bin/env python3
"""Offline structural/package validator. This does NOT validate Lua syntax or run WoW."""
from pathlib import Path
import csv
import re
import sys

ROOT=Path(__file__).resolve().parents[1]
ADDON=ROOT/'addon'/'AzerothKart'
REQUIRED=[
 'addon/AzerothKart/LayeredTrack.lua','tests/test_layered_track.lua','tests/test_layered_physics.lua',
 'docs/adr/0017-central-score-store.md','docs/adr/0018-automatic-community-scores.md',
 'tests/test_community_scores.lua',
 'tests/test_kart_handling.lua','docs/adr/0019-balanced-kart-handling.md',
 'tests/test_drift_payoff.lua',
 'addon/AzerothKart/ScoreSync.lua','addon/AzerothKart/ScoreDiscovery.lua',
 'addon/AzerothKart/ScoreSharing.lua','tests/test_score_sync.lua',
 'tests/test_score_discovery.lua','tests/test_score_sharing.lua',
 'docs/AUTOMATIC_SCORES.md',
 'README.md',
 'docs/DEVELOPMENT.md','docs/release/DESCRIPTION.md','docs/release/CHANGELOG.md',
 'scripts/blp.py','scripts/build_release.py','tests/test_release_package.py','addon/AzerothKart/README_ADDON.md',
 'docs/INDEX.md','docs/FEASIBILITY.md','docs/ARCHITECTURE.md',
 'docs/ROADMAP.md','docs/PROGRESS.md','docs/TEST_PLAN.md','docs/CLIENT_API.md','docs/SESSION_MENU_API.md',
 'docs/START_CLOCK.md','docs/adr/0014-experimental-start-clock.md',
 'docs/LIVE_RACE.md','addon/AzerothKart/LiveProtocol.lua','addon/AzerothKart/LiveRace.lua',
 'tests/test_live_protocol.lua','tests/test_live_race.lua',
 'addon/AzerothKart/RaceGrid.lua','tests/test_race_grid.lua',
 'tests/test_multiplayer_integration.lua','docs/MULTIPLAYER_PLAYTEST.md',
 'addon/AzerothKart/Track.lua','addon/AzerothKart/Physics.lua',
 'tests/test_wall_slide.lua',
 'addon/AzerothKart/MirageRaceway.lua','tests/test_mirage.lua',
 'scripts/build_mirage_layout.py','docs/art/mirage-layout.json','docs/art/mirage-layout.svg',
 'scripts/build_mirage_background.py','scripts/paintkit.py',
 'docs/art/mirage-background.md',
 'addon/AzerothKart/Assets/Tracks/SaltFlats/Background.tga',
 'scripts/wowcasc.py','scripts/wowmodel.py','docs/art/karts/goblin-pod-racer.md','scripts/build_kart_outlines.py',
 'scripts/build_wc3_kart.py','docs/art/karts/goblin-mortar-trike.md',
 'addon/AzerothKart/Assets/Karts/GoblinMortarTrike.tga',
 'addon/AzerothKart/Assets/Karts/GoblinPodRacer.tga',
 'scripts/wc3jpeg.py','docs/art/karts/roster.md',
 'addon/AzerothKart/Menu.lua','tests/test_menu.lua','scripts/build_ui_art.py','scripts/preview_ui.py',
 'addon/AzerothKart/Circuit.lua','addon/AzerothKart/CapitalCities.lua','addon/AzerothKart/Courses.lua',
 'scripts/circuit_boundary.py','tests/test_circuit_boundary.py',
 'scripts/city_paint.py','scripts/city_meshes.py','docs/art/tracks/ironforge.md','docs/art/tracks/ironforge_gp-sources.txt',
 'addon/AzerothKart/Assets/Tracks/Ironforge/Background.tga',
 'addon/AzerothKart/Assets/Tracks/Ironforge/Preview.tga',
 'docs/art/tracks/orgrimmar.md','docs/art/tracks/orgrimmar_canyon-sources.txt',
 'addon/AzerothKart/Assets/Tracks/Orgrimmar/Background.tga',
 'addon/AzerothKart/Assets/Tracks/Orgrimmar/Preview.tga',
 'docs/art/tracks/darnassus.md','docs/art/tracks/darnassus_canopy-sources.txt',
 'addon/AzerothKart/Assets/Tracks/Darnassus/Background.tga',
 'addon/AzerothKart/Assets/Tracks/Darnassus/Preview.tga',
 'docs/art/tracks/undercity.md','docs/art/tracks/undercity_slime-sources.txt',
 'addon/AzerothKart/Assets/Tracks/Undercity/Background.tga',
 'addon/AzerothKart/Assets/Tracks/Undercity/Preview.tga','docs/adr/0015-track-elevation.md',
 'docs/art/tracks/thunder-bluff.md','docs/art/tracks/thunder_bluff_skyway-sources.txt',
 'addon/AzerothKart/Assets/Tracks/ThunderBluff/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ThunderBluff/Preview.tga',
 'addon/AzerothKart/Dungeon.lua','addon/AzerothKart/ScarletCrusade.lua','tests/test_dungeon.lua',
 'docs/adr/0020-dungeon-sprints.md','docs/art/tracks/scarlet-graveyard.md',
 'docs/art/tracks/scarlet_graveyard-sources.txt','docs/art/tracks/scarlet_graveyard-overview.png',
 'docs/art/tracks/scarlet_graveyard-review.png',
 'addon/AzerothKart/Assets/Tracks/ScarletGraveyard/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ScarletGraveyard/Preview.tga',
 'scripts/build_dungeon_tracks.py','scripts/dungeon_layouts.py','scripts/dungeon_paint.py',
 'docs/art/tracks/scarlet-library.md','docs/art/tracks/scarlet_library-sources.txt',
 'docs/art/tracks/scarlet_library-overview.png','docs/art/tracks/scarlet_library-review.png',
 'addon/AzerothKart/Assets/Tracks/ScarletLibrary/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ScarletLibrary/Preview.tga',
 'docs/art/tracks/scarlet-armory.md','docs/art/tracks/scarlet_armory-sources.txt',
 'docs/art/tracks/scarlet_armory-overview.png','docs/art/tracks/scarlet_armory-review.png',
 'addon/AzerothKart/Assets/Tracks/ScarletArmory/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ScarletArmory/Preview.tga',
 'docs/art/tracks/scarlet-cathedral.md','docs/art/tracks/scarlet_cathedral-sources.txt',
 'docs/art/tracks/scarlet_cathedral-overview.png','docs/art/tracks/scarlet_cathedral-review.png',
 'addon/AzerothKart/Assets/Tracks/ScarletCathedral/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ScarletCathedral/Preview.tga',
 'addon/AzerothKart/Battlegrounds.lua','addon/AzerothKart/ArathiGrass.lua','scripts/build_arathi_grass_mask.py','tests/test_open_grass.lua','tests/test_ice.lua','tests/test_arathi_grass_map.lua','scripts/battleground_layouts.py','scripts/build_battlegrounds.py',
 'scripts/battleground_paint.py','tests/test_warsong.lua','scripts/wow_map_survey.py','scripts/warsong_gulch_survey.json','scripts/arathi_basin_survey.json',
 'addon/AzerothKart/Assets/Tracks/WarsongGulch/Background.tga',
 'addon/AzerothKart/Assets/Tracks/WarsongGulch/Roofs.tga',
 'addon/AzerothKart/Assets/Tracks/WarsongGulch/Preview.tga',
 'tests/test_arathi.lua','docs/art/tracks/arathi-basin.md','docs/art/tracks/arathi_basin-sources.txt',
 'docs/art/tracks/arathi_basin-overview.png','docs/art/tracks/arathi_basin-review.png',
 'docs/art/tracks/arathi_basin-route-sketch.png',
 'addon/AzerothKart/Assets/Tracks/ArathiBasin/Background.tga',
 'addon/AzerothKart/Assets/Tracks/ArathiBasin/Preview.tga',
 'addon/AzerothKart/Assets/UI/GuideArrow.tga',
 'tests/test_circuit.lua','scripts/build_city_tracks.py','scripts/city_layouts.py','scripts/wc3render.py','scripts/wc3casc.py',
 'addon/AzerothKart/Assets/UI/TrackPreviews.tga','docs/art/ui/front-end.md',
 'addon/AzerothKart/Assets/UI/StatBars.tga','scripts/build_stat_bars.py','docs/art/ui/stat-bars.png',
 'docs/art/karts/gryphon-rider-wings-review.png',
 'docs/adr/0022-floors-and-boost-pads.md','docs/art/tracks/warsong-gulch.md','docs/art/tracks/warsong_gulch-route-sketch.png',
 'addon/AzerothKart/Assets/UI/Celebration.tga','scripts/build_celebration_art.py','docs/art/ui/celebration.png',
 'addon/AzerothKart/Assets/UI/KartIcons.tga','scripts/build_kart_icons.py','addon/AzerothKart/Assets/UI/TrackThumbs.tga',
 'scripts/build_track_thumbs.py','docs/art/ui/menu-launch.md','docs/art/ui/menu-launch-menus.png','docs/art/ui/menu-launch-race-help.png',
 'addon/AzerothKart/Assets/UI/GateKit.tga','scripts/build_gate_kit.py','docs/art/ui/gates.md','docs/art/ui/gates.png',
 'addon/AzerothKart/MinimapButton.lua','addon/AzerothKart/Assets/UI/MinimapIcon.tga','scripts/build_minimap_icon.py',
 'docs/art/ui/minimap-button.md','docs/art/ui/minimap-button.png',
 'addon/AzerothKart/Zones.lua','scripts/zone_layouts.py','scripts/build_zone_tracks.py','scripts/felwood_survey.json',
 'scripts/zone_paint.py','tests/test_zone_pictures.py',
 'scripts/wdt_tiles.py','tests/test_wdt_tiles.py','tests/test_felwood.lua','tests/test_rebuild_commands.py',
 'addon/AzerothKart/Assets/Tracks/Felwood/Background1.tga','addon/AzerothKart/Assets/Tracks/Felwood/Canopy.tga',
 'addon/AzerothKart/Assets/Tracks/Felwood/Preview.tga',
 'docs/art/tracks/felwood.md','docs/art/tracks/felwood-overview.png','docs/art/tracks/felwood-review.png',
 'docs/art/tracks/felwood-sources.txt',
 'scripts/hyjal_survey.json','tests/test_hyjal.lua','tests/zone_checks.lua',
 'addon/AzerothKart/Assets/Tracks/MountHyjal/Background1.tga','addon/AzerothKart/Assets/Tracks/MountHyjal/Canopy.tga',
 'addon/AzerothKart/Assets/Tracks/MountHyjal/Preview.tga',
 'docs/art/tracks/mount-hyjal.md','docs/art/tracks/mount_hyjal-overview.png','docs/art/tracks/mount_hyjal-review.png',
 'docs/art/tracks/mount_hyjal-sources.txt',
 'scripts/winterspring_survey.json','tests/test_winterspring.lua',
 'addon/AzerothKart/Assets/Tracks/Winterspring/Background1.tga','addon/AzerothKart/Assets/Tracks/Winterspring/Canopy.tga',
 'addon/AzerothKart/Assets/Tracks/Winterspring/Preview.tga',
 'docs/art/tracks/winterspring.md','docs/art/tracks/winterspring-overview.png','docs/art/tracks/winterspring-review.png',
 'docs/art/tracks/winterspring-sources.txt',
 'docs/art/ui/race-screens-review.png',
 'addon/AzerothKart/Assets/Karts/SteamTank.tga','addon/AzerothKart/Assets/Karts/DwarvenBiker.tga',
 'addon/AzerothKart/Assets/Karts/GryphonRider.tga','addon/AzerothKart/Assets/Karts/Gyrocopter.tga',
 'scripts/build_effect_sprites.py','scripts/preview_effects.py','docs/art/effects/drift-boost.md',
 'addon/AzerothKart/Assets/Effects/Particles.tga','addon/AzerothKart/Assets/Effects/Flame.tga',
 'addon/AzerothKart/Input.lua','addon/AzerothKart/Loop.lua',
 'addon/AzerothKart/Performance.lua','tests/test_performance.lua',
 'addon/AzerothKart/Presentation.lua','tests/test_presentation.lua',
 'addon/AzerothKart/Checkpoints.lua','tests/test_checkpoints.lua',
 'addon/AzerothKart/Laps.lua','tests/test_laps.lua',
 'addon/AzerothKart/Race.lua','tests/test_race.lua',
 'addon/AzerothKart/Highscores.lua','addon/AzerothKart/SoloRecords.lua',
 'addon/AzerothKart/ScoreChannelProbe.lua','tests/test_score_channel_probe.lua',
 'tests/test_highscores.lua','tests/test_solo_records.lua','docs/HIGHSCORES.md',
 'addon/AzerothKart/UI.lua','addon/AzerothKart/Core.lua','tests/run.lua',
 'addon/AzerothKart/RaceProtocol.lua','tests/test_race_protocol.lua',
 'addon/AzerothKart/PeerSession.lua','tests/test_peer_session.lua',
 'addon/AzerothKart/ClockProtocol.lua','tests/test_clock_protocol.lua',
 'addon/AzerothKart/StartClock.lua','tests/test_start_clock.lua',
 'addon/AzerothKart/RaceStart.lua','tests/test_race_start.lua',
 'addon/AzerothKart/SessionTransport.lua','tests/test_session_transport.lua',
 'addon/AzerothKart/GroupProbe.lua','tests/test_group_probe.lua','docs/GROUP_DELIVERY.md',
 'addon/AzerothKart/NetworkProbe.lua','addon/AzerothKart/TransportProbe.lua',
 'tests/test_network_probe.lua','tests/test_transport_probe.lua',
 'tests/test_input.lua','tests/test_loop.lua','tests/test_ui.lua','tests/test_handling.lua','scripts/test_lua.py',
 'requirements-dev.txt','docs/experiments/network-ledger.csv',
 'scripts/install_local.ps1','tests/test_install_local.ps1',
 'addon/AzerothKart/Throttle.lua','addon/AzerothKart/Telemetry.lua','addon/AzerothKart/Ghost.lua',
 'addon/AzerothKart/RoomProtocol.lua','addon/AzerothKart/Room.lua','addon/AzerothKart/PartyRace.lua',
 'addon/AzerothKart/GroupRace.lua','tests/test_throttle.lua','tests/test_telemetry.lua','tests/test_ghost.lua',
 'tests/test_room_protocol.lua','tests/test_room.lua','tests/test_party_race.lua','tests/test_group_race.lua',
 'addon/AzerothKart/NetCheck.lua','tests/test_net_check.lua',
 'docs/PARTY_RACE.md','docs/adr/0024-party-races-over-the-group-channel.md','docs/art/ui/party-race-review.png',
 # The front page's pictures: the owner's own screenshots of 2026-12-20 (docs/screenshots/README.md).
 'docs/screenshots/README.md','docs/screenshots/home.png','docs/screenshots/choose-track.png',
 'docs/screenshots/choose-kart.png','docs/screenshots/race-thunder-bluff.png','docs/screenshots/race-undercity.png',
 'docs/screenshots/results.png','docs/screenshots/party-race.png',
 'docs/evidence/2026-12-20-release-1.0.0-in-the-client.md',
 'docs/evidence/2026-12-20-party-races-and-score-exchange.md',
 # Publishing a version: the tag-triggered workflow and its script (docs/RELEASE.md).
 '.github/workflows/release.yml','scripts/publish_release.py','tests/test_publish_release.py',
]
# Out of the public repository since 2026-12-20 (docs/DEVELOPMENT.md, "Agent instruction files"):
# the agents' instruction files are working files in each folder's root and must stay untracked;
# the kick-off prompts and the unconnected leaderboard store are gone from main.
LOCAL_ONLY=('AGENTS.md','CLAUDE.md')
REMOVED=('PROMPT_01_MASTER.md','PROMPT_02_SCHEDULED_CONTINUE.md','services',
 'tests/test_leaderboard_store.py','scripts/export_score_catalog.py')
errors=[]
for name in REQUIRED:
 if not (ROOT/name).is_file(): errors.append(f'Missing {name}')
def present(name):
 # A file, or a folder holding one; Python's own cache folders left behind by old test runs do not count.
 path=ROOT/name
 if path.is_dir(): return any(f.is_file() and '__pycache__' not in f.parts for f in path.rglob('*'))
 return path.is_file()
for name in REMOVED:
 if present(name): errors.append(f'{name} is back: it was removed from the public repository')
if (ROOT/'.git').exists():
 import subprocess
 try:
  tracked=subprocess.run(['git','-C',str(ROOT),'ls-files','--',*LOCAL_ONLY],capture_output=True,text=True,timeout=30)
  for name in tracked.stdout.split():
   errors.append(f'{name} is tracked: it is kept outside the public repository')
 except (OSError,subprocess.SubprocessError):
  pass  # no git here: the links below are still checked
ignore=(ROOT/'.gitignore').read_text('utf-8').splitlines()
for name in LOCAL_ONLY:
 if '/'+name not in ignore: errors.append(f'.gitignore does not keep {name} out')
for tocname in ('AzerothKart.toc','AzerothKart_Camelot.toc'):
 toc=ADDON/tocname
 if not toc.is_file(): errors.append(f'Missing {toc}') ; continue
 lines=toc.read_text('utf-8').splitlines()
 # The live client, 1.60.1, and 1.60.2, which was on the test realm when 1.1.0 was prepared.
 if '## Interface: 16001, 16002' not in lines: errors.append(f'{tocname}: unexpected interface')
 if '## SavedVariables: AzerothKartDB' not in lines: errors.append(f'{tocname}: missing SavedVariables')
 loads=[x.strip() for x in lines if x.strip() and not x.startswith('##')]
 if loads!=['Track.lua','MirageRaceway.lua','Circuit.lua','CapitalCities.lua','Dungeon.lua','LayeredTrack.lua','ScarletCrusade.lua','Battlegrounds.lua','ArathiGrass.lua','Zones.lua','Courses.lua','Physics.lua','Input.lua','Loop.lua','Performance.lua','Presentation.lua','Checkpoints.lua','Laps.lua','Race.lua','Highscores.lua','SoloRecords.lua','ScoreSync.lua','ScoreDiscovery.lua','ScoreSharing.lua','UI.lua','Menu.lua','RaceProtocol.lua','PeerSession.lua','ClockProtocol.lua','StartClock.lua','RaceStart.lua','LiveProtocol.lua','LiveRace.lua','RaceGrid.lua','NetworkProbe.lua','TransportProbe.lua','SessionTransport.lua','GroupProbe.lua','ScoreChannelProbe.lua','Throttle.lua','Telemetry.lua','Ghost.lua','RoomProtocol.lua','Room.lua','PartyRace.lua','GroupRace.lua','NetCheck.lua','MinimapButton.lua','Core.lua']:
  errors.append(f'{tocname}: unexpected source load order: {loads}')
 for f in loads:
  if not (ADDON/f).is_file():errors.append(f'{tocname}: missing {f}')
 expected_toc='base' if tocname=='AzerothKart.toc' else 'Camelot'
 if f'## X-AzerothKart-TOC: {expected_toc}' not in lines:
  errors.append(f'{tocname}: missing discovery probe marker')
 # Both flavors must load exactly once into the same namespace and metadata.
 if len(loads)!=len(set(loads)): errors.append(f'{tocname}: duplicate module load')
 # The name and version a player sees: plain, and the same in both TOCs and in Core.lua.
 if '## Title: Azeroth Kart' not in lines: errors.append(f'{tocname}: the title is not plainly "Azeroth Kart"')
 # The AddOn list's icon: the minimap button's kart, a file the addon ships.
 icons=[x[len('## IconTexture:'):].strip() for x in lines if x.startswith('## IconTexture:')]
 prefix='Interface\\AddOns\\AzerothKart\\'
 if icons!=[prefix+'Assets\\UI\\MinimapIcon.tga']:
  errors.append(f'{tocname}: the AddOn list icon is not the minimap kart: {icons}')
 elif not (ADDON/icons[0][len(prefix):].replace('\\','/')).is_file():
  errors.append(f'{tocname}: the AddOn list icon {icons[0]} is not in the addon')
 core_version=re.search(r'^AK\.version = "(\d+\.\d+\.\d+)"$',(ADDON/'Core.lua').read_text('utf-8'),re.M)
 if not core_version or f'## Version: {core_version.group(1)}' not in lines:
  errors.append(f'{tocname}: version differs from Core.lua AK.version')
raw=(ROOT/'docs'/'PROTOCOL.md').read_text('utf-8')
if '255' not in raw or 'AZKART1' not in raw: errors.append('Protocol missing byte-cap or prefix specification')
if not (ROOT/'docs'/'PROGRESS.md').read_text('utf-8').count('Next exact task'):
 errors.append('PROGRESS missing next-task handoff')
for file in [ROOT/'README.md', *sorted((ROOT/'docs').rglob('*.md')), *sorted((ROOT/'tests').glob('*.md'))]:
 text=file.read_text('utf-8')
 # Markdown links and pictures, and the pictures placed with an <img> tag (the front page's).
 for target in re.findall(r'\]\(([^)\s]+)\)', text)+re.findall(r'<img\b[^>]*?\bsrc="([^"]+)"', text):
  if '://' in target or target.startswith('#'): continue
  path=target.split('#',1)[0]
  if not (file.parent/path).exists(): errors.append(f'{file.relative_to(ROOT)}: broken link {target}')
  elif (file.parent/path).resolve() in [ROOT/name for name in LOCAL_ONLY]:
   # The file is on this machine but not in the repository: the link is dead for every reader.
   errors.append(f'{file.relative_to(ROOT)}: link to {path}, which is kept outside the repository')
# A surveyed track's sheet tells how to rebuild its pictures: the Warcraft III files its extraction commands
# name must cover every file its generated sources list says the pictures use.
for sheet,listing in (('warsong-gulch.md','warsong_gulch-sources.txt'),('arathi-basin.md','arathi_basin-sources.txt'),
  ('alterac-valley.md','alterac_valley-sources.txt'),('felwood.md','felwood-sources.txt'),
  ('mount-hyjal.md','mount_hyjal-sources.txt'),('winterspring.md','winterspring-sources.txt')):
 tracks=ROOT/'docs'/'art'/'tracks'
 if not (tracks/sheet).is_file() or not (tracks/listing).is_file(): continue  # reported above as missing
 patterns=[re.compile(p,re.I) for p in re.findall(r'wc3casc\.py %W3% extract "([^"]+)" WC3',(tracks/sheet).read_text('utf-8'))]
 if not patterns: errors.append(f'{sheet}: no extraction command for its pictures\' Warcraft III files')
 used=[line.split()[-1] for line in (tracks/listing).read_text('utf-8').splitlines() if 'w3mod:' in line and not line.startswith('#')]
 if not used: errors.append(f'{listing}: names no Warcraft III file')
 for name in used:
  if patterns and not any(p.search(name) for p in patterns):
   errors.append(f'{sheet}: its extraction commands do not fetch {name}, which {listing} says the pictures use')
# A zone run's pictures (Zones.lua `tiles`, `canopy`) are in its folder, each the size of its box, and nothing else is.
zones=(ROOT/'addon'/'AzerothKart'/'Zones.lua').read_text('utf-8')
catalogue=(ROOT/'addon'/'AzerothKart'/'Courses.lua').read_text('utf-8')
def tga_size(path):
 head=path.read_bytes()[:18] if path.is_file() else b''
 return (int.from_bytes(head[12:14],'little'),int.from_bytes(head[14:16],'little')) if len(head)==18 else None
for zone,body in re.findall(r'^Zones\["(\w+)"\] = \{$(.*?)^\}$',zones,re.M|re.S):
 named=re.search(r'id="'+zone+r'"[^{}]*background=TRACKS \.\. "(\w+)\\\\Background1\.tga"',catalogue)
 if not named: errors.append(f'Zones.lua: Courses.lua gives {zone} no background'); continue
 folder=ROOT/'addon'/'AzerothKart'/'Assets'/'Tracks'/named.group(1)
 boxes=[tuple(int(v) for v in box) for box in re.findall(r'\{x0=(\d+),y0=(\d+),x1=(\d+),y1=(\d+)\}',body)]
 if not boxes: errors.append(f'Zones.lua: {zone} has no pictures')
 for number,(x0,y0,x1,y1) in enumerate(boxes,1):
  if tga_size(folder/f'Background{number}.tga')!=(x1-x0,y1-y0):
   errors.append(f'{named.group(1)}/Background{number}.tga: missing, or not the {x1-x0} x {y1-y0} of its box in Zones.lua')
 canopy=re.search(r'canopy=\{width=(\d+), height=(\d+),',body)
 if not canopy or tga_size(folder/'Canopy.tga')!=(int(canopy.group(1)),int(canopy.group(2))):
  errors.append(f'{named.group(1)}/Canopy.tga: missing, or not the size Zones.lua says')
 for stray in sorted(folder.glob('Background*.tga')):
  if stray.stem not in {f'Background{n}' for n in range(1,len(boxes)+1)}: errors.append(f'{named.group(1)}/{stray.name}: no box in Zones.lua')
ledger=ROOT/'docs'/'experiments'/'network-ledger.csv'
if ledger.is_file():
 rows=list(csv.reader(ledger.read_text('utf-8-sig').splitlines()))
 if not rows or len(rows[0])!=len(set(rows[0])): errors.append('Network ledger missing/duplicate headers')
 elif not {'data_attempts','ack_matched_unique','ack_timeouts_at_deadline','rtt_p95_ms','reordered_unique','throttle_events'} <= set(rows[0]):
  errors.append('Network ledger missing measurement fields')
 elif any(len(row)!=len(rows[0]) for row in rows[1:]): errors.append('Network ledger row/header width mismatch')
if errors:
 for e in errors: print('FAIL',e)
 sys.exit(1)
print(f'STATIC PASS: {len(REQUIRED)} expected paths; TOC order; protocol docs; local links; network ledger; no Lua runtime executed.')
