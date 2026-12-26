-- OsascoServer (Full HD GTA Osasco RP)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")

local OsascoData = require(ReplicatedStorage:WaitForChild("OsascoData"))
local AssetTemplates = ServerStorage:WaitForChild("AssetTemplates")
local VehTemplates = AssetTemplates:WaitForChild("Vehicles")
local OsascoWorld = workspace:WaitForChild("OsascoWorld")
local VehiclesFolder = OsascoWorld:FindFirstChild("Vehicles") or Instance.new("Folder", OsascoWorld)
VehiclesFolder.Name = "Vehicles"
local NPCFolder = OsascoWorld:FindFirstChild("NPCs") or Instance.new("Folder", OsascoWorld)
NPCFolder.Name = "NPCs"
local TrafficFolder = OsascoWorld:FindFirstChild("Traffic") or Instance.new("Folder", OsascoWorld)
TrafficFolder.Name = "Traffic"

-- Ensure Remotes
local Remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder", ReplicatedStorage)
Remotes.Name = "Remotes"
local function getRemote(name)
	local r = Remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = Remotes
	end
	return r
end
local MissionEvent = getRemote("MissionEvent")
local SpawnCarEvent = getRemote("SpawnCar")
local HornEvent = getRemote("HornEvent")
local RPAction = getRemote("RPAction")
local NotifyEvent = getRemote("Notify")

local function notify(player, title, text, kind)
	if player and player.Parent then
		NotifyEvent:FireClient(player, title, text, kind or "info")
	end
end

-- Safe DataStore
local store = nil
pcall(function() store = DataStoreService:GetDataStore("GTAOsascoRP_v2") end)

local playerData = {}
local playerCars = {}

local function getCatalogEntry(tplName)
	for _, c in ipairs(OsascoData.VehiclesCatalog) do
		if c.id == tplName then return c end
	end
	return OsascoData.VehiclesCatalog[1]
end

local function getJobEntry(jobId)
	for _, j in ipairs(OsascoData.Jobs) do
		if j.id == jobId then return j end
	end
	return OsascoData.Jobs[1]
end

local function isOwned(data, carId)
	local entry = getCatalogEntry(carId)
	if entry.price == 0 then
		if entry.role == "Cidadão" then return true end
		return data.job == entry.role
	end
	return data.ownedCars[carId] == true
end

local lastMissionTime = {}
local lastClockChange = -999
local MISSION_JOB_BONUS = {
	dogao_estacao = {["Cidadão"] = true, ["Motorista"] = true},
	encomenda_calcadao = {["Entregador"] = true},
	entrega_autonomistas = {["Entregador"] = true},
	corrida_shopping = {["Taxista"] = true},
	patrulha_centro = {["GCM"] = true},
	rota_empresarial = {["Empresário"] = true},
}

local function savePlayer(player)
	local data = playerData[player]
	if not data or not store then return end
	local ownedList = {}
	for k, v in pairs(data.ownedCars) do
		if v then table.insert(ownedList, k) end
	end
	local discList = {}
	for k, v in pairs(data.discovered) do
		if v then table.insert(discList, k) end
	end
	pcall(function()
		store:SetAsync("p_" .. player.UserId, {
			money = data.money,
			job = data.job,
			missions = data.missions,
			ownedCars = ownedList,
			discovered = discList,
		})
	end)
end

-- Overhead RP Nametag
local function applyNametag(player, char)
	local head = char:WaitForChild("Head", 5)
	if not head then return end
	local old = head:FindFirstChild("RPNametag")
	if old then old:Destroy() end
	local data = playerData[player]
	local job = getJobEntry(data and data.job or "Cidadão")

	local bb = Instance.new("BillboardGui")
	bb.Name = "RPNametag"
	bb.Size = UDim2.new(0, 180, 0, 44)
	bb.StudsOffset = Vector3.new(0, 2.7, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 85
	bb.Parent = head

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, 0, 0.54, 0)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = player.DisplayName
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 15
	nameLbl.TextColor3 = Color3.new(1, 1, 1)
	nameLbl.TextStrokeTransparency = 0.35
	nameLbl.Parent = bb

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0.84, 0, 0.42, 0)
	badge.Position = UDim2.new(0.08, 0, 0.54, 0)
	badge.BackgroundColor3 = Color3.fromRGB(job.color[1], job.color[2], job.color[3])
	badge.BackgroundTransparency = 0.15
	badge.Text = job.id
	badge.Font = Enum.Font.GothamBlack
	badge.TextSize = 11
	badge.TextColor3 = Color3.fromRGB(15, 23, 42)
	badge.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = badge
end

local function syncStats(player)
	local data = playerData[player]
	if not data then return end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		if ls:FindFirstChild("Dinheiro") then ls.Dinheiro.Value = data.money end
		if ls:FindFirstChild("Profissão") then ls["Profissão"].Value = data.job end
		if ls:FindFirstChild("Missões") then ls["Missões"].Value = data.missions end
	end
	if player.Character then applyNametag(player, player.Character) end
	local ownedList = {}
	for _, c in ipairs(OsascoData.VehiclesCatalog) do
		if isOwned(data, c.id) then table.insert(ownedList, c.id) end
	end
	RPAction:FireClient(player, "stateSync", {
		money = data.money,
		job = data.job,
		missions = data.missions,
		ownedCars = ownedList,
		discovered = data.discovered,
	})
end

-- Helper: clone visual template anchored or welded
local function getTemplateDims(tplName)
	local tpl = VehTemplates:FindFirstChild(tplName)
	if not tpl then return Vector3.new(6.8, 5.4, 15.2) end
	local minX, maxX, minY, maxY, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	for _, d in ipairs(tpl:GetDescendants()) do
		if d:IsA("BasePart") then
			minX = math.min(minX, d.Position.X - d.Size.X/2)
			maxX = math.max(maxX, d.Position.X + d.Size.X/2)
			minY = math.min(minY, d.Position.Y - d.Size.Y/2)
			maxY = math.max(maxY, d.Position.Y + d.Size.Y/2)
			minZ = math.min(minZ, d.Position.Z - d.Size.Z/2)
			maxZ = math.max(maxZ, d.Position.Z + d.Size.Z/2)
		end
	end
	return Vector3.new(math.max(4, maxX-minX), math.max(3, maxY-minY), math.max(10, maxZ-minZ))
end

-- Spawn Full HD Drivable Vehicle
local activeVehicles = {}
local nightLightsList = {}

local function spawnDrivableVehicle(tplName, x, z, yawRad, ownerPlayer)
	local tpl = VehTemplates:FindFirstChild(tplName)
	if not tpl then tpl = VehTemplates:FindFirstChild("VW_Gol") end
	if not tpl then return nil end

	local cat = getCatalogEntry(tplName)
	local dims = getTemplateDims(tpl.Name)
	local isBus = (tpl.Name == "Onibus_Osasco")
	local isGCM = (tpl.Name == "Viatura_GCM")

	local car = Instance.new("Model")
	car.Name = tpl.Name
	car:SetAttribute("VehicleId", tpl.Name)
	car:SetAttribute("DisplayName", cat.name)
	car:SetAttribute("OwnerUserId", ownerPlayer and ownerPlayer.UserId or 0)
	car:SetAttribute("SirenOn", false)

	local chassisH = isBus and 4.2 or 2.6
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(math.clamp(dims.X * 0.78, 4.8, 9.0), chassisH, math.clamp(dims.Z * 0.80, 10.5, 27.5))
	chassis.Transparency = 1
	chassis.CanCollide = true
	chassis.Anchored = false
	chassis.CustomPhysicalProperties = PhysicalProperties.new(isBus and 4.5 or 2.2, 0.0, 0.0, 100, 100)
	local spawnCF = CFrame.new(x, chassisH / 2 + 0.5, z) * CFrame.Angles(0, yawRad, 0)
	chassis.CFrame = spawnCF
	chassis.Parent = car
	car.PrimaryPart = chassis

	-- Visual Full HD mesh welded to chassis
	local visual = tpl:Clone()
	visual.Name = "BodyMesh"
	-- Templates have WorldPivot at bottom-center facing -Z!
	visual:PivotTo(spawnCF * CFrame.new(0, -chassisH / 2 + 0.26, 0))
	for _, d in ipairs(visual:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = chassis
			w.Part1 = d
			w.Parent = d
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	visual.Parent = car

	-- VehicleSeat inside cabin
	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriveSeat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.MaxSpeed = cat.maxSpeed
	seat.Torque = 0
	seat.TurnSpeed = 0
	seat.HeadsUpDisplay = false
	seat.CFrame = spawnCF * CFrame.new(isBus and -2.2 or -1.4, isBus and 2.5 or 0.9, isBus and -dims.Z * 0.32 or -0.5)
	seat.Parent = car
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	-- Physics movers for silky GTA driving without flipping
	local att = Instance.new("Attachment")
	att.Parent = chassis
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	lv.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	lv.MaxForce = isBus and 240000 or 120000
	lv.PlaneVelocity = Vector2.zero
	lv.Parent = chassis

	local ao = Instance.new("AlignOrientation")
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.MaxTorque = 180000
	ao.Responsiveness = 18
	ao.CFrame = spawnCF
	ao.Parent = chassis

	-- Headlights & Taillights
	local headZ = -dims.Z * 0.48
	local tailZ = dims.Z * 0.48
	local lightX = dims.X * 0.32
	local headLights = {}
	for _, side in ipairs({-1, 1}) do
		local hl = Instance.new("Part")
		hl.Size = Vector3.new(0.8, 0.45, 0.25)
		hl.Material = Enum.Material.Neon
		hl.Color = Color3.fromRGB(255, 248, 210)
		hl.Transparency = 1
		hl.CanCollide = false; hl.Massless = true
		hl.CFrame = spawnCF * CFrame.new(side * lightX, 0.2, headZ)
		hl.Parent = car
		local wh = Instance.new("WeldConstraint"); wh.Part0 = chassis; wh.Part1 = hl; wh.Parent = hl
		local sp = Instance.new("SpotLight")
		sp.Angle = 55; sp.Range = 52; sp.Brightness = 1.6
		sp.Color = Color3.fromRGB(255, 242, 200)
		sp.Face = Enum.NormalId.Front
		sp.Enabled = false
		sp.Parent = hl
		table.insert(headLights, sp)
		table.insert(nightLightsList, sp)
	end
	local brakeLamps = {}
	for _, side in ipairs({-1, 1}) do
		local tl = Instance.new("Part")
		tl.Size = Vector3.new(0.9, 0.42, 0.25)
		tl.Material = Enum.Material.Neon
		tl.Color = Color3.fromRGB(160, 20, 20)
		tl.CanCollide = false; tl.Massless = true
		tl.Transparency = 1; tl.CFrame = spawnCF * CFrame.new(side * lightX, 0.85, tailZ - 0.15)
		tl.Parent = car
		local wt = Instance.new("WeldConstraint"); wt.Part0 = chassis; wt.Part1 = tl; wt.Parent = tl
		table.insert(brakeLamps, tl)
	end

	-- GCM Police Siren lightbars
	local sirenL, sirenR
	if isGCM then
		sirenL = Instance.new("Part")
		sirenL.Size = Vector3.new(1.2, 0.45, 0.65); sirenL.Material = Enum.Material.Neon
		sirenL.Color = Color3.fromRGB(239, 68, 68); sirenL.CanCollide = false; sirenL.Massless = true
		sirenL.CFrame = spawnCF * CFrame.new(-0.9, dims.Y - chassisH/2 + 0.2, -0.4)
		sirenL.Parent = car
		local wl = Instance.new("WeldConstraint"); wl.Part0 = chassis; wl.Part1 = sirenL; wl.Parent = sirenL
		local plL = Instance.new("PointLight"); plL.Color = sirenL.Color; plL.Range = 36; plL.Brightness = 0; plL.Parent = sirenL

		sirenR = Instance.new("Part")
		sirenR.Size = Vector3.new(1.2, 0.45, 0.65); sirenR.Material = Enum.Material.Neon
		sirenR.Color = Color3.fromRGB(59, 130, 246); sirenR.CanCollide = false; sirenR.Massless = true
		sirenR.CFrame = spawnCF * CFrame.new(0.9, dims.Y - chassisH/2 + 0.2, -0.4)
		sirenR.Parent = car
		local wr = Instance.new("WeldConstraint"); wr.Part0 = chassis; wr.Part1 = sirenR; wr.Parent = sirenR
		local plR = Instance.new("PointLight"); plR.Color = sirenR.Color; plR.Range = 36; plR.Brightness = 0; plR.Parent = sirenR
	end

	-- 3D Car Horn Sound (verified Creator Store SFX)
	local hornEmitter = Instance.new("Sound")
	hornEmitter.Name = "HornSound"
	hornEmitter.SoundId = "rbxassetid://127513531122725"
	hornEmitter.Volume = 0.70
	hornEmitter.RollOffMaxDistance = 140
	hornEmitter.Parent = chassis

	-- 3D GCM Police Siren Loop
	local sirenSound = nil
	if isGCM then
		sirenSound = Instance.new("Sound")
		sirenSound.Name = "SirenSound"
		sirenSound.SoundId = "rbxassetid://9117810961"
		sirenSound.Looped = true
		sirenSound.Volume = 0.55
		sirenSound.RollOffMaxDistance = 180
		sirenSound.Parent = chassis
	end

	-- ProximityPrompt to enter
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Dirigir"
	prompt.ObjectText = cat.name
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat
	prompt.Triggered:Connect(function(plr)
		if seat.Occupant then return end
		local ch = plr.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then seat:Sit(hum) end
	end)
	local lastOccupant = nil
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if seat.Occupant then
			lastOccupant = seat.Occupant
		elseif lastOccupant and lastOccupant.Parent then
			local hrp = lastOccupant.Parent:FindFirstChild("HumanoidRootPart")
			if hrp then
				task.defer(function()
					if hrp and hrp.Parent and chassis and chassis.Parent then
						hrp.CFrame = chassis.CFrame * CFrame.new(-5.8, 2.2, 0)
					end
				end)
			end
			lastOccupant = nil
		end
	end)

	car.Parent = VehiclesFolder
	local rec = {
		model = car,
		chassis = chassis,
		seat = seat,
		lv = lv,
		ao = ao,
		yaw = yawRad,
		speed = 0,
		roll = 0,
		pitch = 0,
		maxSpeed = cat.maxSpeed,
		accel = cat.accel,
		brakeLamps = brakeLamps,
		headLights = headLights,
		sirenL = sirenL,
		sirenR = sirenR,
		sirenSound = sirenSound,
		horn = hornEmitter,
		prompt = prompt,
	}
	table.insert(activeVehicles, rec)
	return rec
end

-- Initial street-parked vehicles
for _, sp in ipairs(OsascoData.VehicleSpawns) do
	spawnDrivableVehicle(sp.tpl, sp.x, sp.z, sp.rot, nil)
end

-- Dogao de Osasco consumable Tool + Trigger Prompt
local function giveDogaoTool(player)
	local tool = Instance.new("Tool")
	tool.Name = "Dogão de Osasco"
	tool.ToolTip = "Clique para comer (+Vida & Stamina)"
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.7, 0.55, 1.5)
	handle.Color = Color3.fromRGB(217, 155, 78)
	handle.Material = Enum.Material.SmoothPlastic
	handle.Parent = tool
	local sals = Instance.new("Part")
	sals.Size = Vector3.new(0.4, 0.35, 1.4); sals.Color = Color3.fromRGB(185, 42, 42)
	sals.CanCollide = false; sals.Massless = true
	sals.CFrame = handle.CFrame * CFrame.new(0, 0.25, 0); sals.Parent = tool
	local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = sals; w.Parent = sals
	tool.Activated:Connect(function()
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Health = math.min(hum.MaxHealth, hum.Health + 45)
			notify(player, "Dogão Completo!", "Purê, batata palha e +45 de vida!", "success")
		end
		tool:Destroy()
	end)
	tool.Parent = player.Backpack
end

local largoLM = OsascoWorld:FindFirstChild("Landmarks") and OsascoWorld.Landmarks:FindFirstChild("LargoDeOsasco")
local dogTrigger = largoLM and largoLM:FindFirstChild("DogaoTrigger")
if dogTrigger then
	local dp = dogTrigger:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt", dogTrigger)
	dp.ActionText = "Comprar Dogão (R$ 15)"
	dp.ObjectText = "Barraca do Dogão de Osasco"
	dp.KeyboardKeyCode = Enum.KeyCode.F
	dp.MaxActivationDistance = 16
	dp.RequiresLineOfSight = false
	dp.Triggered:Connect(function(plr)
		local data = playerData[plr]
		if not data then return end
		if data.money < 15 then
			notify(plr, "Sem dinheiro", "Você precisa de R$ 15 para o Dogão.", "warn")
			return
		end
		data.money -= 15
		giveDogaoTool(plr)
		syncStats(plr)
		notify(plr, "Dogão Comprado!", "Equipe na mochila e clique para comer.", "success")
	end)
end

-- Traffic Lights Cycle (24 real signals)
local signalModels = {}
local tlFolder = OsascoWorld:FindFirstChild("Roads") and OsascoWorld.Roads:FindFirstChild("TrafficLights")
if tlFolder then
	for _, m in ipairs(tlFolder:GetChildren()) do
		local r, y, g
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				local nm = d.Name:lower()
				if nm:find("red") then r = d elseif nm:find("yel") or nm:find("amb") then y = d elseif nm:find("grn") or nm:find("gre") then g = d end
			end
		end
		table.insert(signalModels, {model = m, pos = m:GetPivot().Position, axis = m:GetAttribute("Axis") or "NS", red = r, yel = y, grn = g})
	end
end

local trafficPhase = 1 -- 1=NS Green, 2=NS Yel, 3=EW Green, 4=EW Yel
local trafficTimer = 0
local function updateSignals()
	for _, s in ipairs(signalModels) do
		local isNS = (s.axis == "NS")
		local st = "red"
		if isNS then
			if trafficPhase == 1 then st = "green" elseif trafficPhase == 2 then st = "yellow" end
		else
			if trafficPhase == 3 then st = "green" elseif trafficPhase == 4 then st = "yellow" end
		end
		s.state = st
		if s.red then s.red.Transparency = st == "red" and 0 or 0.72 end
		if s.yel then s.yel.Transparency = st == "yellow" and 0 or 0.72 end
		if s.grn then s.grn.Transparency = st == "green" and 0 or 0.72 end
	end
end
updateSignals()

-- Collect street lights & night windows for dynamic Day/Night cycle
local streetLights = {}
local nightWindows = {}
for _, d in ipairs(OsascoWorld:GetDescendants()) do
	if d:IsA("Light") then
		table.insert(streetLights, d)
	elseif d:IsA("BasePart") and d:GetAttribute("NightWindow") then
		table.insert(nightWindows, d)
	end
end
local nightState = nil
local function applyNightLights(isNight)
	if nightState == isNight then return end
	nightState = isNight
	for _, l in ipairs(nightLightsList) do
		if l and l.Parent then l.Enabled = isNight end
	end
	for _, w in ipairs(nightWindows) do
		if w and w.Parent then
			if isNight then
				w.Material = Enum.Material.Neon
				w.Color = Color3.fromRGB(255, 224, 152)
			else
				w.Material = Enum.Material.Glass
				w.Material = Enum.Material.SmoothPlastic; w.Color = Color3.fromRGB(44, 52, 64)
			end
		end
	end
end

-- 32 Animated R15 Pedestrians (zero physics lag, smooth sidewalk loops)
local pedSkins = {
	Color3.fromRGB(235, 194, 162),
	Color3.fromRGB(198, 134, 92),
	Color3.fromRGB(141, 85, 56),
	Color3.fromRGB(246, 214, 186),
	Color3.fromRGB(108, 66, 44),
}
local pedShirts = {
	Color3.fromRGB(37, 99, 235), Color3.fromRGB(220, 38, 38), Color3.fromRGB(16, 185, 129),
	Color3.fromRGB(245, 158, 11), Color3.fromRGB(241, 245, 249), Color3.fromRGB(124, 58, 237),
	Color3.fromRGB(236, 72, 153), Color3.fromRGB(15, 23, 42),
}
local pedPants = {
	Color3.fromRGB(30, 58, 138), Color3.fromRGB(30, 41, 59), Color3.fromRGB(71, 85, 105), Color3.fromRGB(92, 64, 51),
}

local extraPaths = {
	{{-34, 24}, {34, 24}, {34, -26}, {-34, -26}},
	{{-120, 210}, {-195, 355}, {-275, 505}, {-355, 660}},
	{{-180, 330}, {-255, 470}, {-335, 620}, {-415, 770}},
	{{240, 3312}, {420, 3372}, {600, 3425}},
}
local allPedPaths = {}
for _, p in ipairs(OsascoData.PedestrianPaths) do table.insert(allPedPaths, p) end
for _, p in ipairs(extraPaths) do table.insert(allPedPaths, p) end

local peds = {}
task.spawn(function()
	for i = 1, 32 do
		local path = allPedPaths[((i - 1) % #allPedPaths) + 1]
		local startIdx = ((i - 1) % #path) + 1
		local nextIdx = (startIdx % #path) + 1
		local pA = path[startIdx]
		local ox = ((i % 3) - 1) * 4.2
		local oz = (((i + 1) % 3) - 1) * 3.8

		local desc = Instance.new("HumanoidDescription")
		local sk = pedSkins[((i - 1) % #pedSkins) + 1]
		local sh = pedShirts[((i - 1) % #pedShirts) + 1]
		local pn = pedPants[((i - 1) % #pedPants) + 1]
		desc.HeadColor = sk; desc.LeftArmColor = sk; desc.RightArmColor = sk
		desc.TorsoColor = sh; desc.LeftLegColor = pn; desc.RightLegColor = pn

		local ok, npc = pcall(function()
			return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
		end)
		if ok and npc then
			npc.Name = "Ped_" .. i
			local hrp = npc:FindFirstChild("HumanoidRootPart")
			local hum = npc:FindFirstChildOfClass("Humanoid")
			if hrp and hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				hrp.Anchored = true
				for _, d in ipairs(npc:GetDescendants()) do
					if d:IsA("BasePart") then d.CanCollide = false end
				end
				npc:PivotTo(CFrame.new(pA[1] + ox, 3.45, pA[2] + oz))
				npc.Parent = NPCFolder
				local headPart = npc:FindFirstChild("Head")
				if headPart then
					local hairColors = {Color3.fromRGB(30,24,20),Color3.fromRGB(72,46,28),Color3.fromRGB(16,16,18),Color3.fromRGB(145,104,56),Color3.fromRGB(29,78,216),Color3.fromRGB(185,28,28)}
					local hPart = Instance.new("Part")
					hPart.Name = "Hair"
					hPart.Size = Vector3.new(1.22, 0.36, 1.22)
					hPart.Color = hairColors[((i - 1) % #hairColors) + 1]
					hPart.Material = (i%3==0) and Enum.Material.Fabric or Enum.Material.SmoothPlastic
					hPart.CanCollide = false; hPart.Massless = true
					hPart.CFrame = headPart.CFrame * CFrame.new(0, 0.44, 0)
					hPart.Parent = npc
					local hw = Instance.new("WeldConstraint"); hw.Part0 = headPart; hw.Part1 = hPart; hw.Parent = hPart
				end
				-- Real R15 Walk animation
				local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://507777826"
				local okA, track = pcall(function() return animator:LoadAnimation(anim) end)
				if okA and track then
					track.Looped = true
					track:AdjustSpeed(0.85 + (i % 5) * 0.08)
					track:Play()
				end
				table.insert(peds, {
					model = npc, path = path, idx = nextIdx, dir = (i % 2 == 0) and 1 or -1,
					x = pA[1] + ox, z = pA[2] + oz, ox = ox, oz = oz,
					speed = 8.5 + (i % 4) * 1.4,
				})
			end
		end
		if i % 6 == 0 then task.wait() end
	end
end)

-- 42 Dynamic GTA-Style AI Traffic Cars on the Full 470-Node Real OSM Road Graph
local AI_TRAFFIC_COUNT = 42
local AI_LANE_OFFSET = 2.6
local AI_Y = 0.26
local AI_RECYCLE_MAX_DIST = 1650
local AI_RECYCLE_MIN_SPAWN = 420
local AI_RECYCLE_MAX_SPAWN = 1050
local AI_RECYCLE_ANY_PLR_MIN = 300
local AI_RECYCLE_CAR_GAP = 65

for _, old in ipairs(TrafficFolder:GetChildren()) do
	old:Destroy()
end

-- Build pedestrian-zone exclusion list (Calçadão slabs) so AI cars never enter Calçadão
local calcadaoZones = {}
local roadsFolder = OsascoWorld:FindFirstChild("Roads")
if roadsFolder then
	for _, d in ipairs(roadsFolder:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Calcadao" then
			table.insert(calcadaoZones, {
				cf = d.CFrame,
				hx = d.Size.X * 0.5 + 40,
				hz = d.Size.Z * 0.5 + 40,
			})
		end
	end
end

local function isInCalcadao(x, z)
	local p = Vector3.new(x, 0, z)
	for _, zc in ipairs(calcadaoZones) do
		local lp = zc.cf:PointToObjectSpace(p)
		if math.abs(lp.X) <= zc.hx and math.abs(lp.Z) <= zc.hz then
			return true
		end
	end
	return false
end

local graphNodes = OsascoData.GraphNodes or {}
local graphAdj = OsascoData.GraphAdj or {}
local function isInLargoPlaza(x, z)
	return (x * x + z * z) < (46 * 46)
end

local aiBlockList = {}
if OsascoWorld:FindFirstChild("Buildings") then table.insert(aiBlockList, OsascoWorld.Buildings) end
if OsascoWorld:FindFirstChild("Landmarks") then table.insert(aiBlockList, OsascoWorld.Landmarks) end
if OsascoWorld:FindFirstChild("Props") then table.insert(aiBlockList, OsascoWorld.Props) end
local aiStaticBlockParams = OverlapParams.new()
aiStaticBlockParams.FilterType = Enum.RaycastFilterType.Include
aiStaticBlockParams.FilterDescendantsInstances = aiBlockList

local function isEdgeBlocked(pA, pB, laneOff)
	local dx, dz = pB[1] - pA[1], pB[2] - pA[2]
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 2 then return false end
	local nx, nz = dx / len, dz / len
	local ox, oz = (-nz) * laneOff, nx * laneOff
	local mid = Vector3.new((pA[1] + pB[1]) * 0.5 + ox, 4.2, (pA[2] + pB[2]) * 0.5 + oz)
	local tgt = Vector3.new(pB[1] + ox, 4.2, pB[2] + oz)
	local cf = CFrame.lookAt(mid, tgt)
	local hits = workspace:GetPartBoundsInBox(cf, Vector3.new(9.5, 7.0, math.max(2, len - 4)), aiStaticBlockParams)
	for _, h in ipairs(hits) do
		if h.CanCollide then
			return true
		end
	end
	return false
end

local validNodeSet = {}
for idx, gn in ipairs(graphNodes) do
	if gn and not isInCalcadao(gn[1], gn[2]) and not isInLargoPlaza(gn[1], gn[2]) then
		validNodeSet[idx] = true
	end
end

local validAdj = {}
local validDriveNodes = {}
local blockedEdgeCount = 0
for idx in pairs(validNodeSet) do
	local nbrs = {}
	local rawNbrs = graphAdj[idx]
	if rawNbrs then
		for _, nb in ipairs(rawNbrs) do
			if validNodeSet[nb] then
				local pA = graphNodes[idx]
				local pB = graphNodes[nb]
				local mx, mz = (pA[1] + pB[1]) * 0.5, (pA[2] + pB[2]) * 0.5
				if not isInCalcadao(mx, mz) and not isInLargoPlaza(mx, mz) then
					if isEdgeBlocked(pA, pB, AI_LANE_OFFSET) then
						blockedEdgeCount += 1
					else
						table.insert(nbrs, nb)
					end
				end
			end
		end
	end
	if #nbrs > 0 then
		validAdj[idx] = nbrs
		table.insert(validDriveNodes, idx)
	end
end
print(string.format("[GTA Osasco RP] AI Graph filtered: %d valid nodes, %d blocked edges removed", #validDriveNodes, blockedEdgeCount))

-- Sort validDriveNodes by distance from Centro/Bela Vista/Autonomistas axis (0, 1200)
-- so initial cars densely populate visible downtown avenues first!
local sortedSpawnNodes = {}
for _, n in ipairs(validDriveNodes) do
	table.insert(sortedSpawnNodes, n)
end
table.sort(sortedSpawnNodes, function(a, b)
	local pA, pB = graphNodes[a], graphNodes[b]
	local dA = pA[1] * pA[1] + (pA[2] - 1200) * (pA[2] - 1200)
	local dB = pB[1] * pB[1] + (pB[2] - 1200) * (pB[2] - 1200)
	return dA < dB
end)

local function pickNextNode(prevNode, currNode)
	local nbrs = validAdj[currNode]
	if not nbrs or #nbrs == 0 then return prevNode end
	if #nbrs == 1 then return nbrs[1] end
	local choices = {}
	for _, nb in ipairs(nbrs) do
		if nb ~= prevNode then
			table.insert(choices, nb)
		end
	end
	if #choices == 0 then return nbrs[1] end
	if #choices == 1 then return choices[1] end
	local pPrev = graphNodes[prevNode]
	local pCurr = graphNodes[currNode]
	if not pPrev or not pCurr then
		return choices[math.random(1, #choices)]
	end
	local fx, fz = pCurr[1] - pPrev[1], pCurr[2] - pPrev[2]
	local fl = math.sqrt(fx * fx + fz * fz)
	if fl < 0.001 then
		return choices[math.random(1, #choices)]
	end
	fx, fz = fx / fl, fz / fl
	local totalW = 0
	local weights = {}
	for i, nb in ipairs(choices) do
		local pN = graphNodes[nb]
		local ex, ez = pN[1] - pCurr[1], pN[2] - pCurr[2]
		local el = math.sqrt(ex * ex + ez * ez)
		local dot = (el > 0.001) and ((ex / el) * fx + (ez / el) * fz) or 0
		local w = (dot > 0.2) and 4 or 1
		weights[i] = w
		totalW += w
	end
	local r = math.random() * totalW
	local acc = 0
	for i, nb in ipairs(choices) do
		acc += weights[i]
		if r <= acc then return nb end
	end
	return choices[#choices]
end

local function edgeTargetPos(fromIdx, toIdx, laneOff)
	local pA = graphNodes[fromIdx]
	local pB = graphNodes[toIdx]
	if not pA or not pB then return 0, 0, 0, -1 end
	local dx, dz = pB[1] - pA[1], pB[2] - pA[2]
	local dl = math.sqrt(dx * dx + dz * dz)
	if dl < 0.001 then return pB[1], pB[2], 0, -1 end
	local nx, nz = dx / dl, dz / dl
	-- Brazilian right-hand lane: forward (nx, nz) x up (0, 1, 0) = (-nz, nx)
	return pB[1] + (-nz) * laneOff, pB[2] + nx * laneOff, nx, nz
end

local trafficPool = {
	"VW_Gol","VW_Gol","Fiat_Palio","Fiat_Palio","Sedan_Taxi","Sedan_Taxi",
	"Fiat_Strada","Fiat_Strada","Sedan_Urbano","Sedan_Urbano","Onibus_Osasco","Viatura_GCM"
}
local aiCars = {}
local aiRecycleTimer = 0
local useGraphTraffic = #sortedSpawnNodes >= 4

if useGraphTraffic then
	local poolCount = #sortedSpawnNodes
	-- Focus initial 42 cars across the best-covered inner/central 160 nodes (evenly spaced)
	local span = math.min(poolCount, 160)
	local stepIdx = math.max(1, math.floor(span / AI_TRAFFIC_COUNT))
	for i = 1, AI_TRAFFIC_COUNT do
		local tplName = trafficPool[((i - 1) % #trafficPool) + 1]
		local tpl = VehTemplates:FindFirstChild(tplName)
		if tpl then
			local nIdx = (((i - 1) * stepIdx) % span) + 1
			local currNode = sortedSpawnNodes[nIdx]
			local nbrs = validAdj[currNode]
			local nextNode = nbrs[((i - 1) % #nbrs) + 1]
			local pA, pB = graphNodes[currNode], graphNodes[nextNode]
			local dx, dz = pB[1] - pA[1], pB[2] - pA[2]
			local dl = math.sqrt(dx * dx + dz * dz)
			local nx, nz = (dl > 0.001) and (dx / dl) or 0, (dl > 0.001) and (dz / dl) or -1
			local tLerp = 0.25 + ((i * 37) % 45) / 100
			local sx = pA[1] + dx * tLerp + (-nz) * AI_LANE_OFFSET
			local sz = pA[2] + dz * tLerp + nx * AI_LANE_OFFSET
			local yaw = math.atan2(-nx, -nz)

			local c = tpl:Clone()
			c.Name = "Traffic_" .. i
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("Script") or d:IsA("LocalScript") then
					d:Destroy()
				end
			end
			local _, bsz = c:GetBoundingBox()
			local hb = Instance.new("Part")
			hb.Name = "TrafficHitbox"
			hb.Size = Vector3.new(
				math.clamp(bsz.X * 0.86, 4.8, 10.2),
				math.clamp(bsz.Y * 0.82, 3.6, 11.0),
				math.clamp(bsz.Z * 0.90, 11.5, 31.5)
			)
			hb.Transparency = 1
			hb.Anchored = true
			hb.CanCollide = true
			hb.CustomPhysicalProperties = PhysicalProperties.new(10, 0.0, 0.0, 100, 100)
			hb.CFrame = c:GetPivot() * CFrame.new(0, hb.Size.Y * 0.5 + 0.35, 0)
			hb.Parent = c
			c:PivotTo(CFrame.new(sx, AI_Y, sz) * CFrame.Angles(0, yaw, 0))
			c.Parent = TrafficFolder

			local baseSpd = (tplName == "Onibus_Osasco") and 20 or (24 + (i % 5) * 2.5)
			table.insert(aiCars, {
				model = c,
				hitbox = hb,
				useGraph = true,
				prevNode = currNode,
				currNode = currNode,
				nextNode = nextNode,
				x = sx,
				z = sz,
				yaw = yaw,
				baseSpeed = baseSpd,
				speed = baseSpd * 0.75,
				laneOffset = AI_LANE_OFFSET,
				stuckTime = 0,
				rayTick = i % 3,
				rayBlocked = false,
			})
		end
	end
else
	-- Fallback to TrafficLoops only if graph is unexpectedly empty
	for i = 1, 12 do
		local tplName = trafficPool[((i - 1) % #trafficPool) + 1]
		local tpl = VehTemplates:FindFirstChild(tplName)
		if tpl then
			local loop = OsascoData.TrafficLoops[((i - 1) % #OsascoData.TrafficLoops) + 1]
			local startIdx = ((i - 1) % #loop) + 1
			local pA = loop[startIdx]
			local pB = loop[(startIdx % #loop) + 1]
			local c = tpl:Clone()
			c.Name = "Traffic_" .. i
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false
				elseif d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
			end
			local yaw = math.atan2(-(pB[1] - pA[1]), -(pB[2] - pA[2]))
			c:PivotTo(CFrame.new(pA[1], AI_Y, pA[2]) * CFrame.Angles(0, yaw, 0))
			c.Parent = TrafficFolder
			table.insert(aiCars, {
				model = c, useGraph = false, loop = loop, idx = (startIdx % #loop) + 1, dir = 1,
				x = pA[1], z = pA[2], yaw = yaw,
				baseSpeed = (tplName == "Onibus_Osasco") and 26 or 38 + (i % 4) * 4,
				speed = 32,
			})
		end
	end
end

-- Player Lifecycle
Players.PlayerAdded:Connect(function(player)
	local data = {money = 250, job = "Cidadão", missions = 0, ownedCars = {}, discovered = {}}
	if store then
		local ok, saved = pcall(function() return store:GetAsync("p_" .. player.UserId) end)
		if ok and saved then
			data.money = tonumber(saved.money) or 250
			data.job = saved.job or "Cidadão"
			data.missions = tonumber(saved.missions) or 0
			for _, id in ipairs(saved.ownedCars or {}) do data.ownedCars[id] = true end
			for _, id in ipairs(saved.discovered or {}) do data.discovered[id] = true end
		end
	end
	playerData[player] = data

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player
	local mVal = Instance.new("IntValue"); mVal.Name = "Dinheiro"; mVal.Value = data.money; mVal.Parent = ls
	local jVal = Instance.new("StringValue"); jVal.Name = "Profissão"; jVal.Value = data.job; jVal.Parent = ls
	local msVal = Instance.new("IntValue"); msVal.Name = "Missões"; msVal.Value = data.missions; msVal.Parent = ls

	player.CharacterAdded:Connect(function(char)
		task.wait(0.2)
		char:PivotTo(CFrame.new(0, 5, 16))
		applyNametag(player, char)
		syncStats(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	if playerCars[player] then
		for idx, v in ipairs(activeVehicles) do
			if v == playerCars[player] then table.remove(activeVehicles, idx) break end
		end
		if playerCars[player].model and playerCars[player].model.Parent then
			playerCars[player].model:Destroy()
		end
	end
	playerCars[player] = nil
	playerData[player] = nil
	lastMissionTime[player] = nil
end)

game:BindToClose(function()
	for _, plr in ipairs(Players:GetPlayers()) do
		savePlayer(plr)
	end
end)

-- Paycheck timer (60s)
task.spawn(function()
	while true do
		task.wait(60)
		for _, plr in ipairs(Players:GetPlayers()) do
			local data = playerData[plr]
			if data then
				local job = getJobEntry(data.job)
				data.money += job.pay
				syncStats(plr)
				notify(plr, "Salário RP", string.format("Você recebeu R$ %d (%s)!", job.pay, job.id), "success")
			end
		end
	end
end)

-- Remotes Handlers
HornEvent.OnServerEvent:Connect(function(plr)
	local ch = plr.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat then
		for _, v in ipairs(activeVehicles) do
			if v.seat == seat and v.horn then
				v.horn:Play()
				break
			end
		end
	end
end)

MissionEvent.OnServerEvent:Connect(function(plr, action, payload)
	local data = playerData[plr]
	if not data then return end
	if action == "complete" and type(payload) == "number" then
		local m = OsascoData.Missions[payload]
		if m then
			local now = tick()
			if lastMissionTime[plr] and (now - lastMissionTime[plr]) < 8 then
				return
			end
			lastMissionTime[plr] = now
			local reward = m.reward
			local bonusMap = MISSION_JOB_BONUS[m.id]
			local hasBonus = bonusMap and bonusMap[data.job] == true
			if hasBonus then
				reward = math.floor(m.reward * 1.25)
			end
			data.money += reward
			data.missions += 1
			syncStats(plr)
			savePlayer(plr)
			if hasBonus then
				notify(plr, "Bônus de Profissão +25%!", string.format("%s (%s): +R$ %d!", m.title, data.job, reward), "success")
			else
				notify(plr, "Missão Concluída!", string.format("%s: +R$ %d!", m.title, reward), "success")
			end
		end
	elseif action == "discover" and type(payload) == "string" then
		if not data.discovered[payload] then
			data.discovered[payload] = true
			data.money += 50
			local lm = OsascoData.GetLandmark(payload)
			syncStats(plr)
			notify(plr, "Marco Descoberto!", lm.name .. " (+R$ 50)", "info")
		end
	end
end)

local function spawnPersonalCar(plr, tplName)
	local data = playerData[plr]
	if not data then return end
	local cat = getCatalogEntry(tplName)
	if not isOwned(data, cat.id) then
		if cat.price == 0 and cat.role ~= "Cidadão" then
			notify(plr, "Veículo de Profissão", "Assuma a profissão " .. cat.role .. " no Celular RP [M]!", "warn")
		else
			notify(plr, "Garagem", "Compre este veículo primeiro no Celular RP!", "warn")
		end
		return
	end
	if playerCars[plr] and playerCars[plr].model and playerCars[plr].model.Parent then
		for idx, v in ipairs(activeVehicles) do
			if v == playerCars[plr] then table.remove(activeVehicles, idx) break end
		end
		playerCars[plr].model:Destroy()
	end
	local ch = plr.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local x, z, yaw = 14, 18, 0
	if hrp then
		local fwd = hrp.CFrame.LookVector
		local side = hrp.CFrame.RightVector
		yaw = math.atan2(-fwd.X, -fwd.Z)
		local blockList = {}
		local bFld = OsascoWorld:FindFirstChild("Buildings")
		if bFld then table.insert(blockList, bFld) end
		local pFld = OsascoWorld:FindFirstChild("Props")
		local cbFld = pFld and pFld:FindFirstChild("ContainmentBarriers")
		if cbFld then table.insert(blockList, cbFld) end
		local spParams = OverlapParams.new()
		spParams.FilterType = Enum.RaycastFilterType.Include
		spParams.FilterDescendantsInstances = blockList
		local offsets = {
			{side.X * 14, side.Z * 14},
			{-side.X * 14, -side.Z * 14},
			{fwd.X * 16, fwd.Z * 16},
			{-fwd.X * 16, -fwd.Z * 16},
			{side.X * 10 + fwd.X * 10, side.Z * 10 + fwd.Z * 10},
		}
		x = hrp.Position.X + offsets[1][1]
		z = hrp.Position.Z + offsets[1][2]
		for _, off in ipairs(offsets) do
			local cx = hrp.Position.X + off[1]
			local cz = hrp.Position.Z + off[2]
			if #workspace:GetPartBoundsInBox(CFrame.new(cx, 5, cz), Vector3.new(10, 8, 18), spParams) == 0 then
				x, z = cx, cz
				break
			end
		end
	end
	local rec = spawnDrivableVehicle(cat.id, x, z, yaw, plr)
	playerCars[plr] = rec
	notify(plr, "Garagem RP", cat.name .. " entregue perto de você!", "success")
end

SpawnCarEvent.OnServerEvent:Connect(function(plr, tplName)
	spawnPersonalCar(plr, tostring(tplName or "VW_Gol"))
end)

RPAction.OnServerEvent:Connect(function(plr, action, arg)
	local data = playerData[plr]
	if not data then return end
	if action == "requestSync" then
		syncStats(plr)
	elseif action == "setJob" and type(arg) == "string" then
		local job = getJobEntry(arg)
		data.job = job.id
		syncStats(plr)
		savePlayer(plr)
		if job.id == "Taxista" or job.id == "Motorista" or job.id == "GCM" then
			notify(plr, "Nova Profissão", string.format("%s ativo! R$ %d/min + veículo exclusivo liberado na Garagem [M]!", job.id, job.pay), "success")
		else
			notify(plr, "Nova Profissão", string.format("%s — Salário R$ %d/min!", job.id, job.pay), "info")
		end
	elseif action == "buyCar" and type(arg) == "string" then
		local cat = getCatalogEntry(arg)
		if isOwned(data, cat.id) then
			spawnPersonalCar(plr, cat.id)
			return
		end
		if data.money < cat.price then
			notify(plr, "Saldo Insuficiente", string.format("Você precisa de R$ %d.", cat.price), "warn")
			return
		end
		data.money -= cat.price
		data.ownedCars[cat.id] = true
		syncStats(plr)
		savePlayer(plr)
		spawnPersonalCar(plr, cat.id)
		notify(plr, "Veículo Comprado!", cat.name .. " adicionado à sua Garagem!", "success")
	elseif action == "spawnCar" and type(arg) == "string" then
		spawnPersonalCar(plr, arg)
	elseif action == "handbrake" then
		local ch = plr.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if seat and seat.Parent then
			seat.Parent:SetAttribute("Handbrake", arg == true)
		end
	elseif action == "toggleSiren" then
		local ch = plr.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if seat then
			for _, v in ipairs(activeVehicles) do
				if v.seat == seat and v.sirenL then
					local on = not v.model:GetAttribute("SirenOn")
					v.model:SetAttribute("SirenOn", on)
					if v.sirenSound then
						if on then v.sirenSound:Play() else v.sirenSound:Stop() end
					end
					notify(plr, "Sirene GCM", on and "Ligada!" or "Desligada.", "info")
					break
				end
			end
		end
	elseif action == "setClock" and type(arg) == "number" then
		local now = tick()
		if (now - lastClockChange) < 12 then
			notify(plr, "Clima", "Aguarde alguns segundos para mudar o clima novamente.", "warn")
			return
		end
		lastClockChange = now
		local t = math.clamp(arg, 0, 23.9)
		Lighting.ClockTime = t
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
		if t >= 19.0 or t <= 5.5 then
			Lighting.Brightness = 0.85
			Lighting.Ambient = Color3.fromRGB(28, 34, 48)
			Lighting.OutdoorAmbient = Color3.fromRGB(40, 50, 74)
			if atm then atm.Density = 0.16; atm.Color = Color3.fromRGB(28, 42, 72); atm.Decay = Color3.fromRGB(16, 24, 46); atm.Haze = 0.4 end
			if cc then cc.TintColor = Color3.fromRGB(235, 242, 255); cc.Contrast = 0.12; cc.Saturation = 0.08 end
		elseif t >= 16.5 then
			Lighting.Brightness = 2.1
			Lighting.Ambient = Color3.fromRGB(78, 66, 62)
			Lighting.OutdoorAmbient = Color3.fromRGB(138, 108, 92)
			if atm then atm.Density = 0.18; atm.Color = Color3.fromRGB(242, 186, 138); atm.Decay = Color3.fromRGB(210, 120, 78); atm.Haze = 0.8 end
			if cc then cc.TintColor = Color3.fromRGB(255, 244, 228); cc.Contrast = 0.12; cc.Saturation = 0.18 end
		elseif t <= 10.5 then
			Lighting.Brightness = 2.4
			Lighting.Ambient = Color3.fromRGB(76, 86, 100)
			Lighting.OutdoorAmbient = Color3.fromRGB(134, 150, 174)
			if atm then atm.Density = 0.12; atm.Color = Color3.fromRGB(210, 232, 255); atm.Decay = Color3.fromRGB(142, 182, 234); atm.Haze = 0.35 end
			if cc then cc.TintColor = Color3.fromRGB(255, 255, 255); cc.Contrast = 0.09; cc.Saturation = 0.14 end
		else
			Lighting.Brightness = 2.65
			Lighting.Ambient = Color3.fromRGB(68, 76, 90)
			Lighting.OutdoorAmbient = Color3.fromRGB(122, 136, 158)
			if atm then atm.Density = 0.11; atm.Color = Color3.fromRGB(205, 228, 255); atm.Decay = Color3.fromRGB(130, 175, 232); atm.Haze = 0.35 end
			if cc then cc.TintColor = Color3.fromRGB(255, 255, 255); cc.Contrast = 0.11; cc.Saturation = 0.16 end
		end
		applyNightLights(t >= 18.0 or t <= 6.2)
		for _, other in ipairs(Players:GetPlayers()) do
			notify(other, "Clima", "Clima alterado por " .. plr.DisplayName, "info")
		end
	end
end)

-- Main Simulation Loop (Vehicles, AI Traffic, Pedestrians, Signals, Day/Night)
local clockAccum = 0
local boundsAccum = 0
local sirenBlink = 0
RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.05)

	-- Signals cycle (9s green, 2.2s yellow)
	trafficTimer += dt
	local limit = (trafficPhase == 1 or trafficPhase == 3) and 9.0 or 2.2
	if trafficTimer >= limit then
		trafficTimer = 0
		trafficPhase = (trafficPhase % 4) + 1
		updateSignals()
	end

	-- Anti-void & map-bounds safety guard (every 0.5s)
	boundsAccum += dt
	if boundsAccum >= 0.5 then
		boundsAccum = 0
		for _, plr in ipairs(Players:GetPlayers()) do
			local ch = plr.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then
				local pos = hrp.Position
				if pos.Y < -8 or pos.X < -3740 or pos.X > 4940 or pos.Z < -2040 or pos.Z > 6440 then
					local nx = math.clamp(pos.X, -3700, 4900)
					local nz = math.clamp(pos.Z, -2000, 6400)
					if pos.Y < -8 then nx, nz = 0, 16 end
					hrp.CFrame = CFrame.new(nx, 5, nz)
					notify(plr, "Limite de Osasco", "Você foi trazido de volta para a área urbana!", "warn")
				end
			end
		end
		for _, v in ipairs(activeVehicles) do
			if v.chassis and v.chassis.Parent then
				local p = v.chassis.Position
				if p.Y < -8 or p.X < -3740 or p.X > 4940 or p.Z < -2040 or p.Z > 6440 then
					local nx = math.clamp(p.X, -3690, 4890)
					local nz = math.clamp(p.Z, -1990, 6390)
					if p.Y < -8 then nx, nz = 25, -123 end
					v.speed = 0
					v.lv.PlaneVelocity = Vector2.zero
					v.chassis.CFrame = CFrame.new(nx, 3.0, nz) * CFrame.Angles(0, v.yaw, 0)
				end
			end
		end
	end

	-- Gentle Day/Night progression
	clockAccum += dt
	if clockAccum >= 1.0 then
		clockAccum = 0
		Lighting.ClockTime = (Lighting.ClockTime + 0.002) % 24
		applyNightLights(Lighting.ClockTime >= 18.0 or Lighting.ClockTime <= 6.2)
	end

	-- Blink GCM sirens
	sirenBlink += dt * 7
	local flashA = (math.floor(sirenBlink) % 2 == 0)

	-- Drivable vehicles physics
	for _, v in ipairs(activeVehicles) do
		if v.chassis and v.chassis.Parent then
			local occ = v.seat.Occupant
			v.prompt.Enabled = (occ == nil)
			if occ then
				local throttle = v.seat.ThrottleFloat
				local steer = v.seat.SteerFloat
				local handbrake = (v.model:GetAttribute("Handbrake") == true)
				local maxRev = -v.maxSpeed * 0.38
				local target = (throttle >= 0) and (throttle * v.maxSpeed) or (throttle * math.abs(maxRev))
				local braking = (throttle < 0 and v.speed > 2) or (throttle > 0 and v.speed < -2) or handbrake
				local rate = 18
				if handbrake then
					target = 0
					rate = 36
				elseif braking then
					rate = 90
				elseif throttle ~= 0 then
					rate = 32 * v.accel
				end
				local prevSpeed = v.speed
				if v.speed < target then
					v.speed = math.min(target, v.speed + rate * dt)
				else
					v.speed = math.max(target, v.speed - rate * dt)
				end
				local accelCmd = (v.speed - prevSpeed) / math.max(dt, 0.001)
				local speedRatio = math.clamp(math.abs(v.speed) / math.max(1, v.maxSpeed), 0, 1)
				-- Speed-sensitive GTA arcade steering (+45% drift agility on Shift!)
				if math.abs(v.speed) > 1.2 then
					local dirSign = (v.speed >= 0) and 1 or -1
					local turnRate = 2.15 - 0.70 * speedRatio
					if handbrake then turnRate *= 1.45 end
					local lowFactor = math.clamp(math.abs(v.speed) / 18, 0.45, 1.0)
					v.yaw -= steer * dirSign * turnRate * lowFactor * dt
				end
				local fwdX, fwdZ = -math.sin(v.yaw), -math.cos(v.yaw)
				-- Wall collision anti-jitter damping
				local actualFwd = v.chassis.AssemblyLinearVelocity:Dot(Vector3.new(fwdX, 0, fwdZ))
				local dirSign = (v.speed >= 0) and 1 or -1
				if math.abs(v.speed) > 14 and actualFwd * dirSign < math.abs(v.speed) * 0.40 then
					v.speed = v.speed + (actualFwd - v.speed) * math.min(1, dt * 10)
				end
				v.lv.PlaneVelocity = Vector2.new(fwdX * v.speed, fwdZ * v.speed)
				-- 3D ramp-climbing slope pitch + dynamic suspension body roll & pitch
				local slopePitch = 0
				local rcExclude = {v.model, TrafficFolder, NPCFolder}
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr.Character then table.insert(rcExclude, plr.Character) end
				end
				local rcParams = RaycastParams.new()
				rcParams.FilterType = Enum.RaycastFilterType.Exclude
				rcParams.RespectCanCollide = true
				rcParams.FilterDescendantsInstances = rcExclude
				local hit = workspace:Raycast(v.chassis.Position + Vector3.new(0, 1.5, 0), Vector3.new(0, -9, 0), rcParams)
				if hit and hit.Normal.Y > 0.65 then
					local n = hit.Normal
					slopePitch = math.asin(math.clamp(-(fwdX * n.X + fwdZ * n.Z), -0.32, 0.32))
					if math.abs(slopePitch) < 0.02 then slopePitch = 0 end
				end
				local targetRoll = -steer * speedRatio * (handbrake and 0.095 or 0.065)
				local targetPitch = slopePitch + math.clamp(accelCmd * 0.0009, -0.04, 0.04)
				v.roll = (v.roll or 0) + (targetRoll - (v.roll or 0)) * math.min(1, dt * 9)
				v.pitch = (v.pitch or 0) + (targetPitch - (v.pitch or 0)) * math.min(1, dt * 10)
				v.ao.CFrame = CFrame.Angles(0, v.yaw, 0) * CFrame.Angles(v.pitch, 0, v.roll)
				v.chassis:SetAttribute("SpeedKmh", math.floor(math.abs(v.speed) * 1.45))
				v.chassis:SetAttribute("Drifting", handbrake and math.abs(v.speed) > 16)
				for _, bl in ipairs(v.brakeLamps) do
					bl.Color = braking and Color3.fromRGB(255, 36, 36) or Color3.fromRGB(150, 22, 22)
				end
			else
				v.speed = v.speed * math.max(0, 1 - dt * 6)
				v.roll = (v.roll or 0) * math.max(0, 1 - dt * 8)
				v.pitch = (v.pitch or 0) * math.max(0, 1 - dt * 8)
				if math.abs(v.speed) < 1.0 then
					v.speed = 0
					v.chassis.AssemblyLinearVelocity = Vector3.zero
				end
				v.lv.PlaneVelocity = Vector2.zero
				v.ao.CFrame = CFrame.Angles(0, v.yaw, 0)
				v.model:SetAttribute("Handbrake", false)
				v.chassis:SetAttribute("Drifting", false)
				v.chassis:SetAttribute("SpeedKmh", 0)
				if v.sirenSound and v.sirenSound.IsPlaying and not v.model:GetAttribute("SirenOn") then
					v.sirenSound:Stop()
				end
			end
			-- Siren glow
			if v.sirenL and v.sirenR then
				local on = v.model:GetAttribute("SirenOn") == true
				local plL = v.sirenL:FindFirstChildOfClass("PointLight")
				local plR = v.sirenR:FindFirstChildOfClass("PointLight")
				if plL then plL.Brightness = (on and flashA) and 4.5 or 0 end
				if plR then plR.Brightness = (on and not flashA) and 4.5 or 0 end
			end
		end
	end

	-- 32 Animated R15 Pedestrians
	for _, p in ipairs(peds) do
		local wp = p.path[p.idx]
		local tx, tz = wp[1] + p.ox, wp[2] + p.oz
		local dx, dz = tx - p.x, tz - p.z
		local dist = math.sqrt(dx * dx + dz * dz)
		if dist < 2.2 then
			p.idx += p.dir
			if p.idx > #p.path then p.idx = #p.path - 1; p.dir = -1
			elseif p.idx < 1 then p.idx = 2; p.dir = 1 end
		else
			local step = math.min(dist, p.speed * dt)
			p.x += (dx / dist) * step
			p.z += (dz / dist) * step
			local yaw = math.atan2(-dx, -dz)
			p.model:PivotTo(CFrame.new(p.x, 3.45, p.z) * CFrame.Angles(0, yaw, 0))
		end
	end

	-- 42 Dynamic AI Traffic Cars (full 470-node graph, right-hand lanes, signal/player yielding, proximity recycling)
	local plrPositions = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			table.insert(plrPositions, hrp.Position)
		end
	end

	local aiFrameIdx = (math.floor(tick() * 60)) % 3
	for _, c in ipairs(aiCars) do
		local tx, tz
		if c.useGraph then
			local tx0, tz0 = edgeTargetPos(c.currNode, c.nextNode, c.laneOffset or AI_LANE_OFFSET)
			tx, tz = tx0, tz0
			local dx0, dz0 = tx - c.x, tz - c.z
			if dx0 * dx0 + dz0 * dz0 < 14 * 14 then
				local oldCurr = c.currNode
				c.currNode = c.nextNode
				c.prevNode = oldCurr
				c.nextNode = pickNextNode(c.prevNode, c.currNode)
				tx, tz = edgeTargetPos(c.currNode, c.nextNode, c.laneOffset or AI_LANE_OFFSET)
			end
		else
			local wp = c.loop[c.idx]
			if math.sqrt((wp[1] - c.x)^2 + (wp[2] - c.z)^2) < 14 then
				c.idx += (c.dir or 1)
				if c.idx > #c.loop then c.idx = math.max(1, #c.loop - 1); c.dir = -1
				elseif c.idx < 1 then c.idx = math.min(#c.loop, 2); c.dir = 1 end
				wp = c.loop[c.idx]
			end
			tx, tz = wp[1], wp[2]
		end

		local dx, dz = tx - c.x, tz - c.z
		local dist = math.sqrt(dx * dx + dz * dz)
		local targetSpd = c.baseSpeed
		if dist > 0.5 then
			local nx, nz = dx / dist, dz / dist
			local cFwdX, cFwdZ = -math.sin(c.yaw), -math.cos(c.yaw)

			-- Yield to red traffic signals ahead
			for _, s in ipairs(signalModels) do
				if s.state == "red" then
					local sx, sz = s.pos.X - c.x, s.pos.Z - c.z
					local sd = math.sqrt(sx * sx + sz * sz)
					if sd < 42 and sd > 6 then
						local dot = (sx / sd) * nx + (sz / sd) * nz
						if dot > 0.72 then targetSpd = 0; break end
					end
				end
			end

			-- Yield to other AI cars ahead in the same travel direction
			if targetSpd > 0 then
				for _, other in ipairs(aiCars) do
					if other ~= c then
						local ox, oz = other.x - c.x, other.z - c.z
						local od = math.sqrt(ox * ox + oz * oz)
						if od < 34 and od > 0.5 then
							local dot = (ox / od) * nx + (oz / od) * nz
							if dot > 0.76 then
								local oFwdX, oFwdZ = -math.sin(other.yaw), -math.cos(other.yaw)
								local hDot = cFwdX * oFwdX + cFwdZ * oFwdZ
								if hDot > 0.4 then
									targetSpd = 0
									break
								end
							end
						end
					end
				end
			end

			local yieldedToSignalOrPlayer = (targetSpd == 0)
			-- Yield to player vehicles ahead (plus hard close-range stop so AI hitbox never shoves player car!)
			if targetSpd > 0 then
				for _, pv in ipairs(activeVehicles) do
					local ch = pv.chassis
					if ch and ch.Parent then
						local px, pz = ch.Position.X - c.x, ch.Position.Z - c.z
						local pd = math.sqrt(px * px + pz * pz)
						if pd > 0.5 then
							local dot = (px / pd) * nx + (pz / pd) * nz
							if (pd < 38 and dot > 0.68) or (pd < 19 and dot > 0.25) then
								targetSpd = 0
								yieldedToSignalOrPlayer = true
								break
							end
						end
					end
				end
			end

			-- Yield to walking players ahead
			if targetSpd > 0 then
				for _, pPos in ipairs(plrPositions) do
					local px, pz = pPos.X - c.x, pPos.Z - c.z
					local pd = math.sqrt(px * px + pz * pz)
					if pd > 0.5 then
						local dot = (px / pd) * nx + (pz / pd) * nz
						if (pd < 38 and dot > 0.68) or (pd < 19 and dot > 0.25) then
							targetSpd = 0
							yieldedToSignalOrPlayer = true
							break
						end
					end
				end
			end

			-- Staggered dual-bumper live solid-obstacle raycast (20Hz per car)
			if c.rayTick == aiFrameIdx then
				local rx, rz = -nz, nx
				local halfLen = (c.hitbox and c.hitbox.Size.Z * 0.48) or 6
				local rcP = RaycastParams.new()
				rcP.FilterType = Enum.RaycastFilterType.Exclude
				rcP.RespectCanCollide = true
				rcP.FilterDescendantsInstances = {TrafficFolder, NPCFolder, c.model}
				local fwdVec = Vector3.new(nx * 22, 0, nz * 22)
				local origL = Vector3.new(c.x + nx * halfLen - rx * 2.0, 2.6, c.z + nz * halfLen - rz * 2.0)
				local origR = Vector3.new(c.x + nx * halfLen + rx * 2.0, 2.6, c.z + nz * halfLen + rz * 2.0)
				local hitL = workspace:Raycast(origL, fwdVec, rcP)
				local hitR = workspace:Raycast(origR, fwdVec, rcP)
				c.rayBlocked = (hitL ~= nil or hitR ~= nil)
			end
			if c.rayBlocked and targetSpd > 0 then
				targetSpd = 0
				c.stuckTime = (c.stuckTime or 0) + dt
				if c.stuckTime > 3.5 and c.useGraph then
					local oldCurr = c.currNode
					c.currNode = c.nextNode
					c.prevNode = oldCurr
					c.nextNode = pickNextNode(c.currNode, oldCurr)
					c.stuckTime = 0
					c.rayBlocked = false
				end
			elseif not yieldedToSignalOrPlayer then
				c.stuckTime = 0
			end

			c.speed += (targetSpd - c.speed) * math.min(1, dt * 4.5)
			local step = math.min(dist, c.speed * dt)
			c.x += nx * step
			c.z += nz * step
			local tyaw = math.atan2(-dx, -dz)
			local diff = ((tyaw - c.yaw + math.pi) % (math.pi * 2)) - math.pi
			c.yaw += diff * math.min(1, dt * 5.5)
			c.model:PivotTo(CFrame.new(c.x, AI_Y, c.z) * CFrame.Angles(0, c.yaw, 0))
		end
	end

	-- Dynamic proximity recycling (keep streets lively wherever players drive!)
	if useGraphTraffic and #plrPositions > 0 then
		aiRecycleTimer += dt
		if aiRecycleTimer >= 2.5 then
			aiRecycleTimer = 0
			for _, c in ipairs(aiCars) do
				local nearestSq = math.huge
				for _, pPos in ipairs(plrPositions) do
					local dx, dz = c.x - pPos.X, c.z - pPos.Z
					local d2 = dx * dx + dz * dz
					if d2 < nearestSq then nearestSq = d2 end
				end
				if nearestSq > AI_RECYCLE_MAX_DIST * AI_RECYCLE_MAX_DIST then
					local anchor = plrPositions[math.random(1, #plrPositions)]
					local cands = {}
					for _, nIdx in ipairs(validDriveNodes) do
						local gn = graphNodes[nIdx]
						local adx, adz = gn[1] - anchor.X, gn[2] - anchor.Z
						local ad2 = adx * adx + adz * adz
						if ad2 >= AI_RECYCLE_MIN_SPAWN * AI_RECYCLE_MIN_SPAWN and ad2 <= AI_RECYCLE_MAX_SPAWN * AI_RECYCLE_MAX_SPAWN then
							local okPlr = true
							for _, pPos in ipairs(plrPositions) do
								local pdx, pdz = gn[1] - pPos.X, gn[2] - pPos.Z
								if pdx * pdx + pdz * pdz <= AI_RECYCLE_ANY_PLR_MIN * AI_RECYCLE_ANY_PLR_MIN then
									okPlr = false; break
								end
							end
							if okPlr then
								table.insert(cands, nIdx)
							end
						end
					end
					if #cands > 0 then
						for _ = 1, 6 do
							local chosen = cands[math.random(1, #cands)]
							local gn = graphNodes[chosen]
							local okGap = true
							for _, other in ipairs(aiCars) do
								if other ~= c then
									local odx, odz = other.x - gn[1], other.z - gn[2]
									if odx * odx + odz * odz < AI_RECYCLE_CAR_GAP * AI_RECYCLE_CAR_GAP then
										okGap = false; break
									end
								end
							end
							if okGap then
								local nbrs = validAdj[chosen]
								local nb = nbrs[math.random(1, #nbrs)]
								local pA, pB = graphNodes[chosen], graphNodes[nb]
								local ex, ez = pB[1] - pA[1], pB[2] - pA[2]
								local el = math.sqrt(ex * ex + ez * ez)
								local enx, enz = (el > 0.001) and (ex / el) or 0, (el > 0.001) and (ez / el) or -1
								c.prevNode = chosen
								c.currNode = chosen
								c.nextNode = nb
								c.x = pA[1] + (-enz) * AI_LANE_OFFSET
								c.z = pA[2] + enx * AI_LANE_OFFSET
								c.yaw = math.atan2(-enx, -enz)
								c.speed = c.baseSpeed * 0.65
								c.model:PivotTo(CFrame.new(c.x, AI_Y, c.z) * CFrame.Angles(0, c.yaw, 0))
								break
							end
						end
					end
				end
			end
		end
	end
end)

-- Interactive RP Kiosks (Garagem Largo + Agência de Empregos Prefeitura)
local garTrig = largoLM and largoLM:FindFirstChild("GaragemTrigger")
if garTrig then
	local gp = garTrig:FindFirstChildOfClass("ProximityPrompt")
	if gp then
		gp.Triggered:Connect(function(plr)
			RPAction:FireClient(plr, "openPhone", "garagem")
		end)
	end
end
local prefLM = OsascoWorld:FindFirstChild("Landmarks") and OsascoWorld.Landmarks:FindFirstChild("PrefeituraOsasco")
local jobTrig = prefLM and prefLM:FindFirstChild("JobKioskTrigger")
if jobTrig then
	local jp = jobTrig:FindFirstChildOfClass("ProximityPrompt")
	if jp then
		jp.Triggered:Connect(function(plr)
			RPAction:FireClient(plr, "openPhone", "empregos")
		end)
	end
end

print("[GTA Osasco RP] Full HD Server ready: " .. #activeVehicles .. " cars, " .. #aiCars .. " AI traffic, " .. #signalModels .. " signals")
