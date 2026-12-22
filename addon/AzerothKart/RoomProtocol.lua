-- The messages of a party race room. Pure codec: no transport, no state.
--
-- A room is a race lobby inside a party or raid: its messages go to the whole
-- group (the group's addon channel), so nobody types a name or a code. Four
-- kinds, all [0-9A-Z] text with fixed fields:
--
--   H  the host's notice, repeated: the room, its phase, the course, and the
--      racers the host has let in (a 4-character hash of each name, the kart,
--      whether ready, racing, ended).
--   M  a member's notice, repeated: its kart and whether it is ready; after a
--      race, how its own run ended (the result it reports for itself). It
--      carries the hash of the name its own client gives it, so a client
--      knows its own notice when the channel names it differently.
--   S  the start, from the host, a few times: the course, a seed, how long
--      until GO from the moment the server relays it, and the grid in order.
--   X  leaving (a member), or closing the room (the host).
--
-- The sender's name is never in the text: the client's event names the
-- sender. A valid message grants nothing by itself (Room.lua decides).
local _, namespace = ...
local Protocol = {VERSION=1, PREFIX="AZKROOM1", MAX_RACERS=8, MAX_BYTES=63, MAX_LEAD_MS=46655,
    MAX_TICKS=108000, MAX_SEED=36 ^ 4 - 1}
local digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local values = {}
for index = 1, #digits do values[digits:byte(index)] = index - 1 end

-- Wire codes. A code is never reused for another course or kart; the courses
-- keep the codes the two-player invitation gave them.
local trackList = {"mirage_raceway", "stormwind_city", "ironforge_gp", "darnassus_canopy", "orgrimmar_canyon",
    "undercity_slime", "thunder_bluff_skyway", "scarlet_graveyard", "scarlet_library", "scarlet_armory",
    "scarlet_cathedral", "warsong_gulch", "arathi_basin", "alterac_valley", "felwood",
    "mount_hyjal", "winterspring"}
local kartList = {"basic", "goblin_mortar_trike", "steam_tank", "dwarven_biker", "dwarf_car", "orc_demolisher",
    "meat_wagon", "glaive_thrower", "gryphon_rider", "gyrocopter", "goblin_drag_car"}
local trackCodes, trackIds, kartCodes, kartIds = {}, {}, {}, {}
for index, id in ipairs(trackList) do trackCodes[id], trackIds[index] = index, id end
for index, id in ipairs(kartList) do kartCodes[id], kartIds[index - 1] = index - 1, id end
Protocol.TRACKS, Protocol.KARTS = trackList, kartList

local phases = {lobby=0, countdown=1, racing=2, results=3}
local phaseNames = {[0]="lobby", [1]="countdown", [2]="racing", [3]="results"}
local statuses = {finished=1, stopped=2, interrupted=3}
local statusNames = {[1]="finished", [2]="stopped", [3]="interrupted"}
local reasons = {left=0, closed=1, combat=2, world=3, error=4}
local reasonNames = {[0]="left", [1]="closed", [2]="combat", [3]="world", [4]="error"}

local function integer(value, low, high)
    return type(value) == "number" and value == value and value >= low and value <= high and value % 1 == 0
end

local function plain(value)
    return type(value) == "table" and getmetatable(value) == nil
end

local function enc(value, width)
    local out = ""
    for _ = 1, width do
        local digit = value % 36
        out = digits:sub(digit + 1, digit + 1) .. out
        value = (value - digit) / 36
    end
    return out
end

local function get(payload, first, last)
    local value = 0
    for index = first, last do value = value * 36 + values[payload:byte(index)] end
    return value
end

local function codeOK(value, length)
    return type(value) == "string" and #value == length and not value:find("[^A-Z0-9]")
end

function Protocol.roomOK(value) return codeOK(value, 4) end
function Protocol.hashOK(value) return codeOK(value, 4) end
function Protocol.knowsTrack(id) return trackCodes[id] ~= nil end
function Protocol.knowsKart(id) return kartCodes[id] ~= nil end

-- A character's name as every client compares it: outer spaces trimmed, runs
-- of spaces single, ASCII letters lowered. nil for anything that cannot be a
-- name (empty, over 96 bytes, control characters or a pipe).
function Protocol.nameKey(name)
    if type(name) ~= "string" or #name < 1 or #name > 96 or name:find("[%z\001-\031\127|]") then return nil end
    local out = name:gsub(" +", " "):match("^ ?(.-) ?$")
    if out == "" then return nil end
    return (out:gsub("[A-Z]", function(c) return string.char(c:byte() + 32) end))
end

-- The 4-character hash a racer is listed under. Two racers of one room never
-- share one (Room.lua refuses the second).
function Protocol.hash(key)
    if type(key) ~= "string" or key == "" then return nil end
    local h = 7
    for index = 1, #key do h = (h * 131 + key:byte(index)) % 1679616 end
    return enc(h, 4)
end

local function header(kind, m)
    if not Protocol.roomOK(m.room) then return nil, "invalid_room" end
    if not integer(m.round, 0, 35) then return nil, "invalid_round" end
    return "1" .. kind .. m.room .. enc(m.round, 1)
end

local function course(m)
    local track = type(m.trackId) == "string" and trackCodes[m.trackId]
    if not track or not integer(m.trackVersion, 1, 1295) or not integer(m.physicsVersion, 1, 1295)
        or not integer(m.laps, 1, 9) then return nil end
    return enc(track, 1) .. enc(m.trackVersion, 2) .. enc(m.physicsVersion, 2) .. enc(m.laps, 1)
end

local function only(message, allowed)
    for field in pairs(message) do
        if not allowed[field] then return false end
    end
    return true
end

local fieldsH = {kind=true, room=true, round=true, phase=true, trackId=true, trackVersion=true, physicsVersion=true,
    laps=true, racers=true}
local fieldsM = {kind=true, room=true, round=true, hash=true, kartId=true, ready=true, result=true}
local fieldsS = {kind=true, room=true, round=true, trackId=true, trackVersion=true, physicsVersion=true, laps=true,
    seed=true, leadMS=true, grid=true}
local fieldsX = {kind=true, room=true, round=true, reason=true}
local fieldsRacer = {hash=true, kartId=true, ready=true, racing=true, ended=true}
local fieldsSlot = {hash=true, kartId=true}
local fieldsResult = {status=true, ticks=true, completedLaps=true, passed=true}

function Protocol.encode(message)
    if not plain(message) then return nil, "invalid_message" end
    local m, kind = message, message.kind
    if kind == "H" then
        if not only(m, fieldsH) then return nil, "invalid_fields" end
        local head, why = header("H", m)
        if not head then return nil, why end
        local phase, body = phases[m.phase], course(m)
        if not phase or type(m.phase) ~= "string" then return nil, "invalid_phase" end
        if not body then return nil, "invalid_course" end
        if not plain(m.racers) or #m.racers < 1 or #m.racers > Protocol.MAX_RACERS then return nil, "invalid_racers" end
        local parts, seen = {head, enc(phase, 1), body, enc(#m.racers, 1)}, {}
        for index, racer in ipairs(m.racers) do
            if not plain(racer) or not only(racer, fieldsRacer) or not Protocol.hashOK(racer.hash) or seen[racer.hash]
                or not kartCodes[racer.kartId] or type(racer.ready) ~= "boolean" or type(racer.racing) ~= "boolean"
                or type(racer.ended) ~= "boolean" then return nil, "invalid_racers" end
            seen[racer.hash] = true
            parts[#parts + 1] = racer.hash .. enc(kartCodes[racer.kartId], 1)
                .. enc((racer.ready and 1 or 0) + (racer.racing and 2 or 0) + (racer.ended and 4 or 0), 1)
            if index > Protocol.MAX_RACERS then return nil, "invalid_racers" end
        end
        for key in pairs(m.racers) do
            if not integer(key, 1, #m.racers) then return nil, "invalid_racers" end
        end
        return table.concat(parts)
    elseif kind == "M" then
        if not only(m, fieldsM) then return nil, "invalid_fields" end
        local head, why = header("M", m)
        if not head then return nil, why end
        if not Protocol.hashOK(m.hash) then return nil, "invalid_hash" end
        if not kartCodes[m.kartId] then return nil, "invalid_kart" end
        if type(m.ready) ~= "boolean" then return nil, "invalid_ready" end
        head = head .. m.hash
        local result = m.result
        if result == nil then return head .. enc(kartCodes[m.kartId], 1) .. (m.ready and "1" or "0") end
        if not plain(result) or not only(result, fieldsResult) or not statuses[result.status]
            or type(result.status) ~= "string" or not integer(result.ticks, 0, Protocol.MAX_TICKS)
            or not integer(result.completedLaps, 0, 9) or not integer(result.passed, 0, 35) then
            return nil, "invalid_result"
        end
        return head .. enc(kartCodes[m.kartId], 1) .. (m.ready and "3" or "2") .. enc(statuses[result.status], 1)
            .. enc(result.ticks, 4) .. enc(result.completedLaps, 1) .. enc(result.passed, 1)
    elseif kind == "S" then
        if not only(m, fieldsS) then return nil, "invalid_fields" end
        local head, why = header("S", m)
        if not head then return nil, why end
        local body = course(m)
        if not body then return nil, "invalid_course" end
        if not integer(m.seed, 0, Protocol.MAX_SEED) or not integer(m.leadMS, 0, Protocol.MAX_LEAD_MS) then
            return nil, "invalid_start"
        end
        if not plain(m.grid) or #m.grid < 1 or #m.grid > Protocol.MAX_RACERS then return nil, "invalid_grid" end
        local parts, seen = {head, body, enc(m.seed, 4), enc(m.leadMS, 3), enc(#m.grid, 1)}, {}
        for _, slot in ipairs(m.grid) do
            if not plain(slot) or not only(slot, fieldsSlot) or not Protocol.hashOK(slot.hash) or seen[slot.hash]
                or not kartCodes[slot.kartId] then return nil, "invalid_grid" end
            seen[slot.hash] = true
            parts[#parts + 1] = slot.hash .. enc(kartCodes[slot.kartId], 1)
        end
        for key in pairs(m.grid) do
            if not integer(key, 1, #m.grid) then return nil, "invalid_grid" end
        end
        return table.concat(parts)
    elseif kind == "X" then
        if not only(m, fieldsX) then return nil, "invalid_fields" end
        local head, why = header("X", m)
        if not head then return nil, why end
        if type(m.reason) ~= "string" or not reasons[m.reason] then return nil, "invalid_reason" end
        return head .. enc(reasons[m.reason], 1)
    end
    return nil, "invalid_kind"
end

local function readCourse(payload, at, message)
    message.trackId = trackIds[get(payload, at, at)]
    message.trackVersion, message.physicsVersion = get(payload, at + 1, at + 2), get(payload, at + 3, at + 4)
    message.laps = get(payload, at + 5, at + 5)
    return message.trackId ~= nil and message.trackVersion >= 1 and message.physicsVersion >= 1
        and message.laps >= 1 and message.laps <= 9
end

function Protocol.decode(payload)
    if type(payload) ~= "string" or #payload < 8 or #payload > Protocol.MAX_BYTES then return nil, "invalid_size" end
    if payload:find("[^A-Z0-9]") then return nil, "invalid_alphabet" end
    if payload:sub(1, 1) ~= "1" then return nil, "invalid_version" end
    local kind = payload:sub(2, 2)
    local message = {kind=kind, room=payload:sub(3, 6), round=get(payload, 7, 7)}
    if kind == "H" then
        if #payload < 21 then return nil, "invalid_size" end
        message.phase = phaseNames[get(payload, 8, 8)]
        if not message.phase then return nil, "invalid_phase" end
        if not readCourse(payload, 9, message) then return nil, "invalid_course" end
        local count = get(payload, 15, 15)
        if count < 1 or count > Protocol.MAX_RACERS or #payload ~= 15 + 6 * count then return nil, "invalid_size" end
        local racers, seen = {}, {}
        for index = 1, count do
            local at = 16 + (index - 1) * 6
            local hash, kart, flags = payload:sub(at, at + 3), kartIds[get(payload, at + 4, at + 4)], get(payload, at + 5, at + 5)
            if seen[hash] or not kart or flags > 7 then return nil, "invalid_racers" end
            seen[hash] = true
            racers[index] = {hash=hash, kartId=kart, ready=flags % 2 == 1, racing=math.floor(flags / 2) % 2 == 1,
                ended=flags >= 4}
        end
        message.racers = racers
        return message
    elseif kind == "M" then
        if #payload ~= 13 and #payload ~= 20 then return nil, "invalid_size" end
        message.hash = payload:sub(8, 11)
        message.kartId = kartIds[get(payload, 12, 12)]
        if not message.kartId then return nil, "invalid_kart" end
        local flags = get(payload, 13, 13)
        if flags > 3 or (flags >= 2) ~= (#payload == 20) then return nil, "invalid_ready" end
        message.ready = flags % 2 == 1
        if flags >= 2 then
            local result = {status=statusNames[get(payload, 14, 14)], ticks=get(payload, 15, 18),
                completedLaps=get(payload, 19, 19), passed=get(payload, 20, 20)}
            if not result.status or result.ticks > Protocol.MAX_TICKS or result.completedLaps > 9 then
                return nil, "invalid_result"
            end
            message.result = result
        end
        return message
    elseif kind == "S" then
        if #payload < 26 then return nil, "invalid_size" end
        if not readCourse(payload, 8, message) then return nil, "invalid_course" end
        message.seed, message.leadMS = get(payload, 14, 17), get(payload, 18, 20)
        local count = get(payload, 21, 21)
        if count < 1 or count > Protocol.MAX_RACERS or #payload ~= 21 + 5 * count then return nil, "invalid_size" end
        local grid, seen = {}, {}
        for index = 1, count do
            local at = 22 + (index - 1) * 5
            local hash, kart = payload:sub(at, at + 3), kartIds[get(payload, at + 4, at + 4)]
            if seen[hash] or not kart then return nil, "invalid_grid" end
            seen[hash] = true
            grid[index] = {hash=hash, kartId=kart}
        end
        message.grid = grid
        return message
    elseif kind == "X" then
        if #payload ~= 8 then return nil, "invalid_size" end
        message.reason = reasonNames[get(payload, 8, 8)]
        if not message.reason then return nil, "invalid_reason" end
        return message
    end
    return nil, "invalid_kind"
end

if type(namespace) == "table" then namespace.RoomProtocol = Protocol end
return Protocol
