--[[
    PRISON LIFE - HITBOX EXPANDER + ESP
    UI: NeverloseUI (library de Barlas, discord 5nqs)
    script made by: xionyx_12 (en tiktok / on tiktok)
]]

local Players    = game:GetService("Players")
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
    color = Color3.fromRGB(255, 60, 60),
    show = true,
    teams = {},
}

local ESP = {
    enabled = false,
    color = Color3.fromRGB(0, 220, 150),
    nameColor = Color3.fromRGB(255, 255, 255),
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
local RunService       = game:GetService("RunService")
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
    for _, c in ipairs(children or {}) do c.Parent = o end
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
        Size = UDim2.fromOffset(150, 380), Position = UDim2.fromOffset(10, 70),
        BackgroundTransparency = 1, Parent = main,
    }, { New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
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

    -- un solo popup abierto a la vez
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

    -- boton flotante (celular)
    local fab = New("TextButton", {
        Name = "Open", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -56, 0.5, -22),
        BackgroundColor3 = Theme.FrameActive, Text = "V", Font = Theme.FontBold, TextSize = 18,
        TextColor3 = Theme.Accent, AutoButtonColor = false, Visible = false, Parent = gui,
    }, { Corner(22), Stroke(Theme.Accent, 0.5) })

    local function setVisible(v)
    closePopup() -- <--- ESTA ES LA CLAVE: cierra cualquier dropdown o colorpicker abierto
    main.Visible = v
    fab.Visible = not v
    Tween(blur, .3, { Size = v and (cfg.Blur or 12) or 0 })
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
                t.SubBar.Visible = false
                for _, s in ipairs(t.Subtabs) do s.Page.Visible = false end
            end
            Window.CurrentTab = Tab
            Tween(btn, .3, { BackgroundTransparency = 0.5 })
            layoutSubs()
            if Tab.Current then Tab.Current.Page.Visible = true elseif Tab.Subtabs[1] then Tab.Subtabs[1]:Select() end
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
                for _, s in ipairs(Tab.Subtabs) do
                    s.Page.Visible = false
                    Tween(s.Button, .3, { BackgroundTransparency = 1 })
                    s.Button.TextColor3 = Theme.TextDisabled
                end
                Tab.Current = Sub
                page.Visible = true
                Tween(sb, .3, { BackgroundTransparency = 0.2 })
                sb.TextColor3 = Theme.Text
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
                    Size = UDim2.new(1, 0, 1, -20), Position = UDim2.fromOffset(0, 20),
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
                    local function update(x) obj:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)) end
                    bar.InputBegan:Connect(function(i) if isPtr(i) then sliding = true; update(i.Position.X) end end)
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
                    local box = New("TextButton", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(3), Stroke() })
                    local pv = Label({ Text = tostring(sel or ""), TextColor3 = Theme.TextDisabled, ClipsDescendants = true,
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = box })
                    Label({ Text = "▼", TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -17, 0, 0), Parent = box })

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
                        local ap = box.AbsolutePosition
                        local vp = workspace.CurrentCamera.ViewportSize
                        local h = math.min(#items, 8) * 20
                        popup.Position = UDim2.fromOffset(
                            math.clamp(ap.X, 8, vp.X - 138),
                            math.clamp(ap.Y + 22, 8, vp.Y - h - 8)
                        )
                        popup.Visible = true
                        Tween(popup, .2, { Size = UDim2.fromOffset(130, h) })
                    end
                    function obj:Set(v)
                        sel = v; pv.Text = tostring(v)
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Refresh(newItems) items = newItems; if open then build() end end
                    function obj:Get() return sel end
                    box.MouseEnter:Connect(function() Tween(box, .2, { BackgroundColor3 = Theme.FrameInactive:Lerp(Theme.FrameActive, .5) }) end)
                    box.MouseLeave:Connect(function() Tween(box, .2, { BackgroundColor3 = Theme.FrameInactive }) end)
                    UserInputService.InputBegan:Connect(function(i)
                        if i.UserInputType ~= Enum.UserInputType.MouseButton1
                            and i.UserInputType ~= Enum.UserInputType.Touch then return end
                        local m = i.Position
                        if inRect(m, box.AbsolutePosition, box.AbsoluteSize) then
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

local function initTeams()
    for _, t in ipairs(Teams:GetTeams()) do
        if HB.teams[t.Name] == nil then
            HB.teams[t.Name] = (LP.Team == nil or t ~= LP.Team)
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

-- ============================ ESP ============================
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
    box.BackgroundColor3 = ESP.color
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = bg
    o.box = box

    local st = Instance.new("UIStroke")
    st.Thickness = 1
    st.Color = ESP.color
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
        f.BackgroundColor3 = ESP.color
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
    name.TextColor3 = ESP.nameColor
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
    dist.TextColor3 = ESP.nameColor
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

                            o.box.BackgroundColor3 = ESP.color
                            o.box.BackgroundTransparency = ESP.fill and ESP.fillTransparency or 1
                            o.stroke.Color = ESP.color
                            o.stroke.Thickness = ESP.thickness
                            o.stroke.Enabled = ESP.style == "Completo"
                            for _, f in ipairs(o.corners) do
                                f.BackgroundColor3 = ESP.color
                                f.Visible = ESP.style == "Esquinas"
                            end

                            o.name.Text = plr.Name
                            o.name.TextColor3 = ESP.nameColor
                            o.name.TextSize = ESP.textSize
                            o.name.Visible = ESP.showName

                            o.dist.Text = math.floor(dist) .. "m"
                            o.dist.TextColor3 = ESP.nameColor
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
                            o.hl.FillColor = ESP.color
                            o.hl.FillTransparency = 1 - ESP.hlAlpha
                            o.hl.OutlineColor = ESP.color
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
Window:AddCategory("VISUAL")
local TabESP = Window:AddTab("ESP", Icons.user)
Window:AddCategory("EXTRA")
local TabInfo = Window:AddTab("INFO", Icons.code)

--========================= HITBOX =========================
local SubHB = TabHB:AddSubtab("General")

local gHB = SubHB:AddGroup("Hitbox", Icons.dagger, "Left", 268)
gHB:AddCheckbox({ Name = "Activar hitbox", Default = false, Callback = function(v)
    HB.enabled = v
    if v then refreshHitboxes() else clearAllHitboxes() end
end })
gHB:AddSlider({ Name = "Tamaño", Min = 1, Max = 20, Default = 6, Callback = function(v) HB.size = v end })
gHB:AddDropdown({ Name = "Forma", Items = { "Block", "Ball", "Cylinder" }, Callback = function(v) HB.shape = v end })
gHB:AddSlider({ Name = "Transparencia", Min = 0, Max = 1, Default = 0.6, Decimals = 2, Callback = function(v) HB.transparency = v end })
gHB:AddSlider({ Name = "Altura", Min = -3, Max = 3, Default = 0, Callback = function(v) HB.offsetY = v end })
gHB:AddColorPicker({ Name = "Color de caja", Default = HB.color, Callback = function(c) HB.color = c end })
gHB:AddCheckbox({ Name = "Visualizar", Default = true, Callback = function(v) HB.show = v end })

local gPre = SubHB:AddGroup("Presets", Icons.crown, "Right", 168)
local function applyPreset(size, trans, show)
    HB.size, HB.transparency, HB.show = size, trans, show
    refreshHitboxes()
end
gPre:AddButton({ Name = "Discreta (3)", Callback = function() applyPreset(3, 0.9, false) end })
gPre:AddButton({ Name = "Normal (6)", Callback = function() applyPreset(6, 0.6, true) end })
gPre:AddButton({ Name = "Gigante (14)", Callback = function() applyPreset(14, 0.45, true) end })
gPre:AddSeparator()
gPre:AddButton({ Name = "Reset", Callback = function()
    applyPreset(6, 0.6, true)
    HB.color = Color3.fromRGB(255, 60, 60)
end })

local gTeam = SubHB:AddGroup("Equipos", Icons.user, "Right", 258)

local function rebuildTeams()
    for _, ch in ipairs(gTeam.List:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    initTeams()
    local list = Teams:GetTeams()
    if #list == 0 then
        gTeam:AddLabel("Sin equipos detectados", Color3.fromRGB(255, 130, 130))
        return
    end
    for _, t in ipairs(list) do
        gTeam:AddCheckbox({
            Name = t.Name,
            Default = HB.teams[t.Name] ~= false,
            Callback = function(v)
                HB.teams[t.Name] = v
                refreshHitboxes()
            end,
        })
    end
end

gTeam:AddButton({ Name = "Refrescar equipos", Callback = function() rebuildTeams() end })

--========================= ESP =========================
local SubESP = TabESP:AddSubtab("General")

local gESP = SubESP:AddGroup("General", Icons.ghost, "Left", 280)
gESP:AddCheckbox({ Name = "Activar ESP", Default = false, Callback = function(v)
    ESP.enabled = v
    if not v then clearESP() end
end })
gESP:AddColorPicker({ Name = "Color", Default = ESP.color, Callback = function(c) ESP.color = c end })
gESP:AddSlider({ Name = "Brillo", Min = 0, Max = 1, Default = 0.35, Decimals = 2, Callback = function(v) ESP.hlAlpha = v end })
gESP:AddCheckbox({ Name = "Atravesar paredes", Default = true, Callback = function(v) ESP.walls = v end })
gESP:AddSlider({ Name = "Distancia máx.", Min = 50, Max = 2000, Default = 600, Suffix = "m", Callback = function(v) ESP.maxDist = v end })

local gData = SubESP:AddGroup("Datos", Icons.feather, "Right", 280)
gData:AddCheckbox({ Name = "Nombre", Default = true, Callback = function(v) ESP.showName = v end })
gData:AddColorPicker({ Name = "Color nombre", Default = ESP.nameColor, Callback = function(c) ESP.nameColor = c end })
gData:AddCheckbox({ Name = "Distancia", Default = true, Callback = function(v) ESP.showDist = v end })
gData:AddCheckbox({ Name = "Barra de vida", Default = true, Callback = function(v) ESP.showHealth = v end })
gData:AddColorPicker({ Name = "Color vida", Default = ESP.hpColor, Callback = function(c) ESP.hpColor = c end })
gData:AddSlider({ Name = "Tamaño texto", Min = 9, Max = 20, Default = 13, Callback = function(v) ESP.textSize = v end })
gData:AddDropdown({ Name = "Estilo", Items = { "Completo", "Esquinas" }, Callback = function(v) ESP.style = v end })
gData:AddSlider({ Name = "Ancho caja", Min = 40, Max = 160, Default = 80, Callback = function(v) ESP.boxW = v end })
gData:AddCheckbox({ Name = "Relleno", Default = false, Callback = function(v) ESP.fill = v end })
gData:AddSlider({ Name = "Transp. relleno", Min = 0, Max = 1, Default = 0.85, Decimals = 2, Callback = function(v) ESP.fillTransparency = v end })

--========================= INFO =========================
local SubInfo = TabInfo:AddSubtab("Info")

local gCredit = SubInfo:AddGroup("Creador", Icons.crown, "Left", 150)
gCredit:AddLabel("script made by: xionyx_12", Theme.Accent)
gCredit:AddLabel("(en tiktok / on tiktok)")
gCredit:AddLabel("Prison Life · v19")
gCredit:AddLabel("Hitbox expander + ESP")

local gUtil = SubInfo:AddGroup("Utilidades", Icons.hammer, "Right", 150)
gUtil:AddButton({ Name = "Volverse criminal (TP)", Callback = function()
    local c = LP.Character
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(CRIM_POS + Vector3.new(0, 2, 0))
end })
gUtil:AddButton({ Name = "Reaparecer", Callback = function()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then h.Health = 0 end
end })

local gHelp = SubInfo:AddGroup("Cómo usar", Icons.feather, "Left", 240)
gHelp:AddLabel("1. HITBOX: activá y elegí los equipos.")
gHelp:AddLabel("2. ESP: activá y configurá a gusto.")
gHelp:AddLabel("3. El botón flotante abre y cierra el menú.")
gHelp:AddLabel("4. Insert también lo oculta (PC).")
gHelp:AddSeparator()
gHelp:AddLabel("A los presos tranquilos no les entra daño aunque la caja los marque: es del juego.")
gHelp:AddLabel("Si un jugador está sentado en un auto la hitbox se pausa y vuelve al bajarse.")

local gNote = SubInfo:AddGroup("Notas", Icons.ad, "Right", 240)
gNote:AddLabel("El daño lo da el HumanoidRootPart escalado, que el servidor sí conoce. La caja es solo referencia.")
gNote:AddLabel("Si ves torsos gigantes pegados, apagá y volvé a prender: el script restaura el tamaño original solo.")
gNote:AddLabel("Créditos de la UI: Barlas (discord 5nqs).")

initTeams()
rebuildTeams()
TabHB:Select()
