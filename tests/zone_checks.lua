-- What every zone run's test asks of its generated course (Zones.lua, from
-- scripts/zone_layouts.py and scripts/zone_paint.py): shared by
-- tests/test_winterspring.lua, tests/test_felwood.lua and
-- tests/test_hyjal.lua, each with its own numbers. Not a test file of its
-- own (tests/run.lua does not list it).
local M = {}

local function distance(ax, ay, bx, by) return math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) end
M.distance = distance

-- The addon's modules a course needs, loaded fresh.
function M.load()
    local AK = {}
    for _,name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "ScarletCrusade",
            "LayeredTrack", "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Checkpoints", "Presentation",
            "RaceProtocol", "RoomProtocol"}) do
        assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
    end
    return AK
end

function M.gateNames(data)
    local names = {}
    for _,gate in ipairs(data.gates) do names[#names + 1] = gate.name end
    return table.concat(names, ",")
end

-- The packed grid, as Circuit.lua reads it: a bit a cell of 8 units, row 0
-- the world's south edge. Returns open(col, row).
function M.openCells(data)
    local map = data.grassMap
    assert(type(map) == "table" and map.cellSize == 8 and map.columns * 8 == data.width and map.rows * 8 == data.height
        and #map.data == map.columns * map.rows / 8, "the grassMap covers the zone in cells of 8")
    return function(col, row)
        local index = row * map.columns + col
        local byte = string.byte(map.data, math.floor(index / 8) + 1)
        return math.floor(byte / 2 ^ (index % 8)) % 2 == 1
    end
end

-- How far (x, y) is from the road's middle (up to 512).
function M.fromRoad(data)
    local rows = {} -- the centerline's segments by the rows of 256 they come within 512 of
    for index=1,#data.centerline - 1 do
        local a, b = data.centerline[index], data.centerline[index + 1]
        for row=math.floor((math.min(a.y, b.y) - 512) / 256),math.floor((math.max(a.y, b.y) + 512) / 256) do
            rows[row] = rows[row] or {}
            table.insert(rows[row], index)
        end
    end
    return function(x, y)
        local best = math.huge
        for _,index in ipairs(rows[math.floor(y / 256)] or {}) do
            local a, b = data.centerline[index], data.centerline[index + 1]
            local dx, dy = b.x - a.x, b.y - a.y
            local l2 = dx * dx + dy * dy
            local t = l2 > 0 and math.max(0, math.min(1, ((x - a.x) * dx + (y - a.y) * dy) / l2)) or 0
            local px, py = a.x + dx * t - x, a.y + dy * t - y
            best = math.min(best, px * px + py * py)
        end
        return math.sqrt(best)
    end
end

-- The karts keep their grip out to the grip's edge (no shoulder), off the
-- bridges. Returns at how many points.
function M.grip(track, data)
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
    return near
end

-- The country shuts the course in: no open cell lies further than the
-- corridor (176 units) from the road's middle. Returns how many cells are
-- open, and how many of those tried (one in seven) lie beyond the grip.
function M.corridor(data, open, fromRoad)
    local map = data.grassMap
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
    assert(furthest <= 176 + 1e-9, "no open ground beyond the corridor: " .. furthest)
    return cells, beyond
end

-- Each bridge: its deck is the road; its sides are shut from bank to bank
-- right across the corridor (the brook), so no way leads round it.
function M.bridges(track, data, shortest, longest)
    for number,n in ipairs(data.narrows) do
        local a, b = data.centerline[n.first], data.centerline[n.last + 1]
        local length = distance(a.x, a.y, b.x, b.y)
        local ux, uy = (b.x - a.x) / length, (b.y - a.y) / length
        local mx, my = (a.x + b.x) / 2, (a.y + b.y) / 2
        assert(n.wallRadius == 42 and length > shortest and length < longest and track.surfaceAt(mx, my) == "road",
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
end

-- Each way that leaves the terrain (a bridge of rock over a gulf, a tunnel
-- through the rock; `reaches`: how far from its middle each holds the karts,
-- by name): as far as that it is the road, and beyond it, right across the
-- corridor, nothing is open. Its last 110 units at either end, where it
-- widens to the street, are left out. Returns at how many places.
function M.ways(track, data, reaches)
    local looked, named = 0, 0
    for _,n in ipairs(data.narrows) do
        local reach = reaches[n.name]
        assert(reach and n.wallRadius == reach, n.name .. " holds the karts " .. n.wallRadius .. " from its middle")
        named = named + 1
        local first, last = data.centerline[n.first], data.centerline[n.last + 1]
        for index=n.first,n.last do
            local a, b = data.centerline[index], data.centerline[index + 1]
            local length = distance(a.x, a.y, b.x, b.y)
            if length > 0 and distance(a.x, a.y, first.x, first.y) > 110 and distance(a.x, a.y, last.x, last.y) > 110 then
                local nx, ny = -(b.y - a.y) / length, (b.x - a.x) / length
                for _,side in ipairs({1, -1}) do
                    for _,out in ipairs({0, reach / 2, reach - 10}) do     -- the grid's cells are 8 across
                        assert(track.surfaceAt(a.x + side * nx * out, a.y + side * ny * out) == "road",
                            ("%s is open %.0f from its middle at %.0f, %.0f"):format(n.name, out, a.x, a.y))
                    end
                    for out=reach + 12,168,8 do
                        assert(track.surfaceAt(a.x + side * nx * out, a.y + side * ny * out) == "wall",
                            ("%s is shut %.0f from its middle at %.0f, %.0f"):format(n.name, out, a.x, a.y))
                    end
                end
                looked = looked + 1
            end
        end
    end
    local expected = 0
    for _ in pairs(reaches) do expected = expected + 1 end
    assert(named == expected, "every way is named: " .. named)
    return looked
end

-- The reviewed route from the grid to the finish: kart-centre steps of at
-- most 4 units through Circuit.resolveMovement, never meeting a wall; the
-- gates counted in order by Checkpoints where the route's crossings say,
-- the run complete at the last. Returns the steps.
function M.route(AK, track, data, spawn)
    local names = M.gateNames(data)
    assert(data.route[1].x == spawn.x and data.route[1].y == spawn.y, "the route starts on the grid")
    local progress = AK.Checkpoints.new(track, 0)
    local previous = {x=spawn.x, y=spawn.y, tick=0}
    local passed, walls, crossed, taken = {}, 0, {}, 0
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
            progress = AK.Checkpoints.step(progress, previous, current, track)
            if progress.passed > before then
                passed[#passed + 1] = track.gates[progress.passed].name
                crossed[#crossed + 1] = index
            end
            previous = current
            taken = taken + 1
        end
    end
    assert(walls == 0, "the route never meets a wall: " .. walls)
    assert(table.concat(passed, ",") == names and progress.complete,
        "the route passes the gates in order: " .. table.concat(passed, ","))
    assert(table.concat(crossed, ",") == table.concat(data.routeGates, ","),
        "each gate's route point is where the route crosses it: " .. table.concat(crossed, ","))
    return taken
end

-- A gate is a cut across the open ground: with its line shut, no way leads
-- round it (the generator's flood fill); here, both its ends stand at a
-- wall, not on open ground. `narrowest`: 200 where nothing else is said (a
-- gate inside a tunnel or on a bridge is as wide as that).
function M.gates(track, data, widest, narrowest)
    for _,gate in ipairs(data.gates) do
        local ux, uy = gate.bx - gate.ax, gate.by - gate.ay
        local length = math.sqrt(ux * ux + uy * uy)
        ux, uy = ux / length, uy / length
        for _,e in ipairs({{gate.ax - ux * 12, gate.ay - uy * 12}, {gate.bx + ux * 12, gate.by + uy * 12}}) do
            assert(track.surfaceAt(e[1], e[2]) == "wall", "the " .. gate.name .. " gate reaches a wall at "
                .. e[1] .. ", " .. e[2])
        end
        assert(length >= (narrowest or 200) and length <= widest, gate.name .. " is " .. length .. " across")
    end
    -- The gates every racer's client counts are few enough for the marker pool.
    assert(#data.gates <= 8, "the gate markers' pool holds eight")
end

-- Registered in the Road to Hyjal for solo and multiplayer, from Zones.lua,
-- only with its generated grid and pictures; flat physics, one run, no ice.
function M.registered(AK, data, before, after)
    local Courses, Track, id = AK.Courses, AK.Track, data.id
    local course = Courses.get(id)
    assert(course and not course.soon and course.name == data.name and course.cup == "hyjal" and course.geometry == "circuit"
        and course.source == "Zones" and course.laps == 1 and not course.guideArrow
        and Courses.available(id) and Courses.multiplayer(id)
        and Courses.next(before) == id and Courses.next(id) == after,
        data.name .. " is registered for solo and the current multiplayer flow")
    assert(Courses.CUPS[5].id == "hyjal" and Courses.CUPS[5].name == "Road to Hyjal", "its cup is the fifth")
    local saved = data.grassMap; data.grassMap = nil
    assert(Courses.build(id, Track.crossesGate) == nil, "missing grassMap refuses construction")
    data.grassMap = saved
    local pictures = course.tiles; course.tiles = nil
    assert(Courses.build(id, Track.crossesGate) == nil, "missing pictures refuse construction")
    course.tiles = pictures
    local zones = AK.Zones; AK.Zones = nil
    assert(Courses.build(id, Track.crossesGate) == nil, "missing Zones.lua refuses construction")
    AK.Zones = {}
    assert(Courses.build(id, Track.crossesGate) == nil, "a Zones.lua without the course refuses construction")
    AK.Zones = zones
    local production = assert(Courses.build(id, Track.crossesGate))
    assert(production.laps == 1 and not production.layered and production.iceAt == nil
        and AK.Physics.versionForTrack(production) == 12 and Courses.build(id, Track.crossesGate) == production,
        data.name .. " uses the flat courses' Physics12, one run, built once")
    assert(Courses.build("alterac_valley", Track.crossesGate).id == "alterac_valley"
        and Courses.build("arathi_basin", Track.crossesGate).id == "arathi_basin",
        "the battlegrounds still build from Battlegrounds.lua")
    return course
end

M.VIEW_W, M.VIEW_H = 800 / 1.5, 480 / 1.5     -- what the camera shows (UI.lua: 800 x 480 at 1.5)

-- Its scenery: pictures of at most 1024 a side, a power of two each way,
-- none over another, the first its background; and wherever a kart can
-- stand, whichever way it faces, the camera (looking 60 ahead) shows only
-- ground that has a picture. Returns their texels. `least`: from how many
-- places it looks at the least (250,000 on the long roads).
function M.pictures(course, data, open, folder, least)
    local map = data.grassMap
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
            and tile.path == "Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\" .. folder .. "\\Background" .. index .. ".tga",
            "picture " .. index .. " is a box of the zone")
        texels = texels + w * h
        for row=tile.y0 / BLOCK,tile.y1 / BLOCK - 1 do
            for col=tile.x0 / BLOCK,tile.x1 / BLOCK - 1 do
                assert(not covered[row * across + col], "picture " .. index .. " lies over another")
                covered[row * across + col] = true
            end
        end
    end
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
    local headings = {}
    for k=0,7 do headings[k + 1] = {60 * math.cos(k * math.pi / 4), 60 * math.sin(k * math.pi / 4)} end
    local looked = 0
    for row=0,map.rows - 1 do
        for col=0,map.columns - 1 do
            if (col + row) % 2 == 0 and open(col, row) then
                for _,ahead in ipairs(headings) do
                    local left = math.max(0, math.min(data.width - M.VIEW_W, col * 8 + 4 + ahead[1] - M.VIEW_W / 2))
                    local bottom = math.max(0, math.min(data.height - M.VIEW_H, row * 8 + 4 + ahead[2] - M.VIEW_H / 2))
                    local c0, c1 = math.floor(left / BLOCK), math.ceil((left + M.VIEW_W) / BLOCK)
                    local r0, r1 = math.floor(bottom / BLOCK), math.ceil((bottom + M.VIEW_H) / BLOCK)
                    if sums[r1][c1] - sums[r0][c1] - sums[r1][c0] + sums[r0][c0] ~= (c1 - c0) * (r1 - r0) then
                        error(("a kart at %d, %d would see ground without a picture"):format(col * 8 + 4, row * 8 + 4))
                    end
                    looked = looked + 1
                end
            end
        end
    end
    assert(looked > (least or 250000), "looked from " .. looked .. " places")
    return texels
end

-- Its canopy: the great trees beside the road, drawn above the karts. Each
-- kind has its own cell of the picture (`high`), at least `least` across and
-- high; each tree stands off the street, its trunk in the karts' way; the
-- kinds of `spans` stand over the road, their feet either side of the street
-- (or are the rock over a tunnel). At most `most` of them show at once, 8 or
-- more where nothing else is said.
function M.canopy(track, course, data, fromRoad, spec)
    local canopy, spans = course.canopy, spec.spans or {}
    assert(type(canopy) == "table" and canopy.path:find(spec.folder .. "\\Canopy.tga", 1, true) and canopy.width == 1024
        and canopy.height == spec.high and #canopy.cells == spec.kinds, "the canopy: " .. #canopy.trees .. " trees of "
        .. #canopy.cells .. " kinds")
    for index,cell in ipairs(canopy.cells) do
        assert(cell.w > spec.least[1] and cell.h > spec.least[2] and cell.x > 0 and cell.y > 0
            and cell.x + cell.w < canopy.width and cell.y + cell.h < canopy.height
            and cell.ox > 0 and cell.ox < cell.w and cell.oy > 0 and cell.oy < cell.h,
            "kind " .. index .. " is a great tree inside the picture")
        for other=1,index - 1 do
            local o = canopy.cells[other]
            assert(cell.x + cell.w < o.x or o.x + o.w < cell.x or cell.y + cell.h < o.y or o.y + o.h < cell.y,
                "kinds " .. other .. " and " .. index .. " keep apart in the picture")
        end
    end
    local used, over = {}, {}
    for index,tree in ipairs(canopy.trees) do
        used[tree[1]] = true
        assert(canopy.cells[tree[1]], "tree " .. index .. " is of a kind the picture has")
        local away, stands = fromRoad(tree[2], tree[3]), track.surfaceAt(tree[2], tree[3])
        if spans[tree[1]] then
            over[#over + 1] = {spans[tree[1]], tree[2], tree[3]}
            assert(away <= 48 and stands == "road", spans[tree[1]] .. " stands over the road, " .. away .. " from its middle")
        else
            assert(away >= 134 and away <= 480, "tree " .. index .. " stands beside the street, " .. away .. " from its middle")
            assert(stands == "wall", "tree " .. index .. "'s trunk stands in the karts' way")
        end
    end
    for kind=1,#canopy.cells do assert(used[kind], "kind " .. kind .. " stands somewhere") end
    -- UI.lua has a texture (24) for every tree that shows: never more of them
    -- at once. Checked from the road's middle and both edges of the ground a
    -- kart can stand on, all along it, facing sixteen ways (the camera looks 60
    -- ahead of the kart).
    local POOL, most, ahead = 24, 0, {}
    for k=0,15 do ahead[k + 1] = {60 * math.cos(k * math.pi / 8), 60 * math.sin(k * math.pi / 8)} end
    for index=1,#data.centerline - 1,2 do
        local a, b = data.centerline[index], data.centerline[index + 1]
        local length = distance(a.x, a.y, b.x, b.y)
        if length > 0 then
            local nx, ny = -(b.y - a.y) / length, (b.x - a.x) / length
            for _,side in ipairs({-170, 0, 170}) do
                local x, y = a.x + side * nx, a.y + side * ny
                local close = {}
                for _,tree in ipairs(canopy.trees) do
                    local cell = canopy.cells[tree[1]]
                    local left, top = tree[2] - cell.ox, tree[3] + cell.oy
                    if left < x + M.VIEW_W / 2 + 60 and left + cell.w > x - M.VIEW_W / 2 - 60
                        and top > y - M.VIEW_H / 2 - 60 and top - cell.h < y + M.VIEW_H / 2 + 60 then
                        close[#close + 1] = {left, top, left + cell.w, top - cell.h}
                    end
                end
                for _,way in ipairs(ahead) do
                    local cx = math.max(M.VIEW_W / 2, math.min(data.width - M.VIEW_W / 2, x + way[1]))
                    local cy = math.max(M.VIEW_H / 2, math.min(data.height - M.VIEW_H / 2, y + way[2]))
                    local count = 0
                    for _,tree in ipairs(close) do
                        if tree[1] < cx + M.VIEW_W / 2 and tree[3] > cx - M.VIEW_W / 2
                            and tree[2] > cy - M.VIEW_H / 2 and tree[4] < cy + M.VIEW_H / 2 then
                            count = count + 1
                        end
                    end
                    most = math.max(most, count)
                end
            end
        end
    end
    assert(most >= (spec.most or 8) and most <= POOL, "at most " .. most .. " trees show at once")
    return canopy, over, most
end

return M
