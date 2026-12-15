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
pcall(function()
	Window:OnDestroy(Unload)
end)
Window:Tab({ Title = "Other", Icon = "sparkles" })

Window:Tab({ Title = "Shield", Icon = "shield" })
Window:Tab({ Title = "Troll", Icon = "smile" })
Window:Tab({ Title = "Zm Spammer", Icon = "message-square" })

pcall(function()
	Config:Load()
end)
SyncOverlay()
Notify("Zero Mercy", "New Update loaded ✓", "check", 4)
print("Zero Mercy (New Update) loaded!")
--enjoy!
