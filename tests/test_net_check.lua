-- /akart check (NetCheck.lua) against a mocked client whose addon channel
-- throttles as documented, or differently. Not Forever evidence: the point
-- of the command is to get that evidence from the real client.
local names = {"CreateFrame", "C_ChatInfo", "GetTime", "GetTimePreciseSec", "InCombatLockdown", "NameUtil", "UnitName",
    "GetNumGroupMembers", "IsInRaid", "IsInGuild", "GetBuildInfo", "DEFAULT_CHAT_FRAME", "AzerothKartDB",
    "issecretvalue", "print"}
local function client(options)
    local e = {now=100, queue={}, lines={}, frames={}, buckets={}, core={}, options=options, db={schemaVersion=1}}
    local capacity, perSecond = options.capacity or 10, options.perSecond or 1
    e.globals = {
        GetTime=function() return e.now end, GetTimePreciseSec=function() return e.now end,
        InCombatLockdown=function() return e.combat == true end,
        NameUtil={GetUnmodifiedUnitFullName=function(unit) assert(unit == "player"); return options.name or "Lone Wolf" end},
        UnitName=function() return "Lone" end,
        GetNumGroupMembers=function() return options.group or 0 end, IsInRaid=function() return options.raid == true end,
        IsInGuild=function() return options.guild == true end,
        GetBuildInfo=function() return "1.60.1", "71139", "Nov 30 2026", 16001 end,
        DEFAULT_CHAT_FRAME={AddMessage=function(_, text) e.lines[#e.lines + 1] = text end},
        print=function() end,
        CreateFrame=function()
            local frame = {scripts={}, events={}}
            function frame:SetScript(name, fn) self.scripts[name] = fn end
            function frame:RegisterEvent(name) self.events[name] = true end
            function frame:UnregisterEvent(name) self.events[name] = nil end
            e.frames[#e.frames + 1] = frame
            return frame
        end,
        C_ChatInfo={
            RegisterAddonMessagePrefix=function(prefix) assert(prefix == "AZKCHK1" or prefix == "AZKCHK2"); return 0 end,
            AreOutgoingAddonChatMessagesRestricted=function() return true end,
            InChatMessagingLockdown=function() return false end,
            SendAddonMessageLogged=function(prefix, payload, route, target)
                assert(e.core.akNetworkSending == e.ns.NetCheck, "sends are marked on the lease")
                if route == "WHISPER" then assert(target == (options.name or "Lone Wolf")) end
                if route == "GUILD" and options.guildCode then return options.guildCode end
                local single = options.shared and "all" or prefix
                local bucket = e.buckets[single] or {tokens=capacity, at=e.now}
                e.buckets[single] = bucket
                bucket.tokens = math.min(capacity, bucket.tokens + (e.now - bucket.at) * perSecond)
                bucket.at = e.now
                if bucket.tokens < 1 then return 3 end
                bucket.tokens = bucket.tokens - 1
                if not options.silent then
                    e.queue[#e.queue + 1] = {at=e.now + (options.latency or 0.06), prefix=prefix, payload=payload,
                        route=route, sender=options.echoName or options.name or "Lone Wolf"}
                end
                return 0
            end},
    }
    function e:run(fn, ...)
        local previous = {}
        for index, name in ipairs(names) do previous[index] = _G[name]; _G[name] = self.globals[name] end
        _G.AzerothKartDB = self.db
        local ok, a, b = pcall(fn, ...)
        for index, name in ipairs(names) do _G[name] = previous[index] end
        if not ok then error(a, 0) end
        return a, b
    end
    e:run(function()
        e.ns = {}
        assert(loadfile("addon/AzerothKart/NetCheck.lua"))("AzerothKart", e.ns)
        e.ns.NetCheck.Init(e.core)
    end)
    function e:step(seconds)
        for _ = 1, math.floor(seconds * 60 + 0.5) do
            self.now = self.now + 1 / 60
            local frame = self.frames[1]
            while self.queue[1] and self.queue[1].at <= self.now do
                local item = table.remove(self.queue, 1)
                if frame and frame.events.CHAT_MSG_ADDON_LOGGED then
                    self:run(frame.scripts.OnEvent, frame, "CHAT_MSG_ADDON_LOGGED", item.prefix, item.payload, item.route, item.sender)
                end
            end
            if frame and frame.scripts.OnUpdate then self:run(frame.scripts.OnUpdate, frame, 1 / 60) end
        end
    end
    return e
end

-- The documented client: ten at once, one a second, each prefix its own.
do
    local e = client({group=5, guild=true})
    assert(e:run(e.ns.NetCheck.Start) == true and e.core.akNetworkOwner == e.ns.NetCheck and e.ns.NetCheck.IsActive())
    assert(select(2, e:run(e.ns.NetCheck.Start)) == "running")
    e:step(14)
    local r = assert(e.db.netCheck, "the result is in the saved variables")
    assert(not e.ns.NetCheck.IsActive() and e.core.akNetworkOwner == nil and e.core.akNetworkSending == nil
        and not e.frames[1].events.CHAT_MSG_ADDON_LOGGED and not e.frames[1].scripts.OnUpdate, "everything is given back")
    assert(r.version == 1 and r.reason == "complete" and r.build == "71139" and r.interface == 16001
        and r.name == "Lone Wolf" and r.restricted == true and r.lockdown == false)
    assert(r.burstAccepted == 10 and r.burstCodes == "0,0,0,0,0,0,0,0,0,0,3,3,3,3", r.burstCodes)
    assert(r.otherPrefixCode == 0, "the second prefix has its own allowance")
    assert(r.refillAccepted >= 9 and r.refillAccepted <= 10 and r.refillTries >= 36 and math.abs(r.refillPerSecond - 1) < 0.06,
        "about one a second came back: " .. r.refillAccepted .. " at " .. r.refillPerSecond)
    assert(r.whisperEchoes >= 19 and r.whisperRttMS.median >= 60 and r.whisperRttMS.median <= 80 and r.whisperSender == "Lone Wolf")
    assert(r.group.route == "PARTY" and r.group.code == 0 and r.group.rttMS >= 60 and r.group.sender == "Lone Wolf")
    assert(r.guild.route == "GUILD" and r.guild.code == 0 and r.guild.rttMS >= 60)
    assert(#r.lines >= 6 and r.lines[1]:find("10 at once", 1, true) and r.lines[1]:find("1.0 a second", 1, true), r.lines[1])
    assert(r.lines[2]:find("its own allowance", 1, true) and e.lines[#e.lines]:find("/reload", 1, true))
end

-- A realm that allows less, one allowance for all prefixes, a raid, a guild
-- channel that refuses, a group name with a realm suffix, and no echoes.
do
    local e = client({capacity=5, perSecond=0.5, shared=true, group=8, raid=true, guild=true, guildCode=10,
        echoName="Lone Wolf-Realm"})
    assert(e:run(e.ns.NetCheck.Start))
    e:step(14)
    local r = e.db.netCheck
    assert(r.burstAccepted == 5 and r.otherPrefixCode == 3 and r.refillAccepted >= 4 and r.refillAccepted <= 5
        and math.abs(r.refillPerSecond - 0.5) < 0.06, "half a message a second: " .. r.refillPerSecond)
    assert(r.lines[1]:find("5 at once", 1, true) and r.lines[1]:find("0.5 a second", 1, true), r.lines[1])
    assert(r.lines[2]:find("refused, AddonMessageThrottle", 1, true))
    assert(r.whisperSender == "Lone Wolf-Realm" and r.lines[3]:find("the client says Lone Wolf", 1, true), r.lines[3])
    assert(r.group.route == "RAID" and r.guild.code == 10 and r.guild.rttMS == nil)
    local found
    for _, line in ipairs(r.lines) do if line:find("guild channel (GUILD): refused, NotInGuild", 1, true) then found = true end end
    assert(found)
    local quiet = client({silent=true})
    assert(quiet:run(quiet.ns.NetCheck.Start))
    quiet:step(14)
    local q = quiet.db.netCheck
    assert(q.whisperEchoes == 0 and q.whisperRttMS == nil and q.group == nil and q.guild == nil and q.burstAccepted == 10)
end

-- It stands back while anything else uses the network, and in combat.
do
    local e = client({})
    e.core.akNetworkOwner = {}
    assert(select(2, e:run(e.ns.NetCheck.Start)) == "busy" and #e.frames == 0 and e.db.netCheck == nil)
    e.core.akNetworkOwner = nil
    e.combat = true
    assert(select(2, e:run(e.ns.NetCheck.Start)) == "combat")
    e.combat = false
    assert(e:run(e.ns.NetCheck.Start))
    e:step(2)
    e.combat = true
    e:step(0.1)
    assert(e.db.netCheck.reason == "combat" and e.core.akNetworkOwner == nil, "combat ends the check and saves what it has")
    local bare = client({})
    bare.globals.C_ChatInfo = nil
    assert(select(2, bare:run(bare.ns.NetCheck.Start)) == "capabilities")
end

print("NetCheck: allowance at once and a second, per-prefix independence, echo latency, group and guild channels, saved result")
