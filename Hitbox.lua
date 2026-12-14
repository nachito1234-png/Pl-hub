--[[
    PRISON LIFE - HITBOX EXPANDER + ESP
    script made by: xionyx_12 (en tiktok / on tiktok)
    UI propia (sin library) para evitar fallos de render en movil
]]

print("[XIONYX] arrancando")

local Players    = game:GetService("Players")
local Teams      = game:GetService("Teams")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TS         = game:GetService("TweenService")
local HttpService= game:GetService("HttpService")
local LP         = Players.LocalPlayer

local CRIM_POS = Vector3.new(-980.89, 94.13, 1893.62)

for _, p in ipairs(workspace:GetChildren()) do
    if p.Name:match("^HB_") then pcall(function() p:Destroy() end) end
end
pcall(function()
    local g = LP:FindFirstChild("PlayerGui")
    for _, n in ipairs({ "XionyxHub", "XionyxHB" }) do
        local o = g and g:FindFirstChild(n)
        if o then o:Destroy() end
    end
end)

local HB = {
    enabled = false, size = 4, transparency = 0.6, shape = "Block", offsetY = 0,
    color = Color3.fromRGB(255, 60, 60), show = false, onlyAlive = true,
    skipSit = true, autoNew = true, teams = {},
}

local ESP = {
    enabled = false, color = Color3.fromRGB(0, 220, 150), teamColor = false,
    textSize = 14, showName = true, showDist = true, showHealth = true,
    distUnit = "m", maxDist = 500, fill = false, fade = true,
    onlyEnemies = true,
}

local function isPtr(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch
end

local function teamNames()
    local t = {}
    for _, team in ipairs(Teams:GetChildren()) do
        if team.Name ~= "Neutral" and team.Name ~= "Neutral Team" then table.insert(t, team.Name) end
    end
    table.sort(t)
    return t
end

local function passes(plr)
    if #HB.teams == 0 then return true end
    return plr.Team ~= nil and HB.teams[plr.Team.Name] == true
end

local function sameTeam(plr)
    return LP.Team ~= nil and plr.Team == LP.Team
end

--=========================== GUI =============================
local Theme = {
    bg = Color3.fromRGB(17, 19, 23), panel = Color3.fromRGB(24, 27, 33),
    item = Color3.fromRGB(31, 35, 42), itemHover = Color3.fromRGB(39, 44, 53),
    stroke = Color3.fromRGB(48, 54, 65), accent = Color3.fromRGB(0, 255, 140),
    text = Color3.fromRGB(232, 236, 241), textDim = Color3.fromRGB(140, 148, 160),
}

local gui = Instance.new("ScreenGui")
gui.Name = "XionyxHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() gui.Parent = gethui() end)
if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local function New(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    o.Parent = parent
    return o
end

local function corner(o, r) New("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
local function stroke(o, c, t) local s = New("UIStroke", { Color = c or Theme.stroke, Thickness = t or 1 }, o) return s end

local root = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)

local panel = New("Frame", {
    Size = UDim2.fromOffset(310, 470),
    Position = UDim2.new(0.5, -155, 0.5, -235),
    BackgroundColor3 = Theme.panel, BorderSizePixel = 0, Visible = true,
}, root)
corner(panel, 10)
stroke(panel, Theme.stroke, 1)

local scale = New("UIScale", { Scale = 1 }, panel)
local function fit()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(360, 640)
    scale.Scale = math.clamp(math.min(vp.X / 360, vp.Y / 620), 0.7, 1.15)
end
fit()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end

--=========================== TOPBAR ==========================
local top = New("Frame", {
    Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1,
}, panel)

New("TextLabel", {
    Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = Theme.accent, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "PRISON LIFE HUB",
}, top)

New("TextLabel", {
    Size = UDim2.fromOffset(84, 42), Position = UDim2.new(1, -84, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
    TextColor3 = Theme.textDim, TextXAlignment = Enum.TextXAlignment.Right,
    Text = "xionyx_12 ",
}, top)

local closeBtn = New("TextButton", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0, 7),
    BackgroundColor3 = Theme.item, Text = "×", Font = Enum.Font.GothamBold,
    TextSize = 18, TextColor3 = Theme.text, AutoButtonColor = false,
}, panel)
corner(closeBtn, 6)

--=========================== TABS ============================
local tabBar = New("Frame", {
    Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 44),
    BackgroundTransparency = 1,
}, panel)
New("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, tabBar)

local holder = New("Frame", {
    Size = UDim2.new(1, -20, 1, -128), Position = UDim2.fromOffset(10, 82),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, panel)

local pages = {}
local tabs = {}

local function makePage(name, label, order)
    local btn = New("TextButton", {
        Size = UDim2.fromOffset(88, 30), BackgroundColor3 = Theme.item,
        Font = Enum.Font.GothamBold, TextSize = 11, Text = label,
        TextColor3 = Theme.textDim, AutoButtonColor = false,
        LayoutOrder = order,
    }, tabBar)
    corner(btn, 6)
    local page = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 900),
        Visible = false, ClipsDescendants = true,
    }, holder)
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    New("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 20) }, page)

    local t = { btn = btn, page = page, name = name }
    pages[name] = t

    local function syncCanvas()
        page.CanvasSize = UDim2.new(0, 0, 0, math.max(900, page.AbsoluteCanvasSize.Y))
    end
    task.spawn(function()
        while page.Parent do
            syncCanvas()
            task.wait(0.4)
        end
    end)

    btn.MouseButton1Click:Connect(function()
        closePopup()
        for _, o in pairs(pages) do
            o.page.Visible = false
            o.btn.BackgroundColor3 = Theme.item
            o.btn.TextColor3 = Theme.textDim
        end
        page.Visible = true
        btn.BackgroundColor3 = Theme.accent
        btn.TextColor3 = Theme.bg
        page.CanvasPosition = Vector2.new(0, 0)
    end)

    return page
end

--=========================== WIDGETS =========================
local order = 0
local function nextOrder() order = order + 1 return order end

local function label(parent, text, color, size)
    local l = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = size or 10,
        TextColor3 = color or Theme.textDim, TextXAlignment = Enum.TextXAlignment.Left,
        Text = text, LayoutOrder = nextOrder(),
    }, parent)
    return l
end

local function heading(parent, text)
    local l = label(parent, text, Theme.accent, 10)
    l.Font = Enum.Font.GothamBold
    return l
end

local function toggle(parent, text, def, cb)
    local state = def
    local row = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.item,
        Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
    }, parent)
    corner(row, 6)
    stroke(row, Theme.stroke, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, row)

    local track = New("Frame", {
        Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, -40, 0.5, -8),
        BackgroundColor3 = Theme.stroke,
    }, row)
    corner(track, 8)
    local knob = New("Frame", {
        Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Theme.textDim,
    }, track)
    corner(knob, 6)

    local function paint()
        TS:Create(track, TweenInfo.new(0.15), { BackgroundColor3 = state and Theme.accent or Theme.stroke }):Play()
        TS:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.fromOffset(16, 2) or UDim2.fromOffset(2, 2),
            BackgroundColor3 = state and Theme.bg or Theme.textDim,
        }):Play()
    end
    paint()

    row.MouseButton1Click:Connect(function()
        state = not state
        paint()
        cb(state)
    end)
    return function() return state end
end

local function slider(parent, text, min, max, def, dec, cb)
    local val = def
    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.item, LayoutOrder = nextOrder(),
    }, parent)
    corner(row, 6)
    stroke(row, Theme.stroke, 1)

    local txt = New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 4),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, row)

    local valLbl = New("TextLabel", {
        Size = UDim2.fromOffset(60, 18), Position = UDim2.new(1, -70, 0, 4),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = Theme.accent, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    }, row)

    local track = New("Frame", {
        Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 1, -14),
        BackgroundColor3 = Theme.stroke,
    }, row)
    corner(track, 3)
    local fill = New("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.accent,
    }, track)
    corner(fill, 3)

    local function fmt(v)
        if dec == 0 then return tostring(math.floor(v + 0.5)) end
        return string.format("%." .. dec .. "f", v)
    end

    local function paint()
        local a = (val - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        valLbl.Text = fmt(val)
    end

    local function set(v)
        val = math.clamp(v, min, max)
        paint()
        cb(val)
    end

    paint()
    valLbl.Text = fmt(def)

    local dragging = false
    local function fromX(x)
        local abs = track.AbsolutePosition.X
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        set(min + ((x - abs) / w) * (max - min))
    end

    track.InputBegan:Connect(function(i)
        if isPtr(i) then dragging = true; fromX(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch then
            fromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPtr(i) then dragging = false end
    end)
    return set
end

local function button(parent, text, cb, color)
    local b = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.item,
        Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = color or Theme.text, Text = text, AutoButtonColor = false,
        LayoutOrder = nextOrder(),
    }, parent)
    corner(b, 6)
    stroke(b, Theme.stroke, 1)
    b.MouseButton1Click:Connect(cb)
    return b
end

--=========================== POPUPS ==========================
local popup = nil
local popupConn = nil

local function closePopup()
    if popupConn then popupConn:Disconnect() popupConn = nil end
    if popup then pcall(function() popup:Destroy() end) popup = nil end
end

local function openPopup(anchor, height, build)
    closePopup()
    local p = New("Frame", {
        Size = UDim2.fromOffset(210, height), BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0, ZIndex = 40,
    }, gui)
    corner(p, 8)
    stroke(p, Theme.accent, 1)
    New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, p)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
    }, p)

    local abs = anchor.AbsolutePosition
    local size = anchor.AbsoluteSize
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(360, 640)
    local x = math.clamp(abs.X, 8, math.max(8, vp.X - 218))
    local y = abs.Y + size.Y + 4
    if y + height > vp.Y - 8 then y = math.max(8, abs.Y - height - 4) end
    p.Position = UDim2.fromOffset(x, y)

    popup = p
    build(p)

    task.delay(0.05, function()
        popupConn = UIS.InputBegan:Connect(function(i)
            if not isPtr(i) then return end
            if not panel.Visible then return end
            local pos = i.Position
            local ap, as = p.AbsolutePosition, p.AbsoluteSize
            if pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then return end
            local an, an2 = anchor.AbsolutePosition, anchor.AbsoluteSize
            if pos.X >= an.X and pos.X <= an.X + an2.X and pos.Y >= an.Y and pos.Y <= an.Y + an2.Y then return end
            closePopup()
        end)
    end)
end

local function colorRow(parent, text, getColor, setColor)
    local row = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.item,
        Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
    }, parent)
    corner(row, 6)
    stroke(row, Theme.stroke, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, row)

    local prev = New("Frame", {
        Size = UDim2.fromOffset(26, 18), Position = UDim2.new(1, -36, 0.5, -9),
        BackgroundColor3 = getColor(),
    }, row)
    corner(prev, 4)
    stroke(prev, Theme.stroke, 1)

    row.MouseButton1Click:Connect(function()
        local h, s, v = getColor():ToHSV()
        openPopup(row, 190, function(p)
            local function apply()
                local c = Color3.fromHSV(h, s, v)
                prev.BackgroundColor3 = c
                setColor(c)
            end
            slider(p, "Matiz", 0, 1, h, 2, function(x) h = x apply() end)
            slider(p, "Saturación", 0, 1, s, 2, function(x) s = x apply() end)
            slider(p, "Brillo", 0.15, 1, v, 2, function(x) v = x apply() end)
        end)
    end)
    return prev
end

local function dropdown(parent, text, optionsFn, onPick)
    local row = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.item,
        Text = "", AutoButtonColor = false, LayoutOrder = nextOrder(),
    }, parent)
    corner(row, 6)
    stroke(row, Theme.stroke, 1)
    New("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, row)
    New("TextLabel", {
        Size = UDim2.fromOffset(20, 32), Position = UDim2.new(1, -24, 0, 0),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Theme.accent, Text = "v",
    }, row)

    row.MouseButton1Click:Connect(function()
        local opts = optionsFn()
        openPopup(row, math.min(30 + #opts * 28, 220), function(p)
            if #opts == 0 then
                New("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.textDim,
                    Text = "sin opciones",
                }, p)
                return
            end
            for _, name in ipairs(opts) do
                local b = New("TextButton", {
                    Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.item,
                    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.text,
                    Text = name, AutoButtonColor = false,
                }, p)
                corner(b, 5)
                b.MouseButton1Click:Connect(function()
                    onPick(name)
                    closePopup()
                end)
            end
        end)
    end)
end

--=========================== HITBOX ==========================
local parts = {}

local function destroyPart(plr)
    local p = parts[plr]
    if p then pcall(function() p:Destroy() end) parts[plr] = nil end
end

local function clearHB()
    for plr in pairs(parts) do destroyPart(plr) end
    for _, p in ipairs(workspace:GetChildren()) do
        if p.Name:match("^HB_") then pcall(function() p:Destroy() end) end
    end
end

local function applyHB(plr)
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then destroyPart(plr) return end

    if hum.Health <= 0 and HB.onlyAlive then destroyPart(plr) return end
    if HB.skipSit and hum.Sit then destroyPart(plr) return end
    if not passes(plr) then destroyPart(plr) return end

    local part = parts[plr]
    if not part or not part.Parent then
        part = Instance.new("Part")
        part.Name = "HB_" .. plr.Name
        part.Anchored = false
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = true
        part.Massless = true
        part.Material = Enum.Material.SmoothPlastic
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Parent = workspace

        local weld = Instance.new("Weld")
        weld.Part0 = hrp
        weld.Part1 = part
        weld.C0 = CFrame.new(0, HB.offsetY, 0)
        weld.Parent = part

        parts[plr] = part
    end

    local s = HB.size
    part.Size = Vector3.new(s, s, s)
    part.Color = HB.color
    part.Transparency = HB.show and HB.transparency or 1
    part.Shape = Enum.PartType[HB.shape] or Enum.PartType.Block

    local w = part:FindFirstChildOfClass("Weld")
    if w then w.C0 = CFrame.new(0, HB.offsetY, 0) end
end

task.spawn(function()
    while true do
        if HB.enabled then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP then pcall(applyHB, plr) end
            end
        end
        task.wait(0.2)
    end
end)

--============================ ESP ============================
local espObjs = {}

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

local function buildESP(plr, char, hrp, hum)
    local hl = Instance.new("Highlight")
    hl.FillColor = ESP.color
    hl.OutlineColor = ESP.color
    hl.FillTransparency = ESP.fill and 0.75 or 1
    hl.OutlineTransparency = 0.1
    hl.Adornee = char
    hl.Parent = char

    local bg = Instance.new("BillboardGui")
    bg.Name = "XionyxESP"
    bg.AlwaysOnTop = true
    bg.Size = UDim2.fromOffset(180, 44)
    bg.StudsOffset = Vector3.new(0, 2.6, 0)
    bg.MaxDistance = ESP.maxDist
    bg.Adornee = hrp
    bg.Parent = char

    local nameL = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = ESP.textSize,
        TextColor3 = ESP.color, TextStrokeTransparency = 0.5, Text = plr.Name,
    }, bg)

    local distL = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 16),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextStrokeTransparency = 0.5, Text = "",
    }, bg)

    local barBg = New("Frame", {
        Size = UDim2.new(1, -20, 0, 4), Position = UDim2.fromOffset(10, 30),
        BackgroundColor3 = Theme.bg, BorderSizePixel = 0,
    }, bg)
    local bar = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(70, 230, 110),
    }, barBg)

    espObjs[plr] = { hl = hl, bg = bg, bar = bar, nameL = nameL, distL = distL }
end

local function refreshESP()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then
            removeESP(plr)
        else
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local dist = hrp and (hrp.Position - camPos).Magnitude or 9999

            local valid = char and hrp and hum and hum.Health > 0
                and dist <= ESP.maxDist
                and (not ESP.onlyEnemies or not sameTeam(plr))

            if valid then
                local o = espObjs[plr]
                if not o or o.bg.Adornee ~= hrp then
                    removeESP(plr)
                    buildESP(plr, char, hrp, hum)
                    o = espObjs[plr]
                end

                local col = ESP.teamColor and (plr.Team and plr.Team.TeamColor.Color or ESP.color) or ESP.color
                o.hl.FillColor = col
                o.hl.OutlineColor = col
                o.hl.FillTransparency = ESP.fill and 0.75 or 1
                o.nameL.TextColor3 = col
                o.nameL.TextSize = ESP.textSize
                o.nameL.Text = ESP.showName and plr.Name or ""
                o.distL.Text = ESP.showDist and (string.format("%d%s", math.floor(dist), ESP.distUnit)) or ""
                o.bg.MaxDistance = ESP.maxDist

                local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                o.bar.Size = UDim2.new(hp, 0, 1, 0)
                o.bar.BackgroundColor3 = Color3.fromRGB(70, 230, 110):Lerp(Color3.fromRGB(230, 60, 60), 1 - hp)

                if ESP.showHealth then
                    o.barBg.Visible = true
                    o.distL.Position = UDim2.fromOffset(0, 16)
                else
                    o.barBg.Visible = false
                end

                if ESP.fade then
                    local a = math.clamp(dist / ESP.maxDist, 0, 1)
                    o.nameL.TextTransparency = a * 0.6
                    o.distL.TextTransparency = a * 0.6
                    o.hl.OutlineTransparency = 0.1 + a * 0.6
                else
                    o.nameL.TextTransparency = 0
                    o.distL.TextTransparency = 0
                    o.hl.OutlineTransparency = 0.1
                end
            else
                removeESP(plr)
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if ESP.enabled then pcall(refreshESP) end
end)

--============================ HUD ============================
local hud = New("Frame", {
    Size = UDim2.fromOffset(118, 26), Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.panel, BorderSizePixel = 0, Visible = false,
}, gui)
corner(hud, 6)
stroke(hud, Theme.accent, 1)
local hudTxt = New("TextLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Theme.accent, Text = "",
}, hud)

task.spawn(function()
    while gui.Parent do
        hud.Visible = HB.enabled or ESP.enabled
        hudTxt.Text = string.format("HB %s  ESP %s", HB.enabled and "ON" or "OFF", ESP.enabled and "ON" or "OFF")
        task.wait(0.3)
    end
end)

--=========================== PAGES ===========================
local pageHB = makePage("hb", "HITBOX", 1)
local pageESP = makePage("esp", "ESP", 2)
local pageMisc = makePage("misc", "EXTRA", 3)
local pageInfo = makePage("info", "INFO", 4)

-- HITBOX
heading(pageHB, "HITBOX EXPANDER")
toggle(pageHB, "Activar hitbox", false, function(v)
    HB.enabled = v
    if not v then clearHB() end
end)
slider(pageHB, "Tamaño", 1, 20, 4, 0, function(v) HB.size = v end)
slider(pageHB, "Transparencia", 0, 1, 0.6, 2, function(v) HB.transparency = v end)
slider(pageHB, "Offset vertical", -4, 4, 0, 1, function(v) HB.offsetY = v end)
toggle(pageHB, "Mostrar caja", false, function(v) HB.show = v end)
toggle(pageHB, "Solo vivos", true, function(v) HB.onlyAlive = v end)
toggle(pageHB, "Pausar sentado", true, function(v) HB.skipSit = v end)
colorRow(pageHB, "Color", function() return HB.color end, function(c) HB.color = c end)

heading(pageHB, "EQUIPOS")
label(pageHB, "Sin marcar = todos")
toggle(pageHB, "Solo equipo contrario (ESP)", true, function(v) ESP.onlyEnemies = v end)

local teamToggles = {}
local function buildTeams()
    for name in pairs(teamToggles) do
        if teamToggles[name] and teamToggles[name].Parent then teamToggles[name]:Destroy() end
    end
    teamToggles = {}
    for _, name in ipairs(teamNames()) do
        local b = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = HB.teams[name] and Theme.accent or Theme.item,
            Font = Enum.Font.Gotham, TextSize = 10,
            TextColor3 = HB.teams[name] and Theme.bg or Theme.text,
            Text = name, AutoButtonColor = false, LayoutOrder = nextOrder(),
        }, pageHB)
        corner(b, 6)
        b.MouseButton1Click:Connect(function()
            HB.teams[name] = not HB.teams[name] or nil
            b.BackgroundColor3 = HB.teams[name] and Theme.accent or Theme.item
            b.TextColor3 = HB.teams[name] and Theme.bg or Theme.text
        end)
        teamToggles[name] = b
    end
end
buildTeams()

-- ESP
heading(pageESP, "ESP")
toggle(pageESP, "Activar ESP", false, function(v)
    ESP.enabled = v
    if not v then clearESP() end
end)
colorRow(pageESP, "Color", function() return ESP.color end, function(c) ESP.color = c end)
toggle(pageESP, "Color por equipo", false, function(v) ESP.teamColor = v end)
toggle(pageESP, "Nombre", true, function(v) ESP.showName = v end)
toggle(pageESP, "Distancia", true, function(v) ESP.showDist = v end)
toggle(pageESP, "Barra de vida", true, function(v) ESP.showHealth = v end)
toggle(pageESP, "Relleno", false, function(v) ESP.fill = v end)
toggle(pageESP, "Desvanecer con distancia", true, function(v) ESP.fade = v end)
slider(pageESP, "Tamaño de texto", 8, 22, 14, 0, function(v) ESP.textSize = v end)
slider(pageESP, "Distancia máxima", 50, 2000, 500, 0, function(v) ESP.maxDist = v end)

-- EXTRA
heading(pageMisc, "TELEPORT")
button(pageMisc, "Ir al punto criminal", function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = CFrame.new(CRIM_POS + Vector3.new(0, 3, 0)) end
end)

dropdown(pageMisc, "TP a jugador", function()
    local t = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then table.insert(t, plr.Name) end
    end
    return t
end, function(name)
    local plr = Players:FindFirstChild(name)
    local hrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    local my = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp and my then my.CFrame = hrp.CFrame * CFrame.new(0, 0, 4) end
end)

heading(pageMisc, "PRESETS")
local function path() return "xionyx_pl_preset.json" end
button(pageMisc, "Guardar preset", function()
    pcall(function()
        if not isfolder("Xionyx") then makefolder("Xionyx") end
        local data = {
            HB = { size = HB.size, transparency = HB.transparency, shape = HB.shape, offsetY = HB.offsetY,
                   show = HB.show, onlyAlive = HB.onlyAlive, skipSit = HB.skipSit,
                   color = { HB.color.R, HB.color.G, HB.color.B }, teams = HB.teams },
            ESP = { color = { ESP.color.R, ESP.color.G, ESP.color.B }, textSize = ESP.textSize,
                    showName = ESP.showName, showDist = ESP.showDist, showHealth = ESP.showHealth,
                    maxDist = ESP.maxDist, fill = ESP.fill, fade = ESP.fade, teamColor = ESP.teamColor },
        }
        writefile("Xionyx/" .. path(), HttpService:JSONEncode(data))
    end)
end)
button(pageMisc, "Cargar preset", function()
    pcall(function()
        local raw = readfile("Xionyx/" .. path())
        local d = HttpService:JSONDecode(raw)
        if d.HB then
            HB.size = d.HB.size or HB.size
            HB.transparency = d.HB.transparency or HB.transparency
            HB.show = d.HB.show
            HB.onlyAlive = d.HB.onlyAlive
            HB.skipSit = d.HB.skipSit
            if d.HB.color then HB.color = Color3.new(d.HB.color[1], d.HB.color[2], d.HB.color[3]) end
            HB.teams = d.HB.teams or {}
        end
        if d.ESP then
            if d.ESP.color then ESP.color = Color3.new(d.ESP.color[1], d.ESP.color[2], d.ESP.color[3]) end
            ESP.textSize = d.ESP.textSize or ESP.textSize
            ESP.showName = d.ESP.showName
            ESP.showDist = d.ESP.showDist
            ESP.showHealth = d.ESP.showHealth
            ESP.maxDist = d.ESP.maxDist or ESP.maxDist
            ESP.fill = d.ESP.fill
            ESP.fade = d.ESP.fade
        end
    end)
end)

heading(pageMisc, "LIMPIAR")
button(pageMisc, "Borrar hitboxes", clearHB)
button(pageMisc, "Borrar ESP", clearESP)

-- INFO
heading(pageInfo, "INFO")
label(pageInfo, "Hitbox client-side: la caja es solo referencia visual, el daño lo da el hitbox real del juego.")
label(pageInfo, "El filtro de equipos arranca vacío (todos). Tocá los equipos que quieras incluir.")
label(pageInfo, "El equipo Neutral está oculto porque no sirve para nada.")
label(pageInfo, "Si estás sentado en un auto la hitbox se pausa para no romper el asiento.")
label(pageInfo, "")
label(pageInfo, "Hecho por xionyx_12 en TikTok. Si lo ves publicado por otra cuenta, es copia.", Theme.accent)

--=========================== ABRIR / CERRAR ==================
local fab = New("TextButton", {
    Size = UDim2.fromOffset(50, 50), Position = UDim2.new(1, -66, 0.5, -25),
    BackgroundColor3 = Theme.panel, Text = "V", Font = Enum.Font.GothamBold,
    TextSize = 20, TextColor3 = Theme.accent, AutoButtonColor = false, Visible = false,
}, gui)
corner(fab, 25)
stroke(fab, Theme.accent, 1)

local function setVisible(v)
    if v then
        closePopup()
        panel.Visible = true
        panel.Size = UDim2.fromOffset(280, 430)
        TS:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(310, 470),
        }):Play()
    else
        closePopup()
        panel.Visible = false
    end
    fab.Visible = not v
end

closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)

do
    local fdrag, fmoved, fstart, fpos
    fab.InputBegan:Connect(function(i)
        if isPtr(i) then fdrag, fmoved, fstart, fpos = true, 0, i.Position, fab.Position end
    end)
    UIS.InputChanged:Connect(function(i)
        if not fdrag then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - fstart
            if d.Magnitude > 6 then fmoved = 1 end
            fab.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if not isPtr(i) then return end
        if fdrag and fmoved == 0 then setVisible(true) end
        fdrag = nil
    end)
end

do
    local dragging, dstart, ppos
    top.InputBegan:Connect(function(i)
        if isPtr(i) then dragging, dstart, ppos = true, i.Position, panel.Position end
    end)
    UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dstart
            panel.Position = UDim2.new(ppos.X.Scale, ppos.X.Offset + d.X, ppos.Y.Scale, ppos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPtr(i) then dragging = false end
    end)
end

--=========================== ARRANQUE ========================
LP.CharacterAdded:Connect(function()
    if HB.enabled then task.wait(1) end
end)

pages.hb.btn:Select = nil
pages.hb.btn.MouseButton1Click:Connect(function() end)
pages.hb.btn.BackgroundColor3 = Theme.accent
pages.hb.btn.TextColor3 = Theme.bg
pages.hb.page.Visible = true

setVisible(true)
print("[XIONYX] listo")
