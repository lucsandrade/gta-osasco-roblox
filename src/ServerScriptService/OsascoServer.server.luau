local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local OsascoData = require(ReplicatedStorage:WaitForChild("OsascoData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MissionEvent = Remotes:WaitForChild("MissionEvent")
local SpawnCarEvent = Remotes:WaitForChild("SpawnCar")
local HornEvent = Remotes:WaitForChild("HornEvent")
local vehiclesFolder = Workspace:WaitForChild("OsascoWorld"):WaitForChild("Vehicles")

local activeCars, playerState, spawnCooldown = {}, {}, {}

local function createVehicle(kind, cf, color, ownerName)
	local isBus = (kind == "bus")
	local isPickup = (kind == "pickup")
	local isHatch = (kind == "hatch")
	local width = isBus and 7.6 or (isPickup and 6.2 or 5.8)
	local length = isBus and 26 or (isPickup and 15 or (isHatch and 12.6 or 14.2))
	local bodyH = isBus and 6.5 or 2.1

	local m = Instance.new("Model")
	m.Name = isBus and "OnibusOsasco" or ("Carro_" .. kind)
	if ownerName then m:SetAttribute("Owner", ownerName) end

	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(width, bodyH, length)
	chassis.CFrame = cf + Vector3.new(0, isBus and 4.2 or 2.0, 0)
	chassis.Color = color
	chassis.Material = Enum.Material.SmoothPlastic
	chassis.Reflectance = isBus and 0.08 or 0.16
	chassis.TopSurface = Enum.SurfaceType.Smooth
	chassis.CustomPhysicalProperties = PhysicalProperties.new(1.5, 0.3, 0.1, 1, 1)
	chassis.Parent = m
	m.PrimaryPart = chassis

	local function wp(name, size, offset, mat, col, trans)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = chassis.CFrame * offset
		p.Material = mat
		p.Color = col
		p.Transparency = trans or 0
		p.Massless = true
		p.CanCollide = false
		p.Parent = m
		local w = Instance.new("WeldConstraint")
		w.Part0 = chassis
		w.Part1 = p
		w.Parent = p
		return p
	end

	if isBus then
		wp("StripeBlue", Vector3.new(width + 0.12, 1.5, length + 0.1), CFrame.new(0, -1.6, 0), Enum.Material.SmoothPlastic, Color3.fromRGB(2, 132, 199))
		wp("StripeTeal", Vector3.new(width + 0.14, 0.6, length + 0.12), CFrame.new(0, -2.55, 0), Enum.Material.SmoothPlastic, Color3.fromRGB(13, 148, 136))
		wp("Windows", Vector3.new(width + 0.1, 2.5, length - 1.8), CFrame.new(0, 1.1, 0), Enum.Material.Glass, Color3.fromRGB(25, 38, 54), 0.12)
		wp("ACPod", Vector3.new(4.4, 1.1, 7.5), CFrame.new(0, bodyH * 0.5 + 0.55, 1), Enum.Material.SmoothPlastic, Color3.fromRGB(244, 246, 248))
		wp("LED", Vector3.new(5.2, 1.0, 0.2), CFrame.new(0, 2.6, -length * 0.5 - 0.1), Enum.Material.Neon, Color3.fromRGB(251, 191, 36))
	else
		wp("Cabin", Vector3.new(width - 0.5, 1.9, isPickup and 5.6 or 7.4), CFrame.new(0, 1.95, isPickup and -1.0 or 0.5), Enum.Material.SmoothPlastic, color)
		wp("Glass", Vector3.new(width - 0.35, 1.45, isPickup and 5.1 or 6.9), CFrame.new(0, 1.95, isPickup and -1.0 or 0.5), Enum.Material.Glass, Color3.fromRGB(22, 34, 52), 0.18)
		if kind == "taxi" then
			wp("TaxiTop", Vector3.new(2.0, 0.7, 0.9), CFrame.new(0, 3.25, 0.4), Enum.Material.Neon, Color3.fromRGB(254, 240, 138))
		end
	end

	for _, sx in ipairs({-width * 0.34, width * 0.34}) do
		wp("HL", Vector3.new(1.1, 0.55, 0.25), CFrame.new(sx, -0.1, -length * 0.5 - 0.08), Enum.Material.Neon, Color3.fromRGB(255, 248, 200))
		wp("TL", Vector3.new(1.2, 0.5, 0.25), CFrame.new(sx, 0.0, length * 0.5 + 0.08), Enum.Material.Neon, Color3.fromRGB(239, 68, 68))
	end

	local wOffX, wOffZ = width * 0.5 + 0.15, length * 0.32
	for _, pos in ipairs({{-wOffX, wOffZ}, {wOffX, wOffZ}, {-wOffX, -wOffZ}, {wOffX, -wOffZ}}) do
		local w = wp("Wheel", Vector3.new(0.85, isBus and 2.8 or 2.0, isBus and 2.8 or 2.0), CFrame.new(pos[1], -bodyH * 0.45, pos[2]) * CFrame.Angles(0, 0, math.pi * 0.5), Enum.Material.SmoothPlastic, Color3.fromRGB(24, 26, 30))
		w.Shape = Enum.PartType.Cylinder
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(2.2, 1.0, 2.2)
	seat.CFrame = chassis.CFrame * CFrame.new(isBus and -1.8 or -1.2, isBus and -0.8 or 0.9, isBus and -length * 0.38 or -0.5)
	seat.Transparency = 1
	seat.MaxSpeed = isBus and 62 or 92
	seat.HeadsUpDisplay = false
	seat.Parent = m
	local sw = Instance.new("WeldConstraint")
	sw.Part0 = chassis sw.Part1 = seat sw.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = isBus and "Dirigir Ônibus" or "Dirigir"
	prompt.ObjectText = isBus and "Ônibus de Osasco" or (kind == "taxi" and "Táxi de Osasco" or "Carro")
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat
	prompt.Triggered:Connect(function(plr)
		if seat.Occupant == nil and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hum then seat:Sit(hum) end
		end
	end)

	local att = Instance.new("Attachment")
	att.Parent = chassis
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = isBus and 320000 or 160000
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	lv.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	lv.PlaneVelocity = Vector2.zero
	lv.Enabled = false
	lv.Parent = chassis

	local ao = Instance.new("AlignOrientation")
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.MaxTorque = isBus and 450000 or 260000
	ao.Responsiveness = 18
	ao.CFrame = chassis.CFrame
	ao.Enabled = false
	ao.Parent = chassis

	m.Parent = vehiclesFolder
	local rec = {model = m, chassis = chassis, seat = seat, lv = lv, ao = ao, speed = 0, maxSpeed = isBus and 64 or 94, yaw = select(2, chassis.CFrame:ToOrientation())}
	table.insert(activeCars, rec)
	return rec
end

vehiclesFolder:ClearAllChildren()
for _, sp in ipairs(OsascoData.VehicleSpawns) do
	createVehicle(sp.kind, CFrame.new(sp.x, 1.0, sp.z) * CFrame.Angles(0, sp.rot + math.pi, 0), Color3.fromRGB(sp.r, sp.g, sp.b))
end
createVehicle("hatch", CFrame.new(-32, 1.0, 26), Color3.fromRGB(220, 38, 38))
createVehicle("taxi", CFrame.new(34, 1.0, 24), Color3.fromRGB(250, 204, 21))
createVehicle("bus", CFrame.new(12, 1.0, -90) * CFrame.Angles(0, math.pi * 0.5, 0), Color3.fromRGB(248, 250, 252))

RunService.Heartbeat:Connect(function(dt)
	for _, v in ipairs(activeCars) do
		if not v.model.Parent then continue end
		if v.seat.Occupant then
			local throttle = v.seat.ThrottleFloat
			local steer = -v.seat.SteerFloat
			local target = throttle * v.maxSpeed
			local accel = math.abs(throttle) > 0.05 and 58 or 36
			v.speed += math.clamp(target - v.speed, -accel * dt, accel * dt)
			if math.abs(v.speed) > 1.2 then
				local dirSign = v.speed >= 0 and 1 or -1
				v.yaw += steer * 1.95 * dirSign * math.min(1, math.abs(v.speed) / 22) * dt
			end
			local fwd = CFrame.Angles(0, v.yaw, 0).LookVector
			v.lv.Enabled = true
			v.lv.PlaneVelocity = Vector2.new(fwd.X * v.speed, fwd.Z * v.speed)
			v.ao.Enabled = true
			v.ao.CFrame = CFrame.Angles(0, v.yaw, 0)
			v.chassis:SetAttribute("SpeedKmh", math.floor(math.abs(v.speed) * 1.2))
		else
			v.speed *= math.max(0, 1 - dt * 5)
			v.lv.Enabled = false
			v.ao.Enabled = false
			v.yaw = select(2, v.chassis.CFrame:ToOrientation())
			v.chassis:SetAttribute("SpeedKmh", 0)
		end
	end
end)

local function setupPlayer(plr)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local money = Instance.new("IntValue") money.Name = "Dinheiro" money.Value = 250 money.Parent = ls
	local missoes = Instance.new("IntValue") missoes.Name = "Missoes" missoes.Value = 0 missoes.Parent = ls
	ls.Parent = plr
	playerState[plr] = {discovered = {}, completedMissions = {}, activeMission = "dogao_estacao", stepIndex = 1}
end
Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(plr) playerState[plr] = nil spawnCooldown[plr] = nil end)
for _, p in ipairs(Players:GetPlayers()) do setupPlayer(p) end

local function getCheckpointPos(mId, stepIdx)
	for _, m in ipairs(OsascoData.Missions) do
		if m.id == mId and m.steps[stepIdx] then
			local st = m.steps[stepIdx]
			local lm = OsascoData.GetLandmark(st.landmark)
			return m, st, Vector3.new(lm.x + st.ox, 0, lm.z + st.oz)
		end
	end
	return nil, nil, nil
end

local function pushState(plr, toast)
	local st = playerState[plr]
	if not st then return end
	local doneCount = 0 for _ in pairs(st.completedMissions) do doneCount += 1 end
	local discList = {} for k in pairs(st.discovered) do table.insert(discList, k) end
	MissionEvent:FireClient(plr, {activeMission = st.activeMission, stepIndex = st.stepIndex, completedCount = doneCount, discovered = discList, toast = toast})
end

MissionEvent.OnServerEvent:Connect(function(plr, action, missionId)
	local st = playerState[plr]
	if not st then return end
	if action == "sync" then pushState(plr)
	elseif action == "start" and type(missionId) == "string" then st.activeMission = missionId st.stepIndex = 1 pushState(plr, "🎯 Missão iniciada!")
	elseif action == "stop" then st.activeMission = nil st.stepIndex = 1 pushState(plr, "Modo Livre ativado") end
end)

SpawnCarEvent.OnServerEvent:Connect(function(plr)
	local now = os.clock()
	if (spawnCooldown[plr] or 0) > now then return end
	spawnCooldown[plr] = now + 6
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	for i = #activeCars, 1, -1 do
		if activeCars[i].model:GetAttribute("Owner") == plr.Name then activeCars[i].model:Destroy() table.remove(activeCars, i) end
	end
	local cf = hrp.CFrame * CFrame.new(10, 0.5, -10)
	createVehicle("hatch", CFrame.new(cf.X, 1.0, cf.Z) * CFrame.Angles(0, select(2, hrp.CFrame:ToOrientation()), 0), Color3.fromRGB(14, 165, 233), plr.Name)
end)

HornEvent.OnServerEvent:Connect(function(plr)
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://9114221735"
	s.Volume = 0.45
	s.Parent = hrp
	s:Play()
	Debris:AddItem(s, 1.2)
end)

local checkTimer = 0
RunService.Heartbeat:Connect(function(dt)
	Lighting.ClockTime = (Lighting.ClockTime + dt * 0.004) % 24
	local isNight = Lighting.ClockTime >= 18.2 or Lighting.ClockTime <= 5.8
	checkTimer += dt
	if checkTimer < 0.35 then return end
	checkTimer = 0
	for _, lamp in ipairs(CollectionService:GetTagged("StreetLight")) do
		local pl = lamp:FindFirstChildOfClass("PointLight")
		if pl then pl.Brightness = isNight and 2.6 or 0 end
	end
	for plr, st in pairs(playerState) do
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then continue end
		local px, pz = hrp.Position.X, hrp.Position.Z
		local ls = plr:FindFirstChild("leaderstats")
		local money = ls and ls:FindFirstChild("Dinheiro")
		local missoes = ls and ls:FindFirstChild("Missoes")
		for _, lm in ipairs(OsascoData.Landmarks) do
			if not st.discovered[lm.id] and math.sqrt((px - lm.x)^2 + (pz - lm.z)^2) < 105 then
				st.discovered[lm.id] = true
				if money then money.Value += 150 end
				pushState(plr, "📍 " .. lm.name .. " (+R$ 150)")
			end
		end
		if st.activeMission then
			local mDef, step, pos = getCheckpointPos(st.activeMission, st.stepIndex)
			if mDef and step and pos and math.sqrt((px - pos.X)^2 + (pz - pos.Z)^2) <= step.radius then
				if st.stepIndex < #mDef.steps then
					st.stepIndex += 1
					pushState(plr, "✅ Coletado! Siga o marcador")
				else
					st.completedMissions[mDef.id] = true
					if money then money.Value += mDef.reward end
					if missoes then missoes.Value += 1 end
					local nextId = nil
					for _, md in ipairs(OsascoData.Missions) do if not st.completedMissions[md.id] then nextId = md.id break end end
					st.activeMission = nextId
					st.stepIndex = 1
					pushState(plr, "🏆 " .. mDef.title .. " (+R$ " .. mDef.reward .. ")")
				end
			end
		end
	end
end)
