-- A party race room (Room.lua) between simulated clients: every message goes
-- through RoomProtocol text and a group channel with latency, jitter and
-- loss. Offline: what the real group channel delivers is a client check.
local AK = {}
for _, name in ipairs({"RoomProtocol", "Room"}) do
    assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", AK)
end
local P, Room = AK.RoomProtocol, AK.Room
local modules = {RoomProtocol=P}
local mirage = {id="mirage_raceway", version=1, physics=12, laps=3}
local stormwind = {id="stormwind_city", version=3, physics=12, laps=3}

-- A group: clients with their own clocks and one-way latencies. A send
-- reaches the server after the sender's latency and every member (the sender
-- too) after their own.
local function group(options)
    options = options or {}
    local g = {time=100, clients={}, byName={}, queue={}, seed=options.seed or 7, loss=options.loss or 0,
        jitter=options.jitter or 0, sent=0, lost=0}
    function g.rand()
        g.seed = g.seed * 16807 % 2147483647
        return g.seed / 2147483647
    end
    function g.add(name, latency, offset)
        local c = {name=name, latency=latency or 0.05, offset=offset or 0, heard={}, events={}, muted=false}
        function c.now() return g.time + c.offset end
        g.clients[#g.clients + 1] = c
        g.byName[name] = c
        return c
    end
    function g.broadcast(sender, payload)
        g.sent = g.sent + 1
        for _, c in ipairs(g.clients) do
            if not c.gone and not sender.gone then
                if g.rand() < g.loss then g.lost = g.lost + 1
                else
                    g.queue[#g.queue + 1] = {at=g.time + sender.latency + c.latency + g.rand() * g.jitter,
                        to=c, from=sender.name, payload=payload, order=#g.queue}
                end
            end
        end
    end
    function g.step(seconds)
        local finish = g.time + (seconds or 1 / 60)
        while g.time < finish - 1e-9 do
            g.time = g.time + 1 / 60
            table.sort(g.queue, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.order < b.order end)
            while g.queue[1] and g.queue[1].at <= g.time do
                local item = table.remove(g.queue, 1)
                local c = item.to
                local message = assert(P.decode(item.payload))
                if message.kind == "H" then c.heard[item.from] = message end
                if c.room then
                    local ok, event = Room.receive(c.room, c.now(), item.from, message)
                    if ok and event then c.events[#c.events + 1] = event end
                end
            end
            for _, c in ipairs(g.clients) do
                if c.room and not c.gone then
                    Room.tick(c.room, c.now())
                    local out = not c.muted and Room.next(c.room, c.now())
                    if out then
                        g.broadcast(c, assert(P.encode(out)))
                        Room.sent(c.room, c.now(), out)
                    end
                end
            end
        end
    end
    function g.view(c) return Room.view(c.room, c.now()) end
    return g
end

local function host(g, c, track, code)
    c.room = assert(Room.open({name=c.name, kartId="steam_tank", now=c.now(), code=code or "AB12", track=track or mirage,
        modules=modules}))
    Room.setLatency(c.room, c.latency)
end
local function join(g, c, hostName, kart)
    c.room = assert(Room.join({name=c.name, kartId=kart or "gyrocopter", now=c.now(), hostName=hostName,
        announce=assert(c.heard[hostName], "the host's notice was heard"), modules=modules}))
    Room.setLatency(c.room, c.latency)
end
local function names(view, field)
    local out = {}
    for _, racer in ipairs(view.racers) do
        if field == nil or racer[field] then out[#out + 1] = racer.name or "?" end
    end
    table.sort(out)
    return table.concat(out, ",")
end

-- Refusals when a room is made.
assert(select(2, Room.open({name="A B", kartId="basic", now=1, code="ab12", track=mirage, modules=modules})) == "code")
assert(select(2, Room.open({name="", kartId="basic", now=1, code="AB12", track=mirage, modules=modules})) == "identity")
assert(select(2, Room.open({name="A B", kartId="no_kart", now=1, code="AB12", track=mirage, modules=modules})) == "identity")
assert(select(2, Room.open({name="A B", kartId="basic", now=1, code="AB12", track={id="test_oval", version=1, physics=12, laps=3},
    modules=modules})) == "track")
assert(select(2, Room.open({name="A B", kartId="basic", now=-1, code="AB12", track=mirage, modules=modules})) == "clock")
assert(select(2, Room.join({name="A B", kartId="basic", now=1, hostName="A B", announce={kind="H", room="AB12"},
    modules=modules})) == "announce", "nobody joins its own room")
assert(Room.view({}) == nil and Room.next({}, 1) == nil and Room.receive({}, 1, "A B", {}) == false)

-- A lobby of five over a group channel: the host's notice is heard, members
-- join without typing anything, and everyone shows the same racers.
local g = group({jitter=0.03})
local thrall = g.add("Thrall Hellscream", 0.04, 0)
local jaina = g.add("Jaina Proudmoore", 0.09, 250.5)
local vol = g.add("Vol'jin Darkspear", 0.12, -40.25)
local sylvanas = g.add("Sylvanas Windrunner", 0.15, 7)
local anduin = g.add("Anduin Wrynn", 0.06, 1000)
host(g, thrall)
g.step(1)
for _, c in ipairs({jaina, vol, sylvanas, anduin}) do
    assert(c.heard[thrall.name] and c.heard[thrall.name].room == "AB12", c.name .. " heard the room")
    join(g, c, thrall.name)
end
local early = g.view(jaina)
assert(not early.admitted and not early.canReady and early.phase == "lobby" and early.role == "member")
g.step(2)
local all = "Anduin Wrynn,Jaina Proudmoore,Sylvanas Windrunner,Thrall Hellscream,Vol'jin Darkspear"
for _, c in ipairs(g.clients) do
    local view = g.view(c)
    assert(view.count == 5 and names(view) == all, c.name .. " sees " .. names(view))
    assert(view.admitted and view.canReady and view.hostName == thrall.name and view.track.id == "mirage_raceway")
    assert(view.racers[1].host and view.racers[1].name == thrall.name and view.readyCount == 0)
    assert((view.role == "host") == (c == thrall) and view.canSetTrack == (c == thrall) and not view.canStart)
end

-- Ready is each racer's own word, shown by the host; the host starts once it
-- is ready itself, for whoever is ready.
assert(select(2, Room.start(thrall.room, thrall.now(), 5)) == "not_ready")
assert(select(2, Room.start(jaina.room, jaina.now(), 5)) == "host_only")
assert(Room.setReady(thrall.room, thrall.now(), true) and Room.setReady(jaina.room, jaina.now(), true)
    and Room.setReady(vol.room, vol.now(), true))
assert(select(2, Room.setKart(jaina.room, jaina.now(), "steam_tank")) == "phase", "a ready racer keeps its kart")
assert(Room.setKart(anduin.room, anduin.now(), "meat_wagon"))
g.step(1.5)
for _, c in ipairs(g.clients) do
    local view = g.view(c)
    assert(view.readyCount == 3 and names(view, "ready") == "Jaina Proudmoore,Thrall Hellscream,Vol'jin Darkspear",
        c.name .. " sees ready " .. names(view, "ready"))
    for _, racer in ipairs(view.racers) do
        if racer.name == anduin.name then assert(racer.kartId == "meat_wagon") end
    end
end
assert(g.view(thrall).canStart)

-- The host changes the course: everyone is unready again, on every client.
assert(select(2, Room.setTrack(jaina.room, jaina.now(), stormwind)) == "host_only")
assert(Room.setTrack(thrall.room, thrall.now(), stormwind))
g.step(1.5)
for _, c in ipairs(g.clients) do
    local view = g.view(c)
    assert(view.track.id == "stormwind_city" and view.track.version == 3 and view.readyCount == 0 and not view.me.ready,
        c.name .. " follows the course")
end
for _, c in ipairs({thrall, jaina, vol}) do assert(Room.setReady(c.room, c.now(), true)) end
g.step(1.5)

-- Start: the three ready racers get the same grid and nearly the same GO on
-- their own clocks; the other two watch.
assert(Room.start(thrall.room, thrall.now(), 123456))
local startedAt = g.time
g.step(2.5)
local grid
for _, c in ipairs({thrall, jaina, vol}) do
    local view = g.view(c)
    assert(view.phase == "countdown" and #view.grid == 3 and view.slot and view.grid[view.slot].me, c.name .. " is on the grid")
    local order = {}
    for slot, entry in ipairs(view.grid) do order[slot] = entry.hash .. entry.kartId end
    grid = grid or table.concat(order, " ")
    assert(grid == table.concat(order, " "), "one grid for all")
    local go = view.goAt - c.offset -- on the group's clock
    -- The error left is the least jitter of the three starts (0 to 30 ms
    -- here) and the frame a message is read in (a 60th of a second).
    assert(math.abs(go - (startedAt + Room.COUNTDOWN)) < 0.047, ("%s goes %.3fs off"):format(c.name, go - startedAt - Room.COUNTDOWN))
    assert(view.startsIn > 1 and view.startsIn < 1.6 and view.seed == 123456 % (P.MAX_SEED + 1))
end
for _, c in ipairs({sylvanas, anduin}) do
    local view = g.view(c)
    assert(view.phase == "lobby" and view.watching and not view.canReady and not view.grid, c.name .. " watches")
    assert(select(2, Room.setReady(c.room, c.now(), true)) == "phase")
end
g.step(Room.COUNTDOWN - 2.5)
for _, c in ipairs({thrall, jaina, vol}) do assert(Room.begun(c.room, c.now())) end
assert(select(2, Room.begun(sylvanas.room, sylvanas.now())) == "phase")
g.step(6)
for _, c in ipairs(g.clients) do
    local view = g.view(c)
    assert(names(view, "racing") == "Jaina Proudmoore,Thrall Hellscream,Vol'jin Darkspear" and view.readyCount == 0,
        c.name .. " sees who races: " .. names(view, "racing"))
end

-- Results are each racer's own report. Jaina finishes, Vol'jin stops, the
-- host finishes last; every racing client ends with the same rows.
for _, c in ipairs({thrall, jaina, vol}) do Room.heard(c.room, c.now(), g.view(c).grid[1].hash) end
assert(Room.ended(jaina.room, jaina.now(), {status="finished", ticks=7200, completedLaps=3, passed=0}))
assert(select(2, Room.ended(jaina.room, jaina.now(), {status="finished", ticks=1})) == "phase", "a run ends once")
g.step(1)
assert(Room.ended(vol.room, vol.now(), {status="stopped", ticks=5000, completedLaps=1, passed=2}))
assert(not g.view(thrall).canNext, "the host is still racing")
for _, c in ipairs({thrall, jaina, vol}) do
    for _, other in ipairs({thrall, jaina, vol}) do Room.heard(c.room, c.now(), P.hash(P.nameKey(other.name))) end
end
g.step(4)
assert(Room.ended(thrall.room, thrall.now(), {status="finished", ticks=7411, completedLaps=3, passed=0}))
g.step(4)
for _, c in ipairs({thrall, jaina, vol}) do
    local view = g.view(c)
    local rows = view.results.rows
    assert(view.phase == "results" and view.results.complete and not view.results.verified and #rows == 3, c.name)
    assert(rows[1].name == jaina.name and rows[1].rank == 1 and rows[1].totalTicks == 7200 and rows[1].status == "finished")
    assert(rows[2].name == thrall.name and rows[2].rank == 2 and rows[2].totalTicks == 7411)
    assert(rows[3].name == vol.name and rows[3].status == "stopped" and rows[3].rank == nil and rows[3].totalTicks == nil)
    for _, row in ipairs(rows) do assert(row.localPlayer == (row.name == c.name)) end
end
assert(g.view(thrall).canNext and not g.view(jaina).canNext)

-- The host moves on: a new round in the lobby, on another course, nobody
-- ready; the two who watched can now ready with the rest.
assert(select(2, Room.nextRound(jaina.room, jaina.now())) == "host_only")
assert(Room.nextRound(thrall.room, thrall.now(), mirage))
g.step(1.5)
for _, c in ipairs(g.clients) do
    local view = g.view(c)
    assert(view.phase == "lobby" and view.round == 1 and view.track.id == "mirage_raceway" and view.readyCount == 0
        and not view.watching and view.canReady and not view.grid and view.count == 5, c.name .. " is back in the lobby")
    assert(Room.setReady(c.room, c.now(), true))
end
g.step(1.5)
assert(g.view(thrall).readyCount == 5)

-- Equal reported ticks share a rank.
assert(Room.start(thrall.room, thrall.now(), 9))
g.step(Room.COUNTDOWN)
for _, c in ipairs(g.clients) do assert(g.view(c).phase == "countdown" and #g.view(c).grid == 5); Room.begun(c.room, c.now()) end
for index, c in ipairs(g.clients) do
    assert(Room.ended(c.room, c.now(), {status="finished", ticks=index <= 2 and 6000 or 6000 + index, completedLaps=3, passed=0}))
end
g.step(4)
do
    local rows = g.view(anduin).results.rows
    assert(rows[1].rank == 1 and rows[2].rank == 1 and rows[1].tie and rows[2].tie and rows[3].rank == 3 and not rows[3].tie
        and rows[5].rank == 5 and g.view(anduin).results.complete)
end

-- A member leaves in the lobby and is gone from every list; a silent one is
-- dropped after MEMBER_TIMEOUT; a dropped member that speaks again is back.
assert(Room.nextRound(thrall.room, thrall.now()))
g.step(1)
assert(Room.leave(anduin.room, anduin.now()))
g.step(1)
assert(g.view(anduin).phase == "closed" and g.view(anduin).reason == "left" and Room.next(anduin.room, anduin.now()) == nil)
anduin.room = nil
sylvanas.muted = true
g.step(Room.MEMBER_TIMEOUT + 3)
for _, c in ipairs({thrall, jaina, vol}) do
    assert(g.view(c).count == 3 and names(g.view(c)) == "Jaina Proudmoore,Thrall Hellscream,Vol'jin Darkspear", c.name)
end
assert(not g.view(sylvanas).admitted, "she sees she was dropped")
sylvanas.muted = false
g.step(2)
assert(g.view(sylvanas).admitted and g.view(thrall).count == 4)

-- A racer leaving, or lost, does not end the race for the others.
for _, c in ipairs({thrall, jaina, vol, sylvanas}) do assert(Room.setReady(c.room, c.now(), true)) end
g.step(1.5)
assert(Room.start(thrall.room, thrall.now(), 77))
g.step(Room.COUNTDOWN)
for _, c in ipairs({thrall, jaina, vol, sylvanas}) do assert(Room.begun(c.room, c.now())) end
g.step(1)
assert(Room.leave(vol.room, vol.now()))           -- leaves mid-race
sylvanas.gone = true                              -- disconnects
for step = 1, 12 do
    for _, c in ipairs({thrall, jaina}) do
        Room.heard(c.room, c.now(), P.hash(P.nameKey(c == thrall and jaina.name or thrall.name)))
    end
    g.step(1)
end
for _, c in ipairs({thrall, jaina}) do
    local view = g.view(c)
    assert(view.phase == "racing", c.name .. " still races")
    local status = {}
    for _, row in ipairs(view.results.rows) do status[row.name] = row.status end
    assert(status[vol.name] == "stopped" and status[sylvanas.name] == "lost" and status[thrall.name] == "pending"
        and status[jaina.name] == "pending", c.name .. " sees who is out")
end
-- The host leaves mid-race too: the last racer finishes its own race.
assert(Room.leave(thrall.room, thrall.now()))
g.step(2)
assert(g.view(thrall).phase == "closed")
thrall.room = nil
local alone = g.view(jaina)
assert(alone.phase == "racing" and alone.hostGone, "the race goes on without its host")
assert(Room.ended(jaina.room, jaina.now(), {status="finished", ticks=9000, completedLaps=3, passed=0}))
alone = g.view(jaina)
assert(alone.phase == "results" and alone.results.complete and alone.results.rows[1].name == jaina.name
    and alone.results.rows[1].rank == 1 and not alone.canNext)

-- The host closing a lobby closes it for everyone; a host that falls silent
-- is given up after HOST_TIMEOUT.
do
    local g2 = group()
    local a, b, c = g2.add("Host One", 0.05), g2.add("Guest Two", 0.05), g2.add("Guest Three", 0.05)
    host(g2, a); g2.step(1); join(g2, b, a.name); join(g2, c, a.name); g2.step(2)
    assert(g2.view(a).count == 3)
    assert(Room.leave(a.room, a.now()))
    g2.step(1)
    assert(g2.view(b).phase == "closed" and g2.view(b).reason == "host_left" and g2.view(c).reason == "host_left")
    local g3 = group()
    local h, m = g3.add("Host One", 0.05), g3.add("Guest Two", 0.05)
    host(g3, h); g3.step(1); join(g3, m, h.name); g3.step(2)
    h.gone = true
    g3.step(Room.HOST_TIMEOUT + 1)
    assert(g3.view(m).phase == "closed" and g3.view(m).reason == "host_timeout")
end

-- A full room: the ninth racer is never listed and gives up.
do
    local g4 = group()
    local h = g4.add("Host Zero", 0.05)
    local guests = {}
    for index = 1, 8 do guests[index] = g4.add("Guest Number" .. index, 0.05) end
    host(g4, h); g4.step(1)
    for index = 1, 8 do
        join(g4, guests[index], h.name)
        g4.step(0.5)
    end
    g4.step(3)
    assert(g4.view(h).count == 8)
    for index = 1, 7 do assert(g4.view(guests[index]).admitted) end
    assert(not g4.view(guests[8]).admitted)
    g4.step(Room.ADMIT_TIMEOUT)
    assert(g4.view(guests[8]).phase == "closed" and g4.view(guests[8]).reason == "not_admitted")
    -- All eight ready and started: the start and the notices fit their sizes.
    for _, c in ipairs(g4.clients) do if c.room and g4.view(c).phase == "lobby" then Room.setReady(c.room, c.now(), true) end end
    g4.step(2)
    assert(Room.start(h.room, h.now(), 1))
    g4.step(2)
    assert(#g4.view(guests[7]).grid == 8 and g4.view(guests[7]).phase == "countdown")
end

-- Only the room's host starts or describes it; other rooms, own echoes and
-- claims from outside the race change nothing.
do
    local g5 = group()
    local h, m, x = g5.add("Host One", 0.05), g5.add("Guest Two", 0.05), g5.add("Mallory Three", 0.05)
    host(g5, h); g5.step(1); join(g5, m, h.name); join(g5, x, h.name); g5.step(2)
    Room.setReady(m.room, m.now(), true); g5.step(1.5)
    local view = g5.view(m)
    local forged = {kind="S", room="AB12", round=0, trackId="mirage_raceway", trackVersion=1, physicsVersion=12, laps=3,
        seed=1, leadMS=1000, grid={{hash=view.me.hash, kartId="gyrocopter"}}}
    assert(select(2, Room.receive(m.room, m.now(), x.name, forged)) == "not_host")
    local notice = assert(P.decode(assert(P.encode(assert(m.heard[h.name])))))
    notice.racers = {notice.racers[1]}
    assert(select(2, Room.receive(m.room, m.now(), x.name, notice)) == "not_host")
    assert(g5.view(m).phase == "lobby" and g5.view(m).count == 3, "nothing changed")
    assert(select(2, Room.receive(m.room, m.now(), m.name, forged)) == "own")
    forged.room = "ZZ99"
    assert(select(2, Room.receive(m.room, m.now(), h.name, forged)) == "other_room")
    assert(select(2, Room.receive(m.room, m.now(), "bad|name", forged)) == "invalid")
    -- A result from someone not in the race, or before any race, is not kept.
    assert(Room.receive(h.room, h.now(), x.name, {kind="M", room="AB12", round=0, hash="ZZZZ", kartId="basic", ready=false,
        result={status="finished", ticks=1, completedLaps=3, passed=0}}))
    assert(g5.view(h).results == nil)
    -- A clock that runs backwards closes the room rather than misorder it.
    assert(Room.receive(m.room, m.now() - 50, h.name, notice) == false and g5.view(m).phase == "closed"
        and g5.view(m).reason == "clock")
end

-- Notices repeat everything, so a channel that loses a fifth of them still
-- gets everyone into the lobby, ready and through a start.
do
    local g6 = group({loss=0.2, jitter=0.08, seed=4242})
    local h = g6.add("Host Zero", 0.08)
    host(g6, h); g6.step(6)
    local guests = {}
    for index = 1, 5 do
        guests[index] = g6.add("Guest Number" .. index, 0.04 + index * 0.03, index * 11)
        g6.step(6)
        join(g6, guests[index], h.name)
    end
    g6.step(12)
    assert(g6.view(h).count == 6, "all six listed despite loss: " .. g6.view(h).count)
    for _, c in ipairs(g6.clients) do Room.setReady(c.room, c.now(), true) end
    g6.step(12)
    assert(g6.view(h).readyCount == 6 and g6.lost > 20, "lost " .. g6.lost .. " of " .. g6.sent)
    assert(Room.start(h.room, h.now(), 31337))
    local startedAt = g6.time
    g6.step(Room.COUNTDOWN - 0.5)
    local started = 0
    for _, c in ipairs(g6.clients) do
        local view = g6.view(c)
        if view.phase == "countdown" then
            started = started + 1
            assert(math.abs(view.goAt - c.offset - startedAt - Room.COUNTDOWN) < 0.1, c.name .. " go error")
        end
    end
    -- Each of the three starts reaches a racer with probability 0.8.
    assert(started >= 5, started .. " of 6 heard a start")
end

-- A sender that cannot send for a while (its allowance is spent) catches up:
-- nothing was queued, the next notice says it all.
do
    local g7 = group()
    local h, m = g7.add("Host One", 0.05), g7.add("Guest Two", 0.05)
    host(g7, h); g7.step(1); join(g7, m, h.name); g7.step(2)
    m.muted = true
    Room.setReady(m.room, m.now(), true); Room.setReady(m.room, m.now(), false); Room.setReady(m.room, m.now(), true)
    g7.step(5)
    assert(g7.view(h).readyCount == 0)
    m.muted = false
    local before = g7.sent
    g7.step(1)
    assert(g7.view(h).readyCount == 1 and g7.sent - before <= 3, "one notice caught up")
    -- Quiet rooms stay quiet: a lobby of two sends well under one message a second each.
    before = g7.sent
    g7.step(60)
    assert(g7.sent - before <= 60 / Room.HOST_BEACON + 60 / Room.MEMBER_BEACON + 2, "messages a minute: " .. g7.sent - before)
end

print("Room: lobby of five and eight, ready, course change, shared grid and GO, bystanders, results, "
    .. "ties, next round, leaving, lost racers and hosts, full room, forged notices, loss, silence")
