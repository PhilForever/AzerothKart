# Nine more party races of two, and a time that crossed between clients — 2026-12-20

Source: the owner's saved file in the live Forever client (`_forever_\WTF\Account\<account>\SavedVariables\AzerothKart.lua`, written by the client at 13:53 CET on 2026-12-20), read by Claude an hour later. He did not ask for this read: he asked whether times reach other players' boards, and the file is where the answer is. Character names are left out.

## The host's log after the first race of 2026-12-19, whole

```
196553.98 hosting U7M1 on alterac_valley (PARTY of 2)
196577.75 start: 2 racers, latency 116 ms
196581.75 GO: 2 racers on alterac_valley, slot 2, 2 ms late
196620.67 run finished: 2335 ticks, 1 laps; reports sent 135, received 145, rejected 0; throttled 0; rtt 50 ms
196646.86 start: 1 racers, latency 86 ms
196650.87 GO: 1 racers on scarlet_cathedral, slot 1, 8 ms late
196654.58 run stopped: stopped
196654.58 run stopped: 222 ticks, 0 laps; reports sent 10, received 0, rejected 0; throttled 0; rtt 66 ms
196665.54 room closed: left
196670.55 hosting NAND on scarlet_cathedral (PARTY of 2)
196680.21 start: 2 racers, latency 50 ms
196684.21 GO: 2 racers on scarlet_cathedral, slot 1, 6 ms late
196701.43 run finished: 1033 ticks, 1 laps; reports sent 59, received 57, rejected 0; throttled 0; rtt 50 ms
196720.33 start: 2 racers, latency 109 ms
196724.34 GO: 2 racers on thunder_bluff_skyway, slot 1, 4 ms late
196808.15 run finished: 5029 ticks, 3 laps; reports sent 287, received 279, rejected 0; throttled 0; rtt 66 ms
196843.04 start: 2 racers, latency 79 ms
196847.04 GO: 2 racers on arathi_basin, slot 1, 1 ms late
196923.62 run finished: 4595 ticks, 3 laps; reports sent 294, received 263, rejected 0; throttled 0; rtt 65 ms
196930.96 room closed: left
197275.62 hosting VSDL on warsong_gulch (PARTY of 2)
197283.26 start: 2 racers, latency 54 ms
197287.27 GO: 2 racers on warsong_gulch, slot 1, 7 ms late
197375.61 run finished: 5301 ticks, 3 laps; reports sent 324, received 280, rejected 0; throttled 0; rtt 43 ms
197400.17 start: 2 racers, latency 62 ms
197404.17 GO: 2 racers on scarlet_armory, slot 2, 0 ms late
197427.31 run finished: 1388 ticks, 1 laps; reports sent 79, received 77, rejected 0; throttled 0; rtt 52 ms
197460.29 start: 2 racers, latency 115 ms
197464.30 GO: 2 racers on undercity_slime, slot 1, 7 ms late
197543.49 run finished: 4752 ticks, 3 laps; reports sent 276, received 261, rejected 0; throttled 0; rtt 74 ms
197565.68 start: 2 racers, latency 112 ms
197569.68 GO: 2 racers on ironforge_gp, slot 2, 5 ms late
197674.22 run finished: 6272 ticks, 3 laps; reports sent 386, received 359, rejected 0; throttled 0; rtt 33 ms
197698.60 start: 2 racers, latency 75 ms
197702.60 GO: 2 racers on stormwind_city, slot 2, 0 ms late
197764.09 run finished: 3689 ticks, 3 laps; reports sent 211, received 205, rejected 0; throttled 0; rtt 59 ms
197784.70 room closed: left
```

## What it shows about party races

- **Nine completed races of two over the party channel, on nine courses**: Alterac Valley, Scarlet Cathedral, Thunder Bluff, Arathi Basin, Warsong Gulch, Scarlet Armory, Undercity, Ironforge and Stormwind. With Mirage Raceway on 2026-12-19 that is ten of the fourteen; Darnassus, Orgrimmar, Scarlet Graveyard and Scarlet Library are not in the log.
- **Several races in one room.** The second room ran three in a row and the third five, each on another course: the host's Next Race works repeatedly.
- **No send was refused and no report rejected in any of them**: `throttled 0` and `rejected 0` on every line; 3.4 to 3.8 reports a second for up to 104.5 seconds (Ironforge: 386 sent).
- **The start**: four seconds from Start to GO each time; the host's GO fired 0 to 8 ms after the agreed moment. Fastest round trip 33 to 74 ms.
- **A start with one racer** (the first room, Scarlet Cathedral): the other racer was not in that round; the host stopped after 3.7 seconds and left the room.

**When:** between about 01:20 and 01:55 CET on 2026-12-20. The log's clock is the computer's uptime; the wall time is worked out from the first race's time and from two solo finishes (below) that fall in a pause between rooms. **Which build:** the log does not say. The version 1.0.0 package had been copied into the client at 01:04 CET and loads only after a full restart of the game; his screenshots of the same night show 1.0.0 running. If the game had been restarted before these races, his client ran them on 1.0.0; the other client's build is unknown either way. No message changed between `47e8bdb` and 1.0.0, so the two builds race together.

## A time crossed between two clients

His saved board of shared times (`communityScores`) holds two rows for Scarlet Library: his own (24.33 s, finished 01:42:32 CET) and **the other player's** (44.88 s, Goblin Mortar Trike, finished 01:41:22 CET). Both are solo runs; party race times are not saved to these boards. The other player's row can only have come from the other client: **the first evidence in the live game that the exchange of times delivers.** The two were in a party, so the route was the paced whisper exchange between group members ([how partners are found](../adr/0024-party-races-over-the-group-channel.md), [the exchange itself](../AUTOMATIC_SCORES.md)).

His Stormwind board holds his own row only (51.98 s), as his results screen said: "#1 of 1 in known shared scores".

## What it does not show

- Which message brought the row (a new best pushed at once, or the catch-up), and how long it took.
- The other client's board: whether his times arrived there.
- A time passed on through a third client, the guild notice as a way of finding partners, a raid, or a group above the 32-partner limit, where the present build stops sharing altogether.
- Three or more racers in a race, the raid channel in a race, a racer leaving mid-race, how the other kart looked (his words about this night are about the pictures: "The compression worked good").
