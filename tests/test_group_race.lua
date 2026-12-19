-- Party races end to end: fully loaded addon instances (Core, menus, canvas,
-- GroupRace) over a mocked group channel that delays, echoes and throttles
-- as the client documents (ten messages a prefix at once, one more a
-- second). Real Physics, real keys through the window. Not Forever evidence.
local atan2 = math.atan2 or math.atan -- Lua 5.1 (the client) and 5.4
local originalPrint = print
local names = {"CreateFrame", "UIParent", "InCombatLockdown", "GetCurrentKeyBoardFocus",
    "IsGameWindowFocused", "GetBuildInfo", "GetFramerate", "GetTime", "GetTimePreciseSec", "debugprofilestop",
    "DEFAULT_CHAT_FRAME", "C_AddOns", "SlashCmdList", "SLASH_AZEROTHKART1", "SLASH_AZEROTHKART2", "SLASH_AZEROTHKART3",
    "AzerothKart", "AzerothKartDB", "print", "PlaySound", "SOUNDKIT", "UISpecialFrames",
    "C_ChatInfo", "Enum", "IsInGroup", "IsInRaid", "GetNumGroupMembers", "NameUtil", "UnitName", "issecretvalue"}
local modules = {}
for line in io.lines("addon/AzerothKart/AzerothKart_Camelot.toc") do
    local name = line:match("^%s*([%w_]+)%.lua%s*$")
    if name then modules[#modules + 1] = name end
end
assert(modules[#modules] == "Core")
local other = {}
for line in io.lines("addon/AzerothKart/AzerothKart.toc") do
    local name = line:match("^%s*([%w_]+)%.lua%s*$")
    if name then other[#other + 1] = name end
end
assert(table.concat(other, ",") == table.concat(modules, ","), "both TOCs load the same files in the same order")

local function visible(item)
    while item do
        if rawget(item, "shown") == false then return false end
        item = rawget(item, "parent")
    end
    return true
end

-- The group: who is in it, and its channel. A send reaches the server after
-- the sender's latency and every member (the sender too) after their own.
local function newGroup(raid)
    local g = {now=0, queue={}, members={}, raid=raid == true, refused=0, sent=0, order=0, perPrefix={}}
    function g.send(sender, prefix, payload, channel)
        assert(channel == (g.raid and "RAID" or "PARTY"), "the group's own channel: " .. tostring(channel))
        assert(#prefix <= 16 and #payload <= 255 and not payload:find("[^A-Z0-9]"), "plain logged text")
        -- The client's throttle: ten at once and one more a second, per prefix.
        local bucket = sender.buckets[prefix] or {tokens=10, at=g.now}
        sender.buckets[prefix] = bucket
        bucket.tokens = math.min(10, bucket.tokens + (g.now - bucket.at))
        bucket.at = g.now
        if bucket.tokens < 1 then
            g.refused = g.refused + 1
            return 3
        end
        bucket.tokens = bucket.tokens - 1
        g.sent = g.sent + 1
        g.perPrefix[prefix] = (g.perPrefix[prefix] or 0) + 1
        sender.sentCount = sender.sentCount + 1
        for _, member in ipairs(g.members) do
            if not member.offline then
                g.order = g.order + 1
                g.queue[#g.queue + 1] = {at=g.now + sender.latency + member.latency, to=member, prefix=prefix,
                    payload=payload, channel=channel, sender=sender.channelName or sender.identity, order=g.order}
            end
        end
        return 0
    end
    return g
end

local function client(g, identity, latency, offset)
    local e = {identity=identity, latency=latency or 0.05, offset=offset or 0, now=offset or 0, frames={}, output={},
        objects=0, cues={}, buckets={}, sentCount=0, keys={}}
    local methods = {}
    local function object(parent)
        e.objects = e.objects + 1
        return setmetatable({parent=parent, scripts={}, events={}, shown=true, enabled=true},
            {__index=function(_, key)
                if methods[key] then return methods[key] end
                if key:match("^[A-Z]") then return function() end end
            end})
    end
    function methods:SetScript(name, callback) self.scripts[name] = callback end
    function methods:RegisterEvent(name) self.events[name] = true end
    function methods:UnregisterEvent(name) self.events[name] = nil end
    function methods:IsShown() return self.shown end
    function methods:Show()
        if self.shown then return end
        self.shown = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function methods:Hide()
        if not self.shown then return end
        self.shown = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function methods:SetText(text) self.text = text end
    function methods:GetText() return self.text end
    function methods:Enable() self.enabled = true end
    function methods:Disable() self.enabled = false end
    function methods:IsEnabled() return self.enabled end
    function methods:SetFocus() e.focus = self end
    function methods:ClearFocus() if e.focus == self then e.focus = nil end end
    function methods:SetSize(w, h) self.width, self.height = w, h end
    function methods:SetPoint(...) self.point = {...} end
    function methods:ClearAllPoints() self.point = nil end
    function methods:SetTexture(path) self.path = path; return true end
    function methods:SetTexCoord(...) self.uv = {...} end
    function methods:SetRotation(v) self.rotation = v end
    function methods:SetDrawLayer(layer, sublevel) self.drawLayer, self.sublevel = layer, sublevel or 0 end
    function methods:SetAlpha(v) self.alpha = v end
    function methods:SetChecked(v) self.checked = v end
    function methods:GetChecked() return rawget(self, "checked") end
    function methods:SetFrameLevel(v) self.level = v end
    function methods:GetFrameLevel() return rawget(self, "level") or 1 end
    function methods:GetName() return rawget(self, "name") end
    function methods:EnableKeyboard(v) self.keyboard = v end
    function methods:SetPropagateKeyboardInput(v) self.propagate = v end
    function methods:CreateTexture() return object(self) end
    function methods:CreateFontString() return object(self) end
    local results = {}
    for i, name in ipairs({"Success", "InvalidPrefix", "InvalidMessage", "AddonMessageThrottle",
        "InvalidChatType", "NotInGroup", "TargetRequired", "InvalidChannel", "ChannelThrottle",
        "GeneralError", "NotInGuild", "AddOnMessageLockdown", "TargetOffline"}) do results[name] = i - 1 end
    e.globals = {UIParent={}, SlashCmdList={}, AzerothKartDB={}, UISpecialFrames={},
        Enum={RegisterAddonMessagePrefixResult={Success=0, DuplicatePrefix=1}, SendAddonMessageResult=results},
        InCombatLockdown=function() return e.combat == true end,
        GetCurrentKeyBoardFocus=function() return e.focus end,
        IsGameWindowFocused=function() return true end,
        GetBuildInfo=function() return "mock", "0", "test", 16001 end,
        GetFramerate=function() return 60 end, GetTime=function() return e.now end,
        GetTimePreciseSec=function() return e.now end,
        debugprofilestop=function() return 0 end, PlaySound=function() end, SOUNDKIT={},
        print=function() end,
        DEFAULT_CHAT_FRAME={AddMessage=function(_, text) e.output[#e.output + 1] = text end},
        IsInGroup=function() return not e.solo end, IsInRaid=function() return g.raid end,
        GetNumGroupMembers=function() return e.solo and 0 or #g.members end,
        NameUtil={GetUnmodifiedUnitFullName=function(unit)
            if unit == "player" then return e.identity end
            local index = tonumber(unit:match("%d+"))
            local listed = {}
            for _, member in ipairs(g.members) do
                if g.raid or member ~= e then listed[#listed + 1] = member.identity end
            end
            return listed[index]
        end}}
    e.globals.CreateFrame = function(kind, name, parent)
        local frame = object(parent); frame.kind, frame.name = kind, name
        e.frames[#e.frames + 1] = frame
        return frame
    end
    e.registered = {}
    e.globals.C_ChatInfo = {RegisterAddonMessagePrefix=function(prefix)
        assert(prefix:match("^AZK[A-Z0-9]+$") and #prefix <= 16)
        e.registered[prefix] = true
        return 0
    end, InChatMessagingLockdown=function() return false end,
    SendAddonMessageLogged=function(prefix, payload, channel, target)
        if channel == "WHISPER" then return 0 end -- the score exchange; not this test's subject
        if e.solo then return 5 end
        return g.send(e, prefix, payload, channel)
    end, SendAddonMessage=function() error("unlogged fallback forbidden") end}
    function e:run(fn, ...)
        local previous = {}
        for i, name in ipairs(names) do previous[i] = {name=name, value=_G[name]}; _G[name] = self.globals[name] end
        local ok, a, b = pcall(fn, ...)
        for _, entry in ipairs(previous) do
            self.globals[entry.name] = _G[entry.name]; _G[entry.name] = entry.value
        end
        if not ok then error(a, 0) end
        return a, b
    end
    function e:view() return self:run(self.ns.GroupRace.GetView) end
    function e:click(button)
        assert(button.enabled and visible(button), "the control is shown and enabled: " .. tostring(button.text))
        return self:run(assert(button.scripts.OnClick), button)
    end
    function e:key(key, down)
        if (self.keys[key] == true) == down then return end
        self.keys[key] = down or nil
        local window = self.ns.UI.window
        self:run(window.scripts[down and "OnKeyDown" or "OnKeyUp"], window, key)
    end
    e:run(function()
        local ns = {}; e.ns = ns
        for _, module in ipairs(modules) do
            assert(loadfile("addon/AzerothKart/" .. module .. ".lua"))("AzerothKart", ns)
        end
        for _, frame in ipairs(e.frames) do
            if frame.events.ADDON_LOADED then e.core = frame; break end
        end
        assert(e.core and e.core.scripts.OnEvent)
        e.core.scripts.OnEvent(e.core, "ADDON_LOADED", "AzerothKart")
        local onCue = ns.Menu.OnCue
        ns.Menu.OnCue = function(cue)
            if cue then e.cues[cue] = (e.cues[cue] or 0) + 1 end
            return onCue(cue)
        end
        assert(ns.Menu.partyBridge, "Core gives the menus the party bridge")
        ns.UI.Toggle()
    end)
    g.members[#g.members + 1] = e
    return e
end

-- A plain driver pressing real keys: follows the course's centerline.
local function drive(e)
    local ui = e.ns.UI
    local state, track = ui.state, ui.track
    local d = e.driver
    if not d or d.track ~= track then
        d = {track=track, target=1, countdown=0, seed=#e.identity * 977}
        e.driver = d
    end
    d.countdown = d.countdown - 1
    if d.countdown > 0 then return end
    d.seed = (d.seed * 16807) % 2147483647
    d.countdown = 6 + d.seed % 3
    local path, guard = track.centerline, 0
    local p = path[d.target]
    while (p.x - state.x) ^ 2 + (p.y - state.y) ^ 2 < 90 * 90 and guard < 80 do
        d.target = d.target + 1
        if d.target > #path then
            if track.open then d.target = #path; break end
            d.target = 1
        end
        p, guard = path[d.target], guard + 1
    end
    local delta = (atan2(p.y - state.y, p.x - state.x) - state.heading + math.pi) % (2 * math.pi) - math.pi
    e:key("A", delta > 0.10); e:key("D", delta < -0.10)
    e:key("W", math.abs(delta) < 1.2 or state.speed < 90)
    e:key("S", math.abs(delta) > 1.5 and state.speed > 120)
    if math.abs(delta) > 0.35 and state.speed > 120 then e:key("SPACE", true)
    elseif math.abs(delta) < 0.12 then e:key("SPACE", false) end
end

local function step(g)
    g.now = g.now + 1 / 60
    table.sort(g.queue, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.order < b.order end)
    while g.queue[1] and g.queue[1].at <= g.now do
        local item = table.remove(g.queue, 1)
        local e = item.to
        if not e.offline then
            e.now = g.now + e.offset
            for _, frame in ipairs(e.frames) do
                if frame.events.CHAT_MSG_ADDON_LOGGED and frame.scripts.OnEvent then
                    e:run(frame.scripts.OnEvent, frame, "CHAT_MSG_ADDON_LOGGED", item.prefix, item.payload,
                        item.channel, item.sender)
                end
            end
        end
    end
    for _, e in ipairs(g.members) do
        if not e.offline then
            e.now = g.now + e.offset
            local ui = e.ns.UI
            if ui.active and ui.liveActive and not e.idle then drive(e) end
            e:run(function()
                for _, frame in ipairs(e.frames) do
                    if visible(frame) and frame.scripts.OnUpdate then frame.scripts.OnUpdate(frame, 1 / 60) end
                end
            end)
            if ui.gridStaged then
                assert(not ui.active and ui.state.tick == 0 and (not ui.race or ui.race.totalTicks == 0),
                    "the start line never advances Physics or race time")
                e.staged = (e.staged or 0) + 1
                -- A fresh start line: the keys of the race before were released by the addon.
                if not e.onLine then e.keys, e.driver = {}, nil end
                e.onLine = true
                e:key("W", true) -- held before GO
            else e.onLine = false end
        end
    end
end

local function untilTrue(g, predicate, ticks, what)
    for _ = 1, ticks or 1200 do
        if predicate() then return end
        step(g)
    end
    local detail = {}
    for _, e in ipairs(g.members) do
        local view = e:view()
        local ui = e.ns.UI
        detail[#detail + 1] = ("%s: %s room=%s err=%s menu=%s toast=%s at %.0f,%.0f speed %.0f %s laps %s tick %s"):format(
            e.identity, tostring(view.phase),
            tostring(view.room and view.room.phase), tostring(view.lastError), tostring(e.ns.Menu.screen),
            tostring(e.ns.Menu.messages.party and e.ns.Menu.messages.party.text), ui.state.x, ui.state.y,
            ui.state.speed, tostring(ui.state.surface), tostring(ui.laps and ui.laps.completedLaps), tostring(ui.state.tick))
    end
    error("clients did not reach: " .. tostring(what) .. " | " .. table.concat(detail, " | "))
end

local function shownRacers(e)
    local count, tags = 0, {}
    for _, entry in ipairs(e.ns.UI.racers) do
        if visible(entry.tag) then
            count = count + 1
            tags[#tags + 1] = entry.tag.text
        end
    end
    return count, tags
end

-- ---------------------------------------------------------------------------
-- A party of five.
local g = newGroup(false)
local names5 = {"Thrall Hellscream", "Jaina Proudmoore", "Vol'jin Darkspear", "Sylvanas Windrunner", "Anduin Wrynn"}
local karts5 = {"steam_tank", "gyrocopter", "dwarven_biker", "goblin_drag_car", "gryphon_rider"}
local party = {}
for index, name in ipairs(names5) do
    party[index] = client(g, name, 0.03 + index * 0.02, index * 17)
    party[index]:run(function() assert(party[index].ns.UI.SelectKart(karts5[index])) end)
end
local host = party[1]
for _, e in ipairs(party) do
    for _, prefix in ipairs({"AZKROOM1", "AZKRL1A", "AZKRL1B", "AZKRL1C", "AZKRL1D"}) do
        assert(e.registered[prefix], "listening needs the prefix registered: " .. prefix)
    end
    assert(e.sentCount == 0 and e.core.akNetworkOwner == nil, "loading sends nothing and holds no lease")
    e:click(e.ns.Menu.view.homeButtons[2])
    assert(e.ns.Menu.screen == "party" and e.ns.Menu.view.partyGroup.text == "In a party of 5")
    assert(e.ns.Menu.view.partyHost.enabled and not visible(e.ns.Menu.view.partyJoin[1]) and not e.ns.Menu.view.partyReady.enabled
        and not visible(e.ns.Menu.view.partyReady) and e.ns.Menu.view.partyTitle.text == "No room yet")
end
for _ = 1, 120 do step(g) end
assert(g.sent == 0, "an idle group with the addon open sends nothing")

-- The host opens a room; within a few seconds everyone else can join it with one click.
-- The host chooses the course on the track screen, as in single player; nothing is sent by choosing.
local function chooseTrack(e, id)
    e:click(e.ns.Menu.view.partyTrack)
    assert(e.ns.Menu.screen == "tracks" and e.ns.Menu.view.trackNext.text == "Use This Track", "the party's track chooser")
    local row = e:run(e.ns.Menu.TrackRow, id)
    assert(row, "listed: " .. id)
    e:click(row); e:click(e.ns.Menu.view.trackNext)
    assert(e.ns.Menu.screen == "party", "back on the party screen")
end
assert(host.ns.Menu.view.partyTrack.name.text == "Mirage Raceway")
chooseTrack(host, "stormwind_city")
assert(g.sent == 0 and host.ns.Menu.view.partyTrack.name.text == "Stormwind City Circuit" and not host.ns.UI.groupMode)
host:click(host.ns.Menu.view.partyHost)
assert(host.ns.UI.groupMode and host.core.akNetworkOwner == host.ns.GroupRace and host:view().role == "host")
local courseId = host:view().room.track.id
assert(courseId == "stormwind_city", "the host's chosen course: " .. courseId)
untilTrue(g, function()
    for index = 2, 5 do
        local button = party[index].ns.Menu.view.partyJoin[1]
        if not (visible(button) and button.enabled) then return false end
    end
    return true
end, 300, "every member sees the room")
for index = 2, 5 do
    local e = party[index]
    local hints = 0
    for _, line in ipairs(e.output) do
        if line:find("Thrall Hellscream opened a race room on Stormwind City Circuit", 1, true) then hints = hints + 1 end
    end
    assert(hints == 1, "one local line tells a member about the room: " .. hints)
    -- The room is listed in the room window: whose it is, its course and racers, and a Join button.
    local listed = e.ns.Menu.view.partyRooms[1]
    assert(e.ns.Menu.view.partyTitle.text == "Rooms in your group" and listed.title.text == "Thrall Hellscream's room"
        and listed.detail.text == "Stormwind City  |  1 racer" and e.ns.Menu.view.partyJoin[1].text == "Join",
        tostring(listed.title.text) .. " / " .. tostring(listed.detail.text))
    assert(e.ns.Menu.view.partyJoin[1].parent == e.ns.Menu.view.partyTitle.parent, "the Join button is in the room window")
    e:click(e.ns.Menu.view.partyJoin[1])
    assert(e.ns.UI.groupMode and e.core.akNetworkOwner == e.ns.GroupRace)
end
untilTrue(g, function()
    for _, e in ipairs(party) do
        local view = e:view()
        if not view.room or view.room.count ~= 5 or not view.room.admitted then return false end
        for _, racer in ipairs(view.room.racers) do if not racer.name then return false end end
    end
    return true
end, 600, "all five listed by name on every client")
for index, e in ipairs(party) do
    local rows = e.ns.Menu.view.partyRows
    for step_ = 1, 15 do step(g) end
    assert(rows[1].name.text == "1   Thrall Hellscream", rows[1].name.text)
    local title = e.ns.Menu.view.partyTitle.text
    assert(title == (index == 1 and "Your room  |  Race 1" or "Room of Thrall Hellscream  |  Race 1"), title)
    assert(rows[5].name.text ~= "" and rows[6].name.text == "", "five rows are filled")
    local kartsShown = {}
    for position = 1, 5 do kartsShown[rows[position].kart.text] = true end
    local count = 0
    for _ in pairs(kartsShown) do count = count + 1 end
    assert(count == 5, e.identity .. " sees each racer's own kart")
    assert(not e.ns.Menu.view.partyStart.enabled, "nobody is ready yet")
    assert(e.ns.Menu.view.partyStart.shown ~= false and e.ns.Menu.view.partyLeave.enabled)
    assert((index == 1) == e.ns.Menu.view.partyTrack.enabled, "only the host chooses the course")
    assert(e.ns.Menu.view.partyTrack.name.text == "Stormwind City Circuit"
        and e.ns.Menu.view.partyTrack.tag.text == (index == 1 and "Change Track" or "The host chooses"))
    assert(e.ns.Menu.view.partyKart.enabled and e.ns.Menu.view.partyKart.tag.text == "Change Kart"
        and e.ns.Menu.view.partyKart.name.text == e.ns.Presentation.KART_SPRITES[karts5[index]].name,
        "each racer's own kart, changeable before Ready")
    assert(not visible(e.ns.Menu.view.partyJoin[1]) and e.ns.Menu.view.partyRooms[1].title.text == "")
end

-- A member cannot start; ready loads the room's course on each client.
for index = 2, 4 do
    local e = party[index]
    e:click(e.ns.Menu.view.partyReady)
    assert(e.ns.UI.liveArmed and e.ns.UI.trackId == courseId and not e.ns.UI.active, e.identity .. " is armed on the room's course")
    assert(e.ns.Menu.view.partyReady.text == "Not ready")
end
host:click(host.ns.Menu.view.partyReady)
untilTrue(g, function() return host:view().room.readyCount == 4 and host.ns.Menu.view.partyStart.enabled end, 300, "four ready")
assert(not party[2].ns.Menu.view.partyStart.enabled, "members cannot start")
-- Anduin (5) stays unready and sits this race out.
local created = {}
for index, e in ipairs(party) do created[index] = e.objects end
host:click(host.ns.Menu.view.partyStart)
untilTrue(g, function()
    for index = 1, 4 do if not party[index].ns.UI.gridStaged then return false end end
    return true
end, 300, "four on the start line")
for index = 1, 4 do
    local e = party[index]
    assert(e.ns.Menu.screen == nil and e.ns.UI.multiplayer and not e.ns.UI.active)
    local count, tags = shownRacers(e)
    assert(count == 3, e.identity .. " sees three others on the line: " .. count)
    table.sort(tags)
    local expected = {}
    for other = 1, 4 do if other ~= index then expected[#expected + 1] = names5[other] end end
    table.sort(expected)
    assert(table.concat(tags, ",") == table.concat(expected, ","), "by name: " .. table.concat(tags, ","))
end
for _ = 1, 30 do step(g) end
assert(party[5].ns.Menu.screen == "party" and party[5]:view().room.watching and not party[5].ns.UI.gridStaged,
    "the unready member watches from the lobby")
untilTrue(g, function()
    for index = 1, 4 do if not party[index].ns.UI.liveActive then return false end end
    return true
end, 400, "GO for four")
local goAt = g.now
local slots = {}
for index = 1, 4 do
    local e = party[index]
    local ui = e.ns.UI
    assert(ui.active and ui.window.keyboard and not ui.window.propagate and ui.trackId == courseId)
    assert(e.cues["3"] == 1 and e.cues["2"] == 1 and e.cues["1"] == 1, e.identity .. " saw 3, 2, 1 once each")
    assert(ui.liveView.count == 4 and #ui.liveView.racers == 3 and ui.liveView.slot)
    assert(not slots[ui.liveView.slot], "everyone has a place of their own")
    slots[ui.liveView.slot] = true
    assert(ui.state.tick <= 3, "the race's clock starts at GO: tick " .. ui.state.tick)
end
for _ = 1, 240 do step(g) end
local ticks = {}
for index = 1, 4 do
    local e = party[index]
    local ui = e.ns.UI
    ticks[index] = ui.state.tick
    assert(ui.active and ui.state.speed > 100, e.identity .. " drives: the throttle held on the line carried through GO")
    local seen = 0
    for _, racer in ipairs(ui.liveView.racers) do
        if racer.seen and racer.status == "running" and not racer.stale then seen = seen + 1 end
    end
    assert(seen == 3, e.identity .. " hears all three others: " .. seen)
    assert(shownRacers(e) == 3 and e.ns.Menu.view.position.shown ~= false
        and e.ns.Menu.view.positionOf.text:find("of 4", 1, true), "the place is of four: " .. tostring(e.ns.Menu.view.positionOf.text))
    assert(e.objects == created[index], e.identity .. ": racing makes no widgets")
end
-- Every client's tick is the same time since GO (within the start's error).
table.sort(ticks)
assert(ticks[4] - ticks[1] <= 4, "race ticks agree across clients: " .. ticks[1] .. " to " .. ticks[4])
assert(g.refused == 0, "the client's throttle never refused a send")

-- What each client draws of the others, against where they are.
local function drawnError()
    local worst, sum, n = 0, 0, 0
    for index = 1, 4 do
        local ui = party[index].ns.UI
        if ui.active then
            for _, racer in ipairs(ui.liveView.racers) do
                for other = 1, 4 do
                    local theirs = party[other].ns.UI
                    if party[other].ns.GroupRace.GetView().room and theirs.active
                        and party[other]:view().me == racer.name and racer.status == "running" then
                        -- Both at (nearly) the same race tick.
                        local e = math.sqrt((racer.x - theirs.state.x) ^ 2 + (racer.y - theirs.state.y) ^ 2)
                        worst, sum, n = math.max(worst, e), sum + e, n + 1
                    end
                end
            end
        end
    end
    return n > 0 and sum / n or 0, worst, n
end
local meanSum, meanCount, worstSeen = 0, 0, 0
-- Sylvanas (4) stops her run halfway: she stays in the room and the others race on.
local stopped
untilTrue(g, function()
    local mean, worst, n = drawnError()
    if n > 0 then meanSum, meanCount, worstSeen = meanSum + mean, meanCount + 1, math.max(worstSeen, worst) end
    if not stopped and g.now - goAt > 14 then
        stopped = true
        party[4]:click(party[4].ns.UI.stopButton)
        local ui = party[4].ns.UI
        assert(not ui.active and ui.groupMode and ui.race.status == "stopped" and party[4]:view().room
            and party[4]:view().phase == "postrace", "Stop ends her run and keeps her in the room")
        assert(ui.window.keyboard == false and ui.window.propagate == true, "her keyboard is released")
    end
    for index = 1, 3 do
        if party[index].ns.UI.race.status ~= "finished" then return false end
    end
    return true
end, 60 * 150, "three finish")
local meanError = meanSum / meanCount
assert(meanError < 16 and worstSeen < 220, ("opponents drawn %.1f units off on average, %.1f at worst"):format(meanError, worstSeen))
assert(g.refused == 0, "a whole race without one refused send")
for _ = 1, 300 do step(g) end
local order
for index = 1, 5 do
    local e = party[index]
    local view = e:view()
    assert(view.phase == (index == 5 and "lobby" or "postrace") and view.room.count == 5)
    if index <= 4 then
        local rows = view.results.rows
        assert(#rows == 4 and view.results.complete and view.results.verified == false, e.identity .. " holds every result")
        local listed = {}
        for position, row in ipairs(rows) do
            listed[position] = row.name .. ":" .. tostring(row.rank) .. ":" .. tostring(row.totalTicks) .. ":" .. row.status
            assert(row.localPlayer == (row.name == e.identity))
        end
        order = order or table.concat(listed, " | ")
        assert(order == table.concat(listed, " | "), "one result list on every client")
        assert(rows[4].name == "Sylvanas Windrunner" and rows[4].status == "stopped" and rows[1].rank == 1
            and rows[2].rank == 2 and rows[3].rank == 3 and rows[1].totalTicks <= rows[2].totalTicks)
        local ui = e.ns.UI
        assert(not ui.active and visible(ui.summary) and ui.summaryTitle.text == "RACE RESULTS", ui.summaryTitle.text)
        local standings = e.ns.Menu.view.standings
        assert(visible(standings[4].left) and not visible(standings[5].left), "four rows of results")
        assert(standings[4].right.text:find("Did not finish", 1, true) and standings[1].left.text:find("1st", 1, true))
        if index <= 3 then
            assert(ui.race.status == "finished" and e.ns.Menu.view.positionOf.text == "of 4 (reported)")
        end
        assert(e.globals.AzerothKartDB.highscores == nil or next(e.globals.AzerothKartDB.highscores.boards or {}) == nil,
            "a party race writes no solo score")
        assert((index == 1) == ui.restartButton.enabled, "only the host can start the next race")
        assert(type(e.globals.AzerothKartDB.groupLog) == "table" and #e.globals.AzerothKartDB.groupLog >= 3,
            "what happened is in the saved log")
    end
end
-- Traffic: under the documented allowance on every prefix, a fair share each.
local seconds = g.now
for index = 1, 4 do
    local stats = party[index]:run(party[index].ns.GroupRace.Stats)
    assert(stats.throttled == 0 and stats.refused == 0 and stats.errors == 0 and stats.malformed == 0 and stats.flood == 0)
    assert(stats.echoes >= stats.accepted - 3 and stats.samples > 0 and stats.latency < 0.2,
        "its own echoes measure the latency: " .. stats.latency)
end
originalPrint(("Party race of five: one-click lobby, four on the line, three finish and one stops; drawn %.1f units "
    .. "off on average; %d messages in %.0f s, none refused"):format(meanError, g.sent, seconds))

-- The next race: the host moves on, everyone is back in the lobby; this time
-- all five race another course, one enters combat and the host leaves mid-race.
host:click(host.ns.UI.restartButton) -- "Next Race" on the results
untilTrue(g, function()
    for _, e in ipairs(party) do
        local view = e:view()
        if view.phase ~= "lobby" or view.room.round ~= 1 or view.room.watching then return false end
        if e.ns.Menu.screen ~= "party" then return false end
    end
    return true
end, 600, "everyone in the lobby for race two")
for _, e in ipairs(party) do
    local ui = e.ns.UI
    assert(not ui.multiplayer and not ui.liveArmed and not visible(ui.summary) and ui.groupMode)
    assert(shownRacers(e) == 0, "no racers drawn in the lobby")
end
-- The host picks another course on the track screen.
chooseTrack(host, "mirage_raceway")
assert(host:view().room.track.id == "mirage_raceway")
untilTrue(g, function()
    for _, e in ipairs(party) do if e:view().room.track.id ~= "mirage_raceway" then return false end end
    return true
end, 300, "everyone sees the new course")
-- A kart change in the lobby reaches the room: the kart tile opens the garage, Done comes back.
do
    local e = party[2]
    local menu = e.ns.Menu
    e:click(menu.view.partyKart)
    assert(menu.screen == "karts" and menu.view.race.text == "Done", "the lobby lets a racer visit the karts")
    e:click(e:run(menu.KartTile, "meat_wagon"))
    assert(e.ns.UI.kartId == "meat_wagon" and e:view().room.me.kartId == "meat_wagon", "the room has the kart")
    e:click(menu.view.race)
    assert(menu.screen == "party" and not e.ns.UI.active and menu.view.partyKart.name.text == "Meat Wagon",
        "Done returns to the room: " .. tostring(menu.view.partyKart.name.text))
    e:run(menu.Show, "home")
    assert(menu.screen == "party", "any other screen leads back to the room")
    -- Ready: the room's record is the kart raced, so a change is refused and nothing is shown as chosen.
    e:click(menu.view.partyReady)
    assert(e:view().room.me.ready and not menu.view.partyKart.enabled
        and menu.view.partyKart.tag.text == "Locked while ready")
    local chosen, why = e:run(e.ns.UI.SelectKart, "gyrocopter")
    assert(chosen == false and why == "room" and e.ns.UI.kartId == "meat_wagon"
        and e:view().room.me.kartId == "meat_wagon", "a ready racer's kart is the room's")
    e:run(menu.Show, "karts")
    e:click(e:run(menu.KartTile, "gyrocopter"))
    assert(e.ns.UI.kartId == "meat_wagon" and menu.messages.karts.text == "Karts change in the room's lobby, before you click Ready.",
        tostring(menu.messages.karts.text))
    e:run(menu.Show, "party")
    e:click(menu.view.partyReady)
    assert(not e:view().room.me.ready and menu.view.partyKart.enabled)
end
for _, e in ipairs(party) do e:click(e.ns.Menu.view.partyReady) end
untilTrue(g, function() return host:view().room.readyCount == 5 end, 300, "five ready")
for _, racer in ipairs(host:view().room.racers) do
    if racer.name == names5[2] then assert(racer.kartId == "meat_wagon") end
end
host:click(host.ns.Menu.view.partyStart)
untilTrue(g, function()
    for _, e in ipairs(party) do if not e.ns.UI.liveActive then return false end end
    return true
end, 600, "GO for five")
for _ = 1, 200 do step(g) end
for _, e in ipairs(party) do
    assert(shownRacers(e) == 4 and e.ns.UI.liveView.count == 5 and e.ns.Menu.view.positionOf.text:find("of 5", 1, true))
end
-- Combat interrupts one racer: the window closes, the run ends as interrupted, the room goes on.
party[3].combat = true
party[3]:run(party[3].core.scripts.OnEvent, party[3].core, "PLAYER_REGEN_DISABLED")
assert(not party[3].ns.UI.active and party[3].ns.UI.race.status == "interrupted" and not party[3].ns.UI.window:IsShown())
assert(party[3]:view().room and party[3]:view().phase == "postrace", "still in the room")
party[3].combat = false
-- The host leaves in the middle of the race: nobody else's race ends.
host:click(host.ns.UI.stopButton)
host:run(function() assert(host.ns.UI.PartyAction("leave")) end)
assert(not host.ns.UI.groupMode)
for _ = 1, 120 do step(g) end
assert(host.core.akNetworkOwner == nil and host:view().phase == "idle", "the host's lease is released")
for index = 2, 5 do
    if index ~= 3 then
        assert(party[index].ns.UI.active and party[index]:view().room.hostGone, names5[index] .. " races on without the host")
    end
end
untilTrue(g, function()
    for index = 2, 5 do
        if index ~= 3 and party[index].ns.UI.race.status ~= "finished" then return false end
    end
    return true
end, 60 * 120, "the others finish")
for _ = 1, 300 do step(g) end
for index = 2, 5 do
    local view = party[index]:view()
    local status = {}
    for _, row in ipairs(view.results.rows) do status[row.name] = row.status end
    assert(view.results.complete and status[names5[1]] == "stopped" and status[names5[3]] == "interrupted",
        names5[index] .. " sees how everyone's run ended")
    if index ~= 3 then
        assert(status[names5[index]] == "finished" and not party[index].ns.UI.restartButton.enabled,
            "no next race without a host")
    end
end
-- Leaving from the results returns to the solo menus and frees the lease.
party[2]:click(party[2].ns.Menu.view.resultHome)
assert(not party[2].ns.UI.groupMode and party[2].ns.Menu.screen == "home" and not party[2].ns.UI.multiplayer)
for _ = 1, 120 do step(g) end
assert(party[2].core.akNetworkOwner == nil and party[2]:view().phase == "idle")
assert(g.refused == 0)
originalPrint("Party race two: next round, course and kart changes, five racing, combat, the host leaving mid-race, results without a host")

-- ---------------------------------------------------------------------------
-- A raid of eight on the RAID channel, at the allowance's edge: eight racers
-- reporting for a minute with none refused, and a member who drops out.
do
    local raid = newGroup(true)
    local racers = {}
    for index = 1, 8 do racers[index] = client(raid, "Racer Number" .. index, 0.02 + index * 0.015, index * 3) end
    local first = racers[1]
    for _, e in ipairs(racers) do
        e:click(e.ns.Menu.view.homeButtons[2])
        assert(e.ns.Menu.view.partyGroup.text == "In a raid of 8")
    end
    first:click(first.ns.Menu.view.partyHost)
    untilTrue(raid, function()
        for index = 2, 8 do
            local button = racers[index].ns.Menu.view.partyJoin[1]
            if not (visible(button) and button.enabled) then return false end
        end
        return true
    end, 300, "the raid sees the room")
    for index = 2, 8 do racers[index]:click(racers[index].ns.Menu.view.partyJoin[1]) end
    untilTrue(raid, function() return first:view().room.count == 8 end, 600, "eight in the room")
    for _ = 1, 200 do step(raid) end
    for _, e in ipairs(racers) do e:click(e.ns.Menu.view.partyReady) end
    untilTrue(raid, function() return first:view().room.readyCount == 8 end, 400, "eight ready")
    first:click(first.ns.Menu.view.partyStart)
    untilTrue(raid, function()
        for _, e in ipairs(racers) do if not e.ns.UI.liveActive then return false end end
        return true
    end, 600, "GO for eight")
    for _ = 1, 60 * 9 do step(raid) end
    for _, e in ipairs(racers) do
        assert(e.ns.UI.active and shownRacers(e) == 7 and e.ns.Menu.view.positionOf.text:find("of 8", 1, true),
            e.identity .. " sees seven others")
    end
    -- One racer's client goes away without a word.
    racers[8].offline = true
    for _ = 1, 60 * 10 do step(raid) end
    for index = 1, 7 do
        local e = racers[index]
        assert(e.ns.UI.active, e.identity .. " still races")
        local lost
        for _, racer in ipairs(e.ns.UI.liveView.racers) do
            if racer.name == "Racer Number8" then lost = racer.lost and racer.out end
        end
        assert(lost, e.identity .. " shows the missing racer as lost")
    end
    assert(raid.refused == 0, "eight racers reporting, no send refused")
    local seconds = raid.now
    for prefix, count in pairs(raid.perPrefix) do
        -- Per sender and prefix: ten at once and one a second is the client's limit.
        assert(count / 8 <= 10 + seconds, prefix .. " stays under the allowance: " .. count)
    end
    originalPrint(("Raid of eight: RAID channel, eight on the line, a lost racer shown as lost; %d messages in %.0f s, none refused")
        :format(raid.sent, seconds))
end

-- ---------------------------------------------------------------------------
-- A client whose channel name is not the name its own API gives it (a realm
-- suffix, say): it knows its own messages by their content, takes the
-- channel's name for itself, and the room works all the same.
do
    local odd = newGroup(false)
    local three = {}
    for index, name in ipairs({"Amber Stone", "Birch Vale", "Cedar Moss"}) do
        three[index] = client(odd, name, 0.05, index)
        three[index].channelName = name .. "-Forever"
    end
    for _, e in ipairs(three) do e:click(e.ns.Menu.view.homeButtons[2]) end
    for _ = 1, 30 do step(odd) end
    local first = three[1]
    first:click(first.ns.Menu.view.partyHost)
    untilTrue(odd, function()
        local button = three[2].ns.Menu.view.partyJoin[1]
        return visible(button) and button.enabled and visible(three[3].ns.Menu.view.partyJoin[1])
    end, 400, "the room is seen")
    assert(three[2].ns.Menu.view.partyRooms[1].title.text == "Amber Stone-Forever's room", "under the channel's name")
    three[2]:click(three[2].ns.Menu.view.partyJoin[1]); three[3]:click(three[3].ns.Menu.view.partyJoin[1])
    untilTrue(odd, function()
        for _, e in ipairs(three) do
            local view = e:view()
            if not view.room or view.room.count ~= 3 or not view.room.admitted then return false end
        end
        return true
    end, 900, "all three admitted under their channel names")
    for _ = 1, 30 do step(odd) end
    for index, e in ipairs(three) do
        assert(e:view().me == e.identity .. "-Forever", "the client took the channel's name: " .. tostring(e:view().me))
        local mine = 0
        for _, racer in ipairs(e:view().room.racers) do if racer.me then mine = mine + 1 end end
        assert(mine == 1, "and finds itself in the room")
        local noted
        for _, line in ipairs(e.globals.AzerothKartDB.groupLog) do if line:find("identity:", 1, true) then noted = true end end
        assert(noted, "the difference is in the saved log")
        e:click(e.ns.Menu.view.partyReady)
    end
    untilTrue(odd, function() return first:view().room.readyCount == 3 end, 400, "three ready")
    first:click(first.ns.Menu.view.partyStart)
    untilTrue(odd, function()
        for _, e in ipairs(three) do if not e.ns.UI.liveActive then return false end end
        return true
    end, 600, "GO for three")
    for _ = 1, 240 do step(odd) end
    for _, e in ipairs(three) do
        local heardAll = 0
        for _, racer in ipairs(e.ns.UI.liveView.racers) do if racer.seen then heardAll = heardAll + 1 end end
        assert(e.ns.UI.active and heardAll == 2 and shownRacers(e) == 2, e.identity .. " races and sees both others")
    end
    assert(odd.refused == 0)
    originalPrint("Party race under channel names that differ from the client's own: admitted, started, seen")
end

-- ---------------------------------------------------------------------------
-- Outside a group nothing is offered; the two-player screen is still there.
do
    local alone = newGroup(false)
    local e = client(alone, "Lone Wolf", 0.05, 0)
    e.solo = true
    e:click(e.ns.Menu.view.homeButtons[2])
    local view = e.ns.Menu.view
    assert(e.ns.Menu.screen == "party" and view.partyGroup.text == "Not in a group" and not view.partyHost.enabled
        and view.partyIntro.text:find("party", 1, true))
    e:run(function() assert(select(2, e.ns.UI.PartyAction("host", "mirage_raceway")) == "not_in_group") end)
    assert(not e.ns.UI.groupMode and e.core.akNetworkOwner == nil and alone.sent == 0)
    e:click(view.partyDuel)
    assert(e.ns.Menu.screen == "multiplayer", "the two-player duel stays reachable")
end

print("Party race integration: real Core/Menu/UI/GroupRace callbacks for five and eight clients over a throttled, "
    .. "delayed group channel (offline mocks; the client and the realm are not exercised)")
