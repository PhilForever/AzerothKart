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
-- (then it stands, stale). A wall it meets at a slant turns it along the
-- wall for half a second, as its driver would steer off it; a wall met head
-- on, or the third contact since its last report, stops it there until the
-- next one (a wall contact is the one costly physics step on the city
-- circuits, so a ghost takes at most WALL_STEPS of them per report). A
-- report from off the drivable ground is shown where it says and not
-- continued. Nothing here feeds back into the viewer's kart, race or scores.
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
    WALL_STEPS=3,          -- wall contacts a ghost is continued through per report
    SLIDE_MIN=0.4,         -- a contact that still moves this far in a tick is a slide,
    SLIDE_ALONG=0.2,       -- if it moves forward (cosine between heading and movement)
    SLIDE_AWAY=0.35,       -- how far a sliding ghost turns off the wall (tangent of the angle)
    SLIDE_TICKS=30,        -- and how long it is continued after its first slide
}
local tau, pi = 2 * math.pi, math.pi
local DT = 1 / 60
local atan2 = math.atan2 or math.atan -- Lua 5.1 (the client) and 5.4 (tests)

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
        reports=0, steps=0, corrections=0, snaps=0, wallStops=0, wallSteps=0, wallContacts=0, slides=0}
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
    -- After a slide along a wall the steering and drift keys count as let go.
    local free = not ghost.released
    keys.accelerate, keys.brake, keys.drift = base.accelerate, base.brake, free and base.drift
    local held = free and state.tick - ghost.base.tick < Ghost.STEER_TICKS
    if free and not held and base.drift and state.drifting then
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

-- One physics step. Anything Physics will not take stops the ghost where it
-- is until the next report; so does a wall met head on, and the last wall
-- contact a report allows. A wall met at a slant turns the ghost along it:
-- the driver is steering off it, and a kart standing at the wall until the
-- next report would be the worse guess.
local function step(ghost)
    if ghost.blocked then return false end
    local before = ghost.state
    if ghost.slideUntil and before.tick >= ghost.slideUntil then
        -- Where the driver went after the wall is a guess: no further than this.
        ghost.blocked = true
        return false
    end
    local ok, nextState = pcall(ghost.physics.step, before, keysFor(ghost), DT, ghost.track, ghost.kartId)
    ghost.steps = ghost.steps + 1
    if not ok or type(nextState) ~= "table" or not finite(nextState.x) or not finite(nextState.y)
        or not finite(nextState.heading) then
        ghost.blocked = true
        return false
    end
    ghost.previous, ghost.state = before, nextState
    if nextState.surface ~= "wall" then return true end
    ghost.wallSteps, ghost.wallContacts = ghost.wallSteps + 1, ghost.wallContacts + 1
    local mx, my = nextState.x - before.x, nextState.y - before.y
    local moved = math.sqrt(mx * mx + my * my)
    local hx, hy = math.cos(nextState.heading), math.sin(nextState.heading)
    local along = moved > 0 and (hx * mx + hy * my) / moved or 0
    if ghost.wallSteps >= Ghost.WALL_STEPS or moved < Ghost.SLIDE_MIN or along < Ghost.SLIDE_ALONG
        or not (finite(nextState.speed) and nextState.speed > 0) then
        ghost.blocked, ghost.wallStops = true, ghost.wallStops + 1
        return false
    end
    -- Along the wall, and a little off it: the heading's part that points
    -- into the wall is turned round.
    local ux, uy = mx / moved, my / moved
    local wx, wy = hx - along * ux, hy - along * uy
    local into = math.sqrt(wx * wx + wy * wy)
    local tx, ty = ux, uy
    if into > 1e-6 then tx, ty = ux - Ghost.SLIDE_AWAY * wx / into, uy - Ghost.SLIDE_AWAY * wy / into end
    local turned = shortest(atan2(ty, tx) - nextState.heading)
    nextState.heading = nextState.heading + turned
    nextState.steering, nextState.slipAngle = 0, 0
    -- The drawn kart turns smoothly: its heading's offset takes the turn.
    ghost.offsetHeading = ghost.offsetHeading - turned
    ghost.released, ghost.slides = true, ghost.slides + 1
    ghost.slideUntil = ghost.slideUntil or nextState.tick + Ghost.SLIDE_TICKS
    return true
end

-- Whether a report's kart may be continued: running, and on ground Physics
-- can drive from (not inside a wall, not outside the course). A kart reported
-- touching a wall is continued like any other; the wire rounds its place to
-- a fraction of a unit, which can put it just inside that wall, so the open
-- ground within half a unit is taken as its place. Physics is never asked to
-- continue a kart from inside a wall.
local NEAR_X = {1, 0, -1, 0, 0.7071, -0.7071, -0.7071, 0.7071}
local NEAR_Y = {0, 1, 0, -1, 0.7071, 0.7071, -0.7071, -0.7071}
local function drivable(ghost, message, state)
    if message.status ~= "running" then return false end
    if open(ghost, state.x, state.y, state.level) then return true end
    if message.wall ~= true then return false end
    for radius = 0.25, 0.5, 0.25 do
        for index = 1, 8 do
            local x, y = state.x + NEAR_X[index] * radius, state.y + NEAR_Y[index] * radius
            if open(ghost, x, y, state.level) then
                state.x, state.y = x, y
                return true
            end
        end
    end
    return false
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
    local state, input = ghost.telemetry.unpack(message, ghost.track)
    ghost.base, ghost.state, ghost.previous, ghost.input = message, state, nil, input
    ghost.blocked = not drivable(ghost, message, state)
    ghost.wallSteps, ghost.released, ghost.slideUntil = 0, false, nil
    ghost.onRoad = Ghost.KEEP_TO_ROAD and not ghost.blocked and open(ghost, state.x, state.y, state.level, true)
    ghost.reports = ghost.reports + 1
    continueTo(ghost, tick)
    state = ghost.state
    local dx, dy = 0, 0
    if hadState then dx, dy = oldX - state.x, oldY - state.y end
    -- A kart on another floor glides like any other: only its layer changes at once.
    if hadState and dx * dx + dy * dy <= Ghost.SNAP_DISTANCE * Ghost.SNAP_DISTANCE then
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
