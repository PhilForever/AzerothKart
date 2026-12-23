-- Automatic community cache/discovery boundary. Scores are client-reported.
-- One pooled receiver frame; sends cooperate with the existing Core lease.
--
-- Who to exchange scores with is found three ways, none of them a chat
-- channel: the player's guild (a one-character notice on the guild's addon
-- channel says "this client shares scores"; whoever hears it answers with
-- its own), the player's party or raid, and the racers of a multiplayer
-- session. The exchange itself stays a paced whisper between two clients.
--
-- A whisper to someone who has logged off makes the server write "No player
-- named '...' is currently playing." into the player's chat. So nobody who is
-- known to be gone is whispered (see `away` below), and the one line that a
-- whisper of this module can still cause is kept out of the chat windows.
--
-- The custom channel this module once joined for its member list is no
-- longer joined (CHANNEL_DISCOVERY is off): on the live realms addons cannot
-- use custom channels, and a hidden channel outlives the addon. A client
-- that still sits in it from an older build leaves it.
local _, AK = ...
local H, Sync = AK.Highscores, AK.ScoreSync
local Sharing = {PREFIX=Sync.PREFIX, CHANNEL="AzerothKartScores", CHANNEL_DISCOVERY=false,
    BEACON_PREFIX="AZKSCB1", BEACON_TEXT="1", BEACON_FIRST=20, BEACON_SECONDS=600, BEACON_REPLY=60,
    BEACON_RETRY=180, LEAVE_CHECKS=3}
AK.ScoreSharing = Sharing
local frame, core, root, source, expected, engine, contexts, byTrack
local writable, problem, world, registered = false, nil, false, false
local lastNow, nextScan, nextJoin, nextSend, idleSince, savedRevision = nil, 0, 0, 0, nil, -1
local nextRegistration=0
local allowed, status, statusKey = {}, "Waiting for world", nil
local notified, announcing = {}, false
local channelPeers,groupPeers,remembered = {},{},{}
local channelUntil,groupUntil = 0,0
local discovery = {channel="pending",group="unsupported",remembered=0,away=0,guild="pending"}
local CHANNEL_LEASE,GROUP_LEASE,PEER_LEASE = 30,15,1800
-- away[key]={at=time,group=boolean}: a partner who is not there. Set by the
-- server's own words (SystemLine), by the client's (a send refused because the
-- target is offline) or by the group's list, which shows him disconnected.
-- He gets nothing until something is heard from him; one whom the group's
-- list shows as connected is tried again after AWAY_RETRY seconds.
-- whispered[key]={times}: this module's whispers of the last ANSWER_WAIT
-- seconds, the only ones whose "No player named" line it may keep from the chat.
local AWAY_RETRY,ANSWER_WAIT = 600,5
local away,whispered,lastLine = {},{},nil
local nextBeacon,lastBeacon,beaconRegistered,leaveChecks,nextLeaveCheck = nil,nil,false,0,0

local function plain(value)
    if type(issecretvalue)=="function" then
        local ok, secret=pcall(issecretvalue,value)
        if not ok or secret then return false end
    end
    return true
end
local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,value=pcall(fn,...)
    if ok and plain(value) then return value end
end
local function clock()
    local now=read(GetTime)
    if type(now)~="number" or now~=now or now<0 or now==math.huge
        or (lastNow and now<lastNow) then return nil end
    lastNow=now
    return now
end
local function key(name)
    return (name:gsub("[A-Z]",function(c) return string.char(c:byte()+32) end))
end
local function equal(a,b)
    if type(a)~=type(b) then return false end
    if type(a)~="table" then return a==b end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local function unchanged(quick)
    if not writable or AzerothKartDB~=root or type(root)~="table"
        or root.schemaVersion~=1 or root.communityScores~=source then return false end
    if source~=nil and (type(source)~="table" or getmetatable(source)~=nil or source.version~=H.VERSION) then
        return false
    end
    if quick then return true end
    local parsed,valid=H.Load(source)
    return valid and equal(parsed,expected)
end
local function persist(force)
    if not engine then return false end
    local view=Sync.view(engine)
    if not force and view.revision==savedRevision and unchanged(true) then return true end
    if not unchanged() then
        writable,problem=false,"Saved community scores changed; reload to continue"
        return false
    end
    local snapshot=Sync.snapshot(engine)
    local parsed,valid=H.Load(snapshot)
    if not valid then writable,problem=false,"Community cache unavailable"; return false end
    root.communityScores,source,expected=parsed,parsed,H.Load(parsed)
    savedRevision=view.revision
    return true
end
local function changed()
    local view=engine and Sync.view(engine) or {}
    local current=table.concat({status,tostring(view.revision or 0),tostring(view.connected or 0),
        tostring(view.queued or 0),tostring(problem or "")},":")
    if current==statusKey then return end
    statusKey=current
    if AK.Menu and type(AK.Menu.OnScoresChanged)=="function" then pcall(AK.Menu.OnScoresChanged) end
end
local function buildContexts()
    contexts,byTrack={},{}
    for _,course in ipairs(AK.Courses.LIST) do
        if not course.soon then
            local track=AK.Courses.build(course.id,AK.Track.crossesGate)
            local context=AK.SoloRecords.Context(track)
            -- Only the boards the exchange carries (ScoreSync.Carries): a
            -- course it has no slot for must not switch the others off.
            if context and Sync.Carries(course.id) then contexts[#contexts+1]=context; byTrack[course.id]=context end
        end
    end
end
local function activate(now, priorPersonal, capturedName)
    if engine then return true end
    if not writable then return false end
    local name=H.NormalizeName(capturedName) or AK.SoloRecords.PlayerName()
    if not name then status="Waiting for full player name"; return false end
    local seeded=H.Load(source)
    -- A finish may initialize sharing after committing its personal score.
    -- Seed from that transaction's prior snapshot so publish can compare it.
    local personal,valid=H.Load(priorPersonal or root.highscores)
    if valid then
        for _,context in ipairs(contexts) do
            seeded=H.Merge(seeded,context,H.View(personal,context))
        end
    end
    local token,reason=Sync.new({name=name,contexts=contexts,store=seeded},now)
    if not token then status="Score synchronization unavailable"; problem=reason; return false end
    engine=token
    persist(true)
    return writable
end
local function unblocked()
    if not world then return false,"Waiting for world" end
    if not writable then return false,problem or "Community scores are read-only" end
    if not unchanged(true) then
        writable,problem=false,"Saved community scores changed; reload to continue"
        return false,problem
    end
    if read(InCombatLockdown)~=false then return false,"Sharing paused during combat" end
    local chat=type(C_ChatInfo)=="table" and C_ChatInfo
    if not chat then return false,"Score messaging unavailable" end
    if type(chat.InChatMessagingLockdown)=="function"
        and read(chat.InChatMessagingLockdown)~=false then return false,"Sharing paused by client" end
    if core and (core.akNetworkOwner or core.akNetworkSending) then
        return false,"Sharing queued while multiplayer or a probe is active"
    end
    return true
end
local function prefixReady(now)
    if registered then return true end
    if now<nextRegistration then return false end
    nextRegistration=now+30
    local enums=type(Enum)=="table" and Enum.RegisterAddonMessagePrefixResult
    if type(enums)~="table" or type(C_ChatInfo.RegisterAddonMessagePrefix)~="function"
        or type(C_ChatInfo.SendAddonMessageLogged)~="function" then return false end
    local success,duplicate=read(function() return enums.Success end),read(function() return enums.DuplicatePrefix end)
    if type(success)~="number" then return false end
    local value=read(C_ChatInfo.RegisterAddonMessagePrefix,Sharing.PREFIX)
    registered=value==success or (type(duplicate)=="number" and value==duplicate)
    if registered and not beaconRegistered then
        -- The guild notice is optional: without it the other sources remain.
        value=read(C_ChatInfo.RegisterAddonMessagePrefix,Sharing.BEACON_PREFIX)
        beaconRegistered=value==success or (type(duplicate)=="number" and value==duplicate)
    end
    return registered
end
local function connectionStatus(view)
    if (view.connected or 0)>0 then
        return discovery.channel=="ready" and "Automatic sharing connected"
            or "Automatic sharing connected (known peers)"
    end
    if (view.peers or 0)>0 then return "Players discovered; connecting" end
    if not Sharing.CHANNEL_DISCOVERY then return "Waiting for other racers (guild, party or raid)" end
    return discovery.channel=="ready" and "Waiting for other racers"
        or (discovery.channel=="unsupported" and "Channel member list unavailable"
            or "Waiting for channel member list")
end
local function clearAdmission(now,message)
    allowed={}
    Sync.discover(engine,{},now)
    status=message
end
local function refreshGroup(now,name)
    local group,reason=AK.ScoreDiscovery.ReadGroup({
        GetNumGroupMembers=GetNumGroupMembers,IsInRaid=IsInRaid,NameUtil=NameUtil,
        UnitIsConnected=UnitIsConnected,issecretvalue=issecretvalue},name)
    discovery.group=group and "ready" or reason or "pending"
    if group then
        groupPeers,groupUntil=group.peers,now+GROUP_LEASE
        for _,peer in ipairs(group.offline) do away[key(peer)]={at=now,group=true} end
        for _,peer in ipairs(group.peers) do
            local mark=away[key(peer)]
            if mark and mark.group then away[key(peer)]=nil end
        end
    elseif now>=groupUntil then groupPeers={} end
    return group
end
-- A client still in the old channel leaves it: a few looks after entering
-- the world (the channel list fills in late), then never again this session.
local function leaveOldChannel(now)
    if leaveChecks>=Sharing.LEAVE_CHECKS or now<nextLeaveCheck then return end
    leaveChecks,nextLeaveCheck=leaveChecks+1,now+15
    local joined=read(GetChannelName,Sharing.CHANNEL)
    if type(joined)=="number" and joined>0 and type(LeaveChannelByName)=="function" then
        pcall(LeaveChannelByName,Sharing.CHANNEL)
        discovery.channel="left"
    end
end
local function discover(now)
    if now<nextScan then return end
    nextScan=now+10
    local name=AK.SoloRecords.PlayerName()
    local snapshot,reason
    if Sharing.CHANNEL_DISCOVERY then
        snapshot,reason=AK.ScoreDiscovery.Read({
            GetNumDisplayChannels=GetNumDisplayChannels,GetChannelDisplayInfo=GetChannelDisplayInfo,
            C_ChatInfo=C_ChatInfo,issecretvalue=issecretvalue},Sharing.CHANNEL,name)
        discovery.channel=snapshot and "ready" or reason or "pending"
    elseif discovery.channel~="left" then discovery.channel="retired" end
    if snapshot then
        if #snapshot.peers>Sync.MAX_PEERS then
            channelPeers,channelUntil={},0
            clearAdmission(now,"Sharing capacity reached (32-peer test limit)")
            return
        end
        channelPeers,channelUntil=snapshot.peers,now+CHANNEL_LEASE
    elseif now>=channelUntil then channelPeers={}
    else nextScan=math.min(nextScan,channelUntil) end
    if Sharing.CHANNEL_DISCOVERY and not snapshot and now>=nextJoin then
        nextJoin=now+60
        local joined=read(GetChannelName,Sharing.CHANNEL)
        if not (type(joined)=="number" and joined>0) and type(JoinPermanentChannel)=="function" then
            pcall(JoinPermanentChannel,Sharing.CHANNEL)
        end
    end
    local group=refreshGroup(now,name)
    if not group and now<groupUntil then nextScan=math.min(nextScan,groupUntil) end

    local peers,names,present={},{},{}
    local own=name and key(name)
    -- listed: a list the client keeps says he is there, so a mark older than
    -- AWAY_RETRY is given another try. A remembered one waits to be heard.
    local function add(peer,listed)
        local id=key(peer)
        present[id]=true
        if id==own or names[id] then return end
        local mark=away[id]
        if mark then
            if not listed or mark.group or now-mark.at<AWAY_RETRY then return end
            away[id]=nil
        end
        names[id]=true;peers[#peers+1]=peer
    end
    for _,peer in ipairs(channelPeers) do add(peer,true) end
    for _,peer in ipairs(groupPeers) do add(peer,true) end
    discovery.remembered=0
    for id,peer in pairs(remembered) do
        if now>=peer.untilTime then remembered[id]=nil
        else
            discovery.remembered=discovery.remembered+1;add(peer.name)
            nextScan=math.min(nextScan,peer.untilTime)
        end
    end
    discovery.away=0
    for id in pairs(away) do
        if present[id] then discovery.away=discovery.away+1 else away[id]=nil end
    end
    for id,times in pairs(whispered) do
        if not times[1] or now-times[#times]>ANSWER_WAIT then whispered[id]=nil end
    end
    table.sort(peers,function(a,b) return key(a)<key(b) end)
    if #peers>Sync.MAX_PEERS then
        clearAdmission(now,"Sharing capacity reached (32-peer test limit)")
        return
    end
    if not Sync.discover(engine,peers,now) then
        clearAdmission(now,"Player discovery unavailable")
        return
    end
    allowed=names
    status=connectionStatus(Sync.view(engine))
end

-- Only callers that validated a native session message introduce this peer.
-- A candidate's configured name or arbitrary score HELLO is not admission.
function Sharing.RememberPeer(name)
    if not plain(name) then return false end
    name=H.NormalizeName(name)
    local own=AK.SoloRecords.PlayerName()
    if not name or not own or key(name)==key(own) then return false end
    local now=clock()
    if not now then return false end
    for id,peer in pairs(remembered) do
        if now>=peer.untilTime then remembered[id]=nil end
    end
    local id=key(name)
    if not remembered[id] then
        local count=0
        for _ in pairs(remembered) do count=count+1 end
        if count>=Sync.MAX_PEERS then return false end
    end
    remembered[id]={name=name,untilTime=now+PEER_LEASE}
    away[id]=nil -- heard from, so there
    nextScan=0
    return true
end
-- The guild notice: "this client shares scores". Sent a little after
-- entering the world, then every BEACON_SECONDS, and once soon after hearing
-- another client's (so a newcomer learns who is there without waiting).
local function beacon(now)
    if not beaconRegistered then discovery.guild="unavailable"; return end
    if read(IsInGuild)~=true then discovery.guild="no guild"; nextBeacon=nil; return end
    nextBeacon=nextBeacon or now+Sharing.BEACON_FIRST
    if now<nextBeacon then return end
    if not core or core.akNetworkOwner or core.akNetworkSending then return end
    local resultEnums=type(Enum)=="table" and Enum.SendAddonMessageResult
    local success=type(resultEnums)=="table" and read(function() return resultEnums.Success end)
    if type(success)~="number" then discovery.guild="unavailable"; return end
    core.akNetworkOwner,core.akNetworkSending=Sharing,Sharing
    local ok,result=pcall(C_ChatInfo.SendAddonMessageLogged,Sharing.BEACON_PREFIX,Sharing.BEACON_TEXT,"GUILD")
    if core.akNetworkSending==Sharing then core.akNetworkSending=nil end
    if core.akNetworkOwner==Sharing then core.akNetworkOwner=nil end
    if ok and plain(result) and result==success then
        lastBeacon,nextBeacon=now,now+Sharing.BEACON_SECONDS
        discovery.guild="announced"
    else
        nextBeacon=now+Sharing.BEACON_RETRY
        discovery.guild="refused"
    end
end
local function heardBeacon(sender,now)
    local name=H.NormalizeName(sender)
    local known=name and remembered[key(name)]
    -- One who had left starts afresh, so he is answered like a newcomer.
    known=known~=nil and now<known.untilTime and not away[key(name)]
    if not Sharing.RememberPeer(sender) then return end
    discovery.guild="heard"
    -- A newcomer is answered, so it learns who is here without waiting for
    -- the next regular notice: soon, but never within BEACON_REPLY of this
    -- client's last one. A known sender is not answered (no ping-pong).
    if not known then
        local soon=now+3+(#sender%7)
        if lastBeacon and soon<lastBeacon+Sharing.BEACON_REPLY then soon=lastBeacon+Sharing.BEACON_REPLY end
        if not nextBeacon or nextBeacon>soon then nextBeacon=soon end
    end
end
-- In one of the sources, whether or not he is there just now.
local function partner(id,now)
    local known=remembered[id]
    if known and now<known.untilTime then return true end
    if now<channelUntil then
        for _,peer in ipairs(channelPeers) do if key(peer)==id then return true end end
    end
    if now<groupUntil then
        for _,peer in ipairs(groupPeers) do if key(peer)==id then return true end end
    end
    return false
end
local function admitted(name,now)
    local id=key(name)
    return allowed[id]==true and not away[id] and partner(id,now)
end
local function markAway(id,now)
    away[id]={at=now,group=false}
    nextScan=0
end
-- This module's whispers to him that the server may still answer, oldest first.
local function unanswered(id,now)
    local times=whispered[id]
    while times and times[1] and now-times[1]>ANSWER_WAIT do table.remove(times,1) end
    if times and not times[1] then whispered[id],times=nil,nil end
    return times
end
-- The name in a line of the server's, by the client's own text for it, or nil.
local patterns={}
local function named(line,global)
    local text=_G[global]
    if not plain(text) or type(text)~="string" then return nil end
    if not patterns[text] then
        local found
        local pattern=text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]","%%%0")
        pattern,found=pattern:gsub("%%%%s","(.+)")
        if found==0 then pattern,found=pattern:gsub("%%%%1%%%$s","(.+)") end
        patterns[text]=found==1 and "^"..pattern.."$" or false
    end
    local name=patterns[text] and line:match(patterns[text])
    return name and H.NormalizeName(name:match("%[(.-)%]") or name) or nil
end
-- What the server says about someone who is not there: a partner named in it
-- is left alone from then on. -> true when the line is the answer to a
-- whisper of this module's own, which the player never wrote and need not see.
-- A line the player's own whisper brought back is his: it stays.
function Sharing.SystemLine(line,lineID)
    if not plain(line) or type(line)~="string" then return false end
    local now=read(GetTime)
    if type(now)~="number" then return false end
    if not plain(lineID) then lineID=nil end
    -- One line comes here from every chat window and from this module's own
    -- frame, all within one frame of the game: it is judged once.
    if lastLine and lastLine.line==line and lastLine.lineID==lineID and lastLine.at==now then
        return lastLine.own
    end
    local missing=named(line,"ERR_CHAT_PLAYER_NOT_FOUND_S")
    local name=missing or named(line,"ERR_FRIEND_OFFLINE_S")
    if not name then return false end
    local id=key(name)
    local times=missing and unanswered(id,now)
    local own=times~=nil
    if own then table.remove(times,1) end -- each whisper brings back one line
    if own or partner(id,now) then markAway(id,now) end
    lastLine={line=line,lineID=lineID,at=now,own=own}
    return own
end
local function nativeSend(peer,payload)
    if not unblocked() then return false end
    if not unchanged() then
        writable,problem=false,"Saved community scores changed; reload to continue"
        status=problem;return false
    end
    if type(peer)~="string" or not admitted(peer,lastNow) then return false end
    if not core or core.akNetworkOwner or core.akNetworkSending then return false end
    if #payload+#Sharing.PREFIX>158 then return false end
    local resultEnums=type(Enum)=="table" and Enum.SendAddonMessageResult
    local success=type(resultEnums)=="table" and read(function() return resultEnums.Success end)
    if type(success)~="number" then return false end
    -- Noted before the call: the answer could come within it.
    local id=key(peer)
    local times=unanswered(id,lastNow) or {}
    times[#times+1],whispered[id]=lastNow,times
    -- These transient markers prevent a reentrant race/probe arm during Send.
    core.akNetworkOwner,core.akNetworkSending=Sharing,Sharing
    local ok,result=pcall(C_ChatInfo.SendAddonMessageLogged,Sharing.PREFIX,payload,"WHISPER",peer)
    if core.akNetworkSending==Sharing then core.akNetworkSending=nil end
    if core.akNetworkOwner==Sharing then core.akNetworkOwner=nil end
    result=ok and plain(result) and type(result)=="number" and result or nil
    if result==success then return true end
    times[#times]=nil -- nothing was sent, so nothing is answered
    -- The client can know by itself that he is not there.
    if result and result==read(function() return resultEnums.TargetOffline end) then markAway(id,lastNow) end
    return false
end
function Sharing.Update()
    local now=clock()
    if not now then status="Score clock unavailable"; changed(); return end
    local ready,why=unblocked()
    if not ready then idleSince=nil; status=why; changed(); return end
    idleSince=idleSince or now
    if not activate(now) then changed(); return end
    if not prefixReady(now) then status="Score messaging unavailable"; changed(); return end
    if not Sharing.CHANNEL_DISCOVERY then leaveOldChannel(now) end
    beacon(now)
    discover(now)
    -- Leave two idle seconds after another lease before starting our own budget.
    if now-idleSince>=2 and now>=nextSend then
        nextSend=now+1
        Sync.update(engine,now,nativeSend)
    end
    persist()
    changed()
end
function Sharing.Message(prefix,payload,route,sender)
    if not engine or not world or not writable then return end
    if not plain(prefix) or not plain(payload) or not plain(route) or not plain(sender) then return end
    if prefix==Sharing.BEACON_PREFIX then
        if route=="GUILD" and payload==Sharing.BEACON_TEXT and type(sender)=="string" then
            local now=clock()
            if now then heardBeacon(sender,now) end
        end
        return
    end
    if prefix~=Sharing.PREFIX or route~="WHISPER" or type(payload)~="string" or #payload>Sync.MAX_BYTES then return end
    local name=H.NormalizeName(sender)
    local id=name and key(name)
    if not id or not (allowed[id] or away[id]) then return end
    if not unchanged(true) then
        writable,problem=false,"Saved community scores changed; reload to continue"
        changed();return
    end
    local now=clock()
    if not now then return end
    -- A partner who was away and speaks is back: taken up again at once.
    if away[id] and partner(id,now) then
        away[id]=nil;nextScan=0
        discover(now)
    end
    if not admitted(name,now) then return end
    local handled=Sync.receive(engine,name,payload,now)
    if handled then
        -- Renew only an already confirmed racing partner. A score packet can
        -- never introduce an arbitrary sender or extend a different source.
        local known=remembered[id]
        if known then known.untilTime=now+PEER_LEASE end
        persist()
        local view=Sync.view(engine)
        if (view.connected or 0)>0 then status=connectionStatus(view) end
        changed()
    end
end
local function publish(record, priorPersonal)
    local now=clock()
    if not now or not activate(now,priorPersonal,
        priorPersonal and type(record)=="table" and record.playerName or nil)
        or not unchanged() then return nil end
    local ok,placement=pcall(Sync.publish,engine,record,now)
    if not ok or not persist() then return nil end
    changed()
    if type(placement)~="table" then return nil end
    local board=H.BoardKey(record)
    local stamp=board..":"..record.totalTicks..":"..record.finishedAt..":"..record.playerName
    if notified[board]==stamp then return nil end
    notified[board]=stamp
    local message
    if placement.rank==1 and placement.previousRank and placement.previousRank>1 then
        message="New #1 in known shared scores!"
    elseif placement.enteredTier==3 then
        message="Top 3 in known shared scores! #"..placement.rank
    elseif placement.enteredTier==10 then
        message="Top 10 in known shared scores! #"..placement.rank
    end
    if message and DEFAULT_CHAT_FRAME and type(DEFAULT_CHAT_FRAME.AddMessage)=="function" then
        pcall(DEFAULT_CHAT_FRAME.AddMessage,DEFAULT_CHAT_FRAME,"|cffffd100Azeroth Kart: "..message.."|r")
    end
    -- Preserve the exact finish transaction's placement for presentation.
    -- A later cache scan or equal-time row cannot identify this finisher.
    local detached={}
    for _,key in ipairs({"rank","previousRank","tier","enteredTier","knownPlayers","scope"}) do
        detached[key]=placement[key]
    end
    return message,detached
end
function Sharing.Publish(record, priorPersonal)
    if announcing then return nil end
    announcing=true
    local ok,notice,placement=pcall(publish,record,priorPersonal)
    announcing=false
    if ok then return notice,placement end
end
function Sharing.GetView(trackId)
    if not engine then return nil end
    local context=byTrack[trackId]
    local course=AK.Courses.get(trackId)
    -- A finished course the exchange does not carry has no shared board:
    -- its own saved one is the one to show (SoloRecords.GetView).
    if not context and course and not course.soon and not Sync.Carries(trackId) then return nil end
    local view=Sync.view(engine)
    return {scope="community",publication=status,writable=writable and unchanged(),
        problem=problem,trackId=trackId,trackName=course and course.name or "Unknown track",
        context=context,rows=context and H.View(Sync.snapshot(engine),context) or {},
        peers=view.peers or 0,connected=view.connected or 0,queued=view.queued or 0,
        received=view.received or 0,lastReceived=view.lastReceived,
        discovery={channel=discovery.channel,group=discovery.group,remembered=discovery.remembered,
            guild=discovery.guild,away=discovery.away}}
end
function Sharing.Report()
    local view=engine and Sync.view(engine) or {}
    local message=("Azeroth Kart scores: %s | discovered=%d connected=%d queued=%d received=%d")
        :format(status,view.peers or 0,view.connected or 0,view.queued or 0,view.received or 0)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(message) else print(message) end
    local details=("Azeroth Kart scores: discovery guild=%s group=%s remembered=%d away=%d channel=%s")
        :format(tostring(discovery.guild),tostring(discovery.group),discovery.remembered,discovery.away,
            tostring(discovery.channel))
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(details) else print(details) end
end
function Sharing.Init(coreFrame)
    core=coreFrame
    root=AzerothKartDB
    source=nil
    if type(root)=="table" then source=root.communityScores end
    expected,writable,problem=H.Load(source)
    if type(root)~="table" or root.schemaVersion~=1 then writable=false; problem="Saved data version unavailable" end
    buildContexts()
    frame=CreateFrame("Frame")
    local events={"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT",
        "CHAT_MSG_ADDON_LOGGED","CHANNEL_ROSTER_UPDATE","CHANNEL_UI_UPDATE","CHAT_MSG_CHANNEL_NOTICE",
        "GROUP_ROSTER_UPDATE","CHANNEL_LEFT"}
    for _,event in ipairs(events) do
        local ok,result=pcall(frame.RegisterEvent,frame,event)
        if not ok or not plain(result) or result==false then
            writable=false;problem="Score events unavailable"
        end
    end
    -- The server's lines about people who have left. Without them the
    -- partners' own silence still slows the whispers down (ScoreSync).
    pcall(frame.RegisterEvent,frame,"CHAT_MSG_SYSTEM")
    local add=type(ChatFrameUtil)=="table" and ChatFrameUtil.AddMessageEventFilter
        or ChatFrame_AddMessageEventFilter
    if type(add)=="function" then
        pcall(add,"CHAT_MSG_SYSTEM",function(_,_,line,...)
            local ok,own=pcall(Sharing.SystemLine,line,(select(10,...)))
            return ok and own==true
        end)
    end
    frame:SetScript("OnEvent",function(_,event,...)
        if event=="PLAYER_ENTERING_WORLD" then
            world=true;nextScan,nextJoin=0,0;idleSince=nil
            leaveChecks,nextLeaveCheck,nextBeacon=0,0,nil
            Sharing.Update()
        elseif event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_LOGOUT" then
            world=false;idleSince=nil;allowed={};channelPeers,groupPeers={},{};channelUntil,groupUntil=0,0
            status="Sharing paused outside world";changed()
        elseif event=="CHAT_MSG_ADDON_LOGGED" then Sharing.Message(...)
        elseif event=="CHAT_MSG_SYSTEM" then
            local line=...
            Sharing.SystemLine(line,(select(11,...)))
        elseif event=="GROUP_ROSTER_UPDATE" then
            -- An event can arrive before its rows. Only a complete snapshot
            -- replaces membership; pending data retains the bounded lease.
            if world and engine then
                local now=clock()
                if now then refreshGroup(now,AK.SoloRecords.PlayerName()) end
            end
            nextScan=0
        elseif event=="CHANNEL_LEFT" then
            local _,name=...
            if plain(name) and type(name)=="string" and key(name)==key(Sharing.CHANNEL) then
                channelPeers,channelUntil={},0;nextScan=0
            end
        else nextScan=math.min(nextScan,(lastNow or 0)+1) end
    end)
    local elapsedTotal=0
    frame:SetScript("OnUpdate",function(_,elapsed)
        if not world then return end
        elapsedTotal=elapsedTotal+elapsed
        if elapsedTotal<0.25 then return end
        elapsedTotal=0
        Sharing.Update()
    end)
end
return Sharing
