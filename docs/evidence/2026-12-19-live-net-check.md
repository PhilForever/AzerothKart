# First live-client result for party races: `/akart check` — 2026-12-19

The owner enabled the installed build (runtime `47e8bdb`, [installed 2026-12-12](../handoffs/claude-latest.md)) on a live WoW Forever character, typed `/akart check`, waited for "Saved" and reloaded. Claude read the result from the client's saved file, `_forever_\WTF\Account\<account>\SavedVariables\AzerothKart.lua` (`netCheck`), on 2026-12-19 at about 21:35 CET. One client, one run, thirteen seconds. The character's name is left out here.

## What the client recorded

| Field | Value | Meaning |
|---|---|---|
| `build`, `interface` | 71542, 16001 | the live client of that day |
| `reason`, `seconds` | `complete`, 13.004 | the check ran to its end |
| `registration` | `0,0` | both check prefixes registered |
| `burstCodes` | `0,0,0,0,0,0,0,0,0,0,3,3,3,3` | ten sends at once accepted on one prefix, the next four refused with `AddonMessageThrottle` |
| `refillAccepted` / `refillSeconds`, `refillPerSecond` | 10 / 10, 1.06 | the allowance comes back at about one a second |
| `otherPrefixCode` | 0 | a second prefix was accepted while the first was spent: each prefix has its own allowance |
| `whisperEchoes`, `whisperRttMS` | 21; min 58, median 153, max 233 | every accepted message to oneself came back; in 58 to 233 ms |
| `group` | route `RAID`, code 0, back in 241 ms | he was in a raid; the raid channel accepted a logged addon message and returned it |
| `guild` | route `GUILD`, code 0, back in 240 ms | the guild channel did the same |
| sender names | the channels' sender equals the client's own full name | no identity adoption was needed |
| `restricted`, `lockdown` | true, false | the realm restricts chat lines posted by addons; hidden addon messages to whisper, raid and guild passed all the same |

## What this shows

- **The build loads and runs in the live client**: Core, the slash command and `NetCheck` worked for thirteen seconds and saved. Nothing else of it has been exercised there.
- **The client's limits are the documented ones** on the live realm: ten per prefix at once, about one a second, per prefix. The addon's own allowance (8 at once, 0.9 a second per prefix) is below both, so **no constant was changed**.
- **The route party races use works for sending**: the raid channel accepts logged addon messages and echoes them. So does the guild channel the score beacon uses.
- **Delay**: about 150 ms for a whisper (58 to 233), about 240 ms for the one raid and the one guild message. October's beta windows had about 350 ms each way.

With that delay, the offline simulation ([method](../PARTY_RACE.md#measured-offline); thirteen courses, three drivers each) draws another kart this far from its real place, average / 95th percentile in world units (a kart is about 30 long):

| Delay modelled | Raceway, Alterac | Cities, Arathi | Warsong, Cathedral | Graveyard, Library |
|---|---|---|---|---|
| 58 to 233 ms (the whispers) | 5.0 / 15 | 6.7 / 20 | 9.7 / 32 | 13 / 54 |
| 150 to 250 ms (the raid and guild samples) | 6.2 / 18 | 8.3 / 24 | 12 / 36 | 17 / 64 |

No jump in either. These rows are simulation fed with the measured delay, not a measurement of karts in the client.

## What it does not show

- Delivery to **another** client: every figure is the sender's own echo.
- A room, a start, GO agreement between clients, a race, how the other karts look, results.
- The party channel (he was in a raid), more than one sample on the group channel, other times of day, other regions.
- Whether the score beacon and the whisper exchange deliver scores.

The next step is unchanged: the [first live test](../PARTY_RACE.md#first-live-test) with at least one friend, then `groupLog` from the same saved file.
