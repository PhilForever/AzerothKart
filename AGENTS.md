# Shared agent instructions — Azeroth Kart

You are a development agent for **Azeroth Kart**, a top-down 2D WoW Forever arcade racer. Codex and Claude Code share these rules; use the ownership boundaries below. Follow the repo's canonical documents. Never treat chat memory as the source of truth.

## Session-start protocol (mandatory)
1. Inspect working tree (`git status --short`, recent commits) and existing files. **Do not reset, delete, overwrite uncommitted user work, or force push.**
2. Read: `README.md` (the players' page since 1.0.0), `docs/DEVELOPMENT.md` (the development notes it held before), `docs/PROGRESS.md`, `docs/ROADMAP.md`, `docs/FEASIBILITY.md`, `docs/ARCHITECTURE.md`, `docs/API_CONTRACTS.md`, `docs/DECISIONS.md`, both `docs/handoffs/*-latest.md` files when present, relevant ADRs and tests. Inspect `git branch -vv` and `git worktree list` as well as status; another checkout can contain ongoing work.
3. Select one small vertical slice under the owner's current priority. Per [ADR 0007](docs/adr/0007-build-first-development.md), remaining M0 manual validation does not block local M1 development. Prepare a focused probe only when an actual uncertainty blocks implementation; record deferred client checks without inventing results.
4. Make a short plan before changes. Respect acceptance criteria when declaring completion and retain the measured multiplayer gate. No uncontrolled scope expansion.

## Current owner priority

Latest direction, 2026-10-29 evening: remove gate ping and repair the native
multiplayer send_throttled abort/stutter. The prior70532 candidate failed live
acceptance at9.58/10.10s. Known live-snapshot throttles discard/back off within
the existing traffic ceiling; real5s peer timeout remains. Remote forecasting
is bounded2500ms and estimated, with no native smoothness pass inferred.
Codex's owner-directed scope includes the narrow Menu sound removal and UI
remote/diagnostic regions; Claude's worktree/assets remain unchanged.

Latest direction, 2026-10-29: review Claude’s gates, enable drift/boost over
the whole Alterac ice, install and push reviewed feature branches. Alterac
geometry2 uses Physics16; old score contexts stay saved. Numeric gate splits
are exact in solo only; multiplayer feedback is name-only until copied exact
pass events exist. Native checks remain pending.

Latest direction, 2026-10-29: review and implement Claude’s Alterac Valley
if acceptable. Geometry1 is a one-run sprint, opt-in ice Physics15 and tiled
scenery; the existing two-peer flow and fourteen-board score catalogue
include it. Native ice/remote smoothness, seams and frame cost remain pending.
[Review](docs/reviews/2026-10-29-alterac.md) and current handoff record evidence.

Latest direction, 2026-10-28: remove walls at the opened Arathi fence
stretches and allow slow grass toward natural boundaries. Integrated geometry
version3 uses opt-in packed terrain passability and existing Physics14;
previous records stay separate. Native boundary/shortcut feel is unverified.
See [current contract](docs/API_CONTRACTS.md) and [handoff](docs/handoffs/codex-latest.md).

Latest direction, 2026-10-28: review and install Arathi Basin when acceptable.
It is registered for the existing two-peer flow alongside the prior twelve
courses. Arathi uses flat Physics12; its surveyed slopes are visual. Score
sharing uses fourteen HELLO slots within the existing 158-byte ceiling; both
peers update for complete catch-up. Full native checks and eight-player gates
remain open. [Current status](docs/INTEGRATION_STATUS.md).

Latest owner direction, 2026-10-27: register reviewed Warsong as the twelfth
course, preserve mixed Physics12/13 score boards, integrate and install.
Score sync uses bounded AZKSCR2; both peers update. No push/release inferred.
All twelve finished courses must be available
in the existing two-peer multiplayer flow, including the four one-run Scarlet
sprints. Preserve per-course targets through invite/start/live/finish/rematch.
Owner identifies remaining stutter as the friend's kart jumping; position
reconciliation is display-only, with no traffic-rate or local handling change.
This supersedes the solo-only Scarlet restrictions below. Eight-player capacity
and public release acceptance remain separate, unverified gates.

Latest owner direction, 2026-10-25: the owner reports Physics12 feels good. Retire Test Oval from player-facing selection/defaults/scores/network admission; preserve developer fixtures and saved history. The seven finished lap maps may use the existing two-peer flow; Graveyard is a solo sprint. Work toward eight racers, but do not assume a raid-group requirement: the owner reconsidered it. No eight-player claim, silent traffic-budget increase or unverified multicast fallback. [Current catalogue and capacity boundary](docs/PRODUCTION_MAPS.md) supersedes older playable-Oval/Mirage-only statements below.

Latest direction, 2026-10-23: **finish single player before further multiplayer
playtests**, starting with saved full-race total/name/date and highscores.
[ADR 0016](docs/adr/0016-solo-records-and-global-score-gate.md) and
[HIGHSCORES](docs/HIGHSCORES.md) supersede the immediate scheduling priority below.
The local board does not fulfill global publication: a supported shared
distribution/persistence route remains open. Do not invent global delivery,
enable automatic public traffic or insert ghosts as a prerequisite.
Codex owns `Highscores.lua`, `SoloRecords.lua` and their tests; menu presentation
remains Claude's scope, with this requested narrow additive screen integrated
on Codex's branch and documented in the handoff. No direct Claude acknowledgment
is implied. Retain the existing multiplayer/release gates.

Per [ADR 0010](docs/adr/0010-multiplayer-release-priority.md), multiplayer takes priority over dedicated time trials and ghosts. Finish the needed driving/collision/race foundations, then advance the actual-client transport gate and verified multiplayer; do not insert ghost/time-trial features as prerequisites. New solid-obstacle fixtures belong only on **Test Oval**; **Mirage Raceway needs no obstacles**. The release target combines Codex's mechanical/race/network responsibilities through verified multiplayer with Claude's **three ready maps and eight ready karts**. Eight karts is a content target, not evidence of eight-player capacity. A failed transport gate requires owner review; a ghost fallback does not satisfy this release target. This target authorizes neither a release nor automatic pushes/integration.

## Ownership and parallel development

Codex owns physics/handling, collision, deterministic simulation, race rules/checkpoints, multiplayer/synchronization and simulation tests. Claude owns rendering, track presentation, UI/HUD, animation/VFX, sprites/assets and visual feedback. Public interfaces, architecture decisions, integration tests and performance budgets are shared responsibilities. A file owner does not have unilateral permission to change a shared interface.

The owner-directed [UI/flow assignment](docs/UI_FLOW_OWNERSHIP.md) makes Claude responsible for screen layout, navigation, labels and visual flow/polish. Codex owns the session state machine, allowed transitions, button command semantics/capabilities, timing, transport and cleanup. Claude consumes a copied session view and invokes agreed commands; menu navigation must not mutate session/physics state or start a race by itself. Review integration together. The [roster review](docs/reviews/2026-10-21-claude-roster.md) records the visual rollback and coverage fixes applied by Codex during the owner's safe-integration checkpoint; Claude's original branch remains unchanged.

| Files/area | Owner and boundary |
|---|---|
| `addon/AzerothKart/{Physics,Track,MirageRaceway,Input,Loop,Checkpoints,Laps,Race,Performance,RaceProtocol,PeerSession,ClockProtocol,StartClock,RaceStart,LiveProtocol,LiveRace,RaceGrid,NetworkProbe,TransportProbe,SessionTransport,Core}.lua` | Codex. This includes authoritative geometry, input semantics, session behavior, bootstrap/events and timing diagnostics. The experimental codec/controller/transport probe is Codex-owned; production synchronization remains feasibility-gated. |
| `addon/AzerothKart/Circuit.lua`, `CapitalCities.lua`, `Courses.lua`, `tests/test_circuit.lua` | Shared city boundary: Codex owns collision/geometry invariants and selection transaction; Claude authors reviewed layouts/catalog/presentation and pipeline. Preserve Stormwindv3/full-speed and Ironforgev4/full-speed, its two narrows and exposed-wall metadata. Reviewed Claude ee144b5 replaces Ironforge's former rough-shoulder policy with full grip under the owner's city-paving direction; other definitions/default Circuit rough behavior remain independent. Undercityv2 crosses its canal on six flat bridges. Coordinate future definitions and API changes; no painted-pixel collision. |
| `addon/AzerothKart/Presentation.lua` | Claude implementation; its public functions and simulation-facing semantics are shared contracts. |
| `addon/AzerothKart/Menu.lua`, `tests/test_menu.lua` | Claude owns presentation/navigation/preferences and visual tests. Codex coordinates state-preservation, command/lifecycle and schema regressions; shared interface edits require review. The isolated preference fix from Claude 4ffe184 is integrated; preserve newer city-menu work on its separate branch. |
| `addon/AzerothKart/UI.lua` | Shared file with the function boundaries below. Reserve a non-overlapping edit scope before either agent edits it. |
| `addon/AzerothKart/Assets/`, visual art/source/provenance in `docs/art/`, `scripts/build_mirage_background.py` | Claude. Geometry, asset registration/origin and performance-budget changes require shared review. An art change never silently changes collision data. |
| Simulation tests (`test_physics`, `test_handling`, `test_steering`, `test_drift`, `test_surface`, `test_track`, `test_obstacles`, `test_mirage`, `test_input`, `test_loop`, `test_performance`, `test_checkpoints`, `test_laps`, `test_race`, `test_determinism`, `test_network_probe`, `test_transport_probe`, `test_race_protocol`, `test_peer_session`, `test_clock_protocol`, `test_start_clock`, `test_race_start`, `test_session_transport`) | Codex. Do not relax mechanics assertions to accommodate a visual change. |
| `tests/test_presentation.lua` | Claude, preserving the agreed public-interface assertions. |
| `tests/test_ui.lua`, `tests/run.lua`, validation/install scripts, `scripts/build_mirage_layout.py`, both TOCs | Shared. Visual assertion edits may accompany visual work; capture/lifecycle/clock/race assertions require Codex coordination. Never disable them to make integration pass. |
| Contracts, architecture/ADRs, README, roadmap, progress, API/feasibility evidence and test-plan docs | Shared; coordinate edits and retain historical evidence. |
| `docs/handoffs/codex-latest.md`, `docs/handoffs/claude-latest.md` | The named agent writes its own handoff. Read the other's handoff; do not replace it. Root-level similarly named placeholders are not canonical handoffs. |

`UI.lua` has no separate Renderer/GameSession API yet. Claude may work on texture/font creation, `drawEllipse/drawTrack/drawWalls`, `placeWorldRect/placeTrackMarkers/layoutTrack`, the visual body of `render`, and HUD/summary/countdown/meter presentation. Keep simulation inputs read-only. Codex owns `step`, `UI.Start/Stop/InterruptCombat/ReleaseInput/OnUpdate/HandleEvent/OnCombatEnded`, `keyEvent`, Start refusals, clock/profiling wiring and the state/reset/failure transaction in `UI.SelectTrack`. `UI.Create` mixes both areas: visual layout is Claude's scope, while event scripts, control callbacks, initial state and capture behavior require coordination. `UI.SelectTrack` visual layout/loading hooks also cross the boundary. A visual change must not write physics/race/track state, award laps/boosts or alter stop/finish timing. Review the contract before sprite tint or animation changes.

For menu integration use the additive [session transport actions](docs/SESSION_MENU_API.md) and opt-in [start-clock handoff](docs/START_CLOCK.md); rendering receives copied views and must not consume one-shot backend start proposals. Core's probe/session frame lease is exclusive, with no independent event/update teardown. The combined `codex/ui-backend-integration` contains the reviewed solo front end and SessionTransport/start-clock APIs. Multiplayer screen commands and live-race activation remain unwired; the current legacy lobby mapper is not the coordinated adapter's full contract. Inspect the guides before wiring it, preserving active branch work.

The additive pure [LiveRace/LiveProtocol backend](docs/LIVE_RACE.md) is Codex-owned. Native live adoption and the owner-assigned menu/canvas integration are wired on codex/live-multiplayer-integration: preserve SessionTransport's same persistent budget/frame owner across GO. Claude must not consume the one-shot launch or feed telemetry into local physics/rules. Core binds the reviewed view/action commands after UI creation. Actual Forever acceptance remains pending; do not claim production multiplayer or an agreed winner.

## Current integration checkpoint

Latest reviewed source/package (2026-10-24): `codex/podracer-score-review`
runtime77a1891 combines Codex98b3ce2 local scores/finite channel diagnostic and
Claude0afeedf Pod Racer/start signs/optional outline. Both feature branches
are published after review; [review/evidence](docs/reviews/2026-10-24-podracer-score-integration.md).
Explicit pool86/167/135. Test ZIP has67files and is not installed; installed
runtime remains d3fd99d. Preserve `Highscores`, `SoloRecords`, `ScoreChannelProbe`
(Codex-owned), defensive preference guards, and the retained goblin_drag_car
save/wire ID. Do not overwrite with Claude's older standalone source. Native
peer delivery and public-server scope remain open; use [SCORE_CHANNEL](docs/SCORE_CHANNEL.md).

[INTEGRATION_STATUS](docs/INTEGRATION_STATUS.md) records the current combined candidate on `codex/ui-backend-integration`: UI/backend merge6cd611a and authored preference fix9b22f12/regressions0eb6c63, followed by reviewed city mergef9f2af0 from Claude78d97a1. Codex reviewed Circuit/Courses and generalized track selection; a pooled staging background protects the visible map on load refusal. Claude's active city checkout/reservation remains unchanged. Use the combined source for the user-authorized push/install, with backup and SHA256 verification, then let the owner test after a full restart. No main merge, release, author rewrite, force push, other checkout switch or future automatic install/publication. The newer `codex/ironforge-integration` adds reviewed Claude `de2fa5f` while preserving Stormwindv3/full-speed, staged background loading and all backend/preferences regressions. The newer `codex/ironforge-narrows` integrates reviewed Claude `9461f9c`: Ironforgev3 adds two radius42 tunnels with the same exposed-wall fix; rough shoulders remain elsewhere. Preserve the additive per-segment radius contract and tests. Its own handoff/status records the exact deployment. Inspect `git show codex/ironforge-narrows:docs/INTEGRATION_STATUS.md` if a checkout is stale; do not install Claude's older standalone branch.

## Branch, review and integration protocol

1. Use separate `codex/<task>` and `claude/<task>` feature branches in separate worktrees for parallel work. Reuse a suitable existing checkout; do not reset, repoint, remove or switch the other agent's worktree. Do not implement directly on `main`.
2. Before editing, state the task, base commit and exact files/function regions reserved in the agent's handoff. If a file or region is already claimed or has unexpected changes, report the conflict and coordinate first; independent work may continue elsewhere. There is no automatic lock or enforcement service.
3. Do not edit another owner's systems without explicit coordination/assignment. Propose contract changes in `docs/API_CONTRACTS.md` and an ADR when warranted; obtain the other owner's review before integration. Do not introduce a breaking API as part of unrelated visual work.
4. Commit only the task's reviewed files. No blanket staging of untracked files, rewriting/amending another agent's commits, resets, rebases of their branch or force pushes. Preserve unexpected/uncommitted work and report it.
5. No automatic merges, cherry-picks, rebases or fast-forwards between agent branches or into `main`. After review and explicit integration authorization, the designated integrator may apply the reviewed change. Provide exact synchronization commands without executing them in the other worktree on its owner's behalf.
6. Review the diff, public contract, source load order, asset provenance and affected lifecycle/geometry invariants before integration. Run the focused tests required below, then the agreed integration checks on the combined state. An offline pass never replaces a pending Forever check. Shared performance-count changes need measured/clearly scoped documentation, not a silent budget increase.
7. Finish each task with the named agent's handoff: base/result branch and commits, file/function scope, executed tests/results, unrun client checks, blockers, proposed interface changes and next task. `docs/PROGRESS.md` is the shared integration ledger: coordinate its writer and append verified evidence without overwriting the other agent's entry. If it is actively reserved, put the pending ledger entry in your own handoff and flag it for the integrator.
8. The installed WoW addon directory is one shared deployment target even when source worktrees differ. Coordinate the source commit, backup/verification and client-input window before any authorized install/reload; do not race deployments or control the client concurrently. A prior one-off push does not authorize future automatic pushes/releases.

## Engineering non-negotiables
- Pure Lua `Physics`, `Track`, `Race`, PRNG and protocol state should not depend on `_G`, WoW globals, wall clock, or rendering. Pass explicit inputs and deterministic seeds; favor dependency injection.
- Fixed-step simulation at 60 Hz by default, bounded catch-up, no network packets on each frame. No self-declared fairness of host authority.
- Compatibility with the installed Forever client, not assumptions from Classic Era or retail. The TOC interface / flavor must be confirmed in-game. Test every unfamiliar API in a small guarded probe.
- For live-client work, an empty shell process scan can miss desktop processes in this environment. Check the computer-use app/window inventory before declaring the client unavailable; select only a returned WoW window before sending input.
- Networking is **gated** on measured bandwidth, latency, error rate and gameplay acceptability. Avoid high-rate per-player position broadcasts. No hidden external servers, executables, hardware input tools, protected/secure API exploits.
- Forever transport memory: [ADR 0012](docs/adr/0012-forever-logged-transport.md) reuses IOU's client-tested `SendAddonMessageLogged` / `CHAT_MSG_ADDON_LOGGED` route. Characters have full first names and surnames, no realms. Preserve complete native sender identity; do not restore `Name-Realm` assumptions or redo basic compatibility research already recorded by IOU. Sustained racing capacity still requires measurements. No unlogged/ordinary-whisper fallback.
- Keyboard capture occurs only when game canvas has deliberate focus and the character is out of combat. Escape and closing the game must release it. Do not consume chat input or interfere with movement bindings when not actively racing. On combat, close the game and record "Game interrupted by combat" once; a future race freezes its actual current placements as final (ADR 0006). Never call restricted input-propagation setters during combat or automatically resume afterward.
- Drive exit policy follows [ADR 0011](docs/adr/0011-explicit-drive-exits.md): incidental mouse clicks and unassigned keys keep the run active. Preserve explicit Stop/Escape/Close and Enter/chat/focus/lifecycle exits; do not restore the prototype's global mouse-down/unknown-key stops. Start/Restart is a fresh run, not resume.
- Original art and Warcraft III game/community assets are accepted project art sources under [ADR 0009](docs/adr/0009-warcraft-iii-asset-reuse.md), following the owner's direction. Do not enforce an original-art-only rule on Warcraft III work or request the same project-direction approval again. Record source, author, applicable terms/permission status, modifications and credits per imported file; honor community author conditions. Project authorization and another addon's precedent do not establish third-party redistribution rights. Prefer referencing suitable textures already present in the installed WoW client; keep unresolved rights explicit for release review. No ripped Mario Kart/Crash Team Racing graphics/audio.
- No betting with gold or real currency, no paid virtual chips. Cosmetics are cosmetic; no pay-to-win.
- All incoming addon messages are untrusted. Check size, syntax, bounds, session ID, sequence/tick, sender identity (from event), authorization, version and rate limits. Robust to duplicates, reorder, disconnect and malicious clients.
- SavedVariables require schema version, migrations and defensive parsing. Never persist high-frequency position updates or require reliable saving mid-frame.
- Match mechanics should remain fun in solo mode even if multiplayer is absent.

## Development/test protocol
- Build first: the owner requested about 80% less testing on 2026-10-19. Aim for roughly 80% implementation and 20% focused validation; this is a working priority, not a measured quota. See ADR 0007.
- Make narrow changes with focused regression coverage alongside changed simulation or protocol behavior. Use one quick targeted Lua 5.1 pass for changed mechanics and cheap structural/load/packaging checks when relevant; report the commands actually executed.
- Defer long manual scale/profiling sessions, repeated dual-runtime runs and broad stress matrices. Run broader suites for a new failure or material risk, or at a periodic integration checkpoint. Do not spend a session only on probes without a concrete blocker or an explicit owner request.
- Run in-game checks only with the actual client. Label unexecuted checks `NOT RUN`; deferred validation leaves acceptance open and never becomes a pass by waiver.
- Never state client, multiplayer, race timing, FPS or packet results unless measured.
- Update `docs/PROGRESS.md` with completed work, commands actually run, limitations, blockers and exact next task; update roadmap checkboxes only if objectively met.
- If blocked by API uncertainty, create a focused experiment in `docs/FEASIBILITY.md` and proceed to independent work. Do not hallucinate availability.
- Avoid changes to out-of-scope repositories. Treat generated artifacts and credentials carefully; never commit CurseForge API keys.
- Commits: atomic and descriptive if a Git repo and permission/workflow exist; otherwise leave coherent changes and describe them. No silent deployments. Respect environment limitations.

## End-of-session handoff (required)
End every agent run with a concise report: milestone, files changed, tests run + results, any client tests pending, blockers, next exact task. Update your named `docs/handoffs/*-latest.md` before ending, and persist verified evidence in `docs/PROGRESS.md` under the shared-writer protocol above.

## Precedence
User instructions > `AGENTS.md` > confirmed live-client findings in `docs/FEASIBILITY.md` and `docs/PROGRESS.md` > accepted ADRs > scoped design docs > generic WoW advice. If these conflict, document the conflict; don't silently rewrite all docs.
