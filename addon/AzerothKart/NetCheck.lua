-- /azkart check: thirteen seconds that measure what this realm really allows
-- an addon to send, written into the saved variables so the answer can be
-- read from the file afterwards. One client is enough; in a party, raid or
-- guild it also tries those channels.
--
-- What it sends: logged addon messages to the player's own character (a
-- whisper to oneself) on two prefixes of its own, and one message each to
-- the group and the guild if there is one. Nothing a player can see, and
-- nothing while a race, a room or another check holds the network.
--
-- What it learns: how many messages a prefix may send at once and how fast
-- that allowance comes back (the client's documented numbers are ten and one
-- a second); whether a second prefix has an allowance of its own (party
-- races spread their reports over four); how long a message takes to come
-- back; whether the group and guild channels accept addon messages; and
-- the name those channels give this character.
local _, AK = ...
local Check = {PREFIXES={"AZKCHK1", "AZKCHK2"}, BURST=14, REFILL_SECONDS=10, REFILL_EVERY=0.25, SECONDS=13}
AK.NetCheck = Check
local core, frame, state
local codeNames = {[0]="Success", "InvalidPrefix", "InvalidMessage", "AddonMessageThrottle", "InvalidChatType",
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
    local ok, a, b, c, d = pcall(fn, ...)
    if ok and plain(a) then return a, b, c, d end
end

local function clock()
    local now = read(GetTimePreciseSec)
    if type(now) ~= "number" then now = read(GetTime) end
    return type(now) == "number" and now or nil
end

local function say(text)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("Azeroth Kart check: " .. text)
    else print("Azeroth Kart check: " .. text) end
end

function Check.Init(coreFrame)
    core = coreFrame
    return true
end

function Check.IsActive() return state ~= nil end

-- One send; returns the client's result code (-1: the call raised, -2: an
-- answer that is neither a code nor a boolean).
local function send(prefix, payload, route, target)
    if core then core.akNetworkSending = Check end
    local ok, result = pcall(C_ChatInfo.SendAddonMessageLogged, prefix, payload, route, target)
    if core and core.akNetworkSending == Check then core.akNetworkSending = nil end
    if not ok then return -1 end
    if not plain(result) then return -2 end
    if result == true or result == nil then return 0 end
    if result == false then return 9 end
    return type(result) == "number" and result or -2
end

local function tracked(now, prefix, payload, route, target, list)
    local code = send(prefix, payload, route, target)
    state.sent[payload] = {at=now, route=route}
    if list then list[#list + 1] = code end
    return code
end

local function finish(reason)
    local s = state
    if not s then return end
    state = nil
    if frame then
        frame:SetScript("OnUpdate", nil)
        pcall(frame.UnregisterEvent, frame, "CHAT_MSG_ADDON_LOGGED")
    end
    if core and core.akNetworkOwner == Check then core.akNetworkOwner = nil end
    local accepted = 0
    for _, code in ipairs(s.burst) do
        if code ~= 0 then break end
        accepted = accepted + 1
    end
    local refill = 0
    for _, code in ipairs(s.refill) do
        if code == 0 then refill = refill + 1 end
    end
    table.sort(s.rtt)
    local result = {version=1, reason=reason, build=s.build, interface=s.interface, name=s.name,
        unitName=s.unitName, restricted=s.restricted, lockdown=s.lockdown, registration=s.registration,
        burstCodes=table.concat(s.burst, ","), burstAccepted=accepted, otherPrefixCode=s.otherPrefix,
        refillAccepted=refill, refillSeconds=Check.REFILL_SECONDS, refillTries=#s.refill,
        whisperEchoes=#s.rtt, whisperRttMS=#s.rtt > 0 and {min=math.floor(s.rtt[1] * 1000 + 0.5),
            median=math.floor(s.rtt[math.ceil(#s.rtt / 2)] * 1000 + 0.5),
            max=math.floor(s.rtt[#s.rtt] * 1000 + 0.5)} or nil,
        whisperSender=s.whisperSender, group=s.group, guild=s.guild, seconds=s.elapsed, lines={}}
    local function line(text)
        result.lines[#result.lines + 1] = text
        say(text)
    end
    local perSecond = s.lastAccepted and s.lastAccepted > 0 and refill / s.lastAccepted or 0
    result.refillPerSecond = math.floor(perSecond * 100 + 0.5) / 100
    line(("%s at once on one prefix, then about %.1f a second (the client documents 10 and 1)."):format(
        accepted >= Check.BURST and (Check.BURST .. " or more") or tostring(accepted), perSecond))
    line(("A second prefix while the first was spent: %s."):format(s.otherPrefix == 0 and "accepted (its own allowance)"
        or ("refused, " .. (codeNames[s.otherPrefix] or tostring(s.otherPrefix)))))
    if result.whisperRttMS then
        line(("Own messages came back in %d ms (median; %d to %d), named %q%s."):format(result.whisperRttMS.median,
            result.whisperRttMS.min, result.whisperRttMS.max, tostring(s.whisperSender),
            s.whisperSender == s.name and "" or (" (the client says " .. tostring(s.name) .. ")")))
    else
        line("No message to oneself came back: latency was not measured.")
    end
    for _, entry in ipairs({{"group", s.group}, {"guild", s.guild}}) do
        local label, data = entry[1], entry[2]
        if not data then line(("Not in a %s: that channel was not tried."):format(label))
        elseif data.code ~= 0 then
            line(("%s channel (%s): refused, %s."):format(label, tostring(data.route), codeNames[data.code] or tostring(data.code)))
        elseif data.rttMS then
            line(("%s channel (%s): accepted, came back in %d ms named %q."):format(label, tostring(data.route), data.rttMS,
                tostring(data.sender)))
        else line(("%s channel (%s): accepted, but nothing came back."):format(label, tostring(data.route))) end
    end
    if s.restricted ~= nil then line("Outgoing addon chat restricted by the realm: " .. tostring(s.restricted) .. ".") end
    if type(AzerothKartDB) == "table" then
        AzerothKartDB.netCheck = result
        line("Saved. Type /reload (or log out) so the file is written, then tell Claude it is done.")
    else line("The saved variables are unavailable: nothing was saved.") end
    Check.last = result
    return result
end

local function update()
    local s = state
    if not s then return end
    local now = clock()
    if not now then finish("clock"); return end
    s.elapsed = now - s.startedAt
    if read(InCombatLockdown) == true then finish("combat"); return end
    if s.elapsed < Check.REFILL_SECONDS then
        -- The first prefix's allowance coming back: one try every quarter second.
        if now >= s.nextRefill then
            s.nextRefill = now + Check.REFILL_EVERY
            s.sequence = s.sequence + 1
            -- The rate is the accepted tries over the time up to the last of them.
            if tracked(now, Check.PREFIXES[1], "R" .. s.sequence, "WHISPER", s.name, s.refill) == 0 then
                s.lastAccepted = s.elapsed
            end
        end
    elseif not s.channelsTried then
        s.channelsTried = true
        local size = read(GetNumGroupMembers)
        if type(size) == "number" and size >= 2 then
            local route = read(IsInRaid) == true and "RAID" or "PARTY"
            s.group = {route=route, code=tracked(now, Check.PREFIXES[2], "G1", route)}
        end
        if read(IsInGuild) == true then
            s.guild = {route="GUILD", code=tracked(now, Check.PREFIXES[2], "U1", "GUILD")}
        end
    elseif s.elapsed >= Check.SECONDS then
        finish("complete")
    end
end

-- CHAT_MSG_ADDON_LOGGED on this module's own frame, while a check runs.
function Check.Message(prefix, payload, channel, sender)
    local s = state
    if not s or not plain(prefix) or (prefix ~= Check.PREFIXES[1] and prefix ~= Check.PREFIXES[2]) then return end
    if not plain(payload) or not plain(channel) or not plain(sender) or type(payload) ~= "string" then return end
    local sent = s.sent[payload]
    local now = clock()
    if not sent or sent.seen or not now then return end
    sent.seen = true
    local elapsed = now - sent.at
    if channel == "WHISPER" then
        s.rtt[#s.rtt + 1] = elapsed
        s.whisperSender = sender
    elseif s.group and channel == s.group.route and payload == "G1" then
        s.group.rttMS, s.group.sender = math.floor(elapsed * 1000 + 0.5), sender
    elseif s.guild and channel == "GUILD" and payload == "U1" then
        s.guild.rttMS, s.guild.sender = math.floor(elapsed * 1000 + 0.5), sender
    end
end

function Check.Start()
    if state then say("Already running."); return false, "running" end
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.SendAddonMessageLogged) ~= "function"
        or type(C_ChatInfo.RegisterAddonMessagePrefix) ~= "function" or type(CreateFrame) ~= "function" then
        say("This client lacks the logged addon message API."); return false, "capabilities"
    end
    if core and (core.akNetworkOwner or core.akNetworkSending) then
        say("Leave the race or room first (the network is in use)."); return false, "busy"
    end
    if read(InCombatLockdown) == true then say("Leave combat first."); return false, "combat" end
    local now = clock()
    local name
    if type(NameUtil) == "table" then name = read(NameUtil.GetUnmodifiedUnitFullName, "player") end
    local unitName = read(UnitName, "player")
    if type(name) ~= "string" or name == "" then name = unitName end
    if not now or type(name) ~= "string" or name == "" then
        say("The character's name or the clock is unavailable."); return false, "identity"
    end
    local registration = {}
    for index, prefix in ipairs(Check.PREFIXES) do
        local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, prefix)
        registration[index] = ok and plain(result) and tostring(result) or "error"
    end
    local _, build, _, interface = read(GetBuildInfo)
    state = {startedAt=now, elapsed=0, name=name, unitName=unitName, build=build, interface=interface,
        registration=table.concat(registration, ","), burst={}, refill={}, rtt={}, sent={}, sequence=0,
        nextRefill=now + Check.REFILL_EVERY}
    -- false is an answer too: keep it apart from "the client has no such call".
    if type(C_ChatInfo.AreOutgoingAddonChatMessagesRestricted) == "function" then
        state.restricted = read(C_ChatInfo.AreOutgoingAddonChatMessagesRestricted)
    end
    if type(C_ChatInfo.InChatMessagingLockdown) == "function" then
        state.lockdown = read(C_ChatInfo.InChatMessagingLockdown)
    end
    if core then core.akNetworkOwner = Check end
    frame = frame or CreateFrame("Frame")
    pcall(frame.RegisterEvent, frame, "CHAT_MSG_ADDON_LOGGED")
    frame:SetScript("OnEvent", function(_, event, ...)
        if event == "CHAT_MSG_ADDON_LOGGED" then Check.Message(...) end
    end)
    frame:SetScript("OnUpdate", update)
    -- Everything a prefix may send at once, in one go; then one message on
    -- the other prefix while the first is spent.
    for index = 1, Check.BURST do
        tracked(now, Check.PREFIXES[1], "B" .. index, "WHISPER", name, state.burst)
    end
    state.otherPrefix = tracked(now, Check.PREFIXES[2], "O1", "WHISPER", name)
    say(("Measuring for %d seconds. Stay out of combat; nothing is shown to other players."):format(Check.SECONDS))
    return true
end

-- Core forwards the events every network module hears.
function Check.HandleEvent(event)
    if state and (event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT") then finish(event) end
end

Check.Update = update
return Check
