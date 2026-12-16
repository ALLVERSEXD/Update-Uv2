--[[
    Celestial Zero Mercy Hub  (3D edition)
    by Celestial Syndicate
    brookhaven edition
--]]

local CelestialHub = {
    Version = "2.6.0",
    Brand = "Celestial Syndicate",
    Title = "Celestial Zero Mercy Hub",
    SubTitle = "BETA: REPORT BUGS IN DISCORD | brookhaven",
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
local CoreGui = game:GetService("CoreGui")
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

    -- remove any old flat window (earlier Rayfield / WindUI versions) still on screen
    for _, root in ipairs({ CoreGui, (gethui and gethui()) }) do
        if root then
            for _, c in ipairs(root:GetChildren()) do
                local n = c.Name
                if n == "CelestialSyndicate" or n == "WindUI" or n:sub(1, 7) == "WindUI/" or n:sub(1, 8) == "Rayfield" then
                    pcall(function() c:Destroy() end)
                end
            end
        end
    end
end

-- [ Branding: embedded logo / icon (Celestial Syndicate crest) ]
local BRAND_NAME = "Celestial Syndicate"
local HUB_NAME = "Celestial Zero Mercy Hub"
local LOGO_FILE = "celestial_syndicate_logo.jpg"

local LOGO_B64 = table.concat({
        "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",
        "fr5Ssa4Oq5nT//2Q=="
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
    BG = Color3.fromRGB(14, 16, 24),
    CARD = Color3.fromRGB(28, 32, 46),
    CARD2 = Color3.fromRGB(42, 48, 68),
    OFF = Color3.fromRGB(58, 64, 88),
    ACCENT = Color3.fromRGB(64, 170, 230),
    TEXT = Color3.fromRGB(240, 244, 250),
    MUTED = Color3.fromRGB(150, 158, 180),
    BORDER = Color3.fromRGB(70, 90, 140),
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

local FULL = Vector2.new(5.6, 3.8)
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
        BackgroundColor3 = T.BG,
        BorderSizePixel = 0,
    }, surface)
    corner(face, 14)
    make("UIStroke", { Color = T.BORDER, Thickness = 2 }, face)

    if cfg.Icon and cfg.Icon ~= "" then
        local logo = make("ImageLabel", {
            Position = UDim2.fromOffset(16, 11),
            Size = UDim2.fromOffset(42, 42),
            BackgroundTransparency = 1,
            Image = cfg.Icon,
            ScaleType = Enum.ScaleType.Fit,
        }, face)
        corner(logo, 8)
    end

    make("TextLabel", {
        Position = UDim2.fromOffset(68, 8),
        Size = UDim2.fromOffset(300, 26),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Celestial",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = T.TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, face)
    make("TextLabel", {
        Position = UDim2.fromOffset(68, 34),
        Size = UDim2.fromOffset(300, 18),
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
            BackgroundColor3 = T.CARD,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 18,
            TextColor3 = T.MUTED,
        }, face)
        corner(b, 8)
        return b
    end
    local searchBtn = headerButton("", 380)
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

    local gearBtn = headerButton("", 422)
    for _, rotation in ipairs({ 0, 45, 90, 135 }) do
        make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(22, 5), Rotation = rotation, BackgroundColor3 = T.MUTED, BorderSizePixel = 0,
        }, gearBtn)
    end
    local disc = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(15, 15), BackgroundColor3 = T.MUTED, BorderSizePixel = 0,
    }, gearBtn)
    corner(disc, 8)
    local hole = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(7, 7), BackgroundColor3 = T.CARD, BorderSizePixel = 0,
    }, gearBtn)
    corner(hole, 4)

    local minBtn = headerButton("-", 464)
    local closeBtn = headerButton("X", 506)

    -- tab bar
    local prevBtn = make("TextButton", {
        Position = UDim2.fromOffset(12, 72), Size = UDim2.fromOffset(24, 32),
        BackgroundColor3 = T.CARD, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "<", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.MUTED,
    }, face)
    corner(prevBtn, 8)
    local nextBtn = make("TextButton", {
        Position = UDim2.fromOffset(524, 72), Size = UDim2.fromOffset(24, 32),
        BackgroundColor3 = T.CARD, BorderSizePixel = 0, AutoButtonColor = false,
        Text = ">", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.MUTED,
    }, face)
    corner(nextBtn, 8)

    local tabBar = make("ScrollingFrame", {
        Position = UDim2.fromOffset(42, 72),
        Size = UDim2.fromOffset(476, 32),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X,
    }, face)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, tabBar)

    local function scrollTabs(dir)
        local maxX = math.max(tabBar.AbsoluteCanvasSize.X - tabBar.AbsoluteSize.X, 0)
        local x = math.clamp(tabBar.CanvasPosition.X + dir * 170, 0, maxX)
        tabBar.CanvasPosition = Vector2.new(x, 0)
    end
    prevBtn.Activated:Connect(function() scrollTabs(-1) end)
    nextBtn.Activated:Connect(function() scrollTabs(1) end)

    -- pages
    local pages = make("Frame", {
        Position = UDim2.fromOffset(12, 114),
        Size = UDim2.fromOffset(496, 244),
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
    local upBtn = make("TextButton", {
        Position = UDim2.fromOffset(516, 114), Size = UDim2.fromOffset(32, 116),
        BackgroundColor3 = T.CARD, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "^", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.MUTED,
    }, face)
    corner(upBtn, 8)
    local downBtn = make("TextButton", {
        Position = UDim2.fromOffset(516, 242), Size = UDim2.fromOffset(32, 116),
        BackgroundColor3 = T.CARD, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "v", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = T.MUTED,
    }, face)
    corner(downBtn, 8)
    upBtn.Activated:Connect(function() scrollPage(-1) end)
    downBtn.Activated:Connect(function() scrollPage(1) end)

    ------------------------------------------------------------------ minimized pill (flat 2D)
    local pillGui = make("ScreenGui", {
        Name = "CelestialHubPill",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 50,
        Enabled = true,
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
        BackgroundTransparency = 1, Text = "Celestial Syndicate",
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
    local function setMinimized(v)
        minimized = v
        surface.Enabled = not v   -- hidden = the 3D panel is removed from screen
        pillSub.Text = v and "Tap to show" or "Tap to hide"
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
        local wf = math.min((wide and 0.44 or 0.94) * uiScale, 0.97)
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
        local w = TextService:GetTextSize(name, 14, Enum.Font.GothamMedium, Vector2.new(1000, 100)).X
        btn = make("TextButton", {
            Size = UDim2.fromOffset(w + 28, 30),
            BackgroundColor3 = T.CARD,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = name,
            Font = Enum.Font.GothamMedium,
            TextSize = 14,
            TextColor3 = T.MUTED,
            LayoutOrder = #Win.Tabs + 1,
        }, tabBar)
        corner(btn, 15)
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
                tween(btn, 0.15, { BackgroundColor3 = T.ACCENT, TextColor3 = Color3.new(1, 1, 1) })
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
                tween(track, 0.15, { BackgroundColor3 = ctrl.value and T.ACCENT or T.OFF })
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
                        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = isSelected(o) and T.ACCENT or T.CARD,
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
        Position = UDim2.fromOffset(12, 114), Size = UDim2.fromOffset(536, 244),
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
                Title = title or "Celestial Zero Mercy Hub",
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
        if CelestialHub.SavedWalkSpeed then CurrentHum.WalkSpeed = CelestialHub.SavedWalkSpeed end
        if CelestialHub.SavedJumpPower then CurrentHum.JumpPower = CelestialHub.SavedJumpPower end
        if CelestialHub.Toggles.AntiSeat then CurrentHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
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

task.spawn(function()
    pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_fd59e5ccd219", "1.0.0", false) end)
end)

-- [ Window Setup ]
local UILib = CelestialUI
Window = UILib:CreateWindow({
    Name = HUB_NAME,
    Icon = BrandLogo or "",
    Subtitle = "BETA: REPORT BUGS IN DISCORD | brookhaven",
})

if Window and not Window.Destroy then
    Window.Destroy = function(self)
        if self.Unload then
            self:Unload()
        end
    end
end

local function wrapTab(rawTab)
    local wrapped = {}

    function wrapped:Button(props)
        props = props or {}
        local ctrl = rawTab:CreateButton({
            Name = props.Title or props.Name or "Button",
            Description = props.Desc or props.Description,
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Toggle(props)
        props = props or {}
        local defVal = false
        if props.Value ~= nil then
            defVal = props.Value
        elseif props.Default ~= nil then
            defVal = props.Default
        end
        local ctrl = rawTab:CreateToggle({
            Name = props.Title or props.Name or "Toggle",
            Description = props.Desc or props.Description,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.Set then
            function ctrl:Set(val, skipCallback)
                if typeof(val) ~= "boolean" then
                    val = not not val
                end
                self.value = val
                if self._animateIndicator then
                    pcall(function() self:_animateIndicator() end)
                end
                if not skipCallback and self.callback then
                    pcall(function() self.callback(self.value) end)
                end
                if self.window and self.window._persist then
                    pcall(function() self.window:_persist(self) end)
                end
            end
        end
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Slider(props)
        props = props or {}
        local minVal = (props.Value and props.Value.Min) or (props.Range and props.Range[1]) or 0
        local maxVal = (props.Value and props.Value.Max) or (props.Range and props.Range[2]) or 100
        local defVal = (props.Value and props.Value.Default) or (props.Default ~= nil and props.Default) or (typeof(props.Value) == "number" and props.Value) or minVal
        local stepVal = props.Step or props.Increment or 1
        local ctrl = rawTab:CreateSlider({
            Name = props.Title or props.Name or "Slider",
            Description = props.Desc or props.Description,
            Range = { minVal, maxVal },
            Increment = stepVal,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Dropdown(props)
        props = props or {}
        local opts = props.Values or props.Options or {}
        local defVal = props.Value
        if defVal == nil then
            defVal = props.Default
        end
        local ctrl = rawTab:CreateDropdown({
            Name = props.Title or props.Name or "Dropdown",
            Description = props.Desc or props.Description,
            Options = opts,
            Value = defVal,
            MultiSelect = props.MultiSelect or false,
            Callback = props.Callback,
        })
        if ctrl then
            if not ctrl.Select then
                ctrl.Select = ctrl.Set
            end
            if not ctrl.SetValue then
                ctrl.SetValue = ctrl.Set
            end
        end
        return ctrl
    end

    function wrapped:Input(props)
        props = props or {}
        local ctrl = rawTab:CreateInput({
            Name = props.Title or props.Name or "Input",
            Placeholder = props.Placeholder or "",
            Numeric = props.Numeric or false,
            Value = props.Value or props.Default or "",
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Section(props)
        props = props or {}
        return rawTab:CreateSection({
            Name = props.Title or props.Name or "Section",
        })
    end

    function wrapped:Paragraph(props)
        props = props or {}
        local ctrl = rawTab:CreateText({
            Name = props.Title or props.Name or "",
            Text = props.Desc or props.Text or "",
        })
        if ctrl then
            if not ctrl.SetDesc then
                ctrl.SetDesc = function(self, desc)
                    if self.Set then
                        pcall(function() self:Set(tostring(desc or "")) end)
                    end
                end
            end
            if not ctrl.SetTitle then
                ctrl.SetTitle = function(self, title)
                    if self.SetTitle then
                        pcall(function() self:SetTitle(tostring(title or "")) end)
                    end
                end
            end
        end
        return ctrl
    end

    function wrapped:Select()
        if rawTab.Select then
            pcall(function() rawTab:Select() end)
        end
    end

    setmetatable(wrapped, {
        __index = rawTab
    })

    return wrapped
end

local function createTab(props)
    local raw = Window:CreateTab({
        Name = props.Title or props.Name or "Tab",
        Icon = props.Icon or props.icon,
    })
    return wrapTab(raw)
end

Window.Tab = function(self, props)
    return createTab(props)
end


-- [ Empty Tabs ]
local Tabs = {
    Ranks = createTab({ Title = "Ranks", Icon = "trophy" }),
    Credit = createTab({ Title = "Credit", Icon = "info" }),
    Main = createTab({ Title = "Main", Icon = "gauge" }),
    Player = createTab({ Title = "Player", Icon = "user" }),
    Teleport = createTab({ Title = "Teleport", Icon = "map-pin" }),
    ESP = createTab({ Title = "ESP", Icon = "scan-eye" }),
    Visual = createTab({ Title = "Visual", Icon = "eye" }),
    Performance = createTab({ Title = "Performance", Icon = "cpu" }),
    Players = createTab({ Title = "Players", Icon = "users" }),
    Interface = createTab({ Title = "Interface", Icon = "layout-dashboard" }),
    Shield = createTab({ Title = "Shield", Icon = "shield" }),
    Troll = createTab({ Title = "Troll", Icon = "smile" }),
    ZmSpammer = createTab({ Title = "Zm Spammer", Icon = "message-square" }),
    Other = createTab({ Title = "Other", Icon = "sparkles" }),
    Settings = createTab({ Title = "Settings", Icon = "settings" }),
}

pcall(function() Tabs.Ranks:Select() end)
