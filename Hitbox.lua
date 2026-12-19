--[[
    PRISON LIFE - HITBOX EXPANDER + ESP + UTILIDADES
    UI: NeverloseUI (library de Barlas, discord 5nqs)
    script made by: xionyx_12 (en tiktok / on tiktok)
]]

local Players          = game:GetService("Players")
local Teams            = game:GetService("Teams")
local RunService       = game:GetService("RunService")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local VirtualUser      = game:GetService("VirtualUser")
local LP               = Players.LocalPlayer

for _, p in ipairs(workspace:GetChildren()) do
    if p.Name:match("^HB_") then pcall(function() p:Destroy() end) end
end

local CRIM_POS = Vector3.new(-980.89, 94.13, 1893.62)

local HB = {
    enabled = false,
    size = 4,
    transparency = 0.6,
    shape = "Block",
    color = Color3.fromRGB(255, 60, 60),
    show = false,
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
    showTeam = false,
    showDist = true,
    distColor = Color3.fromRGB(255, 255, 255),
    distUnit = "m",
    showHealth = true,
    hpColor = Color3.fromRGB(60, 255, 90),
    healthWidth = 3,
    showHealthText = false,
    showDot = false,
    dotColor = Color3.fromRGB(0, 220, 150),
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

local AIM = {
    enabled = false,
    part = "Head",
    fov = 120,
    maxDist = 400,
    smooth = 8,
    teamCheck = true,
    onlyGun = false,
    circle = true,
    wallCheck = false,
    autoFire = false,
}

local SILENT = {
    enabled = false,
    part = "Torso",
    fov = 90,
    maxDist = 500,
    teamCheck = true,
    visible = false,
    circle = true,
}

local WALLBANG = {
    enabled = false,
    fov = 40,
    maxDist = 500,
}

local RAPID = {
    enabled = false,
    count = 3,
    step = 0.03,
}

local STATS = { enabled = false }

local MOVE = {
    speed = false,
    speedVal = 40,
    jump = false,
    jumpVal = 80,
    fly = false,
    flySpeed = 60,
    flyMove = true,
    noclip = false,
    noclipFloat = false,
    antiFall = false,
    infJump = false,
    gravity = false,
    gravityVal = 196.2,
}

local VIS = {
    fullbright = false,
    brightness = nil,
    clock = nil,
    fog = false,
    fov = nil,
}

local tog = {}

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

local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Font" and typeof(v) == "Font" then
            o.FontFace = v
        elseif k ~= "Parent" then
            o[k] = v
        end
    end
    if children then
        if typeof(children) == "Instance" then
            children.Parent = o
        else
            for _, c in ipairs(children) do
                if c then c.Parent = o end
            end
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

local function Tween(obj, t, props, style)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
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
    Tween(blur, 0.4, { Size = cfg.Blur or 12 })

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
    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local s = math.min(vp.X / 740, vp.Y / 560)
        uiScale.Scale = math.clamp(s, 0.40, 1)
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
        Size = UDim2.fromOffset(150, 376), Position = UDim2.fromOffset(10, 70),
        BackgroundTransparency = 1, Parent = main,
    }, { New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local order = 0
    local function nextOrder() order += 1 return order end

    local saveBtn = New("TextButton", {
        Size = UDim2.fromOffset(100, 25), Position = UDim2.fromOffset(190, 20),
        BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "", Parent = main,
    }, { Corner(4), Stroke() })
    local saveIcon = Icon(Icons.save, 12, Theme.TextDisabled, { Position = UDim2.fromOffset(24, 6), Parent = saveBtn })
    local saveTxt = Label({ Text = "Save", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(50, 25), Position = UDim2.fromOffset(42, 0), Parent = saveBtn })
    saveBtn.MouseEnter:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.ButtonHovered }); saveTxt.TextColor3 = Theme.Text; saveIcon.ImageColor3 = Theme.Text end)
    saveBtn.MouseLeave:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.Button }); saveTxt.TextColor3 = Theme.TextDisabled; saveIcon.ImageColor3 = Theme.TextDisabled end)
    saveBtn.MouseButton1Click:Connect(function() if cfg.OnSave then cfg.OnSave(Library.Flags) end end)

    local closeBtn = New("TextButton", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -34, 0, 18),
        BackgroundColor3 = Theme.Button, Text = "×", Font = Theme.FontBold, TextSize = 16,
        TextColor3 = Theme.TextDisabled, AutoButtonColor = false, Parent = main,
    }, { Corner(4), Stroke() })

    local subHolder = New("Frame", { Size = UDim2.fromOffset(240, 25), Position = UDim2.fromOffset(300, 20), BackgroundTransparency = 1, Parent = main })

    local pageHolder = New("Frame", {
        Size = UDim2.fromOffset(490, 404), Position = UDim2.fromOffset(185, 81),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
    })
    local fade = New("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = pageHolder })

    local function animatePage()
        fade.GroupTransparency = 1
        pageHolder.Position = UDim2.fromOffset(185, 81)
        Tween(fade, 0.35, { GroupTransparency = 0 })
        Tween(pageHolder, 0.35, { Position = UDim2.fromOffset(185, 76) })
    end
    Window.Animate = animatePage

    local function stagger(page)
        if not page then return end
        local i = 0
        for _, holder in ipairs(page:GetChildren()) do
            if holder:IsA("Frame") then
                local box = holder:FindFirstChild("GroupBox")
                if box then
                    i += 1
                    box.BackgroundTransparency = 0.9
                    box.Position = UDim2.fromOffset(0, 27)
                    task.delay(i * 0.04, function()
                        if not box.Parent then return end
                        Tween(box, .3, { BackgroundTransparency = 0 })
                        Tween(box, .3, { Position = UDim2.fromOffset(0, 20) })
                    end)
                end
            end
        end
    end
    Window.Stagger = stagger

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

    local toastHolder = New("Frame", {
        Size = UDim2.fromOffset(200, 240), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
        BackgroundTransparency = 1, Parent = gui,
    }, { New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }) })

    local toastN = 0
    function Window:Notify(text)
        toastN += 1
        local f = New("Frame", {
            Size = UDim2.fromOffset(180, 28), BackgroundColor3 = Theme.FrameActive,
            BackgroundTransparency = 1, LayoutOrder = toastN, Parent = toastHolder,
        }, { Corner(6), Stroke(Theme.Accent, 1) })
        local st = f:FindFirstChildOfClass("UIStroke")
        local l = Label({ Text = tostring(text), TextSize = 11, TextTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = f })
        Tween(f, .18, { BackgroundTransparency = 0.15 })
        Tween(l, .18, { TextTransparency = 0 })
        if st then Tween(st, .18, { Transparency = 0.45 }) end
        task.delay(1.7, function()
            if not f.Parent then return end
            Tween(f, .22, { BackgroundTransparency = 1 })
            Tween(l, .22, { TextTransparency = 1 })
            if st then Tween(st, .22, { Transparency = 1 }) end
            task.wait(.3)
            if f.Parent then f:Destroy() end
        end)
    end

    local fab = New("TextButton", {
        Name = "Open", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -56, 0.5, -22),
        BackgroundColor3 = Theme.FrameActive, Text = "V", Font = Theme.FontBold, TextSize = 18,
        TextColor3 = Theme.Accent, AutoButtonColor = false, Visible = false, Parent = gui,
    }, { Corner(22), Stroke(Theme.Accent, 0.5) })
    local fabStroke = fab:FindFirstChildOfClass("UIStroke")

    task.spawn(function()
        while true do
            task.wait(0.8)
            if fab.Visible and fabStroke then
                Tween(fabStroke, .4, { Transparency = 0.1 })
                task.wait(.4)
                Tween(fabStroke, .4, { Transparency = 0.6 })
            end
        end
    end)

    local winTween = nil
    local function setVisible(v)
        closePopup()
        if winTween then pcall(function() winTween:Cancel() end) end
        if v then
            main.Visible = true
            fab.Visible = false
            main.Position = UDim2.fromScale(0.5, 0.575)
            winTween = Tween(main, .3, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
            Tween(blur, .3, { Size = cfg.Blur or 12 })
        else
            fab.Visible = true
            winTween = Tween(main, .18, { Position = UDim2.fromScale(0.5, 0.56) })
            Tween(blur, .22, { Size = 0 })
            task.delay(.18, function()
                if fab.Visible then main.Visible = false end
            end)
        end
    end
    Window.SetVisible = setVisible
    closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)

    do
        local fdrag, fstart, fpos
        fab.InputBegan:Connect(function(i) if isPtr(i) then fdrag, fstart, fpos = true, i.Position, fab.Position end end)
        UserInputService.InputChanged:Connect(function(i)
            if fdrag and isMove(i) then
                local d = i.Position - fstart
                fab.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
            end
        end)
        UserInputService.InputEnded:Connect(function(i) if isPtr(i) then fdrag = false end end)
        fab.MouseButton1Click:Connect(function() setVisible(true) end)
    end

    do
        local dragging, dragStart, startPos
        local dragArea = New("Frame", { Size = UDim2.fromOffset(170, 60), BackgroundTransparency = 1, Parent = main })
        local function begin(input)
            if isPtr(input) then
                if winTween then pcall(function() winTween:Cancel() end) end
                dragging, dragStart, startPos = true, input.Position, main.Position
                input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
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
            New("Frame", { Size = UDim2.fromOffset(150, 4), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = tabList })
        end
        local t = Label({ Text = name, TextTransparency = 0.5, Size = UDim2.fromOffset(150, 14),
            LayoutOrder = nextOrder(), Parent = tabList })
        New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = t })
    end

    function Window:AddTab(name, icon)
        local Tab = { Subtabs = {}, Current = nil }

        local btn = New("TextButton", {
            Size = UDim2.fromOffset(150, 23), BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1,
            AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(), Parent = tabList,
        }, { Corner(5) })
        local bar = New("Frame", {
            Size = UDim2.new(0, 2, 1, -9), Position = UDim2.fromOffset(4, 4),
            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn,
        }, { Corner(1) })
        Icon(icon or "", 13, Theme.Accent, { Position = UDim2.fromOffset(10, 5), Parent = btn })
        Label({ Text = name, Size = UDim2.fromOffset(110, 23), Position = UDim2.fromOffset(33, 0), Parent = btn })
        Tab.Indicator = bar

        local subBar = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, Visible = false, Parent = subHolder,
        }, { Corner(4), Stroke(), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }) })

        Tab.Button, Tab.SubBar = btn, subBar

        local function layoutSubs()
            local n = #Tab.Subtabs
            subBar.Visible = n > 0 and Window.CurrentTab == Tab
            for _, s in ipairs(Tab.Subtabs) do s.Button.Size = UDim2.new(1 / math.max(n, 1), 0, 1, 0) end
        end

        function Tab:Select()
            if Window.CurrentTab == Tab then return end
            closePopup()
            for _, t in ipairs(Window.Tabs) do
                Tween(t.Button, .3, { BackgroundTransparency = 1 })
                if t.Indicator then Tween(t.Indicator, .25, { BackgroundTransparency = 1 }) end
                t.SubBar.Visible = false
                for _, s in ipairs(t.Subtabs) do s.Page.Visible = false end
            end
            Window.CurrentTab = Tab
            Tween(btn, .3, { BackgroundTransparency = 0.5 })
            if bar then Tween(bar, .25, { BackgroundTransparency = 0 }) end
            layoutSubs()
            if Tab.Current then
                Tab.Current.Page.Visible = true
                stagger(Tab.Current.Page)
            elseif Tab.Subtabs[1] then
                Tab.Subtabs[1]:Select()
            end
            animatePage()
        end
        btn.MouseButton1Click:Connect(function() Tab:Select() end)

        function Tab:AddSubtab(sname)
            local Sub = {}
            local sb = New("TextButton", {
                BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1, AutoButtonColor = false,
                Text = sname, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled,
                LayoutOrder = #Tab.Subtabs + 1, Parent = subBar,
            }, { Corner(4) })

            local page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = fade })
            local function column(x)
                return New("ScrollingFrame", {
                    Size = UDim2.fromOffset(241, 404), Position = UDim2.fromOffset(x, 0),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
                    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = page,
                }, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
            end
            Sub.Left, Sub.Right = column(0), column(249)
            Sub.Button, Sub.Page = sb, page

            function Sub:Select()
                closePopup()
                for _, s in ipairs(Tab.Subtabs) do
                    s.Page.Visible = false
                    Tween(s.Button, .3, { BackgroundTransparency = 1 })
                    s.Button.TextColor3 = Theme.TextDisabled
                end
                Tab.Current = Sub
                page.Visible = true
                Tween(sb, .3, { BackgroundTransparency = 0.2 })
                sb.TextColor3 = Theme.Text
                stagger(page)
                animatePage()
            end
            sb.MouseButton1Click:Connect(function() Sub:Select() end)

            function Sub:AddGroup(gname, gicon, side, height)
                local col = (side == "Right") and Sub.Right or Sub.Left
                local G = {}
                local holder = New("Frame", {
                    Size = UDim2.fromOffset(241, height or 404), BackgroundTransparency = 1,
                    LayoutOrder = #col:GetChildren(), Parent = col,
                })
                local tx = 12
                if gicon then
                    Icon(gicon, 12, Theme.Text, { Position = UDim2.fromOffset(12, 2), ImageTransparency = 0.5, Parent = holder })
                    tx = 28
                end
                Label({ Text = gname, TextTransparency = 0.5, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(tx, 0), Parent = holder })
                local box = New("Frame", {
                    Name = "GroupBox", Size = UDim2.new(1, 0, 1, -20), Position = UDim2.fromOffset(0, 20),
                    BackgroundColor3 = Theme.GroupBoxBg, BorderSizePixel = 0, Parent = holder,
                }, { Corner(6), Stroke() })
                local list = New("ScrollingFrame", {
                    Size = UDim2.new(1, -24, 1, -1), Position = UDim2.fromOffset(12, 1),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
                    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = box,
                }, {
                    New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
                    New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
                })
                local n = 0
                local function row(h)
                    n += 1
                    return New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = n, Parent = list })
                end
                local function flag(f, v) if f then Library.Flags[f] = v end end
                G.List, G.Row = list, row

                function G:AddCheckbox(o)
                    o = type(o) == "string" and { Name = o } or o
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
                        Tween(knob, .25, { Position = UDim2.new(0, v and 22 or 8, 0.5, 0), BackgroundColor3 = v and Theme.Accent or Theme.TextDisabled })
                        lbl.TextColor3 = v and Theme.Text or Theme.TextDisabled
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Get() return state end
                    sw.MouseButton1Click:Connect(function() obj:Set(not state) end)
                    if state then sw.BackgroundColor3 = Theme.FrameActive; knob.Position = UDim2.new(0, 22, 0.5, 0); knob.BackgroundColor3 = Theme.Accent end
                    flag(o.Flag, state)
                    return obj
                end

                function G:AddSlider(o)
                    local min, max = o.Min or 0, o.Max or 100
                    local val = math.clamp(o.Default or min, min, max)
                    local suffix = o.Suffix or ""
                    local r = row(16)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local bar2 = New("TextButton", {
                        Size = UDim2.fromOffset(92, 4), Position = UDim2.new(1, -130, 0, 6),
                        BackgroundColor3 = Theme.FrameActive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(5) })
                    local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bar2 }, { Corner(5) })
                    local grab = New("Frame", {
                        Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -2, 0.5, 0),
                        BackgroundColor3 = Theme.Accent, Parent = bar2,
                    }, { Corner(6) })
                    local box2 = New("Frame", {
                        Size = UDim2.fromOffset(30, 17), Position = UDim2.new(1, -30, 0, 1),
                        BackgroundColor3 = Theme.FrameInactive, Parent = r,
                    }, { Corner(4), Stroke() })
                    local vt = Label({ Text = "", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = box2 })
                    local obj = {}
                    function obj:Set(v, instant)
                        v = math.clamp(v, min, max)
                        if not o.Decimals then v = math.floor(v + 0.5) else v = math.floor(v * 10 ^ o.Decimals + .5) / 10 ^ o.Decimals end
                        val = v
                        local p = (v - min) / (max - min)
                        local t = instant and 0 or .12
                        Tween(fill, t, { Size = UDim2.new(p, 0, 1, 0) })
                        Tween(grab, t, { Position = UDim2.new(p, -2, 0.5, 0) })
                        vt.Text = tostring(v) .. suffix
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Get() return val end
                    local sliding = false
                    local function update(x) obj:Set(min + (max - min) * math.clamp((x - bar2.AbsolutePosition.X) / bar2.AbsoluteSize.X, 0, 1)) end
                    bar2.InputBegan:Connect(function(i) if isPtr(i) then sliding = true; update(i.Position.X) end end)
                    UserInputService.InputEnded:Connect(function(i) if isPtr(i) then sliding = false end end)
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
                    local box2 = New("TextButton", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(3), Stroke() })
                    local pv = Label({ Text = tostring(sel or ""), TextColor3 = Theme.TextDisabled, ClipsDescendants = true,
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = box2 })
                    Label({ Text = "▼", TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -17, 0, 0), Parent = box2 })

                    local popup = New("ScrollingFrame", {
                        Visible = false, ZIndex = 50, Size = UDim2.fromOffset(130, 0),
                        BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.1, BorderSizePixel = 0,
                        ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent,
                        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = gui,
                    }, { Corner(3), Stroke(), New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
                    local obj, open = {}, false
                    local function build()
                        for _, c in ipairs(popup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        for i, it in ipairs(items) do
                            local b = New("TextButton", {
                                Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Theme.FrameActive,
                                BackgroundTransparency = (it == sel) and 0.3 or 1, AutoButtonColor = false, ZIndex = 51,
                                Text = "  " .. tostring(it), Font = Theme.Font, TextSize = Theme.TextSize,
                                TextColor3 = (it == sel) and Theme.Text or Theme.TextDisabled,
                                TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, Parent = popup,
                            })
                            b.MouseEnter:Connect(function() if it ~= sel then b.TextColor3 = Theme.Text end end)
                            b.MouseLeave:Connect(function() if it ~= sel then b.TextColor3 = Theme.TextDisabled end end)
                            b.MouseButton1Click:Connect(function() obj:Set(it); obj:Close() end)
                        end
                    end
                    function obj:Close()
                        open = false
                        Tween(popup, .15, { Size = UDim2.fromOffset(130, 0) }).Completed:Connect(function() if not open then popup.Visible = false end end)
                    end
                    function obj:Open()
                        openPopup(function() obj:Close() end)
                        open = true
                        build()
                        local ap = box2.AbsolutePosition
                        local vp = workspace.CurrentCamera.ViewportSize
                        local h = math.min(math.max(#items, 1), 8) * 20
                        popup.Position = UDim2.fromOffset(
                            math.clamp(ap.X, 8, vp.X - 138),
                            math.clamp(ap.Y + 22, 8, vp.Y - h - 8)
                        )
                        popup.Visible = true
                        Tween(popup, .2, { Size = UDim2.fromOffset(130, h) })
                    end
                    function obj:Set(v)
                        sel = v; pv.Text = tostring(v or "")
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Refresh(newItems)
                        items = newItems or {}
                        if sel == nil then sel = items[1] end
                        pv.Text = tostring(sel or "")
                        if open then build() end
                    end
                    function obj:Get() return sel end
                    box2.MouseEnter:Connect(function() Tween(box2, .2, { BackgroundColor3 = Theme.FrameInactive:Lerp(Theme.FrameActive, .5) }) end)
                    box2.MouseLeave:Connect(function() Tween(box2, .2, { BackgroundColor3 = Theme.FrameInactive }) end)
                    UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.MouseButton1
                            and i.UserInputType ~= Enum.UserInputType.Touch then return end
                        if not isShown(box2) then return end
                        local m = i.Position
                        if inRect(m, box2.AbsolutePosition, box2.AbsoluteSize) then
                            if open then obj:Close() else obj:Open() end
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
                    return { Set = function(_, v) tb.Text = v; flag(o.Flag, v) end, Get = function() return tb.Text end }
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
                        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)), ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)), ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)) }) }) })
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
                        hueKnob.Position = UDim2.new(h, 0, .5, 0); hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        abar.BackgroundColor3 = c; aKnob.Position = UDim2.new(alpha, 0, .5, 0); aKnob.BackgroundColor3 = c
                        flag(o.Flag, c)
                        if o.Callback then task.spawn(o.Callback, c, alpha) end
                    end
                    function obj:Set(c, a) h, s, v = c:ToHSV(); alpha = a or alpha; refresh() end
                    function obj:Get() return Color3.fromHSV(h, s, v), alpha end

                    local mode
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
                    for el, m in pairs({ [sv] = "sv", [hue] = "h", [abar] = "a" }) do
                        el.InputBegan:Connect(function(i) if isPtr(i) then mode = m; drag(i.Position) end end)
                    end
                    UserInputService.InputChanged:Connect(function(i) if mode and isMove(i) then drag(i.Position) end end)
                    UserInputService.InputEnded:Connect(function(i) if isPtr(i) then mode = nil end end)

                    local function closePop() pop.Visible = false end
                    local function openPop()
                        openPopup(closePop)
                        local ap = prev.AbsolutePosition
                        local vp = workspace.CurrentCamera.ViewportSize
                        pop.Position = UDim2.fromOffset(
                            math.clamp(ap.X + 24, 8, vp.X - 188),
                            math.clamp(ap.Y, 8, vp.Y - 222)
                        )
                        pop.Visible = true
                    end

                    UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.MouseButton1
                            and i.UserInputType ~= Enum.UserInputType.Touch then return end
                        if not isShown(prev) then return end
                        local m = i.Position
                        local b, bs = prev.AbsolutePosition, prev.AbsoluteSize
                        if inRect(m, b - Vector2.new(3, 3), bs + Vector2.new(6, 6)) then
                            if pop.Visible then closePop() else openPop() end
                            return
                        end
                        if pop.Visible and not inRect(m, pop.AbsolutePosition, pop.AbsoluteSize) then
                            closePop()
                        end
                    end)
                    refresh()
                    return obj
                end

                function G:AddButton(o)
                    o = type(o) == "string" and { Name = o } or o
                    local r = row(25)
                    local b = New("TextButton", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, AutoButtonColor = false,
                        Text = o.Name, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled, Parent = r,
                    }, { Corner(4), Stroke() })
                    b.MouseEnter:Connect(function() Tween(b, .15, { BackgroundColor3 = Theme.ButtonHovered }); b.TextColor3 = Theme.Text end)
                    b.MouseLeave:Connect(function() Tween(b, .15, { BackgroundColor3 = Theme.Button }); b.TextColor3 = Theme.TextDisabled end)
                    b.MouseButton1Down:Connect(function() Tween(b, .1, { BackgroundColor3 = Theme.ButtonActive }) end)
                    b.MouseButton1Up:Connect(function() Tween(b, .1, { BackgroundColor3 = Theme.ButtonHovered }) end)
                    b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
                    return b
                end

                function G:AddSeparator()
                    local r = row(1)
                    r.BackgroundColor3 = Theme.Border; r.BackgroundTransparency = 0.94; r.BorderSizePixel = 0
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
-- HELPERS
--============================================================
local function holdBtn(b, down, up)
    b.InputBegan:Connect(function(i) if isPtr(i) then down() end end)
    b.InputEnded:Connect(function(i) if isPtr(i) then up() end end)
end

local function getRoot()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function tpToPos(pos)
    local root = getRoot()
    if root then root.CFrame = CFrame.new(pos) end
end

--============================================================
-- LOGICA HITBOX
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
            box.Color = HB.color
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

    local base = colFor(o, "color")

    o.highlight.FillColor = base
    o.highlight.OutlineColor = base
    o.highlight.FillTransparency = math.clamp((1 - ESP.hlFill) + (1 - fadeA), 0, 1)
    o.highlight.OutlineTransparency = ESP.hlOutline and math.clamp(1 - fadeA, 0, 1) or 1

    o.dot.BackgroundColor3 = colFor(o, "dotColor")
    o.dot.BackgroundTransparency = 1 - fadeA
    o.dot.Visible = ESP.showDot

    o.team.TextColor3 = colFor(o, "nameColor")
    o.team.TextSize = math.max(ESP.textSize - 4, 8)
    o.team.TextTransparency = 1 - fadeA
    o.team.Visible = ESP.showTeam

    o.name.TextColor3 = colFor(o, "nameColor")
    o.name.TextSize = ESP.textSize
    o.name.TextTransparency = 1 - fadeA
    o.name.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.name.Visible = ESP.showName

    o.dist.TextColor3 = colFor(o, "distColor")
    o.dist.TextSize = math.max(ESP.textSize - 3, 9)
    o.dist.TextTransparency = 1 - fadeA
    o.dist.TextStrokeTransparency = math.clamp((1 - fadeA) + ESP.textStroke, 0, 1)
    o.dist.Visible = ESP.showDist

    o.hpBg.Visible = ESP.showHealth
    o.hpFg.Visible = ESP.showHealth
    o.hpBg.BackgroundTransparency = math.clamp(0.35 + (1 - fadeA), 0, 1)
    o.hpFg.BackgroundColor3 = colFor(o, "hpColor")
    o.hpFg.BackgroundTransparency = 1 - fadeA
    o.hpBg.Size = UDim2.new(0, ESP.healthWidth, 1, 0)

    o.hpText.TextColor3 = colFor(o, "hpColor")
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
-- AIM
--============================================================
local aimTarget = nil

local function hasGun()
    local c = LP.Character
    if not c then return false end
    for _, ch in ipairs(c:GetChildren()) do
        if ch:IsA("Tool") then return true end
    end
    return false
end

local function aimTeamOk(plr)
    if not AIM.teamCheck then return true end
    local myTeam = LP.Team
    if myTeam and plr.Team == myTeam then return false end
    return true
end

local function visiblePart(part)
    local cam = workspace.CurrentCamera
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local ign = { LP.Character }
    if part.Parent then ign[#ign + 1] = part.Parent end
    rp.FilterDescendantsInstances = ign
    local res = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp)
    return res == nil
end

local function isVisibleFromCam(part)
    if not AIM.wallCheck then return true end
    return visiblePart(part)
end

local function pickTarget()
    local cam = workspace.CurrentCamera
    local origin = cam.CFrame.Position
    local look = cam.CFrame.LookVector
    local half = math.rad(AIM.fov * 0.5)
    local best, bestAng = nil, math.huge

    if AIM.onlyGun and not hasGun() then return nil end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and aimTeamOk(plr) then
            local c = plr.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local part = c and (c:FindFirstChild(AIM.part)
                or c:FindFirstChild("HumanoidRootPart")
                or c:FindFirstChild("Torso")
                or c:FindFirstChild("UpperTorso"))
            if h and h.Health > 0 and part then
                local delta = part.Position - origin
                local dist = delta.Magnitude
                if dist > 0.5 and dist <= AIM.maxDist then
                    local ang = math.acos(math.clamp(look:Dot(delta.Unit), -1, 1))
                    if ang <= half and ang < bestAng and isVisibleFromCam(part) then
                        best, bestAng = part, ang
                    end
                end
            end
        end
    end
    return best
end

local fovGui = New("ScreenGui", { Name = "HB_FOV", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = GetParentGui() })
local fovRing = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    Visible = false, Parent = fovGui,
}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), Stroke(Theme.Accent, 0.35) })

local silentRing = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    Visible = false, Parent = fovGui,
}, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), Stroke(Color3.fromRGB(0, 255, 140), 0.35) })

local function ringFor(ring, on, fov)
    if not on then
        ring.Visible = false
        return
    end
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local r = math.tan(math.rad(fov * 0.5)) * (vp.Y * 0.5)
    ring.Visible = true
    ring.Size = UDim2.fromOffset(r * 2, r * 2)
end

RunService.RenderStepped:Connect(function(dt)
    ringFor(fovRing, AIM.enabled and AIM.circle, AIM.fov)
    ringFor(silentRing, SILENT.enabled and SILENT.circle, SILENT.fov)

    if not AIM.enabled then
        aimTarget = nil
        return
    end
    aimTarget = pickTarget()
    if not aimTarget then return end
    local cam = workspace.CurrentCamera
    local goal = CFrame.new(cam.CFrame.Position, aimTarget.Position)
    local f = math.clamp(dt * AIM.smooth, 0.02, 1)
    cam.CFrame = cam.CFrame:Lerp(goal, f)
end)

task.spawn(function()
    while true do
        task.wait(0.13)
        if AIM.enabled and AIM.autoFire and aimTarget then
            local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
        end
    end
end)

--============================================================
-- SILENT AIM / WALLBANG / RAPID FIRE
--============================================================
local silentPart = "Torso"
local unpackFn = table.unpack or unpack
local packFn = table.pack or function(...) return { n = select("#", ...), ... } end

local function silentTeamOk(plr)
    if not SILENT.teamCheck then return true end
    local myTeam = LP.Team
    if myTeam and plr.Team == myTeam then return false end
    return true
end

local function pickCone(fov, maxDist, checkWalls)
    local cam = workspace.CurrentCamera
    local origin = cam.CFrame.Position
    local look = cam.CFrame.LookVector
    local half = math.rad(fov * 0.5)
    local best, bestAng = nil, math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and silentTeamOk(plr) then
            local c = plr.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local part = c and (c:FindFirstChild(silentPart)
                or c:FindFirstChild("Torso")
                or c:FindFirstChild("UpperTorso")
                or c:FindFirstChild("HumanoidRootPart")
                or c:FindFirstChild("Head"))
            if h and h.Health > 0 and part then
                local delta = part.Position - origin
                local dist = delta.Magnitude
                if dist > 0.5 and dist <= maxDist then
                    local ang = math.acos(math.clamp(look:Dot(delta.Unit), -1, 1))
                    if ang <= half and ang < bestAng then
                        if not checkWalls or visiblePart(part) then
                            best, bestAng = part, ang
                        end
                    end
                end
            end
        end
    end
    return best
end

local function vectorRefs(args, n)
    local refs = {}
    for i = 1, n do
        local v = args[i]
        if typeof(v) == "Vector3" then
            refs[#refs + 1] = { args, i }
        elseif typeof(v) == "table" then
            for k, sv in pairs(v) do
                if typeof(sv) == "Vector3" then
                    refs[#refs + 1] = { v, k }
                end
            end
        end
    end
    return refs
end

local function lastPoint(args, n)
    local refs = vectorRefs(args, n)
    if #refs == 0 then return nil end
    local r = refs[#refs]
    return r[1][r[2]]
end

local function otherCharPart(v)
    if typeof(v) ~= "Instance" or not v:IsA("BasePart") then return false end
    if v.Name:match("^HB_") then return true end
    local model = v:FindFirstAncestorOfClass("Model")
    if not model then return false end
    local plr = Players:GetPlayerFromCharacter(model)
    return plr ~= nil and plr ~= LP
end

local function rewritePoint(args, n, part)
    local refs = vectorRefs(args, n)
    if #refs == 0 then return false end
    local pointRef = refs[#refs]
    pointRef[1][pointRef[2]] = part.Position

    for i = 1, n do
        local v = args[i]
        if otherCharPart(v) then
            args[i] = part
        elseif typeof(v) == "table" then
            for k, sv in pairs(v) do
                if otherCharPart(sv) then v[k] = part end
            end
        end
    end
    return true
end

local function hitIsWall(origin, point)
    if not point then return false end
    local dir = point - origin
    if dir.Magnitude < 1 then return false end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character }
    local res = workspace:Raycast(origin, dir, rp)
    if not res or not res.Instance then return false end
    local model = res.Instance:FindFirstAncestorOfClass("Model")
    if model and Players:GetPlayerFromCharacter(model) then return false end
    return true
end

local SHOOT_NAMES = {
    ShootEvent = true, Shoot = true, Fire = true, Bullet = true,
    FireGun = true, ShootGun = true, FireWeapon = true, GunFire = true,
}

local function isShootRemote(r)
    if typeof(r) ~= "Instance" then return false end
    if not r:IsA("RemoteEvent") then return false end
    if SHOOT_NAMES[r.Name] then return true end
    local p = r.Parent
    return p ~= nil and p.Name == "GunRemotes"
end

local rapidBusy = false
local hookOn = false
local hookStatus = "sin hook"

local function fireOnce(self, ...)
    rapidBusy = true
    local ok, res = pcall(function()
        return select(2, pcall(function() return 0 end))
    end)
    rapidBusy = false
    return res
end

local function installHook()
    if not (getrawmetatable and getnamecallmethod and setreadonly) then
        hookStatus = "hook no soportado"
        return false
    end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        if not old then error("sin namecall") end
        local nc = newcclosure or function(f) return f end
        setreadonly(mt, false)
        mt.__namecall = nc(function(self, ...)
            if getnamecallmethod() ~= "FireServer" then
                return old(self, ...)
            end
            if not hookOn then
                return old(self, ...)
            end
            if rapidBusy then
                return old(self, ...)
            end
            if not isShootRemote(self) then
                return old(self, ...)
            end

            local okAll, res = pcall(function()
                local n = select("#", ...)
                if n == 0 then return old(self, ...) end

                local target = nil
                if SILENT.enabled then
                    target = pickCone(SILENT.fov, SILENT.maxDist, SILENT.visible)
                end
                if not target and WALLBANG.enabled then
                    local origin = workspace.CurrentCamera.CFrame.Position
                    local argsProbe = packFn(...)
                    if hitIsWall(origin, lastPoint(argsProbe, n)) then
                        target = pickCone(WALLBANG.fov, WALLBANG.maxDist, false)
                    end
                end

                if not target and not RAPID.enabled then
                    return old(self, ...)
                end

                local args = packFn(...)
                if target then
                    pcall(rewritePoint, args, n, target)
                end

                rapidBusy = true
                local okFire, fired = pcall(function()
                    return old(self, unpackFn(args, 1, n))
                end)
                rapidBusy = false

                if not okFire then
                    return old(self, ...)
                end

                if RAPID.enabled and RAPID.count > 1 then
                    for i = 2, RAPID.count do
                        task.delay(RAPID.step * (i - 1), function()
                            rapidBusy = true
                            pcall(function() old(self, unpackFn(args, 1, n)) end)
                            rapidBusy = false
                        end)
                    end
                end

                return fired
            end)

            if okAll then return res end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if ok then
        hookStatus = "hook OK"
        return true
    end
    hookStatus = "error de hook"
    return false
end

--============================================================
-- MOVIMIENTO
--============================================================
local flyBV, flyBG, flyUp, flyDown

local function stopFly()
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    local h = getHum()
    if h then h.PlatformStand = false end
end

local function startFly()
    local root = getRoot()
    if not root then return end
    stopFly()
    local h = getHum()
    if h then h.PlatformStand = true end

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 3000
    flyBG.D = 200
    flyBG.CFrame = root.CFrame
    flyBG.Parent = root
end

RunService.Heartbeat:Connect(function()
    if not flyBV or not flyBV.Parent then return end
    local cam = workspace.CurrentCamera
    local dir = Vector3.zero
    if MOVE.flyMove then dir = dir + cam.CFrame.LookVector end
    if flyUp then dir = dir + Vector3.new(0, 1, 0) end
    if flyDown then dir = dir - Vector3.new(0, 1, 0) end
    if dir.Magnitude > 0 then
        flyBV.Velocity = dir.Unit * MOVE.flySpeed
    else
        flyBV.Velocity = Vector3.zero
    end
    flyBG.CFrame = cam.CFrame
end)

local watchedHum = nil

local function enforce()
    local h = getHum()
    if not h then return end
    if h.UseJumpPower ~= true then h.UseJumpPower = true end
    if MOVE.speed and h.WalkSpeed ~= MOVE.speedVal then
        h.WalkSpeed = MOVE.speedVal
    end
    if MOVE.jump and h.JumpPower ~= MOVE.jumpVal then
        h.JumpPower = MOVE.jumpVal
    end
end

local function watchHum()
    local h = getHum()
    if h and h ~= watchedHum then
        watchedHum = h
        h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if MOVE.speed and h.WalkSpeed ~= MOVE.speedVal then
                h.WalkSpeed = MOVE.speedVal
            end
        end)
        h:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if MOVE.jump and h.JumpPower ~= MOVE.jumpVal then
                h.JumpPower = MOVE.jumpVal
            end
        end)
    end
end

RunService.Heartbeat:Connect(enforce)

task.spawn(function()
    while true do
        task.wait(0.3)
        watchHum()
        workspace.Gravity = MOVE.gravity and MOVE.gravityVal or 196.2
    end
end)

local function restoreSpeed()
    local h = getHum()
    if h then h.WalkSpeed = 16 end
end

local function restoreJump()
    local h = getHum()
    if h then h.JumpPower = 50 end
end

-- NOCLIP que respeta el piso
local noclipConns = {}
local noclipOffset = nil
local noclipHoldY = nil

local function clearNoclipConns()
    for _, con in ipairs(noclipConns) do pcall(function() con:Disconnect() end) end
    noclipConns = {}
end

local function noclipParts()
    local c = LP.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            p.CanCollide = false
        end
    end
end

local function bindNoclip()
    clearNoclipConns()
    local c = LP.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = false
            noclipConns[#noclipConns + 1] = p:GetPropertyChangedSignal("CanCollide"):Connect(function()
                if MOVE.noclip and p.Parent and p.CanCollide then
                    p.CanCollide = false
                end
            end)
        end
    end
end

local function noclipFloor()
    local root = getRoot()
    if not root then return end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character }
    local res = workspace:Raycast(root.Position + Vector3.new(0, 2, 0), Vector3.new(0, -16, 0), rp)

    if res then
        if not noclipOffset then
            noclipOffset = math.clamp(root.Position.Y - res.Position.Y, 1, 6)
        end
        noclipHoldY = res.Position.Y + noclipOffset
    elseif not MOVE.noclipFloat then
        return
    end

    if not noclipHoldY then return end
    local diff = noclipHoldY - root.Position.Y
    if math.abs(diff) > 0.06 then
        local step = diff * 0.4
        if step > 4 then step = 4 elseif step < -4 then step = -4 end
        root.CFrame = root.CFrame + Vector3.new(0, step, 0)
    end
    local v = root.AssemblyLinearVelocity
    if math.abs(v.Y) > 1 then
        root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end
end

RunService.Stepped:Connect(function()
    if MOVE.noclip then noclipParts() end
end)

RunService.Heartbeat:Connect(function()
    if not MOVE.noclip then return end
    noclipParts()
    noclipFloor()
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if MOVE.noclip then
            noclipParts()
            bindNoclip()
        end
    end
end)

local function setNoclip(v)
    MOVE.noclip = v
    if v then
        noclipOffset = nil
        noclipHoldY = nil
        bindNoclip()
        noclipParts()
    else
        clearNoclipConns()
        noclipOffset = nil
        noclipHoldY = nil
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end

UserInputService.JumpRequest:Connect(function()
    if not MOVE.infJump then return end
    local h = getHum()
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

task.spawn(function()
    while true do
        task.wait(0.6)
        if MOVE.antiFall then
            local root = getRoot()
            if root and root.Position.Y < -30 then
                tpToPos(CRIM_POS)
            end
        end
    end
end)

LP.CharacterAdded:Connect(function()
    watchedHum = nil
    clearNoclipConns()
    noclipOffset = nil
    noclipHoldY = nil
    task.wait(1.2)
    watchHum()
    if MOVE.noclip then bindNoclip() end
    if MOVE.fly then startFly() end
end)

--============================================================
-- VISUAL
--============================================================
local origLight = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
}

local function applyVisual()
    if VIS.fullbright then
        Lighting.Brightness = 3
        Lighting.ClockTime = 12
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        Lighting.Brightness = VIS.brightness or origLight.Brightness
        Lighting.ClockTime = VIS.clock or origLight.ClockTime
        Lighting.GlobalShadows = origLight.GlobalShadows
        Lighting.Ambient = origLight.Ambient
        Lighting.OutdoorAmbient = origLight.OutdoorAmbient
        Lighting.FogEnd = VIS.fog and 100000 or origLight.FogEnd
    end
    local cam = workspace.CurrentCamera
    if cam and VIS.fov then cam.FieldOfView = VIS.fov end
end

--============================================================
-- CONTADOR DE FPS
--============================================================
local statGui = New("ScreenGui", { Name = "HB_STATS", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = GetParentGui() })
local statFrame = New("Frame", {
    Size = UDim2.fromOffset(130, 24), Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Color3.fromRGB(2, 2, 2), BackgroundTransparency = 0.25,
    Visible = false, Parent = statGui,
}, { Corner(5), Stroke() })
local statLbl = Label({ Text = "FPS -- | -- ms", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
    Size = UDim2.fromScale(1, 1), Parent = statFrame })

local frameCount = 0
RunService.RenderStepped:Connect(function()
    frameCount += 1
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        local f = math.floor(frameCount / 0.5 + 0.5)
        frameCount = 0
        if STATS.enabled then
            local ms = f > 0 and math.floor(1000 / f) or 0
            statLbl.Text = "FPS " .. f .. " | " .. ms .. " ms"
            if f >= 45 then
                statLbl.TextColor3 = Color3.fromRGB(60, 255, 90)
            elseif f >= 25 then
                statLbl.TextColor3 = Color3.fromRGB(255, 200, 60)
            else
                statLbl.TextColor3 = Color3.fromRGB(255, 80, 80)
            end
        end
    end
end)

--============================================================
-- JUGADORES
--============================================================
local followTarget = nil
local savedPos = nil

local function playerItems()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            t[#t + 1] = p.Name .. "  [" .. (p.Team and p.Team.Name or "?") .. "]"
        end
    end
    return t
end

local function nameFromItem(it)
    if not it then return nil end
    return it:match("^(.-)%s%s%[")
end

local function selectedPlayer(drop)
    local n = nameFromItem(drop:Get())
    return n and Players:FindFirstChild(n) or nil
end

local function stopFollow()
    followTarget = nil
    local h = getHum()
    if h then workspace.CurrentCamera.CameraSubject = h end
end

local function stopSpectate()
    local h = getHum()
    if h then workspace.CurrentCamera.CameraSubject = h end
end

task.spawn(function()
    while true do
        task.wait(0.12)
        if followTarget then
            local c = followTarget.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            local myRoot = getRoot()
            if root and myRoot then
                myRoot.CFrame = root.CFrame * CFrame.new(0, 2, 6)
            end
        end
    end
end)

local function nearestPlayer(criminalOnly)
    local myRoot = getRoot()
    if not myRoot then return nil end
    local best, bd = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local ok = true
            if criminalOnly then
                local tn = p.Team and p.Team.Name
                ok = tn and tn:lower():find("crim") ~= nil
            end
            local r = ok and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - myRoot.Position).Magnitude
                if d < bd then best, bd = r, d end
            end
        end
    end
    return best
end

--============================================================
-- SERVIDOR
--============================================================
local function serverHop()
    local ok, err = pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
            .. "/servers/Public?sortOrder=Asc&limit=100"
        local res = HttpService:JSONDecode(game:HttpGet(url))
        local list = {}
        for _, s in ipairs(res.data or {}) do
            if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 30) then
                list[#list + 1] = s.id
            end
        end
        if #list == 0 then error("sin servidores disponibles") end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(1, #list)], LP)
    end)
    if not ok then warn("[hop] " .. tostring(err)) end
    return ok, err
end

--============================================================
-- WINDOW
--============================================================
local Window = Library:CreateWindow({
    Title = "PRISON LIFE",
    User  = LP.Name,
    Till  = "xionyx_12",
})

Window:AddCategory("COMBATE")
local TabHB  = Window:AddTab("HITBOX", Icons.crosshairs)
local TabAim = Window:AddTab("AIM", Icons.dagger)

Window:AddCategory("VISUAL")
local TabESP = Window:AddTab("ESP", Icons.user)
local TabVis = Window:AddTab("VISUAL", Icons.ghost)

Window:AddCategory("JUGADORES")
local TabPlr = Window:AddTab("JUGADORES", Icons.avatar)

Window:AddCategory("MOVIMIENTO")
local TabMove = Window:AddTab("MOVIMIENTO", Icons.feather)

Window:AddCategory("MUNDO")
local TabWorld = Window:AddTab("MUNDO", Icons.hammer)

Window:AddCategory("SERVIDOR")
local TabSrv = Window:AddTab("SERVIDOR", Icons.save)

Window:AddCategory("EXTRA")
local TabInfo = Window:AddTab("INFO", Icons.code)

--========================= HITBOX =========================
local SubHB = TabHB:AddSubtab("General")

local gHB = SubHB:AddGroup("Hitbox", Icons.dagger, "Left", 230)
tog.hb = gHB:AddCheckbox({ Name = "Activar hitbox", Default = false, Callback = function(v)
    HB.enabled = v
    if v then
        refreshHitboxes()
        Window:Notify("hitbox activada")
    else
        clearAllHitboxes()
        Window:Notify("hitbox apagada")
    end
end })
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
gHB:AddColorPicker({ Name = "Color de caja", Default = HB.color, Callback = function(c)
    HB.color = c
    if HB.enabled then refreshHitboxes() end
end })
gHB:AddCheckbox({ Name = "Visualizar caja", Default = false, Callback = function(v)
    HB.show = v
    if HB.enabled then refreshHitboxes() end
end })

local gUtil = SubHB:AddGroup("Utilidades", Icons.hammer, "Left", 110)
gUtil:AddButton({ Name = "Restaurar hitboxes", Callback = function()
    clearAllHitboxes()
    if HB.enabled then refreshHitboxes() end
    Window:Notify("hitboxes restauradas")
end })
gUtil:AddLabel("el TP criminal está en la pestaña MUNDO")

local gTeam = SubHB:AddGroup("Equipos", Icons.user, "Right", 300)

local function rebuildTeams()
    for _, ch in ipairs(gTeam.List:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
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
end

gTeam:AddButton({ Name = "Recargar equipos", Callback = function()
    initTeams()
    rebuildTeams()
    if HB.enabled then refreshHitboxes() end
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

--========================= AIM =========================
local SubAim = TabAim:AddSubtab("General")

local gAim = SubAim:AddGroup("Aimlock", Icons.crosshairs, "Left", 265)
tog.aim = gAim:AddCheckbox({ Name = "Activar aim", Default = false, Callback = function(v)
    AIM.enabled = v
    Window:Notify(v and "aim activado" or "aim apagado")
end })
gAim:AddDropdown({ Name = "Parte", Items = { "Head", "Torso", "HumanoidRootPart" }, Callback = function(v) AIM.part = v end })
gAim:AddSlider({ Name = "FOV", Min = 10, Max = 400, Default = 120, Callback = function(v) AIM.fov = v end })
gAim:AddSlider({ Name = "Distancia máx.", Min = 20, Max = 1000, Default = 400, Suffix = "m", Callback = function(v) AIM.maxDist = v end })
gAim:AddSlider({ Name = "Suavizado", Min = 1, Max = 20, Default = 8, Callback = function(v) AIM.smooth = v end })
gAim:AddCheckbox({ Name = "Dibujar FOV", Default = true, Callback = function(v) AIM.circle = v end })
gAim:AddCheckbox({ Name = "Ignorar mi equipo", Default = true, Callback = function(v) AIM.teamCheck = v end })
gAim:AddCheckbox({ Name = "Solo con arma", Default = false, Callback = function(v) AIM.onlyGun = v end })
gAim:AddCheckbox({ Name = "Solo visibles", Default = false, Callback = function(v) AIM.wallCheck = v end })
tog.autoFire = gAim:AddCheckbox({ Name = "Auto disparo", Default = false, Callback = function(v) AIM.autoFire = v end })

local gAimInfo = SubAim:AddGroup("Info", Icons.ad, "Right", 235)
gAimInfo:AddParagraph("El aim mueve la cámara al objetivo más cercano al centro dentro del FOV.")
gAimInfo:AddParagraph("Suavizado bajo = más rápido y seco. Suavizado alto = más lento y natural.")
gAimInfo:AddParagraph("Solo visibles hace un raycast, apunta más lento pero no engancha detrás de paredes.")
gAimInfo:AddParagraph("Auto disparo aprieta el arma solo mientras haya objetivo en el FOV.")

--========================= SILENT =========================
local SubSil = TabAim:AddSubtab("Silent")

local gSil = SubSil:AddGroup("Silent aim", Icons.crosshairs, "Left", 320)
tog.hook = gSil:AddCheckbox({ Name = "Activar hook de disparo", Default = true, Callback = function(v)
    hookOn = v
    Window:Notify(v and "hook activado" or "hook apagado")
end })
tog.silent = gSil:AddCheckbox({ Name = "Activar silent aim", Default = false, Callback = function(v)
    SILENT.enabled = v
    Window:Notify(v and "silent aim activado" or "silent aim apagado")
end })
gSil:AddDropdown({ Name = "Parte", Items = { "Torso", "UpperTorso", "HumanoidRootPart", "Head" }, Callback = function(v) silentPart = v end })
gSil:AddSlider({ Name = "FOV", Min = 5, Max = 300, Default = 90, Callback = function(v) SILENT.fov = v end })
gSil:AddSlider({ Name = "Distancia máx.", Min = 20, Max = 1500, Default = 500, Suffix = "m", Callback = function(v) SILENT.maxDist = v end })
gSil:AddCheckbox({ Name = "Ignorar mi equipo", Default = true, Callback = function(v) SILENT.teamCheck = v end })
gSil:AddCheckbox({ Name = "Solo visibles", Default = false, Callback = function(v) SILENT.visible = v end })
gSil:AddCheckbox({ Name = "Dibujar FOV", Default = true, Callback = function(v) SILENT.circle = v end })
local lblHook = gSil:AddLabel("estado: " .. hookStatus)

local gWall = SubSil:AddGroup("Atraviesa paredes", Icons.hammer, "Right", 150)
tog.wallbang = gWall:AddCheckbox({ Name = "Activar wallbang", Default = false, Callback = function(v)
    WALLBANG.enabled = v
    Window:Notify(v and "wallbang activado" or "wallbang apagado")
end })
gWall:AddSlider({ Name = "FOV", Min = 5, Max = 200, Default = 40, Callback = function(v) WALLBANG.fov = v end })
gWall:AddSlider({ Name = "Distancia máx.", Min = 20, Max = 1500, Default = 500, Suffix = "m", Callback = function(v) WALLBANG.maxDist = v end })

local gRapid = SubSil:AddGroup("Disparo rápido", Icons.feather, "Right", 130)
tog.rapid = gRapid:AddCheckbox({ Name = "Activar ráfaga", Default = false, Callback = function(v)
    RAPID.enabled = v
    Window:Notify(v and "ráfaga activada" or "ráfaga apagada")
end })
gRapid:AddSlider({ Name = "Balas por disparo", Min = 2, Max = 6, Default = 3, Callback = function(v) RAPID.count = v end })
gRapid:AddSlider({ Name = "Separación", Min = 0.01, Max = 0.15, Default = 0.03, Decimals = 2, Callback = function(v) RAPID.step = v end })

local gSilInfo = SubSil:AddGroup("Info", Icons.ad, "Right", 285)
gSilInfo:AddParagraph("El hook de disparo es lo que permite que el silent aim, el wallbang y la ráfaga funcionen. Si el arma se traba, apagalo y el disparo vuelve a la normalidad.")
gSilInfo:AddParagraph("El silent aim cambia el punto de impacto y la parte golpeada sin mover la cámara. El círculo verde muestra el FOV.")
gSilInfo:AddParagraph("El wallbang solo entra cuando la bala pega en una pared, y redirige al jugador más cercano a la mira.")
gSilInfo:AddParagraph("La ráfaga repite el disparo varias veces para multiplicar el daño por bala.")

--========================= ESP =========================
local SubESP  = TabESP:AddSubtab("General")
local SubESP2 = TabESP:AddSubtab("Datos")
local SubESP3 = TabESP:AddSubtab("Caja")

local gESP = SubESP:AddGroup("General", Icons.ghost, "Left", 200)
tog.esp = gESP:AddCheckbox({ Name = "Activar ESP", Default = false, Callback = function(v)
    ESP.enabled = v
    if v then
        for _, p in ipairs(Players:GetPlayers()) do newESP(p) end
        Window:Notify("ESP activado")
    else
        clearESP()
        Window:Notify("ESP apagado")
    end
end })
gESP:AddColorPicker({ Name = "Color", Default = ESP.color, Callback = function(c) ESP.color = c end })
gESP:AddCheckbox({ Name = "Color por equipo", Default = false, Callback = function(v) ESP.teamColor = v end })
gESP:AddCheckbox({ Name = "Brillo", Default = true, Callback = function(v) ESP.highlight = v end })
gESP:AddSlider({ Name = "Relleno brillo", Min = 0, Max = 1, Default = 0.35, Decimals = 2, Callback = function(v) ESP.hlFill = v end })
gESP:AddCheckbox({ Name = "Contorno brillo", Default = true, Callback = function(v) ESP.hlOutline = v end })

local gPreset = SubESP:AddGroup("Presets", Icons.crown, "Right", 165)
local refs = {}
local function applyPreset(kind)
    local function s(ref, v) if ref then ref:Set(v) end end
    if kind == "limpio" then
        s(gESP.highlight, true); s(gESP.hlFill, 0.28); s(gESP.hlOutline, true)
        s(refs.showName, true); s(refs.showDist, false); s(refs.showHealth, false)
        s(refs.showHealthText, false); s(refs.showBox, false); s(refs.showDot, true)
        s(refs.showTeam, false); s(refs.fade, true)
    elseif kind == "medio" then
        s(gESP.highlight, true); s(gESP.hlFill, 0.35); s(gESP.hlOutline, true)
        s(refs.showName, true); s(refs.showDist, true); s(refs.showHealth, true)
        s(refs.showHealthText, false); s(refs.showBox, false); s(refs.showDot, false)
        s(refs.showTeam, false); s(refs.fade, true)
    elseif kind == "completo" then
        s(gESP.highlight, true); s(gESP.hlFill, 0.42); s(gESP.hlOutline, true)
        s(refs.showName, true); s(refs.showDist, true); s(refs.showHealth, true)
        s(refs.showHealthText, true); s(refs.showBox, true); s(refs.boxStyle, "Completo")
        s(refs.showDot, false); s(refs.showTeam, true); s(refs.fade, false)
    end
    Window:Notify("preset " .. kind)
end

gPreset:AddButton({ Name = "Limpio", Callback = function() applyPreset("limpio") end })
gPreset:AddButton({ Name = "Medio", Callback = function() applyPreset("medio") end })
gPreset:AddButton({ Name = "Completo", Callback = function() applyPreset("completo") end })

local gName = SubESP2:AddGroup("Nombre y equipo", Icons.user, "Left", 155)
refs.showName = gName:AddCheckbox({ Name = "Mostrar nombre", Default = true, Callback = function(v) ESP.showName = v end })
refs.nameColor = gName:AddColorPicker({ Name = "Color nombre", Default = ESP.nameColor, Callback = function(c) ESP.nameColor = c end })
refs.showTeam = gName:AddCheckbox({ Name = "Mostrar equipo", Default = false, Callback = function(v) ESP.showTeam = v end })

local gDist = SubESP2:AddGroup("Distancia", Icons.feather, "Left", 120)
refs.showDist = gDist:AddCheckbox({ Name = "Mostrar distancia", Default = true, Callback = function(v) ESP.showDist = v end })
refs.distColor = gDist:AddColorPicker({ Name = "Color distancia", Default = ESP.distColor, Callback = function(c) ESP.distColor = c end })
refs.distUnit = gDist:AddDropdown({ Name = "Unidad", Items = { "m", "studs" }, Callback = function(v) ESP.distUnit = v end })

local gHp = SubESP2:AddGroup("Vida", Icons.ad, "Right", 215)
refs.showHealth = gHp:AddCheckbox({ Name = "Barra de vida", Default = true, Callback = function(v) ESP.showHealth = v end })
refs.hpColor = gHp:AddColorPicker({ Name = "Color de barra", Default = ESP.hpColor, Callback = function(c) ESP.hpColor = c end })
refs.healthWidth = gHp:AddSlider({ Name = "Ancho de barra", Min = 1, Max = 8, Default = 3, Callback = function(v) ESP.healthWidth = v end })
refs.showHealthText = gHp:AddCheckbox({ Name = "Texto de vida", Default = false, Callback = function(v) ESP.showHealthText = v end })

local gDot = SubESP2:AddGroup("Marca", Icons.dagger, "Right", 110)
refs.showDot = gDot:AddCheckbox({ Name = "Punto sobre la cabeza", Default = false, Callback = function(v) ESP.showDot = v end })
refs.dotColor = gDot:AddColorPicker({ Name = "Color del punto", Default = ESP.dotColor, Callback = function(c) ESP.dotColor = c end })

local gBox = SubESP3:AddGroup("Caja", Icons.pallet, "Left", 300)
refs.showBox = gBox:AddCheckbox({ Name = "Mostrar caja", Default = false, Callback = function(v) ESP.showBox = v end })
refs.boxStyle = gBox:AddDropdown({ Name = "Estilo", Items = { "Completo", "Esquinas" }, Callback = function(v) ESP.boxStyle = v end })
gBox:AddSlider({ Name = "Grosor", Min = 1, Max = 4, Default = 1, Callback = function(v) ESP.boxThickness = v end })
gBox:AddCheckbox({ Name = "Relleno", Default = false, Callback = function(v) ESP.boxFill = v end })
gBox:AddSlider({ Name = "Transp. relleno", Min = 0, Max = 1, Default = 0.85, Decimals = 2, Callback = function(v) ESP.boxFillTransparency = v end })
refs.boxW = gBox:AddSlider({ Name = "Ancho", Min = 40, Max = 160, Default = 80, Callback = function(v) ESP.boxW = v end })
gBox:AddColorPicker({ Name = "Color de caja", Default = ESP.color, Callback = function(c) ESP.color = c end })

local gText = SubESP3:AddGroup("Texto", Icons.code, "Right", 160)
refs.textSize = gText:AddSlider({ Name = "Tamaño", Min = 10, Max = 22, Default = 14, Callback = function(v) ESP.textSize = v end })
gText:AddSlider({ Name = "Contorno", Min = 0, Max = 1, Default = 0.4, Decimals = 2, Callback = function(v) ESP.textStroke = v end })

local gRange = SubESP3:AddGroup("Alcance", Icons.feather, "Right", 130)
gRange:AddSlider({ Name = "Distancia máx.", Min = 50, Max = 2000, Default = 500, Suffix = "m", Callback = function(v) ESP.maxDist = v end })
refs.fade = gRange:AddCheckbox({ Name = "Desvanecer con distancia", Default = false, Callback = function(v) ESP.fade = v end })

--========================= VISUAL =========================
local SubVis = TabVis:AddSubtab("General")

local gLight = SubVis:AddGroup("Iluminación", Icons.ghost, "Left", 200)
tog.fullbright = gLight:AddCheckbox({ Name = "Fullbright", Default = false, Callback = function(v)
    VIS.fullbright = v
    applyVisual()
    Window:Notify(v and "fullbright activado" or "fullbright apagado")
end })
gLight:AddSlider({ Name = "Brillo", Min = 0, Max = 5, Default = 1, Callback = function(v)
    VIS.brightness = v
    applyVisual()
end })
gLight:AddSlider({ Name = "Hora", Min = 0, Max = 24, Default = 14, Callback = function(v)
    VIS.clock = v
    applyVisual()
end })
tog.fog = gLight:AddCheckbox({ Name = "Sin niebla", Default = false, Callback = function(v)
    VIS.fog = v
    applyVisual()
end })

local gCam = SubVis:AddGroup("Cámara", Icons.crosshairs, "Right", 130)
gCam:AddSlider({ Name = "FOV de cámara", Min = 50, Max = 120, Default = 70, Callback = function(v)
    VIS.fov = v
    applyVisual()
end })
gCam:AddButton({ Name = "Restablecer", Callback = function()
    VIS.fullbright = false
    VIS.brightness = nil
    VIS.clock = nil
    VIS.fog = false
    VIS.fov = nil
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = 70 end
    applyVisual()
    Window:Notify("visual restablecido")
end })

local gVisInfo = SubVis:AddGroup("Info", Icons.ad, "Right", 210)
gVisInfo:AddParagraph("Fullbright levanta el brillo, fija el mediodía y corta las sombras.")
gVisInfo:AddParagraph("El FOV de cámara cambia el zoom de la vista, no el del aim.")

--========================= JUGADORES =========================
local SubPlr = TabPlr:AddSubtab("Jugadores")

local gSel = SubPlr:AddGroup("Selección", Icons.user, "Left", 300)
local playerDrop = gSel:AddDropdown({ Name = "Jugador", Items = playerItems() })
local lblSelDist = gSel:AddLabel("distancia: --")
gSel:AddButton({ Name = "Recargar lista", Callback = function()
    playerDrop:Refresh(playerItems())
end })
gSel:AddButton({ Name = "Teleport a jugador", Callback = function()
    local p = selectedPlayer(playerDrop)
    local r = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local myRoot = getRoot()
    if r and myRoot then
        myRoot.CFrame = r.CFrame * CFrame.new(0, 0, 4)
        Window:Notify("tp a " .. p.Name)
    end
end })
gSel:AddButton({ Name = "Seguir jugador", Callback = function()
    local p = selectedPlayer(playerDrop)
    if p then
        followTarget = p
        Window:Notify("siguiendo a " .. p.Name)
    end
end })
gSel:AddButton({ Name = "Espectar jugador", Callback = function()
    local p = selectedPlayer(playerDrop)
    local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then
        followTarget = nil
        workspace.CurrentCamera.CameraSubject = h
        Window:Notify("espectando a " .. p.Name)
    end
end })
gSel:AddButton({ Name = "Dejar de espectar", Callback = function()
    stopSpectate()
    Window:Notify("espectar apagado")
end })
gSel:AddButton({ Name = "Volver a mí (todo)", Callback = function() stopFollow() end })

task.spawn(function()
    while true do
        task.wait(0.35)
        local p = selectedPlayer(playerDrop)
        local r = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local myRoot = getRoot()
        if r and myRoot then
            lblSelDist.Text = "distancia: " .. math.floor((r.Position - myRoot.Position).Magnitude) .. "m"
        else
            lblSelDist.Text = "distancia: --"
        end
    end
end)

local gPlrUtil = SubPlr:AddGroup("Utilidades", Icons.hammer, "Right", 195)
gPlrUtil:AddButton({ Name = "TP al más cercano", Callback = function()
    local r = nearestPlayer(false)
    local myRoot = getRoot()
    if r and myRoot then myRoot.CFrame = r.CFrame * CFrame.new(0, 0, 4) end
end })
gPlrUtil:AddButton({ Name = "TP al criminal más cercano", Callback = function()
    local r = nearestPlayer(true)
    local myRoot = getRoot()
    if r and myRoot then myRoot.CFrame = r.CFrame * CFrame.new(0, 0, 4) end
end })
gPlrUtil:AddLabel("las listas se actualizan solas al entrar o salir gente")
gPlrUtil:AddParagraph("Seguir te pega al jugador, espectar solo mueve la cámara.")

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    playerDrop:Refresh(playerItems())
end)
Players.PlayerRemoving:Connect(function()
    task.wait(0.2)
    playerDrop:Refresh(playerItems())
end)

--========================= MOVIMIENTO =========================
local SubMove = TabMove:AddSubtab("General")

local gSpeed = SubMove:AddGroup("Velocidad y salto", Icons.feather, "Left", 320)
tog.speed = gSpeed:AddCheckbox({ Name = "Cambiar velocidad", Default = false, Callback = function(v)
    MOVE.speed = v
    if v then enforce() else restoreSpeed() end
end })
gSpeed:AddSlider({ Name = "Velocidad", Min = 16, Max = 200, Default = 40, Callback = function(v) MOVE.speedVal = v end })
tog.jump = gSpeed:AddCheckbox({ Name = "Cambiar salto", Default = false, Callback = function(v)
    MOVE.jump = v
    if v then enforce() else restoreJump() end
end })
gSpeed:AddSlider({ Name = "Salto", Min = 50, Max = 300, Default = 80, Callback = function(v) MOVE.jumpVal = v end })
tog.infJump = gSpeed:AddCheckbox({ Name = "Salto infinito", Default = false, Callback = function(v) MOVE.infJump = v end })
gSpeed:AddButton({ Name = "Preset normal", Callback = function()
    MOVE.speedVal = 16; MOVE.jumpVal = 50
    tog.speed:Set(true); tog.jump:Set(true)
    enforce()
    Window:Notify("preset normal")
end })
gSpeed:AddButton({ Name = "Preset rápido", Callback = function()
    MOVE.speedVal = 70; MOVE.jumpVal = 120
    tog.speed:Set(true); tog.jump:Set(true)
    enforce()
    Window:Notify("preset rápido")
end })
gSpeed:AddButton({ Name = "Preset extremo", Callback = function()
    MOVE.speedVal = 150; MOVE.jumpVal = 250
    tog.speed:Set(true); tog.jump:Set(true)
    enforce()
    Window:Notify("preset extremo")
end })

local gFly = SubMove:AddGroup("Vuelo", Icons.ghost, "Right", 250)
tog.fly = gFly:AddCheckbox({ Name = "Activar vuelo", Default = false, Callback = function(v)
    MOVE.fly = v
    if v then
        startFly()
        Window:Notify("vuelo activado")
    else
        stopFly()
        Window:Notify("vuelo apagado")
    end
end })
gFly:AddSlider({ Name = "Velocidad de vuelo", Min = 10, Max = 250, Default = 60, Callback = function(v) MOVE.flySpeed = v end })
gFly:AddCheckbox({ Name = "Avanzar con la cámara", Default = true, Callback = function(v) MOVE.flyMove = v end })
local bUp = gFly:AddButton({ Name = "▲ Subir", Callback = function() end })
local bDn = gFly:AddButton({ Name = "▼ Bajar", Callback = function() end })
holdBtn(bUp, function() flyUp = true end, function() flyUp = false end)
holdBtn(bDn, function() flyDown = true end, function() flyDown = false end)

local gPhys = SubMove:AddGroup("Físicas", Icons.hammer, "Right", 275)
tog.noclip = gPhys:AddCheckbox({ Name = "Noclip (respeta piso)", Default = false, Callback = function(v)
    setNoclip(v)
    Window:Notify(v and "noclip activado" or "noclip apagado")
end })
gPhys:AddCheckbox({ Name = "Noclip flotante", Default = false, Callback = function(v) MOVE.noclipFloat = v end })
tog.antiFall = gPhys:AddCheckbox({ Name = "Anti caída", Default = false, Callback = function(v) MOVE.antiFall = v end })
tog.gravity = gPhys:AddCheckbox({ Name = "Cambiar gravedad", Default = false, Callback = function(v) MOVE.gravity = v end })
gPhys:AddSlider({ Name = "Gravedad", Min = 0, Max = 400, Default = 196, Callback = function(v) MOVE.gravityVal = v end })
gPhys:AddButton({ Name = "Dash", Callback = function()
    local root = getRoot()
    if not root then return end
    local dir = workspace.CurrentCamera.CFrame.LookVector
    root.AssemblyLinearVelocity = Vector3.new(dir.X * 95, 22, dir.Z * 95)
    Window:Notify("dash")
end })
gPhys:AddButton({ Name = "Impulso arriba", Callback = function()
    local root = getRoot()
    if not root then return end
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(v.X, 95, v.Z)
end })
gPhys:AddButton({ Name = "Reset (morir)", Callback = function()
    local h = getHum()
    if h then h.Health = 0 end
end })

--========================= MUNDO =========================
local SubWorld = TabWorld:AddSubtab("General")

local gWorld = SubWorld:AddGroup("Teleports", Icons.hammer, "Left", 280)
gWorld:AddButton({ Name = "Volverse criminal (TP)", Callback = function()
    tpToPos(CRIM_POS)
    Window:Notify("tp criminal")
end })
gWorld:AddLabel("te lleva al punto de escape del patio")
gWorld:AddButton({ Name = "TP al spawn", Callback = function()
    local sp = workspace:FindFirstChildOfClass("SpawnLocation")
    if sp then
        tpToPos(sp.Position + Vector3.new(0, 4, 0))
        Window:Notify("tp spawn")
    end
end })
local coordBox = gWorld:AddTextbox({ Name = "Coordenadas", Placeholder = "x,y,z" })
gWorld:AddButton({ Name = "TP a coordenadas", Callback = function()
    local s = coordBox:Get() or ""
    local a, b, c = s:match("([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)")
    local x, y, z = tonumber(a), tonumber(b), tonumber(c)
    if x and y and z then
        tpToPos(Vector3.new(x, y, z))
        Window:Notify("tp a coordenadas")
    end
end })
gWorld:AddButton({ Name = "Guardar posición", Callback = function()
    local root = getRoot()
    if root then
        savedPos = root.Position
        Window:Notify("posición guardada")
    end
end })
gWorld:AddButton({ Name = "Volver a la guardada", Callback = function()
    if savedPos then
        tpToPos(savedPos)
        Window:Notify("volviendo")
    end
end })
gWorld:AddButton({ Name = "Caer al suelo", Callback = function()
    local root = getRoot()
    if root then root.CFrame = root.CFrame + Vector3.new(0, -6, 0) end
end })

local gWorldInfo = SubWorld:AddGroup("Info", Icons.ad, "Right", 220)
gWorldInfo:AddParagraph("El TP criminal sirve para ir a la zona de escape y cambiar de equipo.")
gWorldInfo:AddParagraph("Guardar posición y Volver a la guardada sirven para marcar un punto y volver.")
gWorldInfo:AddParagraph("Las coordenadas van separadas por coma, por ejemplo: 10, 5, 20")

--========================= SERVIDOR =========================
local SubSrv = TabSrv:AddSubtab("General")

local gSrvInfo = SubSrv:AddGroup("Datos", Icons.ad, "Left", 175)
local lblPlace = gSrvInfo:AddLabel("PlaceId: " .. tostring(game.PlaceId))
local lblJob = gSrvInfo:AddLabel("JobId: ...")
local lblPing = gSrvInfo:AddLabel("Ping: ...")
local lblPlrs = gSrvInfo:AddLabel("Jugadores: ...")

task.spawn(function()
    while true do
        task.wait(2)
        pcall(function()
            lblJob.Text = "JobId: " .. string.sub(tostring(game.JobId), 1, 18) .. "..."
            lblPlrs.Text = "Jugadores: " .. tostring(#Players:GetPlayers())
            local stats = game:GetService("Stats")
            local ping = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            lblPing.Text = "Ping: " .. tostring(math.floor(ping)) .. " ms"
        end)
    end
end)

local gSrv = SubSrv:AddGroup("Acciones", Icons.save, "Right", 175)
gSrv:AddButton({ Name = "Rejoin", Callback = function()
    Window:Notify("rejoin")
    TeleportService:Teleport(game.PlaceId, LP)
end })
local lblHop = gSrv:AddLabel("server hop listo")
gSrv:AddButton({ Name = "Server hop", Callback = function()
    lblHop.Text = "buscando servidores..."
    Window:Notify("buscando servidores")
    local ok, err = serverHop()
    if not ok then
        lblHop.Text = "error: " .. tostring(err)
        Window:Notify("error al saltar")
    else
        lblHop.Text = "saltando de servidor..."
        Window:Notify("saltando")
    end
end })
gSrv:AddCheckbox({ Name = "Anti-AFK", Default = false, Callback = function(v)
    if v then
        if not Library._antiAfk then
            Library._antiAfk = LP.Idled:Connect(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.zero)
            end)
        end
        Window:Notify("anti-afk activado")
    else
        if Library._antiAfk then
            Library._antiAfk:Disconnect()
            Library._antiAfk = nil
        end
        Window:Notify("anti-afk apagado")
    end
end })

--========================= INFO =========================
local SubInfo = TabInfo:AddSubtab("Info")

local function panic()
    for _, t in pairs(tog) do pcall(function() t:Set(false) end) end
    stopFollow()
    VIS.brightness = nil
    VIS.clock = nil
    VIS.fov = nil
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = 70 end
    applyVisual()
    Window:Notify("todo apagado")
end

local gPanic = SubInfo:AddGroup("Pánico", Icons.ad, "Left", 60)
gPanic:AddButton({ Name = "Apagar todo", Callback = function() panic() end })
gPanic:AddLabel("desactiva todas las funciones de una")

local gStats = SubInfo:AddGroup("Rendimiento", Icons.code, "Left", 60)
tog.stats = gStats:AddCheckbox({ Name = "Contador de FPS", Default = false, Callback = function(v)
    STATS.enabled = v
    statFrame.Visible = v
end })

local gCredit = SubInfo:AddGroup("Creador", Icons.crown, "Left", 120)
gCredit:AddLabel("script made by: xionyx_12", Theme.Accent)
gCredit:AddLabel("(en tiktok / on tiktok)")
gCredit:AddLabel("Prison Life · v31")

local gHelp = SubInfo:AddGroup("Cómo se usa", Icons.feather, "Left", 320)
gHelp:AddParagraph("HITBOX: activá el expander y elegí los equipos donde querés que aplique.")
gHelp:AddParagraph("AIM: aimlock de cámara. En la sub-pestaña Silent están el hook, el silent aim, el wallbang y la ráfaga.")
gHelp:AddParagraph("ESP: activalo, elegí un preset y ajustá lo que quieras en Datos y Caja.")
gHelp:AddParagraph("JUGADORES: elegí uno de la lista y usá TP, Seguir o Espectar.")
gHelp:AddParagraph("MOVIMIENTO: presets de velocidad, vuelo, noclip que respeta el piso, dash e impulso.")
gHelp:AddParagraph("MUNDO: TP criminal, TP spawn, guardar posición y TP por coordenadas.")
gHelp:AddParagraph("SERVIDOR: rejoin, server hop y anti-AFK.")
gHelp:AddParagraph("La X cierra el menú y el botón flotante lo vuelve a abrir.")

local gNote = SubInfo:AddGroup("Notas", Icons.ad, "Right", 320)
gNote:AddParagraph("A los presos tranquilos no les entra daño aunque la caja los marque: es del juego, no del script.")
gNote:AddParagraph("Si un jugador está sentado en un auto la hitbox se pausa para no romper el asiento, y vuelve al bajarse.")
gNote:AddParagraph("La caja visual es solo referencia, el daño lo da el hitbox real.")
gNote:AddParagraph("El noclip te sostiene en el piso: atravesás paredes pero no te caés. Noclip flotante te deja quieto en el aire.")
gNote:AddParagraph("El hook de disparo es el que habilita el silent aim, el wallbang y la ráfaga. Si el arma se traba, apagá ese toggle y volvé a probar.")
gNote:AddParagraph("Si la ráfaga te deja el arma trabada, bajá las balas por disparo a 2 o subí la separación.")

local gCred2 = SubInfo:AddGroup("Créditos", Icons.save, "Right", 90)
gCred2:AddParagraph("Hecho por xionyx_12 en TikTok. Si lo ves publicado por otra cuenta, es copia.")

initTeams()
rebuildTeams()
applyVisual()
watchHum()
installHook()
lblHook.Text = "estado: " .. hookStatus
hookOn = true
TabHB:Select()
