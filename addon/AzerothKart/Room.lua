-- A party race room: who is in, who is ready, when the race starts and how
-- each racer's run ended. Pure Lua: explicit clocks (seconds), decoded
-- RoomProtocol messages in, messages to send out; no WoW API, no transport.
--
-- The host's notices carry the room: its course, phase and racers. A member
-- joins by sending its own notice with the room's code, and is in when the
-- host lists it. Nothing is acknowledged or retried: every notice repeats the
-- whole of what its sender knows, so one that is lost or refused is replaced
-- by the next. The host starts the race for the racers that are ready; the
-- start says how long until GO, and each client turns that into its own
-- clock with its own latency (Room.setLatency).
--
-- A racer leaving, or lost, never ends the race for the others, the host
-- included: every client runs its own race and reports its own result. The
-- results are reports, not agreed facts.
local _, namespace = ...
local Room = {
    MAX_RACERS=8,
    HOST_BEACON=2.5,         -- seconds between the host's notices in the lobby
    HOST_BEACON_RACING=5,    -- and while its race runs
    MEMBER_BEACON=4,         -- between a member's notices in the lobby
    RESULT_BEACON=3,         -- between anyone's notices after their race
    MIN_GAP=0.6,             -- between two notices of one sender at the least
    MEMBER_TIMEOUT=13,       -- a lobby member unheard this long is dropped
    HOST_TIMEOUT=13,         -- a host unheard this long has gone
    RACER_TIMEOUT=8,         -- a racer unheard this long in a race is lost
    ADMIT_TIMEOUT=9,         -- a join the host never lists gives up
    COUNTDOWN=4,             -- seconds from the host's Start to GO
    START_SENDS=3,           -- the start is sent this often,
    START_GAP=0.5,           -- this far apart
    NEXT_GRACE=20,           -- the host may move on this long after its own finish
    LEAVE_SECONDS=1.5,       -- a leaving notice is tried this long
}
local Protocol
local rooms = setmetatable({}, {__mode="k"})

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function protocol(modules)
    local p = type(modules) == "table" and modules.RoomProtocol or (namespace and namespace.RoomProtocol) or Protocol
    if type(p) ~= "table" or type(p.hash) ~= "function" or type(p.nameKey) ~= "function" then return nil end
    return p
end

local function courseOK(p, track)
    return type(track) == "table" and p.knowsTrack(track.id) and finite(track.version) and track.version >= 1
        and track.version <= 1295 and track.version % 1 == 0 and finite(track.physics) and track.physics >= 1
        and track.physics <= 1295 and track.physics % 1 == 0 and finite(track.laps) and track.laps >= 1
        and track.laps <= 9 and track.laps % 1 == 0
end

local function sameCourse(a, b)
    return a.id == b.id and a.version == b.version and a.physics == b.physics and a.laps == b.laps
end

local function identity(p, name, kartId)
    local key = p.nameKey(name)
    if not key or not p.knowsKart(kartId) then return nil end
    return {name=name, key=key, hash=p.hash(key), kartId=kartId, ready=false}
end

local function index(s)
    s.byHash = {}
    for _, racer in ipairs(s.racers) do s.byHash[racer.hash] = racer end
end

local function touch(s) s.dirty = true end

-- Open a room as its host. options: name, kartId, now, code (4 characters),
-- track {id, version, physics, laps}, modules {RoomProtocol}.
function Room.open(options)
    local o = options
    local p = type(o) == "table" and protocol(o.modules)
    if not p then return nil, "dependencies" end
    if not finite(o.now) or o.now < 0 then return nil, "clock" end
    if not p.roomOK(o.code) then return nil, "code" end
    local me = identity(p, o.name, o.kartId)
    if not me then return nil, "identity" end
    if not courseOK(p, o.track) then return nil, "track" end
    local s = {p=p, role="host", code=o.code, round=0, phase="lobby", me=me, host=me, now=o.now,
        track={id=o.track.id, version=o.track.version, physics=o.track.physics, laps=o.track.laps},
        racers={{hash=me.hash, key=me.key, name=me.name, kartId=me.kartId, ready=false, racing=false, ended=false,
            seenAt=o.now}},
        names={[me.hash]=me.name}, results={}, dirty=true, beaconAt=-math.huge, latency=0, admitted=true,
        hostSeenAt=o.now, counters={received=0, ignored=0, sent=0}}
    index(s)
    local token = {}
    rooms[token] = s
    return token
end

-- Join a room heard in the group. options: name, kartId, now, hostName, and
-- announce: the host's decoded notice (kind "H").
function Room.join(options)
    local o = options
    local p = type(o) == "table" and protocol(o.modules)
    if not p then return nil, "dependencies" end
    if not finite(o.now) or o.now < 0 then return nil, "clock" end
    local me = identity(p, o.name, o.kartId)
    if not me then return nil, "identity" end
    local hostKey = p.nameKey(o.hostName)
    local a = o.announce
    if not hostKey or hostKey == me.key or type(a) ~= "table" or a.kind ~= "H" or not p.roomOK(a.room) then
        return nil, "announce"
    end
    local track = {id=a.trackId, version=a.trackVersion, physics=a.physicsVersion, laps=a.laps}
    if not courseOK(p, track) then return nil, "track" end
    local s = {p=p, role="member", code=a.room, round=a.round, phase="lobby", me=me, now=o.now,
        host={name=o.hostName, key=hostKey, hash=p.hash(hostKey)}, track=track, racers={},
        names={[me.hash]=me.name}, results={}, dirty=true, beaconAt=-math.huge, latency=0, admitted=false,
        joinedAt=o.now, hostSeenAt=o.now, watching=a.phase ~= "lobby", counters={received=0, ignored=0, sent=0}}
    s.names[s.host.hash] = o.hostName
    if s.host.hash == me.hash then return nil, "identity" end
    for position, racer in ipairs(a.racers or {}) do
        s.racers[position] = {hash=racer.hash, kartId=racer.kartId, ready=racer.ready, racing=racer.racing,
            ended=racer.ended}
    end
    index(s)
    local token = {}
    rooms[token] = s
    return token
end

local function close(s, reason)
    if s.phase == "closed" then return end
    s.phase, s.reason, s.leaving, s.start = "closed", reason, nil, nil
end

local function clock(s, now)
    if not finite(now) or now < s.now then close(s, "clock"); return false end
    s.now = now
    return s.phase ~= "closed"
end

local function inGrid(s, hash)
    if not s.start then return nil end
    for slot, entry in ipairs(s.start.grid) do
        if entry.hash == hash then return slot end
    end
end

local better = {finished=4, stopped=3, interrupted=3, lost=1}
local function record(s, hash, result)
    if not inGrid(s, hash) or type(result) ~= "table" or not better[result.status] then return false end
    local old = s.results[hash]
    if old and better[old.status] >= better[result.status] then return false end
    s.results[hash] = {status=result.status, ticks=result.ticks or 0, completedLaps=result.completedLaps or 0,
        passed=result.passed or 0}
    local racer = s.byHash[hash]
    if racer then racer.ended = true end
    if s.role == "host" then touch(s) end
    return true
end

-- A new round begins in the lobby with nobody ready.
local function reset(s, round)
    s.round, s.phase, s.start, s.results, s.myResult, s.endedAt = round, "lobby", nil, {}, nil, nil
    s.me.ready, s.watching = false, false
    for _, racer in ipairs(s.racers) do racer.ready, racer.racing, racer.ended = false, false, false end
    touch(s)
end

local function hostReceive(s, now, key, name, m)
    local hash = s.p.hash(key)
    local racer = s.byHash[hash]
    if racer and racer.key ~= key then return false, "hash" end
    if m.kind == "X" then
        if not racer or racer == s.byHash[s.me.hash] then return false, "unknown" end
        if s.phase == "lobby" or not racer.racing then
            for position, entry in ipairs(s.racers) do
                if entry == racer then table.remove(s.racers, position); break end
            end
            index(s)
        else
            record(s, hash, {status="stopped", ticks=0})
            racer.ended, racer.left = true, true
        end
        touch(s)
        return true, "left"
    end
    if m.kind ~= "M" then return false, "kind" end
    if not racer then
        if #s.racers >= Room.MAX_RACERS then return false, "full" end
        racer = {hash=hash, key=key, name=name, kartId=m.kartId, ready=false, racing=false, ended=false}
        s.racers[#s.racers + 1] = racer
        s.byHash[hash] = racer
        s.names[hash] = name
        touch(s)
    end
    racer.seenAt, racer.left = now, nil
    if m.round ~= s.round then touch(s); return true, "behind" end
    if s.phase == "lobby" then
        if racer.kartId ~= m.kartId or racer.ready ~= m.ready then touch(s) end
        racer.kartId, racer.ready = m.kartId, m.ready
    end
    if m.result and racer.racing then record(s, hash, m.result) end
    return true
end

local function memberReceive(s, now, key, name, m)
    local hash = s.p.hash(key)
    if key ~= s.host.key then
        -- Another member: its name, and how it says its race ended.
        if m.kind == "M" then
            s.names[hash] = name
            if m.round == s.round and m.result then record(s, hash, m.result) end
            return true
        elseif m.kind == "X" then
            if s.phase == "racing" or s.phase == "results" then record(s, hash, {status="stopped", ticks=0}) end
            return true
        end
        return false, "not_host" -- only the room's host starts or describes it
    end
    s.hostSeenAt, s.hostGone = now, nil
    if m.kind == "X" then
        if s.phase == "racing" or s.phase == "results" then
            s.hostGone = true
            record(s, hash, {status="stopped", ticks=0})
            return true, "host_gone"
        end
        close(s, "host_left")
        return true, "closed"
    end
    if m.kind == "M" then
        -- The host's own result, reported as any racer's.
        if m.round == s.round and m.result then record(s, hash, m.result) end
        return true
    end
    local event
    if m.round ~= s.round then
        -- The host has moved on: whatever this client was doing in the old
        -- round is over.
        local was = s.phase
        reset(s, m.round)
        event = (was == "racing" or was == "countdown") and "abandoned" or "round"
    end
    if m.kind == "H" then
        local track = {id=m.trackId, version=m.trackVersion, physics=m.physicsVersion, laps=m.laps}
        if not sameCourse(track, s.track) then
            s.track = track
            if s.phase == "lobby" and s.me.ready then s.me.ready = false; touch(s) end
            event = event or "track"
        end
        local racers, listed = {}, false
        for position, entry in ipairs(m.racers) do
            local old = s.byHash[entry.hash]
            racers[position] = {hash=entry.hash, kartId=entry.kartId, ready=entry.ready, racing=entry.racing,
                ended=entry.ended, left=old and old.left}
            if entry.hash == s.me.hash then
                listed = true
                -- The host shows something else than this client last said.
                if s.phase == "lobby" and (entry.ready ~= s.me.ready or entry.kartId ~= s.me.kartId) then touch(s) end
            end
        end
        s.racers = racers
        index(s)
        if listed and not s.admitted then s.admitted = true; event = event or "admitted" end
        if not listed and s.admitted and s.phase == "lobby" then
            -- Dropped (unheard too long): say so again.
            s.admitted, s.joinedAt = false, now
            touch(s)
        end
        if s.phase == "lobby" then s.watching = m.phase ~= "lobby" end
        return true, event
    elseif m.kind == "S" then
        local track = {id=m.trackId, version=m.trackVersion, physics=m.physicsVersion, laps=m.laps}
        local estimate = now + m.leadMS / 1000 - s.latency
        if s.phase == "countdown" and s.start and s.start.seed == m.seed then
            -- A repeat: the earliest estimate is the least delayed one.
            if estimate < s.start.goAt then s.start.goAt = estimate end
            return true, event
        end
        if s.phase ~= "lobby" then return false, "phase" end
        local slot
        for position, entry in ipairs(m.grid) do
            if entry.hash == s.me.hash then slot = position end
        end
        if not slot or not s.me.ready or not sameCourse(track, s.track) then
            -- Not in this race (not ready in time, or readied for another course).
            s.watching = true
            if s.me.ready then s.me.ready = false; touch(s) end
            return true, event or "watching"
        end
        local grid = {}
        for position, entry in ipairs(m.grid) do grid[position] = {hash=entry.hash, kartId=entry.kartId} end
        s.start = {seed=m.seed, grid=grid, goAt=estimate, slot=slot}
        s.phase, s.watching, s.results, s.myResult = "countdown", false, {}, nil
        for _, racer in ipairs(s.racers) do racer.racing = inGrid(s, racer.hash) ~= nil; racer.ended = false end
        return true, "start"
    end
    return false, "kind"
end

-- A decoded message from `senderName` (the client's event names it). Returns
-- true and what happened ("start", "round", "abandoned", "track", "admitted",
-- "watching", "closed", "host_gone", "left", "behind") or false and why not.
function Room.receive(room, now, senderName, message)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    local key = s.p.nameKey(senderName)
    if not key or type(message) ~= "table" then return false, "invalid" end
    if key == s.me.key then return false, "own" end -- the group channel echoes every send
    if message.room ~= s.code then s.counters.ignored = s.counters.ignored + 1; return false, "other_room" end
    s.counters.received = s.counters.received + 1
    if s.role == "host" then return hostReceive(s, now, key, senderName, message) end
    return memberReceive(s, now, key, senderName, message)
end

-- Timeouts. Call often (every frame is fine).
function Room.tick(room, now)
    local s = rooms[room]
    if not s or not clock(s, now) then return false end
    if s.leaving and now - s.leaving.at >= Room.LEAVE_SECONDS then close(s, s.leaving.reason); return false end
    if s.role == "host" then
        local changed = false
        for position = #s.racers, 1, -1 do
            local racer = s.racers[position]
            if racer.hash ~= s.me.hash and racer.seenAt then
                local silent = now - racer.seenAt
                if (s.phase == "lobby" or not racer.racing) and silent > Room.MEMBER_TIMEOUT then
                    table.remove(s.racers, position)
                    changed = true
                elseif racer.racing and not racer.ended and (s.phase == "racing" or s.phase == "results")
                    and silent > Room.RACER_TIMEOUT then
                    record(s, racer.hash, {status="lost", ticks=0})
                    racer.ended = true
                end
            end
        end
        if changed then index(s); touch(s) end
    else
        if not s.admitted and s.phase == "lobby" and now - s.joinedAt > Room.ADMIT_TIMEOUT then
            close(s, "not_admitted"); return false
        end
        if now - s.hostSeenAt > Room.HOST_TIMEOUT then
            if s.phase == "racing" or s.phase == "results" then s.hostGone = true
            else close(s, "host_timeout"); return false end
        end
    end
    if (s.phase == "racing" or s.phase == "results") and s.start then
        -- Racers unheard in the race are lost for this client's results.
        for _, entry in ipairs(s.start.grid) do
            local heard = s.start.heard and s.start.heard[entry.hash]
            if entry.hash ~= s.me.hash and not s.results[entry.hash]
                and now - (heard or s.start.beganAt or now) > Room.RACER_TIMEOUT then
                record(s, entry.hash, {status="lost", ticks=0})
            end
        end
    end
    return true
end

-- A racer was heard in the race (a telemetry report arrived).
function Room.heard(room, now, hash)
    local s = rooms[room]
    if not s or not s.start or not inGrid(s, hash) then return false end
    s.start.heard = s.start.heard or {}
    s.start.heard[hash] = now
    local racer = s.byHash[hash]
    if racer then racer.seenAt = now end
    -- A racer counted lost that reports again is racing again.
    local result = s.results[hash]
    if result and result.status == "lost" then
        s.results[hash] = nil
        if racer then racer.ended = false end
        if s.role == "host" then touch(s) end
    end
    return true
end

function Room.setLatency(room, seconds)
    local s = rooms[room]
    if not s or not finite(seconds) then return false end
    s.latency = math.max(0, math.min(1, seconds))
    return true
end

-- The name a hash stands for, when the caller knows it (the group's roster).
function Room.name(room, name)
    local s = rooms[room]
    local key = s and s.p.nameKey(name)
    if not key then return false end
    local hash = s.p.hash(key)
    if not s.names[hash] then s.names[hash] = name end
    return true
end

function Room.setReady(room, now, ready)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if type(ready) ~= "boolean" then return false, "ready" end
    if s.phase ~= "lobby" or s.leaving then return false, "phase" end
    if s.role == "member" and (not s.admitted or s.watching) then return false, "phase" end
    if s.me.ready ~= ready then
        s.me.ready = ready
        if s.role == "host" then s.byHash[s.me.hash].ready = ready end
        touch(s)
    end
    return true
end

function Room.setKart(room, now, kartId)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if s.phase ~= "lobby" or s.me.ready then return false, "phase" end
    if not s.p.knowsKart(kartId) then return false, "kart" end
    if s.me.kartId ~= kartId then
        s.me.kartId = kartId
        if s.role == "host" then s.byHash[s.me.hash].kartId = kartId end
        touch(s)
    end
    return true
end

-- The host chooses the course in the lobby; everyone must ready again.
function Room.setTrack(room, now, track)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if s.role ~= "host" then return false, "host_only" end
    if s.phase ~= "lobby" or s.leaving then return false, "phase" end
    if not courseOK(s.p, track) then return false, "track" end
    if sameCourse(track, s.track) then return true end
    s.track = {id=track.id, version=track.version, physics=track.physics, laps=track.laps}
    s.me.ready = false
    for _, racer in ipairs(s.racers) do racer.ready = false end
    touch(s)
    return true
end

local function shuffle(list, seed)
    local state = seed % 2147483646 + 1
    for position = #list, 2, -1 do
        state = state * 16807 % 2147483647
        local other = state % position + 1
        list[position], list[other] = list[other], list[position]
    end
end

-- The host starts the race for every racer that is ready (itself included).
function Room.start(room, now, seed)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if s.role ~= "host" then return false, "host_only" end
    if s.phase ~= "lobby" or s.leaving then return false, "phase" end
    if not s.me.ready then return false, "not_ready" end
    if not finite(seed) or seed < 0 or seed % 1 ~= 0 then return false, "seed" end
    seed = seed % (s.p.MAX_SEED + 1)
    local grid = {}
    for _, racer in ipairs(s.racers) do
        racer.racing, racer.ended = racer.ready, false
        if racer.ready then grid[#grid + 1] = {hash=racer.hash, kartId=racer.kartId} end
    end
    shuffle(grid, seed)
    s.start = {seed=seed, grid=grid, goAt=now + Room.COUNTDOWN, sends=0, nextSendAt=now}
    s.start.slot = inGrid(s, s.me.hash)
    s.phase, s.results, s.myResult = "countdown", {}, nil
    touch(s)
    return true
end

-- GO has come on this client: its race runs.
function Room.begun(room, now)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if s.phase ~= "countdown" or not s.start then return false, "phase" end
    s.phase, s.start.beganAt = "racing", now
    s.me.ready = false
    for _, racer in ipairs(s.racers) do racer.ready = false end
    touch(s)
    return true
end

-- This client's own race ended. result: {status, ticks, completedLaps, passed}.
function Room.ended(room, now, result)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if (s.phase ~= "racing" and s.phase ~= "countdown") or not s.start then return false, "phase" end
    if type(result) ~= "table" or not better[result.status] or result.status == "lost" then return false, "result" end
    s.phase, s.endedAt = "results", now
    s.myResult = {status=result.status, ticks=result.ticks or 0, completedLaps=result.completedLaps or 0,
        passed=result.passed or 0}
    s.results[s.me.hash] = s.myResult
    local mine = s.byHash[s.me.hash]
    if mine then mine.ended = true end
    touch(s)
    return true
end

-- How another racer's run ended, from its own final report.
function Room.result(room, now, hash, result)
    local s = rooms[room]
    if not s or not clock(s, now) then return false end
    if hash == s.me.hash then return false end
    return record(s, hash, result)
end

local function allEnded(s)
    if not s.start then return false end
    for _, entry in ipairs(s.start.grid) do
        if not s.results[entry.hash] then return false end
    end
    return true
end

local function canNext(s, now)
    return s.role == "host" and s.phase == "results" and not s.leaving
        and (allEnded(s) or now - (s.endedAt or now) >= Room.NEXT_GRACE)
end

-- The host returns everyone to the lobby for another race, optionally on
-- another course.
function Room.nextRound(room, now, track)
    local s = rooms[room]
    if not s then return false, "room" end
    if not clock(s, now) then return false, "closed" end
    if s.role ~= "host" then return false, "host_only" end
    if not canNext(s, now) then return false, "phase" end
    if track ~= nil then
        if not courseOK(s.p, track) then return false, "track" end
        s.track = {id=track.id, version=track.version, physics=track.physics, laps=track.laps}
    end
    reset(s, (s.round + 1) % 36)
    s.beaconAt = -math.huge
    return true
end

-- Leave (a member) or close the room (the host). The notice is tried for
-- LEAVE_SECONDS; the room is closed for this client either way.
function Room.leave(room, now, reason)
    local s = rooms[room]
    if not s then return false, "room" end
    if s.phase == "closed" then return false, "closed" end
    if finite(now) and now >= s.now then s.now = now end
    if s.leaving then return true end
    local wire = (reason == "combat" or reason == "world" or reason == "error") and reason
        or (s.role == "host" and "closed" or "left")
    s.leaving = {at=s.now, wire=wire, reason=reason or "left"}
    return true
end

local function hostNotice(s)
    local racers = {}
    for position, racer in ipairs(s.racers) do
        racers[position] = {hash=racer.hash, kartId=racer.kartId, ready=racer.ready == true,
            racing=racer.racing == true, ended=racer.ended == true}
    end
    return {kind="H", room=s.code, round=s.round, phase=s.phase, trackId=s.track.id, trackVersion=s.track.version,
        physicsVersion=s.track.physics, laps=s.track.laps, racers=racers}
end

-- The next message this client wants to send now, as a table for
-- RoomProtocol.encode, or nil. Nothing is queued: ask again after a refusal.
function Room.next(room, now)
    local s = rooms[room]
    if not s or not clock(s, now) then return nil end
    if s.leaving then
        if s.leaving.sent then return nil end
        return {kind="X", room=s.code, round=s.round, reason=s.leaving.wire}
    end
    if s.role == "host" and s.phase == "countdown" and s.start.sends < Room.START_SENDS and now >= s.start.nextSendAt then
        local lead = math.floor((s.start.goAt - now - s.latency) * 1000 + 0.5)
        if lead >= 0 and lead <= s.p.MAX_LEAD_MS then
            local grid = {}
            for position, entry in ipairs(s.start.grid) do grid[position] = {hash=entry.hash, kartId=entry.kartId} end
            return {kind="S", room=s.code, round=s.round, trackId=s.track.id, trackVersion=s.track.version,
                physicsVersion=s.track.physics, laps=s.track.laps, seed=s.start.seed, leadMS=lead, grid=grid}
        end
    end
    local since = now - s.beaconAt
    if since < Room.MIN_GAP then return nil end
    if s.role == "host" then
        local every = s.phase == "racing" and Room.HOST_BEACON_RACING
            or (s.phase == "results" and Room.RESULT_BEACON or Room.HOST_BEACON)
        if s.dirty or since >= every then return hostNotice(s) end
        -- Its own result goes out as a racer's notice, between the room's.
        if s.phase == "results" and s.myResult and now - (s.resultAt or -math.huge) >= Room.RESULT_BEACON then
            return {kind="M", room=s.code, round=s.round, hash=s.me.hash, kartId=s.me.kartId, ready=false, result={
                status=s.myResult.status, ticks=s.myResult.ticks, completedLaps=s.myResult.completedLaps,
                passed=s.myResult.passed}}
        end
        return nil
    end
    if s.phase == "racing" or s.phase == "countdown" then return nil end -- its reports speak for it
    local every = s.phase == "results" and Room.RESULT_BEACON or Room.MEMBER_BEACON
    if s.dirty or since >= every then
        return {kind="M", room=s.code, round=s.round, hash=s.me.hash, kartId=s.me.kartId, ready=s.me.ready == true,
            result=s.phase == "results" and s.myResult and s.myResult.status ~= "lost" and {
                status=s.myResult.status, ticks=s.myResult.ticks, completedLaps=s.myResult.completedLaps,
                passed=s.myResult.passed} or nil}
    end
    return nil
end

-- The client took `message` (Room.next) for sending.
function Room.sent(room, now, message)
    local s = rooms[room]
    if not s or type(message) ~= "table" then return false end
    if finite(now) and now >= s.now then s.now = now end
    s.counters.sent = s.counters.sent + 1
    if message.kind == "X" then
        if s.leaving then s.leaving.sent = true; close(s, s.leaving.reason) end
    elseif message.kind == "S" then
        if s.start then s.start.sends, s.start.nextSendAt = s.start.sends + 1, s.now + Room.START_GAP end
    elseif message.kind == "M" and s.role == "host" then
        s.beaconAt, s.resultAt = s.now, s.now
    else
        s.beaconAt, s.dirty = s.now, false
    end
    return true
end

-- The phase, the GO time (once a start is known) and why it closed, without
-- making a view: for callers that ask every frame.
function Room.status(room)
    local s = rooms[room]
    if not s then return nil end
    return s.phase, s.start and s.start.goAt or nil, s.reason
end

local order = {finished=1, pending=2, stopped=3, interrupted=3, lost=4}

-- A copy for display and for the race's driver.
function Room.view(room, now)
    local s = rooms[room]
    if not s then return nil end
    if not finite(now) then now = s.now end
    local view = {role=s.role, code=s.code, round=s.round, phase=s.phase, reason=s.reason,
        watching=s.watching == true, hostGone=s.hostGone == true, admitted=s.admitted == true,
        leaving=s.leaving ~= nil, hostName=s.host.name,
        track={id=s.track.id, version=s.track.version, physics=s.track.physics, laps=s.track.laps},
        me={name=s.me.name, hash=s.me.hash, kartId=s.me.kartId, ready=s.me.ready == true},
        racers={}, count=#s.racers, readyCount=0, counters={received=s.counters.received,
            ignored=s.counters.ignored, sent=s.counters.sent}}
    for position, racer in ipairs(s.racers) do
        if racer.ready then view.readyCount = view.readyCount + 1 end
        view.racers[position] = {hash=racer.hash, name=s.names[racer.hash], kartId=racer.kartId,
            ready=racer.ready == true, racing=racer.racing == true, ended=racer.ended == true,
            me=racer.hash == s.me.hash, host=racer.hash == s.host.hash}
    end
    local lobby = s.phase == "lobby" and not s.leaving
    view.canReady = lobby and (s.role == "host" or (s.admitted and not s.watching))
    view.canStart = lobby and s.role == "host" and s.me.ready == true
    view.canSetTrack = lobby and s.role == "host"
    view.canNext = canNext(s, now)
    view.canLeave = s.phase ~= "closed" and not s.leaving
    if s.start then
        view.seed, view.goAt, view.slot = s.start.seed, s.start.goAt, s.start.slot
        view.startsIn = s.phase == "countdown" and math.max(0, s.start.goAt - now) or nil
        view.grid, view.results = {}, {rows={}}
        local rows = view.results.rows
        for slot, entry in ipairs(s.start.grid) do
            view.grid[slot] = {hash=entry.hash, kartId=entry.kartId, name=s.names[entry.hash],
                me=entry.hash == s.me.hash}
            local result = s.results[entry.hash]
            rows[slot] = {hash=entry.hash, name=s.names[entry.hash], kartId=entry.kartId, slot=slot,
                localPlayer=entry.hash == s.me.hash, status=result and result.status or "pending",
                totalTicks=result and result.status == "finished" and result.ticks or nil,
                completedLaps=result and result.completedLaps or nil, passed=result and result.passed or nil}
        end
        -- Finished racers by their reported ticks (equal ticks share a rank);
        -- then those still out there, then those that stopped or were lost.
        table.sort(rows, function(a, b)
            local oa, ob = order[a.status], order[b.status]
            if oa ~= ob then return oa < ob end
            if a.status == "finished" and a.totalTicks ~= b.totalTicks then return a.totalTicks < b.totalTicks end
            local pa = (a.completedLaps or 0) * 100 + (a.passed or 0)
            local pb = (b.completedLaps or 0) * 100 + (b.passed or 0)
            if pa ~= pb then return pa > pb end
            return a.slot < b.slot
        end)
        local complete = true
        for position, row in ipairs(rows) do
            if row.status == "finished" then
                local before = rows[position - 1]
                local tie = before and before.status == "finished" and before.totalTicks == row.totalTicks
                row.rank = tie and before.rank or position
                if tie then row.tie, before.tie = true, true end
            elseif row.status == "pending" then complete = false end
        end
        view.results.complete, view.results.verified = complete, false
        view.results.trackId, view.results.round = s.track.id, s.round
    end
    return view
end

if type(namespace) == "table" then namespace.Room = Room end
return Room
