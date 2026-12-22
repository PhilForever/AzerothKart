-- Lua-only regression doubles: this is NOT proof of Forever focus/combat safety.
-- The real client must still execute the F1/F2/F5 manual acceptance probes.
local originalPrint = print
local globalNames = {
    "CreateFrame", "UIParent", "InCombatLockdown", "MouseIsOver",
    "GetCurrentKeyBoardFocus", "IsGameWindowFocused", "GetBuildInfo",
    "GetFramerate", "GetTime", "debugprofilestop", "DEFAULT_CHAT_FRAME", "C_AddOns",
    "SlashCmdList", "SLASH_AZEROTHKART1", "SLASH_AZEROTHKART2", "SLASH_AZEROTHKART3",
    "AzerothKart", "AzerothKartDB", "print", "NameUtil", "UnitNameUnmodified", "Constants", "GetServerTime", "date", "issecretvalue",
}

local function withMock(savedDB, initialCombat, test, unsupportedEvent, snappingMode, productionCatalogue)
    local previous = {}
    for _,name in ipairs(globalNames) do
        previous[#previous+1] = {name=name, value=_G[name]}
    end
    local env = {
        combat=initialCombat or false, focus=nil, focused=true, mouseInside=true,
        frames={}, textures={}, output={}, counts={frames=0, textures=0, fontStrings=0},
        propagationCalls=0, combatPropagationCalls=0, keyboardReleaseCalls=0,
        profileTime=0, profileCalls=0, snappingCalls=0, drawLayerCalls=0,
        textureCalls=0, texCoordCalls=0, texturePaths={},
    }
    local methods = {}
    local function object(kind)
        env.counts[kind] = env.counts[kind]+1
        return setmetatable({scripts={}, events={}, shown=true, enabled=true}, {
            __index=function(_,key)
                if key=="akNetworkOwner" or key=="akNetworkSending" then return nil end
                return methods[key] or function() end
            end,
        })
    end
    function methods:SetScript(name, callback) self.scripts[name]=callback end
    function methods:RegisterEvent(event)
        if event==unsupportedEvent then error("mock unsupported event") end
        self.events[event]=true
    end
    function methods:UnregisterEvent(event) self.events[event]=nil end
    function methods:IsShown() return self.shown end
    function methods:Show()
        if self.shown then return end
        self.shown=true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function methods:Hide()
        if not self.shown then return end
        self.shown=false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function methods:Enable() self.enabled=true end
    function methods:Disable() self.enabled=false end
    function methods:IsEnabled() return self.enabled end
    function methods:EnableKeyboard(enabled)
        self.keyboard=enabled
        if not enabled then
            env.keyboardReleaseCalls=env.keyboardReleaseCalls+1
        end
    end
    function methods:SetPropagateKeyboardInput(propagate)
        env.propagationCalls=env.propagationCalls+1
        if env.combat then
            env.combatPropagationCalls=env.combatPropagationCalls+1
        end
        self.propagate=propagate
    end
    function methods:SetText(text)
        self.text=text
        self.textWrites=(rawget(self,"textWrites") or 0)+1
    end
    function methods:GetText() return self.text end
    function methods:SetSize(width,height)
        self.width,self.height=width,height
        self.sizeWrites=(rawget(self,"sizeWrites") or 0)+1
    end
    function methods:SetPoint(...) self.point={...} end
    function methods:SetRotation(value) self.rotation=value end
    function methods:SetAlpha(value) self.alpha=value end
    function methods:SetColorTexture(...)
        self.color={...}
        self.colorWrites=(rawget(self,"colorWrites") or 0)+1
    end
    function methods:SetTexture(path)
        env.textureCalls=env.textureCalls+1
        env.texturePaths[#env.texturePaths+1]=path
        -- A per-path outcome lets one asset fail while the others load.
        local mode=env.textureModes and env.textureModes[path] or env.textureMode
        if mode=="throws" then error("mock texture load refuses") end
        if mode=="false" then return false end
        if mode=="nil" then return nil end
        self.texturePath=path
        self.textureWrites=(rawget(self,"textureWrites") or 0)+1
        return true
    end
    function methods:SetVertexColor(...)
        self.vertexColor={...}
        self.vertexColorWrites=(rawget(self,"vertexColorWrites") or 0)+1
    end
    function methods:SetTexCoord(...)
        env.texCoordCalls=env.texCoordCalls+1
        self.texCoords={...}
        self.texCoordWrites=(rawget(self,"texCoordWrites") or 0)+1
    end
    function methods:SetDrawLayer(layer,sublevel)
        env.drawLayerCalls=env.drawLayerCalls+1
        self.layer,self.sublevel=layer,sublevel or 0
        self.drawLayerWrites=(rawget(self,"drawLayerWrites") or 0)+1
    end
    local function geometryReady(item)
        return type(rawget(item,"color"))=="table" and
            type(rawget(item,"width"))=="number" and
            type(rawget(item,"height"))=="number" and
            type(rawget(item,"point"))=="table"
    end
    function methods:SetTexelSnappingBias(value)
        env.snappingCalls=env.snappingCalls+1
        self.snappingBias=value
        self.biasAfterGeometry=geometryReady(self)
    end
    function methods:SetSnapToPixelGrid(value)
        env.snappingCalls=env.snappingCalls+1
        self.snapToGrid=value
        self.gridAfterGeometry=geometryReady(self)
    end
    function methods:CreateTexture(_,layer)
        local item=object("textures")
        item.parent,item.layer,item.sublevel=self,layer,0
        if snappingMode=="missing" then
            item.SetTexelSnappingBias,item.SetSnapToPixelGrid=false,false
        elseif snappingMode=="throws" then
            item.SetTexelSnappingBias=function() error("mock snapping API refuses") end
            item.SetSnapToPixelGrid=function() error("mock grid API refuses") end
        end
        env.textures[#env.textures+1]=item
        if env.onCreateTexture then env.onCreateTexture(item,self,layer) end
        return item
    end
    function methods:CreateFontString() return object("fontStrings") end

    _G.CreateFrame=function(_,name,parent)
        local frame=object("frames")
        frame.name, frame.parent=name,parent
        env.frames[#env.frames+1]=frame
        return frame
    end
    _G.UIParent={}
    _G.InCombatLockdown=function() return env.combat end
    _G.MouseIsOver=function() return env.mouseInside end
    _G.GetCurrentKeyBoardFocus=function() return env.focus end
    _G.IsGameWindowFocused=function() return env.focused end
    _G.GetBuildInfo=function() return "mock", "0", "test", 16001 end
    _G.GetFramerate=function() return 60 end
    _G.GetTime=function() return env.profileTime/1000 end
    _G.debugprofilestop=function()
        env.profileCalls=env.profileCalls+1
        env.profileTime=env.profileTime+0.01
        return env.profileTime
    end
    _G.print=function(...)
        local words={}
        for n=1,select("#",...) do words[n]=tostring(select(n,...)) end
        env.output[#env.output+1]=table.concat(words," ")
    end
    _G.DEFAULT_CHAT_FRAME={AddMessage=function(_,text)
        env.output[#env.output+1]=tostring(text)
    end}
    _G.SlashCmdList={}
    _G.C_AddOns=nil
    _G.AzerothKart=nil
    _G.AzerothKartDB=savedDB
    _G.NameUtil={GetUnmodifiedUnitFullName=function()
        env.nameReads=(env.nameReads or 0)+1; return "Lene Conradi"
    end}
    _G.UnitNameUnmodified=nil
    _G.Constants=nil
    _G.GetServerTime=function() env.dateReads=(env.dateReads or 0)+1; return 1792756800 end
    _G.date=function() return "2026-10-23" end
    _G.issecretvalue=nil

    function env.fire(event, arg1)
        for _,frame in ipairs(env.frames) do
            if frame.events[event] and frame.scripts.OnEvent then
                frame.scripts.OnEvent(frame,event,arg1)
            end
        end
    end
    function env.key(ui, script, key)
        assert(ui.window.scripts[script], "missing keyboard callback: "..script)
        ui.window.scripts[script](ui.window,key)
    end
    local ok, err=pcall(function()
        local namespace={}
        for _,name in ipairs({"Track", "MirageRaceway", "Circuit", "CapitalCities", "Dungeon", "LayeredTrack",
                "ScarletCrusade", "Battlegrounds", "ArathiGrass", "Zones", "Courses", "Physics", "Input", "Loop", "Performance", "Presentation", "Checkpoints", "Laps", "Race", "Highscores", "SoloRecords", "UI", "Menu", "RaceProtocol", "PeerSession", "ClockProtocol", "StartClock", "RaceStart", "LiveProtocol", "LiveRace", "RaceGrid", "NetworkProbe", "TransportProbe", "SessionTransport", "ScoreChannelProbe", "Core"}) do
            assert(loadfile("addon/AzerothKart/"..name..".lua"))("AzerothKart",namespace)
            if name=="Courses" and not productionCatalogue then
                -- Existing mechanical/UI regressions deliberately exercise
                -- AK.Track's ellipse, crates and known gate coordinates.
                -- Inject that pure developer fixture here, never in shipped
                -- Courses or behind a production test switch.
                local real, fixture = namespace.Courses, {}
                for key,value in pairs(real) do fixture[key]=value end
                local oval={id="test_oval",name="Test Oval",cup="proving",geometry="oval",
                    status="Test Oval | Start for 3 laps"}
                fixture.DEFAULT_ID,fixture.LIST="test_oval",{oval}
                for _,course in ipairs(real.LIST) do fixture.LIST[#fixture.LIST+1]=course end
                fixture.get=function(id) return id==oval.id and oval or real.get(id) end
                fixture.available=function(id) return id==oval.id or real.available(id) end
                fixture.multiplayer=function(id) return id==oval.id or real.multiplayer(id) end
                fixture.build=function(id,crossesGate)
                    return id==oval.id and namespace.Track or real.build(id,crossesGate)
                end
                fixture.next=function(id,multiplayerOnly)
                    local start=0
                    for index,course in ipairs(fixture.LIST) do if course.id==id then start=index; break end end
                    for step=1,#fixture.LIST do
                        local course=fixture.LIST[(start+step-1)%#fixture.LIST+1]
                        if not course.soon and (not multiplayerOnly or fixture.multiplayer(course.id)) then return course.id end
                    end
                end
                namespace.Courses=fixture
            end
        end
        env.namespace=namespace
        test(env,namespace.UI)
    end)
    for _,entry in ipairs(previous) do _G[entry.name]=entry.value end
    assert(ok,err)
end

local KART_PATH="Interface\\AddOns\\AzerothKart\\Assets\\Karts\\GoblinMortarTrike.tga"
-- No shipped kart is a single image since the Goblin Pod Racer took the
-- original drag car's slot. This test-only kart keeps that rotated path
-- covered; the mock loads any path.
local SINGLE_PATH="Interface\\AddOns\\AzerothKart\\Assets\\Karts\\SingleImageFixture.tga"
local function singleImageKart(env)
    env.namespace.Presentation.KART_SPRITES.basic={name="Single Image Fixture",path=SINGLE_PATH,
        textureWidth=64,textureHeight=128,quadWidth=20,quadHeight=40,
        effects={wheels={{-14,6.6},{-14,-6.6}},exhausts={{-15.3,0,0}},view={1,0}}}
    return "basic" -- registered balanced handling with synthetic single-image art
end
-- Where the active kart visual is anchored for a projected kart position, and
-- whether it faces a heading: a directional sheet shows the nearest frame,
-- unrotated, offset by its pivot; a single image or the primitive rotates.
local function kartAnchor(UI,x,y)
    local sprite=UI.kartSprite
    if sprite and sprite.frames then
        return x+sprite.pivotX*UI.view.scale,y+sprite.pivotY*UI.view.scale
    end
    return x,y
end
local function kartFaces(env,UI,heading)
    local sprite=UI.kartSprite
    if sprite and sprite.frames then
        local P=env.namespace.Presentation
        local frame=P.kartFrame(sprite,heading)
        local l,r,t,b=P.kartFrameCoords(sprite,frame)
        local uv=rawget(UI.kart,"texCoords")
        return UI.kartFrame==frame and type(uv)=="table" and uv[1]==l and uv[2]==r and
            uv[3]==t and uv[4]==b and UI.kart.rotation==0
    end
    return UI.kart.rotation==heading-math.pi/2
end
local BACKGROUND_PATH="Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\SaltFlats\\Background.tga"

-- Core reuses its bootstrap for the opt-in probe and forwards the real event
-- payload, while net commands leave the racing window/capture untouched.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local transport=env.namespace.TransportProbe
    local session=env.namespace.SessionTransport
    local scores=env.namespace.ScoreChannelProbe
    local bootstrap=env.frames[1]
    assert(transport.frame==bootstrap and not session.IsActive() and not bootstrap.akNetworkOwner
        and not bootstrap.events.CHAT_MSG_ADDON_LOGGED
        and not bootstrap.scripts.OnUpdate,"cold bootstrap has no network event/update work")
    -- /azkart is the command; the older /akart and the long form reach the same handler.
    assert(SLASH_AZEROTHKART1=="/azkart" and SLASH_AZEROTHKART2=="/azerothkart" and SLASH_AZEROTHKART3=="/akart"
        and rawget(_G,"SLASH_AZEROTHKART4")==nil and type(SlashCmdList.AZEROTHKART)=="function","slash names")
    local before=#env.output
    SlashCmdList.AZEROTHKART(" net report ")
    assert(#env.output==before+1 and env.output[#env.output]:find("Idle:",1,true)
        and not UI.window:IsShown() and not UI.active,"net slash routes without toggling the kart")
    local scoreCommand,scoreEvent,scoreLifecycle
    scores.Command=function(arg) scoreCommand=arg end
    scores.Message=function(...) scoreEvent={...} end
    scores.HandleEvent=function(event) scoreLifecycle=event end
    SlashCmdList.AZEROTHKART(" scores check ")
    assert(scoreCommand=="check" and not UI.window:IsShown() and not UI.active,
        "explicit score check dispatch never starts a drive")
    bootstrap.scripts.OnEvent(bootstrap,"CHAT_MSG_ADDON_LOGGED","AZKSCP1","1|H|1","CHANNEL",
        "Lene Conradi","7. AzerothKartScoresProbe",0,7,"AzerothKartScoresProbe",0)
    assert(#scoreEvent==9 and scoreEvent[7]==7 and scoreEvent[8]=="AzerothKartScoresProbe",
        "Core preserves numeric channel metadata for the route check")
    bootstrap.scripts.OnEvent(bootstrap,"PLAYER_LEAVING_WORLD")
    assert(scoreLifecycle=="PLAYER_LEAVING_WORLD","score check receives lifecycle cleanup")
    local received
    transport.Message=function(...) received={...} end
    bootstrap.scripts.OnEvent(bootstrap,"CHAT_MSG_ADDON","AZKART1","payload","WHISPER","Tester-Realm")
    assert(not received,"unlogged events cannot enter the logged transport")
    bootstrap.scripts.OnEvent(bootstrap,"CHAT_MSG_ADDON_LOGGED","AZKART1","payload","WHISPER","Tester-Realm","target")
    assert(received[1]=="AZKART1" and received[2]=="payload" and received[3]=="WHISPER"
        and received[4]=="Tester-Realm" and received[5]=="target","Core forwards addon event arguments")
    local sessionReceived
    session.Message=function(...) sessionReceived={...} end
    bootstrap.scripts.OnEvent(bootstrap,"CHAT_MSG_ADDON_LOGGED","AZKART2","control","WHISPER","Amber Stone","extra")
    assert(sessionReceived[1]=="AZKART2" and sessionReceived[2]=="control"
        and sessionReceived[3]=="WHISPER" and sessionReceived[4]=="Amber Stone"
        and sessionReceived[5]=="extra","Core preserves native full-name logged session event arguments")
    local stoppedEvent
    local sessionEvent
    transport.HandleEvent=function(event) stoppedEvent=event end
    session.HandleEvent=function(event) sessionEvent=event end
    env.fire("PLAYER_LEAVING_WORLD")
    assert(stoppedEvent=="PLAYER_LEAVING_WORLD" and sessionEvent=="PLAYER_LEAVING_WORLD"
        and not UI.active,"both adapters and UI share lifecycle routing")
    local reason
    session.Stop=function(value) reason=value; assert(not UI.active) end
    UI.Toggle(); UI.Start()
    assert(reason=="local_drive" and UI.active,"accepted solo Start ends session control before capturing input")
    UI.Stop("session routing fixture")
end)

local function loads(env,path)
    local count=0
    for _,value in ipairs(env.texturePaths) do
        if value==path then count=count+1 end
    end
    return count
end

-- Drift/boost effects add pooled textures: 20 smoke, 14 sparks and two
-- exhaust flames of two layers each, created and loaded once with the window.
local EFFECT_TEXTURES=20+14+2*2
-- The front end (Menu.lua) creates its header, menu screens, race overlay and
-- results buttons once with the window; it replaced the old title line. Its
-- two track lists (the track screen's and the highscores') and the kart
-- screen's portrait grid are pooled: the same widgets for any catalogue, so a
-- track, cup or kart added later adds none. Each list: four cup tabs, a card,
-- two page buttons, nine rows (a button, three textures, three labels) and a
-- page label; fifteen portrait tiles (a button, four textures, a label). The
-- highscores board is a card; Credits a dialog with eight labels and Back.
-- The race overlay's gate toast adds a plate and two labels.
local MENU_FRAMES,MENU_TEXTURES,MENU_FONTS=109,146,216 -- ten pooled score rows and bounded navigation/result notice
-- (the kart screen's four handling bars: two textures and a label each; the
-- race screens: the HUD's place, and the results' Highscores button,
-- celebration art, confetti, banner and the two racers' rows)
-- City circuits have up to eight gates: the gate pool holds eight strips
-- (the oval's four plus four kept hidden on the oval and Mirage Raceway).
local GATE_STRIPS=8
-- One additional hidden staging texture preserves the visible background on
-- failed city/Mirage picture loads without relying on a second load to undo it.
-- One more is the player's optional kart outline, hidden until switched on.
-- A two-floor course's four pooled roofs and the guiding arrow are created
-- with the window, hidden on every other course; each sets its sublevel once.
local ROOF_PIECES=4+1
-- A tiled course (Alterac Valley, a zone run) draws its first picture in the
-- background texture and the rest in pooled background textures, thirty-nine,
-- created with the window and hidden on every other course; a zone run's
-- canopy draws in a pool of twenty-four textures over the karts, each
-- setting its sublevel once.
local TILE_PIECES,CANOPY_PIECES=39,24
-- The gates' kit: the last gate's checkered band, the next gate's two light
-- pools and two posts a gate strip, created with the window and hidden
-- until a course with a kit lays them out.
local GATE_KIT_PIECES=1+2+2*GATE_STRIPS
-- The kit's picture loads once, onto every piece and every gate strip, with
-- the first course that has gate posts.
local GATE_KIT_PATH="Interface\\AddOns\\AzerothKart\\Assets\\UI\\GateKit.tga"
local GATE_KIT_LOADS=GATE_KIT_PIECES+GATE_STRIPS
-- A party race draws up to seven other racers: a pooled kart and name tag
-- each, created with the window and hidden outside a party race. Its lobby
-- screen adds a card, nine buttons, and the labels of eight racer rows; the
-- results gain six more racer rows (two labels each). The lobby's track and
-- kart tiles are two more buttons (a ground, a highlight and a picture each,
-- a plate under the kart's: seven textures) with three labels each, and each
-- of three listed rooms has two lines.
local PARTY_RACERS=7
local PARTY_TILE_TEXTURES,PARTY_TILE_FONTS,PARTY_ROOM_FONTS=7,6,6
local PARTY_FRAMES,PARTY_FONTS=13,32+12+PARTY_RACERS+PARTY_TILE_FONTS+PARTY_ROOM_FONTS
local UI_TEXTURES=112+GATE_STRIPS+EFFECT_TEXTURES+MENU_TEXTURES+ROOF_PIECES+TILE_PIECES+CANOPY_PIECES+GATE_KIT_PIECES
    +PARTY_RACERS+PARTY_TILE_TEXTURES
-- The Close results and Kart buttons add two Frames to the earlier nine; the
-- Settings check "Outline my kart" adds a button and its two lines of text.
local OUTLINE_CHECK_FRAMES,OUTLINE_CHECK_FONTS=1,2
-- The Settings check "Minimap button" likewise; the minimap button itself
-- hangs on the minimap (MinimapButton.lua), outside the window's pool.
local MINIMAP_CHECK_FRAMES,MINIMAP_CHECK_FONTS=1,2
-- Cups add no widgets: the pooled track lists show any cup's tracks.
local SCARLET_CUP_FRAMES,SCARLET_CUP_FONTS=0,0
local BATTLEGROUNDS_CUP_FRAMES,BATTLEGROUNDS_CUP_FONTS=0,0
-- A fifth cup's tab on each of the two track lists (the first four cups'
-- tabs are in the menus' count).
local HYJAL_CUP_FRAMES=2
local UI_FRAMES=11+MENU_FRAMES+OUTLINE_CHECK_FRAMES+MINIMAP_CHECK_FRAMES+SCARLET_CUP_FRAMES
    +BATTLEGROUNDS_CUP_FRAMES+HYJAL_CUP_FRAMES+PARTY_FRAMES
-- (UI's own 14 font strings include the friend's name tag.)
local UI_FONTS=14+MENU_FONTS+OUTLINE_CHECK_FONTS+MINIMAP_CHECK_FONTS+SCARLET_CUP_FONTS+BATTLEGROUNDS_CUP_FONTS
    +PARTY_FONTS
local PARTICLES_PATH="Interface\\AddOns\\AzerothKart\\Assets\\Effects\\Particles.tga"
local FLAME_PATH="Interface\\AddOns\\AzerothKart\\Assets\\Effects\\Flame.tga"
local function effectPieces(UI)
    local pieces={}
    for _,list in ipairs({UI.fxSmoke,UI.fxSparks,UI.fxFlames}) do
        for _,piece in ipairs(list) do pieces[#pieces+1]=piece end
    end
    return pieces
end
-- Explicit draw-layer writes on everything except the effect pools.
local function sceneLayerCalls(env,UI)
    local effect,total={},0
    for _,piece in ipairs(effectPieces(UI)) do effect[piece]=true end
    for _,item in ipairs(env.textures) do
        if not effect[item] then total=total+(rawget(item,"drawLayerWrites") or 0) end
    end
    return total
end

local countdownTicks=180
local function finishCountdown(UI)
    assert(UI.active and UI.race.status=="countdown","fixture must enter the real countdown")
    for _=1,countdownTicks do UI.OnUpdate(1/60) end
    assert(UI.race.status=="running" and UI.race.startTick==countdownTicks and
           UI.race.totalTicks==0 and UI.state.tick==countdownTicks,
        "fixture consumes the actual fixed-step countdown without resetting clock or state")
end

-- Check the actual static rectangles, rather than a second copy of the drawing
-- formula. Row sampling can differ from the analytical edge by at most half a
-- band vertically; samples farther than 3.5 units away must classify identically.
local renderSummary
withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local Track=env.namespace.Track
    local outer,inner={},{}
    local grass,grassCount=nil,0
    local walls={}
    local function sameColor(actual,r,g,b)
        return type(actual)=="table" and actual[1]==r and actual[2]==g
            and actual[3]==b and actual[4]==1
    end
    for _,item in ipairs(env.textures) do
        local color=rawget(item,"color")
        local bands
        if sameColor(color,0.26,0.25,0.23) then
            assert(item.layer=="BACKGROUND","outer road must use its background layer")
            bands=outer
        elseif sameColor(color,0.08,0.24,0.12) and item.layer=="BORDER" then
            bands=inner
        elseif sameColor(color,0.08,0.24,0.12) and item.layer=="BACKGROUND" then
            grass,grassCount=item,grassCount+1
        elseif sameColor(color,0.42,0.44,0.48) then
            assert(item.layer=="ARTWORK","visible wall strips sit above the road and grass")
            local point=rawget(item,"point")
            assert(type(point)=="table" and point[1]=="BOTTOMLEFT" and
                   point[2]==UI.canvas and point[3]=="BOTTOMLEFT",
                "wall strips use canvas coordinates")
            walls[#walls+1]={item=item,x=point[4],y=point[5],
                width=rawget(item,"width"),height=rawget(item,"height")}
        end
        if bands then
            assert(rawget(item,"snappingBias")==0 and rawget(item,"snapToGrid")==false,
                "road band disables texture sharpening/pixel snapping at creation")
            assert(rawget(item,"biasAfterGeometry")==true and rawget(item,"gridAfterGeometry")==true,
                "road snapping is configured after color, size and anchor setup")
            if bands==outer then
                assert(item.sublevel==0,"outer bands retain their default background sublevel")
            end
            local point=rawget(item,"point")
            assert(type(point)=="table" and point[2]==UI.canvas and point[3]=="BOTTOMLEFT",
                "road bands must use canvas coordinates")
            local width,height=rawget(item,"width"),rawget(item,"height")
            assert(type(width)=="number" and type(height)=="number" and width>0 and height>0,
                "road bands must have positive finite dimensions")
            local x,y=point[4],point[5]
            assert(type(x)=="number" and type(y)=="number","road bands need numeric positions")
            if point[1]=="CENTER" then x,y=x-width/2,y-height/2
            else assert(point[1]=="BOTTOMLEFT","unsupported band anchor") end
            local rect={left=x,right=x+width,bottom=y,top=y+height}
            assert(rect.left>=0 and rect.right<=Track.width and
                   rect.bottom>=0 and rect.top<=Track.height,"road band escaped the canvas")
            bands[#bands+1]=rect
        end
    end
    assert(#outer==64 and #inner==32,"road uses 64 outer bands and 32 island bands")
    assert(grassCount==1 and grass.sublevel==-1,
        "full-canvas grass must be explicitly below the outer bands")
    assert(rawget(grass,"snappingBias")==nil and rawget(grass,"snapToGrid")==nil,
        "grass snapping stays unchanged; explicit draw priority separates it from the road")
    assert(sceneLayerCalls(env,UI)==2+ROOF_PIECES+CANOPY_PIECES
            and env.drawLayerCalls==2+EFFECT_TEXTURES+ROOF_PIECES+CANOPY_PIECES and
           UI.kartOutline.layer=="OVERLAY" and UI.kartOutline.sublevel==1,
        "only the grass, the kart outline (over the kart), the effect pools, the canopy's pool and the pooled roofs"
            .." and arrow set explicit draw sublevels")
    assert(env.snappingCalls==192,"only the 96 road bands configure snapping once")
    assert(#walls==4,"four preallocated wall strips mark the play boundary")
    local thickness=4
    local expectedWalls={
        {0,0,Track.width,thickness}, {0,Track.height-thickness,Track.width,thickness},
        {0,thickness,thickness,Track.height-2*thickness},
        {Track.width-thickness,thickness,thickness,Track.height-2*thickness},
    }
    for index,wall in ipairs(walls) do
        local expected=expectedWalls[index]
        assert(wall.x==expected[1] and wall.y==expected[2] and
               wall.width==expected[3] and wall.height==expected[4],
            "thin wall strips follow the canvas perimeter")
        assert(wall.item.colorWrites==1,"static wall color is configured once")
    end
    assert(UI.objects.frames==UI_FRAMES and UI.objects.textures==UI_TEXTURES and UI.objects.fontStrings==UI_FONTS,
        ("pooled run summary, lap/checkpoint HUD, drift meter and walls match the explicit UI object budget"
            .." (%d/%d/%d, expected %d/%d/%d)"):format(UI.objects.frames,UI.objects.textures,
            UI.objects.fontStrings,UI_FRAMES,UI_TEXTURES,UI_FONTS))
    local function covered(rectangles,x,y)
        for _,rect in ipairs(rectangles) do
            if y>=rect.bottom and y<=rect.top and x>=rect.left and x<=rect.right then
                return true
            end
        end
        return false
    end
    local function paintedRoad(x,y)
        return covered(outer,x,y) and not covered(inner,x,y)
    end
    assert(Track.isDrivable(400,440) and paintedRoad(400,440),
        "drivable road near the top must be painted instead of misleading grass")
    local function nearBoundary(x,y,radiusX,radiusY)
        local dx=x-Track.centerX
        if math.abs(dx)>radiusX then return false end
        local extent=radiusY*math.sqrt(math.max(0,1-(dx/radiusX)^2))
        return math.abs(y-(Track.centerY-extent))<=3.5 or
               math.abs(y-(Track.centerY+extent))<=3.5
    end
    local checked=0
    for y=0,Track.height,2 do
        for x=0,Track.width,2 do
            if not nearBoundary(x,y,Track.outerX,Track.outerY) and
               not nearBoundary(x,y,Track.innerX,Track.innerY) then
                assert(paintedRoad(x,y)==Track.isDrivable(x,y),
                    ("render/track mismatch away from boundary at (%d,%d)"):format(x,y))
                checked=checked+1
            end
        end
    end
    assert(checked>90000,"dense grid must cover the canvas away from raster edges")
    renderSummary=("mock road: %d outer + %d island bands; %d grid points agree outside 3.5-unit vertical margin")
        :format(#outer,#inner,checked)
end)
originalPrint(renderSummary.." (client appearance still pending)")

-- Solid fixtures are visible only on Oval. Their physical rectangles come
-- from Track data; the 18-unit center clearance belongs to collision.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local Oval=env.namespace.Track
    local markers=UI.obstacleTextures
    assert(#Oval.obstacles==2 and #markers==2,"two pooled Oval obstacle markers")
    local counts={}
    for kind,value in pairs(env.counts) do counts[kind]=value end
    for index,obstacle in ipairs(Oval.obstacles) do
        local piece=markers[index]
        assert(piece.layer=="ARTWORK" and piece:IsShown(),"solid markers draw over road")
        assert(piece.point[1]=="BOTTOMLEFT" and piece.point[4]==obstacle.x
            and piece.point[5]==obstacle.y and piece.width==obstacle.width
            and piece.height==obstacle.height,"marker uses physical geometry at scale one")
        assert(Oval.isDrivable(obstacle.x+obstacle.width/2,obstacle.y+obstacle.height/2)
            and Oval.surfaceAt(obstacle.x+obstacle.width/2,obstacle.y+obstacle.height/2)=="wall",
            "solid footprint overrides road surface without repainting the road mask")
    end
    UI.Toggle(); UI.Start(); finishCountdown(UI)
    local obstacle=Oval.obstacles[1]
    UI.state.x=obstacle.x+obstacle.width/2
    UI.state.y=obstacle.y-Oval.wallInset-0.5
    UI.state.heading,UI.state.speed=math.pi/2,200
    UI.previousState=UI.state
    local impacts=UI.state.impacts
    UI.OnUpdate(1/60)
    assert(UI.state.surface=="wall" and UI.state.impacts==impacts+1
        and UI.state.y<=obstacle.y-Oval.wallInset,"UI fixed step resolves the visible solid")
    UI.Stop("obstacle fixture")
    for _=1,3 do
        assert(UI.SelectTrack("mirage_raceway"),"select scenery without solid props")
        assert(UI.track.obstacles==nil and UI.track.resolveMovement==nil,
            "Mirage keeps original geometry and movement hook")
        for _,piece in ipairs(markers) do assert(not piece:IsShown(),"Oval solids hidden on Mirage") end
        UI.Start(); UI.OnUpdate(1/60); UI.Stop("Mirage visibility")
        for _,piece in ipairs(markers) do assert(not piece:IsShown(),"camera cannot reshow Oval solids") end
        assert(UI.SelectTrack("test_oval"),"return to Oval")
        for _,piece in ipairs(markers) do assert(piece:IsShown(),"same solid markers reused") end
    end
    for kind,value in pairs(counts) do
        assert(env.counts[kind]==value,"map switches/steps cannot create obstacle UI objects")
    end
end)

-- Mirage uses one cropped image and a closer, north-up follow camera. The same
-- uniform transform controls the readable kart and clipped geometry markers.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local Oval,Physics=env.namespace.Track,env.namespace.Physics
    assert(UI.track==Oval and UI.view.scale==1 and not UI.mirageBackground:IsShown(),
        "cold load retains the working Test Oval and hides the unloaded image")
    assert(env.textureCalls==1+EFFECT_TEXTURES and env.texturePaths[1]==KART_PATH and UI.kartSprite and
           UI.kart.texturePath==KART_PATH and loads(env,BACKGROUND_PATH)==0 and
           loads(env,PARTICLES_PATH)==34 and loads(env,FLAME_PATH)==4,
        "creation loads the kart sheet and effect atlases; the background waits for deliberate Mirage selection")
    UI.Toggle()
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    assert(UI.SelectTrack("mirage_raceway"),"stopped user can select Mirage")
    local Mirage=UI.track
    assert(Mirage.id=="mirage_raceway" and UI.view.scale==1.5 and UI.view.follow==true,
        "Mirage uses the closer uniform follow camera")
    assert(UI.canvas.width==800 and UI.canvas.height==480 and
           UI.mirageBackground:IsShown() and env.textureCalls==2+EFFECT_TEXTURES+GATE_KIT_LOADS and
           loads(env,BACKGROUND_PATH)==1 and loads(env,GATE_KIT_PATH)==GATE_KIT_LOADS and
           UI.mirageBackground.texturePath==
               "Interface\\AddOns\\AzerothKart\\Assets\\Tracks\\SaltFlats\\Background.tga",
        "one custom background is loaded at the declared addon path")
    assert(UI.mirageBackground.width==800 and UI.mirageBackground.height==480 and
           UI.mirageBackground.point[1]=="BOTTOMLEFT" and
           UI.mirageBackground.point[4]==0 and UI.mirageBackground.point[5]==0,
        "background fills the playable canvas without overview side margins")
    assert(#UI.ovalTextures==96,"fallback bands remain pooled")
    for _,piece in ipairs(UI.ovalTextures) do
        assert(not piece:IsShown(),"fallback bands cannot cover the Mirage image")
    end
    local function close(actual,expected,label)
        assert(math.abs(actual-expected)<1e-9,label)
    end
    local scale=UI.view.scale
    local spawn=Mirage.spawn()
    local Presentation=env.namespace.Presentation
    close(UI.kart.width,UI.kartSprite.quadWidth*scale,"closer sprite quad keeps its uniform padding at play size")
    close(UI.kart.height,UI.kartSprite.quadHeight*scale,"closer sprite quad keeps its uniform padding at play size")
    close(Presentation.KART_FOOTPRINT_WIDTH*scale,25.5,"closer kart body width is readable at play size")
    close(Presentation.KART_FOOTPRINT_HEIGHT*scale,46.5,"closer kart body height is readable at play size")
    close(Mirage.roadWidth*scale,168,"road and kart magnify by the same scale")
    local spawnX,spawnY=kartAnchor(UI,400,150)
    close(UI.kart.point[4],spawnX,"spawn kart is centered across the camera")
    close(UI.kart.point[5],spawnY,"spawn camera leaves room ahead of the kart")
    assert(kartFaces(env,UI,spawn.heading),"kart keeps the tested heading convention")
    local expectedWalls={
        {0,0,1024,4},{0,1020,1024,4},{0,4,4,1016},{1020,4,4,1016},
    }
    assert(#UI.wallTextures==4,"maps reuse the four perimeter walls")
    local function cameraMatchesPose(label)
        local alpha=UI.active and UI.clock and UI.clock.accumulator/UI.clock.dt or 1
        local x,y,heading=env.namespace.Presentation.pose(UI.previousState,UI.state,alpha)
        local view=UI.view
        local targetX,targetY=x+60*math.cos(heading),y+60*math.sin(heading)
        local left=math.max(0,math.min(1024-800/scale,targetX-400/scale))
        local bottom=math.max(0,math.min(1024-480/scale,targetY-240/scale))
        close(view.offsetX,-left*scale,label..": camera follows interpolated x with lookahead")
        close(view.offsetY,-bottom*scale,label..": camera follows interpolated y with lookahead")
        local anchorX,anchorY=kartAnchor(UI,view.offsetX+x*scale,view.offsetY+y*scale)
        close(UI.kart.point[4],anchorX,label..": kart uses the same camera x")
        close(UI.kart.point[5],anchorY,label..": kart uses the same camera y")
        assert(kartFaces(env,UI,heading),label..": kart shows the interpolated heading")
        local uv=rawget(UI.mirageBackground,"texCoords")
        assert(type(uv)=="table" and #uv==4,label..": crop calls the four-coordinate texture API")
        assert(uv[1]>=0 and uv[1]<uv[2] and uv[2]<=1 and
               uv[3]>=0 and uv[3]<uv[4] and uv[4]<=1,
            label..": cropped UVs stay inside the image without mirroring or flipping")
        close(uv[1],left/1024,label..": crop left matches world origin")
        close(uv[2],(left+800/scale)/1024,label..": crop right preserves world scale")
        close(uv[3],1-(bottom+480/scale)/1024,label..": crop top accounts for image Y direction")
        close(uv[4],1-bottom/1024,label..": crop bottom accounts for image Y direction")
    end
    local function clippedMarker(piece,x,y,width,height,label)
        local px,py=UI.view.offsetX+x*scale,UI.view.offsetY+y*scale
        local left,bottom=math.max(0,px),math.max(0,py)
        local right,top=math.min(800,px+width*scale),math.min(480,py+height*scale)
        local visible=left<right and bottom<top
        assert(piece:IsShown()==visible,label..": only intersecting markers are visible")
        if not visible then return false end
        assert(piece.point[1]=="BOTTOMLEFT" and piece.point[2]==UI.canvas and
               piece.point[3]=="BOTTOMLEFT",label..": clipped marker uses the canvas origin")
        close(piece.point[4],left,label..": clipped marker x matches geometry")
        close(piece.point[5],bottom,label..": clipped marker y matches geometry")
        close(piece.width,right-left,label..": clipped marker width matches geometry")
        close(piece.height,top-bottom,label..": clipped marker height matches geometry")
        assert(piece.width>0 and piece.height>0 and piece.point[4]>=0 and piece.point[5]>=0 and
               piece.point[4]+piece.width<=800+1e-9 and piece.point[5]+piece.height<=480+1e-9,
            label..": markers cannot escape the canvas into controls or other WoW UI")
        return true
    end
    local function markersMatchGeometry(label)
        local visible,hidden=0,0
        for index,gate in ipairs(Mirage.gates) do
            local width=gate.ax==gate.bx and 5 or math.abs(gate.bx-gate.ax)
            local height=gate.ay==gate.by and 5 or math.abs(gate.by-gate.ay)
            local shown=clippedMarker(UI.gateTextures[index],
                (gate.ax+gate.bx-width)/2,(gate.ay+gate.by-height)/2,width,height,
                label.." gate "..index)
            if shown then visible=visible+1 else hidden=hidden+1 end
        end
        for index,wall in ipairs(UI.wallTextures) do
            local rect=expectedWalls[index]
            clippedMarker(wall,rect[1],rect[2],rect[3],rect[4],label.." wall "..index)
        end
        return visible,hidden
    end
    cameraMatchesPose("ready spawn")
    local visible,hidden=markersMatchGeometry("ready spawn")
    assert(visible>0 and hidden>0,"closer camera shows nearby gates and hides distant ones")
    assert(UI.gateTextures[2]:IsShown() and UI.gateTextures[2].point[4]==0 and
           UI.gateTextures[2].width<Mirage.roadWidth*scale,
        "a gate crossing the camera edge is clipped instead of overflowing")
    assert(UI.state.tick==0 and UI.clock==nil and UI.race==nil and UI.result==nil and
           UI.laps.completedLaps==0 and not UI.summary:IsShown(),
        "selecting a map creates ready state without claiming a started race")
    local ready=UI.state
    assert(not UI.SelectTrack("unknown_course") and UI.track==Mirage and UI.state==ready,
        "unknown map cannot replace the ready session")
    env.combat=true
    assert(not UI.SelectTrack("test_oval") and UI.track==Mirage and UI.state==ready,
        "combat refuses a map switch without mutating the session")
    env.combat=false
    UI.Start()
    assert(UI.active and UI.race.status=="countdown" and not UI.trackButton:IsEnabled(),
        "Mirage starts the existing countdown and disables map selection")
    cameraMatchesPose("fresh countdown")
    local race,state,clock=UI.race,UI.state,UI.clock
    assert(not UI.SelectTrack("test_oval") and UI.race==race and UI.state==state and
           UI.clock==clock and UI.track==Mirage,
        "direct active selection cannot replace the running session")
    env.key(UI,"OnKeyDown","W")
    finishCountdown(UI)
    assert(UI.state.x==spawn.x and UI.state.y==spawn.y and UI.state.speed==0,
        "Mirage shares the neutral fixed-step countdown")
    local expectedState=Physics.step(UI.state,{accelerate=true},Physics.FIXED_DT,Mirage)
    UI.OnUpdate(Physics.FIXED_DT)
    assert(UI.state.y>spawn.y and UI.race.totalTicks==1,
        "the held throttle drives Mirage after GO using the existing physics")
    for field,value in pairs(expectedState) do
        assert(UI.state[field]==value,"follow camera cannot alter fixed-step state field "..field)
    end
    cameraMatchesPose("first driving tick")
    local firstOffsetY=UI.view.offsetY
    local fixedState,previous=UI.state,UI.previousState
    UI.OnUpdate(Physics.FIXED_DT/2)
    assert(UI.state==fixedState and UI.previousState==previous and UI.race.totalTicks==1 and
           UI.view.offsetY<firstOffsetY,
        "a fractional render frame follows interpolated motion without adding a physics tick")
    cameraMatchesPose("fractional driving frame")
    markersMatchGeometry("fractional driving frame")
    local function cross(index)
        local gate=Mirage.gates[index]
        UI.state.x=(gate.ax+gate.bx)/2-gate.nx
        UI.state.y=(gate.ay+gate.by)/2-gate.ny
        UI.state.heading=gate.nx==1 and 0 or gate.nx==-1 and math.pi or
            gate.ny==1 and math.pi/2 or -math.pi/2
        UI.state.speed=200; UI.state.steering=0
        UI.OnUpdate(Physics.FIXED_DT)
        cameraMatchesPose("gate crossing "..index)
        markersMatchGeometry("gate crossing "..index)
    end
    for _=1,3 do for index=1,4 do cross(index) end end
    assert(not UI.active and UI.race.status=="finished" and UI.result.status=="finished" and
           UI.laps.completedLaps==3 and UI.race.totalTicks==13 and
           UI.laps.bestLapTicks==4 and UI.laps.bestLapNumber==2 and UI.summary:IsShown(),
        "Mirage preserves exact third-lap finish, result summary and earliest tied best lap")
    assert(UI.trackButton:IsEnabled() and next(UI.keys)==nil,
        "finishing releases held controls and permits a deliberate next map")
    local finishedState,finishedRace,finishedClock=UI.state,UI.race,UI.clock
    local offsetX,offsetY=UI.view.offsetX,UI.view.offsetY
    local crop=table.concat(UI.mirageBackground.texCoords,",")
    local cameraWrites=UI.mirageBackground.texCoordWrites
    for _=1,3 do UI.OnUpdate(1) end
    UI.Toggle(); UI.Toggle()
    assert(UI.state==finishedState and UI.race==finishedRace and UI.clock==finishedClock and
           UI.view.offsetX==offsetX and UI.view.offsetY==offsetY and
           table.concat(UI.mirageBackground.texCoords,",")==crop and UI.summary:IsShown(),
        "inactive updates and close/reopen retain the finished camera, sample and result")
    assert(UI.mirageBackground.texCoordWrites<=cameraWrites+1,
        "inactive updates cannot repeatedly rewrite the background crop")
    UI.restartButton.scripts.OnClick(UI.restartButton)
    assert(UI.active and UI.race.status=="countdown" and UI.state.tick==0 and
           UI.state.x==spawn.x and UI.state.y==spawn.y and not UI.summary:IsShown(),
        "Restart keeps Mirage selected and restores its fresh spawn/countdown")
    cameraMatchesPose("restarted spawn")
    markersMatchGeometry("restarted spawn")
    UI.Stop("camera restart fixture")
    assert(UI.SelectTrack("test_oval") and UI.track==Oval and UI.view.scale==1 and
           not UI.mirageBackground:IsShown() and UI.kart.width==UI.kartSprite.quadWidth and
           UI.kart.height==UI.kartSprite.quadHeight,
        "Test Oval remains selectable with its original projection and unscaled sprite quad")
    for _,piece in ipairs(UI.ovalTextures) do
        assert(piece:IsShown(),"returning to Test Oval restores its pooled bands")
    end
    assert(UI.state.tick==0 and UI.clock==nil and UI.race==nil and UI.result==nil and
           not UI.summary:IsShown(),"changing maps clears the old terminal session")
    for _=1,3 do
        assert(UI.SelectTrack("mirage_raceway"))
        assert(UI.SelectTrack("test_oval"))
    end
    assert(env.textureCalls==2+EFFECT_TEXTURES+GATE_KIT_LOADS and loads(env,BACKGROUND_PATH)==1
        and loads(env,KART_PATH)==1 and loads(env,GATE_KIT_PATH)==GATE_KIT_LOADS,
        "background, kart sprite, effect atlases and the gates' kit each load once and are reused across later selections")
    UI.Start()
    env.fire("GLOBAL_MOUSE_DOWN","LeftButton")
    local activeState,activeRace,activeClock=UI.state,UI.race,UI.clock
    UI.OnUpdate(0)
    UI.trackButton.scripts.OnClick(UI.trackButton)
    assert(UI.active and UI.track==Oval and UI.state==activeState and
           UI.race==activeRace and UI.clock==activeClock and not UI.trackButton:IsEnabled(),
        "an active track click neither stops the run nor changes maps")
    UI.stopButton.scripts.OnClick(UI.stopButton)
    env.fire("GLOBAL_MOUSE_DOWN","LeftButton")
    UI.trackButton.scripts.OnClick(UI.trackButton)
    assert(UI.track.id=="mirage_raceway" and UI.race==nil and UI.clock==nil,
        "a later deliberate stopped click can select the other map")
    UI.state.surface="grass"; UI.Stop("rough-salt fixture")
    assert(UI.driftHud.text:find("Rough salt",1,true) and
           not UI.driftHud.text:find("Grass",1,true),
        "Mirage labels its recoverable rough surface as salt")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"switches, races and fallback reuse all UI objects: "..key)
    end
end)

-- An unavailable texture or UV API must preserve a complete previous sample,
-- including its real interruption result, while leaving the fallback playable.
for _,mode in ipairs({"false","nil","throws","missing","uv missing","uv throws"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle(); UI.Start(); UI.OnUpdate(1/60)
        env.combat=true; env.fire("PLAYER_REGEN_DISABLED")
        env.combat=false; env.fire("PLAYER_REGEN_ENABLED"); UI.Toggle()
        local track,state,previous,race,clock,result,laps,checkpoints=
            UI.track,UI.state,UI.previousState,UI.race,UI.clock,UI.result,UI.laps,UI.checkpoints
        local reason,hud,lapHud,summary=UI.stopReason,UI.hud.text,UI.lapHud.text,UI.summaryDetail.text
        local counts={}
        for key,value in pairs(env.counts) do counts[key]=value end
        env.textureMode=mode
        local staging=UI.backgroundStaging
        local loader=staging.SetTexture
        local cropper=staging.SetTexCoord
        if mode=="missing" then staging.SetTexture=false end
        if mode=="uv missing" then staging.SetTexCoord=false
        elseif mode=="uv throws" then
            staging.SetTexCoord=function() error("mock UV API refuses") end
        end
        assert(not UI.SelectTrack("mirage_raceway"),"renderer refusal is explicit: "..mode)
        assert(UI.track==track and UI.state==state and UI.previousState==previous and
               UI.race==race and UI.clock==clock and UI.result==result and
               UI.laps==laps and UI.checkpoints==checkpoints,
            "failed texture cannot replace any retained session identity: "..mode)
        assert(UI.stopReason==reason and UI.hud.text==hud and UI.lapHud.text==lapHud and
               UI.summaryDetail.text==summary and UI.summary:IsShown() and
               not UI.mirageBackground:IsShown() and UI.trackButton:IsEnabled(),
            "failed texture retains sample/result display and working fallback: "..mode)
        assert(UI.status.text:find("Mirage",1,true),"texture refusal stays visible: "..mode)
        for _,piece in ipairs(UI.ovalTextures) do
            assert(piece:IsShown(),"failed texture cannot hide the fallback road: "..mode)
        end
        for key,value in pairs(counts) do
            assert(env.counts[key]==value,"failed texture allocated UI objects: "..mode.."/"..key)
        end
        env.textureMode=nil
        staging.SetTexture=loader
        staging.SetTexCoord=cropper
        assert(UI.SelectTrack("mirage_raceway") and UI.result==nil,
            "explicit retry after fixing a texture can create a fresh map session: "..mode)
    end)
end

-- Scenery-to-scenery selection is staged: even a destructive failed load or
-- UV probe cannot alter the currently shown image, pose or retained run. The
-- active texture's loader also fails here, so preservation cannot rely on a
-- rollback load. Both pooled textures must pass their own UV check.
for _,sourceId in ipairs({"mirage_raceway","stormwind_city","ironforge_gp"}) do
    for _,mode in ipairs({"false","throws","uv missing","uv throws"}) do
        withMock(nil,false,function(env,UI)
            env.fire("ADDON_LOADED","AzerothKart")
            UI.Toggle()
            assert(UI.SelectTrack(sourceId),"load the retained scenery: "..sourceId)
            UI.Start(); UI.OnUpdate(1/60); UI.Stop("retained scenery fixture")
            local targetId=sourceId=="stormwind_city" and "ironforge_gp" or "stormwind_city"
            local front,staging=UI.mirageBackground,UI.backgroundStaging
            local oldPath,oldReady=UI.backgroundPath,UI.mirageTextureReady
            local image=front.texturePath
            local crop=table.concat(front.texCoords,",")
            local cropWrites=front.texCoordWrites
            local track,state,previous,race,clock,result,laps,checkpoints,view=
                UI.track,UI.state,UI.previousState,UI.race,UI.clock,UI.result,UI.laps,UI.checkpoints,UI.view
            local keys,input=UI.keys,UI.input
            env.namespace.Input.set(keys,"W",true)
            env.namespace.Input.sample(keys,input)
            local reason,hud,lapHud,summary=UI.stopReason,UI.hud.text,UI.lapHud.text,UI.summaryDetail.text
            local counts={}
            for key,value in pairs(env.counts) do counts[key]=value end
            assert(UI.cameraApiReady and front:IsShown() and not staging:IsShown(),
                "a previously verified front does not validate its hidden staging partner")
            local frontLoader,loader,cropper=front.SetTexture,staging.SetTexture,staging.SetTexCoord
            local rollbackCalls,attempts=0,0
            front.SetTexture=function(self)
                rollbackCalls=rollbackCalls+1
                self.texturePath=nil
                return false
            end
            staging.SetTexture=function(self)
                attempts=attempts+1
                self.texturePath=nil
                if mode=="throws" then error("destructive staged load refuses") end
                return false
            end
            if mode=="uv missing" then staging.SetTexCoord=false
            elseif mode=="uv throws" then
                staging.SetTexCoord=function(self)
                    self.texCoords={-1,-1,-1,-1}
                    error("destructive staged UV probe refuses")
                end
            end
            assert(not UI.SelectTrack(targetId),"staged refusal is explicit: "..sourceId.."/"..mode)
            assert(UI.mirageBackground==front and UI.backgroundStaging==staging and
                   UI.backgroundPath==oldPath and UI.mirageTextureReady==oldReady and
                   front:IsShown() and not staging:IsShown() and front.texturePath==image and
                   table.concat(front.texCoords,",")==crop and front.texCoordWrites==cropWrites,
                "refused selection preserves the exact visible image, UVs and loaded metadata")
            assert(rollbackCalls==0 and attempts==((mode=="false" or mode=="throws") and 1 or 0),
                "only a UV-validated hidden texture loads; no active-image load or rollback occurs")
            assert(UI.track==track and UI.state==state and UI.previousState==previous and
                   UI.race==race and UI.clock==clock and UI.result==result and UI.laps==laps and
                   UI.checkpoints==checkpoints and UI.view==view and not UI.active and
                   UI.keys==keys and UI.input==input and keys.W and input.accelerate,
                "failed scenery selection preserves authoritative state, clock, camera and input")
            assert(UI.stopReason==reason and UI.hud.text==hud and UI.lapHud.text==lapHud and
                   UI.summaryDetail.text==summary and UI.summary:IsShown(),
                "the retained sample and results remain visible")
            assert(UI.SelectTrack(sourceId) and UI.mirageBackground==front and front.texturePath==image,
                "the retained same-ID choice still points to its valid image")
            front.SetTexture=frontLoader
            staging.SetTexture,staging.SetTexCoord=loader,cropper
            assert(UI.SelectTrack(targetId) and UI.mirageBackground==staging and
                   UI.backgroundStaging==front and not front:IsShown() and staging:IsShown() and
                   staging.texturePath==env.namespace.Courses.get(targetId).background and UI.race==nil,
                "an explicit successful retry swaps the verified staging image and resets the run")
            assert(UI.SelectTrack("test_oval") and not UI.mirageBackground:IsShown() and
                   not UI.backgroundStaging:IsShown(),"the Oval hides both pooled scenery textures")
            for index=#UI.track.gates+1,#UI.gateTextures do
                assert(not UI.gateTextures[index]:IsShown(),"extra city gate strips hide on the Oval")
            end
            for key,value in pairs(counts) do
                assert(env.counts[key]==value,"staging and retries allocate no UI objects: "..key)
            end
        end)
    end
end

-- A gate that was visible near a city's finish cannot survive as an extra
-- strip when selecting a course with fewer gates. The pool itself is reused.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    for _,fixture in ipairs({{id="ironforge_gp",gates=7},{id="stormwind_city",gates=6},
            {id="orgrimmar_canyon",gates=4},{id="test_oval",gates=4}}) do
        assert(UI.SelectTrack(fixture.id) and #UI.track.gates==fixture.gates,
            "the selected course supplies its actual gate count: "..fixture.id)
        for index=fixture.gates+1,#UI.gateTextures do
            assert(not UI.gateTextures[index]:IsShown(),
                "a shorter course hides the prior city's extra gate: "..fixture.id.."/"..index)
        end
        -- Bring the last gate into the follow camera using a stopped pose,
        -- so the next selection must hide an actually visible surplus strip.
        local gate=UI.track.gates[fixture.gates]
        UI.state.x,UI.state.y=(gate.ax+gate.bx)/2,(gate.ay+gate.by)/2
        UI.Stop("gate pool fixture")
        assert(UI.gateTextures[fixture.gates]:IsShown(),
            "the current course's last gate is visible before switching: "..fixture.id)
    end
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"city gate switches reuse the existing pool: "..key)
    end
end)

-- Countdown cues follow fixed ticks independently of the timing HUD. Actual
-- controls are sampled, while neutral physics prevents pre-start preparation.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(not UI.countdownCue:IsShown(),"cold creation keeps the countdown cue hidden")
    UI.Toggle(); UI.Start()
    local Physics,Track=env.namespace.Physics,env.namespace.Track
    local dt=Physics.FIXED_DT
    local spawn=Physics.new(Track)
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local function neutral(label)
        for field,value in pairs(spawn) do
            if field~="tick" then assert(UI.state[field]==value,label..": changed spawn "..field) end
        end
    end
    local function advance(ticks)
        for _=1,ticks do UI.OnUpdate(dt) end
    end
    local function cue(value)
        assert(UI.countdownCue:IsShown() and UI.countdownCue.text==value,
            "expected visible countdown cue "..value)
    end
    assert(UI.race.status=="countdown" and UI.race.startTick==nil and UI.race.totalTicks==0 and
           UI.state.tick==0 and not UI.summary:IsShown(),"Start begins an untimed pre-start phase")
    assert(UI.countdownCue.point[1]=="CENTER" and UI.countdownCue.point[2]==UI.canvas,
        "preallocated countdown cue sits in the canvas center")
    cue("3")
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","A"); env.key(UI,"OnKeyDown","SPACE")
    local input=UI.input
    local writes=UI.countdownCue.textWrites
    advance(59); cue("3"); neutral("first countdown second")
    assert(UI.input==input and input.accelerate and input.left and input.drift,
        "held controls are sampled into the reused input table during countdown")
    UI.OnUpdate(0)
    assert(UI.countdownCue.textWrites==writes,"unchanged cue avoids repeated text writes")
    advance(1); cue("2"); neutral("second countdown cue")
    advance(59); cue("2")
    advance(1); cue("1"); neutral("third countdown cue")
    advance(59); cue("1"); neutral("last pre-start tick")
    assert(UI.state.tick==179 and UI.race.totalTicks==0 and UI.checkpoints.passed==0 and
           UI.laps.completedLaps==0,"pre-start ticks award no course progress or race time")
    advance(1); cue("GO"); neutral("GO transition tick")
    assert(UI.state.tick==180 and UI.clock.steps==180 and UI.race.status=="running" and
           UI.race.startTick==180 and UI.race.totalTicks==0 and UI.laps.lapStartTick==180 and
           UI.checkpoints.lastTick==180,"GO shares the global tick and starts fresh lap timing")
    advance(1)
    assert(UI.state.tick==181 and UI.race.totalTicks==1 and UI.state.speed>0 and
           UI.state.steering>0 and UI.state.driftTicks==0 and UI.state.boostTicks==0,
        "held controls first affect the tick after GO without stored steering or drift charge")
    writes=UI.countdownCue.textWrites
    advance(58); cue("GO")
    assert(UI.race.totalTicks==59 and UI.countdownCue.textWrites==writes,
        "GO stays visible and cached for the first 59 driving ticks")
    advance(1)
    assert(UI.race.totalTicks==60 and not UI.countdownCue:IsShown(),
        "GO hides after one simulated driving second")
    writes=UI.countdownCue.textWrites; UI.OnUpdate(0)
    assert(UI.countdownCue.textWrites==writes,"hidden cue also avoids repeated text writes")
    UI.Stop("countdown controls fixture")

    -- One render callback spans neutral GO and two actual held-input ticks.
    UI.Start(); advance(179)
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","A"); env.key(UI,"OnKeyDown","SPACE")
    UI.OnUpdate(3*dt)
    local reference=Physics.new(Track)
    local empty,held={}, {accelerate=true,left=true,drift=true}
    for _=1,180 do reference=Physics.step(reference,empty,dt,Track) end
    for _=1,2 do reference=Physics.step(reference,held,dt,Track) end
    for field,value in pairs(reference) do
        assert(UI.state[field]==value,"catch-up crossed GO incorrectly for "..field)
    end
    assert(UI.clock.steps==182 and UI.clock.lastSteps==3 and UI.race.totalTicks==2 and
           UI.clock.droppedSeconds==0,"catch-up applies countdown and driving in exact tick order")
    UI.Stop("held GO fixture")
    UI.Start(); env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","SPACE")
    advance(179)
    env.key(UI,"OnKeyUp","W"); env.key(UI,"OnKeyUp","SPACE")
    UI.OnUpdate(3*dt); neutral("released before GO")
    assert(UI.state.tick==182 and not UI.input.accelerate and not UI.input.drift,
        "keys released before GO cannot produce stored throttle or drift")
    UI.Stop("released GO fixture")

    for _,exit in ipairs({"Stop","Escape","focus","combat"}) do
        UI.Start(); env.key(UI,"OnKeyDown","W"); advance(17)
        if exit=="Stop" then UI.Stop("countdown stopped")
        elseif exit=="Escape" then env.key(UI,"OnKeyDown","ESCAPE")
        elseif exit=="focus" then env.focused=false; UI.OnUpdate(dt); env.focused=true
        else env.combat=true; env.fire("PLAYER_REGEN_DISABLED") end
        assert(not UI.active and not UI.countdownCue:IsShown() and next(UI.keys)==nil and
               not UI.input.accelerate and UI.race.totalTicks==0 and UI.race.startTick==nil and
               UI.race.laps.completedLaps==0 and UI.checkpoints.passed==0 and
               UI.summary:IsShown(),exit..": cancellation retains zero race time and releases controls")
        assert(UI.race.status==(exit=="combat" and "interrupted" or "stopped"),
            exit..": cancellation records its actual terminal state")
        local race,clock=UI.race,UI.clock
        local output=#env.output
        UI.OnUpdate(1)
        if exit=="combat" then env.combat=false; env.fire("PLAYER_REGEN_ENABLED") end
        if not UI.window:IsShown() then UI.Toggle() end
        assert(UI.race==race and UI.clock==clock and not UI.active and
               not UI.countdownCue:IsShown() and #env.output==output,
            exit..": inactive update and reopen cannot resume the cancelled countdown")
        UI.restartButton.scripts.OnClick(UI.restartButton)
        assert(UI.active and UI.state.tick==0 and UI.race.status=="countdown" and
               UI.race.totalTicks==0 and UI.race.startTick==nil and not UI.summary:IsShown(),
            exit..": explicit Restart creates a complete fresh countdown")
        cue("3"); neutral(exit.." restart")
        UI.Stop("next cancellation fixture")
    end
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"countdown/cancel/restart allocated UI objects: "..key)
    end
end)

-- Consecutive directional checkpoints award repeatable fixed-tick laps. Finish
-- feedback is immediate, while the running lap clock shares the throttled HUD.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    local Track,Physics=env.namespace.Track,env.namespace.Physics
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    -- The Oval fixture has no gate kit: each line keeps a plain colour, faint
    -- white for a later gate, the default gold for the next, and a passed
    -- gate's gold flashing out (Presentation.GATE_LINE).
    local function gateColor(index,r,g,b,a)
        local color,start=UI.gateTextures[index].color,UI.gateFlashes[index]
        if start then -- a gate passed moments ago shows its gold flash, fading to its own look
            local flash=env.namespace.Presentation.gateLineAlpha("passed",(UI.state.tick-start)*Physics.FIXED_DT)
            r,g,b,a=1,.86,.45,math.max(a,flash)
        end
        assert(color[1]==r and color[2]==g and color[3]==b and color[4]==a,
            "unexpected checkpoint tint for gate "..index)
    end
    assert(#Track.gates==4 and #UI.gateTextures==GATE_STRIPS,"four track gates use pooled strips")
    for index=#Track.gates+1,GATE_STRIPS do
        assert(not UI.gateTextures[index]:IsShown(),"strips beyond the track's gates stay hidden")
    end
    assert(UI.checkpoints.passed==0 and UI.checkpoints.nextGate==1 and
           not UI.checkpoints.complete and UI.checkpoints.lastTick==0,
        "fresh drive starts before the first checkpoint")
    assert(UI.checkpointHud.text=="Checkpoints: 0/4 | Next: North",
        "fresh HUD explains the first required checkpoint")
    assert(UI.checkpointHud.point[5]==154,"checkpoint text stays above the other HUD rows")
    assert(UI.laps.completedLaps==0 and UI.laps.currentLapTicks==0 and
           UI.laps.lastLapTicks==nil and UI.laps.lapStartTick==0 and
           UI.laps.lastTick==0 and UI.laps.lastFinishTick==nil and
           UI.laps.bestLapTicks==nil and UI.laps.bestLapNumber==nil and
           UI.laps.checkpoints==UI.checkpoints,
        "fresh lap timing owns the same checkpoint sample")
    assert(UI.lapHud.text=="Laps: 0 | Current: 0.00s | Last: -- | Best: --" and
           UI.lapHud.point[5]==176,"fresh lap HUD has its own pooled row")
    for index,gate in ipairs(Track.gates) do
        local strip=UI.gateTextures[index]
        local width=gate.ax==gate.bx and 5 or math.abs(gate.bx-gate.ax)
        local height=gate.ay==gate.by and 5 or math.abs(gate.by-gate.ay)
        assert(strip.point[1]=="BOTTOMLEFT" and strip.point[2]==UI.canvas and
               strip.point[3]=="BOTTOMLEFT" and strip.point[4]==(gate.ax+gate.bx-width)/2 and
               strip.point[5]==(gate.ay+gate.by-height)/2,
            "gate strip follows track endpoints with its clipped rectangle anchor")
        if gate.ax==gate.bx then
            assert(strip.width==5 and strip.height==math.abs(gate.by-gate.ay),
                "vertical gate strip covers its crossing segment")
        else
            assert(gate.ay==gate.by and strip.height==5 and strip.width==math.abs(gate.bx-gate.ax),
                "horizontal gate strip covers its crossing segment")
        end
        if index==1 then gateColor(index,1,.86,.45,.6)
        else gateColor(index,1,1,1,.16) end
    end
    local startGate=Track.gates[4]
    assert(startGate.name=="Start" and startGate.ay==Track.centerY and
           startGate.by==Track.centerY and startGate.nx==0 and startGate.ny==1,
        "right-side start gate crosses the spawn lane in the driving direction")
    local function cross(index,wrongWay)
        local gate=Track.gates[index]
        local nx,ny=gate.nx,gate.ny
        if wrongWay then nx,ny=-nx,-ny end
        UI.state.x=(gate.ax+gate.bx)/2-nx
        UI.state.y=(gate.ay+gate.by)/2-ny
        UI.state.heading=nx==1 and 0 or nx==-1 and math.pi or
            ny==1 and math.pi/2 or -math.pi/2
        UI.state.speed=200; UI.state.steering=0
        UI.OnUpdate(Physics.FIXED_DT)
    end
    finishCountdown(UI)
    cross(3)
    assert(UI.checkpoints.passed==0,"crossing South before North cannot skip the ordered course")
    cross(1)
    assert(UI.checkpoints.passed==1 and UI.checkpoints.nextGate==2 and
           UI.checkpoints.lastTick==UI.state.tick,
        "actual fixed-step North crossing advances one checkpoint")
    assert(UI.checkpointHud.text=="Checkpoints: 1/4 | Next: West",
        "checkpoint HUD refreshes immediately before the periodic timing HUD")
    gateColor(1,1,.86,.45,.95); gateColor(2,1,.86,.45,.6)
    assert(UI.gateFlashes[1]==UI.state.tick,"the gate just passed flashes")
    local writes={}
    for index,strip in ipairs(UI.gateTextures) do writes[index]=strip.colorWrites end
    local hudWrites=UI.checkpointHud.textWrites
    for _=1,3 do UI.OnUpdate(0) end
    for index,strip in ipairs(UI.gateTextures) do
        assert(strip.colorWrites==writes[index],"a frame without a tick rewrites no gate's colour")
    end
    cross(1)
    assert(UI.checkpoints.passed==1,"recrossing an accepted gate cannot duplicate progress")
    for index,strip in ipairs(UI.gateTextures) do
        assert(index==1 or strip.colorWrites==writes[index],"unchanged progress does not rewrite gate tints")
    end
    assert(UI.checkpointHud.textWrites==hudWrites,
        "render-only and irrelevant crossings do not rewrite checkpoint text")
    for index=2,4 do cross(index) end
    local firstFinishTick=UI.state.tick
    local firstLapTicks=firstFinishTick-countdownTicks
    assert(UI.laps.completedLaps==1 and UI.laps.lastLapTicks==firstLapTicks and
           UI.laps.currentLapTicks==0 and UI.laps.lastFinishTick==firstFinishTick and
           UI.laps.lapStartTick==firstFinishTick and UI.laps.bestLapTicks==firstLapTicks and
           UI.laps.bestLapNumber==1,
        "first ordered circuit records its exact duration from the GO tick")
    assert(not UI.checkpoints.complete and UI.checkpoints.passed==0 and
           UI.checkpoints.nextGate==1 and UI.checkpoints.lastTick==firstFinishTick and
           UI.checkpoints==UI.laps.checkpoints and UI.active and UI.result==nil,
        "a nonfinal lap rearms North while the three-lap run remains active")
    local function lapCaption(completed,current,last)
        return ("Laps: %d | Current: %.2fs | Last: %.2fs | Best: %.2fs (lap 1)"):format(
            completed,current*Physics.FIXED_DT,last*Physics.FIXED_DT,
            firstLapTicks*Physics.FIXED_DT)
    end
    assert(UI.lapHud.text==lapCaption(1,0,firstLapTicks),
        "finish refreshes exact lap feedback before the periodic HUD interval")
    assert(UI.checkpointHud.text=="Checkpoints: 0/4 | Next: North",
        "a completed lap displays the next circuit's first required gate")
    gateColor(1,1,.86,.45,.6)
    for index=2,4 do gateColor(index,1,1,1,.16) end
    assert(UI.gateFlashes[4]==firstFinishTick and UI.gateTextures[4].color[4]==.95,
        "a lap's end flashes its last gate at full brightness")
    cross(4); cross(1,true)
    assert(UI.laps.completedLaps==1 and UI.laps.lastLapTicks==firstLapTicks and
           UI.checkpoints.passed==0,
        "duplicate Start crossings and wrong-way North cannot award another lap")
    local lapWrites=UI.lapHud.textWrites
    for _=1,3 do UI.OnUpdate(0) end
    assert(UI.lapHud.textWrites==lapWrites,"render-only frames do not rewrite lap timing")
    UI.state.speed=0
    for _=1,15 do UI.OnUpdate(Physics.FIXED_DT) end
    assert(UI.laps.currentLapTicks==UI.state.tick-firstFinishTick and
           UI.lapHud.textWrites>lapWrites and
           UI.lapHud.text:find("Laps: 1 | Current:",1,true),
        "running lap time advances only on fixed ticks and refreshes at the HUD interval")
    for index=1,4 do cross(index) end
    local secondFinishTick=UI.state.tick
    local secondLapTicks=secondFinishTick-firstFinishTick
    assert(UI.laps.completedLaps==2 and UI.laps.lastLapTicks==secondLapTicks and
           secondLapTicks>firstLapTicks and UI.laps.currentLapTicks==0 and
           UI.laps.bestLapTicks==firstLapTicks and UI.laps.bestLapNumber==1 and
           UI.laps.lastFinishTick==secondFinishTick and
           UI.laps.lapStartTick==secondFinishTick and
           UI.lapHud.text==lapCaption(2,0,secondLapTicks),
        "a slower second circuit updates last-lap timing and retains the first lap as best")
    assert(UI.checkpoints.passed==0 and UI.checkpoints.nextGate==1 and
           not UI.checkpoints.complete and UI.laps.checkpoints==UI.checkpoints,
        "every finished lap rearms the same directional course")
    UI.state.speed=0; UI.OnUpdate(Physics.FIXED_DT)
    UI.Stop("lap fixture")
    local progress,pose,hud=UI.checkpoints,UI.state,UI.checkpointHud.text
    local laps,lapHud=UI.laps,UI.lapHud.text
    local retained,retainedLaps={},{}
    for key,value in pairs(progress) do retained[key]=value end
    for key,value in pairs(laps) do retainedLaps[key]=value end
    assert(hud=="Last drive | Checkpoints: 0/4 | Next: North" and
           lapHud=="Last drive | "..lapCaption(2,1,secondLapTicks),
        "Stop flushes the partial next lap and labels all retained progress")
    local bestCaption=("Best: %.2fs (lap 1)"):format(firstLapTicks*Physics.FIXED_DT)
    assert(UI.summaryDetail.text:find("\n"..bestCaption,1,true),
        "partial Stop summary includes the completed best lap on its third line")
    UI.OnUpdate(1); UI.Toggle(); UI.Toggle()
    assert(UI.checkpoints==progress and UI.state==pose and UI.checkpointHud.text==hud and
           UI.laps==laps and UI.lapHud.text==lapHud,
        "inactive update and reopen retain the same lap/checkpoint samples and captions")
    for key,value in pairs(retained) do
        assert(progress[key]==value,"stopped checkpoint progress changed "..key)
    end
    for key,value in pairs(retainedLaps) do
        assert(laps[key]==value,"stopped lap timing changed "..key)
    end
    env.focus={}; UI.Start()
    assert(UI.laps==laps and UI.lapHud.text==lapHud and
           UI.summaryDetail.text:find(bestCaption,1,true),
        "refused Start retains completed best-lap timing in both stopped displays")
    env.focus=nil
    UI.Start()
    assert(UI.checkpoints~=progress and UI.checkpoints.passed==0 and
           UI.checkpoints.nextGate==1 and not UI.checkpoints.complete and
           UI.checkpoints.lastTick==0 and UI.checkpointHud.text=="Checkpoints: 0/4 | Next: North",
        "fresh Start resets the course sample and its retained caption")
    assert(UI.laps~=laps and UI.laps.completedLaps==0 and UI.laps.currentLapTicks==0 and
           UI.laps.lapStartTick==0 and UI.laps.lastTick==0 and
           UI.laps.lastFinishTick==nil and UI.laps.lastLapTicks==nil and
           UI.laps.bestLapTicks==nil and UI.laps.bestLapNumber==nil and
           UI.laps.checkpoints==UI.checkpoints and
           UI.lapHud.text=="Laps: 0 | Current: 0.00s | Last: -- | Best: --",
        "fresh Start resets all lap timing and replaces the retained lap object")
    gateColor(1,1,.86,.45,.6)
    for index=2,4 do gateColor(index,1,1,1,.16) end
    UI.Stop("lap fixture done")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"lap/checkpoint updates allocated UI objects: "..key)
    end
end)

-- Closing results dismisses presentation only, and stays dismissed for that
-- ended run while its final pose, timing and lap feedback remain available.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local activeRace=UI.race
    UI.DismissSummary()
    assert(UI.active and UI.race==activeRace and UI.window.keyboard and
           not UI.summary:IsShown(),"dismissal cannot end an active countdown")
    finishCountdown(UI)
    env.key(UI,"OnKeyDown","W")
    for _=1,8 do UI.OnUpdate(1/60) end
    UI.Stop("dismissal fixture")
    assert(UI.summary:IsShown() and UI.summaryTitle.text=="RUN STOPPED",
        "stopping a run presents its partial result")
    local button=UI.dismissSummaryButton
    assert(button and button.parent==UI.summary and button.text=="Close results" and
           type(button.scripts.OnClick)=="function","results have a reachable close control")
    local race,pose,clock,laps,checkpoints=UI.race,UI.state,UI.clock,UI.laps,UI.checkpoints
    local previous,result=UI.previousState,UI.result
    local lapHud,checkpointHud,detail=UI.lapHud.text,UI.checkpointHud.text,UI.summaryDetail.text
    local snapshots={}
    for _,sample in ipairs({race,pose,clock,laps,checkpoints}) do
        local values={}
        for key,value in pairs(sample) do values[key]=value end
        snapshots[#snapshots+1]={sample=sample,values=values}
    end
    button.scripts.OnClick(button)
    assert(UI.window:IsShown() and not UI.summary:IsShown() and not UI.active and
           UI.startButton:IsEnabled() and UI.trackButton:IsEnabled() and
           not UI.stopButton:IsEnabled() and not UI.window.keyboard and UI.window.propagate,
        "Close results leaves the track and idle menu available without recapturing input")
    UI.OnUpdate(1); UI.Stop("repeated stop"); UI.Toggle(); UI.Toggle()
    local closeButton
    for _,item in ipairs(env.frames) do if item.text=="Close" then closeButton=item end end
    closeButton.scripts.OnClick(closeButton); UI.Start(); UI.Toggle()
    env.focus={}; UI.Start(); env.focus=nil
    env.combat=true; UI.Start(); env.combat=false
    assert(UI.window:IsShown() and not UI.summary:IsShown() and not UI.active and
           UI.race==race and UI.state==pose and UI.clock==clock and UI.laps==laps and
           UI.checkpoints==checkpoints and UI.previousState==previous and UI.result==result and
           UI.lapHud.text==lapHud and UI.checkpointHud.text==checkpointHud and
           UI.summaryDetail.text==detail,
        "repeated Stop, close/reopen and rejected Starts cannot resurrect dismissed results")
    for _,snapshot in ipairs(snapshots) do
        for key,value in pairs(snapshot.values) do
            assert(snapshot.sample[key]==value,"dismissed result sample changed: "..key)
        end
        for key,value in pairs(snapshot.sample) do
            assert(snapshot.values[key]==value,"dismissed result sample gained a field: "..key)
        end
    end
    UI.Start()
    local nextRace=UI.race
    assert(UI.active and nextRace~=race and nextRace.status=="countdown" and
           not UI.summary:IsShown(),"Start creates a fresh run after dismissing results")
    UI.DismissSummary()
    assert(UI.active and UI.race==nextRace and UI.window.keyboard,
        "result dismissal cannot interfere with the next active run")
    UI.Stop("next ended run")
    assert(UI.summary:IsShown() and UI.summaryTitle.text=="RUN STOPPED",
        "the next ended run presents a new summary")
    button.scripts.OnClick(button)
    assert(UI.SelectTrack("mirage_raceway") and UI.race==nil and not UI.summary:IsShown(),
        "track selection clears the ended session after results are dismissed")
    UI.Start(); UI.Stop("new track run")
    assert(UI.summary:IsShown(),"a run on the newly selected track still presents results")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"result dismissal/restart allocated UI objects: "..key)
    end
end)

-- The third ordered circuit is terminal, including when the finish lands in a
-- multi-tick render callback. Results and the pooled restart flow stay usable.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.race==nil and not UI.summary:IsShown(),
        "cold creation does not invent a run or display a result")
    UI.Toggle(); UI.Start()
    local Track,Physics=env.namespace.Track,env.namespace.Physics
    local dt=Physics.FIXED_DT
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    assert(UI.race.status=="countdown" and UI.race.targetLaps==3 and
           UI.laps==UI.race.laps and UI.checkpoints==UI.laps.checkpoints,
        "deliberate Start creates a countdown with shared lap/checkpoint samples")
    assert(not UI.summary:IsShown(),"running drive keeps the pooled summary hidden")
    local function cross(index,elapsed)
        local gate=Track.gates[index]
        UI.state.x=(gate.ax+gate.bx)/2-gate.nx
        UI.state.y=(gate.ay+gate.by)/2-gate.ny
        UI.state.heading=gate.nx==1 and 0 or gate.nx==-1 and math.pi or
            gate.ny==1 and math.pi/2 or -math.pi/2
        UI.state.speed=200; UI.state.steering=0
        UI.OnUpdate(elapsed or dt)
    end
    finishCountdown(UI)
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","SPACE")
    UI.OnUpdate(2*dt) -- First lap is slower; the second and third then tie.
    for lap=1,3 do
        for index=1,4 do
            cross(index,lap==3 and index==4 and 3*dt or dt)
        end
        if lap<3 then
            assert(UI.active and UI.race.status=="running" and UI.result==nil,
                "nonfinal laps keep the run active without a terminal result")
        end
        assert(UI.laps.bestLapTicks==(lap==1 and 6 or 4) and
               UI.laps.bestLapNumber==(lap==1 and 1 or 2),
            "a faster second lap replaces the best and a tied third keeps lap two")
    end
    local race,result,clock,pose=UI.race,UI.result,UI.clock,UI.state
    local records=env.namespace.SoloRecords
    local savedScores,finishedRun=AzerothKartDB.highscores,UI.soloRun
    local score=records.GetView("test_oval").rows[1]
    assert(UI.scoreResult.saved and UI.soloRun.attempted and score.totalTicks==14 and
        score.playerName=="Lene Conradi" and score.finishedAt==1792756800 and
        env.nameReads==1 and env.dateReads==1,
        "one solo total/name/date saved at the actual finish, excluding post-finish remainder")
    assert(not UI.active and race.status=="finished" and race.finishTick==countdownTicks+14 and
           race.totalTicks==14 and race.laps.completedLaps==3 and
           race.laps.lastLapTicks==4 and pose.tick==countdownTicks+14,
        "the third directional finish freezes the fourteenth driving tick and all three laps")
    assert(result.status=="finished" and result.reason=="Three-lap run complete" and
           result.tick==countdownTicks+14 and result.totalTicks==14 and result.completedLaps==3,
        "finish result exposes actual terminal lap/time values")
    assert(clock.steps==countdownTicks+14 and clock.lastSteps==1 and clock.hitchFrames==0 and
           math.abs(clock.droppedSeconds-2*dt)<1e-10 and math.abs(clock.accumulator)<1e-10,
        "finish stops remaining catch-up ticks and accounts for them without a false hitch")
    assert(math.abs(clock.steps*dt+clock.droppedSeconds+clock.accumulator-
           clock.elapsedSeconds)<1e-10,"finish frame retains complete elapsed accounting")
    assert(UI.window.keyboard==false and UI.window.propagate and next(UI.keys)==nil and
           not UI.input.accelerate and not UI.input.drift and not UI.countdownCue:IsShown(),
        "automatic finish releases held/sampled controls and hides the start cue")
    local poseX,poseY=kartAnchor(UI,pose.x,pose.y)
    assert(UI.previousState==pose and UI.kart.point[4]==poseX and UI.kart.point[5]==poseY and
           kartFaces(env,UI,pose.heading),
        "automatic finish renders the exact terminal pose")
    assert(UI.checkpointHud.text:find("Checkpoints: 3-lap run complete",1,true),
        "terminal checkpoint HUD explains completion instead of requesting another circuit")
    assert(UI.summary:IsShown() and UI.summary.parent==UI.canvas and
           UI.summary.width==460 and UI.summary.height==336 and
           UI.summaryTitle.text=="RUN COMPLETE",
        "finished run displays its preallocated summary panel")
    assert(UI.summaryDetail.text:find("3/3",1,true) and
           UI.summaryDetail.text:find(("%.2fs"):format(14*dt),1,true) and
           UI.summaryDetail.text:find(("%.2fs"):format(4*dt),1,true) and
           UI.summaryDetail.text:find(("\nBest: %.2fs (lap 2)"):format(4*dt),1,true) and
           UI.lapHud.text:find(("Best: %.2fs (lap 2)"):format(4*dt),1,true),
        "summary and final HUD display the faster second lap, retained after a tied third")
    assert(UI.restartButton.parent==UI.summary and UI.restartButton.text=="Restart" and
           type(UI.restartButton.scripts.OnClick)=="function",
        "summary exposes a reachable explicit Restart control")
    local output=#env.output
    local finishReason,finishHud,finishDetail=UI.stopReason,UI.hud.text,UI.summaryDetail.text
    UI.OnUpdate(1); UI.Stop("later ordinary stop"); UI.Toggle(); UI.Toggle()
    assert(AzerothKartDB.highscores==savedScores and env.nameReads==1 and env.dateReads==1,
        "Stop/close/reopen/inactive callbacks do not resubmit a completed score")
    assert(UI.race==race and UI.result==result and UI.clock==clock and UI.state==pose and
           UI.state.tick==countdownTicks+14 and UI.stopReason==finishReason and UI.hud.text==finishHud and
           UI.summaryDetail.text==finishDetail and UI.summary:IsShown() and
           UI.summaryTitle.text=="RUN COMPLETE",
        "inactive updates, Stop, close and reopen retain the same completed run")
    local closeButton
    for _,item in ipairs(env.frames) do if item.text=="Close" then closeButton=item end end
    closeButton.scripts.OnClick(closeButton)
    UI.Start()
    assert(not UI.window:IsShown() and UI.race==race and UI.result==result,
        "hidden Start cannot replace a completed result")
    UI.Toggle(); env.combat=true; UI.Start()
    assert(not UI.active and UI.race==race and UI.result==result and UI.summary:IsShown() and
           UI.summaryDetail.text==finishDetail,
        "refused combat-time Start preserves the completed summary")
    env.fire("PLAYER_REGEN_DISABLED"); UI.InterruptCombat(); UI.OnUpdate(1)
    assert(not UI.window:IsShown() and UI.race==race and UI.result==result and #env.output==output,
        "combat after finish cannot turn the completed result into a new interruption")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED"); UI.Toggle()
    env.focus={}; UI.Start()
    assert(UI.race==race and UI.result==result and UI.summary:IsShown() and
           UI.summaryDetail.text==finishDetail,
        "refused text-focus Start preserves the same completed summary")
    env.focus=nil
    UI.restartButton.scripts.OnClick(UI.restartButton)
    assert(UI.soloRun~=finishedRun and not UI.soloRun.attempted and UI.scoreResult==nil,
        "accepted Restart creates a fresh capture and clears its saved notice")
    assert(UI.active and UI.race~=race and UI.race.status=="countdown" and
           UI.result==nil and UI.state.tick==0 and UI.clock~=clock and
           UI.laps==UI.race.laps and UI.laps.completedLaps==0 and
           UI.laps.bestLapTicks==nil and UI.laps.bestLapNumber==nil and
           UI.lapHud.text:find("Best: --",1,true) and not UI.summary:IsShown(),
        "summary Restart begins a fresh run and hides the retained result")
    finishCountdown(UI)
    cross(1); UI.Stop("partial run fixture")
    assert(UI.race.status=="stopped" and UI.race.totalTicks==1 and
           UI.race.laps.completedLaps==0 and UI.checkpoints.passed==1 and
           UI.summary:IsShown() and UI.summaryTitle.text=="RUN STOPPED" and
           UI.summaryDetail.text:find("\nBest: --",1,true),
        "ordinary Stop displays actual partial progress without a finish award")
    UI.restartButton.scripts.OnClick(UI.restartButton)
    finishCountdown(UI)
    for index=1,4 do cross(index) end
    cross(1); env.combat=true; env.fire("PLAYER_REGEN_DISABLED")
    local interrupted=UI.race
    assert(interrupted.status=="interrupted" and interrupted.totalTicks==5 and
           interrupted.laps.completedLaps==1 and UI.checkpoints.passed==1 and
           interrupted.laps.bestLapTicks==4 and interrupted.laps.bestLapNumber==1 and
           UI.summaryDetail.text:find(("\nBest: %.2fs (lap 1)"):format(4*dt),1,true) and
           UI.summaryTitle.text=="GAME INTERRUPTED BY COMBAT" and not UI.window:IsShown(),
        "combat interruption freezes actual partial progress and its summary")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED"); UI.Toggle()
    local interruptedDetail=UI.summaryDetail.text
    assert(UI.race==interrupted and not UI.active and UI.summary:IsShown() and
           UI.lapHud.text:find(("Best: %.2fs (lap 1)"):format(4*dt),1,true),
        "explicit reopen shows the frozen interrupted summary without resuming")
    env.focus={}; UI.Start()
    assert(UI.race==interrupted and UI.summaryDetail.text==interruptedDetail,
        "refused Start retains the best completed lap after interruption")
    env.focus=nil; UI.restartButton.scripts.OnClick(UI.restartButton)
    assert(UI.race.status=="countdown" and UI.laps.bestLapTicks==nil and
           UI.laps.bestLapNumber==nil and UI.lapHud.text:find("Best: --",1,true),
        "explicit Restart clears the interrupted best-lap record")
    UI.Stop("finish/best-lap fixture done")
    assert(AzerothKartDB.highscores==savedScores and env.nameReads==1 and env.dateReads==1,
        "partial Stop/combat/rejected Starts never overwrite the completed personal best")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"finish/restart/partial flow allocated UI objects: "..key)
    end
end)

-- A sprint (Scarlet Graveyard) finishes at its last gate after one run: the
-- HUD, the checkpoint line and the summary say so, and the one-run score is
-- saved on its own board.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    assert(UI.SelectTrack("scarlet_graveyard") and UI.track.laps==1,"the Graveyard is selectable: a sprint")
    UI.Start()
    local Physics=env.namespace.Physics
    local dt=Physics.FIXED_DT
    assert(UI.race.status=="countdown" and UI.race.targetLaps==1,"a sprint's race is one run")
    assert(UI.status.text:find("Sprint | Hold W/Up",1,true) and not UI.status.text:find("3 laps",1,true),
        "sprint countdown status does not promise three laps")
    local function cross(index)
        local gate=UI.track.gates[index]
        UI.state.x=(gate.ax+gate.bx)/2-gate.nx*2
        UI.state.y=(gate.ay+gate.by)/2-gate.ny*2
        UI.state.heading=gate.nx==1 and 0 or gate.nx==-1 and math.pi or
            gate.ny==1 and math.pi/2 or -math.pi/2
        UI.state.speed=200; UI.state.steering=0
        UI.OnUpdate(dt)
    end
    finishCountdown(UI)
    env.key(UI,"OnKeyDown","W")
    UI.OnUpdate(dt)
    assert(UI.lapHud.text:find("Sprint | Time:",1,true),"the lap line times the sprint")
    assert(UI.status.text:find("Sprint | W/A/S/D",1,true) and not UI.status.text:find("3 laps",1,true),
        "the running sprint status preserves one-run wording after GO")
    cross(1); cross(2)
    assert(UI.active and UI.race.status=="running" and UI.checkpoints.passed==2,"two gates down, one to go")
    assert(UI.checkpointHud.text:find("Next: Honor's Tomb",1,true),"the HUD names the next gate")
    cross(3)
    assert(not UI.active and UI.race.status=="finished" and UI.race.reason=="Sprint complete"
        and UI.race.laps.completedLaps==1,"the last gate finishes the sprint")
    assert(UI.checkpointHud.text:find("Checkpoints: sprint complete",1,true),"the checkpoint line says the sprint is done")
    assert(UI.summary:IsShown() and UI.summaryTitle.text=="RUN COMPLETE"
        and UI.summaryDetail.text:find("Sprint | Total:",1,true) and UI.summaryDetail.text:find("All 3 gates",1,true),
        "the summary shows the sprint's total")
    local score=env.namespace.SoloRecords.GetView("scarlet_graveyard").rows[1]
    assert(UI.scoreResult.saved and score and score.lapCount==1 and score.totalTicks==UI.race.totalTicks,
        "the one-run total is saved on the Graveyard's own board")
end)

-- Render interpolation uses the retained fixed-step pair, including updates
-- without a simulation tick. Stop/reopen displays the exact frozen sample.
withMock(nil,false,function(env,UI)
    UI.Stop("before creation")
    -- The single-image kart rotates continuously, so it exposes the exact
    -- interpolated heading; the directional sheet is covered separately.
    env.namespace.Presentation.DEFAULT_KART=singleImageKart(env)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.kart.texturePath==SINGLE_PATH and not UI.kartSprite.frames,"rotating kart fixture")
    UI.Toggle(); UI.Start()
    local function close(actual,expected,label)
        assert(math.abs(actual-expected)<1e-10,label)
    end
    local function exactPose(label)
        close(UI.kart.point[4],UI.state.x,label..": x")
        close(UI.kart.point[5],UI.state.y,label..": y")
        close(UI.kart.rotation,UI.state.heading-math.pi/2,label..": heading")
    end
    assert(UI.previousState==UI.state,"fresh Start collapses interpolation history")
    exactPose("fresh Start")
    finishCountdown(UI)
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","A")
    local dt=env.namespace.Physics.FIXED_DT
    UI.OnUpdate(dt*1.5)
    assert(UI.state.tick==countdownTicks+1 and UI.previousState.tick==countdownTicks,
        "first driving tick retains its GO predecessor")
    local previous,current=UI.previousState,UI.state
    local function blended(alpha)
        close(UI.kart.point[4],previous.x+(current.x-previous.x)*alpha,"blended x")
        close(UI.kart.point[5],previous.y+(current.y-previous.y)*alpha,"blended y")
        close(UI.kart.rotation,previous.heading+(current.heading-previous.heading)*alpha-math.pi/2,
            "blended heading")
    end
    blended(0.5)
    local snapshot={}
    for key,value in pairs(current) do snapshot[key]=value end
    UI.OnUpdate(dt*0.25)
    assert(UI.clock.lastSteps==0 and UI.clock.steps==countdownTicks+1 and
           UI.clock.frames==countdownTicks+2 and
           UI.state==current and UI.previousState==previous,
        "zero-step render advances the blend without replacing simulation history")
    blended(0.75)
    for key,value in pairs(snapshot) do
        assert(current[key]==value,"render interpolation changed simulation field "..key)
    end
    close(UI.clock.accumulator,dt*0.75,"zero-step remainder")
    UI.Stop("interpolation fixture")
    assert(UI.previousState==UI.state,"Stop collapses interpolation history")
    exactPose("Stop")
    local point=UI.kart.point
    local clock={}
    for key,value in pairs(UI.clock) do clock[key]=value end
    UI.OnUpdate(1)
    assert(UI.kart.point==point,"inactive update does not render or resume the blend")
    UI.Toggle(); UI.Toggle()
    exactPose("reopened stopped sample")
    for key,value in pairs(clock) do
        assert(UI.clock[key]==value,"stopped interpolation changed clock "..key)
    end
    UI.Start()
    assert(UI.state.tick==0 and UI.previousState==UI.state,"fresh Start replaces frozen history")
    exactPose("restarted")
    UI.Stop("interpolation fixture done")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"interpolation allocated UI objects: "..key)
    end
end)

-- A short shared-input reference checks every simulation field at three render
-- cadences; visual positions remain within the center clearance of the walls.
for _,fps in ipairs({30,60,144}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle(); UI.Start()
        local Physics,Track=env.namespace.Physics,env.namespace.Track
        local reference=Physics.new(Track)
        local neutral={}
        for _=1,countdownTicks do reference=Physics.step(reference,neutral,Physics.FIXED_DT,Track) end
        finishCountdown(UI)
        local controls={accelerate=true,left=true,drift=true}
        for _=1,120 do reference=Physics.step(reference,controls,Physics.FIXED_DT,Track) end
        env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","A")
        env.key(UI,"OnKeyDown","SPACE")
        for _=1,2*fps do
            UI.OnUpdate(1/fps)
            local offsetX,offsetY=kartAnchor(UI,0,0)
            local x,y=UI.kart.point[4]-offsetX,UI.kart.point[5]-offsetY
            assert(x>=Track.wallInset and x<=Track.width-Track.wallInset and
                   y>=Track.wallInset and y<=Track.height-Track.wallInset,
                "interpolated kart stays inside wall clearance at "..fps.." FPS")
        end
        for _,field in ipairs({"x","y","heading","speed","tick","impacts","drifting",
            "driftDirection","driftTicks","driftTier","boostTicks","slipAngle","surface","steering","driftGraceTicks"}) do
            assert(UI.state[field]==reference[field],
                "render cadence changed simulation field "..field.." at "..fps.." FPS")
        end
        assert(UI.clock.frames==countdownTicks+2*fps and UI.clock.steps==countdownTicks+120 and
               UI.clock.droppedSeconds==0 and math.abs(UI.clock.accumulator)<1e-10 and
               math.abs(UI.clock.elapsedSeconds-5)<1e-10,
            "interpolation leaves fixed-step clock accounting intact at "..fps.." FPS")
        UI.Stop("cadence fixture done")
    end)
end

-- One short real-track integration: Space survives the key adapter and reaches
-- fixed-step physics. Tier HUD states are injected to avoid a long wall drive.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    assert(UI.driftHud.text:find("Drift:",1,true),"fresh Start shows drift controls")
    finishCountdown(UI)
    UI.state.speed=150
    env.key(UI,"OnKeyDown","W")
    env.key(UI,"OnKeyDown","A")
    env.key(UI,"OnKeyDown","SPACE")
    UI.OnUpdate(1/60)
    assert(UI.active and UI.input.drift and UI.state.drifting and UI.state.driftTicks==1,
        "Space is handled without releasing capture and starts a moving turn drift")
    local tintWrites=UI.kart.vertexColorWrites
    for _=1,15 do UI.OnUpdate(1/60) end
    assert(UI.state.impacts==0 and UI.state.drifting and UI.driftHud.text:find("Drifting",1,true),
        "short drift remains on the real track and appears on the throttled HUD")
    assert(UI.kart.vertexColorWrites==tintWrites and rawget(UI.kart,"color")==nil,
        "drifting never tints the loaded art or replaces the image")
    UI.Stop("drift fixture")
    assert(not UI.input.drift and not UI.keys.SPACE,"Stop clears held and sampled Space")
    for _,tier in ipairs({1,2}) do
        UI.state.drifting=true; UI.state.driftTier=tier
        UI.state.driftTicks=tier==1 and env.namespace.Physics.DRIFT_TIER1_TICKS
            or env.namespace.Physics.DRIFT_TIER2_TICKS
        UI.state.driftGraceTicks=0
        UI.Stop("tier display fixture")
        assert(UI.driftHud.text:find("Tier "..tier.." ready",1,true),"charged tier has visible release feedback")
        local color=UI.meterFill.color
        UI.state.driftGraceTicks=1
        UI.Stop("correction display fixture")
        assert(UI.driftHud.text:find("Correcting",1,true),"correction grace has visible held-charge feedback")
        assert(UI.meterCaption.text:find("CHARGE HELD",1,true),"held charge is explained on the meter")
        for channel,value in ipairs(color) do
            assert(UI.meterFill.color[channel]==value,"correction preserves the earned tier color")
        end
    end
    UI.state.drifting=false; UI.state.driftTier=0; UI.state.driftGraceTicks=0; UI.state.boostTicks=20
    UI.Stop("boost display fixture")
    assert(UI.driftHud.text:find("BOOST",1,true),"remaining boost is visible on the stopped HUD")
    UI.Start()
    assert(not UI.state.drifting and UI.state.driftTicks==0 and UI.state.driftTier==0 and
           UI.state.boostTicks==0 and UI.state.slipAngle==0 and UI.state.steering==0
           and UI.state.driftGraceTicks==0,
        "fresh Start clears charge, correction grace, boost, slip and steering")
    assert(UI.driftHud.text:find("Drift:",1,true),"fresh Start clears old boost feedback")
    UI.Stop("drift fixture done")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"drift feedback allocates no additional UI objects: "..key)
    end
end)

-- Meter feedback uses actual fixed-step charge/boost capacity and preallocated
-- widgets. Inject boundary states and render without a simulation tick.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    local boostCapacity=env.namespace.Physics.BOOST_TIER2_TICKS
    local halfBoost=boostCapacity/2
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local function close(actual,expected,label)
        assert(math.abs(actual-expected)<1e-10,label)
    end
    local function caption(words)
        assert(UI.meterCaption.text:find(words,1,true),"missing meter caption: "..words)
    end
    local function sample(ticks,boost,surface,grace)
        UI.state.surface=surface or "road"
        UI.state.drifting=ticks>0
        UI.state.driftTicks=ticks
        UI.state.driftTier=0 -- Display must derive thresholds from actual charge.
        UI.state.driftGraceTicks=grace or 0
        UI.state.boostTicks=boost or 0
        local tick=UI.state.tick
        UI.OnUpdate(0)
        assert(UI.state.tick==tick,"meter render must not advance simulation")
    end
    assert(UI.window.width==856 and UI.window.height==762,"lap/checkpoint HUD and meter fit the expanded window")
    assert(UI.meterBackground.width==300 and UI.meterBackground.height==12,
        "meter has a fixed readable capacity")
    local point=UI.meterBackground.point
    assert(point[1]=="BOTTOMLEFT" and point[2]==UI.window and point[3]=="BOTTOMLEFT" and
           point[4]==28 and point[5]==52,"meter stays below the text HUD")
    for index,mark in ipairs({UI.meterTier1Mark,UI.meterTier2Mark}) do
        assert(mark.width==2 and mark.height==16,"tier markers remain visible above the fill")
        assert(mark.point[4]==28+150*index-1 and mark.point[5]==50,
            "tier markers identify half and full charge")
    end
    sample(0); caption("DRIFT CHARGE")
    assert(not UI.meterFill:IsShown(),"zero charge hides the fill")
    assert(UI.meterTier1Label.text=="Tier 1" and UI.meterTier2Label.text=="Tier 2",
        "charge meter labels explain its thresholds")
    sample(29); caption("DRIFT CHARGE")
    assert(UI.meterFill:IsShown(),"partial charge shows the fill")
    close(UI.meterFill.width,300*29/60,"charge before tier one")
    sample(30); caption("TIER 1 READY")
    close(UI.meterFill.width,150,"tier one reaches the first marker")
    sample(60); caption("TIER 2 READY")
    close(UI.meterFill.width,300,"tier two reaches full charge")
    local tierTwoColor=UI.meterFill.color
    sample(60,0,nil,12); caption("CHARGE HELD")
    close(UI.meterFill.width,300,"correcting retains full earned charge")
    for channel,value in ipairs(tierTwoColor) do
        assert(UI.meterFill.color[channel]==value,"holding retains tier-two color")
    end
    sample(30); caption("TIER 1 READY")
    local tierOneColor=UI.meterFill.color
    sample(30,0,nil,1); caption("CHARGE HELD")
    close(UI.meterFill.width,150,"correcting retains the earned first tier")
    for channel,value in ipairs(tierOneColor) do
        assert(UI.meterFill.color[channel]==value,"holding retains tier-one color")
    end
    sample(0,boostCapacity-1); caption("BOOST REMAINING")
    close(UI.meterFill.width,300*(boostCapacity-1)/boostCapacity,"boost uses the common maximum duration")
    assert(UI.meterTier1Label.text=="0.65 s" and UI.meterTier2Label.text=="1.3 s",
        "boost meter labels show remaining-time capacity")
    sample(0,halfBoost)
    close(UI.meterFill.width,150,"half remaining boost reaches the same halfway mark")
    local sizeWrites,colorWrites,textWrites=UI.meterFill.sizeWrites,
        UI.meterFill.colorWrites,UI.meterCaption.textWrites
    UI.OnUpdate(0)
    assert(UI.meterFill.sizeWrites==sizeWrites and UI.meterFill.colorWrites==colorWrites and
           UI.meterCaption.textWrites==textWrites,
        "unchanged meter state does not repeat geometry, color or caption setters")
    for _,surface in ipairs({"grass","wall"}) do
        sample(60,boostCapacity-1,surface,1)
        assert(not UI.meterFill:IsShown(),surface.." clears stale charge and boost feedback")
        caption("DRIFT CHARGE")
    end
    sample(0,halfBoost)
    UI.state.tick=1 -- A retained drive label requires an actual completed sample.
    UI.Stop("meter fixture")
    caption("Last drive | "); caption("BOOST REMAINING")
    close(UI.meterFill.width,150,"Stop retains the actual remaining boost")
    local frozenText=UI.meterCaption.text
    UI.OnUpdate(1)
    assert(UI.meterCaption.text==frozenText and UI.state.boostTicks==halfBoost,
        "stopped meter and boost stay frozen")
    UI.Start()
    assert(not UI.meterFill:IsShown() and UI.state.boostTicks==0,
        "fresh Start resets old boost and meter fill")
    caption("DRIFT CHARGE")
    assert(not UI.meterCaption.text:find("Last drive",1,true),"new drive clears the retained label")
    UI.Stop("meter fixture done")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"meter updates allocated additional UI objects: "..key)
    end
end)

-- Surface feedback shares the existing drift label, including stopped samples.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    assert(UI.state.surface=="road" and UI.driftHud.text:find("Road | Drift:",1,true),
        "fresh drive reports road controls")
    finishCountdown(UI)
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local walls={}
    for _,item in ipairs(env.textures) do
        local color=rawget(item,"color")
        if color and color[1]==0.42 and color[2]==0.44 and color[3]==0.48 then
            walls[#walls+1]={item=item,point=item.point,width=item.width,height=item.height,
                colorWrites=item.colorWrites}
        end
    end
    UI.state.x=400; UI.state.y=240; UI.state.speed=120
    UI.OnUpdate(1/60)
    UI.Stop("grass fixture")
    assert(UI.state.surface=="grass" and UI.driftHud.text:find("Last drive | Grass |",1,true) and
           UI.driftHud.text:find("Rejoin the road",1,true),
        "drivable grass has visible feedback in the retained sample")
    UI.Start()
    finishCountdown(UI)
    UI.state.x=env.namespace.Track.wallInset; UI.state.y=240
    UI.state.heading=math.pi; UI.state.speed=120
    UI.state.steering=1
    UI.state.drifting=true; UI.state.driftDirection=1
    UI.state.driftTicks=60; UI.state.driftTier=2; UI.state.driftGraceTicks=1
    UI.state.boostTicks=20; UI.state.slipAngle=0.2
    env.key(UI,"OnKeyDown","A")
    env.key(UI,"OnKeyDown","SPACE")
    UI.OnUpdate(1/60)
    assert(UI.state.steering==1 and not UI.state.drifting and
           UI.state.driftDirection==0 and UI.state.driftTicks==0 and
           UI.state.driftTier==0 and UI.state.driftGraceTicks==0 and
           UI.state.boostTicks==0 and UI.state.slipAngle==0,
        "wall contact clears drift, boost and slip while retaining the steering command")
    UI.Stop("wall fixture")
    assert(UI.state.surface=="wall" and UI.driftHud.text:find("Last drive | Wall |",1,true),
        "wall contact has visible feedback in the retained sample")
    UI.Start(); finishCountdown(UI); UI.OnUpdate(1/60); UI.Stop("surface fixture done")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"surface feedback allocates no additional UI objects: "..key)
    end
    for _,wall in ipairs(walls) do
        assert(wall.item.point==wall.point and wall.item.width==wall.width and
               wall.item.height==wall.height and wall.item.colorWrites==wall.colorWrites,
            "wall strips remain static across driving and restarting")
    end
end)

for _,mode in ipairs({"missing", "throws"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle(); UI.Start(); UI.OnUpdate(1/60)
        assert(UI.active and UI.state.tick==1,"optional snapping APIs cannot block driving: "..mode)
        assert(UI.objects.frames==UI_FRAMES and UI.objects.textures==UI_TEXTURES and UI.objects.fontStrings==UI_FONTS,
            "snapping fallback preserves UI object budget: "..mode)
        assert(sceneLayerCalls(env,UI)==2+ROOF_PIECES+CANOPY_PIECES,
            "grass, kart outline, roof and arrow priorities remain explicit when snapping is unavailable: "..mode)
    end,nil,mode)
end

local summary
withMock({schemaVersion=1, custom={keep=true}}, false, function(env,UI)
    local originalDB=AzerothKartDB
    env.fire("ADDON_LOADED","UnrelatedAddon")
    assert(not UI.window,"unrelated ADDON_LOADED must not create UI")
    assert(AzerothKartDB==originalDB,"unrelated load must not repair saves")
    assert(#env.frames==1,"bootstrap creates only its event frame")
    local bootstrapFrames=env.counts.frames
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.window and not UI.window:IsShown(),"load creates hidden probe window")
    assert(AzerothKartDB==originalDB and AzerothKartDB.custom.keep,
        "valid unknown save fields must survive initialization")
    assert(not env.frames[1].events.ADDON_LOADED,"load event unregisters after own load")
    for _,event in ipairs({"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
                          "PLAYER_LEAVING_WORLD", "PLAYER_LOGOUT"}) do
        assert(env.frames[1].events[event],"missing lifecycle registration: "..event)
    end
    assert(UI.objects.frames==env.counts.frames-bootstrapFrames,"frame counter matches wrappers")
    assert(UI.objects.textures==env.counts.textures,"texture counter matches wrappers")
    assert(UI.objects.fontStrings==env.counts.fontStrings,"font counter matches wrappers")
    local counts={frames=env.counts.frames,textures=env.counts.textures,
                  fontStrings=env.counts.fontStrings}
    local snappingCalls,drawLayerCalls=env.snappingCalls,sceneLayerCalls(env,UI)
    local function assertPooled()
        assert(env.snappingCalls==snappingCalls and sceneLayerCalls(env,UI)==drawLayerCalls,
            "updates/reopen never reconfigure snapping or draw priority")
        for kind,count in pairs(counts) do
            assert(env.counts[kind]==count,"UI object count grew: "..kind)
        end
    end
    local held=UI.keys
    local function assertReleased(reason)
        assert(not UI.active,reason..": drive stopped")
        assert(UI.window.keyboard==false,reason..": keyboard disabled")
        assert(UI.keys==held and next(held)==nil,reason..": held table cleared in place")
        assert(not UI.input.accelerate and not UI.input.brake and
               not UI.input.left and not UI.input.right and not UI.input.drift,
               reason..": sampled input cleared")
    end
    local function start()
        env.focus=nil; env.focused=true; env.mouseInside=true; env.combat=false
        if not UI.window:IsShown() then UI.Toggle() end
        UI.Start()
        assert(UI.active and UI.window.keyboard,"deliberate Start captures keyboard")
        assert(UI.window.propagate==false,"active input does not propagate")
        assert(UI.state.tick==0 and UI.state.speed==0,"restart resets simulation")
        assert(UI.clock.frames==0 and UI.clock.steps==0,"restart resets clock")
        assert(next(held)==nil,"restart clears prior held keys")
    end
    UI.Start()
    assert(not UI.active,"hidden window cannot capture keyboard")
    UI.Toggle(); env.focus={}; UI.Start()
    assert(not UI.active,"text input focus prevents Start capture")
    env.focus=nil
    start()
    finishCountdown(UI)
    env.key(UI,"OnKeyDown","W")
    env.key(UI,"OnKeyDown","UP")
    env.key(UI,"OnKeyUp","W")
    UI.OnUpdate(1/60)
    assert(UI.input.accelerate and UI.state.speed>0,
        "releasing W must not clear separately held Up")
    env.key(UI,"OnKeyUp","UP")
    UI.OnUpdate(1/60)
    assert(not UI.input.accelerate,"releasing both aliases clears throttle")
    for _,key in ipairs({"ESCAPE","ENTER","NUMPADENTER"}) do
        start(); env.key(UI,"OnKeyDown","W"); UI.OnUpdate(1/60)
        env.key(UI,"OnKeyDown",key)
        assertReleased("keyboard exit "..key)
    end
    start(); env.key(UI,"OnKeyDown","A"); UI.Stop("test")
    assertReleased("Stop")
    start(); UI.window:Hide(); assertReleased("OnHide")
    start(); finishCountdown(UI)
    env.key(UI,"OnKeyDown","W"); UI.OnUpdate(1/60)
    local stopState,stopClock,stopTicks=UI.state,UI.clock,UI.race.totalTicks
    assert(UI.stopButton:IsEnabled() and not UI.startButton:IsEnabled(),
        "Stop is enabled while racing and Start cannot discard the active run")
    env.fire("GLOBAL_MOUSE_DOWN","LeftButton")
    -- Also exercise the old callback directly: even a stray forwarded event
    -- cannot disable Stop before its actual OnClick.
    UI.HandleEvent("GLOBAL_MOUSE_DOWN","LeftButton")
    assert(UI.active and UI.stopButton:IsEnabled(),"mouse-down leaves Stop clickable")
    UI.stopButton.scripts.OnClick(UI.stopButton); assertReleased("Stop button")
    assert(UI.race.status=="stopped" and UI.state==stopState and UI.clock==stopClock and
           UI.race.totalTicks==stopTicks and UI.summary:IsShown() and
           UI.startButton:IsEnabled() and not UI.stopButton:IsEnabled() and
           UI.trackButton:IsEnabled(),"Stop ends the run and retains its partial result")
    assert(not UI.summaryHint.text:find("Controls released",1,true),
        "results offer deliberate next actions without a misleading pause label")
    UI.OnUpdate(1)
    assert(UI.state==stopState and UI.clock==stopClock and UI.race.totalTicks==stopTicks,
        "stopped updates cannot advance race or replace the sample")
    local closeButton
    for _,frame in ipairs(env.frames) do
        if frame.text=="Close" then closeButton=frame end
    end
    assert(closeButton and closeButton.scripts.OnClick,"clickable Close control exists")
    start(); closeButton.scripts.OnClick(closeButton); assertReleased("Close button")
    assert(not UI.window:IsShown(),"Close hides window")
    start(); UI.Toggle(); assertReleased("toggle closed")
    start(); finishCountdown(UI); env.key(UI,"OnKeyDown","W")
    env.key(UI,"OnKeyDown","SPACE")
    local retainedClock=UI.clock
    local retainedRace=UI.race
    local retainedState=UI.state
    for _,key in ipairs({"F","M","1","TAB","LSHIFT","RSHIFT","LCTRL","RCTRL","LALT","RALT","UNKNOWN"}) do
        env.key(UI,"OnKeyDown",key); env.key(UI,"OnKeyUp",key)
        assert(UI.active and UI.window.keyboard and UI.window.propagate==false and
               UI.keys.W and UI.keys.SPACE and UI.clock==retainedClock and
               UI.race==retainedRace and UI.state==retainedState and not UI.summary:IsShown(),
            "unassigned key preserves run and held input: "..key)
    end
    for _,inside in ipairs({true,false}) do
        env.mouseInside=inside
        for _,button in ipairs({"LeftButton","RightButton","MiddleButton","Button4"}) do
            env.fire("GLOBAL_MOUSE_DOWN",button); UI.HandleEvent("GLOBAL_MOUSE_DOWN",button)
            assert(UI.active and UI.stopButton:IsEnabled() and UI.keys.W and UI.keys.SPACE and
                   UI.state==retainedState and UI.race==retainedRace and UI.clock==retainedClock,
                "incidental click keeps controls and run: "..button)
        end
    end
    UI.OnUpdate(1/60)
    assert(UI.active and UI.input.accelerate and UI.input.drift and UI.state.speed>0 and
           UI.race.totalTicks==retainedRace.totalTicks+1,"run continues after incidental input")
    env.key(UI,"OnKeyUp","W"); env.key(UI,"OnKeyUp","SPACE"); UI.OnUpdate(1/60)
    assert(not UI.input.accelerate and not UI.input.drift,"held keys still release normally")
    start(); env.focus={}; UI.OnUpdate(1/60); assertReleased("chat edit box focus")
    start(); env.focus={}; env.key(UI,"OnKeyDown","W")
    assertReleased("chat focus noticed by keyboard callback")
    start(); env.focused=false; UI.OnUpdate(1/60); assertReleased("application focus loss")
    env.focused=true; UI.OnUpdate(1/60)
    assert(not UI.active,"application focus regain must not resume")
    start(); _G.IsGameWindowFocused=nil; UI.OnUpdate(1/60)
    assert(UI.active,"optional focus API absence must not crash")
    _G.IsGameWindowFocused=function() return env.focused end
    UI.Stop("optional API probe")
    for _,event in ipairs({"PLAYER_LEAVING_WORLD","PLAYER_LOGOUT"}) do
        start(); env.key(UI,"OnKeyDown","W"); UI.OnUpdate(1/60)
        env.fire(event); assertReleased(event)
    end
    start(); env.key(UI,"OnKeyDown","W"); UI.OnUpdate(1/60)
    env.combat=true
    local releaseCalls=env.keyboardReleaseCalls
    local interruptionOutput=#env.output
    local interruptedTick=UI.state.tick
    env.fire("PLAYER_REGEN_DISABLED")
    assertReleased("combat event")
    assert(not UI.window:IsShown(),"combat closes the racing window")
    assert(UI.result.status=="interrupted" and UI.result.reason=="Game interrupted by combat",
        "combat keeps the explicit interruption result")
    assert(UI.result.tick==interruptedTick and UI.stopReason==UI.result.reason,
        "hiding preserves the terminal tick/reason")
    local result=UI.result
    env.fire("PLAYER_REGEN_DISABLED"); UI.OnUpdate(1); UI.InterruptCombat()
    assert(UI.result==result and UI.state.tick==interruptedTick,"interruption is terminal once")
    assert(#env.output==interruptionOutput+1,"combat interruption note emitted once")
    assert(env.keyboardReleaseCalls>releaseCalls,"combat explicitly disables keyboard")
    assert(UI.pendingPropagationRelease,"combat defers propagation setter")
    local setters=env.propagationCalls
    UI.Start(); UI.ReleaseInput(); UI.Create(); UI.OnUpdate(1/60)
    assert(env.propagationCalls==setters,"combat paths never invoke propagation setter")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
    assert(not UI.pendingPropagationRelease and UI.window.propagate,
        "combat end restores propagation")
    assert(not UI.active,"combat end must not resume")
    UI.Toggle()
    assert(UI.result==result and UI.status.text:find("Game interrupted by combat",1,true),
        "deliberate reopen retains interruption note until new Start")
    local interruptedClock, interruptedState = UI.clock, UI.state
    local clockValues, stateValues = {}, {}
    for key,value in pairs(interruptedClock) do clockValues[key]=value end
    for key,value in pairs(interruptedState) do stateValues[key]=value end
    local interruptedHud = UI.hud.text
    local function assertRetained(label)
        assertReleased(label)
        assert(UI.result==result and UI.result.tick==interruptedTick,
            label..": terminal result identity/tick retained")
        assert(UI.stopReason==result.reason and UI.status.text:find(result.reason,1,true),
            label..": interruption stays visible and authoritative")
        assert(UI.clock==interruptedClock and UI.state==interruptedState,
            label..": stopped clock/state retained")
        for key,value in pairs(clockValues) do
            assert(UI.clock[key]==value,label..": stopped clock changed "..key)
        end
        for key,value in pairs(stateValues) do
            assert(UI.state[key]==value,label..": stopped state changed "..key)
        end
        assert(UI.hud.text==interruptedHud,label..": stopped HUD retained")
        assert(#env.output==interruptionOutput+1,label..": no duplicate interruption output")
        assertPooled()
    end
    for attempt=1,2 do
        UI.Toggle()
        assert(not UI.window:IsShown(),"repeated toggle closes interrupted window")
        assertRetained("toggle close "..attempt)
        local hiddenStatus=UI.status.text
        UI.Start()
        assert(UI.status.text==hiddenStatus,"hidden Start leaves terminal status unchanged")
        assertRetained("hidden Start "..attempt)
        UI.Toggle()
        assertRetained("toggle reopen "..attempt)
    end
    closeButton.scripts.OnClick(closeButton)
    assert(not UI.window:IsShown(),"Close button hides interrupted window")
    assertRetained("Close button")
    UI.Toggle()
    assertRetained("Close button reopen")
    UI.Stop("Idle stop after interruption")
    assertRetained("inactive Stop")
    local function refusedStart(label, reason)
        UI.Start()
        assertRetained(label)
        assert(UI.status.text:find(reason,1,true),label..": actual Start refusal stays visible")
    end
    env.combat=true
    refusedStart("combat Start refusal","Cannot start while in combat")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
    env.focus={}
    refusedStart("text focus Start refusal","Close text input before starting")
    env.focus=nil
    local textFocusAPI=GetCurrentKeyBoardFocus
    _G.GetCurrentKeyBoardFocus=nil
    refusedStart("missing text focus Start refusal","Input safety APIs unavailable")
    _G.GetCurrentKeyBoardFocus=textFocusAPI
    for _,method in ipairs({"EnableKeyboard","SetPropagateKeyboardInput"}) do
        local prior=UI.window[method]
        UI.window[method]=false
        refusedStart("missing "..method.." Start refusal","Input safety APIs unavailable")
        UI.window[method]=prior
    end
    start()
    assert(UI.result==nil and UI.clock~=interruptedClock,
        "successful explicit Start clears interrupted result and replaces clock")
    assert(not UI.status.text:find(result.reason,1,true),
        "successful Start clears visible interruption note")
    UI.Stop("Ordinary stop")
    assert(UI.stopReason=="Ordinary stop" and UI.status.text:find("Ordinary stop",1,true),
        "later ordinary stop uses its own reason")
    assert(not UI.status.text:find(result.reason,1,true),
        "later ordinary stop does not resurrect interruption note")
    closeButton.scripts.OnClick(closeButton)
    assert(UI.stopReason=="Closed" and not UI.status.text:find(result.reason,1,true),
        "later ordinary Close uses its own reason without stale interruption note")
    start(); env.combat=true; UI.OnUpdate(1/60)
    assertReleased("OnUpdate combat fallback")
    assert(not UI.window:IsShown(),"combat OnUpdate fallback also closes the window")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
    for _,api in ipairs({"InCombatLockdown","GetCurrentKeyBoardFocus"}) do
        UI.Stop("capability probe")
        local prior=_G[api]
        _G[api]=nil
        UI.Start()
        assert(not UI.active,"missing safety API prevents capture: "..api)
        _G[api]=prior
        UI.OnCombatEnded()
    end
    env.namespace.events.GLOBAL_MOUSE_DOWN=false
    if not UI.window:IsShown() then UI.Toggle() end
    UI.Start()
    assert(UI.active,"global mouse event is no longer a capture dependency")
    env.namespace.events.GLOBAL_MOUSE_DOWN=true
    for _,method in ipairs({"EnableKeyboard","SetPropagateKeyboardInput"}) do
        UI.Stop("keyboard capability probe")
        local prior=UI.window[method]
        UI.window[method]=false
        UI.Start()
        assert(not UI.active,"missing keyboard method prevents capture: "..method)
        UI.window[method]=prior
    end
    start()
    local outputBefore=#env.output
    for _=1,1000 do UI.OnUpdate(1/144) end
    assert(UI.clock.frames==1000 and UI.clock.steps>0,"measurable clock advances")
    UI.OnUpdate(1)
    assert(UI.clock.lastSteps<=UI.clock.maxSteps and UI.clock.droppedSeconds>0,
        "frame hitch is bounded and lost time measured")
    assert(#env.output==outputBefore,"OnUpdate must not print chat diagnostics")
    assertPooled()
    UI.Stop("pool probe")
    for _=1,5 do UI.Toggle(); UI.Toggle(); UI.Create() end
    assertPooled()
    UI.ReportProbe()
    assert(#env.output>outputBefore,"explicit probe reports measurable output")
    assert(env.combatPropagationCalls==0,"all mock combat paths avoid propagation setters")
    summary=("mock UI: frames=%d textures=%d fontStrings=%d; tickFrames=%d; combatPropagationCalls=%d")
        :format(UI.objects.frames,UI.objects.textures,UI.objects.fontStrings,
                1001,env.combatPropagationCalls)
end)

withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Create()
    local calls=0
    env.namespace.SessionTransport={GetView=function()
        calls=calls+1
        return {phase="racing",route="WHISPER_LOGGED",traffic={attempts=21,accepted=20,
            throttled=1,failed=0,unknown=0,lastSendCode=3,lastSendOutcome="throttled",
            lastThrottleCode=3,lastThrottleAtMS=10000,
            liveSendIntervalMS=1000,cooldownUntilMS=11000},live={sendIntervalMS=1000,
            remoteIntervalMS=500,remoteAgeMS=400,remote={sampleAgeMS=700},remoteStale=false}}
    end}
    local before=#env.output
    UI.ReportProbe()
    assert(calls==1 and #env.output==before+8,"explicit network probe adds two bounded copied-counter lines")
    assert(env.output[#env.output-1]:find("throttled=1 failed=0 unknown=0 lastCode=3 outcome=throttled throttleCode=3 throttleAtMS=10000",1,true),
        "report preserves the actual native code and classified refusal")
    assert(env.output[#env.output]:find("sendIntervalMS=1000 cooldownUntilMS=11000 peerIntervalMS=500 peerAgeMS=400 sampleAgeMS=700 stale=false",1,true),
        "report separates local pacing from peer cadence, receipt age and sample age")
end)

withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local function probe()
        local first=#env.output+1
        SlashCmdList.AZEROTHKART("probe")
        assert(#env.output==first+5,"explicit probe has six bounded report lines")
        return env.output[first+1],env.output[first+2]
    end
    local _,duration=probe()
    assert(duration:find("activeFrameSeconds=0.0000 simulatedSeconds=0.0000 callbackHz=0.00",1,true),
        "probe before Start has finite zero timing metrics")
    UI.Toggle(); UI.Start()
    assert(UI.hud.text=="Speed: 0 | Ticks: 0 | Dropped: 0.000s | Sample: 0.0s",
        "Start immediately displays a fresh sample")
    env.key(UI,"OnKeyDown","W")
    UI.OnUpdate(1/60+0.004)
    assert(UI.state.tick==1 and UI.hud.text:find("Ticks: 0",1,true),
        "active HUD updates stay throttled")
    UI.Stop("timing sample")
    assert(UI.hud.text:find("Ticks: 1",1,true) and UI.hud.text:find("Speed: 0",1,true),
        "Stop flushes final tick and neutral countdown speed before the next HUD interval")
    local clock=UI.clock
    assert(math.abs(clock.accumulator-0.004)<1e-10,"Stop retains final fractional remainder")
    assert(math.abs(clock.elapsedSeconds-clock.steps*clock.dt-clock.droppedSeconds-clock.accumulator)<1e-10,
        "stopped timing sample accounts for all delivered frame time")
    local counters={}
    for key,value in pairs(clock) do counters[key]=value end
    local hud=UI.hud.text
    local frameLine,timeLine=probe()
    assert(timeLine:find("activeFrameSeconds=0.0207 simulatedSeconds=0.0167 callbackHz=48.39",1,true),
        "probe reports measured frame duration, executed simulation time and callback cadence")
    local output=#env.output
    for _=1,10 do UI.OnUpdate(1) end
    UI.Toggle(); UI.Toggle()
    for key,value in pairs(counters) do
        assert(clock[key]==value,"stopped/reopened sample changed "..key)
    end
    assert(UI.hud.text==hud and #env.output==output,"stopped samples retain their HUD text and do not print automatically")
    local repeatedFrame,repeatedTime=probe()
    assert(repeatedFrame==frameLine and repeatedTime==timeLine,"repeated stopped reports retain identical timing")
    UI.Start()
    assert(UI.clock~=clock and UI.clock.elapsedSeconds==0 and UI.clock.accumulator==0,
        "fresh Start replaces the frozen clock and its remainder")
    assert(UI.hud.text=="Speed: 0 | Ticks: 0 | Dropped: 0.000s | Sample: 0.0s",
        "fresh Start clears the old stopped HUD immediately")
    local writes=UI.hud.textWrites
    output=#env.output
    for _=1,144 do UI.OnUpdate(1/144) end
    assert(UI.hud.textWrites>writes and UI.hud.textWrites-writes<=4,
        "HUD writes stay bounded at four per simulated second during motion")
    UI.OnUpdate(0.537)
    UI.Stop("hitch timing sample")
    assert(UI.clock.lastSteps==5 and UI.clock.droppedSeconds>0.4,"hitch keeps bounded catch-up")
    assert(UI.hud.text:find("Ticks: "..UI.state.tick,1,true),"hitch Stop flushes final HUD")
    assert(math.abs(UI.clock.elapsedSeconds-UI.clock.steps*UI.clock.dt-
           UI.clock.droppedSeconds-UI.clock.accumulator)<1e-10,"hitch sample retains all elapsed time")
    assert(#env.output==output,"active sampling and Stop do not print periodic chat")
end)

-- Optional profiler readings are diagnostic only; normal updates do no reads.
withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle(); UI.Start()
    for _=1,10 do UI.OnUpdate(1/60) end
    assert(not UI.performanceEnabled and UI.performance==nil and env.profileCalls==0,
        "profiling is off by default with zero profiler calls")
    local clock=UI.clock
    SlashCmdList.AZEROTHKART("perf on")
    assert(UI.active and UI.clock==clock and not UI.performanceEnabled,
        "changing profiling during capture is refused without changing driving")
    UI.Stop("profile setup")
    local before=#env.output
    SlashCmdList.AZEROTHKART("  perf  ")
    assert(#env.output==before+3 and env.output[before+1]:find("state=not-started",1,true),
        "explicit perf query has three bounded lines and labels absent samples")
    SlashCmdList.AZEROTHKART("perf nonsense")
    assert(UI.window:IsShown() and env.output[#env.output]:find("Usage:",1,true),
        "invalid perf arguments show usage rather than toggling the window")
    SlashCmdList.AZEROTHKART(" perf on ")
    assert(UI.performanceEnabled and env.profileCalls==1,"arming checks one valid clock reading")
    UI.Start()
    local sample=UI.performance
    before=#env.output
    env.key(UI,"OnKeyDown","W")
    for frame=1,650 do
        if frame==100 then env.key(UI,"OnKeyDown","A") end
        if frame==200 then env.key(UI,"OnKeyUp","A") end
        UI.OnUpdate(1/60)
    end
    assert(sample.attempts==600 and sample.samples==600 and sample.invalid==0,
        "profiled sample caps at 600 active updates")
    assert(env.profileCalls==1801,"no profiler calls occur after the window is full")
    assert(math.abs(sample.simulationMs-6)<1e-8 and math.abs(sample.renderMs-6)<1e-8 and
           math.abs(sample.totalMs-12)<1e-8,"profile phases accumulate known mock milliseconds")
    assert(#env.output==before,"sampling/completion never prints per-frame chat")
    assert(UI.objects.frames==UI_FRAMES and UI.objects.textures==UI_TEXTURES and UI.objects.fontStrings==UI_FONTS,
        "profiling creates no UI objects")
    local state={}
    for key,value in pairs(UI.state) do state[key]=value end
    UI.Stop("profile stopped"); UI.Toggle(); UI.Toggle()
    for _=1,10 do UI.OnUpdate(1) end
    assert(UI.performance==sample and sample.samples==600 and env.profileCalls==1801,
        "Stop and reopen freeze the same diagnostic window")
    before=#env.output
    SlashCmdList.AZEROTHKART("perf")
    assert(#env.output==before+3 and env.output[before+1]:find("state=complete",1,true),
        "completed window is reported explicitly")
    assert(env.output[before+2]:find("totalAvg=0.0200",1,true) and
           env.output[before+3]:find("exclusiveCPU=false",1,true),"timing units/scope are explicit")
    SlashCmdList.AZEROTHKART("perf off")
    assert(not UI.performanceEnabled and UI.performance==sample,"off retains the stopped result")
    UI.Start()
    assert(UI.performance==nil,"a new unprofiled Start clears the prior diagnostic window")
    env.key(UI,"OnKeyDown","W")
    for frame=1,650 do
        if frame==100 then env.key(UI,"OnKeyDown","A") end
        if frame==200 then env.key(UI,"OnKeyUp","A") end
        UI.OnUpdate(1/60)
    end
    for key,value in pairs(state) do
        assert(UI.state[key]==value,"profiling altered deterministic driving field "..key)
    end
    assert(env.profileCalls==1801,"unprofiled drive never reads the profiler")
    UI.Stop("fresh profile")
    SlashCmdList.AZEROTHKART("perf on"); UI.Start()
    assert(UI.performance~=sample and UI.performance.attempts==0,
        "a fresh profiled Start creates a new empty window")
end)

withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    local reader=debugprofilestop
    for _,mode in ipairs({"missing", "throws", "string", "nan", "infinity", "negative"}) do
        if mode=="missing" then _G.debugprofilestop=nil
        else _G.debugprofilestop=function()
            if mode=="throws" then error("mock timer unavailable") end
            if mode=="string" then return "invalid" end
            if mode=="nan" then return 0/0 end
            if mode=="infinity" then return math.huge end
            return -1
        end end
        SlashCmdList.AZEROTHKART("perf on")
        assert(not UI.performanceEnabled,"invalid arm reading rejected: "..mode)
        UI.Start(); UI.OnUpdate(1/60)
        assert(UI.active and UI.state.tick==1,"unavailable profiler cannot block driving: "..mode)
        UI.Stop("unavailable profile")
    end
    -- A reader can fail after arming. Invalid attempts are bounded and must not
    -- become valid zero-cost samples or abort the fixed-step simulation.
    local calls=0
    _G.debugprofilestop=function()
        calls=calls+1
        if calls==1 then return 10 end
        if calls%3==0 then error("mock timer reset/error") end
        return "bad"
    end
    SlashCmdList.AZEROTHKART("perf on"); UI.Start()
    local before=#env.output
    for _=1,610 do UI.OnUpdate(1/60) end
    assert(UI.active and UI.state.tick==610,"clock errors do not stop simulation")
    assert(UI.performance.attempts==600 and UI.performance.samples==0 and UI.performance.invalid==600,
        "invalid reads consume the bounded attempt budget without fabricated samples")
    assert(calls==1801 and #env.output==before,"invalid sampling remains bounded and silent")
    UI.Stop("invalid sample retained")
    _G.debugprofilestop=reader
    SlashCmdList.AZEROTHKART("perf on"); UI.Start()
    local validTimestamp=env.namespace.Performance.validTimestamp
    env.namespace.Performance.validTimestamp=function() error("mock opaque timestamp cannot be compared") end
    for _=1,610 do UI.OnUpdate(1/60) end
    env.namespace.Performance.validTimestamp=validTimestamp
    assert(UI.active and UI.state.tick==610 and UI.performance.attempts==600 and
           UI.performance.invalid==600 and UI.performance.samples==0,
        "arithmetic/validation refusal remains bounded and cannot interrupt driving")
end)

-- Combat onset must also clear an open stopped window. It is not a new
-- interruption of a drive that already ended, and must retain its sample.
for _,scenario in ipairs({"never started", "stopped", "interrupted"}) do
    withMock(nil, false, function(env,UI)
        env.combat=true; env.fire("PLAYER_REGEN_DISABLED")
        assert(not UI.window,"combat before own load does not construct UI")
        env.combat=false
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle()
        if scenario~="never started" then
            UI.Start()
            env.key(UI,"OnKeyDown","W")
            UI.OnUpdate(1/60+0.004)
            if scenario=="interrupted" then
                env.combat=true; env.fire("PLAYER_REGEN_DISABLED")
                env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
                UI.Toggle()
            else
                UI.Stop("Mouse click released controls")
            end
        end
        local clock, state, result=UI.clock, UI.state, UI.result
        local reason, hud, status=UI.stopReason, UI.hud.text, UI.status.text
        local counters, stateValues={}, {}
        for key,value in pairs(clock or {}) do counters[key]=value end
        for key,value in pairs(state) do stateValues[key]=value end
        local output, allocations=#env.output, {}
        for key,value in pairs(env.counts) do allocations[key]=value end
        env.combat=true; env.fire("PLAYER_REGEN_DISABLED")
        assert(not UI.window:IsShown(),scenario..": combat hides stopped window")
        env.fire("PLAYER_REGEN_DISABLED"); UI.InterruptCombat(); UI.OnUpdate(1)
        assert(not UI.active and UI.window.keyboard==false and next(UI.keys)==nil,
            scenario..": combat leaves capture released")
        assert(UI.clock==clock and UI.state==state and UI.result==result,
            scenario..": combat preserves stopped sample/result identities")
        for key,value in pairs(counters) do
            assert(clock[key]==value,scenario..": combat changed stopped clock "..key)
        end
        for key,value in pairs(stateValues) do
            assert(state[key]==value,scenario..": combat changed stopped state "..key)
        end
        assert(UI.stopReason==reason and UI.hud.text==hud and UI.status.text==status,
            scenario..": stopped reason/HUD retained")
        assert(#env.output==output,scenario..": no new interrupted-drive announcement")
        assert(env.combatPropagationCalls==0,scenario..": combat never sets propagation")
        for key,value in pairs(allocations) do
            assert(env.counts[key]==value,scenario..": combat allocated UI objects")
        end
        -- A deliberate reopen can still inspect the old note and Start refusal.
        UI.Toggle(); UI.Start(); UI.OnUpdate(1)
        assert(UI.window:IsShown() and not UI.active,
            scenario..": explicit combat-time inspection stays inactive")
        assert(UI.status.text:find("Cannot start while in combat",1,true),
            scenario..": combat Start refusal remains visible")
        assert(UI.result==result and #env.output==output,
            scenario..": inspection cannot duplicate or replace a result")
        UI.Toggle()
        env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
        assert(not UI.window:IsShown() and not UI.active,
            scenario..": combat ending cannot reopen or resume")
    end)
end

withMock(nil, false, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(not env.namespace.events.GLOBAL_MOUSE_DOWN,"unsupported event not claimed available")
    assert(not env.namespace.eventFailures,"unused mouse event is never registered")
    UI.Toggle(); UI.Start()
    assert(UI.active,"unsupported global mouse event cannot block a drive")
end, "GLOBAL_MOUSE_DOWN")

-- Cold load and toggle in combat may construct ordinary UI, but cannot capture
-- input or invoke the guarded propagation setter. Real API legality is pending.
withMock(nil, true, function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.window and not UI.window:IsShown(),"combat startup creates hidden probe UI")
    assert(UI.window.keyboard==false,"combat startup keeps keyboard disabled")
    UI.Create(); UI.Toggle(); UI.Start()
    assert(not UI.active,"combat cannot start capture")
    assert(env.combatPropagationCalls==0,"combat startup never sets propagation")
    env.combat=false; env.fire("PLAYER_REGEN_ENABLED")
    assert(not UI.active,"deferred startup does not resume a drive")
    assert(UI.window.propagate,"combat end restores propagation after cold load")
    if UI.window:IsShown() then UI.Toggle() end
    UI.Toggle()
    assert(UI.window and UI.window:IsShown(),"explicit toggle can create after combat")
end)

for _,fixture in ipairs({
    {value=false}, {value="bad save"}, {value=42},
    {value={custom="preserve"}},
    {value={schemaVersion="bad",custom="preserve"}},
    {value={schemaVersion=0/0,custom="preserve"}},
    {value={schemaVersion=math.huge,custom="preserve"}},
    {value={schemaVersion=0,custom="preserve"}},
    {value={schemaVersion=1.5,custom="preserve"}},
    {value={schemaVersion=42,custom="preserve"}},
}) do
    local originalSchema=type(fixture.value)=="table" and fixture.value.schemaVersion or nil
    withMock(fixture.value, false, function(env)
        env.fire("ADDON_LOADED","AzerothKart")
        if type(fixture.value)~="table" then
            assert(AzerothKartDB==fixture.value,"malformed root save is preserved for recovery")
            assert(not env.namespace.SoloRecords.GetView("test_oval").writable,"malformed root makes scores read-only")
            return
        end
        assert(type(AzerothKartDB)=="table","table save remains a table")
        local expected=originalSchema
        if expected==nil then expected=1 end
        local actual=AzerothKartDB.schemaVersion
        assert(actual==expected or (actual~=actual and expected~=expected),
            "M0 schema marker initialized only when absent; existing values preserved")
        if type(fixture.value)=="table" then
            assert(AzerothKartDB==fixture.value and AzerothKartDB.custom=="preserve",
                "save repair preserves unknown fields in place")
        end
    end)
end
-- Kart sprite (Claude visual scope). The goblin drag car loads once at creation,
-- is tinted with vertex colors and is never replaced by SetColorTexture; every
-- failed load keeps the original primitive. Mock calls only: actual client
-- alpha, filtering, facing and missing-file semantics remain pending.
-- Loaded art stays untinted in every phase (the drift/boost effects show it);
-- only the primitive fallback keeps phase colours.
local NEUTRAL={1,1,1}
local primitiveColors={[0]={0.98,0.54,0.14},{0.35,0.65,1.00},{1.00,0.86,0.20},{1.00,0.35,0.78},
    {0.20,1.00,0.88}}
local function expectedTint(state)
    return state.boostTicks>0 and 4 or (state.drifting and 1+state.driftTier or 0)
end
local function sameRGB(actual,expected)
    return type(actual)=="table" and math.abs(actual[1]-expected[1])<1e-12 and
        math.abs(actual[2]-expected[2])<1e-12 and math.abs(actual[3]-expected[3])<1e-12 and
        actual[4]==1
end
local function showPhase(UI,tint,label)
    -- Inject a stopped phase and redraw through the existing Stop path.
    local state=UI.state
    state.boostTicks=tint==4 and 20 or 0
    state.drifting=tint>=1 and tint<=3
    state.driftTier=state.drifting and tint-1 or 0
    state.driftTicks=({[0]=0,10,30,60,0})[tint]
    state.driftGraceTicks=0
    UI.Stop(label)
    assert(expectedTint(UI.state)==tint,"phase fixture maps to tint "..tint)
end
local function sameCounts(env,counts,label)
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,label..": "..key)
    end
end
local spriteSummary
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local P=env.namespace.Presentation
    local sprite=P.KART_SPRITES[P.DEFAULT_KART]
    assert(P.DEFAULT_KART=="goblin_mortar_trike" and UI.kartSprite==sprite and sprite.path==KART_PATH and
           sprite.frames==64 and sprite.columns==8,
        "the Goblin Mortar Trike directional sheet is the active default kart visual")
    assert(UI.kart.texturePath==KART_PATH and UI.kart.textureWrites==1 and loads(env,KART_PATH)==1,
        "creation loads the kart sheet once from its declared addon path")
    assert(rawget(UI.kart,"color")==nil and sameRGB(UI.kart.vertexColor,NEUTRAL),
        "the loaded sprite starts untinted and is never filled with a solid color")
    assert(UI.kart.layer=="OVERLAY" and UI.kart.parent==UI.canvas,
        "the sprite stays on the canvas above background, road and marker layers")
    assert(UI.kart.width==41 and UI.kart.height==41,"Test Oval draws one 41-unit frame at scale 1")
    local spawn=UI.state
    assert(UI.kart.point[1]=="CENTER" and UI.kart.point[2]==UI.canvas and
           UI.kart.point[3]=="BOTTOMLEFT" and UI.kart.point[4]==spawn.x+3 and
           UI.kart.point[5]==spawn.y and kartFaces(env,UI,spawn.heading) and
           UI.kart.rotation==0,
        "the frame for the spawn heading sits at its pivot offset from the kart center, unrotated")
    -- Every heading shows its nearest frame; the crop is only rewritten when
    -- the frame changes, and the image is never rotated.
    local step=2*math.pi/64
    for _,heading in ipairs({0,0.2*step,0.6*step,math.pi/2,math.pi,-math.pi/2,3*math.pi,-0.51*step}) do
        UI.state.heading=heading; UI.previousState=UI.state
        local calls=UI.kart.texCoordWrites
        local frameBefore=UI.kartFrame
        UI.Stop("heading fixture")
        assert(kartFaces(env,UI,heading),"heading "..heading.." shows its nearest frame")
        assert(UI.kart.texCoordWrites==calls+(UI.kartFrame==frameBefore and 0 or 1),
            "the frame crop is written only when the frame changes")
    end
    assert(UI.kartFrame==63 and UI.kart.rotation==0,"slightly clockwise of east is the last frame")
    UI.state.heading=spawn.heading; UI.previousState=UI.state; UI.Stop("heading fixture done")
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    UI.Toggle()
    local writes=UI.kart.vertexColorWrites
    for _,tint in ipairs({1,2,3,4,0,4,1,0}) do
        showPhase(UI,tint,"sprite phase fixture")
        assert(sameRGB(UI.kart.vertexColor,NEUTRAL) and UI.kart.vertexColorWrites==writes,
            "phase "..tint.." leaves the loaded art untinted")
        assert(rawget(UI.kart,"color")==nil and UI.kart.texturePath==KART_PATH and
               UI.kart.textureWrites==1,
            "phase "..tint.." neither reloads nor replaces the sprite image")
    end
    assert(UI.SelectTrack("mirage_raceway"))
    assert(math.abs(UI.kart.width-61.5)<1e-9 and math.abs(UI.kart.height-61.5)<1e-9,
        "Mirage scales the whole frame quad uniformly")
    UI.Start(); UI.OnUpdate(1/60); UI.Stop("sprite reuse fixture")
    assert(UI.SelectTrack("test_oval") and UI.kart.width==41 and UI.kart.height==41,
        "returning to Test Oval restores the unscaled quad")
    UI.Start(); UI.Stop("sprite reuse fixture")
    assert(loads(env,KART_PATH)==1 and UI.kart.textureWrites==1 and rawget(UI.kart,"color")==nil,
        "starts and map switches reuse the loaded sprite; no per-run or per-frame texture load")
    assert(UI.objects.frames==UI_FRAMES and UI.objects.textures==UI_TEXTURES and UI.objects.fontStrings==UI_FONTS,
        "the sprite reuses the existing kart texture without new UI objects")
    sameCounts(env,counts,"sprite phases and switches allocate no UI objects")
end)

-- A single-image sprite keeps the rotated path: one north-facing image
-- centered on the kart and turned by heading - pi/2.
withMock(nil,false,function(env,UI)
    local P=env.namespace.Presentation
    P.DEFAULT_KART=singleImageKart(env)
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.kartSprite==P.KART_SPRITES.basic and UI.kart.texturePath==SINGLE_PATH and
           loads(env,SINGLE_PATH)==1 and loads(env,KART_PATH)==0 and UI.kartFrame==nil,
        "a single-image default loads only its own file")
    assert(UI.kart.width==20 and UI.kart.height==40 and UI.kart.point[4]==UI.state.x and
           UI.kart.point[5]==UI.state.y and UI.kart.rotation==UI.state.heading-math.pi/2 and
           UI.kart.texCoords[1]==0 and UI.kart.texCoords[2]==1 and
           UI.kart.texCoords[3]==0 and UI.kart.texCoords[4]==1,
        "the single image is centered on the kart and rotated, never cropped")
    UI.Toggle()
    assert(UI.SelectTrack("mirage_raceway") and math.abs(UI.kart.width-30)<1e-9 and
           math.abs(UI.kart.height-60)<1e-9,"Mirage scales the single-image quad uniformly")
end)

-- Each refused sprite path keeps the primitive, its 17x31 footprint and the
-- original drift/boost colors, with no load retry per frame, run or map.
for _,mode in ipairs({"false","nil","throws","missing","tint missing","tint throws","uv missing","uv throws",
                      "rotation missing","rotation throws"}) do
    withMock(nil,false,function(env,UI)
        if mode~="false" and mode~="nil" and mode~="throws" then
            env.onCreateTexture=function(item,parent,layer)
                if parent~=UI.canvas or layer~="OVERLAY" then return end
                if mode=="missing" then item.SetTexture=false
                elseif mode=="tint missing" then item.SetVertexColor=false
                elseif mode=="tint throws" then
                    item.SetVertexColor=function() error("mock tint API refuses") end
                elseif mode=="uv missing" then item.SetTexCoord=false
                elseif mode=="rotation missing" then item.SetRotation=false
                elseif mode=="rotation throws" then item.SetRotation=function() error("mock rotation API refuses") end
                else item.SetTexCoord=function() error("mock crop API refuses") end end
            end
        else env.textureModes={[KART_PATH]=mode} end
        env.fire("ADDON_LOADED","AzerothKart")
        local attempts=(mode=="missing" or mode=="tint missing" or mode=="uv missing" or mode=="rotation missing") and 0 or 1
        assert(UI.kartSprite==nil and loads(env,KART_PATH)==attempts,
            "refused sprite selects the primitive after one guarded attempt: "..mode)
        assert(UI.kart.width==17 and UI.kart.height==31,"primitive keeps its 17x31 body: "..mode)
        assert(sameRGB(UI.kart.color,primitiveColors[0]) and
               (rawget(UI.kart,"vertexColor")==nil or sameRGB(UI.kart.vertexColor,NEUTRAL)),
            "primitive starts orange with neutral vertex colour: "..mode)
        UI.Toggle()
        for _,tint in ipairs({1,2,3,4,0}) do
            showPhase(UI,tint,"primitive tint fixture")
            assert(sameRGB(UI.kart.color,primitiveColors[tint]),
                "primitive keeps phase color "..tint..": "..mode)
        end
        assert(UI.SelectTrack("mirage_raceway") and math.abs(UI.kart.width-25.5)<1e-9 and
               math.abs(UI.kart.height-46.5)<1e-9 and UI.mirageBackground:IsShown(),
            "Mirage stays playable with the scaled primitive kart: "..mode)
        UI.Start()
        for _=1,3 do UI.OnUpdate(1/60) end
        assert(UI.active and UI.state.tick==3 and UI.race.status=="countdown",
            "the fallback kart drives the normal fixed-step session: "..mode)
        UI.Stop("fallback fixture done")
        assert(loads(env,KART_PATH)==attempts and
               (rawget(UI.kart,"vertexColor")==nil or sameRGB(UI.kart.vertexColor,NEUTRAL)),
            "no sprite retry per frame, run or map: "..mode)
        assert(UI.objects.frames==UI_FRAMES and UI.objects.textures==UI_TEXTURES and UI.objects.fontStrings==UI_FONTS,
            "fallback keeps the explicit UI object budget: "..mode)
    end)
end

-- Drift/boost effects: pooled textures on the canvas, hidden while idle, shown
-- for a real Mirage drift and boost (sparks in every tier colour, flames only
-- while boosting, on either side of the kart), always whole inside the canvas,
-- never reloaded or reallocated, and cleared by a map change.
local effectsSummary
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local E=env.namespace.Presentation.EFFECTS
    local pieces=effectPieces(UI)
    assert(UI.fx and #pieces==EFFECT_TEXTURES,"effect pools are created and loaded with the window")
    for _,piece in ipairs(pieces) do
        assert(piece.parent==UI.canvas and not piece:IsShown(),"effects start hidden on the canvas")
    end
    for _,piece in ipairs(UI.fxSmoke) do
        assert(piece.layer=="ARTWORK" and piece.sublevel==6 and piece.texturePath==PARTICLES_PATH,
            "smoke sits above the track markers, below the kart")
    end
    for _,piece in ipairs(UI.fxSparks) do
        assert(piece.layer=="OVERLAY" and piece.sublevel==-2 and piece.texturePath==PARTICLES_PATH,
            "sparks sit just below the kart")
    end
    for index,piece in ipairs(UI.fxFlames) do
        assert(piece.layer=="OVERLAY" and piece.sublevel==(index%2==1 and 2 or 3) and piece.texturePath==FLAME_PATH,
            "each flame's inner layer sits above its outer layer")
    end
    UI.Toggle()
    assert(UI.SelectTrack("mirage_raceway"))
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local loadsBefore=env.textureCalls
    UI.Start()
    env.key(UI,"OnKeyDown","W")
    local seen,colors,front,behind,shownMost={},{},false,false,0
    local script={{340,"OnKeyDown","A"},{340,"OnKeyDown","SPACE"},{415,"OnKeyUp","SPACE"},{450,"OnKeyUp","A"},
        {548,"OnKeyDown","D"},{548,"OnKeyDown","SPACE"},{622,"OnKeyUp","SPACE"},{650,"OnKeyUp","D"}}
    local done={}
    for _=1,760 do
        for index,step in ipairs(script) do
            if UI.state.tick>=step[1] and not done[index] then done[index]=true; env.key(UI,step[2],step[3]) end
        end
        UI.OnUpdate(1/60)
        local shown=0
        for _,piece in ipairs(pieces) do
            if piece:IsShown() then
                shown=shown+1
                local x,y,half=piece.point[4],piece.point[5],piece.width/2
                assert(piece.point[1]=="CENTER" and piece.point[2]==UI.canvas and piece.width==piece.height and
                       x-half>=0 and y-half>=0 and x+half<=800 and y+half<=480,
                    "a shown effect quad lies whole inside the canvas")
            end
        end
        shownMost=math.max(shownMost,shown)
        for _,piece in ipairs(UI.fxSmoke) do if piece:IsShown() then seen.smoke=true end end
        for _,piece in ipairs(UI.fxSparks) do
            if piece:IsShown() then
                seen.spark=true
                local c=piece.vertexColor
                colors[c[1]..","..c[2]..","..c[3]]=true
            end
        end
        for _,piece in ipairs(UI.fxFlames) do
            if piece:IsShown() then
                assert(UI.state.boostTicks>0,"flames burn only while boosting")
                seen.flame=true
                if piece.sublevel>=2 then front=true else behind=true end
            end
        end
    end
    assert(seen.smoke and seen.spark and seen.flame,"a Mirage drift and boost shows dust, sparks and flames")
    for tier=0,2 do
        local c=E.sparkColors[tier]
        assert(colors[c[1]..","..c[2]..","..c[3]],"drift tier "..tier.." sparks use the meter's colour")
    end
    assert(front and behind,"flames move between the kart's near and far side as it turns")
    assert(env.textureCalls==loadsBefore,"effects never reload a texture during play")
    sameCounts(env,counts,"effects allocate no UI objects during play")
    UI.Stop("effects fixture")
    assert(UI.SelectTrack("test_oval"))
    for _,piece in ipairs(pieces) do assert(not piece:IsShown(),"a map change clears every effect") end
    effectsSummary=("mock effects: %d pooled textures, at most %d shown; dust, three spark tiers and "..
        "boost flames on both sides of the kart during a Mirage drive"):format(#pieces,shownMost)
end)

-- Kart picker: while stopped, the Kart button cycles KART_ORDER. Each choice
-- loads that art with the guarded checks, resizes the quad, moves the effect
-- anchors and relabels the button, without touching the run, track or state.
-- It is disabled and refused during a run, and a refused load keeps the kart.
local kartSummary
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local P=env.namespace.Presentation
    UI.Toggle()
    assert(UI.kartId=="goblin_mortar_trike" and UI.kartButton:GetText()=="Kart: Goblin Mortar Trike" and
           UI.kartButton:IsEnabled(),"the default kart is named on an enabled button")
    assert(P.nextKart("goblin_mortar_trike")=="steam_tank" and P.nextKart("goblin_drag_car")=="goblin_mortar_trike"
           and P.nextKart("unknown")==P.KART_ORDER[1],"the cycle wraps and starts over for unknown ids")
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    local state,track,loadsBefore=UI.state,UI.trackId,env.textureCalls
    local seen,views=0,{}
    for _=1,#P.KART_ORDER do
        UI.kartButton.scripts.OnClick(UI.kartButton)
        local id=UI.kartId
        local sprite=P.KART_SPRITES[id]
        seen=seen+1
        assert(UI.kartSprite==sprite and UI.kart.texturePath==sprite.path and
               UI.kartButton:GetText()=="Kart: "..sprite.name,id..": the button loads, shows and names the kart")
        assert(UI.kart.width==sprite.quadWidth*UI.view.scale and UI.kart.height==sprite.quadHeight*UI.view.scale,
            id..": the quad follows the kart's frame window")
        assert(UI.fxOptions.anchors==sprite.effects,id..": effects use the kart's own anchors")
        assert(UI.state==state and UI.trackId==track and UI.race==nil,id..": the kart choice leaves run and track")
        if sprite.frames then
            local frame=P.kartFrame(sprite,state.heading)
            local l,r,t,b=P.kartFrameCoords(sprite,frame)
            local uv,rotation=rawget(UI.kart,"texCoords"),rawget(UI.kart,"rotation")
            assert(UI.kartFrame==frame and uv[1]==l and uv[2]==r and uv[3]==t and uv[4]==b and
                   (rotation==nil or rotation==0),id..": a sheet shows its nearest frame, unrotated")
        else
            local uv=rawget(UI.kart,"texCoords")
            assert(UI.kart.rotation==state.heading-math.pi/2 and uv[1]==0 and uv[2]==1 and uv[3]==0 and uv[4]==1,
                id..": a single image shows the whole texture, rotated")
        end
        views[#views+1]=id
    end
    assert(seen==#P.KART_ORDER and UI.kartId=="goblin_mortar_trike","the cycle returns to the first kart")
    assert(env.textureCalls==loadsBefore+#P.KART_ORDER,"one guarded load per choice, none per frame")
    sameCounts(env,counts,"choosing karts allocates no UI objects")
    -- A refused load keeps the current kart and its art.
    env.textureModes={[P.KART_SPRITES.steam_tank.path]="false"}
    assert(not UI.SelectKart("steam_tank") and UI.kartId=="goblin_mortar_trike" and
           UI.kart.texturePath==KART_PATH,"a refused kart keeps the current one")
    env.textureModes=nil
    -- During a run the button is disabled and direct choices are refused.
    UI.Start()
    assert(not UI.kartButton:IsEnabled() and not UI.SelectKart("gyrocopter") and UI.kartId=="goblin_mortar_trike",
        "no kart change during a run")
    UI.Stop("kart fixture")
    assert(UI.kartButton:IsEnabled(),"stopping re-enables the kart button")
    -- Every kart drives a short Mirage run with effects drawn and no errors.
    assert(UI.SelectTrack("mirage_raceway"))
    for _,id in ipairs(P.KART_ORDER) do
        assert(UI.SelectKart(id))
        UI.Start()
        env.key(UI,"OnKeyDown","W")
        for _=1,200 do UI.OnUpdate(1/60) end
        assert(UI.active and UI.state.tick==200 and UI.kartId==id,id..": drives the normal session")
        UI.Stop("kart run "..id)
    end
    sameCounts(env,counts,"kart runs allocate no UI objects")
    kartSummary=("mock karts: %d karts cycle while stopped (%s); one guarded load per choice; refused while "..
        "driving or when a load fails"):format(#P.KART_ORDER,table.concat(views,", "))
end)

-- A late load failure can already have changed the image, UVs or orientation.
-- Restore all of them along with the previous frame/metadata, in both sheet and
-- single-image directions. A failed rollback must leave a consistent primitive.
for _,fixture in ipairs({
    {"basic","steam_tank","SetVertexColor"},
    {"basic","steam_tank","SetRotation"},
    {"steam_tank","basic","SetTexCoord"},
    {"steam_tank","basic","SetVertexColor"},
}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        singleImageKart(env)
        UI.Toggle()
        assert(UI.SelectKart(fixture[1]))
        UI.Start(); UI.OnUpdate(1/60); UI.Stop("kart rollback fixture")
        UI.state.heading=0.9; UI.previousState=UI.state; UI.Stop("kart rollback pose")
        local sprite,id,frame=UI.kartSprite,UI.kartId,UI.kartFrame
        local state,race,result,track,laps=UI.state,UI.race,UI.result,UI.trackId,UI.laps
        local tick,x,y,heading=state.tick,state.x,state.y,state.heading
        local previousUV={(table.unpack or unpack)(UI.kart.texCoords)} -- Lua 5.1 and 5.4
        local previousRotation,width,height=UI.kart.rotation,UI.kart.width,UI.kart.height
        local counts={}
        for key,value in pairs(env.counts) do counts[key]=value end
        local setter=UI.kart[fixture[3]]
        local failures=0
        UI.kart[fixture[3]]=function(self,...)
            setter(self,...)
            if failures==0 then failures=1; error("mock late kart setter refusal") end
        end
        assert(not UI.SelectKart(fixture[2]),"late "..fixture[3].." failure refuses the choice")
        UI.kart[fixture[3]]=setter
        assert(UI.kartSprite==sprite and UI.kartId==id and UI.kartFrame==frame and
               UI.kart.texturePath==sprite.path and UI.kart.rotation==previousRotation and
               UI.kart.width==width and UI.kart.height==height,
            "rollback restores the previous image, orientation, frame and dimensions")
        for index,value in ipairs(previousUV) do
            assert(UI.kart.texCoords[index]==value,"rollback restores every UV coordinate")
        end
        assert(sameRGB(UI.kart.vertexColor,NEUTRAL) and UI.fxOptions.anchors==sprite.effects and
               UI.kartButton:GetText()=="Kart: "..sprite.name,
            "rollback restores neutral tint, effect anchors and label")
        assert(UI.state==state and UI.race==race and UI.result==result and UI.trackId==track and UI.laps==laps and
               state.tick==tick and state.x==x and state.y==y and state.heading==heading,
            "failed cosmetic switching preserves the stopped run, result, track and physics")
        sameCounts(env,counts,"rollback allocates no UI objects")
    end)
end

for _,method in ipairs({"SetTexCoord","SetRotation","SetVertexColor"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle()
        assert(UI.SelectKart(singleImageKart(env)))
        UI.Start(); UI.OnUpdate(1/60); UI.Stop("kart fallback fixture")
        local state,race,result,track,laps=UI.state,UI.race,UI.result,UI.trackId,UI.laps
        local setter=UI.kart[method]
        UI.kart[method]=function() error("mock persistent kart setter refusal") end
        assert(not UI.SelectKart("steam_tank"),"a failed rollback refuses selection: "..method)
        assert(UI.kartSprite==nil and UI.kartId==nil and UI.kartFrame==nil and
               UI.kart.width==17 and UI.kart.height==31 and sameRGB(UI.kart.color,primitiveColors[0]) and
               UI.kartButton:GetText()=="Kart: Basic" and
               UI.fxOptions.anchors==env.namespace.Presentation.DEFAULT_EFFECT_ANCHORS,
            "failed rollback clears sprite identity and uses the primitive/default effects: "..method)
        for _,piece in ipairs(effectPieces(UI)) do assert(not piece:IsShown(),"fallback clears pooled effects") end
        assert(UI.state==state and UI.race==race and UI.result==result and UI.trackId==track and UI.laps==laps,
            "failed rollback preserves authoritative run state: "..method)
        UI.Stop("primitive renders despite refused sprite setter")
        UI.kart[method]=setter
        assert(UI.SelectKart("steam_tank") and UI.kartRotationReady and
               kartFaces(env,UI,state.heading),"later deliberate selection recovers after API restoration")
    end)
end

-- In a party room the room is asked first (its record is the kart the race
-- uses and the others see): a kart it refuses is never shown as chosen, and
-- a kart whose picture then fails goes back to the room as the one still shown.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    local P=env.namespace.Presentation
    assert(UI.SelectKart("steam_tank"))
    local asked,refuse={},false
    -- (This file's client loads no GroupRace: a stand-in with the one call used.)
    assert(env.namespace.GroupRace==nil)
    env.namespace.GroupRace={SetKart=function(id)
        asked[#asked+1]=tostring(id)
        if refuse then return false,"phase" end
        return true
    end}
    UI.groupMode=true
    assert(UI.SelectKart("gyrocopter") and UI.kartId=="gyrocopter" and #asked==1 and asked[1]=="gyrocopter",
        "the room takes the kart, then the window shows it")
    assert(UI.SelectKart("gyrocopter") and #asked==1,"the kart already chosen asks nothing")
    refuse=true
    local chosen,why=UI.SelectKart("steam_tank")
    assert(chosen==false and why=="room" and UI.kartId=="gyrocopter" and UI.kartSprite==P.KART_SPRITES.gyrocopter
        and #asked==2,"a kart the room refuses is not shown as chosen")
    refuse=false
    local setter=UI.kart.SetTexCoord
    local failures=0
    UI.kart.SetTexCoord=function(self,...)
        setter(self,...)
        if failures==0 then failures=1; error("mock late kart setter refusal") end
    end
    chosen,why=UI.SelectKart("steam_tank")
    UI.kart.SetTexCoord=setter
    assert(not chosen and UI.kartId=="gyrocopter" and UI.kartSprite==P.KART_SPRITES.gyrocopter and #asked==4
        and asked[3]=="steam_tank" and asked[4]=="gyrocopter","a failed picture puts the room back on the kart shown")
    -- Ready in the room: refused for the room's reason before anything is asked.
    UI.liveArmed=true
    chosen,why=UI.SelectKart("steam_tank")
    assert(chosen==false and why=="room" and #asked==4 and UI.kartId=="gyrocopter","a ready racer's kart is fixed")
    UI.liveArmed=false
    chosen,why=UI.SelectKart("no_such_kart")
    assert(chosen==false and why==nil and #asked==4,"an unknown kart is no room matter")
    UI.groupMode=false
    assert(UI.SelectKart("steam_tank") and UI.kartId=="steam_tank" and #asked==4,"outside a room nothing is asked")
    -- A room mode without the module (it could not load) changes nothing either.
    UI.groupMode,env.namespace.GroupRace=true,nil
    assert(UI.SelectKart("gyrocopter") and UI.kartId=="gyrocopter")
    UI.groupMode=false
end)

-- The player's optional outline (Settings: "Outline my kart"): off and never
-- loaded by default; switched on, the current kart's outline sheet loads once
-- and follows the kart's frame, quad and position through a drive; a new kart
-- loads its own; a refused load hides the line without retries; a single
-- image or the primitive shows none. It never touches the simulation.
local outlineSummary
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local P=env.namespace.Presentation
    local trike=P.KART_SPRITES.goblin_mortar_trike
    assert(not UI.kartOutline:IsShown() and loads(env,trike.outline)==0,"the outline is off and unloaded by default")
    UI.Toggle()
    local state=UI.state
    UI.SetKartOutline(true)
    local line=UI.kartOutline
    local function follows(label)
        local sprite=UI.kartSprite
        local l,r,t,b=P.kartFrameCoords(sprite,UI.kartFrame)
        local uv,kp,lp=line.texCoords,UI.kart.point,line.point
        assert(line:IsShown() and line.texturePath==sprite.outline and uv[1]==l and uv[2]==r and uv[3]==t and
               uv[4]==b and line.width==UI.kart.width and line.height==UI.kart.height and
               lp[1]=="CENTER" and lp[4]==kp[4] and lp[5]==kp[5],label..": the line has the kart's frame and place")
    end
    follows("switched on")
    local color=P.KART_OUTLINE.color
    assert(loads(env,trike.outline)==1 and line.vertexColor[1]==color[1] and line.vertexColor[2]==color[2] and
           line.vertexColor[3]==color[3] and sameRGB(UI.kart.vertexColor,NEUTRAL) and UI.state==state,
        "one load, tinted line, untinted kart, unchanged state")
    UI.Start()
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","A")
    for _=1,240 do UI.OnUpdate(1/60) end
    follows("driving")
    assert(loads(env,trike.outline)==1,"driving never reloads the outline")
    UI.Stop("outline fixture")
    assert(UI.SelectKart("steam_tank") and loads(env,P.KART_SPRITES.steam_tank.outline)==1 and
           loads(env,trike.outline)==1,"a new kart loads its own outline once")
    follows("new kart")
    env.textureModes={[P.KART_SPRITES.gyrocopter.outline]="false"}
    assert(UI.SelectKart("gyrocopter") and UI.kartId=="gyrocopter" and not line:IsShown(),
        "a refused outline hides the line and keeps the kart")
    for _=1,3 do UI.OnUpdate(1/60) end
    assert(loads(env,P.KART_SPRITES.gyrocopter.outline)==1,"a refused outline is not retried")
    env.textureModes=nil
    assert(UI.SelectKart(singleImageKart(env)) and not line:IsShown(),"a single image has no outline")
    UI.SetKartOutline(false)
    assert(UI.SelectKart("steam_tank") and not line:IsShown() and loads(env,P.KART_SPRITES.steam_tank.outline)==1,
        "switched off, the line hides and nothing loads")
    outlineSummary="mock kart outline: off and unloaded by default; one load per kart while on; follows the "..
        "kart's frame, quad and pose through a drive; a refused load hidden, not retried"
end)
print(outlineSummary)

-- A refused effect atlas leaves every effect hidden and the drive unchanged.
withMock(nil,false,function(env,UI)
    env.textureModes={[FLAME_PATH]="throws"}
    env.fire("ADDON_LOADED","AzerothKart")
    assert(UI.fx==nil and UI.kartSprite and UI.objects.textures==UI_TEXTURES,
        "a refused effect atlas disables effects, keeps the kart sheet and the texture budget")
    UI.Toggle()
    UI.Start()
    for _=1,3 do UI.OnUpdate(1/60) end
    assert(UI.active and UI.state.tick==3,"the drive runs without effects")
    for _,piece in ipairs(effectPieces(UI)) do assert(not piece:IsShown(),"refused effects stay hidden") end
    UI.Stop("refused effects fixture")
end)

-- The visual path cannot alter simulation: an identical scripted Mirage drive
-- with irregular frame times yields identical state in sprite and primitive
-- mode, while every rendered frame shows the tint for the actual state.
local function scriptedDrive(mode,effectsOff)
    local trace,seen={}, {}
    withMock(nil,false,function(env,UI)
        env.textureModes={}
        if mode then env.textureModes[KART_PATH]=mode end
        if effectsOff then env.textureModes[PARTICLES_PATH]="false" end
        env.fire("ADDON_LOADED","AzerothKart")
        assert((UI.kartSprite~=nil)==(mode==nil),"fixture selects the intended kart visual")
        assert((UI.fx~=nil)==(not effectsOff),"fixture selects the intended effects state")
        UI.Toggle()
        assert(UI.SelectTrack("mirage_raceway"))
        UI.Start()
        env.key(UI,"OnKeyDown","W")
        local frames={1/60,1/30,1/144,0.05,1/90}
        local drifting,released,straight=false,false,false
        for frame=1,900 do
            local tick=UI.state.tick
            if tick>=340 and not drifting then
                drifting=true; env.key(UI,"OnKeyDown","A"); env.key(UI,"OnKeyDown","SPACE")
            elseif tick>=415 and not released then
                released=true; env.key(UI,"OnKeyUp","SPACE")
            elseif tick>=450 and not straight then
                straight=true; env.key(UI,"OnKeyUp","A")
            end
            UI.OnUpdate(frames[frame%#frames+1])
            assert(UI.active,"scripted drive keeps capture")
            local snapshot={status=UI.race.status,totalTicks=UI.race.totalTicks,
                nextGate=UI.checkpoints.nextGate,completedLaps=UI.laps.completedLaps}
            for field,value in pairs(UI.state) do snapshot[field]=value end
            trace[frame]=snapshot
            local tint=expectedTint(UI.state)
            seen[tint]=true
            if mode==nil then
                assert(sameRGB(UI.kart.vertexColor,NEUTRAL) and
                       rawget(UI.kart,"color")==nil and UI.kart.textureWrites==1,
                    "sprite frame "..frame.." stays untinted in phase "..tint.." without replacing its image")
            else
                assert(sameRGB(UI.kart.color,primitiveColors[tint]),
                    "primitive frame "..frame.." shows color "..tint)
            end
        end
        UI.Stop("scripted drive done")
    end)
    return trace,seen
end
local spriteTrace,spriteSeen=scriptedDrive(nil)
local primitiveTrace=scriptedDrive("false")
local quietTrace=scriptedDrive(nil,true)
assert(#spriteTrace==900 and #primitiveTrace==900 and #quietTrace==900,"all scripted drives complete")
for frame,snapshot in ipairs(spriteTrace) do
    for field,value in pairs(snapshot) do
        assert(primitiveTrace[frame][field]==value,
            ("kart visual changed simulation field %s at frame %d"):format(field,frame))
        assert(quietTrace[frame][field]==value,
            ("drift/boost effects changed simulation field %s at frame %d"):format(field,frame))
    end
end
local last=spriteTrace[#spriteTrace]
assert(spriteSeen[0] and spriteSeen[1] and spriteSeen[2] and spriteSeen[3],
    "the scripted drive exercises charge and both ready tiers on Mirage")
spriteSummary=("mock kart sheet: 1 creation load, nearest-heading frames unrotated, untinted in every phase, "..
    "10 refused-load fallbacks; single-image rotation path kept; "..
    "900-frame Mirage drive identical in sprite/primitive and effects on/off modes through tick %d "..
    "(phases seen:%s%s%s%s%s)")
    :format(last.tick,spriteSeen[0] and " 0" or "",spriteSeen[1] and " 1" or "",
        spriteSeen[2] and " 2" or "",spriteSeen[3] and " 3" or "",spriteSeen[4] and " 4/boost" or "")
originalPrint(spriteSummary)
originalPrint(effectsSummary)
originalPrint(kartSummary)

originalPrint(summary.." (mock regression only; live-client probes pending)")


-- Canvas uses one deliberate Ready arm and copied LiveRace views. The backend
-- owns all fixed ticks; native transport/GO exchange is tested separately.
local function liveFixture(env,UI,trackId)
    local AK=env.namespace
    local clock=1000
    local token,closed,phase,grid=nil,false,"lobby",nil
    local calls={ready=0,advance=0,stop=0}
    local transport={}
    local session="AKTUI1"
    local function liveView()
        local view=token and AK.LiveRace.view(token) or nil
        if view then
            view.localKartId=grid and grid.localKartId or "basic"
            view.peerKartId=grid and grid.peerKartId or "basic"
        end
        return view
    end
    function transport.GetView()
        return {session=session,phase=phase,liveMode=true,transportBusy=not closed,
            canSetReady=phase=="lobby",offer={trackId=trackId or "test_oval"},
            peer="Amber Stone",grid=grid,live=liveView()}
    end
    function transport.Ready(ready) calls.ready=calls.ready+1; calls.readyValue=ready; return true end
    function transport.PrepareStart() calls.prepared=true; return true end
    function transport.HostLive(...) calls.host={...}; return true end
    function transport.ListenLive(...) calls.listen={...}; return true end
    function transport.Join() return true end
    function transport.Leave() calls.left=true; transport.Stop("stopped"); return true end
    function transport.Stop(reason)
        calls.stop=calls.stop+1; closed,phase=true,"closed"
        if token then AK.LiveRace.stop(token,clock,reason) end
        return true
    end
    function transport.AdvanceLive(input)
        calls.advance=calls.advance+1
        AK.LiveRace.advance(token,clock,input)
        return liveView()
    end
    AK.SessionTransport=transport
    if AK.Menu then
        AK.Menu.SetSessionBridge({view=function() return transport.GetView() end,
            action=function(name,...) return UI.MultiplayerAction(name,...) end})
    end
    local function launch()
        local track=UI.track
        local vehicle=AK.Physics.new(track)
        if grid then
            vehicle.x,vehicle.y,vehicle.heading=grid.localPose.x,grid.localPose.y,grid.localPose.heading
            grid.staged=false
        end
        token=assert(AK.LiveRace.new({session=session,role="host",seed=0,trackId=track.id,
            trackVersion=track.version,physicsVersion=AK.Physics.VERSION,localEpochMS=clock,
            hostEpochMS=clock,uncertaintyMS=352,peerAcknowledged=true,track=track,
            vehicle=vehicle,race=AK.Race.newRunning(track,AK.Checkpoints,AK.Laps,0),
            fixedDt=AK.Physics.FIXED_DT},"Amber Stone",clock,AK))
        phase="racing"
        return token
    end
    local function stage(cue,peerKartId)
        if not grid then
            local here,there=assert(AK.RaceGrid.pose(UI.track,"host"))
            grid={ready=true,staged=true,localPose=here,peerPose=there,
                localKartId=UI.kartId or "basic",peerKartId=peerKartId or "steam_tank"}
        end
        phase,grid.cue="coordinating",cue or "GET READY"
        return grid
    end
    return calls,transport,launch,function(ms) clock=clock+ms end,stage
end

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    local calls,transport,launch,advance=liveFixture(env,UI)
    local objects={}; for key,value in pairs(env.counts) do objects[key]=value end
    local initial=UI.state
    UI.OnUpdate(1)
    assert(not UI.active and UI.state==initial and calls.advance==0,"navigation never adopts live state")
    assert(UI.MultiplayerAction("ready",true) and UI.liveArmed and not UI.active,
        "deliberate Ready arms without capture or solo countdown")
    assert(not UI.SelectTrack("mirage_raceway") and not UI.SelectKart("steam_tank"),
        "armed compatibility choices cannot change under the start clock")
    assert(UI.MultiplayerAction("start") and calls.prepared,"Start uses coordinated backend action")
    local token=launch()
    UI.OnUpdate(0.016)
    assert(UI.active and UI.liveActive and UI.multiplayer and not UI.liveArmed
        and UI.race.status=="running" and UI.race.countdownTicks==0 and UI.state.tick==0,
        "GO adopts tick-zero running bundle without solo countdown")
    assert(UI.window.keyboard and UI.window.propagate==false and calls.advance==0,
        "adoption captures once; authoritative simulation starts on next update")
    env.key(UI,"OnKeyDown","W")
    env.key(UI,"OnKeyDown","F")
    for _=1,12 do advance(17); UI.OnUpdate(0.017) end
    assert(UI.active and UI.state.tick==12 and calls.advance==12 and UI.state.speed>0,
        "one backend advance per update; no second solo Physics/Loop path")
    local authoritative=env.namespace.LiveRace.view(token)
    UI.state.x=1
    assert(env.namespace.LiveRace.view(token).vehicle.x==authoritative.vehicle.x,
        "renderer consumes copies and cannot edit authoritative physics")
    advance(17); UI.OnUpdate(0.017)
    assert(UI.state.x~=1,"next authoritative view replaces changed presentation copy")
    local LP=env.namespace.LiveProtocol
    local payload=assert(LP.encode({kind="STATE",session="AKTUI1",sequence=1,tick=1,x=400,y=100,
        headingQ=0,speedQ=0,driftTier=0,boosting=false,completedLaps=0,passed=0,status="running",sampleMS=0}))
    assert(env.namespace.LiveRace.receive(token,1221,LP.PREFIX,payload,"WHISPER","Amber Stone"))
    advance(17); UI.OnUpdate(0.017)
    assert(UI.opponent:IsShown() and UI.opponentLabel:IsShown()
        and UI.opponentLabel.text:find("observed kart",1,true),"pooled opponent shows unverified observation")
    assert(UI.opponentTag:IsShown() and UI.opponentTag.text=="Amber Stone" and UI.opponentTag.point[3]=="BOTTOMLEFT"
        and UI.opponentTag.point[4]==UI.opponent.point[4] and UI.opponentTag.point[5]>UI.opponent.point[5],
        "the friend's name tag rides over their kart")
    assert(UI.opponentTag.alpha==1,"a live signal shows the name tag in full")
    local remote=UI.liveView.remote
    remote.x=-500
    UI.OnUpdate(0)
    assert(UI.liveView.remote.x==400,"render cannot change backend remote observation")
    local counts={}; for key,value in pairs(env.counts) do counts[key]=value end
    env.key(UI,"OnKeyDown","ESCAPE")
    local state,clock,race=UI.state,UI.clock,UI.race
    assert(not UI.active and not UI.liveActive and not UI.window.keyboard and next(UI.keys)==nil
        and calls.stop==1 and UI.race.status=="stopped" and UI.result.resultVerified==false,
        "explicit Escape stops native live owner and freezes actual partial result")
    UI.OnUpdate(2)
    assert(UI.state==state and UI.clock==clock and UI.race==race,"idle polling cannot advance stopped state")
    assert(UI.summaryHint.text:find("Unverified",1,true),"live results label observations as unverified")
    for key,value in pairs(objects) do assert(env.counts[key]==value,"live loop allocated objects: "..key) end
    for key,value in pairs(counts) do assert(env.counts[key]==value,"stop allocated objects: "..key) end
end)

-- Readiness and late GO fail closed without capturing or creating solo state.
for _,mode in ipairs({"combat","focus","window","api","gamefocus","track"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport,launch=liveFixture(env,UI,mode=="track" and "stormwind_circuit" or nil)
        if mode=="combat" then env.combat=true
        elseif mode=="focus" then env.focus={}
        elseif mode=="window" then UI.window:Hide()
        elseif mode=="api" then GetCurrentKeyBoardFocus=nil
        elseif mode=="gamefocus" then env.focused=false end
        assert(not UI.MultiplayerAction("ready",true) and calls.ready==0 and not UI.liveArmed
            and not UI.active,"Ready refuses unsafe or unsupported selection: "..mode)
    end)
end
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch=liveFixture(env,UI,"mirage_raceway")
    assert(UI.MultiplayerAction("ready",true) and UI.trackId=="mirage_raceway",
        "guest Ready transaction loads exactly the offered supported course")
    launch(); env.focused=false; UI.OnUpdate(0.016)
    assert(not UI.active and not UI.liveArmed and calls.stop==1 and not UI.window.keyboard,
        "focus loss between Ready and GO prevents capture")
end)
for _,exit in ipairs({"combat","focus","chat","close","world"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport,launch,advance=liveFixture(env,UI)
        assert(UI.MultiplayerAction("ready",true)); launch(); UI.OnUpdate(0)
        advance(17); UI.OnUpdate(0.017)
        if exit=="combat" then env.combat=true; UI.HandleEvent("PLAYER_REGEN_DISABLED")
        elseif exit=="focus" then env.focused=false; UI.OnUpdate(0.017)
        elseif exit=="chat" then env.key(UI,"OnKeyDown","ENTER")
        elseif exit=="close" then UI.window:Hide()
        else UI.HandleEvent("PLAYER_LEAVING_WORLD") end
        assert(not UI.active and calls.stop>=1 and not UI.window.keyboard and next(UI.keys)==nil,
            "live lifecycle releases native owner and capture: "..exit)
        assert(env.combatPropagationCalls==0,"combat exit never calls propagation setter")
        assert(UI.race.totalTicks==1,"exit retains exact partial ticks")
    end)
end

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch=liveFixture(env,UI)
    assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
    local frozen=env.namespace.LiveRace.view(token)
    frozen.phase="finishing"
    frozen.race.status="finished"
    frozen.race.reason="local_finished"
    frozen.race.laps.completedLaps=3
    frozen.race.laps.lastLapTicks=100
    frozen.race.laps.bestLapTicks=100
    frozen.race.laps.bestLapNumber=1
    frozen.race.totalTicks=300
    transport.AdvanceLive=function() return frozen end
    local finishing,rematched=true,false
    local results={session="AKTUI1",verified=false,complete=false,rows={
        {name="You",localPlayer=true,status="finished",totalTicks=300},
        {name="Amber Stone",localPlayer=false,status="pending"}}}
    transport.GetView=function()
        return {session=rematched and "AKTUI2" or "AKTUI1",
            phase=rematched and "inviting" or (finishing and "finishing" or "postrace"),
            liveMode=true,transportBusy=true,live=not rematched and frozen or nil,
            role="host",peer="Amber Stone",results=results,canRematch=not finishing and not rematched,
            canChangeMap=not finishing and not rematched,canLeave=true,
            room=not finishing and {role="host",peer="Amber Stone",trackId="test_oval"} or nil}
    end
    UI.OnUpdate(0)
    assert(not UI.active and not UI.liveActive and UI.multiplayer and not UI.window.keyboard
        and calls.stop==0 and not UI.restartButton:IsEnabled() and not UI.startButton:IsEnabled(),
        "local finish releases capture while preserving terminal output drain")
    assert(UI.summaryHint.text:find("Unverified",1,true) and UI.result.resultVerified==false
        and UI.summaryDetail.text:find("Waiting for finish",1,true),
        "local finish shows the actual pending peer without declaring a winner")
    local race,state,clock=UI.race,UI.state,UI.clock
    UI.Start()
    assert(not UI.active and UI.race==race and UI.state==state and UI.clock==clock and calls.stop==0,
        "solo restart cannot replace a draining live run")
    assert(not UI.SelectTrack("mirage_raceway") and not UI.SelectKart("steam_tank"),
        "draining live result holds compatibility and presentation state")
    finishing=false; frozen.phase="closed"
    results.complete=true
    results.rows={{name="Amber Stone",status="finished",totalTicks=250,rank=1},
        {name="You",localPlayer=true,status="finished",totalTicks=300,rank=2}}
    UI.OnUpdate(0.1)
    assert(UI.race==race and UI.state==state and UI.clock==clock and UI.restartButton:IsEnabled(),
        "post-race room enables Play Again while preserving frozen race objects")
    assert(UI.summaryTitle.text:find("UNVERIFIED",1,true)
        and UI.summaryDetail.text:find("1. Amber Stone",1,true)
        and UI.summaryDetail.text:find("2. You",1,true) and calls.stop==0,
        "late peer finish updates observed placements without replacing the race or leaving")
    UI.Start()
    assert(not UI.active and not UI.SelectTrack("mirage_raceway") and not UI.SelectKart("steam_tank"),
        "post-race canvas actions cannot fall through into solo selection or start")
    assert(UI.MultiplayerAction("return_lobby") and UI.multiplayer and not UI.window.keyboard,
        "returning to the room does not capture controls or mutate the ended race")
    assert(UI.MultiplayerAction("leave") and not UI.multiplayer,
        "explicit Leave clears multiplayer mode even after the local finish")
    assert(UI.kartButton:IsEnabled(),"explicit Leave restores the independent kart chooser")
    assert(UI.SelectTrack("mirage_raceway") and not UI.multiplayer and not UI.liveView
        and not UI.opponent:IsShown(),"only explicit Leave permits independent solo track selection")
end)
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch,advance=liveFixture(env,UI)
    assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
    local LP=env.namespace.LiveProtocol
    local function observation(sequence,tick,x,y)
        return assert(LP.encode({kind="STATE",session="AKTUI1",sequence=sequence,tick=tick,x=x,y=y,
            headingQ=0,speedQ=0,driftTier=0,boosting=false,completedLaps=0,passed=0,status="running",sampleMS=0}))
    end
    assert(env.namespace.LiveRace.receive(token,1000,LP.PREFIX,observation(1,1,400,100),"WHISPER","Amber Stone"))
    advance(1601); UI.OnUpdate(1.601)
    assert(UI.opponent:IsShown() and UI.opponentLabel.text:find("stale",1,true),
        "stale remote observations fade and never extrapolate")
    assert(UI.opponentTag:IsShown() and UI.opponentTag.text=="Amber Stone" and UI.opponentTag.alpha==0.45,
        "a stale signal fades the name tag too")
    assert(env.namespace.LiveRace.receive(token,2601,LP.PREFIX,observation(2,2,0,0),"WHISPER","Amber Stone"))
    advance(1601); UI.OnUpdate(1.601)
    assert(not UI.opponent:IsShown(),"off-viewport rotated marker cannot draw beyond canvas")
    assert(UI.opponentLabel:IsShown() and UI.opponentLabel.text:find("off-screen",1,true)
        and UI.opponentLabel.text:find("units",1,true) and not UI.opponentLabel.text:find("behind",1,true),
        "off-screen bearing and distance do not invent a behind/ahead race position")
    local tagX,tagY=UI.opponentTag.point[4],UI.opponentTag.point[5]
    assert(UI.opponentTag:IsShown() and UI.opponentTag.text:find("Amber Stone (",1,true)
        and UI.opponentTag.text:find(" away)",1,true) and tagX>=70 and tagX<=730 and tagY>=8 and tagY<=456,
        "off screen, the name tag waits at the canvas edge toward the kart, with its distance")
    assert(UI.MultiplayerAction("leave") and not UI.active and calls.left and calls.stop==1,
        "explicit Leave releases capture then invokes paced cancellation once")
end)

for _,action in ipairs({"host","listen"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport=liveFixture(env,UI)
        assert(UI.MultiplayerAction(action,"Amber Stone","AKTUI1","test_oval"))
        local command=calls[action]
        assert(command[1]=="Amber Stone" and command[2]=="AKTUI1"
            and command[action=="host" and 4 or 3]==UI.kartId,
            "Host/Listen explicitly pass the selected local kart profile")
        assert(not UI.liveArmed and not UI.liveSession and not UI.active,
            "pre-Ready session never owns input")
        local chosen=UI.kartId
        assert(not UI.SelectKart("steam_tank") and UI.kartId==chosen,
            "kart profile cannot change programmatically after Host/Listen starts agreement")
        UI.window:Hide()
        assert(calls.left and calls.stop==1 and not UI.active,
            "hiding window cancels even pre-Ready "..action.." session")
    end)
end

-- Native shared grid is presentation-only until mapped GO. Held controls are
-- consumed there without advancing Physics, laps or the solo countdown.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch,advance,stage=liveFixture(env,UI)
    local objects={}; for key,value in pairs(env.counts) do objects[key]=value end
    assert(UI.MultiplayerAction("ready",true)); assert(UI.MultiplayerAction("start"))
    local state,race,clock=UI.state,UI.race,UI.clock
    local grid=stage()
    UI.OnUpdate(0)
    local displayState,displayLaps=UI.state,UI.laps
    assert(UI.gridStaged and UI.multiplayer and not UI.active and UI.liveArmed,
        "matching explicit Start stages the copied grid, never starts the solo loop")
    assert(displayState~=state and UI.race==nil and UI.clock==nil and UI.state.tick==0
        and UI.laps.completedLaps==0 and UI.laps.currentLapTicks==0,
        "a deliberate staged start resets only the ended tick-zero display")
    assert(UI.window.keyboard and UI.window.propagate==false and UI.opponent:IsShown(),
        "both grid karts show before GO and throttle cannot move the WoW character")
    assert(UI.countdownCue.text=="GET READY" and UI.countdownCue:IsShown(),
        "grid is visible before the timed 3-2-1")
    assert(env.namespace.Menu.screen==nil and not env.namespace.Menu.root:IsShown()
        and UI.stopButton:IsShown() and UI.stopButton:IsEnabled(),
        "grid hides lobby without Leave and keeps the explicit Stop control")
    local sprite=env.namespace.Presentation.KART_SPRITES.steam_tank
    assert(UI.opponentSprite==sprite and UI.opponent.texturePath==sprite.path
        and UI.opponent.rotation==0 and UI.opponent.vertexColor[1]==1,
        "peer's chosen directional art is shown neutrally, instead of a square")
    local P=env.namespace.Presentation
    local frame=P.kartFrame(sprite,grid.peerPose.heading)
    local left,right,top,bottom=P.kartFrameCoords(sprite,frame)
    assert(UI.opponentFrame==frame and UI.opponent.texCoords[1]==left
        and UI.opponent.texCoords[2]==right and UI.opponent.texCoords[3]==top
        and UI.opponent.texCoords[4]==bottom,
        "peer sheet uses the same heading-to-frame crop as the own kart")
    local kartLoads=loads(env,sprite.path)
    env.key(UI,"OnKeyDown","W"); env.key(UI,"OnKeyDown","F")
    for _,cue in ipairs({"3","2","1"}) do
        stage(cue); advance(1000); UI.OnUpdate(1)
        assert(UI.countdownCue:IsShown() and UI.countdownCue.text==cue,
            "shared countdown shows "..cue)
        assert(UI.state==displayState and UI.race==nil and UI.clock==nil and UI.state.tick==0
            and UI.laps==displayLaps and UI.laps.completedLaps==0 and calls.advance==0,
            "grid cue cannot run Physics, laps or either game loop")
    end
    assert(loads(env,sprite.path)==kartLoads,"grid image loads once, never per callback")
    local released=env.keyboardReleaseCalls
    local localX,localY=grid.localPose.x,grid.localPose.y
    launch(); UI.OnUpdate(0)
    assert(not UI.gridStaged and UI.active and UI.liveActive and UI.state.tick==0
        and UI.state.x==localX and UI.state.y==localY and UI.race.totalTicks==0
        and UI.race.countdownTicks==0 and UI.countdownCue.text=="GO",
        "GO adopts the actual offset grid spawn without a second countdown")
    assert(env.keyboardReleaseCalls==released and next(UI.keys)~=nil,
        "GO retains staged held input without releasing/reacquiring capture")
    advance(17); UI.OnUpdate(0.017)
    assert(UI.state.speed>0 and UI.state.tick==1 and UI.input.accelerate,
        "held grid throttle reaches the first native simulation tick")
    UI.Stop("grid test stopped")
    assert(not UI.gridStaged and not UI.gridView and not UI.window.keyboard
        and next(UI.keys)==nil and not UI.countdownCue:IsShown(),
        "Stop clears all grid/cue/capture state")
    for key,value in pairs(objects) do assert(env.counts[key]==value,"grid allocated objects: "..key) end
end)

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local AK=env.namespace
    UI.race=AK.Race.newRunning(UI.track,AK.Checkpoints,AK.Laps,0)
    UI.race.status,UI.race.totalTicks="finished",300
    UI.laps=UI.race.laps
    UI.laps.completedLaps,UI.laps.currentLapTicks=3,0
    UI.laps.lastLapTicks,UI.laps.bestLapTicks,UI.laps.bestLapNumber=100,100,1
    UI.checkpoints=UI.laps.checkpoints
    UI.Stop("prior finish")
    assert(UI.summary:IsShown() and UI.race.status=="finished","fixture retains a previous completed run")
    local ended=UI.race
    local calls,transport,launch,advance,stage=liveFixture(env,UI)
    assert(UI.MultiplayerAction("ready",true))
    assert(UI.race==ended and UI.summary:IsShown(),"Ready alone preserves the previous result display")
    assert(UI.MultiplayerAction("start")); stage("3"); UI.OnUpdate(0)
    assert(UI.race==nil and UI.laps.completedLaps==0 and UI.state.tick==0 and not UI.summary:IsShown(),
        "first legitimate shared grid clears old three-lap presentation without simulation")
    UI.Stop("grid cancelled")
    assert(not UI.summary:IsShown() and UI.race==nil and UI.laps.completedLaps==0,
        "cancelling this new grid cannot resurrect the previous completed race")
end)

for _,mode in ipairs({"not_ready","wrong_session"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport,launch,advance,stage=liveFixture(env,UI)
        if mode=="wrong_session" then
            assert(UI.MultiplayerAction("ready",true)); UI.liveSession="OTHER1"
        end
        stage("3"); UI.OnUpdate(1)
        assert(not UI.gridStaged and not UI.active and not UI.window.keyboard and calls.advance==0,
            "a copied grid alone cannot capture without the matching explicit Ready: "..mode)
    end)
end

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch,advance=liveFixture(env,UI)
    assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
    local Live,P=env.namespace.LiveRace,env.namespace.Presentation
    local view=Live.view(token)
    view.remote={x=400,y=100,heading=0,speed=200,status="running",sampleMS=0,
        receivedAtMS=1200,sampleAgeMS=350}
    view.peerKartId="steam_tank"
    transport.AdvanceLive=function() return view end
    local builds=0
    local builder=P.buildRemotePath
    P.buildRemotePath=function(...) builds=builds+1; return builder(...) end
    UI.OnUpdate(0)
    local path=UI.remotePath
    local x,y=P.remotePose(path,350)
    local projectedX,projectedY=P.project(UI.view,x,y)
    local sprite=P.KART_SPRITES.steam_tank
    assert(UI.opponent.point[4]==projectedX+sprite.pivotX*UI.view.scale
        and UI.opponent.point[5]==projectedY+sprite.pivotY*UI.view.scale and x>400,
        "peer is displayed at mapped sample age instead of an extra interval behind")
    for age=351,360 do view.remote.sampleAgeMS=age; UI.OnUpdate(0) end
    assert(builds==1 and UI.remotePath==path,"the bounded future path is rebuilt once per received snapshot")
    view.remote.receivedAtMS=1500; UI.OnUpdate(0)
    assert(builds==2,"a new snapshot refreshes the cached future path")
    view.remote.sampleMS=500; UI.OnUpdate(0)
    assert(builds==3,"a newer sample received in the same millisecond refreshes prediction")
    view.remoteSequence=(view.remoteSequence or 0)+1; UI.OnUpdate(0)
    assert(builds==4,"a fresh sequence is not hidden by equal receipt/sample stamps")
    assert(path.maxAgeMS==1350,
        "350ms transit keeps the observed interval and enlarged jitter allowance in the bounded forecast")
    assert(view.remote.x==400 and view.remote.y==100,"remote display prediction cannot modify observed state")
    P.buildRemotePath=builder
    UI.Stop("prediction fixture")
end)

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch=liveFixture(env,UI)
    assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
    local P=env.namespace.Presentation
    local view=env.namespace.LiveRace.view(token)
    view.remote={x=400,y=100,heading=0,speed=0,status="running",sampleMS=0,
        receivedAtMS=0,sampleAgeMS=350}
    view.peerKartId="steam_tank"
    transport.AdvanceLive=function() return view end
    UI.OnUpdate(0)
    local objects={}; for key,value in pairs(env.counts) do objects[key]=value end
    local sprite=P.KART_SPRITES.steam_tank
    local kartLoads=loads(env,sprite.path)
    local localHeading,localTick=view.vehicle.heading,view.vehicle.tick
    view.remotePrevious=view.remote
    view.remote={x=400,y=100,heading=1.3,speed=0,status="running",sampleMS=500,
        receivedAtMS=500,sampleAgeMS=350}
    view.remoteSequence=1
    local lastHeading,changes,lastFrame=UI.remoteHeading,0,UI.opponentFrame
    for frame=1,90 do
        view.elapsedMS=frame*1000/60
        view.remote.sampleAgeMS=350+view.elapsedMS
        UI.OnUpdate(1/60)
        local delta=(UI.remoteHeading-lastHeading+math.pi)%(2*math.pi)-math.pi
        assert(math.abs(delta)<=6/60+1e-8,"a packet correction cannot snap the displayed kart heading")
        if UI.opponentFrame~=lastFrame then changes=changes+1 end
        lastHeading,lastFrame=UI.remoteHeading,UI.opponentFrame
    end
    assert(changes>20 and UI.remoteHeading>3,
        "a stationary turning opponent advances directional frames between low-rate packets")
    local heading=UI.remoteHeading
    UI.OnUpdate(0.5); UI.OnUpdate(0.5)
    assert(UI.remoteHeading==heading,"repeated renders cannot advance heading without controller time")
    assert(UI.opponent.rotation==0 and loads(env,sprite.path)==kartLoads,
        "baked directional art stays unrotated and loads once")
    assert(view.remote.heading==1.3 and view.remote.x==400 and view.remotePrevious.heading==0
        and view.vehicle.heading==localHeading and view.vehicle.tick==localTick,
        "angular reconciliation never writes observed or authoritative state")
    for key,value in pairs(objects) do assert(env.counts[key]==value,"remote turns allocated UI objects: "..key) end
    UI.Stop("turn fixture")
    assert(UI.remoteHeading==nil and UI.remoteHeadingAt==nil and UI.remotePath==nil,
        "Stop clears presentation heading history before another run")
    print(("offline UI remote turn: %d directional frame changes/90 frames, <=6rad/s correction, unchanged UI pool"):format(changes))
end)

-- Packet corrections continue the old trajectory at the current timestamp;
-- actual UI draws, rather than just a pure straight-line forecast, must not
-- teleport when a peer brakes between2Hz observations.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local _,transport,launch=liveFixture(env,UI,"mirage_raceway")
    assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
    local view=env.namespace.LiveRace.view(token)
    view.remoteStale=false; view.peerKartId="steam_tank"
    transport.AdvanceLive=function() return view end
    local P=env.namespace.Presentation
    local objects={}; for key,value in pairs(env.counts) do objects[key]=value end
    local function observation(ms)
        return {x=700,y=400+math.min(ms,500)*0.2,heading=math.pi/2,
            speed=ms<500 and 200 or 0,status="running",sampleMS=ms,receivedAtMS=ms+350}
    end
    local sample,lastRaw,lastShown,maxRaw,maxShown,maxPacket=nil,nil,nil,0,0,0
    local stateTick,stateX=view.vehicle.tick,view.vehicle.x
    for frame=21,120 do
        local now=frame*1000/60
        local latest=math.floor((now-350+1e-8)/500)*500
        local replaced=latest~=sample
        if replaced then
            view.remotePrevious=view.remote; view.remote=observation(latest)
            view.remoteSequence=latest/500+1; sample=latest
        end
        view.elapsedMS=now; view.remote.sampleAgeMS=now-sample
        local inputY=view.remote.y
        UI.OnUpdate(1/60)
        local _,raw=P.remotePose(UI.remotePath,view.remote.sampleAgeMS)
        local shown=UI.opponentWorldY
        if lastRaw then maxRaw=math.max(maxRaw,math.abs(raw-lastRaw)) end
        if lastShown then
            local step=math.abs(shown-lastShown)
            maxShown=math.max(maxShown,step)
            if replaced then maxPacket=math.max(maxPacket,step) end
            if sample==0 then assert(math.abs(step-200/60)<1e-7,"healthy straight adds no display delay or held packet frame") end
        end
        assert(view.remote.y==inputY and view.vehicle.tick==stateTick and view.vehicle.x==stateX,
            "position reconciliation cannot alter copied remote or local simulation")
        lastRaw,lastShown=raw,shown
    end
    assert(maxRaw>60 and maxShown<11 and maxPacket<=200/60+1e-6,
        "actual UI suppresses a brake packet's large positional jump")
    assert(math.abs(UI.opponentWorldY-500)<0.01,"braked display converges without permanent interpolation delay")
    local shown=UI.opponentWorldY
    UI.OnUpdate(1); UI.OnUpdate(1)
    assert(UI.opponentWorldY==shown,"extra renders cannot consume correction without copied time")

    -- Continuous unblocked revisions must not hit a universal timeout and
    -- periodically snap. Only an actual geometry obstruction has a deadline.
    for frame=121,330 do
        local now=frame*1000/60
        local latest=math.floor((now-350+1e-8)/500)*500
        if latest~=sample then
            view.remotePrevious=view.remote; view.remote=observation(latest)
            view.remote.y=500+(latest/500%2==0 and 40 or -40)
            view.remoteSequence=latest/500+1; sample=latest
        end
        view.elapsedMS=now; view.remote.sampleAgeMS=now-sample
        local before=UI.opponentWorldY
        UI.OnUpdate(1/60)
        assert(math.abs(UI.opponentWorldY-before)<=400/60+1e-6 and UI.remoteBlockedSince==nil,
            "healthy successive revisions smooth without periodic reseeding")
    end

    -- An obstruction between a stale forecast and revised observation may
    -- forbid any smooth connection. Recovery is bounded and cannot be reset
    -- forever by new packets; never accept an oversized geometry recovery.
    view.remotePrevious=view.remote
    view.remote=observation(5500); view.remote.y=530; view.remoteSequence=12
    view.elapsedMS=5850; view.remote.sampleAgeMS=350
    UI.OnUpdate(0.016)
    assert(UI.remoteOffsetY and UI.remoteOffsetY~=0)
    local solver=UI.track.resolveMovement
    UI.track.resolveMovement=function(x,y) return x+10000,y,false end
    view.elapsedMS=5867; view.remote.sampleAgeMS=367
    shown=UI.opponentWorldY; local x=UI.opponentWorldX
    UI.OnUpdate(0.016)
    assert(UI.opponentWorldX==x and UI.opponentWorldY==shown,"invalid recovery cannot teleport the observation")
    UI.track.resolveMovement=function(x,y) return x,y,true end
    for ms=5884,6550,17 do
        view.elapsedMS=ms; view.remote.sampleAgeMS=ms-5500
        if ms>=6350 and view.remoteSequence==12 then
            view.remotePrevious=view.remote
            view.remote=observation(6000); view.remote.y=530; view.remoteSequence=13
            view.remote.sampleAgeMS=ms-6000
        elseif view.remoteSequence==13 then view.remote.sampleAgeMS=ms-6000 end
        UI.OnUpdate(0.017)
    end
    UI.track.resolveMovement=solver
    assert(math.abs(UI.opponentWorldY-530)<0.01,
        "blocked correction expires even across fresh packets rather than stalling indefinitely")
    view.remoteStale=true; UI.OnUpdate(0)
    assert(UI.remotePositionAt==nil and UI.remoteBlockedSince==nil,"stale view clears correction history")
    view.remoteStale=false; view.remote.status="finished"; UI.OnUpdate(0)
    assert(UI.remotePositionAt==nil,"terminal peer is shown exactly without a residual correction")
    UI.Stop("position continuity fixture")
    assert(UI.remotePositionAt==nil and UI.remoteX==nil and UI.remoteOffsetX==nil,
        "exit clears positional history before a new grid/session")
    for key,value in pairs(objects) do assert(env.counts[key]==value,"remote corrections allocated UI widgets: "..key) end
    originalPrint(("offline UI brake replay (2Hz/350ms/60Hz): maxStep=%.3f->%.3f, packetStep=%.3f; geometry/reentry/reset guards PASS"):format(maxRaw,maxShown,maxPacket))
end,nil,nil,true)

-- The actual canvas also samples adaptive paths every render frame. A peer
-- backing off native sends must not look like a packet-frequency animation.
for _,interval in ipairs({500,1000,2000}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local _,transport,launch=liveFixture(env,UI,"mirage_raceway")
        assert(UI.MultiplayerAction("ready",true)); local token=launch(); UI.OnUpdate(0)
        local view=env.namespace.LiveRace.view(token)
        view.remoteStale=false; view.peerKartId="steam_tank"
        transport.AdvanceLive=function() return view end
        local counts={}; for key,value in pairs(env.counts) do counts[key]=value end
        local events,delays={},{350,450,250,550,300}
        for index=0,24 do
            events[#events+1]={sample=index*interval,
                at=index*interval+(interval<2000 and delays[index%5+1] or 350)}
        end
        local cursor,lastY,holds,maxError=0,nil,0,0
        local tick,localY=view.vehicle.tick,view.vehicle.y
        for frame=1,600 do
            local now=frame*1000/60
            local newest=cursor
            while events[newest+1] and events[newest+1].at<=now+1e-8 do newest=newest+1 end
            if newest>0 then
                if newest~=cursor then
                    cursor=newest; local event=events[cursor]
                    view.remotePrevious=view.remote
                    view.remote={x=700,y=300+event.sample*0.015,heading=math.pi/2,speed=15,
                        status="running",sampleMS=event.sample,receivedAtMS=event.at}
                    view.remoteSequence=cursor
                    view.remoteIntervalMS=view.remotePrevious and interval or 500
                    view.remoteStaleAfterMS=math.max(1500,view.remoteIntervalMS+500)
                end
                view.elapsedMS=now
                view.remote.sampleAgeMS=now-view.remote.sampleMS
                view.remoteAgeMS=now-view.remote.receivedAtMS
                view.remoteStale=view.remoteAgeMS>view.remoteStaleAfterMS
                local observed=view.remote.y
                UI.OnUpdate(1/60)
                local y=UI.opponentWorldY
                if now>=3000 then
                    if lastY and math.abs(y-lastY)<1e-8 then holds=holds+1 end
                    maxError=math.max(maxError,math.abs(y-(300+now*0.015)))
                    assert(not view.remoteStale,"healthy reduced cadence is not a stale signal")
                end
                assert(view.remote.y==observed and view.vehicle.tick==tick and view.vehicle.y==localY,
                    "adaptive remote rendering does not change copied source or local state")
                lastY=y
            end
        end
        assert(holds==0 and maxError<1e-7,"actual UI has no healthy-stream hold at interval"..interval)
        assert(#UI.remotePath.points<=151 and UI.remotePath.maxAgeMS<=2500,"adaptive prediction remains bounded")
        -- A stale source with uncertain clock mapping freezes at the stale
        -- boundary; advancing wall time cannot animate it indefinitely.
        view.remoteStale=true; view.remoteStaleAfterMS=2500
        view.remote.sampleAgeMS=300; view.remoteAgeMS=4000
        UI.OnUpdate(0)
        local staleY=UI.opponentWorldY
        view.elapsedMS=view.elapsedMS+100
        view.remote.sampleAgeMS=400; view.remoteAgeMS=4100
        UI.OnUpdate(0.1)
        assert(UI.opponentWorldY==staleY and UI.remotePositionAt==nil,
            "stale uncertainty cannot extend movement or retain correction debt")
        UI.Stop("adaptive remote timing fixture")
        for key,value in pairs(counts) do assert(env.counts[key]==value,"adaptive timing allocated UI objects: "..key) end
        originalPrint(("offline actual UI remote interval%dms: jittered/low-rate holds%d peakError%.9f; source read-only/stale freeze PASS"):format(interval,holds,maxError))
    end,nil,nil,true)
end

-- Wing poses are display-only. Only a current running peer report may drive
-- its beat/glide; the grid, terminal reports and stale boosts stay at rest.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
    local calls,transport,launch,advance,stage=liveFixture(env,UI)
    local P,Live=env.namespace.Presentation,env.namespace.LiveRace
    local sprite=P.KART_SPRITES.gryphon_rider
    assert(UI.MultiplayerAction("ready",true)); assert(UI.MultiplayerAction("start"))
    local grid=stage("3","gryphon_rider")
    UI.OnUpdate(0)
    local function cropIs(phase,label)
        local frame=P.kartFrame(sprite,UI.remoteHeading or grid.peerPose.heading)
        local l,r,t,b=P.kartFrameCoords(sprite,frame,phase)
        local uv=UI.opponent.texCoords
        assert(UI.opponent:IsShown() and UI.opponentSprite==sprite
            and (UI.opponentPhase or 0)==phase and UI.opponentFrame==frame
            and uv[1]==l and uv[2]==r and uv[3]==t and uv[4]==b,
            label..": the peer's pose and heading crop agree")
    end
    cropIs(0,"gryphon starting grid")
    local gridX,gridY,gridHeading=grid.peerPose.x,grid.peerPose.y,grid.peerPose.heading
    advance(1000); stage("2"); UI.OnUpdate(1)
    cropIs(0,"gryphon countdown")
    assert(calls.advance==0 and grid.peerPose.x==gridX and grid.peerPose.y==gridY
        and grid.peerPose.heading==gridHeading,"grid animation cannot advance or alter its poses")
    local token=launch(); UI.OnUpdate(0)
    local view=Live.view(token)
    view.peerKartId="gryphon_rider"
    view.remote={x=UI.state.x+30,y=UI.state.y,heading=0,speed=0,status="running",
        sampleMS=0,receivedAtMS=0,sampleAgeMS=0,boosting=false}
    view.elapsedMS,view.remoteStale=200,false
    transport.AdvanceLive=function() return view end
    local function snapshot(value)
        local out={}
        for key,item in pairs(value) do out[key]=type(item)=="table" and snapshot(item) or item end
        return out
    end
    local function unchanged(value,before,label)
        for key,item in pairs(before) do
            if type(item)=="table" then
                assert(type(value[key])=="table",label..": removed "..key)
                unchanged(value[key],item,label.."."..key)
            else assert(value[key]==item,label..": changed "..key) end
        end
        for key in pairs(value) do assert(before[key]~=nil,label..": added "..key) end
    end
    local objects=snapshot(env.counts)
    local kartLoads=loads(env,sprite.path)
    local function draw(phase,label)
        local peer,vehicle,race=snapshot(view.remote),snapshot(view.vehicle),snapshot(view.race)
        UI.OnUpdate(0)
        cropIs(phase,label)
        unchanged(view.remote,peer,label.." observed state")
        unchanged(view.vehicle,vehicle,label.." authoritative vehicle")
        unchanged(view.race,race,label.." race state")
        sameCounts(env,objects,label.." changes crops only")
        assert(loads(env,sprite.path)==kartLoads,label..": no repeated texture load")
    end
    draw(2,"current running peer beats on copied time")
    local writes=UI.opponent.texCoordWrites
    draw(2,"repeated clock sample")
    assert(UI.opponent.texCoordWrites==writes,"unchanged pose/heading does not rewrite its crop")
    view.remote.boosting=true
    draw(sprite.wings.glide,"current boosting peer glides")
    view.remoteStale=true
    draw(0,"stale last boost rests")
    view.remoteStale=false
    draw(sprite.wings.glide,"fresh boost can resume gliding")
    for _,status in ipairs({"finished","stopped"}) do
        view.remote.status=status
        draw(0,"terminal peer "..status.." rests despite last boost")
    end
    view.remote.status="running"
    view.phase="finishing"
    draw(0,"ended local run rests despite a running peer report")
    assert(not UI.active,"a finishing view releases the local run")
    UI.Stop("wing lifecycle fixture")
end)

for _,exit in ipairs({"escape","stop","combat","focus","chat","close","world","native"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport,launch,advance,stage=liveFixture(env,UI)
        assert(UI.MultiplayerAction("ready",true)); assert(UI.MultiplayerAction("start"))
        stage("3"); UI.OnUpdate(0); env.key(UI,"OnKeyDown","W")
        if exit=="escape" then env.key(UI,"OnKeyDown","ESCAPE")
        elseif exit=="stop" then UI.Stop("Stopped")
        elseif exit=="combat" then env.combat=true; UI.HandleEvent("PLAYER_REGEN_DISABLED")
        elseif exit=="focus" then env.focused=false; UI.OnUpdate(0)
        elseif exit=="chat" then env.key(UI,"OnKeyDown","ENTER")
        elseif exit=="close" then UI.window:Hide()
        elseif exit=="world" then UI.HandleEvent("PLAYER_LEAVING_WORLD")
        else transport.Stop("timeout"); UI.OnUpdate(0) end
        assert(not UI.active and not UI.gridStaged and not UI.liveArmed
            and not UI.window.keyboard and next(UI.keys)==nil and not UI.countdownCue:IsShown()
            and calls.advance==0 and UI.state.tick==0,
            "staged lifecycle releases input without simulation: "..exit)
        assert(env.combatPropagationCalls==0,"staged combat never calls propagation setters")
    end)
end

for _,mode in ipairs({"false","throws"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart"); UI.Toggle()
        local calls,transport,launch,advance,stage=liveFixture(env,UI)
        local sprite=env.namespace.Presentation.KART_SPRITES.steam_tank
        env.textureModes={[sprite.path]=mode}
        assert(UI.MultiplayerAction("ready",true)); assert(UI.MultiplayerAction("start"))
        stage("3"); UI.OnUpdate(0)
        local tried=loads(env,sprite.path)
        assert(not UI.opponentSprite and UI.opponent:IsShown() and UI.opponent.color[2]==0.85,
            "refused peer image has a visible cyan primitive fallback: "..mode)
        UI.OnUpdate(0); UI.OnUpdate(0)
        assert(loads(env,sprite.path)==tried,"refused peer image is not retried every frame")
        UI.Stop("peer art test")
    end)
end

for _,scenario in ipairs({"hitch", "save_error", "reentrant_save"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        UI.Toggle(); UI.Start(); finishCountdown(UI)
        local ns,dt=env.namespace,env.namespace.Physics.FIXED_DT
        if scenario=="hitch" then
            UI.OnUpdate(0.5)
            assert(UI.soloRun.timingLost and UI.race.status=="running", "nonterminal dropped time disqualifies the score")
        elseif scenario=="save_error" then
            ns.SoloRecords.Finish=function() error("save failed") end
        else
            local original=_G.GetServerTime
            _G.GetServerTime=function()
                local tick=UI.state.tick
                UI.OnUpdate(dt)
                assert(UI.state.tick==tick and not UI.active, "native callback cannot advance a finished kart")
                return original()
            end
        end
        for lap=1,3 do
            for _,gate in ipairs(ns.Track.gates) do
                UI.state.x=(gate.ax+gate.bx)/2-gate.nx
                UI.state.y=(gate.ay+gate.by)/2-gate.ny
                UI.state.heading=gate.nx==1 and 0 or gate.nx==-1 and math.pi or
                    gate.ny==1 and math.pi/2 or -math.pi/2
                UI.state.speed=200; UI.state.steering=0
                UI.OnUpdate(dt)
            end
        end
        assert(not UI.active and UI.race.status=="finished" and UI.summary:IsShown()
            and UI.window.keyboard==false and UI.window.propagate, "score problems must not wedge finish or controls")
        if scenario=="reentrant_save" then assert(UI.scoreResult.saved and AzerothKartDB.highscores)
        else assert(not UI.scoreResult.saved and AzerothKartDB.highscores==nil) end
    end)
end

withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    UI.Toggle()
    local P = env.namespace.Physics
    assert(UI.SelectKart("steam_tank"))
    UI.Start(); finishCountdown(UI)
    assert(not UI.SelectKart("dwarven_biker"), "active choice cannot replace the latched handling")
    env.key(UI,"OnKeyDown","W")
    UI.kartId = "dwarven_biker" -- even an unrelated presentation write cannot retune the run
    UI.OnUpdate(P.FIXED_DT)
    assert(math.abs(UI.state.speed - P.GetHandling("steam_tank").accel * P.FIXED_DT) < 1e-10,
        "solo physics uses the kart captured at Start, not the current display ID")
    UI.Stop("handling fixture")
    UI.Start(); finishCountdown(UI)
    env.key(UI,"OnKeyDown","W"); UI.OnUpdate(P.FIXED_DT)
    assert(math.abs(UI.state.speed - P.GetHandling("dwarven_biker").accel * P.FIXED_DT) < 1e-10,
        "a fresh run captures the new choice")
    UI.Stop("handling fixture")
    UI.kartId = "unknown_future_kart"
    local state = UI.state
    UI.Start()
    assert(not UI.active and UI.state == state and UI.status.text:find("handling unavailable",1,true),
        "an unregistered kart refuses capture instead of failing inside the game loop")
end)

originalPrint("test_ui live integration: shared static grid/cues, held GO, peer sprites, copied observations and exits PASS")

-- Production catalogue: none of the developer-fixture injection above is in
-- use here. Fresh load, saved retired ids, every public chooser and readiness
-- must all use a real course with its matching loaded scenery.
withMock({schemaVersion=1,preferences={version=1,track="test_oval",futureField="keep"},
    legacyOval={keep=true}},false,function(env,UI)
    local AK=env.namespace
    env.fire("ADDON_LOADED","AzerothKart")
    local preferences,legacy=AzerothKartDB.preferences,AzerothKartDB.legacyOval
    local course=AK.Courses.get("mirage_raceway")
    assert(UI.trackId=="mirage_raceway" and UI.track~=AK.Track and
        UI.track==AK.Courses.build("mirage_raceway",AK.Track.crossesGate) and not UI.backgroundPath,
        "fresh production state uses real Mirage geometry before its deferred image load")
    local state=UI.state
    UI.Toggle()
    assert(UI.trackId=="mirage_raceway" and UI.backgroundPath==course.background and
        UI.mirageBackground.texturePath==course.background and UI.mirageBackground:IsShown() and
        UI.cameraApiReady and UI.state==state and #UI.ovalTextures==0 and #UI.obstacleTextures==0,
        "first open loads matching Mirage scenery without allocating or driving an invisible Oval")
    assert(AzerothKartDB.preferences==preferences and preferences.track=="test_oval" and
        preferences.futureField=="keep" and AzerothKartDB.legacyOval==legacy and legacy.keep,
        "loading a retired saved choice leaves persisted preferences and old data untouched")
    assert(not AK.Courses.get("test_oval") and not AK.Courses.available("test_oval") and
        not UI.SelectTrack("test_oval"),
        "retired Oval has no catalogue, selection or menu path")
    for _,cup in ipairs(AK.Courses.CUPS) do
        for _,entry in ipairs(AK.Menu.cupRows(cup.id)) do
            assert((entry.track or entry.soon).id~="test_oval","retired Oval has no row in any cup's list")
        end
    end
    for _,track in ipairs(AK.Menu.TRACKS) do assert(track.id~="test_oval") end
    local ids={"mirage_raceway","stormwind_city","ironforge_gp","darnassus_canopy",
        "orgrimmar_canyon","thunder_bluff_skyway","undercity_slime","scarlet_graveyard",
        "scarlet_library","scarlet_armory","scarlet_cathedral","warsong_gulch","arathi_basin","alterac_valley",
        "winterspring","felwood","mount_hyjal"}
    local offered,readyCalls="test_oval",0
    AK.SessionTransport={GetView=function()
        return {liveMode=true,canSetReady=true,transportBusy=false,offer={trackId=offered},session="MAP001"}
    end,Ready=function() readyCalls=readyCalls+1; return true end,Stop=function() return true end}
    local accepted,why=UI.MultiplayerAction("ready",true)
    assert(not accepted and why=="track" and readyCalls==0 and not UI.liveArmed,
        "a retired incoming offer cannot capture controls or reach transport readiness")
    for _,id in ipairs(ids) do
      if AK.Courses.multiplayer(id) then
        offered=id
        assert(UI.MultiplayerAction("ready",true) and UI.liveArmed and UI.trackId==id and
            UI.track==AK.Courses.build(id,AK.Track.crossesGate) and
            UI.backgroundPath==AK.Courses.get(id).background,
            "every finished course prepares its actual geometry and scenery before Ready: "..id)
        assert(UI.MultiplayerAction("ready",false) and not UI.liveArmed)
      end
    end
    for _,id in ipairs({"scarlet_graveyard","scarlet_library","scarlet_armory","scarlet_cathedral"}) do
        offered=id
        assert(UI.MultiplayerAction("ready",true) and UI.liveArmed and UI.track.laps==1,
            "a reviewed one-run sprint offer can prepare live controls: "..id)
        assert(UI.MultiplayerAction("ready",false) and not UI.liveArmed)
        assert(UI.SelectTrack(id) and UI.track.laps==1 and
            UI.backgroundPath==AK.Courses.get(id).background,
            "each reviewed sprint selects its own geometry and loaded art: "..id)
    end
    assert(UI.SelectTrack("mirage_raceway"))
    AK.Menu.Show(nil)
    for index=2,#ids+1 do
        UI.trackButton.scripts.OnClick(UI.trackButton)
        assert(UI.trackId==ids[(index-1)%#ids+1],"quick chooser visits only finished maps")
    end
    UI.Start()
    assert(UI.active and UI.race and UI.trackId=="mirage_raceway" and
        UI.state.x==UI.track.spawn().x and UI.state.y==UI.track.spawn().y,
        "default Start uses the displayed Mirage spawn and no developer geometry")
    UI.Stop("production catalogue regression")
    -- (The menus' pooled track lists and portrait grid, the four pooled roofs,
    -- the guiding arrow, the pooled tiles and the canopy's pieces are part of
    -- the production pool; see test_menu's budget.)
    assert(UI.objects.frames==137 and UI.objects.textures==307 and UI.objects.fontStrings==297,
        "production pool excludes the 96 Oval bands and two fixture crates")
end,nil,nil,true)

for _,failure in ipairs({"false","nil","throws","camera"}) do
    withMock(nil,false,function(env,UI)
        env.fire("ADDON_LOADED","AzerothKart")
        local AK=env.namespace
        local background=AK.Courses.get("mirage_raceway").background
        if failure=="camera" then
            UI.backgroundStaging.SetTexCoord=function() error("mock refused camera") end
        else env.textureModes={[background]=failure} end
        local state,keys,input=UI.state,UI.keys,UI.input
        UI.Toggle()
        assert(UI.trackId=="mirage_raceway" and UI.track~=AK.Track and not UI.backgroundPath and
            not UI.status.text:find("Oval",1,true),"failed default image has no hidden Oval fallback")
        UI.Start()
        assert(not UI.active and UI.race==nil and UI.clock==nil and UI.state==state and
            UI.keys==keys and UI.input==input and not UI.window.keyboard and
            UI.status.text:find("scenery unavailable",1,true),
            "an unavailable default image/camera refuses Start without changing simulation or input")
        env.textureModes={}
        UI.backgroundStaging.SetTexCoord=nil
        -- The widget double's metatable restores the ordinary camera method.
        assert(UI.SelectTrack("stormwind_city") and UI.backgroundPath==AK.Courses.get("stormwind_city").background,
            "choosing a different finished course recovers from a default asset refusal")
    end,nil,nil,true)
end

originalPrint("test_ui production catalogue: seventeen multiplayer courses, real Mirage default/scenery, retired-save preservation, layered/sprint Ready and asset-failure Start guard PASS (137/307/297 pool)")

-- Registered Warsong rendering (version 3). Its two covers, the ground over
-- each tunnel, crop from Roofs.tga as the camera moves and fade as the
-- player's kart drives into the tunnel below, from the field or down the
-- climb from its base; the kart draws under them on the ground and over them
-- on floor 1 or a ramp; the guiding arrow beside it
-- follows the reviewed route to the lap's next gate, whose marker glows. No
-- physics or race state is written: the poses below are placed only to be
-- drawn (the checkpoint progress copied in is only read).
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local AK=env.namespace
    local course=AK.Courses.get("warsong_gulch")
    UI.Toggle()
    assert(not course.soon and AK.Courses.multiplayer("warsong_gulch"),
        "the registered layered course is available in the real multiplayer catalogue")
    assert(UI.SelectTrack("warsong_gulch") and UI.track.layered and UI.backgroundPath==course.background,
        "the two-floor course selects with its ground picture")
    assert(UI.roofs and #UI.roofs==2 and UI.roofsPath==course.roofs and UI.guideReady
        and UI.guideRoute and #UI.guideRoute.points>20 and #UI.guideRoute.gates==7,
        "its two covers, the arrow and the route it follows load")
    for index=1,2 do
        local piece=UI.roofTextures[index]
        assert(piece.texturePath==course.roofs and piece.layer=="OVERLAY" and piece.sublevel==-1,
            "each cover crops the one roof picture, between the floors' draw sets")
    end
    assert(not UI.roofTextures[3].shown and not UI.roofTextures[4].shown,"the other pooled roofs stay hidden")
    assert(UI.kart.sublevel==-5 and UI.kartOutline.sublevel==-4,"at the grid the kart draws under the covers")
    UI.Start()
    finishCountdown(UI)
    local function drawAt(x,y,level)
        local pose={}
        for key,value in pairs(UI.state) do pose[key]=value end
        pose.x,pose.y,pose.level=x,y,level
        UI.state,UI.previousState=pose,pose
        UI.OnUpdate(0)
    end
    local hill,horde=UI.roofTextures[1],UI.roofTextures[2]
    drawAt(300,1300,0)
    assert(UI.kart.sublevel==-5 and hill.shown and hill.alpha==1 and horde.alpha==1,
        "on the field the kart is below the covers, which stand whole")
    local l,r,t,b=(table.unpack or unpack)(hill.texCoords)
    assert(l>=0 and r<=1 and t>=0 and b<=1 and l<r and t<b and hill.width>0 and hill.height>0,
        "the cover's crop lies in the picture")
    drawAt(522,1420,0)
    assert(hill.alpha>0.25 and hill.alpha<1,"nearing the tunnel's mouth the cover starts to fade")
    drawAt(522,1622,0)
    assert(UI.kart.sublevel==-5 and math.abs(hill.alpha-0.25)<1e-9 and horde.alpha==1,
        "in the tunnel the ground over it fades; the Horde's cover does not")
    local smoke=UI.fxSmoke[1]
    assert(smoke.layer=="ARTWORK" and smoke.sublevel==6,"on the ground the kart's dust stays under every overlay")
    drawAt(522,1622,1)
    assert(UI.kart.sublevel==3 and UI.kartOutline.sublevel==4 and hill.alpha==1,
        "on the plateau, the same place a floor up, the kart draws over the cover")
    assert(smoke.layer=="OVERLAY" and smoke.sublevel==0,"and its dust over the cover too, under the kart")
    drawAt(780,1530,0)
    assert(UI.kart.sublevel==3 and hill.alpha==1 and smoke.layer=="OVERLAY",
        "on the east path's ramp the kart and its dust draw over the covers")
    drawAt(522,1730,1)
    assert(UI.kart.sublevel==3 and hill.alpha>0.25 and hill.alpha<1,
        "down the tunnel's climb from the hold the kart still draws over the cover, which starts to fade ahead of it")
    drawAt(540,480,0)
    assert(UI.kart.sublevel==-5 and math.abs(horde.alpha-0.25)<1e-9 and hill.alpha==1,
        "in the Horde's tunnel the hill over it fades")
    assert(smoke.layer=="ARTWORK" and smoke.sublevel==6,"back on the ground, the dust under the covers again")
    drawAt(540,439,1)
    assert(UI.kart.sublevel==3 and horde.alpha==1,"on the Horde's plateau over its tunnel the cover stands whole")
    drawAt(540,330,1)
    assert(UI.kart.sublevel==3 and horde.alpha>0.25 and horde.alpha<1,"down the Horde's climb it starts to fade")
    -- A friend (a copied grid pose, no transport) draws by their reported
    -- floor: over the cover on the plateau, under it in the tunnel below.
    drawAt(522,1622,0)
    local function friendAt(x,y,level)
        UI.multiplayer,UI.gridStaged=true,true
        UI.gridView={peerPose={x=x,y=y,heading=math.pi/2,level=level}}
        UI.SetKartOutline(not UI.outlineOn); UI.SetKartOutline(not UI.outlineOn) -- each redraws
    end
    local function noFriend() UI.multiplayer,UI.gridStaged,UI.gridView=false,false,nil end
    friendAt(540,1622,1)
    assert(UI.opponent:IsShown() and UI.opponent.sublevel==3,"a friend on the plateau draws over the cover")
    friendAt(540,1622,0)
    assert(UI.opponent:IsShown() and UI.opponent.sublevel==-5,"a friend in the tunnel draws under it")
    noFriend()
    drawAt(680,990,0)
    local frame=AK.Presentation.arrowFrame(math.pi/2)
    assert(UI.guideArrow.shown and UI.guideArrow.sublevel==7 and frame==4
        and UI.guideArrow.texCoords[1]==0 and UI.guideArrow.texCoords[3]==0.25,
        "the arrow points from the grid up the field's east side toward the east path")
    assert(UI.glowGate==1 and UI.gateTextures[1].alpha>=0.55 and UI.gateTextures[1].alpha<=1,
        "the next gate's marker glows")
    -- Up the Horde's west path, on its plateau: the next gate (the Horde's
    -- front door) lies east-south-east across the hill's edge; the arrow
    -- follows the route east along the plateau instead.
    local progress=UI.checkpoints
    UI.checkpoints={passed=3,nextGate=4,complete=false,lap=progress.lap,lapGate=progress.lapGate}
    drawAt(300,439,1)
    assert(UI.guideArrow.shown and AK.Presentation.arrowFrame(0)==0 and UI.guideArrow.texCoords[1]==0
        and UI.guideArrow.texCoords[3]==0,"on the plateau the arrow points east along it, not across its edge")
    assert(UI.glowGate==4 and UI.gateTextures[1].alpha==1,"the glow moves to the new next gate")
    UI.checkpoints=progress
    UI.Stop("rendering checked")
    assert(UI.SelectTrack("mirage_raceway") and not UI.roofs and not hill.shown and not UI.guideReady
        and UI.kart.sublevel==0 and UI.kartOutline.sublevel==1 and smoke.layer=="ARTWORK" and smoke.sublevel==6,
        "a flat course hides the roofs and the arrow and restores the flat draw set")
    assert(UI.opponent.sublevel==0 and UI.opponentSublevel==0,
        "and the friend's kart goes back to sublevel 0, level with the player's, as created (Codex review)")
    -- Codex's review: from either floor to a flat course, the friend's kart
    -- is at 0 there, and stays there when it shows on the flat course.
    for _,level in ipairs({1,0}) do
        assert(UI.SelectTrack("warsong_gulch"),"back to Warsong")
        UI.Start()
        finishCountdown(UI)
        drawAt(522,1622,0)
        friendAt(540,1622,level)
        assert(UI.opponent.sublevel==(level==1 and 3 or -5),"the friend on floor "..level)
        noFriend()
        UI.Stop("floor "..level)
        assert(UI.SelectTrack("mirage_raceway") and UI.opponent.sublevel==0,
            "a flat course puts a friend last seen on floor "..level.." back at 0")
        friendAt(UI.state.x+30,UI.state.y,0)
        assert(UI.opponent:IsShown() and UI.opponent.sublevel==0,"and the friend shows there at 0: "..level)
        noFriend()
    end
end,nil,nil,true)

-- Gates in the world: on a course with a style the kit loads once onto
-- every piece; each line shows its direction's soft line, the next gate's in
-- its course's light, later ones faint white; two posts a gate stand past
-- its ends where Presentation puts them; the next gate's posts stand in
-- light pools; the last gate gets the checkered band. A passed gate's line
-- flashes and is gone in half a second, the pools move on. Nothing is
-- created while driving or switching courses. Only pictures change.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local AK=env.namespace
    local P,Physics=AK.Presentation,AK.Physics
    UI.Toggle()
    local counts={}
    for key,value in pairs(env.counts) do counts[key]=value end
    assert(UI.SelectTrack("orgrimmar_canyon"),"Orgrimmar selects")
    local track,style=UI.track,P.GATE_STYLES.orgrimmar_canyon
    local post,K=P.GATE_KIT.posts[style.post],P.GATE_KIT
    assert(UI.gateLook and UI.gateStyle==style and UI.gatePost==post and loads(env,GATE_KIT_PATH)==GATE_KIT_LOADS,
        "the kit loads once onto every piece")
    local function lines(nextGate,label)
        for index,gate in ipairs(track.gates) do
            local strip,cell=UI.gateTextures[index],gate.ax==gate.bx and K.lineV or K.lineH
            assert(strip.texCoords[1]==cell[1]/K.size and strip.texCoords[3]==cell[2]/K.size,
                label..": gate "..index.."'s line cell by its direction")
            local c=strip.vertexColor
            if index==nextGate then
                assert(c[1]==style.tint[1] and c[2]==style.tint[2] and c[4]==P.GATE_LINE.next,
                    label..": the next gate in its course's light")
            elseif not UI.gateFlashes[index] and index>nextGate then
                assert(c[1]==1 and c[2]==1 and c[3]==1 and c[4]==P.GATE_LINE.later,label..": a later gate faint white")
            end
        end
    end
    local function posts(label)
        for index,gate in ipairs(track.gates) do
            local x1,y1,x2,y2=P.gatePosts(gate,post,style)
            for side,point in ipairs({{x1,y1},{x2,y2}}) do
                local piece=UI.gatePosts[2*index-2+side]
                local px,py,pw,ph,u0,u1,v0,v1=P.postCrop(UI.view,point[1],point[2],post)
                if px then
                    assert(piece:IsShown() and piece.point[4]==px and piece.point[5]==py and piece.width==pw
                        and piece.height==ph and piece.texCoords[1]==u0 and piece.texCoords[3]==v0,
                        label..": gate "..index.."'s post "..side.." where its crop says")
                else assert(not piece:IsShown(),label..": a post off the canvas is hidden") end
            end
        end
        for index=2*#track.gates+1,#UI.gatePosts do
            assert(not UI.gatePosts[index]:IsShown(),label..": posts past the course's gates stay hidden")
        end
    end
    local function pools(nextGate,label)
        local x1,y1,x2,y2=P.gatePosts(track.gates[nextGate],post,style)
        for side,point in ipairs({{x1,y1},{x2,y2}}) do
            local piece,R=UI.gatePools[side],34
            local px,py=P.atlasCrop(UI.view,point[1]-R,point[2]-R,2*R,2*R,K.pool[1],K.pool[2],K.pool[3],K.pool[4],K.size)
            assert((px~=nil)==piece:IsShown() and (not px or piece.point[4]==px and piece.point[5]==py),
                label..": the next gate's pool "..side)
        end
    end
    lines(1,"at the grid"); posts("at the grid"); pools(1,"at the grid")
    local px=P.finishCrop(UI.view,track.gates[#track.gates],10)
    assert((px~=nil)==UI.gateBand:IsShown() and UI.gateBand.texturePath==GATE_KIT_PATH,"the last gate's checkered band")
    UI.Start()
    finishCountdown(UI)
    local gate=track.gates[1]
    UI.state.x,UI.state.y=(gate.ax+gate.bx)/2-gate.nx,(gate.ay+gate.by)/2-gate.ny
    UI.state.heading=gate.nx==1 and 0 or gate.nx==-1 and math.pi or gate.ny==1 and math.pi/2 or -math.pi/2
    UI.state.speed=200; UI.state.steering=0
    UI.OnUpdate(Physics.FIXED_DT)
    assert(UI.checkpoints.passed==1 and UI.gateFlashes[1]==UI.state.tick
        and UI.gateTextures[1].vertexColor[4]==P.GATE_LINE.flash,"the gate just passed flashes")
    lines(2,"after the first gate"); posts("after the first gate"); pools(2,"after the first gate")
    UI.state.speed=0
    for _=1,40 do UI.OnUpdate(Physics.FIXED_DT) end
    assert(UI.gateFlashes[1]==nil and UI.gateTextures[1].vertexColor[4]==0,
        "in half a second the passed gate's line is gone")
    assert(UI.gateTextures[2].alpha>=0.55 and UI.gateTextures[2].alpha<=1,"the next gate's line pulses")
    UI.Stop("gates checked")
    for _,id in ipairs({"mirage_raceway","scarlet_cathedral","alterac_valley","orgrimmar_canyon"}) do
        assert(UI.SelectTrack(id),id.." selects")
        assert(UI.gatePost==P.GATE_KIT.posts[P.GATE_STYLES[id].post],id..": its own posts")
        if id=="alterac_valley" then
            -- Where the rule would stand a post over the gorge or on a tower,
            -- on the snow the style names: the bridge's either side of its mouth.
            local stands,named=P.GATE_STYLES.alterac_valley.stands,0
            for index,gate in ipairs(UI.track.gates) do
                local points,stand=UI.gatePostPoints[index],stands[gate.name]
                local x1,y1,x2,y2=P.gatePosts(gate,UI.gatePost)
                for side,rule in ipairs({{x1,y1},{x2,y2}}) do
                    local want=stand and stand[side] or rule
                    if stand and stand[side] then named=named+1 end
                    assert(points[2*side-1]==want[1] and points[2*side]==want[2],
                        "Alterac's "..gate.name.." post "..side.." stands where its style says")
                end
            end
            assert(named==4,"four of Alterac's posts stand on named ground")
        end
    end
    assert(loads(env,GATE_KIT_PATH)==GATE_KIT_LOADS,"the kit is never loaded again")
    for key,value in pairs(counts) do
        assert(env.counts[key]==value,"gates, posts and pools allocate nothing: "..key)
    end
end,nil,nil,true)

-- A refused gate kit: plain faint lines, no posts, pools or band; never retried.
withMock(nil,false,function(env,UI)
    env.textureModes={[GATE_KIT_PATH]="false"}
    env.fire("ADDON_LOADED","AzerothKart")
    local P=env.namespace.Presentation
    UI.Toggle()
    assert(UI.SelectTrack("stormwind_city"),"Stormwind selects without its gates' kit")
    assert(not UI.gateLook and loads(env,GATE_KIT_PATH)==1,"the kit is refused at the first piece")
    local color=UI.gateTextures[1].color
    local tint=P.GATE_STYLES.stormwind_city.tint
    assert(color[1]==tint[1] and color[2]==tint[2] and color[3]==tint[3] and color[4]==P.GATE_LINE.next,
        "the next gate is a plain line in its course's light")
    assert(not UI.gateBand:IsShown(),"no band")
    for _,piece in ipairs(UI.gatePosts) do assert(not piece:IsShown(),"no posts") end
    for _,piece in ipairs(UI.gatePools) do assert(not piece:IsShown(),"no pools") end
    assert(UI.SelectTrack("orgrimmar_canyon") and not UI.gateLook and loads(env,GATE_KIT_PATH)==1,
        "a refused kit is not retried")
end,nil,nil,true)

-- Registered Arathi Basin (version 2): a temporary gate is refused by the
-- chooser, then the available circuit selects with its picture on the flat
-- draw set, no roofs and no guiding arrow (the owner keeps the arrow for
-- Warsong Gulch alone): at the grid nothing points and no gate glows. Only
-- drawn poses; nothing is simulated.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local AK=env.namespace
    local course=AK.Courses.get("arathi_basin")
    UI.Toggle()
    assert(not course.soon and AK.Courses.multiplayer("arathi_basin"),
        "Arathi is available in the production solo and two-peer catalogue")
    course.soon=true
    assert(not UI.SelectTrack("arathi_basin") and UI.trackId~="arathi_basin",
        "a temporarily gated future course is not chosen")
    course.soon=nil
    assert(UI.SelectTrack("arathi_basin") and not UI.track.layered and UI.backgroundPath==course.background
        and not UI.roofs and not UI.guideReady and UI.guideRoute==nil
        and UI.kart.sublevel==0,"the circuit, its picture, the flat draw set, no arrow")
    UI.Start()
    finishCountdown(UI)
    local spawn=UI.track.spawn()
    local pose={}
    for key,value in pairs(UI.state) do pose[key]=value end
    pose.x,pose.y=spawn.x,spawn.y
    UI.state,UI.previousState=pose,pose
    UI.OnUpdate(0)
    assert(not UI.guideArrow.shown and UI.guideFrame==nil and UI.glowGate==nil,
        "at the grid no arrow points and no gate glows")
    UI.Stop("rendering checked")
end,nil,nil,true)

-- Warsong's covers are part of its picture (the ground over each tunnel):
-- refused, the course is refused like a missing background (the shown course
-- and its picture stay), and Start refuses it while its roofs are not loaded.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local AK=env.namespace
    local course=AK.Courses.get("warsong_gulch")
    local mirage=AK.Courses.get("mirage_raceway")
    UI.Toggle()
    for _,failure in ipairs({"false","nil","throws"}) do
        env.textureModes={[course.roofs]=failure}
        local track,state,shown=UI.track,UI.state,UI.mirageBackground
        assert(not UI.SelectTrack("warsong_gulch") and UI.trackId=="mirage_raceway" and UI.track==track
            and UI.state==state and UI.mirageBackground==shown and UI.backgroundPath==mirage.background
            and not UI.roofs and not UI.roofsPath and UI.status.text:find("roofs unavailable",1,true),
            "a refused roof picture refuses Warsong; Mirage stays shown and selected: "..failure)
        for _,piece in ipairs(UI.roofTextures) do assert(not piece:IsShown(),"no roof shows on Mirage: "..failure) end
    end
    env.textureModes={}
    assert(UI.SelectTrack("warsong_gulch") and UI.roofs and UI.roofsPath==course.roofs,
        "with its roof picture loading, Warsong is chosen")
    UI.roofsPath=nil -- as though its roof picture had not loaded
    UI.Start()
    assert(not UI.active and UI.race==nil and UI.status.text:find("scenery unavailable",1,true),
        "Start refuses a two-floor course whose roofs are not loaded (Codex review)")
    env.textureModes={[course.roofs]="false"}
    assert(not UI.SelectTrack("warsong_gulch") and UI.trackId=="warsong_gulch" and not UI.roofs
        and UI.status.text:find("roofs unavailable",1,true),
        "choosing it again retries the roofs; refused, it stays selected and roofless")
    UI.Start()
    assert(not UI.active,"and still cannot start")
    UI.Toggle(); UI.Toggle()
    assert(not UI.roofs and not UI.roofsPath and UI.trackId=="warsong_gulch",
        "reopening the window retries them; still refused, still roofless")
    env.textureModes={}
    UI.Toggle(); UI.Toggle()
    assert(UI.roofs and UI.roofsPath==course.roofs and UI.roofTextures[1].texturePath==course.roofs,
        "reopening once they load restores the roofs")
    UI.Start()
    assert(UI.active,"and the course starts")
    UI.Stop("roofs checked")
    assert(UI.SelectTrack("mirage_raceway"),"back to Mirage")
    -- The multiplayer Ready selects the offered course the same way.
    env.textureModes={[course.roofs]="false"}
    UI.roofsPath=nil
    local _,transport=liveFixture(env,UI,"warsong_gulch")
    local accepted,reason=UI.MultiplayerAction("ready",true)
    assert(not accepted and reason=="track_unavailable" and UI.trackId=="mirage_raceway" and not UI.liveArmed,
        "Ready refuses an offered Warsong whose roofs do not load; Mirage stays")
    env.textureModes={}
    assert(UI.MultiplayerAction("ready",true) and UI.trackId=="warsong_gulch" and UI.roofs and UI.liveArmed,
        "with them loading, Ready selects Warsong with its roofs")
    transport.Stop("roofs checked")
end,nil,nil,true)
originalPrint("test_ui Warsong rendering: roof crops and fades, floor draw sets, dust and the friend by floor, guiding arrow, roof refusal guard PASS (offline mock)")

-- A registered tiled course (Alterac Valley): its first picture in the background texture, the other three
-- in the pooled tiles, each placed over its band of the world and cropped
-- from its own picture as the camera moves; neighbouring tiles meet exactly.
-- A refused tile refuses the course as a missing background does; every
-- other course hides the pool. No physics or race state is written: the
-- poses below are placed only to be drawn.
withMock(nil,false,function(env,UI)
    env.fire("ADDON_LOADED","AzerothKart")
    local AK=env.namespace
    local course=AK.Courses.get("alterac_valley")
    local mirage=AK.Courses.get("mirage_raceway")
    UI.Toggle()
    assert(not course.soon and AK.Courses.multiplayer("alterac_valley"),
        "Alterac Valley is available in the solo and multiplayer catalogue")
    course.soon=true
    assert(not UI.SelectTrack("alterac_valley") and UI.trackId=="mirage_raceway",
        "a temporarily gated Alterac Valley cannot be chosen")
    course.soon=nil
    for _,failure in ipairs({"false","nil","throws"}) do
        env.textureModes={[course.tiles[3].path]=failure}
        local track,state,shown=UI.track,UI.state,UI.mirageBackground
        assert(not UI.SelectTrack("alterac_valley") and UI.trackId=="mirage_raceway" and UI.track==track
            and UI.state==state and UI.mirageBackground==shown and UI.backgroundPath==mirage.background
            and not UI.tiles and not UI.tilesLoaded and UI.status.text:find("background unavailable",1,true),
            "a refused tile refuses Alterac Valley; Mirage stays shown and selected: "..failure)
        for _,piece in ipairs(UI.tileTextures) do assert(not piece:IsShown(),"no tile shows on Mirage: "..failure) end
    end
    env.textureModes={}
    assert(UI.SelectTrack("alterac_valley") and UI.backgroundPath==course.background
        and UI.tiles==course.tiles and UI.tilesLoaded==course.tiles,
        "with its four pictures loading, Alterac Valley is chosen")
    for index=2,4 do
        local piece=UI.tileTextures[index-1]
        assert(piece.texturePath==course.tiles[index].path and piece.layer=="BACKGROUND" and piece.sublevel==0,
            "each further tile in its own pooled background texture: "..index)
    end
    local first=UI.mirageBackground
    assert(first.shown and first.texturePath==course.tiles[1].path and not UI.tileTextures[1].shown
        and not UI.tileTextures[2].shown and not UI.tileTextures[3].shown,
        "at the grid, below Frostwolf Village, only the first tile shows")
    UI.Start()
    finishCountdown(UI)
    local function drawAt(x,y)
        local pose={}
        for key,value in pairs(UI.state) do pose[key]=value end
        pose.x,pose.y,pose.heading=x,y,math.pi/2
        UI.state,UI.previousState=pose,pose
        UI.OnUpdate(0)
    end
    -- Facing north at (1000, 1940): the camera looks 60 ahead, so it shows
    -- y 1840..2160 across the first seam, at y 2048 (312 on the canvas).
    drawAt(1000,1940)
    local second=UI.tileTextures[1]
    assert(first.shown and second.shown and not UI.tileTextures[2].shown and not UI.tileTextures[3].shown,
        "across the first seam the first two tiles show")
    assert(first.point[2]==UI.canvas and first.point[4]==0 and first.point[5]==0 and first.width==800
        and math.abs(first.height-312)<1e-9 and second.point[4]==0 and math.abs(second.point[5]-312)<1e-9
        and second.width==800 and math.abs(second.height-168)<1e-9,
        "the first fills the canvas up to the seam, the second from it")
    local _,_,t1,b1=(table.unpack or unpack)(first.texCoords)
    local _,_,t2,b2=(table.unpack or unpack)(second.texCoords)
    assert(math.abs(t1)<1e-12 and math.abs(b1-(1-1840/2048))<1e-12 and math.abs(t2-(1-112/2048))<1e-12
        and b2==1, "each crops its own picture up to and from the seam")
    drawAt(1000,7100)
    local last=UI.tileTextures[3]
    assert(last.shown and not first.shown and not second.shown and not UI.tileTextures[2].shown
        and last.point[5]==0 and last.height==480,
        "at Dun Baldar the last, half-height band fills the canvas alone")
    UI.Stop("tiles checked")
    -- The HUD reads the real ice query without writing the simulation. Wall
    -- feedback takes precedence even at an ice-covered coordinate.
    local iceX,iceY
    for y=3400,4500,8 do
        for x=100,1900,8 do
            if UI.track.iceAt(x,y) and UI.track.surfaceAt(x,y)=="road" then iceX,iceY=x,y;break end
        end
        if iceX then break end
    end
    assert(iceX,"the real ice mask covers part of the road")
    local icePose={}
    for key,value in pairs(UI.state) do icePose[key]=value end
    icePose.x,icePose.y,icePose.surface=iceX,iceY,"road"
    UI.state,UI.previousState=icePose,icePose
    UI.Stop("ice HUD checked")
    assert(UI.driftHud.text:find("ICE | Reduced grip",1,true)
        and UI.driftHud.text:find("Release to boost",1,true),"the HUD identifies ice and its grip")
    icePose.surface="wall"
    UI.Stop("wall HUD checked")
    assert(UI.driftHud.text:find("Wall | Steer away",1,true) and not UI.driftHud.text:find("ICE",1,true),
        "wall contact takes precedence over ice feedback")
    -- Start refuses a tiled course whose pictures past the first are not loaded.
    UI.tilesLoaded=nil
    UI.Start()
    assert(not UI.active and UI.status.text:find("scenery unavailable",1,true),
        "Start refuses a tiled course whose tiles are not loaded: "..tostring(UI.status.text))
    assert(UI.SelectTrack("mirage_raceway") and not UI.tiles and UI.mirageBackground.shown
        and UI.mirageBackground.width==800 and UI.mirageBackground.height==480
        and UI.mirageBackground.point[4]==0 and UI.mirageBackground.point[5]==0,
        "back on Mirage its picture fills the canvas again")
    for _,piece in ipairs(UI.tileTextures) do assert(not piece:IsShown(),"no tile shows on Mirage") end
    -- The zone runs (Winterspring, Felwood, Mount Hyjal): their pictures are
    -- boxes of the zone side by side as well as one above another, and only
    -- those the camera is over show. What stands over each road (`over`), and
    -- how many trees to a place its canopy shows at least (`trees`): few in
    -- Winterspring's gorge.
    local function near(a,b) return math.abs(a-b)<1e-6 end
    -- The trees whose picture the camera touches, from the north down (what
    -- stands farther south is drawn over what stands behind it), and the
    -- pooled texture each has: the first the first tree's, and so on.
    local function inView(canopy)
        local view=UI.view
        local left,bottom=-view.offsetX/view.scale,-view.offsetY/view.scale
        local right,top=left+800/1.5,bottom+480/1.5
        local list,pieces={},{}
        for number,tree in ipairs(canopy.trees) do
            local cell=canopy.cells[tree[1]]
            local x0,y1=tree[2]-cell.ox,tree[3]+cell.oy
            if x0<right-1e-6 and x0+cell.w>left+1e-6 and y1>bottom+1e-6 and y1-cell.h<top-1e-6 then list[#list+1]=number end
        end
        table.sort(list,function(a,b)
            local ya,yb=canopy.trees[a][3],canopy.trees[b][3]
            if ya~=yb then return ya>yb end
            return a<b
        end)
        for slot,number in ipairs(list) do pieces[number]=UI.canopyTextures[slot] end
        return list,pieces,left,bottom
    end
    local expected={mount_hyjal={over=4,trees=3,whole=10},winterspring={over=10,trees=1.5,whole=2},felwood={over=0,trees=3,whole=10}}
    for _,zone in ipairs({"mount_hyjal","winterspring","felwood"}) do
        local entry=AK.Courses.get(zone)
        local tiles,canopy=entry.tiles,entry.canopy
        assert(#tiles>8 and #tiles<=#UI.tileTextures+1 and #UI.tileTextures==39 and #UI.canopyTextures==24,
            "the pools hold "..zone.."'s "..#tiles.." pictures and its canopy")
        assert(UI.SelectTrack("alterac_valley") and UI.tilesLoaded==course.tiles, "Alterac Valley's four again")
        for _,piece in ipairs(UI.canopyTextures) do
            assert(not piece:IsShown() and piece.layer=="OVERLAY" and piece.sublevel==-1,"no canopy on Alterac Valley")
        end
        assert(UI.kartLayers.kart==0 and not UI.canopy,"a course without a canopy keeps the flat draw layers")
        assert(UI.SelectTrack(zone) and UI.backgroundPath==entry.background and UI.tiles==tiles
            and UI.tilesLoaded==tiles and UI.canopy==canopy, zone.." is chosen with its pictures and its canopy")
        first=UI.mirageBackground     -- the background texture now shown (a course's picture is staged, then swapped in)
        assert(first.texturePath==tiles[1].path,"its first picture is its background")
        for index=2,#tiles do
            assert(UI.tileTextures[index-1].texturePath==tiles[index].path,"picture "..index.." in the pool")
        end
        for _,piece in ipairs(UI.canopyTextures) do assert(piece.texturePath==canopy.path,"the canopy's picture") end
        UI.Start()
        finishCountdown(UI)
        assert(UI.kartLayers.kart==-5 and UI.kart.sublevel==-5,"under a canopy the karts draw below its sublevel")
        -- At places along the road, facing either way: every texel of the window
        -- is a picture's, each texel once, and exactly the pictures under the
        -- camera show; the trees shown are those whose picture the camera
        -- touches, each over its own ground point, one texel to the unit,
        -- those farther south over those behind them.
        local places,trees,whole,faded=0,0,0,0
        local line=AK.Zones[zone].centerline
        for index=16,#line-1,37 do
            drawAt(line[index].x,line[index].y)
            local view=UI.view
            local left,bottom=-view.offsetX/view.scale,-view.offsetY/view.scale
            local right,top=left+800/1.5,bottom+480/1.5
            local area=0
            for number,tile in ipairs(tiles) do
                local piece=number==1 and UI.mirageBackground or UI.tileTextures[number-1]
                local over=tile.x0<right-1e-6 and tile.x1>left+1e-6 and tile.y0<top-1e-6 and tile.y1>bottom+1e-6
                assert(piece:IsShown()==over,"picture "..number.." shows only under the camera")
                if over then
                    area=area+piece.width*piece.height
                    local l,r,t,b=(table.unpack or unpack)(piece.texCoords)
                    assert(near(piece.width/1.5,(r-l)*(tile.x1-tile.x0)) and near(piece.height/1.5,(b-t)*(tile.y1-tile.y0))
                        and near(tile.x0+l*(tile.x1-tile.x0),left+piece.point[4]/1.5)
                        and near(tile.y0+(1-b)*(tile.y1-tile.y0),bottom+piece.point[5]/1.5),
                        "picture "..number.." is cropped to what of it shows, in its place")
                end
            end
            assert(math.abs(area-800*480)<1e-3,"the pictures fill the window, none over another: "..area)
            local wanted,pieces=inView(canopy)
            assert(#wanted<=#UI.canopyTextures,"the pool holds every tree in view")
            for _,number in ipairs(wanted) do
                local tree,piece=canopy.trees[number],pieces[number]
                local cell=canopy.cells[tree[1]]
                local x0,y1=tree[2]-cell.ox,tree[3]+cell.oy
                assert(piece:IsShown(),"tree "..number.." shows")
                local l,r,t,b=(table.unpack or unpack)(piece.texCoords)
                assert(near(left+piece.point[4]/1.5-x0,l*canopy.width-cell.x)
                    and near(y1-bottom-(piece.point[5]+piece.height)/1.5,t*canopy.height-cell.y)
                    and near(piece.width/1.5,(r-l)*canopy.width) and near(piece.height/1.5,(b-t)*canopy.height),
                    "tree "..number.." is drawn over its own ground point from its kind's cell")
                assert(piece.alpha==AK.Presentation.canopyAlpha(canopy,tree,line[index].x,line[index].y),"at its opacity")
                if piece.alpha==1 then whole=whole+1 else faded=faded+1 end
            end
            for slot,piece in ipairs(UI.canopyTextures) do
                assert(piece:IsShown()==(slot<=#wanted),"and no other tree does: texture "..slot.." of "..#wanted)
            end
            places,trees=places+1,trees+#wanted
        end
        assert(places>=18 and trees>=expected[zone].trees*places and whole>expected[zone].whole*faded,
            ("down %s's road %d trees at %d places, %d of them faded"):format(zone,trees,places,faded))
        do
            -- What spans the road (Mount Hyjal's tunnel mouth, rock arch and
            -- two roots; Winterspring's banner, arches, spine and the rock over
            -- its five tunnels) is whole as the kart comes to it and lets the
            -- kart be seen under it.
            local over={}
            for number,tree in ipairs(canopy.trees) do
                if UI.track.surfaceAt(tree[2],tree[3])=="road" then over[#over+1]=number end
            end
            assert(#over==expected[zone].over,zone..": "..#over.." things over the road")
            for _,number in ipairs(over) do
                local tree=canopy.trees[number]
                local cell=canopy.cells[tree[1]]
                local function drawn(y)
                    drawAt(tree[2],y)
                    local _,pieces=inView(canopy)
                    assert(pieces[number]:IsShown(),"what stands over the road shows")
                    return pieces[number].alpha
                end
                local under=drawn(tree[3]+cell.oy-cell.h/2)
                assert(math.abs(under-AK.Presentation.CANOPY_FADED)<0.05,"under it the kart shows: "..under)
                assert(drawn(tree[3]+cell.oy-cell.h-40)==1,"and from the road south of it, it is whole")
                assert(drawn(tree[3]+cell.oy+40)==1,"and from the road north of it")
            end
        end
        UI.Stop(zone.."'s scenery checked")
    end
    local felwood=AK.Courses.get("felwood")
    local tiles,canopy=felwood.tiles,felwood.canopy
    UI.Start()
    finishCountdown(UI)
    -- Under a tree's crown it fades to let the kart be seen; clear of it, it is whole again.
    local under=canopy.trees[40]
    local cell=canopy.cells[under[1]]
    drawAt(under[2]-cell.ox+cell.w/2,under[3]+cell.oy-cell.h/2)
    local _,pieces=inView(canopy)
    assert(pieces[40]:IsShown() and math.abs(pieces[40].alpha-AK.Presentation.CANOPY_FADED)<1e-9,"a crown over the kart fades")
    UI.Stop("Felwood's scenery checked")
    -- One of its pictures, or its canopy's, refused when it has to be loaded
    -- again (the pool holding Alterac Valley's in between): Felwood is
    -- refused, as Alterac was.
    assert(UI.SelectTrack("mirage_raceway") and UI.tilesLoaded==tiles and not UI.canopy
        and UI.kart.sublevel==0,"on Mirage the kart is back at its own sublevel")
    for _,other in ipairs(UI.canopyTextures) do assert(not other:IsShown(),"no tree shows on Mirage") end
    for _,refused in ipairs({tiles[2].path,tiles[#tiles].path,canopy.path}) do
        assert(UI.SelectTrack("felwood") and UI.SelectTrack("alterac_valley") and UI.SelectTrack("mirage_raceway")
            and UI.tilesLoaded==course.tiles)
        env.textureModes={[refused]="false"}
        assert(not UI.SelectTrack("felwood") and UI.trackId=="mirage_raceway" and not UI.tiles and not UI.tilesLoaded
            and not UI.canopy and UI.status.text:find("background unavailable",1,true),"refused: "..refused)
        for _,other in ipairs(UI.tileTextures) do assert(not other:IsShown(),"no tile shows after the refusal") end
        for _,other in ipairs(UI.canopyTextures) do assert(not other:IsShown(),"no tree shows after the refusal") end
        env.textureModes={}
    end
    assert(UI.SelectTrack("felwood") and UI.SelectTrack("alterac_valley") and UI.tilesLoaded==course.tiles
        and UI.tileTextures[1].texturePath==course.tiles[2].path and not UI.canopy,
        "and back to Alterac Valley its own four are loaded again")
    assert(UI.SelectTrack("mirage_raceway"))
end,nil,nil,true)
originalPrint("test_ui tiled scenery: Alterac Valley's bands and the zone runs' boxes placed and cropped, the canopy and the arches over the karts and its fade, refusal guards PASS (offline mock)")
