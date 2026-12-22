-- One client's part of a party race (PartyRace.lua), and several of them
-- racing each other through Telemetry text, Throttle and a delayed channel.
-- Offline: what players see in the client is a client check.
local atan2 = math.atan2 or math.atan -- Lua 5.1 (the client) and 5.4
local AK = {}
for _, name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "LayeredTrack", "ScarletCrusade",
        "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Checkpoints", "Laps", "Race", "Telemetry",
        "Throttle", "Ghost", "RoomProtocol", "PartyRace"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local Party, T, Physics, Courses, Track, Throttle, P = AK.PartyRace, AK.Telemetry, AK.Physics, AK.Courses, AK.Track,
    AK.Throttle, AK.RoomProtocol
local modules = {Physics=Physics, Race=AK.Race, Checkpoints=AK.Checkpoints, Laps=AK.Laps, Telemetry=T, Ghost=AK.Ghost}
local pi = math.pi
local DT = 1 / 60
local function dist(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end
local function shortest(a) return (a + pi) % (2 * pi) - pi end

-- The start line: one row across the road for any number of racers, on every
-- course; every place on the road, the same distance along the course.
local narrowest, lined = math.huge, 0
for _, course in ipairs(Courses.LIST) do
    if not course.soon then
        lined = lined + 1
        local track = assert(Courses.build(course.id, Track.crossesGate), course.id)
        local spawn = track.spawn()
        for count = 1, 8 do
            local poses = assert(Party.grid(track, count))
            assert(#poses == count)
            for slot, pose in ipairs(poses) do
                local kind
                if track.layered then kind = track.surfaceAt(pose.x, pose.y, pose.level) else kind = track.surfaceAt(pose.x, pose.y) end
                assert(kind == "road", ("%s: place %d of %d is on %s"):format(course.id, slot, count, tostring(kind)))
                assert(pose.heading == spawn.heading and pose.level == spawn.level)
                -- On the line through the spawn, across the heading.
                local along = (pose.x - spawn.x) * math.cos(spawn.heading) + (pose.y - spawn.y) * math.sin(spawn.heading)
                assert(math.abs(along) < 1e-6, course.id .. ": every place is level with the spawn")
                if slot > 1 then
                    local gap = dist(pose.x, pose.y, poses[slot - 1].x, poses[slot - 1].y)
                    assert(gap <= Party.GRID_SPACING + 1e-6 and math.abs(gap - dist(poses[2].x, poses[2].y, poses[1].x, poses[1].y)) < 1e-6)
                    if count == 8 then narrowest = math.min(narrowest, gap) end
                end
            end
            if count == 1 then assert(dist(poses[1].x, poses[1].y, spawn.x, spawn.y) < 1e-9, "alone: on the spawn") end
            if count == 2 then assert(dist(poses[1].x, poses[1].y, poses[2].x, poses[2].y) > 12, course.id .. ": two side by side") end
        end
    end
end
assert(narrowest >= 3, "eight on the narrowest start line are still apart: " .. narrowest)
assert(lined == 16, "every finished course has its start line: " .. lined)
assert(Party.grid(nil, 2) == nil and Party.grid({spawn=function() return {} end}, 2) == nil and Party.grid(Courses.build("mirage_raceway", Track.crossesGate), 9) == nil)

-- A plain driver (as tests/test_ghost.lua): follows the centerline.
local function driver(track, seed)
    local d = {path=track.centerline, target=1, countdown=0, seed=seed, held={accelerate=true}}
    local function rand()
        d.seed = (d.seed * 1103515245 + 12345) % 2147483648
        return (math.floor(d.seed / 65536) % 32768) / 32768
    end
    return function(state)
        d.countdown = d.countdown - 1
        if d.countdown > 0 then return d.held end
        d.countdown = 6 + math.floor(rand() * 3)
        local path, guard = d.path, 0
        local p = path[d.target]
        while (p.x - state.x) ^ 2 + (p.y - state.y) ^ 2 < 90 * 90 and guard < 80 do
            d.target = d.target + 1
            if d.target > #path then
                if track.open then d.target = #path; break end
                d.target = 1
            end
            p, guard = path[d.target], guard + 1
        end
        local want = atan2(p.y - state.y, p.x - state.x) + (rand() - 0.5) * 0.25
        local delta = shortest(want - state.heading)
        local held = d.held
        held.left, held.right = delta > 0.10, delta < -0.10
        held.accelerate = math.abs(delta) < 1.2 or state.speed < 90
        held.brake = math.abs(delta) > 1.5 and state.speed > 120
        if math.abs(delta) > 0.35 and state.speed > 120 then held.drift = true
        elseif math.abs(delta) < 0.12 then held.drift = false end
        return held
    end
end

-- Clients of one race. Each has its own frame rate and latency; reports go
-- through Telemetry text and each sender's own Throttle.
local function race(courseId, setup)
    local track = Courses.build(courseId, Track.crossesGate)
    local r = {track=track, clients={}, queue={}, tick=0, seed=11, refused=0}
    local grid = {}
    for index, c in ipairs(setup) do
        c.hash = P.hash(P.nameKey(c.name))
        grid[index] = {hash=c.hash, kartId=c.kart, name=c.name}
    end
    for index, c in ipairs(setup) do
        c.run = assert(Party.new({track=track, kartId=c.kart, room="ROOM", round=2, me=c.hash, grid=grid, late=c.late,
            modules=modules}))
        c.throttle = assert(Throttle.new(T.PREFIXES, 0))
        c.drive = driver(track, 100 + index)
        c.frame, c.reports, c.states = c.frame or 1, 0, {}
        r.clients[index] = c
    end
    local function rand() r.seed = r.seed * 16807 % 2147483647; return r.seed / 2147483647 end
    -- One 60th of a second for everyone.
    function r.step()
        r.tick = r.tick + 1
        local now = r.tick / 60
        while r.queue[1] and r.queue[1].at <= r.tick do
            local item = table.remove(r.queue, 1)
            local message = assert(T.decode(item.payload))
            local used, result = Party.receive(item.to.run, item.from.hash, message)
            if used and result then item.to.results = item.to.results or {}; item.to.results[item.from.name] = result end
        end
        for _, c in ipairs(r.clients) do
            if not c.frozenUntil or r.tick >= c.frozenUntil then
                c.owed = (c.owed or 0) + 1
                if r.tick % c.frame == 0 then
                    local view = Party.view(c.run)
                    local keys = view.phase == "running" and not c.idle and c.drive(view.vehicle) or {}
                    assert(Party.advance(c.run, c.owed / 60, keys))
                    c.owed = 0
                    view = Party.view(c.run)
                    c.states[view.vehicle.tick] = view.vehicle
                    local message = not c.silent and Party.outgoing(c.run, Throttle.total(c.throttle, now))
                    if message then
                        local prefix = Throttle.pick(c.throttle, T.PREFIXES, now, T.BYTES)
                        if prefix and Throttle.take(c.throttle, prefix, now, T.BYTES) then
                            local payload = assert(T.encode(message))
                            Party.sent(c.run)
                            c.reports = c.reports + 1
                            for _, other in ipairs(r.clients) do
                                if other ~= c then
                                    r.queue[#r.queue + 1] = {at=r.tick + (c.latency + other.latency + rand() * 0.06) * 60,
                                        from=c, to=other, payload=payload}
                                end
                            end
                            table.sort(r.queue, function(a, b) return a.at < b.at end)
                        else r.refused = r.refused + 1 end
                    end
                end
            end
        end
    end
    return r
end

-- Refusals when a run is made.
do
    local track = Courses.build("mirage_raceway", Track.crossesGate)
    local grid = {{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="steam_tank"}}
    local function make(change)
        local options = {track=track, kartId="basic", room="ROOM", round=0, me="AAAA", grid=grid, modules=modules}
        for key, value in pairs(change) do options[key] = value end
        return Party.new(options)
    end
    assert(make({}))
    assert(select(2, make({modules={}})) == "dependencies" and select(2, make({kartId="no_kart"})) == "kart")
    assert(select(2, make({me="CCCC"})) == "grid" and select(2, make({grid={}})) == "grid")
    assert(select(2, make({grid={{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="no_kart"}}})) == "grid")
    assert(select(2, make({grid={{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="basic"}, {hash="BBBB", kartId="basic"}}})) == "grid")
    assert(select(2, make({track={}})) == "track" and select(2, make({room=5})) == "room")
    assert(Party.view({}) == nil and Party.advance({}, 0.1, {}) == nil and Party.outgoing({}, 9) == nil)
end

-- Five racers on Mirage Raceway at different frame rates and latencies.
local setup = {
    {name="Thrall Hellscream", kart="steam_tank", latency=0.04, frame=1},
    {name="Jaina Proudmoore", kart="gyrocopter", latency=0.08, frame=2},
    {name="Vol'jin Darkspear", kart="dwarven_biker", latency=0.12, frame=1},
    {name="Sylvanas Windrunner", kart="goblin_mortar_trike", latency=0.05, frame=3},
    {name="Anduin Wrynn", kart="meat_wagon", latency=0.15, frame=1},
}
local r = race("mirage_raceway", setup)
local errors, worst, checked = {}, 0, 0
local first = Party.view(r.clients[1].run)
assert(first.phase == "running" and first.count == 5 and #first.racers == 4 and first.vehicle.tick == 0 and first.slot == 1)
for _, shown in ipairs(first.racers) do
    assert(not shown.seen and shown.status == "running" and not shown.out, "on the start line before any report")
end
while r.tick < 60 * 120 do
    r.step()
    local done = true
    for _, c in ipairs(r.clients) do
        local view = Party.view(c.run)
        if view.phase == "running" then done = false end
        -- What each client draws of each other racer, against where that
        -- racer really was at the same race tick.
        if view.phase == "running" and r.tick % c.frame == 0 and r.tick > 120 then
            for _, shown in ipairs(view.racers) do
                local truth
                for _, other in ipairs(r.clients) do
                    if other.hash == shown.hash then truth = other.states[view.vehicle.tick] end
                end
                if truth and shown.seen and shown.status == "running" then
                    local e = dist(shown.x, shown.y, truth.x, truth.y)
                    errors[#errors + 1] = e
                    worst = math.max(worst, e)
                    checked = checked + 1
                end
            end
        end
    end
    if done and r.tick > 600 then break end
end
table.sort(errors)
local mean = 0
for _, e in ipairs(errors) do mean = mean + e end
mean = mean / #errors
assert(checked > 5000 and mean < 14 and errors[math.ceil(#errors * 0.95)] < 48,
    ("opponents drawn %.1f units from where they are on average, %.1f at 95%%"):format(mean, errors[math.ceil(#errors * 0.95)]))
assert(r.refused == 0, "a report is only tried when the allowance has one")
-- Everyone finished, and everyone holds everyone's own reported result.
for _, c in ipairs(r.clients) do
    local mine = assert(Party.result(c.run), c.name .. " finished")
    assert(mine.status == "finished" and mine.completedLaps == 3 and mine.passed == 0 and mine.ticks > 1000)
    local rate = c.reports / (mine.ticks / 60)
    assert(rate >= 2.4 and rate <= 3.6 + 32 / (mine.ticks / 60) + 0.2, c.name .. " reports a second: " .. rate)
end
for _ = 1, 240 do r.step() end -- the last reports arrive
for _, c in ipairs(r.clients) do
    for _, other in ipairs(r.clients) do
        if other ~= c then
            local theirs, got = Party.result(other.run), c.results and c.results[other.name]
            assert(got and got.status == "finished" and got.ticks == theirs.ticks and got.completedLaps == 3,
                c.name .. " holds " .. other.name .. "'s result")
        end
    end
    local view = Party.view(c.run)
    assert(view.phase == "closed" and view.race.status == "finished" and view.alpha == 1)
    for _, shown in ipairs(view.racers) do
        assert(shown.status == "finished" and shown.finishTicks and not shown.out and not shown.lost)
    end
end

-- What a client receives never changes its own race: the same keys give the
-- same run alone.
do
    local c = r.clients[3]
    local track = r.track
    local solo = assert(Party.new({track=track, kartId=c.kart, room="ROOM", round=2, me=c.hash,
        grid={{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="basic"}, {hash=c.hash, kartId=c.kart},
            {hash="CCCC", kartId="basic"}, {hash="DDDD", kartId="basic"}}, modules=modules}))
    local drive = driver(track, 103)
    local ticks = Party.result(c.run).ticks
    for _ = 1, ticks do
        local view = Party.view(solo)
        assert(Party.advance(solo, 1 / 60, drive(view.vehicle)) == 1)
        local state = Party.view(solo).vehicle
        local raced = c.states[state.tick]
        assert(raced and raced.x == state.x and raced.y == state.y and raced.heading == state.heading, "tick " .. state.tick)
    end
    assert(Party.result(solo).ticks == ticks)
end

-- The race's tick is time since GO. A client that starts late, or stalls,
-- catches up at MAX_STEPS a frame; only more than MAX_BACKLOG is lost.
do
    local track = Courses.build("mirage_raceway", Track.crossesGate)
    local grid = {{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="basic"}}
    local run = assert(Party.new({track=track, kartId="basic", room="ROOM", round=0, me="AAAA", grid=grid, late=0.25,
        modules=modules}))
    assert(Party.advance(run, 1 / 60, {accelerate=true}) == Party.MAX_STEPS, "a late start is caught up")
    assert(Party.advance(run, 1 / 60, {accelerate=true}) == 5 and Party.view(run).vehicle.tick == 17, "0.25 s and two frames")
    assert(Party.advance(run, 0.5, {accelerate=true}) == Party.MAX_STEPS)
    local frames = 0
    while Party.view(run).clock.accumulator >= DT do
        assert(Party.advance(run, 1 / 60, {accelerate=true}) >= 1)
        frames = frames + 1
        assert(Party.view(run).alpha == 1 or Party.view(run).clock.accumulator < DT)
    end
    local view = Party.view(run)
    local elapsed = 0.25 + 2 / 60 + 0.5 + frames / 60
    assert(math.abs(view.vehicle.tick - elapsed * 60) <= 1 and view.clock.droppedSeconds == 0 and frames <= 4,
        "caught up in " .. frames .. " frames without losing time")
    assert(Party.advance(run, 10, {accelerate=true}) == Party.MAX_STEPS)
    view = Party.view(run)
    assert(math.abs(view.clock.droppedSeconds - (10 - Party.MAX_STEPS / 60 - Party.MAX_BACKLOG)) < 0.02
        and view.clock.accumulator <= Party.MAX_BACKLOG, "a ten-second stall loses time: " .. view.clock.droppedSeconds)
    assert(Party.advance(run, -1, {}) == nil and Party.advance(run, 0 / 0, {}) == nil)
    -- Keys are booleans; anything else is not held.
    local other = assert(Party.new({track=track, kartId="basic", room="ROOM", round=0, me="AAAA", grid=grid, modules=modules}))
    assert(Party.advance(other, 1, {accelerate=1, left="yes"}) == Party.MAX_STEPS and Party.view(other).vehicle.speed == 0)
end

-- Reports are checked before they are drawn: the room and round, the racer,
-- the course's bounds, and how many a second.
do
    local track = Courses.build("mirage_raceway", Track.crossesGate)
    local grid = {{hash="AAAA", kartId="basic"}, {hash="BBBB", kartId="basic"}}
    local run = assert(Party.new({track=track, kartId="basic", room="ROOM", round=4, me="AAAA", grid=grid, modules=modules}))
    local peer = assert(Party.new({track=track, kartId="basic", room="ROOM", round=4, me="BBBB", grid=grid, modules=modules}))
    for _ = 1, 30 do Party.advance(run, 1 / 60, {accelerate=true}); Party.advance(peer, 1 / 60, {accelerate=true}) end
    local message = assert(Party.outgoing(peer, 32))
    local function with(changes)
        local copy = {}
        for key, value in pairs(message) do copy[key] = value end
        for key, value in pairs(changes) do copy[key] = value end
        return copy
    end
    assert(select(2, Party.receive(run, "CCCC", message)) == "unknown" and select(2, Party.receive(run, "AAAA", message)) == "unknown")
    assert(select(2, Party.receive(run, "BBBB", with({room="OTHR"}))) == "room")
    assert(select(2, Party.receive(run, "BBBB", with({round=5}))) == "room")
    for _, bad in ipairs({{x=track.width + 1}, {y=track.height + 1}, {passed=#track.gates}, {completedLaps=4},
        {completedLaps=3}, {status="finished"}, {status="finished", completedLaps=3, passed=1}, {level=1}}) do
        assert(select(2, Party.receive(run, "BBBB", with(bad))) == "bounds")
    end
    assert(Party.receive(run, "BBBB", message) == true)
    assert(select(2, Party.receive(run, "BBBB", message)) == "duplicate")
    local shown = Party.view(run).racers[1]
    assert(shown.seen and shown.hash == "BBBB" and dist(shown.x, shown.y, message.x, message.y) < 3)
    -- A flood of valid reports is ignored past FLOOD a second, never stored.
    local accepted, flood = 0, 0
    for index = 1, 60 do
        local used, why = Party.receive(run, "BBBB", with({tick=message.tick + index}))
        if used then accepted = accepted + 1 elseif why == "flood" then flood = flood + 1 end
    end
    assert(accepted <= Party.FLOOD and flood >= 60 - Party.FLOOD - 9, "flood: " .. accepted .. " used, " .. flood .. " ignored")
    assert(Party.view(run).counters.rejected == 8 and Party.view(run).counters.flood == flood)
    assert(Party.receive(run, "BBBB", nil) == false)
end

-- A racer that stops says so (a few times); one that falls silent is shown
-- as lost after LOST_TICKS and is back when it reports again. A client whose
-- own race is over keeps watching the others move.
do
    local quit = {
        {name="Host One", kart="basic", latency=0.05},
        {name="Guest Two", kart="basic", latency=0.05},
        {name="Guest Three", kart="basic", latency=0.05},
    }
    local q = race("stormwind_city", quit)
    for _ = 1, 300 do q.step() end
    assert(Party.stop(quit[2].run, "Stopped") and not Party.stop(quit[2].run, "again"))
    quit[3].silent = true
    local sentBefore = quit[2].reports
    for _ = 1, 200 do q.step() end
    assert(quit[2].reports - sentBefore == Party.FINAL_SENDS, "the last report goes " .. Party.FINAL_SENDS .. " times")
    local mine = Party.result(quit[2].run)
    assert(mine.status == "stopped" and mine.ticks >= 299 and mine.ticks <= 301)
    local view = Party.view(quit[1].run)
    assert(view.racers[1].status == "stopped" and view.racers[1].out and not view.racers[1].lost)
    assert(quit[1].results["Guest Two"].status == "stopped" and quit[1].results["Guest Two"].ticks == mine.ticks)
    assert(not view.racers[2].lost and view.racers[2].stale, "the silent racer is stale first")
    for _ = 1, Party.LOST_TICKS do q.step() end
    view = Party.view(quit[1].run)
    assert(view.racers[2].lost and view.racers[2].out and view.racers[2].status == "running")
    quit[3].silent = false
    for _ = 1, 60 do q.step() end
    view = Party.view(quit[1].run)
    assert(not view.racers[2].lost and not view.racers[2].out, "back when it reports again")
    -- The stopped client's view keeps moving the others.
    local watching = Party.view(quit[2].run)
    assert(watching.phase == "closed" and watching.race.status == "stopped")
    local x, y = watching.racers[1].x, watching.racers[1].y
    for _ = 1, 60 do q.step() end
    watching = Party.view(quit[2].run)
    assert(dist(x, y, watching.racers[1].x, watching.racers[1].y) > 60 and watching.tick > mine.ticks + 600,
        "the others still move for a racer that stopped")
    -- An interruption (combat) is reported as one.
    assert(Party.stop(quit[1].run, "Game interrupted by combat", true))
    assert(Party.result(quit[1].run).status == "interrupted" and Party.view(quit[1].run).race.status == "interrupted")
end

print(("PartyRace: start lines on %d courses (eight racers at least %.1f apart), five racers at mixed frame rates "
    .. "(drawn %.1f units off on average, %.1f at 95%%), results, isolation, catch-up, checks, stop, lost, watching")
    :format(lined, narrowest, mean, errors[math.ceil(#errors * 0.95)]))
