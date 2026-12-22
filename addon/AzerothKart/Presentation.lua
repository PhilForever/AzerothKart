-- Pure presentation values; never feed them back into simulation.
local _, namespace = ...
local Presentation = {}
local pi, tau = math.pi, 2 * math.pi

local function finite(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

function Presentation.fitViewport(worldWidth, worldHeight, canvasWidth, canvasHeight)
    assert(finite(worldWidth) and worldWidth > 0 and finite(worldHeight) and worldHeight > 0
        and finite(canvasWidth) and canvasWidth > 0 and finite(canvasHeight) and canvasHeight > 0,
        "finite positive world and canvas dimensions required")
    local scale = math.min(canvasWidth/worldWidth,canvasHeight/worldHeight)
    local width,height = worldWidth*scale,worldHeight*scale
    assert(finite(scale) and scale > 0 and finite(width) and width > 0
        and finite(height) and height > 0, "viewport scale must be representable")
    return {
        scale=scale, offsetX=(canvasWidth-width)/2, offsetY=(canvasHeight-height)/2,
        width=width, height=height, worldWidth=worldWidth, worldHeight=worldHeight,
        canvasWidth=canvasWidth, canvasHeight=canvasHeight,
    }
end

-- Unlike the overview, a camera fills the canvas and exposes a smaller part of
-- the world. Covering the canvas is the minimum zoom, so UVs stay inside the art.
function Presentation.cameraViewport(worldWidth, worldHeight, canvasWidth, canvasHeight, scale)
    assert(finite(worldWidth) and worldWidth > 0 and finite(worldHeight) and worldHeight > 0
        and finite(canvasWidth) and canvasWidth > 0 and finite(canvasHeight) and canvasHeight > 0,
        "finite positive world and canvas dimensions required")
    if scale == nil then scale = 1.5 end
    assert(finite(scale) and scale > 0, "finite positive camera scale required")
    scale = math.max(scale, canvasWidth/worldWidth, canvasHeight/worldHeight)
    local viewWidth,viewHeight = canvasWidth/scale,canvasHeight/scale
    local offsetX,offsetY = (canvasWidth-worldWidth*scale)/2,(canvasHeight-worldHeight*scale)/2
    assert(finite(scale) and finite(viewWidth) and viewWidth > 0
        and finite(viewHeight) and viewHeight > 0 and finite(offsetX) and finite(offsetY),
        "camera scale must be representable")
    return {
        scale=scale, offsetX=offsetX, offsetY=offsetY, width=canvasWidth, height=canvasHeight,
        worldWidth=worldWidth, worldHeight=worldHeight,
        canvasWidth=canvasWidth, canvasHeight=canvasHeight,
        viewWidth=viewWidth, viewHeight=viewHeight, follow=true,
    }
end

local function requireViewport(view, x, y)
    assert(type(view) == "table" and finite(view.scale) and view.scale > 0
        and finite(view.offsetX) and finite(view.offsetY), "finite viewport transform required")
    assert(finite(x) and finite(y), "finite coordinates required")
end

-- Both spaces use a bottom-left origin with positive Y pointing upward. The
-- inverse deliberately accepts points outside the fitted rectangle without clamping.
function Presentation.project(view, x, y)
    requireViewport(view,x,y)
    local px,py = view.offsetX+x*view.scale,view.offsetY+y*view.scale
    assert(finite(px) and finite(py), "projected coordinates must be finite")
    return px,py
end

function Presentation.unproject(view, x, y)
    requireViewport(view,x,y)
    local wx,wy = (x-view.offsetX)/view.scale,(y-view.offsetY)/view.scale
    assert(finite(wx) and finite(wy), "world coordinates must be finite")
    return wx,wy
end

local function requireCamera(view)
    requireViewport(view,0,0)
    assert(view.follow == true and finite(view.worldWidth) and view.worldWidth > 0
        and finite(view.worldHeight) and view.worldHeight > 0
        and finite(view.canvasWidth) and view.canvasWidth > 0
        and finite(view.canvasHeight) and view.canvasHeight > 0
        and finite(view.viewWidth) and view.viewWidth > 0 and view.viewWidth <= view.worldWidth
        and finite(view.viewHeight) and view.viewHeight > 0 and view.viewHeight <= view.worldHeight,
        "bounded camera viewport required")
end

-- Follow the interpolated render pose, not the fixed-step state. Mutating only
-- these two offsets reuses the viewport without per-frame camera allocations.
function Presentation.follow(view, x, y, heading, lookAhead)
    requireCamera(view)
    assert(finite(x) and finite(y) and finite(heading), "finite camera pose required")
    if lookAhead == nil then lookAhead = 60 end
    assert(finite(lookAhead) and lookAhead >= 0, "finite nonnegative camera lookahead required")
    local centerX,centerY = x+math.cos(heading)*lookAhead,y+math.sin(heading)*lookAhead
    assert(finite(centerX) and finite(centerY), "camera target must be representable")
    local left = math.max(0,math.min(view.worldWidth-view.viewWidth,centerX-view.viewWidth/2))
    local bottom = math.max(0,math.min(view.worldHeight-view.viewHeight,centerY-view.viewHeight/2))
    view.offsetX,view.offsetY = -left*view.scale,-bottom*view.scale
    return view
end

-- WoW's four-number texture coordinates are left/right/top/bottom, while the
-- simulation uses a bottom-left origin. This is a crop, not a stretched map.
function Presentation.texCoords(view)
    requireCamera(view)
    local left,bottom = -view.offsetX/view.scale,-view.offsetY/view.scale
    return math.max(0,math.min(1,left/view.worldWidth)),
           math.max(0,math.min(1,(left+view.viewWidth)/view.worldWidth)),
           math.max(0,math.min(1,1-(bottom+view.viewHeight)/view.worldHeight)),
           math.max(0,math.min(1,1-bottom/view.worldHeight))
end

-- Axis-aligned world rectangles (gates and perimeter strips) are cropped before
-- UI placement, keeping markers inside the canvas without a clipping API.
function Presentation.clipRect(view, x, y, width, height)
    requireViewport(view,x,y)
    assert(finite(view.canvasWidth) and view.canvasWidth > 0
        and finite(view.canvasHeight) and view.canvasHeight > 0,
        "finite positive canvas dimensions required")
    assert(finite(width) and width >= 0 and finite(height) and height >= 0,
        "finite nonnegative rectangle dimensions required")
    local px,py = Presentation.project(view,x,y)
    local right,top = px+width*view.scale,py+height*view.scale
    assert(finite(right) and finite(top), "rectangle bounds must be representable")
    local left,bottom = math.max(0,px),math.max(0,py)
    right,top = math.min(view.canvasWidth,right),math.min(view.canvasHeight,top)
    if left >= right or bottom >= top then return nil end
    return left,bottom,right-left,top-bottom
end

function Presentation.pose(previous, current, alpha)
    assert(current, "current pose required")
    -- Missing/invalid timing draws the exact latest state. Infinities clamp
    -- naturally below; NaN must be handled before comparisons/arithmetic.
    if type(alpha) ~= "number" or alpha ~= alpha then alpha = 1 end
    if not previous or alpha >= 1 then return current.x, current.y, current.heading end
    if alpha <= 0 then return previous.x, previous.y, previous.heading end

    -- Physics headings may accumulate whole turns. Only the shortest rotation
    -- matters between consecutive states; a half-turn chooses the negative arc.
    local delta = (current.heading - previous.heading + pi) % tau - pi
    return previous.x + (current.x - previous.x) * alpha,
           previous.y + (current.y - previous.y) * alpha,
           previous.heading + delta * alpha
end

-- A remote observation is already old when it arrives. Do not add another
-- snapshot interval by interpolating backwards from its receive time. Build a
-- short display-only forecast once per observation, then sample it without
-- allocations at render cadence. It is an estimate, never authoritative state:
-- unknown braking/steering and clock uncertainty can cause later corrections.
Presentation.MAX_REMOTE_PREDICTION_MS = 500
Presentation.MAX_REMOTE_HORIZON_MS = 2500
local remoteStepMS, remoteMaxSpeed, remoteMaxYaw = 1000 / 60, 260, 3.0

local function remoteHorizon(value)
    if not finite(value) then return Presentation.MAX_REMOTE_PREDICTION_MS end
    return math.max(Presentation.MAX_REMOTE_PREDICTION_MS,
        math.min(Presentation.MAX_REMOTE_HORIZON_MS,value))
end

-- A peer's accepted source timestamps describe its actual update interval,
-- including reduced traffic during native throttling. Local send cadence is
-- not evidence of the peer's cadence. Cover that interval plus bounded jitter
-- without delaying a fresh observation or increasing network traffic.
function Presentation.remoteHorizonFor(previous, current, ageMS, peerIntervalMS)
    local interval=peerIntervalMS
    if not finite(interval) and type(previous)=="table" and type(current)=="table"
        and finite(previous.sampleMS) and finite(current.sampleMS) then
        interval=current.sampleMS-previous.sampleMS
    end
    if not finite(interval) then interval=500 end
    interval=math.max(500,math.min(2000,interval))
    if not finite(ageMS) or ageMS<0 then ageMS=0 end
    return remoteHorizon(ageMS+math.max(1000,interval+300))
end

local function remoteObservation(value)
    return type(value) == "table" and finite(value.x) and finite(value.y)
        and finite(value.heading)
end

function Presentation.buildRemotePath(previous, current, track, horizonMS)
    local validCurrent = remoteObservation(current)
    local source = validCurrent and current or (remoteObservation(previous) and previous)
    if not source then return nil end -- Invalid data must not create a kart at an invented location.
    local x,y,heading = source.x,source.y,source.heading
    local points = {{x=x, y=y, heading=heading}}
    local path = {points=points, stepMS=remoteStepMS,
        maxAgeMS=remoteHorizon(horizonMS), predicted=false,level=source.level or 0}
    if not validCurrent or current.status ~= "running" or not finite(current.speed)
        or type(track) ~= "table" then return path end
    if type(track.resolveMovement) ~= "function" and type(track.isDrivable) ~= "function" then
        return path
    end

    local speed = math.min(remoteMaxSpeed, math.abs(current.speed))
    local facing = heading % tau
    local direction = current.speed < 0 and -1 or 1
    local vx,vy = math.cos(facing)*direction,math.sin(facing)*direction
    local yaw = 0
    if remoteObservation(previous) and finite(previous.sampleMS) and finite(current.sampleMS) then
        local interval = (current.sampleMS-previous.sampleMS)/1000
        -- Adjacent 2 Hz snapshots normally span 0.5s. A zero, reordered or
        -- excessively old baseline does not describe the current turn.
        if finite(interval) and interval > 0 and interval <= 2 then
            local dx,dy = current.x-previous.x,current.y-previous.y
            local distanceSquared = dx*dx+dy*dy
            local reach = remoteMaxSpeed*interval
            local delta = (facing-(previous.heading % tau)+pi) % tau-pi
            if finite(distanceSquared) and distanceSquared > 0
                and distanceSquared <= reach*reach then
                local distance = math.sqrt(distanceSquared)
                vx,vy = dx/distance,dy/distance
                -- The displacement chord describes the middle of the old
                -- interval. Advance its direction to the current tangent;
                -- retaining its offset from facing also preserves drift slip.
                local c,s = math.cos(delta/2),math.sin(delta/2)
                vx,vy = vx*c-vy*s,vx*s+vy*c
            end
            yaw = math.max(-remoteMaxYaw,math.min(remoteMaxYaw,delta/interval))
        end
    end

    -- Turning is independent of translation: a kart can steer while stopped
    -- or at a wall. Keep its bounded observed yaw separate from movement so a
    -- collision cannot reduce rotation to the network's two updates/second.
    -- These copied scalar values never feed back into simulation.
    path.heading,path.yaw = heading,yaw
    path.predicted = yaw ~= 0
    if current.speed == 0 then return path end

    local turn = yaw/60
    local cosTurn,sinTurn = math.cos(turn),math.sin(turn)
    -- At most 150 fixed movement segments, allocated only once per observation.
    -- The optional horizon covers transit plus the next packet interval; the
    -- original three-argument call retains its 500ms/thirty-segment behavior.
    for index=1,math.ceil(path.maxAgeMS/remoteStepMS) do
        local nextVX,nextVY = vx*cosTurn-vy*sinTurn,vx*sinTurn+vy*cosTurn
        local targetX,targetY = x+nextVX*speed/60,y+nextVY*speed/60
        if not finite(targetX) or not finite(targetY) then break end
        local nx,ny,hit = targetX,targetY,false
        if type(track.resolveMovement) == "function" then
            local resolvedLevel
            nx,ny,hit,resolvedLevel = track.resolveMovement(x,y,targetX,targetY,path.level)
            -- Floor is an explicit received fact. Do not predict an opponent
            -- onto another floor before its next authoritative observation.
            if track.layered and resolvedLevel~=path.level then break end
            if not finite(nx) or not finite(ny) then break end
            local dx,dy = nx-x,ny-y
            -- Recovery may move an invalid observation far away; a display
            -- forecast must not turn that into a teleport through the map.
            if dx*dx+dy*dy > (speed/60+1e-6)^2 then break end
            hit = hit or math.abs(nx-targetX) > 1e-6 or math.abs(ny-targetY) > 1e-6
        elseif not track.isDrivable(targetX,targetY,path.level) then
            break
        end
        heading = facing+turn*index
        points[#points+1] = {x=nx, y=ny, heading=heading}
        path.predicted = path.predicted or nx ~= x or ny ~= y or turn ~= 0
        x,y,vx,vy = nx,ny,nextVX,nextVY
        if hit then break end -- Freeze translation at the first wall/solid; never slide onward.
    end
    return path
end

function Presentation.remotePose(path, ageMS)
    if type(path) ~= "table" or type(path.points) ~= "table" or #path.points == 0 then
        return nil,nil,nil,false
    end
    if not finite(ageMS) then ageMS = 0 end
    local age = math.max(0,math.min(remoteHorizon(path.maxAgeMS),ageMS))
    local at = age/remoteStepMS
    local first = math.min(#path.points,math.floor(at)+1)
    local a,b = path.points[first],path.points[math.min(#path.points,first+1)]
    if not remoteObservation(a) or not remoteObservation(b) then return nil,nil,nil,false end
    local alpha = first < #path.points and at-math.floor(at) or 0
    local x,y,heading = Presentation.pose(a,b,alpha)
    if finite(path.heading) and finite(path.yaw) and math.abs(path.yaw) <= remoteMaxYaw then
        heading = path.heading+path.yaw*age/1000
    end
    return x,y,heading,path.predicted and age > 0
end

-- Scalar-only angular reconciliation for a remote display. Network steering
-- changes can replace a forecast abruptly; approach the replacement on the
-- shortest arc without changing its position, physics or packet cadence.
-- The caller retains the returned heading/time; this function has no state.
function Presentation.remoteHeading(previous, target, elapsedMS)
    if not finite(target) then return nil end
    if not finite(previous) then return target end
    if not finite(elapsedMS) then elapsedMS = 0 end
    local step = 6*math.max(0,math.min(100,elapsedMS))/1000
    local delta = (target%tau-previous%tau+pi)%tau-pi
    return previous+math.max(-step,math.min(step,delta))
end

-- Display-only positional error, retained by the caller across forecasts.
-- Remove most small errors over 200ms, with a bounded correction velocity
-- for large steering/braking revisions. Zero elapsed is idempotent; neither
-- remote observations nor authoritative simulation are changed.
function Presentation.remoteCorrection(x, y, elapsedMS)
    if not finite(x) or not finite(y) then return 0,0 end
    if not finite(elapsedMS) then elapsedMS=0 end
    local elapsed=math.max(0,math.min(100,elapsedMS))
    if elapsed==0 then return x,y end
    local length=math.sqrt(x*x+y*y)
    if not finite(length) or length==0 then return 0,0 end
    local remove=math.min(length,400*elapsed/1000,length*(1-math.exp(-elapsed/80)))
    if length-remove<0.01 then return 0,0 end
    local scale=(length-remove)/length
    return x*scale,y*scale
end

function Presentation.meter(state, config)
    assert(state and config, "state and meter config required")
    -- Surface cancellation takes precedence even for a retained/stale charge.
    if state.surface == "wall" or (state.surface == "grass" and state.onIce ~= true) then return 0, "idle" end
    local boostTicks = state.boostTicks or 0
    if boostTicks > 0 then
        -- Both boost tiers share one capacity, so the shorter reward visibly
        -- contains less boost instead of displaying an equally full meter.
        return math.min(1, boostTicks / config.BOOST_TIER2_TICKS), "boost"
    end
    local ticks = state.driftTicks or 0
    if not state.drifting or ticks <= 0 then return 0, "idle" end
    if (state.driftGraceTicks or 0) > 0 then
        return math.min(1, ticks / config.DRIFT_TIER2_TICKS), "holding"
    end
    local phase = "charging"
    if ticks >= config.DRIFT_TIER2_TICKS then phase = "tier2"
    elseif ticks >= config.DRIFT_TIER1_TICKS then phase = "tier1" end
    return math.min(1, ticks / config.DRIFT_TIER2_TICKS), phase
end

-- Kart art metadata: pure data, read-only by convention. Art never feeds
-- collision, gates, input or race timing; quads scale with the same uniform
-- view transform as the world.
-- * A single image (no `frames`) is a strict-overhead, north-facing sprite
--   centred on the kart's physical centre and rotated by heading - pi/2. Its
--   visible texels stay inside the 17x31 world-unit body of the primitive.
-- * A directional sheet (`frames`, `columns`) holds pre-rendered headings:
--   frame k faces heading k * 2pi / frames, counter-clockwise from east, read
--   left to right and top to bottom. The nearest frame is shown unrotated; one
--   frame covers quadWidth x quadHeight world units, and its centre sits
--   (pivotX, pivotY) world units east/north of the kart's position on screen.
-- * A sheet with `phases` holds that many poses of every heading, one after
--   another: frame k of phase p is cell p * frames + k. Its `wings` say how
--   the race plays them (Presentation.wingPhase); phase 0 is the rest pose.
Presentation.KART_FOOTPRINT_WIDTH = 17
Presentation.KART_FOOTPRINT_HEIGHT = 31
Presentation.DEFAULT_KART = "goblin_mortar_trike"
-- The optional line round the player's own kart (Settings: "Outline my
-- kart"). Each sheet's `outline` is a 512x512 sheet of the same 64 frames
-- (a sheet with phases: half its size, every phase), white, drawn over the
-- kart with the kart's crop, quad and pivot, tinted this colour
-- (scripts/build_kart_outlines.py derives it from the sheet).
Presentation.KART_OUTLINE = {textureWidth = 512, textureHeight = 512, color = {1, 0.92, 0.16}}
local OUTLINES = "Interface\\AddOns\\AzerothKart\\Assets\\Karts\\Outlines\\"
-- Sheets rendered from Warcraft III and World of Warcraft models by
-- scripts/build_wc3_kart.py; see docs/art/karts/ for each model's source,
-- author, terms and credits.
local function sheet(file, name, quad, pivotX, effects)
    return {
        name = name, path = "Interface\\AddOns\\AzerothKart\\Assets\\Karts\\" .. file,
        textureWidth = 1024, textureHeight = 1024, quadWidth = quad, quadHeight = quad,
        frames = 64, columns = 8, pivotX = pivotX, pivotY = 0, effects = effects, outline = OUTLINES .. file,
    }
end
-- A sheet of four phases (2048x2048, 16 frames a row) whose `wings` play
-- them: `cycle` lists the phases of one beat, which takes `beat` seconds;
-- `glide` is the phase held while gliding.
local function winged(entry, wings)
    entry.textureWidth, entry.textureHeight, entry.columns, entry.phases = 2048, 2048, 16, 4
    entry.wings = wings
    return entry
end
Presentation.KART_SPRITES = {
    -- Rendered from World of Warcraft's goblin rocket car (Blizzard
    -- Entertainment), Mirage Raceway's own; see docs/art/karts/goblin-pod-racer.md.
    -- It replaced the original Goblin Drag Car in the same slot, so the id
    -- (saved choices, multiplayer kart codes) is unchanged.
    goblin_drag_car = sheet("GoblinPodRacer.tga", "Goblin Pod Racer", 44, 1.2, {
        wheels = {{-12.6, 0.8}, {-12.6, -4.9}},          -- the cart's two wheels
        exhausts = {{2.3, 7.6, 3.0}, {2.4, -8.1, 2.9}},  -- the rocket pods' tails
        view = {0.8, 0.6},
    }),
    -- Rendered from the Warcraft III Goblin Mortar Trike model by erwtenpeller
    -- and Chriz (Vast Graphics); see docs/art/karts/goblin-mortar-trike.md.
    goblin_mortar_trike = {
        name = "Goblin Mortar Trike",
        path = "Interface\\AddOns\\AzerothKart\\Assets\\Karts\\GoblinMortarTrike.tga",
        textureWidth = 1024, textureHeight = 1024, -- texels; 8x8 sheet of 128x128 frames
        quadWidth = 41, quadHeight = 41,           -- world units per frame; 3.12 texels per unit
        frames = 64, columns = 8,                  -- 5.625 degrees between headings
        pivotX = 3, pivotY = 0,                    -- frame centre offset; room for the south-east shadow
        outline = OUTLINES .. "GoblinMortarTrike.tga",
        -- Effect anchors from the model: the rear tyres' trailing edge (the
        -- model's own wheel-dust emitters) and its two exhaust stacks.
        effects = {
            wheels = {{-5.9, 6.0}, {-5.9, -6.0}},
            exhausts = {{-13.9, 5.4, 10.6}, {-14.8, -4.9, 10.5}},
            view = {0.8, 0.6},                     -- the sheet camera's tilt (cos, sin)
        },
    },
    -- Anchors below come from build_wc3_kart.py --emitters: each model's own
    -- exhaust and dust emitters and its lowest geometry. Flyers' "wheels" put
    -- dust on the ground under them; a gryphon leaves wingtip trails instead
    -- of exhaust flame.
    steam_tank = sheet("SteamTank.tga", "Steam Tank", 45, 3.7, {
        wheels = {{-7.9, 7.4}, {-7.9, -7.6}},
        exhausts = {{-12.9, 7.9, 12.9}, {-12.9, -8.2, 12.9}},  -- its two smoke stacks
        view = {0.8, 0.6},
    }),
    dwarven_biker = sheet("DwarvenBiker.tga", "Dwarven Biker", 41, 3, {
        wheels = {{-5.5, 6.0}, {-5.5, -6.0}},
        exhausts = {{-13.6, 5.4, 10.6}, {-14.4, -4.9, 10.5}},
        view = {0.8, 0.6},
    }),
    -- Its wings beat while it flies and spread in a glide while it boosts
    -- (the owner, 2026-10-26): four phases from the model's own flying
    -- loops, the rest pose, the beat's top and bottom, and the glide. The
    -- raised wings and their shadow need a larger frame window (58 units);
    -- the wind trails leave the glide's wingtips.
    gryphon_rider = winged(sheet("GryphonRider.tga", "Gryphon Rider", 58, 4.5, {
        wheels = {{-6, 3}, {-6, -3}}, exhausts = {},
        trails = {{4, 20.2, 13.5}, {4, -20.2, 13.5}},           -- the glide's wingtips
        view = {0.8, 0.6},
    }), {cycle = {0, 1, 0, 2}, glide = 3, beat = 0.667}),
    gyrocopter = sheet("Gyrocopter.tga", "Gyrocopter", 58, 4, {
        wheels = {{-3.4, 6.5}, {-3.4, -6.5}},                  -- skids, 4 units up
        exhausts = {{-3.4, 8.6, 14.7}, {-3.4, -8.6, 14.7}},    -- the wing engines
        view = {0.8, 0.6},
    }),
    -- Warcraft III's own vehicles (Blizzard Entertainment), from the owner's
    -- install; see docs/art/karts/roster.md. A cart without an engine leaves
    -- pale wind from its rear wheels when boosting instead of exhaust flame.
    dwarf_car = sheet("DwarfCar.tga", "Dwarf Car", 47, 3.4, {
        wheels = {{-7.5, 7.3}, {-7.5, -7.3}},
        exhausts = {{-13.8, 0, 9.2}},                          -- its steam pipe
        view = {0.8, 0.6},
    }),
    orc_demolisher = sheet("OrcDemolisher.tga", "Orc Demolisher", 46.5, 4.6, {
        wheels = {{-11.4, 7.0}, {-11.4, -7.0}},
        exhausts = {{-9.4, 3.8, 17.3}, {-9.4, -3.7, 17.3}},    -- its two burning pots
        view = {0.8, 0.6},
    }),
    meat_wagon = sheet("MeatWagon.tga", "Meat Wagon", 43.5, 4, {
        wheels = {{-8.2, 6.5}, {-8.2, -6.5}}, exhausts = {},
        trails = {{-8.2, 6.5, 3}, {-8.2, -6.5, 3}},
        view = {0.8, 0.6},
    }),
    glaive_thrower = sheet("GlaiveThrower.tga", "Glaive Thrower", 42, 2.8, {
        wheels = {{-9.9, 7.5}, {-9.9, -7.5}}, exhausts = {},
        trails = {{-9.9, 7.5, 3}, {-9.9, -7.5, 3}},
        view = {0.8, 0.6},
    }),
}
-- The Kart button's cycle while stopped. All share a 17x31 physics body;
-- Physics owns handling profiles independently of sprite metadata.
Presentation.KART_ORDER = {
    "goblin_mortar_trike", "steam_tank", "dwarven_biker", "dwarf_car", "orc_demolisher", "meat_wagon",
    "glaive_thrower", "gryphon_rider", "gyrocopter", "goblin_drag_car",
}

-- The kart after `id` in KART_ORDER (wrapping); the first for an unknown id.
function Presentation.nextKart(id)
    local order = Presentation.KART_ORDER
    for index, kart in ipairs(order) do
        if kart == id then return order[index % #order + 1] end
    end
    return order[1]
end
-- Nearest directional frame (0-based) for a heading in radians.
function Presentation.kartFrame(sprite, heading)
    assert(type(sprite) == "table" and type(sprite.frames) == "number" and finite(heading),
        "directional sprite and finite heading required")
    return math.floor((heading % tau) / tau * sprite.frames + 0.5) % sprite.frames
end

-- Texture coordinates (left, right, top, bottom) of one frame of a sheet;
-- `phase` (0-based, default 0) picks the pose of a sheet with phases.
function Presentation.kartFrameCoords(sprite, frame, phase)
    local columns = sprite.columns
    local rows = sprite.frames * (sprite.phases or 1) / columns
    local index = (phase or 0) * sprite.frames + frame
    local column, row = index % columns, math.floor(index / columns)
    return column / columns, (column + 1) / columns, row / rows, (row + 1) / rows
end

-- The pose of a winged sheet at `time` seconds of a visual clock: its glide
-- while `gliding`, otherwise the step of its beat (`wings.cycle`, one beat
-- every `wings.beat` seconds). 0, the rest pose, for a sheet without wings or
-- an unreadable time. Presentation only: the caller chooses the clock and
-- what counts as gliding; nothing here reads or writes simulation state.
function Presentation.wingPhase(sprite, time, gliding)
    local wings = type(sprite) == "table" and sprite.wings
    if type(wings) ~= "table" then return 0 end
    if gliding then return wings.glide end
    if not finite(time) then return 0 end
    local cycle = wings.cycle
    local step = math.floor(time % wings.beat / wings.beat * #cycle) % #cycle
    return cycle[step + 1]
end

-- Drift and boost effects. Presentation-only particles: dust and sparks in the
-- meter's tier colours from the rear tyres while drifting, a flame and soot
-- from the exhausts while boosting. advanceEffects reads two simulation states
-- and never writes them. Effect time is the interpolated tick, so effects
-- freeze with the race and the same states always give the same particles.
-- Positions and sizes are world units. Anchors are in the kart's own frame
-- (+x forward, +y left, z up); `view` is the art's camera tilt (cos, sin), so
-- an anchor lands where the sprite draws that point.
Presentation.EFFECTS = {
    particlesPath = "Interface\\AddOns\\AzerothKart\\Assets\\Effects\\Particles.tga",
    flamePath = "Interface\\AddOns\\AzerothKart\\Assets\\Effects\\Flame.tga",
    particlesWidth = 256, particlesHeight = 128, -- smoke row, then two spark rows
    smokeCell = 64, smokeVariants = 4,
    sparkCell = 32, sparkDirections = 16, sparkColumns = 8, sparkTop = 64,
    flameWidth = 512, flameHeight = 256,         -- flame k points along heading k * 2pi/32
    flameCell = 64, flameDirections = 32, flameColumns = 8,
    smokeCount = 20, sparkCount = 14, flameCount = 2, -- pools; each flame has two layers
    sparkColors = {[0] = {0.40, 0.68, 1.00}, {1.00, 0.80, 0.16}, {1.00, 0.36, 0.78}}, -- charging, tier 1, tier 2
    sootColor = {0.24, 0.22, 0.21}, trailColor = {0.97, 0.97, 0.95},
    flameOuter = {1.00, 0.52, 0.12}, flameInner = {1.00, 0.93, 0.62}, flameInnerScale = 0.6,
    flameReach = 14,                             -- pipe to cell edge at full boost, world units
}
-- Overhead art without effect data (the primitive kart): the rear corners.
Presentation.DEFAULT_EFFECT_ANCHORS = {
    wheels = {{-13, 7}, {-13, -7}}, exhausts = {{-15.5, 0, 0}}, view = {1, 0},
}

local atan2 = math.atan2 or math.atan
local EFFECT_GAP = 30 -- a longer jump between ticks (new run, track change) restarts effects

local function cellCoords(x, y, size, width, height)
    return x / width, (x + size) / width, y / height, (y + size) / height
end

-- Texture coordinates (left, right, top, bottom) of one effect cell.
function Presentation.effectCoords(kind, cell)
    local E = Presentation.EFFECTS
    if kind == "smoke" then
        return cellCoords(cell * E.smokeCell, 0, E.smokeCell, E.particlesWidth, E.particlesHeight)
    elseif kind == "spark" then
        return cellCoords((cell % E.sparkColumns) * E.sparkCell,
            E.sparkTop + math.floor(cell / E.sparkColumns) * E.sparkCell, E.sparkCell,
            E.particlesWidth, E.particlesHeight)
    end
    assert(kind == "flame", "smoke, spark or flame cell required")
    return cellCoords((cell % E.flameColumns) * E.flameCell,
        math.floor(cell / E.flameColumns) * E.flameCell, E.flameCell, E.flameWidth, E.flameHeight)
end

local function newParticle()
    return {on=false, born=0, life=1, x=0, y=0, vx=0, vy=0, rise=0,
            s0=1, s1=1, a0=1, r=1, g=1, b=1, cell=0, spark=false}
end

function Presentation.clearEffects(fx)
    for _,p in ipairs(fx.smoke) do p.on = false end
    for _,p in ipairs(fx.sparks) do p.on = false end
    for _,f in ipairs(fx.flames) do f.on = false end
    fx.tick, fx.seed, fx.puffs, fx.boost = nil, 20261020, 0, 0
end

-- Fixed pools, allocated once; spawning reuses the oldest slot.
function Presentation.newEffects()
    local E = Presentation.EFFECTS
    local fx = {smoke={}, sparks={}, flames={}, nextSmoke=1, nextSpark=1, now=0}
    for i = 1, E.smokeCount do fx.smoke[i] = newParticle() end
    for i = 1, E.sparkCount do fx.sparks[i] = newParticle() end
    for i = 1, E.flameCount do
        fx.flames[i] = {on=false, ox=0, oy=0, cell=0, size=0, alpha=0, front=true}
    end
    Presentation.clearEffects(fx)
    return fx
end

-- Park-Miller steps: exact in Lua 5.1 doubles and Lua 5.4 integers alike.
local function random(fx)
    fx.seed = fx.seed * 16807 % 2147483647
    return fx.seed / 2147483647
end

local function hash01(n)
    local value = (n % 2147483646 + 1) * 16807 % 2147483647
    return value * 16807 % 2147483647 / 2147483647
end

local function take(fx, list, key)
    local index = fx[key]
    fx[key] = index % #list + 1
    return list[index]
end

-- Where the art shows a kart-frame anchor, plus the anchor's northward offset.
local function anchorAt(anchor, x, y, c, s, view)
    local wx, wy = anchor[1] * c - anchor[2] * s, anchor[1] * s + anchor[2] * c
    return x + wx, y + wy * view[1] + (anchor[3] or 0) * view[2], wy
end

local function puff(fx, born, x, y, vx, vy, rise, s0, s1, life, a0, color)
    local p = take(fx, fx.smoke, "nextSmoke")
    p.on, p.born, p.life, p.spark = true, born, life, false
    p.x, p.y, p.vx, p.vy, p.rise = x, y, vx, vy, rise
    p.s0, p.s1, p.a0 = s0, s1, a0
    p.r, p.g, p.b = color[1], color[2], color[3]
    fx.puffs = fx.puffs + 1
    p.cell = fx.puffs % Presentation.EFFECTS.smokeVariants
end

local function spark(fx, born, x, y, vx, vy, life, size, color)
    local E = Presentation.EFFECTS
    local p = take(fx, fx.sparks, "nextSpark")
    p.on, p.born, p.life, p.spark = true, born, life, true
    p.x, p.y, p.vx, p.vy, p.rise = x, y, vx, vy, 0
    p.s0, p.s1, p.a0 = size, size, 1
    p.r, p.g, p.b = color[1], color[2], color[3]
    p.cell = math.floor(atan2(vy, vx) % tau / tau * E.sparkDirections + 0.5) % E.sparkDirections
end

-- One simulation step's emission; `born` is the step's start, (x, y, heading)
-- the pose there and (kvx, kvy) the kart's travel per tick.
local function emit(fx, tick, x, y, heading, kvx, kvy, state, options)
    local E, anchors = Presentation.EFFECTS, options.anchors
    local view, c, s = anchors.view, math.cos(heading), math.sin(heading)
    local born = tick - 1
    if state.drifting then
        local tier = state.driftTier or 0
        if tick % 2 == 0 then                              -- one wheel per tick, alternating
            local wheels = anchors.wheels
            local wheel = wheels[math.floor(tick / 2) % #wheels + 1]
            local px, py = anchorAt(wheel, x, y, c, s, view)
            puff(fx, born, px, py, -c * 0.35 + kvx * 0.18 + (random(fx) - 0.5) * 0.3,
                -s * 0.35 + kvy * 0.18 + (random(fx) - 0.5) * 0.3, 0,
                5 + random(fx), 15 + 4 * random(fx), 24 + 8 * random(fx), 0.7, options.dust)
        end
        -- A denser, bigger spray as the charge grows; sparse while a steering
        -- correction holds it.
        local every = (state.driftGraceTicks or 0) > 0 and 4 or (tier == 2 and 1 or (tier == 1 and 2 or 3))
        if tick % every == 0 then
            local wheels = anchors.wheels
            local wheel = wheels[math.floor(tick / every) % #wheels + 1]
            local px, py = anchorAt(wheel, x, y, c, s, view)
            local back = 0.6 + 0.6 * random(fx)
            local side = (wheel[2] >= 0 and 1 or -1) * (0.15 + 0.45 * random(fx))
                - (state.driftDirection or 0) * 0.3        -- lean to the outside of the turn
            spark(fx, born, px, py, -c * back - s * side + kvx * 0.35, -s * back + c * side + kvy * 0.35,
                8 + 4 * random(fx), 8 + 1.5 * tier, E.sparkColors[tier] or E.sparkColors[0])
        end
    end
    local boost = state.boostTicks or 0
    if boost > 0 and anchors.trails and tick % 2 == 0 then -- pale wind from a flyer's wingtips
        for _,tip in ipairs(anchors.trails) do
            local px, py = anchorAt(tip, x, y, c, s, view)
            puff(fx, born, px, py, -c * 0.6 + kvx * 0.4, -s * 0.6 + kvy * 0.4, 0,
                2.5, 7 + random(fx), 14 + 4 * random(fx), 0.55, E.trailColor)
        end
    end
    if boost > 0 and #anchors.exhausts > 0 then
        local pipes = anchors.exhausts
        local burst = fx.boost == 0                         -- the boost just fired
        for n = 1, burst and 2 * #pipes or (tick % 2 == 0 and 1 or 0) do
            local pipe = pipes[(burst and n or math.floor(tick / 2)) % #pipes + 1]
            local px, py = anchorAt(pipe, x, y, c, s, view)
            puff(fx, born, px, py, -c * 0.8 + kvx * 0.3 + (random(fx) - 0.5) * 0.25,
                -s * 0.8 + kvy * 0.3 + (random(fx) - 0.5) * 0.25, 0.06,
                4, (burst and 17 or 13) + 2 * random(fx), 30 + 8 * random(fx), burst and 0.7 or 0.6, E.sootColor)
        end
    end
    fx.boost = boost
end

local function updateFlames(fx, state, heading, now, options)
    local E, anchors = Presentation.EFFECTS, options.anchors
    local boost = state.boostTicks or 0
    local view, c, s = anchors.view, math.cos(heading), math.sin(heading)
    local cell = math.floor((heading + pi) % tau / tau * E.flameDirections + 0.5) % E.flameDirections
    local strength = 0.55 + 0.45 * math.min(1, boost / (options.boostFullTicks or 48))
    local tick = math.floor(now)
    for i,flame in ipairs(fx.flames) do
        local pipe = anchors.exhausts[i]
        flame.on = boost > 0 and pipe ~= nil
        if flame.on then
            local ox, oy, north = anchorAt(pipe, 0, 0, c, s, view)
            local flicker = hash01(tick * 4 + i)
            flame.ox, flame.oy, flame.cell = ox, oy, cell
            flame.size = 2 * E.flameReach * strength * (0.9 + 0.2 * flicker)
            flame.alpha = 0.85 + 0.15 * hash01(tick * 4 + i + 2)
            -- A pipe on the kart's far (north) side burns behind the body;
            -- overhead art has no near side.
            flame.front = view[2] > 0 and north < 1.5
        end
    end
end

-- Advance effects to the drawn pose; returns the effect time in ticks.
-- options: anchors, dust colour and boostFullTicks (the boost that shows the
-- full flame). Only `fx` is written.
function Presentation.advanceEffects(fx, previous, current, alpha, options)
    assert(type(fx) == "table" and type(current) == "table" and type(options) == "table"
        and type(options.anchors) == "table", "effects, current state and options required")
    local tick = current.tick or 0
    if fx.tick == nil or tick < fx.tick or tick - fx.tick > EFFECT_GAP then
        Presentation.clearEffects(fx)
        fx.tick, fx.x, fx.y, fx.heading = tick, current.x, current.y, current.heading
        fx.boost = current.boostTicks or 0
    elseif tick > fx.tick then
        local steps = tick - fx.tick
        local kvx, kvy = (current.x - fx.x) / steps, (current.y - fx.y) / steps
        local turn = (current.heading - fx.heading + pi) % tau - pi
        for j = 1, steps do
            emit(fx, fx.tick + j, fx.x + kvx * (j - 1), fx.y + kvy * (j - 1),
                fx.heading + turn * (j - 1) / steps, kvx, kvy, current, options)
        end
        fx.tick, fx.x, fx.y, fx.heading = tick, current.x, current.y, current.heading
    end
    local _, _, heading = Presentation.pose(previous, current, alpha)
    local now = tick
    if previous and previous ~= current and previous.tick == tick - 1 and type(alpha) == "number"
        and alpha == alpha and alpha < 1 then
        now = tick - 1 + math.max(0, alpha)
    end
    fx.now = now
    updateFlames(fx, current, heading, now, options)
    return now
end

-- A particle's world position, size and opacity at effect time `now`, or nil.
function Presentation.particleAt(p, now)
    if not p.on then return nil end
    local age = now - p.born
    if age < 0 or age >= p.life then return nil end
    local k = age / p.life
    local travel = age * (1 - 0.5 * k)            -- eases to half speed
    local size = p.s0 + (p.s1 - p.s0) * math.sqrt(k)
    local alpha
    if p.spark then alpha = p.a0 * (1 - k * k * k)
    else alpha = p.a0 * math.min(1, age / 3) * (1 - k) * (1 - k) end
    return p.x + p.vx * travel, p.y + p.vy * travel + p.rise * age, size, alpha
end

-- ---------------------------------------------------------------------------
-- Race standings for the HUD and the results: display estimates from each
-- racer's own progress (gates passed, laps, where its kart is drawn). They
-- are never written back into Race and award nothing; a remote racer's
-- progress and finishing tick are what it reported, agreed by nobody.

-- The distance from (x, y) to a gate's segment.
local function toGate(gate, x, y)
    local ax, ay, bx, by = gate.ax, gate.ay, gate.bx, gate.by
    local dx, dy = bx - ax, by - ay
    local length = dx * dx + dy * dy
    local t = length > 0 and ((x - ax) * dx + (y - ay) * dy) / length or 0
    t = t < 0 and 0 or (t > 1 and 1 or t)
    local px, py = ax + dx * t - x, ay + dy * t - y
    return math.sqrt(px * px + py * py)
end

local function count(value, low, high)
    return finite(value) and value >= low and value <= high and value % 1 == 0
end

-- A racer's progress along a course, larger further on: every gate passed in
-- its completed laps and this one, plus a fraction (0 to 0.999) for how far it
-- has come from the previous gate toward the next, by straight distance.
-- nil for anything unreadable (`passed` counts this lap's gates, below the
-- course's gate count).
function Presentation.raceProgress(track, completedLaps, passed, x, y)
    local gates = type(track) == "table" and track.gates
    local total = type(gates) == "table" and #gates or 0
    if total == 0 or not count(completedLaps, 0, 1000) or not count(passed, 0, total - 1)
        or not finite(x) or not finite(y) then return nil end
    local nextGate, previous = gates[passed + 1], gates[passed] or gates[total]
    local fraction = 0
    if previous ~= nextGate then
        local span = toGate(nextGate, (previous.ax + previous.bx) / 2, (previous.ay + previous.by) / 2)
        if span > 0 then fraction = 1 - toGate(nextGate, x, y) / span end
    end
    fraction = fraction < 0 and 0 or (fraction > 0.999 and 0.999 or fraction)
    return completedLaps * total + passed + fraction
end

-- 1 finished, 2 still racing, 3 out of the race (left, lost or stopped).
local function standing(racer)
    if racer.out then return 3 end
    return racer.finishTicks and 1 or 2
end

-- Whether racer `a` places ahead of racer `b`. A racer is a table with
-- `finishTicks` (its finishing tick, from its own start at tick 0) once it
-- has finished, `progress` (Presentation.raceProgress) while it races, and
-- `out` when it has left the race. Finished racers come first, the earlier
-- tick ahead; then racers still racing, the further on ahead; then those out.
-- Allocates nothing (the HUD asks every frame).
function Presentation.ahead(a, b)
    local sa, sb = standing(a), standing(b)
    if sa ~= sb then return sa < sb end
    if sa == 1 then return a.finishTicks < b.finishTicks end
    if sa == 2 then return (a.progress or -1) > (b.progress or -1) end
    return false
end

-- The racers in placing order (a new list; the racers themselves are not
-- copied), each given its `place` from 1. Ties keep the order given.
function Presentation.standings(racers)
    local order = {}
    for index, racer in ipairs(racers) do order[index] = racer end
    for index = 2, #order do                 -- insertion sort: stable, and lists are short
        local racer, slot = order[index], index
        while slot > 1 and Presentation.ahead(racer, order[slot - 1]) do
            order[slot] = order[slot - 1]
            slot = slot - 1
        end
        order[slot] = racer
    end
    for place, racer in ipairs(order) do racer.place = place end
    return order
end

-- "1st", "2nd", "3rd", "4th" ... "11th", "12th", "13th", "21st".
function Presentation.ordinal(n)
    if not count(n, 1, 9999) then return "--" end
    local tens, ones = n % 100, n % 10
    local suffix = "th"
    if tens < 11 or tens > 13 then
        suffix = ones == 1 and "st" or (ones == 2 and "nd" or (ones == 3 and "rd" or "th"))
    end
    return n .. suffix
end

-- Two-floor courses (LayeredTrack.lua): what the renderer reads, never
-- writes. A course's roofs are boxes of its roof picture (world-aligned, the
-- world's size) drawn over the karts on the ground and under those on floor
-- 1; each fades while the player's kart is on the ground in one of its
-- `under` boxes (the rooms below it).

-- Whether (x, y) lies on one of the track's ramps (its `ramps` boxes).
function Presentation.onRamp(track, x, y)
    local ramps = type(track) == "table" and track.ramps
    if type(ramps) ~= "table" or not finite(x) or not finite(y) then return false end
    for i = 1, #ramps do
        local r = ramps[i]
        if x >= r.x and x <= r.x + r.width and y >= r.y and y <= r.y + r.height then return true end
    end
    return false
end

-- Drawn over the roofs: a kart on floor 1, or anywhere on a ramp (no roof
-- stands over a ramp, and a kart climbing one passes its top's edge).
function Presentation.drawnHigh(track, x, y, level)
    return level == 1 or Presentation.onRamp(track, x, y)
end

Presentation.ROOF_FADED, Presentation.ROOF_FADE_DEPTH, Presentation.ROOF_FADE_LEAD = 0.25, 24, 32

-- A roof's opacity: whole, unless the player's kart is on the ground under
-- it or about to be: it starts to fade ROOF_FADE_LEAD units before one of
-- its `under` boxes (a tunnel's mouth) and is down to ROOF_FADED
-- ROOF_FADE_DEPTH units in, so the kart never vanishes under it. `high`: the
-- kart stands above the roof (on floor 1 off the ramps), and the roof stays
-- whole; a kart on a ramp is not, so a roof fades as one drives down a ramp
-- toward the ground beneath it, before the kart drops below it.
function Presentation.roofAlpha(roof, x, y, high)
    if high or type(roof) ~= "table" or type(roof.under) ~= "table" or not finite(x) or not finite(y) then
        return 1
    end
    local lead = Presentation.ROOF_FADE_LEAD
    local depth = -lead
    for i = 1, #roof.under do
        local b = roof.under[i]
        local d = math.min(x - b.x0, b.x1 - x, y - b.y0, b.y1 - y)
        if d > depth then depth = d end
    end
    local t = math.min(1, (depth + lead) / (lead + Presentation.ROOF_FADE_DEPTH))
    return 1 - (1 - Presentation.ROOF_FADED) * t
end

-- Where a roof's box shows on the canvas and its crop of the roof picture:
-- left, bottom, width, height, then left/right/top/bottom texture
-- coordinates; nil when none of it shows.
function Presentation.roofCrop(view, roof)
    local px,py,pw,ph = Presentation.clipRect(view, roof.x0, roof.y0, roof.x1 - roof.x0, roof.y1 - roof.y0)
    if not px then return nil end
    local x0,y0 = Presentation.unproject(view, px, py)
    local x1,y1 = Presentation.unproject(view, px + pw, py + ph)
    local W,H = view.worldWidth, view.worldHeight
    return px, py, pw, ph, x0 / W, x1 / W, 1 - y1 / H, 1 - y0 / H
end

-- A course too big for one picture (every course's stays at most 2048
-- texels a side) has its scenery in tiles (Courses.lua `tiles`): each a picture of
-- the world's box x0..x1, y0..y1, one texel per world unit. Where a tile
-- shows on the canvas and its crop of its own picture, as roofCrop's: left,
-- bottom, width, height, then left/right/top/bottom texture coordinates;
-- nil when none of it shows. Neighbouring tiles share their edge exactly,
-- so the two pieces meet without a gap.
function Presentation.tileCrop(view, tile)
    local px,py,pw,ph = Presentation.clipRect(view, tile.x0, tile.y0, tile.x1 - tile.x0, tile.y1 - tile.y0)
    if not px then return nil end
    local x0,y0 = Presentation.unproject(view, px, py)
    local x1,y1 = Presentation.unproject(view, px + pw, py + ph)
    local W,H = tile.x1 - tile.x0, tile.y1 - tile.y0
    local function unit(v) return math.max(0, math.min(1, v)) end
    return px, py, pw, ph, unit((x0 - tile.x0) / W), unit((x1 - tile.x0) / W),
        unit(1 - (y1 - tile.y0) / H), unit(1 - (y0 - tile.y0) / H)
end

-- A course's canopy (Courses.lua `canopy`, a zone run's): the great trees
-- beside its road, drawn above the karts, so the road runs under their
-- crowns. Each of `trees` ({kind, x, y}) stands at its ground point; its
-- picture is its kind's cell of the canopy's atlas, one texel to the world
-- unit, the ground point `ox`, `oy` from the cell's top left. Where it shows
-- on the canvas and its crop, as atlasCrop's; nil when none of it does.
function Presentation.canopyCrop(view, canopy, tree)
    local cell = canopy.cells[tree[1]]
    return Presentation.atlasCrop(view, tree[2] - cell.ox, tree[3] + cell.oy - cell.h, cell.w, cell.h,
        cell.x, cell.y, cell.w, cell.h, canopy.width, canopy.height)
end

-- A tree's opacity for the player's kart at (x, y): whole while the kart is
-- clear of its crown (the ellipse its picture fills), CANOPY_FADED under the
-- middle of it, evenly between CANOPY_CLEAR and CANOPY_UNDER of the way out.
Presentation.CANOPY_FADED, Presentation.CANOPY_UNDER, Presentation.CANOPY_CLEAR = 0.3, 0.7, 1.08
function Presentation.canopyAlpha(canopy, tree, x, y)
    local cell = canopy.cells[tree[1]]
    local a, b = cell.w / 2, cell.h / 2
    local dx, dy = (x - tree[2] + cell.ox - a) / a, (y - tree[3] - cell.oy + b) / b
    local out = math.sqrt(dx * dx + dy * dy)
    local under, clear = Presentation.CANOPY_UNDER, Presentation.CANOPY_CLEAR
    if not (out < clear) then return 1 end
    local faded = Presentation.CANOPY_FADED
    return faded + (1 - faded) * math.max(0, (out - under) / (clear - under))
end

-- The guiding arrow (a course's `guideArrow`): from (x, y) the way to the
-- lap's next gate, as a heading and a distance; nil when the lap's progress
-- names no next gate. Reads the race's copied checkpoint progress and the
-- course's reviewed route (Courses.route: its `points` and, per gate, the
-- point the route drives to as it crosses that gate): the arrow aims along
-- the route from its nearest point to the kart, looked for between the
-- previous gate's crossing and the next's. Given the kart's `level` and a
-- track that answers isDrivable, it aims at the farthest of GUIDE_LOOKS
-- (fractions of `ahead` units along the route) that the kart could drive to
-- in a straight line on its floor with a few units to spare (clearLine), so
-- round a bend it points along the way the kart can go, not across the
-- corner into a wall, nor grazing it. A third result, true,
-- says the arrow follows a route (it then shows at any distance). With no
-- route, at the middle of the next gate.
Presentation.GUIDE_ARROW = {path="Interface\\AddOns\\AzerothKart\\Assets\\UI\\GuideArrow.tga",
    frames=16, columns=4, size=26, reach=46, ahead=110}
local GUIDE_LOOKS = {1, 0.82, 0.64, 0.46, 0.32, 0.18, 0.08}
local GUIDE_CLEAR_STEP, GUIDE_CLEAR_MARGIN = 3, 3

local function routePoint(p)
    return type(p) == "table" and finite(p.x) and finite(p.y)
end

-- The point `left` units along the route from segment k's fraction t (at the
-- route's end at most).
local function routeAhead(points, count, k, t, left)
    while true do
        local a, b = points[k], points[k + 1]
        if not routePoint(b) then b = a end
        local dx, dy = b.x - a.x, b.y - a.y
        local length = math.sqrt(dx * dx + dy * dy)
        if length * (1 - t) >= left or k + 1 >= count or not routePoint(points[k + 2]) then
            local f = length > 0 and math.min(1, t + left / length) or 1
            return a.x + dx * f, a.y + dy * f
        end
        left = left - length * (1 - t)
        k, t = k + 1, 0
    end
end

-- Whether the straight run from (x, y) to (tx, ty) is drivable on `level`
-- with GUIDE_CLEAR_MARGIN units to spare either side: the line and its two
-- parallels that far off it, each sampled every GUIDE_CLEAR_STEP units (a
-- line that only grazes a wall's corner meets it on one of the parallels).
local function clearLine(track, level, x, y, tx, ty)
    local dx, dy = tx - x, ty - y
    local length = math.sqrt(dx * dx + dy * dy)
    if length <= 0 then return true end
    local n = math.ceil(length / GUIDE_CLEAR_STEP)
    local ox, oy = -dy / length * GUIDE_CLEAR_MARGIN, dx / length * GUIDE_CLEAR_MARGIN
    local drivable = type(track.isGuideDrivable) == "function" and track.isGuideDrivable or track.isDrivable
    for k = 1, n do
        local f = k / n
        local px, py = x + dx * f, y + dy * f
        if not (drivable(px, py, level) and drivable(px + ox, py + oy, level) and drivable(px - ox, py - oy, level)) then
            return false
        end
    end
    return true
end

local function alongRoute(track, level, points, crossings, nextGate, x, y, ahead)
    local count = #points
    local last = crossings[nextGate]
    if type(last) ~= "number" or last % 1 ~= 0 or last < 2 or last > count then return nil end
    local first = nextGate > 1 and crossings[nextGate - 1]
    first = (type(first) == "number" and first % 1 == 0 and first >= 2 and first <= last) and first - 1 or 1
    for k = first, last do
        if not routePoint(points[k]) then return nil end
    end
    local best, bestK, bestT
    for k = first, last - 1 do
        local a, b = points[k], points[k + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local length2 = dx * dx + dy * dy
        local t = 0
        if length2 > 0 then t = math.max(0, math.min(1, ((x - a.x) * dx + (y - a.y) * dy) / length2)) end
        local px, py = a.x + dx * t, a.y + dy * t
        local d = (px - x) * (px - x) + (py - y) * (py - y)
        if not best or d < best then best, bestK, bestT = d, k, t end
    end
    local checks = type(track.isDrivable) == "function" and (level == 0 or level == 1)
    local tx, ty
    local clear = false
    for i = 1, #GUIDE_LOOKS do
        tx, ty = routeAhead(points, count, bestK, bestT, ahead * GUIDE_LOOKS[i])
        if not checks or clearLine(track, level, x, y, tx, ty) then clear = true; break end
    end
    if not clear and type(track.isGuideDrivable) == "function" then
        -- A kart can legitimately take the other side of a solid. First try
        -- the nearest point on the route, then a bounded local vertex search.
        -- If none is clear, hide the arrow until it can guide safely again.
        tx, ty = routeAhead(points, count, bestK, bestT, 0)
        local dx,dy = tx-x,ty-y
        clear = dx*dx+dy*dy > 1e-6 and clearLine(track, level, x, y, tx, ty)
        if not clear then
            local bestDistance
            for offset = -2,2 do
                local index = bestK + offset
                local point = index >= first and index <= last and points[index]
                if routePoint(point) then
                    local vx,vy = point.x-x,point.y-y
                    local distance = vx*vx+vy*vy
                    if distance > 1e-6 and distance <= 4*ahead*ahead
                        and (not bestDistance or distance < bestDistance)
                        and clearLine(track, level, x, y, point.x, point.y) then
                        tx,ty,bestDistance,clear = point.x,point.y,distance,true
                    end
                end
            end
        end
        if not clear then return nil,nil,true end
    end
    local hx, hy = tx - x, ty - y
    return atan2(hy, hx), math.sqrt(hx * hx + hy * hy)
end

function Presentation.guideHeading(track, progress, x, y, route, level)
    if type(track) ~= "table" or type(track.gates) ~= "table" or type(progress) ~= "table"
        or progress.complete or not finite(x) or not finite(y) then return nil end
    local gate = track.gates[progress.nextGate]
    if type(gate) ~= "table" then return nil end
    if type(route) == "table" and type(route.points) == "table" and type(route.gates) == "table"
        and #route.points >= 2 then
        local heading, distance, blocked = alongRoute(track, level, route.points, route.gates, progress.nextGate, x, y,
            Presentation.GUIDE_ARROW.ahead)
        if heading then return heading, distance, true end
        if blocked then return nil end
    end
    local dx,dy = (gate.ax + gate.bx) / 2 - x, (gate.ay + gate.by) / 2 - y
    return atan2(dy, dx), math.sqrt(dx * dx + dy * dy)
end

-- The next gate's glow on a guided course: its marker's opacity at `seconds`
-- into the run, a slow pulse between 0.55 and 1.
function Presentation.gateGlow(seconds)
    if not finite(seconds) then return 1 end
    local phase = seconds * 1.25 % 1
    local wave = phase < 0.5 and phase * 2 or 2 - phase * 2
    return 0.55 + 0.45 * wave
end

-- The arrow sheet: 16 headings, frame k pointing at k/16 of a turn from
-- east, counter-clockwise, in a 4 x 4 grid (left to right, top to bottom).
function Presentation.arrowFrame(heading)
    local n = Presentation.GUIDE_ARROW.frames
    return math.floor((heading % tau) / tau * n + 0.5) % n
end

function Presentation.arrowCoords(frame)
    local columns = Presentation.GUIDE_ARROW.columns
    local column = frame % columns
    local row = (frame - column) / columns
    return column / columns, (column + 1) / columns, row / columns, (row + 1) / columns
end

-- ---------------------------------------------------------------------------
-- Gates in the world. A gate keeps its exact line (Track.gates: a straight
-- segment from wall to wall) as a faint, soft stroke, and gains a post just
-- past the fence at each end: a banner, sign, brazier or torch from its
-- course's kit. The next gate's line pulses and its posts stand in a pool
-- of its light; a passed gate's line flashes and fades; the course's last
-- gate (the lap line, or a sprint's finish) is also a checkered band. Only
-- pictures: nothing here is solid or changes where a gate is or what counts.

-- GateKit.tga (scripts/build_gate_kit.py): each post's rectangle in the
-- 512 x 512 atlas, the texel of its foot (ox, oy from that rectangle's
-- top-left; one texel a world unit, heights leaning north as the scenery's)
-- and its height in world units; the glow, the soft lines and the checks as
-- {x, y, width, height}.
Presentation.GATE_KIT = {path="Interface\\AddOns\\AzerothKart\\Assets\\UI\\GateKit.tga", size=512,
    posts={
        alliance={x=27, y=18, w=74, h=91, ox=20, oy=42, zmax=60.1},
        horde={x=154, y=7, w=76, h=113, ox=18, oy=53, zmax=68.1},
        scarlet={x=285, y=14, w=69, h=99, ox=17, oy=42, zmax=60.8},
        goblin={x=417, y=26, w=61, h=75, ox=17, oy=37, zmax=45.8},
        brazier={x=39, y=153, w=49, h=77, ox=14, oy=35, zmax=35.7},
        dwarven={x=159, y=140, w=65, h=104, ox=18, oy=48, zmax=50.1},
    },
    pool={0, 384, 128, 128}, lineH={128, 384, 256, 16}, checkH={128, 400, 256, 16},
    lineV={384, 256, 16, 256}, checkV={400, 256, 16, 256},
}

-- Each course's gates: its kit's post and the colour of its next gate's
-- light. A course not listed (a test fixture) shows the lines alone.
local ALLIANCE, HORDE, HOLY, FIRE = {0.42, 0.64, 1.00}, {1.00, 0.58, 0.28}, {1.00, 0.84, 0.46}, {1.00, 0.72, 0.36}
Presentation.GATE_STYLES = {
    mirage_raceway={post="goblin", tint={1.00, 0.84, 0.32}},
    stormwind_city={post="alliance", tint=ALLIANCE},
    ironforge_gp={post="alliance", tint=FIRE},
    darnassus_canopy={post="alliance", tint=ALLIANCE},
    orgrimmar_canyon={post="horde", tint=HORDE},
    thunder_bluff_skyway={post="horde", tint=FIRE},
    undercity_slime={post="horde", tint={0.60, 1.00, 0.44}},
    scarlet_graveyard={post="scarlet", tint=HOLY},
    scarlet_library={post="scarlet", tint=HOLY},
    scarlet_armory={post="scarlet", tint=HOLY},
    scarlet_cathedral={post="scarlet", tint=HOLY},
    warsong_gulch={post="brazier", tint=FIRE},
    arathi_basin={post="brazier", tint=FIRE},
    -- Dun Baldar's dwarves' stone and a deep blue (a pale one vanishes on
    -- the snow). Where the rule would stand a post on a tower or over the
    -- gorge, it stands on the snow beside it: Icewing Bunker's west post by
    -- the bunker, Dun Baldar's south post by its watchtower, and the
    -- bridge's either side of the bridge's mouth.
    alterac_valley={post="dwarven", tint={0.26, 0.52, 1.00}, stands={
        ["Icewing Bunker"]={{1290, 5404}, false},
        ["Dun Baldar Bridge"]={{1024, 6530}, {1004, 6698}},
        ["Dun Baldar"]={{456, 6436}, false},
    }},
    -- Winterspring: braziers burning violet, as those of Darkwhisper Gorge
    -- (and a pale light vanishes on the snow).
    winterspring={post="brazier", tint={0.66, 0.42, 1.00}},
    -- Felwood: braziers burning fel green.
    felwood={post="brazier", tint={0.56, 1.00, 0.36}},
    -- Mount Hyjal: braziers burning blue as moonfire.
    mount_hyjal={post="brazier", tint={0.48, 0.78, 1.00}},
}

-- How far past each end of its gate a post stands, in world units (past the
-- wall the gate's end meets), and the camera's lean (heights draw north by
-- 0.6 of themselves, as the scenery's).
Presentation.GATE_POST_OUTSET, Presentation.GATE_LEAN = 12, 0.6

-- The ground points of a gate's two posts: each end pushed out along the
-- gate's line. A post on the south side leans north, back over the road, so
-- an end whose way out points south moves out by its post's lean as well:
-- its top, too, stays past the fence. nil for a gate of no length. Where
-- that would stand a post on a building or over a drop, the course's style
-- names the ground it stands on instead (`stands`, by the gate's name: its
-- first end's post, then its second's; false keeps the rule's).
function Presentation.gatePosts(gate, post, style)
    if type(gate) ~= "table" then return nil end
    local dx, dy = gate.bx - gate.ax, gate.by - gate.ay
    local length = math.sqrt(dx * dx + dy * dy)
    if not finite(length) or length <= 0 then return nil end
    local ux, uy = dx / length, dy / length
    local lean = type(post) == "table" and finite(post.zmax) and post.zmax * Presentation.GATE_LEAN or 0
    local function out(x, y, sx, sy)
        local reach = Presentation.GATE_POST_OUTSET + (sy < -0.5 and lean or 0)
        return x + sx * reach, y + sy * reach
    end
    local x1, y1 = out(gate.ax, gate.ay, -ux, -uy)
    local x2, y2 = out(gate.bx, gate.by, ux, uy)
    local stand = type(style) == "table" and type(style.stands) == "table" and style.stands[gate.name]
    if type(stand) == "table" then
        if type(stand[1]) == "table" then x1, y1 = stand[1][1], stand[1][2] end
        if type(stand[2]) == "table" then x2, y2 = stand[2][1], stand[2][2] end
    end
    return x1, y1, x2, y2
end

-- A world rectangle (x, y its bottom-left, w by h) drawn with a rectangle of
-- an atlas (texels cx..cx + cw, cy..cy + ch of a size-texel square picture,
-- top-left to top-left): where it shows on the canvas and its crop, cut at
-- the canvas' edges, as roofCrop's; nil when none of it shows. `size` is the
-- atlas' width, `tall` its height where that differs.
function Presentation.atlasCrop(view, x, y, w, h, cx, cy, cw, ch, size, tall)
    local px,py,pw,ph = Presentation.clipRect(view, x, y, w, h)
    if not px then return nil end
    local x0,y0 = Presentation.unproject(view, px, py)
    local x1,y1 = Presentation.unproject(view, px + pw, py + ph)
    local top = y + h
    tall = tall or size
    return px, py, pw, ph, (cx + (x0 - x) / w * cw) / size, (cx + (x1 - x) / w * cw) / size,
        (cy + (top - y1) / h * ch) / tall, (cy + (top - y0) / h * ch) / tall
end

-- A post's picture with its foot on (x, y): atlasCrop of its rectangle.
function Presentation.postCrop(view, x, y, post)
    local size = Presentation.GATE_KIT.size
    return Presentation.atlasCrop(view, x - post.ox, y + post.oy - post.h, post.w, post.h,
        post.x, post.y, post.w, post.h, size)
end

-- A finish gate's checkered band, `thickness` units across its line: the
-- band's world rectangle and its crop of the checks (squares of
-- thickness / 2, as many along as the gate's length allows, stretched past
-- the cell's 32), as atlasCrop's; nil when none of it shows.
function Presentation.finishCrop(view, gate, thickness)
    local K = Presentation.GATE_KIT
    local half = thickness / 2
    if gate.ax == gate.bx then
        local length = math.abs(gate.by - gate.ay)
        local cell = K.checkV
        local along = math.min(1, length / (thickness / 2) / 32)
        return Presentation.atlasCrop(view, gate.ax - half, math.min(gate.ay, gate.by), thickness, length,
            cell[1], cell[2], cell[3], cell[4] * along, K.size)
    end
    local length = math.abs(gate.bx - gate.ax)
    local cell = K.checkH
    local along = math.min(1, length / (thickness / 2) / 32)
    return Presentation.atlasCrop(view, math.min(gate.ax, gate.bx), gate.ay - half, length, thickness,
        cell[1], cell[2], cell[3] * along, cell[4], K.size)
end

-- A gate line's opacity: the next gate pulses (a share of gateGlow's), a
-- passed one flashes and is gone after GATE_FLASH seconds, the others stay
-- faint. `seconds`: the run's time for `next`, since the pass for `passed`.
Presentation.GATE_LINE = {next=0.6, later=0.16, flash=0.95}
Presentation.GATE_FLASH = 0.5
function Presentation.gateLineAlpha(state, seconds)
    local L = Presentation.GATE_LINE
    if state == "next" then return L.next * Presentation.gateGlow(seconds) end
    if state == "passed" then
        if not finite(seconds) or seconds < 0 or seconds >= Presentation.GATE_FLASH then return 0 end
        return L.flash * (1 - seconds / Presentation.GATE_FLASH)
    end
    return L.later
end

if type(namespace) == "table" then namespace.Presentation = Presentation end
return Presentation
