# Automatic community highscores

> **2026-12-20, added by Claude; the text below is otherwise as Codex wrote it.** Partners are no longer found through a chat channel. Since 2026-12-05 they are guildmates (a one-character notice on the guild's addon channel), the members of the party or raid, and race partners ([ADR 0024](adr/0024-party-races-over-the-group-channel.md), item 8); the exchange described below is unchanged. **First evidence in the live game that it delivers:** [a solo time crossed between two clients in a party](evidence/2026-12-20-party-races-and-score-exchange.md). Two things to know: the exchange carries a client's whole board, so times are passed on beyond the players who met; and with more than 32 possible partners in total (group members plus remembered guildmates and race partners) this build stops sharing altogether until there are fewer.

## When a partner logs off

*Added by Claude, 2026-12-23, for version 1.2.1. Offline tests; not run in the client.*

**The report.** The one other player with the addon was "getting a lot of" the server's line "No player named '...' is currently playing.", with the owner's character in it, since 1.0.0.

**The cause.** The exchange is a whisper from one client to another, and the server answers a whisper to someone who is not there with that line in the sender's chat. Up to 1.2.0 nothing in the addon noticed. A partner stayed a partner for thirty minutes after he was last heard from (a guild notice, a race together, a score message), or for as long as he was listed in the party or raid, where a member who has logged off stays; and each partner is greeted once a minute. So the *other* player, the one who stayed, got a line a minute. The one who left never sees it, and an addon that hides such lines (EverAuras' library Chomp does, for every addon's whispers) covers it up. It is not a fault of the exchange itself: nothing was lost.

Measured by running the released files of 1.0.0 and 1.2.0 against a pretend server, two clients that had exchanged their boards, one logging off:

| Lines in the chat of the one who stays | 1.0.0 and 1.2.0 | 1.2.1 | 1.2.1, if it is told nothing |
|---|---|---|---|
| guildmates, or partners of a race: half an hour, then no more | 29 | 0 (one whisper finds nobody, its line is hidden) | 5 |
| the same, when the chat says "... has gone offline" | 29 | 0 (no whisper) | 5 |
| a party that stays together, an hour | 60 | 0 | 6 |
| a party that stays together, two hours | 120 | 0 | 7 |

**What 1.2.1 does,** in this order:

1. **Whom the client knows to be gone is not whispered:** a party or raid member the group's list shows as disconnected; anyone the chat has just said "has gone offline" about; anyone a whisper is refused for because the target is offline.
2. **The server's line is taken at its word.** After one "No player named ..." about a partner he gets nothing more until something is heard from him: his guild notice after logging in, a race together, or his own greeting. If the party's list shows him as connected all the same, he is tried again after ten minutes.
3. **That one line is kept out of the chat windows,** because the player whispered nobody. Hidden is only the first such line within two seconds of a whisper of the addon's own (the server answers in far less), so at most one for each parting. If the player himself whispers someone who has logged off, he is told so as ever, unless he does it in just those two seconds.
4. **Silence counts too,** in case none of the above works on some client: a partner who has said nothing for two and a half minutes gets only the greeting, at pauses that double.

He comes back as he always did, only faster: his notice to the guild is answered like a newcomer's, and he learns whatever was driven while he was away.

**Both players' versions matter separately.** The lines appear at the client that whispers. A player on 1.0.0 to 1.2.0 goes on getting them until he updates, whatever his friends run. Until then, `/reload` after the friend has logged off (and leaving the party) ends them: partners are remembered in memory only.

**The two-player duel** whispers as well, but only to the name its player typed, three times for an invitation and for at most five seconds once a race runs. There the line is an answer to something the player did, and it is left alone.

## How it was built

Implemented on `codex/automatic-score-sync`, from `1c029f8`. This connects the
existing saved solo results, pure community ranking and menu. No manual result
exchange, desktop uploader or continuously logged-in scorekeeper is required.
Actual Forever end-to-end delivery for the latest discovery fix remains **NOT RUN**. The owner's two screenshots confirm channel discovery is stuck, with each client showing only its own saved sprint time. Local saving is working.

## Player flow

Fully restart WoW after installing this build: it adds three Lua files. Enter
the world and open **Main Menu → Highscores**. Azeroth Kart automatically joins
its own `AzerothKartScores` channel and reads the cached/event-fed member list.
Compatible addon users exchange scores through logged whispers in the background.
Discovery now also reads complete native party/raid names and remembers a full
peer identity after a valid incoming multiplayer control message. Friends can
therefore synchronize even when the public channel's cached roster never arrives.
No scores or character names need to be copied. Being grouped is one discovery
source, not a requirement for the existing two-player game. Public discovery
for strangers with no current group/racing contact remains unresolved; proximity
or having a character selected as target is not admission. Cross-faction reach
is still unverified.

Finish a normal three-lap solo race. A new personal best is saved locally,
merged into the shared cache and queued ahead of historical catch-up. The visible
table refreshes on receipt. Top-10/top-3 entry, and a move to first place, produce
one local chat/result congratulations notice. Incoming records, login catch-up,
opening results and slower/equal finishes do not replay congratulations.

All karts share the map board; no kart column or filter is added. Name, total
time and UTC finish date remain visible. Historical handling versions remain
saved separately. The garage and kart picker show the current actual handling
profiles, replacing the older installed identical-handling text.

## Quick check for the reported separate boards

Both players update to the same fixed build and `/reload` from the installed
combined build. Join the same ordinary WoW party, then open Highscores for the
same map while stopped and out of combat. Existing saved times are seeded and
shared automatically; no new race is required. Give the boards roughly30seconds;
older multi-map catch-up may take longer. This is the next native check, not
an already verified delivery guarantee. A confirmed multiplayer counterpart is
another automatic source after the race lease ends.

## Status and limits

The board shows its actual discovery/connection state. **Waiting for channel
member list** means the native roster has not become available. No player names
are guessed, and no native chat-channel selection is changed to force it.
`Automatic sharing connected (known peers)` means the group/racing-peer path
has exchanged compatible score messages while public channel discovery remains
pending. `/akart scores` also prints the exact channel/group reason and remembered
count;
the older explicit diagnostic remains `/akart scores check`.

This is a cache of the best compatible scores learned from other players.
Ranks are best-known community ranks, not a complete server-authoritative
global database. Times and relayed records are client-reported. Local accepted
send results are not delivery acknowledgements. New-score delivery should be
prompt once connected; a missed update recovers through periodic reconciliation.
Returning players' historical catch-up takes longer than a new-result update.

The initial test implementation admits at most32distinct recipients across all discovery sources. An
over-capacity roster stops traffic and displays that limit instead of retaining
a stale connected state. Large-community throughput, native latency, full names
from actual rosters and cross-faction delivery need evidence before release.
The previous failed CHANNEL broadcast test remains failed; this adapter uses
cached-channel/native-group/confirmed-racer discovery plus the separately verified WHISPER route.

## Implementation

Current catalogue: fourteen courses, with eleven flat maps on Physics12,
Warsong on Physics13, Arathi v3 on Physics14 and Alterac v2 on flat Physics16. AZKSCR2/schema2 HELLO uses fifteen fixed hexadecimal
digest slots, including retired O=0, and an exact-context catalogue hash. The
maximum HELLO is154 bytes including prefix; Alterac adds score code V and all
prior codes remain stable. Maximum legal NEW/ROW is150 bytes, including a
96-byte name. Each payload remains capped151 and native total158 bytes.
Wire contexts permit track/physics/rules versions1..1295, laps1..9 and tickRate60.
Prior fourteen-slot HELLOs cannot complete catch-up with this build. Both peers
need the update for complete reconciliation; compatible direct NEW records from
an older build may still be received. Historical scores and Test Oval remain
saved. No save migration or board reset. [Contract](API_CONTRACTS.md),
[decision](adr/0023-mixed-version-score-sync.md), [maps](PRODUCTION_MAPS.md).

**A course added after 1.0.0 is not exchanged (2026-12-22).** Felwood is the
fifteenth course, Mount Hyjal the sixteenth, Winterspring the seventeenth, and
the catalogue above has no slot for any of them: adding one would
change the HELLO's fixed count, which a 1.0.0 client refuses, and the catalogue
hash, which decides whether two clients exchange anything at all. So
`ScoreSync.Carries(trackId)` is true for the fourteen and false for those three;
`ScoreSharing` builds contexts only for the fourteen, and its `GetView`
returns nothing for a finished course it does not carry, so
`SoloRecords.GetView` shows that course's saved board instead (`scope="local"`,
`unshared=true`: "Saved on this computer | Not shared with other players
yet"). A best on one of them is placed on that saved board
(`Highscores.FinishPlacement`, `placement.own=true`: "#1 of 1 on your own
board"). Measured with the released 1.0.0 files against this build: both greet
with the same HELLO (catalogue hash `98CE7E58`) and each learns the other's
rows on the fourteen boards. Carrying their boards needs a message of its
own that 1.0.0 ignores; that is not designed.

- `ScoreDiscovery.Read` validates an entire bounded cached roster using display
  indices, not local send-channel IDs. Missing/secret/partial data stays pending.
  It neither joins channels nor changes native selection.
- `ScoreDiscovery.ReadGroup` reads complete native group names, preserves full
  Forever surnames/UTF-8, deduplicates and rechecks membership. It makes no joins,
  selection changes or sends. Its40-member read bound is not a racing capacity.
- `ScoreSharing.RememberPeer` is called only after an accepted scoped incoming
  session control message. Configuring a name, an arbitrary score HELLO, a
  target, or the native friend list cannot introduce recipients.
- Discovery unions/deduplicates these sources. Last good channel/group snapshots
  survive partial data for at most30/15seconds. A complete empty/leave removes
  that source; pending data is not treated as an authoritative empty roster.
  Confirmed racing peers live30minutes in memory; accepted score traffic can
  renew an already admitted remembered peer. Receive/send check expiry before
  use, even if a race/combat has prevented the next idle scan. Remembered names
  are not persisted and do not alter score save schemas. Since 1.2.1 a partner
  who is known to have left is skipped by all of them ([above](#when-a-partner-logs-off)).
- `ScoreSync` owns readable versioned HELLO/digest, request, row, end and new-best
  packets. Full Forever names are preserved. Current contexts and registered
  kart IDs are validated. Canonical merges converge after duplicates/reordering.
- `ScoreSharing` owns `AzerothKartDB.communityScores`, independent from personal
  `highscores`. It seeds compatible personal bests silently and persists only
  actual changes. Future/malformed/replaced saves are preserved; local saving
  continues if community sharing is unavailable.
- One creation-time frame receives score events. Outgoing attempts are limited
  to one per second and 158 prefix-plus-payload bytes; sends pause during combat,
  chat restrictions and another Core lease, then observe two idle seconds.
  No race/probe hooks are removed. Prefix failures and send failures back off.
- The once-latched eligible finish queues publication. Receive/catch-up cannot
  emit a local achievement. UI rows and result text are reused; no per-tick UI
  allocation or message stream is added.

The integrated Warsong production UI pool is92frames/96textures/151fonts. Core and the score receiver
add two fixed frames outside that pool. Normal WoW SavedVariables saving remains
responsible for disk persistence; development/install scripts never read player
WTF data. No external service or Python database is contacted.

## Evidence

Focused real Lua5.1 checks cover codec/merge, native discovery doubles, mocked
multi-client automatic publication/catch-up, two simulated seconds for a new
best, quiet reload/replay, visible menu refresh, threshold notices, lease/rate
guards and protected saves. These do not establish native roster/delivery/FPS.
After installation, ordinary play can verify the path: both updated clients
enter the world, one finishes a race, and the other leaves Highscores open.
No repeated throughput probe or manual result exchange is needed.
