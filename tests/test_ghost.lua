-- Another racer's kart between its reports (Ghost.lua), against karts driven
-- on the real courses with reports sent as a race sends them (Telemetry.due
-- through Throttle) and delayed as a network delays them. Offline: what a
-- player sees in the client is a client check.
local atan2 = math.atan2 or math.atan -- Lua 5.1 (the client) and 5.4
local AK = {}
for _, name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "LayeredTrack", "ScarletCrusade",
        "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Checkpoints", "Laps", "Race", "Telemetry",
        "Throttle", "Ghost"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local Ghost, T, Physics, Courses, Track, Race, Checkpoints, Laps, Throttle = AK.Ghost, AK.Telemetry, AK.Physics,
    AK.Courses, AK.Track, AK.Race, AK.Checkpoints, AK.Laps, AK.Throttle
local pi, tau = math.pi, 2 * math.pi
local DT = 1 / 60
local modules = {Physics=Physics, Telemetry=T}
local function shortest(a) return (a + pi) % tau - pi end
local function dist(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end

-- A plain driver: follows the course's centerline looking ahead, decides a few
-- times a second, drifts through long turns. Deterministic.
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

-- The way round for the driver: a circuit's centerline; a dungeon's or a
-- layered course's reviewed route (a few points a corridor, so this driver
-- cuts its corners and scrapes its walls, as a new player does).
local function pathOf(courseId, track)
    if track.centerline then return track end
    local definition = (AK.ScarletCrusade and AK.ScarletCrusade[courseId]) or (AK.Battlegrounds and AK.Battlegrounds[courseId])
    return {centerline=assert(definition and definition.route, courseId .. " has no route"), open=true}
end

local function drive(courseId, kart, ticks, script)
    local track = Courses.build(courseId, Track.crossesGate)
    local keysFor = script or driver(pathOf(courseId, track), 7)
    local state = Physics.new(track)
    local race = Race.newRunning(track, Checkpoints, Laps, 0)
    local states, keys, races = {[0]=state}, {}, {[0]=race}
    for tick = 1, ticks do
        local held = keysFor(state, tick)
        local input = {accelerate=held.accelerate, brake=held.brake, left=held.left, right=held.right, drift=held.drift}
        local previous = state
        state = Physics.step(state, input, DT, track, kart)
        race = Race.step(race, previous, state, track, Checkpoints, Laps)
        states[tick], keys[tick], races[tick] = state, input, race
        if race.status ~= "running" then break end
    end
    return track, states, keys, races
end

local function report(state, keys, race)
    return assert(T.decode(assert(T.encode(assert(T.pack("ROOM", 0, state, keys, race))))))
end

-- The reports a racer sends over a run, as {tick=, message=}.
local function reports(states, keys, races)
    local out = {}
    local throttle = assert(Throttle.new(T.PREFIXES, 0))
    local last, lastKeys
    for tick = 1, #states do
        local now = tick / 60
        if T.due(tick, last, keys[tick], lastKeys, Throttle.total(throttle, now)) then
            local prefix = Throttle.pick(throttle, T.PREFIXES, now, T.BYTES)
            if prefix then
                assert(Throttle.take(throttle, prefix, now, T.BYTES))
                out[#out + 1] = {tick=tick, message=report(states[tick], keys[tick], races[tick])}
                last, lastKeys = tick, keys[tick]
            end
        end
    end
    return out
end

-- Delivery after latency + jitter milliseconds, in order; `loss` of them never.
local function deliver(sent, latency, jitter, loss, seed)
    local s = seed or 99
    local function rand() s = (s * 1103515245 + 12345) % 2147483648; return (math.floor(s / 65536) % 32768) / 32768 end
    local out, lastArrive = {}, 0
    for _, item in ipairs(sent) do
        local arrive = math.max(lastArrive, item.tick + (latency + rand() * jitter) * 60 / 1000)
        if not (loss and rand() < loss) then
            lastArrive = arrive
            out[#out + 1] = {arrive=arrive, message=item.message}
        end
    end
    return out
end

local function percentile(sorted, q)
    return sorted[math.max(1, math.min(#sorted, math.ceil(q * #sorted)))] or 0
end

-- Play the deliveries to a ghost at the viewer's ticks; what was drawn against
-- where the kart really was.
local function watch(track, kart, states, deliveries)
    local ghost = assert(Ghost.new(track, kart, modules))
    local errors, accel, moves = {}, {}, {}
    local index, x1, y1, x2, y2 = 1, nil, nil, nil, nil
    for tick = 1, #states do
        while deliveries[index] and deliveries[index].arrive <= tick do
            Ghost.observe(ghost, deliveries[index].message, tick)
            index = index + 1
        end
        if Ghost.advance(ghost, tick) then
            local x, y = Ghost.pose(ghost, 1)
            errors[#errors + 1] = dist(x, y, states[tick].x, states[tick].y)
            if x1 then moves[#moves + 1] = dist(x, y, x1, y1) end
            if x2 then accel[#accel + 1] = dist(x - x1, y - y1, x1 - x2, y1 - y2) end
            x2, y2, x1, y1 = x1, y1, x, y
        end
    end
    table.sort(errors); table.sort(accel); table.sort(moves)
    local sum = 0
    for _, e in ipairs(errors) do sum = sum + e end
    return {mean=sum / #errors, p95=percentile(errors, 0.95), max=errors[#errors], accel95=percentile(accel, 0.95),
        accelMax=accel[#accel], moveMax=moves[#moves], steps=ghost.steps / #states, snaps=ghost.snaps,
        wallStops=ghost.wallStops, wallContacts=ghost.wallContacts, slides=ghost.slides, reports=ghost.reports}, ghost
end

-- What a ghost needs is checked when it is made.
do
    local track = Courses.build("mirage_raceway", Track.crossesGate)
    assert(Ghost.new(nil, "basic", modules) == nil and Ghost.new(track, "basic", nil) == nil)
    assert(select(2, Ghost.new(track, "basic", {Physics=Physics})) == "dependencies")
    assert(select(2, Ghost.new(track, "no_such_kart", modules)) == "kart")
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.pose(ghost, 1) == nil and Ghost.advance(ghost, 10) == false, "nothing to draw before a report")
    assert(select(2, Ghost.observe(ghost, nil, 1)) == "invalid" and select(2, Ghost.observe(nil, {}, 1)) == "invalid")
end

-- While the driver keeps the keys as reported, the ghost is the kart: a late
-- report is continued to the viewer's tick with the same Physics.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 90, function() return {accelerate=true} end)
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[20], keys[20], races[20]), 34), "14 ticks late")
    for tick = 34, 90 do
        assert(Ghost.advance(ghost, tick))
        local x, y, heading, info = Ghost.pose(ghost, 1)
        assert(dist(x, y, states[tick].x, states[tick].y) < 0.5, "the kart's own place at tick " .. tick)
        assert(math.abs(shortest(heading - states[tick].heading)) < 0.001 and info.status == "running")
        assert(info.ahead == math.min(tick - 20, Ghost.MAX_AHEAD) and not info.stale and not info.blocked)
    end
    -- Between two ticks the pose is between the two, as the viewer's own kart.
    local x1, y1 = Ghost.pose(ghost, 1)
    local x0, y0 = Ghost.pose(ghost, 0)
    local xh, yh = Ghost.pose(ghost, 0.5)
    assert(dist(x0, y0, states[89].x, states[89].y) < 0.5 and dist(xh, yh, (x0 + x1) / 2, (y0 + y1) / 2) < 1e-9)
    -- Reports are never changed, and old or repeated ones are refused.
    local message = report(states[40], keys[40], races[40])
    local before = {}
    for key, value in pairs(message) do before[key] = value end
    assert(Ghost.observe(ghost, message, 90))
    for key, value in pairs(before) do assert(message[key] == value) end
    assert(select(2, Ghost.observe(ghost, message, 90)) == "duplicate")
    assert(select(2, Ghost.observe(ghost, report(states[30], keys[30], races[30]), 90)) == "old")
end

-- A steering key is taken as held for STEER_TICKS and then let go; throttle
-- stays. A drift in progress keeps its steering.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 60, function() return {accelerate=true} end)
    local function expected(input, steerTicks, ticks)
        local state = T.unpack(report(states[60], input, races[60]), track)
        for index = 1, ticks do
            local held = index <= steerTicks
            state = Physics.step(state, {accelerate=input.accelerate, left=held and input.left, right=held and input.right,
                drift=input.drift}, DT, track, "basic")
        end
        return state
    end
    local input = {accelerate=true, left=true}
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[60], input, races[60]), 60))
    assert(Ghost.advance(ghost, 60 + 24))
    local x, y = Ghost.pose(ghost, 1)
    local want, straight, turning = expected(input, Ghost.STEER_TICKS, 24), expected(input, 0, 24), expected(input, 24, 24)
    assert(dist(x, y, want.x, want.y) < 1e-9, "held for STEER_TICKS, then released")
    assert(dist(x, y, straight.x, straight.y) > 0.5 and dist(x, y, turning.x, turning.y) > 0.5)
end
do
    -- At speed, a held drift into a turn: the ghost keeps turning past STEER_TICKS.
    local track, states, keys, races = drive("mirage_raceway", "basic", 200, function(_, tick)
        return {accelerate=true, left=tick > 150, drift=tick > 150}
    end)
    assert(states[190].drifting and states[190].driftDirection == 1, "the driven kart is drifting")
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[170], keys[170], races[170]), 170))
    assert(Ghost.advance(ghost, 200))
    local x, y, _, info = Ghost.pose(ghost, 1)
    assert(info.drifting and dist(x, y, states[200].x, states[200].y) < 1.5, "the drift is continued as driven")
end

-- A correction is never a jump: the drawn kart stays where it was at the tick
-- a disagreeing report arrives, keeps its drawn speed, and settles onto the
-- reported course within a fraction of a second.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 200, function(_, tick)
        return {accelerate=true, left=tick > 100 and tick <= 130}
    end)
    local ghost = assert(Ghost.new(track, "basic", modules))
    -- The report from before the turn is continued straight past it.
    assert(Ghost.observe(ghost, report(states[100], keys[100], races[100]), 100))
    local xs, ys = {}, {}
    for tick = 101, 140 do
        Ghost.advance(ghost, tick)
        xs[tick], ys[tick] = Ghost.pose(ghost, 1)
    end
    local wrong = dist(xs[140], ys[140], states[140].x, states[140].y)
    assert(wrong > 8, "the ghost missed the turn by " .. wrong)
    assert(Ghost.observe(ghost, report(states[140], keys[140], races[140]), 140))
    local x, y = Ghost.pose(ghost, 1)
    assert(dist(x, y, xs[140], ys[140]) < 1e-9 and ghost.corrections == 1, "drawn where it was")
    local largest = 0
    for tick = 141, 200 do
        Ghost.advance(ghost, tick)
        xs[tick], ys[tick] = Ghost.pose(ghost, 1)
        local change = dist(xs[tick] - xs[tick - 1], ys[tick] - ys[tick - 1], xs[tick - 1] - xs[tick - 2], ys[tick - 1] - ys[tick - 2])
        largest = math.max(largest, change)
    end
    assert(largest < 0.12 * wrong + 0.2, "no sudden change of drawn speed: " .. largest .. " for a miss of " .. wrong)
    assert(dist(xs[152], ys[152], states[152].x, states[152].y) < 0.55 * wrong, "half settled after a fifth of a second")
    assert(dist(xs[200], ys[200], states[200].x, states[200].y) < 0.5, "settled after a second")
end

-- A report from ahead of the viewer's tick waits for its tick; the newest one
-- whose tick has come is used. The first report is shown meanwhile.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 120, function() return {accelerate=true} end)
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(select(2, Ghost.observe(ghost, report(states[50], keys[50], races[50]), 40)) == "waiting")
    local x, y = Ghost.pose(ghost, 1)
    assert(dist(x, y, states[50].x, states[50].y) < 0.2, "shown at its first report")
    assert(select(2, Ghost.observe(ghost, report(states[70], keys[70], races[70]), 41)) == "waiting")
    assert(select(2, Ghost.observe(ghost, report(states[60], keys[60], races[60]), 41)) == "old")
    assert(select(2, Ghost.observe(ghost, report(states[80], keys[80], races[80]), 42)) == "waiting")
    Ghost.advance(ghost, 49)
    x, y = Ghost.pose(ghost, 1)
    assert(dist(x, y, states[50].x, states[50].y) < 0.2 and ghost.base.tick == 50, "it stands until its tick")
    Ghost.advance(ghost, 69)
    assert(ghost.base.tick == 50)
    Ghost.advance(ghost, 85)
    assert(ghost.base.tick == 80 and #ghost.waiting == 0, "the newest due report is the base")
    x, y = Ghost.pose(ghost, 1)
    assert(dist(x, y, states[85].x, states[85].y) < 0.6)
    for index = 1, Ghost.MAX_WAITING + 4 do
        Ghost.observe(ghost, report(states[100 + index], keys[100 + index], races[100 + index]), 85)
    end
    assert(#ghost.waiting == Ghost.MAX_WAITING, "the waiting list is bounded")
end

-- Without reports a ghost is continued MAX_AHEAD ticks and then stands; after
-- STALE_TICKS it is stale. A long pause of the viewer costs a bounded walk.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 30, function() return {accelerate=true} end)
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[30], keys[30], races[30]), 30))
    Ghost.advance(ghost, 30 + Ghost.MAX_AHEAD + 40)
    local x, y, _, info = Ghost.pose(ghost, 1)
    assert(ghost.state.tick <= 30 + Ghost.MAX_AHEAD and info.ahead <= Ghost.MAX_AHEAD and not info.stale)
    local steps = ghost.steps
    Ghost.advance(ghost, 30 + Ghost.STALE_TICKS + 1)
    local x2, y2, _, later = Ghost.pose(ghost, 1)
    assert(ghost.steps == steps and dist(x, y, x2, y2) < 1e-9 and later.stale, "it stands, stale")
    Ghost.advance(ghost, 100000)
    assert(ghost.tick == 100000 and ghost.steps == steps)
    assert(Ghost.advance(ghost, 5) and ghost.tick == 100000, "a tick from before is ignored")
end

-- An ended racer is shown where it ended and no longer continued; a running
-- report after that is refused.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 80, function() return {accelerate=true} end)
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[40], keys[40], races[40]), 44))
    local ended = report(states[60], keys[60], races[60])
    ended.status = "finished"
    assert(Ghost.observe(ghost, ended, 62))
    local steps = ghost.steps
    Ghost.advance(ghost, 140)
    local x, y, _, info = Ghost.pose(ghost, 1)
    assert(ghost.steps == steps and info.status == "finished" and not info.boosting and not info.stale)
    assert(dist(x, y, states[60].x, states[60].y) < 0.2, "settled on the place it ended")
    assert(select(2, Ghost.observe(ghost, report(states[70], keys[70], races[70]), 141)) == "ended")
    -- An end reported for a tick the viewer has not reached is shown at once.
    local early = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(early, ended, 10) == true and early.base.status == "finished")
end

-- Walls. A ghost about to run into one steers for the open side. One that
-- meets a wall at a slant turns along it and drives on for half a second;
-- one that meets it head on stops there until the next report. A report
-- allows WALL_STEPS wall contacts (the costly physics steps), no more. A
-- report from off the course is shown where it says and never continued.
do
    local track, states, keys, races = drive("stormwind_city", "basic", 1500)
    local function onCourse(x, y)
        local kind = track.surfaceAt(x, y)
        return kind ~= nil and kind ~= "wall"
    end
    -- Aim a standing-start report at the nearest wall: straight on, the kart
    -- would hit; the ghost turns away, slides or stops, and never passes through.
    local hits, avoided, slid, stops = 0, 0, 0, 0
    for _, tick in ipairs({300, 420, 560, 700, 840, 980, 1120, 1260}) do
        local message = report(states[tick], {accelerate=true}, races[tick])
        local state = T.unpack(message, track)
        local straight = state
        local hit = false
        for _ = 1, Ghost.MAX_AHEAD do
            straight = Physics.step(straight, {accelerate=true}, DT, track, "basic")
            if straight.surface == "wall" then hit = true; break end
        end
        local ghost = assert(Ghost.new(track, "basic", modules))
        assert(Ghost.observe(ghost, message, tick))
        for at = tick + 1, tick + Ghost.MAX_AHEAD do
            Ghost.advance(ghost, at)
            local x, y = Ghost.pose(ghost, 1)
            assert(onCourse(x, y), "the ghost stays on the course")
        end
        local _, _, _, info = Ghost.pose(ghost, 1)
        assert(ghost.wallContacts <= Ghost.WALL_STEPS, "costly steps per report: " .. ghost.wallContacts)
        if hit then
            hits = hits + 1
            if ghost.wallContacts == 0 then avoided = avoided + 1
            elseif ghost.slides > 0 then slid = slid + 1
            else stops = stops + 1 end
        end
        if info.blocked then
            local steps = ghost.steps
            Ghost.advance(ghost, tick + Ghost.MAX_AHEAD + 30)
            assert(ghost.steps == steps, "a stopped ghost takes no more steps")
        end
    end
    assert(hits >= 3 and avoided >= 1 and avoided + slid + stops == hits)

    -- A kart that really scraped a wall: every tick at which the driven kart
    -- touched one becomes a report, continued for half a second. The ghost
    -- drives on along the wall, its drawn heading never jumps, and it ends
    -- nearer the kart than a ghost left standing at the wall would be.
    local cases, slides, nearer, standing = 0, 0, 0, 0
    local _, wallStates, wallKeys, wallRaces = drive("stormwind_city", "goblin_mortar_trike", 3600)
    for tick = 2, #wallStates - 40 do
        if wallStates[tick].impacts > wallStates[tick - 1].impacts and wallStates[tick - 1].impacts == wallStates[tick - 2].impacts then
            local message = report(wallStates[tick], wallKeys[tick], wallRaces[tick])
            assert(message.wall, "the report says the kart is at a wall")
            local ghost = assert(Ghost.new(track, "goblin_mortar_trike", modules))
            assert(Ghost.observe(ghost, message, tick))
            local _, _, last = Ghost.pose(ghost, 1)
            for at = tick + 1, tick + 30 do
                Ghost.advance(ghost, at)
                local x, y, heading = Ghost.pose(ghost, 1)
                assert(onCourse(x, y), "a sliding ghost stays on the course")
                assert(math.abs(shortest(heading - last)) < 0.4, "the drawn heading turns, it does not jump")
                last = heading
            end
            assert(ghost.wallContacts <= Ghost.WALL_STEPS)
            local x, y = Ghost.pose(ghost, 1)
            local truth = wallStates[tick + 30]
            cases, slides = cases + 1, slides + (ghost.slides > 0 and 1 or 0)
            nearer = nearer + dist(x, y, truth.x, truth.y)
            standing = standing + dist(message.x, message.y, truth.x, truth.y)
        end
    end
    assert(cases >= 5 and slides >= 3, ("wall contacts driven: %d, slid: %d"):format(cases, slides))
    assert(nearer < 0.6 * standing, ("half a second after a wall: %.0f units from the kart on average, %.0f if left standing")
        :format(nearer / cases, standing / cases))

    -- A slide is not followed for long: SLIDE_TICKS after the first one the
    -- ghost stands, whatever the report's age.
    do
        local found
        for tick = 2, #wallStates - 100 do
            if wallStates[tick].impacts > wallStates[tick - 1].impacts then
                local ghost = assert(Ghost.new(track, "goblin_mortar_trike", modules))
                assert(Ghost.observe(ghost, report(wallStates[tick], wallKeys[tick], wallRaces[tick]), tick))
                Ghost.advance(ghost, tick + Ghost.MAX_AHEAD)
                if ghost.slides > 0 and ghost.wallStops == 0 then
                    local _, _, _, info = Ghost.pose(ghost, 1)
                    assert(info.blocked and info.ahead <= Ghost.SLIDE_TICKS + Ghost.WALL_STEPS + 1,
                        "continued " .. info.ahead .. " ticks after a slide")
                    found = true
                    break
                end
            end
        end
        assert(found, "a slide that ran its time")
    end

    -- Head on (a plain wall across the way, on a course that only answers
    -- what the ground is): one contact, and the ghost stands.
    local plain = {surfaceAt=function(x) return x < 400 and "road" or "wall" end}
    local toward = {}
    for key, value in pairs(states[500]) do toward[key] = value end
    toward.x, toward.y, toward.heading, toward.speed, toward.surface = 380, 100, 0, 150, "road"
    toward.steering, toward.slipAngle, toward.drifting, toward.driftDirection, toward.driftTicks = 0, 0, false, 0, 0
    local facing = report(toward, {accelerate=true}, races[500])
    local ghost = assert(Ghost.new(plain, "basic", modules))
    assert(Ghost.observe(ghost, facing, 500))
    Ghost.advance(ghost, 560)
    local x, _, _, info = Ghost.pose(ghost, 1)
    assert(info.blocked and ghost.wallStops == 1 and ghost.wallContacts == 1 and ghost.slides == 0 and x < 400)
    -- The wire rounds a place to a quarter unit: a kart reported touching a
    -- wall from a hair inside it is continued from the open ground beside it;
    -- one reported deeper, or not said to touch a wall, is not continued, so
    -- Physics never starts inside a wall.
    local function beside(x, touching)
        toward.x, toward.heading, toward.surface = x, pi / 2, touching and "wall" or "road"
        local g = assert(Ghost.new(plain, "basic", modules))
        assert(Ghost.observe(g, report(toward, {accelerate=true}, races[500]), 500))
        Ghost.advance(g, 520)
        local gx, _, _, ginfo = Ghost.pose(g, 1)
        return gx, ginfo.blocked, g.steps
    end
    local gx, stopped, steps = beside(400.25, true)
    assert(not stopped and steps == 20 and gx < 400 and gx > 399.5, "taken as beside the wall: " .. gx)
    gx, stopped, steps = beside(401, true)
    assert(stopped and steps == 0 and gx == 401)
    gx, stopped, steps = beside(400.25, false)
    assert(stopped and steps == 0 and gx == 400.25)
    -- A report from outside the course (a valid message all the same).
    local outside = report(states[500], keys[500], races[500])
    outside.x, outside.y = 1.25, 1.25
    assert(track.surfaceAt(1.25, 1.25) == "wall" or track.surfaceAt(1.25, 1.25) == nil)
    ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, outside, 510))
    Ghost.advance(ghost, 560)
    local y
    x, y, _, info = Ghost.pose(ghost, 1)
    assert(ghost.steps == 0 and info.blocked and x == 1.25 and y == 1.25)
end

-- A correction too long to glide is a jump at once. A change of floor is
-- not: the kart glides, only its layer changes at once.
do
    local track, states, keys, races = drive("mirage_raceway", "basic", 1200)
    local ghost = assert(Ghost.new(track, "basic", modules))
    assert(Ghost.observe(ghost, report(states[100], keys[100], races[100]), 100))
    Ghost.advance(ghost, 100 + Ghost.MAX_AHEAD + 10)
    local standsX, standsY = Ghost.pose(ghost, 1)
    local far
    for tick = 300, 1200 do
        if dist(states[tick].x, states[tick].y, standsX, standsY) > Ghost.SNAP_DISTANCE + 60 then far = tick; break end
    end
    assert(far, "the course is longer than the snap distance")
    assert(Ghost.observe(ghost, report(states[far], keys[far], races[far]), far))
    local x, y = Ghost.pose(ghost, 0)
    assert(ghost.snaps == 1 and dist(x, y, states[far].x, states[far].y) < 0.2, "drawn at the report, both ticks")
    -- Two floors: an open plane on each.
    local floors = {layered=true, surfaceAt=function() return "road" end}
    local layered = assert(Ghost.new(floors, "basic", modules))
    local low = report(states[100], keys[100], races[100])
    local high = report(states[104], keys[104], races[104])
    high.level = 1
    assert(Ghost.observe(layered, low, 100) and Ghost.advance(layered, 104))
    local wasX, wasY = Ghost.pose(layered, 1)
    assert(Ghost.observe(layered, high, 104))
    local lx, ly, _, info = Ghost.pose(layered, 1)
    assert(layered.snaps == 0 and info.level == 1 and dist(lx, ly, wasX, wasY) < 1e-9,
        "the other floor's layer at once, the kart where it was drawn")
    Ghost.advance(layered, 140)
    lx, ly = Ghost.pose(layered, 1)
    assert(dist(lx, ly, layered.state.x, layered.state.y) < 0.01, "and glided to its place")
    -- A track Physics will not take: reports are shown as they come, nothing raises.
    local broken = assert(Ghost.new({surfaceAt=function() error("no such place") end}, "basic", modules))
    assert(Ghost.observe(broken, low, 100) and Ghost.advance(broken, 130))
    local bx, by, _, binfo = Ghost.pose(broken, 1)
    assert(bx == low.x and by == low.y and binfo.blocked and broken.steps == 0)
end

-- Whole runs on real courses, reports as a race sends them, a network of
-- 150 ms with 80 ms of jitter (then a poor one with loss): how far the drawn
-- kart is from the real one, how smoothly it moves, and what it costs.
local shown = {}
for _, case in ipairs({
    {course="mirage_raceway", mean=8, p95=23},
    {course="stormwind_city", mean=9.5, p95=28},
    {course="thunder_bluff_skyway", mean=11, p95=28},
    {course="alterac_valley", mean=9, p95=27},
    {course="undercity_slime", mean=11, p95=31},
    -- A dungeon's corridors and a course on two floors, with the route
    -- driver scraping their walls: rougher, and never a jump.
    {course="scarlet_cathedral", mean=20, p95=62, walls=true},
    {course="warsong_gulch", mean=17, p95=46, walls=true},
}) do
    local kart = "goblin_mortar_trike"
    local track, states, keys, races = drive(case.course, kart, 3600)
    local sent = reports(states, keys, races)
    local rate = #sent / (#states / 60)
    -- At least the regular reports; at most the allowance (four prefixes at
    -- 0.9 a second each, and the 32 that can go at once).
    assert(rate >= 60 / T.INTERVAL - 0.1 and rate <= 3.6 + 32 / (#states / 60) + 0.01,
        case.course .. " reports a second: " .. rate)
    local good, ghost = watch(track, kart, states, deliver(sent, 150, 80))
    assert(good.mean < case.mean and good.p95 < case.p95,
        ("%s: mean %.1f, 95%% %.1f units from the kart"):format(case.course, good.mean, good.p95))
    assert(good.accel95 < 1.3 and good.accelMax < 9 and good.moveMax < 9.2,
        ("%s: drawn speed changes %.2f (95%%), %.2f at most; longest move in a tick %.2f")
            :format(case.course, good.accel95, good.accelMax, good.moveMax))
    assert(good.snaps == 0 and good.steps < 3, case.course .. " physics steps a tick: " .. good.steps)
    -- The costly steps: a few per report at the very most, a handful a minute in practice.
    assert(good.wallContacts <= Ghost.WALL_STEPS * ghost.reports and good.wallContacts < 0.03 * #states,
        case.course .. " wall contacts: " .. good.wallContacts)
    assert(ghost.reports >= #sent - 2 and ghost.reports <= #sent, "every report that arrived in time was used")
    local poor = watch(track, kart, states, deliver(sent, 300, 150, 0.08))
    local told = ("%s on a poor network: mean %.1f, change %.2f, move %.2f, jumps %d")
        :format(case.course, poor.mean, poor.accelMax, poor.moveMax, poor.snaps)
    assert(poor.mean < 2.6 * case.mean, told)
    if case.walls then
        -- Reports lost in a row behind a corner can leave the ghost further
        -- off than a glide covers (SNAP_DISTANCE): then it jumps, rarely.
        assert(poor.snaps <= 1 and (poor.snaps > 0 or (poor.accelMax < 11 and poor.moveMax < 9.2)), told)
    else
        assert(poor.accelMax < 11 and poor.moveMax < 9.2 and poor.snaps == 0, told)
    end
    -- The same deliveries draw the same kart.
    local again = watch(track, kart, states, deliver(sent, 150, 80))
    assert(again.mean == good.mean and again.max == good.max and again.steps == good.steps)
    shown[#shown + 1] = ("%s %.1f/%.1f"):format(case.course, good.mean, good.p95)
end

print("Ghost: physics-continued opponents; exact while keys hold, smooth corrections, waiting, stale, ended, slides "
    .. "along walls, head-on stops, floors, snaps; mean/95% units at 150+80 ms: " .. table.concat(shown, ", "))
