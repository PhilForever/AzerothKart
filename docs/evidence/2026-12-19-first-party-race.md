# First party race in the live client — 2026-12-19

The owner and one friend raced once on the live realm (client build 71542, installed runtime `47e8bdb`): a party of two, Mirage Raceway, three laps. Sources: the host's `groupLog` in his saved file (`_forever_\WTF\Account\<account>\SavedVariables\AzerothKart.lua`), read by Claude on 2026-12-19 at about 23:00 CET, and the owner's words afterwards: **"done, looked good tbh"**. The friend's file was not read.

## The host's log, whole

```
187186.05 hosting 1HMQ on mirage_raceway (PARTY of 2)
187203.37 start: 2 racers, latency 70 ms
187207.37 GO: 2 racers on mirage_raceway, slot 1, 2 ms late
187237.80 run finished: 1825 ticks, 3 laps; reports sent 108, received 103, rejected 0; throttled 0; rtt 83 ms
187280.60 room closed: world
```

The first number is the client's clock in seconds. "latency" is half the fastest round trip of the host's own group messages so far; "rtt" is that fastest round trip at the end of the run.

## What it shows

- **A room over the party channel worked end to end once**: opened, joined by the friend (two racers at the start), started, raced, closed by the reload.
- **No send was refused in a whole race.** 108 reports in 30.4 seconds (3.55 a second) with `throttled 0`. The two-peer mode stopped after ten seconds on this limit.
- **The friend's reports arrived and were all usable**: 103 received, none rejected (none out of order, out of bounds or for another room).
- **Race time was kept**: 1,825 ticks are 30.42 seconds; GO to finish on the client's clock was 30.43 seconds.
- **The start**: four seconds from Start to GO; the host's GO fired 2 ms after the agreed moment. The start used a latency of 70 ms from the lobby's few samples; by the end the fastest round trip was 83 ms (about 41 ms each way).
- **The old score channel was left**: the character's chat settings, written at that logout, no longer list `AzerothKartScores` (they did on 2026-12-05).
- The owner's impression of the other kart: "looked good".

## What it does not show

- The friend's side: their log, how far apart the two clients' GO were, whether both saw the same result.
- More than two racers; a race over the raid channel; a city, a dungeon or Warsong; a racer leaving mid-race; a second round.
- Any number for smoothness: the log does not record how far a kart was moved at each report. That is the measurement to add before the five-player test.
- Loss: the friend's sent count is unknown, so 103 received cannot be turned into a rate.

One race of two is a first pass, not acceptance for five or eight.
