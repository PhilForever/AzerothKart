# Changelog

## 1.2.1 — Everlook as it is, and no more whispers to friends who have logged off; ready to publish (2026-12-23, `claude/front-page`)
**The chat.** The owner: "So far the only person with the addon is getting a lot of "No player named '...' is currently playing"" (his own character's name in it), "this supposedly started with 1.0.0 Azeroth Kart, can you check this out and report back to me?" It did ([cause, numbers, behaviour](docs/AUTOMATIC_SCORES.md#when-a-partner-logs-off)):
- **Cause:** the score exchange greets each partner by a hidden whisper once a minute, and went on for half an hour after a partner had logged off, or without end while he stayed listed in the party. The server answers each such whisper with that line, in the chat of the one who is still there. Reproduced with the released files of 1.0.0 and 1.2.0: 29 lines in half an hour; 120 in two hours of a party.
- **Fixed** (`ScoreSharing`, `ScoreSync`, `ScoreDiscovery`): nobody known to be gone is whispered; the server's own line, or "... has gone offline", stops it at once; the one line that can still come of a whisper of the addon's is kept out of the chat windows, and only that one; and a partner who is merely silent is greeted at doubling pauses. He is taken up again as soon as he is heard from. The wire is unchanged: old and new versions exchange scores as before, **and the player who sees the lines is the one who has to update.**
- **Tests:** `test_score_sharing`'s pretend server answers whispers to people who are gone, its chat windows ask the filters; the report's situation and every way out of it, the player's own whisper, a client that is told nothing; `test_score_sync`, `test_score_discovery`. All three fail on the code of 1.2.0.

**Everlook.** The owner, with a picture of the town: "Wrong structures for Everlook, and they should only be on the right side. It's literally a steamwheedle cartel city is it not? something like that, with walls all around it. It's snowy and we should see everlook wall and some buildings and entrance on the right hand side, and only a flight path on the outside somewhere at the start line. Remove the advert signs and remove buildings outside of the wall, look at the image" ([the course](docs/art/tracks/winterspring.md))
- **Everlook:** a wall of plaster under snow with round, orange-capped posts, all round the town, in the bend on the right of Winterspring's start; its gate toward the road; inside only, five round huts, a large round house, the inn, the workshop with its sign on an arm, two stalls, pines. Outside only the wind riders' roost, on the left by the start line. All four racing signs, both igloos, the munitions store, the stall, the second nest, the snowmen and the zeppelin are gone. The first gate stands before the wall (it was 112 units farther on).
- **Its meshes are this project's own** (`city_meshes.py`: `town_wall`, `town_post`, `town_gate`, `town_hut`, `town_hall`, `town_inn`, `town_workshop`, `town_stall`), in Warcraft III's textures: a city house's plaster, the igloo's ice blocks, the goblin laboratory's iron, copper and wood, Lordaeron's snow. A mesh may be made to measure ("town_wall:-92,30"); new paints: laid so many times (`tile`), washed or dyed in one colour (`wash`, `dye`), folds, teeth, a lattice.
- **Generators:** ground levelled under a town (`mounds`), trodden snow and light inside its wall (`courts`), paths trodden off the road (`paths`). Off unless a layout asks: every other course's files are unchanged.
- **Winterspring keeps version 1:** the road, its length and its finish are the same, so times set on 1.2.0 stand, and a client on 1.2.0 can still race it with one on 1.2.1 (each sees its own town, and the older one can drive where the wall is).
- **Tests:** `test_winterspring` asks that the wall shuts the town, and that the street stays open beside it. Not installed; nothing of it run in the client.

## 1.2.0 — Winterspring, the third zone run and the Road to Hyjal's first (2026-12-22, `claude/front-page`)
The owner, with his line drawn on the zone's map: "get started on Winterspring. Let's make it start at the flightpath outside Everlook, then down to Darkwhisper Gorge, ending in the tunnel at the end into hyjal. Add it at the top of Joruney to hyjal in the map selection. Stick to the theme as well." ([the course](docs/art/tracks/winterspring.md))
- **The course:** one run of 11,206 units along Winterspring's own road at its real length, from the wind riders' nests outside Everlook to the inside of the tunnel to Hyjal; eight gates, a bridge of rock over Frostwhisper Gorge, five tunnels. In `Zones.lua`; `Assets/Tracks/Winterspring/` (twenty-one pictures, the canopy's and a preview); a cell in `TrackThumbs.tga`. Listed first in its cup.
- **Tunnels:** the rock over each is a piece of the canopy that hides the way under it and fades as the player's kart goes in; the way inside is in the ground's picture. No addon code was needed for it.
- **The canopy is drawn from the north down** (`UI.lua`, all three zone runs): what stands nearer covers what stands behind it. Each tree used to keep one texture by its number along the road, and where the road does not run north a trunk could be drawn over the crown in front of it: 83 of Mount Hyjal's 209 overlapping pairs, 56 of Felwood's 312.
- **Measured from his client:** `scripts/winterspring_survey.json` (map `kalimdor`): ground, heights and water over 3840 × 8192 units and 4,383 placements; numbers only.
- **Generators:** `zone_paint.py`: ways through the rock and over a gulf with its haze and mist, snow drifting over the road, lights that stay inside a tunnel, a canopy sheet packed by trying orders until one fits. `battleground_paint.py`: packed snow and a burnt road by the share a stretch gives them. `battleground_sprint.py`: gates passed southwards, each where the road crosses its line the gate's own way. `city_meshes.py`: a serpent's spine. All off unless a layout asks; every other course's files are unchanged.
- **Scores and multiplayer:** as the other two: its times stay on the player's own board, and its codes (`H`, the seventeenth track) are appended.
- **Menus and readme:** the track, its preview and copy; the players' readme counts seventeen tracks and names the Road to Hyjal's three. So do `README.md` and the page text.
- **Tests:** `test_winterspring` (new) on `tests/zone_checks.lua`, which gained tunnels and bridges of rock; `test_ui` asks that the trees in view take the pool's textures from the north down, on all three; the catalogue's counts. Not installed; nothing of it run in the client.

## 1.1.0 — the minimap button and the Road to Hyjal, ready to tag (2026-12-22, `claude/front-page`)
The owner: "I've pushed the past updates to git but I dont see them on curseforge, check pls". A push to `main` publishes nothing: a version tag does, and `v1.0.0` was the only one. This version makes the work since 1.0.0 one that can be tagged. The players' own summary is [docs/release/CHANGELOG.md](docs/release/CHANGELOG.md); the entries below this one, down to 1.0.0's, describe what is in it. **Not published by this: the tag is the owner's** ([how](docs/RELEASE.md#release-110-prepared-2026-12-22)). Not installed; nothing that is new in it has run in the client.
- **Version 1.1.0** in both TOCs and `AK.version`. The number is not on the wire: clients of 1.0.0 and 1.1.0 meet as before, but for the two new courses.
- **`## Interface: 16001, 16002`** in both TOCs: the live client, 1.60.1, and 1.60.2, which is on the test realm. The AddOn list then does not call the addon out of date the day 1.60.2 goes live, and the file on CurseForge is tagged for both, as the owner tagged 1.0.0 by hand. Not run on 1.60.2.
- **The release job asks CurseForge first:** `publish_release.py curseforge-check` now runs before the build, so that a token, a project or a game version CurseForge does not take stops the job before the GitHub release is made, not after.
- **Texts:** `README.md` and [the page text](docs/release/DESCRIPTION.md) count sixteen tracks in five cups and name the Road to Hyjal, the minimap button and the two tracks whose times stay on one's own board.
- **Tests:** the game versions this repository's TOCs name, and the order of the release job's steps (`test_publish_release`); the validator's interface line.

## Unreleased — Mount Hyjal, the second zone run (2026-12-22, `claude/front-page`)
The owner: "Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top"; then "get started on Hyjal please". ([the course](docs/art/tracks/mount-hyjal.md))
- **The Road to Hyjal's second course,** and the longest there is: one run of 19,744 units along Mount Hyjal's one road at its real length, from the tunnel out of Winterspring to the door of the Hyjal Summit raid; eight gates, four bridges. In `Zones.lua` beside Felwood; `Assets/Tracks/MountHyjal/` (forty pictures, the canopy's and a preview); a sixteenth cell in `TrackThumbs.tga`. No addon code was added for it.
- **The country changes along the road:** eight stretches, each with its own trees, plants and light, from night-blue foothills by the green Felblood Scar and the ash of Mourning's Rest to the violet haze under the World Tree.
- **Things over the road:** the tunnel's mouth, a rock arch and two of the World Tree's roots are in the canopy, above the karts, and fade over the player's as the crowns do.
- **Measured from his client:** `scripts/hyjal_survey.json` (map `kalimdor`): ground, heights and water over 7680 × 4864 units and 5,647 placements; numbers only.
- **Generators:** `zone_paint.py`: stretches and moods, spans, the client's lamps and fires with their flames, slime that shines, wisps, undergrowth by stretch, a canopy sheet packed tighter where rows would not fit 2048. `wc3render.py` draws Reforged's remade models (`_de`): their large textures read from a smaller stored copy, what lies under the ground left out. `city_meshes.py`: a risen root and the raid's door. All off unless a layout asks; every other course's files are unchanged.
- **Fixed in the generator on the way:** two neighbouring groups of pictures could lie over one another by a strip (`cover`); the tests refused it. Felwood's do not.
- **Scores and multiplayer:** as Felwood: its times stay on the player's own board, and its codes (`G`, the sixteenth track) are appended.
- **Menus and readme:** the track, its preview and copy; Felwood's no longer says it is the longest road; the credits name the Road to Hyjal.
- **Tests:** `test_hyjal` (new) with what every zone run is asked in `tests/zone_checks.lua`, which `test_felwood` now uses too; `test_ui` drives both and under each arch; the catalogue's counts. Not installed; nothing of it run in the client.

## Unreleased — Felwood, the first zone run (2026-12-22, `claude/front-page`)
The owner: "Alright, lets make some maps. Start with Felwood. Bottom to top." Shown a first version at one unit to the yard: "Nah, felwood road should be long. Trees big. It's literally the deep dark woods and the road through is long". ([the course](docs/art/tracks/felwood.md))
- **A fifth cup, Road to Hyjal, and its first course:** Felwood, one run of 15,968 units up the zone's own road at its real length, from the Ashenvale border to Timbermaw Hold: near twice Alterac Valley's, eight gates, two bridges over brooks, no fences, no ice. `Zones.lua` (new, generated), `Assets/Tracks/Felwood/` (thirty-two pictures of the ground a camera can show, the great trees' picture and a preview) and a fifteenth cell in `TrackThumbs.tga`.
- **A canopy:** great trees beside the road are drawn above the karts, so the road runs under their crowns; one fades as the player's kart comes under it (`Presentation.canopyCrop`, `canopyAlpha`; `UI.lua`'s pool of twenty-four; `Zones.lua` `canopy`). A course's pictures may now be boxes anywhere in its world, up to forty of them, and need not cover it.
- **Measured from his client:** `scripts/felwood_survey.json` (map `kalimdor`): the ground textures' weights, heights and water every eight units over 5248 × 11392 units at three units to the yard, and 9,198 placements; numbers only.
- **Generators:** `scripts/zone_layouts.py`, `scripts/build_zone_tracks.py` and `scripts/zone_paint.py` (new): the woods, the ground a camera can show, and its painting in parts that meet exactly, with a gloom under the trees; on the battlegrounds' own painters, which gained what a zone needs, all off unless a course asks. `scripts/wdt_tiles.py` (new) names a continent's tiles from its own WDT.
- **The release package** converts a zone's pictures though `Courses.lua` names only the first (`build_release.follows_first`).
- **`Courses`:** a circuit's data comes from `Battlegrounds.lua` or from the file its `source` names; a zone run without its grid is refused.
- **Scores:** Felwood's times are saved and shown on the player's own board and are not exchanged. The exchange's greeting has no slot for a fifteenth course, and changing it would cut 1.0.0 players off from every board (`ScoreSync.Carries`; the greeting is still 1.0.0's, pinned in `test_score_sharing` and measured against 1.0.0's own files). The board says "Saved on this computer | Not shared with other players yet"; a best is placed and celebrated on it ("#1 of 1 on your own board").
- **Multiplayer:** Felwood's codes are appended (the invitation's `F`, the room's fifteenth track). A client on 1.0.0 reads neither while Felwood is chosen.
- **The players' readme and the in-game credits** name Felwood, the fifth cup and the minimap button.
- **Budget:** the window's pool is 137/307/297 (the fifth cup's tab on the two track lists; thirty-six more tiles and the canopy's twenty-four).
- **Rebuild commands corrected:** Warsong Gulch's and Arathi Basin's sheets each left out a file their builds read (the palisade's texture; the hay models, loaded though none is drawn). `tests/test_rebuild_commands.py` (new) and the validator now hold every surveyed track's commands to what its layout and its sources list name.
- **The Lua suite collects after each test file** (`tests/run.lua`, `scripts/test_lua.py`): with Felwood's data in every mock client, about one full run in three ran out of memory in `test_session_transport`, the shared Lua state's collector having fallen behind (1,867 MB held in a failed run, 2 MB after a full collection). Test harness only.
- **Tests:** `test_felwood`, `test_wdt_tiles` and `test_zone_pictures` (new), `test_ui`, `test_presentation`, `test_score_sharing`, `test_menu`, `test_telemetry` and the catalogue's counts elsewhere; the release test counts 95 pictures. Not installed; nothing of it run in the client.

## Unreleased — an icon in the AddOn list (2026-12-21, `claude/front-page`)
The owner, with a screenshot of the game's AddOn list showing a question mark beside Azeroth Kart: "no icon here?"
- **Both TOCs:** `## IconTexture: Interface\AddOns\AzerothKart\Assets\UI\MinimapIcon.tga`, the minimap button's kart. The list showed the client's question mark because the TOCs named no icon.
- **`validate_project.py`:** both TOCs must name that icon, and the addon must ship it.

## Unreleased — a minimap button (2026-12-21, `claude/front-page`)
The owner: "Let's add an optional minimap icon yeah? on by default but able to turn off in settings." ([the button](docs/art/ui/minimap-button.md))
- **`MinimapButton.lua`** (new, loaded before `Core.lua`): a kart in the client's own round minimap ring on the minimap's rim. Click opens or closes the window as `/azkart` does, right-click opens Settings, a drag moves it round the rim (square and partly square minimaps from minimap addons included), and a tooltip says so. Made once at load; a failure costs only the button and says so in the chat.
- **Settings → Minimap button**, on by default. The rows moved closer (64 units apart) to fit it, and "Settings are saved for your account." moved down beside Back.
- **Saved:** `preferences.minimap` (boolean, default true) and `preferences.minimapAngle` (the place, default 200 degrees), read defensively like the other fields.
- **Art:** `Assets/UI/MinimapIcon.tga`, 32×32, the Steam Tank's own frame side on without its shadow, from `scripts/build_minimap_icon.py` (`--check`, `--preview`). The ring, disc and glow are the client's own textures, by file ID.
- **Budget:** the window's pool is 135/247/297 (the check's button and two labels); the button's frame and three textures sit outside it. `test_menu` covers the button (18 deliberate faults caught); the release test counts 61 TGAs.

## Unreleased — CurseForge project 1890117 in the TOCs; a setup check (2026-12-20, `claude/front-page`)
The owner created the CurseForge project (1890117, awaiting approval) with 1.0.0 as its first file and stored the token as `CF_API_KEY`.
- **Both TOCs:** `## X-Curse-Project-ID: 1890117`. The only change to the addon's files; it ships with the next version.
- **`publish_release.py curseforge-check`** and the workflow job "Check the CurseForge setup": the token, the project number and the game version, with nothing uploaded; on a push to `main` that changes the workflow, the script or a TOC, and by hand. The release job runs on tag pushes only.

## Unreleased — publishing by tag (2026-12-20, `claude/front-page`)
The owner: "take me through how to setup automatic push from github to curseforge, we've done it before but i forget".
- **`.github/workflows/release.yml`:** a pushed tag `v<version>` checks the version and its notes, runs the offline checks, builds the package with `scripts/build_release.py`, creates the GitHub release with the ZIP and uploads the ZIP to CurseForge. ForeverRank's BigWigs packager is not used: it would ship the uncompressed pictures.
- **`scripts/publish_release.py`** (standard library only): `check`, `notes`, `curseforge`, through CurseForge's documented upload API; the token comes from the `CF_API_KEY` secret and is never printed; the game version is looked up for the TOC's interface (16001 is 1.60.1). `tests/test_publish_release.py` runs it against a stand-in server. How to set it up: [docs/RELEASE.md](docs/RELEASE.md#publishing-a-version). Not yet run on GitHub or against CurseForge.

## Unreleased — the public repository tidied (2026-12-20, `claude/front-page`)
The owner, about to publish, with a picture of the repository's root: "we need to clean up the github more I think I see some files that really dont need to be there". Asked about the two kinds that were a choice, he answered: remove both agent files; remove the leaderboard store. Version 1.0.0 was published on GitHub the same evening (tag `v1.0.0` at `e4a4642`); this entry comes after it and changes nothing in the addon.
- **Out of the repository:** `PROMPT_01_MASTER.md` and `PROMPT_02_SCHEDULED_CONTINUE.md` (Codex's kick-off prompts); `AGENTS.md` and `CLAUDE.md` (the agents' instructions, now working files in each folder's root, ignored by Git); `services/` (the unconnected central leaderboard store) with `tests/test_leaderboard_store.py` and `scripts/export_score_catalog.py`. All remain in the history at `e4a4642`; [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md#agent-instruction-files) says how to get them back and what follows for the two agents.
- **A Windows user name out of the documents:** 41 lines in five documents gave paths under the developer's user folder by name; they now read `%USERPROFILE%`. Older versions of those files in the history still hold it.
- **One maintainer (later the same evening):** the owner made Claude the sole maintainer of the addon. The development notes say so, and `docs/PROGRESS.md` is written directly from now on; it opens with the decision and December's six entries that were waiting in the handoff.
- **Links:** what pointed at the removed files points at their last version or is plain text; two dead links to a file on the developer machine are plain text. The validator passes without exceptions for the first time, refuses a link to a file kept outside the repository, and refuses the removed files coming back unnoticed.

## Unreleased — 1.0.0 on `main`, a livelier front page, the owner's screenshots (2026-12-20, `claude/front-page`)
The owner, with seven screenshots from the live client: "branch pushed. Write a more fun front page to github. Yes, merge branch, and clean up the branching (remove all if unnecessary?). The compression worked good. I just pasted some screenshots here to use for github and curseforge, and marketing". Nothing in the addon changes: the 1.0.0 package is as built from `2002460`.
- **`main` holds 1.0.0.** [Pull request 1](https://github.com/PhilForever/AzerothKart/pull/1) merged `claude/party-race` into `main` with a merge commit (`edfd14c`), at his instruction. The 24 other branches on GitHub were removed after checking that each was contained in it; `main` is the only branch there.
- **The package works in the live client:** it loads, and the compressed track pictures look right to him; his screenshots show three of the sixteen ([evidence](docs/evidence/2026-12-20-release-1.0.0-in-the-client.md)). A party race on 1.0.0 has not been run there.
- **Front page:** `README.md` says the same things in a livelier voice and shows the game: the title screen, the track and kart choosers, two races, the results and the Party Race screen.
- **Screenshots:** [docs/screenshots](docs/screenshots/README.md), seven of his own from the client, cropped to the game, one other player's name covered. They are his exception to the rule that no picture from the client is in the repository, and the only ones.
- **Validator:** the pictures placed with an `<img>` tag are checked like Markdown links; the screenshots and the evidence note are required paths.
- **Later the same day (the owner's questions; `claude/front-page`):** the Party Race screenshot shows the other player's name again ("No reason to cover the name."). The front page and the page text said times travel between guildmates and group members "and no further"; that was wrong and is corrected: a client exchanges its whole board, so times are passed on from player to player. His saved file shows it working in the game for the first time (a party member's solo time on his board) and nine more party races of two on nine courses ([evidence](docs/evidence/2026-12-20-party-races-and-score-exchange.md)). Recorded as known limits, not changed: sharing stops with more than 32 possible partners, and a time carries no ruleset or faction. No addon file changes.

## 1.0.0 — the first version to be published (2026-12-20, `claude/party-race`)
The owner: "I want to publish", then: "Name: Azeroth Kart. Multiplayer is no longer experimental. No beta."; on the art's redistribution status, "No need to judge the legal side. Leave it alone."; the pictures compressed "as long as no visible quality is lost"; "Write a description, changelog and player readme, I'll provide screenshots"; "Gonna be on GitHub and Curseforge." The players' own summary of this version is [docs/release/CHANGELOG.md](docs/release/CHANGELOG.md); every entry below this one describes work that is in it. Offline checks only for what this entry changes; **not run in the client**.
- **Name and version:** the addon list shows "Azeroth Kart" (the "[Dev Prototype]" tag is gone), version 1.0.0 in both TOCs and `AK.version`; the validator keeps the three equal.
- **No "experimental" or "soon":** the home button was already plain "Multiplayer" with party races wired and now is in every case; the two-player duel screen's badge is "TWO-PLAYER DUEL" (was "EXPERIMENTAL: TWO PLAYERS"), its text and the duel's status lines drop the word, and an unavailable duel says "NOT AVAILABLE" (was "COMING SOON"). The duel's results still say that they are local and unverified, because they are.
- **A release package:** `scripts/build_release.py` builds `release/AzerothKart-1.0.0.zip` with a manifest of every file's SHA-256. It turns 16 of the 17 track backgrounds into the client's BLP format with DXT1 colour (`scripts/blp.py`, numpy only) and renames them in its copy of `Courses.lua`: **337 MB installed becomes 132 MB, the ZIP 126 MB becomes 38 MB.** Everything else is copied byte for byte; the source tree keeps every picture uncompressed. Mirage Raceway's background stays uncompressed because the loss showed there; karts, menus, effects and previews are not touched. `--pictures original` builds the uncompressed package. [How it was judged](docs/RELEASE.md#release-100-the-owners-decision-2026-12-20).
- **Texts:** the shipped `README_ADDON.md` is now the players' readme (it was a developer note); [docs/release/DESCRIPTION.md](docs/release/DESCRIPTION.md) is the page text; the repository's `README.md` is the players' page and its former content is [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md), unchanged but for its links.
- **Housekeeping:** `.gitignore` ignores `/release/` at the root only (it also hid `docs/release/`); `AGENTS.md` names `docs/DEVELOPMENT.md` in the reading list.
- **Tests:** `tests/test_release_package.py` (new, 14 tests: the DXT1 encoder and decoder, the BLP2 layout, an independent reader, the policy over the real pictures, the rewritten catalogue equal to the source's under Lua); `test_menu` (the labels); the validator (name and version).

## Unreleased — The Party Race screen as single player shows things; `/azkart` (2026-12-19, `claude/party-race`)
The owner, after his first party race in the client, with a screenshot of the screen: "join button appears under track selection, not in the room window, and track selection is only text - make it more like singleplayer. also add kart selection here or keep it in main menu? also, i want the command to be /azkart - easier to say". Offline tests only; **not run in the client**, and not in the build installed there.
- **Join is in the room window.** Rooms open in the group are listed inside the window on the right, each on two lines (whose room; its track, racers, and "racing now" or "full") with its own **Join** button beside it. With no room the window says so. A room's Ready, Start Race and Leave buttons show only in a room.
- **The track as single player shows it.** A tile with the track's picture, name, laps and gates in place of the text button that stepped through the courses; a click opens the **Choose a Track** screen (cups, pictures, the large preview) with **Use This Track** in place of "Next: Choose Kart". A pick there loads nothing; Back changes nothing. A room's host changes the track the same way, in the lobby and after a race.
- **The kart is on the screen too.** A tile with the kart's portrait, name and handling; a click opens the garage, and Done or Back returns to the party screen or the room. In a room the kart can be changed in the lobby until Ready; the tile says when it is locked. The main menu's Garage is unchanged.
- **A kart chosen in a room goes to the room first** (`UI.SelectKart`): a choice the room refuses is not shown as chosen, so a racer's own kart is always the one the others see. Before, the picture changed and the room's refusal was ignored.
- **`/azkart`** is the command. `/akart` and `/azerothkart` still work. Chat lines and the addon's readme say `/azkart`.
- **No change to the messages**, so this build and the one before it race together.
- **Budget:** 133 frames / 240 textures / 283 font strings → 134 / 247 / 295.
- **Tests:** `test_menu` (the screen's states, the tiles, both choosers and their ways back), `test_group_race` (five clients choose the track and a kart through the screens; a ready racer's kart is refused), `test_ui` (the room asked first; a failed picture puts the room back; the three slash names); the layout check with the host's lobby and both choosers on every track.

## Unreleased — Party races for up to eight; score partners without a chat channel (2026-12-05, `claude/party-race`)
The owner, a month after WoW Forever went live: "I really want multiplayer to work, with at least 5 people. And global or regional high scores for singleplayer ... I know we have separated work between GPT and Claude here, but for now, do what you must." Proposed; offline tests only; **nothing run in the client**. Copied into the owner's live client on 2026-12-12 at his request, with a ZIP for his friends, for the first live test. [How it works and the first live test](docs/PARTY_RACE.md), [ADR 0024](docs/adr/0024-party-races-over-the-group-channel.md).
- **Why two-player races stopped after ten seconds:** the client allows each addon-message prefix ten messages at once and one more a second; the race sent two a second on one prefix.
- **Party Race (Multiplayer on the home screen):** in a party or raid, one racer opens a room, the others join with one click, everyone readies, the host starts. Up to eight racers, seven other karts on the track with names, the place as "3rd of 6", results for everyone, Next Race on the same or another course. Nobody types a name or a code. A racer or the host leaving never ends the race for the rest.
- **How it stays under the limit:** one logged addon message to the group reaches everyone; a racer's reports go over four prefixes in turn and the addon spends from its own smaller allowance first (`Throttle.lua`), so the client is not asked for more than it gives; it slows down by itself if a realm allows less.
- **Smoother opponents:** a report carries the kart's whole driving state and keys (36 characters, `Telemetry.lua`); each client continues it with the real physics to its own race tick, steers a ghost off walls, and settles differences as a damped offset (`Ghost.lua`). A ghost turns along a wall it meets at a slant, as a driver would, and glides across a change of floor. Offline, with 150 ms of delay, a drawn kart is 6 to 9 units from the real one on average on the raceway, the cities and the open battlegrounds and 11 to 17 in Warsong and the Scarlet corridors (the forecast it replaces, on the same drives: 9 to 30 at the two messages a second the client refuses, 18 to 81 at the one a second it falls back to).
- **The room** (`RoomProtocol.lua`, `Room.lua`, `PartyRace.lua`, `GroupRace.lua`): repeated short notices instead of acknowledged messages; a shared GO from each client's own measured latency; a start line across the road with equal distance to the first gate; karts do not collide; times are each racer's own report and are not saved as solo high scores.
- **The two-player mode** by name and code is unchanged, as "Two-player duel by name".
- **Scores:** the addon no longer joins the hidden `AzerothKartScores` chat channel (and leaves it if an earlier build joined). Score partners are found through a rare guild beacon, the party or raid, and the racers of a room; the exchange itself is unchanged. Reach is the guild and the people it races with, not the whole realm.
- **`/akart check`:** thirteen seconds that measure what the realm really allows (messages at once and a second, a second prefix, echo latency, group and guild channels) and save it for reading afterwards. **`/akart party`:** the room's counters.
- **Budget:** 121 frames / 233 textures / 232 font strings → 133 / 240 / 283.
- **Tests:** `test_throttle`, `test_telemetry`, `test_ghost`, `test_room_protocol`, `test_room`, `test_party_race`, `test_group_race` (five and eight complete clients), `test_net_check` (all new); `test_score_sharing`, `test_ui`, `test_menu`; the layout check with the party screens.

## Unreleased — Native multiplayer throttle recovery (2026-10-29)

- Keep live driving active on a known temporary snapshot throttle; discard
  that pose and reduce output to1Hz, then0.5Hz if refused again. Preserve
  cooldown/reduced cadence through rematches and genuine disconnect handling.
- Extend bounded remote display forecasts for observed peer cadence and
  uneven arrival times, with stale freeze and copied raw throttle diagnostics.
- Remove gate ping sounds in solo and multiplayer; visual feedback remains.
- Focused offline regressions pass. Native repaired racing/turning remains
  pending; this is not a sustainable throughput or release acceptance claim.

## Unreleased — Alterac Valley (2026-10-28, `claude/alterac-valley`)
With Arathi Basin settled, the owner: "Let's get started on Alterac Valley. This is going to be a long sprint. Starting on the horde side - no fences - but allow for driving and drifting a few kart lengths outside the road - after that, our regular speed reduction like grass - and introduce (get help from codex) a new slide mechanic/physics when the karts touch ice in the middle of the map, handling/turning gets way worse on that patch of ice (field of strife)".
- **Measured from his client:** `scripts/alterac_valley_survey.json` (map PVPZone01): the valley's 19 ground textures' weights, its terrain's height and its water every four units over 2048 × 7168 units, and 3,316 placements; numbers only.
- **A sprint on the real road (Circuit.lua's open course, additive, flagged for Codex's review):** `open` (no closing segment) and `laps` 1; from the grid below Frostwolf Village up the valley past Tower Point and Iceblood, across the Field of Strife, past Stonehearth and Icewing, over Dun Baldar's bridge to the finish at Dun Baldar: eight gates, 8,232 units.
- **No fences:** full grip 145 either side of the road's middle (three kart lengths beyond its edge); beyond it, open snow at grass speed to the valley's natural walls (`grassMap`: steep slopes, buildings, rocks, tree trunks); only the bridge has walls, its parapets drawn.
- **The Field of Strife's ice** (`iceMap`, the road across it included): drawn, its data inert; the slide is requested from Codex with a suggested model.
- **Four pictures, drawn as tiles** (`Courses` `tiles`, `Presentation.tileCrop`, three pooled textures in UI; a refused tile refuses the course, Start's guard as for roofs): budget 93 / 99 / 151.
- **Painted from the survey:** the valley's snows, rock and ice as Warcraft III tiles in their measured weights; cliffs; the dirt road and packed snow in calm tiles; the ice glassy; Dun Baldar's bridge with parapets, wing walls and the gorge's depth; the bases and the battle as Warcraft III buildings at the client's places; Northrend pines (their replaceable texture fixed to 34), rocks and the client's scenery.
- **Menu:** "Alterac Valley (soon)" under the Battlegrounds Cup with its copy and the Field of Strife's preview.
- **Tests:** `test_alterac` (new), `test_presentation`, `test_ui`, `test_menu`, `test_circuit`, `test_warsong` (counts; it already fails on the base at line 253). Not installed; the client checks are NOT RUN.

## Unreleased — Arathi Basin version 2 (2026-10-28, `claude/arathi-v2`)
After driving version 1, the owner asked for: no guiding arrow on courses where the way is plain (Warsong keeps it); at the Gold Mine the road down and the road above it as the one real junction, the upper road blocked by "a group of angry alliance players" instead of a fence, and a far more visible drop between the mine and the upper road; the Stables' left side slow grass, a shortcut only with a boost; at the Lumber Mill the other road blocked by something in the way, and "a straight cliff down to the lower road".
- **No arrow** on Arathi (`Courses`), and so no glowing gate.
- **Side roads:** every real road leaving the course runs on, seamless; no fence across it; what stands in it is painted at the street's edge where the karts stop: Alliance soldiers (footmen, riflemen, priests) at the Gold Mine fork and on the Stables' roads, lumber and a broken cart on the lower road under the Lumber Mill, carts and crates on the road to the Blacksmith, Horde grunts on the road to Defiler's Den. The basin's own roads off the course are painted.
- **Cliffs:** steep ground drawn as rock faces (Lordaeron's cliff texture in strata, pale brinks, shaded feet), the pits dimmed by the sky's openness: the Gold Mine's pit under the upper road, the Lumber Mill's cliff down to the lower road, the lap moved to its brink.
- **The Stables' meadow:** slow grass round the barn (`Circuit.lua`: an additive grass plaza, flagged for Codex's review). The owner chose Codex to add the rule that a boost keeps normal speed on grass; until then the meadow slows every kart.
- **Version 2:** its own score board; version 1 times stay on theirs. Tests: `test_arathi`, `test_circuit` (the grass plaza), `test_ui`, `test_dungeon` (failing already on Codex's integration); Codex's `test_peer_session`, `test_multiplayer_integration` and `test_arathi_guide` pinned. Not installed; the client checks are NOT RUN.
- **Fewer fences** (the owner's second look: "You can basically remove the fences where the red line is. following the road is obvious - and the map has natural boundaries"): the timber fence is gone from the eight stretches of the edge he lined in red (87% of it, `open_edges`), kept only beside the Gold Mine fork's Alliance, round the Stables' meadow, along the home straight's Farm side, at the south bridge's junction, Trollbane's corner, Defiler's road and the bridges' ends, a post where it stops. Where the ground beyond an open edge is grass, the long grass starts at the karts' reach, darker toward the verge and tufted. Painting only: the walls, `Battlegrounds.lua` and trackVersion 2 are unchanged.

## Unreleased — Arathi Basin (2026-10-28)
With Warsong version 3 looking right, the owner: "Let's take what we learned creating this map and make Arathi Basin. (No insides here but heavy slopes)", and the way round: "East > DOWN to Gold Mine > Up to the stables > UP to the Lumbermill and then down to the farm and around". Reviewed and registered for solo and the existing two-player lobby.
- **Measured from his client:** `scripts/wow_map_survey.py` (now with the world's size, the relief's range and the water) reads the battleground's files into `scripts/arathi_basin_survey.json`: the six ground textures' weights, the terrain's height every four units, the river's depth and 3,065 placements; numbers only.
- **A circuit on the real roads (Circuit.lua, the cities' street):** from the grid on the east road, north over the east bridge, down to the Gold Mine's hollow (the lap's lowest ground), up the north road to the Stables, round the barn either way (the yard open, the barn solid), over the west bridge, up the Lumber Mill's hill (the highest), down the cliff road and east past the Farm to the finish. 5 gates named for the bases, the finish for Defiler's Den; both bridges narrowed (reach 42); full grip to the fences; about 5,070 units a lap. Generated into `Battlegrounds.lua` beside Warsong (`Courses` geometry `circuit`).
- **Heavy slopes, drawn:** the measured relief shades the ground (lit from the north-west, exaggerated 1.7 times, hollows darker, hills brighter); every centerline point carries its height (`elevation`, inert, ADR 0015), 0 to 372 units; karts feeling the grade is proposed to Codex.
- **Painted from the survey:** the client's ground as Warcraft III tiles in its measured weights; the river by its depth; the dirt road with ruts, timber rail fences, stone bridges; the bases as Warcraft III buildings at the client's places (barn, gold mine, lumber mill, farmhouse with windmill and granary, blacksmith, the two town halls), the nodes' banners, the client's scenery as Warcraft III models.
- **The arrow follows the route** on a guided circuit too (`Courses.route`), the next gate glowing, as on Warsong.
- **Menu:** "Arathi Basin (soon)" under the Battlegrounds Cup, its copy and square preview ready; the track list's rows step 30 units so thirteen fit. Budget 92 frames, 96 textures, 151 font strings.
- **Tests:** `test_arathi` (new), `test_ui`, `test_menu`, `test_warsong`, `test_circuit`; Codex's peer-session test pinned to skip a coming-soon course. Not installed; the client checks are NOT RUN.

## Unreleased — Warsong Gulch version 3: both bases alike (2026-10-28, `claude/warsong-v3`)
The owner drove version 2 and corrected its Horde side: "outside ramp goes into lobby into flag room into tunnel down to mid". The game files put the Horde's outside ramp on the west of the gulch (the Alliance's is the east path); shown the two ways the lap could then run, he chose both bases the same way.
- **The lap (trackVersion 3):** from the grid east of mid, up the east path onto Silverwing Hold's plateau, west over the tunnel, in at the front door, up the lobby, round the flag, down the climb and out of the tunnel; south-west past mid's stumps to the west path; the Lumber Mill the same way round, in at its front door by the graveyard; north-east to the finish. 15 rooms, 4 ramps, 7 gates (each base's front door, flag and tunnel; mid); floor 1 at both bases (the Mill's floors are the hold's turned half a circle); mid's stumps solid, the finish from them to the east wall. About 4,900 units a lap.
- **Read from the game files:** the Lumber Mill's building parts (flag room, lobby, front door, tunnel) and its walkable surfaces: the only way onto the Horde's plateau but the tunnel is the west path.
- **Covers fade down a ramp too:** driving down a climb, the cover ahead fades before the kart drops below it (`Presentation.onRamp`; a cover stays whole only under a kart on floor 1 off the ramps).
- **The arrow keeps 3 units to spare:** its straight line and two parallels must be drivable (a line only grazing a corner had been taken as clear).
- **Tests:** `test_warsong` rewritten for version 3; `test_presentation` (a grazing line, `onRamp`); `test_ui` (covers fading down each climb, whole on each plateau; the arrow at the grid and along the Horde's plateau); Codex's peer-session version pin and multiplayer floors pin updated; score catalogue regenerated. Not installed; the client checks are NOT RUN.

## Unreleased — Warsong Gulch version 2: the real gulch (2026-10-28, `claude/warsong-v2`)
The owner drove version 1: "it's not really driveable ... I think you should inspect the actual warsong gulch in the game files". What confused him: the arrow pointing through walls, karts out of sight under roofs, too many rooms and doors, unclear checkpoints. He kept the lap traced on the real gulch ("Front, as traced").
- **Measured from his client:** `scripts/wow_map_survey.py` reads the battleground's files (via `wowcasc.py`, now with `--product`) into `scripts/warsong_gulch_survey.json`: ground texture weights, relief and placements, numbers only.
- **Laid on the real gulch (trackVersion 2):** the field, both tunnels from the middle of its ends, Silverwing Hold (the tunnel climbs into the hold; round the flag; the lobby; out of the front door; over the tunnel on the plateau; down the east path) and the Warsong Lumber Mill (round the flag; the west passage; out of the side door; down the slope). 14 rooms, 2 ramps instead of 8, 7 gates at the mouths, flags and doors; each flag caps the wall between the way in and out. About 4,700 units a lap.
- **Painted from it:** the client's ground as Warcraft III tiles in its measured weights, shaded by its relief, the paths bold; open bases between thick walls; cliffs at every outdoor edge; thresholds at every gate; the client's own scenery where its map has it, as Warcraft III models; woods on the Alliance's hills.
- **Covers, not roofs:** only the ground over each tunnel covers the karts; cover and ground are one picture, and a cover starts fading 32 units before its tunnel's mouth.
- **The arrow follows the route** (`Courses.route`, `routeGates`) instead of pointing through walls; **the next gate glows** (wide, pulsing).
- **Tests:** `test_warsong` (v2 geometry, route, the flags' walls, ramps, Boots, the arrow's crossings), `test_presentation`, `test_ui`; Codex's peer-session version pin and multiplayer floors pin updated; score catalogue regenerated. Not installed; the client checks are NOT RUN.
- **After Codex's review:** the arrow aims only where the kart can drive straight on its floor (round the front yard's turn it pointed into the corner); the flag and wall checks drive legal 4-unit steps instead of requests the engine refuses outright.

## 2026-10-27 — Warsong registration and score compatibility

- Integrated reviewed Claude Warsong layout, pooled roofs and guide arrow.
- Enabled three-lap Warsong solo/two-peer races, floor-aware grids and rematches.
- Added bounded AZKSCR2 mixed Physics12/13 sharing; old saved boards preserved.
- Both players must fully restart after updating. Native checks remain pending.


## Unreleased — Warsong Gulch, the first course on two floors (2026-10-27, `claude/warsong-layout`)
On Codex's floors and Boots pads (`5c481d4`), after the owner's choices: a fixed three-lap loop, two doors in each flag room, the banana and the roof as an optional way in, the grid at mid. Listed as coming soon; Codex registers it.
- **The course:** 1024 × 2048, point-symmetric. From mid into Silverwing Hold by its tunnel, through the flag room past the Alliance flag, up the front ramp onto the plateau over the tunnel and down the ramp to the field; then the same through the Warsong Lumber Mill. Seven gates (both tunnels, both flags, both ramps, mid), all on the ground; 25 rooms on two floors, 8 ramps, a Boots pad in each tunnel, 15 solids. At each base the tunnel's side door, the banana and the terrace are an optional way in. About 5,700 units a lap.
- **Two pictures:** the ground (`Background.tga`) and the roofs (`Roofs.tga`, with alpha): Ashenvale and the night elves' Silverwing Hold in the north, the Barrens and the orcs' Lumber Mill in the south, from the owner's Warcraft III install.
- **Roofs over the karts:** each base's hill and roof is a pooled texture drawn over karts on the ground and under karts on floor 1, fading to a quarter while the player's kart is below it. The friend's kart draws by its reported floor.
- **The guiding arrow** (Warsong only) points from the kart at the lap's next gate; `Assets/UI/GuideArrow.tga`, original.
- **The generator:** `scripts/build_battlegrounds.py` validates the floors (LayeredTrack's rules, no invisible wall on either floor, and a new rule proposed to Codex: a room may meet a ramp only where its own floor leaves it), walks the route and writes `Battlegrounds.lua`; `scripts/battleground_paint.py` paints the pictures.
- **Menu:** the Battlegrounds Cup with "Warsong Gulch (soon)"; its copy and tall preview are ready for when it unlocks.
- **Budget:** 91 frames, 96 textures, 151 font strings (four roofs, the arrow, a heading and a button).
- **Tests:** `test_warsong` (the contract's constructor, both floors, the route through the seven gates, the flag only on the ground, the ramps, the Boots, the grid, coming soon), `test_presentation` (draw order, fades, crops, the arrow), `test_ui` (the roofs, the draw sets and the arrow, unlocked in that test only), `test_menu`. The look, the roofs, the arrow and the drive in the client are NOT RUN.
- **After Codex's review of `bf94d2b`:** a roof picture that does not load now refuses the course ("roofs unavailable", the previous course stays) and Start, since the upper floor is drawn only there; the friend's kart goes back to its flat layer when a flat course follows Warsong. Also: the kart's dust and wind puffs draw over the roofs on floor 1, where they were hidden.

## Unreleased — all-course multiplayer and position smoothing (2026-10-27)

- Open Graveyard, Library, Armory and Cathedral to the existing two-player
  lobby, with one-run countdown/finish/results/rematch validation.
- Reconcile friend-kart position changes between packets; preserve normal
  prediction without extra interpolation delay. Collision-blocked corrections
  recover within a bounded interval instead of sticking indefinitely.
- Keep current physics, art, score history, transport budget and rematch flow.
  Focused offline checks pass; native sprint/feel verification remains pending.

## Unreleased — reviewed visual/rematch integration (2026-10-26)

- Integrate Claude's Scarlet-v3, race screens, score celebrations and Gryphon
  wings with the existing multiplayer Play Again/map flow.
- Use exact saved finisher/placement metadata, including the first finish;
  retain joint first/pending peer results and quiet late refreshes.
- Rest remote wings on stale/terminal observations. Separate Graveyard3's
  full-grip score board while preserving older saved records.
- Focused offline checks pass; native visual/sound/performance checks pending.

## Unreleased — the Gryphon Rider's wingbeat (2026-10-26, `claude/gryphon-wings`)
After a note on moving parts, the owner chose the gryphon first: "Sure let's start with the griphon. I want flapping during normal speed and gliding during boost." Based on `claude/race-screens`.
- **Its wings beat while it flies:** rest, raised in a V, rest, swept down, one beat every two thirds of a second (the model's own timing), from the countdown until the run ends. Each pose casts its own shadow.
- **It glides while boosting:** wings spread wide, legs trailing, from the model's own soaring loop; the boost's wind trails leave the glide's wingtips.
- **Everywhere it shows:** the player's kart and its outline, a friend's gryphon in a two-player race (gliding on their reported boost), and the garage turntable, which beats for four seconds and glides for two. With no run, the rest pose, as before.
- **The art:** `GryphonRider.tga` holds four poses of every heading (2048×2048, 16 MiB raw, from 4), rendered from the model's `Walk` and `Walk - 2` loops with its usual scale and hover; a larger frame window (58 units) fits the raised wings. Its outline sheet grows to 1024×1024. The builder can check one pose at a time (`--phase`).
- **Presentation:** `kartFrameCoords` takes an optional pose; the new pure `wingPhase` picks it. Nothing reads or writes simulation state; the object counts are unchanged.
- **Tests:** `test_presentation` validates the four-pose sheet and outline and the beat's timing; `test_menu` drives the turntable, a run (beat, glide, outline, rest) and a friend's gryphon. The look in the client is NOT RUN.

## Unreleased — race screens and score celebrations (2026-10-26, `claude/race-screens`)
The owner, after the Scarlet v3 fixes: "feel free to start on screen side of multiplayer such as race positions, name tags, and results. I also want a bigger celebration when you get a top 10 and top 3 score, take a look at that whole window and flow." Based on `claude/scarlet-v3`.
- **Top-ten celebrations:** a new personal best that ranks on the shared score board grows the results into a celebration: **NEW #1!** (or **FIRST ON THE BOARD!**) with a gold medal, **TOP 3!** with a silver or bronze medal, **TOP 10!** with a golden laurel wreath and the rank in it, and the place under it ("#2 of 14 on the shared board"). The medal pops in over the dialog's top edge on a slowly turning gold sunburst, the banner fades in and confetti falls for under three seconds. The epic-loot toast (#1, top three) or the quest-complete chime (top ten) plays in place of the finish fanfare. Reopening the results shows the celebration still, without the sound or the confetti. A best off the top ten, or on the local board only, keeps the plain window with its notice in gold.
- **The results' flow:** **Restart · Highscores · Close results**, then Change Kart, Change Track and Main Menu. **Highscores** opens the run's own board at the player's page, the player's own row in gold; after a celebration the button is lit.
- **Two-player races:** the place while racing ("1st"/"2nd", "of 2", bottom right), from each racer's own laps, gates and progress toward the next gate; the friend's name over their kart, or held at the canvas edge toward it with the distance, faded when their signal is stale; and the results with both racers in their places, their karts and times or state ("racing, lap 3/3", "left the race", "connection lost"), a **1st PLACE!** celebration, **2nd PLACE** with the silver medal, or **FINISHED!** until the friend's finish arrives, and the gap ("Amber Stone finished 1.65s behind you"). The places are each racer's own reports: UI's unverified title and "No agreed winner or standings" hint stay, and a note says so.
- **Art:** `Assets/UI/Celebration.tga` (512×256, 512 KiB, loaded at the first celebration), painted by `scripts/build_celebration_art.py`: the sunburst, gold, silver and bronze medals and the laurel wreath. Original art.
- **Presentation:** `Presentation.raceProgress`, `ahead`, `standings` and `ordinal` order racers from copied reports; nothing writes race or physics state.
- **Budget:** 1 frame, 14 textures and 10 font strings more, all created with the window: 90/91/150.
- **Tests:** `test_presentation` (progress, order, ordinals), `test_menu` (every celebration, the refused picture, the board at the player's page, the two-player HUD and results) and `test_ui` (the name tag on and off screen, the budget). The look, the sounds and a two-player race in the client are NOT RUN.

## Unreleased — Scarlet v3: an open courtyard, the grass at full speed, the Cathedral's landings (2026-10-26, `claude/scarlet-v3`)
After driving the installed Scarlet v2 the owner sent his kart stopped in the Library's courtyard between the fountain and a tree: "cant even fit through here dawg. and yeah - the same terrain should have the same effects across maps - at least maps in the same "cup". We are inside a monastery, so the grass is short you could say - meaning driving over it should be perfectly fine. Everything else looks fine, except maybe the cathedral stairs turning at a landing, im assuming I understand what you mean, but yeah if it makes the map a bit more difficult - go for it." Based on Codex's installed `codex/scarlet-stats-review`.
- **The Scarlet Cup's grass never slows** (ADR 0020's sixth addendum, superseding the "clear edge" reading): the Library's courtyard and the Graveyard's cloister drive as stone, like the Armory's yard and the Cathedral's gardens.
- **Scarlet Library, version 3:** the courtyard is open. The trees' crowns had closed it round the fountain; now the trees are smaller and stand in its corners, a clear ring (48 units and wider for the kart's centre) runs round the fountain and the four ways in from the arcade are clear. One bush and three hounds stay at the trees' feet; the huntsman on the lawn is gone. The reviewed route crosses the courtyard.
- **Scarlet Cathedral, version 3:** the stairs turn at a landing, as on the battle map: each long flight climbs beside the falls to a landing walled by a low parapet, and a short flight turns outward onto the upper lawn. The round pool moves north and shrinks to make room; two trees move behind the parapets.
- **Scarlet Graveyard:** the lawn no longer slows; nothing else changes, the picture included, and it stays version 2: the stone path is still the fastest way, so its times stay comparable.
- **The generator:** water may lie between rooms if it borders one (the falls between the landings).
- **Copy:** the three courses' status lines and track-screen facts (full speed on the grass; the stairs turn at a landing).
- **Tests:** `test_dungeon` checks that no Scarlet room slows, drives a ring round the Library's fountain and the four ways in, and the Cathedral's flights, landings, parapets and moved pool; the score catalogue carries the two new versions. The drive and the pictures in the client are NOT RUN.

## Unreleased — kart stat bars (2026-10-26, `claude/kart-stat-bars`)
- **The kart screen shows handling as bars**, as the owner asked: "more mario kart/crash team racing way of seeing the different kart attributes ... in wow style obviously and use the actual ingame addon kart attributes as guidance for how much each bar should be filled". Asked which, he chose four: **Speed, Acceleration, Turning and Braking**, under the profile's name ("Handling: Heavy"), in the kart choice and the garage.
- **WoW style:** gold-framed bars with six recessed windows and a glossy green fill, painted by `scripts/build_stat_bars.py` into `Assets/UI/StatBars.tga` (original art).
- **Filled from the real values** (`Physics.GetHandling`, read only): the Balanced profile fills four windows of six, each 4% more or less one window more or fewer. Heavy shows 5, 2, 2, 6; Agile 3, 6, 6, 2. If the picture cannot load, the line tells the tradeoffs in words as before.
- **Budget:** 8 textures and 4 font strings more, created once: 89/77/140. `test_menu` covers the scale, the four bars for each profile, the crops and the fallback; `test_ui`'s budget follows. Its look in the client is NOT RUN; the new picture needs a full client restart.

## Unreleased — Scarlet fixes from the owner's first drive (2026-10-26, `claude/scarlet-fixes`)
After driving the installed Scarlet Cup the owner wrote: "Grass needs to be drivable if it doesnt have a clear edge/fence + remove the guy standing in the road on image 1. Remove the gate at houndmaster locksley - fun, but counterintuitive, the room is nice but not part of the checkpoints. Make image 2(armory courtyard/training grounds) look more(exactly) like image 3. should be able to drive through this without being slowed. Remove slow from grass in cathedral as well. There are also seemingly some invisible walls. as you can see in image 5 - the stairs are the only path up to the cathedral". Based on Codex's installed `codex/scarlet-integration`; the three courses become geometry version 2, so their score boards start fresh.
- **Scarlet Library:** four gates; Loksey's kennel stays, a side room with no gate. The huntsman on the courtyard's cross path is gone. The courtyard's lawns keep slowing (kerbed paths edge them); its trees and bushes block where their crowns are drawn.
- **Scarlet Armory:** the Training Grounds as his World of Warcraft screenshot shows them, at full speed: the yard paved with large pale octagonal flags in its grass, wooden and padded training dummies (procedural models; Warcraft III has none), archery targets before plank backstops with hay at their feet, flowers and bushes in its corners. Everything in the yard blocks where it is drawn. Nothing in the Armory slows the karts.
- **Scarlet Cathedral:** the gardens' lawns no longer slow the karts. The statue platforms are raised plinths, stone the karts drive round, so the stairs beside the falls are the only way up. The trees and bushes block at their drawn crowns and the pillars where they are drawn, so no kart stops on open floor short of what it sees (version 1's trees stopped them at a hidden trunk under the leaves).
- **The generator:** a solid model may block where it is drawn (`blocks`: its drawn body's box, or the disc in it); raised `plinths` that are not floor; flagstone paving; water painted at the floor's level. The Graveyard is byte for byte unchanged; `Dungeon.lua` and the rest of the runtime are untouched (ADR 0020's fifth addendum).
- **Copy:** the three courses' status lines and track-screen facts (four gates; full speed across the Training Grounds; only the stairs lead up).
- **Tests:** `test_dungeon` walks the Library's four gates and checks its clear path, every Armory and Cathedral room `road`, a plinth's face, the stairs and a tree's crown; the score catalogue carries the three new versions. The drive and the pictures in the client are NOT RUN.

## Unreleased — Scarlet Crusade Cup: Scarlet Cathedral (2026-10-26, `claude/scarlet-cathedral`)
- **Scarlet Cathedral**, the cup's fourth and last dungeon sprint, takes the place of the coming-soon "Scarlet Monastery" and is selectable. The owner: "Scarlet Cathedral next." He chose the finish at the altar and the gardens' pools as water the karts drive round. From the wing's maps:
  - from the portal west along the entrance hall, north into the Chapel Gardens;
  - round the lower garden's long pool and up beside the falls, by the stairs or the platforms with the champions' statues;
  - round the round pool and its fountain, up the terrace's steps to the cathedral's door;
  - up the nave between its pillars, across the transept and up the chancel's steps to the finish before the altar, where Mograine and Whitemane stand.

  Four gates, about 2,500 units, one run, in a 1024 × 2048 world. Every room is open, the side chapels and Fairbanks' round chamber behind the altar included. See `docs/art/tracks/scarlet-cathedral.md`.
- **Round solids** in `Dungeon.lua` (`shape="disc"` on a solid; ADR 0020 addendum, for Codex's review): the round pool blocks as a circle, and a kart slides round its rim. Box solids, rooms and the other dungeons are unchanged.
- **The look:** the gardens under the green-tinged night sky, their pools of tinted water with stone rims, the falls spilling white, jets, trees, lanterns, giant champions' statues and lions; the nave's red carpet between great pillars, candles, Scarlet clerics and footmen; the chancel's wooden parquet; Renault Mograine and Sally Whitemane at the altar.
- **The painter and the generator:** pools (water, rims, falls, jets) over solids of the same shapes, a wooden parquet floor, and the invisible-wall rule counting water as a visible edge. The Graveyard's and the Library's data and pictures are byte for byte unchanged.
- **Scarlet Armory:** Herod takes a model of his own, Dagren the Orcslayer in crimson, since Renault Mograine now stands at the Cathedral's altar. Its data is unchanged; its picture and review image are redrawn.
- **Tests:**
  - `test_dungeon` adds a pond (round solids) and walks the Cathedral's four gates in order, round its pools;
  - `test_menu` and `test_circuit` follow the full Track cycle; no course is coming soon; the Cathedral's preview is twice as tall as wide;
  - the score catalogue gains the Cathedral's board (twelve).
- **Needs Codex:** the score-sync patch in the handoff now adds the Cathedral's code `C` too, and round solids need Codex's review. The drive and the picture in the client are NOT RUN.

## Unreleased — Scarlet Crusade Cup: Scarlet Armory (2026-10-26, `claude/scarlet-armory`)
- **Scarlet Armory**, the cup's third dungeon sprint, is selectable. The owner: "Image 3 is the training grounds area. Final room is the iconic round room with stairs leading down to herod (image 4). Same style. Free driving through the whole map. The Training grounds is the only outside you see on this map." He chose the finish down at Herod. From the wing's maps:
  - from the portal east along the entrance hall, north into the Training Grounds;
  - across the Training Grounds, the one open yard, and up the stairs into the Footman's Armory;
  - out by its east side room, up the stairs to the Crusader's Armory and west through it;
  - out of its north-west corner, along the long hall to the round Hall of Champions;
  - down its ring of stairs to the finish across its middle, either side of Herod.

  Five gates, about 4,200 units, one run. Every room on the way is open to the karts. See `docs/art/tracks/scarlet-armory.md`.
- **The look:**
  - the Training Grounds under the green-tinged night sky: grass with stepping stones, the arcade's columns, archery targets, training dummies and hay, inside kerbed stone walks;
  - two armories round their great pillars: armour stands, weapon racks, a forge and an anvil, a table, a cart, crates, red mats and Scarlet footmen;
  - the Hall of Champions: an upper floor with four champions' statues and a Scarlet banner, a ring of stairs down to a red arena with a gold ring and a gold lozenge, candles, and Herod (Reforged's Dagren the Orcslayer, in crimson, stands in for him; Renault Mograine did on `claude/scarlet-armory`).
- **The painter** (`scripts/dungeon_paint.py`): stairs in the round hall's rings, the arena's lozenge, stairs that climb north, and stepping stones. **The generator** checks the floor just past a gate all along it, so a solid may stand on a gate, as Herod does on the finish. The Graveyard's and the Library's data and pictures are byte for byte unchanged.
- **Tests:**
  - `test_dungeon` walks the Armory's five gates in order and checks its yard, its round hall and Herod on the finish;
  - `test_menu` and `test_circuit` follow the longer Track cycle; only the Monastery is coming soon;
  - the score catalogue gains the Armory's board (eleven).
- **Needs Codex:** the score-sync patch in the handoff now adds the Armory's code `A` too. The drive and the picture in the client are NOT RUN.

## Unreleased — fixes from the owner's client run (2026-10-26, `claude/drive-fixes`)
- The owner drove the installed build and sent five screenshots: "fix invisible wall at infront of kart on image 1 and 2. remove object under kart on image 3 and 4. image 5 shows the startline of thunderbluff - arrow is not in the picture, so it's literally impossible and pretty unexpected having to take a left turn at the start."
- **Scarlet Graveyard version 2:**
  - **The invisible wall:** the Chamber of Atonement's floor met the west hall's with no wall painted between them, and the karts stopped there. A wall now stands either side of the chamber's west door; the door is the way through.
  - **Nothing under the kart:** the armour rack stands in the corner at the head of the stairs, off the steps, and the ghost on the cloister's path is gone. The ghosts, the sitting corpse and the stone benches left on the floor are solid. The skull piles, banners, iron maiden and weapons stand back against the walls.
  - 59 solids (from 52). The route, the gates and the spawn are unchanged.
- **Scarlet Library** (not installed yet, still version 1) gets the same treatment: the courtyard's bushes, the kennel's cages, bones and hay, and the round library's candles are solid; the flowers, the hay on the kennel's floor, a rib cage, the south walk's torches and the round library's south shelves and banners are gone; shelves, chests and braziers stand back against the walls. 65 solids (from 47).
- **The generator's new rules** (`scripts/build_dungeon_tracks.py`, `scripts/dungeon_paint.py`):
  - **no invisible wall:** wherever the karts' floor ends, the picture paints a wall within the inset (3 units' slack, measured square);
  - **nothing to drive over:** a model that is not solid keeps its drawn body off the kart centre's floor (3 units' slack), so it stands against a wall, in a corner or behind a solid.

  On the installed version 1 they flag the chamber's meeting floors and 17 props, the armour rack and the path's ghost among them; on the Library as first proposed, 71 props.
- **Thunder Bluff Skyway version 2:** the grid stands on the loop at the foot of the Lower Rise's west side, facing up it, with the finish line 75 units ahead and the start sign in view. The race no longer starts on the road from the lift with a left turn the camera did not show coming. The road from the lift still joins behind the grid, and the picture is unchanged.
- **Scores:** both courses are version 2, so their boards start afresh; version 1 times stay saved under version 1. The score catalogue is regenerated.
- **Tests:** `test_dungeon` checks the chamber's west wall and the Library's lawn; `test_circuit` checks that Thunder Bluff's grid is on the loop, facing the way the course runs, the finish line ahead. The client checks are NOT RUN.

## Unreleased — Scarlet Crusade Cup: Scarlet Library (2026-10-25, `claude/scarlet-library`)
- **Scarlet Library**, the cup's second dungeon sprint, is selectable. The owner: "Scarlet Library. Everything is inside except the first courtyard with the fountain/statue in the middle, everything else is inside - ending in the iconic round library." It follows his route on his map of the wing:
  - from the portal, north and east, then south down the long hall;
  - round the Huntsman's Cloister;
  - into Houndmaster Loksey's kennel across the line he drew there, and back out;
  - north up the east hall into the Gallery of Treasures;
  - east through two columned halls and south down the Athenaeum;
  - to Arcanist Doan's round library, where the finish is the chequered line in its door.

  Five gates, about 6,200 units, one run. See `docs/art/tracks/scarlet-library.md`.
- **Round rooms** in `Dungeon.lua` (`shape="disc"`; ADR 0020 addendum, for Codex's review): the round library and the courtyard fountain's court are true circles, and a kart slides round their walls. Rectangle rooms and the Graveyard are unchanged.
- **The look:**
  - the open courtyard under a green-tinged moon: a lawn, stone paths, a statue fountain, summer trees, the arcade's columns, Scarlet huntsmen and their red hounds;
  - straw, cages and bones in the kennel;
  - treasure, chests, shields and statues in the gallery;
  - square pillars in the halls;
  - bookshelves down the Athenaeum;
  - in the round library, a gold ring on dark stone, the red carpet to its wall, bookshelves round it and Doan at his lectern.
- The generator counts a route crossing only across a gate's own segment, as the runtime does. The Graveyard's data and picture are byte for byte unchanged.
- **Tests:**
  - `test_dungeon` adds a round room and walks the Library's five gates in order, back across Loksey's line once;
  - `test_menu` and `test_circuit` follow the longer Track cycle and the square preview;
  - the Highscores rule line names the Library's board a sprint;
  - the score catalogue gains the Library's board (ten).
- **Needs Codex:** the score-sync patch in the handoff now adds the Library's code `L` too. The drive and the picture in the client are NOT RUN.

## Unreleased — Scarlet Crusade Cup: Scarlet Graveyard (2026-10-25, `claude/scarlet-graveyard`)
- **The Scarlet Crusade Cup**, the third cup, of dungeon sprints. The owner: "This will be A-B sprint type maps ... Start of dungeon to end of dungeon. Let's start with Scarlet Graveyard. It starts in a closed space and enters into an open graveyard. You don't need to put a traditional track here, just recreate the dungeon and let players find their way to the end." Scarlet Graveyard is selectable. Scarlet Library, Scarlet Armory and Scarlet Monastery are listed as coming soon.
- **Scarlet Graveyard** follows his green route on his map of the wing:
  - the portal in the entrance hall, then north up the long hall;
  - through the Chamber of Atonement, past its torture table;
  - the west hall, then down the stairs into the Forlorn Cloister;
  - across the graveyard round the ruined fountain to Honor's Tomb.

  Three gates: Chamber of Atonement, Forlorn Cloister, Honor's Tomb (the finish). The floor is open from wall to wall, with no road. As he chose, the cloister's grass slows the karts and its graves, crypts and trees block them. See `docs/art/tracks/scarlet-graveyard.md`.
- **Sprint rules** (owner-approved for Codex's review, ADR 0020):
  - a course's `track.laps` sets the race's length; the Graveyard's is one run, and every other course keeps three laps;
  - `Race` finishes a sprint at its last gate with "Sprint complete";
  - `SoloRecords` keeps a sprint's scores on their own one-run board.
- **`Dungeon.lua`**, a new pure geometry for open floors:
  - axis-aligned rooms of stone or lawn, joined through their doorways;
  - solid boxes with the test oval's sliding;
  - walls that slide the kart along them.

  `scripts/build_dungeon_tracks.py` generates `ScarletCrusade.lua` and the 2048×1024 picture from `scripts/dungeon_layouts.py`. It proves each gate unavoidable by a flood fill and walks the route through the gates in order. `scripts/dungeon_paint.py` paints the picture on the city painter's tiles and sprites:
  - the monastery's masonry;
  - north walls built from the city wall cliff;
  - red carpets with gold edges;
  - torches, braziers and lantern pools;
  - green fire in the tomb;
  - the portal's blue swirl;
  - moonlight and mist over the open cloister;
  - Scarlet Crusade banners and soldiers from Reforged's own art.
- **HUD, results and menus** say "Sprint" and show the run's time and gates, and the Highscores screen says a sprint's board holds one-run times. The track screen's third cup adds a heading and four buttons, bringing the pool to 90/167/136.
- **Tests:**
  - new `tests/test_dungeon.lua`: rooms, lawns, solids, sliding walls, 4,000 random steps, refused definitions, a sprint race, one-run score contexts, and the Graveyard's route and launch;
  - `test_ui` drives a whole sprint to a saved one-run score;
  - `test_menu` and `test_circuit` cover the third cup;
  - the score catalogue gains the Graveyard's board.
- **Needs Codex:**
  - `ScoreSync` must learn the new courses, as for Thunder Bluff; the handoff's tested patch now covers both. Until then community sync does not start, and this branch must not be installed alone.
  - The status line in `UI.Start` and `step` still says "3 laps"; a one-line change is proposed.

  The drive and the picture in the client are NOT RUN.

## Unreleased — Thunder Bluff Skyway (2026-10-25, `claude/thunder-bluff`)
- **Thunder Bluff Skyway**, the sixth and final Capital Cities Cup city, is selectable. The owner: "plank roped bridges, long way down, white stone paths, if you can - make the road edges like these poles with ropes". The course follows his blue line on his in-game map, clockwise (his stroke runs from the start road up the west side). The grid is on the road in from the lift, at his X; the course laps the Lower Rise and goes out to the Spirit, Elder and Hunter Rises and back over six rope bridges. Six gates; a 5,616-unit lap; full speed to the walls. See `docs/art/tracks/thunder-bluff.md`.
- **The bridges** are narrower than the street, each deck one reviewed `narrows` (wall radius 54). They are plank decks on rope: the drop shows between the boards, a rope hangs under each deck's southern side and a totem stands at their corners.
- **A long way down:** a new opt-in painter layer, `chasm`. Off the mesas everything drops 400 units, so each mesa's southern edge hangs a 240-row sandstone face. Mulgore's plain far below is hazy, with the mesas' soft shadows, small pines and a river.
- **White stone paths and rope edges:** the village cobbles whitened from wall to wall, and a new `rope_fence` wall style of posts with sagging rope along every street edge (two ropes on the bridges).
- Models' ground shadows are left off the drop. The other cities' pictures are byte for byte unchanged.
- `tests/test_circuit.lua` checks that the catalogue has no coming-soon course left (Thunder Bluff is marked soon for one check), walks Thunder Bluff's six gates in order with a wall-free centerline and checks each bridge is road to its own wall. `tests/test_menu.lua` follows the longer Track-button cycle and uses a fixture for the coming-soon row. The score catalogue gains Thunder Bluff's board.
- **Needs Codex:** `ScoreSync` knows seven courses, so with an eighth selectable the community score sync cannot start, for any course (`test_score_sharing` fails); local saving is unaffected. Do not install this branch without that change. The handoff carries a tested patch. The drive and the picture in the client are NOT RUN.

## Unreleased — Goblin Pod Racer, start signs and the kart outline (2026-10-23, `claude/podracer-arrows-outline`)
- **Goblin Pod Racer** (the owner: "Create/add the goblin pod racer (see image) - replace it with our first kart"): World of Warcraft's own goblin rocket car, Mirage Raceway's, rendered into a 64-heading sheet like the other karts from the owner's WoW Forever client. It takes the original Goblin Drag Car's slot; the id `goblin_drag_car` (saved choices, multiplayer kart code) is kept. New `scripts/wowcasc.py` (read-only WoW CASC reader by FileDataID; `--cdn` fetches files the client has not downloaded, through the install's own indices) and `scripts/wowmodel.py` (M2 and BLP2 for the kart renderer); `build_wc3_kart.py --wow`. Effects from the cart's wheels and the pods' tails. The drag car's sprite and `build_kart_sprites.py` are removed (their review helpers moved into `build_wc3_kart.py`; the Mirage review views now draw the default kart's sheet). ADR 0009 addendum proposed. See `docs/art/karts/goblin-pod-racer.md`.
- **Start signs** (the owner: "add an arrow indicator for left or right outside the track (wc3 asset?)"): in Stormwind, Ironforge, Orgrimmar and Darnassus, whose grids start off the loop, Warcraft III's goblin racing arrow post stands beyond the far wall where the start road joins, its brightened red arrow pointing the race's way (north-east or north-west, the nearest a board facing the camera can show). Four times scenery size, with a clearing round it. Pictures only: `CapitalCities.lua` and the collision are unchanged; Undercity's picture is unchanged.
- **Outline my kart** (the owner: "an option in the settings to enable an outline of your own cart when driving (like a bright yellow line or something)"): a new Settings check, off by default and saved (`preferences.outline`). Each kart sheet has a 512×512 outline sheet (`Assets/Karts/Outlines/`, derived by `scripts/build_kart_outlines.py` from the sheet alone); while on, the player's kart's loads once and is drawn over the kart in bright yellow with its frame, quad and position. `UI.SetKartOutline`; one more texture and a Settings check: explicit counts 80/167/83.
- Tests: the pod racer's sheet and coverage floor, every outline sheet (white, clear borders, a line in every frame, never over the kart), the outline's UI behaviour (off and unloaded by default, one load per kart, follows the kart, refusal hidden), the setting and its saved value; the single-image kart path keeps a test-only kart. Both Lua suites and every city `--check` pass. The kart, the signs and the outline in the client are NOT RUN.

## Unreleased — Undercity's slime river and no shoulders on city streets (2026-10-23, `claude/undercity-river`)
- **Undercity Slime Circuit version 2**, the owner's revamp: "a river of slime with bridges at every section", the karts "crossing the bridges (sharp turns)". The slime is the canal ring round the Trade Quarter; from his arrow below the Apothecarium the course runs counter-clockwise along its walkways and changes walkway on a bridge at every section: six bridges, timber and stone by turns as in his screenshots, each a sharp turn on (radius 70), a 197-unit straight across the slime and a sharp turn off. Six gates (Rogues' Quarter, Magic Quarter, Ruins of Lordaeron, War Quarter, Apothecarium, The Canals); a 5,797-unit lap (7,327 before). The Trade Quarter stays sunk beside the course; the stone bridges rise in painted humps.
- The painter's bridges gain timber decks on piles with a timber railing (`deck: "planks"`), coloured stone decks, their own corner lamps (`posts`) and bridges over water drawn whole (`force: false`, hanging their side only below the deck). Each quarter draws its buildings on both sides of the slime.
- **No shoulders on a city map** (the owner): every city's street is paved from wall to wall, to a kerb at the walls' foot; Stormwind, Orgrimmar, Darnassus and Undercity already had full grip to their walls. Ironforge version 4 gets it too (`fullSpeedToWalls=true`; its edge strip used to slow karts): proposed for Codex review; route, gates, spawn, narrows and walls unchanged. All five pictures are rebuilt; the circuit data change only in Undercity's definition and Ironforge's version and flag.
- **Grimmer Undercity light** (the owner: "more grim … without making it too dark"): a new optional painter pass, `grade`, dims the finished picture away from its lights, cools it toward violet and greys it; the slime lights the walkways green, braziers and the slime well cast green pools, the bridges' lanterns yellow ones; the street keeps at least 72% of its light. Only Undercity uses it; the other cities' pictures are unchanged.
- `tests/test_circuit.lua` walks Undercity's six gates in order from the loop and checks Ironforge's road to its walls (the default rough policy is still checked on a copy). Menu: Undercity's blurb and facts. The drive, the turns and the pictures in the client are NOT RUN.

## Unreleased — Darnassus, Undercity and painted elevation (2026-10-23, `claude/darnassus-undercity`)
- **Darnassus Canopy Run** and **Undercity Slime Circuit** join the Capital Cities Cup and are selectable; only Thunder Bluff Skyway remains coming soon. Both follow the owner's red lines on his in-game maps. Darnassus: the start road in from the Warrior's Terrace at his red marks, then north at the central terrace as his blue arrow points and counter-clockwise past the Craftsmen's Terrace, the Cenarion Enclave, the Temple Gardens' lake, the Temple of the Moon and the Tradesmen's Terrace (six gates, a 3,895-unit lap, a 206-unit approach). Undercity: "start at blue line in apothecarium": the grid on the loop below the Apothecarium heading east, round the Rogues', Magic and War Quarters, a hairpin into the inner city, clockwise round the Trade Quarter and out over the southern canal (five gates, a 7,327-unit lap, no approach road: the spawn is on the loop, as on Mirage Raceway). Full grip to the walls in both; existing definition fields only, no Circuit change.
- **Elevation, looks first** (the owner chose looks, then slopes, then bridges): a city may stand on several levels. The painter draws retaining walls where higher ground lies north, a raised street's wall hanging below it, lit brinks over drops, the sun's shadows from every rise, height's light and ramps lit by their slope with joints across them. Darnassus has three terraces (44, 22, 0); Undercity's Trade Quarter is sunk 30 below its rings. Karts still drive flat. The generated `CapitalCities.lua` carries each new city's street heights, inert until Codex accepts the proposed slopes and bridges contract ([ADR 0015](docs/adr/0015-track-elevation.md), proposed; [API_CONTRACTS](docs/API_CONTRACTS.md#proposed-track-elevation-claude-2026-10-23-for-codex-review)).
- Undercity's look: each quarter in its own stone, the Scourge's buildings with their fires made Forsaken green, glowing green slime canals (`water_tile`, `water_glow`), Sylvanas before Lordaeron's throne at the stair to the Ruins, a slime well at the Trade Quarter's heart. Darnassus: Silvermoon's houses in Darnassus violet, ancients and moon wells, Ashenvale trees, the World Tree's bark round the city.
- The Track button cycles Stormwind, Ironforge, Darnassus, Orgrimmar, Undercity. `tests/test_circuit.lua` walks both new cities' gates in order with wall-free centerlines (Undercity's walk starts on the loop), drives from both grids and checks the heights; `tests/test_menu.lua` follows the longer cycle and uses Thunder Bluff as its coming-soon example. Explicit counts unchanged (79/166/81). The fourth and fifth 2048-square pictures, the drives and the menus in the client are NOT RUN. Also: the trailing space in the Orgrimmar sheet that Codex's review noted.

## Unreleased — Orgrimmar Canyon Rush (2026-10-22, `claude/orgrimmar`)
- **Orgrimmar Canyon Rush** joins the Capital Cities Cup and is selectable (three cities remain coming soon). The owner drew a route from the West Gate out and back along the canyon road and offered a blue loop round the Cleft of Shadow if that stretch could not be lapped; it could not (two one-way roads, a hairpin and a second bridge, at half scale), so the course is the blue loop, counter-clockwise, with the start on the canyon road behind a gate of the city wall: the Valley of Strength, the Drag, under the north wall past the Valley of Wisdom and Grommash Hold, down the Cleft's rim. Four gates; a 4,769-unit lap; full speed to the walls as in Stormwind. See `docs/art/tracks/orgrimmar.md`.
- An open-air canyon city from Warcraft III's Barrens: red rock with cliff faces in the Barrens cliff's strata (`rock.face_texture`), the Cleft of Shadow sunk below the city (`pits`) with Ragefire's lava fissure, a spiked timber palisade along the streets (`land_wall`), orc buildings, banners and the Horde's people, Orgrimmar's own gate from Warcraft III behind the grid. Doodads can drop their ground patch (`cut`) and cast cut-out shadows (`alpha_shadow`). All optional; Stormwind's and Ironforge's bytes are unchanged.
- The Track button cycles on to Orgrimmar. `tests/test_circuit.lua` walks its gates in order with a wall-free centerline and drives from the grid; `tests/test_menu.lua` follows the longer cycle; the gate-pool test includes its four gates. Explicit counts unchanged. The third 2048-square picture, the drive and the menus in the client are NOT RUN.

## Unreleased — four Warcraft III karts (2026-10-22, `claude/kart-roster-wc3`)
- Asked what next, the owner chose more karts and all four vehicles offered from Warcraft III itself: the **Dwarf Car**, **Orc Demolisher**, **Meat Wagon** and **Glaive Thrower**, rendered from Blizzard's own Reforged models in his install into 64-heading sheets like the other karts. Ten karts in all (the release target is eight); all drive the same.
- `build_wc3_kart.py` reads Warcraft III's own vehicles (`--wc3`: MDX 1800 and DDS through `wc3render.py`, verified by SHA-256). Effects: the Dwarf Car's steam pipe and the Demolisher's fire pots flame when boosting; the Meat Wagon and Glaive Thrower trail wind. The kart screens list ten buttons: explicit counts 75/165/80 (+4 frames, created once). Client appearance NOT RUN.

## Unreleased — the Great Forge in Warcraft III textures (2026-10-22, `claude/ironforge-polish`)
- After the owner's drive of Ironforge version 3 ("Forlorn Cavern is good. The lava is good."): the Great Anvil is half its size, and the anvil and pumps wear Warcraft III textures: the steam tank's riveted plates and brass straps, the power generator's brass rail, copper coils, rune-cut iron, pipe and hatch, the mine cart's dark iron. `city_meshes.py` gains texture paints (a texture rectangle, tint and repeat by world size). Art only: route, collision and `CapitalCities.lua` unchanged; Stormwind byte-identical.

## Unreleased — Ironforge version 3 after the owner's drive (2026-10-22, `claude/ironforge-design`)
- Codex review: accept the additive narrows contract, add overlap/closing-segment/copy/branch regressions and fix a tiny rough pocket in fully paved tunnel corners; default shoulders and wall geometry stay unchanged. Coordinated local install verified41files with41-file backup; v3 client checks remain pending.
- **Forlorn Cavern tunnels.** The way in from the Mystic Ward and the way out towards the Hall of Explorers are narrow tunnels through the rock: no shoulder, the wall at the paving's edge (the kart centre stops 42 from the centerline, the painted wall at 56), flaring back to the usual street after each. New optional circuit field `narrows` (per-segment wall radius, paved no further), proposed in API_CONTRACTS for Codex's collision review; additive, Stormwind's data and picture byte-identical.
- **Lava.** Pools stop at the street's wall like water (no grey unlit paving across their corners), no bank face, no ridges; a dark iron wall stands all round each pool; the glow is kept.
- **The Great Forge.** No buildings, trim or braziers between the two forges: the Great Anvil and four pumps, procedural models (`scripts/city_meshes.py`) drawn with the scenery's light and shadow. Track facts mention the tunnels. Offline: both Lua suites, the boundary tests and `--check` pass; the drive and look in the client are NOT RUN.

## Unreleased — Ironforge integration correction (2026-10-22)
- Preserve Stormwind full-speed/version3 corner handling and staged background loading while integrating Claude de2fa5f. Ironforge version2 reuses the existing exposed-wall clearance to avoid an invisible gate-hall corner; art and route stay unchanged, rough shoulders remain.
- Add Ironforge restore/selection, destructive image refusal and seven-to-six-to-four gate visibility regressions. No global Physics, multiplayer or other-agent checkout changes.

## Unreleased — Ironforge Grand Prix (2026-10-22, `claude/capital-cup`)
- **Ironforge Grand Prix** joins Stormwind in the Capital Cities Cup and is selectable (four cities remain coming soon). The course follows the owner's line on the in-game Ironforge map, clockwise: from the Gates (Dun Morogh's snow behind them) up the Commons' ring, round the Mystic Ward, the Forlorn Cavern's lake and the Hall of Explorers, through the Great Forge between its two molten forges and round the southern one, out past Tinker Town, through the Military Ward and back to the Commons. Seven gates named for the districts; a long lap (7,077 units, about 1.8 × Stormwind's). See `docs/art/tracks/ironforge.md`.
- An underground city: the halls are open floor, the rest the mountain's rock with dressed-stone faces; lava pools with stone ridges and glow, a lake and a pool with spiral rings, pools of light from braziers, torches and crystal lamps; district palettes kept sparse with per-model limits. All optional city data in `city_paint.py`; Stormwind's bytes are unchanged.
- The Track button cycles Test Oval, Mirage Raceway, Stormwind City and Ironforge. `tests/test_circuit.lua` walks Ironforge's gates in order with a wall-free centerline; `tests/test_menu.lua` follows the longer cycle. Explicit counts stay 71/165/80. The second 2048-square picture, the drive and the menus in the client are NOT RUN.

## Unreleased — Stormwind painted-wall collision alignment (2026-10-22)
- Remove the invisible collision wedge at the Park/Mage corner: compute clearance from the exposed painted wall union, retaining normal straight-wall padding and full-speed street handling. Stormwind trackversion3; artwork/othertracks/globalPhysics unchanged.
- Keep reachable corner slides within the requested movement bound, and add reported-corner, real-wall and pure analytic geometry regressions.

## Unreleased — Stormwind full speed to the walls (2026-10-22)
- Remove Stormwind's kerbside slowdown; drift and boost now continue across the whole street until wall contact. Wall geometry/collision, artwork and other tracks are unchanged.
- Add opt-in Circuit fullSpeedToWalls surface policy, emitted by the layout generator for Stormwind track version2; global Physics remains7. Update menu/help and focused speed/drift/boost/wall regressions.

## Unreleased — latest city integration installed for owner testing (2026-10-22)
- Review/integrate Claude capital-cup78d97a1 with all existing UI/backend work; Stormwind joins Test Oval/Mirage, with six cosmetic karts. Multiplayer remains Coming soon.
- Protect the current map/results when a new background refuses to load: one hidden preallocated staging texture, swapped only on success. Pool71/165/80; no per-tick loads/creation.
- Full offline integration passes. Install39files with verified22-file backup; publish the combined feature branch. Native owner testing follows a full client restart. No main merge or release.

## Unreleased — reviewed UI/backend integration and preference fix (2026-10-22)
- Combine Claude's reviewed solo menus, HUD/results/garage/settings and Codex's session/start-clock backend on `codex/ui-backend-integration`, preserving both histories. No multiplayer commands or live-race activation added.
- Adopt Claude4ffe184: an explicit successful choice of the current fallback track/kart is now saved; it supersedes deferred restoration without erasing an untouched failed-load preference.
- Add regressions for deferred/failed restoration, quick track cycling, newer preference records and unchanged stopped state/input. Existing selectors, simulation and assets are preserved. Full offline integration passes; client checks, deployment and publication remain pending.

## Unreleased — logged session transport/menu actions (2026-10-21)
- Wire PeerSession to the existing Forever logged-whisper route with explicit Host/Listen/Join/Ready/Start-proposal/Leave actions and copied menu views. Startup stays idle and no action starts Race.
- Add strict native result/lifecycle handling, fresh-code limits and persistent paced call/byte accounting. Exclusive frame/native-call ownership prevents probing and session control from detaching or overlapping each other; solo Start closes control first.
- Add focused native doubles and menu integration guide. No install, actual AZKART2 traffic or new manual test; live start clocks and race integration remain pending.

## Unreleased — Stormwind through its streets (2026-10-22, `claude/capital-cup`)
- Rework Stormwind's look from the owner's review so the course reads as Stormwind's own streets: three straight stone bridges where the course crosses from one district to the next (slab decks, crenellated parapets with arches, corner lanterns, the city guard at the ends); each district paves its own street, with kerbs and pavement out to the walls; walls by what lies beyond them (canal parapets, house fronts, the Park's hedge, timber barriers across five closed side streets); people watching from each district.
- **Cathedral Square:** the street runs right along the foot of the Cathedral of Light's steps, as on the owner's screenshot. The Cathedral is larger, white-stoned and gold-roofed, with the blue carpet up its painted steps and two priests; the square and its fountain stand across the street behind a balustrade. The open plaza and the solid fountain are gone: Stormwind has no plazas or solids, and the course's centerline never meets a wall.
- The Mage Quarter's road is grey cobbles; its violet stays in the district beside it.
- Determinism: the model renderers (`build_wc3_kart.py`, `wc3render.py`) add float sums left to right instead of with `sum()`, whose compensated summation since Python 3.12 moved a few texels of skinned models between Python 3.10 and 3.13 (found by the developer machine's `--check`). The kart sheets are unchanged: all five check-pass on Python 3.10, where both ways add alike. The city sprite cache key becomes `sprite-v3`.
- Generator: `wc3render.render` gains `stone` levels and recolor saturation/value scales; `city_paint` paints steps, squares and per-stretch wall styles and can stand a landmark facing the course (`front`). Lap 3,831 units (was 3,766). `tests/test_circuit.lua` now asserts no solids or plazas and a wall-free centerline. Client appearance and the drive are NOT RUN.

## Unreleased — Capital Cities Cup: Stormwind City Circuit (2026-10-21, `claude/capital-cup`)
- Add the **Capital Cities Cup** to the track screen, under the **Proving Grounds** (Mirage Raceway, Test Oval): **Stormwind City Circuit** is ready; Ironforge Grand Prix, Darnassus Canopy Run, Orgrimmar Canyon Rush, Thunder Bluff Skyway and Undercity Slime Circuit are listed as coming soon. See `docs/art/tracks/stormwind.md`.
- Stormwind follows the owner's line on the in-game map: start in the Valley of Heroes, through the gate into the Trade District, over the canal along Old Town, round the canal's head in the Dwarven District, through Cathedral Square, along the Park and the Mage Quarter and back over the canal to the finish. Six gates named for the districts; the HUD names the next. A street circuit: a 112-wide road, a rough kerbside strip, then the city's walls (the first build's solid fountain on an open plaza was removed on 2026-10-22, above).
- New pure modules, loaded after `MirageRaceway` in both TOCs: `Circuit.lua` (street circuits from data: capsule road and walls, plazas, solid boxes, the track interface Physics already uses), generated `CapitalCities.lua`, and `Courses.lua` (cups, display order, coming-soon entries, building each course). **Codex reviews the collision** (solid scenery beyond the Test Oval, at the owner's choice) and the `UI.SelectTrack` generalisation.
- Scenery from Warcraft III Reforged (the owner's install, read by the new read-only `scripts/wc3casc.py`): `Assets/Tracks/Stormwind/Background.tga` (2048×2048, 16 MiB) and `Preview.tga` (512×512), built by `scripts/build_city_tracks.py` with `scripts/city_layouts.py`, `city_paint.py` and the model renderer `wc3render.py`. Terrain tiles, canals with quays and arched bridges, a stone balustrade along the street, the Cathedral, statues, the gate towers, canal-island towers, district buildings with Stormwind-blue roofs and the Mage Quarter's violet. Redistribution of the Blizzard files is unresolved for release review.
- `UI.SelectTrack` accepts any available course and loads its picture with the same guards; the Track button steps through the ready tracks. Eight pooled gate strips. The saved track accepts any ready course. Explicit counts become 71 frames/164 textures/80 font strings.
- New `tests/test_circuit.lua`; `tests/test_ui.lua` and `tests/test_menu.lua` get the new counts, gate pool and Track button cycle. The 2048-square texture, the drive and the menus in the client are NOT RUN.
- Fix (Codex's review of `claude/ui-flow`, P2): choosing the already-current track or kart on a menu screen is now remembered, and a track choice cancels a saved-track restore still waiting for an open out of combat. Regressions cover the review's three paths.

## Unreleased — front-end menus, race HUD and results (2026-10-21, `claude/ui-flow`)
- Add `Menu.lua` (presentation only), loaded after `UI` in both TOCs. Opening the window shows a main menu in the client's own dialog style: **Single Player**, **Multiplayer** (a disabled coming-soon lobby preview), **Garage**, **How to Play** and **Settings**. See `docs/art/ui/front-end.md`.
- Single Player goes Choose a Track (preview pictures and facts) → Choose Your Kart (a turntable of the kart's own heading sheet, the six-kart grid and model credits) → **Race!**. Only **Race!**, **Start Race** and **Restart** call `UI.Start`; menus refuse to open over a live run and never write run, race, physics, input or session state.
- The race view gets a large LAP/gate HUD, the clock and best lap, and a big gold 3-2-1-GO. The bar's Start reads **Start Race**, and Stop moves away from it. The results panel becomes a 460×312 dark dialog listing every lap, the fastest in green, with **Change Kart**, **Change Track** and **Main Menu** added to Restart and Close results.
- Save the track, kart and settings in `AzerothKartDB.preferences` (version 1, validated on read; unknown fields kept; a newer record is never overwritten). Settings: window size 80–125% (sizes that do not fit are disabled), drift/boost effects (`UI.SetEffectsEnabled`), sound effects and developer info (the timing line and Print Probe). The window can be dragged by its title.
- Client sounds through `SOUNDKIT`: menu open/click/check, 3-2-1-GO beeps and one fanfare per finished run.
- Add one original atlas, `Assets/UI/TrackPreviews.tga` (1024×512, 2 MiB, loaded on the first track-screen visit), built by `scripts/build_ui_art.py` from scenery v1 and `Track.lua` geometry. `scripts/preview_ui.py` draws a layout review of every screen.
- Explicit UI counts become 65 frames/160 textures/79 font strings, all created with the window. If the front end fails to build, it reports once in chat and the basic bar remains. New `tests/test_menu.lua`; `tests/test_ui.lua` keeps Codex's assertions, with updated counts and summary size and a Lua 5.4 `unpack` fix. Client appearance, sounds and fonts were NOT RUN. Codex accepted first-open saved-track restoration in the subsequent review, and the2026-10-22 entry records the explicit-choice correction/integration.

## Unreleased — preserved-history roster integration (2026-10-21)
- Combine Claude's six-kart selector/neutral artwork with Codex's Close results, Forever transport, measured evidence and pure PeerSession foundation. No installation or new live-race feature.
- Fix late kart-load rollback to restore the entire previous visual; failed restoration uses Basic without altering the stopped run. Retain per-kart opacity floors rather than weakening all existing art for flyers.
- Record one integration/deployment owner and a combined source baseline. Explicit allocations11frames/151textures/13fonts; older entries below retain their historical branch counts.

## Unreleased — four more karts and a Kart button (2026-10-21, `claude/track-ui`)
- Add the Steam Tank, Dwarven Biker, Gryphon Rider and Gyrocopter: 1024×1024 sheets of 64 three-quarter headings under `Assets/Karts/`, rendered by `scripts/build_wc3_kart.py` from Warcraft III models of the wc3c ITE project archived on WC3Vault (authors unknown; redistribution unresolved). Flyers hover with detached shadows; the Gyrocopter's rotor is an original translucent disc. See `docs/art/karts/roster.md`.
- Add `scripts/wc3jpeg.py`, a pure-Python baseline JPEG decoder for JPEG BLP1 textures with libjpeg's integer inverse DCT; its samples matched libjpeg's (through Pillow) exactly on all five shipped textures. `build_wc3_kart.py` now builds every registered vehicle (`--all ROOT`) with byte-identical output on any platform; the trike's sheet is unchanged.
- A stopped-only **Kart** button cycles six cosmetic karts (`Presentation.KART_ORDER`, `nextKart`, `UI.SelectKart`). A choice loads with the creation-time guards, a refusal keeps the current kart, and it never touches the run, result, track or simulation; every kart drives the same 17×31 body. It is disabled during a run and not saved. Explicit counts become 10 frames/151 textures/13 font strings.
- Per-kart effect anchors from each model's own emitters. The Gryphon Rider has no exhaust: it trails wingtip wind puffs while boosting.
- Loaded kart art is no longer tinted per drift/boost phase (owner direction): the effects carry that feedback. The primitive fallback keeps its phase colours. Client appearance is NOT RUN.

## Unreleased — recovery evidence and race-control codec (2026-10-21)
- Record listener addon reload to Idle, the sender's bounded ACK-deadline stop and successful fresh-session recovery (19/19 DATA and replies). Unknown reload timing and lost receiver counters remain explicit.
- Add pure RaceProtocol encoding/decoding for INVITE/JOIN/READY/START/CANCEL/ACK. Exact bounded messages, compatibility metadata, sequence/session fields, malformed-input refusal and ACK-of-ACK rejection; both TOCs load it without any API calls or traffic.
- Begin the bounded experimental two-peer control implementation under ADR 0013. Session policy, retries, clock alignment, menu integration and live race synchronization are not implemented by the codec. No client update or new manual probe is requested yet.

## Unreleased — Forever full names and IOU transport reuse (2026-10-21)
- Fix `net listen/start First Surname CODE`: the surname/code no longer become session/numeric options. Prefer quoted full names; unquoted names and six-digit codes also work. Reject ambiguous commands with a quoting hint.
- Replace the erroneous realm requirement with complete Forever-name matching; preserve surnames, punctuation and UTF-8, normalize only ASCII spaces/case.
- Reuse IOU's previously tested `SendAddonMessageLogged` / `CHAT_MSG_ADDON_LOGGED` route with no fallback. Report `WHISPER_LOGGED`, respect actual chat lockdown, and preserve pacing/accounting/abort bounds. No sustained transport result or multiplayer capacity is inferred from IOU's four round trips.
- Correct the in-game help and two-player guide. Both testers need this updated build and a fresh code. No visual, physics or race changes.

## Unreleased — close results and plain connection-test help (2026-10-21)
- Add a separate Close results button to stopped/finished summaries. Dismissal retains the track, lap times and stopped sample, and survives window close/reopen until a fresh run or map change.
- Add `/akart net help` and a plain guide for a test with a friend. No connection-test GUI or automatic traffic is added; the existing first-window defaults and transport gates remain unchanged.
- One pooled button plus the reviewed effect integration gives 10 frames/151 textures/13 font strings. No new per-frame UI objects or authoritative simulation fields.

## Unreleased — drift and boost effects (2026-10-21, `claude/track-ui`)
- Drifting throws pale tyre dust and a spark spray from the rear wheels in the drift meter's colours: blue while charging, gold at tier 1 and magenta at tier 2. The spray thickens as the charge grows and thins while a correction holds it. Boosting lights a flickering two-layer flame at every exhaust and trails goblin soot, with a burst on the tick the boost fires; the flame shrinks as the boost runs out.
- Add two original atlases under `Assets/Effects/` (Particles 256×128, Flame 512×256), painted by the new `scripts/build_effect_sprites.py` with byte-identical output on any platform. Directions are pre-rendered cells, so drawing never uses `SetRotation` or `SetBlendMode`.
- `Presentation` gains pure effect helpers (`EFFECTS`, `newEffects`, `clearEffects`, `advanceEffects`, `particleAt`, `effectCoords`) and per-kart effect anchors. The trike's anchors are its model's own wheel-dust and exhaust emitters (`build_wc3_kart.py --emitters`). Effect time is the interpolated tick, and identical sampled-state and effect-update sequences give identical particles.
- UI pools 38 textures created once and hidden while idle: explicit counts become 9 frames/151 textures/13 font strings. A refused atlas disables effects only. Offline drives keep the simulation identical with effects on, refused or under the primitive kart. Client appearance and cost are NOT RUN; see `docs/art/effects/drift-boost.md`.
- Add `scripts/preview_effects.py`, which runs the addon Lua against a recording widget mock and composites a review image of a scripted Mirage drive.

## Unreleased — explicit run exits and reviewed visual integration (2026-10-20)
- Keep driving through incidental mouse clicks and unassigned keys without clearing held input or drift. Remove the global mouse-down exit that disabled Stop before its OnClick. Explicit Stop/Escape ends the run; Close and chat/focus/lifecycle handling remain deliberate exits.
- Keep partial results frozen and replace "Controls released" with concrete next actions. Start/Restart creates a new countdown; no pause/resume state is added.
- Integrate reviewed Claude scenery, attached shadows and the Goblin Mortar Trike with Physics v7, Test Oval-only solids and the opt-in transport probe. Directional sprite helpers are implemented contracts; the combined explicit pool is 9/113/13. Neither Mirage geometry nor vehicle handling changes.

## Unreleased — bounded two-client transport experiment (2026-10-20)
- Add pure NetworkProbe accounting/codec and a guarded WHISPER adapter, explicitly armed with `/akart net start|listen`; no registration or traffic on load and no gameplay replication.
- Cap DATA at 4/s, 120 seconds / 480 sequences, exact 16/64/128/220-byte payloads; ACK-once16bytes with 4-token/4-per-second burst guard, no retries or catch-up bursts. Anchor deadlines/drains across client hitches and stop on unknown/failed/throttled sends, malformed floods and lifecycle/clock errors.
- Add explicit counters/nearest-rank timing summaries and four bounded DATA/ACK sequence maps for reconciliation. Local enqueue acceptance and missing ACKs do not establish delivery/loss. No SavedVariables/CSV export or peer identities in output.
- Reuse the existing bootstrap event frame and preserve the 9/113/13 UI pool and all vehicle/race/render behavior. Real API calls, two-client measurements, PARTY/bidirectional/scale/reconnect gates and replication architecture remain NOT RUN.

## Unreleased — Test Oval swept solids and multiplayer priority (2026-10-20)
- Add two geometry-backed red solid-barrier fixtures to Test Oval only; Mirage gains no obstacles. Sweep whole movement segments with conservative 18-unit clearance, bounded recovery and sliding; retain the existing once-per-step wall scrub/cancel response.
- Physics compatibility v7 and Oval geometry v2; fifteen state fields, handling constants, input/race/clock logic and Mirage geometry remain unchanged.
- Pool two additional Texture regions at creation, hidden on Mirage: current explicit counts 9 frames/113 textures/13 font strings. No per-tick UI creation or asset loads. Client appearance/feel remains NOT RUN.
- Record multiplayer ahead of dedicated ghosts/time trials and the owner's release target of verified multiplayer, three ready maps and eight ready karts. Keep actual-client transport gates and explicit release authorization.

## Unreleased — Goblin Mortar Trike kart (2026-10-20, `claude/track-ui`)
- Make the Warcraft III Goblin Mortar Trike (erwtenpeller and Chriz, Vast Graphics) the default kart, at the owner's request. The new `scripts/build_wc3_kart.py` reads the published MDX model and paletted BLP texture with the standard library. It poses the Stand frame and renders 64 three-quarter-view headings into a 1024×1024 sheet, lit and shadowed like the Mirage scenery. The mesh and texture are not edited, and output bytes are identical on Python 3.10 and 3.13.
- `Presentation.KART_SPRITES` gains optional directional-sheet fields (`frames`, `columns`, `pivotX`, `pivotY`) plus `Presentation.kartFrame` and `Presentation.kartFrameCoords`.
- UI shows the nearest heading unrotated, rewrites the crop only when the frame changes, anchors by the pivot, and keeps the primitive if `SetTexture`, `SetTexCoord` or `SetVertexColor` refuse at load. The Goblin Drag Car stays registered as a single-image kart with the rotated path.
- Physics, race, input, capture and UI object counts (9/111/13) are unchanged; the kart texture grows to 4 MiB of raw pixels. Lua tests cover the sheet layout, nearest-frame lookup, refused crops, pivot anchoring and simulation equivalence.
- Credits are in the addon README and `docs/art/karts/goblin-mortar-trike.md`. The archive's Read Me asks for permission before modification, and the owner says it is outdated; redistribution stays unresolved for release review. The owner approved the trike as installed; no Print Probe or timing figures were recorded (`docs/evidence/2026-10-20-trike-and-shadows-owner-approval.md`).

## Unreleased — Mirage scenery shadows (2026-10-20, `claude/track-ui`)
- Replace the scenery's offset-copy shadows, which the owner's in-game screenshot showed as detached gray shapes, with attached soft shadows. Objects are described by convex volumes with real heights. Each shadow is their convex hull projected away from the north-west light, so it touches the object's base. Raised parts (banner cloth, crane boom, fuel drum, rotor) cast lifted shadows joined to the ground by their poles, legs or cable.
- Shadows multiply the painted color toward a cool tint, with a contact rim and a widening, fading penumbra; overlaps combine by maximum instead of stacking. `paintkit.Shadow` and `Canvas.cast` implement this, and the kart output stays byte-identical.
- Banners become swallowtail flags with trim stripes, and oil stains become crisp lobed splats instead of gray blobs. The build still fails if scenery or shadow touches a road texel; registration, contrast and landmark checks are unchanged.
- Same path, size and format; UI code and counts unchanged. The owner's screenshot of the previous build is recorded in `docs/evidence/2026-10-20-mirage-scenery-owner-check.md`, and his approval of the shadow pass in `docs/evidence/2026-10-20-trike-and-shadows-owner-approval.md`.

## Unreleased — Mirage scenery v1 (2026-10-20, `claude/track-ui`)
- Repaint `Assets/Tracks/SaltFlats/Background.tga` from flat blockout art into original procedural scenery at the same path, size and format. It shows crusted salt flats and a packed-dirt lane with tire streaks, berms, red/cream apex kerbs and start/finish checkers. Set pieces include the goblin pit and gnome camp, a timing tower, bleachers, tents, wrecks, a kodo skeleton and a boulder rim.
- Road and salt still come from the Lua `isDrivable` predicate at each pixel center. The build fails if scenery touches a road texel, and objects keep 20 units off the road. A contrast check requires a light salt rim around the darker lane, and ten landmarks verify orientation.
- Add `scripts/paintkit.py`, shared by both generators; the kart generator now uses it with byte-identical output. Add review PNGs under `docs/art/` and an independent background check in `tests/test_presentation.lua`.
- Geometry, physics, UI code, TOCs and simulation tests are unchanged. Explicit UI counts stay 9/111/13 and the raw texture payload stays 4 MiB. Client appearance is NOT RUN; see `docs/art/mirage-background.md`.

## Unreleased — first Goblin Drag Car sprite (2026-10-20, `claude/track-ui`)
- Add an original strict-overhead, north-facing goblin dragster. The runtime file `Assets/Karts/GoblinDragCar.tga` is a 64×128 straight-alpha TGA, 32,786 bytes, bottom-left origin. It shows a long red nose, a big-eared goblin pilot, explosive canisters, an oversized supercharged engine, huge slicks and a rocket bell.
- The sprite is drawn as a 20×40 world-unit quad whose visible body stays inside the existing 17×31 footprint. Transparent padding has bled edge colors.
- The new standard-library `scripts/build_kart_sprites.py` paints the sprite deterministically. `--check` verifies exact bytes, footprint, pivot, facing and edge invariants; `--preview` writes a PNG master and an in-context review sheet under `docs/art/karts/`.
- Register sprite metadata in `Presentation.KART_SPRITES`. UI loads the sprite once at creation behind a guarded `SetTexture`, then tints drift/boost phases with `SetVertexColor` instead of `SetColorTexture`, which would have replaced the image. Any refused load keeps the original primitive and its colors.
- Physics, input, race, camera and capture code are unchanged, and explicit UI counts stay 9/111/13. Offline tests cover the asset bytes, sprite/fallback rendering, and identical simulation state across a scripted Mirage drive in both modes. Client appearance is NOT RUN; see `docs/handoffs/claude-latest.md`.

## Unreleased — closer Mirage follow camera (2026-10-20)
- Replace Mirage's distant whole-map presentation with a north-up follow camera at scale 1.5. A cropped background fills the existing 800×480 canvas, with 60 world units of heading look-ahead and a view clamped to map bounds. The placeholder kart grows from about 8×14.5 to 25.5×46.5 canvas units; the road grows from 52.5 to 168 wide.
- Keep art, kart, gates and walls in one uniform transform, clipping pooled gate/wall strips to the visible canvas. The camera follows the interpolated pose and freezes at the exact stopped pose; no simulation, geometry or Physics v6 change is introduced.
- Preserve Test Oval's fixed overview and the existing 9 frames/111 textures/13 font strings. Painterly scenery and the first drag-car sprite remain subsequent work.
- Record the owner's screenshot as evidence of the earlier opaque Mirage TGA loading and whole-map orientation. A separate stopped build-70450 check confirmed the close crop, larger kart, Start alignment and West-strip clipping, with 9/111/13 counts and zero drive ticks. Camera motion/edges, handling and sustained performance remain NOT RUN; exact focused checks and installation belong in PROGRESS.

## Unreleased — gentler drift and retained steering corrections (2026-10-20)
- Tune Physics v6 for the owner's Test Oval feedback: drift yaw is 0.75 of normal yaw instead of 1.15; charge tiers take 30/60 valid ticks (0.5/1 second), while ordinary steering and boost duration stay unchanged.
- Hold Space through up to twelve steering-correction ticks (0.2 seconds) to retain charge without adding more. Matching steering resumes charging in either direction; the thirteenth unqualified tick clears it. A valid road/speed release can spend a retained tier during that pause; brake, low speed, rough ground and walls still cancel immediately.
- Add a correction-pause text cue using the existing meter/HUD. The deterministic state adds `driftGraceTicks`; no input binding, UI allocation, track geometry, countdown or race-result change is introduced.
- Focused regression coverage accompanies the change; exact executed results and installation belong in PROGRESS. Version-6 client feel remains NOT RUN and M1 acceptance stays open.

## Unreleased — selectable playable Mirage blockout (2026-10-20)
- Add one original 1024×1024 salt-flat TGA sampled from actual Lua road geometry, plus a deterministic exporter and format/alignment check. No third-party imagery or model is imported.
- Add a stopped-state Track button for Test Oval/Mirage Raceway. Load the background once on deliberate selection, retain the working oval and stopped result if loading fails, and reuse all textures on later switches. A click releasing driving controls cannot also change the track.
- Project background, kart, gates and perimeter dimensions uniformly into the existing canvas. Mirage labels rough ground as salt; physics v5, countdown, drift and three-lap results are preserved. Successful map changes start a fresh ready state; selection is not persisted.
- Explicit UI allocations become 9 frames/111 textures/13 font strings. Focused Lua 5.1 mapping/lifecycle checks and exporter checks passed; actual client texture appearance/handling remain NOT RUN. M0/M1/M3 acceptance remains open.

## Unreleased — Mirage geometry blockout and layout guide (2026-10-20)
- Add a pure MirageRaceway factory with explicit crossing dependency, 1024-square bounds, a closed 16-vertex centerline and 112-wide capsule-union road, perimeter walls, spawn and four directional gates. Rough salt reuses grass behavior; physics stays v5.
- Add uniform Presentation viewport projection/unprojection. The 1024-square world fits 800×480 at scale 0.46875, offset (160,0); future rendering must scale both positions and dimensions.
- Generate JSON/SVG authoring guides from the actual Lua factory and viewport helpers, with the same unsmoothed round road stroke and one Y inversion. This is a blockout/guide, not playable Mirage or a loaded background.
- Bundle the factory after Track (12 Lua modules/15 addon source files); UI remains Test Oval with unchanged 8/110/13 allocations, countdown and finish flow. No selector, TGA, new vehicle art or client API is added. Focused geometry/presentation/UI checks accompany the slice; exact executed results and installation belong in PROGRESS. Client custom-texture/viewport checks remain NOT RUN, with M0/M1/M3 acceptance open.

## Unreleased — Mirage Raceway asset research and art direction (2026-10-20)
- Set Mirage Raceway on the dry Shimmering Flats as the first production-map target, replacing the proposed Tinker Speedway, with recognizable fantasy siege/steam tanks, trike, aircraft, gryphon rider and Mirage drag cars.
- Record concrete WC3Vault candidates, author/permission gaps, OpenRealm/viewer tooling and explicitly licensed fallback art. No third-party archives were imported; tool licenses are distinguished from model/texture rights.
- Add a generated concept board, exact prompts and PNG hash/provenance manifest outside the addon. Document precomposed track layers, separate simulation geometry, bounded sprite pools, camera/facing requirements and export/viewport checks still pending.
- Planning/artifacts only: Test Oval runtime, installed files and milestone acceptance are unchanged. No runtime TGA, asset loader, geometry migration or new selectable roster is claimed.

## Unreleased — best completed lap within a run (2026-10-20)
- Track the fastest accepted completed lap and its lap number in pure Laps. Fields start empty; strictly shorter integer durations replace the best, while ties retain the earliest lap. Incomplete/current laps never become the best.
- Append best time/lap number to the existing lap HUD and all terminal summaries. Retain it through Stop/combat/reopen/rejected Start; successful fresh Start/Restart and GO reset it. This is in-memory per run, with no saved personal record, schema change or migration.
- Grow the existing summary to 380×190 for its third text line. Counts remain 8/110/13 in the same 856×762 window, with unchanged physics v5, countdown and three-lap finish; no new UI objects, APIs, settings or networking.
- Focused Laps/Race/UI coverage accompanies the slice; exact executed results belong in PROGRESS. Current client layout/handling remains NOT RUN, and M0/M1/M3 acceptance stays open.

## Unreleased — fixed-tick start countdown (2026-10-20)
- Start each three-lap solo run with 180 fixed ticks of 3–2–1 and a GO cue. The kart stays at spawn with neutral physics input while actual held controls are sampled; GO resets the Race/Laps timing origin, and driving begins on the following tick.
- Race/lap time excludes countdown, dropped time and stopped time; physics/loop/probe ticks include countdown. Dropped hitch ticks can extend countdown wall time without skipping it. GO remains visible for the first 60 racing ticks.
- Stop/focus loss/combat cancels countdown with zero race elapsed time and retains the frozen result; a deliberate successful Restart begins a fresh countdown. One pooled center font string brings explicit allocations to 8/110/13 in the unchanged 856×762 window; physics stays v5 and exact three-lap finishing is unchanged.
- Focused Race/UI coverage accompanies the slice; exact executed results belong in PROGRESS. Countdown appearance/handling and other client checks remain NOT RUN; M0/M1/M3 acceptance stays open. No persistence, best record, ghosts or networking is added.

## Unreleased — three-lap solo finish (2026-10-20)
- Add a pure Race wrapper around Laps with running, finished, stopped and interrupted outcomes, fixed three-lap completion and integer total ticks. Terminal state is retained unchanged; no repeated finish or post-finish simulation is accepted.
- Stop catch-up after the counted finish step, account for unexecuted whole ticks as dropped time and retain the fractional clock remainder. An ordinary early finish does not manufacture a hitch frame.
- Add a pooled result summary and deliberate Restart flow. Successful completion shows total/last-lap times; early Stop or combat retains actual partial progress. Stop/reopen preserves the result, while a successful fresh Start clears it. Current explicit allocations are 8 frames/110 textures/12 font strings in the same 856×762 window; physics remains v5.
- No countdown, persistence, best record, ghosts, remote standings or multiplayer is added. Focused Race/Loop/UI coverage accompanies the slice; exact executed results and installation status belong in PROGRESS. Client finish/restart driving and appearance remain NOT RUN; M0/M1/M3 acceptance stays open.

## Unreleased — repeatable practice laps (2026-10-19)
- Add a pure Laps module around ordered checkpoints. Each accepted North → West → South → Start circuit increments completed laps once and rearms the next circuit at the finish tick. Duplicate, older and gapped tick reports cannot award or advance time; consecutive malformed or oversized movements advance practice time without a gate award.
- Show completed laps, current lap time and the last completed time from integer 60 Hz simulation ticks. The first lap includes acceleration from Start Test Drive; Stop, combat interruption and normal reopen freeze the sample, while a fresh Start resets it. One pooled lap font string brings explicit objects to 6 frames/110 textures/9 font strings in an 856×762 window; physics remains version 5.
- No countdown, fixed race length, winner, best record, persistence or multiplayer is added. These local consistency checks do not prove competitive route validity. Focused checkpoint/lap/UI coverage accompanies the slice; exact executed results and installation status belong in PROGRESS. Client lap driving/layout and broader checks remain NOT RUN unless recorded there.

## Unreleased — ordered directional checkpoints (2026-10-19)
- Add four finite directional gates on the test oval and a pure fixed-tick checkpoint module. Only the next gate can advance; backwards crossings, departures from the gate line, stale/duplicate ticks, missing steps and oversized movements do not award progress. A completed 4/4 sequence stays terminal until a fresh Start.
- Integrate actual simulation positions after physics, with pooled next/passed gate strips and a named checkpoint HUD. Correct the right-hand start stripe to cross the road horizontally. Stop/reopen freezes progress; Start resets it. Explicit objects are now 6 frames/110 textures/8 font strings in an 856×734 window; physics stays version 5.
- This is solo checkpoint groundwork, with no lap count, timer, win result or security guarantee. Focused track/checkpoint/UI coverage accompanies it; exact executed results and installation status belong in PROGRESS. Client appearance and driving remain NOT RUN; broader checks stay deferred under ADR 0007.

## Unreleased — progressive keyboard steering (2026-10-19)
- Physics version 5 adds bounded steering buildup, faster centering on release and a center-first direction reversal. Both directions cancel immediately; reverse yaw still flips, wall contact clears steering and grass preserves it for recovery.
- Keep drift cancellation tied to raw turn input; a new drift waits until progressive steering agrees with that turn. Input capture, bindings, meter/interpolation and the 6/107/7 UI budget are unchanged.
- Focused steering, drift, surface and UI coverage accompanies this slice; exact executed results and installation status belong in PROGRESS. Client handling is NOT RUN; broader checks remain deferred under ADR 0007.

## Unreleased — drift charge and boost meter (2026-10-19)
- Add a 300×12 pooled meter with Tier 1/Tier 2 markers, named charge/ready phases and remaining-boost feedback on one shared 0.8-second scale. Pure Presentation mapping reads actual charge/boost ticks without changing physics version 4.
- Cache phase and fill setters; empty fill is hidden, Stop freezes the last drive and Start clears it. Four textures and three font strings bring explicit allocations to 6 frames/107 textures/7 font strings in an 856×706 window.
- Focused presentation/UI coverage accompanies this slice; exact executed results and install status belong in PROGRESS. Client reload and meter appearance are NOT RUN; broader checks remain deferred under ADR 0007.

## Unreleased — interpolated kart presentation (2026-10-19)
- Blend previous/current simulation positions and shortest-arc heading using the fixed-step clock remainder, including render frames with no simulation step. A pure Presentation module returns scalar coordinates; displayed poses never feed back into physics, which remains version 4.
- Start/Create and Stop show the exact current pose; stopped updates and reopening retain it. Active interpolation adds at most one fixed step of visual delay. The 6 frames/103 textures/4 font strings budget is unchanged.
- Focused presentation/UI coverage accompanies this slice; exact executed results and installation status belong in PROGRESS. In-game appearance and handling are NOT RUN; broader checks remain deferred under ADR 0007.

## Unreleased — grass slowdown and perimeter walls (2026-10-19)
- Physics version 4 separates the road mask from traversable grass and solid perimeter bounds. Grass gradually reduces excess speed toward 70 forward/30 reverse and clears drift, boost and slip; road re-entry restores normal handling.
- Clamp attempted movement at an 18-unit canvas inset, preserving tangent motion and scrubbing speed once per contact step, including corners. Add four pooled perimeter textures and reuse the drift HUD for Road/Grass/Wall feedback; explicit counts are now 6 frames/103 textures/4 font strings.
- Focused coverage accompanies surface/collision and UI changes; exact executed results and install status are recorded in PROGRESS. Client reload, layout and handling are NOT RUN. Broader checks remain deferred under ADR 0007; M0/M1 acceptance remains open.

## Unreleased — local drift charge and boost (2026-10-19)
- Physics version 3 adds Space-held drift with bounded signed slip, two fixed-tick charge tiers and a release boost. Brake, steering loss/opposition, low speed and collision cancel the charge; brake/collision cancel an active boost.
- Add a separate pooled drift HUD and phase-cached kart colors for charge, ready tiers and boost. The window is 856×670; the explicit budget is now 6 frames/99 textures/4 font strings. Stop retains `Last drive` feedback; a fresh Start resets it.
- Focused Lua 5.1 physics/input/UI and separate drift checks passed. Installed Input/Physics/UI with a verified prior-addon backup and ten matching source hashes; no client reload or handling check performed.
- Adopt the owner's build-first priority: focused checks for changed mechanics, with long client/scale/profile matrices deferred. M0 stays open; human drift handling, new-layout client verification and this slice's full dual-runtime suite are NOT RUN. Exact commands/results are in PROGRESS.

## Unreleased — explicit road draw order and seam fix (2026-10-19)
- Put the canvas grass below the outer road bands and disable sharpening/pixel snapping only for the 96 bands during creation. Geometry, physics, input and the 6/99/3 object budget are unchanged.
- Isolated live checks showed grass occlusion; a clean reload then verified the permanent fix, all 96 band settings and unchanged grass snapping at effective scale 0.72452831268311. Other-scale and sustained-performance acceptance remain pending.
- Lua 5.1/5.4 regression coverage includes draw priority, creation-only settings, missing/throwing optional APIs and no reconfiguration on update/reopen. Installed UI.lua with verified prior backup and ten matching source hashes.

## Unreleased — stationary client evidence and renderer review (2026-10-19)
- Recorded 600 valid stationary profiler samples on build 70450: scoped total average 0.0264 ms, maximum 0.2111 ms, including probe overhead; stopped/reopened/disarmed results retained. This is partial M0 evidence, not sustained driving or exclusive CPU cost.
- Observed road-band seams. Both creation-time snapping experiments hid the road after reload despite passing mock tests; removed the experiments and restored/verified the prior source and visible road. Rendering API behavior is flagged for review; no snapping change is retained.

## Unreleased — optional bounded performance probe (2026-10-19)
- `/akart perf on` arms up to 600 active updates on the next Start; `/akart perf` prints simulation/render-HUD averages and maxima in scoped elapsed milliseconds; `/akart perf off` disables collection. Default off, aggregate-only, no extra UI objects or per-frame chat.
- Missing/invalid/reset/erroring clock readings consume the cap without changing driving. Never reset the shared profiler timer; output includes probe overhead and is not exclusive CPU/GPU attribution.
- Pure aggregation and UI integration checks pass in Lua 5.1/5.4; synchronized TOCs load Performance before UI. Installed with verified backup/ten hashes; the later stationary client result is recorded above.

## Unreleased — align the primitive road with collision (2026-10-19)
- Draw the outer road and inner island from the analytical Track bounds, replacing the mismatched centerline tiles. Physics and steering are unchanged.
- Reuse the 96-road-texture budget with static ellipse bands; regression checks compare the painted footprint with collision geometry and retain allocation/determinism coverage.

## Unreleased — stopped-window combat closure (2026-10-19)
- Handle combat onset even after a test drive has stopped; hide the open window without changing its completed timing/result or announcing another interruption.
- Lua 5.1/5.4 regressions cover pre-Start/stopped/interrupted windows, duplicate events, preserved samples and no automatic resume. Installed with a verified backup and loaded; actual combat verification remains deferred.
- Record two human near-minute driving samples with matching stopped HUD, no dropped simulation time and stable explicit UI counts; full M0 acceptance remains open.

## Unreleased — retained interruption note (2026-10-19)
- Keep the combat interruption note through repeated closes/reopens and rejected Start attempts; display the refusal alongside the note.
- Regression coverage checks frozen results/timing, no duplicate notification or resume, and clean reset on a successful fresh Start. Source-only; extended client check remains pending.

## Unreleased — repeatable developer installs (2026-10-19)
- Local install helper copies files directly into the addon target, requires explicit overwrite, and supports `-WhatIf` previews.
- Verifies prior-file backups and installed SHA-256 values, preserves unknown extra files, and records copy/verification failures without automatic rollback.
- Workspace fixture suite covers install, cancellation and failure paths; no installed addon changed by this tooling work.

## Unreleased — M0 timing sample evidence (2026-10-19)
- Probe reports cumulative active frame time, executed simulation time and callback cadence; stopped samples retain their timing remainder.
- Start and Stop immediately refresh the HUD, fixing the observed stale stopped tick display.
- Offline 60-second schedule, hitch accounting and frozen-sample regressions; manual client samples remain pending. Source-only update, not installed or released.

## Unreleased — M0 probe hardening (2026-10-18)
- Combat now closes the window and records one retained interruption result/note; future races will freeze actual standings when implemented.
- Local developer install verified by SHA-256; live build/interface/Camelot discovery, basic rendering and idle release checks observed. Full manual acceptance remains pending.
- Corrected left/right steering; physics compatibility version 2.
- Pure input sampling and bounded fixed-step clock with measured dropped time.
- Focus/lifecycle stops, guarded combat propagation and explicit probe diagnostics.
- Lua 5.1/5.4 tests, deterministic replay, analytical handling and mocked UI lifecycle checks.
- Installed-client probe matrix and unmeasured network experiment ledger; M0 client acceptance remains pending.

## 0.0.1 — project starter (2026-10-18)
- Technical plan, agent prompts and acceptance-gated roadmap.
- Small local top-down driving probe; pending actual Lua + WoW validation.
- Offline verification scripts and manual test checklists.
- No public multiplayer or finished racing claimed.
