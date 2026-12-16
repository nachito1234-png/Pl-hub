--[[
    PRISON LIFE - HITBOX EXPANDER + ESP
    UI propia, sin librerias ni animaciones
    script made by: xionyx_12 (en tiktok / on tiktok)
]]

print("[HB] cargando")

local Players    = game:GetService("Players")
local Teams      = game:GetService("Teams")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Lighting   = game:GetService("Lighting")
local TS         = game:GetService("TeleportService")
local Http       = game:GetService("HttpService")
local Stats      = game:GetService("Stats")
local LP         = Players.LocalPlayer

for _, p in ipairs(workspace:GetChildren()) do
    if p.Name:match("^HB_") then pcall(function() p:Destroy() end) end
end
pcall(function()
    local pg = LP:FindFirstChild("PlayerGui")
    local old = pg and pg:FindFirstChild("XionyxHub")
    if old then old:Destroy() end
end)

local CRIM_POS = Vector3.new(-980.89, 94.13, 1893.62)

local HB = {
    enabled = false, size = 4, transparency = 0.6, shape = "Block", offsetY = 0,
    color = Color3.fromRGB(255, 60, 60), show = false, onlyAlive = true,
    skipSit = true, teams = {},
}

local ESP = {
    enabled = false, color = Color3.fromRGB(0, 220, 150), teamColor = false,
    textSize = 14, showName = true, nameColor = Color3.fromRGB(255, 255, 255),
    nameBg = false, showTeam = false, teamColorText = false,
    showDist = true, distColor = Color3.fromRGB(255, 255, 255), distUnit = "m",
    showHealth = true, hpColor = Color3.fromRGB(60, 255, 90), healthWidth = 3,
    showHealthText = false, showHpPct = false,
    showDot = false, dotColor = Color3.fromRGB(0, 220, 150), dotSize = 7,
    showArrow = false, arrowColor = Color3.fromRGB(0, 220, 150), arrowSize = 16,
    showBox = false, boxStyle = "Completo", boxThickness = 1, boxFill = false,
    boxFillTransparency = 0.85, boxW = 80, boxH = 62, cornerLen = 12,
    highlight = true, hlFill = 0.35, hlOutline = true,
    showTracer = false, tracerColor = Color3.fromRGB(0, 220, 150), tracerThick = 1,
    maxDist = 500, fade = false, limit = 0, onlyEnemies = true, watermark = true,
}

local AIM = {
    enabled = false, fov = 220, smooth = 0.25, part = "Head",
    requireKey = true, key = Enum.KeyCode.E, onlyEnemies = true,
}

local MOVE = {
    speedOn = false, speed = 40, jumpOn = false, jump = 80,
    infJump = false, fly = false, flySpeed = 60, noclip = false, freeze = false,
}

local VIS = { fullbright = false, noFog = false, fov = 70, camDist = 128, clock = 14 }

local function isPtr(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end
local function inRect(m, pos, size)
    return m.X >= pos.X and m.X <= pos.X + size.X and m.Y >= pos.Y and m.Y <= pos.Y + size.Y
end

local function teamNames()
    local seen, list = {}, {}
    local function add(n)
        if not n or seen[n] or n:lower() == "neutral" then return end
        seen[n] = true
        list[#list + 1] = n
    end
    for _, t in ipairs(Teams:GetChildren()) do
        if t:IsA("Team") then add(t.Name) end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Team then add(plr.Team.Name) end
    end
    table.sort(list)
    return list
end

local function teamAllowed(plr)
    if plr == LP then return false end
    local name = plr.Team and plr.Team.Name
    if not name then return true end
    local v = HB.teams[name]
    if v == nil then return true end
    return v
end

local function sameTeam(plr)
    return LP.Team ~= nil and plr.Team == LP.Team
end

local function bodyOf(char)
    return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
end

--=========================== BASE UI =========================
local Theme = {
    panel = Color3.fromRGB(20, 23, 28), item = Color3.fromRGB(28, 32, 39),
    stroke = Color3.fromRGB(46, 52, 62), accent = Color3.fromRGB(0, 235, 130),
    text = Color3.fromRGB(230, 235, 240), dim = Color3.fromRGB(138, 146, 158),
}

local gui = Instance.new("ScreenGui")
gui.Name = "XionyxHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
local guiOk = pcall(function() gui.Parent = gethui() end)
if not guiOk or not gui.Parent then
    gui.Parent = LP:WaitForChild("PlayerGui")
end

local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            o[k] = v
        end
    end
    if typeof(children) == "Instance" then
        children.Parent = o
    elseif type(children) == "table" then
        for _, c in ipairs(children) do
            if c then
                c.Parent = o
            end
        end
    end
    if props and props.Parent then
        o.Parent = props.Parent
    end
    return o
end

local function Corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = o
    return c
end

local function Stroke(o, color, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.stroke
    s.Thickness = 1
    s.Transparency = trans or 0
    s.Parent = o
    return s
end

local root = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)

local panel = New("Frame", {
    Size = UDim2.fromOffset(320, 480),
    Position = UDim2.new(0.5, -160, 0.5, -240),
    BackgroundColor3 = Theme.panel, BorderSizePixel = 0,
}, root)
Corner(panel, 10)
Stroke(panel)

local uiScale = New("UIScale", {}, panel)
local function fit()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    uiScale.Scale = math.clamp(math.min(vp.X / 360, vp.Y / 620), 0.7, 1.15)
end
fit()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end

local top = New("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, panel)
New("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
    TextColor3 = Theme.accent, TextXAlignment = Enum.TextXAlignment.Left, Text = "PRISON LIFE HUB",
}, top)
New("TextLabel", {
    Size = UDim2.fromOffset(76, 40), Position = UDim2.new(1, -78, 0, 0),
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 9,
    TextColor3 = Theme.dim, TextXAlignment = Enum.TextXAlignment.Right, Text = "xionyx_12 ",
}, top)

local closeBtn = New("TextButton", {
    Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -32, 0, 7),
    BackgroundColor3 = Theme.item, Text = "x", Font = Enum.Font.GothamBold,
    TextSize = 15, TextColor3 = Theme.text, AutoButtonColor = false,
}, panel)
Corner(closeBtn, 5)

local tabBar = New("Frame", {
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 42),
    BackgroundTransparency = 1,
}, panel)
New("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, tabBar)

local holder = New("Frame", {
    Size = UDim2.new(1, -20, 1, -114), Position = UDim2.fromOffset(10, 74),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, panel)

local pages = {}
local closePopupFn = nil

local function closePopup()
    if closePopupFn then
        pcall(closePopupFn)
        closePopupFn = nil
    end
end

local function makePage(text, tabOrder)
    local btn = New("TextButton", {
        Size = UDim2.fromOffset(34, 26), BackgroundColor3 = Theme.item,
        Font = Enum.Font.GothamBold, TextSize = 8, Text = text,
        TextColor3 = Theme.dim, AutoButtonColor = false, LayoutOrder = tabOrder,
    }, tabBar)
    Corner(btn, 5)

    local page = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Visible = false, ClipsDescendants = true,
    }, holder)
    local content = New("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, page)
    local column = New("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, content)
    New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, column)

    local t = { btn = btn, page = page, content = content, col = column }

    function t.Clamp()
        local maxOff = math.min(0, page.AbsoluteSize.Y - content.Size.Y.Offset)
        local y = content.Position.Y.Offset
        if y > 0 then y = 0 end
        if y < maxOff then y = maxOff end
        content.Position = UDim2.fromOffset(0, y)
    end

    local dragging = false
    local startY = 0
    local startPos = 0
    page.InputBegan:Connect(function(i)
        if isPtr(i) then
            dragging = true
            startY = i.Position.Y
            startPos = content.Position.Y.Offset
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            content.Position = UDim2.fromOffset(0, startPos + (i.Position.Y - startY))
            t.Clamp()
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPtr(i) then
            dragging = false
        end
    end)

    btn.MouseButton1Click:Connect(function()
        closePopup()
        for _, o in pairs(pages) do
            o.page.Visible = false
            o.btn.BackgroundColor3 = Theme.item
            o.btn.TextColor3 = Theme.dim
        end
        page.Visible = true
        btn.BackgroundColor3 = Theme.accent
        btn.TextColor3 = Theme.panel
        content.Position = UDim2.fromOffset(0, 0)
        t.Clamp()
    end)

    pages[text] = t
    return t
end

local counter = 0
local function nextOrder()
    counter = counter + 1
    return counter
end

local function row(parent, h)
    return New("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(),
    }, parent)
end

local function label(parent, text, color, size)
    return New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = size or 9,
        TextColor3 = color or Theme.dim, TextXAlignment = Enum.TextXAlignment.Left,
        Text = text, LayoutOrder = nextOrder(),
    }, parent)
end

local function heading(parent, text)
    local l = label(parent, text, Theme.accent, 10)
    l.Font = Enum.Font.GothamBold
    return l
end

local function toggle(parent, text, def, cb)
    local state = def
    local r = row(parent, 30)
    r.BackgroundColor3 = Theme.item
    Corner(r, 5)
    Stroke(r)

    local lbl = New("TextLabel", {
        Size = UDim2.new(1, -52, 1, 0), Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, r)

    local sw = New("TextButton", {
        Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, -38, 0.5, -8),
        BackgroundColor3 = Theme.stroke, Text = "", AutoButtonColor = false,
    }, r)
    Corner(sw, 8)

    local knob = New("Frame", {
        Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Theme.dim,
    }, sw)
    Corner(knob, 6)

    local obj = {}

    function obj.Set(_, v)
        state = v
        sw.BackgroundColor3 = v and Theme.accent or Theme.stroke
        knob.Position = UDim2.fromOffset(v and 16 or 2, 2)
        knob.BackgroundColor3 = v and Theme.panel or Theme.dim
        lbl.TextColor3 = v and Theme.text or Theme.dim
        if cb then
            pcall(cb, v)
        end
    end

    function obj.Get()
        return state
    end

    sw.MouseButton1Click:Connect(function()
        obj:Set(not state)
    end)

    obj:Set(def)
    return obj
end

local function slider(parent, text, min, max, def, dec, cb)
    local val = def
    local r = row(parent, 38)
    r.BackgroundColor3 = Theme.item
    Corner(r, 5)
    Stroke(r)

    New("TextLabel", {
        Size = UDim2.new(1, -80, 0, 15), Position = UDim2.fromOffset(9, 3),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 9,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, r)

    local vt = New("TextLabel", {
        Size = UDim2.fromOffset(60, 15), Position = UDim2.new(1, -70, 0, 3),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9,
        TextColor3 = Theme.accent, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    }, r)

    local track = New("Frame", {
        Size = UDim2.new(1, -18, 0, 5), Position = UDim2.new(0, 9, 1, -13),
        BackgroundColor3 = Theme.stroke,
    }, r)
    Corner(track, 3)

    local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.accent }, track)
    Corner(fill, 3)

    local function fmt(v)
        if dec == 0 then
            return tostring(math.floor(v + 0.5))
        end
        return string.format("%." .. dec .. "f", v)
    end

    local function paint()
        fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        vt.Text = fmt(val)
    end

    local obj = {}

    function obj.Set(_, v)
        val = math.clamp(v, min, max)
        paint()
        if cb then
            pcall(cb, val)
        end
    end

    function obj.Get()
        return val
    end

    local sliding = false
    local function fromX(x)
        local w = track.AbsoluteSize.X
        if w > 0 then
            obj:Set(min + ((x - track.AbsolutePosition.X) / w) * (max - min))
        end
    end

    track.InputBegan:Connect(function(i)
        if isPtr(i) then
            sliding = true
            fromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if sliding and isMove(i) then
            fromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPtr(i) then
            sliding = false
        end
    end)

    paint()
    if cb then
        pcall(cb, val)
    end
    return obj
end

local function button(parent, text, cb, color)
    local b = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.item,
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = color or Theme.text, Text = text, AutoButtonColor = false,
        LayoutOrder = nextOrder(),
    }, parent)
    Corner(b, 5)
    Stroke(b)
    b.MouseButton1Click:Connect(function()
        if cb then
            pcall(cb)
        end
    end)
    return b
end

local function dropdown(parent, text, optionsFn, onPick)
    local r = row(parent, 28)
    r.BackgroundColor3 = Theme.item
    Corner(r, 5)
    Stroke(r)
    New("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, r)
    New("TextLabel", {
        Size = UDim2.fromOffset(18, 28), Position = UDim2.new(1, -20, 0, 0),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = Theme.accent, Text = "v",
    }, r)

    local pop = New("Frame", {
        Visible = false, Size = UDim2.fromOffset(150, 40), BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0, ZIndex = 40,
    }, gui)
    Corner(pop, 6)
    Stroke(pop, Theme.accent)

    local function close()
        pop.Visible = false
    end
    closePopupFn = close

    r.MouseButton1Click:Connect(function()
        local opts = optionsFn() or {}
        if #opts == 0 then
            opts = { "-" }
        end
        for _, c in ipairs(pop:GetChildren()) do
            if c:IsA("TextButton") then
                c:Destroy()
            end
        end
        local h = math.min(#opts * 24 + 8, 220)
        pop.Size = UDim2.fromOffset(150, h)
        local ap = r.AbsolutePosition
        local vp = workspace.CurrentCamera.ViewportSize
        pop.Position = UDim2.fromOffset(
            math.clamp(ap.X, 8, math.max(8, vp.X - 158)),
            math.clamp(ap.Y + 30, 8, math.max(8, vp.Y - h - 8))
        )
        for i, name in ipairs(opts) do
            local b = New("TextButton", {
                Size = UDim2.new(1, -10, 0, 22), Position = UDim2.fromOffset(5, 4 + (i - 1) * 24),
                BackgroundColor3 = Theme.item, Font = Enum.Font.Gotham, TextSize = 9,
                TextColor3 = Theme.text, Text = name, AutoButtonColor = false, ZIndex = 41,
            }, pop)
            Corner(b, 4)
            b.MouseButton1Click:Connect(function()
                pcall(onPick, name)
                close()
            end)
        end
        pop.Visible = true
    end)

    UIS.InputBegan:Connect(function(i)
        if not isPtr(i) or not pop.Visible then
            return
        end
        if inRect(i.Position, pop.AbsolutePosition, pop.AbsoluteSize) then
            return
        end
        if inRect(i.Position, r.AbsolutePosition, r.AbsoluteSize) then
            return
        end
        close()
    end)
end

local function colorRow(parent, text, getColor, setColor)
    local r = row(parent, 30)
    r.BackgroundColor3 = Theme.item
    Corner(r, 5)
    Stroke(r)

    New("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, r)

    local prev = New("Frame", {
        Size = UDim2.fromOffset(24, 16), Position = UDim2.new(1, -32, 0.5, -8),
        BackgroundColor3 = getColor(),
    }, r)
    Corner(prev, 4)
    Stroke(prev)

    local pop = New("Frame", {
        Visible = false, Size = UDim2.fromOffset(190, 130), BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0, ZIndex = 40,
    }, gui)
    Corner(pop, 6)
    Stroke(pop, Theme.accent)

    local h, s, v = getColor():ToHSV()

    local function apply()
        local c = Color3.fromHSV(h, s, v)
        prev.BackgroundColor3 = c
        pcall(setColor, c)
    end

    local pad = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    }, pop)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
    }, pad)
    New("UIListLayout", { Padding = UDim.new(0, 4) }, pad)

    local function inner(txt, min, max, def, setter)
        local rr = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.item }, pad)
        Corner(rr, 4)
        New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(6, 2),
            BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 8,
            TextColor3 = Theme.dim, TextXAlignment = Enum.TextXAlignment.Left, Text = txt,
        }, rr)
        local tr = New("Frame", {
            Size = UDim2.new(1, -12, 0, 5), Position = UDim2.new(0, 6, 1, -10),
            BackgroundColor3 = Theme.stroke,
        }, rr)
        Corner(tr, 3)
        local fl = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.accent }, tr)
        Corner(fl, 3)

        local val = def
        local function paint()
            fl.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        end
        paint()

        local sliding = false
        local function fromX(x)
            local w = tr.AbsoluteSize.X
            if w > 0 then
                val = math.clamp(min + ((x - tr.AbsolutePosition.X) / w) * (max - min), min, max)
                paint()
                setter(val)
            end
        end

        tr.InputBegan:Connect(function(i)
            if isPtr(i) then
                sliding = true
                fromX(i.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if sliding and isMove(i) then
                fromX(i.Position.X)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if isPtr(i) then
                sliding = false
            end
        end)
    end

    inner("Matiz", 0, 1, h, function(x) h = x; apply() end)
    inner("Saturacion", 0, 1, s, function(x) s = x; apply() end)
    inner("Brillo", 0.1, 1, v, function(x) v = x; apply() end)

    local function close()
        pop.Visible = false
    end

    r.MouseButton1Click:Connect(function()
        local ap = prev.AbsolutePosition
        local vp = workspace.CurrentCamera.ViewportSize
        pop.Position = UDim2.fromOffset(
            math.clamp(ap.X - 150, 8, math.max(8, vp.X - 198)),
            math.clamp(ap.Y - 40, 8, math.max(8, vp.Y - 138))
        )
        pop.Visible = true
        closePopupFn = close
    end)

    UIS.InputBegan:Connect(function(i)
        if not isPtr(i) or not pop.Visible then
            return
        end
        if inRect(i.Position, pop.AbsolutePosition, pop.AbsoluteSize) then
            return
        end
        if inRect(i.Position, r.AbsolutePosition, r.AbsoluteSize) then
            return
        end
        close()
    end)
end

local function keybind(parent, text, def, cb)
    local key = def
    local r = row(parent, 28)
    r.BackgroundColor3 = Theme.item
    Corner(r, 5)
    Stroke(r)

    New("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    }, r)

    local b = New("TextButton", {
        Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -76, 0.5, -10),
        BackgroundColor3 = Theme.stroke, Font = Enum.Font.Gotham, TextSize = 9,
        TextColor3 = Theme.text, Text = key and key.Name or "None", AutoButtonColor = false,
    }, r)
    Corner(b, 4)

    local listening = false

    b.MouseButton1Click:Connect(function()
        listening = true
        b.Text = "..."
    end)

    UIS.InputBegan:Connect(function(i, gp)
        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
            listening = false
            if i.KeyCode == Enum.KeyCode.Escape then
                key = nil
            else
                key = i.KeyCode
            end
            b.Text = key and key.Name or "None"
        elseif not gp and key and i.KeyCode == key and cb then
            pcall(cb)
        end
    end)
end

local function multiline(parent, h)
    local r = row(parent, h)
    local l = New("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true, Text = "",
    }, r)
    return l
end

--=========================== HUD =============================
local hud = New("Frame", {
    Size = UDim2.fromOffset(128, 24), Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.panel, BorderSizePixel = 0,
}, gui)
Corner(hud, 5)
Stroke(hud, Theme.accent)
local hudTxt = New("TextLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Theme.accent, Text = "",
}, hud)

--=========================== BOTON FLOTANTE ==================
local fab = New("TextButton", {
    Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -60, 0.5, -24),
    BackgroundColor3 = Theme.panel, Text = "V", Font = Enum.Font.GothamBold,
    TextSize = 18, TextColor3 = Theme.accent, AutoButtonColor = false, Visible = false,
}, gui)
Corner(fab, 24)
Stroke(fab, Theme.accent)

local function setVisible(v)
    panel.Visible = v
    fab.Visible = not v
end

closeBtn.MouseButton1Click:Connect(function()
    setVisible(false)
end)

do
    local fdrag, moved, fstart, fpos
    fab.InputBegan:Connect(function(i)
        if isPtr(i) then
            fdrag = true
            moved = 0
            fstart = i.Position
            fpos = fab.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if fdrag and isMove(i) then
            local d = i.Position - fstart
            if d.Magnitude > moved then
                moved = d.Magnitude
            end
            fab.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if not isPtr(i) then
            return
        end
        if fdrag and moved < 10 then
            setVisible(true)
        end
        fdrag = false
    end)
end

do
    local dragging, dstart, ppos
    top.InputBegan:Connect(function(i)
        if isPtr(i) then
            dragging = true
            dstart = i.Position
            ppos = panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and isMove(i) then
            local d = i.Position - dstart
            panel.Position = UDim2.new(ppos.X.Scale, ppos.X.Offset + d.X, ppos.Y.Scale, ppos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if isPtr(i) then
            dragging = false
        end
    end)
end

--=========================== PAGINAS =========================
local pageHB   = makePage("HIT", 1)
local pageESP  = makePage("ESP", 2)
local pageAIM  = makePage("AIM", 3)
local pagePLR  = makePage("JUG", 4)
local pageMOVE = makePage("MOV", 5)
local pageVIS  = makePage("VIS", 6)
local pageSRV  = makePage("SRV", 7)
local pageINFO = makePage("INF", 8)

local function refreshPage(p)
    local h = 10
    for _, ch in ipairs(p.col:GetChildren()) do
        if ch:IsA("GuiObject") then
            h = h + ch.Size.Y.Offset + 5
        end
    end
    p.col.Size = UDim2.new(1, 0, 0, h)
    p.content.Size = UDim2.new(1, 0, 0, h + 10)
    if p.page.Visible then
        p.Clamp()
    end
end

--=========================== HITBOX ==========================
local hbParts = {}
local scaled = {}

local function destroyHitbox(plr)
    local p = hbParts[plr]
    if p then
        pcall(function() p:Destroy() end)
    end
    hbParts[plr] = nil
end

local function restore(plr)
    local rec = scaled[plr]
    if rec and rec.part and rec.part.Parent then
        pcall(function()
            if rec.part.Size ~= rec.size then
                rec.part.Size = rec.size
            end
        end)
    end
    scaled[plr] = nil
end

local function clearHitboxes()
    for plr in pairs(hbParts) do
        destroyHitbox(plr)
    end
    for plr in pairs(scaled) do
        restore(plr)
    end
end

local function makeBox(plr)
    destroyHitbox(plr)
    local c = plr.Character
    local anchor = c and bodyOf(c)
    if not anchor then
        return
    end

    local part = Instance.new("Part")
    part.Name = "HB_" .. plr.Name
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.CastShadow = false
    part.Material = Enum.Material.ForceField
    part.Color = HB.color
    part.Shape = Enum.PartType[HB.shape] or Enum.PartType.Block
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

local function applyHB(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not c or not h then
        destroyHitbox(plr)
        restore(plr)
        return
    end
    if HB.skipSit and h.Sit then
        destroyHitbox(plr)
        restore(plr)
        return
    end
    if HB.onlyAlive and h.Health <= 0 then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    local want = c:FindFirstChild("HumanoidRootPart") or bodyOf(c)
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
        rec = { part = want, size = want.Size }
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
        if not box or box.Parent ~= c then
            makeBox(plr)
        else
            box.Size = Vector3.new(s, s, s)
            box.Color = HB.color
            box.Shape = Enum.PartType[HB.shape] or Enum.PartType.Block
            box.Transparency = HB.transparency
            local w = box:FindFirstChildOfClass("Weld")
            if w then
                w.C0 = CFrame.new(0, HB.offsetY, 0)
            end
        end
    else
        destroyHitbox(plr)
    end
end

local function refreshHitboxes()
    if not HB.enabled then
        clearHitboxes()
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and teamAllowed(plr) then
            applyHB(plr)
        else
            destroyHitbox(plr)
            restore(plr)
        end
    end
end

RunService.Heartbeat:Connect(function()
    if HB.enabled then
        pcall(refreshHitboxes)
    end
end)

--=========================== ESP =============================
local espObjs = {}

local function removeESP(plr)
    local o = espObjs[plr]
    if not o then
        return
    end
    pcall(function() o.bg:Destroy() end)
    pcall(function() o.hl:Destroy() end)
    pcall(function() o.tracer:Destroy() end)
    espObjs[plr] = nil
end

local function clearESP()
    for plr in pairs(espObjs) do
        removeESP(plr)
    end
end

local function newESP(plr)
    if plr == LP or espObjs[plr] then
        return
    end
    local c = plr.Character
    local head = c and c:FindFirstChild("Head")
    if not head then
        return
    end

    local o = { plr = plr }

    o.hl = Instance.new("Highlight")
    o.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    o.hl.Adornee = c
    o.hl.Parent = c

    local bg = New("BillboardGui", {
        AlwaysOnTop = true, LightInfluence = 0, MaxDistance = ESP.maxDist,
        Size = UDim2.fromOffset(ESP.boxW, ESP.boxH), StudsOffset = Vector3.new(0, 2.6, 0),
        Adornee = head,
    }, head)
    o.bg = bg

    local box = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1,
    }, bg)
    o.box = box
    o.stroke = New("UIStroke", { Thickness = 1 }, box)

    o.corners = {}
    for i = 1, 8 do
        o.corners[i] = New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 2 }, box)
    end

    o.arrow = New("TextLabel", {
        Size = UDim2.fromOffset(30, 16), Position = UDim2.new(0.5, -15, 0, -17),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
        Text = "v", ZIndex = 3, Visible = false,
    }, bg)

    o.dot = New("Frame", {
        Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0.5, -3, 0, -10),
        BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Visible = false,
    }, bg)
    Corner(o.dot, 4)

    o.team = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 10), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 10, TextStrokeTransparency = 0.5,
        Text = "", ZIndex = 3, Visible = false,
    }, bg)

    o.name = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 11),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
        TextStrokeTransparency = 0.4, Text = plr.Name, ZIndex = 3,
    }, bg)

    o.dist = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 13), Position = UDim2.fromOffset(0, 28),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
        TextStrokeTransparency = 0.4, Text = "", ZIndex = 3,
    }, bg)

    o.hpText = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 11), Position = UDim2.fromOffset(0, 42),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10,
        TextStrokeTransparency = 0.4, Text = "", ZIndex = 3, Visible = false,
    }, bg)

    o.hpBg = New("Frame", {
        Size = UDim2.new(0, 3, 1, 0), Position = UDim2.fromOffset(-8, 0),
        BackgroundColor3 = Color3.fromRGB(15, 15, 15), ZIndex = 3,
    }, bg)
    o.hpFg = New("Frame", { Size = UDim2.fromScale(1, 1), ZIndex = 4 }, o.hpBg)

    o.tracer = New("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5), ZIndex = 2, Visible = false,
    }, gui)

    espObjs[plr] = o
end

local function styleESP(o, dist)
    local fadeA = 1
    if ESP.fade then
        fadeA = math.clamp(1 - (dist / math.max(ESP.maxDist, 1)), 0.15, 1)
    end

    local base = ESP.color
    if ESP.teamColor and o.plr.Team then
        base = o.plr.Team.TeamColor.Color
    end

    o.hl.FillColor = base
    o.hl.OutlineColor = base
    o.hl.FillTransparency = math.clamp((1 - ESP.hlFill) + (1 - fadeA), 0, 1)
    o.hl.OutlineTransparency = ESP.hlOutline and math.clamp(1 - fadeA, 0, 1) or 1
    o.hl.Enabled = ESP.highlight

    o.dot.BackgroundColor3 = ESP.dotColor
    o.dot.BackgroundTransparency = 1 - fadeA
    o.dot.Visible = ESP.showDot
    o.dot.Size = UDim2.fromOffset(ESP.dotSize, ESP.dotSize)

    o.arrow.TextColor3 = ESP.arrowColor
    o.arrow.TextSize = ESP.arrowSize
    o.arrow.TextTransparency = 1 - fadeA
    o.arrow.Visible = ESP.showArrow

    o.team.TextColor3 = ESP.nameColor
    o.team.TextTransparency = 1 - fadeA
    o.team.Visible = ESP.showTeam
    o.team.Text = o.plr.Team and o.plr.Team.Name or ""

    o.name.TextColor3 = ESP.nameColor
    o.name.TextSize = ESP.textSize
    o.name.TextTransparency = 1 - fadeA
    o.name.BackgroundTransparency = ESP.nameBg and math.clamp(0.6 + (1 - fadeA), 0, 1) or 1
    o.name.Visible = ESP.showName

    o.dist.TextColor3 = ESP.distColor
    o.dist.TextTransparency = 1 - fadeA
    o.dist.Visible = ESP.showDist

    o.hpBg.Visible = ESP.showHealth
    o.hpFg.Visible = ESP.showHealth
    o.hpBg.Size = UDim2.new(0, ESP.healthWidth, 1, 0)
    o.hpFg.BackgroundColor3 = ESP.hpColor
    o.hpText.TextColor3 = ESP.hpColor
    o.hpText.TextTransparency = 1 - fadeA
    o.hpText.Visible = ESP.showHealthText

    o.box.Visible = ESP.showBox
    o.box.BackgroundColor3 = base
    o.box.BackgroundTransparency = ESP.boxFill and math.clamp(ESP.boxFillTransparency + (1 - fadeA), 0, 1) or 1
    o.stroke.Color = base
    o.stroke.Thickness = ESP.boxThickness
    o.stroke.Transparency = 1 - fadeA
    o.stroke.Enabled = ESP.showBox and ESP.boxStyle == "Completo"

    for i, f in ipairs(o.corners) do
        f.BackgroundColor3 = base
        f.BackgroundTransparency = 1 - fadeA
        f.Visible = ESP.showBox and ESP.boxStyle == "Esquinas"
        if i % 2 == 1 then
            f.Size = UDim2.new(0, ESP.cornerLen, 0, ESP.boxThickness + 1)
        else
            f.Size = UDim2.new(0, ESP.boxThickness + 1, 0, ESP.cornerLen)
        end
    end
    o.corners[1].Position = UDim2.fromOffset(0, 0)
    o.corners[2].Position = UDim2.fromOffset(0, 0)
    o.corners[3].Position = UDim2.new(1, -ESP.cornerLen, 0, 0)
    o.corners[4].Position = UDim2.new(1, -(ESP.boxThickness + 1), 0, 0)
    o.corners[5].Position = UDim2.new(0, 0, 1, -2)
    o.corners[6].Position = UDim2.new(0, 0, 1, -ESP.cornerLen)
    o.corners[7].Position = UDim2.new(1, -ESP.cornerLen, 1, -2)
    o.corners[8].Position = UDim2.new(1, -(ESP.boxThickness + 1), 1, -ESP.cornerLen)

    o.bg.Size = UDim2.fromOffset(ESP.boxW, ESP.boxH)
end

local function updateTracer(o)
    local c = o.plr.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not ESP.showTracer or not root or not cam then
        o.tracer.Visible = false
        return
    end
    local sp, on = cam:WorldToViewportPoint(root.Position)
    if not on then
        o.tracer.Visible = false
        return
    end
    local vp = cam.ViewportSize
    local dx = sp.X - vp.X / 2
    local dy = sp.Y - vp.Y
    local len = math.sqrt(dx * dx + dy * dy)
    o.tracer.Visible = true
    o.tracer.Position = UDim2.fromOffset(vp.X / 2, vp.Y)
    o.tracer.Size = UDim2.fromOffset(len, ESP.tracerThick)
    o.tracer.Rotation = math.deg(math.atan2(dy, dx))
    o.tracer.BackgroundColor3 = ESP.tracerColor
end

RunService.RenderStepped:Connect(function()
    if not ESP.enabled then
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local camPos = cam.CFrame.Position

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then
            removeESP(plr)
        else
            local c = plr.Character
            local head = c and c:FindFirstChild("Head")
            local root = c and c:FindFirstChild("HumanoidRootPart")
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            local dist = root and (root.Position - camPos).Magnitude or 9999

            local valid = c and head and root and hum and hum.Health > 0
                and dist <= ESP.maxDist
                and (not ESP.onlyEnemies or not sameTeam(plr))

            if valid then
                local o = espObjs[plr]
                if not o or o.bg.Adornee ~= head then
                    removeESP(plr)
                    newESP(plr)
                    o = espObjs[plr]
                end
                if o then
                    o.bg.MaxDistance = ESP.maxDist
                    o.dist.Text = math.floor(dist) .. (ESP.distUnit == "m" and "m" or "")
                    local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    o.hpFg.Size = UDim2.fromScale(1, ratio)
                    o.hpFg.Position = UDim2.fromScale(0, 1 - ratio)
                    o.hpText.Text = ESP.showHpPct and (math.floor(ratio * 100) .. "%") or (math.ceil(hum.Health) .. " hp")
                    styleESP(o, dist)
                    updateTracer(o)
                end
            else
                removeESP(plr)
            end
        end
    end
end)

--=========================== AIM =============================
RunService.RenderStepped:Connect(function()
    if not AIM.enabled then
        return
    end
    if AIM.requireKey and AIM.key and not UIS:IsKeyDown(AIM.key) then
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best = nil
    local bestD = AIM.fov

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local c = plr.Character
            local part = c and (c:FindFirstChild(AIM.part) or c:FindFirstChild("Head"))
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health > 0 and (not AIM.onlyEnemies or not sameTeam(plr)) then
                local sp, on = cam:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestD then
                        bestD = d
                        best = part
                    end
                end
            end
        end
    end

    if best then
        local goal = CFrame.new(cam.CFrame.Position, best.Position)
        cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(AIM.smooth, 0.02, 1))
    end
end)

--=========================== MOVIMIENTO ======================
local flyBV, flyBG = nil, nil

local function stopFly()
    if flyBV then
        flyBV:Destroy()
    end
    if flyBG then
        flyBG:Destroy()
    end
    flyBV, flyBG = nil, nil
end

local function startFly()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return
    end
    stopFly()
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.new(0, 0, 0)
    flyBV.Parent = hrp
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 3000
    flyBG.Parent = hrp
end

RunService.Heartbeat:Connect(function()
    local c = LP.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then
        return
    end

    hum.WalkSpeed = MOVE.speedOn and MOVE.speed or 16

    if MOVE.jumpOn then
        hum.UseJumpPower = true
        hum.JumpPower = MOVE.jump
    end

    if MOVE.freeze then
        hrp.Anchored = true
    elseif not MOVE.fly then
        hrp.Anchored = false
    end

    if MOVE.noclip then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
            end
        end
    end

    if MOVE.fly and flyBV and flyBG then
        local cam = workspace.CurrentCamera
        if cam then
            local dir = Vector3.new(0, 0, 0)
            if UIS:IsKeyDown(Enum.KeyCode.W) then
                dir = dir + cam.CFrame.LookVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.S) then
                dir = dir - cam.CFrame.LookVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.D) then
                dir = dir + cam.CFrame.RightVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.A) then
                dir = dir - cam.CFrame.RightVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then
                dir = dir + Vector3.new(0, 1, 0)
            end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                dir = dir - Vector3.new(0, 1, 0)
            end
            if dir.Magnitude > 0 then
                flyBV.Velocity = dir.Unit * MOVE.flySpeed
            else
                flyBV.Velocity = Vector3.new(0, 0, 0)
            end
            flyBG.CFrame = cam.CFrame
            hrp.Anchored = false
        end
    end
end)

UIS.JumpRequest:Connect(function()
    if MOVE.infJump then
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Jump = true
        end
    end
end)

--=========================== MUNDO ===========================
local savedLight = nil

local function applyVis()
    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = VIS.fov
    end
    pcall(function()
        LP.CameraMaxZoomDistance = VIS.camDist
    end)

    if VIS.fullbright then
        if not savedLight then
            savedLight = { Lighting.Brightness, Lighting.OutdoorAmbient, Lighting.ClockTime }
        end
        Lighting.Brightness = 3
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.ClockTime = 14
    elseif savedLight then
        Lighting.Brightness = savedLight[1]
        Lighting.OutdoorAmbient = savedLight[2]
        Lighting.ClockTime = savedLight[3]
        savedLight = nil
    end

    if VIS.noFog then
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
    else
        Lighting.FogStart = 0
        Lighting.FogEnd = 1000
    end
end

--=========================== UI HITBOX =======================
pcall(function()
    heading(pageHB.col, "HITBOX")
    toggle(pageHB.col, "Activar hitbox", false, function(v)
        HB.enabled = v
        if not v then
            clearHitboxes()
        end
    end)
    slider(pageHB.col, "Tamano", 1, 20, 4, 0, function(v) HB.size = v end)
    slider(pageHB.col, "Transparencia", 0, 1, 0.6, 2, function(v) HB.transparency = v end)
    slider(pageHB.col, "Altura", -3, 3, 0, 1, function(v) HB.offsetY = v end)
    dropdown(pageHB.col, "Forma", function()
        return { "Block", "Ball", "Cylinder" }
    end, function(v) HB.shape = v end)
    colorRow(pageHB.col, "Color", function() return HB.color end, function(c) HB.color = c end)
    toggle(pageHB.col, "Ver caja", false, function(v) HB.show = v end)
    toggle(pageHB.col, "Solo vivos", true, function(v) HB.onlyAlive = v end)
    toggle(pageHB.col, "Ignorar sentados", true, function(v) HB.skipSit = v end)
    keybind(pageHB.col, "Tecla hitbox", Enum.KeyCode.V, function()
        HB.enabled = not HB.enabled
        if not HB.enabled then
            clearHitboxes()
        end
    end)
    button(pageHB.col, "Restaurar todo", function()
        HB.enabled = false
        clearHitboxes()
    end)
    button(pageHB.col, "Ir al punto criminal", function()
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(CRIM_POS + Vector3.new(0, 3, 0))
        end
    end)

    heading(pageHB.col, "EQUIPOS")
    label(pageHB.col, "Sin marcar = todos")

    local teamHolder = New("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, pageHB.col)
    New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, teamHolder)
    pageHB.teams = teamHolder

    local function rebuild()
        for _, ch in ipairs(teamHolder:GetChildren()) do
            if ch:IsA("Frame") then
                ch:Destroy()
            end
        end
        local list = teamNames()
        if #list == 0 then
            label(teamHolder, "sin equipos")
        else
            for _, name in ipairs(list) do
                toggle(teamHolder, name, HB.teams[name] ~= false, function(v)
                    HB.teams[name] = v
                end)
            end
        end
        teamHolder.Size = UDim2.new(1, 0, 0, math.max(#list, 1) * 35)
        refreshPage(pageHB)
    end

    pageHB.rebuildTeams = rebuild
    rebuild()

    Teams.ChildAdded:Connect(function()
        pcall(rebuild)
    end)
    task.spawn(function()
        task.wait(3)
        pcall(rebuild)
    end)
end)

--=========================== UI ESP ==========================
pcall(function()
    heading(pageESP.col, "ESP")
    toggle(pageESP.col, "Activar ESP", false, function(v)
        ESP.enabled = v
        if v then
            for _, p in ipairs(Players:GetPlayers()) do
                newESP(p)
            end
        else
            clearESP()
        end
    end)
    colorRow(pageESP.col, "Color", function() return ESP.color end, function(c) ESP.color = c end)
    toggle(pageESP.col, "Color por equipo", false, function(v) ESP.teamColor = v end)
    toggle(pageESP.col, "Solo enemigos", true, function(v) ESP.onlyEnemies = v end)
    toggle(pageESP.col, "Brillo", true, function(v) ESP.highlight = v end)
    slider(pageESP.col, "Relleno brillo", 0, 1, 0.35, 2, function(v) ESP.hlFill = v end)
    toggle(pageESP.col, "Contorno brillo", true, function(v) ESP.hlOutline = v end)
    toggle(pageESP.col, "Nombre", true, function(v) ESP.showName = v end)
    colorRow(pageESP.col, "Color nombre", function() return ESP.nameColor end, function(c) ESP.nameColor = c end)
    toggle(pageESP.col, "Fondo nombre", false, function(v) ESP.nameBg = v end)
    toggle(pageESP.col, "Equipo", false, function(v) ESP.showTeam = v end)
    toggle(pageESP.col, "Distancia", true, function(v) ESP.showDist = v end)
    colorRow(pageESP.col, "Color distancia", function() return ESP.distColor end, function(c) ESP.distColor = c end)
    dropdown(pageESP.col, "Unidad", function()
        return { "m", "studs" }
    end, function(v) ESP.distUnit = v end)
    toggle(pageESP.col, "Barra de vida", true, function(v) ESP.showHealth = v end)
    colorRow(pageESP.col, "Color barra", function() return ESP.hpColor end, function(c) ESP.hpColor = c end)
    slider(pageESP.col, "Ancho barra", 1, 8, 3, 0, function(v) ESP.healthWidth = v end)
    toggle(pageESP.col, "Texto de vida", false, function(v) ESP.showHealthText = v end)
    toggle(pageESP.col, "En porcentaje", false, function(v) ESP.showHpPct = v end)
    toggle(pageESP.col, "Punto", false, function(v) ESP.showDot = v end)
    colorRow(pageESP.col, "Color punto", function() return ESP.dotColor end, function(c) ESP.dotColor = c end)
    slider(pageESP.col, "Tamano punto", 4, 16, 7, 0, function(v) ESP.dotSize = v end)
    toggle(pageESP.col, "Flecha", false, function(v) ESP.showArrow = v end)
    slider(pageESP.col, "Tamano flecha", 10, 30, 16, 0, function(v) ESP.arrowSize = v end)
    toggle(pageESP.col, "Tracer", false, function(v) ESP.showTracer = v end)
    colorRow(pageESP.col, "Color tracer", function() return ESP.tracerColor end, function(c) ESP.tracerColor = c end)
    slider(pageESP.col, "Grosor tracer", 1, 4, 1, 0, function(v) ESP.tracerThick = v end)
    toggle(pageESP.col, "Caja", false, function(v) ESP.showBox = v end)
    dropdown(pageESP.col, "Estilo caja", function()
        return { "Completo", "Esquinas" }
    end, function(v) ESP.boxStyle = v end)
    slider(pageESP.col, "Grosor caja", 1, 4, 1, 0, function(v) ESP.boxThickness = v end)
    toggle(pageESP.col, "Relleno caja", false, function(v) ESP.boxFill = v end)
    slider(pageESP.col, "Ancho caja", 40, 160, 80, 0, function(v) ESP.boxW = v end)
    slider(pageESP.col, "Alto caja", 40, 140, 62, 0, function(v) ESP.boxH = v end)
    slider(pageESP.col, "Largo esquina", 4, 30, 12, 0, function(v) ESP.cornerLen = v end)
    slider(pageESP.col, "Tamano texto", 10, 22, 14, 0, function(v) ESP.textSize = v end)
    slider(pageESP.col, "Distancia max", 50, 2000, 500, 0, function(v) ESP.maxDist = v end)
    toggle(pageESP.col, "Desvanecer", false, function(v) ESP.fade = v end)
    slider(pageESP.col, "Limite objetivos", 0, 30, 0, 0, function(v) ESP.limit = v end)
    toggle(pageESP.col, "Watermark", true, function(v)
        ESP.watermark = v
        hud.Visible = v
    end)
end)

--=========================== UI AIM ==========================
pcall(function()
    heading(pageAIM.col, "AIMLOCK")
    toggle(pageAIM.col, "Activar aim", false, function(v) AIM.enabled = v end)
    slider(pageAIM.col, "FOV", 40, 400, 220, 0, function(v) AIM.fov = v end)
    slider(pageAIM.col, "Suavizado", 0.02, 1, 0.25, 2, function(v) AIM.smooth = v end)
    dropdown(pageAIM.col, "Parte", function()
        return { "Head", "Torso", "HumanoidRootPart" }
    end, function(v) AIM.part = v end)
    toggle(pageAIM.col, "Exigir tecla", true, function(v) AIM.requireKey = v end)
    keybind(pageAIM.col, "Tecla aim", Enum.KeyCode.E, function()
        AIM.enabled = not AIM.enabled
    end)
    toggle(pageAIM.col, "Solo enemigos", true, function(v) AIM.onlyEnemies = v end)

    heading(pageAIM.col, "INFO")
    label(pageAIM.col, "Manten la tecla para apuntar")
    label(pageAIM.col, "FOV en pixeles de pantalla")
    label(pageAIM.col, "Suavizado bajo = mas lento")
end)

--=========================== UI JUGADORES ====================
local pickName = nil

pcall(function()
    heading(pagePLR.col, "JUGADORES")
    dropdown(pagePLR.col, "Elegir jugador", function()
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                table.insert(t, p.Name)
            end
        end
        return t
    end, function(name)
        pickName = name
    end)

    button(pagePLR.col, "Teletransportar", function()
        local target = pickName and Players:FindFirstChild(pickName)
        local my = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if my and tr then
            my.CFrame = tr.CFrame * CFrame.new(0, 0, 4)
        end
    end)

    button(pagePLR.col, "Seguir con la camara", function()
        local target = pickName and Players:FindFirstChild(pickName)
        local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        if hum and workspace.CurrentCamera then
            workspace.CurrentCamera.CameraSubject = hum
        end
    end)

    button(pagePLR.col, "Dejar de seguir", function()
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum and workspace.CurrentCamera then
            workspace.CurrentCamera.CameraSubject = hum
        end
    end)

    button(pagePLR.col, "Copiar nombre", function()
        if pickName then
            pcall(function()
                setclipboard(pickName)
            end)
        end
    end)

    heading(pagePLR.col, "EN EL SERVIDOR")
    local countLbl = label(pagePLR.col, "jugadores: 0")
    local listLbl = multiline(pagePLR.col, 150)

    task.spawn(function()
        while gui.Parent do
            countLbl.Text = "jugadores: " .. #Players:GetPlayers()
            local names = {}
            for _, p in ipairs(Players:GetPlayers()) do
                table.insert(names, p.Name .. (p.Team and (" [" .. p.Team.Name .. "]") or ""))
            end
            listLbl.Text = table.concat(names, "\n")
            task.wait(2)
        end
    end)
end)

--=========================== UI MOVIMIENTO ===================
pcall(function()
    heading(pageMOVE.col, "VELOCIDAD")
    toggle(pageMOVE.col, "Activar velocidad", false, function(v) MOVE.speedOn = v end)
    slider(pageMOVE.col, "Velocidad", 16, 200, 40, 0, function(v) MOVE.speed = v end)

    heading(pageMOVE.col, "SALTO")
    toggle(pageMOVE.col, "Activar salto", false, function(v) MOVE.jumpOn = v end)
    slider(pageMOVE.col, "Fuerza salto", 50, 300, 80, 0, function(v) MOVE.jump = v end)
    toggle(pageMOVE.col, "Salto infinito", false, function(v) MOVE.infJump = v end)

    heading(pageMOVE.col, "VUELO")
    toggle(pageMOVE.col, "Volar", false, function(v)
        MOVE.fly = v
        if v then
            startFly()
        else
            stopFly()
        end
    end)
    slider(pageMOVE.col, "Velocidad vuelo", 20, 200, 60, 0, function(v) MOVE.flySpeed = v end)
    label(pageMOVE.col, "WASD mueve, espacio sube")

    heading(pageMOVE.col, "OTROS")
    toggle(pageMOVE.col, "Noclip", false, function(v)
        MOVE.noclip = v
        if not v then
            local c = LP.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = true
                    end
                end
            end
        end
    end)
    toggle(pageMOVE.col, "Congelar", false, function(v) MOVE.freeze = v end)
    button(pageMOVE.col, "Restablecer personaje", function()
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = 0
        end
    end)
    button(pageMOVE.col, "Apagar todo", function()
        MOVE.speedOn = false
        MOVE.jumpOn = false
        MOVE.infJump = false
        MOVE.fly = false
        MOVE.noclip = false
        MOVE.freeze = false
        stopFly()
    end)
end)

--=========================== UI MUNDO ========================
pcall(function()
    heading(pageVIS.col, "LUZ")
    toggle(pageVIS.col, "Fullbright", false, function(v)
        VIS.fullbright = v
        applyVis()
    end)
    toggle(pageVIS.col, "Sin niebla", false, function(v)
        VIS.noFog = v
        applyVis()
    end)
    slider(pageVIS.col, "Hora del dia", 0, 24, 14, 0, function(v)
        VIS.clock = v
        if not VIS.fullbright then
            Lighting.ClockTime = v
        end
    end)

    heading(pageVIS.col, "CAMARA")
    slider(pageVIS.col, "FOV", 40, 120, 70, 0, function(v)
        VIS.fov = v
        applyVis()
    end)
    slider(pageVIS.col, "Distancia camara", 10, 400, 128, 0, function(v)
        VIS.camDist = v
        applyVis()
    end)
    button(pageVIS.col, "Restaurar visual", function()
        VIS.fullbright = false
        VIS.noFog = false
        VIS.fov = 70
        VIS.camDist = 128
        applyVis()
    end)
end)

--=========================== UI SERVIDOR =====================
pcall(function()
    heading(pageSRV.col, "SERVIDOR")
    button(pageSRV.col, "Rejoin", function()
        pcall(function()
            TS:Teleport(game.PlaceId, LP)
        end)
    end)
    button(pageSRV.col, "Server hop", function()
        pcall(function()
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
            local data = Http:JSONDecode(game:HttpGet(url))
            for _, s in ipairs(data.data or {}) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    TS:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                    return
                end
            end
        end)
    end)
    button(pageSRV.col, "Copiar JobId", function()
        pcall(function()
            setclipboard(game.JobId)
        end)
    end)

    heading(pageSRV.col, "DATOS")
    label(pageSRV.col, "place: " .. tostring(game.PlaceId))
    local jobLbl = label(pageSRV.col, "job: " .. string.sub(game.JobId, 1, 20) .. "...")
    local pingLbl = label(pageSRV.col, "ping: --")

    task.spawn(function()
        while gui.Parent do
            local ping = 0
            pcall(function()
                ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            pingLbl.Text = "ping: " .. ping
            jobLbl.Text = "job: " .. string.sub(game.JobId, 1, 20) .. "..."
            task.wait(1)
        end
    end)
end)

--=========================== UI INFO =========================
pcall(function()
    heading(pageINFO.col, "CREADOR")
    label(pageINFO.col, "script made by: xionyx_12", Theme.accent)
    label(pageINFO.col, "(en tiktok / on tiktok)")
    label(pageINFO.col, "Prison Life - v32")

    heading(pageINFO.col, "TECLAS")
    label(pageINFO.col, "V: hitbox")
    label(pageINFO.col, "E: aim")
    label(pageINFO.col, "Insert: abrir/cerrar")

    heading(pageINFO.col, "USO")
    label(pageINFO.col, "Arrastra el dedo sobre el contenido")
    label(pageINFO.col, "para bajar en cada pagina")
    label(pageINFO.col, "Arrastra el titulo para mover")

    heading(pageINFO.col, "NOTAS")
    label(pageINFO.col, "Los presos tranquilos no reciben dano")
    label(pageINFO.col, "aunque la caja los marque")
    label(pageINFO.col, "La hitbox se pausa si estan sentados")
    label(pageINFO.col, "La caja es solo referencia")
end)

--=========================== ARRANQUE ========================
task.spawn(function()
    while gui.Parent do
        hud.Visible = ESP.watermark
        hudTxt.Text = "HB " .. (HB.enabled and "ON" or "OFF") .. "  ESP " .. (ESP.enabled and "ON" or "OFF")
        task.wait(0.3)
    end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then
        return
    end
    if i.KeyCode == Enum.KeyCode.Insert then
        setVisible(not panel.Visible)
    end
end)

for _, p in ipairs(pages) do
    pcall(refreshPage, p)
end

pageHB.btn.BackgroundColor3 = Theme.accent
pageHB.btn.TextColor3 = Theme.panel
pageHB.page.Visible = true
pageHB.content.Position = UDim2.fromOffset(0, 0)

pcall(applyVis)
setVisible(true)

LP.CharacterAdded:Connect(function()
    task.wait(0.6)
    if MOVE.fly then
        startFly()
    end
    if HB.enabled then
        pcall(refreshHitboxes)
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
Players.PlayerRemoving:Connect(function(plr)
    removeESP(plr)
    destroyHitbox(plr)
    restore(plr)
end)

print("[HB] listo")
