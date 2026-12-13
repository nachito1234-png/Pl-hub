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
    size = 6,
    transparency = 0.6,
    shape = "Block",
    offsetY = 0,
    hue = 0,
    show = true,
    teams = {},
}

local ESP = {
    enabled = false,
    hue = 145,
    nameHue = 0,
    hpColor = Color3.fromRGB(80, 255, 120),
    hlAlpha = 0.35,
    walls = true,
    showName = true,
    showDist = true,
    showHealth = true,
    textSize = 13,
    style = "Completo",
    fill = false,
    fillTransparency = 0.85,
    boxW = 80,
    maxDist = 600,
    thickness = 1,
}

local ACCENT    = Color3.fromRGB(255, 78, 78)
local ACCENT_ESP = Color3.fromRGB(0, 210, 140)
local ACCENT_INF = Color3.fromRGB(90, 160, 255)
local CARD      = Color3.fromRGB(32, 35, 41)
local CARD_ON   = Color3.fromRGB(0, 92, 60)
local BG        = Color3.fromRGB(18, 20, 24)
local TXT       = Color3.fromRGB(226, 229, 235)
local TXT_DIM   = Color3.fromRGB(140, 146, 158)

local function hueColor(h) return Color3.fromHSV(h / 360, 1, 1) end
local function isPtr(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

--============================ EQUIPOS ============================
local function teamAllowed(plr)
    if plr == LP then return false end
    local name = plr.Team and plr.Team.Name
    if not name then return true end
    local v = HB.teams[name]
    if v == nil then return true end
    return v
end

local function initTeams()
    for _, t in ipairs(Teams:GetTeams()) do
        if HB.teams[t.Name] == nil then
            HB.teams[t.Name] = (LP.Team == nil or t ~= LP.Team)
        end
    end
end

--============================ HITBOX ============================
local hbParts = {}
local scaled = {}
local espObjs = {}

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
    weld.C0 = CFrame.new(0, HB.offsetY, 0)
    weld.Parent = part

    part.Parent = c
    hbParts[plr] = part
end

local function applyToPlayer(plr)
    local c = plr.Character
    local part = c and scalePartOf(c)
    if not part then
        destroyHitbox(plr)
        return
    end

    local h = c:FindFirstChildOfClass("Humanoid")
    if h and h.Sit then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    if not scaled[plr] then scaled[plr] = { part = part, size = part.Size } end
    local rec = scaled[plr]
    if rec.part ~= part then
        restore(plr)
        scaled[plr] = { part = part, size = part.Size }
        rec = scaled[plr]
    end

    part.CanQuery = true
    local s = HB.size
    local target = Vector3.new(s, s * 1.25, s)
    if part.Size ~= target then part.Size = target end

    if HB.show then
        local box = hbParts[plr]
        if not box or not box.Parent or box.Parent ~= c then
            makeBox(plr)
        else
            local want = Vector3.new(s, s, s)
            if box.Size ~= want then box.Size = want end
            box.Color = hueColor(HB.hue)
            box.Shape = Enum.PartType[HB.shape]
            box.Transparency = HB.transparency
            local weld = box:FindFirstChildOfClass("Weld")
            if weld then weld.C0 = CFrame.new(0, HB.offsetY, 0) end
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
        if plr.Character and scalePartOf(plr.Character) and teamAllowed(plr) then
            applyToPlayer(plr)
        else
            destroyHitbox(plr)
            restore(plr)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.4)
        if HB.enabled then refreshHitboxes() end
    end
end)

local function watchPlayer(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.7)
        if HB.enabled then refreshHitboxes() end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LP then watchPlayer(plr) end
end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(plr)
    destroyHitbox(plr)
    restore(plr)
    local o = espObjs[plr]
    if o then
        pcall(function() o.hl:Destroy() end)
        pcall(function() o.bg:Destroy() end)
        espObjs[plr] = nil
    end
end)

--============================ ESP ============================
local function removeESP(plr)
    local o = espObjs[plr]
    if not o then return end
    pcall(function() o.hl:Destroy() end)
    pcall(function() o.bg:Destroy() end)
    espObjs[plr] = nil
end

local function clearESP()
    for plr in pairs(espObjs) do removeESP(plr) end
end

local function newESP(plr)
    local c = plr.Character
    local head = c and c:FindFirstChild("Head")
    if not c or not head or espObjs[plr] then return end

    local o = { plr = plr }

    local hl = Instance.new("Highlight")
    hl.Name = "HB_HL"
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = c
    hl.Parent = c
    o.hl = hl

    local bg = Instance.new("BillboardGui")
    bg.Name = "HB_ESP"
    bg.AlwaysOnTop = true
    bg.LightInfluence = 0
    bg.ClipsDescendants = false
    bg.Size = UDim2.fromOffset(ESP.boxW, math.floor(ESP.boxW * 1.4))
    bg.Adornee = head
    bg.Parent = head
    o.bg = bg

    local box = Instance.new("Frame")
    box.Size = UDim2.fromScale(1, 1)
    box.BackgroundColor3 = hueColor(ESP.hue)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = bg
    o.box = box

    local st = Instance.new("UIStroke")
    st.Thickness = 1
    st.Color = hueColor(ESP.hue)
    st.Parent = box
    o.stroke = st

    o.corners = {}
    local defs = {
        { UDim2.new(0, 0, 0, 0), UDim2.new(0, 12, 0, 2) },
        { UDim2.new(0, 0, 0, 0), UDim2.new(0, 2, 0, 12) },
        { UDim2.new(1, -12, 0, 0), UDim2.new(0, 12, 0, 2) },
        { UDim2.new(1, -2, 0, 0), UDim2.new(0, 2, 0, 12) },
        { UDim2.new(0, 0, 1, -2), UDim2.new(0, 12, 0, 2) },
        { UDim2.new(0, 0, 1, -12), UDim2.new(0, 2, 0, 12) },
        { UDim2.new(1, -12, 1, -2), UDim2.new(0, 12, 0, 2) },
        { UDim2.new(1, -2, 1, -12), UDim2.new(0, 2, 0, 12) },
    }
    for _, d in ipairs(defs) do
        local f = Instance.new("Frame")
        f.Size = d[2]
        f.Position = d[1]
        f.BackgroundColor3 = hueColor(ESP.hue)
        f.BorderSizePixel = 0
        f.Visible = false
        f.Parent = box
        table.insert(o.corners, f)
    end

    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(0, 4, 1, 0)
    hpBg.Position = UDim2.new(0, -7, 0, 0)
    hpBg.BackgroundColor3 = Color3.new(0, 0, 0)
    hpBg.BackgroundTransparency = 0.4
    hpBg.BorderSizePixel = 0
    hpBg.Parent = bg
    o.hpBg = hpBg

    local hpFg = Instance.new("Frame")
    hpFg.Size = UDim2.fromScale(1, 1)
    hpFg.BackgroundColor3 = ESP.hpColor
    hpFg.BorderSizePixel = 0
    hpFg.Parent = hpBg
    o.hpFg = hpFg

    local name = Instance.new("TextLabel")
    name.BackgroundTransparency = 1
    name.AnchorPoint = Vector2.new(0.5, 1)
    name.Position = UDim2.new(0.5, 0, 0, -4)
    name.Size = UDim2.new(1, 40, 0, 14)
    name.Font = Enum.Font.GothamBold
    name.TextSize = ESP.textSize
    name.TextColor3 = hueColor(ESP.nameHue)
    name.TextStrokeTransparency = 0.4
    name.Text = plr.Name
    name.Parent = bg
    o.name = name

    local dist = Instance.new("TextLabel")
    dist.BackgroundTransparency = 1
    dist.AnchorPoint = Vector2.new(0.5, 0)
    dist.Position = UDim2.new(0.5, 0, 1, 3)
    dist.Size = UDim2.new(1, 40, 0, 14)
    dist.Font = Enum.Font.Gotham
    dist.TextSize = math.max(ESP.textSize - 3, 9)
    dist.TextColor3 = hueColor(ESP.nameHue)
    dist.TextStrokeTransparency = 0.4
    dist.Text = ""
    dist.Parent = bg
    o.dist = dist

    espObjs[plr] = o
    return o
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if ESP.enabled then
            local cam = workspace.CurrentCamera
            for _, plr in ipairs(Players:GetPlayers()) do
                if teamAllowed(plr) then
                    local c = plr.Character
                    local head = c and c:FindFirstChild("Head")
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if head and h and h.Health > 0 and cam then
                        local o = espObjs[plr] or newESP(plr)
                        if o then
                            if o.hl.Parent ~= c then o.hl.Parent = c end
                            if o.bg.Parent ~= head then o.bg.Parent = head end
                            o.hl.Adornee = c
                            o.bg.Adornee = head

                            local dist = (head.Position - cam.CFrame.Position).Magnitude
                            local ratio = math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1)
                            local col = hueColor(ESP.hue)

                            o.box.BackgroundColor3 = col
                            o.box.BackgroundTransparency = ESP.fill and ESP.fillTransparency or 1
                            o.stroke.Color = col
                            o.stroke.Thickness = ESP.thickness
                            o.stroke.Enabled = ESP.style == "Completo"
                            for _, f in ipairs(o.corners) do
                                f.BackgroundColor3 = col
                                f.Visible = ESP.style == "Esquinas"
                            end

                            o.name.Text = plr.Name
                            o.name.TextColor3 = hueColor(ESP.nameHue)
                            o.name.TextSize = ESP.textSize
                            o.name.Visible = ESP.showName

                            o.dist.Text = math.floor(dist) .. "m"
                            o.dist.TextColor3 = hueColor(ESP.nameHue)
                            o.dist.TextSize = math.max(ESP.textSize - 3, 9)
                            o.dist.Visible = ESP.showDist

                            o.hpBg.Visible = ESP.showHealth
                            o.hpFg.Visible = ESP.showHealth
                            o.hpFg.BackgroundColor3 = ESP.hpColor
                            o.hpFg.Size = UDim2.new(1, 0, ratio, 0)
                            o.hpFg.Position = UDim2.new(0, 0, 1 - ratio, 0)

                            o.bg.Size = UDim2.fromOffset(ESP.boxW, math.floor(ESP.boxW * 1.4))
                            o.bg.Enabled = dist <= ESP.maxDist
                            o.bg.AlwaysOnTop = ESP.walls

                            o.hl.Enabled = o.bg.Enabled
                            o.hl.FillColor = col
                            o.hl.FillTransparency = 1 - ESP.hlAlpha
                            o.hl.OutlineColor = col
                            o.hl.DepthMode = ESP.walls and Enum.HighlightDepthMode.AlwaysOnTop
                                or Enum.HighlightDepthMode.Occluded
                        end
                    else
                        removeESP(plr)
                    end
                elseif espObjs[plr] then
                    removeESP(plr)
                end
            end
        end
    end
end)

--============================ GUI ============================
local gui = Instance.new("ScreenGui")
gui.Name = "PL_HitboxESP"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0.9, 0, 0.84, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local limit = Instance.new("UISizeConstraint")
limit.MinSize = Vector2.new(268, 380)
limit.MaxSize = Vector2.new(370, 640)
limit.Parent = main

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(70, 76, 88)
mainStroke.Thickness = 1

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundTransparency = 1
header.Parent = main

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 9)
title.Size = UDim2.new(1, -60, 0, 20)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextColor3 = ACCENT
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "PRISON LIFE"
title.Parent = header

local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Position = UDim2.fromOffset(14, 29)
sub.Size = UDim2.new(1, -60, 0, 14)
sub.Font = Enum.Font.Gotham
sub.TextSize = 11
sub.TextColor3 = TXT_DIM
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Text = "hitbox expander · by xionyx_12 (en tiktok / on tiktok)"
sub.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -36, 0, 12)
closeBtn.BackgroundColor3 = CARD
closeBtn.AutoButtonColor = false
closeBtn.Text = "×"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 17
closeBtn.TextColor3 = TXT_DIM
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 34)
tabBar.Position = UDim2.fromOffset(10, 56)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main
local tabLay = Instance.new("UIListLayout")
tabLay.FillDirection = Enum.FillDirection.Horizontal
tabLay.Padding = UDim.new(0, 6)
tabLay.Parent = tabBar

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -128)
scroll.Position = UDim2.fromOffset(10, 96)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Color3.fromRGB(90, 96, 108)
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = main

local scrollPad = Instance.new("UIPadding")
scrollPad.PaddingTop = UDim.new(0, 4)
scrollPad.PaddingBottom = UDim.new(0, 10)
scrollPad.Parent = scroll

local scrollLay = Instance.new("UIListLayout")
scrollLay.Padding = UDim.new(0, 8)
scrollLay.Parent = scroll

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.AnchorPoint = Vector2.new(0, 1)
footer.Position = UDim2.new(0, 0, 1, -6)
footer.Size = UDim2.new(1, 0, 0, 18)
footer.Font = Enum.Font.Gotham
footer.TextSize = 10
footer.TextColor3 = TXT_DIM
footer.Text = "script made by: xionyx_12 (en tiktok / on tiktok)"
footer.Parent = main

local fab = Instance.new("TextButton")
fab.Size = UDim2.fromOffset(48, 48)
fab.Position = UDim2.new(1, -62, 0.5, -24)
fab.BackgroundColor3 = CARD
fab.AutoButtonColor = false
fab.Text = "HB"
fab.Font = Enum.Font.GothamBlack
fab.TextSize = 14
fab.TextColor3 = ACCENT
fab.Visible = false
fab.Parent = gui
Instance.new("UICorner", fab).CornerRadius = UDim.new(0, 24)

local function setVisible(v)
    main.Visible = v
    fab.Visible = not v
end
closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)

do
    local fdrag, fstart, fpos
    fab.InputBegan:Connect(function(i) if isPtr(i) then fdrag, fstart, fpos = true, i.Position, fab.Position end end)
    UIS.InputChanged:Connect(function(i)
        if fdrag and isMove(i) then
            local d = i.Position - fstart
            fab.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i) if isPtr(i) then fdrag = false end end)
    fab.InputBegan:Connect(function(i) if isPtr(i) then setVisible(true) end end)
end

do
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(i)
        if isPtr(i) then
            dragging, dragStart, startPos = true, i.Position, main.Position
        end
    end)
    UIS.InputEnded:Connect(function(i) if isPtr(i) then dragging = false end end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

--============================ WIDGETS ============================
local function card(parent, order, height)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, height)
    f.BackgroundColor3 = CARD
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    return f
end

local function label(parent, text, order, color)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextColor3 = color or TXT_DIM
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = string.upper(text)
    l.LayoutOrder = order
    l.Parent = parent
    return l
end

local function toggle(parent, text, order, default, cb)
    local holder = card(parent, order, 40)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextColor3 = TXT
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = holder

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.fromOffset(38, 21)
    sw.Position = UDim2.new(1, -50, 0.5, -10)
    sw.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
    sw.AutoButtonColor = false
    sw.Text = ""
    sw.Parent = holder
    Instance.new("UICorner", sw).CornerRadius = UDim.new(0, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(15, 15)
    knob.Position = UDim2.new(0, 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(190, 195, 205)
    knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 8)

    local state = default
    local function apply(v)
        state = v
        sw.BackgroundColor3 = v and CARD_ON or Color3.fromRGB(48, 52, 60)
        knob.Position = UDim2.new(v and 1 or 0, v and -18 or 3, 0.5, -7)
        knob.BackgroundColor3 = v and Color3.fromRGB(0, 235, 155) or Color3.fromRGB(190, 195, 205)
        if cb then cb(v) end
    end

    sw.InputBegan:Connect(function(i) if isPtr(i) then apply(not state) end end)
    apply(default)
    return holder
end

local function slider(parent, text, order, min, max, default, dec, cb)
    local holder = card(parent, order, 52)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(12, 6)
    lbl.Size = UDim2.new(1, -80, 0, 14)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = TXT_DIM
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local val = default
    local function fmt(v)
        if dec and dec > 0 then return string.format("%." .. dec .. "f", v) end
        return tostring(math.floor(v + 0.5))
    end

    local box = Instance.new("TextLabel")
    box.Size = UDim2.fromOffset(54, 17)
    box.Position = UDim2.new(1, -66, 0, 5)
    box.BackgroundColor3 = Color3.fromRGB(45, 49, 57)
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 11
    box.TextColor3 = TXT
    box.Text = fmt(default)
    box.Parent = holder
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 10)
    bar.Position = UDim2.fromOffset(12, 30)
    bar.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 5)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 20)
    hit.Position = UDim2.fromOffset(0, -5)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bar

    local function set(v, silent)
        v = math.clamp(v, min, max)
        if dec and dec > 0 then
            v = math.floor(v * 10 ^ dec + 0.5) / 10 ^ dec
        else
            v = math.floor(v + 0.5)
        end
        val = v
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        box.Text = fmt(v)
        if not silent and cb then cb(v) end
    end

    local sliding = false
    local function fromX(x)
        set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
    end

    hit.InputBegan:Connect(function(i)
        if isPtr(i) then
            sliding = true
            scroll.ScrollingEnabled = false
            fromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if sliding and isMove(i) then fromX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if sliding and isPtr(i) then
            sliding = false
            scroll.ScrollingEnabled = true
        end
    end)

    set(default, true)
    if cb then cb(default) end
    return holder
end

local function cycle(parent, text, order, options, default, cb)
    local holder = card(parent, order, 40)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(12, 0)
    lbl.Size = UDim2.new(1, -110, 1, 0)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextColor3 = TXT
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = holder

    local idx = default or 1
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(84, 24)
    btn.Position = UDim2.new(1, -96, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.TextColor3 = TXT
    btn.Text = options[idx]
    btn.Parent = holder
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.InputBegan:Connect(function(i)
        if not isPtr(i) then return end
        idx = idx % #options + 1
        btn.Text = options[idx]
        if cb then cb(options[idx]) end
    end)

    if cb then cb(options[idx]) end
    return holder
end

local function colorRow(parent, text, order, hueDefault, cb)
    local holder = card(parent, order, 46)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(12, 5)
    lbl.Size = UDim2.new(1, -60, 0, 14)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = TXT_DIM
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 10)
    bar.Position = UDim2.fromOffset(12, 26)
    bar.BackgroundColor3 = Color3.new(1, 1, 1)
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 5)

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
        ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
        ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
        ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
    })
    grad.Parent = bar

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(8, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(hueDefault / 360, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = bar
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 4)
    local kn = Instance.new("UIStroke", knob)
    kn.Color = Color3.new(0, 0, 0)
    kn.Transparency = 0.5

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 20)
    hit.Position = UDim2.fromOffset(0, -5)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bar

    local hue = hueDefault
    local function set(h, silent)
        hue = math.clamp(h, 0, 359)
        knob.Position = UDim2.new(hue / 360, 0, 0.5, 0)
        if not silent and cb then cb(hueColor(hue)) end
    end

    local sliding = false
    local function fromX(x)
        set(360 * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 0.999))
    end

    hit.InputBegan:Connect(function(i)
        if isPtr(i) then
            sliding = true
            scroll.ScrollingEnabled = false
            fromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if sliding and isMove(i) then fromX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if sliding and isPtr(i) then
            sliding = false
            scroll.ScrollingEnabled = true
        end
    end)

    if cb then cb(hueColor(hue)) end
    return holder
end

local function button(parent, text, order, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 36)
    b.BackgroundColor3 = Color3.fromRGB(45, 49, 57)
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = TXT
    b.Text = text
    b.LayoutOrder = order
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.InputBegan:Connect(function(i) if isPtr(i) then b.BackgroundColor3 = Color3.fromRGB(58, 63, 72) end end)
    b.InputEnded:Connect(function(i) if isPtr(i) then b.BackgroundColor3 = Color3.fromRGB(45, 49, 57) end end)
    b.MouseButton1Click:Connect(function() if cb then cb() end end)
    return b
end

local function infoCard(parent, order, titleText, bodyText, accent)
    local c = card(parent, order, 10)
    c.AutomaticSize = Enum.AutomaticSize.Y
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 9)
    pad.PaddingBottom = UDim.new(0, 9)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = c
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 4)
    lay.Parent = c

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 14)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 11
    t.TextColor3 = accent or ACCENT
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = titleText
    t.Parent = c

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
    b.Parent = c

    return c
end

--============================ PESTAÑAS ============================
local pageHB  = Instance.new("ScrollingFrame")
local pageESP = Instance.new("ScrollingFrame")
local pageINF = Instance.new("ScrollingFrame")

local pages = {
    hb  = pageHB,
    esp = pageESP,
    inf = pageINF,
}

for key, p in pairs(pages) do
    p.Size = UDim2.new(1, -20, 1, -128)
    p.Position = UDim2.fromOffset(10, 96)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(90, 96, 108)
    p.CanvasSize = UDim2.new()
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.Visible = key == "hb"
    p.Parent = main
end

scroll:Destroy()

for _, p in pairs(pages) do
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = p
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 8)
    lay.Parent = p
end

local function makeTab(text, order, accent)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1 / 3, -4, 1, 0)
    b.BackgroundColor3 = CARD
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = TXT_DIM
    b.Text = text
    b.LayoutOrder = order
    b.Parent = tabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local tabHB  = makeTab("HITBOX", 1, ACCENT)
local tabESP = makeTab("ESP", 2, ACCENT_ESP)
local tabINF = makeTab("INFO", 3, ACCENT_INF)

local function selectTab(which)
    for key, p in pairs(pages) do p.Visible = key == which end
    tabHB.BackgroundColor3 = which == "hb" and ACCENT or CARD
    tabHB.TextColor3 = which == "hb" and Color3.fromRGB(30, 20, 20) or TXT_DIM
    tabESP.BackgroundColor3 = which == "esp" and ACCENT_ESP or CARD
    tabESP.TextColor3 = which == "esp" and Color3.fromRGB(10, 26, 20) or TXT_DIM
    tabINF.BackgroundColor3 = which == "inf" and ACCENT_INF or CARD
    tabINF.TextColor3 = which == "inf" and Color3.fromRGB(12, 20, 32) or TXT_DIM
    local p = pages[which]
    if p then p.CanvasPosition = Vector2.new(0, 0) end
end

tabHB.InputBegan:Connect(function(i) if isPtr(i) then selectTab("hb") end end)
tabESP.InputBegan:Connect(function(i) if isPtr(i) then selectTab("esp") end end)
tabINF.InputBegan:Connect(function(i) if isPtr(i) then selectTab("inf") end end)

--============================ GRUPOS PLEGABLES ============================
local function group(page, titleText, order)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 0)
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = order
    wrap.Parent = page
    local wrapLay = Instance.new("UIListLayout")
    wrapLay.Padding = UDim.new(0, 6)
    wrapLay.Parent = wrap

    local head = Instance.new("TextButton")
    head.Size = UDim2.new(1, 0, 0, 32)
    head.BackgroundColor3 = Color3.fromRGB(38, 41, 48)
    head.AutoButtonColor = false
    head.Font = Enum.Font.GothamBold
    head.TextSize = 11
    head.TextColor3 = Color3.fromRGB(205, 210, 220)
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.Text = "▸  " .. string.upper(titleText)
    head.Parent = wrap
    Instance.new("UICorner", head).CornerRadius = UDim.new(0, 7)
    local headPad = Instance.new("UIPadding")
    headPad.PaddingLeft = UDim.new(0, 10)
    headPad.Parent = head

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Visible = false
    body.Parent = wrap
    local bodyLay = Instance.new("UIListLayout")
    bodyLay.Padding = UDim.new(0, 6)
    bodyLay.Parent = body

    head.InputBegan:Connect(function(i)
        if not isPtr(i) then return end
        local open = not body.Visible
        for _, other in ipairs(page:GetChildren()) do
            if other ~= wrap and other:IsA("Frame") then
                for _, ch in ipairs(other:GetChildren()) do
                    if ch:IsA("TextButton") and ch.Text:sub(1, 1) == "▾" then
                        ch.Text = "▸" .. ch.Text:sub(2)
                        local b = ch:FindFirstChild("Body")
                        if b then b.Visible = false end
                    end
                end
            end
        end
        body.Visible = open
        head.Text = (open and "▾" or "▸") .. head.Text:sub(2)
    end)

    return body, head
end

--============================ CONTENIDO HITBOX ============================
toggle(pageHB, "Hitbox expander", 1, false, function(v)
    HB.enabled = v
    if v then refreshHitboxes() else clearAllHitboxes() end
end)

local gHB, _ = group(pageHB, "Ajustes", 2)
slider(gHB, "Tamaño", 1, 1, 20, 6, 0, function(v) HB.size = v end)
slider(gHB, "Transparencia", 2, 0, 1, 0.6, 2, function(v) HB.transparency = v end)
cycle(gHB, "Forma", 3, { "Block", "Ball", "Cylinder" }, 1, function(v) HB.shape = v end)
slider(gHB, "Altura", 4, -3, 3, 0, 1, function(v) HB.offsetY = v end)
colorRow(gHB, "Color de caja", 5, 0, function(c) HB.hue = c:ToHSV() * 360 end)
toggle(gHB, "Visualizar caja", 6, true, function(v) HB.show = v end)

local gPre, _ = group(pageHB, "Presets", 3)
button(gPre, "Discreta (3)", 1, function()
    HB.size, HB.transparency, HB.show = 3, 0.9, false
    refreshHitboxes()
end)
button(gPre, "Normal (6)", 2, function()
    HB.size, HB.transparency, HB.show = 6, 0.6, true
    refreshHitboxes()
end)
button(gPre, "Gigante (14)", 3, function()
    HB.size, HB.transparency, HB.show = 14, 0.45, true
    refreshHitboxes()
end)

local gTeam, _ = group(pageHB, "Equipos", 4)
local teamBox = Instance.new("Frame")
teamBox.Size = UDim2.new(1, 0, 0, 0)
teamBox.AutomaticSize = Enum.AutomaticSize.Y
teamBox.BackgroundTransparency = 1
teamBox.LayoutOrder = 1
teamBox.Parent = gTeam
local teamLay = Instance.new("UIListLayout")
teamLay.Padding = UDim.new(0, 6)
teamLay.Parent = teamBox

local function rebuildTeams()
    for _, ch in ipairs(teamBox:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    initTeams()
    local list = Teams:GetTeams()
    if #list == 0 then
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 18)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.Gotham
        l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(255, 130, 130)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = "Sin equipos detectados"
        l.Parent = teamBox
        return
    end
    for _, t in ipairs(list) do
        toggle(teamBox, t.Name, 0, HB.teams[t.Name] ~= false, function(v)
            HB.teams[t.Name] = v
            refreshHitboxes()
        end)
    end
end

button(gTeam, "Refrescar equipos", 2, function() rebuildTeams() end)

local gUtil, _ = group(pageHB, "Utilidades", 5)
button(gUtil, "Volverse criminal (TP)", 1, function()
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(CRIM_POS + Vector3.new(0, 2, 0))
end)

--============================ CONTENIDO ESP ============================
toggle(pageESP, "Activar ESP", 1, false, function(v)
    ESP.enabled = v
    if not v then clearESP() end
end)

local gPreESP, _ = group(pageESP, "Presets", 2)
button(gPreESP, "Limpio (solo brillo)", 1, function()
    ESP.showName, ESP.showDist, ESP.showHealth = true, false, false
    ESP.style, ESP.fill, ESP.walls = "Completo", false, true
end)
button(gPreESP, "Equilibrado", 2, function()
    ESP.showName, ESP.showDist, ESP.showHealth = true, true, true
    ESP.style, ESP.fill, ESP.walls = "Esquinas", false, true
end)
button(gPreESP, "Completo", 3, function()
    ESP.showName, ESP.showDist, ESP.showHealth = true, true, true
    ESP.style, ESP.fill, ESP.walls = "Completo", true, true
end)

local gGlow, _ = group(pageESP, "Brillo", 3)
colorRow(gGlow, "Color", 1, 145, function(c) ESP.hue = c:ToHSV() * 360 end)
slider(gGlow, "Intensidad", 2, 0, 1, 0.35, 2, function(v) ESP.hlAlpha = v end)
toggle(gGlow, "Atravesar paredes", 3, true, function(v) ESP.walls = v end)

local gDatos, _ = group(pageESP, "Datos", 4)
toggle(gDatos, "Nombre", 1, true, function(v) ESP.showName = v end)
colorRow(gDatos, "Color de texto", 2, 0, function(c) ESP.nameHue = c:ToHSV() * 360 end)
toggle(gDatos, "Distancia", 3, true, function(v) ESP.showDist = v end)
toggle(gDatos, "Barra de vida", 4, true, function(v) ESP.showHealth = v end)
colorRow(gDatos, "Color de vida", 5, 120, function(c) ESP.hpColor = c end)
slider(gDatos, "Tamaño de texto", 6, 9, 20, 13, 0, function(v) ESP.textSize = v end)

local gCaja, _ = group(pageESP, "Caja", 5)
cycle(gCaja, "Estilo", 1, { "Completo", "Esquinas" }, 1, function(v) ESP.style = v end)
slider(gCaja, "Ancho", 2, 40, 160, 80, 0, function(v) ESP.boxW = v end)
toggle(gCaja, "Relleno", 3, false, function(v) ESP.fill = v end)
slider(gCaja, "Transp. relleno", 4, 0, 1, 0.85, 2, function(v) ESP.fillTransparency = v end)

local gRango, _ = group(pageESP, "Alcance", 6)
slider(gRango, "Distancia máxima", 1, 50, 2000, 600, 0, function(v) ESP.maxDist = v end)

--============================ CONTENIDO INFO ============================
infoCard(pageINF, 1, "script made by: xionyx_12", "En TikTok: xionyx_12 (on tiktok). Si lo ves publicado por otra cuenta, es copia.", ACCENT)
infoCard(pageINF, 2, "Cómo se usa", "HITBOX: activá el expander y elegí los equipos donde querés que aplique.\n\nESP: activalo y configurá cada elemento a gusto.\n\nEl botón flotante abre y cierra el menú; la X también lo cierra.", ACCENT_ESP)
infoCard(pageINF, 3, "Notas", "A los presos tranquilos no les entra daño aunque la caja los marque: es del juego, no del script.\n\nSi un jugador está sentado en un auto la hitbox se pausa para no romper el asiento, y vuelve al bajarse.\n\nLa caja visual es solo referencia; el daño lo da la hitbox real.", ACCENT_INF)
infoCard(pageINF, 4, "Créditos", "Hitbox expander y menú hechos por xionyx_12.", ACCENT)

initTeams()
rebuildTeams()
selectTab("hb")
