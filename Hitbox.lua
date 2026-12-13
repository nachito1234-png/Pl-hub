--[[
    PRISON LIFE - HITBOX EXPANDER + ESP
    script made by: xionyx_12 (en tiktok / on tiktok)
]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Teams      = game:GetService("Teams")
local LP         = Players.LocalPlayer

for _, p in ipairs(workspace:GetChildren()) do
    if p.Name:match("^HB_") then pcall(function() p:Destroy() end) end
end

local CRIM_POS = Vector3.new(-980.89, 94.13, 1893.62)

local HB = {
    enabled = false,
    size = 4,
    transparency = 0.6,
    shape = "Block",
    hue = 0,
    show = false,
    teams = {},
}

local ESP = {
    enabled = false,
    hue = 145,
    teamColor = false,
    textSize = 14,
    textStroke = 0.4,
    showName = true,
    nameHue = 145,
    showTeam = false,
    showDist = true,
    distHue = 145,
    distUnit = "m",
    showHealth = true,
    healthHue = 120,
    healthWidth = 3,
    showHealthText = false,
    showDot = false,
    dotHue = 145,
    showBox = false,
    boxStyle = "Completo",
    boxThickness = 1,
    boxFill = false,
    boxFillTransparency = 0.85,
    boxW = 80,
    highlight = true,
    hlFill = 0.35,
    hlOutline = true,
    maxDist = 500,
    fade = false,
}

local ACCENT = Color3.fromRGB(255, 78, 78)
local ACCENT_DARK = Color3.fromRGB(150, 34, 44)
local CARD = Color3.fromRGB(32, 35, 41)
local CARD_ON = Color3.fromRGB(0, 92, 60)

local function hueColor(h) return Color3.fromHSV(h / 360, 1, 1) end
local function isPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function teamAllowed(plr)
    if plr == LP then return false end
    local name = plr.Team and plr.Team.Name
    if not name then return true end
    local v = HB.teams[name]
    if v == nil then return true end
    return v
end

local function teamNames()
    local seen, list = {}, {}
    for _, t in ipairs(Teams:GetChildren()) do
        if t:IsA("Team") and not seen[t.Name] then
            seen[t.Name] = true
            list[#list + 1] = t.Name
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        local tn = plr.Team and plr.Team.Name
        if tn and not seen[tn] then
            seen[tn] = true
            list[#list + 1] = tn
        end
    end
    table.sort(list)
    return list
end

local function initTeams()
    for _, name in ipairs(teamNames()) do
        if HB.teams[name] == nil then
            HB.teams[name] = (LP.Team == nil or name ~= LP.Team.Name)
        end
    end
end

-- ============================ GUI ============================
local gui = Instance.new("ScreenGui")
gui.Name = "PL_HitboxESP"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0.92, 0, 0.86, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(19, 21, 25)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(238, 300)
sizeLimit.MaxSize = Vector2.new(340, 600)
sizeLimit.Parent = main

local outline = Instance.new("UIStroke", main)
outline.Color = ACCENT
outline.Thickness = 1
outline.Transparency = 0.55

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = ACCENT
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)

local headerFoot = Instance.new("Frame")
headerFoot.Size = UDim2.new(1, 0, 0, 14)
headerFoot.Position = UDim2.new(0, 0, 1, -14)
headerFoot.BackgroundColor3 = ACCENT
headerFoot.BorderSizePixel = 0
headerFoot.Parent = header

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromRGB(255, 108, 92), ACCENT_DARK)
grad.Rotation = 15
grad.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -58, 0, 24)
title.Position = UDim2.new(0, 14, 0, 7)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(255, 250, 250)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "XIONYX HUB"
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -58, 0, 14)
subtitle.Position = UDim2.new(0, 14, 0, 27)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 9
subtitle.TextColor3 = Color3.fromRGB(255, 220, 220)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Text = "by xionyx_12 (en tiktok / on tiktok)"
subtitle.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
closeBtn.BackgroundTransparency = 0.78
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "x"
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

local float = Instance.new("TextButton")
float.Size = UDim2.new(0, 52, 0, 52)
float.Position = UDim2.new(1, -68, 0.62, 0)
float.BackgroundColor3 = ACCENT
float.BorderSizePixel = 0
float.Font = Enum.Font.GothamBold
float.TextSize = 14
float.TextColor3 = Color3.fromRGB(28, 18, 18)
float.Text = "X"
float.Visible = false
float.Parent = gui
Instance.new("UICorner", float).CornerRadius = UDim.new(1, 0)
local floatStroke = Instance.new("UIStroke", float)
floatStroke.Color = Color3.fromRGB(255, 255, 255)
floatStroke.Transparency = 0.65

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 36)
tabBar.Position = UDim2.new(0, 10, 0, 54)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.Parent = tabBar

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -128)
body.Position = UDim2.new(0, 10, 0, 96)
body.BackgroundTransparency = 1
body.Parent = main

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 22)
footer.Position = UDim2.new(0, 10, 1, -26)
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.GothamMedium
footer.TextSize = 10
footer.TextColor3 = Color3.fromRGB(120, 126, 138)
footer.Text = "script made by: xionyx_12 (en tiktok / on tiktok)"
footer.Parent = main

do
    local dragging, startPos, startOff
    header.InputBegan:Connect(function(i)
        if isPointer(i) then dragging, startPos, startOff = true, i.Position, main.Position end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - startPos
            main.Position = UDim2.new(startOff.X.Scale, startOff.X.Offset + d.X, startOff.Y.Scale, startOff.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPointer(i) then dragging = false end
    end)
end

do
    local dragging, startPos, startOff, moved
    float.InputBegan:Connect(function(i)
        if isPointer(i) then
            dragging, moved = true, 0
            startPos, startOff = i.Position, float.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - startPos
            moved = math.max(moved, d.Magnitude)
            float.Position = UDim2.new(startOff.X.Scale, startOff.X.Offset + d.X, startOff.Y.Scale, startOff.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if dragging and isPointer(i) then
            dragging = false
            if moved < 12 then
                main.Visible = true
                float.Visible = false
            end
        end
    end)
end

closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    float.Visible = true
end)

-- ============================ WIDGETS ============================
local function makeTab(text, order)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1 / 3, -4, 1, 0)
    b.BackgroundColor3 = Color3.fromRGB(30, 33, 39)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(160, 166, 178)
    b.Text = text
    b.LayoutOrder = order
    b.Parent = tabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local function makePage()
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 4
    f.ScrollBarImageColor3 = ACCENT
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    pcall(function() f.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    f.ScrollingDirection = Enum.ScrollingDirection.Y
    f.Visible = false
    f.Parent = body
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 6)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f
    local pad = Instance.new("UIPadding")
    pad.PaddingBottom = UDim.new(0, 14)
    pad.Parent = f

    task.spawn(function()
        while f.Parent do
            task.wait(0.5)
            local h = l.AbsoluteContentSize.Y
            if h > 0 then f.CanvasSize = UDim2.new(0, 0, 0, h + 20) end
        end
    end)

    return f
end

local groupsByPage = {hb = {}, esp = {}}

local function group(parent, pageKey, titleText, order)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 0)
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = order
    wrap.Parent = parent

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.Parent = wrap

    local head = Instance.new("TextButton")
    head.Size = UDim2.new(1, 0, 0, 34)
    head.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
    head.BorderSizePixel = 0
    head.Font = Enum.Font.GothamBold
    head.TextSize = 11
    head.TextColor3 = Color3.fromRGB(198, 203, 214)
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.Text = "  " .. string.upper(titleText)
    head.Parent = wrap
    Instance.new("UICorner", head).CornerRadius = UDim.new(0, 10)

    local mark = Instance.new("TextLabel")
    mark.Size = UDim2.new(0, 22, 1, 0)
    mark.Position = UDim2.new(1, -26, 0, 0)
    mark.BackgroundTransparency = 1
    mark.Font = Enum.Font.GothamBold
    mark.TextSize = 14
    mark.TextColor3 = ACCENT
    mark.Text = "+"
    mark.Parent = head

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.BackgroundTransparency = 1
    content.Visible = false
    content.Parent = wrap

    local cl = Instance.new("UIListLayout")
    cl.Padding = UDim.new(0, 6)
    cl.Parent = content

    local entry = {head = head, content = content, mark = mark}
    table.insert(groupsByPage[pageKey], entry)

    head.MouseButton1Click:Connect(function()
        local opening = not content.Visible
        for _, other in ipairs(groupsByPage[pageKey]) do
            if other ~= entry then
                other.content.Visible = false
                other.mark.Text = "+"
                other.head.TextColor3 = Color3.fromRGB(198, 203, 214)
            end
        end
        content.Visible = opening
        mark.Text = opening and "-" or "+"
        head.TextColor3 = opening and ACCENT or Color3.fromRGB(198, 203, 214)
    end)

    return content
end

local function toggle(parent, text, order, def, cb)
    local state = def
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = state and CARD_ON or CARD
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(228, 230, 236)
    b.Text = text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.LayoutOrder = order
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = b

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 8, 0, 8)
    dot.Position = UDim2.new(1, -18, 0.5, -4)
    dot.BackgroundColor3 = state and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(90, 95, 106)
    dot.BorderSizePixel = 0
    dot.Parent = b
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local obj = {}
    function obj.set(v)
        state = v
        b.BackgroundColor3 = v and CARD_ON or CARD
        dot.BackgroundColor3 = v and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(90, 95, 106)
        cb(v)
    end
    obj.button = b

    b.MouseButton1Click:Connect(function()
        obj.set(not state)
    end)
    return obj
end

local function cycle(parent, text, order, options, defIndex, cb)
    local idx = defIndex or 1
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = CARD
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(228, 230, 236)
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Text = text .. "  ·  " .. tostring(options[idx])
    b.LayoutOrder = order
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = b

    local obj = {}
    function obj.set(value)
        for i, opt in ipairs(options) do
            if opt == value then idx = i break end
        end
        b.Text = text .. "  ·  " .. tostring(options[idx])
        cb(options[idx])
    end
    obj.button = b

    b.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        b.Text = text .. "  ·  " .. tostring(options[idx])
        cb(options[idx])
    end)
    return obj
end

local function slider(parent, scroll, text, order, min, max, def, dec, cb)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 46)
    holder.BackgroundColor3 = CARD
    holder.BorderSizePixel = 0
    holder.LayoutOrder = order
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)

    local function fmt(v)
        if dec == 0 then return tostring(math.floor(v + 0.5)) end
        return string.format("%." .. dec .. "f", v)
    end

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 17)
    lbl.Position = UDim2.new(0, 12, 0, 5)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(196, 200, 210)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text .. "  ·  " .. fmt(def)
    lbl.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 10)
    bar.Position = UDim2.new(0, 12, 0, 27)
    bar.BackgroundColor3 = Color3.fromRGB(56, 60, 70)
    bar.BorderSizePixel = 0
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((def - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local obj = {}
    function obj.set(v)
        v = math.clamp(v, min, max)
        if dec == 0 then v = math.floor(v + 0.5) end
        local rel = (v - min) / (max - min)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = text .. "  ·  " .. fmt(v)
        cb(v)
    end
    obj.holder = holder

    local dragging = false
    local function apply(px)
        local rel = math.clamp((px - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        obj.set(min + (max - min) * rel)
    end

    bar.InputBegan:Connect(function(i)
        if isPointer(i) then
            dragging = true
            scroll.ScrollingEnabled = false
            apply(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then apply(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if dragging and isPointer(i) then
            dragging = false
            scroll.ScrollingEnabled = true
        end
    end)

    return obj
end

local function action(parent, text, order, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = CARD
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(228, 230, 236)
    b.Text = text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.LayoutOrder = order
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = b
    b.MouseButton1Click:Connect(function()
        b.BackgroundColor3 = Color3.fromRGB(60, 64, 74)
        task.delay(0.15, function() b.BackgroundColor3 = CARD end)
        cb()
    end)
    return b
end

local function note(parent, text, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 10
    l.TextColor3 = Color3.fromRGB(130, 136, 148)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.LayoutOrder = order
    l.Parent = parent
    return l
end

local function infoCard(parent, order, titleText, bodyText)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = CARD
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 9)
    pad.PaddingBottom = UDim.new(0, 9)
    pad.Parent = card

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 4)
    lay.Parent = card

    if titleText then
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, 0, 0, 15)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        t.TextColor3 = ACCENT
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = titleText
        t.Parent = card
    end

    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, 0, 0, 0)
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.TextWrapped = true
    b.TextColor3 = Color3.fromRGB(190, 195, 205)
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Text = bodyText
    b.Parent = card

    return card
end

-- ============================ HITBOX REAL ============================
local hbParts = {}
local scaled = {}

local function bodyOf(char)
    return char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("HumanoidRootPart")
end

local function scalePartOf(char)
    return char:FindFirstChild("HumanoidRootPart") or bodyOf(char)
end

local function destroyHitbox(plr)
    local p = hbParts[plr]
    if p then pcall(function() p:Destroy() end) end
    hbParts[plr] = nil
end

local function restore(plr)
    local rec = scaled[plr]
    if rec and rec.part and rec.part.Parent then
        pcall(function()
            if rec.part.Size ~= rec.size then rec.part.Size = rec.size end
        end)
    end
    scaled[plr] = nil
end

local function clearAllHitboxes()
    for plr in pairs(hbParts) do destroyHitbox(plr) end
    for plr in pairs(scaled) do restore(plr) end
end

local function makeBox(plr)
    destroyHitbox(plr)
    local c = plr.Character
    local anchor = c and bodyOf(c)
    if not anchor then return end

    local part = Instance.new("Part")
    part.Name = "HB_" .. plr.Name
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.CastShadow = false
    part.Material = Enum.Material.ForceField
    part.Color = hueColor(HB.hue)
    part.Shape = Enum.PartType[HB.shape]
    part.Size = Vector3.new(HB.size, HB.size, HB.size)
    part.Transparency = HB.transparency

    local weld = Instance.new("Weld")
    weld.Part0 = anchor
    weld.Part1 = part
    weld.C0 = CFrame.new(0, 0, 0)
    weld.Parent = part

    part.Parent = c
    hbParts[plr] = part
end

local function applyToPlayer(plr)
    local c = plr.Character
    if not c then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    local h = c:FindFirstChildOfClass("Humanoid")
    if h and h.Sit then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    local want = scalePartOf(c)
    if not want then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    local rec = scaled[plr]
    if rec and rec.part ~= want then
        restore(plr)
        rec = nil
    end
    if not rec then
        rec = {part = want, size = want.Size}
        scaled[plr] = rec
    end

    rec.part.CanQuery = true
    local s = HB.size
    local target = Vector3.new(s, s * 1.25, s)
    if rec.part.Size ~= target then
        rec.part.Size = target
    end

    if HB.show then
        local box = hbParts[plr]
        if not box or not box.Parent or box.Parent ~= c then
            makeBox(plr)
        else
            local wantSize = Vector3.new(s, s, s)
            if box.Size ~= wantSize then box.Size = wantSize end
            box.Color = hueColor(HB.hue)
            box.Shape = Enum.PartType[HB.shape]
            box.Transparency = HB.transparency
        end
    else
        destroyHitbox(plr)
    end
end

local function refreshHitboxes()
    if not HB.enabled then
        clearAllHitboxes()
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and teamAllowed(plr) then
            applyToPlayer(plr)
        else
            restore(plr)
            destroyHitbox(plr)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.35)
        if HB.enabled then refreshHitboxes() end
    end
end)

local function watchPlayer(plr)
    plr.CharacterAdded:Connect(function()
        restore(plr)
        destroyHitbox(plr)
        task.wait(0.7)
        if HB.enabled then refreshHitboxes() end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(plr)
    restore(plr)
    destroyHitbox(plr)
end)

-- ============================ ESP ============================
local espObjs = {}

local function removeESP(plr)
    local o = espObjs[plr]
    if not o then return end
    pcall(function() o.bg:Destroy() end)
    pcall(function() o.highlight:Destroy() end)
    espObjs[plr] = nil
end

local function clearESP()
    for plr in pairs(espObjs) do removeESP(plr) end
end

local function colFor(o, hueKey)
    if ESP.teamColor then
        local tc = o.plr.Team and o.plr.Team.TeamColor.Color
        if tc then return tc end
    end
    return hueColor(ESP[hueKey])
end

local function styleESP(o, dist)
    local fadeA = 1
    if ESP.fade then
        fadeA = math.clamp(1 - (dist / math.max(ESP.maxDist, 1)), 0.12, 1)
    end

    local base = colFor(o, "hue")

    o.highlight.FillColor = base
    o.highlight.OutlineColor = base
    o.highlight.FillTransparency = math.clamp((1 - ESP.hlFill) + (1 - fadeA), 0, 1)
    o.highlight.OutlineTransparency = ESP.hlOutline and math.clamp(1 - fadeA, 0, 1) or 1

    o.dot.BackgroundColor3 = colFor(o, "dotHue")
    o.dot.BackgroundTransparency = 1 - fadeA
    o.dot.Visible = ESP.showDot

    o.team.TextColor3 = colFor(o, "nameHue")
    o.team.TextSize = math.max(ESP.textSize - 4, 8)
    o.team.TextTransparency = 1 - fadeA
    o.team.Visible = ESP.showTeam

    o.name.TextColor3 = colFor(o, "nameHue")
    o.name.TextSize = ESP.textSize
    o.name.TextTransparency = 1 - fadeA
    o.name.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.name.Visible = ESP.showName

    o.dist.TextColor3 = colFor(o, "distHue")
    o.dist.TextSize = math.max(ESP.textSize - 3, 9)
    o.dist.TextTransparency = 1 - fadeA
    o.dist.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.dist.Visible = ESP.showDist

    o.hpBg.Visible = ESP.showHealth
    o.hpFg.Visible = ESP.showHealth
    o.hpBg.BackgroundTransparency = math.clamp(0.35 + (1 - fadeA), 0, 1)
    o.hpFg.BackgroundColor3 = colFor(o, "healthHue")
    o.hpFg.BackgroundTransparency = 1 - fadeA
    o.hpBg.Size = UDim2.new(0, ESP.healthWidth, 1, 0)

    o.hpText.TextColor3 = colFor(o, "healthHue")
    o.hpText.TextSize = math.max(ESP.textSize - 4, 8)
    o.hpText.TextTransparency = 1 - fadeA
    o.hpText.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.hpText.Visible = ESP.showHealthText

    o.box.Visible = ESP.showBox
    o.box.BackgroundColor3 = base
    o.box.BackgroundTransparency = ESP.boxFill and math.clamp(ESP.boxFillTransparency + (1 - fadeA), 0, 1) or 1
    o.box.Size = UDim2.new(1, 0, 1, 0)

    o.stroke.Color = base
    o.stroke.Thickness = ESP.boxThickness
    o.stroke.Transparency = 1 - fadeA
    o.stroke.Enabled = ESP.showBox and ESP.boxStyle == "Completo"

    for _, f in ipairs(o.corners) do
        f.BackgroundColor3 = base
        f.BackgroundTransparency = 1 - fadeA
        f.Visible = ESP.showBox and ESP.boxStyle == "Esquinas"
    end

    o.bg.Size = UDim2.new(0, ESP.boxW, 0, 62)
end

local function newESP(plr)
    if plr == LP or espObjs[plr] then return end
    local c = plr.Character
    if not c then return end
    local head = c:FindFirstChild("Head")
    if not head then return end

    local o = {plr = plr}

    o.highlight = Instance.new("Highlight")
    o.highlight.Name = "HB_HL"
    o.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    o.highlight.Adornee = c
    o.highlight.Parent = c

    local bg = Instance.new("BillboardGui")
    bg.Name = "HB_ESP"
    bg.AlwaysOnTop = true
    bg.LightInfluence = 0
    bg.MaxDistance = ESP.maxDist
    bg.Size = UDim2.new(0, ESP.boxW, 0, 62)
    bg.StudsOffset = Vector3.new(0, 2.6, 0)
    bg.Adornee = head
    bg.Parent = head
    o.bg = bg

    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 1, 0)
    box.BackgroundColor3 = Color3.new(1, 1, 1)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ZIndex = 1
    box.Parent = bg
    o.box = box

    local st = Instance.new("UIStroke")
    st.Thickness = 1
    st.Parent = box
    o.stroke = st

    o.corners = {}
    local cornerDefs = {
        {UDim2.new(0, 0, 0, 0), UDim2.new(0, 12, 0, 2)},
        {UDim2.new(0, 0, 0, 0), UDim2.new(0, 2, 0, 12)},
        {UDim2.new(1, -12, 0, 0), UDim2.new(0, 12, 0, 2)},
        {UDim2.new(1, -2, 0, 0), UDim2.new(0, 2, 0, 12)},
        {UDim2.new(0, 0, 1, -2), UDim2.new(0, 12, 0, 2)},
        {UDim2.new(0, 0, 1, -12), UDim2.new(0, 2, 0, 12)},
        {UDim2.new(1, -12, 1, -2), UDim2.new(0, 12, 0, 2)},
        {UDim2.new(1, -2, 1, -12), UDim2.new(0, 2, 0, 12)},
    }
    for i, d in ipairs(cornerDefs) do
        local f = Instance.new("Frame")
        f.Position = d[1]
        f.Size = d[2]
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.BorderSizePixel = 0
        f.ZIndex = 2
        f.Visible = false
        f.Parent = box
        o.corners[i] = f
    end

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 7, 0, 7)
    dot.Position = UDim2.new(0.5, -3, 0, -10)
    dot.BackgroundColor3 = Color3.new(1, 1, 1)
    dot.BorderSizePixel = 0
    dot.ZIndex = 3
    dot.Visible = false
    dot.Parent = bg
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    o.dot = dot

    local teamLbl = Instance.new("TextLabel")
    teamLbl.BackgroundTransparency = 1
    teamLbl.Size = UDim2.new(1, 0, 0, 11)
    teamLbl.Position = UDim2.new(0, 0, 0, 0)
    teamLbl.Font = Enum.Font.GothamMedium
    teamLbl.TextSize = 10
    teamLbl.TextStrokeTransparency = 0.5
    teamLbl.Text = plr.Team and plr.Team.Name or ""
    teamLbl.ZIndex = 3
    teamLbl.Visible = false
    teamLbl.Parent = bg
    o.team = teamLbl

    local nameLbl = Instance.new("TextLabel")
    nameLbl.BackgroundTransparency = 1
    nameLbl.Size = UDim2.new(1, 0, 0, 17)
    nameLbl.Position = UDim2.new(0, 0, 0, 12)
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 14
    nameLbl.TextStrokeTransparency = 0.4
    nameLbl.Text = plr.Name
    nameLbl.ZIndex = 3
    nameLbl.Parent = bg
    o.name = nameLbl

    local distLbl = Instance.new("TextLabel")
    distLbl.BackgroundTransparency = 1
    distLbl.Size = UDim2.new(1, 0, 0, 14)
    distLbl.Position = UDim2.new(0, 0, 0, 30)
    distLbl.Font = Enum.Font.GothamMedium
    distLbl.TextSize = 11
    distLbl.TextStrokeTransparency = 0.4
    distLbl.Text = ""
    distLbl.ZIndex = 3
    distLbl.Parent = bg
    o.dist = distLbl

    local hpText = Instance.new("TextLabel")
    hpText.BackgroundTransparency = 1
    hpText.Size = UDim2.new(1, 0, 0, 12)
    hpText.Position = UDim2.new(0, 0, 0, 45)
    hpText.Font = Enum.Font.GothamMedium
    hpText.TextSize = 10
    hpText.TextStrokeTransparency = 0.4
    hpText.Text = ""
    hpText.ZIndex = 3
    hpText.Visible = false
    hpText.Parent = bg
    o.hpText = hpText

    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(0, 3, 1, 0)
    hpBg.Position = UDim2.new(0, -8, 0, 0)
    hpBg.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    hpBg.BorderSizePixel = 0
    hpBg.ZIndex = 3
    hpBg.Parent = bg
    o.hpBg = hpBg

    local hpFg = Instance.new("Frame")
    hpFg.Size = UDim2.new(1, 0, 1, 0)
    hpFg.BackgroundColor3 = Color3.fromRGB(60, 255, 90)
    hpFg.BorderSizePixel = 0
    hpFg.ZIndex = 4
    hpFg.Parent = hpBg
    o.hpFg = hpFg

    espObjs[plr] = o
    styleESP(o, 0)
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if ESP.enabled then
            for plr, o in pairs(espObjs) do
                local c = plr.Character
                local head = c and c:FindFirstChild("Head")
                local root = c and c:FindFirstChild("HumanoidRootPart")
                local h = c and c:FindFirstChildOfClass("Humanoid")

                if c and head and root and h and h.Health > 0 and teamAllowed(plr) then
                    if o.bg.Parent ~= head then o.bg.Parent = head end
                    if o.highlight.Parent ~= c then o.highlight.Parent = c end
                    o.bg.Adornee = head
                    o.highlight.Adornee = c
                    o.bg.MaxDistance = ESP.maxDist

                    local dist = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
                    local visible = dist <= ESP.maxDist
                    o.bg.Enabled = visible
                    o.highlight.Enabled = visible and ESP.highlight

                    if visible then
                        local unit = ESP.distUnit == "m" and "m" or " studs"
                        o.dist.Text = math.floor(dist) .. unit
                        o.team.Text = plr.Team and plr.Team.Name or ""
                        local ratio = math.clamp(h.Health / h.MaxHealth, 0, 1)
                        o.hpFg.Size = UDim2.new(1, 0, ratio, 0)
                        o.hpFg.Position = UDim2.new(0, 0, 1 - ratio, 0)
                        o.hpText.Text = math.ceil(h.Health) .. " hp"
                        styleESP(o, dist)
                    end
                else
                    o.bg.Enabled = false
                    o.highlight.Enabled = false
                end
            end
        end
    end
end)

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.6)
        if ESP.enabled then
            removeESP(plr)
            newESP(plr)
        end
    end)
end)
Players.PlayerRemoving:Connect(removeESP)

-- respawn de los que ya estaban en la partida
for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then
        plr.CharacterAdded:Connect(function()
            task.wait(0.6)
            if ESP.enabled then
                removeESP(plr)
                newESP(plr)
            end
        end)
    end
end

-- ============================ PAGINAS ============================
local pageHB = makePage()
local pageESP = makePage()
local pageInfo = makePage()
pageHB.Visible = true

local tabHB = makeTab("HITBOX", 1)
local tabESP = makeTab("ESP", 2)
local tabInfo = makeTab("INFO", 3)

local function selectTab(which)
    pageHB.Visible = which == "hb"
    pageESP.Visible = which == "esp"
    pageInfo.Visible = which == "info"

    tabHB.BackgroundColor3 = which == "hb" and ACCENT or Color3.fromRGB(30, 33, 39)
    tabHB.TextColor3 = which == "hb" and Color3.fromRGB(30, 18, 18) or Color3.fromRGB(160, 166, 178)

    tabESP.BackgroundColor3 = which == "esp" and Color3.fromRGB(0, 200, 130) or Color3.fromRGB(30, 33, 39)
    tabESP.TextColor3 = which == "esp" and Color3.fromRGB(12, 26, 18) or Color3.fromRGB(160, 166, 178)

    tabInfo.BackgroundColor3 = which == "info" and Color3.fromRGB(90, 140, 255) or Color3.fromRGB(30, 33, 39)
    tabInfo.TextColor3 = which == "info" and Color3.fromRGB(12, 18, 30) or Color3.fromRGB(160, 166, 178)
end

tabHB.MouseButton1Click:Connect(function() selectTab("hb") end)
tabESP.MouseButton1Click:Connect(function() selectTab("esp") end)
tabInfo.MouseButton1Click:Connect(function() selectTab("info") end)

-- ============================ CONTENIDO HITBOX ============================
toggle(pageHB, "Hitbox expander", 1, false, function(v)
    HB.enabled = v
    if v then refreshHitboxes() else clearAllHitboxes() end
end)

local teamContent = group(pageHB, "hb", "Equipos", 2)
local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(1, 0, 0, 30)
refreshBtn.BackgroundColor3 = Color3.fromRGB(46, 50, 58)
refreshBtn.BorderSizePixel = 0
refreshBtn.Font = Enum.Font.GothamMedium
refreshBtn.TextSize = 11
refreshBtn.TextColor3 = Color3.fromRGB(225, 227, 232)
refreshBtn.Text = "recargar equipos"
refreshBtn.Parent = teamContent
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 8)

local teamBox = Instance.new("Frame")
teamBox.Size = UDim2.new(1, 0, 0, 0)
teamBox.BackgroundTransparency = 1
teamBox.Parent = teamContent
local teamLayout = Instance.new("UIListLayout")
teamLayout.Padding = UDim.new(0, 6)
teamLayout.Parent = teamBox

local function rebuildTeams()
    for _, ch in ipairs(teamBox:GetChildren()) do
        if ch:IsA("GuiObject") then ch:Destroy() end
    end
    local list = teamNames()
    if #list == 0 then
        note(teamBox, "cargando equipos...", 1)
        teamBox.Size = UDim2.new(1, 0, 0, 16)
        return
    end
    for i, name in ipairs(list) do
        if HB.teams[name] == nil then
            HB.teams[name] = (LP.Team == nil or name ~= LP.Team.Name)
        end
        toggle(teamBox, name, i, HB.teams[name], function(v)
            HB.teams[name] = v
            if HB.enabled then refreshHitboxes() end
        end)
    end
    teamBox.Size = UDim2.new(1, 0, 0, #list * 46 - 6)
end

refreshBtn.MouseButton1Click:Connect(function()
    initTeams()
    rebuildTeams()
    if HB.enabled then refreshHitboxes() end
end)

task.spawn(function()
    for _ = 1, 30 do
        task.wait(1)
        if #teamNames() > 0 then
            initTeams()
            rebuildTeams()
            return
        end
    end
end)

Teams.ChildAdded:Connect(function()
    initTeams()
    rebuildTeams()
end)

local sizeContent = group(pageHB, "hb", "Tamaño", 3)
slider(sizeContent, pageHB, "Tamaño del hitbox", 1, 2, 14, 4, 0, function(v)
    HB.size = v
    if HB.enabled then refreshHitboxes() end
end)

local boxContent = group(pageHB, "hb", "Caja visual", 4)
toggle(boxContent, "Mostrar caja", 1, false, function(v)
    HB.show = v
    if HB.enabled then refreshHitboxes() end
end)
cycle(boxContent, "Forma", 2, {"Block", "Ball", "Cylinder"}, 1, function(v)
    HB.shape = v
    if HB.enabled then refreshHitboxes() end
end)
slider(boxContent, pageHB, "Transparencia", 3, 0, 1, 0.6, 2, function(v)
    HB.transparency = v
    if HB.enabled then refreshHitboxes() end
end)
slider(boxContent, pageHB, "Color", 4, 0, 360, 0, 0, function(v)
    HB.hue = v
    if HB.enabled then refreshHitboxes() end
end)

local utilContent = group(pageHB, "hb", "Utilidades", 5)
action(utilContent, "Volverse criminal (TP)", 1, function()
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(CRIM_POS)
end)
note(utilContent, "te lleva al punto de escape del patio", 2)

-- ============================ CONTENIDO ESP ============================
toggle(pageESP, "Activar ESP", 1, false, function(v)
    ESP.enabled = v
    if v then
        for _, p in ipairs(Players:GetPlayers()) do newESP(p) end
    else
        clearESP()
    end
end)

local presets = Instance.new("Frame")
presets.Size = UDim2.new(1, 0, 0, 34)
presets.BackgroundTransparency = 1
presets.LayoutOrder = 2
presets.Parent = pageESP
local pl = Instance.new("UIListLayout")
pl.FillDirection = Enum.FillDirection.Horizontal
pl.Padding = UDim.new(0, 5)
pl.Parent = presets

local refs = {}

local function presetBtn(text, order, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1 / 3, -4, 1, 0)
    b.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(205, 210, 220)
    b.Text = text
    b.LayoutOrder = order
    b.Parent = presets
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        b.BackgroundColor3 = Color3.fromRGB(60, 64, 74)
        task.delay(0.15, function() b.BackgroundColor3 = Color3.fromRGB(38, 41, 48) end)
        cb()
    end)
    return b
end

local nameContent = group(pageESP, "esp", "Nombre", 3)
refs.showName = toggle(nameContent, "Mostrar nombre", 1, true, function(v) ESP.showName = v end)
refs.nameHue = slider(nameContent, pageESP, "Color del nombre", 2, 0, 360, 145, 0, function(v) ESP.nameHue = v end)
refs.showTeam = toggle(nameContent, "Mostrar equipo", 3, false, function(v) ESP.showTeam = v end)

local distContent = group(pageESP, "esp", "Distancia", 4)
refs.showDist = toggle(distContent, "Mostrar distancia", 1, true, function(v) ESP.showDist = v end)
refs.distUnit = cycle(distContent, "Unidad", 2, {"m", "studs"}, 1, function(v) ESP.distUnit = v end)
refs.distHue = slider(distContent, pageESP, "Color de distancia", 3, 0, 360, 145, 0, function(v) ESP.distHue = v end)

local hpContent = group(pageESP, "esp", "Vida", 5)
refs.showHealth = toggle(hpContent, "Barra de vida", 1, true, function(v) ESP.showHealth = v end)
refs.healthHue = slider(hpContent, pageESP, "Color de la barra", 2, 0, 360, 120, 0, function(v) ESP.healthHue = v end)
refs.healthWidth = slider(hpContent, pageESP, "Ancho de la barra", 3, 1, 8, 3, 0, function(v) ESP.healthWidth = v end)
refs.showHealthText = toggle(hpContent, "Texto de vida", 4, false, function(v) ESP.showHealthText = v end)

local dotContent = group(pageESP, "esp", "Marca", 6)
refs.showDot = toggle(dotContent, "Punto sobre la cabeza", 1, false, function(v) ESP.showDot = v end)
refs.dotHue = slider(dotContent, pageESP, "Color del punto", 2, 0, 360, 145, 0, function(v) ESP.dotHue = v end)

local eboxContent = group(pageESP, "esp", "Caja", 7)
refs.showBox = toggle(eboxContent, "Mostrar caja", 1, false, function(v) ESP.showBox = v end)
refs.boxStyle = cycle(eboxContent, "Estilo de caja", 2, {"Completo", "Esquinas"}, 1, function(v) ESP.boxStyle = v end)
refs.boxThickness = slider(eboxContent, pageESP, "Grosor de caja", 3, 1, 4, 1, 0, function(v) ESP.boxThickness = v end)
refs.boxFill = toggle(eboxContent, "Relleno de caja", 4, false, function(v) ESP.boxFill = v end)
refs.boxFillTransparency = slider(eboxContent, pageESP, "Transparencia relleno", 5, 0, 1, 0.85, 2, function(v) ESP.boxFillTransparency = v end)
refs.boxW = slider(eboxContent, pageESP, "Ancho de caja", 6, 40, 160, 80, 0, function(v) ESP.boxW = v end)
refs.hue = slider(eboxContent, pageESP, "Color de caja", 7, 0, 360, 145, 0, function(v) ESP.hue = v end)

local glowContent = group(pageESP, "esp", "Brillo", 8)
refs.highlight = toggle(glowContent, "Brillo", 1, true, function(v) ESP.highlight = v end)
refs.hlFill = slider(glowContent, pageESP, "Relleno del brillo", 2, 0, 1, 0.35, 2, function(v) ESP.hlFill = v end)
refs.hlOutline = toggle(glowContent, "Contorno del brillo", 3, true, function(v) ESP.hlOutline = v end)

local textContent = group(pageESP, "esp", "Texto", 9)
refs.textSize = slider(textContent, pageESP, "Tamaño de texto", 1, 10, 22, 14, 0, function(v) ESP.textSize = v end)
refs.textStroke = slider(textContent, pageESP, "Contorno del texto", 2, 0, 1, 0.4, 2, function(v) ESP.textStroke = v end)
refs.teamColor = toggle(textContent, "Color por equipo", 3, false, function(v) ESP.teamColor = v end)

local rangeContent = group(pageESP, "esp", "Alcance", 10)
refs.maxDist = slider(rangeContent, pageESP, "Distancia máxima", 1, 50, 2000, 500, 0, function(v) ESP.maxDist = v end)
refs.fade = toggle(rangeContent, "Desvanecer con la distancia", 2, false, function(v) ESP.fade = v end)

local function applyPreset(kind)
    if kind == "limpio" then
        refs.highlight.set(true)
        refs.hlFill.set(0.28)
        refs.hlOutline.set(true)
        refs.showName.set(true)
        refs.showDist.set(false)
        refs.showHealth.set(false)
        refs.showHealthText.set(false)
        refs.showBox.set(false)
        refs.showDot.set(true)
        refs.showTeam.set(false)
        refs.fade.set(true)
    elseif kind == "equilibrado" then
        refs.highlight.set(true)
        refs.hlFill.set(0.35)
        refs.hlOutline.set(true)
        refs.showName.set(true)
        refs.showDist.set(true)
        refs.showHealth.set(true)
        refs.showHealthText.set(false)
        refs.showBox.set(false)
        refs.showDot.set(false)
        refs.showTeam.set(false)
        refs.fade.set(true)
    elseif kind == "completo" then
        refs.highlight.set(true)
        refs.hlFill.set(0.42)
        refs.hlOutline.set(true)
        refs.showName.set(true)
        refs.showDist.set(true)
        refs.showHealth.set(true)
        refs.showHealthText.set(true)
        refs.showBox.set(true)
        refs.boxStyle.set("Completo")
        refs.showDot.set(false)
        refs.showTeam.set(true)
        refs.fade.set(false)
    end
end

presetBtn("LIMPIO", 1, function() applyPreset("limpio") end)
presetBtn("MEDIO", 2, function() applyPreset("equilibrado") end)
presetBtn("COMPLETO", 3, function() applyPreset("completo") end)

-- ============================ CONTENIDO INFO ============================
infoCard(pageInfo, 1, "Creador", "script made by: xionyx_12\n(en tiktok / on tiktok)\n\nSi lo compartís, dejá el crédito.")

infoCard(pageInfo, 2, "Qué hace", "Hitbox expander real: agranda la raíz del personaje enemigo en tu cliente, así los tiros que pasan cerca registran. La bala nunca se redirige.\n\nESP configurable con brillo, nombre, equipo, distancia, barra de vida, punto y caja.")

infoCard(pageInfo, 3, "Cómo se usa", "HITBOX: activá el expander y elegí los equipos donde querés que aplique.\n\nESP: activalo, elegí un preset arriba y ajustá lo que quieras en los grupos.\n\nUtilidades te lleva al punto de escape para volverte criminal.\n\nLa X cierra el menú y el botón flotante lo vuelve a abrir.")

infoCard(pageInfo, 4, "Notas", "A los presos tranquilos no les entra daño aunque la caja los marque: es del juego, no del script.\n\nSi un jugador está sentado en un auto la hitbox se pausa para no romper el asiento, y vuelve al bajarse.\n\nLa caja visual es solo referencia, el daño lo da el hitbox real.")

infoCard(pageInfo, 5, "Créditos", "Hecho por xionyx_12 en TikTok.\nSi lo ves publicado por otra cuenta, es copia.")

initTeams()
rebuildTeams()
selectTab("hb")
