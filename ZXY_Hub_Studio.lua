-- ZXY HUB | Celestial Syndicate | by Yadsan
-- Place this LocalScript inside StarterGui in Roblox Studio (for your own game).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("ZXYHub")
if old then old:Destroy() end

----------------------------------------------------------------
-- Theme
----------------------------------------------------------------
local Theme = {
	Bg = Color3.fromRGB(10, 11, 22),
	Panel = Color3.fromRGB(18, 20, 36),
	Card = Color3.fromRGB(26, 29, 50),
	Accent = Color3.fromRGB(150, 110, 255),
	Accent2 = Color3.fromRGB(70, 190, 255),
	Text = Color3.fromRGB(244, 246, 255),
	Sub = Color3.fromRGB(150, 158, 190),
	Stroke = Color3.fromRGB(70, 76, 120),
}

local function create(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(p, r) return create("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p) end
local function stroke(p, c, t, tr)
	return create("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, Transparency = tr or 0.45 }, p)
end
local function tween(o, t, props) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play() end

local accentUsers = {} -- {obj, prop}
local function accent(obj, prop) table.insert(accentUsers, { obj, prop }) obj[prop] = Theme.Accent end
local function setAccent(c)
	Theme.Accent = c
	for _, a in ipairs(accentUsers) do
		if a[1] and a[1].Parent then a[1][a[2]] = c end
	end
end

----------------------------------------------------------------
-- Root + floating app icon
----------------------------------------------------------------
local Gui = create("ScreenGui", { Name = "ZXYHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true }, PlayerGui)

local Icon = create("TextButton", {
	Name = "AppIcon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
	Size = UDim2.fromOffset(54, 54), BackgroundColor3 = Theme.Panel, Text = "ZXY",
	Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Theme.Text, Visible = false, ZIndex = 50,
}, Gui)
corner(Icon, 27)
local iconStroke = stroke(Icon, Theme.Accent, 2, 0)
accent(iconStroke, "Color")
create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(40, 30, 90), Color3.fromRGB(10, 40, 80)), Rotation = 45 }, Icon)

----------------------------------------------------------------
-- Main window (side panels + center)
----------------------------------------------------------------
local Main = create("Frame", {
	Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(760, 430), BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ClipsDescendants = true,
}, Gui)
corner(Main, 14)
local mainStroke = stroke(Main, Theme.Accent, 1.5, 0.2)
accent(mainStroke, "Color")
local Scale = create("UIScale", { Scale = 1 }, Main)

-- Cosmic background: gradient + twinkling stars
local Bg = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 0 }, Main)
create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 14, 40)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 16, 64)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 30, 60)),
	}), Rotation = 35,
}, Bg)

local rng = Random.new(7)
local stars = {}
for i = 1, 70 do
	local s = create("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 1,
		Size = UDim2.fromOffset(rng:NextInteger(1, 2), rng:NextInteger(1, 2)),
		Position = UDim2.fromScale(rng:NextNumber(), rng:NextNumber()),
		BackgroundTransparency = rng:NextNumber(0.3, 0.9),
	}, Bg)
	stars[i] = { s, rng:NextNumber(0.5, 2) }
end
task.spawn(function()
	while Gui.Parent do
		for _, st in ipairs(stars) do
			tween(st[1], st[2], { BackgroundTransparency = rng:NextNumber(0.1, 0.95) })
		end
		task.wait(1.5)
	end
end)

-- Top bar
local Top = create("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 5 }, Main)
create("TextLabel", {
	BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 4), Size = UDim2.fromOffset(300, 24), ZIndex = 6,
	Font = Enum.Font.GothamBlack, Text = "ZXY HUB", TextSize = 18, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, Top)
create("TextLabel", {
	BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 26), Size = UDim2.fromOffset(300, 16), ZIndex = 6,
	Font = Enum.Font.GothamMedium, Text = "CELESTIAL SYNDICATE  •  by Yadsan  •  v1.0", TextSize = 10, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left,
}, Top)

local function topBtn(txt, x)
	local b = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme.Card, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text, ZIndex = 7,
	}, Top)
	corner(b, 7)
	return b
end
local CloseBtn, MinBtn = topBtn("X", -12), topBtn("-", -46)

-- Drag
do
	local dragging, start, startPos
	Top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, startPos = true, i.Position, Main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

-- LEFT side panel: tabs
local Left = create("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 46), Size = UDim2.new(0, 150, 1, -46), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.3,
	BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 5,
}, Main)
create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Left)
create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Left)

-- RIGHT side panel: live info
local Right = create("Frame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 46), Size = UDim2.new(0, 160, 1, -46),
	BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 5,
}, Main)
create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Right)
create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Right)

local function infoCard(order, title)
	local c = create("Frame", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = Theme.Card, BorderSizePixel = 0, ZIndex = 6 }, Right)
	corner(c, 8) stroke(c)
	create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 14), Font = Enum.Font.GothamBold, Text = title, TextSize = 10, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 }, c)
	local v = create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 32), Font = Enum.Font.GothamBlack, Text = "--", TextSize = 18, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7 }, c)
	return v
end
local fpsV, pingV, plrV, timeV = infoCard(1, "FPS"), infoCard(2, "PING"), infoCard(3, "PLAYERS"), infoCard(4, "SESSION")

do
	local frames, last, born = 0, os.clock(), os.clock()
	RunService.RenderStepped:Connect(function()
		frames += 1
		if os.clock() - last >= 1 then
			fpsV.Text = tostring(frames)
			frames, last = 0, os.clock()
			local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
			pingV.Text = ok and (math.floor(ping) .. " ms") or "--"
			plrV.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
			local s = math.floor(os.clock() - born)
			timeV.Text = string.format("%02d:%02d", s // 60, s % 60)
		end
	end)
end

-- CENTER content
local Content = create("Frame", {
	Position = UDim2.fromOffset(150, 46), Size = UDim2.new(1, -310, 1, -46), BackgroundTransparency = 1, ZIndex = 4,
}, Main)

----------------------------------------------------------------
-- Tabs + widgets
----------------------------------------------------------------
local Tabs, ActiveTab = {}, nil

local function selectTab(t)
	ActiveTab = t
	for _, x in ipairs(Tabs) do
		local on = x == t
		x.Page.Visible = on
		tween(x.Button, 0.18, { BackgroundTransparency = on and 0 or 0.35, TextColor3 = on and Color3.new(1, 1, 1) or Theme.Sub })
		x.Button.BackgroundColor3 = on and Theme.Accent or Theme.Card
	end
end

local function createTab(name, icon, order)
	local btn = create("TextButton", {
		LayoutOrder = order, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.35, BorderSizePixel = 0,
		Font = Enum.Font.GothamBold, Text = "  " .. icon .. "  " .. name, TextSize = 13, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
	}, Left)
	corner(btn, 8)
	local page = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, Visible = false,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 5,
	}, Content)
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, page)
	local t = { Name = name, Button = btn, Page = page, n = 0 }
	table.insert(Tabs, t)
	btn.MouseButton1Click:Connect(function() selectTab(t) end)
	return t
end

local function card(t, h)
	t.n += 1
	local c = create("Frame", { LayoutOrder = t.n, Size = UDim2.new(1, 0, 0, h or 50), BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 6 }, t.Page)
	corner(c, 8) stroke(c)
	return c
end
local function labels(c, title, desc)
	create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -90, 0, 16), Font = Enum.Font.GothamBold, Text = title, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 }, c)
	if desc then
		create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 25), Size = UDim2.new(1, -90, 0, 16), Font = Enum.Font.GothamMedium, Text = desc, TextSize = 11, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 }, c)
	end
end

local function Section(t, text)
	t.n += 1
	create("TextLabel", { LayoutOrder = t.n, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBlack, Text = text:upper(), TextSize = 11, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6 }, t.Page)
end

local function Toggle(t, title, desc, default, cb)
	local c = card(t, 50)
	labels(c, title, desc)
	local sw = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 22), Text = "", BackgroundColor3 = Theme.Stroke, ZIndex = 7 }, c)
	corner(sw, 11)
	local knob = create("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8 }, sw)
	corner(knob, 8)
	local state = default
	local function render()
		tween(knob, 0.15, { Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) })
		tween(sw, 0.15, { BackgroundColor3 = state and Theme.Accent or Theme.Stroke })
	end
	render()
	sw.MouseButton1Click:Connect(function() state = not state render() task.spawn(cb, state) end)
	if default then task.spawn(cb, state) end
end

local function Button(t, title, desc, cb)
	local c = card(t, 50)
	labels(c, title, desc)
	local b = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(64, 26), Text = "Run", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, c)
	corner(b, 7) accent(b, "BackgroundColor3")
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
end

local function Slider(t, title, min, max, default, cb)
	local c = card(t, 58)
	create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -90, 0, 16), Font = Enum.Font.GothamBold, Text = title, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 }, c)
	local val = create("TextLabel", { AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(70, 16), Font = Enum.Font.GothamBold, Text = tostring(default), TextSize = 12, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7 }, c)
	local bar = create("Frame", { Position = UDim2.new(0, 12, 0, 38), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = Theme.Stroke, ZIndex = 7 }, c)
	corner(bar, 3)
	local fill = create("Frame", { Size = UDim2.fromScale((default - min) / (max - min), 1), ZIndex = 8 }, bar)
	corner(fill, 3) accent(fill, "BackgroundColor3")
	local hit = create("TextButton", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, -9), BackgroundTransparency = 1, Text = "", ZIndex = 9 }, bar)
	local dragging = false
	local function setFrom(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor(min + (max - min) * a + 0.5)
		fill.Size = UDim2.fromScale(a, 1)
		val.Text = tostring(v)
		cb(v)
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true setFrom(i.Position.X) end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setFrom(i.Position.X) end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

local function Note(t, text)
	local c = card(t, 40)
	create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), Font = Enum.Font.GothamMedium, Text = text, TextSize = 12, TextColor3 = Theme.Sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 }, c)
end

local function humanoid()
	local ch = LocalPlayer.Character
	return ch and ch:FindFirstChildOfClass("Humanoid")
end

----------------------------------------------------------------
-- HOME
----------------------------------------------------------------
local Home = createTab("Home", "🏠", 1)
Section(Home, "Welcome")
Note(Home, "Welcome, " .. LocalPlayer.DisplayName .. "! ZXY Hub by Yadsan.")
Note(Home, "RightControl = show / hide hub. Tap the ZXY icon to reopen.")
Section(Home, "Game")
Note(Home, "Place ID: " .. game.PlaceId)
Note(Home, "Server ID: " .. (game.JobId ~= "" and string.sub(game.JobId, 1, 18) or "Studio"))

----------------------------------------------------------------
-- PLAYER
----------------------------------------------------------------
local Player = createTab("Player", "🧍", 2)
Section(Player, "Movement")
local wantSpeed, wantJump
Slider(Player, "Walk Speed", 8, 100, 16, function(v) wantSpeed = v local h = humanoid() if h then h.WalkSpeed = v end end)
Slider(Player, "Jump Power", 25, 200, 50, function(v)
	wantJump = v
	local h = humanoid()
	if h then h.UseJumpPower = true h.JumpPower = v end
end)
Slider(Player, "Field of View", 40, 120, 70, function(v) Workspace.CurrentCamera.FieldOfView = v end)

LocalPlayer.CharacterAdded:Connect(function(ch)
	local h = ch:WaitForChild("Humanoid")
	if wantSpeed then h.WalkSpeed = wantSpeed end
	if wantJump then h.UseJumpPower = true h.JumpPower = wantJump end
end)

Section(Player, "Abilities")
local infJump = false
UserInputService.JumpRequest:Connect(function()
	local h = humanoid()
	if infJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
Toggle(Player, "Infinite Jump", "Jump again while in the air.", false, function(s) infJump = s end)
Button(Player, "Reset Character", "Respawn your character.", function()
	local h = humanoid() if h then h.Health = 0 end
end)

----------------------------------------------------------------
-- WORLD
----------------------------------------------------------------
local World = createTab("World", "🌍", 3)
Section(World, "Environment")
Slider(World, "Time of Day", 0, 24, math.floor(Lighting.ClockTime), function(v) Lighting.ClockTime = v end)
Slider(World, "Gravity", 20, 300, math.floor(Workspace.Gravity), function(v) Workspace.Gravity = v end)
Button(World, "Reset Gravity", "Back to 196.2", function() Workspace.Gravity = 196.2 end)

----------------------------------------------------------------
-- VISUALS
----------------------------------------------------------------
local Visuals = createTab("Visuals", "👁", 4)
Section(Visuals, "Lighting")
local origLight = { Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, FogEnd = Lighting.FogEnd, Shadows = Lighting.GlobalShadows }
Toggle(Visuals, "Full Bright", "Brighten the whole map.", false, function(s)
	if s then
		Lighting.Brightness = 3 Lighting.Ambient = Color3.new(1, 1, 1) Lighting.GlobalShadows = false
	else
		Lighting.Brightness = origLight.Brightness Lighting.Ambient = origLight.Ambient Lighting.GlobalShadows = origLight.Shadows
	end
end)
Toggle(Visuals, "Remove Fog", "Clear distance fog.", false, function(s)
	Lighting.FogEnd = s and 1e6 or origLight.FogEnd
end)
local bloom = Lighting:FindFirstChild("ZXYBloom") or create("BloomEffect", { Name = "ZXYBloom", Enabled = false, Intensity = 0.8, Size = 40, Threshold = 1 }, Lighting)
Toggle(Visuals, "Cosmic Glow", "Soft bloom effect.", false, function(s) bloom.Enabled = s end)

----------------------------------------------------------------
-- EXTRAS
----------------------------------------------------------------
local Extras = createTab("Extras", "✨", 5)
Section(Extras, "Teleport to Player")
do
	local plist = card(Extras, 120)
	local sc = create("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 7 }, plist)
	create("UIListLayout", { Padding = UDim.new(0, 4) }, sc)
	local function refresh()
		for _, c in ipairs(sc:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local b = create("TextButton", { Size = UDim2.new(1, -6, 0, 26), BackgroundColor3 = Theme.Panel, Font = Enum.Font.GothamMedium, Text = "  " .. p.DisplayName .. " (@" .. p.Name .. ")", TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 }, sc)
				corner(b, 6)
				b.MouseButton1Click:Connect(function()
					local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					local theirs = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if mine and theirs then mine.CFrame = theirs.CFrame * CFrame.new(0, 0, 3) end
				end)
			end
		end
	end
	refresh()
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(function() task.delay(0.2, refresh) end)
end
Section(Extras, "Server")
Button(Extras, "Rejoin", "Rejoin this server.", function()
	if game.JobId ~= "" then TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	else TeleportService:Teleport(game.PlaceId, LocalPlayer) end
end)

----------------------------------------------------------------
-- SETTINGS
----------------------------------------------------------------
local Settings = createTab("Settings", "⚙", 99)
Section(Settings, "Accent Color")
do
	local row = card(Settings, 46)
	create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8) }, row)
	create("UIPadding", { PaddingLeft = UDim.new(0, 12) }, row)
	for _, c in ipairs({
		Color3.fromRGB(150, 110, 255), Color3.fromRGB(70, 190, 255), Color3.fromRGB(65, 205, 135),
		Color3.fromRGB(255, 110, 150), Color3.fromRGB(255, 170, 60), Color3.fromRGB(220, 220, 235),
	}) do
		local sw = create("TextButton", { Size = UDim2.fromOffset(26, 26), BackgroundColor3 = c, Text = "", ZIndex = 8 }, row)
		corner(sw, 13)
		sw.MouseButton1Click:Connect(function() setAccent(c) if ActiveTab then selectTab(ActiveTab) end end)
	end
end
Section(Settings, "Menu Scale")
Slider(Settings, "Scale %", 70, 130, 100, function(v) Scale.Scale = v / 100 end)

----------------------------------------------------------------
-- Window controls
----------------------------------------------------------------
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	tween(Main, 0.2, { Size = minimized and UDim2.fromOffset(760, 46) or UDim2.fromOffset(760, 430) })
end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false Icon.Visible = true end)
Icon.MouseButton1Click:Connect(function() Main.Visible = true Icon.Visible = false end)
UserInputService.InputBegan:Connect(function(i, gp)
	if not gp and i.KeyCode == Enum.KeyCode.RightControl then
		Main.Visible = not Main.Visible
		Icon.Visible = not Main.Visible
	end
end)

selectTab(Tabs[1])
