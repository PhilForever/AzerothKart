# Codex handoff — production maps and Claude course review

## Multiplayer recovery installed — 2026-10-29 19:23 +0100

Runtime **a82ba70** on codex/multiplayer-throttle-recovery is installed;
102source-installed and103backup files SHA256 verified. Friend ZIP
`../AzerothKart-MultiplayerRecovery-a82ba70.zip` has102verified entries/CRC.
Local receipt: local-artifacts/deploy-20261029-multiplayer-recovery/receipt.json.
No new runtime files; both clients update and `/reload`. Native repair remains
NOT RUN. Next single task: normal Mirage race past10s, finish and Play Again,
then bounded Print Probe diagnostic lines if trouble remains. Source/tests and
limitations below are current. No push/main merge/release; Claudeef0bb58 and
its existing untracked outputs remain unchanged.

## Native throttle repair ready for install — 2026-10-29 19:20 +0100

Branch codex/multiplayer-throttle-recovery, frombf42367/reservation764fa68.
LiveRace/SessionTransport now recover only known live snapshot throttles:
discard the refused pose, back off500→1000→2000ms, retain cooldown/reduced live
cadence through rooms/rematches, count terminal repetitions on acceptance only.
Real5s peer timeout/permanent/unknown/throwing errors remain. No packet, physics,
map, score-context or ceiling change. Copied Print Probe includes sticky raw
throttle code/time. Presentation/UI forecasts adapt to peer cadence with a
2500ms/151point hard cap, no new widgets; stale freeze remains bounded. Menu
gate audio removed, text/splits and other audio remain.

Final Lua51 six-module pass/93parsed: live_race session_transport presentation
ui menu multiplayer_integration. Catalogue14boards and diff checks PASS.
Validator retains only two historical broken skill links. Review found no
backend blocker. Native sustained capacity/turning/finish/rematch NOT RUN on
repair; previous70532 candidate failed near10s. Next: focused source commit,
backed-up verified install/ZIP, then the short normal race/rematch check in
[evidence](../evidence/2026-10-29-native-throttle.md). This is no release or
eight-player pass. Claude's separate checkout remains untouched; latest gates
are retained except the owner-requested sound removal. No future push inferred.

## Active native throttle recovery and stutter fix — 2026-10-29

Owner reports native70532 live races abort at9.58/10.10seconds with
send_throttled and no dropped/hitch frames, plus remote stuttering. Remove
gate ping. Own codex/multiplayer-throttle-recovery from cleanbf42367 reserves
LiveRace/SessionTransport cooldown and telemetry, Presentation/UI remote
forecast cadence plus related tests, Menu gate-sound calls and evidence.
Do not claim native capacity/smoothness pass from mocks; actual throttle is
a failed native gate for this build. Preserve explicit exits and real timeout
behavior, bounded traffic and peer-authority separation.

## Published combined foundation — 2026-10-29

Owner-authorized reviewed branches are on GitHub: codex/ice-drift-gates,
claude/menu-launch and claude/immersive-gates (remote hashes in PROGRESS).
Next coordinated visual branch should build from the combined foundation
so Physics16, the meter’s onIce handling and exact solo gate observation
are preserved. Do not install the older Claude-only branch over this build.
Current installed runtimeaa9ed46; native ice/gate check is the next task.

## Installed ice drift and gates — 2026-10-29 13:11 +0100

Runtime **aa9ed46** installed and102 source/installed files verified;102
prior files backed up. Friend ZIP `../AzerothKart-IceDrift-aa9ed46.zip` matches.
Both clients fully restart for geometry2/Physics16 and GateKit. Native feel,
remote smoothing and gate audio/appearance pending.
[Evidence](../PROGRESS.md). Next: owner-authorized feature publication.

## Reviewed ice drift and gates — 2026-10-29

Own codex/ice-drift-gates integrates Claudeef0bb58. Alterac geometry2/Physics16
supports normal drift/boost over all passable ice; old contexts stay saved.
Solo gate splits now capture exact step ticks; MP feedback is name-only.
15 focused Lua51 modules, catalogue and font-aware layout pass.
[Review](../reviews/2026-10-29-ice-drift-gates.md), [evidence](../PROGRESS.md).
Next: authorized install/feature push; native check pending.

## Active ice drift and gate integration — 2026-10-29

Owner requests review of Claude’s newest gates, drift/boost over the whole
Alterac ice, install and push. Review ef0bb58 on own codex/ice-drift-gates
from cleandf73e81; reserve Physics/test_ice, compatibility contexts/tests and
UI/Menu ice copy plus shared handoff/evidence docs. New ice Physics16 keeps
older scores separate; retain all prior work. Publish reviewed feature
branches only, no main merge, forced push or release. Native checks pending.

## Installed reviewed menus — 2026-10-29 07:56 +0100

Runtime **c8a3eed** installed and101 source/installed files verified;100
prior files backed up. Friend ZIP `../AzerothKart-Menus-c8a3eed.zip` verified.
Claude6098e73 is integrated, its worktree unchanged. Full client restart
required; native menu/tooltips/loading check pending.
[Evidence](../PROGRESS.md), [review](../reviews/2026-10-29-menu-launch.md).

## Reviewed launch menus — 2026-10-29

`codex/menu-launch-review` integrates Claude6098e73, pooled browsers/portraits,
Help/Credits and quieter race diagnostics. Added overflow-page identity/state
regressions and Arathi boost exception. Focused Lua51 and final font-aware
layout check pass. [Review](../reviews/2026-10-29-menu-launch.md),
[evidence](../PROGRESS.md). Native appearance/tooltips/loading pending;
no gameplay/version change. Next: verified install and user menu check.

## Active menu review and conditional install — 2026-10-29

Owner requests review/install of Claude’s latest work. Review `6098e73` on
`codex/menu-launch-review` from cleanfcd1273. Reserve integration regressions,
menu fixes if needed and shared evidence/status docs; preserve Claude’s
checkout, installed runtime858913b and player data. Focus on pooled callback
identity, paging, highscore contexts, multiplayer transitions and layout.
Native appearance remains pending; no push or release inferred.

## Installed Alterac Valley — 2026-10-29 00:41 +0100

Runtime **858913b** installed: reviewed Claude `ee4ac0c`, Physics15 ice,
solo/two-peer one-run sprint, bounded14-board sharing.99 installed source
files and95 prior backup files verified; friend ZIP
`../AzerothKart-Alterac-858913b.zip` matches. Full client restart required.
Native ice/forecast feel, seams and performance pending;
[review](../reviews/2026-10-29-alterac.md) and [evidence](../PROGRESS.md).
Claude’s worktree remains separate; no push/main/release.

## Alterac integrated candidate — 2026-10-29

Reviewed Claude `ee4ac0c`; own `codex/alterac-integration` adds Physics15 ice
and query, registration in solo/two-peer flow, one-run target/raceE/scoreV,
fourteen score contexts and154-byte HELLO.19 focused Lua51 modules pass;
see [review](../reviews/2026-10-29-alterac.md) and [PROGRESS](../PROGRESS.md).
Native ice prediction during slip changes can need corrections (500ms audit
peak44.7units); live feel/seams/frame cost are pending. Next: verified install
and user drive. Preserve old records, source ownership and existing budgets.

## Active Alterac review/integration — 2026-10-29

Owner requests review of Claude `ee4ac0c` and implementation if acceptable.
Reserve opt-in ice physics/query, race-start/live validation, course/protocol/
score registration and tests; review tiled scenery transaction before install.
Work on `codex/alterac-integration` from clean429e6d1; preserve Claude’s
checkout, Arathi v3 and all historical records. Native checks remain pending.

## Installed Arathi open grass — 2026-10-28 19:05 +0100

Runtime **3e3e056** is installed, with independently verified94 source files
and94 prior backup files; the matching friend ZIP is
`../AzerothKart-ArathiOpenGrass-3e3e056.zip`. Claude `445c322` is integrated
without changes to its worktree. Full client restart is required. Native
boundary alignment, shortcut balance and performance remain NOT RUN.
[Evidence](../PROGRESS.md).

## Arathi open grass reviewed candidate — 2026-10-28

`codex/arathi-open-grass` merges Claude `445c322` and opens selected former
fence edges to slow grass. Arathi geometry3 retains Physics14/AZKRUN2 and
has a separate score context. Existing tracks and old saves are preserved.
The generated collision mask and opt-in Circuit sweep pass focused checks;
client feel and natural-edge alignment are NOT RUN. Full details, limitations
and potential shortcut balance are in [review](../reviews/2026-10-28-arathi-open-grass.md)
and [PROGRESS](../PROGRESS.md). Next: verified install and user playtest.

## Active Arathi open-grass change — 2026-10-28

Owner requests drivable slow grass beyond the former fences, out toward the
map edges. Reviewing Claude `445c322` on `codex/arathi-open-grass`; reserve
Circuit geometry, generated Arathi collision data, score/version tests and
shared contract/progress documents. Preserve the approved Arathi grass-boost
rule, other courses, Claude’s worktree and old records. Review natural boundaries
and checkpoint integrity before installing; native driving stays pending.

## Installed Arathi v2 — 2026-10-28 17:35 +0100

Runtime **4dd8071**, `codex/arathi-v2-integration`, is installed and the
matching `../AzerothKart-ArathiV2-4dd8071.zip` was verified. 93 installed
source files and 94 prior backup files were independently hashed. No changes
to Claude’s worktree, SavedVariables or other addons. Full client restart
required; native play and shortcut balance remain NOT RUN. [Evidence](../PROGRESS.md).

## Arathi v2 integrated candidate — 2026-10-28

Claude `0b27c02` was reviewed and merged into `codex/arathi-v2-integration`.
Arathi geometry2 is selectable solo and in the existing two-player lobby;
Physics14 preserves active boost up to normal road speed on its grass. Other
tracks retain their rules and old score contexts; flat AZKRUN2 is unchanged.
Only Warsong keeps the arrow. See [review](../reviews/2026-10-28-arathi-v2.md),
[contract](../API_CONTRACTS.md) and [test evidence](../PROGRESS.md). Native
checks remain NOT RUN. Next: verified install and user playtest. Claude’s
worktree is untouched; no push, release or main merge.

## Active Arathi v2 review and conditional install — 2026-10-28

Owner requests check/install if it passes. Clean1fbea6b; installed8bf3218.
Review Claude0b27c02/candidate1d6f4f2 and grass-plaza040dc78 on own
`codex/arathi-v2-integration`, without touching Claude's checkout/outputs.
Owner's prior documented choice assigns boost-over-grass to Codex, so reserve
Physics, RaceStart, LiveRace and Courses' Arathi opt-in, the associated tests,
score catalogue/compatibility pins, shared contract/status/progress and this
handoff. No change to old-track handling or transport cadence.

Plan: reviewed grass plaza and art; add opt-in Physics14 for Arathi v2 so an
active boost keeps ordinary road-speed capability on grass; unboosted grass,
brake/wall and all other courses retain their behavior. Keep flat AZKRUN2 and
old scores; prove deterministic timing and two-client negotiation with focused
Lua51 tests. Integrate approved Claude history, back up/hash-verify user-requested
install, and build a matching friend ZIP. Native driving remains pending; no
push/main/release.


## Installed Arathi Basin checkpoint — 2026-10-28 14:43 +0100

Runtime **8bf3218**, branch `codex/arathi-integration`, merges approved Claude
**3b85407** with raceD/scoreB registration, bounded thirteen-board sharing and
solid-aware guide correction. [Review](../reviews/2026-10-28-arathi-basin.md)
records the reachable barn bug, bounded fallback and exact executed evidence.
Fourteen focused Lua51 modules/87 files parsed pass;13-board export passes.
Native game/peer/score/guide frame cost remain NOT RUN; two old validator links
still fail. Guide hides if no checked route point is clear.

Installed in classic_beta AddOns/AzerothKart. All93 source/installed and92
prior backup files independently verified; legacy extra retained. Friend ZIP
`../AzerothKart-Arathi-8bf3218.zip` has93 entries,88,830,943 bytes,
SHA256 `32174DF6E0BD3699F2C4D339696E45A48424732B2EEF60E78CA40C4716AADD70`. [Full receipt](../PROGRESS.md); audit and backups
are under ignored `local-artifacts/deploy-20261028-arathi/`.

Arathi uses geometry1, flat Physics12 and three laps; surveyed slopes are
visual only. Existing12 map contexts and historical scores remain intact.
Fourteen-slot HELLO is145 bytes including prefix under the existing158-byte
ceiling; older thirteen-slot peers need the update for complete catch-up.
Both clients need a full restart for new texture paths. Original Claude branch
and outputs remain untouched; no push/main/release.

**Next:** owner drives the two bridges and both Stables routes, checks the guide
and completes three laps; same-build friend test can follow.


## Active Arathi review and conditional installation — 2026-10-28

Additional narrow shared-interface reservation: Arathi's guide can point through
the Stables barn because Circuit.isDrivable reports road grip without expanded
solid clearance. Add a separate read-only Circuit.isGuideDrivable query and
consume it in Presentation.clearLine when available, with exact reachable-yard
and both-route regressions. Existing physics/surface/isDrivable behavior remains
unchanged. The change is coordinated here on the integrator branch; Claude's
source branch and its worktree stay untouched.

Owner requests review and install if acceptable. Base clean93270b1, installed
Warsong v3 runtime a51b60e; own branch codex/arathi-integration. Claude's
candidate3b85407 is coming soon pending Codex-owned registration. Review its
course/geometry/presentation and inspect score/protocol compatibility; preserve
Claude's worktree and existing outputs. If approved, integrate/enable Arathi,
assign bounded race/score IDs, retain the existing twelve boards/transport
budget, run focused tests, back up and hash-verify the requested installation,
and make a matching friend ZIP. Do not change slope physics, push, release,
merge main, reset worktrees or alter player data. Exact executed evidence and
native checks pending go in PROGRESS and this handoff.


## Installed Warsong v3 checkpoint — 2026-10-28 12:00 +0100

Runtime **a51b60e**, branch `codex/warsong-v3-integration`, integrates approved
Claude **5cee515** / implementation **d9750f5**. [Review](../reviews/2026-10-28-warsong-v3.md):
no blocker; eight focused Lua51 modules/85 parsed files,12-board catalogue,
independent legal finish/1258 arrow-rays/descent fades/history checks PASS.
Native checks, repeated full46/Lua54 and art rebuild by Codex NOT RUN. Validator
still has two historical expired links. No release/eight-player gate changes.

Installed directly into the existing classic_beta AddOns/AzerothKart folder.
All91 source/installed and92 prior backup files independently SHA-256 verified;
legacy extra preserved. Matching friend ZIP `../AzerothKart-WarsongV3-a51b60e.zip`,
91 entries,76,803,219 bytes; SHA256
`A2846C6A27FBC1CBD8D23A6B0B4B3762A7895559A13B90F66E486208C280928F`.
[Full deployment evidence](../PROGRESS.md); ignored audit/preflight/receipt in
`local-artifacts/deploy-20261028-warsong-v3/`. Full restart recommended for the
replacement textures; both multiplayer clients need geometry3.

Both bases run outside-ramp→lobby→flag→tunnel. Four floor transfers/lap, two
pads, seven gates, solid mid stumps and east-side grid/finish. Warsong stays
Physics13/raceC/scoreW; v1/v2 history and eleven Physics12 map contexts stay
saved. No handling, authoritative engine or transport changes. Original Claude
checkout stays5cee515 with existing outputs. No push/main/release.

**Next:** owner tests v3's route, covers down climbs, guide, finish and3-lap
results, then same-build friend race/rematch when available. Claude can inspect
its diff to this branch before merging into a fresh feature branch; no command
was run in its checkout.


## Active authorized integration/install — Warsong v3, 2026-10-28

Owner requests review and installation if acceptable. Clean8ed25f4, installed
5871f06. Own codex/warsong-v3-integration; review exact Claude5cee515/d9750f5
without mutating its checkout/outputs. Reserve this handoff, dated review,
shared current-version contracts/status/PROGRESS and ignored deployment assets.
Plan: inspect mirrored route/finish/ramps, copied presentation changes and
version3 score/session pins; run focused Lua51/catalogue checks; if approved,
merge histories, commit tested source, verify/back up current installation,
install and create matching friend ZIP. No new handling/network feature,
GitHub push, main merge, player-data change or release.


## Installed Warsong v2 checkpoint — 2026-10-28 10:15 +0100

Runtime **5871f06**, branch `codex/warsong-v2-integration`, integrates reviewed
Claude **0794343** / fixes **c362f4a**. Both original P2 findings are resolved;
[review addendum](../reviews/2026-10-28-warsong-v2.md#fix-review-addendum--2026-10-28-1012-cet).
Eight focused Lua51 modules/85 parsed files and12-board catalogue checks PASS.
Independent exact-corner/all1179 visible rays and flag/refusal mutations PASS.
Native checks, full46/Lua54 repetition and art rebuild by Codex NOT RUN; the
structural validator retains two historical expired links.

Installed into the existing classic_beta AddOns/AzerothKart folder. All91
source/installed files and92 prior backup files independently verified, legacy
extra preserved. Friend ZIP `../AzerothKart-WarsongV2-5871f06.zip` has91 entries,
76,877,177 bytes, SHA256
`BF79633478560FBB6C6F869233FB57641051FF11D88D0261BB1FE61B7267F70A`.
[Full deployment receipt and next steps](../PROGRESS.md). Receipt/audit scripts
stay under ignored `local-artifacts/deploy-20261028-warsong-v2/`.

Warsong geometry2/Physics13 has the surveyed14-room/two-ramp route, two tunnel
covers, open bases, seven checkpoints and two pads. The copied-floor route
arrow selects a sampled clear intermediate target; no physics/transport writes
or UI allocation. V1 scores remain stored; other eleven Physics12 boards and
AZKSCR2 limits are unchanged. Full restart recommended for replacement textures;
both multiplayer clients need the same v2 geometry. No push/main/release.
Original Claude checkout remains0794343, tracked-clean with its existing outputs.

**Next:** owner tests the v2 front-yard arrow, tunnel fades, visible checkpoints
and three-lap finish, then same-build friend race/rematch when available.


## Active authorized integration/install — Warsong v2, 2026-10-28

Owner explicitly requests installation if Claude's fixes pass review. Clean
6b4519f, installed9b7d6df; own codex/warsong-v2-integration. Review exact
Claude0794343/c362f4a and prior v2d5fabbf, preserving its branch/worktree/outputs.
Reserve this handoff, review addendum, shared current-version contracts/status/
progress and scoped integration/deployment scripts/artifacts. No gameplay or
handling changes. Plan: confirm original arrow/invalid-test failures resolved,
merge reviewed v2, run focused Lua51/catalogue checks, commit tested source,
back up/hash-verify AddOns installation and produce matching friend ZIP.
Both clients update; native testing remains pending. No push/main/release.


## Review complete — Warsong v2 d5fabbf, 2026-10-28

Review-only `codex/warsong-v2-review` from clean47777d0; original Claude
checkout staysd5fabbf/claude/warsong-v2, tracked-clean with existing outputs.
[Findings/evidence](../reviews/2026-10-28-warsong-v2.md). No source integration,
installation, push/main or player-data change. Installed9b7d6df stays current.

Hold for corner-safe guidance: validfloor1(390,1685), nextGate4, gives heading
−42.503degrees and hits the front-yard wall after36 of46 visible units. An
endpoint-only check misses it. Also replace test_warsong41–48's90–100unit
jumps, which exceed MAX_STEP16 and pass even without solids, with legal-step
collision/gate tests. Independent tapes show actual flag/wall geometry works.

Candidate Lua51focused7modules/85parsed PASS; additionalgrid/admission review
PASS, catalogue12/old11contexts unchanged PASS, independent v1history/v2NEW
compatibility PASS, read-only survey/asset checks PASS. Validator has only2old
links. Native/full46/Lua54/artrebuild NOT RUN by this review. Claude's newsource
is a substantial layout/navigation improvement, but the arrow complaint is
not fully resolved. No physics/transport/score-code changes needed.

**Next:** Claude fixes the guide bend and strengthens legal movement/gate
regressions; Codex reviews exact fixes before the requested future integration.


## Active review — Warsong v2, 2026-10-28

Owner forwards Claude's Warsong update. Base clean47777d0, installed9b7d6df;
review exact Claude d5fabbf/claude/warsong-v2 in its existing checkout without
mutating it. Own codex/warsong-v2-review. Reserve this handoff, a dated review
and PROGRESS only. Read-only review/tests cover geometry, navigation/roof/gate
presentation, survey/pipeline and exact version2 score/session compatibility.
Do not infer new push/install authority from Claude's handoff text. No source
merge or player-data change during review; finish with concrete disposition.


## Installed checkpoint — Warsong registration, 2026-10-27 18:43 +0100

Runtime **9b7d6df**, branch `codex/warsong-registration`, merges approved Claude
**79792cd** with Codex registration/mixed-score support; original branches and
worktrees preserved. Installed directly to the owner's existing classic_beta
AddOns/AzerothKart target. All91 source/installed files and86 prior backup files
independently verified, legacy extra preserved. Matching friend ZIP:
`../AzerothKart-Warsong-9b7d6df.zip` (91 entries, 75,295,914 bytes),
SHA256 `BABA4FED92BB79A4BB84109ED182CAA082F69B3D6F9A3C3296B0DD3ED79E3810`.
[Deployment/evidence](../PROGRESS.md), ignored receipt/audit in
`local-artifacts/deploy-20261027-warsong/`.

Warsong raceC/scoreW is enabled solo/two-peer,3 laps/Physics13. Old eleven
contexts remain Physics12; no score migration. AZKSCR2/schema2 requires both
peers update,136B HELLO/150B maximal row under unchanged158B ceiling. Full
restart required for six new paths. All46 Lua51 modules and13 Python store
tests PASS; current catalogue12 PASS. Native/Lua54/art rebuild not executed
by this integrator; validator retains2 historical broken links. No native or
8-player/release acceptance. No push/main integration was authorized or done.

Claude may inspect `git diff 79792cd..codex/warsong-registration` and, after
checking its own status/reservation, merge this integration branch into a new
Claude feature branch. No command was run in its checkout. Preserve exact
geometry/Physics context selection, copied rendering state, roof-load guards,
flat draw-layer reset and score packet bounds. Named Claude handoff unchanged
beyond its authored incoming merge.

**Next task:** native Warsong three-lap test and same-player Mirage rematch on
both fully restarted clients, plus idle score receipt/old-board retention.


## Combined Warsong candidate ready for install — 2026-10-27

`codex/warsong-registration` preserves base4a573cc and reviewed Claude79792cd
in one merge. Registration raceC/scoreW enables Warsong three-lap solo/two-peer
flow on Physics13; old11boards remain12. AZKSCR2/schema2 uses13fixed hexdigest
slots/exactcontext hash,136BHELLO/150BmaxROW; native158ceiling unchanged. Both
peers update; saved histories/Oval remain intact. [Contract](../API_CONTRACTS.md),
[ADR0023](../adr/0023-mixed-version-score-sync.md), [executed evidence](../PROGRESS.md).

All46Lua51modules/85files PASS; focused9plus delegated2PASS, catalogue12PASS,
13PythonstoretestsPASS, diffcheckclean. Validator retains only2oldexpiredlinks;
Lua54/native/artrebuild NOT RUN. Real Physics under heading-assisted delayed
Core/Menu doubles completes3laps/12floorchanges/6pads then same-peer Mirage
rematch restoring flat draw order without solo scores or budget change.
Productionpool91/96/151 offline. No product bug found in the rematch; fixture
needed the real guest results Play Again action before joining next round.

Preflightinstalled736ac2f matches85priorhashes,86totalfiles including legacy
extra. Newsource91files includes6newpaths; authorized install/package is next,
with fullrestartrequired. Exact runtime/backup/ZIP receipt follows. Original
Claude checkout stays79792cd with existing outputs; no push/main/release.


## Active integration/registration/install — Warsong, 2026-10-27

Owner authorizes Warsong registration, mixed-version scores, approved Claude
integration and installation. Clean4a573cc, installed736ac2f; own new branch
`codex/warsong-registration`. Merge reviewed Claude79792cd, preserving both
histories and every original worktree/untracked output.

Reserve course/race/peer IDs and relevant tests, ScoreSync mixed12/13 bounded
catalogue/codec plus tests, native ScoreSharing prefix/delivery/tests, actual
Warsong menu/session/rematch integration regressions; minimal UI/Menu test
catalogue adaptation; optional LayeredTrack defensive rule review; server
example catalogue/export, shared API/score/progress/handoff/deployment docs.
Claude owns art/rendering and approved roof/layer fixes, retained unchanged.

Plan: Warsong inviteC/scoreW, current11Physics12 and Warsong13 contexts kept
separate. Versioned compact HELLO with per-context catalogue hash removes the
single-global-physics assumption and stays within158B including prefix; no
traffic-rate increase. Keep all saved/retired histories. Run focused combined
checks; complete backed-up/hash-verified AddOns install and matching friendZIP.
Actual client feel/networking remains pending; no new push/release/main merge.

## Fixes approved — Claude79792cd, 2026-10-27 18:19 CET

Owner asks review latest fixes. Continue documentation-only review on clean
2c32f13/`codex/warsong-review`; reserve this handoff, original review addendum
and PROGRESS. Reviewed79792cd (d832966 source/8e2cee1 regressions), no source
merge, enabling, push or installation. Original Claude checkout/outputs intact.

Both previous P2 findings are resolved. Required roof loads are checked before
scenery commit; false/nil/throw preserve prior Mirage state/picture, Start
refuses unready roofs, Ready refuses track_unavailable and reopen retries/
recovers. Opponent actual layer and cache restore0 after either3/-5 floor,
including real copied live-view mocks. Smoke/wind puffs now draw above roofs
when high and restore ARTWORK6 on ground/flat; no new objects/physics writes.

Actual Lua51 `ui menu warsong presentation multiplayer_integration` PASS5,
85sources/tests parsed; independent in-memory original failure paths PASS.
Score export PASS11; diffcheck clean. Structural validator only2oldexpired
links, not a full pass. Native/full46/Lua54/art rebuild NOT RUN by this review;
assets/data are unchanged from priorreview. Current pool91/96/151.

Approve Claude's source fixes; no new blocking review finding. Remaining work
is Codex registration, not another Claude correction: race/score IDs, bounded
mixed Physics12/13 score catalogue and full layered course integration. Preserve
the158B ceiling, old11boards and flat12 behavior. Then coordinate installation.
Warsong stays coming soon until that work; installed736ac2f remains current.

## Review complete — Claude Warsong bf94d2b, 2026-10-27

Owner asked review only. [Findings/evidence](../reviews/2026-10-27-warsong-layout.md).
Two concrete P2 corrections before enabling: essential Roofs.tga load failure
currently still allows layered Start, and clearing opponentSublevel prevents
restoring its actual draw layer on flat-map return. Reproduced using existing
UI mock in-memory, no Claude file changes. Main/optional routes, grids and
coming-soon/menu isolation show no blocking defect. Lua51focused6modules PASS,
85parsedfiles; catalogue11PASS; validator only2oldlinks, no full pass claimed.
No source merge, register, push/install or native claims; installed736ac2f.

Next exact task: coordinate the narrow roof readiness/rollback and opponent
layer fixes in UI/layoutTrack/SelectTrack scopes plus tests, then integrate.
Native/current code budgets are91/96/151. Planned registry work needs new IDs,
mixed12/13ScoreSync and a deliberately bounded digest contract (full-range
appendwould166Bvs158ceiling; literal13is158exactly). Keep existing11boards,
Physics12 behavior, frame lease and traffic history. Generator's proposed
own-floor/end-only room adjacency check is optional defensive follow-up;
current Warsong already follows it.

Do not edit/repoint Claude's owned worktree. Its branch remainsbf94d2b with
only its existing untracked outputs. Native course/roof/arrow/feel/memory checks
and full46/Lua54/art rebuild were NOT RUN in this review.

## Active review — Claude Warsong layout, 2026-10-27

Owner asks review only. Clean5c481d4, own branch `codex/warsong-review`;
inspect Claude bf94d2b (51304df/28c86bc), a direct descendant of this foundation.
Read its latest canonical handoff and inspect isolated geometry/route/pads,
roof/floor/arrow presentation and coming-soon/catalogue separation. Run focused
Lua51 against Claude's exact source without editing its tracked/untracked files.
Reserve only this handoff, a dated review and PROGRESS for findings/evidence.
No source integration, enabling, registration, push or deployment inferred from
this review request. Installed runtime remains736ac2f. Preserve all worktrees.

## Ready for Claude: Warsong foundation — 2026-10-27

Tested feature/merge commit `60a9d77` on `codex/layered-track-foundation`
preserves current Codex source and Claude's docs-only1d776cb plan. Working tree
is clean after this handoff. Installed runtime remains736ac2f; no new selectable
map/art was made, so this developer foundation was not installed or packaged.
No push/main/release or other-worktree mutation. Original Claude worktree stays
1d776cb/claude/warsong-plan with its untracked Claude outputs untouched.

**Codex accepts floors and Boots pads for this first contract.**
Read [LAYERED_TRACKS](../LAYERED_TRACKS.md) before authoring. Explicit0/1 floors,
own-floor solids/gates, bidirectional straight ramp portals, scalar transfer
split and swept per-pass pads. Ramp interiors are reserved: two ordinary floors
may overlap, but a lower corridor cannot run under a transition ramp in this
version. Longer curved banana routes can join a straight transition. No drops,
gravity, continuous slope force or separate-base start. Actual portal exits
validate at runtime; constructor proves centre connections, not the whole width.

Root independent review fixed the exact16gap second-ramp bypass; author gaps
must be strictly>16plusnumericmargin. Physics12, all current11contexts and flat
15fieldstates remain exact. Feature-version13 only opted-in tracks. Layered
AZKRUN3explicitlevel still40+7bytes; ordinary AZKRUN2 and native pacing remain
unchanged. PeerSession optional complete trackPhysics map prevents old-client
feature GO. Renderers consume UI.state.level, peer/grid level and
UI.opponentLevel without changing authority or inferring a floor from x/y.

**Claude next:** author Warsong layout, original/referenced art with provenance,
pooled roofs/fades and Warsong-only arrow against this contract. Use the current
combined source, never install its older standalone branch over736ac2f. Keep
playable registration for Codex integration: new course/race/score IDs and
mixed Physics12/13 ScoreSync catalogue support are NOT implemented yet and
must precede enabling/installing the map. Room doors, drop-offs and separate
base starts still need owner decisions when the layout reaches them.

Shared local repository synchronization, only after Claude reviews this diff
and confirms a clean tracked working tree (do not reset/delete outputs):

```powershell
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" status --short
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" switch -c claude/warsong-layout
git -C "%USERPROFILE%\Downloads\Forever_Addons\AzerothKart_Codex_Project_Pack\AzerothKart-Claude" merge --no-ff codex/layered-track-foundation
```

These commands were NOT executed in Claude's checkout. Review may use local
refs; no GitHub push is necessary to access this shared local branch.

Actual focused Lua51 PASS14distinctmodules/83parsedfiles; exact commands in
PROGRESS. New real720tick LayeredTrack/Physics/Checkpoints tape matches every
state at30/60/144Hz; all3flatgoldens retained; codec/start/delayed native adapter
and existing UI/menu/three-round rematch checks pass. Export PASS11boards,
diffcheck PASS. Structural validator only2historical expired links, no full
pass. Actual client/roof/map/feel/performance NOT RUN. No manual probe requested.

## Active foundation — Warsong floors and pads, 2026-10-27

Owner explicitly forwards Claude's floors/boost-pad request. Basea1b1d84,
installed736ac2f; own `codex/layered-track-foundation`. Review/integrate only
Claude's documentation plan1d776cb (no map/art implementation). Reserve new
LayeredTrack/test; opt-in Physics/pad tests; Checkpoints/PeerSession/RaceGrid/
RaceStart/LiveProtocol/LiveRace/SessionTransport/Core level/compatibility hooks
and relevant tests; read-only Presentation/UI level hooks; bothTOCs/test registry;
SoloRecords per-track version and shared contracts/ADR/handoff/PROGRESS.

Plan: explicit levels0/1 and axis-aligned authored ramp portals; own-floor
collision/gates, no xy-based floor inference. Pads once per resolved swept
entry with floor-correct segments. Physics12/flat states/boards remain exact;
feature-version13 only opted-in tracks. Layered telemetry v3packslevel into
unused drift values, same40bytes; native admission validates per-track version.
Rendering receives explicit level; Claude owns roofs/arrow/map. Drop-offs,
separate-base starts, new production Warsong ID/art/score code and mixed-physics
score catalogue remain separate integration work. No made-up playable map,
public release or new traffic budget. Focused offline proofs before handoff;
current flat gameplay need not be reinstalled for a developer-only foundation.

## External evaluation review — 2026-10-27

Owner supplies Gemini's project-state evaluation for review. Clean base684fc2d,
runtime/installation736ac2f unchanged. Own documentation-only branch
`codex/external-review-20261027`; reserve this handoff, the dated external review
and PROGRESS entry. Attachment recommendations are proposals, not authorization
to change release scope, version/TOCs, main, assets, traffic or distribution.
Read code/current evidence; no redundant source tests/install/native interaction.
[Verified findings](../reviews/2026-10-27-external-evaluation.md) distinguish
implemented content from native acceptance. Eleven maps/ten karts/two-player
source are real; newest native sprint/smoothing/discovery gates remain open.
Elevation is art-only, channel nonreceipt was a private-server observation,
and two-player launch is not an approved replacement for the eight-player goal.
Keep next native task unchanged: matching-build friend sprint/rematch and
peer smoothness; current score-discovery receipt also still needs evidence.

## Installed all-course/smoothing build — 2026-10-27 08:40 CET

Runtime `736ac2f`, branch `codex/sprint-multiplayer-smoothing`, is installed.
All85source/target hashes and86prior backup files independently verified;
legacy extra preserved. Ignored deployment root
`local-artifacts/deploy-20261027-sprint-smoothing/`, backup ID
`20261027-083852-962-ffecdbfa5df64d2d859e3f051a064eca`.
Friend ZIP `../AzerothKart-AllMapsMP-736ac2f.zip`:85entries/71,171,102bytes,
SHA256 `1A8349F72CC38C4A38F5EAD79DC9971062F678156CDCCF837563C630A56A37A2`.
No new paths; reload from3f1b3fe sufficient. Both PCs need this version for
the new sprint codes. Actual native feel/sprints NOT RUN; no push/release.

Source/test details and preservation constraints are immediately below and in
PROGRESS/API_CONTRACTS. All11maps/two peers, actual1/3target, same-player room;
position corrections are private/read-only and only geometry-blocked episodes
have a600ms fallback. Preserve no-periodic-reseed regression for legal steering.
Local Physics12, art and score contexts untouched. No8-player acceptance.

Next exact task is owner's one friend race on a Scarlet sprint, then same-peer
Play Again/map change while evaluating remote turns/braking/wall corrections.
No additional standalone probe or broad offline retest before that feedback.
Original Claude worktree remains e3c82ad; review/merge this newer branch only
in a clean next feature branch, never reset or install its older source alone.

## Tested all-course multiplayer candidate — 2026-10-27 08:37 CET

`codex/sprint-multiplayer-smoothing`, from4d9f7a8/reservation5e3902c, opens all11
courses to existing two-peer races. Actual geometry supplies target1/3 through
invite, clock handoff and live terminal bounds; new codes8/9/A/B, unchanged
wire lengths/cadence. Same-player room/results/rematches retained. Native
adapter always passes copied trackLaps; legacy direct callers may omit it.

Remote x/y revisions now reconcile the old trajectory at current packet time,
with scalar error decay and collision sweeps. Presentation.remoteCorrection
is pure; UI private remoteX/Y/offset/time/blockedSince never feeds physics.
Only geometry-blocked correction expires after600ms, across fresh packets;
unblocked steering must not be periodically reseeded. Repeated clock draws
cannot advance correction. Clear history on grid/Stop/session/stale/terminal.
No art/score context/Physics12/traffic/pool change (90/91/150).

Final focused Lua51 PASS11modules/all80parsedfiles (see PROGRESS exact command),
all11grids, four native-mocked sprint/rematch sequences and actual three-round
Core/Menu flow including sprint. UI brake maxstep66.667→6.667/packet3.333 in
2Hz/350ms/60Hz mock. Export PASS11boards; diffcheck PASS. Validator only2expired
historical skill links. Native NOT RUN, no broad/Lua54 repetition or milestones.
Next: focused commit, backed-up85-file install and friend ZIP, then simple
owner/friend sprint/peer-stutter/rematch check. Same runtime paths: reload from
3f1b3fe suffices; older missing-art installs require full restart.
Original other worktrees/tips/untracked outputs preserved. No push/release.

## Active task — all courses and remaining remote stutter, 2026-10-27

Owner requests every new map in multiplayer and reports remaining stuttering.
Clean base4d9f7a8, installed runtime3f1b3fe. Own new branch
`codex/sprint-multiplayer-smoothing`; other worktrees/tips stay untouched.
Reserve course admission, pure control/grid/live sprint rules and their tests;
UI live-opponent presentation/reset regions and Presentation remote helpers,
tests/test_ui and test_presentation; shared menu capability/lap labels only
where needed; API/production/ADR/PROGRESS docs. No visual assets or unrelated
menu redesign. Scope: eleven current courses, two peers, one-run Scarlet
completion/rematch and corrected display continuity. Preserve Test Oval
retirement, full countdown, score eligibility and current158-byte/2-send budget.
Trace/reproduce display stutter offline; add bounded read-only reconciliation
if supported by evidence. Focused checks, backed-up install/matching friend ZIP
follow; native feel remains pending. No eight-player capacity or release claim.

## Installed reviewed integration — 2026-10-26 21:14 CET

Runtime `3f1b3fe`, branch `codex/claude-race-integration`, is installed and
committed. [Review](../reviews/2026-10-26-claude-visual-integration.md) and
[deployment receipt](../PROGRESS.md) record tests/corrections and limitations.
All85source/target and85prior backup files independently hashed;86installed
files include the unchanged legacy extra. Backup ID
`20261026-211330-182-12bf1d52b9d04a30aa045823e40bd41e`, deployment root
`local-artifacts/deploy-20261026-claude-visuals/`. Friend ZIP
`../AzerothKart-ClaudeVisuals-3f1b3fe.zip`:85entries/71,169,577bytes; SHA256
`A79B1F35CD6040BAD37F3FF58B0354267748D0F57D91D145FF406F4D5ABA8683`.
Full restart required for new atlas/resized sheets. No native check/push/release.

Claude originals a4fe2d5/8511d8c/e3c82ad remain unchanged. Review exact additive
transaction API before extending results: saved playerName/placement, optional
priorPersonal snapshot on Publish for cold activation. Final MP results use
the retained backend snapshot, not sequential Presentation standings. Preserve
same-player room actions and quiet refresh; never infer player identity from
equal-time rows. Peer wings require fresh running data. Current G3/L3/A2/C3.

Next user check: restart, Gryphon beat/glide, solo finish screen, then later
same-friend rematch/map change with matching ZIP. No standalone transport probe.
For Claude's next task, inspect this reviewed diff from caab661. After its own
clean-tree check/review it may merge `codex/claude-race-integration` into its
next feature branch; do not reset/repoint the currently owned worktree. No
synchronization command has been executed in either original checkout.

## Reviewed source ready for installation — 2026-10-26 21:09 CET

`codex/claude-race-integration` combines the current rematch backend with Claude
e3c82ad, carrying8511d8c/a4fe2d5. [Review/corrections/tests](../reviews/2026-10-26-claude-visual-integration.md).
Focused seven-module Lua51 coverage, exact score transaction metadata, cold
first-save regression, all10outlines, Celebration and11board export pass.
Structural validator: only2historical expired skill links. Native NOT RUN.
G3/L3/A2/C3 current boards, preserved history, tied/pending results and same-player
Play Again/map flow. Pool90/91/150; raw texture growth15.5MiB, unprofiled in WoW.
No backend/physics/wire change. Original branches/worktrees remain unchanged.
Next: focused merge commit, backed-up installation, matching friend ZIP. Full
client restart required. No new GitHub publication or release in this task.

## Active review/integration — Claude visual stack, 2026-10-26 20:52 CET

Owner authorizes reviewing and conditionally integrating Claude's latest work.
Own `codex/claude-race-integration` from clean `7cd2aed` (installed94d4d1e).
Review exact stack `claude/scarlet-v3`a4fe2d5, `claude/race-screens`8511d8c,
`claude/gryphon-wings`e3c82ad. No other checkout changes or automatic main merge.

Plan: separate read-only reviews of map changes, results/celebration semantics
and animated sprites; then combine approved source, preserving all rematch/
room controls, pending/tied observations, native pacing and handling. Resolve
the one previewed Menu conflict using the current command APIs. Reserve Menu
results/HUD/highscore integration and tests, UI/Presentation visual hooks and
their tests, any needed SoloRecords/ScoreSharing detached finish-placement API
and tests (avoid guessing an identity from matching times), shared contracts,
production/version/budget docs, PROGRESS and this handoff. Claude owns originals.
Run focused combined Lua51, catalogue/art checks and two-round rematch guards;
record only executed results. New art/memory budget requires explicit review.
No unreviewed physics/network changes, forced push, release or native automation.

## Installed rematch checkpoint — 2026-10-26 20:49 CET

Tested local runtime `94d4d1e` is installed. Previous approval-service quota
prevented any copy; resumed preflight/WhatIf/normal approved install now PASS.
All84source/installed hashes and85prior backup files independently verified,
legacy extra preserved. No new runtime path; reload suffices from da292f6.

Ignored receipt/audit under `local-artifacts/deploy-20261026-multiplayer-rematch/`;
backup ID `20261026-204850-439-ec75c19688c84acb9438ab1e8695b76a`.
Friend ZIP `../AzerothKart-MultiplayerRematch-94d4d1e.zip`:84entries/69,360,087bytes,
SHA256 `FA0A41B01F507F26D184B5216E36AA2AA32C31757C711D5429E5656E44CE48CA`.
Every entry read-back verified. Existing source pass/review evidence remains
below; no redundant broad tests. Native postrace/turning NOT RUN. No push/release.

Next exact task: same-build friend race→Play Again→host Change Map/Play Again;
guest Join, both Ready, host Start. Verify local unverified rows, Close results
retains room, explicit Leave restores solo. User will test when available.
Claude e3c82ad Gryphon/race-screens/Scarlet-v3 stack is still separate; do not
overwrite the tested rematch handlers during its later reviewed visual merge.
Both parallel worktrees/untracked outputs and all player data remain untouched.

## Resumed deployment — 2026-10-26 20:46 CET

Owner asks to continue. Clean source remains tested `94d4d1e`; the prior actual
install command never executed because automatic approval review hit its usage
limit. No protected copy or backup was created by that failed attempt. Resume
preflight/backup/verified install and friend ZIP without repeating unchanged
source tests. Recheck target against installed da292f6 before replacement.
Claude now has `claude/gryphon-wings`e3c82ad; its stacked presentation/Scarlet-v3
work remains separate and untouched. Only deployment receipts, PROGRESS and
INTEGRATION_STATUS are reserved now. No new feature push or release.

## Multiplayer postrace/rematch source — 2026-10-26 16:33 CET

Parallel-work update16:36: Claude has advanced to `claude/race-screens`8511d8c,
carrying Scarlet-v3a4fe2d5 and presentation117e5c1. Read that new handoff: its
arrangeResults/OnResults now overlap this task's already-reserved results scope.
No further Menu edits after reading it; no integration/overwrite of that branch.
Keep its art/HUD/celebration work for a separate reviewed merge. Its old solo
Restart/ChangeTrack handlers must be adapted to the tested Rematch/ReturnLobby/
Leave commands and pending/complete copied results documented here, preserving
both sides' tests. This is a recorded coordination checkpoint, not a claimed
Claude acknowledgment. Commit this concrete API so it is visible for review.

Own `codex/multiplayer-rematch` from caab661. Retained300s two-peer room, copied
unverified placements, host same-player/fresh-code rematch/map offer and explicit
guest Join/both Ready/host Start. Results no longer fall through to solo; Close
results retains room and explicit Leave restores all selectors. No new widgets,
wire message/rate, trusted winner, solo score or8-player claim. Turning/physics/
tracks/art unchanged. [API/flow](../MULTIPLAYER_POSTRACE.md), [ADR0021](../adr/0021-multiplayer-postrace-room.md).

Actual combined Lua51 seven-module PASS/80parsed; final constructor-throw and
two-race/map-change integration PASS. Persistent traffic/lease, old packets,
timeout/exit, collision/capacity, pending/ties, no fanfare replay/input/solo-score
leak and unchanged UI pool covered. Independent review findings fixed (Kart
re-enable, dependency failure leaving busy) with passing regressions. Catalogue
11boards/diffcheck PASS; structural only2historical broken links. Native/
Lua54/full-suite-repeat/Python-repeat NOT RUN. No milestone acceptance changed.

Next: commit, backed-up test install/friendZIP; no new push/release in this task.
Source84paths/36modules unchanged, so reload suffices from installed da292f6.
User will test turning later; no native input or new probe requested. Claude's
ongoing Scarlet-v3 scope/worktree86efbca and canonical checkout remain untouched.

## Active multiplayer slice — post-race room/rematch, 2026-10-26 15:50 CET

Owner prioritizes multiplayer results, local placements and same-player rematch/
map change. Own `codex/multiplayer-rematch` from clean caab661 (installed da292f6).
Claude is independently reserving Scarlet-v3 data/Menu.TRACKS on86efbca; no
integration of that branch is part of this task. Its planned later multiplayer
presentation branch is not an acknowledgment of this reservation.

Plan: retain a bounded post-race two-peer room and copied observed placements;
reuse fresh-session INVITE/JOIN/READY/clock/grid flow for the next race with
the same peer/roles. Preserve pacing/lease across transitions, reject old rounds,
and require deliberate Ready/Start. Results and map actions must never silently
start solo. Explicit Leave/combat/world exits clear the room. No new wire rate,
trusted winner, solo score publication or eight-player claim.

Reserve PeerSession post-race helpers, LiveRace copied results, SessionTransport
retained room/rematch and their tests for backend work. Reserve Menu results
arrangement/refresh/navigation and lobby presentation/actions (not TRACKS), and
test_menu mode-specific results cases. Root owns UI refreshSummary, MultiplayerAction,
finish/poll/start/stop and existing results callbacks, test_ui and the combined
multiplayer integration test; shared API/SESSION_MENU_API/LIVE_RACE/PROGRESS
and this handoff. Keep art, physics, track data and Claude's worktree untouched.
Validate one coherent two-round flow with same-peer/map-change, terminal loss,
late packets, explicit exits and unchanged native send budget using mocks;
native friend verification remains pending.

## Installed/published Scarlet stats checkpoint — 2026-10-26 14:19 CET

Runtime/source `da292f6` installed and published on `codex/scarlet-stats-review`.
Claude branches8889aa4/e122120 also published with exact remote hashes verified;
mainf923d15 and both original worktrees/untracked outputs unchanged. No release.

All84source/installed hashes and84complete prior backup files independently
verified, legacy extra preserved (85installedfiles). Manifest/receipt/audit in
ignored `local-artifacts/deploy-20261026-scarlet-stats/`, backup ID
`20261026-141854-261-1618a06611c94a1c99bb1834936918c8`. No playerdata/otheraddon
changes or client input. Native checks NOT RUN.

Friend ZIP `../AzerothKart-ScarletStats-da292f6.zip`:84entries/69,355,566bytes,
SHA256 `A1813106D2A986D317838ADBFA94D636B18E1822311BE2FDB21EA4F45A4ECE9F`.
All entries read-back verified against tested installed paths. New StatBars.tga
means full exit/relaunch, not only reload. Focused source passes/review remain
below. Next: owner checks bars and the three v2 courses; matching friend update/
restart for score delivery. Old-version records remain separate and preserved.

## Reviewed Scarlet v2/stat bars — 2026-10-26 14:16 CET

Approved combination on `codex/scarlet-stats-review`: Codex98f433e plus Claude
e122120 (Scarlet fixes8889aa4 and stat bars). Six reviewed commits, no merge
conflicts or blocking findings. [Full review and scope](../reviews/2026-10-26-scarlet-fixes-stat-bars.md).
Source keeps all Codex mechanical/network/score code unchanged; only generated
map data, Courses/Menu and art/pipeline/tests/docs change. Three Scarlet courses
are v2; old contexts remain saved. Four bars match real profiles with new pooled
UI budget89/77/140. New StatBars.tga path requires full client restart.

Actual focused Lua51 six-module integration PASS/80parsed, catalogue11boards
and exact stat-atlas rebuild PASS; independent review clear. Diffcheck PASS;
structural only2historical link failures. Native/full-suite-repeat/Lua54/map
rebuild/Python-service-repeat NOT RUN this slice. No acceptance gate closed.

Next: commit, regular publish combined plus Claude8889aa4/e122120 branches,
verified prior-addon backup/install/friendZIP. Both original worktrees and
untracked outputs stay unchanged; no main/force/release or playerdata changes.

## Active review/integration — Scarlet v2 and stat bars, 2026-10-26 14:09 CET

Owner authorizes review and conditional installation/publication of Claude's
latest work. Own `codex/scarlet-stats-review` from clean `98f433e` (installed
runtime9c80746). Review exact Claude tips `claude/scarlet-fixes`8889aa4 and
`claude/kart-stat-bars`e122120. Preserve both original worktrees/untracked files.

Plan: independently review geometry/gate fixes and stat-bar math/layout/fallback;
combine the approved six-commit stack without replacing Codex systems; run
focused Lua51 integration, atlas/catalogue and source/load checks. Reserve this
handoff, PROGRESS, INTEGRATION_STATUS, PRODUCTION_MAPS, API_CONTRACTS/ADR20 shared
review notes and a new review sheet. Source edits are limited to a concrete
review finding if needed; no new gameplay work or automatic milestone closure.
Review the +8texture/+4font budget explicitly (89/77/140 production). Only after
checks pass: focused combined commit, normal publish of combined and two Claude
branches, full prior-addon backup, verified install and matching friend ZIP.
No main/force/release, save migration, native input or other-checkout changes.

## Installed combined Scarlet checkpoint — 2026-10-26 10:16 CET

Owner-authorized installation complete: tested runtime `9c80746`, source/docs
head `4d725a3`. All83source/installed hashes and78complete prior backup files
independently verified; one unchanged legacy extra retained (84installedfiles).
No source, saves, other addons, client input or other checkout changes.

Ignored deployment root `local-artifacts/deploy-20261026-scarlet-integration/`
contains receipt/audit and backup manifest under
`backups/20261026-101557-482-e75adc6299df4e0b828e45e64ec8b259/install.json`.
Friend ZIP `../AzerothKart-ScarletCup-9c80746.zip`:83entries/69,380,311bytes,
SHA256 `D99637FECCC1E8FE0C84CAD78D2920E54F3B1A75367A29971DB5794BC20F4492`.
Built from tested installed paths; every entry read back and verified.

Six new image paths mean both clients need full exit/relaunch. Source test
evidence remains the preceding combined suite; no redundant broad run. Native
loading/pool feel/score receipt NOT RUN. Next: owner restarts, opens `/akart`,
drives the new Scarlet maps/round pool; friend updates this ZIP/restarts for
matching-build score catch-up. Keep saved history and public/8-peer gates open.

## Active deployment — owner-authorized combined install, 2026-10-26 10:13 CET

Owner explicitly requests installation for testing. Deploy tested runtime
`9c80746` from clean published `4d725a3` on `codex/scarlet-integration`; there
are no runtime changes since the recorded43-module Lua51/24Python passes.
Reserve this handoff, PROGRESS and INTEGRATION_STATUS for the verified receipt.
Use existing install_local.ps1 with complete prior-addon backup, no deletions,
then independently hash all83source/installed files and preserve the legacy
extra. Package those tested installed paths for the friend. No SavedVariables,
other-addon, client-input or Claude/canonical-worktree changes. New TGA paths
require full client restart; native checks stay pending until actually run.

## Published Scarlet integration — 2026-10-26 10:10 CET

Tested combined runtime/source `9c80746` is published on
`origin/codex/scarlet-integration`; the final docs checkpoint follows it on
the same branch. Atomic create-only push and exact remote readback succeeded.
The four original Claude branches are also published at unchanged tips:
Library8b09309, drive-fixesfb8b296, Armory559cc4f, Cathedralea4425d.
Main remainsf923d15. No force push, release, other checkout edit or install.

Both requested fixes and full combined Lua51/24Python/catalogue/asset checks
are recorded below and in the integration review. Native/Lua54/rebuild pending;
the structural validator retains only its2historical expired links.
Installed runtime remains01bd880. Next exact task: coordinated backup/verified
install of this combined source and matching friend ZIP; full restart needed
for six new asset paths. Preserve scores, legacy extra and Claude outputs.
Claude sync commands are in the integration review; Codex did not run them.

## Combined Scarlet source ready — 2026-10-26 10:06 CET

Own `codex/scarlet-integration`, base2f04f3a/reservation1ae33e6 plus Claudeea4425d.
[Closed findings, checks and Claude sync commands](../reviews/2026-10-26-scarlet-integration.md).
Both requested fixes implemented: swept-disc/tangent slide plus L/A/C with
11activecontexts/12slots/retiredO=0. Max legal HELLO155B incl prefix; traffic
ceiling158 unchanged. Current networking/turning/Physics12 and retired history
preserved. Four sprints remain solo. Production catalogue regenerated11boards.

Actual full Lua51 PASS43modules/80parsed, Python24PASS, catalogue/TOC/TGA and
diff checks PASS. Initial stale test_solo_records unavailable-Library fixture
was updated to an unknown-course rejection plus real sprint-context positives;
this necessary added test scope is Codex-owned. Independent fix review clear.
Structural check retains only2historical link failures. Native/Lua54/rebuild
NOT RUN. No milestone completion, global authority or8-racer claim.

Next: commit reviewed combination, then authorized normal push of this branch
and four original Claude branches, verify exact refs. Main/Claude/canonical
checkout/untracked outputs stay unchanged. Installed source remains01bd880;
no install in this publication task. New image paths require full restart after
the later backed-up combined installation; both peers need matching builds.

## Active integration — Scarlet collision and scores, 2026-10-26 09:53 CET

Owner now authorizes fixing both review findings and the ensuing GitHub push.
Own `codex/scarlet-integration` from clean `2f04f3a`; combine reviewed Claude
`ea4425d` without moving its worktree or rewriting either history. Installed
runtime remains `01bd880` until a separately recorded deployment.

Plan: resolve the four reviewed merge conflicts while preserving retired Oval,
current networking/turning and all prior assertions. Reserve Dungeon.lua and
test_dungeon for swept-disc geometry; ScoreSync.lua/test_score_sync for L/A/C,
retired-zero validation and the existing158-byte ceiling; root owns shared
test_circuit/test_menu/test_ui/test_score_sharing catalogue expectations, the
generated service catalogue, API/architecture/ADR20/production-map docs,
integration review/PROGRESS and this handoff. No new live dungeon eligibility.
Run the combined offline integration suite, catalogue/asset/load checks and an
independent fix review; publish the exact verified integration and four Claude
branch tips with regular fast-forward/create-only pushes. No main merge,
force push, release or other checkout edits. Claude's latest handoff is retained.

## Latest review result — Scarlet queue, 2026-10-26

Reviewed13commits through Claudeea4425d on own`codex/scarlet-review` from0edaf2c.
[Review findings and exact next task](../reviews/2026-10-26-scarlet-queue.md).
Visual/menu/earlier drive changes look sound; combined installation approval is
held for swept-disc contact and the current bounded score-code adaptation.
No source integration, push or install. Installed runtime01bd880 remains intact;
Claudeea4425d and canonical5570968/untracked outputs remain untouched.

Actual focused Claude Lua51 dungeon + menu/circuit PASS/78parsed; exact Cathedral
4.3-unit pool-grazing reproduction returns hit=false while crossing clearance.
Full-range12slot HELLO would be164B; require retiredO=0 for155Bmax under158.
Final integrated catalogue must have11activecourses, not Claude's12includingOval.
TGAs/catalogue independently checked; four-file merge-tree conflict preview only.
Combined/native/rebuild/Lua54 NOT RUN. No milestone acceptance changed.

Next: fix/test swept-circle contact; appendL/A/C with retiredzero validation;
then prepare reviewed combination preserving newer code/oldscorehistory and all
retirement assertions. No standalone Claude install or branch rewrite.

## Active review — queued Scarlet work, 2026-10-26 09:44 CET

Owner requests review of Claude's Library/drive-fixes/Armory/Cathedral queue.
Own `codex/scarlet-review` from clean0edaf2c (installed runtime01bd880).
Claude checkout is `claude/scarlet-cathedral`ea4425d, clean except untracked
`Claude outputs/`; canonical5570968 and its untracked handoffs stay untouched.
Reserve this handoff, PROGRESS and
`docs/reviews/2026-10-26-scarlet-queue.md` only. Review/test work uses ignored
local-artifacts when needed. No branch integration, push or install is assumed
by this review request; do not overwrite the current installed combined build.

Plan: inspect all13queued commits; independently audit new disc geometry,
drive/menu/art changes and current score-protocol compatibility; execute
focused checks/reproductions; record approval blockers and an exact integration
plan preserving remote-turn smoothing, group score discovery and retired Oval.
Claude's supplied score patch targets older code and needs adaptation.

## Installed remote-turn checkpoint — 2026-10-26 09:18 CET

Runtime`01bd880` installed on`codex/remote-turn-smoothing`. All77source/installed
hashes and78complete prior backup files independently verified, legacy extra
preserved. Manifest/receipt/audit script under ignored
`local-artifacts/deploy-20261026-remote-turns/`; backup ID
`20261026-091809-456-4768dfeab000436c8025ab41db6b5f65`.

FriendZIP `../AzerothKart-SmoothTurns-01bd880.zip`:77entries/61,240,587bytes,
SHA256`048CA20C14E8310C504BDD4E55DA53D65A517D5891986DEE21F0045B4CD40239`.
Built from installed tested paths and read-back verified. No new path: both
clients need only `/reload` from the preceding build. Native turns NOT RUN.
No client input or other checkout touched; no push/release/course integration.
Next: friend updates this package, both reload and compare a few corners.
Preserve the straight-line and score-discovery improvements; public discovery,
shared result authority and eight-peer capacity remain open.

## Reviewed remote-turn follow-up — 2026-10-26 09:17 CET

Implemented on`codex/remote-turn-smoothing` from890c351, within the reservation
below. Owner confirms preceding straight-line improvement in native friend
play; remote turning ticked. Running yaw now continues independently through
zero speed/wall translation stops. UI bounds packet heading corrections to
6rad/s using copied elapsedMS; directional sprites stay unrotated and local
physics/x/y/network/score behavior is unchanged. All remote-cache reset paths
clear the two heading scalars. No new runtime path or UI object.

Actual focused Lua51 Presentation and UI/multiplayer_integration PASS/80files
parsed. Synthetic2Hz/350ms/60Hz turn corrections113.961°→5.730° maximum step;
retained straight/steady-turn metrics unchanged. Independent read-only review
found no blocker; WhatIf/diffcheck PASS. Native turning/Lua54 NOT RUN.
64-direction art still has5.625° frame resolution. This improves packet-sized
corrections without replacing art or claiming perfect remote knowledge.

Next: commit this source, complete verified backup/install/friendZIP, then both
clients reload and compare a few corners. Do not clear scores or run another
packet-probe series. No source/new-course merge, push or release; Claude's
ongoing Cathedral worktree and canonical untracked handoffs remain untouched.

## Active reservation — remote turning display, 2026-10-26 09:10 CET

Owner confirms smoother straight-line multiplayer with a friend, but remote
turns still advance in roughly4–8 visible ticks. Own `codex/remote-turn-smoothing`
from clean `890c351`. Preserve installed score discovery, Physics12, packet
cadence, local simulation and Claude's ongoing Cathedral983f4e2 worktree.

Plan: keep collision-bounded x/y forecasts; separate running heading forecasts
from stopped translation, then reconcile packet heading corrections at render
cadence using shortest-arc bounded angular motion. Directional art stays
unrotated. Reserve Presentation.lua remote path/pose and additive remoteHeading
helper; UI.lua renderOpponent and existing remote-cache reset lines only;
focused presentation/UI tests; API_CONTRACTS/LIVE_RACE/PROGRESS and this handoff.
No menu/art/catalogue edits, new roadmap milestone or native-input automation.
Focused Lua51 regressions and independent review precede any backed-up install.
Native turning acceptance remains pending. No claim of Claude acknowledgment.

## Installed score-discovery checkpoint - 2026-10-26 08:03 CET

Runtime`1c62f3a` now installed, with77source/installed hashes and78complete
previousfiles independently verified. One harmless legacy extra preserved;
no playerdata/otheraddon/clientinput. Manifest/receipt/script are under ignored
`local-artifacts/deploy-20261026-score-discovery/`. Source code unchanged after
the recorded focused Lua51 passes/review. No public/globaldelivery claim.

FriendZIP `../AzerothKart-ScoreDiscovery-1c62f3a.zip`:77entries/61,239,970bytes,
SHA256`9CD2E9C877E1E1D8FB0A93B0F481D1AF8CCB76BB8AC2B1B291F54EC3DF83488A`.
Built from installed tested paths, all entries read-back verified. `/reload`
suffices fromc9combinedbuild (no new files). WoW is closed; native receipt NOT RUN.

Next: both clients update/reload, use the same normalparty, open the matching
Graveyard board while stopped and wait~30s for existing times to sync. A native
confirmed racingpartner is another source, without requiring grouping for the
existing two-player race. Public stranger discovery remains pending. Do not
count local sendacceptance as delivery or clear scores to force a refresh.
ClaudeArmory559cc4f and canonical5570968 stay untouched; no auto merge/push.


## Latest score-discovery correction - 2026-10-26 07:58 CET

Own `codex/score-peer-discovery` fromd480373/c9installed. Screenshot symptom is
missing discovery, not lost totals. Implemented native group source and accepted
incoming-session peer notification, with bounded union/leases and expiry-aware
receive/send checks. No target/friend sweeps, unknownHELLO admission, native UI
selection changes or public/globaldelivery claim. Known racing contacts are
memory-only; saved score schemas/times remain intact. [Current behavior/check](../AUTOMATIC_SCORES.md).

Actual focused Lua51 seven-module integration PASS/80parsedfiles. Final source-
admission/partial-group-event regressions also PASS. Reproduces permanently
empty native channel cache with shared638/865tick Graveyard results, without
manual score transfer. Source union/cap/expiry and score/native callback guards
are covered. Independent review found no remaining blocker. Structural validator
retains only2historical expired links; nativegroup delivery/Lua54 NOT RUN.

CUA observed an active kart and sent no input; current app inventory has no WoW
window. Native/public discovery remains unverified. Installed77files currently
still matchc9; correction deployment pending. No new runtime files: both clients
need `/reload` after update. Keep oldscores and the known legacy extra unchanged.
Root prepares verifiedbackup/install/friendZIP, then ordinaryparty Highscores
check using existing times. No new race or throughput-probe series is needed.

Claude is independently on`claude/scarlet-armory`559cc4f; its Library/drive/Armory
changes are not part of this patch. Canonical checkout remains5570968. Do not
overwrite or auto-integrate either checkout; root source was the only edited one.



## Active reservation - scores saved but automatic discovery remains pending

Owner screenshots show two different local Graveyard records, both Waiting for
channel member list/zero connected. Source is clean installedc9ebf03/docsd480373.
Own `codex/score-peer-discovery` fromd480373; preserve all saves, other worktrees,
Physics12/art/multiplayer and Claude's ongoingLibraryfa75cf4. No new course merge.

Plan: fix automatic sharing for known native peers even if public channel cache
never arrives. Reserve ScoreDiscovery additive guarded current-group reader and
its tests; ScoreSharing bounded sourceunion/currentgroup/confirmedracer lifetime,
status/diagnostic reason fields and its focused tests; SessionTransport accepted
native-peer notification only and tests. No arbitrary friend-list or target
whispers, inbound-HELLO self-admission or unlogged/ordinary-chat fallback. Cache
pending must not destroy another valid source or reset the queue every scan.
Root owns shared contract/ADR/docs/PROGRESS/handoff and all commits/deployment.

Pinned70450channel tuple/displayindex mapping is correct. No separate request API
was found; UI requests through selection. Do not silently borrow/steal native UI
selection or claim complete public discovery. A read-only CUA inventory/snapshot
found the client running an active kart drive and a native group; no game input
or API command was issued. Resume any client check only when inactive.

## Installed checkpoint - 2026-10-25 22:58 CET

Owner-authorized deployment complete. Runtime`c9ebf03` is installed in the
existing `_classic_beta_/Interface/AddOns/AzerothKart`, with all reviewed map,
score, catalogue and multiplayer-motion updates. ClaudeLibraryb56d227 remains
unfinished/separate. Source addon remains identical to testedc9ebf03.

Independent SHA256 audit:77source/installed files,71complete prior backup files,
and the harmless legacy drag-car extra unchanged. Manifest/receipt/script:
`local-artifacts/deploy-20261025-all-updates/`. No deletion/playerdata/otheraddon/
client input/push. FriendZIP `../AzerothKart-Combined-c9ebf03.zip` has77entries,
61,237,736bytes, SHA256
`8F563519F3DDDE25CE3C6CFADF9D4991D864CA4AC859EC3D42F77741F9B5E819`.
ZIP was built from installed tested paths and fully read-back verified.

Both players must fully exit and restart WoW: seven new files from priorbb085ac.
Next is ordinary2player motion feedback and the short GROUP_DELIVERY.md check
when consenting grouped clients are available. Grouping is not required for
existing2player racing. Native feel/group receipt/eight-racer capacity NOT RUN;
no eight-player mode or live Graveyard support is claimed. Keep Claude's current
Library work and canonical untracked files intact; no automatic merges/deploys.



## Active deployment - owner authorized all missing reviewed updates

2026-10-25 22:57 CET: owner explicitly requests installation. Root is the sole
deployment owner. Source is clean tested runtimec9ebf03 (documentationHEADa964a12),
including reviewed Thunder Bluff/Graveyard, score/catalogue fixes, Oval removal,
seven-map two-peer eligibility and smoother forecasts/finiteGroupProbe.
Claude's new Library reservationb56d227 is unfinished and excluded; preserve
its branch/worktree. No source merge or other-addon/player-data changes.

Deploy only to the existing `_classic_beta_/Interface/AddOns/AzerothKart`,
preserving the whole installed tree in ignored
`local-artifacts/deploy-20261025-all-updates/backups`, with the existing reviewed
PowerShell7 hash/backup helper. Its WhatIf preflight passed. Independently audit
source/target/backup afterward, retain the harmless legacy extra and build a
friendZIP from the installed tested source paths. No client automation, reload,
push or release. New files require full client restart after successful install.

## Latest multiplayer checkpoint - 2026-10-25 22:52 CET

Tested source commit: `c9ebf03` (see Git for the full hash), on
`codex/multiplayer-smoothing`.

Branch`codex/multiplayer-smoothing` fromf6c6338. Two source fixes: UI covers
transit+one2Hzinterval within an optional1250ms/76point ceiling; observed chord
is advanced to current tangent. Cache includes receive/sample/sequence. No new
receive-time buffer, packets, authority or Physics12 changes. Defaults500ms and
first-wall/terminal/stale behavior remain. ActualLua51 straight metric160held
frames->0, maxframejump70->3.333units; steadyturnerror1.465units. Native feel
remains NOT RUN; unknown inputs/clock uncertainty still cause corrections.

Finite opt-inGroupProbe is wired through Core's existing lease, with ten group
DATA attempts, perpeer pacedwhisperreceipts and strict2..8identity/route/session/
roster/lifecycle/error guards. Group/race share the persistent send window;
legacyexperiments have1squiet handoff, score-sharing keeps2sidle. No auto group
requirement or race-route activation. [Exact procedure/evidence](../GROUP_DELIVERY.md).
Mock8memberRAID10DATA/70receipts PASS does not establish native8capacity.

Focused actualLua51 presentation/group/session/legacy/UI/Menu/complete2client
mocked flow PASS;80files parsed. UI objects unchanged,36TOCmodules. Validator
retains only2knownhistorical links. Finalreadonly review found no blocker.
Physics/Input/Race/Courses/scores/assets unchanged. BroadLua54/profiling/native
motion/group delivery/8raceraggregate NOT RUN. No push/install/native packets or
client input. Installedruntime stillbb085ac; future candidate install needs a
full restart for GroupProbe. Do not install another agent's older source.

Claude is now on`claude/scarlet-library`b56d227 (reservationonly observed), not
1bc3ac8; preserve its independent Dungeon/Menu/course/art work and outputs.
The root canonical checkout remains5570968. This slice has no competing edits.

Next: tested candidate deployment, ordinary2player feel and one short native
PARTY/RAID delivery window with consenting grouped clients. Grouping policy and
aggregate capacity remain open before the shared8member/commonGO controller.



## Active reservation - smoother multiplayer and multicast capability

Owner asks to proceed and prioritizes smooth multiplayer. Own branch
`codex/multiplayer-smoothing` from `f6c6338` (clean source). Preserve all reviewed
Claude maps, score sync, retired Oval, Physics12, current whisper budgets and
other worktrees. No automatic push, install, race grouping requirement or
unverified eight-player activation.

Plan: fix the finite-forecast freeze during ordinary2Hz/high-latency play,
correct the stale chord direction on turns, and reduce repeated display-only corrections through current-tangent prediction
with collision-safe sampling. Further reconciliation blending remains pending
native feedback; do not add an extra receive-time delay to this fix. Reserve only Presentation's remote
forecast/correction functions, their focused tests, UI.renderOpponent's cache/
observation sampling and relevant mock tests. Local physics/camera/art are out
of scope. Extend the implemented observation contract without breaking callers.

In parallel add a finite opt-in logged PARTY/RAID delivery check using Core's
exclusive lease and existing working send limits. Reserve new pure/native group
probe modules/tests, Core dispatch/init, TOCs/test runner/validator registrations
and network help routing only. No native send, client interaction or default
public traffic during development. Current local70450generated API docs show
the chatType argument but do not prove current Forever multicast delivery.
Document exact pending native check; do not equate accepted sends with receipt.
Root owns shared docs/PROGRESS/handoff/integration and all commits.
Also reserve the legacy WHISPER/score-channel arm preflight and focused tests
for a one-second quiet handoff after GroupProbe. Group itself waits one second
before native traffic; historical experiment rates are unchanged. This avoids
claiming their independent budgets are globally unified.

## Latest combined checkpoint - 2026-10-25 22:24 CET

Tested source `b98296c232ae014bf0531cbd9cbbaff10077a801` on
`codex/claude-courses-integration`; base parents `d30b582` and Claude`1bc3ac8`.
Both original Claude branches are published with exact remote tips verified.
[Review/evidence](../reviews/2026-10-25-claude-new-courses.md). Main, Claude's
worktree/untracked outputs and the canonical checkout are preserved.

Eight solo/score maps; seven lap maps in the current two-peer controller.
Graveyard has one-run records/HUD/status but is excluded from lobby/Ready/
protocol/snapshots until its live lifecycle is reviewed. Oval remains retired.
Sync derives8contexts/9HELLOslots withT/G and retiredOzero; no history reset.
Explicit pool89/69/136;35modules. Physics12 and working traffic limits preserved.

Actual full Lua51 suite PASS/78files, Python24tests/citygeometry/catalogue8boards
PASS. Structural validator only2historical expired links. Dungeon model-based
rebuild unavailable from the supplied directory; independent checked-geometry/
layout/route/gap/flood-fill validation PASS. Native new maps/delivery/performance,
Lua5.4 and8capacity NOT RUN. No install or combined-source push. Installed
runtime remains`bb085ac`; new files require a full restart after future install.
Do not install the original Claude branches alone: their documented score-sync
dependency is fixed only on this combined source.

Next: establish bounded eight-racer fan-out/grouping before the shared room/
common-start controller. A raid requirement remains undecided. Preserve
ungrouped two-player mode; live Graveyard support also remains outstanding.


## Latest source checkpoint — production maps, 2026-10-25 22:09 +01:00

Branch `codex/production-map-catalogue`, base `aac1bdd`. Six finished maps now
enter the existing two-peer flow. Oval is absent from all production entry
points; Mirage is actual default/guarded scenery, and missing art refuses Start.
Historical saves and developer geometry regressions remain. Explicit production
pool85/69/135; no Physics12/art/geometry/transport-rate change. ScoreSync has6
active contexts and a retained zeroO digest slot. [Contract/scope](../PRODUCTION_MAPS.md).
Actual Lua5.1 PASS11focused modules across the two commands in PROGRESS; all75
Lua files parsed. Catalogue6boards/whitespace PASS; structural validator retains
only2historical expired links. Native/all-map multiplayer/Lua5.4 NOT RUN.

No install/publication yet. Owner now requests review and push of Claude's
`claude/thunder-bluff` and `claude/scarlet-graveyard`; preserve their worktree/
untracked outputs. Checkpoint this slice before reviewed integration, adapt
score sync/course counts and the sprint status line, and retain the grouping
question as undecided. No eight-player runtime or claim. Do not add the sprint
to live multiplayer unless its rules/start/finish lifecycle is supported.

## Active reservation — production map catalogue and multiplayer eligibility

Owner requests complete in-game retirement of Test Oval, all finished maps in
multiplayer and up to8racers. Eight-racer transport remains a separate open
decision: owner initially accepted raid grouping, then explicitly reconsidered
it and asked about performance. Do not assume that requirement is accepted.
Measured two-peer whisper budgets cannot support seven2Hzcopies per racer;
native multicast and8participant behavior remain unverified. No8player claim.

Own `codex/production-map-catalogue` from `aac1bdd`. Implement the independent
authorized map slice: remove Oval from player catalogues/defaults/selection/
highscores/network acceptance, make Mirage the actual production default, open
all6finished maps through the existing two-peer flow, and validate city grids.
Preserve old saves and developer-only analytical fixtures/regressions.

Reserve Courses/RaceProtocol/PeerSession/SessionTransport track admission and
tests; ScoreSync's retired-course catalogue handling/tests and generated score
catalogue/example; UI/Menu defaults/selection/error copy/lobby map list only,
their focused tests and fixture helpers; shared docs/current handoff/PROGRESS/
validator lists. No physics/art/transport-rate or other-worktree changes.
Do not install a purported8player build or fake extra opponents. Grouping/
broadcast choice and actual4/8capacity acceptance remain pending owner review.

## Deployment checkpoint — stronger drift tuning installed

2026-10-25 16:55 +01:00: tested runtime `bb085ac` is installed. Independent
SHA256 audit confirms70current files and71complete backup files; the legacy
drag-car extra is preserved. Receipt/manifests are under ignored
`local-artifacts/deploy-20261025-drift-tuning/`. No player/WTF files touched.

Friend ZIP from installed tested paths: `../AzerothKart-DriftTuning-bb085ac.zip`,
70entries/50,964,398bytes,
SHA256`4495DE2FBAE3B8349757719DD0F80CAAC3E04A99F0758215DBE9A2A57645FFB2`.
Both players update and `/reload`; no new addon files from the previous build.
Physics12 separates new compatible scores but retains older saved boards.
Next is ordinary driving/boost feedback, not a probe series. Native feel for
this tuning remains untested; no push/release/other-worktree changes.

## Latest checkpoint — Physics12 drift payoff and profile spread

2026-10-25 16:51 +01:00, `codex/drift-reward-tuning` from `65cb646`. Owner
reports prior installed build tested well and requests stronger profile/boost
feel. Physics12: heavy/agile208/192cruise,±8%accel/yaw,±15%steering build,
±10%slip/recovery. Balanced unchanged. Boost48/78ticks with420acceleration,
charge30/60unchanged, cap260/reverse55/body/wallrules unchanged. New drift
charging resumes after active boost expiry, not during it; held Space works
without another key press. Same15fields and live wire envelope.

Dynamic meter labels0.65/1.3seconds; forecastyaw3.0 covers actualagile2.808.
Current docs/catalogue are versioned12; older saves remain, all karts share
the board, and old peers refuse negotiation. Existing score sync is preserved.

Actual focused Lua5.1 handling/physics/UI/presentation/transport/records and
live/score mocked integration checks PASS; final active-boost guard regressions
and all-profile10k replays PASS. New clean3lap fixture actualLua51/54 gives
958ticksplain,956priorreward-onlyreference,911newreward (4.91% gain),0grass/hits.
It uses one adaptive steering policy, not identical inputs or optimal human
laps. A review portability finding was fixed; no runtime blocker remains.
Structural validator retains2historical expired links; whitespace/catalogue
checks pass. Native feel/lap balance for this tuning NOT RUN.

Next: verified backup/install/friend ZIP, then both clients `/reload` and ordinary
handling feedback. No new addon files/assets require restart from the previous
automatic-scores build. No push/other-worktree/source-history rewrite.

## Active reservation — wider handling tradeoffs and stronger drift payoff

2026-10-25: owner tested the installed combined build and reports "all good",
then requests slightly larger kart differences and a worthwhile drift boost.
The owner observes a non-drifting friend beating drifting/boosting driving;
this is qualitative play feedback, not a controlled timing or full network-gate
pass. Own `codex/drift-reward-tuning` from `65cb646`.

Plan: widen the existing three handling profiles modestly; increase charged
boost payoff using bounded duration/acceleration; compare clean drift/non-drift
trajectories, preserve replay determinism and shared collision rules, then
version/backup/install/package the tested update. Reserve Physics constants/
private profiles; focused kart/drift/handling/current-version assertions and
reward regression; only necessary meter/copy tests and text; current physics/
API/ADR/HIGHSCORES/README/handoff/PROGRESS docs; score catalogue/example version.
No art, geometry, input capture, score transport or other-worktree changes.
Keep boost/reverse within existing live codec bounds unless an explicit new
protocol change becomes necessary; shared leaderboard remains across karts.
Also reserve Presentation's observational remote-yaw cap only, so the forecast
contains the wider agile steering rate, and the UI meter's duration labels.
No authority, camera, sprite, wire or allocation behavior changes are intended.
Review found that the longer boost outlasts charge time. Reserve the narrow
eligibility guard/test that prevents new drift charging during an active boost,
avoiding sustained self-renewal and hidden charging behind the boost meter.

## Deployment checkpoint — installed and friend package verified

2026-10-25 16:08 +01:00: actual runtime commit `6b4dc16` is installed in the
existing Program Files `_classic_beta_/Interface/AddOns/AzerothKart` folder.
All70source/target/manifest hashes verified independently; all68prior files
backed up exactly. Legacy unreferenced GoblinDragCar.tga preserved as one extra.
Installed Menu has new profile descriptions and Physics11, fixing the owner's
old identical-handling copy once the client restarts.

Verified friend ZIP from installed tested paths:
`../AzerothKart-AutomaticScores-6b4dc16.zip`,70entries/50,964,109bytes,
SHA256`3F125C691C2157EBC8B38643ACD97AFF9151E8BC3B80BE53EB4561F2D112952C`.
Ignored receipt `local-artifacts/deploy-20261025-auto-scores/receipt.json`
contains exact manifest/backup paths. No user SavedVariables files touched.

Next is a full exit/restart for3newLua modules and ordinary play/Highscores
observation, not manual exchange or another transport-probe sequence. Native
roster availability/delivery/scale remain unverified. No push/release or other
worktree changes. Documentation commits after runtime do not change addon bytes.

## Latest checkpoint — automatic score delivery integrated

2026-10-25 16:03 +01:00, `codex/automatic-score-sync` from `1c029f8`.
Owner requested automatic delivery/notices and correction of the installed old
garage sentence. Source now wires cached native roster → logged WHISPER,
compatible digest catch-up, priority PB delivery, protected community persistence,
visible board refresh and once-only known-score congratulations. Both TOCs33
modules; new ScoreSync/ScoreDiscovery/ScoreSharing precede UI/Menu.
[Player flow and exact limits](../AUTOMATIC_SCORES.md).

Personal saving is independent and survives sharing failures. No native channel
selection, unlogged fallback, external service, physics/art/geometry change or
kart-specific board. UI pool86/167/135 plus2fixed external frames. Traffic yields
to Core lease/combat/chatlock;1attempt/s,158prefix+payload bytes and bounded
retries.32peer test limit is explicit and clears stale connections on excess.

Actual focused Lua5.1 six integration modules PASS;74files parsed. Final native-
adapter mocked rerun PASS after registration backoff/channel lookup changes.
Earlier UI check PASS. Mocked automatic new-PB delivery within2seconds, live
menu refresh, quiet catch-up/reload, rank threshold notices, replay, lease/rate
and save guards covered. Review findings were fixed with regressions. Full
native roster/delivery/scale/persistence checks NOT RUN; no release claim.
Whitespace PASS; validator retains only2historical expired skill-link failures.
Installer WhatIf PASS. Actual backup/install/hash result is the next checkpoint.

Installed readback was old Menu/Physics10, explaining identical-handling copy;
deploy the combined tested source, preserving the legacy unreferenced drag-car
extra. Full restart is needed for3newLua files. Next native observation should
be ordinary two-client play/Highscores, with no manual result exchange/probe.

## Active reservation — automatic score delivery and installed menu correction

2026-10-25: owner explicitly requests automatic discovery/whisper score delivery,
visible notifications and correction of installed garage/selector copy. Own
`codex/automatic-score-sync` from `1c029f8`. Installed Menu/Physics are still the
older identical-handling/Physics10 build; current source already fixes that copy.
Plan: bounded pure score codec/controller; separate protected community cache;
native cached/event-fed channel roster and logged-WHISPER adapter; once-only
local-finish congratulations and live board refresh; focused integration tests;
review, then back up/install/hash-verify the combined build in the existing
AddOns directory. New modules require a full client restart.

Reserve new ScoreSync.lua, ScoreSharing.lua and their focused tests; SoloRecords
finish/GetView hook; Core bootstrap; existing Menu highscores refresh/result
notice regions only; both TOCs, loader/test/validator lists; API/HIGHSCORES/
ARCHITECTURE/FEASIBILITY/ADR0018/current handoff/PROGRESS/README and deployment
notes. No asset, geometry, physics tuning, other-worktree or server edits.
Use one creation-time background frame; score sends yield to the existing
core lease and budget, with no race/probe teardown or independent unrestricted
sender. No native selection changes, unlogged fallback, manual result exchange,
external uploader or scorekeeper character. Native roster/scale results stay
pending unless actually observed; unknown discovery remains visibly pending.

## Latest checkpoint — three modest kart profiles

2026-10-25 12:56 +01:00, `codex/kart-handling` from `81ef556`. Owner authorized
balanced/heavy/agile handling and keeps one shared player-based leaderboard,
without kart columns/filters. [ADR 0019](../adr/0019-balanced-kart-handling.md).
Physics11 owns private parameters; `GetHandling` returns copies; step accepts
an optional captured kart-ID string. State15fields, body, wall rules, drift
rewards and live -55..260 speed envelope stay compatible with the existing
wire. Global Physics version prevents races with older handling. New score
contexts use11; historical records are retained.

Solo Start captures the successful choice before driving. Live starts use
RaceGrid's already-agreed local ID, captured through RaceStart/LiveRace. No
per-tick lookup of current UI sprite/selection and no mutable parameter input.
Default nil/basic remains balanced; unknown IDs refuse start/initialization.
Menu only replaces its previous identical-handling sentence with the selected
profile/tradeoffs, reusing the same text/widget budget. Claude's visual/asset
implementation and other worktree are preserved. Shared API additions are in
[API_CONTRACTS](../API_CONTRACTS.md#implemented-kart-handling--physics11).

Actual focused Lua5.1 mechanics6 and UI/menu/backend7 modules PASS after adapting
the synthetic single-image visual fixture to registered `basic` handling;
68files parsed, pool86/167/135. The initial UI fixture failure is recorded in
PROGRESS. Each profile's10k seeded replay matches at30/60/144FPS; measured
straight/launch/braking/turn tradeoffs are in PHYSICS. Catalogue/check PASS7;
synthetic CLI example submit/query PASS. Whitespace PASS; independent source
review found no blocker. Structural validator still fails only on2historical
expired skill links. Native feel/competitive lap balance/picker layout NOT RUN;
no install/push/traffic/migration or roadmap acceptance claimed.

Next exact implementation task: bounded native channel-roster discovery/readout
for automatic community sharing. Owner's new handling request is complete in
source; native testing follows a reviewed deployment. Existing global sharing
and congratulations remain unwired. No uploader/always-online host is planned.

## Active reservation — balanced kart handling

2026-10-25: owner authorized balanced/heavy/agile kart attributes and explicitly
keeps one shared leaderboard without kart columns or filters. Own
`codex/kart-handling` from `81ef556`. Plan: small deterministic three-profile
tradeoffs, latch the kart choice for each solo/live run, preserve existing
wall/drift/reverse/boost rules, measure handling and replay equivalence, and
version the new handling so old peers/scores remain separate.

Reserved: `Physics.lua`; UI's solo Start/step run-choice latch; RaceStart's
optional kart initializer context/bundle; LiveRace's private local kart choice;
SessionTransport's initializer argument; relevant focused physics/UI/start/live/
transport tests and a new `test_kart_handling.lua`; Menu's existing kart detail
copy only (no layout/navigation change); README_ADDON/README, PHYSICS, API,
ARCHITECTURE, HIGHSCORES, INDEX, an ADR, PROGRESS, this handoff and the existing
test/validation lists. Refresh the server catalogue/example for Physics11 but
retain historical test records. No sprite/asset/track/geometry/other-worktree
edits. No kart collision mass, tankyness effect, install or push is assumed.
Also reserve stale cosmetic-only wording in Presentation's KART_ORDER comment,
the roster/front-end documentation and the server README's example board key;
these edits align the mechanical contract, with no visual implementation change.

## Latest checkpoint — automatic community scores

2026-10-25 10:56 +01:00, `codex/community-scores` from `7595d0b`.
Owner chose addon-only automatic exchange, prompt updates and top-3/top-10
congratulations. [ADR 0018](../adr/0018-automatic-community-scores.md) replaces
central hosting as the active path; the Python store is retained but deferred.

Implemented pure `Highscores.Merge`, `Rank`, `FinishPlacement`; exact API and
caller-owned notification latch in [API_CONTRACTS](../API_CONTRACTS.md#pure-community-merge-and-placement--2026-10-25).
Fixed-context top-50 canonical unions converge after retry/reorder/catch-up.
Shared equal times use earliest date/stable byte ties; local Submit retains
equal-time date preservation. No new TOC module, native sender, community save
child, UI refresh or visible celebration is wired by this slice.

Actual focused Lua 5.1 highscores/community_scores/solo_records PASS, 67 files
parsed. Whitespace PASS; independent source review found no blocking issue.
Structural validator still FAILS only on two historical expired skill links.
Native/end-to-end sharing and UI notices NOT RUN; no WoW process currently
available. Both other worktrees/HEADs and their existing untracked work retained.

Next: bounded channel-roster discovery/readout at the existing diagnostic
boundary. Use display indices, not send-channel IDs; roster delivery is async.
Verify full Forever names and cached/non-invasive refresh before choosing
roster-based logged-WHISPER sharing. Channel broadcast remains unverified;
the previous plain-text whisper control did not isolate the channel payload's
`1|H|...` syntax. No speculative delimiter/filter/route change or repeated friend
test. Actual AnoCore source/logs unavailable. Preserve existing network lease
and budget. The installed board remains local; no install/push/release occurred.

## Active reservation — automatic community scores

2026-10-25: owner wants addon-only automatic score sharing, near-immediate
online board updates and top-3/top-10 congratulations, without manual exchange.
Own clean `codex/community-scores` from `7595d0b`. Reserve additive pure
`Highscores.lua` merge/rank/finish-placement functions, a focused
`tests/test_community_scores.lua`, its test-runner entry, and this handoff,
PROGRESS, HIGHSCORES, API_CONTRACTS, ARCHITECTURE, INDEX, ADR0017/0018 and the
validator's required paths, plus README's current-direction paragraph. Existing
solo Submit/save behavior is preserved.
Plan: deterministic bounded merge and rank-change logic with replay/convergence
regressions; describe the automatic publication/catch-up flow; investigate the
actual shared discovery/delivery route independently. No native traffic or
new UI flow until that route is supported. Python hosting is deferred; no
desktop uploader or permanently logged-in character has been accepted.

Latest checkpoint, 2026-10-24 20:54+02:00: `codex/central-score-store` fromed52ce4.
Implemented **server-side component only**: transactional SQLite submit/query,
all-player PB retention, trusted-adapter identity match, compatibility catalogue,
schema/application/deployment guards and idempotent strictly-better updates.
Operator JSON CLI is not public authentication. Catalogue exports7actual Lua
course/record contexts. [Usage and boundary](https://github.com/PhilForever/AzerothKart/blob/e4a464225a559d2b27b2563c0482adb64176896d/services/leaderboard/README.md),
[ADR0017](../adr/0017-central-score-store.md). No live/global connection claimed.

Actual Python3.14 `-W error::ResourceWarning -m unittest discover -s tests -p
test_leaderboard_store.py -v`: **PASS13tests**, including rollback, concurrent
writes, >50retained players, future/unrelated/live-changed schema and deployment
refusal. First run failed on default AppContainer temp permissions; corrected
to containment-checked ignored workspace temp paths, then passed. Actual CLI
five-process smoke PASS (submit/retry/reopen query, duplicate JSON and wrong
deployment rejected without DB mutation). Synthetic receipt under
`local-artifacts/central-score-cli-5864359510ad44b3b81290bdb2906a38/`.
Catalogue --check PASS7; changed Python syntax PASS; Git-normalized runtime
source/file-set unchanged. Raw blob audit first flagged pre-existing TOC CRLF
normalization; no runtime modification. No native/Lua/global test or install.

Primary642-file70450API/Camelot audit found no generic native HTTP/custom RPC/
remote addon store;70532is not exhaustively ruled out, but there is no supported
endpoint to wire. Empty RPC constants and fixed browser/purchase/game-board APIs
are not an integration. No HTTP listener, account/secret, desktop uploader or
always-online scorekeeper assumed/installed. Owner's addon-only versus uploader
answer remains pending. Next exact task: resolve that bridge constraint, then
implement a supported submit/query adapter. Global requirement INCOMPLETE;
no more friend probes, push/release, server/other-worktree/WTF changes.

## Central-store reservation

Active central-store reservation, 2026-10-24: own `codex/central-score-store`
fromed52ce4. Owner approved the central persistent leaderboard direction after
the channel investigation. Plan: implement the minimal durable submit/query
store with current record compatibility/identity rules and focused persistence
tests; no fake in-game HTTP route. Reserved: new `services/leaderboard/` source,
catalog/contract/README; `tests/test_leaderboard_store.py`; ADR0017, README,
HIGHSCORES/INDEX/API_CONTRACTS/ARCHITECTURE/PROGRESS and this handoff, plus the
structural validator's required paths if appropriate. No UI/physics/transport,
other-worktree/server configuration, automatic installation or publishing.
The available source audit found no generic native HTTP/RPC/store endpoint.
The addon-only versus explicit-uploader constraint is pending owner reply;
connection/deployment stays open. Backend-only work must not be called a live
global leaderboard, and no credentials are embedded in the addon.

Latest reservation/evidence, 2026-10-24 20:18+02:00: continue clean
`codex/whisper-control-evidence` fromd918b49. Owner supplied the new-prefix
control: recipient metadata **event route=WHISPER/localID0/nameunavailable/
rejected=event_fields**, while CHANNEL peer counters stay0. Sender has several
`AK control true0` lines, so do not claim an exact one-packet or loss result.
At least one AZKSCP1 logged WHISPER reached the actual score receiver; rejection
as a channel message is intentional. This control PASSES at that limited scope.
Reserved: new evidence/server-integration handoff, SCORE_CHANNEL, FEASIBILITY,
PROGRESS, prior AKW001 note status and this handoff. No runtime/server changes,
traffic, more friend tests, publish or install. Global channel gate remains open.

Next exact task: review the private server's named-channel membership,
incoming channel target mapping and recipient-prefix registration/fanout path.
Only server binaries/template are available locally; actual AnoCore handler
source/effective runtime state remain unavailable. Prepare an actionable
read-only server handoff, not a speculative addon fix. Upstream comparison is
not proof of AnoCore behavior. Do not repeat either successful whisper control,
relax filters, raise rate or enable score sharing. Public Forever scope is
separate and needs its own bounded check when available.

## Earlier whisper-control checkpoint

Latest checkpoint, 2026-10-24: AKW001 **positive control PASS**. Owner's two
private-server reports reconcile4attempted/accepted DATA,4unique listener
receipts/accepted ACKs,4matched sender ACKs; zero reported errors/throttles/
timeouts/rejects/duplicates/reordering/outstanding. Planned5/missedSlots1 at
sender is one unattempted slot, not loss. RTTn4/p50162ms/max292ms. Two CSV rows
and [evidence](../evidence/2026-10-24-akw001-private-whisper-control.md) preserve
scope/unknowns. No general capacity or global channel/public-server gate passed.

Owner reports both factionsHorde/Horde; one unsplit reply says AZKSCP1 local
registrationtrue and no roster output. Shared membership/server prefix state
remain unverified. UpstreamTrinityCore's channel send checks server-side prefix
registration, unlike its whisper path; do not claim this is verified AnoCore
implementation. New-prefix/channel distinction remains after AZKART1 succeeds.
No runtime/codec/filter/server changes, traffic, suite reruns, push or install.

Next task: existing ScoreProbe active on recipient, one plain ASCII logged
WHISPER underAZKSCP1 from the other consenting client, inspect `event route`
metadata. This is NOT RUN. No download or relaxed receiver filter. Do not repeat
the successful AKW001 or raise rate. Global scores remain unpublished.

## Evidence reservation

Active evidence reservation, 2026-10-24: own `codex/whisper-control-evidence`
from1e480db. Record owner's AKW001 positive control and both-Horde readback;
reserve PROGRESS, SCORE_CHANNEL, FEASIBILITY, network-ledger.csv, new
`docs/evidence/2026-10-24-akw001-private-whisper-control.md` and this handoff.
No runtime/server/config/UI changes or new automated traffic. Investigate
same-channel membership/native prefix registration before another packet test.

2026-10-24 19:48+02:00 — newest evidence/reservation on
`codex/score-channel-receipts`, base2ae3f7a. Owner supplied both native reports:
check_complete, sent3/accepted3, selfEcho0/peerHello0/peerACK0 on both;
CHANNEL_LOGGED/channel6/send0/build70532/membership_preserved. No matching-event
metadata line appears. [Evidence](../evidence/2026-10-24-score-channel-no-receipts.md).
Reciprocal receipt gate is NOT MET. Public server, global publishing and score
exchange remain unverified; do not select/enable the dissemination architecture.

Reserved/changed: this handoff, PROGRESS, SCORE_CHANNEL, FEASIBILITY and the new
evidence note only. Static source/API review found no clear bootstrap/receiver
bug; no runtime changes or repeated tests/traffic. Native eventCount is recorded
before route/name/payload filters, so those filters do not explain the missing
event line when a matching-prefix logged event reaches receive. Native prefix
registration/event subscription/server fanout still need actual discrimination.
Do not call acceptance delivery or classify all missing packets as proven loss.

Installed source readback now matches **all67files of77a1891**, plus one harmless
unreferenced legacy GoblinDragCar.tga from the owner's overlay copy. Preserved
it; no installation/deletion/WTF changes by Codex. Claude's checkout is intact.
Next exact task: short existing logged-WHISPER control on the same two private
clients, `/akart net listen|start "<other full name>" AKW001 0.5 16 10`, then
both `/akart net report` after20seconds. No new package. Positive receipt would
establish that known route on AnoCore, not prove the new prefix/CHANNEL fanout.
Control is NOT RUN. If it also has no incoming messages, investigate the private
server addon-message handling before more channel trials. No unlogged fallback,
rate increase, server configuration edits, push or release in this checkpoint.

## Previous reviewed package checkpoint

2026-10-24 18:44+02:00. Owner requested Claude review/push and simple second-client
steps. Claude **0afeedf** approved after runtime/pipeline/preview review; source
base **98b3ce2**, reservationde229b7, merge/runtime **77a1891** on
`codex/podracer-score-review`. Exact Claude and combined refs were atomically
pushed and remote-readback verified. Following documentation commits change
no runtime files. Main and Claude's worktree/commits/outputs are preserved.

No blocking findings. One expected merge conflict in the test count, resolved
to the actual **86/167/135** pool. New visuals preserve saved/wire kart identity,
Physics10, geometry, control/lifecycle, score eligibility, preference version
guards and the exclusive transport lease. New WoW art source is accepted for
the owner's requested Pod Racer; third-party redistribution rights remain
unresolved for release. [Full review](../reviews/2026-10-24-podracer-score-integration.md).

Executed focused actual Lua5.1 presentation/ui/menu/highscores/solo_records/
score_channel_probe/multiplayer_integration PASS7modules,66parsed. Exact outline
rebuild check PASS10. Static validator FAIL only two historical expired skill
links in PROGRESS. No full source-model/city rebuild, Lua5.4 or native visual/
peer delivery check performed in this review. No simulation assertions relaxed.
Both foreign states and400filehashes, plus installed54files, match baseline.

Prepared **AzerothKart-ScoreChannel-77a1891.zip**, project-pack directory,
67source-matched files/50,949,416bytes, SHA256
`99145cdf76689f363a061afb36885496a286a932aa4c9c92d7277d907305543c`.
CRC/member hashes/TOC entries validated; the retired drag sprite is absent.
Not installed; installed runtime remains d3fd99d. No game input or release.

Next task: both clients install this same ZIP and fully restart; on the same
server, both run `/akart scores check` within five seconds. After30s collect
both reports: stopped/check_complete and peerHello>=1/peerACK>=1 on both is
the reciprocal receipt gate. `/akart scores report` repeats; stop cancels.
See [simple setup/interpretation](../SCORE_CHANNEL.md). Self echo0 is allowed;
send acceptance alone is not proof. Scores remain local/unpublished until
delivery is verified; private AnoCore results do not establish public Forever
scope. The prior one-packet native result below retains its exact limited scope.

## Completed review/integration reservation

Review/integration reservation, 2026-10-24: own
`codex/podracer-score-review` from98b3ce2; review Claude
`claude/podracer-arrows-outline`0afeedf and publish if approved, as requested.
Prepare one combined source/test package for the requested second-client check.
Reserve reviewed merge of Claude's exact files, additive test count resolution,
ADR0009 review status, `docs/reviews/2026-10-24-podracer-score-integration.md`,
SCORE_CHANNEL/INTEGRATION_STATUS/PROGRESS and this handoff. Preserve the Codex
score store/probe, control/lifecycle, preference guards and both TOCs; preserve
Claude's authored branch/commits/worktree/untracked outputs. No main merge,
release or public score traffic. Native art/delivery remain pending.

Resumed 2026-10-24 18:34+02:00 after the approval-review quota interruption.
Implementation/evidence commit **317ace6** is saved on
`codex/score-channel-route`; the checkout was clean on resume. The following
documentation commit records this reference only. No new client test or
delivery claim; the owner's last availability answer remains no second client.

Checkpoint saved 2026-10-24 00:34+02:00 at the owner's request: no second client
is available. Own branch `codex/score-channel-route`, base30ab625. Implemented
the finite source probe plus Core/TOC/module-list wiring, focused tests and
[route/evidence guide](../SCORE_CHANNEL.md). Lua5.1 probe and UI/Menu/two-peer
mock integration PASS (four focused modules total,66parsed); source validator
retains only two historical expired skill links. No milestone advancement.

Native direct one-packet check on private AnoCore/client70532: join ID6,
prefix0, logged CHANNEL pcall true,0 (Success0); receive count0. Cleaned up
listener/global/membership; final channel lookup0. This is acceptance-only;
cross-client/public Forever delivery, score sharing and persistence remain
unverified. New addon probe not installed/native-run. Installed54files remain
d3fd99d. No push/install/ZIP/release or other addon/WTF file changes.

Claude independently advanced overnight to `claude/podracer-arrows-outline`
0afeedf (three commits over de4b291). Read its new handoff; did not integrate
or touch its files/branch/outputs. Current reservation does not edit its visual
regions. Next exact task: install a coordinated combined candidate and run
`/akart scores check` on two consenting clients within five seconds; after30s
compare reciprocal peerACK reports. Keep public-server verification separate.

## Reservation and implementation plan (completed)

Active reservation, 2026-10-23: `codex/score-channel-route`, base `30ab625`.
Owner explicitly requests establishing the shared route. Reserved: new
`addon/AzerothKart/ScoreChannelProbe.lua`, `tests/test_score_channel_probe.lua`;
Core initialization/event/slash dispatch; both TOCs; module lists in
`tests/test_ui.lua`, `tests/run.lua`, `scripts/validate_project.py`; route guide,
HIGHSCORES/FEASIBILITY/INDEX/API_CONTRACTS/PROGRESS and this handoff.
No Menu/UI/physics/art/score-store changes, other worktree edits or race traffic.
Plan: implement a finite, explicit logged CHANNEL capability check; run focused
Lua tests; inspect native delivery when the actual client is available. A send
return or self echo cannot establish cross-client delivery or global persistence.
Initial native inventory found the client closed; resumed with the owner's
private-server client after the quota interruption. See checkpoint above for
actual native results. Installed build70532 differs from pinned source70450.

## Previous solo-record checkpoint

2026-10-23 15:55+02:00. Owner now prioritizes finishing single player before further
multiplayer tests, including total finish time/name/date and a shared highscore
board. Own branch `codex/solo-highscores`, base `de4b291` (installed runtime
`d3fd99d`). No milestone acceptance is implied by the owner's handling approval.

Implemented and committed runtime **f50fa7c** after reservation18d5eb6.
Scope: new pure `Highscores.lua`/`tests/test_highscores.lua`; new native
`SoloRecords.lua`/`tests/test_solo_records.lua`; `UI.lua` successful Start context,
solo OnUpdate finish/drop accounting only; `Core.lua` record-store initialization;
both TOCs; `tests/run.lua`, UI lifecycle regressions. Supporting narrow menu
integration: `Menu.lua` home Highscores entry, bounded pooled board screen and
result saving notice; `tests/test_menu.lua` matching navigation/view tests.
Contracts/priority/progress/highscore guide docs are reserved in this checkout.
Rendering, art, physics, geometry, multiplayer state/transport, Claude's checkout
and Claude's handoff are not reserved and will remain unchanged. This is a
coordinated additive UI/backend boundary for the owner's request, not a claim
of direct acknowledgment from Claude.

Delivered: bounded immutable best-per-player total race records (32boards/50rows),
guarded full Forever identity/server timestamp, exact-once solo capture, visible
ten-row paged Highscores screen and result status. Compatibility separates
track/version/Physics10/laps3/60Hz/rules1; cosmetic karts share one board. Genuine
lost running ticks refuse the score; terminal-frame remainder does not. Stopped,
interrupted, partial and multiplayer races never submit. Full tick time, not
last/best lap, is ranked. Saving exceptions cannot block terminal control release.
Malformed/future saves remain read-only; Core now preserves malformed scalar
roots, and preference writes recheck root/current child versions. Those narrow
Menu guard amendments and 24unit result-height increase are reviewed supporting
changes to the reserved presentation boundary. No other art/physics work changed.

Executed actual Lua5.1 command `python scripts/test_lua.py --runtime lua51 --tests
highscores solo_records ui menu race loop multiplayer_integration`: PASS7modules,
64source/testLua parsed. Includes once-only/reentry/native write races, timing
eligibility, bounded defensive rankings, pages/readonly/unchanged track state,
no timed store reads/allocations and two delayed mocked peers. Measured pool
85frames/166textures/133fonts; sixframes/52fonts added. Diffcheck PASS. Static
validator FAIL only the same two historical expired skill links in PROGRESS;
all current module/load-order/doc additions produce no new findings. Fullsuite,
Lua5.4, native name/date/layout/persistence/performance/global delivery NOT RUN.
No need to repeat the passing focused checks without a new change/concern.

Both foreign branches/heads/statuses and377filehashes preserved, including
Claude's e83c889 + existing outputs. Installed54files remain exact d3fd99d.
No push/install/newZIP/release/clientinput/otheraddon/WTF file writes. Ignore
task audit data under `local-artifacts/solo-highscores-20261023/`. User's newest
request does not newly authorize publishing or replacing the shared install;
two new Lua files require full restart when a build is coordinated.

Global publication is an OPEN capability/architecture dependency: only explicit
two-peer logged WHISPER is client-verified. No automatic public traffic or
external upload, global completeness, trusted anti-cheat or native persistence
claim. The owner delegated selection to the most efficient reliable approach;
that does not establish an available all-player persistent endpoint.

The requested global requirement is INCOMPLETE, flagged for review, not silently
replaced by local storage. No remote score sharing/discovery/service exists in
this slice. All scores are client-reported, not server/anti-cheat verified.
[HIGHSCORES](../HIGHSCORES.md) documents the exact APIs/data/native pending steps;
[ADR0016](../adr/0016-solo-records-and-global-score-gate.md) supersedes immediate
multiplayer-test priority while retaining release gates. Next exact task:
establish a supported persistent global publication/query route with actual
Forever capability evidence, then implement bounded sharing. A community cache
would have eventual/incomplete scope; do not promise all-player completeness.

## Previous verified deployment checkpoint

2026-10-23 15:00+02:00. Own codex/wall-penalty-10, base455d233,
reservationd96557f, tuningc70c8b8, combined/installed runtime
**d3fd99d1d154d45f4d882c9f8cd6759a5944de28**. Following docs commit changes no
addon files. Owner explicitly requests10% impact/80% scrape and latest Claude push.

Physics10: first-contact retention0.90 plus separate0.80normal-speed ceiling
(160forward/44reverse). High-speed hits also meet the cap; below-cap first hits
independently apply10% loss. No per-tick percentage decay. Steering/recovery,
40units/s² drag, parking yaw, geometry and15fields unchanged. Prior7/8/9 peers
refused before live GO. Both friends update.

Focused actual Lua5.1 wall_slide/physics/drift/session_transport PASS,60parsed.
30tick45degree slide160speed/54.438travel; frontal escape53ticks/stationary
1.823rad unchanged. New first-hit/cap/reverse/release and old-peer tests pass.
Merge touches no Lua/testLua, so tested code is unchanged. Whitespace PASS;
validator still has only two historical expired skill links. Fullsuite/Lua5.4/
native new feel NOT RUN for this tuning.

Approved/pushed exact Claudee83c8895c3d8032a7cdf941915e5ff99971d5f52 as normal
fast-forward of origin/claude/undercity-river; live SHA matched and mainf923d15
unchanged. [Review](../reviews/2026-10-23-undercity-lighting.md). Runtime art delta
is only Undercity Background/Preview. Geometry/native code unchanged. Offline
camera review, AST and TGA checks pass; full rebuild/native lighting NOT RUN.
Canonical Claude handoff imported unchanged, with no direct acknowledgment
claimed. Codex's later Physics10 branch is local, not pushed; no release.

Installed54files match source/manifest/ZIP,54priorfiles backed up/verified.
OnlyPhysics/addonreadme/twoUndercitytextures differ;50runtimefiles unchanged.
Manifest `local-artifacts/wall-penalty-10-20261023/backups/20261023-145931-919-febd065f4ce44ece99686fb7d193219f/install.json`.
ZIP from installed folder:
`%USERPROFILE%/Downloads/Forever_Addons/AzerothKart-Multiplayer-d3fd99d.zip`,
49,601,326bytes; SHA256 `56b8fe1c43401c7158bce19e5a3fd733ef6f4c26b4db91c214e292605fa3f1ce`.
CRC/exactpaths/hashes and unchanged-target packaging PASS; oldZIP preserved.
Receipts/logs ignored under `local-artifacts/wall-penalty-10-20261023/`.

Both foreign worktrees'377filehashes/statuses/branches/HEADs preserved, including
Claudee83c889 and pre-existing outputs. No foreign source/handoff/checkout changes,
otheraddon/WTF/SavedVariables/clientinput writes. Shared source/docs coordinate
the integration. Future visuals should retain this newer Physics10 baseline;
do not install the older standalone Claude branch over it.

Next exact task: owner fullrestart for changed texture cache, then test wall
scraping penalty. Both friends use Physics10. Native feel/appearance, official
results/contact authority, fullsocket recovery and release gates remain open.
