-- Felwood, the Road to Hyjal's first course: one run (a sprint) up the
-- zone's own road at its real length, south to north, from the Ashenvale
-- border to Timbermaw Hold. Its generated definition (Zones.lua, from
-- scripts/zone_layouts.py and scripts/zone_paint.py) on Circuit.lua's open
-- course, as Alterac Valley's: full grip on the road and two kart lengths
-- either side of it (no fences), slow ground between the trunks beyond (its
-- grassMap) out to the thick of the woods 176 units from the road's middle;
-- two bridges, each over a brook shut from bank to bank. No ice. Its scenery
-- (Courses.lua, from Zones.lua): pictures of the ground a camera can show
-- and nothing else, and a canopy, the great trees drawn above the karts.
-- Pure offline checks: its look and drive in the client are separate,
-- pending checks (docs/art/tracks/felwood.md).
local AK = {}
for _,name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "ScarletCrusade",
        "LayeredTrack", "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Checkpoints", "Presentation",
        "RaceProtocol", "RoomProtocol"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local Track, Circuit, Checkpoints, Courses = AK.Track, AK.Circuit, AK.Checkpoints, AK.Courses
local data = AK.Zones.felwood
local function distance(ax, ay, bx, by) return math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) end

-- The generated definition: the zone at three units to the yard, 5248 x
-- 11392 (inside what the wire can carry), an open centerline run once, the
-- street's full grip 112 from the road's middle, two bridges narrowed to 42.
assert(data and data.id == "felwood" and data.version == 1 and data.width == 5248 and data.height == 11392
    and data.height <= 11663.75 and data.open == true and data.laps == 1 and data.fullSpeedToWalls == true
    and data.roadRadius == 112 and data.wallRadius == 112 and #data.narrows == 2
    and data.narrows[1].wallRadius == 42 and data.narrows[2].wallRadius == 42 and #data.solids == 0
    and data.iceMap == nil,
    "Felwood version 1: 5248 x 11392, open, one run, full grip 112 either side, two bridges, no ice")
local track = Circuit.new(data, Track.crossesGate)
assert(track.open and track.laps == 1 and #track.gates == 8 and track.length > 15800 and track.length < 16200
    and track.iceAt == nil, "the zone's road at its real length, about 16,000 units: " .. track.length)
-- The owner (2026-12-22): "felwood road should be long". Flat out it takes
-- well over a minute, near twice Alterac Valley's.
do
    local flatOut = track.length / AK.Physics.MAX_SPEED
    local alterac = Circuit.new(AK.Battlegrounds.alterac_valley, Track.crossesGate)
    assert(flatOut > 78 and track.length > 1.9 * alterac.length, "a long road: " .. flatOut .. " s flat out")
end
local names = {}
for _,gate in ipairs(data.gates) do names[#names + 1] = gate.name end
assert(table.concat(names, ",") == "Emerald Sanctuary,Ruins of Constellas,Jaedenar,Bloodvenom Falls,"
    .. "Shatter Scar Vale,Jadefire Run,Irontree Woods,Timbermaw Hold",
    "eight gates named for the places on the way, the finish Timbermaw Hold's")

-- Bottom to top (the owner's words): the road comes in at the picture's
-- south edge and ends in its north; the grid is south of every gate, the
-- finish north of every other.
local first, last = data.centerline[1], data.centerline[#data.centerline]
assert(first.y < 100 and last.y > 11000, "the road runs from the south edge to the north")
local spawn = track.spawn()
local finish = data.gates[#data.gates]
for index,gate in ipairs(data.gates) do
    assert(spawn.y < math.min(gate.ay, gate.by), "the grid is south of " .. gate.name)
    if index < #data.gates then
        assert((gate.ay + gate.by) / 2 < finish.ay + 1,
            gate.name .. " is south of the finish")
    end
end
assert(finish.ay == finish.by and finish.ay > 10800 and finish.ny == 1, "the finish is crossed northwards")
-- The grid: on the road inside the border, facing along it (west-north-west),
-- the first gate (crossed westwards) ahead of it.
assert(track.surfaceAt(spawn.x, spawn.y) == "road" and math.abs(spawn.heading - 2.617794) < 1e-9
    and math.cos(spawn.heading) < 0 and math.sin(spawn.heading) > 0
    and data.gates[1].nx == -1 and spawn.x > data.gates[1].ax, "the grid faces up the road toward the first gate")

-- The packed grid, as Circuit.lua reads it: a bit a cell of 8 units, row 0
-- the world's south edge.
local map = data.grassMap
assert(type(map) == "table" and map.cellSize == 8 and map.columns == 656 and map.rows == 1424
    and #map.data == 656 * 1424 / 8, "the grassMap covers the zone in cells of 8")
local function open(col, row)
    local index = row * map.columns + col
    local byte = string.byte(map.data, math.floor(index / 8) + 1)
    return math.floor(byte / 2 ^ (index % 8)) % 2 == 1
end

-- The karts keep their grip out to the grip's edge (no shoulder), off the
-- bridges.
local function onBridge(index)
    for _,n in ipairs(data.narrows) do
        if index >= n.first - 4 and index <= n.last + 4 then return true end
    end
    return false
end
local near = 0
for index=1,#data.centerline - 1,4 do
    local a, b = data.centerline[index], data.centerline[index + 1]
    local length = distance(a.x, a.y, b.x, b.y)
    if length > 0 and not onBridge(index) then
        local nx, ny = -(b.y - a.y) / length, (b.x - a.x) / length
        for _,side in ipairs({1, -1}) do
            local s = track.surfaceAt(a.x + side * nx * 90, a.y + side * ny * 90)
            if s == "road" or s == "wall" then near = near + 1 else
                error("a kart's length from the grip's edge is still the street: " .. a.x .. ", " .. a.y)
            end
        end
    end
end
assert(near > 460, "the street's grip, checked at " .. near .. " points")

-- The woods shut the course in: no open cell lies further than the corridor
-- (176 units) from the road's middle.
local rows_ = {} -- the centerline's segments by the rows of 256 they come within 512 of
for index=1,#data.centerline - 1 do
    local a, b = data.centerline[index], data.centerline[index + 1]
    for row=math.floor((math.min(a.y, b.y) - 512) / 256),math.floor((math.max(a.y, b.y) + 512) / 256) do
        rows_[row] = rows_[row] or {}
        table.insert(rows_[row], index)
    end
end
local function fromRoad(x, y)
    local best = math.huge
    for _,index in ipairs(rows_[math.floor(y / 256)] or {}) do
        local a, b = data.centerline[index], data.centerline[index + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local l2 = dx * dx + dy * dy
        local t = l2 > 0 and math.max(0, math.min(1, ((x - a.x) * dx + (y - a.y) * dy) / l2)) or 0
        local px, py = a.x + dx * t - x, a.y + dy * t - y
        best = math.min(best, px * px + py * py)
    end
    return math.sqrt(best)
end
local cells, furthest, beyond = 0, 0, 0
for row=0,map.rows - 1 do
    for col=0,map.columns - 1 do
        if open(col, row) then
            cells = cells + 1
            if (col + row) % 7 == 0 then       -- one cell in seven: enough to find a stray
                local d = fromRoad(col * 8 + 4, row * 8 + 4)
                furthest = math.max(furthest, d)
                if d > 112 then beyond = beyond + 1 end
            end
        end
    end
end
assert(cells > 66000 and cells < 74000, "about 70,000 open cells: " .. cells)
assert(furthest <= 176 + 1e-9, "no open ground beyond the corridor: " .. furthest)
assert(beyond > 1000, "slow ground lies open between the trunks: " .. beyond)

-- Each bridge: its deck is the road; its sides are shut from bank to bank
-- right across the corridor (the brook), so no way leads round it.
for number,n in ipairs(data.narrows) do
    local a, b = data.centerline[n.first], data.centerline[n.last + 1]
    local length = distance(a.x, a.y, b.x, b.y)
    local ux, uy = (b.x - a.x) / length, (b.y - a.y) / length
    local mx, my = (a.x + b.x) / 2, (a.y + b.y) / 2
    assert(length > 110 and length < 150 and track.surfaceAt(mx, my) == "road",
        "bridge " .. number .. ": its deck, " .. length .. " units with its approaches")
    for _,side in ipairs({1, -1}) do
        assert(track.surfaceAt(mx - side * uy * 30, my + side * ux * 30) == "road", "the deck is 42 either side")
        for reach=64,168,8 do
            for along=-24,24,24 do
                local x, y = mx + ux * along - side * uy * reach, my + uy * along + side * ux * reach
                assert(track.surfaceAt(x, y) == "wall",
                    ("bridge %d: the brook is shut %d units from the deck's middle at %.0f, %.0f"):format(number, reach, x, y))
            end
        end
    end
end

-- The reviewed route from the grid to the finish: kart-centre steps of at
-- most 4 units through Circuit.resolveMovement, never meeting a wall; the
-- gates counted in order by Checkpoints where the route's crossings say,
-- the run complete at the last.
assert(data.route[1].x == spawn.x and data.route[1].y == spawn.y, "the route starts on the grid")
local progress = Checkpoints.new(track, 0)
local previous = {x=spawn.x, y=spawn.y, tick=0}
local passed, walls, crossed, steps_ = {}, 0, {}, 0
for index=2,#data.route do
    local target = data.route[index]
    local fromX, fromY = previous.x, previous.y
    local steps = math.max(1, math.ceil(distance(fromX, fromY, target.x, target.y) / 4))
    for k=1,steps do
        local tx, ty = fromX + (target.x - fromX) * k / steps, fromY + (target.y - fromY) * k / steps
        local mx, my, contact = track.resolveMovement(previous.x, previous.y, tx, ty)
        if contact or math.abs(mx - tx) > 1e-9 or math.abs(my - ty) > 1e-9 then walls = walls + 1 end
        local current = {x=mx, y=my, tick=previous.tick + 1}
        local before = progress.passed
        progress = Checkpoints.step(progress, previous, current, track)
        if progress.passed > before then
            passed[#passed + 1] = track.gates[progress.passed].name
            crossed[#crossed + 1] = index
        end
        previous = current
        steps_ = steps_ + 1
    end
end
assert(walls == 0, "the route never meets a wall: " .. walls)
assert(table.concat(passed, ",") == table.concat(names, ",") and progress.complete,
    "the route passes the gates in order: " .. table.concat(passed, ","))
assert(table.concat(crossed, ",") == table.concat(data.routeGates, ","),
    "each gate's route point is where the route crosses it: " .. table.concat(crossed, ","))
assert(steps_ > 3800, "the run walked in " .. steps_ .. " steps")

-- A gate is a cut across the open ground: with its line shut, no way leads
-- round it (the generator's flood fill); here, both its ends stand at a
-- wall, not on open ground.
for _,gate in ipairs(data.gates) do
    local ux, uy = gate.bx - gate.ax, gate.by - gate.ay
    local length = math.sqrt(ux * ux + uy * uy)
    ux, uy = ux / length, uy / length
    for _,e in ipairs({{gate.ax - ux * 12, gate.ay - uy * 12}, {gate.bx + ux * 12, gate.by + uy * 12}}) do
        assert(track.surfaceAt(e[1], e[2]) == "wall", "the " .. gate.name .. " gate reaches a wall at "
            .. e[1] .. ", " .. e[2])
    end
    assert(length >= 200 and length <= 360, gate.name .. " is " .. length .. " across")
end
-- The gates every racer's client counts are few enough for the marker pool.
assert(#data.gates <= 8, "the gate markers' pool holds eight")

-- The heights (inert, ADR 0015): one per centerline point, world units
-- (three to the yard) above the road's lowest ground. The road climbs the
-- whole way: its lowest ground is by the border, its highest at Timbermaw
-- Hold.
local heights = data.elevation.centerline
assert(#heights == #data.centerline and #data.elevation.branches == 0, "a height per centerline point")
local low, high, lowAt, highAt = math.huge, -math.huge, 0, 0
for index,value in ipairs(heights) do
    if value < low then low, lowAt = value, index end
    if value > high then high, highAt = value, index end
end
assert(low == 0 and lowAt < 90 and high > 1300 and high < 1450 and highAt > #heights - 60,
    ("the road climbs %.0f units from the border to Timbermaw Hold (points %d to %d)"):format(high, lowAt, highAt))

-- Registered in the Road to Hyjal for solo and multiplayer, from Zones.lua,
-- only with its generated grid; flat physics, no ice.
local course = Courses.get("felwood")
assert(course and not course.soon and course.cup == "hyjal" and course.geometry == "circuit"
    and course.source == "Zones" and course.laps == 1 and not course.guideArrow
    and Courses.available("felwood") and Courses.multiplayer("felwood")
    and Courses.next("alterac_valley") == "felwood" and Courses.next("felwood") == "mirage_raceway",
    "Felwood is registered for solo and the current multiplayer flow")
assert(Courses.CUPS[5].id == "hyjal" and Courses.CUPS[5].name == "Road to Hyjal", "its cup is the fifth")
do
    local saved = data.grassMap; data.grassMap = nil
    assert(Courses.build("felwood", Track.crossesGate) == nil, "missing grassMap refuses construction")
    data.grassMap = saved
    local pictures = course.tiles; course.tiles = nil
    assert(Courses.build("felwood", Track.crossesGate) == nil, "missing pictures refuse construction")
    course.tiles = pictures
    local zones = AK.Zones; AK.Zones = nil
    assert(Courses.build("felwood", Track.crossesGate) == nil, "missing Zones.lua refuses construction")
    AK.Zones = {}
    assert(Courses.build("felwood", Track.crossesGate) == nil, "a Zones.lua without the course refuses construction")
    AK.Zones = zones
end
local production = assert(Courses.build("felwood", Track.crossesGate))
assert(production.laps == 1 and not production.layered and production.iceAt == nil
    and AK.Physics.versionForTrack(production) == 12 and Courses.build("felwood", Track.crossesGate) == production,
    "Felwood uses the flat courses' Physics12, one run, built once")
assert(Courses.build("alterac_valley", Track.crossesGate).id == "alterac_valley"
    and Courses.build("arathi_basin", Track.crossesGate).id == "arathi_basin",
    "the battlegrounds still build from Battlegrounds.lua")
-- Its scenery: pictures of at most 1024 a side, a power of two each way,
-- none over another, the first its background.
local tiles = course.tiles
assert(type(tiles) == "table" and #tiles == #data.tiles and tiles[1].path == course.background, "its pictures")
local BLOCK = 32
local across, up = data.width / BLOCK, data.height / BLOCK
local covered, texels = {}, 0
for index,tile in ipairs(tiles) do
    local w, h = tile.x1 - tile.x0, tile.y1 - tile.y0
    assert((w == 1024 or w == 512 or w == 256) and (h == 1024 or h == 512 or h == 256 or h == 128)
        and tile.x0 >= 0 and tile.y0 >= 0 and tile.x1 <= data.width and tile.y1 <= data.height
        and tile.x0 % BLOCK == 0 and tile.y0 % BLOCK == 0
        and tile.path == "Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\Felwood\\Background" .. index .. ".tga",
        "picture " .. index .. " is a box of the zone")
    texels = texels + w * h
    for row=tile.y0 / BLOCK,tile.y1 / BLOCK - 1 do
        for col=tile.x0 / BLOCK,tile.x1 / BLOCK - 1 do
            assert(not covered[row * across + col], "picture " .. index .. " lies over another")
            covered[row * across + col] = true
        end
    end
end
assert(texels < 0.5 * data.width * data.height, "only the ground by the road has a picture: " .. texels)
-- Wherever a kart can stand, whichever way it faces, the camera (UI.lua: 800
-- x 480 at 1.5, looking 60 ahead) shows only ground that has a picture.
local sums = {[0]={}}
for col=0,across do sums[0][col] = 0 end
for row=1,up do
    local line, below, run = {[0]=0}, sums[row - 1], 0
    for col=1,across do
        if covered[(row - 1) * across + col - 1] then run = run + 1 end
        line[col] = below[col] + run
    end
    sums[row] = line
end
local viewW, viewH = 800 / 1.5, 480 / 1.5
local headings = {}
for k=0,7 do headings[k + 1] = {60 * math.cos(k * math.pi / 4), 60 * math.sin(k * math.pi / 4)} end
local looked = 0
for row=0,map.rows - 1 do
    for col=0,map.columns - 1 do
        if (col + row) % 2 == 0 and open(col, row) then
            for _,ahead in ipairs(headings) do
                local left = math.max(0, math.min(data.width - viewW, col * 8 + 4 + ahead[1] - viewW / 2))
                local bottom = math.max(0, math.min(data.height - viewH, row * 8 + 4 + ahead[2] - viewH / 2))
                local c0, c1 = math.floor(left / BLOCK), math.ceil((left + viewW) / BLOCK)
                local r0, r1 = math.floor(bottom / BLOCK), math.ceil((bottom + viewH) / BLOCK)
                if sums[r1][c1] - sums[r0][c1] - sums[r1][c0] + sums[r0][c0] ~= (c1 - c0) * (r1 - r0) then
                    error(("a kart at %d, %d would see ground without a picture"):format(col * 8 + 4, row * 8 + 4))
                end
                looked = looked + 1
            end
        end
    end
end
assert(looked > 250000, "looked from " .. looked .. " places")

-- Its canopy: the great trees beside the road, drawn above the karts. Each
-- kind has its own cell of the picture; each tree stands off the street, its
-- trunk in the karts' way.
local canopy = course.canopy
assert(type(canopy) == "table" and canopy.path:find("Felwood\\Canopy.tga", 1, true) and canopy.width == 1024
    and canopy.height == 1024 and #canopy.cells == 16 and #canopy.trees >= 190 and #canopy.trees <= 240,
    "the canopy: " .. #canopy.trees .. " trees of " .. #canopy.cells .. " kinds")
for index,cell in ipairs(canopy.cells) do
    assert(cell.w > 150 and cell.h > 180 and cell.x > 0 and cell.y > 0 and cell.x + cell.w < canopy.width
        and cell.y + cell.h < canopy.height and cell.ox > 0 and cell.ox < cell.w and cell.oy > 0 and cell.oy < cell.h,
        "kind " .. index .. " is a great tree (its crown over 150 units) inside the picture")
    for other=1,index - 1 do
        local o = canopy.cells[other]
        assert(cell.x + cell.w < o.x or o.x + o.w < cell.x or cell.y + cell.h < o.y or o.y + o.h < cell.y,
            "kinds " .. other .. " and " .. index .. " keep apart in the picture")
    end
end
local used = {}
for index,tree in ipairs(canopy.trees) do
    used[tree[1]] = true
    assert(canopy.cells[tree[1]], "tree " .. index .. " is of a kind the picture has")
    local away = fromRoad(tree[2], tree[3])
    assert(away >= 134 and away <= 480, "tree " .. index .. " stands beside the street, " .. away .. " from its middle")
    assert(track.surfaceAt(tree[2], tree[3]) == "wall", "tree " .. index .. "'s trunk stands in the karts' way")
end
for kind=1,#canopy.cells do assert(used[kind], "kind " .. kind .. " stands somewhere") end
-- UI.lua keeps every tree on one of its textures (24) by its number along
-- the road: no two that show together may share one. Checked from the road's
-- middle and both edges of the ground a kart can stand on, all along it.
local POOL, most = 24, 0
for index=1,#data.centerline - 1,2 do
    local a, b = data.centerline[index], data.centerline[index + 1]
    local length = distance(a.x, a.y, b.x, b.y)
    if length > 0 then
        local nx, ny = -(b.y - a.y) / length, (b.x - a.x) / length
        for _,side in ipairs({-170, 0, 170}) do
            local x, y = a.x + side * nx, a.y + side * ny
            local slots, count = {}, 0
            for number,tree in ipairs(canopy.trees) do
                local cell = canopy.cells[tree[1]]
                local left, top = tree[2] - cell.ox, tree[3] + cell.oy
                if left < x + viewW / 2 + 60 and left + cell.w > x - viewW / 2 - 60
                    and top > y - viewH / 2 - 60 and top - cell.h < y + viewH / 2 + 60 then
                    local slot = (number - 1) % POOL
                    assert(not slots[slot], ("trees %s and %d would share a texture near %.0f, %.0f"):format(
                        tostring(slots[slot]), number, x, y))
                    slots[slot] = number
                    count = count + 1
                end
            end
            most = math.max(most, count)
        end
    end
end
assert(most >= 8 and most <= POOL, "at most " .. most .. " trees come near the window at once")
-- Its gates' look, and its codes on the wire: appended, so every older
-- course keeps its own.
local style = AK.Presentation.GATE_STYLES.felwood
assert(style and style.post == "brazier" and #style.tint == 3, "its gates have their posts and light")
assert(AK.RoomProtocol.TRACKS[15] == "felwood" and AK.RoomProtocol.knowsTrack("felwood")
    and AK.RoomProtocol.TRACKS[14] == "alterac_valley", "the room protocol's fifteenth track")
print(("Felwood version 1: a sprint of eight gates south to north, %.0f units long, two bridged brooks, the woods shut "
    .. "176 from the road, %d pictures, %d trees above the karts, route walked"):format(track.length, #tiles,
    #canopy.trees))
