-- One client's part of a party race: its own kart, simulated here, and the
-- other racers, drawn from their reports. Pure Lua: explicit elapsed time and
-- injected modules; no WoW API, no transport.
--
-- Every racer runs its own race from the same GO. This client steps its own
-- kart with the real Physics at 60 ticks a second, reports it (Telemetry),
-- and draws each other racer by continuing that racer's reports (Ghost).
-- Karts do not collide and nothing received changes this client's kart, lap
-- count or time. A result is what each racer reports for itself.
--
-- The race's tick is time since GO: a late or slow frame is caught up (at
-- most MAX_STEPS ticks a frame, at most MAX_BACKLOG seconds behind), never
-- dropped, so every client's tick N is the same moment after GO.
local _, namespace = ...
local Party = {
    MAX_STEPS=12,        -- physics steps in one frame at the most
    MAX_BACKLOG=3,       -- seconds a client may fall behind before time is lost
    FINAL_SENDS=3,       -- the last report (how the run ended) goes this often,
    FINAL_GAP=36,        -- this many ticks apart
    LOST_TICKS=480,      -- a racer unheard this long is shown as lost
    FLOOD=14,            -- reports of one racer in a second, at the most
    GRID_SPACING=18,     -- between two karts on the start line, at the most
    GRID_REACH=72,       -- how far to each side of the spawn the line may go
    GRID_MARGIN=7,       -- kept clear of the road's edge
}
local runs = setmetatable({}, {__mode="k"})
local DT = 1 / 60
local controls = {"accelerate", "brake", "left", "right", "drift"}

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function plain(value) return type(value) == "table" and getmetatable(value) == nil end

local function surface(track, x, y, level)
    if type(track.surfaceAt) == "function" then
        if track.layered == true then return track.surfaceAt(x, y, level) end
        return track.surfaceAt(x, y)
    end
    if track.layered == true then return track.isDrivable(x, y, level) and "road" or "wall" end
    return track.isDrivable(x, y) and "road" or "wall"
end

-- The start line for `count` racers: one row across the road through the
-- spawn, evenly spaced (closer together where the road is narrow; karts do
-- not collide), every place the same distance from the first gate. Slot 1 is
-- the leftmost. Returns a list of {x, y, heading, level}.
function Party.grid(track, count)
    if not plain(track) or type(track.spawn) ~= "function" or not finite(count) or count < 1
        or count > 8 or count % 1 ~= 0 then return nil, "arguments" end
    local ok, spawn = pcall(track.spawn)
    if not ok or not plain(spawn) or not finite(spawn.x) or not finite(spawn.y) or not finite(spawn.heading) then
        return nil, "spawn"
    end
    local lx, ly = -math.sin(spawn.heading), math.cos(spawn.heading)
    local function road(x, y)
        local fine, kind = pcall(surface, track, x, y, spawn.level)
        return fine and kind == "road"
    end
    local function reach(side)
        local distance = 0
        for d = 3, Party.GRID_REACH, 3 do
            if not road(spawn.x + lx * d * side, spawn.y + ly * d * side) then break end
            distance = d
        end
        return math.max(0, distance - Party.GRID_MARGIN)
    end
    local left, right = reach(1), reach(-1)
    local spacing = count > 1 and math.min(Party.GRID_SPACING, (left + right) / (count - 1)) or 0
    local total = spacing * (count - 1)
    -- Centred on the spawn where the road allows, else shifted into the road.
    local first = math.max(-right, math.min(left - total, -total / 2))
    local poses = {}
    for slot = 1, count do
        local offset = first + total - (slot - 1) * spacing
        poses[slot] = {x=spawn.x + lx * offset, y=spawn.y + ly * offset, heading=spawn.heading, level=spawn.level}
    end
    return poses
end

local function dependencies(m)
    if not plain(m) then return false end
    for module, methods in pairs({Physics={"new", "step", "GetHandling"}, Race={"newRunning", "step", "stop"},
        Checkpoints={}, Laps={}, Telemetry={"pack", "unpack", "due"}, Ghost={"new", "observe", "advance", "pose"}}) do
        if type(m[module]) ~= "table" then return false end
        for _, method in ipairs(methods) do
            if type(m[module][method]) ~= "function" then return false end
        end
    end
    return true
end

-- options: track, kartId, room (4 characters), round, me (this client's
-- hash), grid = {{hash=, kartId=, name=}...} in slot order (this client
-- among them), late (seconds since GO, 0 or more), modules = {Physics, Race,
-- Checkpoints, Laps, Telemetry, Ghost}.
function Party.new(options)
    local o = options
    if not plain(o) or not dependencies(o.modules) then return nil, "dependencies" end
    local m = o.modules
    if not plain(o.track) or type(o.track.gates) ~= "table" or #o.track.gates < 1 then return nil, "track" end
    if not m.Physics.GetHandling(o.kartId) then return nil, "kart" end
    if type(o.room) ~= "string" or not finite(o.round) then return nil, "room" end
    if not plain(o.grid) or #o.grid < 1 or #o.grid > 8 then return nil, "grid" end
    local late = finite(o.late) and o.late > 0 and o.late or 0
    local poses, why = Party.grid(o.track, #o.grid)
    if not poses then return nil, why end
    local s = {m=m, track=o.track, kartId=o.kartId, room=o.room, round=o.round, me=o.me, phase="running",
        keys={accelerate=false, brake=false, left=false, right=false, drift=false}, tick=0,
        clock={dt=DT, maxSteps=Party.MAX_STEPS, accumulator=math.min(late, Party.MAX_BACKLOG), frames=0, steps=0,
            elapsedSeconds=0, droppedSeconds=math.max(0, late - Party.MAX_BACKLOG), hitchFrames=0, maxElapsed=0,
            lastSteps=0},
        racers={}, byHash={}, counters={reports=0, received=0, rejected=0, flood=0}}
    for slot, entry in ipairs(o.grid) do
        if not plain(entry) or type(entry.hash) ~= "string" then return nil, "grid" end
        if entry.hash == o.me then
            s.slot = slot
        else
            if s.byHash[entry.hash] or not m.Physics.GetHandling(entry.kartId) then return nil, "grid" end
            local ghost, reason = m.Ghost.new(o.track, entry.kartId, {Physics=m.Physics, Telemetry=m.Telemetry})
            if not ghost then return nil, reason end
            local racer = {hash=entry.hash, name=entry.name, kartId=entry.kartId, slot=slot, ghost=ghost,
                pose=poses[slot], status="running", completedLaps=0, passed=0, window={}, shown={}}
            s.racers[#s.racers + 1] = racer
            s.byHash[entry.hash] = racer
        end
    end
    if not s.slot then return nil, "grid" end
    local ok, vehicle = pcall(m.Physics.new, o.track)
    if not ok or not plain(vehicle) then return nil, "track" end
    local pose = poses[s.slot]
    vehicle.x, vehicle.y, vehicle.heading = pose.x, pose.y, pose.heading
    local fine, kind = pcall(surface, o.track, pose.x, pose.y, vehicle.level)
    if not fine or kind == nil or kind == "wall" then return nil, "grid" end
    vehicle.surface = kind
    if type(o.track.iceAt) == "function" then vehicle.onIce = o.track.iceAt(pose.x, pose.y) == true end
    s.vehicle, s.previous, s.pose, s.poses = vehicle, vehicle, pose, poses
    s.race = m.Race.newRunning(o.track, m.Checkpoints, m.Laps, 0)
    local token = {}
    runs[token] = s
    return token
end

local function finish(s, status, reason)
    if s.phase ~= "running" then return end
    s.phase, s.reason, s.finalSends, s.finalAt = "ended", reason, 0, s.tick
    if status ~= "finished" then
        s.race = s.m.Race.stop(s.race, reason, status == "interrupted")
    end
    s.previous = s.vehicle
    s.result = {status=s.race.status, ticks=s.vehicle.tick, completedLaps=s.race.laps.completedLaps,
        passed=s.race.laps.checkpoints.passed}
end

-- `elapsed` seconds have passed; `input` holds the keys now. Steps this
-- client's kart and brings the other racers to the same tick. Returns the
-- number of ticks taken, or nil and why.
function Party.advance(token, elapsed, input)
    local s = runs[token]
    if not s then return nil, "run" end
    if s.busy then return nil, "busy" end
    if not finite(elapsed) or elapsed < 0 then return nil, "clock" end
    local c = s.clock
    c.frames, c.elapsedSeconds = c.frames + 1, c.elapsedSeconds + elapsed
    if elapsed > c.maxElapsed then c.maxElapsed = elapsed end
    c.accumulator = c.accumulator + elapsed
    local available = math.floor((c.accumulator + DT * 1e-9) / DT)
    local count = 0
    if s.phase == "running" then
        if plain(input) then
            for _, key in ipairs(controls) do s.keys[key] = input[key] == true end
        end
        local budget = math.min(available, Party.MAX_STEPS)
        s.busy = true
        local ok, failure = pcall(function()
            for _ = 1, budget do
                local previous = s.vehicle
                local current = s.m.Physics.step(previous, s.keys, DT, s.track, s.kartId)
                local race = s.m.Race.step(s.race, previous, current, s.track, s.m.Checkpoints, s.m.Laps)
                s.previous, s.vehicle, s.race = previous, current, race
                count = count + 1
                s.tick = current.tick
                if race.status == "finished" then finish(s, "finished", race.reason); break end
                if current.tick >= s.m.Telemetry.MAX_TICK then finish(s, "stopped", "duration"); break end
            end
        end)
        s.busy = false
        if not ok then
            finish(s, "stopped", "simulation")
            s.failure = tostring(failure)
        end
        if available > Party.MAX_STEPS then c.hitchFrames = c.hitchFrames + 1 end
    else
        -- This client's race is over; the clock keeps the others moving.
        count = available
        s.tick = s.tick + count
    end
    c.accumulator = c.accumulator - count * DT
    if s.phase ~= "running" and c.accumulator >= DT then c.accumulator = c.accumulator % DT end
    if c.accumulator > Party.MAX_BACKLOG then
        c.droppedSeconds = c.droppedSeconds + c.accumulator - Party.MAX_BACKLOG
        c.accumulator = Party.MAX_BACKLOG
    end
    c.steps, c.lastSteps = c.steps + count, count
    for _, racer in ipairs(s.racers) do
        if racer.seen then s.m.Ghost.advance(racer.ghost, s.tick) end
    end
    return count
end

-- The report to send now, or nil. `allowance` is what Throttle.total answers
-- for the report prefixes. Call Party.sent once it has gone out.
function Party.outgoing(token, allowance)
    local s = runs[token]
    if not s then return nil end
    if s.phase == "running" then
        if s.vehicle.tick < 1 or not s.m.Telemetry.due(s.vehicle.tick, s.reportTick, s.keys, s.reportKeys, allowance) then
            return nil
        end
    else
        if s.finalSends >= Party.FINAL_SENDS or (s.finalSentAt and s.tick - s.finalSentAt < Party.FINAL_GAP) then
            return nil
        end
    end
    local message = s.m.Telemetry.pack(s.room, s.round, s.vehicle, s.keys, s.race)
    return message
end

function Party.sent(token)
    local s = runs[token]
    if not s then return false end
    s.counters.reports = s.counters.reports + 1
    if s.phase == "running" then
        s.reportTick = s.vehicle.tick
        s.reportKeys = s.reportKeys or {}
        for _, key in ipairs(controls) do s.reportKeys[key] = s.keys[key] end
    else
        s.finalSends, s.finalSentAt = s.finalSends + 1, s.tick
    end
    return true
end

-- Another racer's decoded report. Returns true, and that racer's result when
-- the report says its run has ended; or false and why it was not used.
function Party.receive(token, hash, message)
    local s = runs[token]
    if not s then return false, "run" end
    local racer = s.byHash[hash]
    if not racer then return false, "unknown" end
    if type(message) ~= "table" or message.room ~= s.room or message.round ~= s.round then return false, "room" end
    -- A bounded window per racer: a flood is ignored, never stored.
    local window = racer.window
    while window[1] and s.tick - window[1] >= 60 do table.remove(window, 1) end
    if #window >= Party.FLOOD then s.counters.flood = s.counters.flood + 1; return false, "flood" end
    window[#window + 1] = s.tick
    local track, target = s.track, s.race.targetLaps
    if message.x > (track.width or math.huge) or message.y > (track.height or math.huge)
        or message.passed >= #track.gates or message.completedLaps > target
        or (message.completedLaps == target) ~= (message.status == "finished")
        or (message.status == "finished" and message.passed ~= 0)
        or (track.layered ~= true and message.level ~= 0) then
        s.counters.rejected = s.counters.rejected + 1
        return false, "bounds"
    end
    if track.layered == true and type(track.validLevel) == "function" then
        local ok, valid = pcall(track.validLevel, message.level)
        if not ok or valid ~= true then s.counters.rejected = s.counters.rejected + 1; return false, "bounds" end
    end
    local used, why = s.m.Ghost.observe(racer.ghost, message, s.tick)
    if not used then return false, why end
    s.counters.received = s.counters.received + 1
    racer.seen, racer.heardAt = true, s.tick
    if message.status ~= "running" then
        racer.status = message.status
        racer.result = {status=message.status, ticks=message.tick, completedLaps=message.completedLaps,
            passed=message.passed}
        return true, racer.result
    end
    return true
end

-- End this client's race: left ("stopped") or interrupted by combat.
function Party.stop(token, reason, interrupted)
    local s = runs[token]
    if not s then return false end
    if s.phase ~= "running" then return false end
    finish(s, interrupted and "interrupted" or "stopped", reason or "Stopped")
    return true
end

-- How this client's run ended (nil while it runs).
function Party.result(token)
    local s = runs[token]
    if not s or not s.result then return nil end
    return {status=s.result.status, ticks=s.result.ticks, completedLaps=s.result.completedLaps,
        passed=s.result.passed}
end

-- What the renderer and the menus read. The same tables are returned every
-- call (a frame's view); vehicle, previous and race are never written again
-- after a step. racers[] holds the other racers in slot order.
function Party.view(token)
    local s = runs[token]
    if not s then return nil end
    local view = s.view or {racers={}}
    s.view = view
    local c = s.clock
    view.phase, view.reason = s.phase == "running" and "running" or "closed", s.reason
    view.room, view.round, view.trackId, view.kartId, view.slot = s.room, s.round, s.track.id, s.kartId, s.slot
    view.vehicle, view.previous, view.race, view.clock = s.vehicle, s.previous, s.race, c
    view.alpha = (s.phase == "running" and c.accumulator < DT) and c.accumulator / DT or 1
    view.tick, view.count = s.tick, #s.racers + 1
    view.resultVerified, view.counters, view.failure = false, s.counters, s.failure
    for position, racer in ipairs(s.racers) do
        local shown = racer.shown
        view.racers[position] = shown
        shown.hash, shown.name, shown.kartId, shown.slot = racer.hash, racer.name, racer.kartId, racer.slot
        shown.status, shown.completedLaps, shown.passed = racer.status, 0, 0
        shown.finishTicks = racer.status == "finished" and racer.result and racer.result.ticks or nil
        shown.seen = racer.seen == true
        if racer.seen then
            local x, y, heading, info = s.m.Ghost.pose(racer.ghost, view.alpha)
            shown.x, shown.y, shown.heading = x, y, heading
            shown.level, shown.boosting, shown.drifting = info.level, info.boosting, info.drifting
            shown.driftTier, shown.stale, shown.speed = info.driftTier, info.stale, info.speed
            -- Progress as of the report the kart is drawn from.
            shown.completedLaps, shown.passed = info.completedLaps, info.passed
            shown.lost = racer.status == "running" and s.tick - racer.heardAt > Party.LOST_TICKS
        else
            -- Not heard yet: on its place on the start line.
            shown.x, shown.y, shown.heading, shown.level = racer.pose.x, racer.pose.y, racer.pose.heading,
                racer.pose.level or 0
            shown.boosting, shown.drifting, shown.driftTier, shown.speed = false, false, 0, 0
            shown.stale = s.tick > 150
            shown.lost = s.tick > Party.LOST_TICKS
        end
        shown.out = shown.lost or racer.status == "stopped" or racer.status == "interrupted"
    end
    for position = #s.racers + 1, #view.racers do view.racers[position] = nil end
    return view
end

if type(namespace) == "table" then namespace.PartyRace = Party end
return Party
