-- Winterspring, the first of the Road to Hyjal: one run (a sprint) from the
-- wind riders' roost outside Everlook along the town's wall and south down the
-- snow road, past Ice Thistle Hills and Owl Wing Thicket, over the bridge of rock
-- that spans Frostwhisper Gorge, and through Darkwhisper Gorge's canyons and
-- the tunnels between them into the last tunnel, the one Mount Hyjal's run
-- comes out of: the finish is inside it. Its generated definition (Zones.lua,
-- from scripts/zone_layouts.py and scripts/zone_paint.py) is of Felwood's
-- kind (tests/test_felwood.lua): full grip on the road and two kart lengths
-- either side of it, slow ground beyond it, shut in 176 units from the
-- road's middle. Its narrows are no bridges over brooks: one of rock over a
-- gulf, and five tunnels, the rock over each a piece of the canopy.
-- What every zone run is asked is in tests/zone_checks.lua.
-- Pure offline checks: its look and drive in the client are separate,
-- pending checks (docs/art/tracks/winterspring.md).
local Zone = assert(loadfile("tests/zone_checks.lua"))()
local AK = Zone.load()
local Track, Circuit = AK.Track, AK.Circuit
local data = AK.Zones.winterspring

-- The generated definition: 3840 x 8192 at three units to the yard, an open
-- centerline run once, the street's full grip 112 from the road's middle.
assert(data and data.id == "winterspring" and data.version == 1 and data.width == 3840 and data.height == 8192
    and data.height <= 11663.75 and data.open == true and data.laps == 1 and data.fullSpeedToWalls == true
    and data.roadRadius == 112 and data.wallRadius == 112 and #data.narrows == 6 and #data.solids == 0
    and data.iceMap == nil,
    "Winterspring version 1: 3840 x 8192, open, one run, full grip 112 either side, a bridge and five tunnels, no ice")
local track = Circuit.new(data, Track.crossesGate)
assert(track.open and track.laps == 1 and #track.gates == 8 and track.length > 11000 and track.length < 11300
    and track.iceAt == nil, "the zone's road at its real length, about 11,100 units: " .. track.length)
assert(Zone.gateNames(data) == "Everlook,Ice Thistle Hills,Owl Wing Thicket,Frostwhisper Gorge,"
    .. "Darkwhisper Gorge,The Broken Gate,The Serpent's Spine,Hyjal Tunnel",
    "eight gates named for the places on the way, the finish the tunnel's")

-- North to south, then west (the owner's line): the grid lies north of every
-- gate, the finish west of every other; the first five gates are passed
-- southwards, the last three westwards.
local spawn = track.spawn()
local finish = data.gates[#data.gates]
for index,gate in ipairs(data.gates) do
    assert(spawn.y > math.max(gate.ay, gate.by), "the grid is north of " .. gate.name)
    assert(index == #data.gates or math.min(gate.ax, gate.bx) > finish.ax, gate.name .. " is east of the finish")
    local nx, ny = index > 5 and -1 or 0, index < 6 and -1 or 0
    assert(gate.nx == nx and gate.ny == ny, gate.name .. " is passed the way the road goes")
end
-- The grid: at the flight path, on the road and facing down it (south, a
-- little west), the start's banner ahead.
assert(track.surfaceAt(spawn.x, spawn.y) == "road" and math.abs(spawn.heading + 1.813588) < 1e-9
    and math.sin(spawn.heading) < -0.9 and spawn.y > 7900, "the grid faces down the road")

-- Where the karts can go: the packed grid, the street's grip, the country
-- that shuts the course in, the bridge and the tunnels, the gates, and the
-- whole road driven.
local open, fromRoad = Zone.openCells(data), Zone.fromRoad(data)
local near = Zone.grip(track, data)
assert(near > 260, "the street's grip, checked at " .. near .. " points")
local cells, beyond = Zone.corridor(data, open, fromRoad)
assert(cells > 39000 and cells < 45000, "about 42,000 open cells: " .. cells)
assert(beyond > 700, "slow ground lies open beside the street: " .. beyond)
local ways = Zone.ways(track, data, {["Frostwhisper bridge"]=66, ["First tunnel"]=72, ["Second tunnel"]=72,
    ["Third tunnel"]=72, ["Fourth tunnel"]=72, ["Hyjal tunnel"]=72})
assert(ways > 40, "the bridge and the tunnels, looked at in " .. ways .. " places")
Zone.gates(track, data, 420, 130)
local steps = Zone.route(AK, track, data, spawn)
assert(steps > 2600, "the run walked in " .. steps .. " steps")

-- Everlook is walled, in the bend on the right of the start (the owner's
-- picture): down its west wall and along its south wall the street is open
-- 86 units from its middle, and the wall shuts all from 128 on; nothing is
-- open at the gate or anywhere in the town. Across the road from it the
-- ground is open farther out.
do
    local function isOpen(x, y) return open(math.floor(x / 8), math.floor(y / 8)) end
    for _,place in ipairs({{2500, 7537}, {2542, 7580}, {2600, 7600}, {2704, 7700}, {2704, 7830}, {2810, 7580}, {2880, 7760},
        {2900, 7480}, {2520, 7690}}) do
        assert(not isOpen(place[1], place[2]), ("the town is shut at %d, %d"):format(place[1], place[2]))
    end
    local looked, across = 0, 0
    for index=1,#data.centerline - 1 do
        local a, b = data.centerline[index], data.centerline[index + 1]
        local length = Zone.distance(a.x, a.y, b.x, b.y)
        if length > 0 and (a.x < 2400 and a.y > 7505 and a.y < 7760 or a.x > 2500 and a.x < 2660 and a.y > 7250) then
            local nx, ny = -(b.y - a.y) / length, (b.x - a.x) / length         -- to the left of the way: the town's side
            assert(isOpen(a.x + 86 * nx, a.y + 86 * ny), ("the street is open by the wall at %.0f, %.0f"):format(a.x, a.y))
            for out=128,176,8 do
                assert(not isOpen(a.x + out * nx, a.y + out * ny),
                    ("the wall shuts the ground %d out at %.0f, %.0f"):format(out, a.x, a.y))
            end
            if isOpen(a.x - 128 * nx, a.y - 128 * ny) then across = across + 1 end
            looked = looked + 1
        end
    end
    assert(looked > 25 and across > looked / 2, ("the wall, looked at in %d places, the ground open across the road in %d")
        :format(looked, across))
    local first = data.gates[1]
    assert(math.max(first.ax, first.bx) < 2456 and math.min(first.ax, first.bx) < 2160, "the first gate ends at the wall")
end

-- The run ends in the tunnel to Mount Hyjal: the finish is crossed inside
-- the last narrows, well in from its mouth, and there is road enough beyond
-- it to stop on.
do
    local last = data.narrows[#data.narrows]
    local middle = (finish.ay + finish.by) / 2
    local mouth, back = data.centerline[last.first], data.centerline[#data.centerline]
    assert(last.name == "Hyjal tunnel" and last.last >= #data.centerline - 1, "the road ends in the last tunnel")
    assert(Zone.distance(finish.ax, middle, mouth.x, mouth.y) > 180, "the finish is well inside it")
    assert(Zone.distance(finish.ax, middle, back.x, back.y) > 150, "and the road runs on beyond it")
end

-- The heights (inert, ADR 0015): the road climbs some 740 units (247 yards)
-- from below Everlook to the last canyon.
local heights = data.elevation.centerline
assert(#heights == #data.centerline and #data.elevation.branches == 0, "a height per centerline point")
local low, high, lowAt = math.huge, -math.huge, 0
for index,value in ipairs(heights) do
    if value < low then low, lowAt = value, index end
    high = math.max(high, value)
end
assert(low == 0 and lowAt < 120 and high > 700 and high < 780 and heights[#heights] > 700,
    ("the road climbs from %.0f to %.0f, its lowest at point %d"):format(low, high, lowAt))

-- Its registration (the first of its cup), its pictures and its canopy.
local course = Zone.registered(AK, data, "alterac_valley", "felwood")
for _,listed in ipairs(AK.Courses.LIST) do
    if listed.cup == "hyjal" then
        assert(listed == course, "Winterspring is listed first in the Road to Hyjal")
        break
    end
end
local texels = Zone.pictures(course, data, open, "Winterspring", 150000)
assert(texels < 0.6 * data.width * data.height, "only the ground by the road has a picture: " .. texels)
local spans = {[11]="the start's banner", [12]="the arch of ice", [13]="the first broken gate", [14]="the second broken gate",
    [15]="the serpent's spine", [16]="the first tunnel", [17]="the second tunnel", [18]="the third tunnel",
    [19]="the fourth tunnel", [20]="the tunnel to Hyjal"}
local canopy, over = Zone.canopy(track, course, data, fromRoad, {folder="Winterspring", high=2048, kinds=20, least={60, 150},
    spans=spans})
assert(#canopy.trees >= 48 and #canopy.trees <= 70, "great trees beside the road: " .. #canopy.trees)
-- What stands over the road, in the order the road passes it. None narrows
-- the street: under each it is open 80 either side of the road's middle, in a
-- tunnel 60.
local order = {}
for _,span in ipairs(over) do order[#order + 1] = span[1] end
assert(table.concat(order, ", ") == "the start's banner, the arch of ice, the first broken gate, the first tunnel, "
    .. "the second broken gate, the second tunnel, the serpent's spine, the third tunnel, the fourth tunnel, "
    .. "the tunnel to Hyjal", "ten things over the road: " .. table.concat(order, ", "))
for _,span in ipairs(over) do
    local tunnel = span[1]:find("tunnel", 1, true)
    local wide = tunnel and {-60, -30, 0, 30, 60} or {-80, -40, 0, 40, 80}
    local under = 0
    for index=1,#data.centerline - 1 do
        local a, b = data.centerline[index], data.centerline[index + 1]
        local length = Zone.distance(a.x, a.y, b.x, b.y)
        if length > 0 and Zone.distance(a.x, a.y, span[2], span[3]) < 170 then
            for _,side in ipairs(wide) do
                local x, y = a.x - side * (b.y - a.y) / length, a.y + side * (b.x - a.x) / length
                assert(track.surfaceAt(x, y) == "road", ("under %s the street is shut at %.0f, %.0f"):format(span[1], x, y))
                under = under + 1
            end
        end
    end
    assert(under > 60, span[1] .. ": " .. under .. " places looked at")
end
-- The rock over each tunnel hides it from mouth to mouth, and a kart inside
-- sees through it: at the tunnel's middle the roof is as faint as it gets.
for _,n in ipairs(data.narrows) do
    if n.wallRadius == 72 then
        local a, b = data.centerline[n.first], data.centerline[n.last + 1]
        local mx, my, best = (a.x + b.x) / 2, (a.y + b.y) / 2, 1
        for _,tree in ipairs(canopy.trees) do
            if (spans[tree[1]] or ""):find("tunnel", 1, true) then
                best = math.min(best, AK.Presentation.canopyAlpha(canopy, tree, mx, my))
            end
        end
        assert(best <= 0.31, n.name .. "'s roof fades over a kart in it: " .. best)
    end
end
-- Its gates' look, and its codes on the wire: appended, so every older
-- course keeps its own.
local style = AK.Presentation.GATE_STYLES.winterspring
assert(style and style.post == "brazier" and #style.tint == 3, "its gates have their posts and light")
assert(AK.RoomProtocol.TRACKS[17] == "winterspring" and AK.RoomProtocol.knowsTrack("winterspring")
    and AK.RoomProtocol.TRACKS[16] == "mount_hyjal", "the room protocol's seventeenth track")
print(("Winterspring version 1: a sprint of eight gates into the tunnel to Hyjal, %.0f units long, a bridge of rock and five "
    .. "tunnels, the country shut 176 from the road, %d pictures, %d trees and ten pieces over the road, route walked")
    :format(track.length, #course.tiles, #canopy.trees - 10))
