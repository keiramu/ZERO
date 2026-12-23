-- ZERO | Switchable edition. Each layout is a regular Luau function.
local styles = {"Classic","Graphite","Monolith","Vanguard"}
local menus = {}
function menus.Classic(styles, index, launch, saved)
-- ZERO | CLASSIC

local MarketplaceService = game:GetService("MarketplaceService")
local cachedGameName
local inputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local mouse = localPlayer:GetMouse()

local Settings = {
    Speed_Enabled = false,
    SpeedMultiplier = 15,
    SpeedToggle = Enum.KeyCode.V,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    SuperJump = true,
    SuperJumpPower = 400,
    SuperJumpCooldown = 0.1,
    IncludeAccessories = true,
    ThroughWalls = true,
    HighlightFilter = "All", -- All, Target, Friendly, Unassigned, None

    -- ZERO / combat
    Enabled = false,
    Smoothing = 0.15, -- fraction of remaining distance per frame
    AimKey = Enum.UserInputType.MouseButton2,
    LockMode = "Mouse aim", -- Mouse aim or Camlock

    -- Target selection
    PrioritiseClosest = false,
    TargetPlayers = true,
    HealthCheck = true,
    VisibleCheck = false,
    StickyAim = true,
    StickyTime = 0.5,
    TeamCheck = false,
    AimPart = "Head",

    ShowESP = false,
    ESPDistanceCheck = false,
    ESPDistance = 400,
    NameESP = false,
    SnapLines = false,
    BoxESP = false,
    TargetLine = false,
    TargetLineColour = nil,
    NameMode = "Display Name",
    TargetColour = Color3.fromRGB(255, 60, 60),
    FriendlyColour = Color3.fromRGB(60, 255, 120),
    NormalColour = Color3.fromRGB(135, 85, 232),
    NameColour = Color3.new(1, 1, 1),


    VisualFOV = 200,
    showFov = false,
    preview = false,


    MenuKey = Enum.KeyCode.F4,
    showKeys = true,
    LogoStyle = "02",
    showGame = false,
    menutitle = "",
    menudomain = "",
    domainaccent = Color3.fromRGB(135, 85, 232),
    menuaccent = Color3.fromRGB(135, 85, 232),
    CustomCursor = false,
    CursorColour = Color3.new(1, 1, 1),
}

local Theme = {
    DefaultTitle = "ZERO",
    DefaultDomain = "",

    DisabledColour = Color3.fromRGB(233, 0, 0),
}

local presets = saved and saved.presets or {}
local configFlag = "selected_config"
local listRoles = saved and saved.roles or {}
local selectedPlayer
local searchBox, roster, countLabel, selectionLabel, avatarPreview, teleportButton, spectateButton
local watching = nil
local avatarUserId
local hooks = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(hooks, connection)
    return connection
end
local library = {
    flags = Settings,
    options = {},
    tabs = {},
    tabbuttons = {},
    toInvis = {},
    scrolling = false,
    colorpicking = false,
    multiZindex = 200,
    libColor = Settings.menuaccent,
    disabledcolor = Theme.DisabledColour,
    blacklisted = {
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.UserInputType.MouseMovement,
    },
}
local flags = library.flags
local actions = {}
local bindings = {}
local defaultKeys = {
    Speed_Enabled = Settings.SpeedToggle,
    Fly = Enum.KeyCode.F,
    Noclip = Enum.KeyCode.N,
    Enabled = Settings.AimKey,
    ShowESP = Enum.KeyCode.H,
}
local currentPopup, listening
local popup, popupTitle, blocker
local keyLabels = {}
local function keyName(key)
    if not key then
        return "Unbound"
    end
    if key == Enum.UserInputType.MouseButton2 then
        return "RMB"
    end
    if key == Enum.UserInputType.MouseButton3 then
        return "MMB"
    end
    return key.Name
end


local playerGui = localPlayer:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("ZERO_RE_UI")
if previous then
    previous:Destroy()
end

local menu = Instance.new("ScreenGui")
menu.Name = "ZERO_RE_UI"
menu.ResetOnSpawn = false
menu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menu.Parent = playerGui

local function make(class, parent, name, x, y, w, h)
    local item = Instance.new(class)
    item.Name = name
    item.Position = UDim2.fromOffset(x, y)
    item.Size = UDim2.fromOffset(w, h)
    item.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
    item.BorderSizePixel = 0
    if item:IsA("TextLabel") or item:IsA("TextButton") then
        item.Text = ""
        item.Font = Enum.Font.Code
        item.TextSize = 14
        item.TextColor3 = Color3.fromRGB(235, 235, 240)
    end
    item.Parent = parent
    return item
end
blocker = make("Frame", menu, "ContextLayer", 0, 0, 0, 0)
blocker.Size = UDim2.fromScale(1, 1)
blocker.ZIndex = 500
blocker.BackgroundTransparency = 1
blocker.Visible = false
local outside = make("TextButton", blocker, "Dismiss", 0, 0, 0, 0)
outside.Size = UDim2.fromScale(1, 1)
outside.BackgroundTransparency = 1
outside.Text = ""
popup = make("Frame", blocker, "ToggleSettings", 0, 0, 260, 110)
popup.Active = true
popup.ZIndex = 2
local popupStroke = Instance.new("UIStroke", popup)
popupStroke.LineJoinMode = Enum.LineJoinMode.Miter
popup.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
popup.BorderSizePixel = 2
popup.BorderColor3 = Color3.fromRGB(50, 50, 50)
popupStroke.Color = Color3.new(0, 0, 0)
local popupAccent = make("Frame", popup, "Accent", 0, 0, 260, 1)
popupAccent.BackgroundColor3 = Settings.menuaccent
popupTitle = make("TextLabel", popup, "Title", 12, 7, 205, 24)
popupTitle.TextXAlignment = Enum.TextXAlignment.Left
popupTitle.BackgroundTransparency = 1
popupTitle.TextSize = 13
popupTitle.TextColor3 = Color3.new(1, 1, 1)
popupTitle.TextStrokeTransparency = 0

local menuFrame = make("Frame", menu, "bg", 0, 0, 478, 440)
menuFrame.Position = UDim2.new(0.5, -239, 0.5, -220)
menuFrame.Active = true
local heading = make("TextLabel", menuFrame, "pre", 8, 0, 462, 32)
heading.RichText = true
heading.Active = false
heading.Font = Enum.Font.BuilderSansBold
heading.TextSize = 17
heading.TextColor3 = Color3.fromRGB(248, 248, 252)
heading.TextTruncate = Enum.TextTruncate.AtEnd
heading.Size = UDim2.fromOffset(462, 26)

-- Share one animation clock across the title and corner lights. The accent layers use the menu's colour handler.
do
    local line = make("Frame", heading, "TitleUnderline", 231, 27, 64, 1)
    line.AnchorPoint = Vector2.new(0.5, 0)
    line.BackgroundTransparency = 1
    local function fitTitle()
        line.Size = UDim2.fromOffset(math.clamp(math.ceil(heading.TextBounds.X) + 18, 64, 450), 1)
    end
    connect(heading:GetPropertyChangedSignal("TextBounds"), fitTitle)
    fitTitle()

    local moving = {}
    local function layer(track, height, opacity, travel, highlight)
        local band = make("Frame", track, highlight and "Gleam" or "accent", 0, 0, 0, height)
        band.Size = UDim2.new(1, 0, 0, height)
        band.Position = UDim2.fromOffset(0, (1 - height) / 2)
        band.BackgroundColor3 = highlight and Color3.new(1, 1, 1) or library.libColor
        band.BackgroundTransparency = 1 - opacity
        local fade = Instance.new("UIGradient", band)
        local spread = travel and 0.24 or 0.5
        fade.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5 - spread * 0.96, travel and 1 or 0.88),
            NumberSequenceKeypoint.new(0.5 - spread * 0.55, travel and 0.62 or 0.08),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(0.5 + spread * 0.55, travel and 0.62 or 0.08),
            NumberSequenceKeypoint.new(0.5 + spread * 0.96, travel and 1 or 0.88),
            NumberSequenceKeypoint.new(1, 1),
        })
        if travel then
            table.insert(moving, fade)
        elseif track ~= line then
            -- Keep both arms bright at the join and taper towards the tips.
            fade.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.4, 0.12),
                NumberSequenceKeypoint.new(0.8, 0.66),
                NumberSequenceKeypoint.new(1, 1),
            })
        end
    end
    local function illuminate(track)
        layer(track, 7, 0.055, false)
        layer(track, 3, 0.18, false)
        layer(track, 1, 0.92, false)
        layer(track, 9, 0.10, true)
        layer(track, 5, 0.24, true)
        layer(track, 1, 0.76, true, true)
    end
    illuminate(line)

    -- Rotate each arm around its centre so the local sweep travels outwards.
    local function cornerArm(edge, vertical)
        local direction = edge == 0 and 1 or -1
        local length = 72
        local mid = direction * length / 2
        local inset = direction * 0.5
        local arm = make("Frame", menuFrame, "CornerGlow", 0, 0, length, 1)
        arm.BackgroundTransparency = 1
        arm.AnchorPoint = Vector2.new(0.5, 0.5)
        arm.Position = UDim2.new(edge, vertical and inset or mid, edge, vertical and mid or inset)
        arm.Rotation = edge * 180 + (vertical and 90 or 0)
        arm.ZIndex = 5
        illuminate(arm)
    end
    for edge = 0, 1 do
        cornerArm(edge, false)
        cornerArm(edge, true)
    end

    local phase = 0
    connect(runService.RenderStepped, function(dt)
        if not menu.Enabled or not menuFrame.Visible then return end
        phase = (phase + dt * 2 * math.pi / 3.6) % (2 * math.pi)
        local offset = Vector2.new(0.29 * math.sin(phase), 0)
        for _, fade in ipairs(moving) do fade.Offset = offset end
    end)
end
local status = make("TextLabel", menuFrame, "status", 6, 410, 466, 26)
local tabviewer = make("Frame", menuFrame, "tabs", 9, 32, 460, 26)
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = tabviewer
local buttonTemplate = make("TextButton", nil, "button", 0, 0, 92, 26)
buttonTemplate.AutoButtonColor = false
buttonTemplate.BackgroundTransparency = 1
make("TextLabel", buttonTemplate, "Caption", 0, 0, 92, 24).TextColor3 =
    Color3.fromRGB(144, 144, 144)
make("Frame", buttonTemplate, "element", 0, 24, 92, 2).Visible = false
local tabholder = make("Frame", menuFrame, "pages", 12, 74, 454, 334)
local pageTemplate = make("Frame", nil, "tab", 0, 0, 454, 334)
for i, side in ipairs({ "left", "right" }) do
    local column = make("Frame", pageTemplate, side, 5 + (i - 1) * 229, 0, 215, 334)
    local stack = Instance.new("UIListLayout")
    stack.SortOrder = Enum.SortOrder.LayoutOrder
    stack.Padding = UDim.new(0, 16)
    stack.Parent = column
end


-- Header marks and control feedback share one clock and no external assets.
do
    local white = Color3.new(1, 1, 1)
    local tau = 2 * math.pi
    local function canvas(name)
        local f = make("Frame", menuFrame, name, 39, 6, 32, 24)
        f.BackgroundTransparency = 1
        f.ZIndex = 4
        return f
    end
    local flow, orbit = canvas("Split02"), canvas("Orbit02B")
    local function bar(parent, x, y, width, height, angle)
        local f = make("Frame", parent, "Ink", x, y, width, height)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Rotation = angle or 0
        f.BackgroundColor3 = library.libColor
        return f
    end
    local strips = {}
    -- Split Z, mirrored across the centre with a two-pixel gap.
    for y = 0, 17 do
        if y < 8 or y > 9 then
            local upper = y < 8
            local row = upper and y or 17 - y
            local x, width = 27 - 1.5*row, 5
            if row < 3 then x, width = 18.5 - 0.5*row, 19 end
            local ink = bar(flow, upper and x or 32-x, 3.5+y, width, 1)
            table.insert(strips, {ink, y/17, upper and 1 or 0})
        end
    end
    local function point(a)
        local x, y = 15 * math.cos(a), 9 * math.sin(a)
        return 16 + x*0.94 + y*0.342, 12 - x*0.342 + y*0.94
    end
    for i = 0, 39 do
        if i % 20 ~= 16 then
            local x, y = point(i*tau/40)
            local u, v = point((i+1)*tau/40)
            local arc = bar(orbit, (x+u)/2, (y+v)/2,
                math.sqrt((u-x)^2 + (v-y)^2) + 0.45, 1, math.deg(math.atan2(v-y, u-x)))
            arc.Name = "accent"
            arc.BackgroundTransparency = 0.2
        end
    end
    bar(orbit, 17, 7, 13, 2).Name = "accent"
    bar(orbit, 16, 12, 16, 2.6, -40).Name = "accent"
    bar(orbit, 15, 17, 13, 2).Name = "accent"
    -- Layer short tangent strokes into a travelling ribbon of light.
    local ribbon = {}
    for i = -4, 6 do
        local falloff = math.exp(-0.105*i*i)
        local segment = {lag = i*0.105, weight = falloff}
        for n, thickness in ipairs({6, 3, 1}) do
            local ink = bar(orbit, 0, 0, 3, thickness)
            ink.ZIndex = 2 + n
            ink.BackgroundTransparency = 1 - falloff * ({0.085, 0.28, 0.95})[n]
            segment[n] = ink
        end
        table.insert(ribbon, segment)
    end
    local elapsed, lastPass, lastTint = 0, nil, nil
    function actions.logoStyle(style)
        flow.Visible = style ~= "02B"
        orbit.Visible = not flow.Visible
        elapsed, lastPass, lastTint = 0, nil, nil
    end
    actions.logoStyle(flags.LogoStyle)
    local function animateMark(dt)
        elapsed = elapsed + dt
        if orbit.Visible then
            local angle = elapsed * tau / 3.6
            for _, segment in ipairs(ribbon) do
                local a = angle - segment.lag
                local x,y = point(a)
                local u,v = point(a + 0.01)
                local pos = UDim2.fromOffset(x,y)
                local rotation = math.deg(math.atan2(v-y,u-x))
                for n = 1,3 do
                    local ink = segment[n]
                    ink.Position, ink.Rotation = pos, rotation
                    if lastTint ~= library.libColor then
                        ink.BackgroundColor3 = n == 3 and library.libColor:Lerp(white,0.87*segment.weight) or library.libColor
                    end
                end
            end
            lastTint = library.libColor
            return
        end
        -- A soft wave moves from the white cap to the coloured foot, then rests.
        local pass = math.min(1.3, (elapsed % 4.8) * 1.35 - 0.3)
        local tint = library.libColor
        if pass == lastPass and tint == lastTint then return end
        lastPass, lastTint = pass, tint
        for _, strip in ipairs(strips) do
            local d = math.min(1, math.abs(strip[2] - pass) / 0.30)
            local shine = 0.39 * (1 + math.cos(d * math.pi))
            strip[1].BackgroundColor3 = tint:Lerp(white, strip[3] + (1-strip[3])*shine)
        end
    end

    -- Reuse a single non-interactive overlay. Never modify the slider fill.
    local wash = make("Frame", menu, "HoverLight", 0, 0, 1, 1)
    wash.Visible = false
    wash.Active = false
    wash.ZIndex = 510
    local edge = Instance.new("UIStroke", wash)
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    local aura = make("Frame", wash, "SoftEdge", 0, 0, 1, 1)
    aura.Size = UDim2.fromScale(1, 1)
    aura.BackgroundTransparency = 1
    local soft = Instance.new("UIStroke", aura)
    soft.LineJoinMode = Enum.LineJoinMode.Miter
    soft.Thickness = 3
    local target, age, strength = nil, 0, 0
    local function watch(control)
        if not (control:IsA("GuiButton") or control:IsA("TextBox")) then return end
        if control:IsDescendantOf(tabviewer) or control == outside then return end
        control.MouseEnter:Connect(function()
            if blocker.Visible and not control:IsDescendantOf(popup) then return end
            target, age, strength = control, 0, 0
        end)
        control.MouseLeave:Connect(function()
            if target == control then target = nil end
        end)
    end
    for _, root in ipairs({tabholder, popup}) do
        connect(root.DescendantAdded, watch)
    end
    local function visible(item)
        if not item:IsDescendantOf(menu) then return false end
        if blocker.Visible and not item:IsDescendantOf(popup) then return false end
        while item ~= menu do
            if item:IsA("GuiObject") and not item.Visible then return false end
            item = item.Parent
        end
        return true
    end
    connect(runService.RenderStepped, function(dt)
        if not menu.Enabled or not menuFrame.Visible then
            wash.Visible, target, strength = false, nil, 0
            return
        end
        animateMark(dt)
        if target and not visible(target) then target = nil end
        if target then
            local pos = target.AbsolutePosition - menuFrame.AbsolutePosition
            local size = target.AbsoluteSize
            wash.Position = menuFrame.Position + UDim2.fromOffset(pos.X, pos.Y)
            wash.Size = UDim2.fromOffset(size.X, size.Y)
            strength = math.min(1, strength + dt*8)
        elseif strength > 0 then
            strength = math.max(0, strength - dt*6)
        else
            return
        end
        age = age + dt
        local pulse = strength * (0.72 + 0.28 * math.cos((age - 0.15)*tau/1.65))
        wash.Visible = strength > 0
        wash.BackgroundColor3 = library.libColor
        edge.Color, soft.Color = library.libColor, library.libColor
        wash.BackgroundTransparency = 1 - 0.15*pulse
        edge.Transparency = 1 - 0.87*pulse
        soft.Transparency = 1 - 0.19*pulse
    end)
end

local function buildControls()
    local main = library:addTab("Combat")
    local visuals = library:addTab("Visuals")
    local options = library:addTab("Options")
    local keys = library:addTab("Keybinds")
    local people = library:addTab("Players")
    local config = options

    library.tabs[saved and 3 or 1].Visible = true
    library.tabbuttons[saved and 3 or 1].element.Visible = true
    library.tabbuttons[saved and 3 or 1].Caption.TextColor3 = Color3.new(1, 1, 1)

    local controls = main:createGroup("left", "Target selection")
    controls:addToggle({ text = "Aimbot", flag = "Enabled" })
    controls:addToggle({ text = "Aimbot on Players", flag = "TargetPlayers" })
    controls:addToggle({ text = "Health Check", flag = "HealthCheck" })
    controls:addToggle({ text = "Visible Check", flag = "VisibleCheck" })
    controls:addToggle({ text = "Sticky Aim", flag = "StickyAim" })
    controls:addToggle({ text = "Team Check", flag = "TeamCheck" })
    controls:addToggle({ text = "Prioritise Closest Enemy", flag = "PrioritiseClosest" })
    controls:addSlider(
        { text = "FOV radius", flag = "VisualFOV", min = 10, max = 600, value = Settings.VisualFOV },
        " px"
    )
    controls:addSlider({
        text = "Smoothing",
        flag = "Smoothing",
        min = 0.01,
        max = 1,
        step = 0.01,
        value = Settings.Smoothing,
    })
    controls:addChoice("Aim part", "AimPart", { "Head", "HumanoidRootPart" })

    local preview = main:createGroup("right", "Preview")
    preview:addToggle({ text = "Show FOV", flag = "showFov" })
    preview:addToggle({ text = "Target Snap Line", flag = "TargetLine" })
    preview:addToggle({ text = "Show target name", flag = "preview" })

    local characterPanel = main:createGroup("right", "Character")
    characterPanel:addToggle({
        text = "Speed",
        flag = "Speed_Enabled",
        callback = actions.updateSpeed,
    })
    characterPanel:addSlider({
        text = "Multiplier",
        flag = "SpeedMultiplier",
        min = 1,
        max = 35,
        value = Settings.SpeedMultiplier,
        callback = actions.updateSpeed,
    }, "x")

    characterPanel:addToggle({ text = "Fly", flag = "Fly" })
    characterPanel:addSlider(
        { text = "Flight speed", flag = "FlySpeed", min = 5, max = 200, value = Settings.FlySpeed },
        " st/s"
    )
    characterPanel:addToggle({ text = "Noclip", flag = "Noclip" })
    characterPanel:addToggle({ text = "Super Jump [B]", flag = "SuperJump" })

    local names = visuals:createGroup("left", "Player highlights")
    names:addToggle({ text = "Player Highlights", flag = "ShowESP" })
    names:addToggle({ text = "Name ESP", flag = "NameESP" })
    names:addToggle({ text = "Snap Lines", flag = "SnapLines" })
    names:addToggle({ text = "Box ESP", flag = "BoxESP" })
    names:addToggle({ text = "Distance Check", flag = "ESPDistanceCheck" })
    names:addSlider(
        { text = "ESP Distance", flag = "ESPDistance", min = 1, max = 2000, step = 1, value = Settings.ESPDistance },
        " studs"
    )
    names:addChoice("Names", "NameMode", { "Username", "Display Name", "Both" })
    local colours = visuals:createGroup("right", "Colours")
    for _, pair in ipairs({
        { "Target", "TargetColour" },
        { "Friendly", "FriendlyColour" },
        { "Normal", "NormalColour" },
        { "Name", "NameColour" },
    }) do
        colours:addColorpicker({
            text = pair[1],
            flag = pair[2],
            color = Settings[pair[2]],
            ontop = true,
        })
    end

    local shortcuts = keys:createGroup("left", "Click to cycle")
    shortcuts:addChoice("Menu", "MenuKey", {
        Enum.KeyCode.F4,
        Enum.KeyCode.F5,
        Enum.KeyCode.F6,
        Enum.KeyCode.Insert,
        Enum.KeyCode.Home,
        Enum.KeyCode.RightShift,
    }, actions.refreshHint)
    for _, id in ipairs({ "Enabled", "ShowESP", "Speed_Enabled", "Fly", "Noclip" }) do
        keyLabels[id] = shortcuts:addButton({
            text = bindings[id].title,
            callback = function()
                actions.openPopup(id)
            end,
        })
        bindings[id].draw()
    end

    local other = keys:createGroup("right", "Status")
    other:addToggle({ text = "Show Keybinds", flag = "showKeys", callback = actions.showKeys })

    local page = library.tabs[5]
    countLabel = make("TextLabel", page.left, "Count", 0, 0, 215, 22)
    page.left:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
    searchBox = make("TextBox", page.left, "PlayerSearch", 0,0,209,24)
    searchBox.LayoutOrder = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Font = Enum.Font.Code
    searchBox.TextSize = 13
    searchBox.TextColor3 = Color3.new(1,1,1)
    searchBox.PlaceholderText = "Search name or user ID"
    searchBox.PlaceholderColor3 = Color3.fromRGB(165,165,175)
    searchBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
    searchBox.BorderSizePixel = 1
    searchBox.BorderColor3 = Color3.fromRGB(60,60,60)
    roster = make("ScrollingFrame", page.left, "Roster", 0, 0, 215, 276)
    roster.LayoutOrder = 2
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        actions.filterRoster()
        roster.CanvasPosition = Vector2.new(0,0)
    end)
    roster.ScrollBarThickness = 4
    roster.AutomaticCanvasSize = Enum.AutomaticSize.Y
    roster.CanvasSize = UDim2.fromOffset(0, 0)
    local rows = Instance.new("UIListLayout")
    rows.SortOrder = Enum.SortOrder.Name
    rows.Padding = UDim.new(0, 5)
    rows.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local inset = Instance.new("UIPadding")
    inset.PaddingTop = UDim.new(0, 2)
    inset.PaddingBottom = UDim.new(0, 2)
    inset.PaddingRight = UDim.new(0, 4)
    inset.Parent = roster
    rows.Parent = roster
    local roles, roleBox = people:createGroup("right", "Assign role")
    roleBox.LayoutOrder = 0
    local teleport, teleportBox = people:createGroup("right", "Teleport")
    teleportBox.LayoutOrder = 1
    teleportButton = teleport:addButton({
        text = "Teleport to player",
        callback = actions.toggleTeleport,
    })
    spectateButton = teleport:addButton({ text = "Spectate", callback = actions.toggleSpectate })
    local stack = page.right:FindFirstChildOfClass("UIListLayout")
    if stack then
        stack.Padding = UDim.new(0, 11)
    end
    selectionLabel = make("TextLabel", page.right, "Selection", 0, 0, 215, 54)
    selectionLabel.LayoutOrder = 2
    selectionLabel.TextWrapped = true

    avatarPreview = make("ImageLabel", page.right, "AvatarPreview", 0, 0, 215, 100)
    avatarPreview.LayoutOrder = 3
    avatarPreview.BackgroundTransparency = 1
    avatarPreview.ScaleType = Enum.ScaleType.Fit
    avatarPreview.Image = ""
    avatarPreview.Visible = false

    for _, role in ipairs({ "Target", "Friendly", "None" }) do
        roles:addButton({
            text = role,
            callback = function()
                actions.assignRole(role)
            end,
        })
    end

    -- Settings / Presets
    local create = config:createGroup("left", "Saved configs")
    create:addTextbox({ text = "Name", flag = "config_name", skipflag = true })
    create:addButton({ text = "Create", callback = actions.createPreset })

    local configs = config:createGroup("left", "Config settings")
    configs:addConfigbox({ flag = configFlag, values = {}, skipflag = true })
    configs:addButton({ text = "Load", callback = actions.loadPreset })
    configs:addButton({ text = "Update", callback = actions.updatePreset })
    configs:addButton({ text = "Delete", callback = actions.deletePreset })
    configs:addButton({ text = "Refresh", callback = actions.refreshPresets })

    -- Settings / Appearance
    local ui = config:createGroup("right", "UI settings")
    ui:addToggle({ text = "Show Game Name", flag = "showGame", callback = actions.updateTitle }) --GAMENAME
    ui:addTextbox({
        text = "Menu Title",
        flag = "menutitle",
        value = Settings.menutitle,
        callback = actions.updateTitle,
    })
    ui:addTextbox({
        text = "Domain",
        flag = "menudomain",
        value = Settings.menudomain,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Domain Accent",
        flag = "domainaccent",
        ontop = true,
        color = Settings.domainaccent,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Menu Accent",
        flag = "menuaccent",
        ontop = true,
        color = Settings.menuaccent,
        callback = actions.updateAccent,
    })

    local cursorRow = ui:addToggle({ text = "Custom Cursor", flag = "CustomCursor" })
    cursorRow:addColorpicker({
        text = "Cursor Colour",
        flag = "CursorColour",
        color = Settings.CursorColour,
        inline = true,
    })

    ui:addChoice("Logo", "LogoStyle", { "02", "02B" }, actions.logoStyle)
    local session = options:createGroup("right", "Session")
    session:addButton({
        text = "Style  •  " .. styles[index] .. "  >",
        callback = function() actions.nextStyle() end,
    })
    local service = game:GetService("TeleportService")
    local pending, rejoin
    local function failed(reason)
        pending = false
        rejoin.Text = "Rejoin"
        library:notify("Rejoin failed. Try again.")
        warn("ZERO rejoin: " .. tostring(reason))
    end
    rejoin = session:addButton({
        text = "Rejoin",
        callback = function()
            if pending then return end
            if runService:IsStudio() then
                library:notify("Rejoin requires a published game in the Roblox client.")
                return
            end
            pending = true
            rejoin.Text = "Rejoining..."
            local ok, err = pcall(function()
                if game.JobId ~= "" and #players:GetPlayers() > 1 then
                    service:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
                else
                    service:Teleport(game.PlaceId, localPlayer)
                end
            end)
            if not ok and pending then failed(err) end
        end,
    })
    connect(service.TeleportInitFailed, function(player, result, message, placeId)
        if pending and player == localPlayer and placeId == game.PlaceId then
            failed(message or result)
        end
    end)
end

local function getGameName()
    if cachedGameName then return cachedGameName end
    local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
    cachedGameName = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
    return cachedGameName
end



-- ────────────────────────────────────────────────────────────────────────
-- 2B. PREVIEW OVERLAY
-- ────────────────────────────────────────────────────────────────────────

-- The overlay stays visible when the menu is hidden.
local overlay = Instance.new("ScreenGui")
overlay.Name = "ZERO_RE_Overlay"
overlay.IgnoreGuiInset = true
overlay.ResetOnSpawn = false
overlay.Parent = menu.Parent
menu.DisplayOrder = 2
local ring = make("Frame", overlay, "Radius", 0, 0, 0, 0)
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.BackgroundTransparency = 1
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", ring)
stroke.Color = Settings.menuaccent
local label = make("TextLabel", overlay, "Selection", 0, 0, 220, 24)
label.AnchorPoint = Vector2.new(0.5, 0)
ring.Visible = Settings.showFov
label.Visible = Settings.preview

-- Mouse aim uses the current pointer position without changing cursor capture.
local windowActive = true
local guiService = game:GetService("GuiService")
local warnedMouse = false

local function movePointer(camera, part, cursor)
    local point, visible = camera:WorldToViewportPoint(part.Position)
    if not visible or point.Z <= 0 then
        return
    end

    local delta = Vector2.new(point.X, point.Y) - cursor
    if delta.Magnitude < 0.75 then
        return
    end

    local step = math.min(1, math.max(Settings.Smoothing, 1 / delta.Magnitude))
    if type(mousemoverel) == "function" then
        mousemoverel(delta.X * step, delta.Y * step)
    elseif not warnedMouse then
        warnedMouse = true
        library:notify("Mouse aim unavailable here. Camlock is available.")
        warn("ZERO: mousemoverel is unavailable")
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 3. FUNCTIONS AND CALLBACKS
-- ────────────────────────────────────────────────────────────────────────

function library:notify(message)
    status.Text = message
end

-- Menu appearance
-- Menu appearance
function actions.updateTitle()
    local title = flags.menutitle ~= "" and flags.menutitle or Theme.DefaultTitle
    local suffix = flags.menudomain ~= "" and flags.menudomain or Theme.DefaultDomain

    local function escape(value)
        return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end
    heading.Text = escape(title)
        .. '<font color="#'
        .. (flags.domainaccent or library.libColor):ToHex()
        .. '">'
        .. escape(suffix)
        .. "</font>"
        .. (flags.showGame and " • " .. escape(getGameName()) or "")
end

local function findOption(id)
    return library.options[id]
end

local changingHex = false

function actions.readHex()
    if changingHex then
        return
    end

    local hex = (flags.accentHex or ""):gsub("^#", "")
    if hex:match("^%x%x%x%x%x%x$") then
        local option = findOption("menuaccent")
        if option and not library.colorpicking then
            option.changeState(Color3.fromHex(hex))
        end
    end
end

function actions.updateAccent(color)
    local hex = findOption("accentHex")
    if hex and not changingHex and flags.accentHex ~= "#" .. color:ToHex() then
        changingHex = true
        hex.changeState("#" .. color:ToHex())
        changingHex = false
    end
    popupAccent.BackgroundColor3 = color
    for _, item in ipairs(popup:GetChildren()) do
        if item.Name == "Selected" then item.BackgroundColor3 = color end
    end
    stroke.Color = color
    library.libColor = color
    for _, item in ipairs(menuFrame:GetDescendants()) do
        if item.Name == "element" or item.Name == "accent" or item.Name == "fill" then
            item.BackgroundColor3 = color
        end
    end
end

function actions.refreshHint()
    actions.showKeys(Settings.showKeys)
end

function actions.showKeys(enabled)
    local menuKeyName = Settings.MenuKey.Name:gsub("(%l)(%u)", "%1 %2")
    status.Text = enabled and (menuKeyName .. "  •  Show or hide menu") or ""
end

-- Window dragging and menu visibility
local function draggable(frame)
    local activeInput, movement, origin, initialPosition
    frame.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            activeInput = input
            origin = input.Position
            initialPosition = frame.Position
        end
    end)
    frame.InputChanged:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        then
            movement = input
        end
    end)
    connect(inputService.InputEnded, function(input)
        if input == activeInput then
            activeInput = nil
            movement = nil
        end
    end)
    connect(inputService.InputChanged, function(input)
        if activeInput and input == movement and not library.colorpicking then
            local delta = input.Position - origin
            frame.Position = UDim2.new(
                initialPosition.X.Scale,
                initialPosition.X.Offset + delta.X,
                initialPosition.Y.Scale,
                initialPosition.Y.Offset + delta.Y
            )
        end
    end)
end

function actions.onInputEnded(key)
    if key.KeyCode == Settings.MenuKey and not inputService:GetFocusedTextBox() then
        actions.closePopup()
        menu.Enabled = not menu.Enabled
        library.scrolling = false
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
    end
end


local function getConfigBox(flag)
    local option = library.options[flag]
    if option and option.type == "cfg" then
        return option
    end
    return nil
end

-- Profiles contain data only. Never execute the contents of a config file.
local folder, marker = "ZERO/Configs", "ZERO/last.txt"
local http = game:GetService("HttpService")
local disk = type(listfiles) == "function" and type(isfolder) == "function"
    and type(makefolder) == "function" and type(writefile) == "function"
    and type(readfile) == "function" and type(isfile) == "function"

local function validName(name)
    if type(name) ~= "string" or #name > 64 or not name:match("^[%w_%- ]+$")
        or name:match("^ ") or name:match(" $") then return false end
    local n = name:upper()
    return n ~= "CON" and n ~= "PRN" and n ~= "AUX" and n ~= "NUL"
        and not n:match("^COM%d$") and not n:match("^LPT%d$")
end

local function pack(value)
    if typeof(value) == "Color3" then
        return {rgb = {value.R, value.G, value.B}}
    elseif typeof(value) == "EnumItem" then
        return {enum = tostring(value):match("^(Enum%.%w+)%."), name = value.Name}
    end
    return value
end

local function unpackValue(value)
    if type(value) ~= "table" then return value end
    if value.rgb then
        local c = value.rgb
        for i = 1, 3 do assert(type(c[i]) == "number" and c[i] >= 0 and c[i] <= 1) end
        return Color3.new(c[1], c[2], c[3])
    end
    local kind = value.enum == "Enum.KeyCode" and Enum.KeyCode
        or value.enum == "Enum.UserInputType" and Enum.UserInputType
    assert(kind and type(value.name) == "string")
    local item = kind[value.name]
    assert(typeof(item) == "EnumItem")
    return item
end

local function scan()
    for _, dir in ipairs({"ZERO", folder}) do
        if not isfolder(dir) then makefolder(dir) end
    end
    local files = {}
    for _, path in ipairs(listfiles(folder)) do
        local file = path:gsub("\\", "/"):match("([^/]+)$")
        local name = file and file:match("^(.-)%.[Jj][Ss][Oo][Nn]$")
        if validName(name) and isfile(folder .. "/" .. file) then
            files[name] = folder .. "/" .. file
        end
    end
    presets = files
end

function library:refreshConfigs()
    if disk and not pcall(scan) then
        self:notify("Cannot read " .. folder)
        return false
    end
    local names = {}
    for name in pairs(presets) do table.insert(names, name) end
    table.sort(names)
    if #names == 0 then flags[configFlag] = "" end
    getConfigBox(configFlag).refresh(names)
    return true
end

local function remember(name, verb)
    if disk and not pcall(writefile, marker, name) then
        library:notify(verb .. " but could not set startup config")
    else
        library:notify(verb .. (disk and " • " or " (session only) • ") .. name)
    end
end

local function savePreset(create)
    local name = create and (flags.config_name or ""):match("^%s*(.-)%s*$") or flags[configFlag]
    if not validName(name) then
        library:notify("Use 1-64 letters, numbers, spaces, - or _")
        return
    end
    if not library:refreshConfigs() then return end
    if create then
        for other in pairs(presets) do
            if other:lower() == name:lower() then
                library:notify("Name already in use")
                return
            end
        end
    elseif not presets[name] then
        library:notify("Select an existing config")
        return
    end
    local saved = {
        version = 1, values = {}, modes = {},
        filter = Settings.HighlightFilter, lockMode = Settings.LockMode,
        targetLineColour = pack(Settings.TargetLineColour),
        walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
    }
    for key, option in pairs(library.options) do
        if not option.skipflag and not bindings[key] then saved.values[key] = pack(flags[key]) end
    end
    for id, entry in pairs(bindings) do
        saved.modes[id] = {mode = entry.mode, key = pack(entry.key), armed = entry.armed}
    end
    if disk then
        local path = presets[name] or folder .. "/" .. name .. ".json"
        local ok = pcall(function()
            assert(not create or not isfile(path))
            local data = http:JSONEncode(saved)
            writefile(path, data)
            assert(readfile(path) == data)
        end)
        if not ok then
            library:notify("Could not save " .. name)
            return
        end
        presets[name] = path
    else
        presets[name] = saved
    end
    if not library:refreshConfigs() then return end
    getConfigBox(configFlag).changeState(name)
    remember(name, "Saved")
end

local function decodePreset(source)
    local saved = disk and http:JSONDecode(readfile(source)) or source
    assert(saved.version == 1 and type(saved.values) == "table" and type(saved.modes) == "table")
    assert(saved.lockMode == "Camlock" or saved.lockMode == "Mouse aim")
    assert(table.find({"All","Target","Friendly","Unassigned","None"}, saved.filter))
    assert(type(saved.walls) == "boolean" and type(saved.accessories) == "boolean")
    local colour = unpackValue(saved.targetLineColour)
    assert(colour == nil or typeof(colour) == "Color3")
    local values, modes = {}, {}
    for key, raw in pairs(saved.values) do
        local option = library.options[key]
        if option and not option.skipflag and not bindings[key] then
            local value = unpackValue(raw)
            assert(typeof(value) == typeof(flags[key]))
            if option.type == "choice" then assert(table.find(option.values, value)) end
            values[key] = value
        end
    end
    for id, info in pairs(saved.modes) do
        if bindings[id] then
            assert(table.find({"Always","Toggle","Hold"}, info.mode) and type(info.armed) == "boolean")
            local key = unpackValue(info.key)
            assert(key == nil or typeof(key) == "EnumItem")
            modes[id] = {mode = info.mode, key = key, armed = info.armed}
        end
    end
    return saved, values, modes, colour
end

function library:loadConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    local ok, saved, values, modes, colour = pcall(decodePreset, presets[name])
    if not ok then
        self:notify("Unreadable or invalid config • " .. name)
        return
    end
    Settings.LockMode, Settings.HighlightFilter = saved.lockMode, saved.filter
    Settings.TargetLineColour = colour
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(values) do self.options[key].changeState(value) end
    for id, details in pairs(modes) do
        local entry = bindings[id]
        entry.mode, entry.key, entry.held = details.mode, details.key, false
        self.options[id].changeState(details.armed)
    end
    actions.updateTitle()
    remember(name, "Loaded")
end

function library:deleteConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    if disk then
        local ok = pcall(function()
            delfile(presets[name])
            assert(not isfile(presets[name]))
        end)
        if not ok then
            self:notify("Could not delete " .. name)
            return
        end
        local read, last = pcall(readfile, marker)
        if read and last == name then pcall(writefile, marker, "") end
    end
    presets[name] = nil
    if self:refreshConfigs() then self:notify("Config deleted") end
end

function actions.startConfigs()
    if not disk then
        library:notify("File access unavailable • session only")
        return
    end
    if not library:refreshConfigs() then return end
    local ok, name = pcall(readfile, marker)
    if ok and presets[name] then
        getConfigBox(configFlag).changeState(name)
        library:loadConfig()
    end
end

function actions.createPreset()
    savePreset(true)
end

function actions.updatePreset()
    savePreset(false)
end

function actions.loadPreset()
    library:loadConfig()
end

function actions.deletePreset()
    library:deleteConfig()
end

function actions.refreshPresets()
    library:refreshConfigs()
end

-- ────────────────────────────────────────────────────────────────────────
-- AIMBOT MODULE: TARGET SELECTION & APPLICATION
-- ────────────────────────────────────────────────────────────────────────

local candidates = {}
local allowed = {}
local stickyPart = nil
local stickyUntil = 0

-- ────────────────────────────────────────────────────────────────────────
-- 1. TARGET POOL MANAGEMENT
-- ────────────────────────────────────────────────────────────────────────

local function rebuildCandidates(rows)
    candidates = {}
    allowed = {}
    -- Keep unmarked players available as fallbacks.
    for p in pairs(rows) do
        if p ~= localPlayer and listRoles[p.UserId] ~= "Friendly" then
            candidates[#candidates + 1] = p
            allowed[p] = true
        end
    end
end

local function eligible(p)
    if not allowed[p] then return false end
    
    -- Team Check Logic
    if not Settings.TeamCheck then return true end
    
    -- Neutral players bypass team check
    if localPlayer.Neutral or p.Neutral then return true end
    
    -- If team is missing, assume eligible
    if not localPlayer.Team or not p.Team then return true end
    
    return localPlayer.Team ~= p.Team
end

-- ────────────────────────────────────────────────────────────────────────
-- 2. TARGET ACQUISITION (THE BRAIN)
-- ────────────────────────────────────────────────────────────────────────

local function GetClosestTarget(camera, cursor, previous, now)
    if not camera then return nil, false end

    local char = localPlayer and localPlayer.Character
    local myRoot = Settings.PrioritiseClosest and char and char:FindFirstChild("HumanoidRootPart")
    
    -- If prioritizing closest, we need a valid root to calculate distance
    if Settings.PrioritiseClosest and (not myRoot or not myRoot:IsA("BasePart")) then
        return nil, false
    end

    cursor = cursor or inputService:GetMouseLocation()
    local bestScore = math.huge
    local targetPart = nil
    local radius2 = Settings.VisualFOV * Settings.VisualFOV
    
    -- Pre-allocate RaycastParams for Line of Sight
    local sightParams
    if Settings.VisibleCheck then
        sightParams = RaycastParams.new()
        sightParams.FilterType = Enum.RaycastFilterType.Exclude
        sightParams.FilterDescendantsInstances = {camera}
        if char then table.insert(sightParams.FilterDescendantsInstances, char) end
        sightParams.IgnoreWater = true
    end

    local function checkCharacter(character)
        if not character or not character:IsDescendantOf(workspace) then
            return nil, false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local part = character:FindFirstChild(Settings.AimPart)
        
        -- Health & Part Validation
        if not humanoid or (Settings.HealthCheck and humanoid.Health <= 15) then
            return nil, false
        end
        if not part or not part:IsA("BasePart") then
            return nil, false
        end

        -- Screen Projection
        local pos, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen or pos.Z <= 0 then
            return nil, false
        end

        -- 2D Distance from Crosshair
        local dx = pos.X - cursor.X
        local dy = pos.Y - cursor.Y
        local score = dx * dx + dy * dy

        -- Sticky Logic: Is this our current locked target?
        local isSticky = (part == previous) and (score <= radius2 or (now and now < stickyUntil))
        
        -- Reject if outside FOV and not sticky
        if score > radius2 and not isSticky then
            return nil, false
        end

        -- Line of Sight Check
        if sightParams then
            local origin = camera.CFrame.Position
            local dir = part.Position - origin
            local dist = dir.Magnitude
            
            -- Cheap culling: Skip if behind camera or too far
            if dir:Dot(camera.CFrame.LookVector) > 0 and dist < 500 then
                local hit = workspace:Raycast(origin, dir, sightParams)
                if hit and not hit.Instance:IsDescendantOf(character) then
                    return nil, false
                end
            end
        end

        -- If sticky, return immediately (Priority)
        if isSticky then
            return part, score <= radius2
        end

        -- Scoring: Update if better than current best
        if Settings.PrioritiseClosest then
            local otherRoot = character:FindFirstChild("HumanoidRootPart")
            if not otherRoot or not otherRoot:IsA("BasePart") then
                return nil, false
            end
            local offset = otherRoot.Position - myRoot.Position
            score = offset:Dot(offset)
        end

        if score < bestScore then
            bestScore = score
            targetPart = part
        end
        return nil, false
    end

    if not Settings.TargetPlayers then
        return nil, false
    end

    -- Sticky aim applies within each priority group. A marked player
    -- in range always takes precedence over an unmarked lock.
    local gracePart
    for pass = 1, 2 do
        for _, player in ipairs(candidates) do
            local marked = listRoles[player.UserId] == "Target"
            if marked == (pass == 1) and eligible(player) then
                local locked, inside = checkCharacter(player.Character)
                if locked then
                    if inside or not marked then return locked, inside end
                    gracePart = locked
                end
            end
        end
        if targetPart then return targetPart, true end
    end
    return gracePart, false

end

-- ────────────────────────────────────────────────────────────────────────
-- 3. VISUAL OVERLAYS
-- ────────────────────────────────────────────────────────────────────────

local function newLine(name)
    local line = make("Frame", overlay, name, 0, 0, 0, 1)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    return line
end

local function drawLine(line, x, y, point, colour)
    local dx, dy = point.X - x, point.Y - y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        line.Visible = false
        return
    end
    line.Position = UDim2.fromOffset(x + dx / 2, y + dy / 2)
    line.Size = UDim2.fromOffset(length, 1)
    line.Rotation = math.deg(math.atan2(dy, dx))
    if line.BackgroundColor3 ~= colour then
        line.BackgroundColor3 = colour
    end
    line.Visible = true
end

local targetLine = newLine("TargetSnapLine")

local function drawTarget(camera, cursor, part)
    if Settings.TargetLine and camera and part and part.Parent then
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if visible and point.Z > 0 then
            drawLine(
                targetLine,
                cursor.X,
                cursor.Y,
                point,
                Settings.TargetLineColour or Settings.TargetColour
            )
            return
        end
    end
    if targetLine.Visible then
        targetLine.Visible = false
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 4. MAIN UPDATE LOOP (THE HAND)
-- ────────────────────────────────────────────────────────────────────────

local lastCursor, lastRadius, nextPreview = nil, nil, 0
local ringShown, labelShown = ring.Visible, label.Visible

function actions.updatePreview()
    -- Sync UI Visibility
    if ringShown ~= flags.showFov then
        ringShown = flags.showFov
        ring.Visible = ringShown
        lastRadius = nil
    end
    if labelShown ~= flags.preview then
        labelShown = flags.preview
        label.Visible = labelShown
        lastCursor, nextPreview = nil, 0
    end
    if not Settings.TargetLine and targetLine.Visible then
        targetLine.Visible = false
    end
    
    -- Early Exit if disabled and no visuals needed
    if not Settings.Enabled and not ringShown and not labelShown and not Settings.TargetLine then
        stickyPart, stickyUntil = nil, 0
        return
    end

    local camera = workspace.CurrentCamera
    local aiming = Settings.Enabled
        and camera
        and windowActive
        and not watching
        and not guiService.MenuIsOpen
        and not inputService:GetFocusedTextBox()
    
    local stickyActive = aiming and Settings.LockMode == "Mouse aim" and Settings.StickyAim
    if not stickyActive then
        stickyPart, stickyUntil = nil, 0
    end

    local cursor = inputService:GetMouseLocation()
    local radius = flags.VisualFOV
    
    -- Update FOV Ring Position/Size
    if lastCursor ~= cursor or lastRadius ~= radius then
        if ringShown then
            ring.Position = UDim2.fromOffset(cursor.X, cursor.Y)
            if lastRadius ~= radius then
                ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
            end
        end
        if labelShown then
            label.Position = UDim2.fromOffset(cursor.X, cursor.Y + radius + 6)
        end
        lastCursor, lastRadius = cursor, radius
    end

    local now = os.clock()
    
    -- Throttle preview updates if not aiming
    if not aiming and not Settings.TargetLine then
        if not labelShown or now < nextPreview then
            return
        end
        nextPreview = now + 0.1
    end

    -- CORE: Get Target
    local part, inside = GetClosestTarget(camera, cursor, stickyPart, now)
    
    -- Update Sticky State
    if stickyActive then
        stickyPart = part
        if inside then
            stickyUntil = now + Settings.StickyTime
        end
    end

    -- Visuals
    if Settings.TargetLine then
        drawTarget(camera, cursor, part)
    end
    if flags.preview then
        local name = part and part.Parent.Name or "No target"
        if label.Text ~= name then
            label.Text = name
        end
    end

    -- CORE: Apply Aim
    if aiming and part and camera then
        if Settings.LockMode == "Mouse aim" then
            -- Requires a mouse hook utility (e.g., from a library)
            movePointer(camera, part, cursor)
        else
            -- Camera Lerp
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, part.Position),
                Settings.Smoothing
            )
        end
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. DEBUG / UTILITY
-- ────────────────────────────────────────────────────────────────────────

function actions.checkTarget()
    local part = GetClosestTarget(workspace.CurrentCamera)
    library:notify(part and part.Parent.Name or "No eligible target in FOV")
end
local playerRows = {}

local function roleColour(person)
    local role = listRoles[person.UserId]
    if role == "Target" then
        return Settings.TargetColour
    end
    if role == "Friendly" then
        return Settings.FriendlyColour
    end
    return Settings.NormalColour
end

local function displayName(person)
    if Settings.NameMode == "Username" then
        return person.Name
    end
    if Settings.NameMode == "Both" then
        return person.DisplayName .. " (@" .. person.Name .. ")"
    end
    return person.DisplayName
end

local function updateAvatar(person)
    local id = person and person.UserId
    if avatarUserId == id then
        return
    end
    avatarUserId = id
    avatarPreview.Visible = id ~= nil
    avatarPreview.Image = id and ("rbxthumb://type=Avatar&id=%d&w=420&h=420"):format(id) or ""
end

-- Read only explicitly shared server information. Player location is unrelated.
do
    local storage = game:GetService("ReplicatedStorage")
    local roots = {Africa=true, America=true, Antarctica=true, Arctic=true, Asia=true,
        Atlantic=true, Australia=true, Europe=true, Indian=true, Pacific=true, Etc=true}
    local function zone(text)
        if type(text) ~= "string" then return end
        text = text:gsub("<[^>]*>", "")
        for root, location in text:gmatch("(%a+)/([%w_+%-/]+)") do
            if roots[root] and location:match("^%a") then
                return root .. "/" .. location
            end
        end
        return
    end
    local cached, nextScan = nil, 0
    local function visibleZone(label)
        if not label:IsDescendantOf(playerGui) or label:IsDescendantOf(menu)
            or label:IsDescendantOf(overlay) then return end
        if label.TextTransparency >= 1 then return end
        local name = zone(label.Text)
        if not name then return end
        local node = label
        while node and node ~= playerGui do
            if node:IsA("GuiObject") and not node.Visible then return end
            if node:IsA("ScreenGui") and not node.Enabled then return end
            local key = node.Name:lower()
            if key:find("chat",1,true) or key:find("timezonepicker",1,true) then return end
            node = node.Parent
        end
        return name
    end
    local function sharedRegion()
        for _, container in ipairs({storage, workspace, game}) do
            for _, key in ipairs({"ServerRegion","ServerTimezone","ServerTimeZone","ServerLocation"}) do
                local code = container:GetAttribute(key)
                if not code then
                    local value = container:FindFirstChild(key)
                    if value and value:IsA("StringValue") then code = value.Value end
                end
                local name = zone(code)
                if name then return name end
                if type(code) == "string" and code:match("^%a%a%a?$") then return code:upper() end
            end
        end
        -- Reuse the game's own visible timezone label. Never convert it to a data centre code.
        if cached then
            local name = visibleZone(cached)
            if name then return name end
            cached, nextScan = nil, 0
        end
        if os.clock() >= nextScan then
            nextScan = os.clock() + 5
            for _, item in ipairs(playerGui:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local name = visibleZone(item)
                    if name then
                        cached = item
                        return name
                    end
                end
            end
        end
        return "—"
    end
    function actions.updateNetwork()
        local row = playerRows[localPlayer]
        if not row then return end
        local ok, seconds = pcall(function() return localPlayer:GetNetworkPing() end)
        local ping = "—"
        if ok and type(seconds) == "number" and seconds >= 0 and seconds < math.huge then
            ping = tostring(math.floor(seconds * 1000 + 0.5)) .. " ms"
        end
        local region = sharedRegion()
        local display = region:find("/",1,true) and region or ("Server " .. region)
        row.Network.Text = display .. " • " .. ping
    end
end

function actions.filterRoster()
    local q = searchBox.Text:lower():match("^%s*@?(.-)%s*$")
    local shown, total = 0, 0
    for person, entry in pairs(playerRows) do
        total = total + 1
        entry.Visible = q == "" or person.Name:lower():find(q,1,true) ~= nil
            or person.DisplayName:lower():find(q,1,true) ~= nil
            or tostring(person.UserId):find(q,1,true) ~= nil
        if entry.Visible then shown = shown + 1 end
    end
    countLabel.Text = q == "" and ("Connected players  •  " .. total)
        or ("Matches  " .. shown .. " / " .. total)
end

-- Draw a small crown without relying on emoji fonts. Only one row gets the perimeter light.
do
    local ownerRow, trail, clock
    function actions.decorateRow(person, entry)
        if person.UserId ~= 1027452836 then return end
        ownerRow, trail, clock = entry, {}, 0
        local violet = Color3.fromRGB(146, 56, 255)
        local core = Color3.fromRGB(203, 145, 255)
        local crown = make("Frame", entry, "Crown", 0, 0, 18, 11)
        crown.Position = UDim2.new(0.5,-9,0,2)
        crown.BackgroundTransparency = 1
        crown.ZIndex = 5
        -- Layer translucent violet light behind the crisp crown silhouette.
        local function crownBar(x,y,w,h,angle)
            local function layer(name,spread,tint,opacity,z)
                local bar = make("Frame",crown,name,x-spread,y-spread,w+2*spread,h+2*spread)
                bar.BackgroundColor3 = tint
                bar.BackgroundTransparency = 1-opacity
                bar.ZIndex = z
                bar.Rotation = angle or 0
                if spread > 0 then
                    Instance.new("UICorner",bar).CornerRadius = UDim.new(0,spread+1)
                end
            end
            layer("Halo",4,violet,0.065,1)
            layer("Bloom",2,violet,0.19,2)
            layer("Rim",1,violet,0.52,3)
            layer("Core",0,core,1,4)
        end
        crownBar(2,9,14,1)
        crownBar(2,6,14,2)
        crownBar(1,3,3,5,-19)
        crownBar(14,3,3,5,19)
        crownBar(7,3,4,4,45)
        crownBar(8,0,2,2,45)
        crownBar(0,1,2,2)
        crownBar(16,1,2,2)
        for i=1,16 do
            local bit = make("Frame",entry,"Trail",0,0,5,2)
            bit.AnchorPoint = Vector2.new(0.5,0.5)
            bit.BackgroundTransparency = ((i-1)/16)^0.8
            bit.ZIndex = 4
            trail[i] = bit
        end
    end
    connect(runService.RenderStepped,function(dt)
        if not ownerRow or not ownerRow.Parent or not ownerRow.Visible or not menu.Enabled
            or not roster.Parent.Parent.Visible then return end
        local w,h = ownerRow.AbsoluteSize.X-6,ownerRow.AbsoluteSize.Y-6
        if w <= 0 or h <= 0 then return end
        local length = 2*(w+h)
        clock = (clock+dt/4.2)%1
        for i,bit in ipairs(trail) do
            local d = (clock*length-(i-1)*3)%length
            local x,y,angle
            if d<w then x,y,angle=d,0,0
            elseif d<w+h then x,y,angle=w,d-w,90
            elseif d<2*w+h then x,y,angle=2*w+h-d,h,0
            else x,y,angle=0,length-d,90 end
            bit.Position = UDim2.fromOffset(x+3,y+3)
            bit.Rotation = angle
            bit.BackgroundColor3 = library.libColor:Lerp(Color3.new(1,1,1),0.8/i)
        end
    end)
end

local function updateRows()
    updateAvatar(selectedPlayer)
    roster.ScrollBarImageColor3 = Settings.menuaccent
    for person, entry in pairs(playerRows) do
        local selected = person == selectedPlayer
        entry.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        entry.BorderColor3 = (selected or entry:GetAttribute("Hovered")) and Settings.menuaccent
            or Color3.fromRGB(60, 60, 60)
        entry.Accent.Visible = selected
        entry.Accent.BackgroundColor3 = Settings.menuaccent
        entry.User.Text = person.DisplayName .. " (@" .. person.Name .. ")"
        entry.Role.Text = person == localPlayer and "YOU" or (listRoles[person.UserId] or "None")
        entry.Role.TextColor3 = listRoles[person.UserId] and roleColour(person)
            or Color3.fromRGB(190, 190, 195)
    end
    if selectedPlayer then
        selectionLabel.Text = "@"
            .. selectedPlayer.Name
            .. "\n"
            .. (
                selectedPlayer == localPlayer and "YOU"
                or listRoles[selectedPlayer.UserId]
                or "None"
            )
            .. "\nID  " .. tostring(selectedPlayer.UserId)
    else
        selectionLabel.Text = "Select a player"
    end
end

function actions.assignRole(role)
    if not selectedPlayer or selectedPlayer == localPlayer then
        library:notify("Select another player first")
        return
    end
    if role == "None" then
        listRoles[selectedPlayer.UserId] = nil
    else
        listRoles[selectedPlayer.UserId] = role
    end
    rebuildCandidates(playerRows)
    updateRows()
end

do
    local follow

    function actions.stopTeleport()
        if follow then
            follow:Disconnect()
            follow = nil
            teleportButton.Text = "Teleport to player"
        end
    end

    local function liveRoot(person)
        local character = person.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if
            humanoid
            and humanoid.Health > 0
            and root
            and root:IsA("BasePart")
            and root:IsDescendantOf(workspace)
        then
            return root
        end
        return nil
    end


    
    local previousSubject, previousType, previousCamera, observedSubject

    local function subject(person)
        local character = person.Character
        if not character then
            return nil
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health <= 0 then
            return nil
        end
        return humanoid or character:FindFirstChild("HumanoidRootPart")
    end

    function actions.stopSpectate()
        if not watching then
            return
        end
        watching:Disconnect()
        watching = nil
        local camera = workspace.CurrentCamera
        if camera and camera == previousCamera then
            local restore = previousSubject
            if not restore or not restore.Parent then
                restore = subject(localPlayer)
            end
            if restore then
                camera.CameraSubject = restore
            end
            camera.CameraType = previousType
        end
        previousCamera, previousSubject, previousType, observedSubject = nil, nil, nil, nil
        spectateButton.Text = "Spectate"
    end

    function actions.toggleSpectate()
        if watching then
            actions.stopSpectate()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer or target.Parent ~= players then
            library:notify("Select another player first")
            return
        end
        if not workspace.CurrentCamera or not subject(target) then
            library:notify("Wait for the player to spawn")
            return
        end
        actions.stopTeleport()

        local function updateView()
            if target ~= selectedPlayer or target.Parent ~= players then
                actions.stopSpectate()
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
            if camera ~= previousCamera then
                previousCamera = camera
                previousSubject = camera.CameraSubject
                previousType = camera.CameraType
                observedSubject = nil
                camera.CameraType = Enum.CameraType.Custom
            end

            local nextSubject = subject(target)
            if
                nextSubject
                and (nextSubject ~= observedSubject or camera.CameraSubject ~= nextSubject)
            then
                camera.CameraSubject = nextSubject
            end
            observedSubject = nextSubject
            spectateButton.Text = nextSubject and "Stop spectating" or "Stop (waiting for spawn)"
        end
        watching = runService.Heartbeat:Connect(updateView)
        updateView()
    end

    function actions.stopPlayerActions()
        actions.stopTeleport()
        actions.stopSpectate()
    end

    function actions.toggleTeleport()
        if follow then
            actions.stopTeleport()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer then
            library:notify("Select another player first")
            return
        end

        local root, destination = liveRoot(localPlayer), liveRoot(target)
        if not root or not destination then
            library:notify("Both characters must be alive and loaded")
            return
        end
        actions.stopSpectate()
        teleportButton.Text = "Stop following"
        follow = runService.RenderStepped:Connect(function()
            if
                selectedPlayer ~= target
                or target.Parent ~= players
                or liveRoot(localPlayer) ~= root
                or liveRoot(target) ~= destination
            then
                actions.stopTeleport()
                return
            end
            root.CFrame = destination.CFrame
        end)
    end
end

local function refreshPlayers(exclude)
    if exclude then
        if selectedPlayer == exclude then
            actions.stopPlayerActions()
            selectedPlayer = nil
        end
        listRoles[exclude.UserId] = nil
        if playerRows[exclude] then
            playerRows[exclude]:Destroy()
        end
        playerRows[exclude] = nil
    end

    local count = 0
    for _, person in ipairs(players:GetPlayers()) do
        if person ~= exclude then
            count = count + 1
            if not playerRows[person] then
                local top = person.UserId == 1027452836 and 13 or 0
                local entry = make("TextButton", roster, person.Name, 0, 0, 205, 40 + top)
                actions.decorateRow(person,entry)
                entry.AutoButtonColor = false
                entry.BorderSizePixel = 1
                local gradient = Instance.new("UIGradient")
                gradient.Rotation = 90
                gradient.Color =
                    ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
                gradient.Parent = entry
                make("Frame", entry, "Accent", 0, 0, 3, 40 + top)
                entry.MouseEnter:Connect(function()
                    entry:SetAttribute("Hovered", true)
                    entry.BorderColor3 = Settings.menuaccent
                end)
                entry.MouseLeave:Connect(function()
                    entry:SetAttribute("Hovered", false)
                    if person ~= selectedPlayer then
                        entry.BorderColor3 = Color3.fromRGB(60, 60, 60)
                    end
                end)
                local userText = make("TextLabel", entry, "User", 8, 1 + top, 192, 19)
                local roleText = make("TextLabel", entry, "Role", 8, 20 + top, 92, 18)
                if person == localPlayer then
                    roleText.Size = UDim2.fromOffset(34,18)
                    local network = make("TextLabel", entry, "Network", 42, 20 + top, 155, 18)
                    network.BackgroundTransparency = 1
                    network.TextSize = 12
                    network.TextScaled = true
                    network.TextWrapped = false
                    local limit = Instance.new("UITextSizeConstraint",network)
                    limit.MinTextSize = 7
                    limit.MaxTextSize = 12
                    network.TextXAlignment = Enum.TextXAlignment.Right
                    network.TextColor3 = Color3.fromRGB(205,205,218)
                end
                for _, line in ipairs({ userText, roleText }) do
                    line.BackgroundTransparency = 1
                    line.TextTruncate = Enum.TextTruncate.AtEnd
                    line.TextXAlignment = Enum.TextXAlignment.Left
                    line.Font = Enum.Font.Code
                    line.TextStrokeTransparency = 0
                    line.TextSize = 13
                end
                entry.Activated:Connect(function()
                    if selectedPlayer ~= person then
                        actions.stopPlayerActions()
                    end
                    selectedPlayer = person
                    updateRows()
                end)
                playerRows[person] = entry
            end
        end
    end
    rebuildCandidates(playerRows)
    actions.filterRoster()
    updateRows()
end

local highlights = {}
local nameTags = {}

local markers = {}

local function discard(cache, person)
    local item = cache[person]
    if item then
        item:Destroy()
        cache[person] = nil
    end
end

local function removeMarker(person)
    local marker = markers[person]
    if not marker then
        return
    end
    if marker.box then
        marker.box:Destroy()
    end
    if marker.line then
        marker.line:Destroy()
    end
    markers[person] = nil
end

local function RemoveHighlight(person)
    discard(highlights, person)
    discard(nameTags, person)
    removeMarker(person)
end

local function ClearHighlights()
    for person in pairs(highlights) do
        discard(highlights, person)
    end
    for person in pairs(nameTags) do
        discard(nameTags, person)
    end
    for person in pairs(markers) do
        removeMarker(person)
    end
end

local function updateOutline(otherPlayer, character)
    local colour = roleColour(otherPlayer)
    local highlight = highlights[otherPlayer]

    if not highlight or highlight.Parent ~= character then
        discard(highlights, otherPlayer)

        highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.Adornee = character

        highlight.FillTransparency = 0.8
        highlight.OutlineTransparency = 0
        highlight.Parent = character

        highlights[otherPlayer] = highlight
    end

    local depth = Settings.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded
    if highlight.DepthMode ~= depth then
        highlight.DepthMode = depth
    end
    if highlight.FillColor ~= colour then
        highlight.FillColor = colour
    end
    if highlight.OutlineColor ~= colour then
        highlight.OutlineColor = colour
    end
end

local function updateName(otherPlayer, character)
    local head = character:FindFirstChild("Head")
    local nameTag = nameTags[otherPlayer]

    if nameTag and nameTag.Adornee ~= head then
        nameTag:Destroy()
        nameTags[otherPlayer] = nil
        nameTag = nil
    end
    if head and not nameTag then
        nameTag = Instance.new("BillboardGui")
        nameTag.Name = "PlayerNameTag"
        nameTag.Adornee = head
        nameTag.Size = UDim2.fromOffset(180, 25)
        nameTag.StudsOffset = Vector3.new(0, 2, 0)

        nameTag.MaxDistance = 0 -- Range is handled centrally in updatePerson.
        nameTag.Parent = head

        local tagText = Instance.new("TextLabel")

        tagText.Name = "NameLabel"
        tagText.Size = UDim2.fromScale(1, 1)
        tagText.BackgroundTransparency = 1
        tagText.TextStrokeTransparency = 0.2
        tagText.Font = Enum.Font.Code
        tagText.TextSize = 14
        tagText.Parent = nameTag

        nameTags[otherPlayer] = nameTag
    end
    if nameTag then
        if nameTag.AlwaysOnTop ~= Settings.ThroughWalls then
            nameTag.AlwaysOnTop = Settings.ThroughWalls
        end

        local nameLabel = nameTag:FindFirstChild("NameLabel")
        if nameLabel then
            local name = displayName(otherPlayer)
            if nameLabel.Text ~= name then
                nameLabel.Text = name
            end
            if nameLabel.TextColor3 ~= Settings.NameColour then
                nameLabel.TextColor3 = Settings.NameColour
            end
        end
    end
end

local function updateMarker(person, character, humanoid)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then
        removeMarker(person)
        return
    end
    local marker = markers[person] or {}
    markers[person] = marker
    marker.root = root
    marker.colour = roleColour(person)
    marker.visible = Settings.ThroughWalls
    local camera = workspace.CurrentCamera
    if not marker.visible and camera then
        local ignore = { character }
        if localPlayer.Character then
            table.insert(ignore, localPlayer.Character)
        end
        marker.visible = #camera:GetPartsObscuringTarget({ root.Position }, ignore) == 0
    end

    if Settings.SnapLines then
        marker.line = marker.line or newLine("PlayerSnapLine")
    elseif marker.line then
        marker.line:Destroy()
        marker.line = nil
    end

    if Settings.BoxESP then
        if not marker.box then
            local box = make("Frame", overlay, "PlayerBox", 0, 0, 0, 0)
            box.BackgroundTransparency = 1
            box.Visible = false
            marker.box = box
            marker.stroke = Instance.new("UIStroke")
            marker.stroke.Thickness = 1
            marker.stroke.Parent = box
        end
        marker.stroke.Color = marker.colour
        local head = character:FindFirstChild("Head")
        local leg = character:FindFirstChild("Left Leg")
        marker.top = head and (head.Position.Y - root.Position.Y + head.Size.Y / 2) or 2.5
        marker.bottom = root.Size.Y / 2 + humanoid.HipHeight + (leg and leg.Size.Y or 0)
        marker.width = math.max(root.Size.X, (marker.top + marker.bottom) * 0.6)
    elseif marker.box then
        marker.box:Destroy()
        marker.box, marker.stroke = nil, nil
    end
end

local function updatePerson(person)
    local character = person.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        RemoveHighlight(person)
        return
    end
    if Settings.ESPDistanceCheck then
        local camera = workspace.CurrentCamera
        local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
        if not camera or not root or not root:IsA("BasePart")
            or (root.Position - camera.CFrame.Position).Magnitude > Settings.ESPDistance then
            RemoveHighlight(person)
            return
        end
    end
    if Settings.ShowESP then
        updateOutline(person, character)
    else
        discard(highlights, person)
    end
    if Settings.NameESP then
        updateName(person, character)
    else
        discard(nameTags, person)
    end
    if Settings.SnapLines or Settings.BoxESP then
        updateMarker(person, character, humanoid)
    else
        removeMarker(person)
    end
end

local function renderMarkers()
    if not next(markers) then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    for person, marker in pairs(markers) do
        local root = marker.root
        local point, visible
        if camera and marker.visible and root.Parent and root.Parent == person.Character then
            point, visible = camera:WorldToViewportPoint(root.Position)
        end
        if marker.line then
            if visible and Settings.SnapLines then
                drawLine(marker.line, viewport.X / 2, viewport.Y, point, marker.colour)
            else
                marker.line.Visible = false
            end
        end
        local box = marker.box
        if box then
            if visible and Settings.BoxESP then
                local top =
                    camera:WorldToViewportPoint(root.Position + Vector3.new(0, marker.top, 0))
                local bottom =
                    camera:WorldToViewportPoint(root.Position - Vector3.new(0, marker.bottom, 0))
                local side = camera:WorldToViewportPoint(
                    root.Position + camera.CFrame.RightVector * marker.width
                )
                local width = math.abs(side.X - point.X)
                local height = math.abs(bottom.Y - top.Y)
                box.Visible = top.Z > 0 and bottom.Z > 0 and height >= 1 and width >= 1
                if box.Visible then
                    box.Position = UDim2.fromOffset(point.X - width / 2, math.min(top.Y, bottom.Y))
                    box.Size = UDim2.fromOffset(width, height)
                end
            else
                box.Visible = false
            end
        end
    end
end

local function matchesFilter(person)
    local filter = Settings.HighlightFilter
    local role = listRoles[person.UserId]
    if filter == "All" then
        return true
    end
    if filter == "Unassigned" then
        return role == nil
    end
    if filter == "None" then
        return false
    end
    return role == filter
end

local rowAccent, rowTarget, rowFriendly
local highlightTimer = 0

local function updateHighlights(delta)
    highlightTimer = highlightTimer + delta
    if highlightTimer < 0.1 then
        return
    end
    highlightTimer = 0
    if
        menu.Enabled
        and roster.Parent.Parent.Visible
        and (
            rowAccent ~= Settings.menuaccent
            or rowTarget ~= Settings.TargetColour
            or rowFriendly ~= Settings.FriendlyColour
        )
    then
        rowAccent, rowTarget, rowFriendly =
            Settings.menuaccent, Settings.TargetColour, Settings.FriendlyColour
        updateRows()
    end
    if not (Settings.ShowESP or Settings.NameESP or Settings.BoxESP or Settings.SnapLines) then
        if next(highlights) or next(nameTags) or next(markers) then
            ClearHighlights()
        end
        return
    end
    for person in pairs(playerRows) do
        if person ~= localPlayer and matchesFilter(person) then
            updatePerson(person)
        else
            RemoveHighlight(person)
        end
    end
end

local movementStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
    Enum.HumanoidStateType.GettingUp,
}
local activeHumanoid
local originalSpeed
local originalStates = {}

local function restoreMovement()
    local hum = activeHumanoid
    activeHumanoid = nil
    if hum and hum.Parent then
        hum.WalkSpeed = originalSpeed
        for state, enabled in pairs(originalStates) do
            hum:SetStateEnabled(state, enabled)
        end
    end
    originalStates = {}
end

function actions.updateSpeed()
    if not Settings.Speed_Enabled then
        if activeHumanoid then
            restoreMovement()
        end
        return
    end

    local character = localPlayer.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum ~= activeHumanoid then
        restoreMovement()
        if not hum then
            return
        end
        activeHumanoid = hum
        originalSpeed = hum.WalkSpeed
        for _, state in ipairs(movementStates) do
            originalStates[state] = hum:GetStateEnabled(state)
            hum:SetStateEnabled(state, false)
        end
    end
    if not hum then
        return
    end

    local speed = 16 * (Settings.SpeedMultiplier or 35)
    if hum.WalkSpeed ~= speed then
        hum.WalkSpeed = speed
    end
end

local flight, mount, flyingHumanoid, oldAutoRotate
local originalCollision = {}
local clipCharacter

local function stopFlight()
    if flight then
        flight:Destroy()
    end
    if mount then
        mount:Destroy()
    end
    if flyingHumanoid and flyingHumanoid.Parent then
        flyingHumanoid.AutoRotate = oldAutoRotate
    end
    flight, mount, flyingHumanoid = nil, nil, nil
end

local added, removed, includeAccessories

local function trackPart(part)
    if
        part:IsA("BasePart")
        and originalCollision[part] == nil
        and (includeAccessories or not part:FindFirstAncestorOfClass("Accessory"))
    then
        originalCollision[part] = part.CanCollide
    end
end

local function releasePart(part)
    local enabled = originalCollision[part]
    if enabled == nil then
        return
    end
    originalCollision[part] = nil
    if part.Parent and part.CanCollide ~= enabled then
        part.CanCollide = enabled
    end
end

local function restoreCollision()
    if added then
        added:Disconnect()
        added = nil
    end
    if removed then
        removed:Disconnect()
        removed = nil
    end
    for part in pairs(originalCollision) do
        releasePart(part)
    end
    clipCharacter = nil
end

local function updatePhysics()
    if not Settings.Noclip and not Settings.Fly and not clipCharacter and not flight then
        return
    end

    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local alive = hum and hum.Health > 0
    if
        clipCharacter
        and (
            not Settings.Noclip
            or clipCharacter ~= char
            or not alive
            or includeAccessories ~= Settings.IncludeAccessories
        )
    then
        restoreCollision()
    end
    if Settings.Noclip and alive then
        if not clipCharacter then
            clipCharacter, includeAccessories = char, Settings.IncludeAccessories
            added = char.DescendantAdded:Connect(trackPart)
            removed = char.DescendantRemoving:Connect(releasePart)
            for _, part in ipairs(char:GetDescendants()) do
                trackPart(part)
            end
        end
        for part in pairs(originalCollision) do
            if part.CanCollide then
                part.CanCollide = false
            end
        end
    end
    if not Settings.Fly then
        if flight then
            stopFlight()
        end
        return
    end

    local root = alive and char:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera or hum.Sit then
        if flight then
            stopFlight()
        end
        return
    end
    if not flight or flight.Parent ~= root or flyingHumanoid ~= hum then
        stopFlight()
        flyingHumanoid = hum
        oldAutoRotate = hum.AutoRotate
        hum.AutoRotate = false
        mount = Instance.new("Attachment")
        mount.Parent = root
        flight = Instance.new("LinearVelocity")
        flight.Attachment0 = mount
        flight.RelativeTo = Enum.ActuatorRelativeTo.World
        flight.ForceLimitsEnabled = false
        flight.Parent = root
    end

    local direction = Vector3.zero
    if not inputService:GetFocusedTextBox() and not listening then
        local function axis(positive, negative)
            return (inputService:IsKeyDown(positive) and 1 or 0)
                - (inputService:IsKeyDown(negative) and 1 or 0)
        end
        direction = camera.CFrame.LookVector * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + camera.CFrame.RightVector * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + Vector3.yAxis * axis(Enum.KeyCode.Space, Enum.KeyCode.LeftControl)
    end
    if direction.Magnitude > 1 then
        direction = direction.Unit
    end
    flight.VectorVelocity = direction * Settings.FlySpeed
end

local function applyBinding(entry)
    local active = entry.mode == "Always" or (entry.armed and (entry.mode ~= "Hold" or entry.held))
    entry.apply(active == true)
    entry.draw()
end

local function setMode(entry, mode)
    entry.mode = mode
    entry.held = false
    entry.armed = mode ~= "Toggle"
    applyBinding(entry)
end

local function releaseHeld(exceptEntry)
    for _, entry in pairs(bindings) do
        if entry.held and entry ~= exceptEntry then
            entry.held = false
            applyBinding(entry)
        end
    end
end

-- Colour panels share one open state. Mouse coordinates match the menu's GUI inset.
do
    local active, opener
    local function contains(item)
        local p, size = item.AbsolutePosition, item.AbsoluteSize
        return mouse.X >= p.X and mouse.X < p.X + size.X
            and mouse.Y >= p.Y and mouse.Y < p.Y + size.Y
    end
    function actions.dismissColour()
        if active then active.Visible = false end
        active, opener = nil, nil
        library.colorpicking = false
    end
    function actions.toggleColour(panel, button)
        local closing = active == panel and panel.Visible
        actions.dismissColour()
        for _, other in ipairs(library.toInvis) do other.Visible = false end
        if closing then return end
        active, opener = panel, button
        panel.Visible = true
    end
    connect(inputService.InputBegan, function(input)
        if not active then return end
        local kind = input.UserInputType
        if input.KeyCode == Enum.KeyCode.Escape or
            ((kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2)
            and not contains(active) and not contains(opener)) then
            actions.dismissColour()
        end
    end)
    function actions.bindColour(panel, strip, square, flag, update)
        panel.Visible = false
        panel.Active = true
        strip.Active, square.Active = true, true
        local lastHue = 0
        local function sync()
            local h,s,v = flags[flag]:ToHSV()
            if s > 0 and v > 0 then lastHue = h end
            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
            return s,v
        end
        panel:GetPropertyChangedSignal("Visible"):Connect(function()
            if panel.Visible then sync()
            elseif active == panel then actions.dismissColour() end
        end)
        local function bind(control)
            control.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    or active ~= panel or library.colorpicking then return end
                local s,v = sync()
                library.colorpicking = true
                local oldX, oldY
                repeat
                    local x,y = mouse.X, mouse.Y
                    if oldX ~= x or oldY ~= y then
                        oldX, oldY = x,y
                        local p, size = control.AbsolutePosition, control.AbsoluteSize
                        local vertical = math.clamp((y - p.Y) / math.max(1,size.Y), 0, 1)
                        if control == strip then
                            lastHue = vertical
                            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
                        else
                            s = math.clamp((x - p.X) / math.max(1,size.X), 0, 1)
                            v = 1 - vertical
                        end
                        update(Color3.fromHSV(lastHue,s,v))
                    end
                    runService.RenderStepped:Wait()
                until active ~= panel or not panel.Visible or not menu.Enabled or not windowActive
                    or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                if active == panel then library.colorpicking = false end
            end)
        end
        bind(strip)
        bind(square)
    end
end

-- Only the title strip moves the popup. Keep its controls and close button independent.
do
    local pointer, start, origin
    function actions.placePopup(x,y)
        local bounds = blocker.AbsoluteSize
        popup.Position = UDim2.fromOffset(
            math.clamp(x,0,math.max(0,bounds.X-popup.Size.X.Offset)),
            math.clamp(y,0,math.max(0,bounds.Y-popup.Size.Y.Offset)))
    end
    local function clampPopup()
        if blocker.Visible then actions.placePopup(popup.Position.X.Offset,popup.Position.Y.Offset) end
    end
    popupTitle.Active = true
    popupTitle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pointer, start, origin = input, input.Position, popup.Position
        end
    end)
    connect(inputService.InputChanged,function(input)
        if not pointer or not blocker.Visible or not menu.Enabled then return end
        if input == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            actions.placePopup(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
        end
    end)
    connect(inputService.InputEnded,function(input)
        if input == pointer then pointer = nil end
    end)
    local function stop() pointer = nil end
    connect(inputService.WindowFocusReleased,stop)
    connect(blocker:GetPropertyChangedSignal("Visible"),stop)
    connect(blocker:GetPropertyChangedSignal("AbsoluteSize"),clampPopup)
    connect(popup:GetPropertyChangedSignal("Size"),clampPopup)
end

function actions.closePopup()
    currentPopup, listening = nil, nil
    blocker.Visible = false
end

local function popupButton(parent, title, x, y, width, selected, callback)
    local surface = make("Frame", parent, selected and "Selected" or "Button", x, y + 3, width, 19)
    surface.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(35, 35, 35)
    surface.BorderSizePixel = 2
    surface.BorderColor3 = Color3.new(0, 0, 0)
    local gradient = Instance.new("UIGradient", surface)
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
    local item = make("TextButton", surface, "Choice", 0, 0, width, 19)
    item.BackgroundTransparency = 1
    item.AutoButtonColor = false
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextStrokeTransparency = 0
    local edge = Instance.new("UIStroke", item)
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    edge.Color = Color3.fromRGB(60, 60, 60)
    item.MouseEnter:Connect(function() edge.Color = library.libColor end)
    item.MouseLeave:Connect(function() edge.Color = Color3.fromRGB(60, 60, 60) end)
    item.Text = title
    item.TextSize = 13
    item.Activated:Connect(callback)
    return item
end

-- The override affects only the cursor line. Reset restores the shared target colour.
local function addLineColourPicker(y)
    local row = make("TextButton", popup, "LineColour", 10, y, 240, 22)
    row.Text = "Colour"
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.BackgroundTransparency = 1
    row.TextSize = 13
    local swatch = make("Frame", row, "Swatch", 214, 6, 20, 10)
    swatch.BorderSizePixel = 2
    swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    row.MouseEnter:Connect(function()
        swatch.BorderColor3 = library.libColor
    end)
    row.MouseLeave:Connect(function()
        swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    end)

    -- Match the Colours tab's compact panel, textures and dimensions.
    local panel = make("Frame", popup, "LinePicker", 10, y + 26, 137, 128)
    panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    panel.BorderSizePixel = 1
    panel.BorderColor3 = Color3.fromRGB(60, 60, 60)
    local title = make("TextButton", panel, "Title", 4, 2, 129, 15)
    title.Text = "Target Snap Line"
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SourceSans
    title.TextColor3 = Color3.fromRGB(120, 120, 120)
    title.TextStrokeTransparency = 0
    local function surface(name, x, width, asset)
        local frame = make("Frame", panel, name .. "Border", x, 22, width, 100)
        frame.BorderSizePixel = 2
        frame.BorderColor3 = Color3.fromRGB(60, 60, 60)
        local image = make("ImageButton", frame, name, 0, 0, width, 100)
        image.Image = "rbxassetid://" .. asset
        image.AutoButtonColor = false
        image.BorderSizePixel = 1
        image.BorderColor3 = Color3.new(0, 0, 0)
        return image
    end
    local square = surface("SaturationValue", 5, 100, "2615689005")
    local strip = surface("Hue", 111, 20, "2615692420")
    local field = make("TextBox", popup, "LineHex", 156, y + 48, 94, 25)
    field.Font = Enum.Font.Code
    field.TextColor3 = Color3.new(1, 1, 1)
    field.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    field.TextSize = 13
    field.BorderSizePixel = 1
    field.BorderColor3 = Color3.fromRGB(60, 60, 60)
    field.ClearTextOnFocus = false
    local h, s, v
    local function paint()
        square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        local active = Settings.TargetLineColour or Settings.TargetColour
        swatch.BackgroundColor3 = active
        field.Text = "#" .. active:ToHex():upper()
    end
    local function selectColour(colour)
        Settings.TargetLineColour = colour
        h, s, v = (colour or Settings.TargetColour):ToHSV()
        paint()
    end
    selectColour(Settings.TargetLineColour)
    field.FocusLost:Connect(function()
        local hex = field.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        if not hex then
            paint()
            library:notify("Enter a six-digit colour such as #8855E8")
        elseif
            hex:upper() ~= (Settings.TargetLineColour or Settings.TargetColour):ToHex():upper()
        then
            selectColour(Color3.fromHex(hex))
        else
            paint()
        end
    end)
    local reset = popupButton(popup, "Reset", 156, y + 80, 94, false, function()
        selectColour(nil)
    end)
    local function toggle()
        panel.Visible = not panel.Visible
        field.Visible = panel.Visible
        reset.Parent.Visible = panel.Visible
        popup.Size = UDim2.fromOffset(260, y + (panel.Visible and 166 or 32))
    end
    row.Activated:Connect(toggle)
    title.Activated:Connect(toggle)

    -- Sample only during a drag. Keep hue even when saturation or brightness is zero.
    local function bindDrag(control)
        control.MouseButton1Down:Connect(function()
            repeat
                local origin, size = control.AbsolutePosition, control.AbsoluteSize
                local vertical = math.clamp((mouse.Y - origin.Y) / size.Y, 0, 1)
                if control == strip then
                    h = vertical
                else
                    s = math.clamp((mouse.X - origin.X) / size.X, 0, 1)
                    v = 1 - vertical
                end
                Settings.TargetLineColour = Color3.fromHSV(h, s, v)
                paint()
                runService.RenderStepped:Wait()
            until not panel.Parent
                or not panel.Visible
                or not blocker.Visible
                or not windowActive
                or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
    end
    bindDrag(square)
    bindDrag(strip)
    return y + 160
end

function actions.openPopup(id)
    local entry = bindings[id]
    if not entry then
        return
    end
    if not currentPopup then
        actions.dismissColour()
        for _, panel in ipairs(library.toInvis) do
            panel.Visible = false
        end
        releaseHeld(bindings.Enabled)
        popup.Position = UDim2.fromOffset(mouse.X + 6, mouse.Y + 6)
    end
    currentPopup, listening = id, nil
    blocker.Visible = true
    for _, child in ipairs(popup:GetChildren()) do
        if child:IsA("GuiObject") and child ~= popupTitle and child ~= popupAccent then
            child:Destroy()
        end
    end
    popupTitle.Text = entry.title

    local function redraw()
        actions.openPopup(id)
    end
    popupButton(popup, "×", 225, 7, 25, false, actions.closePopup)
    for i, mode in ipairs({ "Toggle", "Hold", "Always" }) do
        popupButton(popup, mode, 10 + (i - 1) * 82, 40, 76, entry.mode == mode, function()
            setMode(entry, mode)
            redraw()
        end)
    end

    local keyButton
    keyButton = popupButton(popup, "Bind   " .. keyName(entry.key), 10, 72, 156, false, function()
        listening = id
        keyButton.Text = "Press a key…"
    end)
    popupButton(popup, "Clear", 172, 72, 78, false, function()
        entry.key = nil
        entry.held = false
        applyBinding(entry)
        redraw()
    end)
    local y = 104

    local function choice(title, callback, active)
        popupButton(popup, title, 10, y, 240, active, function()
            callback()
            redraw()
        end)
        y = y + 30
    end

    local function adjust(title, flag, step, minimum, maximum)
        local function change(amount)
            local value = math.clamp(flags[flag] + amount, minimum, maximum)
            findOption(flag).changeState(value)
            redraw()
        end
        popupButton(popup, "−", 10, y, 32, false, function()
            change(-step)
        end)
        local valueLabel = make("TextLabel", popup, "Value", 46, y, 168, 25)
        valueLabel.BackgroundTransparency = 1
        valueLabel.TextStrokeTransparency = 0
        valueLabel.TextSize = 13
        valueLabel.Text = title .. "  " .. tostring(flags[flag])
        popupButton(popup, "+", 218, y, 32, false, function()
            change(step)
        end)
        y = y + 30
    end
    if id == "TargetLine" then
        y = addLineColourPicker(y)
    elseif id == "ShowESP" then
        choice("Through walls  " .. (Settings.ThroughWalls and "ON" or "OFF"), function()
            Settings.ThroughWalls = not Settings.ThroughWalls
        end, Settings.ThroughWalls)
        for _, filter in ipairs({ "All", "Target", "Friendly", "Unassigned", "None" }) do
            local title = ({
                All = "All players",
                Target = "Only targets",
                Friendly = "Only friendlies",
                Unassigned = "Unassigned only",
                None = "None · hide all",
            })[filter]
            choice(title, function()
                Settings.HighlightFilter = filter
            end, Settings.HighlightFilter == filter)
        end
    elseif id == "Fly" then
        adjust("Flight speed", "FlySpeed", 5, 5, 200)
        local guide = make("TextLabel", popup, "Help", 10, y, 240, 24)
        guide.BackgroundTransparency = 1
        guide.TextStrokeTransparency = 0
        guide.Text = "WASD   Space ↑   Left Ctrl ↓"
        guide.TextSize = 12
        y = y + 28
    elseif id == "Noclip" then
        choice(
            "Include accessories  " .. (Settings.IncludeAccessories and "ON" or "OFF"),
            function()
                Settings.IncludeAccessories = not Settings.IncludeAccessories
            end,
            Settings.IncludeAccessories
        )
    elseif id == "Speed_Enabled" then
        adjust("Multiplier", "SpeedMultiplier", 1, 1, 35)
    elseif id == "Enabled" then
        for i, mode in ipairs({ "Camlock", "Mouse aim" }) do
            popupButton(
                popup,
                mode,
                10 + (i - 1) * 123,
                y,
                117,
                Settings.LockMode == mode,
                function()
                    Settings.LockMode = mode

                    redraw()
                end
            )
        end
        y = y + 30
        choice("Aim part   " .. Settings.AimPart, function()
            findOption("AimPart").changeState(
                Settings.AimPart == "Head" and "HumanoidRootPart" or "Head"
            )
        end)
    end
    popup.Size = UDim2.fromOffset(260, y + 6)
    actions.placePopup(popup.Position.X.Offset, popup.Position.Y.Offset)
end

local function inputKey(input)
    if
        input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
    then
        return input.UserInputType
    end
    if input.KeyCode ~= Enum.KeyCode.Unknown then
        return input.KeyCode
    end
    return nil
end

local function handleBinding(input, processed)
    local key = inputKey(input)
    if key == Enum.KeyCode.Escape and currentPopup then
        actions.closePopup()
        return
    end
    if not key or inputService:GetFocusedTextBox() then
        return
    end
    if listening then
        local id = listening
        if
            table.find({
                Enum.KeyCode.F4,
                Enum.KeyCode.F5,
                Enum.KeyCode.F6,
                Enum.KeyCode.Insert,
                Enum.KeyCode.Home,
                Enum.KeyCode.RightShift,
            }, key)
        then
            library:notify("Menu key is reserved")
            actions.openPopup(id)
            return
        end
        for otherId, entry in pairs(bindings) do
            if otherId ~= id and entry.key == key then
                library:notify("Already bound to " .. entry.title)
                actions.openPopup(id)
                return
            end
        end
        bindings[id].key = key
        bindings[id].draw()
        actions.openPopup(id)
        return
    end
    if processed or currentPopup or key == Settings.MenuKey then
        return
    end
    if key == Enum.KeyCode.RightShift and Settings.LockMode == "Mouse aim" then
        local entry = bindings.Enabled
        local option = findOption("Enabled")
        if option then
            option.changeState(not entry.armed)
        end
        return
    end
    if
        menu.Enabled
        and (key == Enum.UserInputType.MouseButton2 or key == Enum.UserInputType.MouseButton3)
    then
        local origin, size = menuFrame.AbsolutePosition, menuFrame.AbsoluteSize
        if
            mouse.X >= origin.X
            and mouse.X <= origin.X + size.X
            and mouse.Y >= origin.Y
            and mouse.Y <= origin.Y + size.Y
        then
            return
        end
    end
    for _, entry in pairs(bindings) do
        if entry.key == key then
            if entry.mode == "Hold" then
                entry.held = true
            elseif entry.mode == "Toggle" then
                entry.armed = not entry.armed
            end
            applyBinding(entry)
        end
    end
end

local function endBinding(input)
    local key = inputKey(input)
    if not key then
        return
    end
    for _, entry in pairs(bindings) do
        if entry.key == key and entry.held then
            entry.held = false
            applyBinding(entry)
        end
    end
end


local keyNames = {
    [Enum.KeyCode.LeftAlt] = "LALT",
    [Enum.KeyCode.RightAlt] = "RALT",
    [Enum.KeyCode.LeftControl] = "LCTRL",
    [Enum.KeyCode.RightControl] = "RCTRL",
    [Enum.KeyCode.LeftShift] = "LSHIFT",
    [Enum.KeyCode.RightShift] = "RSHIFT",
    [Enum.KeyCode.Underscore] = "_",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Question] = "?",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}

-- Tabs
function library:addTab(name)
    local newTab = pageTemplate:Clone()
    local newButton = buttonTemplate:Clone()

    table.insert(library.tabs, newTab)
    newTab.Parent = tabholder
    newTab.Visible = false

    table.insert(library.tabbuttons, newButton)
    newButton.Parent = tabviewer
    newButton.Modal = true
    newButton.Visible = true
    newButton.Caption.Text = name
    newButton.MouseButton1Click:Connect(function()
        for _, v in next, library.tabs do
            v.Visible = v == newTab
        end
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
        for _, v in next, library.tabbuttons do
            local state = v == newButton
            v.element.Visible = state
            v.Caption.TextColor3 = state and Color3.fromRGB(244, 244, 244) or Color3.fromRGB(144, 144, 144)
        end
    end)

    local tab = {}
    local groupCount = 0
    local jigCount = 0
    local topStuff = 2000

    function tab:createGroup(pos, groupname)
        local groupbox = Instance.new("Frame")
        local grouper = Instance.new("Frame")
        local UIListLayout = Instance.new("UIListLayout")
        local UIPadding = Instance.new("UIPadding")
        local element = Instance.new("Frame")
        local title = Instance.new("TextLabel")
        local backframe = Instance.new("Frame")

        groupCount = groupCount - 1

        groupbox.Parent = newTab[pos]
        groupbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        groupbox.BorderColor3 = Color3.fromRGB(50, 50, 50)
        groupbox.BorderSizePixel = 2
        groupbox.Size = UDim2.new(0, 215, 0, 8)
        groupbox.ZIndex = 100 + groupCount

        grouper.Parent = groupbox
        grouper.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        grouper.BorderColor3 = Color3.fromRGB(0, 0, 0)
        grouper.Size = UDim2.new(1, 0, 1, 0)

        UIListLayout.Parent = grouper
        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

        UIPadding.Parent = grouper
        UIPadding.PaddingBottom = UDim.new(0, 4)
        UIPadding.PaddingTop = UDim.new(0, 7)

        element.Name = "element"
        element.Parent = groupbox
        element.BackgroundColor3 = library.libColor
        element.BorderSizePixel = 0
        element.Size = UDim2.new(1, 0, 0, 1)

        title.Parent = groupbox
        title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        title.BackgroundTransparency = 1
        title.BorderSizePixel = 0
        title.Position = UDim2.new(0, 17, 0, 0)
        title.ZIndex = 2
        title.Font = Enum.Font.Code
        title.Text = groupname or ""
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.TextSize = 13
        title.TextStrokeTransparency = 0
        title.TextXAlignment = Enum.TextXAlignment.Left

        backframe.Parent = groupbox
        backframe.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        backframe.BorderSizePixel = 0
        backframe.Position = UDim2.new(0, 10, 0, -2)
        backframe.Size = UDim2.new(0, 13 + title.TextBounds.X, 0, 3)

        local group = {}

        function group:addToggle(args)
            if not args.flag and args.text then
                args.flag = args.text
            end
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on recent toggle")
                return nil
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 20)

            local toggleframe = Instance.new("Frame")
            local tobble = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            jigCount = jigCount - 1
            library.multiZindex = library.multiZindex - 1

            toggleframe.Name = "toggleframe"
            toggleframe.Parent = grouper
            toggleframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            toggleframe.BackgroundTransparency = 1
            toggleframe.BorderSizePixel = 0
            toggleframe.Size = UDim2.new(1, 0, 0, 20)
            toggleframe.ZIndex = library.multiZindex

            tobble.Name = "tobble"
            tobble.Parent = toggleframe
            tobble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            tobble.BorderColor3 = Color3.fromRGB(0, 0, 0)
            tobble.BorderSizePixel = 3
            tobble.Position = UDim2.new(0.0299999993, 0, 0.272000015, 0)
            tobble.Size = UDim2.new(0, 10, 0, 10)

            mid.Name = "mid"
            mid.Parent = tobble
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(60, 60, 60)
            mid.BorderSizePixel = 2
            mid.Size = UDim2.new(0, 10, 0, 10)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(0, 10, 0, 10)

            text.Name = "text"
            text.Parent = toggleframe
            text.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0, 22, 0, 0)
            text.Size = UDim2.new(0, 0, 1, 2)
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(155, 155, 155)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = toggleframe
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            if args.disabled then
                button.Visible = false
                text.TextColor3 = library.disabledcolor
                text.Text = args.text
                return nil
            end

            local id = args.flag
            local entry = {
                title = args.text or id,
                key = defaultKeys[id],
                mode = id == "Enabled" and "Hold" or "Toggle",
                armed = flags[id] == true,
                held = false,
            }
            bindings[id] = entry
            local badge = make("TextLabel", toggleframe, "Binding", 163, 0, 46, 20)
            badge.BackgroundTransparency = 1
            badge.TextXAlignment = Enum.TextXAlignment.Right
            badge.TextSize = 11
            badge.TextTruncate = Enum.TextTruncate.AtEnd
            badge.ZIndex = 2

            function entry.draw()
                local selected = entry.armed or entry.mode == "Always"
                front.Name = selected and "accent" or "back"
                front.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(35, 35, 35)
                text.TextColor3 = selected and Color3.fromRGB(244, 244, 244)
                    or Color3.fromRGB(144, 144, 144)
                badge.TextColor3 = flags[id] and library.libColor or Color3.fromRGB(160, 160, 170)
                badge.Text = entry.mode == "Always" and "Always"
                    or (entry.key and keyName(entry.key) or "···")
                if keyLabels[id] then
                    keyLabels[id].Text = entry.title .. "  " .. badge.Text
                end
            end

            function entry.apply(value)
                library.flags[id] = value
                if args.callback then
                    args.callback(value)
                end
            end

            local function setToggle(value)
                if entry.mode == "Always" and not value then
                    entry.mode = "Toggle"
                end
                entry.armed = value == true
                applyBinding(entry)
            end
            button.MouseButton1Click:Connect(function()
                setToggle(not entry.armed)
            end)
            button.MouseButton2Click:Connect(function()
                actions.openPopup(id)
            end)
            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)
            library.options[id] = {
                type = "toggle",
                changeState = setToggle,
                skipflag = args.skipflag,
                oldargs = args,
            }
            applyBinding(entry)
            local toggle = {}

            function toggle:addKeybind(controlArgs)
                if not controlArgs.flag then
                    warn(
                        "⚠️ incorrect arguments ⚠️ - missing controlArgs on toggle:keybind"
                    )
                    return
                end

                local waitingForKey = false

                local keybind = Instance.new("Frame")
                local keyButton = Instance.new("TextButton")

                keybind.Parent = toggleframe
                keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                keybind.BackgroundTransparency = 1
                keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
                keybind.BorderSizePixel = 0
                keybind.Position = UDim2.new(0.720000029, 4, 0.272000015, 0)
                keybind.Size = UDim2.new(0, 51, 0, 10)

                keyButton.Parent = keybind
                keyButton.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
                keyButton.BackgroundTransparency = 1
                keyButton.BorderSizePixel = 0
                keyButton.Position = UDim2.new(-0.270902753, 0, 0, 0)
                keyButton.Size = UDim2.new(1.27090275, 0, 1, 0)
                keyButton.Font = Enum.Font.Code
                keyButton.Text = ""
                keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                keyButton.TextSize = 13
                keyButton.TextStrokeTransparency = 0
                keyButton.TextXAlignment = Enum.TextXAlignment.Right

                local function updateValue(val)
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = val
                    keyButton.Text = keyNames[val] or val.Name
                end
                connect(inputService.InputBegan, function(input)
                    local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                        or input.KeyCode
                    if waitingForKey then
                        if not table.find(library.blacklisted, key) then
                            waitingForKey = false
                            library.flags[controlArgs.flag] = key
                            keyButton.Text = keyNames[key] or key.Name
                            keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                        end
                    end
                    if
                        not waitingForKey
                        and key == library.flags[controlArgs.flag]
                        and controlArgs.callback
                    then
                        controlArgs.callback()
                    end
                end)

                keyButton.MouseButton1Click:Connect(function()
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                    keyButton.Text = "--"
                    keyButton.TextColor3 = library.libColor
                    waitingForKey = true
                end)

                library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                library.options[controlArgs.flag] = {
                    type = "keybind",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.key or Enum.KeyCode.Unknown)
            end

            function toggle:addColorpicker(controlArgs)
                if not controlArgs.flag and controlArgs.text then
                    controlArgs.flag = controlArgs.text
                end
                if not controlArgs.flag then
                    warn("⚠️ incorrect arguments ⚠️")
                    return
                end

                local colorpicker = Instance.new("Frame")
                local pickerMid = Instance.new("Frame")
                local pickerFront = Instance.new("Frame")
                local button2 = Instance.new("TextButton")
                local colorFrame = Instance.new("Frame")
                local colorFrame_2 = Instance.new("Frame")
                local hueframe = Instance.new("Frame")
                local main = Instance.new("Frame")
                local hue = Instance.new("ImageLabel")
                local pickerframe = Instance.new("Frame")
                local main_2 = Instance.new("Frame")
                local picker = Instance.new("ImageLabel")
                local clr = Instance.new("Frame")
                local copy = Instance.new("TextButton")

                library.multiZindex = library.multiZindex - 1
                jigCount = jigCount - 1
                topStuff = topStuff - 1 --controlArgs.second

                colorpicker.Parent = toggleframe
                if controlArgs.inline then
                    -- Keep the key badge and toggle hit area clear of the colour swatch.
                    badge.Position = UDim2.new(1, -89, 0, 0)
                    button.Size = UDim2.new(1, -38, 1, 0)
                    colorpicker.ZIndex = 3
                    colorFrame.ZIndex = 4
                end
                colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorpicker.BorderSizePixel = 3
                colorpicker.Position = controlArgs.second
                        and UDim2.new(0.720000029, 4, 0.272000015, 0)
                    or UDim2.new(0.860000014, 4, 0.272000015, 0)
                if controlArgs.inline then
                    colorpicker.Position = UDim2.new(1, -33, 0, 5)
                end
                colorpicker.Size = UDim2.new(0, 20, 0, 10)

                pickerMid.Name = "mid"
                pickerMid.Parent = colorpicker
                pickerMid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
                pickerMid.BorderColor3 = Color3.fromRGB(60, 60, 60)
                pickerMid.BorderSizePixel = 2
                pickerMid.Size = UDim2.new(1, 0, 1, 0)

                pickerFront.Name = "front"
                pickerFront.Parent = pickerMid
                pickerFront.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
                pickerFront.BorderColor3 = Color3.fromRGB(0, 0, 0)
                pickerFront.Size = UDim2.new(1, 0, 1, 0)

                button2.Name = "button2"
                button2.Parent = pickerFront
                button2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                button2.BackgroundTransparency = 1
                button2.Size = UDim2.new(1, 0, 1, 0)
                button2.Text = ""
                button2.Font = Enum.Font.SourceSans
                button2.TextColor3 = Color3.fromRGB(0, 0, 0)
                button2.TextSize = 14

                colorFrame.Name = "colorFrame"
                colorFrame.Parent = toggleframe
                colorFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorFrame.BorderSizePixel = 2
                colorFrame.Position = UDim2.new(0.101092957, 0, 0.75, 0)
                if controlArgs.inline then colorFrame.Position = UDim2.fromOffset(20, 21) end
                colorFrame.Size = UDim2.new(0, 137, 0, 128)

                colorFrame_2.Name = "colorFrame"
                colorFrame_2.Parent = colorFrame
                colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                colorFrame_2.BorderColor3 = Color3.fromRGB(60, 60, 60)
                colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

                hueframe.Name = "hueframe"
                hueframe.Parent = colorFrame_2
                hueframe.Parent = colorFrame_2
                hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                hueframe.BorderColor3 = Color3.fromRGB(60, 60, 60)
                hueframe.BorderSizePixel = 2
                hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
                hueframe.Size = UDim2.new(0, 100, 0, 100)

                main.Name = "main"
                main.Parent = hueframe
                main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
                main.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main.Size = UDim2.new(0, 100, 0, 100)
                main.ZIndex = 6

                picker.Name = "picker"
                picker.Parent = main
                picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
                picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                picker.BorderSizePixel = 0
                picker.Size = UDim2.new(0, 100, 0, 100)
                picker.ZIndex = 104
                picker.Image = "rbxassetid://2615689005"

                pickerframe.Name = "pickerframe"
                pickerframe.Parent = colorFrame
                pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                pickerframe.BorderColor3 = Color3.fromRGB(60, 60, 60)
                pickerframe.BorderSizePixel = 2
                pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
                pickerframe.Size = UDim2.new(0, 20, 0, 100)

                main_2.Name = "main"
                main_2.Parent = pickerframe
                main_2.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
                main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main_2.Size = UDim2.new(0, 20, 0, 100)
                main_2.ZIndex = 6

                hue.Name = "hue"
                hue.Parent = main_2
                hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
                hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                hue.BorderSizePixel = 0
                hue.Size = UDim2.new(0, 20, 0, 100)
                hue.ZIndex = 104
                hue.Image = "rbxassetid://2615692420"

                clr.Name = "clr"
                clr.Parent = colorFrame
                clr.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                clr.BackgroundTransparency = 1
                clr.BorderColor3 = Color3.fromRGB(60, 60, 60)
                clr.BorderSizePixel = 2
                clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
                clr.Size = UDim2.new(0, 129, 0, 14)
                clr.ZIndex = 5

                copy.Name = "copy"
                copy.Parent = clr
                copy.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
                copy.BackgroundTransparency = 1
                copy.BorderSizePixel = 0
                copy.Size = UDim2.new(0, 129, 0, 14)
                copy.ZIndex = 5
                copy.Font = Enum.Font.SourceSans
                copy.Text = controlArgs.text or controlArgs.flag
                copy.TextColor3 = Color3.fromRGB(100, 100, 100)
                copy.TextSize = 14
                copy.TextStrokeTransparency = 0

                copy.MouseButton1Click:Connect(
                    function() -- "  "..controlArgs.text or "  "..controlArgs.flag
                        actions.dismissColour()
                    end
                )

                button2.MouseButton1Click:Connect(function()
                    actions.toggleColour(colorFrame, button2)
                    pickerMid.BorderColor3 = Color3.fromRGB(60, 60, 60)
                end)

                button2.MouseEnter:Connect(function()
                    pickerMid.BorderColor3 = library.libColor
                end)
                button2.MouseLeave:Connect(function()
                    pickerMid.BorderColor3 = Color3.fromRGB(60, 60, 60)
                end)

                local function updateValue(value, fakevalue)
                    if typeof(value) == "table" then
                        value = fakevalue
                    end
                    library.flags[controlArgs.flag] = value
                    pickerFront.BackgroundColor3 = value
                    if controlArgs.callback then
                        controlArgs.callback(value)
                    end
                end

                actions.bindColour(colorFrame, hue, picker, controlArgs.flag, updateValue)
                table.insert(library.toInvis, colorFrame)
                library.flags[controlArgs.flag] = Color3.new(1, 1, 1)
                library.options[controlArgs.flag] = {
                    type = "colorpicker",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.color or Color3.new(1, 1, 1))
            end
            return toggle
        end

        -- Buttons
        function group:addButton(args)
            if not args.callback or not args.text then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 22)

            local buttonframe = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local gradient = Instance.new("UIGradient")

            buttonframe.Name = "buttonframe"
            buttonframe.Parent = grouper
            buttonframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            buttonframe.BackgroundTransparency = 1
            buttonframe.BorderSizePixel = 0
            buttonframe.Size = UDim2.new(1, 0, 0, 21)

            bg.Name = "bg"
            bg.Parent = buttonframe
            bg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 2
            bg.Position = UDim2.new(0.0299999993, -1, 0.140000001, 0)
            bg.Size = UDim2.new(0, 205, 0, 15)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            main.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.Code
            button.Text = args.text or args.flag
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
            button.TextSize = 13
            button.TextStrokeTransparency = 0

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(171, 171, 171)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    args.callback()
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)
            return button
        end

        -- A single preset-aware button for cyclic choices.
        function group:addChoice(title, flag, values, callback)
            local control

            local function set(value)
                local index = table.find(values, value) or 1
                local choice = values[index]
                flags[flag] = choice
                local display = type(choice) == "string" and choice or choice.Name
                control.Text = title .. "  •  " .. display
                if callback then
                    callback(choice)
                end
            end
            control = group:addButton({
                text = title,
                callback = function()
                    local i = table.find(values, flags[flag]) or 0
                    set(values[i % #values + 1])
                end,
            })
            library.options[flag] = { type = "choice", values = values, changeState = set }
            set(flags[flag])
        end

        -- Sliders
        function group:addSlider(args, sub)
            sub = sub or ""
            args.min = args.min or 0
            if not args.flag or not args.max then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 30)

            local slider = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local fill = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local valuetext = Instance.new("TextBox")
            local UIGradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            slider.Name = "slider"
            slider.Parent = grouper
            slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            slider.BackgroundTransparency = 1
            slider.BorderSizePixel = 0
            slider.Size = UDim2.new(1, 0, 0, 30)

            bg.Name = "bg"
            bg.Parent = slider
            bg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 2
            bg.Position = UDim2.new(0.0299999993, -1, 0, 16)
            bg.Size = UDim2.new(0, 205, 0, 10)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            main.BorderColor3 = Color3.fromRGB(50, 50, 50)
            main.Size = UDim2.new(1, 0, 1, 0)

            fill.Name = "fill"
            fill.Parent = main
            fill.BackgroundColor3 = library.libColor
            fill.BackgroundTransparency = 0.2
            fill.BorderColor3 = Color3.fromRGB(60, 60, 60)
            fill.BorderSizePixel = 0
            fill.Size = UDim2.new(0.617238641, 13, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.fromScale(1, 1)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            valuetext.Parent = slider
            valuetext.Size = UDim2.fromOffset(72, 15)
            valuetext.TextXAlignment = Enum.TextXAlignment.Right
            valuetext.ClearTextOnFocus = false
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.fromOffset(137, 0)
            valuetext.Font = Enum.Font.Code
            valuetext.Text = "0.9172/10"
            valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 0

            UIGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(113, 113, 113)),
            })
            UIGradient.Rotation = 90
            UIGradient.Parent = main

            text.Name = "text"
            text.Parent = slider
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            local entered = false
            local scrolling = false

            local function updateValue(value)
                if library.colorpicking then
                    return
                end

                local step = args.step or 1
                value = math.clamp(math.floor(value / step + 0.5) * step, args.min, args.max)
                local fraction = (value - args.min) / (args.max - args.min)
                if fraction > 0 then
                    fill:TweenSize(
                        UDim2.new(fraction, 0, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                else
                    fill:TweenSize(
                        UDim2.new(0, 1, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                end
                valuetext.Text = value .. sub
                library.flags[args.flag] = value
                if args.callback then
                    args.callback(value)
                end
            end
            valuetext.Focused:Connect(function()
                valuetext.Text = tostring(flags[args.flag])
            end)
            valuetext.FocusLost:Connect(function()
                local value = tonumber(valuetext.Text)
                if not value or value ~= value then
                    value = flags[args.flag]
                end
                updateValue(value)
            end)

            local function updateScroll()
                if scrolling or library.scrolling or not newTab.Visible or library.colorpicking then
                    return
                end
                while
                    inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    and menu.Enabled
                do
                    runService.RenderStepped:Wait()
                    library.scrolling = true
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                    scrolling = true
                    local value = args.min
                        + ((mouse.X - button.AbsolutePosition.X) / button.AbsoluteSize.X)
                            * (args.max - args.min)
                    if value < 0 then
                        value = 0
                    end
                    if value > args.max then
                        value = args.max
                    end
                    if value < args.min then
                        value = args.min
                    end
                    updateValue(value)
                end
                if scrolling and not entered then
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
                if not menu.Enabled then
                    entered = false
                end
                scrolling = false
                library.scrolling = false
            end
            button.MouseEnter:Connect(function()
                if library.colorpicking then
                    return
                end
                if scrolling or entered then
                    return
                end
                entered = true
                main.BorderColor3 = library.libColor
            end)
            button.MouseButton1Down:Connect(updateScroll)
            button.MouseLeave:Connect(function()
                entered = false
                main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)

            library.options[args.flag] = {
                type = "slider",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }
            updateValue(args.value or 0)
        end

        -- Text inputs
        function group:addTextbox(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 35)

            local textbox = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local box = Instance.new("TextBox")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            box:GetPropertyChangedSignal("Text"):Connect(function(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = box.Text

                if args.callback then
                    args.callback()
                end
            end)
            textbox.Name = "textbox"
            textbox.Parent = grouper
            textbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            textbox.BackgroundTransparency = 1
            textbox.BorderSizePixel = 0
            textbox.Size = UDim2.new(1, 0, 0, 35)
            textbox.ZIndex = 10

            bg.Name = "bg"
            bg.Parent = textbox
            bg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 2
            bg.Position = UDim2.new(0.0299999993, -1, 0, 16)
            bg.Size = UDim2.new(0, 205, 0, 15)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            box.Name = "box"
            box.Parent = main
            box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            box.BackgroundTransparency = 1
            box.Selectable = false
            box.Size = UDim2.new(1, 0, 1, 0)
            box.Font = Enum.Font.Code
            box.Text = args.value or ""
            box.TextColor3 = Color3.fromRGB(255, 255, 255)
            box.TextSize = 13
            box.TextStrokeTransparency = 0
            box.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(171, 171, 171)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = textbox
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            library.flags[args.flag] = args.value or ""
            library.options[args.flag] = {
                type = "textbox",
                changeState = function(value)
                    library.flags[args.flag] = value
                    box.Text = value
                end,
                skipflag = args.skipflag,
                oldargs = args,
            }
        end

        -- Dividers
        function group:addDivider(args)
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 10)

            local div = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")

            div.Name = "div"
            div.Parent = grouper
            div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            div.BackgroundTransparency = 1
            div.BorderSizePixel = 0
            div.Position = UDim2.new(0, 0, 0.743662, 0)
            div.Size = UDim2.new(0, 202, 0, 10)

            bg.Name = "bg"
            bg.Parent = div
            bg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 2
            bg.Position = UDim2.new(0.0240000002, 0, 0, 4)
            bg.Size = UDim2.new(0, 191, 0, 1)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            main.Size = UDim2.new(0, 191, 0, 1)
        end

        -- Dropdown lists
        function group:addList(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 35)

            library.multiZindex = library.multiZindex - 1

            local list = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local button = Instance.new("TextButton")
            local dumbtriangle = Instance.new("ImageLabel")
            local valuetext = Instance.new("TextLabel")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            local frame = Instance.new("Frame")
            local holder = Instance.new("Frame")
            local UIListLayout = Instance.new("UIListLayout")

            list.Name = "list"
            list.Parent = grouper
            list.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list.BackgroundTransparency = 1
            list.BorderSizePixel = 0
            list.Size = UDim2.new(1, 0, 0, 35)
            list.ZIndex = library.multiZindex

            bg.Name = "bg"
            bg.Parent = list
            bg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 2
            bg.Position = UDim2.new(0.0299999993, -1, 0, 16)
            bg.Size = UDim2.new(0, 205, 0, 15)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.new(0, 191, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            dumbtriangle.Name = "dumbtriangle"
            dumbtriangle.Parent = main
            dumbtriangle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BackgroundTransparency = 1
            dumbtriangle.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BorderSizePixel = 0
            dumbtriangle.Position = UDim2.new(1, -11, 0.5, -3)
            dumbtriangle.Size = UDim2.new(0, 7, 0, 6)
            dumbtriangle.ZIndex = 3
            dumbtriangle.Image = "rbxassetid://8532000591"

            valuetext.Name = "valuetext"
            valuetext.Parent = main
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(0.00200000009, 2, 0, 7)
            valuetext.ZIndex = 2
            valuetext.Font = Enum.Font.Code
            valuetext.Text = ""
            valuetext.TextColor3 = Color3.fromRGB(244, 244, 244)
            valuetext.TextSize = 13
            valuetext.TextStrokeTransparency = 0
            valuetext.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(171, 171, 171)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = list
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            frame.Name = "frame"
            frame.Parent = list
            frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 2
            frame.Position = UDim2.new(0.0299999993, -1, 0.605000019, 15)
            frame.Size = UDim2.new(0, 203, 0, 0)
            frame.Visible = false
            frame.ZIndex = library.multiZindex

            holder.Name = "holder"
            holder.Parent = frame
            holder.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            holder.BorderColor3 = Color3.fromRGB(60, 60, 60)
            holder.Size = UDim2.new(1, 0, 1, 0)

            UIListLayout.Parent = holder
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

            local function updateValue(value)
                if value == nil then
                    valuetext.Text = "nil"
                    return
                end
                if args.multiselect then
                    if type(value) == "string" then
                        if not table.find(library.options[args.flag].values, value) then
                            return
                        end
                        if table.find(library.flags[args.flag], value) then
                            for i, v in pairs(library.flags[args.flag]) do
                                if v == value then
                                    table.remove(library.flags[args.flag], i)
                                end
                            end
                        else
                            table.insert(library.flags[args.flag], value)
                        end
                    else
                        library.flags[args.flag] = value
                    end

                    local buttonText = ""
                    for i, v in pairs(library.flags[args.flag]) do
                        local jig = i ~= #library.flags[args.flag] and "," or ""
                        buttonText = buttonText .. v .. jig
                    end
                    if buttonText == "" then
                        buttonText = "..."
                    end
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            for _, choice in next, library.flags[args.flag] do
                                if v.Name == choice then
                                    v.off.TextColor3 = Color3.new(1, 1, 1)
                                end
                            end
                        end
                    end
                    valuetext.Text = buttonText
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                else
                    if not table.find(library.options[args.flag].values, value) then
                        value = library.options[args.flag].values[1]
                    end
                    library.flags[args.flag] = value
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            if v.Name == library.flags[args.flag] then
                                v.off.TextColor3 = Color3.new(1, 1, 1)
                            end
                        end
                    end
                    frame.Visible = false
                    if library.flags[args.flag] then
                        valuetext.Text = library.flags[args.flag]
                        if args.callback then
                            args.callback(library.flags[args.flag])
                        end
                    end
                end
            end

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                    frame.Size = UDim2.new(0, 203, 0, 0)
                end
                for _, v in pairs(tbl) do
                    frame.Size = frame.Size + UDim2.new(0, 0, 0, 20)

                    local option = Instance.new("Frame")
                    local button_2 = Instance.new("TextButton")
                    local text_2 = Instance.new("TextLabel")

                    option.Name = v
                    option.Parent = holder
                    option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    option.BackgroundTransparency = 1
                    option.Size = UDim2.new(1, 0, 0, 20)

                    button_2.Name = "button"
                    button_2.Parent = option
                    button_2.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                    button_2.BackgroundTransparency = 0.85
                    button_2.BorderSizePixel = 0
                    button_2.Size = UDim2.new(1, 0, 1, 0)
                    button_2.Font = Enum.Font.SourceSans
                    button_2.Text = ""
                    button_2.TextColor3 = Color3.fromRGB(0, 0, 0)
                    button_2.TextSize = 14

                    text_2.Name = "off"
                    text_2.Parent = option
                    text_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text_2.BackgroundTransparency = 1
                    text_2.Position = UDim2.new(0, 4, 0, 0)
                    text_2.Size = UDim2.new(0, 0, 1, 0)
                    text_2.Font = Enum.Font.Code
                    text_2.Text = v
                    text_2.TextColor3 = args.multiselect and Color3.new(0.65, 0.65, 0.65)
                        or Color3.new(1, 1, 1)
                    text_2.TextSize = 14
                    text_2.TextStrokeTransparency = 0
                    text_2.TextXAlignment = Enum.TextXAlignment.Left

                    button_2.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    frame.Visible = not frame.Visible
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)

            table.insert(library.toInvis, frame)
            library.flags[args.flag] = args.multiselect and {} or ""
            library.options[args.flag] = {
                type = "list",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Preset list
        function group:addConfigbox(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 138)
            library.multiZindex = library.multiZindex - 1

            local list2 = Instance.new("Frame")
            local frame = Instance.new("Frame")
            local main = Instance.new("Frame")
            local holder = Instance.new("ScrollingFrame")
            local UIListLayout = Instance.new("UIListLayout")
            local dwn = Instance.new("ImageLabel")
            local up = Instance.new("ImageLabel")

            list2.Name = "list2"
            list2.Parent = grouper
            list2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list2.BackgroundTransparency = 1
            list2.BorderSizePixel = 0
            list2.Position = UDim2.new(0, 0, 0.108108111, 0)
            list2.Size = UDim2.new(1, 0, 0, 138)

            frame.Name = "frame"
            frame.Parent = list2
            frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 2
            frame.Position = UDim2.new(0.0299999993, -1, 0.0439999998, 0)
            frame.Size = UDim2.new(0, 205, 0, 128)

            main.Name = "main"
            main.Parent = frame
            main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            main.BorderColor3 = Color3.fromRGB(60, 60, 60)
            main.Size = UDim2.new(1, 0, 1, 0)

            holder.Name = "holder"
            holder.Parent = main
            holder.Active = true
            holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Position = UDim2.new(0, 0, 0.00571428565, 0)
            holder.Size = UDim2.new(1, 0, 1, 0)
            holder.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.CanvasSize = UDim2.new(0, 0, 0, 0)
            holder.ScrollBarThickness = 0
            holder.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
            holder.ScrollingEnabled = true
            holder.ScrollBarImageTransparency = 0

            UIListLayout.Parent = holder

            dwn.Name = "dwn"
            dwn.Parent = frame
            dwn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BackgroundTransparency = 1
            dwn.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BorderSizePixel = 0
            dwn.Position = UDim2.new(0.930000007, 4, 1, -9)
            dwn.Size = UDim2.new(0, 7, 0, 6)
            dwn.ZIndex = 3
            dwn.Image = "rbxassetid://8548723563"
            dwn.Visible = false

            up.Name = "up"
            up.Parent = frame
            up.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            up.BackgroundTransparency = 1
            up.BorderColor3 = Color3.fromRGB(0, 0, 0)
            up.BorderSizePixel = 0
            up.Position = UDim2.new(0, 3, 0, 3)
            up.Size = UDim2.new(0, 7, 0, 6)
            up.ZIndex = 3
            up.Image = "rbxassetid://8548757311"
            up.Visible = false

            local function updateValue(value)
                if value == nil then
                    return
                end
                if not table.find(library.options[args.flag].values, value) then
                    value = library.options[args.flag].values[1]
                end
                library.flags[args.flag] = value

                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        if v.text.Text == library.flags[args.flag] then
                            v.text.TextColor3 = library.libColor
                        else
                            v.text.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                    end
                end
                if library.flags[args.flag] then
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                end
                holder.Visible = true
            end
            holder:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                up.Visible = (holder.CanvasPosition.Y > 1)
                dwn.Visible = (
                    holder.CanvasPosition.Y + 1
                    < (holder.AbsoluteCanvasSize.Y - holder.AbsoluteSize.Y)
                )
            end)

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                end
                for _, v in pairs(tbl) do
                    local item = Instance.new("Frame")
                    local button = Instance.new("TextButton")
                    local text = Instance.new("TextLabel")

                    item.Name = v
                    item.Parent = holder
                    item.Active = true
                    item.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    item.BackgroundTransparency = 1
                    item.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    item.BorderSizePixel = 0
                    item.Size = UDim2.new(1, 0, 0, 18)

                    button.Parent = item
                    button.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
                    button.BackgroundTransparency = 1
                    button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    button.BorderSizePixel = 0
                    button.Size = UDim2.new(1, 0, 1, 0)
                    button.Text = ""
                    button.TextTransparency = 1

                    text.Name = "text"
                    text.Parent = item
                    text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text.BackgroundTransparency = 1
                    text.Size = UDim2.new(1, 0, 0, 18)
                    text.Font = Enum.Font.Code
                    text.Text = v
                    text.TextColor3 = Color3.fromRGB(255, 255, 255)
                    text.TextSize = 14
                    text.TextStrokeTransparency = 0

                    button.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end

                holder.Visible = true
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            library.flags[args.flag] = ""
            library.options[args.flag] = {
                type = "cfg",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Colour pickers
        function group:addColorpicker(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 20)

            library.multiZindex = library.multiZindex - 1
            jigCount = jigCount - 1
            topStuff = topStuff - 1

            local colorpicker = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local colorpicker_2 = Instance.new("Frame")
            local button = Instance.new("TextButton")

            local colorFrame = Instance.new("Frame")
            local colorFrame_2 = Instance.new("Frame")
            local hueframe = Instance.new("Frame")
            local main = Instance.new("Frame")
            local hue = Instance.new("ImageLabel")
            local pickerframe = Instance.new("Frame")
            local main_2 = Instance.new("Frame")
            local picker = Instance.new("ImageLabel")
            local clr = Instance.new("Frame")
            local copy = Instance.new("TextButton")

            colorpicker.Name = "colorpicker"
            colorpicker.Parent = grouper
            colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker.BackgroundTransparency = 1
            colorpicker.BorderSizePixel = 0
            colorpicker.Size = UDim2.new(1, 0, 0, 20)
            colorpicker.ZIndex = topStuff

            text.Name = "text"
            text.Parent = colorpicker
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.fromOffset(9,10)
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorpicker_2.Name = "colorpicker"
            colorpicker_2.Parent = colorpicker
            colorpicker_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorpicker_2.BorderSizePixel = 3
            colorpicker_2.Position = UDim2.new(1, -33, 0, 5)
            colorpicker_2.Size = UDim2.new(0, 20, 0, 10)

            mid.Name = "mid"
            mid.Parent = colorpicker_2
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(60, 60, 60)
            mid.BorderSizePixel = 2
            mid.Size = UDim2.new(1, 0, 1, 0)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Position = UDim2.fromOffset(4,2)
            button.Size = UDim2.new(1,-8,0,16)
            button.AutoButtonColor = false
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.ZIndex = 2
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorFrame.Name = "colorFrame"
            colorFrame.Parent = colorpicker
            colorFrame.ZIndex = 3
            colorFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorFrame.BorderSizePixel = 2
            colorFrame.Position = UDim2.fromOffset(20,21)
            colorFrame.Size = UDim2.new(0, 137, 0, 128)

            colorFrame_2.Name = "colorFrame"
            colorFrame_2.Parent = colorFrame
            colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            colorFrame_2.BorderColor3 = Color3.fromRGB(60, 60, 60)
            colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

            hueframe.Name = "hueframe"
            hueframe.Parent = colorFrame_2
            hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            hueframe.BorderColor3 = Color3.fromRGB(60, 60, 60)
            hueframe.BorderSizePixel = 2
            hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
            hueframe.Size = UDim2.new(0, 100, 0, 100)

            main.Name = "main"
            main.Parent = hueframe
            main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            main.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main.Size = UDim2.new(0, 100, 0, 100)
            main.ZIndex = 6

            picker.Name = "picker"
            picker.Parent = main
            picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
            picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
            picker.BorderSizePixel = 0
            picker.Size = UDim2.new(0, 100, 0, 100)
            picker.ZIndex = 104
            picker.Image = "rbxassetid://2615689005"

            pickerframe.Name = "pickerframe"
            pickerframe.Parent = colorFrame
            pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            pickerframe.BorderColor3 = Color3.fromRGB(60, 60, 60)
            pickerframe.BorderSizePixel = 2
            pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
            pickerframe.Size = UDim2.new(0, 20, 0, 100)

            main_2.Name = "main"
            main_2.Parent = pickerframe
            main_2.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main_2.Size = UDim2.new(0, 20, 0, 100)
            main_2.ZIndex = 6

            hue.Name = "hue"
            hue.Parent = main_2
            hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
            hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
            hue.BorderSizePixel = 0
            hue.Size = UDim2.new(0, 20, 0, 100)
            hue.ZIndex = 104
            hue.Image = "rbxassetid://2615692420"

            clr.Name = "clr"
            clr.Parent = colorFrame
            clr.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            clr.BackgroundTransparency = 1
            clr.BorderColor3 = Color3.fromRGB(60, 60, 60)
            clr.BorderSizePixel = 2
            clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
            clr.Size = UDim2.new(0, 129, 0, 14)
            clr.ZIndex = 5

            copy.Name = "copy"
            copy.Parent = clr
            copy.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
            copy.BackgroundTransparency = 1
            copy.BorderSizePixel = 0
            copy.Size = UDim2.new(0, 129, 0, 14)
            copy.ZIndex = 5
            copy.Font = Enum.Font.SourceSans
            copy.Text = args.text or args.flag
            copy.TextColor3 = Color3.fromRGB(100, 100, 100)
            copy.TextSize = 14
            copy.TextStrokeTransparency = 0

            copy.MouseButton1Click:Connect(function()
                actions.dismissColour()
            end)

            button.MouseButton1Click:Connect(function()
                actions.toggleColour(colorFrame, button)
                mid.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)

            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(60, 60, 60)
            end)

            local function updateValue(value, fakevalue)
                if typeof(value) == "table" then
                    value = fakevalue
                end
                library.flags[args.flag] = value
                front.BackgroundColor3 = value
                if args.callback then
                    args.callback(value)
                end
            end

            actions.bindColour(colorFrame, hue, picker, args.flag, updateValue)
            table.insert(library.toInvis, colorFrame)
            library.flags[args.flag] = Color3.new(1, 1, 1)
            library.options[args.flag] = {
                type = "colorpicker",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.color or Color3.new(1, 1, 1))
        end

        -- Keybinds
        function group:addKeybind(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on toggle:keybind")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 20)
            local waitingForKey = false

            local keybind = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            keybind.Parent = grouper
            keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            keybind.BackgroundTransparency = 1
            keybind.BorderSizePixel = 0
            keybind.Size = UDim2.new(1, 0, 0, 20)

            text.Parent = keybind
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 10)
            text.Font = Enum.Font.Code
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 13
            text.TextStrokeTransparency = 0
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Parent = keybind
            button.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Position = UDim2.new(7.097111e-8, 0, 0, 0)
            button.Size = UDim2.new(0.978837132, 0, 1, 0)
            button.Font = Enum.Font.Code
            button.Text = "--"
            button.TextColor3 = Color3.fromRGB(155, 155, 155)
            button.TextSize = 13
            button.TextStrokeTransparency = 0
            button.TextXAlignment = Enum.TextXAlignment.Right

            local function updateValue(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = val
                button.Text = keyNames[val] or val.Name
            end
            connect(inputService.InputBegan, function(input)
                local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                    or input.KeyCode
                if waitingForKey then
                    if not table.find(library.blacklisted, key) then
                        waitingForKey = false
                        library.flags[args.flag] = key
                        button.Text = keyNames[key] or key.Name
                        button.TextColor3 = Color3.fromRGB(155, 155, 155)
                    end
                end
                if not waitingForKey and key == library.flags[args.flag] and args.callback then
                    args.callback()
                end
            end)

            button.MouseButton1Click:Connect(function()
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = Enum.KeyCode.Unknown
                button.Text = "..."
                button.TextColor3 = Color3.new(0.2, 0.2, 0.2)
                waitingForKey = true
            end)

            library.flags[args.flag] = Enum.KeyCode.Unknown
            library.options[args.flag] = {
                type = "keybind",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.key or Enum.KeyCode.Unknown)
        end
        return group, groupbox
    end
    return tab
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. STARTUP
-- ────────────────────────────────────────────────────────────────────────

buildControls()
actions.updateTitle()
draggable(menuFrame)
refreshPlayers()
do
    local elapsed = 1
    connect(runService.Heartbeat, function(dt)
        if not menu.Enabled or not roster.Parent.Parent.Visible then
            elapsed = 1
            return
        end
        elapsed = elapsed + dt
        if elapsed >= 1 then
            elapsed = 0
            actions.updateNetwork()
        end
    end)
end
connect(players.PlayerAdded, function()
    refreshPlayers()
end)
connect(players.PlayerRemoving, function(person)
    RemoveHighlight(person)
    refreshPlayers(person)
end)

-- A release after dragging never counts as a new outside press.
outside.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if not blocker.Visible or not menu.Enabled or (kind ~= Enum.UserInputType.MouseButton1
        and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch) then return end
    local x,y = mouse.X,mouse.Y
    if kind == Enum.UserInputType.Touch then
        local inset = guiService:GetGuiInset()
        x,y = input.Position.X-inset.X,input.Position.Y-inset.Y
    end
    local p,size = popup.AbsolutePosition,popup.AbsoluteSize
    if x < p.X or y < p.Y or x >= p.X+size.X or y >= p.Y+size.Y then
        actions.closePopup()
    end
end)

connect(inputService.InputBegan, handleBinding)
connect(inputService.InputEnded, endBinding)
connect(inputService.WindowFocusReleased, function()
    windowActive = false
    actions.dismissColour()
    releaseHeld()
end)
connect(inputService.WindowFocused, function()
    windowActive = true
end)
connect(inputService.TextBoxFocused, releaseHeld)

connect(runService.PreSimulation, updatePhysics)

-- Hold B to launch from the ground. Keep horizontal movement intact.
do
    local nextLaunch = 0
    connect(runService.Heartbeat, function()
        if not Settings.SuperJump or Settings.Fly or not windowActive
            or inputService:GetFocusedTextBox() or not inputService:IsKeyDown(Enum.KeyCode.B) then
            return
        end
        local now = os.clock()
        if now < nextLaunch then return end
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or humanoid.Sit or not root or root.Anchored then
            return
        end
        if humanoid.FloorMaterial == Enum.Material.Air
            and humanoid:GetState() ~= Enum.HumanoidStateType.Landed then
            return
        end
        local velocity = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(velocity.X, Settings.SuperJumpPower, velocity.Z)
        nextLaunch = now + Settings.SuperJumpCooldown
    end)
end
connect(inputService.InputEnded, actions.onInputEnded)
connect(runService.RenderStepped, actions.updateSpeed)

actions.updatePreview()

local renderName = "ZERO_" .. game:GetService("HttpService"):GenerateGUID(false)
runService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, function()
    actions.updatePreview()
    renderMarkers()
end)

connect(menu:GetPropertyChangedSignal("Enabled"), function()
    releaseHeld(bindings.Enabled)
end)
connect(runService.Heartbeat, updateHighlights)

-- Menu cursor uses the same inset and pointer coordinates as ZERO's popouts.
do
    local cross = make("Frame", menu, "CustomCursor", 0, 0, 11, 11)
    cross.BackgroundTransparency = 1
    cross.Visible = false
    cross.Active = false
    cross.ZIndex = 11000

    local function bar(name, x, y, width, height, layer)
        local part = make("Frame", cross, name, x, y, width, height)
        part.Active = false
        part.ZIndex = layer
        part.BackgroundColor3 = Color3.new(0, 0, 0)
        return part
    end
    bar("HorizontalOutline", 0, 4, 11, 3, 1)
    bar("VerticalOutline", 4, 0, 3, 11, 1)
    local horizontal = bar("Horizontal", 1, 5, 9, 1, 2)
    local vertical = bar("Vertical", 5, 1, 1, 9, 2)
    local savedIcon, lastColour, lastX, lastY
    local binding = renderName .. "_MenuCursor"

    local function restore()
        if savedIcon ~= nil then
            inputService.MouseIconEnabled = savedIcon
            savedIcon = nil
        end
        cross.Visible = false
    end

    local function refresh()
        if not (Settings.CustomCursor and menu.Enabled and menuFrame.Visible
            and windowActive and inputService.MouseEnabled and menu.Parent) then
            if savedIcon ~= nil then restore() end
            return
        end
        if savedIcon == nil then savedIcon = inputService.MouseIconEnabled end
        if inputService.MouseIconEnabled then inputService.MouseIconEnabled = false end
        local x, y = mouse.X, mouse.Y
        if x ~= lastX or y ~= lastY then
            cross.Position = UDim2.fromOffset(x - 5, y - 5)
            lastX, lastY = x, y
        end
        if Settings.CursorColour ~= lastColour then
            lastColour = Settings.CursorColour
            horizontal.BackgroundColor3 = lastColour
            vertical.BackgroundColor3 = lastColour
        end
        if not cross.Visible then cross.Visible = true end
    end

    connect(inputService.WindowFocusReleased, restore)
    connect(menu:GetPropertyChangedSignal("Enabled"), refresh)
    connect(menuFrame:GetPropertyChangedSignal("Visible"), refresh)
    runService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value, refresh)
    function actions.stopMenuCursor()
        runService:UnbindFromRenderStep(binding)
        restore()
    end
end

-- Cleanup
local closed = false

local function cleanup()
    if closed then
        return
    end
    closed = true
    actions.stopMenuCursor()
    runService:UnbindFromRenderStep(renderName)
    actions.stopPlayerActions()
    stopFlight()
    restoreCollision()
    restoreMovement()
    for _, connection in ipairs(hooks) do
        connection:Disconnect()
    end
    ClearHighlights()
    overlay:Destroy()
    pageTemplate:Destroy()
    buttonTemplate:Destroy()
end

menu.Destroying:Connect(cleanup)
if script and script.Destroying then
    connect(script.Destroying, function()
        cleanup()
        menu:Destroy()
    end)
end


local switching = false
function actions.nextStyle()
    if switching or closed then return end
    switching = true
    task.defer(function()
        if closed then return end
        local snapshot = {
            presets = presets, roles = listRoles, values = {}, modes = {},
            selected = flags[configFlag], filter = Settings.HighlightFilter,
            lock = Settings.LockMode, line = Settings.TargetLineColour,
            walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
        }
        for key, option in pairs(library.options) do
            if not option.skipflag and not bindings[key] and key ~= "menuaccent" and key ~= "domainaccent" then
                snapshot.values[key] = flags[key]
            end
        end
        for id, entry in pairs(bindings) do
            snapshot.modes[id] = {mode = entry.mode, key = entry.key, armed = entry.armed}
        end
        local ok, err = pcall(launch, index % #styles + 1, snapshot, function()
            cleanup()
            menu:Destroy()
        end)
        if not ok then
            switching = false
            warn("ZERO style change failed: " .. tostring(err))
            if not closed then library:notify("Could not switch style") end
        end
    end)
end

if saved then
    Settings.LockMode, Settings.HighlightFilter = saved.lock, saved.filter
    Settings.TargetLineColour = saved.line
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(saved.values) do
        local option = library.options[key]
        if option then option.changeState(value) end
    end
    for id, details in pairs(saved.modes) do
        local entry = bindings[id]
        if entry then
            entry.mode, entry.key, entry.held = details.mode, details.key, false
            library.options[id].changeState(details.armed)
        end
    end
    actions.updateTitle()
    if library:refreshConfigs() and saved.selected and presets[saved.selected] then
        getConfigBox(configFlag).changeState(saved.selected)
    end
    saved = nil
else
    actions.startConfigs()
end

end
function menus.Graphite(styles, index, launch, saved)
-- ZERO | GRAPHITE

local MarketplaceService = game:GetService("MarketplaceService")
local cachedGameName
local inputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local mouse = localPlayer:GetMouse()

local Settings = {
    Speed_Enabled = false,
    SpeedMultiplier = 15,
    SpeedToggle = Enum.KeyCode.V,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    SuperJump = true,
    SuperJumpPower = 400,
    SuperJumpCooldown = 0.1,
    IncludeAccessories = true,
    ThroughWalls = true,
    HighlightFilter = "All", -- All, Target, Friendly, Unassigned, None

    -- ZERO / combat
    Enabled = false,
    Smoothing = 0.15, -- fraction of remaining distance per frame
    AimKey = Enum.UserInputType.MouseButton2,
    LockMode = "Mouse aim", -- Mouse aim or Camlock

    -- Target selection
    PrioritiseClosest = false,
    TargetPlayers = true,
    HealthCheck = true,
    VisibleCheck = false,
    StickyAim = true,
    StickyTime = 0.5,
    TeamCheck = false,
    AimPart = "Head",

    ShowESP = false,
    ESPDistanceCheck = false,
    ESPDistance = 400,
    NameESP = false,
    SnapLines = false,
    BoxESP = false,
    TargetLine = false,
    TargetLineColour = nil,
    NameMode = "Display Name",
    TargetColour = Color3.fromRGB(255, 60, 60),
    FriendlyColour = Color3.fromRGB(60, 255, 120),
    NormalColour = Color3.fromRGB(135, 85, 232),
    NameColour = Color3.new(1, 1, 1),


    VisualFOV = 200,
    showFov = false,
    preview = false,


    MenuKey = Enum.KeyCode.F4,
    showKeys = true,
    LogoStyle = "02",
    showGame = false,
    menutitle = "",
    menudomain = "",
    domainaccent = Color3.fromRGB(135, 85, 232),
    menuaccent = Color3.fromRGB(135, 85, 232),
    CustomCursor = false,
    CursorColour = Color3.new(1, 1, 1),
}

local Theme = {
    DefaultTitle = "ZERO",
    DefaultDomain = "",

    DisabledColour = Color3.fromRGB(233, 0, 0),
}

local presets = saved and saved.presets or {}
local configFlag = "selected_config"
local listRoles = saved and saved.roles or {}
local selectedPlayer
local searchBox, roster, countLabel, selectionLabel, avatarPreview, teleportButton, spectateButton
local watching = nil
local avatarUserId
local hooks = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(hooks, connection)
    return connection
end
local library = {
    flags = Settings,
    options = {},
    tabs = {},
    tabbuttons = {},
    toInvis = {},
    scrolling = false,
    colorpicking = false,
    multiZindex = 200,
    libColor = Settings.menuaccent,
    disabledcolor = Theme.DisabledColour,
    blacklisted = {
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.UserInputType.MouseMovement,
    },
}
local flags = library.flags
local actions = {}
local bindings = {}
local defaultKeys = {
    Speed_Enabled = Settings.SpeedToggle,
    Fly = Enum.KeyCode.F,
    Noclip = Enum.KeyCode.N,
    Enabled = Settings.AimKey,
    ShowESP = Enum.KeyCode.H,
}
local currentPopup, listening
local popup, popupTitle, blocker
local keyLabels = {}
local function keyName(key)
    if not key then
        return "Unbound"
    end
    if key == Enum.UserInputType.MouseButton2 then
        return "RMB"
    end
    if key == Enum.UserInputType.MouseButton3 then
        return "MMB"
    end
    return key.Name
end


local playerGui = localPlayer:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("ZERO_RE_UI")
if previous then
    previous:Destroy()
end

local menu = Instance.new("ScreenGui")
menu.Name = "ZERO_RE_UI"
menu.ResetOnSpawn = false
menu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menu.Parent = playerGui

local function make(class, parent, name, x, y, w, h)
    local item = Instance.new(class)
    item.Name = name
    item.Position = UDim2.fromOffset(x, y)
    item.Size = UDim2.fromOffset(w, h)
    item.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
    item.BorderSizePixel = 0
    if item:IsA("TextLabel") or item:IsA("TextButton") then
        item.Text = ""
        item.Font = Enum.Font.BuilderSansBold
        item.TextSize = 14
        item.TextColor3 = Color3.fromRGB(235, 235, 240)
    end
    item.Parent = parent
    return item
end
blocker = make("Frame", menu, "ContextLayer", 0, 0, 0, 0)
blocker.Size = UDim2.fromScale(1, 1)
blocker.ZIndex = 500
blocker.BackgroundTransparency = 1
blocker.Visible = false
local outside = make("TextButton", blocker, "Dismiss", 0, 0, 0, 0)
outside.Size = UDim2.fromScale(1, 1)
outside.BackgroundTransparency = 1
outside.Text = ""
popup = make("Frame", blocker, "ToggleSettings", 0, 0, 260, 110)
popup.Active = true
popup.ZIndex = 2
local popupStroke = Instance.new("UIStroke", popup)
popupStroke.LineJoinMode = Enum.LineJoinMode.Miter
popup.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
popup.BorderSizePixel = 2
popup.BorderColor3 = Color3.fromRGB(50, 50, 50)
popupStroke.Color = Color3.new(0, 0, 0)
local popupAccent = make("Frame", popup, "Accent", 0, 0, 260, 1)
popupAccent.BackgroundColor3 = Settings.menuaccent
popupTitle = make("TextLabel", popup, "Title", 12, 7, 205, 24)
popupTitle.TextXAlignment = Enum.TextXAlignment.Left
popupTitle.BackgroundTransparency = 1
popupTitle.TextSize = 13
popupTitle.TextColor3 = Color3.new(1, 1, 1)
popupTitle.TextStrokeTransparency = 0

local function round(item, radius)
    item.BorderSizePixel = 0
    local corner = Instance.new("UICorner", item)
    corner.CornerRadius = UDim.new(0, radius)
end
-- ZERO / graphite. The navigation rail and pages share the original tab API.
local menuFrame = make("Frame", menu, "bg", 0, 0, 700, 536)
menuFrame.Position = UDim2.new(0.5, -350, 0.5, -268)
menuFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 21)
menuFrame.BorderSizePixel = 1
menuFrame.BorderColor3 = Color3.fromRGB(61, 62, 74)
menuFrame.Active = true

local heading = make("TextLabel", menuFrame, "pre", 57, 0, 482, 56)
local status = make("TextLabel", menuFrame, "status", 170, 500, 510, 36)
local tabviewer = make("Frame", menuFrame, "tabs", 10, 104, 130, 290)
local tabholder = make("Frame", menuFrame, "pages", 170, 76, 510, 408)
local buttonTemplate = make("TextButton", nil, "button", 0, 0, 130, 40)
local pageTemplate = make("Frame", nil, "tab", 0, 0, 510, 408)
do
    local muted = Color3.fromRGB(145, 149, 168)
    local rule = Color3.fromRGB(47, 49, 61)
    local function slab(name, x, y, w, h, color)
        local block = make("Frame", menuFrame, name, x, y, w, h)
        block.BackgroundColor3 = color
        block.ZIndex = 0
        return block
    end
    local function caption(parent, name, text, x, y, w, h, size)
        local label = make("TextLabel", parent, name, x, y, w, h)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = muted
        label.Font = Enum.Font.BuilderSansBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.TextSize = size
        return label
    end
    slab("Rail", 0, 56, 150, 444, Color3.fromRGB(20, 21, 28))
    slab("Header", 0, 0, 700, 56, Color3.fromRGB(24, 25, 33))
    slab("Footer", 0, 500, 700, 36, Color3.fromRGB(20, 21, 28))
    slab("RailEdge", 149, 56, 1, 444, rule)
    slab("HeaderEdge", 0, 55, 700, 1, rule)
    slab("FooterEdge", 0, 500, 700, 1, rule)
    slab("accent", 0, 0, 700, 2, library.libColor)
    heading.RichText = true
    heading.Font = Enum.Font.BuilderSansBold
    heading.TextSize = 22
    heading.BackgroundTransparency = 1
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.TextTruncate = Enum.TextTruncate.AtEnd
    status.BackgroundTransparency = 1
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = muted
    status.TextSize = 13
    status.TextTruncate = Enum.TextTruncate.AtEnd
    caption(menuFrame, "NavLabel", "NAVIGATION", 22, 71, 116, 22, 12)
    caption(menuFrame, "Edition", "GRAPHITE", 22, 500, 115, 36, 12)
    local user = caption(menuFrame, "Account", "@" .. localPlayer.Name, 540, 0, 140, 56, 14)
    user.TextXAlignment = Enum.TextXAlignment.Right
    for i = 0, 4 do
        local stripe = slab("accent", 22 + i * 9, 464, 4, 14, library.libColor)
        stripe.Rotation = 27
        stripe.BackgroundTransparency = i * 0.18
    end
    tabviewer.BackgroundTransparency = 1
    tabholder.BackgroundTransparency = 1
    pageTemplate.BackgroundTransparency = 1
    round(buttonTemplate, 9)
    local layout = Instance.new("UIListLayout", tabviewer)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 4)
    buttonTemplate.AutoButtonColor = false
    buttonTemplate.BackgroundTransparency = 1
    buttonTemplate.BackgroundColor3 = Color3.fromRGB(40, 40, 54)
    caption(buttonTemplate, "Index", "", 12, 0, 24, 40, 12).Font = Enum.Font.Code
    caption(buttonTemplate, "Caption", "", 39, 0, 90, 40, 15)
    make("Frame", buttonTemplate, "element", 0, 10, 3, 20).Visible = false
    for i, side in ipairs({"left","right"}) do
        local column = make("Frame", pageTemplate, side, (i-1)*264, 0, 246, 408)
        column.BackgroundTransparency = 1
        local stack = Instance.new("UIListLayout", column)
        stack.SortOrder = Enum.SortOrder.LayoutOrder
        stack.Padding = UDim.new(0, 14)
    end
end


-- Only scale the window. The pointer and screen overlays keep their real coordinates.
do
    local scale = Instance.new("UIScale", menuFrame)
    local function fit()
        local area = menu.AbsoluteSize
        if area.X < 1 or area.Y < 1 then return end
        local factor = math.min(1, area.X / 724, area.Y / 560)
        scale.Scale = factor
        menuFrame.Position = UDim2.new(0.5, -math.floor(350*factor), 0.5, -math.floor(268*factor))
    end
    connect(menu:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
end

-- Header marks and control feedback share one clock and no external assets.
do
    local white = Color3.new(1, 1, 1)
    local tau = 2 * math.pi
    local function canvas(name)
        local f = make("Frame", menuFrame, name, 16, 16, 32, 24)
        f.BackgroundTransparency = 1
        f.ZIndex = 4
        return f
    end
    local flow, orbit = canvas("Split02"), canvas("Orbit02B")
    local function bar(parent, x, y, width, height, angle)
        local f = make("Frame", parent, "Ink", x, y, width, height)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Rotation = angle or 0
        f.BackgroundColor3 = library.libColor
        return f
    end
    local strips = {}
    -- Split Z, mirrored across the centre with a two-pixel gap.
    for y = 0, 17 do
        if y < 8 or y > 9 then
            local upper = y < 8
            local row = upper and y or 17 - y
            local x, width = 27 - 1.5*row, 5
            if row < 3 then x, width = 18.5 - 0.5*row, 19 end
            local ink = bar(flow, upper and x or 32-x, 3.5+y, width, 1)
            table.insert(strips, {ink, y/17, upper and 1 or 0})
        end
    end
    local function point(a)
        local x, y = 15 * math.cos(a), 9 * math.sin(a)
        return 16 + x*0.94 + y*0.342, 12 - x*0.342 + y*0.94
    end
    for i = 0, 39 do
        if i % 20 ~= 16 then
            local x, y = point(i*tau/40)
            local u, v = point((i+1)*tau/40)
            local arc = bar(orbit, (x+u)/2, (y+v)/2,
                math.sqrt((u-x)^2 + (v-y)^2) + 0.45, 1, math.deg(math.atan2(v-y, u-x)))
            arc.Name = "accent"
            arc.BackgroundTransparency = 0.2
        end
    end
    bar(orbit, 17, 7, 13, 2).Name = "accent"
    bar(orbit, 16, 12, 16, 2.6, -40).Name = "accent"
    bar(orbit, 15, 17, 13, 2).Name = "accent"
    -- Layer short tangent strokes into a travelling ribbon of light.
    local ribbon = {}
    for i = -4, 6 do
        local falloff = math.exp(-0.105*i*i)
        local segment = {lag = i*0.105, weight = falloff}
        for n, thickness in ipairs({6, 3, 1}) do
            local ink = bar(orbit, 0, 0, 3, thickness)
            ink.ZIndex = 2 + n
            ink.BackgroundTransparency = 1 - falloff * ({0.085, 0.28, 0.95})[n]
            segment[n] = ink
        end
        table.insert(ribbon, segment)
    end
    local elapsed, lastPass, lastTint = 0, nil, nil
    function actions.logoStyle(style)
        flow.Visible = style ~= "02B"
        orbit.Visible = not flow.Visible
        elapsed, lastPass, lastTint = 0, nil, nil
    end
    actions.logoStyle(flags.LogoStyle)
    local function animateMark(dt)
        elapsed = elapsed + dt
        if orbit.Visible then
            local angle = elapsed * tau / 3.6
            for _, segment in ipairs(ribbon) do
                local a = angle - segment.lag
                local x,y = point(a)
                local u,v = point(a + 0.01)
                local pos = UDim2.fromOffset(x,y)
                local rotation = math.deg(math.atan2(v-y,u-x))
                for n = 1,3 do
                    local ink = segment[n]
                    ink.Position, ink.Rotation = pos, rotation
                    if lastTint ~= library.libColor then
                        ink.BackgroundColor3 = n == 3 and library.libColor:Lerp(white,0.87*segment.weight) or library.libColor
                    end
                end
            end
            lastTint = library.libColor
            return
        end
        -- A soft wave moves from the white cap to the coloured foot, then rests.
        local pass = math.min(1.3, (elapsed % 4.8) * 1.35 - 0.3)
        local tint = library.libColor
        if pass == lastPass and tint == lastTint then return end
        lastPass, lastTint = pass, tint
        for _, strip in ipairs(strips) do
            local d = math.min(1, math.abs(strip[2] - pass) / 0.30)
            local shine = 0.39 * (1 + math.cos(d * math.pi))
            strip[1].BackgroundColor3 = tint:Lerp(white, strip[3] + (1-strip[3])*shine)
        end
    end

    -- Reuse a single non-interactive overlay. Never modify the slider fill.
    local wash = make("Frame", menu, "HoverLight", 0, 0, 1, 1)
    wash.Visible = false
    wash.Active = false
    wash.ZIndex = 510
    local edge = Instance.new("UIStroke", wash)
    edge.LineJoinMode = Enum.LineJoinMode.Round
    local aura = make("Frame", wash, "SoftEdge", 0, 0, 1, 1)
    aura.Size = UDim2.fromScale(1, 1)
    aura.BackgroundTransparency = 1
    local soft = Instance.new("UIStroke", aura)
    soft.LineJoinMode = Enum.LineJoinMode.Round
    -- These layers are siblings of the scaled window, so match its scale explicitly.
    local windowScale = menuFrame:FindFirstChildOfClass("UIScale")
    local innerCorner = Instance.new("UICorner", wash)
    local glowCorner = Instance.new("UICorner", aura)
    local function fitHover(control)
        local corner = control:FindFirstChildOfClass("UICorner")
            or control.Parent:FindFirstChildOfClass("UICorner")
        local radius = corner and corner.CornerRadius or UDim.new(0,8)
        local scale = windowScale and windowScale.Scale or 1
        local scaled = UDim.new(radius.Scale, math.round(radius.Offset * scale))
        innerCorner.CornerRadius = scaled
        glowCorner.CornerRadius = scaled
    end
    soft.Thickness = 3
    local target, age, strength = nil, 0, 0
    local function watch(control)
        if not (control:IsA("GuiButton") or control:IsA("TextBox")) then return end
        if control:IsDescendantOf(tabviewer) or control == outside then return end
        control.MouseEnter:Connect(function()
            if blocker.Visible and not control:IsDescendantOf(popup) then return end
            target, age, strength = control, 0, 0
        end)
        control.MouseLeave:Connect(function()
            if target == control then target = nil end
        end)
    end
    for _, root in ipairs({tabholder, popup}) do
        connect(root.DescendantAdded, watch)
    end
    local function visible(item)
        if not item:IsDescendantOf(menu) then return false end
        if blocker.Visible and not item:IsDescendantOf(popup) then return false end
        while item ~= menu do
            if item:IsA("GuiObject") and not item.Visible then return false end
            item = item.Parent
        end
        return true
    end
    connect(runService.RenderStepped, function(dt)
        if not menu.Enabled or not menuFrame.Visible then
            wash.Visible, target, strength = false, nil, 0
            return
        end
        animateMark(dt)
        if target and not visible(target) then target = nil end
        if target then
            fitHover(target)
            local pos = target.AbsolutePosition - menuFrame.AbsolutePosition
            local size = target.AbsoluteSize
            wash.Position = menuFrame.Position + UDim2.fromOffset(pos.X, pos.Y)
            wash.Size = UDim2.fromOffset(size.X, size.Y)
            strength = math.min(1, strength + dt*8)
        elseif strength > 0 then
            strength = math.max(0, strength - dt*6)
        else
            return
        end
        age = age + dt
        local pulse = strength * (0.72 + 0.28 * math.cos((age - 0.15)*tau/1.65))
        wash.Visible = strength > 0
        wash.BackgroundColor3 = library.libColor
        edge.Color, soft.Color = library.libColor, library.libColor
        wash.BackgroundTransparency = 1 - 0.15*pulse
        edge.Transparency = 1 - 0.87*pulse
        soft.Transparency = 1 - 0.19*pulse
    end)
end

local function buildControls()
    local main = library:addTab("Combat")
    local visuals = library:addTab("Visuals")
    local options = library:addTab("Options")
    local keys = library:addTab("Keybinds")
    local people = library:addTab("Players")
    local config = options

    library.tabs[saved and 3 or 1].Visible = true
    library.tabbuttons[saved and 3 or 1].element.Visible = true
    library.tabbuttons[saved and 3 or 1].BackgroundTransparency = 0
    library.tabbuttons[saved and 3 or 1].Caption.TextColor3 = Color3.new(1, 1, 1)

    local controls = main:createGroup("left", "Target selection")
    controls:addToggle({ text = "Aimbot", flag = "Enabled" })
    controls:addToggle({ text = "Aimbot on Players", flag = "TargetPlayers" })
    controls:addToggle({ text = "Health Check", flag = "HealthCheck" })
    controls:addToggle({ text = "Visible Check", flag = "VisibleCheck" })
    controls:addToggle({ text = "Sticky Aim", flag = "StickyAim" })
    controls:addToggle({ text = "Team Check", flag = "TeamCheck" })
    controls:addToggle({ text = "Prioritise Closest Enemy", flag = "PrioritiseClosest" })
    controls:addSlider(
        { text = "FOV radius", flag = "VisualFOV", min = 10, max = 600, value = Settings.VisualFOV },
        " px"
    )
    controls:addSlider({
        text = "Smoothing",
        flag = "Smoothing",
        min = 0.01,
        max = 1,
        step = 0.01,
        value = Settings.Smoothing,
    })
    controls:addChoice("Aim part", "AimPart", { "Head", "HumanoidRootPart" })

    local preview = main:createGroup("right", "Preview")
    preview:addToggle({ text = "Show FOV", flag = "showFov" })
    preview:addToggle({ text = "Target Snap Line", flag = "TargetLine" })
    preview:addToggle({ text = "Show target name", flag = "preview" })

    local characterPanel = main:createGroup("right", "Character")
    characterPanel:addToggle({
        text = "Speed",
        flag = "Speed_Enabled",
        callback = actions.updateSpeed,
    })
    characterPanel:addSlider({
        text = "Multiplier",
        flag = "SpeedMultiplier",
        min = 1,
        max = 35,
        value = Settings.SpeedMultiplier,
        callback = actions.updateSpeed,
    }, "x")

    characterPanel:addToggle({ text = "Fly", flag = "Fly" })
    characterPanel:addSlider(
        { text = "Flight speed", flag = "FlySpeed", min = 5, max = 200, value = Settings.FlySpeed },
        " st/s"
    )
    characterPanel:addToggle({ text = "Noclip", flag = "Noclip" })
    characterPanel:addToggle({ text = "Super Jump [B]", flag = "SuperJump" })

    local names = visuals:createGroup("left", "Player highlights")
    names:addToggle({ text = "Player Highlights", flag = "ShowESP" })
    names:addToggle({ text = "Name ESP", flag = "NameESP" })
    names:addToggle({ text = "Snap Lines", flag = "SnapLines" })
    names:addToggle({ text = "Box ESP", flag = "BoxESP" })
    names:addToggle({ text = "Distance Check", flag = "ESPDistanceCheck" })
    names:addSlider(
        { text = "ESP Distance", flag = "ESPDistance", min = 1, max = 2000, step = 1, value = Settings.ESPDistance },
        " studs"
    )
    names:addChoice("Names", "NameMode", { "Username", "Display Name", "Both" })
    local colours = visuals:createGroup("right", "Colours")
    for _, pair in ipairs({
        { "Target", "TargetColour" },
        { "Friendly", "FriendlyColour" },
        { "Normal", "NormalColour" },
        { "Name", "NameColour" },
    }) do
        colours:addColorpicker({
            text = pair[1],
            flag = pair[2],
            color = Settings[pair[2]],
            ontop = true,
        })
    end

    local shortcuts = keys:createGroup("left", "Click to cycle")
    shortcuts:addChoice("Menu", "MenuKey", {
        Enum.KeyCode.F4,
        Enum.KeyCode.F5,
        Enum.KeyCode.F6,
        Enum.KeyCode.Insert,
        Enum.KeyCode.Home,
        Enum.KeyCode.RightShift,
    }, actions.refreshHint)
    for _, id in ipairs({ "Enabled", "ShowESP", "Speed_Enabled", "Fly", "Noclip" }) do
        keyLabels[id] = shortcuts:addButton({
            text = bindings[id].title,
            callback = function()
                actions.openPopup(id)
            end,
        })
        bindings[id].draw()
    end

    local other = keys:createGroup("right", "Status")
    other:addToggle({ text = "Show Keybinds", flag = "showKeys", callback = actions.showKeys })

    local page = library.tabs[5]
    countLabel = make("TextLabel", page.left, "Count", 0, 0, 246, 28)
    page.left:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
    searchBox = make("TextBox", page.left, "PlayerSearch", 0,0,246,30)
    searchBox.LayoutOrder = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Font = Enum.Font.BuilderSansBold
    searchBox.TextSize = 13
    searchBox.TextColor3 = Color3.new(1,1,1)
    searchBox.PlaceholderText = "Search name or user ID"
    searchBox.PlaceholderColor3 = Color3.fromRGB(165,165,175)
    searchBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
    searchBox.BorderSizePixel = 1
    searchBox.BorderColor3 = Color3.fromRGB(60,60,60)
    roster = make("ScrollingFrame", page.left, "Roster", 0, 0, 246, 338)
    roster.LayoutOrder = 2
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        actions.filterRoster()
        roster.CanvasPosition = Vector2.new(0,0)
    end)
    roster.ScrollBarThickness = 4
    roster.AutomaticCanvasSize = Enum.AutomaticSize.Y
    roster.CanvasSize = UDim2.fromOffset(0, 0)
    local rows = Instance.new("UIListLayout")
    rows.SortOrder = Enum.SortOrder.Name
    rows.Padding = UDim.new(0, 5)
    rows.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local inset = Instance.new("UIPadding")
    inset.PaddingTop = UDim.new(0, 2)
    inset.PaddingBottom = UDim.new(0, 2)
    inset.PaddingRight = UDim.new(0, 4)
    inset.Parent = roster
    rows.Parent = roster
    local roles, roleBox = people:createGroup("right", "Assign role")
    roleBox.LayoutOrder = 0
    local teleport, teleportBox = people:createGroup("right", "Teleport")
    teleportBox.LayoutOrder = 1
    teleportButton = teleport:addButton({
        text = "Teleport to player",
        callback = actions.toggleTeleport,
    })
    spectateButton = teleport:addButton({ text = "Spectate", callback = actions.toggleSpectate })
    local stack = page.right:FindFirstChildOfClass("UIListLayout")
    if stack then
        stack.Padding = UDim.new(0, 11)
    end
    selectionLabel = make("TextLabel", page.right, "Selection", 0, 0, 246, 54)
    selectionLabel.LayoutOrder = 2
    selectionLabel.TextWrapped = true

    avatarPreview = make("ImageLabel", page.right, "AvatarPreview", 0, 0, 246, 100)
    avatarPreview.LayoutOrder = 3
    avatarPreview.BackgroundTransparency = 1
    avatarPreview.ScaleType = Enum.ScaleType.Fit
    avatarPreview.Image = ""
    avatarPreview.Visible = false

    for _, role in ipairs({ "Target", "Friendly", "None" }) do
        roles:addButton({
            text = role,
            callback = function()
                actions.assignRole(role)
            end,
        })
    end

    -- Settings / Presets
    local create = config:createGroup("left", "Saved configs")
    create:addTextbox({ text = "Name", flag = "config_name", skipflag = true })
    create:addButton({ text = "Create", callback = actions.createPreset })

    local configs = config:createGroup("left", "Config settings")
    configs:addConfigbox({ flag = configFlag, values = {}, skipflag = true })
    configs:addButton({ text = "Load", callback = actions.loadPreset })
    configs:addButton({ text = "Update", callback = actions.updatePreset })
    configs:addButton({ text = "Delete", callback = actions.deletePreset })
    configs:addButton({ text = "Refresh", callback = actions.refreshPresets })

    -- Settings / Appearance
    local ui = config:createGroup("right", "UI settings")
    ui:addToggle({ text = "Show Game Name", flag = "showGame", callback = actions.updateTitle }) --GAMENAME
    ui:addTextbox({
        text = "Menu Title",
        flag = "menutitle",
        value = Settings.menutitle,
        callback = actions.updateTitle,
    })
    ui:addTextbox({
        text = "Domain",
        flag = "menudomain",
        value = Settings.menudomain,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Domain Accent",
        flag = "domainaccent",
        ontop = true,
        color = Settings.domainaccent,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Menu Accent",
        flag = "menuaccent",
        ontop = true,
        color = Settings.menuaccent,
        callback = actions.updateAccent,
    })

    local cursorRow = ui:addToggle({ text = "Custom Cursor", flag = "CustomCursor" })
    cursorRow:addColorpicker({
        text = "Cursor Colour",
        flag = "CursorColour",
        color = Settings.CursorColour,
        inline = true,
    })

    ui:addChoice("Logo", "LogoStyle", { "02", "02B" }, actions.logoStyle)
    local session = options:createGroup("right", "Session")
    session:addButton({
        text = "Style  •  " .. styles[index] .. "  >",
        callback = function() actions.nextStyle() end,
    })
    local service = game:GetService("TeleportService")
    local pending, rejoin
    local function failed(reason)
        pending = false
        rejoin.Text = "Rejoin"
        library:notify("Rejoin failed. Try again.")
        warn("ZERO rejoin: " .. tostring(reason))
    end
    rejoin = session:addButton({
        text = "Rejoin",
        callback = function()
            if pending then return end
            if runService:IsStudio() then
                library:notify("Rejoin requires a published game in the Roblox client.")
                return
            end
            pending = true
            rejoin.Text = "Rejoining..."
            local ok, err = pcall(function()
                if game.JobId ~= "" and #players:GetPlayers() > 1 then
                    service:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
                else
                    service:Teleport(game.PlaceId, localPlayer)
                end
            end)
            if not ok and pending then failed(err) end
        end,
    })
    connect(service.TeleportInitFailed, function(player, result, message, placeId)
        if pending and player == localPlayer and placeId == game.PlaceId then
            failed(message or result)
        end
    end)
end

local function getGameName()
    if cachedGameName then return cachedGameName end
    local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
    cachedGameName = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
    return cachedGameName
end



-- ────────────────────────────────────────────────────────────────────────
-- 2B. PREVIEW OVERLAY
-- ────────────────────────────────────────────────────────────────────────

-- The overlay stays visible when the menu is hidden.
local overlay = Instance.new("ScreenGui")
overlay.Name = "ZERO_RE_Overlay"
overlay.IgnoreGuiInset = true
overlay.ResetOnSpawn = false
overlay.Parent = menu.Parent
menu.DisplayOrder = 2
local ring = make("Frame", overlay, "Radius", 0, 0, 0, 0)
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.BackgroundTransparency = 1
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", ring)
stroke.Color = Settings.menuaccent
local label = make("TextLabel", overlay, "Selection", 0, 0, 220, 24)
label.AnchorPoint = Vector2.new(0.5, 0)
ring.Visible = Settings.showFov
label.Visible = Settings.preview

-- Mouse aim uses the current pointer position without changing cursor capture.
local windowActive = true
local guiService = game:GetService("GuiService")
local warnedMouse = false

local function movePointer(camera, part, cursor)
    local point, visible = camera:WorldToViewportPoint(part.Position)
    if not visible or point.Z <= 0 then
        return
    end

    local delta = Vector2.new(point.X, point.Y) - cursor
    if delta.Magnitude < 0.75 then
        return
    end

    local step = math.min(1, math.max(Settings.Smoothing, 1 / delta.Magnitude))
    if type(mousemoverel) == "function" then
        mousemoverel(delta.X * step, delta.Y * step)
    elseif not warnedMouse then
        warnedMouse = true
        library:notify("Mouse aim unavailable here. Camlock is available.")
        warn("ZERO: mousemoverel is unavailable")
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 3. FUNCTIONS AND CALLBACKS
-- ────────────────────────────────────────────────────────────────────────

function library:notify(message)
    status.Text = message
end

-- Menu appearance
-- Menu appearance
function actions.updateTitle()
    local title = flags.menutitle ~= "" and flags.menutitle or Theme.DefaultTitle
    local suffix = flags.menudomain ~= "" and flags.menudomain or Theme.DefaultDomain

    local function escape(value)
        return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end
    heading.Text = escape(title)
        .. '<font color="#'
        .. (flags.domainaccent or library.libColor):ToHex()
        .. '">'
        .. escape(suffix)
        .. "</font>"
        .. (flags.showGame and " • " .. escape(getGameName()) or "")
end

local function findOption(id)
    return library.options[id]
end

local changingHex = false

function actions.readHex()
    if changingHex then
        return
    end

    local hex = (flags.accentHex or ""):gsub("^#", "")
    if hex:match("^%x%x%x%x%x%x$") then
        local option = findOption("menuaccent")
        if option and not library.colorpicking then
            option.changeState(Color3.fromHex(hex))
        end
    end
end

function actions.updateAccent(color)
    local hex = findOption("accentHex")
    if hex and not changingHex and flags.accentHex ~= "#" .. color:ToHex() then
        changingHex = true
        hex.changeState("#" .. color:ToHex())
        changingHex = false
    end
    popupAccent.BackgroundColor3 = color
    for _, item in ipairs(popup:GetChildren()) do
        if item.Name == "Selected" then item.BackgroundColor3 = color end
    end
    stroke.Color = color
    library.libColor = color
    for _, button in ipairs(library.tabbuttons) do
        if button.element.Visible then button.Index.TextColor3 = color end
    end
    for _, item in ipairs(menuFrame:GetDescendants()) do
        if item.Name == "element" or item.Name == "accent" or item.Name == "fill" then
            item.BackgroundColor3 = color
        end
    end
end

function actions.refreshHint()
    actions.showKeys(Settings.showKeys)
end

function actions.showKeys(enabled)
    local menuKeyName = Settings.MenuKey.Name:gsub("(%l)(%u)", "%1 %2")
    status.Text = enabled and (menuKeyName .. "    /    Show or hide menu") or ""
end

-- Window dragging and menu visibility
local function draggable(frame)
    local activeInput, movement, origin, initialPosition
    frame.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            local fromTop = input.Position.Y - frame.AbsolutePosition.Y
            if fromTop > frame.AbsoluteSize.Y * 56 / 536 then return end
            activeInput = input
            origin = input.Position
            initialPosition = frame.Position
        end
    end)
    frame.InputChanged:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        then
            movement = input
        end
    end)
    connect(inputService.InputEnded, function(input)
        if input == activeInput then
            activeInput = nil
            movement = nil
        end
    end)
    connect(inputService.InputChanged, function(input)
        if activeInput and input == movement and not library.colorpicking then
            local delta = input.Position - origin
            frame.Position = UDim2.new(
                initialPosition.X.Scale,
                initialPosition.X.Offset + delta.X,
                initialPosition.Y.Scale,
                initialPosition.Y.Offset + delta.Y
            )
        end
    end)
end

function actions.onInputEnded(key)
    if key.KeyCode == Settings.MenuKey and not inputService:GetFocusedTextBox() then
        actions.closePopup()
        menu.Enabled = not menu.Enabled
        library.scrolling = false
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
    end
end


local function getConfigBox(flag)
    local option = library.options[flag]
    if option and option.type == "cfg" then
        return option
    end
    return nil
end

-- Profiles contain data only. Never execute the contents of a config file.
local folder, marker = "ZERO/Configs", "ZERO/last.txt"
local http = game:GetService("HttpService")
local disk = type(listfiles) == "function" and type(isfolder) == "function"
    and type(makefolder) == "function" and type(writefile) == "function"
    and type(readfile) == "function" and type(isfile) == "function"

local function validName(name)
    if type(name) ~= "string" or #name > 64 or not name:match("^[%w_%- ]+$")
        or name:match("^ ") or name:match(" $") then return false end
    local n = name:upper()
    return n ~= "CON" and n ~= "PRN" and n ~= "AUX" and n ~= "NUL"
        and not n:match("^COM%d$") and not n:match("^LPT%d$")
end

local function pack(value)
    if typeof(value) == "Color3" then
        return {rgb = {value.R, value.G, value.B}}
    elseif typeof(value) == "EnumItem" then
        return {enum = tostring(value):match("^(Enum%.%w+)%."), name = value.Name}
    end
    return value
end

local function unpackValue(value)
    if type(value) ~= "table" then return value end
    if value.rgb then
        local c = value.rgb
        for i = 1, 3 do assert(type(c[i]) == "number" and c[i] >= 0 and c[i] <= 1) end
        return Color3.new(c[1], c[2], c[3])
    end
    local kind = value.enum == "Enum.KeyCode" and Enum.KeyCode
        or value.enum == "Enum.UserInputType" and Enum.UserInputType
    assert(kind and type(value.name) == "string")
    local item = kind[value.name]
    assert(typeof(item) == "EnumItem")
    return item
end

local function scan()
    for _, dir in ipairs({"ZERO", folder}) do
        if not isfolder(dir) then makefolder(dir) end
    end
    local files = {}
    for _, path in ipairs(listfiles(folder)) do
        local file = path:gsub("\\", "/"):match("([^/]+)$")
        local name = file and file:match("^(.-)%.[Jj][Ss][Oo][Nn]$")
        if validName(name) and isfile(folder .. "/" .. file) then
            files[name] = folder .. "/" .. file
        end
    end
    presets = files
end

function library:refreshConfigs()
    if disk and not pcall(scan) then
        self:notify("Cannot read " .. folder)
        return false
    end
    local names = {}
    for name in pairs(presets) do table.insert(names, name) end
    table.sort(names)
    if #names == 0 then flags[configFlag] = "" end
    getConfigBox(configFlag).refresh(names)
    return true
end

local function remember(name, verb)
    if disk and not pcall(writefile, marker, name) then
        library:notify(verb .. " but could not set startup config")
    else
        library:notify(verb .. (disk and " • " or " (session only) • ") .. name)
    end
end

local function savePreset(create)
    local name = create and (flags.config_name or ""):match("^%s*(.-)%s*$") or flags[configFlag]
    if not validName(name) then
        library:notify("Use 1-64 letters, numbers, spaces, - or _")
        return
    end
    if not library:refreshConfigs() then return end
    if create then
        for other in pairs(presets) do
            if other:lower() == name:lower() then
                library:notify("Name already in use")
                return
            end
        end
    elseif not presets[name] then
        library:notify("Select an existing config")
        return
    end
    local saved = {
        version = 1, values = {}, modes = {},
        filter = Settings.HighlightFilter, lockMode = Settings.LockMode,
        targetLineColour = pack(Settings.TargetLineColour),
        walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
    }
    for key, option in pairs(library.options) do
        if not option.skipflag and not bindings[key] then saved.values[key] = pack(flags[key]) end
    end
    for id, entry in pairs(bindings) do
        saved.modes[id] = {mode = entry.mode, key = pack(entry.key), armed = entry.armed}
    end
    if disk then
        local path = presets[name] or folder .. "/" .. name .. ".json"
        local ok = pcall(function()
            assert(not create or not isfile(path))
            local data = http:JSONEncode(saved)
            writefile(path, data)
            assert(readfile(path) == data)
        end)
        if not ok then
            library:notify("Could not save " .. name)
            return
        end
        presets[name] = path
    else
        presets[name] = saved
    end
    if not library:refreshConfigs() then return end
    getConfigBox(configFlag).changeState(name)
    remember(name, "Saved")
end

local function decodePreset(source)
    local saved = disk and http:JSONDecode(readfile(source)) or source
    assert(saved.version == 1 and type(saved.values) == "table" and type(saved.modes) == "table")
    assert(saved.lockMode == "Camlock" or saved.lockMode == "Mouse aim")
    assert(table.find({"All","Target","Friendly","Unassigned","None"}, saved.filter))
    assert(type(saved.walls) == "boolean" and type(saved.accessories) == "boolean")
    local colour = unpackValue(saved.targetLineColour)
    assert(colour == nil or typeof(colour) == "Color3")
    local values, modes = {}, {}
    for key, raw in pairs(saved.values) do
        local option = library.options[key]
        if option and not option.skipflag and not bindings[key] then
            local value = unpackValue(raw)
            assert(typeof(value) == typeof(flags[key]))
            if option.type == "choice" then assert(table.find(option.values, value)) end
            values[key] = value
        end
    end
    for id, info in pairs(saved.modes) do
        if bindings[id] then
            assert(table.find({"Always","Toggle","Hold"}, info.mode) and type(info.armed) == "boolean")
            local key = unpackValue(info.key)
            assert(key == nil or typeof(key) == "EnumItem")
            modes[id] = {mode = info.mode, key = key, armed = info.armed}
        end
    end
    return saved, values, modes, colour
end

function library:loadConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    local ok, saved, values, modes, colour = pcall(decodePreset, presets[name])
    if not ok then
        self:notify("Unreadable or invalid config • " .. name)
        return
    end
    Settings.LockMode, Settings.HighlightFilter = saved.lockMode, saved.filter
    Settings.TargetLineColour = colour
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(values) do self.options[key].changeState(value) end
    for id, details in pairs(modes) do
        local entry = bindings[id]
        entry.mode, entry.key, entry.held = details.mode, details.key, false
        self.options[id].changeState(details.armed)
    end
    actions.updateTitle()
    remember(name, "Loaded")
end

function library:deleteConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    if disk then
        local ok = pcall(function()
            delfile(presets[name])
            assert(not isfile(presets[name]))
        end)
        if not ok then
            self:notify("Could not delete " .. name)
            return
        end
        local read, last = pcall(readfile, marker)
        if read and last == name then pcall(writefile, marker, "") end
    end
    presets[name] = nil
    if self:refreshConfigs() then self:notify("Config deleted") end
end

function actions.startConfigs()
    if not disk then
        library:notify("File access unavailable • session only")
        return
    end
    if not library:refreshConfigs() then return end
    local ok, name = pcall(readfile, marker)
    if ok and presets[name] then
        getConfigBox(configFlag).changeState(name)
        library:loadConfig()
    end
end

function actions.createPreset()
    savePreset(true)
end

function actions.updatePreset()
    savePreset(false)
end

function actions.loadPreset()
    library:loadConfig()
end

function actions.deletePreset()
    library:deleteConfig()
end

function actions.refreshPresets()
    library:refreshConfigs()
end

-- ────────────────────────────────────────────────────────────────────────
-- AIMBOT MODULE: TARGET SELECTION & APPLICATION
-- ────────────────────────────────────────────────────────────────────────

local candidates = {}
local allowed = {}
local stickyPart = nil
local stickyUntil = 0

-- ────────────────────────────────────────────────────────────────────────
-- 1. TARGET POOL MANAGEMENT
-- ────────────────────────────────────────────────────────────────────────

local function rebuildCandidates(rows)
    candidates = {}
    allowed = {}
    -- Keep unmarked players available as fallbacks.
    for p in pairs(rows) do
        if p ~= localPlayer and listRoles[p.UserId] ~= "Friendly" then
            candidates[#candidates + 1] = p
            allowed[p] = true
        end
    end
end

local function eligible(p)
    if not allowed[p] then return false end
    
    -- Team Check Logic
    if not Settings.TeamCheck then return true end
    
    -- Neutral players bypass team check
    if localPlayer.Neutral or p.Neutral then return true end
    
    -- If team is missing, assume eligible
    if not localPlayer.Team or not p.Team then return true end
    
    return localPlayer.Team ~= p.Team
end

-- ────────────────────────────────────────────────────────────────────────
-- 2. TARGET ACQUISITION (THE BRAIN)
-- ────────────────────────────────────────────────────────────────────────

local function GetClosestTarget(camera, cursor, previous, now)
    if not camera then return nil, false end

    local char = localPlayer and localPlayer.Character
    local myRoot = Settings.PrioritiseClosest and char and char:FindFirstChild("HumanoidRootPart")
    
    -- If prioritizing closest, we need a valid root to calculate distance
    if Settings.PrioritiseClosest and (not myRoot or not myRoot:IsA("BasePart")) then
        return nil, false
    end

    cursor = cursor or inputService:GetMouseLocation()
    local bestScore = math.huge
    local targetPart = nil
    local radius2 = Settings.VisualFOV * Settings.VisualFOV
    
    -- Pre-allocate RaycastParams for Line of Sight
    local sightParams
    if Settings.VisibleCheck then
        sightParams = RaycastParams.new()
        sightParams.FilterType = Enum.RaycastFilterType.Exclude
        sightParams.FilterDescendantsInstances = {camera}
        if char then table.insert(sightParams.FilterDescendantsInstances, char) end
        sightParams.IgnoreWater = true
    end

    local function checkCharacter(character)
        if not character or not character:IsDescendantOf(workspace) then
            return nil, false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local part = character:FindFirstChild(Settings.AimPart)
        
        -- Health & Part Validation
        if not humanoid or (Settings.HealthCheck and humanoid.Health <= 15) then
            return nil, false
        end
        if not part or not part:IsA("BasePart") then
            return nil, false
        end

        -- Screen Projection
        local pos, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen or pos.Z <= 0 then
            return nil, false
        end

        -- 2D Distance from Crosshair
        local dx = pos.X - cursor.X
        local dy = pos.Y - cursor.Y
        local score = dx * dx + dy * dy

        -- Sticky Logic: Is this our current locked target?
        local isSticky = (part == previous) and (score <= radius2 or (now and now < stickyUntil))
        
        -- Reject if outside FOV and not sticky
        if score > radius2 and not isSticky then
            return nil, false
        end

        -- Line of Sight Check
        if sightParams then
            local origin = camera.CFrame.Position
            local dir = part.Position - origin
            local dist = dir.Magnitude
            
            -- Cheap culling: Skip if behind camera or too far
            if dir:Dot(camera.CFrame.LookVector) > 0 and dist < 500 then
                local hit = workspace:Raycast(origin, dir, sightParams)
                if hit and not hit.Instance:IsDescendantOf(character) then
                    return nil, false
                end
            end
        end

        -- If sticky, return immediately (Priority)
        if isSticky then
            return part, score <= radius2
        end

        -- Scoring: Update if better than current best
        if Settings.PrioritiseClosest then
            local otherRoot = character:FindFirstChild("HumanoidRootPart")
            if not otherRoot or not otherRoot:IsA("BasePart") then
                return nil, false
            end
            local offset = otherRoot.Position - myRoot.Position
            score = offset:Dot(offset)
        end

        if score < bestScore then
            bestScore = score
            targetPart = part
        end
        return nil, false
    end

    if not Settings.TargetPlayers then
        return nil, false
    end

    -- Sticky aim applies within each priority group. A marked player
    -- in range always takes precedence over an unmarked lock.
    local gracePart
    for pass = 1, 2 do
        for _, player in ipairs(candidates) do
            local marked = listRoles[player.UserId] == "Target"
            if marked == (pass == 1) and eligible(player) then
                local locked, inside = checkCharacter(player.Character)
                if locked then
                    if inside or not marked then return locked, inside end
                    gracePart = locked
                end
            end
        end
        if targetPart then return targetPart, true end
    end
    return gracePart, false

end

-- ────────────────────────────────────────────────────────────────────────
-- 3. VISUAL OVERLAYS
-- ────────────────────────────────────────────────────────────────────────

local function newLine(name)
    local line = make("Frame", overlay, name, 0, 0, 0, 1)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    return line
end

local function drawLine(line, x, y, point, colour)
    local dx, dy = point.X - x, point.Y - y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        line.Visible = false
        return
    end
    line.Position = UDim2.fromOffset(x + dx / 2, y + dy / 2)
    line.Size = UDim2.fromOffset(length, 1)
    line.Rotation = math.deg(math.atan2(dy, dx))
    if line.BackgroundColor3 ~= colour then
        line.BackgroundColor3 = colour
    end
    line.Visible = true
end

local targetLine = newLine("TargetSnapLine")

local function drawTarget(camera, cursor, part)
    if Settings.TargetLine and camera and part and part.Parent then
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if visible and point.Z > 0 then
            drawLine(
                targetLine,
                cursor.X,
                cursor.Y,
                point,
                Settings.TargetLineColour or Settings.TargetColour
            )
            return
        end
    end
    if targetLine.Visible then
        targetLine.Visible = false
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 4. MAIN UPDATE LOOP (THE HAND)
-- ────────────────────────────────────────────────────────────────────────

local lastCursor, lastRadius, nextPreview = nil, nil, 0
local ringShown, labelShown = ring.Visible, label.Visible

function actions.updatePreview()
    -- Sync UI Visibility
    if ringShown ~= flags.showFov then
        ringShown = flags.showFov
        ring.Visible = ringShown
        lastRadius = nil
    end
    if labelShown ~= flags.preview then
        labelShown = flags.preview
        label.Visible = labelShown
        lastCursor, nextPreview = nil, 0
    end
    if not Settings.TargetLine and targetLine.Visible then
        targetLine.Visible = false
    end
    
    -- Early Exit if disabled and no visuals needed
    if not Settings.Enabled and not ringShown and not labelShown and not Settings.TargetLine then
        stickyPart, stickyUntil = nil, 0
        return
    end

    local camera = workspace.CurrentCamera
    local aiming = Settings.Enabled
        and camera
        and windowActive
        and not watching
        and not guiService.MenuIsOpen
        and not inputService:GetFocusedTextBox()
    
    local stickyActive = aiming and Settings.LockMode == "Mouse aim" and Settings.StickyAim
    if not stickyActive then
        stickyPart, stickyUntil = nil, 0
    end

    local cursor = inputService:GetMouseLocation()
    local radius = flags.VisualFOV
    
    -- Update FOV Ring Position/Size
    if lastCursor ~= cursor or lastRadius ~= radius then
        if ringShown then
            ring.Position = UDim2.fromOffset(cursor.X, cursor.Y)
            if lastRadius ~= radius then
                ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
            end
        end
        if labelShown then
            label.Position = UDim2.fromOffset(cursor.X, cursor.Y + radius + 6)
        end
        lastCursor, lastRadius = cursor, radius
    end

    local now = os.clock()
    
    -- Throttle preview updates if not aiming
    if not aiming and not Settings.TargetLine then
        if not labelShown or now < nextPreview then
            return
        end
        nextPreview = now + 0.1
    end

    -- CORE: Get Target
    local part, inside = GetClosestTarget(camera, cursor, stickyPart, now)
    
    -- Update Sticky State
    if stickyActive then
        stickyPart = part
        if inside then
            stickyUntil = now + Settings.StickyTime
        end
    end

    -- Visuals
    if Settings.TargetLine then
        drawTarget(camera, cursor, part)
    end
    if flags.preview then
        local name = part and part.Parent.Name or "No target"
        if label.Text ~= name then
            label.Text = name
        end
    end

    -- CORE: Apply Aim
    if aiming and part and camera then
        if Settings.LockMode == "Mouse aim" then
            -- Requires a mouse hook utility (e.g., from a library)
            movePointer(camera, part, cursor)
        else
            -- Camera Lerp
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, part.Position),
                Settings.Smoothing
            )
        end
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. DEBUG / UTILITY
-- ────────────────────────────────────────────────────────────────────────

function actions.checkTarget()
    local part = GetClosestTarget(workspace.CurrentCamera)
    library:notify(part and part.Parent.Name or "No eligible target in FOV")
end
local playerRows = {}

local function roleColour(person)
    local role = listRoles[person.UserId]
    if role == "Target" then
        return Settings.TargetColour
    end
    if role == "Friendly" then
        return Settings.FriendlyColour
    end
    return Settings.NormalColour
end

local function displayName(person)
    if Settings.NameMode == "Username" then
        return person.Name
    end
    if Settings.NameMode == "Both" then
        return person.DisplayName .. " (@" .. person.Name .. ")"
    end
    return person.DisplayName
end

local function updateAvatar(person)
    local id = person and person.UserId
    if avatarUserId == id then
        return
    end
    avatarUserId = id
    avatarPreview.Visible = id ~= nil
    avatarPreview.Image = id and ("rbxthumb://type=Avatar&id=%d&w=420&h=420"):format(id) or ""
end

-- Read only explicitly shared server information. Player location is unrelated.
do
    local storage = game:GetService("ReplicatedStorage")
    local roots = {Africa=true, America=true, Antarctica=true, Arctic=true, Asia=true,
        Atlantic=true, Australia=true, Europe=true, Indian=true, Pacific=true, Etc=true}
    local function zone(text)
        if type(text) ~= "string" then return end
        text = text:gsub("<[^>]*>", "")
        for root, location in text:gmatch("(%a+)/([%w_+%-/]+)") do
            if roots[root] and location:match("^%a") then
                return root .. "/" .. location
            end
        end
        return
    end
    local cached, nextScan = nil, 0
    local function visibleZone(label)
        if not label:IsDescendantOf(playerGui) or label:IsDescendantOf(menu)
            or label:IsDescendantOf(overlay) then return end
        if label.TextTransparency >= 1 then return end
        local name = zone(label.Text)
        if not name then return end
        local node = label
        while node and node ~= playerGui do
            if node:IsA("GuiObject") and not node.Visible then return end
            if node:IsA("ScreenGui") and not node.Enabled then return end
            local key = node.Name:lower()
            if key:find("chat",1,true) or key:find("timezonepicker",1,true) then return end
            node = node.Parent
        end
        return name
    end
    local function sharedRegion()
        for _, container in ipairs({storage, workspace, game}) do
            for _, key in ipairs({"ServerRegion","ServerTimezone","ServerTimeZone","ServerLocation"}) do
                local code = container:GetAttribute(key)
                if not code then
                    local value = container:FindFirstChild(key)
                    if value and value:IsA("StringValue") then code = value.Value end
                end
                local name = zone(code)
                if name then return name end
                if type(code) == "string" and code:match("^%a%a%a?$") then return code:upper() end
            end
        end
        -- Reuse the game's own visible timezone label. Never convert it to a data centre code.
        if cached then
            local name = visibleZone(cached)
            if name then return name end
            cached, nextScan = nil, 0
        end
        if os.clock() >= nextScan then
            nextScan = os.clock() + 5
            for _, item in ipairs(playerGui:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local name = visibleZone(item)
                    if name then
                        cached = item
                        return name
                    end
                end
            end
        end
        return "—"
    end
    function actions.updateNetwork()
        local row = playerRows[localPlayer]
        if not row then return end
        local ok, seconds = pcall(function() return localPlayer:GetNetworkPing() end)
        local ping = "—"
        if ok and type(seconds) == "number" and seconds >= 0 and seconds < math.huge then
            ping = tostring(math.floor(seconds * 1000 + 0.5)) .. " ms"
        end
        local region = sharedRegion()
        local display = region:find("/",1,true) and region or ("Server " .. region)
        row.Network.Text = display .. " • " .. ping
    end
end

function actions.filterRoster()
    local q = searchBox.Text:lower():match("^%s*@?(.-)%s*$")
    local shown, total = 0, 0
    for person, entry in pairs(playerRows) do
        total = total + 1
        entry.Visible = q == "" or person.Name:lower():find(q,1,true) ~= nil
            or person.DisplayName:lower():find(q,1,true) ~= nil
            or tostring(person.UserId):find(q,1,true) ~= nil
        if entry.Visible then shown = shown + 1 end
    end
    countLabel.Text = q == "" and ("Connected players  •  " .. total)
        or ("Matches  " .. shown .. " / " .. total)
end

-- Draw a small crown without relying on emoji fonts. Only one row gets the perimeter light.
do
    local ownerRow, trail, clock
    function actions.decorateRow(person, entry)
        if person.UserId ~= 1027452836 then return end
        ownerRow, trail, clock = entry, {}, 0
        local violet = Color3.fromRGB(146, 56, 255)
        local core = Color3.fromRGB(203, 145, 255)
        local crown = make("Frame", entry, "Crown", 0, 0, 18, 11)
        crown.Position = UDim2.new(0.5,-9,0,2)
        crown.BackgroundTransparency = 1
        crown.ZIndex = 5
        -- Layer translucent violet light behind the crisp crown silhouette.
        local function crownBar(x,y,w,h,angle)
            local function layer(name,spread,tint,opacity,z)
                local bar = make("Frame",crown,name,x-spread,y-spread,w+2*spread,h+2*spread)
                bar.BackgroundColor3 = tint
                bar.BackgroundTransparency = 1-opacity
                bar.ZIndex = z
                bar.Rotation = angle or 0
                if spread > 0 then
                    Instance.new("UICorner",bar).CornerRadius = UDim.new(0,spread+1)
                end
            end
            layer("Halo",4,violet,0.065,1)
            layer("Bloom",2,violet,0.19,2)
            layer("Rim",1,violet,0.52,3)
            layer("Core",0,core,1,4)
        end
        crownBar(2,9,14,1)
        crownBar(2,6,14,2)
        crownBar(1,3,3,5,-19)
        crownBar(14,3,3,5,19)
        crownBar(7,3,4,4,45)
        crownBar(8,0,2,2,45)
        crownBar(0,1,2,2)
        crownBar(16,1,2,2)
        for i=1,16 do
            local bit = make("Frame",entry,"Trail",0,0,5,2)
            bit.AnchorPoint = Vector2.new(0.5,0.5)
            bit.BackgroundTransparency = ((i-1)/16)^0.8
            bit.ZIndex = 4
            trail[i] = bit
        end
    end
    connect(runService.RenderStepped,function(dt)
        if not ownerRow or not ownerRow.Parent or not ownerRow.Visible or not menu.Enabled
            or not roster.Parent.Parent.Visible then return end
        local w,h = ownerRow.AbsoluteSize.X-6,ownerRow.AbsoluteSize.Y-6
        if w <= 0 or h <= 0 then return end
        local length = 2*(w+h)
        clock = (clock+dt/4.2)%1
        for i,bit in ipairs(trail) do
            local d = (clock*length-(i-1)*3)%length
            local x,y,angle
            if d<w then x,y,angle=d,0,0
            elseif d<w+h then x,y,angle=w,d-w,90
            elseif d<2*w+h then x,y,angle=2*w+h-d,h,0
            else x,y,angle=0,length-d,90 end
            bit.Position = UDim2.fromOffset(x+3,y+3)
            bit.Rotation = angle
            bit.BackgroundColor3 = library.libColor:Lerp(Color3.new(1,1,1),0.8/i)
        end
    end)
end

local function updateRows()
    updateAvatar(selectedPlayer)
    roster.ScrollBarImageColor3 = Settings.menuaccent
    for person, entry in pairs(playerRows) do
        local selected = person == selectedPlayer
        entry.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        entry.BorderColor3 = (selected or entry:GetAttribute("Hovered")) and Settings.menuaccent
            or Color3.fromRGB(60, 60, 60)
        entry.Accent.Visible = selected
        entry.Accent.BackgroundColor3 = Settings.menuaccent
        entry.User.Text = person.DisplayName .. " (@" .. person.Name .. ")"
        entry.Role.Text = person == localPlayer and "YOU" or (listRoles[person.UserId] or "None")
        entry.Role.TextColor3 = listRoles[person.UserId] and roleColour(person)
            or Color3.fromRGB(190, 190, 195)
    end
    if selectedPlayer then
        selectionLabel.Text = "@"
            .. selectedPlayer.Name
            .. "\n"
            .. (
                selectedPlayer == localPlayer and "YOU"
                or listRoles[selectedPlayer.UserId]
                or "None"
            )
            .. "\nID  " .. tostring(selectedPlayer.UserId)
    else
        selectionLabel.Text = "Select a player"
    end
end

function actions.assignRole(role)
    if not selectedPlayer or selectedPlayer == localPlayer then
        library:notify("Select another player first")
        return
    end
    if role == "None" then
        listRoles[selectedPlayer.UserId] = nil
    else
        listRoles[selectedPlayer.UserId] = role
    end
    rebuildCandidates(playerRows)
    updateRows()
end

do
    local follow

    function actions.stopTeleport()
        if follow then
            follow:Disconnect()
            follow = nil
            teleportButton.Text = "Teleport to player"
        end
    end

    local function liveRoot(person)
        local character = person.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if
            humanoid
            and humanoid.Health > 0
            and root
            and root:IsA("BasePart")
            and root:IsDescendantOf(workspace)
        then
            return root
        end
        return nil
    end


    
    local previousSubject, previousType, previousCamera, observedSubject

    local function subject(person)
        local character = person.Character
        if not character then
            return nil
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health <= 0 then
            return nil
        end
        return humanoid or character:FindFirstChild("HumanoidRootPart")
    end

    function actions.stopSpectate()
        if not watching then
            return
        end
        watching:Disconnect()
        watching = nil
        local camera = workspace.CurrentCamera
        if camera and camera == previousCamera then
            local restore = previousSubject
            if not restore or not restore.Parent then
                restore = subject(localPlayer)
            end
            if restore then
                camera.CameraSubject = restore
            end
            camera.CameraType = previousType
        end
        previousCamera, previousSubject, previousType, observedSubject = nil, nil, nil, nil
        spectateButton.Text = "Spectate"
    end

    function actions.toggleSpectate()
        if watching then
            actions.stopSpectate()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer or target.Parent ~= players then
            library:notify("Select another player first")
            return
        end
        if not workspace.CurrentCamera or not subject(target) then
            library:notify("Wait for the player to spawn")
            return
        end
        actions.stopTeleport()

        local function updateView()
            if target ~= selectedPlayer or target.Parent ~= players then
                actions.stopSpectate()
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
            if camera ~= previousCamera then
                previousCamera = camera
                previousSubject = camera.CameraSubject
                previousType = camera.CameraType
                observedSubject = nil
                camera.CameraType = Enum.CameraType.Custom
            end

            local nextSubject = subject(target)
            if
                nextSubject
                and (nextSubject ~= observedSubject or camera.CameraSubject ~= nextSubject)
            then
                camera.CameraSubject = nextSubject
            end
            observedSubject = nextSubject
            spectateButton.Text = nextSubject and "Stop spectating" or "Stop (waiting for spawn)"
        end
        watching = runService.Heartbeat:Connect(updateView)
        updateView()
    end

    function actions.stopPlayerActions()
        actions.stopTeleport()
        actions.stopSpectate()
    end

    function actions.toggleTeleport()
        if follow then
            actions.stopTeleport()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer then
            library:notify("Select another player first")
            return
        end

        local root, destination = liveRoot(localPlayer), liveRoot(target)
        if not root or not destination then
            library:notify("Both characters must be alive and loaded")
            return
        end
        actions.stopSpectate()
        teleportButton.Text = "Stop following"
        follow = runService.RenderStepped:Connect(function()
            if
                selectedPlayer ~= target
                or target.Parent ~= players
                or liveRoot(localPlayer) ~= root
                or liveRoot(target) ~= destination
            then
                actions.stopTeleport()
                return
            end
            root.CFrame = destination.CFrame
        end)
    end
end

local function refreshPlayers(exclude)
    if exclude then
        if selectedPlayer == exclude then
            actions.stopPlayerActions()
            selectedPlayer = nil
        end
        listRoles[exclude.UserId] = nil
        if playerRows[exclude] then
            playerRows[exclude]:Destroy()
        end
        playerRows[exclude] = nil
    end

    local count = 0
    for _, person in ipairs(players:GetPlayers()) do
        if person ~= exclude then
            count = count + 1
            if not playerRows[person] then
                local top = person.UserId == 1027452836 and 13 or 0
                local entry = make("TextButton", roster, person.Name, 0, 0, 236, 40 + top)
                actions.decorateRow(person,entry)
                entry.AutoButtonColor = false
                entry.BorderSizePixel = 1
                local gradient = Instance.new("UIGradient")
                gradient.Rotation = 90
                gradient.Color =
                    ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
                gradient.Parent = entry
                make("Frame", entry, "Accent", 0, 0, 3, 40 + top)
                entry.MouseEnter:Connect(function()
                    entry:SetAttribute("Hovered", true)
                    entry.BorderColor3 = Settings.menuaccent
                end)
                entry.MouseLeave:Connect(function()
                    entry:SetAttribute("Hovered", false)
                    if person ~= selectedPlayer then
                        entry.BorderColor3 = Color3.fromRGB(60, 60, 60)
                    end
                end)
                local userText = make("TextLabel", entry, "User", 8, 1 + top, 222, 19)
                local roleText = make("TextLabel", entry, "Role", 8, 20 + top, 92, 18)
                if person == localPlayer then
                    roleText.Size = UDim2.fromOffset(34,18)
                    local network = make("TextLabel", entry, "Network", 42, 20 + top, 155, 18)
                    network.BackgroundTransparency = 1
                    network.TextSize = 12
                    network.TextScaled = true
                    network.TextWrapped = false
                    local limit = Instance.new("UITextSizeConstraint",network)
                    limit.MinTextSize = 7
                    limit.MaxTextSize = 12
                    network.TextXAlignment = Enum.TextXAlignment.Right
                    network.TextColor3 = Color3.fromRGB(205,205,218)
                end
                for _, line in ipairs({ userText, roleText }) do
                    line.BackgroundTransparency = 1
                    line.TextTruncate = Enum.TextTruncate.AtEnd
                    line.TextXAlignment = Enum.TextXAlignment.Left
                    line.Font = Enum.Font.Code
                    line.TextStrokeTransparency = 0
                    line.TextSize = 13
                end
                entry.Activated:Connect(function()
                    if selectedPlayer ~= person then
                        actions.stopPlayerActions()
                    end
                    selectedPlayer = person
                    updateRows()
                end)
                playerRows[person] = entry
            end
        end
    end
    rebuildCandidates(playerRows)
    actions.filterRoster()
    updateRows()
end

local highlights = {}
local nameTags = {}

local markers = {}

local function discard(cache, person)
    local item = cache[person]
    if item then
        item:Destroy()
        cache[person] = nil
    end
end

local function removeMarker(person)
    local marker = markers[person]
    if not marker then
        return
    end
    if marker.box then
        marker.box:Destroy()
    end
    if marker.line then
        marker.line:Destroy()
    end
    markers[person] = nil
end

local function RemoveHighlight(person)
    discard(highlights, person)
    discard(nameTags, person)
    removeMarker(person)
end

local function ClearHighlights()
    for person in pairs(highlights) do
        discard(highlights, person)
    end
    for person in pairs(nameTags) do
        discard(nameTags, person)
    end
    for person in pairs(markers) do
        removeMarker(person)
    end
end

local function updateOutline(otherPlayer, character)
    local colour = roleColour(otherPlayer)
    local highlight = highlights[otherPlayer]

    if not highlight or highlight.Parent ~= character then
        discard(highlights, otherPlayer)

        highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.Adornee = character

        highlight.FillTransparency = 0.8
        highlight.OutlineTransparency = 0
        highlight.Parent = character

        highlights[otherPlayer] = highlight
    end

    local depth = Settings.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded
    if highlight.DepthMode ~= depth then
        highlight.DepthMode = depth
    end
    if highlight.FillColor ~= colour then
        highlight.FillColor = colour
    end
    if highlight.OutlineColor ~= colour then
        highlight.OutlineColor = colour
    end
end

local function updateName(otherPlayer, character)
    local head = character:FindFirstChild("Head")
    local nameTag = nameTags[otherPlayer]

    if nameTag and nameTag.Adornee ~= head then
        nameTag:Destroy()
        nameTags[otherPlayer] = nil
        nameTag = nil
    end
    if head and not nameTag then
        nameTag = Instance.new("BillboardGui")
        nameTag.Name = "PlayerNameTag"
        nameTag.Adornee = head
        nameTag.Size = UDim2.fromOffset(180, 25)
        nameTag.StudsOffset = Vector3.new(0, 2, 0)

        nameTag.MaxDistance = 0 -- Range is handled centrally in updatePerson.
        nameTag.Parent = head

        local tagText = Instance.new("TextLabel")

        tagText.Name = "NameLabel"
        tagText.Size = UDim2.fromScale(1, 1)
        tagText.BackgroundTransparency = 1
        tagText.TextStrokeTransparency = 0.2
        tagText.Font = Enum.Font.Code
        tagText.TextSize = 14
        tagText.Parent = nameTag

        nameTags[otherPlayer] = nameTag
    end
    if nameTag then
        if nameTag.AlwaysOnTop ~= Settings.ThroughWalls then
            nameTag.AlwaysOnTop = Settings.ThroughWalls
        end

        local nameLabel = nameTag:FindFirstChild("NameLabel")
        if nameLabel then
            local name = displayName(otherPlayer)
            if nameLabel.Text ~= name then
                nameLabel.Text = name
            end
            if nameLabel.TextColor3 ~= Settings.NameColour then
                nameLabel.TextColor3 = Settings.NameColour
            end
        end
    end
end

local function updateMarker(person, character, humanoid)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then
        removeMarker(person)
        return
    end
    local marker = markers[person] or {}
    markers[person] = marker
    marker.root = root
    marker.colour = roleColour(person)
    marker.visible = Settings.ThroughWalls
    local camera = workspace.CurrentCamera
    if not marker.visible and camera then
        local ignore = { character }
        if localPlayer.Character then
            table.insert(ignore, localPlayer.Character)
        end
        marker.visible = #camera:GetPartsObscuringTarget({ root.Position }, ignore) == 0
    end

    if Settings.SnapLines then
        marker.line = marker.line or newLine("PlayerSnapLine")
    elseif marker.line then
        marker.line:Destroy()
        marker.line = nil
    end

    if Settings.BoxESP then
        if not marker.box then
            local box = make("Frame", overlay, "PlayerBox", 0, 0, 0, 0)
            box.BackgroundTransparency = 1
            box.Visible = false
            marker.box = box
            marker.stroke = Instance.new("UIStroke")
            marker.stroke.Thickness = 1
            marker.stroke.Parent = box
        end
        marker.stroke.Color = marker.colour
        local head = character:FindFirstChild("Head")
        local leg = character:FindFirstChild("Left Leg")
        marker.top = head and (head.Position.Y - root.Position.Y + head.Size.Y / 2) or 2.5
        marker.bottom = root.Size.Y / 2 + humanoid.HipHeight + (leg and leg.Size.Y or 0)
        marker.width = math.max(root.Size.X, (marker.top + marker.bottom) * 0.6)
    elseif marker.box then
        marker.box:Destroy()
        marker.box, marker.stroke = nil, nil
    end
end

local function updatePerson(person)
    local character = person.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        RemoveHighlight(person)
        return
    end
    if Settings.ESPDistanceCheck then
        local camera = workspace.CurrentCamera
        local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
        if not camera or not root or not root:IsA("BasePart")
            or (root.Position - camera.CFrame.Position).Magnitude > Settings.ESPDistance then
            RemoveHighlight(person)
            return
        end
    end
    if Settings.ShowESP then
        updateOutline(person, character)
    else
        discard(highlights, person)
    end
    if Settings.NameESP then
        updateName(person, character)
    else
        discard(nameTags, person)
    end
    if Settings.SnapLines or Settings.BoxESP then
        updateMarker(person, character, humanoid)
    else
        removeMarker(person)
    end
end

local function renderMarkers()
    if not next(markers) then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    for person, marker in pairs(markers) do
        local root = marker.root
        local point, visible
        if camera and marker.visible and root.Parent and root.Parent == person.Character then
            point, visible = camera:WorldToViewportPoint(root.Position)
        end
        if marker.line then
            if visible and Settings.SnapLines then
                drawLine(marker.line, viewport.X / 2, viewport.Y, point, marker.colour)
            else
                marker.line.Visible = false
            end
        end
        local box = marker.box
        if box then
            if visible and Settings.BoxESP then
                local top =
                    camera:WorldToViewportPoint(root.Position + Vector3.new(0, marker.top, 0))
                local bottom =
                    camera:WorldToViewportPoint(root.Position - Vector3.new(0, marker.bottom, 0))
                local side = camera:WorldToViewportPoint(
                    root.Position + camera.CFrame.RightVector * marker.width
                )
                local width = math.abs(side.X - point.X)
                local height = math.abs(bottom.Y - top.Y)
                box.Visible = top.Z > 0 and bottom.Z > 0 and height >= 1 and width >= 1
                if box.Visible then
                    box.Position = UDim2.fromOffset(point.X - width / 2, math.min(top.Y, bottom.Y))
                    box.Size = UDim2.fromOffset(width, height)
                end
            else
                box.Visible = false
            end
        end
    end
end

local function matchesFilter(person)
    local filter = Settings.HighlightFilter
    local role = listRoles[person.UserId]
    if filter == "All" then
        return true
    end
    if filter == "Unassigned" then
        return role == nil
    end
    if filter == "None" then
        return false
    end
    return role == filter
end

local rowAccent, rowTarget, rowFriendly
local highlightTimer = 0

local function updateHighlights(delta)
    highlightTimer = highlightTimer + delta
    if highlightTimer < 0.1 then
        return
    end
    highlightTimer = 0
    if
        menu.Enabled
        and roster.Parent.Parent.Visible
        and (
            rowAccent ~= Settings.menuaccent
            or rowTarget ~= Settings.TargetColour
            or rowFriendly ~= Settings.FriendlyColour
        )
    then
        rowAccent, rowTarget, rowFriendly =
            Settings.menuaccent, Settings.TargetColour, Settings.FriendlyColour
        updateRows()
    end
    if not (Settings.ShowESP or Settings.NameESP or Settings.BoxESP or Settings.SnapLines) then
        if next(highlights) or next(nameTags) or next(markers) then
            ClearHighlights()
        end
        return
    end
    for person in pairs(playerRows) do
        if person ~= localPlayer and matchesFilter(person) then
            updatePerson(person)
        else
            RemoveHighlight(person)
        end
    end
end

local movementStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
    Enum.HumanoidStateType.GettingUp,
}
local activeHumanoid
local originalSpeed
local originalStates = {}

local function restoreMovement()
    local hum = activeHumanoid
    activeHumanoid = nil
    if hum and hum.Parent then
        hum.WalkSpeed = originalSpeed
        for state, enabled in pairs(originalStates) do
            hum:SetStateEnabled(state, enabled)
        end
    end
    originalStates = {}
end

function actions.updateSpeed()
    if not Settings.Speed_Enabled then
        if activeHumanoid then
            restoreMovement()
        end
        return
    end

    local character = localPlayer.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum ~= activeHumanoid then
        restoreMovement()
        if not hum then
            return
        end
        activeHumanoid = hum
        originalSpeed = hum.WalkSpeed
        for _, state in ipairs(movementStates) do
            originalStates[state] = hum:GetStateEnabled(state)
            hum:SetStateEnabled(state, false)
        end
    end
    if not hum then
        return
    end

    local speed = 16 * (Settings.SpeedMultiplier or 35)
    if hum.WalkSpeed ~= speed then
        hum.WalkSpeed = speed
    end
end

local flight, mount, flyingHumanoid, oldAutoRotate
local originalCollision = {}
local clipCharacter

local function stopFlight()
    if flight then
        flight:Destroy()
    end
    if mount then
        mount:Destroy()
    end
    if flyingHumanoid and flyingHumanoid.Parent then
        flyingHumanoid.AutoRotate = oldAutoRotate
    end
    flight, mount, flyingHumanoid = nil, nil, nil
end

local added, removed, includeAccessories

local function trackPart(part)
    if
        part:IsA("BasePart")
        and originalCollision[part] == nil
        and (includeAccessories or not part:FindFirstAncestorOfClass("Accessory"))
    then
        originalCollision[part] = part.CanCollide
    end
end

local function releasePart(part)
    local enabled = originalCollision[part]
    if enabled == nil then
        return
    end
    originalCollision[part] = nil
    if part.Parent and part.CanCollide ~= enabled then
        part.CanCollide = enabled
    end
end

local function restoreCollision()
    if added then
        added:Disconnect()
        added = nil
    end
    if removed then
        removed:Disconnect()
        removed = nil
    end
    for part in pairs(originalCollision) do
        releasePart(part)
    end
    clipCharacter = nil
end

local function updatePhysics()
    if not Settings.Noclip and not Settings.Fly and not clipCharacter and not flight then
        return
    end

    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local alive = hum and hum.Health > 0
    if
        clipCharacter
        and (
            not Settings.Noclip
            or clipCharacter ~= char
            or not alive
            or includeAccessories ~= Settings.IncludeAccessories
        )
    then
        restoreCollision()
    end
    if Settings.Noclip and alive then
        if not clipCharacter then
            clipCharacter, includeAccessories = char, Settings.IncludeAccessories
            added = char.DescendantAdded:Connect(trackPart)
            removed = char.DescendantRemoving:Connect(releasePart)
            for _, part in ipairs(char:GetDescendants()) do
                trackPart(part)
            end
        end
        for part in pairs(originalCollision) do
            if part.CanCollide then
                part.CanCollide = false
            end
        end
    end
    if not Settings.Fly then
        if flight then
            stopFlight()
        end
        return
    end

    local root = alive and char:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera or hum.Sit then
        if flight then
            stopFlight()
        end
        return
    end
    if not flight or flight.Parent ~= root or flyingHumanoid ~= hum then
        stopFlight()
        flyingHumanoid = hum
        oldAutoRotate = hum.AutoRotate
        hum.AutoRotate = false
        mount = Instance.new("Attachment")
        mount.Parent = root
        flight = Instance.new("LinearVelocity")
        flight.Attachment0 = mount
        flight.RelativeTo = Enum.ActuatorRelativeTo.World
        flight.ForceLimitsEnabled = false
        flight.Parent = root
    end

    local direction = Vector3.zero
    if not inputService:GetFocusedTextBox() and not listening then
        local function axis(positive, negative)
            return (inputService:IsKeyDown(positive) and 1 or 0)
                - (inputService:IsKeyDown(negative) and 1 or 0)
        end
        direction = camera.CFrame.LookVector * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + camera.CFrame.RightVector * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + Vector3.yAxis * axis(Enum.KeyCode.Space, Enum.KeyCode.LeftControl)
    end
    if direction.Magnitude > 1 then
        direction = direction.Unit
    end
    flight.VectorVelocity = direction * Settings.FlySpeed
end

local function applyBinding(entry)
    local active = entry.mode == "Always" or (entry.armed and (entry.mode ~= "Hold" or entry.held))
    entry.apply(active == true)
    entry.draw()
end

local function setMode(entry, mode)
    entry.mode = mode
    entry.held = false
    entry.armed = mode ~= "Toggle"
    applyBinding(entry)
end

local function releaseHeld(exceptEntry)
    for _, entry in pairs(bindings) do
        if entry.held and entry ~= exceptEntry then
            entry.held = false
            applyBinding(entry)
        end
    end
end

-- Colour panels share one open state. Mouse coordinates match the menu's GUI inset.
do
    local active, opener
    local function contains(item)
        local p, size = item.AbsolutePosition, item.AbsoluteSize
        return mouse.X >= p.X and mouse.X < p.X + size.X
            and mouse.Y >= p.Y and mouse.Y < p.Y + size.Y
    end
    function actions.dismissColour()
        if active then active.Visible = false end
        active, opener = nil, nil
        library.colorpicking = false
    end
    function actions.toggleColour(panel, button)
        local closing = active == panel and panel.Visible
        actions.dismissColour()
        for _, other in ipairs(library.toInvis) do other.Visible = false end
        if closing then return end
        active, opener = panel, button
        panel.Visible = true
    end
    connect(inputService.InputBegan, function(input)
        if not active then return end
        local kind = input.UserInputType
        if input.KeyCode == Enum.KeyCode.Escape or
            ((kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2)
            and not contains(active) and not contains(opener)) then
            actions.dismissColour()
        end
    end)
    function actions.bindColour(panel, strip, square, flag, update)
        panel.Visible = false
        panel.Active = true
        strip.Active, square.Active = true, true
        local lastHue = 0
        local function sync()
            local h,s,v = flags[flag]:ToHSV()
            if s > 0 and v > 0 then lastHue = h end
            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
            return s,v
        end
        panel:GetPropertyChangedSignal("Visible"):Connect(function()
            if panel.Visible then sync()
            elseif active == panel then actions.dismissColour() end
        end)
        local function bind(control)
            control.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    or active ~= panel or library.colorpicking then return end
                local s,v = sync()
                library.colorpicking = true
                local oldX, oldY
                repeat
                    local x,y = mouse.X, mouse.Y
                    if oldX ~= x or oldY ~= y then
                        oldX, oldY = x,y
                        local p, size = control.AbsolutePosition, control.AbsoluteSize
                        local vertical = math.clamp((y - p.Y) / math.max(1,size.Y), 0, 1)
                        if control == strip then
                            lastHue = vertical
                            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
                        else
                            s = math.clamp((x - p.X) / math.max(1,size.X), 0, 1)
                            v = 1 - vertical
                        end
                        update(Color3.fromHSV(lastHue,s,v))
                    end
                    runService.RenderStepped:Wait()
                until active ~= panel or not panel.Visible or not menu.Enabled or not windowActive
                    or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                if active == panel then library.colorpicking = false end
            end)
        end
        bind(strip)
        bind(square)
    end
end

-- Only the title strip moves the popup. Keep its controls and close button independent.
do
    local pointer, start, origin
    function actions.placePopup(x,y)
        local bounds = blocker.AbsoluteSize
        popup.Position = UDim2.fromOffset(
            math.clamp(x,0,math.max(0,bounds.X-popup.Size.X.Offset)),
            math.clamp(y,0,math.max(0,bounds.Y-popup.Size.Y.Offset)))
    end
    local function clampPopup()
        if blocker.Visible then actions.placePopup(popup.Position.X.Offset,popup.Position.Y.Offset) end
    end
    popupTitle.Active = true
    popupTitle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pointer, start, origin = input, input.Position, popup.Position
        end
    end)
    connect(inputService.InputChanged,function(input)
        if not pointer or not blocker.Visible or not menu.Enabled then return end
        if input == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            actions.placePopup(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
        end
    end)
    connect(inputService.InputEnded,function(input)
        if input == pointer then pointer = nil end
    end)
    local function stop() pointer = nil end
    connect(inputService.WindowFocusReleased,stop)
    connect(blocker:GetPropertyChangedSignal("Visible"),stop)
    connect(blocker:GetPropertyChangedSignal("AbsoluteSize"),clampPopup)
    connect(popup:GetPropertyChangedSignal("Size"),clampPopup)
end

function actions.closePopup()
    currentPopup, listening = nil, nil
    blocker.Visible = false
end

local function popupButton(parent, title, x, y, width, selected, callback)
    local surface = make("Frame", parent, selected and "Selected" or "Button", x, y + 3, width, 19)
    surface.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(35, 35, 35)
    surface.BorderSizePixel = 2
    surface.BorderColor3 = Color3.new(0, 0, 0)
    local gradient = Instance.new("UIGradient", surface)
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
    local item = make("TextButton", surface, "Choice", 0, 0, width, 19)
    item.BackgroundTransparency = 1
    item.AutoButtonColor = false
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextStrokeTransparency = 0
    local edge = Instance.new("UIStroke", item)
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.LineJoinMode = Enum.LineJoinMode.Round
    edge.Color = Color3.fromRGB(60, 60, 60)
    item.MouseEnter:Connect(function() edge.Color = library.libColor end)
    item.MouseLeave:Connect(function() edge.Color = Color3.fromRGB(60, 60, 60) end)
    item.Text = title
    item.TextSize = 13
    item.Activated:Connect(callback)
    return item
end

-- The override affects only the cursor line. Reset restores the shared target colour.
local function addLineColourPicker(y)
    local row = make("TextButton", popup, "LineColour", 10, y, 240, 22)
    row.Text = "Colour"
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.BackgroundTransparency = 1
    row.TextSize = 13
    local swatch = make("Frame", row, "Swatch", 214, 6, 20, 10)
    swatch.BorderSizePixel = 2
    swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    row.MouseEnter:Connect(function()
        swatch.BorderColor3 = library.libColor
    end)
    row.MouseLeave:Connect(function()
        swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    end)

    -- Match the Colours tab's compact panel, textures and dimensions.
    local panel = make("Frame", popup, "LinePicker", 10, y + 26, 137, 128)
    panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    panel.BorderSizePixel = 1
    panel.BorderColor3 = Color3.fromRGB(60, 60, 60)
    local title = make("TextButton", panel, "Title", 4, 2, 129, 15)
    title.Text = "Target Snap Line"
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SourceSans
    title.TextColor3 = Color3.fromRGB(120, 120, 120)
    title.TextStrokeTransparency = 0
    local function surface(name, x, width, asset)
        local frame = make("Frame", panel, name .. "Border", x, 22, width, 100)
        frame.BorderSizePixel = 2
        frame.BorderColor3 = Color3.fromRGB(60, 60, 60)
        local image = make("ImageButton", frame, name, 0, 0, width, 100)
        image.Image = "rbxassetid://" .. asset
        image.AutoButtonColor = false
        image.BorderSizePixel = 1
        image.BorderColor3 = Color3.new(0, 0, 0)
        return image
    end
    local square = surface("SaturationValue", 5, 100, "2615689005")
    local strip = surface("Hue", 111, 20, "2615692420")
    local field = make("TextBox", popup, "LineHex", 156, y + 48, 94, 25)
    field.Font = Enum.Font.Code
    field.TextColor3 = Color3.new(1, 1, 1)
    field.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    field.TextSize = 13
    field.BorderSizePixel = 1
    field.BorderColor3 = Color3.fromRGB(60, 60, 60)
    field.ClearTextOnFocus = false
    local h, s, v
    local function paint()
        square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        local active = Settings.TargetLineColour or Settings.TargetColour
        swatch.BackgroundColor3 = active
        field.Text = "#" .. active:ToHex():upper()
    end
    local function selectColour(colour)
        Settings.TargetLineColour = colour
        h, s, v = (colour or Settings.TargetColour):ToHSV()
        paint()
    end
    selectColour(Settings.TargetLineColour)
    field.FocusLost:Connect(function()
        local hex = field.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        if not hex then
            paint()
            library:notify("Enter a six-digit colour such as #8855E8")
        elseif
            hex:upper() ~= (Settings.TargetLineColour or Settings.TargetColour):ToHex():upper()
        then
            selectColour(Color3.fromHex(hex))
        else
            paint()
        end
    end)
    local reset = popupButton(popup, "Reset", 156, y + 80, 94, false, function()
        selectColour(nil)
    end)
    local function toggle()
        panel.Visible = not panel.Visible
        field.Visible = panel.Visible
        reset.Parent.Visible = panel.Visible
        popup.Size = UDim2.fromOffset(260, y + (panel.Visible and 166 or 32))
    end
    row.Activated:Connect(toggle)
    title.Activated:Connect(toggle)

    -- Sample only during a drag. Keep hue even when saturation or brightness is zero.
    local function bindDrag(control)
        control.MouseButton1Down:Connect(function()
            repeat
                local origin, size = control.AbsolutePosition, control.AbsoluteSize
                local vertical = math.clamp((mouse.Y - origin.Y) / size.Y, 0, 1)
                if control == strip then
                    h = vertical
                else
                    s = math.clamp((mouse.X - origin.X) / size.X, 0, 1)
                    v = 1 - vertical
                end
                Settings.TargetLineColour = Color3.fromHSV(h, s, v)
                paint()
                runService.RenderStepped:Wait()
            until not panel.Parent
                or not panel.Visible
                or not blocker.Visible
                or not windowActive
                or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
    end
    bindDrag(square)
    bindDrag(strip)
    return y + 160
end

function actions.openPopup(id)
    local entry = bindings[id]
    if not entry then
        return
    end
    if not currentPopup then
        actions.dismissColour()
        for _, panel in ipairs(library.toInvis) do
            panel.Visible = false
        end
        releaseHeld(bindings.Enabled)
        popup.Position = UDim2.fromOffset(mouse.X + 6, mouse.Y + 6)
    end
    currentPopup, listening = id, nil
    blocker.Visible = true
    for _, child in ipairs(popup:GetChildren()) do
        if child:IsA("GuiObject") and child ~= popupTitle and child ~= popupAccent then
            child:Destroy()
        end
    end
    popupTitle.Text = entry.title

    local function redraw()
        actions.openPopup(id)
    end
    popupButton(popup, "×", 225, 7, 25, false, actions.closePopup)
    for i, mode in ipairs({ "Toggle", "Hold", "Always" }) do
        popupButton(popup, mode, 10 + (i - 1) * 82, 40, 76, entry.mode == mode, function()
            setMode(entry, mode)
            redraw()
        end)
    end

    local keyButton
    keyButton = popupButton(popup, "Bind   " .. keyName(entry.key), 10, 72, 156, false, function()
        listening = id
        keyButton.Text = "Press a key…"
    end)
    popupButton(popup, "Clear", 172, 72, 78, false, function()
        entry.key = nil
        entry.held = false
        applyBinding(entry)
        redraw()
    end)
    local y = 104

    local function choice(title, callback, active)
        popupButton(popup, title, 10, y, 240, active, function()
            callback()
            redraw()
        end)
        y = y + 30
    end

    local function adjust(title, flag, step, minimum, maximum)
        local function change(amount)
            local value = math.clamp(flags[flag] + amount, minimum, maximum)
            findOption(flag).changeState(value)
            redraw()
        end
        popupButton(popup, "−", 10, y, 32, false, function()
            change(-step)
        end)
        local valueLabel = make("TextLabel", popup, "Value", 46, y, 168, 25)
        valueLabel.BackgroundTransparency = 1
        valueLabel.TextStrokeTransparency = 0
        valueLabel.TextSize = 13
        valueLabel.Text = title .. "  " .. tostring(flags[flag])
        popupButton(popup, "+", 218, y, 32, false, function()
            change(step)
        end)
        y = y + 30
    end
    if id == "TargetLine" then
        y = addLineColourPicker(y)
    elseif id == "ShowESP" then
        choice("Through walls  " .. (Settings.ThroughWalls and "ON" or "OFF"), function()
            Settings.ThroughWalls = not Settings.ThroughWalls
        end, Settings.ThroughWalls)
        for _, filter in ipairs({ "All", "Target", "Friendly", "Unassigned", "None" }) do
            local title = ({
                All = "All players",
                Target = "Only targets",
                Friendly = "Only friendlies",
                Unassigned = "Unassigned only",
                None = "None · hide all",
            })[filter]
            choice(title, function()
                Settings.HighlightFilter = filter
            end, Settings.HighlightFilter == filter)
        end
    elseif id == "Fly" then
        adjust("Flight speed", "FlySpeed", 5, 5, 200)
        local guide = make("TextLabel", popup, "Help", 10, y, 240, 24)
        guide.BackgroundTransparency = 1
        guide.TextStrokeTransparency = 0
        guide.Text = "WASD   Space ↑   Left Ctrl ↓"
        guide.TextSize = 12
        y = y + 28
    elseif id == "Noclip" then
        choice(
            "Include accessories  " .. (Settings.IncludeAccessories and "ON" or "OFF"),
            function()
                Settings.IncludeAccessories = not Settings.IncludeAccessories
            end,
            Settings.IncludeAccessories
        )
    elseif id == "Speed_Enabled" then
        adjust("Multiplier", "SpeedMultiplier", 1, 1, 35)
    elseif id == "Enabled" then
        for i, mode in ipairs({ "Camlock", "Mouse aim" }) do
            popupButton(
                popup,
                mode,
                10 + (i - 1) * 123,
                y,
                117,
                Settings.LockMode == mode,
                function()
                    Settings.LockMode = mode

                    redraw()
                end
            )
        end
        y = y + 30
        choice("Aim part   " .. Settings.AimPart, function()
            findOption("AimPart").changeState(
                Settings.AimPart == "Head" and "HumanoidRootPart" or "Head"
            )
        end)
    end
    popup.Size = UDim2.fromOffset(260, y + 6)
    actions.placePopup(popup.Position.X.Offset, popup.Position.Y.Offset)
end

local function inputKey(input)
    if
        input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
    then
        return input.UserInputType
    end
    if input.KeyCode ~= Enum.KeyCode.Unknown then
        return input.KeyCode
    end
    return nil
end

local function handleBinding(input, processed)
    local key = inputKey(input)
    if key == Enum.KeyCode.Escape and currentPopup then
        actions.closePopup()
        return
    end
    if not key or inputService:GetFocusedTextBox() then
        return
    end
    if listening then
        local id = listening
        if
            table.find({
                Enum.KeyCode.F4,
                Enum.KeyCode.F5,
                Enum.KeyCode.F6,
                Enum.KeyCode.Insert,
                Enum.KeyCode.Home,
                Enum.KeyCode.RightShift,
            }, key)
        then
            library:notify("Menu key is reserved")
            actions.openPopup(id)
            return
        end
        for otherId, entry in pairs(bindings) do
            if otherId ~= id and entry.key == key then
                library:notify("Already bound to " .. entry.title)
                actions.openPopup(id)
                return
            end
        end
        bindings[id].key = key
        bindings[id].draw()
        actions.openPopup(id)
        return
    end
    if processed or currentPopup or key == Settings.MenuKey then
        return
    end
    if key == Enum.KeyCode.RightShift and Settings.LockMode == "Mouse aim" then
        local entry = bindings.Enabled
        local option = findOption("Enabled")
        if option then
            option.changeState(not entry.armed)
        end
        return
    end
    if
        menu.Enabled
        and (key == Enum.UserInputType.MouseButton2 or key == Enum.UserInputType.MouseButton3)
    then
        local origin, size = menuFrame.AbsolutePosition, menuFrame.AbsoluteSize
        if
            mouse.X >= origin.X
            and mouse.X <= origin.X + size.X
            and mouse.Y >= origin.Y
            and mouse.Y <= origin.Y + size.Y
        then
            return
        end
    end
    for _, entry in pairs(bindings) do
        if entry.key == key then
            if entry.mode == "Hold" then
                entry.held = true
            elseif entry.mode == "Toggle" then
                entry.armed = not entry.armed
            end
            applyBinding(entry)
        end
    end
end

local function endBinding(input)
    local key = inputKey(input)
    if not key then
        return
    end
    for _, entry in pairs(bindings) do
        if entry.key == key and entry.held then
            entry.held = false
            applyBinding(entry)
        end
    end
end


local keyNames = {
    [Enum.KeyCode.LeftAlt] = "LALT",
    [Enum.KeyCode.RightAlt] = "RALT",
    [Enum.KeyCode.LeftControl] = "LCTRL",
    [Enum.KeyCode.RightControl] = "RCTRL",
    [Enum.KeyCode.LeftShift] = "LSHIFT",
    [Enum.KeyCode.RightShift] = "RSHIFT",
    [Enum.KeyCode.Underscore] = "_",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Question] = "?",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}

-- Tabs
function library:addTab(name)
    local newTab = pageTemplate:Clone()
    local newButton = buttonTemplate:Clone()

    table.insert(library.tabs, newTab)
    newTab.Parent = tabholder
    newTab.Visible = false

    table.insert(library.tabbuttons, newButton)
    newButton.Parent = tabviewer
    newButton.Modal = true
    newButton.Visible = true
    newButton.LayoutOrder = #library.tabbuttons
    newButton.Index.Text = string.format("%02d", newButton.LayoutOrder)
    newButton.Caption.Text = name
    local function paint()
        local active = newButton.element.Visible
        newButton.BackgroundTransparency = active and 0 or 1
        newButton.Caption.TextColor3 = active and Color3.new(1,1,1) or Color3.fromRGB(170,173,191)
        newButton.Index.TextColor3 = active and library.libColor or Color3.fromRGB(132,136,156)
    end
    newButton.element.BackgroundColor3 = library.libColor
    newButton.element:GetPropertyChangedSignal("Visible"):Connect(paint)
    newButton.MouseEnter:Connect(function()
        if not newButton.element.Visible then newButton.BackgroundTransparency = 0.48 end
    end)
    newButton.MouseLeave:Connect(paint)
    paint()
    newButton.MouseButton1Click:Connect(function()
        for _, v in next, library.tabs do
            v.Visible = v == newTab
        end
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
        for _, v in next, library.tabbuttons do
            local state = v == newButton
            v.element.Visible = state
            v.Index.TextColor3 = state and library.libColor or Color3.fromRGB(132,136,156)
        end
    end)

    local tab = {}
    local groupCount = 0
    local jigCount = 0
    local topStuff = 2000

    function tab:createGroup(pos, groupname)
        local groupbox = Instance.new("Frame")
        local grouper = Instance.new("Frame")
        local UIListLayout = Instance.new("UIListLayout")
        local element = Instance.new("Frame")
        local title = Instance.new("TextLabel")
        local backframe = Instance.new("Frame")

        groupCount = groupCount - 1

        groupbox.Parent = newTab[pos]
        groupbox.BackgroundColor3 = Color3.fromRGB(24, 25, 33)
        groupbox.BorderColor3 = Color3.fromRGB(49, 51, 63)
        groupbox.BorderSizePixel = 1
        groupbox.Size = UDim2.fromOffset(246, 36)
        groupbox.ZIndex = 100 + groupCount
        groupbox.LayoutOrder = -groupCount

        grouper.Parent = groupbox
        grouper.BackgroundTransparency = 1
        grouper.Position = UDim2.fromOffset(6, 30)
        grouper.Size = UDim2.new(1, -12, 1, -36)
        grouper.ZIndex = 2
        UIListLayout.Parent = grouper
        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

        backframe.Parent = groupbox
        backframe.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
        backframe.BorderSizePixel = 0
        backframe.Size = UDim2.new(1, 0, 0, 28)
        element.Name = "element"
        element.Parent = backframe
        element.BackgroundColor3 = library.libColor
        element.BorderSizePixel = 0
        element.Position = UDim2.fromOffset(0, 7)
        element.Size = UDim2.fromOffset(3, 14)
        title.Parent = backframe
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(13, 0)
        title.Size = UDim2.new(1, -20, 1, 0)
        title.Font = Enum.Font.BuilderSansBold
        title.Text = groupname or ""
        round(groupbox, 12)
        backframe.BackgroundTransparency = 1
        round(element, 2)
        title.TextColor3 = Color3.fromRGB(238, 238, 246)
        title.TextSize = 16
        title.TextXAlignment = Enum.TextXAlignment.Left

        local group = {}

        function group:addToggle(args)
            if not args.flag and args.text then
                args.flag = args.text
            end
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on recent toggle")
                return nil
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            local toggleframe = Instance.new("Frame")
            local tobble = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            jigCount = jigCount - 1
            library.multiZindex = library.multiZindex - 1

            toggleframe.Name = "toggleframe"
            toggleframe.Parent = grouper
            toggleframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            toggleframe.BackgroundTransparency = 1
            toggleframe.BorderSizePixel = 0
            toggleframe.Size = UDim2.new(1, 0, 0, 24)
            toggleframe.ZIndex = library.multiZindex

            tobble.Name = "tobble"
            tobble.Parent = toggleframe
            tobble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            tobble.BorderColor3 = Color3.fromRGB(0, 0, 0)
            tobble.BorderSizePixel = 1
            tobble.Position = UDim2.new(0.0299999993, 0, 0.272000015, 0)
            tobble.Size = UDim2.new(0, 10, 0, 10)

            mid.Name = "mid"
            mid.Parent = tobble
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(66, 69, 84)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(0, 10, 0, 10)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(0, 10, 0, 10)

            text.Name = "text"
            text.Parent = toggleframe
            text.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0, 26, 0, 0)
            text.Size = UDim2.new(1, -76, 1, 0)
            text.TextTruncate = Enum.TextTruncate.AtEnd
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(155, 155, 155)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = toggleframe
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            tobble.Position = UDim2.fromOffset(4,5)
            tobble.Size = UDim2.fromOffset(26,14)
            tobble.BackgroundTransparency = 1
            mid.BackgroundTransparency = 1
            mid.Size = UDim2.fromScale(1,1)
            front.Size = UDim2.fromScale(1,1)
            round(tobble,7)
            round(mid,7)
            round(front,7)
            local thumb = make("Frame", front, "Thumb", 2,2,10,10)
            round(thumb,5)
            text.Position = UDim2.fromOffset(37,0)
            text.Size = UDim2.new(1,-89,1,0)
            if args.disabled then
                button.Visible = false
                text.TextColor3 = library.disabledcolor
                text.Text = args.text
                return nil
            end

            local id = args.flag
            local entry = {
                title = args.text or id,
                key = defaultKeys[id],
                mode = id == "Enabled" and "Hold" or "Toggle",
                armed = flags[id] == true,
                held = false,
            }
            bindings[id] = entry
            local badge = make("TextLabel", toggleframe, "Binding", 182, 2, 46, 20)
            badge.BackgroundTransparency = 1
            badge.TextXAlignment = Enum.TextXAlignment.Right
            badge.TextSize = 11
            badge.TextTruncate = Enum.TextTruncate.AtEnd
            badge.ZIndex = 2

            function entry.draw()
                local selected = entry.armed or entry.mode == "Always"
                thumb.Position = UDim2.fromOffset(selected and 14 or 2, 2)
                thumb.BackgroundColor3 = selected and Color3.new(1,1,1) or Color3.fromRGB(167,171,190)
                front.Name = selected and "accent" or "back"
                front.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(40, 42, 54)
                text.TextColor3 = selected and Color3.fromRGB(244, 244, 244)
                    or Color3.fromRGB(192, 195, 211)
                badge.TextColor3 = flags[id] and library.libColor or Color3.fromRGB(160, 160, 170)
                badge.Text = entry.mode == "Always" and "Always"
                    or (entry.key and keyName(entry.key) or "···")
                if keyLabels[id] then
                    keyLabels[id].Text = entry.title .. "  " .. badge.Text
                end
            end

            function entry.apply(value)
                library.flags[id] = value
                if args.callback then
                    args.callback(value)
                end
            end

            local function setToggle(value)
                if entry.mode == "Always" and not value then
                    entry.mode = "Toggle"
                end
                entry.armed = value == true
                applyBinding(entry)
            end
            button.MouseButton1Click:Connect(function()
                setToggle(not entry.armed)
            end)
            button.MouseButton2Click:Connect(function()
                actions.openPopup(id)
            end)
            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)
            library.options[id] = {
                type = "toggle",
                changeState = setToggle,
                skipflag = args.skipflag,
                oldargs = args,
            }
            applyBinding(entry)
            local toggle = {}

            function toggle:addKeybind(controlArgs)
                if not controlArgs.flag then
                    warn(
                        "⚠️ incorrect arguments ⚠️ - missing controlArgs on toggle:keybind"
                    )
                    return
                end

                local waitingForKey = false

                local keybind = Instance.new("Frame")
                local keyButton = Instance.new("TextButton")

                keybind.Parent = toggleframe
                keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                keybind.BackgroundTransparency = 1
                keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
                keybind.BorderSizePixel = 0
                keybind.Position = UDim2.new(0.720000029, 4, 0.272000015, 0)
                keybind.Size = UDim2.new(0, 51, 0, 10)

                keyButton.Parent = keybind
                keyButton.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
                keyButton.BackgroundTransparency = 1
                keyButton.BorderSizePixel = 0
                keyButton.Position = UDim2.new(-0.270902753, 0, 0, 0)
                keyButton.Size = UDim2.new(1.27090275, 0, 1, 0)
                keyButton.Font = Enum.Font.BuilderSansBold
                keyButton.Text = ""
                keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                keyButton.TextSize = 14
                keyButton.TextStrokeTransparency = 1
                keyButton.TextXAlignment = Enum.TextXAlignment.Right

                local function updateValue(val)
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = val
                    keyButton.Text = keyNames[val] or val.Name
                end
                connect(inputService.InputBegan, function(input)
                    local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                        or input.KeyCode
                    if waitingForKey then
                        if not table.find(library.blacklisted, key) then
                            waitingForKey = false
                            library.flags[controlArgs.flag] = key
                            keyButton.Text = keyNames[key] or key.Name
                            keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                        end
                    end
                    if
                        not waitingForKey
                        and key == library.flags[controlArgs.flag]
                        and controlArgs.callback
                    then
                        controlArgs.callback()
                    end
                end)

                keyButton.MouseButton1Click:Connect(function()
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                    keyButton.Text = "--"
                    keyButton.TextColor3 = library.libColor
                    waitingForKey = true
                end)

                library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                library.options[controlArgs.flag] = {
                    type = "keybind",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.key or Enum.KeyCode.Unknown)
            end

            function toggle:addColorpicker(controlArgs)
                if not controlArgs.flag and controlArgs.text then
                    controlArgs.flag = controlArgs.text
                end
                if not controlArgs.flag then
                    warn("⚠️ incorrect arguments ⚠️")
                    return
                end

                local colorpicker = Instance.new("Frame")
                local pickerMid = Instance.new("Frame")
                local pickerFront = Instance.new("Frame")
                local button2 = Instance.new("TextButton")
                local colorFrame = Instance.new("Frame")
                local colorFrame_2 = Instance.new("Frame")
                local hueframe = Instance.new("Frame")
                local main = Instance.new("Frame")
                local hue = Instance.new("ImageLabel")
                local pickerframe = Instance.new("Frame")
                local main_2 = Instance.new("Frame")
                local picker = Instance.new("ImageLabel")
                local clr = Instance.new("Frame")
                local copy = Instance.new("TextButton")

                library.multiZindex = library.multiZindex - 1
                jigCount = jigCount - 1
                topStuff = topStuff - 1 --controlArgs.second

                colorpicker.Parent = toggleframe
                if controlArgs.inline then
                    -- Keep the key badge and toggle hit area clear of the colour swatch.
                    badge.Position = UDim2.new(1, -89, 0, 2)
                    button.Size = UDim2.new(1, -38, 1, 0)
                    colorpicker.ZIndex = 3
                    colorFrame.ZIndex = 4
                end
                colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorpicker.BorderSizePixel = 3
                colorpicker.Position = controlArgs.second
                        and UDim2.new(0.720000029, 4, 0.272000015, 0)
                    or UDim2.new(0.860000014, 4, 0.272000015, 0)
                if controlArgs.inline then
                    colorpicker.Position = UDim2.new(1, -33, 0, 7)
                end
                colorpicker.Size = UDim2.new(0, 20, 0, 10)

                pickerMid.Name = "mid"
                pickerMid.Parent = colorpicker
                pickerMid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
                pickerMid.BorderColor3 = Color3.fromRGB(66, 69, 84)
                pickerMid.BorderSizePixel = 2
                pickerMid.Size = UDim2.new(1, 0, 1, 0)

                pickerFront.Name = "front"
                pickerFront.Parent = pickerMid
                pickerFront.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
                pickerFront.BorderColor3 = Color3.fromRGB(0, 0, 0)
                pickerFront.Size = UDim2.new(1, 0, 1, 0)

                button2.Name = "button2"
                button2.Parent = pickerFront
                button2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                button2.BackgroundTransparency = 1
                button2.Size = UDim2.new(1, 0, 1, 0)
                button2.Text = ""
                button2.Font = Enum.Font.SourceSans
                button2.TextColor3 = Color3.fromRGB(0, 0, 0)
                button2.TextSize = 14

                colorFrame.Name = "colorFrame"
                colorFrame.Parent = toggleframe
                colorFrame.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
                colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorFrame.BorderSizePixel = 2
                colorFrame.Position = UDim2.new(0.101092957, 0, 0.75, 0)
                if controlArgs.inline then colorFrame.Position = UDim2.fromOffset(20, 21) end
                colorFrame.Size = UDim2.new(0, 137, 0, 128)

                colorFrame_2.Name = "colorFrame"
                colorFrame_2.Parent = colorFrame
                colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                colorFrame_2.BorderColor3 = Color3.fromRGB(66, 69, 84)
                colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

                hueframe.Name = "hueframe"
                hueframe.Parent = colorFrame_2
                hueframe.Parent = colorFrame_2
                hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                hueframe.BorderColor3 = Color3.fromRGB(66, 69, 84)
                hueframe.BorderSizePixel = 2
                hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
                hueframe.Size = UDim2.new(0, 100, 0, 100)

                main.Name = "main"
                main.Parent = hueframe
                main.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
                main.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main.Size = UDim2.new(0, 100, 0, 100)
                main.ZIndex = 6

                picker.Name = "picker"
                picker.Parent = main
                picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
                picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                picker.BorderSizePixel = 0
                picker.Size = UDim2.new(0, 100, 0, 100)
                picker.ZIndex = 104
                picker.Image = "rbxassetid://2615689005"

                pickerframe.Name = "pickerframe"
                pickerframe.Parent = colorFrame
                pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                pickerframe.BorderColor3 = Color3.fromRGB(66, 69, 84)
                pickerframe.BorderSizePixel = 2
                pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
                pickerframe.Size = UDim2.new(0, 20, 0, 100)

                main_2.Name = "main"
                main_2.Parent = pickerframe
                main_2.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
                main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main_2.Size = UDim2.new(0, 20, 0, 100)
                main_2.ZIndex = 6

                hue.Name = "hue"
                hue.Parent = main_2
                hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
                hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                hue.BorderSizePixel = 0
                hue.Size = UDim2.new(0, 20, 0, 100)
                hue.ZIndex = 104
                hue.Image = "rbxassetid://2615692420"

                clr.Name = "clr"
                clr.Parent = colorFrame
                clr.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
                clr.BackgroundTransparency = 1
                clr.BorderColor3 = Color3.fromRGB(66, 69, 84)
                clr.BorderSizePixel = 2
                clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
                clr.Size = UDim2.new(0, 129, 0, 14)
                clr.ZIndex = 5

                copy.Name = "copy"
                copy.Parent = clr
                copy.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
                copy.BackgroundTransparency = 1
                copy.BorderSizePixel = 0
                copy.Size = UDim2.new(0, 129, 0, 14)
                copy.ZIndex = 5
                copy.Font = Enum.Font.SourceSans
                copy.Text = controlArgs.text or controlArgs.flag
                copy.TextColor3 = Color3.fromRGB(100, 100, 100)
                copy.TextSize = 14
                copy.TextStrokeTransparency = 1

                copy.MouseButton1Click:Connect(
                    function() -- "  "..controlArgs.text or "  "..controlArgs.flag
                        actions.dismissColour()
                    end
                )

                button2.MouseButton1Click:Connect(function()
                    actions.toggleColour(colorFrame, button2)
                    pickerMid.BorderColor3 = Color3.fromRGB(66, 69, 84)
                end)

                button2.MouseEnter:Connect(function()
                    pickerMid.BorderColor3 = library.libColor
                end)
                button2.MouseLeave:Connect(function()
                    pickerMid.BorderColor3 = Color3.fromRGB(66, 69, 84)
                end)

                local function updateValue(value, fakevalue)
                    if typeof(value) == "table" then
                        value = fakevalue
                    end
                    library.flags[controlArgs.flag] = value
                    pickerFront.BackgroundColor3 = value
                    if controlArgs.callback then
                        controlArgs.callback(value)
                    end
                end

                actions.bindColour(colorFrame, hue, picker, controlArgs.flag, updateValue)
                table.insert(library.toInvis, colorFrame)
                library.flags[controlArgs.flag] = Color3.new(1, 1, 1)
                library.options[controlArgs.flag] = {
                    type = "colorpicker",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.color or Color3.new(1, 1, 1))
            end
            return toggle
        end

        -- Buttons
        function group:addButton(args)
            if not args.callback or not args.text then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 28)

            local buttonframe = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local gradient = Instance.new("UIGradient")

            buttonframe.Name = "buttonframe"
            buttonframe.Parent = grouper
            buttonframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            buttonframe.BackgroundTransparency = 1
            buttonframe.BorderSizePixel = 0
            buttonframe.Size = UDim2.new(1, 0, 0, 28)

            bg.Name = "bg"
            bg.Parent = buttonframe
            bg.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 4)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            main.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = args.text or args.flag
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
            button.TextSize = 14
            button.TextStrokeTransparency = 1

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            round(bg,8)
            round(main,8)
            round(button,8)
            bg.Position = UDim2.fromOffset(5,2)
            bg.Size = UDim2.new(1,-10,0,24)
            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    args.callback()
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)
            return button
        end

        -- A single preset-aware button for cyclic choices.
        function group:addChoice(title, flag, values, callback)
            local control

            local function set(value)
                local index = table.find(values, value) or 1
                local choice = values[index]
                flags[flag] = choice
                local display = type(choice) == "string" and choice or choice.Name
                control.Text = title .. "  •  " .. display
                if callback then
                    callback(choice)
                end
            end
            control = group:addButton({
                text = title,
                callback = function()
                    local i = table.find(values, flags[flag]) or 0
                    set(values[i % #values + 1])
                end,
            })
            library.options[flag] = { type = "choice", values = values, changeState = set }
            set(flags[flag])
        end

        -- Sliders
        function group:addSlider(args, sub)
            sub = sub or ""
            args.min = args.min or 0
            if not args.flag or not args.max then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 36)

            local slider = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local fill = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local valuetext = Instance.new("TextBox")
            local UIGradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            slider.Name = "slider"
            slider.Parent = grouper
            slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            slider.BackgroundTransparency = 1
            slider.BorderSizePixel = 0
            slider.Size = UDim2.new(1, 0, 0, 36)

            bg.Name = "bg"
            bg.Parent = slider
            bg.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 21)
            bg.Size = UDim2.new(1, -12, 0, 6)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            main.BorderColor3 = Color3.fromRGB(50, 50, 50)
            main.Size = UDim2.new(1, 0, 1, 0)

            fill.Name = "fill"
            fill.Parent = main
            fill.BackgroundColor3 = library.libColor
            fill.BackgroundTransparency = 0.2
            fill.BorderColor3 = Color3.fromRGB(66, 69, 84)
            fill.BorderSizePixel = 0
            fill.Size = UDim2.new(0.617238641, 13, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.fromScale(1, 1)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            round(bg,4)
            round(main,4)
            round(fill,4)
            local knob = make("Frame",fill,"Thumb",0,0,11,11)
            knob.AnchorPoint = Vector2.new(0.5,0.5)
            knob.Position = UDim2.fromScale(1,0.5)
            knob.BackgroundColor3 = Color3.fromRGB(239,240,251)
            round(knob,6)
            valuetext.Parent = slider
            valuetext.Size = UDim2.fromOffset(72, 15)
            valuetext.TextXAlignment = Enum.TextXAlignment.Right
            valuetext.ClearTextOnFocus = false
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(1, -78, 0, 0)
            valuetext.Font = Enum.Font.BuilderSansBold
            valuetext.Text = "0.9172/10"
            valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1

            UIGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 240, 248)),
            })
            UIGradient.Rotation = 90
            UIGradient.Parent = main

            text.Name = "text"
            text.Parent = slider
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            local entered = false
            local scrolling = false

            local function updateValue(value)
                if library.colorpicking then
                    return
                end

                local step = args.step or 1
                value = math.clamp(math.floor(value / step + 0.5) * step, args.min, args.max)
                local fraction = (value - args.min) / (args.max - args.min)
                if fraction > 0 then
                    fill:TweenSize(
                        UDim2.new(fraction, 0, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                else
                    fill:TweenSize(
                        UDim2.new(0, 1, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                end
                valuetext.Text = value .. sub
                library.flags[args.flag] = value
                if args.callback then
                    args.callback(value)
                end
            end
            valuetext.Focused:Connect(function()
                valuetext.Text = tostring(flags[args.flag])
            end)
            valuetext.FocusLost:Connect(function()
                local value = tonumber(valuetext.Text)
                if not value or value ~= value then
                    value = flags[args.flag]
                end
                updateValue(value)
            end)

            local function updateScroll()
                if scrolling or library.scrolling or not newTab.Visible or library.colorpicking then
                    return
                end
                while
                    inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    and menu.Enabled
                do
                    runService.RenderStepped:Wait()
                    library.scrolling = true
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                    scrolling = true
                    local value = args.min
                        + ((mouse.X - button.AbsolutePosition.X) / button.AbsoluteSize.X)
                            * (args.max - args.min)
                    if value < 0 then
                        value = 0
                    end
                    if value > args.max then
                        value = args.max
                    end
                    if value < args.min then
                        value = args.min
                    end
                    updateValue(value)
                end
                if scrolling and not entered then
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
                if not menu.Enabled then
                    entered = false
                end
                scrolling = false
                library.scrolling = false
            end
            button.MouseEnter:Connect(function()
                if library.colorpicking then
                    return
                end
                if scrolling or entered then
                    return
                end
                entered = true
                main.BorderColor3 = library.libColor
            end)
            button.MouseButton1Down:Connect(updateScroll)
            button.MouseLeave:Connect(function()
                entered = false
                main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)

            library.options[args.flag] = {
                type = "slider",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }
            updateValue(args.value or 0)
        end

        -- Text inputs
        function group:addTextbox(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            local textbox = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local box = Instance.new("TextBox")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            box:GetPropertyChangedSignal("Text"):Connect(function(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = box.Text

                if args.callback then
                    args.callback()
                end
            end)
            textbox.Name = "textbox"
            textbox.Parent = grouper
            textbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            textbox.BackgroundTransparency = 1
            textbox.BorderSizePixel = 0
            textbox.Size = UDim2.new(1, 0, 0, 42)
            textbox.ZIndex = 10

            bg.Name = "bg"
            bg.Parent = textbox
            bg.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            box.Name = "box"
            box.Parent = main
            box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            box.BackgroundTransparency = 1
            box.Selectable = false
            box.Size = UDim2.new(1, 0, 1, 0)
            box.Font = Enum.Font.BuilderSansBold
            box.Text = args.value or ""
            box.TextColor3 = Color3.fromRGB(255, 255, 255)
            box.TextSize = 14
            box.TextStrokeTransparency = 1
            box.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = textbox
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            library.flags[args.flag] = args.value or ""
            library.options[args.flag] = {
                type = "textbox",
                changeState = function(value)
                    library.flags[args.flag] = value
                    box.Text = value
                end,
                skipflag = args.skipflag,
                oldargs = args,
            }
        end

        -- Dividers
        function group:addDivider(args)
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 10)

            local div = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")

            div.Name = "div"
            div.Parent = grouper
            div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            div.BackgroundTransparency = 1
            div.BorderSizePixel = 0
            div.Position = UDim2.new(0, 0, 0.743662, 0)
            div.Size = UDim2.new(0, 202, 0, 10)

            bg.Name = "bg"
            bg.Parent = div
            bg.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.new(0.0240000002, 0, 0, 4)
            bg.Size = UDim2.new(0, 191, 0, 1)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            main.Size = UDim2.new(0, 191, 0, 1)
        end

        -- Dropdown lists
        function group:addList(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            library.multiZindex = library.multiZindex - 1

            local list = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local button = Instance.new("TextButton")
            local dumbtriangle = Instance.new("ImageLabel")
            local valuetext = Instance.new("TextLabel")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            local frame = Instance.new("Frame")
            local holder = Instance.new("Frame")
            local UIListLayout = Instance.new("UIListLayout")

            list.Name = "list"
            list.Parent = grouper
            list.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list.BackgroundTransparency = 1
            list.BorderSizePixel = 0
            list.Size = UDim2.new(1, 0, 0, 42)
            list.ZIndex = library.multiZindex

            bg.Name = "bg"
            bg.Parent = list
            bg.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.new(0, 191, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            dumbtriangle.Name = "dumbtriangle"
            dumbtriangle.Parent = main
            dumbtriangle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BackgroundTransparency = 1
            dumbtriangle.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BorderSizePixel = 0
            dumbtriangle.Position = UDim2.new(1, -11, 0.5, -3)
            dumbtriangle.Size = UDim2.new(0, 7, 0, 6)
            dumbtriangle.ZIndex = 3
            dumbtriangle.Image = "rbxassetid://8532000591"

            valuetext.Name = "valuetext"
            valuetext.Parent = main
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(0.00200000009, 2, 0, 7)
            valuetext.ZIndex = 2
            valuetext.Font = Enum.Font.BuilderSansBold
            valuetext.Text = ""
            valuetext.TextColor3 = Color3.fromRGB(244, 244, 244)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1
            valuetext.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = list
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            frame.Name = "frame"
            frame.Parent = list
            frame.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.605000019, 15)
            frame.Size = UDim2.new(0, 203, 0, 0)
            frame.Visible = false
            frame.ZIndex = library.multiZindex

            holder.Name = "holder"
            holder.Parent = frame
            holder.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            holder.BorderColor3 = Color3.fromRGB(66, 69, 84)
            holder.Size = UDim2.new(1, 0, 1, 0)

            UIListLayout.Parent = holder
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

            local function updateValue(value)
                if value == nil then
                    valuetext.Text = "nil"
                    return
                end
                if args.multiselect then
                    if type(value) == "string" then
                        if not table.find(library.options[args.flag].values, value) then
                            return
                        end
                        if table.find(library.flags[args.flag], value) then
                            for i, v in pairs(library.flags[args.flag]) do
                                if v == value then
                                    table.remove(library.flags[args.flag], i)
                                end
                            end
                        else
                            table.insert(library.flags[args.flag], value)
                        end
                    else
                        library.flags[args.flag] = value
                    end

                    local buttonText = ""
                    for i, v in pairs(library.flags[args.flag]) do
                        local jig = i ~= #library.flags[args.flag] and "," or ""
                        buttonText = buttonText .. v .. jig
                    end
                    if buttonText == "" then
                        buttonText = "..."
                    end
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            for _, choice in next, library.flags[args.flag] do
                                if v.Name == choice then
                                    v.off.TextColor3 = Color3.new(1, 1, 1)
                                end
                            end
                        end
                    end
                    valuetext.Text = buttonText
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                else
                    if not table.find(library.options[args.flag].values, value) then
                        value = library.options[args.flag].values[1]
                    end
                    library.flags[args.flag] = value
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            if v.Name == library.flags[args.flag] then
                                v.off.TextColor3 = Color3.new(1, 1, 1)
                            end
                        end
                    end
                    frame.Visible = false
                    if library.flags[args.flag] then
                        valuetext.Text = library.flags[args.flag]
                        if args.callback then
                            args.callback(library.flags[args.flag])
                        end
                    end
                end
            end

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                    frame.Size = UDim2.new(0, 203, 0, 0)
                end
                for _, v in pairs(tbl) do
                    frame.Size = frame.Size + UDim2.new(0, 0, 0, 20)

                    local option = Instance.new("Frame")
                    local button_2 = Instance.new("TextButton")
                    local text_2 = Instance.new("TextLabel")

                    option.Name = v
                    option.Parent = holder
                    option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    option.BackgroundTransparency = 1
                    option.Size = UDim2.new(1, 0, 0, 20)

                    button_2.Name = "button"
                    button_2.Parent = option
                    button_2.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
                    button_2.BackgroundTransparency = 0.85
                    button_2.BorderSizePixel = 0
                    button_2.Size = UDim2.new(1, 0, 1, 0)
                    button_2.Font = Enum.Font.SourceSans
                    button_2.Text = ""
                    button_2.TextColor3 = Color3.fromRGB(0, 0, 0)
                    button_2.TextSize = 14

                    text_2.Name = "off"
                    text_2.Parent = option
                    text_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text_2.BackgroundTransparency = 1
                    text_2.Position = UDim2.new(0, 4, 0, 0)
                    text_2.Size = UDim2.new(0, 0, 1, 0)
                    text_2.Font = Enum.Font.BuilderSansBold
                    text_2.Text = v
                    text_2.TextColor3 = args.multiselect and Color3.new(0.65, 0.65, 0.65)
                        or Color3.new(1, 1, 1)
                    text_2.TextSize = 14
                    text_2.TextStrokeTransparency = 1
                    text_2.TextXAlignment = Enum.TextXAlignment.Left

                    button_2.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    frame.Visible = not frame.Visible
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)

            table.insert(library.toInvis, frame)
            library.flags[args.flag] = args.multiselect and {} or ""
            library.options[args.flag] = {
                type = "list",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Preset list
        function group:addConfigbox(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 138)
            library.multiZindex = library.multiZindex - 1

            local list2 = Instance.new("Frame")
            local frame = Instance.new("Frame")
            local main = Instance.new("Frame")
            local holder = Instance.new("ScrollingFrame")
            local UIListLayout = Instance.new("UIListLayout")
            local dwn = Instance.new("ImageLabel")
            local up = Instance.new("ImageLabel")

            list2.Name = "list2"
            list2.Parent = grouper
            list2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list2.BackgroundTransparency = 1
            list2.BorderSizePixel = 0
            list2.Position = UDim2.new(0, 0, 0.108108111, 0)
            list2.Size = UDim2.new(1, 0, 0, 138)

            frame.Name = "frame"
            frame.Parent = list2
            frame.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.0439999998, 0)
            frame.Size = UDim2.new(1, -12, 0, 128)

            main.Name = "main"
            main.Parent = frame
            main.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
            main.BorderColor3 = Color3.fromRGB(66, 69, 84)
            main.Size = UDim2.new(1, 0, 1, 0)

            holder.Name = "holder"
            holder.Parent = main
            holder.Active = true
            holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Position = UDim2.new(0, 0, 0.00571428565, 0)
            holder.Size = UDim2.new(1, 0, 1, 0)
            holder.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.CanvasSize = UDim2.new(0, 0, 0, 0)
            holder.ScrollBarThickness = 0
            holder.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
            holder.ScrollingEnabled = true
            holder.ScrollBarImageTransparency = 0

            UIListLayout.Parent = holder

            dwn.Name = "dwn"
            dwn.Parent = frame
            dwn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BackgroundTransparency = 1
            dwn.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BorderSizePixel = 0
            dwn.Position = UDim2.new(0.930000007, 4, 1, -9)
            dwn.Size = UDim2.new(0, 7, 0, 6)
            dwn.ZIndex = 3
            dwn.Image = "rbxassetid://8548723563"
            dwn.Visible = false

            up.Name = "up"
            up.Parent = frame
            up.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            up.BackgroundTransparency = 1
            up.BorderColor3 = Color3.fromRGB(0, 0, 0)
            up.BorderSizePixel = 0
            up.Position = UDim2.new(0, 3, 0, 3)
            up.Size = UDim2.new(0, 7, 0, 6)
            up.ZIndex = 3
            up.Image = "rbxassetid://8548757311"
            up.Visible = false

            local function updateValue(value)
                if value == nil then
                    return
                end
                if not table.find(library.options[args.flag].values, value) then
                    value = library.options[args.flag].values[1]
                end
                library.flags[args.flag] = value

                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        if v.text.Text == library.flags[args.flag] then
                            v.text.TextColor3 = library.libColor
                        else
                            v.text.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                    end
                end
                if library.flags[args.flag] then
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                end
                holder.Visible = true
            end
            holder:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                up.Visible = (holder.CanvasPosition.Y > 1)
                dwn.Visible = (
                    holder.CanvasPosition.Y + 1
                    < (holder.AbsoluteCanvasSize.Y - holder.AbsoluteSize.Y)
                )
            end)

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                end
                for _, v in pairs(tbl) do
                    local item = Instance.new("Frame")
                    local button = Instance.new("TextButton")
                    local text = Instance.new("TextLabel")

                    item.Name = v
                    item.Parent = holder
                    item.Active = true
                    item.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    item.BackgroundTransparency = 1
                    item.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    item.BorderSizePixel = 0
                    item.Size = UDim2.new(1, 0, 0, 18)

                    button.Parent = item
                    button.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
                    button.BackgroundTransparency = 1
                    button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    button.BorderSizePixel = 0
                    button.Size = UDim2.new(1, 0, 1, 0)
                    button.Text = ""
                    button.TextTransparency = 1

                    text.Name = "text"
                    text.Parent = item
                    text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text.BackgroundTransparency = 1
                    text.Size = UDim2.new(1, 0, 0, 18)
                    text.Font = Enum.Font.BuilderSansBold
                    text.Text = v
                    text.TextColor3 = Color3.fromRGB(255, 255, 255)
                    text.TextSize = 14
                    text.TextStrokeTransparency = 1

                    button.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end

                holder.Visible = true
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            library.flags[args.flag] = ""
            library.options[args.flag] = {
                type = "cfg",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Colour pickers
        function group:addColorpicker(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            library.multiZindex = library.multiZindex - 1
            jigCount = jigCount - 1
            topStuff = topStuff - 1

            local colorpicker = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local colorpicker_2 = Instance.new("Frame")
            local button = Instance.new("TextButton")

            local colorFrame = Instance.new("Frame")
            local colorFrame_2 = Instance.new("Frame")
            local hueframe = Instance.new("Frame")
            local main = Instance.new("Frame")
            local hue = Instance.new("ImageLabel")
            local pickerframe = Instance.new("Frame")
            local main_2 = Instance.new("Frame")
            local picker = Instance.new("ImageLabel")
            local clr = Instance.new("Frame")
            local copy = Instance.new("TextButton")

            colorpicker.Name = "colorpicker"
            colorpicker.Parent = grouper
            colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker.BackgroundTransparency = 1
            colorpicker.BorderSizePixel = 0
            colorpicker.Size = UDim2.new(1, 0, 0, 24)
            colorpicker.ZIndex = topStuff

            text.Name = "text"
            text.Parent = colorpicker
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.fromOffset(7,12)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorpicker_2.Name = "colorpicker"
            colorpicker_2.Parent = colorpicker
            colorpicker_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorpicker_2.BorderSizePixel = 3
            colorpicker_2.Position = UDim2.new(1, -33, 0, 7)
            colorpicker_2.Size = UDim2.new(0, 20, 0, 10)

            mid.Name = "mid"
            mid.Parent = colorpicker_2
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(66, 69, 84)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(1, 0, 1, 0)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Position = UDim2.fromOffset(4,2)
            button.Size = UDim2.new(1,-8,0,16)
            button.AutoButtonColor = false
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.ZIndex = 2
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorFrame.Name = "colorFrame"
            colorFrame.Parent = colorpicker
            colorFrame.ZIndex = 3
            colorFrame.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorFrame.BorderSizePixel = 2
            colorFrame.Position = UDim2.fromOffset(20,21)
            colorFrame.Size = UDim2.new(0, 137, 0, 128)

            colorFrame_2.Name = "colorFrame"
            colorFrame_2.Parent = colorFrame
            colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            colorFrame_2.BorderColor3 = Color3.fromRGB(66, 69, 84)
            colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

            hueframe.Name = "hueframe"
            hueframe.Parent = colorFrame_2
            hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            hueframe.BorderColor3 = Color3.fromRGB(66, 69, 84)
            hueframe.BorderSizePixel = 2
            hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
            hueframe.Size = UDim2.new(0, 100, 0, 100)

            main.Name = "main"
            main.Parent = hueframe
            main.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
            main.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main.Size = UDim2.new(0, 100, 0, 100)
            main.ZIndex = 6

            picker.Name = "picker"
            picker.Parent = main
            picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
            picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
            picker.BorderSizePixel = 0
            picker.Size = UDim2.new(0, 100, 0, 100)
            picker.ZIndex = 104
            picker.Image = "rbxassetid://2615689005"

            pickerframe.Name = "pickerframe"
            pickerframe.Parent = colorFrame
            pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            pickerframe.BorderColor3 = Color3.fromRGB(66, 69, 84)
            pickerframe.BorderSizePixel = 2
            pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
            pickerframe.Size = UDim2.new(0, 20, 0, 100)

            main_2.Name = "main"
            main_2.Parent = pickerframe
            main_2.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
            main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main_2.Size = UDim2.new(0, 20, 0, 100)
            main_2.ZIndex = 6

            hue.Name = "hue"
            hue.Parent = main_2
            hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
            hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
            hue.BorderSizePixel = 0
            hue.Size = UDim2.new(0, 20, 0, 100)
            hue.ZIndex = 104
            hue.Image = "rbxassetid://2615692420"

            clr.Name = "clr"
            clr.Parent = colorFrame
            clr.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
            clr.BackgroundTransparency = 1
            clr.BorderColor3 = Color3.fromRGB(66, 69, 84)
            clr.BorderSizePixel = 2
            clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
            clr.Size = UDim2.new(0, 129, 0, 14)
            clr.ZIndex = 5

            copy.Name = "copy"
            copy.Parent = clr
            copy.BackgroundColor3 = Color3.fromRGB(17, 18, 25)
            copy.BackgroundTransparency = 1
            copy.BorderSizePixel = 0
            copy.Size = UDim2.new(0, 129, 0, 14)
            copy.ZIndex = 5
            copy.Font = Enum.Font.SourceSans
            copy.Text = args.text or args.flag
            copy.TextColor3 = Color3.fromRGB(100, 100, 100)
            copy.TextSize = 14
            copy.TextStrokeTransparency = 1

            copy.MouseButton1Click:Connect(function()
                actions.dismissColour()
            end)

            button.MouseButton1Click:Connect(function()
                actions.toggleColour(colorFrame, button)
                mid.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)

            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(66, 69, 84)
            end)

            local function updateValue(value, fakevalue)
                if typeof(value) == "table" then
                    value = fakevalue
                end
                library.flags[args.flag] = value
                front.BackgroundColor3 = value
                if args.callback then
                    args.callback(value)
                end
            end

            actions.bindColour(colorFrame, hue, picker, args.flag, updateValue)
            table.insert(library.toInvis, colorFrame)
            library.flags[args.flag] = Color3.new(1, 1, 1)
            library.options[args.flag] = {
                type = "colorpicker",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.color or Color3.new(1, 1, 1))
        end

        -- Keybinds
        function group:addKeybind(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on toggle:keybind")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)
            local waitingForKey = false

            local keybind = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            keybind.Parent = grouper
            keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            keybind.BackgroundTransparency = 1
            keybind.BorderSizePixel = 0
            keybind.Size = UDim2.new(1, 0, 0, 20)

            text.Parent = keybind
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 10)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Parent = keybind
            button.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Position = UDim2.new(7.097111e-8, 0, 0, 0)
            button.Size = UDim2.new(0.978837132, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = "--"
            button.TextColor3 = Color3.fromRGB(155, 155, 155)
            button.TextSize = 14
            button.TextStrokeTransparency = 1
            button.TextXAlignment = Enum.TextXAlignment.Right

            local function updateValue(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = val
                button.Text = keyNames[val] or val.Name
            end
            connect(inputService.InputBegan, function(input)
                local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                    or input.KeyCode
                if waitingForKey then
                    if not table.find(library.blacklisted, key) then
                        waitingForKey = false
                        library.flags[args.flag] = key
                        button.Text = keyNames[key] or key.Name
                        button.TextColor3 = Color3.fromRGB(155, 155, 155)
                    end
                end
                if not waitingForKey and key == library.flags[args.flag] and args.callback then
                    args.callback()
                end
            end)

            button.MouseButton1Click:Connect(function()
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = Enum.KeyCode.Unknown
                button.Text = "..."
                button.TextColor3 = Color3.new(0.2, 0.2, 0.2)
                waitingForKey = true
            end)

            library.flags[args.flag] = Enum.KeyCode.Unknown
            library.options[args.flag] = {
                type = "keybind",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.key or Enum.KeyCode.Unknown)
        end
        return group, groupbox
    end
    return tab
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. STARTUP
-- ────────────────────────────────────────────────────────────────────────

buildControls()
actions.updateTitle()
draggable(menuFrame)
refreshPlayers()
do
    local elapsed = 1
    connect(runService.Heartbeat, function(dt)
        if not menu.Enabled or not roster.Parent.Parent.Visible then
            elapsed = 1
            return
        end
        elapsed = elapsed + dt
        if elapsed >= 1 then
            elapsed = 0
            actions.updateNetwork()
        end
    end)
end
connect(players.PlayerAdded, function()
    refreshPlayers()
end)
connect(players.PlayerRemoving, function(person)
    RemoveHighlight(person)
    refreshPlayers(person)
end)

-- A release after dragging never counts as a new outside press.
outside.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if not blocker.Visible or not menu.Enabled or (kind ~= Enum.UserInputType.MouseButton1
        and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch) then return end
    local x,y = mouse.X,mouse.Y
    if kind == Enum.UserInputType.Touch then
        local inset = guiService:GetGuiInset()
        x,y = input.Position.X-inset.X,input.Position.Y-inset.Y
    end
    local p,size = popup.AbsolutePosition,popup.AbsoluteSize
    if x < p.X or y < p.Y or x >= p.X+size.X or y >= p.Y+size.Y then
        actions.closePopup()
    end
end)

connect(inputService.InputBegan, handleBinding)
connect(inputService.InputEnded, endBinding)
connect(inputService.WindowFocusReleased, function()
    windowActive = false
    actions.dismissColour()
    releaseHeld()
end)
connect(inputService.WindowFocused, function()
    windowActive = true
end)
connect(inputService.TextBoxFocused, releaseHeld)

connect(runService.PreSimulation, updatePhysics)

-- Hold B to launch from the ground. Keep horizontal movement intact.
do
    local nextLaunch = 0
    connect(runService.Heartbeat, function()
        if not Settings.SuperJump or Settings.Fly or not windowActive
            or inputService:GetFocusedTextBox() or not inputService:IsKeyDown(Enum.KeyCode.B) then
            return
        end
        local now = os.clock()
        if now < nextLaunch then return end
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or humanoid.Sit or not root or root.Anchored then
            return
        end
        if humanoid.FloorMaterial == Enum.Material.Air
            and humanoid:GetState() ~= Enum.HumanoidStateType.Landed then
            return
        end
        local velocity = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(velocity.X, Settings.SuperJumpPower, velocity.Z)
        nextLaunch = now + Settings.SuperJumpCooldown
    end)
end
connect(inputService.InputEnded, actions.onInputEnded)
connect(runService.RenderStepped, actions.updateSpeed)

actions.updatePreview()

local renderName = "ZERO_" .. game:GetService("HttpService"):GenerateGUID(false)
runService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, function()
    actions.updatePreview()
    renderMarkers()
end)

connect(menu:GetPropertyChangedSignal("Enabled"), function()
    releaseHeld(bindings.Enabled)
end)
connect(runService.Heartbeat, updateHighlights)

-- Menu cursor uses the same inset and pointer coordinates as ZERO's popouts.
do
    local cross = make("Frame", menu, "CustomCursor", 0, 0, 11, 11)
    cross.BackgroundTransparency = 1
    cross.Visible = false
    cross.Active = false
    cross.ZIndex = 11000

    local function bar(name, x, y, width, height, layer)
        local part = make("Frame", cross, name, x, y, width, height)
        part.Active = false
        part.ZIndex = layer
        part.BackgroundColor3 = Color3.new(0, 0, 0)
        return part
    end
    bar("HorizontalOutline", 0, 4, 11, 3, 1)
    bar("VerticalOutline", 4, 0, 3, 11, 1)
    local horizontal = bar("Horizontal", 1, 5, 9, 1, 2)
    local vertical = bar("Vertical", 5, 1, 1, 9, 2)
    local savedIcon, lastColour, lastX, lastY
    local binding = renderName .. "_MenuCursor"

    local function restore()
        if savedIcon ~= nil then
            inputService.MouseIconEnabled = savedIcon
            savedIcon = nil
        end
        cross.Visible = false
    end

    local function refresh()
        if not (Settings.CustomCursor and menu.Enabled and menuFrame.Visible
            and windowActive and inputService.MouseEnabled and menu.Parent) then
            if savedIcon ~= nil then restore() end
            return
        end
        if savedIcon == nil then savedIcon = inputService.MouseIconEnabled end
        if inputService.MouseIconEnabled then inputService.MouseIconEnabled = false end
        local x, y = mouse.X, mouse.Y
        if x ~= lastX or y ~= lastY then
            cross.Position = UDim2.fromOffset(x - 5, y - 5)
            lastX, lastY = x, y
        end
        if Settings.CursorColour ~= lastColour then
            lastColour = Settings.CursorColour
            horizontal.BackgroundColor3 = lastColour
            vertical.BackgroundColor3 = lastColour
        end
        if not cross.Visible then cross.Visible = true end
    end

    connect(inputService.WindowFocusReleased, restore)
    connect(menu:GetPropertyChangedSignal("Enabled"), refresh)
    connect(menuFrame:GetPropertyChangedSignal("Visible"), refresh)
    runService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value, refresh)
    function actions.stopMenuCursor()
        runService:UnbindFromRenderStep(binding)
        restore()
    end
end

-- Cleanup
local closed = false

local function cleanup()
    if closed then
        return
    end
    closed = true
    actions.stopMenuCursor()
    runService:UnbindFromRenderStep(renderName)
    actions.stopPlayerActions()
    stopFlight()
    restoreCollision()
    restoreMovement()
    for _, connection in ipairs(hooks) do
        connection:Disconnect()
    end
    ClearHighlights()
    overlay:Destroy()
    pageTemplate:Destroy()
    buttonTemplate:Destroy()
end

menu.Destroying:Connect(cleanup)
if script and script.Destroying then
    connect(script.Destroying, function()
        cleanup()
        menu:Destroy()
    end)
end


local switching = false
function actions.nextStyle()
    if switching or closed then return end
    switching = true
    task.defer(function()
        if closed then return end
        local snapshot = {
            presets = presets, roles = listRoles, values = {}, modes = {},
            selected = flags[configFlag], filter = Settings.HighlightFilter,
            lock = Settings.LockMode, line = Settings.TargetLineColour,
            walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
        }
        for key, option in pairs(library.options) do
            if not option.skipflag and not bindings[key] and key ~= "menuaccent" and key ~= "domainaccent" then
                snapshot.values[key] = flags[key]
            end
        end
        for id, entry in pairs(bindings) do
            snapshot.modes[id] = {mode = entry.mode, key = entry.key, armed = entry.armed}
        end
        local ok, err = pcall(launch, index % #styles + 1, snapshot, function()
            cleanup()
            menu:Destroy()
        end)
        if not ok then
            switching = false
            warn("ZERO style change failed: " .. tostring(err))
            if not closed then library:notify("Could not switch style") end
        end
    end)
end

if saved then
    Settings.LockMode, Settings.HighlightFilter = saved.lock, saved.filter
    Settings.TargetLineColour = saved.line
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(saved.values) do
        local option = library.options[key]
        if option then option.changeState(value) end
    end
    for id, details in pairs(saved.modes) do
        local entry = bindings[id]
        if entry then
            entry.mode, entry.key, entry.held = details.mode, details.key, false
            library.options[id].changeState(details.armed)
        end
    end
    actions.updateTitle()
    if library:refreshConfigs() and saved.selected and presets[saved.selected] then
        getConfigBox(configFlag).changeState(saved.selected)
    end
    saved = nil
else
    actions.startConfigs()
end

end
function menus.Monolith(styles, index, launch, saved)
-- ZERO | MONOLITH

local MarketplaceService = game:GetService("MarketplaceService")
local cachedGameName
local inputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local mouse = localPlayer:GetMouse()

local Settings = {
    Speed_Enabled = false,
    SpeedMultiplier = 15,
    SpeedToggle = Enum.KeyCode.V,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    SuperJump = true,
    SuperJumpPower = 400,
    SuperJumpCooldown = 0.1,
    IncludeAccessories = true,
    ThroughWalls = true,
    HighlightFilter = "All", -- All, Target, Friendly, Unassigned, None

    -- ZERO / combat
    Enabled = false,
    Smoothing = 0.15, -- fraction of remaining distance per frame
    AimKey = Enum.UserInputType.MouseButton2,
    LockMode = "Mouse aim", -- Mouse aim or Camlock

    -- Target selection
    PrioritiseClosest = false,
    TargetPlayers = true,
    HealthCheck = true,
    VisibleCheck = false,
    StickyAim = true,
    StickyTime = 0.5,
    TeamCheck = false,
    AimPart = "Head",

    ShowESP = false,
    ESPDistanceCheck = false,
    ESPDistance = 400,
    NameESP = false,
    SnapLines = false,
    BoxESP = false,
    TargetLine = false,
    TargetLineColour = nil,
    NameMode = "Display Name",
    TargetColour = Color3.fromRGB(255, 60, 60),
    FriendlyColour = Color3.fromRGB(60, 255, 120),
    NormalColour = Color3.fromRGB(135, 85, 232),
    NameColour = Color3.new(1, 1, 1),


    VisualFOV = 200,
    showFov = false,
    preview = false,


    MenuKey = Enum.KeyCode.F4,
    showKeys = true,
    LogoStyle = "02",
    showGame = false,
    menutitle = "",
    menudomain = "",
    domainaccent = Color3.fromRGB(255, 176, 55),
    menuaccent = Color3.fromRGB(255, 176, 55),
    CustomCursor = false,
    CursorColour = Color3.new(1, 1, 1),
}

local Theme = {
    DefaultTitle = "ZERO",
    DefaultDomain = "",

    DisabledColour = Color3.fromRGB(233, 0, 0),
}

local presets = saved and saved.presets or {}
local configFlag = "selected_config"
local listRoles = saved and saved.roles or {}
local selectedPlayer
local searchBox, roster, countLabel, selectionLabel, avatarPreview, teleportButton, spectateButton
local watching = nil
local avatarUserId
local hooks = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(hooks, connection)
    return connection
end
local library = {
    flags = Settings,
    options = {},
    tabs = {},
    tabbuttons = {},
    toInvis = {},
    scrolling = false,
    colorpicking = false,
    multiZindex = 200,
    libColor = Settings.menuaccent,
    disabledcolor = Theme.DisabledColour,
    blacklisted = {
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.UserInputType.MouseMovement,
    },
}
local flags = library.flags
local actions = {}
local bindings = {}
local defaultKeys = {
    Speed_Enabled = Settings.SpeedToggle,
    Fly = Enum.KeyCode.F,
    Noclip = Enum.KeyCode.N,
    Enabled = Settings.AimKey,
    ShowESP = Enum.KeyCode.H,
}
local currentPopup, listening
local popup, popupTitle, blocker
local keyLabels = {}
local function keyName(key)
    if not key then
        return "Unbound"
    end
    if key == Enum.UserInputType.MouseButton2 then
        return "RMB"
    end
    if key == Enum.UserInputType.MouseButton3 then
        return "MMB"
    end
    return key.Name
end


local playerGui = localPlayer:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("ZERO_RE_UI")
if previous then
    previous:Destroy()
end

local menu = Instance.new("ScreenGui")
menu.Name = "ZERO_RE_UI"
menu.ResetOnSpawn = false
menu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menu.Parent = playerGui

local function make(class, parent, name, x, y, w, h)
    local item = Instance.new(class)
    item.Name = name
    item.Position = UDim2.fromOffset(x, y)
    item.Size = UDim2.fromOffset(w, h)
    item.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
    item.BorderSizePixel = 0
    if item:IsA("TextLabel") or item:IsA("TextButton") then
        item.Text = ""
        item.Font = Enum.Font.BuilderSansBold
        item.TextSize = 14
        item.TextColor3 = Color3.fromRGB(235, 235, 240)
    end
    item.Parent = parent
    return item
end
blocker = make("Frame", menu, "ContextLayer", 0, 0, 0, 0)
blocker.Size = UDim2.fromScale(1, 1)
blocker.ZIndex = 500
blocker.BackgroundTransparency = 1
blocker.Visible = false
local outside = make("TextButton", blocker, "Dismiss", 0, 0, 0, 0)
outside.Size = UDim2.fromScale(1, 1)
outside.BackgroundTransparency = 1
outside.Text = ""
popup = make("Frame", blocker, "ToggleSettings", 0, 0, 260, 110)
popup.Active = true
popup.ZIndex = 2
local popupStroke = Instance.new("UIStroke", popup)
popupStroke.LineJoinMode = Enum.LineJoinMode.Miter
popup.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
popup.BorderSizePixel = 2
popup.BorderColor3 = Color3.fromRGB(50, 50, 50)
popupStroke.Color = Color3.new(0, 0, 0)
local popupAccent = make("Frame", popup, "Accent", 0, 0, 260, 1)
popupAccent.BackgroundColor3 = Settings.menuaccent
popupTitle = make("TextLabel", popup, "Title", 12, 7, 205, 24)
popupTitle.TextXAlignment = Enum.TextXAlignment.Left
popupTitle.BackgroundTransparency = 1
popupTitle.TextSize = 13
popupTitle.TextColor3 = Color3.new(1, 1, 1)
popupTitle.TextStrokeTransparency = 0

-- ZERO / monolith. The navigation rail and pages share the original tab API.
local menuFrame = make("Frame", menu, "bg", 0, 0, 360, 636)
menuFrame.Position = UDim2.new(0.5, -180, 0.5, -318)
menuFrame.BackgroundColor3 = Color3.fromRGB(33, 33, 31)
menuFrame.BorderSizePixel = 1
menuFrame.BorderColor3 = Color3.fromRGB(87, 86, 80)
menuFrame.Active = true

local heading = make("TextLabel", menuFrame, "pre", 64, 0, 172, 72)
local status = make("TextLabel", menuFrame, "status", 10, 602, 340, 32)
local tabviewer = make("Frame", menuFrame, "tabs", 10, 550, 340, 48)
local tabholder = make("Frame", menuFrame, "pages", 57, 82, 246, 456)
local buttonTemplate = make("TextButton", nil, "button", 0, 0, 64, 48)
local pageTemplate = make("Frame", nil, "tab", 0, 0, 246, 456)
do
    local muted = Color3.fromRGB(186, 184, 174)
    local rule = Color3.fromRGB(85, 84, 77)
    local function slab(name, x, y, w, h, color)
        local block = make("Frame", menuFrame, name, x, y, w, h)
        block.BackgroundColor3 = color
        block.ZIndex = 0
        return block
    end
    local function caption(parent, name, text, x, y, w, h, size)
        local label = make("TextLabel", parent, name, x, y, w, h)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = muted
        label.Font = Enum.Font.BuilderSansBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.TextSize = size
        return label
    end
    slab("Header", 0, 0, 360, 72, Color3.fromRGB(42, 42, 40))
    slab("HeaderEdge", 16, 70, 328, 2, rule)
    slab("accent", 26, 70, 96, 2, library.libColor)
    slab("Dock", 0, 544, 360, 92, Color3.fromRGB(24, 24, 22))
    heading.RichText = true
    heading.Font = Enum.Font.BuilderSansBold
    heading.TextSize = 28
    heading.BackgroundTransparency = 1
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.TextTruncate = Enum.TextTruncate.AtEnd
    status.BackgroundTransparency = 1
    status.TextXAlignment = Enum.TextXAlignment.Center
    status.TextColor3 = muted
    status.TextSize = 13
    status.TextTruncate = Enum.TextTruncate.AtEnd
    local edition = caption(menuFrame, "Edition", "MONOLITH", 234, 15, 110, 22, 17)
    edition.TextXAlignment = Enum.TextXAlignment.Right
    edition.TextColor3 = Color3.fromRGB(245, 242, 234)
    local user = caption(menuFrame, "Account", "@" .. localPlayer.Name, 230, 36, 114, 18, 12)
    user.TextXAlignment = Enum.TextXAlignment.Right
    user.Font = Enum.Font.Code
    tabviewer.BackgroundTransparency = 1
    tabholder.BackgroundTransparency = 1
    pageTemplate.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", tabviewer)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 5)
    buttonTemplate.AutoButtonColor = false
    buttonTemplate.BackgroundTransparency = 1
    buttonTemplate.BackgroundColor3 = Color3.fromRGB(67, 66, 60)
    caption(buttonTemplate, "Index", "", 4, 5, 56, 14, 12).Font = Enum.Font.Code
    caption(buttonTemplate, "Caption", "", 4, 20, 60, 22, 11)
    make("Frame", buttonTemplate, "element", 0, 0, 64, 3).Visible = false
    for i, side in ipairs({"left","right"}) do
        local column = make("Frame", pageTemplate, side, 0, 46, 246, 410)
        column.BackgroundTransparency = 1
        local stack = Instance.new("UIListLayout", column)
        stack.SortOrder = Enum.SortOrder.LayoutOrder
        stack.Padding = UDim.new(0, 14)
    end
end


-- Only scale the window. The pointer and screen overlays keep their real coordinates.
do
    local scale = Instance.new("UIScale", menuFrame)
    local function fit()
        local area = menu.AbsoluteSize
        if area.X < 1 or area.Y < 1 then return end
        local factor = math.min(1, area.X / 384, area.Y / 660)
        scale.Scale = factor
        menuFrame.Position = UDim2.new(0.5, -math.floor(180*factor), 0.5, -math.floor(318*factor))
    end
    connect(menu:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
end

-- Header marks and control feedback share one clock and no external assets.
do
    local white = Color3.new(1, 1, 1)
    local tau = 2 * math.pi
    local function canvas(name)
        local f = make("Frame", menuFrame, name, 17, 24, 32, 24)
        f.BackgroundTransparency = 1
        f.ZIndex = 4
        return f
    end
    local flow, orbit = canvas("Split02"), canvas("Orbit02B")
    local function bar(parent, x, y, width, height, angle)
        local f = make("Frame", parent, "Ink", x, y, width, height)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Rotation = angle or 0
        f.BackgroundColor3 = library.libColor
        return f
    end
    local strips = {}
    -- Split Z, mirrored across the centre with a two-pixel gap.
    for y = 0, 17 do
        if y < 8 or y > 9 then
            local upper = y < 8
            local row = upper and y or 17 - y
            local x, width = 27 - 1.5*row, 5
            if row < 3 then x, width = 18.5 - 0.5*row, 19 end
            local ink = bar(flow, upper and x or 32-x, 3.5+y, width, 1)
            table.insert(strips, {ink, y/17, upper and 1 or 0})
        end
    end
    local function point(a)
        local x, y = 15 * math.cos(a), 9 * math.sin(a)
        return 16 + x*0.94 + y*0.342, 12 - x*0.342 + y*0.94
    end
    for i = 0, 39 do
        if i % 20 ~= 16 then
            local x, y = point(i*tau/40)
            local u, v = point((i+1)*tau/40)
            local arc = bar(orbit, (x+u)/2, (y+v)/2,
                math.sqrt((u-x)^2 + (v-y)^2) + 0.45, 1, math.deg(math.atan2(v-y, u-x)))
            arc.Name = "accent"
            arc.BackgroundTransparency = 0.2
        end
    end
    bar(orbit, 17, 7, 13, 2).Name = "accent"
    bar(orbit, 16, 12, 16, 2.6, -40).Name = "accent"
    bar(orbit, 15, 17, 13, 2).Name = "accent"
    -- Layer short tangent strokes into a travelling ribbon of light.
    local ribbon = {}
    for i = -4, 6 do
        local falloff = math.exp(-0.105*i*i)
        local segment = {lag = i*0.105, weight = falloff}
        for n, thickness in ipairs({6, 3, 1}) do
            local ink = bar(orbit, 0, 0, 3, thickness)
            ink.ZIndex = 2 + n
            ink.BackgroundTransparency = 1 - falloff * ({0.085, 0.28, 0.95})[n]
            segment[n] = ink
        end
        table.insert(ribbon, segment)
    end
    local elapsed, lastPass, lastTint = 0, nil, nil
    function actions.logoStyle(style)
        flow.Visible = style ~= "02B"
        orbit.Visible = not flow.Visible
        elapsed, lastPass, lastTint = 0, nil, nil
    end
    actions.logoStyle(flags.LogoStyle)
    local function animateMark(dt)
        elapsed = elapsed + dt
        if orbit.Visible then
            local angle = elapsed * tau / 3.6
            for _, segment in ipairs(ribbon) do
                local a = angle - segment.lag
                local x,y = point(a)
                local u,v = point(a + 0.01)
                local pos = UDim2.fromOffset(x,y)
                local rotation = math.deg(math.atan2(v-y,u-x))
                for n = 1,3 do
                    local ink = segment[n]
                    ink.Position, ink.Rotation = pos, rotation
                    if lastTint ~= library.libColor then
                        ink.BackgroundColor3 = n == 3 and library.libColor:Lerp(white,0.87*segment.weight) or library.libColor
                    end
                end
            end
            lastTint = library.libColor
            return
        end
        -- A soft wave moves from the white cap to the coloured foot, then rests.
        local pass = math.min(1.3, (elapsed % 4.8) * 1.35 - 0.3)
        local tint = library.libColor
        if pass == lastPass and tint == lastTint then return end
        lastPass, lastTint = pass, tint
        for _, strip in ipairs(strips) do
            local d = math.min(1, math.abs(strip[2] - pass) / 0.30)
            local shine = 0.39 * (1 + math.cos(d * math.pi))
            strip[1].BackgroundColor3 = tint:Lerp(white, strip[3] + (1-strip[3])*shine)
        end
    end

    -- Reuse a single non-interactive overlay. Never modify the slider fill.
    local wash = make("Frame", menu, "HoverLight", 0, 0, 1, 1)
    wash.Visible = false
    wash.Active = false
    wash.ZIndex = 510
    local edge = Instance.new("UIStroke", wash)
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    local aura = make("Frame", wash, "SoftEdge", 0, 0, 1, 1)
    aura.Size = UDim2.fromScale(1, 1)
    aura.BackgroundTransparency = 1
    local soft = Instance.new("UIStroke", aura)
    soft.LineJoinMode = Enum.LineJoinMode.Miter
    soft.Thickness = 3
    local target, age, strength = nil, 0, 0
    local function watch(control)
        if not (control:IsA("GuiButton") or control:IsA("TextBox")) then return end
        if control:IsDescendantOf(tabviewer) or control == outside then return end
        control.MouseEnter:Connect(function()
            if blocker.Visible and not control:IsDescendantOf(popup) then return end
            target, age, strength = control, 0, 0
        end)
        control.MouseLeave:Connect(function()
            if target == control then target = nil end
        end)
    end
    for _, root in ipairs({tabholder, popup}) do
        connect(root.DescendantAdded, watch)
    end
    local function visible(item)
        if not item:IsDescendantOf(menu) then return false end
        if blocker.Visible and not item:IsDescendantOf(popup) then return false end
        while item ~= menu do
            if item:IsA("GuiObject") and not item.Visible then return false end
            item = item.Parent
        end
        return true
    end
    connect(runService.RenderStepped, function(dt)
        if not menu.Enabled or not menuFrame.Visible then
            wash.Visible, target, strength = false, nil, 0
            return
        end
        animateMark(dt)
        if target and not visible(target) then target = nil end
        if target then
            local pos = target.AbsolutePosition - menuFrame.AbsolutePosition
            local size = target.AbsoluteSize
            wash.Position = menuFrame.Position + UDim2.fromOffset(pos.X, pos.Y)
            wash.Size = UDim2.fromOffset(size.X, size.Y)
            strength = math.min(1, strength + dt*8)
        elseif strength > 0 then
            strength = math.max(0, strength - dt*6)
        else
            return
        end
        age = age + dt
        local pulse = strength * (0.72 + 0.28 * math.cos((age - 0.15)*tau/1.65))
        wash.Visible = strength > 0
        wash.BackgroundColor3 = library.libColor
        edge.Color, soft.Color = library.libColor, library.libColor
        wash.BackgroundTransparency = 1 - 0.15*pulse
        edge.Transparency = 1 - 0.87*pulse
        soft.Transparency = 1 - 0.19*pulse
    end)
end

local function buildControls()
    local main = library:addTab("Combat")
    local visuals = library:addTab("Visuals")
    local options = library:addTab("Options")
    local keys = library:addTab("Keybinds")
    local people = library:addTab("Players")
    local config = options

    library.tabs[saved and 3 or 1].Visible = true
    library.tabbuttons[saved and 3 or 1].element.Visible = true
    library.tabbuttons[saved and 3 or 1].BackgroundTransparency = 0
    library.tabbuttons[saved and 3 or 1].Caption.TextColor3 = Color3.new(1, 1, 1)

    local controls = main:createGroup("left", "Target selection")
    controls:addToggle({ text = "Aimbot", flag = "Enabled" })
    controls:addToggle({ text = "Aimbot on Players", flag = "TargetPlayers" })
    controls:addToggle({ text = "Health Check", flag = "HealthCheck" })
    controls:addToggle({ text = "Visible Check", flag = "VisibleCheck" })
    controls:addToggle({ text = "Sticky Aim", flag = "StickyAim" })
    controls:addToggle({ text = "Team Check", flag = "TeamCheck" })
    controls:addToggle({ text = "Prioritise Closest Enemy", flag = "PrioritiseClosest" })
    controls:addSlider(
        { text = "FOV radius", flag = "VisualFOV", min = 10, max = 600, value = Settings.VisualFOV },
        " px"
    )
    controls:addSlider({
        text = "Smoothing",
        flag = "Smoothing",
        min = 0.01,
        max = 1,
        step = 0.01,
        value = Settings.Smoothing,
    })
    controls:addChoice("Aim part", "AimPart", { "Head", "HumanoidRootPart" })

    local preview = main:createGroup("right", "Preview")
    preview:addToggle({ text = "Show FOV", flag = "showFov" })
    preview:addToggle({ text = "Target Snap Line", flag = "TargetLine" })
    preview:addToggle({ text = "Show target name", flag = "preview" })

    local characterPanel = main:createGroup("right", "Character")
    characterPanel:addToggle({
        text = "Speed",
        flag = "Speed_Enabled",
        callback = actions.updateSpeed,
    })
    characterPanel:addSlider({
        text = "Multiplier",
        flag = "SpeedMultiplier",
        min = 1,
        max = 35,
        value = Settings.SpeedMultiplier,
        callback = actions.updateSpeed,
    }, "x")

    characterPanel:addToggle({ text = "Fly", flag = "Fly" })
    characterPanel:addSlider(
        { text = "Flight speed", flag = "FlySpeed", min = 5, max = 200, value = Settings.FlySpeed },
        " st/s"
    )
    characterPanel:addToggle({ text = "Noclip", flag = "Noclip" })
    characterPanel:addToggle({ text = "Super Jump [B]", flag = "SuperJump" })

    local names = visuals:createGroup("left", "Player highlights")
    names:addToggle({ text = "Player Highlights", flag = "ShowESP" })
    names:addToggle({ text = "Name ESP", flag = "NameESP" })
    names:addToggle({ text = "Snap Lines", flag = "SnapLines" })
    names:addToggle({ text = "Box ESP", flag = "BoxESP" })
    names:addToggle({ text = "Distance Check", flag = "ESPDistanceCheck" })
    names:addSlider(
        { text = "ESP Distance", flag = "ESPDistance", min = 1, max = 2000, step = 1, value = Settings.ESPDistance },
        " studs"
    )
    names:addChoice("Names", "NameMode", { "Username", "Display Name", "Both" })
    local colours = visuals:createGroup("right", "Colours")
    for _, pair in ipairs({
        { "Target", "TargetColour" },
        { "Friendly", "FriendlyColour" },
        { "Normal", "NormalColour" },
        { "Name", "NameColour" },
    }) do
        colours:addColorpicker({
            text = pair[1],
            flag = pair[2],
            color = Settings[pair[2]],
            ontop = true,
        })
    end

    local shortcuts = keys:createGroup("left", "Click to cycle")
    shortcuts:addChoice("Menu", "MenuKey", {
        Enum.KeyCode.F4,
        Enum.KeyCode.F5,
        Enum.KeyCode.F6,
        Enum.KeyCode.Insert,
        Enum.KeyCode.Home,
        Enum.KeyCode.RightShift,
    }, actions.refreshHint)
    for _, id in ipairs({ "Enabled", "ShowESP", "Speed_Enabled", "Fly", "Noclip" }) do
        keyLabels[id] = shortcuts:addButton({
            text = bindings[id].title,
            callback = function()
                actions.openPopup(id)
            end,
        })
        bindings[id].draw()
    end

    local other = keys:createGroup("right", "Status")
    other:addToggle({ text = "Show Keybinds", flag = "showKeys", callback = actions.showKeys })

    local page = library.tabs[5]
    countLabel = make("TextLabel", page.left, "Count", 0, 0, 246, 28)
    page.left:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
    searchBox = make("TextBox", page.left, "PlayerSearch", 0,0,246,30)
    searchBox.LayoutOrder = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Font = Enum.Font.BuilderSansBold
    searchBox.TextSize = 13
    searchBox.TextColor3 = Color3.new(1,1,1)
    searchBox.PlaceholderText = "Search name or user ID"
    searchBox.PlaceholderColor3 = Color3.fromRGB(165,165,175)
    searchBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
    searchBox.BorderSizePixel = 1
    searchBox.BorderColor3 = Color3.fromRGB(60,60,60)
    roster = make("ScrollingFrame", page.left, "Roster", 0, 0, 246, 338)
    roster.LayoutOrder = 2
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        actions.filterRoster()
        roster.CanvasPosition = Vector2.new(0,0)
    end)
    roster.ScrollBarThickness = 4
    roster.AutomaticCanvasSize = Enum.AutomaticSize.Y
    roster.CanvasSize = UDim2.fromOffset(0, 0)
    local rows = Instance.new("UIListLayout")
    rows.SortOrder = Enum.SortOrder.Name
    rows.Padding = UDim.new(0, 5)
    rows.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local inset = Instance.new("UIPadding")
    inset.PaddingTop = UDim.new(0, 2)
    inset.PaddingBottom = UDim.new(0, 2)
    inset.PaddingRight = UDim.new(0, 4)
    inset.Parent = roster
    rows.Parent = roster
    local roles, roleBox = people:createGroup("right", "Assign role")
    roleBox.LayoutOrder = 0
    local teleport, teleportBox = people:createGroup("right", "Teleport")
    teleportBox.LayoutOrder = 1
    teleportButton = teleport:addButton({
        text = "Teleport to player",
        callback = actions.toggleTeleport,
    })
    spectateButton = teleport:addButton({ text = "Spectate", callback = actions.toggleSpectate })
    local stack = page.right:FindFirstChildOfClass("UIListLayout")
    if stack then
        stack.Padding = UDim.new(0, 11)
    end
    selectionLabel = make("TextLabel", page.right, "Selection", 0, 0, 246, 54)
    selectionLabel.LayoutOrder = 2
    selectionLabel.TextWrapped = true

    avatarPreview = make("ImageLabel", page.right, "AvatarPreview", 0, 0, 246, 100)
    avatarPreview.LayoutOrder = 3
    avatarPreview.BackgroundTransparency = 1
    avatarPreview.ScaleType = Enum.ScaleType.Fit
    avatarPreview.Image = ""
    avatarPreview.Visible = false

    for _, role in ipairs({ "Target", "Friendly", "None" }) do
        roles:addButton({
            text = role,
            callback = function()
                actions.assignRole(role)
            end,
        })
    end

    -- Settings / Presets
    local create = config:createGroup("left", "Saved configs")
    create:addTextbox({ text = "Name", flag = "config_name", skipflag = true })
    create:addButton({ text = "Create", callback = actions.createPreset })

    local configs = config:createGroup("left", "Config settings")
    configs:addConfigbox({ flag = configFlag, values = {}, skipflag = true })
    configs:addButton({ text = "Load", callback = actions.loadPreset })
    configs:addButton({ text = "Update", callback = actions.updatePreset })
    configs:addButton({ text = "Delete", callback = actions.deletePreset })
    configs:addButton({ text = "Refresh", callback = actions.refreshPresets })

    -- Settings / Appearance
    local ui = config:createGroup("right", "UI settings")
    ui:addToggle({ text = "Show Game Name", flag = "showGame", callback = actions.updateTitle }) --GAMENAME
    ui:addTextbox({
        text = "Menu Title",
        flag = "menutitle",
        value = Settings.menutitle,
        callback = actions.updateTitle,
    })
    ui:addTextbox({
        text = "Domain",
        flag = "menudomain",
        value = Settings.menudomain,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Domain Accent",
        flag = "domainaccent",
        ontop = true,
        color = Settings.domainaccent,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Menu Accent",
        flag = "menuaccent",
        ontop = true,
        color = Settings.menuaccent,
        callback = actions.updateAccent,
    })

    local cursorRow = ui:addToggle({ text = "Custom Cursor", flag = "CustomCursor" })
    cursorRow:addColorpicker({
        text = "Cursor Colour",
        flag = "CursorColour",
        color = Settings.CursorColour,
        inline = true,
    })

    ui:addChoice("Logo", "LogoStyle", { "02", "02B" }, actions.logoStyle)
    local session = options:createGroup("right", "Session")
    session:addButton({
        text = "Style  •  " .. styles[index] .. "  >",
        callback = function() actions.nextStyle() end,
    })
    local service = game:GetService("TeleportService")
    local pending, rejoin
    local function failed(reason)
        pending = false
        rejoin.Text = "Rejoin"
        library:notify("Rejoin failed. Try again.")
        warn("ZERO rejoin: " .. tostring(reason))
    end
    rejoin = session:addButton({
        text = "Rejoin",
        callback = function()
            if pending then return end
            if runService:IsStudio() then
                library:notify("Rejoin requires a published game in the Roblox client.")
                return
            end
            pending = true
            rejoin.Text = "Rejoining..."
            local ok, err = pcall(function()
                if game.JobId ~= "" and #players:GetPlayers() > 1 then
                    service:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
                else
                    service:Teleport(game.PlaceId, localPlayer)
                end
            end)
            if not ok and pending then failed(err) end
        end,
    })
    connect(service.TeleportInitFailed, function(player, result, message, placeId)
        if pending and player == localPlayer and placeId == game.PlaceId then
            failed(message or result)
        end
    end)
end

local function getGameName()
    if cachedGameName then return cachedGameName end
    local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
    cachedGameName = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
    return cachedGameName
end



-- ────────────────────────────────────────────────────────────────────────
-- 2B. PREVIEW OVERLAY
-- ────────────────────────────────────────────────────────────────────────

-- The overlay stays visible when the menu is hidden.
local overlay = Instance.new("ScreenGui")
overlay.Name = "ZERO_RE_Overlay"
overlay.IgnoreGuiInset = true
overlay.ResetOnSpawn = false
overlay.Parent = menu.Parent
menu.DisplayOrder = 2
local ring = make("Frame", overlay, "Radius", 0, 0, 0, 0)
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.BackgroundTransparency = 1
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", ring)
stroke.Color = Settings.menuaccent
local label = make("TextLabel", overlay, "Selection", 0, 0, 220, 24)
label.AnchorPoint = Vector2.new(0.5, 0)
ring.Visible = Settings.showFov
label.Visible = Settings.preview

-- Mouse aim uses the current pointer position without changing cursor capture.
local windowActive = true
local guiService = game:GetService("GuiService")
local warnedMouse = false

local function movePointer(camera, part, cursor)
    local point, visible = camera:WorldToViewportPoint(part.Position)
    if not visible or point.Z <= 0 then
        return
    end

    local delta = Vector2.new(point.X, point.Y) - cursor
    if delta.Magnitude < 0.75 then
        return
    end

    local step = math.min(1, math.max(Settings.Smoothing, 1 / delta.Magnitude))
    if type(mousemoverel) == "function" then
        mousemoverel(delta.X * step, delta.Y * step)
    elseif not warnedMouse then
        warnedMouse = true
        library:notify("Mouse aim unavailable here. Camlock is available.")
        warn("ZERO: mousemoverel is unavailable")
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 3. FUNCTIONS AND CALLBACKS
-- ────────────────────────────────────────────────────────────────────────

function library:notify(message)
    status.Text = message
end

-- Menu appearance
-- Menu appearance
function actions.updateTitle()
    local title = flags.menutitle ~= "" and flags.menutitle or Theme.DefaultTitle
    local suffix = flags.menudomain ~= "" and flags.menudomain or Theme.DefaultDomain

    local function escape(value)
        return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end
    heading.Text = escape(title)
        .. '<font color="#'
        .. (flags.domainaccent or library.libColor):ToHex()
        .. '">'
        .. escape(suffix)
        .. "</font>"
        .. (flags.showGame and " • " .. escape(getGameName()) or "")
end

local function findOption(id)
    return library.options[id]
end

local changingHex = false

function actions.readHex()
    if changingHex then
        return
    end

    local hex = (flags.accentHex or ""):gsub("^#", "")
    if hex:match("^%x%x%x%x%x%x$") then
        local option = findOption("menuaccent")
        if option and not library.colorpicking then
            option.changeState(Color3.fromHex(hex))
        end
    end
end

function actions.updateAccent(color)
    local hex = findOption("accentHex")
    if hex and not changingHex and flags.accentHex ~= "#" .. color:ToHex() then
        changingHex = true
        hex.changeState("#" .. color:ToHex())
        changingHex = false
    end
    popupAccent.BackgroundColor3 = color
    for _, item in ipairs(popup:GetChildren()) do
        if item.Name == "Selected" then item.BackgroundColor3 = color end
    end
    stroke.Color = color
    library.libColor = color
    for _, button in ipairs(library.tabbuttons) do
        if button.element.Visible then button.Index.TextColor3 = color end
    end
    for _, item in ipairs(menuFrame:GetDescendants()) do
        if item.Name == "element" or item.Name == "accent" or item.Name == "fill" then
            item.BackgroundColor3 = color
        end
    end
end

function actions.refreshHint()
    actions.showKeys(Settings.showKeys)
end

function actions.showKeys(enabled)
    local menuKeyName = Settings.MenuKey.Name:gsub("(%l)(%u)", "%1 %2")
    status.Text = enabled and (menuKeyName .. "    /    Show or hide menu") or ""
end

-- Window dragging and menu visibility
local function draggable(frame)
    local activeInput, movement, origin, initialPosition
    frame.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            local fromTop = input.Position.Y - frame.AbsolutePosition.Y
            if fromTop > frame.AbsoluteSize.Y * 72 / 594 then return end
            activeInput = input
            origin = input.Position
            initialPosition = frame.Position
        end
    end)
    frame.InputChanged:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        then
            movement = input
        end
    end)
    connect(inputService.InputEnded, function(input)
        if input == activeInput then
            activeInput = nil
            movement = nil
        end
    end)
    connect(inputService.InputChanged, function(input)
        if activeInput and input == movement and not library.colorpicking then
            local delta = input.Position - origin
            frame.Position = UDim2.new(
                initialPosition.X.Scale,
                initialPosition.X.Offset + delta.X,
                initialPosition.Y.Scale,
                initialPosition.Y.Offset + delta.Y
            )
        end
    end)
end

function actions.onInputEnded(key)
    if key.KeyCode == Settings.MenuKey and not inputService:GetFocusedTextBox() then
        actions.closePopup()
        menu.Enabled = not menu.Enabled
        library.scrolling = false
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
    end
end


local function getConfigBox(flag)
    local option = library.options[flag]
    if option and option.type == "cfg" then
        return option
    end
    return nil
end

-- Profiles contain data only. Never execute the contents of a config file.
local folder, marker = "ZERO/Configs", "ZERO/last.txt"
local http = game:GetService("HttpService")
local disk = type(listfiles) == "function" and type(isfolder) == "function"
    and type(makefolder) == "function" and type(writefile) == "function"
    and type(readfile) == "function" and type(isfile) == "function"

local function validName(name)
    if type(name) ~= "string" or #name > 64 or not name:match("^[%w_%- ]+$")
        or name:match("^ ") or name:match(" $") then return false end
    local n = name:upper()
    return n ~= "CON" and n ~= "PRN" and n ~= "AUX" and n ~= "NUL"
        and not n:match("^COM%d$") and not n:match("^LPT%d$")
end

local function pack(value)
    if typeof(value) == "Color3" then
        return {rgb = {value.R, value.G, value.B}}
    elseif typeof(value) == "EnumItem" then
        return {enum = tostring(value):match("^(Enum%.%w+)%."), name = value.Name}
    end
    return value
end

local function unpackValue(value)
    if type(value) ~= "table" then return value end
    if value.rgb then
        local c = value.rgb
        for i = 1, 3 do assert(type(c[i]) == "number" and c[i] >= 0 and c[i] <= 1) end
        return Color3.new(c[1], c[2], c[3])
    end
    local kind = value.enum == "Enum.KeyCode" and Enum.KeyCode
        or value.enum == "Enum.UserInputType" and Enum.UserInputType
    assert(kind and type(value.name) == "string")
    local item = kind[value.name]
    assert(typeof(item) == "EnumItem")
    return item
end

local function scan()
    for _, dir in ipairs({"ZERO", folder}) do
        if not isfolder(dir) then makefolder(dir) end
    end
    local files = {}
    for _, path in ipairs(listfiles(folder)) do
        local file = path:gsub("\\", "/"):match("([^/]+)$")
        local name = file and file:match("^(.-)%.[Jj][Ss][Oo][Nn]$")
        if validName(name) and isfile(folder .. "/" .. file) then
            files[name] = folder .. "/" .. file
        end
    end
    presets = files
end

function library:refreshConfigs()
    if disk and not pcall(scan) then
        self:notify("Cannot read " .. folder)
        return false
    end
    local names = {}
    for name in pairs(presets) do table.insert(names, name) end
    table.sort(names)
    if #names == 0 then flags[configFlag] = "" end
    getConfigBox(configFlag).refresh(names)
    return true
end

local function remember(name, verb)
    if disk and not pcall(writefile, marker, name) then
        library:notify(verb .. " but could not set startup config")
    else
        library:notify(verb .. (disk and " • " or " (session only) • ") .. name)
    end
end

local function savePreset(create)
    local name = create and (flags.config_name or ""):match("^%s*(.-)%s*$") or flags[configFlag]
    if not validName(name) then
        library:notify("Use 1-64 letters, numbers, spaces, - or _")
        return
    end
    if not library:refreshConfigs() then return end
    if create then
        for other in pairs(presets) do
            if other:lower() == name:lower() then
                library:notify("Name already in use")
                return
            end
        end
    elseif not presets[name] then
        library:notify("Select an existing config")
        return
    end
    local saved = {
        version = 1, values = {}, modes = {},
        filter = Settings.HighlightFilter, lockMode = Settings.LockMode,
        targetLineColour = pack(Settings.TargetLineColour),
        walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
    }
    for key, option in pairs(library.options) do
        if not option.skipflag and not bindings[key] then saved.values[key] = pack(flags[key]) end
    end
    for id, entry in pairs(bindings) do
        saved.modes[id] = {mode = entry.mode, key = pack(entry.key), armed = entry.armed}
    end
    if disk then
        local path = presets[name] or folder .. "/" .. name .. ".json"
        local ok = pcall(function()
            assert(not create or not isfile(path))
            local data = http:JSONEncode(saved)
            writefile(path, data)
            assert(readfile(path) == data)
        end)
        if not ok then
            library:notify("Could not save " .. name)
            return
        end
        presets[name] = path
    else
        presets[name] = saved
    end
    if not library:refreshConfigs() then return end
    getConfigBox(configFlag).changeState(name)
    remember(name, "Saved")
end

local function decodePreset(source)
    local saved = disk and http:JSONDecode(readfile(source)) or source
    assert(saved.version == 1 and type(saved.values) == "table" and type(saved.modes) == "table")
    assert(saved.lockMode == "Camlock" or saved.lockMode == "Mouse aim")
    assert(table.find({"All","Target","Friendly","Unassigned","None"}, saved.filter))
    assert(type(saved.walls) == "boolean" and type(saved.accessories) == "boolean")
    local colour = unpackValue(saved.targetLineColour)
    assert(colour == nil or typeof(colour) == "Color3")
    local values, modes = {}, {}
    for key, raw in pairs(saved.values) do
        local option = library.options[key]
        if option and not option.skipflag and not bindings[key] then
            local value = unpackValue(raw)
            assert(typeof(value) == typeof(flags[key]))
            if option.type == "choice" then assert(table.find(option.values, value)) end
            values[key] = value
        end
    end
    for id, info in pairs(saved.modes) do
        if bindings[id] then
            assert(table.find({"Always","Toggle","Hold"}, info.mode) and type(info.armed) == "boolean")
            local key = unpackValue(info.key)
            assert(key == nil or typeof(key) == "EnumItem")
            modes[id] = {mode = info.mode, key = key, armed = info.armed}
        end
    end
    return saved, values, modes, colour
end

function library:loadConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    local ok, saved, values, modes, colour = pcall(decodePreset, presets[name])
    if not ok then
        self:notify("Unreadable or invalid config • " .. name)
        return
    end
    Settings.LockMode, Settings.HighlightFilter = saved.lockMode, saved.filter
    Settings.TargetLineColour = colour
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(values) do self.options[key].changeState(value) end
    for id, details in pairs(modes) do
        local entry = bindings[id]
        entry.mode, entry.key, entry.held = details.mode, details.key, false
        self.options[id].changeState(details.armed)
    end
    actions.updateTitle()
    remember(name, "Loaded")
end

function library:deleteConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    if disk then
        local ok = pcall(function()
            delfile(presets[name])
            assert(not isfile(presets[name]))
        end)
        if not ok then
            self:notify("Could not delete " .. name)
            return
        end
        local read, last = pcall(readfile, marker)
        if read and last == name then pcall(writefile, marker, "") end
    end
    presets[name] = nil
    if self:refreshConfigs() then self:notify("Config deleted") end
end

function actions.startConfigs()
    if not disk then
        library:notify("File access unavailable • session only")
        return
    end
    if not library:refreshConfigs() then return end
    local ok, name = pcall(readfile, marker)
    if ok and presets[name] then
        getConfigBox(configFlag).changeState(name)
        library:loadConfig()
    end
end

function actions.createPreset()
    savePreset(true)
end

function actions.updatePreset()
    savePreset(false)
end

function actions.loadPreset()
    library:loadConfig()
end

function actions.deletePreset()
    library:deleteConfig()
end

function actions.refreshPresets()
    library:refreshConfigs()
end

-- ────────────────────────────────────────────────────────────────────────
-- AIMBOT MODULE: TARGET SELECTION & APPLICATION
-- ────────────────────────────────────────────────────────────────────────

local candidates = {}
local allowed = {}
local stickyPart = nil
local stickyUntil = 0

-- ────────────────────────────────────────────────────────────────────────
-- 1. TARGET POOL MANAGEMENT
-- ────────────────────────────────────────────────────────────────────────

local function rebuildCandidates(rows)
    candidates = {}
    allowed = {}
    -- Keep unmarked players available as fallbacks.
    for p in pairs(rows) do
        if p ~= localPlayer and listRoles[p.UserId] ~= "Friendly" then
            candidates[#candidates + 1] = p
            allowed[p] = true
        end
    end
end

local function eligible(p)
    if not allowed[p] then return false end
    
    -- Team Check Logic
    if not Settings.TeamCheck then return true end
    
    -- Neutral players bypass team check
    if localPlayer.Neutral or p.Neutral then return true end
    
    -- If team is missing, assume eligible
    if not localPlayer.Team or not p.Team then return true end
    
    return localPlayer.Team ~= p.Team
end

-- ────────────────────────────────────────────────────────────────────────
-- 2. TARGET ACQUISITION (THE BRAIN)
-- ────────────────────────────────────────────────────────────────────────

local function GetClosestTarget(camera, cursor, previous, now)
    if not camera then return nil, false end

    local char = localPlayer and localPlayer.Character
    local myRoot = Settings.PrioritiseClosest and char and char:FindFirstChild("HumanoidRootPart")
    
    -- If prioritizing closest, we need a valid root to calculate distance
    if Settings.PrioritiseClosest and (not myRoot or not myRoot:IsA("BasePart")) then
        return nil, false
    end

    cursor = cursor or inputService:GetMouseLocation()
    local bestScore = math.huge
    local targetPart = nil
    local radius2 = Settings.VisualFOV * Settings.VisualFOV
    
    -- Pre-allocate RaycastParams for Line of Sight
    local sightParams
    if Settings.VisibleCheck then
        sightParams = RaycastParams.new()
        sightParams.FilterType = Enum.RaycastFilterType.Exclude
        sightParams.FilterDescendantsInstances = {camera}
        if char then table.insert(sightParams.FilterDescendantsInstances, char) end
        sightParams.IgnoreWater = true
    end

    local function checkCharacter(character)
        if not character or not character:IsDescendantOf(workspace) then
            return nil, false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local part = character:FindFirstChild(Settings.AimPart)
        
        -- Health & Part Validation
        if not humanoid or (Settings.HealthCheck and humanoid.Health <= 15) then
            return nil, false
        end
        if not part or not part:IsA("BasePart") then
            return nil, false
        end

        -- Screen Projection
        local pos, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen or pos.Z <= 0 then
            return nil, false
        end

        -- 2D Distance from Crosshair
        local dx = pos.X - cursor.X
        local dy = pos.Y - cursor.Y
        local score = dx * dx + dy * dy

        -- Sticky Logic: Is this our current locked target?
        local isSticky = (part == previous) and (score <= radius2 or (now and now < stickyUntil))
        
        -- Reject if outside FOV and not sticky
        if score > radius2 and not isSticky then
            return nil, false
        end

        -- Line of Sight Check
        if sightParams then
            local origin = camera.CFrame.Position
            local dir = part.Position - origin
            local dist = dir.Magnitude
            
            -- Cheap culling: Skip if behind camera or too far
            if dir:Dot(camera.CFrame.LookVector) > 0 and dist < 500 then
                local hit = workspace:Raycast(origin, dir, sightParams)
                if hit and not hit.Instance:IsDescendantOf(character) then
                    return nil, false
                end
            end
        end

        -- If sticky, return immediately (Priority)
        if isSticky then
            return part, score <= radius2
        end

        -- Scoring: Update if better than current best
        if Settings.PrioritiseClosest then
            local otherRoot = character:FindFirstChild("HumanoidRootPart")
            if not otherRoot or not otherRoot:IsA("BasePart") then
                return nil, false
            end
            local offset = otherRoot.Position - myRoot.Position
            score = offset:Dot(offset)
        end

        if score < bestScore then
            bestScore = score
            targetPart = part
        end
        return nil, false
    end

    if not Settings.TargetPlayers then
        return nil, false
    end

    -- Sticky aim applies within each priority group. A marked player
    -- in range always takes precedence over an unmarked lock.
    local gracePart
    for pass = 1, 2 do
        for _, player in ipairs(candidates) do
            local marked = listRoles[player.UserId] == "Target"
            if marked == (pass == 1) and eligible(player) then
                local locked, inside = checkCharacter(player.Character)
                if locked then
                    if inside or not marked then return locked, inside end
                    gracePart = locked
                end
            end
        end
        if targetPart then return targetPart, true end
    end
    return gracePart, false

end

-- ────────────────────────────────────────────────────────────────────────
-- 3. VISUAL OVERLAYS
-- ────────────────────────────────────────────────────────────────────────

local function newLine(name)
    local line = make("Frame", overlay, name, 0, 0, 0, 1)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    return line
end

local function drawLine(line, x, y, point, colour)
    local dx, dy = point.X - x, point.Y - y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        line.Visible = false
        return
    end
    line.Position = UDim2.fromOffset(x + dx / 2, y + dy / 2)
    line.Size = UDim2.fromOffset(length, 1)
    line.Rotation = math.deg(math.atan2(dy, dx))
    if line.BackgroundColor3 ~= colour then
        line.BackgroundColor3 = colour
    end
    line.Visible = true
end

local targetLine = newLine("TargetSnapLine")

local function drawTarget(camera, cursor, part)
    if Settings.TargetLine and camera and part and part.Parent then
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if visible and point.Z > 0 then
            drawLine(
                targetLine,
                cursor.X,
                cursor.Y,
                point,
                Settings.TargetLineColour or Settings.TargetColour
            )
            return
        end
    end
    if targetLine.Visible then
        targetLine.Visible = false
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 4. MAIN UPDATE LOOP (THE HAND)
-- ────────────────────────────────────────────────────────────────────────

local lastCursor, lastRadius, nextPreview = nil, nil, 0
local ringShown, labelShown = ring.Visible, label.Visible

function actions.updatePreview()
    -- Sync UI Visibility
    if ringShown ~= flags.showFov then
        ringShown = flags.showFov
        ring.Visible = ringShown
        lastRadius = nil
    end
    if labelShown ~= flags.preview then
        labelShown = flags.preview
        label.Visible = labelShown
        lastCursor, nextPreview = nil, 0
    end
    if not Settings.TargetLine and targetLine.Visible then
        targetLine.Visible = false
    end
    
    -- Early Exit if disabled and no visuals needed
    if not Settings.Enabled and not ringShown and not labelShown and not Settings.TargetLine then
        stickyPart, stickyUntil = nil, 0
        return
    end

    local camera = workspace.CurrentCamera
    local aiming = Settings.Enabled
        and camera
        and windowActive
        and not watching
        and not guiService.MenuIsOpen
        and not inputService:GetFocusedTextBox()
    
    local stickyActive = aiming and Settings.LockMode == "Mouse aim" and Settings.StickyAim
    if not stickyActive then
        stickyPart, stickyUntil = nil, 0
    end

    local cursor = inputService:GetMouseLocation()
    local radius = flags.VisualFOV
    
    -- Update FOV Ring Position/Size
    if lastCursor ~= cursor or lastRadius ~= radius then
        if ringShown then
            ring.Position = UDim2.fromOffset(cursor.X, cursor.Y)
            if lastRadius ~= radius then
                ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
            end
        end
        if labelShown then
            label.Position = UDim2.fromOffset(cursor.X, cursor.Y + radius + 6)
        end
        lastCursor, lastRadius = cursor, radius
    end

    local now = os.clock()
    
    -- Throttle preview updates if not aiming
    if not aiming and not Settings.TargetLine then
        if not labelShown or now < nextPreview then
            return
        end
        nextPreview = now + 0.1
    end

    -- CORE: Get Target
    local part, inside = GetClosestTarget(camera, cursor, stickyPart, now)
    
    -- Update Sticky State
    if stickyActive then
        stickyPart = part
        if inside then
            stickyUntil = now + Settings.StickyTime
        end
    end

    -- Visuals
    if Settings.TargetLine then
        drawTarget(camera, cursor, part)
    end
    if flags.preview then
        local name = part and part.Parent.Name or "No target"
        if label.Text ~= name then
            label.Text = name
        end
    end

    -- CORE: Apply Aim
    if aiming and part and camera then
        if Settings.LockMode == "Mouse aim" then
            -- Requires a mouse hook utility (e.g., from a library)
            movePointer(camera, part, cursor)
        else
            -- Camera Lerp
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, part.Position),
                Settings.Smoothing
            )
        end
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. DEBUG / UTILITY
-- ────────────────────────────────────────────────────────────────────────

function actions.checkTarget()
    local part = GetClosestTarget(workspace.CurrentCamera)
    library:notify(part and part.Parent.Name or "No eligible target in FOV")
end
local playerRows = {}

local function roleColour(person)
    local role = listRoles[person.UserId]
    if role == "Target" then
        return Settings.TargetColour
    end
    if role == "Friendly" then
        return Settings.FriendlyColour
    end
    return Settings.NormalColour
end

local function displayName(person)
    if Settings.NameMode == "Username" then
        return person.Name
    end
    if Settings.NameMode == "Both" then
        return person.DisplayName .. " (@" .. person.Name .. ")"
    end
    return person.DisplayName
end

local function updateAvatar(person)
    local id = person and person.UserId
    if avatarUserId == id then
        return
    end
    avatarUserId = id
    avatarPreview.Visible = id ~= nil
    avatarPreview.Image = id and ("rbxthumb://type=Avatar&id=%d&w=420&h=420"):format(id) or ""
end

-- Read only explicitly shared server information. Player location is unrelated.
do
    local storage = game:GetService("ReplicatedStorage")
    local roots = {Africa=true, America=true, Antarctica=true, Arctic=true, Asia=true,
        Atlantic=true, Australia=true, Europe=true, Indian=true, Pacific=true, Etc=true}
    local function zone(text)
        if type(text) ~= "string" then return end
        text = text:gsub("<[^>]*>", "")
        for root, location in text:gmatch("(%a+)/([%w_+%-/]+)") do
            if roots[root] and location:match("^%a") then
                return root .. "/" .. location
            end
        end
        return
    end
    local cached, nextScan = nil, 0
    local function visibleZone(label)
        if not label:IsDescendantOf(playerGui) or label:IsDescendantOf(menu)
            or label:IsDescendantOf(overlay) then return end
        if label.TextTransparency >= 1 then return end
        local name = zone(label.Text)
        if not name then return end
        local node = label
        while node and node ~= playerGui do
            if node:IsA("GuiObject") and not node.Visible then return end
            if node:IsA("ScreenGui") and not node.Enabled then return end
            local key = node.Name:lower()
            if key:find("chat",1,true) or key:find("timezonepicker",1,true) then return end
            node = node.Parent
        end
        return name
    end
    local function sharedRegion()
        for _, container in ipairs({storage, workspace, game}) do
            for _, key in ipairs({"ServerRegion","ServerTimezone","ServerTimeZone","ServerLocation"}) do
                local code = container:GetAttribute(key)
                if not code then
                    local value = container:FindFirstChild(key)
                    if value and value:IsA("StringValue") then code = value.Value end
                end
                local name = zone(code)
                if name then return name end
                if type(code) == "string" and code:match("^%a%a%a?$") then return code:upper() end
            end
        end
        -- Reuse the game's own visible timezone label. Never convert it to a data centre code.
        if cached then
            local name = visibleZone(cached)
            if name then return name end
            cached, nextScan = nil, 0
        end
        if os.clock() >= nextScan then
            nextScan = os.clock() + 5
            for _, item in ipairs(playerGui:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local name = visibleZone(item)
                    if name then
                        cached = item
                        return name
                    end
                end
            end
        end
        return "—"
    end
    function actions.updateNetwork()
        local row = playerRows[localPlayer]
        if not row then return end
        local ok, seconds = pcall(function() return localPlayer:GetNetworkPing() end)
        local ping = "—"
        if ok and type(seconds) == "number" and seconds >= 0 and seconds < math.huge then
            ping = tostring(math.floor(seconds * 1000 + 0.5)) .. " ms"
        end
        local region = sharedRegion()
        local display = region:find("/",1,true) and region or ("Server " .. region)
        row.Network.Text = display .. " • " .. ping
    end
end

function actions.filterRoster()
    local q = searchBox.Text:lower():match("^%s*@?(.-)%s*$")
    local shown, total = 0, 0
    for person, entry in pairs(playerRows) do
        total = total + 1
        entry.Visible = q == "" or person.Name:lower():find(q,1,true) ~= nil
            or person.DisplayName:lower():find(q,1,true) ~= nil
            or tostring(person.UserId):find(q,1,true) ~= nil
        if entry.Visible then shown = shown + 1 end
    end
    countLabel.Text = q == "" and ("Connected players  •  " .. total)
        or ("Matches  " .. shown .. " / " .. total)
end

-- Draw a small crown without relying on emoji fonts. Only one row gets the perimeter light.
do
    local ownerRow, trail, clock
    function actions.decorateRow(person, entry)
        if person.UserId ~= 1027452836 then return end
        ownerRow, trail, clock = entry, {}, 0
        local violet = Color3.fromRGB(146, 56, 255)
        local core = Color3.fromRGB(203, 145, 255)
        local crown = make("Frame", entry, "Crown", 0, 0, 18, 11)
        crown.Position = UDim2.new(0.5,-9,0,2)
        crown.BackgroundTransparency = 1
        crown.ZIndex = 5
        -- Layer translucent violet light behind the crisp crown silhouette.
        local function crownBar(x,y,w,h,angle)
            local function layer(name,spread,tint,opacity,z)
                local bar = make("Frame",crown,name,x-spread,y-spread,w+2*spread,h+2*spread)
                bar.BackgroundColor3 = tint
                bar.BackgroundTransparency = 1-opacity
                bar.ZIndex = z
                bar.Rotation = angle or 0
                if spread > 0 then
                    Instance.new("UICorner",bar).CornerRadius = UDim.new(0,spread+1)
                end
            end
            layer("Halo",4,violet,0.065,1)
            layer("Bloom",2,violet,0.19,2)
            layer("Rim",1,violet,0.52,3)
            layer("Core",0,core,1,4)
        end
        crownBar(2,9,14,1)
        crownBar(2,6,14,2)
        crownBar(1,3,3,5,-19)
        crownBar(14,3,3,5,19)
        crownBar(7,3,4,4,45)
        crownBar(8,0,2,2,45)
        crownBar(0,1,2,2)
        crownBar(16,1,2,2)
        for i=1,16 do
            local bit = make("Frame",entry,"Trail",0,0,5,2)
            bit.AnchorPoint = Vector2.new(0.5,0.5)
            bit.BackgroundTransparency = ((i-1)/16)^0.8
            bit.ZIndex = 4
            trail[i] = bit
        end
    end
    connect(runService.RenderStepped,function(dt)
        if not ownerRow or not ownerRow.Parent or not ownerRow.Visible or not menu.Enabled
            or not roster.Parent.Parent.Visible then return end
        local w,h = ownerRow.AbsoluteSize.X-6,ownerRow.AbsoluteSize.Y-6
        if w <= 0 or h <= 0 then return end
        local length = 2*(w+h)
        clock = (clock+dt/4.2)%1
        for i,bit in ipairs(trail) do
            local d = (clock*length-(i-1)*3)%length
            local x,y,angle
            if d<w then x,y,angle=d,0,0
            elseif d<w+h then x,y,angle=w,d-w,90
            elseif d<2*w+h then x,y,angle=2*w+h-d,h,0
            else x,y,angle=0,length-d,90 end
            bit.Position = UDim2.fromOffset(x+3,y+3)
            bit.Rotation = angle
            bit.BackgroundColor3 = library.libColor:Lerp(Color3.new(1,1,1),0.8/i)
        end
    end)
end

local function updateRows()
    updateAvatar(selectedPlayer)
    roster.ScrollBarImageColor3 = Settings.menuaccent
    for person, entry in pairs(playerRows) do
        local selected = person == selectedPlayer
        entry.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        entry.BorderColor3 = (selected or entry:GetAttribute("Hovered")) and Settings.menuaccent
            or Color3.fromRGB(60, 60, 60)
        entry.Accent.Visible = selected
        entry.Accent.BackgroundColor3 = Settings.menuaccent
        entry.User.Text = person.DisplayName .. " (@" .. person.Name .. ")"
        entry.Role.Text = person == localPlayer and "YOU" or (listRoles[person.UserId] or "None")
        entry.Role.TextColor3 = listRoles[person.UserId] and roleColour(person)
            or Color3.fromRGB(190, 190, 195)
    end
    if selectedPlayer then
        selectionLabel.Text = "@"
            .. selectedPlayer.Name
            .. "\n"
            .. (
                selectedPlayer == localPlayer and "YOU"
                or listRoles[selectedPlayer.UserId]
                or "None"
            )
            .. "\nID  " .. tostring(selectedPlayer.UserId)
    else
        selectionLabel.Text = "Select a player"
    end
end

function actions.assignRole(role)
    if not selectedPlayer or selectedPlayer == localPlayer then
        library:notify("Select another player first")
        return
    end
    if role == "None" then
        listRoles[selectedPlayer.UserId] = nil
    else
        listRoles[selectedPlayer.UserId] = role
    end
    rebuildCandidates(playerRows)
    updateRows()
end

do
    local follow

    function actions.stopTeleport()
        if follow then
            follow:Disconnect()
            follow = nil
            teleportButton.Text = "Teleport to player"
        end
    end

    local function liveRoot(person)
        local character = person.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if
            humanoid
            and humanoid.Health > 0
            and root
            and root:IsA("BasePart")
            and root:IsDescendantOf(workspace)
        then
            return root
        end
        return nil
    end


    
    local previousSubject, previousType, previousCamera, observedSubject

    local function subject(person)
        local character = person.Character
        if not character then
            return nil
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health <= 0 then
            return nil
        end
        return humanoid or character:FindFirstChild("HumanoidRootPart")
    end

    function actions.stopSpectate()
        if not watching then
            return
        end
        watching:Disconnect()
        watching = nil
        local camera = workspace.CurrentCamera
        if camera and camera == previousCamera then
            local restore = previousSubject
            if not restore or not restore.Parent then
                restore = subject(localPlayer)
            end
            if restore then
                camera.CameraSubject = restore
            end
            camera.CameraType = previousType
        end
        previousCamera, previousSubject, previousType, observedSubject = nil, nil, nil, nil
        spectateButton.Text = "Spectate"
    end

    function actions.toggleSpectate()
        if watching then
            actions.stopSpectate()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer or target.Parent ~= players then
            library:notify("Select another player first")
            return
        end
        if not workspace.CurrentCamera or not subject(target) then
            library:notify("Wait for the player to spawn")
            return
        end
        actions.stopTeleport()

        local function updateView()
            if target ~= selectedPlayer or target.Parent ~= players then
                actions.stopSpectate()
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
            if camera ~= previousCamera then
                previousCamera = camera
                previousSubject = camera.CameraSubject
                previousType = camera.CameraType
                observedSubject = nil
                camera.CameraType = Enum.CameraType.Custom
            end

            local nextSubject = subject(target)
            if
                nextSubject
                and (nextSubject ~= observedSubject or camera.CameraSubject ~= nextSubject)
            then
                camera.CameraSubject = nextSubject
            end
            observedSubject = nextSubject
            spectateButton.Text = nextSubject and "Stop spectating" or "Stop (waiting for spawn)"
        end
        watching = runService.Heartbeat:Connect(updateView)
        updateView()
    end

    function actions.stopPlayerActions()
        actions.stopTeleport()
        actions.stopSpectate()
    end

    function actions.toggleTeleport()
        if follow then
            actions.stopTeleport()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer then
            library:notify("Select another player first")
            return
        end

        local root, destination = liveRoot(localPlayer), liveRoot(target)
        if not root or not destination then
            library:notify("Both characters must be alive and loaded")
            return
        end
        actions.stopSpectate()
        teleportButton.Text = "Stop following"
        follow = runService.RenderStepped:Connect(function()
            if
                selectedPlayer ~= target
                or target.Parent ~= players
                or liveRoot(localPlayer) ~= root
                or liveRoot(target) ~= destination
            then
                actions.stopTeleport()
                return
            end
            root.CFrame = destination.CFrame
        end)
    end
end

local function refreshPlayers(exclude)
    if exclude then
        if selectedPlayer == exclude then
            actions.stopPlayerActions()
            selectedPlayer = nil
        end
        listRoles[exclude.UserId] = nil
        if playerRows[exclude] then
            playerRows[exclude]:Destroy()
        end
        playerRows[exclude] = nil
    end

    local count = 0
    for _, person in ipairs(players:GetPlayers()) do
        if person ~= exclude then
            count = count + 1
            if not playerRows[person] then
                local top = person.UserId == 1027452836 and 13 or 0
                local entry = make("TextButton", roster, person.Name, 0, 0, 236, 40 + top)
                actions.decorateRow(person,entry)
                entry.AutoButtonColor = false
                entry.BorderSizePixel = 1
                local gradient = Instance.new("UIGradient")
                gradient.Rotation = 90
                gradient.Color =
                    ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
                gradient.Parent = entry
                make("Frame", entry, "Accent", 0, 0, 3, 40 + top)
                entry.MouseEnter:Connect(function()
                    entry:SetAttribute("Hovered", true)
                    entry.BorderColor3 = Settings.menuaccent
                end)
                entry.MouseLeave:Connect(function()
                    entry:SetAttribute("Hovered", false)
                    if person ~= selectedPlayer then
                        entry.BorderColor3 = Color3.fromRGB(60, 60, 60)
                    end
                end)
                local userText = make("TextLabel", entry, "User", 8, 1 + top, 222, 19)
                local roleText = make("TextLabel", entry, "Role", 8, 20 + top, 92, 18)
                if person == localPlayer then
                    roleText.Size = UDim2.fromOffset(34,18)
                    local network = make("TextLabel", entry, "Network", 42, 20 + top, 155, 18)
                    network.BackgroundTransparency = 1
                    network.TextSize = 12
                    network.TextScaled = true
                    network.TextWrapped = false
                    local limit = Instance.new("UITextSizeConstraint",network)
                    limit.MinTextSize = 7
                    limit.MaxTextSize = 12
                    network.TextXAlignment = Enum.TextXAlignment.Right
                    network.TextColor3 = Color3.fromRGB(205,205,218)
                end
                for _, line in ipairs({ userText, roleText }) do
                    line.BackgroundTransparency = 1
                    line.TextTruncate = Enum.TextTruncate.AtEnd
                    line.TextXAlignment = Enum.TextXAlignment.Left
                    line.Font = Enum.Font.Code
                    line.TextStrokeTransparency = 0
                    line.TextSize = 13
                end
                entry.Activated:Connect(function()
                    if selectedPlayer ~= person then
                        actions.stopPlayerActions()
                    end
                    selectedPlayer = person
                    updateRows()
                end)
                playerRows[person] = entry
            end
        end
    end
    rebuildCandidates(playerRows)
    actions.filterRoster()
    updateRows()
end

local highlights = {}
local nameTags = {}

local markers = {}

local function discard(cache, person)
    local item = cache[person]
    if item then
        item:Destroy()
        cache[person] = nil
    end
end

local function removeMarker(person)
    local marker = markers[person]
    if not marker then
        return
    end
    if marker.box then
        marker.box:Destroy()
    end
    if marker.line then
        marker.line:Destroy()
    end
    markers[person] = nil
end

local function RemoveHighlight(person)
    discard(highlights, person)
    discard(nameTags, person)
    removeMarker(person)
end

local function ClearHighlights()
    for person in pairs(highlights) do
        discard(highlights, person)
    end
    for person in pairs(nameTags) do
        discard(nameTags, person)
    end
    for person in pairs(markers) do
        removeMarker(person)
    end
end

local function updateOutline(otherPlayer, character)
    local colour = roleColour(otherPlayer)
    local highlight = highlights[otherPlayer]

    if not highlight or highlight.Parent ~= character then
        discard(highlights, otherPlayer)

        highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.Adornee = character

        highlight.FillTransparency = 0.8
        highlight.OutlineTransparency = 0
        highlight.Parent = character

        highlights[otherPlayer] = highlight
    end

    local depth = Settings.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded
    if highlight.DepthMode ~= depth then
        highlight.DepthMode = depth
    end
    if highlight.FillColor ~= colour then
        highlight.FillColor = colour
    end
    if highlight.OutlineColor ~= colour then
        highlight.OutlineColor = colour
    end
end

local function updateName(otherPlayer, character)
    local head = character:FindFirstChild("Head")
    local nameTag = nameTags[otherPlayer]

    if nameTag and nameTag.Adornee ~= head then
        nameTag:Destroy()
        nameTags[otherPlayer] = nil
        nameTag = nil
    end
    if head and not nameTag then
        nameTag = Instance.new("BillboardGui")
        nameTag.Name = "PlayerNameTag"
        nameTag.Adornee = head
        nameTag.Size = UDim2.fromOffset(180, 25)
        nameTag.StudsOffset = Vector3.new(0, 2, 0)

        nameTag.MaxDistance = 0 -- Range is handled centrally in updatePerson.
        nameTag.Parent = head

        local tagText = Instance.new("TextLabel")

        tagText.Name = "NameLabel"
        tagText.Size = UDim2.fromScale(1, 1)
        tagText.BackgroundTransparency = 1
        tagText.TextStrokeTransparency = 0.2
        tagText.Font = Enum.Font.Code
        tagText.TextSize = 14
        tagText.Parent = nameTag

        nameTags[otherPlayer] = nameTag
    end
    if nameTag then
        if nameTag.AlwaysOnTop ~= Settings.ThroughWalls then
            nameTag.AlwaysOnTop = Settings.ThroughWalls
        end

        local nameLabel = nameTag:FindFirstChild("NameLabel")
        if nameLabel then
            local name = displayName(otherPlayer)
            if nameLabel.Text ~= name then
                nameLabel.Text = name
            end
            if nameLabel.TextColor3 ~= Settings.NameColour then
                nameLabel.TextColor3 = Settings.NameColour
            end
        end
    end
end

local function updateMarker(person, character, humanoid)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then
        removeMarker(person)
        return
    end
    local marker = markers[person] or {}
    markers[person] = marker
    marker.root = root
    marker.colour = roleColour(person)
    marker.visible = Settings.ThroughWalls
    local camera = workspace.CurrentCamera
    if not marker.visible and camera then
        local ignore = { character }
        if localPlayer.Character then
            table.insert(ignore, localPlayer.Character)
        end
        marker.visible = #camera:GetPartsObscuringTarget({ root.Position }, ignore) == 0
    end

    if Settings.SnapLines then
        marker.line = marker.line or newLine("PlayerSnapLine")
    elseif marker.line then
        marker.line:Destroy()
        marker.line = nil
    end

    if Settings.BoxESP then
        if not marker.box then
            local box = make("Frame", overlay, "PlayerBox", 0, 0, 0, 0)
            box.BackgroundTransparency = 1
            box.Visible = false
            marker.box = box
            marker.stroke = Instance.new("UIStroke")
            marker.stroke.Thickness = 1
            marker.stroke.Parent = box
        end
        marker.stroke.Color = marker.colour
        local head = character:FindFirstChild("Head")
        local leg = character:FindFirstChild("Left Leg")
        marker.top = head and (head.Position.Y - root.Position.Y + head.Size.Y / 2) or 2.5
        marker.bottom = root.Size.Y / 2 + humanoid.HipHeight + (leg and leg.Size.Y or 0)
        marker.width = math.max(root.Size.X, (marker.top + marker.bottom) * 0.6)
    elseif marker.box then
        marker.box:Destroy()
        marker.box, marker.stroke = nil, nil
    end
end

local function updatePerson(person)
    local character = person.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        RemoveHighlight(person)
        return
    end
    if Settings.ESPDistanceCheck then
        local camera = workspace.CurrentCamera
        local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
        if not camera or not root or not root:IsA("BasePart")
            or (root.Position - camera.CFrame.Position).Magnitude > Settings.ESPDistance then
            RemoveHighlight(person)
            return
        end
    end
    if Settings.ShowESP then
        updateOutline(person, character)
    else
        discard(highlights, person)
    end
    if Settings.NameESP then
        updateName(person, character)
    else
        discard(nameTags, person)
    end
    if Settings.SnapLines or Settings.BoxESP then
        updateMarker(person, character, humanoid)
    else
        removeMarker(person)
    end
end

local function renderMarkers()
    if not next(markers) then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    for person, marker in pairs(markers) do
        local root = marker.root
        local point, visible
        if camera and marker.visible and root.Parent and root.Parent == person.Character then
            point, visible = camera:WorldToViewportPoint(root.Position)
        end
        if marker.line then
            if visible and Settings.SnapLines then
                drawLine(marker.line, viewport.X / 2, viewport.Y, point, marker.colour)
            else
                marker.line.Visible = false
            end
        end
        local box = marker.box
        if box then
            if visible and Settings.BoxESP then
                local top =
                    camera:WorldToViewportPoint(root.Position + Vector3.new(0, marker.top, 0))
                local bottom =
                    camera:WorldToViewportPoint(root.Position - Vector3.new(0, marker.bottom, 0))
                local side = camera:WorldToViewportPoint(
                    root.Position + camera.CFrame.RightVector * marker.width
                )
                local width = math.abs(side.X - point.X)
                local height = math.abs(bottom.Y - top.Y)
                box.Visible = top.Z > 0 and bottom.Z > 0 and height >= 1 and width >= 1
                if box.Visible then
                    box.Position = UDim2.fromOffset(point.X - width / 2, math.min(top.Y, bottom.Y))
                    box.Size = UDim2.fromOffset(width, height)
                end
            else
                box.Visible = false
            end
        end
    end
end

local function matchesFilter(person)
    local filter = Settings.HighlightFilter
    local role = listRoles[person.UserId]
    if filter == "All" then
        return true
    end
    if filter == "Unassigned" then
        return role == nil
    end
    if filter == "None" then
        return false
    end
    return role == filter
end

local rowAccent, rowTarget, rowFriendly
local highlightTimer = 0

local function updateHighlights(delta)
    highlightTimer = highlightTimer + delta
    if highlightTimer < 0.1 then
        return
    end
    highlightTimer = 0
    if
        menu.Enabled
        and roster.Parent.Parent.Visible
        and (
            rowAccent ~= Settings.menuaccent
            or rowTarget ~= Settings.TargetColour
            or rowFriendly ~= Settings.FriendlyColour
        )
    then
        rowAccent, rowTarget, rowFriendly =
            Settings.menuaccent, Settings.TargetColour, Settings.FriendlyColour
        updateRows()
    end
    if not (Settings.ShowESP or Settings.NameESP or Settings.BoxESP or Settings.SnapLines) then
        if next(highlights) or next(nameTags) or next(markers) then
            ClearHighlights()
        end
        return
    end
    for person in pairs(playerRows) do
        if person ~= localPlayer and matchesFilter(person) then
            updatePerson(person)
        else
            RemoveHighlight(person)
        end
    end
end

local movementStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
    Enum.HumanoidStateType.GettingUp,
}
local activeHumanoid
local originalSpeed
local originalStates = {}

local function restoreMovement()
    local hum = activeHumanoid
    activeHumanoid = nil
    if hum and hum.Parent then
        hum.WalkSpeed = originalSpeed
        for state, enabled in pairs(originalStates) do
            hum:SetStateEnabled(state, enabled)
        end
    end
    originalStates = {}
end

function actions.updateSpeed()
    if not Settings.Speed_Enabled then
        if activeHumanoid then
            restoreMovement()
        end
        return
    end

    local character = localPlayer.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum ~= activeHumanoid then
        restoreMovement()
        if not hum then
            return
        end
        activeHumanoid = hum
        originalSpeed = hum.WalkSpeed
        for _, state in ipairs(movementStates) do
            originalStates[state] = hum:GetStateEnabled(state)
            hum:SetStateEnabled(state, false)
        end
    end
    if not hum then
        return
    end

    local speed = 16 * (Settings.SpeedMultiplier or 35)
    if hum.WalkSpeed ~= speed then
        hum.WalkSpeed = speed
    end
end

local flight, mount, flyingHumanoid, oldAutoRotate
local originalCollision = {}
local clipCharacter

local function stopFlight()
    if flight then
        flight:Destroy()
    end
    if mount then
        mount:Destroy()
    end
    if flyingHumanoid and flyingHumanoid.Parent then
        flyingHumanoid.AutoRotate = oldAutoRotate
    end
    flight, mount, flyingHumanoid = nil, nil, nil
end

local added, removed, includeAccessories

local function trackPart(part)
    if
        part:IsA("BasePart")
        and originalCollision[part] == nil
        and (includeAccessories or not part:FindFirstAncestorOfClass("Accessory"))
    then
        originalCollision[part] = part.CanCollide
    end
end

local function releasePart(part)
    local enabled = originalCollision[part]
    if enabled == nil then
        return
    end
    originalCollision[part] = nil
    if part.Parent and part.CanCollide ~= enabled then
        part.CanCollide = enabled
    end
end

local function restoreCollision()
    if added then
        added:Disconnect()
        added = nil
    end
    if removed then
        removed:Disconnect()
        removed = nil
    end
    for part in pairs(originalCollision) do
        releasePart(part)
    end
    clipCharacter = nil
end

local function updatePhysics()
    if not Settings.Noclip and not Settings.Fly and not clipCharacter and not flight then
        return
    end

    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local alive = hum and hum.Health > 0
    if
        clipCharacter
        and (
            not Settings.Noclip
            or clipCharacter ~= char
            or not alive
            or includeAccessories ~= Settings.IncludeAccessories
        )
    then
        restoreCollision()
    end
    if Settings.Noclip and alive then
        if not clipCharacter then
            clipCharacter, includeAccessories = char, Settings.IncludeAccessories
            added = char.DescendantAdded:Connect(trackPart)
            removed = char.DescendantRemoving:Connect(releasePart)
            for _, part in ipairs(char:GetDescendants()) do
                trackPart(part)
            end
        end
        for part in pairs(originalCollision) do
            if part.CanCollide then
                part.CanCollide = false
            end
        end
    end
    if not Settings.Fly then
        if flight then
            stopFlight()
        end
        return
    end

    local root = alive and char:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera or hum.Sit then
        if flight then
            stopFlight()
        end
        return
    end
    if not flight or flight.Parent ~= root or flyingHumanoid ~= hum then
        stopFlight()
        flyingHumanoid = hum
        oldAutoRotate = hum.AutoRotate
        hum.AutoRotate = false
        mount = Instance.new("Attachment")
        mount.Parent = root
        flight = Instance.new("LinearVelocity")
        flight.Attachment0 = mount
        flight.RelativeTo = Enum.ActuatorRelativeTo.World
        flight.ForceLimitsEnabled = false
        flight.Parent = root
    end

    local direction = Vector3.zero
    if not inputService:GetFocusedTextBox() and not listening then
        local function axis(positive, negative)
            return (inputService:IsKeyDown(positive) and 1 or 0)
                - (inputService:IsKeyDown(negative) and 1 or 0)
        end
        direction = camera.CFrame.LookVector * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + camera.CFrame.RightVector * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + Vector3.yAxis * axis(Enum.KeyCode.Space, Enum.KeyCode.LeftControl)
    end
    if direction.Magnitude > 1 then
        direction = direction.Unit
    end
    flight.VectorVelocity = direction * Settings.FlySpeed
end

local function applyBinding(entry)
    local active = entry.mode == "Always" or (entry.armed and (entry.mode ~= "Hold" or entry.held))
    entry.apply(active == true)
    entry.draw()
end

local function setMode(entry, mode)
    entry.mode = mode
    entry.held = false
    entry.armed = mode ~= "Toggle"
    applyBinding(entry)
end

local function releaseHeld(exceptEntry)
    for _, entry in pairs(bindings) do
        if entry.held and entry ~= exceptEntry then
            entry.held = false
            applyBinding(entry)
        end
    end
end

-- Colour panels share one open state. Mouse coordinates match the menu's GUI inset.
do
    local active, opener
    local function contains(item)
        local p, size = item.AbsolutePosition, item.AbsoluteSize
        return mouse.X >= p.X and mouse.X < p.X + size.X
            and mouse.Y >= p.Y and mouse.Y < p.Y + size.Y
    end
    function actions.dismissColour()
        if active then active.Visible = false end
        active, opener = nil, nil
        library.colorpicking = false
    end
    function actions.toggleColour(panel, button)
        local closing = active == panel and panel.Visible
        actions.dismissColour()
        for _, other in ipairs(library.toInvis) do other.Visible = false end
        if closing then return end
        active, opener = panel, button
        panel.Visible = true
    end
    connect(inputService.InputBegan, function(input)
        if not active then return end
        local kind = input.UserInputType
        if input.KeyCode == Enum.KeyCode.Escape or
            ((kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2)
            and not contains(active) and not contains(opener)) then
            actions.dismissColour()
        end
    end)
    function actions.bindColour(panel, strip, square, flag, update)
        panel.Visible = false
        panel.Active = true
        strip.Active, square.Active = true, true
        local lastHue = 0
        local function sync()
            local h,s,v = flags[flag]:ToHSV()
            if s > 0 and v > 0 then lastHue = h end
            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
            return s,v
        end
        panel:GetPropertyChangedSignal("Visible"):Connect(function()
            if panel.Visible then sync()
            elseif active == panel then actions.dismissColour() end
        end)
        local function bind(control)
            control.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    or active ~= panel or library.colorpicking then return end
                local s,v = sync()
                library.colorpicking = true
                local oldX, oldY
                repeat
                    local x,y = mouse.X, mouse.Y
                    if oldX ~= x or oldY ~= y then
                        oldX, oldY = x,y
                        local p, size = control.AbsolutePosition, control.AbsoluteSize
                        local vertical = math.clamp((y - p.Y) / math.max(1,size.Y), 0, 1)
                        if control == strip then
                            lastHue = vertical
                            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
                        else
                            s = math.clamp((x - p.X) / math.max(1,size.X), 0, 1)
                            v = 1 - vertical
                        end
                        update(Color3.fromHSV(lastHue,s,v))
                    end
                    runService.RenderStepped:Wait()
                until active ~= panel or not panel.Visible or not menu.Enabled or not windowActive
                    or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                if active == panel then library.colorpicking = false end
            end)
        end
        bind(strip)
        bind(square)
    end
end

-- Only the title strip moves the popup. Keep its controls and close button independent.
do
    local pointer, start, origin
    function actions.placePopup(x,y)
        local bounds = blocker.AbsoluteSize
        popup.Position = UDim2.fromOffset(
            math.clamp(x,0,math.max(0,bounds.X-popup.Size.X.Offset)),
            math.clamp(y,0,math.max(0,bounds.Y-popup.Size.Y.Offset)))
    end
    local function clampPopup()
        if blocker.Visible then actions.placePopup(popup.Position.X.Offset,popup.Position.Y.Offset) end
    end
    popupTitle.Active = true
    popupTitle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pointer, start, origin = input, input.Position, popup.Position
        end
    end)
    connect(inputService.InputChanged,function(input)
        if not pointer or not blocker.Visible or not menu.Enabled then return end
        if input == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            actions.placePopup(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
        end
    end)
    connect(inputService.InputEnded,function(input)
        if input == pointer then pointer = nil end
    end)
    local function stop() pointer = nil end
    connect(inputService.WindowFocusReleased,stop)
    connect(blocker:GetPropertyChangedSignal("Visible"),stop)
    connect(blocker:GetPropertyChangedSignal("AbsoluteSize"),clampPopup)
    connect(popup:GetPropertyChangedSignal("Size"),clampPopup)
end

function actions.closePopup()
    currentPopup, listening = nil, nil
    blocker.Visible = false
end

local function popupButton(parent, title, x, y, width, selected, callback)
    local surface = make("Frame", parent, selected and "Selected" or "Button", x, y + 3, width, 19)
    surface.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(35, 35, 35)
    surface.BorderSizePixel = 2
    surface.BorderColor3 = Color3.new(0, 0, 0)
    local gradient = Instance.new("UIGradient", surface)
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
    local item = make("TextButton", surface, "Choice", 0, 0, width, 19)
    item.BackgroundTransparency = 1
    item.AutoButtonColor = false
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextStrokeTransparency = 0
    local edge = Instance.new("UIStroke", item)
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    edge.Color = Color3.fromRGB(60, 60, 60)
    item.MouseEnter:Connect(function() edge.Color = library.libColor end)
    item.MouseLeave:Connect(function() edge.Color = Color3.fromRGB(60, 60, 60) end)
    item.Text = title
    item.TextSize = 13
    item.Activated:Connect(callback)
    return item
end

-- The override affects only the cursor line. Reset restores the shared target colour.
local function addLineColourPicker(y)
    local row = make("TextButton", popup, "LineColour", 10, y, 240, 22)
    row.Text = "Colour"
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.BackgroundTransparency = 1
    row.TextSize = 13
    local swatch = make("Frame", row, "Swatch", 214, 6, 20, 10)
    swatch.BorderSizePixel = 2
    swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    row.MouseEnter:Connect(function()
        swatch.BorderColor3 = library.libColor
    end)
    row.MouseLeave:Connect(function()
        swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    end)

    -- Match the Colours tab's compact panel, textures and dimensions.
    local panel = make("Frame", popup, "LinePicker", 10, y + 26, 137, 128)
    panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    panel.BorderSizePixel = 1
    panel.BorderColor3 = Color3.fromRGB(60, 60, 60)
    local title = make("TextButton", panel, "Title", 4, 2, 129, 15)
    title.Text = "Target Snap Line"
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SourceSans
    title.TextColor3 = Color3.fromRGB(120, 120, 120)
    title.TextStrokeTransparency = 0
    local function surface(name, x, width, asset)
        local frame = make("Frame", panel, name .. "Border", x, 22, width, 100)
        frame.BorderSizePixel = 2
        frame.BorderColor3 = Color3.fromRGB(60, 60, 60)
        local image = make("ImageButton", frame, name, 0, 0, width, 100)
        image.Image = "rbxassetid://" .. asset
        image.AutoButtonColor = false
        image.BorderSizePixel = 1
        image.BorderColor3 = Color3.new(0, 0, 0)
        return image
    end
    local square = surface("SaturationValue", 5, 100, "2615689005")
    local strip = surface("Hue", 111, 20, "2615692420")
    local field = make("TextBox", popup, "LineHex", 156, y + 48, 94, 25)
    field.Font = Enum.Font.Code
    field.TextColor3 = Color3.new(1, 1, 1)
    field.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    field.TextSize = 13
    field.BorderSizePixel = 1
    field.BorderColor3 = Color3.fromRGB(60, 60, 60)
    field.ClearTextOnFocus = false
    local h, s, v
    local function paint()
        square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        local active = Settings.TargetLineColour or Settings.TargetColour
        swatch.BackgroundColor3 = active
        field.Text = "#" .. active:ToHex():upper()
    end
    local function selectColour(colour)
        Settings.TargetLineColour = colour
        h, s, v = (colour or Settings.TargetColour):ToHSV()
        paint()
    end
    selectColour(Settings.TargetLineColour)
    field.FocusLost:Connect(function()
        local hex = field.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        if not hex then
            paint()
            library:notify("Enter a six-digit colour such as #8855E8")
        elseif
            hex:upper() ~= (Settings.TargetLineColour or Settings.TargetColour):ToHex():upper()
        then
            selectColour(Color3.fromHex(hex))
        else
            paint()
        end
    end)
    local reset = popupButton(popup, "Reset", 156, y + 80, 94, false, function()
        selectColour(nil)
    end)
    local function toggle()
        panel.Visible = not panel.Visible
        field.Visible = panel.Visible
        reset.Parent.Visible = panel.Visible
        popup.Size = UDim2.fromOffset(260, y + (panel.Visible and 166 or 32))
    end
    row.Activated:Connect(toggle)
    title.Activated:Connect(toggle)

    -- Sample only during a drag. Keep hue even when saturation or brightness is zero.
    local function bindDrag(control)
        control.MouseButton1Down:Connect(function()
            repeat
                local origin, size = control.AbsolutePosition, control.AbsoluteSize
                local vertical = math.clamp((mouse.Y - origin.Y) / size.Y, 0, 1)
                if control == strip then
                    h = vertical
                else
                    s = math.clamp((mouse.X - origin.X) / size.X, 0, 1)
                    v = 1 - vertical
                end
                Settings.TargetLineColour = Color3.fromHSV(h, s, v)
                paint()
                runService.RenderStepped:Wait()
            until not panel.Parent
                or not panel.Visible
                or not blocker.Visible
                or not windowActive
                or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
    end
    bindDrag(square)
    bindDrag(strip)
    return y + 160
end

function actions.openPopup(id)
    local entry = bindings[id]
    if not entry then
        return
    end
    if not currentPopup then
        actions.dismissColour()
        for _, panel in ipairs(library.toInvis) do
            panel.Visible = false
        end
        releaseHeld(bindings.Enabled)
        popup.Position = UDim2.fromOffset(mouse.X + 6, mouse.Y + 6)
    end
    currentPopup, listening = id, nil
    blocker.Visible = true
    for _, child in ipairs(popup:GetChildren()) do
        if child:IsA("GuiObject") and child ~= popupTitle and child ~= popupAccent then
            child:Destroy()
        end
    end
    popupTitle.Text = entry.title

    local function redraw()
        actions.openPopup(id)
    end
    popupButton(popup, "×", 225, 7, 25, false, actions.closePopup)
    for i, mode in ipairs({ "Toggle", "Hold", "Always" }) do
        popupButton(popup, mode, 10 + (i - 1) * 82, 40, 76, entry.mode == mode, function()
            setMode(entry, mode)
            redraw()
        end)
    end

    local keyButton
    keyButton = popupButton(popup, "Bind   " .. keyName(entry.key), 10, 72, 156, false, function()
        listening = id
        keyButton.Text = "Press a key…"
    end)
    popupButton(popup, "Clear", 172, 72, 78, false, function()
        entry.key = nil
        entry.held = false
        applyBinding(entry)
        redraw()
    end)
    local y = 104

    local function choice(title, callback, active)
        popupButton(popup, title, 10, y, 240, active, function()
            callback()
            redraw()
        end)
        y = y + 30
    end

    local function adjust(title, flag, step, minimum, maximum)
        local function change(amount)
            local value = math.clamp(flags[flag] + amount, minimum, maximum)
            findOption(flag).changeState(value)
            redraw()
        end
        popupButton(popup, "−", 10, y, 32, false, function()
            change(-step)
        end)
        local valueLabel = make("TextLabel", popup, "Value", 46, y, 168, 25)
        valueLabel.BackgroundTransparency = 1
        valueLabel.TextStrokeTransparency = 0
        valueLabel.TextSize = 13
        valueLabel.Text = title .. "  " .. tostring(flags[flag])
        popupButton(popup, "+", 218, y, 32, false, function()
            change(step)
        end)
        y = y + 30
    end
    if id == "TargetLine" then
        y = addLineColourPicker(y)
    elseif id == "ShowESP" then
        choice("Through walls  " .. (Settings.ThroughWalls and "ON" or "OFF"), function()
            Settings.ThroughWalls = not Settings.ThroughWalls
        end, Settings.ThroughWalls)
        for _, filter in ipairs({ "All", "Target", "Friendly", "Unassigned", "None" }) do
            local title = ({
                All = "All players",
                Target = "Only targets",
                Friendly = "Only friendlies",
                Unassigned = "Unassigned only",
                None = "None · hide all",
            })[filter]
            choice(title, function()
                Settings.HighlightFilter = filter
            end, Settings.HighlightFilter == filter)
        end
    elseif id == "Fly" then
        adjust("Flight speed", "FlySpeed", 5, 5, 200)
        local guide = make("TextLabel", popup, "Help", 10, y, 240, 24)
        guide.BackgroundTransparency = 1
        guide.TextStrokeTransparency = 0
        guide.Text = "WASD   Space ↑   Left Ctrl ↓"
        guide.TextSize = 12
        y = y + 28
    elseif id == "Noclip" then
        choice(
            "Include accessories  " .. (Settings.IncludeAccessories and "ON" or "OFF"),
            function()
                Settings.IncludeAccessories = not Settings.IncludeAccessories
            end,
            Settings.IncludeAccessories
        )
    elseif id == "Speed_Enabled" then
        adjust("Multiplier", "SpeedMultiplier", 1, 1, 35)
    elseif id == "Enabled" then
        for i, mode in ipairs({ "Camlock", "Mouse aim" }) do
            popupButton(
                popup,
                mode,
                10 + (i - 1) * 123,
                y,
                117,
                Settings.LockMode == mode,
                function()
                    Settings.LockMode = mode

                    redraw()
                end
            )
        end
        y = y + 30
        choice("Aim part   " .. Settings.AimPart, function()
            findOption("AimPart").changeState(
                Settings.AimPart == "Head" and "HumanoidRootPart" or "Head"
            )
        end)
    end
    popup.Size = UDim2.fromOffset(260, y + 6)
    actions.placePopup(popup.Position.X.Offset, popup.Position.Y.Offset)
end

local function inputKey(input)
    if
        input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
    then
        return input.UserInputType
    end
    if input.KeyCode ~= Enum.KeyCode.Unknown then
        return input.KeyCode
    end
    return nil
end

local function handleBinding(input, processed)
    local key = inputKey(input)
    if key == Enum.KeyCode.Escape and currentPopup then
        actions.closePopup()
        return
    end
    if not key or inputService:GetFocusedTextBox() then
        return
    end
    if listening then
        local id = listening
        if
            table.find({
                Enum.KeyCode.F4,
                Enum.KeyCode.F5,
                Enum.KeyCode.F6,
                Enum.KeyCode.Insert,
                Enum.KeyCode.Home,
                Enum.KeyCode.RightShift,
            }, key)
        then
            library:notify("Menu key is reserved")
            actions.openPopup(id)
            return
        end
        for otherId, entry in pairs(bindings) do
            if otherId ~= id and entry.key == key then
                library:notify("Already bound to " .. entry.title)
                actions.openPopup(id)
                return
            end
        end
        bindings[id].key = key
        bindings[id].draw()
        actions.openPopup(id)
        return
    end
    if processed or currentPopup or key == Settings.MenuKey then
        return
    end
    if key == Enum.KeyCode.RightShift and Settings.LockMode == "Mouse aim" then
        local entry = bindings.Enabled
        local option = findOption("Enabled")
        if option then
            option.changeState(not entry.armed)
        end
        return
    end
    if
        menu.Enabled
        and (key == Enum.UserInputType.MouseButton2 or key == Enum.UserInputType.MouseButton3)
    then
        local origin, size = menuFrame.AbsolutePosition, menuFrame.AbsoluteSize
        if
            mouse.X >= origin.X
            and mouse.X <= origin.X + size.X
            and mouse.Y >= origin.Y
            and mouse.Y <= origin.Y + size.Y
        then
            return
        end
    end
    for _, entry in pairs(bindings) do
        if entry.key == key then
            if entry.mode == "Hold" then
                entry.held = true
            elseif entry.mode == "Toggle" then
                entry.armed = not entry.armed
            end
            applyBinding(entry)
        end
    end
end

local function endBinding(input)
    local key = inputKey(input)
    if not key then
        return
    end
    for _, entry in pairs(bindings) do
        if entry.key == key and entry.held then
            entry.held = false
            applyBinding(entry)
        end
    end
end


local keyNames = {
    [Enum.KeyCode.LeftAlt] = "LALT",
    [Enum.KeyCode.RightAlt] = "RALT",
    [Enum.KeyCode.LeftControl] = "LCTRL",
    [Enum.KeyCode.RightControl] = "RCTRL",
    [Enum.KeyCode.LeftShift] = "LSHIFT",
    [Enum.KeyCode.RightShift] = "RSHIFT",
    [Enum.KeyCode.Underscore] = "_",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Question] = "?",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}

-- Tabs
function library:addTab(name)
    local newTab = pageTemplate:Clone()
    local newButton = buttonTemplate:Clone()

    table.insert(library.tabs, newTab)
    newTab.Parent = tabholder
    newTab.Visible = false

    table.insert(library.tabbuttons, newButton)
    newButton.Parent = tabviewer
    newButton.Modal = true
    newButton.Visible = true
    newButton.LayoutOrder = #library.tabbuttons
    newButton.Index.Text = string.format("%02d", newButton.LayoutOrder)
    newButton.Caption.Text = name == "Keybinds" and "KEYS" or string.upper(name)
    local sections = ({
        Combat = {"Selection", "Character"}, Visuals = {"Highlights", "Colours"},
        Options = {"Configs", "Interface"}, Keybinds = {"Shortcuts", "Status"},
        Players = {"Roster", "Actions"},
    })[name]
    local function selectSide(side)
        actions.dismissColour()
        for _, panel in ipairs({"left","right"}) do
            local active = panel == side
            newTab[panel].Visible = active
            local btn = newTab[panel .. "Switch"]
            btn.BackgroundTransparency = active and 0 or 1
            btn.TextColor3 = active and Color3.new(1,1,1) or Color3.fromRGB(177,176,167)
            btn.element.Visible = active
        end
    end
    for n,side in ipairs({"left","right"}) do
        local btn = make("TextButton",newTab,side.."Switch",(n-1)*124,0,122,32)
        btn.BackgroundColor3 = Color3.fromRGB(59,59,55)
        btn.Text = sections[n]
        btn.Font = Enum.Font.Code
        make("Frame",btn,"element",0,30,122,2).BackgroundColor3 = library.libColor
        btn.MouseButton1Click:Connect(function() selectSide(side) end)
    end
    selectSide(name == "Options" and "right" or "left")
    local function paint()
        local active = newButton.element.Visible
        newButton.BackgroundTransparency = active and 0 or 0.68
        newButton.Caption.TextColor3 = active and Color3.new(1,1,1) or Color3.fromRGB(184,184,181)
        newButton.Index.TextColor3 = active and library.libColor or Color3.fromRGB(145,145,140)
    end
    newButton.element.BackgroundColor3 = library.libColor
    newButton.element:GetPropertyChangedSignal("Visible"):Connect(paint)
    newButton.MouseEnter:Connect(function()
        if not newButton.element.Visible then newButton.BackgroundTransparency = 0.48 end
    end)
    newButton.MouseLeave:Connect(paint)
    paint()
    newButton.MouseButton1Click:Connect(function()
        for _, v in next, library.tabs do
            v.Visible = v == newTab
        end
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
        for _, v in next, library.tabbuttons do
            local state = v == newButton
            v.element.Visible = state
            v.Index.TextColor3 = state and library.libColor or Color3.fromRGB(145,145,140)
        end
    end)

    local tab = {}
    local groupCount = 0
    local jigCount = 0
    local topStuff = 2000

    function tab:createGroup(pos, groupname)
        local groupbox = Instance.new("Frame")
        local grouper = Instance.new("Frame")
        local UIListLayout = Instance.new("UIListLayout")
        local element = Instance.new("Frame")
        local title = Instance.new("TextLabel")
        local backframe = Instance.new("Frame")

        groupCount = groupCount - 1

        groupbox.Parent = newTab[pos]
        groupbox.BackgroundColor3 = Color3.fromRGB(45, 45, 42)
        groupbox.BorderColor3 = Color3.fromRGB(69, 69, 64)
        groupbox.BorderSizePixel = 0
        groupbox.BackgroundTransparency = 1
        groupbox.Size = UDim2.fromOffset(246, 36)
        groupbox.ZIndex = 100 + groupCount
        groupbox.LayoutOrder = -groupCount

        grouper.Parent = groupbox
        grouper.BackgroundTransparency = 1
        grouper.Position = UDim2.fromOffset(6, 30)
        grouper.Size = UDim2.new(1, -12, 1, -36)
        grouper.ZIndex = 2
        UIListLayout.Parent = grouper
        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

        backframe.Parent = groupbox
        backframe.BackgroundColor3 = Color3.fromRGB(57, 57, 53)
        backframe.BorderSizePixel = 0
        backframe.Size = UDim2.new(1, 0, 0, 28)
        element.Name = "element"
        element.Parent = backframe
        element.BackgroundColor3 = library.libColor
        element.BorderSizePixel = 0
        element.Position = UDim2.fromOffset(12, 11)
        element.Size = UDim2.fromOffset(7, 7)
        title.Parent = backframe
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(26, 0)
        title.Size = UDim2.new(1, -32, 1, 0)
        title.Font = Enum.Font.Code
        title.Text = string.upper(groupname or "")
        title.TextColor3 = Color3.fromRGB(238, 238, 246)
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left

        local group = {}

        function group:addToggle(args)
            if not args.flag and args.text then
                args.flag = args.text
            end
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on recent toggle")
                return nil
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            local toggleframe = Instance.new("Frame")
            local tobble = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            jigCount = jigCount - 1
            library.multiZindex = library.multiZindex - 1

            toggleframe.Name = "toggleframe"
            toggleframe.Parent = grouper
            toggleframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            toggleframe.BackgroundTransparency = 1
            toggleframe.BorderSizePixel = 0
            toggleframe.Size = UDim2.new(1, 0, 0, 24)
            toggleframe.ZIndex = library.multiZindex

            tobble.Name = "tobble"
            tobble.Parent = toggleframe
            tobble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            tobble.BorderColor3 = Color3.fromRGB(0, 0, 0)
            tobble.BorderSizePixel = 1
            tobble.Position = UDim2.new(0.0299999993, 0, 0.272000015, 0)
            tobble.Size = UDim2.new(0, 10, 0, 10)

            mid.Name = "mid"
            mid.Parent = tobble
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(85, 84, 79)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(0, 10, 0, 10)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(0, 10, 0, 10)

            text.Name = "text"
            text.Parent = toggleframe
            text.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0, 26, 0, 0)
            text.Size = UDim2.new(1, -76, 1, 0)
            text.TextTruncate = Enum.TextTruncate.AtEnd
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(155, 155, 155)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = toggleframe
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            tobble.Visible = false
            local indicator = make("TextLabel",toggleframe,"Check",0,0,32,24)
            indicator.Font = Enum.Font.Code
            indicator.BackgroundTransparency = 1
            text.Position = UDim2.fromOffset(34,0)
            text.Size = UDim2.new(1,-86,1,0)
            text.Font = Enum.Font.Code
            local rule = make("Frame", toggleframe, "Rule", 0,23,234,1)
            rule.BackgroundColor3 = Color3.fromRGB(53,53,49)
            if args.disabled then
                button.Visible = false
                text.TextColor3 = library.disabledcolor
                text.Text = args.text
                return nil
            end

            local id = args.flag
            local entry = {
                title = args.text or id,
                key = defaultKeys[id],
                mode = id == "Enabled" and "Hold" or "Toggle",
                armed = flags[id] == true,
                held = false,
            }
            bindings[id] = entry
            local badge = make("TextLabel", toggleframe, "Binding", 182, 2, 46, 20)
            badge.BackgroundTransparency = 1
            badge.TextXAlignment = Enum.TextXAlignment.Right
            badge.TextSize = 11
            badge.TextTruncate = Enum.TextTruncate.AtEnd
            badge.ZIndex = 2

            function entry.draw()
                local selected = entry.armed or entry.mode == "Always"
                indicator.Text = selected and "[X]" or "[ ]"
                indicator.TextColor3 = selected and library.libColor or Color3.fromRGB(163,163,155)
                front.Name = selected and "accent" or "back"
                front.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(36, 36, 34)
                text.TextColor3 = selected and Color3.fromRGB(244, 244, 244)
                    or Color3.fromRGB(206, 205, 198)
                badge.TextColor3 = flags[id] and library.libColor or Color3.fromRGB(160, 160, 170)
                badge.Text = entry.mode == "Always" and "Always"
                    or (entry.key and keyName(entry.key) or "···")
                if keyLabels[id] then
                    keyLabels[id].Text = entry.title .. "  " .. badge.Text
                end
            end

            function entry.apply(value)
                library.flags[id] = value
                if args.callback then
                    args.callback(value)
                end
            end

            local function setToggle(value)
                if entry.mode == "Always" and not value then
                    entry.mode = "Toggle"
                end
                entry.armed = value == true
                applyBinding(entry)
            end
            button.MouseButton1Click:Connect(function()
                setToggle(not entry.armed)
            end)
            button.MouseButton2Click:Connect(function()
                actions.openPopup(id)
            end)
            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)
            library.options[id] = {
                type = "toggle",
                changeState = setToggle,
                skipflag = args.skipflag,
                oldargs = args,
            }
            applyBinding(entry)
            local toggle = {}

            function toggle:addKeybind(controlArgs)
                if not controlArgs.flag then
                    warn(
                        "⚠️ incorrect arguments ⚠️ - missing controlArgs on toggle:keybind"
                    )
                    return
                end

                local waitingForKey = false

                local keybind = Instance.new("Frame")
                local keyButton = Instance.new("TextButton")

                keybind.Parent = toggleframe
                keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                keybind.BackgroundTransparency = 1
                keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
                keybind.BorderSizePixel = 0
                keybind.Position = UDim2.new(0.720000029, 4, 0.272000015, 0)
                keybind.Size = UDim2.new(0, 51, 0, 10)

                keyButton.Parent = keybind
                keyButton.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
                keyButton.BackgroundTransparency = 1
                keyButton.BorderSizePixel = 0
                keyButton.Position = UDim2.new(-0.270902753, 0, 0, 0)
                keyButton.Size = UDim2.new(1.27090275, 0, 1, 0)
                keyButton.Font = Enum.Font.BuilderSansBold
                keyButton.Text = ""
                keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                keyButton.TextSize = 14
                keyButton.TextStrokeTransparency = 1
                keyButton.TextXAlignment = Enum.TextXAlignment.Right

                local function updateValue(val)
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = val
                    keyButton.Text = keyNames[val] or val.Name
                end
                connect(inputService.InputBegan, function(input)
                    local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                        or input.KeyCode
                    if waitingForKey then
                        if not table.find(library.blacklisted, key) then
                            waitingForKey = false
                            library.flags[controlArgs.flag] = key
                            keyButton.Text = keyNames[key] or key.Name
                            keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                        end
                    end
                    if
                        not waitingForKey
                        and key == library.flags[controlArgs.flag]
                        and controlArgs.callback
                    then
                        controlArgs.callback()
                    end
                end)

                keyButton.MouseButton1Click:Connect(function()
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                    keyButton.Text = "--"
                    keyButton.TextColor3 = library.libColor
                    waitingForKey = true
                end)

                library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                library.options[controlArgs.flag] = {
                    type = "keybind",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.key or Enum.KeyCode.Unknown)
            end

            function toggle:addColorpicker(controlArgs)
                if not controlArgs.flag and controlArgs.text then
                    controlArgs.flag = controlArgs.text
                end
                if not controlArgs.flag then
                    warn("⚠️ incorrect arguments ⚠️")
                    return
                end

                local colorpicker = Instance.new("Frame")
                local pickerMid = Instance.new("Frame")
                local pickerFront = Instance.new("Frame")
                local button2 = Instance.new("TextButton")
                local colorFrame = Instance.new("Frame")
                local colorFrame_2 = Instance.new("Frame")
                local hueframe = Instance.new("Frame")
                local main = Instance.new("Frame")
                local hue = Instance.new("ImageLabel")
                local pickerframe = Instance.new("Frame")
                local main_2 = Instance.new("Frame")
                local picker = Instance.new("ImageLabel")
                local clr = Instance.new("Frame")
                local copy = Instance.new("TextButton")

                library.multiZindex = library.multiZindex - 1
                jigCount = jigCount - 1
                topStuff = topStuff - 1 --controlArgs.second

                colorpicker.Parent = toggleframe
                if controlArgs.inline then
                    -- Keep the key badge and toggle hit area clear of the colour swatch.
                    badge.Position = UDim2.new(1, -89, 0, 2)
                    button.Size = UDim2.new(1, -38, 1, 0)
                    colorpicker.ZIndex = 3
                    colorFrame.ZIndex = 4
                end
                colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorpicker.BorderSizePixel = 3
                colorpicker.Position = controlArgs.second
                        and UDim2.new(0.720000029, 4, 0.272000015, 0)
                    or UDim2.new(0.860000014, 4, 0.272000015, 0)
                if controlArgs.inline then
                    colorpicker.Position = UDim2.new(1, -33, 0, 7)
                end
                colorpicker.Size = UDim2.new(0, 20, 0, 10)

                pickerMid.Name = "mid"
                pickerMid.Parent = colorpicker
                pickerMid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
                pickerMid.BorderColor3 = Color3.fromRGB(85, 84, 79)
                pickerMid.BorderSizePixel = 2
                pickerMid.Size = UDim2.new(1, 0, 1, 0)

                pickerFront.Name = "front"
                pickerFront.Parent = pickerMid
                pickerFront.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
                pickerFront.BorderColor3 = Color3.fromRGB(0, 0, 0)
                pickerFront.Size = UDim2.new(1, 0, 1, 0)

                button2.Name = "button2"
                button2.Parent = pickerFront
                button2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                button2.BackgroundTransparency = 1
                button2.Size = UDim2.new(1, 0, 1, 0)
                button2.Text = ""
                button2.Font = Enum.Font.SourceSans
                button2.TextColor3 = Color3.fromRGB(0, 0, 0)
                button2.TextSize = 14

                colorFrame.Name = "colorFrame"
                colorFrame.Parent = toggleframe
                colorFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
                colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorFrame.BorderSizePixel = 2
                colorFrame.Position = UDim2.new(0.101092957, 0, 0.75, 0)
                if controlArgs.inline then colorFrame.Position = UDim2.fromOffset(20, 21) end
                colorFrame.Size = UDim2.new(0, 137, 0, 128)

                colorFrame_2.Name = "colorFrame"
                colorFrame_2.Parent = colorFrame
                colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                colorFrame_2.BorderColor3 = Color3.fromRGB(85, 84, 79)
                colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

                hueframe.Name = "hueframe"
                hueframe.Parent = colorFrame_2
                hueframe.Parent = colorFrame_2
                hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                hueframe.BorderColor3 = Color3.fromRGB(85, 84, 79)
                hueframe.BorderSizePixel = 2
                hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
                hueframe.Size = UDim2.new(0, 100, 0, 100)

                main.Name = "main"
                main.Parent = hueframe
                main.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
                main.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main.Size = UDim2.new(0, 100, 0, 100)
                main.ZIndex = 6

                picker.Name = "picker"
                picker.Parent = main
                picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
                picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                picker.BorderSizePixel = 0
                picker.Size = UDim2.new(0, 100, 0, 100)
                picker.ZIndex = 104
                picker.Image = "rbxassetid://2615689005"

                pickerframe.Name = "pickerframe"
                pickerframe.Parent = colorFrame
                pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                pickerframe.BorderColor3 = Color3.fromRGB(85, 84, 79)
                pickerframe.BorderSizePixel = 2
                pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
                pickerframe.Size = UDim2.new(0, 20, 0, 100)

                main_2.Name = "main"
                main_2.Parent = pickerframe
                main_2.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
                main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main_2.Size = UDim2.new(0, 20, 0, 100)
                main_2.ZIndex = 6

                hue.Name = "hue"
                hue.Parent = main_2
                hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
                hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                hue.BorderSizePixel = 0
                hue.Size = UDim2.new(0, 20, 0, 100)
                hue.ZIndex = 104
                hue.Image = "rbxassetid://2615692420"

                clr.Name = "clr"
                clr.Parent = colorFrame
                clr.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
                clr.BackgroundTransparency = 1
                clr.BorderColor3 = Color3.fromRGB(85, 84, 79)
                clr.BorderSizePixel = 2
                clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
                clr.Size = UDim2.new(0, 129, 0, 14)
                clr.ZIndex = 5

                copy.Name = "copy"
                copy.Parent = clr
                copy.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
                copy.BackgroundTransparency = 1
                copy.BorderSizePixel = 0
                copy.Size = UDim2.new(0, 129, 0, 14)
                copy.ZIndex = 5
                copy.Font = Enum.Font.SourceSans
                copy.Text = controlArgs.text or controlArgs.flag
                copy.TextColor3 = Color3.fromRGB(100, 100, 100)
                copy.TextSize = 14
                copy.TextStrokeTransparency = 1

                copy.MouseButton1Click:Connect(
                    function() -- "  "..controlArgs.text or "  "..controlArgs.flag
                        actions.dismissColour()
                    end
                )

                button2.MouseButton1Click:Connect(function()
                    actions.toggleColour(colorFrame, button2)
                    pickerMid.BorderColor3 = Color3.fromRGB(85, 84, 79)
                end)

                button2.MouseEnter:Connect(function()
                    pickerMid.BorderColor3 = library.libColor
                end)
                button2.MouseLeave:Connect(function()
                    pickerMid.BorderColor3 = Color3.fromRGB(85, 84, 79)
                end)

                local function updateValue(value, fakevalue)
                    if typeof(value) == "table" then
                        value = fakevalue
                    end
                    library.flags[controlArgs.flag] = value
                    pickerFront.BackgroundColor3 = value
                    if controlArgs.callback then
                        controlArgs.callback(value)
                    end
                end

                actions.bindColour(colorFrame, hue, picker, controlArgs.flag, updateValue)
                table.insert(library.toInvis, colorFrame)
                library.flags[controlArgs.flag] = Color3.new(1, 1, 1)
                library.options[controlArgs.flag] = {
                    type = "colorpicker",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.color or Color3.new(1, 1, 1))
            end
            return toggle
        end

        -- Buttons
        function group:addButton(args)
            if not args.callback or not args.text then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 28)

            local buttonframe = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local gradient = Instance.new("UIGradient")

            buttonframe.Name = "buttonframe"
            buttonframe.Parent = grouper
            buttonframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            buttonframe.BackgroundTransparency = 1
            buttonframe.BorderSizePixel = 0
            buttonframe.Size = UDim2.new(1, 0, 0, 28)

            bg.Name = "bg"
            bg.Parent = buttonframe
            bg.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 4)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            main.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = args.text or args.flag
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
            button.TextSize = 14
            button.TextStrokeTransparency = 1

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            button.Font = Enum.Font.Code
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.Position = UDim2.fromOffset(9,0)
            button.Size = UDim2.new(1,-9,1,0)
            local arrow = make("TextLabel", main, "Arrow",200,0,20,20)
            arrow.Text = ">"
            arrow.BackgroundTransparency = 1
            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    args.callback()
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)
            return button
        end

        -- A single preset-aware button for cyclic choices.
        function group:addChoice(title, flag, values, callback)
            local control

            local function set(value)
                local index = table.find(values, value) or 1
                local choice = values[index]
                flags[flag] = choice
                local display = type(choice) == "string" and choice or choice.Name
                control.Text = title .. "  •  " .. display
                if callback then
                    callback(choice)
                end
            end
            control = group:addButton({
                text = title,
                callback = function()
                    local i = table.find(values, flags[flag]) or 0
                    set(values[i % #values + 1])
                end,
            })
            library.options[flag] = { type = "choice", values = values, changeState = set }
            set(flags[flag])
        end

        -- Sliders
        function group:addSlider(args, sub)
            sub = sub or ""
            args.min = args.min or 0
            if not args.flag or not args.max then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 36)

            local slider = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local fill = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local valuetext = Instance.new("TextBox")
            local UIGradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            slider.Name = "slider"
            slider.Parent = grouper
            slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            slider.BackgroundTransparency = 1
            slider.BorderSizePixel = 0
            slider.Size = UDim2.new(1, 0, 0, 36)

            bg.Name = "bg"
            bg.Parent = slider
            bg.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 21)
            bg.Size = UDim2.new(1, -12, 0, 6)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            main.BorderColor3 = Color3.fromRGB(50, 50, 50)
            main.Size = UDim2.new(1, 0, 1, 0)

            fill.Name = "fill"
            fill.Parent = main
            fill.BackgroundColor3 = library.libColor
            fill.BackgroundTransparency = 0.2
            fill.BorderColor3 = Color3.fromRGB(85, 84, 79)
            fill.BorderSizePixel = 0
            fill.Size = UDim2.new(0.617238641, 13, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.fromScale(1, 1)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            valuetext.Parent = slider
            valuetext.Size = UDim2.fromOffset(72, 15)
            valuetext.TextXAlignment = Enum.TextXAlignment.Right
            valuetext.ClearTextOnFocus = false
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(1, -78, 0, 0)
            valuetext.Font = Enum.Font.Code
            valuetext.Text = "0.9172/10"
            valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1

            UIGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 240, 248)),
            })
            UIGradient.Rotation = 90
            UIGradient.Parent = main

            text.Name = "text"
            text.Parent = slider
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            local entered = false
            local scrolling = false

            local function updateValue(value)
                if library.colorpicking then
                    return
                end

                local step = args.step or 1
                value = math.clamp(math.floor(value / step + 0.5) * step, args.min, args.max)
                local fraction = (value - args.min) / (args.max - args.min)
                if fraction > 0 then
                    fill:TweenSize(
                        UDim2.new(fraction, 0, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                else
                    fill:TweenSize(
                        UDim2.new(0, 1, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                end
                valuetext.Text = value .. sub
                library.flags[args.flag] = value
                if args.callback then
                    args.callback(value)
                end
            end
            valuetext.Focused:Connect(function()
                valuetext.Text = tostring(flags[args.flag])
            end)
            valuetext.FocusLost:Connect(function()
                local value = tonumber(valuetext.Text)
                if not value or value ~= value then
                    value = flags[args.flag]
                end
                updateValue(value)
            end)

            local function updateScroll()
                if scrolling or library.scrolling or not newTab.Visible or library.colorpicking then
                    return
                end
                while
                    inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    and menu.Enabled
                do
                    runService.RenderStepped:Wait()
                    library.scrolling = true
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                    scrolling = true
                    local value = args.min
                        + ((mouse.X - button.AbsolutePosition.X) / button.AbsoluteSize.X)
                            * (args.max - args.min)
                    if value < 0 then
                        value = 0
                    end
                    if value > args.max then
                        value = args.max
                    end
                    if value < args.min then
                        value = args.min
                    end
                    updateValue(value)
                end
                if scrolling and not entered then
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
                if not menu.Enabled then
                    entered = false
                end
                scrolling = false
                library.scrolling = false
            end
            button.MouseEnter:Connect(function()
                if library.colorpicking then
                    return
                end
                if scrolling or entered then
                    return
                end
                entered = true
                main.BorderColor3 = library.libColor
            end)
            button.MouseButton1Down:Connect(updateScroll)
            button.MouseLeave:Connect(function()
                entered = false
                main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)

            library.options[args.flag] = {
                type = "slider",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }
            updateValue(args.value or 0)
        end

        -- Text inputs
        function group:addTextbox(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            local textbox = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local box = Instance.new("TextBox")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            box:GetPropertyChangedSignal("Text"):Connect(function(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = box.Text

                if args.callback then
                    args.callback()
                end
            end)
            textbox.Name = "textbox"
            textbox.Parent = grouper
            textbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            textbox.BackgroundTransparency = 1
            textbox.BorderSizePixel = 0
            textbox.Size = UDim2.new(1, 0, 0, 42)
            textbox.ZIndex = 10

            bg.Name = "bg"
            bg.Parent = textbox
            bg.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            box.Name = "box"
            box.Parent = main
            box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            box.BackgroundTransparency = 1
            box.Selectable = false
            box.Size = UDim2.new(1, 0, 1, 0)
            box.Font = Enum.Font.BuilderSansBold
            box.Text = args.value or ""
            box.TextColor3 = Color3.fromRGB(255, 255, 255)
            box.TextSize = 14
            box.TextStrokeTransparency = 1
            box.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = textbox
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            library.flags[args.flag] = args.value or ""
            library.options[args.flag] = {
                type = "textbox",
                changeState = function(value)
                    library.flags[args.flag] = value
                    box.Text = value
                end,
                skipflag = args.skipflag,
                oldargs = args,
            }
        end

        -- Dividers
        function group:addDivider(args)
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 10)

            local div = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")

            div.Name = "div"
            div.Parent = grouper
            div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            div.BackgroundTransparency = 1
            div.BorderSizePixel = 0
            div.Position = UDim2.new(0, 0, 0.743662, 0)
            div.Size = UDim2.new(0, 202, 0, 10)

            bg.Name = "bg"
            bg.Parent = div
            bg.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.new(0.0240000002, 0, 0, 4)
            bg.Size = UDim2.new(0, 191, 0, 1)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            main.Size = UDim2.new(0, 191, 0, 1)
        end

        -- Dropdown lists
        function group:addList(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            library.multiZindex = library.multiZindex - 1

            local list = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local button = Instance.new("TextButton")
            local dumbtriangle = Instance.new("ImageLabel")
            local valuetext = Instance.new("TextLabel")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            local frame = Instance.new("Frame")
            local holder = Instance.new("Frame")
            local UIListLayout = Instance.new("UIListLayout")

            list.Name = "list"
            list.Parent = grouper
            list.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list.BackgroundTransparency = 1
            list.BorderSizePixel = 0
            list.Size = UDim2.new(1, 0, 0, 42)
            list.ZIndex = library.multiZindex

            bg.Name = "bg"
            bg.Parent = list
            bg.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.new(0, 191, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            dumbtriangle.Name = "dumbtriangle"
            dumbtriangle.Parent = main
            dumbtriangle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BackgroundTransparency = 1
            dumbtriangle.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BorderSizePixel = 0
            dumbtriangle.Position = UDim2.new(1, -11, 0.5, -3)
            dumbtriangle.Size = UDim2.new(0, 7, 0, 6)
            dumbtriangle.ZIndex = 3
            dumbtriangle.Image = "rbxassetid://8532000591"

            valuetext.Name = "valuetext"
            valuetext.Parent = main
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(0.00200000009, 2, 0, 7)
            valuetext.ZIndex = 2
            valuetext.Font = Enum.Font.Code
            valuetext.Text = ""
            valuetext.TextColor3 = Color3.fromRGB(244, 244, 244)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1
            valuetext.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = list
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            frame.Name = "frame"
            frame.Parent = list
            frame.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.605000019, 15)
            frame.Size = UDim2.new(0, 203, 0, 0)
            frame.Visible = false
            frame.ZIndex = library.multiZindex

            holder.Name = "holder"
            holder.Parent = frame
            holder.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            holder.BorderColor3 = Color3.fromRGB(85, 84, 79)
            holder.Size = UDim2.new(1, 0, 1, 0)

            UIListLayout.Parent = holder
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

            local function updateValue(value)
                if value == nil then
                    valuetext.Text = "nil"
                    return
                end
                if args.multiselect then
                    if type(value) == "string" then
                        if not table.find(library.options[args.flag].values, value) then
                            return
                        end
                        if table.find(library.flags[args.flag], value) then
                            for i, v in pairs(library.flags[args.flag]) do
                                if v == value then
                                    table.remove(library.flags[args.flag], i)
                                end
                            end
                        else
                            table.insert(library.flags[args.flag], value)
                        end
                    else
                        library.flags[args.flag] = value
                    end

                    local buttonText = ""
                    for i, v in pairs(library.flags[args.flag]) do
                        local jig = i ~= #library.flags[args.flag] and "," or ""
                        buttonText = buttonText .. v .. jig
                    end
                    if buttonText == "" then
                        buttonText = "..."
                    end
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            for _, choice in next, library.flags[args.flag] do
                                if v.Name == choice then
                                    v.off.TextColor3 = Color3.new(1, 1, 1)
                                end
                            end
                        end
                    end
                    valuetext.Text = buttonText
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                else
                    if not table.find(library.options[args.flag].values, value) then
                        value = library.options[args.flag].values[1]
                    end
                    library.flags[args.flag] = value
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            if v.Name == library.flags[args.flag] then
                                v.off.TextColor3 = Color3.new(1, 1, 1)
                            end
                        end
                    end
                    frame.Visible = false
                    if library.flags[args.flag] then
                        valuetext.Text = library.flags[args.flag]
                        if args.callback then
                            args.callback(library.flags[args.flag])
                        end
                    end
                end
            end

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                    frame.Size = UDim2.new(0, 203, 0, 0)
                end
                for _, v in pairs(tbl) do
                    frame.Size = frame.Size + UDim2.new(0, 0, 0, 20)

                    local option = Instance.new("Frame")
                    local button_2 = Instance.new("TextButton")
                    local text_2 = Instance.new("TextLabel")

                    option.Name = v
                    option.Parent = holder
                    option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    option.BackgroundTransparency = 1
                    option.Size = UDim2.new(1, 0, 0, 20)

                    button_2.Name = "button"
                    button_2.Parent = option
                    button_2.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
                    button_2.BackgroundTransparency = 0.85
                    button_2.BorderSizePixel = 0
                    button_2.Size = UDim2.new(1, 0, 1, 0)
                    button_2.Font = Enum.Font.SourceSans
                    button_2.Text = ""
                    button_2.TextColor3 = Color3.fromRGB(0, 0, 0)
                    button_2.TextSize = 14

                    text_2.Name = "off"
                    text_2.Parent = option
                    text_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text_2.BackgroundTransparency = 1
                    text_2.Position = UDim2.new(0, 4, 0, 0)
                    text_2.Size = UDim2.new(0, 0, 1, 0)
                    text_2.Font = Enum.Font.BuilderSansBold
                    text_2.Text = v
                    text_2.TextColor3 = args.multiselect and Color3.new(0.65, 0.65, 0.65)
                        or Color3.new(1, 1, 1)
                    text_2.TextSize = 14
                    text_2.TextStrokeTransparency = 1
                    text_2.TextXAlignment = Enum.TextXAlignment.Left

                    button_2.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    frame.Visible = not frame.Visible
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)

            table.insert(library.toInvis, frame)
            library.flags[args.flag] = args.multiselect and {} or ""
            library.options[args.flag] = {
                type = "list",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Preset list
        function group:addConfigbox(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 138)
            library.multiZindex = library.multiZindex - 1

            local list2 = Instance.new("Frame")
            local frame = Instance.new("Frame")
            local main = Instance.new("Frame")
            local holder = Instance.new("ScrollingFrame")
            local UIListLayout = Instance.new("UIListLayout")
            local dwn = Instance.new("ImageLabel")
            local up = Instance.new("ImageLabel")

            list2.Name = "list2"
            list2.Parent = grouper
            list2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list2.BackgroundTransparency = 1
            list2.BorderSizePixel = 0
            list2.Position = UDim2.new(0, 0, 0.108108111, 0)
            list2.Size = UDim2.new(1, 0, 0, 138)

            frame.Name = "frame"
            frame.Parent = list2
            frame.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.0439999998, 0)
            frame.Size = UDim2.new(1, -12, 0, 128)

            main.Name = "main"
            main.Parent = frame
            main.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
            main.BorderColor3 = Color3.fromRGB(85, 84, 79)
            main.Size = UDim2.new(1, 0, 1, 0)

            holder.Name = "holder"
            holder.Parent = main
            holder.Active = true
            holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Position = UDim2.new(0, 0, 0.00571428565, 0)
            holder.Size = UDim2.new(1, 0, 1, 0)
            holder.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.CanvasSize = UDim2.new(0, 0, 0, 0)
            holder.ScrollBarThickness = 0
            holder.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
            holder.ScrollingEnabled = true
            holder.ScrollBarImageTransparency = 0

            UIListLayout.Parent = holder

            dwn.Name = "dwn"
            dwn.Parent = frame
            dwn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BackgroundTransparency = 1
            dwn.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BorderSizePixel = 0
            dwn.Position = UDim2.new(0.930000007, 4, 1, -9)
            dwn.Size = UDim2.new(0, 7, 0, 6)
            dwn.ZIndex = 3
            dwn.Image = "rbxassetid://8548723563"
            dwn.Visible = false

            up.Name = "up"
            up.Parent = frame
            up.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            up.BackgroundTransparency = 1
            up.BorderColor3 = Color3.fromRGB(0, 0, 0)
            up.BorderSizePixel = 0
            up.Position = UDim2.new(0, 3, 0, 3)
            up.Size = UDim2.new(0, 7, 0, 6)
            up.ZIndex = 3
            up.Image = "rbxassetid://8548757311"
            up.Visible = false

            local function updateValue(value)
                if value == nil then
                    return
                end
                if not table.find(library.options[args.flag].values, value) then
                    value = library.options[args.flag].values[1]
                end
                library.flags[args.flag] = value

                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        if v.text.Text == library.flags[args.flag] then
                            v.text.TextColor3 = library.libColor
                        else
                            v.text.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                    end
                end
                if library.flags[args.flag] then
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                end
                holder.Visible = true
            end
            holder:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                up.Visible = (holder.CanvasPosition.Y > 1)
                dwn.Visible = (
                    holder.CanvasPosition.Y + 1
                    < (holder.AbsoluteCanvasSize.Y - holder.AbsoluteSize.Y)
                )
            end)

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                end
                for _, v in pairs(tbl) do
                    local item = Instance.new("Frame")
                    local button = Instance.new("TextButton")
                    local text = Instance.new("TextLabel")

                    item.Name = v
                    item.Parent = holder
                    item.Active = true
                    item.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    item.BackgroundTransparency = 1
                    item.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    item.BorderSizePixel = 0
                    item.Size = UDim2.new(1, 0, 0, 18)

                    button.Parent = item
                    button.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
                    button.BackgroundTransparency = 1
                    button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    button.BorderSizePixel = 0
                    button.Size = UDim2.new(1, 0, 1, 0)
                    button.Text = ""
                    button.TextTransparency = 1

                    text.Name = "text"
                    text.Parent = item
                    text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text.BackgroundTransparency = 1
                    text.Size = UDim2.new(1, 0, 0, 18)
                    text.Font = Enum.Font.BuilderSansBold
                    text.Text = v
                    text.TextColor3 = Color3.fromRGB(255, 255, 255)
                    text.TextSize = 14
                    text.TextStrokeTransparency = 1

                    button.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end

                holder.Visible = true
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            library.flags[args.flag] = ""
            library.options[args.flag] = {
                type = "cfg",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Colour pickers
        function group:addColorpicker(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            library.multiZindex = library.multiZindex - 1
            jigCount = jigCount - 1
            topStuff = topStuff - 1

            local colorpicker = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local colorpicker_2 = Instance.new("Frame")
            local button = Instance.new("TextButton")

            local colorFrame = Instance.new("Frame")
            local colorFrame_2 = Instance.new("Frame")
            local hueframe = Instance.new("Frame")
            local main = Instance.new("Frame")
            local hue = Instance.new("ImageLabel")
            local pickerframe = Instance.new("Frame")
            local main_2 = Instance.new("Frame")
            local picker = Instance.new("ImageLabel")
            local clr = Instance.new("Frame")
            local copy = Instance.new("TextButton")

            colorpicker.Name = "colorpicker"
            colorpicker.Parent = grouper
            colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker.BackgroundTransparency = 1
            colorpicker.BorderSizePixel = 0
            colorpicker.Size = UDim2.new(1, 0, 0, 24)
            colorpicker.ZIndex = topStuff

            text.Name = "text"
            text.Parent = colorpicker
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.fromOffset(7,12)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorpicker_2.Name = "colorpicker"
            colorpicker_2.Parent = colorpicker
            colorpicker_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorpicker_2.BorderSizePixel = 3
            colorpicker_2.Position = UDim2.new(1, -33, 0, 7)
            colorpicker_2.Size = UDim2.new(0, 20, 0, 10)

            mid.Name = "mid"
            mid.Parent = colorpicker_2
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(85, 84, 79)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(1, 0, 1, 0)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Position = UDim2.fromOffset(4,2)
            button.Size = UDim2.new(1,-8,0,16)
            button.AutoButtonColor = false
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.ZIndex = 2
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorFrame.Name = "colorFrame"
            colorFrame.Parent = colorpicker
            colorFrame.ZIndex = 3
            colorFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorFrame.BorderSizePixel = 2
            colorFrame.Position = UDim2.fromOffset(20,21)
            colorFrame.Size = UDim2.new(0, 137, 0, 128)

            colorFrame_2.Name = "colorFrame"
            colorFrame_2.Parent = colorFrame
            colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            colorFrame_2.BorderColor3 = Color3.fromRGB(85, 84, 79)
            colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

            hueframe.Name = "hueframe"
            hueframe.Parent = colorFrame_2
            hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            hueframe.BorderColor3 = Color3.fromRGB(85, 84, 79)
            hueframe.BorderSizePixel = 2
            hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
            hueframe.Size = UDim2.new(0, 100, 0, 100)

            main.Name = "main"
            main.Parent = hueframe
            main.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
            main.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main.Size = UDim2.new(0, 100, 0, 100)
            main.ZIndex = 6

            picker.Name = "picker"
            picker.Parent = main
            picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
            picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
            picker.BorderSizePixel = 0
            picker.Size = UDim2.new(0, 100, 0, 100)
            picker.ZIndex = 104
            picker.Image = "rbxassetid://2615689005"

            pickerframe.Name = "pickerframe"
            pickerframe.Parent = colorFrame
            pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            pickerframe.BorderColor3 = Color3.fromRGB(85, 84, 79)
            pickerframe.BorderSizePixel = 2
            pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
            pickerframe.Size = UDim2.new(0, 20, 0, 100)

            main_2.Name = "main"
            main_2.Parent = pickerframe
            main_2.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
            main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main_2.Size = UDim2.new(0, 20, 0, 100)
            main_2.ZIndex = 6

            hue.Name = "hue"
            hue.Parent = main_2
            hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
            hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
            hue.BorderSizePixel = 0
            hue.Size = UDim2.new(0, 20, 0, 100)
            hue.ZIndex = 104
            hue.Image = "rbxassetid://2615692420"

            clr.Name = "clr"
            clr.Parent = colorFrame
            clr.BackgroundColor3 = Color3.fromRGB(36, 36, 34)
            clr.BackgroundTransparency = 1
            clr.BorderColor3 = Color3.fromRGB(85, 84, 79)
            clr.BorderSizePixel = 2
            clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
            clr.Size = UDim2.new(0, 129, 0, 14)
            clr.ZIndex = 5

            copy.Name = "copy"
            copy.Parent = clr
            copy.BackgroundColor3 = Color3.fromRGB(30, 30, 28)
            copy.BackgroundTransparency = 1
            copy.BorderSizePixel = 0
            copy.Size = UDim2.new(0, 129, 0, 14)
            copy.ZIndex = 5
            copy.Font = Enum.Font.SourceSans
            copy.Text = args.text or args.flag
            copy.TextColor3 = Color3.fromRGB(100, 100, 100)
            copy.TextSize = 14
            copy.TextStrokeTransparency = 1

            copy.MouseButton1Click:Connect(function()
                actions.dismissColour()
            end)

            button.MouseButton1Click:Connect(function()
                actions.toggleColour(colorFrame, button)
                mid.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)

            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(85, 84, 79)
            end)

            local function updateValue(value, fakevalue)
                if typeof(value) == "table" then
                    value = fakevalue
                end
                library.flags[args.flag] = value
                front.BackgroundColor3 = value
                if args.callback then
                    args.callback(value)
                end
            end

            actions.bindColour(colorFrame, hue, picker, args.flag, updateValue)
            table.insert(library.toInvis, colorFrame)
            library.flags[args.flag] = Color3.new(1, 1, 1)
            library.options[args.flag] = {
                type = "colorpicker",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.color or Color3.new(1, 1, 1))
        end

        -- Keybinds
        function group:addKeybind(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on toggle:keybind")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)
            local waitingForKey = false

            local keybind = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            keybind.Parent = grouper
            keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            keybind.BackgroundTransparency = 1
            keybind.BorderSizePixel = 0
            keybind.Size = UDim2.new(1, 0, 0, 20)

            text.Parent = keybind
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 10)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Parent = keybind
            button.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Position = UDim2.new(7.097111e-8, 0, 0, 0)
            button.Size = UDim2.new(0.978837132, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = "--"
            button.TextColor3 = Color3.fromRGB(155, 155, 155)
            button.TextSize = 14
            button.TextStrokeTransparency = 1
            button.TextXAlignment = Enum.TextXAlignment.Right

            local function updateValue(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = val
                button.Text = keyNames[val] or val.Name
            end
            connect(inputService.InputBegan, function(input)
                local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                    or input.KeyCode
                if waitingForKey then
                    if not table.find(library.blacklisted, key) then
                        waitingForKey = false
                        library.flags[args.flag] = key
                        button.Text = keyNames[key] or key.Name
                        button.TextColor3 = Color3.fromRGB(155, 155, 155)
                    end
                end
                if not waitingForKey and key == library.flags[args.flag] and args.callback then
                    args.callback()
                end
            end)

            button.MouseButton1Click:Connect(function()
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = Enum.KeyCode.Unknown
                button.Text = "..."
                button.TextColor3 = Color3.new(0.2, 0.2, 0.2)
                waitingForKey = true
            end)

            library.flags[args.flag] = Enum.KeyCode.Unknown
            library.options[args.flag] = {
                type = "keybind",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.key or Enum.KeyCode.Unknown)
        end
        return group, groupbox
    end
    return tab
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. STARTUP
-- ────────────────────────────────────────────────────────────────────────

buildControls()
actions.updateTitle()
draggable(menuFrame)
refreshPlayers()
do
    local elapsed = 1
    connect(runService.Heartbeat, function(dt)
        if not menu.Enabled or not roster.Parent.Parent.Visible then
            elapsed = 1
            return
        end
        elapsed = elapsed + dt
        if elapsed >= 1 then
            elapsed = 0
            actions.updateNetwork()
        end
    end)
end
connect(players.PlayerAdded, function()
    refreshPlayers()
end)
connect(players.PlayerRemoving, function(person)
    RemoveHighlight(person)
    refreshPlayers(person)
end)

-- A release after dragging never counts as a new outside press.
outside.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if not blocker.Visible or not menu.Enabled or (kind ~= Enum.UserInputType.MouseButton1
        and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch) then return end
    local x,y = mouse.X,mouse.Y
    if kind == Enum.UserInputType.Touch then
        local inset = guiService:GetGuiInset()
        x,y = input.Position.X-inset.X,input.Position.Y-inset.Y
    end
    local p,size = popup.AbsolutePosition,popup.AbsoluteSize
    if x < p.X or y < p.Y or x >= p.X+size.X or y >= p.Y+size.Y then
        actions.closePopup()
    end
end)

connect(inputService.InputBegan, handleBinding)
connect(inputService.InputEnded, endBinding)
connect(inputService.WindowFocusReleased, function()
    windowActive = false
    actions.dismissColour()
    releaseHeld()
end)
connect(inputService.WindowFocused, function()
    windowActive = true
end)
connect(inputService.TextBoxFocused, releaseHeld)

connect(runService.PreSimulation, updatePhysics)

-- Hold B to launch from the ground. Keep horizontal movement intact.
do
    local nextLaunch = 0
    connect(runService.Heartbeat, function()
        if not Settings.SuperJump or Settings.Fly or not windowActive
            or inputService:GetFocusedTextBox() or not inputService:IsKeyDown(Enum.KeyCode.B) then
            return
        end
        local now = os.clock()
        if now < nextLaunch then return end
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or humanoid.Sit or not root or root.Anchored then
            return
        end
        if humanoid.FloorMaterial == Enum.Material.Air
            and humanoid:GetState() ~= Enum.HumanoidStateType.Landed then
            return
        end
        local velocity = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(velocity.X, Settings.SuperJumpPower, velocity.Z)
        nextLaunch = now + Settings.SuperJumpCooldown
    end)
end
connect(inputService.InputEnded, actions.onInputEnded)
connect(runService.RenderStepped, actions.updateSpeed)

actions.updatePreview()

local renderName = "ZERO_" .. game:GetService("HttpService"):GenerateGUID(false)
runService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, function()
    actions.updatePreview()
    renderMarkers()
end)

connect(menu:GetPropertyChangedSignal("Enabled"), function()
    releaseHeld(bindings.Enabled)
end)
connect(runService.Heartbeat, updateHighlights)

-- Menu cursor uses the same inset and pointer coordinates as ZERO's popouts.
do
    local cross = make("Frame", menu, "CustomCursor", 0, 0, 11, 11)
    cross.BackgroundTransparency = 1
    cross.Visible = false
    cross.Active = false
    cross.ZIndex = 11000

    local function bar(name, x, y, width, height, layer)
        local part = make("Frame", cross, name, x, y, width, height)
        part.Active = false
        part.ZIndex = layer
        part.BackgroundColor3 = Color3.new(0, 0, 0)
        return part
    end
    bar("HorizontalOutline", 0, 4, 11, 3, 1)
    bar("VerticalOutline", 4, 0, 3, 11, 1)
    local horizontal = bar("Horizontal", 1, 5, 9, 1, 2)
    local vertical = bar("Vertical", 5, 1, 1, 9, 2)
    local savedIcon, lastColour, lastX, lastY
    local binding = renderName .. "_MenuCursor"

    local function restore()
        if savedIcon ~= nil then
            inputService.MouseIconEnabled = savedIcon
            savedIcon = nil
        end
        cross.Visible = false
    end

    local function refresh()
        if not (Settings.CustomCursor and menu.Enabled and menuFrame.Visible
            and windowActive and inputService.MouseEnabled and menu.Parent) then
            if savedIcon ~= nil then restore() end
            return
        end
        if savedIcon == nil then savedIcon = inputService.MouseIconEnabled end
        if inputService.MouseIconEnabled then inputService.MouseIconEnabled = false end
        local x, y = mouse.X, mouse.Y
        if x ~= lastX or y ~= lastY then
            cross.Position = UDim2.fromOffset(x - 5, y - 5)
            lastX, lastY = x, y
        end
        if Settings.CursorColour ~= lastColour then
            lastColour = Settings.CursorColour
            horizontal.BackgroundColor3 = lastColour
            vertical.BackgroundColor3 = lastColour
        end
        if not cross.Visible then cross.Visible = true end
    end

    connect(inputService.WindowFocusReleased, restore)
    connect(menu:GetPropertyChangedSignal("Enabled"), refresh)
    connect(menuFrame:GetPropertyChangedSignal("Visible"), refresh)
    runService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value, refresh)
    function actions.stopMenuCursor()
        runService:UnbindFromRenderStep(binding)
        restore()
    end
end

-- Cleanup
local closed = false

local function cleanup()
    if closed then
        return
    end
    closed = true
    actions.stopMenuCursor()
    runService:UnbindFromRenderStep(renderName)
    actions.stopPlayerActions()
    stopFlight()
    restoreCollision()
    restoreMovement()
    for _, connection in ipairs(hooks) do
        connection:Disconnect()
    end
    ClearHighlights()
    overlay:Destroy()
    pageTemplate:Destroy()
    buttonTemplate:Destroy()
end

menu.Destroying:Connect(cleanup)
if script and script.Destroying then
    connect(script.Destroying, function()
        cleanup()
        menu:Destroy()
    end)
end


local switching = false
function actions.nextStyle()
    if switching or closed then return end
    switching = true
    task.defer(function()
        if closed then return end
        local snapshot = {
            presets = presets, roles = listRoles, values = {}, modes = {},
            selected = flags[configFlag], filter = Settings.HighlightFilter,
            lock = Settings.LockMode, line = Settings.TargetLineColour,
            walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
        }
        for key, option in pairs(library.options) do
            if not option.skipflag and not bindings[key] and key ~= "menuaccent" and key ~= "domainaccent" then
                snapshot.values[key] = flags[key]
            end
        end
        for id, entry in pairs(bindings) do
            snapshot.modes[id] = {mode = entry.mode, key = entry.key, armed = entry.armed}
        end
        local ok, err = pcall(launch, index % #styles + 1, snapshot, function()
            cleanup()
            menu:Destroy()
        end)
        if not ok then
            switching = false
            warn("ZERO style change failed: " .. tostring(err))
            if not closed then library:notify("Could not switch style") end
        end
    end)
end

if saved then
    Settings.LockMode, Settings.HighlightFilter = saved.lock, saved.filter
    Settings.TargetLineColour = saved.line
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(saved.values) do
        local option = library.options[key]
        if option then option.changeState(value) end
    end
    for id, details in pairs(saved.modes) do
        local entry = bindings[id]
        if entry then
            entry.mode, entry.key, entry.held = details.mode, details.key, false
            library.options[id].changeState(details.armed)
        end
    end
    actions.updateTitle()
    if library:refreshConfigs() and saved.selected and presets[saved.selected] then
        getConfigBox(configFlag).changeState(saved.selected)
    end
    saved = nil
else
    actions.startConfigs()
end

end
function menus.Vanguard(styles, index, launch, saved)
-- ZERO | VANGUARD

local MarketplaceService = game:GetService("MarketplaceService")
local cachedGameName
local inputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local mouse = localPlayer:GetMouse()

local Settings = {
    Speed_Enabled = false,
    SpeedMultiplier = 15,
    SpeedToggle = Enum.KeyCode.V,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    SuperJump = true,
    SuperJumpPower = 400,
    SuperJumpCooldown = 0.1,
    IncludeAccessories = true,
    ThroughWalls = true,
    HighlightFilter = "All", -- All, Target, Friendly, Unassigned, None

    -- ZERO / combat
    Enabled = false,
    Smoothing = 0.15, -- fraction of remaining distance per frame
    AimKey = Enum.UserInputType.MouseButton2,
    LockMode = "Mouse aim", -- Mouse aim or Camlock

    -- Target selection
    PrioritiseClosest = false,
    TargetPlayers = true,
    HealthCheck = true,
    VisibleCheck = false,
    StickyAim = true,
    StickyTime = 0.5,
    TeamCheck = false,
    AimPart = "Head",

    ShowESP = false,
    ESPDistanceCheck = false,
    ESPDistance = 400,
    NameESP = false,
    SnapLines = false,
    BoxESP = false,
    TargetLine = false,
    TargetLineColour = nil,
    NameMode = "Display Name",
    TargetColour = Color3.fromRGB(255, 60, 60),
    FriendlyColour = Color3.fromRGB(60, 255, 120),
    NormalColour = Color3.fromRGB(135, 85, 232),
    NameColour = Color3.new(1, 1, 1),


    VisualFOV = 200,
    showFov = false,
    preview = false,


    MenuKey = Enum.KeyCode.F4,
    showKeys = true,
    LogoStyle = "02",
    showGame = false,
    menutitle = "",
    menudomain = "",
    domainaccent = Color3.fromRGB(68, 177, 255),
    menuaccent = Color3.fromRGB(68, 177, 255),
    CustomCursor = false,
    CursorColour = Color3.new(1, 1, 1),
}

local Theme = {
    DefaultTitle = "ZERO",
    DefaultDomain = "",

    DisabledColour = Color3.fromRGB(233, 0, 0),
}

local presets = saved and saved.presets or {}
local configFlag = "selected_config"
local listRoles = saved and saved.roles or {}
local selectedPlayer
local searchBox, roster, countLabel, selectionLabel, avatarPreview, teleportButton, spectateButton
local watching = nil
local avatarUserId
local hooks = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(hooks, connection)
    return connection
end
local library = {
    flags = Settings,
    options = {},
    tabs = {},
    tabbuttons = {},
    toInvis = {},
    scrolling = false,
    colorpicking = false,
    multiZindex = 200,
    libColor = Settings.menuaccent,
    disabledcolor = Theme.DisabledColour,
    blacklisted = {
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.UserInputType.MouseMovement,
    },
}
local flags = library.flags
local actions = {}
local bindings = {}
local defaultKeys = {
    Speed_Enabled = Settings.SpeedToggle,
    Fly = Enum.KeyCode.F,
    Noclip = Enum.KeyCode.N,
    Enabled = Settings.AimKey,
    ShowESP = Enum.KeyCode.H,
}
local currentPopup, listening
local popup, popupTitle, blocker
local keyLabels = {}
local function keyName(key)
    if not key then
        return "Unbound"
    end
    if key == Enum.UserInputType.MouseButton2 then
        return "RMB"
    end
    if key == Enum.UserInputType.MouseButton3 then
        return "MMB"
    end
    return key.Name
end


local playerGui = localPlayer:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("ZERO_RE_UI")
if previous then
    previous:Destroy()
end

local menu = Instance.new("ScreenGui")
menu.Name = "ZERO_RE_UI"
menu.ResetOnSpawn = false
menu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menu.Parent = playerGui

local function make(class, parent, name, x, y, w, h)
    local item = Instance.new(class)
    item.Name = name
    item.Position = UDim2.fromOffset(x, y)
    item.Size = UDim2.fromOffset(w, h)
    item.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
    item.BorderSizePixel = 0
    if item:IsA("TextLabel") or item:IsA("TextButton") then
        item.Text = ""
        item.Font = Enum.Font.BuilderSansBold
        item.TextSize = 14
        item.TextColor3 = Color3.fromRGB(235, 235, 240)
    end
    item.Parent = parent
    return item
end
blocker = make("Frame", menu, "ContextLayer", 0, 0, 0, 0)
blocker.Size = UDim2.fromScale(1, 1)
blocker.ZIndex = 500
blocker.BackgroundTransparency = 1
blocker.Visible = false
local outside = make("TextButton", blocker, "Dismiss", 0, 0, 0, 0)
outside.Size = UDim2.fromScale(1, 1)
outside.BackgroundTransparency = 1
outside.Text = ""
popup = make("Frame", blocker, "ToggleSettings", 0, 0, 260, 110)
popup.Active = true
popup.ZIndex = 2
local popupStroke = Instance.new("UIStroke", popup)
popupStroke.LineJoinMode = Enum.LineJoinMode.Miter
popup.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
popup.BorderSizePixel = 2
popup.BorderColor3 = Color3.fromRGB(50, 50, 50)
popupStroke.Color = Color3.new(0, 0, 0)
local popupAccent = make("Frame", popup, "Accent", 0, 0, 260, 1)
popupAccent.BackgroundColor3 = Settings.menuaccent
popupTitle = make("TextLabel", popup, "Title", 12, 7, 205, 24)
popupTitle.TextXAlignment = Enum.TextXAlignment.Left
popupTitle.BackgroundTransparency = 1
popupTitle.TextSize = 13
popupTitle.TextColor3 = Color3.new(1, 1, 1)
popupTitle.TextStrokeTransparency = 0

-- ZERO / vanguard. The navigation rail and pages share the original tab API.
local menuFrame = make("Frame", menu, "bg", 0, 0, 784, 594)
menuFrame.Position = UDim2.new(0.5, -392, 0.5, -297)
menuFrame.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
menuFrame.BorderSizePixel = 1
menuFrame.BorderColor3 = Color3.fromRGB(51, 80, 110)
menuFrame.Active = true

local heading = make("TextLabel", menuFrame, "pre", 64, 0, 318, 54)
local status = make("TextLabel", menuFrame, "status", 26, 544, 732, 50)
local tabviewer = make("Frame", menuFrame, "tabs", 26, 54, 732, 42)
local tabholder = make("Frame", menuFrame, "pages", 26, 118, 510, 408)
local buttonTemplate = make("TextButton", nil, "button", 0, 0, 144, 42)
local pageTemplate = make("Frame", nil, "tab", 0, 0, 510, 408)
do
    local muted = Color3.fromRGB(159, 190, 214)
    local rule = Color3.fromRGB(44, 68, 94)
    local function slab(name, x, y, w, h, color)
        local block = make("Frame", menuFrame, name, x, y, w, h)
        block.BackgroundColor3 = color
        block.ZIndex = 0
        return block
    end
    local function caption(parent, name, text, x, y, w, h, size)
        local label = make("TextLabel", parent, name, x, y, w, h)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = muted
        label.Font = Enum.Font.BuilderSansBold
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.TextSize = size
        return label
    end
    slab("Header", 0, 0, 784, 54, Color3.fromRGB(16, 30, 46))
    slab("TabBack", 0, 54, 784, 42, Color3.fromRGB(8, 16, 28))
    slab("Footer", 0, 544, 784, 50, Color3.fromRGB(16, 30, 46))
    slab("FooterRule", 0, 544, 784, 1, rule)
    for i = 0, 1 do
        local mark = slab("accent", 610+i*8, 20, 4, 14, library.libColor)
        mark.Rotation = 25
    end
    heading.RichText = true
    heading.Font = Enum.Font.BuilderSansBold
    heading.TextSize = 23
    heading.BackgroundTransparency = 1
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.TextTruncate = Enum.TextTruncate.AtEnd
    status.BackgroundTransparency = 1
    status.TextXAlignment = Enum.TextXAlignment.Center
    status.TextColor3 = muted
    status.TextSize = 13
    status.TextTruncate = Enum.TextTruncate.AtEnd
    local edition = caption(menuFrame, "Edition", "VANGUARD", 635, 0, 123, 54, 16)
    edition.TextXAlignment = Enum.TextXAlignment.Right
    edition.TextColor3 = Color3.fromRGB(222, 239, 255)
    tabviewer.BackgroundTransparency = 1
    tabholder.BackgroundTransparency = 1
    pageTemplate.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", tabviewer)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 3)
    buttonTemplate.AutoButtonColor = false
    buttonTemplate.BackgroundTransparency = 1
    buttonTemplate.BackgroundColor3 = Color3.fromRGB(26, 73, 111)
    caption(buttonTemplate, "Index", "", 10, 0, 26, 40, 12).Font = Enum.Font.Code
    caption(buttonTemplate, "Caption", "", 24, 0, 116, 40, 14).TextXAlignment = Enum.TextXAlignment.Center
    make("Frame", buttonTemplate, "element", 0, 39, 144, 3).Visible = false
    for i, side in ipairs({"left","right"}) do
        local column = make("Frame", pageTemplate, side, (i-1)*264, 0, 246, 408)
        column.BackgroundTransparency = 1
        local stack = Instance.new("UIListLayout", column)
        stack.SortOrder = Enum.SortOrder.LayoutOrder
        stack.Padding = UDim.new(0, 14)
    end
end


-- Only scale the window. The pointer and screen overlays keep their real coordinates.
do
    local scale = Instance.new("UIScale", menuFrame)
    local function fit()
        local area = menu.AbsoluteSize
        if area.X < 1 or area.Y < 1 then return end
        local factor = math.min(1, area.X / 808, area.Y / 618)
        scale.Scale = factor
        menuFrame.Position = UDim2.new(0.5, -math.floor(392*factor), 0.5, -math.floor(297*factor))
    end
    connect(menu:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
end

-- Header marks and control feedback share one clock and no external assets.
do
    local white = Color3.new(1, 1, 1)
    local tau = 2 * math.pi
    local function canvas(name)
        local f = make("Frame", menuFrame, name, 20, 15, 32, 24)
        f.BackgroundTransparency = 1
        f.ZIndex = 4
        return f
    end
    local flow, orbit = canvas("Split02"), canvas("Orbit02B")
    local function bar(parent, x, y, width, height, angle)
        local f = make("Frame", parent, "Ink", x, y, width, height)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Rotation = angle or 0
        f.BackgroundColor3 = library.libColor
        return f
    end
    local strips = {}
    -- Split Z, mirrored across the centre with a two-pixel gap.
    for y = 0, 17 do
        if y < 8 or y > 9 then
            local upper = y < 8
            local row = upper and y or 17 - y
            local x, width = 27 - 1.5*row, 5
            if row < 3 then x, width = 18.5 - 0.5*row, 19 end
            local ink = bar(flow, upper and x or 32-x, 3.5+y, width, 1)
            table.insert(strips, {ink, y/17, upper and 1 or 0})
        end
    end
    local function point(a)
        local x, y = 15 * math.cos(a), 9 * math.sin(a)
        return 16 + x*0.94 + y*0.342, 12 - x*0.342 + y*0.94
    end
    for i = 0, 39 do
        if i % 20 ~= 16 then
            local x, y = point(i*tau/40)
            local u, v = point((i+1)*tau/40)
            local arc = bar(orbit, (x+u)/2, (y+v)/2,
                math.sqrt((u-x)^2 + (v-y)^2) + 0.45, 1, math.deg(math.atan2(v-y, u-x)))
            arc.Name = "accent"
            arc.BackgroundTransparency = 0.2
        end
    end
    bar(orbit, 17, 7, 13, 2).Name = "accent"
    bar(orbit, 16, 12, 16, 2.6, -40).Name = "accent"
    bar(orbit, 15, 17, 13, 2).Name = "accent"
    -- Layer short tangent strokes into a travelling ribbon of light.
    local ribbon = {}
    for i = -4, 6 do
        local falloff = math.exp(-0.105*i*i)
        local segment = {lag = i*0.105, weight = falloff}
        for n, thickness in ipairs({6, 3, 1}) do
            local ink = bar(orbit, 0, 0, 3, thickness)
            ink.ZIndex = 2 + n
            ink.BackgroundTransparency = 1 - falloff * ({0.085, 0.28, 0.95})[n]
            segment[n] = ink
        end
        table.insert(ribbon, segment)
    end
    local elapsed, lastPass, lastTint = 0, nil, nil
    function actions.logoStyle(style)
        flow.Visible = style ~= "02B"
        orbit.Visible = not flow.Visible
        elapsed, lastPass, lastTint = 0, nil, nil
    end
    actions.logoStyle(flags.LogoStyle)
    local function animateMark(dt)
        elapsed = elapsed + dt
        if orbit.Visible then
            local angle = elapsed * tau / 3.6
            for _, segment in ipairs(ribbon) do
                local a = angle - segment.lag
                local x,y = point(a)
                local u,v = point(a + 0.01)
                local pos = UDim2.fromOffset(x,y)
                local rotation = math.deg(math.atan2(v-y,u-x))
                for n = 1,3 do
                    local ink = segment[n]
                    ink.Position, ink.Rotation = pos, rotation
                    if lastTint ~= library.libColor then
                        ink.BackgroundColor3 = n == 3 and library.libColor:Lerp(white,0.87*segment.weight) or library.libColor
                    end
                end
            end
            lastTint = library.libColor
            return
        end
        -- A soft wave moves from the white cap to the coloured foot, then rests.
        local pass = math.min(1.3, (elapsed % 4.8) * 1.35 - 0.3)
        local tint = library.libColor
        if pass == lastPass and tint == lastTint then return end
        lastPass, lastTint = pass, tint
        for _, strip in ipairs(strips) do
            local d = math.min(1, math.abs(strip[2] - pass) / 0.30)
            local shine = 0.39 * (1 + math.cos(d * math.pi))
            strip[1].BackgroundColor3 = tint:Lerp(white, strip[3] + (1-strip[3])*shine)
        end
    end

    -- Reuse a single non-interactive overlay. Never modify the slider fill.
    local wash = make("Frame", menu, "HoverLight", 0, 0, 1, 1)
    wash.Visible = false
    wash.Active = false
    wash.ZIndex = 510
    local edge = Instance.new("UIStroke", wash)
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    local aura = make("Frame", wash, "SoftEdge", 0, 0, 1, 1)
    aura.Size = UDim2.fromScale(1, 1)
    aura.BackgroundTransparency = 1
    local soft = Instance.new("UIStroke", aura)
    soft.LineJoinMode = Enum.LineJoinMode.Miter
    soft.Thickness = 3
    local target, age, strength = nil, 0, 0
    local function watch(control)
        if not (control:IsA("GuiButton") or control:IsA("TextBox")) then return end
        if control:IsDescendantOf(tabviewer) or control == outside then return end
        control.MouseEnter:Connect(function()
            if blocker.Visible and not control:IsDescendantOf(popup) then return end
            target, age, strength = control, 0, 0
        end)
        control.MouseLeave:Connect(function()
            if target == control then target = nil end
        end)
    end
    for _, root in ipairs({tabholder, popup}) do
        connect(root.DescendantAdded, watch)
    end
    local function visible(item)
        if not item:IsDescendantOf(menu) then return false end
        if blocker.Visible and not item:IsDescendantOf(popup) then return false end
        while item ~= menu do
            if item:IsA("GuiObject") and not item.Visible then return false end
            item = item.Parent
        end
        return true
    end
    connect(runService.RenderStepped, function(dt)
        if not menu.Enabled or not menuFrame.Visible then
            wash.Visible, target, strength = false, nil, 0
            return
        end
        animateMark(dt)
        if target and not visible(target) then target = nil end
        if target then
            local pos = target.AbsolutePosition - menuFrame.AbsolutePosition
            local size = target.AbsoluteSize
            wash.Position = menuFrame.Position + UDim2.fromOffset(pos.X, pos.Y)
            wash.Size = UDim2.fromOffset(size.X, size.Y)
            strength = math.min(1, strength + dt*8)
        elseif strength > 0 then
            strength = math.max(0, strength - dt*6)
        else
            return
        end
        age = age + dt
        local pulse = strength * (0.72 + 0.28 * math.cos((age - 0.15)*tau/1.65))
        wash.Visible = strength > 0
        wash.BackgroundColor3 = library.libColor
        edge.Color, soft.Color = library.libColor, library.libColor
        wash.BackgroundTransparency = 1 - 0.15*pulse
        edge.Transparency = 1 - 0.87*pulse
        soft.Transparency = 1 - 0.19*pulse
    end)
end

local function buildControls()
    local main = library:addTab("Combat")
    local visuals = library:addTab("Visuals")
    local options = library:addTab("Options")
    local keys = library:addTab("Keybinds")
    local people = library:addTab("Players")
    local config = options

    library.tabs[saved and 3 or 1].Visible = true
    library.tabbuttons[saved and 3 or 1].element.Visible = true
    library.tabbuttons[saved and 3 or 1].BackgroundTransparency = 0
    library.tabbuttons[saved and 3 or 1].Caption.TextColor3 = Color3.new(1, 1, 1)

    local controls = main:createGroup("left", "Target selection")
    controls:addToggle({ text = "Aimbot", flag = "Enabled" })
    controls:addToggle({ text = "Aimbot on Players", flag = "TargetPlayers" })
    controls:addToggle({ text = "Health Check", flag = "HealthCheck" })
    controls:addToggle({ text = "Visible Check", flag = "VisibleCheck" })
    controls:addToggle({ text = "Sticky Aim", flag = "StickyAim" })
    controls:addToggle({ text = "Team Check", flag = "TeamCheck" })
    controls:addToggle({ text = "Prioritise Closest Enemy", flag = "PrioritiseClosest" })
    controls:addSlider(
        { text = "FOV radius", flag = "VisualFOV", min = 10, max = 600, value = Settings.VisualFOV },
        " px"
    )
    controls:addSlider({
        text = "Smoothing",
        flag = "Smoothing",
        min = 0.01,
        max = 1,
        step = 0.01,
        value = Settings.Smoothing,
    })
    controls:addChoice("Aim part", "AimPart", { "Head", "HumanoidRootPart" })

    local preview = main:createGroup("right", "Preview")
    preview:addToggle({ text = "Show FOV", flag = "showFov" })
    preview:addToggle({ text = "Target Snap Line", flag = "TargetLine" })
    preview:addToggle({ text = "Show target name", flag = "preview" })

    local characterPanel = main:createGroup("right", "Character")
    characterPanel:addToggle({
        text = "Speed",
        flag = "Speed_Enabled",
        callback = actions.updateSpeed,
    })
    characterPanel:addSlider({
        text = "Multiplier",
        flag = "SpeedMultiplier",
        min = 1,
        max = 35,
        value = Settings.SpeedMultiplier,
        callback = actions.updateSpeed,
    }, "x")

    characterPanel:addToggle({ text = "Fly", flag = "Fly" })
    characterPanel:addSlider(
        { text = "Flight speed", flag = "FlySpeed", min = 5, max = 200, value = Settings.FlySpeed },
        " st/s"
    )
    characterPanel:addToggle({ text = "Noclip", flag = "Noclip" })
    characterPanel:addToggle({ text = "Super Jump [B]", flag = "SuperJump" })

    local names = visuals:createGroup("left", "Player highlights")
    names:addToggle({ text = "Player Highlights", flag = "ShowESP" })
    names:addToggle({ text = "Name ESP", flag = "NameESP" })
    names:addToggle({ text = "Snap Lines", flag = "SnapLines" })
    names:addToggle({ text = "Box ESP", flag = "BoxESP" })
    names:addToggle({ text = "Distance Check", flag = "ESPDistanceCheck" })
    names:addSlider(
        { text = "ESP Distance", flag = "ESPDistance", min = 1, max = 2000, step = 1, value = Settings.ESPDistance },
        " studs"
    )
    names:addChoice("Names", "NameMode", { "Username", "Display Name", "Both" })
    local colours = visuals:createGroup("right", "Colours")
    for _, pair in ipairs({
        { "Target", "TargetColour" },
        { "Friendly", "FriendlyColour" },
        { "Normal", "NormalColour" },
        { "Name", "NameColour" },
    }) do
        colours:addColorpicker({
            text = pair[1],
            flag = pair[2],
            color = Settings[pair[2]],
            ontop = true,
        })
    end

    local shortcuts = keys:createGroup("left", "Click to cycle")
    shortcuts:addChoice("Menu", "MenuKey", {
        Enum.KeyCode.F4,
        Enum.KeyCode.F5,
        Enum.KeyCode.F6,
        Enum.KeyCode.Insert,
        Enum.KeyCode.Home,
        Enum.KeyCode.RightShift,
    }, actions.refreshHint)
    for _, id in ipairs({ "Enabled", "ShowESP", "Speed_Enabled", "Fly", "Noclip" }) do
        keyLabels[id] = shortcuts:addButton({
            text = bindings[id].title,
            callback = function()
                actions.openPopup(id)
            end,
        })
        bindings[id].draw()
    end

    local other = keys:createGroup("right", "Status")
    other:addToggle({ text = "Show Keybinds", flag = "showKeys", callback = actions.showKeys })

    -- Permanent key monitor. Reuse the existing binding editor.
    local rack = make("Frame", menuFrame, "Monitor",558,118,200,408)
    rack.BackgroundColor3 = Color3.fromRGB(14,26,41)
    make("Frame",rack,"accent",0,0,200,2).BackgroundColor3 = library.libColor
    local function readout(parent,text,x,y,w,h,size)
        local label = make("TextLabel",parent,"Readout",x,y,w,h)
        label.BackgroundTransparency = 1
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Code
        label.TextSize = size
        label.Text = text
        return label
    end
    readout(rack,"KEY MONITOR",14,8,170,26,16)
    readout(rack,"Select a row to edit",14,30,180,20,12).TextColor3 = Color3.fromRGB(153,180,202)
    for n,id in ipairs({"Enabled","ShowESP","Speed_Enabled","Fly","Noclip"}) do
        local entry = bindings[id]
        local row = make("TextButton", rack, "Shortcut",10,58+(n-1)*68,180,60)
        row.BackgroundColor3 = Color3.fromRGB(22,41,61)
        readout(row,entry.title,10,5,158,23,15)
        local key = readout(row,"",10,30,100,21,13)
        local state = readout(row,"",110,30,59,21,13)
        state.TextXAlignment = Enum.TextXAlignment.Right
        local led = make("Frame",row,"LED",0,0,3,60)
        local function refresh()
            local active = flags[id] == true
            state.Text = active and "ON" or "OFF"
            state.TextColor3 = active and Color3.fromRGB(96,248,201) or Color3.fromRGB(152,173,193)
            led.BackgroundColor3 = state.TextColor3
            key.Text = entry.mode == "Always" and "Always" or keyName(entry.key)
        end
        local draw,apply = entry.draw,entry.apply
        entry.draw = function() draw() refresh() end
        entry.apply = function(value) apply(value) refresh() end
        row.MouseButton1Click:Connect(function() actions.openPopup(id) end)
        refresh()
    end
    local page = library.tabs[5]
    countLabel = make("TextLabel", page.left, "Count", 0, 0, 246, 28)
    page.left:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
    searchBox = make("TextBox", page.left, "PlayerSearch", 0,0,246,30)
    searchBox.LayoutOrder = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Font = Enum.Font.BuilderSansBold
    searchBox.TextSize = 13
    searchBox.TextColor3 = Color3.new(1,1,1)
    searchBox.PlaceholderText = "Search name or user ID"
    searchBox.PlaceholderColor3 = Color3.fromRGB(165,165,175)
    searchBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
    searchBox.BorderSizePixel = 1
    searchBox.BorderColor3 = Color3.fromRGB(60,60,60)
    roster = make("ScrollingFrame", page.left, "Roster", 0, 0, 246, 338)
    roster.LayoutOrder = 2
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        actions.filterRoster()
        roster.CanvasPosition = Vector2.new(0,0)
    end)
    roster.ScrollBarThickness = 4
    roster.AutomaticCanvasSize = Enum.AutomaticSize.Y
    roster.CanvasSize = UDim2.fromOffset(0, 0)
    local rows = Instance.new("UIListLayout")
    rows.SortOrder = Enum.SortOrder.Name
    rows.Padding = UDim.new(0, 5)
    rows.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local inset = Instance.new("UIPadding")
    inset.PaddingTop = UDim.new(0, 2)
    inset.PaddingBottom = UDim.new(0, 2)
    inset.PaddingRight = UDim.new(0, 4)
    inset.Parent = roster
    rows.Parent = roster
    local roles, roleBox = people:createGroup("right", "Assign role")
    roleBox.LayoutOrder = 0
    local teleport, teleportBox = people:createGroup("right", "Teleport")
    teleportBox.LayoutOrder = 1
    teleportButton = teleport:addButton({
        text = "Teleport to player",
        callback = actions.toggleTeleport,
    })
    spectateButton = teleport:addButton({ text = "Spectate", callback = actions.toggleSpectate })
    local stack = page.right:FindFirstChildOfClass("UIListLayout")
    if stack then
        stack.Padding = UDim.new(0, 11)
    end
    selectionLabel = make("TextLabel", page.right, "Selection", 0, 0, 246, 54)
    selectionLabel.LayoutOrder = 2
    selectionLabel.TextWrapped = true

    avatarPreview = make("ImageLabel", page.right, "AvatarPreview", 0, 0, 246, 100)
    avatarPreview.LayoutOrder = 3
    avatarPreview.BackgroundTransparency = 1
    avatarPreview.ScaleType = Enum.ScaleType.Fit
    avatarPreview.Image = ""
    avatarPreview.Visible = false

    for _, role in ipairs({ "Target", "Friendly", "None" }) do
        roles:addButton({
            text = role,
            callback = function()
                actions.assignRole(role)
            end,
        })
    end

    -- Settings / Presets
    local create = config:createGroup("left", "Saved configs")
    create:addTextbox({ text = "Name", flag = "config_name", skipflag = true })
    create:addButton({ text = "Create", callback = actions.createPreset })

    local configs = config:createGroup("left", "Config settings")
    configs:addConfigbox({ flag = configFlag, values = {}, skipflag = true })
    configs:addButton({ text = "Load", callback = actions.loadPreset })
    configs:addButton({ text = "Update", callback = actions.updatePreset })
    configs:addButton({ text = "Delete", callback = actions.deletePreset })
    configs:addButton({ text = "Refresh", callback = actions.refreshPresets })

    -- Settings / Appearance
    local ui = config:createGroup("right", "UI settings")
    ui:addToggle({ text = "Show Game Name", flag = "showGame", callback = actions.updateTitle }) --GAMENAME
    ui:addTextbox({
        text = "Menu Title",
        flag = "menutitle",
        value = Settings.menutitle,
        callback = actions.updateTitle,
    })
    ui:addTextbox({
        text = "Domain",
        flag = "menudomain",
        value = Settings.menudomain,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Domain Accent",
        flag = "domainaccent",
        ontop = true,
        color = Settings.domainaccent,
        callback = actions.updateTitle,
    })
    ui:addColorpicker({
        text = "Menu Accent",
        flag = "menuaccent",
        ontop = true,
        color = Settings.menuaccent,
        callback = actions.updateAccent,
    })

    local cursorRow = ui:addToggle({ text = "Custom Cursor", flag = "CustomCursor" })
    cursorRow:addColorpicker({
        text = "Cursor Colour",
        flag = "CursorColour",
        color = Settings.CursorColour,
        inline = true,
    })

    ui:addChoice("Logo", "LogoStyle", { "02", "02B" }, actions.logoStyle)
    local session = options:createGroup("right", "Session")
    session:addButton({
        text = "Style  •  " .. styles[index] .. "  >",
        callback = function() actions.nextStyle() end,
    })
    local service = game:GetService("TeleportService")
    local pending, rejoin
    local function failed(reason)
        pending = false
        rejoin.Text = "Rejoin"
        library:notify("Rejoin failed. Try again.")
        warn("ZERO rejoin: " .. tostring(reason))
    end
    rejoin = session:addButton({
        text = "Rejoin",
        callback = function()
            if pending then return end
            if runService:IsStudio() then
                library:notify("Rejoin requires a published game in the Roblox client.")
                return
            end
            pending = true
            rejoin.Text = "Rejoining..."
            local ok, err = pcall(function()
                if game.JobId ~= "" and #players:GetPlayers() > 1 then
                    service:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
                else
                    service:Teleport(game.PlaceId, localPlayer)
                end
            end)
            if not ok and pending then failed(err) end
        end,
    })
    connect(service.TeleportInitFailed, function(player, result, message, placeId)
        if pending and player == localPlayer and placeId == game.PlaceId then
            failed(message or result)
        end
    end)
end

local function getGameName()
    if cachedGameName then return cachedGameName end
    local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
    cachedGameName = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
    return cachedGameName
end



-- ────────────────────────────────────────────────────────────────────────
-- 2B. PREVIEW OVERLAY
-- ────────────────────────────────────────────────────────────────────────

-- The overlay stays visible when the menu is hidden.
local overlay = Instance.new("ScreenGui")
overlay.Name = "ZERO_RE_Overlay"
overlay.IgnoreGuiInset = true
overlay.ResetOnSpawn = false
overlay.Parent = menu.Parent
menu.DisplayOrder = 2
local ring = make("Frame", overlay, "Radius", 0, 0, 0, 0)
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.BackgroundTransparency = 1
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", ring)
stroke.Color = Settings.menuaccent
local label = make("TextLabel", overlay, "Selection", 0, 0, 220, 24)
label.AnchorPoint = Vector2.new(0.5, 0)
ring.Visible = Settings.showFov
label.Visible = Settings.preview

-- Mouse aim uses the current pointer position without changing cursor capture.
local windowActive = true
local guiService = game:GetService("GuiService")
local warnedMouse = false

local function movePointer(camera, part, cursor)
    local point, visible = camera:WorldToViewportPoint(part.Position)
    if not visible or point.Z <= 0 then
        return
    end

    local delta = Vector2.new(point.X, point.Y) - cursor
    if delta.Magnitude < 0.75 then
        return
    end

    local step = math.min(1, math.max(Settings.Smoothing, 1 / delta.Magnitude))
    if type(mousemoverel) == "function" then
        mousemoverel(delta.X * step, delta.Y * step)
    elseif not warnedMouse then
        warnedMouse = true
        library:notify("Mouse aim unavailable here. Camlock is available.")
        warn("ZERO: mousemoverel is unavailable")
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 3. FUNCTIONS AND CALLBACKS
-- ────────────────────────────────────────────────────────────────────────

function library:notify(message)
    status.Text = message
end

-- Menu appearance
-- Menu appearance
function actions.updateTitle()
    local title = flags.menutitle ~= "" and flags.menutitle or Theme.DefaultTitle
    local suffix = flags.menudomain ~= "" and flags.menudomain or Theme.DefaultDomain

    local function escape(value)
        return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end
    heading.Text = escape(title)
        .. '<font color="#'
        .. (flags.domainaccent or library.libColor):ToHex()
        .. '">'
        .. escape(suffix)
        .. "</font>"
        .. (flags.showGame and " • " .. escape(getGameName()) or "")
end

local function findOption(id)
    return library.options[id]
end

local changingHex = false

function actions.readHex()
    if changingHex then
        return
    end

    local hex = (flags.accentHex or ""):gsub("^#", "")
    if hex:match("^%x%x%x%x%x%x$") then
        local option = findOption("menuaccent")
        if option and not library.colorpicking then
            option.changeState(Color3.fromHex(hex))
        end
    end
end

function actions.updateAccent(color)
    local hex = findOption("accentHex")
    if hex and not changingHex and flags.accentHex ~= "#" .. color:ToHex() then
        changingHex = true
        hex.changeState("#" .. color:ToHex())
        changingHex = false
    end
    popupAccent.BackgroundColor3 = color
    for _, item in ipairs(popup:GetChildren()) do
        if item.Name == "Selected" then item.BackgroundColor3 = color end
    end
    stroke.Color = color
    library.libColor = color
    for _, button in ipairs(library.tabbuttons) do
        if button.element.Visible then button.Index.TextColor3 = color end
    end
    for _, item in ipairs(menuFrame:GetDescendants()) do
        if item.Name == "element" or item.Name == "accent" or item.Name == "fill" then
            item.BackgroundColor3 = color
        end
    end
end

function actions.refreshHint()
    actions.showKeys(Settings.showKeys)
end

function actions.showKeys(enabled)
    local menuKeyName = Settings.MenuKey.Name:gsub("(%l)(%u)", "%1 %2")
    status.Text = enabled and (menuKeyName .. "    /    Show or hide menu") or ""
end

-- Window dragging and menu visibility
local function draggable(frame)
    local activeInput, movement, origin, initialPosition
    frame.InputBegan:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            local fromTop = input.Position.Y - frame.AbsolutePosition.Y
            if fromTop > frame.AbsoluteSize.Y * 54 / 594 then return end
            activeInput = input
            origin = input.Position
            initialPosition = frame.Position
        end
    end)
    frame.InputChanged:Connect(function(input)
        if
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        then
            movement = input
        end
    end)
    connect(inputService.InputEnded, function(input)
        if input == activeInput then
            activeInput = nil
            movement = nil
        end
    end)
    connect(inputService.InputChanged, function(input)
        if activeInput and input == movement and not library.colorpicking then
            local delta = input.Position - origin
            frame.Position = UDim2.new(
                initialPosition.X.Scale,
                initialPosition.X.Offset + delta.X,
                initialPosition.Y.Scale,
                initialPosition.Y.Offset + delta.Y
            )
        end
    end)
end

function actions.onInputEnded(key)
    if key.KeyCode == Settings.MenuKey and not inputService:GetFocusedTextBox() then
        actions.closePopup()
        menu.Enabled = not menu.Enabled
        library.scrolling = false
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
    end
end


local function getConfigBox(flag)
    local option = library.options[flag]
    if option and option.type == "cfg" then
        return option
    end
    return nil
end

-- Profiles contain data only. Never execute the contents of a config file.
local folder, marker = "ZERO/Configs", "ZERO/last.txt"
local http = game:GetService("HttpService")
local disk = type(listfiles) == "function" and type(isfolder) == "function"
    and type(makefolder) == "function" and type(writefile) == "function"
    and type(readfile) == "function" and type(isfile) == "function"

local function validName(name)
    if type(name) ~= "string" or #name > 64 or not name:match("^[%w_%- ]+$")
        or name:match("^ ") or name:match(" $") then return false end
    local n = name:upper()
    return n ~= "CON" and n ~= "PRN" and n ~= "AUX" and n ~= "NUL"
        and not n:match("^COM%d$") and not n:match("^LPT%d$")
end

local function pack(value)
    if typeof(value) == "Color3" then
        return {rgb = {value.R, value.G, value.B}}
    elseif typeof(value) == "EnumItem" then
        return {enum = tostring(value):match("^(Enum%.%w+)%."), name = value.Name}
    end
    return value
end

local function unpackValue(value)
    if type(value) ~= "table" then return value end
    if value.rgb then
        local c = value.rgb
        for i = 1, 3 do assert(type(c[i]) == "number" and c[i] >= 0 and c[i] <= 1) end
        return Color3.new(c[1], c[2], c[3])
    end
    local kind = value.enum == "Enum.KeyCode" and Enum.KeyCode
        or value.enum == "Enum.UserInputType" and Enum.UserInputType
    assert(kind and type(value.name) == "string")
    local item = kind[value.name]
    assert(typeof(item) == "EnumItem")
    return item
end

local function scan()
    for _, dir in ipairs({"ZERO", folder}) do
        if not isfolder(dir) then makefolder(dir) end
    end
    local files = {}
    for _, path in ipairs(listfiles(folder)) do
        local file = path:gsub("\\", "/"):match("([^/]+)$")
        local name = file and file:match("^(.-)%.[Jj][Ss][Oo][Nn]$")
        if validName(name) and isfile(folder .. "/" .. file) then
            files[name] = folder .. "/" .. file
        end
    end
    presets = files
end

function library:refreshConfigs()
    if disk and not pcall(scan) then
        self:notify("Cannot read " .. folder)
        return false
    end
    local names = {}
    for name in pairs(presets) do table.insert(names, name) end
    table.sort(names)
    if #names == 0 then flags[configFlag] = "" end
    getConfigBox(configFlag).refresh(names)
    return true
end

local function remember(name, verb)
    if disk and not pcall(writefile, marker, name) then
        library:notify(verb .. " but could not set startup config")
    else
        library:notify(verb .. (disk and " • " or " (session only) • ") .. name)
    end
end

local function savePreset(create)
    local name = create and (flags.config_name or ""):match("^%s*(.-)%s*$") or flags[configFlag]
    if not validName(name) then
        library:notify("Use 1-64 letters, numbers, spaces, - or _")
        return
    end
    if not library:refreshConfigs() then return end
    if create then
        for other in pairs(presets) do
            if other:lower() == name:lower() then
                library:notify("Name already in use")
                return
            end
        end
    elseif not presets[name] then
        library:notify("Select an existing config")
        return
    end
    local saved = {
        version = 1, values = {}, modes = {},
        filter = Settings.HighlightFilter, lockMode = Settings.LockMode,
        targetLineColour = pack(Settings.TargetLineColour),
        walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
    }
    for key, option in pairs(library.options) do
        if not option.skipflag and not bindings[key] then saved.values[key] = pack(flags[key]) end
    end
    for id, entry in pairs(bindings) do
        saved.modes[id] = {mode = entry.mode, key = pack(entry.key), armed = entry.armed}
    end
    if disk then
        local path = presets[name] or folder .. "/" .. name .. ".json"
        local ok = pcall(function()
            assert(not create or not isfile(path))
            local data = http:JSONEncode(saved)
            writefile(path, data)
            assert(readfile(path) == data)
        end)
        if not ok then
            library:notify("Could not save " .. name)
            return
        end
        presets[name] = path
    else
        presets[name] = saved
    end
    if not library:refreshConfigs() then return end
    getConfigBox(configFlag).changeState(name)
    remember(name, "Saved")
end

local function decodePreset(source)
    local saved = disk and http:JSONDecode(readfile(source)) or source
    assert(saved.version == 1 and type(saved.values) == "table" and type(saved.modes) == "table")
    assert(saved.lockMode == "Camlock" or saved.lockMode == "Mouse aim")
    assert(table.find({"All","Target","Friendly","Unassigned","None"}, saved.filter))
    assert(type(saved.walls) == "boolean" and type(saved.accessories) == "boolean")
    local colour = unpackValue(saved.targetLineColour)
    assert(colour == nil or typeof(colour) == "Color3")
    local values, modes = {}, {}
    for key, raw in pairs(saved.values) do
        local option = library.options[key]
        if option and not option.skipflag and not bindings[key] then
            local value = unpackValue(raw)
            assert(typeof(value) == typeof(flags[key]))
            if option.type == "choice" then assert(table.find(option.values, value)) end
            values[key] = value
        end
    end
    for id, info in pairs(saved.modes) do
        if bindings[id] then
            assert(table.find({"Always","Toggle","Hold"}, info.mode) and type(info.armed) == "boolean")
            local key = unpackValue(info.key)
            assert(key == nil or typeof(key) == "EnumItem")
            modes[id] = {mode = info.mode, key = key, armed = info.armed}
        end
    end
    return saved, values, modes, colour
end

function library:loadConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    local ok, saved, values, modes, colour = pcall(decodePreset, presets[name])
    if not ok then
        self:notify("Unreadable or invalid config • " .. name)
        return
    end
    Settings.LockMode, Settings.HighlightFilter = saved.lockMode, saved.filter
    Settings.TargetLineColour = colour
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(values) do self.options[key].changeState(value) end
    for id, details in pairs(modes) do
        local entry = bindings[id]
        entry.mode, entry.key, entry.held = details.mode, details.key, false
        self.options[id].changeState(details.armed)
    end
    actions.updateTitle()
    remember(name, "Loaded")
end

function library:deleteConfig()
    local name = flags[configFlag]
    if not presets[name] then
        self:notify("Select a config")
        return
    end
    if disk then
        local ok = pcall(function()
            delfile(presets[name])
            assert(not isfile(presets[name]))
        end)
        if not ok then
            self:notify("Could not delete " .. name)
            return
        end
        local read, last = pcall(readfile, marker)
        if read and last == name then pcall(writefile, marker, "") end
    end
    presets[name] = nil
    if self:refreshConfigs() then self:notify("Config deleted") end
end

function actions.startConfigs()
    if not disk then
        library:notify("File access unavailable • session only")
        return
    end
    if not library:refreshConfigs() then return end
    local ok, name = pcall(readfile, marker)
    if ok and presets[name] then
        getConfigBox(configFlag).changeState(name)
        library:loadConfig()
    end
end

function actions.createPreset()
    savePreset(true)
end

function actions.updatePreset()
    savePreset(false)
end

function actions.loadPreset()
    library:loadConfig()
end

function actions.deletePreset()
    library:deleteConfig()
end

function actions.refreshPresets()
    library:refreshConfigs()
end

-- ────────────────────────────────────────────────────────────────────────
-- AIMBOT MODULE: TARGET SELECTION & APPLICATION
-- ────────────────────────────────────────────────────────────────────────

local candidates = {}
local allowed = {}
local stickyPart = nil
local stickyUntil = 0

-- ────────────────────────────────────────────────────────────────────────
-- 1. TARGET POOL MANAGEMENT
-- ────────────────────────────────────────────────────────────────────────

local function rebuildCandidates(rows)
    candidates = {}
    allowed = {}
    -- Keep unmarked players available as fallbacks.
    for p in pairs(rows) do
        if p ~= localPlayer and listRoles[p.UserId] ~= "Friendly" then
            candidates[#candidates + 1] = p
            allowed[p] = true
        end
    end
end

local function eligible(p)
    if not allowed[p] then return false end
    
    -- Team Check Logic
    if not Settings.TeamCheck then return true end
    
    -- Neutral players bypass team check
    if localPlayer.Neutral or p.Neutral then return true end
    
    -- If team is missing, assume eligible
    if not localPlayer.Team or not p.Team then return true end
    
    return localPlayer.Team ~= p.Team
end

-- ────────────────────────────────────────────────────────────────────────
-- 2. TARGET ACQUISITION (THE BRAIN)
-- ────────────────────────────────────────────────────────────────────────

local function GetClosestTarget(camera, cursor, previous, now)
    if not camera then return nil, false end

    local char = localPlayer and localPlayer.Character
    local myRoot = Settings.PrioritiseClosest and char and char:FindFirstChild("HumanoidRootPart")
    
    -- If prioritizing closest, we need a valid root to calculate distance
    if Settings.PrioritiseClosest and (not myRoot or not myRoot:IsA("BasePart")) then
        return nil, false
    end

    cursor = cursor or inputService:GetMouseLocation()
    local bestScore = math.huge
    local targetPart = nil
    local radius2 = Settings.VisualFOV * Settings.VisualFOV
    
    -- Pre-allocate RaycastParams for Line of Sight
    local sightParams
    if Settings.VisibleCheck then
        sightParams = RaycastParams.new()
        sightParams.FilterType = Enum.RaycastFilterType.Exclude
        sightParams.FilterDescendantsInstances = {camera}
        if char then table.insert(sightParams.FilterDescendantsInstances, char) end
        sightParams.IgnoreWater = true
    end

    local function checkCharacter(character)
        if not character or not character:IsDescendantOf(workspace) then
            return nil, false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local part = character:FindFirstChild(Settings.AimPart)
        
        -- Health & Part Validation
        if not humanoid or (Settings.HealthCheck and humanoid.Health <= 15) then
            return nil, false
        end
        if not part or not part:IsA("BasePart") then
            return nil, false
        end

        -- Screen Projection
        local pos, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen or pos.Z <= 0 then
            return nil, false
        end

        -- 2D Distance from Crosshair
        local dx = pos.X - cursor.X
        local dy = pos.Y - cursor.Y
        local score = dx * dx + dy * dy

        -- Sticky Logic: Is this our current locked target?
        local isSticky = (part == previous) and (score <= radius2 or (now and now < stickyUntil))
        
        -- Reject if outside FOV and not sticky
        if score > radius2 and not isSticky then
            return nil, false
        end

        -- Line of Sight Check
        if sightParams then
            local origin = camera.CFrame.Position
            local dir = part.Position - origin
            local dist = dir.Magnitude
            
            -- Cheap culling: Skip if behind camera or too far
            if dir:Dot(camera.CFrame.LookVector) > 0 and dist < 500 then
                local hit = workspace:Raycast(origin, dir, sightParams)
                if hit and not hit.Instance:IsDescendantOf(character) then
                    return nil, false
                end
            end
        end

        -- If sticky, return immediately (Priority)
        if isSticky then
            return part, score <= radius2
        end

        -- Scoring: Update if better than current best
        if Settings.PrioritiseClosest then
            local otherRoot = character:FindFirstChild("HumanoidRootPart")
            if not otherRoot or not otherRoot:IsA("BasePart") then
                return nil, false
            end
            local offset = otherRoot.Position - myRoot.Position
            score = offset:Dot(offset)
        end

        if score < bestScore then
            bestScore = score
            targetPart = part
        end
        return nil, false
    end

    if not Settings.TargetPlayers then
        return nil, false
    end

    -- Sticky aim applies within each priority group. A marked player
    -- in range always takes precedence over an unmarked lock.
    local gracePart
    for pass = 1, 2 do
        for _, player in ipairs(candidates) do
            local marked = listRoles[player.UserId] == "Target"
            if marked == (pass == 1) and eligible(player) then
                local locked, inside = checkCharacter(player.Character)
                if locked then
                    if inside or not marked then return locked, inside end
                    gracePart = locked
                end
            end
        end
        if targetPart then return targetPart, true end
    end
    return gracePart, false

end

-- ────────────────────────────────────────────────────────────────────────
-- 3. VISUAL OVERLAYS
-- ────────────────────────────────────────────────────────────────────────

local function newLine(name)
    local line = make("Frame", overlay, name, 0, 0, 0, 1)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Visible = false
    return line
end

local function drawLine(line, x, y, point, colour)
    local dx, dy = point.X - x, point.Y - y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then
        line.Visible = false
        return
    end
    line.Position = UDim2.fromOffset(x + dx / 2, y + dy / 2)
    line.Size = UDim2.fromOffset(length, 1)
    line.Rotation = math.deg(math.atan2(dy, dx))
    if line.BackgroundColor3 ~= colour then
        line.BackgroundColor3 = colour
    end
    line.Visible = true
end

local targetLine = newLine("TargetSnapLine")

local function drawTarget(camera, cursor, part)
    if Settings.TargetLine and camera and part and part.Parent then
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if visible and point.Z > 0 then
            drawLine(
                targetLine,
                cursor.X,
                cursor.Y,
                point,
                Settings.TargetLineColour or Settings.TargetColour
            )
            return
        end
    end
    if targetLine.Visible then
        targetLine.Visible = false
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 4. MAIN UPDATE LOOP (THE HAND)
-- ────────────────────────────────────────────────────────────────────────

local lastCursor, lastRadius, nextPreview = nil, nil, 0
local ringShown, labelShown = ring.Visible, label.Visible

function actions.updatePreview()
    -- Sync UI Visibility
    if ringShown ~= flags.showFov then
        ringShown = flags.showFov
        ring.Visible = ringShown
        lastRadius = nil
    end
    if labelShown ~= flags.preview then
        labelShown = flags.preview
        label.Visible = labelShown
        lastCursor, nextPreview = nil, 0
    end
    if not Settings.TargetLine and targetLine.Visible then
        targetLine.Visible = false
    end
    
    -- Early Exit if disabled and no visuals needed
    if not Settings.Enabled and not ringShown and not labelShown and not Settings.TargetLine then
        stickyPart, stickyUntil = nil, 0
        return
    end

    local camera = workspace.CurrentCamera
    local aiming = Settings.Enabled
        and camera
        and windowActive
        and not watching
        and not guiService.MenuIsOpen
        and not inputService:GetFocusedTextBox()
    
    local stickyActive = aiming and Settings.LockMode == "Mouse aim" and Settings.StickyAim
    if not stickyActive then
        stickyPart, stickyUntil = nil, 0
    end

    local cursor = inputService:GetMouseLocation()
    local radius = flags.VisualFOV
    
    -- Update FOV Ring Position/Size
    if lastCursor ~= cursor or lastRadius ~= radius then
        if ringShown then
            ring.Position = UDim2.fromOffset(cursor.X, cursor.Y)
            if lastRadius ~= radius then
                ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
            end
        end
        if labelShown then
            label.Position = UDim2.fromOffset(cursor.X, cursor.Y + radius + 6)
        end
        lastCursor, lastRadius = cursor, radius
    end

    local now = os.clock()
    
    -- Throttle preview updates if not aiming
    if not aiming and not Settings.TargetLine then
        if not labelShown or now < nextPreview then
            return
        end
        nextPreview = now + 0.1
    end

    -- CORE: Get Target
    local part, inside = GetClosestTarget(camera, cursor, stickyPart, now)
    
    -- Update Sticky State
    if stickyActive then
        stickyPart = part
        if inside then
            stickyUntil = now + Settings.StickyTime
        end
    end

    -- Visuals
    if Settings.TargetLine then
        drawTarget(camera, cursor, part)
    end
    if flags.preview then
        local name = part and part.Parent.Name or "No target"
        if label.Text ~= name then
            label.Text = name
        end
    end

    -- CORE: Apply Aim
    if aiming and part and camera then
        if Settings.LockMode == "Mouse aim" then
            -- Requires a mouse hook utility (e.g., from a library)
            movePointer(camera, part, cursor)
        else
            -- Camera Lerp
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, part.Position),
                Settings.Smoothing
            )
        end
    end
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. DEBUG / UTILITY
-- ────────────────────────────────────────────────────────────────────────

function actions.checkTarget()
    local part = GetClosestTarget(workspace.CurrentCamera)
    library:notify(part and part.Parent.Name or "No eligible target in FOV")
end
local playerRows = {}

local function roleColour(person)
    local role = listRoles[person.UserId]
    if role == "Target" then
        return Settings.TargetColour
    end
    if role == "Friendly" then
        return Settings.FriendlyColour
    end
    return Settings.NormalColour
end

local function displayName(person)
    if Settings.NameMode == "Username" then
        return person.Name
    end
    if Settings.NameMode == "Both" then
        return person.DisplayName .. " (@" .. person.Name .. ")"
    end
    return person.DisplayName
end

local function updateAvatar(person)
    local id = person and person.UserId
    if avatarUserId == id then
        return
    end
    avatarUserId = id
    avatarPreview.Visible = id ~= nil
    avatarPreview.Image = id and ("rbxthumb://type=Avatar&id=%d&w=420&h=420"):format(id) or ""
end

-- Read only explicitly shared server information. Player location is unrelated.
do
    local storage = game:GetService("ReplicatedStorage")
    local roots = {Africa=true, America=true, Antarctica=true, Arctic=true, Asia=true,
        Atlantic=true, Australia=true, Europe=true, Indian=true, Pacific=true, Etc=true}
    local function zone(text)
        if type(text) ~= "string" then return end
        text = text:gsub("<[^>]*>", "")
        for root, location in text:gmatch("(%a+)/([%w_+%-/]+)") do
            if roots[root] and location:match("^%a") then
                return root .. "/" .. location
            end
        end
        return
    end
    local cached, nextScan = nil, 0
    local function visibleZone(label)
        if not label:IsDescendantOf(playerGui) or label:IsDescendantOf(menu)
            or label:IsDescendantOf(overlay) then return end
        if label.TextTransparency >= 1 then return end
        local name = zone(label.Text)
        if not name then return end
        local node = label
        while node and node ~= playerGui do
            if node:IsA("GuiObject") and not node.Visible then return end
            if node:IsA("ScreenGui") and not node.Enabled then return end
            local key = node.Name:lower()
            if key:find("chat",1,true) or key:find("timezonepicker",1,true) then return end
            node = node.Parent
        end
        return name
    end
    local function sharedRegion()
        for _, container in ipairs({storage, workspace, game}) do
            for _, key in ipairs({"ServerRegion","ServerTimezone","ServerTimeZone","ServerLocation"}) do
                local code = container:GetAttribute(key)
                if not code then
                    local value = container:FindFirstChild(key)
                    if value and value:IsA("StringValue") then code = value.Value end
                end
                local name = zone(code)
                if name then return name end
                if type(code) == "string" and code:match("^%a%a%a?$") then return code:upper() end
            end
        end
        -- Reuse the game's own visible timezone label. Never convert it to a data centre code.
        if cached then
            local name = visibleZone(cached)
            if name then return name end
            cached, nextScan = nil, 0
        end
        if os.clock() >= nextScan then
            nextScan = os.clock() + 5
            for _, item in ipairs(playerGui:GetDescendants()) do
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    local name = visibleZone(item)
                    if name then
                        cached = item
                        return name
                    end
                end
            end
        end
        return "—"
    end
    function actions.updateNetwork()
        local row = playerRows[localPlayer]
        if not row then return end
        local ok, seconds = pcall(function() return localPlayer:GetNetworkPing() end)
        local ping = "—"
        if ok and type(seconds) == "number" and seconds >= 0 and seconds < math.huge then
            ping = tostring(math.floor(seconds * 1000 + 0.5)) .. " ms"
        end
        local region = sharedRegion()
        local display = region:find("/",1,true) and region or ("Server " .. region)
        row.Network.Text = display .. " • " .. ping
    end
end

function actions.filterRoster()
    local q = searchBox.Text:lower():match("^%s*@?(.-)%s*$")
    local shown, total = 0, 0
    for person, entry in pairs(playerRows) do
        total = total + 1
        entry.Visible = q == "" or person.Name:lower():find(q,1,true) ~= nil
            or person.DisplayName:lower():find(q,1,true) ~= nil
            or tostring(person.UserId):find(q,1,true) ~= nil
        if entry.Visible then shown = shown + 1 end
    end
    countLabel.Text = q == "" and ("Connected players  •  " .. total)
        or ("Matches  " .. shown .. " / " .. total)
end

-- Draw a small crown without relying on emoji fonts. Only one row gets the perimeter light.
do
    local ownerRow, trail, clock
    function actions.decorateRow(person, entry)
        if person.UserId ~= 1027452836 then return end
        ownerRow, trail, clock = entry, {}, 0
        local violet = Color3.fromRGB(146, 56, 255)
        local core = Color3.fromRGB(203, 145, 255)
        local crown = make("Frame", entry, "Crown", 0, 0, 18, 11)
        crown.Position = UDim2.new(0.5,-9,0,2)
        crown.BackgroundTransparency = 1
        crown.ZIndex = 5
        -- Layer translucent violet light behind the crisp crown silhouette.
        local function crownBar(x,y,w,h,angle)
            local function layer(name,spread,tint,opacity,z)
                local bar = make("Frame",crown,name,x-spread,y-spread,w+2*spread,h+2*spread)
                bar.BackgroundColor3 = tint
                bar.BackgroundTransparency = 1-opacity
                bar.ZIndex = z
                bar.Rotation = angle or 0
                if spread > 0 then
                    Instance.new("UICorner",bar).CornerRadius = UDim.new(0,spread+1)
                end
            end
            layer("Halo",4,violet,0.065,1)
            layer("Bloom",2,violet,0.19,2)
            layer("Rim",1,violet,0.52,3)
            layer("Core",0,core,1,4)
        end
        crownBar(2,9,14,1)
        crownBar(2,6,14,2)
        crownBar(1,3,3,5,-19)
        crownBar(14,3,3,5,19)
        crownBar(7,3,4,4,45)
        crownBar(8,0,2,2,45)
        crownBar(0,1,2,2)
        crownBar(16,1,2,2)
        for i=1,16 do
            local bit = make("Frame",entry,"Trail",0,0,5,2)
            bit.AnchorPoint = Vector2.new(0.5,0.5)
            bit.BackgroundTransparency = ((i-1)/16)^0.8
            bit.ZIndex = 4
            trail[i] = bit
        end
    end
    connect(runService.RenderStepped,function(dt)
        if not ownerRow or not ownerRow.Parent or not ownerRow.Visible or not menu.Enabled
            or not roster.Parent.Parent.Visible then return end
        local w,h = ownerRow.AbsoluteSize.X-6,ownerRow.AbsoluteSize.Y-6
        if w <= 0 or h <= 0 then return end
        local length = 2*(w+h)
        clock = (clock+dt/4.2)%1
        for i,bit in ipairs(trail) do
            local d = (clock*length-(i-1)*3)%length
            local x,y,angle
            if d<w then x,y,angle=d,0,0
            elseif d<w+h then x,y,angle=w,d-w,90
            elseif d<2*w+h then x,y,angle=2*w+h-d,h,0
            else x,y,angle=0,length-d,90 end
            bit.Position = UDim2.fromOffset(x+3,y+3)
            bit.Rotation = angle
            bit.BackgroundColor3 = library.libColor:Lerp(Color3.new(1,1,1),0.8/i)
        end
    end)
end

local function updateRows()
    updateAvatar(selectedPlayer)
    roster.ScrollBarImageColor3 = Settings.menuaccent
    for person, entry in pairs(playerRows) do
        local selected = person == selectedPlayer
        entry.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        entry.BorderColor3 = (selected or entry:GetAttribute("Hovered")) and Settings.menuaccent
            or Color3.fromRGB(60, 60, 60)
        entry.Accent.Visible = selected
        entry.Accent.BackgroundColor3 = Settings.menuaccent
        entry.User.Text = person.DisplayName .. " (@" .. person.Name .. ")"
        entry.Role.Text = person == localPlayer and "YOU" or (listRoles[person.UserId] or "None")
        entry.Role.TextColor3 = listRoles[person.UserId] and roleColour(person)
            or Color3.fromRGB(190, 190, 195)
    end
    if selectedPlayer then
        selectionLabel.Text = "@"
            .. selectedPlayer.Name
            .. "\n"
            .. (
                selectedPlayer == localPlayer and "YOU"
                or listRoles[selectedPlayer.UserId]
                or "None"
            )
            .. "\nID  " .. tostring(selectedPlayer.UserId)
    else
        selectionLabel.Text = "Select a player"
    end
end

function actions.assignRole(role)
    if not selectedPlayer or selectedPlayer == localPlayer then
        library:notify("Select another player first")
        return
    end
    if role == "None" then
        listRoles[selectedPlayer.UserId] = nil
    else
        listRoles[selectedPlayer.UserId] = role
    end
    rebuildCandidates(playerRows)
    updateRows()
end

do
    local follow

    function actions.stopTeleport()
        if follow then
            follow:Disconnect()
            follow = nil
            teleportButton.Text = "Teleport to player"
        end
    end

    local function liveRoot(person)
        local character = person.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if
            humanoid
            and humanoid.Health > 0
            and root
            and root:IsA("BasePart")
            and root:IsDescendantOf(workspace)
        then
            return root
        end
        return nil
    end


    
    local previousSubject, previousType, previousCamera, observedSubject

    local function subject(person)
        local character = person.Character
        if not character then
            return nil
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health <= 0 then
            return nil
        end
        return humanoid or character:FindFirstChild("HumanoidRootPart")
    end

    function actions.stopSpectate()
        if not watching then
            return
        end
        watching:Disconnect()
        watching = nil
        local camera = workspace.CurrentCamera
        if camera and camera == previousCamera then
            local restore = previousSubject
            if not restore or not restore.Parent then
                restore = subject(localPlayer)
            end
            if restore then
                camera.CameraSubject = restore
            end
            camera.CameraType = previousType
        end
        previousCamera, previousSubject, previousType, observedSubject = nil, nil, nil, nil
        spectateButton.Text = "Spectate"
    end

    function actions.toggleSpectate()
        if watching then
            actions.stopSpectate()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer or target.Parent ~= players then
            library:notify("Select another player first")
            return
        end
        if not workspace.CurrentCamera or not subject(target) then
            library:notify("Wait for the player to spawn")
            return
        end
        actions.stopTeleport()

        local function updateView()
            if target ~= selectedPlayer or target.Parent ~= players then
                actions.stopSpectate()
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
            if camera ~= previousCamera then
                previousCamera = camera
                previousSubject = camera.CameraSubject
                previousType = camera.CameraType
                observedSubject = nil
                camera.CameraType = Enum.CameraType.Custom
            end

            local nextSubject = subject(target)
            if
                nextSubject
                and (nextSubject ~= observedSubject or camera.CameraSubject ~= nextSubject)
            then
                camera.CameraSubject = nextSubject
            end
            observedSubject = nextSubject
            spectateButton.Text = nextSubject and "Stop spectating" or "Stop (waiting for spawn)"
        end
        watching = runService.Heartbeat:Connect(updateView)
        updateView()
    end

    function actions.stopPlayerActions()
        actions.stopTeleport()
        actions.stopSpectate()
    end

    function actions.toggleTeleport()
        if follow then
            actions.stopTeleport()
            return
        end

        local target = selectedPlayer
        if not target or target == localPlayer then
            library:notify("Select another player first")
            return
        end

        local root, destination = liveRoot(localPlayer), liveRoot(target)
        if not root or not destination then
            library:notify("Both characters must be alive and loaded")
            return
        end
        actions.stopSpectate()
        teleportButton.Text = "Stop following"
        follow = runService.RenderStepped:Connect(function()
            if
                selectedPlayer ~= target
                or target.Parent ~= players
                or liveRoot(localPlayer) ~= root
                or liveRoot(target) ~= destination
            then
                actions.stopTeleport()
                return
            end
            root.CFrame = destination.CFrame
        end)
    end
end

local function refreshPlayers(exclude)
    if exclude then
        if selectedPlayer == exclude then
            actions.stopPlayerActions()
            selectedPlayer = nil
        end
        listRoles[exclude.UserId] = nil
        if playerRows[exclude] then
            playerRows[exclude]:Destroy()
        end
        playerRows[exclude] = nil
    end

    local count = 0
    for _, person in ipairs(players:GetPlayers()) do
        if person ~= exclude then
            count = count + 1
            if not playerRows[person] then
                local top = person.UserId == 1027452836 and 13 or 0
                local entry = make("TextButton", roster, person.Name, 0, 0, 236, 40 + top)
                actions.decorateRow(person,entry)
                entry.AutoButtonColor = false
                entry.BorderSizePixel = 1
                local gradient = Instance.new("UIGradient")
                gradient.Rotation = 90
                gradient.Color =
                    ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
                gradient.Parent = entry
                make("Frame", entry, "Accent", 0, 0, 3, 40 + top)
                entry.MouseEnter:Connect(function()
                    entry:SetAttribute("Hovered", true)
                    entry.BorderColor3 = Settings.menuaccent
                end)
                entry.MouseLeave:Connect(function()
                    entry:SetAttribute("Hovered", false)
                    if person ~= selectedPlayer then
                        entry.BorderColor3 = Color3.fromRGB(60, 60, 60)
                    end
                end)
                local userText = make("TextLabel", entry, "User", 8, 1 + top, 222, 19)
                local roleText = make("TextLabel", entry, "Role", 8, 20 + top, 92, 18)
                if person == localPlayer then
                    roleText.Size = UDim2.fromOffset(34,18)
                    local network = make("TextLabel", entry, "Network", 42, 20 + top, 155, 18)
                    network.BackgroundTransparency = 1
                    network.TextSize = 12
                    network.TextScaled = true
                    network.TextWrapped = false
                    local limit = Instance.new("UITextSizeConstraint",network)
                    limit.MinTextSize = 7
                    limit.MaxTextSize = 12
                    network.TextXAlignment = Enum.TextXAlignment.Right
                    network.TextColor3 = Color3.fromRGB(205,205,218)
                end
                for _, line in ipairs({ userText, roleText }) do
                    line.BackgroundTransparency = 1
                    line.TextTruncate = Enum.TextTruncate.AtEnd
                    line.TextXAlignment = Enum.TextXAlignment.Left
                    line.Font = Enum.Font.Code
                    line.TextStrokeTransparency = 0
                    line.TextSize = 13
                end
                entry.Activated:Connect(function()
                    if selectedPlayer ~= person then
                        actions.stopPlayerActions()
                    end
                    selectedPlayer = person
                    updateRows()
                end)
                playerRows[person] = entry
            end
        end
    end
    rebuildCandidates(playerRows)
    actions.filterRoster()
    updateRows()
end

local highlights = {}
local nameTags = {}

local markers = {}

local function discard(cache, person)
    local item = cache[person]
    if item then
        item:Destroy()
        cache[person] = nil
    end
end

local function removeMarker(person)
    local marker = markers[person]
    if not marker then
        return
    end
    if marker.box then
        marker.box:Destroy()
    end
    if marker.line then
        marker.line:Destroy()
    end
    markers[person] = nil
end

local function RemoveHighlight(person)
    discard(highlights, person)
    discard(nameTags, person)
    removeMarker(person)
end

local function ClearHighlights()
    for person in pairs(highlights) do
        discard(highlights, person)
    end
    for person in pairs(nameTags) do
        discard(nameTags, person)
    end
    for person in pairs(markers) do
        removeMarker(person)
    end
end

local function updateOutline(otherPlayer, character)
    local colour = roleColour(otherPlayer)
    local highlight = highlights[otherPlayer]

    if not highlight or highlight.Parent ~= character then
        discard(highlights, otherPlayer)

        highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.Adornee = character

        highlight.FillTransparency = 0.8
        highlight.OutlineTransparency = 0
        highlight.Parent = character

        highlights[otherPlayer] = highlight
    end

    local depth = Settings.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded
    if highlight.DepthMode ~= depth then
        highlight.DepthMode = depth
    end
    if highlight.FillColor ~= colour then
        highlight.FillColor = colour
    end
    if highlight.OutlineColor ~= colour then
        highlight.OutlineColor = colour
    end
end

local function updateName(otherPlayer, character)
    local head = character:FindFirstChild("Head")
    local nameTag = nameTags[otherPlayer]

    if nameTag and nameTag.Adornee ~= head then
        nameTag:Destroy()
        nameTags[otherPlayer] = nil
        nameTag = nil
    end
    if head and not nameTag then
        nameTag = Instance.new("BillboardGui")
        nameTag.Name = "PlayerNameTag"
        nameTag.Adornee = head
        nameTag.Size = UDim2.fromOffset(180, 25)
        nameTag.StudsOffset = Vector3.new(0, 2, 0)

        nameTag.MaxDistance = 0 -- Range is handled centrally in updatePerson.
        nameTag.Parent = head

        local tagText = Instance.new("TextLabel")

        tagText.Name = "NameLabel"
        tagText.Size = UDim2.fromScale(1, 1)
        tagText.BackgroundTransparency = 1
        tagText.TextStrokeTransparency = 0.2
        tagText.Font = Enum.Font.Code
        tagText.TextSize = 14
        tagText.Parent = nameTag

        nameTags[otherPlayer] = nameTag
    end
    if nameTag then
        if nameTag.AlwaysOnTop ~= Settings.ThroughWalls then
            nameTag.AlwaysOnTop = Settings.ThroughWalls
        end

        local nameLabel = nameTag:FindFirstChild("NameLabel")
        if nameLabel then
            local name = displayName(otherPlayer)
            if nameLabel.Text ~= name then
                nameLabel.Text = name
            end
            if nameLabel.TextColor3 ~= Settings.NameColour then
                nameLabel.TextColor3 = Settings.NameColour
            end
        end
    end
end

local function updateMarker(person, character, humanoid)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then
        removeMarker(person)
        return
    end
    local marker = markers[person] or {}
    markers[person] = marker
    marker.root = root
    marker.colour = roleColour(person)
    marker.visible = Settings.ThroughWalls
    local camera = workspace.CurrentCamera
    if not marker.visible and camera then
        local ignore = { character }
        if localPlayer.Character then
            table.insert(ignore, localPlayer.Character)
        end
        marker.visible = #camera:GetPartsObscuringTarget({ root.Position }, ignore) == 0
    end

    if Settings.SnapLines then
        marker.line = marker.line or newLine("PlayerSnapLine")
    elseif marker.line then
        marker.line:Destroy()
        marker.line = nil
    end

    if Settings.BoxESP then
        if not marker.box then
            local box = make("Frame", overlay, "PlayerBox", 0, 0, 0, 0)
            box.BackgroundTransparency = 1
            box.Visible = false
            marker.box = box
            marker.stroke = Instance.new("UIStroke")
            marker.stroke.Thickness = 1
            marker.stroke.Parent = box
        end
        marker.stroke.Color = marker.colour
        local head = character:FindFirstChild("Head")
        local leg = character:FindFirstChild("Left Leg")
        marker.top = head and (head.Position.Y - root.Position.Y + head.Size.Y / 2) or 2.5
        marker.bottom = root.Size.Y / 2 + humanoid.HipHeight + (leg and leg.Size.Y or 0)
        marker.width = math.max(root.Size.X, (marker.top + marker.bottom) * 0.6)
    elseif marker.box then
        marker.box:Destroy()
        marker.box, marker.stroke = nil, nil
    end
end

local function updatePerson(person)
    local character = person.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        RemoveHighlight(person)
        return
    end
    if Settings.ESPDistanceCheck then
        local camera = workspace.CurrentCamera
        local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
        if not camera or not root or not root:IsA("BasePart")
            or (root.Position - camera.CFrame.Position).Magnitude > Settings.ESPDistance then
            RemoveHighlight(person)
            return
        end
    end
    if Settings.ShowESP then
        updateOutline(person, character)
    else
        discard(highlights, person)
    end
    if Settings.NameESP then
        updateName(person, character)
    else
        discard(nameTags, person)
    end
    if Settings.SnapLines or Settings.BoxESP then
        updateMarker(person, character, humanoid)
    else
        removeMarker(person)
    end
end

local function renderMarkers()
    if not next(markers) then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    for person, marker in pairs(markers) do
        local root = marker.root
        local point, visible
        if camera and marker.visible and root.Parent and root.Parent == person.Character then
            point, visible = camera:WorldToViewportPoint(root.Position)
        end
        if marker.line then
            if visible and Settings.SnapLines then
                drawLine(marker.line, viewport.X / 2, viewport.Y, point, marker.colour)
            else
                marker.line.Visible = false
            end
        end
        local box = marker.box
        if box then
            if visible and Settings.BoxESP then
                local top =
                    camera:WorldToViewportPoint(root.Position + Vector3.new(0, marker.top, 0))
                local bottom =
                    camera:WorldToViewportPoint(root.Position - Vector3.new(0, marker.bottom, 0))
                local side = camera:WorldToViewportPoint(
                    root.Position + camera.CFrame.RightVector * marker.width
                )
                local width = math.abs(side.X - point.X)
                local height = math.abs(bottom.Y - top.Y)
                box.Visible = top.Z > 0 and bottom.Z > 0 and height >= 1 and width >= 1
                if box.Visible then
                    box.Position = UDim2.fromOffset(point.X - width / 2, math.min(top.Y, bottom.Y))
                    box.Size = UDim2.fromOffset(width, height)
                end
            else
                box.Visible = false
            end
        end
    end
end

local function matchesFilter(person)
    local filter = Settings.HighlightFilter
    local role = listRoles[person.UserId]
    if filter == "All" then
        return true
    end
    if filter == "Unassigned" then
        return role == nil
    end
    if filter == "None" then
        return false
    end
    return role == filter
end

local rowAccent, rowTarget, rowFriendly
local highlightTimer = 0

local function updateHighlights(delta)
    highlightTimer = highlightTimer + delta
    if highlightTimer < 0.1 then
        return
    end
    highlightTimer = 0
    if
        menu.Enabled
        and roster.Parent.Parent.Visible
        and (
            rowAccent ~= Settings.menuaccent
            or rowTarget ~= Settings.TargetColour
            or rowFriendly ~= Settings.FriendlyColour
        )
    then
        rowAccent, rowTarget, rowFriendly =
            Settings.menuaccent, Settings.TargetColour, Settings.FriendlyColour
        updateRows()
    end
    if not (Settings.ShowESP or Settings.NameESP or Settings.BoxESP or Settings.SnapLines) then
        if next(highlights) or next(nameTags) or next(markers) then
            ClearHighlights()
        end
        return
    end
    for person in pairs(playerRows) do
        if person ~= localPlayer and matchesFilter(person) then
            updatePerson(person)
        else
            RemoveHighlight(person)
        end
    end
end

local movementStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
    Enum.HumanoidStateType.GettingUp,
}
local activeHumanoid
local originalSpeed
local originalStates = {}

local function restoreMovement()
    local hum = activeHumanoid
    activeHumanoid = nil
    if hum and hum.Parent then
        hum.WalkSpeed = originalSpeed
        for state, enabled in pairs(originalStates) do
            hum:SetStateEnabled(state, enabled)
        end
    end
    originalStates = {}
end

function actions.updateSpeed()
    if not Settings.Speed_Enabled then
        if activeHumanoid then
            restoreMovement()
        end
        return
    end

    local character = localPlayer.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum ~= activeHumanoid then
        restoreMovement()
        if not hum then
            return
        end
        activeHumanoid = hum
        originalSpeed = hum.WalkSpeed
        for _, state in ipairs(movementStates) do
            originalStates[state] = hum:GetStateEnabled(state)
            hum:SetStateEnabled(state, false)
        end
    end
    if not hum then
        return
    end

    local speed = 16 * (Settings.SpeedMultiplier or 35)
    if hum.WalkSpeed ~= speed then
        hum.WalkSpeed = speed
    end
end

local flight, mount, flyingHumanoid, oldAutoRotate
local originalCollision = {}
local clipCharacter

local function stopFlight()
    if flight then
        flight:Destroy()
    end
    if mount then
        mount:Destroy()
    end
    if flyingHumanoid and flyingHumanoid.Parent then
        flyingHumanoid.AutoRotate = oldAutoRotate
    end
    flight, mount, flyingHumanoid = nil, nil, nil
end

local added, removed, includeAccessories

local function trackPart(part)
    if
        part:IsA("BasePart")
        and originalCollision[part] == nil
        and (includeAccessories or not part:FindFirstAncestorOfClass("Accessory"))
    then
        originalCollision[part] = part.CanCollide
    end
end

local function releasePart(part)
    local enabled = originalCollision[part]
    if enabled == nil then
        return
    end
    originalCollision[part] = nil
    if part.Parent and part.CanCollide ~= enabled then
        part.CanCollide = enabled
    end
end

local function restoreCollision()
    if added then
        added:Disconnect()
        added = nil
    end
    if removed then
        removed:Disconnect()
        removed = nil
    end
    for part in pairs(originalCollision) do
        releasePart(part)
    end
    clipCharacter = nil
end

local function updatePhysics()
    if not Settings.Noclip and not Settings.Fly and not clipCharacter and not flight then
        return
    end

    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local alive = hum and hum.Health > 0
    if
        clipCharacter
        and (
            not Settings.Noclip
            or clipCharacter ~= char
            or not alive
            or includeAccessories ~= Settings.IncludeAccessories
        )
    then
        restoreCollision()
    end
    if Settings.Noclip and alive then
        if not clipCharacter then
            clipCharacter, includeAccessories = char, Settings.IncludeAccessories
            added = char.DescendantAdded:Connect(trackPart)
            removed = char.DescendantRemoving:Connect(releasePart)
            for _, part in ipairs(char:GetDescendants()) do
                trackPart(part)
            end
        end
        for part in pairs(originalCollision) do
            if part.CanCollide then
                part.CanCollide = false
            end
        end
    end
    if not Settings.Fly then
        if flight then
            stopFlight()
        end
        return
    end

    local root = alive and char:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not root or not camera or hum.Sit then
        if flight then
            stopFlight()
        end
        return
    end
    if not flight or flight.Parent ~= root or flyingHumanoid ~= hum then
        stopFlight()
        flyingHumanoid = hum
        oldAutoRotate = hum.AutoRotate
        hum.AutoRotate = false
        mount = Instance.new("Attachment")
        mount.Parent = root
        flight = Instance.new("LinearVelocity")
        flight.Attachment0 = mount
        flight.RelativeTo = Enum.ActuatorRelativeTo.World
        flight.ForceLimitsEnabled = false
        flight.Parent = root
    end

    local direction = Vector3.zero
    if not inputService:GetFocusedTextBox() and not listening then
        local function axis(positive, negative)
            return (inputService:IsKeyDown(positive) and 1 or 0)
                - (inputService:IsKeyDown(negative) and 1 or 0)
        end
        direction = camera.CFrame.LookVector * axis(Enum.KeyCode.W, Enum.KeyCode.S)
            + camera.CFrame.RightVector * axis(Enum.KeyCode.D, Enum.KeyCode.A)
            + Vector3.yAxis * axis(Enum.KeyCode.Space, Enum.KeyCode.LeftControl)
    end
    if direction.Magnitude > 1 then
        direction = direction.Unit
    end
    flight.VectorVelocity = direction * Settings.FlySpeed
end

local function applyBinding(entry)
    local active = entry.mode == "Always" or (entry.armed and (entry.mode ~= "Hold" or entry.held))
    entry.apply(active == true)
    entry.draw()
end

local function setMode(entry, mode)
    entry.mode = mode
    entry.held = false
    entry.armed = mode ~= "Toggle"
    applyBinding(entry)
end

local function releaseHeld(exceptEntry)
    for _, entry in pairs(bindings) do
        if entry.held and entry ~= exceptEntry then
            entry.held = false
            applyBinding(entry)
        end
    end
end

-- Colour panels share one open state. Mouse coordinates match the menu's GUI inset.
do
    local active, opener
    local function contains(item)
        local p, size = item.AbsolutePosition, item.AbsoluteSize
        return mouse.X >= p.X and mouse.X < p.X + size.X
            and mouse.Y >= p.Y and mouse.Y < p.Y + size.Y
    end
    function actions.dismissColour()
        if active then active.Visible = false end
        active, opener = nil, nil
        library.colorpicking = false
    end
    function actions.toggleColour(panel, button)
        local closing = active == panel and panel.Visible
        actions.dismissColour()
        for _, other in ipairs(library.toInvis) do other.Visible = false end
        if closing then return end
        active, opener = panel, button
        panel.Visible = true
    end
    connect(inputService.InputBegan, function(input)
        if not active then return end
        local kind = input.UserInputType
        if input.KeyCode == Enum.KeyCode.Escape or
            ((kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2)
            and not contains(active) and not contains(opener)) then
            actions.dismissColour()
        end
    end)
    function actions.bindColour(panel, strip, square, flag, update)
        panel.Visible = false
        panel.Active = true
        strip.Active, square.Active = true, true
        local lastHue = 0
        local function sync()
            local h,s,v = flags[flag]:ToHSV()
            if s > 0 and v > 0 then lastHue = h end
            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
            return s,v
        end
        panel:GetPropertyChangedSignal("Visible"):Connect(function()
            if panel.Visible then sync()
            elseif active == panel then actions.dismissColour() end
        end)
        local function bind(control)
            control.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1
                    or active ~= panel or library.colorpicking then return end
                local s,v = sync()
                library.colorpicking = true
                local oldX, oldY
                repeat
                    local x,y = mouse.X, mouse.Y
                    if oldX ~= x or oldY ~= y then
                        oldX, oldY = x,y
                        local p, size = control.AbsolutePosition, control.AbsoluteSize
                        local vertical = math.clamp((y - p.Y) / math.max(1,size.Y), 0, 1)
                        if control == strip then
                            lastHue = vertical
                            square.BackgroundColor3 = Color3.fromHSV(lastHue, 1, 1)
                        else
                            s = math.clamp((x - p.X) / math.max(1,size.X), 0, 1)
                            v = 1 - vertical
                        end
                        update(Color3.fromHSV(lastHue,s,v))
                    end
                    runService.RenderStepped:Wait()
                until active ~= panel or not panel.Visible or not menu.Enabled or not windowActive
                    or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                if active == panel then library.colorpicking = false end
            end)
        end
        bind(strip)
        bind(square)
    end
end

-- Only the title strip moves the popup. Keep its controls and close button independent.
do
    local pointer, start, origin
    function actions.placePopup(x,y)
        local bounds = blocker.AbsoluteSize
        popup.Position = UDim2.fromOffset(
            math.clamp(x,0,math.max(0,bounds.X-popup.Size.X.Offset)),
            math.clamp(y,0,math.max(0,bounds.Y-popup.Size.Y.Offset)))
    end
    local function clampPopup()
        if blocker.Visible then actions.placePopup(popup.Position.X.Offset,popup.Position.Y.Offset) end
    end
    popupTitle.Active = true
    popupTitle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pointer, start, origin = input, input.Position, popup.Position
        end
    end)
    connect(inputService.InputChanged,function(input)
        if not pointer or not blocker.Visible or not menu.Enabled then return end
        if input == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            actions.placePopup(origin.X.Offset + delta.X, origin.Y.Offset + delta.Y)
        end
    end)
    connect(inputService.InputEnded,function(input)
        if input == pointer then pointer = nil end
    end)
    local function stop() pointer = nil end
    connect(inputService.WindowFocusReleased,stop)
    connect(blocker:GetPropertyChangedSignal("Visible"),stop)
    connect(blocker:GetPropertyChangedSignal("AbsoluteSize"),clampPopup)
    connect(popup:GetPropertyChangedSignal("Size"),clampPopup)
end

function actions.closePopup()
    currentPopup, listening = nil, nil
    blocker.Visible = false
end

local function popupButton(parent, title, x, y, width, selected, callback)
    local surface = make("Frame", parent, selected and "Selected" or "Button", x, y + 3, width, 19)
    surface.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(35, 35, 35)
    surface.BorderSizePixel = 2
    surface.BorderColor3 = Color3.new(0, 0, 0)
    local gradient = Instance.new("UIGradient", surface)
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 171, 171))
    local item = make("TextButton", surface, "Choice", 0, 0, width, 19)
    item.BackgroundTransparency = 1
    item.AutoButtonColor = false
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextStrokeTransparency = 0
    local edge = Instance.new("UIStroke", item)
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.LineJoinMode = Enum.LineJoinMode.Miter
    edge.Color = Color3.fromRGB(60, 60, 60)
    item.MouseEnter:Connect(function() edge.Color = library.libColor end)
    item.MouseLeave:Connect(function() edge.Color = Color3.fromRGB(60, 60, 60) end)
    item.Text = title
    item.TextSize = 13
    item.Activated:Connect(callback)
    return item
end

-- The override affects only the cursor line. Reset restores the shared target colour.
local function addLineColourPicker(y)
    local row = make("TextButton", popup, "LineColour", 10, y, 240, 22)
    row.Text = "Colour"
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.BackgroundTransparency = 1
    row.TextSize = 13
    local swatch = make("Frame", row, "Swatch", 214, 6, 20, 10)
    swatch.BorderSizePixel = 2
    swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    row.MouseEnter:Connect(function()
        swatch.BorderColor3 = library.libColor
    end)
    row.MouseLeave:Connect(function()
        swatch.BorderColor3 = Color3.fromRGB(60, 60, 60)
    end)

    -- Match the Colours tab's compact panel, textures and dimensions.
    local panel = make("Frame", popup, "LinePicker", 10, y + 26, 137, 128)
    panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    panel.BorderSizePixel = 1
    panel.BorderColor3 = Color3.fromRGB(60, 60, 60)
    local title = make("TextButton", panel, "Title", 4, 2, 129, 15)
    title.Text = "Target Snap Line"
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.SourceSans
    title.TextColor3 = Color3.fromRGB(120, 120, 120)
    title.TextStrokeTransparency = 0
    local function surface(name, x, width, asset)
        local frame = make("Frame", panel, name .. "Border", x, 22, width, 100)
        frame.BorderSizePixel = 2
        frame.BorderColor3 = Color3.fromRGB(60, 60, 60)
        local image = make("ImageButton", frame, name, 0, 0, width, 100)
        image.Image = "rbxassetid://" .. asset
        image.AutoButtonColor = false
        image.BorderSizePixel = 1
        image.BorderColor3 = Color3.new(0, 0, 0)
        return image
    end
    local square = surface("SaturationValue", 5, 100, "2615689005")
    local strip = surface("Hue", 111, 20, "2615692420")
    local field = make("TextBox", popup, "LineHex", 156, y + 48, 94, 25)
    field.Font = Enum.Font.Code
    field.TextColor3 = Color3.new(1, 1, 1)
    field.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    field.TextSize = 13
    field.BorderSizePixel = 1
    field.BorderColor3 = Color3.fromRGB(60, 60, 60)
    field.ClearTextOnFocus = false
    local h, s, v
    local function paint()
        square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        local active = Settings.TargetLineColour or Settings.TargetColour
        swatch.BackgroundColor3 = active
        field.Text = "#" .. active:ToHex():upper()
    end
    local function selectColour(colour)
        Settings.TargetLineColour = colour
        h, s, v = (colour or Settings.TargetColour):ToHSV()
        paint()
    end
    selectColour(Settings.TargetLineColour)
    field.FocusLost:Connect(function()
        local hex = field.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        if not hex then
            paint()
            library:notify("Enter a six-digit colour such as #8855E8")
        elseif
            hex:upper() ~= (Settings.TargetLineColour or Settings.TargetColour):ToHex():upper()
        then
            selectColour(Color3.fromHex(hex))
        else
            paint()
        end
    end)
    local reset = popupButton(popup, "Reset", 156, y + 80, 94, false, function()
        selectColour(nil)
    end)
    local function toggle()
        panel.Visible = not panel.Visible
        field.Visible = panel.Visible
        reset.Parent.Visible = panel.Visible
        popup.Size = UDim2.fromOffset(260, y + (panel.Visible and 166 or 32))
    end
    row.Activated:Connect(toggle)
    title.Activated:Connect(toggle)

    -- Sample only during a drag. Keep hue even when saturation or brightness is zero.
    local function bindDrag(control)
        control.MouseButton1Down:Connect(function()
            repeat
                local origin, size = control.AbsolutePosition, control.AbsoluteSize
                local vertical = math.clamp((mouse.Y - origin.Y) / size.Y, 0, 1)
                if control == strip then
                    h = vertical
                else
                    s = math.clamp((mouse.X - origin.X) / size.X, 0, 1)
                    v = 1 - vertical
                end
                Settings.TargetLineColour = Color3.fromHSV(h, s, v)
                paint()
                runService.RenderStepped:Wait()
            until not panel.Parent
                or not panel.Visible
                or not blocker.Visible
                or not windowActive
                or not inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
    end
    bindDrag(square)
    bindDrag(strip)
    return y + 160
end

function actions.openPopup(id)
    local entry = bindings[id]
    if not entry then
        return
    end
    if not currentPopup then
        actions.dismissColour()
        for _, panel in ipairs(library.toInvis) do
            panel.Visible = false
        end
        releaseHeld(bindings.Enabled)
        popup.Position = UDim2.fromOffset(mouse.X + 6, mouse.Y + 6)
    end
    currentPopup, listening = id, nil
    blocker.Visible = true
    for _, child in ipairs(popup:GetChildren()) do
        if child:IsA("GuiObject") and child ~= popupTitle and child ~= popupAccent then
            child:Destroy()
        end
    end
    popupTitle.Text = entry.title

    local function redraw()
        actions.openPopup(id)
    end
    popupButton(popup, "×", 225, 7, 25, false, actions.closePopup)
    for i, mode in ipairs({ "Toggle", "Hold", "Always" }) do
        popupButton(popup, mode, 10 + (i - 1) * 82, 40, 76, entry.mode == mode, function()
            setMode(entry, mode)
            redraw()
        end)
    end

    local keyButton
    keyButton = popupButton(popup, "Bind   " .. keyName(entry.key), 10, 72, 156, false, function()
        listening = id
        keyButton.Text = "Press a key…"
    end)
    popupButton(popup, "Clear", 172, 72, 78, false, function()
        entry.key = nil
        entry.held = false
        applyBinding(entry)
        redraw()
    end)
    local y = 104

    local function choice(title, callback, active)
        popupButton(popup, title, 10, y, 240, active, function()
            callback()
            redraw()
        end)
        y = y + 30
    end

    local function adjust(title, flag, step, minimum, maximum)
        local function change(amount)
            local value = math.clamp(flags[flag] + amount, minimum, maximum)
            findOption(flag).changeState(value)
            redraw()
        end
        popupButton(popup, "−", 10, y, 32, false, function()
            change(-step)
        end)
        local valueLabel = make("TextLabel", popup, "Value", 46, y, 168, 25)
        valueLabel.BackgroundTransparency = 1
        valueLabel.TextStrokeTransparency = 0
        valueLabel.TextSize = 13
        valueLabel.Text = title .. "  " .. tostring(flags[flag])
        popupButton(popup, "+", 218, y, 32, false, function()
            change(step)
        end)
        y = y + 30
    end
    if id == "TargetLine" then
        y = addLineColourPicker(y)
    elseif id == "ShowESP" then
        choice("Through walls  " .. (Settings.ThroughWalls and "ON" or "OFF"), function()
            Settings.ThroughWalls = not Settings.ThroughWalls
        end, Settings.ThroughWalls)
        for _, filter in ipairs({ "All", "Target", "Friendly", "Unassigned", "None" }) do
            local title = ({
                All = "All players",
                Target = "Only targets",
                Friendly = "Only friendlies",
                Unassigned = "Unassigned only",
                None = "None · hide all",
            })[filter]
            choice(title, function()
                Settings.HighlightFilter = filter
            end, Settings.HighlightFilter == filter)
        end
    elseif id == "Fly" then
        adjust("Flight speed", "FlySpeed", 5, 5, 200)
        local guide = make("TextLabel", popup, "Help", 10, y, 240, 24)
        guide.BackgroundTransparency = 1
        guide.TextStrokeTransparency = 0
        guide.Text = "WASD   Space ↑   Left Ctrl ↓"
        guide.TextSize = 12
        y = y + 28
    elseif id == "Noclip" then
        choice(
            "Include accessories  " .. (Settings.IncludeAccessories and "ON" or "OFF"),
            function()
                Settings.IncludeAccessories = not Settings.IncludeAccessories
            end,
            Settings.IncludeAccessories
        )
    elseif id == "Speed_Enabled" then
        adjust("Multiplier", "SpeedMultiplier", 1, 1, 35)
    elseif id == "Enabled" then
        for i, mode in ipairs({ "Camlock", "Mouse aim" }) do
            popupButton(
                popup,
                mode,
                10 + (i - 1) * 123,
                y,
                117,
                Settings.LockMode == mode,
                function()
                    Settings.LockMode = mode

                    redraw()
                end
            )
        end
        y = y + 30
        choice("Aim part   " .. Settings.AimPart, function()
            findOption("AimPart").changeState(
                Settings.AimPart == "Head" and "HumanoidRootPart" or "Head"
            )
        end)
    end
    popup.Size = UDim2.fromOffset(260, y + 6)
    actions.placePopup(popup.Position.X.Offset, popup.Position.Y.Offset)
end

local function inputKey(input)
    if
        input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
    then
        return input.UserInputType
    end
    if input.KeyCode ~= Enum.KeyCode.Unknown then
        return input.KeyCode
    end
    return nil
end

local function handleBinding(input, processed)
    local key = inputKey(input)
    if key == Enum.KeyCode.Escape and currentPopup then
        actions.closePopup()
        return
    end
    if not key or inputService:GetFocusedTextBox() then
        return
    end
    if listening then
        local id = listening
        if
            table.find({
                Enum.KeyCode.F4,
                Enum.KeyCode.F5,
                Enum.KeyCode.F6,
                Enum.KeyCode.Insert,
                Enum.KeyCode.Home,
                Enum.KeyCode.RightShift,
            }, key)
        then
            library:notify("Menu key is reserved")
            actions.openPopup(id)
            return
        end
        for otherId, entry in pairs(bindings) do
            if otherId ~= id and entry.key == key then
                library:notify("Already bound to " .. entry.title)
                actions.openPopup(id)
                return
            end
        end
        bindings[id].key = key
        bindings[id].draw()
        actions.openPopup(id)
        return
    end
    if processed or currentPopup or key == Settings.MenuKey then
        return
    end
    if key == Enum.KeyCode.RightShift and Settings.LockMode == "Mouse aim" then
        local entry = bindings.Enabled
        local option = findOption("Enabled")
        if option then
            option.changeState(not entry.armed)
        end
        return
    end
    if
        menu.Enabled
        and (key == Enum.UserInputType.MouseButton2 or key == Enum.UserInputType.MouseButton3)
    then
        local origin, size = menuFrame.AbsolutePosition, menuFrame.AbsoluteSize
        if
            mouse.X >= origin.X
            and mouse.X <= origin.X + size.X
            and mouse.Y >= origin.Y
            and mouse.Y <= origin.Y + size.Y
        then
            return
        end
    end
    for _, entry in pairs(bindings) do
        if entry.key == key then
            if entry.mode == "Hold" then
                entry.held = true
            elseif entry.mode == "Toggle" then
                entry.armed = not entry.armed
            end
            applyBinding(entry)
        end
    end
end

local function endBinding(input)
    local key = inputKey(input)
    if not key then
        return
    end
    for _, entry in pairs(bindings) do
        if entry.key == key and entry.held then
            entry.held = false
            applyBinding(entry)
        end
    end
end


local keyNames = {
    [Enum.KeyCode.LeftAlt] = "LALT",
    [Enum.KeyCode.RightAlt] = "RALT",
    [Enum.KeyCode.LeftControl] = "LCTRL",
    [Enum.KeyCode.RightControl] = "RCTRL",
    [Enum.KeyCode.LeftShift] = "LSHIFT",
    [Enum.KeyCode.RightShift] = "RSHIFT",
    [Enum.KeyCode.Underscore] = "_",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Question] = "?",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
}

-- Tabs
function library:addTab(name)
    local newTab = pageTemplate:Clone()
    local newButton = buttonTemplate:Clone()

    table.insert(library.tabs, newTab)
    newTab.Parent = tabholder
    newTab.Visible = false

    table.insert(library.tabbuttons, newButton)
    newButton.Parent = tabviewer
    newButton.Modal = true
    newButton.Visible = true
    newButton.LayoutOrder = #library.tabbuttons
    newButton.Index.Text = string.format("%02d", newButton.LayoutOrder)
    newButton.Caption.Text = string.upper(name)
    local function paint()
        local active = newButton.element.Visible
        newButton.BackgroundTransparency = active and 0 or 0.60
        newButton.Caption.TextColor3 = active and Color3.new(1,1,1) or Color3.fromRGB(168,193,218)
        newButton.Index.TextColor3 = active and library.libColor or Color3.fromRGB(145,145,140)
    end
    newButton.element.BackgroundColor3 = library.libColor
    newButton.element:GetPropertyChangedSignal("Visible"):Connect(paint)
    newButton.MouseEnter:Connect(function()
        if not newButton.element.Visible then newButton.BackgroundTransparency = 0.48 end
    end)
    newButton.MouseLeave:Connect(paint)
    paint()
    newButton.MouseButton1Click:Connect(function()
        for _, v in next, library.tabs do
            v.Visible = v == newTab
        end
        actions.dismissColour()
        for _, v in next, library.toInvis do
            v.Visible = false
        end
        for _, v in next, library.tabbuttons do
            local state = v == newButton
            v.element.Visible = state
            v.Index.TextColor3 = state and library.libColor or Color3.fromRGB(145,145,140)
        end
    end)

    local tab = {}
    local groupCount = 0
    local jigCount = 0
    local topStuff = 2000

    function tab:createGroup(pos, groupname)
        local groupbox = Instance.new("Frame")
        local grouper = Instance.new("Frame")
        local UIListLayout = Instance.new("UIListLayout")
        local element = Instance.new("Frame")
        local title = Instance.new("TextLabel")
        local backframe = Instance.new("Frame")

        groupCount = groupCount - 1

        groupbox.Parent = newTab[pos]
        groupbox.BackgroundColor3 = Color3.fromRGB(18, 31, 48)
        groupbox.BorderColor3 = Color3.fromRGB(38, 60, 82)
        groupbox.BorderSizePixel = 1
        groupbox.Size = UDim2.fromOffset(246, 36)
        groupbox.ZIndex = 100 + groupCount
        groupbox.LayoutOrder = -groupCount

        grouper.Parent = groupbox
        grouper.BackgroundTransparency = 1
        grouper.Position = UDim2.fromOffset(6, 30)
        grouper.Size = UDim2.new(1, -12, 1, -36)
        grouper.ZIndex = 2
        UIListLayout.Parent = grouper
        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

        backframe.Parent = groupbox
        backframe.BackgroundColor3 = Color3.fromRGB(27, 48, 72)
        backframe.BorderSizePixel = 0
        backframe.Size = UDim2.new(1, 0, 0, 28)
        element.Name = "element"
        element.Parent = backframe
        element.BackgroundColor3 = library.libColor
        element.BorderSizePixel = 0
        element.Position = UDim2.fromOffset(12, 13)
        element.Size = UDim2.fromOffset(14, 2)
        title.Parent = backframe
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(34, 0)
        title.Size = UDim2.new(1, -42, 1, 0)
        title.Font = Enum.Font.BuilderSansBold
        title.Text = string.upper(groupname or "")
        title.Font = Enum.Font.Code
        title.TextColor3 = Color3.fromRGB(238, 238, 246)
        title.TextSize = 15
        title.TextXAlignment = Enum.TextXAlignment.Left

        local group = {}

        function group:addToggle(args)
            if not args.flag and args.text then
                args.flag = args.text
            end
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on recent toggle")
                return nil
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            local toggleframe = Instance.new("Frame")
            local tobble = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            jigCount = jigCount - 1
            library.multiZindex = library.multiZindex - 1

            toggleframe.Name = "toggleframe"
            toggleframe.Parent = grouper
            toggleframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            toggleframe.BackgroundTransparency = 1
            toggleframe.BorderSizePixel = 0
            toggleframe.Size = UDim2.new(1, 0, 0, 24)
            toggleframe.ZIndex = library.multiZindex

            tobble.Name = "tobble"
            tobble.Parent = toggleframe
            tobble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            tobble.BorderColor3 = Color3.fromRGB(0, 0, 0)
            tobble.BorderSizePixel = 1
            tobble.Position = UDim2.new(0.0299999993, 0, 0.272000015, 0)
            tobble.Size = UDim2.new(0, 10, 0, 10)

            mid.Name = "mid"
            mid.Parent = tobble
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(55, 82, 110)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(0, 10, 0, 10)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(0, 10, 0, 10)

            text.Name = "text"
            text.Parent = toggleframe
            text.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0, 26, 0, 0)
            text.Size = UDim2.new(1, -76, 1, 0)
            text.TextTruncate = Enum.TextTruncate.AtEnd
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(155, 155, 155)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = toggleframe
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            tobble.Rotation = 45
            tobble.Position = UDim2.fromOffset(8,7)
            tobble.BorderSizePixel = 0
            mid.BorderSizePixel = 0
            front.BorderSizePixel = 0
            if args.disabled then
                button.Visible = false
                text.TextColor3 = library.disabledcolor
                text.Text = args.text
                return nil
            end

            local id = args.flag
            local entry = {
                title = args.text or id,
                key = defaultKeys[id],
                mode = id == "Enabled" and "Hold" or "Toggle",
                armed = flags[id] == true,
                held = false,
            }
            bindings[id] = entry
            local badge = make("TextLabel", toggleframe, "Binding", 182, 2, 46, 20)
            badge.BackgroundTransparency = 1
            badge.TextXAlignment = Enum.TextXAlignment.Right
            badge.TextSize = 11
            badge.TextTruncate = Enum.TextTruncate.AtEnd
            badge.ZIndex = 2

            function entry.draw()
                local selected = entry.armed or entry.mode == "Always"
                front.Name = selected and "accent" or "back"
                front.BackgroundColor3 = selected and library.libColor or Color3.fromRGB(13, 25, 40)
                text.TextColor3 = selected and Color3.fromRGB(244, 244, 244)
                    or Color3.fromRGB(183, 204, 225)
                badge.TextColor3 = flags[id] and library.libColor or Color3.fromRGB(160, 160, 170)
                badge.Text = entry.mode == "Always" and "Always"
                    or (entry.key and keyName(entry.key) or "···")
                if keyLabels[id] then
                    keyLabels[id].Text = entry.title .. "  " .. badge.Text
                end
            end

            function entry.apply(value)
                library.flags[id] = value
                if args.callback then
                    args.callback(value)
                end
            end

            local function setToggle(value)
                if entry.mode == "Always" and not value then
                    entry.mode = "Toggle"
                end
                entry.armed = value == true
                applyBinding(entry)
            end
            button.MouseButton1Click:Connect(function()
                setToggle(not entry.armed)
            end)
            button.MouseButton2Click:Connect(function()
                actions.openPopup(id)
            end)
            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)
            library.options[id] = {
                type = "toggle",
                changeState = setToggle,
                skipflag = args.skipflag,
                oldargs = args,
            }
            applyBinding(entry)
            local toggle = {}

            function toggle:addKeybind(controlArgs)
                if not controlArgs.flag then
                    warn(
                        "⚠️ incorrect arguments ⚠️ - missing controlArgs on toggle:keybind"
                    )
                    return
                end

                local waitingForKey = false

                local keybind = Instance.new("Frame")
                local keyButton = Instance.new("TextButton")

                keybind.Parent = toggleframe
                keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                keybind.BackgroundTransparency = 1
                keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
                keybind.BorderSizePixel = 0
                keybind.Position = UDim2.new(0.720000029, 4, 0.272000015, 0)
                keybind.Size = UDim2.new(0, 51, 0, 10)

                keyButton.Parent = keybind
                keyButton.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
                keyButton.BackgroundTransparency = 1
                keyButton.BorderSizePixel = 0
                keyButton.Position = UDim2.new(-0.270902753, 0, 0, 0)
                keyButton.Size = UDim2.new(1.27090275, 0, 1, 0)
                keyButton.Font = Enum.Font.BuilderSansBold
                keyButton.Text = ""
                keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                keyButton.TextSize = 14
                keyButton.TextStrokeTransparency = 1
                keyButton.TextXAlignment = Enum.TextXAlignment.Right

                local function updateValue(val)
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = val
                    keyButton.Text = keyNames[val] or val.Name
                end
                connect(inputService.InputBegan, function(input)
                    local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                        or input.KeyCode
                    if waitingForKey then
                        if not table.find(library.blacklisted, key) then
                            waitingForKey = false
                            library.flags[controlArgs.flag] = key
                            keyButton.Text = keyNames[key] or key.Name
                            keyButton.TextColor3 = Color3.fromRGB(155, 155, 155)
                        end
                    end
                    if
                        not waitingForKey
                        and key == library.flags[controlArgs.flag]
                        and controlArgs.callback
                    then
                        controlArgs.callback()
                    end
                end)

                keyButton.MouseButton1Click:Connect(function()
                    if library.colorpicking then
                        return
                    end
                    library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                    keyButton.Text = "--"
                    keyButton.TextColor3 = library.libColor
                    waitingForKey = true
                end)

                library.flags[controlArgs.flag] = Enum.KeyCode.Unknown
                library.options[controlArgs.flag] = {
                    type = "keybind",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.key or Enum.KeyCode.Unknown)
            end

            function toggle:addColorpicker(controlArgs)
                if not controlArgs.flag and controlArgs.text then
                    controlArgs.flag = controlArgs.text
                end
                if not controlArgs.flag then
                    warn("⚠️ incorrect arguments ⚠️")
                    return
                end

                local colorpicker = Instance.new("Frame")
                local pickerMid = Instance.new("Frame")
                local pickerFront = Instance.new("Frame")
                local button2 = Instance.new("TextButton")
                local colorFrame = Instance.new("Frame")
                local colorFrame_2 = Instance.new("Frame")
                local hueframe = Instance.new("Frame")
                local main = Instance.new("Frame")
                local hue = Instance.new("ImageLabel")
                local pickerframe = Instance.new("Frame")
                local main_2 = Instance.new("Frame")
                local picker = Instance.new("ImageLabel")
                local clr = Instance.new("Frame")
                local copy = Instance.new("TextButton")

                library.multiZindex = library.multiZindex - 1
                jigCount = jigCount - 1
                topStuff = topStuff - 1 --controlArgs.second

                colorpicker.Parent = toggleframe
                if controlArgs.inline then
                    -- Keep the key badge and toggle hit area clear of the colour swatch.
                    badge.Position = UDim2.new(1, -89, 0, 2)
                    button.Size = UDim2.new(1, -38, 1, 0)
                    colorpicker.ZIndex = 3
                    colorFrame.ZIndex = 4
                end
                colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorpicker.BorderSizePixel = 3
                colorpicker.Position = controlArgs.second
                        and UDim2.new(0.720000029, 4, 0.272000015, 0)
                    or UDim2.new(0.860000014, 4, 0.272000015, 0)
                if controlArgs.inline then
                    colorpicker.Position = UDim2.new(1, -33, 0, 7)
                end
                colorpicker.Size = UDim2.new(0, 20, 0, 10)

                pickerMid.Name = "mid"
                pickerMid.Parent = colorpicker
                pickerMid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
                pickerMid.BorderColor3 = Color3.fromRGB(55, 82, 110)
                pickerMid.BorderSizePixel = 2
                pickerMid.Size = UDim2.new(1, 0, 1, 0)

                pickerFront.Name = "front"
                pickerFront.Parent = pickerMid
                pickerFront.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
                pickerFront.BorderColor3 = Color3.fromRGB(0, 0, 0)
                pickerFront.Size = UDim2.new(1, 0, 1, 0)

                button2.Name = "button2"
                button2.Parent = pickerFront
                button2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                button2.BackgroundTransparency = 1
                button2.Size = UDim2.new(1, 0, 1, 0)
                button2.Text = ""
                button2.Font = Enum.Font.SourceSans
                button2.TextColor3 = Color3.fromRGB(0, 0, 0)
                button2.TextSize = 14

                colorFrame.Name = "colorFrame"
                colorFrame.Parent = toggleframe
                colorFrame.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
                colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                colorFrame.BorderSizePixel = 2
                colorFrame.Position = UDim2.new(0.101092957, 0, 0.75, 0)
                if controlArgs.inline then colorFrame.Position = UDim2.fromOffset(20, 21) end
                colorFrame.Size = UDim2.new(0, 137, 0, 128)

                colorFrame_2.Name = "colorFrame"
                colorFrame_2.Parent = colorFrame
                colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                colorFrame_2.BorderColor3 = Color3.fromRGB(55, 82, 110)
                colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

                hueframe.Name = "hueframe"
                hueframe.Parent = colorFrame_2
                hueframe.Parent = colorFrame_2
                hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                hueframe.BorderColor3 = Color3.fromRGB(55, 82, 110)
                hueframe.BorderSizePixel = 2
                hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
                hueframe.Size = UDim2.new(0, 100, 0, 100)

                main.Name = "main"
                main.Parent = hueframe
                main.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
                main.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main.Size = UDim2.new(0, 100, 0, 100)
                main.ZIndex = 6

                picker.Name = "picker"
                picker.Parent = main
                picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
                picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                picker.BorderSizePixel = 0
                picker.Size = UDim2.new(0, 100, 0, 100)
                picker.ZIndex = 104
                picker.Image = "rbxassetid://2615689005"

                pickerframe.Name = "pickerframe"
                pickerframe.Parent = colorFrame
                pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
                pickerframe.BorderColor3 = Color3.fromRGB(55, 82, 110)
                pickerframe.BorderSizePixel = 2
                pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
                pickerframe.Size = UDim2.new(0, 20, 0, 100)

                main_2.Name = "main"
                main_2.Parent = pickerframe
                main_2.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
                main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                main_2.Size = UDim2.new(0, 20, 0, 100)
                main_2.ZIndex = 6

                hue.Name = "hue"
                hue.Parent = main_2
                hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
                hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                hue.BorderSizePixel = 0
                hue.Size = UDim2.new(0, 20, 0, 100)
                hue.ZIndex = 104
                hue.Image = "rbxassetid://2615692420"

                clr.Name = "clr"
                clr.Parent = colorFrame
                clr.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
                clr.BackgroundTransparency = 1
                clr.BorderColor3 = Color3.fromRGB(55, 82, 110)
                clr.BorderSizePixel = 2
                clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
                clr.Size = UDim2.new(0, 129, 0, 14)
                clr.ZIndex = 5

                copy.Name = "copy"
                copy.Parent = clr
                copy.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
                copy.BackgroundTransparency = 1
                copy.BorderSizePixel = 0
                copy.Size = UDim2.new(0, 129, 0, 14)
                copy.ZIndex = 5
                copy.Font = Enum.Font.SourceSans
                copy.Text = controlArgs.text or controlArgs.flag
                copy.TextColor3 = Color3.fromRGB(100, 100, 100)
                copy.TextSize = 14
                copy.TextStrokeTransparency = 1

                copy.MouseButton1Click:Connect(
                    function() -- "  "..controlArgs.text or "  "..controlArgs.flag
                        actions.dismissColour()
                    end
                )

                button2.MouseButton1Click:Connect(function()
                    actions.toggleColour(colorFrame, button2)
                    pickerMid.BorderColor3 = Color3.fromRGB(55, 82, 110)
                end)

                button2.MouseEnter:Connect(function()
                    pickerMid.BorderColor3 = library.libColor
                end)
                button2.MouseLeave:Connect(function()
                    pickerMid.BorderColor3 = Color3.fromRGB(55, 82, 110)
                end)

                local function updateValue(value, fakevalue)
                    if typeof(value) == "table" then
                        value = fakevalue
                    end
                    library.flags[controlArgs.flag] = value
                    pickerFront.BackgroundColor3 = value
                    if controlArgs.callback then
                        controlArgs.callback(value)
                    end
                end

                actions.bindColour(colorFrame, hue, picker, controlArgs.flag, updateValue)
                table.insert(library.toInvis, colorFrame)
                library.flags[controlArgs.flag] = Color3.new(1, 1, 1)
                library.options[controlArgs.flag] = {
                    type = "colorpicker",
                    changeState = updateValue,
                    skipflag = controlArgs.skipflag,
                    oldargs = controlArgs,
                }

                updateValue(controlArgs.color or Color3.new(1, 1, 1))
            end
            return toggle
        end

        -- Buttons
        function group:addButton(args)
            if not args.callback or not args.text then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 28)

            local buttonframe = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local gradient = Instance.new("UIGradient")

            buttonframe.Name = "buttonframe"
            buttonframe.Parent = grouper
            buttonframe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            buttonframe.BackgroundTransparency = 1
            buttonframe.BorderSizePixel = 0
            buttonframe.Size = UDim2.new(1, 0, 0, 28)

            bg.Name = "bg"
            bg.Parent = buttonframe
            bg.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 4)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            main.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = args.text or args.flag
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
            button.TextSize = 14
            button.TextStrokeTransparency = 1

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    args.callback()
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)
            return button
        end

        -- A single preset-aware button for cyclic choices.
        function group:addChoice(title, flag, values, callback)
            local control

            local function set(value)
                local index = table.find(values, value) or 1
                local choice = values[index]
                flags[flag] = choice
                local display = type(choice) == "string" and choice or choice.Name
                control.Text = title .. "  •  " .. display
                if callback then
                    callback(choice)
                end
            end
            control = group:addButton({
                text = title,
                callback = function()
                    local i = table.find(values, flags[flag]) or 0
                    set(values[i % #values + 1])
                end,
            })
            library.options[flag] = { type = "choice", values = values, changeState = set }
            set(flags[flag])
        end

        -- Sliders
        function group:addSlider(args, sub)
            sub = sub or ""
            args.min = args.min or 0
            if not args.flag or not args.max then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 36)

            local slider = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")
            local fill = Instance.new("Frame")
            local button = Instance.new("TextButton")
            local valuetext = Instance.new("TextBox")
            local UIGradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            slider.Name = "slider"
            slider.Parent = grouper
            slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            slider.BackgroundTransparency = 1
            slider.BorderSizePixel = 0
            slider.Size = UDim2.new(1, 0, 0, 36)

            bg.Name = "bg"
            bg.Parent = slider
            bg.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 21)
            bg.Size = UDim2.new(1, -12, 0, 6)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            main.BorderColor3 = Color3.fromRGB(50, 50, 50)
            main.Size = UDim2.new(1, 0, 1, 0)

            fill.Name = "fill"
            fill.Parent = main
            fill.BackgroundColor3 = library.libColor
            fill.BackgroundTransparency = 0.2
            fill.BorderColor3 = Color3.fromRGB(55, 82, 110)
            fill.BorderSizePixel = 0
            fill.Size = UDim2.new(0.617238641, 13, 1, 0)

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.fromScale(1, 1)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            for tick = 1,19 do
                local notch = make("Frame",main,"Tick",0,0,2,6)
                notch.Position = UDim2.fromScale(tick/20,0)
                notch.BackgroundColor3 = groupbox.BackgroundColor3
                notch.ZIndex = 2
            end
            valuetext.Parent = slider
            valuetext.Size = UDim2.fromOffset(72, 15)
            valuetext.TextXAlignment = Enum.TextXAlignment.Right
            valuetext.ClearTextOnFocus = false
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(1, -78, 0, 0)
            valuetext.Font = Enum.Font.Code
            valuetext.Text = "0.9172/10"
            valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1

            UIGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 240, 248)),
            })
            UIGradient.Rotation = 90
            UIGradient.Parent = main

            text.Name = "text"
            text.Parent = slider
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            local entered = false
            local scrolling = false

            local function updateValue(value)
                if library.colorpicking then
                    return
                end

                local step = args.step or 1
                value = math.clamp(math.floor(value / step + 0.5) * step, args.min, args.max)
                local fraction = (value - args.min) / (args.max - args.min)
                if fraction > 0 then
                    fill:TweenSize(
                        UDim2.new(fraction, 0, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                else
                    fill:TweenSize(
                        UDim2.new(0, 1, 1, 0),
                        Enum.EasingDirection.In,
                        Enum.EasingStyle.Sine,
                        0.01
                    )
                end
                valuetext.Text = value .. sub
                library.flags[args.flag] = value
                if args.callback then
                    args.callback(value)
                end
            end
            valuetext.Focused:Connect(function()
                valuetext.Text = tostring(flags[args.flag])
            end)
            valuetext.FocusLost:Connect(function()
                local value = tonumber(valuetext.Text)
                if not value or value ~= value then
                    value = flags[args.flag]
                end
                updateValue(value)
            end)

            local function updateScroll()
                if scrolling or library.scrolling or not newTab.Visible or library.colorpicking then
                    return
                end
                while
                    inputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    and menu.Enabled
                do
                    runService.RenderStepped:Wait()
                    library.scrolling = true
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                    scrolling = true
                    local value = args.min
                        + ((mouse.X - button.AbsolutePosition.X) / button.AbsoluteSize.X)
                            * (args.max - args.min)
                    if value < 0 then
                        value = 0
                    end
                    if value > args.max then
                        value = args.max
                    end
                    if value < args.min then
                        value = args.min
                    end
                    updateValue(value)
                end
                if scrolling and not entered then
                    valuetext.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
                if not menu.Enabled then
                    entered = false
                end
                scrolling = false
                library.scrolling = false
            end
            button.MouseEnter:Connect(function()
                if library.colorpicking then
                    return
                end
                if scrolling or entered then
                    return
                end
                entered = true
                main.BorderColor3 = library.libColor
            end)
            button.MouseButton1Down:Connect(updateScroll)
            button.MouseLeave:Connect(function()
                entered = false
                main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)

            library.options[args.flag] = {
                type = "slider",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }
            updateValue(args.value or 0)
        end

        -- Text inputs
        function group:addTextbox(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            local textbox = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local box = Instance.new("TextBox")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            box:GetPropertyChangedSignal("Text"):Connect(function(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = box.Text

                if args.callback then
                    args.callback()
                end
            end)
            textbox.Name = "textbox"
            textbox.Parent = grouper
            textbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            textbox.BackgroundTransparency = 1
            textbox.BorderSizePixel = 0
            textbox.Size = UDim2.new(1, 0, 0, 42)
            textbox.ZIndex = 10

            bg.Name = "bg"
            bg.Parent = textbox
            bg.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            box.Name = "box"
            box.Parent = main
            box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            box.BackgroundTransparency = 1
            box.Selectable = false
            box.Size = UDim2.new(1, 0, 1, 0)
            box.Font = Enum.Font.BuilderSansBold
            box.Text = args.value or ""
            box.TextColor3 = Color3.fromRGB(255, 255, 255)
            box.TextSize = 14
            box.TextStrokeTransparency = 1
            box.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = textbox
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            library.flags[args.flag] = args.value or ""
            library.options[args.flag] = {
                type = "textbox",
                changeState = function(value)
                    library.flags[args.flag] = value
                    box.Text = value
                end,
                skipflag = args.skipflag,
                oldargs = args,
            }
        end

        -- Dividers
        function group:addDivider(args)
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 10)

            local div = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("Frame")

            div.Name = "div"
            div.Parent = grouper
            div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            div.BackgroundTransparency = 1
            div.BorderSizePixel = 0
            div.Position = UDim2.new(0, 0, 0.743662, 0)
            div.Size = UDim2.new(0, 202, 0, 10)

            bg.Name = "bg"
            bg.Parent = div
            bg.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.new(0.0240000002, 0, 0, 4)
            bg.Size = UDim2.new(0, 191, 0, 1)

            main.Name = "main"
            main.Parent = bg
            main.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            main.Size = UDim2.new(0, 191, 0, 1)
        end

        -- Dropdown lists
        function group:addList(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 42)

            library.multiZindex = library.multiZindex - 1

            local list = Instance.new("Frame")
            local bg = Instance.new("Frame")
            local main = Instance.new("ScrollingFrame")
            local button = Instance.new("TextButton")
            local dumbtriangle = Instance.new("ImageLabel")
            local valuetext = Instance.new("TextLabel")
            local gradient = Instance.new("UIGradient")
            local text = Instance.new("TextLabel")

            local frame = Instance.new("Frame")
            local holder = Instance.new("Frame")
            local UIListLayout = Instance.new("UIListLayout")

            list.Name = "list"
            list.Parent = grouper
            list.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list.BackgroundTransparency = 1
            list.BorderSizePixel = 0
            list.Size = UDim2.new(1, 0, 0, 42)
            list.ZIndex = library.multiZindex

            bg.Name = "bg"
            bg.Parent = list
            bg.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Position = UDim2.fromOffset(6, 18)
            bg.Size = UDim2.new(1, -12, 0, 20)

            main.Name = "main"
            main.Parent = bg
            main.Active = true
            main.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            main.Size = UDim2.new(1, 0, 1, 0)
            main.CanvasSize = UDim2.new(0, 0, 0, 0)
            main.ScrollBarThickness = 0

            button.Name = "button"
            button.Parent = main
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Size = UDim2.new(0, 191, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            dumbtriangle.Name = "dumbtriangle"
            dumbtriangle.Parent = main
            dumbtriangle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BackgroundTransparency = 1
            dumbtriangle.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dumbtriangle.BorderSizePixel = 0
            dumbtriangle.Position = UDim2.new(1, -11, 0.5, -3)
            dumbtriangle.Size = UDim2.new(0, 7, 0, 6)
            dumbtriangle.ZIndex = 3
            dumbtriangle.Image = "rbxassetid://8532000591"

            valuetext.Name = "valuetext"
            valuetext.Parent = main
            valuetext.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            valuetext.BackgroundTransparency = 1
            valuetext.Position = UDim2.new(0.00200000009, 2, 0, 7)
            valuetext.ZIndex = 2
            valuetext.Font = Enum.Font.Code
            valuetext.Text = ""
            valuetext.TextColor3 = Color3.fromRGB(244, 244, 244)
            valuetext.TextSize = 14
            valuetext.TextStrokeTransparency = 1
            valuetext.TextXAlignment = Enum.TextXAlignment.Left

            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 242, 245)),
            })
            gradient.Rotation = 90
            gradient.Name = "gradient"
            gradient.Parent = main

            text.Name = "text"
            text.Parent = list
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 7)
            text.ZIndex = 2
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            frame.Name = "frame"
            frame.Parent = list
            frame.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.605000019, 15)
            frame.Size = UDim2.new(0, 203, 0, 0)
            frame.Visible = false
            frame.ZIndex = library.multiZindex

            holder.Name = "holder"
            holder.Parent = frame
            holder.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            holder.BorderColor3 = Color3.fromRGB(55, 82, 110)
            holder.Size = UDim2.new(1, 0, 1, 0)

            UIListLayout.Parent = holder
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

            local function updateValue(value)
                if value == nil then
                    valuetext.Text = "nil"
                    return
                end
                if args.multiselect then
                    if type(value) == "string" then
                        if not table.find(library.options[args.flag].values, value) then
                            return
                        end
                        if table.find(library.flags[args.flag], value) then
                            for i, v in pairs(library.flags[args.flag]) do
                                if v == value then
                                    table.remove(library.flags[args.flag], i)
                                end
                            end
                        else
                            table.insert(library.flags[args.flag], value)
                        end
                    else
                        library.flags[args.flag] = value
                    end

                    local buttonText = ""
                    for i, v in pairs(library.flags[args.flag]) do
                        local jig = i ~= #library.flags[args.flag] and "," or ""
                        buttonText = buttonText .. v .. jig
                    end
                    if buttonText == "" then
                        buttonText = "..."
                    end
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            for _, choice in next, library.flags[args.flag] do
                                if v.Name == choice then
                                    v.off.TextColor3 = Color3.new(1, 1, 1)
                                end
                            end
                        end
                    end
                    valuetext.Text = buttonText
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                else
                    if not table.find(library.options[args.flag].values, value) then
                        value = library.options[args.flag].values[1]
                    end
                    library.flags[args.flag] = value
                    for _, v in next, holder:GetChildren() do
                        if v.ClassName == "Frame" then
                            v.off.TextColor3 = Color3.new(0.65, 0.65, 0.65)
                            if v.Name == library.flags[args.flag] then
                                v.off.TextColor3 = Color3.new(1, 1, 1)
                            end
                        end
                    end
                    frame.Visible = false
                    if library.flags[args.flag] then
                        valuetext.Text = library.flags[args.flag]
                        if args.callback then
                            args.callback(library.flags[args.flag])
                        end
                    end
                end
            end

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                    frame.Size = UDim2.new(0, 203, 0, 0)
                end
                for _, v in pairs(tbl) do
                    frame.Size = frame.Size + UDim2.new(0, 0, 0, 20)

                    local option = Instance.new("Frame")
                    local button_2 = Instance.new("TextButton")
                    local text_2 = Instance.new("TextLabel")

                    option.Name = v
                    option.Parent = holder
                    option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    option.BackgroundTransparency = 1
                    option.Size = UDim2.new(1, 0, 0, 20)

                    button_2.Name = "button"
                    button_2.Parent = option
                    button_2.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
                    button_2.BackgroundTransparency = 0.85
                    button_2.BorderSizePixel = 0
                    button_2.Size = UDim2.new(1, 0, 1, 0)
                    button_2.Font = Enum.Font.SourceSans
                    button_2.Text = ""
                    button_2.TextColor3 = Color3.fromRGB(0, 0, 0)
                    button_2.TextSize = 14

                    text_2.Name = "off"
                    text_2.Parent = option
                    text_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text_2.BackgroundTransparency = 1
                    text_2.Position = UDim2.new(0, 4, 0, 0)
                    text_2.Size = UDim2.new(0, 0, 1, 0)
                    text_2.Font = Enum.Font.BuilderSansBold
                    text_2.Text = v
                    text_2.TextColor3 = args.multiselect and Color3.new(0.65, 0.65, 0.65)
                        or Color3.new(1, 1, 1)
                    text_2.TextSize = 14
                    text_2.TextStrokeTransparency = 1
                    text_2.TextXAlignment = Enum.TextXAlignment.Left

                    button_2.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            button.MouseButton1Click:Connect(function()
                if not library.colorpicking then
                    frame.Visible = not frame.Visible
                end
            end)
            button.MouseEnter:Connect(function()
                main.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)

            table.insert(library.toInvis, frame)
            library.flags[args.flag] = args.multiselect and {} or ""
            library.options[args.flag] = {
                type = "list",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Preset list
        function group:addConfigbox(args)
            if not args.flag or not args.values then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 138)
            library.multiZindex = library.multiZindex - 1

            local list2 = Instance.new("Frame")
            local frame = Instance.new("Frame")
            local main = Instance.new("Frame")
            local holder = Instance.new("ScrollingFrame")
            local UIListLayout = Instance.new("UIListLayout")
            local dwn = Instance.new("ImageLabel")
            local up = Instance.new("ImageLabel")

            list2.Name = "list2"
            list2.Parent = grouper
            list2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            list2.BackgroundTransparency = 1
            list2.BorderSizePixel = 0
            list2.Position = UDim2.new(0, 0, 0.108108111, 0)
            list2.Size = UDim2.new(1, 0, 0, 138)

            frame.Name = "frame"
            frame.Parent = list2
            frame.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0.0299999993, -1, 0.0439999998, 0)
            frame.Size = UDim2.new(1, -12, 0, 128)

            main.Name = "main"
            main.Parent = frame
            main.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
            main.BorderColor3 = Color3.fromRGB(55, 82, 110)
            main.Size = UDim2.new(1, 0, 1, 0)

            holder.Name = "holder"
            holder.Parent = main
            holder.Active = true
            holder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Position = UDim2.new(0, 0, 0.00571428565, 0)
            holder.Size = UDim2.new(1, 0, 1, 0)
            holder.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.CanvasSize = UDim2.new(0, 0, 0, 0)
            holder.ScrollBarThickness = 0
            holder.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
            holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
            holder.ScrollingEnabled = true
            holder.ScrollBarImageTransparency = 0

            UIListLayout.Parent = holder

            dwn.Name = "dwn"
            dwn.Parent = frame
            dwn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BackgroundTransparency = 1
            dwn.BorderColor3 = Color3.fromRGB(0, 0, 0)
            dwn.BorderSizePixel = 0
            dwn.Position = UDim2.new(0.930000007, 4, 1, -9)
            dwn.Size = UDim2.new(0, 7, 0, 6)
            dwn.ZIndex = 3
            dwn.Image = "rbxassetid://8548723563"
            dwn.Visible = false

            up.Name = "up"
            up.Parent = frame
            up.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            up.BackgroundTransparency = 1
            up.BorderColor3 = Color3.fromRGB(0, 0, 0)
            up.BorderSizePixel = 0
            up.Position = UDim2.new(0, 3, 0, 3)
            up.Size = UDim2.new(0, 7, 0, 6)
            up.ZIndex = 3
            up.Image = "rbxassetid://8548757311"
            up.Visible = false

            local function updateValue(value)
                if value == nil then
                    return
                end
                if not table.find(library.options[args.flag].values, value) then
                    value = library.options[args.flag].values[1]
                end
                library.flags[args.flag] = value

                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        if v.text.Text == library.flags[args.flag] then
                            v.text.TextColor3 = library.libColor
                        else
                            v.text.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                    end
                end
                if library.flags[args.flag] then
                    if args.callback then
                        args.callback(library.flags[args.flag])
                    end
                end
                holder.Visible = true
            end
            holder:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                up.Visible = (holder.CanvasPosition.Y > 1)
                dwn.Visible = (
                    holder.CanvasPosition.Y + 1
                    < (holder.AbsoluteCanvasSize.Y - holder.AbsoluteSize.Y)
                )
            end)

            local function refresh(tbl)
                for _, v in next, holder:GetChildren() do
                    if v.ClassName == "Frame" then
                        v:Destroy()
                    end
                end
                for _, v in pairs(tbl) do
                    local item = Instance.new("Frame")
                    local button = Instance.new("TextButton")
                    local text = Instance.new("TextLabel")

                    item.Name = v
                    item.Parent = holder
                    item.Active = true
                    item.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    item.BackgroundTransparency = 1
                    item.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    item.BorderSizePixel = 0
                    item.Size = UDim2.new(1, 0, 0, 18)

                    button.Parent = item
                    button.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
                    button.BackgroundTransparency = 1
                    button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    button.BorderSizePixel = 0
                    button.Size = UDim2.new(1, 0, 1, 0)
                    button.Text = ""
                    button.TextTransparency = 1

                    text.Name = "text"
                    text.Parent = item
                    text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    text.BackgroundTransparency = 1
                    text.Size = UDim2.new(1, 0, 0, 18)
                    text.Font = Enum.Font.BuilderSansBold
                    text.Text = v
                    text.TextColor3 = Color3.fromRGB(255, 255, 255)
                    text.TextSize = 14
                    text.TextStrokeTransparency = 1

                    button.MouseButton1Click:Connect(function()
                        updateValue(v)
                    end)
                end

                holder.Visible = true
                library.options[args.flag].values = tbl
                updateValue(
                    table.find(library.options[args.flag].values, library.flags[args.flag])
                            and library.flags[args.flag]
                        or library.options[args.flag].values[1]
                )
            end

            library.flags[args.flag] = ""
            library.options[args.flag] = {
                type = "cfg",
                changeState = updateValue,
                values = args.values,
                refresh = refresh,
                skipflag = args.skipflag,
                oldargs = args,
            }

            refresh(args.values)
            updateValue(
                args.value
                    or not args.multiselect and args.values[1]
                    or "abcdefghijklmnopqrstuwvxyz"
            )
        end

        -- Colour pickers
        function group:addColorpicker(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)

            library.multiZindex = library.multiZindex - 1
            jigCount = jigCount - 1
            topStuff = topStuff - 1

            local colorpicker = Instance.new("Frame")
            local mid = Instance.new("Frame")
            local front = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local colorpicker_2 = Instance.new("Frame")
            local button = Instance.new("TextButton")

            local colorFrame = Instance.new("Frame")
            local colorFrame_2 = Instance.new("Frame")
            local hueframe = Instance.new("Frame")
            local main = Instance.new("Frame")
            local hue = Instance.new("ImageLabel")
            local pickerframe = Instance.new("Frame")
            local main_2 = Instance.new("Frame")
            local picker = Instance.new("ImageLabel")
            local clr = Instance.new("Frame")
            local copy = Instance.new("TextButton")

            colorpicker.Name = "colorpicker"
            colorpicker.Parent = grouper
            colorpicker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker.BackgroundTransparency = 1
            colorpicker.BorderSizePixel = 0
            colorpicker.Size = UDim2.new(1, 0, 0, 24)
            colorpicker.ZIndex = topStuff

            text.Name = "text"
            text.Parent = colorpicker
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.fromOffset(7,12)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Size = UDim2.new(1, 0, 1, 0)
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorpicker_2.Name = "colorpicker"
            colorpicker_2.Parent = colorpicker
            colorpicker_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            colorpicker_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorpicker_2.BorderSizePixel = 3
            colorpicker_2.Position = UDim2.new(1, -33, 0, 7)
            colorpicker_2.Size = UDim2.new(0, 20, 0, 10)

            mid.Name = "mid"
            mid.Parent = colorpicker_2
            mid.BackgroundColor3 = Color3.fromRGB(135, 85, 232)
            mid.BorderColor3 = Color3.fromRGB(55, 82, 110)
            mid.BorderSizePixel = 1
            mid.Size = UDim2.new(1, 0, 1, 0)

            front.Name = "front"
            front.Parent = mid
            front.BackgroundColor3 = Color3.fromRGB(240, 142, 214)
            front.BorderColor3 = Color3.fromRGB(0, 0, 0)
            front.Size = UDim2.new(1, 0, 1, 0)

            button.Name = "button"
            button.Parent = colorpicker
            button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            button.BackgroundTransparency = 1
            button.Position = UDim2.fromOffset(4,2)
            button.Size = UDim2.new(1,-8,0,16)
            button.AutoButtonColor = false
            button.Font = Enum.Font.SourceSans
            button.Text = ""
            button.ZIndex = 2
            button.TextColor3 = Color3.fromRGB(0, 0, 0)
            button.TextSize = 14

            colorFrame.Name = "colorFrame"
            colorFrame.Parent = colorpicker
            colorFrame.ZIndex = 3
            colorFrame.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            colorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            colorFrame.BorderSizePixel = 2
            colorFrame.Position = UDim2.fromOffset(20,21)
            colorFrame.Size = UDim2.new(0, 137, 0, 128)

            colorFrame_2.Name = "colorFrame"
            colorFrame_2.Parent = colorFrame
            colorFrame_2.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            colorFrame_2.BorderColor3 = Color3.fromRGB(55, 82, 110)
            colorFrame_2.Size = UDim2.new(1, 0, 1, 0)

            hueframe.Name = "hueframe"
            hueframe.Parent = colorFrame_2
            hueframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            hueframe.BorderColor3 = Color3.fromRGB(55, 82, 110)
            hueframe.BorderSizePixel = 2
            hueframe.Position = UDim2.new(-0.0930000022, 18, -0.0599999987, 30)
            hueframe.Size = UDim2.new(0, 100, 0, 100)

            main.Name = "main"
            main.Parent = hueframe
            main.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
            main.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main.Size = UDim2.new(0, 100, 0, 100)
            main.ZIndex = 6

            picker.Name = "picker"
            picker.Parent = main
            picker.BackgroundColor3 = Color3.fromRGB(232, 0, 255)
            picker.BorderColor3 = Color3.fromRGB(0, 0, 0)
            picker.BorderSizePixel = 0
            picker.Size = UDim2.new(0, 100, 0, 100)
            picker.ZIndex = 104
            picker.Image = "rbxassetid://2615689005"

            pickerframe.Name = "pickerframe"
            pickerframe.Parent = colorFrame
            pickerframe.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
            pickerframe.BorderColor3 = Color3.fromRGB(55, 82, 110)
            pickerframe.BorderSizePixel = 2
            pickerframe.Position = UDim2.new(0.711000025, 14, -0.0599999987, 30)
            pickerframe.Size = UDim2.new(0, 20, 0, 100)

            main_2.Name = "main"
            main_2.Parent = pickerframe
            main_2.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
            main_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            main_2.Size = UDim2.new(0, 20, 0, 100)
            main_2.ZIndex = 6

            hue.Name = "hue"
            hue.Parent = main_2
            hue.BackgroundColor3 = Color3.fromRGB(255, 0, 178)
            hue.BorderColor3 = Color3.fromRGB(0, 0, 0)
            hue.BorderSizePixel = 0
            hue.Size = UDim2.new(0, 20, 0, 100)
            hue.ZIndex = 104
            hue.Image = "rbxassetid://2615692420"

            clr.Name = "clr"
            clr.Parent = colorFrame
            clr.BackgroundColor3 = Color3.fromRGB(13, 25, 40)
            clr.BackgroundTransparency = 1
            clr.BorderColor3 = Color3.fromRGB(55, 82, 110)
            clr.BorderSizePixel = 2
            clr.Position = UDim2.new(0.0280000009, 0, 0, 2)
            clr.Size = UDim2.new(0, 129, 0, 14)
            clr.ZIndex = 5

            copy.Name = "copy"
            copy.Parent = clr
            copy.BackgroundColor3 = Color3.fromRGB(10, 20, 33)
            copy.BackgroundTransparency = 1
            copy.BorderSizePixel = 0
            copy.Size = UDim2.new(0, 129, 0, 14)
            copy.ZIndex = 5
            copy.Font = Enum.Font.SourceSans
            copy.Text = args.text or args.flag
            copy.TextColor3 = Color3.fromRGB(100, 100, 100)
            copy.TextSize = 14
            copy.TextStrokeTransparency = 1

            copy.MouseButton1Click:Connect(function()
                actions.dismissColour()
            end)

            button.MouseButton1Click:Connect(function()
                actions.toggleColour(colorFrame, button)
                mid.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)

            button.MouseEnter:Connect(function()
                mid.BorderColor3 = library.libColor
            end)
            button.MouseLeave:Connect(function()
                mid.BorderColor3 = Color3.fromRGB(55, 82, 110)
            end)

            local function updateValue(value, fakevalue)
                if typeof(value) == "table" then
                    value = fakevalue
                end
                library.flags[args.flag] = value
                front.BackgroundColor3 = value
                if args.callback then
                    args.callback(value)
                end
            end

            actions.bindColour(colorFrame, hue, picker, args.flag, updateValue)
            table.insert(library.toInvis, colorFrame)
            library.flags[args.flag] = Color3.new(1, 1, 1)
            library.options[args.flag] = {
                type = "colorpicker",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.color or Color3.new(1, 1, 1))
        end

        -- Keybinds
        function group:addKeybind(args)
            if not args.flag then
                warn("⚠️ incorrect arguments ⚠️ - missing args on toggle:keybind")
                return
            end
            groupbox.Size = groupbox.Size + UDim2.new(0, 0, 0, 24)
            local waitingForKey = false

            local keybind = Instance.new("Frame")
            local text = Instance.new("TextLabel")
            local button = Instance.new("TextButton")

            keybind.Parent = grouper
            keybind.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            keybind.BackgroundTransparency = 1
            keybind.BorderSizePixel = 0
            keybind.Size = UDim2.new(1, 0, 0, 20)

            text.Parent = keybind
            text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            text.BackgroundTransparency = 1
            text.Position = UDim2.new(0.0299999993, -1, 0, 10)
            text.Font = Enum.Font.BuilderSansBold
            text.Text = args.text or args.flag
            text.TextColor3 = Color3.fromRGB(244, 244, 244)
            text.TextSize = 14
            text.TextStrokeTransparency = 1
            text.TextXAlignment = Enum.TextXAlignment.Left

            button.Parent = keybind
            button.BackgroundColor3 = Color3.fromRGB(187, 131, 255)
            button.BackgroundTransparency = 1
            button.BorderSizePixel = 0
            button.Position = UDim2.new(7.097111e-8, 0, 0, 0)
            button.Size = UDim2.new(0.978837132, 0, 1, 0)
            button.Font = Enum.Font.BuilderSansBold
            button.Text = "--"
            button.TextColor3 = Color3.fromRGB(155, 155, 155)
            button.TextSize = 14
            button.TextStrokeTransparency = 1
            button.TextXAlignment = Enum.TextXAlignment.Right

            local function updateValue(val)
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = val
                button.Text = keyNames[val] or val.Name
            end
            connect(inputService.InputBegan, function(input)
                local key = input.KeyCode == Enum.KeyCode.Unknown and input.UserInputType
                    or input.KeyCode
                if waitingForKey then
                    if not table.find(library.blacklisted, key) then
                        waitingForKey = false
                        library.flags[args.flag] = key
                        button.Text = keyNames[key] or key.Name
                        button.TextColor3 = Color3.fromRGB(155, 155, 155)
                    end
                end
                if not waitingForKey and key == library.flags[args.flag] and args.callback then
                    args.callback()
                end
            end)

            button.MouseButton1Click:Connect(function()
                if library.colorpicking then
                    return
                end
                library.flags[args.flag] = Enum.KeyCode.Unknown
                button.Text = "..."
                button.TextColor3 = Color3.new(0.2, 0.2, 0.2)
                waitingForKey = true
            end)

            library.flags[args.flag] = Enum.KeyCode.Unknown
            library.options[args.flag] = {
                type = "keybind",
                changeState = updateValue,
                skipflag = args.skipflag,
                oldargs = args,
            }

            updateValue(args.key or Enum.KeyCode.Unknown)
        end
        return group, groupbox
    end
    return tab
end

-- ────────────────────────────────────────────────────────────────────────
-- 5. STARTUP
-- ────────────────────────────────────────────────────────────────────────

buildControls()
actions.updateTitle()
draggable(menuFrame)
refreshPlayers()
do
    local elapsed = 1
    connect(runService.Heartbeat, function(dt)
        if not menu.Enabled or not roster.Parent.Parent.Visible then
            elapsed = 1
            return
        end
        elapsed = elapsed + dt
        if elapsed >= 1 then
            elapsed = 0
            actions.updateNetwork()
        end
    end)
end
connect(players.PlayerAdded, function()
    refreshPlayers()
end)
connect(players.PlayerRemoving, function(person)
    RemoveHighlight(person)
    refreshPlayers(person)
end)

-- A release after dragging never counts as a new outside press.
outside.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if not blocker.Visible or not menu.Enabled or (kind ~= Enum.UserInputType.MouseButton1
        and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch) then return end
    local x,y = mouse.X,mouse.Y
    if kind == Enum.UserInputType.Touch then
        local inset = guiService:GetGuiInset()
        x,y = input.Position.X-inset.X,input.Position.Y-inset.Y
    end
    local p,size = popup.AbsolutePosition,popup.AbsoluteSize
    if x < p.X or y < p.Y or x >= p.X+size.X or y >= p.Y+size.Y then
        actions.closePopup()
    end
end)

connect(inputService.InputBegan, handleBinding)
connect(inputService.InputEnded, endBinding)
connect(inputService.WindowFocusReleased, function()
    windowActive = false
    actions.dismissColour()
    releaseHeld()
end)
connect(inputService.WindowFocused, function()
    windowActive = true
end)
connect(inputService.TextBoxFocused, releaseHeld)

connect(runService.PreSimulation, updatePhysics)

-- Hold B to launch from the ground. Keep horizontal movement intact.
do
    local nextLaunch = 0
    connect(runService.Heartbeat, function()
        if not Settings.SuperJump or Settings.Fly or not windowActive
            or inputService:GetFocusedTextBox() or not inputService:IsKeyDown(Enum.KeyCode.B) then
            return
        end
        local now = os.clock()
        if now < nextLaunch then return end
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or humanoid.Sit or not root or root.Anchored then
            return
        end
        if humanoid.FloorMaterial == Enum.Material.Air
            and humanoid:GetState() ~= Enum.HumanoidStateType.Landed then
            return
        end
        local velocity = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(velocity.X, Settings.SuperJumpPower, velocity.Z)
        nextLaunch = now + Settings.SuperJumpCooldown
    end)
end
connect(inputService.InputEnded, actions.onInputEnded)
connect(runService.RenderStepped, actions.updateSpeed)

actions.updatePreview()

local renderName = "ZERO_" .. game:GetService("HttpService"):GenerateGUID(false)
runService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, function()
    actions.updatePreview()
    renderMarkers()
end)

connect(menu:GetPropertyChangedSignal("Enabled"), function()
    releaseHeld(bindings.Enabled)
end)
connect(runService.Heartbeat, updateHighlights)

-- Menu cursor uses the same inset and pointer coordinates as ZERO's popouts.
do
    local cross = make("Frame", menu, "CustomCursor", 0, 0, 11, 11)
    cross.BackgroundTransparency = 1
    cross.Visible = false
    cross.Active = false
    cross.ZIndex = 11000

    local function bar(name, x, y, width, height, layer)
        local part = make("Frame", cross, name, x, y, width, height)
        part.Active = false
        part.ZIndex = layer
        part.BackgroundColor3 = Color3.new(0, 0, 0)
        return part
    end
    bar("HorizontalOutline", 0, 4, 11, 3, 1)
    bar("VerticalOutline", 4, 0, 3, 11, 1)
    local horizontal = bar("Horizontal", 1, 5, 9, 1, 2)
    local vertical = bar("Vertical", 5, 1, 1, 9, 2)
    local savedIcon, lastColour, lastX, lastY
    local binding = renderName .. "_MenuCursor"

    local function restore()
        if savedIcon ~= nil then
            inputService.MouseIconEnabled = savedIcon
            savedIcon = nil
        end
        cross.Visible = false
    end

    local function refresh()
        if not (Settings.CustomCursor and menu.Enabled and menuFrame.Visible
            and windowActive and inputService.MouseEnabled and menu.Parent) then
            if savedIcon ~= nil then restore() end
            return
        end
        if savedIcon == nil then savedIcon = inputService.MouseIconEnabled end
        if inputService.MouseIconEnabled then inputService.MouseIconEnabled = false end
        local x, y = mouse.X, mouse.Y
        if x ~= lastX or y ~= lastY then
            cross.Position = UDim2.fromOffset(x - 5, y - 5)
            lastX, lastY = x, y
        end
        if Settings.CursorColour ~= lastColour then
            lastColour = Settings.CursorColour
            horizontal.BackgroundColor3 = lastColour
            vertical.BackgroundColor3 = lastColour
        end
        if not cross.Visible then cross.Visible = true end
    end

    connect(inputService.WindowFocusReleased, restore)
    connect(menu:GetPropertyChangedSignal("Enabled"), refresh)
    connect(menuFrame:GetPropertyChangedSignal("Visible"), refresh)
    runService:BindToRenderStep(binding, Enum.RenderPriority.Last.Value, refresh)
    function actions.stopMenuCursor()
        runService:UnbindFromRenderStep(binding)
        restore()
    end
end

-- Cleanup
local closed = false

local function cleanup()
    if closed then
        return
    end
    closed = true
    actions.stopMenuCursor()
    runService:UnbindFromRenderStep(renderName)
    actions.stopPlayerActions()
    stopFlight()
    restoreCollision()
    restoreMovement()
    for _, connection in ipairs(hooks) do
        connection:Disconnect()
    end
    ClearHighlights()
    overlay:Destroy()
    pageTemplate:Destroy()
    buttonTemplate:Destroy()
end

menu.Destroying:Connect(cleanup)
if script and script.Destroying then
    connect(script.Destroying, function()
        cleanup()
        menu:Destroy()
    end)
end


local switching = false
function actions.nextStyle()
    if switching or closed then return end
    switching = true
    task.defer(function()
        if closed then return end
        local snapshot = {
            presets = presets, roles = listRoles, values = {}, modes = {},
            selected = flags[configFlag], filter = Settings.HighlightFilter,
            lock = Settings.LockMode, line = Settings.TargetLineColour,
            walls = Settings.ThroughWalls, accessories = Settings.IncludeAccessories,
        }
        for key, option in pairs(library.options) do
            if not option.skipflag and not bindings[key] and key ~= "menuaccent" and key ~= "domainaccent" then
                snapshot.values[key] = flags[key]
            end
        end
        for id, entry in pairs(bindings) do
            snapshot.modes[id] = {mode = entry.mode, key = entry.key, armed = entry.armed}
        end
        local ok, err = pcall(launch, index % #styles + 1, snapshot, function()
            cleanup()
            menu:Destroy()
        end)
        if not ok then
            switching = false
            warn("ZERO style change failed: " .. tostring(err))
            if not closed then library:notify("Could not switch style") end
        end
    end)
end

if saved then
    Settings.LockMode, Settings.HighlightFilter = saved.lock, saved.filter
    Settings.TargetLineColour = saved.line
    Settings.ThroughWalls, Settings.IncludeAccessories = saved.walls, saved.accessories
    for key, value in pairs(saved.values) do
        local option = library.options[key]
        if option then option.changeState(value) end
    end
    for id, details in pairs(saved.modes) do
        local entry = bindings[id]
        if entry then
            entry.mode, entry.key, entry.held = details.mode, details.key, false
            library.options[id].changeState(details.armed)
        end
    end
    actions.updateTitle()
    if library:refreshConfigs() and saved.selected and presets[saved.selected] then
        getConfigBox(configFlag).changeState(saved.selected)
    end
    saved = nil
else
    actions.startConfigs()
end

end
local function launch(index, saved, closeCurrent)
    local create = menus[styles[index]]
    if closeCurrent then closeCurrent() end
    return create(styles, index, launch, saved)
end

launch(1)
