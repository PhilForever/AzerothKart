# Documentation index / reading order

**Version 1.2.1 (prepared 2026-12-23, not published yet):** [what it holds and the one push that publishes it](RELEASE.md#release-121-prepared-2026-12-23). [Everlook as it is](art/tracks/winterspring.md#what-the-owner-asked), and [no more whispers to friends who have logged off](AUTOMATIC_SCORES.md#when-a-partner-logs-off), which filled their chat with "No player named ... is currently playing". Nothing of it is run in the client.

**Version 1.2.0 (tagged by the owner; published on GitHub and CurseForge on 2026-12-22 by one push):** [what it holds and how](RELEASE.md#release-120-prepared-2026-12-22). [Winterspring](art/tracks/winterspring.md), first in the Road to Hyjal. [In the live client](evidence/2026-12-23-release-1.2.0-in-the-client.md): the owner has driven all three of the cup's runs to their finish.

**Version 1.1.0 (tagged by the owner; published on GitHub and CurseForge on 2026-12-22):** [what it holds, what was found on CurseForge and how it was published](RELEASE.md#release-110-prepared-2026-12-22), [the players' release notes](release/CHANGELOG.md), [the page text](release/DESCRIPTION.md). The minimap button, the AddOn list's icon and the Road to Hyjal's two courses. [In the live client](evidence/2026-12-22-release-1.1.0-in-the-client.md): the owner looked at both maps, "Maps look good, lets go."

**Version 1.0.0 (2026-12-20, the owner's decision to publish):** [the release record and how the package is built](RELEASE.md#release-100-the-owners-decision-2026-12-20), [the page text](release/DESCRIPTION.md), [the players' release notes](release/CHANGELOG.md). The repository's front page is now the players' page; what it held before is [DEVELOPMENT.md](DEVELOPMENT.md). Since the same day `main` on GitHub holds this version and is the only branch there. [The package in the live client](evidence/2026-12-20-release-1.0.0-in-the-client.md): it loads, and the compressed track pictures look right to the owner. [His seven screenshots](screenshots/README.md) are the front page's pictures and the ones for the addon's page. [Nine more party races of two and a time that crossed between clients](evidence/2026-12-20-party-races-and-score-exchange.md), from his saved file: the first evidence in the game that times reach another player's board.

**First live results for party races (2026-12-19):** [`/akart check` on the live realm](evidence/2026-12-19-live-net-check.md): the client's limits and the raid and guild channels are as the design assumes. [One race of two](evidence/2026-12-19-first-party-race.md) over the party channel: no refused send, and the owner says it looked good. Five racers are not yet tried.

**Proposed (2026-12-05, `claude/party-race`):** [party races for up to eight over the party or raid channel](PARTY_RACE.md), [ADR 0024](adr/0024-party-races-over-the-group-channel.md), with score partners found through guild and group in place of the chat channel. Offline tests only; the [first live test](PARTY_RACE.md#first-live-test) and `/akart check` are NOT RUN. The two-player mode below is unchanged.

**Latest native race repair (2026-10-29):** [ten-second throttle abort and
bounded recovery](evidence/2026-10-29-native-throttle.md). Gate pings removed;
adaptive output/remote timing pass focused offline checks. Native sustained
capacity and repaired smoothness remain pending.

**Latest multiplayer flow:** [postrace local placements and same-player rematch](MULTIPLAYER_POSTRACE.md),
[ADR0021](adr/0021-multiplayer-postrace-room.md). Play Again/Change Map reuse
the selected peer with fresh round sessions; solo actions stay blocked until
explicit Leave. Native verification remains pending.

**Latest score fix:** [automatic native-group and confirmed-racer discovery](AUTOMATIC_SCORES.md) works independently of the still-pending channel cache in source; actual native receipt remains to check. Existing scores are preserved.

**Multiplayer follow-up:** bounded transit-aware opponent forecasts and [the finite group-delivery check](GROUP_DELIVERY.md). Existing ungrouped two-player mode stays available. Eight-racer multicast capacity remains unverified.

**Current courses and multiplayer scope (2026-10-25):** [eight production maps, retired Oval and eight-player transport decision](PRODUCTION_MAPS.md). Seven lap maps are enabled for the existing two-player flow; the new Graveyard sprint is solo. A raid requirement is undecided; native eight-player capacity remains unverified.

**Kart handling:** [three modest profiles and shared leaderboard, ADR 0019](adr/0019-balanced-kart-handling.md),
[current stronger drift payoff, Physics12](PHYSICS.md#current-drift-payoff--physics12),
[actual parameters and offline metrics](PHYSICS.md#implemented-kart-profiles--physics11),
[run-latching API](API_CONTRACTS.md#implemented-kart-handling--physics11).
Native balance/feel remains pending; no collision mass is claimed.

**Current leaderboard work:** [automatic addon-only community scores, ADR 0018](adr/0018-automatic-community-scores.md),
with [implemented discovery, delivery and notifications](AUTOMATIC_SCORES.md).
Actual native roster/delivery verification is still pending. The [server-side store](https://github.com/PhilForever/AzerothKart/blob/e4a464225a559d2b27b2563c0482adb64176896d/services/leaderboard/README.md) (removed from `main` on 2026-12-20; the link is its last version)
from [ADR 0017](adr/0017-central-score-store.md) is retained but deferred.

**Current single-player work:** [saved solo totals and Highscores](HIGHSCORES.md),
[updated priority/global publication gate, ADR 0016](adr/0016-solo-records-and-global-score-gate.md).
Local records are implemented/offline-tested; actual-client persistence and a
supported global distribution/persistence route remain open.

**Shared score route:** [dedicated channel evidence and simple next check](SCORE_CHANNEL.md).
Build70532 on the owner's private server accepts the native send; delivery is
still unverified. No production score broadcasting is enabled.

**Latest multiplayer follow-up:** [first owner race evidence](evidence/2026-10-23-first-live-race.md), [updated two-player steps](MULTIPLAYER_PLAYTEST.md), and [grid/profile/display contract](API_CONTRACTS.md). Revised native behavior remains pending; current source/deployment is in PROGRESS.

**First:** `VISION.md` → `GAME_DESIGN.md` → `FEASIBILITY.md` → `ARCHITECTURE.md` → `ROADMAP.md` → `PROGRESS.md`.

**Engineering:** `CLIENT_API.md`, `PHYSICS.md`, `TRACKS.md`, `MULTIPLAYER.md`, `PROTOCOL.md`, `TEST_PLAN.md`, `SECURITY.md`.

**Current two-player checkpoint:** [accepted experiment scope, ADR 0013](adr/0013-two-player-experiment-scope.md), [reload/fresh-session evidence](evidence/2026-10-21-akt724-akt725-recovery.md) and [implemented control codec](API_CONTRACTS.md#implemented-pure-race-control-codec). No new manual probe is requested; the pure controller and guarded SessionTransport bridge are implemented; the opt-in [start-clock and backend initializer](START_CLOCK.md) are now implemented on the Codex candidate branch. The reviewed solo Menu is integrated on `codex/ui-backend-integration`; multiplayer menu wiring and live-race movement/finish integration follow.

**Live-race backend:** [implemented lifecycle and pose contract](LIVE_RACE.md). Native ownership/telemetry and deliberate multiplayer menu/canvas activation are wired on the candidate; [simple friend-test steps](MULTIPLAYER_PLAYTEST.md). Native Forever gameplay remains NOT RUN.

**Session menu bridge:** [public actions and copied view](SESSION_MENU_API.md). Logged two-peer control only; live race follows separately.

**UI/flow:** [ownership assignment](UI_FLOW_OWNERSHIP.md), [Claude roster review](reviews/2026-10-21-claude-roster.md) and the implemented [front-end menus, race HUD and results](art/ui/front-end.md) (and, since 2026-12-21, the [minimap button](art/ui/minimap-button.md)), combined on `codex/ui-backend-integration` (`6cd611a` plus preference fix `9b22f12`; offline-tested, client NOT RUN; [contract](API_CONTRACTS.md#implemented-front-end-menus-race-hud-and-results)). Claude owns presentation/visual flow; Codex owns session semantics and lifecycle.

**Capital Cities Cup:** the integrated [Stormwind City Circuit](art/tracks/stormwind.md) and [Ironforge Grand Prix](art/tracks/ironforge.md) from `claude/capital-cup`, reviewed on `codex/ironforge-integration` (offline-tested; client NOT RUN; [contract](API_CONTRACTS.md#proposed-capital-cities-cup-city-circuits-and-the-course-catalog), [track notes](TRACKS.md#capital-cities-cup-city-street-circuits-proposed-claudecapital-cup)). [Orgrimmar Canyon Rush](art/tracks/orgrimmar.md) is Codex-approved and integrated ([review](reviews/2026-10-22-orgrimmar.md)). [Darnassus Canopy Run](art/tracks/darnassus.md) and [Undercity Slime Circuit](art/tracks/undercity.md) are reviewed and integrated from `claude/darnassus-undercity`9143949 (offline-tested; client NOT RUN), with accepted art-only elevation/inert heights and the still-proposed slopes-and-bridges contract ([ADR 0015](adr/0015-track-elevation.md)). [Thunder Bluff Skyway](art/tracks/thunder-bluff.md), the sixth, is proposed on `claude/thunder-bluff` (offline-tested; client NOT RUN), with its painted drop and rope bridges. Stormwind's reported corner has owner confirmation; the other cities' native checks remain pending. [Integration review](reviews/2026-10-22-ironforge-integration.md).

**Scarlet Crusade Cup:** dungeon sprints, proposed on `claude/scarlet-graveyard` for Codex's review: one run from a Scarlet Monastery wing's start to its end, with no road to follow. See [ADR 0020](adr/0020-dungeon-sprints.md), the [contract](API_CONTRACTS.md#proposed-dungeon-sprints-the-scarlet-crusade-cup) and the [track notes](TRACKS.md#scarlet-crusade-cup-dungeon-sprints-proposed-claudescarlet-graveyard). [Scarlet Graveyard](art/tracks/scarlet-graveyard.md) is the first, [Scarlet Library](art/tracks/scarlet-library.md) (on `claude/scarlet-library`) the second [Scarlet Armory](art/tracks/scarlet-armory.md) (on `claude/scarlet-armory`) the third and [Scarlet Cathedral](art/tracks/scarlet-cathedral.md) (on `claude/scarlet-cathedral`) the last. Offline-tested; client NOT RUN.

**Battlegrounds Cup:** [Warsong Gulch v3](art/tracks/warsong-gulch.md) is registered with floor-aware Physics13, fading covers and a guide. Its earlier score contexts remain saved. [Arathi Basin](art/tracks/arathi-basin.md) is the second course: a three-lap circuit past the Gold Mine, Stables, Lumber Mill and Farm. Its terrain heights are currently visual ([ADR 0015](adr/0015-track-elevation.md)). See [review](reviews/2026-10-28-arathi-basin.md) and [integration status](INTEGRATION_STATUS.md); native checks remain pending. Version 2 (proposed, `claude/arathi-v2`, after the owner's drive): no arrow, the side roads blocked by what stands in them, the drops drawn as cliffs, the Stables' meadow of slow grass, and after his second look most of the street's fences taken down ([proposal](API_CONTRACTS.md#proposed-arathi-basin-version-2-claude-claudearathi-v2-2026-10-28-for-codex), with the boost-on-grass rule requested from Codex). [Alterac Valley](art/tracks/alterac-valley.md) (proposed, `claude/alterac-valley`, coming soon) is the third: a sprint down the whole valley from Frostwolf to Dun Baldar, no fences, open snow beyond the road's full grip, the Field of Strife's ice (the slide requested from Codex), its scenery in four tiles ([proposal](API_CONTRACTS.md#proposed-alterac-valley-a-battlegrounds-cup-sprint-claude-claudealterac-valley-2026-10-28-for-codex)).

**Road to Hyjal (a fifth cup, 2026-12-22), listed Winterspring, Felwood, Mount Hyjal:** [Felwood](art/tracks/felwood.md) was the first zone run: one long run up the zone's own road, at its real length, from the Ashenvale border to Timbermaw Hold, under great trees drawn above the karts, from `Zones.lua`. [Mount Hyjal](art/tracks/mount-hyjal.md) came second and is the longest course there is: from the tunnel out of Winterspring along the zone's one road to the door of the Hyjal Summit raid, made the same way. Both are in 1.1.0. [Winterspring](art/tracks/winterspring.md), after it, is the cup's first in the list: from the flight path outside Everlook down the snow road, over Frostwhisper Gorge on a bridge of rock and through Darkwhisper Gorge's tunnels, the finish inside the one Mount Hyjal's run comes out of. Their times stay on the player's own board (the score exchange has no slot for a course added after 1.0.0: [why](AUTOMATIC_SCORES.md#implementation)), and racing them with others needs this version on every client. The owner has looked at the first two in the client ("Maps look good, lets go."); nothing of Winterspring is run in it.

**Integration/deployment checkpoint:** [current combined source and synchronization rules](INTEGRATION_STATUS.md). Read this before following an older branch handoff or preparing an install.

**Parallel development:** the shared instructions in `AGENTS.md`, [implemented API contracts](API_CONTRACTS.md), [Codex handoff](handoffs/codex-latest.md) and the Claude-specific `CLAUDE.md` entry point. `AGENTS.md` and `CLAUDE.md` are kept outside the repository since 2026-12-20 ([where they are](DEVELOPMENT.md#agent-instruction-files)). Since the same day the addon has one maintainer, and this paragraph describes the arrangement before. Agent handoffs are canonical under `docs/handoffs/`; read Claude's latest handoff there when it exists.

**Product delivery:** `UI_UX.md`, `ASSETS.md`, `RELEASE.md`, `AUTOMATION.md`, `DECISIONS.md`, `adr/`.

**Current delivery priority:** [accepted multiplayer/release direction, ADR 0010](adr/0010-multiplayer-release-priority.md) and the [pending release target](RELEASE.md#current-release-target-pending). Multiplayer precedes dedicated time trials/ghosts; three maps and eight karts are content targets, not a verified multiplayer participant count.

**Mirage Raceway art planning:** [map and vehicle brief](art/MIRAGE_RACEWAY.md), [asset-source ledger](art/ASSET_SOURCES.md), [accepted direction, ADR 0008](adr/0008-mirage-raceway-art-direction.md), [accepted Warcraft III source direction, ADR 0009](adr/0009-warcraft-iii-asset-reuse.md), [Goblin Mortar Trike kart sheet](art/karts/goblin-mortar-trike.md), [kart roster and Kart button](art/karts/roster.md), [drift and boost effects sheet](art/effects/drift-boost.md), [Goblin Drag Car sprite sheet](art/karts/goblin-drag-car.md), [Mirage scenery-v1 background sheet](art/mirage-background.md) and the [Claude handoff](handoffs/claude-latest.md). The sprite is implemented on the reviewed feature branch; scenery v1, its shadow pass and the trike are reviewed and integrated on `codex/menu-integration`. The owner's [in-game screenshot](evidence/2026-10-20-mirage-scenery-owner-check.md) shows both at spawn. The trike kart follows on `claude/track-ui`, and the owner [approved the trike and the shadow pass](evidence/2026-10-20-trike-and-shadows-owner-approval.md); itemized moving checks are pending. Source candidates are not automatically rights-cleared runtime assets. The Codex handoff records the disposition of Claude's earlier proposals.

Docs define planned behavior unless explicitly identified as client-tested. Keep `PROGRESS.md` authoritative for observed implementation status and `FEASIBILITY.md` for reproduced client probes.
