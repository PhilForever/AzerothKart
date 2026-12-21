-- Azeroth Kart's minimap button: a kart inside the client's own round
-- minimap ring, on the minimap's rim. Left-click opens or closes the window
-- (as /azkart does), right-click opens Settings, and a drag moves the button
-- round the rim. It shows until Settings' "Minimap button" check turns it
-- off; that choice and the button's place are saved with the other
-- preferences (Menu.lua: minimap, minimapAngle).
--
-- The kart is Assets/UI/MinimapIcon.tga (scripts/build_minimap_icon.py).
-- Nothing runs per frame except while the button is being dragged.
local _, AK = ...
assert(type(AK) == "table", "addon namespace required")

local MinimapButton = {}
AK.MinimapButton = MinimapButton

MinimapButton.ICON = "Interface\\AddOns\\AzerothKart\\Assets\\UI\\MinimapIcon.tga"
-- The client's own minimap button art, by file ID (an ID never changes
-- between builds), as minimap buttons commonly use it. All three are in the
-- 1.60.1 client's files.
MinimapButton.RING = 136430 -- Interface\Minimap\MiniMap-TrackingBorder: the gold ring
MinimapButton.DISC = 136467 -- Interface\Minimap\UI-Minimap-Background: the dark disc
MinimapButton.GLOW = 136477 -- Interface\Minimap\UI-Minimap-ZoomButton-Highlight: the hover glow
MinimapButton.DEFAULT_ANGLE = 200 -- degrees anticlockwise from the minimap's right: left, a little low
MinimapButton.RIM = 5             -- the button's centre sits this far outside the minimap's edge

local atan2 = math.atan2 or math.atan -- the client's Lua 5.1 has atan2; Lua 5.3+ takes atan(y, x)

-- Whether a quarter of the minimap is round (else that corner is square)
-- for the shape GetMinimapShape names. The client's own minimap is round;
-- minimap addons define GetMinimapShape: "SQUARE", "CORNER-X" (only that
-- corner round), "SIDE-X" (the two quarters on that side round) and
-- "TRICORNER-X" (all but the corner opposite X round).
function MinimapButton.RoundQuarter(shape, top, left)
    if shape == "SQUARE" then return false end
    local kind, where = tostring(shape):match("^(%u+)%-(%u+)$")
    local vertical, horizontal = top and "TOP" or "BOTTOM", left and "LEFT" or "RIGHT"
    if kind == "CORNER" then return where == vertical .. horizontal end
    if kind == "SIDE" then return where == vertical or where == horizontal end
    if kind == "TRICORNER" then return where ~= (top and "BOTTOM" or "TOP") .. (left and "RIGHT" or "LEFT") end
    return true
end

-- The button's offset from the minimap's centre for an angle (degrees
-- anticlockwise from the right) on a minimap of that size and shape: on the
-- rim of a round quarter, on the edge of a square one.
function MinimapButton.Offset(angle, width, height, shape)
    local radians = math.rad(angle)
    local x, y = math.cos(radians), math.sin(radians)
    if not MinimapButton.RoundQuarter(shape, y > 0, x < 0) then
        local reach = math.max(math.abs(x), math.abs(y))
        x, y = x / reach, y / reach
    end
    return x * (width / 2 + MinimapButton.RIM), y * (height / 2 + MinimapButton.RIM)
end

local function minimapShape()
    if type(GetMinimapShape) ~= "function" then return "ROUND" end
    local ok, shape = pcall(GetMinimapShape)
    return ok and shape or "ROUND"
end

local function place(button)
    local x, y = MinimapButton.Offset(MinimapButton.angle, Minimap:GetWidth(), Minimap:GetHeight(), minimapShape())
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

-- Puts the button at its angle on the minimap's rim.
function MinimapButton.Place()
    if MinimapButton.button then place(MinimapButton.button) end
end

-- The cursor's angle round the minimap's centre, or nil while the minimap
-- has no place on the screen.
local function cursorAngle()
    local centreX, centreY = Minimap:GetCenter()
    if not centreX then return nil end
    local scale = Minimap:GetEffectiveScale()
    local cursorX, cursorY = GetCursorPosition()
    return math.deg(atan2(cursorY / scale - centreY, cursorX / scale - centreX)) % 360
end

local function follow()
    local angle = cursorAngle()
    if not angle then return end
    MinimapButton.angle = angle
    MinimapButton.Place()
end

-- Right-click: the window on Settings. Menu.Show never puts a menu over a
-- race in progress (the window just shows), and in a party room it keeps the
-- room's screen.
function MinimapButton.OpenSettings()
    local UI = AK.UI
    UI.Create()
    if not UI.window:IsShown() then UI.window:Show() end
    if AK.Menu then AK.Menu.Show("settings") end
end

function MinimapButton.OnClick(_, mouseButton)
    if mouseButton == "RightButton" then MinimapButton.OpenSettings() else AK.UI.Toggle() end
end

local function showTooltip(button)
    if MinimapButton.dragging or not GameTooltip then return end
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText("Azeroth Kart", 1, 0.82, 0)
    GameTooltip:AddLine("Click to open or close.", 1, 1, 1)
    GameTooltip:AddLine("Right-click for Settings.", 1, 1, 1)
    GameTooltip:AddLine("Drag to move it round the minimap.", 1, 1, 1)
    GameTooltip:Show()
end

local function hideTooltip()
    if GameTooltip then GameTooltip:Hide() end
end

-- The kart sits a texel lower and to the right while the button is held.
local function press(down)
    local offset = down and 8 or 7
    MinimapButton.icon:SetPoint("TOPLEFT", offset, -offset)
end

local function setShown(button, shown)
    if shown then
        place(button)
        button:Show()
    else
        button:Hide()
    end
end

function MinimapButton.SetShown(shown)
    if MinimapButton.button then setShown(MinimapButton.button, shown) end
end

local function build(button, prefs)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture(MinimapButton.GLOW)
    local disc = button:CreateTexture(nil, "BACKGROUND")
    disc:SetSize(20, 20)
    disc:SetTexture(MinimapButton.DISC)
    disc:SetPoint("TOPLEFT", 6, -6)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetTexture(MinimapButton.ICON)
    icon:SetPoint("TOPLEFT", 7, -7)
    MinimapButton.icon = icon
    local ring = button:CreateTexture(nil, "OVERLAY")
    ring:SetSize(53, 53)
    ring:SetTexture(MinimapButton.RING)
    ring:SetPoint("TOPLEFT")
    button:SetScript("OnClick", MinimapButton.OnClick)
    button:SetScript("OnEnter", showTooltip)
    button:SetScript("OnLeave", hideTooltip)
    button:SetScript("OnMouseDown", function() press(true) end)
    button:SetScript("OnMouseUp", function() press(false) end)
    button:SetScript("OnDragStart", function(self)
        MinimapButton.dragging = true
        self:LockHighlight()
        hideTooltip()
        self:SetScript("OnUpdate", follow)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        MinimapButton.dragging = false
        self:UnlockHighlight()
        press(false)
        follow()
        if AK.Menu and AK.Menu.SetMinimapAngle then AK.Menu.SetMinimapAngle(MinimapButton.angle) end
    end)
    -- Minimap addons may reshape the minimap after this addon loads: the
    -- button finds its place again at the end of every loading screen.
    button:RegisterEvent("PLAYER_ENTERING_WORLD")
    button:SetScript("OnEvent", MinimapButton.Place)
    setShown(button, prefs.minimap ~= false)
end

-- Made once at load from the saved preferences (nil: the defaults). With no
-- minimap to sit on (a test or a stripped interface) there is no button; a
-- button that cannot be built is hidden, the error goes to the caller, and
-- MinimapButton.button stays nil, so the Settings check changes only the
-- saved choice.
function MinimapButton.Create(prefs)
    if MinimapButton.button then return MinimapButton.button end
    if type(Minimap) ~= "table" or type(CreateFrame) ~= "function" then return nil end
    prefs = type(prefs) == "table" and prefs or {}
    MinimapButton.angle = type(prefs.minimapAngle) == "number" and prefs.minimapAngle or MinimapButton.DEFAULT_ANGLE
    local button = CreateFrame("Button", "AzerothKartMinimapButton", Minimap)
    local ok, err = pcall(build, button, prefs)
    if not ok then
        pcall(button.Hide, button)
        error(err, 0)
    end
    MinimapButton.button = button
    return button
end

return MinimapButton
