-- A racer's report on the wire (Telemetry.lua): syntax, bounds and what a
-- Physics state loses in it. Offline: no delivery or authority is established.
local AK = {}
for _, name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "LayeredTrack", "ScarletCrusade",
        "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Checkpoints", "Laps", "Race", "Telemetry"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local T, Physics, Courses, Track, Race, Checkpoints, Laps = AK.Telemetry, AK.Physics, AK.Courses, AK.Track, AK.Race,
    AK.Checkpoints, AK.Laps
assert(T.VERSION == 1 and T.BYTES == 36 and #T.PREFIXES == 4)
for _, prefix in ipairs(T.PREFIXES) do
    assert(#prefix <= 16 and not prefix:find("[^A-Z0-9]"), "a prefix the client registers")
end

local function copy(source)
    local out = {}
    for key, value in pairs(source) do out[key] = value end
    return out
end
local function same(a, b)
    for key, value in pairs(a) do assert(b[key] == value, "field differs: " .. tostring(key)) end
    for key in pairs(b) do assert(a[key] ~= nil, "extra field: " .. tostring(key)) end
end
local base = {room="AB12", round=0, tick=0, x=0, y=0, headingQ=0, speedQ=-550, steeringQ=600, slipQ=625,
    drifting=false, driftDirection=0, driftTicks=0, driftGrace=0, boostTicks=0,
    accelerate=false, brake=false, left=false, right=false, drift=false,
    iceRecovery=0, wall=false, level=0, status="running", completedLaps=0, passed=0}
local function with(changes)
    local message = copy(base)
    for key, value in pairs(changes) do message[key] = value end
    return message
end
local function roundtrip(message, expected)
    local before = copy(message)
    local wire = assert(T.encode(message))
    assert(#wire == 36 and not wire:find("[^A-Z0-9]"), "36 characters of [0-9A-Z]")
    if expected then assert(wire == expected, "wire differs: " .. wire) end
    assert(T.encode(message) == wire, "the same message encodes the same")
    same(message, assert(T.decode(wire)))
    same(message, before) -- encode leaves its message alone
    return wire
end

-- The exact layout of the lowest and the highest message.
roundtrip(base, "1AB12" .. "0" .. "0000" .. "000" .. "000" .. "000" .. "000" .. "GO" .. "HD" .. "1P" .. "0" .. "00"
    .. "0" .. "0" .. "0" .. "0" .. "0")
roundtrip(with({room="ZZZZ", round=35, tick=T.MAX_TICK, x=11663.75, y=11663.75, headingQ=46655, speedQ=2600,
    steeringQ=1200, slipQ=1250, drifting=true, driftDirection=1, driftTicks=60, driftGrace=12, boostTicks=600,
    accelerate=true, brake=true, left=true, right=true, drift=true, iceRecovery=15, wall=true, level=1,
    status="interrupted", completedLaps=9, passed=35}),
    "1ZZZZ" .. "Z" .. "2BC0" .. "ZZZ" .. "ZZZ" .. "ZZZ" .. "2FI" .. "XC" .. "YQ" .. "A5" .. "C" .. "GO"
    .. "V" .. "F" .. "F" .. "9" .. "Z")

-- Every field alone, at values around its ends.
for field, list in pairs({
    round={1, 17, 35}, tick={1, 59, 60, 107999}, x={0.25, 100.5, 11663.5}, y={0.75, 5000},
    headingQ={1, 23328, 46654}, speedQ={-549, 0, 2000, 2599}, steeringQ={0, 1, 599, 601, 1199},
    slipQ={0, 1, 624, 626, 1249}, driftDirection={-1, 1}, driftTicks={1, 29, 30, 59, 60},
    driftGrace={1, 11, 12}, boostTicks={1, 48, 78, 599}, iceRecovery={1, 14, 15}, level={1},
    status={"finished", "stopped", "interrupted"}, completedLaps={1, 3, 9}, passed={1, 7, 8, 34},
    drifting={true}, accelerate={true}, brake={true}, left={true}, right={true}, drift={true}, wall={true}}) do
    for _, value in ipairs(list) do roundtrip(with({[field]=value})) end
end
-- The keys are independent bits: every combination survives.
for bits = 0, 31 do
    roundtrip(with({accelerate=bits % 2 == 1, brake=math.floor(bits / 2) % 2 == 1, left=math.floor(bits / 4) % 2 == 1,
        right=math.floor(bits / 8) % 2 == 1, drift=math.floor(bits / 16) % 2 == 1}))
end

-- Nothing outside the wire's steps or bounds is encoded, and nothing is rounded.
for field, list in pairs({
    room={"ab12", "AB1", "AB123", "AB 2", 1234}, round={-1, 36, 0.5}, tick={-1, T.MAX_TICK + 1, 1.5},
    x={-0.25, 11664, 0.1, 0 / 0}, y={-1, 1 / 0, "1"}, headingQ={-1, 46656, 0.5}, speedQ={-551, 2601, 0.5},
    steeringQ={-1, 1201}, slipQ={-1, 1251}, driftDirection={-2, 2, 0.5}, driftTicks={-1, 61},
    driftGrace={-1, 13}, boostTicks={-1, 601}, iceRecovery={-1, 16}, level={-1, 2}, status={"countdown", 1},
    completedLaps={-1, 10}, passed={-1, 36}, drifting={1}, accelerate={"yes"}, wall={0}}) do
    for _, value in ipairs(list) do
        assert(T.encode(with({[field]=value})) == nil, "encoded an invalid " .. field .. ": " .. tostring(value))
    end
end
local extra = copy(base); extra.sequence = 1
assert(T.encode(extra) == nil and T.encode(setmetatable(copy(base), {})) == nil and T.encode("x") == nil)
for _, field in ipairs({"room", "tick", "drifting", "wall", "status"}) do
    local missing = copy(base); missing[field] = nil
    assert(T.encode(missing) == nil, "a message without " .. field)
end

-- Decoding refuses every other size, alphabet, version and out-of-range field.
local wire = roundtrip(base)
assert(T.decode(nil) == nil and T.decode(wire .. "0") == nil and T.decode(wire:sub(1, 35)) == nil)
assert(T.decode(wire:lower()) == nil and T.decode("2" .. wire:sub(2)) == nil and T.decode(wire:sub(1, 35) .. "|") == nil)
local function at(first, text) return wire:sub(1, first - 1) .. text .. wire:sub(first + #text) end
for _, case in ipairs({
    {7, "2BC1"},      -- tick MAX_TICK + 1
    {20, "2FJ"},      -- speed 3151
    {23, "XD"},       -- steering 1201
    {25, "YR"},       -- slip 1251
    {27, "A6"},       -- drift 366
    {29, "D"},        -- grace 13
    {30, "GP"},       -- boost 601
    {32, "W"},        -- keys 32
    {33, "G"},        -- ice 16
    {34, "G"},        -- flags 16
    {35, "A"},        -- laps 10
}) do
    assert(#at(case[1], case[2]) == 36 and T.decode(at(case[1], case[2])) == nil,
        "decoded an out-of-range field at " .. case[1])
end
-- A fuzz: random valid messages survive the wire; one changed character
-- either fails to decode or decodes to a message that encodes back to the
-- same text (the wire is canonical); decode never raises.
local seed = 12345
local function random(n) seed = (seed * 1103515245 + 12345) % 2147483648; return math.floor(seed / 65536) % n end
local digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local decoded, refused = 0, 0
for _ = 1, 600 do
    local room = {}
    for index = 1, 4 do local d = random(36) + 1; room[index] = digits:sub(d, d) end
    local message = with({room=table.concat(room), round=random(36), tick=random(T.MAX_TICK + 1),
        x=random(46656) / 4, y=random(46656) / 4, headingQ=random(46656), speedQ=random(3151) - 550,
        steeringQ=random(1201), slipQ=random(1251), drifting=random(2) == 1, driftDirection=random(3) - 1,
        driftTicks=random(61), driftGrace=random(13), boostTicks=random(601), accelerate=random(2) == 1,
        brake=random(2) == 1, left=random(2) == 1, right=random(2) == 1, drift=random(2) == 1,
        iceRecovery=random(16), wall=random(2) == 1, level=random(2),
        status=({"running", "finished", "stopped", "interrupted"})[random(4) + 1],
        completedLaps=random(10), passed=random(36)})
    local text = roundtrip(message)
    for _ = 1, 8 do
        local index, d = random(36) + 1, random(36) + 1
        local changed = text:sub(1, index - 1) .. digits:sub(d, d) .. text:sub(index + 1)
        local ok, result = pcall(T.decode, changed)
        assert(ok, "decode raised on " .. changed)
        if result then decoded = decoded + 1; assert(T.encode(result) == changed, "not canonical: " .. changed)
        else refused = refused + 1 end
    end
end
assert(decoded > 1000 and refused > 100, ("the fuzz reached both outcomes: %d decoded, %d refused"):format(decoded, refused))

-- A Physics state through the wire: pack rounds to the wire's steps, unpack
-- gives Physics what it reads. Driven on every course for some seconds with
-- changing keys, the unpacked state stays within the steps of the true one,
-- and a physics step from it lands where the true step lands.
local function near(a, b, tolerance, what)
    assert(math.abs(a - b) <= tolerance, ("%s: %s vs %s"):format(what, tostring(a), tostring(b)))
end
local tau = 2 * math.pi
local checked, courses, walled = 0, 0, 0
-- Whether a kart could stand where the wire puts it (Ghost.lua asks the same
-- before it steps a report on).
local function stands(track, state)
    if type(track.surfaceAt) ~= "function" then return true end
    if track.layered == true then return track.surfaceAt(state.x, state.y, state.level) ~= "wall" end
    return track.surfaceAt(state.x, state.y) ~= "wall"
end
for _, course in ipairs(Courses.LIST) do
    if Courses.available(course.id) then
        courses = courses + 1
        local track = Courses.build(course.id, Track.crossesGate)
        local state = Physics.new(track)
        local race = Race.newRunning(track, Checkpoints, Laps, 0)
        local input = {accelerate=true}
        for tick = 1, 600 do
            input.left = tick % 90 < 30
            input.right = tick % 90 >= 60
            input.drift = tick % 200 > 120
            input.brake = tick % 300 > 290
            local previous = state
            state = Physics.step(state, input, 1 / 60, track, "dwarven_biker")
            race = Race.step(race, previous, state, track, Checkpoints, Laps)
            if tick % 7 == 0 and state.x >= 0 and state.y >= 0 then
                local message = assert(T.pack("ROOM", 3, state, input, race))
                local unpacked, keys = T.unpack(assert(T.decode(assert(T.encode(message)))), track)
                checked = checked + 1
                near(unpacked.x, state.x, 0.125, "x"); near(unpacked.y, state.y, 0.125, "y")
                near((unpacked.heading - state.heading + math.pi) % tau - math.pi, 0, tau / 46656, "heading")
                near(unpacked.speed, state.speed, 0.05, "speed")
                near(unpacked.steering, state.steering, 1 / 1200 + 1e-9, "steering")
                near(unpacked.slipAngle, state.slipAngle, 0.001 + 1e-9, "slip")
                assert(unpacked.tick == state.tick and unpacked.drifting == state.drifting
                    and unpacked.driftDirection == state.driftDirection and unpacked.driftTicks == state.driftTicks
                    and unpacked.driftTier == state.driftTier and unpacked.driftGraceTicks == state.driftGraceTicks
                    and unpacked.boostTicks == state.boostTicks and (unpacked.level or 0) == (state.level or 0)
                    and (unpacked.surface == "wall") == (state.surface == "wall"), "the counters are exact")
                if track.iceAt then
                    assert(unpacked.iceRecoveryTicks == state.iceRecoveryTicks, "ice recovery is exact")
                end
                for _, key in ipairs({"accelerate", "brake", "left", "right", "drift"}) do
                    assert(keys[key] == (input[key] == true), "key " .. key)
                end
                assert(message.completedLaps == race.laps.completedLaps
                    and message.passed == race.laps.checkpoints.passed and message.status == race.status)
                -- One step on from both: the wire's rounding does not grow.
                -- A kart a hair off a wall's face can be rounded across it (the
                -- wire's quarter unit, a packed grid's cell edge: a zone run's
                -- undergrowth). Physics is never asked to continue such a
                -- report (Ghost.lua, "drivable"), so it is not stepped here.
                if state.surface ~= "wall" and not stands(track, unpacked) then
                    walled = walled + 1
                elseif state.surface ~= "wall" then
                    local a = Physics.step(state, input, 1 / 60, track, "dwarven_biker")
                    local b = Physics.step(unpacked, input, 1 / 60, track, "dwarven_biker")
                    near(a.x, b.x, 0.3, course.id .. " next x"); near(a.y, b.y, 0.3, course.id .. " next y")
                end
            end
        end
    end
end
assert(courses == 16 and checked > 16 * 60, "every course driven: " .. checked .. " states checked")
assert(walled <= 3, "the wire seldom rounds a kart across a wall's face: " .. walled)

-- States the wire cannot carry are refused, never clipped into a wrong place.
do
    local track = Courses.build("mirage_raceway", Track.crossesGate)
    local state = Physics.new(track)
    local race = Race.newRunning(track, Checkpoints, Laps, 0)
    assert(T.pack("ROOM", 0, state, {}, race))
    local countdown = Race.new(track, Checkpoints, Laps, 0)
    assert(T.pack("ROOM", 0, state, {}, countdown) == nil, "a countdown is not reported")
    local far = copy(state); far.x = 20000
    assert(T.encode(T.pack("ROOM", 0, far, {}, race)) == nil, "a kart outside the wire's range")
    local broken = copy(state); broken.heading = 0 / 0
    assert(T.pack("ROOM", 0, broken, {}, race) == nil and T.pack("ROOM", 0, nil, {}, race) == nil)
    -- A boost longer than the wire's 600 ticks cannot happen (pads are bounded
    -- at 600); speed beyond the wire's range is clamped by pack.
    local fast = copy(state); fast.speed = 400
    assert(T.pack("ROOM", 0, fast, {}, race).speedQ == 2600)
end

-- When a report goes out: at the latest every INTERVAL ticks; sooner when the
-- steering or drift keys changed, never within MIN_GAP, and only while more
-- than RESERVE messages of allowance are left.
do
    local none, left = {accelerate=true}, {accelerate=true, left=true}
    assert(T.due(0, nil, none, nil, 0), "the first report goes at once")
    assert(not T.due(T.INTERVAL - 1, 0, none, none, 32) and T.due(T.INTERVAL, 0, none, none, 0),
        "the regular report needs no spare allowance")
    assert(not T.due(T.MIN_GAP - 1, 0, left, none, 32), "not within the least gap")
    assert(T.due(T.MIN_GAP, 0, left, none, T.RESERVE + 1) and not T.due(T.MIN_GAP, 0, left, none, T.RESERVE),
        "a key change needs spare allowance")
    assert(T.due(12, 0, {drift=true}, none, 32) and T.due(12, 0, {right=true}, none, 32))
    assert(not T.due(12, 0, {brake=true}, none, 32) and not T.due(12, 0, {}, none, 32),
        "throttle and brake alone wait for the regular report")
    assert(not T.due(nil, 0, none, none, 32) and not T.due(12, 0, left, nil, 32))
    assert(T.INTERVAL / 60 * #T.PREFIXES * 0.9 > 1, "the regular reports alone fit the allowance")
end

print(("Telemetry: 36-character reports, exact layout, bounds and fuzz; %d driven states on %d courses within the wire's steps")
    :format(checked, courses))
