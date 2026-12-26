local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local plr = Players.LocalPlayer
local OsascoData = require(ReplicatedStorage:WaitForChild("OsascoData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MissionEvent = Remotes:WaitForChild("MissionEvent")
local SpawnCarEvent = Remotes:WaitForChild("SpawnCar")
local HornEvent = Remotes:WaitForChild("HornEvent")
local Inputs = ReplicatedStorage:WaitForChild("OsascoInputs")
local actCam = Inputs:WaitForChild("ToggleCamera")
local actHorn = Inputs:WaitForChild("Horn")

local state = {activeMission = "dogao_estacao", stepIndex = 1, completedCount = 0, discovered = {}}
local firstPerson = false

local gui = Instance.new("ScreenGui")
gui.Name = "GTAOsascoHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = plr:WaitForChild("PlayerGui")

local function panel(parent, pos, size, anchor)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
	f.BackgroundTransparency = 0.24
	f.BorderSizePixel = 0
	f.Position = pos f.Size = size f.AnchorPoint = anchor or Vector2.zero
	f.Parent = parent
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)
	local s = Instance.new("UIStroke", f)
	s.Color = Color3.new(1, 1, 1) s.Transparency = 0.8 s.Thickness = 1
	return f
end

local function label(parent, pos, size, txt, font, sz, col, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = pos l.Size = size l.Font = font l.TextSize = sz l.Text = txt l.TextColor3 = col
	l.TextXAlignment = align or Enum.TextXAlignment.Left l.TextWrapped = true
	l.Parent = parent
	return l
end

local mCard = panel(gui, UDim2.fromOffset(16, 48), UDim2.fromOffset(258, 136))
label(mCard, UDim2.fromOffset(14, 10), UDim2.fromOffset(190, 14), "ROBLOX EDITION • MISSÃO", Enum.Font.GothamBlack, 10, Color3.fromRGB(245, 158, 11))
local mProg = label(mCard, UDim2.new(1, -56, 0, 10), UDim2.fromOffset(42, 14), "0/4", Enum.Font.Code, 11, Color3.fromRGB(203, 213, 225), Enum.TextXAlignment.Right)
local mTitle = label(mCard, UDim2.fromOffset(14, 26), UDim2.new(1, -28, 0, 20), "Dogão da Estação", Enum.Font.GothamBold, 15, Color3.new(1, 1, 1))
local mStory = label(mCard, UDim2.fromOffset(14, 48), UDim2.new(1, -28, 0, 34), "", Enum.Font.Gotham, 11, Color3.fromRGB(226, 232, 240))
local mDist = label(mCard, UDim2.fromOffset(14, 86), UDim2.new(1, -28, 0, 16), "Dogão • -- m", Enum.Font.Code, 11, Color3.fromRGB(125, 211, 252))

local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(1, -28, 0, 24)
spawnBtn.Position = UDim2.fromOffset(14, 104)
spawnBtn.BackgroundColor3 = Color3.fromRGB(14, 165, 233)
spawnBtn.TextColor3 = Color3.new(1, 1, 1)
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextSize = 11
spawnBtn.Text = "Chamar Carro Aqui"
spawnBtn.Parent = mCard
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 8)
spawnBtn.Activated:Connect(function() SpawnCarEvent:FireServer() end)

local sCard = panel(gui, UDim2.new(1, -16, 0, 48), UDim2.fromOffset(196, 40), Vector2.new(1, 0))
local clockLbl = label(sCard, UDim2.fromOffset(14, 0), UDim2.fromOffset(64, 40), "16:36", Enum.Font.Code, 15, Color3.new(1, 1, 1))
local moneyLbl = label(sCard, UDim2.fromOffset(82, 0), UDim2.new(1, -96, 0, 40), "R$ 250", Enum.Font.Code, 15, Color3.fromRGB(74, 222, 128), Enum.TextXAlignment.Right)

local spdCard = panel(gui, UDim2.new(1, -16, 0, 96), UDim2.fromOffset(108, 38), Vector2.new(1, 0))
spdCard.Visible = false
local spdLbl = label(spdCard, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), "0 km/h", Enum.Font.Code, 16, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)

local mmFrame = Instance.new("Frame")
mmFrame.Size = UDim2.fromOffset(132, 132)
mmFrame.Position = UDim2.new(0, 16, 1, -72)
mmFrame.AnchorPoint = Vector2.new(0, 1)
mmFrame.BackgroundColor3 = Color3.fromRGB(232, 226, 214)
mmFrame.ClipsDescendants = true
mmFrame.Parent = gui
Instance.new("UICorner", mmFrame).CornerRadius = UDim.new(0.5, 0)
local mmStroke = Instance.new("UIStroke", mmFrame) mmStroke.Color = Color3.new(1, 1, 1) mmStroke.Thickness = 3

local mmDots = Instance.new("Frame") mmDots.Size = UDim2.fromScale(1, 1) mmDots.BackgroundTransparency = 1 mmDots.Parent = mmFrame
local pArrow = Instance.new("Frame")
pArrow.Size = UDim2.fromOffset(10, 10) pArrow.Position = UDim2.fromScale(0.5, 0.5) pArrow.AnchorPoint = Vector2.new(0.5, 0.5)
pArrow.BackgroundColor3 = Color3.fromRGB(15, 23, 42) pArrow.ZIndex = 5 pArrow.Parent = mmFrame
Instance.new("UICorner", pArrow).CornerRadius = UDim.new(0.5, 0)
local paS = Instance.new("UIStroke", pArrow) paS.Color = Color3.new(1, 1, 1) paS.Thickness = 1.8

local stCard = panel(gui, UDim2.new(0, 16, 1, -18), UDim2.fromOffset(214, 44), Vector2.new(0, 1))
local stName = label(stCard, UDim2.fromOffset(12, 5), UDim2.new(1, -24, 0, 18), "Largo de Osasco", Enum.Font.GothamBold, 12, Color3.new(1, 1, 1))
local stNb = label(stCard, UDim2.fromOffset(12, 23), UDim2.new(1, -24, 0, 15), "Centro • Osasco", Enum.Font.GothamSemibold, 10, Color3.fromRGB(125, 211, 252))

local camBtn = Instance.new("TextButton")
camBtn.Size = UDim2.fromOffset(118, 36)
camBtn.Position = UDim2.new(1, -16, 1, -22)
camBtn.AnchorPoint = Vector2.new(1, 1)
camBtn.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
camBtn.BackgroundTransparency = 0.24
camBtn.TextColor3 = Color3.new(1, 1, 1)
camBtn.Font = Enum.Font.GothamBold
camBtn.TextSize = 12
camBtn.Text = "[V] 3ª Pessoa"
camBtn.Parent = gui
Instance.new("UICorner", camBtn).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", camBtn).Color = Color3.fromRGB(148, 163, 184)

local function updatePrompts()
	local pref = UserInputService.PreferredInput
	if pref == Enum.PreferredInput.Touch or pref == Enum.PreferredInput.Gamepad then
		camBtn.Text = firstPerson and "1ª Pessoa" or "3ª Pessoa"
	else
		camBtn.Text = firstPerson and "[V] 1ª Pessoa" or "[V] 3ª Pessoa"
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePrompts)

local function toggleCamera()
	firstPerson = not firstPerson
	plr.CameraMode = firstPerson and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
	updatePrompts()
end
camBtn.Activated:Connect(toggleCamera)
actCam.Pressed:Connect(toggleCamera)
actHorn.Pressed:Connect(function() HornEvent:FireServer() end)
updatePrompts()

local toast = panel(gui, UDim2.new(0.5, 0, 0, 64), UDim2.fromOffset(300, 38), Vector2.new(0.5, 0))
toast.Visible = false
local toastLbl = label(toast, UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0), "", Enum.Font.GothamBold, 13, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
local toastToken = 0
local function showToast(msg)
	toastToken += 1 local my = toastToken toastLbl.Text = msg toast.Visible = true
	task.delay(3.2, function() if my == toastToken then toast.Visible = false end end)
end

local beacon = Instance.new("Part")
beacon.Name = "MissionBeacon" beacon.Anchored = true beacon.CanCollide = false
beacon.Shape = Enum.PartType.Cylinder beacon.Size = Vector3.new(75, 10, 10)
beacon.Material = Enum.Material.Neon beacon.Transparency = 0.72 beacon.Color = Color3.fromRGB(245, 158, 11)
beacon.Parent = Workspace:WaitForChild("OsascoWorld"):WaitForChild("MissionLocal")

local bb = Instance.new("BillboardGui")
bb.Size = UDim2.fromOffset(132, 34) bb.StudsOffset = Vector3.new(0, 16, 0) bb.AlwaysOnTop = true bb.Parent = beacon
local bbLbl = Instance.new("TextLabel")
bbLbl.Size = UDim2.fromScale(1, 1) bbLbl.BackgroundColor3 = Color3.fromRGB(15, 23, 42) bbLbl.BackgroundTransparency = 0.18
bbLbl.Font = Enum.Font.GothamBold bbLbl.TextSize = 12 bbLbl.TextColor3 = Color3.fromRGB(253, 230, 138) bbLbl.Parent = bb
Instance.new("UICorner", bbLbl).CornerRadius = UDim.new(1, 0)

local lmDots = {}
for _, lm in ipairs(OsascoData.Landmarks) do
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(8, 8) dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = Color3.fromRGB(lm.r, lm.g, lm.b) dot.ZIndex = 3 dot.Parent = mmDots
	Instance.new("UICorner", dot).CornerRadius = UDim.new(0.5, 0)
	local s = Instance.new("UIStroke", dot) s.Color = Color3.new(1, 1, 1) s.Thickness = 1
	lmDots[lm.id] = {dot = dot, lm = lm}
end

local function getActiveStep()
	if not state.activeMission then return nil, nil, nil end
	for _, m in ipairs(OsascoData.Missions) do
		if m.id == state.activeMission and m.steps[state.stepIndex] then
			local st = m.steps[state.stepIndex]
			local lm = OsascoData.GetLandmark(st.landmark)
			return m, st, Vector3.new(lm.x + st.ox, 0, lm.z + st.oz)
		end
	end
	return nil, nil, nil
end

MissionEvent.OnClientEvent:Connect(function(payload)
	state.activeMission = payload.activeMission
	state.stepIndex = payload.stepIndex or 1
	state.completedCount = payload.completedCount or 0
	state.discovered = payload.discovered or {}
	if payload.toast then showToast(payload.toast) end
end)
MissionEvent:FireServer("sync")

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt if acc < 0.05 then return end acc = 0
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local px, pz = hrp.Position.X, hrp.Position.Z
	clockLbl.Text = string.format("%02d:%02d", math.floor(Lighting.ClockTime), math.floor((Lighting.ClockTime % 1) * 60))
	local ls = plr:FindFirstChild("leaderstats")
	if ls and ls:FindFirstChild("Dinheiro") then moneyLbl.Text = "R$ " .. tostring(ls.Dinheiro.Value) end

	local hum = plr.Character:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat and seat:IsA("VehicleSeat") and seat.Parent and seat.Parent.PrimaryPart then
		spdCard.Visible = true
		spdLbl.Text = tostring(seat.Parent.PrimaryPart:GetAttribute("SpeedKmh") or 0) .. " km/h"
	else
		spdCard.Visible = false
	end

	local sn, nb = OsascoData.GetNearestStreet(px, pz)
	stName.Text = sn stNb.Text = nb .. " • Osasco"

	local mDef, st, pos = getActiveStep()
	mProg.Text = tostring(state.completedCount) .. "/4"
	if mDef and st and pos then
		local distM = math.floor(math.sqrt((px - pos.X)^2 + (pz - pos.Z)^2) / OsascoData.SCALE)
		mTitle.Text = mDef.title mStory.Text = st.text mDist.Text = st.short .. " • " .. distM .. " m  |  R$ " .. mDef.reward
		beacon.Transparency = 0.72
		beacon.Color = st.kind == "pickup" and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(16, 185, 129)
		beacon.CFrame = CFrame.new(pos.X, 37.5, pos.Z) * CFrame.Angles(0, 0, math.pi * 0.5)
		bbLbl.Text = st.short .. " • " .. distM .. " m" bb.Enabled = true
	else
		mTitle.Text = "Modo Livre" mStory.Text = "Explore o mapa real de Osasco com seus amigos!" mDist.Text = "Locais: " .. #state.discovered .. "/7"
		beacon.Transparency = 1 bb.Enabled = false
	end

	local scale = 60 / 1200
	for _, info in pairs(lmDots) do
		local dx, dz = (info.lm.x - px) * scale, (info.lm.z - pz) * scale
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 54 then dx, dz = dx / d * 54, dz / d * 54 end
		info.dot.Position = UDim2.new(0.5, dx, 0.5, dz)
	end
end)
