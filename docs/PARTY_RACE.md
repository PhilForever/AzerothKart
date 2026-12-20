# Party races (up to eight racers)

**Status (2026-12-20):** built on `claude/party-race` (merged into `main` on 2026-12-20), tested offline, and copied into the owner's live client on 2026-12-12. On 2026-12-19 the build loaded there and `/akart check` measured the realm ([evidence](evidence/2026-12-19-live-net-check.md)): the limits and the raid and guild channels are as assumed below. The same evening the owner and a friend ran **one race of two** over the party channel ([evidence](evidence/2026-12-19-first-party-race.md)): 108 reports sent, none refused, 103 received, and it "looked good". At that point three or more racers, the raid channel in a race, and every course but Mirage Raceway had not been run in the client. After that race the owner asked for changes to the Party Race screen (the Join button in the room window, the track and the kart shown and chosen as in single player) and for the command `/azkart`; those were built and tested offline, and came into the owner's live client on 2026-12-20 with the version 1.0.0 package ([the release record](RELEASE.md#release-100-the-owners-decision-2026-12-20)). That night he opened the new screen in a party of two: the other player's room was listed inside the room window with its Join button, and the track and the kart showed as tiles ([evidence](evidence/2026-12-20-release-1.0.0-in-the-client.md)). His saved file, read later that day, holds **nine more races of two from that night, on nine other courses**, several in a row in one room, with no send refused and no report rejected ([evidence](evidence/2026-12-20-party-races-and-score-exchange.md)); the log does not name the build, which was 1.0.0 if the game had been restarted after the install. Still untried in the client: three or more racers, a raid, a racer leaving mid-race, and Darnassus, Orgrimmar, Scarlet Graveyard and Scarlet Library in a party race. Every claim below about the client or the realm is an expectation until [the first live test](#first-live-test) has been done. Decision record: [ADR 0024](adr/0024-party-races-over-the-group-channel.md).

## What a player does

1. Be in a party (up to 5) or a raid (up to 8) with friends who have the same version of Azeroth Kart.
2. `/azkart`, **Multiplayer**. The screen shows the track and your kart as single player does: a picture, the name, a line of detail. Clicking the track opens the **Choose a Track** screen (**Use This Track** comes back); clicking the kart opens the garage (**Done** comes back). One player clicks **Open Room**.
3. Everyone else sees a line in chat ("… opened a race room on …") and the room in the room window on the right: whose room it is, its track and racers, and a **Join** button beside it. One click.
4. In the room the host can still change the track, and every racer their kart until they click **Ready** (which loads the room's track; the room's record is the kart raced and the one the others see). The host clicks **Start Race**. Racers who are not ready sit that race out and are in for the next.
5. A four-second countdown on the start line (hold W or Up to pull away at GO), then the race. Up to seven other karts are drawn with their names; the corner shows the place "3rd of 6".
6. Stop or Esc ends your own run; you stay in the room. Results list every racer by reported time. The host clicks **Next Race** (optionally on another track); everyone is back in the lobby.

Nobody types a name or a code. The old two-player mode (by name and code, without a group) is still there: the **Two-player duel by name** button on the party screen.

The command is `/azkart` since 2026-12-19 (the owner's choice: easier to say). `/akart`, the command before it, and `/azerothkart` still open the same thing, so older notes that say `/akart` remain right.

Pictures (a layout review with stand-in fonts, not screenshots): [party-race-review.png](art/ui/party-race-review.png).

## Why the old mode stopped after ten seconds

The client gives every addon-message prefix an allowance: ten messages at once, one more each second, on every chat type; a send past it is refused (`Enum.SendAddonMessageResult.AddonMessageThrottle`). The two-player race sent two position messages a second on one prefix, so the allowance was gone after exactly ten seconds: the aborts at 9.58 s and 10.10 s on 2026-10-29 ([evidence](evidence/2026-10-29-native-throttle.md)). The same limit applies to whispers on the live realms. And a whispered pair cannot become five players.

## How it works

**The channel.** Logged addon messages to the group (`C_ChatInfo.SendAddonMessageLogged(prefix, text, "PARTY")`, `"RAID"` in a raid), received as `CHAT_MSG_ADDON_LOGGED`. One send reaches everyone in the group. No chat channel is joined, nothing is shown in chat.

**Staying under the allowance** ([Throttle.lua](../addon/AzerothKart/Throttle.lua)). Each prefix has its own allowance, so a race's reports go out over four prefixes in turn (`AZKRL1A` to `AZKRL1D`), and the room's messages over a fifth (`AZKROOM1`). The addon keeps its own smaller allowance for each (8 at once, 0.9 a second) and only sends when that has a message left, so the client is never asked for more than it gives. If the client refuses anyway (a realm with other numbers), that prefix waits two seconds and every prefix slows down; the race goes on with fewer reports. Total while racing: at most 3.6 reports a second from each racer, about 300 bytes a second counted the way ChatThrottleLib counts.

**A report** ([Telemetry.lua](../addon/AzerothKart/Telemetry.lua)) is 36 characters: the kart's whole driving state at one race tick (position, heading, speed, steering, slip, drift and boost counters) and the keys held. One goes out at least every 24 ticks (0.4 s), and sooner (never within 10 ticks) when the steering or drift keys change.

**Drawing the others** ([Ghost.lua](../addon/AzerothKart/Ghost.lua)). Every client's tick 0 is the same GO, so a receiver continues each report with the real Physics up to its own tick: throttle, brake and drift as reported; steering held ten ticks then released (a drift in progress keeps it); and a look 0.6 s ahead that steers for the open side before a wall or the road's edge. When the next report disagrees, the difference in position and speed is an offset that settles like a damped spring (0.07 s, at most 4.5 units a tick), so a kart glides to where it should be; only a difference of more than 200 units (six kart lengths) is a jump. A kart changing floors glides too.

At a wall: a ghost that meets one at a slant turns along it and drives on for half a second, as a driver steers off a wall; one that meets it head on stands there until the next report. A kart reported touching a wall is continued the same way. A wall contact is the one costly physics step, so a ghost takes at most three per report. After 90 ticks without a report a ghost stands, after 150 it is shown faded, after 8 seconds as lost.

**The room** ([RoomProtocol.lua](../addon/AzerothKart/RoomProtocol.lua), [Room.lua](../addon/AzerothKart/Room.lua)). Four kinds of message, nothing acknowledged or retried: every notice repeats all its sender knows.

| Kind | From | Says | When |
|---|---|---|---|
| H | host | room code, round, phase, track, and each racer (a 4-character hash of the name, kart, ready/racing/ended) | every 2.5 s in the lobby (5 s while racing), sooner on a change |
| M | member | its own hash, kart, ready; after a race its own result | every 4 s in the lobby (3 s in results), sooner on a change |
| S | host | the track, a seed, milliseconds until GO from the moment the server relays it, the start line in order | three times, 0.5 s apart |
| X | anyone | leaving; from the host: the room is closed | once |

The sender's name comes from the client's event, never from the text. A member is in when the host's notice lists it. A racer leaving or lost, the host included, never ends the race for the others.

**The start.** The host's Start names GO four seconds ahead. Each client measures its own latency from its own messages coming back from the group, and turns "milliseconds until GO" into its own clock; of the three starts it keeps the earliest estimate. Offline the clients' GO agree within the channel's jitter (tens of milliseconds).

**The race** ([PartyRace.lua](../addon/AzerothKart/PartyRace.lua)). Each client simulates only its own kart. Its tick is time since GO: a slow frame is caught up (12 ticks a frame, up to 3 s behind), never dropped, so everyone's tick N is the same moment. The start line is one row across the road through the spawn, every place equally far from the first gate, spaced up to 18 units (closer where the road is narrow: at least 10 for eight racers on every course). Karts do not collide.

**Results** are each racer's own report (its final report, repeated three times, and its notices afterwards): finished racers by ticks, equal ticks share a place; then racers still out; then stopped or lost. Nothing verifies a time. A party race writes no solo high score.

**In the client** ([GroupRace.lua](../addon/AzerothKart/GroupRace.lua)) is the only file that touches the WoW API for all of this: its own frame for events and updates, Core's network lease while in a room (the two-player session, the probes and the score exchange stand back), plain-value and channel checks on everything received, and a flood bound.

## Measured offline

With the real Physics and a test driver that follows each course's way round, decides its keys seven to ten times a second and drifts through long turns (three different drivers per course, a minute each). On the Scarlet sprints and Warsong Gulch the driver follows a few points per corridor, cuts corners and scrapes walls (a fifth of the time in the Library and the Cathedral), as a new player does. Scarlet Armory is left out: this driver gets stuck there. Units are world units; a kart is about 30 long and drives 200 a second. "Delay" is the time a report takes from one racer to another: a fixed part plus a random part.

**How far a drawn kart is from where that kart really is** (average / 95th percentile):

| Courses | 60 ms + up to 30 | 150 ms + up to 80 | 350 ms + up to 100 |
|---|---|---|---|
| Mirage Raceway, Alterac Valley | 3 to 4 / 9 to 12 | 6 / 16 to 18 | 12 / 32 to 34 |
| The six cities, Arathi Basin | 4 to 5 / 12 to 18 | 7 to 9 / 20 to 26 | 14 to 18 / 37 to 43 |
| Warsong Gulch, Scarlet Cathedral | 7 / 22 to 24 | 11 / 32 to 39 | 21 to 22 / 51 to 69 |
| Scarlet Graveyard, Scarlet Library | 9 to 10 / 40 | 15 to 17 / 62 | 30 / 95 to 99 |

The display it replaces (the two-snapshot forecast, on the same drives of five of the courses, 150 ms + up to 80): 9 to 30 on average at the two position messages a second it was built for, which the client refuses after ten seconds; 18 to 81 at the one a second the throttle recovery falls back to. The new display on those five: 6 to 8.

| What | Result |
|---|---|
| Largest change of a drawn kart's speed in one tick | under 8 units a tick² on every course and delay above; no jump in about an hour and a half of simulated racing |
| Drawn speed changes, 95% | 0.5 to 1.0 units a tick² at 150 ms (the old forecast at two messages a second: 0.5 to 2.2) |
| Cost of one ghost | 19 to 84 µs a tick on average, under 3 ms in its worst tick (build machine, Lua 5.1; not the client) |
| Five full clients, a Stormwind race | 869 messages in 81 s, none refused by the documented throttle |
| Eight full clients on the RAID channel, 27 s | 575 messages, none refused |
| GO across clients, three starts, 30 ms jitter | within 47 ms |
| A channel that loses 20% of the room's notices | all six racers listed and ready; at least five of six hear a start |

The 150 ms row for seven courses is printed by `tests/test_ghost.lua` every run; the other delays and the old forecast were measured with that test's driver, reports and delivery in a scratch script, not kept in the repository.

## Limits, and what is not verified

- **Measured in the client once (2026-12-19, one client, [evidence](evidence/2026-12-19-live-net-check.md)):** ten messages per prefix at once and about one a second, each prefix with its own allowance; the raid and guild channels accept logged addon messages; a message comes back in about 150 ms by whisper (58 to 233) and about 240 ms over raid and guild. **One race of two on 2026-12-19 ([evidence](evidence/2026-12-19-first-party-race.md)):** room, start and a full race over the party channel with no refused send. **Still not run:** three or more racers, a race over the raid channel, the other courses, a racer leaving, a second round; and nothing yet measures GO agreement between clients or how far a kart is moved at each report.
- **Delay.** The two-client windows of October measured about 700 ms for a whispered message and its acknowledgement on the beta servers ([AKT723](evidence/2026-10-21-akt723-network-window.md)), so about 350 ms each way. If the live realms are the same, expect the right-hand column above: opponents half a kart length from where they really are on average and more than a length at worst moments on the open courses, a length on average in the Scarlet corridors. The check's "came back in … ms" is the figure to read: a message from one racer to another takes about that long.
- **Corridors and walls.** Between reports a ghost is a guess. Where the way turns sharply between walls (the Scarlet sprints above all), the guess is wrong more often and by more; the kart then glides back. Nothing is known about a driver's keys for up to 0.4 s plus the delay.
- **Four prefixes for one stream** uses the per-prefix allowance as designed, but it is a deliberate spread. If Blizzard counts differently on Forever, the addon slows down by itself and the karts are drawn less exactly; the race still runs.
- A client that stalls longer than three seconds loses race time, and is then drawn ahead of where it is by that much for the rest of the race.
- Leaving the world (a loading screen) leaves the room.
- Times are self-reported. A modified client can report anything.
- Combat ends the racer's own run ("Game interrupted by combat", as in solo); the racer stays in the room and the others race on.
- City circuits: one physics step against a wall costs 1.2 to 1.7 ms in the offline benchmark (7 to 21 µs on open road; Lua 5.1 on the build machine, not the client). A ghost takes at most one such step per wall contact; the player's own kart takes one per tick while it scrapes along a wall, as in solo.

## Diagnostics

- `/azkart party`: group, room, messages sent/accepted/throttled/refused, echo latency, the last log line.
- `/azkart check`: [NetCheck.lua](../addon/AzerothKart/NetCheck.lua). Thirteen seconds; needs no group. Prints and saves (`AzerothKartDB.netCheck`): messages a prefix may send at once and per second, whether a second prefix has its own allowance, echo latency, the name the channel gives the character, and whether the group and guild channels accept addon messages.
- `AzerothKartDB.groupLog`: the last 160 events (room opened/joined, start heard with latency, GO with lateness, how each run ended with report counts, throttles, refusals, identity differences). Written when the client saves variables (`/reload` or logout).

## First live test

Two players are enough to start; five are the goal.

1. Everyone installs the same build and logs in. Each types `/azkart check`, waits for "Saved", then `/reload`. (This alone tells us the realm's real limits.)
2. Form a party. Everyone: `/azkart`, Multiplayer. One: Open Room. The others: Join. Check that every name appears.
3. Ready, Start. Drive a full race on Mirage Raceway. Watch: do the other karts move smoothly, do they jump, does anyone see "(lost)"?
4. Next Race on a city circuit. One racer presses Esc mid-race; the others should race on and see "Did not finish".
5. Convert to a raid, add up to eight, repeat.
6. Everyone: `/azkart party` (note the "throttled" and "refused" counts), then `/reload`.

Afterwards the saved variables of one machine (`WTF/Account/<account>/SavedVariables/AzerothKart.lua`) hold `netCheck` and `groupLog`; those two tables answer most questions.

## Files and tests

| File | What | Test |
|---|---|---|
| `Throttle.lua` | a sender's own allowance per prefix; learns from refusals | `test_throttle` |
| `Telemetry.lua` | the 36-character report; when one is due | `test_telemetry` |
| `Ghost.lua` | another racer between its reports | `test_ghost` |
| `RoomProtocol.lua`, `Room.lua` | the room's messages and state | `test_room_protocol`, `test_room` |
| `PartyRace.lua` | one client's race; the start line | `test_party_race` |
| `GroupRace.lua` | the client adapter | `test_group_race` (five and eight fully loaded clients) |
| `NetCheck.lua` | `/azkart check` | `test_net_check` |
| `UI.lua`, `Menu.lua` | party actions, seven pooled racers, the Party Race screen, place of N, results for eight | `test_ui`, `test_menu`, `scripts/preview_ui.py --check` |

Object budget: 121 frames / 233 textures / 232 font strings → 133 / 240 / 283 with the party race, → **134 / 247 / 295** with the Party Race screen's track and kart tiles and its listed rooms (2026-12-19), all created with the window.
