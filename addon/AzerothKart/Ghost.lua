-- Another racer's kart between its reports. Pure Lua; display only.
--
-- A report (Telemetry.lua) is that kart's whole driving state at one race
-- tick, with the keys its driver held. Every racer's tick 0 is the same GO,
-- so a ghost is shown at the viewer's own tick: the report is continued with
-- the real Physics up to that tick, and one step each tick after. The driver
-- is assumed to keep the throttle, brake and drift keys as reported; a
-- steering key is assumed held a moment longer and then let go (a drift in
-- progress keeps its steering), and a ghost about to run into a wall steers
-- for the open side, as its driver would.
--
-- When the next report disagrees with what was drawn, the kart is not moved
-- there at once: the difference in position and in speed becomes an offset
-- that settles to nothing like a damped spring, so the drawn kart has no
-- jumps and no sudden changes of speed. A report from ahead of the viewer's
-- tick waits its turn.
--
-- Bounds: a ghost is continued at most MAX_AHEAD ticks past its last report
-- (then it stands, stale); it stops at the first wall it does hit and waits
-- for a report (a wall contact is the one costly physics step on the city
-- circuits); a report on a wall or off the drivable ground is shown where it
-- says and not continued. Nothing here feeds back into the viewer's kart,
-- race or scores.
local _, namespace = ...
local Ghost = {
    MAX_AHEAD=90,          -- ticks a report is continued
    MAX_WAITING=8,         -- reports from ahead of the viewer kept at most
    MAX_CATCH_UP=120,      -- viewer ticks walked one by one after a pause
    STEER_TICKS=10,        -- a reported steering key is held this long
    SETTLE_SECONDS=0.07,   -- time constant of a correction
    WALL_SETTLE_SECONDS=0.16, -- the same for a kart at a wall, between its reports
    CORRECTION_SPEED=4.5,  -- a correction moves the kart at most this fast, units a tick
    SNAP_DISTANCE=200,     -- a correction longer than this is a jump
    STALE_TICKS=150,       -- without a report for this long the ghost is stale
    PROBE_SECONDS=0.60,    -- how far ahead a ghost looks for a wall
    PROBE_MIN=18,          -- and at least this far, world units
    PROBE_ANGLE=0.55,      -- the two side looks, radians
    KEEP_TO_ROAD=true,     -- a kart reported on the road looks for the road's edge
}
local tau, pi = 2 * math.pi, math.pi
local DT = 1 / 60

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

-- modules: {Physics=, Telemetry=}. kartId must be a kart Physics knows.
function Ghost.new(track, kartId, modules)
    if type(track) ~= "table" or type(modules) ~= "table" or type(modules.Physics) ~= "table"
        or type(modules.Telemetry) ~= "table" or type(modules.Physics.step) ~= "function"
        or type(modules.Telemetry.unpack) ~= "function" then return nil, "dependencies" end
    if type(modules.Physics.GetHandling) ~= "function" or not modules.Physics.GetHandling(kartId) then
        return nil, "kart"
    end
    return {track=track, kartId=kartId, physics=modules.Physics, telemetry=modules.Telemetry,
        waiting={}, keys={}, offsetX=0, offsetY=0, offsetVX=0, offsetVY=0, offsetHeading=0, offsetHeadingV=0,
        reports=0, steps=0, corrections=0, snaps=0, wallStops=0}
end

local function shortest(angle)
    return (angle + pi) % tau - pi
end

local function surface(track, x, y, level)
    if type(track.surfaceAt) == "function" then
        if track.layered == true then return track.surfaceAt(x, y, level) end
        return track.surfaceAt(x, y)
    end
    if track.layered == true then return track.isDrivable(x, y, level) and "road" or "wall" end
    return track.isDrivable(x, y) and "road" or "wall"
end

-- Whether a kart could stand at (x, y): false for a wall, for outside the
-- course, and for anything the track will not answer. With `road`, only the
-- road itself counts.
local function open(ghost, x, y, level, road)
    local ok, kind = pcall(surface, ghost.track, x, y, level)
    if road then return ok and kind == "road" end
    return ok and kind ~= nil and kind ~= "wall"
end

-- The keys a ghost drives with at its next step.
local function keysFor(ghost)
    local base, state, keys = ghost.input, ghost.state, ghost.keys
    keys.accelerate, keys.brake, keys.drift = base.accelerate, base.brake, base.drift
    local held = state.tick - ghost.base.tick < Ghost.STEER_TICKS
    if not held and base.drift and state.drifting then
        -- A drift in progress is steered into for as long as it lasts.
        held = (base.left and state.driftDirection == 1) or (base.right and state.driftDirection == -1)
    end
    keys.left, keys.right = held and base.left, held and base.right
    -- A wall ahead (for a kart reported on the road: the road's edge):
    -- steer for the open side.
    local speed = state.speed
    if speed > 30 and Ghost.PROBE_SECONDS > 0 then
        local direction = state.heading - (state.slipAngle or 0)
        local reach = math.max(Ghost.PROBE_MIN, speed * Ghost.PROBE_SECONDS)
        local level, road = state.level, ghost.onRoad
        if not open(ghost, state.x + math.cos(direction) * reach, state.y + math.sin(direction) * reach, level, road) then
            local a = Ghost.PROBE_ANGLE
            local left = open(ghost, state.x + math.cos(direction + a) * reach,
                state.y + math.sin(direction + a) * reach, level, road)
            local right = open(ghost, state.x + math.cos(direction - a) * reach,
                state.y + math.sin(direction - a) * reach, level, road)
            if left ~= right then
                keys.left, keys.right = left, right
            elseif not keys.left and not keys.right then
                -- Both or neither: keep turning the way the kart already turns.
                local steering = state.steering or 0
                keys.left, keys.right = steering > 0.05, steering < -0.05
            end
            ghost.avoided = (ghost.avoided or 0) + 1
        end
    end
    return keys
end

-- One physics step. A hit, or anything Physics will not take, stops the
-- ghost where it is until the next report.
local function step(ghost)
    if ghost.blocked then return false end
    local ok, nextState = pcall(ghost.physics.step, ghost.state, keysFor(ghost), DT, ghost.track, ghost.kartId)
    ghost.steps = ghost.steps + 1
    if not ok or type(nextState) ~= "table" or not finite(nextState.x) or not finite(nextState.y)
        or not finite(nextState.heading) then
        ghost.blocked = true
        return false
    end
    ghost.previous, ghost.state = ghost.state, nextState
    if nextState.surface == "wall" then
        -- Shown at the wall; never slid along it.
        ghost.blocked, ghost.wallStops = true, ghost.wallStops + 1
        return false
    end
    return true
end

-- Whether a report's kart may be continued: running, on ground Physics can
-- drive from (not a wall, not outside the course).
local function drivable(ghost, message)
    return message.status == "running" and not message.wall and open(ghost, message.x, message.y, message.level)
end

local function continueTo(ghost, tick)
    local target = math.min(tick, ghost.base.tick + Ghost.MAX_AHEAD)
    while ghost.state.tick < target and step(ghost) do end
end

local function show(ghost)
    local s = ghost.state
    ghost.shownX, ghost.shownY = s.x + ghost.offsetX, s.y + ghost.offsetY
    ghost.shownHeading = s.heading + ghost.offsetHeading
end

-- Make `message` the ghost's base and continue it to `tick`, where the ghost
-- already stands. The kart stays where it is drawn and keeps the speed it is
-- drawn with: the differences become the offset that settles.
local function adopt(ghost, message, tick)
    local hadState = ghost.state ~= nil
    local oldX, oldY, oldHeading, oldVX, oldVY, oldVH = ghost.shownX, ghost.shownY, ghost.shownHeading, 0, 0, 0
    if hadState and ghost.previousX then
        oldVX, oldVY = oldX - ghost.previousX, oldY - ghost.previousY
        oldVH = shortest(oldHeading - ghost.previousHeading)
    end
    local oldLevel = ghost.level
    local state, input = ghost.telemetry.unpack(message, ghost.track)
    ghost.base, ghost.state, ghost.previous, ghost.input = message, state, nil, input
    ghost.blocked = not drivable(ghost, message)
    ghost.onRoad = Ghost.KEEP_TO_ROAD and not ghost.blocked and open(ghost, message.x, message.y, message.level, true)
    ghost.reports = ghost.reports + 1
    continueTo(ghost, tick)
    state = ghost.state
    ghost.level = state.level or 0
    local dx, dy = 0, 0
    if hadState then dx, dy = oldX - state.x, oldY - state.y end
    if hadState and oldLevel == ghost.level and dx * dx + dy * dy <= Ghost.SNAP_DISTANCE * Ghost.SNAP_DISTANCE then
        -- The new base's own speed at this tick, per tick.
        local vx, vy, vh
        local previous = ghost.previous
        if message.status ~= "running" then
            vx, vy, vh = 0, 0, 0 -- an ended kart stands
        elseif previous and previous.tick == state.tick - 1 then
            vx, vy, vh = state.x - previous.x, state.y - previous.y, shortest(state.heading - previous.heading)
        else
            local direction = state.heading - (state.slipAngle or 0)
            vx, vy, vh = math.cos(direction) * state.speed * DT, math.sin(direction) * state.speed * DT, 0
        end
        ghost.offsetX, ghost.offsetY = dx, dy
        ghost.offsetVX, ghost.offsetVY = oldVX - vx, oldVY - vy
        ghost.offsetHeading = shortest(oldHeading - state.heading)
        ghost.offsetHeadingV = oldVH - vh
        ghost.lastCorrection = math.sqrt(dx * dx + dy * dy)
        if ghost.lastCorrection > 0 then ghost.corrections = ghost.corrections + 1 end
    else
        ghost.offsetX, ghost.offsetY, ghost.offsetVX, ghost.offsetVY = 0, 0, 0, 0
        ghost.offsetHeading, ghost.offsetHeadingV = 0, 0
        ghost.lastCorrection = 0
        if hadState then ghost.snaps = ghost.snaps + 1 end
        -- Nothing to glide from: the tick before is drawn at the same place.
        show(ghost)
        ghost.previousX, ghost.previousY, ghost.previousHeading = ghost.shownX, ghost.shownY, ghost.shownHeading
    end
    show(ghost)
end

-- One viewer tick: the offset settles, a waiting report whose tick has come
-- is taken, the kart is continued.
local function tickOnce(ghost, tick)
    local seconds = ghost.blocked and Ghost.WALL_SETTLE_SECONDS or Ghost.SETTLE_SECONDS
    local w = DT / seconds
    local e = math.exp(-w)
    local bx, by = ghost.offsetVX + w * ghost.offsetX, ghost.offsetVY + w * ghost.offsetY
    local vx, vy = (ghost.offsetVX - w * bx) * e, (ghost.offsetVY - w * by) * e
    local speed = math.sqrt(vx * vx + vy * vy)
    if speed > Ghost.CORRECTION_SPEED then
        -- A long correction is walked at a bounded speed, not rushed.
        vx, vy = vx * Ghost.CORRECTION_SPEED / speed, vy * Ghost.CORRECTION_SPEED / speed
        ghost.offsetX, ghost.offsetY = ghost.offsetX + vx, ghost.offsetY + vy
    else
        ghost.offsetX, ghost.offsetY = (ghost.offsetX + bx) * e, (ghost.offsetY + by) * e
    end
    ghost.offsetVX, ghost.offsetVY = vx, vy
    local bh = ghost.offsetHeadingV + w * ghost.offsetHeading
    ghost.offsetHeading = (ghost.offsetHeading + bh) * e
    ghost.offsetHeadingV = (ghost.offsetHeadingV - w * bh) * e
    ghost.previousX, ghost.previousY, ghost.previousHeading = ghost.shownX, ghost.shownY, ghost.shownHeading
    if ghost.base.status == "running" then continueTo(ghost, tick) end
    show(ghost)
    ghost.tick = tick
    -- The newest waiting report whose tick has come replaces the base.
    local waiting, newest = ghost.waiting, nil
    while waiting[1] and waiting[1].tick <= tick do newest = table.remove(waiting, 1) end
    if newest and newest.tick > ghost.base.tick then adopt(ghost, newest, tick) end
end

-- Bring the ghost to the viewer's race tick (a whole number). Call once per
-- rendered frame after the local simulation.
function Ghost.advance(ghost, tick)
    if type(ghost) ~= "table" or not ghost.state or not finite(tick) then return false end
    tick = math.floor(tick)
    if tick <= ghost.tick then return true end
    if tick - ghost.tick > Ghost.MAX_CATCH_UP then ghost.tick = tick - Ghost.MAX_CATCH_UP end
    for at = ghost.tick + 1, tick do tickOnce(ghost, at) end
    return true
end

-- A decoded, validated report, at the viewer's race tick `tick`. An older
-- report than the ghost's base is dropped; one from ahead of `tick` waits.
function Ghost.observe(ghost, message, tick)
    if type(ghost) ~= "table" or type(message) ~= "table" or not finite(tick) then return false, "invalid" end
    tick = math.floor(tick)
    local base = ghost.base
    if base then
        if message.tick < base.tick then return false, "old" end
        if message.tick == base.tick and message.status == base.status then return false, "duplicate" end
        if base.status ~= "running" and message.status == "running" then return false, "ended" end
    end
    -- A racer that has ended is shown where it ended at once.
    if message.tick > tick and message.status == "running" then
        local waiting = ghost.waiting
        local last = waiting[#waiting]
        if last and message.tick <= last.tick then return false, "old" end
        if #waiting >= Ghost.MAX_WAITING then table.remove(waiting, 1) end
        waiting[#waiting + 1] = message
        if not base then
            -- Shown at its first report meanwhile.
            ghost.tick = tick
            adopt(ghost, message, message.tick)
        end
        return true, "waiting"
    end
    if base then Ghost.advance(ghost, tick) else ghost.tick = tick end
    local waiting = ghost.waiting
    while waiting[1] and waiting[1].tick <= message.tick do table.remove(waiting, 1) end
    adopt(ghost, message, tick)
    return true
end

-- Where to draw the ghost: x, y, heading, then a table of what else the
-- renderer reads (reused between calls). `alpha` (0..1) is the viewer's own
-- fraction of a tick, as for its own kart: the pose between the last two ticks.
function Ghost.pose(ghost, alpha)
    if type(ghost) ~= "table" or not ghost.state then return nil end
    local x, y, heading = ghost.shownX, ghost.shownY, ghost.shownHeading
    if finite(alpha) and alpha < 1 and ghost.previousX then
        if alpha < 0 then alpha = 0 end
        x = ghost.previousX + (x - ghost.previousX) * alpha
        y = ghost.previousY + (y - ghost.previousY) * alpha
        heading = ghost.previousHeading + shortest(heading - ghost.previousHeading) * alpha
    end
    local s, base = ghost.state, ghost.base
    local info = ghost.info or {}
    ghost.info = info
    local running = base.status == "running"
    info.level = s.level or 0
    info.boosting = running and (s.boostTicks or 0) > 0
    info.drifting = running and s.drifting == true
    info.driftTier = running and s.driftTier or 0
    info.ahead = s.tick - base.tick
    info.stale = running and ghost.tick - base.tick > Ghost.STALE_TICKS
    info.blocked = ghost.blocked == true
    info.status = base.status
    info.speed = s.speed
    info.completedLaps, info.passed, info.tick = base.completedLaps, base.passed, base.tick
    return x, y, heading, info
end

if type(namespace) == "table" then namespace.Ghost = Ghost end
return Ghost
