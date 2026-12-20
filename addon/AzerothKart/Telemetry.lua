-- A racer's whole driving state in one 36-character message. Pure Lua.
--
-- A party race's karts do not collide and nobody's kart is steered by
-- another client: each racer reports what its own kart is doing, and the
-- others draw it. To draw it well between reports a receiver continues the
-- reported kart with the same Physics (Ghost.lua), so the report carries
-- everything a physics step reads: the pose, speed, steering, slip, drift
-- and boost counters, and the keys held at that tick. A valid report grants
-- no authority: it never changes the receiver's own kart, race or scores.
--
-- Wire: [0-9A-Z] only (a logged addon message is plain text), fixed fields:
--   1     version "1"                 23-24 steering, (s + 1) * 600
--   2-5   room                        25-26 slip angle, (a + 1.25) * 500
--   6     round (mod 36)              27-28 drift: charging, direction, ticks
--   7-10  tick                        29    drift grace ticks
--   11-13 x, quarter units            30-31 boost ticks
--   14-16 y, quarter units            32    keys: accelerate 1, brake 2,
--   17-19 heading, a turn in 46656          left 4, right 8, drift 16
--   20-22 speed, tenths, + 550        33    ice recovery ticks
--                                     34    status * 4 + level * 2 + on a wall
--                                     35    completed laps   36  gates passed
local _, namespace = ...
local Telemetry = {VERSION=1, BYTES=36, MAX_TICK=108000,
    -- The race's telemetry goes out over these in turn (Throttle.pick). Four
    -- carry up to 3.6 reports a second under the client's allowance.
    PREFIXES={"AZKRL1A", "AZKRL1B", "AZKRL1C", "AZKRL1D"},
    INTERVAL=24,   -- ticks between two reports at the most
    MIN_GAP=10,    -- and at the least
    RESERVE=4}     -- messages of allowance kept back for the regular reports
local digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local values = {}
for index = 1, #digits do values[digits:byte(index)] = index - 1 end
local statuses = {running=0, finished=1, stopped=2, interrupted=3}
local statusNames = {[0]="running", [1]="finished", [2]="stopped", [3]="interrupted"}
local fields = {room=true, round=true, tick=true, x=true, y=true, headingQ=true, speedQ=true,
    steeringQ=true, slipQ=true, drifting=true, driftDirection=true, driftTicks=true, driftGrace=true,
    boostTicks=true, accelerate=true, brake=true, left=true, right=true, drift=true,
    iceRecovery=true, wall=true, level=true, status=true, completedLaps=true, passed=true}
local tau = 2 * math.pi

local function integer(value, low, high)
    return type(value) == "number" and value == value and value >= low and value <= high and value % 1 == 0
end

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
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

function Telemetry.roomOK(value)
    return type(value) == "string" and #value == 4 and not value:find("[^A-Z0-9]")
end

-- message: the fields named in the header as a plain table. Booleans are
-- booleans; nothing is rounded here (Telemetry.pack does that).
function Telemetry.encode(message)
    if type(message) ~= "table" or getmetatable(message) ~= nil then return nil, "invalid_message" end
    for field in pairs(message) do
        if not fields[field] then return nil, "invalid_fields" end
    end
    local m = message
    if not Telemetry.roomOK(m.room) then return nil, "invalid_room" end
    if not integer(m.round, 0, 35) then return nil, "invalid_round" end
    if not integer(m.tick, 0, Telemetry.MAX_TICK) then return nil, "invalid_tick" end
    if type(m.x) ~= "number" or type(m.y) ~= "number" or not integer(m.x * 4, 0, 46655)
        or not integer(m.y * 4, 0, 46655) then return nil, "invalid_position" end
    if not integer(m.headingQ, 0, 46655) then return nil, "invalid_heading" end
    if not integer(m.speedQ, -550, 2600) then return nil, "invalid_speed" end
    if not integer(m.steeringQ, 0, 1200) then return nil, "invalid_steering" end
    if not integer(m.slipQ, 0, 1250) then return nil, "invalid_slip" end
    if type(m.drifting) ~= "boolean" or not integer(m.driftDirection, -1, 1)
        or not integer(m.driftTicks, 0, 60) or not integer(m.driftGrace, 0, 12) then return nil, "invalid_drift" end
    if not integer(m.boostTicks, 0, 600) then return nil, "invalid_boost" end
    for _, key in ipairs({"accelerate", "brake", "left", "right", "drift", "wall"}) do
        if type(m[key]) ~= "boolean" then return nil, "invalid_keys" end
    end
    if not integer(m.iceRecovery, 0, 15) then return nil, "invalid_ice" end
    if not integer(m.level, 0, 1) then return nil, "invalid_level" end
    local status = type(m.status) == "string" and statuses[m.status]
    if not status then return nil, "invalid_status" end
    if not integer(m.completedLaps, 0, 9) or not integer(m.passed, 0, 35) then return nil, "invalid_progress" end
    return table.concat({"1", m.room, enc(m.round, 1), enc(m.tick, 4), enc(m.x * 4, 3), enc(m.y * 4, 3),
        enc(m.headingQ, 3), enc(m.speedQ + 550, 3), enc(m.steeringQ, 2), enc(m.slipQ, 2),
        enc(((m.drifting and 3 or 0) + m.driftDirection + 1) * 61 + m.driftTicks, 2), enc(m.driftGrace, 1),
        enc(m.boostTicks, 2),
        enc((m.accelerate and 1 or 0) + (m.brake and 2 or 0) + (m.left and 4 or 0)
            + (m.right and 8 or 0) + (m.drift and 16 or 0), 1),
        enc(m.iceRecovery, 1), enc(status * 4 + m.level * 2 + (m.wall and 1 or 0), 1),
        enc(m.completedLaps, 1), enc(m.passed, 1)})
end

function Telemetry.decode(payload)
    if type(payload) ~= "string" or #payload ~= Telemetry.BYTES then return nil, "invalid_size" end
    if payload:find("[^A-Z0-9]") then return nil, "invalid_alphabet" end
    if payload:sub(1, 1) ~= "1" then return nil, "invalid_version" end
    local tick = get(payload, 7, 10)
    if tick > Telemetry.MAX_TICK then return nil, "invalid_tick" end
    local speed, steering, slip = get(payload, 20, 22), get(payload, 23, 24), get(payload, 25, 26)
    if speed > 3150 then return nil, "invalid_speed" end
    if steering > 1200 then return nil, "invalid_steering" end
    if slip > 1250 then return nil, "invalid_slip" end
    local drift, grace, boost = get(payload, 27, 28), get(payload, 29, 29), get(payload, 30, 31)
    if drift > 365 or grace > 12 then return nil, "invalid_drift" end
    if boost > 600 then return nil, "invalid_boost" end
    local keys, ice, flags = get(payload, 32, 32), get(payload, 33, 33), get(payload, 34, 34)
    if keys > 31 then return nil, "invalid_keys" end
    if ice > 15 then return nil, "invalid_ice" end
    if flags > 15 then return nil, "invalid_status" end
    local laps = get(payload, 35, 35)
    if laps > 9 then return nil, "invalid_progress" end
    local ticks = drift % 61
    local kind = (drift - ticks) / 61
    local direction = kind % 3 - 1
    return {room=payload:sub(2, 5), round=get(payload, 6, 6), tick=tick,
        x=get(payload, 11, 13) / 4, y=get(payload, 14, 16) / 4, headingQ=get(payload, 17, 19),
        speedQ=speed - 550, steeringQ=steering, slipQ=slip,
        drifting=kind >= 3, driftDirection=direction, driftTicks=ticks, driftGrace=grace, boostTicks=boost,
        accelerate=keys % 2 == 1, brake=math.floor(keys / 2) % 2 == 1, left=math.floor(keys / 4) % 2 == 1,
        right=math.floor(keys / 8) % 2 == 1, drift=math.floor(keys / 16) % 2 == 1,
        iceRecovery=ice, status=statusNames[math.floor(flags / 4)], level=math.floor(flags / 2) % 2,
        wall=flags % 2 == 1, completedLaps=laps, passed=get(payload, 36, 36)}
end

local function clamp(value, low, high)
    return value < low and low or (value > high and high or value)
end

-- Whether a racer sends a report at `tick`: every INTERVAL ticks, and sooner
-- (never within MIN_GAP) when its steering or drift keys are no longer the
-- ones last reported, while more than RESERVE messages of allowance are left.
-- `last` is the tick of the report before (nil: none yet), `lastKeys` the keys
-- it carried, `allowance` what Throttle.total answers.
function Telemetry.due(tick, last, keys, lastKeys, allowance)
    if type(tick) ~= "number" then return false end
    if type(last) ~= "number" then return true end
    local since = tick - last
    if since >= Telemetry.INTERVAL then return true end
    if since < Telemetry.MIN_GAP or type(keys) ~= "table" or type(lastKeys) ~= "table" then return false end
    if type(allowance) ~= "number" or allowance <= Telemetry.RESERVE then return false end
    return (keys.left == true) ~= (lastKeys.left == true) or (keys.right == true) ~= (lastKeys.right == true)
        or (keys.drift == true) ~= (lastKeys.drift == true)
end

-- The message for a kart: a Physics state, the keys held for its last step,
-- and the race's progress. Values are rounded to the wire's steps; a state
-- the wire cannot carry (a kart outside 0..11663.75, say) returns nil.
function Telemetry.pack(room, round, vehicle, input, race)
    if type(vehicle) ~= "table" or type(race) ~= "table" or type(race.laps) ~= "table"
        or type(race.laps.checkpoints) ~= "table" then return nil, "invalid_state" end
    local v = vehicle
    for _, key in ipairs({"x", "y", "heading", "speed"}) do
        if not finite(v[key]) then return nil, "invalid_state" end
    end
    input = type(input) == "table" and input or {}
    local message = {room=room, round=round, tick=v.tick,
        x=math.floor(v.x * 4 + 0.5) / 4, y=math.floor(v.y * 4 + 0.5) / 4,
        headingQ=math.floor((v.heading % tau) / tau * 46656 + 0.5) % 46656,
        speedQ=clamp(math.floor(v.speed * 10 + 0.5), -550, 2600),
        steeringQ=clamp(math.floor(((v.steering or 0) + 1) * 600 + 0.5), 0, 1200),
        slipQ=clamp(math.floor(((v.slipAngle or 0) + 1.25) * 500 + 0.5), 0, 1250),
        drifting=v.drifting == true, driftDirection=v.driftDirection or 0,
        driftTicks=clamp(v.driftTicks or 0, 0, 60), driftGrace=clamp(v.driftGraceTicks or 0, 0, 12),
        boostTicks=clamp(v.boostTicks or 0, 0, 600),
        accelerate=input.accelerate == true, brake=input.brake == true, left=input.left == true,
        right=input.right == true, drift=input.drift == true,
        iceRecovery=clamp(v.iceRecoveryTicks or 0, 0, 15), wall=v.surface == "wall", level=v.level or 0,
        status=race.status, completedLaps=race.laps.completedLaps, passed=race.laps.checkpoints.passed}
    -- A countdown has no wire status; a racer reports only once it runs.
    if not statuses[message.status] then return nil, "invalid_status" end
    return message
end

-- The Physics state a message describes, for Physics.step to continue, and
-- the keys held. `track` supplies what the wire leaves out (the ice under
-- the kart); the result is a fresh table each call.
function Telemetry.unpack(message, track)
    local m = message
    local ticks = m.driftTicks
    local state = {x=m.x, y=m.y, heading=m.headingQ / 46656 * tau, speed=m.speedQ / 10, tick=m.tick,
        impacts=0, drifting=m.drifting, driftDirection=m.driftDirection, driftTicks=ticks,
        driftTier=ticks >= 60 and 2 or (ticks >= 30 and 1 or 0), driftGraceTicks=m.driftGrace,
        boostTicks=m.boostTicks, slipAngle=m.slipQ / 500 - 1.25, steering=m.steeringQ / 600 - 1,
        surface=m.wall and "wall" or "road"}
    if type(track) == "table" then
        if track.layered == true then state.level = m.level end
        if type(track.iceAt) == "function" then
            state.onIce = track.iceAt(m.x, m.y) == true
            state.iceRecoveryTicks = m.iceRecovery
        end
    end
    return state, {accelerate=m.accelerate, brake=m.brake, left=m.left, right=m.right, drift=m.drift}
end

if type(namespace) == "table" then namespace.Telemetry = Telemetry end
return Telemetry
