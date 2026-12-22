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
-- What every zone run is asked is in tests/zone_checks.lua.
-- Pure offline checks: its look and drive in the client are separate,
-- pending checks (docs/art/tracks/felwood.md).
local Zone = assert(loadfile("tests/zone_checks.lua"))()
local AK = Zone.load()
local Track, Circuit = AK.Track, AK.Circuit
local data = AK.Zones.felwood

-- The generated definition: the zone at three units to the yard, 5248 x
-- 11392 (inside what the wire can carry), an open centerline run once, the
-- street's full grip 112 from the road's middle, two bridges narrowed to 42.
assert(data and data.id == "felwood" and data.version == 1 and data.width == 5248 and data.height == 11392
    and data.height <= 11663.75 and data.open == true and data.laps == 1 and data.fullSpeedToWalls == true
    and data.roadRadius == 112 and data.wallRadius == 112 and #data.narrows == 2 and #data.solids == 0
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
assert(Zone.gateNames(data) == "Emerald Sanctuary,Ruins of Constellas,Jaedenar,Bloodvenom Falls,"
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

-- Where the karts can go: the packed grid, the street's grip, the woods that
-- shut the course in, the two bridges, the gates, and the whole road driven.
local open, fromRoad = Zone.openCells(data), Zone.fromRoad(data)
local near = Zone.grip(track, data)
assert(near > 460, "the street's grip, checked at " .. near .. " points")
local cells, beyond = Zone.corridor(data, open, fromRoad)
assert(cells > 66000 and cells < 74000, "about 70,000 open cells: " .. cells)
assert(beyond > 1000, "slow ground lies open between the trunks: " .. beyond)
Zone.bridges(track, data, 110, 150)
Zone.gates(track, data, 360)
local steps = Zone.route(AK, track, data, spawn)
assert(steps > 3800, "the run walked in " .. steps .. " steps")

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

-- Its registration, its pictures and its canopy.
local course = Zone.registered(AK, data, "alterac_valley", "mount_hyjal")
local texels = Zone.pictures(course, data, open, "Felwood")
assert(texels < 0.5 * data.width * data.height, "only the ground by the road has a picture: " .. texels)
local canopy = Zone.canopy(track, course, data, fromRoad, {folder="Felwood", high=1024, kinds=16, least={150, 180}})
assert(#canopy.trees >= 190 and #canopy.trees <= 240, "great trees beside the road: " .. #canopy.trees)
-- Its gates' look, and its codes on the wire: appended, so every older
-- course keeps its own.
local style = AK.Presentation.GATE_STYLES.felwood
assert(style and style.post == "brazier" and #style.tint == 3, "its gates have their posts and light")
assert(AK.RoomProtocol.TRACKS[15] == "felwood" and AK.RoomProtocol.knowsTrack("felwood")
    and AK.RoomProtocol.TRACKS[14] == "alterac_valley", "the room protocol's fifteenth track")
print(("Felwood version 1: a sprint of eight gates south to north, %.0f units long, two bridged brooks, the woods shut "
    .. "176 from the road, %d pictures, %d trees above the karts, route walked"):format(track.length, #course.tiles,
    #canopy.trees))
