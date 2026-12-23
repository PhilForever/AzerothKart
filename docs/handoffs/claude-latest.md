# Claude handoff — Party races for up to eight; score partners without a chat channel (proposal)

Prepared 2026-12-05 at about 20:30 CET by Claude. **Owner-directed across the ownership boundary**: this task changes network and score code that Codex owns. Codex's review is requested before any integration.

## Version 1.2.1, ready: Everlook as it is, and an end to "No player named ..." — 2026-12-23 (the owner's two requests)

The owner, after driving Winterspring in 1.2.0, with a picture of the town: **"Wrong structures for Everlook, and they should only be on the right side. It's literally a steamwheedle cartel city is it not? something like that, with walls all around it. It's snowy and we should see everlook wall and some buildings and entrance on the right hand side, and only a flight path on the outside somewhere at the start line. Remove the advert signs and remove buildings outside of the wall, look at the image"**; and, shown the new town: **"Image looks good, approved. After finishing fixing the map: So far the only person with the addon is getting a lot of "No player named '...' is currently playing". ... He still has all his other addons but this supposedly started with 1.0.0 Azeroth Kart, can you check this out and report back to me?"** (The dots stand for his character's name.)

- **1.2.0 is published:** he made the one push at `7b09834` the evening before; both sites have it ([the record](../RELEASE.md#release-120-prepared-2026-12-22)).
- **Everlook** ([the track sheet](../art/tracks/winterspring.md)): a wall all round it on the right of the start, the gate toward the road, domed huts, a large round house, the inn, the workshop with its sign and two stalls inside it only; outside, one wind riders' roost on the left. All racing signs and every other building along the road are gone. Eight new meshes, this project's own (`city_meshes.py`), after his picture and the plan in the client's own files; the town's ground is levelled and its snow trodden (`mounds`, `courts`, `paths` in a layout). The first gate stands 112 units earlier, before the wall. Version 1 stays: same road, same length, same finish.
- **The chat lines are this addon's, since 1.0.0** ([cause, numbers, behaviour](../AUTOMATIC_SCORES.md#when-a-partner-logs-off)): the score exchange whispers each partner once a minute and did not notice that he had logged off: half an hour of it after each parting, without end in a party that is kept. The line comes up at the one who stays online. The owner would not see it himself: EverAuras, which he has, hides such lines for every addon.
- **Fixed in `ScoreSharing`, `ScoreSync`, `ScoreDiscovery`,** the wire unchanged ([the contract](../API_CONTRACTS.md)): four safeguards, each of which would end the flood alone (whom the client knows to be gone; the server's own line; that one line kept out of the chat; doubling pauses for the silent). What the player's own whisper brings back is shown, unless he writes it within two seconds of the addon's.
- **His friend has to update.** Until then, `/reload` after the owner has logged off, and leaving the party, stops it: partners are remembered in memory only.
- **Decided without him, his to overturn:** hiding the addon's own line rather than letting one through; ten minutes until someone the party's list shows as connected is tried again; the number 1.2.1 and the notes' wording; that Everlook's gate is turned from the west, where the client has it, to the south-west (a wall that faces west shows this camera only its top).
- **Found on the way:** his live client is build 71619 of 1.60.1 now; the saved file shows that he has driven all three zone runs to their finish ([evidence](../evidence/2026-12-23-release-1.2.0-in-the-client.md)).
- **Tidied by mistake, without loss:** with this task's own leftovers in the main repository's Git store went two temporary names from 2026-10-28 (`tmp_pack_2SIfz9`, `tmp_idx_qP3bV9`). They were second names of a pack that is there under its own; `git fsck` finds nothing missing.
- **Checked offline** ([the test plan](../TEST_PLAN.md#release-121-claudefront-page-2026-12-23)): the report reproduced with the released files and gone with these; thirty-eight deliberate faults, each caught; old and new versions exchanging scores both ways; the Lua 5.1 suite, the Python tests, the validator, the layout; all zones and battlegrounds rebuilt byte for byte; the package; the push on a throwaway copy. On the developer machine (`02b4479`): the same checks but the rebuilds, and a package with the same 212 files.
- **Not run in the client: nothing of it.** [The check of the chat](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-check-of-the-chat-after-a-friend-logs-off-121-proposed) needs the two of them; Winterspring's list has Everlook in it.
- **Waiting on the owner:** the one push for 1.2.1 ([the command](../RELEASE.md#release-121-prepared-2026-12-23)); his friend's update; whether this build goes into his own client from the package (`release/AzerothKart-1.2.1.zip` in Claude's worktree) or from CurseForge.

## Version 1.2.0, ready: one push for GitHub and CurseForge — 2026-12-22 (the owner's question)

The owner, given Winterspring and a push that publishes nothing: **"Isn't it possible to push to github and publish to curseforge at the same time ish?"**; and, told that it is: **"Alright. What about some kind of release notes or changelog?"**

- **One push does both:** it carries `main` and the version's tag; GitHub has them at once, and the release job makes the GitHub release and the CurseForge upload about half an hour later. [The command and why it is written so](../RELEASE.md#release-120-prepared-2026-12-22). From now on a version is handed to him as that one command; the release job itself is unchanged.
- **Version 1.2.0** (`9b45439`): `Core.lua`, both TOCs, the players' notes under `## 1.2.0`, `README.md` and the page text at seventeen tracks. It holds Winterspring and the canopy's drawing order (the section below), nothing else.
- **Release notes exist and travel by themselves:** each version's part of [release/CHANGELOG.md](../release/CHANGELOG.md) is the CurseForge file's "What's new" and the GitHub release's text. Read on both sites for 1.1.0. He was sent 1.2.0's in chat; the front page now links the list.
- **He had pushed Winterspring itself in the meantime:** GitHub's `main` is `11eff63` (read 2026-12-22, about 22:40). That published nothing.
- **Decided without him, his to overturn:** the number 1.2.0 and the notes' wording.
- **Checked offline** ([the test plan](../TEST_PLAN.md#release-120-claudefront-page-2026-12-22)): the job's own steps that need no CurseForge, the push on a throwaway copy, the package. Claude published and pushed nothing.
- **Not run:** the release job for this version; anything of Winterspring in the client.
- **Waiting on the owner:** the one push; whether he drives Winterspring first (the package is `release/AzerothKart-1.2.0.zip` in Claude's worktree; his word to install it); his word to put the page text on CurseForge by hand.

## Winterspring: first in the Road to Hyjal; 1.1.0 is published — 2026-12-22 (the owner's request)

The owner, looking at 1.1.0 in his client, with his line drawn on the zone's map: **"Maps look good, lets go. I've pushed them to github. Then get started on Winterspring. Let's make it start at the flightpath outside Everlook, then down to Darkwhisper Gorge, ending in the tunnel at the end into hyjal. Add it at the top of Joruney to hyjal in the map selection. Stick to the theme as well."**

- **Built** ([the track sheet](../art/tracks/winterspring.md)): one run of **11,206 units** along Winterspring's own road at its real length: from the wind riders' nests north-west of Everlook round the town, south-east and south down the snow road, past Ice Thistle Hills and Owl Wing Thicket, over the bridge of rock that spans Frostwhisper Gorge, and through Darkwhisper Gorge's canyons and four tunnels to a fifth, the tunnel to Hyjal; **the finish is inside it**. A test driver that keeps to the road's middle takes about 54 seconds (Felwood 78, Mount Hyjal 95). Eight gates. The world is 3840 × 8192 units, three to the yard, measured from his client (`scripts/winterspring_survey.json`: numbers only).
- **What makes it Winterspring:** moonlit snow, blown over the road between its ruts; pines deep in snow; Everlook's igloos, stores and racing signs; yetis, owlbears, a violet dusk in the thicket; a blue depth with mist under the bridge; then the snow gives out and the burnt gorge begins: layered rock, embers, altars, bones, two violet braziers at each tunnel's mouth, and a green light from Hyjal's side at the end of the last.
- **Tunnels needed no addon code:** the rock over each is a piece of the canopy, which hides the way under it and fades as the player's kart goes in; the way inside is in the ground's picture.
- **One change in `UI.lua`, for all three zone runs:** the canopy is drawn from the north down. Each tree used to keep one of the pool's textures by its number along the road, so that where the road does not run north a trunk could be drawn over the crown in front of it: 83 of Mount Hyjal's 209 overlapping pairs, 56 of Felwood's 312. Their data and pictures are unchanged.
- **Its times stay on the player's own board and racing it needs this version on every client,** as the other two's. Codes appended: the invitation's `H`, the room's seventeenth track.
- **Decided without him, his to overturn:** the Horde's flight path, where his arrow starts, not the Alliance's; the northern of the client's two ways through Darkwhisper Gorge, which his line runs nearer; the finish 190 units inside the tunnel; what stands over the road and is not there in the client (the start's banner, an arch of ice, two broken gates; the serpent's bones lie beside the road there); how bright the snow and how dark the gorge is; "the theme" read as the zone's own look in the finish of the cup's other two; the cup keeps its name, Road to Hyjal (he wrote "Journey").
- **Found on the way:**
  - This road crosses one of its gates' lines three times, twice the wrong way. A gate now stands where the road crosses its line the gate's own way; every older gate stands where it stood.
  - The road runs down the map and up in height: 742 units from below Everlook to the last canyon. No text calls it downhill.
  - The canopy's sheet is 85% full; packing it in rows or by size did not fit it in 2048, trying orders did.
  - Two painters ran out of 8 GB of memory three times in the last check, on Mount Hyjal even with one zone a run and the drawn models kept. The run then waits for the killed painter without end; the one picture lost that way was checked by itself. What fits is in [the sheet](../art/tracks/felwood.md#rebuilding).
- **What it costs:** twenty-three files, 80 MB of the source tree's 671. The package: 212 files, 194.9 MB installed, ZIP 69.4 MB (1.1.0: 189, 176.6 and 60.2). A release's build on GitHub took 27 minutes for 1.1.0; this adds about three. Not measured in the client.
- **1.1.0 is published:** he pushed the tag `v1.1.0` at `6553c1f`. The release job's first real run passed in 26 min 53 s; the GitHub release was made at 19:13; CurseForge took the file (10531337) and approved it at 19:27, tagged 1.60.1 and 1.60.2 ([the record](../RELEASE.md#release-110-prepared-2026-12-22)). The page's text there is not changed by an upload: with his word, [the new text](../release/DESCRIPTION.md) goes on it by hand.
- **Checked offline** (cloud; the numbers are in [the test plan](../TEST_PLAN.md#winterspring-claudefront-page-2026-12-22)): the Lua 5.1 suite PASS (64 test files); thirty deliberate faults, each caught; the Python tests (60) OK; `validate_project.py` STATIC PASS (314 paths); the layout check 0 faults; the three zones' data and ninety-nine pictures rebuilt byte for byte from only the Warcraft III files the sheets' commands name, starting with no kept sprite; Winterspring's commands run on the owner's install (373 files, the same as the build read); the survey run again, the same file; the three battlegrounds' data and eleven pictures rebuilt byte for byte under the changed generators; a package built, and every picture its `Courses.lua` names found in it. On the developer machine (`a830d3d`): the validator, the Python tests (60), the thumbnails, the layout check with the client's fonts (0 faults) and the Lua 5.1 suite (64 files, in four parts), all PASS.
- **Not run in the client: nothing of this.** [The Winterspring check](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-winterspring-check-proposed) is open. Unknown until then: the rock clearing over a moving kart, the snow's brightness on a real screen, the new drawing order over moving karts on all three maps, twenty-two pictures loading at once, frame time, and whether 54 seconds is a good length.
- **Waiting on the owner:** his word to install this build for a drive. (He pushed it to `main` the same evening; the release is the section above.)

## Version 1.1.0, tested by him and ready to tag; why his pushes are not on CurseForge — 2026-12-22 (the owner's question)

The owner: **"I've pushed the past updates to git but I dont see them on curseforge, check pls"**; and, told the cause: **"sweet, get the newest maps into my addons folder so i can test"**; and, some fifteen minutes after the install: **"Maps look good, lets go. I've pushed them to github."**

- **What was found** (read on both sites, 2026-12-22, about 18:00 local): pushing `main` publishes nothing, and was never meant to: the release job runs for a pushed tag `v*` only. Actions held three runs, his pushes of 2026-12-21, each the setup check alone ("Nothing was uploaded."). The only tag is `v1.0.0`. The CurseForge project (1890117) is approved and public with one file, `AzerothKart-1.0.0.zip`, tagged 1.60.1 and 1.60.2, both of the Forever type (88568). GitHub's `main` was `fbb6ae8`: neither Felwood nor Mount Hyjal is there.
- **What was done** (`6553c1f`): version **1.1.0** in `Core.lua` and both TOCs; the notes under `## 1.1.0`; `README.md` and `docs/release/DESCRIPTION.md` brought up to sixteen tracks in five cups, with the minimap button; `## Interface: 16001, 16002`; the release job asks CurseForge (`curseforge-check`) before it builds, so that a refusal there no longer leaves a GitHub release without its CurseForge file. The record: [RELEASE.md](../RELEASE.md#release-110-prepared-2026-12-22). Nothing was published or pushed.
- **Installed at his word** (live client only, not a standing permission): the package built from `6553c1f` (189 files, 176.6 MB, ZIP 60.2 MB, SHA-256 `fcd714c1…`) was copied over the 1.0.0 files in his live client's addon folder: 15 files changed, 79 new, none deleted, all 189 then read back and equal to the package's record. The 110 files that were there are kept beside the install record, `local-artifacts/installs/20261222-172030/` in Claude's worktree. His saved times and settings were not touched. What he saw: [the note](../evidence/2026-12-22-release-1.1.0-in-the-client.md).
- **On GitHub:** his push of 18:29 put `6553c1f` on `main`; the setup check on it passed against CurseForge itself, with 1.60.1 (id 17053) and 1.60.2 (id 17629).
- **Decided without him, his to overturn:** the number 1.1.0 (proposed before, not answered); that both maps go with it; 16002 beside 16001, untested there.
- **Checked offline:** the release job's own steps rehearsed in a fresh clone against stand-ins (22 minutes, every step passed: the validator, the 60 Python tests, the 63 files of the Lua 5.1 suite, the build without any kept picture, the GitHub release and the upload, tagged 1.60.1 and 1.60.2); its ZIP is the one in his client byte for byte; the push that publishes tried on a throwaway copy; on the developer machine the validator, the tag check and the Python tests.
- **Not run:** the release job on GitHub (this tag will be its first run) and an upload to CurseForge; in the client, the three open checks point by point.
- **Waiting on the owner:** one command, which makes the tag at the commit he tested (from the repository's folder: `git push origin 6553c1f:refs/tags/v1.1.0`). After it: read the run and the new file, and, with his word, put the new page text on the CurseForge page, which an upload does not change. He looked at both maps and asked for no change: Felwood's art, asked about below, stays as it is.

## Mount Hyjal: the Road to Hyjal's second course — 2026-12-22 (the owner's request)

The owner (2026-12-21): **"Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top"**; on waking (2026-12-22): **"get started on the Hyjal map when you're done with whatever this is"**; and, with the new Felwood in front of him: **"Cool. Not able to check it now but get started on Hyjal please."**

- **Built** ([the track sheet](../art/tracks/mount-hyjal.md)): one run of **19,744 units** along Mount Hyjal's one road at its real length, from the tunnel out of Winterspring's Darkwhisper Gorge in the south-east corner, west and north round the zone, to the door of the Hyjal Summit raid in its north-east. A test driver that keeps to the road's middle takes about 94 seconds (Felwood 78, Alterac Valley 38). Eight gates, four bridges, no fences, no ice. The world is 7680 × 4864 units, three to the yard, measured from his client (`scripts/hyjal_survey.json`: numbers only).
- **What makes it Hyjal:** eight stretches, each with its own trees, plants and light (the tunnel, the Tainted Foothills, the Felblood Scar, Malorne's Retreat, Mourning's Rest, the Cradle of Tranquility, Dae'gun, the Summit of Eternity); the client's own lamps and fires, lit; slime that shines; wisps; and, **over the road itself**, the tunnel's mouth, a rock arch and two of the World Tree's roots, which fade as the player's kart goes under them.
- **No addon code was added.** It is data, pictures and its registration (`Courses`, `Menu`, the gates' style, the wire's `G` and sixteenth track). It fills the tile pool: forty pictures.
- **Its times stay on the player's own board and racing it needs this version on every client,** as Felwood's.
- **Decided without him, his to overturn:** the grid just outside the tunnel; where the client's road stops (across the Scar and through Mourning's Rest) the way the ground leaves; two turns wider than the client's; the last stretch turned north to face the raid's door, where the client's runs on east to it; the places brought in to where they can be seen; the colours and the darkness of each stretch.
- **The art is better than Felwood's.** Warcraft III: Reforged carries two sets of models. Felwood is painted from the classic set, as the cities and the battlegrounds are but for a few pieces; Hyjal from the remade one (`_de`), which only the Scarlet tracks' soldiers and banners had used before, whose leaves, bark and roofs are painted at up to 2048 texels. The two maps of the cup now differ in finish. Two parts of Felwood were painted from the remade set as a sample (scratch, not in the repository) and sent to him beside the same parts as they are. Painting all of it again keeps the road, the gates and the bridges and moves the trees; not started, **asked of him**.
- **Found on the way:**
  - The generator could lay two neighbouring groups of pictures over one another by a strip (32 units, at the north of this map). The test that asks for none refused it; `cover` now places them side by side. Felwood's are unchanged.
  - The test that no two trees on the screen share a texture looked at the window with a margin all round, wider than any window is; it now looks at the window itself, facing sixteen ways.
  - The refused messages in two protocol tests used the next free track code, which this course took; they now use one far from it.
  - Two neighbouring pictures shaded the ground by a hole in the terrain a level or two apart: each filled the hole from the part of its rim it could see. It is now filled once for the zone.
  - The bands of shade on a bridge's rails step by each picture's own edge, so on the Summit bridge, which two pictures share, they jump by a few texels. It does not show. Putting it right changes one of Felwood's pictures: with its next painting.
  - Painting two pictures side by side needs some 4 GB of memory a job (three runs were killed here before that was seen); the builder now keeps only the sprites of the zones it paints.
- **What it costs:** forty-two files, 142 MB of the source tree's 591. The package: 189 files, 176.6 MB installed, ZIP 60.2 MB (with Felwood alone 48.9). Loaded, by their sizes: 17 MB as the package's BLPs and 8 MB for the trees and arches. A release's build on GitHub takes about eighteen minutes to encode the pictures. Not measured in the client.
- **Checked offline** (cloud; the numbers are in [the test plan](../TEST_PLAN.md#mount-hyjal-claudefront-page-2026-12-22)): the Lua 5.1 suite PASS (63 test files); twenty-five deliberate faults, each caught; the Python tests (59) OK; `validate_project.py` STATIC PASS (305 paths); `preview_ui.py --check` 0 layout faults; `Zones.lua` and both zones' seventy-six pictures rebuilt byte for byte from only the Warcraft III files the two sheets' commands name, with no kept sprite; Mount Hyjal's commands run on the owner's install (430 files, the same as the build read); the three battlegrounds' data and eleven pictures rebuilt byte for byte under the changed generators; a package built, and every picture its `Courses.lua` names found in it. On the developer machine (`3677e93`): the validator, the Python tests (59), the thumbnails, the layout check with the client's fonts (0 faults) and the Lua 5.1 suite (63 files, in three parts), all PASS.
- **Not run in the client: nothing of this.** [The Mount Hyjal check](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-mount-hyjal-check-proposed) is open. Unknown until then: how dark each stretch is on a real screen, the arches above moving karts, forty-one pictures loading at once, frame time, and whether 94 seconds is a good length.
- **Waiting on the owner:** his answer about Felwood's art; his eyes on both maps' pictures (sent in the conversation); the push of everything after `fbb6ae8`, which he has put on GitHub's `main` (the minimap button and the AddOn list's icon are there; both Felwoods and Mount Hyjal are not; earlier entries here counted from `50f70f0`) (`git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart" push origin claude/front-page:main`); his word to install the build for the client checks; when to release (1.1.0 proposed).

## Felwood again: a long road through big, dark woods — 2026-12-22 (the owner's answer)

Shown the first Felwood (the section below: one unit to the yard, 27 seconds, small trees on a bare valley floor), the owner: **"Nah, felwood road should be long. Trees big. It's literally the deep dark woods and the road through is long"**. That version was committed (`c5fc50e`) and never pushed, installed or released; this replaces its data, pictures and layout. What the section below says of the first version's scale, length, corridor and pictures no longer holds; what it says of the cup, the board, mixed versions and the repaired tools does.

- **Built** ([the track sheet](../art/tracks/felwood.md), rewritten): the zone at **three units to the yard**, the battlegrounds' scale: 5248 × 11392 units, a road of **15,968 units**, near twice Alterac Valley's. A test driver that keeps to the road's middle takes about 78 seconds (Alterac Valley: 38). 208 great trees of sixteen kinds down both sides of the road, each some 230 units across (the road is 104 wide; the race window shows 533 × 320), 609 more behind them; the light falls to two thirds at the verge and a third under the trees; mushrooms, fires and moonwells glow. The same eight gates and two bridges at the same places in the zone.
- **New in the addon, for any course:**
  - *Pictures as boxes.* A course's `tiles` may be boxes anywhere in its world, up to forty, and need not cover it; only those under the camera are placed. Felwood has thirty-two, at most 1024 a side: the 45% of its world that a camera can show. Their boxes come from `Zones.lua`; `Courses.lua` names their files after the first.
  - *A canopy.* `Zones.felwood.canopy` lists trees drawn from one picture (`Canopy.tga`) **above every kart**. A tree fades to three tenths as the player's own kart comes under its crown. No leaf hangs over the road itself (55 units or more from its middle). Another racer under a crown is hidden by it unless the player is under it too.
  - The window's pool is 137/307/297.
- **How it is painted:** `scripts/zone_paint.py` (new) works out which ground a camera can show, covers it with pictures, and paints each on its own with a margin, every pattern by the world's coordinates, so that parts painted apart meet (three overlaps painted twice: no texel differs). About five minutes under PyPy on two cores.
- **Decided without him, his to overturn:** the woods shut 176 units from the road's middle; how dark it is; how far a tree fades; the leaves' colours (dark green, olive, a sick yellow-green, a little rust); the camps brought in from where the client has them to where they can be seen from the road.
- **What it costs:** thirty-five files for one course, 107 MB of the source tree's 449. The package: 147 files, 150.3 MB installed, ZIP 48.9 MB (1.0.0: 38 MB). Loaded, by their sizes: 13 MB as the package's BLPs and 4 MB for the trees. Not measured in the client.
- **Found on the way:**
  - The release packager would have shipped Felwood broken: it changes the picture names it finds in `Courses.lua`, and thirty-one of the thirty-two are not written there. `Courses.lua` now takes their ending from the first; `build_release.follows_first` converts them, and a test holds both to it.
  - Two parts painted apart differed at first: the relief's shade looked 192 units away and the margin is 128. It now looks 96, and the painter refuses a longer reach than its margin allows.
  - `Battlegrounds.lua` built under PyPy is not the checked-in file (some of Warsong Gulch's wall points differ). It is built with CPython; Felwood's files come out the same under both where compared (`Zones.lua`, the canopy, two of the thirty-two pictures).
- **Checked offline:** (cloud; the numbers are in [the test plan](../TEST_PLAN.md#felwood-and-the-road-to-hyjal-claudefront-page-2026-12-22)): the Lua 5.1 suite PASS (62 test files), and under Lua 5.4 the four test files the canopy and the pictures changed; nineteen deliberate faults in the canopy's and the pictures' code and data, eighteen caught and one that changes nothing; the Python tests (59) OK; `validate_project.py` STATIC PASS (295 paths); `preview_ui.py --check` 0 layout faults; `Zones.lua` and Felwood's thirty-four pictures rebuilt byte for byte from only the Warcraft III files the sheet's commands name; the three battlegrounds' data and eleven pictures rebuilt byte for byte under the changed generators; a package built, and every picture its `Courses.lua` names found in it; from every second place a kart can stand, facing eight ways, the camera shows only ground that has a picture, and never more than thirteen trees. On the developer machine: the validator, the Python tests, the thumbnails, the layout check with the client's fonts and the Lua 5.1 suite (62 files, in three parts), all PASS.
- **Not run in the client: nothing of this.** [The Felwood check](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-felwood-check-proposed) is rewritten, its look first. Unknown until then: how dark it is on a real screen, the canopy above moving karts, thirty-three pictures loading at once, frame time, and whether 78 seconds is a good length.
- **Waiting on the owner:** his eyes on the new pictures (sent in the conversation); the push, now seven commits (`git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart" push origin claude/front-page:main`); his word to install the build for the client checks; when to release (1.1.0 proposed).
- **Next task: Mount Hyjal**, by the same means: "a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top".

## Felwood: the first zone run, in a fifth cup — 2026-12-22 (the owner's request)

Asked for map ideas, the owner wrote: "Maybe a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top Felwood is another one like that." Then: **"Alright, lets make some maps. Start with Felwood. Bottom to top."**

- **Built:** [Felwood](../art/tracks/felwood.md): one run of 5,451 units up the zone's own road, south to north, from the Ashenvale border to Timbermaw Hold. Eight gates, two bridges over brooks, no fences, no ice, flat Physics12. It is the first course of a fifth cup, **Road to Hyjal** (his Hyjal idea). In solo, the two-player duel and party rooms. New in the addon: `Zones.lua` (generated), `Assets/Tracks/Felwood/` (two 2048 × 2048 pictures and a 256 × 512 preview of the whole run), a fifteenth thumbnail; the players' readme and the in-game credits name it.
- **Measured from his client** (WoW Forever, product `wowf`, read without modification): `scripts/felwood_survey.json`, map `kalimdor`, tiles 31 to 37 by 17 to 26: 45 ground textures' weights, heights and water every four units, 12,603 placements. Numbers only; no client file is in the repository. The route follows the client's road texture (97% of it), and the two bridges stand where the client's do.
- **The scale, and what it costs.** The road is 1,528 yards wide east to west and a course's pictures are bands at most 2048 across, so the zone is drawn at **one unit to the yard**; the battlegrounds are three. The trees, hills and buildings are therefore small against the kart, and the run is short: about 27 seconds at top speed (Alterac Valley: 41). This is the thing most likely to disappoint him in the client. The alternative is the road in two or three legs at a larger scale; not built, his to choose.
- **Decided without him, his to overturn:** the cup and its name; the scale; a **corridor** (ground further than 300 units from the road's middle is shut, drawn as thick undergrowth where the ground is flat; most of the corridor's edge is cliff); the bridges as narrow places with brooks drawn much wider than the client's and shut from bank to bank; the gates' names; the preview showing the whole run; the HUD's "Undergrowth"; and how its times are kept (next point).
- **Felwood's times stay on the player's own board.** The score exchange greets with fifteen fixed slots, fourteen of them the released courses'; 1.0.0 refuses any other count and any other catalogue. Adding Felwood to it would end score exchange between 1.0.0 and later versions for every board. So `ScoreSync.Carries` names the fourteen; Felwood's times are saved as all are, its board says "Saved on this computer | Not shared with other players yet", and a best is placed and celebrated on that board ("#1 of 1 on your own board"). **Measured with 1.0.0's own files** (commit `50f70f0`) run beside this build: the two send the same HELLO (catalogue hash `98CE7E58`, now pinned in `test_score_sharing`) and each learns the other's row. Sharing Felwood's board needs a new message that 1.0.0 ignores; not designed.
- **Mixed versions in a race.** Felwood's wire codes are appended (invitation `F`, the room's fifteenth track); nothing else moves. 1.0.0's own decoders refuse a Felwood invitation and a room notice naming Felwood (measured), and read the other courses' as before. So a friend on 1.0.0 does not see a Felwood invitation, and a 1.0.0 member of a room drops out 13 seconds after its host chooses Felwood (the host's notices stop decoding). Nothing tells the host why. The players' notes say everyone needs this version for Felwood.
- **Shared generators changed** (`battleground_paint.py`, `battleground_sprint.py`, `build_battlegrounds.py`, `wow_map_survey.py`): a survey scale, two-byte heights, a corridor, deep water, courses without ice, eastward gates, an evened street, a brook under a bridge, plank decks, a whole-world preview; `zone_layouts.py`, `build_zone_tracks.py` and `wdt_tiles.py` are new. **The three battlegrounds rebuilt byte for byte under them**: `Battlegrounds.lua` and all eleven pictures (`build_battlegrounds.py --check` from a fresh extract of the Warcraft III files, in the cloud). Alterac's survey re-run gives the same relief, water, placements and ground.
- **The Lua suite ran out of memory about one run in three** once Felwood's data was in every mock client (ten of thirty-two full runs; none of nine on the commit before), always in `test_session_transport`. Inside a failed run Lua's own heap count was 1,867 MB, and 2 MB after a full collection: garbage the incremental collector had not come round to. The test files share one Lua state, each mock client loads the whole addon (about 1.4 MB of source, parsed without a collector step), and which runs failed changed with the process's memory layout. `tests/run.lua` and `scripts/test_lua.py --tests` now collect after each file. The game loads each module once; nothing of this arises there. The release workflow runs this suite, so an unfixed suite would have failed releases at random.
- **One of this task's own tool changes was caught late.** To read a continent's tiles within memory, the survey weighed only the world's chunks, and with that had stopped listing ground textures that lie wholly outside the world. Alterac Valley's layout names four such; a re-survey would then not have built. The survey lists them again by default, and `--ground-inside` (Felwood's command) leaves them out. Re-run: Alterac's survey has its 19 planes as before and the valley builds unchanged from it; Felwood's is the checked-in file byte for byte.
- **Two earlier sheets' rebuild commands were incomplete**, found by that fresh extract: Warsong Gulch's left out the palisade's texture, Arathi Basin's the hay models (loaded by the build though none is drawn). Both sheets are corrected; `tests/test_rebuild_commands.py` (new) and the validator hold every surveyed track's commands to what its layout and sources list name.
- **Checked offline** (cloud; see the numbers in [the test plan](../TEST_PLAN.md#felwood-and-the-road-to-hyjal-claudefront-page-2026-12-22)): the Lua 5.1 suite PASS (62 test files; thirteen full runs of thirteen since it collects after each file, where ten of thirty-two ran out of memory before); under Lua 5.4, 61 of the 62 pass and `test_multiplayer_integration` fails exactly as it does on the commit before (not looked into; the game runs Lua 5.1, and so does the release workflow); 28 deliberate faults in the changes, each caught (one only after a test's stand-in was corrected); the Python tests (55) OK; `validate_project.py` STATIC PASS (293 paths); `preview_ui.py --check` 0 layout faults; `build_zone_tracks.py --check` from only the Warcraft III files the sheet's commands name; `build_battlegrounds.py --check` on all three battlegrounds; both surveys re-run, and Alterac Valley rebuilt unchanged from its re-run survey; a package built from the working tree: 116 files, 136.4 MB installed, ZIP 41.7 MB, Felwood's two pictures at 36.3 and 35.6 dB. On the developer machine (`c5fc50e`): the validator, the Python tests (55), the thumbnails' `--check`, the layout check with the client's fonts (0 faults) and the Lua 5.1 suite in three parts (62 files, about 153 s).
- **Not run in the client: nothing of this.** [The Felwood check](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-felwood-check-proposed) is open, its second point first: whether the zone at this scale reads well. Not checked anywhere: a real race on it, its two pictures' seam on screen, memory and frame time.
- **Not done:** Winterspring and Mount Hyjal (the cup has one course); a score message for courses added after 1.0.0; a capability exchange so that a host can see who lacks a course; the front page's and the CurseForge description's track count (they describe 1.0.0 and change with the next release).
- **The owner on waking (2026-12-22):** "I don't know what took so long but I just woke up and gtg to work, get started on the Hyjal map when you're done with whatever this is". He was told what took the night (the zone's survey and tools, four ten-minute picture builds, and the three problems above), sent the review picture, and told the scale, the board and the version limits. **Next task: Mount Hyjal**, by his earlier line: "a Mt hyjal run juSt following the path? Ending at the raid entrance bottom>top".
- **Waiting on the owner:** his eyes on the pictures (sent in the conversation); the push, five commits now (`git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart" push origin claude/front-page:main`); his word to install the build in his client for the manual checks (the minimap button's too); when to release, and as which version (1.1.0 proposed: the players' lines wait under "Unreleased" in `docs/release/CHANGELOG.md`).

## An icon in the AddOn list — 2026-12-21 (the owner's question)

The owner, with a screenshot of the game's AddOn list: **"no icon here?"** Azeroth Kart showed the client's question mark; its title was the normal gold, so nothing failed.

- **Why:** neither TOC named an icon. Forever's AddOn list reads `## IconTexture:` (the addons installed beside this one use it, with 32×32 TGAs among them; one also uses `## Category:`, which puts it under a header).
- **Changed:** both TOCs: `## IconTexture: Interface\AddOns\AzerothKart\Assets\UI\MinimapIcon.tga`, the minimap button's kart. `validate_project.py` requires that line in both TOCs and the file in the addon; a wrong path, a missing line and a missing file each fail it.
- **Checked offline:** the validator, `test_publish_release` (it reads the TOCs), `test_menu` and `test_group_race` (they read the TOCs' load order), the layout check. **Not seen in the client**; it ships with the minimap button.
- **Not done:** a `## Category:` header for Azeroth Kart; offered to the owner, not asked for.
- **Waiting on the owner:** as in the section below: the push, the install for the manual check, the next version.

## A minimap button, on by default, off in Settings — 2026-12-21 (the owner's request)

The owner: **"Aight, pushed, waiting for approvel from curseforge. Let's add an optional minimap icon yeah? on by default but able to turn off in settings."**

- **The setup check passed on GitHub** (Actions run 1 on `main` at `50f70f0`, job "Check the CurseForge setup (uploads nothing)"): "the token works, the project is 1890117, and a release of this TOC is tagged with game version 1.60.1 (id 17053). Nothing was uploaded." The release job was skipped, as designed for a push that is not a tag. The project still waits for CurseForge's moderators.
- **Built (`5af9881`):** [`MinimapButton.lua`](../../addon/AzerothKart/MinimapButton.lua), loaded before `Core.lua`, made once at `ADDON_LOADED` inside a `pcall` (a failure costs only the button and says so in the chat). Click toggles the window (`UI.Toggle`, as `/azkart`), right-click opens Settings (`Menu.Show`'s rules keep a race or a party room on screen), a drag moves it round the rim and saves the place, the tooltip names the three actions. `GetMinimapShape` from minimap addons is honoured (square, corner, side and three-corner shapes), and the place is found again after every loading screen. [What it does, how it was chosen and tested](../art/ui/minimap-button.md).
- **Settings:** a fifth check, **Minimap button**, on by default; the rows are 64 units apart now and "Settings are saved for your account." sits beside Back. Saved as `preferences.minimap` (default true) and `preferences.minimapAngle` (default 200 degrees: left, a little low), read defensively.
- **Art:** `Assets/UI/MinimapIcon.tga`, 32×32, 4 KiB: the Steam Tank's own frame side on without its shadow (`scripts/build_minimap_icon.py`, with `--check` and `--preview`). Six karts were compared inside the ring at 22 and 34 screen pixels; the brass tank read best. The ring (136430), dark disc (136467) and hover glow (136477) are the client's textures by file ID, the same ones other addons' minimap buttons use; all three were found in the 1.60.1 client's files, and none is stored in the repository.
- **Checked offline:** `test_menu` covers the button and its preferences, 18 deliberate faults each caught (two first missed led to a test of the button made without preferences and to removing a check that `Menu.Show` already makes); menu tests also under Lua 5.4; the full Lua 5.1 suite PASS (2 min 15 s); the Python tests (45) OK; budget 135/247/297; `preview_ui.py --check` with the client's fonts 0 layout faults; `validate_project.py` STATIC PASS (278 paths); a package built from it: 112 files, 131.6 MB installed, ZIP 37.9 MB. On the developer machine: the validator, the icon's `--check`, the layout check, the menu tests and the package and publishing tests again.
- **Not run in the client.** The [manual check](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-minimap-button-check-proposed) is open: the kart's legibility at his scale, the tooltip's place, the drag, the reload, the Settings check, a race, other minimap buttons.
- **Waiting on the owner:** the push (`git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart" push origin claude/front-page:main`); his word to install the build in his client for the manual check; when to release it, and as which version (1.1.0 proposed; the players' line waits under "Unreleased" in `docs/release/CHANGELOG.md`, and the front page and the CurseForge description get a line about the button then).

## CurseForge set up; the project number in the TOCs; a check of the setup — 2026-12-20, late (the owner's steps)

The owner, after the walkthrough: **"1. Done, pushed. 2. Done. Uploaded. 3. Done. 4. Done 5. Project ID: 1890117"**.

- **Seen, not taken on trust:** GitHub `main` at `129f713`; the repository secret `CF_API_KEY` listed in the repository's Actions secrets (its name; a value is never shown); in his CurseForge authors console the project **Azeroth Kart, 1890117**, status "New" ("Until approved by a Moderator, the project will not be visible to others"), with `AzerothKart-1.0.0.zip` as type R, "Under Review", game versions 1.60.2 and 1.60.1. The public page `curseforge.com/projects/1890117` answers 404 until the approval.
- **Changed:** `## X-Curse-Project-ID: 1890117` in both TOCs (after `## X-AzerothKart-TOC`), the addon's only change, shipped with the next version. `publish_release.py` refuses TOCs that name different projects and gains `curseforge-check`: one read-only request (`/api/game/versions`) that proves the token, names the project and finds the game version, and uploads nothing. The workflow runs it as the job "Check the CurseForge setup" on a push to `main` that changes the workflow, the script or a TOC, and by hand (Run workflow); the release job now runs on tag pushes only and the two jobs have their own permissions (read, and write for the release).
- **Game versions:** the release is tagged from the TOC's interface. Live is 1.60.1 (16001); 1.60.2 (16002) is on the test realm since 2026-12-15 (Blizzard's PTR post) and already a CurseForge game version, which the owner ticked for 1.0.0 by hand. When 1.60.2 goes live, the TOCs need 16002 (or `16001, 16002`) and the validator's interface check with them.
- **Checked:** `tests/test_publish_release.py` 20 tests (three new: the check sends one GET and no upload, reports a refusal without the token, needs the token; disagreeing TOCs refused unless the variable decides); two deliberate faults caught (an upload inside the check; disagreeing TOCs ignored); the Python tests (45) and the Lua 5.1 suite (2 min 10 s) PASS after the TOC change; `validate_project.py` STATIC PASS; the workflow file parsed. **NOT RUN:** the check on GitHub. It runs by itself with the owner's next push, because that push changes the workflow, the script and the TOCs.
- **Next:** read that check's result on the Actions page. Then the first `v*` tag is the first real release run.

## Publishing by tag: GitHub release and CurseForge upload — 2026-12-20, late (the owner's request)

The owner: **"take me through how to setup automatic push from github to curseforge, we've done it before but i forget"**.

- **How ForeverRank does it** (read from its repository and its last run): `.github/workflows/release.yml` runs `BigWigsMods/packager@v2` on every pushed `v*` tag, with the repository secret `CF_API_KEY` and `## X-Curse-Project-ID:` in the TOC. Its run of v0.6.0 logged "Build type: non-retail version-forever", "Game version: 1.60.1", the upload to its CurseForge project, and the GitHub release with the ZIP. So the packager knows WoW Forever.
- **Why Azeroth Kart does not use the packager:** it packages the source tree, which here means the 60 uncompressed pictures (337 MB installed, a ZIP of about 126 MB) and no BLP. The package must come from `scripts/build_release.py`.
- **Built:** [`.github/workflows/release.yml`](../../.github/workflows/release.yml) on every pushed `v*` tag: check, offline tests, build, GitHub release, CurseForge. [`scripts/publish_release.py`](../../scripts/publish_release.py) (standard library only): `check <tag>`, `notes <version> [--github]`, `curseforge <zip> [--dry-run]`, through CurseForge's documented upload API (`/api/game/versions`, `/api/projects/<id>/upload-file`, header `X-Api-Token`). How it works and the owner's one-time steps: [RELEASE.md, "Publishing a version"](../RELEASE.md#publishing-a-version).
- **Choices:** game version by name from the TOC's interface (16001 is 1.60.1), the Forever type 88568 taken when the name appears under several types, an unclear list refused; the project number from `CURSEFORGE_PROJECT_ID` or the TOC; display name "Azeroth Kart <version>", type Release, notes as Markdown; a missing token or project number fails the step (after the GitHub release), so a half-configured release cannot pass unnoticed. No encoded-picture cache in the workflow: GitHub keeps a tag run's cache for that tag only.
- **Actions pinned to the current majors** (read from their repositories on 2026-12-20): `actions/checkout@v7`, `actions/setup-python@v7`. Tools pinned to versions with wheels for the runner's Python 3.12 (checked by downloading them): numpy 2.2.6, Pillow 12.3.0, lupa 2.8.
- **Checked:** `tests/test_publish_release.py`, 17 tests, against a stand-in CurseForge on the machine; six deliberate faults in the script, each caught; the release step against a stand-in `gh` (no release: created with notes and ZIP; release without the ZIP: added; with it: left alone); the workflow file parsed. **In a fresh clone with the pinned tools:** `check v1.0.0`, `validate_project.py` STATIC PASS, the Python tests (42) and the Lua 5.1 suite PASS (2 min 17 s), and the build with no picture cache in 524 s, with the same 110 files as the package installed in his game (the manifests are equal); then the upload step sent that ZIP, 37,918,821 bytes, to the stand-in byte for byte, with the token header, game version 14444 of the stand-in's list and the 1.0.0 notes. **NOT RUN:** the workflow on GitHub, and any request to CurseForge; the first tag after the owner's setup is the first real run.
- **Waiting on the owner:** the CurseForge project with 1.0.0 as its first file, uploaded by hand; the API token as the secret `CF_API_KEY`; the project's number, for the TOCs or the variable; then his push of `main`.

## One maintainer; the history stays as it is; the ledger entered — 2026-12-20, night (the owner's decisions)

The owner: **"you will be the sole maintainer of the addon going forward."** Codex is no longer part of the project.

- **What changes.** Claude maintains the whole addon: simulation, physics, networking, scores, rendering, menus and art. No file or function is another owner's; no change waits for another agent's review; a handoff no longer carries notes "for Codex", and the review of the party-race work asked of Codex on 2026-12-05 is withdrawn with the arrangement. [Codex's last handoff](codex-latest.md), the ownership tables and the review notes stay in the repository as the record of how the addon was built.
- **What does not change.** The owner's instructions come first. Nothing is claimed about the game that was not run in the game. No push, no install into a game folder and no release without his word; no reset, rebase or force push. A section on top of this file ends every task.
- **The ledger is written directly.** `docs/PROGRESS.md` has a new top entry with the decision and with the six entries of December that were waiting in this file as "pending"; from now on each task's entry goes there at once, and this file no longer carries a pending one.
- **The rule files** (`AGENTS.md`, `CLAUDE.md`; outside the repository since this evening) carry a dated note at their top saying the same, in the Claude working folder and in the claude.ai project. [DEVELOPMENT.md](../DEVELOPMENT.md#agent-instruction-files) and [INDEX.md](../INDEX.md) say that older documents describe the arrangement before.
- **The history stays as it is.** Asked whether it should be rewritten, after a check of every version of every text file and of the commit log, the owner decided to leave it.
- **Not touched:** Codex's two working folders and its 67 local branch names on the developer machine (every one contained in `main`); they are the owner's to clear or keep.
- **Checked:** `validate_project.py` `STATIC PASS`; `git diff --check` clean. Documents only; no Lua, asset or packaged file changed; nothing installed.
- **Waiting on the owner:** the push of this branch to `main` (three commits since the release: the tidied repository, the validator fix, this one).

## The public repository tidied: agent files, kick-off prompts and the leaderboard store out — 2026-12-20, evening (the owner's instruction)

The owner, about to publish, with a picture of the repository's root on GitHub: **"I'm about to publish we need to clean up the github more I think I see some files that really dont need to be there"**. Asked about the two kinds that were a choice, he answered: the agent files, **"Remove both"**; the `services` folder, **"Remove it"**.

- **Found first:** he had pushed `e4a4642` and **published the release**: "Azeroth Kart 1.0.0", tag `v1.0.0` at `e4a4642`, 2026-12-20 18:55 UTC.
- **Out of `main`, all still in the history at `e4a4642`:** `PROMPT_01_MASTER.md` and `PROMPT_02_SCHEDULED_CONTINUE.md` (Codex's kick-off prompts; nothing read them); `AGENTS.md` and `CLAUDE.md`; `services/` (seven files) with `tests/test_leaderboard_store.py` and `scripts/export_score_catalog.py`. The root is now `addon`, `docs`, `scripts`, `tests`, `README.md`, `CHANGELOG.md`, `requirements-dev.txt` and Git's two files.
- **For Codex: this changes how a session starts.** `AGENTS.md` is no longer in the repository; it is a working file in each folder's root, ignored by Git ([DEVELOPMENT.md](../DEVELOPMENT.md#agent-instruction-files)).
  1. Your two checkouts still hold the copies their branches track, which are older than the last one (`e4a4642`, unchanged since `2002460`).
  2. **A checkout that moves to a commit after this one loses its `AGENTS.md`**, because Git deletes a file that stops being tracked. Put it back before working: `git checkout e4a4642 -- AGENTS.md CLAUDE.md`, then `git restore --staged AGENTS.md CLAUDE.md`. The Claude worktree's root holds the same two files.
  3. **Git no longer carries a change to the shared rules between us.** A change has to be copied into the other folders, and said in the handoff.
  4. The central store, its test and `scripts/export_score_catalog.py` are gone from `main` by the owner's decision, not by a review of them; `export_score_catalog.py --check` is no longer among the checks. They come back with `git checkout e4a4642 -- services tests/test_leaderboard_store.py scripts/export_score_catalog.py` (and the validator's `REMOVED` list then needs the names taken out).
- **A Windows user name out of the documents.** 41 lines gave paths under the developer's user folder by name, 23 of them written by Claude in this file and 18 in Codex's (`docs/PROGRESS.md` 10, `docs/handoffs/codex-latest.md` 4, `docs/INTEGRATION_STATUS.md` 2, `docs/reviews/2026-10-26-scarlet-integration.md` 2). They now read `%USERPROFILE%`; nothing else on those lines changed. **Not undone by this:** every older version of those files in the history still holds the name, and so does the source archive GitHub attaches to the `v1.0.0` release. Removing it there means rewriting the history and moving the tag, which is the owner's decision and was not done.
- **Links.** In Codex's documents the links to the removed store now point at its last version on GitHub (`docs/PROGRESS.md`, `docs/handoffs/codex-latest.md`, `docs/adr/0017-central-score-store.md`, `docs/API_CONTRACTS.md`, `docs/ARCHITECTURE.md`, `docs/INDEX.md`; the URL and a few words, nothing else); links to `AGENTS.md` are plain text with a pointer; two dead links in `docs/PROGRESS.md` to a file on the developer machine are plain text. `docs/DEVELOPMENT.md` has a new section, "Agent instruction files", and no longer lists the removed files; `docs/AUTOMATION.md` points at the continuation prompt's last version.
- **Validator** (`scripts/validate_project.py`): **`STATIC PASS`, for the first time without the two known failures.** New: `AGENTS.md` and `CLAUDE.md` must be untracked and in `.gitignore`; a link to either is an error even though the file is on the machine; the removed files may not come back unnoticed. Four negative controls each produced their failure.
- **Claude's copies:** the Claude worktree's root keeps both files, untracked; the claude.ai project holds them as `claude/azeroth-kart-AGENTS.md` and `claude/azeroth-kart-CLAUDE.md` for cloud sessions.
- **Checked:** the validator as above; `python -m unittest discover -s tests -p "test_*.py"` 25 OK (the two remaining files); nothing under `scripts`, `tests` or `addon` imports the removed code; `git diff --check` clean. No Lua, asset or packaged file changed, so the Lua suite was not rerun; nothing installed.
- **Left as it is, said to him:** the rest of `docs/` (the development log, handoffs, reviews, evidence), `tests/`, `scripts/` and `requirements-dev.txt`.
- **Waiting on the owner:** the push of this commit to `main`; whether the name in the history and in the release's source archive is to be dealt with; and, from earlier today, his decision on boards per ruleset and faction, which he has not taken up (he published 1.0.0 as it is).
- **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-20 Claude `claude/front-page`, the owner's clean-up of the public repository after publishing 1.0.0 (tag `v1.0.0`, `e4a4642`): the kick-off prompts, `AGENTS.md`, `CLAUDE.md` and the unconnected leaderboard store with its test and export script are out of `main` and remain at `e4a4642`; the agent files are untracked working files from now on; a Windows user name is out of 41 lines in five documents (still in the history); the validator passes without exceptions and guards the removals. No addon file changed."

## How times travel, checked in his saved file; the name shows again; the upload limit — 2026-12-20, afternoon (the owner's questions)

The owner, after pushing the front page (`main` on GitHub is `327b4c6`): **"No reason to cover the name. What curseforge description? Where's that? Highscores are only between guild mates? Can't we at least make it per ruleset? Or ruleset-alliance/horde? You say high scores travel between party/raids, so does that mean if I just solo play and suddenly join a raid, my previous scores populate their leaderboards? And the zipped addon is too big for github/releases - requirement: <35mb, file is 36."**

- **The name shows.** `docs/screenshots/party-race.png` re-cut without the cover; it equals the first copy outside the 72 × 18 pixels of the name. The cover was Claude's caution, not his instruction. The repository's text still writes no character name out.
- **A correction to Claude's own texts.** The front page and the page text said times travel between guildmates and group members "and no further", "strictly a guild bragging rights operation". That was wrong. What the code does (Codex's `ScoreSharing`, `ScoreSync`, `ScoreDiscovery`, `Highscores`; read, not changed): a client finds partners among guildmates who run the addon (the guild notice), the members of its party or raid, and race partners; with each it compares digests of all fourteen boards and the two exchange **the whole of every board that differs**, the best time of every player either has heard of, up to fifty a course, by whispers at one message a second. Only a fresh best must come from its own player; catch-up rows carry anyone's time. So times are passed on from client to client, and a board is everyone the chain of contacts has reached. It runs in the background whenever the player is in the world and out of combat and no multiplayer race or probe holds the line. `README.md` and `docs/release/DESCRIPTION.md` now say this; the shipped `README_ADDON.md` is unchanged (what it says is true as far as it goes), so the package stays as installed.
- **In the game (his saved file, read to answer him; he did not ask for the read):** [evidence](../evidence/2026-12-20-party-races-and-score-exchange.md). **A party member's solo time is on his board: the first evidence in the live client that the exchange delivers.** And **nine more party races of two on nine courses** from the night of the install, several in one room, `throttled 0` and `rejected 0` in every one; the log does not name the build.
- **For Codex, findings in your score code; nothing changed:**
  1. **The 32-partner limit stops all sharing, not just the excess.** `discover` clears admission when group members plus remembered guildmates and race partners exceed `Sync.MAX_PEERS` ("Sharing capacity reached (32-peer test limit)"). A forty-player raid, or a twenty-five-player raid with ten guildmates online, shares nothing. Proposal: admit thirty-two (partners that have answered first) and rotate the rest.
  2. **A time carries no ruleset and no faction.** WoW Forever has rulesets in place of realms (Normal, PvP, Roleplay, Roleplay PvP, Hardcore later); groups are same-ruleset and same-faction, battlegrounds mix rulesets ([Blizzard](http://worldofwarcraft.blizzard.com/en-us/news/24302070)). The saved boards are per account, so a player's characters on the other faction or another ruleset carry the whole board across, and two players with the same name on two rulesets are one row. Boards will blend across both lines over time.
  3. **The client names both.** The ruleset: `C_GameRules.IsGameRuleActive(Enum.GameRule.PvPRuleset)`, `.RPRuleset`, `.HardcoreRuleset`, as EverAuras in his AddOns folder reads it (seen in its source, not run by us); the faction: `UnitFactionGroup`.
  4. **Nothing reaches a whole ruleset.** Custom channels refuse addon messages on these realms (LayerSwap's source records the refusal; Codex's channel broadcast failed in October). In the 25 addons of his AddOns folder no call names SAY or YELL as the route of an addon message: the routes written out are WHISPER, GUILD, PARTY, RAID and INSTANCE_CHAT. Whether the realm accepts SAY or YELL for addon messages is not known; `/azkart check` does not try them.
- **Proposed to him, NOT built:** a ruleset and a faction on every time, boards shown per ruleset with the faction marked, and the partner limit lifted as in 1. It needs a new exchange version (old and new clients would not trade boards), which is the reason to settle it before the release is published. It makes boards tidy and comparable; it does not by itself reach players the chain of contacts does not.
- **The upload limit he met is not GitHub's limit for release files.** His draft's "Attach binaries" box says "smaller than 2GB" (read off the page), and GitHub documents 2 GiB a release file; the notes box above it takes attachments with a limit of its own (25 MB by GitHub's documentation), and is the likely source. He was told where the ZIP goes. **A smaller ZIP was measured, not made:** a stronger deflate (Zopfli) saves 2.5 to 2.9 %, to 36.85 MB, which is still 35.1 MiB; clearing the colour of fully transparent texels in the kart sheets saves 2.4 MB at a two-texel margin and 0.7 MB at eight, but changes pictures he has tested, so it waits for his word.
- **Corrected:** the install of the 1.0.0 package was at 00:04 UTC, 01:04 CET; the evidence note of this morning had the UTC hour as CET.
- **Checked:** `validate_project.py` with only the two known `docs/PROGRESS.md` link failures; `git diff --check` clean; the new picture compared with the first copy pixel by pixel. No Lua, asset or packaged file changed; nothing installed.
- **Waiting on the owner:** his choice on the ruleset and faction boards and whether before publishing; the ZIP into the draft release and Publish; a push of this branch to `main` (`git push origin claude/front-page:main`); CurseForge.
- **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-20 Claude `claude/front-page`, the owner's questions: the Party Race screenshot uncovered at his word; the front page corrected (times are passed on from client to client, not only between guildmates and group members); from his saved file, the first evidence in the client that the score exchange delivers, and nine more party races of two on nine courses; recorded and not changed: sharing stops above 32 possible partners, and times carry no ruleset or faction (the client can name both). A ruleset and faction board is proposed and waits for his decision. No addon file changed."

## 1.0.0 on `main`, one branch on GitHub, a livelier front page with the owner's screenshots — 2026-12-20 (the owner's instructions)

The owner, with seven screenshots from the live client: **"branch pushed. Write a more fun front page to github. Yes, merge branch, and clean up the branching (remove all if unnecessary?). The compression worked good. I just pasted some screenshots here to use for github and curseforge, and marketing"**.

- **Merged into `main`, at his instruction.** He pushed `claude/party-race` (`5f75ab0`). In the app's browser, where he is signed in to GitHub, Claude opened [pull request 1](https://github.com/PhilForever/AzerothKart/pull/1) and merged it with a merge commit: `main` is **`edfd14c`** (parents `f923d15` and `5f75ab0`; the same tree as `5f75ab0`). This was his one-time decision for this line; "no merges into `main` without his word" stands for what follows. **For Codex: this line went to `main` without your review**, by his decision to publish. The review asked of you on 2026-12-05 is still wanted, now of what is on `main`.
- **GitHub has one branch, `main`.** Checked before anything was removed: each of the 24 other branches there was an ancestor of `5f75ab0` (in the worktree after a fetch; GitHub's own count agreed, every one "0 ahead" of `main`). Deleted in the browser, with the commit each pointed to: `claude/` `drive-fixes fb8b296`, `immersive-gates ef0bb58`, `ironforge-polish 2e75a3d`, `kart-stat-bars e122120`, `menu-launch e54c37f`, `orgrimmar 72b362f`, `party-race 5f75ab0`, `podracer-arrows-outline 0afeedf`, `scarlet-armory 559cc4f`, `scarlet-cathedral ea4425d`, `scarlet-fixes 8889aa4`, `scarlet-graveyard 1bc3ac8`, `scarlet-library 8b09309`, `thunder-bluff a7aeb66`, `track-ui 812d132`, `ui-flow 1b2d3d5`, `undercity-river e83c889`; `codex/` `github-safety 192c6de`, `ice-drift-gates bf42367`, `ironforge-narrows bc93753`, `podracer-score-review 2ae3f7a`, `scarlet-integration 4d725a3`, `scarlet-stats-review caab661`, `ui-backend-integration c59a607`. Every one of these commits is in `main`'s history; a name comes back with `git push origin <commit>:refs/heads/<name>`.
- **In the owner's local repository** (from the Linux shell on his machine): the remote-tracking names of those branches pruned (`git fetch --prune origin`); local `main` fast-forwarded to `edfd14c` (it was checked out nowhere); the Claude worktree moved to a new branch **`claude/front-page`** from `main` (same tree, no file changed); Claude's 31 old local names removed with `git branch -d`, which agreed each was merged: `claude/` `alterac-valley ee4ac0c`, `arathi-basin 3b85407`, `arathi-v2 445c322`, `capital-cup de2fa5f`, `darnassus-undercity 9143949`, `drive-fixes fb8b296`, `gryphon-wings e3c82ad`, `immersive-gates ef0bb58`, `ironforge-design 9461f9c`, `ironforge-polish 2e75a3d`, `kart-roster-wc3 8cc2031`, `kart-stat-bars e122120`, `menu-launch e54c37f`, `orgrimmar 72b362f`, `party-race 5f75ab0`, `podracer-arrows-outline 0afeedf`, `race-screens 8511d8c`, `scarlet-armory 559cc4f`, `scarlet-cathedral ea4425d`, `scarlet-fixes 8889aa4`, `scarlet-graveyard 1bc3ac8`, `scarlet-library 8b09309`, `scarlet-v3 a4fe2d5`, `thunder-bluff a7aeb66`, `track-ui b0b1f2e`, `ui-flow 1b2d3d5`, `undercity-river e83c889`, `warsong-layout 79792cd`, `warsong-plan 1d776cb`, `warsong-v2 0794343`, `warsong-v3 5cee515`. All are ancestors of `main`. The whole list of names and commits as it was is also in `local-artifacts/branch-cleanup/refs-before-20261220.txt` (ignored by Git).
- **For Codex: not touched.** Your 67 local `codex/*` names (all of them ancestors of `main` too), the canonical checkout on `codex/handoff-contracts` and the review checkout on `codex/buffered-race-motion`, and the three `bundle/*` remote names. Only your seven names on GitHub are gone, as listed above. `git status` in a checkout whose branch followed one of them will say its upstream is gone.
- **Git on the developer machine through the Linux shell:** every command with `-c gc.auto=0 -c maintenance.auto=false`, and never `git worktree prune` or `git gc`. From that shell the Windows paths of the two linked worktrees do not exist, so git lists them as "prunable"; a prune would delete their records. An automatic gc started by a plain `git fetch` earlier on 2026-12-20 was cut off and left `gc.pid` and a lock file, removed after checking that nothing ran and that the repository was whole.
- **Front page:** `README.md` rewritten at his request for a more fun page: the same facts (tracks, karts, controls, multiplayer steps, limits, credits, the developers' section) in a livelier voice, with seven pictures. The pictures are placed with `<img>` tags (for width and centring); the validator now checks those paths as it checks Markdown links.
- **Screenshots:** [docs/screenshots](../screenshots/README.md): his seven, cropped to the game's canvas or dialog, 3.7 MB together. One other player's character name is covered by random grey blocks; no character name of his or anyone's is in them or in any text here. **They are his exception to the rule that no picture from the client is in the repository, for these seven only.** The uncropped screenshots are not in the repository.
- **In the client (the owner, on the installed 1.0.0 package):** [evidence](../evidence/2026-12-20-release-1.0.0-in-the-client.md). The package loads under its name; Stormwind's, Undercity's and Thunder Bluff's compressed backgrounds are drawn whole, and he wrote "The compression worked good."; a solo run completes and saves a best time; the Party Race screen lists another client's room in the room card with its Join button. **NOT RUN there:** a party race on 1.0.0 (joining, lobby, start, results), three or more racers, a raid, score exchange, the other thirteen compressed tracks one by one.
- **Checked for this change:** `validate_project.py` with only the two known `docs/PROGRESS.md` link failures, and a negative control (a wrong `<img>` path is reported); `tests/test_release_package.py` 14 tests OK; the front page rendered locally with all seven pictures found; `git diff --check` clean. The Lua suite was not rerun: against `2002460`, where it passed on both machines, nothing under `addon/` or `tests/` differs, and under `scripts/` only the validator.
- **Nothing was installed.** The live client still holds the 1.0.0 package of `2002460` with the 17 older, unused files beside it (16 uncompressed track backgrounds, 235 MB, and one kart picture); removing them waits for his word.
- **Waiting on the owner:** (1) one push that puts this branch on `main` as a fast-forward, `git push origin claude/front-page:main` from the Claude worktree; pushing stays his. (2) The release: a **draft** "Azeroth Kart 1.0.0" is saved on GitHub (tag `v1.0.0`, created from `main` when published; the players' release notes and the install steps as its text); the browser Claude works in cannot attach files, so he attaches `Claude outputs/AzerothKart-1.0.0.zip` and publishes. Until then the front page's Releases link shows nothing to download. (3) CurseForge: the page text, the release notes and the screenshots are ready; the upload is his.
- **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-20 Claude `claude/front-page`, the owner's instructions after pushing: `claude/party-race` merged into `main` on GitHub by pull request 1 (`edfd14c`); the 24 other branches there removed, each checked to be contained in it; a livelier front page with seven of his screenshots from the live client (cropped, one name covered, his exception to the no-client-pictures rule); the 1.0.0 package loads in the client and its compressed pictures look right to him; a party race on 1.0.0, three or more racers and the other thirteen compressed tracks are NOT RUN there. No change to the addon. A draft release waits for him to attach the ZIP and publish."

## Version 1.0.0: the name, a release package with compressed track pictures, the players' texts — 2026-12-20 (the owner's instructions)

The owner, answering what publishing needed from him: **"1. Name: Azeroth Kart. Multiplayer is no longer experimental. No beta. 2. No need to judge the legal side. Leave it alone. 3. Suggest an efficient method to compress the images, I can do it with an online tool if you like, unless you want to give it a shot, as long as no visible quality is lost. 4. Write a description, changelog and player readme, I'll provide screenshots. 5. Gonna be on GitHub and Curseforge. You can start by fixing github for now, you're logged into it in-browser. 6. Yes copy the build into my folder and make a zip."**

- **Name and version:** "Azeroth Kart" 1.0.0 in both TOCs and `AK.version`; no "experimental", "soon", "prototype" or "beta" on a shipped feature (the duel screen's badge and the duel's status lines; see [API_CONTRACTS](../API_CONTRACTS.md)). **A correction to what Claude told the owner on 2026-12-19:** the home button did not read "Multiplayer (experimental)" in his build; with party races wired it already read "Multiplayer". The tag showed only in a test's fixture without the party bridge.
- **Release package:** `scripts/build_release.py` (it replaces the twelve-line development ZIP helper) and `scripts/blp.py`. 16 of the 17 track backgrounds become BLP2 files with DXT1 colour and are renamed in the package's copy of `Courses.lua`; the rest is byte-identical. **337 MB → 132 MB installed, ZIP 126 MB → 38 MB.** The record of how this was judged is in [RELEASE.md](../RELEASE.md#release-100-the-owners-decision-2026-12-20). In short: the client reads only TGA and BLP; what the client itself and the large addons beside this one ship is BLP2 with DXT colour (read from the owner's `_forever_` folder: 2,957 addon BLP files, 637 of them opaque DXT1, and sixty of the client's own, headers only); the encoder is within 0.2 dB of ImageMagick's cluster fit on five backgrounds (31 to 41 dB over the sixteen); at four times magnification Claude could not tell the busy paintings apart except for a slight softening of figures a few pixels across; on Mirage Raceway's flat sand the loss was plainly visible on barrels, flags and hazard stripes, so **that picture stays uncompressed**. Karts, outlines, menus, effects and previews are untouched (they were about 15% of the ZIP and are what a player looks at closely).
- **Texts:** `addon/AzerothKart/README_ADDON.md` is the players' readme; [release/DESCRIPTION.md](../release/DESCRIPTION.md) the page text; [release/CHANGELOG.md](../release/CHANGELOG.md) the players' release notes; the repository's `README.md` is the players' page, and what it held is [DEVELOPMENT.md](../DEVELOPMENT.md) with its links re-based and nothing else changed.
- **The art's redistribution status was not reviewed**, at his instruction, and is as the ledger states it.
- **For Codex, shared and your files touched:** `UI.lua` (four strings), `Core.lua` (the version), `scripts/build_release.py` (rewritten), `scripts/validate_project.py` (name and version; new required paths), `README.md` (moved to `docs/DEVELOPMENT.md`, a new players' page in its place), `AGENTS.md` (the reading list names `docs/DEVELOPMENT.md`), `.gitignore` (`/release/` at the root only: the old pattern also hid `docs/release/`), `requirements-dev.txt` (a comment), `docs/RELEASE.md` (a section on top; your checklist below it is untouched and unticked).
- **Checked offline (cloud):** all 61 Lua 5.1 modules PASS (1 min 57 s); Lua 5.4 focused set PASS; `preview_ui.py --check` 0 layout faults; `tests/test_release_package.py` 14 tests OK; `tests/test_circuit_boundary.py` OK; `validate_project.py` with only the two known `docs/PROGRESS.md` link failures; `git diff --check` clean; `build_release.py` built the package, re-decoded its sixteen pictures with its own decoder and with Pillow's, and read its ZIP back.
- **Checked offline on the developer machine at `2002460`** (the Claude worktree, fast-forwarded by `local-artifacts/bundles/party-race-8.bundle`; clean, no lock files): all 61 Lua 5.1 modules PASS (two runs), the Lua 5.4 focused set PASS, `preview_ui.py --check --client-fonts` 0 layout faults, the 14 package tests OK (numpy 2.2.6, Pillow 12.3.0, against 2.5.3 and 13.0.0 in the cloud), the validator as above. `build_release.py` built the package there from the cloud's encoded pictures (carried over in `local-artifacts/blp-cache/`, re-decoded and compared with their sources there): **every one of its 110 files has the same SHA-256 as in the cloud's build**; only the ZIP container differs (another zlib).
- **For Codex: the shared deployment target changed again (the owner: "Yes copy the build into my folder and make a zip").** `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\AzerothKart` now holds the **version 1.0.0 package** built from `2002460`: all 110 of its files verified there by SHA-256 (28 written: the 16 new `Background*.blp` and 12 changed text files; 82 already identical). The 111 files installed before (runtime `47e8bdb` and the older `GoblinDragCar.tga`) were copied to `local-artifacts/installs/20261220-000447/before/` and verified first; the record is `install.json` beside them. **Nothing was deleted, so 17 older files remain in the game folder, unused by this build:** the 16 uncompressed track backgrounds (235 MB) and `Assets/Karts/GoblinDragCar.tga`. They are deliberately left for now: restoring `before/Courses.lua` alone would put the uncompressed backgrounds back into use if the client does not show the BLP files properly. Remove them once the owner has seen the tracks (a deletion in the game folder: his word first). The beta client's folder is untouched.
- **ZIP for him and his friends:** `Claude outputs/AzerothKart-1.0.0.zip` in the Claude worktree (not tracked): 110 entries under `AzerothKart/`, 38,184,270 bytes, SHA-256 `6be59af0640a75ac…`, every entry equal to the installed package. The earlier `AzerothKart-PartyRace-47e8bdb.zip` is still beside it.
- **GitHub (he asked Claude to "start by fixing github", being signed in there in the app's browser):** the public repository `PhilForever/AzerothKart` had no description, no topics, no release and a default branch (`main`, `f923d15`) from 2026-10-20; `claude/party-race` and Codex's `codex/buffered-race-motion` under it are not there. Done in the browser: the About box (description and the topics `world-of-warcraft`, `world-of-warcraft-addon`, `world-of-warcraft-forever`, `lua`, `racing-game`). **Not done, and why:** nothing can be pushed from the cloud workspace or from the Linux shell on his computer (neither holds his GitHub credentials; a dry run asked for a user name), so the push is his, as before; `main` is an ancestor of the branch (316 commits behind), so it could be fast-forwarded, which is his decision under the rule that Claude does not merge into main; a release with the ZIP waits for both and for his look at the build in the game.
- **NOT RUN in the client:** everything in this section. Above all, whether the client loads the BLP files and how the tracks look with them: the owner's eyes on each track; Mirage Raceway is the control.
- **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-20 Claude `claude/party-race`, the owner's instructions for publishing: version 1.0.0 named 'Azeroth Kart' without prototype or experimental labels; a release packager that writes 16 track backgrounds as BLP2/DXT1 (337 MB → 132 MB installed, ZIP 126 MB → 38 MB), Mirage Raceway's kept uncompressed; players' readme, page text and release notes; the repository's front page for players, its former content in docs/DEVELOPMENT.md. Offline on cloud and developer machine: all 61 Lua 5.1 modules PASS, Lua 5.4 focused PASS, layout check 0 faults (the client's fonts on the developer machine), 14 package tests OK, the package's 110 files identical on both. Installed in the owner's live client on 2026-12-20 at his instruction (110 files verified; 17 older files left in place); ZIP `AzerothKart-1.0.0.zip`. Client NOT RUN; not pushed."

## The Party Race screen and `/azkart` — 2026-12-19 (the owner's request after the first race)

The owner, with a screenshot of the Party Race screen from the client: **"nah we'll look at that if it becomes an issue, I want to publish. look at this screenshot first, join button appears under track selection, not in the room window, and track selection is only text - make it more like singleplayer. also add kart selection here or keep it in main menu? also, i want the command to be /azkart - easier to say"**.

- **Declined by him for now:** the measurement build offered in the block below ("Next for Claude"). Not built.
- **Join is in the room window:** rooms heard in the group are listed inside the card on the right, two lines each (whose room; its track, racers, "racing now" or "full") with a **Join** button beside them. Ready, Start Race and Leave show only in a room.
- **The track and the kart as single player shows them:** two tiles on the left (picture, name, a line of detail, "Change Track" / "Change Kart"). The track tile opens the **Choose a Track** screen as the party's chooser (**Use This Track**; a pick loads nothing, Back changes nothing; the lobby's host and the results' host use the same way). The kart tile opens the garage and comes back (**Done**). His question "add kart selection here or keep it in main menu?" is answered with both: the same garage, one click from the party screen, and the main menu's Garage as before. This was Claude's choice to build; he can have the tile removed.
- **`/azkart`** is the command; `/akart` and `/azerothkart` are kept as other names for it (Claude's choice, so existing notes and his friends' habits keep working; say so if only `/azkart` should exist).
- **For Codex, in your files:** `UI.SelectKart` now asks the room first in group mode and returns `false, "room"` on its refusal (before, the picture changed and the refusal was ignored, so a racer could see a kart the others did not); `Core.lua` gains `SLASH_AZEROTHKART3`; the command's name changed inside printed lines of `TransportProbe.lua`, `GroupProbe.lua`, `ScoreChannelProbe.lua`, `UI.lua` and `GroupRace.lua` (text only). Details: [API_CONTRACTS](../API_CONTRACTS.md). **No message changed**: this build and `47e8bdb` race together.
- **Budget:** 133 / 240 / 283 → **134 / 247 / 295** (two tiles for one button, seven textures, six labels; two lines for each of three listed rooms).
- **Checked offline (cloud):** all 61 Lua 5.1 modules PASS (1 min 47 s); Lua 5.4 focused set (ghost throttle telemetry room_protocol room party_race group_race net_check ui menu) PASS; `preview_ui.py --check` 0 layout faults, now with the host's lobby and both choosers on every track; `validate_project.py` with only the two known `docs/PROGRESS.md` link failures; `git diff --check` clean.
- **Checked offline on the developer machine at `d0e5c06`** (the Claude worktree, fast-forwarded from `0ad4c10` by `local-artifacts/bundles/party-race-6.bundle`; clean, no lock files): all 61 Lua 5.1 modules PASS (in two runs, 63 s and 88 s); the same Lua 5.4 focused set PASS (52 s); `preview_ui.py --check --client-fonts` **0 layout faults with the client's own fonts**; the validator as above. The six changed screens drawn with the client's fonts were sent to the owner in chat and kept only under the ignored `local-artifacts/review/party-2026-12-19/` (no client font or render with it is in the repository).
- **NOT RUN in the client, not installed.** The live client and the friends' ZIP still hold `47e8bdb`. Installing waits for the owner's word (the instruction of 2026-12-12 was for that build).
- **Publishing ("I want to publish") is the next task, and has decisions only he can make:** the name and version shown (the TOC title is "Azeroth Kart [Dev Prototype]", version 0.0.1; the home button says "Multiplayer (experimental)"); the art-rights review ADR 0009 leaves open for the Warcraft III-derived art; the download's size (321 MB installed, about 122 MB zipped: 60 uncompressed TGA); the shipped `README_ADDON.md` (a developer text); where to publish. Codex's review of this branch is also still open.
- **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-19 Claude `claude/party-race`, owner's request after the first party race: the Party Race screen lists rooms in the room window with their Join buttons and shows the track and the kart as tiles that open the single-player track and kart screens; a kart chosen in a room goes to the room first; the command is `/azkart` (`/akart` and `/azerothkart` kept). No wire change. Offline on cloud and developer machine: all 61 Lua 5.1 modules PASS, Lua 5.4 focused PASS, layout check 0 faults (the client's fonts on the developer machine). Budget 134/247/295. Client NOT RUN; not installed; not pushed."

## First race in the client — 2026-12-19 (the owner and one friend)

- One race of two over the party channel on Mirage Raceway, runtime `47e8bdb`: [evidence](../evidence/2026-12-19-first-party-race.md), from the host's `groupLog` and his words ("done, looked good tbh"). Start to GO 4.00 s, GO 2 ms late on the host; 1,825 ticks in 30.43 s of clock; **108 reports sent, 0 throttled**; 103 received from the friend, 0 rejected; fastest round trip 83 ms. The old score channel is gone from that character's chat settings.
- **RUN in the client now:** loading, `/akart check`, a two-player room, start, race and close over PARTY. **NOT RUN:** three or more racers, RAID in a race, any other course, leaving mid-race, a second round, the friend's side, score exchange.
- **Next for Claude (not built; the owner declined it the same day: "we'll look at that if it becomes an issue"):** record in `groupLog`, per racer and run, how far the drawn kart was moved at each report and how many reports came late, plus each client's view of the results and the delay's median, so the five-player test yields numbers and not only an impression. No wire change, so clients on `47e8bdb` could race with it.
- No constant changed; no new build installed.

## First live result — 2026-12-19 (`/akart check`, run by the owner)

- He could not see the addon after the install: it was unticked for the character he was on (that character's `AddOns.txt` said `AzerothKart: disabled`; it is off on three of his six characters). The files were in the right folder. He enabled it.
- **The build loaded in the live client** (build 71542, interface 16001) and `/akart check` ran to its end. Claude read `netCheck` from his saved file: [evidence](../evidence/2026-12-19-live-net-check.md). Ten messages per prefix at once, about one a second (1.06 measured), a second prefix accepted while the first was spent, the raid and the guild channel accepted and echoed (241 and 240 ms), whispers to himself back in 58 to 233 ms (median 153), all 21 accepted messages echoed, sender names equal to the client's own.
- **No constant changed and no new build**: the addon's allowance (8 at once, 0.9 a second per prefix) is under the measured limits. The installed runtime stays `47e8bdb`; his friends' ZIP is unchanged.
- **Still NOT RUN:** a room, a start, a race, delivery to another client, the party channel, the look of the karts, score exchange.
- For Codex: this is the first client evidence that each prefix has its own allowance on the live realm and that RAID and GUILD carry logged addon messages there. It is one client and one run.

## Installed in the live client — 2026-12-12 (the owner's instruction)

The owner, on the question whether to install or make a ZIP: **"Copy it into my forever addon after and make a zip for my friends yeah"**.

- **For Codex: the shared deployment target changed.** `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\AzerothKart` now holds this branch's runtime `47e8bdb`, which you have not reviewed or integrated. The beta client's folder (`_classic_beta_`) is untouched and still holds your `a82ba70`.
- **How** (the rules of `scripts/install_local.ps1`, run from the Linux shell on the developer machine: backup, overwrite in place, verify, no deletion): the 110 tracked files of `addon/AzerothKart` at `47e8bdb`, byte-identical to the commit; the 92 files installed before (newest 2026-10-27) copied to `local-artifacts/installs/20261212-104655/before/` and verified file by file; 40 files written (19 new, 21 changed), 70 already identical; **all 110 verified by SHA-256 in the game folder**; both TOCs list 47 files, none missing. One older file not in this build was left in place, as the script's rule is: `Assets/Karts/GoblinDragCar.tga` (unreferenced). Record: `local-artifacts/installs/20261212-104655/install.json` (status Verified).
- **ZIP for his friends:** `Claude outputs/AzerothKart-PartyRace-47e8bdb.zip` in the Claude worktree (not tracked): 110 entries under a top-level `AzerothKart/` folder, 127,514,818 bytes, SHA-256 `5fbfcf5086f007b2…` (whole value in the record), every entry read back and verified against the commit.
- **Still NOT RUN in the client.** The copy says nothing about how the build behaves. The update adds eight files, so the game needs a full restart, not a reload. The first step is still `/akart check`, then the [first live test](../PARTY_RACE.md#first-live-test).
- **To go back:** copy `local-artifacts/installs/20261212-104655/before/` over the game folder (the 19 files this build added would then be unreferenced leftovers).
- Not pushed, not merged.

**Base:** Codex's installed line `codex/buffered-race-motion` `fc7168d` (runtime `a82ba70`, the multiplayer throttle recovery). **Branch:** `claude/party-race`, no merge commit:

- `d3be0e8`: `Throttle.lua`, `Telemetry.lua` (a sender's own allowance per prefix; the 36-character report);
- `1c96345`, `44e15e5`: `Ghost.lua` (another racer between its reports; slides along walls, glides across floors);
- `b9c4b2d`: `RoomProtocol.lua`, `Room.lua`, `PartyRace.lua`;
- `307b177`: `GroupRace.lua` and its wiring in `Core.lua`, `UI.lua`, `Menu.lua`, both TOCs;
- `128846f`: `ScoreSharing.lua` (no chat channel; guild and group discovery);
- `cdf97ef`: `NetCheck.lua` (`/akart check`);
- `a10ab38`, `a94e4ef`, `91ee1d4`, `d461520`, `7c4c343`: identity under differing channel names, the party screens in the layout review, test follow-ups, Lua 5.4, a made-up sample player in the review sheets;
- `0e7b292`: the docs ([PARTY_RACE.md](../PARTY_RACE.md), [ADR 0024](../adr/0024-party-races-over-the-group-channel.md), the [contract section](../API_CONTRACTS.md#proposed-party-races-for-up-to-eight-score-partners-without-a-channel-claude-claudeparty-race-2026-12-05-for-codex), the [test plan](../TEST_PLAN.md#current-party-race-slice-proposed-claudeparty-race-2026-12-05), changelog, index, README, decisions);
- this handoff.

**As of 2026-12-05 nothing was installed (see the block above for 2026-12-12); nothing is pushed or merged, and nothing has been run in the WoW Forever client.** The developer machine's Claude worktree is on `claude/party-race` at `0e7b292` (from `local-artifacts/bundles/party-race-1.bundle`), clean apart from its untracked `Claude outputs/`; the two later commits follow as `party-race-2.bundle`. The installed addon folders were not touched: the beta client's (`_classic_beta_`) holds Codex's `a82ba70` build (newest file 2026-10-29), the live client's (`_forever_`) an older one (newest file 2026-10-27).

## Owner instructions

2026-12-05: **"Been awhile since we worked on Azeroth Kart. We haven't even published the addon, which is fine. WoW: Forever has been live for a month now. I really want multiplayer to work, with at least 5 people. And global or regional high scores for singleplayer. Tasks: 1. Look for any way to get Multiplayer running smoothly. 2. Make sure high scores/leaderboard works as intended. 3. Look for any painpoints or weaknesses in the addon, and report back to me, anything we can improve? Inspect other popular addons and see what they do perhaps? I know we have separated work between GPT and Claude here, but for now, do what you must."**

Taken without asking, **to be confirmed by him:**

1. **Multiplayer for three to eight needs a party or raid.** One message to the group reaches everyone; a whispered pair cannot grow. The two-player mode by name and code stays as "Two-player duel by name".
2. **Four addon prefixes carry one racer's reports**, so each stays inside the client's allowance (ten at once, one a second per prefix). If the realm counts differently the addon slows down by itself.
3. **Karts do not collide; each racer's time is its own client's report**; party race times are shown, not saved as solo high scores.
4. **The hidden `AzerothKartScores` chat channel is no longer joined**, and a client still in it leaves. Score partners come from a guild beacon (one message every ten minutes), the party or raid, and the racers of a room.
5. **The host starts the race for the racers that are ready**; the others watch and are in for the next. Anyone leaving, the host included, never ends the race for the rest.
6. "Do what you must" is read as leave for this task to edit Codex's files, **not** as leave to push, merge to main, install into the live client or claim client results.

## Done

- **Why the old races stopped at ten seconds:** two messages a second on one prefix against an allowance of ten plus one a second.
- **Party Race:** Multiplayer on the home screen; Open Room, Join in one click, Ready, Start; up to eight; seven other karts drawn with names; "3rd of 6"; results for everyone; Next Race on the same or another course.
- **Opponents:** each report continued with the real Physics to the viewer's own tick; corrections glide. After measuring the dungeons and Warsong on their routes (`44e15e5`): a ghost turns along a wall met at a slant, stands at one met head on, takes at most three costly wall steps per report, and glides across a change of floor. Thirteen courses, three drivers each, 150 ms of delay: 9.4 units from the kart on average (the first version: 11.9), 30 at the 95th percentile (42), no jump (twelve on Warsong).
- **Scores:** discovery without a channel; the exchange (AZKSCR2 whispers) is unchanged.
- **`/akart check`** (thirteen seconds, saved to `AzerothKartDB.netCheck`) and **`/akart party`**; `AzerothKartDB.groupLog` keeps the last 160 events.
- **Budget:** 121 frames / 233 textures / 232 font strings → **133 / 240 / 283**.

## Scope (changed)

- **New:** `Throttle.lua`, `Telemetry.lua`, `Ghost.lua`, `RoomProtocol.lua`, `Room.lua`, `PartyRace.lua`, `GroupRace.lua`, `NetCheck.lua` and a test for each (`test_throttle`, `test_telemetry`, `test_ghost`, `test_room_protocol`, `test_room`, `test_party_race`, `test_group_race`, `test_net_check`); `docs/PARTY_RACE.md`, ADR 0024, `docs/art/ui/party-race-review.png`.
- **Claude's:** `Menu.lua` (the Party Race screen, `Menu.partyPresentation`, `Menu.partyPlace`, `Menu.SetPartyBridge`, `Menu.PartyView/PartyNext/PartyLeave/OnPartyClosed/OnPartyRound`, places "of N", results for eight, `layoutResults` taking a count); `UI.lua` visual parts (`drawRacer`, `renderRacers`, the pool `UI.racers`, summary rows); `tests/test_menu.lua`; `scripts/preview_ui.py`; the review sheets.
- **Codex's, changed on the owner's instruction, flagged for review:**
  - `Core.lua`: inits for `GroupRace` and `NetCheck`, `GroupRace.Enable()` and the menu bridge at `ADDON_LOADED`, event forwarding, `/akart party`, `/akart check` (19 lines);
  - `UI.lua`: `UI.Start` (refuses in group mode), `UI.Stop` (group branch: ends the run, keeps the room), `UI.OnUpdate` (advances through `AK.GroupRace.AdvanceLive` in group mode; render alpha clamped to 1), `finishLive` (results source), `UI.SelectKart` (tells the room); new `UI.PartyAction`, `pollGroup`, `leaveGroupMode`;
  - `ScoreSharing.lua`: `CHANNEL_DISCOVERY=false`, `leaveOldChannel`, `beacon`, `heardBeacon`, the discovery view's `guild`; `tests/test_score_sharing.lua`;
  - both TOCs (eight files before `Core.lua`; the Notes line); `scripts/validate_project.py`; `tests/run.lua`; `tests/test_ui.lua` (budget constants).
- Not changed: Physics, Track and every course, Race, Checkpoints, Laps, Highscores, SoloRecords, ScoreSync, ScoreDiscovery, the two-peer stack (`RaceProtocol`, `PeerSession`, `LiveProtocol`, `LiveRace`, `SessionTransport`, the clocks, the probes).

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` (all 61 modules) | PASS at `0e7b292` (1 min 53 s) | PASS at `0e7b292` (2 min 50 s) |
| `python scripts/test_lua.py --runtime lua54 --tests ghost throttle telemetry room_protocol room party_race group_race net_check ui menu` | PASS | PASS |
| `python scripts/preview_ui.py --check` | 0 layout faults (stand-in fonts), again at `7c4c343` | 0 layout faults with the client's own fonts (`--client-fonts`) |
| `python scripts/validate_project.py` | the same 2 pre-existing FAILs (`docs/PROGRESS.md`'s links to `%USERPROFILE%/.codex/...`) | the same |
| `git diff --check` | clean | not run |

`7c4c343` changes only the preview script's sample name and two pictures; the Lua suite was not rerun for it.

**NOT RUN in the client (everything):** `/akart check`; a party of two to five; a raid of up to eight; the look of seven other karts; GO agreement; guild beacon delivery; leaving the old channel. The [first live test](../PARTY_RACE.md#first-live-test) is the next step and needs the owner and at least one friend. Offline passes do not show any of it.

## For Codex

1. **Review** the [contract section](../API_CONTRACTS.md#proposed-party-races-for-up-to-eight-score-partners-without-a-channel-claude-claudeparty-race-2026-12-05-for-codex) and ADR 0024; the regions of your files listed above; the receive-side checks in `GroupRace.Message`, `PartyRace.receive` and `RoomProtocol.decode`.
2. **Who owns the new network modules from here** is the owner's call; they were written to your rules (pure, injected modules, explicit time, strict codecs, no send from a receive path, one frame lease).
3. **Found while auditing, not changed:** `ScoreSharing` stops all sharing when more than 32 partners are in view (`Sync.MAX_PEERS`); a 40-player raid alone does that, and so would a large guild of addon users plus a party. Taking the 32 nearest by name hash would degrade instead of stopping. `Physics.step` costs 1.2 to 1.7 ms while a kart scrapes a wall on the city circuits (7 to 21 µs on open road; build machine, Lua 5.1): `Circuit.lua`'s clearance search. Event arguments in `Core.lua` and `SessionTransport.lua` are compared without a secret-value guard.
4. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-12-05 Claude `claude/party-race` (`d3be0e8`..`7c4c343`, on `fc7168d`), owner-directed across ownership: party races for up to eight over logged PARTY/RAID addon messages (four report prefixes and one room prefix under a self-kept allowance of 8 + 0.9/s each; 36-character full-state reports continued with Physics on each viewer; soft-state room notices; host-arranged, self-reported results; the two-peer mode unchanged), score partner discovery through a guild beacon and the group instead of the chat channel, `/akart check` and `/akart party`. Offline: all 61 Lua 5.1 modules PASS on cloud and developer machine, Lua 5.4 focused PASS on both, layout check 0 faults on both (the client's fonts on the developer machine); five- and eight-client integration tests send 869 messages in 81 s and 575 in 27 s with none refused by a mock of the documented throttle. Budget 133/240/283. Client NOT RUN; not installed; not pushed."

## Findings for the owner

The report of 2026-12-05 (a Claude doc in the Azeroth Kart project, "Azeroth Kart: multiplayer, high scores and weak spots") holds the full list. The ones that change a decision: the addon is 321 MB installed and 121 MB zipped (60 uncompressed TGA pictures); global scores need a route outside the game; the live `_forever_` install is an older build (newest file 2026-10-27); trial accounts cannot send addon messages; the title still says "[Dev Prototype]" and the version 0.0.1.

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/party-race
```

## Next

1. The owner's `/akart check` on a live realm (one client, thirteen seconds), then the first live test with a friend; read `netCheck` and `groupLog` from the saved variables afterwards.
2. Tune from what that shows (the allowance per prefix, the report rate, the ghost's settle time).
3. His decisions: installing this branch into the live client or a ZIP for friends; party times on the solo boards or not; the route for global scores; the name, version and publishing.

# Previous: Alterac's gates: dwarven pillars, the bridge's gate at its start (proposal)

Prepared 2026-10-29 at about 11:20 CET by Claude (rendering/UI/sprites owner).

**Base:** this branch's own `067a860` (the gates in the world, below; not yet integrated). **Branch:** `claude/immersive-gates`, no merge commit:

- `fb6f74e`: the dwarven post in `GateKit.tga` (`scripts/build_gate_kit.py`), Alterac's style (the dwarven post, a deep blue, `stands`), `Presentation.gatePosts(gate, post, style)`, `layoutGates` passing the style; `test_presentation`, `test_ui`;
- `62dada2`: Alterac Valley version 2 (the bridge's gate at its start): the layout, `sprint_gates`' crossing rule, the generated `Battlegrounds.lua`, `test_alterac`, Codex's pins (`test_peer_session`, `test_multiplayer_integration`) and the score catalogue;
- `1b70140`: the docs (the [gates' sheet](../art/ui/gates.md) and its picture, the kit's provenance, the contract, the test plan, the [Alterac sheet](../art/tracks/alterac-valley.md));
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/immersive-gates` at `1b70140` (from `local-artifacts/bundles/immersive-gates-4.bundle`), clean apart from its untracked `Claude outputs/`; this handoff follows as `immersive-gates-5.bundle`.

## Owner instructions

On the gates' picture's Alterac Valley panel (the bridge gate, captioned "ice torches, violet light"): **"put this gate at the start of the bridge so that the pillars have something to stand on (in the snow), and make the pillar dwarven and the line blue"**.

Taken without asking, **to be confirmed by him:**

1. **The start of the bridge** is where the karts come onto it (its east end, from Icewing Bunker). The gate is across the deck there, inside the approach's walls (x 988; the bank is at 975, the walls end at 999): the only cut at the bridge's mouth that no kart can drive round. Its posts stand on the snow either side of the mouth, a little ahead of the line (the gorge's rim runs right up to the deck's sides).
2. **Dwarven pillars and a blue line on all eight Alterac gates**, not this one alone: the caption he answered named the course's style. Horde banners on the Frostwolf half are an option (not built).
3. **The dwarven pillar** is Warcraft III Reforged's Northrend obelisk: carved stone banded in bronze with a gold crest. Warcraft III has no Stormpike or dwarven banner model; the darker Dungeon obelisk is the alternative.
4. **Two more posts moved** while reviewing all of Alterac's gates: Icewing Bunker's west post stood on the bunker's roof, Dun Baldar's south post on the finish's watchtower; both now stand on the snow beside them.

## Done

- **The bridge's gate** (Alterac **version 2**): x 800 halfway over the gorge → x 988 across the deck's mouth, 6576..6656; `routeGates[7]` 243 → 238. Walls, narrows, both grids, the other seven gates, the route, the spawn and all five pictures are byte-identical. `sprint_gates` now cuts a gate where the course first crosses its line after the gate before (the route also crosses x 988 near Iceblood Tower); the other gates come out the same.
- **The posts:** `dwarven` replaces `frost` in `GateKit.tga` (65 × 104, 50 units tall); Alterac's light is a deep blue (0.26, 0.52, 1.00). A style's `stands` names the ground of a post that the rule would put on a building or over a drop (by gate name; false keeps the rule's): Alterac's bridge (both), Icewing Bunker (west) and Dun Baldar (south). Budget unchanged (121/233/232).
- **Reviewed** both ends of all eight Alterac gates in the preview.

## Scope (changed)

- Claude's: `scripts/build_gate_kit.py`, `Assets/UI/GateKit.tga`; `Presentation.lua` (the gate block); `UI.lua` `layoutGates` (one line, within the gate functions reserved below); `tests/test_presentation.lua`, `tests/test_ui.lua` (the gate test); the Alterac section of `scripts/battleground_layouts.py`; `docs/art/ui/gates.md|png`, `docs/art/tracks/alterac-valley.md`.
- **Shared, flagged for review:** `scripts/battleground_sprint.py` (`sprint_gates`' crossing rule) and the generated `addon/AzerothKart/Battlegrounds.lua` (Alterac version 2); `tests/test_alterac.lua` (version 2, the bridge gate's place, the moved posts on open snow); Codex's `tests/test_peer_session.lua` and `tests/test_multiplayer_integration.lua` (the version pins) and the generated `services/leaderboard/catalog.json`; entries in `docs/API_CONTRACTS.md`, `docs/TEST_PLAN.md`, `docs/art/ASSET_SOURCES.md`.

No change to Physics, Checkpoints, Laps, Race, Courses, the protocols, sessions or Highscores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51 --tests <each module>` | 53 of 53 PASS | 53 of 53 PASS (three calls) |
| `python scripts/test_lua.py --runtime lua54 --tests presentation ui menu alterac` | PASS | not run |
| `python scripts/build_battlegrounds.py --wc3 WC3 --check --course alterac_valley` | PASS: `Battlegrounds.lua`; the five Alterac pictures byte-identical (`f8bc88a4…`, `e8c5cdb0…`, `4f164724…`, `07b653e5…`, `4dba294e…`) | `--geometry-only --check` PASS (48 s); the pictures not repainted there |
| `python scripts/build_gate_kit.py --wc3 WC3 --check` | PASS (`a4e6cc10…a57c`) | PASS, the same bytes, from a fresh extraction with the [sheet's command](../art/ui/gates.md#rebuilding-the-kit) |
| `python scripts/export_score_catalog.py --check` | PASS (14 boards) | PASS |
| `python scripts/preview_ui.py --check` | 0 faults | 0 faults with the client's own fonts |
| Trial merge onto Codex's installed `codex/menu-launch-review` `df73e81` (`git merge-tree`, a throwaway detached checkout, no branch made) | no conflicts; 53 of 53 Lua 5.1, Lua 5.4 focused, layout, catalogue PASS | not run |
| `git diff --check`; `python scripts/validate_project.py` | PASS; the same 2 pre-existing FAILs (`docs/PROGRESS.md`'s links to `%USERPROFILE%/.codex/...`) | not run |

**NOT RUN in the client:** the pillars' look and the blue on snow and cobbles; the bridge gate counting as the karts come onto the bridge; a version 2 race against a version 2 peer. The [gates' client check](../art/ui/gates.md#client-check-not-run) covers it.

## For Codex

1. **Alterac version 2** ([contract](../API_CONTRACTS.md#proposed-gates-in-the-world-claude-claudeimmersive-gates-2026-10-29-for-codex), last bullet): one gate's line moved, so a version 1 peer is incompatible and version 1's scores are a separate board by the existing context rule. The way and the finish are unchanged, so the times are comparable: your call whether to carry them over. Pins updated for your review; `test_race_protocol`'s wire example keeps version 1 (a codec example).
2. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-29 Claude `claude/immersive-gates` (`fb6f74e`, `62dada2`, `1b70140`): the owner's Alterac gate ask. Dun Baldar Bridge's gate moved to the bridge's mouth (Alterac version 2, x 988; everything else byte-identical, pictures included); Alterac's gates get dwarven stone posts and a deep blue light; a style's `stands` moves the posts the rule would put over the gorge or on a tower onto the snow beside them. Offline: every Lua module PASS on cloud and developer machine; the Alterac data and pictures and the kit byte-identical on both (the kit from a fresh extraction); catalogue and layout checks PASS; the trial merge onto the installed menus clean and passing. Client NOT RUN."

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/menu-launch
git push -u origin claude/immersive-gates
```

## Next

His look at the pictures; if he wants the Frostwolf half's gates Horde, a per-gate post in the style (not built). Then the gates' client check after Codex integrates.

# Previous: Gates in the world (proposal)

Prepared 2026-10-29 at about 10:30 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/menu-launch` `e54c37f` (the menus for launch, on Codex's installed `codex/alterac-integration` `fcd1273`). **Branch:** `claude/immersive-gates`, no merge commit:

- `3574216`: the gates' kit, `Assets/UI/GateKit.tga`, and `scripts/build_gate_kit.py`;
- `7e772e6`: `Presentation.lua`, `UI.lua` and `Menu.lua` (the gates and the toast) with their tests;
- `a04650e`: the docs (the [gates' sheet](../art/ui/gates.md) and its picture, the kit's provenance, the contract proposal, the test plan, the front end's status line, the validator's file list);
- this handoff, with the sheet's rebuild commands and run results.

It contains `claude/menu-launch` (its budget and tests build on the menus), so it is reviewed after it. Codex has since reviewed and installed the menus from `6098e73` as `codex/menu-launch-review` (runtime `c8a3eed`, recorded in `df73e81`); this branch merges onto that cleanly and the merged tree passes (see Tests). **Nothing of the gates is installed or pushed.** The developer machine's Claude worktree is on `claude/immersive-gates` at `a04650e` (from `local-artifacts/bundles/immersive-gates-1.bundle`; `claude/menu-launch` is unchanged at `e54c37f`), clean apart from its untracked `Claude outputs/`; this handoff follows as `immersive-gates-2.bundle`.

## Owner instructions

**"Propose some ways to make the gates more immersive than the current.. lines"**: four mockups over real race frames went to him in chat: (A) Warcraft III banners at a gate's ends with the next gate's light pools; (B) chevrons and a checkered start/finish band with goblin arrow posts; (C) a ribbon of light with runes; (D) passing feedback: a flash, a chime and a toast with the split. His answer: **"I like this, but make the banners, posts etc just a bit more outside the track, just pence fence, and make the lines more subtle, dont want players to think they need to avoid them heh"**.

Taken without asking, **to be confirmed by him:**

1. "Just pence fence" is read as **just past the fence**: a post stands 12 units (under half a kart length) past the wall its gate's end meets; on a gate's south end it also moves out by its height's lean (the camera leans heights north), so its top clears the road as well.
2. **Built:** a post at each end of every gate, chosen by course (A and B's posts); the next gate's light pools (A); the checkered lap line (B); the pass flash, ping and toast with the split (D); the line itself a faint, soft stroke. **Not built:** B's chevrons and C's rune ribbon: he asked for subtler lines, so nothing more is drawn across the road.
3. **Each course's post and light** (`Presentation.GATE_STYLES`): the Alliance's banner for Stormwind, Ironforge and Darnassus; the Horde's for Orgrimmar, Thunder Bluff and Undercity; the Scarlet Crusade's standing banners for the four sprints; the goblin racing arrow post for Mirage Raceway; braziers for Warsong Gulch and Arathi Basin; Icecrown ice torches for Alterac Valley, in violet (a pale light vanishes on the snow). Test Oval (developer fixture) keeps plain faint lines.
4. **The split** is against the last lap at the same gate; on a sprint, the last finished run on that track this session (kept in memory only). The race's finish leaves the time to the results screen.
5. **The sound** is the map's ping (`SOUNDKIT.MAP_PING`, 3175 in the pinned interface source); one play per gate.

## Done

- **The line stays exact and goes quiet:** each gate keeps its strip from wall to wall (`Track.gates` untouched); it is drawn with a soft cell (a bright middle fading to nothing across its five units). The next gate's line has its course's light at 0.6 and pulses with the existing glow; later gates are white at 0.16; a passed gate flashes at 0.95 and fades out in half a second.
- **Posts:** six Warcraft III standing models rendered by the scenery's own renderer (`wc3render`: the karts' camera, the lean, the shadow, a texel a world unit) into `GateKit.tga` (512 × 512, 1 MiB), cropped and placed like the scenery as the camera moves, cut at the canvas' edges.
- **Pools** under the next gate's two posts (additive blend when the client offers `SetBlendMode`, guarded); **the lap line's** checkered band, ten units across at half opacity.
- **The toast** at the top of the track for 1.6 seconds: the gate's name, the run's time there and the split in green (faster) or red (slower); the lap's last gate shows the lap's time.
- **A refused kit** leaves plain faint lines with no posts, pools or band, and is not retried.
- **Reviewed:** every gate of every course (75) in the preview with the kart just short of it.
- **Budget:** 121/213/230 on `claude/menu-launch` → **121 frames, 233 textures, 232 font strings** (the band, two pools, sixteen posts; the toast's plate and two labels), all created with the window; switching courses allocates nothing.

## Scope (changed)

- Claude's: `addon/AzerothKart/Presentation.lua` (the gate block, pure); `addon/AzerothKart/Menu.lua` (the race overlay's toast, `Menu.splitText`, `Menu.GATE_TOAST`, `Menu.sprintSplits`, `Menu.SOUNDS.gate`); `tests/test_presentation.lua`, `tests/test_menu.lua`; `scripts/build_gate_kit.py`; `addon/AzerothKart/Assets/UI/GateKit.tga`; `docs/art/ui/gates.md`, `gates.png`, the front end's status line.
- **`UI.lua`, Claude's visual functions (reserved on this branch):** `drawTrack` (creates `UI.gateBand`, `UI.gatePools`, `UI.gatePosts`, `UI.gateFlashes`); new locals `layoutGates`, `loadGateKit`, `placeGatePieces`, `placeCrop`, `refreshGateLooks`, `animateGates`, `setGateLook`, `gateLook`; `layoutTrack` (calls `layoutGates`), `placeTrackMarkers` (places the pieces), the visual body of `render` (`animateGates` after `placeGuide`).
- **Shared, flagged for review:** `refreshCheckpoints` in `UI.lua` (its gate colours become the looks, and it records each pass's tick in `UI.gateFlashes`; it still only reads `UI.checkpoints`, `UI.laps` and `UI.active`); `tests/test_ui.lua` (budget constants, `GATE_KIT_PIECES`, the texture-load counts, the lap fixture's colour helper made flash-aware, the new gate tests); `scripts/validate_project.py`; entries in `docs/API_CONTRACTS.md`, `docs/TEST_PLAN.md`, `docs/art/ASSET_SOURCES.md`.

No change to `Track.gates`, Checkpoints, Laps, Race, Physics, Courses, the protocols, sessions, scores or saved data.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51 --tests <each module>` | 53 of 53 PASS | 53 of 53 PASS (three calls: 2, 49 and 67 s) |
| `python scripts/test_lua.py --runtime lua54 --tests presentation ui menu` | PASS | not run |
| `python scripts/preview_ui.py --check` | PASS, 0 faults | PASS, 0 faults with the client's own fonts (6 s) |
| `python scripts/build_gate_kit.py --wc3 WC3 --check` | PASS (`3ab00ea7…04e9`) | PASS, the same bytes, from a fresh extraction of exactly the six models and their textures with the [sheet's command](../art/ui/gates.md#rebuilding-the-kit) (2 s, then 9 s) |
| `python scripts/build_kart_icons.py --check`; `build_track_thumbs.py --check` | PASS | not run (unchanged since `claude/menu-launch`, PASS there) |
| `git diff --check`; `python scripts/validate_project.py` | PASS; the same 2 pre-existing FAILs (`docs/PROGRESS.md`'s links to `%USERPROFILE%/.codex/...`) | `git diff --check e54c37f HEAD` PASS |
| Trial merge onto Codex's installed `codex/menu-launch-review` `df73e81`: `git merge-tree`, its tree checked out detached in a throwaway folder (no branch made), then every check above | no conflicts; 53 of 53 Lua 5.1 PASS, Lua 5.4 `presentation ui menu` PASS (Codex's new overflow-page regressions included), layout check 0 faults, the kit's and both menu atlases' `--check` PASS | not run |

**NOT RUN in the client:** the look of the lines, posts, pools and band; `SetBlendMode("ADD")` on the pools; the kit's loading and memory; the ping; the toast. Steps in [the client check](../art/ui/gates.md#client-check-not-run).

## For Codex

1. Review the [contract proposal](../API_CONTRACTS.md#proposed-gates-in-the-world-claude-claudeimmersive-gates-2026-10-29-for-codex) on top of your installed `codex/menu-launch-review` (the trial merge is clean and passes): presentation only, but `refreshCheckpoints`' gate colours, `test_ui`'s budget (121/233/232), its texture-load counts (the kit loads once onto every piece and strip: 27 calls) and the lap fixture's colour helper change. `UI.glowGate` keeps its guided meaning; the unguided pulse is `UI.nextGate`.
2. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-29 Claude `claude/immersive-gates` (`3574216`, `7e772e6`, `a04650e`, on `claude/menu-launch`): gates in the world after the owner asked for more than lines, with posts just past the fence and subtler lines. Each gate's line stays exact (Track.gates unchanged) as a faint soft stroke: the next gate in its course's light, pulsing; later gates faint; a passed gate flashes out. A Warcraft III post per course 12 units past each gate end (`GateKit.tga`, six models rendered with the scenery's renderer), the next gate's light pools, a checkered lap line; a toast with the gate's name, time and split, and the map's ping. Budget 121/233/232. Offline: every Lua module PASS on cloud and developer machine; the kit byte-identical on both (the developer machine from a fresh extraction); the layout check PASS with the client's fonts. Client NOT RUN."

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/menu-launch
git push -u origin claude/immersive-gates
```

## Next

The owner looks at the gates in chat (rendered with the client's fonts) and in the client; numbers to tune are in `Presentation`: `GATE_POST_OUTSET` (how far past the fence), `GATE_LINE` (the lines' opacity), `GATE_FLASH`, each course's light in `GATE_STYLES`, and each post's scale in `build_gate_kit.py`. The menus' launch set still waits on his choice; the minimap icon is parked.

# Previous: Menus for launch (proposal)

Prepared 2026-10-29 at about 01:50 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's installed `codex/alterac-integration` `fcd1273`. **Branch:** `claude/menu-launch`, no merge commit:

- `b030f28`: the kart portrait and track thumbnail atlases and their build scripts;
- `54d4fe2`: `Menu.lua` (shared track lists, kart tiles, boards, the lines under the track, copy, Credits), its tests, the layout check, the validator's file list;
- `1006082`: the docs (the [launch sheet](../art/ui/menu-launch.md) and its before/after pictures, the front-end sheet and review pictures, the asset ledger, the test plan, the contract proposal);
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/menu-launch` at `1006082` (from `local-artifacts/bundles/menu-launch-1.bundle`), clean apart from its untracked `Claude outputs/`; this handoff follows as `menu-launch-2.bundle`.

## Owner instructions

With a screenshot of the installed track screen (Alterac Valley under **Back**, Arathi Basin's copy overlapping): **"The fact that this menu issue wasn't caught is.. interesting. (see image). I think it's time you went over the menu and refined it to prepare for launch next week. Take a look at the entire menu of the game and see if you can propose some improvements. We have a lot more maps and karts ahead of us so something definitely needs to happen in that area. Also - time to implement a mini map icon for this game -- not sure what it would look like - forget about that for now I guess."**

Taken without asking, **to be confirmed by him:**

1. The proposal is built, not only drawn: the track and kart browsers (the "something needs to happen" part), Highscores on the same list, the lines under the track, How to Play's copy, a Credits page and the tagline. He picks what ships; each is a separable part of `Menu.lua`.
2. Proposed, not built: a track picker inside the lobby, **Race Again** on the main menu, **Next Track** on the results, the multiplayer instructions as numbered steps.
3. The minimap icon is parked.

## Done

- **Why it got through** ([sheet](../art/ui/menu-launch.md#what-went-wrong)): a list with no limit, no check of where things land, preview fonts 13% narrower than the client's, copy of any length.
- **Layout check:** `scripts/preview_ui.py --check` walks every screen with every track and kart and every board, measuring text at the client's widths (Friz Quadrata drawn 1.13 times its size, calibrated on his screenshot); overlaps, cut-off or hidden text, escaping controls. 19 faults on the installed build, 0 now. About five seconds; writes nothing unless asked.
- **Choose a Track:** cup tabs; a pooled list of nine rows a page (paged beyond) with thumbnails and "3 laps | 6 gates"; details with the player's best; copy within three-line blurbs and one-line facts.
- **Choose Your Kart / Garage:** fifteen pooled portrait tiles a page from `KartIcons.tga`, names in tooltips (or on the tiles when the picture cannot load).
- **Highscores:** the same tabs and list beside the board (`Menu.boardTrackId`).
- **Under the track:** the lap and gate lines only with developer info; the staged grid keeps its instruction line.
- **How to Play / Credits:** current rules (sprints, deep snow, paved cities, ice, saved highscores); every kart's model credit, the tracks' art and the Blizzard notice on a Credits page.
- **Budget:** 93/99/151 → 121/213/230, now independent of the number of tracks, cups and karts.

## Scope (changed)

- Claude's: `addon/AzerothKart/Menu.lua`; `tests/test_menu.lua`; `scripts/build_kart_icons.py`, `scripts/build_track_thumbs.py`; `addon/AzerothKart/Assets/UI/KartIcons.tga`, `TrackThumbs.tga`; `docs/art/ui/` (the launch sheet and pictures, the front-end sheet, the review pictures).
- **Shared, flagged for review:** `tests/test_ui.lua` (the menu budget constants, the Test Oval check now over every cup's list, a printed budget); `scripts/preview_ui.py` (the check; `--check` no longer writes the review pictures); `scripts/validate_project.py` (the new files); entries in `docs/API_CONTRACTS.md`, `docs/TEST_PLAN.md` and `docs/art/ASSET_SOURCES.md`.

No change to `UI.lua`, Physics, Courses, Race, the protocols, sessions, scores or saved data.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51 --tests <each module>` | 53 of 53 PASS | 53 of 53 PASS |
| `python scripts/test_lua.py --runtime lua54 --tests menu ui` | PASS | not run |
| `python scripts/preview_ui.py --check` | PASS, 0 faults (stand-in fonts and the client's); the installed build: 19 | PASS, 0 faults with the client's own fonts (5 s) |
| `python scripts/build_kart_icons.py --check`; `python scripts/build_track_thumbs.py --check` | PASS (`60cc8514…`, `7bc16068…`) | PASS, the same bytes |
| `git diff --check`; `python scripts/validate_project.py` | PASS; the same 2 pre-existing FAILs (`docs/PROGRESS.md`'s links to `%USERPROFILE%/.codex/...`) | not run |

**NOT RUN in the client:** every screen's look, the tooltips (`GameTooltip`, guarded), the two new pictures' loading and memory. Steps in [the client check](../art/ui/menu-launch.md#client-check-not-run).

## For Codex

1. Review the [contract proposal](../API_CONTRACTS.md#proposed-menus-for-launch-claude-claudemenu-launch-2026-10-29-for-codex): presentation only, but `test_ui`'s budget constants (121/213/230) and its Test Oval check change, and `Menu.highscoreTrackIndex` and the per-item button tables are gone (no runtime code used them).
2. **The lobby's track choice** still steps with `Courses.next`. A picker inside the lobby is proposed; it must stay inside the multiplayer screen because `Menu.Show` leaves the session when the lobby opens another screen. Your call if you would rather change that.
3. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-29 Claude `claude/menu-launch` (`b030f28`, `54d4fe2`, `1006082`): menus for launch after the owner found Alterac Valley's track button under Back. The track screen and Highscores share pooled track lists (cup tabs, nine rows a page with thumbnails, laps and gates); the kart screen pooled portrait tiles; the lap and gate lines under the track only with developer info; How to Play rewritten with a Credits page; `scripts/preview_ui.py --check` measures every screen at the client's text widths (19 faults on the installed build, 0 now). Budget 121/213/230, independent of the catalogue. Offline: every Lua module PASS on cloud and developer machine; both atlases byte-identical; the layout check PASS with the client's fonts. Client NOT RUN."

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/menu-launch
```

## Next

The owner picks the launch set from [the sheet](../art/ui/menu-launch.md) and its before/after pictures; Codex reviews and integrates; then the client check. Then whichever of the lobby picker, Race Again, Next Track and the multiplayer steps he wants, and the minimap icon when he is ready.

**Gates (proposed in chat 2026-10-29, nothing built):** the owner asked for gates more immersive than the lines. Mockups over real race frames offered: (A) Warcraft III banner standards at a gate's ends, per faction or cup, painted into the scenery, the next gate's light pools lit; (B) painted chevrons pointing the way and a checkered start/finish band with goblin arrow posts; (C) arcane gates: a ribbon of light with flowing runes and two rune circles, in each cup's colour (frost, holy gold, fel green), only the next gate lit; (D) passing feedback: a flash and burst, a chime and a toast with the gate's name and the split against the last lap. Recommended for launch: C and D on every course plus B's checkered finish; A as a later art pass, cup by cup. Gate positions and rules stay Codex's and unchanged; the current line stays as the fallback and with developer info. Awaiting his choice.

# Previous: Alterac Valley, coming soon

Prepared 2026-10-29 at about 00:10 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/arathi-open-grass` `429e6d1` (Arathi version 3's open grass, installed). **Branch:** `claude/alterac-valley`, no merge commit:

- `aac43f4`: Circuit's open course (`open`, `laps`) and its `test_circuit` coverage (shared: for review);
- `0fe5bed`: the survey (`scripts/alterac_valley_survey.json`);
- `88a036f`: the generator, the course's data, its four pictures and preview, the review pictures and sources list;
- `83e7569`: the tiled scenery (Presentation, UI), the catalogue entry (coming soon), menu copy and tests;
- `d33f2f8`: the docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/alterac-valley` at `d33f2f8` (fetched from `local-artifacts/bundles/alterac-valley-1.bundle.part0` and `.part1`, joined in the session's scratch: one bundle is over the 30 MB transfer limit), clean apart from its untracked `Claude outputs/`; this handoff follows as `alterac-valley-2.bundle`.

## Owner instructions

With Arathi Basin settled: **"Happy with Arathi Basin. Let's get started on Alterac Valley. This is going to be a long sprint. Starting on the horde side - no fences - but allow for driving and drifting a few kart lengths outside the road - after that, our regular speed reduction like grass - and introduce (get help from codex) a new slide mechanic/physics when the karts touch ice in the middle of the map, handling/turning gets way worse on that patch of ice (field of strife)"**, with the valley's map and a green line from Frostwolf up the road through the Field of Strife to Dun Baldar.

Taken without asking, **to be confirmed by him:**

1. **The grid** on the road below Frostwolf Village (1680, 761) facing north, where his line starts; **the finish** across the road before Dun Baldar's gate (x 430).
2. **"A few kart lengths":** three (93 units) beyond the road's edge: full grip 145 from the road's middle.
3. **Off the street:** open snow at Physics' grass speed out to the valley's natural walls: ground steeper than 1.35 yards per yard (where the picture's cliffs are more than half rock), buildings, rocks, tents and tree trunks. The road runs between steep sides much of the way (about two points in five are open a kart length past the grip's edge); the villages and the Field of Strife open wide.
4. **The ice** is the Field of Strife's middle only (the road across it included); the valley's other frozen ponds are snow underfoot.
5. **No guiding arrow** (he keeps it for Warsong Gulch); the bridge's parapets are the only walls drawn.

## Done

- **Survey** (`0fe5bed`): map PVPZone01 at three units to the yard, origin (17014, 18633) yards: 2048 × 7168 units; 19 ground textures, heights (1.5-yard steps from −75) and water every four units; 3,316 placements. Numbers only.
- **Circuit's open course** (`aac43f4`, shared): optional `open` (no closing segment; narrows name segments 1 to n − 1) and `laps` (1 to 9, copied to the track as `Dungeon`'s). Closed circuits unchanged.
- **The course** (`88a036f`): 516 centerline points, 8,232 units, straight across Dun Baldar's bridge (narrows, reach 42, with 24-unit approaches); eight gates (*Frostwolf Village*, *Tower Point*, *Iceblood Tower*, *Field of Strife*, *Stonehearth Outpost*, *Icewing Bunker*, *Dun Baldar Bridge*, *Dun Baldar*), each a straight cut across the open ground near its place, wall to wall, checked by flooding the passability grid with it shut; `route` (256 points) and `routeGates`; inert `elevation` (0 to 207 units).
- **The grids** (`battleground_sprint.py`, new): `grassMap` (8-unit cells, 256 × 896: 81,959 open; 71,285 steep; 1,120 plans and trunks in the way; the street's grip always open but under a building; the bridge's sides shut to 185) and `iceMap` (7,593 cells: the survey's trampled-dirt texture within the Field of Strife's box, evened four times, filled, grown 40 units). The scenery kept is the same list for the grids and the picture (`sprint_props`): 24 of the survey's pieces left out, drawn over the street.
- **The pictures** (`battleground_paint.build_sprint`): the valley's own ground, relief, cliffs and frozen water; the street in its tiles' plain variations (`Tileset.whole`'s new optional `variations`, other courses byte-identical); the ice glassy, its edge evened and ragged, the road through it as a frosted band; Dun Baldar's bridge along the karts' lane with parapets, posts, wing walls out to where its sides stop being shut, the gorge darkened by its depth below the deck and the bridge's shadow; Warcraft III buildings for the bases and the battle, and the survey's scenery (Northrend pines on their replaceable texture **34**: 31 left them undrawn). Four tiles `Background1-4.tga` (2048 × 2048 three times, 2048 × 1024) and `Preview.tga` (the Field of Strife, 512 × 512).
- **Tiled scenery** (`83e7569`): `Courses` `tiles`; `Presentation.tileCrop`; UI's three pooled background textures, `loadTiles` / `layoutTiles` / `placeTiles`, and the refusals in `SelectTrack` and `Start` mirroring the roofs'. Budget 93 / 99 / 151.
- **Catalogue and menu:** `alterac_valley` coming soon in the Battlegrounds Cup; its copy and preview cell.

## Scope (changed)

- Claude's: the Alterac Valley sections of `scripts/battleground_layouts.py`; `scripts/battleground_sprint.py` (new); `scripts/battleground_paint.py` (the sprint painter; `_tile`'s variations; the sources list's header for tiles); `scripts/build_battlegrounds.py` (a sprint's geometry, validation and Lua); `scripts/city_paint.py` (`Tileset.whole`'s optional variations; `Street` on an open line, from the earlier session's work); generated `Battlegrounds.lua` (Alterac's entry) and `Assets/Tracks/AlteracValley/`; `docs/art/tracks/alterac_valley-{overview.png,review.png,sources.txt}` and the sheet; `Presentation.tileCrop`; UI's tile pool and its rendering functions; `Menu.lua` (Alterac's copy and cell); `tests/test_alterac.lua` (new), `tests/test_presentation.lua`, the UI and menu tests' Alterac blocks and budgets.
- **Shared, flagged for review:** `addon/AzerothKart/Circuit.lua` and `tests/test_circuit.lua` (the open course); `addon/AzerothKart/Courses.lua` (the entry and its `tiles`); `UI.SelectTrack`'s and `UI.Start`'s tile checks (Codex's transaction, mirroring the roofs'); `tests/run.lua` (`test_alterac` added); `tests/test_warsong.lua` (one course coming soon: a count only).

No change to Physics, Checkpoints, Laps, Race, protocols, sessions or scores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | PASS: `Battlegrounds.lua`; Alterac `Background1` `f8bc88a4…`, `Background2` `e8c5cdb0…`, `Background3` `4f164724…`, `Background4` `07b653e5…`, `Preview` `4dba294e…`; Warsong's and Arathi's pictures (`a0c0b579…`, `27f6c8bc…`) unchanged | `--geometry-only --check` PASS (53 s); the five Alterac pictures PASS byte-identical from its own Warcraft III extraction, painted in four staged calls (each call is limited to 180 s and kills what it starts) with `build_sprint`'s functions in its order: geometry 95 s, ground 122 s, cliffs 124 s, course 73 s |
| `python scripts/build_city_tracks.py --wc3 WC3 --check`; `build_dungeon_tracks.py --check` | PASS (the shared painter's change keeps them byte-identical) | not run |
| `python scripts/build_arathi_grass_mask.py --check` | PASS | not run |
| `python scripts/test_lua.py --runtime lua51` every module | 51 of 52 PASS; `test_warsong` FAILS at its line 253 as on the base `429e6d1` (Arathi is Physics14 since `3e3e056`), so `tests/run.lua` stops there | the same: 51 PASS, `test_warsong` line 253 |
| `test_lua.py --runtime lua54 --tests alterac circuit presentation ui menu arathi` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS (13 boards: a coming-soon course has none) | not run |
| `git diff --check`; `python scripts/validate_project.py` | PASS; the same 2 pre-existing FAILs (`docs/PROGRESS.md`'s links to `%USERPROFILE%/.codex/...`) | not run |

**NOT RUN in the client:** loading the four pictures (56 MiB raw), their seams, memory and frame time; the look; the drive (open snow, the bridge, the gates). It is coming soon: nothing of it can be selected yet. The owner's checks are in [the client checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-alterac-valley-check-once-registered).

## For Codex

1. Review `aac43f4` (Circuit's `open` and `laps`: additive) and `83e7569`'s crossings into your side: `UI.SelectTrack` refuses a course whose tiles do not load (the displayed course untouched; a current tiled course re-lays its own) and `UI.Start` one whose tiles are not loaded, as for roofs ([proposal](../API_CONTRACTS.md#proposed-alterac-valley-a-battlegrounds-cup-sprint-claude-claudealterac-valley-2026-10-28-for-codex)).
2. **The owner's ice, his ask that you help:** a query Physics can read (`track.iceAt(x, y)` from `iceMap`, or a fourth surface) and the slide: far less lateral grip (the sideways velocity decaying at about a fifth of its road rate), steering about 60%, acceleration about 70% and braking about 40%, no speed cap, drift charging slower or not at all, grip back over about a quarter second on leaving it; opt-in per track with its own physics context. The road across the field is ice too. Presentation's "on ice" feedback follows once the query exists.
3. **Registration:** IDs as for Arathi (course table, race code, score list and its fifteenth HELLO slot within the 158-byte ceiling, catalogue), its physics version (the snow is ordinary grass: no boost on grass), then drop `soon`. `Courses.build` should refuse it without its `grassMap` (as Arathi's guard), and without `iceMap` once the slide reads it. Please check Race, Laps, Checkpoints and the live race treat a Circuit's `laps` 1 as a dungeon's sprint.
4. `test_warsong` line 253 fails on your `429e6d1` already (it still expects every flat course on Physics12); only its coming-soon count is changed here.
5. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-29 Claude `claude/alterac-valley` (`aac43f4`, `0fe5bed`, `88a036f`, `83e7569`, `d33f2f8`): Alterac Valley, the Battlegrounds Cup's third course, listed as coming soon: a sprint (Circuit's additive `open`/`laps`) from below Frostwolf Village to Dun Baldar on the surveyed road, eight gates, 8,232 units; full grip 145 either side, no fences; open snow at grass speed to the natural walls (`grassMap`); the Field of Strife's ice (`iceMap`, inert; the slide requested from Codex); four tiled pictures (`Courses.tiles`, `Presentation.tileCrop`, three pooled UI textures; budget 93/99/151). Offline: build checks byte-identical on cloud and developer machine (Alterac staged there); every Lua module PASS on both but `test_warsong` (fails on the base at line 253). Client NOT RUN."

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/alterac-valley
```

## Next

The owner looks at the pictures ([the sheet](../art/tracks/alterac-valley.md), its review image); Codex reviews and adds the ice; then registration and the client checks.

# Previous: Arathi Basin version 2 (with fewer fences)

Prepared 2026-10-28 at about 17:30 CET by Claude (rendering/UI/sprites owner); the fewer fences added at about 18:40 CET.

**Base:** Codex's `codex/arathi-integration` `1fbea6b` (installed runtime `8bf3218`). **Branch:** `claude/arathi-v2`, no merge commit:

- `f1cadff`: the reservation;
- `040dc78`: Circuit's meadow (an additive grass plaza) and its `test_circuit` coverage;
- `1d6f4f2`: version 2 (layout, painter, data, pictures, catalogue, menu copy, tests, Codex's three pins, score catalogue);
- `8751d82`: the docs;
- `0b27c02`: the first handoff;
- `422bea5`: fewer fences, after the owner's second look (layout data, painter, the regenerated pictures);
- `122c493`: their docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/arathi-v2` at `122c493` (fetched from `local-artifacts/bundles/arathi-v2-3.bundle`, fast-forward), clean apart from its untracked `Claude outputs/`; this handoff follows the same way (`arathi-v2-4.bundle`).

## Owner instructions

He drove the installed version 1 and asked, with screenshots of it and of the real basin:

1. "No need for arrow on maps that are obvious where you drive, right now - only map with arrow should be Warsong Gulch."
2. The Gold Mine: "The road going to right down to Gold Mine is directly connected to the road going left and above Gold Mine. Make it look seamless but put objects blocking the road to the left (like a group of angry alliance players - forcing people down to the gold mine." And "a way massively better visible downhill here between Gold Mine and the upper road", as Thunder Bluff's drops.
3. The Stables: "Make it a grassy on the whole left side of the stables - slowed - I want to introduce this as a shortcut going over slow grass, but if you boost over grass - normal speed is retained - if you don't have boost here, going the road to the right around the stables is optimal." Asked who should add the driving rule (driving rules are Codex's), he chose **"Codex adds it"**.
4. The Lumber Mill: "The other road should not be blocked by a fence, but rather something else just being 'in the way', leading you up to lumber mill", and "Way more visible ridge/drop needed here. It's supposed to be a straight cliff down to the lower road".
5. Then, on version 2's overview with red lines along most of the street's edges: "Map feels better now. You can basically remove the fences where the red line is. following the road is obvious - and the map has natural boundaries".

## Done

- **No arrow:** `Courses` drops `guideArrow` for Arathi (`Courses.route` nil, no glowing gate); the route stays in the data for the tests. Menu copy: "The Stables: the road round, or a slow grass shortcut".
- **Side roads:** the survey's road texture (evened twice, patches under 40 texels dropped, threshold 0.36) paints the basin's roads off the course (paler crown, darker edges). Eight openings (`AB_OPENINGS`): where a road crosses the street's edge the fence is left out, the road runs on across the verge, and what stands in it (`AB_BLOCKERS`) is placed along the gap at the edge, facing the course, stepped out until its body is off the street: Alliance footmen, riflemen and priests (the upper road at the Gold Mine fork, the upper road's west end and the roads to Trollbane Hall and north at the Stables), Ashenvale logs and a broken hay cart (the lower road's two ends), carts, crates and barrels (the south bridge's road to the Blacksmith; the off-course bridges count as roads at their mouths), Horde grunts (the road to Defiler's Den). The build stops on an opening no road crosses and on any gap texel more than 9 units from a blocker's body. Painting only: the walls are the street's.
- **Cliffs:** survey slope over 1.0 yards per yard (evened once) is a rock face, wholly from 1.7: `lords_cliff0.dds` strata by height (1.6 rows a yard, flattened 30%), lit by its own steepness, pale brink, shaded foot, a contact shadow 22 units down; the light dimmed by the sky's openness (`occlusion`: 8 directions out to 256 units on a 16-unit grid, strength 0.6), so the Gold Mine's pit reads deep.
- **The Lumber Mill's cliff top:** 8 control points moved 8 to 60 units south-west (measured brink to fence); the mill to (312, 548), its flag beside it; the Lumber Mill gate now vertical at x 504.3. 324 points, 5,094 units a lap; heights 0 to 365.4.
- **The meadow:** the Stables' plaza `surface="grass"` (Circuit's new grass plaza): long grass with tufts where the road's reach ends (the narrows' reach by the bridge), the verge beside it worn to dirt. Physics' grass slows every kart on it until Codex's boost rule.
- **Version 2** in the data and the score catalogue (`trackVersion` 2). Warsong's three pictures and the arrow are byte-identical.
- `relief_light`'s heights moved into `survey_heights` (Warsong's output unchanged); new painter functions `occlusion`, `survey_road_mask`, `paint_survey_roads`, `paint_cliffs`, `openings`, `place_blockers`, `_octant` (no transcendental: yaws by side ratios).
- **Fewer fences** (`422bea5`, painting only: `Battlegrounds.lua` byte-identical, the walls and trackVersion 2 unchanged): the owner's red lines registered on the overview and traced into `AB_OPEN_EDGES`, eight stretches (a side of the lap, inner or outer, from the loop segment nearest one point to the one nearest another); `open_edges` maps them to segments (inner is the left of travel on this counter-clockwise lap) and `circuit_walls` leaves the timber fence out along them: 33,910 of 38,780 fence texels (87%), none left within 20 units of a red line. The fence stays beside the Gold Mine fork's Alliance, round the Stables' meadow and the west bridge's inner end, along the home straight's Farm side, at the south bridge's junction, Trollbane's corner, Defiler's road and the bridges' ends (eight pieces, no stray fragment); where it stops beside open ground, its last 5 units are a post (by real distance: a corner's fan of texels all projects to one arc length). Along open edges the verge has no fence's shadow, and `paint_wild_edges` starts the long grass at the karts' reach where the survey's ground beyond is grass or the Farm's crops (darker toward the verge, up to 25% over a ragged 4.5 to 9 units, a tuft in 15 texels; not on water, cliff faces or the client's roads). Every fence end was looked at.

## Scope (changed)

- Claude's: the Arathi sections of `scripts/battleground_layouts.py` (and `AB_OPEN_EDGES`, `course.wild`), `battleground_paint.py` (also the shared `relief_light` refactor; `_side`, `_open_at`, `open_edges`, `paint_wild_edges`, `circuit_walls`' open stretches and end posts, `paint_course`'s fence shade, `build_circuit`'s wiring), `build_battlegrounds.py` (a plaza's `surface` to the data); generated `Battlegrounds.lua` (Arathi's entry) and `Assets/Tracks/ArathiBasin/{Background,Preview}.tga`; `docs/art/tracks/arathi_basin-{overview.png,review.png,route-sketch.png,sources.txt}`; `Menu.lua` (Arathi's copy); `tests/test_arathi.lua`, `tests/test_dungeon.lua` (a stale catalogue order, failing already on `codex/arathi-integration`), `tests/test_ui.lua` (Arathi's block).
- **Shared, flagged for review:** `addon/AzerothKart/Circuit.lua` (the grass plaza: `add`'s `grass` flag, `ground`, `streetGround`'s clearance branch, the plaza assertion) and `tests/test_circuit.lua`; `addon/AzerothKart/Courses.lua` (Arathi's `guideArrow` off); `services/leaderboard/catalog.json` (regenerated).
- **Codex-owned, pins only, for review:** `tests/test_peer_session.lua` (Arathi `trackVersion` 2; 1 incompatible), `tests/test_multiplayer_integration.lua` (the offer's version 2), `tests/test_arathi_guide.lua` (Arathi hands no route to the arrow, so its guide-round-the-barn regression builds Arathi's geometry with the yard paved, as version 1 had it, and takes the route from the data).
- Docs: the Arathi sheet (a version 2 section), `API_CONTRACTS.md` (version 2 proposal and the boost request), `TRACKS.md`, `ASSETS.md`, `art/ASSET_SOURCES.md`, `INDEX.md`, `TEST_PLAN.md`, `CHANGELOG.md`, the client checklist, this handoff. The fewer fences: the sheet, `API_CONTRACTS.md` (a painting-only note), `TRACKS.md`, `INDEX.md`, `TEST_PLAN.md`, `CHANGELOG.md`, the checklist (does an open edge read, or feel like an invisible wall).

No change to Physics, Checkpoints, Presentation, UI, protocols, sessions or scores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | PASS: Arathi Background `3b75218d…`, Preview `22706112…`; Warsong's three pictures and the arrow unchanged (70 s) | PASS, byte-identical from its own Warcraft III extraction and a fresh sprite cache: `--course arathi_basin` (130 s), `--course warsong_gulch` (110 s) |
| `python scripts/test_lua.py --runtime lua51` (full suite, 87 files) | PASS (66 s) | PASS |
| `test_lua.py --runtime lua51 --tests arathi arathi_guide circuit ui menu dungeon peer_session multiplayer_integration` | PASS | in the full suite |
| `test_lua.py --runtime lua54 --tests arathi arathi_guide circuit ui menu dungeon warsong presentation peer_session` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS (13 boards) | PASS |
| Baseline: every module on `codex/arathi-integration` (scratch checkout) | `test_dungeon` FAILS there (fixed here) | not run |
| `git diff --check` | PASS | not run |
| `python scripts/validate_project.py` | the same 2 pre-existing FAILs | not run |
| Fewer fences (`422bea5`): `build_battlegrounds.py --wc3 WC3 --check` | PASS: Arathi Background `a0c0b579…`, Preview `27f6c8bc…`; `Battlegrounds.lua`, Warsong's three pictures and the arrow unchanged (73 s) | PASS, byte-identical: `--course arathi_basin` (65 s), `--course warsong_gulch` (25 s) |
| Fewer fences: `test_lua.py --runtime lua51 --tests arathi arathi_guide circuit ui menu` (no Lua or data change) | PASS (9 s) | not run |
| Fewer fences: `git diff --check`; `validate_project.py` | PASS; the same 2 pre-existing FAILs | not run |
| Fewer fences, offline measure: the remaining fence against the owner's red lines (registered overview) | none within 20 units; 87% of the fence's texels gone; 8 pieces, no fragment; all 16 ends looked at | not run |

Pre-existing, not from this work: `validate_project.py`'s two links in `docs/PROGRESS.md` to `%USERPROFILE%/.codex/plugins/...`; under Lua 5.4, `test_score_sharing` (global `unpack`) and `test_multiplayer_integration` (line 208).

**NOT RUN in the client:** version 2's look (the cliffs, the blocked roads, the meadow, the open edges), the drive, the meadow's speed, and whether a kart stopping at an open edge (where the fence stood) reads as natural or as an invisible wall. The owner's checks are in [the client checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-arathi-basin-version-2-check-proposed-claudearathi-v2).

## For Codex

1. Review `040dc78` (Circuit's grass plaza: additive, every existing definition unchanged) and `1d6f4f2`: the version 2 data, `Courses`' arrow off, the three pins, the `test_dungeon` fix, the regenerated catalogue ([proposal](../API_CONTRACTS.md#proposed-arathi-basin-version-2-claude-claudearathi-v2-2026-10-28-for-codex)).
2. **The owner's rule, his choice that you add it:** a boost keeps normal speed on grass ("if you boost over grass - normal speed is retained - if you don't have boost here, going the road to the right around the stables is optimal"). Suggested in the proposal: while `boostTicks > 0`, grass neither ends the boost nor slows the kart below its handling's normal road cap; opt-in per course (Arathi now) with its own physics context, so the other courses' grass and records stay. Until then the meadow slows every kart.
3. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-28 Claude `claude/arathi-v2` (`040dc78`, `1d6f4f2`, `8751d82`, `422bea5`, `122c493`): Arathi Basin version 2 after the owner's drive: no guiding arrow; the side roads painted on and blocked by what stands in them (Alliance soldiers at the Gold Mine fork and the Stables, lumber under the Lumber Mill, carts, grunts) instead of fences; cliffs and pit shading; the Lumber Mill's lap at the cliff's brink; the Stables' yard a meadow (Circuit's additive grass plaza); trackVersion 2, catalogue regenerated; the boost-on-grass rule requested from Codex (owner's choice). After the owner's second look, the street's timber fence left out along the eight stretches he lined in red (87%; painting only, walls unchanged), the long grass starting beyond the verge there. Offline: build `--check` byte-identical on cloud and developer machine; full Lua 5.1 suite PASS on both (before the fence change, which changes no Lua or data). Client NOT RUN."
4. **The fewer fences need no review of yours beyond the pictures:** no Lua, data or contract change; a kart still stops where the fence stood. If the owner finds the open edges feel like invisible walls, the choices are a stronger painted edge (Claude) or letting karts run out onto slow grass there (geometry and physics: yours).
5. Integration as before: the integrator installs; both players fully restart (version 2 needs the same build on both).

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/arathi-v2
```

# Previous: Arathi Basin, coming soon

Prepared 2026-10-28 at about 14:05 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/warsong-v3` `5cee515` (Warsong version 3, not yet integrated: Arathi Basin uses the same battleground pipeline). **Branch:** `claude/arathi-basin`, no merge commit:

- `2947563`: the reservation;
- `929741e`: the survey (`wow_map_survey.py` generalised, `scripts/arathi_basin_survey.json`);
- `ed9ad82`: the generator, the course's data, its pictures, sheet, provenance and review pictures;
- `01693e5`: the catalogue entry (coming soon), menu, tests and Codex's peer-session pin;
- `3387fdf`: the docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/arathi-basin` (fetched from `local-artifacts/bundles/arathi-basin-1.bundle`), clean apart from its untracked `Claude outputs/`; this handoff follows the same way (`arathi-basin-2.bundle`).

## Owner instructions

With Warsong version 3 looking right: **"Okay. Looks alright. Let's take what we learned creating this map and make Arathi Basin. (No insides here but heavy slopes)"**, with a loop drawn on the battleground's world map from beside Defiler's Den. Shown it on the game's own map, he gave the way round: **"East > DOWN to Gold Mine > Up to the stables > UP to the Lumbermill and then down to the farm and around"**. His other questions were left open; taken as recommended, **to be confirmed by him**:

1. **The Stables** (he drew two lines round the barn): both ways round it. The yard is open (a plaza), the barn solid in it.
2. **The slopes:** drawn from the real heights now (shading, inert per-point heights), felt later only if Codex adds a grade term ([ADR 0015](../adr/0015-track-elevation.md)).
3. **The grass beside the road:** full speed to the fences, as on the cities.
4. Not asked: the grid stands on the lap (the east road just north of its junction with the farm road), not at his X on the road from that junction to Defiler's Den, so the race starts straight up the road (as Thunder Bluff's since version 2).

## Done

- **Survey** (`929741e`): `scripts/wow_map_survey.py` takes a world's size, the relief's base and step, and records the water (MH2O); `scripts/arathi_basin_survey.json` holds `pvpzone04` over 2048 × 2048 units from (15760, 16450) yards at three units to the yard: the six Arathi Highlands ground textures' weights, the relief (−133 to +141 yards in 1.4-yard steps) every four units, the river's depth, 3,065 placements. Numbers only; no client file or picture stored. Warsong's survey regenerates byte for byte.
- **The course** (`scripts/battleground_layouts.py`, `build_battlegrounds.py`): a `Circuit.new` definition on the cities' street, traced on the roads the client paints with one texture: north up the east road over **the east bridge**, down **the Gold Mine's** road into its hollow (the lap's lowest ground), up **the north road to the Stables**, round **the barn** either way, over **the west bridge**, up **the Lumber Mill's** hill (the highest), down **the cliff road**, sharp east past **the Farm**, north to the finish (*Defiler's Den*). 322 centerline points, 5,073 units; road radius 56, reach 76, full grip, wall clearance 14 with 1,032 junction vertices; 2 narrows (each bridge's deck and 84 units either side, reach 42); 1 plaza (the yard, radius 96); 1 solid (the barn, 106 × 57); 5 gates; the spawn (1648, 625.3) facing north 65 units past the finish. The route (162 points) and `routeGates` {38, 58, 114, 149, 160} for the arrow. `validate_circuit` runs the cities' authoring rules (`build_city_tracks.validate_geometry`) and walks the route through the gates in order.
- **The slopes:** `elevation.centerline`, the survey's terrain under each point (evened over 48 units, straight across each bridge) in world units above the lap's lowest: 0 at the Gold Mine to 372.4 on the Lumber Mill's hill, 190.7 at the grid; grades over 64-unit runs from −0.85 (down the cliff road) to +0.58 (up the Lumber Mill's road), mean 0.175. Inert, as on the cities.
- **The picture** (`scripts/battleground_paint.py`, `build_circuit`): the client's ground as Warcraft III tiles by the measured weights, shaded by the relief (lit from the north-west, ×1.7, hollows darker and hills brighter), the river by its depth; the dirt road with ruts, rail fences, stone bridges with parapets (the two to the Blacksmith off the course, as narrow as the client's); the bases as Warcraft III buildings at the client's places (barn, gold mine, lumber mill, farmhouse with windmill and granary, blacksmith, the two town halls), the nodes' banners, the client's scenery as Warcraft III models (650 placed; optional ones on the street or in the water left out). Warsong's pictures are byte-identical.
- **Catalogue and menu:** `Courses` geometry `circuit` (`Circuit.new` from `Battlegrounds.lua`); `Courses.route` serves a guided circuit; Arathi Basin listed after Warsong, `soon=true`. `Menu`: its copy, square 320 × 320 preview cell; the track list's rows step 30 units (28-unit buttons) so thirteen rows fit above Back; budget **92/96/151** (its coming-soon button).
- **Measured offline** (PUC Lua 5.1 via lupa, the cloud machine): `isDrivable` 1.85 µs; a `guideHeading` call 0.22 ms on average over the lap, 0.33 ms at worst (Warsong's 0.13-0.17). Native frame cost NOT RUN.

## Scope (changed)

- Claude's, as reserved: `scripts/wow_map_survey.py`, `scripts/arathi_basin_survey.json` (new), `scripts/battleground_layouts.py`, `battleground_paint.py`, `build_battlegrounds.py`; generated `addon/AzerothKart/Battlegrounds.lua` (Warsong's entry unchanged), `Assets/Tracks/ArathiBasin/{Background,Preview}.tga` (new); `docs/art/tracks/arathi-basin.md` and `arathi_basin-{overview.png,sources.txt,review.png,route-sketch.png}` (new); `Menu.lua` (Arathi's copy and preview cell, the list's row step); `tests/test_arathi.lua` (new), `tests/test_ui.lua` (a coming-soon block, the budget), `tests/test_menu.lua` (rows, copy, budget).
- **Shared, flagged for review:** `addon/AzerothKart/Courses.lua` (the `circuit` geometry case in `build`, `route` for a guided circuit, the entry); `tests/run.lua` (`test_arathi` added); `tests/test_circuit.lua` and `tests/test_warsong.lua` (their catalogue loops expect one course coming soon); `scripts/validate_project.py` (the new files required).
- **Codex-owned, a pin only, for review:** `tests/test_peer_session.lua` skips a course coming soon in its every-multiplayer-course loop (Arathi has no IDs); its twelve courses unchanged.
- Docs: `API_CONTRACTS.md` (a new proposal section), `TRACKS.md`, `ASSETS.md`, `art/ASSET_SOURCES.md`, `INDEX.md`, `TEST_PLAN.md`, `CHANGELOG.md`, the client checklist, this handoff.

No change to Circuit, LayeredTrack, Physics, Checkpoints, Presentation, UI, protocols, sessions or scores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | PASS: the data; Warsong's three pictures and the arrow unchanged; Arathi's Background `caac93b1…`, Preview `cab694ef…` (58 s) | PASS, byte-identical, from its own Warcraft III extraction: `--course arathi_basin` (110 s) and `--course warsong_gulch` (110 s), each with the full data check |
| `python scripts/test_lua.py --runtime lua51` (full suite) | PASS (63 s) | PASS (105 s) |
| `test_lua.py --runtime lua51 --tests arathi warsong circuit ui menu peer_session` | PASS | in the full suite |
| `test_lua.py --runtime lua54 --tests arathi warsong ui menu circuit presentation` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS (12 boards; Arathi has none yet) | not run |
| Mutations of `test_arathi` (scratch copy, not committed): the bridges full width; the yard shrunk; `routeGates` shifted by one; the heights reversed | each fails its own assertion | not run |
| `git diff --check 5cee515..HEAD` | PASS | not run |
| `python scripts/validate_project.py` | the same 2 pre-existing FAILs | not run |

Pre-existing, not from this work: `validate_project.py`'s two links in `docs/PROGRESS.md` to `%USERPROFILE%/.codex/plugins/...`; under Lua 5.4, `test_score_sharing` (global `unpack`) and `test_multiplayer_integration` (line 208).

**NOT RUN in the client:** the coming-soon row; once registered, the look (the slopes' shading, the bridges, the Stables' yard, the bases), the arrow, the gate glow, the drive, a two-player race. The owner's checks are in [the client checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-arathi-basin-check-proposed-claudearathi-basin).

## For Codex

1. Review `ed9ad82` and `01693e5`: the circuit data in `Battlegrounds.lua` (the cities' rules; [proposal](../API_CONTRACTS.md#proposed-arathi-basin-a-battlegrounds-cup-circuit-claude-2026-10-28-for-codex)), `Courses`' `circuit` case and `route`, the arrow's cost on a circuit (above), the tests' catalogue changes and the peer-session pin.
2. **Registration requested:** the course, invite and score IDs as for Warsong (`PeerSession`'s course table, `RaceProtocol`'s next code, `ScoreSync`'s list, the score catalogue), Physics 12 (flat, three laps), then drop `soon`; `test_arathi`'s last block and `test_ui`'s Arathi block lift the gate themselves and should be adjusted when it goes.
3. **The slopes:** the heights are there for ADR 0015's grade term; the grades above ask for a small gain (a climb must not stop a kart). Your decision; until then they are only drawn.
4. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-28 Claude `claude/arathi-basin` (`929741e`, `ed9ad82`, `01693e5`, `3387fdf`): Arathi Basin, the Battlegrounds Cup's second course, listed as coming soon: surveyed from the owner's client (numbers only), a three-lap circuit on the basin's real roads (the owner's way round: east, down to the Gold Mine, up to the Stables, up to the Lumber Mill, down to the Farm), both bridges narrowed, both ways round the Stables' barn, inert heights 0-372 units, painted from Warcraft III tiles and models; budget 92/96/151. Offline: build `--check` byte-identical on cloud and developer machine; full Lua 5.1 suite PASS on both. Client NOT RUN."
5. Integration as before: it rides on Warsong version 3's branch (base `5cee515`); the integrator installs; both players fully restart.

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/arathi-basin
```

# Previous: Warsong Gulch version 3: both bases alike

Prepared 2026-10-28 at about 11:45 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/warsong-v2-integration` `8ed25f4` (installed runtime `5871f06`). **Branch:** `claude/warsong-v3`, no merge commit:

- `1c17a24`: the reservation;
- `d9750f5`: version 3 (layout, pictures, presentation, copy, tests, Codex's two pins, catalogue);
- `9ddf6d1`: the docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is on `claude/warsong-v3` (fetched from `local-artifacts/bundles/warsong-v3.bundle`), clean apart from its untracked `Claude outputs/`; this handoff follows the same way.

## Owner instructions

After driving the installed version 2, with screenshots of the real Lumber Mill (outside ramp, graveyard, lobby, flag room, balcony, tunnel): **"Not entirely correct - see the images for how the horde side looks. outside ramp goes into lobby into flag room into tunnel down to mid".**

The game files put that outside ramp on the west of the gulch (the Alliance's is the east path), so the lap could either keep the Alliance side as it was and cross itself at mid, or run both bases the same way. Shown both (a picture from the game files), he chose **"Both bases the same way"**: each base up its outside ramp, in at the front door, the lobby, the flag room, out through the tunnel; a loop round mid; the Alliance side driven the other way round from version 2.

## Done

- **Read from the game files** (the client files already extracted from his install; nothing new copied or stored): the Lumber Mill's building parts by their own names (`Flagroom`, the lobby `middleinterior`, the front door `lowerhallway`, `tunnel`) and floor plans at both levels; walking the client's walkable surfaces, the only way onto the Horde's plateau but the tunnel is the west path; the gulch turns into itself half a circle about the flags' middle.
- **Layout, trackVersion 3** (`scripts/battleground_layouts.py`): each base up its outside ramp onto its plateau (floor 1), over its tunnel to the front yard, in at the front door, along the lobby, round the flag, down the tunnel's climb (floor 0) and out of the tunnel. The Lumber Mill's floor-1 rooms, ramps, gates, flag and Boots are Silverwing Hold's turned by `mirror()` about (531, 1030.5); its tunnel, cover and the west path's foot are laid where the field meets them. 15 rooms, 4 ramps, 7 gates (*Alliance front door*, *Alliance flag*, *Alliance tunnel*, *Horde front door*, *Horde flag*, *Horde tunnel*, *Mid*), 2 pads, 7 round solids: mid's stumps are back as a solid (the real stumps' place), the lap passing them on either side, the finish from them to the east wall; the grid east of mid (680, 960) facing north. About 4,900 units a lap. `build_battlegrounds.geometry` now lays the finish to the stumps from either side.
- **Pictures** rebuilt: the Horde's plateau, front yard (the graveyard's stones beside it), lobby with its red runner, flag room and climb; the war mill moved east of the lobby and the west tower below the plateau (both stood on the new floors); mid's hollow stump.
- **Presentation:** new `Presentation.onRamp`; the render keeps a cover whole only under a kart on floor 1 off the ramps, so down a climb (both are driven down now) the cover ahead fades before the kart drops below it instead of snapping. The arrow's clear line keeps 3 units to spare (the line and two parallels): on the v3 lap 4 of 1,258 steps had a line only grazing the front yards' inside corners. Measured offline (PUC Lua 5.1 via lupa, the cloud machine): a `guideHeading` call about 0.13 ms in the open field, 0.17 ms at a bend (0.05 before).
- **Copy:** Warsong's status line ("Up each ramp, round the flag, out by the tunnel") and menu blurb.

## Scope (changed)

- `scripts/battleground_layouts.py` (the Warsong section: version 3, `_horde`, props), `scripts/build_battlegrounds.py` (`geometry`'s finish rule).
- Generated: `addon/AzerothKart/Battlegrounds.lua`, `Assets/Tracks/WarsongGulch/{Background,Roofs,Preview}.tga`; `docs/art/tracks/warsong_gulch-{overview.png,sources.txt,review.png,route-sketch.png}`.
- `addon/AzerothKart/Presentation.lua`: `onRamp` (new), `drawnHigh` through it, `roofAlpha`'s comment, `clearLine`'s margin, `guideHeading`'s comment.
- `addon/AzerothKart/UI.lua`, Claude's regions only: the visual body of `render` (the ramp test, the draw set, `placeRoofs`' `above`), `placeRoofs`' parameter name and comment.
- `addon/AzerothKart/Courses.lua`, `Menu.lua`: Warsong's copy and comments.
- `services/leaderboard/catalog.json`: regenerated (Warsong trackVersion 3).
- Tests: `tests/test_warsong.lua` (rewritten), `tests/test_presentation.lua`, `tests/test_ui.lua` (Warsong's block). **Codex-owned, pins only, for review:** `tests/test_peer_session.lua` (Warsong's trackVersion 3 the compatible one, 2 among the incompatible changes) and `tests/test_multiplayer_integration.lua` (floors `0101010101010` over three laps instead of `0101010`; its message).
- Docs: the Warsong sheet, `API_CONTRACTS.md` (new version 3 section), `LAYERED_TRACKS.md` (a version 3 note under Codex's Warsong section, for review), `TRACKS.md`, `ASSETS.md`, `art/ASSET_SOURCES.md`, `INDEX.md`, `TEST_PLAN.md`, `CHANGELOG.md`, the client checklist, this handoff.

No change to LayeredTrack, Dungeon, Physics, Checkpoints, protocols, sessions or scores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | PASS (Background `b23e8444…`, Roofs `17423dfd…`, Preview `9ca7b417…`, GuideArrow unchanged) | PASS, byte-identical (122 s) |
| `python scripts/test_lua.py --runtime lua51` (full suite) | PASS | PASS (91 s) |
| `test_lua.py --runtime lua51 --tests warsong presentation ui menu peer_session multiplayer_integration` | PASS | in the full suite |
| `test_lua.py --runtime lua54 --tests warsong presentation ui menu peer_session layered_track layered_physics` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS (12 boards) | PASS |
| Mutations (applied, run, restored): no arrow margin; version 2's covers-whole-on-ramps; no Alliance flag | caught: 4 of 1,258 blind; `test_ui`'s climb fade; the flag's solidity | not run |
| `git diff --check` | PASS | not run |
| `python scripts/validate_project.py` | the same 2 pre-existing FAILs | not run |

Pre-existing, not from this work: `validate_project.py`'s two links in `docs/PROGRESS.md` to `%USERPROFILE%/.codex/plugins/...`; under Lua 5.4, `test_score_sharing` (global `unpack`) and `test_multiplayer_integration` (line 208).

**NOT RUN in the client:** the look, the Horde side against the real one, the covers and their fades (down the climbs too), the arrow, the gate glow, the drive, a two-player race. The owner's checks are in [the client checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-warsong-gulch-version-3-check-proposed-claudewarsong-v3).

## For Codex

1. Review `d9750f5`: the layout and its route, `geometry`'s finish rule, `Presentation.onRamp`, the covers' fade on ramps and the arrow's margin (frame cost above, native NOT RUN), the two Codex-owned pins, the regenerated catalogue (a new Warsong board; version 1 and 2 times stay on theirs) and the version 3 note in `LAYERED_TRACKS.md`.
2. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-28 Claude `claude/warsong-v3` (`d9750f5`, `9ddf6d1`): Warsong Gulch version 3 after the owner's correction of the Horde side ('outside ramp goes into lobby into flag room into tunnel down to mid') and his choice of both bases driven alike: each base up its outside ramp, in at the front door, round the flag, out down its tunnel; floor 1 at both bases, mid's stumps solid; covers fade down the climbs; the arrow keeps 3 units to spare; trackVersion 3, catalogue regenerated. Offline: build `--check` byte-identical on cloud and developer machine; full Lua 5.1 suite PASS on both. Client NOT RUN."
3. Integration as before (installed runtime `5871f06` has version 2): the integrator installs; both players fully restart.

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/warsong-v3
```

## Next

Codex's review and integration, an install, then the owner drives version 3 (the checklist's nine checks). If a place still reads wrong against the real gulch, a screenshot of it is enough: the game files make the next round quick.

# Previous: Warsong Gulch version 2: Codex's review fixes

Prepared 2026-10-28 at about 10:00 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/warsong-v2` `d5fabbf` (below). **Review:** Codex's `codex/warsong-v2-review` `6b4519f`, `docs/reviews/2026-10-28-warsong-v2.md` (not on this branch). **Branch:** `claude/warsong-v2`, no merge commit:

- `c362f4a`: both fixes, their tests and docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine's Claude worktree is fast-forwarded to `c362f4a` (from `local-artifacts/bundles/warsong-v2-review.bundle`), clean apart from its untracked `Claude outputs/`; this handoff follows the same way.

## Owner instructions

"Reviewed v2. Two fixes before integration: The arrow still points through a wall near the Alliance front-yard turn. Four collision tests pass because their movement exceeds the engine's step limit; they need valid small-step checks. The actual geometry, score versioning and multiplayer checks passed." The review has the reproductions; the installed build is unchanged.

## Done

1. **The arrow at the front yard's turn** (review P2 1). `Presentation.guideHeading(track, progress, x, y, route?, level?) -> heading, distance, along`: given the kart's `level` and a track that answers `isDrivable`, it aims at the farthest of `ahead` × {1, 0.82, 0.64, 0.46, 0.32, 0.18, 0.08} along the route to which the straight line from the kart is drivable on that floor, sampled every 3 units (with none clear, the nearest). The point 110 on can be drivable and still lie across a corner, so the whole line is checked, as the review asked, not the end point. `along` is true when the route was followed; the UI then shows the arrow at any distance (round a bend the clear point can be nearer than the arrow's 46-unit reach). The render passes the kart's floor (the grid pose's before GO) to `placeGuide`. Codex's reproduction (390, 1685), floor 1, next gate 4: −42.503° at 92.49 units before (the same numbers as the review), −59.85° at 59.87 now, down the yard, and a run along it is clear. At most seven lines of samples a frame (one when the farthest point is clear), no allocation; it reads only the copied progress, the route and `isDrivable`, and writes nothing.
2. **Collision checks at legal steps** (review P2 2). In `tests/test_warsong.lua` a `push` helper drives 4-unit steps through `resolveMovement`, each from where the kart stands, with Checkpoints watching the gate named next. The four oversized requests are now tapes, with the review's expectations:
   - the hold's wall (500, 1890) west: stops at x 480, nothing taken;
   - the Alliance flag (500, 1915) west: the kart wedges in the corner between the flag and the wall's end, x > 470, y > 1900 (about (472.9, 1902.6) on this 100-unit tape; the review's tape ended about (475.1, 1904.9)), nothing taken;
   - the mill's wall (510, 240) west: stops at x 498, nothing taken;
   - the Horde flag (510, 205) west: slides round its southern cap to y 177.902 and on west, taking the flag's gate (the legitimate slide the review describes).

   Two more single moves had the same flaw or were at its edge: the east path's side (a 20-unit request, refused before collision) is a tape stopping at x 738; the plateau's edge (16 units, the limit) is a 12-unit move that must stop at exactly y 1654 (a refused request would leave 1650). Mutation: with the flags removed in memory, the two flag tapes fail (the old checks passed without any solid).
3. **The arrow everywhere on the lap.** In the route walk, from each of its 1,179 steps, a straight 2-unit-step trace along the arrow to the point it aims at meets no wall or solid: 0 blind (13 with `d5fabbf`'s arrow; passing no floor makes the check fail). Codex's corner is its own regression; the plateau-east and gate-order checks stay. `tests/test_presentation.lua` adds an L-shaped bend: the farthest clear point, the route without a floor (110 on, as before), no route (the gate's middle, `along` nil).

## Scope (changed)

- `addon/AzerothKart/Presentation.lua`: `guideHeading` (the `level` argument, the clearance check, the third result); new locals `GUIDE_LOOKS`, `routeAhead`, `clearLine`.
- `addon/AzerothKart/UI.lua`, Claude's regions only: `placeGuide(wx, wy, level)` and its call in the visual body of `render` (the `level` local moved before the layered branch, unchanged in value).
- `tests/test_warsong.lua`, `tests/test_presentation.lua`.
- Docs: `API_CONTRACTS.md` (the Warsong version 2 section's Presentation and UI bullets), the Warsong sheet, `TEST_PLAN.md`, `CHANGELOG.md`; with this handoff, the client checklist's fifth Warsong check (the arrow through the front yard's turn).

No generated data or picture changed (the build's bytes are `d5fabbf`'s); no LayeredTrack, Physics, Checkpoints, protocol, session, score or Codex-owned test change.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` (full suite) | PASS (60 s) | PASS (95 s) |
| `test_lua.py --runtime lua51 --tests warsong presentation ui menu peer_session multiplayer_integration` | PASS | not run (in the full suite) |
| `test_lua.py --runtime lua54 --tests warsong presentation ui menu peer_session` | PASS | not run |
| Mutations (in memory): flags removed; arrow without the kart's floor | the flag tapes fail; the sweep fails (13 blind) | not run |
| `git diff --check` | PASS | not run |
| `python scripts/validate_project.py` | the same 2 pre-existing FAILs | not run |

Not rerun, unchanged since `d5fabbf`: `build_battlegrounds.py --check`, `export_score_catalog.py --check`. Pre-existing under Lua 5.4 (also at `47777d0`): `test_score_sharing` (global `unpack`) and `test_multiplayer_integration` (line 208).

**NOT RUN in the client:** the arrow at the front yard and anywhere else, and everything below. The client checklist's nine Warsong checks stand.

## For Codex

1. Review `c362f4a`: `Presentation.guideHeading`'s clearance and third result, `placeGuide`'s call, the replaced checks in `test_warsong` and the new ones in `test_presentation`.
2. **Pending ledger entry for `docs/PROGRESS.md`** (not written here; it replaces the one below): "2026-10-28 Claude `claude/warsong-v2` (`696bb85`, `b4377dc`; after Codex's review `6b4519f`, `c362f4a`): Warsong Gulch version 2 laid on the real gulch measured from the owner's client (`wow_map_survey.py`); 14 rooms, 2 ramps, 7 gates; a route-following arrow that aims only where the kart can drive straight on its floor, covers fading from 32 units before each tunnel, glowing next gate; trackVersion 2, catalogue regenerated; Warsong's collision checks at legal 4-unit steps. Offline: build `--check` byte-identical on cloud and developer machine (`d5fabbf`); full Lua 5.1 suite PASS on both at `c362f4a`. Client NOT RUN."
3. Integration as before (installed runtime `9b7d6df` has version 1): the integrator installs; both players fully restart.

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/warsong-v2
```

## Next

Codex reviews `c362f4a`, then the integration and install when authorized; the owner drives version 2 (the checklist's nine checks, the arrow round the front yard among them).

# Previous: Warsong Gulch version 2: the real gulch

Prepared 2026-10-28 at about 09:30 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/warsong-registration` `47777d0` (installed runtime `9b7d6df`). **Branch:** `claude/warsong-v2`, no merge commit:

- `47bf89e`: the reservation;
- `696bb85`: version 2 (layout, survey, painter, pictures, navigation, tests, catalogue);
- `b4377dc`: the docs;
- this handoff.

**Nothing is installed or pushed.** The developer machine has the branch (fetched from `local-artifacts/bundles/warsong-v2.bundle`) and the Claude worktree is on it, clean.

## Owner instructions

After driving the installed Warsong: "Hmm - it was an honorable attempt, you did good - but it's not really driveable - I mean you can drive, and try to follow the arrow, but it's not really intuitive unfortunately. I think you should inspect the actual warsong gulch in the game files or something to figure this out. Not only is the map difficult to navigate the way you've made it, the way you've made it is good - close - but not close enough unfortunately. Can you try to inspect the actual warsong gulch and try again?"

Shown the real gulch read from his client with a lap traced through it, he chose to leave each base **"Front, as traced"** and named all four problems: the arrow pointing through walls, not seeing under the roofs, too many rooms and doors, unclear checkpoints.

## Done

- **Measured from his client** (`scripts/wow_map_survey.py`, through `scripts/wowcasc.py`, which gains `--product`; output `scripts/warsong_gulch_survey.json`): the ground textures' weights and the relief every 4 units, every doodad and building placement. Numbers only; no client file is stored.
- **Version 2 layout** (`scripts/battleground_layouts.py`, trackVersion 2): the battleground at three units to the yard. 14 rooms (9 on floor 0, 5 on floor 1 at Silverwing Hold only), 2 ramps (the Alliance tunnel's climb into the hold; the east path down), 7 gates (*Alliance tunnel*, *Alliance flag*, *Alliance front door*, *Horde tunnel*, *Horde flag*, *Horde side door*, *Mid*), 2 Boots, 6 round solids (each flag capping the wall between its base's way in and out; the four huts at their real places), 2 covers (the ground over each tunnel). About 4,700 units a lap.
- **Painter v2** (`scripts/battleground_paint.py`, rewritten): UPPER (the battleground from above: the client's ground as Warcraft III tiles in its measured weights, shaded by its relief; open bases between thick walls; cliffs at outdoor edges; thresholds, daises, Boots, finish; the scenery) and LOWER (the tunnels); `Background.tga` = UPPER with LOWER under the covers, `Roofs.tga` = UPPER over them, so covers and ground always meet. The client's scenery where its map has it (optional: left out where it would stand on a floor in view, across a cover's edge or in a base's walls); woods on the Alliance's hills. Full build 90 s in the cloud.
- **Navigation:** the arrow follows the reviewed route (`routeGates` in `Battlegrounds.lua`, `Courses.route`, `Presentation.guideHeading`'s optional route); covers start fading 32 units before their tunnels (`ROOF_FADE_LEAD`); the next gate's marker is drawn 10 units wide and pulses (`Presentation.gateGlow`, `UI.glowGate`). No new texture.
- **Copy:** Warsong's track-screen blurb and facts, its status line.

## Scope (changed)

- `scripts/battleground_layouts.py`, `scripts/battleground_paint.py`, `scripts/build_battlegrounds.py` (`walk` returns the crossings; `validate` records `routeGates`; `lua_data` writes them), new `scripts/wow_map_survey.py` and `scripts/warsong_gulch_survey.json`, `scripts/wowcasc.py` (`--product`), `scripts/validate_project.py` (the two new files required).
- Generated: `addon/AzerothKart/Battlegrounds.lua`, `Assets/Tracks/WarsongGulch/{Background,Roofs,Preview}.tga`, `docs/art/tracks/warsong_gulch-{overview.png,sources.txt}`; review images `warsong_gulch-review.png`, `warsong_gulch-route-sketch.png`.
- `addon/AzerothKart/Presentation.lua`: `roofAlpha` (lead), `GUIDE_ARROW.ahead`, `guideHeading` (optional route), new `gateGlow`.
- `addon/AzerothKart/Courses.lua`: new `Courses.route`; Warsong's comment and status copy.
- `addon/AzerothKart/UI.lua`, Claude's regions only: `placeTrackMarkers` (the glowing gate's width), `layoutRoofs` (`UI.guideRoute`, glow reset), `placeGuide` (route, glow).
- `addon/AzerothKart/Menu.lua`: Warsong's copy and comments.
- `services/leaderboard/catalog.json`: regenerated by Codex's `export_score_catalog.py` (Warsong trackVersion 2).
- Tests: `tests/test_warsong.lua` (rewritten), `tests/test_presentation.lua`, `tests/test_ui.lua` (Warsong's blocks). **Codex-owned, pins only, for review:** `tests/test_peer_session.lua` (Warsong's trackVersion 1 → 2 in the incompatibility checks) and `tests/test_multiplayer_integration.lua` (per-lap floors `0101010` instead of `0101010101010`; the assisted real-Physics drive of the new route completes three laps with no impact and six boosts).
- Docs: the Warsong sheet, `API_CONTRACTS.md` (new section, version 2), `LAYERED_TRACKS.md` (a version 2 note under Codex's Warsong section, for review), `TRACKS.md`, `ASSETS.md`, `art/ASSET_SOURCES.md`, `INDEX.md`, `TEST_PLAN.md`, `CHANGELOG.md`, the client checklist, this handoff.

No change to LayeredTrack, Dungeon, Physics, Checkpoints, protocols, sessions or scores' code.

## Tests

| Command | Cloud | Developer machine (Linux VM) |
|---|---|---|
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | PASS (Background `e5190778…`, Roofs `7a2de473…`, Preview `ed1140a0…`, GuideArrow unchanged) | PASS, byte-identical |
| `python scripts/test_lua.py --runtime lua51` (full suite) | PASS | PASS (96 s) |
| `test_lua.py --runtime lua54 --tests warsong presentation ui menu layered_track layered_physics peer_session` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS (12 boards) | PASS |
| `python -m pytest tests/test_leaderboard_store.py` | PASS (13) | not run |
| `python scripts/validate_project.py` | 2 FAIL, pre-existing | the same 2 |

Pre-existing, not from this work (also at `47777d0`): `validate_project.py` flags two links in `docs/PROGRESS.md` to `%USERPROFILE%/.codex/plugins/...`; under Lua 5.4, `test_score_sharing` (global `unpack`) and `test_multiplayer_integration` (line 208) fail.

**NOT RUN in the client:** the look, the covers and their fades, the arrow, the gate glow, the drive, a two-player race. The owner's checks are in [the client checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-warsong-gulch-version-2-check-proposed-claudewarsong-v2).

## For Codex

1. Review `696bb85`'s layout and pins: the two Codex-owned test edits above, the regenerated catalogue (a new Warsong board; version 1 times stay on theirs) and the version 2 note in `LAYERED_TRACKS.md`.
2. **Pending ledger entry for `docs/PROGRESS.md`** (not written here): "2026-10-28 Claude `claude/warsong-v2` (`696bb85`, `b4377dc`): Warsong Gulch version 2 laid on the real gulch measured from the owner's client (`wow_map_survey.py`); 14 rooms, 2 ramps, 7 gates; route-following arrow, covers fading from 32 units before each tunnel, glowing next gate; trackVersion 2, catalogue regenerated. Offline: build `--check` byte-identical on cloud and developer machine; full Lua 5.1 suite PASS on both. Client NOT RUN."
3. Integration as before (installed runtime `9b7d6df` has version 1): the integrator installs; both players fully restart.

## Push (the owner's; never pushed by Claude)

From the main checkout on the developer machine:

```
git push -u origin claude/warsong-v2
```

## Next

Codex's review and integration, an install, then the owner drives version 2 (the checklist's nine checks). If it still is not right, the survey and the tracing make the next round quick: say which place reads wrong.

# Previous: Warsong Gulch: Codex's review fixes

Prepared 2026-10-27 at about 17:50 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/warsong-layout` `bf94d2b` (below). **Branch:** the same, with these commits:

- `d832966`: the two fixes, the dust's layer, tests and docs;
- `8e2cee1`: the checks the review asked for (reopening, Ready, both floors);
- this handoff.

Nothing is installed; Warsong stays listed as coming soon. The developer machine's checkout has `claude/warsong-layout` at this handoff.

## Owner instructions

The owner relayed Codex's review of `bf94d2b` (`docs/reviews/2026-10-27-warsong-layout.md` on `codex/warsong-review` `2c32f13`, not on this branch): the layout is sound, but two bugs need fixing before enabling Warsong:

1. "Missing roof textures don't prevent starting. Players could encounter upper-floor collision without visible floor artwork."
2. "Opponent draw layers aren't restored after leaving Warsong. Switching to a flat map can leave the friend's kart incorrectly ordered against other sprites and effects."

After those, Warsong needs Codex's registration and mixed-version leaderboard support within the existing packet budget.

## Fixed

- **The roof picture is required scenery.** `loadRoofs` (taken out of `layoutRoofs`) loads it once per picture. `UI.SelectTrack` now checks it after the background's staging load and before anything of the course shows: refused, the course is refused like a missing background ("Warsong Gulch roofs unavailable | Choose another track; previous selection retained"), the shown course and picture untouched; the multiplayer Ready, which selects through `SelectTrack`, refuses with "track_unavailable". `UI.Start` also refuses a course whose `roofs` are not loaded ("Track scenery unavailable…"). Choosing the course again or reopening the window retries the load. The arrow stays optional.
- **The friend's kart's layer.** `layoutRoofs` no longer clears the friend's recorded sublevel: on a flat course it sets the texture back to `OVERLAY` 0, as created, and keeps the record true. A two-floor course still sets it as the friend draws.
- **Found while fixing: the dust.** The kart's dust and wind puffs (`ARTWORK` 6) were hidden under the roofs on floor 1. They now follow the kart's draw set: `OVERLAY` 0 on floor 1 or a ramp (sharing the outer back flame's sublevel), `ARTWORK` 6 everywhere else, as before. Puffs already in the air switch with the kart when it changes floor.

## Scope (changed)

- `addon/AzerothKart/UI.lua`: `SMOKE_GROUND` and the `smoke` field of `KART_LAYERS`, `setKartLayers`, `createEffects` (the smoke pool's record), new `loadRoofs` and `roofsLoaded`, `layoutRoofs`. **In shared or Codex-owned functions, at the review's request:** `UI.SelectTrack`'s loading hook (the early return also requires loaded roofs; `roofsLoaded` after the background's staging load and, when the background is already shown, in its place) and one condition in `UI.Start`'s scenery refusal. Nothing else in `SelectTrack`'s transaction or in `UI.Start` changed.
- `tests/test_ui.lua`, and the docs: the Warsong sheet, `API_CONTRACTS.md`'s proposed section, `TEST_PLAN.md`, `CHANGELOG.md`, the client checklist, this handoff.

## Tests

| Command | Cloud | Developer machine |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` | PASS, 46 modules | PASS, 46 modules (107 s) |
| `python scripts/test_lua.py --runtime lua54 --tests ui menu warsong presentation` | PASS | — |
| `python scripts/validate_project.py` | only the 2 pre-existing `PROGRESS.md` links | — |
| `git diff --check` | clean | — |

New in `test_ui`: a refused roof picture (false, nil, a throw) refuses Warsong with Mirage still shown and selected; Start refuses while the roofs are not loaded; choosing again or reopening retries, and once they load Warsong starts; Ready refuses an offered Warsong whose roofs do not load and selects it once they do; a friend on floor 1 draws at 3 and on the ground at -5, and from either, Mirage puts it back at 0, where it stays when shown again; the dust's layers on the ground, the plateau, a ramp and Mirage. Each check fails with its fix reverted (five reversions tried in the cloud). The pictures and data did not change; their byte check stands from `bf94d2b`. Client: NOT RUN ([the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-warsong-gulch-check-proposed-claudewarsong-layout) gains the friend after Warsong and the dust on the plateau).

## PROGRESS ledger entry for the integrator (Warsong review fixes)

> **2026-10-27 — Warsong review fixes (Claude, `claude/warsong-layout` `8e2cee1`, after Codex's review of `bf94d2b`).** A roof picture that does not load now refuses Warsong at selection (rollback kept; the multiplayer Ready refuses with "track_unavailable") and at Start; the friend's kart returns to sublevel 0 on a flat course after Warsong; the kart's dust and wind puffs draw over the roofs on floor 1. One-condition additions to `UI.SelectTrack`'s loading hook and `UI.Start`'s scenery refusal. `test_ui` covers refused/throwing loads, retry, reopening, Ready and both floors' friend; each check fails with its fix reverted. Lua 5.1 suite PASS on both machines; Lua 5.4 focused PASS. Client: NOT RUN.

## Needs Codex

Review these fixes, then the registration the review describes (IDs, mixed Physics 12/13 scores within the 158-byte budget). Everything under "Needs Codex" below still holds, the ramp rule included.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3 claude/race-screens claude/gryphon-wings claude/warsong-plan claude/warsong-layout
```

# Previous: Warsong Gulch: layout, art and rendering

Prepared 2026-10-27 at about 15:40 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/layered-track-foundation` `5c481d4` (floors and Boots pads, `60a9d77`; it carries every Claude branch to `claude/warsong-plan`). **Branch:** `claude/warsong-layout`, the name Codex's handoff proposed (branched from `5c481d4` rather than merged into `1d776cb`: the same content, no merge commit), with these commits:

- `28c86bc`: the reservation;
- `51304df`: Warsong Gulch: the layout and its generator, the pictures, the roofs, the arrow, the menu, tests and docs;
- this handoff.

Nothing is installed. Warsong is listed as coming soon: it cannot be selected, raced or scored until Codex registers it. On the developer machine, Claude's checkout (`AzerothKart-Claude`) now has `claude/warsong-layout` checked out (it had `claude/warsong-plan`); its untracked `Claude outputs/` is untouched.

## Owner instructions

Codex reported the floors and pads done: "Claude can now begin Warsong's layout and rendering". Asked, the owner chose: **two doors** in each flag room ("Two doors: drive through"); the banana and the roof as an **"Optional way in"**; the grid **"Mid (Recommended)"**, facing the Alliance base. Earlier: a fixed three-lap loop (in by each tunnel, round the flag, out by the ramp), the guiding arrow on Warsong only, a Boots pad in each tunnel. Drop-downs and a start in each base are outside the contract and not built.

The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the owner pushes and runs the client checks; Codex prepares coordinated installs and registers the course.

## Scope (reserved and changed)

The reservation (`28c86bc`) held, with the additions marked below.

- **New:** `scripts/battleground_layouts.py`, `scripts/build_battlegrounds.py`, `scripts/battleground_paint.py`; the generated `addon/AzerothKart/Battlegrounds.lua`; `Assets/Tracks/WarsongGulch/{Background,Roofs,Preview}.tga`; `Assets/UI/GuideArrow.tga`; `tests/test_warsong.lua`; `docs/art/tracks/warsong_gulch-{overview.png,review.png,sources.txt}`.
- **`Courses.lua`:** the Battlegrounds Cup; Warsong (`soon=true`, `geometry="layered"`, `roofs`, `guideArrow`); the `layered` case in `Courses.build`; `Courses.roofs`.
- **`Presentation.lua` (additive):** `drawnHigh`, `ROOF_FADED`, `ROOF_FADE_DEPTH`, `roofAlpha`, `roofCrop`, `GUIDE_ARROW`, `guideHeading`, `arrowFrame`, `arrowCoords`.
- **`UI.lua`, Claude's regions only:** new locals `KART_LAYERS`, `ROOF_SUBLEVEL`, `MAX_ROOFS`, `setKartLayers`, `layoutRoofs`, `placeRoofs`, `placeGuide`; `renderEffects` (the flames' sublevels from the draw set); `layoutTrack` (calls `layoutRoofs`); the visual body of `render`; `renderOpponent` (the friend's sublevel by floor, after Codex's level code); `UI.Create`'s visual part (four roof textures after the background staging, the kart's first draw set, the arrow after the friend's kart). `step`, `UI.Start/Stop/OnUpdate/HandleEvent`, `UI.SelectTrack`'s transaction, `pollLive`, `applyLiveView`, `finishLive`, `keyEvent`, `UI.MultiplayerAction` and `refreshSummary` are untouched.
- **`Menu.lua`:** the track list's spacing for four cups (headings 24, rows 32); Warsong's copy in `Menu.TRACKS` and its preview cell; `Menu.trackRows` lists a course still `soon` only as coming soon. *Addition:* the Highscores Track button skips a course still `soon`, so the ready copy shows no empty board.
- **Both TOCs:** `Battlegrounds.lua` after `ScarletCrusade.lua`, before `Courses.lua`. **`tests/run.lua`:** `test_warsong`. **`scripts/validate_project.py`:** the load order and the new files.
- **Tests:** `test_ui` (the harness loads LayeredTrack and Battlegrounds; the budget and draw-layer counts; *addition:* a Warsong rendering test) and `test_menu` (the budget, the fourth cup; *addition:* the copy and the Highscores cycle). *Additions:* a block in `test_presentation`; four cups in `test_circuit` and `test_dungeon`.
- **Docs:** `docs/art/tracks/warsong-gulch.md` (the plan rewritten as the track sheet), `docs/TRACKS.md`, `docs/API_CONTRACTS.md` (a proposed section after the floors proposal), `docs/ASSETS.md`, `docs/art/ASSET_SOURCES.md`, `CHANGELOG.md`, `docs/TEST_PLAN.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`, this handoff; *addition:* the Battlegrounds line in `docs/INDEX.md`.

No change to LayeredTrack, Dungeon, Physics, Checkpoints, RaceGrid, the protocols, sessions, scores or any other Codex-owned file. `docs/PROGRESS.md` stays with the integrator (entry below).

## Delivered

[The Warsong Gulch sheet](../art/tracks/warsong-gulch.md) has it all; [the proposed contract](../API_CONTRACTS.md#two-floor-presentation-warsong-gulch) has the interfaces.

- **The course:** 1024 × 2048, point-symmetric. From mid into Silverwing Hold by its tunnel (the Boots near its end), through the flag room past the flag (in by the east door, out by the west), up the front ramp onto the plateau over the tunnel, down the ramp to the gully; then the same through the Warsong Lumber Mill; the finish at mid. 25 rooms (19 on the ground, 6 on floor 1), 8 ramps, 7 gates on the ground, 2 Boots pads, 15 solids, about 5,700 units a lap. At each base the tunnel's side door, the banana, the terrace and the connector are the optional way in.
- **The pictures:** the ground and a world-aligned roof picture with alpha, from the owner's Warcraft III install (Ashenvale and the night elves north, the Barrens and the orcs south), and the arrow sheet (original).
- **Rendering:** four pooled roof overlays (each base's hill and roof) cropped as the camera moves, over karts on the ground and under karts on floor 1 or a ramp, fading to a quarter over the player below; the friend drawn by reported floor; the Warsong-only arrow toward the next gate. Budget 91/96/151.
- **The generator** checks LayeredTrack's authoring rules, the dungeon rules on each floor, a new ramp rule, the props, and walks the route through the gates on the right floors.

## Needs Codex

1. **Review** the geometry, the route and the shared grid at mid (`Battlegrounds.lua`, `validate` in `build_battlegrounds.py`, `tests/test_warsong.lua`). One choice to look at: the *Mid* finish spans the field's west half, from the west wall to the stumps; the run back from the Horde ramp comes up that side, and a kart passing east of the stumps must turn back to it (the arrow shows it).
2. **Registration**, per [LAYERED_TRACKS](../LAYERED_TRACKS.md#remaining-warsong-integration): course, invite and score IDs; score sharing and saved boards for a Physics 13 course beside the Physics 12 ones; the session's `trackPhysics`; then `soon=true` removed from Warsong's `Courses.lua` entry. The menu's copy and preview are ready and the track list keeps its rows.
3. **The proposed LayeredTrack rule** ([API_CONTRACTS](../API_CONTRACTS.md#two-floor-presentation-warsong-gulch)): a room may meet a ramp's corridor only at the end its own floor leaves by. `LayeredTrack.new` accepts a wrong-floor room at a ramp's end today; Claude's generator refuses it.
4. **Pre-existing, not from this branch** (found on `5c481d4` as well): under Lua 5.4 the full runner stops at `tests/test_score_sharing.lua:16` (global `unpack`), and `test_multiplayer_integration` fails under 5.4; `validate_project.py` reports the 2 historical Windows-path links in `PROGRESS.md`.

## Tests

| Command | Cloud | Developer machine |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` | PASS, 46 modules, 85 files parsed | PASS, 46 modules (97 s) |
| `python scripts/test_lua.py --runtime lua51 --tests warsong presentation menu ui circuit dungeon` | PASS | PASS |
| `python scripts/test_lua.py --runtime lua54 --tests warsong presentation menu ui circuit dungeon` | PASS | — |
| `python scripts/test_lua.py --runtime lua54` | stops at the pre-existing `test_score_sharing` failure | — |
| `python scripts/build_battlegrounds.py --wc3 WC3 --check` | CHECK PASS: the Lua, the three pictures, the arrow | CHECK PASS, the same hashes, from a fresh extraction with the sheet's commands and no sprite cache to start (120 s) |
| `python scripts/validate_project.py` | only the 2 pre-existing `PROGRESS.md` links | the same |
| `git diff --check` | clean | — |

Hashes (sha256): `Background.tga` `b0004a34…aa28b`, `Roofs.tga` `de96d90a…755d9`, `Preview.tga` `5b2330f6…09119`, `GuideArrow.tga` `d1e82f1a…cc8e`. A crude offline autopilot (not in the suite) drove three laps on Codex's Physics in about 36 s each.

## Client checks: NOT RUN

[The Warsong checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-warsong-gulch-check-proposed-claudewarsong-layout): the track list's fourth cup after an install now; the roofs, fades, arrow, floors and drive once Codex registers it.

## PROGRESS ledger entry for the integrator (Warsong layout)

> **2026-10-27 — Warsong Gulch built on two floors, listed as coming soon (Claude, `claude/warsong-layout` `51304df` on Codex's `5c481d4`).** The Battlegrounds Cup's first course on LayeredTrack: a three-lap loop from mid through both bases (in by each tunnel, through the flag room by two doors, up onto the plateau and down the ramp), the banana and terrace as an optional way in, a Boots pad in each tunnel; 25 rooms on two floors, 8 ramps, 7 ground gates, 15 solids. Ground and roof pictures from the owner's Warcraft III install; four pooled roof overlays over karts below and under karts above, fading over the player below; the friend drawn by reported floor; a Warsong-only guiding arrow. Listed as coming soon until Codex's review and registration (IDs, Physics 12/13 boards). A ramp-adjacency rule proposed for `LayeredTrack.new`. Lua 5.1 suite PASS (cloud and developer machine); `build_battlegrounds.py --check` PASS on both with identical hashes; Lua 5.4 focused PASS; validator: only the 2 historical `PROGRESS.md` links. Client: NOT RUN.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3 claude/race-screens claude/gryphon-wings claude/warsong-plan claude/warsong-layout
```

## Next

Codex's review and registration; then a coordinated install, the owner's drive, and tuning from it (the flag rooms' doors, the roofs' fade, the arrow's size and reach). Other battlegrounds wait for his word.

# Previous: Warsong Gulch layout reservation

Reserved 2026-10-27 by Claude as `28c86bc`, on Codex's `5c481d4`: the scope above, before the additions marked there.

# Previous: Warsong Gulch plan and the floors request

Prepared 2026-10-27 by Claude (rendering/UI/sprites owner).

**Base:** `claude/gryphon-wings` `e3c82ad` (on `claude/race-screens`, `claude/scarlet-v3` and Codex's installed `caab661`). **Branch:** `claude/warsong-plan`, with these commits:

- `19465b3`: the reservation;
- `e277d46`: the plan and the proposal;
- this handoff.

Documentation only: no code, art or test changed. Nothing is installed.

## Owner instructions

"Battlegrounds Cup - let's try Warsong Gulch first. It's going to be groundbreaking if we can make it work. The challenge is the two tunnels, and possibly floors. I'm not sure how the route/track should go or if it should be open. If open we would need clearer checkpoints and possibly a guiding arrow to the next checkpoint. What do you think?" He sent the in-game world map with his callouts and eleven screenshots of both bases.

I proposed a fixed three-lap loop (sketched over his map), tunnels as corridors under fading roofs, and the floors as the real limit. Asked, he chose:

- **the race:** a fixed loop: at each base, in by the tunnel, round the flag, out by the ramp; three laps;
- **floors:** "Wait for floors": ask Codex for two-level driving first, then build Warsong with the banana and roof drivable;
- **the guiding arrow:** Warsong only;
- **the Boots:** a boost pad in each tunnel, proposed to Codex.

The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the owner pushes and runs the client checks; Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`19465b3`) held, plus a line in `docs/INDEX.md`.

- New: `docs/adr/0022-floors-and-boost-pads.md` (proposed), `docs/art/tracks/warsong-gulch.md` and its `warsong_gulch-route-sketch.png` (drawn over the owner's world-map screenshot; a design reference, not shipped).
- Edited: `docs/API_CONTRACTS.md` (a proposed section before the dungeon sprints), `docs/TRACKS.md` (a planned section), `docs/INDEX.md` (one line after the Scarlet cup), `scripts/validate_project.py` (the three new files).

## Delivered

- **[ADR 0022](../adr/0022-floors-and-boost-pads.md), proposed for Codex:**
  - *floors:* levels on areas, walls and solids; ramps with a low and a high end; the kart's level in Physics' state, changed only by ramps; collision and gates by level; optional drop-downs; and how a friend's level reaches the other client;
  - *boost pads:* `track.pads`; entering one sets `boostTicks = max(boostTicks, pad.boostTicks)`, re-armed on leaving;
  - *my side:* roof overlays drawn over karts below and fading while the player is under one; the pads' marks; the guiding arrow, which needs nothing from Codex.
- **[The contract proposal](../API_CONTRACTS.md#proposed-floors-and-boost-pads-claude-claudewarsong-plan-2026-10-27-for-codex):** the data fields and the optional `level` arguments to `isDrivable`, `surfaceAt` and `resolveMovement` (which also returns the level).
- **[The Warsong Gulch plan](../art/tracks/warsong-gulch.md):** the request, his decisions, the six checkpoints (Alliance flag, Alliance ramp, Horde tunnel, Horde flag, Horde ramp, finish at the Alliance tunnel), what needs floors, the rendering and Warcraft III art plan, and what to settle when building (the flag rooms' doors, drop-downs, the start).

## Needs Codex

- **A decision on floors** (ADR 0022, section 1). The owner chose this order: floors first, then Warsong. Any shape that gives levels, ramps between them and level-aware collision and gates will do; the ADR's is a starting point.
- **A decision on boost pads** (section 3).
- On acceptance, the final data fields and function signatures, so the track generator and the rendering can follow them.

## Tests

| Command | Cloud |
|---|---|
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail |
| `git diff --check` | clean |

No code changed, so no Lua suite was needed.

## PROGRESS ledger entry for the integrator (Warsong plan)

> **2026-10-27 — Warsong Gulch plan; floors and boost pads proposed (Claude, `claude/warsong-plan` `e277d46` on `claude/gryphon-wings` `e3c82ad`).** The owner's Battlegrounds Cup starts with Warsong Gulch. His choices: a fixed three-lap loop (in by each base's tunnel, round its flag, out by its ramp), the guiding arrow on Warsong only, the tunnels' Boots as boost pads, and floors first so the banana and roofs are drivable. ADR 0022 (proposed) asks Codex for floors (levels, ramps, a kart level, level-aware collision and gates) and boost pads; the Warsong plan and route sketch are in `docs/art/tracks/warsong-gulch.md`. Documentation only; validator: only the 2 pre-existing `PROGRESS.md` links fail.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3 claude/race-screens claude/gryphon-wings claude/warsong-plan
```

## Next

Codex's answer on floors and boost pads. Then Warsong itself: the layout from the owner's screenshots, Warcraft III art for both halves, the roof overlays, the guiding arrow and the pads' marks.

# Previous: the Gryphon Rider's wingbeat

Prepared 2026-10-26 at about 17:20 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/race-screens` `8511d8c` (on `claude/scarlet-v3` and Codex's installed `caab661`). **Branch:** `claude/gryphon-wings`, with these commits:

- `cb9b657`: the reservation;
- `f7ca53f`: the wingbeat;
- this handoff.

It descends from `claude/race-screens`, so integrating it brings the race screens and Scarlet v3 too. Nothing is installed.

## Owner instructions

After my note on moving parts (the flyers first, the gryphon's wings the most visible), he chose: "Sure let's start with the griphon. I want flapping during normal speed and gliding during boost."

The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the owner pushes and runs the client checks; Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`cb9b657`) held.

- **`scripts/build_wc3_kart.py`:** `posed_triangles` takes a frame time; new `bone_height`, `phases`, `layout`, `render_phase`, `phase_count`, `check_phases`, `ground_tile` and `wings_review`; `build`, `window_bounds`, `validate` and `run` handle phases; the CLI's `--phase N` checks one phase. The gryphon's entry gains its `wings` and a 58-unit window round (4.5, 0), its coverage floor 0.025. Every other sheet is byte for byte unchanged (the trike's and the Meat Wagon's checks pass).
- **`scripts/build_kart_outlines.py`:** `grid`; `build`, `validate` and `review` read the sheet's size.
- **Assets:** `Assets/Karts/GryphonRider.tga` (2048×2048, 16,777,234 bytes, sha256 `d8a1389f…454e`) and `Assets/Karts/Outlines/GryphonRider.tga` (1024×1024, sha256 `33860c4c…`), same paths.
- **`Presentation.lua`:** the gryphon's entry (`winged`: size, columns, `phases`, `wings`; quad, pivot, its boost `trails`), `kartFrameCoords(sprite, frame, phase)` (optional), new `wingPhase`.
- **`UI.lua`:** the visual body of `render` (the kart's and outline's crop with the pose) and `renderOpponent`/`opponentSprite` (the friend's). Nothing else.
- **`Menu.lua`:** `spin`, `showStage` and `Menu.STAGE_GLIDE` (the turntable) only.
- **Tests:** `tests/test_presentation.lua` (sheet and outline validation per pose, the gryphon's floor, `wingPhase`, crops); `tests/test_menu.lua` (one new block). `tests/test_ui.lua` is untouched, as reserved for Codex's rematch task.
- **Docs:** `docs/art/karts/roster.md` (a wingbeat section and its review picture `gryphon-rider-wings-review.png`; the regenerated `gryphon-rider-review.png` and `kart-outlines-review.png`), `docs/API_CONTRACTS.md` (a proposed section and the signature list), `docs/ASSETS.md`, `docs/art/ASSET_SOURCES.md`, `docs/art/ui/front-end.md`, `CHANGELOG.md`, `docs/TEST_PLAN.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`, `scripts/validate_project.py` (the new review picture), this handoff.

No change to SessionTransport, LiveRace, LiveProtocol, PeerSession, Physics, Race or any other Codex-owned file, nor to the results and lobby sections of `Menu.lua` or the live callbacks of `UI.lua` that Codex reserved for `codex/multiplayer-rematch`. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-gryphon-wings).

## Delivered

![The four poses at eight headings over Mirage Raceway at about 1440p, then the beat as played and the glide at the garage's size](../art/karts/gryphon-rider-wings-review.png)

- **The wings beat while it flies:** rest (level), top (raised in a V), rest, bottom (swept down), one beat every 0.667 s, the model's own `Walk` timing, ten frames a step at 60 Hz. The beat runs on the run's own clock: from the countdown until the run ends.
- **It glides while boosting:** the model's soaring loop (`Walk - 2`), wings spread wide and legs trailing, its body at the rest pose's height so it does not jump. The boost's wind trails leave the glide's wingtips, (4, ±20.2, 13.5).
- **Every pose casts its own shadow**, rendered from the model like the rest of the sheet; all four keep Stand's scale, centre and hover.
- **Where it shows:** the player's kart and its outline; a friend's gryphon in a two-player race (beating on the copied race clock half a beat apart, gliding on their reported `boosting`; the rest pose on the grid); the garage turntable (four seconds of beats, two of glide, once round). With no run (stopped, results, track view) it shows the rest pose, as before.
- **Nothing else changes:** the 17×31 body, handling, effects timing, the other nine karts and the object counts (90/91/150).

## Decisions for review

1. **Three flying poses, played as a four-step beat** (rest, top, rest, bottom). The model's own loop passes through level on both strokes; four poses of 64 headings fill a 2048×2048 sheet, the largest size the addon already uses (the city backgrounds). More beat poses would need 4096×2048 (32 MiB) or fewer headings.
2. **"Normal speed" is any time it is not boosting,** standstill included: a hovering gryphon has to beat its wings. The beat keeps the model's timing whatever the speed.
3. **A larger frame window.** The raised wings and their shadow need 58 units round (4.5, 0), from 41 round (2.6, 0); the frames keep 128 texels, so the gryphon is drawn from about 2.2 texels a world unit instead of 3.1 (still above a screen pixel at the race camera), and the garage, which fits the quad, shows it about a fifth smaller.
4. **Memory:** the gryphon's sheet is 16 MiB raw instead of 4, and its outline 4 MiB instead of 1, loaded only when the gryphon is chosen or a friend races it.
5. **Clocks:** the player's beat follows the simulation tick (with the render's interpolation), so it is repeatable and stops with the run; the friend's follows the live view's `elapsedMS`; the garage its own. All read copied state only; `boostTicks` and `remote.boosting` decide the glide.

## Needs Codex

- **Review and integration** after the race screens, which this branch carries. `Presentation` gains an optional argument and a pure function; `UI.lua` changes only the crop in `render`, `renderOpponent` and `opponentSprite`.
- **Install:** `GryphonRider.tga` and its outline keep their paths but change size: both clients need a full restart. The package grows by about 15 MiB.
- **The budget** is unchanged (90/91/150): only crops change.

## Tests

| Command | Cloud | The owner's machine |
|---|---|---|
| `python scripts/build_wc3_kart.py --source …/gryphon-rider --vehicle gryphon_rider --preview` | Wrote the sheet (`d8a1389f…454e`, 2 min 41 s) and both review pictures | not run |
| `… --vehicle gryphon_rider --check --phase N` | not run | PASS for all four phases (0; 1 and 2; 3), 42 s a phase, the same sha256 |
| `python scripts/build_wc3_kart.py --source …/goblin-mortar-trike --vehicle goblin_mortar_trike --check` | PASS (unchanged bytes after the builder change) | PASS |
| `python scripts/build_wc3_kart.py --wc3 … --vehicle meat_wagon --check` | PASS | not run |
| `python scripts/build_kart_outlines.py --check` | Wrote; only the gryphon's changed | PASS, all ten |
| `python scripts/test_lua.py --runtime lua51` | PASS, full suite | PASS, full suite (48 s) |
| `python scripts/test_lua.py --runtime lua54 --tests presentation menu ui multiplayer_integration` | PASS | not run |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail | the same |
| `git diff --check` | clean | |

An animated preview of the beat and the glide at about twice race size (made from the sheet, not a screenshot) went to the owner with this report; it is not committed.

**NOT RUN in the client:** the beat's look and speed at race size, the glide, the outline, a friend's gryphon, and any hitch from the 16 MiB sheet. The owner runs [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-gryphon-rider-wingbeat-check-proposed-claudegryphon-wings).

## PROGRESS ledger entry for the integrator (gryphon wings)

> **2026-10-26 — Gryphon Rider wingbeat (Claude, `claude/gryphon-wings` `f7ca53f` on `claude/race-screens` `8511d8c`).** The owner: "flapping during normal speed and gliding during boost". `GryphonRider.tga` holds four poses of 64 headings from the model's own `Walk` (rest, beat top, beat bottom) and `Walk - 2` (glide) loops, 2048×2048 with a 58-unit window; outline 1024×1024. The run beats rest/top/rest/bottom every 0.667 s on its own clock and glides while `boostTicks > 0`; rest pose with no run; the outline follows; a friend's gryphon beats on the copied clock and glides on `remote.boosting`; the garage beats four seconds and glides two. `kartFrameCoords(sprite, frame, phase?)`, new pure `wingPhase`; counts unchanged 90/91/150. Gryphon phases check PASS on the owner's machine (same sha256), other sheets unchanged (trike PASS on both), outlines PASS on both, Lua 5.1 full suite PASS on both, Lua 5.4 presentation/menu/ui/multiplayer_integration PASS (cloud); validator: only the 2 pre-existing `PROGRESS.md` links fail. NOT RUN: client.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3 claude/race-screens claude/gryphon-wings
```

## Next

The owner's verdict on the beat in the client (its speed, whether the swept-down pose reads as flapping or flicker, the glide). Then more moving parts as he chooses: the Gyrocopter's spinning rotor is the cheapest (one small overlay for every heading), the big-wheeled karts' rolling wheels next.

# Previous: race screens and score celebrations

Prepared 2026-10-26 at about 16:15 CET by Claude (rendering/UI/sprites owner).

**Base:** `claude/scarlet-v3` `a4fe2d5` (on Codex's installed `codex/scarlet-stats-review` `caab661`). **Branch:** `claude/race-screens`, with these commits:

- `c4865ae`: the reservation;
- `117e5c1`: the race screens and the celebrations;
- this handoff.

It descends from `claude/scarlet-v3`, so integrating it brings Scarlet v3 too. Nothing is installed.

## Owner instructions

> "After fixing these - feel free to start on screen side of multiplayer such as race positions, name tags, and results. I also want a bigger celebration when you get a top 10 and top 3 score, take a look at that whole window and flow."

The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the owner pushes and runs the client checks; Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`c4865ae`) held, with two additions:

- `tests/test_ui.lua` gained more than the budget: additive name-tag assertions placed after Codex's live-observation assertions, and a mock `SetAlpha` that records the alpha. None of Codex's assertions changed.
- `scripts/preview_ui.py` (four new scenes and `--race-out`) and the review pictures `docs/art/ui/front-end-review.png` and `docs/art/ui/race-screens-review.png`: Claude's layout tooling, not listed in the reservation.

What changed:

- **`addon/AzerothKart/Presentation.lua`:** `raceProgress`, `ahead`, `standings` and `ordinal`, appended (pure, additive).
- **`addon/AzerothKart/UI.lua`:** `UI.Create` makes `UI.opponentTag` (one font string, hidden). `renderOpponent` keeps the drawn pose in `UI.opponentWorldX/Y`, hides the tag wherever it hides the kart, and places, captions and fades the tag. `pollLive`, `applyLiveView`, `finishLive`, `step`, `UI.Start/Stop/OnUpdate/HandleEvent`, `keyEvent` and `UI.MultiplayerAction` are untouched, and so is `UI.opponentLabel`'s text.
- **`addon/AzerothKart/Menu.lua`:** `FONT.position`/`FONT.banner`, `SOUNDS.top3`/`SOUNDS.top10`, `Menu.CELEBRATION_PATH`/`CELEBRATION_COORDS`, `Menu.CONFETTI`, `Menu.scorePlacement`, `Menu.PlayerName`, `Menu.liveRacers`, `Menu.ShowBoard`; the race overlay's place; the results (`arrangeResults`, `layoutResults`, `refreshStandings`, `celebrate`, `Menu.OnResults`, `Menu.AnimateResults`); the Highscores screen (the player's own row in gold, opening at the player's page).
- **New art:** `scripts/build_celebration_art.py`, `addon/AzerothKart/Assets/UI/Celebration.tga` (512×256 with alpha, 524,306 bytes, sha256 `2296c4ac…92fd`), `docs/art/ui/celebration.png`.
- **Tests:** `tests/test_presentation.lua` (one new block); `tests/test_menu.lua` (three new blocks, a recording `SetTextColor`, two more SOUNDKIT entries, the budget); `tests/test_ui.lua` (above).
- **Docs:** `docs/art/ui/front-end.md`, `docs/API_CONTRACTS.md` (a proposed section and the counts line), `docs/UI_UX.md`, `CHANGELOG.md`, `docs/TEST_PLAN.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`, `docs/ASSETS.md`, `docs/art/ASSET_SOURCES.md`, `scripts/validate_project.py` (the four new files).

No change to SessionTransport, LiveRace, LiveProtocol, PeerSession, SoloRecords, Highscores, ScoreSync, ScoreSharing, Physics, Race or any other Codex-owned file: they are read through their copied views. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-race-screens).

## Delivered

![A top-three and a top-ten best, a two-player race and its results (layout pictures on stand-in data)](../art/ui/race-screens-review.png)

- **Top-ten celebrations.** A saved new personal best that ranks in the shared board's top ten grows the results: a banner (**NEW #1!**, **FIRST ON THE BOARD!** when alone, **TOP 3!**, **TOP 10!**) and its place ("#2 of 14 on the shared board"); a gold, silver or bronze medal, or a laurel wreath with the rank in it, popping in over the dialog's top edge on a slowly turning sunburst; a dozen pieces of confetti (eight for the top ten) for under three seconds; and the epic-loot toast (#1, top three) or the quest-complete chime (top ten) in place of the finish fanfare. Reopening the results shows the celebration still and silent. A best off the top ten keeps the plain window with its notice in gold.
- **The flow.** The results' rows are **Restart · Highscores · Close results**, then **Change Kart · Change Track · Main Menu**. **Highscores** opens the run's own board at the page with the player's row, which the board now shows in gold; after a celebration the button is lit.
- **Two-player races:**
  - the place, large at bottom right ("1st" gold, "2nd" silver, "of 2"), shown once the race runs (not on the grid);
  - the friend's name over their kart, or held inside the canvas edge toward it with the distance ("Amber Stone (420 away)"), faded when their signal is stale;
  - the results list both racers in their places with their karts and times or state ("racing, lap 3/3", "left the race", "connection lost"), with **1st PLACE!** (the gold medal, sunburst, confetti, toast), **2nd PLACE** (the silver medal) or **FINISHED!** while the friend races, and the gap ("Amber Stone finished 1.65s behind you"). They refresh five times a second until the places are settled. UI's "LOCAL FINISH — UNVERIFIED" title and "No agreed winner or standings" hint stay, and a note says whose times these are.
- **Budget:** 1 frame, 14 textures and 10 font strings more, all created with the window: **90/91/150**. Nothing is created while driving or showing results; the HUD's place rewrites its text only when the place changes.

## Decisions for review

1. **Places are estimates from each racer's own reports.** A racer's progress is the gates passed over their completed laps and this one, plus the straight-line fraction from the previous gate toward the next (capped below the next gate), at the friend's drawn pose. Finished racers come first by their own finishing tick (tick 0 at each machine's GO), then racing racers by progress, then racers out of the race. Nothing is verified, agreed or sent.
2. **Policy point for Codex.** Codex's live display deliberately claimed no race position, and its off-screen label still "does not invent a behind/ahead race position". At the owner's request the HUD and results now show places, labelled as reported: UI's title and hint stay, and the results add "Places and times as each racer reported them, by their own clock." If Codex prefers stronger copy (an "est." on the HUD, say), it is Menu copy only.
3. **Which bests celebrate:** every saved new personal best in the shared board's top ten, including a better time at the same rank, not only on entering a tier as ScoreSharing's chat notice does (entering the top three or ten, or a new #1). The owner's words were "when you get a top 10 and top 3 score". A board of this computer's own times (score sharing not running) never celebrates, since every best would be #1 there; its notice turns gold instead.
4. **Finding the run's place without a second name read** (Codex's `nameReads==1`): the newest row with the run's total. A different racer's row with the same total and a later date could be taken for the player's; the proposal in [API_CONTRACTS](../API_CONTRACTS.md#proposed-race-screens-and-score-celebrations-claude-clauderace-screens-2026-10-26) removes the guess: `SoloRecords.Finish`'s result carries the `Highscores.FinishPlacement` table that `ScoreSharing.Publish` already computes.
5. **Sounds and fonts:** `UI_EPICLOOT_TOAST` (31578) for #1, the top three and a won race; `IG_QUEST_LIST_COMPLETE` (878) for the top ten; `LFG_REWARDS` (17316) still plays for every other finish, once. `Game42Font`/`Game36Font` for the banner and `Game48Font` for the place, each with a fallback. All are in build 70450's interface source; on Forever they are NOT RUN.
6. **Original art:** the medals, wreath and sunburst are painted from numbers; no Mario Kart, Crash Team Racing or other game's picture is an input (AGENTS).

## Needs Codex

- **Review and integration** after Scarlet v3, which this branch carries. `UI.lua` changes only in `UI.Create` (one font string) and `renderOpponent`; `Presentation.lua` is additive.
- **The policy point** (decision 2) and, optionally, **the placement field** (decision 4).
- **The budget:** 90/91/150; please carry it into your production-maps and integration notes.
- **Install:** `Assets/UI/Celebration.tga` is a new path: both clients need a full restart.
- **`codex/multiplayer-rematch`** (created at `caab661`; no commits seen on the owner's machine): a rematch control would sit in the results' button rows, where this branch moved Restart and Close results and added Highscores (greyed out in a two-player race, so a rematch could take its place there). Please coordinate before either of us edits the results section again.

## Tests

| Command | Cloud | The owner's machine |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` | PASS, full suite | PASS, full suite (79 s; the pool line reads 90/91/150) |
| `python scripts/test_lua.py --runtime lua54 --tests presentation menu ui multiplayer_integration` | PASS | not run |
| `python scripts/build_celebration_art.py --check` | PASS | PASS, the same sha256 |
| `python scripts/export_score_catalog.py --check` | PASS, 11 boards | PASS |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail | the same |
| `python scripts/preview_ui.py` | Wrote both review pictures (the front end's 17 screens; the four race-screen scenes), byte for byte the same on a rerun; layout pictures with stand-in fonts, not screenshots | not run |
| `git diff --check` | clean | |

**NOT RUN in the client:** the celebrations' look, motion and sounds, the Highscores button, and a two-player race's place, name tag and results. The owner runs [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-race-screens-and-celebrations-check-proposed-clauderace-screens).

## PROGRESS ledger entry for the integrator (race screens)

> **2026-10-26 — Race screens and score celebrations (Claude, `claude/race-screens` `117e5c1` on `claude/scarlet-v3` `a4fe2d5`).** The owner's "race positions, name tags, and results" and "a bigger celebration when you get a top 10 and top 3 score". Results: a saved new best in the shared board's top ten grows a banner (NEW #1!/FIRST ON THE BOARD!/TOP 3!/TOP 10!) with its place, a gold/silver/bronze medal or a wreath on a turning sunburst, confetti and a toast/chime in place of the fanfare; a Highscores button opens the run's board at the player's page (own row gold). Two-player races: the place in the HUD and the friend's name tag from each racer's own reports; results with both racers, 1st/2nd PLACE and the gap; UI's unverified title and "No agreed winner" hint kept. New original atlas `Assets/UI/Celebration.tga` (`scripts/build_celebration_art.py`). Pool 90/91/150. Lua 5.1 full suite PASS on both machines; Lua 5.4 presentation/menu/ui/multiplayer_integration PASS (cloud); atlas check and catalogue PASS on both; validator: only the 2 pre-existing `PROGRESS.md` links fail. NOT RUN: client.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3 claude/race-screens
```

## Next

The owner looks at Scarlet v3 and the race screens after Codex's review and install, with the two checklists. Then, as he directs: the multiplayer lobby's look, or results for more than two racers once Codex's capacity work allows it (`Presentation.standings` already orders any number).

# Previous: Scarlet v3: an open courtyard, the grass at full speed, the Cathedral's landings

Prepared 2026-10-26 at about 16:00 CET by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/scarlet-stats-review` `caab661`, the installed and published combined build (runtime `da292f6`: Scarlet v2 and the kart stat bars). **Branch:** `claude/scarlet-v3`, with these commits:

- `100fa0a`: the reservation;
- `86efbca`: Scarlet v3;
- this handoff.

It descends from Codex's integration branch, so it fast-forwards it. Nothing is installed.

## Owner instructions

After driving the installed Scarlet v2 he sent a screenshot of his kart stopped in the Library's courtyard, between the fountain and the south-east tree, and wrote:

> "cant even fit through here dawg. and yeah - the same terrain should have the same effects across maps - at least maps in the same "cup". We are inside a monastery, so the grass is short you could say - meaning driving over it should be perfectly fine. Everything else looks fine, except maybe the cathedral stairs turning at a landing, im assuming I understand what you mean, but yeah if it makes the map a bit more difficult - go for it. After fixing these - feel free to start on screen side of multiplayer such as race positions, name tags, and results. I also want a bigger celebration when you get a top 10 and top 3 score, take a look at that whole window and flow."

This branch covers the first three; the multiplayer screens and the celebration follow on their own branch. The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the owner pushes and runs the client checks; Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`100fa0a`) held.

- **Scripts:** `scripts/dungeon_layouts.py` (the Graveyard's, Library's and Cathedral's sections; the Armory's is unchanged), `scripts/build_dungeon_tracks.py` (`validate_geometry`: water may lie between rooms if it borders one).
- **Generated:** `addon/AzerothKart/ScarletCrusade.lua`, the Library's and the Cathedral's `Background.tga`/`Preview.tga`, overviews and review images, the Library's sources list, `services/leaderboard/catalog.json` (the Library and the Cathedral at `trackVersion` 3; eleven boards). The Graveyard's and the Armory's pictures are byte for byte unchanged.
- **Shared data:** `Courses.lua` (three status lines), `Menu.lua` (the three courses' `Menu.TRACKS` copy).
- **Tests:** the three Scarlet sections of `tests/test_dungeon.lua`.
- **Docs:** the three track sheets, ADR 0020 (a sixth addendum), `TRACKS.md`, `TEST_PLAN.md`, `CHANGELOG.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`, this handoff.

No change to `Dungeon.lua`, `UI.lua`, `Presentation.lua`, Physics, scores, networking or any other Codex-owned file. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-v3).

## Delivered

![The Library: the way through and nine follow-camera views](../art/tracks/scarlet_library-review.png)

- **All Scarlet grass at full speed.** The Library's courtyard and the Graveyard's cloister are `road`, like the Armory's yard and the Cathedral's gardens: no Scarlet room slows the karts. ADR 0020's sixth addendum supersedes the fifth's "grass slows where a clear edge marks it".
- **Scarlet Library, version 3** ([sheet](../art/tracks/scarlet-library.md#version-3-an-open-courtyard-at-full-speed)): the courtyard was closed. The four trees' round crowns reached within a kart's width of the fountain and of the bushes and columns, so a kart could drive in from any side but never past the fountain. Now:
  - the trees are a little smaller and stand in the courtyard's corners, among the arcade's columns;
  - a clear ring runs round the fountain, at least 48 units wide for the kart's centre at its narrowest, and the four ways in from the arcade are 84 units and wider (measured on the generated collision data);
  - one bush and three hounds stay at the trees' feet, out of the way; the huntsman who stood on the lawn is gone;
  - the reviewed route now crosses the courtyard, round the fountain's north side.
- **Scarlet Cathedral, version 3** ([sheet](../art/tracks/scarlet-cathedral.md#version-3-the-stairs-turn-at-a-landing), [review image](../art/tracks/scarlet_cathedral-review.png)): the stairs turn at a landing, as on the battle map.
  - Each long flight climbs north beside the falls to a landing of grey flags, walled on the north by a low parapet of dressed stone over the round pool; a short flight turns outward (west on the west stairs, east on the east) onto the upper lawn. The lanes are 80 units wide for the kart's centre (60 at a long flight's foot, beside the lower pool): two turns to take briskly, not flat out.
  - The upper garden now starts behind the parapets, its lawns running down either side to the short flights; the champions' plinths stand south of the short flights.
  - The round pool moves north and shrinks (115 in radius about (512, 865), from 140 about (512, 830)); the falls run on up to it; the lions sit on its rim. The two trees where the short flights land moved behind the parapets; the bushes stand by the walks.
- **Scarlet Graveyard:** the lawn no longer slows; nothing else changes, its picture included, and it stays **version 2** (decision 1).
- **Copy:** "Full speed on the grass; graves block" (Graveyard), "Full speed across the cloister's lawn" (Library), "Up the stairs and turn at the landing" (Cathedral) in the status lines; the track-screen facts likewise.

## Decisions for review

1. **The Graveyard keeps version 2.** Only its lawn's surface changes. Its stone path runs straight across the cloister, round the court's fountain on stone, and the graves fill the lawns, so the lawn was never the faster way and the times on its board stay comparable. Codex's `test_score_sharing.lua` also pins that board at version 2 ("catch-up uses the reviewed drive-fix geometry versions"), and the test is Codex's. If Codex prefers a bump anyway, it is the `"version"` in `SCARLET_GRAVEYARD`, a regeneration, the catalogue and that test's expectation.
2. **Codex's production grazing regression follows the moved pool.** In `tests/test_dungeon.lua` the Cathedral's "normal-step grazing" check now grazes the top of the version-3 pool's reach (y 997.99 instead of 987.99; centre (512, 865), clearance 133 instead of (512, 830), 158). Same intent and tolerances; please confirm.
3. **The parapets are plinths** (no new painter code): narrow raised blocks whose dressed rim covers their tops, their faces 24 units tall. A kart on a landing stops at the parapet by its inset, as at any wall.
4. **The Library's courtyard is now the short way** round the cloister (about 5,280 units along the route instead of 5,600). No gate changes; the walks stay open. The owner drove into it; a race through it seemed the point.

## Needs Codex

- **Review and integration** on top of the installed `codex/scarlet-stats-review`. Data, pictures, copy and tests only; the runtime code is untouched.
- **Install:** the Library's and the Cathedral's pictures change at the same paths: a full client restart.
- **PRODUCTION_MAPS / INTEGRATION_STATUS** list the courses' versions; they are Codex's and are left as they are.

## Tests

| Command | Cloud | The owner's machine |
|---|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 WC3 --check` | PASS, all four dungeons (3 min, fresh sprites) | PASS, each dungeon in turn (the device's own sprite cache, 5 new sprites); the same sha256 for all eight pictures |
| `python scripts/test_lua.py --runtime lua51` | PASS, full suite | PASS, full suite |
| `python scripts/test_lua.py --runtime lua54 --tests dungeon menu circuit` | PASS | not run |
| `python scripts/export_score_catalog.py --check` | PASS, 11 boards | PASS |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail | not run |
| `git diff --check` | clean | |

The pictures' sha256: Library `02ad8b5d…` (preview `34a784df…`), Cathedral `dfcf9f89…` (preview `c5655012…`); the Graveyard `753cc171…` and the Armory `ec27ff52…` unchanged. The clearance figures (the ring's 48, the ways in 84 and wider, the stairs' 60 and 80) come from a distance transform of the generated collision data, a review aid not committed.

**NOT RUN in the client:** the drive, the open courtyard, the landings and the pictures. The owner runs [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-v3-check-proposed-claudescarlet-v3).

## PROGRESS ledger entry for the integrator (Scarlet v3)

> **2026-10-26 — Scarlet v3 (Claude, `claude/scarlet-v3` `86efbca` on Codex `caab661`).** After the owner's second drive ("cant even fit through here"; "the same terrain should have the same effects across maps"): no Scarlet room is rough any more (the Library's courtyard and the Graveyard's cloister become `road`; ADR 0020 sixth addendum). Library v3: the courtyard opened (smaller trees in the corners; a clear ring round the fountain, 48+ units for the kart's centre; four clear ways in), route across it. Cathedral v3: each long flight climbs to a landing walled by a low parapet (a plinth) and a short flight turns outward onto the upper lawn; the round pool moves north and shrinks. Graveyard surface only, still version 2. Catalogue: Library and Cathedral at version 3. Dungeon checks PASS on both machines (same sha256), Lua 5.1 full suite PASS on both, Lua 5.4 dungeon/menu/circuit PASS (cloud), catalogue PASS on both; validator: only the 2 pre-existing `PROGRESS.md` links fail. NOT RUN: client.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-v3
```

## Next

The multiplayer screens (race positions, name tags, results) and the bigger top-10/top-3 celebration, on `claude/race-screens` from this branch.

# Previous: kart stat bars

Prepared 2026-10-26 by Claude (rendering/UI/sprites owner).

**Base:** `claude/scarlet-fixes` `8889aa4` (on Codex's installed `codex/scarlet-integration` `98f433e`), so the two Claude branches stack and their handoff and changelog entries do not conflict. **Branch:** `claude/kart-stat-bars`, with these commits:

- `d1eedae`: the reservation;
- `dd6090d`: the stat bars;
- this handoff.

Integrating it brings the Scarlet fixes too; it descends from them. Nothing is installed.

## Owner instructions

He sent a Crash Team Racing-style picture of three segmented green bars (SPEED, ACCELERATION, TURN) and wrote: "I also want to introduce more mario kart/crash team racing way of seeing the different kart attributes. Currently it looks like image 1. Make the kart attributes look more like this but in wow style obviously and use the actual ingame addon kart attributes as guidance for how much each bar should be filled." Asked which bars, he chose **four: Speed, Acceleration, Turning and Braking**, every real difference between Physics' handling profiles (with three, Heavy would look strictly weaker).

## Scope (reserved and changed)

The reservation (`d1eedae`) held.

- **`addon/AzerothKart/Menu.lua`:** new `Menu.STATS_PATH`, `Menu.KART_STATS`, `Menu.STAT_*` and the pure `Menu.statFill`; a `showStats` helper; in `buildKarts` the handling line becomes the profile's name in gold over four bars, and the kart buttons move from y −262 to −330. The unused `GREEN` colour is gone. No command, lifecycle, preference or session code changed.
- **New art:** `scripts/build_stat_bars.py`, `addon/AzerothKart/Assets/UI/StatBars.tga` (512×64, 131,090 bytes, sha256 `f1528efd…6131`), `docs/art/ui/stat-bars.png`.
- **Tests:** `tests/test_menu.lua` (two new blocks; the budget 89/77/140); `tests/test_ui.lua` (only `MENU_TEXTURES`/`MENU_FONTS`, 9/120 to 17/124, the production budget assertion and its printed line).
- **Shared/docs:** `scripts/validate_project.py` (the three new files), `docs/API_CONTRACTS.md` (a proposed note under the kart-handling section, and the counts line), `docs/art/ui/front-end.md` (the kart screen row, a "New art: kart stat bars" section, the budget, the tests) and its regenerated review picture, `docs/ASSETS.md`, `docs/art/ASSET_SOURCES.md`, `CHANGELOG.md`, `docs/TEST_PLAN.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`.

Physics, `UI.lua` and every Codex-owned file are untouched; Physics is read only through `Physics.GetHandling`, as before.

## Delivered

![The atlas' two rows, then Balanced, Heavy and Agile at the menu's size](../art/ui/stat-bars.png)

- **The look:** under the kart's credit, "Handling: Heavy" (Balanced, Agile) in gold, then four rows: a gold label and a 240×16 bar. Each bar is a gold plate, bright along its top and bronze at its foot, with a dark outline, rounded ends and six recessed windows, dark when empty and a glossy green when full: the client's gold trim and health-bar green, not the reference's art. Same in the kart choice and the garage.
- **The values:** `Physics.GetHandling(kartId)` against `GetHandling(nil)` (the balanced profile, as the contract says). Balanced fills four windows of six; each 4% more or less is one window more or fewer, clamped between half a window and the full bar:

  | Profile | Speed | Acceleration | Turning | Braking |
  |---|---|---|---|---|
  | Balanced | 4 | 4 | 4 | 4 |
  | Heavy (+4% speed, −8% acceleration and turning, +8% braking) | 5 | 2 | 2 | 6 |
  | Agile (−4% speed, +8% acceleration and turning, −8% braking) | 3 | 6 | 6 | 2 |

  A retuned profile moves the bars with no Menu change.
- **Drawing:** each bar is the empty row with the full row over it, cropped from the left (`SetTexCoord`) to the share, so part of a window can fill. The atlas loads once, on the first visit to the kart screen; if it fails, the bars stay hidden, the line shows the old tradeoff sentence, and the load is not retried.

## Decisions for review

1. **Four bars, not three** (the owner's choice): Braking is the fourth real difference, and with it Heavy and Agile trade evenly.
2. **The scale.** 4% per window keeps the real proportions: speed differs half as much as the others, so its bar moves one window where the others move two. A scale stretching every stat to the full range would exaggerate speed's 4%.
3. **Turning is `steerRate`.** The profiles' `steeringRiseRate`, `maxSlipAngle` and `slipRecoverRate` move with it or are drift details; they are not shown.
4. **Original art,** painted from numbers; no Mario Kart or Crash Team Racing picture is an input (AGENTS forbids ripped art).

## Needs Codex

- **Review and integration** after the Scarlet fixes. The object budget rises by 8 textures and 4 font strings, all created once with the window: `test_menu` and `test_ui` assert **89/77/140**; please carry it into your production-maps and integration notes.
- **Install:** `Assets/UI/StatBars.tga` is a new path: both clients need a full restart.

## Tests

| Command | Cloud | The owner's machine |
|---|---|---|
| `python scripts/test_lua.py --runtime lua51` | PASS, full suite | PASS, full suite (the pool line reads 89/77/140) |
| `python scripts/test_lua.py --runtime lua54 --tests menu ui` | PASS | not run |
| `python scripts/build_stat_bars.py --check` | PASS | PASS, the same sha256 |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail | the same |
| `python scripts/preview_ui.py` | Wrote the front end's review picture; the kart screen and garage show the bars (a layout picture with stand-in fonts, not a screenshot) | not run |
| `git diff --check` | clean | |

**NOT RUN in the client:** the bars' look, their load and the new layout. The owner runs [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-kart-stat-bars-check-proposed-claudekart-stat-bars).

## PROGRESS ledger entry for the integrator (kart stat bars)

> **2026-10-26 — Kart stat bars (Claude, `claude/kart-stat-bars` `dd6090d` on `claude/scarlet-fixes` `8889aa4`).** The kart screen and garage show the handling profile as four gold-framed bars (Speed, Acceleration, Turning, Braking) from `Physics.GetHandling`, four windows of six at the balanced profile, one per 4% (Heavy 5,2,2,6; Agile 3,6,6,2). New original atlas `Assets/UI/StatBars.tga` (`scripts/build_stat_bars.py`); text fallback if it cannot load. Pool 89/77/140 (+8 textures, +4 font strings). Lua 5.1 full suite PASS on both machines; Lua 5.4 menu/ui PASS (cloud); atlas check PASS on both; validator: only the 2 pre-existing `PROGRESS.md` links fail. NOT RUN: client.

## Push (the owner's)

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-fixes claude/kart-stat-bars
```

## Next

The owner looks at the bars after Codex's review and install, with [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-kart-stat-bars-check-proposed-claudekart-stat-bars).

# Previous: Scarlet fixes from the owner's first drive

Prepared 2026-10-26 at about 11:45 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** Codex's `codex/scarlet-integration` `98f433e`, the installed combined build (runtime `9c80746`, with Codex's swept round-solid collision and the L/A/C score codes). `98f433e` is Codex's docs-only install record on top of the published `4d725a3`; it is on the owner's machine and not yet pushed.

**Branch:** `claude/scarlet-fixes`, with these commits:

- `9dd33d2`: the reservation;
- `6311b45`: the fixes;
- this handoff.

It descends from Codex's integration branch, so it fast-forwards it. Nothing in it is installed.

## Owner instructions

After driving the installed Scarlet Cup he sent five images: the Library's courtyard in the client (a huntsman standing on the cross path's west end), the Armory's Training Grounds in the client (the HUD reading "Grass | Slowing on grass"), a World of Warcraft screenshot of the Training Grounds, the Cathedral's upper garden in the client, and a battle-map close-up of the Chapel Gardens' falls (the stairs beside them the only way up, the statues on raised platforms). He wrote:

> "Grass needs to be drivable if it doesnt have a clear edge/fence + remove the guy standing in the road on image 1. Remove the gate at houndmaster locksley - fun, but counterintuitive, the room is nice but not part of the checkpoints. Make image 2(armory courtyard/training grounds) look more(exactly) like image 3. should be able to drive through this without being slowed. Remove slow from grass in cathedral as well. There are also seemingly some invisible walls. as you can see in image 5 - the stairs are the only path up to the cathedral"

The standing instructions hold: no merge into `main`; no claim of in-game verification without the actual client; the simulation-control functions in `UI.lua` stay untouched; the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`9dd33d2`) held, with three small additions in Claude's own art pipeline and provenance docs: `scripts/city_meshes.py` (two new procedural meshes; the Great Forge's are untouched), `docs/ASSETS.md` and `docs/art/ASSET_SOURCES.md`.

- **Scripts:** `scripts/dungeon_layouts.py` (the Library, Armory and Cathedral sections; the Graveyard's is unchanged), `scripts/dungeon_paint.py` (plinths, flagstone paving, water at the floor's level), `scripts/build_dungeon_tracks.py` (models that block as drawn; a solid may stand on the floor by one side's middle), `scripts/city_meshes.py` (`training_dummy`, `sack_dummy`).
- **Generated:** `addon/AzerothKart/ScarletCrusade.lua` (the three courses at version 2; the Graveyard's entry unchanged) and the Library's, Armory's and Cathedral's `Background.tga`/`Preview.tga`, overviews, sources lists and review images. The Graveyard's pictures are byte for byte unchanged. `services/leaderboard/catalog.json`: the three courses' `trackVersion` 2, still eleven boards.
- **Shared data:** `Courses.lua` (the Library's and the Cathedral's status lines) and `Menu.lua` (the three courses' `Menu.TRACKS` copy).
- **Tests:** the Library, Armory and Cathedral sections of `tests/test_dungeon.lua`.
- **Docs:** the three track sheets, ADR 0020 (a fifth addendum), `TRACKS.md`, `TEST_PLAN.md`, `ASSETS.md`, `art/ASSET_SOURCES.md`, `CHANGELOG.md`, `tests/MANUAL_CLIENT_CHECKLIST.md`, this handoff.

There is no change to `Dungeon.lua`, `UI.lua`, `Presentation.lua`, Physics, `Race`, `SoloRecords`, `Highscores`, `ScoreSync`, `ScoreSharing`, networking or any other Codex-owned file. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-fixes).

## Delivered

![The Cathedral: the way through and nine follow-camera views](../art/tracks/scarlet_cathedral-review.png)

- **Scarlet Library** ([sheet](../art/tracks/scarlet-library.md#version-2-after-the-owners-first-drive), [review image](../art/tracks/scarlet_library-review.png)), version 2:
  - four gates: *Huntsman's Cloister*, *Gallery of Treasures*, *Athenaeum*, *Arcanist Doan*; Loksey's kennel stays as a side room with no gate, and the route no longer goes in;
  - the huntsman on the courtyard's cross path is gone (the other huntsman and the hounds stand on the lawns);
  - the courtyard's trees and bushes block where their crowns are drawn;
  - its lawns keep slowing: kerbed paths edge them (see decision 1).
- **Scarlet Armory** ([sheet](../art/tracks/scarlet-armory.md#version-2-the-training-grounds-as-the-owners-screenshot), [review image](../art/tracks/scarlet_armory-review.png)), version 2: the Training Grounds as his screenshot shows them, at full speed:
  - the yard is `road`: nothing in the Armory slows the karts;
  - large pale octagonal flags in staggered rows fill the yard, the grass between them, each flag its own size, cut and shade, bevelled;
  - four wooden training dummies (a post bound with iron, a beam through it for arms) and two padded ones, procedural (Warcraft III has no dummy), in place of version 1's scarecrows;
  - three archery targets down the east side, each before a plank backstop (Reforged's plank board), hay at their feet;
  - a bush and a bed of flowers in the south-west and north-east corners;
  - everything in the yard blocks where it is drawn; the reviewed route runs straight through it, between the dummies.
- **Scarlet Cathedral** ([sheet](../art/tracks/scarlet-cathedral.md#version-2-after-the-owners-first-drive)), version 2:
  - the gardens' lawns are `road`: nothing in the Cathedral slows the karts;
  - the statue platforms are raised **plinths**, not floor: cobbled tops in a dressed rim, a face toward the lower garden, a champion's statue and a Scarlet standard on each. The lower garden ends at their faces and the upper garden starts behind them, so the two stairs beside the falls are the only way up;
  - the invisible walls: version 1's trees stopped the karts at a 14-unit box round the trunk, hidden under a crown about 56 units across and drawn north of the trunk, so a kart drove onto the leaves and stopped at nothing it could see. The eight trees and two bushes are now round solids the size of their drawn crowns, and the nave's, transept's and chancel's pillars block where they are drawn. The lower garden keeps two trees, clear of the way to the stairs; the upper garden's bushes stand nearer its walks.

## Decisions for review

1. **"Grass ... without a clear edge/fence."** Read as a rule: a lawn slows only where a clear edge marks it. The Armory's yard and the Cathedral's gardens become `road` (he named both). The Library's courtyard lawns and the Graveyard's cloister keep slowing: their kerbed paths are the clear edge, and the paths run where the karts go. He did not name either, but if he wants them at full speed too it is a one-word change per room (and a version bump). The Graveyard is untouched, so its version-2 scores stand.
2. **The stairs climb straight up.** The battle map shows each long flight rising to a landing and a short flight turning outward. In the world the round pool's rim comes close to where the landings would be, so the stairs run straight up into the upper garden. The plinths, not the turn, make them the only way up.
3. **Blocking as drawn** (`blocks`, ADR 0020's fifth addendum) is applied where a model's drawn body spreads well past its base: trees and bushes (round), the Cathedral's great pillars and the Armory yard's props (boxes). Slender models (arcade columns, soldiers) keep a box at their feet, so a kart driving behind one is drawn over its top; boxing their whole drawn height would close the walks behind the columns. The Library's fountain statue keeps its basin's box. Those remaining overlaps are listed by the audit in the [prop audit notes](#where-a-kart-can-still-overlap-a-drawn-model).
4. **Procedural dummies.** Warcraft III has no training dummy; the scarecrows did not read as one. They are built like the Great Forge's anvil and pumps, from prisms and blocks, painted with Reforged's hitching post wood and flat iron and cloth colours.
5. **Targets face the camera.** The screenshot's targets face west across the yard; seen from above they would be thin edges, so they face south, each with its backstop behind it, as version 1's faced.
6. **Water at the floor's level.** With the gardens no longer meeting, the falls lie beyond any room; the painter now treats a pool as floor for its walls and moonlight, so no wall face rises from the water's edge.
7. **Versions.** The Library, Armory and Cathedral are geometry version 2: their score boards start fresh, and version 1's saved records stay as they are. The score catalogue carries the new versions.

### Where a kart can still overlap a drawn model

`blocks` covers the cases above. Measured with the audit (body texels within 6 units of where the kart centre can be), what remains is slender or off the way: in the Cathedral the soldiers along the nave, Mograine, Whitemane and Fairbanks beyond the finish, the side chapels' cleric, table and footman; in the Library the arcade columns, pillars, the fountain's statue, the gallery's statues, the hounds and Loksey; in the Armory the arcade columns, the forge, Herod and the footmen. If the owner meets one of these as an invisible wall, the same `blocks` mark fixes it.

## Needs Codex

- **Review and integration.** The branch fast-forwards `codex/scarlet-integration` (`98f433e`). Runtime changes are generated data (`ScarletCrusade.lua`), three pictures each, two status lines and menu copy. `Dungeon.lua` is unchanged; the Cathedral now has eleven round solids (the pool, eight trees, two bushes), the Library twelve and the Armory two, all through the integrated swept-disc path.
- **Your docs:** `docs/PRODUCTION_MAPS.md` lists the three courses at geometry version 1; they become 2. `docs/INTEGRATION_STATUS.md` and the ledger entry below are yours to record.
- **Install:** the three pictures keep their paths but changed, so a full client restart is the safe advice. Both peers need the same build for score catch-up on the three new contexts.

## Tests

| Command | Cloud | The owner's machine |
|---|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 WC3 --check` | PASS, all four dungeons and the data | PASS, each dungeon in its own call; 147 sprites rendered fresh into an empty cache from the machine's own extraction, the Armory's models re-extracted by its sheet's updated command |
| `python scripts/test_lua.py --runtime lua51` | PASS, full suite (43 modules, 80 files parsed) | PASS, full suite |
| `python scripts/test_lua.py --runtime lua54 --tests dungeon menu circuit` | PASS | not run |
| `python -m unittest discover -s tests -p "test_*.py"` | 24 OK | 23 OK, and the known SQLite 3.37.2 `not authorized` error in `test_leaderboard_store` |
| `python scripts/export_score_catalog.py --check` | PASS, eleven boards | PASS, eleven boards |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail | the same |
| `git diff --check` | clean | |

**NOT RUN in the client:** the three courses' version 2: the drive, the yard's look, the plinths and the stairs, the trees and pillars as obstacles, the pictures' load. The owner runs [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-fixes-check-proposed-claudescarlet-fixes); Claude does not control the client.

## PROGRESS ledger entry for the integrator (Scarlet fixes)

> **2026-10-26 — Scarlet fixes from the owner's first drive (Claude, `claude/scarlet-fixes` `6311b45` on `codex/scarlet-integration` `98f433e`).** Library v2: four gates (no gate in Loksey's kennel, which stays a side room), the huntsman on the courtyard's path removed. Armory v2: the Training Grounds paved with octagonal flags, procedural training dummies, targets before plank backstops, flowers and bushes, no slowdown. Cathedral v2: no slowdown on the lawns, raised plinths so only the stairs lead up, trees and bushes as round solids the size of their crowns and pillars blocking as drawn (the invisible walls). Generator: `blocks`, `plinths`, flagstone paving. Graveyard and all Codex-owned runtime unchanged.
> - Cloud and owner's machine: `build_dungeon_tracks.py --check` PASS (machine: 147 fresh sprites); Lua 5.1 full suite PASS on both; Lua 5.4 dungeon/menu/circuit PASS (cloud); Python 24 OK (cloud), 23 OK plus the known SQLite error (machine); catalogue PASS (eleven boards); validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - NOT RUN: the client checks.

## Push (the owner's)

Claude does not push. To publish the branch:

```
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-fixes
```

It carries Codex's unpublished `98f433e` with it.

## Next

1. The owner drives the three courses' version 2 after Codex's review and install, with [the checklist](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-fixes-check-proposed-claudescarlet-fixes).
2. If he wants the Library's or the Graveyard's lawns at full speed too, or meets one of the remaining overlaps above as an invisible wall, both are small layout changes.

# Previous: Scarlet Cathedral

Prepared 2026-10-26 at about 09:40 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** `claude/scarlet-armory` `559cc4f`. Thunder Bluff and the Graveyard are integrated on Codex's `codex/claude-courses-integration` and installed. The Library, the drive fixes and the Armory are not integrated yet, so this branch carries them. Codex's newest work (`codex/score-peer-discovery` `890c351`, score discovery) touches none of these files.

**Branch:** `claude/scarlet-cathedral`, with these commits:

- `983f4e2`: the reservation;
- `71c1b0b`: Scarlet Cathedral;
- this handoff.

> **Do not install this branch on its own.** It descends from Claude's branches, not from Codex's integration, so its `ScoreSync` still expects seven courses and does not start with twelve selectable. Codex's integration already derives the counts and has the codes `T` and `G`; the Library needs `L`, the Armory `A` and the Cathedral `C`, as in [the patch below](#needs-codex-score-sync-learns-the-cathedral). Round solids also need Codex's review ([below](#needs-codex-review-of-round-solids)).

## Owner instructions

He sent four images:

- the Cathedral's in-game map;
- a battle map of the wing (Sanctum of Maps);
- a screenshot of the Chapel Gardens: the falls between two stairs, giant statues of champions on pillars either side, the cathedral beyond;
- a screenshot of the nave: a long red carpet to the altar, pillars, candelabras and the Crusade lining the way.

He wrote: "Scarlet Cathedral next." Asked two questions, he chose:

- **the finish "At the altar"**: a line across the chancel in front of the altar, where Mograine and Whitemane stand; the round room behind stays open to drive;
- **the pools as "Water you drive round"**: the pools and the waterfall block, so the karts pick a side. The round pool needs round obstacles in the dungeon geometry, proposed for Codex's review.

The standing instructions hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`983f4e2`) held, with one exception: **the Armory's picture changed.** Herod takes a model of his own, Dagren the Orcslayer in crimson, because Renault Mograine, who stood in for him, now stands at the Cathedral's altar. The Armory's data and route are unchanged and it stays version 1, since it was never installed.

- **`addon/AzerothKart/Dungeon.lua`** (Claude's proposed module, not yet reviewed): round solids, `shape="disc"` on a solid. The diff is [below](#needs-codex-review-of-round-solids).
- **Scripts:**
  - `scripts/dungeon_layouts.py`: the Cathedral section (`SC_*`, `SCARLET_CATHEDRAL`) and Herod's model;
  - `scripts/dungeon_paint.py`: `pools` (water, rims, `waterfalls`, `jets`) and a wooden `parquet` floor;
  - `scripts/build_dungeon_tracks.py`: pools become solids of their own shape; round solids in `Floor`, the checks and the data; the invisible-wall rule counts water as a visible edge.

  The Graveyard's and the Library's data and pictures are byte for byte unchanged.
- **Generated:** `ScarletCrusade.lua` gains the Cathedral's entry, the others unchanged. New: `addon/AzerothKart/Assets/Tracks/ScarletCathedral/Background.tga` (1024×2048, 8,388,626 bytes) and `Preview.tga` (256×512, 524,306 bytes). Redrawn: the Armory's two pictures, overview, sources list and review image.
- **Shared:**
  - `Courses.lua`: the coming-soon "Scarlet Monastery" becomes Scarlet Cathedral (`scarlet_cathedral`), selectable; no course is `soon` now;
  - `services/leaderboard/catalog.json` (generated): twelve boards;
  - `scripts/validate_project.py`: the Cathedral's required files.
- **`Menu.lua`:** the Cathedral's track copy and its tall preview cell (160 × 320).
- **Tests:**
  - `tests/test_dungeon.lua`: a pond (round solids), the cup's four ready dungeons and Track cycle, and the Cathedral's catalogue entry, surfaces, pools, finish, route walk, launch and solids;
  - `tests/test_circuit.lua`: no course coming soon, and the Track cycle;
  - `tests/test_menu.lua`: the Track cycle, the cup's four rows, the tall preview, the Cathedral's sprint board.

  `test_ui.lua` is unchanged: the counts stay 90/167/136.
- **Docs:**
  - new: the [track sheet](../art/tracks/scarlet-cathedral.md), with its overview, review image and sources list;
  - updated: ADR 0020 (a fourth addendum), `API_CONTRACTS.md`, `TRACKS.md`, `README.md`, `ASSETS.md`, `INDEX.md`, `ASSET_SOURCES.md`, `CHANGELOG.md`, `TEST_PLAN.md`, `tests/MANUAL_CLIENT_CHECKLIST.md` and the Armory's track sheet (Herod).

There is no change to `Race`, `SoloRecords`, physics, input, timing, networking, `Circuit` or `UI.lua`. `ScoreSync` is changed only as a proposal. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-cathedral).

## Delivered

![The way through and nine follow-camera views](../art/tracks/scarlet_cathedral-review.png)

Scarlet Cathedral, the fourth and last dungeon sprint. The [track sheet](../art/tracks/scarlet-cathedral.md) has the full record.

- **The way through**, from the wing's maps:
  1. The grid stands at the portal at the entrance hall's east end, between two Scarlet guards, facing west. A red runner leads west and north to the first gate, *Chapel Gardens*, in the garden gate.
  2. The lower garden: a lawn inside kerbed walks with red runners, its long pool in the middle (six jets), four trees, bushes, lanterns and benches.
  3. The second gate, *Upper Gardens*, spans the way up: the falls in the middle, stairs either side with a lion on each top post, and two cobbled platforms with giant statues of champions.
  4. The upper garden: a lawn round the round pool and its fountain, with trees, bushes, walks and lanterns; then the terrace and the steps to the cathedral's door, the third gate, *Crusader's Chapel*.
  5. Up the nave on its red carpet between two rows of great pillars, with candles, Scarlet clerics and footmen lining the way; across the transept with its two great pillars and its side chapels (a reading room; a guardroom of crates); up the chancel's steps.
  6. The finish, *High Altar*: the chequered line across the chancel's wooden floor before the altar, where Scarlet Commander Mograine and High Inquisitor Whitemane stand. Behind them, the hall north to Fairbanks' round chamber.
- **Size:**
  - 1024 × 2048 world units: the wing is twice as tall as it is wide;
  - 24 rooms and 46 solids, the three pools among them;
  - about 2,500 units from the portal to the finish along the reviewed route.
- **Water you drive round:** each pool is a solid of its shape, painted as water over exactly its footprint with a stone rim. The round pool is the first round solid; the lower pool and the falls are boxes.
- **The look:** the gardens under the Library's green-tinged night sky; Warcraft III's water, tinted, the falls spilling white, the jets' spray; Reforged's city fountain, Lordaeron's lions, sword statues and interior pillars; a wooden parquet in the chancel, the chapels, the hall and the round chamber; Reforged's Renault Mograine and Sally Whitemane at the altar.

## Decisions for review

1. **The course id.** The coming-soon "Scarlet Monastery" becomes `scarlet_cathedral`, "Scarlet Cathedral", as the wing is named and as the owner named it. No score was ever saved under the old id. Codex's integration lists `scarlet_monastery` as `soon` in `Courses.lua`, `test_dungeon` and `test_menu`, so expect those three to conflict.
2. **Round solids** (ADR 0020's fourth addendum). The owner chose water the karts drive round. Boxes cannot give a round pool without the karts stopping short of the painted water or running onto it. A round solid is handled by the walls' pass, not the swept boxes. A step ending within its reach moves to the nearest allowed point within the step's length and counts as a hit. Besides the point along the radius, the candidates include the two points where the reach meets the step's circle, so a grazing kart slides rather than sticks.
3. **The round pool is a full circle.** On the maps its head is a semicircle on square shoulders, between the stairs. A circle is what round solids give, and the stairs keep their place either side of the falls.
4. **A tall world, 1024 × 2048,** at about one unit per battle-map pixel, so the gardens keep their proportions. Halls and doors are widened to 120 and walks to 100. The entrance hall and the garden gate are much wider than drawn. Its preview is 160 × 320 in the track card.
5. **The finish before the altar,** as he chose. Mograine and Whitemane stand just behind the line and block. Fairbanks' chamber and its hall are drivable after the finish.
6. **One side chapel each side.** The maps show two small rooms on each side. Side rooms that close to the chancel would leave floor within 40 units beyond the finish line's ends, so the generator could not prove the line spans the chancel from wall to wall.
7. **The waterfall gate** (*Upper Gardens*) runs through the falls, as Herod stands on the Armory's finish; the generator's gate check allows it.
8. **Stand-ins:** Reforged's Renault Mograine and Sally Whitemane are themselves. Fairbanks is a Scarlet cleric. Herod in the Armory is now Dagren the Orcslayer recoloured crimson.
9. **Flat stairs,** as in the other dungeons.

## Needs Codex: review of round solids

`Dungeon.lua` is still Claude's proposal from the Graveyard ([ADR 0020](../adr/0020-dungeon-sprints.md)). This adds round solids to it:

- `shape="disc"` on a solid: the disc in the solid's square, which must be square;
- the kart centre keeps `wallInset` outside the rim;
- the swept box pass skips round solids; the walls' pass moves an end point within a round solid's reach to the nearest allowed point within the step's length (along the radius, or where the reach meets the step's circle), and counts a hit;
- `surfaceAt` is `"wall"` on the disc;
- an unknown solid shape, or a round solid that is not square, is refused.

Box solids, rooms and the existing dungeons behave as before. A dungeon with no round solid skips the new check entirely. `tests/test_dungeon.lua` checks a pond on Lua 5.1 and 5.4:

- its surfaces;
- a head-on stop at the reach, and a pass clear of it;
- a slide round it, and a centre inside it leaving along the radius;
- 2,000 random steps;
- refused shapes.

```diff
diff --git a/addon/AzerothKart/Dungeon.lua b/addon/AzerothKart/Dungeon.lua
index aec8945..5775662 100644
--- a/addon/AzerothKart/Dungeon.lua
+++ b/addon/AzerothKart/Dungeon.lua
@@ -8,15 +8,16 @@
 -- road to follow. The kart
 -- centre stays wallInset inside the union of the rooms (the walls stand a
 -- kart's half-diagonal clear of it) and outside every solid box (a grave, a
--- tomb, a pillar) grown by the same inset, as the test oval's crates are.
+-- tomb, a pillar) grown by the same inset, as the test oval's crates are,
+-- and outside every round solid (`shape="disc"`: a round pool) grown so.
 -- The gates, crossed in order, guard the doorways; the last is the finish.
 -- `laps` sets the run's length (a sprint: one run to the last gate).
 --
 -- Solids use Track's swept-box resolution: a kart slides along a face and
--- the contact counts as a hit. A step ending outside the floor moves back to
--- the nearest floor point no further from the start than the step was long,
--- so a kart slides along a wall (a round wall too: its nearest point is
--- along the radius). Where rooms meet, their floors overlap by at least
+-- the contact counts as a hit. A step ending outside the floor, or inside a
+-- round solid, moves back to the nearest allowed point no further from the
+-- start than the step was long, so a kart slides along a wall (a round wall
+-- too: its nearest point is along the radius) and round a round solid. Where rooms meet, their floors overlap by at least
 -- twice the inset (a doorway): the union of the inset rooms is then open
 -- from one to the other. Lookups use a 64-unit grid.
 local _, namespace = ...
@@ -77,7 +78,8 @@ end
 -- checkpointMaxStep (optional), laps (optional, 1-9),
 -- rooms={{x,y,width,height,surface,shape}...} (surface "road" or "rough";
 -- shape nil, "rect" or "disc", a disc's square with width == height),
--- solids={{id,x,y,width,height}...}, gates={{name,ax,ay,bx,by,nx,ny}...},
+-- solids={{id,x,y,width,height,shape}...} (shape as a room's: a round
+-- solid is the disc in its square), gates={{name,ax,ay,bx,by,nx,ny}...},
 -- spawn={x,y,heading}}. Bottom-left origin, as every track.
 function Dungeon.new(definition, crossesGate)
     assert(type(definition) == "table", "dungeon definition required")
@@ -116,11 +118,23 @@ function Dungeon.new(definition, crossesGate)
         rooms[index] = r
     end
     local solids = {}
+    local anyDisc = false
     for index,box in ipairs(track.solids) do
         assert(finite(box.x) and finite(box.y) and finite(box.width) and finite(box.height)
             and box.width >= 0 and box.height >= 0, "finite solid box required")
-        solids[index] = {x0=box.x, y0=box.y, x1=box.x+box.width, y1=box.y+box.height,
-            minX=box.x-inset, minY=box.y-inset, maxX=box.x+box.width+inset, maxY=box.y+box.height+inset}
+        assert(box.shape == nil or box.shape == "rect" or (box.shape == "disc" and box.width == box.height),
+            "a solid is a box, or a disc in its square")
+        local s = {x0=box.x, y0=box.y, x1=box.x+box.width, y1=box.y+box.height,
+            minX=box.x-inset, minY=box.y-inset, maxX=box.x+box.width+inset, maxY=box.y+box.height+inset,
+            disc=box.shape == "disc"}
+        if s.disc then
+            -- The kart centre keeps the inset outside the disc's rim.
+            s.cx, s.cy, s.radius = box.x+box.width/2, box.y+box.height/2, box.width/2
+            s.reach = s.radius+inset
+            s.reachSquared, s.radiusSquared = s.reach*s.reach, s.radius*s.radius
+            anyDisc = true
+        end
+        solids[index] = s
     end

     -- The grid: each cell lists the rooms and solids whose kart-centre
@@ -165,12 +179,33 @@ function Dungeon.new(definition, crossesGate)
         return false
     end

+    -- Inside one solid as the kart centre meets it: a box grown by the inset
+    -- (its faces allowed), or a round solid's disc grown so (its rim allowed).
+    local function insideSolid(box, x, y)
+        if box.disc then
+            local dx,dy = x-box.cx,y-box.cy
+            return dx*dx+dy*dy < box.reachSquared
+        end
+        return x > box.minX and x < box.maxX and y > box.minY and y < box.maxY
+    end
+
     local function inSolid(x, y)
+        local list = cellOf(solidCells,x,y)
+        if not list then return false end
+        for i=1,#list do
+            if insideSolid(solids[list[i]],x,y) then return true end
+        end
+        return false
+    end
+
+    -- Inside a round solid's reach (the swept boxes never end inside a box).
+    local function inDisc(x, y)
+        if not anyDisc then return false end
         local list = cellOf(solidCells,x,y)
         if not list then return false end
         for i=1,#list do
             local box = solids[list[i]]
-            if x > box.minX and x < box.maxX and y > box.minY and y < box.maxY then return true end
+            if box.disc and insideSolid(box,x,y) then return true end
         end
         return false
     end
@@ -231,9 +266,44 @@ function Dungeon.new(definition, crossesGate)
         return room.cx+dx*k,room.cy+dy*k
     end

+    -- Points just outside a round solid's reach nearest (x, y): along the
+    -- radius through it and, with a step bound, where the reach meets the
+    -- circle of the step's length round the start (a radial point can lie
+    -- a little beyond that bound when a kart only grazes the solid).
+    local OUTSIDE = 1e-6
+    local function discCandidates(box, px, py, x, y, startX, startY, maxStepSquared, bestX, bestY, best)
+        local reach = box.reach+OUTSIDE
+        local dx,dy = px-box.cx,py-box.cy
+        local length = math.sqrt(dx*dx+dy*dy)
+        if length > 0 then
+            bestX,bestY,best = candidate(box.cx+dx*reach/length,box.cy+dy*reach/length,
+                x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+        end
+        if maxStepSquared and startX then
+            local ex,ey = startX-box.cx,startY-box.cy
+            local apart = math.sqrt(ex*ex+ey*ey)
+            local step = math.sqrt(maxStepSquared)*(1-1e-9)
+            if apart > 0 and apart <= reach+step and apart >= math.abs(reach-step) then
+                local along = (reach*reach-step*step+apart*apart)/(2*apart)
+                local across = reach*reach-along*along
+                if across >= 0 then
+                    across = math.sqrt(across)
+                    local ux,uy = ex/apart,ey/apart
+                    local mx,my = box.cx+ux*along,box.cy+uy*along
+                    bestX,bestY,best = candidate(mx-uy*across,my+ux*across,x,y,startX,startY,maxStepSquared,
+                        bestX,bestY,best)
+                    bestX,bestY,best = candidate(mx+uy*across,my-ux*across,x,y,startX,startY,maxStepSquared,
+                        bestX,bestY,best)
+                end
+            end
+        end
+        return bestX,bestY,best
+    end
+
     -- The nearest allowed floor point to (x, y): each room's nearest inset
-    -- point or, where that lies inside a grown solid, the solid's faces.
-    -- Searches the start cell's rooms, or every room when `anywhere`.
+    -- point or, where that lies inside a grown solid, the solid's faces (a
+    -- round solid's reach). Searches the start cell's rooms, or every room
+    -- when `anywhere`.
     local function nearestFloor(x, y, anywhere, startX, startY, maxStepSquared)
         local list = cellOf(roomCells,startX or x,startY or y)
         local count = anywhere and #rooms or (list and #list or 0)
@@ -244,11 +314,16 @@ function Dungeon.new(definition, crossesGate)
             if inSolid(px,py) then
                 for k=1,#solids do
                     local box = solids[k]
-                    if px > box.minX and px < box.maxX and py > box.minY and py < box.maxY then
-                        bestX,bestY,best = candidate(box.minX,py,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
-                        bestX,bestY,best = candidate(box.maxX,py,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
-                        bestX,bestY,best = candidate(px,box.minY,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
-                        bestX,bestY,best = candidate(px,box.maxY,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+                    if insideSolid(box,px,py) then
+                        if box.disc then
+                            bestX,bestY,best = discCandidates(box,px,py,x,y,startX,startY,maxStepSquared,
+                                bestX,bestY,best)
+                        else
+                            bestX,bestY,best = candidate(box.minX,py,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+                            bestX,bestY,best = candidate(box.maxX,py,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+                            bestX,bestY,best = candidate(px,box.minY,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+                            bestX,bestY,best = candidate(px,box.maxY,x,y,startX,startY,maxStepSquared,bestX,bestY,best)
+                        end
                     end
                 end
             else
@@ -269,7 +344,12 @@ function Dungeon.new(definition, crossesGate)
         local list = cellOf(solidCells,x,y)
         for i=1,(list and #list or 0) do
             local box = solids[list[i]]
-            if x >= box.x0 and x <= box.x1 and y >= box.y0 and y <= box.y1 then return "wall" end
+            if box.disc then
+                local dx,dy = x-box.cx,y-box.cy
+                if dx*dx+dy*dy <= box.radiusSquared then return "wall" end
+            elseif x >= box.x0 and x <= box.x1 and y >= box.y0 and y <= box.y1 then
+                return "wall"
+            end
         end
         if not onFloor(x,y) then return "wall" end
         return ground(x,y) or "wall"
@@ -295,10 +375,11 @@ function Dungeon.new(definition, crossesGate)
         return spawnX,spawnY,true
     end

-    -- Swept centre movement with the perimeter and every nearby solid;
+    -- Swept centre movement with the perimeter and every nearby solid box;
     -- contacts remove only the remaining normal displacement (Physics
-    -- scrubs speed). Then the walls: an end point off the floor moves to the
-    -- nearest floor point within the step's length of its start.
+    -- scrubs speed). Then the walls and the round solids: an end point off
+    -- the floor, or inside a round solid's reach, moves to the nearest
+    -- allowed point within the step's length of its start.
     function track.resolveMovement(x, y, targetX, targetY)
         assert(finite(x) and finite(y) and finite(targetX) and finite(targetY),
             "finite track coordinates required")
@@ -328,8 +409,10 @@ function Dungeon.new(definition, crossesGate)
             end
             for i=1,count do
                 local box = solids[near and list[i] or i]
-                local time,planeX,planeY = sweepBox(x,y,dx,dy,box.minX,box.minY,box.maxX,box.maxY)
-                if time then best,blockX,blockY = earlier(best,blockX,blockY,time,planeX,planeY) end
+                if not box.disc then
+                    local time,planeX,planeY = sweepBox(x,y,dx,dy,box.minX,box.minY,box.maxX,box.maxY)
+                    if time then best,blockX,blockY = earlier(best,blockX,blockY,time,planeX,planeY) end
+                end
             end
             x,y = x+dx*best,y+dy*best
             if not blockX and not blockY then break end
@@ -338,7 +421,7 @@ function Dungeon.new(definition, crossesGate)
             if blockX then x,dx = blockX,0 end
             if blockY then y,dy = blockY,0 end
         end
-        if not onFloor(x,y) then
+        if not onFloor(x,y) or inDisc(x,y) then
             hit = true
             local stepX,stepY = targetX-startX,targetY-startY
             local stepSquared = stepX*stepX+stepY*stepY
```

## Needs Codex: score sync learns the Cathedral

**Problem:** as for the Armory, now with twelve courses. `Sync.new` returns `nil,"options"` and the sync never starts; `test_score_sharing` fails; local saving is unaffected.

**Proposed patch** (Codex's decision; not applied; these are Codex's files). It supersedes [the Armory's](#needs-codex-score-sync-learns-the-armory):

- codes `T` for `thunder_bluff_skyway`, `G` for `scarlet_graveyard`, `L` for `scarlet_library`, `A` for `scarlet_armory` and `C` for `scarlet_cathedral`;
- `BOARDS = #courseIds` in place of the literal 7;
- a HELLO with one board hash per course: fourteen fields, at most 157 bytes, under the 240-byte limit;
- `test_score_sync`'s ids gain the five courses;
- `test_score_sharing`'s module list gains `Dungeon` and `ScarletCrusade`.

On Codex's integration, which already derives the counts and has `T` and `G`, the change is the codes `L`, `A` and `C`.

**Tested:** `git apply --check` passes on `71c1b0b`. With the patch, the whole Lua 5.1 suite passes on a copy of `71c1b0b`, on both machines: 42 modules, `test_score_sync` and `test_score_sharing` included.

```diff
diff --git a/addon/AzerothKart/ScoreSync.lua b/addon/AzerothKart/ScoreSync.lua
index 14107ae..18cc127 100644
--- a/addon/AzerothKart/ScoreSync.lua
+++ b/addon/AzerothKart/ScoreSync.lua
@@ -6,8 +6,10 @@ local Sync = {PREFIX="AZKSCR1", MAX_BYTES=240, MAX_PEERS=32, SEND_INTERVAL=1,
     HELLO_INTERVAL=60, REQUEST_TIMEOUT=120, MAX_ROWS=50}
 AK.ScoreSync = Sync
 local courseIds={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
-local courseCodes={"O","M","S","I","D","R","U"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library","scarlet_armory","scarlet_cathedral"}
+local courseCodes={"O","M","S","I","D","R","U","T","G","L","A","C"}
+local BOARDS=#courseIds
 local courseToCode,codeToCourse={},{}
 for i,id in ipairs(courseIds) do courseToCode[id],codeToCourse[courseCodes[i]]=courseCodes[i],id end
 local kartIds={"goblin_mortar_trike","steam_tank","dwarven_biker","dwarf_car",
@@ -59,7 +61,7 @@ function Sync.encode(message)
         and integer(message.hash,0,4294967295) and integer(message.count,0,Sync.MAX_ROWS) then
         text=table.concat({"1 E",message.code,decimal(message.hash),decimal(message.count)}," ")
     elseif message.kind=="HELLO" and integer(message.physicsVersion,1,2147483647)
-        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,7)==7 then
+        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,BOARDS)==BOARDS then
         local parts={"1 H",decimal(message.physicsVersion),decimal(message.catalogHash)}
         for _,value in ipairs(message.hashes) do
             if not integer(value,0,4294967295) then return nil,"hash" end
@@ -106,10 +108,10 @@ function Sync.decode(payload)
         if codeToCourse[code] and stamp and n then return {kind="END",code=code,hash=stamp,count=n} end
     elseif tag=="H" then
         local p={};for field in rest:gmatch("[^ ]+") do p[#p+1]=field end
-        if #p~=9 or table.concat(p," ")~=rest then return nil,"hello" end
+        if #p~=BOARDS+2 or table.concat(p," ")~=rest then return nil,"hello" end
         local physics,catalog=number(p[1],1,2147483647),number(p[2],0,4294967295)
         local hashes={}
-        for i=1,7 do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
+        for i=1,BOARDS do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
         if physics and catalog then return {kind="HELLO",physicsVersion=physics,catalogHash=catalog,hashes=hashes} end
     end
     return nil,"message"
@@ -129,7 +131,7 @@ local function clock(s,now)
     s.now=now;return true
 end
 function Sync.new(options,now)
-    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,7)~=7 then return nil,"options" end
+    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,BOARDS)~=BOARDS then return nil,"options" end
     local store,writable=H.Load(options.store)
     if not writable then return nil,"store" end
     local s={name=H.NormalizeName(options.name),key=identity(options.name),contexts={},store=store,
diff --git a/tests/test_score_sharing.lua b/tests/test_score_sharing.lua
index c3baf88..ead3b9c 100644
--- a/tests/test_score_sharing.lua
+++ b/tests/test_score_sharing.lua
@@ -102,7 +102,7 @@ local function bus()
             return frame
         end
         using(client,function()
-            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Courses",
+            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Dungeon","ScarletCrusade","Courses",
                 "Physics","Highscores","SoloRecords","ScoreSync","ScoreDiscovery","ScoreSharing"}) do
                 assert(loadfile("addon/AzerothKart/"..module..".lua"))("AzerothKart",client.namespace)
             end
diff --git a/tests/test_score_sync.lua b/tests/test_score_sync.lua
index da12222..bc7b8b1 100644
--- a/tests/test_score_sync.lua
+++ b/tests/test_score_sync.lua
@@ -3,7 +3,8 @@ local AK={}
 local H=assert(loadfile("addon/AzerothKart/Highscores.lua"))("AzerothKart",AK)
 local S=assert(loadfile("addon/AzerothKart/ScoreSync.lua"))("AzerothKart",AK)
 local ids={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library","scarlet_armory","scarlet_cathedral"}
 local contexts={}
 for i,id in ipairs(ids) do contexts[i]={trackId=id,trackVersion=1,physicsVersion=11,
     lapCount=3,tickRate=60,rulesVersion=1} end
```

## Tests performed

The cloud ran Python 3.13 and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12 (SQLite 3.37.2) and Lupa 2.8.

| Command / check | Result |
|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 … --check` at `71c1b0b` | **CHECK PASS** for `ScarletCrusade.lua` and all eight pictures, byte-identical on both machines. Cathedral Background `79a0f38e…6551`, Preview `ee3f9160…2ee7`. Armory (Herod redrawn) Background `99189852…45cc`, Preview `115acf90…b131`. The Graveyard's (`753cc171…40a9`, `61e8843e…9b08`) and the Library's (`028c17cb…fd84`, `3a17d94a…fa01`) are unchanged. |
| The same, from the sheets' own rebuild commands | **CHECK PASS** on the developer machine for all four dungeons. A fresh folder was extracted with exactly the four sheets' `wc3casc.py` commands, read from the sheets, against the owner's install. The sprite cache started empty, so all 148 sprites were rendered there. |
| `python scripts/test_lua.py --runtime lua51 --tests <the 41 other modules>` | **PASS** on both machines (`dungeon`, `circuit`, `menu`, `ui` included). |
| `… --tests score_sharing` | **FAIL** on both machines, as expected: the score-sync blocker above. |
| The whole Lua 5.1 suite with the score-sync patch | **PASS**, 42 modules, on both machines. |
| `… --runtime lua54 --tests dungeon circuit menu ui presentation track checkpoints laps race solo_records highscores` | **PASS** on both machines. |
| `python -m unittest discover -s tests -p "test_*.py"` | **24 OK** in the cloud. On the developer machine 23 pass; `test_failed_write_rolls_back_and_connection_remains_usable` errors with SQLite 3.37.2, as before. That store and its test are untouched by this branch. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, twelve boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `git diff --check`; the docs' link anchors | Clean. |
| Review | The whole wing with the way through, plus nine follow-camera views (533 × 320 world units): the portal, the garden gate, the lower pool, the falls, the round pool, the door, the nave, the transept and the finish ([image](../art/tracks/scarlet_cathedral-review.png)). The Armory's review image is redrawn with the new Herod. |

**NOT RUN:**

- the client: the drive, the pools' feel and the slide round the round pool, the walls, the HUD, the look in the follow camera, loading the 1024 × 2048 picture, performance;
- any install;
- multiplayer;
- score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-cathedral-check-proposed-claudescarlet-cathedral) covers:

- the cup's four ready sprints, nothing coming soon, and the Track button's cycle;
- loading the picture;
- finding the way past the four gates;
- the pools: stopping at the drawn rims, sliding round the round pool;
- the solids and the walls;
- the gardens, the falls and the finish before the altar;
- the sprint HUD, results and board;
- the frame rate;
- the Armory's new Herod.

**A full client restart is needed**, because the files are new.

## PROGRESS ledger entry for the integrator (Scarlet Cathedral)

> ### 2026-10-26 ~09:40 CET — Claude / `claude/scarlet-cathedral`, Scarlet Cathedral
>
> - The Scarlet Crusade Cup's fourth and last dungeon sprint, Scarlet Cathedral, takes the coming-soon Monastery's place (`scarlet_cathedral`) and is selectable, from the wing's maps:
>   - the portal and the Chapel Gardens, round their pools and up beside the falls;
>   - the cathedral's door, the nave and the transept;
>   - the finish before the altar, where Mograine and Whitemane stand, as the owner chose.
>
>   Four gates, 24 rooms (one round), 46 solids (three pools, one round), one run of about 2,500 units, in a 1024 × 2048 world. Every course is now ready.
> - Proposed for Codex's review: round solids (`shape="disc"` on a solid) in `Dungeon.lua`, ADR 0020 addendum. The generator turns pools into solids of their shape; the painter adds water and a wooden parquet.
> - The Armory's Herod is now Dagren the Orcslayer in crimson; its data is unchanged.
> - `build_dungeon_tracks.py --check` PASS for all four dungeons, byte-identical in the cloud and on the developer machine, including from fresh extractions by the sheets' commands. The Graveyard and the Library are unchanged.
> - The Lua 5.1 suite PASS except `test_score_sharing`: `ScoreSync` expects seven courses. Codex's patch, now with the Cathedral's code, is in the handoff, and the whole suite passes with it on both machines.
> - Lua 5.4 subset PASS; catalogue check PASS (twelve boards); validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - **Blocker:** not installable until Codex's score-sync change lands, and round solids need review. **NOT RUN:** the client; install.

## Commits, push and workspace (Scarlet Cathedral)

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/scarlet-cathedral`, from `claude/scarlet-armory` `559cc4f`. |
| Commits | `983f4e2` (the reservation), `71c1b0b` (Scarlet Cathedral: round solids, layout, painter, generator, data, pictures, Herod, catalogue, menu, tests, docs), then this handoff. |
| Push | Owner only. Push the four unpublished branches; each contains the one before: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-library claude/drive-fixes claude/scarlet-armory claude/scarlet-cathedral` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- As before, commits are made in a cloud clone and moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- The developer machine's worktree moved from `claude/scarlet-armory` to `claude/scarlet-cathedral` with a plain checkout; the fast-forward ran normally. No lock or temporary files were left.
- The Cathedral's Warcraft III files were extracted on the developer machine into check folders outside the repository, with the sheets' commands. Extracted files stay outside Git.
- A temporary archive of candidate models (`local-artifacts/scc-wc3.tgz`), made in this session to carry them to the cloud, was removed once it had been used. Nothing else was deleted.
- The worktree is clean apart from the untracked `Claude outputs/` folder, where the review images are.

## Next

1. **The owner:**
   - look at the review image;
   - say whether the gardens, the pools and the finish feel right;
   - push the four branches.
2. **Codex:**
   - review round solids (ADR 0020's fourth addendum) with the earlier sprint rules and round rooms;
   - apply the score-sync change, or its own version of it;
   - integrate the Library, the drive fixes, the Armory and the Cathedral, regenerate the catalogue on the integrated tree, then make a coordinated install with a full client restart.
3. **The owner:** the client checks, above all the pools and the finish before the altar.
4. **Claude:** the Scarlet Crusade Cup is complete. Next is whatever the owner asks; the client run's findings come first.

# Previous: Scarlet Armory

Prepared 2026-10-26 at about 02:50 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** `claude/drive-fixes` `fb8b296`. Thunder Bluff and the Graveyard are integrated on Codex's `codex/claude-courses-integration` and installed. The Library and the drive fixes are not integrated yet, so this branch carries them. No Codex branch has moved since the drive fixes' handoff.

**Branch:** `claude/scarlet-armory`, with these commits:

- `0e35c44`: the reservation;
- `7d297df`: Scarlet Armory;
- this handoff.

> **Do not install this branch on its own.** It descends from Claude's branches, not from Codex's integration, so its `ScoreSync` still expects seven courses and does not start with eleven selectable. Codex's integration already derives the counts and has the codes `T` and `G`; the Library needs `L` and the Armory `A`, as in [the patch below](#needs-codex-score-sync-learns-the-armory).

## Owner instructions

He sent four images:

- the Armory's in-game map;
- a battle map of the wing (Sanctum of Maps);
- a screenshot of the Training Grounds: a grass yard with stepping stones, archery targets and training dummies inside an arcade;
- a screenshot of the Hall of Champions: a round hall, statues round its upper floor, a ring of stairs down to a red arena with a gold diamond.

He wrote: "Sweet. In the meantime let's get to work on Scarlet Armory. Image 3 is the training grounds area. Final room is the iconic round room with stairs leading down to herod (image 4). Same style. Free driving through the whole map. The Training grounds is the only outside you see on this map."

Asked where the finish line goes, he chose **"Down at Herod"**: the karts come in at the top of the Hall of Champions, drive down its ring of stairs and finish on a line across the hall's middle, beside Herod.

The standing instructions hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`0e35c44`) held, with one addition: the gate check in `scripts/build_dungeon_tracks.py`, Claude's generator, which the reservation did not list.

- **Scripts:**
  - `scripts/dungeon_layouts.py`: the Armory section (`SA_*`, `SCARLET_ARMORY`);
  - `scripts/dungeon_paint.py`: stairs bands and a gold lozenge in `rings`, `stairs` as a list with an `axis`, `paint_stones`, and `paint_kerbs` taking the lawn's style name (`lawn`);
  - `scripts/build_dungeon_tracks.py`: the floor just past a gate is checked all along it, not only at its middle.

  The Graveyard's and the Library's data and pictures are byte for byte unchanged.
- **Generated:** `ScarletCrusade.lua` gains the Armory's entry, the others unchanged. New: `addon/AzerothKart/Assets/Tracks/ScarletArmory/Background.tga` (2048×2048, 16,777,234 bytes) and `Preview.tga` (512×512, 1,048,594 bytes).
- **Shared:**
  - `Courses.lua`: Scarlet Armory is selectable; only the Monastery stays `soon`;
  - `services/leaderboard/catalog.json` (generated): eleven boards;
  - `scripts/validate_project.py`: the Armory's required files.
- **`Menu.lua`:** the Armory's track copy and its square preview cell.
- **Tests:**
  - `tests/test_dungeon.lua`: the cup's ready courses and Track cycle, and the Armory's catalogue entry, surfaces, round hall, finish, route walk, launch and solids;
  - `tests/test_circuit.lua`: the coming-soon count and the Track cycle;
  - `tests/test_menu.lua`: the Track cycle, the Scarlet cup's rows, the square preview, the Armory's sprint board.

  `test_ui.lua` is unchanged: the counts stay 90/167/136.
- **Docs:**
  - new: the [track sheet](../art/tracks/scarlet-armory.md), with its overview, review image and sources list;
  - updated: ADR 0020 (a third addendum), `API_CONTRACTS.md`, `TRACKS.md`, `README.md`, `ASSETS.md`, `INDEX.md`, `ASSET_SOURCES.md`, `CHANGELOG.md`, `TEST_PLAN.md` and `tests/MANUAL_CLIENT_CHECKLIST.md`.

There is no change to `Dungeon.lua`, `Race`, `SoloRecords`, physics, input, timing, networking, `Circuit` or `UI.lua`. `ScoreSync` is changed only as a proposal. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-armory).

## Delivered

![The way through and nine follow-camera views](../art/tracks/scarlet_armory-review.png)

Scarlet Armory, the third dungeon sprint. The [track sheet](../art/tracks/scarlet-armory.md) has the full record.

- **The way through**, from the wing's maps:
  1. The grid stands at the portal, between two Scarlet guards, facing east along the entrance hall. A red runner leads east and north to the first gate, *Training Grounds*, in its door.
  2. The Training Grounds: four roofed, kerbed stone walks round the one open yard. The yard has grass with stepping stones, the arcade's columns (open in the middle of each side), four archery targets, four training dummies, hay and a bush.
  3. Stairs up from the north walk, with the second gate, *Footman's Armory*, on them.
  4. The Footman's Armory, round its two great pillars, then out by its east side room. Stairs up from there, with the third gate, *Crusader's Armory*, on them, lead to the Crusader's side room.
  5. West through the Crusader's Armory, out of its north-west corner, north, then east along the long hall to the fourth gate, *Hall of Champions*, in its door.
  6. Down the round hall's ring of stairs to the finish, *Herod*: the chequered line across the hall's middle, through Herod in the arena. He blocks, so the karts cross either side of him.
- **Size:**
  - 2048 × 2048 world units;
  - 26 rooms (the yard is grass; the Hall of Champions is round) and 38 solids;
  - about 4,200 units from the portal to the finish along the reviewed route.
- **Free driving:** every room on the way is open to the karts, the armories' aisles and side rooms, the long hall's east end and the round hall's upper floor included. None is a dead end the way must enter.
- **The look:**
  - the yard under the Library's green-tinged night sky;
  - the armories: armour stands down the side walls, weapon racks face on along the north walls, a forge and an anvil, a table, a cart, crates, red mats and Scarlet footmen;
  - the Hall of Champions: four champions' statues and a Scarlet banner round its north, the ring of stairs down to a red arena with a gold ring and a quartered gold lozenge, candles, and Reforged's Renault Mograine as Herod.

## Decisions for review

1. **The way, from the two maps.** He drew no route this time. The way follows the wing's own order on its maps: the Training Grounds, the Footman's Armory, the Crusader's Armory and the Hall of Champions. The maps' octagonal pillars are two great square pillars in each armory. Halls are 120 to 130 units wide, as in the Library.
2. **The finish through Herod**, as he chose. Herod is solid on the line. The generator used to check the floor just past a gate only at its middle, which Herod covers; it now checks all along the gate (ADR 0020's third addendum). The runtime is unchanged.
3. **The Hall of Champions: 175 in radius, low in the world.** The camera stops at the world's edge, so at the finish the hall's north wall is the top of the screen. At 190 units the wall's face and the north statues ran off the 2048-unit picture; at 175, with its centre 27 units lower, they are drawn whole. The door and the long hall are unchanged.
4. **Herod's stand-in.** Reforged has no Herod. Renault Mograine's boss model, a crimson-armoured Scarlet hero, stands in for him.
5. **The yard is all grass.** The stepping stones are paint; the whole yard inside the walks slows the karts. Making the stones stone would take a room per stone. The client check asks whether they read as paint.
6. **Racks face on only against north walls.** Seen from above, a rack against a side wall is end on, a stick. So weapon racks stand face on along the north walls, and armour stands, whose armour shows in profile, line the side walls.
7. **Statues round the north only**, as the Library's shelves: on the south wall they would lean out over the floor.
8. **Flat stairs.** The stairs are painted on a flat floor, as in the Graveyard.

## Needs Codex: score sync learns the Armory

**Problem:** as for the Library, now with eleven courses. `Sync.new` returns `nil,"options"` and the sync never starts; `test_score_sharing` fails; local saving is unaffected.

**Proposed patch** (Codex's decision; not applied; these are Codex's files). It supersedes [the Library's](#needs-codex-score-sync-learns-the-library):

- codes `T` for `thunder_bluff_skyway`, `G` for `scarlet_graveyard`, `L` for `scarlet_library` and `A` for `scarlet_armory`;
- `BOARDS = #courseIds` in place of the literal 7;
- a HELLO with one board hash per course: thirteen fields, at most 146 bytes, under the 240-byte limit;
- `test_score_sync`'s ids gain the four courses;
- `test_score_sharing`'s module list gains `Dungeon` and `ScarletCrusade`.

On Codex's integration, which already derives the counts and has `T` and `G`, the change is the codes `L` and `A`.

**Tested:** `git apply --check` passes on `7d297df`. With the patch, the whole Lua 5.1 suite passes on a copy of `7d297df`, on both machines: 42 modules, `test_score_sync` and `test_score_sharing` included.

```diff
diff --git a/addon/AzerothKart/ScoreSync.lua b/addon/AzerothKart/ScoreSync.lua
index 14107ae..330c758 100644
--- a/addon/AzerothKart/ScoreSync.lua
+++ b/addon/AzerothKart/ScoreSync.lua
@@ -6,8 +6,10 @@ local Sync = {PREFIX="AZKSCR1", MAX_BYTES=240, MAX_PEERS=32, SEND_INTERVAL=1,
     HELLO_INTERVAL=60, REQUEST_TIMEOUT=120, MAX_ROWS=50}
 AK.ScoreSync = Sync
 local courseIds={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
-local courseCodes={"O","M","S","I","D","R","U"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library","scarlet_armory"}
+local courseCodes={"O","M","S","I","D","R","U","T","G","L","A"}
+local BOARDS=#courseIds
 local courseToCode,codeToCourse={},{}
 for i,id in ipairs(courseIds) do courseToCode[id],codeToCourse[courseCodes[i]]=courseCodes[i],id end
 local kartIds={"goblin_mortar_trike","steam_tank","dwarven_biker","dwarf_car",
@@ -59,7 +61,7 @@ function Sync.encode(message)
         and integer(message.hash,0,4294967295) and integer(message.count,0,Sync.MAX_ROWS) then
         text=table.concat({"1 E",message.code,decimal(message.hash),decimal(message.count)}," ")
     elseif message.kind=="HELLO" and integer(message.physicsVersion,1,2147483647)
-        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,7)==7 then
+        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,BOARDS)==BOARDS then
         local parts={"1 H",decimal(message.physicsVersion),decimal(message.catalogHash)}
         for _,value in ipairs(message.hashes) do
             if not integer(value,0,4294967295) then return nil,"hash" end
@@ -106,10 +108,10 @@ function Sync.decode(payload)
         if codeToCourse[code] and stamp and n then return {kind="END",code=code,hash=stamp,count=n} end
     elseif tag=="H" then
         local p={};for field in rest:gmatch("[^ ]+") do p[#p+1]=field end
-        if #p~=9 or table.concat(p," ")~=rest then return nil,"hello" end
+        if #p~=BOARDS+2 or table.concat(p," ")~=rest then return nil,"hello" end
         local physics,catalog=number(p[1],1,2147483647),number(p[2],0,4294967295)
         local hashes={}
-        for i=1,7 do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
+        for i=1,BOARDS do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
         if physics and catalog then return {kind="HELLO",physicsVersion=physics,catalogHash=catalog,hashes=hashes} end
     end
     return nil,"message"
@@ -129,7 +131,7 @@ local function clock(s,now)
     s.now=now;return true
 end
 function Sync.new(options,now)
-    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,7)~=7 then return nil,"options" end
+    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,BOARDS)~=BOARDS then return nil,"options" end
     local store,writable=H.Load(options.store)
     if not writable then return nil,"store" end
     local s={name=H.NormalizeName(options.name),key=identity(options.name),contexts={},store=store,
diff --git a/tests/test_score_sharing.lua b/tests/test_score_sharing.lua
index c3baf88..ead3b9c 100644
--- a/tests/test_score_sharing.lua
+++ b/tests/test_score_sharing.lua
@@ -102,7 +102,7 @@ local function bus()
             return frame
         end
         using(client,function()
-            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Courses",
+            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Dungeon","ScarletCrusade","Courses",
                 "Physics","Highscores","SoloRecords","ScoreSync","ScoreDiscovery","ScoreSharing"}) do
                 assert(loadfile("addon/AzerothKart/"..module..".lua"))("AzerothKart",client.namespace)
             end
diff --git a/tests/test_score_sync.lua b/tests/test_score_sync.lua
index da12222..eccb958 100644
--- a/tests/test_score_sync.lua
+++ b/tests/test_score_sync.lua
@@ -3,7 +3,8 @@ local AK={}
 local H=assert(loadfile("addon/AzerothKart/Highscores.lua"))("AzerothKart",AK)
 local S=assert(loadfile("addon/AzerothKart/ScoreSync.lua"))("AzerothKart",AK)
 local ids={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library","scarlet_armory"}
 local contexts={}
 for i,id in ipairs(ids) do contexts[i]={trackId=id,trackVersion=1,physicsVersion=11,
     lapCount=3,tickRate=60,rulesVersion=1} end
```

## Tests performed

The cloud ran Python 3.13 and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12 (SQLite 3.37.2) and Lupa 2.8.

| Command / check | Result |
|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 … --check` at `7d297df` | **CHECK PASS** for `ScarletCrusade.lua` and all six pictures, byte-identical on both machines. Armory Background `6a2b0ced…a025`, Preview `9df589ba…d8cd`. The Graveyard's (`753cc171…40a9`, `61e8843e…9b08`) and the Library's (`028c17cb…fd84`, `3a17d94a…fa01`) are unchanged. |
| The same, from the sheets' own rebuild commands | **CHECK PASS** on the developer machine for all three dungeons. A fresh folder was extracted with exactly the Graveyard's, the Library's and the Armory's `wc3casc.py` commands, read from their sheets, against the owner's install. The sprite cache started empty, so all 129 sprites were rendered there. |
| `python scripts/test_lua.py --runtime lua51 --tests <the 41 other modules>` | **PASS** on both machines (`dungeon`, `circuit`, `menu`, `ui` included). |
| `… --tests score_sharing` | **FAIL** on both machines, as expected: the score-sync blocker above. |
| The whole Lua 5.1 suite with the score-sync patch | **PASS**, 42 modules, on both machines. |
| `… --runtime lua54 --tests dungeon circuit menu ui presentation track checkpoints laps race solo_records highscores` | **PASS** on both machines. |
| `python -m unittest discover -s tests -p "test_*.py"` | **24 OK** in the cloud. On the developer machine 23 pass; `test_failed_write_rolls_back_and_connection_remains_usable` errors with SQLite 3.37.2, as before. That store and its test are untouched by this branch. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, eleven boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `git diff --check`; the docs' link anchors | Clean. |
| Review | The whole floor with the way through, plus nine follow-camera views (533 × 320 world units): the portal, the Training Grounds, the stairs, both armories, the stairs between them, the long hall, the round hall's door and the finish ([image](../art/tracks/scarlet_armory-review.png)). |

**NOT RUN:**

- the client: the drive, the finish beside Herod, the walls and the round wall, the yard, the HUD, the look in the follow camera, loading the 2048 × 2048 picture, performance;
- any install;
- multiplayer;
- score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-armory-check-proposed-claudescarlet-armory) covers:

- the cup's three ready sprints and the Track button's cycle;
- loading the picture;
- finding the way past the five gates;
- the yard's grass and stepping stones;
- the solids and the walls;
- the Hall of Champions: its stairs, its wall and the finish beside Herod;
- the sprint HUD, results and board;
- the frame rate.

**A full client restart is needed**, because the files are new.

## PROGRESS ledger entry for the integrator (Scarlet Armory)

> ### 2026-10-26 ~02:50 CET — Claude / `claude/scarlet-armory`, Scarlet Armory
>
> - The Scarlet Crusade Cup's third dungeon sprint, Scarlet Armory, is selectable, from the wing's maps:
>   - the portal and the Training Grounds, the one open yard;
>   - the Footman's and the Crusader's Armories;
>   - the long hall;
>   - the round Hall of Champions, down its stairs to the finish beside Herod, as the owner chose.
>
>   Five gates, 26 rooms (one round), 38 solids, one run of about 4,200 units.
> - The generator checks the floor past a gate all along it, so Herod can stand on the finish; the painter adds round stairs, a lozenge, north-climbing stairs and stepping stones. The Graveyard's and the Library's outputs are byte-identical.
> - `build_dungeon_tracks.py --check` PASS for all three dungeons, byte-identical in the cloud and on the developer machine, including from fresh extractions by the sheets' commands.
> - The Lua 5.1 suite PASS except `test_score_sharing`: `ScoreSync` expects seven courses. Codex's patch, now with the Armory's code, is in the handoff, and the whole suite passes with it on both machines.
> - Lua 5.4 subset PASS; catalogue check PASS (eleven boards); validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - **Blocker:** not installable until Codex's score-sync change lands. **NOT RUN:** the client; install.

## Commits, push and workspace (Scarlet Armory)

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/scarlet-armory`, from `claude/drive-fixes` `fb8b296`. |
| Commits | `0e35c44` (the reservation), `7d297df` (Scarlet Armory: layout, painter, generator check, data, pictures, catalogue, menu, tests, docs), then this handoff. |
| Push | Owner only. Push the three unpublished branches; each contains the one before: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-library claude/drive-fixes claude/scarlet-armory` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- As before, commits are made in a cloud clone and moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- The developer machine's worktree moved from `claude/drive-fixes` to `claude/scarlet-armory` with a plain checkout; the fast-forward ran normally. No lock or temporary files were left.
- The Armory's Warcraft III files were extracted on the developer machine into a check folder outside the repository, with the three sheets' commands. Extracted files stay outside Git.
- The worktree is clean apart from the untracked `Claude outputs/` folder, where the review images are.

## Next

1. **The owner:**
   - look at the review image;
   - say whether the way through, the yard and the Hall of Champions feel right;
   - push the three branches.
2. **Codex:** review and integrate the Library, the drive fixes and the Armory, with the score codes `L` and `A`. Regenerate the catalogue on the integrated tree, then make a coordinated install with a full client restart.
3. **The owner:** the client checks, above all the finish beside Herod and the round hall's stairs.
4. **Claude:** the Scarlet Monastery (the Cathedral), the cup's last course. It needs the owner's map of the wing, or his route, and his choice of the finish.

# Previous: fixes from the owner's client run

Prepared 2026-10-26 at about 00:40 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** `claude/scarlet-library` `8b09309`. Thunder Bluff and the Graveyard are integrated on Codex's `codex/claude-courses-integration` (`b98296c`) and installed (runtime `c9ebf03`). The Library is not integrated yet, so this branch carries it.

**Branch:** `claude/drive-fixes`, with these commits:

- `acb78fa`: the reservation;
- `ad868c2`: the fixes;
- this handoff.

> **Do not install this branch on its own.** It descends from Claude's branches, not from Codex's integration, so its `ScoreSync` still expects seven courses and does not start with ten selectable. Codex's integration already derives the counts and has the codes `T` and `G`; the Library needs `L`, as in [the Library's patch](#needs-codex-score-sync-learns-the-library).

## Owner instructions

He drove the installed build and sent five screenshots from his client. He wrote: "Codex is working on it. fix invisible wall at infront of kart on image 1 and 2. remove object under kart on image 3 and 4. image 5 shows the startline of thunderbluff - arrow is not in the picture, so it's literally impossible and pretty unexpected having to take a left turn at the start."

- **Images 1 and 2:** Scarlet Graveyard, gates 1/3, the kart stopped at the Chamber of Atonement's west side, beside the skull piles.
- **Images 3 and 4:** Scarlet Graveyard, gates 2/3: the kart over an object at the head of the stairs, and over a ghost on the cloister's path.
- **Image 5:** Thunder Bluff Skyway at GO, on the road in from the lift.

The standing instructions hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## What was wrong

- **The invisible wall** (images 1 and 2). The chamber's west wing (x 1340 to 1680) ran right up to the west hall (x 1180 to 1340). The picture painted one floor across the join. Each room's kart floor is its rectangle less 18 units, so the karts' floors stopped 36 units apart there, joined only through the west door (y 440 to 560). North and south of the door a kart stopped in what looked like open floor. The chamber's east side has 40 units of wall between the wing and the hall; the west side had none.
- **Objects under the kart** (images 3 and 4). The armour rack at (1190, 650) stood on the stairs' floor and the ghost at (840, 600) on the path, and neither was solid. The generator had no rule against it: 17 of the Graveyard's props drew their bodies more than 3 units onto the karts' floor, and 71 of the Library's.
- **Thunder Bluff's start** (image 5). The follow camera (800 × 480 at 1.5 pixels a unit, 60 units' look-ahead) showed world y 577 to 897 at GO. The start sign's base stood at y 870 and its board above it, up to y 948, so only the post's foot was in view. The road from the lift and the loop's south side make one straight road east, which is the wrong way; the course turned left about 100 units ahead. The board came into view only after the kart had gained 50 units northward, which at its heading meant passing the junction. The other cities' junctions lie further from their grids; none of their starts has been reported.

## Scope (reserved and changed)

The reservation (`acb78fa`) held:

- **Scripts:**
  - `scripts/dungeon_layouts.py`: the Graveyard's chamber wing and props, version 2; the Library's props;
  - `scripts/build_dungeon_tracks.py`: `painted_floor`, `hidden_walls` and their check in `validate_geometry`;
  - `scripts/dungeon_paint.py`: `check_props`, run before the models are painted;
  - `scripts/city_layouts.py`: Thunder Bluff's grid (`along_loop`) and version 2, and comments.
- **Generated:**
  - `ScarletCrusade.lua`, the two dungeons' pictures, overviews and sources lists;
  - Thunder Bluff's entry in `CapitalCities.lua` (version and spawn only);
  - `services/leaderboard/catalog.json`;
  - the three review images.
- **Tests:** `tests/test_dungeon.lua` (the chamber's door, the Library's lawn point); `tests/test_circuit.lua` (Thunder Bluff's version and grid).
- **Docs:** the three track sheets, ADR 0020 (a second addendum), `API_CONTRACTS.md`, `TRACKS.md`, `TEST_PLAN.md`, `CHANGELOG.md`, `README.md`, `ASSET_SOURCES.md`, `tests/MANUAL_CLIENT_CHECKLIST.md` and this handoff.

There is no change to `Dungeon.lua`, `Circuit.lua`, `Race`, `SoloRecords`, physics, input, timing, networking, `UI.lua`, `Menu.lua`, `Courses.lua` or any Codex-owned file. `docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-drive-fixes).

## Delivered

- **Scarlet Graveyard version 2:**
  - The chamber's west wing starts at x 1360, so 20 units of wall stand either side of the west door, painted with a face north of the door. The door is the way west, as on the chamber's east side. The karts' collision there is as before; the picture now shows it.
  - The armour rack stands in the corner at the head of the stairs, off the steps. The ghost on the path is gone.
  - The two ghosts on the lawns, the sitting corpse and the four stone benches are solid: 59 solids, from 52.
  - Moved back against the walls: the skull piles (two to the wing's new corners), the banners by the stairs, the iron maiden, the weapons, the tomb's skull piles and a brazier.
  - A torch now hangs on the west hall's new east wall.
  - The route, the gates and the spawn are unchanged.
- **Scarlet Library** (still version 1, never installed):
  - solid: the courtyard's eight bushes, the kennel's two cages, its rib cage by the east wall, a heap of hay and two bales, and four candle stands round Doan (65 solids, from 47);
  - gone: the courtyard's six flowers, the hay and rib cage by Loksey, the south walk's two torches (they leaned out over the floor), and the round library's three southern shelves and two southern banners;
  - moved back against the walls: the kennel's skull pile, hay, weapons and trough; the gallery's chests, rack and braziers; the Athenaeum's shelves and candles; the round library's eastern and western shelves; the long hall's banners. The last hall's second banner moves from the doorway to the wall beside it.
- **Thunder Bluff Skyway version 2:**
  - The grid stands on the loop at the foot of the Lower Rise's west side, 70 units past the junction, heading 97°, facing up the west side. The finish line is 75 units ahead along the line, and the start sign is in view on the right.
  - The race starts straight on. The first crossing of the finish line counts nothing, as before, and lap 1 is a full loop plus the 75 units.
  - The road from the lift still joins behind the grid; it is drivable but unused.
  - The picture is byte for byte the same; only `spawn` and `version` change in `CapitalCities.lua`.
- **The generator's rules:**
  - `hidden_walls`: along every edge of the kart centre's floor where no other room's floor runs on, the picture's masonry must lie within the inset plus 3 units, measured square (the kart's clearance is square). Doorways' corners pass; abutting rooms fail.
  - `check_props`: a model that is not solid may not draw its body (not its shadow) more than 3 units onto the kart centre's floor, where a solid's grown box counts as off the floor.
- **Scores:** both changed courses are version 2, so their boards start afresh and version 1 times stay saved under version 1. The catalogue is regenerated: ten boards.

The before-and-after sheet sent to the owner is in the developer machine's `Claude outputs/` folder: the chamber's west side, the stairs, the path and Thunder Bluff's GO, each before and after, at the follow camera's scale.

## Decisions for review

- **A wall, not an open floor, at the chamber.** Opening the floor from the chamber into the west hall would also remove the invisible wall. A wall either side of the door keeps the chamber a room, as on its east side. Reversing it is one room edge.
- **Thunder Bluff's grid on the loop.** The other remedies were a board in view at GO (no spot beyond the walls shows the 82-unit-tall sign there) or arrows painted on the road. Both keep a hard left at the start, which the owner called "pretty unexpected". The alternative that keeps his X: reshape the lift road to curve into the west side, so straight on is the way. That is a bigger layout change, so Claude did not make it.
- **Solid, not removed:** scenery on the floor blocks, as the zombie and skeleton already did. The path's ghost alone is removed, because a solid ghost would block the path.
- **Not checked:** solids' leaned tops. A column or tree drawn north of its base can still pass under the kart, which cannot drive into its foot.

## Needs Codex

1. **Review and integrate** `claude/drive-fixes` with the Library. Expect the same conflicts as the Library alone: Claude's branches still carry Test Oval in `Courses.lua` and in the menu and circuit tests, which Codex retired.
2. **Score sync:** add the Library's `L` to Codex's derived `ScoreSync` (the patch is [below](#needs-codex-score-sync-learns-the-library)).
3. **The catalogue:** regenerate it on the integrated tree: Thunder Bluff 2, Graveyard 2, Library 1.
4. **Multiplayer:** Thunder Bluff version 2 moves only the spawn. `RaceGrid.pose` stands its two karts 18 units either side of it, both on the road. Peers need the same version.
5. **Rebuilding the dungeons:** Codex's review ran `build_dungeon_tracks.py --wc3 .`, which stops on `herobloodelf.mdx`, because the repository root is not an extraction. Run the sheets' `wc3casc.py` commands into a folder and pass that folder as `--wc3`.

## Tests performed

The cloud ran Python 3.13.16 (SQLite 3.45.1) and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12 (SQLite 3.37.2) and Lupa 2.8, with its own Warcraft III extraction and sprite cache.

| Command / check | Result |
|---|---|
| The new rules on the old layouts | `hidden_walls` flagged the Graveyard's version 1 at x 1322 to 1358, y 441 to 598: the floors in images 1 and 2, and nowhere else. The prop rule flagged 17 Graveyard props (the armour rack and the path's ghost among them) and 71 Library props. |
| `python scripts/build_dungeon_tracks.py --wc3 … --check` at `ad868c2` | **CHECK PASS** for `ScarletCrusade.lua` and all four pictures, byte-identical on both machines. Graveyard Background `753cc171…40a9`, Preview `61e8843e…9b08`; Library Background `028c17cb…fd84`, Preview `3a17d94a…fa01`. |
| `python scripts/build_city_tracks.py --wc3 … --check` | **CHECK PASS** for all six cities in the cloud, and for Thunder Bluff on the developer machine. Every city's picture is byte-identical; only Thunder Bluff's version and spawn changed in `CapitalCities.lua`. |
| `python scripts/test_lua.py --runtime lua51 --tests <the 41 other modules>` | **PASS** on both machines. |
| `… --tests score_sharing` | **FAIL** as expected (the score-sync blocker). The whole Lua 5.1 suite with the score-sync patch: **PASS**, 42 modules, on a worktree of `ad868c2` (cloud). |
| `… --runtime lua54 --tests dungeon circuit menu ui …` | **PASS** on both machines. |
| `python -m unittest discover -s tests -p "test_*.py"` | **24 OK** in the cloud. On the developer machine 23 pass. `test_failed_write_rolls_back_and_connection_remains_usable` errors there with SQLite 3.37.2 ("not authorized" after its simulated failed write). That store and its test are untouched by this branch and use a fixed Test Oval context. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, ten boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `git diff --check`; the docs' link anchors | Clean. |
| Review | The three review images regenerated; Thunder Bluff's first view is now the grid's. Follow-camera crops before and after each fix, as described above. |

**NOT RUN:**

- the client: the chamber's wall, the stairs and the path, Thunder Bluff's start and each lap's turn at the junction, the new solids' feel;
- any install;
- multiplayer;
- score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-drive-fixes-check-proposed-claudedrive-fixes) covers:

- the chamber's west wall and door;
- nothing under the kart on the stairs and the path, and the new solids;
- Thunder Bluff's GO and each lap's turn at the junction;
- the version 2 boards;
- the Library's solids, once it is installed.

## PROGRESS ledger entry for the integrator (drive fixes)

> ### 2026-10-26 ~00:40 CET — Claude / `claude/drive-fixes`, fixes from the owner's client run
>
> - Scarlet Graveyard version 2: a wall either side of the Chamber of Atonement's west door, where the floors met unpainted (the owner's invisible wall). Nothing non-solid stands on the karts' floor: the armour rack moves off the stairs, the path's ghost goes, and the lawn ghosts, the corpse and the benches block (59 solids).
> - Scarlet Library (not installed, still version 1): the same rule; 65 solids.
> - The generator refuses both faults: `hidden_walls` (painted masonry within the inset plus 3 wherever the karts' floor ends) and `check_props` (no non-solid body more than 3 units onto the floor).
> - Thunder Bluff version 2: the grid stands on the loop at the foot of the west side, facing up it, the finish ahead and the start sign in view; the picture is unchanged.
> - Dungeon and city `--check` PASS, byte-identical on both machines; Lua 5.1 41 modules PASS (score sharing needs the known score-sync change; with it, 42 PASS); Lua 5.4 subset PASS; catalogue PASS (ten boards).
> - **NOT RUN:** the client; install.

## Commits, push and workspace (drive fixes)

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/drive-fixes`, from `claude/scarlet-library` `8b09309`. |
| Commits | `acb78fa` (the reservation), `ad868c2` (the fixes: layouts, generator rules, data, pictures, catalogue, tests, docs), then this handoff. |
| Push | Owner only. Codex's review says `claude/thunder-bluff` and `claude/scarlet-graveyard` are published; push the other two, the second containing the first: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/scarlet-library claude/drive-fixes` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- As before, commits are made in a cloud clone and moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- The developer machine's worktree moved from `claude/scarlet-library` to `claude/drive-fixes` with a plain checkout; no lock or temporary files were left.
- The worktree is clean apart from the untracked `Claude outputs/` folder, where the review images are.

## Next

1. **The owner:** look at the before-and-after sheet, then push the two branches.
2. **Codex:** review and integrate `claude/drive-fixes` with the Library and its score code, then make a coordinated install. The Library's files are new, so the client needs a full restart.
3. **The owner:** the client checks, above all the chamber's west side and Thunder Bluff's start.
4. **Claude:** Scarlet Armory next, then the Monastery. Each needs the owner's map of the wing with his route.

# Previous: Scarlet Library

Prepared 2026-10-25 at about 23:25 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** `claude/scarlet-graveyard` `1bc3ac8`. Thunder Bluff and Scarlet Graveyard are not integrated yet, so this branch carries both; their handoffs follow [below](#previous-scarlet-graveyard).

**Branch:** `claude/scarlet-library`, with these commits:

- `b56d227`: the reservation;
- `362d415`: Scarlet Library;
- `fa75cf4`: dungeon builds keep one model's decoded textures at a time;
- this handoff.

> **Do not install this branch on its own.** As for Thunder Bluff and the Graveyard, `ScoreSync` expects exactly seven courses. With ten selectable it does not start, and community score sharing stops for every course; local saving is unaffected. The [patch below](#needs-codex-score-sync-learns-the-library) covers all three new courses.

## Owner instructions

"Scarlet Library. Everything is inside except the first courtyard with the fountain/statue in the middle, everything else is inside - ending in the iconic round library."

He sent three images:

- his map of the Library wing (MapsForTanks) with his green route, two red lines and "END!";
- a screenshot of the Huntsman's Cloister's courtyard;
- a screenshot of Arcanist Doan's round library.

His route:

1. From the portal ("!") north, east, then south down the long hall; a green line across it just past the turn.
2. Round the Huntsman's Cloister.
3. Into Houndmaster Loksey's room (1) across a red line, and back out.
4. North up the east hall into the Gallery of Treasures.
5. East through two columned halls, then south down the Athenaeum.
6. Through the last hall to the round library (2): "END!", at a red line across its door.

Nothing new was asked this time. His Graveyard choices hold: Claude's sprint rules for Codex's review, and lawns that slow while solid scenery blocks.

The standing instructions still hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`b56d227`) held. There is no change to `Race`, `SoloRecords`, physics, input, timing, networking, `Circuit` or `UI.lua`. `ScoreSync` is changed only as a proposal.

- **`addon/AzerothKart/Dungeon.lua`** (Claude's proposed module, not yet reviewed): round rooms, `shape="disc"`. The diff is [below](#needs-codex-review-of-round-rooms).
- **Generated:** `addon/AzerothKart/ScarletCrusade.lua` gains the Library's entry; the Graveyard's entry is unchanged. New: `addon/AzerothKart/Assets/Tracks/ScarletLibrary/Background.tga` (2048×2048, 16,777,234 bytes) and `Preview.tga` (512×512, 1,048,594 bytes).
- **Scripts:**
  - `scripts/dungeon_layouts.py`: `disc_room`, round-room-aware `on_floor`, and the Library section (`SL_*`, `SCARLET_LIBRARY`);
  - `scripts/build_dungeon_tracks.py`: round rooms in `Floor`, the gap check and the data; a route crossing counts only across a gate's own segment; one model's decoded textures at a time;
  - `scripts/dungeon_paint.py`: round rooms in the masks, `paint_rings` (the round library's floor), the open sky's `moonlight` setting, one model's textures at a time;
  - `scripts/wc3render.py`: a new `forget_textures()` (the decoded-texture cache, cleared on request; nothing else changed, and the city builds do not call it).

  The Graveyard's data and pictures are byte for byte unchanged.
- **Shared:**
  - `Courses.lua`: Scarlet Library is selectable; the Armory and the Monastery stay `soon`;
  - `services/leaderboard/catalog.json` (generated): ten boards;
  - `scripts/validate_project.py`: the Library's required files.
- **`Menu.lua`:** the Library's track copy and its square preview cell.
- **Tests:**
  - `tests/test_dungeon.lua`: a rotunda (round rooms), and the Library's catalogue entry, surfaces, route walk, launch and solids;
  - `tests/test_circuit.lua`: the coming-soon count and the Track cycle;
  - `tests/test_menu.lua`: the Track cycle, the Scarlet cup's rows, the square preview, the Library's sprint board.

  `test_ui.lua` is unchanged: the counts stay 90/167/136.
- **Docs:**
  - new: the [track sheet](../art/tracks/scarlet-library.md), with its overview, review image and sources list;
  - updated: ADR 0020 (an addendum), `API_CONTRACTS.md`, `TRACKS.md`, `README.md`, `ASSETS.md`, `INDEX.md`, `ASSET_SOURCES.md`, `CHANGELOG.md`, `TEST_PLAN.md` and `tests/MANUAL_CLIENT_CHECKLIST.md`.

`docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-library).

## Delivered

![The way through and nine follow-camera views](../art/tracks/scarlet_library-review.png)

Scarlet Library, the second dungeon sprint. The [track sheet](../art/tracks/scarlet-library.md) has the full record.

- **The way through**, from his route:
  1. The grid stands at the portal, between two Scarlet guards, facing north.
  2. North and east, then south down the long hall on its red runner. The first gate, *Huntsman's Cloister*, is his green line.
  3. Round the Huntsman's Cloister: four roofed walks round the one open courtyard, with an arcade of columns open in the middle of each side. In the courtyard: lawn, kerbed stone paths, the statue fountain on its round court, four summer trees, Scarlet huntsmen and red hounds.
  4. Into Houndmaster Loksey's kennel across the second gate, *Houndmaster Loksey* (his red line), turn round by the houndmaster and his hounds, and back out.
  5. North up the east hall to the third gate, *Gallery of Treasures*, in the gallery's door.
  6. North through the gallery's treasure, east through two columned halls to the fourth gate, *Athenaeum*, then south down its bookshelves.
  7. Through the last hall to the finish, *Arcanist Doan*: the chequered line in the round library's door. Inside, Doan stands at his lectern on a gold ring and red carpet among the bookshelves.
- **Size:**
  - 2048 × 2048 world units;
  - 41 rooms and 47 solids;
  - about 6,200 units from the portal to the finish along the reviewed route, nearly three times the Graveyard.
- **Round rooms:** the round library and the fountain's court are true circles, painted and collided the same way.

## Decisions for review

1. **Karting scale, 2048 × 2048.** The map's rooms run in a long chain east to west, so halls are 120 to 140 units and doors 90 to 140. The layout keeps his plan: the long hall, the ring round the courtyard, the kennel to its south, the east hall, the gallery with its alcoves, the halls in a row, the Athenaeum and the round library below it. Some halls are narrower than the map draws them, to fit the width.
2. **Loksey's kennel, in and out, as drawn.** His gate spans the dead-end kennel, so it is unavoidable, and the karts cross it inward, turn and leave. Checkpoints count only the inward crossing. The kennel is 300 × 370 so a kart can turn round in it. Record in the client whether the hairpin is fair at speed.
3. **His green line is the first gate,** just past the start, as a start line.
4. **Round rooms** in `Dungeon.lua` (the ADR 0020 addendum). The owner called the round library iconic, and rectangles cannot give a circle. A round wall pushes the kart along the radius, so it slides round.
5. **The courtyard is drivable.** It is lawn, slow as the Graveyard's, with stone paths and the fountain's round court. Each side's arcade is open in the middle and columned elsewhere. The paths give no shortcut: across the courtyard is as long as round the walks.
6. **The generator's gate count** now uses a gate's own segment, as the runtime does. The Library's route passes beyond the ends of earlier gates; the Graveyard's result is unchanged.
7. **Memory:** the dungeon build drops decoded textures after each model. The Library's Reforged models would otherwise fill the developer machine's 3.9 GB. Outputs are byte for byte the same.

## Needs Codex: score sync learns the Library

**Problem:** as for Thunder Bluff and the Graveyard, now with ten courses. `Sync.new` returns `nil,"options"` and the sync never starts; `test_score_sharing` fails; local saving is unaffected.

**Proposed patch** (Codex's decision; not applied; these are Codex's files). It supersedes [the Graveyard's](#needs-codex-score-sync-learns-the-new-courses) and [Thunder Bluff's](#needs-codex-score-sync-learns-thunder-bluff):

- codes `T` for `thunder_bluff_skyway`, `G` for `scarlet_graveyard` and `L` for `scarlet_library`;
- `BOARDS = #courseIds` in place of the literal 7;
- a HELLO with one board hash per course: twelve fields, still far under the 240-byte limit;
- `test_score_sync`'s ids gain the three courses;
- `test_score_sharing`'s module list gains `Dungeon` and `ScarletCrusade`.

**Tested:** `git apply --check` passes on `fa75cf4`. With the patch, the whole Lua 5.1 suite passes on an archive of `fa75cf4` in the cloud: 42 modules, `test_score_sync` and `test_score_sharing` included.

```diff
diff --git a/addon/AzerothKart/ScoreSync.lua b/addon/AzerothKart/ScoreSync.lua
index 14107ae..08d9c66 100644
--- a/addon/AzerothKart/ScoreSync.lua
+++ b/addon/AzerothKart/ScoreSync.lua
@@ -6,8 +6,10 @@ local Sync = {PREFIX="AZKSCR1", MAX_BYTES=240, MAX_PEERS=32, SEND_INTERVAL=1,
     HELLO_INTERVAL=60, REQUEST_TIMEOUT=120, MAX_ROWS=50}
 AK.ScoreSync = Sync
 local courseIds={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
-local courseCodes={"O","M","S","I","D","R","U"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library"}
+local courseCodes={"O","M","S","I","D","R","U","T","G","L"}
+local BOARDS=#courseIds
 local courseToCode,codeToCourse={},{}
 for i,id in ipairs(courseIds) do courseToCode[id],codeToCourse[courseCodes[i]]=courseCodes[i],id end
 local kartIds={"goblin_mortar_trike","steam_tank","dwarven_biker","dwarf_car",
@@ -59,7 +61,7 @@ function Sync.encode(message)
         and integer(message.hash,0,4294967295) and integer(message.count,0,Sync.MAX_ROWS) then
         text=table.concat({"1 E",message.code,decimal(message.hash),decimal(message.count)}," ")
     elseif message.kind=="HELLO" and integer(message.physicsVersion,1,2147483647)
-        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,7)==7 then
+        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,BOARDS)==BOARDS then
         local parts={"1 H",decimal(message.physicsVersion),decimal(message.catalogHash)}
         for _,value in ipairs(message.hashes) do
             if not integer(value,0,4294967295) then return nil,"hash" end
@@ -106,10 +108,10 @@ function Sync.decode(payload)
         if codeToCourse[code] and stamp and n then return {kind="END",code=code,hash=stamp,count=n} end
     elseif tag=="H" then
         local p={};for field in rest:gmatch("[^ ]+") do p[#p+1]=field end
-        if #p~=9 or table.concat(p," ")~=rest then return nil,"hello" end
+        if #p~=BOARDS+2 or table.concat(p," ")~=rest then return nil,"hello" end
         local physics,catalog=number(p[1],1,2147483647),number(p[2],0,4294967295)
         local hashes={}
-        for i=1,7 do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
+        for i=1,BOARDS do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
         if physics and catalog then return {kind="HELLO",physicsVersion=physics,catalogHash=catalog,hashes=hashes} end
     end
     return nil,"message"
@@ -129,7 +131,7 @@ local function clock(s,now)
     s.now=now;return true
 end
 function Sync.new(options,now)
-    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,7)~=7 then return nil,"options" end
+    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,BOARDS)~=BOARDS then return nil,"options" end
     local store,writable=H.Load(options.store)
     if not writable then return nil,"store" end
     local s={name=H.NormalizeName(options.name),key=identity(options.name),contexts={},store=store,
diff --git a/tests/test_score_sharing.lua b/tests/test_score_sharing.lua
index c3baf88..ead3b9c 100644
--- a/tests/test_score_sharing.lua
+++ b/tests/test_score_sharing.lua
@@ -102,7 +102,7 @@ local function bus()
             return frame
         end
         using(client,function()
-            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Courses",
+            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Dungeon","ScarletCrusade","Courses",
                 "Physics","Highscores","SoloRecords","ScoreSync","ScoreDiscovery","ScoreSharing"}) do
                 assert(loadfile("addon/AzerothKart/"..module..".lua"))("AzerothKart",client.namespace)
             end
diff --git a/tests/test_score_sync.lua b/tests/test_score_sync.lua
index da12222..6814493 100644
--- a/tests/test_score_sync.lua
+++ b/tests/test_score_sync.lua
@@ -3,7 +3,8 @@ local AK={}
 local H=assert(loadfile("addon/AzerothKart/Highscores.lua"))("AzerothKart",AK)
 local S=assert(loadfile("addon/AzerothKart/ScoreSync.lua"))("AzerothKart",AK)
 local ids={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard",
+    "scarlet_library"}
 local contexts={}
 for i,id in ipairs(ids) do contexts[i]={trackId=id,trackVersion=1,physicsVersion=11,
     lapCount=3,tickRate=60,rulesVersion=1} end
```

## Needs Codex: review of round rooms

`Dungeon.lua` is still Claude's proposal from the Graveyard ([ADR 0020](../adr/0020-dungeon-sprints.md)); this adds round rooms to it:

- `shape="disc"`: the disc in the room's square, which must be square;
- the kart centre stays `wallInset` inside the round wall;
- a step ending beyond it moves along the radius, a hair inside the reach, within the step's length, and counts as a hit;
- the visual ground (`surfaceAt`, `isDrivable`) follows the full radius;
- an unknown shape, or a round room that is not square, is refused.

`tests/test_dungeon.lua` checks a rotunda on Lua 5.1 and 5.4: its floor and walls, a doorway into it, a slide round its wall, 2,000 random steps, and refused shapes. The proposed `UI.Start`/`step` status line from the Graveyard's handoff still applies on `fa75cf4`.

```diff
diff --git a/addon/AzerothKart/Dungeon.lua b/addon/AzerothKart/Dungeon.lua
index 05cc03a..aec8945 100644
--- a/addon/AzerothKart/Dungeon.lua
+++ b/addon/AzerothKart/Dungeon.lua
@@ -3,7 +3,9 @@
 --
 -- A dungeon is its floor: axis-aligned rooms (halls, corridors, a chamber, a
 -- cloister's lawns and paths), each "road" (stone) or "rough" (a lawn: the
--- rough ground Physics slows on). There is no road to follow. The kart
+-- rough ground Physics slows on), and round rooms (`shape="disc"`: the disc
+-- inscribed in the room's square, such as a round library). There is no
+-- road to follow. The kart
 -- centre stays wallInset inside the union of the rooms (the walls stand a
 -- kart's half-diagonal clear of it) and outside every solid box (a grave, a
 -- tomb, a pillar) grown by the same inset, as the test oval's crates are.
@@ -13,9 +15,10 @@
 -- Solids use Track's swept-box resolution: a kart slides along a face and
 -- the contact counts as a hit. A step ending outside the floor moves back to
 -- the nearest floor point no further from the start than the step was long,
--- so a kart slides along a wall. Where rooms meet, their floors overlap by
--- at least twice the inset (a doorway): the union of the inset rooms is then
--- open from one to the other. Lookups use a 64-unit grid.
+-- so a kart slides along a wall (a round wall too: its nearest point is
+-- along the radius). Where rooms meet, their floors overlap by at least
+-- twice the inset (a doorway): the union of the inset rooms is then open
+-- from one to the other. Lookups use a 64-unit grid.
 local _, namespace = ...
 local Dungeon = {}

@@ -72,7 +75,8 @@ end

 -- definition: {id, version, name, width, height, wallInset,
 -- checkpointMaxStep (optional), laps (optional, 1-9),
--- rooms={{x,y,width,height,surface}...} (surface "road" or "rough"),
+-- rooms={{x,y,width,height,surface,shape}...} (surface "road" or "rough";
+-- shape nil, "rect" or "disc", a disc's square with width == height),
 -- solids={{id,x,y,width,height}...}, gates={{name,ax,ay,bx,by,nx,ny}...},
 -- spawn={x,y,heading}}. Bottom-left origin, as every track.
 function Dungeon.new(definition, crossesGate)
@@ -92,15 +96,24 @@ function Dungeon.new(definition, crossesGate)
         crossesGate=crossesGate,
         rooms=copyList(d.rooms), gates=copyList(d.gates), solids=copyList(d.solids),
     }
-    -- The kart centre's floor: each room inset on every side.
+    -- The kart centre's floor: each room inset on every side (a round
+    -- room's radius less the inset).
     local rooms = {}
     for index,room in ipairs(track.rooms) do
         assert(finite(room.x) and finite(room.y) and finite(room.width) and finite(room.height)
             and room.width > 2*inset and room.height > 2*inset, "a room wider than two insets required")
         assert(SURFACES[room.surface], "a room is road or rough")
-        rooms[index] = {x0=room.x, y0=room.y, x1=room.x+room.width, y1=room.y+room.height,
+        assert(room.shape == nil or room.shape == "rect" or (room.shape == "disc" and room.width == room.height),
+            "a room is a rectangle, or a disc in its square")
+        local r = {x0=room.x, y0=room.y, x1=room.x+room.width, y1=room.y+room.height,
             minX=room.x+inset, minY=room.y+inset, maxX=room.x+room.width-inset, maxY=room.y+room.height-inset,
-            road=room.surface == "road"}
+            road=room.surface == "road", disc=room.shape == "disc"}
+        if r.disc then
+            r.cx, r.cy, r.radius = room.x+room.width/2, room.y+room.height/2, room.width/2
+            r.reach = r.radius-inset
+            r.reachSquared, r.radiusSquared = r.reach*r.reach, r.radius*r.radius
+        end
+        rooms[index] = r
     end
     local solids = {}
     for index,box in ipairs(track.solids) do
@@ -135,12 +148,19 @@ function Dungeon.new(definition, crossesGate)
         return cells[math.floor(y/CELL)*columns+math.floor(x/CELL)+1]
     end

+    -- The kart centre's floor of one room.
+    local function inRoom(room, x, y)
+        if x < room.minX or x > room.maxX or y < room.minY or y > room.maxY then return false end
+        if not room.disc then return true end
+        local dx,dy = x-room.cx,y-room.cy
+        return dx*dx+dy*dy <= room.reachSquared
+    end
+
     local function onFloor(x, y)
         local list = cellOf(roomCells,x,y)
         if not list then return false end
         for i=1,#list do
-            local room = rooms[list[i]]
-            if x >= room.minX and x <= room.maxX and y >= room.minY and y <= room.maxY then return true end
+            if inRoom(rooms[list[i]],x,y) then return true end
         end
         return false
     end
@@ -169,8 +189,15 @@ function Dungeon.new(definition, crossesGate)
         for i=1,#list do
             local room = rooms[list[i]]
             if x >= room.x0 and x <= room.x1 and y >= room.y0 and y <= room.y1 then
-                if room.road then return "road" end
-                rough = true
+                local inside = true
+                if room.disc then
+                    local dx,dy = x-room.cx,y-room.cy
+                    inside = dx*dx+dy*dy <= room.radiusSquared
+                end
+                if inside then
+                    if room.road then return "road" end
+                    rough = true
+                end
             end
         end
         return rough and "grass" or nil
@@ -190,6 +217,20 @@ function Dungeon.new(definition, crossesGate)
         return bestX,bestY,best
     end

+    -- The nearest point of one room's inset floor to (x, y): clamped into a
+    -- rectangle, or along the radius onto a round room's reach (a hair
+    -- inside it, so rounding never leaves the point off the floor).
+    local function roomPoint(room, x, y)
+        if not room.disc then
+            return math.max(room.minX,math.min(room.maxX,x)),math.max(room.minY,math.min(room.maxY,y))
+        end
+        local dx,dy = x-room.cx,y-room.cy
+        local squared = dx*dx+dy*dy
+        if squared <= room.reachSquared then return x,y end
+        local k = (room.reach-1e-6)/math.sqrt(squared)
+        return room.cx+dx*k,room.cy+dy*k
+    end
+
     -- The nearest allowed floor point to (x, y): each room's nearest inset
     -- point or, where that lies inside a grown solid, the solid's faces.
     -- Searches the start cell's rooms, or every room when `anywhere`.
@@ -199,8 +240,7 @@ function Dungeon.new(definition, crossesGate)
         local bestX,bestY,best
         for i=1,count do
             local room = rooms[anywhere and i or list[i]]
-            local px = math.max(room.minX,math.min(room.maxX,x))
-            local py = math.max(room.minY,math.min(room.maxY,y))
+            local px,py = roomPoint(room,x,y)
             if inSolid(px,py) then
                 for k=1,#solids do
                     local box = solids[k]
```

## Tests performed

The cloud ran Python 3.13 and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12 and Lupa 2.8 with its own Warcraft III extraction and sprite cache.

| Command / check | Result |
|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 … --check` at `fa75cf4` | **CHECK PASS** for `ScarletCrusade.lua` and all four pictures, byte-identical on both machines. Library Background `1d9e9cee…aa73eab`, Preview `9b3d9a95…79893d9c`; the Graveyard's are unchanged (`162029c4…`, `b177650d…`). |
| The same, from the sheets' own rebuild commands | **CHECK PASS** on the developer machine for both dungeons. The folder was freshly extracted with exactly the Graveyard's and the Library's `wc3casc.py` commands, read from their sheets, against the owner's install. The sprite cache was empty, so all 114 sprites were rendered there. |
| A fresh build's memory | Peak 1.2 GB for both dungeons, cloud, empty sprite cache. Before `fa75cf4` the Library's build was killed for memory on the developer machine. |
| `python scripts/test_lua.py --runtime lua51 --tests <the 41 other modules>` | **PASS** on both machines (`dungeon`, `circuit`, `menu`, `ui` included). |
| `… --tests score_sharing` | **FAIL** on both machines, as expected: the score-sync blocker above. |
| The whole Lua 5.1 suite with the score-sync patch | **PASS**, 42 modules, on an archive of `fa75cf4` (cloud). |
| `… --runtime lua54 --tests dungeon circuit menu ui race solo_records highscores` | **PASS** on both machines. |
| `python -m pytest tests/test_circuit_boundary.py tests/test_leaderboard_store.py` | **24 passed** in the cloud. The developer machine has no pytest, so this was NOT RUN there. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, ten canonical boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `git diff --check` | Clean. |
| Review | The whole floor with the way through, plus nine follow-camera views (533 × 320 world units): the portal, the long hall, the courtyard, the kennel, the east hall, the gallery, the halls, the Athenaeum and the round library ([image](../art/tracks/scarlet_library-review.png)). |

**NOT RUN:**

- the client: the drive, the kennel's hairpin, the walls, the round wall, the courtyard, the HUD, the look in the follow camera, loading the 2048 × 2048 picture, performance;
- any install;
- multiplayer;
- score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-library-check-proposed-claudescarlet-library) covers:

- the cup's two ready sprints and the Track button's cycle;
- loading the picture;
- finding the way past the five gates;
- the kennel's hairpin;
- the columns, trees, pillars and the round wall;
- the courtyard's lawn and open sky;
- the sprint HUD, results and board;
- the frame rate.

**A full client restart is needed**, because the files are new.

## PROGRESS ledger entry for the integrator (Scarlet Library)

> ### 2026-10-25 ~23:25 CET — Claude / `claude/scarlet-library`, Scarlet Library
>
> - The Scarlet Crusade Cup's second dungeon sprint, Scarlet Library, is selectable, from the owner's route:
>   - the portal, the long hall, round the Huntsman's Cloister;
>   - in and back out of Houndmaster Loksey's kennel;
>   - the Gallery of Treasures, two columned halls and the Athenaeum;
>   - Arcanist Doan's round library.
>
>   Five gates, 41 rooms (two round), 47 solids, one run of about 6,200 units. Only the courtyard is open sky.
> - Proposed for Codex's review: round rooms (`shape="disc"`) in `Dungeon.lua`, ADR 0020 addendum.
> - `build_dungeon_tracks.py --check` PASS for both dungeons, byte-identical in the cloud and on the developer machine, including from fresh extractions by the sheets' commands. The Graveyard is unchanged.
> - The Lua 5.1 suite PASS except `test_score_sharing`: `ScoreSync` expects seven courses. Codex's patch, now with the Library's code, is in the handoff, and the whole suite passes with it.
> - Lua 5.4 sprint modules PASS; catalogue check PASS (ten boards); validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - **Blocker:** not installable until Codex's score-sync change lands. **NOT RUN:** the client; install.

## Commits, push and workspace (Scarlet Library)

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/scarlet-library`, from `claude/scarlet-graveyard` `1bc3ac8`. |
| Commits | `b56d227` (the reservation), `362d415` (Scarlet Library: course, round rooms, pictures, painter, catalogue, menu, tests, docs), `fa75cf4` (one model's decoded textures at a time), then this handoff. |
| Push | Owner only, because this session's git proxy refuses the repository. Push all three branches; each contains the one before: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/thunder-bluff claude/scarlet-graveyard claude/scarlet-library` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- As before, commits are made in a cloud clone and moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- The developer machine's worktree moved from `claude/scarlet-graveyard` to the new branch with a plain checkout; the fast-forwards ran normally. No lock or temporary files were left.
- The Library's new Warcraft III files were extracted on the developer machine, into its check folder and the cloud's. Extracted files stay outside Git; one archive of them is kept, untracked, in `local-artifacts/`.
- The worktree is clean apart from the untracked `Claude outputs/` folder, where the review images are.

## Next

1. **The owner:**
   - look at the review image;
   - say whether the way through, the kennel's hairpin and the courtyard feel right;
   - push the three branches.
2. **Codex:**
   - review ADR 0020 with its addendum (`Race`, `SoloRecords`, `Dungeon` with round rooms);
   - apply the score-sync change, or its own version of it, and decide on the status line;
   - integrate Thunder Bluff, the Graveyard and the Library, then make a coordinated install with a full client restart.
3. **The owner:** the client checks, above all the kennel's hairpin and the round library.
4. **Claude:** Scarlet Armory next, then the Monastery. Each needs the owner's map of the wing with his route. They should need no new runtime code.

# Previous: Scarlet Graveyard

Prepared 2026-10-25 at about 21:50 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

**Base:** `claude/thunder-bluff` `a7aeb66`. Thunder Bluff is not integrated yet, so this branch carries it; its handoff follows [below](#previous-thunder-bluff-skyway).

**Branch:** `claude/scarlet-graveyard`, with these commits:

- `a54463e`: the reservation;
- `eaebffb`: Scarlet Graveyard;
- this handoff.

> **Do not install this branch on its own.** As with Thunder Bluff, `ScoreSync` expects exactly seven courses. With nine selectable it does not start, and community score sharing stops for every course; local saving is unaffected. The [extended patch below](#needs-codex-score-sync-learns-the-new-courses) covers both courses.

## Owner instructions

"Great. Codex is busy right now, so we'll push and test later. Your next task - more maps. This will be A-B sprint type maps. Scarlet Crusade Cup Scarlet Graveyard, Scarlet Library, Scarlet Armory, Scarlet Monestary. Start of dungeon to end of dungeon. Let's start with Scarlet Graveyard. It starts in a closed space and enters into an open graveyard. You don't need to put a traditional track here, just recreate the dungeon and let players find their way to the end."

He sent two images:

- the Scarlet Monastery Graveyard map (MapsForTanks), with his green route from the entrance ("!") to Honor's Tomb ("END!");
- a screenshot of the monastery's Grand Vestibule portal.

Asked on 2026-10-25, he chose:

- **Sprint rules:** "I add it, Codex reviews". Claude makes minimal changes in `Race` and `SoloRecords` on this branch. Every existing track keeps three laps. The change is documented as a proposal, and nothing reaches `main` or an install without Codex's review.
- **The cloister lawn:** "Grass slows, graves block".

The standing instructions still hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`a54463e`) held. There is no physics, input, timing, networking or `Circuit` change. `ScoreSync` is changed only as a proposal.

- **New runtime files:**
  - `addon/AzerothKart/Dungeon.lua`: pure geometry for open dungeon floors. Claude wrote it; its geometry is for Codex's review.
  - `addon/AzerothKart/ScarletCrusade.lua`: generated data.
  - `addon/AzerothKart/Assets/Tracks/ScarletGraveyard/Background.tga` (2048×1024, 8,388,626 bytes) and `Preview.tga` (512×256, 524,306 bytes).
- **Codex's files, owner-approved minimal changes for review:**
  - `Race.lua`: new `courseLaps(track)` and `finishReason(targetLaps)`. `Race.new` takes `targetLaps` from `track.laps`, default 3, and `Race.step`'s finish reason comes from the target.
  - `SoloRecords.lua`: `Context` uses `lapCount=track.laps or 3`.
- **Shared:**
  - `Courses.lua`: the `scarlet` cup, its four entries (three `soon`) and the `dungeon` build branch;
  - both TOCs: `Dungeon.lua` and `ScarletCrusade.lua`, after `CapitalCities.lua`;
  - `tests/run.lua`: `test_dungeon.lua`, after `test_circuit.lua`;
  - `scripts/export_score_catalog.py` loads the two modules. `services/leaderboard/catalog.json` is regenerated: nine boards, the Graveyard's with lap count 1.
  - `scripts/validate_project.py`: the load order and the new required files.
- **`Menu.lua`:**
  - the Graveyard's track copy and preview cell (320×160);
  - How to Play's rules line;
  - `raceLines`: SPRINT, the time and GATES n/N;
  - the results list one "Run" time;
  - the Highscores rule line names a sprint board, reusing its label.

  The track screen gains one heading and four buttons, for 90/167/136 frames, textures and font strings.
- **`UI.lua`, visual regions only:** `refreshCheckpoints`, `refreshSummary` and `refreshHud`. `UI.Start`, `step` and every other Codex function are untouched.
- **New scripts:**
  - `scripts/dungeon_layouts.py`;
  - `scripts/build_dungeon_tracks.py`;
  - `scripts/dungeon_paint.py`, which imports the unchanged `city_paint.py`. The cities' pictures are untouched.
- **Tests:**
  - `tests/test_dungeon.lua` (new);
  - `tests/test_ui.lua`: counts, the module list, and a whole sprint;
  - `tests/test_menu.lua`: counts, the Track cycle, and the Scarlet cup block;
  - `tests/test_circuit.lua`: three cups, the coming-soon count and the cycle.
- **Docs:**
  - new: [ADR 0020](../adr/0020-dungeon-sprints.md) and the [track sheet](../art/tracks/scarlet-graveyard.md), with its overview, review image and sources list;
  - updated: `API_CONTRACTS.md` (a new proposed section), `TRACKS.md`, `README.md`, `ASSETS.md`, `INDEX.md`, `ASSET_SOURCES.md`, `CHANGELOG.md`, `TEST_PLAN.md` and `tests/MANUAL_CLIENT_CHECKLIST.md`.

`docs/PROGRESS.md` was not edited; the entry is [below](#progress-ledger-entry-for-the-integrator-scarlet-graveyard).

## Delivered

![The way through and nine follow-camera views](../art/tracks/scarlet_graveyard-review.png)

Scarlet Graveyard, the first Scarlet Crusade Cup course and the first dungeon sprint. The [track sheet](../art/tracks/scarlet-graveyard.md) has the full record.

- **The way through**, from his green route:
  1. The grid stands at the instance portal, a blue swirl at the entrance hall's east end between two Scarlet guards, facing west.
  2. Turn right up the long north hall, on its red runner.
  3. Through the east door of the Chamber of Atonement, the first gate. Past the torture table, Interrogator Vishas and his torturer.
  4. Out of the west door and down the stairs: the second gate, *Forlorn Cloister*.
  5. Across the open cloister: a stone path round the ruined fountain, with lawns of graves, crypts and dead trees either side, and ghosts and the walking dead.
  6. The finish: the chequered line in the door of Honor's Tomb, where Bloodmage Thalnos waits.
- **No road:** the floor is open from wall to wall, and the karts find their own line. Stone has full grip, the lawn slows them, and the graves block.
- **Size:**
  - 2048 × 1024 world units;
  - 18 rooms and 52 solids;
  - about 2,200 units from the portal to the finish along the reviewed route.
- **Sprint:** one run through three gates. The HUD reads "Sprint" with the run time and gates. The results show the run's total and "All 3 gates", and the Graveyard has its own one-run board.
- **The look:** the monastery at night in Warcraft III art.
  - Dark coursed masonry, and north walls built from the city wall cliff's stones.
  - Beige halls, a red-brown torture chamber, pale stairs and a grey marble tomb.
  - Red runners with gold edges.
  - Torches, braziers and lanterns in warm pools, and green fire in the tomb.
  - The open cloister graded to cool moonlight, with mist.
  - The Scarlet Crusade's own banners and soldiers, from Reforged's art.
- **The cup:** a third heading on the track screen. The Graveyard is ready; the Library, Armory and Monastery are coming soon.

## Decisions for review

1. **Karting scale.** The rooms keep his map's plan and proportions, but halls and doors are 120 to 160 units wide so karts can drive them (the kart body is 17×31, `wallInset` 18). The world is 2048 × 1024, the first picture that is not square.
2. **Start and finish.** The grid is at his "!", the instance portal. The finish is the door of Honor's Tomb, his "END!", with Thalnos inside beyond the line.
3. **Three gates, all in doorways:** the chamber's east door, the stairs, and the tomb's door. None can be driven round. Between them the karts choose their line: either side of the torture table, the path or the lawn.
4. **The lawn** is Physics' existing rough ground, at most 70 units a second, so the stone path across the cloister is the fast way. The carpets are only paint, so all the stone has the same grip.
5. **Solids:** 52 boxes, all using Track's sliding. The graves stand in rows on the lawns, kept clear of the path, the fountain's court and the walks. The rest are the fountain, the crypts and trees, the chamber's table and cage, the guards and the dead.
6. **Minimal sprint rules** ([ADR 0020](../adr/0020-dungeon-sprints.md)): one optional track field; Checkpoints and Laps are unchanged. `LiveRace` already refuses a bundle that is not three laps, so a sprint cannot go live.

## Needs Codex: score sync learns the new courses

**Superseded:** apply the [Library's patch above](#needs-codex-score-sync-learns-the-library), which adds the Library's code as well. This section stays as the record of the Graveyard change.

**Problem.** It is the Thunder Bluff problem, now with nine courses. `ScoreSync` knows seven courses by one-letter code, and `Sync.new` requires exactly seven contexts. `ScoreSharing` builds one context per selectable course: nine on this branch. `Sync.new` returns `nil,"options"`, and the status becomes "Score synchronization unavailable" for every course. `test_score_sharing` fails ("automatic native flow did not converge before the bounded deadline"). Local saving is unaffected, and so are `test_highscores` and `test_solo_records`.

**Proposed patch** (Codex's decision; not applied; these are Codex's files). It supersedes [Thunder Bluff's](#needs-codex-score-sync-learns-thunder-bluff):

- codes `T` for `thunder_bluff_skyway` and `G` for `scarlet_graveyard`;
- `BOARDS = #courseIds` in place of the literal 7;
- a HELLO with one board hash per course: eleven fields, still far under the 240-byte limit;
- `test_score_sync`'s ids gain both courses;
- `test_score_sharing`'s module list gains `Dungeon` and `ScarletCrusade`, which the course catalogue now needs.

A sprint's context has lap count 1. ScoreSync's record codec already accepts any lap count from 1.

**Tested:** `git apply --check` passes on `eaebffb`. With the patch, the whole Lua 5.1 suite passes on an archive of `eaebffb` in the cloud: 42 modules, `test_score_sync` and `test_score_sharing` included.

```diff
--- a/addon/AzerothKart/ScoreSync.lua
+++ b/addon/AzerothKart/ScoreSync.lua
@@ -6,8 +6,9 @@
     HELLO_INTERVAL=60, REQUEST_TIMEOUT=120, MAX_ROWS=50}
 AK.ScoreSync = Sync
 local courseIds={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
-local courseCodes={"O","M","S","I","D","R","U"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard"}
+local courseCodes={"O","M","S","I","D","R","U","T","G"}
+local BOARDS=#courseIds
 local courseToCode,codeToCourse={},{}
 for i,id in ipairs(courseIds) do courseToCode[id],codeToCourse[courseCodes[i]]=courseCodes[i],id end
 local kartIds={"goblin_mortar_trike","steam_tank","dwarven_biker","dwarf_car",
@@ -59,7 +60,7 @@
         and integer(message.hash,0,4294967295) and integer(message.count,0,Sync.MAX_ROWS) then
         text=table.concat({"1 E",message.code,decimal(message.hash),decimal(message.count)}," ")
     elseif message.kind=="HELLO" and integer(message.physicsVersion,1,2147483647)
-        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,7)==7 then
+        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,BOARDS)==BOARDS then
         local parts={"1 H",decimal(message.physicsVersion),decimal(message.catalogHash)}
         for _,value in ipairs(message.hashes) do
             if not integer(value,0,4294967295) then return nil,"hash" end
@@ -106,10 +107,10 @@
         if codeToCourse[code] and stamp and n then return {kind="END",code=code,hash=stamp,count=n} end
     elseif tag=="H" then
         local p={};for field in rest:gmatch("[^ ]+") do p[#p+1]=field end
-        if #p~=9 or table.concat(p," ")~=rest then return nil,"hello" end
+        if #p~=BOARDS+2 or table.concat(p," ")~=rest then return nil,"hello" end
         local physics,catalog=number(p[1],1,2147483647),number(p[2],0,4294967295)
         local hashes={}
-        for i=1,7 do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
+        for i=1,BOARDS do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
         if physics and catalog then return {kind="HELLO",physicsVersion=physics,catalogHash=catalog,hashes=hashes} end
     end
     return nil,"message"
@@ -129,7 +130,7 @@
     s.now=now;return true
 end
 function Sync.new(options,now)
-    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,7)~=7 then return nil,"options" end
+    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,BOARDS)~=BOARDS then return nil,"options" end
     local store,writable=H.Load(options.store)
     if not writable then return nil,"store" end
     local s={name=H.NormalizeName(options.name),key=identity(options.name),contexts={},store=store,
--- a/tests/test_score_sync.lua
+++ b/tests/test_score_sync.lua
@@ -3,7 +3,7 @@
 local H=assert(loadfile("addon/AzerothKart/Highscores.lua"))("AzerothKart",AK)
 local S=assert(loadfile("addon/AzerothKart/ScoreSync.lua"))("AzerothKart",AK)
 local ids={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway","scarlet_graveyard"}
 local contexts={}
 for i,id in ipairs(ids) do contexts[i]={trackId=id,trackVersion=1,physicsVersion=11,
     lapCount=3,tickRate=60,rulesVersion=1} end
--- a/tests/test_score_sharing.lua
+++ b/tests/test_score_sharing.lua
@@ -102,7 +102,7 @@
             return frame
         end
         using(client,function()
-            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Courses",
+            for _,module in ipairs({"Track","MirageRaceway","Circuit","CapitalCities","Dungeon","ScarletCrusade","Courses",
                 "Physics","Highscores","SoloRecords","ScoreSync","ScoreDiscovery","ScoreSharing"}) do
                 assert(loadfile("addon/AzerothKart/"..module..".lua"))("AzerothKart",client.namespace)
             end
```

## Needs Codex: review of the sprint rules and the dungeon geometry

1. **`Race.lua` and `SoloRecords.lua`**, the owner-approved changes. Nothing else in Codex's modules changed.

   ```diff
   diff --git a/addon/AzerothKart/Race.lua b/addon/AzerothKart/Race.lua
   index c8f97fd..8eb58cf 100644
   --- a/addon/AzerothKart/Race.lua
   +++ b/addon/AzerothKart/Race.lua
   @@ -14,11 +14,26 @@ local function requireLaps(laps)
            and type(laps.step) == "function", "lap module required")
    end

   +-- A course may set its run's length (`track.laps`, 1-9): a sprint is one run
   +-- from the spawn to its last gate. Every other course runs three laps.
   +local function courseLaps(track)
   +    local count = type(track) == "table" and track.laps or nil
   +    if count == nil then return 3 end
   +    assert(validTick(count) and count >= 1 and count <= 9, "course lap count must be an integer from 1 to 9")
   +    return count
   +end
   +
   +local function finishReason(targetLaps)
   +    if targetLaps == 1 then return "Sprint complete" end
   +    if targetLaps == 3 then return "Three-lap run complete" end
   +    return ("%d-lap run complete"):format(targetLaps)
   +end
   +
    function Race.new(track, checkpoints, laps, tick)
        requireLaps(laps)
        if tick == nil then tick = 0 end
        return {
   -        status="countdown", laps=laps.new(track,checkpoints,tick), targetLaps=3,
   +        status="countdown", laps=laps.new(track,checkpoints,tick), targetLaps=courseLaps(track),
            countdownTicks=Race.COUNTDOWN_TICKS, startTick=nil,
            lastTick=tick, totalTicks=0, finishTick=nil, reason=nil,
        }
   @@ -61,7 +76,7 @@ function Race.step(race, previous, current, track, checkpoints, laps)
            targetLaps=race.targetLaps, countdownTicks=race.countdownTicks, startTick=race.startTick,
            lastTick=current.tick, totalTicks=current.tick-race.startTick,
            finishTick=finished and current.tick or nil,
   -        reason=finished and "Three-lap run complete" or nil,
   +        reason=finished and finishReason(race.targetLaps) or nil,
        }
    end

   diff --git a/addon/AzerothKart/SoloRecords.lua b/addon/AzerothKart/SoloRecords.lua
   index 4567799..05c4b41 100644
   --- a/addon/AzerothKart/SoloRecords.lua
   +++ b/addon/AzerothKart/SoloRecords.lua
   @@ -56,8 +56,9 @@ end

    function Records.Context(track)
        if type(track) ~= "table" then return nil end
   +    -- A sprint course (track.laps 1) keeps its own one-run boards.
        local context = {trackId=track.id, trackVersion=track.version,
   -        physicsVersion=Physics.VERSION, lapCount=3, tickRate=60, rulesVersion=Scores.RULES_VERSION}
   +        physicsVersion=Physics.VERSION, lapCount=track.laps or 3, tickRate=60, rulesVersion=Scores.RULES_VERSION}
        if Scores.BoardKey(context) then return context end
    end

   ```

2. **`Dungeon.lua`**: the contract is in [API_CONTRACTS](../API_CONTRACTS.md#proposed-dungeon-sprints-the-scarlet-crusade-cup).
   - It is the standard track interface over rooms and solid boxes.
   - Solids use Track's swept-box sliding.
   - Walls project to the nearest floor point within the step's length, so `checkpointMaxStep` holds.
   - It is covered by `test_dungeon`, including 4,000 random steps that never end off the floor or move further than asked.
3. **Proposed status line** (`UI.Start` and `step` are Codex's; not applied). Both still say "3 laps" on a sprint. Tested with the score-sync patch: the whole suite passes.

   ```diff
   --- a/addon/AzerothKart/UI.lua
   +++ b/addon/AzerothKart/UI.lua
   @@ -1440,7 +1440,8 @@
        UI.active = true
        render()
        refreshHud()
   -    UI.status:SetText("3 laps | Hold W/Up for GO | A/D or arrows: steer | Stop / Esc: end run")
   +    UI.status:SetText((UI.race.targetLaps == 1 and "Sprint" or "3 laps")
   +        .. " | Hold W/Up for GO | A/D or arrows: steer | Stop / Esc: end run")
        UI.startButton:Disable()
        UI.stopButton:Enable()
        UI.trackButton:Disable()
   @@ -1459,7 +1460,8 @@
        UI.checkpoints = UI.laps.checkpoints
        if countdown and UI.race.status == "running" then
            UI.stopReason = "Driving"
   -        UI.status:SetText("3 laps | W/A/S/D or arrows | Space + turn: drift | Stop / Esc: end run")
   +        UI.status:SetText((UI.race.targetLaps == 1 and "Sprint" or "3 laps")
   +            .. " | W/A/S/D or arrows | Space + turn: drift | Stop / Esc: end run")
        end
        return UI.race.status ~= "finished"
    end
   ```

4. **Install:**
   - New files, which need a full client restart: `Dungeon.lua`, `ScarletCrusade.lua`, and `Assets/Tracks/ScarletGraveyard/Background.tga` and `Preview.tga`.
   - Changed: `Race.lua`, `SoloRecords.lua`, `Courses.lua`, `Menu.lua`, `UI.lua`, both TOCs, plus `ScoreSync.lua` with Codex's change.
   - The 8 MiB picture loads only when the Graveyard is selected.
5. **Multiplayer is unchanged.** No dungeon is in `RaceProtocol`'s track codes, city and dungeon multiplayer stay unwired, and `LiveRace` refuses a sprint's bundle.

## Tests performed

The cloud ran Python 3.13 and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12 and Lupa 2.8, with its own Warcraft III extraction and sprite cache.

| Command / check | Result |
|---|---|
| `python scripts/build_dungeon_tracks.py --wc3 … --check` at `eaebffb` | **CHECK PASS** for `ScarletCrusade.lua` and both pictures, byte-identical on both machines: Background `162029c4…26d9e4`, Preview `b177650d…fed585`. |
| The same, from the sheet's own rebuild commands | **CHECK PASS** on the developer machine. The extraction was made fresh with exactly the sheet's two `wc3casc.py` commands, read from the sheet, against the owner's Warcraft III install, into an empty folder. The sprite cache was empty too, so all 50 sprites were rendered there. |
| `python scripts/test_lua.py --runtime lua51 --tests <the 41 other modules>` | **PASS** on both machines (`dungeon`, `ui` and `menu` included; mock pool 90/167/136). |
| `… --tests score_sharing` | **FAIL** on both machines, as expected: the score-sync blocker above. |
| The whole Lua 5.1 suite with the score-sync patch | **PASS**, 42 modules, on an archive of `eaebffb` (cloud). Also PASS with the status-line proposal added. |
| `… --runtime lua54 --tests dungeon circuit menu ui race solo_records highscores` | **PASS** on both machines. |
| `python -m pytest tests/test_circuit_boundary.py tests/test_leaderboard_store.py` | **24 passed** in the cloud. The developer machine has no pytest, so this was NOT RUN there. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, nine canonical boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `git diff --check` | Clean. |
| Review | The whole floor with the way through, plus nine follow-camera views (533 × 320 world units, the play camera's area): the portal, the north hall, the chamber's door, the torture table, the stairs, the cloister, the fountain, the graves and the finish ([image](../art/tracks/scarlet_graveyard-review.png)). |

**NOT RUN:**

- the client: the drive, the walls, the lawn, the HUD, the look in the follow camera, loading the 2048 × 1024 picture, performance;
- any install;
- multiplayer;
- score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-scarlet-graveyard-check-proposed-claudescarlet-graveyard) covers:

- the third cup on the track screen and the Track button's cycle;
- loading the first non-square picture;
- finding the way past the three gates;
- the walls, doorways and graves;
- the lawn's slowdown;
- the sprint HUD, results and board;
- the look;
- the camera at the picture's edges, and the frame rate.

**A full client restart is needed**, because the files are new.

## PROGRESS ledger entry for the integrator (Scarlet Graveyard)

> ### 2026-10-25 ~21:50 CET — Claude / `claude/scarlet-graveyard`, Scarlet Graveyard
>
> - The Scarlet Crusade Cup's first dungeon sprint, Scarlet Graveyard, is selectable. It follows the owner's route from the portal through the Chamber of Atonement and the Forlorn Cloister to Honor's Tomb: one run, three doorway gates, 18 rooms, 52 solids, grass slows and graves block. The Library, Armory and Monastery are coming soon.
> - Proposed for Codex's review (ADR 0020):
>   - owner-approved sprint rules: `track.laps` sets `Race`'s target, and `SoloRecords` keeps one-run boards;
>   - new pure `Dungeon.lua` geometry.
> - `build_dungeon_tracks.py --check` PASS, byte-identical in the cloud and on the developer machine, including from a fresh extraction by the sheet's commands.
> - The Lua 5.1 suite PASS except `test_score_sharing`: `ScoreSync` expects seven courses. Codex's extended patch is in the handoff, and the whole suite passes with it.
> - Lua 5.4 sprint modules PASS; catalogue check PASS (nine boards); validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - **Blocker:** not installable until Codex's score-sync change lands. **NOT RUN:** the client; install.

## Commits, push and workspace

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/scarlet-graveyard`, from `claude/thunder-bluff` `a7aeb66`. |
| Commits | `a54463e` (the reservation), `eaebffb` (Scarlet Graveyard: course, geometry, sprint rules, pictures, painter, catalogue, menus, tests, docs), then this handoff. |
| Push | Owner only, because this session's git proxy refuses the repository. Push both branches, since the Graveyard's contains Thunder Bluff's commits: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/thunder-bluff claude/scarlet-graveyard` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- As for Thunder Bluff, commits are made in a cloud clone with this repository's local identity, then moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- Git runs from a Linux shell on the developer machine with automatic maintenance off. It never prunes or garbage-collects.
- With the delete access the owner granted for this session, the fast-forward ran normally.
- The one temporary ref the fetch used was deleted, and no lock or temporary files were left.
- The worktree is clean apart from the untracked `Claude outputs/` folder, where the review image is.

## Next

1. **The owner:**
   - look at the review image;
   - say whether the rooms, the way through and the lawn feel right;
   - push both branches.
2. **Codex:**
   - review ADR 0020 (`Race`, `SoloRecords`, `Dungeon`);
   - apply the score-sync change, or its own version of it;
   - decide on the status line;
   - integrate Thunder Bluff and the Graveyard, then make a coordinated install with a full client restart.
3. **The owner:** the client checks above, especially the doorways at speed, the lawn and whether the halls read.
4. **Claude:** Scarlet Library next, then the Armory and the Monastery. Each needs the owner's map of that wing with his route, as for the Graveyard. They should need no new runtime code: only their layouts and pictures, on `Dungeon` and the same painter.

# Previous: Thunder Bluff Skyway

Prepared 2026-10-25 at about 19:45 CET (Europe/Oslo) by Claude (rendering/UI/sprites owner).

This supersedes the pod racer handoff (`claude/podracer-arrows-outline` `0afeedf`). Codex reviewed and integrated that work (`77a1891` on `codex/podracer-score-review`); the installed runtime is now Codex's `bb085ac` (Physics12).

**Base:** `aac1bdd`, Codex's docs commit on `bb085ac`. **Branch:** `claude/thunder-bluff`; its commits are listed under [Branch, commits and workspace](#branch-commits-and-workspace).

> **Do not install this branch on its own.** With Thunder Bluff selectable, `ScoreSync` does not start, because it expects exactly seven courses. Community score sharing would then stop for every course; local saving is unaffected. Codex's change is described [below](#needs-codex-score-sync-learns-thunder-bluff), with a tested patch.

## Owner instructions

"Alright. Let's get to work. Thunderbluff - the final map in the capital cities cup. As you can see - plank roped bridges, long way down, white stone paths, if you can - make the road edges like these poles with ropes."

He sent four images:

- his blue line on the in-game Thunder Bluff map, with an X where it starts;
- the mesas' rope bridges over the drop;
- a mesa top with tents and a white stone path;
- a stone path edged with wooden posts and sagging rope.

The standing instructions still hold:

- no merge into `main`;
- no claim of in-game verification without the actual client;
- the simulation-control functions in `UI.lua` stay untouched;
- the owner pushes and runs the client checks, and Codex prepares coordinated installs.

## Scope (reserved and changed)

The reservation (`00d0d2a`) held. No physics, input, timing, networking, `UI.lua`, `Circuit.lua` or score-module change was made.

- **`scripts/city_layouts.py`:** a new Thunder Bluff section (`TB_*`, `THUNDER_BLUFF`), its start sign and its `CITIES` entry. The other cities are unchanged.
- **`scripts/city_paint.py`:** new painting that a city opts into. A city without `chasm` or `rope_fence` paints byte for byte as before:
  - the drop off the mesas: `chasm_land`, `paint_chasm` and their helpers (`_byte_rows`, `_shift_rows`, `_smear_rows`, `SOFT_TAPS`, `_Noise`);
  - the rope-plank deck: `OVER_DROP`, `rope_plank` and the deck branch of `paint_street`;
  - the rope fence: the rope branch of `wall_columns`, and `_rope_column` in `paint_wall_row`;
  - a `land` argument to `paint_sprite`/`paint_scenery` that keeps models' ground shadows off the drop;
  - the chasm step in `build()`.
- **`addon/AzerothKart/CapitalCities.lua`** (generated): one new entry, which uses only existing definition fields. The other entries are unchanged.
- **`addon/AzerothKart/Assets/Tracks/ThunderBluff/`** (new): `Background.tga` and `Preview.tga`.
- **`addon/AzerothKart/Courses.lua`:** the `thunder_bluff_skyway` entry, which was coming soon and is now selectable. No course is listed `soon` now; the mechanism stays for future courses.
- **`addon/AzerothKart/Menu.lua`:** Thunder Bluff's track copy (`Menu.TRACKS`) and its preview cell (`PREVIEW_CELLS.thunderbluff`).
- **Tests:**
  - `tests/test_circuit.lua`: the catalogue now has no coming-soon course, and its coming-soon check marks Thunder Bluff soon for one assertion. Thunder Bluff gets its own checks.
  - `tests/test_menu.lua`: the longer Track-button cycle, and a fixture for the coming-soon row.
- **`services/leaderboard/catalog.json`** (generated by `export_score_catalog.py`): Thunder Bluff's board, eight in all. Codex should review it.
- **`scripts/validate_project.py`:** requires Thunder Bluff's sheet, sources list and two pictures.
- **Docs:**
  - new: [track sheet](../art/tracks/thunder-bluff.md), with its overview, review image and sources list;
  - updated: `ASSET_SOURCES.md`, `TRACKS.md`, `README.md`, `ASSETS.md`, `INDEX.md`, `API_CONTRACTS.md`, `TEST_PLAN.md`, ADR 0015 (one line), `CHANGELOG.md` and `tests/MANUAL_CLIENT_CHECKLIST.md`.

`docs/PROGRESS.md` was not edited; the entry is [below](#pending-progress-ledger-entry-integrator-to-append-progressmd-was-not-edited).

## Delivered

![The loop, its direction and nine follow-camera views](../art/tracks/thunder_bluff_skyway-review.png)

Thunder Bluff Skyway, the sixth and last Capital Cities Cup city. The [track sheet](../art/tracks/thunder-bluff.md) has the full record.

- **The route** is traced from his line. The grid is on the road in from the lift, at his X. At the junction the course bears left (a start sign points north-west) and crosses the finish line. It then runs clockwise:
  - out over the west bridge, round the Spirit Rise and back over the north bridge;
  - east along the Lower Rise's north side;
  - along the long bridge, round the Elder Rise past Cairne's lodge and back over the lower bridge;
  - down the east side past the wind riders' roost;
  - over the east bridge, across the Hunter Rise and back over the south-west bridge;
  - west along the south side to the junction.
- **Gates (six):** Spirit Rise, Lower Rise, Elder Rise, Wind Rider Roost, Hunter Rise, and The Lift (the finish).
- **Size:** a 5,616-unit lap and a 285-unit approach.
- **Bridges:** six, with 2,080 units of deck, 1,888 of them over the drop.
- **Driving:** the shared street circuit, with full grip to the walls, `wallClearance` 14 (1,120 junctions), and no plazas, solids or heights. Collision comes from the analytic data, never from a pixel. A kart cannot fall: the drop is only painted.
- **Plank rope bridges:**
  - single boards laid square to each bridge, with the drop showing between them;
  - the planks' ends and a beam under the deck's southern edge;
  - a rope hanging under each deck, with the deck tied to it;
  - a totem at the bridges' corners.
- **A long way down:** everything off the mesas drops 400 units.
  - From the camera that is 240 rows, so each mesa's southern edge hangs a pale sandstone face that tall.
  - Below lies Mulgore's plain: hazy, with the mesas' soft shadows, small pines and a river.
- **White stone paths:** the village cobbles, whitened, from wall to wall.
- **Poles with ropes:** every street edge is a rope fence.
  - On the rock: posts every 34 units with one sagging rope.
  - On the bridges: posts every 30 units with a hand rope and a lower rope.
- **The city:** tauren tents, totems, fire pits and pines, with tauren, spirit walkers and kodos. The landmarks are:
  - the great totem and the pool on the Lower Rise;
  - the lift tower;
  - the wind riders' roost;
  - the spirit lodge;
  - Cairne before his lodge;
  - the hunters' hall.

## Decisions for review

1. **Clockwise.** The owner marked no direction. His stroke runs from the start road straight on up the west side, and it closes at the X, so the course runs clockwise. Reversing it is a small layout change and a rebuild:
   - the loop's order;
   - the gates' order;
   - the finish line's place (it stands just past the junction);
   - the start sign's arrow.
2. **Wider turns.** The rises' turns are widened from the map (a 132-unit radius on the centerline) so that a kart can take them.
3. **Narrow bridges.** Each deck is one reviewed `narrows` with a wall radius of 54 (the street's is 76). That makes the deck 136 units between its ropes, against the street's 180.
   - The narrows cover the whole deck, which runs 16 units onto the rock at either end.
   - The step where a deck begins catches only a kart well off the line.
   - The width at speed is an open client question.
4. **No heights.** The course is on the mesas' one level. The drop is an art layer (`chasm`), with no `elevation` table (ADR 0015 notes this).

## Needs Codex: score sync learns Thunder Bluff

**Superseded:** apply the [extended patch above](#needs-codex-score-sync-learns-the-new-courses), which adds the Graveyard's code as well. This section stays as the record of the Thunder Bluff change.

**Problem.** `ScoreSync` knows seven courses by one-letter code, and `Sync.new` requires exactly seven contexts. `ScoreSharing` builds one context per selectable course, so with Thunder Bluff it offers eight. `Sync.new` then returns `nil,"options"`, and `ScoreSharing`'s status becomes "Score synchronization unavailable", for every course. `test_score_sharing` fails ("automatic native flow did not converge before the bounded deadline"). Local saving is unaffected, and so are `test_highscores` and `test_solo_records`.

**Proposed patch (Codex's decision; not applied; these are Codex's files):**

- an eighth code, `T`, for `thunder_bluff_skyway`;
- `BOARDS = #courseIds` in place of the literal 7;
- a HELLO with one board hash per course (ten fields).

Peers on an older build would refuse the longer HELLO, much as they already refuse a different catalogue hash, which Thunder Bluff's board changes anyway. Whether to also bump the prefix or version is Codex's call. The HELLO stays far under the 240-byte message limit.

Tested on a scratch checkout of `ea2238c` with the patch applied: the whole Lua 5.1 suite passes (`python scripts/test_lua.py --runtime lua51`), `test_score_sync` and `test_score_sharing` included. `git apply --check` passes on `ea2238c`.

```diff
diff --git a/addon/AzerothKart/ScoreSync.lua b/addon/AzerothKart/ScoreSync.lua
--- a/addon/AzerothKart/ScoreSync.lua
+++ b/addon/AzerothKart/ScoreSync.lua
@@ -6,8 +6,9 @@ local Sync = {PREFIX="AZKSCR1", MAX_BYTES=240, MAX_PEERS=32, SEND_INTERVAL=1,
     HELLO_INTERVAL=60, REQUEST_TIMEOUT=120, MAX_ROWS=50}
 AK.ScoreSync = Sync
 local courseIds={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
-local courseCodes={"O","M","S","I","D","R","U"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway"}
+local courseCodes={"O","M","S","I","D","R","U","T"}
+local BOARDS=#courseIds
 local courseToCode,codeToCourse={},{}
 for i,id in ipairs(courseIds) do courseToCode[id],codeToCourse[courseCodes[i]]=courseCodes[i],id end
 local kartIds={"goblin_mortar_trike","steam_tank","dwarven_biker","dwarf_car",
@@ -59,7 +60,7 @@ function Sync.encode(message)
         and integer(message.hash,0,4294967295) and integer(message.count,0,Sync.MAX_ROWS) then
         text=table.concat({"1 E",message.code,decimal(message.hash),decimal(message.count)}," ")
     elseif message.kind=="HELLO" and integer(message.physicsVersion,1,2147483647)
-        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,7)==7 then
+        and integer(message.catalogHash,0,4294967295) and dense(message.hashes,BOARDS)==BOARDS then
         local parts={"1 H",decimal(message.physicsVersion),decimal(message.catalogHash)}
         for _,value in ipairs(message.hashes) do
             if not integer(value,0,4294967295) then return nil,"hash" end
@@ -106,10 +107,10 @@ function Sync.decode(payload)
         if codeToCourse[code] and stamp and n then return {kind="END",code=code,hash=stamp,count=n} end
     elseif tag=="H" then
         local p={};for field in rest:gmatch("[^ ]+") do p[#p+1]=field end
-        if #p~=9 or table.concat(p," ")~=rest then return nil,"hello" end
+        if #p~=BOARDS+2 or table.concat(p," ")~=rest then return nil,"hello" end
         local physics,catalog=number(p[1],1,2147483647),number(p[2],0,4294967295)
         local hashes={}
-        for i=1,7 do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
+        for i=1,BOARDS do hashes[i]=number(p[i+2],0,4294967295);if not hashes[i] then return nil,"hello" end end
         if physics and catalog then return {kind="HELLO",physicsVersion=physics,catalogHash=catalog,hashes=hashes} end
     end
     return nil,"message"
@@ -129,7 +130,7 @@ local function clock(s,now)
     s.now=now;return true
 end
 function Sync.new(options,now)
-    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,7)~=7 then return nil,"options" end
+    if not plain(options) or not H.NormalizeName(options.name) or dense(options.contexts,BOARDS)~=BOARDS then return nil,"options" end
     local store,writable=H.Load(options.store)
     if not writable then return nil,"store" end
     local s={name=H.NormalizeName(options.name),key=identity(options.name),contexts={},store=store,
diff --git a/tests/test_score_sync.lua b/tests/test_score_sync.lua
--- a/tests/test_score_sync.lua
+++ b/tests/test_score_sync.lua
@@ -3,7 +3,7 @@ local AK={}
 local H=assert(loadfile("addon/AzerothKart/Highscores.lua"))("AzerothKart",AK)
 local S=assert(loadfile("addon/AzerothKart/ScoreSync.lua"))("AzerothKart",AK)
 local ids={"test_oval","mirage_raceway","stormwind_city","ironforge_gp",
-    "darnassus_canopy","orgrimmar_canyon","undercity_slime"}
+    "darnassus_canopy","orgrimmar_canyon","undercity_slime","thunder_bluff_skyway"}
 local contexts={}
 for i,id in ipairs(ids) do contexts[i]={trackId=id,trackVersion=1,physicsVersion=11,
     lapCount=3,tickRate=60,rulesVersion=1} end
```

`ScoreSync` is the only module outside `Courses`/`Menu` that lists course ids. Multiplayer is unchanged: as for the other cities, Thunder Bluff is not in `RaceProtocol`'s track codes, and city multiplayer stays unwired.

## Other changes Codex must review

1. **`Courses.lua` and `CapitalCities.lua`:** Thunder Bluff is selectable. Its definition (version 1) has six `narrows`, one per bridge, at wall radius 54. It uses only existing fields, with no `Circuit` change.
2. **Tests:**
   - `test_circuit.lua` expects no coming-soon course and marks Thunder Bluff soon for one assertion.
   - It walks the six gates in order with a wall-free centerline, finds every bridge road up to its own wall (road at 52, wall at 56), and runs the gate-end and throttle loops. Thunder Bluff has no `elevation`, so the elevation check skips it.
   - `test_menu.lua` adds a soon fixture through its prepare hook.
3. **UI object counts are unchanged.** The eight pooled track buttons now show eight ready tracks, and the existing count assertions pass as they were.
4. **Install:**
   - New files, which need a full client restart: `Assets/Tracks/ThunderBluff/Background.tga` (16,777,234 bytes) and `Preview.tga` (1,048,594 bytes).
   - Changed: `CapitalCities.lua`, `Courses.lua` and `Menu.lua`, plus `ScoreSync.lua` with Codex's change.
   - One more 2048-square picture loads only when Thunder Bluff is selected; the staging/visible bound is unchanged.

## Tests performed

The cloud ran Python 3.13 and Lupa 2.8. The developer machine's Linux shell ran Python 3.10.12, Lupa 2.8 and its own Warcraft III extraction and sprite cache.

| Command / check | Result |
|---|---|
| `python scripts/build_city_tracks.py --wc3 … --check --city <each>` at `ea2238c` | **CHECK PASS** for `CapitalCities.lua` and all twelve pictures, on both machines, byte-identical. Thunder Bluff Background is `9ff1c444…d71781` and Preview `9c1ba186…eb8d9c8`. The other five cities are unchanged: Stormwind `ec016e7e…`, Ironforge `5cf1e688…`, Orgrimmar `3abf44b2…`, Darnassus `80a6715e…`, Undercity `caedb2c9…`. The developer machine rendered Thunder Bluff's 165 new sprites itself (90 s). |
| `python scripts/test_lua.py --runtime lua51` | **FAIL at `test_score_sharing` only** (the score-sync blocker above), on both machines. The suite stops there; the other 40 modules pass on both machines (before the stop or run with `--tests`), `circuit` and `menu` included. |
| The same with the score-sync patch, on a scratch checkout | **PASS**: the whole Lua 5.1 suite, in the cloud. |
| `python scripts/test_lua.py --runtime lua54 --tests <all but score_sharing>` | **PASS** on the developer machine (40 modules). `test_score_sharing` fails under Lua 5.4 at line 16 (`unpack` is nil). That failure already occurs at `aac1bdd` and is not from this branch. |
| `python -m pytest tests/test_circuit_boundary.py tests/test_leaderboard_store.py` | **24 passed** in the cloud. The developer machine has no pytest, so this was NOT RUN there. |
| `python scripts/export_score_catalog.py --check` | **CHECK PASS**, eight canonical boards, on both machines. |
| `python scripts/validate_project.py` | Only the 2 pre-existing Windows-path links in `PROGRESS.md` fail, on both machines. |
| `wc3casc.py list` with the sheet's rebuild patterns, against the owner's Warcraft III install | Every model and texture the picture uses matches (23 Thunder Bluff models, 6 textures). |
| `git diff --check` | Clean. |
| Review | The loop with its direction, plus follow-camera views of the junction, the lift, each bridge, the Elder and Hunter Rises, the faces and the rope fences ([image](../art/tracks/thunder_bluff_skyway-review.png)). |

**NOT RUN:** the client (the drive, the bridges' width, the look in the follow camera, loading, performance), any install, multiplayer, and the score sync with real peers.

## Client check (owner; NOT RUN; after Codex's review and a coordinated install)

[The client checklist's new section](../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-thunder-bluff-skyway-check-proposed-claudethunder-bluff) covers:

- the track screen and the Track button's cycle;
- loading the sixth city picture;
- the drive in order past the six gates;
- the bridges' width and the step onto each deck;
- whether the drop, the white streets and the rope edges read as his screenshots;
- the scores;
- the frame rate.

**A full client restart is needed**, because the files are new.

## Pending PROGRESS ledger entry (integrator to append; PROGRESS.md was not edited)

> ### 2026-10-25 ~19:45 CET — Claude / `claude/thunder-bluff`, Thunder Bluff Skyway
>
> - Thunder Bluff Skyway, the sixth and final Capital Cities Cup city, is selectable.
>   - It follows the owner's blue line, clockwise, from the lift round the Lower Rise and out to the Spirit, Elder and Hunter Rises over six rope bridges.
>   - Six gates, a 5,616-unit lap, full grip to the walls, and one `narrows` per bridge (wall radius 54).
> - New opt-in painter layers (the other five cities are byte for byte unchanged):
>   - `chasm`: the 400-unit drop off the mesas, with faces and Mulgore's plain;
>   - rope-plank decks;
>   - `rope_fence` posts and ropes along every street edge;
>   - whitened cobbles.
> - `build_city_tracks.py --check` PASS for all six cities, byte-identical in the cloud and on the developer machine.
> - The Lua 5.1 suite PASS except `test_score_sharing`: `ScoreSync` expects seven courses. Codex's patch is in the handoff, and the whole suite passes with it.
> - Catalogue check PASS; validator: only the 2 pre-existing `PROGRESS.md` links fail.
> - **Blocker:** not installable until Codex's score-sync change lands. **NOT RUN:** the client; install.

## Branch, commits and workspace

| Item | Value |
|---|---|
| Worktree / branch | `AzerothKart-Claude` / `claude/thunder-bluff`. The worktree previously held `claude/podracer-arrows-outline` `0afeedf`, unchanged. |
| Commits | On `aac1bdd`: `00d0d2a` (the reservation), `ea2238c` (Thunder Bluff Skyway: course, pictures, painter, catalogue, menu, tests, docs), `ed42c0b` (this handoff, with three doc clarifications: not installing alone; reversing the direction), then a workspace note. |
| Push | Owner only, because this session's git proxy refuses the repository: `git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" push -u origin claude/thunder-bluff` |
| Not done | No merge into `main` or any Codex branch; no tag, release, install or client input. Codex's files and worktrees were only read. |

**Workspace notes:**

- Commits are made in a cloud clone with this repository's local identity, then moved as git bundles (`local-artifacts/bundles/`), so the hashes are identical on the developer machine.
- Git runs from a Linux shell on the developer machine with `--git-dir=.git/worktrees/AzerothKart-Claude`, automatic maintenance off. It never prunes or garbage-collects.
- **Git's leftover files, removed.** Without delete access, this session's git commands could not clean up after themselves. They left:
  - six `tmp_*` hard links to finished packs in `AzerothKart\.git\objects\pack`;
  - an empty `objects\maintenance.lock`, from one automatic maintenance run;
  - an `index.lock` in `worktrees\AzerothKart-Claude`, from an aborted fast-forward.

  The owner approved deletes in the worktree and in `AzerothKart\.git`. Only those eight files were deleted, after checking that each `tmp_*` file shares its inode with a pack. The fast-forward then completed normally.
- **Updating the worktree.** It was first updated to `ea2238c` without deleting files: each file git could not replace was rewritten in place from `HEAD`. It was then fast-forwarded to the handoff. It is clean apart from the untracked `Claude outputs/` folder, where review images are left for the owner.
- **Warcraft III files:** Thunder Bluff's models and textures come from the same Reforged install. The sheet's rebuild patterns were checked against it.

## Next

1. **The owner:**
   - look at the review image;
   - say whether clockwise is right and whether the bridges look wide enough;
   - push the branch.
2. **Codex:**
   - review;
   - apply the score-sync change, or its own version of it;
   - integrate, then make a coordinated install with a full client restart.
3. **The owner:** the client checks above, especially the bridges' width at speed and whether the drop reads.
4. **Possible follow-ups:**
   - reverse the direction;
   - widen or narrow the decks (`TB_BRIDGE_RADIUS`, the test's road and wall points, a rebuild);
   - tune the faces' or the plain's colour after the client look.
