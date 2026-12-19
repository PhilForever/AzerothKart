# ADR 0024 — Party races over the group channel; score partners without a chat channel

- Status: **Proposed, implemented in source on `claude/party-race`**; offline tests only. Native acceptance is pending and nothing here has run in the WoW Forever client.
- Date: 2026-12-05
- Scope: the owner's request of 2026-12-05 ("I really want multiplayer to work, with at least 5 people. And global or regional high scores for singleplayer … I know we have separated work between GPT and Claude here, but for now, do what you must"). Written by Claude across the usual ownership boundary on that instruction; **Codex's review of the network and score parts is requested** before integration.

## Context

- The client gives each addon-message prefix its own allowance: ten messages at once, one more a second, counted over every chat type; a send beyond it returns `Enum.SendAddonMessageResult.AddonMessageThrottle`. The two-peer race sends two snapshots a second on one prefix, which is why the candidates of 2026-10-29 aborted at 9.58 s and 10.10 s ([evidence](../evidence/2026-10-29-native-throttle.md)). The recovery in `a82ba70` keeps a race alive at 1 Hz and then 0.5 Hz: alive, not smooth.
- A whispered pair has no route to five players: each report would cost one whisper per opponent out of the same allowance.
- A custom chat channel is not a route either. Our own score channel never produced a receipt ([evidence](../evidence/2026-10-24-score-channel-no-receipts.md)), and another addon installed on the owner's machine (LayerSwap) records in its source that the live Forever realms refuse addon messages to custom channels while guild messages pass and whispers are throttled as documented. That is that addon's finding, not ours; `/akart check` now measures the same things for us.
- [ADR 0012](0012-forever-logged-transport.md) stays the base: logged addon messages, full native sender names, no unlogged fallback.
- The owner reconsidered a raid requirement on 2026-10-25 and left it open. This record does not require a raid: a party of five is enough for the goal, and a raid lifts the room to eight.

## Decision

1. **A second multiplayer mode beside the two-peer one, for racers who are in the same party or raid.** One logged addon message to `PARTY` (or `RAID`) reaches every racer. The room holds up to eight. The two-peer mode by name and code is kept unchanged as "Two-player duel by name" and shares nothing with the new mode but Core's frame lease.
2. **Never reach the client's throttle.** Every send is first taken from the addon's own, smaller allowance per prefix (8 at once, 0.9 a second) and from a byte budget (400 a second). A refusal still seen is treated as information: that prefix waits, every prefix slows, and the rate recovers slowly.
3. **Spread one racer's reports over four prefixes** (`AZKRL1A..D`), the room's notices on a fifth (`AZKROOM1`): at most 3.6 reports and about 0.4 notices a second per racer. One prefix would allow one report a second, which the measurements below show is too few for close racing. Three prefixes drew opponents about 45% further off than four; a fifth gained almost nothing.
4. **A report is the whole driving state plus the keys** (36 characters), and each receiver continues it with the real `Physics.step` to its own race tick. Every client's tick 0 is the same GO. Differences settle as a damped offset; a ghost never drives through a wall: it turns along one it meets at a slant, stands at one it meets head on, and takes at most three of those costly wall steps per report.
5. **Soft state, no acknowledgements.** Host and members repeat short notices that carry all they know; the start is sent three times; a result rides on the racer's final report and its later notices. Nothing waits for a reply, so nothing stalls on a lost message.
6. **The host arranges, it does not judge.** It keeps the list of racers, the course and the start. Each client simulates only its own kart and reports its own finish. A host or racer that leaves or is lost never ends the race for the rest.
7. **Party race times are shown, not saved.** They stay out of the solo high scores (as [ADR 0021](0021-multiplayer-postrace-room.md) already does for two-peer races) until the owner decides otherwise.
8. **Score partners are found without a chat channel.** The automatic join of the hidden `AzerothKartScores` channel is retired and the channel is left on login (it never delivered, and joining a channel a player did not ask for is a release risk). Partners are found through a small guild beacon (`AZKSCB1`, one message twenty seconds after login, then every ten minutes), the party or raid, and the racers of a room. The exchange itself is the existing paced whisper protocol of [ADR 0023](0023-mixed-version-score-sync.md), unchanged.

## Alternatives not taken

- **More whispers.** Fails on arithmetic above two racers.
- **A lower rate on one prefix.** One position a second with the old two-snapshot forecast puts opponents 18 to 81 units off on average at 150 ms of delay (a kart is about 30 long); the new display on the same drives: 6 to 8.
- **A deterministic lockstep** (keys only, everyone simulates everyone). One lost or late message stalls or desynchronises everybody; addon messages are neither fast nor guaranteed.
- **An outside server or companion program for the race.** Outside what an addon may do; excluded by AGENTS.md.

## Evidence and limits

Offline only: `test_throttle`, `test_telemetry`, `test_ghost`, `test_room_protocol`, `test_room`, `test_party_race`, `test_group_race` (five and eight fully loaded clients against a mocked client throttle of ten and one a second per prefix: 869 messages in 81 s and 575 in 27 s, none refused), `test_net_check`, `test_score_sharing` (guild and group discovery). Numbers and method: [PARTY_RACE.md](../PARTY_RACE.md#measured-offline).

**2026-12-19, first live result** ([evidence](../evidence/2026-12-19-live-net-check.md)): on the live realm one client measured ten messages per prefix at once, about one a second, a separate allowance per prefix, and acceptance with an echo on the raid and guild channels. Decision 3's assumption holds there. The same day [one race of two](../evidence/2026-12-19-first-party-race.md) ran over the party channel with 108 reports sent and none refused.

Not known until the client is used further, and therefore not claimed: that the group channel carries logged addon messages on the live realms; the realm's real allowance and whether each prefix has its own; real latency and jitter in a party; how the karts look; whether a guild beacon is delivered. `/akart check` and the [first live test](../PARTY_RACE.md#first-live-test) answer these. If prefixes share one allowance on Forever, decision 3 fails soft (fewer reports, rougher opponents) and this record must be revisited.

Self-reported results mean a modified client can report any time. Acceptable for races among friends; not for a public ranking.

Object budget rises from 121 frames / 233 textures / 232 font strings to 133 / 240 / 283 (seven pooled racers with name tags, the Party Race screen, results for eight), all created with the window. Shared budget change, flagged for review.

## Consequences

- Multiplayer for three to eight needs a party or raid; friends who are not grouped still have the duel.
- Everyone in a room needs the same build; a different room protocol, course version or physics version is refused before a start.
- Global scores remain an open product decision: gossip between players reaches a guild, a party and whoever those meet ("regional"), never everyone. A global board needs a route outside the game (options in the owner's report of 2026-12-05).
