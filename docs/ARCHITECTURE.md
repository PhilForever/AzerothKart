# Technical architecture

Alterac Valley uses an open Circuit sprint with one ordered run and eight
gates. Its separate ice query selects Physics16; momentum is stored in
slipAngle with opt-in scalar recovery state. Every passable ice cell supports
normal drift charge/release, regardless of its road/snow underlay. Four scenery bands render via
three extra pooled textures. Live packets stay flat AZKRUN2; score sharing
now has14 contexts/15 digest slots within the existing byte limit.
[Implemented contract](API_CONTRACTS.md), [review](reviews/2026-10-29-alterac.md).

Arathi geometry3 uses an opt-in four-unit packed kart-centre passability
mask derived from surveyed water/cliffs and authored fence openings. Circuit
sweeps its cells and classifies admitted off-road ground as grass; Physics14
boost handling is unchanged. Legacy courses retain the existing solver.
Natural-boundary alignment and new shortcuts need native playtesting.

2026-10-27 opt-in foundation: [LayeredTrack](LAYERED_TRACKS.md) composes the
existing Dungeon solver per floor, with authored ramp portals and scalar
transition coordinates. Physics stores level only on layered tracks; pads use
resolved own-floor entry. Flat state/handling/score version12 remains exact,
feature tracks use13. Layered telemetry carries explicit floors at40bytes,
not inferred elevation. Reviewed Warsong is registered as the twelfth course,
with pooled roof sorting/fades and a Warsong-only arrow. ScoreSync uses bounded
AZKSCR2/schema2 with exact mixed12/13contexts; old saved boards stay intact.

All-course multiplayer,2026-10-27: actual geometry supplies the round's target
through native invite/start/live admission: circuits3, Scarlet sprints1. All13
production courses retain one two-peer state machine and persistent budget.
Remote presentation reconciles x/y revisions from old to new forecast on copied
time, using scalar decay and collision sweeps; only blocked geometry recovery
expires after600ms. No simulation, transport-rate or render-pool growth. See
[implemented contract](API_CONTRACTS.md); native smoothness/sprint checks pending.

Reviewed visual integration,2026-10-26: estimated HUD placing is presentation
only; final MP rows use retained LiveRace.results with pending/tied semantics.
Score celebrations consume detached exact finish identity/placement rather
than scanning shared rows. Gryphon poses read simulation/copied observations
without modifying them; stale/terminal peers rest. See [contracts](API_CONTRACTS.md)
and the [review/budgets](reviews/2026-10-26-claude-visual-integration.md).

Postrace extension,2026-10-26: a bounded retained two-peer room owns the existing
Core lease and copied unverified result rows. Same-player rematches reuse the
existing control/grid/clock flow with a fresh session; Ready/Start remain
explicit. Menu calls agreed commands and cannot start solo from multiplayer
results. [Contract, timing bounds and native check](MULTIPLAYER_POSTRACE.md).

Current map boundary (2026-10-26): [production catalogue and capacity](PRODUCTION_MAPS.md). Courses exposes eleven finished maps, with Mirage geometry/scenery as the guarded default. Test Oval is a developer fixture only; production does not allocate its road/obstacle textures. The seven lap circuits enter the existing two-peer transport; the four Scarlet sprints remain solo. Eight-player transport/grouping and shared-room design remain open. Round obstacles use swept-circle contact with tangential slide; score sync retains the native byte ceiling with eleven active contexts and a required zero retired-O digest.

Automatic community scores are now wired in source through ScoreDiscovery,
pure ScoreSync and native ScoreSharing. Personal saves remain independent;
copied community views and once-latched local notices feed the existing menu.
The score receiver is one fixed frame, with sends yielding to the existing
Core lease/budget. Native discovery/latency/scale remain pending;
[implementation and limits](AUTOMATIC_SCORES.md) supersede earlier unwired notes.

Current handling, 2026-10-25: Physics12 owns three private balanced/heavy/agile
profiles. A selected kart-ID string is latched at successful solo Start or
captured in the RaceStart bundle from RaceGrid, then held privately by LiveRace.
Each step receives that ID; presentation gets copied handling descriptions.
The15-field vehicle state and live wire format are unchanged. All karts retain
one shared player-based leaderboard; see [ADR 0019](adr/0019-balanced-kart-handling.md).

Current leaderboard direction, 2026-10-25: automatic addon-only community
sharing under [ADR 0018](adr/0018-automatic-community-scores.md). Separate pure
merge/rank rules from local capture, the future community cache/notification
controller and native transport. Native discovery/delivery is still open;
the Python store below is retained but deferred. UI integrations must receive
copied views and explicit one-shot local-finish notices, not trigger celebration
from a replayed network record or a board redraw.

Central leaderboard direction (2026-10-24): a separate transactional SQLite
submit/query store under `services/leaderboard/` consumes the existing record
contract and a generated compatible-board catalogue. It is server-side only;
no native HTTP/RPC endpoint or transport bridge has been established. Identity
must be supplied by a trusted adapter. The addon does not import this Python
code, watch files, upload results or query a web service. [Boundary](https://github.com/PhilForever/AzerothKart/blob/e4a464225a559d2b27b2563c0482adb64176896d/services/leaderboard/README.md) (the component left `main` on 2026-12-20; the link is its last version),
[ADR0017](adr/0017-central-score-store.md). UI/physics/local capture stay separate.

Current additive solo-record boundary (2026-10-23): pure `Highscores` stores
bounded compatible personal bests; native `SoloRecords` supplies guarded full
Forever names/server timestamps and owns its versioned SavedVariables child.
`UI.Start` creates a run token, solo terminal OnUpdate submits once before
Stop/result cleanup. Rendering only consumes copied score views/status. No
physics/race/geometry/transport behavior is changed, and no score messages are
sent. New totals/Highscores do not implement global publication; see
[HIGHSCORES](HIGHSCORES.md) and [ADR0016](adr/0016-solo-records-and-global-score-gate.md).

For implemented signatures, state fields and the Codex/Claude boundary, use [API_CONTRACTS.md](API_CONTRACTS.md) and `AGENTS.md` ([kept outside the repository](DEVELOPMENT.md#agent-instruction-files) since 2026-12-20). The system diagram includes future components; it is not evidence of a separate Renderer/GameSession or production authority API. Current `codex/multiplayer-grid` retains the integrated solo/menu/city work, including Stormwind full-speed/exposed-wall boundaries, Ironforge's per-segment narrows/rough shoulders and pooled guarded background selection. The new grid/profile and peer-display work does not change global Physics or authoritative track geometry. Test Oval solids and Mirage/Claude artwork remain independent; only Test Oval and Mirage are currently supported by the two-peer experiment.

**Multiplayer checkpoint, 2026-10-23:** [LiveRace/LiveProtocol](LIVE_RACE.md) own one coordinated tick-zero bundle and fixed-step local driving with copied observational remote poses. The owner completed an actual two-client drive on `c581a52`, reporting GO without countdown, square peers and lag/clipping. This revision adds RaceGrid profile agreement, a visible shared start and selected peer sprites, plus time-aware bounded display forecasts. These new changes are **NOT RUN in Forever**. That earlier drive is not evidence of production capacity, inter-kart collision, agreed placements or a winner. [ADR 0013](adr/0013-two-player-experiment-scope.md) retains the bounded experiment scope.

## System boundaries

```
User input (WoW UI events)
        |
        v
 InputAdapter -> InputSample (five booleans per fixed tick)
        |                         |
        v                         v
 UIController/Scene        Pure Simulation (Physics/Track/Race/Items/PRNG)
        |                         |
        +<------ Immutable-ish render state / events
        |
 Renderer (pooled Texture/FontString objects, HUD and audio)

Optional multiplayer (behind measured gate):
 TransportAdapter -> ProtocolCodec -> Session/RaceAuthority -> state ingest
                               -> replay/anti-corruption checks
SavedVariables -> Schema/Migrations -> settings/personal-bests/ghosts
```

## Layering
- `Simulation`: math data only; pure-ish tick(state, input, track, parameters) -> new state/events. No game globals.
- `Track`: analytical/collision world, checkpoint gates, item/hazard spawn coordinates. Data-driven; explicit track version + checksum/hash for multiplayer and replays.
- `Race`: current pure fixed three-lap solo lifecycle (countdown/running/finished/stopped/interrupted) around Laps; other race modes remain future work.
- `Checkpoints`: pure local sequence progress over ordered directional Track gates.
- `Laps`: pure repeatable practice laps and integer tick timing around Checkpoints; no countdown, fixed race length or winner lifecycle.
- `PeerSession`: implemented pure two-peer invite/join/ready/start-proposal state, scoped identity/compatibility, paced control output and bounded retries/timeouts. Presentation consumes copied views; no live race or tick authority is supplied.
- `LiveRace`: pure bounded owner of one RaceStart bundle, actual fixed-step local race lifecycle and observational peer poses; no native/UI calls, trusted remote progress or shared winner.
- `LiveProtocol`: strict 40-byte version 2 pose codec on AZKRUN2, including state time since mapped GO; separate from control/clock/profile/probe prefixes. Both peers need the same version; no legacy fallback.
- `RaceGrid`: pure fixed cosmetic-profile agreement on AZKGRD1 and deterministic role-based grid slots; no native calls, frame owner, independent native sender, simulation clock or race authority.
- `GameSession`: future production game mode, participants, tick authority and reproducible event log; not an alias for PeerSession or the observational candidate.
- `Input`: front-end state sampling; clears stuck keys on focus loss/combat; keybind remapping requires API tests.
- `Renderer`: world-to-canvas transform; viewport/UI scale; textures from fixed pool; minimap optional.
- `Network`: transport rate budget, codec, protocol state machine, ACK/retry/recovery; not used by simulation tests.
- `Persistence`: schema v1 and migration; never serialize live per-frame state excessively.
- `Presentation`: pure local render-pose interpolation, uniform viewport/camera mapping, clipped rectangle projection, scalar HUD mapping and bounded cached observational peer forecasts. These values never feed simulation.
- `Circuit`, `CapitalCities`, `Courses` (integrated from `claude/capital-cup`): `Circuit.new` builds a pure street circuit (capsule road and walls, plazas, solid boxes) from generated `CapitalCities` data; `Courses` is the presentation-side catalog of cups and courses that `UI` and `Menu` read and that builds each course's pure track ([Stormwind sheet](art/tracks/stormwind.md), [contract](API_CONTRACTS.md#proposed-capital-cities-cup-city-circuits-and-the-course-catalog)). Physics uses a city circuit through the existing track interface.
- `Menu` (implemented and integrated on `codex/ui-backend-integration`): the front end's screens, navigation, race HUD, results dialog, settings and saved preferences, as client presentation over `UI`'s existing commands ([front-end sheet](art/ui/front-end.md)). It never writes run, race, physics, input or session state.
- `Diagnostics`: opt-in perf/FPS statistics, protocol rate metrics, error logs, feature gates.

## API interaction restrictions
Current WoW API calls live in `UI`, `Menu`, `Core`, the explicitly armed `TransportProbe` experiment and `SessionTransport` adapter. The experiment reuses IOU's client-tested logged WHISPER route (`SendAddonMessageLogged` / `CHAT_MSG_ADDON_LOGGED`) and complete Forever first-name/surname identities, with no realms or fallback; see [ADR 0012](adr/0012-forever-logged-transport.md). Pure modules, including `NetworkProbe`, `RaceProtocol`, `PeerSession`, `ClockProtocol`, `StartClock`, `RaceStart`, `RaceGrid`, `LiveProtocol` and `LiveRace`, do not call them. Production synchronization is still proposed; the standalone probe neither reads nor writes vehicle/race state. No math library calls UI setters. Do not call secure/protected APIs or rely on secret-value readback. No special treatment of combat information is needed.

## Simulation clock
- Fixed dt = 1/60s; `OnUpdate` adds elapsed; execute at most 5 catch-up iterations/frame, then bound accumulator and record dropped simulation time.
- The simulation input sample for each tick is derived from current key state, not collected as raw frames.
- Active rendering interpolates previous/current positions using `clock.accumulator / clock.dt` and shortest-arc heading. This introduces at most one fixed step of visual delay, including frames without a simulation step. Start/Create and Stop draw the exact current pose; inactive updates and reopening retain it. Do not mutate physics through UI animation.
- Stop on focus loss/reload. Combat ends the game, closes the window and records an interrupted result once (ADR 0006); no automatic resume. Race results will freeze actual current standings when that engine exists. Anti-cheat timestamps cannot rely solely on mutable system time.

## Control flow and presentation ownership

[UI_FLOW_OWNERSHIP](UI_FLOW_OWNERSHIP.md) assigns screens/navigation/copy/polish to Claude and transitions/capabilities/button command semantics/cleanup to Codex. PeerSession exposes copied state and explicit actions; UI never writes its internals or authoritative physics. Host and guest explicitly agree to Join and Ready. The host may propose START only when both are ready and its own readiness is acknowledged. The guest records the proposal and the host records its ACK. This is not atomic race start or clock agreement; no controller method calls Race/UI/Physics. SessionTransport now counts all candidate control/ACK/retry traffic, uses the existing Forever route and stops on lifecycle/refusal. An exclusive Core-frame lease/in-flight marker prevents simultaneous probing or inactive teardown of another owner; its copied menu view/action contract is in [SESSION_MENU_API](SESSION_MENU_API.md). The owner reported a first drive on the previous native candidate; this revision's grid/profile/telemetry changes still require client verification. The independent AZKART1 experiment is unchanged.

## Two-peer grid, countdown and observational display

The current live flow is explicit Host/Listen with a fixed cosmetic kart, Join, bounded RaceGrid agreement, Ready, host PrepareStart, clock negotiation, staged `GET READY`/`3/2/1`, then mapped GO. RaceGrid's 12-byte PROFILE/ACK messages exchange known kart IDs for the configured peer/session only. Ready and PrepareStart require profile agreement. Fixed roles place the two kart centres 18 units either side of the original spawn, 36 apart, with matching facing and validated finite road positions; the track definition remains unchanged. The copied grid view supplies local/peer poses and kart IDs, not authoritative states. Ten cosmetic choices still mean exactly two supported participants.

SessionTransport remains the sole native output/lease owner through every phase. Control, AZKGRD1 profiles, AZKCLK1 coordination and AZKRUN2 telemetry share the persistent 500 ms spacing, 2 calls/rolling second and 158 payload-plus-prefix bytes/rolling second limits. The separate standalone probe cannot run concurrently. Profile agreement is bounded to 3 PROFILE attempts with 2 s retries, a 10 s deadline, 64 decoded events, 8 events/s and 8 deferred messages. Peer-profile contradiction, native refusal and lifecycle/focus failures close/cancel instead of selecting a guessed profile. Message callbacks do not send, create frames or take over the update lease.

Live coordination opts into `countdownMS=3000`; backend-only legacy coordination defaults0. Clock negotiation must finish before the final three seconds. UI stages both selected sprites while waiting and retains held throttle, but performs no Physics, lap or checkpoint steps before GO. The actual backend bundle adopts the role's grid spawn at tick zero exactly once, without replaying the solo countdown. UI consumes copied cue/epoch views and must not take the one-shot ticket. Leaving/failing on the grid releases capture without inventing a race result. Offset uncertainty and final-ACK/CANCEL loss can still produce asymmetric arming/start; this design makes no atomic-start guarantee.

AZKRUN2 is a breaking experimental telemetry revision: exact 40-byte packets include `sampleMS`, the latest advanced sender-state time since its own mapped GO. There is no old-wire fallback. Copied LiveRace views expose elapsed time and `remote.sampleAgeMS=max(0,receiverElapsedMS-remote.sampleMS)` while retaining receive age/staleness. This estimates observation age including transit; clock-offset uncertainty prevents treating it as measured one-way latency. Existing sequence/tick/peer/session/progress bounds remain and sample stamps cannot regress. Positions/progress are observational and never correct the local kart or award checkpoints.

UI uses the existing opponent Texture for the agreed sheet/image and heading/pivot, with a guarded primitive fallback; files are loaded once per profile change rather than each render. The local follow camera is unchanged. Off-screen peer direction/distance text explains missing markers; these estimates do not establish who is ahead. Presentation builds at most 31 cached 60 Hz points once per observation and samples them using state age, removing the previous extra snapshot-interval buffer. Its 500 ms forecast caps absolute speed 260 units/s and yaw 2.6 radians/s, uses measured travel direction where valid and stops on geometry contact/clamp. Road-only fallback rejects outside endpoints; existing geometry guarantees still apply. Non-running or malformed observations freeze or hide safely. Sampling allocates no pose tables and never steps local simulation. Unknown braking/steering, stale data and clock error can cause corrections at the next packet; this is bounded display estimation, not verified remote physics.

The explicit UI pool remains 79 frames/166 textures/81 font strings, not a native memory/FPS measurement. Current forecasts, peer-art loading, grid input/cleanup, full countdown visibility and two-client feel require actual-client verification (**NOT RUN for this revision**). Contact physics and agreed results remain absent; local finishes continue to be labelled unverified. These constraints preserve the measured gate instead of claiming that code or mocked peers establish production multiplayer.

## Multiplayer architecture decision gates
- First local solo gameplay, then `NetworkProbe`, then synchronous lobby/ready/countdown without live karts.
- If capacity acceptable: host-authoritative room/session with locally predicted self kart and other-kart interpolation, measured bounded update cadence and snapshots; no naïve per-frame replication. Host may cheat or leave; communicate limitations.
- If the live candidate is inadequate: stop for owner review under ADR 0010; asynchronous ghosts do not fulfill the current multiplayer release target.
- No eventual-consistency conflict should invent a race winner; if result cannot be verified, label "unverified".

## Visual performance budget
- Pool all kart/player sprite objects and HUD elements. No `CreateFrame`/`CreateTexture` per physics tick. No chat prints during motion.
- Data tables per tick are bounded and reused if Lua GC spikes; profile first, optimize second.
- For the first production track, prefer one precomposed background and optional foreground, plus pooled sprites for vehicles, interactive props and VFX. Follow accepted ADR 0009 and per-file provenance/permission records for Warcraft III sources.

The Mirage renderer uses one original precomposed `Assets/Tracks/SaltFlats/Background.tga`, keeping collision/surfaces/gates/spawns in independent deterministic Track data. A stopped-state Track button selects Test Oval or Mirage; Test Oval remains the default after reload. Selection loads the background through a guarded file-texture call before committing a map change. Failure leaves the previous track, run/result and timing sample intact. A successful change resets those local samples; the loaded texture is reused on later selections and Starts. The original 96 oval Texture regions remain pooled and are hidden on Mirage. No tick creates an object or loads a texture.

Mirage uses a north-up follow camera at uniform scale 1.5 across the existing 800×480 canvas. Camera focus is the interpolated kart pose plus 60 world units along its heading, clamped so the view stays within the 1024-square world. A cropped UV rectangle samples the single background; world Y is inverted once for texture UVs. Kart, gates and perimeter strips share the camera's position and dimension transform, and gate/wall rectangles are manually clipped to the canvas using the existing pooled regions. Stop renders the exact terminal pose and camera. Test Oval retains its fixed overview. The camera changes presentation only; no physics or checkpoint coordinate is transformed before simulation.

Optional foreground/preview layers and further vehicle sprites are future work. The first, the original [Goblin Drag Car](art/karts/goblin-drag-car.md) (retired 2026-10-23 for the [Goblin Pod Racer](art/karts/goblin-pod-racer.md), a sheet), reused the single kart Texture and fell back to the primitive if loading failed. Since 2026-10-23 an optional [outline](art/karts/outlines.md) Texture is drawn over the player's kart with the kart's frame, quad and position. The Goblin Mortar Trike's directional sheet is now the default. The reviewed integration adds a stopped-only Kart button cycles [six karts](art/karts/roster.md) through that Texture with the same guarded load, and loaded art is no longer tinted per phase. Editable PNG/source art stays outside runtime. Strict overhead north-facing sprites can rotate; angled three-quarter artwork requires directional frames. Aircraft initially share ground collision with cosmetic hover and separate shadows. The owner's screenshot establishes the earlier whole-map background load/orientation; a separate stopped build-70450 check confirmed the close UV crop, larger kart and Start/West strip alignment/clipping with counts 9/111/13. Camera motion/edges, transparent sprite alpha and new rotation/pivot checks are **NOT RUN**. No rendering-performance claim follows from offline integration. See [ASSETS.md](ASSETS.md), [the map brief](art/MIRAGE_RACEWAY.md) and [ADR 0008](adr/0008-mirage-raceway-art-direction.md).

## Public module APIs (implemented unless marked future)
- `Physics.new(track)` -> state
- `Physics.step(state, heldInputs, dt, track)` -> new state only; contact feedback is in `impacts` and `surface`, with no separate flags/event return
- Current `Track.isDrivable(x, y)` -> boolean; `Track.crossesGate(previous, current, gate)` -> boolean
- Current `MirageRaceway.new(crossesGate)` -> independent Mirage track instance; `Presentation.fitViewport` -> overview, `.cameraViewport` -> bounded close view, `.follow` -> updates its reusable offsets from an injected pose, `.project`/`.unproject` -> uniform world/canvas mapping, `.texCoords` -> background UV crop, `.clipRect` -> visible projected rectangle or nil
- Current `Checkpoints.new(track, tick)` -> progress; `Checkpoints.step(progress, previous, current, track)` -> progress
- Current `Laps.new(track, Checkpoints, tick)` -> laps; `Laps.step(laps, previous, current, track, Checkpoints)` -> laps
- Current `Race.new(track, Checkpoints, Laps, tick)` -> race; `Race.step(race, previous, current, track, Checkpoints, Laps)` -> race; `Race.stop(race, reason, interrupted)` -> race
- Implemented experiment only: `NetworkProbe.encode/decode` uses a compact bounded DATA/ACK envelope; `RaceProtocol.encode/decode` implements the separate version-2 control envelope. Pure `PeerSession` supplies control-session policy; SessionTransport supplies paced native output/copied menu actions. `RaceGrid` adds fixed cosmetic agreement/grid positions, while `LiveProtocol`/`LiveRace` supply bounded observational peer poses and local driving; production replication authority remains future work.
- Future: `Transport.send(session,msg,target)` with queue budget; measurements/architecture remain gated
- Future: `Replay.record(inputs,seed,trackHash)` and `Replay.play(...)`; no gameplay replay API exists

## Source map

An interrupted M0 drive keeps its terminal reason through repeated Close/toggle/hide/reopen. Rejected Start attempts show their refusal alongside the retained interruption note; they do not replace the result, state or timing sample. A successful fresh Start clears the note/result. This implements ADR 0006 using the existing UI objects, with offline regression coverage; the extended client sequence remains pending.

Combat-start events also hide a shown inactive window, including a completed sample or retained result. This path preserves the stopped clock/state/HUD/reason and emits no new interrupted-drive announcement. It handles events before the active-capture guard, safely ignoring combat before UI creation. Inactive `UI.OnUpdate` leaves simulation idle, allowing deliberate combat-time reopen for note/Start-refusal inspection; combat ending never reopens or resumes the drive. This follow-up is tested offline, installed and loaded; actual combat verification remains deferred after the Oct19 stopped-window finding.

Current local M1: `Track.lua` (analytical road, surfaces, wall constraints and directional gates), `MirageRaceway.lua` (pure independent production-map blockout factory), `Physics.lua` (version8 wall-slide/parking tuning with swept Oval solids and retained high-speed drift/boost/grass response), `Input.lua` (physical held keys including Space, reused semantic samples), `Loop.lua` (fixed-step clock, cumulative elapsed and drop counters), `Performance.lua` (bounded scalar aggregates of injected timestamps), `Presentation.lua` (pure interpolation and meter mapping), `Checkpoints.lua` (pure ordered local gate progress), `Laps.lua` (pure repeated circuits and tick timing), `Race.lua` (pure fixed-length solo outcome), `UI.lua` (client adapter/presentation and stopped-state map selection), `Core.lua` (bootstrap/events/minimal schema marker). Both TOCs retain that sequence with pure `RaceProtocol`, pure `PeerSession`, pure `ClockProtocol`/`StartClock`/`RaceStart`, pure `NetworkProbe`, guarded `TransportProbe` and guarded `SessionTransport` inserted between UI and Core. The integrated `Menu.lua` front end loads directly after `UI.lua`, with Circuit/CapitalCities/Courses after MirageRaceway, for twenty-seven modules in both TOCs, including LiveProtocol/LiveRace and RaceGrid; `UI.Create` builds it under `pcall` and keeps the basic bar if it fails. Menu remembers successful explicit track/kart choices even when their IDs are already current. An explicit track choice supersedes deferred restoration; an untouched failed restore keeps its saved ID, and newer preference versions are never overwritten. Codex approved first-open restoration through the existing stopped/out-of-combat selector, without changing UI's guarded transactions. The added regressions also preserve stopped run/timing/input references for same-ID choices. The experimental multiplayer bridge is implemented as described above; production authority and agreed results remain absent. The adapter reuses Core's bootstrap frame, leaves startup unsubscribed/inactive and installs its bounded update/event work only on explicit arm. It does not change the explicit UI pool or driving callbacks. `UI.SelectTrack` accepts the six available production Courses entries while stopped and uses that track consistently for physics, race progress and rendering. Pure modules optionally register into the explicit addon namespace passed by WoW and return their module for offline imports; they do not access `_G` or game APIs. Core alone exports `_G.AzerothKart` for manual diagnostics. M0/M1/M3 acceptance remains open; [ADR 0007](adr/0007-build-first-development.md) allows local mechanics development while long manual checks are deferred.

`MirageRaceway.new(crossesGate)` injects the finite directional crossing predicate rather than reading the addon namespace. Version 1 defines a 1024×1024 world, a closed 16-vertex centerline with road radius 56 (112 wide), an 18-unit perimeter inset, north-facing spawn (700,360) and North/West/South/Start gates. Its rough salt uses the existing grass mechanic; the current physics compatibility is v8, retaining high-speed drift tuning. `Presentation.fitViewport/project/unproject` retain aspect with one uniform scale and offsets. The authoring overview fits 1024×1024 into 800×480 at scale 0.46875 and offset (160,0); Mirage play instead uses the closer scale-1.5 follow camera described above. The developer layout generator reads the actual Lua factory and Presentation helpers through Lupa, writes JSON plus an unsmoothed round-stroke SVG, and inverts Y once for SVG display. The runtime background is a separate deterministic geometry-derived blockout, not a crop of that guide or the concept board. Offline integration does not establish client camera behavior, map handling or competitive route validation.

Checkpoint/lap progress is independent of physics compatibility version8. After each actual fixed physics step, UI passes previous/current simulation coordinates and the new tick to pure Race, which delegates through Laps to Checkpoints. Immutable checkpoint progress stores `nextGate`, `passed`, `complete` and `lastTick`; only the expected gate can award, at most once per consecutive bounded step. Strict directional finite-segment crossing avoids awards when departing from the gate line or crossing backwards. Duplicate, stale, out-of-order or gapped tick reports return the same progress unchanged, with no automatic gap recovery. Only consecutive samples with nonfinite positions or movement over five units consume their tick without an award, allowing a following valid consecutive step to recover. This is local consistency, not a security guarantee or competitive route validation.

Laps stores `checkpoints`, `completedLaps`, `lapStartTick`, `currentLapTicks`, `lastLapTicks`, `bestLapTicks`, `bestLapNumber`, `lastTick` and `lastFinishTick`. In the UI run, the first lap begins at GO, including acceleration after release from the grid. Each fourth award completes exactly one lap, records its integer tick duration and rearms North at the same finish tick; the next lap starts at zero with no counted tick lost. Consecutive invalid movements advance time but not gates; rejected duplicate/older/gapped reports change neither. `bestLapTicks` and `bestLapNumber` begin nil and change only on a completed lap with a strictly smaller integer duration; ties keep the earliest lap, and incomplete laps never compete. New Laps state, including the GO reset, clears this in-memory best. Standalone Laps remains repeatable without a fixed limit. Display multiplies tick counts by the fixed step; elapsed seconds exclude dropped simulation time and stopped periods.

Race injects Checkpoints and Laps explicitly and stores status, lap progress, a three-lap target, countdown progress, start/last/finish ticks, total elapsed ticks and reason. The third accepted lap sets `finished` and its finish tick once. `Race.stop` records an actual partial stopped/interrupted result during countdown or running; every later step or stop returns the identical terminal object. The current-run best is retained in terminal/reopened results, including rejected Start attempts; only a successful fresh Start/Restart resets it. Race itself has no persistence or remote classification. The independent SoloRecords/Highscores boundary saves eligible solo totals across runs; ghosts remain deferred.

A new run counts down 180 fixed 60 Hz ticks: 3 at remaining 180–121, 2 at 120–61 and 1 at 60–1. UI samples actual held keys but supplies neutral physics input, retaining the spawn pose through the GO step at tick 180. GO resets the Race/Laps origin to that tick; the first held driving input applies at tick 181. Race/lap time excludes countdown, dropped time and stopped time; unified physics/loop/probe ticks include countdown. The pooled center `countdownCue` shows GO for racing ticks 0–59, hides at 60 and writes only on phase changes outside the quarter-second HUD throttle. Dropped hitch time extends countdown wall time without skipping fixed steps. Cancelling countdown retains zero race elapsed time; a successful Restart always begins a fresh 180-tick countdown.

UI reuses the start marker and three other gate textures, with cached next/passed colors. `UI.laps` aliases `UI.race.laps`, and `UI.checkpoints` aliases its checkpoint progress. The lap HUD shows completed count, current/last lap times and `Best: --` or `Best: %.2fs (lap %d)`; running status and the result summary identify the three-lap target. A preallocated summary panel and Restart button add two frames and three font strings; the countdown adds one more pooled font string. The Track button and one pooled Mirage background bring explicit allocations to nine frames, 113 textures and thirteen font strings in the unchanged 856×762 window. Claude's [drift and boost effects](art/effects/drift-boost.md) add38 pooled textures; the preceding roster/results source included the stopped-only Kart button and Codex's Close results button: 11 frames, 151 textures and 13 font strings. The integrated Menu expands the preallocated pool to **71 frames, 165 textures and 80 font strings** in the same window, with a 460×312 results panel; these are offline counts, and this combined client check is **NOT RUN**. Its shown kart/garage turntable uses a separate visual update callback without advancing simulation. Finished results show total and last-lap time; stopped/interrupted results show actual partial progress. Both summaries add a third line with the best completed lap of this run. Before Menu integration, the summary grew from 380×170 to 380×190 without new objects or APIs; the integrated front end adds its reviewed results navigation and lap list. Normal reopen retains the summary; a successful deliberate Start, Restart or map change resets it. The finish callback ends the fixed-step loop before another physics step, then UI releases capture, shows the exact final pose and freezes the clock. Combat closes the window and records its note once; later events preserve an already terminal outcome. Client circuit driving, countdown and summary appearance are NOT RUN.

Physics stores normalized `steering` alongside the other fourteen state fields, including the v6 correction counter `driftGraceTicks`. It approaches a held turn at 8 units/s and centers at 16 units/s, resolving reversal through center before building the opposite sign; both raw turn directions force immediate zero. New drift entry requires the progressive steering sign to agree with exactly one raw turn direction. Existing held drift pauses charge through up to twelve correction ticks; matching steering resumes it in either direction, while the thirteenth invalid tick clears charge. Brake, low speed, rough ground and wall contact cancel immediately. Wall contact resets steering; grass retains it. This adds no UI setting, object, input-capture behavior or client API dependency. Exact tuning and pending direct-play validation are recorded in [PHYSICS.md](PHYSICS.md).

`Presentation.pose(previous, current, alpha)` returns scalar x, y and heading, interpolating through the shortest heading arc without mutating either state or allocating a pose table. UI retains the actual state immediately before each fixed step, then renders between that and the latest state after catch-up. Input sampling, collision, drift, boosts, surface feedback and timing use actual simulation state; no interpolated coordinate becomes simulation input. Stop redraws the exact current pose without changing the frozen clock remainder. The renderer uses existing pooled objects and does not add per-frame chat.

Space samples a held drift intent. Physics alone owns charge, correction grace, signed slip, boost ticks and current surface; drift yaw is 0.75 of ordinary yaw and charge tiers take 30/60 valid ticks. A valid Space release can spend a retained tier during correction grace. Rendering does not award boosts or resolve collisions. `Track.isDrivable` retains the road mask, while `surfaceAt` permits island/exterior grass within an 18-unit perimeter inset and `constrainPosition` preserves tangent motion by clamping each axis. Grass gradually reduces excess speed and clears drift/boost/slip; wall contact scrubs speed once per step. Test Oval v2 adds two explicit solid rectangles and an optional `resolveMovement` sweep with conservative 18-unit clearance, bounded overlap recovery and sliding. Physics prefers this helper; Mirage retains its original constraint path with no obstacles. Two pooled ARTWORK markers display only the Oval physical rectangles. No collision event stream or new Physics field is added. Pure test tracks without those optional helpers retain the predicate fallback.

The fourth pooled font string (`driftHud`) names Road/Grass/Wall (Rough salt replaces Grass on Mirage) and charge/tier/boost state at the existing quarter-second HUD cadence and immediately on Start/Stop. The primitive kart's colour changes only when its phase changes: orange normal, blue charging, gold tier 1, pink tier 2, cyan boost. Loaded kart art is no longer tinted (`claude/track-ui`, owner direction 2026-10-21); the drift and boost effects show the phase. Four pooled gray strips identify the perimeter. Stop freezes mechanics and prefixes retained feedback with `Last drive`; Start resets state. No tick creates UI objects or prints chat.

`Presentation.meter(state, Physics)` returns only a fill fraction and phase. Actual charge ticks determine readiness: 29 remains charging, 30 reaches Tier 1 at half fill and 60 reaches Tier 2 at full fill. A correction pause retains the fill and tier and has a text cue; it never adds charge. Boost uses remaining ticks divided by the common 48-tick (0.8-second) capacity; shorter boosts therefore occupy less of the same scale. Grass/wall or cancelled charge maps to idle. UI draws a 300×12 meter using four textures and three font strings created once. Markers switch from Tier 1/Tier 2 to 0.4s/0.8s during boost, with a named phase caption and the existing text HUD retained. Fill follows actual ticks on active updates, without pose interpolation; unchanged phase/fill values avoid redundant setters, and zero fill is hidden. Stop freezes the meter and Start empties it. Before checkpoints, this slice used an 856×706 window with 6/107/7 explicit allocations; current counts are stated above. The stopped current layout is observed; moving meter/camera and full client checks remain NOT RUN. Historical 6/103/4 interpolation, 6/99/4 drift and 6/99/3 M0 counts describe prior source.

The developer-only Test Oval renderer used the analytical Track radii directly: 64 gray outer-ellipse bands in BACKGROUND, then 32 grass island bands in BORDER, with gate strips in ARTWORK and kart in OVERLAY. Its road and obstacle regions are no longer allocated by the production UI. An explicit offline fixture catalogue retains those rendering regressions. Tests inspect actual mock texture geometry/layers against the unchanged oval road predicate. The raster approximation is documented in [TRACKS.md](TRACKS.md); it does not establish client performance.

Build 70450 exposed band seams and grass occlusion when snapping states differed within the default background sublayer. Isolated live hide/show and settings tests narrowed the earlier failure to this grass/road interaction; native batching mechanics are not established. `UI.Create` now places grass at `BACKGROUND,-1`, below the outer bands at default sublevel 0. Each of the 96 bands receives guarded bias `0`/snap `false` setters after color/geometry setup. These settings run only at construction, leaving grass snapping, marker/kart, geometry and the frame loop unchanged. Missing/throwing optional setters retain the basic renderer; explicit grass priority still applies. Normal reload, all 96 readbacks and seam-free appearance passed at effective scale 0.72452831268311. [Isolation and startup evidence](evidence/2026-10-19-m0-road-layer.md); full scale/performance acceptance remains open.

Profiling defaults off and is controlled separately by `/akart perf [on|off]`; no UI objects/settings persistence are added. While stopped, `on` validates one guarded `debugprofilestop` read and arms the next Start. A profiled Start creates a fresh scalar aggregate. The first 600 eligible active updates take three guarded readings around `Loop.advance`, then kart rendering plus the throttled HUD update; later callbacks make no profiler calls. The pure Performance module accepts timestamps in milliseconds, storing only attempt/valid/invalid counts and phase totals/maxima. Invalid, nonfinite, backwards or throwing readings consume the same attempt cap without affecting driving; failures in arithmetic validation are contained. No `debugprofilestart` reset is used. Stop/close/reopen freeze the aggregate; off retains it until a new Start. Reports are explicit, three lines, and the existing six-line `/akart probe` is unchanged.

Reported spans are advisory elapsed profiler milliseconds. They include instrumentation inside each span and omit input/focus guards, final aggregation/report formatting and native GPU work; they are not exclusive addon CPU attribution or a whole-OnUpdate benchmark. Shared timer resets can yield invalid backwards samples or occasionally plausible positive deltas that cannot be detected. A build-70450 stationary window supplied 600 valid samples and retained stopped/disarmed results; full performance acceptance remains pending. [CLIENT_API.md](CLIENT_API.md) records the generated contract, actual scoped results and remaining checks.

`Loop.advance(clock, elapsed, stepFn)` runs up to five 1/60s steps per render frame. A callback returning exactly `false` halts after that counted step; unused whole ticks are recorded as dropped time and the fractional remainder is retained. This prevents catch-up from simulating beyond a finish. `hitchFrames` depends on the incoming available tick count exceeding the five-step budget, so an ordinary finish does not invent a hitch. `clock.elapsedSeconds` sums valid elapsed values accepted by the clock. UI calls it only while driving, so the explicit probe labels this `activeFrameSeconds`; `simulatedSeconds` is `steps * dt`, and `callbackHz` is `frames / elapsedSeconds` (zero before elapsed time). These measure delivered callback time and cadence, not an independent wall clock, separately sampled whole-client FPS or addon CPU cost. `maxElapsed` records the largest accepted callback interval. Samples retain `elapsedSeconds ≈ steps * dt + droppedSeconds + accumulator` within floating-point/printed precision, including early terminal stops.

Tick input comes from `Input.sample(held, reusedOutput)`. UI sprites are created once; HUD text updates at a bounded cadence during driving and immediately at Start/Stop, so the stopped tick agrees with the probe and a fresh drive displays tick 0. The HUD's `Sample` duration is active callback time. Stop freezes every clock counter, including the fractional accumulator, without resuming simulation. Close/reopen retains that stopped sample; a deliberate Start creates a fresh clock. Probe output is explicit only, with no timed chat reports, automatic driving or additional UI objects. There is no production replay/PRNG yet. The offline seeded tape generator is test code, not a gameplay random mechanic. See PROGRESS for the next build task.

`UI` owns explicit capture and terminal stop transitions. Per the owner's 2026-10-20 menu direction, incidental mouse clicks and unsupported keys leave the run active; unsupported keys are consumed while capture is active. Escape, Stop and Close end the run, while Enter/`NUMPADENTER` deliberately release capture for chat. Actual text focus, hiding, world leave/logout and an available application-focus readback retain their stop paths. Stop remains enabled during countdown/driving; a fresh Start/Restart resets the run rather than resuming it. Combat additionally records interruption reason/tick in the terminal solo result, closes the window and emits one note; hide/reopen retains the result until a successful fresh Start. There are no remote standings. Missing required text-focus/combat/keyboard/propagation APIs reject Start; `GLOBAL_MOUSE_DOWN` is no longer required. The previous all-click/unknown-key release policy and its live observations are historical, superseded by this owner direction. Build 70450 has no observed application-focus getter; the historical idle Alt-Tab result used the removed unknown-key route and does not establish current held-key/release-outside behavior, which remains pending. The owner confirmed actual combat closure, interruption note and working WoW controls; repeated events, combat reopen and other unrun routes remain separate checks. Simultaneous W/Up is skipped at the owner's request for this keyboard, with offline alias coverage retained. Propagation restoration remains deferred in combat. Multiplayer remains behind its measured gate.

## Opt-in clock and backend start boundary

[START_CLOCK](START_CLOCK.md) and [ADR 0014](adr/0014-experimental-start-clock.md) document the implemented candidate. SessionTransport retains its sole native lease/budget across control and clock negotiation. PeerSession transfers a compatible proposal once into a finite coordinating phase; StartClock uses three injected four-timestamp exchanges, offset intervals and a future PREPARE/COMMIT epoch. No half-RTT one-way guarantee or atomic GO is claimed. Clock assumptions and late/ambiguous paths are explicit.

The legacy backend-only `TakeRaceStart` yields exactly one actual Physics/Race bundle at mapped GO, then releases control hooks. Live mode instead adopts that bundle internally into LiveRace and retains the same transport lease/budget; UI cannot take the ticket. Race.newRunning begins at tick zero without replaying the solo countdown. Live mode now stages the shared three-second display first, captures UI driving keys, advances the local kart only after GO and transmits bounded observations. It still establishes no standings. Existing UI.Start is the solo path and explicitly stops session transport. Rendering receives borrowed state only; shared menu/clock/visual edits remain coordinated.

Reviewed city integration2026-10-22: three ready solo tracks, including the six-gate Stormwind street circuit. Failed background loads now operate on one pooled hidden staging texture and cannot destroy the visible map. The pool is71/165/80, client cost/loading still NOT RUN. Physics/Track/Mirage and the session/clock/native backend remain unchanged; Stormwind is not added to the multiplayer compatibility list.

## Reviewed two-city integration — 2026-10-23

Claude9143949 adds Darnassus and Undercity as solo Courses entries with their
independent analytic collision definitions and four precomposed TGA files.
Existing city definitions/art and eb2055a’s grid/profile/countdown/prediction
backend remain intact. Menu additions are catalog/previews only, reusing eight
pooled track buttons. There are now six available production tracks and ten karts with three handling profiles; all six tracks negotiate in the existing two-peer flow. Test Oval is retired from player APIs. Native newcity
checks remain NOT RUN.

ADR0015 is accepted only for painted levels and inert generated endpoint
height arrays. Circuit’s named-field copy deliberately omits elevation. No
slope force, airborne state, layered collision, deck overlay or kart-height
rendering is implemented. Those designs need separate simulation/route/public
contract review; slopes affect Physics compatibility, and bridges also affect
replicated layer membership. Integration does not silently select that design.

## Wall response and reviewed river update — 2026-10-23

The reviewed Claudeee144b5 city/art source is combined before Physics tuning.
Undercityv2 crosses water on six flat bridges, not track-over-track layers;
Ironforgev4 opts into fullgrip without changing narrows/wallvertices. Physics8
then changes response only: initial loss follows admitted movement, ongoing
contact uses bounded time-scaled scrape drag, steering remains active and
parking yaw is faster. No collision resolver/render/native implementation or
state schema changed. Existing version negotiation rejects oldPhysics7 peers.
No production contact/authority/finish or slope/bridge-layer design is adopted.
Native feel and sharp city bridge turns remain pending owner driving.
