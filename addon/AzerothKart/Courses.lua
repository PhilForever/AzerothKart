-- The selectable courses, grouped into cups: presentation data (names,
-- scenery picture, off-road wording, dust colour) plus which pure geometry
-- builds each one. Independent of WoW APIs; UI and the menus read it.
-- A Scarlet Crusade Cup course is a dungeon sprint: one run from the start
-- to the last gate (its geometry sets `laps`). A Battlegrounds Cup course is
-- a course on two floors (LayeredTrack.lua), Warsong Gulch, or a circuit on
-- one (Circuit.lua, from Battlegrounds.lua): Arathi Basin, and Alterac
-- Valley, an open circuit run once (a sprint) whose scenery is in tiles.
-- A Road to Hyjal course is a zone run: a sprint as Alterac Valley's along
-- a whole zone's own road (Circuit.lua, from Zones.lua: `source`).
local _, namespace = ...
local Courses = {DEFAULT_ID="mirage_raceway"}

local TRACKS = "Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\"

Courses.CUPS = {
    {id="proving", name="Proving Grounds"},
    {id="capital", name="Capital Cities Cup"},
    {id="scarlet", name="Scarlet Crusade Cup"},
    {id="battlegrounds", name="Battlegrounds Cup"},
    {id="hyjal", name="Road to Hyjal"},
}

-- Display order. A course marked `soon` is listed but cannot be selected.
-- background: the scenery picture for the follow camera (one texel per world
-- unit). Development geometry fixtures are deliberately absent from this list.
-- short: the name on the window's Track button, where space is tight.
Courses.LIST = {
    {id="mirage_raceway", name="Mirage Raceway", cup="proving", geometry="mirage",
        background=TRACKS .. "SaltFlats\\Background.tga",
        rough={label="Rough salt", feedback="Slowing on rough salt"},
        dust={0.95,0.90,0.81}, ground={0.12,0.11,0.09},
        status="Mirage Raceway | Start for 3 laps | Off-road: rough salt"},
    {id="stormwind_city", name="Stormwind City Circuit", short="Stormwind City", cup="capital", geometry="city",
        background=TRACKS .. "Stormwind\\Background.tga",
        dust={0.86,0.84,0.80}, ground={0.20,0.27,0.16},
        status="Stormwind City Circuit | Start for 3 laps | Full speed to the street walls"},
    {id="ironforge_gp", name="Ironforge Grand Prix", short="Ironforge", cup="capital", geometry="city",
        background=TRACKS .. "Ironforge\\Background.tga",
        rough={label="Off-road", feedback="Slowing off the road"},
        dust={0.70,0.64,0.58}, ground={0.12,0.10,0.09},
        status="Ironforge Grand Prix | Start for 3 laps | Walls and landmarks are solid"},
    {id="darnassus_canopy", name="Darnassus Canopy Run", short="Darnassus", cup="capital", geometry="city",
        background=TRACKS .. "Darnassus\\Background.tga",
        dust={0.84,0.82,0.88}, ground={0.16,0.20,0.10},
        status="Darnassus Canopy Run | Start for 3 laps | Full speed to the street walls"},
    {id="orgrimmar_canyon", name="Orgrimmar Canyon Rush", short="Orgrimmar", cup="capital", geometry="city",
        background=TRACKS .. "Orgrimmar\\Background.tga",
        dust={0.82,0.58,0.40}, ground={0.26,0.14,0.09},
        status="Orgrimmar Canyon Rush | Start for 3 laps | Full speed to the street walls"},
    {id="thunder_bluff_skyway", name="Thunder Bluff Skyway", short="Thunder Bluff", cup="capital", geometry="city",
        background=TRACKS .. "ThunderBluff\\Background.tga",
        dust={0.86,0.82,0.74}, ground={0.43,0.47,0.38},
        status="Thunder Bluff Skyway | Start for 3 laps | Full speed to the street walls"},
    {id="undercity_slime", name="Undercity Slime Circuit", short="Undercity", cup="capital", geometry="city",
        background=TRACKS .. "Undercity\\Background.tga",
        dust={0.62,0.70,0.56}, ground={0.10,0.10,0.09},
        status="Undercity Slime Circuit | Start for 3 laps | Full speed to the street walls"},
    {id="scarlet_graveyard", name="Scarlet Graveyard", short="Graveyard", cup="scarlet", geometry="dungeon",
        background=TRACKS .. "ScarletGraveyard\\Background.tga",
        dust={0.78,0.74,0.68}, ground={0.05,0.05,0.05},
        status="Scarlet Graveyard | Sprint to Honor's Tomb | Full speed on the grass; graves block"},
    {id="scarlet_library", name="Scarlet Library", short="Library", cup="scarlet", geometry="dungeon",
        background=TRACKS .. "ScarletLibrary\\Background.tga",
        dust={0.80,0.74,0.66}, ground={0.05,0.05,0.05},
        status="Scarlet Library | Sprint to Arcanist Doan | Full speed across the cloister's lawn"},
    {id="scarlet_armory", name="Scarlet Armory", short="Armory", cup="scarlet", geometry="dungeon",
        background=TRACKS .. "ScarletArmory\\Background.tga",
        dust={0.80,0.72,0.62}, ground={0.05,0.05,0.05},
        status="Scarlet Armory | Sprint to Herod | Down the Hall of Champions' stairs to finish"},
    {id="scarlet_cathedral", name="Scarlet Cathedral", short="Cathedral", cup="scarlet", geometry="dungeon",
        background=TRACKS .. "ScarletCathedral\\Background.tga",
        dust={0.78,0.74,0.68}, ground={0.05,0.05,0.05},
        status="Scarlet Cathedral | Sprint to the altar | Up the stairs and turn at the landing"},
    -- Up each base's outside ramp, in at its front door, round its flag, out
    -- down its tunnel; two floors where each base's plateau crosses its
    -- tunnel. Its floor-aware physics and protocol context are separate from
    -- flat courses.
    {id="warsong_gulch", name="Warsong Gulch", short="Warsong", cup="battlegrounds", geometry="layered",
        guideArrow=true,
        background=TRACKS .. "WarsongGulch\\Background.tga", roofs=TRACKS .. "WarsongGulch\\Roofs.tga",
        dust={0.80,0.74,0.60}, ground={0.14,0.17,0.10},
        status="Warsong Gulch | Start for 3 laps | Up each ramp, round the flag, out by the tunnel"},
    -- Round the basin on its real roads, down to the Gold Mine and up to the
    -- Lumber Mill: a circuit (the cities' street rules) on the basin's own
    -- ground, selectable in solo and the two-peer lobby. No guiding arrow:
    -- the way is plain (the owner keeps the arrow for Warsong Gulch alone).
    {id="arathi_basin", name="Arathi Basin", short="Arathi", cup="battlegrounds", geometry="circuit", boostOnGrass=true,
        background=TRACKS .. "ArathiBasin\\Background.tga",
        dust={0.80,0.76,0.62}, ground={0.30,0.30,0.16},
        status="Arathi Basin | Start for 3 laps | Down to the Gold Mine, up to the Lumber Mill"},
    -- From the Horde's side to the Alliance's: one run down the valley's
    -- real road (Circuit.lua's open course, `laps` 1) from Frostwolf Village
    -- to Dun Baldar. Full grip a few kart lengths either side of the road,
    -- slow snow beyond it to the valley's natural walls (its grassMap), and
    -- the Field of Strife frozen over (its iceMap: opt-in ice physics).
    -- Its scenery is 2048 x 7168: `tiles`, four pictures each a band of the
    -- world (every course's picture stays at most 2048 a side, the largest
    -- the owner's client has shown), the first its `background`.
    {id="alterac_valley", name="Alterac Valley", short="Alterac", cup="battlegrounds", geometry="circuit", laps=1,
        background=TRACKS .. "AlteracValley\\Background1.tga",
        tiles={
            {path=TRACKS .. "AlteracValley\\Background1.tga", x0=0, y0=0, x1=2048, y1=2048},
            {path=TRACKS .. "AlteracValley\\Background2.tga", x0=0, y0=2048, x1=2048, y1=4096},
            {path=TRACKS .. "AlteracValley\\Background3.tga", x0=0, y0=4096, x1=2048, y1=6144},
            {path=TRACKS .. "AlteracValley\\Background4.tga", x0=0, y0=6144, x1=2048, y1=7168},
        },
        rough={label="Deep snow",feedback="Slowing in deep snow"},
        dust={0.90,0.93,0.97}, ground={0.70,0.72,0.76},
        status="Alterac Valley | Sprint to Dun Baldar | Deep snow off the road; ice on the Field of Strife"},
    -- The Road to Hyjal's first: Winterspring, from the wind riders' roost
    -- outside Everlook south down the snow road, over Frostwhisper Gorge and
    -- through Darkwhisper Gorge into the tunnel Mount Hyjal's run comes out
    -- of (3840 x 8192, three units to the yard), built and drawn as Felwood
    -- below. One narrow bridge of rock and five tunnels: the rock over each
    -- tunnel is a piece of the canopy, so it fades as the player's kart goes
    -- in under it. Its times stay on the player's own board too.
    {id="winterspring", name="Winterspring", cup="hyjal", geometry="circuit", source="Zones", laps=1,
        background=TRACKS .. "Winterspring\\Background1.tga",
        rough={label="Rough ground",feedback="Slowing on rough ground"},
        dust={0.80,0.80,0.86}, ground={0.05,0.05,0.08},
        status="Winterspring | Sprint into the tunnel to Hyjal | Full grip on the road and its verge; beyond is slow"},
    -- Felwood's one road from the Ashenvale border north to Timbermaw Hold,
    -- as long as it is in the game (5248 x 11392, three units to the yard;
    -- zoneScenery: only what a camera can show has a picture, and the great
    -- trees beside the road are its canopy). An open circuit run once, as
    -- Alterac Valley; full grip on the street, slow ground between the trunks
    -- beyond it, shut by the thick of the woods (its grassMap); two bridges.
    -- No ice. Its times stay on the player's own board for now: ScoreSync's
    -- HELLO has no slot for a fifteenth course.
    {id="felwood", name="Felwood", cup="hyjal", geometry="circuit", source="Zones", laps=1,
        background=TRACKS .. "Felwood\\Background1.tga",
        rough={label="Undergrowth",feedback="Slowing in the undergrowth"},
        dust={0.60,0.58,0.42}, ground={0.05,0.06,0.04},
        status="Felwood | Sprint to Timbermaw Hold | Full grip on the road and its verge; the woods are slow"},
    -- The last: Mount Hyjal's one road from the tunnel out of
    -- Winterspring up to the raid's door (7680 x 4864, three units to the
    -- yard), built and drawn as Felwood; the country changes along it, and
    -- its canopy holds what stands over the road: a rock arch and two of the
    -- World Tree's roots. Four bridges. Its times stay on the player's own
    -- board too.
    {id="mount_hyjal", name="Mount Hyjal", cup="hyjal", geometry="circuit", source="Zones", laps=1,
        background=TRACKS .. "MountHyjal\\Background1.tga",
        rough={label="Rough ground",feedback="Slowing on rough ground"},
        dust={0.58,0.54,0.48}, ground={0.05,0.05,0.07},
        status="Mount Hyjal | Sprint to the raid entrance | Full grip on the road and its verge; beyond is slow"},
}

-- A zone run's scenery, from its data (Zones.lua): `tiles`, its pictures
-- (Background1 on, in its folder), each its box of the world, and
-- `canopy`, the trees drawn above the karts (Presentation.canopyCrop): the
-- atlas' size, each kind's cell of it and every tree's kind and place. The
-- pictures past the first are named after the course's `background`, ending
-- and all: the release package's are BLPs, and its builder
-- (scripts/build_release.py) says so there alone.
local function zoneScenery(course)
    local zone = namespace.Zones and namespace.Zones[course.id]
    if not zone or type(zone.tiles) ~= "table" or type(zone.canopy) ~= "table" then return end
    local folder,ending = course.background:match("^(.*)Background1(%.%a+)$")
    local tiles = {}
    for index,box in ipairs(zone.tiles) do
        tiles[index] = {path=folder .. "Background" .. index .. ending, x0=box.x0, y0=box.y0, x1=box.x1, y1=box.y1}
    end
    course.tiles = tiles
    course.canopy = {path=folder .. "Canopy.tga", width=zone.canopy.width, height=zone.canopy.height,
        cells=zone.canopy.cells, trees=zone.canopy.trees}
end

local byId = {}
for index,course in ipairs(Courses.LIST) do
    course.index = index
    byId[course.id] = course
    if course.source == "Zones" and type(namespace) == "table" then zoneScenery(course) end
end

function Courses.get(id)
    return byId[id]
end

function Courses.available(id)
    local course = byId[id]
    return course ~= nil and not course.soon
end

-- All production courses use the same two-peer controller. Geometry supplies
-- the race target: three laps on circuits, one ordered run on dungeon sprints.
function Courses.multiplayer(id)
    return Courses.available(id)
end

-- The next selectable course after `id` in display order, wrapping round.
-- Optional multiplayerOnly filters the lobby without changing the solo cycle.
function Courses.next(id, multiplayerOnly)
    local start = byId[id] and byId[id].index or 0
    for step=1,#Courses.LIST do
        local course = Courses.LIST[(start+step-1)%#Courses.LIST+1]
        if not course.soon and (not multiplayerOnly or Courses.multiplayer(course.id)) then return course.id end
    end
    return id
end

-- A two-floor course's roofs (presentation data beside its geometry): boxes
-- of its roof picture drawn over the ground, each with the boxes under it
-- that fade it (Presentation.roofAlpha). nil for every other course.
function Courses.roofs(id)
    local course = byId[id]
    if not course or course.geometry ~= "layered" then return nil end
    local definition = namespace.Battlegrounds and namespace.Battlegrounds[id]
    return definition and definition.overlays
end

-- A guided course's reviewed way round (presentation data, as its roofs): the
-- route's points and, per gate, the point the route drives to as it crosses
-- that gate; nil when the course has none (Presentation.guideHeading then
-- points at the next gate).
function Courses.route(id)
    local course = byId[id]
    if not course or not course.guideArrow or (course.geometry ~= "layered" and course.geometry ~= "circuit") then
        return nil
    end
    local definition = namespace.Battlegrounds and namespace.Battlegrounds[id]
    if not definition or type(definition.route) ~= "table" or type(definition.routeGates) ~= "table" then
        return nil
    end
    return {points=definition.route, gates=definition.routeGates}
end

-- The pure track for a course; crossesGate is the shared gate predicate.
-- Built tracks are kept: geometry never changes after load.
local built = {}
function Courses.build(id, crossesGate)
    local course = byId[id]
    if not course or course.soon then return nil end
    if built[id] then return built[id] end
    local track
    if course.geometry == "mirage" then
        track = namespace.MirageRaceway.new(crossesGate)
    elseif course.geometry == "city" then
        local definition = namespace.CapitalCities and namespace.CapitalCities[id]
        track = definition and namespace.Circuit.new(definition, crossesGate)
    elseif course.geometry == "dungeon" then
        local definition = namespace.ScarletCrusade and namespace.ScarletCrusade[id]
        track = definition and namespace.Dungeon and namespace.Dungeon.new(definition, crossesGate)
    elseif course.geometry == "layered" then
        local definition = namespace.Battlegrounds and namespace.Battlegrounds[id]
        track = definition and namespace.LayeredTrack and namespace.LayeredTrack.new(definition, crossesGate)
    elseif course.geometry == "circuit" then
        -- A circuit's data: Battlegrounds.lua's, or the file its `source` names.
        local data = namespace[course.source or "Battlegrounds"]
        local definition = data and data[id]
        -- A zone run without its passability grid would be a road with no edge,
        -- and without its pictures a road through nothing.
        if course.source == "Zones" and (not definition or not definition.grassMap or not course.tiles) then return nil end
        -- A missing generated collision map must never silently load the old
        -- walls with the new Arathi version and scoreboard context.
        if id == "arathi_basin" and (not definition or not definition.grassMap) then return nil end
        if id == "alterac_valley" and (not definition or not definition.grassMap or not definition.iceMap) then return nil end
        track = definition and namespace.Circuit.new(definition, crossesGate)
    end
    -- Constructor-only rule: set before caching; runs and tickets copy this
    -- immutable course flag, so physics/version selection cannot diverge.
    if track and course.boostOnGrass==true then track.boostOnGrass=true end
    built[id] = track
    return track
end

if type(namespace) == "table" then namespace.Courses = Courses end
return Courses
