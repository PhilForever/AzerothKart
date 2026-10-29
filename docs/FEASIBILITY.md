# M0–M2 feasibility — evidence gates

**2026-10-29 native failure:** owner build70532 screenshots show both Mirage
and Arathi abort near10s with send_throttled, remote stuttering and no dropped
simulation/hitch frames. The prior candidate fails sustained native racing
acceptance. New bounded throttle recovery and adaptive remote forecasts have
offline coverage only; no capacity/smoothness gate is passed. Exact evidence
and one short next race check: [native throttle](evidence/2026-10-29-native-throttle.md).

**2026-10-27 remote position finding:** owner confirms the friend's kart jumps.
Heading was reconciled but packet x/y replaced the forecast immediately. Actual
UI mock replay at2Hz snapshots/350ms transit/60Hz draw measures braking max step
66.667→6.667world units; packet-boundary step3.333, normal straight motion has
no held frame/extra interpolation delay. Geometry recovery/blocked timeout,
continuous revisions, repeated clock, stale/terminal/exit and read-only state
regressions pass. These are offline measurements, not native latency/FPS/feel.
All11course grids and one-run finish/rematch are offline-tested; native new
sprint play remains NOT RUN. No send-rate increase or eight-player gate pass.


**2026-10-26 score-discovery finding:** owner screenshots show separate own-only
Graveyard boards, channel member list pending and0connected. Pinned70450source
confirms the existing display-index/tuple mapping; its native channel UI uses
selection before roster reads, with no documented request-only method found.
The old tests incorrectly assumed joining immediately fills that cache. No
selection borrowing, ordinary/unlogged fallback or working public route is
inferred. Additive native-group/validated-session discovery and bounded source
leases are now implemented/offline-tested; [short next check](AUTOMATIC_SCORES.md).
Initial CUA observation found an active kart drive and issued no game input;
current26October inventory has no running WoW window. Native receipt NOT RUN.


**2026-10-25 group route gate:** [short finite PARTY/RAID check](GROUP_DELIVERY.md)
is implemented with actual native recipients/whisper receipts, fixed roster and
shared race-window pacing. The pinned70450generated API source documents the
chatType argument; no current native group delivery or capacity is inferred.
This is one20second single-sender check, not a production race or eight-racer
load proof. Native check NOT RUN; no new grouping requirement is selected.

**2026-10-25 remote display source result:** at2Hz/350ms transit/60Hz render,
the old500ms horizon froze160of249frame intervals and jumped up to70units at
200speed. The bounded transit-aware path has0held intervals and3.333unit max
step in that synthetic straight. Steady-turn prediction error is1.465units
versus41.788with the old chord direction. These are actual Lua5.1/offline
measurements, not native ping/feel or universal prediction guarantees.

Automatic score integration, 2026-10-25: cached channel-roster discovery plus
logged WHISPER, community saves, catch-up and notices are wired/offline-tested.
[Current behavior and pending native check](AUTOMATIC_SCORES.md). No native
roster population, delivery latency, cross-faction or scale pass is claimed.
The previous failed CHANNEL broadcast experiment remains unchanged.

**Score-prefix control, 2026-10-24 20:18+02:00:** owner supplied an actual
AZKSCP1 logged WHISPER event at the score receiver: WHISPER/localID0/
nameunavailable/rejected=event_fields. Expected route guard; no score accepted.
At least one new-prefix event received; repeated sender calls have no reconciled
receipt count/latency. [Evidence and server handoff](evidence/2026-10-24-score-prefix-whisper-control.md).
Stop repeating both successful whisper controls. CHANNEL/global publication
remain unverified; next is actual server membership/prefix/fanout inspection.

**AKW001 positive control, 2026-10-24:** owner supplied both native endpoints:
4attempted/4accepted DATA,4unique receipts,4accepted/matched ACKs, no reported
error/throttle/timeout/reject/duplicate/reorder/outstanding. Sender's planned5
includes one unattempted local slot. RTT n4/p50162ms/max292ms. General logged
WHISPER is confirmed at this narrow scope on private AnoCore; no sustained/global
gate is completed. Both factions reportedHorde; local AZKSCP1 prefix true but
no roster output. [Evidence/limits and the remaining same-prefix control](evidence/2026-10-24-akw001-private-whisper-control.md).

**Latest score-channel evidence, 2026-10-24 19:48+02:00:** two owner-supplied
private AnoCore reports on client70532 show3accepted sends each and no peer
receipt/reply or matching-event metadata. Reciprocal gate NOT MET; delivery,
loss and public-server support cannot be inferred. Static receiver review found
no clear filter/bootstrap defect. [Full evidence and the short private-server
WHISPER control](evidence/2026-10-24-score-channel-no-receipts.md). The later
controls are recorded above. Global publishing remains disabled; no rate
increase or fallback.

**Front end, 2026-10-21 (Claude, proposed on `claude/ui-flow`; no client evidence):** the window opens on a main menu, and the first run of a session starts from **Single Player → Race!**. The bar's Start Test Drive button now reads **Start Race**, and Print Probe shows only with Settings → Show developer info; `/akart probe` is unchanged. Procedures below that name Start Test Drive use Start Race or Race!. Explicit counts become 65 frames/160 textures/79 font strings. Its client appearance, fonts and sounds are **NOT RUN** ([client check](art/ui/front-end.md#client-check-not-run)).

**Menu follow-up, 2026-10-21:** a pooled Close results button dismisses only the result panel and retains the stopped run. The combined source retains Claude's 38 effect textures: explicit pool is now 10 frames/151 textures/13 font strings; earlier counts below retain their historical scope. `/akart net help` prints plain connection-test steps without registering or sending. Focused Lua5.1 UI/adapter checks pass; the combined build was installed and Close results/help were observed in the client at 00:24–00:28 CEST (PROGRESS); motion/performance and all network windows remain pending.

**Current Codex slice, 2026-10-20:** Test Oval v2 has two swept solid-barrier fixtures; Mirage gains no obstacles. Physics v7 retains v6 handling and the fifteen-field state. Two preallocated visual markers change the source pool to 9 frames/113 textures/13 font strings; prior live 9/111/13 evidence describes earlier source. Focused offline collision/replay/UI results are in PROGRESS; client obstacle appearance/feel is **NOT RUN**. No deployment/client action is part of this slice. [ADR 0010](adr/0010-multiplayer-release-priority.md) prioritizes verified multiplayer over ghosts/time trials and sets the multiplayer + three-map/eight-kart release target; all transport measurements remain pending.

**Owner's handling feedback, 2026-10-20:** the previous drift required small circles to charge on Test Oval and lost its meter during steering corrections. Physics v6 reduces drift yaw from 1.15 to 0.75 of normal yaw, moves charge tiers from 54/108 to 30/60 valid ticks, and retains charge for twelve held-Space correction ticks without adding charge. A valid road/speed release can spend that retained tier; brake, low speed, rough ground and walls still clear it immediately. Ordinary steering, input bindings and the three-lap flow are unchanged. This is a targeted response to reported play difficulty; improved version-6 handling is **NOT RUN** in the client, and M1 remains open. See [the exact mechanics](PHYSICS.md#implemented-local-drift-slice) and PROGRESS for executed offline checks.

**Owner's view feedback, 2026-10-20:** the supplied screenshot shows the opaque Mirage background loading in its earlier north-up whole-map view, with the right-hand straight and starting kart visible. It also makes the distant kart and wasted side margins clear. This is static background-load/orientation evidence only, without a fresh client build readback, camera-motion measurement, alpha test or performance sample. The current response is a closer north-up follow camera at scale 1.5, filling 800×480 with cropped background UVs and 60 world units of heading look-ahead. A separate 01:30–01:32 CEST stopped client check confirmed the closer UV crop, larger kart, Start alignment and West-strip clipping on build 70450; motion and edge behavior remain **NOT RUN**. [Owner screenshot scope](evidence/2026-10-20-mirage-static-background.md); [new static camera evidence](evidence/2026-10-20-mirage-camera-static.md).

**Owner's art priority, 2026-10-20:** [Mirage Raceway](art/MIRAGE_RACEWAY.md) now precedes the deferred lap-split recap. Its blockout uses one original geometry-aligned TGA background and the existing placeholder kart. The concept board remains outside runtime; vehicle sprites and painterly scenery follow the closer camera. Build-70450 generated signatures for file textures, UVs and rotation were inspected. Opaque whole-map loading/orientation is observed; transparent sprite alpha and production sprite facing/rotation remain **NOT RUN**. No client or performance gate was promoted.

**M0 is open. Actual-client acceptance is PARTIAL.** Two human near-minute drives are recorded in [the driving evidence](evidence/2026-10-19-m0-client.md). The owner authorized unattended use of the opened client while unavailable for manual testing. A [stationary profiler window](evidence/2026-10-19-m0-stationary-profile.md) produced 600 valid samples. Later [layer isolation and normal-startup checks](evidence/2026-10-19-m0-road-layer.md) verified a focused fix for the road's horizontal seams. The owner-deferred combat/death checks, full F1/F2/F5, independent duration/handling feedback and supported-scale acceptance remain open. Simultaneous W/Up remains SKIPPED at the owner's request.

**Current build-first development, 2026-10-20:** [ADR 0007](adr/0007-build-first-development.md) keeps long probes deferred while local work progresses. MirageRaceway provides a pure 1024-square, 16-vertex capsule-road blockout (112 wide, perimeter inset 18), north-facing spawn and four ordered gates. The closer scale-1.5 camera transforms background, kart and clipped gate/wall regions uniformly; the [JSON/SVG layout guide](art/MIRAGE_RACEWAY.md#implemented-geometry-blockout-and-next-art-slice) remains a whole-map authoring overview. The stopped Track button selects Mirage or Test Oval; the latter remains the reload default and fallback. Successful selection resets the local run/sample; a failed guarded background load preserves the current track and result. The map renderer remains independent of current v6 handling; countdown/three-lap/best-lap flow is unchanged. Explicit allocations remain 9 frames/111 textures/13 font strings, pooled across selections and camera movement. No new vehicle sprite is included. The closer static camera/UV crop and Start/West strips are observed on build 70450 with counts 9/111/13. Camera motion/edges and transparent-sprite client checks are **NOT RUN**; M0/M1/M3 acceptance and multiplayer gates remain open. See PROGRESS for executed checks, installation and the next task; earlier live evidence retains its original scope.

**14:02 CEST continuation:** the earlier road-only snapping attempts failed and were restored at 08:58; the owner subsequently authorized diagnosis. Isolating the grass texture showed an occlusion relationship, and assigning it explicit `BACKGROUND,-1` priority allowed snapping to be disabled only on the 96 bands. The focused source change, regression tests and verified installation passed a controlled normal reload with full road/controls visible, no apparent seams, 96 expected band settings, unchanged default grass snapping and counts 6/99/3. No live texture mutation was needed after that reload. The prior renderer promotion blocker is resolved for this scoped candidate; native batching internals and full performance/scaling acceptance remain unproven.

## Observed local installation, 2026-10-18

- Read-only file inspection found `C:\Program Files (x86)\World of Warcraft\_classic_beta_\WowB.exe` with file/product version `1.60.1.70450`.
- `_classic_beta_\.flavor.info` contains `Product Flavor!STRING:0` and `wow_classic_beta`.
- The initial process-name scan found no running `Wow*` process at that time. A live client was available later for the checks below; the initial scan is historical context.
- Later live `GetBuildInfo()` returned `1.60.1 70450 Oct 15 2026 16001`, with `WOW_PROJECT_ID=18`. The addon probe reported selected TOC `Camelot` and version `0.0.1`; the AddOns list showed it enabled with no incompatibility notice. This confirms the tested install's interface and TOC selection.
- TOC custom metadata `X-AzerothKart-TOC` distinguishes `base` from `Camelot` for runtime discovery. Recheck actual output after client/install changes; do not infer selection from filenames.

Only `addon/AzerothKart/` was installed for this developer smoke; all nine installed files matched tested-source SHA-256 values. No other addon or SavedVariables files were edited for installation. The [sanitized live evidence](evidence/2026-10-18-m0-client.md) records observations and local artifact paths. Successful loading and this short smoke do not establish complete M0 acceptance.

## F0: runtime identity and available APIs

**2026-10-19 continuation:** desktop inventory confirmed WoW despite an empty shell process scan. The timing probe was installed with a verified backup/nine matching hashes, reloaded and used for two human drives. Later startup loaded the analytical-band renderer, profiler and stopped-window combat source fix; the combat behavior itself was not retested. The stationary window again reported `1.60.1`, build `70450`, interface `16001`, selected TOC `Camelot`, no event-registration failures and counts 6/99/3. See [the driving continuation](evidence/2026-10-19-m0-client.md) and [stationary checks](evidence/2026-10-19-m0-stationary-profile.md). Full timed-drive and extended combat-note acceptance remain pending.

Run the exact read-only `/dump` commands in [CLIENT_API.md](CLIENT_API.md), capture output and record date, build, interface, project ID, selected TOC and missing APIs. A missing API is a result, not permission to substitute a guessed protected call. If the addon does not load, first capture the AddOns-list reason and Lua error; do not mark F1/F2 passed.

**Observed:** runtime identity/load above; core creation, combat, clock, frame-rate and text-focus APIs were functions. The probe reported keyboard/propagation support and `eventRegistrationFailures=none`. Both `IsGameWindowFocused` and `IsWindowFocused` were absent. `C_ChatInfo.RegisterAddonMessagePrefix`, `.SendAddonMessage` and `.SendAddonMessageLogged` were functions, with `Enum.SendAddonMessageResult` a table; no prefix registration or packet send was performed. Function presence is availability evidence, not a transport or combat behavior result.

## F1: rendering and bounded timing

### Mirage blockout first-load probe

**Status: earlier whole-map load/orientation OBSERVED in the owner's screenshot; closer static camera crop/Start alignment/West clipping OBSERVED on build 70450 at 01:30–01:32 CEST, 2026-10-20. Camera motion/edges NOT RUN.** This short camera check does not require another combat, scale or sustained-performance session.

1. Out of combat after the verified addon update, `/reload`, then `/akart`. Confirm Test Oval is initially visible. While stopped, click **Track: Test Oval** once; it should read **Track: Mirage Raceway**. A load refusal should be visible and leave Test Oval and its retained sample available.
2. Confirm the salt-flat view fills the full 800×480 canvas without the previous dark side margins. The starting kart faces upward and is visibly larger; road and gate widths grow with it. Only the nearby part of the track is visible. Check that the Start strip lies across the road and no oval bands cover Mirage. This stopped check alone can establish texture crop/orientation, without driving the WoW character.
3. If a human is available to drive, click **Start Test Drive** and briefly follow a bend. Confirm the camera stays north-up, follows smoothly and shows more road ahead of the kart. Gate/wall strips must align with the background and disappear at canvas edges without drawing over the HUD. Press Escape: the exact stopped view should remain fixed through close/reopen. Report any jump, flip or misalignment; do not infer sustained performance from this smoke. If human driving is unavailable, mark motion checks **NOT RUN** and stop after step 2.
4. While stopped, switch back to Test Oval, then Mirage. Confirm Oval retains its prior fixed overview and Mirage restores the close view. Click **Print Probe** once and record the map, tick, explicit counts and actual build. Counts should remain 9 frames/111 textures/13 font strings. A new `/reload` returns to Test Oval. Record executed steps separately from pending ones.

The background is opaque, so it cannot prove transparent-sprite alpha or future sprite-atlas UVs. Those checks remain **NOT RUN** even when background UV cropping works. No file renaming, live texture mutation or WoW movement automation is needed for this probe.

**M0 claim:** the pooled primitive oval and one kart render correctly without growing the addon's explicitly allocated UI object counts during repeated drives. This is a small workload, not the future 32-sprite benchmark.

**Historical short smoke, 2026-10-18:** the oval and orange kart rendered at 1920×1080, normal `uiScale=1`, `useUiScale=0`; Start advanced ticks. One stopped probe reported `frames=1871`, `ticks=534`, `maxElapsed=0.0310`, zero dropped time/hitch frames and UI counts of 6 frames/99 textures/3 font strings. A closed-window whole-client FPS sample was `207.6124420166`. These were short observations, not rotation/handling proof, addon CPU cost or scaling/stress acceptance. A single W tap did not give clearly measurable displacement at that time; the later human drives below supply movement/rotation evidence. No AzerothKart error dialog was visible, but error/taint logging was not enabled.

1. Out of combat, open `/akart`, run `/akart probe`, and record FPS using `/dump GetFramerate()` before starting. Capture resolution, UI scale and a screenshot of the window.
2. Click **Start Test Drive**, verify the HUD resets to tick 0, then drive and steer manually for approximately 60 seconds using an independent timer. Press Escape, dismiss the normal game menu if opened, then run `/akart probe`. Do not type the command during an active timing sample: opening chat deliberately ends capture.
3. Record external duration, reported `activeFrameSeconds`, `simulatedSeconds`, `callbackHz`, `frames`, `ticks`, `maxElapsed`, `droppedSeconds`, `hitchFrames`, accumulator, stop reason and addon frame/texture/font-string counts. The stopped HUD tick must match the probe tick immediately. Repeat the probe several seconds later without Start: timing values and ticks must stay frozen. Close/reopen must retain that stopped sample; only a deliberate new Start resets it. Repeat three drives. Counts must remain stable.
4. Repeat at UI scales 0.75, 1.0 and 1.25 **only if supported by the normal client UI**; otherwise record actual available scales. Do not force a hidden/unsupported CVar value. Check kart rotation, clipping, text and controls.
5. After the short F2 safety smoke passes, run 15 minutes idle/open and 10 minutes driving. Record before/after FPS, probe output, errors and visible hitches. Use the normal game FPS display if desired.

`activeFrameSeconds` sums valid `OnUpdate` elapsed values accepted during the active drive; it is not an independent wall-clock timer or CPU measurement. `simulatedSeconds` is `ticks × 1/60`; `callbackHz` is `frames / activeFrameSeconds` (zero before any elapsed time) and describes delivered callback cadence, not separately sampled whole-client FPS. Check `activeFrameSeconds ≈ simulatedSeconds + droppedSeconds + accumulator` at printed precision. Stop preserves the fractional accumulator for this accounting; it cannot advance while inactive, and Start creates a fresh clock.

`maxElapsed` is a whole-frame interval delivered to `OnUpdate`, not this addon's CPU cost. Dropped time measures bounded catch-up, not network loss or a pause duration. No chat output or UI object creation should occur every simulation tick. Reported object counts cover the UI module's explicit allocations; the bootstrap event frame, template internals and other addons require separate accounting. A long Alt-Tab interval may cause dropped time; there must be no long catch-up burst or automatic resume. The zeroed timing baseline and two stopped samples below are observed; the complete three-drive protocol and remaining F1 checks stay **PENDING**.

**Gate:** stable counts for this workload, readable primitives, no Lua/taint errors or visible sustained hitching attributable to the prototype, and F2 release tests passed. The future workload target (about 50 static sections, up to 32 moving sprites, at least 45 FPS on a recorded machine) remains untested. A claimed >10 ms addon overhead requires separate CPU profiling; frame intervals cannot establish that claim.

**F1 sample update, 2026-10-19:** two human-controlled drives recorded 58.2120 / 62.6020 active frame seconds and 3492 / 3756 ticks, no dropped time or hitch frames, max frame interval 0.0700 s and explicit counts 6/99/3 in both. Callback cadence was 226.26 / 228.84 Hz. Stopped HUD ticks matched; delayed numeric readbacks stayed frozen, including first-sample close/reopen. Both stop reasons were mouse-click release. External timer durations and handling ratings were unreported. [Evidence and remaining samples](evidence/2026-10-19-m0-client.md); partial F1 evidence, not full acceptance or addon CPU profiling. No third drive is requested during the owner's redirected development work.

**Primitive alignment, 2026-10-19:** replaced the 96 centerline tiles with 64 gray outer-ellipse bands and 32 grass island bands from the unchanged Track radii. The old renderer painted `(400,440)` as grass despite it being drivable. Actual mock rectangles now agree with `Track.isDrivable` at 92,853 grid points outside a 3.5-world-unit vertical boundary margin. Object counts remain 6/99/3, including through the existing update/reopen regression. Physics/timing are unchanged. [Raster bounds](TRACKS.md) are 3.40625 vertical units outside and 2.625 inside; no exact vector/horizontal-edge claim. The road, island, marker and kart loaded in the later stationary session at 1920×1080, `uiScale=1`, `useUiScale=0`, separately measured `UIParent:GetEffectiveScale()=0.71111112833023`. Thin horizontal seams were visible. One whole-client stopped FPS sample was `226.84307861328`; it is not sustained performance. The later source fix and fresh effective-scale readback are recorded below; the supported-scale matrix remains **NOT RUN**.

### F1 optional scoped performance probe

Use `/akart perf on` while stopped to validate a guarded timer read and arm the next deliberate Start. The first 600 active updates collect three readings each around `Loop.advance` and render/HUD work; collection then stops silently while driving continues. Default off, no retained sample array or extra UI objects, no periodic chat. `/akart perf` explicitly reports three lines of state/counters, phase averages/maxima and scope. `/akart perf off` retains stopped aggregates until the next Start; close/reopen also freezes them. The six-line ordinary probe is unchanged.

Build 70450's locally pinned generated API docs specify `debugprofilestop` elapsed milliseconds; [CLIENT_API.md](CLIENT_API.md#optional-bounded-updaterender-timing) records provenance. The addon never resets the shared timer. Missing/throwing/nonfinite/backwards readings or validation failures count invalid attempts against the same cap without changing simulation. Shared resets can occasionally evade the backwards check. These are instrumented elapsed spans including probe overhead, excluding input guards, final aggregation/report and native GPU work; they are not exclusive CPU attribution, whole-frame intervals or a sustained-FPS result.

Offline tests exercise known phase totals/maxima, finite overflow rejection, 600-attempt/error caps, zero reads when off, stopped/fresh-window behavior, stable 6/99/3 counts and identical 650-update profiled/unprofiled driving state. All eight tests pass in each Lua 5.1/5.4 runtime, with 16 files parsed.

**Live stationary sample, approximately 08:37–08:46 CEST:** guarded arming succeeded; the report reached `attempts=600 samples=600 invalid=0 limit=600`, state `complete`. Simulation average/maximum was `0.0119/0.0363` ms, render/HUD `0.0145/0.2027` ms and total `0.0264/0.2111` ms. The stopped ordinary sample reported 7334 frames, 1959 ticks, 32.6520 active seconds, 32.6500 simulated seconds, 0.00200 remainder, 224.61 callback Hz, zero dropped time/hitch frames, maximum elapsed 0.0700 s and counts 6/99/3. Enter stopped capture with `Other key released controls`. Delayed close/reopen reports retained the performance values; off disarmed while retaining them. A fresh unprofiled Start/reset was not tested in this sequence. [Exact evidence and start method](evidence/2026-10-19-m0-stationary-profile.md).

Only the first 600 eligible callbacks contributed to those performance aggregates, not the entire 32.652-second active interval. No driving keys or avatar movement were supplied. This is not the third human F1 drive, human handling evaluation, sustained CPU/GPU/FPS acceptance or proof of zero errors/taint. [Client-checklist section 3a](../tests/MANUAL_CLIENT_CHECKLIST.md#3a-optional-bounded-update-render-timing) retains unexecuted checks; synthetic clock values must never be entered as live measurements.

### Renderer layer isolation and scoped fix

The build-70450 generated signatures and live function types support `SetTexelSnappingBias(0)` and `SetSnapToPixelGrid(false)` on ordinary textures. A guarded one-off preview on all 99 existing canvas textures reported 99 successful setter pairs and removed the observed seams at the initially measured scale. Applying the same settings only to the 96 road bands during construction hid the road after normal reload. A repeated all-99 preview printed `AK post-init 99` and restored the road after that first failure. Moving the creation setters after color/size/anchor setup failed again; no preview was run after this second failure. Restoration and the third reload followed directly. Order is not an established cause. Both population and timing differ, and no specific public API guarantee has been shown to be violated.

The two rejected installs are recorded in [the earlier evidence](evidence/2026-10-19-m0-stationary-profile.md). Source/tests were restored to `38faab2` at that time. Rollback manifest `artifacts/AzerothKart/20261019-085619-881590/install.json` records the verified replacement; a normal reload returned the original road at approximately 08:58, and ten installed hashes matched source independently at 08:58:33. Effective scale was not reread at that rollback. This historical restoration was not a seam fix.

**Reviewed continuation:** at approximately 09:08–09:12, changing only the 96 existing bands reproduced the disappearance after creation. Hiding only the unique canvas grass restored the road; showing it hid the road again. Matching only grass snapping also restored it, without touching marker/kart. In a separate fresh session at approximately 09:14–09:16, lowering only grass to `BACKGROUND,-1` retained the road with seams; disabling snapping on only the 96 bands then removed seams while retaining visibility. These results isolate a grass/band state-and-priority interaction; they do not establish native GPU/batching mechanics or an API contract violation.

The retained source gives grass explicit `BACKGROUND,-1` priority and configures optional bias `0`/snap `false` on only the 96 bands after color/geometry setup. Geometry, physics and object counts are unchanged; calls occur only during construction and missing/throwing optional setters cannot stop driving. A test-first Lua 5.1 RED run failed at the new snapping assertion; complete Lua 5.1/5.4 suites subsequently passed, 16 files/eight tests each, including 92,853 geometry points and no reconfiguration on updates/reopening. Only UI.lua was installed with verified backup, manifest `artifacts/AzerothKart/20261019-091849-478523/install.json`. Independent ten-file source/install hash matches were recorded at 09:20:08 and 13:54:48.

**Controlled startup, approximately 13:57–14:02:** normal reload and ordinary open, followed only by read-only diagnostics, showed the whole road/island/marker/kart and controls without apparent seams. Effective scale was freshly read as `0.72452831268311`. The probe was zeroed/inactive, counts 6/99/3, build 1.60.1/70450/interface 16001/Camelot, no event-registration failures and required API flags true. All 96 band snapping states were verified; grass read `BACKGROUND,-1` with unchanged default bias `0.30000001192093`/snap `true`. Close/reopen/close retained inactivity/counts; final state hidden, inactive, profiling off. [Exact chronology and limits](evidence/2026-10-19-m0-road-layer.md). Supported-scale matrix, full taint/input lifecycle and sustained performance remain pending.

**Stopped/open idle result, 15:29:48.901–15:45:06.499 CEST:** PASS for this scoped workload/build/scale. The measured interval was 917.598 wall-clock seconds (917.608 monotonic), with no agent input, Start, reload or scale changes. Endpoint probe retained all clock values/tick 852, counts 6/99/3, inactive state and profiling off. Whole-client FPS points were 206.00857543945 / 198.3470916748; effective scale remained 0.72452831268311. Passive views showed readable road/controls without an observed error dialog; normal AFK occurred without disconnection. Close/reopen retained the counters and final readback was hidden/inactive/profiling off. An earlier attempt was interrupted by confirmed owner use and is not counted. [Exact evidence](evidence/2026-10-19-m0-idle.md). This does not establish sustained FPS, memory/CPU, continuous hitching/taint, ten-minute driving or full F1 acceptance.

**Scale attempt, 16:19–16:27 CEST: INCOMPLETE / REVIEW NEEDED.** Normal Options exposed Use UI Scale, initially unchecked at stored 100%. Attempts to apply the checked 100% state hit timed confirmation/reversion before acceptance; no temporary effective-scale/probe/addon-appearance result was collected. Original checkbox/CVars 1.000000/0 returned, but effective scale changed from 0.72452831268311 to 0.71111112833023. All stopped counters/tick 852 and counts 6/99/3 stayed unchanged; final state hidden/inactive/profiling off. Further scale/client mutations stopped under checklist section 3c's restoration rule. This is not an established API contradiction; prior physical/window dimensions were not measured. [Exact commands and chronology](evidence/2026-10-19-m0-scale.md). No accepted-alternative or full supported-scale pass.

**Deferred M0 review, PREPARED/NOT RUN:** one guarded read-only physical-screen/default-scale/UIParent geometry snapshot at unchanged settings, then review the mismatch without reconstructing an unmeasured baseline. [Client-checklist section 3d](../tests/MANUAL_CLIENT_CHECKLIST.md#3d-read-only-geometry-review--deferred-m0-check). No scale changes, CVar writes, reload, Start or character input. Per ADR 0007, this does not block current local M1 development.

## F2: deliberate input capture and combat safety

**2026-10-20 revised-menu check, scoped:** combined source `7fcdd89` installed with 20/20 hashes and loaded through `/reload`. On Mirage, stationary M and left/right canvas clicks kept the run active; Stop ended it through its own callback at tick 2715, preserving the sample. Restart began a fresh countdown; Escape ended it and opened the normal WoW menu, then Close hid the stopped window. Explicit counts 9/113/13, registration failures none. Held-input/overlapping-panel/focus and broader acceptance remain pending. [Exact evidence](evidence/2026-10-20-menu-integration-client.md).

The prototype starts only after **Start Test Drive** outside combat. Under the owner's 2026-10-20 menu direction, incidental mouse clicks and unassigned keys leave countdown/driving active; unassigned keys are consumed during keyboard capture. **Stop**, Escape and Close explicitly end the run. Enter/`NUMPADENTER` deliberately release capture for chat, and actual text focus, hiding, world leave/logout and an available application-focus loss check retain their stop paths. Stop stays enabled while active, and its click must reach its own callback. A stop clears held key aliases and freezes the clock, preserving its fractional accumulator for timing readback. Only a fresh Start/Restart discards that sample and resets the clock. Returning focus, ending combat, showing the window or logging in must never restart driving automatically. The changed incidental-input/Stop flow requires a focused actual-client check; this paragraph does not establish a new pass.

**Historical partial live observation (earlier input policy):** idle Escape released capture and opened the normal game menu; Close/reopen stayed stopped with ticks unchanged across the closed interval; first Enter released capture and opened chat; Stop released through global mouse-down before its callback; idle Alt-Tab returned stopped through the unknown/Alt-key route. All-click and unknown-key stopping are superseded by the owner's current direction. Those earlier results do not verify the new incidental-input behavior, the corrected Stop callback or held-key Alt-Tab behavior. The owner subsequently reported actual combat closed the window, displayed the interruption note and left WoW controls working. Held throttle/release outcomes remain pending; simultaneous W/Up was explicitly skipped by the owner. [The evidence](evidence/2026-10-18-m0-client.md) separates observations, human reports and pending cases.

**Confirmed combat rule:** [ADR 0006](adr/0006-combat-interrupted-results.md) requires closing the racing window, stopping input/simulation and retaining **"Game interrupted by combat"**, with no automatic resume. Future race standings are finalized once from actual current placements. M0 has no standings and must not invent them. Close/note/terminal-once behavior is covered offline; the owner confirmed actual combat closure/message/working controls. Repeated events, retained note after deliberate reopen, no auto-resume and full taint auditing remain separate live checks.

Use [the client checklist](../tests/MANUAL_CLIENT_CHECKLIST.md) for sequential driving aliases, explicit Escape/Stop/Close and chat/Enter exits, continued driving after unassigned keys or incidental clicks, actual text focus, Alt-Tab, window hide/show, world transition, `/reload`, logout/login, opening/starting while in combat, and combat beginning during capture. Keep the owner's simultaneous W/Up row SKIPPED; do not request that combination again. After each performed stop check, verify ordinary WoW movement and chat manually. A status message alone does not prove keyboard consumption ended.

The probe reports optional game-window focus API availability and unavailable events. Required text-focus, combat and keyboard/propagation support must be available for capture to start; missing required support fails closed. `GLOBAL_MOUSE_DOWN` support is no longer a capture dependency. The two observed application-focus getters are absent on build 70450. Unknown/Alt-key stopping has been removed, so the prior idle Alt-Tab result is not a fallback guarantee; held throttle/release-outside behavior remains **NOT RUN** for the new policy. Do not substitute the unrelated unit-focus event. Never invoke the restricted propagation setter during combat. Deferred restoration after combat is an implementation detail that must be tested against actual behavior and taint output.

**Gate — still pending:** every release route restores ordinary controls, Start is rejected in real combat, and combat interruption closes the window, stops simulation/input and retains one interruption note with no auto-resume or protected-action errors. Any stuck input or combat taint blocks M0; do not bypass it with protected-action tricks. A permitted on-screen-control fallback would require a separate scoped implementation and evidence.

**Source follow-up, 2026-10-19:** offline reproduction found that a second close/reopen or rejected Start hid the retained combat note. The source now keeps the interruption reason visible through repeated closes and displays any Start refusal alongside it. Lua regression checks cover the frozen result/tick/state/clock, one notification, no automatic resume and successful fresh Start reset. This is not a new live result: the extended sequence in the client checklist is **NOT RUN**.

**Stopped-window finding, 2026-10-19 ~02:38 CEST:** during sample 2's stopped readback, the character was attacked and died while the kart window remained visible. Source skipped `PLAYER_REGEN_DISABLED` when inactive; event delivery itself was not instrumented, so this is not an established API contradiction. The new regression reproduced that source failure. Combat-start events now hide any shown inactive window, preserving the completed sample/result/reason and emitting no new active-drive interruption. Existing active-drive interruption behavior is unchanged. Explicit combat-time reopen remains available to inspect a retained note and Start refusal; inactive OnUpdate does not repeatedly hide it. Lua 5.1/5.4 regressions pass. The source was installed and loaded during the later stationary session; real combat verification remains **NOT RUN** at owner direction. Third drive remains on hold. No character/combat/death-dialog action was automated.

## F3: deterministic local simulation

For identical initial state/seed and tick-indexed input vectors, compare state at every tick over at least 10,000 fixed steps, including final state. Compare varied render schedules and bounded hitch behavior separately. Record commands and runtime version in `PROGRESS.md`. Offline determinism applies to the tested runtime; it does not establish cross-client floating-point compatibility or good handling. M1 still requires direct play and handling metrics. Local checkpoints, lap timing and three-lap lifecycle are implemented; full route/production acceptance remains open. The 2026-10-20 handoff checkpoint executed the full Lua 5.1 suite, including all fifteen Physics-v6 fields over 10,000 ticks at 30/60/144 simulated render Hz. This is same-runtime evidence only; no new client result follows.

## F4: transport capacity — bounded two-peer experiment, production gate open

**Basic compatibility evidence reused; Azeroth Kart capacity still pending:** IOU's recorded two-client test on 16 October 2026 used Forever 1.60.1/build 70425 and completed four exact logged-addon-WHISPER round trips, including ASCII, Norwegian UTF-8 and 239/240-byte packets. The source evidence is the sibling repository's `IOU-GitHub/docs/connection-test.md`, with implementation in `IOU-GitHub/transport.lua`. This establishes a working route and full-name identity handling in that session; it does not measure sustained racing traffic or transfer those results to another build/prefix. Repeating basic connectivity as a prerequisite is unnecessary.

Under [ADR 0012](adr/0012-forever-logged-transport.md), the current `NetworkProbe.lua`/`TransportProbe.lua` experiment uses **WHISPER_LOGGED**: `C_ChatInfo.SendAddonMessageLogged` and `CHAT_MSG_ADDON_LOGGED`, with native channel argument `WHISPER`. The CSV channel label is `WHISPER_LOGGED`, distinguishing it from the earlier unlogged harness. There is no ordinary-whisper or unlogged fallback. **The first scoped Azeroth Kart window completed:** [AKT722 evidence](evidence/2026-10-21-akt722-network-window.md) records both peers stopped with `window_complete` at 0.5 DATA/s, 16-byte DATA, 120 configured seconds. There were 59 accepted DATA sends, 59 unique listener receipts, 59 accepted ACK sends and 59 matched sender ACKs; all rejection, duplicate, reorder, timeout, late, outstanding, throttle and error counters were zero. Prefix registration and every send returned numeric `0` on both sides. The exact client builds/interfaces, location and test UTC time were not supplied; historical build-70450 observations do not attest this session's build. See the [network checklist](../tests/MANUAL_NETWORK_CHECKLIST.md) and [experiment ledger](experiments/network-ledger.csv).

Sender RTT had 59 samples: p50 **697 ms**, p95 **779 ms**, p99/max **881 ms**. Listener arrival gaps had 58 samples: p50 **1995 ms**, p95 **2094 ms**, p99/max **2124 ms**. These are same-client round-trip/arrival measurements, not one-way latency. Sender elapsed was 130 seconds; listener elapsed was 147.325 seconds including its initial wait, so subtracting these totals does not measure wire delay. One of 60 planned opportunities was unattempted at the local window boundary; it is not a lost packet. Listener receipt/ACK bitmaps show sequences 1–59 followed by the absent sequence 60. Owner bitmap portions are obscured, so the cross-client result is count-reconciled with that transcription limit retained. No numeric RTT acceptance threshold has been agreed, and this latency sample does not authorize live racing.

**Second window completed:** [AKT723 evidence](evidence/2026-10-21-akt723-network-window.md) records the reverse roles, owner A listening and friend B sending, at **2 DATA/s, 128-byte DATA, 16-byte ACK, 120 seconds**. All 240 DATA calls were accepted and received uniquely, and all 240 ACK calls were accepted and matched. Both reports show zero failed/unknown sends, throttles, errors, rejects, duplicates, reported DATA reorder, timeouts, late/outstanding ACKs and missed slots. B's RTT (240 samples) was p50 **701 ms**, p95 **771 ms**, p99 **913 ms**, max **1012 ms**; A's arrival gaps (239 samples) were **500/551/667/max767 ms**. B elapsed 130 seconds and A 134.788 seconds include local waiting/drain. Exact builds and UTC time remain unknown; partially obscured maps are not transcribed as complete. The owner reports different zones, no group and US beta servers; these are **user-reported context**, not verified causes of RTT. This combined direction/rate/size scenario supports its observed budget without isolating the cause of any difference from AKT722.

Forever peers use their full first name and surname, without a realm suffix. `Probe.canonicalName` accepts at most 96 raw bytes before normalization, rejects controls/DEL/pipe markup, and trims/collapses ASCII spaces only. Matching folds ASCII letters and compares the entire canonical native event sender; non-ASCII spelling, punctuation, hyphens and surnames remain exact. No inferred realm or first-name fallback is used.

Both peers explicitly arm a fresh session. Rates0.5/1/2/4 DATA/s, exact16/64/128/220 DATA bytes, one 16-byte ACK per unique valid DATA and hard duration/sequence/event/burst caps bound traffic. Failed/unknown/throttled API results stop immediately; no retries/automatic escalation. Five-second ACK deadlines and ten-second drains are anchored to logical deadlines, including after hitches. Successful sends and a listener-reload ACK deadline are now observed; failed/unknown/throttled API sends remain untested in the client. Payload/prefix bytes, enqueue outcomes, receipts/timeouts and same-clock RTT/gaps remain separate evidence.

**Reload/fresh-session recovery observed:** [AKT724/AKT725 evidence](evidence/2026-10-21-akt724-akt725-recovery.md) records friend B reloading while owner A sent `AKT724` at 2 DATA/s, 128 bytes, 20 configured seconds. A stopped at `ack_deadline`, elapsed **26.522 seconds**, with 33 accepted sends, 22 matched ACKs and 11 deadline timeouts/outstanding ACKs; reported missed slots were zero. Seven further planned opportunities were not attempted after abort, not lost packets. B's post-reload report showed **Idle: no experiment run**; its unsaved pre-reload counters are unavailable, not zero. The actual reload instant is unknown; the procedure's five-second target is not measured evidence. Fresh explicit `AKT725`, same roles/rate/size and 10 configured seconds, completed normally with **19 accepted DATA / 19 unique receipts / 19 accepted ACKs / 19 matched ACKs**, zero failure counters, and one locally unattempted opportunity. A RTT n19 was **700/738/738/max738 ms**; B gaps n18 were **491/660/660/max660 ms**. Reports only establish counts, not exact sequence IDs. Exact build/interface/location/test UTC and recovery seconds remain unknown. This is addon reload and explicit rearming, not a socket disconnect/full logout.

AKT723's nominal schedule is four DATA+ACK API calls/s across the pair: 288 payload bytes/s plus 28 prefix bytes/s, **316 bytes/s before unmeasured overhead**. Under [ADR 0013](adr/0013-two-player-experiment-scope.md), use four aggregate calls/s and 316 payload-plus-prefix bytes/s as separate ceilings for the bounded two-peer experiment, not measured maxima. Simultaneous bidirectional traffic and actual race responsiveness remain candidate checks. Defer further manual probes and the exhaustive size/rate matrix now. PARTY and 4/8 participants are later expansion gates, not prerequisites to building the bounded two-person candidate. No public channel, unsolicited targets or per-frame replication; logged payloads may be recorded or exposed by the client/server and are not promised to be hidden. Missing ACK alone is not packet loss; zero occurrence in a completed window does not guarantee ordering/reliability.

**GO for the bounded experimental control unit; full M2/production gates remain open:** the two budget samples and reload/fresh-session recovery support implementation under ADR 0013. This slice adds only pure version-2 `RaceProtocol` encode/decode with separate prefix `AZKART2`: no API calls, transport wiring or implemented handshake. The next concrete task is a pure `PeerSession` invite/join/ready/start state machine with duplicate and timeout tests. Replication model, authority and clocks remain proposed until candidate implementation review. Approximately 700 ms RTT is material and has no accepted numeric pass threshold; later real racing needs direct handling/correction feedback and agreement on starts/collisions/finishes. Full socket-disconnect recovery, scale, production and release acceptance remain open. Under ADR0010, inadequate transport still requires owner review rather than automatic ghost substitution.

## F5: reload and minimal persistence

The current addon only initializes a minimal schema table; there are no settings, personal-best or ghost records to validate. Follow the checklist's isolated `_m0Probe` sentinel test to distinguish real SavedVariables persistence from simply recreating `schemaVersion=1` on load. Check `/reload`, logout/login and full exit/restart. Do not replace the database or edit other addons' saves. Remove the sentinel after the experiment.

**M0 gate:** clean reload/login, inactive controls after load, and a sentinel value that survives the tested save boundaries. Schema migrations, corrupt-save recovery, bounded ghosts and personal-best persistence remain later work and must not be marked passed by this smoke test.

## Evidence ledger

| ID | Environment | Experiment | Actual outcome | Status |
|---|---|---|---|---|
| F0-local | Windows files, 2026-10-18 initial scan | Executable/flavor/process inspection | `WowB.exe` 1.60.1.70450; `wow_classic_beta`; no running `Wow*` process at that initial scan | HISTORICAL OFFLINE OBSERVATION |
| F0-runtime | Installed client, 2026-10-18 | Build/interface/TOC/API readbacks | `1.60.1`, build `70450`, interface `16001`, project `18`, TOC `Camelot`; enabled/loaded; core and ChatInfo function presence observed; two application-focus APIs absent | IDENTITY/AVAILABILITY OBSERVED |
| F1 | Installed client, 2026-10-18 | One-kart rendering/timing/object counts | Basic oval/kart and advancing ticks visible; short 6/99/3 UI-count sample; sustained driving, timed runs/scaling/stress not run | PARTIAL; GATE PENDING |
| F1-repeat | Installed client, 2026-10-19 | Two human drives and stopped readbacks | 58.2120/62.6020 active seconds, 3492/3756 ticks, no drops/hitches, counts 6/99/3; matching stopped HUD/frozen readbacks; external durations unreported | TWO SAMPLES OBSERVED; FULL GATE PENDING |
| F1-profile | Installed client 70450, 2026-10-19 | Bounded stationary elapsed-phase probe | 600 valid/0 invalid samples; total average/max 0.0264/0.2111 ms including instrumentation; stopped retention/off observed; counts 6/99/3 | SCOPED LIVE SAMPLE OBSERVED; FULL PERFORMANCE GATE PENDING |
| F1-renderer | Installed client 70450, 2026-10-19 | Grass/layer isolation and source startup | Earlier failures preserved; explicit grass priority plus 96-band snapping installed with ten hash matches; normal reload showed full road without apparent seams, verified band/grass settings and counts 6/99/3 | SCOPED STARTUP FIX OBSERVED; SCALE/STRESS/FULL M0 PENDING |
| F1-Mirage-static | Owner-supplied screenshot, 2026-10-20; no fresh build readback | Earlier opaque Mirage background in whole-map view | Salt-flat texture and north-up route visible, right-hand straight and lower starting kart present; tiny kart and side margins motivated a closer camera | EARLIER WHOLE-MAP LOAD/ORIENTATION OBSERVED; SEPARATE CLOSER-CAMERA RESULT BELOW |
| F1-Mirage-camera-static | Installed client 70450, 2026-10-20 01:30–01:32 CEST | Reload, normal Oval view, stopped Mirage selection and Print Probe | Close UV crop filled 800×480 without sidebars; larger kart, Start alignment and partial West-strip clipping observed; Camelot/interface 16001, 9/111/13 and zero drive ticks | STATIC CROP/MARKERS OBSERVED; MOTION/EDGES/HANDLING/ALPHA/PERFORMANCE NOT RUN |
| F2 | Installed client, 2026-10-18 | Historical focus/release/combat matrix | Start, Escape/Close/Enter/Stop/Alt-Tab, map-key, canvas click, hide/show and inactive reload observed under the earlier all-click/unknown-key stop policy; owner confirmed real combat closure/message/working WoW controls. Changed incidental-input/Stop flow NOT RUN. Simultaneous aliases SKIPPED by owner; unrun lifecycle/repeat cases remain distinct | HISTORICAL CORE SMOKE OBSERVED; CURRENT FLOW/FULL GATE PENDING |
| F2-idle-combat | Installed client/source, 2026-10-19 | Combat onset after drive stopped | Window stayed visible during unplanned combat/death; inactive-event source gap reproduced/fixed offline, installed and later loaded | FAILURE OBSERVED; LIVE COMBAT FIX CHECK NOT RUN |
| F3 | Offline runtime | Determinism/hitch tests | See executed command evidence in `PROGRESS.md` | OFFLINE ONLY |
| F4 | Two actual clients | Transport windows and recovery | No traffic generated; no measurements | PENDING |
| F5 | Installed client | Reload/restart/sentinel persistence | Clean inactive reload observed in section 2; no persistence sentinel/logout/full restart experiment run | PENDING PERSISTENCE |

When recording results include exact command output, build, date, conditions and evidence paths. Screenshots and personal logs belong in local artifacts unless explicitly approved for publication. On failure, record the narrow failing case and any resulting ADR before claiming a workaround.

## F4 implementation checkpoint — native session bridge, 2026-10-21

SessionTransport now wires the pure AZKART2 controller to the same source-verified logged route, with exclusive Core-frame lease/in-flight marker, scoped full-peer identity, local persistent call/byte gate, fixed-result handling and lifecycle cleanup. [Menu actions](SESSION_MENU_API.md) expose copied state; they do not start a live race. Focused mocked native checks are recorded in PROGRESS. Actual AZKART2 registration/delivery, both-client control flow, race-clock agreement/authority/feel and full socket recovery remain **NOT RUN**. This adds no measured traffic result or completed M2 gate and requests no standalone manual probe/download at this checkpoint.

## F4 implementation checkpoint — bounded start clock, 2026-10-21

The opt-in [start-clock candidate](START_CLOCK.md) shares the existing native budget/lease, estimates an offset interval from three paced four-timestamp samples, and gates one actual Physics/Race initialization at future GO. Focused synthetic and mocked native checks passed as recorded in PROGRESS. This adds no measured transport or synchronization result. Clock drift, native AZKCLK1 delivery, launch skew and last-ACK/cancel behavior under actual loss remain NOT RUN. Full race replication, correction/finish agreement and socket recovery remain open. No client update, new download or manual test is needed for this source checkpoint.

## F4 first live race and grid/display follow-up — 2026-10-23

[Owner evidence](evidence/2026-10-23-first-live-race.md) shows two local three-lap
finishes (36.42/35.42 seconds) and reports peer squares, missing countdown and
lag/clipping. No packet statistics, native timing/skew or agreed result follows.
The revised candidate exchanges kart IDs before Ready, stages both karts,
reserves a full three-second countdown, and sends monotonic sampleMS in40-byte
AZKRUN2 snapshots. Rate remains2Hz:47payload+prefixB each,94B/s per peer,188pair;
all four prefixes still share persistent0.5s/2calls/158B local ceilings. AZKGRD1
startup packets are12+7bytes, paced/retried within that same gate. There is no
rate increase or new transport gate result. Read-only forecasts cap at500ms
and stop at map walls/solids; their sample age uses uncertain mapped epochs,
not measured one-way latency. Native revised checks remain NOT RUN. Follow
[one short race procedure](MULTIPLAYER_PLAYTEST.md), not another net probe.

## Score channel capability checkpoint — 2026-10-24

See [SCORE_CHANNEL](SCORE_CHANNEL.md) for primary source references, exact
native results, limits and the single-command two-client procedure. Client
1.60.1/build70532/interface16001 on the owner's private AnoCore server joined
channel6 and returned `Success=0` for one logged CHANNEL send. Prefix
registration returned0; matching logged events remained0. Cleanup left the
channel (lookup0). **Receiving/global publication remain unverified**; this is
not public Forever server evidence or a packet-loss measurement. The new
source probe passed focused offline Lua5.1 checks but is not installed/native-run.
