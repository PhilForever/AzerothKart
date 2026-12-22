-- Mount Hyjal, the Road to Hyjal's second course: one run (a sprint) along
-- the zone's one road at its real length, from the tunnel out of
-- Winterspring in its south-east corner, west through the foothills and the
-- Felblood Scar, north through Mourning's Rest, east through Dae'gun and
-- under the World Tree to the door of the Hyjal Summit raid. Its generated
-- definition (Zones.lua, from scripts/zone_layouts.py and
-- scripts/zone_paint.py) is of Felwood's kind (tests/test_felwood.lua): full
-- grip on the road and two kart lengths either side of it, slow ground
-- beyond it, shut in 176 units from the road's middle; four bridges. What
-- its canopy holds beside the great trees stands over the road itself: the
-- tunnel's mouth, a rock arch and two of the World Tree's roots.
-- What every zone run is asked is in tests/zone_checks.lua.
-- Pure offline checks: its look and drive in the client are separate,
-- pending checks (docs/art/tracks/mount-hyjal.md).
local Zone = assert(loadfile("tests/zone_checks.lua"))()
local AK = Zone.load()
local Track, Circuit = AK.Track, AK.Circuit
local data = AK.Zones.mount_hyjal

-- The generated definition: 7680 x 4864 at three units to the yard, an open
-- centerline run once, the street's full grip 112 from the road's middle,
-- four bridges narrowed to 42.
assert(data and data.id == "mount_hyjal" and data.version == 1 and data.width == 7680 and data.height == 4864
    and data.width <= 11663.75 and data.open == true and data.laps == 1 and data.fullSpeedToWalls == true
    and data.roadRadius == 112 and data.wallRadius == 112 and #data.narrows == 4 and #data.solids == 0
    and data.iceMap == nil,
    "Mount Hyjal version 1: 7680 x 4864, open, one run, full grip 112 either side, four bridges, no ice")
local track = Circuit.new(data, Track.crossesGate)
assert(track.open and track.laps == 1 and #track.gates == 8 and track.length > 19600 and track.length < 19900
    and track.iceAt == nil, "the zone's road at its real length, about 19,700 units: " .. track.length)
do  -- The longest road of all: more than a minute and a half flat out.
    local felwood = Circuit.new(AK.Zones.felwood, Track.crossesGate)
    assert(track.length / AK.Physics.MAX_SPEED > 95 and track.length > 1.2 * felwood.length,
        "longer than Felwood's by a fifth: " .. track.length .. " against " .. felwood.length)
end
assert(Zone.gateNames(data) == "Tainted Foothills,Felblood Scar,Malorne's Retreat,Mourning's Rest,"
    .. "Cradle of Tranquility,Dae'gun,Summit of Eternity,Hyjal Summit",
    "eight gates named for the places on the way, the finish the raid's")

-- Bottom to top, to the raid's door (the owner's words): the grid is south
-- of every gate but the first two, which lie in the same southern valley,
-- the finish north of every other, and it is crossed northwards.
local spawn = track.spawn()
local finish = data.gates[#data.gates]
for index,gate in ipairs(data.gates) do
    local middle = (gate.ay + gate.by) / 2
    assert((spawn.y < middle) == (index > 2), "the grid against " .. gate.name)
    assert(index == #data.gates or middle < finish.ay, gate.name .. " is south of the finish")
end
assert(finish.ay == finish.by and finish.ay == 4440 and finish.ny == 1, "the finish is crossed northwards")
-- The grid: on the road out of the tunnel, facing along it (west-north-west),
-- the first gate (crossed westwards) ahead of it, the tunnel behind.
local first = data.centerline[1]
assert(track.surfaceAt(spawn.x, spawn.y) == "road" and math.abs(spawn.heading - 2.732412) < 1e-9
    and math.cos(spawn.heading) < 0 and math.sin(spawn.heading) > 0 and spawn.x < first.x
    and data.gates[1].nx == -1 and spawn.x > data.gates[1].ax, "the grid faces down the road toward the first gate")

-- Where the karts can go: the packed grid, the street's grip, the country
-- that shuts the course in, the four bridges, the gates, and the whole road
-- driven.
local open, fromRoad = Zone.openCells(data), Zone.fromRoad(data)
local near = Zone.grip(track, data)
assert(near > 560, "the street's grip, checked at " .. near .. " points")
local cells, beyond = Zone.corridor(data, open, fromRoad)
assert(cells > 73000 and cells < 80000, "about 76,000 open cells: " .. cells)
assert(beyond > 1000, "slow ground lies open beside the street: " .. beyond)
Zone.bridges(track, data, 140, 210)
Zone.gates(track, data, 390)
local steps = Zone.route(AK, track, data, spawn)
assert(steps > 5000, "the run walked in " .. steps .. " steps")

-- The heights (inert, ADR 0015): the road climbs more than 2,200 units (740
-- yards) from the foothills, its lowest ground just out of the tunnel.
local heights = data.elevation.centerline
assert(#heights == #data.centerline and #data.elevation.branches == 0, "a height per centerline point")
local low, high, lowAt = math.huge, -math.huge, 0
for index,value in ipairs(heights) do
    if value < low then low, lowAt = value, index end
    high = math.max(high, value)
end
assert(low == 0 and lowAt < 60 and high > 2300 and high < 2400 and heights[#heights] > 2200,
    ("the road climbs from %.0f to %.0f, its lowest at point %d"):format(low, high, lowAt))

-- Its registration, its pictures and its canopy.
local course = Zone.registered(AK, data, "felwood", "mirage_raceway")
local texels = Zone.pictures(course, data, open, "MountHyjal")
assert(texels < 0.9 * data.width * data.height, "only the ground by the road has a picture: " .. texels)
local canopy, over = Zone.canopy(track, course, data, fromRoad, {folder="MountHyjal", high=2048, kinds=16, least={150, 180},
    spans={[14]="the tunnel's mouth", [15]="the rock arch", [16]="the World Tree's root"}})
assert(#canopy.trees >= 140 and #canopy.trees <= 200, "great trees beside the road: " .. #canopy.trees)
-- What stands over the road: the tunnel's mouth behind the grid, the rock
-- arch, two roots, in the order the road passes them. None narrows the
-- street: under each it is open 80 either side of the road's middle.
assert(#over == 4 and over[1][1] == "the tunnel's mouth" and over[1][2] > spawn.x and over[2][1] == "the rock arch"
    and over[3][1] == "the World Tree's root" and over[4][1] == "the World Tree's root", "four things over the road")
for _,span in ipairs(over) do
    local under = 0
    for index=1,#data.centerline - 1 do
        local a, b = data.centerline[index], data.centerline[index + 1]
        local length = Zone.distance(a.x, a.y, b.x, b.y)
        if length > 0 and Zone.distance(a.x, a.y, span[2], span[3]) < 260 and a.x < 7560 then
            for _,side in ipairs({-80, -40, 0, 40, 80}) do
                local x, y = a.x - side * (b.y - a.y) / length, a.y + side * (b.x - a.x) / length
                assert(track.surfaceAt(x, y) == "road", ("under %s the street is shut at %.0f, %.0f"):format(span[1], x, y))
                under = under + 1
            end
        end
    end
    assert(under > 60, span[1] .. ": " .. under .. " places looked at")
end
-- Its gates' look, and its codes on the wire: appended, so every older
-- course keeps its own.
local style = AK.Presentation.GATE_STYLES.mount_hyjal
assert(style and style.post == "brazier" and #style.tint == 3, "its gates have their posts and light")
assert(AK.RoomProtocol.TRACKS[16] == "mount_hyjal" and AK.RoomProtocol.knowsTrack("mount_hyjal")
    and AK.RoomProtocol.TRACKS[15] == "felwood", "the room protocol's sixteenth track")
print(("Mount Hyjal version 1: a sprint of eight gates to the raid's door, %.0f units long, four bridges, the country shut "
    .. "176 from the road, %d pictures, %d trees and four arches above the karts, route walked"):format(track.length,
    #course.tiles, #canopy.trees - 4))
