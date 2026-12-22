-- Front-end checks (Menu.lua) against a Lua-only widget mock. This is NOT proof
-- of the client's templates, fonts, layout or input safety; the actual client
-- check is in docs/art/ui/front-end.md.
-- The addon's files, in the TOC's order, as the client loads them.
local namespaceNames = {}
for line in io.lines("addon/AzerothKart/AzerothKart_Camelot.toc") do
    local name = line:match("^%s*([%w_]+)%.lua%s*$")
    if name then namespaceNames[#namespaceNames + 1] = name end
end
assert(namespaceNames[1] == "Track" and namespaceNames[#namespaceNames] == "Core", "TOC load order read")
local globalNames = {"CreateFrame", "UIParent", "InCombatLockdown", "GetCurrentKeyBoardFocus",
    "IsGameWindowFocused", "GetBuildInfo", "GetFramerate", "GetTime", "debugprofilestop",
    "DEFAULT_CHAT_FRAME", "C_AddOns", "SlashCmdList", "SLASH_AZEROTHKART1", "SLASH_AZEROTHKART2", "SLASH_AZEROTHKART3",
    "AzerothKart", "AzerothKartDB", "print", "PlaySound", "SOUNDKIT", "UISpecialFrames",
    "Minimap", "GameTooltip", "GetCursorPosition", "GetMinimapShape"}

local function withMock(savedDB, test, prepare)
    local previous = {}
    for index,name in ipairs(globalNames) do previous[index] = {name=name, value=_G[name]} end
    local env = {frames={}, counts={frames=0, textures=0, fontStrings=0}, output={}, focus=nil,
        textureModes={}, textureCalls=0, children={}, combat=false}
    local methods = {}
    local function object(kind)
        env.counts[kind] = env.counts[kind] + 1
        return setmetatable({scripts={}, events={}, shown=true, enabled=true}, {
            __index=function(_, key) return methods[key] or function() end end})
    end
    function methods:SetScript(name, callback) self.scripts[name] = callback end
    function methods:RegisterEvent(event) self.events[event] = true end
    function methods:UnregisterEvent(event) self.events[event] = nil end
    function methods:IsShown() return self.shown end
    local function cascade(frame, script)
        for _,child in ipairs(env.children[frame] or {}) do
            if child.shown then
                if child.scripts[script] then child.scripts[script](child) end
                cascade(child, script)
            end
        end
    end
    env.cascade = cascade
    function methods:Show()
        if self.shown then return end
        self.shown = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
        cascade(self, "OnShow")
    end
    function methods:Hide()
        if not self.shown then return end
        self.shown = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
        cascade(self, "OnHide")
    end
    -- Alt+Z: the parent hides and returns; the window's own flag stays shown.
    function env.parentToggle(frame)
        for _,script in ipairs({"OnHide", "OnShow"}) do
            if frame.scripts[script] then frame.scripts[script](frame) end
            cascade(frame, script)
        end
    end
    function methods:Enable() self.enabled = true end
    function methods:Disable() self.enabled = false end
    function methods:IsEnabled() return self.enabled end
    function methods:SetText(text) self.text = text end
    function methods:GetText() return self.text end
    function methods:SetFocus() env.focus = self end
    function methods:ClearFocus() if env.focus == self then env.focus = nil end end
    function methods:SetSize(width, height) self.width, self.height = width, height end
    function methods:SetPoint(...) self.point = {...} end
    function methods:SetTexture(path)
        env.textureCalls = env.textureCalls + 1
        local mode = env.textureModes[path]
        if mode == "false" then return false end
        if mode == "throws" then error("mock texture refuses") end
        self.texturePath = path
        return true
    end
    function methods:SetTexCoord(...) self.texCoords = {...} end
    function methods:SetRotation(value) self.rotation = value end
    function methods:SetVertexColor(...) self.vertexColor = {...} end
    function methods:SetColorTexture(...) self.color = {...} end
    function methods:SetTextColor(...) self.textColor = {...} end
    function methods:SetScale(value) self.scale = value end
    function methods:SetChecked(value) self.checked = value end
    function methods:LockHighlight() self.locked = true end
    function methods:UnlockHighlight() self.locked = false end
    function methods:SetFrameLevel(level) self.level = level end
    function methods:GetFrameLevel() return rawget(self, "level") or 1 end
    function methods:GetName() return rawget(self, "name") end
    function methods:GetChecked() return rawget(self, "checked") end
    function methods:CreateTexture(_, layer)
        local item = object("textures")
        item.parent, item.layer = self, layer
        return item
    end
    function methods:CreateFontString() local item = object("fontStrings"); item.parent = self; return item end
    _G.CreateFrame = function(kind, name, parent, template)
        if env.refuseTemplate and template == env.refuseTemplate then error("mock template missing") end
        local frame = object("frames")
        frame.kind, frame.name, frame.parent, frame.template = kind, name, parent, template
        env.frames[#env.frames + 1] = frame
        if parent then
            env.children[parent] = env.children[parent] or {}
            table.insert(env.children[parent], frame)
        end
        return frame
    end
    _G.UIParent = {}
    _G.InCombatLockdown = function() return env.combat end
    _G.GetCurrentKeyBoardFocus = function() return env.focus end
    _G.IsGameWindowFocused = function() return true end
    _G.GetBuildInfo = function() return "mock", "0", "test", 16001 end
    _G.GetFramerate = function() return 60 end
    _G.GetTime = function() return 0 end
    _G.debugprofilestop = function() return 0 end
    _G.DEFAULT_CHAT_FRAME = {AddMessage=function(_, text) env.output[#env.output + 1] = tostring(text) end}
    _G.SlashCmdList, _G.C_AddOns, _G.AzerothKart = {}, nil, nil
    _G.print = function() end
    _G.AzerothKartDB = savedDB
    env.sounds = {}
    _G.SOUNDKIT = {IG_MAINMENU_OPTION=852, IG_MAINMENU_OPEN=850, IG_MAINMENU_OPTION_CHECKBOX_ON=856,
        IG_MAINMENU_OPTION_CHECKBOX_OFF=857, UI_BATTLEGROUND_COUNTDOWN_TIMER=25477,
        UI_BATTLEGROUND_COUNTDOWN_FINISHED=25478, LFG_REWARDS=17316, IG_QUEST_LIST_COMPLETE=878,
        UI_EPICLOOT_TOAST=31578, MAP_PING=3175}
    _G.PlaySound = function(kit) env.sounds[#env.sounds + 1] = kit end
    _G.UISpecialFrames = {}
    -- The minimap (140 x 140, its centre at 1000, 600 on a screen of scale 1)
    -- and the tooltip, as far as the minimap button uses them.
    local minimap = setmetatable({scripts={}, events={}, shown=true, enabled=true}, { -- the client's, not counted
        __index=function(_, key) return methods[key] or function() end end})
    function minimap.GetWidth() return 140 end
    function minimap.GetHeight() return 140 end
    function minimap.GetCenter() return env.minimapCentre[1], env.minimapCentre[2] end
    function minimap.GetEffectiveScale() return env.minimapScale end
    env.minimapCentre, env.minimapScale, env.cursor = {1000, 600}, 1, {0, 0}
    _G.Minimap = minimap
    _G.GetCursorPosition = function() return env.cursor[1], env.cursor[2] end
    _G.GetMinimapShape = nil
    env.tooltip = {lines={}, shown=false}
    _G.GameTooltip = {
        SetOwner=function(_, owner, anchor) env.tooltip.owner, env.tooltip.anchor, env.tooltip.lines = owner, anchor, {} end,
        SetText=function(_, text) env.tooltip.lines = {text} end,
        AddLine=function(_, text) table.insert(env.tooltip.lines, text) end,
        Show=function() env.tooltip.shown = true end,
        Hide=function() env.tooltip.shown = false end}
    local ok, err = pcall(function()
        local namespace = {}
        for _,name in ipairs(namespaceNames) do
            assert(loadfile("addon/AzerothKart/" .. name .. ".lua"))("AzerothKart", namespace)
        end
        env.namespace = namespace
        if prepare then prepare(env, namespace) end
        for _,frame in ipairs(env.frames) do
            if frame.events.ADDON_LOADED and frame.scripts.OnEvent then
                frame.scripts.OnEvent(frame, "ADDON_LOADED", "AzerothKart")
            end
        end
        test(env, namespace.UI, namespace.Menu, namespace)
    end)
    for _,entry in ipairs(previous) do _G[entry.name] = entry.value end
    assert(ok, err)
end

local function click(button) assert(button.scripts.OnClick, "button has a click handler"); button.scripts.OnClick(button) end
local function find(env, parent, text)
    for _,frame in ipairs(env.frames) do
        if frame.text == text and (not parent or frame.parent == parent) then return frame end
    end
    error("no control labelled " .. text)
end
local function counts(env)
    local copy = {}
    for key,value in pairs(env.counts) do copy[key] = value end
    return copy
end
local function sameCounts(env, before, label)
    for key,value in pairs(before) do assert(env.counts[key] == value, label .. ": allocated " .. key) end
end
local function visible(region)
    local walk = region
    while walk do
        if rawget(walk, "shown") == false then return false end
        walk = rawget(walk, "parent")
    end
    return true
end

-- Pure helpers ----------------------------------------------------------------
withMock(nil, function(_, _, Menu, AK)
    local f = Menu.formatTime
    assert(f(0) == "0:00.00" and f(62.345) == "1:02.35" and f(9.96, 1) == "0:10.0" and f(3600) == "60:00.00",
        "times read minutes, seconds and hundredths (or tenths)")
    assert(f(nil) == "--" and f(-1) == "--" and f(0 / 0) == "--" and f(math.huge) == "--",
        "missing or impossible times show a dash")
    local defaults = Menu.readPreferences(nil)
    assert(defaults.track == nil and defaults.kart == nil and defaults.effects == true and
           defaults.devInfo == false and defaults.scale == 1, "no saved data gives the defaults")
    assert(defaults.minimap == true and defaults.minimapAngle == nil, "the minimap button is on, in its default place")
    local saved = Menu.readPreferences({preferences={track="mirage_raceway", kart="gyrocopter",
        effects=false, devInfo=true, scale=1.1}})
    assert(saved.track == "mirage_raceway" and saved.kart == "gyrocopter" and saved.effects == false and
           saved.devInfo == true and saved.scale == 1.1, "valid saved choices are kept")
    local junk = Menu.readPreferences({preferences={track="moon", kart=12, effects="yes", devInfo=1, scale=7}})
    assert(junk.track == nil and junk.kart == nil and junk.effects == true and junk.devInfo == false and
           junk.scale == 1, "unknown ids, types and sizes fall back to defaults")
    assert(Menu.readPreferences({preferences="broken"}).scale == 1, "a non-table record is ignored")
    local placed = Menu.readPreferences({preferences={minimap=false, minimapAngle=-90}})
    assert(placed.minimap == false and placed.minimapAngle == 270, "a hidden button and its place are kept")
    for _,value in ipairs({"west", 0 / 0, math.huge, -math.huge, true}) do
        assert(Menu.readPreferences({preferences={minimap="no", minimapAngle=value}}).minimapAngle == nil,
            "an impossible place is ignored: " .. tostring(value))
    end
    assert(Menu.readPreferences({preferences={minimap="no"}}).minimap == true, "a non-boolean leaves the button on")
    assert(Menu.minimapAngle(359.97) == 0 and Menu.minimapAngle(725.04) == 5 and Menu.minimapAngle(12.34) == 12.3,
        "places wrap round and keep a tenth of a degree")
    local _, blankWritable = Menu.readPreferences(nil)
    local _, futureRootWritable = Menu.readPreferences({schemaVersion=777, preferences={version=1}})
    assert(blankWritable and not futureRootWritable, "blank defaults are writable but a future root is read-only")

    assert(table.concat(Menu.RULES," "):find("active boost keeps road speed on Arathi grass",1,true),
        "How to Play preserves Arathi's boost-on-grass exception")
    local Physics = AK.Physics
    local lap, time, best = Menu.raceLines(nil, {bestLapTicks=nil})
    assert(lap == "LAP 1/3" and time == "0:00.0" and best == "BEST --", "before a run: lap one, zero clock")
    local running = {status="running", targetLaps=3, totalTicks=754,
        laps={completedLaps=1, bestLapTicks=600}}
    lap, time, best = Menu.raceLines(running, running.laps)
    assert(lap == "LAP 2/3" and time == "0:12.6" and best == "BEST 0:10.00",
        "a running clock shows tenths and the lap in progress: " .. time)
    local finished = {status="finished", targetLaps=3, totalTicks=1830,
        laps={completedLaps=3, bestLapTicks=590}}
    lap, time = Menu.raceLines(finished, finished.laps)
    assert(lap == "FINISHED" and time == "0:30.50", "a finished run shows hundredths")
    assert(Physics.FIXED_DT == 1 / 60, "times use the fixed simulation step")

    -- Lobby copy maps copied PeerSession views; capabilities come only from them.
    local soon = Menu.lobbyPresentation(nil)
    assert(not soon.available and not soon.host and not soon.join and not soon.ready and not soon.start
        and not soon.leave, "without a session bridge every lobby control stays disabled")
    local Session, Protocol = AK.PeerSession, AK.RaceProtocol
    local function options(role)
        return {role=role, peer=role == "host" and "Birch Vale" or "Amber Stone", session="ABC123",
            physicsVersion=7, trackVersions={mirage_raceway=1}, laps=3}
    end
    local host = assert(Session.new(options("host"), 0, Protocol))
    local copy = Menu.lobbyPresentation(Session.view(host))
    assert(copy.available and copy.host and not copy.join and not copy.ready and not copy.start and copy.leave
        and copy.title == "Hosting" and copy.status == "Pick a track, then invite your friend.",
        "an idle host may invite and leave")
    assert(Session.invite(host, 0, "mirage_raceway"))
    local payload
    Session.update(host, 0.5, function(message) payload = message; return "accepted" end)
    copy = Menu.lobbyPresentation(Session.view(host))
    assert(not copy.host and copy.status:find("Sending invite", 1, true) and copy.status:find("1 of 3", 1, true),
        "a pending invite shows its attempt and cannot be repeated: " .. copy.status)
    local guest = assert(Session.new(options("guest"), 0, Protocol))
    copy = Menu.lobbyPresentation(Session.view(guest))
    assert(copy.title == "Joining" and copy.status == "Waiting for Amber Stone to invite you." and not copy.join,
        "a listening guest waits for the named host")
    assert(Session.receive(guest, 0.6, Protocol.PREFIX, payload, "WHISPER", "Amber Stone"))
    copy = Menu.lobbyPresentation(Session.view(guest))
    assert(copy.join and copy.status == "Amber Stone invited you to race. Join to enter the lobby."
        and copy.friend == "Amber Stone (not joined)", "an invited guest may join")
    assert(Session.cancel(guest, 1, "left", false))
    copy = Menu.lobbyPresentation(Session.view(guest))
    assert(copy.status == "You left the session." and not copy.join and not copy.leave and copy.friend == "Open slot",
        "a closed session explains itself and offers nothing")
    copy = Menu.lobbyPresentation({phase="lobby", role="guest", peer="Amber Stone", localReady=true,
        localReadyConfirmed=false, peerReady=true, canSetReady=true, canLeave=true})
    assert(copy.ready and copy.readyLabel == "Not ready" and copy.you == "Ready (sending)" and
           copy.friendReady == "Ready" and copy.friend == "Amber Stone" and not copy.start,
        "lobby readiness and its unconfirmed send are visible")
    copy = Menu.lobbyPresentation({phase="closed", role="host", peer="Birch Vale", reason="peer_combat"})
    assert(copy.status == "Birch Vale entered combat.", "peer reasons name the peer")
    assert(Menu.lobbyPresentation({phase="warp", canInvite=true}).available == false,
        "an unknown phase is not presented as a working session")
end)

-- Creation, the main menu and the object budget -------------------------------
withMock({schemaVersion=1, custom={keep=true}}, function(env, UI, Menu)
    assert(not Menu.disabled and Menu.root and UI.window, "the front end builds with the window")
    -- Bootstrap, the single background score receiver and the minimap button
    -- (its disc, kart and ring) are outside UI's pool.
    assert(UI.objects.frames + 3 == env.counts.frames and UI.objects.textures + 3 == env.counts.textures and
           UI.objects.fontStrings == env.counts.fontStrings,
        ("every created object is counted: %d/%d/%d against %d/%d/%d"):format(UI.objects.frames,
            UI.objects.textures, UI.objects.fontStrings, env.counts.frames, env.counts.textures,
            env.counts.fontStrings))
    -- Eight pooled gate strips. The track screen's and the highscores' track
    -- lists are pooled, the same for any catalogue: each has four cup tabs, a
    -- list card, two page buttons, nine rows (a button with its background,
    -- highlight and thumbnail textures and its name, summary and tag labels)
    -- and a page label; the tabs' glow is a texture. The kart screen's fifteen
    -- pooled portrait tiles each have a button, edge, sand, highlight and icon
    -- textures and a fallback name label, plus two page buttons and a label.
    -- The highscores board is a card; Credits is a dialog with eight labels
    -- and a Back button, reached by How to Play's Credits button.
    -- The lobby adds two EditBoxes and Listen/track buttons.
    -- The gates' kit adds 19 textures (a checkered band, two light pools,
    -- two posts for each of the eight gate strips); the race overlay's gate
    -- toast a plate and two labels.
    -- The observational remote kart adds one texture and one font string.
    -- Saved highscores add six frames and 52 labels, including the results notice.
    -- The player's kart outline adds a texture, its Settings check a button and two labels.
    -- The minimap button's Settings check adds a button and two labels (the
    -- button itself hangs on the minimap, outside this count).
    -- A fifth cup (the Road to Hyjal) adds its tab to both track lists.
    -- The kart screen's four handling bars add two textures (empty, full) and a label each.
    -- The race screens add the HUD's place (two labels), the friend's name tag
    -- (one label), and to the results a Highscores button, a sunburst, a medal
    -- and twelve confetti pieces (14 textures), a banner, its line, the wreath's
    -- rank and the two racers' rows (two labels each).
    -- A two-floor course's four pooled roofs and its guiding arrow, a tiled
    -- course's thirty-nine pooled tiles and a zone run's twenty-four canopy
    -- pieces are created with the window (hidden on every other course).
    -- Party races: seven pooled racers (a kart and a name tag each), the lobby
    -- screen (a card, nine buttons, 32 labels) and six more result rows; its
    -- track and kart tiles (two buttons with a ground, a highlight and a
    -- picture each, a plate under the kart's, and three labels each) and the
    -- two lines of each of three listed rooms.
    assert(UI.objects.frames == 137 and UI.objects.textures == 307 and UI.objects.fontStrings == 297,
        ("explicit budget 137/307/297, got %d/%d/%d"):format(UI.objects.frames, UI.objects.textures,
            UI.objects.fontStrings))
    assert(AzerothKartDB.preferences == nil, "creation saves nothing")
    local before = counts(env)
    local state, track, kart = UI.state, UI.trackId, UI.kartId
    UI.Toggle()
    assert(UI.window:IsShown() and Menu.screen == "home" and Menu.root:IsShown() and
           Menu.screens.home:IsShown(), "opening the window shows the main menu")
    for _,button in ipairs({UI.startButton, UI.stopButton, UI.trackButton, UI.kartButton, UI.probeButton,
        Menu.view.mainMenu}) do
        assert(not button:IsShown(), "the race bar hides behind the menus")
    end
    local labels = {}
    for _,button in ipairs(Menu.view.homeButtons) do labels[#labels + 1] = button.text end
    -- Plain "Multiplayer", whichever backends are wired: no "soon" or "experimental" tag.
    assert(table.concat(labels, ",") == "Single Player,Multiplayer,Garage,How to Play,Settings,Highscores",
        "the main menu offers clear choices: " .. table.concat(labels, ","))
    for _,screen in ipairs({"multiplayer", "party", "help", "settings", "garage", "tracks", "karts", "highscores", "home"}) do
        Menu.Show(screen)
        assert(Menu.screen == screen and Menu.screens[screen]:IsShown(), screen .. " shows")
        local shown, seen = 0, {}
        for _,box in pairs(Menu.screens) do -- the garage reuses the kart dialog
            if box:IsShown() and not seen[box] then shown = shown + 1 end
            seen[box] = true
        end
        assert(shown == 1, screen .. " shows one dialog at a time")
    end
    assert(UI.state == state and UI.trackId == track and UI.kartId == kart and UI.race == nil and not UI.active,
        "browsing menus never touches the run, track or kart")
    sameCounts(env, before, "menu navigation")
    assert(AzerothKartDB.custom.keep == true and AzerothKartDB.schemaVersion == 1 and AzerothKartDB.preferences == nil,
        "browsing saves nothing and other saved fields stay intact")
end)

-- Saved highscores are a pooled, read-only view; browsing cannot select a track.
withMock({schemaVersion=1, custom={keep=true}}, function(env, UI, Menu, AK)
    UI.Toggle() -- initialize the default scenery before isolating board browsing
    local before, selected, state = counts(env), UI.trackId, UI.state
    local db, rows, reads, requested = AzerothKartDB, {}, 0, {}
    for index=1,25 do
        rows[index] = {playerName="Racer " .. index, totalTicks=3600 + index,
            finishedAt=1700000000 + index, kartId="steam_tank"}
    end
    rows[1].playerName = "Pipe|Name"
    AK.SoloRecords = {
        GetView=function(id)
            reads = reads + 1; requested[#requested + 1] = id
            return {scope="local", publication="Global publishing pending", writable=true,
                unshared=id == "winterspring" or id == "felwood" or id == "mount_hyjal",
                rows=rows, trackId=id, lastResult={message="Saved on this computer."}}
        end,
        FormatTime=function(ticks) return "T" .. ticks end,
        FormatDate=function(epoch) return "D" .. epoch end,
    }
    local select = UI.SelectTrack
    UI.SelectTrack = function() error("highscore browsing must not select a driving track") end
    assert(reads == 0, "opening the home menu does not read or sort scores")
    click(Menu.view.homeButtons[6])
    assert(Menu.screen == "highscores" and reads == 1 and requested[1] == selected,
        "Highscores opens the current track's saved board on explicit request")
    assert(Menu.view.highscoreScope.text == "Local cache | Global publishing pending" and
        Menu.view.highscorePage.text == "Page 1 / 3" and not Menu.view.highscorePrevious.enabled and
        Menu.view.highscoreNext.enabled, "local scope, pending publication and bounded pages are explicit")
    local first = Menu.view.highscoreRows[1]
    assert(#Menu.view.highscoreRows == 10 and first.rank.text == "1" and first.name.text == "Pipe||Name" and
        first.total.text == "T3601" and first.date.text == "D1700000001",
        "ten pooled rows show escaped names, full totals and UTC dates from the backend")
    for _=1,20 do Menu.Sync(); UI.OnUpdate(1 / 60) end
    assert(reads == 1, "frame updates and menu sync never query or sort records")
    click(Menu.view.highscoreNext)
    assert(reads == 2 and Menu.view.highscoreRows[1].rank.text == "11" and Menu.view.highscorePage.text == "Page 2 / 3",
        "Next refreshes the second bounded page")
    click(Menu.view.highscoreNext)
    assert(Menu.view.highscoreRows[1].rank.text == "21" and Menu.view.highscoreRows[5].name.text == "Racer 25" and
        Menu.view.highscoreRows[6].name.text == "" and not Menu.view.highscoreNext.enabled,
        "the last page clears unused rows and disables Next")
    click(Menu.view.highscorePrevious)
    assert(Menu.view.highscorePage.text == "Page 2 / 3", "Previous returns one page")
    click(Menu.TrackRow("stormwind_city"))
    assert(Menu.highscorePage == 1 and requested[#requested] == "stormwind_city" and UI.trackId == selected
        and Menu.view.highscoreTitle.text == "Stormwind City Circuit",
        "choosing a board from the list resets only its page and leaves the driving track alone")
    -- A course whose times are not exchanged yet says where its board is kept.
    click(Menu.view.boardList.tabs.hyjal); click(Menu.TrackRow("felwood"))
    assert(requested[#requested] == "felwood" and Menu.view.highscoreTitle.text == "Felwood"
        and Menu.view.highscoreScope.text == "Saved on this computer | Not shared with other players yet"
        and Menu.view.highscoreScope.text == Menu.UNSHARED_SCOPE and Menu.view.highscoreRows[1].name.text == "Pipe||Name",
        "an unshared course's board is the saved one, and says so")
    for id,name in pairs({winterspring="Winterspring", mount_hyjal="Mount Hyjal"}) do
        click(Menu.TrackRow(id))
        assert(requested[#requested] == id and Menu.view.highscoreTitle.text == name
            and Menu.view.highscoreScope.text == Menu.UNSHARED_SCOPE, "and so does " .. name .. ", of its cup")
    end
    click(Menu.view.boardList.tabs.capital); click(Menu.TrackRow("stormwind_city"))
    assert(Menu.view.highscoreScope.text == "Local cache | Global publishing pending", "and only those courses'")
    click(find(env, Menu.screens.highscores, "Back")); click(Menu.view.homeButtons[6])
    assert(Menu.screen == "highscores" and requested[#requested] == selected and Menu.highscorePage == 1,
        "reopening uses the current driving track without changing it")
    assert(UI.state == state and UI.race == nil and not UI.active and AzerothKartDB == db and
        AzerothKartDB.custom.keep and AzerothKartDB.preferences == nil and rows[1].playerName == "Pipe|Name",
        "browsing preserves physics, saved preferences and borrowed rows")
    UI.SelectTrack = select
    sameCounts(env, before, "highscore pages, track browsing and revisit")
end)

withMock({schemaVersion=1, highscores={version=99, future="keep"}}, function(env, UI, Menu, AK)
    local saved, before = AzerothKartDB.highscores, counts(env)
    AK.SoloRecords = {GetView=function()
        return {scope="local", writable=false, problem="future_schema", rows={}}
    end}
    UI.Toggle(); click(Menu.view.homeButtons[6])
    assert(Menu.view.highscoreStatus.text == "Saved records are read-only in this build." and
        Menu.view.highscoreEmpty.text == "Saved records cannot be displayed in this build." and
        not Menu.view.highscoreNext.enabled and not Menu.view.highscorePrevious.enabled,
        "an unknown future store remains read-only with no fake ranking")
    assert(AzerothKartDB.highscores == saved and saved.version == 99 and saved.future == "keep",
        "the board never rewrites unknown saved versions")
    AK.SoloRecords = nil
    Menu.Show("home"); Menu.Show("highscores")
    assert(Menu.view.highscoreEmpty.text == "Saved records unavailable.", "missing backend has a graceful empty state")
    AK.SoloRecords = {GetView=function() error("unavailable") end}
    click(Menu.TrackRow("stormwind_city"))
    assert(Menu.view.highscoreEmpty.text == "Saved records unavailable.", "a refused backend cannot break the menu")
    UI.scoreResult = {message="Solo time saved. Global publishing pending."}
    Menu.OnResults()
    assert(Menu.view.resultScore.text == UI.scoreResult.message, "results show the preallocated save notice")
    UI.scoreResult = nil; Menu.OnResults()
    assert(Menu.view.resultScore.text == "", "a later run cannot retain the previous result's save notice")
    sameCounts(env, before, "unknown, absent and refused score backends and result notice")
end)

-- Single Player: track, kart, race, results and back to the menu -------------
withMock({schemaVersion=1}, function(env, UI, Menu)
    UI.Toggle()
    local before = counts(env)
    click(Menu.view.homeButtons[1])
    assert(Menu.screen == "tracks" and Menu.view.trackStep:IsShown(), "Single Player starts with the track")
    click(Menu.TrackRow("mirage_raceway"))
    assert(UI.trackId == "mirage_raceway" and AzerothKartDB.preferences.track == "mirage_raceway",
        "choosing a track selects and remembers it")
    assert(Menu.view.trackPreview.texturePath == Menu.PREVIEW_PATH and
           Menu.view.trackPreview.texCoords[2] == 0.5, "the preview shows the chosen track's cell")
    click(Menu.view.trackNext)
    assert(Menu.screen == "karts" and Menu.view.race.text == "Race!", "Next leads to the kart choice")
    click(Menu.KartTile("steam_tank"))
    assert(UI.kartId == "steam_tank" and AzerothKartDB.preferences.kart == "steam_tank" and
           Menu.view.stage.texturePath == UI.kartSprite.path, "choosing a kart selects, previews and remembers it")
    local stage, turntable = Menu.view.stage, Menu.view.stageFrame0
    local first = stage.texCoords[1] .. "," .. stage.texCoords[3]
    turntable.scripts.OnUpdate(turntable, 0.5)
    assert(stage.texCoords[1] .. "," .. stage.texCoords[3] ~= first, "the garage turntable spins the sheet")
    env.focus = {}
    click(Menu.view.race)
    assert(not UI.active and Menu.screen == "karts" and UI.status.text:find("Close text input", 1, true),
        "a refused start keeps the menu and explains why")
    env.focus = nil
    click(Menu.view.race)
    assert(UI.active and UI.race.status == "countdown" and not Menu.root:IsShown() and Menu.screen == nil,
        "Race! starts a countdown and uncovers the track")
    assert(UI.stopButton:IsShown() and not UI.startButton:IsShown() and not UI.trackButton:IsShown() and
           Menu.view.capture:IsShown(), "while racing only Stop shows, with the capture notice")
    assert(Menu.view.lap.text == "LAP 1/3" and Menu.view.time.text == "0:00.0", "the countdown shows lap one")
    for _ = 1, 180 + 90 do UI.OnUpdate(1 / 60) end
    assert(UI.race.status == "running" and Menu.view.time.text == "0:01.5", "the race clock runs: " ..
        tostring(Menu.view.time.text))
    Menu.Show("home")
    assert(Menu.screen == nil and not Menu.root:IsShown(), "no menu can cover a live run")
    click(UI.stopButton)
    assert(not UI.active and UI.summary:IsShown() and Menu.screen == nil, "Stop shows the results")
    assert(not UI.startButton:IsShown() and not UI.stopButton:IsShown() and not Menu.view.capture:IsShown(),
        "the results dialog owns the choices")
    assert(Menu.view.resultLine.text:find("Mirage Raceway", 1, true) and
           Menu.view.resultLine.text:find("Steam Tank", 1, true), "results name the track and kart")
    click(find(env, UI.summary, "Main Menu"))
    assert(Menu.screen == "home" and not UI.summary:IsShown() and UI.dismissedSummaryRace == UI.race,
        "Main Menu dismisses the results and returns home")
    UI.Toggle(); UI.Toggle()
    assert(Menu.screen == "home" and not UI.summary:IsShown(), "dismissed results do not come back on reopen")
    sameCounts(env, before, "a full single-player round")
end)

-- Results paths, the track view and remembered lap times -----------------------
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle()
    local Track = UI.track
    click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    for _ = 1, 180 do UI.OnUpdate(1 / 60) end
    local function cross(index, wait)
        for _ = 1, wait do UI.OnUpdate(1 / 60) end
        local gate = Track.gates[index]
        UI.state.x = (gate.ax + gate.bx) / 2 - gate.nx
        UI.state.y = (gate.ay + gate.by) / 2 - gate.ny
        UI.state.heading = gate.nx == 1 and 0 or gate.nx == -1 and math.pi or
            gate.ny == 1 and math.pi / 2 or -math.pi / 2
        UI.state.speed, UI.state.steering = 200, 0
        UI.OnUpdate(1 / 60)
    end
    for lap = 1, 3 do
        for index = 1, 4 do cross(index, lap == 2 and 2 or 5) end
    end
    assert(not UI.active and UI.race.status == "finished" and UI.summary:IsShown(), "three laps finish the run")
    local laps = Menu.view.resultLaps.text
    assert(laps:find("Lap 1", 1, true) and laps:find("Lap 2", 1, true) and laps:find("Lap 3", 1, true) and
           laps:find("|cff66ff66Lap 2", 1, true), "results list each lap and mark the fastest: " .. laps)
    assert(Menu.view.lap.text == "FINISHED", "the race HUD shows the finish")
    click(UI.dismissSummaryButton)
    assert(not UI.summary:IsShown() and Menu.screen == nil and UI.startButton:IsShown() and
           UI.trackButton:IsShown() and UI.kartButton:IsShown() and Menu.view.mainMenu:IsShown() and
           not UI.stopButton:IsShown(), "Close results leaves the track view with the bar")
    click(Menu.view.mainMenu)
    assert(Menu.screen == "home", "the bar's Main Menu returns home")
    click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    UI.Stop("second run")
    click(find(env, UI.summary, "Change Kart"))
    assert(Menu.screen == "karts" and not UI.summary:IsShown(), "Change Kart reopens the kart choice")
    click(Menu.view.race)
    UI.Stop("third run")
    click(find(env, UI.summary, "Change Track"))
    assert(Menu.screen == "tracks", "Change Track reopens the track choice")
    click(Menu.view.trackNext); click(Menu.view.race)
    UI.Stop("fourth run")
    click(UI.restartButton)
    assert(UI.active and Menu.screen == nil, "Restart races again straight away")
end)

-- Garage, settings and their saved effect ----------------------------------------
withMock({schemaVersion=1}, function(env, UI, Menu)
    UI.Toggle()
    click(Menu.view.homeButtons[3])
    assert(Menu.screen == "garage" and Menu.view.race.text == "Done" and not Menu.view.kartStep:IsShown(),
        "the garage is the kart choice without the race step")
    local order = env.namespace.Presentation.KART_ORDER
    click(find(env, Menu.screens.garage, ">"))
    assert(UI.kartId == order[2], "the arrows step through the karts")
    click(find(env, Menu.screens.garage, "<")); click(find(env, Menu.screens.garage, "<"))
    assert(UI.kartId == order[#order], "the arrows wrap around")
    env.textureModes[env.namespace.Presentation.KART_SPRITES.gyrocopter.path] = "false"
    local before = UI.kartId
    click(Menu.KartTile("gyrocopter"))
    assert(UI.kartId == before and Menu.view.race.text == "Done" and AzerothKartDB.preferences.kart == before and
           Menu.messages.garage.text == "Gyrocopter could not load; keeping " ..
               env.namespace.Presentation.KART_SPRITES[before].name .. ".",
        "a kart that cannot load keeps the current one, says so and is not remembered")
    click(Menu.view.race)
    assert(Menu.screen == "home" and not UI.active and UI.race == nil, "Done returns home without racing")
    click(Menu.view.homeButtons[5])
    assert(Menu.screen == "settings", "Settings opens")
    Menu.SetScale(1.25)
    assert(UI.window.scale == 1.25 and AzerothKartDB.preferences.scale == 1.25, "window size applies and saves")
    Menu.SetScale(3)
    assert(UI.window.scale == 1.25, "unknown sizes are ignored")
    click(Menu.view.effects)
    assert(UI.effectsOff and AzerothKartDB.preferences.effects == false, "effects can be switched off")
    click(Menu.view.devInfo)
    assert(AzerothKartDB.preferences.devInfo == true and UI.hud:IsShown(), "developer info shows the timing line")
    assert(not Menu.view.outline:GetChecked() and AzerothKartDB.preferences.outline == nil and
           not UI.kartOutline:IsShown(), "the kart outline starts off")
    click(Menu.view.outline)
    assert(AzerothKartDB.preferences.outline == true and UI.outlineOn and UI.kartOutline:IsShown() and
           Menu.view.outline:GetChecked() == true, "the kart outline switches on, shows and is remembered")
    assert(Menu.readPreferences({preferences={outline=true}}).outline == true and
           Menu.readPreferences({preferences={outline="yes"}}).outline == nil, "a saved outline is read defensively")
    Menu.Show(nil)
    assert(UI.probeButton:IsShown(), "developer info shows Print Probe on the track view")
    click(Menu.view.mainMenu); click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    UI.state.drifting, UI.state.driftTier, UI.state.boostTicks = true, 2, 30
    for _ = 1, 300 do UI.OnUpdate(1 / 60) end
    for _,list in ipairs({UI.fxSmoke, UI.fxSparks, UI.fxFlames}) do
        for _,piece in ipairs(list) do assert(not piece:IsShown(), "no effect shows while switched off") end
    end
    UI.Stop("settings run")
end)

-- The minimap button --------------------------------------------------------------
local function placed(button) return ("%.1f,%.1f"):format(button.point[4], button.point[5]) end
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    local Button = AK.MinimapButton
    local button = Button.button
    assert(button and button.kind == "Button" and button.name == "AzerothKartMinimapButton" and
           button.parent == Minimap and button:IsShown(), "the button hangs on the minimap, shown by default")
    assert(Button.icon.texturePath == Button.ICON and Button.icon.parent == button, "it shows the kart icon")
    assert(button.point[1] == "CENTER" and button.point[2] == Minimap and button.point[3] == "CENTER" and
           placed(button) == "-70.5,-25.7", "its default place: left of the minimap, a little low, just outside the rim")
    assert(AzerothKartDB.preferences == nil, "making the button saves nothing")
    local function where(angle, shape) return ("%.1f,%.1f"):format(Button.Offset(angle, 140, 140, shape)) end
    assert(where(0, "ROUND") == "75.0,0.0" and where(90, "ROUND") == "0.0,75.0" and where(45, "ROUND") == "53.0,53.0",
        "a round minimap: on the rim")
    assert(where(45, "SQUARE") == "75.0,75.0" and where(135, "SQUARE") == "-75.0,75.0" and
           where(20, "SQUARE") == "75.0,27.3", "a square minimap: along the edge, the corner at 45 degrees")
    assert(where(135, "CORNER-TOPLEFT") == "-53.0,53.0" and where(45, "CORNER-TOPLEFT") == "75.0,75.0",
        "CORNER-X: only that corner is round")
    assert(where(225, "SIDE-LEFT") == "-53.0,-53.0" and where(315, "SIDE-LEFT") == "75.0,-75.0",
        "SIDE-X: the two quarters on that side are round")
    assert(where(315, "TRICORNER-TOPLEFT") == "75.0,-75.0" and where(45, "TRICORNER-TOPLEFT") == "53.0,53.0",
        "TRICORNER-X: all but the opposite corner are round")
    assert(where(45, "STAR") == "53.0,53.0" and where(45, nil) == "53.0,53.0", "an unknown shape counts as round")

    -- Click, right-click and the tooltip.
    assert(not UI.window:IsShown(), "the window starts closed")
    button.scripts.OnClick(button, "LeftButton")
    assert(UI.window:IsShown() and Menu.screen == "home", "a click opens the window on the main menu, as /azkart does")
    button.scripts.OnClick(button, "LeftButton")
    assert(not UI.window:IsShown(), "a second click closes it")
    button.scripts.OnClick(button, "RightButton")
    assert(UI.window:IsShown() and Menu.screen == "settings" and Menu.view.minimap:GetChecked() == true,
        "a right-click opens Settings, its Minimap button ticked")
    button.scripts.OnClick(button, "RightButton")
    assert(UI.window:IsShown() and Menu.screen == "settings", "a second right-click keeps Settings open")
    button.scripts.OnEnter(button)
    assert(env.tooltip.shown and env.tooltip.owner == button and env.tooltip.lines[1] == "Azeroth Kart" and
           #env.tooltip.lines == 4, "the tooltip names the addon and its three actions")
    button.scripts.OnLeave(button)
    assert(not env.tooltip.shown, "leaving hides the tooltip")

    -- Settings hides and shows it, and remembers.
    click(Menu.view.minimap)
    assert(not button:IsShown() and Menu.prefs.minimap == false and AzerothKartDB.preferences.minimap == false and
           Menu.view.minimap:GetChecked() == false, "Settings hides the button and remembers it")
    click(Menu.view.minimap)
    assert(button:IsShown() and AzerothKartDB.preferences.minimap == true and Menu.view.minimap:GetChecked() == true,
        "and shows it again")
    assert(AzerothKartDB.preferences.minimapAngle == nil, "a button never dragged has no saved place")

    -- Dragging round the rim.
    local before = counts(env)
    button.scripts.OnEnter(button)
    button.scripts.OnMouseDown(button)
    assert(Button.icon.point[2] == 8 and Button.icon.point[3] == -8, "held, the kart sits a texel down and right")
    button.scripts.OnDragStart(button)
    assert(Button.dragging and button.locked and not env.tooltip.shown and button.scripts.OnUpdate,
        "a drag hides the tooltip and follows the cursor")
    env.cursor = {1000, 700}
    button.scripts.OnUpdate(button, 0.02)
    assert(placed(button) == "0.0,75.0", "the cursor above the minimap puts the button on top")
    button.scripts.OnEnter(button)
    assert(not env.tooltip.shown, "no tooltip while dragging")
    env.minimapScale, env.cursor = 2, {1800, 1200}
    button.scripts.OnUpdate(button, 0.02)
    assert(placed(button) == "-75.0,0.0", "the cursor is measured in the minimap's own scale")
    button.scripts.OnDragStop(button)
    assert(not Button.dragging and not button.locked and button.scripts.OnUpdate == nil and
           Button.icon.point[2] == 7, "the drag ends and the kart sits back")
    assert(Menu.prefs.minimapAngle == 180 and AzerothKartDB.preferences.minimapAngle == 180 and
           AzerothKartDB.preferences.minimap == true, "the new place is saved")
    sameCounts(env, before, "dragging creates nothing")

    -- A minimap addon's shape, found at the end of a loading screen.
    assert(button.events.PLAYER_ENTERING_WORLD, "the button listens for the end of loading screens")
    _G.GetMinimapShape = function() return "SQUARE" end
    Button.angle = 45
    button.scripts.OnEvent(button, "PLAYER_ENTERING_WORLD")
    assert(placed(button) == "75.0,75.0", "a square minimap puts it on the corner")
    _G.GetMinimapShape = function() error("broken shape") end
    button.scripts.OnEvent(button, "PLAYER_ENTERING_WORLD")
    assert(placed(button) == "53.0,53.0", "a failing shape counts as round")

    -- A right-click during a race leaves the race on screen.
    Menu.Show("home")
    click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    assert(UI.active, "racing")
    button.scripts.OnClick(button, "RightButton")
    assert(UI.active and Menu.screen == nil and UI.window:IsShown(), "no Settings over a race")
    UI.Stop("minimap test")

    -- Made without saved preferences (the menus failed to build): shown, in
    -- its default place.
    button:Hide()
    Button.button = nil
    local again = Button.Create(nil)
    assert(again ~= button and again:IsShown() and Button.angle == Button.DEFAULT_ANGLE and
           placed(again) == "-70.5,-25.7", "with no preferences the button shows in its default place")
    assert(Button.Create({minimap=false}) == again, "it is made once")
end)

-- A hidden button and its place come back after a reload.
withMock({schemaVersion=1, preferences={version=1, minimap=false, minimapAngle=90}}, function(env, UI, Menu, AK)
    local button = AK.MinimapButton.button
    assert(button and not button:IsShown() and Menu.prefs.minimap == false, "a hidden button stays hidden")
    UI.Toggle()
    click(Menu.view.homeButtons[5])
    assert(Menu.screen == "settings" and Menu.view.minimap:GetChecked() == false, "its Settings check is clear")
    click(Menu.view.minimap)
    assert(button:IsShown() and placed(button) == "0.0,75.0" and AzerothKartDB.preferences.minimapAngle == 90,
        "switched on, it shows where it was left")
end)

-- No minimap: no button, and the setting still saves.
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    assert(AK.MinimapButton.button == nil and #env.output == 0, "no minimap, no button, nothing said")
    UI.Toggle()
    click(Menu.view.homeButtons[5])
    click(Menu.view.minimap)
    assert(AzerothKartDB.preferences.minimap == false and Menu.view.minimap:GetChecked() == false,
        "the check still saves")
end, function() _G.Minimap = nil end)

-- A minimap the button cannot use: it says so once, and the window still works.
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    local said = table.concat(env.output, "\n")
    assert(said:find("Azeroth Kart: minimap button unavailable (", 1, true) and
           said:find("/azkart opens the window.", 1, true), "a broken minimap costs only the button, and says so")
    assert(AK.MinimapButton.button == nil, "no half-made button is kept")
    for _,frame in ipairs(env.frames) do
        if frame.name == "AzerothKartMinimapButton" then assert(not frame:IsShown(), "the half-made button is hidden") end
    end
    UI.Toggle()
    click(Menu.view.homeButtons[5])
    click(Menu.view.minimap); click(Menu.view.minimap)
    assert(UI.window:IsShown() and AzerothKartDB.preferences.minimap == true, "Settings still works")
end, function() _G.Minimap = {} end)

-- Saved choices come back after a reload ------------------------------------------
withMock({schemaVersion=1, preferences={version=1, track="mirage_raceway", kart="gyrocopter",
    effects=false, devInfo=true, scale=1.1}}, function(env, UI, Menu)
    assert(UI.kartId == "gyrocopter" and UI.effectsOff and UI.window.scale == 1.1,
        "the kart, effects and window size return at load")
    assert(UI.trackId == "mirage_raceway" and UI.backgroundPath == nil,
        "Mirage geometry is the default; its scenery waits for the shown window")
    UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and Menu.screen == "home", "the saved track returns on first open")
    Menu.Show(nil)
    assert(UI.probeButton:IsShown() and UI.hud:IsShown(), "developer info returns")
end)

-- A saved kart outline returns at load, drawn round the saved kart.
withMock({schemaVersion=1, preferences={version=1, kart="goblin_drag_car", outline=true}}, function(env, UI, Menu)
    local sprite = env.namespace.Presentation.KART_SPRITES.goblin_drag_car
    assert(UI.kartId == "goblin_drag_car" and UI.outlineOn and Menu.prefs.outline == true and
           UI.kartOutline:IsShown() and UI.kartOutline.texturePath == sprite.outline,
        "the saved outline returns on the saved kart")
end)

-- A saved city follows the same deferred restore and explicit-selection path
-- as Mirage. Neither the first open nor choosing it starts a race.
withMock({schemaVersion=1, preferences={version=1, track="ironforge_gp"}}, function(env, UI, Menu, AK)
    assert(UI.trackId == "mirage_raceway" and not UI.active and UI.race == nil,
        "saved Ironforge waits for a shown window without starting a run")
    local before = counts(env)
    UI.Toggle()
    assert(UI.trackId == "ironforge_gp" and Menu.screen == "home" and UI.state.tick == 0 and
           not UI.active and UI.race == nil and UI.clock == nil,
        "first open restores Ironforge and keeps the main menu idle")
    click(Menu.view.homeButtons[1])
    assert(Menu.view.trackPreview.texturePath == Menu.PREVIEW_CELLS.ironforge.path and
           Menu.view.trackPreview:IsShown(), "saved Ironforge shows its own preview")
    click(Menu.TrackRow("stormwind_city"))
    click(Menu.TrackRow("ironforge_gp"))
    assert(UI.trackId == "ironforge_gp" and AzerothKartDB.preferences.track == "ironforge_gp" and
           Menu.screen == "tracks" and not UI.active and UI.race == nil and UI.clock == nil and
           UI.state.tick == 0, "choosing Ironforge remembers it and waits for Race!")
    local preview, cell = Menu.view.trackPreview, Menu.PREVIEW_CELLS.ironforge
    assert(UI.backgroundPath == AK.Courses.get("ironforge_gp").background and
           preview.texturePath == cell.path and preview.width == cell.width * Menu.PREVIEW_SIZE / 320 and preview.height == cell.height * Menu.PREVIEW_SIZE / 320 and
           preview.texCoords[1] == cell.left and preview.texCoords[2] == cell.right and
           preview.texCoords[3] == cell.top and preview.texCoords[4] == cell.bottom,
        "an explicit Ironforge choice loads its scenery and complete preview cell")
    sameCounts(env, before, "saved and explicitly selected Ironforge")
end)

-- Both new cities use deferred saved selection and their own preview cells.
-- A refused background must preserve an actual ended run, not just an idle pose.
for _,city in ipairs({{id="darnassus_canopy",cell="darnassus",refusal="false"},
                     {id="undercity_slime",cell="undercity",refusal="throws"}}) do
    withMock({schemaVersion=1,preferences={version=1,track=city.id}},function(env,UI,Menu,AK)
        local before=counts(env)
        assert(UI.trackId=="mirage_raceway" and not UI.active and UI.race==nil,
            city.id..": saved city waits for the shown window")
        UI.Toggle()
        assert(UI.trackId==city.id and UI.backgroundPath==AK.Courses.get(city.id).background
            and Menu.screen=="home" and UI.state.tick==0 and UI.race==nil and UI.clock==nil
            and not UI.active and AzerothKartDB.preferences.track==city.id,
            city.id..": first open restores its scenery without starting a run")
        click(Menu.view.homeButtons[1])
        local preview,cell=Menu.view.trackPreview,Menu.PREVIEW_CELLS[city.cell]
        assert(preview:IsShown() and preview.texturePath==cell.path
            and preview.width==cell.width*Menu.PREVIEW_SIZE/320 and preview.height==cell.height*Menu.PREVIEW_SIZE/320
            and preview.texCoords[1]==cell.left and preview.texCoords[2]==cell.right
            and preview.texCoords[3]==cell.top and preview.texCoords[4]==cell.bottom,
            city.id..": saved selection displays its complete city preview")
        sameCounts(env,before,city.id..": saved restore and preview")
    end)
    withMock({schemaVersion=1,preferences={version=1,track="mirage_raceway"}},function(env,UI,Menu,AK)
        UI.Toggle(); Menu.Show(nil); UI.Start(); UI.OnUpdate(1/60)
        env.combat=true; UI.InterruptCombat(); env.combat=false; UI.OnCombatEnded(); UI.Toggle()
        assert(UI.result and UI.result.status=="interrupted" and UI.summary:IsShown(),
            "fixture preserves the actual interrupted result before choosing another track")
        click(find(env,UI.summary,"Change Track"))
        local state,race,clock,result,laps,progress=UI.state,UI.race,UI.clock,UI.result,UI.laps,UI.checkpoints
        local track,id,background,picture=UI.track,UI.trackId,UI.backgroundPath,UI.mirageBackground
        local coords={}
        for index,value in ipairs(picture.texCoords) do coords[index]=value end
        local oldResultReason,oldTicks=result.reason,race.totalTicks
        local before=counts(env)
        env.textureModes[AK.Courses.get(city.id).background]=city.refusal
        click(Menu.TrackRow(city.id))
        assert(UI.track==track and UI.trackId==id and UI.backgroundPath==background
            and UI.mirageBackground==picture and picture.texturePath==background,
            city.id..": refused scenery preserves the old authoritative track and visible picture")
        for index,value in ipairs(coords) do
            assert(picture.texCoords[index]==value,city.id..": refusal preserves the old camera crop")
        end
        assert(UI.state==state and UI.race==race and UI.clock==clock and UI.result==result
            and UI.laps==laps and UI.checkpoints==progress and not UI.active
            and result.reason==oldResultReason and race.totalTicks==oldTicks,
            city.id..": refusal preserves the actual result, pose, laps and timing references")
        assert(AzerothKartDB.preferences.track==id and Menu.prefs.track==id and Menu.screen=="tracks"
            and Menu.messages.tracks.text:find("background unavailable",1,true),
            city.id..": refusal explains the failure without saving a failed selection")
        sameCounts(env,before,city.id..": refused background selection")
    end)
end

-- Choices made with the bar's quick buttons are remembered too, and a saved
-- choice that fails to load is kept for next time rather than overwritten.
local BACKGROUND = "Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\SaltFlats\\Background.tga"
withMock({schemaVersion=1, preferences={version=1, kart="gyrocopter", track="mirage_raceway"}}, function(env, UI, Menu, AK)
    assert(UI.kartId == "goblin_mortar_trike" and AzerothKartDB.preferences.kart == "gyrocopter",
        "a saved kart that cannot load keeps the default without forgetting the choice")
    UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and not UI.backgroundPath and
           AzerothKartDB.preferences.track == "mirage_raceway",
        "a saved track that cannot load keeps the default without forgetting the choice")
    env.textureModes = {}
    assert(UI.SelectTrack("mirage_raceway"), "retry the selected default's scenery")
    Menu.Show(nil)
    click(UI.kartButton)
    assert(UI.kartId == "steam_tank" and AzerothKartDB.preferences.kart == "steam_tank",
        "the bar's kart button is remembered")
    click(UI.trackButton)
    assert(UI.trackId == "stormwind_city" and AzerothKartDB.preferences.track == "stormwind_city",
        "the bar's track button steps on to the city circuit")
    click(UI.trackButton)
    assert(UI.trackId == "ironforge_gp" and AzerothKartDB.preferences.track == "ironforge_gp",
        "and on to Ironforge")
    click(UI.trackButton)
    assert(UI.trackId == "darnassus_canopy" and AzerothKartDB.preferences.track == "darnassus_canopy",
        "and on to Darnassus")
    click(UI.trackButton)
    assert(UI.trackId == "orgrimmar_canyon" and AzerothKartDB.preferences.track == "orgrimmar_canyon",
        "and on to Orgrimmar")
    click(UI.trackButton)
    assert(UI.trackId == "thunder_bluff_skyway" and AzerothKartDB.preferences.track == "thunder_bluff_skyway",
        "and on to Thunder Bluff")
    click(UI.trackButton)
    assert(UI.trackId == "undercity_slime" and AzerothKartDB.preferences.track == "undercity_slime",
        "and on to Undercity")
    click(UI.trackButton)
    assert(UI.trackId == "scarlet_graveyard" and AzerothKartDB.preferences.track == "scarlet_graveyard",
        "and on to the Scarlet Graveyard sprint")
    click(UI.trackButton)
    assert(UI.trackId == "scarlet_library" and AzerothKartDB.preferences.track == "scarlet_library",
        "and on to the Scarlet Library sprint")
    click(UI.trackButton)
    assert(UI.trackId == "scarlet_armory" and AzerothKartDB.preferences.track == "scarlet_armory",
        "and on to the Scarlet Armory sprint")
    click(UI.trackButton)
    assert(UI.trackId == "scarlet_cathedral" and AzerothKartDB.preferences.track == "scarlet_cathedral",
        "and on to the Scarlet Cathedral sprint")
    click(UI.trackButton)
    assert(UI.trackId == "warsong_gulch" and AzerothKartDB.preferences.track == "warsong_gulch",
        "and on to Warsong's two-floor circuit")
    click(UI.trackButton)
    assert(UI.trackId == "arathi_basin" and AzerothKartDB.preferences.track == "arathi_basin",
        "and on to Arathi Basin")
    click(UI.trackButton)
    assert(UI.trackId == "alterac_valley" and AzerothKartDB.preferences.track == "alterac_valley",
        "and on to Alterac Valley's one-run sprint")
    click(UI.trackButton)
    assert(UI.trackId == "winterspring" and AzerothKartDB.preferences.track == "winterspring",
        "and on to Winterspring's zone run")
    click(UI.trackButton)
    assert(UI.trackId == "felwood" and AzerothKartDB.preferences.track == "felwood",
        "and on to Felwood's")
    click(UI.trackButton)
    assert(UI.trackId == "mount_hyjal" and AzerothKartDB.preferences.track == "mount_hyjal",
        "and on to Mount Hyjal's")
    click(UI.trackButton)
    assert(UI.trackId == "mirage_raceway" and AzerothKartDB.preferences.track == "mirage_raceway",
        "switching back is remembered too")
end, function(env, AK)
    env.textureModes[AK.Presentation.KART_SPRITES.gyrocopter.path] = "false"
    env.textureModes[BACKGROUND] = "false"
end)

-- Only a real close resets the window: Alt+Z keeps the screen the player was on.
withMock(nil, function(env, UI, Menu)
    UI.Toggle()
    click(Menu.view.homeButtons[5])
    local opens = 0
    for _,kit in ipairs(env.sounds) do if kit == 850 then opens = opens + 1 end end
    env.parentToggle(UI.window)
    local after = 0
    for _,kit in ipairs(env.sounds) do if kit == 850 then after = after + 1 end end
    assert(Menu.screen == "settings" and after == opens, "a hidden UI coming back keeps Settings, silently")
    UI.Toggle(); UI.Toggle()
    assert(Menu.screen == "home", "closing and reopening returns to the main menu")
end)

-- Combat: no saved-track restore while fighting; it happens on the next open.
withMock({schemaVersion=1, preferences={version=1, track="mirage_raceway"}}, function(env, UI, Menu)
    env.combat = true
    UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and not UI.backgroundPath and Menu.screen == "home",
        "no scenery restore during combat")
    click(Menu.view.homeButtons[1]); click(Menu.TrackRow("mirage_raceway"))
    assert(UI.trackId == "mirage_raceway" and Menu.messages.tracks.text == "Leave combat to change tracks.",
        "a combat refusal says so plainly")
    env.combat = false
    UI.Toggle(); UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and AzerothKartDB.preferences.track == "mirage_raceway",
        "the saved track returns on the next open out of combat")
end)

-- Every city is ready: Thunder Bluff is an ordinary choice now. A course
-- still marked coming soon (a fixture) is listed, disabled and inert.
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle(); click(Menu.view.homeButtons[1])
    local bluff = Menu.TrackRow("thunder_bluff_skyway")
    assert(bluff and bluff.track and bluff.track.id == "thunder_bluff_skyway" and bluff:IsEnabled(),
        "Thunder Bluff is listed as a ready track")
    local track = UI.trackId
    local soon = Menu.TrackRow("soon_fixture")
    assert(soon and not soon:IsEnabled() and not soon.track and soon.name.text == "Coming Course"
        and soon.tag.text == "Soon" and soon.detail.text == "Coming soon",
        "a coming-soon city is listed, disabled and labelled")
    click(soon)
    assert(UI.trackId == track and Menu.screen == "tracks", "and choosing it does nothing")
    local warsong = Menu.TrackRow("warsong_gulch")
    assert(warsong and not warsong:IsEnabled() and not warsong.track and warsong.tag.text == "Soon",
        "an explicitly gated future layered course stays disabled too")
    AK.Courses.get("warsong_gulch").soon = nil
end, function(env, AK)
    table.insert(AK.Courses.LIST, {id="soon_fixture", name="Coming Course", cup="capital", soon=true})
    AK.Courses.get("warsong_gulch").soon = true
end)

-- The list's and the details' summary ("3 laps | 6 gates", "Sprint | 8
-- gates") is copy: it must match each built course's laps and gates. Every
-- track has a row in its own cup, and a thumbnail cell in its list order.
withMock(nil, function(env, UI, Menu, AK)
    for index,track in ipairs(Menu.TRACKS) do
        local built = AK.Courses.build(track.id)
        assert(built and #built.gates == track.gates and (built.laps or 3) == track.laps,
            track.id .. ": its summary's laps and gates match the course")
        assert(Menu.trackSummary(track) == (track.laps == 1 and ("Sprint | %d gates"):format(track.gates)
            or ("%d laps | %d gates"):format(track.laps, track.gates)), track.id .. ": its summary line")
        local listed = 0
        for _,entry in ipairs(Menu.cupRows(AK.Courses.get(track.id).cup)) do
            if entry.track == track then listed = listed + 1 end
        end
        assert(listed == 1, track.id .. ": one row in its own cup")
        assert(index <= Menu.TRACK_THUMBS.columns * Menu.TRACK_THUMBS.rows, track.id .. ": a thumbnail cell")
    end
    UI.Toggle(); click(Menu.view.homeButtons[1])
    local before = counts(env)
    local row = Menu.TrackRow("mount_hyjal")
    local cell = #Menu.TRACKS - 1                                         -- Mount Hyjal is listed last
    local c, r = cell % Menu.TRACK_THUMBS.columns, math.floor(cell / Menu.TRACK_THUMBS.columns)
    assert(row.thumb.texturePath == Menu.TRACK_THUMBS.path and row.thumb.texCoords[1] == c / 8
        and row.thumb.texCoords[3] == r / 8 and row.detail.text == "Sprint | 8 gates",
        "a row shows its own thumbnail cell and summary")
    for _,id in ipairs({"mirage_raceway", "stormwind_city", "scarlet_graveyard", "arathi_basin"}) do Menu.TrackRow(id) end
    sameCounts(env, before, "turning cups and pages reuses the pooled rows")
end)

-- Overflow fixtures exercise real page controls and recycled click bindings.
-- Browsing must not select a course, save preferences or allocate widgets.
withMock({schemaVersion=1,custom={keep=true}}, function(env, UI, Menu, AK)
    UI.Toggle(); Menu.Show("tracks")
    local before, track, state = counts(env), UI.track, UI.state
    local selected = {}
    UI.SelectTrack = function(id)
        selected[#selected+1] = id
        UI.trackId = id
        return true
    end
    local list = Menu.view.trackList
    click(list.tabs.capital)
    local recycled = list.rows[1]
    assert(list.page==1 and list.nextPage:IsEnabled() and not list.previous:IsEnabled())
    click(list.nextPage)
    assert(list.page==2 and list.rows[1]==recycled and recycled.track.id=="overflow_track_4",
        "page two rebinds the same row to the new track")
    local soon = list.rows[8]
    assert(soon.id=="overflow_soon" and not soon.track and not soon:IsEnabled()
        and soon.tag.text=="Soon" and not list.rows[9]:IsShown() and not list.rows[9].track,
        "last page disables coming-soon content and clears unused bindings")
    click(soon);click(list.rows[9])
    assert(#selected==0 and AzerothKartDB.preferences==nil and UI.track==track and UI.state==state,
        "paging and inactive rows do not select, reset a run or write saved preferences")
    click(recycled)
    assert(selected[1]=="overflow_track_4" and AzerothKartDB.preferences.track=="overflow_track_4",
        "the recycled row invokes its current identity")
    click(list.previous)
    assert(list.rows[1]==recycled and recycled.track.id=="stormwind_city")
    click(recycled)
    assert(selected[2]=="stormwind_city" and UI.trackId=="stormwind_city",
        "returning to page one does not retain page two's callback identity")
    local prefs = AzerothKartDB.preferences
    AK.SoloRecords = {GetView=function(id) return {rows={},context={lapCount=3}} end}
    Menu.Show("highscores")
    local boards = Menu.view.boardList
    click(boards.tabs.capital);click(boards.nextPage)
    click(boards.rows[1])
    assert(Menu.boardTrackId=="overflow_track_4" and UI.trackId=="stormwind_city"
        and AzerothKartDB.preferences==prefs and prefs.track=="stormwind_city"
        and AzerothKartDB.custom.keep,
        "board page-two clicks browse only the board and preserve driving/saved choices")
    sameCounts(env,before,"overflow track and board pages reuse their widgets")
end, function(_, AK)
    local get, extra = AK.Courses.get, {}
    for index=1,10 do
        local id = "overflow_track_"..index
        extra[id] = {id=id,name="Overflow "..index,cup="capital"}
        AK.Menu.TRACKS[#AK.Menu.TRACKS+1] = {id=id,name="Overflow "..index,cell="stormwind",
            laps=3,gates=6,blurb="A pagination fixture.",facts={}}
    end
    local soon={id="overflow_soon",name="Later course",cup="capital",soon=true}
    extra[soon.id]=soon;AK.Courses.LIST[#AK.Courses.LIST+1]=soon
    AK.Courses.get=function(id) return extra[id] or get(id) end
end)

withMock({schemaVersion=1,custom={keep=true}}, function(env, UI, Menu, AK)
    UI.Toggle();Menu.Show("garage")
    local before, state = counts(env), UI.state
    local chosen, first = {}, Menu.view.kartTiles[1]
    UI.SelectKart=function(id)
        chosen[#chosen+1]=id;UI.kartId=id;UI.kartSprite=AK.Presentation.KART_SPRITES[id]
        return true
    end
    assert(Menu.view.kartNextPage:IsShown() and Menu.view.kartNextPage:IsEnabled())
    click(Menu.view.kartNextPage)
    assert(Menu.kartPage==2 and Menu.view.kartTiles[1]==first and first.kart=="overflow_kart_6"
        and not Menu.view.kartNextPage:IsEnabled(),"page-two kart binds the recycled tile")
    for slot=2,#Menu.view.kartTiles do
        assert(not Menu.view.kartTiles[slot]:IsShown() and not Menu.view.kartTiles[slot].kart,
            "last page clears each unused kart binding")
    end
    click(Menu.view.kartTiles[2])
    assert(#chosen==0 and AzerothKartDB.preferences==nil and UI.state==state,
        "kart paging and hidden tiles never save or reset driving state")
    click(first)
    assert(chosen[1]=="overflow_kart_6" and AzerothKartDB.preferences.kart=="overflow_kart_6",
        "the page-two tile selects its current kart")
    click(Menu.view.kartPrevious)
    assert(Menu.kartPage==1 and first.kart==AK.Presentation.KART_ORDER[1])
    click(first)
    assert(chosen[2]==AK.Presentation.KART_ORDER[1] and AzerothKartDB.preferences.kart==chosen[2]
        and AzerothKartDB.custom.keep,"returning to page one rebinds the kart callback")
    sameCounts(env,before,"overflow kart pages reuse their widgets")
end, function(_, AK)
    local prototype=AK.Presentation.KART_SPRITES[AK.Presentation.KART_ORDER[1]]
    for index=1,6 do
        local id="overflow_kart_"..index
        local sprite={}
        for key,value in pairs(prototype) do sprite[key]=value end
        sprite.name="Overflow kart "..index
        AK.Presentation.KART_SPRITES[id]=sprite
        AK.Presentation.KART_ORDER[#AK.Presentation.KART_ORDER+1]=id
    end
end)

-- The kart screen's portraits: a pooled tile per kart on its page, each
-- cropping its own cell of the icon atlas; the chosen one framed in gold; the
-- names instead when the atlas cannot load (and no retry).
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle(); click(Menu.view.homeButtons[3])
    local order = AK.Presentation.KART_ORDER
    local before = counts(env)
    for index,id in ipairs(order) do
        local tile = Menu.KartTile(id)
        local c, r = (index - 1) % Menu.KART_ICONS.columns, math.floor((index - 1) / Menu.KART_ICONS.columns)
        assert(tile and tile.kart == id and tile.icon.texturePath == Menu.KART_ICONS.path and tile.icon:IsShown()
            and tile.icon.texCoords[1] == c / Menu.KART_ICONS.columns
            and tile.icon.texCoords[3] == r / Menu.KART_ICONS.rows and not tile.label:IsShown(),
            id .. ": its tile crops its own icon cell")
    end
    click(Menu.KartTile("steam_tank"))
    assert(UI.kartId == "steam_tank" and Menu.KartTile("steam_tank").edge.color[1] == 1
        and Menu.KartTile("gyrocopter").edge.color[1] < 1, "the chosen kart's tile is framed in gold")
    local shown = 0
    for _,tile in ipairs(Menu.view.kartTiles) do if tile:IsShown() then shown = shown + 1 end end
    assert(#Menu.view.kartTiles == Menu.KART_TILES and shown == math.min(#order, Menu.KART_TILES),
        "a tile for each kart on the page, the rest hidden")
    assert(not Menu.view.kartPrevious:IsShown() and not Menu.view.kartNextPage:IsShown(),
        "one page of karts needs no paging")
    sameCounts(env, before, "choosing karts reuses the pooled tiles")
end)
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle(); click(Menu.view.homeButtons[3])
    local calls = env.textureCalls
    local tile = Menu.KartTile("gyrocopter")
    assert(not tile.icon:IsShown() and tile.label:IsShown() and tile.label.text == "Gyrocopter"
        and env.textureCalls == calls, "a refused icon atlas shows the karts' names and is not retried")
end, function(env, AK)
    env.textureModes["Interface\\AddOns\\AzerothKart\\Assets\\UI\\KartIcons.tga"] = "false"
end)

-- Under the track, the lap and gate lines repeat the race HUD: they show only
-- with developer info, except the staged grid's instructions on the gate line.
withMock(nil, function(env, UI, Menu)
    UI.Toggle(); Menu.Show(nil); UI.Start(); UI.OnUpdate(1 / 60)
    assert(UI.active and not UI.lapHud:IsShown() and not UI.checkpointHud:IsShown() and UI.status:IsShown()
        and UI.driftHud:IsShown() and not UI.hud:IsShown(), "a race shows the status and drift lines only")
    Menu.SetDevInfo(true)
    assert(UI.lapHud:IsShown() and UI.checkpointHud:IsShown() and UI.hud:IsShown(),
        "developer info adds the lap, gate and timing lines")
    Menu.SetDevInfo(false)
    UI.Stop("hud lines")
    UI.gridStaged = true; Menu.Sync()
    assert(UI.checkpointHud:IsShown() and not UI.lapHud:IsShown(), "the staged grid keeps its instructions")
    UI.gridStaged = false; Menu.Sync()
    assert(not UI.checkpointHud:IsShown(), "and hides them again after")
end)

-- How to Play leads to the Credits page and back; every kart in the roster
-- is credited there by name.
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle(); click(Menu.view.homeButtons[4])
    assert(Menu.screen == "help", "How to Play opens")
    click(Menu.view.credits)
    assert(Menu.screen == "credits" and Menu.screens.credits:IsShown() and not Menu.screens.help:IsShown(),
        "its Credits button opens the credits")
    for _,id in ipairs(AK.Presentation.KART_ORDER) do
        local name = AK.Presentation.KART_SPRITES[id].name
        assert(Menu.CREDITS[1][2]:find(name, 1, true), name .. " is credited")
    end
    click(find(env, Menu.screens.credits, "Back"))
    assert(Menu.screen == "help", "Back returns to How to Play")
end)

-- A deliberate choice is remembered even when it was already current, and it
-- replaces a saved-track restore still waiting for an open out of combat.
withMock({schemaVersion=1, preferences={version=1, track="mirage_raceway"}}, function(env, UI, Menu)
    env.combat = true
    UI.Toggle()
    env.combat = false
    assert(UI.trackId == "mirage_raceway" and not Menu.trackRestored, "the restore waits for an open out of combat")
    click(Menu.view.homeButtons[1]); click(Menu.TrackRow("mirage_raceway"))
    assert(UI.trackId == "mirage_raceway" and AzerothKartDB.preferences.track == "mirage_raceway",
        "choosing the current track is remembered")
    UI.Toggle(); UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and AzerothKartDB.preferences.track == "mirage_raceway",
        "the player's choice is not overridden by the old saved track")
end)
withMock({schemaVersion=1, preferences={version=1, track="mirage_raceway", kart="gyrocopter"}},
    function(env, UI, Menu, AK)
    UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and not UI.backgroundPath and UI.kartId == "goblin_mortar_trike",
        "failed saved choices keep the default ids without allowing an invisible track")
    UI.Toggle(); UI.Toggle()
    assert(AzerothKartDB.preferences.track == "mirage_raceway" and AzerothKartDB.preferences.kart == "gyrocopter",
        "an untouched failed restore keeps the saved choices")
    env.textureModes[BACKGROUND] = nil
    click(Menu.view.homeButtons[1]); click(Menu.TrackRow("mirage_raceway"))
    assert(AzerothKartDB.preferences.track == "mirage_raceway" and UI.backgroundPath == BACKGROUND,
        "explicitly retrying the default loads its scenery")
    click(Menu.view.trackNext); click(Menu.KartTile("goblin_mortar_trike"))
    assert(UI.kartId == "goblin_mortar_trike" and AzerothKartDB.preferences.kart == "goblin_mortar_trike",
        "choosing the fallback kart replaces the failed one")
end, function(env, AK)
    env.textureModes[AK.Presentation.KART_SPRITES.gyrocopter.path] = "false"
    env.textureModes[BACKGROUND] = "false"
end)
withMock({schemaVersion=1, preferences={version=1, track="mirage_raceway"}}, function(env, UI, Menu)
    env.combat = true
    UI.Toggle()
    env.combat = false
    Menu.Show(nil)
    click(UI.trackButton)
    assert(UI.trackId == "stormwind_city" and AzerothKartDB.preferences.track == "stormwind_city",
        "the bar's Track button is remembered before any restore")
    UI.Toggle(); UI.Toggle()
    assert(UI.trackId == "stormwind_city", "and a waiting restore no longer replaces it")
end)

-- Saving keeps what this version does not know and never replaces a newer record.
withMock({schemaVersion=1, preferences={version=1, kart="steam_tank", futureField="keep"}}, function(env, UI, Menu)
    UI.Toggle(); click(Menu.view.homeButtons[3]); click(Menu.KartTile("gyrocopter"))
    assert(AzerothKartDB.preferences.kart == "gyrocopter" and AzerothKartDB.preferences.futureField == "keep"
        and AzerothKartDB.preferences.version == 1, "unknown preference fields survive a save")
end)
withMock({schemaVersion=1, preferences={version=2, kart="steam_tank", newShape={1}}}, function(env, UI, Menu)
    assert(UI.kartId == "steam_tank", "a newer record's known fields are still read")
    UI.Toggle(); click(Menu.view.homeButtons[3]); click(Menu.KartTile("gyrocopter"))
    assert(UI.kartId == "gyrocopter" and AzerothKartDB.preferences.version == 2 and
           AzerothKartDB.preferences.kart == "steam_tank", "a newer version's record is never overwritten")
end)
withMock({schemaVersion=777, preferences={version=1, track="test_oval", kart="steam_tank", effects=true,
    sound=true, devInfo=false, scale=1, futureField={keep="exact"}}, unknown={keep=true}}, function(env, UI, Menu)
    local root, preferences = AzerothKartDB, AzerothKartDB.preferences
    local unknown, child = root.unknown, preferences.futureField
    assert(not Menu.prefsWritable, "an unsupported root never grants preference write permission")
    UI.Toggle(); click(Menu.view.homeButtons[5])
    Menu.SetScale(1.1); click(Menu.view.effects); click(Menu.view.sound); click(Menu.view.devInfo)
    click(find(env, Menu.screens.settings, "Back"))
    click(Menu.view.homeButtons[3]); click(Menu.KartTile("gyrocopter"))
    click(Menu.view.race); click(Menu.view.homeButtons[1]); click(Menu.TrackRow("mirage_raceway"))
    click(find(env, Menu.screens.tracks, "Back")); click(Menu.view.homeButtons[6])
    assert(AzerothKartDB == root and root.schemaVersion == 777 and root.preferences == preferences and
        root.unknown == unknown and unknown.keep and preferences.version == 1 and preferences.track == "test_oval" and
        preferences.kart == "steam_tank" and preferences.effects and preferences.sound and not preferences.devInfo and
        preferences.scale == 1 and preferences.futureField == child and child.keep == "exact",
        "settings, kart/track buttons and highscore navigation preserve the exact future root and child")
    assert(UI.kartId == "gyrocopter" and UI.trackId == "mirage_raceway" and Menu.screen == "highscores",
        "read-only persistence does not disable ordinary menu choices")
end)
withMock({schemaVersion=1, preferences={version=1, kart="steam_tank"}}, function(env, UI, Menu)
    assert(Menu.prefsWritable, "fixture initially permits preference writes")
    local future = {version=777, kart="steam_tank", newShape={keep="exact"}}
    local shape = future.newShape
    AzerothKartDB.preferences = future
    UI.Toggle(); click(Menu.view.homeButtons[5])
    Menu.SetScale(1.1); click(Menu.view.effects); click(Menu.view.sound); click(Menu.view.devInfo)
    click(find(env, Menu.screens.settings, "Back")); click(Menu.view.homeButtons[3])
    click(Menu.KartTile("gyrocopter"))
    assert(AzerothKartDB.preferences == future and future.version == 777 and future.kart == "steam_tank" and
        future.newShape == shape and shape.keep == "exact" and future.scale == nil and future.effects == nil,
        "each save rechecks a future preference child installed after menu creation")
end)
withMock({schemaVersion=1, preferences={version=1, sound=true, futureField="keep"}}, function(env, UI, Menu)
    local preferences = AzerothKartDB.preferences
    AzerothKartDB.schemaVersion = 777
    UI.Toggle(); click(Menu.view.homeButtons[5]); click(Menu.view.sound)
    assert(AzerothKartDB.schemaVersion == 777 and AzerothKartDB.preferences == preferences and
        preferences.sound and preferences.futureField == "keep", "each save also rechecks the current root version")
end)
withMock({schemaVersion=1, preferences={version=2, track="mirage_raceway", kart="gyrocopter",
    newShape={owner="future", keep=true}}}, function(env, UI, Menu, AK)
    local record = AzerothKartDB.preferences
    local unknown = record.newShape
    UI.Toggle()
    assert(UI.trackId == "mirage_raceway" and not UI.backgroundPath and UI.kartId == "goblin_mortar_trike",
        "failed choices in a newer record leave the current fallback ids")
    env.textureModes[BACKGROUND] = nil
    assert(UI.SelectTrack("mirage_raceway"), "load the real default before the stopped-run regression")
    click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    UI.OnUpdate(1 / 60)
    UI.Stop("preference regression")
    click(find(env, UI.summary, "Change Track"))
    local state, race, clock, laps, checkpoints = UI.state, UI.race, UI.clock, UI.laps, UI.checkpoints
    local keys, input, before = UI.keys, UI.input, {}
    assert(state and race and clock and laps and checkpoints, "a stopped run supplies real state to preserve")
    AK.Input.set(keys, "W", true)
    AK.Input.sample(keys, input)
    for key,value in pairs(state) do before[key] = value end
    local function unchanged()
        assert(UI.state == state and UI.race == race and UI.clock == clock and UI.laps == laps and
               UI.checkpoints == checkpoints and not UI.active,
            "choosing current ids keeps the stopped run and its timing references")
        for key,value in pairs(before) do assert(state[key] == value, "vehicle state stays unchanged: " .. key) end
        assert(UI.keys == keys and UI.input == input and keys.W == true and input.accelerate == true and
               not input.brake and not input.left and not input.right and not input.drift,
            "choosing current ids does not clear or replace input")
        assert(AzerothKartDB.preferences == record and record.version == 2 and
               record.track == "mirage_raceway" and record.kart == "gyrocopter" and
               record.newShape == unknown and unknown.owner == "future" and unknown.keep == true,
            "explicit fallback choices never replace or change a newer preference record")
    end
    click(Menu.TrackRow("mirage_raceway"))
    assert(Menu.prefs.track == "mirage_raceway" and Menu.trackRestored,
        "the current track choice still supersedes restoration in memory")
    unchanged()
    click(Menu.view.trackNext); click(Menu.KartTile("goblin_mortar_trike"))
    assert(Menu.prefs.kart == "goblin_mortar_trike", "the current kart choice is kept in memory")
    unchanged()
end, function(env, AK)
    env.textureModes[AK.Presentation.KART_SPRITES.gyrocopter.path] = "false"
    env.textureModes[BACKGROUND] = "false"
end)

-- Window sizes that would not fit the screen are offered disabled, and a saved
-- size that no longer fits falls back to the largest that does.
withMock({schemaVersion=1, preferences={version=1, scale=1.25}}, function(env, UI, Menu)
    assert(UI.window.scale == 1, "a saved 125% shrinks to 100% on a 1366x768 screen")
    UI.Toggle(); click(Menu.view.homeButtons[5])
    local disabled = {}
    for _,frame in ipairs(env.frames) do
        if frame.parent == Menu.screens.settings and tostring(frame.text):find("%%") and not frame:IsEnabled() then
            disabled[#disabled + 1] = frame.text
        end
    end
    table.sort(disabled)
    assert(table.concat(disabled, ",") == "110%,125%", "sizes too big for the screen are disabled: " ..
        table.concat(disabled, ","))
    Menu.SetScale(1.1)
    assert(UI.window.scale == 1 and AzerothKartDB.preferences.scale == 1.25, "a size that does not fit is refused")
end, function()
    UIParent.GetWidth = function() return 1366 end
    UIParent.GetHeight = function() return 768 end
end)

-- A read-only/absent bridge never enables a command ------------------------------
withMock(nil, function(env, UI, Menu)
    Menu.SetSessionBridge(nil)
    Menu.SetPartyBridge(nil) -- without party races the button opens the two-player screen
    UI.Toggle()
    click(Menu.view.homeButtons[2])
    local view = Menu.view
    assert(Menu.screen == "multiplayer" and not view.host:IsEnabled() and not view.listen:IsEnabled() and
           not view.join:IsEnabled() and not view.ready:IsEnabled() and not view.start:IsEnabled() and
           not view.leave:IsEnabled(), "every multiplayer control stays disabled without an action bridge")
    assert(view.lobbyTitle.text == "Lobby preview" and view.friend.text == "Open slot",
        "the preview shows no invented player")
    Menu.SetSessionBridge({view=function()
        return {phase="lobby", role="host", peer="Birch Vale", localReady=true, localReadyConfirmed=true,
            peerReady=true, canSetReady=true, canPrepareStart=true, coordinated=true, canLeave=true}
    end})
    assert(not view.ready:IsEnabled() and not view.start:IsEnabled() and not view.leave:IsEnabled() and
           view.lobbyTitle.text == "Hosting" and view.friend.text == "Birch Vale",
        "the legacy view-only bridge displays copied state without actionable controls")
    click(view.ready); click(view.start)
    assert(not UI.active and UI.race == nil, "disabled bridge commands cannot start a solo run")
    Menu.SetSessionBridge({view=function() error("bridge failure") end, action=function() error("unreachable") end})
    assert(not view.leave:IsEnabled() and view.lobbyTitle.text == "Lobby preview",
        "a failing bridge falls back to a disabled preview")
    Menu.SetSessionBridge(nil)
end)

-- Explicit host/listen/join/ready/start actions, copied status and 5Hz display ----
withMock(nil, function(env, UI, Menu)
    UI.Toggle(); Menu.Show("multiplayer")
    local view, commands, polls = Menu.view, {}, 0
    local session = {phase="idle", canHost=true, canListen=true, canLeave=false}
    local refusal, thrown
    Menu.SetSessionBridge({view=function() polls = polls + 1; return session end,
        action=function(name, ...)
            assert(env.focus == nil, "EditBox focus is released before the UI safety wrapper")
            commands[#commands + 1] = {name, ...}
            if thrown then error("not player-facing") end
            if refusal then return false, refusal end
            if name == "host" then
                session = {phase="inviting", role="host", peer=commands[#commands][2],
                    offer={trackId=commands[#commands][4]}, canLeave=true, pendingKind="INVITE", pendingAttempts=1}
            elseif name == "listen" then
                session = {phase="listening", role="guest", peer=commands[#commands][2], canLeave=true}
            elseif name == "join" then
                session.phase, session.canJoin, session.canSetReady = "lobby", false, true
            elseif name == "ready" then
                session.localReady = commands[#commands][2]
            elseif name == "start" then
                session.phase, session.canPrepareStart, session.canSetReady = "coordinating", false, false
                session.clock = {phase="calibrating"}
            elseif name == "leave" then
                session = {phase="closed", reason="left", canLeave=false}
            end
            return true
        end})
    local before = counts(env)
    local vehicle, race, input, clock, track = UI.state, UI.race, UI.input, UI.clock, UI.trackId
    assert(view.host:IsEnabled() and view.listen:IsEnabled() and not view.join:IsEnabled() and
           not view.ready:IsEnabled() and not view.start:IsEnabled(), "fresh session requires deliberate arming")
    assert(Menu.view.homeButtons[2].text == "Multiplayer", "the menu label carries no tag")
    view.peerName:SetText("Lene Conradi")
    view.sessionCode:SetText("bad")
    click(view.listen)
    assert(#commands == 0 and Menu.messages.multiplayer.text:find("six uppercase", 1, true),
        "invalid code never reaches the native wrapper")
    view.sessionCode:SetText("AKT901")
    view.peerName:SetText("")
    click(view.host)
    assert(#commands == 0 and Menu.messages.multiplayer.text:find("complete Forever", 1, true),
        "missing full peer name never reaches the native wrapper")
    view.peerName:SetText("Lene Conradi")
    view.peerName:SetFocus()
    click(view.listen)
    assert(commands[1][1] == "listen" and commands[1][2] == "Lene Conradi" and commands[1][3] == "AKT901" and
           #commands[1] == 3 and not view.join:IsEnabled(), "Listen preserves the complete name and never joins automatically")
    session.phase, session.canJoin, session.offer = "invited", true, {trackId="ironforge_gp"}
    local readBefore = polls
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 0.1)
    assert(polls == readBefore, "lobby does not poll every simulation frame")
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 0.1)
    assert(polls == readBefore + 1 and view.join:IsEnabled() and not view.ready:IsEnabled(),
        "a received offer becomes actionable through the bounded 5Hz display refresh")
    assert(view.lobbyTrack.text == "Track: Ironforge Grand Prix    Laps: 3" and UI.trackId == track,
        "offered track is shown without selecting geometry from a display update")
    session.offer = {trackId="scarlet_library", laps=1}
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 0.2)
    assert(view.lobbyTrack.text == "Track: Scarlet Library    Sprint: 1 run" and UI.trackId == track,
        "a copied one-run offer shows sprint rules without changing local geometry")
    session.offer = {trackId="ironforge_gp", laps=3}
    click(view.join)
    assert(commands[2][1] == "join" and #commands[2] == 1 and view.ready:IsEnabled() and
           session.localReady == nil, "Join enters the lobby without declaring readiness")
    view.sessionCode:SetFocus()
    click(view.ready)
    assert(commands[3][1] == "ready" and commands[3][2] == true and view.ready.text == "Not ready",
        "Ready is an explicit boolean action and releases typing focus first")
    click(view.ready)
    assert(commands[4][1] == "ready" and commands[4][2] == false, "Not ready explicitly withdraws readiness")
    click(find(env, Menu.screens.multiplayer, "Back"))
    assert(Menu.screen == "home" and commands[5][1] == "leave" and #commands == 5,
        "Back deliberately leaves a pending session exactly once")
    local hiddenPolls = polls
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 2)
    assert(polls == hiddenPolls, "hidden lobby stops polling")
    session = {phase="idle", canHost=true, canListen=true}
    Menu.Show("multiplayer")
    for _,id in ipairs({"stormwind_city","ironforge_gp","darnassus_canopy",
        "orgrimmar_canyon","thunder_bluff_skyway","undercity_slime","scarlet_graveyard",
        "scarlet_library","scarlet_armory","scarlet_cathedral","warsong_gulch","arathi_basin","alterac_valley",
        "winterspring","felwood","mount_hyjal","mirage_raceway"}) do
        click(view.lobbyTrackChoice)
        assert(Menu.lobbyTrackId == id and UI.trackId == track,
            "host chooser cycles every finished course without changing local geometry: " .. id)
        local sprint = id:find("^scarlet_") or id=="alterac_valley" or id=="winterspring" or id=="felwood" or id=="mount_hyjal"
        assert(view.lobbyTrack.text:find(sprint and "Sprint: 1 run" or "Laps: 3",1,true),
            "host choices display the selected race rules: " .. id)
    end
    view.peerName:SetText("  Flaturlative Breeze  "); view.sessionCode:SetText("AKT902")
    refusal = "reused_session"
    click(view.host)
    assert(Menu.messages.multiplayer.text:find("already used", 1, true) and view.host:IsEnabled(),
        "refused actions show fixed feedback and never invent a connection")
    refusal = "|Hunknown-secret-error|h"
    click(view.host)
    assert(not Menu.messages.multiplayer.text:find("unknown-secret", 1, true), "untrusted reasons are never echoed")
    refusal, thrown = nil, true
    click(view.host)
    assert(not Menu.messages.multiplayer.text:find("not player-facing", 1, true), "thrown errors have fixed feedback")
    thrown = false
    click(view.host)
    local host = commands[#commands]
    assert(host[1] == "host" and host[2] == "Flaturlative Breeze" and host[3] == "AKT902" and
           host[4] == "mirage_raceway" and not view.host:IsEnabled(), "Host preserves surname and passes only supported track metadata")
    local afterHost = #commands
    click(view.host)
    assert(#commands == afterHost, "stale enabled/click callbacks revalidate current capabilities")
    session = {phase="lobby", role="host", peer="Flaturlative Breeze", localReady=true,
        localReadyConfirmed=true, peerReady=true, coordinated=true, canStart=false, canPrepareStart=true,
        canLeave=true, canSetReady=true}
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 0.2)
    assert(view.start:IsEnabled(), "coordinated start uses canPrepareStart, never legacy canStart")
    click(view.start)
    assert(commands[#commands][1] == "start" and #commands[#commands] == 1 and not UI.active and UI.race == nil,
        "Start sends no UI tick/seed settings and never invokes solo Start")
    assert(view.lobbyStatus.text:find("Measuring start timing", 1, true), "clock calibration is visible")
    session.clock.phase = "armed"
    Menu.screens.multiplayer.scripts.OnUpdate(Menu.screens.multiplayer, 0.2)
    assert(view.lobbyStatus.text:find("Start armed", 1, true), "armed status is shown without consuming a GO ticket")
    session.phase = "racing"
    local countAtGO = #commands
    Menu.Show(nil)
    assert(#commands == countAtGO, "backend GO hides the lobby without leaving the live race")
    assert(UI.state == vehicle and UI.race == race and UI.input == input and UI.clock == clock and
           UI.trackId == track and not UI.active, "menu commands and refresh alone cannot write authoritative driving state")
    sameCounts(env, before, "all lobby phases and explicit actions")
    Menu.SetSessionBridge(nil)
end)

-- Multiplayer results retain the room; only explicit Leave returns to solo. --
for _,role in ipairs({"host", "guest"}) do
    withMock(nil, function(env, UI, Menu)
        UI.Toggle(); Menu.Show(nil); UI.Start(); UI.Stop("results navigation")
        UI.multiplayer, UI.liveSession = true, "AKT903"
        local room={role=role,peer="Birch Vale",trackId="mirage_raceway"}
        local session={phase="postrace",role=role,peer=room.peer,session="AKT903",room=room,
            liveMode=true,transportBusy=true,canLeave=true,canRematch=role=="host",canChangeMap=role=="host"}
        local commands={}
        Menu.SetSessionBridge({view=function() return session end,action=function(action,...)
            commands[#commands+1]={action,...}
            if action=="rematch" then
                assert(role=="host" and session.canRematch)
                session.phase,session.canRematch,session.canChangeMap="inviting",false,false
                session.offer={trackId=(...)}
            elseif action=="join" then
                assert(role=="guest" and session.canJoin)
                session.phase,session.canJoin,session.canSetReady="lobby",false,true
            elseif action=="leave" then
                session={phase="closed",reason="left",liveMode=true,canLeave=false}
                UI.multiplayer,UI.liveSession=false,nil -- backend safety-wrapper effect
            else assert(action=="return_lobby","unexpected results action") end
            return true
        end})
        Menu.RefreshResults()
        local before=counts(env)
        local state,race,input,clock,track=UI.state,UI.race,UI.input,UI.clock,UI.trackId
        assert(UI.restartButton.text=="Play Again" and UI.restartButton:IsEnabled()
            and Menu.view.resultHome.text=="Leave Multiplayer" and not Menu.view.resultChangeKart:IsShown(),
            "multiplayer results expose replay/lobby/explicit leave instead of solo routes")
        assert(Menu.view.resultChangeTrack.text==(role=="host" and "Change Map" or "Lobby"))
        for _,screen in ipairs({"tracks","karts","garage","home"}) do
            Menu.Show(screen)
            assert(Menu.screen=="multiplayer" and #commands==0,
                "accidental solo navigation retains the room: "..screen)
        end
        Menu.Show(nil)
        click(Menu.view.resultChangeTrack)
        assert(commands[1][1]=="return_lobby" and Menu.screen=="multiplayer" and UI.multiplayer,
            "map/lobby results action keeps the same players without leaving")
        assert(Menu.view.peerName:GetText()==room.peer and not Menu.view.peerName:IsEnabled()
            and not Menu.view.sessionCode:IsEnabled(),"retained room does not ask for the players or code again")
        if role=="host" then
            assert(Menu.view.ready.text=="Play Again" and Menu.view.ready:IsEnabled()
                and Menu.view.lobbyTrackChoice:IsEnabled(),"host postrace lobby exposes the next map and replay")
            local commandCount=#commands
            click(Menu.view.lobbyTrackChoice)
            assert(Menu.lobbyTrackId=="stormwind_city" and UI.trackId==track and #commands==commandCount
                and Menu.view.lobbyTrack.text:find("Next choice: Stormwind",1,true),
                "map is staged locally until the explicit replay offer")
            click(Menu.view.ready)
            assert(commands[#commands][1]=="rematch" and commands[#commands][2]=="stormwind_city"
                and not Menu.view.ready:IsEnabled(),"Play Again proposes the staged map and resets readiness")
        else
            assert(not Menu.view.ready:IsEnabled() and not Menu.view.lobbyTrackChoice:IsEnabled(),
                "guest waits for a new host offer and cannot choose a map")
            session.phase,session.canJoin,session.offer="invited",true,{trackId="stormwind_city"}
            Menu.ReplayResults()
            assert(commands[#commands-1][1]=="join" and commands[#commands][1]=="return_lobby"
                and session.canSetReady and not session.localReady,
                "guest replay can explicitly join the new offer without automatically readying")
        end
        assert(UI.state==state and UI.race==race and UI.input==input and UI.clock==clock
            and UI.trackId==track and not UI.active,"postrace presentation never creates a solo simulation")
        click(Menu.view.resultHome)
        assert(commands[#commands][1]=="leave" and Menu.screen=="home" and not UI.multiplayer,
            "Leave Multiplayer explicitly releases the room before opening the main menu")
        local count=#commands; Menu.Show("garage")
        assert(Menu.screen=="garage" and #commands==count,"solo navigation resumes only after explicit leave")
        sameCounts(env,before,"postrace results and replay use existing widgets")
        Menu.SetSessionBridge(nil)
    end)
end

withMock(nil,function(env,UI,Menu)
    UI.Toggle(); Menu.Show(nil); UI.Start(); UI.Stop("rematch guard")
    UI.multiplayer,UI.liveSession=true,"AKT904"
    local session={phase="finishing",role="host",peer="Birch Vale",room={role="host",peer="Birch Vale",
        trackId="mirage_raceway"},liveMode=true,transportBusy=true,canLeave=true}
    local commands=0
    Menu.SetSessionBridge({view=function() return session end,action=function()
        commands=commands+1; return false,"postrace"
    end})
    Menu.RefreshResults()
    assert(not UI.restartButton:IsEnabled() and not Menu.view.resultChangeTrack:IsEnabled(),
        "host cannot replay or change map while final observations are draining")
    UI.restartButton.scripts.OnClick(UI.restartButton)
    assert(commands==0 and not UI.active,"stale replay callbacks revalidate copied capabilities")
    session.phase,session.canRematch,session.canChangeMap="postrace",true,true
    Menu.RefreshResults()
    assert(UI.restartButton:IsEnabled() and Menu.view.resultChangeTrack:IsEnabled(),
        "same results dialog responds when the backend opens postrace capabilities")
    UI.restartButton.scripts.OnClick(UI.restartButton)
    assert(commands==1 and not UI.active and UI.multiplayer and UI.summary:IsShown(),
        "a rejected multiplayer replay remains in results and never falls back to solo Start")
    Menu.SetSessionBridge(nil)
end)

-- A front end that cannot build hands the window back to the basic controls -----
withMock(nil, function(env, UI, Menu)
    assert(Menu.disabled and env.output[1]:find("menus unavailable", 1, true),
        "a build failure is reported once")
    UI.Toggle()
    assert(UI.window:IsShown() and UI.startButton:IsShown() and UI.trackButton:IsShown() and
           UI.kartButton:IsShown() and not (Menu.root and Menu.root:IsShown()), "the basic window remains usable")
    assert(not Menu.view.mainMenu or not Menu.view.mainMenu:IsShown(), "nothing the menus added covers the bar")
    UI.Start()
    assert(UI.active and UI.stopButton:IsShown(), "racing still starts")
    click(UI.stopButton)
    assert(not UI.active, "Stop still ends the run")
end, function(_, AK) AK.Presentation.KART_ORDER = nil end)

-- Sounds: menu clicks, countdown beeps, the finish fanfare, and a mute switch ------
withMock(nil, function(env, UI, Menu, AK)
    assert(#UISpecialFrames == 0, "the Escape that stops a run must not also close the window")
    UI.Toggle()
    assert(env.sounds[#env.sounds] == 850, "opening plays the menu-open sound")
    click(Menu.view.homeButtons[1])
    assert(env.sounds[#env.sounds] == 852, "menu buttons click")
    click(Menu.view.trackNext)
    env.sounds = {}
    click(Menu.view.race)
    for _ = 1, 200 do UI.OnUpdate(1 / 60) end
    assert(table.concat(env.sounds, ",") == "852,25477,25477,25477,25478",
        "Race! clicks, then the countdown ticks three times and sounds GO: " .. table.concat(env.sounds, ","))
    local Track = UI.track
    for _ = 1, 3 do
        for index = 1, 4 do
            local gate = Track.gates[index]
            UI.state.x, UI.state.y = (gate.ax + gate.bx) / 2 - gate.nx, (gate.ay + gate.by) / 2 - gate.ny
            UI.state.heading = gate.nx == 1 and 0 or gate.nx == -1 and math.pi or
                gate.ny == 1 and math.pi / 2 or -math.pi / 2
            UI.state.speed, UI.state.steering = 200, 0
            UI.OnUpdate(1 / 60)
        end
    end
    assert(UI.race.status == "finished" and env.sounds[#env.sounds] == 17316, "finishing plays the fanfare")
    local fanfares = #env.sounds
    UI.Toggle(); UI.Toggle()
    assert(UI.summary:IsShown() and Menu.screen == nil and env.sounds[#env.sounds] ~= 17316 and
           #env.sounds == fanfares + 1, "reopening shows the results again without another fanfare")
    click(find(env, UI.summary, "Main Menu")); click(Menu.view.homeButtons[5])
    click(Menu.view.sound)
    assert(AzerothKartDB.preferences.sound == false, "sound effects can be switched off and are saved")
    env.sounds = {}
    click(find(env, Menu.screens.settings, "Back")); click(Menu.view.homeButtons[1])
    click(Menu.view.trackNext); click(Menu.view.race)
    for _ = 1, 200 do UI.OnUpdate(1 / 60) end
    assert(#env.sounds == 0, "muted menus and countdown stay silent")
    UI.Stop("sound run")
end)

-- Passing a gate: its name and the run's time there at the top, with the
-- difference from the last lap at the same gate (green when faster, red when
-- slower), and the map's ping; gone after Menu.GATE_TOAST seconds. A lap's
-- last gate shows the lap's time. Presentation memory only; nothing new.
withMock(nil, function(env, UI, Menu)
    assert(Menu.splitText(1284) == "0:21.40" and Menu.splitText(1284, 1305) == "0:21.40   |cff66ee66-0.35|r"
        and Menu.splitText(1305, 1284) == "0:21.75   |cffff6655+0.35|r", "a split, and its difference coloured")
    UI.Toggle(); click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    for _ = 1, 200 do UI.OnUpdate(1 / 60) end
    local Track, view = UI.track, Menu.view
    local before = counts(env)
    local function cross(index, wait)
        for _ = 1, wait do UI.OnUpdate(1 / 60) end
        local gate = Track.gates[index]
        UI.state.x, UI.state.y = (gate.ax + gate.bx) / 2 - gate.nx, (gate.ay + gate.by) / 2 - gate.ny
        UI.state.heading = gate.nx == 1 and 0 or gate.nx == -1 and math.pi or
            gate.ny == 1 and math.pi / 2 or -math.pi / 2
        UI.state.speed, UI.state.steering = 200, 0
        UI.OnUpdate(1 / 60)
    end
    assert(not view.toastName:IsShown(), "no toast before a gate")
    env.sounds = {}
    cross(1, 30)
    local first = UI.checkpoints.lastTick - UI.laps.lapStartTick
    assert(UI.checkpoints.passed == 1 and view.toastName:IsShown() and view.toastPlate:IsShown()
        and view.toastName.text == Track.gates[1].name and view.toastSplit.text == Menu.splitText(first)
        and #env.sounds == 0, "the first gate shows its name and time silently")
    for _ = 1, 100 do UI.OnUpdate(1 / 60) end
    assert(not view.toastName:IsShown() and not view.toastSplit:IsShown(), "the toast goes after its moment")
    cross(2, 5); cross(3, 5); cross(4, 5)
    assert(UI.laps.completedLaps == 1 and view.toastName.text == Track.gates[4].name
        and view.toastSplit.text == Menu.splitText(UI.laps.lastLapTicks), "the lap's last gate: the lap's time")
    cross(1, 10)
    local second = UI.checkpoints.lastTick - UI.laps.lapStartTick
    assert(second < first and view.toastSplit.text == Menu.splitText(second, first)
        and view.toastSplit.text:find("|cff66ee66-", 1, true), "faster than the last lap: green")
    cross(2, 150) -- later than the last lap reached it
    assert(view.toastSplit.text:find("|cffff6655+", 1, true), "slower: red")
    sameCounts(env, before, "gate toasts reuse their pieces")
    UI.Stop("gate toasts")
end)

-- Exact solo split ticks survive 30fps and a five-step catch-up callback.
for _,steps in ipairs({2,5}) do
    withMock(nil, function(env, UI, Menu)
        UI.Toggle(); click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
        for _=1,200 do UI.OnUpdate(1/60) end
        local gate,view=UI.track.gates[1],Menu.view
        local before,tick,start=counts(env),UI.state.tick,UI.laps.lapStartTick
        UI.state.x,UI.state.y=(gate.ax+gate.bx)/2-gate.nx,(gate.ay+gate.by)/2-gate.ny
        UI.state.heading=gate.nx==0 and (gate.ny>0 and math.pi/2 or -math.pi/2)
            or (gate.nx>0 and 0 or math.pi)
        UI.state.speed=180
        env.sounds={}
        UI.OnUpdate(steps/60)
        assert(UI.checkpoints.passed==1 and UI.state.tick==tick+steps)
        assert(view.lapSplits[1]==tick+1-start and view.toastSplit.text==Menu.splitText(tick+1-start),
            "split is the first crossing tick, not the callback's last tick: "..steps)
        local sounds=#env.sounds
        Menu.RefreshRaceHud();Menu.RefreshRaceHud()
        assert(#env.sounds==sounds and sounds==0,"crossing and rendering gates stay silent")
        sameCounts(env,before,"fixed-step gate observation allocates no widgets")
        UI.Stop("exact gate timing")
    end)
end

-- Two closely spaced fixture gates can pass in one catch-up callback.
-- Each crossing keeps its own tick; the latest toast is visible, without sound.
withMock(nil, function(env, UI, Menu)
    UI.Toggle(); click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    for _=1,200 do UI.OnUpdate(1/60) end
    local gate,near,view=UI.track.gates[1],{},Menu.view
    for key,value in pairs(gate) do near[key]=value end
    near.name="Near next gate"
    near.ax,near.ay=gate.ax+gate.nx*3,gate.ay+gate.ny*3
    near.bx,near.by=gate.bx+gate.nx*3,gate.by+gate.ny*3
    UI.track.gates[2]=near
    local tick,start,before=UI.state.tick,UI.laps.lapStartTick,counts(env)
    UI.state.x,UI.state.y=(gate.ax+gate.bx)/2-gate.nx,(gate.ay+gate.by)/2-gate.ny
    UI.state.heading=gate.nx==0 and (gate.ny>0 and math.pi/2 or -math.pi/2)
        or (gate.nx>0 and 0 or math.pi)
    UI.state.speed=180;env.sounds={}
    UI.OnUpdate(5/60)
    assert(UI.checkpoints.passed==2 and view.lapSplits[1]==tick+1-start
        and view.lapSplits[2]==tick+2-start and view.toastName.text==near.name,
        "both fixed-step crossings are retained with their exact ticks")
    assert(#env.sounds==0,"multiple gate crossings stay silent")
    Menu.RefreshRaceHud()
    assert(#env.sounds==0,"rendering the latest gate stays silent")
    sameCounts(env,before,"two passes reuse the toast and gate pool")
    UI.Stop("multiple gate timing")
end)

-- Live copied snapshots contain no exact pass event ticks. Show the latest
-- observed gate without inventing a numeric split or filling solo history.
withMock(nil, function(env, UI, Menu)
    UI.Toggle(); click(Menu.view.homeButtons[1]); click(Menu.view.trackNext); click(Menu.view.race)
    for _=1,200 do UI.OnUpdate(1/60) end
    local history,before=Menu.sprintSplits,counts(env)
    UI.multiplayer,UI.liveActive=true,true
    UI.checkpoints.passed,UI.checkpoints.nextGate=1,2
    env.sounds={}
    Menu.RefreshRaceHud()
    assert(Menu.view.toastName.text==UI.track.gates[1].name and Menu.view.toastSplit.text=="Checkpoint passed"
        and Menu.view.lapSplits==nil and Menu.view.lastLapSplits==nil and Menu.sprintSplits==history,
        "live feedback is name-only and never stores approximate split history")
    Menu.RefreshRaceHud()
    assert(#env.sounds==0,"copied live gate observations stay silent")
    sameCounts(env,before,"live name-only feedback reuses the toast")
    UI.multiplayer,UI.liveActive=false,false
    UI.Stop("live gate feedback")
end)

-- The shared starting grid is a race scene without solo simulation. Showing
-- that canvas must not invoke Leave merely because active is still false.
withMock(nil,function(env,UI,Menu)
    UI.Toggle(); Menu.Show("multiplayer")
    local before=counts(env)
    local commands={}
    local session={phase="coordinating",liveMode=true,transportBusy=true,canLeave=true,
        clock={phase="armed"},grid={ready=true,staged=true,cue="3"}}
    Menu.SetSessionBridge({view=function() return session end,action=function(action)
        commands[#commands+1]=action; return true
    end})
    local state,race,clock=UI.state,UI.race,UI.clock
    UI.gridStaged,UI.liveArmed,UI.multiplayer,UI.liveSession=true,true,true,"GRID01"
    UI.gridView=session.grid
    Menu.Sync(); Menu.RefreshRaceHud()
    assert(Menu.screen==nil and not Menu.root:IsShown() and Menu.overlay:IsShown()
        and UI.stopButton:IsShown() and not UI.startButton:IsShown(),
        "a staged grid uncovers the race canvas and Stop before simulation starts")
    assert(Menu.view.lap.text=="STARTING GRID" and Menu.view.time.text=="0:00.0"
        and Menu.view.best.text=="HOLD W/UP FOR GO",
        "grid HUD describes the pending start rather than an old lap or race time")
    Menu.Show("home")
    assert(Menu.screen==nil and #commands==0,
        "grid canvas transitions and attempts to cover it never implicitly send Leave")
    assert(UI.state==state and UI.race==race and UI.clock==clock and not UI.active,
        "grid navigation leaves authoritative state untouched")
    env.sounds={}
    Menu.OnCue("GET READY"); Menu.OnCue("3"); Menu.OnCue("2"); Menu.OnCue("1"); Menu.OnCue("GO")
    assert(table.concat(env.sounds,",")=="25477,25477,25477,25478",
        "shared grid has only the three numeric countdown beeps and GO")
    sameCounts(env,before,"shared grid scene and HUD")
    UI.gridStaged,UI.liveArmed,UI.multiplayer,UI.liveSession=false,false,false,nil
    UI.gridView=nil
    Menu.SetSessionBridge(nil)
end)

-- Missing client templates fall back to plain panel buttons -----------------------
withMock(nil, function(env, UI, Menu)
    assert(not Menu.disabled and Menu.view.homeButtons[1].template == "UIPanelButtonTemplate",
        "the Game Menu button template is optional")
end, function(env) env.refuseTemplate = "MainMenuFrameButtonTemplate" end)

withMock(nil, function(env, UI, Menu)
    UI.Toggle(); Menu.Show("garage")
    local before = counts(env)
    for _,choice in ipairs({{"steam_tank","Heavy"}, {"dwarven_biker","Agile"},
            {"goblin_mortar_trike","Balanced"}, {"goblin_drag_car","Balanced"}}) do
        Menu.ChooseKart(choice[1])
        assert(UI.kartId == choice[1])
        assert(Menu.view.kartHandling.text:find(choice[2],1,true),
            "the picker names the actual selected handling profile")
        assert(not UI.active, "browsing profiles never starts a race")
    end
    sameCounts(env,before,"handling descriptions reuse existing text")
end)

-- The kart screen's handling bars: four windows of six at the Balanced
-- kart's value, one more or fewer per 4%, from Physics' own profiles.
withMock(nil, function(env, UI, Menu, AK)
    local function near(a, b) return math.abs(a - b) < 1e-9 end
    assert(near(Menu.statFill(200, 200), 4 / 6) and near(Menu.statFill(208, 200), 5 / 6)
        and near(Menu.statFill(142.6, 155), 2 / 6) and near(Menu.statFill(2.808, 2.6), 1)
        and near(Menu.statFill(400, 200), 1) and near(Menu.statFill(0, 200), 0.5 / 6),
        "four windows at par, one per 4%, between half a window and the full bar")
    assert(Menu.statFill(nil, 200) == nil and Menu.statFill(200, 0) == nil and Menu.statFill(0 / 0, 200) == nil
        and Menu.statFill(200, nil) == nil, "a value that cannot be read fills nothing")
    UI.Toggle(); Menu.Show("garage")
    local before = counts(env)
    local par = AK.Physics.GetHandling(nil)
    local windows = {}
    for _,id in ipairs({"steam_tank", "dwarven_biker", "goblin_mortar_trike"}) do
        Menu.ChooseKart(id)
        local profile = AK.Physics.GetHandling(id)
        assert(Menu.view.kartHandling.text == "Handling: " .. profile.name, "the bars name the kart's profile")
        local row = {}
        for index,bar in ipairs(Menu.view.statBars) do
            local share = Menu.statFill(profile[bar.stat.key], par[bar.stat.key])
            assert(bar.label.text == Menu.KART_STATS[index].label and bar.label:IsShown()
                and bar.empty:IsShown() and bar.fill:IsShown(), "label, empty bar and fill are shown")
            assert(bar.empty.texturePath == Menu.STATS_PATH and bar.empty.texCoords[3] == 0
                and bar.empty.texCoords[4] == 0.5 and bar.fill.texturePath == Menu.STATS_PATH
                and bar.fill.texCoords[3] == 0.5 and bar.fill.texCoords[4] == 1, "the atlas' two rows")
            assert(near(bar.fill.width, Menu.STAT_WIDTH * share) and near(bar.fill.texCoords[2], Menu.STAT_U * share)
                and bar.fill.height == Menu.STAT_HEIGHT, "the full bar is cropped to the kart's share")
            row[#row + 1] = math.floor(share * Menu.STAT_SEGMENTS + 0.5)
        end
        windows[id] = table.concat(row, ",")
        assert(not UI.active, "browsing the bars never starts a race")
    end
    assert(windows.steam_tank == "5,2,2,6" and windows.dwarven_biker == "3,6,6,2"
        and windows.goblin_mortar_trike == "4,4,4,4",
        "Heavy, Agile and Balanced: speed, acceleration, turning, braking")
    sameCounts(env, before, "the bars are created once and only refilled")
end)

-- If the bars' picture cannot load, the line tells the tradeoffs in words.
withMock(nil, function(env, UI, Menu)
    UI.Toggle(); Menu.Show("garage"); Menu.ChooseKart("steam_tank")
    assert(Menu.view.statsReady == false and Menu.view.kartHandling.text:find("Heavy | Faster cruise", 1, true),
        "the words stand in for the bars")
    for _,bar in ipairs(Menu.view.statBars) do
        assert(not bar.label:IsShown() and not bar.empty:IsShown() and not bar.fill:IsShown(), "no empty bars shown")
    end
    env.textureModes[Menu.STATS_PATH] = nil              -- it would load now
    Menu.ChooseKart("dwarven_biker")
    assert(Menu.view.statsReady == false and not Menu.view.statBars[1].fill:IsShown()
        and Menu.view.kartHandling.text:find("Agile | Quicker launch", 1, true), "a failed load is not retried")
end, function(env, namespace) env.textureModes[namespace.Menu.STATS_PATH] = "false" end)

withMock(nil, function(env, UI, Menu, AK)
    local rows={{playerName="First Racer",totalTicks=2400,finishedAt=1792756800}}
    local reads=0
    AK.SoloRecords={GetView=function()
        reads=reads+1
        return {scope="community",publication="Automatic sharing connected",writable=true,
            rows=rows,connected=2,queued=1}
    end,FormatTime=function(ticks) return tostring(ticks) end,
        FormatDate=function(epoch) return tostring(epoch) end}
    UI.Toggle();Menu.Show("highscores")
    local before=counts(env)
    assert(Menu.view.highscoreRows[1].name.text=="First Racer")
    rows[1]={playerName="New Leader",totalTicks=2300,finishedAt=1792756801}
    Menu.OnScoresChanged()
    assert(Menu.view.highscoreRows[1].name.text=="New Leader"
        and Menu.view.highscoreScope.text:find("Shared community scores",1,true)
        and Menu.view.highscoreStatus.text:find("2 connected",1,true),
        "a received score refreshes the visible board without another click")
    Menu.Show("home")
    local oldReads=reads
    Menu.OnScoresChanged()
    assert(Menu.screen=="home" and reads==oldReads,
        "background synchronization does not open or refresh a hidden board")
    sameCounts(env,before,"automatic board refresh reuses pooled rows")
end)

-- The Scarlet Crusade Cup: its heading and its four sprints, Scarlet
-- Graveyard, Library, Armory and Cathedral, none coming soon; a sprint's
-- race lines count its gates instead of laps, and its saved board says it
-- holds one-run times.
withMock(nil, function(env, UI, Menu, AK)
    UI.Toggle(); click(Menu.view.homeButtons[1])
    local function ready(id)
        local row = Menu.TrackRow(id)
        return row and row.track and row.track.id == id and row:IsEnabled() and row.tag.text == "" and row
    end
    assert(ready("scarlet_graveyard") and ready("scarlet_library") and ready("scarlet_armory")
        and ready("scarlet_cathedral") and Menu.TrackRow("scarlet_cathedral").detail.text == "Sprint | 4 gates",
        "the cup lists its four sprints, none of them coming soon")
    local rows = Menu.trackRows()
    local last = #rows - 4                          -- before the Road to Hyjal's heading and its three
    assert(rows[last - 8].heading == "Scarlet Crusade Cup" and rows[last - 7].track.id == "scarlet_graveyard"
        and rows[last - 6].track.id == "scarlet_library" and rows[last - 5].track.id == "scarlet_armory"
        and rows[last - 4].track.id == "scarlet_cathedral", "the third cup's heading, then its four sprints")
    -- Both reviewed Battlegrounds Cup courses are selectable.
    assert(rows[last - 3].heading == "Battlegrounds Cup" and rows[last - 2].track.id == "warsong_gulch"
        and ready("warsong_gulch"), "the fourth cup lists Warsong Gulch as a ready track")
    local arathiCourse = AK.Courses.get("arathi_basin")
    assert(rows[last - 1].track.id == "arathi_basin" and ready("arathi_basin")
        and not arathiCourse.soon, "then the playable Arathi Basin")
    -- Alterac Valley is the third registered Battlegrounds course.
    local alteracCourse = AK.Courses.get("alterac_valley")
    assert(rows[last].track.id == "alterac_valley" and not alteracCourse.soon and ready("alterac_valley"),
        "then the playable Alterac Valley")
    -- The Road to Hyjal: its heading, then Winterspring (at the top, as the
    -- owner asked), Felwood and Mount Hyjal, zone runs.
    assert(rows[#rows - 3].heading == "Road to Hyjal", "the fifth cup's heading")
    for index,id in ipairs({"winterspring", "felwood", "mount_hyjal"}) do
        assert(rows[#rows - 3 + index].track.id == id and ready(id)
            and Menu.TrackRow(id).detail.text == "Sprint | 8 gates", "the fifth cup lists " .. id .. " as a ready sprint")
    end
    local warsong, arathi, alterac, winter, felwood, hyjal
    for _,track in ipairs(Menu.TRACKS) do
        if track.id == "warsong_gulch" then warsong = track elseif track.id == "arathi_basin" then arathi = track
        elseif track.id == "alterac_valley" then alterac = track elseif track.id == "felwood" then felwood = track
        elseif track.id == "mount_hyjal" then hyjal = track elseif track.id == "winterspring" then winter = track end
    end
    assert(winter and Menu.TRACKS[#Menu.TRACKS - 2] == winter and #winter.facts == 3
        and winter.blurb:find("Everlook", 1, true) and winter.blurb:find("Frostwhisper Gorge", 1, true)
        and winter.blurb:find("Darkwhisper Gorge", 1, true) and winter.blurb:find("tunnel to Hyjal", 1, true)
        and Menu.PREVIEW_CELLS[winter.cell].path:find("Winterspring\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[winter.cell].width == 320 and Menu.PREVIEW_CELLS[winter.cell].height == 320,
        "Winterspring's copy and its preview of the bridge over the gorge")
    assert(hyjal and Menu.TRACKS[#Menu.TRACKS] == hyjal and #hyjal.facts == 3
        and hyjal.blurb:find("Winterspring", 1, true) and hyjal.blurb:find("Dae'gun", 1, true)
        and hyjal.blurb:find("raid entrance", 1, true)
        and Menu.PREVIEW_CELLS[hyjal.cell].path:find("MountHyjal\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[hyjal.cell].width == 320 and Menu.PREVIEW_CELLS[hyjal.cell].height == 320,
        "Mount Hyjal's copy and its preview of the road under the World Tree")
    assert(felwood and Menu.TRACKS[#Menu.TRACKS - 1] == felwood and #felwood.facts == 3
        and felwood.blurb:find("Emerald Sanctuary", 1, true) and felwood.blurb:find("Jaedenar", 1, true)
        and felwood.blurb:find("Timbermaw Hold", 1, true)
        and Menu.PREVIEW_CELLS[felwood.cell].path:find("Felwood\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[felwood.cell].width == 320 and Menu.PREVIEW_CELLS[felwood.cell].height == 320,
        "Felwood's copy and its preview of the road through the woods")
    assert(warsong and #warsong.facts == 3 and warsong.blurb:find("Silverwing Hold", 1, true)
        and Menu.PREVIEW_CELLS[warsong.cell].path:find("WarsongGulch\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[warsong.cell].width == 160 and Menu.PREVIEW_CELLS[warsong.cell].height == 320,
        "Warsong's copy and its twice-as-tall preview")
    assert(alterac and Menu.TRACKS[#Menu.TRACKS - 3] == alterac and #alterac.facts == 3
        and alterac.blurb:find("Frostwolf", 1, true) and alterac.blurb:find("Field of Strife", 1, true)
        and alterac.blurb:find("Dun Baldar", 1, true)
        and Menu.PREVIEW_CELLS[alterac.cell].path:find("AlteracValley\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[alterac.cell].width == 320 and Menu.PREVIEW_CELLS[alterac.cell].height == 320,
        "Alterac Valley's copy and its square preview of the Field of Strife")
    assert(arathi and Menu.TRACKS[#Menu.TRACKS - 4] == arathi and #arathi.facts == 3
        and arathi.blurb:find("Gold Mine", 1, true) and arathi.blurb:find("Lumber Mill", 1, true)
        and Menu.PREVIEW_CELLS[arathi.cell].path:find("ArathiBasin\\Preview.tga", 1, true)
        and Menu.PREVIEW_CELLS[arathi.cell].width == 320 and Menu.PREVIEW_CELLS[arathi.cell].height == 320,
        "Arathi Basin's copy and its square preview")
    local course = AK.Courses.get("warsong_gulch")
    course.soon = true
    local gated = Menu.trackRows()
    course.soon = nil
    assert(#gated == #rows and gated[last - 3].heading == "Battlegrounds Cup"
        and gated[last - 2].track.id == arathiCourse.id and gated[last - 1].track.id == alteracCourse.id
        and gated[last].soon == course,
        "an explicitly gated course takes its ready row's place while Arathi remains available")
    click(Menu.TrackRow("arathi_basin"))
    assert(UI.trackId == "arathi_basin" and Menu.previewReady and not UI.track.layered
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "selecting Arathi builds its circuit and shows its square preview")
    click(Menu.TrackRow("alterac_valley"))
    assert(UI.trackId == "alterac_valley" and Menu.previewReady and UI.track.open and UI.track.laps==1
        and UI.tilesLoaded==alteracCourse.tiles and type(UI.track.iceAt)=="function"
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "selecting Alterac loads the open sprint, its tile set and ice query")
    for _,zone in ipairs({"winterspring", "felwood", "mount_hyjal"}) do
        local zoneCourse = AK.Courses.get(zone)
        click(Menu.TrackRow(zone))
        assert(UI.trackId == zone and Menu.previewReady and UI.track.open and UI.track.laps==1
            and UI.tilesLoaded==zoneCourse.tiles and UI.canopy==zoneCourse.canopy and UI.track.iceAt==nil
            and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
            "selecting " .. zone .. " loads the zone run, its pictures and its canopy, no ice, and shows its preview")
    end
    click(Menu.TrackRow("warsong_gulch"))
    assert(UI.trackId == "warsong_gulch" and Menu.previewReady and UI.track.layered
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE / 2 and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "selecting Warsong builds its floor-aware geometry and displays the tall preview")
    click(Menu.TrackRow("scarlet_cathedral"))
    assert(UI.trackId == "scarlet_cathedral" and Menu.previewReady
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE / 2 and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "the Cathedral shows its twice-as-tall preview")
    click(Menu.TrackRow("scarlet_armory"))
    assert(UI.trackId == "scarlet_armory" and Menu.previewReady
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "the Armory shows its square preview")
    click(Menu.TrackRow("scarlet_library"))
    assert(UI.trackId == "scarlet_library" and Menu.previewReady
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE,
        "the Library shows its square preview")
    click(Menu.TrackRow("scarlet_graveyard"))
    assert(UI.trackId == "scarlet_graveyard" and Menu.previewReady
        and Menu.view.trackPreview.width == Menu.PREVIEW_SIZE and Menu.view.trackPreview.height == Menu.PREVIEW_SIZE / 2,
        "choosing it shows its twice-as-wide preview")
    local lap, time, gates = Menu.raceLines(nil, nil)
    assert(lap == "SPRINT" and time == "0:00.0" and gates == "GATES 0/3", "before the sprint: its gates, no laps")
    local running = {status="running", targetLaps=1, totalTicks=754, laps={completedLaps=0, checkpoints={passed=2}}}
    lap, time, gates = Menu.raceLines(running, running.laps)
    assert(lap == "SPRINT" and time == "0:12.6" and gates == "GATES 2/3", "a running sprint counts its gates")
    local finished = {status="finished", targetLaps=1, totalTicks=1830, laps={completedLaps=1, checkpoints={passed=0}}}
    lap, time, gates = Menu.raceLines(finished, finished.laps)
    assert(lap == "FINISHED" and time == "0:30.50" and gates == "GATES 3/3", "a finished sprint")
    local before = counts(env)
    AK.SoloRecords = {GetView=function(id)
        return {scope="local", writable=true, rows={}, trackId=id,
            context={trackId=id, lapCount=(id:find("^scarlet_") or id=="alterac_valley") and 1 or 3}}
    end}
    Menu.Show("home"); click(Menu.view.homeButtons[6])
    local SPRINT = "Fastest completed sprints, one run each, for the current rules"
    local THREE = "Fastest completed three-lap totals for the current rules"
    assert(Menu.screen == "highscores" and Menu.view.highscoreTitle.text == "Scarlet Graveyard"
        and Menu.view.highscoreRule.text == SPRINT, "the Graveyard's saved board holds one-run sprint times")
    local names = {}
    for _,track in ipairs(Menu.TRACKS) do names[track.id] = track.name end
    for _,id in ipairs({"scarlet_library", "scarlet_armory", "scarlet_cathedral", "warsong_gulch", "arathi_basin",
        "alterac_valley", "mirage_raceway"}) do
        click(Menu.TrackRow(id))
        local sprint = id:find("^scarlet_") or id == "alterac_valley"
        assert(Menu.boardTrackId == id and Menu.view.highscoreTitle.text == names[id]
            and Menu.view.highscoreRule.text == (sprint and SPRINT or THREE), id .. ": its board and its rule")
    end
    course.soon = true
    local gated = Menu.TrackRow("warsong_gulch")
    assert(gated and not gated.track and not gated:IsEnabled(), "an explicitly gated course has no board")
    click(gated)
    assert(Menu.boardTrackId == "mirage_raceway", "and choosing it shows nothing new")
    course.soon = nil
    sameCounts(env, before, "the board's rule line reuses its label")
end)

-- Results celebrations: a new personal best high on the shared board -------
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    UI.Toggle()
    local view = Menu.view
    local saved = {saved=true, totalTicks=1830, playerName="Lene Conradi", message="Top 3 in known shared scores! #2 | Personal best saved: 0:30.50"}
    -- A navigation board of `count` racers, the player's new row at `rank` (the newest
    -- row with the run's total; never used to infer the finish's identity).
    local function board(rank, count, scope)
        local rows = {}
        for index=1,count do
            rows[index] = {playerName="Racer " .. index, totalTicks=1700 + index * 20, finishedAt=1000 + index}
        end
        if count > rank then rows[rank + 1].totalTicks = 1830 end    -- an older equal total, below
        rows[rank] = {playerName="Lene Conradi", totalTicks=1830, finishedAt=5000}
        return {scope=scope or "community", rows=rows, context={lapCount=3}}
    end
    local shown
    AK.SoloRecords = {GetView=function() return shown end, PlayerName=function() return "Lene Conradi" end,
        FormatTime=function(ticks) return Menu.formatTime(ticks / 60) end, FormatDate=function() return "2026-10-26" end}
    local race = {status="finished", targetLaps=3, totalTicks=1830, laps={completedLaps=3, lastLapTicks=600,
        bestLapTicks=600, checkpoints={passed=0}}}
    -- (Showing the results calls Menu.OnResults, as UI does at a finish.)
    local function finish(rank, count, scope)
        shown = board(rank, count, scope)
        saved.placement = scope ~= "local" and {scope="known_board", rank=rank, knownPlayers=count} or nil
        UI.race, UI.scoreResult, UI.multiplayer = {status=race.status, targetLaps=3, totalTicks=1830, laps=race.laps},
            saved, false
        if UI.summary.shown then Menu.OnResults() else UI.summary:Show() end
    end
    assert(Menu.scorePlacement(saved, "mirage_raceway") == nil, "no exact metadata, no guessed place")
    shown = board(2, 14)
    shown.rows[1] = {playerName="Someone Else", totalTicks=1830, finishedAt=9000}
    assert(Menu.scorePlacement(saved, "mirage_raceway") == nil, "equal-time other player never congratulates this finish")
    saved.placement = {scope="known_board", rank=2, knownPlayers=14}
    local placement = Menu.scorePlacement(saved, "mirage_raceway")
    assert(placement.rank == 2 and placement.count == 14 and placement.shared and placement.kind == "top3",
        "exact local finish metadata gives #2 despite a newer equal-time row")
    assert(Menu.scorePlacement({saved=false, totalTicks=1830}, "mirage_raceway") == nil
        and Menu.scorePlacement({saved=true}, "mirage_raceway") == nil, "only a saved new best has a place")
    local kinds = {}
    for _,case in ipairs({{1, 9}, {1, 1}, {3, 9}, {7, 20}, {11, 20}}) do
        shown = board(case[1], case[2])
        saved.placement = {scope="known_board", rank=case[1], knownPlayers=case[2]}
        kinds[#kinds + 1] = Menu.scorePlacement(saved, "x").kind
    end
    shown = board(1, 3, "local")
    saved.placement = nil
    kinds[#kinds + 1] = Menu.scorePlacement(saved, "x") and "best" or "none"
    assert(table.concat(kinds, ",") == "record,first,top3,top10,best,none",
        "#1, alone at #1, top three, top ten, below; a local board only says best: " .. table.concat(kinds, ","))

    local before = counts(env)
    local sounds = #env.sounds
    finish(2, 14)
    assert(view.banner.text == "TOP 3!" and visible(view.banner) and view.bannerSub.text == "#2 of 14 in known shared scores",
        "a top-three best gets the banner and its place")
    assert(visible(view.medal) and view.medal.texturePath == Menu.CELEBRATION_PATH
        and table.concat(view.medal.texCoords, ",") == table.concat(Menu.CELEBRATION_COORDS.silver, ",")
        and visible(view.rays) and not visible(view.medalRank), "#2 wears the silver medal on the sunburst")
    assert(UI.summary.height == 420 and UI.summaryTitle.point[5] == -104 and view.resultScore.text == saved.message,
        "the dialog grows for the banner, UI's title moves under it, the save notice stays")
    assert(#env.sounds == sounds + 1 and env.sounds[#env.sounds] == 31578,
        "the top-three sound plays in place of the finish fanfare")
    assert(view.highscoresButton.locked and view.highscoresButton.enabled, "the board's button invites a look")
    -- The motion: the medal pops, confetti falls and is gone within three seconds.
    Menu.AnimateResults(0.1)
    assert(view.medal.width > 84 * 0.4 and view.medal.width < 84 * 1.15, "the medal grows in")
    local falling = 0
    for _,piece in ipairs(view.confetti) do if piece.shown then falling = falling + 1 end end
    Menu.AnimateResults(0.5)
    for _,piece in ipairs(view.confetti) do if piece.shown then falling = falling + 1 end end
    assert(falling > 0 and view.rays.rotation and view.rays.rotation > 0, "confetti falls and the sunburst turns")
    for _=1,40 do Menu.AnimateResults(0.1) end
    for _,piece in ipairs(view.confetti) do assert(not piece.shown, "the confetti has gone") end
    assert(view.medal.width == 84 and visible(view.medal), "the medal stays, at its size")
    -- Reopened: the same celebration, still, with no second sound.
    sounds = #env.sounds
    Menu.OnResults()
    assert(#env.sounds == sounds and view.banner.text == "TOP 3!", "reopening shows it again without a sound")
    shown = board(1, 1)
    shown.rows[1].playerName = "Someone Else"
    Menu.OnScoresChanged(); Menu.RefreshResults(); Menu.OnResults()
    assert(view.bannerSub.text == "#2 of 14 in known shared scores" and #env.sounds == sounds,
        "receive/cache changes cannot reinterpret a captured placement or replay congratulations")

    finish(1, 9)
    assert(view.banner.text == "NEW #1!" and table.concat(view.medal.texCoords, ",")
        == table.concat(Menu.CELEBRATION_COORDS.gold, ","), "#1 of several: gold")
    finish(1, 1)
    assert(view.banner.text == "FIRST ON THE BOARD!", "alone at #1: first on the board")
    finish(3, 9)
    assert(table.concat(view.medal.texCoords, ",") == table.concat(Menu.CELEBRATION_COORDS.bronze, ","), "#3: bronze")
    sounds = #env.sounds
    finish(7, 20)
    assert(view.banner.text == "TOP 10!" and view.medalRank.text == "#7" and visible(view.medalRank)
        and table.concat(view.medal.texCoords, ",") == table.concat(Menu.CELEBRATION_COORDS.wreath, ",")
        and env.sounds[#env.sounds] == 878, "top ten: the wreath with the rank in it, its own sound")
    -- Below the top ten, or on this computer's own board: no banner; the
    -- notice in gold, the plain dialog, the finish fanfare.
    sounds = #env.sounds
    finish(11, 20)
    assert(not visible(view.banner) and not visible(view.medal) and not visible(view.rays)
        and UI.summary.height == 336 and view.resultScore.textColor
        and view.resultScore.textColor[1] == 1 and env.sounds[#env.sounds] == 17316,
        "a best off the top ten: a gold notice, no banner, the fanfare")
    finish(1, 3, "local")
    assert(not visible(view.banner) and UI.summary.height == 336 and not view.highscoresButton.locked,
        "a local best: no banner")
    -- A course whose times are not exchanged (Felwood): the finish is placed
    -- on the saved board, and the banner says whose board that is.
    finish(1, 1, "local")
    saved.placement = {scope="known_board", rank=1, knownPlayers=1, own=true}
    local own = Menu.scorePlacement(saved, "felwood")
    assert(own.own == true and own.shared == false and own.kind == "first" and own.rank == 1 and own.count == 1,
        "an own-board placement is not a shared one")
    Menu.OnResults()
    assert(visible(view.banner) and view.banner.text == "FIRST ON THE BOARD!"
        and view.bannerSub.text == "#1 of 1 on your own board" and view.highscoresButton.locked,
        "an unshared course's best is celebrated on the player's own board")
    saved.placement = {scope="known_board", rank=2, knownPlayers=3, own=true}
    Menu.OnResults()
    assert(view.banner.text == "TOP 3!" and view.bannerSub.text == "#2 of 3 on your own board",
        "a second character's place among the account's own")
    saved.placement = nil
    Menu.OnResults()
    assert(not visible(view.banner), "and without a placement, no banner")
    UI.scoreResult = {message="Total 0:30.50 | Personal best unchanged", totalTicks=1830}
    Menu.OnResults()
    assert(not visible(view.banner) and view.resultScore.textColor[1] == 0.5, "no best: the plain grey notice")
    -- Every celebration above reused the window's pieces.
    sameCounts(env, before, "celebrations reuse their pooled pieces")

    -- The board's button: the run's own board, at the player's page, their row in gold.
    finish(12, 20)
    AK.SoloRecords.PlayerName = function() error("finish identity must not be read again") end
    click(view.highscoresButton)
    assert(Menu.screen == "highscores" and not UI.summary.shown and Menu.highscorePage == 2,
        "the board opens at the page with the player's row")
    local own = view.highscoreRows[2]
    assert(own.name.text == "Lene Conradi" and own.name.textColor[1] == 1 and own.name.textColor[3] == 0
        and view.highscoreRows[1].name.textColor[3] == 1, "the player's row in gold, the others white")
end)

withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    UI.Toggle()
    local view = Menu.view
    AK.SoloRecords = {GetView=function() return {scope="community", rows={{playerName="Lene Conradi", totalTicks=1830,
        finishedAt=5000}}} end, PlayerName=function() return "Lene Conradi" end}
    UI.race, UI.scoreResult, UI.multiplayer = {status="finished", targetLaps=3, totalTicks=1830,
        laps={completedLaps=3, lastLapTicks=600, checkpoints={passed=0}}},
        {saved=true, totalTicks=1830, playerName="Lene Conradi", placement={scope="known_board", rank=1, knownPlayers=1}}, false
    env.textureModes[Menu.CELEBRATION_PATH] = "false"
    UI.summary:Show()
    assert(view.banner.text == "FIRST ON THE BOARD!" and visible(view.banner) and not visible(view.medal)
        and not visible(view.rays), "a refused picture leaves the banner alone")
    local calls = env.textureCalls
    env.textureModes[Menu.CELEBRATION_PATH] = nil
    Menu.fanfareRace = nil
    Menu.OnResults()
    assert(env.textureCalls == calls and not visible(view.medal), "the picture is not tried again")
end)

-- Two-player race screens: the HUD's place, the results' racers -----------------
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    UI.Toggle()
    local view, P = Menu.view, AK.Presentation
    local track = UI.track
    local gates = #track.gates
    AK.SoloRecords = {GetView=function() return {rows={}} end, PlayerName=function() return "Lene Conradi" end}
    local live = {phase="running", peer="Amber Stone", peerKartId="steam_tank", remote={x=0, y=0, completedLaps=0,
        passed=0, status="running", tick=10}}
    local before = counts(env)
    UI.multiplayer, UI.liveView = true, live
    UI.race = {status="running", targetLaps=3, totalTicks=600, laps={completedLaps=1, checkpoints={passed=1}}}
    UI.laps = UI.race.laps
    UI.state.x, UI.state.y = track.gates[2].ax, track.gates[2].ay
    UI.opponentWorldX, UI.opponentWorldY = nil, nil
    Menu.RefreshRaceHud()
    -- (The race overlay itself shows only in the race scene.)
    assert(view.position.text == "1st" and view.position.shown and view.positionOf.text == "of 2 (est.)",
        "a lap and a gate ahead of the friend: 1st")
    live.remote.completedLaps, live.remote.passed = 1, 2
    Menu.RefreshRaceHud()
    assert(view.position.text == "2nd", "the friend a gate further on: 2nd")
    live.remote.status, live.remote.completedLaps, live.remote.passed, live.remote.tick = "finished", 3, 0, 2400
    Menu.RefreshRaceHud()
    assert(view.position.text == "2nd", "a finished friend is ahead of a racer still racing")
    sameCounts(env, before, "the HUD's place creates nothing")

    -- Final rows use the controller's retained snapshot, not transient HUD order.
    local function results(myStatus, peerStatus, mine, peer, myRank, peerRank, tied)
        local here={name="You",localPlayer=true,status=myStatus,totalTicks=mine,rank=myRank,tie=tied}
        local there={name="Amber Stone",localPlayer=false,status=peerStatus,totalTicks=peer,rank=peerRank,tie=tied}
        return {session="OLD001",complete=myStatus=="finished" and peerStatus=="finished",
            rows=peerRank==1 and myRank==2 and {there,here} or {here,there}}
    end
    UI.race = {status="finished", targetLaps=3, totalTicks=2280, laps={completedLaps=3, lastLapTicks=700,
        checkpoints={passed=0}}}
    UI.laps = UI.race.laps
    UI.multiplayerResults = results("finished","pending",2280,nil)
    local sounds = #env.sounds
    UI.summary:Show()
    assert(view.banner.text=="FINISHED!" and view.bannerSub.text=="Waiting for Amber Stone to finish"
        and not visible(view.medal) and #env.sounds==sounds+1 and env.sounds[#env.sounds]==17316,
        "pending peer finish gets no ranked win or medal")
    assert(view.standings[1].left.text:find("--",1,true)
        and view.standings[1].right.text=="0:38.00"
        and view.standings[2].right.text:find("Waiting for finish",1,true),
        "pending rows retain unknown places instead of inventing a loser")
    assert(not view.highscoresButton.enabled and view.resultScore.text:find("unverified",1,true),
        "multiplayer results visibly retain the unverified note")
    sounds = #env.sounds
    UI.multiplayerResults=results("finished","finished",2280,2379,1,2,false)
    UI.liveView=nil
    Menu.RefreshResults()
    assert(view.banner.text=="1st PLACE!" and view.bannerSub.text=="Amber Stone finished 1.65s behind you"
        and view.standings[2].right.text=="0:39.65" and visible(view.medal)
        and #env.sounds==sounds and Menu.celebration.time==3,
        "late result refreshes retained rows quietly without live state")
    for _,piece in ipairs(view.confetti) do assert(not piece.shown,"late result starts no confetti") end
    Menu.OnResults()
    assert(#env.sounds==sounds,"reopening late-settled results plays no additional sound")
    UI.multiplayerResults=results("finished","finished",2280,2100,2,1,false)
    Menu.RefreshResults()
    assert(view.banner.text=="2nd PLACE" and view.standings[1].left.text:find("Amber Stone",1,true)
        and view.bannerSub.text=="You finished 3.00s behind Amber Stone" and #env.sounds==sounds,
        "final order follows backend rows and ranks, not stale HUD progress")
    local tied=results("finished","finished",2280,2280,1,1,true)
    UI.multiplayerResults=tied
    Menu.RefreshResults()
    assert(view.banner.text=="JOINT 1st PLACE" and view.standings[1].left.text:find("=1st",1,true)
        and view.standings[2].left.text:find("=1st",1,true) and #env.sounds==sounds
        and tied.rows[1].rank==1 and tied.rows[2].rank==1 and tied.rows[1].place==nil,
        "equal tick finishes retain joint first without unique victory or snapshot mutation")
    Menu.RefreshRaceHud()
    assert(view.position.text=="=1st" and view.positionOf.text=="of 2 (reported)",
        "finished HUD consumes the retained tied rank, not a unique progress estimate")
    UI.multiplayerResults=results("finished","stopped",2280,nil)
    Menu.RefreshResults()
    assert(view.banner.text=="FINISHED!" and view.bannerSub.text=="Amber Stone did not finish"
        and view.standings[2].right.text:find("Did not finish",1,true)
        and not view.standings[1].left.text:find("1st",1,true),
        "a stopped peer never invents a ranked victory")
    UI.race={status="stopped",targetLaps=3,totalTicks=900,laps={completedLaps=1,checkpoints={passed=0}}}
    UI.laps=UI.race.laps
    UI.multiplayerResults=results("stopped","pending",nil,nil)
    Menu.OnResults()
    assert(not visible(view.banner) and UI.summary.height==336
        and view.standings[1].right.text:find("Did not finish",1,true),"stopped local run has no celebration")
    sameCounts(env,before,"HUD, retained results and all refreshes reuse pooled pieces")
    UI.multiplayer,UI.liveView=false,nil
    Menu.RefreshRaceHud()
    assert(not view.position.shown and not view.positionOf.shown,"no place outside multiplayer")
end)

-- Party races: the lobby screen, the place of N, results for up to eight -----------
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    UI.Toggle()
    local view, P = Menu.view, AK.Presentation
    -- The screen's copy for every state of the copied view (pure).
    local function name(id) return "<" .. tostring(id) .. ">" end
    local copy = Menu.partyPresentation(nil, name, name)
    assert(not copy.available and not copy.host and not copy.ready and copy.status:find("not available", 1, true))
    copy = Menu.partyPresentation({available=true, inGroup=false, rooms={}}, name, name)
    assert(copy.available and copy.group == "Not in a group" and not copy.host and copy.status:find("party", 1, true)
        and #copy.rooms == 0 and not copy.inRoom and copy.empty == "Your group's rooms are listed here.")
    copy = Menu.partyPresentation({available=true, inGroup=true, raid=false, groupSize=4, rooms={}}, name, name)
    assert(copy.host and copy.empty == "Nobody in your group has opened a room yet." and copy.status:find("Open a room", 1, true))
    copy = Menu.partyPresentation({available=true, inGroup=true, raid=false, groupSize=4, closed={reason="host_left"},
        rooms={{host="Amber Stone", code="AB12", trackId="t1", count=2, phase="lobby"},
            {host="A Very Long Character Name Indeed", code="CD34", trackId="thunder_bluff_skyway", count=8, full=true,
                phase="racing"},
            {host="C", trackId="t", count=1, phase="racing"}, {host="D", trackId="t", count=1}}}, name, name)
    assert(copy.group == "In a party of 4" and copy.host and #copy.rooms == 3, "at most three rooms are offered")
    assert(copy.empty == "" and copy.status == "A room is open in your group. Join it on the right, or open your own.")
    -- A room's two lines in the room window, and its own Join button.
    assert(copy.rooms[1].title == "Amber Stone's room" and copy.rooms[1].detail == "<t1>  |  2 racers"
        and copy.rooms[1].joinLabel == "Join" and copy.rooms[1].enabled and copy.rooms[1].host == "Amber Stone")
    assert(copy.rooms[2].title == "A Very Long Character Name Indeed's room" and copy.rooms[2].joinLabel == "Full"
        and copy.rooms[2].detail == "<thunder_bluff_skyway>  |  8 racers  |  full" and not copy.rooms[2].enabled,
        "a full room cannot be joined: " .. copy.rooms[2].detail)
    assert(copy.rooms[3].detail == "<t>  |  1 racer  |  racing now" and copy.rooms[3].joinLabel == "Join"
        and copy.rooms[3].enabled, "a room mid-race takes racers for its next race: " .. copy.rooms[3].detail)
    assert(copy.notice == "The host closed the room.")
    copy = Menu.partyPresentation({available=true, inGroup=true, raid=true, groupSize=8, busy=true, rooms={}}, name, name)
    assert(copy.group == "In a raid of 8" and not copy.host and copy.status:find("two-player", 1, true) and copy.empty == "")
    local function room(changes, top)
        local r = {role="member", code="AB12", round=1, phase="lobby", hostName="Amber Stone", admitted=true,
            watching=false, canLeave=true, count=3, readyCount=1, track={id="t1", version=1, physics=12, laps=3},
            me={name="Birch Vale", kartId="k2", ready=false},
            racers={{name="Amber Stone", kartId="k1", ready=true, host=true}, {name="Birch Vale", kartId="k2", me=true},
                {kartId="k3", racing=false}}}
        for key, value in pairs(changes or {}) do r[key] = value end
        local v = {available=true, inGroup=true, groupSize=3, rooms={}, room=r, role=r.role, compatible=true,
            canSetReady=true, canLeave=true}
        for key, value in pairs(top or {}) do v[key] = value end
        return Menu.partyPresentation(v, name, name)
    end
    copy = room()
    assert(copy.inRoom and copy.title == "Room of Amber Stone  |  Race 2" and copy.ready and not copy.start and copy.leave
        and copy.readyLabel == "Ready" and copy.trackLine == "<t1>    Laps: 3" and copy.status == "Click Ready when you want in.")
    assert(#copy.rows == 3 and copy.rows[1].state == "Ready" and copy.rows[1].host and copy.rows[2].me
        and copy.rows[2].state == "Not ready" and copy.rows[3].name == "Racer" and copy.rows[3].kart == "<k3>")
    assert(room({admitted=false}).status == "Asking to join..." and room({watching=true}).status:find("next one", 1, true))
    assert(room(nil, {compatible=false, canSetReady=false}).status:find("same Azeroth Kart version", 1, true))
    assert(room({track={id="t9", version=1, physics=12, laps=1}}).trackLine == "<t9>    Sprint: 1 run")
    copy = room({role="host", me={name="Birch Vale", kartId="k2", ready=true}}, {canStart=true, canSetTrack=true})
    assert(copy.title == "Your room  |  Race 2" and copy.start and copy.track and copy.readyLabel == "Not ready"
        and copy.status == "1 of 3 ready. Start Race takes everyone who is ready.")
    copy = room({phase="results", racers={{name="A", racing=true, ended=true}, {name="B", racing=true}, {name="C"}}})
    assert(copy.rows[1].state == "Done" and copy.rows[2].state == "Racing" and copy.rows[3].state == "Next race"
        and copy.status == "Waiting for the host to start the next race." and not copy.start)
    assert(room({phase="results", hostGone=true}).status:find("host left", 1, true))
    copy = room({phase="results", role="host", racers={{name="A", racing=true, ended=true}, {name="B", racing=true}}}, {canNext=false})
    assert(copy.startLabel == "Next Race" and not copy.start and copy.status == "Waiting for 1 racer to finish.")
    copy = room({phase="results", role="host"}, {canNext=true})
    assert(copy.start and copy.track and copy.status:find("Next Race", 1, true))

    -- The screen itself over a bridge: what is enabled, and which command each control sends.
    local state, commands = {available=true, inGroup=true, raid=false, groupSize=3, rooms={
        {host="Amber Stone", code="AB12", trackId="stormwind_city", count=2, phase="lobby"}}}, {}
    Menu.SetPartyBridge({view=function() return state end, action=function(action, argument)
        commands[#commands + 1] = action .. ":" .. tostring(argument)
        if action == "leave" and not state.refuse then UI.groupMode, UI.multiplayer = false, false end -- as UI.PartyAction does
        return state.refuse == nil, state.refuse
    end})
    click(view.homeButtons[2])
    assert(Menu.screen == "party" and view.partyGroup.text == "In a party of 3" and view.partyHost.enabled
        and view.partyTitle.text == "Rooms in your group" and visible(view.partyDuel))
    -- The open room is listed in the room window with its own Join button; a
    -- room's own buttons are not shown outside one.
    local card = view.partyTitle.parent
    assert(view.partyRooms[1].title.text == "Amber Stone's room"
        and view.partyRooms[1].detail.text == "Stormwind City  |  2 racers"
        and visible(view.partyJoin[1]) and view.partyJoin[1].text == "Join" and view.partyJoin[1].enabled
        and view.partyJoin[1].parent == card and view.partyRooms[1].title.parent == card
        and not visible(view.partyJoin[2]) and view.partyRooms[2].title.text == "" and view.partyRooms[2].detail.text == "",
        "the room and its Join button are in the room window")
    assert(not visible(view.partyReady) and not visible(view.partyStart) and not visible(view.partyLeave)
        and view.partyStatus.text == "" and view.partyTrackLine.text == "" and view.partyRows[1].name.text == "")
    -- The track and the kart as single player shows them: a picture, the
    -- name, a line of detail, and a way to change each.
    local thumbs, icons = Menu.TRACK_THUMBS, Menu.KART_ICONS
    local function cell(tile, atlas, index)
        local c, r = index % atlas.columns, math.floor(index / atlas.columns)
        local t = tile.picture.texCoords
        return tile.picture.texturePath == atlas.path and visible(tile.picture) and t
            and t[1] == c / atlas.columns and t[2] == (c + 1) / atlas.columns
            and t[3] == r / atlas.rows and t[4] == (r + 1) / atlas.rows
    end
    local function trackIndex(id)
        for index, track in ipairs(Menu.TRACKS) do if track.id == id then return index - 1 end end
    end
    local function kartIndex(id)
        for index, kart in ipairs(P.KART_ORDER) do if kart == id then return index - 1 end end
    end
    assert(UI.trackId == "mirage_raceway" and Menu.partyTrackId == "mirage_raceway")
    assert(view.partyTrack.name.text == "Mirage Raceway" and view.partyTrack.detail.text == "3 laps | 4 gates"
        and view.partyTrack.detail.text == Menu.trackSummary(Menu.TRACKS[trackIndex("mirage_raceway") + 1])
        and view.partyTrack.tag.text == "Change Track" and view.partyTrack.enabled
        and cell(view.partyTrack, thumbs, trackIndex("mirage_raceway")), "the track tile")
    assert(view.partyKart.name.text == P.KART_SPRITES[UI.kartId].name
        and view.partyKart.detail.text == "Handling: " .. AK.Physics.GetHandling(UI.kartId).name
        and view.partyKart.tag.text == "Change Kart" and view.partyKart.enabled and visible(view.partyKart.plate)
        and cell(view.partyKart, icons, kartIndex(UI.kartId)), "the kart tile")
    local before = counts(env)
    -- The track tile opens the track screen as the party's chooser: one step,
    -- nothing loads, and Back changes nothing.
    click(view.partyTrack)
    assert(Menu.screen == "tracks" and Menu.trackPurpose == "party" and not visible(view.trackStep)
        and view.trackNext.text == "Use This Track" and Menu.partyPick == "mirage_raceway")
    local row = Menu.TrackRow("stormwind_city")
    assert(row, "Stormwind is listed")
    click(row)
    assert(Menu.partyPick == "stormwind_city" and UI.trackId == "mirage_raceway" and row.locked == true
        and Menu.screen == "tracks", "a pick for the party loads nothing in the window")
    for _, frame in ipairs(env.frames) do
        if frame.text == "Back" and frame.parent == Menu.screens.tracks then click(frame) end
    end
    assert(Menu.screen == "party" and Menu.trackPurpose == nil and Menu.partyTrackId == "mirage_raceway"
        and view.partyTrack.name.text == "Mirage Raceway", "Back keeps the track")
    click(view.partyTrack); click(Menu.TrackRow("stormwind_city")); click(view.trackNext)
    assert(Menu.screen == "party" and Menu.partyTrackId == "stormwind_city" and UI.trackId == "mirage_raceway"
        and view.partyTrack.name.text == "Stormwind City Circuit"
        and cell(view.partyTrack, thumbs, trackIndex("stormwind_city")), "Use This Track")
    -- Single player's own way in is as it was.
    Menu.Show("home"); Menu.Show("tracks")
    assert(Menu.trackPurpose == nil and visible(view.trackStep) and view.trackNext.text == "Next: Choose Kart"
        and Menu.TrackRow("mirage_raceway").locked == true)
    click(view.trackNext)
    assert(Menu.screen == "karts" and visible(view.kartStep) and view.race.text == "Race!")
    Menu.Show("party")
    assert(view.partyTrack.name.text == "Stormwind City Circuit", "the party's track stays chosen")
    -- The kart tile opens the garage and comes back here.
    local other = UI.kartId == "gyrocopter" and "steam_tank" or "gyrocopter"
    click(view.partyKart)
    assert(Menu.screen == "karts" and Menu.kartReturn == "party" and not visible(view.kartStep)
        and view.race.text == "Done")
    click(Menu.KartTile(other))
    assert(UI.kartId == other and Menu.screen == "karts")
    click(view.race)
    assert(Menu.screen == "party" and Menu.kartReturn == nil and not UI.active
        and view.partyKart.name.text == P.KART_SPRITES[other].name and cell(view.partyKart, icons, kartIndex(other)),
        "Done returns to the party screen with the kart chosen")
    click(view.partyHost); click(view.partyJoin[1])
    assert(table.concat(commands, " ") == "host:stormwind_city join:Amber Stone", table.concat(commands, " "))
    state.refuse = "not_in_group"
    click(view.partyHost)
    assert(Menu.messages.party.text == "Join a party or raid first.", "a refusal is explained")
    state.refuse = nil
    -- Nobody has opened a room: the window says so.
    local listed = state.rooms
    state.rooms = {}
    Menu.Show("party")
    assert(view.partyTitle.text == "No room yet" and view.partyRooms[1].title.text == "Nobody in your group has opened a room yet."
        and view.partyRooms[1].detail.text == "" and not visible(view.partyJoin[1]))
    state.rooms = listed
    -- In a room of three as its host.
    UI.groupMode = true
    state.role, state.canSetReady, state.canStart, state.canLeave, state.canSetTrack, state.compatible = "host", true,
        true, true, true, true
    state.room = {role="host", code="AB12", round=0, phase="lobby", hostName="Lene Conradi", admitted=true, canLeave=true,
        count=3, readyCount=2, track={id="stormwind_city", version=3, physics=12, laps=3},
        me={name="Lene Conradi", kartId="steam_tank", ready=true},
        racers={{name="Lene Conradi", kartId="steam_tank", ready=true, me=true, host=true},
            {name="Amber | Stone", kartId="gyrocopter", ready=true}, {name="Birch Vale", kartId="dwarven_biker"}}}
    commands = {}
    Menu.Show("party")
    assert(not visible(view.partyHost) and not visible(view.partyJoin[1]) and not visible(view.partyDuel)
        and view.partyRooms[1].title.text == "" and view.partyRooms[1].detail.text == ""
        and view.partyTitle.text == "Your room  |  Race 1" and view.partyReady.text == "Not ready"
        and visible(view.partyReady) and visible(view.partyStart) and visible(view.partyLeave)
        and view.partyStart.text == "Start Race" and view.partyStart.enabled and view.partyLeave.enabled
        and view.partyTrack.enabled and view.partyTrack.name.text == "Stormwind City Circuit"
        and view.partyTrack.tag.text == "Change Track")
    assert(view.partyRows[1].name.text == "1   Lene Conradi" and view.partyRows[2].name.text == "2   Amber || Stone"
        and view.partyRows[2].kart.text == "Gyrocopter" and view.partyRows[3].state.text == "Not ready"
        and view.partyRows[4].name.text == "" and view.partyTrackLine.text == "Track: Stormwind City    Laps: 3")
    -- Ready: the kart is the room's record, so its tile is locked.
    assert(not view.partyKart.enabled and view.partyKart.tag.text == "Locked while ready"
        and not visible(view.partyKart.light))
    click(view.partyReady); click(view.partyStart)
    -- The host's track tile opens the same chooser; the choice goes to the room.
    click(view.partyTrack)
    assert(Menu.screen == "tracks" and Menu.trackPurpose == "party" and Menu.partyPick == "stormwind_city")
    click(view.trackNext)
    assert(Menu.screen == "party" and #commands == 2, "the room's own track again sends nothing")
    click(view.partyTrack); click(Menu.TrackRow("ironforge_gp")); click(view.trackNext)
    assert(table.concat(commands, " ") == "ready:false start:nil track:ironforge_gp", table.concat(commands, " "))
    assert(Menu.screen == "party" and Menu.partyTrackId == "ironforge_gp" and UI.trackId == "mirage_raceway")
    -- Not ready: the kart can change, through the room (UI.SelectKart is covered by test_group_race).
    state.room.me.ready = false
    Menu.Show("party")
    assert(view.partyKart.enabled and view.partyKart.tag.text == "Change Kart" and visible(view.partyKart.light))
    click(view.partyKart)
    assert(Menu.screen == "karts" and view.race.text == "Done" and not visible(view.kartStep))
    for _, frame in ipairs(env.frames) do
        if frame.text == "Back" and frame.parent == Menu.screens.karts then click(frame) end
    end
    assert(Menu.screen == "party", "Back from the karts leads to the room, not to single player's tracks")
    -- A member: the host chooses the track.
    state.role, state.room.role, state.canSetTrack = "member", "member", false
    Menu.Show("party")
    assert(not view.partyTrack.enabled and view.partyTrack.tag.text == "The host chooses"
        and not visible(view.partyTrack.light))
    Menu.trackPurpose = "party"; Menu.PartyTrack("darnassus_canopy")
    assert(#commands == 3 and Menu.screen == "party", "a member's choice is not sent")
    state.role, state.room.role, state.canSetTrack = "host", "host", true
    -- Any other screen leads back to the room; the karts stay reachable, and
    -- the track screen only as the room's chooser.
    Menu.Show("tracks"); assert(Menu.screen == "party")
    Menu.Show("karts"); assert(Menu.screen == "karts")
    Menu.Show("home"); assert(Menu.screen == "party")
    sameCounts(env, before, "the party screen reuses its widgets")
    state.room.me.ready = true

    -- The HUD's place among eight, from each racer's progress where it is drawn.
    AK.SoloRecords = {GetView=function() return {rows={}} end, PlayerName=function() return "Lene Conradi" end}
    local track = UI.track
    local racers = {}
    for index = 1, 7 do
        racers[index] = {name="Racer " .. index, kartId="basic", x=track.gates[1].ax, y=track.gates[1].ay,
            completedLaps=index <= 3 and 2 or 0, passed=0, status="running"}
    end
    UI.multiplayer, UI.liveView = true, {phase="running", count=8, racers=racers}
    UI.race = {status="running", targetLaps=3, totalTicks=600, laps={completedLaps=1, checkpoints={passed=1}}}
    UI.laps = UI.race.laps
    UI.state.x, UI.state.y = track.gates[2].ax, track.gates[2].ay
    Menu.RefreshRaceHud()
    assert(view.position.text == "4th" and view.position.shown and view.positionOf.text == "of 8 (est.)",
        "three racers a lap ahead: 4th of 8, got " .. tostring(view.position.text) .. " " .. tostring(view.positionOf.text))
    racers[1].out, racers[2].finishTicks, racers[2].status = true, 5000, "finished"
    Menu.RefreshRaceHud()
    assert(view.position.text == "3rd", "a racer out of the race is behind everyone still in it")
    local place, total = Menu.partyPlace({}, {})
    assert(place == 3 and total == 8)

    -- Results: every racer of the grid, the banner for this racer's own place.
    local function rows(mineRank, pending)
        local list = {}
        for position = 1, 8 do
            local finished = position <= 8 - pending - 1
            list[position] = {name=position == mineRank and "Lene Conradi" or ("Racer " .. position),
                localPlayer=position == mineRank, status=finished and "finished" or (position == 8 and "stopped" or "pending"),
                totalTicks=finished and 5000 + position * 60 or nil, rank=finished and position or nil}
        end
        return {rows=list, complete=pending == 0}
    end
    UI.race = {status="finished", targetLaps=3, totalTicks=5060, laps={completedLaps=3, lastLapTicks=1700,
        checkpoints={passed=0}}}
    UI.laps = UI.race.laps
    UI.multiplayerResults = rows(1, 2)
    UI.summary:Show()
    assert(view.banner.text == "FINISHED!" and view.bannerSub.text == "1st so far  |  2 still racing", view.bannerSub.text)
    for index = 1, 8 do assert(visible(view.standings[index].left) and visible(view.standings[index].right)) end
    assert(view.standings[1].left.text:find("1st   Lene Conradi", 1, true) and view.standings[1].right.text == "1:24.33"
        and view.standings[6].right.text:find("Racing", 1, true) and view.standings[8].right.text:find("Did not finish", 1, true))
    assert(UI.summary.height <= 472, "eight rows fit the canvas: " .. UI.summary.height)
    assert(UI.restartButton.text == "Next Race" and not UI.restartButton.enabled and view.resultChangeTrack.text == "Lobby"
        and view.resultHome.text == "Leave Room" and not visible(view.resultScore) and not view.highscoresButton.enabled)
    UI.multiplayerResults = rows(1, 0); Menu.RefreshResults()
    assert(view.banner.text == "1st PLACE!" and view.bannerSub.text == "1.00s ahead of Racer 2", view.bannerSub.text)
    UI.multiplayerResults = rows(2, 0); Menu.RefreshResults()
    assert(view.banner.text == "2nd PLACE" and view.bannerSub.text == "2nd of 8  |  1.00s behind Racer 1", view.bannerSub.text)
    UI.multiplayerResults = rows(3, 0); Menu.RefreshResults()
    assert(view.banner.text == "3rd PLACE")
    UI.multiplayerResults = rows(6, 0); Menu.RefreshResults()
    assert(view.banner.text == "FINISHED!" and view.bannerSub.text == "6th of 8  |  5.00s behind Racer 1", view.bannerSub.text)
    Menu.RefreshRaceHud()
    assert(view.position.text == "6th" and view.positionOf.text == "of 8 (reported)")
    local tied = rows(1, 0)
    tied.rows[2].totalTicks, tied.rows[2].rank, tied.rows[1].tie, tied.rows[2].tie = tied.rows[1].totalTicks, 1, true, true
    UI.multiplayerResults = tied; Menu.RefreshResults()
    assert(view.banner.text == "JOINT 1st PLACE" and view.standings[2].left.text:find("=1st", 1, true))
    -- The host may move on; a member waits. The buttons send the room's commands.
    state.room.phase, state.canNext = "results", true
    Menu.RefreshResults()
    assert(UI.restartButton.enabled)
    commands = {}
    click(UI.restartButton)
    assert(commands[1] == "next:nil" and Menu.screen == "party", "Next Race: " .. tostring(commands[1]))
    state.role, state.room.role, state.canNext = "member", "member", false
    UI.summary:Hide(); UI.summary:Show()
    assert(UI.restartButton.text == "Waiting for host" and not UI.restartButton.enabled)
    click(view.resultChangeTrack)
    assert(Menu.screen == "party" and not visible(UI.summary), "Lobby closes the results and shows the room")
    commands = {}
    UI.summary:Show()
    click(view.resultHome)
    assert(commands[1] == "leave:nil" and Menu.screen == "home", "Leave Room: " .. tostring(commands[1]))
    -- Two racers of a party race use the two-player layout's height; solo results are as before.
    UI.groupMode, UI.multiplayer = true, true
    UI.multiplayerResults = {rows={{name="Lene Conradi", localPlayer=true, status="finished", totalTicks=5000, rank=1},
        {name="Racer 2", status="finished", totalTicks=5100, rank=2}}, complete=true}
    UI.summary:Hide(); UI.summary:Show()
    assert(UI.summary.height == 420 and not visible(view.standings[3].left))
    UI.groupMode, UI.multiplayer, UI.liveView, UI.multiplayerResults = false, false, nil, nil
    UI.summary:Hide(); UI.summary:Show()
    assert(UI.summary.height == 336 and visible(UI.summaryDetail) and visible(view.resultScore)
        and UI.restartButton.text == "Restart", "solo results keep their layout and their detail text")
    sameCounts(env, before, "party results and HUD reuse pooled pieces")
    Menu.SetPartyBridge(nil)
end)

-- The Gryphon Rider's wings -------------------------------------------------------
-- The garage beats its wings and glides; a run beats them on its own clock and
-- glides while boosting, the outline following; with no run, the rest pose; a
-- winged friend beats on the copied race clock and glides on their report.
withMock({schemaVersion=1}, function(env, UI, Menu, AK)
    UI.Toggle()
    local P = AK.Presentation
    local gryphon = P.KART_SPRITES.gryphon_rider
    local wings = gryphon.wings
    -- The pose a crop shows: its cell's index over the frames of one phase.
    local function poseOf(region)
        local uv = region.texCoords
        local column = math.floor(uv[1] * gryphon.columns + 0.5)
        local row = math.floor(uv[3] * gryphon.frames * gryphon.phases / gryphon.columns + 0.5)
        local index = row * gryphon.columns + column
        return math.floor(index / gryphon.frames), index % gryphon.frames
    end
    local before = counts(env)
    click(Menu.view.homeButtons[1]); click(Menu.view.trackNext)
    click(Menu.KartTile("gryphon_rider"))
    assert(UI.kartId == "gryphon_rider" and Menu.view.stage.texturePath == gryphon.path, "the gryphon is chosen")
    local stage, turntable = Menu.view.stage, Menu.view.stageFrame0
    assert(poseOf(stage) == 0, "the turntable starts at rest")
    local garage = {}
    for n = 1, 59 do
        turntable.scripts.OnUpdate(turntable, 0.1)
        local phase, frame = poseOf(stage)
        assert(frame == P.kartFrame(gryphon, Menu.view.stageHeading), "the turntable keeps turning")
        garage[n] = phase
    end
    -- 0.1 to 3.9 seconds: the beat (rest, top, rest, bottom, every 0.667s); 4 to 5.9: the glide.
    local shown = table.concat(garage, "")
    assert(shown:sub(1, 10) == "0110020011" and garage[39] ~= 3 and garage[40] == 3 and garage[59] == 3,
        "the garage beats its wings for four seconds, then glides: " .. shown)
    for n = 1, 39 do assert(garage[n] ~= 3, "no glide during the garage's beat") end

    UI.SetKartOutline(true)
    click(Menu.view.race)
    assert(UI.active and UI.race.status == "countdown", "the gryphon races")
    local line = UI.kartOutline
    local function same(label)
        local a, b = UI.kart.texCoords, line.texCoords
        assert(line:IsShown() and a[1] == b[1] and a[2] == b[2] and a[3] == b[3] and a[4] == b[4],
            label .. ": the outline shows the kart's frame and pose")
    end
    local run, steps = {}, {}
    for _ = 1, 180 + 60 do
        UI.OnUpdate(1 / 60)
        local phase = poseOf(UI.kart)
        if run[#run] ~= phase then run[#run + 1] = phase end
        steps[#steps + 1] = phase
        same("beating")
    end
    local order = table.concat(run, "")
    assert(order:find("0102010", 1, true) and not order:find("3", 1, true),
        "the countdown and the run beat the wings (rest, top, rest, bottom): " .. order)
    -- A beat takes 0.667s: forty frames, ten a step.
    local first = 1
    while steps[first] == steps[1] do first = first + 1 end
    local length = first
    while steps[length] == steps[first] do length = length + 1 end
    assert(length - first == 10, "a step of the beat lasts ten frames: " .. (length - first))
    UI.state.boostTicks = 600                      -- as if a drift's boost had just fired
    for _ = 1, 30 do
        UI.OnUpdate(1 / 60)
        assert(poseOf(UI.kart) == wings.glide and UI.state.boostTicks > 0, "boosting, the gryphon glides")
        same("gliding")
    end
    UI.state.boostTicks = 0
    UI.OnUpdate(1 / 60)
    assert(poseOf(UI.kart) ~= wings.glide, "the boost over, the wings beat again")

    -- A winged friend, beside the player in a two-player race.
    local live = {phase="running", peer="Amber Stone", peerKartId="gryphon_rider", remoteSequence=1, elapsedMS=0,
        remote={x=UI.state.x + 30, y=UI.state.y, heading=0, speed=0, status="running", sampleMS=0,
            receivedAtMS=0, tick=10, completedLaps=0, passed=0, boosting=false}}
    UI.multiplayer, UI.liveView = true, live
    local friend = {}
    for _, ms in ipairs({0, 200, 450, 520}) do
        live.elapsedMS = ms
        UI.OnUpdate(1 / 60)
        assert(UI.opponent:IsShown() and UI.opponent.texturePath == gryphon.path, "the friend's gryphon shows")
        friend[#friend + 1] = poseOf(UI.opponent)
    end
    -- Half a beat after the race clock: 0.33s rest, 0.53s bottom, 0.78s rest, 0.85s top.
    assert(table.concat(friend, "") == "0201", "the friend beats on the copied clock: " .. table.concat(friend, ""))
    live.remote.boosting = true
    UI.OnUpdate(1 / 60)
    assert(poseOf(UI.opponent) == wings.glide, "the friend glides while their report says they boost")
    UI.multiplayer, UI.liveView = false, nil

    click(UI.stopButton)
    assert(not UI.active and poseOf(UI.kart) == 0 and poseOf(line) == 0, "with no run, the rest pose")
    UI.SetKartOutline(false)
    sameCounts(env, before, "the wings change crops only")
end)

print("mock menus: 8 screens, single-player flow, saved highscore pages, results paths, garage, settings, " ..
    "the minimap button, saved choices, " ..
    "explicit two-player lobby actions and fallbacks (client appearance still pending)")
