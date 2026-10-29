# Native race abort and remote jitter — 2026-10-29

Owner screenshots from installed runtimeaa9ed46 establish failure on Forever
1.60.1/build70532/interface16001/Camelot:

- Mirage: race stopped at10.100s/tick606, one lap completed, next North.
- Arathi: stopped at9.583s/tick575, first lap/next Stables.
- Both Print Probe reports say send_throttled, zero dropped seconds and zero
  hitch frames; callback cadence about100Hz. Peer visibly stutters.

The old LiveRace.update closes on its first known native throttle, matching
the observed abrupt DNF. Screenshots do not reveal the raw native result or
prove its quota scope. The old asymmetric DATA/ACK probe is not sustained
bidirectional race-capacity evidence. ScoreSharing yields to SessionTransport;
activity by other installed addons during these races is unmeasured.

## Repair and actual offline evidence

Known live-snapshot throttles charge/discard the refused current snapshot,
keep local simulation running and reduce output500→1000→2000ms. Global native
cooldown and reduced live cadence survive room/rematch. Refused snapshots are
never replayed; terminal repetition counts accepted sends only. Actual5s peer
silence/frozen progress, permanent failure, unknown results and throws retain
their stop behavior. The2calls/158prefix-plus-payload bytes per rolling second
ceiling stays in force. No packet/physics/map version change.

Peer display uses its source-stamp interval, independent of local send rate.
Forecast horizon includes transit estimate and jitter, capped2500ms/151points;
stale motion freezes despite clock uncertainty. No extra receive buffer or
new widgets. Prediction does not modify authoritative simulation/progress.

Executed Lua5.1 replay: the measured2Hz variable250..550ms transit segment
previously held36frames and reached40units peak error; repaired replay has
zero held frames/zero peak error for the same straight motion. Actual UI mocks
also cover1Hz jitter and0.5Hz/350ms transit, copied state, unchanged widget
counts and stale boundaries. Existing bounded braking/yaw checks pass. These
are synthetic/offline values, not native latency/FPS or proof of smooth turns.
Fast turns can alias at0.5Hz; arbitrary gaps can exhaust the bounded forecast.

## Short next client check — NOT RUN on repaired source

1. Both racers install the matching repaired build and `/reload`. Keep the
   normal Host/Join/Ready/Start flow; no separate probe command is needed.
2. Complete one Mirage race, including turns, well beyond the old10s abort.
   Passing a gate should be silent; countdown/results sounds remain enabled.
3. Confirm neither local race ends on a temporary native throttle, both reach
   results and Play Again retains the same players. Note visible peer freezes
   or inaccurate turns, if any. A genuine disconnect still ends the session.
4. Each racer clicks Print Probe once afterward and shares its two new net
   lines. They include lifetime attempts/outcomes, last native code, sticky
   throttle code/time, local interval and peer/sample ages. Acceptance alone
   is not delivery. cooldownUntilMS/throttleAtMS are local clock times, not UTC.

Native sustainable throughput, repaired finish/rematch and visual smoothness
remain pending. No eight-player, reconnect or release acceptance is implied.
