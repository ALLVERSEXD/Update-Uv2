--[[
    ZxY Hub  -  Celestial Syndicate
    by Yadsan  |  brookhaven edition
    3D floating panel: tab sidebar (left), quick actions + live stats (right)
--]]

local ZxYHub = {
    Version = "2.6.0",
    Brand = "Celestial Syndicate",
    Title = "ZxY Hub",
    SubTitle = "Celestial Syndicate | brookhaven",
    Connections = {},
    Toggles = {},
    ESPObjects = {},
    ActiveObjects = {},
    TargetPlayer = nil,
    SavedWalkSpeed = nil,
    SavedJumpPower = nil,
    SelectedMusic = 1843559048,
    SelectedProp = "Blocks",
    SelectedHouseLot = 1,
    SelectedFireColor = "White",
    SelectedDupeItem = "Equipped Tool",
    DupeAmount = 25,
    OrbitAngle = 0,
    OrbitRadius = 6,
    OrbitSpeed = 4,
}

-- [ Core Services ]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- [ Clean previous instances ]
do
    local env = (getgenv and getgenv()) or _G
    if env.CelestialHubCleanup then
        pcall(env.CelestialHubCleanup)
        env.CelestialHubCleanup = nil
    end
    for _, n in ipairs({ "CelestialHub3D", "CelestialLoader3D" }) do
        local m = Workspace:FindFirstChild(n)
        if m then pcall(function() m:Destroy() end) end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, n in ipairs({ "CelestialHubSurface", "CelestialHubMouse", "CelestialHubPill", "CelestialLoaderSurface", "CelestialLoaderMouse" }) do
            local g = pg:FindFirstChild(n)
            if g then pcall(function() g:Destroy() end) end
        end
    end
    pcall(function() RunService:UnbindFromRenderStep("CelestialHub3D") end)
    pcall(function() RunService:UnbindFromRenderStep("CelestialLoader3D") end)
end

-- [ Branding: embedded logo / icon (Celestial Syndicate crest) ]
local BRAND_NAME = "Celestial Syndicate"
local HUB_NAME = "ZxY Hub"
local LOGO_FILE = "zxy_hub_logo.jpg"

local LOGO_B64 = table.concat({
        "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLC",
        "gkKyEkJST/2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCACA",
        "AMgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhBy",
        "JxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKT",
        "lJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAA",
        "AAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRom",
        "JygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExc",
        "bHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDxyNSEZCwz0Pfb9DTzLJgbiwyF4Bz+vakO6BRJlhJwQPcHrVRn",
        "Z2IDkY67uK9s5bFiSbnIJBxg85zVd3JbjB46io3baD8xGOua6+w+Fnim/tIbmKzTZMu5QzEHHvx1pc6W7J5TlMtngYzVq2Uk5YnNdrZ/BnxeTz",
        "YR899xz/Kt3Tfgd4leRS9rGp/2t2P/AEGuinVh1kjCqn2OQ0m+GkI5eNZXcK2M/cH+J9PT60271h7yUyEBSSTwTk/WvRrv4A+IkTzF8mYtyQhf",
        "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"
})

local function b64decode(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local idx = {}
    for i = 1, #alphabet do idx[alphabet:byte(i)] = i - 1 end
    data = data:gsub("[^%w%+/=]", "")
    local out, n = {}, 0
    for i = 1, #data, 4 do
        local a, b = idx[data:byte(i)], idx[data:byte(i + 1)]
        local c, d = idx[data:byte(i + 2)], idx[data:byte(i + 3)]
        local v = (a or 0) * 262144 + (b or 0) * 4096 + (c or 0) * 64 + (d or 0)
        local s = string.char(math.floor(v / 65536) % 256)
        if c then s = s .. string.char(math.floor(v / 256) % 256) end
        if d then s = s .. string.char(v % 256) end
        n = n + 1
        out[n] = s
    end
    return table.concat(out)
end

local function getBrandLogo()
    if type(writefile) ~= "function" or type(isfile) ~= "function" or type(getcustomasset) ~= "function" then
        return nil
    end
    pcall(function()
        if not isfile(LOGO_FILE) then
            writefile(LOGO_FILE, b64decode(LOGO_B64))
        end
    end)
    local ok, asset = pcall(getcustomasset, LOGO_FILE)
    if ok and asset and asset ~= "" then
        return asset
    end
    return nil
end

local BrandLogo = getBrandLogo()

-- [ Celestial 3D UI ]
-- A floating 3D panel (follows the camera) that replaces the flat window.
-- 3D follow technique credit: Scriptblabla
local TextService = game:GetService("TextService")
local StarterGui = game:GetService("StarterGui")

local CelestialUI = {}

local T = {
    -- ZxY space theme
    BG = Color3.fromRGB(9, 11, 28),
    CARD = Color3.fromRGB(20, 24, 50),
    CARD2 = Color3.fromRGB(38, 44, 86),
    OFF = Color3.fromRGB(44, 48, 80),
    ON = Color3.fromRGB(120, 85, 255),
    ACCENT = Color3.fromRGB(120, 200, 255),
    TEXT = Color3.fromRGB(240, 244, 255),
    MUTED = Color3.fromRGB(140, 150, 190),
    BORDER = Color3.fromRGB(90, 80, 170),
}

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do inst[k] = v end
    inst.Parent = parent
    return inst
end

local function corner(inst, r)
    return make("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
end

local function tween(inst, time, props)
    TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function fire(cb, ...)
    if type(cb) == "function" then
        local args = { ... }
        task.spawn(function()
            local ok, err = pcall(cb, table.unpack(args))
            if not ok then warn("[Celestial] callback error: " .. tostring(err)) end
        end)
    end
end

local FULL = Vector2.new(8.8, 4.8)
local MINI = Vector2.new(2.9, 0.7)

function CelestialUI:CreateWindow(cfg)
    cfg = cfg or {}
    local env = (getgenv and getgenv()) or _G
    local Win = { unloaded = false, Tabs = {}, _selected = nil, _index = {}, _hidden = {} }
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local STEP = "CelestialHub3D"
    pcall(function() RunService:UnbindFromRenderStep(STEP) end)

    local model = make("Model", { Name = "CelestialHub3D" }, Workspace)
    local screen = make("Part", {
        Name = "Screen",
        Size = Vector3.new(FULL.X, FULL.Y, 0.05),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        CFrame = CFrame.new(0, -500, 0),
    }, model)

    local surface = make("SurfaceGui", {
        Name = "CelestialHubSurface",
        Adornee = screen,
        Face = Enum.NormalId.Back,
        SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
        PixelsPerStud = 100,
        LightInfluence = 0,
        AlwaysOnTop = true,
        Active = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)

    local mouseGui = make("ScreenGui", { Name = "CelestialHubMouse", ResetOnSpawn = false }, playerGui)
    make("TextButton", {
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        Text = "",
        Modal = true,
    }, mouseGui)

    ------------------------------------------------------------------ full panel
    local face = make("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.new(1, -6, 1, -6),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, surface)
    corner(face, 22)
    make("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(8, 11, 30), Color3.fromRGB(28, 12, 50)),
        Rotation = 55,
    }, face)
    local faceStroke = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, face)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 140, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(170, 90, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 70)),
        }),
        Rotation = 20,
    }, faceStroke)

    -- star field
    do
        local rng = Random.new(7)
        for _ = 1, 55 do
            local sz = rng:NextInteger(1, 2)
            make("Frame", {
                Position = UDim2.fromScale(rng:NextNumber(), rng:NextNumber()),
                Size = UDim2.fromOffset(sz, sz),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = rng:NextNumber(0.4, 0.85),
                BorderSizePixel = 0,
            }, face)
        end
    end

    if cfg.Icon and cfg.Icon ~= "" then
        local logo = make("ImageLabel", {
            Position = UDim2.fromOffset(14, 11),
            Size = UDim2.fromOffset(66, 42),
            BackgroundTransparency = 1,
            Image = cfg.Icon,
            ScaleType = Enum.ScaleType.Fit,
        }, face)
        corner(logo, 8)
    end

    make("TextLabel", {
        Position = UDim2.fromOffset(92, 8),
        Size = UDim2.fromOffset(400, 26),
        BackgroundTransparency = 1,
        Text = cfg.Name or "ZxY Hub",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = T.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, face)
    make("TextLabel", {
        Position = UDim2.fromOffset(92, 34),
        Size = UDim2.fromOffset(500, 18),
        BackgroundTransparency = 1,
        Text = cfg.Subtitle or "",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.MUTED,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, face)

    local function headerButton(text, x)
        local b = make("TextButton", {
            Position = UDim2.fromOffset(x, 14),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = T.CARD2,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 18,
            TextColor3 = T.MUTED,
        }, face)
        corner(b, 17)
        return b
    end
    local searchBtn = headerButton("", 700)
    local ring = make("Frame", {
        Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1,
    }, searchBtn)
    corner(ring, 7)
    make("UIStroke", { Color = T.MUTED, Thickness = 2 }, ring)
    local handle = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(23, 23),
        Size = UDim2.fromOffset(9, 3), Rotation = 45, BackgroundColor3 = T.MUTED, BorderSizePixel = 0,
    }, searchBtn)
    corner(handle, 1)

    local gearBtn = headerButton("", 742)
    for _, rotation in ipairs({ 0, 45, 90, 135 }) do
        make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 4), Rotation = rotation, BackgroundColor3 = T.MUTED, BorderSizePixel = 0,
        }, gearBtn)
    end
    local disc = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(14, 14), BackgroundColor3 = T.MUTED, BorderSizePixel = 0,
    }, gearBtn)
    corner(disc, 7)
    local hole = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6), BackgroundColor3 = T.CARD2, BorderSizePixel = 0,
    }, gearBtn)
    corner(hole, 3)

    local minBtn = headerButton("-", 784)
    local closeBtn = headerButton("X", 826)

    -- left sidebar: tabs
    local tabBar = make("ScrollingFrame", {
        Position = UDim2.fromOffset(12, 72),
        Size = UDim2.fromOffset(164, 390),
        BackgroundColor3 = T.BG,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, face)
    corner(tabBar, 14)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
    }, tabBar)
    make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)

    -- middle: pages
    local pages = make("Frame", {
        Position = UDim2.fromOffset(184, 72),
        Size = UDim2.fromOffset(474, 390),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, face)

    local function scrollPage(dir)
        local p = Win._selected and Win._selected._page
        if p then
            local maxY = math.max(p.AbsoluteCanvasSize.Y - p.AbsoluteSize.Y, 0)
            p.CanvasPosition = Vector2.new(0, math.clamp(p.CanvasPosition.Y + dir * 120, 0, maxY))
        end
    end

    -- right sidebar: live stats + quick actions
    local side = make("ScrollingFrame", {
        Position = UDim2.fromOffset(666, 72),
        Size = UDim2.fromOffset(196, 390),
        BackgroundColor3 = T.BG,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, face)
    corner(side, 14)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
    }, side)
    make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, side)

    local Side = {}
    Win.Side = Side
    local sideOrder = 0
    local function nextOrder()
        sideOrder = sideOrder + 1
        return sideOrder
    end
    local function sideRow(h)
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, h),
            BackgroundColor3 = T.CARD,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            LayoutOrder = nextOrder(),
        }, side)
        corner(row, 10)
        return row
    end

    function Side:CreateSection(c)
        make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = string.upper((c and c.Name) or "Section"),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = T.ACCENT,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = nextOrder(),
        }, side)
    end

    function Side:CreateText(c)
        c = c or {}
        local row = sideRow(c.Height or 58)
        local lbl = make("TextLabel", {
            Position = UDim2.fromOffset(10, 4),
            Size = UDim2.new(1, -20, 1, -8),
            BackgroundTransparency = 1,
            Text = c.Text or "",
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = T.TEXT,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
        }, row)
        local ctrl = {}
        function ctrl:Set(txt) lbl.Text = tostring(txt or "") end
        return ctrl
    end

    function Side:CreateToggle(c)
        c = c or {}
        local row = sideRow(34)
        make("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -58, 1, 0),
            BackgroundTransparency = 1,
            Text = c.Name or "",
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = T.TEXT,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local track = make("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(36, 20), BackgroundColor3 = T.OFF, BorderSizePixel = 0,
        }, row)
        corner(track, 10)
        local knob = make("Frame", {
            Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        }, track)
        corner(knob, 8)
        local ctrl = { value = c.Value == true, callback = c.Callback }
        local function render()
            tween(track, 0.15, { BackgroundColor3 = ctrl.value and T.ON or T.OFF })
            tween(knob, 0.15, { Position = ctrl.value and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2) })
        end
        function ctrl:Set(v, skip)
            self.value = not not v
            render()
            if not skip then fire(self.callback, self.value) end
        end
        ctrl.SetValue = ctrl.Set
        make("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5,
        }, row).Activated:Connect(function() ctrl:Set(not ctrl.value) end)
        render()
        return ctrl
    end

    function Side:CreateStepper(c)
        c = c or {}
        local minV, maxV, step = c.Min or 0, c.Max or 100, c.Step or 1
        local row = sideRow(60)
        make("TextLabel", {
            Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 18),
            BackgroundTransparency = 1, Text = c.Name or "", Font = Enum.Font.GothamMedium,
            TextSize = 12, TextColor3 = T.MUTED, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        local function btn(txt, anchorX, x)
            local b = make("TextButton", {
                AnchorPoint = Vector2.new(anchorX, 0), Position = UDim2.new(anchorX, x, 0, 26),
                Size = UDim2.fromOffset(34, 28), BackgroundColor3 = T.CARD2, BorderSizePixel = 0,
                AutoButtonColor = false, Text = txt, Font = Enum.Font.GothamBold,
                TextSize = 18, TextColor3 = T.TEXT,
            }, row)
            corner(b, 8)
            return b
        end
        local minus = btn("-", 0, 8)
        local plus = btn("+", 1, -8)
        local valLbl = make("TextLabel", {
            Position = UDim2.fromOffset(46, 26), Size = UDim2.new(1, -92, 0, 28),
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.ACCENT,
        }, row)
        local ctrl = { value = c.Value or minV, callback = c.Callback }
        function ctrl:Set(v, skip)
            v = tonumber(v) or minV
            v = math.clamp(math.floor((v - minV) / step + 0.5) * step + minV, minV, maxV)
            self.value = v
            valLbl.Text = tostring(v)
            if not skip then fire(self.callback, v) end
        end
        ctrl.SetValue = ctrl.Set
        minus.Activated:Connect(function() ctrl:Set(ctrl.value - step) end)
        plus.Activated:Connect(function() ctrl:Set(ctrl.value + step) end)
        ctrl:Set(ctrl.value, true)
        return ctrl
    end

    function Side:CreateButton(c)
        c = c or {}
        local row = sideRow(34)
        local b = make("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = c.Name or "",
            Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.TEXT, AutoButtonColor = false,
        }, row)
        b.Activated:Connect(function()
            tween(row, 0.08, { BackgroundColor3 = T.CARD2 })
            task.delay(0.12, function() tween(row, 0.2, { BackgroundColor3 = T.CARD }) end)
            fire(c.Callback)
        end)
        return {}
    end

    ------------------------------------------------------------------ minimized pill (flat 2D)
    local pillGui = make("ScreenGui", {
        Name = "CelestialHubPill",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 50,
        Enabled = false,
    }, playerGui)
    local pill = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.fromOffset(280, 62),
        BackgroundColor3 = T.BG,
        BorderSizePixel = 0,
    }, pillGui)
    corner(pill, 31)
    make("UIStroke", { Color = T.BORDER, Thickness = 2 }, pill)
    if cfg.Icon and cfg.Icon ~= "" then
        local pl = make("ImageLabel", {
            Position = UDim2.fromOffset(12, 9),
            Size = UDim2.fromOffset(44, 44),
            BackgroundTransparency = 1,
            Image = cfg.Icon,
            ScaleType = Enum.ScaleType.Fit,
        }, pill)
        corner(pl, 10)
    end
    make("TextLabel", {
        Position = UDim2.fromOffset(66, 8), Size = UDim2.fromOffset(200, 24),
        BackgroundTransparency = 1, Text = "ZxY Hub",
        Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, pill)
    local pillSub = make("TextLabel", {
        Position = UDim2.fromOffset(66, 33), Size = UDim2.fromOffset(200, 18),
        BackgroundTransparency = 1, Text = "Tap to show",
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.MUTED,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, pill)
    local pillBtn = make("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
    }, pill)

    ------------------------------------------------------------------ state
    local minimized, closing = false, false
    local uiScale, tilt = 1, true
    function Win:SetScale(v) uiScale = v end
    function Win:SetTilt(v) tilt = v end
    local function setMinimized(v)
        minimized = v
        surface.Enabled = not v   -- hidden = the 3D panel is removed from screen
        pillGui.Enabled = v   -- pill only appears while minimized (no "Tap to hide")
        pillSub.Text = "Tap to show"
    end
    minBtn.Activated:Connect(function() setMinimized(true) end)
    pillBtn.Activated:Connect(function() setMinimized(not minimized) end)
    local START_HIDDEN = false   -- set to true to start with only the pill showing
    setMinimized(START_HIDDEN)

    local keyConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Enum.KeyCode.K then
            setMinimized(not minimized)
        end
    end)

    local pos, rot
    local vel = Vector3.zero
    RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
        local cam = workspace.CurrentCamera
        if not cam then return end
        local view = cam.ViewportSize
        local aspect = view.X / math.max(view.Y, 1)
        local t = math.tan(math.rad(cam.FieldOfView) / 2)
        local size = FULL
        local wide = aspect >= 1.3
        local wf = math.min((wide and 0.58 or 0.97) * uiScale, 0.97)
        local hf = math.min(0.74 * uiScale, 0.92)
        local distance = math.max(size.X / (2 * wf * t * aspect), size.Y / (2 * hf * t))
        local oy = 0
        local mouse = UserInputService:GetMouseLocation()
        local nx = math.clamp((mouse.X / math.max(view.X, 1) - 0.5) * 2, -1, 1)
        local ny = math.clamp((mouse.Y / math.max(view.Y, 1) - 0.5) * 2, -1, 1)
        local goal = cam.CFrame
            * CFrame.new(0, closing and -distance * 1.6 * t or oy, -distance)
            * CFrame.Angles(tilt and ny * 0.03 or 0, tilt and nx * 0.04 or 0, 0)
        if not pos or (pos - goal.Position).Magnitude > 25 then
            pos = (goal * CFrame.new(0, -3, 0)).Position
            rot = goal.Rotation
            vel = Vector3.zero
        end
        local speed = 9
        local decay = math.exp(-speed * dt)
        local offset = pos - goal.Position
        local push = (vel + offset * speed) * dt
        vel = (vel - push * speed) * decay
        pos = goal.Position + (offset + push) * decay
        rot = rot:Lerp(goal.Rotation, 1 - math.exp(-8 * dt))
        screen.CFrame = rot + pos
    end)

    function Win:Unload()
        if self.unloaded then return end
        self.unloaded = true
        closing = true
        keyConn:Disconnect()
        pcall(function() mouseGui:Destroy() end)
        pcall(function() pillGui:Destroy() end)
        task.delay(0.45, function()
            pcall(function() RunService:UnbindFromRenderStep(STEP) end)
            pcall(function() model:Destroy() end)
            pcall(function() surface:Destroy() end)
        end)
    end
    closeBtn.Activated:Connect(function() Win:Unload() end)
    env.CelestialHubCleanup = function() Win:Unload() end

    function Win:Notify(n)
        n = n or {}
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = n.Title or (cfg.Name or "Celestial"),
                Text = n.Content or "",
                Duration = n.Duration or 3,
            })
        end)
    end

    ------------------------------------------------------------------ tabs
    function Win:CreateTab(tcfg)
        tcfg = tcfg or {}
        local name = tcfg.Name or "Tab"
        local Tab = { _order = 0, _name = name }

        local btn
        if not tcfg.Hidden then
        btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = T.CARD,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = name,
            Font = Enum.Font.GothamMedium,
            TextSize = 14,
            TextColor3 = T.MUTED,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = #Win.Tabs + 1,
        }, tabBar)
        corner(btn, 10)
        make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, btn)
        end

        local page = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false,
        }, pages)
        make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
        make("UIPadding", { PaddingRight = UDim.new(0, 8) }, page)
        Tab._page, Tab._btn = page, btn

        function Tab:Select()
            for _, other in ipairs(Win.Tabs) do
                other._page.Visible = false
                tween(other._btn, 0.15, { BackgroundColor3 = T.CARD, TextColor3 = T.MUTED })
            end
            for _, other in ipairs(Win._hidden) do
                other._page.Visible = false
            end
            page.Visible = true
            page.CanvasPosition = Vector2.new(0, 0)
            if btn then
                tween(btn, 0.15, { BackgroundColor3 = T.CARD2, TextColor3 = T.TEXT })
            end
            Win._selected = Tab
            if Win._onSelect then Win._onSelect() end
        end
        if btn then btn.Activated:Connect(function() Tab:Select() end) end

        -- row builder: title + optional description on the left, control space on the right
        local function newRow(rightW, rcfg)
            Tab._order = Tab._order + 2
            local row = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = T.CARD,
                BorderSizePixel = 0,
                LayoutOrder = Tab._order,
            }, page)
            corner(row, 8)
            if not tcfg.Hidden and (rcfg.Name or "") ~= "" then
                table.insert(Win._index, { name = rcfg.Name, tab = Tab, row = row })
            end
            make("UIPadding", {
                PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
            }, row)
            make("UISizeConstraint", { MinSize = Vector2.new(0, 42) }, row)
            local left = make("Frame", {
                Size = UDim2.new(1, -rightW, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, row)
            make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, left)
            local title = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = rcfg.Name or "",
                Font = Enum.Font.GothamMedium,
                TextSize = 15,
                TextColor3 = T.TEXT,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 1,
            }, left)
            local desc = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = rcfg.Description or "",
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = T.MUTED,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 2,
                Visible = (rcfg.Description or "") ~= "",
            }, left)
            return row, title, desc
        end

        local function overlay(row)
            return make("TextButton", {
                Size = UDim2.new(1, 24, 1, 20),
                Position = UDim2.fromOffset(-12, -10),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 5,
            }, row)
        end

        function Tab:CreateSection(c)
            c = c or {}
            Tab._order = Tab._order + 2
            local lbl = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                Text = string.upper(c.Name or "Section"),
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = T.ACCENT,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = Tab._order,
            }, page)
            local ctrl = {}
            function ctrl:Set(txt) lbl.Text = string.upper(tostring(txt)) end
            return ctrl
        end

        function Tab:CreateText(c)
            c = c or {}
            local row, title, desc = newRow(0, { Name = c.Name, Description = c.Text })
            title.Visible = (c.Name or "") ~= ""
            local ctrl = {}
            function ctrl:Set(txt) desc.Text = tostring(txt or ""); desc.Visible = desc.Text ~= "" end
            function ctrl:SetTitle(txt) title.Text = tostring(txt or ""); title.Visible = title.Text ~= "" end
            function ctrl:SetDesc(txt) self:Set(txt) end
            return ctrl
        end

        function Tab:CreateButton(c)
            c = c or {}
            local row = newRow(24, c)
            make("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
                Text = ">", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.ACCENT,
            }, row)
            local hit = overlay(row)
            hit.Activated:Connect(function()
                tween(row, 0.08, { BackgroundColor3 = T.CARD2 })
                task.delay(0.12, function() tween(row, 0.2, { BackgroundColor3 = T.CARD }) end)
                fire(c.Callback)
            end)
            return {}
        end

        function Tab:CreateToggle(c)
            c = c or {}
            local row = newRow(60, c)
            local track = make("Frame", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(44, 24), BackgroundColor3 = T.OFF, BorderSizePixel = 0,
            }, row)
            corner(track, 12)
            local knob = make("Frame", {
                Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(18, 18),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            }, track)
            corner(knob, 9)
            local ctrl = { value = c.Value == true, callback = c.Callback }
            local function render()
                tween(track, 0.15, { BackgroundColor3 = ctrl.value and T.ON or T.OFF })
                tween(knob, 0.15, { Position = ctrl.value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) })
            end
            function ctrl:Set(val, skip)
                self.value = not not val
                render()
                if not skip then fire(self.callback, self.value) end
            end
            ctrl.SetValue = ctrl.Set
            overlay(row).Activated:Connect(function() ctrl:Set(not ctrl.value) end)
            render()
            return ctrl
        end

        function Tab:CreateSlider(c)
            c = c or {}
            local range = c.Range or { 0, 100 }
            local minV, maxV = range[1], range[2]
            local inc = c.Increment or 1
            local row = newRow(150, c)
            local function stepBtn(txt, x)
                local b = make("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0),
                    Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.CARD2, BorderSizePixel = 0,
                    AutoButtonColor = false, Text = txt, Font = Enum.Font.GothamBold,
                    TextSize = 18, TextColor3 = T.TEXT, ZIndex = 6,
                }, row)
                corner(b, 8)
                return b
            end
            local plus = stepBtn("+", 0)
            local minus = stepBtn("-", -86)
            local valLbl = make("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -34, 0.5, 0),
                Size = UDim2.fromOffset(48, 30), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.ACCENT,
            }, row)
            local ctrl = { value = c.Value or minV, callback = c.Callback }
            local function fmt(v)
                if inc < 1 then return string.format("%.2f", v) end
                return tostring(math.floor(v + 0.5))
            end
            function ctrl:Set(v, skip)
                v = tonumber(v) or minV
                v = math.clamp(math.floor((v - minV) / inc + 0.5) * inc + minV, minV, maxV)
                self.value = v
                valLbl.Text = fmt(v)
                if not skip then fire(self.callback, v) end
            end
            ctrl.SetValue = ctrl.Set
            plus.Activated:Connect(function() ctrl:Set(ctrl.value + inc) end)
            minus.Activated:Connect(function() ctrl:Set(ctrl.value - inc) end)
            ctrl:Set(ctrl.value, true)
            return ctrl
        end

        function Tab:CreateDropdown(c)
            c = c or {}
            local multi = c.MultiSelect == true
            local opts = c.Options or {}
            local row = newRow(160, c)
            local shown = make("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(150, 28), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.ACCENT,
                TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
            }, row)
            local list = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = T.CARD2, BorderSizePixel = 0, Visible = false,
                LayoutOrder = Tab._order + 1,
            }, page)
            corner(list, 8)
            make("UIPadding", {
                PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
                PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
            }, list)
            make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)

            local ctrl = { callback = c.Callback }
            if multi then
                ctrl.value = {}
                if type(c.Value) == "table" then ctrl.value = c.Value
                elseif type(c.Value) == "string" then ctrl.value = { c.Value } end
            else
                ctrl.value = (type(c.Value) == "table" and c.Value[1]) or c.Value
            end

            local function isSelected(o)
                if multi then return table.find(ctrl.value, o) ~= nil end
                return ctrl.value == o
            end
            local function display()
                if multi then
                    shown.Text = #ctrl.value > 0 and table.concat(ctrl.value, ", ") or "None"
                else
                    shown.Text = ctrl.value ~= nil and tostring(ctrl.value) or "None"
                end
            end
            local function rebuild()
                for _, ch in ipairs(list:GetChildren()) do
                    if ch:IsA("TextButton") then ch:Destroy() end
                end
                for i, o in ipairs(opts) do
                    local ob = make("TextButton", {
                        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = isSelected(o) and T.ON or T.CARD,
                        BorderSizePixel = 0, AutoButtonColor = false, Text = tostring(o),
                        Font = Enum.Font.Gotham, TextSize = 14,
                        TextColor3 = isSelected(o) and Color3.new(1, 1, 1) or T.TEXT, LayoutOrder = i,
                    }, list)
                    corner(ob, 6)
                    ob.Activated:Connect(function()
                        if multi then
                            local idx = table.find(ctrl.value, o)
                            if idx then table.remove(ctrl.value, idx) else table.insert(ctrl.value, o) end
                        else
                            ctrl.value = o
                            list.Visible = false
                        end
                        display()
                        rebuild()
                        fire(ctrl.callback, ctrl.value)
                    end)
                end
            end
            function ctrl:Set(v, skip)
                if multi then
                    self.value = type(v) == "table" and v or { v }
                else
                    self.value = type(v) == "table" and v[1] or v
                end
                display()
                rebuild()
                if not skip then fire(self.callback, self.value) end
            end
            function ctrl:Refresh(newOpts)
                opts = newOpts or {}
                if not multi and ctrl.value ~= nil and not table.find(opts, ctrl.value) then ctrl.value = nil end
                display()
                rebuild()
            end
            ctrl.SetValue = ctrl.Set
            ctrl.SetOptions = ctrl.Refresh
            overlay(row).Activated:Connect(function()
                list.Visible = not list.Visible
            end)
            display()
            rebuild()
            return ctrl
        end

        function Tab:CreateInput(c)
            c = c or {}
            local row = newRow(160, c)
            local box = make("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(150, 30), BackgroundColor3 = T.CARD2, BorderSizePixel = 0,
                Text = tostring(c.Value or ""), PlaceholderText = c.Placeholder or "",
                TextColor3 = T.TEXT, PlaceholderColor3 = T.MUTED, Font = Enum.Font.Gotham,
                TextSize = 14, ClearTextOnFocus = false, ZIndex = 6,
            }, row)
            corner(box, 8)
            local ctrl = { callback = c.Callback }
            function ctrl:Set(v, skip)
                box.Text = tostring(v or "")
                if not skip then fire(self.callback, box.Text) end
            end
            ctrl.SetValue = ctrl.Set
            box.FocusLost:Connect(function()
                local txt = box.Text
                if c.Numeric then
                    local n = tonumber((txt:gsub("[^%d%.%-]", "")))
                    if not n then box.Text = ""; return end
                    box.Text = tostring(n)
                    fire(ctrl.callback, n)
                else
                    fire(ctrl.callback, txt)
                end
            end)
            return ctrl
        end

        if tcfg.Hidden then
            table.insert(Win._hidden, Tab)
        else
            table.insert(Win.Tabs, Tab)
            if #Win.Tabs == 1 then Tab:Select() end
        end
        return Tab
    end

    ------------------------------------------------------------------ search overlay
    local searchFrame = make("Frame", {
        Position = UDim2.fromOffset(184, 72), Size = UDim2.fromOffset(474, 390),
        BackgroundColor3 = T.BG, BorderSizePixel = 0, Visible = false, ZIndex = 10,
    }, face)
    local searchBox = make("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.CARD, BorderSizePixel = 0,
        Text = "", PlaceholderText = "Search tabs and controls...", TextColor3 = T.TEXT,
        PlaceholderColor3 = T.MUTED, Font = Enum.Font.Gotham, TextSize = 15,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    }, searchFrame)
    corner(searchBox, 8)
    make("UIPadding", { PaddingLeft = UDim.new(0, 12) }, searchBox)
    local results = make("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, searchFrame)
    make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, results)

    local function closeSearch() searchFrame.Visible = false end

    local function jump(e)
        e.tab:Select()
        task.delay(0.08, function()
            local page = e.tab._page
            local y = e.row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
            page.CanvasPosition = Vector2.new(0, math.max(y - 4, 0))
            tween(e.row, 0.15, { BackgroundColor3 = T.CARD2 })
            task.delay(0.4, function() tween(e.row, 0.3, { BackgroundColor3 = T.CARD }) end)
        end)
    end

    local function rebuildSearch()
        for _, ch in ipairs(results:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local q = string.lower(searchBox.Text or "")
        local n = 0
        local function add(text, onTap)
            if n >= 40 then return end
            n = n + 1
            local b = make("TextButton", {
                Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = T.CARD, BorderSizePixel = 0,
                AutoButtonColor = false, Text = text, Font = Enum.Font.Gotham, TextSize = 14,
                TextColor3 = T.TEXT, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = n,
            }, results)
            corner(b, 6)
            make("UIPadding", { PaddingLeft = UDim.new(0, 12) }, b)
            b.Activated:Connect(onTap)
        end
        for _, tab in ipairs(Win.Tabs) do
            if q == "" or string.find(string.lower(tab._name), q, 1, true) then
                add("Tab: " .. tab._name, function() closeSearch(); tab:Select() end)
            end
        end
        if q ~= "" then
            for _, e in ipairs(Win._index) do
                if string.find(string.lower(e.name), q, 1, true) then
                    add(e.name .. "   (" .. e.tab._name .. ")", function() closeSearch(); jump(e) end)
                end
            end
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(rebuildSearch)
    Win._onSelect = closeSearch

    searchBtn.Activated:Connect(function()
        if searchFrame.Visible then
            closeSearch()
        else
            searchBox.Text = ""
            rebuildSearch()
            searchFrame.Visible = true
        end
    end)

    ------------------------------------------------------------------ settings page
    local settingsTab = Win:CreateTab({ Name = "Settings", Hidden = true })
    local lastTab
    settingsTab:CreateSection({ Name = "Panel" })
    settingsTab:CreateDropdown({
        Name = "Panel size",
        Description = "Resize the floating panel.",
        Options = { "Small", "Medium", "Large" },
        Value = "Medium",
        Callback = function(v)
            uiScale = ({ Small = 0.8, Medium = 1, Large = 1.18 })[v] or 1
        end,
    })
    settingsTab:CreateToggle({
        Name = "Tilt with pointer",
        Description = "Slight 3D tilt that follows your finger or mouse.",
        Value = true,
        Callback = function(v) tilt = v end,
    })
    settingsTab:CreateSection({ Name = "Hub" })
    settingsTab:CreateText({ Name = "Keybind", Text = "Press K to minimize or show the panel." })
    settingsTab:CreateButton({
        Name = "Unload hub",
        Description = "Closes the panel and removes it.",
        Callback = function() Win:Unload() end,
    })

    gearBtn.Activated:Connect(function()
        closeSearch()
        if Win._selected == settingsTab then
            if lastTab then lastTab:Select() end
        else
            lastTab = Win._selected
            settingsTab:Select()
        end
    end)

    return Win
end

local Window

-- [ Remotes Resolver (Lazy Loaded for Instant Launch) ]
local Remotes = setmetatable({}, {
    __index = function(t, k)
        local re = ReplicatedStorage:FindFirstChild("RE") or ReplicatedStorage:WaitForChild("RE", 2)
        if not re then return nil end
        local map = {
            RPNameText = "1RPNam1eTex1t",
            RPNameColor = "1RPNam1eColo1r",
            Tool = "1Too1l",
            ClearTools = "1Clea1rTool1s",
            AvatarUpdate = "1Updat1eAvata1r",
            BabyFollow = "1Bab1yFollo1w",
            Car = "1Ca1r",
            PlayersCar = "1Player1sCa1r",
            PlayersHouse = "1Player1sHous1e",
            RPHouseEvent = "1RPHous1eEven1t",
            RPHouseColor = "1RPHous1eEven1tColo1r",
            PlayerTrigger = "1Playe1rTrigge1rEven1t",
            Props = "Props",
        }
        local remoteName = map[k] or k
        local r = re:FindFirstChild(remoteName)
        if r then rawset(t, k, r) end
        return r
    end
})

-- [ Helper Functions ]
local function notify(title, content, duration)
    pcall(function()
        if Window and Window.Notify and not Window.unloaded then
            Window:Notify({
                Title = title or "ZxY Hub",
                Content = content or "",
                Duration = duration or 2.5,
            })
        end
    end)
end

local function getPlayerList()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(names, player.Name)
        end
    end
    table.sort(names)
    if #names == 0 then table.insert(names, "None") end
    return names
end

local function getPlayerByName(name)
    if not name or name == "" or name == "None" then return nil end
    return Players:FindFirstChild(name)
end

local CurrentChar = LocalPlayer.Character
local CurrentHRP = CurrentChar and (CurrentChar:FindFirstChild("HumanoidRootPart") or CurrentChar:FindFirstChild("Torso"))
local CurrentHum = CurrentChar and CurrentChar:FindFirstChildOfClass("Humanoid")

LocalPlayer.CharacterAdded:Connect(function(char)
    CurrentChar = char
    CurrentHRP = char:WaitForChild("HumanoidRootPart", 5) or char:FindFirstChild("Torso")
    CurrentHum = char:WaitForChild("Humanoid", 5)
    task.wait(0.2)
    if CurrentHum then
        if ZxYHub.SavedWalkSpeed then CurrentHum.WalkSpeed = ZxYHub.SavedWalkSpeed end
        if ZxYHub.SavedJumpPower then CurrentHum.JumpPower = ZxYHub.SavedJumpPower end
        if ZxYHub.Toggles.AntiSeat then CurrentHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
    end
end)

local function getChar(player)
    if not player or player == LocalPlayer then
        if not CurrentChar or not CurrentChar.Parent then
            CurrentChar = LocalPlayer.Character
        end
        return CurrentChar
    end
    return player.Character
end

local function getHRP(player)
    if not player or player == LocalPlayer then
        if not CurrentHRP or not CurrentHRP.Parent then
            local char = getChar()
            CurrentHRP = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
        end
        return CurrentHRP
    end
    local char = getChar(player)
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

local function getHum(player)
    if not player or player == LocalPlayer then
        if not CurrentHum or not CurrentHum.Parent then
            local char = getChar()
            CurrentHum = char and char:FindFirstChildOfClass("Humanoid")
        end
        return CurrentHum
    end
    local char = getChar(player)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function teleportTo(cf)
    local hrp = getHRP()
    if hrp then
        hrp.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

-- Asynchronous non-blocking item acquisition
local function equipToolByName(name, count)
    count = count or 1
    if Remotes.Tool then
        for i = 1, count do
            task.spawn(function()
                pcall(function()
                    Remotes.Tool:InvokeServer("PickingTools", name)
                end)
            end)
        end
    end
end


-- [ ZxY Hub features ]
local Lighting = game:GetService("Lighting")
local StatsService = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local Loops, Timers, Feat = {}, {}, {}

local function startLoop(key, signal, fn)
    if Loops[key] then Loops[key]:Disconnect() end
    Loops[key] = signal:Connect(function(dt)
        local ok, err = pcall(fn, dt)
        if not ok then warn("[ZxY] " .. key .. ": " .. tostring(err)) end
    end)
end

local function stopLoop(key)
    if Loops[key] then
        Loops[key]:Disconnect()
        Loops[key] = nil
    end
end

local function startTimer(key, interval, fn)
    Timers[key] = (Timers[key] or 0) + 1
    local token = Timers[key]
    task.spawn(function()
        while Timers[key] == token and not Window.unloaded do
            pcall(fn)
            task.wait(interval)
        end
    end)
end

local function stopTimer(key)
    Timers[key] = (Timers[key] or 0) + 1
end

local function keep(conn)
    table.insert(ZxYHub.Connections, conn)
    return conn
end

-- A feature can be driven from several controls (tab + right sidebar) and stays in sync.
local function feature(name, fn, initial)
    Feat[name] = { fn = fn, ctrls = {}, value = initial or false }
end

local function setFeat(name, v, from)
    local f = Feat[name]
    if not f then return end
    f.value = v
    for _, c in ipairs(f.ctrls) do
        if c ~= from then pcall(function() c:Set(v, true) end) end
    end
    local ok, err = pcall(f.fn, v)
    if not ok then warn("[ZxY] " .. name .. ": " .. tostring(err)) end
end

local function bind(host, kind, name, spec)
    local ctrl
    spec.Callback = function(v) setFeat(name, v, ctrl) end
    if Feat[name] and spec.Value == nil then spec.Value = Feat[name].value end
    if kind == "toggle" then
        ctrl = host:CreateToggle(spec)
    elseif kind == "slider" then
        ctrl = host:CreateSlider(spec)
    else
        ctrl = host:CreateStepper(spec)
    end
    table.insert(Feat[name].ctrls, ctrl)
    return ctrl
end

local function cleanupAll()
    for k in pairs(Loops) do stopLoop(k) end
    for k in pairs(Timers) do stopTimer(k) end
    for name, f in pairs(Feat) do
        if f.value == true then pcall(f.fn, false) end
    end
    for _, c in ipairs(ZxYHub.Connections) do pcall(function() c:Disconnect() end) end
    ZxYHub.Connections = {}
    for p in pairs(ZxYHub.ESPObjects) do
        for _, i in pairs(ZxYHub.ESPObjects[p]) do pcall(function() i:Destroy() end) end
    end
    ZxYHub.ESPObjects = {}
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
end

---------------------------------------------------------------------- Player movement
feature("Speed", function(v)
    ZxYHub.SavedWalkSpeed = v
    local h = getHum()
    if h then h.WalkSpeed = v end
    startLoop("speedkeep", RunService.Heartbeat, function()
        local hum = getHum()
        if hum and ZxYHub.SavedWalkSpeed and hum.WalkSpeed ~= ZxYHub.SavedWalkSpeed then
            hum.WalkSpeed = ZxYHub.SavedWalkSpeed
        end
    end)
end, 16)

feature("Jump", function(v)
    ZxYHub.SavedJumpPower = v
    local h = getHum()
    if h then
        h.UseJumpPower = true
        h.JumpPower = v
    end
    startLoop("jumpkeep", RunService.Heartbeat, function()
        local hum = getHum()
        if hum and ZxYHub.SavedJumpPower and hum.JumpPower ~= ZxYHub.SavedJumpPower then
            hum.UseJumpPower = true
            hum.JumpPower = ZxYHub.SavedJumpPower
        end
    end)
end, 50)

local flyState = { bv = nil, bg = nil, speed = 60 }
feature("Fly", function(on)
    stopLoop("fly")
    if flyState.bv then flyState.bv:Destroy() flyState.bv = nil end
    if flyState.bg then flyState.bg:Destroy() flyState.bg = nil end
    local hrp, hum = getHRP(), getHum()
    if hum then hum.PlatformStand = false end
    if not on or not hrp or not hum then return end
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp
    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.P = 9e4
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp
    flyState.bv, flyState.bg = bv, bg
    hum.PlatformStand = true
    startLoop("fly", RunService.RenderStepped, function()
        local cam = Workspace.CurrentCamera
        local h = getHum()
        local dir = h and h.MoveDirection or Vector3.zero
        local look = cam.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        local vel = dir * flyState.speed
        if dir.Magnitude > 0.05 and flat.Magnitude > 0.01 then
            local fwd = dir:Dot(flat.Unit)
            vel = vel + Vector3.new(0, look.Y * fwd * flyState.speed, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, flyState.speed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, flyState.speed, 0) end
        bv.Velocity = vel
        bg.CFrame = cam.CFrame
    end)
end)

feature("FlySpeed", function(v) flyState.speed = v end, 60)

feature("Noclip", function(on)
    stopLoop("noclip")
    if not on then return end
    startLoop("noclip", RunService.Stepped, function()
        local c = getChar()
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
end)

feature("InfJump", function(on)
    stopLoop("infjump")
    if not on then return end
    startLoop("infjump", UserInputService.JumpRequest, function()
        local h = getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
end)

feature("Spin", function(on)
    stopLoop("spin")
    if not on then return end
    startLoop("spin", RunService.Heartbeat, function(dt)
        local hrp = getHRP()
        if hrp then hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(600) * dt, 0) end
    end)
end)

feature("Gravity", function(v) Workspace.Gravity = v end, 196)

-- keep movement features alive after respawn
keep(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.6)
    if Feat.Fly.value then pcall(Feat.Fly.fn, true) end
end))

---------------------------------------------------------------------- Shield
feature("AntiSit", function(on)
    ZxYHub.Toggles.AntiSeat = on
    local h = getHum()
    if h then
        h:SetStateEnabled(Enum.HumanoidStateType.Seated, not on)
        if on and h.Sit then h.Sit = false end
    end
end)

local antiAfkConn
feature("AntiAFK", function(on)
    if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
    if not on then return end
    antiAfkConn = LocalPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
end)

local lastSafe
feature("AntiVoid", function(on)
    stopTimer("antivoid")
    stopLoop("antivoid")
    if not on then return end
    startTimer("antivoid", 0.5, function()
        local hrp, hum = getHRP(), getHum()
        if hrp and hum and hrp.Position.Y > -50 and hum.FloorMaterial ~= Enum.Material.Air then
            lastSafe = hrp.CFrame
        end
    end)
    startLoop("antivoid", RunService.Heartbeat, function()
        local hrp = getHRP()
        if hrp and lastSafe and hrp.Position.Y < -250 then
            teleportTo(lastSafe + Vector3.new(0, 4, 0))
        end
    end)
end)

feature("AntiFling", function(on)
    stopLoop("antifling")
    if not on then return end
    startLoop("antifling", RunService.Stepped, function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                for _, part in ipairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                end
            end
        end
        local hrp = getHRP()
        if hrp and hrp.AssemblyLinearVelocity.Magnitude > 250 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end)

---------------------------------------------------------------------- ESP
local ESP = { highlight = false, names = false }

local function clearESP(p)
    local o = ZxYHub.ESPObjects[p]
    if o then
        for _, i in pairs(o) do pcall(function() i:Destroy() end) end
        ZxYHub.ESPObjects[p] = nil
    end
end

local function applyESP(p)
    clearESP(p)
    if p == LocalPlayer or not (ESP.highlight or ESP.names) then return end
    local char = p.Character
    if not char then return end
    local objs = {}
    if ESP.highlight then
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(140, 90, 255)
        h.OutlineColor = Color3.new(1, 1, 1)
        h.FillTransparency = 0.6
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = char
        objs.h = h
    end
    if ESP.names then
        local head = char:FindFirstChild("Head")
        if head then
            local b = Instance.new("BillboardGui")
            b.Size = UDim2.fromOffset(170, 36)
            b.StudsOffset = Vector3.new(0, 2.6, 0)
            b.AlwaysOnTop = true
            b.Adornee = head
            b.Parent = head
            local l = Instance.new("TextLabel")
            l.Size = UDim2.fromScale(1, 1)
            l.BackgroundTransparency = 1
            l.Font = Enum.Font.GothamBold
            l.TextSize = 14
            l.TextColor3 = Color3.new(1, 1, 1)
            l.TextStrokeTransparency = 0.4
            l.Text = p.DisplayName
            l.Parent = b
            objs.b = b
            objs.l = l
        end
    end
    ZxYHub.ESPObjects[p] = objs
end

local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end
    stopTimer("espdist")
    if ESP.names then
        startTimer("espdist", 0.25, function()
            local myHrp = getHRP()
            for p, o in pairs(ZxYHub.ESPObjects) do
                if o.l and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    local d = (hrp and myHrp) and math.floor((hrp.Position - myHrp.Position).Magnitude) or 0
                    o.l.Text = p.DisplayName .. "  [" .. d .. "m]"
                end
            end
        end)
    end
end

local function hookESP(p)
    keep(p.CharacterAdded:Connect(function()
        task.wait(1)
        applyESP(p)
    end))
end
for _, p in ipairs(Players:GetPlayers()) do hookESP(p) end
keep(Players.PlayerAdded:Connect(hookESP))
keep(Players.PlayerRemoving:Connect(clearESP))

feature("ESPHighlight", function(v) ESP.highlight = v refreshESP() end)
feature("ESPNames", function(v) ESP.names = v refreshESP() end)
feature("ESPAll", function(v)
    setFeat("ESPHighlight", v)
    setFeat("ESPNames", v)
end)

---------------------------------------------------------------------- Visual
local lightSaved
feature("Fullbright", function(on)
    if on then
        if not lightSaved then
            lightSaved = {
                Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
                GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
            }
        end
        startLoop("fullbright", RunService.RenderStepped, function()
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(190, 190, 190)
            Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
        end)
    else
        stopLoop("fullbright")
        if lightSaved then
            for k, v in pairs(lightSaved) do pcall(function() Lighting[k] = v end) end
        end
    end
end)

feature("NoFog", function(on)
    stopLoop("nofog")
    if on then
        startLoop("nofog", RunService.RenderStepped, function()
            Lighting.FogEnd = 1e9
            Lighting.FogStart = 1e9
        end)
    end
end)

feature("FOV", function(v)
    ZxYHub.FOV = v
    startLoop("fov", RunService.RenderStepped, function()
        local cam = Workspace.CurrentCamera
        if cam and ZxYHub.FOV then cam.FieldOfView = ZxYHub.FOV end
    end)
end, 70)

feature("Time", function(v) Lighting.ClockTime = v end, 14)

feature("Zoom", function(on)
    LocalPlayer.CameraMaxZoomDistance = on and 1000 or 128
end)

---------------------------------------------------------------------- Performance
local function fpsBoost()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    Lighting.GlobalShadows = false
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
            d.Enabled = false
        elseif d:IsA("BasePart") then
            d.CastShadow = false
        end
    end
    for _, e in ipairs(Lighting:GetChildren()) do
        if e:IsA("BlurEffect") or e:IsA("BloomEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect") then
            e.Enabled = false
        end
    end
    notify("Performance", "FPS boost applied")
end

---------------------------------------------------------------------- Teleport / Players
local savedCF
local selectedPlayer

local function selectedHRP()
    local p = getPlayerByName(selectedPlayer)
    return p and getHRP(p), p
end

feature("Spectate", function(on)
    local cam = Workspace.CurrentCamera
    if on then
        local p = getPlayerByName(selectedPlayer)
        local h = p and getHum(p)
        if h then
            cam.CameraSubject = h
        else
            notify("Players", "Pick a player first")
        end
    else
        local h = getHum()
        if h then cam.CameraSubject = h end
    end
end)

---------------------------------------------------------------------- Window + tabs
Window = CelestialUI:CreateWindow({
    Name = HUB_NAME,
    Icon = BrandLogo or "",
    Subtitle = "Celestial Syndicate  |  by Yadsan  |  brookhaven",
})

do
    local origUnload = Window.Unload
    function Window:Unload()
        if self.unloaded then return end
        pcall(cleanupAll)
        origUnload(self)
    end
    local env = (getgenv and getgenv()) or _G
    env.CelestialHubCleanup = function() Window:Unload() end
end

if not Window.Destroy then
    Window.Destroy = function(self) self:Unload() end
end

local function wrapTab(rawTab)
    return rawTab
end

local function createTab(props)
    return Window:CreateTab({ Name = props.Title or props.Name or "Tab" })
end

local Tabs = {
    Home = createTab({ Name = "Home" }),
    Main = createTab({ Name = "Main" }),
    Player = createTab({ Name = "Player" }),
    Teleport = createTab({ Name = "Teleport" }),
    ESP = createTab({ Name = "ESP" }),
    Visual = createTab({ Name = "Visual" }),
    Performance = createTab({ Name = "Performance" }),
    Players = createTab({ Name = "Players" }),
    Interface = createTab({ Name = "Interface" }),
    Shield = createTab({ Name = "Shield" }),
    Other = createTab({ Name = "Other" }),
}

-- ===== Right sidebar: live stats + quick actions =====
local Side = Window.Side
Side:CreateSection({ Name = "Live" })
local statsText = Side:CreateText({ Text = "FPS: --\nPing: --\nPlayers: --", Height = 62 })
do
    local frames, last = 0, os.clock()
    keep(RunService.RenderStepped:Connect(function() frames = frames + 1 end))
    startTimer("stats", 0.5, function()
        local now = os.clock()
        local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
        frames, last = 0, now
        local ping = 0
        pcall(function() ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        statsText:Set(string.format("FPS: %d\nPing: %d ms\nPlayers: %d / %d", fps, ping, #Players:GetPlayers(), Players.MaxPlayers))
    end)
end

Side:CreateSection({ Name = "Quick" })
bind(Side, "toggle", "Fly", { Name = "Fly" })
bind(Side, "toggle", "Noclip", { Name = "Noclip" })
bind(Side, "toggle", "InfJump", { Name = "Infinite Jump" })
bind(Side, "toggle", "ESPAll", { Name = "ESP" })
bind(Side, "toggle", "Fullbright", { Name = "Fullbright" })
bind(Side, "toggle", "AntiSit", { Name = "Anti Sit" })
bind(Side, "stepper", "Speed", { Name = "Walk speed", Min = 16, Max = 300, Step = 4 })
bind(Side, "stepper", "Jump", { Name = "Jump power", Min = 50, Max = 300, Step = 10 })
Side:CreateButton({ Name = "Reset character", Callback = function()
    local h = getHum()
    if h then h.Health = 0 end
end })

-- ===== Home =====
Tabs.Home:CreateSection({ Name = "ZxY Hub" })
Tabs.Home:CreateText({
    Name = "Celestial Syndicate",
    Text = "ZxY Hub by Yadsan. Tabs on the left, quick actions and live stats on the right. Press K to minimize or show the panel.",
})
Tabs.Home:CreateText({
    Name = "Brookhaven",
    Text = "Main has the roleplay tools. Player, Teleport, ESP, Visual and Shield work in any game.",
})

-- ===== Main (Brookhaven RP) =====
local function fireRE(key, ...)
    local r = Remotes[key]
    if not r then
        notify("Brookhaven", "Remote not found: " .. key)
        return false
    end
    local args = { ... }
    local ok, err = pcall(function() r:FireServer(table.unpack(args)) end)
    if not ok then warn("[ZxY] " .. key .. ": " .. tostring(err)) end
    return ok
end

Tabs.Main:CreateSection({ Name = "Roleplay" })
Tabs.Main:CreateInput({ Name = "Roleplay name", Placeholder = "Type a name", Callback = function(t)
    if t and t ~= "" then fireRE("RPNameText", "RolePlayName", t) notify("Main", "Roleplay name set") end
end })
Tabs.Main:CreateInput({ Name = "Roleplay bio", Placeholder = "Type a bio", Callback = function(t)
    if t and t ~= "" then fireRE("RPNameText", "RolePlayBio", t) notify("Main", "Bio set") end
end })
feature("RainbowName", function(on)
    stopTimer("rbname")
    if not on then return end
    local h = 0
    startTimer("rbname", 0.2, function()
        h = (h + 0.04) % 1
        fireRE("RPNameColor", "PickingRPNameColor", Color3.fromHSV(h, 1, 1))
    end)
end)
feature("RainbowBio", function(on)
    stopTimer("rbbio")
    if not on then return end
    local h = 0
    startTimer("rbbio", 0.2, function()
        h = (h + 0.04) % 1
        fireRE("RPNameColor", "PickingRPBioColor", Color3.fromHSV(h, 1, 1))
    end)
end)
bind(Tabs.Main, "toggle", "RainbowName", { Name = "Rainbow name", Description = "Cycles your roleplay name color." })
bind(Tabs.Main, "toggle", "RainbowBio", { Name = "Rainbow bio", Description = "Cycles your bio color." })

Tabs.Main:CreateSection({ Name = "Items" })
local itemName = ""
Tabs.Main:CreateInput({ Name = "Item name", Placeholder = "Exact item name", Callback = function(t) itemName = t or "" end })
Tabs.Main:CreateInput({ Name = "Amount", Placeholder = "25", Numeric = true, Value = tostring(ZxYHub.DupeAmount), Callback = function(n)
    ZxYHub.DupeAmount = math.clamp(math.floor(tonumber(n) or 1), 1, 100)
end })
Tabs.Main:CreateButton({ Name = "Get item", Description = "Requests the item above (amount times).", Callback = function()
    if itemName == "" then notify("Main", "Type an item name first") return end
    equipToolByName(itemName, ZxYHub.DupeAmount)
end })
Tabs.Main:CreateButton({ Name = "Clear tools", Callback = function() fireRE("ClearTools", "ClearAllTools") end })

Tabs.Main:CreateSection({ Name = "Vehicle" })
local carName = ""
Tabs.Main:CreateInput({ Name = "Vehicle name", Placeholder = "Exact vehicle name", Callback = function(t) carName = t or "" end })
Tabs.Main:CreateButton({ Name = "Spawn vehicle", Callback = function()
    if carName == "" then notify("Main", "Type a vehicle name first") return end
    fireRE("Car", "PickingCar", carName)
end })

-- ===== Player =====
Tabs.Player:CreateSection({ Name = "Movement" })
bind(Tabs.Player, "slider", "Speed", { Name = "Walk speed", Range = { 16, 300 }, Increment = 4 })
bind(Tabs.Player, "slider", "Jump", { Name = "Jump power", Range = { 50, 300 }, Increment = 10 })
bind(Tabs.Player, "toggle", "Fly", { Name = "Fly", Description = "Move with the stick; look up or down to climb. Space / Ctrl on PC." })
bind(Tabs.Player, "slider", "FlySpeed", { Name = "Fly speed", Range = { 20, 250 }, Increment = 10 })
bind(Tabs.Player, "toggle", "Noclip", { Name = "Noclip", Description = "Walk through walls." })
bind(Tabs.Player, "toggle", "InfJump", { Name = "Infinite jump" })
Tabs.Player:CreateSection({ Name = "Fun" })
bind(Tabs.Player, "toggle", "Spin", { Name = "Spin" })
bind(Tabs.Player, "slider", "Gravity", { Name = "Gravity", Range = { 20, 300 }, Increment = 10 })
Tabs.Player:CreateButton({ Name = "Reset gravity", Callback = function() setFeat("Gravity", 196) end })

-- ===== Teleport =====
Tabs.Teleport:CreateSection({ Name = "Players" })
local tpDrop = Tabs.Teleport:CreateDropdown({
    Name = "Target", Options = getPlayerList(), Callback = function(v) selectedPlayer = v end,
})
Tabs.Teleport:CreateButton({ Name = "Teleport to player", Callback = function()
    local hrp = selectedHRP()
    if hrp then teleportTo(hrp.CFrame * CFrame.new(0, 0, 3)) else notify("Teleport", "Pick a player first") end
end })
Tabs.Teleport:CreateSection({ Name = "Saved position" })
Tabs.Teleport:CreateButton({ Name = "Save position", Callback = function()
    local hrp = getHRP()
    if hrp then savedCF = hrp.CFrame notify("Teleport", "Position saved") end
end })
Tabs.Teleport:CreateButton({ Name = "Go to saved position", Callback = function()
    if savedCF then teleportTo(savedCF) else notify("Teleport", "Nothing saved yet") end
end })

-- ===== ESP =====
Tabs.ESP:CreateSection({ Name = "Players" })
bind(Tabs.ESP, "toggle", "ESPHighlight", { Name = "Highlight", Description = "Glow outline through walls." })
bind(Tabs.ESP, "toggle", "ESPNames", { Name = "Names + distance" })

-- ===== Visual =====
Tabs.Visual:CreateSection({ Name = "Camera" })
bind(Tabs.Visual, "slider", "FOV", { Name = "Field of view", Range = { 40, 120 }, Increment = 5 })
bind(Tabs.Visual, "toggle", "Zoom", { Name = "Unlimited zoom" })
Tabs.Visual:CreateSection({ Name = "World" })
bind(Tabs.Visual, "toggle", "Fullbright", { Name = "Fullbright" })
bind(Tabs.Visual, "toggle", "NoFog", { Name = "No fog" })
bind(Tabs.Visual, "slider", "Time", { Name = "Time of day", Range = { 0, 24 }, Increment = 1 })

-- ===== Performance =====
Tabs.Performance:CreateSection({ Name = "Boost" })
Tabs.Performance:CreateButton({ Name = "FPS boost", Description = "Lower quality, no shadows, particles off.", Callback = fpsBoost })
Tabs.Performance:CreateButton({ Name = "Restore quality", Callback = function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
    notify("Performance", "Quality set to automatic")
end })
if type(setfpscap) == "function" then
    Tabs.Performance:CreateInput({ Name = "FPS cap", Placeholder = "60", Numeric = true, Callback = function(n)
        pcall(setfpscap, math.clamp(math.floor(tonumber(n) or 60), 10, 1000))
    end })
end

-- ===== Players =====
Tabs.Players:CreateSection({ Name = "Player list" })
local infoText
local function updateInfo()
    local p = getPlayerByName(selectedPlayer)
    if p then
        infoText:Set(string.format("%s (@%s)\nUser ID: %d\nAccount age: %d days", p.DisplayName, p.Name, p.UserId, p.AccountAge))
    else
        infoText:Set("No player selected.")
    end
end
local plDrop = Tabs.Players:CreateDropdown({
    Name = "Player", Options = getPlayerList(), Callback = function(v) selectedPlayer = v updateInfo() end,
})
infoText = Tabs.Players:CreateText({ Name = "Info", Text = "No player selected." })
bind(Tabs.Players, "toggle", "Spectate", { Name = "Spectate", Description = "View through the selected player's camera." })
Tabs.Players:CreateButton({ Name = "Teleport to player", Callback = function()
    local hrp = selectedHRP()
    if hrp then teleportTo(hrp.CFrame * CFrame.new(0, 0, 3)) end
end })
Tabs.Players:CreateButton({ Name = "Copy user ID", Callback = function()
    local p = getPlayerByName(selectedPlayer)
    if p and type(setclipboard) == "function" then setclipboard(tostring(p.UserId)) notify("Players", "Copied") end
end })
local function refreshLists()
    local list = getPlayerList()
    tpDrop:Refresh(list)
    plDrop:Refresh(list)
end
keep(Players.PlayerAdded:Connect(refreshLists))
keep(Players.PlayerRemoving:Connect(function() task.defer(refreshLists) end))

-- ===== Interface =====
Tabs.Interface:CreateSection({ Name = "Roblox UI" })
local function coreToggle(label, coreType)
    Tabs.Interface:CreateToggle({ Name = label, Value = false, Callback = function(v)
        pcall(function() StarterGui:SetCoreGuiEnabled(coreType, not v) end)
    end })
end
coreToggle("Hide chat", Enum.CoreGuiType.Chat)
coreToggle("Hide player list", Enum.CoreGuiType.PlayerList)
coreToggle("Hide backpack", Enum.CoreGuiType.Backpack)
Tabs.Interface:CreateSection({ Name = "Panel" })
Tabs.Interface:CreateDropdown({
    Name = "Panel size", Options = { "Small", "Medium", "Large" }, Value = "Medium",
    Callback = function(v) Window:SetScale(({ Small = 0.8, Medium = 1, Large = 1.18 })[v] or 1) end,
})
Tabs.Interface:CreateToggle({ Name = "Tilt with pointer", Value = true, Callback = function(v) Window:SetTilt(v) end })

-- ===== Shield =====
Tabs.Shield:CreateSection({ Name = "Protection" })
bind(Tabs.Shield, "toggle", "AntiSit", { Name = "Anti sit", Description = "Stops you being seated." })
bind(Tabs.Shield, "toggle", "AntiAFK", { Name = "Anti AFK", Description = "Prevents the idle kick." })
bind(Tabs.Shield, "toggle", "AntiVoid", { Name = "Anti void", Description = "Returns you to solid ground if you fall out of the map." })
bind(Tabs.Shield, "toggle", "AntiFling", { Name = "Anti fling", Description = "Other players pass through you; caps runaway speed." })

-- ===== Other =====
Tabs.Other:CreateSection({ Name = "Server" })
Tabs.Other:CreateButton({ Name = "Rejoin server", Callback = function()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end })
Tabs.Other:CreateButton({ Name = "Server hop", Description = "Joins a different public server.", Callback = function()
    local ok, data = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if ok and data and data.data then
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) end)
                return
            end
        end
    end
    notify("Other", "No other server found")
end })
Tabs.Other:CreateButton({ Name = "Copy job ID", Callback = function()
    if type(setclipboard) == "function" then setclipboard(game.JobId) notify("Other", "Copied") end
end })
Tabs.Other:CreateSection({ Name = "Hub" })
Tabs.Other:CreateButton({ Name = "Unload ZxY Hub", Callback = function() Window:Unload() end })

pcall(function() Tabs.Home:Select() end)
notify("ZxY Hub", "Loaded. Press K to minimize or show.")
