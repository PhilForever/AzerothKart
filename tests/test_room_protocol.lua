-- The party room's messages (RoomProtocol.lua): exact layouts, bounds, and
-- that nothing malformed decodes. Offline: no delivery is established.
local AK = {}
for _, name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "LayeredTrack", "ScarletCrusade",
        "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "RaceGrid", "RoomProtocol"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local P, Courses, Physics = AK.RoomProtocol, AK.Courses, AK.Physics
assert(P.VERSION == 1 and P.PREFIX == "AZKROOM1" and #P.PREFIX <= 16 and P.MAX_RACERS == 8 and P.MAX_BYTES == 63)

-- Every selectable course and every kart has a wire code; the courses keep
-- the codes of the two-player invitation.
for _, course in ipairs(Courses.LIST) do
    if not course.soon then assert(P.knowsTrack(course.id), course.id) end
end
assert(#P.TRACKS == 17 and P.TRACKS[1] == "mirage_raceway" and P.TRACKS[14] == "alterac_valley"
    and P.TRACKS[15] == "felwood" and P.TRACKS[16] == "mount_hyjal"
    and P.TRACKS[17] == "winterspring", "a new course takes the next code; none moves")
for _, id in ipairs(AK.RaceGrid.KART_IDS) do assert(P.knowsKart(id) and Physics.GetHandling(id), id) end
assert(P.knowsKart("basic") and not P.knowsKart("no_such_kart") and not P.knowsTrack("test_oval"))
assert(#P.KARTS <= 36 and #P.TRACKS < 36)

-- Names compare the same on every client; a hash is four characters.
assert(P.nameKey("  Thrall   Hellscream ") == "thrall hellscream" and P.nameKey("Jaina Proudmoore") == "jaina proudmoore")
assert(P.nameKey("Ünïcode Náme") == "Ünïcode náme", "only ASCII letters are lowered")
assert(P.nameKey("") == nil and P.nameKey("   ") == nil and P.nameKey("a|b") == nil and P.nameKey("a\nb") == nil
    and P.nameKey(("x"):rep(97)) == nil and P.nameKey(12) == nil)
local seen, count = {}, 0
for index = 1, 2000 do
    local hash = P.hash(P.nameKey("Racer Number" .. index))
    assert(P.hashOK(hash))
    if not seen[hash] then seen[hash] = true; count = count + 1 end
end
assert(count >= 1995, "hashes spread: " .. count)
assert(P.hash("thrall hellscream") == P.hash(P.nameKey("THRALL  Hellscream")) and P.hash("") == nil)

local function same(a, b, path)
    path = path or "message"
    assert(type(a) == type(b), path)
    if type(a) ~= "table" then assert(a == b, path .. ": " .. tostring(a) .. " ~= " .. tostring(b)); return end
    for key, value in pairs(a) do same(value, b[key], path .. "." .. tostring(key)) end
    for key in pairs(b) do assert(a[key] ~= nil, path .. " extra " .. tostring(key)) end
end
local function round(message, bytes)
    local payload = assert(P.encode(message))
    assert(#payload == bytes and #payload <= P.MAX_BYTES and not payload:find("[^A-Z0-9]"), payload)
    same(message, assert(P.decode(payload)))
    return payload
end
local function racer(index, ready, racing, ended)
    return {hash=P.hash("racer " .. index), kartId=P.KARTS[index % #P.KARTS + 1], ready=ready == true,
        racing=racing == true, ended=ended == true}
end

-- H: the host's notice.
local host = {kind="H", room="AB12", round=0, phase="lobby", trackId="mirage_raceway", trackVersion=1,
    physicsVersion=12, laps=3, racers={{hash="0000", kartId="basic", ready=false, racing=false, ended=false}}}
assert(round(host, 21) == "1HAB1200" .. "1" .. "01" .. "0C" .. "3" .. "1" .. "0000" .. "0" .. "0")
local full = {kind="H", room="ZZ99", round=35, phase="results", trackId="alterac_valley", trackVersion=1295,
    physicsVersion=1295, laps=9, racers={}}
for index = 1, 8 do full.racers[index] = racer(index, index % 2 == 0, index % 3 == 0, index % 4 == 0) end
round(full, 63)
for _, phase in ipairs({"lobby", "countdown", "racing", "results"}) do
    host.phase = phase; round(host, 21)
end
host.phase = "lobby"
for _, change in ipairs({{"room", "ab12"}, {"room", "ABC"}, {"round", 36}, {"round", 1.5}, {"phase", "paused"},
    {"trackId", "test_oval"}, {"trackVersion", 0}, {"physicsVersion", 1296}, {"laps", 0}, {"laps", 10},
    {"racers", {}}, {"extra", 1}}) do
    local bad = {}
    for key, value in pairs(host) do bad[key] = value end
    bad[change[1]] = change[2]
    assert(P.encode(bad) == nil, "refused: " .. change[1])
end
do
    local nine = {kind="H", room="AB12", round=0, phase="lobby", trackId="mirage_raceway", trackVersion=1,
        physicsVersion=12, laps=3, racers={}}
    for index = 1, 9 do nine.racers[index] = racer(index) end
    assert(P.encode(nine) == nil, "nine racers")
    nine.racers[9] = nil
    nine.racers[8].hash = nine.racers[1].hash
    assert(P.encode(nine) == nil, "one hash twice")
    nine.racers[8] = racer(8); nine.racers[8].kartId = "no_such_kart"
    assert(P.encode(nine) == nil)
    nine.racers[8] = racer(8); nine.racers[8].ready = 1
    assert(P.encode(nine) == nil)
    nine.racers[8] = racer(8); nine.racers.note = true
    assert(P.encode(nine) == nil, "a stray field in the list")
end

-- M: a member's notice, without and with its result.
local member = {kind="M", room="AB12", round=3, hash="0Z9Y", kartId="steam_tank", ready=true}
assert(round(member, 13) == "1MAB123" .. "0Z9Y" .. "2" .. "1")
member.ready = false; assert(round(member, 13):sub(13) == "0")
member.result = {status="finished", ticks=7265, completedLaps=3, passed=0}
assert(round(member, 20) == "1MAB123" .. "0Z9Y" .. "2" .. "2" .. "1" .. "05LT" .. "3" .. "0")
member.ready = true
for _, status in ipairs({"finished", "stopped", "interrupted"}) do
    member.result = {status=status, ticks=P.MAX_TICKS, completedLaps=9, passed=35}
    round(member, 20)
end
for _, bad in ipairs({{status="lost", ticks=1, completedLaps=0, passed=0}, {status="finished", ticks=-1, completedLaps=0, passed=0},
    {status="finished", ticks=P.MAX_TICKS + 1, completedLaps=0, passed=0}, {status="finished", ticks=1, completedLaps=10, passed=0},
    {status="finished", ticks=1, completedLaps=0, passed=36}, {status="finished", ticks=1, completedLaps=0, passed=0, rank=1}}) do
    member.result = bad
    assert(P.encode(member) == nil)
end
member.result = nil
member.hash = "0z9y"; assert(P.encode(member) == nil, "a hash is four of [0-9A-Z]")
member.hash = nil; assert(P.encode(member) == nil)
member.hash = "0Z9Y"
member.kartId = nil; assert(P.encode(member) == nil)

-- S: the start.
local start = {kind="S", room="AB12", round=1, trackId="stormwind_city", trackVersion=3, physicsVersion=12, laps=3,
    seed=0, leadMS=3875, grid={{hash="0A1B", kartId="gyrocopter"}}}
assert(round(start, 26) == "1SAB121" .. "2" .. "03" .. "0C" .. "3" .. "0000" .. "2ZN" .. "1" .. "0A1B" .. "9")
start.seed, start.leadMS, start.grid = P.MAX_SEED, P.MAX_LEAD_MS, {}
for index = 1, 8 do start.grid[index] = {hash=P.hash("racer " .. index), kartId=P.KARTS[index]} end
round(start, 61)
for _, change in ipairs({{"seed", -1}, {"seed", P.MAX_SEED + 1}, {"leadMS", -1}, {"leadMS", P.MAX_LEAD_MS + 1},
    {"grid", {}}, {"trackId", nil}}) do
    local bad = {}
    for key, value in pairs(start) do bad[key] = value end
    if change[2] == nil then bad[change[1]] = nil else bad[change[1]] = change[2] end
    assert(P.encode(bad) == nil, "refused: " .. change[1])
end

-- X: leaving.
for index, reason in ipairs({"left", "closed", "combat", "world", "error"}) do
    assert(round({kind="X", room="AB12", round=0, reason=reason}, 8) == "1XAB120" .. (index - 1))
end
assert(P.encode({kind="X", room="AB12", round=0, reason="bored"}) == nil and P.encode({kind="Q", room="AB12", round=0}) == nil
    and P.encode(nil) == nil and P.encode(setmetatable({}, {})) == nil)

-- Nothing malformed decodes: sizes, alphabet, version, kind, counts, codes.
for _, payload in ipairs({"", "1HAB12", "2HAB12001010C310000" .. "00", "1hAB12001010C31000000", "1QAB1200",
    "1XAB1205", "1XAB12000", "1MAB1230Z9Y2" .. "2", "1MAB1230Z9YZ1", "1MAB1230Z9Y21" .. "05LT30" .. "0",
    "1MAB1230Z9Y22" .. "45LT30", "1MAB1230Z9Y22" .. "1ZZZZ30", "1MAB12321", "1HAB120" .. "4" .. "101" .. "0C" .. "3" .. "1" .. "0000" .. "00",
    "1HAB1200" .. "Z01" .. "0C" .. "3" .. "1" .. "0000" .. "00", "1HAB1200" .. "101" .. "0C" .. "3" .. "2" .. "0000" .. "00",
    "1HAB1200" .. "101" .. "0C" .. "3" .. "2" .. "000000" .. "000000", "1HAB1200" .. "101" .. "0C" .. "3" .. "1" .. "0000" .. "08",
    "1SAB121" .. "2030C3" .. "0000" .. "2ZN" .. "2" .. "0A1B9", "1SAB121" .. "2030C3" .. "0000" .. "2ZN" .. "1" .. "0A1BZ",
    ("1"):rep(64)}) do
    assert(P.decode(payload) == nil, "refused: " .. payload)
end
assert(P.decode(nil) == nil and P.decode(42) == nil)
-- One changed character of a valid message either decodes to a message that
-- encodes back to exactly that text, or is refused; it never raises.
local s, both = 12345, {0, 0}
local function rand(n) s = (s * 16807) % 2147483647; return s % n + 1 end
local alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
for _, base in ipairs({P.encode(full), P.encode(start), P.encode(member), "1XAB1201"}) do
    for _ = 1, 400 do
        local at, digit = rand(#base), rand(36)
        local changed = base:sub(1, at - 1) .. alphabet:sub(digit, digit) .. base:sub(at + 1)
        local ok, message = pcall(P.decode, changed)
        assert(ok, "decode raised on " .. changed)
        if message then
            assert(P.encode(message) == changed, "canonical: " .. changed)
            both[1] = both[1] + 1
        else both[2] = both[2] + 1 end
    end
end
assert(both[1] > 200 and both[2] > 100, "both outcomes: " .. both[1] .. " " .. both[2])

print("RoomProtocol: host, member, start and leave notices; exact layouts, bounds, fuzz")
