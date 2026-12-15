--[[
	Zero Mercy | New Update
	Owner   : otc3130 and Zenex_20102
	Creator : Yadsan_GodVerse
	Discord : https://discord.gg/gW65gk7tg
]]
--I am not responsible for bans!
if _G.ZeroMercyUnload then
	pcall(_G.ZeroMercyUnload)
	task.wait(0.2)
end
local okUI, WindUI = pcall(function()
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
end)
if not okUI or not WindUI then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title    = "Zero Mercy",
			Text     = "Failed to load WindUI. Check your internet or executor.",
			Duration = 6,
		})
	end)
	error("Zero Mercy: WindUI failed to load — " .. tostring(WindUI), 0)
end
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Stats            = game:GetService("Stats")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local StarterGui       = game:GetService("StarterGui")
local Lighting         = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera
local Running        = true
local StartTime      = os.time()
local FPS, Ping      = 0, 0
local OverlayEnabled = false
local CleanScreen    = false
local AutoRejoin     = false
local ShowSpeed      = false
local AfkConnection  = nil
local AfkCount       = 0
local DefaultFOV     = Camera and Camera.FieldOfView or 70
local NamesHidden    = false
local Move = {
	WalkSpeedOn = false, WalkSpeed = 16,
	JumpOn      = false, JumpValue = 50,
	InfJump     = false,
	Fly         = false, FlySpeed  = 60,
	Noclip      = false,
	AutoJump    = false,
	Spin        = false, SpinSpeed = 5,
	Freeze      = false,
	ClickTP     = false,
	AntiVoid    = false,
	LastSafePos = nil,
}
local Esp = { Names = false, Highlight = false }
local DefaultGravity  = workspace.Gravity
local OriginalLighting = {
	Brightness    = Lighting.Brightness,
	ClockTime     = Lighting.ClockTime,
	FogEnd        = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient       = Lighting.Ambient,
}
local Waypoints = {}
local Connections = {}
local function Track(conn)
	table.insert(Connections, conn)
	return conn
end
local function HttpFetch(url)
	local req = (syn and syn.request) or request or http_request
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and res and (res.StatusCode == 200 or res.Success) then
			return res.Body
		end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	return ok and body or nil
end
local function FetchJson(url)
	local body = HttpFetch(url)
	if not body then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	return ok and data or nil
end
local function GetChar()
	return LocalPlayer.Character
end
local function GetHum()
	local char = GetChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end
local function GetHRP()
	local char = GetChar()
	return char and char:FindFirstChild("HumanoidRootPart")
end
do
	local frames, elapsed = 0, 0
	Track(RunService.RenderStepped:Connect(function(dt)
		frames  += 1
		elapsed += dt
		if elapsed >= 0.5 then
			FPS = math.floor(frames / elapsed + 0.5)
			frames, elapsed = 0, 0
		end
	end))
end
local function GetPing()
	local ok, item = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]
	end)
	if not ok or not item then return 0 end
	local okV, value = pcall(function() return item:GetValue() end)
	if okV and tonumber(value) then
		return math.floor(value + 0.5)
	end
	okV, value = pcall(function()
		return tonumber(item:GetValueString():gsub(",", "."):match("[%d%.]+"))
	end)
	return (okV and tonumber(value)) and math.floor(value + 0.5) or 0
end
local function GetSpeed()
	local root = GetHRP()
	if not root then return 0 end
	local v = root.AssemblyLinearVelocity
	return math.floor(Vector3.new(v.X, 0, v.Z).Magnitude + 0.5)
end
local function FormatTime(sec)
	sec = math.floor(sec)
	return string.format("%02d:%02d:%02d", sec // 3600, (sec % 3600) // 60, sec % 60)
end
local function Clipboard(text)
	local write = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if write then
		pcall(write, text)
		return true
	end
	return false
end
local function Notify(title, content, icon, duration)
	WindUI:Notify({
		Title    = title,
		Content  = content,
		Icon     = icon or "info",
		Duration = duration or 3,
	})
end
local function CopyWithToast(text, label)
	if Clipboard(text) then
		Notify("Copied", label, "copy", 2)
	else
		Notify("Failed", "Clipboard is not available in this executor", "circle-alert", 3)
	end
end
local HISTORY_FILE = "ZeroMercy/history.json"
local History = {}
local function LoadHistory()
	pcall(function()
		if isfile and isfile(HISTORY_FILE) then
			local data = HttpService:JSONDecode(readfile(HISTORY_FILE))
			if type(data) == "table" then History = data end
		end
	end)
end
local function SaveHistory()
	pcall(function()
		if writefile then
			if makefolder and not (isfolder and isfolder("ZeroMercy")) then
				makefolder("ZeroMercy")
			end
			writefile(HISTORY_FILE, HttpService:JSONEncode(History))
		end
	end)
end
local function PushHistory()
	if game.JobId == "" then return end
	table.insert(History, 1, {
		jobId   = game.JobId,
		placeId = game.PlaceId,
		time    = os.time(),
	})
	while #History > 10 do table.remove(History) end
	SaveHistory()
end
LoadHistory()
local Overlay = Instance.new("ScreenGui")
Overlay.Name           = "ZeroMercy_Overlay"
Overlay.ResetOnSpawn   = false
Overlay.IgnoreGuiInset = true
Overlay.DisplayOrder   = 999
local Box = Instance.new("Frame")
Box.AnchorPoint            = Vector2.new(0.5, 0)
Box.Position               = UDim2.new(0.5, 0, 0, 6)
Box.Size                   = UDim2.fromOffset(230, 28)
Box.BackgroundColor3       = Color3.fromRGB(12, 12, 16)
Box.BackgroundTransparency = 0.2
Box.BorderSizePixel        = 0
Box.Parent                 = Overlay
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent       = Box
local Stroke = Instance.new("UIStroke")
Stroke.Color        = Color3.fromRGB(90, 90, 105)
Stroke.Transparency = 0.5
Stroke.Parent       = Box
local Label = Instance.new("TextLabel")
Label.BackgroundTransparency = 1
Label.Size       = UDim2.fromScale(1, 1)
Label.Font       = Enum.Font.GothamBold
Label.TextSize   = 14
Label.TextColor3 = Color3.fromRGB(240, 240, 245)
Label.Text       = "FPS --  ·  PING --"
Label.Parent     = Box
pcall(function()
	local parent = (gethui and gethui()) or game:GetService("CoreGui")
	local old = parent:FindFirstChild("ZeroMercy_Overlay")
	if old then old:Destroy() end
end)
if not pcall(function()
	Overlay.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end) then
	Overlay.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
local function SyncOverlay()
	Box.Visible = OverlayEnabled and not CleanScreen
end
local Cross = Instance.new("ScreenGui")
Cross.Name           = "ZeroMercy_Crosshair"
Cross.ResetOnSpawn   = false
Cross.IgnoreGuiInset = true
Cross.DisplayOrder   = 998
Cross.Enabled        = false
pcall(function()
	Cross.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not Cross.Parent then Cross.Parent = LocalPlayer:WaitForChild("PlayerGui") end
local CrossColor = Color3.fromRGB(255, 255, 255)
local CrossSize  = 8
local CrossStyle = "Cross"
local CrossParts = {}
local function RebuildCrosshair()
	for _, p in ipairs(CrossParts) do p:Destroy() end
	table.clear(CrossParts)
	local function part(w, h, dx, dy)
		local f = Instance.new("Frame")
		f.AnchorPoint      = Vector2.new(0.5, 0.5)
		f.Position         = UDim2.new(0.5, dx, 0.5, dy)
		f.Size             = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = CrossColor
		f.BorderSizePixel  = 0
		f.Parent           = Cross
		table.insert(CrossParts, f)
		return f
	end
	if CrossStyle == "Dot" then
		local d = part(CrossSize, CrossSize, 0, 0)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = d
	else
		local gap, len, thick = 4, CrossSize, 2
		part(len, thick, -(gap + len // 2), 0)
		part(len, thick,  (gap + len // 2), 0)
		part(thick, len, 0, -(gap + len // 2))
		part(thick, len, 0,  (gap + len // 2))
	end
end
RebuildCrosshair()
local function ApplyMovement()
	local hum = GetHum()
	if not hum then return end
	if Move.WalkSpeedOn then hum.WalkSpeed = Move.WalkSpeed end
	if Move.JumpOn then
		if hum.UseJumpPower then hum.JumpPower = Move.JumpValue
		else hum.JumpHeight = Move.JumpValue end
	end
end
local function ResetMovement()
	local hum = GetHum()
	if hum then
		hum.WalkSpeed = 16
		if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
	end
end
Track(LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.5)
	if Running then ApplyMovement() end
end))
Track(UserInputService.JumpRequest:Connect(function()
	if Running and Move.InfJump then
		local hum = GetHum()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))
local flyBV, flyGyro
local function StopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyGyro then flyGyro:Destroy() flyGyro = nil end
	local hum = GetHum()
	if hum then hum.PlatformStand = false end
end
Track(RunService.RenderStepped:Connect(function()
	if not Running or not Move.Fly then return end
	local hrp, hum = GetHRP(), GetHum()
	if not hrp or not hum then return end
	if not flyBV or flyBV.Parent ~= hrp then
		StopFly()
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = hrp
		flyGyro = Instance.new("BodyGyro")
		flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyGyro.P = 9e4
		flyGyro.Parent = hrp
		hum.PlatformStand = true
	end
	local cam = workspace.CurrentCamera
	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
	flyBV.Velocity = (dir.Magnitude > 0 and dir.Unit or Vector3.zero) * Move.FlySpeed
	flyGyro.CFrame = cam.CFrame
end))
local NoclipParts = {}
local function HookNoclipCache(char)
	table.clear(NoclipParts)
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(NoclipParts, part)
		end
	end
	Track(char.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then table.insert(NoclipParts, d) end
	end))
end
if GetChar() then HookNoclipCache(GetChar()) end
Track(LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.3)
	if Running then HookNoclipCache(char) end
end))
Track(RunService.Stepped:Connect(function()
	if not Running or not Move.Noclip then return end
	for _, part in ipairs(NoclipParts) do
		if part.Parent and part.CanCollide then
			part.CanCollide = false
		end
	end
end))
local spinBAV
local function SetSpin(state)
	Move.Spin = state
	if state then
		local hrp = GetHRP()
		if hrp then
			spinBAV = Instance.new("BodyAngularVelocity")
			spinBAV.MaxTorque = Vector3.new(0, 9e9, 0)
			spinBAV.AngularVelocity = Vector3.new(0, Move.SpinSpeed, 0)
			spinBAV.Parent = hrp
		end
	elseif spinBAV then
		spinBAV:Destroy()
		spinBAV = nil
	end
end
task.spawn(function()
	while Running do
		task.wait(1)
		local hrp, hum = GetHRP(), GetHum()
		if hrp and hum and hum.FloorMaterial ~= Enum.Material.Air then
			Move.LastSafePos = hrp.CFrame
		end
	end
end)
Track(RunService.Heartbeat:Connect(function()
	if not Running or not Move.AntiVoid then return end
	local hrp = GetHRP()
	if hrp and hrp.Position.Y < (workspace.FallenPartsDestroyHeight or -500) + 50 then
		if Move.LastSafePos then
			hrp.CFrame = Move.LastSafePos + Vector3.new(0, 5, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	end
end))
local EspObjects = {}
local function RemoveEsp(player)
	local obj = EspObjects[player]
	if obj then
		if obj.highlight then pcall(function() obj.highlight:Destroy() end) end
		if obj.billboard then pcall(function() obj.billboard:Destroy() end) end
		EspObjects[player] = nil
	end
end
local function CreateEsp(player)
	if player == LocalPlayer then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	RemoveEsp(player)
	local obj = {}
	if Esp.Highlight then
		local hl = Instance.new("Highlight")
		hl.FillColor = Color3.fromRGB(255, 80, 80)
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.6
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = char
		hl.Parent = char
		obj.highlight = hl
	end
	if Esp.Names then
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(0, 200, 0, 40)
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = hrp
		bb.Parent = hrp
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextStrokeTransparency = 0.3
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.Name = "ESPLabel"
		label.Parent = bb
		obj.billboard = bb
	end
	EspObjects[player] = obj
end
local function RefreshAllEsp()
	for _, p in ipairs(Players:GetPlayers()) do
		if Esp.Names or Esp.Highlight then CreateEsp(p) else RemoveEsp(p) end
	end
end
local function ClearAllEsp()
	for player in pairs(EspObjects) do RemoveEsp(player) end
end
Track(RunService.Heartbeat:Connect(function()
	if not Running or not Esp.Names then return end
	local myHRP = GetHRP()
	if not myHRP then return end
	for player, obj in pairs(EspObjects) do
		if obj.billboard and obj.billboard.Parent then
			local label = obj.billboard:FindFirstChild("ESPLabel")
			local tHRP = obj.billboard.Adornee
			if label and tHRP then
				local dist = math.floor((tHRP.Position - myHRP.Position).Magnitude)
				label.Text = player.DisplayName .. " [" .. dist .. "m]"
			end
		end
	end
end))
local function HookEspRespawn(p)
	Track(p.CharacterAdded:Connect(function()
		task.wait(1)
		if Running and (Esp.Names or Esp.Highlight) then CreateEsp(p) end
	end))
end
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then HookEspRespawn(p) end
end
local function Rejoin()
	local ok, err = pcall(function()
		if #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end)
	if not ok then
		Notify("Error", tostring(err), "circle-alert", 5)
	end
end
local HopMinPlayers = 0
local function ServerHop()
	local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
		.. "/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"
	local data = FetchJson(url)
	if not data or not data.data then
		Notify("Error", "Could not fetch the server list", "circle-alert", 4)
		return
	end
	local candidates = {}
	for _, server in ipairs(data.data) do
		if server.id ~= game.JobId and server.playing and server.maxPlayers
			and server.playing < server.maxPlayers
			and server.playing >= HopMinPlayers then
			table.insert(candidates, server.id)
		end
	end
	if #candidates == 0 then
		Notify("Empty", "No servers matching the filter", "circle-alert", 4)
		return
	end
	PushHistory()
	Notify("Server Hop", "Jumping to another server...", "shuffle", 3)
	TeleportService:TeleportToPlaceInstance(game.PlaceId, candidates[math.random(1, #candidates)], LocalPlayer)
end
local function ReturnToPrevious()
	local prev = History[1]
	if not prev then
		Notify("History", "No previous server recorded", "circle-alert", 3)
		return
	end
	if prev.jobId == game.JobId then
		table.remove(History, 1)
		prev = History[1]
		if not prev then
			Notify("History", "No previous server recorded", "circle-alert", 3)
			return
		end
	end
	Notify("History", "Returning to previous server...", "undo-2", 3)
	local ok = pcall(function()
		TeleportService:TeleportToPlaceInstance(prev.placeId, prev.jobId, LocalPlayer)
	end)
	if not ok then
		Notify("Error", "That server is probably gone", "circle-alert", 4)
	end
end
local function Respawn()
	local char = GetChar()
	if not char then
		Notify("No character", "Wait for the respawn", "circle-alert", 3)
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	else
		pcall(function() char:BreakJoints() end)
	end
end
local function SetNamesHidden(state)
	NamesHidden = state
	for _, plr in ipairs(Players:GetPlayers()) do
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.DisplayDistanceType = state
					and Enum.HumanoidDisplayDistanceType.None
					or Enum.HumanoidDisplayDistanceType.Viewer
			end)
		end
	end
end
local Window = WindUI:CreateWindow({
	Title        = "Zero Mercy",
	Icon         = "zap",
	Author       = "by Yadsan_GodVerse",
	Folder       = "ZeroMercy",
	Size         = UDim2.fromOffset(580, 460),
	Theme        = "Dark",
	Transparent  = true,
	SideBarWidth = 165,
	User = {
		Enabled   = true,
		Anonymous = false,
		Callback  = function()
			CopyWithToast(LocalPlayer.Name, "@" .. LocalPlayer.Name)
		end,
	},
})
pcall(function()
	Window:Tag({ Title = "@" .. LocalPlayer.Name, Icon = "user", Border = true })
end)
local ChatSection = Window:Section({ Title = "General", Icon = "message-circle", Opened = true })
local RanksTab  = ChatSection:Tab({ Title = "Ranks",  Icon = "trophy" })
local CreditTab = ChatSection:Tab({ Title = "Credit", Icon = "info" })
local MainTab = Window:Tab({ Title = "Main",        Icon = "gauge" })
local MovTab  = Window:Tab({ Title = "Player",      Icon = "user" })
local TPTab   = Window:Tab({ Title = "Teleport",    Icon = "map-pin" })
local ESPTab  = Window:Tab({ Title = "ESP",         Icon = "scan-eye" })
local VisTab  = Window:Tab({ Title = "Visual",      Icon = "eye" })
local PerfTab = Window:Tab({ Title = "Performance", Icon = "cpu" })
local PlrTab  = Window:Tab({ Title = "Players",     Icon = "users" })
local UITab   = Window:Tab({ Title = "Interface",   Icon = "layout-dashboard" })
Window:SelectTab(1)
pcall(function()
	Window:Tag({ Title = "New Update", Icon = "sparkles", Border = true })
end)
local Config
pcall(function()
	Config = Window.ConfigManager:CreateConfig("zero_mercy")
end)
;(function()
	local BASE    = "https://onlinechat-dbe37-default-rtdb.asia-southeast1.firebasedatabase.app"
	local DISCORD = "https://discord.gg/gW65gk7tg"
	local ROLES   = { Yadsan_GodVerse = "Creator", otc3130 = "Owner", Zenex_20102 = "Owner" }
	local STAFF   = { "Yadsan_GodVerse", "otc3130", "Zenex_20102" }
	local AdminList = { "HutaoCute_YTB", "Roblox" }
	local function RoleOf(name)
		local key = name:lower()
		for user, role in pairs(ROLES) do
			if user:lower() == key then return role end
		end
		for _, user in ipairs(AdminList) do
			if user:lower() == key then return "Admin" end
		end
	end
	local ROLE_COLOR = {
		Admin   = Color3.fromRGB(80, 220, 140),
		Creator = Color3.fromRGB(255, 200, 40),
		Owner   = Color3.fromRGB(255, 90, 110),
		Member  = Color3.fromRGB(235, 235, 245),
	}
	local BG     = Color3.fromRGB(30, 30, 32)
	local CARD   = Color3.fromRGB(46, 46, 50)
	local ACCENT = Color3.fromRGB(92, 92, 100)
	local BLUE   = Color3.fromRGB(32, 99, 235)
	local WHITE  = Color3.fromRGB(240, 240, 248)
	local GREY   = Color3.fromRGB(145, 145, 165)

	local function New(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function Round(o, r) New("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
	local function Text(parent, props)
		local base = {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
			TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
		for k, v in pairs(props) do base[k] = v end
		return New("TextLabel", base, parent)
	end
	local function Button(parent, props, callback)
		local base = {
			BackgroundColor3 = CARD, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
			TextSize = 12, TextColor3 = WHITE, AutoButtonColor = true,
		}
		for k, v in pairs(props) do base[k] = v end
		local b = New("TextButton", base, parent)
		Round(b)
		if callback then Track(b.Activated:Connect(callback)) end
		return b
	end
	local function Scroll(parent, props)
		local base = {
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}
		for k, v in pairs(props) do base[k] = v end
		return New("ScrollingFrame", base, parent)
	end
	local function List(parent, pad)
		New("UIListLayout", { Padding = UDim.new(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
	end
	local function Clear(parent)
		for _, c in ipairs(parent:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
	end
	local function Head(id)
		return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150"
	end
	local function Request(method, url, data)
		local req = (syn and syn.request) or request or http_request
		if not req then return false end
		local ok, res = pcall(req, {
			Url = url, Method = method,
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(data),
		})
		return ok and res and (res.StatusCode == 200 or res.Success) and true or false
	end
	local function Read(url)
		local body = HttpFetch(url)
		if not body then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok or (data ~= nil and (type(data) ~= "table" or data.error)) then return false end
		return true, data
	end

	-- pages live inside the hub tabs; a popup is used only if the tab container is missing
	local function Page(tab, name)
		local container
		pcall(function() container = tab.UIElements.ContainerFrame end)
		if typeof(container) == "Instance" and container:IsA("GuiObject") then
			local page = New("Frame", { Name = name, BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 300), LayoutOrder = 1 }, container)
			local function Fit()
				local scale = page.AbsoluteSize.Y / page.Size.Y.Offset
				if scale <= 0 or container.AbsoluteSize.Y <= 0 then return end
				local height = math.max(260, math.floor(container.AbsoluteSize.Y / scale) - 16)
				if math.abs(height - page.Size.Y.Offset) > 2 then
					page.Size = UDim2.new(1, 0, 0, height)
				end
			end
			Track(container:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit))
			Track(page:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit))
			task.defer(Fit)
			return page
		end
		local parent = LocalPlayer:WaitForChild("PlayerGui")
		pcall(function() parent = (gethui and gethui()) or game:GetService("CoreGui") end)
		local gui = New("ScreenGui", { Name = "ZeroMercy_" .. name, ResetOnSpawn = false,
			DisplayOrder = 1000, Enabled = false }, parent)
		Track({ Disconnect = function() gui:Destroy() end })
		local popup = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(410, 340), BackgroundColor3 = BG, Active = true }, gui)
		Round(popup, 12)
		Button(popup, { Text = "X", Position = UDim2.new(1, -34, 0, 6), Size = UDim2.fromOffset(28, 24) },
			function() gui.Enabled = false end)
		tab:Button({ Title = "Open " .. name, Callback = function() gui.Enabled = true end })
		return New("Frame", { BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 1, -42) }, popup)
	end
	local pages = { Ranks = Page(RanksTab, "Ranks"), Credit = Page(CreditTab, "Credit") }

	-- RANKS
	local Search = New("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = CARD, BorderSizePixel = 0,
		Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = WHITE, Text = "", ClearTextOnFocus = false,
		PlaceholderText = "Search by nickname or @username...", PlaceholderColor3 = GREY }, pages.Ranks)
	Round(Search)
	local Board = Scroll(pages.Ranks, { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36) })
	List(Board, 6)
	local Members, staffIds, savedMinutes = {}, {}, nil

	local function Level(minutes)
		return math.min(100, 1 + math.floor(minutes / 30))
	end

	local Profile = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG, Visible = false, ZIndex = 5, Active = true }, pages.Ranks)
	local function OpenProfile(m)
		Clear(Profile)
		local holder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, Profile)
		New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(160, 160),
			Image = "rbxthumb://type=Avatar&id=" .. m.id .. "&w=420&h=420" }, holder)
		local role = RoleOf(m.name) or "Member"
		local lines = {
			{ m.display, ROLE_COLOR[role], 16 },
			{ "@" .. m.name, GREY, 12 },
			{ role .. (m.minutes and ("  |  Level " .. Level(m.minutes)) or ""), WHITE, 13 },
		}
		for i, l in ipairs(lines) do
			Text(holder, { Text = l[1], TextColor3 = l[2], TextSize = l[3], TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 160 + (i - 1) * 20), Size = UDim2.new(1, 0, 0, 20) })
		end
		Button(holder, { Text = "Copy profile link", BackgroundColor3 = ACCENT,
			Position = UDim2.new(0.5, -135, 1, -32), Size = UDim2.fromOffset(130, 28) },
			function() CopyWithToast("https://www.roblox.com/users/" .. m.id .. "/profile", "Profile link") end)
		Button(holder, { Text = "Back", Position = UDim2.new(0.5, 5, 1, -32), Size = UDim2.fromOffset(130, 28) },
			function() Profile.Visible = false end)
		Profile.Visible = true
	end

	local function Draw()
		Clear(Board)
		local query = Search.Text:lower():gsub("^@", "")
		local order, known = 0, {}
		local function Header(text, color)
			order = order + 1
			Text(Board, { LayoutOrder = order, Text = text, TextColor3 = color, TextSize = 12, Size = UDim2.new(1, -6, 0, 18) })
		end
		local function Card(rank, m)
			if query ~= "" and not (m.name:lower():find(query, 1, true) or m.display:lower():find(query, 1, true)) then return end
			order = order + 1
			local role = RoleOf(m.name) or "Member"
			local card = New("Frame", { LayoutOrder = order, BackgroundColor3 = CARD, Size = UDim2.new(1, -6, 0, 52) }, Board)
			Round(card, 10)
			Text(card, { Text = tostring(rank), TextColor3 = GREY, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0, 26, 1, 0) })
			local img = New("ImageLabel", { BackgroundColor3 = BG, Position = UDim2.fromOffset(36, 6),
				Size = UDim2.fromOffset(40, 40), Image = Head(m.id) }, card)
			Round(img, 20)
			Text(card, { Text = (role ~= "Member" and ("[" .. role:upper() .. "] ") or "") .. m.display, TextColor3 = ROLE_COLOR[role],
				Position = UDim2.fromOffset(84, 7), Size = UDim2.new(1, -170, 0, 18) })
			Text(card, { Text = "@" .. m.name .. (m.minutes and ("  •  Lv " .. Level(m.minutes)) or ""), TextColor3 = GREY, TextSize = 11,
				Position = UDim2.fromOffset(84, 27), Size = UDim2.new(1, -170, 0, 16) })
			Button(card, { Text = "View", BackgroundColor3 = ACCENT,
				Position = UDim2.new(1, -76, 0.5, -12), Size = UDim2.fromOffset(68, 24) },
				function() OpenProfile(m) end)
		end

		local rank = 0
		for _, section in ipairs({ { "Creator", "👑 CREATOR" }, { "Owner", "⭐ OWNERS" } }) do
			Header(section[2], ROLE_COLOR[section[1]])
			for _, name in ipairs(STAFF) do
				if ROLES[name] == section[1] then
					local found
					for _, m in ipairs(Members) do
						if m.name == name then found = m end
					end
					if not found and staffIds[name] then found = { id = staffIds[name], name = name, display = name } end
					if found then
						known[name] = true
						rank = rank + 1
						Card(rank, found)
					end
				end
			end
		end
		Header("👤 MEMBERS — ranked by level (" .. #Members .. " total)", GREY)
		for _, m in ipairs(Members) do
			if not known[m.name] and rank < 100 then
				rank = rank + 1
				Card(rank, m)
			end
		end
	end

	local function LoadBoard()
		local ok, data = Read(BASE .. "/members.json")
		if not ok then return end
		local list = {}
		for id, m in pairs(data or {}) do
			if tonumber(id) and type(m) == "table" and type(m.name) == "string" and m.name:match("^[%w_]+$") then
				-- display name comes from the database: only trust it for people in this server
				local plr = Players:GetPlayerByUserId(tonumber(id))
				table.insert(list, {
					id = tonumber(id), name = m.name,
					display = plr and plr.DisplayName or m.name,
					minutes = tonumber(m.minutes) or 0,
				})
			end
		end
		table.sort(list, function(a, b) return a.minutes > b.minutes end)
		Members = list
		Draw()
	end

	local function SaveMe()
		local url = BASE .. "/members/" .. LocalPlayer.UserId .. ".json"
		if not savedMinutes then
			local ok, data = Read(url)
			if not ok then return end
			savedMinutes = data and tonumber(data.minutes) or 0
		end
		Request("PUT", url, {
			name = LocalPlayer.Name, display = LocalPlayer.DisplayName,
			minutes = savedMinutes + math.floor((os.time() - StartTime) / 60),
		})
	end

	Track(Search:GetPropertyChangedSignal("Text"):Connect(Draw))
	Track(Search.FocusLost:Connect(function(enter)
		local query = Search.Text:match("^%s*@?(.-)%s*$")
		if not enter or query == "" then return end
		local q = query:lower()
		for _, m in ipairs(Members) do
			if m.name:lower() == q or m.display:lower() == q then return OpenProfile(m) end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Name:lower() == q or p.DisplayName:lower() == q then
				return OpenProfile({ id = p.UserId, name = p.Name, display = p.DisplayName })
			end
		end
		local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(query) end)
		if ok and id then
			OpenProfile({ id = id, name = query, display = query })
		else
			Notify("Profile", "No user found", "circle-alert", 3)
		end
	end))

-- CREDIT
	local Credits = Scroll(pages.Credit, { Size = UDim2.fromScale(1, 1) })
	List(Credits, 2)
	local rows = {
		{ "ZERO MERCY ⚡", ROLE_COLOR.Creator, 20 },
		{ "NEW UPDATE", ACCENT, 13 },
		{ " ", WHITE, 8 },
		{ "CREATOR - Universe_DaddyXD 👑", ROLE_COLOR.Creator, 15 },
		{ "OWNER - ZMOWNER_SHAFI ⭐", ROLE_COLOR.Owner, 15 },
		{ "OWNER - ZM_ZENEX 🔥", Color3.fromRGB(80, 200, 255), 15 },
		{ " ", WHITE, 8 },
		{ "---BROTHER 👤---", WHITE, 15 },
		{ "CsX_Luffy", WHITE, 14 },
		{ " ", WHITE, 8 },
		{ "---LEADERS 💫---", Color3.fromRGB(80, 170, 255), 15 },
		{ "ZM_LUFFY", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_UMAIR", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_ALPHA", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_BRAND", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_SHIV", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_BUNNY", Color3.fromRGB(80, 170, 255), 14 },
		{ "ZM_TALHA", Color3.fromRGB(80, 170, 255), 14 },
		{ " ", WHITE, 8 },
	}
	for i, r in ipairs(rows) do
		Text(Credits, { LayoutOrder = i, Text = r[1], TextColor3 = r[2], TextSize = r[3],
			TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, r[3] + 8) })
	end
	Button(Credits, { LayoutOrder = #rows + 1, Text = "Copy Discord invite", BackgroundColor3 = ACCENT,
		Size = UDim2.new(1, 0, 0, 32) }, function() CopyWithToast(DISCORD, "Discord invite") end)

	task.spawn(function()
		for _, name in ipairs(STAFF) do
			local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
			if ok then staffIds[name] = id end
		end
		Draw()
		while Running do
			SaveMe()
			LoadBoard()
			task.wait(60)
		end
	end)
end)()
do
	
	local MARK = "`~ Zero•Mercy Anti Stealer Is Enabled ~`"
	local enabled, prevBio, warned = false, nil, false

	-- Life Together RP uses the game's Net module, Brookhaven uses a remote
	local function SendBio(text)
		local RS = game:GetService("ReplicatedStorage")
		local folder = RS:FindFirstChild("RE")
		local remote = folder and folder:FindFirstChild("1RPNam1eTex1t")
		if remote then
			return (pcall(function() remote:FireServer("RolePlayBio", text) end))
		end
		return (pcall(function()
			local send = getgenv and getgenv().Send
			if not send then
				local base = RS:FindFirstChild("Modules", true)
				send = require(base).net.send
			end
			send("bio", text)
		end))
	end

	local function SetAntiStealer(v)
		if v == enabled then return end
		enabled = v
		if v then
			local current = LocalPlayer:GetAttribute("bio")
			if type(current) == "string" and current ~= MARK then prevBio = current end
			if SendBio(MARK) then
				Notify("Zero Mercy", "~ Zero•Mercy Anti Stealer Is Enabled ~", "shield", 6)
			elseif not warned then
				warned = true
				Notify("Zero Mercy", "Bio could not be set in this game", "circle-alert", 4)
			end
		elseif prevBio then
			SendBio(prevBio)
		end
	end

	MainTab:Toggle({
		Title = "Anti Stealer bio",
		Desc  = "Shows the Zero Mercy tag in your bio",
		Icon  = "shield",
		Value = true,
		Callback = SetAntiStealer,
	})
	Track({ Disconnect = function() SetAntiStealer(false) end })
	task.spawn(function()
		SetAntiStealer(true)
		local lastNotice = 0
		while Running do
			task.wait(1)
			local current = LocalPlayer:GetAttribute("bio")
			if enabled and Running and type(current) == "string" and current ~= MARK then
				if SendBio(MARK) and os.clock() - lastNotice > 5 then
					lastNotice = os.clock()
					Notify("Zero Mercy", "Bio was changed, reverted back.", "shield", 3)
				end
			end
		end
	end)
end
MainTab:Section({ Title = "Stats" })
local Info = MainTab:Paragraph({
	Title     = "FPS: --   ·   Ping: -- ms",
	Desc      = "Measuring...",
	Image     = "activity",
	ImageSize = 22,
})
MainTab:Toggle({
	Title = "On-screen overlay",
	Desc  = "FPS and ping counter on top of the game",
	Icon  = "monitor",
	Value = false,
	Callback = function(state)
		OverlayEnabled = state
		SyncOverlay()
	end,
})
MainTab:Toggle({
	Flag  = "SpeedInOverlay",
	Title = "Show speed in overlay",
	Desc  = "Horizontal speed of your character (studs/s)",
	Icon  = "gauge",
	Value = false,
	Callback = function(state)
		ShowSpeed = state
		Box.Size = UDim2.fromOffset(state and 300 or 230, 28)
	end,
})
MainTab:Section({ Title = "This game" })
local GameInfo = MainTab:Paragraph({
	Title     = "Game info",
	Desc      = "Press the button to load",
	Image     = "info",
	ImageSize = 22,
	Buttons   = {
		{
			Title = "Load",
			Icon  = "download",
			Callback = function()
				task.spawn(function()
					local data = FetchJson("https://games.roblox.com/v1/games?universeIds=" .. game.GameId)
					local g = data and data.data and data.data[1]
					if not g then
						Notify("Error", "Could not load game info", "circle-alert", 3)
						return
					end
					pcall(function()
						GameInfo:SetTitle(tostring(g.name))
						GameInfo:SetDesc(string.format(
							"by %s  ·  playing now: %s  ·  visits: %s  ·  created: %s",
							tostring(g.creator and g.creator.name or "?"),
							tostring(g.playing or "?"),
							tostring(g.visits or "?"),
							tostring(g.created and g.created:sub(1, 10) or "?")
						))
					end)
				end)
			end,
		},
	},
})
MainTab:Section({ Title = "Server" })
MainTab:Button({
	Title = "Rejoin",
	Desc  = "Reconnect to this same server",
	Icon  = "refresh-cw",
	Callback = function()
		Notify("Rejoin", "Reconnecting...", "refresh-cw", 2)
		PushHistory()
		task.wait(0.3)
		Rejoin()
	end,
})
MainTab:Button({
	Title = "Server Hop",
	Desc  = "Teleport to a random different server",
	Icon  = "shuffle",
	Callback = ServerHop,
})
MainTab:Slider({
	Flag  = "HopMinPlayers",
	Title = "Hop filter: minimum players",
	Desc  = "0 = any server, higher = livelier servers",
	Step  = 1,
	Value = { Min = 0, Max = 30, Default = 0 },
	Callback = function(value) HopMinPlayers = value end,
})
MainTab:Button({
	Title = "Return to previous server",
	Desc  = "Go back to where you were before the last hop",
	Icon  = "undo-2",
	Callback = ReturnToPrevious,
})
MainTab:Toggle({
	Flag  = "AutoRejoin",
	Title = "Auto-rejoin on disconnect",
	Desc  = "Catches the 'Disconnected' prompt and joins back",
	Icon  = "plug-zap",
	Value = false,
	Callback = function(state) AutoRejoin = state end,
})
MainTab:Section({ Title = "Copy" })
MainTab:Button({
	Title = "Copy JobId",
	Icon  = "copy",
	Callback = function() CopyWithToast(game.JobId, "Server JobId") end,
})
MainTab:Button({
	Title = "Copy PlaceId",
	Icon  = "copy",
	Callback = function() CopyWithToast(tostring(game.PlaceId), "PlaceId") end,
})
MainTab:Button({
	Title = "Copy game link",
	Icon  = "link",
	Callback = function()
		CopyWithToast("https://www.roblox.com/games/" .. game.PlaceId, "Game link")
	end,
})
MainTab:Button({
	Title = "Copy invite link",
	Desc  = "Web link that joins this exact server",
	Icon  = "link",
	Callback = function()
		CopyWithToast(
			"https://www.roblox.com/games/start?placeId=" .. game.PlaceId
				.. "&gameInstanceId=" .. game.JobId,
			"Invite link"
		)
	end,
})
MainTab:Section({ Title = "Character" })
MainTab:Button({
	Title = "Respawn",
	Desc  = "Kill the character (same as the Reset button)",
	Icon  = "skull",
	Callback = Respawn,
})
task.spawn(function()
	pcall(function()
		local prompt = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 10)
		local overlay = prompt and prompt:WaitForChild("promptOverlay", 10)
		if overlay then
			Track(overlay.ChildAdded:Connect(function(child)
				if AutoRejoin and child.Name == "ErrorPrompt" then
					task.wait(1)
					Rejoin()
				end
			end))
		end
	end)
end)
MovTab:Section({ Title = "Movement" })
MovTab:Toggle({
	Flag  = "WalkSpeedOn",
	Title = "WalkSpeed",
	Desc  = "Custom walking speed",
	Icon  = "footprints",
	Value = false,
	Callback = function(state)
		Move.WalkSpeedOn = state
		if state then ApplyMovement() else ResetMovement() ; if Move.JumpOn then ApplyMovement() end end
	end,
})
MovTab:Slider({
	Flag  = "WalkSpeed",
	Title = "Speed",
	Step  = 1,
	Value = { Min = 16, Max = 300, Default = 16 },
	Callback = function(value)
		Move.WalkSpeed = value
		if Move.WalkSpeedOn then ApplyMovement() end
	end,
})
MovTab:Toggle({
	Flag  = "JumpOn",
	Title = "Jump (Power/Height)",
	Desc  = "Custom jump strength",
	Icon  = "arrow-up",
	Value = false,
	Callback = function(state)
		Move.JumpOn = state
		if state then ApplyMovement() else ResetMovement() ; if Move.WalkSpeedOn then ApplyMovement() end end
	end,
})
MovTab:Slider({
	Flag  = "JumpValue",
	Title = "Jump strength",
	Step  = 1,
	Value = { Min = 50, Max = 500, Default = 50 },
	Callback = function(value)
		Move.JumpValue = value
		if Move.JumpOn then ApplyMovement() end
	end,
})
MovTab:Toggle({
	Flag  = "InfJump",
	Title = "Infinite Jump",
	Desc  = "Jump again while in the air",
	Icon  = "chevrons-up",
	Value = false,
	Callback = function(state) Move.InfJump = state end,
})
MovTab:Section({ Title = "Flight" })
MovTab:Toggle({
	Flag  = "Fly",
	Title = "Fly (WASD + Space/Ctrl)",
	Desc  = "Camera-relative flight",
	Icon  = "feather",
	Value = false,
	Callback = function(state)
		Move.Fly = state
		if not state then StopFly() end
	end,
})
MovTab:Slider({
	Flag  = "FlySpeed",
	Title = "Fly speed",
	Step  = 5,
	Value = { Min = 10, Max = 300, Default = 60 },
	Callback = function(v) Move.FlySpeed = v end,
})
MovTab:Toggle({
	Flag  = "Noclip",
	Title = "Noclip",
	Desc  = "Walk through walls",
	Icon  = "ghost",
	Value = false,
	Callback = function(state) Move.Noclip = state end,
})
MovTab:Section({ Title = "Misc" })
MovTab:Toggle({
	Flag  = "AutoJump",
	Title = "Auto Jump",
	Desc  = "Jumps automatically every half a second",
	Icon  = "repeat",
	Value = false,
	Callback = function(state)
		Move.AutoJump = state
		task.spawn(function()
			while Running and Move.AutoJump do
				local hum = GetHum()
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
				task.wait(0.5)
			end
		end)
	end,
})
MovTab:Toggle({
	Title = "Spin",
	Desc  = "Character keeps rotating",
	Icon  = "rotate-cw",
	Value = false,
	Callback = SetSpin,
})
MovTab:Slider({
	Flag  = "SpinSpeed",
	Title = "Spin speed",
	Step  = 1,
	Value = { Min = 1, Max = 50, Default = 5 },
	Callback = function(v)
		Move.SpinSpeed = v
		if spinBAV then spinBAV.AngularVelocity = Vector3.new(0, v, 0) end
	end,
})
MovTab:Toggle({
	Title = "Freeze",
	Desc  = "Anchor the character in place",
	Icon  = "snowflake",
	Value = false,
	Callback = function(state)
		Move.Freeze = state
		local hrp = GetHRP()
		if hrp then hrp.Anchored = state end
	end,
})
MovTab:Button({
	Title = "Sit / stand up",
	Icon  = "armchair",
	Callback = function()
		local hum = GetHum()
		if hum then hum.Sit = not hum.Sit end
	end,
})
MovTab:Button({
	Title = "Reset movement",
	Desc  = "Restore default speed and jump",
	Icon  = "rotate-ccw",
	Callback = function()
		Move.WalkSpeedOn, Move.JumpOn = false, false
		ResetMovement()
		Notify("Zero Mercy", "Movement reset", "check", 2)
	end,
})
TPTab:Section({ Title = "To players" })
local selectedPlayer = nil
local function PlayerNames()
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(names, p.Name) end
	end
	return names
end
local playerDropdown = TPTab:Dropdown({
	Title  = "Select player",
	Values = PlayerNames(),
	Value  = nil,
	Callback = function(option) selectedPlayer = option end,
})
TPTab:Button({
	Title = "Refresh player list",
	Icon  = "refresh-cw",
	Callback = function()
		pcall(function() playerDropdown:Refresh(PlayerNames()) end)
		Notify("Zero Mercy", "List refreshed", "refresh-cw", 2)
	end,
})
local function TpToPlayer(name)
	local target = Players:FindFirstChild(name)
	local myHRP = GetHRP()
	if target and target.Character and myHRP then
		local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then
			myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3)
			return true
		end
	end
	return false
end
TPTab:Button({
	Title = "TP to selected player",
	Icon  = "locate",
	Callback = function()
		if selectedPlayer and TpToPlayer(selectedPlayer) then
			Notify("Zero Mercy", "Teleported to " .. selectedPlayer, "check", 2)
		else
			Notify("Zero Mercy", "Player not found", "circle-alert", 3)
		end
	end,
})
TPTab:Button({
	Title = "TP to random player",
	Icon  = "dices",
	Callback = function()
		local list = PlayerNames()
		if #list > 0 then TpToPlayer(list[math.random(1, #list)]) end
	end,
})
TPTab:Section({ Title = "Positioning" })
TPTab:Toggle({
	Flag  = "ClickTP",
	Title = "Click TP",
	Desc  = "Ctrl + LMB = teleport to the clicked spot",
	Icon  = "mouse-pointer-click",
	Value = false,
	Callback = function(state) Move.ClickTP = state end,
})
local Mouse = LocalPlayer:GetMouse()
Track(Mouse.Button1Down:Connect(function()
	if Running and Move.ClickTP and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		local hrp = GetHRP()
		if hrp and Mouse.Hit then
			hrp.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 4, 0))
		end
	end
end))
TPTab:Button({
	Title = "TP forward 10 studs",
	Icon  = "arrow-right",
	Callback = function()
		local hrp = GetHRP()
		if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -10) end
	end,
})
TPTab:Toggle({
	Flag  = "AntiVoid",
	Title = "Anti-Void",
	Desc  = "Teleports you back to safety when falling into the void",
	Icon  = "shield",
	Value = false,
	Callback = function(state) Move.AntiVoid = state end,
})
TPTab:Section({ Title = "Waypoints" })
local waypointName = "spot1"
local selectedWaypoint = nil
local waypointDropdown
TPTab:Input({
	Title = "Waypoint name",
	Value = "spot1",
	Placeholder = "Enter a name...",
	Callback = function(text)
		if text and text ~= "" then waypointName = text end
	end,
})
TPTab:Button({
	Title = "Save waypoint",
	Desc  = "Remember the current position",
	Icon  = "bookmark",
	Callback = function()
		local hrp = GetHRP()
		if hrp then
			Waypoints[waypointName] = hrp.CFrame
			local names = {}
			for n in pairs(Waypoints) do table.insert(names, n) end
			table.sort(names)
			pcall(function() waypointDropdown:Refresh(names) end)
			Notify("Zero Mercy", "Saved: " .. waypointName, "bookmark", 2)
		end
	end,
})
waypointDropdown = TPTab:Dropdown({
	Title  = "Select waypoint",
	Values = {},
	Callback = function(option) selectedWaypoint = option end,
})
TPTab:Button({
	Title = "TP to waypoint",
	Icon  = "map-pin",
	Callback = function()
		local hrp = GetHRP()
		if hrp and selectedWaypoint and Waypoints[selectedWaypoint] then
			hrp.CFrame = Waypoints[selectedWaypoint]
		end
	end,
})
TPTab:Button({
	Title = "Delete all waypoints",
	Icon  = "trash-2",
	Callback = function()
		table.clear(Waypoints)
		pcall(function() waypointDropdown:Refresh({}) end)
	end,
})
ESPTab:Section({ Title = "Players" })
ESPTab:Toggle({
	Flag  = "EspNames",
	Title = "Names + distance",
	Desc  = "Nickname and distance above heads",
	Icon  = "tag",
	Value = false,
	Callback = function(state)
		Esp.Names = state
		RefreshAllEsp()
	end,
})
ESPTab:Toggle({
	Flag  = "EspHighlight",
	Title = "Highlight",
	Desc  = "Players visible through walls",
	Icon  = "lightbulb",
	Value = false,
	Callback = function(state)
		Esp.Highlight = state
		RefreshAllEsp()
	end,
})
ESPTab:Button({
	Title = "Refresh ESP",
	Icon  = "refresh-cw",
	Callback = function()
		RefreshAllEsp()
		Notify("Zero Mercy", "ESP refreshed", "refresh-cw", 2)
	end,
})
VisTab:Section({ Title = "Crosshair" })
VisTab:Toggle({
	Flag  = "Crosshair",
	Title = "Custom crosshair",
	Desc  = "Cosmetic overlay in the middle of the screen",
	Icon  = "crosshair",
	Value = false,
	Callback = function(state) Cross.Enabled = state end,
})
VisTab:Dropdown({
	Flag   = "CrossStyle",
	Title  = "Style",
	Values = { "Cross", "Dot" },
	Value  = "Cross",
	Callback = function(style)
		CrossStyle = style
		RebuildCrosshair()
	end,
})
VisTab:Slider({
	Flag  = "CrossSize",
	Title = "Size",
	Step  = 1,
	Value = { Min = 4, Max = 20, Default = 8 },
	Callback = function(value)
		CrossSize = value
		RebuildCrosshair()
	end,
})
VisTab:Dropdown({
	Flag   = "CrossColor",
	Title  = "Color",
	Values = { "White", "Red", "Green", "Cyan", "Yellow", "Magenta" },
	Value  = "White",
	Callback = function(name)
		CrossColor = ({
			White   = Color3.fromRGB(255, 255, 255),
			Red     = Color3.fromRGB(255, 70, 70),
			Green   = Color3.fromRGB(80, 255, 120),
			Cyan    = Color3.fromRGB(80, 220, 255),
			Yellow  = Color3.fromRGB(255, 230, 80),
			Magenta = Color3.fromRGB(255, 90, 220),
		})[name] or Color3.new(1, 1, 1)
		RebuildCrosshair()
	end,
})
VisTab:Section({ Title = "Camera" })
VisTab:Slider({
	Flag  = "FOV",
	Title = "Field of view",
	Desc  = "Default is 70",
	Step  = 1,
	Value = { Min = 40, Max = 120, Default = math.floor(DefaultFOV) },
	Callback = function(value)
		pcall(function() workspace.CurrentCamera.FieldOfView = value end)
	end,
})
VisTab:Button({
	Title = "Reset FOV",
	Icon  = "rotate-ccw",
	Callback = function()
		pcall(function() workspace.CurrentCamera.FieldOfView = DefaultFOV end)
	end,
})
VisTab:Button({
	Title = "Unlock zoom",
	Desc  = "Remove the camera zoom-out limit",
	Icon  = "zoom-out",
	Callback = function()
		LocalPlayer.CameraMaxZoomDistance = math.huge
		Notify("Zero Mercy", "Zoom unlocked", "check", 2)
	end,
})
VisTab:Section({ Title = "Lighting & world" })
VisTab:Toggle({
	Flag  = "Fullbright",
	Title = "Fullbright",
	Desc  = "Maximum brightness, no darkness",
	Icon  = "sun",
	Value = false,
	Callback = function(state)
		if state then
			Lighting.Brightness    = 2
			Lighting.ClockTime     = 14
			Lighting.GlobalShadows = false
			Lighting.Ambient       = Color3.fromRGB(178, 178, 178)
		else
			Lighting.Brightness    = OriginalLighting.Brightness
			Lighting.ClockTime     = OriginalLighting.ClockTime
			Lighting.GlobalShadows = OriginalLighting.GlobalShadows
			Lighting.Ambient       = OriginalLighting.Ambient
		end
	end,
})
VisTab:Toggle({
	Flag  = "NoFog",
	Title = "No Fog",
	Desc  = "Remove fog",
	Icon  = "cloud-off",
	Value = false,
	Callback = function(state)
		Lighting.FogEnd = state and 1e9 or OriginalLighting.FogEnd
	end,
})
VisTab:Slider({
	Flag  = "ClockTime",
	Title = "Time of day",
	Step  = 1,
	Value = { Min = 0, Max = 24, Default = math.floor(OriginalLighting.ClockTime) },
	Callback = function(v) Lighting.ClockTime = v end,
})
VisTab:Slider({
	Flag  = "Gravity",
	Title = "Gravity",
	Desc  = "Default is 196",
	Step  = 5,
	Value = { Min = 0, Max = 350, Default = math.floor(DefaultGravity) },
	Callback = function(v) workspace.Gravity = v end,
})
VisTab:Section({ Title = "Screenshot mode" })
VisTab:Toggle({
	Flag  = "HideNames",
	Title = "Hide player names",
	Desc  = "Hides nametags above characters (client-side)",
	Icon  = "venetian-mask",
	Value = false,
	Callback = SetNamesHidden,
})
VisTab:Button({
	Title = "Screenshot mode: everything off",
	Desc  = "Hides Roblox UI, this hub, overlay and nametags for 5 seconds",
	Icon  = "camera",
	Callback = function()
		local namesWere = NamesHidden
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
		pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
		SetNamesHidden(true)
		Box.Visible = false
		Cross.Enabled = false
		pcall(function() Window:ToggleUI() end)
		task.delay(5, function()
			if not Running then return end
			pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not CleanScreen) end)
			pcall(function() StarterGui:SetCore("TopbarEnabled", not CleanScreen) end)
			SetNamesHidden(namesWere)
			SyncOverlay()
			pcall(function() Window:ToggleUI() end)
			Notify("Screenshot mode", "Back to normal", "camera", 2)
		end)
	end,
})
PerfTab:Section({ Title = "Graphics presets" })
local Saved = {}
local SavedCaptured = false
local function CaptureDefaults()
	if SavedCaptured then return end
	SavedCaptured = true
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	pcall(function()
		Saved.Quality       = settings().Rendering.QualityLevel
		Saved.GlobalShadows = Lighting.GlobalShadows
		Saved.FogEnd        = Lighting.FogEnd
		if terrain then
			Saved.WaveSize     = terrain.WaterWaveSize
			Saved.WaveSpeed    = terrain.WaterWaveSpeed
			Saved.Reflectance  = terrain.WaterReflectance
			Saved.Transparency = terrain.WaterTransparency
			Saved.Decoration   = terrain.Decoration
		end
	end)
end
local function ApplyPreset(name)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	CaptureDefaults()
	if name == "Default" then
		pcall(function() settings().Rendering.QualityLevel = Saved.Quality or Enum.QualityLevel.Automatic end)
		pcall(function()
			if Saved.GlobalShadows ~= nil then Lighting.GlobalShadows = Saved.GlobalShadows end
			if Saved.FogEnd then Lighting.FogEnd = Saved.FogEnd end
		end)
		if terrain then
			pcall(function()
				terrain.WaterWaveSize     = Saved.WaveSize or 0.15
				terrain.WaterWaveSpeed    = Saved.WaveSpeed or 10
				terrain.WaterReflectance  = Saved.Reflectance or 1
				terrain.WaterTransparency = Saved.Transparency or 0.3
				if Saved.Decoration ~= nil then terrain.Decoration = Saved.Decoration end
			end)
		end
		Notify("Graphics", "Restored defaults", "check", 2)
		return
	end
	local level = (name == "Ultra Low") and Enum.QualityLevel.Level01
		or (name == "Low") and Enum.QualityLevel.Level03
		or Enum.QualityLevel.Level07
	pcall(function() settings().Rendering.QualityLevel = level end)
	if name == "Ultra Low" or name == "Low" then
		pcall(function()
			Lighting.GlobalShadows = false
			if name == "Ultra Low" then Lighting.FogEnd = 9e9 end
		end)
		if terrain and name == "Ultra Low" then
			pcall(function()
				terrain.WaterWaveSize     = 0
				terrain.WaterWaveSpeed    = 0
				terrain.WaterReflectance  = 0
				terrain.WaterTransparency = 0
				terrain.Decoration        = false
			end)
		end
	end
	Notify("Graphics", name .. " applied", "zap", 2)
end
PerfTab:Dropdown({
	Flag   = "GfxPreset",
	Title  = "Quality preset",
	Values = { "Default", "Medium", "Low", "Ultra Low" },
	Value  = "Default",
	Callback = ApplyPreset,
})
PerfTab:Section({ Title = "Granular" })
PerfTab:Toggle({
	Flag  = "NoParticles",
	Title = "Disable particles",
	Desc  = "Turns off emitters, trails, smoke, fire (new ones too)",
	Icon  = "sparkles",
	Value = false,
	Callback = function(state)
		local classes = { "ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles" }
		local function isEffect(v)
			for _, c in ipairs(classes) do
				if v:IsA(c) then return true end
			end
			return false
		end
		if state then
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					n += 1
					if n % 800 == 0 then task.wait() end
					if isEffect(v) then pcall(function() v.Enabled = false end) end
				end
			end)
			Saved.ParticleConn = Track(workspace.DescendantAdded:Connect(function(v)
				if isEffect(v) then pcall(function() v.Enabled = false end) end
			end))
		else
			if Saved.ParticleConn then
				Saved.ParticleConn:Disconnect()
				Saved.ParticleConn = nil
			end
			Notify("Particles", "New effects allowed again. Existing ones stay off until rejoin.", "info", 4)
		end
	end,
})
PerfTab:Button({
	Title = "Strip textures and effects",
	Desc  = "Big boost, but only revertible by rejoining",
	Icon  = "eraser",
	Callback = function()
		Window:Dialog({
			Title   = "Are you sure?",
			Content = "All textures, decals and particles will be removed until you rejoin the server.",
			Buttons = {
				{ Title = "Cancel" },
				{
					Title   = "Strip",
					Variant = "Primary",
					Callback = function()
						task.spawn(function()
							local char = GetChar()
							local count = 0
							for _, v in ipairs(workspace:GetDescendants()) do
								count += 1
								if count % 700 == 0 then task.wait() end
								if char and v:IsDescendantOf(char) then continue end
								pcall(function()
									if v:IsA("BasePart") then
										v.Material    = Enum.Material.SmoothPlastic
										v.Reflectance = 0
										v.CastShadow  = false
									elseif v:IsA("Decal") or v:IsA("Texture") then
										v.Transparency = 1
									elseif v:IsA("ParticleEmitter") or v:IsA("Trail")
										or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
										v.Enabled = false
									end
								end)
							end
							Notify("Done", "Objects processed: " .. count, "check", 4)
						end)
					end,
				},
			},
		})
	end,
})
PerfTab:Section({ Title = "Frame cap" })
PerfTab:Slider({
	Flag  = "FPSCap",
	Title = "FPS cap",
	Desc  = "Works if your executor supports setfpscap",
	Step  = 10,
	Value = { Min = 30, Max = 360, Default = 240 },
	Callback = function(value)
		local cap = setfpscap or set_fps_cap or (syn and syn.set_fps_cap)
		if cap then pcall(cap, value) end
	end,
})
PerfTab:Section({ Title = "Sound" })
PerfTab:Slider({
	Flag  = "Volume",
	Title = "Master volume",
	Step  = 5,
	Value = { Min = 0, Max = 100, Default = 100 },
	Callback = function(value)
		pcall(function()
			game:GetService("UserSettings"):GetService("UserGameSettings").MasterVolume = value / 100
		end)
	end,
})
PerfTab:Section({ Title = "Other" })
local AfkInfo
PerfTab:Toggle({
	Flag  = "AntiAFK",
	Title = "Anti-AFK",
	Desc  = "Prevents the 20 minute idle kick",
	Icon  = "coffee",
	Value = false,
	Callback = function(state)
		if AfkConnection then
			AfkConnection:Disconnect()
			AfkConnection = nil
		end
		if state then
			local ok = pcall(function()
				local VirtualUser = game:GetService("VirtualUser")
				AfkConnection = Track(LocalPlayer.Idled:Connect(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
					AfkCount += 1
					pcall(function()
						AfkInfo:SetDesc("Idle kicks prevented this session: " .. AfkCount)
					end)
				end))
			end)
			if not ok then
				Notify("Failed", "VirtualUser is not available in this environment", "circle-alert", 4)
			end
		end
	end,
})
AfkInfo = PerfTab:Paragraph({
	Title     = "Anti-AFK stats",
	Desc      = "Idle kicks prevented this session: 0",
	Image     = "shield",
	ImageSize = 22,
})
local Cards = {}
local function ClearCards()
	for _, card in ipairs(Cards) do
		pcall(function() card:Destroy() end)
	end
	table.clear(Cards)
end
local function BuildCard(plr)
	local config = {
		Title     = plr.DisplayName .. (plr == LocalPlayer and "  (you)" or ""),
		Desc      = string.format("@%s  ·  UserId: %d  ·  account age %d days", plr.Name, plr.UserId, plr.AccountAge),
		Image     = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=48&h=48",
		ImageSize = 36,
		Buttons   = {
			{
				Title = "Username",
				Icon  = "copy",
				Callback = function() CopyWithToast(plr.Name, "@" .. plr.Name) end,
			},
			{
				Title = "Profile",
				Icon  = "link",
				Callback = function()
					CopyWithToast("https://www.roblox.com/users/" .. plr.UserId .. "/profile", "Profile link")
				end,
			},
		},
	}
	local ok, card = pcall(function() return PlrTab:Paragraph(config) end)
	if not ok or not card then
		config.Image = "user"
		config.ImageSize = 22
		card = PlrTab:Paragraph(config)
	end
	return card
end
local function Refresh()
	ClearCards()
	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		if a == b then return false end
		if a == LocalPlayer then return true end
		if b == LocalPlayer then return false end
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	for _, plr in ipairs(list) do
		table.insert(Cards, BuildCard(plr))
	end
end
PlrTab:Section({ Title = "Actions" })
PlrTab:Button({
	Title = "Refresh list",
	Icon  = "refresh-cw",
	Callback = Refresh,
})
PlrTab:Section({ Title = "In server" })
Track(Players.PlayerAdded:Connect(function(plr)
	HookEspRespawn(plr)
	if NamesHidden then
		task.delay(1, function()
			if NamesHidden then SetNamesHidden(true) end
		end)
	end
end))
Track(Players.PlayerRemoving:Connect(RemoveEsp))
UITab:Section({ Title = "Appearance" })
UITab:Dropdown({
	Flag   = "Theme",
	Title  = "Theme",
	Values = { "Dark", "Light", "Rose", "Plant", "Indigo", "Sky", "Violet", "Amber" },
	Value  = "Dark",
	Callback = function(theme)
		pcall(function() WindUI:SetTheme(theme) end)
	end,
})
UITab:Slider({
	Flag  = "UIScale",
	Title = "Menu scale",
	Step  = 5,
	Value = { Min = 60, Max = 130, Default = 100 },
	Callback = function(value)
		pcall(function() Window:SetUIScale(value / 100) end)
	end,
})
UITab:Keybind({
	Flag  = "ToggleKey",
	Title = "Menu toggle key",
	Desc  = "Opens and closes the hub",
	Value = "RightControl",
	Callback = function(key)
		pcall(function() Window:SetToggleKey(Enum.KeyCode[key]) end)
	end,
})
UITab:Section({ Title = "Roblox UI" })
UITab:Toggle({
	Flag  = "CleanScreen",
	Title = "Clean screen",
	Desc  = "Hides the whole Roblox interface, handy for screenshots",
	Icon  = "camera",
	Value = false,
	Callback = function(state)
		CleanScreen = state
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not state) end)
		pcall(function() StarterGui:SetCore("TopbarEnabled", not state) end)
		SyncOverlay()
	end,
})
UITab:Toggle({
	Flag  = "HideChat",
	Title = "Hide chat",
	Icon  = "message-square-off",
	Value = false,
	Callback = function(state)
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not state) end)
	end,
})
UITab:Toggle({
	Flag  = "HideList",
	Title = "Hide player list",
	Icon  = "list-x",
	Value = false,
	Callback = function(state)
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not state) end)
	end,
})
UITab:Section({ Title = "Script" })
UITab:Button({
	Title = "Save settings",
	Desc  = "They will be restored on the next launch",
	Icon  = "save",
	Callback = function()
		local ok = pcall(function() Config:Save() end)
		Notify(ok and "Saved" or "Failed",
			ok and "Settings written to disk" or "This executor cannot write files",
			ok and "check" or "circle-alert", 3)
	end,
})
local function Unload()
	if not Running then return end
	Running = false
	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Connections)
	StopFly()
	SetSpin(false)
	pcall(function()
		local hrp = GetHRP()
		if hrp then hrp.Anchored = false end
	end)
	pcall(ResetMovement)
	pcall(function() workspace.Gravity = DefaultGravity end)
	ClearAllEsp()
	pcall(function()
		Lighting.Brightness    = OriginalLighting.Brightness
		Lighting.ClockTime     = OriginalLighting.ClockTime
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
		Lighting.Ambient       = OriginalLighting.Ambient
		Lighting.FogEnd        = OriginalLighting.FogEnd
	end)
	pcall(function() Overlay:Destroy() end)
	pcall(function() Cross:Destroy() end)
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
	pcall(function() StarterGui:SetCore("TopbarEnabled", true) end)
	pcall(function() workspace.CurrentCamera.FieldOfView = DefaultFOV end)
	SetNamesHidden(false)
	pcall(function() ApplyPreset("Default") end)
	pcall(function() Window:Destroy() end)
	_G.ZeroMercyUnload = nil
end
_G.ZeroMercyUnload = Unload
UITab:Button({
	Title = "Unload script",
	Desc  = "Disconnects everything, restores UI, FOV, graphics and physics",
	Icon  = "log-out",
	Color = Color3.fromHex("#ff4830"),
	Callback = Unload,
})
pcall(function()
	Window:OnDestroy(Unload)
end)
task.spawn(function()
	while Running and task.wait(0.5) do
		Ping = GetPing()
		pcall(function()
			Info:SetTitle(string.format("FPS: %d   ·   Ping: %d ms", FPS, Ping))
			Info:SetDesc(string.format(
				"Players: %d/%d   ·   in server: %s",
				#Players:GetPlayers(), Players.MaxPlayers, FormatTime(os.time() - StartTime)
			))
			if ShowSpeed then
				Label.Text = string.format("FPS %d  ·  PING %d ms  ·  SPD %d", FPS, Ping, GetSpeed())
			else
				Label.Text = string.format("FPS %d  ·  PING %d ms", FPS, Ping)
			end
		end)
	end
end)
-- OTHER TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "Other", Icon = "sparkles" })
	local targets = {}

	local function getP(name) return name and Players:FindFirstChild(name) end
	local function root(plr)
		local c = plr and plr.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function myAnimator()
		local c = LocalPlayer.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return h and h:FindFirstChildOfClass("Animator")
	end
	local function newSec(title) Tab:Section({ Title = title }) end
	local function targetDrop(key)
		local function names()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then table.insert(list, p.Name) end
			end
			return list
		end
		local drop = Tab:Dropdown({ Title = "Player", Values = names(), Multi = false, AllowNone = true,
			Callback = function(o) targets[key] = type(o) == "table" and (o.Title or o[1]) or o end })
		local function refresh() task.defer(function() pcall(function() drop:Refresh(names()) end) end) end
		Track(Players.PlayerAdded:Connect(refresh))
		Track(Players.PlayerRemoving:Connect(refresh))
	end

	-- Sky Destroyer v2
	do
		newSec("Sky Destroyer v2")
		local SK = { on = false, speed = 1, track = nil }
		local function stopTrack()
			if SK.track then pcall(function() SK.track:Stop() end) SK.track = nil end
		end
		local function play()
			local an = myAnimator()
			if not an then return end
			local ok, obj = pcall(function() return game:GetObjects("rbxassetid://93224413172183") end)
			local a = ok and obj and obj[1]
			if not (a and a:IsA("Animation")) then
				Notify("Sky Destroyer", "Emote failed to load", "circle-alert", 3)
				return
			end
			stopTrack()
			local t = an:LoadAnimation(a)
			t.Looped = true
			t.Priority = Enum.AnimationPriority.Action
			t:Play()
			t:AdjustSpeed(SK.speed)
			SK.track = t
		end
		Tab:Toggle({ Title = "Sky Destroyer v2", Desc = "Plays the emote (replays after respawn).", Icon = "hammer", Value = false,
			Callback = function(state)
				SK.on = state
				if state then play() else stopTrack() end
			end })
		Tab:Slider({ Title = "Speed", Step = 1, Value = { Min = 1, Max = 100, Default = 1 },
			Callback = function(v)
				SK.speed = math.floor(v)
				if SK.track then pcall(function() SK.track:AdjustSpeed(SK.speed) end) end
			end })
		Track({ Disconnect = function() SK.on = false stopTrack() end })
		task.spawn(function()
			while Running do
				task.wait(0.6)
				if SK.on and not (SK.track and SK.track.IsPlaying) then pcall(play) end
			end
		end)
	end

	-- Stand By + Headstand share a BodyPosition follower
	local function follower(key, offsetFn)
		local F = { conn = nil, bp = nil }
		local function stop()
			if F.conn then F.conn:Disconnect() F.conn = nil end
			if F.bp then F.bp:Destroy() F.bp = nil end
		end
		local function start()
			stop()
			F.conn = RunService.RenderStepped:Connect(function()
				local mr, tr = root(LocalPlayer), root(getP(targets[key]))
				if not (mr and tr) then
					if F.bp then F.bp:Destroy() F.bp = nil end
					return
				end
				if not F.bp or F.bp.Parent ~= mr then
					if F.bp then F.bp:Destroy() end
					F.bp = Instance.new("BodyPosition")
					F.bp.MaxForce = Vector3.new(1e7, 1e7, 1e7)
					F.bp.P = 50000
					F.bp.D = 200
					F.bp.Parent = mr
				end
				F.bp.Position = tr.Position + offsetFn(tr)
				mr.CFrame = CFrame.new(mr.Position) * CFrame.Angles(0, math.rad(tr.Orientation.Y), 0)
				mr.AssemblyLinearVelocity = Vector3.zero
			end)
		end
		Track({ Disconnect = stop })
		return start, stop
	end

	do
		newSec("Stand By")
		local mode = "BACK"
		targetDrop("stand")
		Tab:Dropdown({ Title = "Side", Values = { "BACK", "FRONT", "LEFT", "RIGHT" }, Value = "BACK", Multi = false,
			Callback = function(o) mode = o end })
		local start, stop = follower("stand", function(tr)
			if mode == "FRONT" then return tr.CFrame.LookVector * 5
			elseif mode == "LEFT" then return -tr.CFrame.RightVector * 5
			elseif mode == "RIGHT" then return tr.CFrame.RightVector * 5 end
			return -tr.CFrame.LookVector * 5
		end)
		Tab:Toggle({ Title = "Stand By", Desc = "Follow and stand next to the selected player.", Icon = "user", Value = false,
			Callback = function(state) if state then start() else stop() end end })
	end

	do
		newSec("Headstand")
		local height = 13
		targetDrop("head")
		Tab:Slider({ Title = "Height", Step = 1, Value = { Min = 3, Max = 40, Default = 13 },
			Callback = function(v) height = v end })
		local start, stop = follower("head", function() return Vector3.new(0, height, 0) end)
		Tab:Toggle({ Title = "Headstand", Desc = "Hover above the selected player.", Icon = "arrow-down", Value = false,
			Callback = function(state) if state then start() else stop() end end })
	end

	-- Celestial Emote Mirror
	do
		newSec("Celestial Emote Mirror")
		local MR = { conn = nil, anim = nil, id = nil }
		local function stop()
			if MR.conn then MR.conn:Disconnect() MR.conn = nil end
			if MR.anim then pcall(function() MR.anim:Stop() end) MR.anim = nil end
			MR.id = nil
		end
		local function start()
			stop()
			MR.conn = RunService.Heartbeat:Connect(function()
				local tp = getP(targets.mirror)
				local tc = tp and tp.Character
				local th = tc and tc:FindFirstChildOfClass("Humanoid")
				local ta = th and th:FindFirstChildOfClass("Animator")
				local ma = myAnimator()
				if not (ta and ma) then return end
				local tr = ta:GetPlayingAnimationTracks()[1]
				if not (tr and tr.Animation) then
					if MR.anim then pcall(function() MR.anim:Stop() end) MR.anim = nil MR.id = nil end
					return
				end
				local id = tr.Animation.AnimationId
				if id ~= MR.id then
					if MR.anim then pcall(function() MR.anim:Stop() end) end
					local a = Instance.new("Animation")
					a.AnimationId = id
					MR.anim = ma:LoadAnimation(a)
					MR.anim.Priority = Enum.AnimationPriority.Action2
					MR.anim.Looped = tr.Looped
					MR.anim:Play()
					MR.id = id
				end
				if MR.anim and tr.IsPlaying then
					MR.anim.TimePosition = tr.TimePosition
					MR.anim:AdjustSpeed(tr.Speed)
				end
			end)
		end
		targetDrop("mirror")
		Tab:Toggle({ Title = "Mirror Emotes", Desc = "Copy the emote the selected player is playing.", Icon = "copy", Value = false,
			Callback = function(state)
				if state and not targets.mirror then Notify("Emote Mirror", "Select a player first", "info", 3) end
				if state then start() else stop() end
			end })
		Track({ Disconnect = stop })
	end
end)()
-- SHIELD TAB
;(function()
	local Tab = Window:Tab({ Title = "Shield", Icon = "shield" })
	local RS = game:GetService("RunService")
	local lp = LocalPlayer
	local origHeight = workspace.FallenPartsDestroyHeight
	local conns, loops = {}, {}

	local function stop(key)
		if conns[key] then conns[key]:Disconnect() conns[key] = nil end
		loops[key] = nil
	end
	local function loop(key, delay, fn)
		local token = {}
		loops[key] = token
		task.spawn(function()
			while Running and loops[key] == token do
				pcall(fn)
				task.wait(delay)
			end
		end)
	end
	local function rootOf(plr)
		return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	end
	local function zero(root)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	local function myVehicle()
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		local seat = h and h.SeatPart
		local folder = workspace:FindFirstChild("Vehicles")
		if not (seat and folder) then return nil end
		for _, car in ipairs(folder:GetChildren()) do
			if seat:IsDescendantOf(car) then return car end
		end
	end
	local function toggle(title, desc, icon, callback)
		Tab:Toggle({ Title = title, Desc = desc, Icon = icon, Value = false, Callback = callback })
	end

	toggle("Anti Void", "Stops you dying in the void.", "shield", function(v)
		workspace.FallenPartsDestroyHeight = v and 0/0 or origHeight
	end)

	do
		local sitConns, on, token, seatModule, sendNet = {}, false, nil, nil, nil
		local function drop()
			for _, c in ipairs(sitConns) do c:Disconnect() end
			sitConns = {}
		end
		local function humOf()
			return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		end
		-- Life Together's own modules; does nothing in other games
		local function loadGame()
			local base = game:GetService("ReplicatedStorage"):FindFirstChild("Modules", true)
			if not base then return end
			pcall(function() sendNet = (getgenv and getgenv().Send) or require(base).net.send end)
			pcall(function() seatModule = require(base:FindFirstChild("Seat", true)) end)
		end
		local lastSend = 0
		local function stand()
			local h = humOf()
			if not h then return end
			local seat = h.SeatPart
			local carried = h:GetAttribute("InHumanoidVehicle") ~= nil
			if not (h.Sit or seat or carried) then return end
			if seat then
				-- switch the seat off for a moment so you do not sit straight back down
				pcall(function() seat.Disabled = true seat:SetAttribute("Disabled", true) end)
				task.delay(0.35, function()
					pcall(function() seat.Disabled = false seat:SetAttribute("Disabled", false) end)
				end)
				local weld = seat:FindFirstChild("SeatWeld")
				if weld then weld:Destroy() end
			end
			h.Sit = false
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			if sendNet and os.clock() - lastSend > 0.15 then
				lastSend = os.clock()
				pcall(sendNet, "stop_sitting")
			end
			local root = rootOf(lp)
			if root and (seat or carried) then root.CFrame = root.CFrame * CFrame.new(0, 3, -2) end
		end
		local function hook(char)
			drop()
			local h = char and char:WaitForChild("Humanoid", 5)
			if not (h and on) then return end
			h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
			local function check() task.defer(function() if on then pcall(stand) end end) end
			table.insert(sitConns, h:GetPropertyChangedSignal("Sit"):Connect(check))
			table.insert(sitConns, h:GetPropertyChangedSignal("SeatPart"):Connect(check))
			table.insert(sitConns, h:GetAttributeChangedSignal("InHumanoidVehicle"):Connect(check))
			check()
		end
		toggle("Anti Sit", "Gets you out of seats and carry vehicles.", "armchair", function(v)
			on = v
			stop("sit")
			drop()
			if v then
				loadGame()
				if seatModule then pcall(function() seatModule.enabled.set(false) end) end
				conns.sit = lp.CharacterAdded:Connect(hook)
				task.spawn(hook, lp.Character)
				token = {}
				local mine = token
				task.spawn(function()
					while Running and on and token == mine do
						pcall(stand)
						task.wait(0.2)
					end
				end)
			else
				if seatModule then pcall(function() seatModule.enabled.set(true) end) end
				local h = humOf()
				if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
			end
		end)
		Track({ Disconnect = function() on = false drop() end })
	end

	toggle("Anti AFK", "Stops the idle kick.", "clock", function(v)
		stop("afk")
		if not v then return end
		conns.afk = lp.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			task.wait(1)
			vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	end)

	toggle("Anti Fling (no collide)", "Turns off your collisions.", "shield-check", function(v)
		stop("collide")
		if not v then return end
		conns.collide = RS.Stepped:Connect(function()
			if not lp.Character then return end
			for _, d in ipairs(lp.Character:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false end
			end
		end)
	end)

	toggle("Anti Fling (speed)", "Stops sudden spinning or flying.", "shield", function(v)
		stop("speed")
		if not v then return end
		loop("speed", 0.1, function()
			local root = rootOf(lp)
			if not root or myVehicle() then return end
			if root.AssemblyLinearVelocity.Magnitude > 220 or root.AssemblyAngularVelocity.Magnitude > 60 then zero(root) end
		end)
	end)

	local touched = {}
	toggle("Anti Car Fling", "Other players' cars cannot push you.", "car", function(v)
		stop("car")
		if not v then
			for p in pairs(touched) do pcall(function() p.CanCollide = true end) end
			touched = {}
			return
		end
		loop("car", 0.3, function()
			local folder = workspace:FindFirstChild("Vehicles")
			if not folder then return end
			local mine = myVehicle()
			for _, car in ipairs(folder:GetChildren()) do
				if car ~= mine then
					for _, d in ipairs(car:GetDescendants()) do
						if d:IsA("BasePart") and d.CanCollide then
							touched[d] = true
							d.CanCollide = false
						end
					end
				end
			end
		end)
	end)

	local function antiBang(key, title, desc, dist, enter, hold, leave)
		local inside, saved, lastRoot = false, nil, nil
		toggle(title, desc, "shield", function(v)
			stop(key)
			if not v then
				local root = rootOf(lp)
				if inside and root then pcall(leave, root, lp.Character, saved) end
				inside = false
				return
			end
			workspace.FallenPartsDestroyHeight = 0/0
			conns[key] = RS.Heartbeat:Connect(function()
				local root = rootOf(lp)
				if not root then return end
				if root ~= lastRoot then lastRoot, inside = root, false end
				local ref = inside and saved.Position or root.Position
				local near = false
				for _, p in ipairs(Players:GetPlayers()) do
					local r = p ~= lp and rootOf(p)
					if r and (ref - r.Position).Magnitude <= dist then near = true break end
				end
				if near then
					if not inside then saved, inside = root.CFrame, true pcall(enter, root, lp.Character, saved)
					else pcall(hold, root, lp.Character, saved) end
				elseif inside then
					inside = false
					pcall(leave, root, lp.Character, saved)
				end
			end)
		end)
	end

	local function hide(root, ch, sv)
		root.CFrame = CFrame.new(sv.X, -2400, sv.Z)
		zero(root)
	end
	local function back(root, ch, sv)
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("BasePart") then c.CanTouch, c.CanCollide, c.Anchored = true, true, false end
		end
		root.CFrame = sv
		zero(root)
	end
	local function hideNoTouch(root, ch, sv)
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("BasePart") then c.CanTouch, c.CanCollide = false, false end
		end
		root.CFrame = CFrame.new(sv.X, -2500, sv.Z)
		zero(root)
	end
	antiBang("bang1", "Anti Bang v1", "Hides under the map.", 9, hide, hide, back)
	antiBang("bang2", "Anti Bang v2", "Hides and turns touch off.", 7, hideNoTouch, hideNoTouch, back)
	antiBang("bang3", "Anti Bang v3", "Freezes you high in the sky.", 9,
		function(root, ch, sv) root.Anchored = true root.CFrame = sv + Vector3.new(0, 5000, 0) end,
		function(root) root.Anchored = true end,
		function(root, ch, sv) root.Anchored = false root.CFrame = sv zero(root) end)

	Track({ Disconnect = function()
		for key in pairs(conns) do stop(key) end
		loops = {}
		workspace.FallenPartsDestroyHeight = origHeight
	end })
end)()

Window:Tab({ Title = "Troll", Icon = "smile" })

-- ZM SPAMMER TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "Zm Spammer", Icon = "message-square" })

	local Players = game:GetService("Players")
	local TextChatService = game:GetService("TextChatService")
	local SoundService = game:GetService("SoundService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local customName = (_G.CustomName and tostring(_G.CustomName) ~= "") and tostring(_G.CustomName) or nil
	local function getTagName()
		if customName and customName ~= "" then
			return customName
		end
		if _G.CustomName and tostring(_G.CustomName) ~= "" then
			return tostring(_G.CustomName)
		end
		return LocalPlayer.DisplayName:upper()
	end

	local function getRawOrDisplayName()
		if customName and customName ~= "" then
			return customName
		end
		if _G.CustomName and tostring(_G.CustomName) ~= "" then
			return tostring(_G.CustomName)
		end
		return LocalPlayer.DisplayName
	end

	local emojis = { "👑", "🔥", "💀", "😛😎", "😎", "🖤", "🤍" }
	local function randEmoji()
		return emojis[math.random(1, #emojis)]
	end

	local function sendChat(msg)
		if not msg or msg == "" then return end
		local clipped = string.sub(tostring(msg), 1, 190)
		pcall(function()
			if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				local channels = TextChatService:FindFirstChild("TextChannels")
				local rbxGeneral = channels and channels:FindFirstChild("RBXGeneral")
				if rbxGeneral then
					rbxGeneral:SendAsync(clipped)
					return
				end
			end
			local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			local sayReq = events and events:FindFirstChild("SayMessageRequest")
			if sayReq then
				sayReq:FireServer(clipped, "All")
			end
		end)
	end

	local function playAlertSound()
		task.spawn(function()
			pcall(function()
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://18667264971"
				sound.Volume = 1
				sound.Parent = SoundService
				sound:Play()
				sound.Ended:Once(function()
					sound:Destroy()
				end)
			end)
		end)
	end

	local function sendLoadingBanner(suffixText)
		task.spawn(function()
			local v1 = getTagName()
			local v2 = randEmoji()
			local v3 = "SPAMMER BY " .. v1 .. " " .. v2 .. " "
			local v4 = " " .. v1 .. " " .. suffixText
			local v5 = 190 - (#v3 + #v4)
			if v5 < 5 then v5 = 5 end
			sendChat(v3 .. string.rep("_", v5) .. v4)
		end)
	end

	local function buildPatternList(v1)
		local list = {
			"TMX MEH HALWA 🍮",
			"TMX MEH MULI 🥕",
			"TMX MEH GAJAR 🥕",
			"TMX MEH TINDA 🍈",
			"TMX MEH KARELA 🥒",
			"TMX MEH PYAAZ 🧅",
			"TMX MEH GOBHI 🥦",
			"TMX MEH NIMBU 🍋",
			"TMX MEH AAG 🔥",
			"TMX MEH PAANI 💧",
			"TMX MEH BARAF ❄️",
			"TMX MEH DHUA 💨",
			"TMX MEH BADAL ☁️",
			"TMX MEH BAARISH 🌧️",
			"TMX MEH BIJLI ⚡",
			"TMX MEH SURAJ ☀️",
			"TMX MEH TARA ⭐",
			"TMX MEH CHAND 🌙",
			"TMX MEH AASMAN 🌌",
			"TMX MEH MITTI 🪨",
			"TMX MEH PATHAR 🪨",
			"TMX MEH KANTA 🌵",
			"TMX MEH PHOOL 🌸",
			"TMX MEH GHAAS 🌱",
			"TMX MEH JUNGLE 🌳",
			"TMX MEH PED 🌲",
			"TMX MEH LAKDI 🪵",
			"TMX MEH LOHA ⛓️",
			"TMX MEH SONA 🏆",
			"TMX MEH CHANDI 🥈",
			"TMX MEH HEERA 💎",
			"TMX MEH KATHI 🪑",
			"TMX MEH MEZ 🪑",
			"TMX MEH ALMARI 🗄️",
			"TMX MEH DABBA 📦",
			"TMX MEH THAILI 🛍️",
			"TMX MEH BOTAL 🍼",
			"TMX MEH GLASS 🥃",
			"TMX MEH THALI 🍽️",
			"TMX MEH KATORA 🥣",
			"TMX MEH CHAMMACH 🥄",
			"TMX MEH FIRE 🔥",
			"FYTER BNEGA?🤣",
			"BCHE " .. v1 .. " ON TOP👑",
			"TMX MEH ROCKET 🚀",
			"TMX MEH ELECTRICITY ⚡",
			"TMX MEH SURF 😆",
			"LEAVE MARDE 🤣",
			v1 .. " PAPA ON TOP BOL 🔥",
			"TMX MEH BOOK 📚",
			"PIL GYA ITNI JALDI 🤣",
			"ITNA LALLU FYTER🤧",
			"CVR BYE BACCHA👑",
			"TMX MEH HALWA 🍮",
			"TMX MEH KARELA 🥒",
			"TMX MEH MULI 🥕",
			"TMX MEH BATATA 🥔",
			"TMX MEH PYAAZ 🧅",
			"TMX MEH GOBHI 🥦",
			"TMX MEH TINDA 🍈",
			"TMX MEH GAJAR 🥕",
			"TMX MEH NIMBU 🍋",
			"TMX MEH MIRCHI 🌶️",
			"TMX MEH ADRAK 🥔",
			"TMX MEH LASUN 🧄",
			"TMX MEH DAHI 🥛",
			"TMX MEH LASSI 🥛",
			"TMX MEH KHEER 🥣",
			"TMX MEH BISCUIT 🍪",
			"TMX MEH CHAI ☕",
			"TMX MEH COFFEE ☕",
			"TMX MEH JUICE 🍹",
			"TMX MEH SAMOSA 🥟",
			"TMX MEH PAKORA 🍤",
			"TMX MEH CHUTNEY 🍯",
			"TMX MEH ACHAR 🥒",
			"TMX MEH PAPAD 🥞",
			"TMX MEH ROTI 🍞",
			"TMX MEH CHAWAL 🍚",
			"TMX MEH DAL 🥣",
			"TMX MEH PANEER 🧀",
			"TMX MEH PETROLEUM",
			"DFFN?😔",
			"TMX MEH HELICOPTER",
			"TMX MEH QUANTUM",
			"TMX MEH ENTROPY",
			"TMX MEH EVOLUTION",
			"TMX MEH DNA",
			"TMX MEH NEURON",
			"TMX MEH PHOTOSYNTHESIS",
			"TMX MEH BLACK HOLE",
			"TMX MEH RELATIVITY",
			"TMX MEH OXIDATION",
			"TMX MEH FUSION",
			"TMX MEH FISSION",
			"TMX MEH GENETICS",
			"TMX MEH MITOCHONDRIA",
			"TMX MEH CELL",
			"TMX MEH ATOM",
			"TMX MEH MOLECULE",
			"TMX MEH PROTON",
			"TMX MEH NEUTRON",
			"TMX MEH ELECTRON",
			"TMX MEH PHOTON",
			"TMX MEH WAVE FUNCTION",
			"TMX MEH BIG BANG",
			"TMX MEH DARK MATTER",
			"TMX MEH DARK ENERGY",
			"TMX MEH SUPERNOVA",
			"TMX MEH NEUTRON STAR",
			"TMX MEH QUASAR",
			"TMX MEH HYPERSONIC",
			"TMX MEH THERMODYNAMICS",
			"TMX MEH DOOR",
			"TMX MEH HONEY",
			"TMX MEH TOY",
			"TMX MEH AIR",
			"TMX MEH BAG",
			"TMX MEH AIR CONDITIONER",
			"TMX MEH REMOTE",
			"TMX MEH TABLE",
			"TMX MEH TV",
			"TMX MEH CAR",
			"TMX MEH TYRE",
			"TMX MEH SHOES",
			"TMX MEH WIFI",
			"TMX MEH CHASHMA",
			"TMX MEH EARPHONE",
			"TMX MEH DIO",
			"TMX MEH SUZUKI ACCESS 125",
			"TMX MEH PERFUME",
			"TMX MEH SCREEN",
			"TMX MEH PANIPURI",
			"TMX MEH PILLOW",
			"TMX MEH FAN",
			"TMX MEH BAR",
			"TMX MEH HOSTEL",
			"BHAG JA BACHE",
			"TMX MEH DINO",
			"TMX MEH MAJDOOR",
			"TMX MEH SCRIPT",
			"TMX MEH TREE🌴",
			"TMX MEH CLIP",
			"TMX ALLU",
		}

		local onTop = v1 .. " ON TOP👑"
		local useSp = "USE " .. v1 .. " SPAMMER👑"

		list[145] = "TMX MEH GOAT"
		list[146] = "TMX MEH BLAZE"
		list[147] = "TMX MEH SALT"
		list[148] = "TMX MEH ROD"
		list[149] = "TMX MEH UNIVERSE"
		list[150] = "TMX MEH SOFA"
		list[151] = "TMX MEH KEYBOARD"
		list[152] = "TMX MEH SNIPER"
		list[153] = onTop
		list[154] = "TMX MEH CHUHA 🐀"
		list[155] = "TMX MEH BILLI 🐈"
		list[156] = "TMX MEH KUTTA 🐕"
		list[157] = "TMX MEH GADHA 🫏"
		list[158] = "TMX MEH SUAR 🐖"
		list[159] = "TMX MEH MENDAK 🐸"
		list[160] = "TMX MEH SAANP 🐍"
		list[161] = "TMX MEH CHIPKALI 🦎"
		list[162] = "TMX MEH MACHAR 🦟"
		list[163] = "TMX MEH MAKKHI 🪰"
		list[164] = "TMX MEH COCKROACH 🪳"
		list[165] = "TMX MEH BANDAR 🐒"
		list[166] = "TMX MEH BHALU 🐻"
		list[167] = "TMX MEH SHER 🦁"
		list[168] = "TMX MEH HATHI 🐘"
		list[169] = "TMX MEH OONT 🐪"
		list[170] = "TMX MEH BAKRI 🐐"
		list[171] = "TMX MEH MURGA 🐓"
		list[172] = "TMX MEH BATTAKH 🦆"
		list[173] = "TMX MEH TOTA 🦜"
		list[174] = "TMX MEH MONITOR"
		list[175] = "TMX MEH TABLE"
		list[176] = "TMX MEH GALAXLY"
		list[177] = "TMX MEH MUSHROOM"
		list[178] = "TMX MEH STONE"
		list[179] = "TMX MEH BOT"
		list[180] = "TMX MEH TAB"
		list[181] = "TMX MEH CYLINDER"
		list[182] = "TMX MEH KING"
		list[183] = "TMX MEH VOID"
		list[184] = "TMX MEH REAPER"
		list[185] = "TMX MEH GOD"
		list[186] = "TMX MEH MASTER"
		list[187] = "TMX MEH SCREEN 👻"
		list[188] = "TMX MEH PANIPURI 👾"
		list[189] = "TMX MEH BEAST"
		list[190] = "TMX MEH LEGEND"
		list[191] = "TMX MEH GHOST"
		list[192] = "TMX MEH NINJA"
		list[193] = "TMX MEH STAR"
		list[194] = "TMX MEH MOON"
		list[195] = "TMX MEH NEON"
		list[196] = "TMX MEH OMEGA"
		list[197] = "TMX MEH STICK"
		list[198] = "TMX MEH PAPER"
		list[199] = "TMX MEH STYLE"
		list[200] = "TMX MEH ALPHA"
		list[201] = "TMX MEH FISH"
		list[202] = "TMX MEH VENOM"
		list[203] = "TMX MEH CHAOS"
		list[204] = "TMX MEH BUILDING"
		list[205] = useSp
		list[206] = "TMX MEH JHADOO 🧹"
		list[207] = "TMX MEH POCHA 🧼"
		list[208] = "TMX MEH SABUN 🧼"
		list[209] = "TMX MEH BUCKET 🪣"
		list[210] = "TMX MEH LIGHT 💡"
		list[211] = "TMX MEH FAN 🌀"
		list[212] = "TMX MEH AC ❄️"
		list[213] = "TMX MEH HEATER 🔥"
		list[214] = "TMX MEH SWITCH 🔘"
		list[215] = "TMX MEH WIRE 🔌"
		list[216] = "TMX MEH BATTERY 🔋"
		list[217] = "TMX MEH REMOTE 📺"
		list[218] = "TMX MEH PHONE 📱"
		list[219] = "TMX MEH LAPTOP 💻"
		list[220] = "TMX MEH MOUSE 🖱️"
		list[221] = "TMX MEH KEYBOARD ⌨️"
		list[222] = "TMX MEH MIC 🎙️"
		list[223] = "TMX MEH SPEAKER 📢"
		list[224] = "TMX MEH CAMERA 📷"
		list[225] = "TMX MEH LENS 🔭"
		list[226] = "TMX MEH PAPER 📄"
		list[227] = "TMX MEH PEN 🖊️"
		list[228] = "TMX MEH PENCIL ✏️"
		list[229] = "TMX MEH ERASER 🧼"
		list[230] = "TMX MEH SCALE 📏"
		list[231] = "TMX MEH COMPASS 🧭"
		list[232] = "TMX MEH BAG 🎒"
		list[233] = "TMX MEH BOTTLE 🍼"
		list[234] = "TMX MEH SPOON 🥄"
		list[235] = "TMX MEH PLATE 🍽️"
		list[236] = "TMX MEH GLASS 🥃"
		list[237] = "TMX MEH JUG 🏺"
		list[238] = "TMX MEH TABLE 🪑"
		list[239] = "TMX MEH CHAIR 🪑"
		list[240] = "TMX MEH BED 🛏️"
		list[241] = "TMX MEH PILLOW ☁️"
		list[242] = "TMX MEH BLANKET 🛌"
		list[243] = "TMX MEH CURTAIN 🎞️"
		list[244] = "TMX MEH WINDOW 🪟"
		list[245] = "TMX MEH DOOR 🚪"
		list[246] = "TMX MEH WALL 🧱"
		list[247] = "TMX MEH FLOOR 🧱"
		list[248] = "TMX MEH ROOF 🏠"
		list[249] = "TMX MEH GATE ⛩️"
		list[250] = "TMX MEH ROAD 🛣️"
		list[251] = "TMX MEH STREET 🏘️"
		list[252] = "TMX MEH GALI 🏙️"
		list[253] = "TMX MEH CHOWK ⛲"
		list[254] = "TMX MEH PARK 🌳"
		list[255] = "TMX MEH TREE 🌴"
		list[256] = "TMX MEH FLOWER 🌸"
		list[257] = "TMX MEH GRASS 🌱"
		list[258] = "TMX MEH CLOUD ☁️"
		list[259] = "TMX MEH RAIN 🌧️"
		list[260] = "TMX MEH SUN ☀️"
		list[261] = "TMX MEH STAR ⭐"
		list[262] = "TMX MEH SKY 🌌"
		list[263] = "TMX MEH EARTH 🌍"
		list[264] = "TMX MEH MARS 🔴"
		list[265] = "TMX MEH JUPITER 🪐"
		list[266] = "TMX MEH BICYCLE 🚲"
		list[267] = "TMX MEH BIKE 🏍️"
		list[268] = "TMX MEH CAR 🚗"
		list[269] = "TMX MEH BUS 🚌"
		list[270] = "TMX MEH TRUCK 🚚"
		list[271] = "TMX MEH PLANE ✈️"
		list[272] = "TMX MEH SHIP 🚢"
		list[273] = "TMX MEH BOAT 🚤"
		list[274] = "TMX MEH CYCLE 🚲"
		list[275] = "TMX MEH RICKSHAW 🛺"
		list[276] = "TMX MEH AUTO 🛺"
		list[277] = "TMX MEH TAXI 🚕"
		list[278] = "TMX MEH HELMET 🪖"
		list[279] = "TMX MEH ENGINE ⚙️"
		list[280] = "TMX MEH WHEEL 🎡"
		list[281] = "TMX MEH HORN 📢"
		list[282] = "TMX MEH BRAKE 🛑"
		list[283] = "TMX MEH CLUTCH ⚙️"
		list[284] = "TMX MEH GEAR ⚙️"
		list[285] = "TMX MEH FUEL ⛽"
		list[286] = "TMX MEH PETROL ⛽"
		list[287] = "TMX MEH DIESEL ⛽"
		list[288] = "TMX MEH OIL 🛢️"
		list[289] = "TMX MEH AIR 💨"
		list[290] = "TMX MEH DUST 💨"
		list[291] = "TMX MEH SMOKE 🚬"
		list[292] = "TMX MEH FIRE 🔥"
		list[293] = "TMX MEH WATER 💧"
		list[294] = "TMX MEH ICE ❄️"
		list[295] = "TMX MEH STEAM 💨"
		list[296] = "TMX MEH GAS 💨"
		list[297] = "TMX MEH MUD 💩"
		list[298] = "TMX MEH STONE 🪨"
		list[299] = "TMX MEH SAND 🏖️"
		list[300] = "TMX MEH GOLD 🏆"
		list[301] = "TMX MEH SILVER 🥈"
		list[302] = "TMX MEH IRON ⛓️"
		list[303] = "TMX MEH PLASTIC 🧴"
		list[304] = "TMX MEH GLASS 🥛"
		list[305] = "TMX MEH WOOD 🪵"
		list[306] = "TMX MEH COAL ⬛"
		list[307] = "TMX MEH DIAMOND 💎"
		list[308] = "TMX MEH PEARL ⚪"
		list[309] = "TMX MEH RUBY 🔴"
		list[310] = "TMX MEH EMERALD 🟢"
		list[311] = "TMX MEH SAPPHIRE 🔵"
		list[312] = "TMX MEH CRYSTAL 🔮"
		list[313] = "TMX MEH MAGNET 🧲"
		list[314] = "TMX MEH MIRROR 🪞"
		list[315] = "TMX MEH LENS 🔭"
		list[316] = "TMX MEH PRISM 🌈"
		list[317] = "TMX MEH SHADOW 👤"
		list[318] = "TMX MEH ECHO 📢"
		list[319] = "TMX MEH SOUND 🎵"
		list[320] = "TMX MEH WAVE 🌊"
		list[321] = "TMX MEH PULSE 💓"

		return list
	end

	-- Global Name Input
	do
		Tab:Section({ Title = "Zero Mercy Config" })
		Tab:Input({
			Title = "Enter Your Name",
			Desc = "Custom tag name (blank uses DisplayName).",
			Placeholder = "Enter your name...",
			Value = customName or "",
			Callback = function(v)
				customName = (v and v ~= "") and v or nil
				_G.CustomName = customName
			end
		})
	end

	-- 3 Target Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer V1" })
		local S3 = {
			on = false,
			t1 = "",
			t2 = "",
			t3 = "",
			delay = 1.5,
			style = "@",
			announced = false,
		}
		local pool3 = {
			"TMX MEH STAR ⭐",
			"TMX MEH ICE ❄️",
			"TMX MEH AC ❄️",
			"TMX MEH AIR 💨",
			"TMX MEH WIRE 🔌",
			"TMX MEH MEZ 🪑",
			"TMX MEH TREE 🌲",
			"TMX MEH HATHI 🐘",
			"TMX MEH BAG 🎒",
			"TMX MEH GOLD 🏆",
			"TMX MEH JUG 🏺",
			"TMX MEH TABLE 🪑",
			"TMX MEH DHUA 💨",
		}
		local function format3(a1, a2, a3, a4, a5)
			local v1 = getTagName()
			local v2 = "SCRIPT BY " .. v1 .. " " .. randEmoji() .. " > "
			local v3 = "---- [ " .. a1 .. " ] ---→ " .. a4
			local v4 = "---- [ " .. a2 .. " ] ---→ " .. a4
			local v5 = "---- [ " .. a3 .. " ] ---→ " .. a4
			local v6 = 195 - (#v2 + #v3 + #v4 + #v5 + 8)
			if v6 < 8 then v6 = 8 end
			local v7 = math.floor(v6 / 4)
			if v7 < 2 then v7 = 2 end
			local str = ""
			if #a5 > 0 then
				while #str + #a5 <= v7 do
					str = str .. a5
				end
			end
			local v8 = v2 .. "\n" .. str .. "\n" .. v3 .. "\n" .. str .. "\n" .. v4 .. "\n" .. str .. "\n" .. v5 .. "\n" .. str
			if #v8 > 195 then
				v8 = string.sub(v8, 1, 195)
			end
			return v8
		end

		Tab:Input({ Title = "Target 1", Placeholder = "Name...", Callback = function(v) S3.t1 = v or "" end })
		Tab:Input({ Title = "Target 2", Placeholder = "Name...", Callback = function(v) S3.t2 = v or "" end })
		Tab:Input({ Title = "Target 3", Placeholder = "Name...", Callback = function(v) S3.t3 = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "1.5", Value = "1.5", Callback = function(v) S3.delay = tonumber(v) or 1.5 end })
		Tab:Input({ Title = "Line Style", Placeholder = "@", Value = "@", Callback = function(v) S3.style = (v and v ~= "") and v or "@" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer",
			Desc = "Starts/stops Zero Mercy spam V1.",
			Value = false,
			Callback = function(state)
				S3.on = state
				if not state then return end
				if not S3.announced then
					S3.announced = true
					playAlertSound()
					sendLoadingBanner("ZERO MERCY SPAM V1 LOADING....")
				end
				task.spawn(function()
					while S3.on and (Running == nil or Running) do
						local p1 = S3.t1 ~= "" and S3.t1 or "PLAYER1"
						local p2 = S3.t2 ~= "" and S3.t2 or "PLAYER2"
						local p3 = S3.t3 ~= "" and S3.t3 or "PLAYER3"
						local line = pool3[math.random(1, #pool3)]
						sendChat(format3(p1, p2, p3, line, S3.style))
						task.wait(S3.delay)
					end
					S3.on = false
				end)
			end
		})
		Track({ Disconnect = function() S3.on = false end })
	end

	-- 2 Target Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer V2" })
		local S2 = {
			on = false,
			t1 = "",
			t2 = "",
			delay = 1.5,
			style = "@",
			announced = false,
		}
		local pool2 = buildPatternList(getTagName())
		local function format2(a1, a2, a3, a4, a5)
			local v1 = getTagName()
			local v2 = "SCRIPT BY " .. v1 .. " " .. randEmoji() .. " > "
			local v3 = "---- [ " .. a1 .. " ] ---→ " .. a3
			local v4 = "---- [ " .. a2 .. " ] ---→ " .. a4
			local v5 = 190 - (#v2 + #v3 + #v4 + 4)
			if v5 < 0 then v5 = 0 end
			local v6 = math.floor(v5 / 2)
			local str = ""
			if #a5 > 0 and v6 > 0 then
				while #str + #a5 <= v6 do
					str = str .. a5
				end
			end
			local v7 = v2 .. "\n" .. str .. "\n" .. v3 .. "\n" .. str .. "\n" .. v4
			if #v7 > 190 then
				v7 = string.sub(v7, 1, 190)
			end
			return v7
		end

		Tab:Input({ Title = "Target 1", Placeholder = "Name...", Callback = function(v) S2.t1 = v or "" end })
		Tab:Input({ Title = "Target 2", Placeholder = "Name...", Callback = function(v) S2.t2 = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "1.5", Value = "1.5", Callback = function(v) S2.delay = tonumber(v) or 1.5 end })
		Tab:Input({ Title = "Line Style", Placeholder = "@", Value = "@", Callback = function(v) S2.style = (v and v ~= "") and v or "@" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer V2",
			Desc = "Starts/stops Zero Mercy 2 Target spam.",
			Value = false,
			Callback = function(state)
				S2.on = state
				if not state then return end
				if not S2.announced then
					S2.announced = true
					pool2 = buildPatternList(getTagName())
					playAlertSound()
					sendLoadingBanner("ZERO MERCY SPAM LOADING....")
				end
				task.spawn(function()
					while S2.on and (Running == nil or Running) do
						local p1 = S2.t1 ~= "" and S2.t1 or "PLAYER1"
						local p2 = S2.t2 ~= "" and S2.t2 or "PLAYER2"
						local item = pool2[math.random(1, #pool2)]
						sendChat(format2(p1, p2, item, item, S2.style))
						task.wait(S2.delay)
					end
					S2.on = false
				end)
			end
		})
		Track({ Disconnect = function() S2.on = false end })
	end

	-- New Pattern-1 Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV1" })
		local P1 = {
			on = false,
			target = "",
			delay = 2,
			style = "_",
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) P1.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) P1.delay = tonumber(v) or 2 end })
		Tab:Input({ Title = "Line Style", Placeholder = "_ @ # + ~", Value = "_", Callback = function(v) P1.style = (v and v ~= "") and v or "_" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer UV1",
			Desc = "Starts/stops Zero Mercy spam UV1.",
			Value = false,
			Callback = function(state)
				P1.on = state
				if not state then return end
				if P1.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					P1.on = false
					return
				end
				if not P1.announced then
					P1.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getTagName()
						local v2 = randEmoji()
						local v3 = string.rep("_", 153)
						sendChat("SPAMMER BY " .. v1 .. " " .. v2 .. " " .. v3 .. " " .. v1 .. " SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while P1.on and (Running == nil or Running) do
						local v1 = getTagName()
						local list = buildPatternList(v1)
						for _, item in pairs(list) do
							if not P1.on or (Running ~= nil and not Running) then break end
							local header = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local body = "[ " .. P1.target .. " ] " .. item
							local rem = 190 - (#header + #body + 4)
							if rem < 0 then rem = 0 end
							local half = math.floor(rem / 2)
							local pad = ""
							while #pad + #P1.style <= half do
								pad = pad .. P1.style
							end
							sendChat(header .. "\n" .. pad .. "\n" .. body .. "\n" .. pad)
							task.wait(P1.delay)
						end
					end
					P1.on = false
				end)
			end
		})
		Track({ Disconnect = function() P1.on = false end })
	end

	-- New Pattern-2 Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV2" })
		local P2 = {
			on = false,
			target = "",
			delay = 0.9,
			announced = false,
		}
		local dividerPattern = "___________@@@@@@@@@@@@@@@@@@@@@@@@@@@@@_________@@@@@@@@@@@@@@@@@@@@@@@________@@@@@@@@@@@@@@@@@@@@@@@@@@@@_______________________"

		Tab:Input({ Title = "Target Name", Placeholder = "Target name...", Callback = function(v) P2.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "0.9", Value = "0.9", Callback = function(v) P2.delay = tonumber(v) or 0.9 end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer UV2",
			Desc = "Starts/stops Zero Mercy Spam UV2.",
			Value = false,
			Callback = function(state)
				P2.on = state
				if not state then return end
				if not P2.announced then
					P2.announced = true
					sendLoadingBanner("ZERO MERCY SPAM LOADING....")
				end
				task.spawn(function()
					while P2.on and (Running == nil or Running) do
						local v1 = getTagName()
						local list = buildPatternList(v1)
						for _, item in ipairs(list) do
							if not P2.on or (Running ~= nil and not Running) then break end
							local tgt = P2.target ~= "" and P2.target or "PLAYER"
							local header = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local line = "> " .. tgt .. " " .. item
							local len = 190 - (#header + #line + 2)
							if len < 0 then len = 0 end
							local mid = string.sub(dividerPattern, 1, len)
							sendChat(header .. "\n" .. mid .. "\n" .. line)
							task.wait(P2.delay)
						end
					end
					P2.on = false
				end)
			end
		})
		Track({ Disconnect = function() P2.on = false end })
	end

	-- 100+ ROAST Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV3" })
		local R100 = {
			on = false,
			target = "",
			delay = 2,
			style = "_",
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) R100.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) R100.delay = tonumber(v) or 2 end })
		Tab:Input({ Title = "Line Style", Placeholder = "_ @ # + ~", Value = "_", Callback = function(v) R100.style = (v and v ~= "") and v or "_" end })
		Tab:Toggle({
			Title = "ZM ROAST Spammer",
			Desc = "Starts/stops Zero Mercy 100+ ROAST spam.",
			Value = false,
			Callback = function(state)
				R100.on = state
				if not state then return end
				if R100.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					R100.on = false
					return
				end
				if not R100.announced then
					R100.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getRawOrDisplayName()
						local v2 = randEmoji()
						local v3 = string.rep("_", 153)
						sendChat("SPAMMER BY " .. v1 .. " " .. v2 .. " " .. v3 .. " " .. v1 .. " SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while R100.on and (Running == nil or Running) do
						local v1 = getRawOrDisplayName()
						local list = buildPatternList(v1)
						for _, item in pairs(list) do
							if not R100.on or (Running ~= nil and not Running) then break end
							local v5 = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local v6 = " [ " .. R100.target .. " ] " .. item
							local v7 = 195 - (#v5 + #v6 + 2)
							if v7 < 0 then v7 = 0 end
							local str = ""
							while #str + #R100.style <= v7 do
								str = str .. R100.style
							end
							sendChat(v5 .. "\n" .. str .. "\n" .. v6)
							task.wait(R100.delay)
						end
					end
					R100.on = false
				end)
			end
		})
		Track({ Disconnect = function() R100.on = false end })
	end

	-- MINI ROASTER Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV4" })
		local MR = {
			on = false,
			target = "",
			delay = 2,
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) MR.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) MR.delay = tonumber(v) or 2 end })
		Tab:Toggle({
			Title = "MINI ROASTER Spammer",
			Desc = "Starts/stops Zero Mercy MINI ROASTER spam.",
			Value = false,
			Callback = function(state)
				MR.on = state
				if not state then return end
				if MR.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					MR.on = false
					return
				end
				if not MR.announced then
					MR.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getRawOrDisplayName()
						local v2 = string.rep("_", 153)
						sendChat("ROASTER BY " .. v1 .. " 👑 " .. v2 .. " " .. v1 .. "ZERO MERCY SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while MR.on and (Running == nil or Running) do
						local v1 = getRawOrDisplayName()
						local list = buildPatternList(v1)
						local pick = list[math.random(1, #list)]
						sendChat(MR.target .. " " .. pick)
						task.wait(MR.delay)
					end
					MR.on = false
				end)
			end
		})
		Track({ Disconnect = function() MR.on = false end })
	end
end)()


-- =========================================================================
-- BROOKHAVEN MENU (2nd menu) - own sidebar group, inside a function so the
-- script stays under Lua's local limit
-- =========================================================================
;(function()
local BH = {
    Connections = {}, Toggles = {}, ESPObjects = {}, ActiveObjects = {},
    TargetPlayer = nil, SavedWalkSpeed = nil, SavedJumpPower = nil,
    SelectedMusic = 1843559048, SelectedProp = "Blocks", SelectedHouseLot = 1,
    SelectedFireColor = "White", SelectedDupeItem = "Equipped Tool",
    DupeAmount = 25, OrbitAngle = 0, OrbitRadius = 6, OrbitSpeed = 4,
}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function notify(title, content, duration)
    pcall(function() Notify(title or "Brookhaven", content or "", "info", duration or 2.5) end)
end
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

BH.Connections.CharAdded = LocalPlayer.CharacterAdded:Connect(function(char)
    CurrentChar = char
    CurrentHRP = char:WaitForChild("HumanoidRootPart", 5) or char:FindFirstChild("Torso")
    CurrentHum = char:WaitForChild("Humanoid", 5)
    task.wait(0.2)
    if CurrentHum then
        if BH.SavedWalkSpeed then CurrentHum.WalkSpeed = BH.SavedWalkSpeed end
        if BH.SavedJumpPower then CurrentHum.JumpPower = BH.SavedJumpPower end
        if BH.Toggles.AntiSeat then CurrentHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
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

-- [ Waypoints ]
local SECRET_WAYPOINTS = {
    ["Secret Beach"] = Vector3.new(-279.0, 22.0, 1116.0),
    ["Secret Underground"] = Vector3.new(505.0, -75.0, 143.0),
    ["Secret Location 1"] = Vector3.new(223.2, -37.6, -153.5),
    ["Secret 2 (Mansion)"] = Vector3.new(-350.3, 45.4, -123.7),
    ["Secret 3 (Police Station)"] = Vector3.new(-151.8, 22.6, 7.8),
    ["Secret Room (Workshop)"] = Vector3.new(0.0, 4.0, -495.0),
    ["Secret Bunker"] = Vector3.new(-343.0, 4.0, -613.0),
    ["Limbo Platform"] = Vector3.new(18.0, -28.8, -61.8),
    ["X-Ray Room"] = Vector3.new(-349.0, 4.4, 98.0),
    ["Inside X-Ray"] = Vector3.new(-57.2, -11.8, 109.7),
    ["Under Boat"] = Vector3.new(-108.2, 0.3, 873.8),
    ["Under Spawn"] = Vector3.new(-26.0, -8.5, 14.0),
}

local TOWN_WAYPOINTS = {
    ["Spawn / Plaza"] = Vector3.new(-33.0, 4.0, -30.0),
    ["Police Station"] = Vector3.new(-150.0, 4.0, 30.0),
    ["Hospital"] = Vector3.new(-290.0, 4.0, 50.0),
    ["Bank"] = Vector3.new(-14.0, 4.0, 175.0),
    ["School"] = Vector3.new(-260.0, 4.0, 260.0),
    ["Airport"] = Vector3.new(380.0, 4.0, -200.0),
    ["Gas Station"] = Vector3.new(-20.0, 4.0, -320.0),
    ["Arcade"] = Vector3.new(160.0, 4.0, -80.0),
    ["Cemetery"] = Vector3.new(110.0, 4.0, 380.0),
    ["Fire Station"] = Vector3.new(140.0, 4.0, 110.0),
    ["Daycare"] = Vector3.new(170.0, 4.0, 230.0),
    ["Motel"] = Vector3.new(-180.0, 4.0, -140.0),
}

local FLAME_PALETTES = {
    White = { Color = Color3.fromRGB(255, 255, 255), Secondary = Color3.fromRGB(180, 180, 180) },
    Orange = { Color = Color3.fromRGB(255, 120, 20), Secondary = Color3.fromRGB(200, 50, 0) },
    Green = { Color = Color3.fromRGB(40, 255, 60), Secondary = Color3.fromRGB(0, 160, 20) },
    Blue = { Color = Color3.fromRGB(20, 160, 255), Secondary = Color3.fromRGB(0, 70, 200) },
    Purple = { Color = Color3.fromRGB(190, 50, 255), Secondary = Color3.fromRGB(110, 0, 160) },
    Dark = { Color = Color3.fromRGB(20, 20, 20), Secondary = Color3.fromRGB(5, 5, 5) },
}

local AUDIO_TRACKS = {
    ["Drift Phonk"] = 1843559048,
    ["Hardstyle Bass"] = 1837135064,
    ["Midnight Drive"] = 1843404009,
    ["Chill Echoes"] = 1843493489,
    ["Vibe Beat"] = 1843423456,
    ["Cyber City"] = 1842884920,
}

local ALL_GAME_TOOLS = {
    "AA-12", "AUG", "AmberStaff", "Apple", "AppleGreen", "Axe", "BabyBottle", "BabyBoy",
    "BabyGirl", "BabyHippo", "BabyMonkey", "BabyRattle", "Balloon", "Banana", "Baseball",
    "Basketball", "Baton", "Beaker", "Binocks", "Bloxaide", "BlueRaptorSoftToy", "Bomb",
    "Book", "Boombox", "BottledWater", "Bouquet", "Bow", "Box", "BoxOfChocolates",
    "BreakfestPlate1", "BrushAndPalette", "Bucket", "BurgerTray", "Burrito", "CakePink",
    "Camcorder", "Candle", "CandyBasket", "Cannon", "CarryOn", "CatWand", "Chainsaw", "ChainSaw",
    "ChineseTray", "ChipsGreen", "ChipsRed", "ChocolateBar", "ClapperBoard", "CleaningTrolley",
    "ClipBoard", "Coke", "Cones", "CookieChip", "CottonCandyPurple", "CreditCardBoy",
    "CreditCardGirl", "Crutches", "Cuffs", "Cupcake", "DSLR Camera", "DessertTray",
    "DinnerPlate1", "DinnerPlate2", "DinnerPlate3", "Donut", "DrumSticks", "DuffelBag",
    "ElectricGuitar", "EmergencyButton", "Envelope", "FireExtinguisher", "FireX",
    "FireworksBasket", "FishingRod", "Flashlight", "FlowerPot", "FoamFinger", "FoodCart",
    "FoodTray", "Football", "FrapMint", "FrapStrawberry", "GiftBag", "GlendaWand",
    "GlowingBatons", "GoldBar", "GrapplingHook", "Guda", "Guitar", "Hamburger", "Hammer",
    "Hershey", "HorseBrush", "HotDog", "Icecream", "KeyFab", "Knife", "Ladder",
    "Laptop", "LaserGun", "LaundryBasket", "Letter", "Lollipop", "LunchPlate1",
    "MagnifyingGlass", "MarshmallowStick", "MedicalBag", "MedicalGloves", "Microphone",
    "Milk", "Mocha", "MoneyBag", "Mop", "MuffinBlueBerry", "Mug", "NailGun", "Newspaper",
    "PaintBrush", "PaintRoller", "Pancakes", "PaperBag", "Parachute", "PetFoodBowl",
    "Pizza", "PizzaBox", "Popcorn", "Popsicle", "Present", "Pretzel", "PrisonTray",
    "PropMaker", "RadarGun", "Rake", "Reeses", "Ribbon", "Roses", "Sandwich", "Saucepan",
    "SchoolBag", "Scissors", "Scrubs", "Shield", "ShotPBlue", "Shovel", "Sign", "Skateboard",
    "SleepingBag", "SmokeGrenade", "Snowball", "SnowballCannon", "Snowboard", "SoccerBall",
    "Spatula", "Stethoscope", "StopSign", "Stretcher", "Suitcase", "Syringe", "Taco",
    "TakeOut", "TakeOutHappyBurger", "TakeOutPizza", "TapeMeasure", "Taser", "Tea",
    "TeddyBear", "TennisRacket", "Thermos", "Ticket", "Toast", "ToolBox", "Toothbrush",
    "Torch", "Towel", "ToyCar", "TrashBag", "Umbrella", "UraniumRod", "Vacuum", "Vase",
    "Wagon", "WalkieTalkie", "WaterBottle", "WaterGun", "WateringCan", "Weights",
    "Wheelchair", "Whip", "Winchester", "WineGlass", "Wrench", "YummyBread"
}


local BhSection = Window:Section({ Title = "Brookhaven", Icon = "home", Opened = true })
local Tabs = {
    Dashboard = BhSection:Tab({ Title = "Dashboard",     Icon = "home" }),
    Player    = BhSection:Tab({ Title = "Player",        Icon = "user" }),
    Teleports = BhSection:Tab({ Title = "Teleports",     Icon = "map-pin" }),
    Items     = BhSection:Tab({ Title = "Items & Dupe",  Icon = "package" }),
    Vehicles  = BhSection:Tab({ Title = "Vehicles",      Icon = "car" }),
    Target    = BhSection:Tab({ Title = "Target & Troll",Icon = "crosshair" }),
    Family    = BhSection:Tab({ Title = "Family & Baby", Icon = "heart" }),
    House     = BhSection:Tab({ Title = "House",         Icon = "lock" }),
    Visuals   = BhSection:Tab({ Title = "Visuals & ESP", Icon = "eye" }),
    Outfits   = BhSection:Tab({ Title = "Outfits",       Icon = "shirt" }),
    Music     = BhSection:Tab({ Title = "Music",         Icon = "music" }),
}
-- =========================================================================
-- TAB 1: DASHBOARD
-- =========================================================================
Tabs.Dashboard:Button({
    Title = "Copy Discord",
    Desc = "Copies invite link to clipboard",
    Callback = function()
        local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
        if clip then
            pcall(clip, "https://discord.gg/gW65gk7tg")
            notify("Discord", "Copied invite link to clipboard")
        else
            notify("Clipboard", "Clipboard function not supported")
        end
    end
})

Tabs.Dashboard:Section({ Title = "Server Info" })

local StatsCard = Tabs.Dashboard:Paragraph({
    Title = "Network & Server Status",
    Desc = "Loading ping and players..."
})

task.spawn(function()
    while task.wait(2.5) do
        if not Running then break end
        local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString():match("%d+") or 0)
        local fps = math.floor(Workspace:GetRealPhysicsFPS())
        local players = #Players:GetPlayers()
        StatsCard:SetDesc(string.format("Players: %d/32  |  Ping: %d ms  |  FPS: %d", players, ping, fps))
    end
end)

Tabs.Dashboard:Section({ Title = "Server Options" })

Tabs.Dashboard:Button({
    Title = "Rejoin Server",
    Desc = "Rejoins the same server",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})

Tabs.Dashboard:Button({
    Title = "Server Hop",
    Desc = "Finds and joins a different public server",
    Callback = function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local success, result = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(url))
        end)
        if success and result and result.data then
            for _, s in ipairs(result.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end
        notify("Server Hop", "No other servers found")
    end
})

-- =========================================================================
-- TAB 2: PLAYER
-- =========================================================================
Tabs.Player:Section({ Title = "Movement" })

Tabs.Player:Slider({
    Title = "WalkSpeed",
    Desc = "Adjust character walking speed",
    Value = { Min = 16, Max = 250, Default = 16 },
    Callback = function(val)
        BH.SavedWalkSpeed = val
        local hum = getHum()
        if hum then hum.WalkSpeed = val end
    end
})

Tabs.Player:Slider({
    Title = "JumpPower",
    Desc = "Adjust character jump power",
    Value = { Min = 50, Max = 300, Default = 50 },
    Callback = function(val)
        BH.SavedJumpPower = val
        local hum = getHum()
        if hum then hum.JumpPower = val end
    end
})

Tabs.Player:Toggle({
    Title = "Infinite Jump",
    Desc = "Jump continuously in mid-air",
    Value = false,
    Callback = function(state)
        BH.Toggles.InfJump = state
        if state then
            BH.Connections.InfJump = UserInputService.JumpRequest:Connect(function()
                if BH.Toggles.InfJump then
                    local hum = getHum()
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end
            end)
        else
            if BH.Connections.InfJump then
                BH.Connections.InfJump:Disconnect()
                BH.Connections.InfJump = nil
            end
        end
    end
})

Tabs.Player:Toggle({
    Title = "Fly",
    Desc = "Fly around the map (WASD + Space/Shift)",
    Value = false,
    Callback = function(state)
        BH.Toggles.Flight = state
        local hrp = getHRP()
        if not hrp then return end

        if state then
            local bv = Instance.new("BodyVelocity")
            local bg = Instance.new("BodyGyro")
            bv.Name = "ZMBH_FlightVelocity"
            bg.Name = "ZMBH_FlightGyro"
            bv.MaxForce = Vector3.new(9e5, 9e5, 9e5)
            bg.MaxTorque = Vector3.new(9e5, 9e5, 9e5)
            bv.Velocity = Vector3.zero
            bg.CFrame = hrp.CFrame
            bv.Parent = hrp
            bg.Parent = hrp

            BH.Connections.Flight = RunService.RenderStepped:Connect(function()
                if not BH.Toggles.Flight or not hrp.Parent then return end
                bg.CFrame = Camera.CFrame
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir * 65
            end)
        else
            if BH.Connections.Flight then
                BH.Connections.Flight:Disconnect()
                BH.Connections.Flight = nil
            end
            for _, name in ipairs({"ZMBH_FlightVelocity", "ZMBH_FlightGyro"}) do
                local inst = hrp:FindFirstChild(name)
                if inst then inst:Destroy() end
            end
        end
    end
})

Tabs.Player:Toggle({
    Title = "Noclip",
    Desc = "Walk directly through walls and doors",
    Value = false,
    Callback = function(state)
        BH.Toggles.Noclip = state
        if state then
            BH.Connections.Noclip = RunService.Stepped:Connect(function()
                if not BH.Toggles.Noclip then return end
                local char = getChar()
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        else
            if BH.Connections.Noclip then
                BH.Connections.Noclip:Disconnect()
                BH.Connections.Noclip = nil
            end
        end
    end
})

Tabs.Player:Section({ Title = "Player Utilities" })

Tabs.Player:Toggle({
    Title = "Anti-Seat",
    Desc = "Prevents your character from sitting down",
    Value = false,
    Callback = function(state)
        local hum = getHum()
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not state)
        end
    end
})

Tabs.Player:Toggle({
    Title = "Click TP",
    Desc = "Hold Ctrl and Click anywhere to teleport",
    Value = false,
    Callback = function(state)
        BH.Toggles.ClickTP = state
        if state then
            BH.Connections.ClickTP = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                    local mouse = LocalPlayer:GetMouse()
                    if mouse.Hit then
                        teleportTo(mouse.Hit.Position + Vector3.new(0, 3, 0))
                    end
                end
            end)
        else
            if BH.Connections.ClickTP then
                BH.Connections.ClickTP:Disconnect()
                BH.Connections.ClickTP = nil
            end
        end
    end
})

Tabs.Player:Toggle({
    Title = "Freecam",
    Desc = "Fly the camera freely through walls",
    Value = false,
    Callback = function(state)
        BH.Toggles.FreeCam = state
        local hrp = getHRP()
        if state and hrp then
            hrp.Anchored = true
            Camera.CameraType = Enum.CameraType.Scriptable
            BH.Connections.FreeCam = RunService.RenderStepped:Connect(function()
                if not BH.Toggles.FreeCam then return end
                local camCFrame = Camera.CFrame
                local move = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
                Camera.CFrame = camCFrame + (move * 1.5)
            end)
        else
            if BH.Connections.FreeCam then
                BH.Connections.FreeCam:Disconnect()
                BH.Connections.FreeCam = nil
            end
            if hrp then hrp.Anchored = false end
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
})

-- =========================================================================
-- TAB 3: TELEPORTS
-- =========================================================================
Tabs.Teleports:Section({ Title = "Secret Locations" })

local secretNames = {}
for name in pairs(SECRET_WAYPOINTS) do table.insert(secretNames, name) end
table.sort(secretNames)

local selectedSecret = secretNames[1]
Tabs.Teleports:Dropdown({
    Title = "Select Secret Location",
    Values = secretNames,
    Value = selectedSecret,
    Callback = function(val)
        selectedSecret = val
    end
})

Tabs.Teleports:Button({
    Title = "Teleport to Secret Location",
    Desc = "Warps directly to the selected secret room",
    Callback = function()
        local pos = SECRET_WAYPOINTS[selectedSecret]
        if pos then
            teleportTo(pos)
            notify("Teleport", "Warped to " .. selectedSecret)
        end
    end
})

Tabs.Teleports:Section({ Title = "Town Locations" })

local townNames = {}
for name in pairs(TOWN_WAYPOINTS) do table.insert(townNames, name) end
table.sort(townNames)

local selectedTown = townNames[1]
Tabs.Teleports:Dropdown({
    Title = "Select Town Location",
    Values = townNames,
    Value = selectedTown,
    Callback = function(val)
        selectedTown = val
    end
})

Tabs.Teleports:Button({
    Title = "Teleport to Town Location",
    Desc = "Warps to the selected landmark",
    Callback = function()
        local pos = TOWN_WAYPOINTS[selectedTown]
        if pos then
            teleportTo(pos)
            notify("Teleport", "Warped to " .. selectedTown)
        end
    end
})

-- =========================================================================
-- TAB 4: ITEMS & DUPE
-- =========================================================================
Tabs.Items:Section({ Title = "Fast Item Duplicator" })

Tabs.Items:Slider({
    Title = "Dupe Amount",
    Desc = "Number of copies to duplicate simultaneously",
    Step = 1,
    Value = { Min = 1, Max = 100, Default = 25 },
    Callback = function(val)
        BH.DupeAmount = val
    end
})

local dupeItemsList = {
    "Equipped Tool",
    "ChainSaw",
    "MoneyGun",
    "Cannon",
    "NuclearBarrel",
    "Crystals",
    "SnowballCannon",
    "SuperCannon",
    "DuffleBagMoney",
}

Tabs.Items:Dropdown({
    Title = "Item to Duplicate",
    Values = dupeItemsList,
    Value = BH.SelectedDupeItem,
    Callback = function(val)
        BH.SelectedDupeItem = val
    end
})

Tabs.Items:Button({
    Title = "Duplicate Selected Item (Async)",
    Desc = "Spawns item copies asynchronously with zero delay",
    Callback = function()
        if not Remotes.Tool then return end
        local targetName = BH.SelectedDupeItem
        if targetName == "Equipped Tool" then
            local char = getChar()
            local held = char and char:FindFirstChildOfClass("Tool")
            if held then
                targetName = held.Name
            else
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local first = bp and bp:FindFirstChildOfClass("Tool")
                if first then
                    targetName = first.Name
                else
                    notify("Dupe", "Hold an item or choose one from the list")
                    return
                end
            end
        end

        for i = 1, BH.DupeAmount do
            task.spawn(function()
                pcall(function()
                    Remotes.Tool:InvokeServer("PickingTools", targetName)
                end)
            end)
        end
        notify("Dupe", string.format("Duplicating %d copies of %s asynchronously!", BH.DupeAmount, targetName))
    end
})

Tabs.Items:Button({
    Title = "Duplicate All Backpack Items (Async)",
    Desc = "Duplicates every tool in your inventory in parallel",
    Callback = function()
        if not Remotes.Tool then return end
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local char = getChar()
        local found = {}
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and not table.find(found, t.Name) then
                    table.insert(found, t.Name)
                end
            end
        end
        if char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") and not table.find(found, t.Name) then
                    table.insert(found, t.Name)
                end
            end
        end

        if #found == 0 then
            notify("Dupe", "No tools found in your backpack")
            return
        end

        for _, name in ipairs(found) do
            for i = 1, math.min(BH.DupeAmount, 25) do
                task.spawn(function()
                    pcall(function()
                        Remotes.Tool:InvokeServer("PickingTools", name)
                    end)
                end)
            end
        end
        notify("Dupe", string.format("Duplicating %d item types asynchronously!", #found))
    end
})

Tabs.Items:Button({
    Title = "Get All Items (Instant Async)",
    Desc = "Concurrently fetches all missing items into backpack",
    Callback = function()
        local toolRemote = Remotes.Tool
        if not toolRemote then
            notify("Items", "Tool remote not found")
            return
        end
        local playerBackpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local playerCharacter = LocalPlayer.Character

        local count = 0
        for _, toolName in ipairs(ALL_GAME_TOOLS) do
            task.spawn(function()
                local hasTool = (playerBackpack and playerBackpack:FindFirstChild(toolName)) or (playerCharacter and playerCharacter:FindFirstChild(toolName))
                if not hasTool then
                    pcall(function()
                        toolRemote:InvokeServer("PickingTools", toolName)
                    end)
                end
            end)
            count += 1
        end
        notify("Items", string.format("Fetching %d items concurrently!", count))
    end
})

Tabs.Items:Section({ Title = "Secret Items" })

local SECRET_TOOLS_LIST = {
    ["ChainSaw"] = "ChainSaw",
    ["Money Gun"] = "MoneyGun",
    ["Cannon"] = "Cannon",
    ["Nuclear Barrel"] = "NuclearBarrel",
    ["Snow Cannon"] = "SnowballCannon",
    ["Crystals"] = "Crystals",
    ["Super Cannon"] = "SuperCannon",
    ["Money Bag"] = "DuffleBagMoney",
}

for title, name in pairs(SECRET_TOOLS_LIST) do
    Tabs.Items:Button({
        Title = "Get " .. title,
        Desc = "Instantly gives you " .. title,
        Callback = function()
            equipToolByName(name)
            notify("Items", "Got " .. title)
        end
    })
end

Tabs.Items:Section({ Title = "Inventory Controls" })

Tabs.Items:Button({
    Title = "Equip All Tools",
    Desc = "Equips every tool in your backpack at once",
    Callback = function()
        local char = getChar()
        local hum = getHum()
        if char and hum then
            for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if t:IsA("Tool") then hum:EquipTool(t) end
            end
        end
        notify("Items", "Equipped all tools")
    end
})

Tabs.Items:Button({
    Title = "Drop All Items",
    Desc = "Drops all tools out of your inventory onto the floor",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        local n = 0
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") then
                t.Parent = Workspace
                if t:FindFirstChild("Handle") then
                    t.Handle.CFrame = hrp.CFrame * CFrame.new(math.random(-4, 4), 2, math.random(-4, 4))
                end
                n += 1
            end
        end
        notify("Items", "Dropped " .. n .. " tools")
    end
})

Tabs.Items:Button({
    Title = "Clear Inventory",
    Desc = "Deletes all tools in your backpack",
    Callback = function()
        if Remotes.ClearTools then Remotes.ClearTools:FireServer() end
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") then t:Destroy() end
        end
        notify("Items", "Inventory cleared")
    end
})

Tabs.Items:Section({ Title = "Prop Trails" })

local TRAIL_PROPS = {
    "Blocks", "Fire", "Bunkers", "Snowman", "Trampoline", "Horses", "Dogs", "Blue Lights"
}

Tabs.Items:Dropdown({
    Title = "Select Prop for Trail",
    Values = TRAIL_PROPS,
    Value = BH.SelectedProp,
    Callback = function(val)
        BH.SelectedProp = val
    end
})

Tabs.Items:Toggle({
    Title = "Start Prop Trail",
    Desc = "Leaves trailing props behind your character as you walk",
    Value = false,
    Callback = function(state)
        BH.Toggles.Trails = state
        if state then
            task.spawn(function()
                while BH.Toggles.Trails do
                    local hrp = getHRP()
                    if hrp then
                        local p = Instance.new("Part")
                        p.Size = Vector3.new(2, 2, 2)
                        p.Position = hrp.Position - (hrp.CFrame.LookVector * 4)
                        p.Anchored = true
                        p.CanCollide = false
                        p.Material = Enum.Material.Neon
                        p.Color = Color3.fromHSV(tick() % 4 / 4, 1, 1)
                        p.Parent = Workspace
                        game:GetService("Debris"):AddItem(p, 3)
                    end
                    task.wait(0.12)
                end
            end)
        end
    end
})

-- =========================================================================
-- TAB 5: VEHICLES
-- =========================================================================
Tabs.Vehicles:Section({ Title = "Car Speed & Handling" })

local function getLocalCar()
    local hum = getHum()
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        local car = seat:FindFirstAncestorOfClass("Model")
        return car or seat.Parent, seat
    end
    local vf = Workspace:FindFirstChild("Vehicles")
    if vf and hum then
        for _, car in ipairs(vf:GetChildren()) do
            local s = car:FindFirstChildWhichIsA("VehicleSeat", true)
            if s and s.Occupant == hum then
                return car, s
            end
        end
    end
    return nil, nil
end

local function getAllVehicles()
    local res = {}
    local vf = Workspace:FindFirstChild("Vehicles")
    if vf then
        for _, v in ipairs(vf:GetChildren()) do
            if v:IsA("Model") then table.insert(res, v) end
        end
    end
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and (v:FindFirstChildWhichIsA("VehicleSeat") or v.Name:lower():find("car")) then
            if not table.find(res, v) then table.insert(res, v) end
        end
    end
    return res
end

Tabs.Vehicles:Slider({
    Title = "Car Speed",
    Desc = "Set vehicle maximum speed",
    Value = { Min = 10, Max = 300, Default = 45 },
    Callback = function(val)
        local _, seat = getLocalCar()
        if seat then seat.MaxSpeed = val end
    end
})

Tabs.Vehicles:Toggle({
    Title = "Speed 3 in 1 (No Gamepass Boost)",
    Desc = "Boosts acceleration and torque without paying for gamepass",
    Value = false,
    Callback = function(state)
        BH.Toggles.CarBoost = state
        if state then
            BH.Connections.CarBoost = RunService.Heartbeat:Connect(function()
                if not BH.Toggles.CarBoost then return end
                local car, seat = getLocalCar()
                if seat and seat.Throttle ~= 0 then
                    seat.Torque = 999999
                    local forward = seat.CFrame.LookVector * (seat.Throttle * 1.5)
                    local root = car.PrimaryPart or seat
                    root.AssemblyLinearVelocity = Vector3.new(forward.X * 85, root.AssemblyLinearVelocity.Y, forward.Z * 85)
                end
            end)
        else
            if BH.Connections.CarBoost then
                BH.Connections.CarBoost:Disconnect()
                BH.Connections.CarBoost = nil
            end
        end
    end
})

Tabs.Vehicles:Toggle({
    Title = "Car Fly",
    Desc = "Fly your car in the air using WASD",
    Value = false,
    Callback = function(state)
        BH.Toggles.CarFly = state
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if not root then return end

        if state then
            local bv = Instance.new("BodyVelocity")
            local bg = Instance.new("BodyGyro")
            bv.Name = "ZMBH_CarFlyBV"
            bg.Name = "ZMBH_CarFlyBG"
            bv.MaxForce = Vector3.new(9e5, 9e5, 9e5)
            bg.MaxTorque = Vector3.new(9e5, 9e5, 9e5)
            bv.Velocity = Vector3.zero
            bg.CFrame = root.CFrame
            bv.Parent = root
            bg.Parent = root

            BH.Connections.CarFly = RunService.RenderStepped:Connect(function()
                if not BH.Toggles.CarFly or not root.Parent then return end
                bg.CFrame = Camera.CFrame
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir * 75
            end)
        else
            if BH.Connections.CarFly then
                BH.Connections.CarFly:Disconnect()
                BH.Connections.CarFly = nil
            end
            for _, name in ipairs({"ZMBH_CarFlyBV", "ZMBH_CarFlyBG"}) do
                local inst = root:FindFirstChild(name)
                if inst then inst:Destroy() end
            end
        end
    end
})

Tabs.Vehicles:Toggle({
    Title = "Auto Unflip",
    Desc = "Automatically flips vehicle right-side up if inverted",
    Value = false,
    Callback = function(state)
        BH.Toggles.AutoRight = state
        if state then
            BH.Connections.AutoRight = RunService.Heartbeat:Connect(function()
                if not BH.Toggles.AutoRight then return end
                local car, seat = getLocalCar()
                local root = car and (car.PrimaryPart or seat)
                if root and root.CFrame.UpVector.Y < 0.2 then
                    root.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, math.rad(root.Orientation.Y), 0)
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        else
            if BH.Connections.AutoRight then
                BH.Connections.AutoRight:Disconnect()
                BH.Connections.AutoRight = nil
            end
        end
    end
})

Tabs.Vehicles:Section({ Title = "Car Lighting & Colors" })

Tabs.Vehicles:Toggle({
    Title = "Hazard Lights",
    Desc = "Turns on car hazard lights",
    Value = false,
    Callback = function()
        if Remotes.Car then Remotes.Car:FireServer("HazardLights") end
    end
})

Tabs.Vehicles:Toggle({
    Title = "Headlights",
    Desc = "Turns on car headlights",
    Value = false,
    Callback = function()
        if Remotes.Car then Remotes.Car:FireServer("Headlights") end
    end
})

Tabs.Vehicles:Toggle({
    Title = "Rainbow Car Color",
    Desc = "Continuously cycles your car color through the rainbow",
    Value = false,
    Callback = function(state)
        BH.Toggles.ChromaCar = state
        if state then
            task.spawn(function()
                local hue = 0
                while BH.Toggles.ChromaCar do
                    hue = (hue + 0.03) % 1
                    if Remotes.Car then
                        Remotes.Car:FireServer("CarColor", Color3.fromHSV(hue, 1, 1))
                    end
                    task.wait(0.2)
                end
            end)
        end
    end
})

Tabs.Vehicles:Section({ Title = "World Vehicle Controls" })

Tabs.Vehicles:Button({
    Title = "Teleport All Cars to Me",
    Desc = "Teleports all vehicles on the map to your location",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        for _, model in ipairs(getAllVehicles()) do
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if root then
                pcall(function()
                    model:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(math.random(-15, 15), 3, math.random(-15, 15)))
                end)
            end
        end
        notify("Vehicles", "Teleported all vehicles")
    end
})

Tabs.Vehicles:Button({
    Title = "Teleport All Horses to Me",
    Desc = "Teleports all horses to your location",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        for _, v in ipairs(Workspace:GetChildren()) do
            if v:IsA("Model") and v.Name:lower():find("horse") then
                local root = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
                if root then
                    pcall(function()
                        v:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(math.random(-10, 10), 2, math.random(-10, 10)))
                    end)
                end
            end
        end
        notify("Vehicles", "Teleported all horses")
    end
})

Tabs.Vehicles:Button({
    Title = "Fling All Cars",
    Desc = "Flings all unanchored vehicles into the sky",
    Callback = function()
        for _, model in ipairs(getAllVehicles()) do
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if root and not root.Anchored then
                root.AssemblyLinearVelocity = Vector3.new(math.random(-300, 300), 400, math.random(-300, 300))
                root.AssemblyAngularVelocity = Vector3.new(300, 300, 300)
            end
        end
        notify("Vehicles", "Flung all vehicles")
    end
})

-- =========================================================================
-- TAB 6: TARGET & TROLL
-- =========================================================================
Tabs.Target:Section({ Title = "Select Target Player" })

local PlayerDropdown = Tabs.Target:Dropdown({
    Title = "Player List",
    Values = getPlayerList(),
    Value = "None",
    Callback = function(selected)
        BH.TargetPlayer = getPlayerByName(selected)
    end
})

local function refreshPlayerListDropdown()
    pcall(function()
        local list = getPlayerList()
        local current = BH.TargetPlayer and BH.TargetPlayer.Name or "None"
        if not table.find(list, current) then current = "None" end
        PlayerDropdown:Refresh(list, current)
    end)
end

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    refreshPlayerListDropdown()
end)

Players.PlayerRemoving:Connect(function(p)
    if BH.TargetPlayer == p then BH.TargetPlayer = nil end
    task.wait(0.5)
    refreshPlayerListDropdown()
end)

Tabs.Target:Button({
    Title = "Refresh Player List",
    Desc = "Updates dropdown with players in the server",
    Callback = function()
        refreshPlayerListDropdown()
        notify("Players", "Player list refreshed")
    end
})

Tabs.Target:Button({
    Title = "Goto Player",
    Desc = "Teleports you directly behind the target player",
    Callback = function()
        if not BH.TargetPlayer then notify("Target", "Select a target first") return end
        local tHRP = getHRP(BH.TargetPlayer)
        if tHRP then
            teleportTo(tHRP.CFrame * CFrame.new(0, 0, 3))
            notify("Target", "Teleported to " .. BH.TargetPlayer.Name)
        end
    end
})

Tabs.Target:Toggle({
    Title = "Spectate Player",
    Desc = "Views the target player's camera perspective",
    Value = false,
    Callback = function(state)
        if state then
            if not BH.TargetPlayer then notify("Target", "Select a target first") return end
            local hum = getHum(BH.TargetPlayer)
            if hum then Camera.CameraSubject = hum end
        else
            local hum = getHum()
            if hum then Camera.CameraSubject = hum end
        end
    end
})

Tabs.Target:Section({ Title = "Orbit Player" })

Tabs.Target:Slider({
    Title = "Orbit Radius",
    Desc = "Distance around target player",
    Step = 1,
    Value = { Min = 3, Max = 30, Default = 6 },
    Callback = function(val)
        BH.OrbitRadius = val
    end
})

Tabs.Target:Slider({
    Title = "Orbit Speed",
    Desc = "Rotational speed around target player",
    Step = 1,
    Value = { Min = 1, Max = 15, Default = 4 },
    Callback = function(val)
        BH.OrbitSpeed = val
    end
})

Tabs.Target:Toggle({
    Title = "Orbit Target",
    Desc = "Spins around target player continuously",
    Value = false,
    Callback = function(state)
        BH.Toggles.Orbit = state
        if state then
            if not BH.TargetPlayer then notify("Target", "Select a target first") return end
            BH.Connections.Orbit = RunService.RenderStepped:Connect(function(dt)
                if not BH.Toggles.Orbit or not BH.TargetPlayer then return end
                local tHRP = getHRP(BH.TargetPlayer)
                local myHRP = getHRP()
                if tHRP and myHRP then
                    BH.OrbitAngle = (BH.OrbitAngle + dt * BH.OrbitSpeed) % (math.pi * 2)
                    local offset = Vector3.new(math.cos(BH.OrbitAngle) * BH.OrbitRadius, 1, math.sin(BH.OrbitAngle) * BH.OrbitRadius)
                    myHRP.CFrame = CFrame.new(tHRP.Position + offset, tHRP.Position)
                end
            end)
        else
            if BH.Connections.Orbit then
                BH.Connections.Orbit:Disconnect()
                BH.Connections.Orbit = nil
            end
        end
    end
})

Tabs.Target:Section({ Title = "Troll Features" })

Tabs.Target:Button({
    Title = "Bring By Couch",
    Desc = "Spawns a couch beneath the target player to pull them",
    Callback = function()
        if not BH.TargetPlayer then notify("Target", "Select a target first") return end
        local tHRP = getHRP(BH.TargetPlayer)
        local myHRP = getHRP()
        if tHRP and myHRP and Remotes.Props then
            Remotes.Props:FireServer("Couch", tHRP.CFrame * CFrame.new(0, -1, 0))
            task.wait(0.3)
            Remotes.Props:FireServer("Couch", myHRP.CFrame * CFrame.new(0, 0, -4))
            notify("Troll", "Brought " .. BH.TargetPlayer.Name)
        end
    end
})

Tabs.Target:Button({
    Title = "Kill / Void By Couch",
    Desc = "Pulls target onto couch and drops into the void",
    Callback = function()
        if not BH.TargetPlayer then notify("Target", "Select a target first") return end
        local tHRP = getHRP(BH.TargetPlayer)
        if tHRP and Remotes.Props then
            Remotes.Props:FireServer("Couch", tHRP.CFrame * CFrame.new(0, -1, 0))
            task.wait(0.3)
            Remotes.Props:FireServer("Couch", CFrame.new(0, -450, 0))
            notify("Troll", "Voided " .. BH.TargetPlayer.Name)
        end
    end
})

Tabs.Target:Button({
    Title = "Kill By Car",
    Desc = "Teleports vehicle directly into target player",
    Callback = function()
        if not BH.TargetPlayer then notify("Target", "Select a target first") return end
        local tHRP = getHRP(BH.TargetPlayer)
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if root and tHRP then
            root.CFrame = tHRP.CFrame * CFrame.new(0, 1, -2)
            root.AssemblyLinearVelocity = tHRP.CFrame.LookVector * 150
            notify("Troll", "Crushed " .. BH.TargetPlayer.Name)
        else
            notify("Troll", "Spawn and sit in a car first")
        end
    end
})

Tabs.Target:Button({
    Title = "Fling Target Player",
    Desc = "Spins into the target player at high velocity",
    Callback = function()
        if not BH.TargetPlayer then notify("Target", "Select a target first") return end
        local tHRP = getHRP(BH.TargetPlayer)
        local myHRP = getHRP()
        if tHRP and myHRP then
            task.spawn(function()
                local bv = Instance.new("BodyAngularVelocity")
                bv.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                bv.AngularVelocity = Vector3.new(0, 99999, 0)
                bv.Parent = myHRP
                for i = 1, 20 do
                    if not tHRP.Parent then break end
                    myHRP.CFrame = tHRP.CFrame * CFrame.new(math.random(-2, 2), 0, math.random(-2, 2))
                    task.wait(0.05)
                end
                bv:Destroy()
            end)
            notify("Troll", "Flung " .. BH.TargetPlayer.Name)
        end
    end
})

-- =========================================================================
-- TAB 7: FAMILY & BABY
-- =========================================================================
Tabs.Family:Section({ Title = "Family Controls" })

Tabs.Family:Button({
    Title = "Create Family",
    Desc = "Creates your in-game family (Required for baby features)",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("CreateFamily")
            notify("Family", "Created family")
        end
    end
})

Tabs.Family:Button({
    Title = "Invite All Players to Family",
    Desc = "Sends family invites to everyone in the server",
    Callback = function()
        if Remotes.PlayerTrigger then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayerTrigger:FireServer("FamilyInvite", p)
                end
            end
            notify("Family", "Invited all players to family")
        end
    end
})

Tabs.Family:Section({ Title = "Baby Controls" })

Tabs.Family:Button({
    Title = "Send Baby Boy",
    Desc = "Spawns a baby that follows you or your target",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("SpawnChild", "Boy")
            if BH.TargetPlayer then
                Remotes.BabyFollow:FireServer("CharacterFollowSpawnPlayer", BH.TargetPlayer.Name)
            end
            notify("Baby", "Spawned baby")
        end
    end
})

Tabs.Family:Button({
    Title = "Respawn Baby Boy",
    Desc = "Respawns your baby boy next to you",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("SpawnChild", "Boy")
            notify("Baby", "Respawned baby")
        end
    end
})

Tabs.Family:Button({
    Title = "Delete Baby",
    Desc = "Removes following baby character",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("DeleteFollowCharacter")
            notify("Baby", "Deleted baby")
        end
    end
})

-- =========================================================================
-- TAB 8: HOUSE
-- =========================================================================
Tabs.House:Section({ Title = "House Security" })

Tabs.House:Button({
    Title = "Lock House (Ban All)",
    Desc = "Bans all other players from your house property",
    Callback = function()
        if Remotes.PlayersHouse then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayersHouse:FireServer("BanPlayerFromHouse", p)
                end
            end
            notify("House", "Banned all players from house")
        end
    end
})

Tabs.House:Button({
    Title = "Unlock House (Unban All)",
    Desc = "Unbans all players from your house property",
    Callback = function()
        if Remotes.PlayersHouse then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayersHouse:FireServer("UnBanPlayerFromHouse", p)
                end
            end
            notify("House", "Unbanned all players from house")
        end
    end
})

Tabs.House:Toggle({
    Title = "Bypass House Barriers",
    Desc = "Walk freely through locked house ban barriers",
    Value = false,
    Callback = function(state)
        BH.Toggles.BypassBarriers = state
        if state then
            BH.Connections.Bypass = RunService.Stepped:Connect(function()
                if not BH.Toggles.BypassBarriers then return end
                local lots = Workspace:FindFirstChild("001_Lots")
                if lots then
                    for _, l in ipairs(lots:GetChildren()) do
                        for _, obj in ipairs(l:GetDescendants()) do
                            if obj:IsA("BasePart") and (obj.Name == "Barrier" or obj.Name:find("HouseBarrier") or obj.Name:find("BannedPlayers")) then
                                obj.CanCollide = false
                            end
                        end
                    end
                end
            end)
        else
            if BH.Connections.Bypass then
                BH.Connections.Bypass:Disconnect()
                BH.Connections.Bypass = nil
            end
        end
    end
})

Tabs.House:Section({ Title = "House Teleports" })

Tabs.House:Slider({
    Title = "House Lot Number",
    Desc = "Pick house lot number (1 - 35)",
    Step = 1,
    Value = { Min = 1, Max = 35, Default = 1 },
    Callback = function(val)
        BH.SelectedHouseLot = val
    end
})

Tabs.House:Button({
    Title = "Teleport to House Lot",
    Desc = "Warps directly to the selected residential plot",
    Callback = function()
        local lots = Workspace:FindFirstChild("001_Lots")
        local children = lots and lots:GetChildren()
        local lot = children and children[BH.SelectedHouseLot]
        if lot then
            local part = lot.PrimaryPart or lot:FindFirstChildWhichIsA("BasePart", true)
            if part then
                teleportTo(part.CFrame * CFrame.new(0, 5, 0))
                notify("House", "Teleported to Lot " .. BH.SelectedHouseLot .. " (" .. lot.Name .. ")")
                return
            end
        end
        teleportTo(Vector3.new(-33 + (BH.SelectedHouseLot * 15), 4, -30))
        notify("House", "Teleported near Lot " .. BH.SelectedHouseLot)
    end
})

-- =========================================================================
-- TAB 9: VISUALS & ESP
-- =========================================================================
Tabs.Visuals:Section({ Title = "Player ESP" })

local function createChams(player)
    if player == LocalPlayer or not player.Character then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "ZMBH_Chams"
    highlight.FillColor = Color3.fromRGB(0, 255, 170)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0.1
    highlight.Adornee = player.Character
    highlight.Parent = player.Character
    table.insert(BH.ESPObjects, highlight)
end

local function createBillboard(player)
    if player == LocalPlayer or not player.Character then return end
    local head = player.Character:FindFirstChild("Head")
    if not head or head:FindFirstChild("ZMBH_ESP") then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "ZMBH_ESP"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 160, 0, 40)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.TextSize = 13
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = player.Name
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(0, 255, 160)
    distLabel.TextStrokeTransparency = 0.2
    distLabel.TextSize = 11
    distLabel.Font = Enum.Font.Gotham
    distLabel.Text = "Dist: ... | HP: 100%"
    distLabel.Parent = bb

    bb.Parent = head
    table.insert(BH.ESPObjects, bb)

    task.spawn(function()
        while bb and bb.Parent do
            local myHRP = getHRP()
            local tHRP = getHRP(player)
            local hum = getHum(player)
            if myHRP and tHRP then
                local dist = math.floor((myHRP.Position - tHRP.Position).Magnitude)
                local hp = hum and math.floor((hum.Health / math.max(hum.MaxHealth, 1)) * 100) or 100
                distLabel.Text = string.format("%d studs  |  HP %d%%", dist, hp)
            end
            task.wait(0.25)
        end
    end)
end

Tabs.Visuals:Toggle({
    Title = "Player Box ESP (Chams)",
    Desc = "Highlights player characters through walls",
    Value = false,
    Callback = function(state)
        BH.Toggles.Chams = state
        if state then
            for _, p in ipairs(Players:GetPlayers()) do createChams(p) end
            BH.Connections.ChamsAdded = Players.PlayerAdded:Connect(function(p)
                p.CharacterAdded:Connect(function()
                    task.wait(1)
                    if BH.Toggles.Chams then createChams(p) end
                end)
            end)
        else
            if BH.Connections.ChamsAdded then
                BH.Connections.ChamsAdded:Disconnect()
                BH.Connections.ChamsAdded = nil
            end
            for _, obj in ipairs(BH.ESPObjects) do
                if obj and obj:IsA("Highlight") then obj:Destroy() end
            end
        end
    end
})

Tabs.Visuals:Toggle({
    Title = "Name & Distance ESP",
    Desc = "Displays name, distance, and health above players",
    Value = false,
    Callback = function(state)
        BH.Toggles.DistanceESP = state
        if state then
            for _, p in ipairs(Players:GetPlayers()) do createBillboard(p) end
            BH.Connections.ESPAdded = Players.PlayerAdded:Connect(function(p)
                p.CharacterAdded:Connect(function()
                    task.wait(1)
                    if BH.Toggles.DistanceESP then createBillboard(p) end
                end)
            end)
        else
            if BH.Connections.ESPAdded then
                BH.Connections.ESPAdded:Disconnect()
                BH.Connections.ESPAdded = nil
            end
            for _, obj in ipairs(BH.ESPObjects) do
                if obj and obj:IsA("BillboardGui") then obj:Destroy() end
            end
        end
    end
})

Tabs.Visuals:Section({ Title = "Character Effects" })

local flameColors = { "White", "Orange", "Green", "Blue", "Purple", "Dark" }
Tabs.Visuals:Dropdown({
    Title = "Flame Aura Color",
    Values = flameColors,
    Value = BH.SelectedFireColor,
    Callback = function(val)
        BH.SelectedFireColor = val
    end
})

Tabs.Visuals:Toggle({
    Title = "Flame Aura",
    Desc = "Surrounds your character with custom fire effects",
    Value = false,
    Callback = function(state)
        BH.Toggles.FireAura = state
        local hrp = getHRP()
        if not hrp then return end
        if state then
            local fire = Instance.new("Fire")
            fire.Name = "ZMBH_FireAura"
            local pal = FLAME_PALETTES[BH.SelectedFireColor] or FLAME_PALETTES.White
            fire.Color = pal.Color
            fire.SecondaryColor = pal.Secondary
            fire.Size = 6
            fire.Heat = 9
            fire.Parent = hrp
            table.insert(BH.ActiveObjects, fire)
        else
            local fire = hrp:FindFirstChild("ZMBH_FireAura")
            if fire then fire:Destroy() end
        end
    end
})

Tabs.Visuals:Toggle({
    Title = "Halo Effect",
    Desc = "Attaches a glowing halo above your character",
    Value = false,
    Callback = function(state)
        local head = getChar() and getChar():FindFirstChild("Head")
        if not head then return end
        if state then
            local ring = Instance.new("Part")
            ring.Name = "ZMBH_Halo"
            ring.Shape = Enum.PartType.Cylinder
            ring.Size = Vector3.new(0.2, 3, 3)
            ring.Material = Enum.Material.Neon
            ring.Color = Color3.fromRGB(0, 255, 200)
            ring.CanCollide = false
            ring.CFrame = head.CFrame * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0, math.rad(90))
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = head
            weld.Part1 = ring
            weld.Parent = ring
            ring.Parent = head
            table.insert(BH.ActiveObjects, ring)
        else
            local ring = head:FindFirstChild("ZMBH_Halo")
            if ring then ring:Destroy() end
        end
    end
})

-- =========================================================================
-- TAB 10: OUTFITS
-- =========================================================================
Tabs.Outfits:Section({ Title = "Outfit Stealer" })

Tabs.Outfits:Button({
    Title = "Copy Target Outfit",
    Desc = "Copies clothes and accessories from selected player",
    Callback = function()
        if not BH.TargetPlayer then notify("Outfits", "Select a target player first") return end
        local tChar = getChar(BH.TargetPlayer)
        local myChar = getChar()
        if tChar and myChar then
            local humDesc = tChar:FindFirstChildOfClass("Humanoid") and tChar.Humanoid:GetAppliedDescription()
            if humDesc and myChar:FindFirstChildOfClass("Humanoid") then
                myChar.Humanoid:ApplyDescription(humDesc)
                notify("Outfits", "Copied outfit from " .. BH.TargetPlayer.Name)
            end
        end
    end
})

Tabs.Outfits:Section({ Title = "Custom Outfits" })

local PRESET_STYLES = {
    ["Midnight Enforcer"] = { Shirt = 10185794567, Pants = 10185802213 },
    ["Cyber Soldier"] = { Shirt = 8295628172, Pants = 8295632194 },
    ["Gold Luxury"] = { Shirt = 6982405781, Pants = 6982408922 },
}

for name, outfit in pairs(PRESET_STYLES) do
    Tabs.Outfits:Button({
        Title = name,
        Desc = "Applies " .. name .. " outfit",
        Callback = function()
            local char = getChar()
            if not char then return end
            local shirt = char:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", char)
            local pants = char:FindFirstChildOfClass("Pants") or Instance.new("Pants", char)
            shirt.ShirtTemplate = "rbxassetid://" .. outfit.Shirt
            pants.PantsTemplate = "rbxassetid://" .. outfit.Pants
            notify("Outfits", "Equipped " .. name)
        end
    })
end

-- =========================================================================
-- TAB 11: MUSIC
-- =========================================================================
Tabs.Music:Section({ Title = "Boombox" })

local customSoundId = "1843559048"
Tabs.Music:Input({
    Title = "Custom Song ID",
    Placeholder = "Enter Roblox Sound ID...",
    Value = "",
    Callback = function(val)
        customSoundId = val
    end
})

Tabs.Music:Button({
    Title = "Play Music",
    Desc = "Plays music on your boombox or character",
    Callback = function()
        local id = tonumber(customSoundId)
        if not id then notify("Music", "Invalid Song ID") return end
        local char = getChar()
        local hrp = getHRP()
        if not hrp then return end
        local sound = hrp:FindFirstChild("ZMBH_Music") or Instance.new("Sound")
        sound.Name = "ZMBH_Music"
        sound.SoundId = "rbxassetid://" .. id
        sound.Volume = 2
        sound.Looped = true
        sound.Parent = hrp
        sound:Play()
        notify("Music", "Playing Sound ID " .. id)
    end
})

Tabs.Music:Button({
    Title = "Stop Music",
    Desc = "Stops playing character music",
    Callback = function()
        local hrp = getHRP()
        local sound = hrp and hrp:FindFirstChild("ZMBH_Music")
        if sound then
            sound:Stop()
            sound:Destroy()
            notify("Music", "Music stopped")
        end
    end
})

Tabs.Music:Section({ Title = "Track Library" })

for title, id in pairs(AUDIO_TRACKS) do
    Tabs.Music:Button({
        Title = "Play " .. title,
        Desc = "Stream " .. title,
        Callback = function()
            local hrp = getHRP()
            if not hrp then return end
            local sound = hrp:FindFirstChild("ZMBH_Music") or Instance.new("Sound")
            sound.Name = "ZMBH_Music"
            sound.SoundId = "rbxassetid://" .. id
            sound.Volume = 2
            sound.Looped = true
            sound.Parent = hrp
            sound:Play()
            notify("Music", "Now Playing: " .. title)
        end
    })
end

-- =========================================================================
-- cleanup when Zero Mercy unloads
Track({ Disconnect = function()
    for key in pairs(BH.Toggles) do BH.Toggles[key] = false end
    for _, conn in pairs(BH.Connections) do pcall(function() conn:Disconnect() end) end
    for _, obj in ipairs(BH.ESPObjects) do pcall(function() obj:Destroy() end) end
    for _, obj in ipairs(BH.ActiveObjects) do pcall(function() obj:Destroy() end) end
    pcall(function() Camera.CameraType = Enum.CameraType.Custom end)
end })
end)()

pcall(function()
	Config:Load()
end)
SyncOverlay()
Notify("Zero Mercy", "New Update loaded ✓", "check", 4)
print("Zero Mercy (New Update) loaded!")
--enjoy!
