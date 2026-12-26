-- OsascoClient v2 (AAA GTA RP HUD + Pixel-Exact 2048px Osasco Minimap + [TAB] Interactive Map + Celular RP)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

task.spawn(function()
	for _ = 1, 15 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		end)
		if ok then break end
		task.wait(0.35)
	end
end)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local OsascoData = require(ReplicatedStorage:WaitForChild("OsascoData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MissionEvent = Remotes:WaitForChild("MissionEvent")
local HornEvent = Remotes:WaitForChild("HornEvent")
local RPAction = Remotes:WaitForChild("RPAction")
local NotifyEvent = Remotes:WaitForChild("Notify")

local MAP_MIN_X = OsascoData.MAP_MIN_X or -3800
local MAP_MIN_Z = OsascoData.MAP_MIN_Z or -2200
local MAP_SPAN = OsascoData.MAP_SPAN or 9000
local MINIMAP_ASSET = OsascoData.MINIMAP_ASSET or "rbxassetid://123703650076138"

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
local fullMapOpen = false
local activeTab = "empregos"

-- Full 6-Channel Audible Sound System (reliable standard Sound instances)
local lastManualLook = 0
local driveCamActive = false
local driveCamYaw = 0
local driveCamPitch = 0.22
local driveCamDist = 24
local driveCamFocus = nil
local targetFovNow = 70

UserInputService.InputChanged:Connect(function(inp, gpe)
	if inp.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		lastManualLook = tick()
		if driveCamActive then
			driveCamYaw -= inp.Delta.X * 0.0055
			driveCamPitch = math.clamp(driveCamPitch + inp.Delta.Y * 0.0045, 0.06, 0.72)
		end
	elseif inp.UserInputType == Enum.UserInputType.Touch then
		lastManualLook = tick()
		if driveCamActive and not gpe then
			driveCamYaw -= inp.Delta.X * 0.0055
			driveCamPitch = math.clamp(driveCamPitch + inp.Delta.Y * 0.0045, 0.06, 0.72)
		end
	elseif inp.UserInputType == Enum.UserInputType.MouseWheel then
		if driveCamActive and not gpe then
			driveCamDist = math.clamp(driveCamDist - inp.Position.Z * 2.5, 16, 48)
		end
	end
end)

local sfxGroup = SoundService:FindFirstChild("OsascoSFX")
if not sfxGroup then
	sfxGroup = Instance.new("SoundGroup")
	sfxGroup.Name = "OsascoSFX"
	sfxGroup.Volume = 1.0
	sfxGroup.Parent = SoundService
end

local function makeSound(name, assetId, volume, looped)
	local old = sfxGroup:FindFirstChild(name)
	if old then old:Destroy() end
	local snd = Instance.new("Sound")
	snd.Name = name
	snd.SoundId = assetId
	snd.Volume = volume
	snd.Looped = looped == true
	snd.SoundGroup = sfxGroup
	snd.Parent = sfxGroup
	return snd
end

local cityAmbienceSound = makeSound("OsascoCityAmbience", "rbxassetid://9112822695", 0.22, true)
local engineSound = makeSound("OsascoEngine", "rbxassetid://80317022777602", 0.0, true)
local driftSound = makeSound("OsascoDrift", "rbxassetid://9119186275", 0.0, true)
local hornSound = makeSound("OsascoHorn", "rbxassetid://127513531122725", 0.65, false)
local chimeSound = makeSound("OsascoChime", "rbxassetid://70423542537419", 0.45, false)

cityAmbienceSound:Play()
engineSound:Play()
driftSound:Play()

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
	s.Thickness = th or 1.4
	s.Transparency = tr or 0
	s.Parent = inst
	return s
end

-- === TOP-LEFT: FROSTED GLASS MISSION CARD ===
local missionCard = Instance.new("Frame")
missionCard.Size = UDim2.new(0, 304, 0, 92)
missionCard.Position = UDim2.new(0.5, -152, 0, 14)
missionCard.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
missionCard.BackgroundTransparency = 0.14
missionCard.BorderSizePixel = 0
missionCard.Parent = gui
addCorner(missionCard, 12)
addStroke(missionCard, Color3.fromRGB(148, 163, 184), 1.1, 0.65)

local mAccent = Instance.new("Frame")
mAccent.Size = UDim2.new(0, 4, 1, -18)
mAccent.Position = UDim2.new(0, 8, 0, 9)
mAccent.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
mAccent.BorderSizePixel = 0
mAccent.Parent = missionCard
addCorner(mAccent, 2)

local mBadge = Instance.new("TextLabel")
mBadge.Size = UDim2.new(0, 82, 0, 18)
mBadge.Position = UDim2.new(0, 20, 0, 9)
mBadge.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
mBadge.Text = "MISSÃO 1/6"
mBadge.Font = Enum.Font.GothamBlack
mBadge.TextSize = 10
mBadge.TextColor3 = Color3.fromRGB(15, 23, 42)
mBadge.Parent = missionCard
addCorner(mBadge, 5)

local mTitle = Instance.new("TextLabel")
mTitle.Size = UDim2.new(1, -118, 0, 18)
mTitle.Position = UDim2.new(0, 108, 0, 9)
mTitle.BackgroundTransparency = 1
mTitle.Text = "Dogão da Estação"
mTitle.Font = Enum.Font.GothamBold
mTitle.TextSize = 12
mTitle.TextTruncate = Enum.TextTruncate.AtEnd
mTitle.TextXAlignment = Enum.TextXAlignment.Left
mTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
mTitle.Parent = missionCard

local mDesc = Instance.new("TextLabel")
mDesc.Size = UDim2.new(1, -30, 0, 32)
mDesc.Position = UDim2.new(0, 20, 0, 32)
mDesc.BackgroundTransparency = 1
mDesc.Text = "Pegue o dogão completo no Largo de Osasco"
mDesc.Font = Enum.Font.GothamMedium
mDesc.TextSize = 12
mDesc.TextWrapped = true
mDesc.TextXAlignment = Enum.TextXAlignment.Left
mDesc.TextYAlignment = Enum.TextYAlignment.Top
mDesc.TextColor3 = Color3.fromRGB(203, 213, 225)
mDesc.Parent = missionCard

local mDistChip = Instance.new("TextLabel")
mDistChip.Size = UDim2.new(0, 74, 0, 18)
mDistChip.Position = UDim2.new(0, 20, 1, -24)
mDistChip.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
mDistChip.Text = "0m"
mDistChip.Font = Enum.Font.GothamBold
mDistChip.TextSize = 11
mDistChip.TextColor3 = Color3.fromRGB(251, 191, 36)
mDistChip.Parent = missionCard
addCorner(mDistChip, 5)

local mRewardChip = Instance.new("TextLabel")
mRewardChip.Size = UDim2.new(0, 92, 0, 18)
mRewardChip.Position = UDim2.new(0, 100, 1, -24)
mRewardChip.BackgroundColor3 = Color3.fromRGB(16, 62, 46)
mRewardChip.Text = "+R$ 180"
mRewardChip.Font = Enum.Font.GothamBlack
mRewardChip.TextSize = 11
mRewardChip.TextColor3 = Color3.fromRGB(52, 211, 153)
mRewardChip.Parent = missionCard
addCorner(mRewardChip, 5)

-- === TOP-RIGHT: OBSIDIAN RP STATUS DOCK ===
local topRight = Instance.new("Frame")
topRight.Size = UDim2.new(0, 268, 0, 114)
topRight.Position = UDim2.new(1, -286, 0, 62)
topRight.BackgroundTransparency = 1
topRight.Parent = gui

local statDock = Instance.new("Frame")
statDock.Size = UDim2.new(1, 0, 0, 62)
statDock.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
statDock.BackgroundTransparency = 0.14
statDock.BorderSizePixel = 0
statDock.Parent = topRight
addCorner(statDock, 12)
addStroke(statDock, Color3.fromRGB(148, 163, 184), 1.1, 0.65)

local moneyLbl = Instance.new("TextLabel")
moneyLbl.Size = UDim2.new(0, 150, 0, 30)
moneyLbl.Position = UDim2.new(0, 12, 0, 6)
moneyLbl.BackgroundTransparency = 1
moneyLbl.Text = "R$ 250"
moneyLbl.Font = Enum.Font.GothamBlack
moneyLbl.TextSize = 24
moneyLbl.TextXAlignment = Enum.TextXAlignment.Left
moneyLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
moneyLbl.Parent = statDock

local clockLbl = Instance.new("TextLabel")
clockLbl.Size = UDim2.new(0, 92, 0, 24)
clockLbl.Position = UDim2.new(1, -104, 0, 8)
clockLbl.BackgroundTransparency = 1
clockLbl.Text = "13:48"
clockLbl.Font = Enum.Font.GothamBlack
clockLbl.TextSize = 18
clockLbl.TextXAlignment = Enum.TextXAlignment.Right
clockLbl.TextColor3 = Color3.fromRGB(248, 250, 252)
clockLbl.Parent = statDock

local jobPill = Instance.new("TextLabel")
jobPill.Size = UDim2.new(1, -24, 0, 20)
jobPill.Position = UDim2.new(0, 12, 0, 36)
jobPill.BackgroundTransparency = 1
jobPill.Text = "Cidadão • 0/" .. #OsascoData.Landmarks .. " Marcos"
jobPill.Font = Enum.Font.GothamBold
jobPill.TextSize = 11
jobPill.TextXAlignment = Enum.TextXAlignment.Left
jobPill.TextColor3 = Color3.fromRGB(148, 163, 184)
jobPill.Parent = statDock

local phoneBtn = Instance.new("TextButton")
phoneBtn.Size = UDim2.new(0, 134, 0, 32)
phoneBtn.Position = UDim2.new(1, -134, 0, 70)
phoneBtn.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
phoneBtn.Text = "[M] CELULAR RP"
phoneBtn.Font = Enum.Font.GothamBlack
phoneBtn.TextSize = 11
phoneBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
phoneBtn.Parent = topRight
addCorner(phoneBtn, 8)

local mapBtn = Instance.new("TextButton")
mapBtn.Size = UDim2.new(0, 126, 0, 32)
mapBtn.Position = UDim2.new(0, 0, 0, 70)
mapBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
mapBtn.Text = "[N] MAPA"
mapBtn.Font = Enum.Font.GothamBlack
mapBtn.TextSize = 11
mapBtn.TextColor3 = Color3.fromRGB(241, 245, 249)
mapBtn.Parent = topRight
addCorner(mapBtn, 8)
addStroke(mapBtn, Color3.fromRGB(100, 116, 139), 1.2, 0.45)

-- === BOTTOM-LEFT: PIXEL-EXACT 2048px ROTATING GTA MINIMAP ===
local MAP_SIZE = 186
local MAP_RADIUS = MAP_SIZE / 2
local MAP_SCALE = 0.21 -- ~440 studs visible radius, crisp street & building detail!

local mapOuter = Instance.new("Frame")
mapOuter.Name = "MinimapOuter"
mapOuter.Size = UDim2.new(0, MAP_SIZE + 12, 0, MAP_SIZE + 12)
mapOuter.Position = UDim2.new(0, 18, 1, -(MAP_SIZE + 74))
mapOuter.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
mapOuter.Parent = gui
local moCorner = Instance.new("UICorner"); moCorner.CornerRadius = UDim.new(1, 0); moCorner.Parent = mapOuter
addStroke(mapOuter, Color3.fromRGB(226, 232, 240), 2.5, 0.12)

local radar = Instance.new("CanvasGroup")
radar.Name = "RadarClip"
radar.Size = UDim2.new(0, MAP_SIZE, 0, MAP_SIZE)
radar.Position = UDim2.new(0, 6, 0, 6)
radar.BackgroundColor3 = Color3.fromRGB(25, 34, 48)
radar.BorderSizePixel = 0
radar.Parent = mapOuter
local rdCorner = Instance.new("UICorner"); rdCorner.CornerRadius = UDim.new(1, 0); rdCorner.Parent = radar

-- Click minimap to open Full-Screen Interactive Map!
local radarClickBtn = Instance.new("TextButton")
radarClickBtn.Size = UDim2.fromScale(1, 1)
radarClickBtn.BackgroundTransparency = 1
radarClickBtn.Text = ""
radarClickBtn.ZIndex = 12
radarClickBtn.Parent = radar

-- Rotated container centered in radar
local rotContainer = Instance.new("Frame")
rotContainer.Name = "RotContainer"
rotContainer.Size = UDim2.fromOffset(0, 0)
rotContainer.Position = UDim2.fromScale(0.5, 0.5)
rotContainer.BackgroundTransparency = 1
rotContainer.ZIndex = 1
rotContainer.Parent = radar

local mapImg = Instance.new("ImageLabel")
mapImg.Name = "OsascoMapImage"
mapImg.Image = MINIMAP_ASSET
mapImg.BackgroundTransparency = 1
mapImg.ScaleType = Enum.ScaleType.Stretch
mapImg.Size = UDim2.fromOffset(MAP_SPAN * MAP_SCALE, MAP_SPAN * MAP_SCALE)
mapImg.Position = UDim2.fromOffset(0, 0)
mapImg.ZIndex = 1
mapImg.Parent = rotContainer

-- Gold A* GPS Route segments inside rotContainer (zero per-frame trig!)
local routeLayer = Instance.new("Frame")
routeLayer.Name = "RouteLayer"
routeLayer.Size = UDim2.fromOffset(0, 0)
routeLayer.BackgroundTransparency = 1
routeLayer.ZIndex = 3
routeLayer.Parent = rotContainer

local routePool = {}
for i = 1, 40 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 3
	f.Parent = routeLayer
	routePool[i] = f
end

-- Landmark blips inside radar (clamped to ring rim when off-screen!)
local lmBlips = {}
for i, lm in ipairs(OsascoData.Landmarks) do
	local b = Instance.new("Frame")
	b.Size = UDim2.new(0, 10, 0, 10)
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.BackgroundColor3 = Color3.fromRGB(lm.r, lm.g, lm.b)
	b.ZIndex = 6
	b.Parent = radar
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = b
	addStroke(b, Color3.new(1, 1, 1), 1.4, 0.05)
	lmBlips[i] = {frame = b, lm = lm}
end

-- Active Target pulsing blip
local targetBlip = Instance.new("Frame")
targetBlip.Size = UDim2.new(0, 14, 0, 14)
targetBlip.AnchorPoint = Vector2.new(0.5, 0.5)
targetBlip.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
targetBlip.ZIndex = 7
targetBlip.Parent = radar
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(1, 0); tbc.Parent = targetBlip
addStroke(targetBlip, Color3.fromRGB(15, 23, 42), 2, 0)

-- Center player directional arrow (always pointing UP!)
local playerArrow = Instance.new("TextLabel")
playerArrow.Size = UDim2.new(0, 18, 0, 18)
playerArrow.Position = UDim2.new(0.5, -9, 0.5, -9)
playerArrow.BackgroundTransparency = 1
playerArrow.Text = "▲"
playerArrow.Font = Enum.Font.GothamBlack
playerArrow.TextSize = 15
playerArrow.TextColor3 = Color3.new(1, 1, 1)
playerArrow.TextStrokeTransparency = 0.2
playerArrow.ZIndex = 8
playerArrow.Parent = radar

-- Rotating North rim badge
local northBadge = Instance.new("TextLabel")
northBadge.Size = UDim2.new(0, 20, 0, 20)
northBadge.AnchorPoint = Vector2.new(0.5, 0.5)
northBadge.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
northBadge.Text = "N"
northBadge.Font = Enum.Font.GothamBlack
northBadge.TextSize = 11
northBadge.TextColor3 = Color3.fromRGB(251, 191, 36)
northBadge.ZIndex = 10
northBadge.Parent = mapOuter
local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(1, 0); nc.Parent = northBadge
addStroke(northBadge, Color3.fromRGB(251, 191, 36), 1.4, 0)

-- Dual Health + Stamina bars under radar
local barHolder = Instance.new("Frame")
barHolder.Size = UDim2.new(0, MAP_SIZE + 12, 0, 8)
barHolder.Position = UDim2.new(0, 18, 1, -54)
barHolder.BackgroundTransparency = 1
barHolder.Parent = gui

local hpBg = Instance.new("Frame")
hpBg.Size = UDim2.new(0.58, -2, 1, 0)
hpBg.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
hpBg.Parent = barHolder
addCorner(hpBg, 4)
local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
hpFill.Parent = hpBg
addCorner(hpFill, 4)

local stBg = Instance.new("Frame")
stBg.Size = UDim2.new(0.42, -2, 1, 0)
stBg.Position = UDim2.new(0.58, 2, 0, 0)
stBg.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
stBg.Parent = barHolder
addCorner(stBg, 4)
local stFill = Instance.new("Frame")
stFill.Size = UDim2.new(1, 0, 1, 0)
stFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
stFill.Parent = stBg
addCorner(stFill, 4)

-- Location Plate (Real OSM Street Name + Bairro!)
local streetPlate = Instance.new("Frame")
streetPlate.Size = UDim2.new(0, 316, 0, 28)
streetPlate.Position = UDim2.new(0, 18, 1, -40)
streetPlate.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
streetPlate.BackgroundTransparency = 0.14
streetPlate.Parent = gui
addCorner(streetPlate, 7)
addStroke(streetPlate, Color3.fromRGB(100, 116, 139), 1, 0.55)

local streetPill = Instance.new("TextLabel")
streetPill.Size = UDim2.new(1, -18, 1, 0)
streetPill.Position = UDim2.new(0, 10, 0, 0)
streetPill.BackgroundTransparency = 1
streetPill.Text = "Largo de Osasco • Centro"
streetPill.Font = Enum.Font.GothamBold
streetPill.TextSize = 11
streetPill.TextTruncate = Enum.TextTruncate.AtEnd
streetPill.TextXAlignment = Enum.TextXAlignment.Left
streetPill.TextColor3 = Color3.fromRGB(248, 250, 252)
streetPill.Parent = streetPlate

-- === FULL-SCREEN INTERACTIVE OSASCO MAP ([TAB] or Click Minimap) ===
local mapModal = Instance.new("Frame")
mapModal.Name = "FullMapModal"
mapModal.Size = UDim2.new(1, 0, 1, 0)
mapModal.BackgroundColor3 = Color3.fromRGB(5, 8, 15)
mapModal.BackgroundTransparency = 0.25
mapModal.Visible = false
mapModal.ZIndex = 30
mapModal.Parent = gui

local mapBox = Instance.new("Frame")
mapBox.Size = UDim2.new(0, 560, 0, 610)
mapBox.Position = UDim2.new(0.5, -280, 0.5, -305)
mapBox.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
mapBox.ZIndex = 31
mapBox.Parent = mapModal
addCorner(mapBox, 16)
addStroke(mapBox, Color3.fromRGB(148, 163, 184), 1.8, 0.4)

local fmTitle = Instance.new("TextLabel")
fmTitle.Size = UDim2.new(1, -110, 0, 32)
fmTitle.Position = UDim2.new(0, 18, 0, 10)
fmTitle.BackgroundTransparency = 1
fmTitle.Text = "MAPA DE OSASCO (Clique p/ marcar GPS)"
fmTitle.Font = Enum.Font.GothamBlack
fmTitle.TextSize = 14
fmTitle.TextXAlignment = Enum.TextXAlignment.Left
fmTitle.TextColor3 = Color3.fromRGB(251, 191, 36)
fmTitle.ZIndex = 32
fmTitle.Parent = mapBox

local fmClose = Instance.new("TextButton")
fmClose.Size = UDim2.new(0, 74, 0, 28)
fmClose.Position = UDim2.new(1, -88, 0, 12)
fmClose.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
fmClose.Text = "FECHAR"
fmClose.Font = Enum.Font.GothamBlack
fmClose.TextSize = 11
fmClose.TextColor3 = Color3.new(1, 1, 1)
fmClose.ZIndex = 32
fmClose.Parent = mapBox
addCorner(fmClose, 7)

local FM_SIZE = 528
local fmCanvas = Instance.new("ImageButton")
fmCanvas.Name = "FullMapImage"
fmCanvas.Size = UDim2.fromOffset(FM_SIZE, FM_SIZE)
fmCanvas.Position = UDim2.new(0.5, -FM_SIZE/2, 0, 52)
fmCanvas.Image = MINIMAP_ASSET
fmCanvas.BackgroundColor3 = Color3.fromRGB(25, 34, 48)
fmCanvas.AutoButtonColor = false
fmCanvas.ClipsDescendants = true
fmCanvas.ZIndex = 32
fmCanvas.Parent = mapBox
addCorner(fmCanvas, 10)
addStroke(fmCanvas, Color3.fromRGB(71, 85, 105), 1.4, 0.2)

local fmRoutePool = {}
for i = 1, 40 do
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Visible = false
	f.ZIndex = 33
	f.Parent = fmCanvas
	fmRoutePool[i] = f
end

local fmPlayerDot = Instance.new("TextLabel")
fmPlayerDot.Size = UDim2.fromOffset(18, 18)
fmPlayerDot.AnchorPoint = Vector2.new(0.5, 0.5)
fmPlayerDot.BackgroundTransparency = 1
fmPlayerDot.Text = "▲"
fmPlayerDot.Font = Enum.Font.GothamBlack
fmPlayerDot.TextSize = 16
fmPlayerDot.TextColor3 = Color3.new(1, 1, 1)
fmPlayerDot.TextStrokeTransparency = 0.1
fmPlayerDot.ZIndex = 36
fmPlayerDot.Parent = fmCanvas

local fmTargetPin = Instance.new("Frame")
fmTargetPin.Size = UDim2.fromOffset(14, 14)
fmTargetPin.AnchorPoint = Vector2.new(0.5, 0.5)
fmTargetPin.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
fmTargetPin.ZIndex = 35
fmTargetPin.Parent = fmCanvas
local ftpc = Instance.new("UICorner"); ftpc.CornerRadius = UDim.new(1, 0); ftpc.Parent = fmTargetPin
addStroke(fmTargetPin, Color3.fromRGB(15, 23, 42), 2, 0)

-- 7 Clickable Landmark pins on Full-Screen Map
for _, lm in ipairs(OsascoData.Landmarks) do
	local u = (lm.x - MAP_MIN_X) / MAP_SPAN
	local v = (lm.z - MAP_MIN_Z) / MAP_SPAN
	local pin = Instance.new("TextButton")
	pin.Size = UDim2.fromOffset(14, 14)
	pin.AnchorPoint = Vector2.new(0.5, 0.5)
	pin.Position = UDim2.fromScale(u, v)
	pin.BackgroundColor3 = Color3.fromRGB(lm.r, lm.g, lm.b)
	pin.Text = ""
	pin.ZIndex = 34
	pin.Parent = fmCanvas
	local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(1, 0); pc.Parent = pin
	addStroke(pin, Color3.new(1, 1, 1), 1.6, 0)

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.fromOffset(92, 16)
	tag.Position = UDim2.new(0.5, -46, 0, (lm.id == "largo_osasco") and 16 or -18)
	tag.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
	tag.BackgroundTransparency = 0.2
	tag.Text = lm.short
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 10
	tag.TextColor3 = Color3.new(1, 1, 1)
	tag.ZIndex = 34
	tag.Parent = pin
	addCorner(tag, 4)

	pin.MouseButton1Click:Connect(function()
		customGpsTarget = {x = lm.x, z = lm.z, name = lm.short}
		lastRoutePos = Vector3.new(99999, 0, 99999)
		fullMapOpen = false
		mapModal.Visible = false
	end)
end

-- === BOTTOM-RIGHT: MODERN DIGITAL SPEEDOMETER & KEYCAP BAR ===
local speedCard = Instance.new("Frame")
speedCard.Size = UDim2.new(0, 198, 0, 82)
speedCard.Position = UDim2.new(1, -216, 1, -122)
speedCard.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
speedCard.BackgroundTransparency = 0.14
speedCard.Visible = false
speedCard.Parent = gui
addCorner(speedCard, 12)
addStroke(speedCard, Color3.fromRGB(56, 189, 248), 1.4, 0.45)

local spdVal = Instance.new("TextLabel")
spdVal.Size = UDim2.new(0, 88, 0, 42)
spdVal.Position = UDim2.new(0, 14, 0, 6)
spdVal.BackgroundTransparency = 1
spdVal.Text = "0"
spdVal.Font = Enum.Font.GothamBlack
spdVal.TextSize = 38
spdVal.TextXAlignment = Enum.TextXAlignment.Left
spdVal.TextColor3 = Color3.fromRGB(248, 250, 252)
spdVal.Parent = speedCard

local spdUnit = Instance.new("TextLabel")
spdUnit.Size = UDim2.new(0, 74, 0, 18)
spdUnit.Position = UDim2.new(0, 102, 0, 14)
spdUnit.BackgroundTransparency = 1
spdUnit.Text = "KM/H • M1"
spdUnit.Font = Enum.Font.GothamBlack
spdUnit.TextSize = 11
spdUnit.TextXAlignment = Enum.TextXAlignment.Left
spdUnit.TextColor3 = Color3.fromRGB(56, 189, 248)
spdUnit.Parent = speedCard

local spdBarBg = Instance.new("Frame")
spdBarBg.Size = UDim2.new(1, -28, 0, 5)
spdBarBg.Position = UDim2.new(0, 14, 0, 50)
spdBarBg.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
spdBarBg.Parent = speedCard
addCorner(spdBarBg, 3)
local spdBarFill = Instance.new("Frame")
spdBarFill.Size = UDim2.new(0, 0, 1, 0)
spdBarFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
spdBarFill.Parent = spdBarBg
addCorner(spdBarFill, 3)

local vehNameLbl = Instance.new("TextLabel")
vehNameLbl.Size = UDim2.new(1, -28, 0, 16)
vehNameLbl.Position = UDim2.new(0, 14, 0, 59)
vehNameLbl.BackgroundTransparency = 1
vehNameLbl.Text = "VW Gol Mi 1997"
vehNameLbl.Font = Enum.Font.GothamBold
vehNameLbl.TextSize = 11
vehNameLbl.TextXAlignment = Enum.TextXAlignment.Left
vehNameLbl.TextColor3 = Color3.fromRGB(148, 163, 184)
vehNameLbl.Parent = speedCard

local keyBar = Instance.new("Frame")
keyBar.Size = UDim2.new(0, 468, 0, 26)
keyBar.Position = UDim2.new(1, -486, 1, -38)
keyBar.BackgroundTransparency = 1
keyBar.Parent = gui
local kbLay = Instance.new("UIListLayout")
kbLay.FillDirection = Enum.FillDirection.Horizontal
kbLay.HorizontalAlignment = Enum.HorizontalAlignment.Right
kbLay.Padding = UDim.new(0, 6)
kbLay.Parent = keyBar

for _, kp in ipairs({{"E","Carro"},{"Shift","Drift"},{"V","Câm"},{"H","Buzina"},{"G","Sirene"},{"M","Celular"},{"N","Mapa"}}) do
	local chip = Instance.new("Frame")
	chip.Size = UDim2.new(0, kp[1] == "Shift" and 64 or 58, 1, 0)
	chip.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
	chip.BackgroundTransparency = 0.22
	chip.Parent = keyBar
	addCorner(chip, 6)
	addStroke(chip, Color3.fromRGB(71, 85, 105), 1, 0.45)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = kp[1] .. " " .. kp[2]
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextColor3 = Color3.fromRGB(226, 232, 240)
	lbl.Parent = chip
end

-- === TOAST NOTIFICATION ===
local toast = Instance.new("Frame")
toast.Size = UDim2.new(0, 336, 0, 60)
toast.Position = UDim2.new(0.5, -168, 0, -86)
toast.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
toast.BackgroundTransparency = 0.08
toast.ZIndex = 40
toast.Parent = gui
addCorner(toast, 12)
local toastStroke = addStroke(toast, Color3.fromRGB(52, 211, 153), 2, 0.15)

local toastTitle = Instance.new("TextLabel")
toastTitle.Size = UDim2.new(1, -24, 0, 22)
toastTitle.Position = UDim2.new(0, 14, 0, 8)
toastTitle.BackgroundTransparency = 1
toastTitle.Font = Enum.Font.GothamBlack
toastTitle.TextSize = 14
toastTitle.TextColor3 = Color3.fromRGB(248, 250, 252)
toastTitle.TextXAlignment = Enum.TextXAlignment.Left
toastTitle.ZIndex = 41
toastTitle.Parent = toast

local toastBody = Instance.new("TextLabel")
toastBody.Size = UDim2.new(1, -24, 0, 20)
toastBody.Position = UDim2.new(0, 14, 0, 30)
toastBody.BackgroundTransparency = 1
toastBody.Font = Enum.Font.GothamMedium
toastBody.TextSize = 12
toastBody.TextColor3 = Color3.fromRGB(203, 213, 225)
toastBody.TextXAlignment = Enum.TextXAlignment.Left
toastBody.ZIndex = 41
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
	if kind == "success" and chimeSound then
		pcall(function() chimeSound:Play() end)
	end
	TweenService:Create(toast, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -168, 0, 114)}):Play()
	task.delay(3.5, function()
		if toastToken == myTok then
			TweenService:Create(toast, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -168, 0, -86)}):Play()
		end
	end)
end

-- === 3D PULSING MISSION / GPS BEACON ===
local beacon = Instance.new("Part")
beacon.Name = "MissionBeacon"
beacon.Shape = Enum.PartType.Cylinder
beacon.Size = Vector3.new(95, 9, 9)
beacon.Anchored = true
beacon.CanCollide = false
beacon.Material = Enum.Material.Neon
beacon.Color = Color3.fromRGB(251, 191, 36)
beacon.Transparency = 0.68
beacon.Parent = workspace

local beaconBB = Instance.new("BillboardGui")
beaconBB.Size = UDim2.new(0, 150, 0, 44)
beaconBB.StudsOffset = Vector3.new(0, 18, 0)
beaconBB.AlwaysOnTop = true
beaconBB.Parent = beacon
local beaconLbl = Instance.new("TextLabel")
beaconLbl.Size = UDim2.fromScale(1, 1)
beaconLbl.BackgroundTransparency = 1
beaconLbl.Text = "DOGÃO • 0m"
beaconLbl.Font = Enum.Font.GothamBlack
beaconLbl.TextSize = 15
beaconLbl.TextColor3 = Color3.fromRGB(251, 191, 36)
beaconLbl.TextStrokeTransparency = 0.2
beaconLbl.Parent = beaconBB

-- === CELULAR RP SMARTPHONE MODAL ([M] / [G]) ===
local phone = Instance.new("Frame")
phone.Size = UDim2.new(0, 324, 0, 488)
phone.Position = UDim2.new(1, -342, 1, 20)
phone.BackgroundColor3 = Color3.fromRGB(11, 16, 26)
phone.Visible = false
phone.ZIndex = 20
phone.Parent = gui
addCorner(phone, 28)
addStroke(phone, Color3.fromRGB(148, 163, 184), 2.8, 0.25)

local statusBar = Instance.new("TextLabel")
statusBar.Size = UDim2.new(1, -36, 0, 18)
statusBar.Position = UDim2.new(0, 18, 0, 10)
statusBar.BackgroundTransparency = 1
statusBar.Text = "OSASCO 5G                          100%"
statusBar.Font = Enum.Font.GothamBold
statusBar.TextSize = 10
statusBar.TextColor3 = Color3.fromRGB(148, 163, 184)
statusBar.ZIndex = 21
statusBar.Parent = phone

local phTitle = Instance.new("TextLabel")
phTitle.Size = UDim2.new(1, -70, 0, 28)
phTitle.Position = UDim2.new(0, 18, 0, 28)
phTitle.BackgroundTransparency = 1
phTitle.Text = "CELULAR RP • OSASCO"
phTitle.Font = Enum.Font.GothamBlack
phTitle.TextSize = 15
phTitle.TextXAlignment = Enum.TextXAlignment.Left
phTitle.TextColor3 = Color3.fromRGB(251, 191, 36)
phTitle.ZIndex = 21
phTitle.Parent = phone

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -44, 0, 28)
closeBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 13
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.ZIndex = 21
closeBtn.Parent = phone
addCorner(closeBtn, 14)

local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -24, 0, 30)
tabsBar.Position = UDim2.new(0, 12, 0, 62)
tabsBar.BackgroundTransparency = 1
tabsBar.ZIndex = 21
tabsBar.Parent = phone

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -24, 1, -112)
scroll.Position = UDim2.new(0, 12, 0, 100)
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
		if cat.id == carId and cat.price == 0 then
			if cat.role == "Cidadão" then return true end
			return state.job == cat.role
		end
	end
	for _, id in ipairs(state.ownedCars) do
		if id == carId then return true end
	end
	return false
end

local function addRow(order, title, sub, btnText, btnColor, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 60)
	row.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
	row.LayoutOrder = order
	row.ZIndex = 22
	row.Parent = scroll
	addCorner(row, 10)
	addStroke(row, Color3.fromRGB(71, 85, 105), 1, 0.65)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -108, 0, 20)
	t.Position = UDim2.new(0, 10, 0, 8)
	t.BackgroundTransparency = 1
	t.Text = title
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 12
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.fromRGB(248, 250, 252)
	t.ZIndex = 23
	t.Parent = row

	local s = Instance.new("TextLabel")
	s.Size = UDim2.new(1, -108, 0, 26)
	s.Position = UDim2.new(0, 10, 0, 27)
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
	b.Size = UDim2.new(0, 88, 0, 32)
	b.Position = UDim2.new(1, -96, 0.5, -16)
	b.BackgroundColor3 = btnColor
	b.Text = btnText
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 10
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
	{id="clima", label="Clima"},
}
local tabBtns = {}

local function setPhoneVisible(open)
	phoneOpen = open
	if open then
		phone.Visible = true
		TweenService:Create(phone, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1, -342, 0.5, -244)}):Play()
	else
		local tw = TweenService:Create(phone, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, -342, 1, 20)})
		tw:Play()
		tw.Completed:Once(function() if not phoneOpen then phone.Visible = false end end)
	end
end

local function renderPhone()
	clearScroll()
	for id, b in pairs(tabBtns) do
		b.BackgroundColor3 = (id == activeTab) and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(24, 34, 48)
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
			local isRoleLocked = (c.price == 0 and c.role ~= "Cidadão" and state.job ~= c.role)
			local btnTxt = owned and "CHAMAR" or (isRoleLocked and ("VIRAR " .. c.role:upper()) or ("R$ " .. c.price))
			local btnCol = owned and Color3.fromRGB(56, 189, 248) or (isRoleLocked and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(52, 211, 153))
			addRow(i, c.name, string.format("~%d km/h • %s", math.floor(c.maxSpeed * 1.45), c.role), btnTxt, btnCol, function()
				if owned then
					RPAction:FireServer("spawnCar", c.id)
					setPhoneVisible(false)
				elseif isRoleLocked then
					RPAction:FireServer("setJob", c.role)
					task.delay(0.3, function()
						if phoneOpen and activeTab == "garagem" then renderPhone() end
					end)
				else
					RPAction:FireServer("buyCar", c.id)
					setPhoneVisible(false)
				end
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
				setPhoneVisible(false)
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
				setPhoneVisible(false)
			end)
		end
	elseif activeTab == "clima" then
		addRow(1, "Dia Claro Brasileiro", "Sol limpo e céu azul (Padrão)", "APLICAR", Color3.fromRGB(56, 189, 248), function() RPAction:FireServer("setClock", 13.8) end)
		addRow(2, "Manhã Clara", "Luz fresca da manhã em Osasco", "APLICAR", Color3.fromRGB(125, 211, 252), function() RPAction:FireServer("setClock", 9.5) end)
		addRow(3, "Pôr do Sol SA", "Golden hour clássica", "APLICAR", Color3.fromRGB(245, 158, 11), function() RPAction:FireServer("setClock", 17.2) end)
		addRow(4, "Noite em Osasco", "Acende faróis e 871 vitrines!", "APLICAR", Color3.fromRGB(167, 139, 250), function() RPAction:FireServer("setClock", 21.4) end)
	end
end

for i, td in ipairs(tabDefs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.195, -2, 1, 0)
	b.Position = UDim2.new((i - 1) * 0.2 + 0.005, 0, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
	b.Text = td.label
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 10
	b.TextColor3 = Color3.fromRGB(226, 232, 240)
	b.ZIndex = 22
	b.Parent = tabsBar
	addCorner(b, 7)
	b.MouseButton1Click:Connect(function()
		activeTab = td.id
		renderPhone()
	end)
	tabBtns[td.id] = b
end

local function togglePhone(tabOverride)
	if tabOverride then activeTab = tabOverride end
	local open = (not phoneOpen) or (tabOverride ~= nil)
	if open then
		fullMapOpen = false
		mapModal.Visible = false
		renderPhone()
	end
	setPhoneVisible(open)
end

local function toggleFullMap()
	fullMapOpen = not fullMapOpen
	mapModal.Visible = fullMapOpen
	if fullMapOpen then
		setPhoneVisible(false)
		lastRoutePos = Vector3.new(99999, 0, 99999)
	end
end

phoneBtn.MouseButton1Click:Connect(function() togglePhone() end)
closeBtn.MouseButton1Click:Connect(function() setPhoneVisible(false) end)
mapBtn.MouseButton1Click:Connect(toggleFullMap)
radarClickBtn.MouseButton1Click:Connect(toggleFullMap)
fmClose.MouseButton1Click:Connect(function() fullMapOpen = false; mapModal.Visible = false end)

-- Click anywhere on Full-Screen Map to drop a GPS pin
fmCanvas.MouseButton1Click:Connect(function()
	local mouse = player:GetMouse()
	local absPos = fmCanvas.AbsolutePosition
	local absSize = fmCanvas.AbsoluteSize
	local u = math.clamp((mouse.X - absPos.X) / absSize.X, 0, 1)
	local v = math.clamp((mouse.Y - absPos.Y) / absSize.Y, 0, 1)
	local wx = MAP_MIN_X + u * MAP_SPAN
	local wz = MAP_MIN_Z + v * MAP_SPAN
	local stName = OsascoData.GetNearestStreet(wx, wz)
	customGpsTarget = {x = wx, z = wz, name = stName}
	lastRoutePos = Vector3.new(99999, 0, 99999)
	showToast("GPS Marcado", "Rota traçada até " .. stName, "info")
end)

-- Server events
NotifyEvent.OnClientEvent:Connect(showToast)
RPAction.OnClientEvent:Connect(function(action, payload)
	if action == "openPhone" and type(payload) == "string" then
		togglePhone(payload)
		return
	end
	if action == "stateSync" and type(payload) == "table" then
		state.money = payload.money or state.money
		state.job = payload.job or state.job
		state.missions = payload.missions or state.missions
		state.ownedCars = payload.ownedCars or state.ownedCars
		state.discovered = payload.discovered or state.discovered
		moneyLbl.Text = "R$ " .. tostring(state.money)
		local dc = 0
		for _, v in pairs(state.discovered) do if v then dc += 1 end end
		jobPill.Text = string.format("%s • %d/%d Marcos", state.job, dc, #OsascoData.Landmarks)
		if phoneOpen then renderPhone() end
	end
end)
RPAction:FireServer("requestSync")

UserInputService.InputEnded:Connect(function(inp)
	if inp.KeyCode == Enum.KeyCode.LeftShift then
		RPAction:FireServer("handbrake", false)
	end
end)

-- Input handling
UserInputService.InputBegan:Connect(function(inp, gpe)
	if inp.KeyCode == Enum.KeyCode.Tab then
		if UserInputService:GetFocusedTextBox() then return end
		toggleFullMap()
		return
	end
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.M then
		togglePhone()
	elseif inp.KeyCode == Enum.KeyCode.N then
		toggleFullMap()
	elseif inp.KeyCode == Enum.KeyCode.V then
		firstPerson = not firstPerson
		player.CameraMode = firstPerson and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
		showToast("Câmera", firstPerson and "1ª Pessoa (ativada)" or "3ª Pessoa (ativada)", "info")
	elseif inp.KeyCode == Enum.KeyCode.H then
		HornEvent:FireServer()
		if hornSound then pcall(function() hornSound:Play() end) end
	elseif inp.KeyCode == Enum.KeyCode.LeftShift then
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum and hum.SeatPart then
			RPAction:FireServer("handbrake", true)
		end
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

local function getObjective()
	if customGpsTarget then
		return customGpsTarget.x, customGpsTarget.z, customGpsTarget.name, "Rota GPS personalizada", 42, true
	end
	local m = OsascoData.Missions[missionIdx] or OsascoData.Missions[1]
	local st = m.steps[stepIdx] or m.steps[1]
	local lm = OsascoData.GetLandmark(st.landmark)
	return lm.x + (st.ox or 0), lm.z + (st.oz or 0), st.short, st.text, st.radius or 48, false
end

local function drawLineInContainer(frame, x1, y1, x2, y2, thickness, color)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 0.8 then frame.Visible = false return false end
	frame.Size = UDim2.fromOffset(len + 1.5, thickness)
	frame.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
	frame.Rotation = math.deg(math.atan2(dy, dx))
	frame.BackgroundColor3 = color
	frame.Visible = true
	return true
end

-- Dedicated Jitter-Free GTA Driving Camera (Scriptable — never fights Roblox CameraController!)
local function updateDriveCam(dt)
	dt = math.min(dt, 0.05)
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local seatNow = hum and hum.SeatPart
	if seatNow and seatNow:IsA("VehicleSeat") and not firstPerson then
		local carNow = seatNow.Parent
		local chNow = carNow and carNow:FindFirstChild("Chassis")
		if chNow then
			local isBus = (carNow.Name == "Onibus_Osasco")
			local focusOffY = isBus and 6.0 or 3.0
			local targetFocus = chNow.Position + Vector3.new(0, focusOffY, 0)
			if not driveCamActive or not driveCamFocus then
				driveCamActive = true
				camera.CameraType = Enum.CameraType.Scriptable
				local fwd = chNow.CFrame.LookVector
				driveCamYaw = math.atan2(-fwd.X, -fwd.Z)
				driveCamPitch = 0.22
				driveCamDist = isBus and 44 or 24
				driveCamFocus = targetFocus
			else
				local fAlpha = 1 - math.exp(-dt * 16)
				driveCamFocus = driveCamFocus:Lerp(targetFocus, fAlpha)
			end
			local spdNow = chNow:GetAttribute("SpeedKmh") or 0
			if spdNow > 6 and (tick() - lastManualLook) > 1.2 then
				local fwd = chNow.CFrame.LookVector
				local flat = Vector3.new(fwd.X, 0, fwd.Z)
				if flat.Magnitude > 0.1 then
					local targetYaw = math.atan2(-flat.X, -flat.Z)
					local diff = ((targetYaw - driveCamYaw + math.pi) % (math.pi * 2)) - math.pi
					driveCamYaw += diff * (1 - math.exp(-dt * 3.5))
					driveCamPitch += (0.22 - driveCamPitch) * (1 - math.exp(-dt * 2.0))
				end
			end
			local horiz = math.cos(driveCamPitch) * driveCamDist
			local vert = math.sin(driveCamPitch) * driveCamDist
			local desiredPos = driveCamFocus + Vector3.new(math.sin(driveCamYaw) * horiz, vert, math.cos(driveCamYaw) * horiz)
			-- Wall-clipping guard raycast (collide-only)
			local ow = workspace:FindFirstChild("OsascoWorld")
			local excl = {carNow, ch}
			if ow then
				if ow:FindFirstChild("Traffic") then table.insert(excl, ow.Traffic) end
				if ow:FindFirstChild("NPCs") then table.insert(excl, ow.NPCs) end
			end
			local rcP = RaycastParams.new()
			rcP.FilterType = Enum.RaycastFilterType.Exclude
			rcP.RespectCanCollide = true
			rcP.FilterDescendantsInstances = excl
			local deltaVec = desiredPos - driveCamFocus
			local hit = workspace:Raycast(driveCamFocus, deltaVec, rcP)
			local finalPos = desiredPos
			if hit then
				local safeDist = math.max(5.0, (hit.Position - driveCamFocus).Magnitude - 1.5)
				finalPos = driveCamFocus + deltaVec.Unit * safeDist
			end
			camera.CFrame = CFrame.lookAt(finalPos, driveCamFocus)
			return
		end
	end
	if driveCamActive then
		driveCamActive = false
		driveCamFocus = nil
		camera.CameraType = Enum.CameraType.Custom
		if hum then camera.CameraSubject = hum end
	end
end
RunService:UnbindFromRenderStep("OsascoDriveCam")
RunService:BindToRenderStep("OsascoDriveCam", Enum.RenderPriority.Camera.Value + 1, updateDriveCam)

-- Main Client Loop (Pixel-Exact Rotating 2048px Minimap + A* GPS + Full Map + Speedometer)
local uiAccum = 0
RunService.RenderStepped:Connect(function(dt)
	local ch = player.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	-- Smooth 60fps FOV damping (no choppy 5Hz jumps!)
	camera.FieldOfView += (targetFovNow - camera.FieldOfView) * (1 - math.exp(-math.min(dt, 0.05) * 6))

	local px, pz = hrp.Position.X, hrp.Position.Z
	local look = camera.CFrame.LookVector
	local camYaw = math.atan2(-look.X, -look.Z)
	local cosY, sinY = math.cos(camYaw), math.sin(camYaw)

	-- Rotate entire 2048px map + A* route layer cleanly around player center!
	local uPx = (px - MAP_MIN_X) * MAP_SCALE
	local vPx = (pz - MAP_MIN_Z) * MAP_SCALE
	rotContainer.Rotation = math.deg(camYaw)
	mapImg.Position = UDim2.fromOffset(-uPx, -vPx)

	-- Rotate North badge accurately on outer rim
	local nAng = -math.pi / 2 + camYaw
	northBadge.Position = UDim2.new(0.5, math.cos(nAng) * (MAP_RADIUS + 5), 0.5, math.sin(nAng) * (MAP_RADIUS + 5))

	-- Recompute A* GPS Route when player moves > 45 studs
	local tx, tz, tShort, tText, tRad, isCustomGps = getObjective()
	if (Vector3.new(px, 0, pz) - lastRoutePos).Magnitude > 45 then
		lastRoutePos = Vector3.new(px, 0, pz)
		routePath = OsascoData.ComputeRoute(px, pz, tx, tz)
	end

	-- Draw A* GPS Route inside rotContainer (zero per-frame trig!)
	local routeCol = isCustomGps and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(250, 204, 21)
	local gp = 0
	for i = 1, #routePath - 1 do
		if gp >= #routePool then break end
		local a, b = routePath[i], routePath[i + 1]
		if drawLineInContainer(routePool[gp + 1], (a[1] - px) * MAP_SCALE, (a[2] - pz) * MAP_SCALE, (b[1] - px) * MAP_SCALE, (b[2] - pz) * MAP_SCALE, 4.5, routeCol) then
			gp += 1
		end
	end
	for i = gp + 1, #routePool do routePool[i].Visible = false end

	-- Landmark Blips clamped inside radar ring
	for _, entry in ipairs(lmBlips) do
		local dx, dz = entry.lm.x - px, entry.lm.z - pz
		local rx = (dx * cosY - dz * sinY) * MAP_SCALE
		local rz = (dx * sinY + dz * cosY) * MAP_SCALE
		local d = math.sqrt(rx * rx + rz * rz)
		local lim = MAP_RADIUS - 12
		if d > lim then rx = (rx / d) * lim; rz = (rz / d) * lim end
		entry.frame.Position = UDim2.new(0, MAP_RADIUS + rx, 0, MAP_RADIUS + rz)
	end

	-- Active Target pulsing blip
	local tdx, tdz = tx - px, tz - pz
	local trx = (tdx * cosY - tdz * sinY) * MAP_SCALE
	local trz = (tdx * sinY + tdz * cosY) * MAP_SCALE
	local td = math.sqrt(trx * trx + trz * trz)
	local tlim = MAP_RADIUS - 13
	if td > tlim then trx = (trx / td) * tlim; trz = (trz / td) * tlim end
	targetBlip.Position = UDim2.new(0, MAP_RADIUS + trx, 0, MAP_RADIUS + trz)
	targetBlip.BackgroundColor3 = routeCol
	local pulse = 1 + math.sin(tick() * 6) * 0.2
	targetBlip.Size = UDim2.fromOffset(14 * pulse, 14 * pulse)

	-- Update Full-Screen Interactive Map when open
	if fullMapOpen then
		local fmScale = FM_SIZE / MAP_SPAN
		fmPlayerDot.Position = UDim2.fromScale((px - MAP_MIN_X) / MAP_SPAN, (pz - MAP_MIN_Z) / MAP_SPAN)
		fmPlayerDot.Rotation = -math.deg(camYaw)
		fmTargetPin.Position = UDim2.fromScale((tx - MAP_MIN_X) / MAP_SPAN, (tz - MAP_MIN_Z) / MAP_SPAN)
		fmTargetPin.BackgroundColor3 = routeCol
		local fp = 0
		for i = 1, #routePath - 1 do
			if fp >= #fmRoutePool then break end
			local a, b = routePath[i], routePath[i + 1]
			if drawLineInContainer(fmRoutePool[fp + 1], (a[1] - MAP_MIN_X) * fmScale, (a[2] - MAP_MIN_Z) * fmScale, (b[1] - MAP_MIN_X) * fmScale, (b[2] - MAP_MIN_Z) * fmScale, 3.5, routeCol) then
				fp += 1
			end
		end
		for i = fp + 1, #fmRoutePool do fmRoutePool[i].Visible = false end
	end

	-- 3D Pulsing Beacon
	local distM = math.floor(math.sqrt(tdx * tdx + tdz * tdz) / OsascoData.SCALE)
	beacon.CFrame = CFrame.new(tx, 47.5, tz) * CFrame.Angles(0, 0, math.pi / 2)
	beacon.Transparency = 0.70 + math.sin(tick() * 4) * 0.12
	beacon.Color = routeCol
	beaconLbl.Text = string.format("%s • %dm", tShort, distM)
	beaconLbl.TextColor3 = routeCol

	-- Periodic UI updates (~5Hz)
	uiAccum += dt
	if uiAccum >= 0.2 then
		uiAccum = 0
		hpFill.Size = UDim2.new(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 0, 1, 0)
		local ct = Lighting.ClockTime
		local hh = math.floor(ct)
		local mm = math.floor((ct - hh) * 60)
		clockLbl.Text = string.format("%02d:%02d", hh, mm)

		-- Real OSM Street Name & Bairro!
		local stName, nb = OsascoData.GetNearestStreet(px, pz)
		streetPill.Text = stName .. " • " .. nb

		-- Mission Card
		local m = OsascoData.Missions[missionIdx] or OsascoData.Missions[1]
		if isCustomGps then
			mBadge.Text = "GPS ATIVO"
			mBadge.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
			mAccent.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
			mTitle.Text = tShort
			mDesc.Text = "Siga a rota azul no minimapa até o marcador"
			mDistChip.Text = distM .. "m"
			mRewardChip.Text = "WAYPOINT"
		else
			mBadge.Text = string.format("MISSÃO %d/%d", missionIdx, #OsascoData.Missions)
			mBadge.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
			mAccent.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
			mTitle.Text = m.title
			mDesc.Text = tText
			mDistChip.Text = distM .. "m"
			mRewardChip.Text = "+R$ " .. m.reward
		end

		-- Speedometer & FOV boost
		local seat = hum.SeatPart
		if seat and seat:IsA("VehicleSeat") then
			local car = seat.Parent
			local chassis = car and car:FindFirstChild("Chassis")
			local kmh = chassis and (chassis:GetAttribute("SpeedKmh") or 0) or 0
			local maxKmh = 180
			speedCard.Visible = true
			spdVal.Text = tostring(kmh)
			local drifting = chassis and (chassis:GetAttribute("Drifting") == true) or false
			local gear = kmh == 0 and "N" or ("M" .. math.clamp(math.ceil(kmh / 32), 1, 5))
			spdUnit.Text = drifting and "DRIFT!" or ("KM/H • " .. gear)
			spdUnit.TextColor3 = drifting and Color3.fromRGB(251, 191, 36) or Color3.fromRGB(56, 189, 248)
			spdBarFill.BackgroundColor3 = drifting and Color3.fromRGB(251, 191, 36) or Color3.fromRGB(56, 189, 248)
			if engineSound then
				engineSound.Volume = 0.18 + math.clamp(kmh / 95, 0, 1) * 0.22
				engineSound.PlaybackSpeed = 0.72 + math.clamp(kmh / 95, 0, 1) * 1.05
			end
			if driftSound then
				local targetDriftVol = drifting and 0.32 or 0
				driftSound.Volume += (targetDriftVol - driftSound.Volume) * 0.25
			end
			spdBarFill.Size = UDim2.new(math.clamp(kmh / maxKmh, 0, 1), 0, 1, 0)
			vehNameLbl.Text = car and (car:GetAttribute("DisplayName") or car.Name) or "Veículo"
			targetFovNow = 70 + math.clamp(kmh / 120, 0, 1) * 10
		else
			speedCard.Visible = false
			if engineSound then engineSound.Volume = 0 end
			if driftSound then driftSound.Volume = 0 end
			targetFovNow = 70
		end

		-- Landmark discovery
		for _, lm in ipairs(OsascoData.Landmarks) do
			if not state.discovered[lm.id] then
				if (px - lm.x)^2 + (pz - lm.z)^2 < 110*110 then
					state.discovered[lm.id] = true
					MissionEvent:FireServer("discover", lm.id)
				end
			end
		end

		-- Mission arrival
		if math.sqrt(tdx * tdx + tdz * tdz) <= tRad then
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
