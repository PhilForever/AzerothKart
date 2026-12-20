-- Party races in the client: Room, PartyRace and Telemetry over the group's
-- addon channel (PARTY, or RAID in a raid). The only file of the party race
-- that touches the WoW API.
--
-- Sends are logged addon messages to the group, each spent from this
-- module's own allowance first (Throttle.lua), so the client's per-prefix
-- throttle is not reached; a refusal is learned from and never retried in a
-- loop. Every message received is untrusted: plain values only, the group's
-- channel only, the sender as the client names it, then the codecs' checks.
--
-- While this client is in a room it holds Core's network lease (the legacy
-- two-player session, the probes and the score exchange stand back); it has
-- its own frame for events and updates. Outside a room it only listens for
-- rooms announced in the group.
local _, AK = ...
local Group = {ANNOUNCE_SECONDS=9, MAX_LOG=160, MAX_EVENTS_PER_SECOND=80, ABANDON_SECONDS=1.5,
    DEFAULT_LATENCY=0.08, RTT_SAMPLES=8}
AK.GroupRace = Group
local Room, Protocol, Party, Telemetry, Throttle = AK.Room, AK.RoomProtocol, AK.PartyRace, AK.Telemetry, AK.Throttle
local core, frame, enabled
local room, run, throttle, me
local heard = {}                 -- rooms announced in the group, by host key
local reportPrefix = {}          -- telemetry prefixes as a set
local pending = {}               -- prefix -> {payload=, at=} of this client's last send (for its echo)
local rtt = {}                   -- recent echo round trips, seconds
local stats = {sent=0, accepted=0, throttled=0, refused=0, errors=0, received=0, malformed=0, flood=0,
    echoes=0, results={}}
local events = {second=0, count=0}
local scorePeers = {}            -- racers already introduced to the score exchange, by key
local hinted, hintedCount = {}, 0 -- rooms already mentioned in the chat frame, by code
local adopt
local cache = {at=-1}
local lastClosed, lastError
local sendNames = {[0]="Success", "InvalidPrefix", "InvalidMessage", "AddonMessageThrottle", "InvalidChatType",
    "NotInGroup", "TargetRequired", "InvalidChannel", "ChannelThrottle", "GeneralError", "NotInGuild",
    "AddOnMessageLockdown", "TargetOffline"}

local function plain(value)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if not ok or secret then return false end
    end
    return true
end

local function read(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok and plain(value) then return value end
end

local function clock()
    local now = read(GetTimePreciseSec)
    if type(now) ~= "number" then now = read(GetTime) end
    if type(now) == "number" and now == now and now >= 0 and now < math.huge then return now end
end

-- A bounded log of what happened, kept in the saved variables so a test's
-- outcome can be read from the file afterwards. A handful of lines a race.
local function log(text)
    local now = clock() or 0
    local line = ("%.2f %s"):format(now, text)
    local db = type(AzerothKartDB) == "table" and AzerothKartDB or nil
    if db then
        if type(db.groupLog) ~= "table" then db.groupLog = {} end
        local list = db.groupLog
        list[#list + 1] = line
        while #list > Group.MAX_LOG do table.remove(list, 1) end
    end
    Group.lastLog = line
end

local function fullName(unit)
    local name
    if type(NameUtil) == "table" then name = read(NameUtil.GetUnmodifiedUnitFullName, unit) end
    if type(name) ~= "string" or name == "" then name = read(UnitName, unit) end
    if type(name) == "string" and Protocol.nameKey(name) then return name end
end

-- The group's addon channel, nil outside a group: asked every frame, so no
-- table is made.
local function route()
    local size = read(GetNumGroupMembers)
    if type(size) ~= "number" or size < 2 then return nil end
    return read(IsInRaid) == true and "RAID" or "PARTY", size
end

-- The group as the client reports it: nil outside one.
local function group()
    local channel, size = route()
    if not channel then return nil end
    return {raid=channel == "RAID", size=size, route=channel}
end

local function capable()
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.SendAddonMessageLogged) ~= "function"
        or type(C_ChatInfo.RegisterAddonMessagePrefix) ~= "function" then return false, "capabilities" end
    if type(Room) ~= "table" or type(Protocol) ~= "table" or type(Party) ~= "table" or type(Telemetry) ~= "table"
        or type(Throttle) ~= "table" or type(AK.Ghost) ~= "table" then return false, "capabilities" end
    return true
end

local function modules()
    return {Physics=AK.Physics, Race=AK.Race, Checkpoints=AK.Checkpoints, Laps=AK.Laps, Telemetry=Telemetry,
        Ghost=AK.Ghost, RoomProtocol=Protocol}
end

-- The course as a room describes it, from this client's own data. nil when
-- this build cannot run it.
local function course(trackId)
    local Courses = AK.Courses
    if type(Courses) ~= "table" or not Courses.multiplayer(trackId) or not Protocol.knowsTrack(trackId) then return nil end
    local ok, track = pcall(Courses.build, trackId, AK.Track and AK.Track.crossesGate)
    if not ok or type(track) ~= "table" then return nil end
    local version = AK.Physics.versionForTrack and AK.Physics.versionForTrack(track) or AK.Physics.VERSION
    return {id=trackId, version=track.version or 1, physics=version, laps=track.laps or 3}, track
end

local function sameCourse(a, b)
    return a and b and a.id == b.id and a.version == b.version and a.physics == b.physics and a.laps == b.laps
end

local function latency()
    local best
    for _, sample in ipairs(rtt) do
        if not best or sample < best then best = sample end
    end
    return best and best / 2 or Group.DEFAULT_LATENCY
end

local function release()
    if core and core.akNetworkOwner == Group then core.akNetworkOwner = nil end
end

local function dropRun(reason)
    if not run then return end
    if Party.view(run.token).phase == "running" then Party.stop(run.token, reason or "Stopped") end
    run = nil
end

local function closeRoom(reason)
    if room then
        local view = Room.view(room)
        lastClosed = {reason=reason or (view and view.reason) or "closed", at=clock() or 0,
            results=view and view.results, trackId=view and view.track.id}
        log("room closed: " .. tostring(lastClosed.reason))
    end
    dropRun("Stopped")
    room, cache.at = nil, -1
    release()
end

-- One logged addon message to the group. Returns "accepted", "throttled",
-- "refused" (with the client's code) or "error".
local function send(prefix, payload, now)
    local channel = route()
    if not channel then return "refused", "NotInGroup" end
    if not throttle or not Throttle.take(throttle, prefix, now, #payload) then return "held" end
    stats.sent = stats.sent + 1
    if core then core.akNetworkSending = Group end
    local ok, result = pcall(C_ChatInfo.SendAddonMessageLogged, prefix, payload, channel)
    if core and core.akNetworkSending == Group then core.akNetworkSending = nil end
    if not ok or not plain(result) then stats.errors = stats.errors + 1; lastError = "send_error"; return "error" end
    -- Older clients answer true/false; this one answers a result code.
    local code = result == true and 0 or (type(result) == "number" and result or (result == nil and 0 or 9))
    stats.results[code] = (stats.results[code] or 0) + 1
    if code == 0 then
        stats.accepted = stats.accepted + 1
        pending[prefix] = pending[prefix] or {}
        pending[prefix].payload, pending[prefix].at = payload, now
        return "accepted"
    end
    local name = sendNames[code] or tostring(code)
    if name == "AddonMessageThrottle" or name == "ChannelThrottle" then
        stats.throttled = stats.throttled + 1
        Throttle.refused(throttle, prefix, now)
        if stats.throttled <= 5 or stats.throttled % 50 == 0 then
            log(("throttled on %s (#%d); slowing to %.2f a second"):format(prefix, stats.throttled,
                Throttle.view(throttle).perSecond))
        end
        return "throttled", name
    end
    stats.refused = stats.refused + 1
    lastError = "send_" .. name
    if stats.refused <= 5 then log("send refused: " .. name) end
    return "refused", name
end

function Group.Init(coreFrame)
    core = coreFrame
    return true
end

function Group.IsActive() return room ~= nil end

-- Listening for rooms in the group: registered once, at load.
function Group.Enable()
    if enabled then return true end
    local ok, reason = capable()
    if not ok then lastError = reason; return false, reason end
    if type(CreateFrame) ~= "function" then lastError = "capabilities"; return false, "capabilities" end
    local now = clock()
    if not now then lastError = "clock"; return false, "clock" end
    local prefixes = {Protocol.PREFIX}
    for _, prefix in ipairs(Telemetry.PREFIXES) do
        prefixes[#prefixes + 1] = prefix
        reportPrefix[prefix] = true
    end
    for _, prefix in ipairs(prefixes) do
        local fine, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
        -- true (older clients), Success 0 or DuplicatePrefix 1 are all fine.
        if not fine or not plain(result) or (result ~= true and result ~= nil and result ~= 0 and result ~= 1) then
            lastError = "prefix_registration"
            return false, "prefix_registration"
        end
    end
    throttle = Throttle.new(prefixes, now)
    if not throttle then lastError = "throttle"; return false, "throttle" end
    frame = CreateFrame("Frame")
    for _, event in ipairs({"CHAT_MSG_ADDON_LOGGED", "GROUP_ROSTER_UPDATE", "PLAYER_LEAVING_WORLD", "PLAYER_LOGOUT"}) do
        pcall(frame.RegisterEvent, frame, event)
    end
    frame:SetScript("OnEvent", function(_, event, ...)
        if event == "CHAT_MSG_ADDON_LOGGED" then Group.Message(...) else Group.HandleEvent(event) end
    end)
    frame:SetScript("OnUpdate", function() Group.Update() end)
    enabled = true
    return true
end

local function identity()
    if me then return me end
    local name = fullName("player")
    local key = name and Protocol.nameKey(name)
    if not key then return nil end
    me = {name=name, key=key, hash=Protocol.hash(key)}
    return me
end

local function nameGroup()
    local info = group()
    if not info or not room then return end
    if info.raid then
        for index = 1, math.min(40, info.size) do
            local name = fullName("raid" .. index)
            if name then Room.name(room, name) end
        end
    else
        for index = 1, math.min(4, info.size - 1) do
            local name = fullName("party" .. index)
            if name then Room.name(room, name) end
        end
    end
end

local function ready(now)
    local ok, reason = capable()
    if not ok then return nil, reason end
    if not enabled then
        ok, reason = Group.Enable()
        if not ok then return nil, reason end
    end
    if not now then return nil, "clock" end
    if not identity() then return nil, "identity" end
    if not group() then return nil, "not_in_group" end
    return true
end

local function lease()
    if not core then return true end
    if core.akNetworkOwner and core.akNetworkOwner ~= Group then return false end
    if core.akNetworkSending and core.akNetworkSending ~= Group then return false end
    core.akNetworkOwner = Group
    return true
end

-- Open a room for the group on a course, as its host.
function Group.Host(trackId, kartId)
    local now = clock()
    local ok, reason = ready(now)
    if not ok then return false, reason end
    if room then return false, "busy" end
    local offer = course(trackId)
    if not offer then return false, "track" end
    if not lease() then return false, "busy" end
    -- A fresh label for the room: nothing secret, only told apart from others.
    local code = Protocol.hash(me.key .. ("%.3f"):format(now))
    local token, why = Room.open({name=me.name, kartId=kartId or "basic", now=now, code=code, track=offer,
        modules=modules()})
    if not token then release(); return false, why end
    room, lastClosed, lastError, cache.at = token, nil, nil, -1
    Room.setLatency(room, latency())
    nameGroup()
    log(("hosting %s on %s (%s of %d)"):format(code, trackId, group().route, group().size))
    return true
end

-- Join the room `hostName` announced.
function Group.Join(hostName, kartId)
    local now = clock()
    local ok, reason = ready(now)
    if not ok then return false, reason end
    if room then return false, "busy" end
    local key = Protocol.nameKey(hostName)
    local announced = key and heard[key]
    if not announced or now - announced.at > Group.ANNOUNCE_SECONDS then return false, "no_room" end
    if not lease() then return false, "busy" end
    local token, why = Room.join({name=me.name, kartId=kartId or "basic", now=now, hostName=announced.name,
        announce=announced.message, modules=modules()})
    if not token then release(); return false, why end
    room, lastClosed, lastError, cache.at = token, nil, nil, -1
    Room.setLatency(room, latency())
    nameGroup()
    log(("joining %s of %s"):format(announced.message.room, announced.name))
    return true
end

function Group.SetKart(kartId)
    if not room then return false, "inactive" end
    cache.at = -1
    return Room.setKart(room, clock() or 0, kartId)
end

function Group.SetTrack(trackId)
    if not room then return false, "inactive" end
    local offer = course(trackId)
    if not offer then return false, "track" end
    cache.at = -1
    return Room.setTrack(room, clock() or 0, offer)
end

-- Ready means: this client has the room's course loaded and will take the
-- keyboard at GO. The caller (UI) has done both before saying so.
function Group.Ready(value)
    if not room then return false, "inactive" end
    local now = clock()
    if not now then return false, "clock" end
    if value == true then
        local view = Room.view(room, now)
        if not sameCourse(course(view.track.id), view.track) then return false, "incompatible" end
    end
    cache.at = -1
    return Room.setReady(room, now, value)
end

function Group.Start()
    if not room then return false, "inactive" end
    local now = clock()
    if not now then return false, "clock" end
    Room.setLatency(room, latency())
    cache.at = -1
    local ok, reason = Room.start(room, now, math.floor(now * 1000) % 1679616)
    if ok then log(("start: %d racers, latency %.0f ms"):format(#Room.view(room, now).grid, latency() * 1000)) end
    return ok, reason
end

function Group.NextRound(trackId)
    if not room then return false, "inactive" end
    local offer
    if trackId ~= nil then
        offer = course(trackId)
        if not offer then return false, "track" end
    end
    cache.at = -1
    local ok, reason = Room.nextRound(room, clock() or 0, offer)
    if ok then dropRun("Stopped") end
    return ok, reason
end

-- Leave the room (the host: close it). The race, if any, ends for this client.
function Group.LeaveRoom(reason)
    if not room then return false, "inactive" end
    local now = clock() or 0
    if run and Party.view(run.token).phase == "running" then
        Party.stop(run.token, "Stopped", reason == "combat")
    end
    cache.at = -1
    return Room.leave(room, now, reason)
end

-- End this client's run but stay in the room (Stop, Escape, combat).
function Group.StopRun(reason)
    if not room then return false, "inactive" end
    local now = clock() or 0
    local view = Room.view(room, now)
    cache.at = -1
    if run then
        if Party.view(run.token).phase ~= "running" then return false, "ended" end
        Party.stop(run.token, reason == "combat" and "Game interrupted by combat" or "Stopped", reason == "combat")
        Room.ended(room, now, Party.result(run.token))
        log("run stopped: " .. tostring(reason or "stopped"))
        return true
    end
    if view.phase == "countdown" then
        -- Before GO: out of this race, still in the room.
        Room.ended(room, now, {status=reason == "combat" and "interrupted" or "stopped", ticks=0})
        return true
    end
    return false, "phase"
end

local function begin(now, view)
    local offer, track = course(view.track.id)
    if not offer or not sameCourse(offer, view.track) or not view.slot then
        Room.ended(room, now, {status="stopped", ticks=0})
        lastError = "incompatible"
        return
    end
    local grid = {}
    for slot, entry in ipairs(view.grid) do grid[slot] = {hash=entry.hash, kartId=entry.kartId, name=entry.name} end
    local token, why = Party.new({track=track, kartId=view.grid[view.slot].kartId, room=view.code, round=view.round,
        me=view.me.hash, grid=grid, late=math.max(0, now - view.goAt), modules=modules()})
    if not token then
        Room.ended(room, now, {status="stopped", ticks=0})
        lastError = "race_" .. tostring(why)
        log("race could not begin: " .. tostring(why))
        return
    end
    run = {token=token, advancedAt=now, drivenAt=now, session=view.code .. view.round, trackId=view.track.id}
    Room.begun(room, now)
    log(("GO: %d racers on %s, slot %d, %.0f ms late"):format(#grid, view.track.id, view.slot,
        math.max(0, now - view.goAt) * 1000))
end

local function finished(now)
    local result = Party.result(run.token)
    if not result or run.reported then return end
    run.reported = true
    Room.ended(room, now, result)
    local counters = Party.view(run.token).counters
    log(("run %s: %d ticks, %d laps; reports sent %d, received %d, rejected %d; throttled %d; rtt %.0f ms"):format(
        result.status, result.ticks, result.completedLaps, counters.reports, counters.received, counters.rejected,
        stats.throttled, latency() * 2000))
end

local function pumpReports(now)
    if not run or not room then return end
    local allowance = Throttle.total(throttle, now, Telemetry.PREFIXES)
    local message = Party.outgoing(run.token, allowance)
    if not message then return end
    local prefix = Throttle.pick(throttle, Telemetry.PREFIXES, now, Telemetry.BYTES)
    if not prefix then return end
    local payload = Telemetry.encode(message)
    if not payload then return end
    if send(prefix, payload, now) == "accepted" then Party.sent(run.token) end
end

-- The UI's frame step while this client's kart races: `input` holds the keys.
-- Returns the live view (PartyRace.view), or nil and why.
function Group.AdvanceLive(input)
    if not run or not room then return nil, "inactive" end
    local now = clock()
    if not now then return nil, "clock" end
    local elapsed = math.max(0, now - run.advancedAt)
    run.advancedAt, run.drivenAt = now, now
    local steps, why = Party.advance(run.token, elapsed, input)
    if not steps then return nil, why end
    pumpReports(now)
    local live = Party.view(run.token)
    live.session = run.session
    if live.phase ~= "running" then finished(now); cache.at = -1 end
    return live
end

-- Every frame, in or out of the window.
function Group.Update()
    if not enabled then return end
    local now = clock()
    if not now then return end
    for key, announced in pairs(heard) do
        if now - announced.at > Group.ANNOUNCE_SECONDS then heard[key] = nil end
    end
    if not room then return end
    Room.tick(room, now)
    local phase, goAt, reason = Room.status(room)
    if phase == "closed" then closeRoom(reason); return end
    if not route() then
        -- No group, no channel: nothing more can be said.
        closeRoom("not_in_group")
        return
    end
    if phase == "countdown" and not run and goAt and now >= goAt then
        begin(now, Room.view(room, now))
        cache.at = -1
    end
    if run then
        local running = Party.view(run.token).phase == "running"
        if running and now - run.drivenAt > Group.ABANDON_SECONDS then
            -- Nobody is driving (the window closed): end the run cleanly.
            Party.stop(run.token, "Stopped")
            running = false
            log("run abandoned: no driver")
        end
        if not running then
            -- This client's race is over; keep the others moving and say so.
            Party.advance(run.token, math.max(0, now - run.advancedAt), nil)
            run.advancedAt = now
            finished(now)
            pumpReports(now)
        end
    end
    local out = Room.next(room, now)
    if out then
        local payload = Protocol.encode(out)
        if payload then
            local outcome, code = send(Protocol.PREFIX, payload, now)
            if outcome == "accepted" then Room.sent(room, now, out)
            elseif outcome == "refused" and code == "NotInGroup" then closeRoom("not_in_group") end
        end
    end
end

local function echo(prefix, payload, now)
    local sent = pending[prefix]
    if not sent or sent.payload ~= payload then return end
    sent.payload = nil
    stats.echoes = stats.echoes + 1
    local sample = now - sent.at
    if sample >= 0 and sample < 5 then
        rtt[#rtt + 1] = sample
        while #rtt > Group.RTT_SAMPLES do table.remove(rtt, 1) end
        if room then Room.setLatency(room, latency()) end
    end
end

-- The group's channel is what every other client sees: when it names this
-- client differently than the client itself does, its name there is the one
-- that counts. A lobby is entered again under it (a host's members rejoin by
-- their next notice); a race in progress is left as it is.
function adopt(sender, key, now)
    log(("identity: the group names this client %q, the client said %q"):format(sender, me.name))
    me = {name=sender, key=key, hash=Protocol.hash(key)}
    if not room then return end
    local view = Room.view(room, now)
    if not view or view.phase ~= "lobby" then return end
    local token
    if view.role == "host" then
        token = Room.open({name=me.name, kartId=view.me.kartId, now=now, code=view.code, track=view.track,
            modules=modules()})
    else
        local announced = heard[Protocol.nameKey(view.hostName) or ""]
        if announced then
            token = Room.join({name=me.name, kartId=view.me.kartId, now=now, hostName=announced.name,
                announce=announced.message, modules=modules()})
        end
    end
    if token then
        room, cache.at = token, -1
        Room.setLatency(room, latency())
        nameGroup()
        if view.me.ready then Room.setReady(room, now, true) end
    end
end

-- CHAT_MSG_ADDON_LOGGED.
function Group.Message(prefix, payload, channel, sender)
    if not enabled or not plain(prefix) or type(prefix) ~= "string" then return end
    local control = prefix == Protocol.PREFIX
    if not control and not reportPrefix[prefix] then return end
    if not plain(payload) or type(payload) ~= "string" or not plain(channel) or not plain(sender) then return end
    if channel ~= "PARTY" and channel ~= "RAID" then return end
    local now = clock()
    if not now or not identity() then return end
    local second = math.floor(now)
    if events.second ~= second then events.second, events.count = second, 0 end
    events.count = events.count + 1
    if events.count > Group.MAX_EVENTS_PER_SECOND then stats.flood = stats.flood + 1; return end
    local key = Protocol.nameKey(sender)
    if not key then return end
    if key == me.key then echo(prefix, payload, now); return end
    local sent = pending[prefix]
    if sent and sent.payload == payload and now - sent.at < 3 then
        -- This client's own send coming back under another name than the one
        -- the client gives for the player. A report or a host's notice is
        -- unlike anyone else's; a member's notice carries its own hash.
        local mine = not control
        if control then
            local own = Protocol.decode(payload)
            mine = own ~= nil and (own.kind == "H" or own.kind == "S" or (own.kind == "M" and own.hash == me.hash))
        end
        if mine then
            adopt(sender, key, now)
            echo(prefix, payload, now)
            return
        end
    end
    stats.received = stats.received + 1
    if control then
        local message = Protocol.decode(payload)
        if not message then stats.malformed = stats.malformed + 1; return end
        if message.kind == "H" then
            if not room and message.phase == "lobby" and not hinted[message.room] then
                -- One local line, once a room: a friend's room is easy to miss
                -- with the window closed. Nothing is sent.
                if hintedCount >= 64 then hinted, hintedCount = {}, 0 end
                hinted[message.room], hintedCount = true, hintedCount + 1
                local course = AK.Courses and AK.Courses.get(message.trackId)
                if DEFAULT_CHAT_FRAME and type(DEFAULT_CHAT_FRAME.AddMessage) == "function" then
                    pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME,
                        ("|cffffd100Azeroth Kart:|r %s opened a race room on %s. Type /azkart and choose Multiplayer to join.")
                            :format(sender, course and course.name or "a track"))
                end
            end
            heard[key] = {name=sender, at=now, message=message}
        elseif message.kind == "X" and heard[key] and heard[key].message.room == message.room then
            heard[key] = nil
        end
        if room then
            local ok, event = Room.receive(room, now, sender, message)
            if ok then
                cache.at = -1
                -- Racers of one room exchange their solo scores afterwards.
                if not scorePeers[key] then
                    scorePeers[key] = true
                    local sharing = AK.ScoreSharing
                    if type(sharing) == "table" and type(sharing.RememberPeer) == "function" then
                        pcall(sharing.RememberPeer, sender)
                    end
                end
                if event == "abandoned" or event == "round" then
                    dropRun("Stopped")
                    if event == "abandoned" then log("the host moved on; run abandoned") end
                elseif event == "start" then
                    local view = Room.view(room, now)
                    log(("start heard: GO in %.2f s, slot %s of %d, latency %.0f ms"):format(view.startsIn or 0,
                        tostring(view.slot), #view.grid, latency() * 1000))
                end
            end
        end
        return
    end
    if not run or not room then return end
    local message = Telemetry.decode(payload)
    if not message then stats.malformed = stats.malformed + 1; return end
    local hash = Protocol.hash(key)
    local used, result = Party.receive(run.token, hash, message)
    if used then
        Room.heard(room, now, hash)
        if result then Room.result(room, now, hash, result); cache.at = -1 end
    end
end

function Group.HandleEvent(event)
    if event == "GROUP_ROSTER_UPDATE" then
        cache.at = -1
        if room then
            if not group() then closeRoom("not_in_group") else nameGroup() end
        end
    elseif event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT" then
        if room then
            -- One last notice, best effort; then nothing more is sent.
            local now = clock() or 0
            Room.leave(room, now, "world")
            local out = Room.next(room, now)
            local payload = out and Protocol.encode(out)
            if payload then send(Protocol.PREFIX, payload, now) end
            closeRoom("world")
        end
    end
end

-- What the menus and the canvas read. Tables inside are copies or reused
-- frame views; nothing here hands out authority.
function Group.GetView()
    local now = clock() or 0
    local view = cache.view
    if not view or cache.at < 0 or now - cache.at > 0.15 or (room == nil) ~= (view.room == nil) then
        local info = group()
        local ok, reason = capable()
        view = {mode="group", available=ok and identity() ~= nil, unavailable=reason, inGroup=info ~= nil,
            raid=info and info.raid or false, groupSize=info and info.size or 0, liveMode=true,
            rooms={}, phase="idle", transportBusy=room ~= nil, lastError=lastError,
            busy=core ~= nil and core.akNetworkOwner ~= nil and core.akNetworkOwner ~= Group,
            closed=lastClosed, me=me and me.name or nil}
        for _, announced in pairs(heard) do
            if now - announced.at <= Group.ANNOUNCE_SECONDS then
                local m = announced.message
                view.rooms[#view.rooms + 1] = {host=announced.name, code=m.room, trackId=m.trackId, count=#m.racers,
                    phase=m.phase, laps=m.laps, full=#m.racers >= Protocol.MAX_RACERS}
            end
        end
        table.sort(view.rooms, function(a, b) return a.host < b.host end)
        if room then
            local r = Room.view(room, now)
            view.room = r
            view.phase = r.phase == "countdown" and "starting" or (r.phase == "results" and "postrace" or r.phase)
            view.session = r.code .. r.round
            view.role = r.role
            view.offer = {trackId=r.track.id, laps=r.track.laps, trackVersion=r.track.version}
            view.compatible = sameCourse(course(r.track.id), r.track)
            view.localReady = r.me.ready
            view.canSetReady, view.canStart, view.canLeave = r.canReady and view.compatible, r.canStart, r.canLeave
            view.canNext, view.canSetTrack = r.canNext, r.canSetTrack
            view.results = r.results
            if r.grid and (r.phase == "countdown" or r.phase == "racing" or r.phase == "results") then
                local _, track = course(r.track.id)
                local poses = track and Party.grid(track, #r.grid)
                if poses and r.slot then
                    view.grid = {ready=true, staged=r.phase == "countdown", localPose=poses[r.slot], poses=poses,
                        slot=r.slot, racers=r.grid, localKartId=r.grid[r.slot].kartId, goAt=r.goAt}
                end
            end
        end
        cache.view, cache.at = view, now
    end
    local grid = view.grid
    if grid and grid.staged and grid.goAt then
        -- The countdown on this client's own clock, fresh every call.
        local left = grid.goAt - now
        grid.startsIn = left
        grid.cue = left > 3 and "GET READY" or (left > 2 and "3" or (left > 1 and "2" or (left > 0 and "1" or nil)))
    end
    if run then
        view.live = Party.view(run.token)
        view.live.session = run.session
        -- A racer's progress while its result is still awaited.
        if view.results then
            for _, row in ipairs(view.results.rows) do
                if row.status == "pending" then
                    for _, shown in ipairs(view.live.racers) do
                        if shown.hash == row.hash then
                            row.completedLaps, row.passed, row.lost = shown.completedLaps, shown.passed, shown.lost
                        end
                    end
                end
            end
        end
    else view.live = nil end
    return view
end

-- /azkart party: what this client knows, in the chat frame.
function Group.Report(print)
    local function out(text)
        if print then print(text)
        elseif DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("Azeroth Kart party: " .. text) end
    end
    local view = Group.GetView()
    out(("enabled=%s inGroup=%s raid=%s size=%d me=%s phase=%s lastError=%s"):format(tostring(enabled == true),
        tostring(view.inGroup), tostring(view.raid), view.groupSize, tostring(view.me), view.phase, tostring(lastError)))
    out(("sent=%d accepted=%d throttled=%d refused=%d errors=%d received=%d malformed=%d flood=%d echoes=%d rttMS=%s"):format(
        stats.sent, stats.accepted, stats.throttled, stats.refused, stats.errors, stats.received, stats.malformed,
        stats.flood, stats.echoes, #rtt > 0 and ("%.0f"):format(latency() * 2000) or "NA"))
    if throttle then
        local t = Throttle.view(throttle)
        out(("allowance: %.2f a second each prefix, refusals %d"):format(t.perSecond, t.refusals))
    end
    if view.room then
        out(("room %s round %d %s host=%s racers=%d ready=%d"):format(view.room.code, view.room.round, view.room.phase,
            tostring(view.room.hostName), view.room.count, view.room.readyCount))
    end
    for _, announced in ipairs(view.rooms) do
        out(("heard: %s hosts %s on %s (%d racers, %s)"):format(announced.host, announced.code, announced.trackId,
            announced.count, announced.phase))
    end
    if Group.lastLog then out("last: " .. Group.lastLog) end
end

function Group.Stats()
    return {sent=stats.sent, accepted=stats.accepted, throttled=stats.throttled, refused=stats.refused,
        errors=stats.errors, received=stats.received, malformed=stats.malformed, flood=stats.flood,
        echoes=stats.echoes, latency=latency(), samples=#rtt}
end

return Group
