--[[
    PRISON LIFE - HITBOX EXPANDER + ESP
    UI: NeverloseUI (library de Barlas, discord 5nqs)
    script made by: xionyx_12 (en tiktok / on tiktok)
]]

print("[HB] cargando script")

local Players    = game:GetService("Players")
local Teams      = game:GetService("Teams")
local RunService = game:GetService("RunService")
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
    offsetY = 0,
    color = Color3.fromRGB(255, 60, 60),
    show = false,
    onlyAlive = true,
    skipSit = true,
    autoNew = true,
    teams = {},
}

local ESP = {
    enabled = false,
    color = Color3.fromRGB(0, 220, 150),
    teamColor = false,
    textSize = 14,
    textStroke = 0.4,
    showName = true,
    nameColor = Color3.fromRGB(255, 255, 255),
    nameBg = false,
    showTeam = false,
    teamColorText = false,
    showDist = true,
    distColor = Color3.fromRGB(255, 255, 255),
    distUnit = "m",
    showHealth = true,
    hpColor = Color3.fromRGB(60, 255, 90),
    hpColor2 = Color3.fromRGB(255, 210, 60),
    hpGradient = true,
    healthWidth = 3,
    showHealthText = false,
    showHpPct = false,
    showDot = false,
    dotColor = Color3.fromRGB(0, 220, 150),
    dotSize = 7,
    dotPulse = true,
    showArrow = false,
    arrowColor = Color3.fromRGB(0, 220, 150),
    arrowSize = 16,
    showBox = false,
    boxStyle = "Completo",
    boxThickness = 1,
    boxFill = false,
    boxFillTransparency = 0.85,
    boxW = 80,
    boxH = 62,
    cornerLen = 12,
    highlight = true,
    hlFill = 0.35,
    hlOutline = true,
    pulse = false,
    pulseSpeed = 1,
    aimedBoost = false,
    maxDist = 500,
    fade = false,
    limit = 0,
    watermark = true,
}

--============================================================
-- NEVERLOSE UI
--============================================================
local Icons = {
    crosshairs = "rbxassetid://96677288280405",
    ghost      = "rbxassetid://95400397758754",
    user       = "rbxassetid://97066657594742",
    pallet     = "rbxassetid://83365140694071",
    hammer     = "rbxassetid://118512898552101",
    code       = "rbxassetid://100793810819046",
    save       = "rbxassetid://136566823798983",
    feather    = "rbxassetid://130188814728078",
    crown      = "rbxassetid://73317911385704",
    dagger     = "rbxassetid://133081986539088",
    ad         = "rbxassetid://134916447199398",
    baby       = "rbxassetid://127135446273067",
    axe        = "rbxassetid://91285868461583",
    avatar     = "rbxassetid://0",
}

local FontURLs = {
    FontAwesome = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/FontAwesome.ttf",
    Museo500    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo500.ttf",
    Museo900    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo900.ttf",
}

local function LoadFont(name)
    local ok, result = pcall(function()
        local folder = "NeverloseUI"
        if isfolder and not isfolder(folder) then makefolder(folder) end
        local ttf = folder .. "/" .. name .. ".ttf"
        if not (isfile and isfile(ttf)) then
            writefile(ttf, game:HttpGet(FontURLs[name]))
        end
        local json = folder .. "/" .. name .. ".json"
        writefile(json, game:GetService("HttpService"):JSONEncode({
            name = name,
            faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        return Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    end)
    if ok then return result end
    warn("[NeverloseUI] font load failed (" .. name .. "): " .. tostring(result))
    return nil
end

local Fonts = {
    Museo500    = LoadFont("Museo500"),
    Museo900    = LoadFont("Museo900"),
    FontAwesome = LoadFont("FontAwesome"),
}

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")

local function rgbf(r, g, b) return Color3.new(r, g, b) end
local Theme = {
    Accent        = rgbf(0.30, 0.49, 1.00),
    Text          = rgbf(1, 1, 1),
    TextDisabled  = rgbf(0.51, 0.52, 0.56),
    Border        = rgbf(1, 1, 1),  BorderTransparency = 0.97,
    FrameInactive = rgbf(0.023, 0.039, 0.070),
    FrameActive   = rgbf(0.043, 0.070, 0.137),
    Button        = rgbf(0.031, 0.035, 0.058),
    ButtonHovered = rgbf(0.050, 0.054, 0.078),
    ButtonActive  = rgbf(0.070, 0.074, 0.098),
    GroupBoxBg    = rgbf(0.019, 0.035, 0.062),
    WindowBg      = Color3.fromRGB(2, 2, 2),
    Font          = Fonts.Museo500 or Enum.Font.GothamMedium,
    FontBold      = Fonts.Museo900 or Enum.Font.GothamBlack,
    TextSize      = 13,
}

-- children acepta tabla de instancias o una instancia sola
local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Font" and typeof(v) == "Font" then
            o.FontFace = v
        elseif k ~= "Parent" then
            o[k] = v
        end
    end
    if typeof(children) == "Instance" then
        children.Parent = o
    elseif type(children) == "table" then
        for _, c in ipairs(children) do
            if c then c.Parent = o end
        end
    end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(color, trans)
    return New("UIStroke", {
        Color = color or Theme.Border,
        Transparency = trans or Theme.BorderTransparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
    })
end

local function Tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Pop(obj, t, props)
    return Tween(obj, t, props, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function Ripple(parent, color)
    local r = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = color or Theme.Accent,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 30,
        Parent = parent,
    }, { Corner(100) })
    Tween(r, .45, { Size = UDim2.fromOffset(parent.AbsoluteSize.X * 1.2, parent.AbsoluteSize.X * 1.2), BackgroundTransparency = 1 })
    task.delay(.5, function() pcall(function() r:Destroy() end) end)
end

local function Label(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Theme.Font
    props.TextSize = props.TextSize or Theme.TextSize
    props.TextColor3 = props.TextColor3 or Theme.Text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props)
end

local function Icon(id, size, color, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.Image = id or ""
    props.ImageColor3 = color or Theme.Accent
    props.Size = UDim2.fromOffset(size, size)
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function GetParentGui()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then
        local test = pcall(function() local f = Instance.new("Folder"); f.Parent = core; f:Destroy() end)
        if test then return core end
    end
    return LP:WaitForChild("PlayerGui")
end

local Library = { Flags = {}, Icons = Icons, Theme = Theme, ToggleKey = Enum.KeyCode.Insert }
Library.__index = Library

local function isPtr(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end
local function inRect(m, pos, size)
    return m.X >= pos.X and m.X <= pos.X + size.X
        and m.Y >= pos.Y and m.Y <= pos.Y + size.Y
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = { Tabs = {}, CurrentTab = nil }

    local gui = New("ScreenGui", {
        Name = "NeverloseUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = true,
        Parent = GetParentGui(),
    })
    Window.Gui = gui

    local blur = New("BlurEffect", { Size = 0, Name = "NeverloseBlur", Parent = Lighting })

    local main = New("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(690, 500),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        Parent = gui,
    })
    Window.Main = main

    local uiScale = New("UIScale", { Parent = main })
    local fitScale = 1

    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local s = math.min(vp.X / 740, vp.Y / 560)
        fitScale = math.clamp(s, 0.40, 1)
        if main.Visible then
            uiScale.Scale = fitScale
        end
    end

    fit()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
    end

    local function isShown(obj)
        if not main.Visible then return false end
        local cur = obj
        while cur and cur ~= gui do
            if cur:IsA("GuiObject") and not cur.Visible then return false end
            cur = cur.Parent
        end
        return true
    end

    local function Panel(x, y, w, h, ox, oy, ew, eh, alpha)
        local clip = New("Frame", {
            Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
            BackgroundTransparency = 1, ClipsDescendants = true, BorderSizePixel = 0, Parent = main,
        })
        New("Frame", {
            Size = UDim2.fromOffset(w + ew, h + eh), Position = UDim2.fromOffset(ox, oy),
            BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = clip,
        }, { Corner(8) })
        return clip
    end

    local sidebar = Panel(0, 0, 170, 500, 0, 0, 10, 0, 0.1)
    local topbar = Panel(170, 0, 520, 60, -10, 0, 10, 10, 0.05)
    New("Frame", { Size = UDim2.fromOffset(520, 1), Position = UDim2.fromOffset(170, 60), BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = main })
    local contentBg = Panel(170, 61, 520, 439, -10, -10, 10, 10, 0)

    local title = cfg.Title or "NEVERLOSE"
    Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(15, 17), Parent = main })
    Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(14, 17), Parent = main })

    local sweep = New("Frame", {
        Size = UDim2.fromOffset(60, 500), Position = UDim2.fromOffset(-70, 0),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.93,
        BorderSizePixel = 0, ZIndex = 20, Parent = main,
    }, { New("UIGradient", { Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    }) }) })

    task.spawn(function()
        while gui.Parent do
            task.wait(4.5)
            if main.Visible then
                sweep.Position = UDim2.fromOffset(-70, 0)
                Tween(sweep, 1.4, { Position = UDim2.fromOffset(700, 0) })
            end
        end
    end)

    New("Frame", { Size = UDim2.fromOffset(170, 1), Position = UDim2.fromOffset(0, 450),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = main })
    local av = New("ImageLabel", {
        Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(15, 460),
        BackgroundColor3 = Theme.FrameActive, Image = cfg.Avatar or Icons.avatar, Parent = main,
    }, { Corner(100) })
    if (cfg.Avatar or Icons.avatar) == "rbxassetid://0" then
        pcall(function()
            av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        end)
    end
    Label({ Text = cfg.User or LP.Name, Size = UDim2.fromOffset(115, 14), Position = UDim2.fromOffset(50, 460), Parent = main })
    local till = Label({ Text = "Till:", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(25, 14), Position = UDim2.fromOffset(50, 475), Parent = main })
    till.Size = UDim2.fromOffset(till.TextBounds.X + 4, 14)
    Label({ Text = cfg.Till or "Lifetime", TextColor3 = Theme.Accent, Size = UDim2.fromOffset(110, 14),
        Position = UDim2.fromOffset(50 + 26, 475), Parent = main })

    local tabList = New("Frame", {
        Size = UDim2.fromOffset(150, 380), Position = UDim2.fromOffset(10, 70),
        BackgroundTransparency = 1, Parent = main,
    }, { New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local order = 0
    local function nextOrder()
        order += 1
        return order
    end

    local saveBtn = New("TextButton", {
        Size = UDim2.fromOffset(100, 25), Position = UDim2.fromOffset(190, 20),
        BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "", Parent = main,
    }, { Corner(4), Stroke() })
    local saveIcon = Icon(Icons.save, 12, Theme.TextDisabled, { Position = UDim2.fromOffset(24, 6), Parent = saveBtn })
    local saveTxt = Label({ Text = "Save", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(50, 25), Position = UDim2.fromOffset(42, 0), Parent = saveBtn })
    saveBtn.MouseEnter:Connect(function()
        Tween(saveBtn, .15, { BackgroundColor3 = Theme.ButtonHovered })
        saveTxt.TextColor3 = Theme.Text
        saveIcon.ImageColor3 = Theme.Text
    end)
    saveBtn.MouseLeave:Connect(function()
        Tween(saveBtn, .15, { BackgroundColor3 = Theme.Button })
        saveTxt.TextColor3 = Theme.TextDisabled
        saveIcon.ImageColor3 = Theme.TextDisabled
    end)
    saveBtn.MouseButton1Click:Connect(function()
        if cfg.OnSave then cfg.OnSave(Library.Flags) end
    end)

    local closeBtn = New("TextButton", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -34, 0, 18),
        BackgroundColor3 = Theme.Button, Text = "x", Font = Theme.FontBold, TextSize = 16,
        TextColor3 = Theme.TextDisabled, AutoButtonColor = false, Parent = main,
    }, { Corner(4), Stroke() })

    local subHolder = New("Frame", { Size = UDim2.fromOffset(240, 25), Position = UDim2.fromOffset(300, 20), BackgroundTransparency = 1, Parent = main })

    local pageHolder = New("Frame", {
        Size = UDim2.fromOffset(490, 404), Position = UDim2.fromOffset(185, 81),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
    })
    local fade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = pageHolder })

    local function animatePage()
        pageHolder.Position = UDim2.fromOffset(185, 84)
        Tween(pageHolder, 0.32, { Position = UDim2.fromOffset(185, 76) }, Enum.EasingStyle.Quint)
    end
    Window.Animate = animatePage

    local currentPopup = nil
    local function openPopup(closeFn)
        if currentPopup and currentPopup ~= closeFn then pcall(currentPopup) end
        currentPopup = closeFn
    end
    local function closePopup()
        if currentPopup then
            local f = currentPopup
            currentPopup = nil
            pcall(f)
        end
    end

    --==================== NOTIFICACIONES ====================
    local notifHolder = New("Frame", {
        Name = "Notifs",
        Size = UDim2.fromOffset(190, 300),
        Position = UDim2.new(1, -200, 0, 12),
        BackgroundTransparency = 1,
        Parent = gui,
    }, { New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

    local notifOrder = 0
    local function Notify(titleText, bodyText, color)
        notifOrder += 1
        local card = New("Frame", {
            Size = UDim2.fromOffset(190, 0),
            BackgroundColor3 = Theme.FrameActive,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            LayoutOrder = notifOrder,
            Parent = notifHolder,
        }, { Corner(6), Stroke(color or Theme.Accent, 0.4) })

        New("Frame", {
            Size = UDim2.fromOffset(3, 34),
            BackgroundColor3 = color or Theme.Accent,
            BorderSizePixel = 0,
            Parent = card,
        })

        local t = Label({
            Text = titleText, Font = Theme.FontBold, TextSize = 11,
            TextColor3 = color or Theme.Accent,
            Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -16, 0, 12), Parent = card,
        })
        local b = Label({
            Text = bodyText or "", TextSize = 10, TextColor3 = Theme.TextDisabled,
            Position = UDim2.fromOffset(10, 20), Size = UDim2.new(1, -16, 0, 12), Parent = card,
        })

        card.Position = UDim2.fromOffset(190, 0)
        Pop(card, .3, { Size = UDim2.fromOffset(190, 38), Position = UDim2.fromOffset(0, 0) })

        task.delay(3, function()
            Tween(card, .25, { Size = UDim2.fromOffset(190, 0), BackgroundTransparency = 1 })
            Tween(t, .2, { TextTransparency = 1 })
            Tween(b, .2, { TextTransparency = 1 })
            task.delay(.3, function() pcall(function() card:Destroy() end) end)
        end)
        return card
    end
    Window.Notify = Notify

    --==================== BOTON FLOTANTE ====================
    local fab = New("TextButton", {
        Name = "Open", Size = UDim2.fromOffset(46, 46), Position = UDim2.new(1, -58, 0.5, -23),
        BackgroundColor3 = Theme.FrameActive, Text = "V", Font = Theme.FontBold, TextSize = 18,
        TextColor3 = Theme.Accent, AutoButtonColor = false, Visible = false, Parent = gui,
    }, { Corner(23), Stroke(Theme.Accent, 0.45) })

    local fabGlow = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = fab,
    }, { Corner(23), Stroke(Theme.Accent, 0.7) })

    task.spawn(function()
        while gui.Parent do
            task.wait(.9)
            if fab.Visible then
                Tween(fabGlow, .8, { BackgroundTransparency = 0.82 })
                Tween(fab, .4, { Size = UDim2.fromOffset(50, 50) }, Enum.EasingStyle.Sine)
                task.wait(.4)
                Tween(fabGlow, .8, { BackgroundTransparency = 1 })
                Tween(fab, .4, { Size = UDim2.fromOffset(46, 46) }, Enum.EasingStyle.Sine)
                task.wait(.1)
            end
        end
    end)

    --==================== ABRIR / CERRAR ====================
    local visToken = 0

    local function openWindow()
        visToken += 1
        local vp = workspace.CurrentCamera.ViewportSize
        local fx = fab.AbsolutePosition.X + fab.AbsoluteSize.X / 2
        local fy = fab.AbsolutePosition.Y + fab.AbsoluteSize.Y / 2
        fab.Visible = false
        main.Visible = true
        main.Position = UDim2.new(0.5, fx - vp.X / 2, 0.5, fy - vp.Y / 2)
        uiScale.Scale = fitScale * 0.75
        Tween(main, 0.5, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
        Tween(uiScale, 0.5, { Scale = fitScale }, Enum.EasingStyle.Back)
        Tween(blur, 0.4, { Size = cfg.Blur or 12 })
        animatePage()
        task.delay(0.55, function()
            uiScale.Scale = fitScale
        end)
    end

    local function closeWindow()
        visToken += 1
        local myToken = visToken
        local vp = workspace.CurrentCamera.ViewportSize
        local fx = fab.AbsolutePosition.X + fab.AbsoluteSize.X / 2
        local fy = fab.AbsolutePosition.Y + fab.AbsoluteSize.Y / 2
        Tween(main, 0.32, { Position = UDim2.new(0.5, fx - vp.X / 2, 0.5, fy - vp.Y / 2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(uiScale, 0.32, { Scale = fitScale * 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(blur, 0.3, { Size = 0 })
        task.delay(0.3, function()
            if visToken ~= myToken then return end
            main.Visible = false
            uiScale.Scale = fitScale
            fab.Visible = true
            fab.Size = UDim2.fromOffset(20, 20)
            Pop(fab, 0.35, { Size = UDim2.fromOffset(46, 46) })
        end)
    end

    local function setVisible(v)
        if main.Visible == v then return end
        closePopup()
        if v then
            openWindow()
        else
            closeWindow()
        end
    end
    Window.SetVisible = setVisible

    closeBtn.MouseButton1Click:Connect(function()
        setVisible(false)
    end)

    do
        local fdrag = false
        local fstart = nil
        local fpos = nil
        local moved = 0

        fab.InputBegan:Connect(function(i)
            if isPtr(i) then
                fdrag = true
                moved = 0
                fstart = i.Position
                fpos = fab.Position
            end
        end)

        UserInputService.InputChanged:Connect(function(i)
            if not fdrag then return end
            if isMove(i) then
                local d = i.Position - fstart
                if d.Magnitude > moved then moved = d.Magnitude end
                fab.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
            end
        end)

        UserInputService.InputEnded:Connect(function(i)
            if not isPtr(i) then return end
            if not fdrag then return end
            fdrag = false
            if moved < 10 then
                Ripple(fab, Theme.Accent)
                Tween(fab, .12, { Rotation = -90 })
                task.delay(.12, function() Tween(fab, .2, { Rotation = 0 }) end)
                setVisible(true)
            end
        end)
    end

    do
        local dragging = false
        local dragStart = nil
        local startPos = nil
        local dragArea = New("Frame", { Size = UDim2.fromOffset(170, 60), BackgroundTransparency = 1, Parent = main })

        local function begin(input)
            if isPtr(input) then
                dragging = true
                dragStart = input.Position
                startPos = main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end

        dragArea.InputBegan:Connect(begin)
        topbar.InputBegan:Connect(begin)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and isMove(input) then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Library.ToggleKey then
            setVisible(not main.Visible)
        end
    end)

    function Window:AddCategory(name)
        if order > 0 then
            New("Frame", { Size = UDim2.fromOffset(150, 8), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = tabList })
        end
        local t = Label({ Text = name, TextTransparency = 0.5, Size = UDim2.fromOffset(150, 16),
            LayoutOrder = nextOrder(), Parent = tabList })
        New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = t })
    end

    function Window:AddTab(name, icon)
        local Tab = { Subtabs = {}, Current = nil }

        local btn = New("TextButton", {
            Size = UDim2.fromOffset(150, 30), BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1,
            AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(), Parent = tabList,
        }, { Corner(5) })
        Icon(icon or "", 14, Theme.Accent, { Position = UDim2.fromOffset(10, 8), Parent = btn })
        Label({ Text = name, Size = UDim2.fromOffset(110, 30), Position = UDim2.fromOffset(35, 0), Parent = btn })

        local marker = New("Frame", {
            Size = UDim2.fromOffset(3, 0), Position = UDim2.fromOffset(0, 15),
            BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = btn,
        }, { Corner(2) })

        local subBar = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, Visible = false, Parent = subHolder,
        }, { Corner(4), Stroke(), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }) })

        Tab.Button = btn
        Tab.SubBar = subBar
        Tab.Marker = marker

        local function layoutSubs()
            local n = #Tab.Subtabs
            subBar.Visible = n > 0 and Window.CurrentTab == Tab
            for _, s in ipairs(Tab.Subtabs) do
                s.Button.Size = UDim2.new(1 / math.max(n, 1), 0, 1, 0)
            end
        end

        function Tab:Select()
            if Window.CurrentTab == Tab then return end
            closePopup()
            for _, t in ipairs(Window.Tabs) do
                Tween(t.Button, .3, { BackgroundTransparency = 1 })
                Tween(t.Marker, .2, { Size = UDim2.fromOffset(3, 0) })
                t.SubBar.Visible = false
                for _, s in ipairs(t.Subtabs) do
                    s.Page.Visible = false
                end
            end
            Window.CurrentTab = Tab
            Tween(btn, .3, { BackgroundTransparency = 0.5 })
            Tween(marker, .25, { Size = UDim2.fromOffset(3, 16) })
            layoutSubs()
            if Tab.Current then
                Tab.Current.Page.Visible = true
            elseif Tab.Subtabs[1] then
                Tab.Subtabs[1]:Select()
            end
            animatePage()
        end

        btn.MouseButton1Click:Connect(function()
            Tab:Select()
        end)

        function Tab:AddSubtab(sname)
            local Sub = {}
            local sb = New("TextButton", {
                BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1, AutoButtonColor = false,
                Text = sname, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled,
                LayoutOrder = #Tab.Subtabs + 1, Parent = subBar,
            }, { Corner(4) })

            local page = New("Frame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                Visible = false, ClipsDescendants = true, Parent = fade,
            })
            local content = New("Frame", {
                Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1, Parent = page,
            })

            local function clampScroll()
                local h = content.Size.Y.Offset
                local view = page.AbsoluteSize.Y
                local maxOff = math.min(0, view - h)
                local y = content.Position.Y.Offset
                if y > 0 then y = 0 end
                if y < maxOff then y = maxOff end
                content.Position = UDim2.fromOffset(0, y)
            end

            local function column(x)
                local c = New("Frame", {
                    Size = UDim2.fromOffset(241, 20), Position = UDim2.fromOffset(x, 0),
                    BackgroundTransparency = 1, Parent = content,
                }, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
                return c
            end

            Sub.Left = column(0)
            Sub.Right = column(249)
            Sub.Button = sb
            Sub.Page = page
            Sub.Content = content

            local function refreshSize()
                local hL = 20
                local hR = 20
                local nL = 0
                local nR = 0
                for _, g in ipairs(Sub.Left:GetChildren()) do
                    if g:IsA("Frame") then
                        hL += g.Size.Y.Offset
                        nL += 1
                    end
                end
                for _, g in ipairs(Sub.Right:GetChildren()) do
                    if g:IsA("Frame") then
                        hR += g.Size.Y.Offset
                        nR += 1
                    end
                end
                hL += nL * 8
                hR += nR * 8
                Sub.Left.Size = UDim2.fromOffset(241, hL)
                Sub.Right.Size = UDim2.fromOffset(241, hR)
                content.Size = UDim2.new(1, 0, 0, math.max(hL, hR) + 24)
                clampScroll()
            end
            Sub.Refresh = refreshSize

            local scrolling = false
            local scrollStart = nil
            local scrollPos = nil

            page.InputBegan:Connect(function(i)
                if isPtr(i) then
                    scrolling = true
                    scrollStart = i.Position
                    scrollPos = content.Position
                end
            end)
            UserInputService.InputChanged:Connect(function(i)
                if not scrolling then return end
                if isMove(i) then
                    local d = i.Position - scrollStart
                    content.Position = UDim2.fromOffset(0, scrollPos.Y.Offset + d.Y)
                    clampScroll()
                end
            end)
            UserInputService.InputEnded:Connect(function(i)
                if isPtr(i) then scrolling = false end
            end)

            local function staggerPage()
                for i, g in ipairs(page._groups) do
                    if g._pad then
                        g._pad.PaddingLeft = UDim.new(0, 14)
                        g._pad.PaddingTop = UDim.new(0, 16)
                        task.delay((i - 1) * 0.045, function()
                            Tween(g._pad, .3, { PaddingLeft = UDim.new(0, 0), PaddingTop = UDim.new(0, 10) }, Enum.EasingStyle.Quint)
                        end)
                    end
                end
            end

            page._groups = {}

            function Sub:Select()
                closePopup()
                for _, s in ipairs(Tab.Subtabs) do
                    s.Page.Visible = false
                    Tween(s.Button, .3, { BackgroundTransparency = 1 })
                    s.Button.TextColor3 = Theme.TextDisabled
                end
                Tab.Current = Sub
                page.Visible = true
                content.Position = UDim2.fromOffset(0, 0)
                refreshSize()
                Tween(sb, .3, { BackgroundTransparency = 0.2 })
                sb.TextColor3 = Theme.Text
                animatePage()
                staggerPage()
            end

            sb.MouseButton1Click:Connect(function()
                Sub:Select()
            end)

            function Sub:AddGroup(gname, gicon, side, height)
                local col = (side == "Right") and Sub.Right or Sub.Left
                local G = { _rows = {}, _h = 0 }
                local baseH = height or 60
                local holder = New("Frame", {
                    Size = UDim2.fromOffset(241, baseH), BackgroundTransparency = 1,
                    LayoutOrder = #col:GetChildren(), Parent = col,
                })
                local tx = 12
                if gicon then
                    Icon(gicon, 12, Theme.Text, { Position = UDim2.fromOffset(12, 2), ImageTransparency = 0.5, Parent = holder })
                    tx = 28
                end
                Label({ Text = gname, TextTransparency = 0.5, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(tx, 0), Parent = holder })
                local box = New("Frame", {
                    Size = UDim2.new(1, 0, 1, -20), Position = UDim2.fromOffset(0, 20),
                    BackgroundColor3 = Theme.GroupBoxBg, BorderSizePixel = 0, Parent = holder,
                }, { Corner(6), Stroke() })
                local list = New("Frame", {
                    Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 1),
                    BackgroundTransparency = 1, Parent = box,
                }, {
                    New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
                    New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
                })
                G._pad = list:FindFirstChildOfClass("UIPadding")
                table.insert(page._groups, G)

                local function applyHeight()
                    local want = G._h + 50
                    if want > holder.Size.Y.Offset then
                        holder.Size = UDim2.fromOffset(241, want)
                    end
                    list.Size = UDim2.new(1, -24, 0, G._h + 20)
                    refreshSize()
                end

                local n = 0
                local function row(h)
                    n += 1
                    G._h += h + 10
                    local r = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = n, Parent = list })
                    table.insert(G._rows, r)
                    applyHeight()
                    return r
                end
                local function flag(f, v)
                    if f then Library.Flags[f] = v end
                end
                G.List = list
                G.Row = row
                applyHeight()

                function G:AddCheckbox(o)
                    if type(o) == "string" then o = { Name = o } end
                    local state = o.Default or false
                    local r = row(17)
                    local lbl = Label({ Text = o.Name, Size = UDim2.new(1, -40, 1, 0), TextColor3 = state and Theme.Text or Theme.TextDisabled, Parent = r })
                    local sw = New("TextButton", {
                        Size = UDim2.fromOffset(30, 17), Position = UDim2.new(1, -30, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(10), Stroke() })
                    local knob = New("Frame", {
                        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0, 8, 0.5, 0), BackgroundColor3 = Theme.TextDisabled, Parent = sw,
                    }, { Corner(7) })
                    local obj = {}

                    function obj:Set(v)
                        state = v
                        Tween(sw, .25, { BackgroundColor3 = v and Theme.FrameActive or Theme.FrameInactive })
                        Tween(knob, .28, { Position = UDim2.new(0, v and 22 or 8, 0.5, 0), BackgroundColor3 = v and Theme.Accent or Theme.TextDisabled }, Enum.EasingStyle.Back)
                        Tween(lbl, .2, { TextColor3 = v and Theme.Text or Theme.TextDisabled })
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end

                    function obj:Get()
                        return state
                    end

                    sw.MouseButton1Click:Connect(function()
                        obj:Set(not state)
                    end)

                    if state then
                        sw.BackgroundColor3 = Theme.FrameActive
                        knob.Position = UDim2.new(0, 22, 0.5, 0)
                        knob.BackgroundColor3 = Theme.Accent
                    end
                    flag(o.Flag, state)
                    return obj
                end

                function G:AddSlider(o)
                    local min = o.Min or 0
                    local max = o.Max or 100
                    local val = math.clamp(o.Default or min, min, max)
                    local suffix = o.Suffix or ""
                    local r = row(16)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local bar = New("TextButton", {
                        Size = UDim2.fromOffset(92, 4), Position = UDim2.new(1, -130, 0, 6),
                        BackgroundColor3 = Theme.FrameActive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(5) })
                    local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bar }, { Corner(5) })
                    local grab = New("Frame", {
                        Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -2, 0.5, 0),
                        BackgroundColor3 = Theme.Accent, Parent = bar,
                    }, { Corner(6) })
                    local box = New("Frame", {
                        Size = UDim2.fromOffset(30, 17), Position = UDim2.new(1, -30, 0, 1),
                        BackgroundColor3 = Theme.FrameInactive, Parent = r,
                    }, { Corner(4), Stroke() })
                    local vt = Label({ Text = "", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = box })
                    local obj = {}

                    function obj:Set(v, instant)
                        v = math.clamp(v, min, max)
                        if o.Decimals then
                            v = math.floor(v * 10 ^ o.Decimals + .5) / 10 ^ o.Decimals
                        else
                            v = math.floor(v + 0.5)
                        end
                        val = v
                        local p = (v - min) / (max - min)
                        local t = .12
                        if instant then t = 0 end
                        Tween(fill, t, { Size = UDim2.new(p, 0, 1, 0) })
                        Tween(grab, t, { Position = UDim2.new(p, -2, 0.5, 0) })
                        if not instant then
                            Tween(grab, .12, { Size = UDim2.fromOffset(16, 16) })
                            Tween(vt, .12, { TextSize = 14 })
                            task.delay(.14, function()
                                Tween(grab, .18, { Size = UDim2.fromOffset(12, 12) })
                                Tween(vt, .18, { TextSize = 12 })
                            end)
                        end
                        vt.Text = tostring(v) .. suffix
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end

                    function obj:Get()
                        return val
                    end

                    local sliding = false
                    local function update(x)
                        obj:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
                    end

                    bar.InputBegan:Connect(function(i)
                        if isPtr(i) then
                            sliding = true
                            update(i.Position.X)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(i)
                        if isPtr(i) then sliding = false end
                    end)
                    UserInputService.InputChanged:Connect(function(i)
                        if sliding and isMove(i) then update(i.Position.X) end
                    end)

                    obj:Set(val, true)
                    return obj
                end

                function G:AddDropdown(o)
                    local items = o.Items or {}
                    local sel = o.Default or items[1]
                    local r = row(20)
                    r.ZIndex = 5
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local box = New("TextButton", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(3), Stroke() })
                    local pv = Label({ Text = tostring(sel or ""), TextColor3 = Theme.TextDisabled, ClipsDescendants = true,
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = box })
                    Label({ Text = "v", TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -17, 0, 0), Parent = box })

                    local popup = New("Frame", {
                        Visible = false, ZIndex = 50, Size = UDim2.fromOffset(130, 0),
                        BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.1,
                        BorderSizePixel = 0, Parent = gui,
                    }, { Corner(3), Stroke(), New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

                    local obj = {}
                    local open = false

                    local function build()
                        for _, c in ipairs(popup:GetChildren()) do
                            if c:IsA("TextButton") then c:Destroy() end
                        end
                        for i, it in ipairs(items) do
                            local b = New("TextButton", {
                                Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Theme.FrameActive,
                                BackgroundTransparency = (it == sel) and 0.3 or 1, AutoButtonColor = false, ZIndex = 51,
                                Text = "  " .. tostring(it), Font = Theme.Font, TextSize = Theme.TextSize,
                                TextColor3 = (it == sel) and Theme.Text or Theme.TextDisabled,
                                TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, Parent = popup,
                            })
                            b.MouseEnter:Connect(function()
                                if it ~= sel then b.TextColor3 = Theme.Text end
                            end)
                            b.MouseLeave:Connect(function()
                                if it ~= sel then b.TextColor3 = Theme.TextDisabled end
                            end)
                            b.MouseButton1Click:Connect(function()
                                obj:Set(it)
                                obj:Close()
                            end)
                        end
                    end

                    function obj:Close()
                        open = false
                        Tween(popup, .15, { Size = UDim2.fromOffset(130, 0) }).Completed:Connect(function()
                            if not open then popup.Visible = false end
                        end)
                    end

                    function obj:Open()
                        openPopup(function() obj:Close() end)
                        open = true
                        build()
                        local ap = box.AbsolutePosition
                        local vp = workspace.CurrentCamera.ViewportSize
                        local h = math.min(#items, 8) * 20
                        popup.Position = UDim2.fromOffset(
                            math.clamp(ap.X, 8, vp.X - 138),
                            math.clamp(ap.Y + 22, 8, vp.Y - h - 8)
                        )
                        popup.Visible = true
                        Pop(popup, .22, { Size = UDim2.fromOffset(130, h) })
                    end

                    function obj:Set(v)
                        sel = v
                        pv.Text = tostring(v)
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end

                    function obj:Refresh(newItems)
                        items = newItems
                        if open then build() end
                    end

                    function obj:Get()
                        return sel
                    end

                    box.MouseEnter:Connect(function()
                        Tween(box, .2, { BackgroundColor3 = Theme.FrameInactive:Lerp(Theme.FrameActive, .5) })
                    end)
                    box.MouseLeave:Connect(function()
                        Tween(box, .2, { BackgroundColor3 = Theme.FrameInactive })
                    end)

                    UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.MouseButton1
                            and i.UserInputType ~= Enum.UserInputType.Touch then return end
                        if not isShown(box) then return end
                        local m = i.Position
                        if inRect(m, box.AbsolutePosition, box.AbsoluteSize) then
                            if open then
                                obj:Close()
                            else
                                obj:Open()
                            end
                            return
                        end
                        if open and not inRect(m, popup.AbsolutePosition, popup.AbsoluteSize) then
                            obj:Close()
                        end
                    end)

                    flag(o.Flag, sel)
                    return obj
                end
                G.AddCombo = G.AddDropdown

                function G:AddTextbox(o)
                    local r = row(20)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local frame = New("Frame", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, Parent = r,
                    }, { Corner(3), Stroke() })
                    local tb = New("TextBox", {
                        Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1,
                        Text = o.Default or "", PlaceholderText = o.Placeholder or "", ClearTextOnFocus = false,
                        Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.Text,
                        PlaceholderColor3 = Theme.TextDisabled, TextXAlignment = Enum.TextXAlignment.Left,
                        ClipsDescendants = true, Parent = frame,
                    })
                    tb.FocusLost:Connect(function(enter)
                        flag(o.Flag, tb.Text)
                        if o.Callback then task.spawn(o.Callback, tb.Text, enter) end
                    end)
                    flag(o.Flag, tb.Text)
                    return {
                        Set = function(_, v) tb.Text = v; flag(o.Flag, v) end,
                        Get = function() return tb.Text end,
                    }
                end

                function G:AddColorPicker(o)
                    local h, s, v = (o.Default or Color3.new(1, 1, 1)):ToHSV()
                    local alpha = o.Alpha or 1
                    local r = row(16)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -30, 1, 0), Parent = r })
                    local prev = New("TextButton", {
                        Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -16, 0, 0),
                        BackgroundColor3 = Color3.fromHSV(h, s, v), AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(8) })

                    local pop = New("Frame", {
                        Visible = false, ZIndex = 60, Size = UDim2.fromOffset(180, 214),
                        BackgroundColor3 = Theme.FrameInactive, Parent = gui,
                    }, { Corner(4), Stroke() })
                    local sv = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 164), Position = UDim2.fromOffset(8, 8),
                        BackgroundColor3 = Color3.fromHSV(h, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(4) })
                    New("Frame", { ZIndex = 62, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv }, {
                        Corner(4), New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
                    New("Frame", { ZIndex = 63, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv }, {
                        Corner(4), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
                    local svKnob = New("Frame", { ZIndex = 64, Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(.5, .5),
                        BackgroundTransparency = 1, Parent = sv }, { Corner(4), Stroke(Color3.new(1, 1, 1), 0) })

                    local hue = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 8), Position = UDim2.fromOffset(8, 178),
                        BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(4), New("UIGradient", { Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                        ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
                    }) }) })
                    local hueKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.new(h, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = hue }, { Corner(6) })

                    local abar = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 8), Position = UDim2.fromOffset(8, 196),
                        BackgroundColor3 = Color3.fromHSV(h, s, v), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(3), New("UIGradient", { Transparency = NumberSequence.new(1, 0) }) })
                    local aKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.new(alpha, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, s, v), Parent = abar }, { Corner(6) })

                    local obj = {}

                    local function refresh()
                        local c = Color3.fromHSV(h, s, v)
                        prev.BackgroundColor3 = c
                        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        svKnob.Position = UDim2.fromScale(s, 1 - v)
                        hueKnob.Position = UDim2.new(h, 0, .5, 0)
                        hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        abar.BackgroundColor3 = c
                        aKnob.Position = UDim2.new(alpha, 0, .5, 0)
                        aKnob.BackgroundColor3 = c
                        flag(o.Flag, c)
                        if o.Callback then task.spawn(o.Callback, c, alpha) end
                    end

                    function obj:Set(c, a)
                        h, s, v = c:ToHSV()
                        if a then alpha = a end
                        refresh()
                    end

                    function obj:Get()
                        return Color3.fromHSV(h, s, v), alpha
                    end

                    local mode = nil

                    local function drag(pos)
                        if mode == "sv" then
                            s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                            v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
                        elseif mode == "h" then
                            h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
                        elseif mode == "a" then
                            alpha = math.clamp((pos.X - abar.AbsolutePosition.X) / abar.AbsoluteSize.X, 0, 1)
                        end
                        refresh()
                    end

                    sv.InputBegan:Connect(function(i)
                        if isPtr(i) then mode = "sv"; drag(i.Position) end
                    end)
                    hue.InputBegan:Connect(function(i)
                        if isPtr(i) then mode = "h"; drag(i.Position) end
                    end)
                    abar.InputBegan:Connect(function(i)
                        if isPtr(i) then mode = "a"; drag(i.Position) end
                    end)
                    UserInputService.InputChanged:Connect(function(i)
                        if mode and isMove(i) then drag(i.Position) end
                    end)
                    UserInputService.InputEnded:Connect(function(i)
                        if isPtr(i) then mode = nil end
                    end)

                    local function closePop()
                        pop.Visible = false
                    end

                    local function openPop()
                        openPopup(closePop)
                        local ap = prev.AbsolutePosition
                        local vp = workspace.CurrentCamera.ViewportSize
                        pop.Position = UDim2.fromOffset(
                            math.clamp(ap.X + 24, 8, vp.X - 188),
                            math.clamp(ap.Y, 8, vp.Y - 222)
                        )
                        pop.Visible = true
                        pop.Size = UDim2.fromOffset(180, 170)
                        Pop(pop, .24, { Size = UDim2.fromOffset(180, 214) })
                    end

                    UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.MouseButton1
                            and i.UserInputType ~= Enum.UserInputType.Touch then return end
                        if not isShown(prev) then return end
                        local m = i.Position
                        local b = prev.AbsolutePosition
                        local bs = prev.AbsoluteSize
                        if inRect(m, b - Vector2.new(3, 3), bs + Vector2.new(6, 6)) then
                            if pop.Visible then
                                closePop()
                            else
                                openPop()
                            end
                            return
                        end
                        if pop.Visible and not inRect(m, pop.AbsolutePosition, pop.AbsoluteSize) then
                            closePop()
                        end
                    end)

                    refresh()
                    return obj
                end

                function G:AddKeybind(o)
                    local key = o.Default
                    local r = row(20)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -75, 1, 0), Parent = r })
                    local b = New("TextButton", {
                        Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -70, 0, 0), BackgroundColor3 = Theme.FrameInactive,
                        AutoButtonColor = false, Text = key and key.Name or "None", Font = Theme.Font, TextSize = 12,
                        TextColor3 = Theme.TextDisabled, Parent = r,
                    }, { Corner(3), Stroke() })
                    local listening = false

                    b.MouseButton1Click:Connect(function()
                        listening = true
                        b.Text = "..."
                        Tween(b, .15, { BackgroundColor3 = Theme.FrameActive })
                    end)

                    UserInputService.InputBegan:Connect(function(i, gp)
                        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            if i.KeyCode == Enum.KeyCode.Escape then
                                key = nil
                            else
                                key = i.KeyCode
                            end
                            b.Text = key and key.Name or "None"
                            Tween(b, .2, { BackgroundColor3 = Theme.FrameInactive })
                            flag(o.Flag, key)
                        elseif not gp and key and i.KeyCode == key and o.Callback then
                            task.spawn(o.Callback, key)
                        end
                    end)

                    flag(o.Flag, key)
                    return { Get = function() return key end }
                end

                function G:AddButton(o)
                    if type(o) == "string" then o = { Name = o } end
                    local r = row(25)
                    local b = New("TextButton", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, AutoButtonColor = false,
                        Text = o.Name, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled, Parent = r,
                    }, { Corner(4), Stroke() })
                    b.MouseEnter:Connect(function()
                        Tween(b, .15, { BackgroundColor3 = Theme.ButtonHovered })
                        b.TextColor3 = Theme.Text
                    end)
                    b.MouseLeave:Connect(function()
                        Tween(b, .15, { BackgroundColor3 = Theme.Button })
                        b.TextColor3 = Theme.TextDisabled
                    end)
                    b.MouseButton1Down:Connect(function()
                        Tween(b, .1, { BackgroundColor3 = Theme.ButtonActive })
                        Ripple(b, Theme.Accent)
                    end)
                    b.MouseButton1Up:Connect(function()
                        Tween(b, .1, { BackgroundColor3 = Theme.ButtonHovered })
                    end)
                    b.MouseButton1Click:Connect(function()
                        if o.Callback then task.spawn(o.Callback) end
                    end)
                    return b
                end

                function G:AddSeparator()
                    local r = row(1)
                    r.BackgroundColor3 = Theme.Border
                    r.BackgroundTransparency = 0.94
                    r.BorderSizePixel = 0
                end

                function G:AddLabel(text, color)
                    local r = row(14)
                    return Label({ Text = text, TextColor3 = color or Theme.TextDisabled, Size = UDim2.fromScale(1, 1), Parent = r })
                end

                function G:AddParagraph(text, color)
                    n += 1
                    local r = New("Frame", {
                        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1, LayoutOrder = n, Parent = list,
                    })
                    table.insert(G._rows, r)
                    G._h += 46
                    applyHeight()
                    return Label({
                        Text = text, TextWrapped = true, TextColor3 = color or Theme.TextDisabled,
                        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        TextSize = 11, Parent = r,
                    })
                end

                return G
            end

            table.insert(Tab.Subtabs, Sub)
            layoutSubs()
            if Window.CurrentTab == Tab and not Tab.Current then Sub:Select() end
            return Sub
        end

        function Tab:AddGroup(...)
            Tab._default = Tab._default or Tab:AddSubtab("General")
            return Tab._default:AddGroup(...)
        end

        table.insert(Window.Tabs, Tab)
        if not Window.CurrentTab then Tab:Select() end
        return Tab
    end

    function Window:Destroy()
        blur:Destroy()
        gui:Destroy()
    end

    return Window
end

--============================================================
-- LOGICA
--============================================================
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

local function initTeams()
    for _, name in ipairs(teamNames()) do
        if HB.teams[name] == nil then
            HB.teams[name] = (LP.Team == nil or name ~= LP.Team.Name)
        end
    end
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
    part.Color = HB.color
    part.Shape = Enum.PartType[HB.shape]
    part.Size = Vector3.new(HB.size, HB.size, HB.size)
    part.Transparency = 1

    local weld = Instance.new("Weld")
    weld.Part0 = anchor
    weld.Part1 = part
    weld.C0 = CFrame.new(0, HB.offsetY, 0)
    weld.Parent = part

    part.Parent = c
    hbParts[plr] = part
    Tween(part, .3, { Transparency = HB.transparency })
end

local function canTarget(plr)
    if not plr.Character then return false end
    if not scalePartOf(plr.Character) then return false end
    if not teamAllowed(plr) then return false end
    local h = plr.Character:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    if HB.onlyAlive and h.Health <= 0 then return false end
    if HB.skipSit and h.Sit then return false end
    return true
end

local function applyToPlayer(plr)
    local c = plr.Character
    if not c then
        destroyHitbox(plr)
        restore(plr)
        return
    end

    local h = c:FindFirstChildOfClass("Humanoid")
    if HB.skipSit and h and h.Sit then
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
        if not box or not box.Parent or box.Parent ~= c then
            makeBox(plr)
        else
            local wantSize = Vector3.new(s, s, s)
            if box.Size ~= wantSize then box.Size = wantSize end
            box.Color = HB.color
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
        if canTarget(plr) then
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
        if HB.enabled and HB.autoNew then refreshHitboxes() end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(plr)
    restore(plr)
    destroyHitbox(plr)
    local o = espObjs[plr]
    if o then
        pcall(function() o.bg:Destroy() end)
        pcall(function() o.highlight:Destroy() end)
        espObjs[plr] = nil
    end
end)

-- ============================ ESP ============================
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

local aimedPlayer = nil

task.spawn(function()
    while true do
        task.wait(0.15)
        aimedPlayer = nil
        if ESP.enabled and ESP.aimedBoost then
            local cam = workspace.CurrentCamera
            local ray = Ray.new(cam.CFrame.Position, cam.CFrame.LookVector * ESP.maxDist)
            local hit = workspace:FindPartOnRayWithIgnoreList(ray, { LP.Character })
            local model = hit and hit:FindFirstAncestorOfClass("Model")
            if model then
                local plr = Players:GetPlayerFromCharacter(model)
                if plr then aimedPlayer = plr end
            end
        end
    end
end)

local function colFor(o, key)
    if ESP.teamColor then
        local tc = o.plr.Team and o.plr.Team.TeamColor.Color
        if tc then return tc end
    end
    return ESP[key]
end

local function styleESP(o, dist)
    local fadeA = 1
    if ESP.fade then
        fadeA = math.clamp(1 - (dist / math.max(ESP.maxDist, 1)), 0.12, 1)
    end
    local pulse = 0
    if ESP.pulse then
        pulse = (math.sin(os.clock() * ESP.pulseSpeed * 4) + 1) / 2 * 0.18
    end
    local aimed = ESP.aimedBoost and aimedPlayer == o.plr

    local base = colFor(o, "color")
    local fillT = math.clamp((1 - ESP.hlFill) + (1 - fadeA) - pulse, 0, 1)

    o.highlight.FillColor = base
    o.highlight.OutlineColor = base
    o.highlight.FillTransparency = fillT
    if ESP.hlOutline or aimed then
        o.highlight.OutlineTransparency = math.clamp(1 - fadeA - (aimed and 0.5 or 0), 0, 1)
    else
        o.highlight.OutlineTransparency = 1
    end

    local dotSize = ESP.dotSize
    if ESP.dotPulse then
        dotSize = dotSize + math.floor((math.sin(os.clock() * 5) + 1) / 2 * 3)
    end
    o.dot.Size = UDim2.fromOffset(dotSize, dotSize)
    o.dot.Position = UDim2.new(0.5, -dotSize / 2, 0, -10 - (dotSize - 7) / 2)
    o.dot.BackgroundColor3 = colFor(o, "dotColor")
    o.dot.BackgroundTransparency = 1 - fadeA
    o.dot.Visible = ESP.showDot

    o.arrow.TextColor3 = ESP.arrowColor
    o.arrow.TextSize = ESP.arrowSize
    o.arrow.TextTransparency = 1 - fadeA
    o.arrow.Visible = ESP.showArrow

    local teamCol = (o.plr.Team and o.plr.Team.TeamColor.Color) or Color3.new(1, 1, 1)
    if ESP.teamColorText then
        o.team.TextColor3 = teamCol
    else
        o.team.TextColor3 = colFor(o, "nameColor")
    end
    o.team.TextSize = math.max(ESP.textSize - 4, 8)
    o.team.TextTransparency = 1 - fadeA
    o.team.Visible = ESP.showTeam

    o.name.TextColor3 = colFor(o, "nameColor")
    o.name.TextSize = ESP.textSize
    o.name.TextTransparency = 1 - fadeA
    o.name.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    if ESP.nameBg then
        o.name.BackgroundTransparency = math.clamp(0.55 + (1 - fadeA), 0, 1)
    else
        o.name.BackgroundTransparency = 1
    end
    o.name.Visible = ESP.showName

    o.dist.TextColor3 = colFor(o, "distColor")
    o.dist.TextSize = math.max(ESP.textSize - 3, 9)
    o.dist.TextTransparency = 1 - fadeA
    o.dist.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.dist.Visible = ESP.showDist

    o.hpBg.Visible = ESP.showHealth
    o.hpFg.Visible = ESP.showHealth
    o.hpBg.BackgroundTransparency = math.clamp(0.35 + (1 - fadeA), 0, 1)
    o.hpFg.BackgroundColor3 = Color3.new(1, 1, 1)
    o.hpFg.BackgroundTransparency = 1 - fadeA
    o.hpBg.Size = UDim2.new(0, ESP.healthWidth, 1, 0)
    o.hpGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, colFor(o, "hpColor2")),
        ColorSequenceKeypoint.new(1, colFor(o, "hpColor")),
    })
    o.hpGrad.Enabled = ESP.hpGradient

    o.hpText.TextColor3 = colFor(o, "hpColor")
    o.hpText.TextSize = math.max(ESP.textSize - 4, 8)
    o.hpText.TextTransparency = 1 - fadeA
    o.hpText.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.hpText.Visible = ESP.showHealthText

    o.box.Visible = ESP.showBox
    o.box.BackgroundColor3 = base
    if ESP.boxFill then
        o.box.BackgroundTransparency = math.clamp(ESP.boxFillTransparency + (1 - fadeA) - pulse, 0, 1)
    else
        o.box.BackgroundTransparency = 1
    end

    o.stroke.Color = base
    if aimed then
        o.stroke.Thickness = ESP.boxThickness + 1
    else
        o.stroke.Thickness = ESP.boxThickness
    end
    o.stroke.Transparency = 1 - fadeA
    o.stroke.Enabled = ESP.showBox and ESP.boxStyle == "Completo"

    for _, f in ipairs(o.corners) do
        f.BackgroundColor3 = base
        f.BackgroundTransparency = 1 - fadeA
        f.Visible = ESP.showBox and ESP.boxStyle == "Esquinas"
    end

    for i, f in ipairs(o.corners) do
        if i % 2 == 1 then
            f.Size = UDim2.new(0, ESP.cornerLen, 0, ESP.boxThickness + 1)
            if i <= 4 then
                f.Position = UDim2.new(0, 0, 0, 0)
            else
                f.Position = UDim2.new(1, -ESP.cornerLen, 1, -(ESP.boxThickness + 1))
            end
        else
            f.Size = UDim2.new(0, ESP.boxThickness + 1, 0, ESP.cornerLen)
            if i == 2 then
                f.Position = UDim2.new(0, 0, 0, 0)
            elseif i == 4 then
                f.Position = UDim2.new(1, -(ESP.boxThickness + 1), 0, 0)
            elseif i == 6 then
                f.Position = UDim2.new(0, 0, 1, -ESP.cornerLen)
            else
                f.Position = UDim2.new(1, -(ESP.boxThickness + 1), 1, -ESP.cornerLen)
            end
        end
    end

    o.bg.Size = UDim2.fromOffset(ESP.boxW, ESP.boxH)
end

local function newESP(plr)
    if plr == LP or espObjs[plr] then return end
    local c = plr.Character
    if not c then return end
    local head = c:FindFirstChild("Head")
    if not head then return end

    local o = { plr = plr }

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
    bg.Size = UDim2.fromOffset(ESP.boxW, ESP.boxH)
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
    for i = 1, 8 do
        local f = Instance.new("Frame")
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.BorderSizePixel = 0
        f.ZIndex = 2
        f.Visible = false
        f.Parent = box
        o.corners[i] = f
    end

    local arrow = Instance.new("TextLabel")
    arrow.BackgroundTransparency = 1
    arrow.AnchorPoint = Vector2.new(0.5, 1)
    arrow.Position = UDim2.new(0.5, 0, 0, -18)
    arrow.Size = UDim2.new(0, 30, 0, 18)
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 16
    arrow.Text = "v"
    arrow.ZIndex = 3
    arrow.Visible = false
    arrow.Parent = bg
    o.arrow = arrow

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(7, 7)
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
    nameLbl.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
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
    hpFg.BackgroundColor3 = Color3.new(1, 1, 1)
    hpFg.BorderSizePixel = 0
    hpFg.ZIndex = 4
    hpFg.Parent = hpBg
    o.hpFg = hpFg

    o.hpGrad = Instance.new("UIGradient")
    o.hpGrad.Rotation = 90
    o.hpGrad.Parent = hpFg

    espObjs[plr] = o
    styleESP(o, 0)
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if ESP.enabled then
            local cam = workspace.CurrentCamera
            local targets = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                local c = plr.Character
                local head = c and c:FindFirstChild("Head")
                local root = c and c:FindFirstChild("HumanoidRootPart")
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if c and head and root and h and h.Health > 0 and teamAllowed(plr) then
                    local dist = (root.Position - cam.CFrame.Position).Magnitude
                    if dist <= ESP.maxDist then
                        local o = espObjs[plr]
                        if not o then o = newESP(plr) end
                        if o then
                            targets[#targets + 1] = { plr = plr, o = o, dist = dist }
                        end
                    end
                end
            end
            table.sort(targets, function(a, b) return a.dist < b.dist end)

            for i, t in ipairs(targets) do
                local o = t.o
                local over = ESP.limit > 0 and i > ESP.limit
                o.bg.Enabled = not over
                o.highlight.Enabled = (not over) and ESP.highlight
                if not over then
                    local unit = " studs"
                    if ESP.distUnit == "m" then unit = "m" end
                    o.dist.Text = math.floor(t.dist) .. unit
                    o.team.Text = t.plr.Team and t.plr.Team.Name or ""
                    local h = t.plr.Character and t.plr.Character:FindFirstChildOfClass("Humanoid")
                    if h then
                        local ratio = math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1)
                        o.hpFg.Size = UDim2.new(1, 0, ratio, 0)
                        o.hpFg.Position = UDim2.new(0, 0, 1 - ratio, 0)
                        if ESP.showHpPct then
                            o.hpText.Text = math.floor(ratio * 100) .. "%"
                        else
                            o.hpText.Text = math.ceil(h.Health) .. " hp"
                        end
                    end
                    styleESP(o, t.dist)
                end
            end

            for plr, o in pairs(espObjs) do
                if not plr.Character or not plr.Character:FindFirstChild("Head") then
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

--============================================================
-- WINDOW
--============================================================
local Window = Library:CreateWindow({
    Title = "PRISON LIFE",
    User  = LP.Name,
    Till  = "xionyx_12",
})
local Notify = Window.Notify

--========================= HUD ============================
local hud = New("Frame", {
    Size = UDim2.fromOffset(150, 34),
    Position = UDim2.new(0, 12, 0, 12),
    BackgroundColor3 = Theme.FrameActive,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    Parent = Window.Gui,
}, { Corner(6), Stroke(Theme.Accent, 0.5) })

local hudGrad = New("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 220, 255)),
        ColorSequenceKeypoint.new(1, Theme.Accent),
    }),
    Parent = hud,
})

task.spawn(function()
    while hud.Parent do
        task.wait(0.03)
        hudGrad.Offset = Vector2.new((os.clock() * 0.25) % 2 - 1, 0)
    end
end)

local hudTitle = Label({ Text = "XIONYX", Font = Theme.FontBold, TextSize = 10, TextColor3 = Theme.Accent,
    Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(134, 12), Parent = hud })
local hudInfo = Label({ Text = "", TextSize = 10, TextColor3 = Theme.TextDisabled,
    Position = UDim2.fromOffset(8, 17), Size = UDim2.fromOffset(134, 12), Parent = hud })

do
    local hd = false
    local hs = nil
    local hp = nil
    hud.InputBegan:Connect(function(i)
        if isPtr(i) then
            hd = true
            hs = i.Position
            hp = hud.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if hd and isMove(i) then
            local d = i.Position - hs
            hud.Position = UDim2.new(hp.X.Scale, hp.X.Offset + d.X, hp.Y.Scale, hp.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if isPtr(i) then hd = false end
    end)
end

task.spawn(function()
    local frames = 0
    local last = os.clock()
    RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - last >= 1 then
            local acc = frames / (now - last)
            frames = 0
            last = now
            local ping = 0
            pcall(function()
                ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            hudInfo.Text = string.format("%d fps / %d ping / %d jug", math.floor(acc), ping, #Players:GetPlayers())
        end
    end)
end)

--========================= PESTAÑAS =========================
Window:AddCategory("COMBATE")
local TabHB  = Window:AddTab("HITBOX", Icons.crosshairs)
Window:AddCategory("VISUAL")
local TabESP = Window:AddTab("ESP", Icons.user)
Window:AddCategory("EXTRA")
local TabInfo = Window:AddTab("INFO", Icons.code)

local function toggleHitbox(v, quiet)
    HB.enabled = v
    if v then
        refreshHitboxes()
        if not quiet then Notify("HITBOX", "activada", Color3.fromRGB(255, 120, 120)) end
    else
        clearAllHitboxes()
        if not quiet then Notify("HITBOX", "desactivada", Color3.fromRGB(160, 166, 178)) end
    end
end

local function toggleESP(v, quiet)
    ESP.enabled = v
    if v then
        for _, p in ipairs(Players:GetPlayers()) do newESP(p) end
        if not quiet then Notify("ESP", "activado", Color3.fromRGB(0, 220, 150)) end
    else
        clearESP()
        if not quiet then Notify("ESP", "desactivado", Color3.fromRGB(160, 166, 178)) end
    end
end

--========================= HITBOX =========================
local SubHB = TabHB:AddSubtab("General")

local hbToggle
local gHB = SubHB:AddGroup("Hitbox", Icons.dagger, "Left", 250)
hbToggle = gHB:AddCheckbox({ Name = "Activar hitbox", Default = false, Callback = function(v) toggleHitbox(v) end })
gHB:AddSlider({ Name = "Tamaño", Min = 2, Max = 14, Default = 4, Callback = function(v)
    HB.size = v
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddDropdown({ Name = "Forma", Items = { "Block", "Ball", "Cylinder" }, Callback = function(v)
    HB.shape = v
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddSlider({ Name = "Transparencia", Min = 0, Max = 1, Default = 0.6, Decimals = 2, Callback = function(v)
    HB.transparency = v
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddSlider({ Name = "Altura", Min = -3, Max = 3, Default = 0, Decimals = 1, Callback = function(v)
    HB.offsetY = v
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddColorPicker({ Name = "Color de caja", Default = HB.color, Callback = function(c)
    HB.color = c
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddCheckbox({ Name = "Visualizar caja", Default = false, Callback = function(v)
    HB.show = v
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddKeybind({ Name = "Tecla de hitbox", Default = Enum.KeyCode.V, Callback = function()
    toggleHitbox(not HB.enabled)
    if hbToggle then hbToggle:Set(HB.enabled) end
end })

local gHBx = SubHB:AddGroup("Extras", Icons.axe, "Left", 150)
gHBx:AddCheckbox({ Name = "Solo vivos", Default = true, Callback = function(v)
    HB.onlyAlive = v
    if HB.enabled then refreshHitboxes() end
end })
gHBx:AddCheckbox({ Name = "Ignorar sentados", Default = true, Callback = function(v)
    HB.skipSit = v
    if HB.enabled then refreshHitboxes() end
end })
gHBx:AddCheckbox({ Name = "Aplicar a nuevos", Default = true, Callback = function(v) HB.autoNew = v end })
gHBx:AddButton({ Name = "Restaurar todo", Callback = function()
    clearAllHitboxes()
    HB.enabled = false
    if hbToggle then hbToggle:Set(false) end
    Notify("HITBOX", "tamaños restaurados", Color3.fromRGB(160, 166, 178))
end })

local gTeam = SubHB:AddGroup("Equipos", Icons.user, "Right", 300)

local function rebuildTeams()
    for _, ch in ipairs(gTeam.List:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    gTeam._h = 0
    initTeams()
    local list = teamNames()
    if #list == 0 then
        gTeam:AddLabel("cargando equipos...", Color3.fromRGB(255, 130, 130))
        return
    end
    for _, name in ipairs(list) do
        gTeam:AddCheckbox({
            Name = name,
            Default = HB.teams[name] ~= false,
            Callback = function(v)
                HB.teams[name] = v
                if HB.enabled then refreshHitboxes() end
            end,
        })
    end
    if SubHB.Refresh then SubHB.Refresh() end
end

gTeam:AddButton({ Name = "Recargar equipos", Callback = function()
    initTeams()
    rebuildTeams()
    if HB.enabled then refreshHitboxes() end
    Notify("EQUIPOS", "lista recargada", Theme.Accent)
end })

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

local gUtil = SubHB:AddGroup("Utilidades", Icons.hammer, "Right", 190)
gUtil:AddButton({ Name = "Volverse criminal (TP)", Callback = function()
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(CRIM_POS)
    Notify("TP", "punto de escape", Color3.fromRGB(90, 160, 255))
end })

local tpList = gUtil:AddDropdown({ Name = "TP a jugador", Items = { "-" }, Callback = function() end })

gUtil:AddButton({ Name = "Ir al jugador elegido", Callback = function()
    local name = tpList:Get()
    local target = name and Players:FindFirstChild(name)
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not target or not root then return end
    local tr = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if tr then
        root.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
        Notify("TP", "a " .. target.Name, Color3.fromRGB(90, 160, 255))
    end
end })

gUtil:AddButton({ Name = "Reaparecer", Callback = function()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then h.Health = 0 end
end })

task.spawn(function()
    while task.wait(3) do
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then list[#list + 1] = p.Name end
        end
        if #list == 0 then list[1] = "-" end
        pcall(function() tpList:Refresh(list) end)
    end
end)

--========================= ESP =========================
local SubESP  = TabESP:AddSubtab("General")
local SubESP2 = TabESP:AddSubtab("Datos")
local SubESP3 = TabESP:AddSubtab("Caja")
local SubESP4 = TabESP:AddSubtab("Rendimiento")

local espToggle
local gESP = SubESP:AddGroup("General", Icons.ghost, "Left", 240)
espToggle = gESP:AddCheckbox({ Name = "Activar ESP", Default = false, Callback = function(v) toggleESP(v) end })
gESP:AddColorPicker({ Name = "Color", Default = ESP.color, Callback = function(c) ESP.color = c end })
gESP:AddCheckbox({ Name = "Color por equipo", Default = false, Callback = function(v) ESP.teamColor = v end })
gESP:AddCheckbox({ Name = "Brillo", Default = true, Callback = function(v) ESP.highlight = v end })
gESP:AddSlider({ Name = "Relleno brillo", Min = 0, Max = 1, Default = 0.35, Decimals = 2, Callback = function(v) ESP.hlFill = v end })
gESP:AddCheckbox({ Name = "Contorno brillo", Default = true, Callback = function(v) ESP.hlOutline = v end })
gESP:AddCheckbox({ Name = "Pulso", Default = false, Callback = function(v) ESP.pulse = v end })
gESP:AddSlider({ Name = "Velocidad pulso", Min = 0.2, Max = 3, Default = 1, Decimals = 1, Callback = function(v) ESP.pulseSpeed = v end })
gESP:AddCheckbox({ Name = "Resaltar apuntado", Default = false, Callback = function(v) ESP.aimedBoost = v end })

local gPreset = SubESP:AddGroup("Presets", Icons.crown, "Right", 190)
local refs = {}

local function applyPreset(kind)
    local function s(ref, v)
        if ref then ref:Set(v) end
    end
    if kind == "limpio" then
        s(gESP.highlight, true)
        s(gESP.hlFill, 0.28)
        s(gESP.hlOutline, true)
        s(refs.showName, true)
        s(refs.showDist, false)
        s(refs.showHealth, false)
        s(refs.showHealthText, false)
        s(refs.showBox, false)
        s(refs.showDot, true)
        s(refs.showTeam, false)
        s(refs.fade, true)
        s(gESP.pulse, false)
    elseif kind == "medio" then
        s(gESP.highlight, true)
        s(gESP.hlFill, 0.35)
        s(gESP.hlOutline, true)
        s(refs.showName, true)
        s(refs.showDist, true)
        s(refs.showHealth, true)
        s(refs.showHealthText, false)
        s(refs.showBox, false)
        s(refs.showDot, false)
        s(refs.showTeam, false)
        s(refs.fade, true)
        s(gESP.pulse, false)
    elseif kind == "completo" then
        s(gESP.highlight, true)
        s(gESP.hlFill, 0.42)
        s(gESP.hlOutline, true)
        s(refs.showName, true)
        s(refs.showDist, true)
        s(refs.showHealth, true)
        s(refs.showHealthText, true)
        s(refs.showBox, true)
        s(refs.boxStyle, "Completo")
        s(refs.showDot, false)
        s(refs.showTeam, true)
        s(refs.fade, false)
        s(gESP.pulse, true)
    end
    Notify("PRESET", kind, Theme.Accent)
end

gPreset:AddButton({ Name = "Limpio", Callback = function() applyPreset("limpio") end })
gPreset:AddButton({ Name = "Medio", Callback = function() applyPreset("medio") end })
gPreset:AddButton({ Name = "Completo", Callback = function() applyPreset("completo") end })
gPreset:AddKeybind({ Name = "Tecla de ESP", Default = Enum.KeyCode.B, Callback = function()
    toggleESP(not ESP.enabled)
    if espToggle then espToggle:Set(ESP.enabled) end
end })

local gName = SubESP2:AddGroup("Nombre y equipo", Icons.user, "Left", 175)
refs.showName = gName:AddCheckbox({ Name = "Mostrar nombre", Default = true, Callback = function(v) ESP.showName = v end })
refs.nameColor = gName:AddColorPicker({ Name = "Color nombre", Default = ESP.nameColor, Callback = function(c) ESP.nameColor = c end })
gName:AddCheckbox({ Name = "Fondo del nombre", Default = false, Callback = function(v) ESP.nameBg = v end })
refs.showTeam = gName:AddCheckbox({ Name = "Mostrar equipo", Default = false, Callback = function(v) ESP.showTeam = v end })
gName:AddCheckbox({ Name = "Equipo con su color", Default = false, Callback = function(v) ESP.teamColorText = v end })

local gDist = SubESP2:AddGroup("Distancia", Icons.feather, "Left", 120)
refs.showDist = gDist:AddCheckbox({ Name = "Mostrar distancia", Default = true, Callback = function(v) ESP.showDist = v end })
refs.distColor = gDist:AddColorPicker({ Name = "Color distancia", Default = ESP.distColor, Callback = function(c) ESP.distColor = c end })
refs.distUnit = gDist:AddDropdown({ Name = "Unidad", Items = { "m", "studs" }, Callback = function(v) ESP.distUnit = v end })

local gHp = SubESP2:AddGroup("Vida", Icons.ad, "Right", 260)
refs.showHealth = gHp:AddCheckbox({ Name = "Barra de vida", Default = true, Callback = function(v) ESP.showHealth = v end })
refs.hpColor = gHp:AddColorPicker({ Name = "Color de barra", Default = ESP.hpColor, Callback = function(c) ESP.hpColor = c end })
gHp:AddColorPicker({ Name = "Color degradado", Default = ESP.hpColor2, Callback = function(c) ESP.hpColor2 = c end })
gHp:AddCheckbox({ Name = "Degradado", Default = true, Callback = function(v) ESP.hpGradient = v end })
refs.healthWidth = gHp:AddSlider({ Name = "Ancho de barra", Min = 1, Max = 8, Default = 3, Callback = function(v) ESP.healthWidth = v end })
refs.showHealthText = gHp:AddCheckbox({ Name = "Texto de vida", Default = false, Callback = function(v) ESP.showHealthText = v end })
gHp:AddCheckbox({ Name = "Mostrar en %", Default = false, Callback = function(v) ESP.showHpPct = v end })

local gDot = SubESP2:AddGroup("Marcas", Icons.dagger, "Right", 190)
refs.showDot = gDot:AddCheckbox({ Name = "Punto en la cabeza", Default = false, Callback = function(v) ESP.showDot = v end })
refs.dotColor = gDot:AddColorPicker({ Name = "Color del punto", Default = ESP.dotColor, Callback = function(c) ESP.dotColor = c end })
gDot:AddSlider({ Name = "Tamaño del punto", Min = 4, Max = 16, Default = 7, Callback = function(v) ESP.dotSize = v end })
gDot:AddCheckbox({ Name = "Punto con pulso", Default = true, Callback = function(v) ESP.dotPulse = v end })
gDot:AddCheckbox({ Name = "Flecha arriba", Default = false, Callback = function(v) ESP.showArrow = v end })
gDot:AddColorPicker({ Name = "Color de flecha", Default = ESP.arrowColor, Callback = function(c) ESP.arrowColor = c end })
gDot:AddSlider({ Name = "Tamaño de flecha", Min = 10, Max = 30, Default = 16, Callback = function(v) ESP.arrowSize = v end })

local gBox = SubESP3:AddGroup("Caja", Icons.pallet, "Left", 300)
refs.showBox = gBox:AddCheckbox({ Name = "Mostrar caja", Default = false, Callback = function(v) ESP.showBox = v end })
refs.boxStyle = gBox:AddDropdown({ Name = "Estilo", Items = { "Completo", "Esquinas" }, Callback = function(v) ESP.boxStyle = v end })
gBox:AddSlider({ Name = "Grosor", Min = 1, Max = 4, Default = 1, Callback = function(v) ESP.boxThickness = v end })
gBox:AddCheckbox({ Name = "Relleno", Default = false, Callback = function(v) ESP.boxFill = v end })
gBox:AddSlider({ Name = "Transp. relleno", Min = 0, Max = 1, Default = 0.85, Decimals = 2, Callback = function(v) ESP.boxFillTransparency = v end })
refs.boxW = gBox:AddSlider({ Name = "Ancho", Min = 40, Max = 160, Default = 80, Callback = function(v) ESP.boxW = v end })
gBox:AddSlider({ Name = "Alto", Min = 40, Max = 140, Default = 62, Callback = function(v) ESP.boxH = v end })
gBox:AddSlider({ Name = "Largo esquina", Min = 4, Max = 30, Default = 12, Callback = function(v) ESP.cornerLen = v end })
gBox:AddColorPicker({ Name = "Color de caja", Default = ESP.color, Callback = function(c) ESP.color = c end })

local gText = SubESP3:AddGroup("Texto", Icons.code, "Right", 160)
refs.textSize = gText:AddSlider({ Name = "Tamaño", Min = 10, Max = 22, Default = 14, Callback = function(v) ESP.textSize = v end })
gText:AddSlider({ Name = "Contorno", Min = 0, Max = 1, Default = 0.4, Decimals = 2, Callback = function(v) ESP.textStroke = v end })

local gRange = SubESP4:AddGroup("Alcance", Icons.feather, "Left", 160)
gRange:AddSlider({ Name = "Distancia máx.", Min = 50, Max = 2000, Default = 500, Suffix = "m", Callback = function(v) ESP.maxDist = v end })
refs.fade = gRange:AddCheckbox({ Name = "Desvanecer con distancia", Default = false, Callback = function(v) ESP.fade = v end })

local gPerf = SubESP4:AddGroup("Rendimiento", Icons.hammer, "Right", 160)
gPerf:AddSlider({ Name = "Límite de objetivos", Min = 0, Max = 30, Default = 0, Callback = function(v) ESP.limit = v end })
gPerf:AddLabel("0 = sin límite")
gPerf:AddCheckbox({ Name = "Watermark", Default = true, Callback = function(v)
    ESP.watermark = v
    hud.Visible = v
end })
gPerf:AddButton({ Name = "Cerrar menú", Callback = function()
    Window.SetVisible(false)
end })

--========================= INFO =========================
local SubInfo = TabInfo:AddSubtab("Info")

local gCredit = SubInfo:AddGroup("Creador", Icons.crown, "Left", 120)
gCredit:AddLabel("script made by: xionyx_12", Theme.Accent)
gCredit:AddLabel("(en tiktok / on tiktok)")
gCredit:AddLabel("Prison Life · v30")

local gKeys = SubInfo:AddGroup("Teclas", Icons.code, "Left", 110)
gKeys:AddLabel("Insert: abrir / cerrar menú")
gKeys:AddLabel("V: hitbox on / off")
gKeys:AddLabel("B: ESP on / off")

local gHelp = SubInfo:AddGroup("Cómo se usa", Icons.feather, "Left", 240)
gHelp:AddParagraph("HITBOX: activá el expander y elegí los equipos donde querés que aplique.")
gHelp:AddParagraph("ESP: activalo, elegí un preset y ajustá en Datos y Caja.")
gHelp:AddParagraph("El botón flotante abre y cierra el menú, y se puede arrastrar.")
gHelp:AddParagraph("Para bajar en la página, arrastrá el dedo sobre el contenido.")

local gNote = SubInfo:AddGroup("Notas", Icons.ad, "Right", 240)
gNote:AddParagraph("A los presos tranquilos no les entra daño aunque la caja los marque: es del juego, no del script.")
gNote:AddParagraph("Si un jugador está sentado en un auto la hitbox se pausa para no romper el asiento, y vuelve al bajarse.")
gNote:AddParagraph("La caja visual es solo referencia, el daño lo da el hitbox real.")

local gCred2 = SubInfo:AddGroup("Créditos", Icons.save, "Right", 90)
gCred2:AddParagraph("Hecho por xionyx_12 en TikTok. Si lo ves publicado por otra cuenta, es copia.")

initTeams()
rebuildTeams()
TabHB:Select()
Notify("XIONYX HUB", "cargado · " .. #teamNames() .. " equipos", Theme.Accent)
print("[HB] listo")
