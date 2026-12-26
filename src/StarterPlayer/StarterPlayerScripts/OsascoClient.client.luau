-- OsascoClient (Full HD GTA San Andreas HUD + Real Rotating OSM Minimap + A* GPS + Celular RP)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local OsascoData = require(ReplicatedStorage:WaitForChild("OsascoData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MissionEvent = Remotes:WaitForChild("MissionEvent")
local HornEvent = Remotes:WaitForChild("HornEvent")
local RPAction = Remotes:WaitForChild("RPAction")
local NotifyEvent = Remotes:WaitForChild("Notify")

-- State
local state = {
	money = 250,
	job = "Cidadão",
	missions = 0,
	ownedCars = {},
	discovered = {},
}
local missionIdx = 1
local stepIdx = 1
local customGpsTarget = nil -- {x, z, name}
local routePath = {}
local lastRoutePos = Vector3.new(99999, 0, 99999)
local firstPerson = false
local phoneOpen = false
local activeTab = "empregos"

-- Modern Audio API (safe pcall)
local cityAudioPlayer = nil
pcall(function()
	local ap = Instance.new("AudioPlayer")
	ap.Name = "OsascoHornAudio"
	ap.Asset = "rbxassetid://9112888010"
	ap.Volume = 0.25
	local outDev = Instance.new("AudioDeviceOutput")
	outDev.Name = "OsascoAudioOut"
	outDev.Parent = SoundService
	local wire = Instance.new("Wire")
	wire.SourceInstance = ap
	wire.TargetInstance = outDev
	wire.Parent = ap
	ap.Parent = SoundService
	cityAudioPlayer = ap
end)

-- ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "GTAOsascoHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function addStroke(inst, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th or 1.5
	s.Transparency = tr or 0
	s.Parent = inst
	return s
end

-- === TOP-LEFT: MISSION CARD ===
local missionCard = Instance.new("Frame")
missionCard.Size = UDim2.new(0, 290, 0, 88)
missionCard.Position = UDim2.new(0, 18, 0, 18)
missionCard.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
missionCard.BackgroundTransparency = 0.16
missionCard.Parent = gui
addCorner(missionCard, 12)
addStroke(missionCard, Color3.fromRGB(245, 158, 11), 1.6, 0.35)

local mTitle = Instance.new("TextLabel")
mTitle.Size = UDim2.new(1, -24, 0, 24)
mTitle.Position = UDim2.new(0, 12, 0, 8)
mTitle.BackgroundTransparency = 1
mTitle.Text = "MISSÃO • Dogão da Estação"
mTitle.Font = Enum.Font.GothamBlack
mTitle.TextSize = 14
mTitle.TextXAlignment = Enum.TextXAlignment.Left
mTitle.TextColor3 = Color3.fromRGB(251, 191, 36)
mTitle.Parent = missionCard

local mDesc = Instance.new("TextLabel")
mDesc.Size = UDim2.new(1, -24, 0, 32)
mDesc.Position = UDim2.new(0, 12, 0, 31)
mDesc.BackgroundTransparency = 1
mDesc.Text = "Pegue o dogão completo no Largo de Osasco"
mDesc.Font = Enum.Font.GothamMedium
mDesc.TextSize = 12
mDesc.TextWrapped = true
mDesc.TextXAlignment = Enum.TextXAlignment.Left
mDesc.TextYAlignment = Enum.TextYAlignment.Top
mDesc.TextColor3 = Color3.fromRGB(226, 232, 240)
mDesc.Parent = missionCard

local mMeta = Instance.new("TextLabel")
mMeta.Size = UDim2.new(1, -24, 0, 18)
mMeta.Position = UDim2.new(0, 12, 0, 64)
mMeta.BackgroundTransparency = 1
mMeta.Text = "0m • Recompensa: R$ 180"
mMeta.Font = Enum.Font.GothamBold
mMeta.TextSize = 11
mMeta.TextXAlignment = Enum.TextXAlignment.Left
mMeta.TextColor3 = Color3.fromRGB(52, 211, 153)
mMeta.Parent = missionCard

-- === TOP-RIGHT: GTA SA STATS (CLOCK, R$, JOB, PHONE BUTTON) ===
local topRight = Instance.new("Frame")
topRight.Size = UDim2.new(0, 220, 0, 120)
topRight.Position = UDim2.new(1, -238, 0, 18)
topRight.BackgroundTransparency = 1
topRight.Parent = gui

local clockLbl = Instance.new("TextLabel")
clockLbl.Size = UDim2.new(1, 0, 0, 26)
clockLbl.BackgroundTransparency = 1
clockLbl.Text = "16:51"
clockLbl.Font = Enum.Font.GothamBlack
clockLbl.TextSize = 24
clockLbl.TextXAlignment = Enum.TextXAlignment.Right
clockLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
clockLbl.TextStrokeTransparency = 0.35
clockLbl.Parent = topRight

local moneyLbl = Instance.new("TextLabel")
moneyLbl.Size = UDim2.new(1, 0, 0, 30)
moneyLbl.Position = UDim2.new(0, 0, 0, 26)
moneyLbl.BackgroundTransparency = 1
moneyLbl.Text = "R$ 250"
moneyLbl.Font = Enum.Font.GothamBlack
moneyLbl.TextSize = 26
moneyLbl.TextXAlignment = Enum.TextXAlignment.Right
moneyLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
moneyLbl.TextStrokeTransparency = 0.35
moneyLbl.Parent = topRight

local jobPill = Instance.new("TextLabel")
jobPill.Size = UDim2.new(0, 138, 0, 22)
jobPill.Position = UDim2.new(1, -138, 0, 60)
jobPill.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
jobPill.BackgroundTransparency = 0.2
jobPill.Text = "Cidadão • 0/7"
jobPill.Font = Enum.Font.GothamBold
jobPill.TextSize = 11
jobPill.TextColor3 = Color3.fromRGB(226, 232, 240)
jobPill.Parent = topRight
addCorner(jobPill, 11)
addStroke(jobPill, Color3.fromRGB(148, 163, 184), 1, 0.5)

local phoneBtn = Instance.new("TextButton")
phoneBtn.Size = UDim2.new(0, 138, 0, 28)
phoneBtn.Position = UDim2.new(1, -138, 0, 88)
phoneBtn.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
phoneBtn.Text = "[M] CELULAR RP"
phoneBtn.Font = Enum.Font.GothamBlack
phoneBtn.TextSize = 12
phoneBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
phoneBtn.Parent = topRight
addCorner(phoneBtn, 8)

-- === BOTTOM-LEFT: REAL ROTATING GTA SA CIRCULAR MINIMAP ===
local MAP_SIZE = 164
local MAP_RADIUS = MAP_SIZE / 2
local MAP_SCALE = 0.145 -- pixels per stud (~560 studs visible radius)

local mapHolder = Instance.new("Frame")
mapHolder.Size = UDim2.new(0, MAP_SIZE + 10, 0, MAP_SIZE + 10)
mapHolder.Position = UDim2.new(0, 18, 1, -(MAP_SIZE + 56))
mapHolder.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
mapHolder.Parent = gui
local mhCorner = Instance.new("UICorner"); mhCorner.CornerRadius = UDim.new(1, 0); mhCorner.Parent = mapHolder
addStroke(mapHolder, Color3.fromRGB(226, 232, 240), 2.4, 0.15)

local radar = Instance.new("CanvasGroup")
radar.Name = "RadarClip"
radar.Size = UDim2.new(0, MAP_SIZE, 0, MAP_SIZE)
radar.Position = UDim2.new(0, 5, 0, 5)
radar.BackgroundColor3 = Color3.fromRGB(26, 36, 48)
radar.ClipsDescendants = true
radar.Parent = mapHolder
local rdCorner = Instance.new("UICorner"); rdCorner.CornerRadius = UDim.new(1, 0); rdCorner.Parent = radar

-- Health & Stamina arc bar under minimap
local hpBg = Instance.new("Frame")
hpBg.Size = UDim2.new(0, MAP_SIZE + 10, 0, 6)
hpBg.Position = UDim2.new(0, 18, 1, -40)
hpBg.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
hpBg.Parent = gui
addCorner(hpBg, 3)
local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
hpFill.Parent = hpBg
addCorner(hpFill, 3)

-- Street name pill
local streetPill = Instance.new("TextLabel")
streetPill.Size = UDim2.new(0, 210, 0, 24)
streetPill.Position = UDim2.new(0, 18, 1, -30)
streetPill.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
streetPill.BackgroundTransparency = 0.18
streetPill.Text = "Largo de Osasco • Centro"
streetPill.Font = Enum.Font.GothamBold
streetPill.TextSize = 12
streetPill.TextColor3 = Color3.fromRGB(248, 250, 252)
streetPill.Parent = gui
addCorner(streetPill, 6)
addStroke(streetPill, Color3.fromRGB(71, 85, 105), 1, 0.3)

-- Minimap pools: parks, rails, roads, gold GPS route, landmark blips
local parkPool = {}
for i = 1, 16 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(46, 118, 62)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 1
	f.Parent = radar
	parkPool[i] = f
end

local railPool = {}
for i = 1, 18 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(185, 70, 70)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 2
	f.Parent = radar
	railPool[i] = f
end

local roadPool = {}
for i = 1, 100 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(185, 195, 210)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 3
	f.Parent = radar
	roadPool[i] = f
end

local routePool = {}
for i = 1, 24 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 4
	f.Parent = radar
	routePool[i] = f
end

local lmBlips = {}
for i, lm in ipairs(OsascoData.Landmarks) do
	local b = Instance.new("Frame")
	b.Size = UDim2.new(0, 8, 0, 8)
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.BackgroundColor3 = Color3.fromRGB(lm.r, lm.g, lm.b)
	b.ZIndex = 5
	b.Parent = radar
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = b
	addStroke(b, Color3.new(1,1,1), 1, 0.1)
	lmBlips[i] = {frame = b, lm = lm}
end

local targetBlip = Instance.new("Frame")
targetBlip.Size = UDim2.new(0, 12, 0, 12)
targetBlip.AnchorPoint = Vector2.new(0.5, 0.5)
targetBlip.BackgroundColor3 = Color3.fromRGB(251, 191, 36)
targetBlip.ZIndex = 6
targetBlip.Parent = radar
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(1, 0); tbc.Parent = targetBlip
addStroke(targetBlip, Color3.fromRGB(15, 23, 42), 2, 0)

-- Center player arrow (always pointing UP on rotating minimap!)
local playerArrow = Instance.new("TextLabel")
playerArrow.Size = UDim2.new(0, 16, 0, 16)
playerArrow.Position = UDim2.new(0.5, -8, 0.5, -8)
playerArrow.BackgroundTransparency = 1
playerArrow.Text = "▲"
playerArrow.Font = Enum.Font.GothamBlack
playerArrow.TextSize = 14
playerArrow.TextColor3 = Color3.new(1, 1, 1)
playerArrow.TextStrokeTransparency = 0.2
playerArrow.ZIndex = 7
playerArrow.Parent = radar

-- Rotating North badge
local northBadge = Instance.new("TextLabel")
northBadge.Size = UDim2.new(0, 18, 0, 18)
northBadge.AnchorPoint = Vector2.new(0.5, 0.5)
northBadge.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
northBadge.Text = "N"
northBadge.Font = Enum.Font.GothamBlack
northBadge.TextSize = 11
northBadge.TextColor3 = Color3.fromRGB(251, 191, 36)
northBadge.ZIndex = 8
northBadge.Parent = mapHolder
local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(1, 0); nc.Parent = northBadge
addStroke(northBadge, Color3.fromRGB(251, 191, 36), 1.2, 0)

-- === BOTTOM-RIGHT: SPEEDOMETER & COMPACT HINTS ===
local speedCard = Instance.new("Frame")
speedCard.Size = UDim2.new(0, 176, 0, 72)
speedCard.Position = UDim2.new(1, -194, 1, -110)
speedCard.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
speedCard.BackgroundTransparency = 0.16
speedCard.Visible = false
speedCard.Parent = gui
addCorner(speedCard, 12)
addStroke(speedCard, Color3.fromRGB(56, 189, 248), 1.6, 0.35)

local spdVal = Instance.new("TextLabel")
spdVal.Size = UDim2.new(0, 86, 0, 40)
spdVal.Position = UDim2.new(0, 12, 0, 8)
spdVal.BackgroundTransparency = 1
spdVal.Text = "0"
spdVal.Font = Enum.Font.GothamBlack
spdVal.TextSize = 36
spdVal.TextXAlignment = Enum.TextXAlignment.Left
spdVal.TextColor3 = Color3.fromRGB(248, 250, 252)
spdVal.Parent = speedCard

local spdUnit = Instance.new("TextLabel")
spdUnit.Size = UDim2.new(0, 68, 0, 18)
spdUnit.Position = UDim2.new(0, 96, 0, 24)
spdUnit.BackgroundTransparency = 1
spdUnit.Text = "KM/H"
spdUnit.Font = Enum.Font.GothamBold
spdUnit.TextSize = 12
spdUnit.TextXAlignment = Enum.TextXAlignment.Left
spdUnit.TextColor3 = Color3.fromRGB(56, 189, 248)
spdUnit.Parent = speedCard

local vehNameLbl = Instance.new("TextLabel")
vehNameLbl.Size = UDim2.new(1, -24, 0, 18)
vehNameLbl.Position = UDim2.new(0, 12, 0, 48)
vehNameLbl.BackgroundTransparency = 1
vehNameLbl.Text = "VW Gol Mi 1997"
vehNameLbl.Font = Enum.Font.GothamBold
vehNameLbl.TextSize = 11
vehNameLbl.TextXAlignment = Enum.TextXAlignment.Left
vehNameLbl.TextColor3 = Color3.fromRGB(203, 213, 225)
vehNameLbl.Parent = speedCard

local hintLbl = Instance.new("TextLabel")
hintLbl.Size = UDim2.new(0, 320, 0, 22)
hintLbl.Position = UDim2.new(1, -338, 1, -30)
hintLbl.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
hintLbl.BackgroundTransparency = 0.28
hintLbl.Text = "[E] Carro  •  [V] Câm  •  [H] Buzina  •  [G] Sirene  •  [M] Celular"
hintLbl.Font = Enum.Font.GothamMedium
hintLbl.TextSize = 11
hintLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
hintLbl.Parent = gui
addCorner(hintLbl, 6)

-- === TOAST NOTIFICATION ===
local toast = Instance.new("Frame")
toast.Size = UDim2.new(0, 320, 0, 58)
toast.Position = UDim2.new(0.5, -160, 0, -80)
toast.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
toast.BackgroundTransparency = 0.08
toast.Parent = gui
addCorner(toast, 12)
local toastStroke = addStroke(toast, Color3.fromRGB(52, 211, 153), 2, 0.2)

local toastTitle = Instance.new("TextLabel")
toastTitle.Size = UDim2.new(1, -24, 0, 22)
toastTitle.Position = UDim2.new(0, 12, 0, 8)
toastTitle.BackgroundTransparency = 1
toastTitle.Font = Enum.Font.GothamBlack
toastTitle.TextSize = 14
toastTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
toastTitle.TextXAlignment = Enum.TextXAlignment.Left
toastTitle.Parent = toast

local toastBody = Instance.new("TextLabel")
toastBody.Size = UDim2.new(1, -24, 0, 20)
toastBody.Position = UDim2.new(0, 12, 0, 30)
toastBody.BackgroundTransparency = 1
toastBody.Font = Enum.Font.GothamMedium
toastBody.TextSize = 12
toastBody.TextColor3 = Color3.fromRGB(203, 213, 225)
toastBody.TextXAlignment = Enum.TextXAlignment.Left
toastBody.Parent = toast

local toastToken = 0
local function showToast(title, body, kind)
	toastToken += 1
	local myTok = toastToken
	toastTitle.Text = title
	toastBody.Text = body
	local col = Color3.fromRGB(52, 211, 153)
	if kind == "warn" then col = Color3.fromRGB(245, 158, 11)
	elseif kind == "info" then col = Color3.fromRGB(56, 189, 248) end
	toastStroke.Color = col
	TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -160, 0, 20)}):Play()
	task.delay(3.6, function()
		if toastToken == myTok then
			TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -160, 0, -80)}):Play()
		end
	end)
end

-- === 3D PULSING MISSION / GPS BEACON ===
local beacon = Instance.new("Part")
beacon.Name = "MissionBeacon"
beacon.Shape = Enum.PartType.Cylinder
beacon.Size = Vector3.new(90, 9, 9)
beacon.Anchored = true
beacon.CanCollide = false
beacon.Material = Enum.Material.Neon
beacon.Color = Color3.fromRGB(251, 191, 36)
beacon.Transparency = 0.65
beacon.Parent = workspace

local beaconBB = Instance.new("BillboardGui")
beaconBB.Size = UDim2.new(0, 140, 0, 44)
beaconBB.StudsOffset = Vector3.new(0, 16, 0)
beaconBB.AlwaysOnTop = true
beaconBB.Parent = beacon
local beaconLbl = Instance.new("TextLabel")
beaconLbl.Size = UDim2.fromScale(1, 1)
beaconLbl.BackgroundTransparency = 1
beaconLbl.Text = "DOGÃO • 0m"
beaconLbl.Font = Enum.Font.GothamBlack
beaconLbl.TextSize = 15
beaconLbl.TextColor3 = Color3.fromRGB(251, 191, 36)
beaconLbl.TextStrokeTransparency = 0.25
beaconLbl.Parent = beaconBB

-- === CELULAR RP / GARAGEM MODAL ===
local phone = Instance.new("Frame")
phone.Size = UDim2.new(0, 320, 0, 468)
phone.Position = UDim2.new(1, -340, 0.5, -234)
phone.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
phone.Visible = false
phone.ZIndex = 20
phone.Parent = gui
addCorner(phone, 24)
addStroke(phone, Color3.fromRGB(100, 116, 139), 3, 0.2)

local phTitle = Instance.new("TextLabel")
phTitle.Size = UDim2.new(1, -60, 0, 32)
phTitle.Position = UDim2.new(0, 18, 0, 12)
phTitle.BackgroundTransparency = 1
phTitle.Text = "CELULAR RP • OSASCO"
phTitle.Font = Enum.Font.GothamBlack
phTitle.TextSize = 15
phTitle.TextXAlignment = Enum.TextXAlignment.Left
phTitle.TextColor3 = Color3.fromRGB(251, 191, 36)
phTitle.ZIndex = 21
phTitle.Parent = phone

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -44, 0, 12)
closeBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.ZIndex = 21
closeBtn.Parent = phone
addCorner(closeBtn, 15)

local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -24, 0, 32)
tabsBar.Position = UDim2.new(0, 12, 0, 50)
tabsBar.BackgroundTransparency = 1
tabsBar.ZIndex = 21
tabsBar.Parent = phone

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -24, 1, -104)
scroll.Position = UDim2.new(0, 12, 0, 90)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ZIndex = 21
scroll.Parent = phone

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

local function clearScroll()
	for _, c in ipairs(scroll:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
end

local function isOwned(carId)
	for _, cat in ipairs(OsascoData.VehiclesCatalog) do
		if cat.id == carId and cat.price == 0 then return true end
	end
	for _, id in ipairs(state.ownedCars) do
		if id == carId then return true end
	end
	return false
end

local function addRow(order, title, sub, btnText, btnColor, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 62)
	row.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	row.LayoutOrder = order
	row.ZIndex = 22
	row.Parent = scroll
	addCorner(row, 10)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -112, 0, 22)
	t.Position = UDim2.new(0, 10, 0, 8)
	t.BackgroundTransparency = 1
	t.Text = title
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.fromRGB(248, 250, 252)
	t.ZIndex = 23
	t.Parent = row

	local s = Instance.new("TextLabel")
	s.Size = UDim2.new(1, -112, 0, 26)
	s.Position = UDim2.new(0, 10, 0, 28)
	s.BackgroundTransparency = 1
	s.Text = sub
	s.Font = Enum.Font.GothamMedium
	s.TextSize = 10
	s.TextWrapped = true
	s.TextXAlignment = Enum.TextXAlignment.Left
	s.TextColor3 = Color3.fromRGB(148, 163, 184)
	s.ZIndex = 23
	s.Parent = row

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 92, 0, 34)
	b.Position = UDim2.new(1, -100, 0.5, -17)
	b.BackgroundColor3 = btnColor
	b.Text = btnText
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 11
	b.TextColor3 = Color3.fromRGB(15, 23, 42)
	b.ZIndex = 23
	b.Parent = row
	addCorner(b, 8)
	b.MouseButton1Click:Connect(callback)
end

local tabDefs = {
	{id="empregos", label="Jobs"},
	{id="garagem", label="Garagem"},
	{id="gps", label="GPS"},
	{id="missoes", label="Missões"},
}
local tabBtns = {}

local function renderPhone()
	clearScroll()
	for id, b in pairs(tabBtns) do
		b.BackgroundColor3 = (id == activeTab) and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(30, 41, 59)
		b.TextColor3 = (id == activeTab) and Color3.fromRGB(15, 23, 42) or Color3.fromRGB(226, 232, 240)
	end
	if activeTab == "empregos" then
		for i, j in ipairs(OsascoData.Jobs) do
			local active = (state.job == j.id)
			addRow(i, j.id .. " • R$ " .. j.pay .. "/min", j.desc, active and "ATUAL" or "ASSUMIR", active and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36), function()
				RPAction:FireServer("setJob", j.id)
			end)
		end
	elseif activeTab == "garagem" then
		for i, c in ipairs(OsascoData.VehiclesCatalog) do
			local owned = isOwned(c.id)
			addRow(i, c.name, string.format("Vel máx ~%d km/h • %s", math.floor(c.maxSpeed*1.85), c.role), owned and "CHAMAR" or ("R$ " .. c.price), owned and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(52, 211, 153), function()
				if owned then
					RPAction:FireServer("spawnCar", c.id)
				else
					RPAction:FireServer("buyCar", c.id)
				end
				phoneOpen = false
				phone.Visible = false
			end)
		end
	elseif activeTab == "gps" then
		if customGpsTarget then
			addRow(0, "Limpar Rota GPS", "Voltar a seguir a missão ativa", "LIMPAR", Color3.fromRGB(248, 113, 113), function()
				customGpsTarget = nil
				lastRoutePos = Vector3.new(99999, 0, 99999)
				renderPhone()
			end)
		end
		for i, lm in ipairs(OsascoData.Landmarks) do
			addRow(i, lm.name, state.discovered[lm.id] and "Descoberto (+R$ 50)" or "Ainda não visitado", "TRAÇAR", Color3.fromRGB(251, 191, 36), function()
				customGpsTarget = {x = lm.x, z = lm.z, name = lm.short}
				lastRoutePos = Vector3.new(99999, 0, 99999)
				showToast("GPS Traçado", "Rota dourada para " .. lm.name, "info")
				phoneOpen = false
				phone.Visible = false
			end)
		end
	elseif activeTab == "missoes" then
		for i, m in ipairs(OsascoData.Missions) do
			local active = (missionIdx == i and not customGpsTarget)
			addRow(i, m.title, "Recompensa: R$ " .. m.reward, active and "ATIVA" or "INICIAR", active and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(251, 191, 36), function()
				missionIdx = i
				stepIdx = 1
				customGpsTarget = nil
				lastRoutePos = Vector3.new(99999, 0, 99999)
				showToast("Missão Iniciada", m.title, "info")
				phoneOpen = false
				phone.Visible = false
			end)
		end
		addRow(90, "Clima: Manhã Clara", "Mudar iluminação do mapa", "MANHÃ", Color3.fromRGB(56, 189, 248), function() RPAction:FireServer("setClock", 9.5) end)
		addRow(91, "Clima: Pôr do Sol SA", "Golden hour clássica GTA SA", "TARDE", Color3.fromRGB(245, 158, 11), function() RPAction:FireServer("setClock", 16.85) end)
		addRow(92, "Clima: Noite em Osasco", "Acende vitrines e faróis!", "NOITE", Color3.fromRGB(167, 139, 250), function() RPAction:FireServer("setClock", 21.2) end)
	end
end

for i, td in ipairs(tabDefs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.24, -2, 1, 0)
	b.Position = UDim2.new((i - 1) * 0.25 + 0.005, 0, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	b.Text = td.label
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 11
	b.TextColor3 = Color3.fromRGB(226, 232, 240)
	b.ZIndex = 22
	b.Parent = tabsBar
	addCorner(b, 8)
	b.MouseButton1Click:Connect(function()
		activeTab = td.id
		renderPhone()
	end)
	tabBtns[td.id] = b
end

local function togglePhone(tabOverride)
	if tabOverride then activeTab = tabOverride end
	phoneOpen = not phoneOpen or (tabOverride ~= nil)
	phone.Visible = phoneOpen
	if phoneOpen then renderPhone() end
end

phoneBtn.MouseButton1Click:Connect(function() togglePhone() end)
closeBtn.MouseButton1Click:Connect(function() phoneOpen = false; phone.Visible = false end)

-- Server events
NotifyEvent.OnClientEvent:Connect(showToast)
RPAction.OnClientEvent:Connect(function(action, payload)
	if action == "stateSync" and type(payload) == "table" then
		state.money = payload.money or state.money
		state.job = payload.job or state.job
		state.missions = payload.missions or state.missions
		state.ownedCars = payload.ownedCars or state.ownedCars
		state.discovered = payload.discovered or state.discovered
		moneyLbl.Text = "R$ " .. tostring(state.money)
		local dc = 0
		for _, v in pairs(state.discovered) do if v then dc += 1 end end
		jobPill.Text = string.format("%s • %d/7", state.job, dc)
		if phoneOpen then renderPhone() end
	end
end)
RPAction:FireServer("requestSync")

-- Input handling (V=1st/3rd cam, H=Horn, G=Siren/Garage, M=Celular RP)
UserInputService.InputBegan:Connect(function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.M then
		togglePhone()
	elseif inp.KeyCode == Enum.KeyCode.V then
		firstPerson = not firstPerson
		player.CameraMode = firstPerson and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
		showToast("Câmera", firstPerson and "1ª Pessoa (ativada)" or "3ª Pessoa (ativada)", "info")
	elseif inp.KeyCode == Enum.KeyCode.H then
		HornEvent:FireServer()
		if cityAudioPlayer then pcall(function() cityAudioPlayer:Play() end) end
	elseif inp.KeyCode == Enum.KeyCode.G then
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum and hum.SeatPart then
			RPAction:FireServer("toggleSiren")
		else
			togglePhone("garagem")
		end
	end
end)

-- Helper: get active objective position
local function getObjective()
	if customGpsTarget then
		return customGpsTarget.x, customGpsTarget.z, customGpsTarget.name, "Rota GPS personalizada", 42, true
	end
	local m = OsascoData.Missions[missionIdx] or OsascoData.Missions[1]
	local st = m.steps[stepIdx] or m.steps[1]
	local lm = OsascoData.GetLandmark(st.landmark)
	return lm.x + (st.ox or 0), lm.z + (st.oz or 0), st.short, st.text, st.radius or 48, false
end

-- Helper: draw a rotated line segment inside the circular minimap
local function placeSegment(frame, ax, az, bx, bz, px, pz, cosY, sinY, thickness, color)
	local dx1, dz1 = ax - px, az - pz
	local dx2, dz2 = bx - px, bz - pz
	local rx1 = (dx1 * cosY - dz1 * sinY) * MAP_SCALE
	local rz1 = (dx1 * sinY + dz1 * cosY) * MAP_SCALE
	local rx2 = (dx2 * cosY - dz2 * sinY) * MAP_SCALE
	local rz2 = (dx2 * sinY + dz2 * cosY) * MAP_SCALE
	if math.max(math.abs(rx1), math.abs(rx2)) > MAP_RADIUS + 40 and math.max(math.abs(rz1), math.abs(rz2)) > MAP_RADIUS + 40 then
		return false
	end
	local mx, mz = (rx1 + rx2) * 0.5, (rz1 + rz2) * 0.5
	if mx*mx + mz*mz > (MAP_RADIUS + 48)^2 then return false end
	local len = math.sqrt((rx2 - rx1)^2 + (rz2 - rz1)^2)
	if len < 1 then return false end
	local ang = math.deg(math.atan2(rz2 - rz1, rx2 - rx1))
	frame.Size = UDim2.new(0, len + 1, 0, thickness)
	frame.Position = UDim2.new(0, MAP_RADIUS + mx, 0, MAP_RADIUS + mz)
	frame.Rotation = ang
	frame.BackgroundColor3 = color
	frame.Visible = true
	return true
end

-- Main Client Loop (Minimap, Street Pill, GPS A*, Mission Trigger, Speedometer, FOV)
local uiAccum = 0
RunService.RenderStepped:Connect(function(dt)
	local ch = player.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	local px, pz = hrp.Position.X, hrp.Position.Z
	local look = camera.CFrame.LookVector
	local camYaw = math.atan2(-look.X, -look.Z)
	-- Align map so camera LookVector points UP (-Y in UI)
	local cosY, sinY = math.cos(camYaw), math.sin(camYaw)

	-- Rotate North badge on outer ring
	local nAng = -camYaw - math.pi / 2
	northBadge.Position = UDim2.new(0.5, math.cos(nAng) * (MAP_RADIUS + 4), 0.5, math.sin(nAng) * (MAP_RADIUS + 4))

	-- Draw Parks (pool of 16)
	local pi = 0
	for _, pk in ipairs(OsascoData.MinimapParks) do
		if pi >= #parkPool then break end
		local dx, dz = pk[1] - px, pk[2] - pz
		if dx*dx + dz*dz < 850*850 then
			pi += 1
			local rx = (dx * cosY - dz * sinY) * MAP_SCALE
			local rz = (dx * sinY + dz * cosY) * MAP_SCALE
			local f = parkPool[pi]
			f.Size = UDim2.new(0, math.max(4, pk[3] * MAP_SCALE), 0, math.max(4, pk[4] * MAP_SCALE))
			f.Position = UDim2.new(0, MAP_RADIUS + rx, 0, MAP_RADIUS + rz)
			f.Rotation = math.deg(camYaw)
			f.Visible = true
		end
	end
	for i = pi + 1, #parkPool do parkPool[i].Visible = false end

	-- Draw CPTM Rails
	local rl = 0
	for _, r in ipairs(OsascoData.MinimapRails) do
		if rl >= #railPool then break end
		if placeSegment(railPool[rl + 1], r[1], r[2], r[3], r[4], px, pz, cosY, sinY, 2.5, Color3.fromRGB(190, 68, 68)) then
			rl += 1
		end
	end
	for i = rl + 1, #railPool do railPool[i].Visible = false end

	-- Draw Real OSM Roads
	local rd = 0
	for _, r in ipairs(OsascoData.MinimapRoads) do
		if rd >= #roadPool then break end
		local mx, mz = (r[1] + r[3]) * 0.5 - px, (r[2] + r[4]) * 0.5 - pz
		if mx*mx + mz*mz < 720*720 then
			local col = (r[5] == 2) and Color3.fromRGB(234, 179, 8) or ((r[5] == 1) and Color3.fromRGB(241, 245, 249) or Color3.fromRGB(148, 163, 184))
			local th = (r[5] == 1) and 4.5 or 3.0
			if placeSegment(roadPool[rd + 1], r[1], r[2], r[3], r[4], px, pz, cosY, sinY, th, col) then
				rd += 1
			end
		end
	end
	for i = rd + 1, #roadPool do roadPool[i].Visible = false end

	-- Recompute A* GPS Route when moved > 55 studs
	local tx, tz, tShort, tText, tRad, isCustomGps = getObjective()
	if (Vector3.new(px, 0, pz) - lastRoutePos).Magnitude > 55 then
		lastRoutePos = Vector3.new(px, 0, pz)
		routePath = OsascoData.ComputeRoute(px, pz, tx, tz)
	end
	local gp = 0
	for i = 1, #routePath - 1 do
		if gp >= #routePool then break end
		local a, b = routePath[i], routePath[i + 1]
		if placeSegment(routePool[gp + 1], a[1], a[2], b[1], b[2], px, pz, cosY, sinY, 4.2, Color3.fromRGB(250, 204, 21)) then
			gp += 1
		end
	end
	for i = gp + 1, #routePool do routePool[i].Visible = false end

	-- Landmark Blips (clamped neatly inside ring edge)
	for _, entry in ipairs(lmBlips) do
		local dx, dz = entry.lm.x - px, entry.lm.z - pz
		local rx = (dx * cosY - dz * sinY) * MAP_SCALE
		local rz = (dx * sinY + dz * cosY) * MAP_SCALE
		local d = math.sqrt(rx*rx + rz*rz)
		local lim = MAP_RADIUS - 11
		if d > lim then rx = (rx / d) * lim; rz = (rz / d) * lim end
		entry.frame.Position = UDim2.new(0, MAP_RADIUS + rx, 0, MAP_RADIUS + rz)
	end

	-- Active Target Blip
	local tdx, tdz = tx - px, tz - pz
	local trx = (tdx * cosY - tdz * sinY) * MAP_SCALE
	local trz = (tdx * sinY + tdz * cosY) * MAP_SCALE
	local td = math.sqrt(trx*trx + trz*trz)
	local tlim = MAP_RADIUS - 12
	if td > tlim then trx = (trx / td) * tlim; trz = (trz / td) * tlim end
	targetBlip.Position = UDim2.new(0, MAP_RADIUS + trx, 0, MAP_RADIUS + trz)
	local pulse = 1 + math.sin(tick() * 6) * 0.22
	targetBlip.Size = UDim2.new(0, 12 * pulse, 0, 12 * pulse)

	-- 3D Beacon & Distance
	local distM = math.floor(math.sqrt(tdx*tdx + tdz*tdz) / OsascoData.SCALE)
	beacon.CFrame = CFrame.new(tx, 45, tz) * CFrame.Angles(0, 0, math.pi / 2)
	beacon.Transparency = 0.68 + math.sin(tick() * 4) * 0.14
	beacon.Color = isCustomGps and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(251, 191, 36)
	beaconLbl.Text = string.format("%s • %dm", tShort, distM)

	-- Periodic UI updates (~5Hz)
	uiAccum += dt
	if uiAccum >= 0.2 then
		uiAccum = 0
		-- Health bar
		hpFill.Size = UDim2.new(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 0, 1, 0)
		-- Clock
		local ct = Lighting.ClockTime
		local hh = math.floor(ct)
		local mm = math.floor((ct - hh) * 60)
		clockLbl.Text = string.format("%02d:%02d", hh, mm)

		-- Street & Bairro pill (prefer landmark name when close!)
		local stName, nb = OsascoData.GetNearestStreet(px, pz)
		if stName == "Rua Local" then
			for _, lm in ipairs(OsascoData.Landmarks) do
				local d2 = (px - lm.x)^2 + (pz - lm.z)^2
				if d2 < 240*240 then stName = lm.name break end
			end
		end
		streetPill.Text = stName .. " • " .. nb

		-- Mission Card
		local m = OsascoData.Missions[missionIdx] or OsascoData.Missions[1]
		if isCustomGps then
			mTitle.Text = "GPS • " .. tShort
			mDesc.Text = "Siga a rota dourada no minimapa"
			mMeta.Text = string.format("%dm restantes", distM)
		else
			mTitle.Text = string.format("MISSÃO (%d/%d) • %s", missionIdx, #OsascoData.Missions, m.title)
			mDesc.Text = tText
			mMeta.Text = string.format("%dm • Recompensa: R$ %d", distM, m.reward)
		end

		-- Speedometer & FOV Boost
		local seat = hum.SeatPart
		if seat and seat:IsA("VehicleSeat") then
			local car = seat.Parent
			local chassis = car and car:FindFirstChild("Chassis")
			local kmh = chassis and (chassis:GetAttribute("SpeedKmh") or 0) or 0
			speedCard.Visible = true
			spdVal.Text = tostring(kmh)
			vehNameLbl.Text = car and (car:GetAttribute("DisplayName") or car.Name) or "Veículo"
			local targetFov = 70 + math.clamp(kmh / 180, 0, 1) * 14
			camera.FieldOfView += (targetFov - camera.FieldOfView) * 0.25
		else
			speedCard.Visible = false
			camera.FieldOfView += (70 - camera.FieldOfView) * 0.25
		end

		-- Check Landmark Discovery (within 110 studs)
		for _, lm in ipairs(OsascoData.Landmarks) do
			if not state.discovered[lm.id] then
				local d2 = (px - lm.x)^2 + (pz - lm.z)^2
				if d2 < 110*110 then
					state.discovered[lm.id] = true
					MissionEvent:FireServer("discover", lm.id)
				end
			end
		end

		-- Check Objective Arrival
		local distStuds = math.sqrt(tdx*tdx + tdz*tdz)
		if distStuds <= tRad then
			if isCustomGps then
				showToast("Destino Alcançado!", "Você chegou em " .. customGpsTarget.name, "success")
				customGpsTarget = nil
				lastRoutePos = Vector3.new(99999, 0, 99999)
			else
				if stepIdx < #m.steps then
					stepIdx += 1
					lastRoutePos = Vector3.new(99999, 0, 99999)
					showToast("Checkpoint!", m.steps[stepIdx].text, "info")
				else
					MissionEvent:FireServer("complete", missionIdx)
					missionIdx = (missionIdx % #OsascoData.Missions) + 1
					stepIdx = 1
					lastRoutePos = Vector3.new(99999, 0, 99999)
				end
			end
		end
	end
end)
