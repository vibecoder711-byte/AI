local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local BONK_RANGE = 13
local BONK_COOLDOWN = 0.65
local BLOB_LIFETIME = 18

local species = {
	{ name = "Moss", rarity = "Common", color = Color3.fromRGB(105, 212, 119), reward = 5, weight = 42 },
	{ name = "Bubble", rarity = "Common", color = Color3.fromRGB(93, 204, 245), reward = 5, weight = 32 },
	{ name = "Peach", rarity = "Uncommon", color = Color3.fromRGB(255, 164, 129), reward = 12, weight = 15 },
	{ name = "Glimmer", rarity = "Rare", color = Color3.fromRGB(255, 225, 105), reward = 30, weight = 7 },
	{ name = "Berry", rarity = "Rare", color = Color3.fromRGB(196, 123, 242), reward = 30, weight = 3 },
	{ name = "Prism", rarity = "Epic", color = Color3.fromRGB(255, 112, 190), reward = 90, weight = 0.9 },
	{ name = "Comet", rarity = "Legendary", color = Color3.fromRGB(255, 250, 223), reward = 250, weight = 0.1 },
}

local rarityColors = {
	Common = Color3.fromRGB(185, 255, 190),
	Uncommon = Color3.fromRGB(120, 255, 170),
	Rare = Color3.fromRGB(115, 190, 255),
	Epic = Color3.fromRGB(220, 130, 255),
	Legendary = Color3.fromRGB(255, 218, 90),
}

local feedback = ReplicatedStorage:FindFirstChild("BonkFeedback")
if not feedback then
	feedback = Instance.new("RemoteEvent")
	feedback.Name = "BonkFeedback"
	feedback.Parent = ReplicatedStorage
end

local oldWorld = Workspace:FindFirstChild("BonkABlobWorld")
if oldWorld then
	oldWorld:Destroy()
end

local world = Instance.new("Folder")
world.Name = "BonkABlobWorld"
world.Parent = Workspace

local function makePart(parent, name, size, position, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		part.Shape = shape
	end
	part.Parent = parent
	return part
end

local function makeLabel(parent, text, position, color)
	local sign = makePart(parent, "Sign", Vector3.new(0.35, 4, 8), position, Color3.fromRGB(255, 246, 220), Enum.Material.Wood)
	sign.CanCollide = false
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 45
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
	return sign
end

local floor = makePart(world, "Meadow", Vector3.new(180, 2, 180), Vector3.new(0, -1, 0), Color3.fromRGB(126, 201, 111), Enum.Material.Grass)
floor.Anchored = true

local plaza = makePart(world, "Plaza", Vector3.new(34, 0.4, 34), Vector3.new(0, 0.2, 0), Color3.fromRGB(255, 225, 166), Enum.Material.Sand)
plaza.Anchored = true
makeLabel(world, "BONK A BLOB!", Vector3.new(0, 4, -15), Color3.fromRGB(71, 135, 85))

local spawn = Instance.new("SpawnLocation")
spawn.Name = "PlayerSpawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 1, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Color = Color3.fromRGB(255, 239, 190)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Parent = world

local holes = {}
for index = 1, 8 do
	local angle = (index / 8) * math.pi * 2
	local radius = 30
	local x = math.cos(angle) * radius
	local z = math.sin(angle) * radius
	local hole = Instance.new("Model")
	hole.Name = "BlobHole" .. index
	hole.Parent = world
	makePart(hole, "Mound", Vector3.new(10, 1.2, 10), Vector3.new(x, 0.25, z), Color3.fromRGB(93, 171, 86), Enum.Material.Grass, Enum.PartType.Cylinder)
	makePart(hole, "Opening", Vector3.new(4, 0.25, 4), Vector3.new(x, 0.9, z), Color3.fromRGB(59, 81, 57), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	table.insert(holes, { index = index, position = Vector3.new(x, 1.5, z), occupied = false })
end

for index = 1, 4 do
	local x = (index % 2 == 0) and 66 or -66
	local z = (index > 2) and 66 or -66
	local plot = Instance.new("Model")
	plot.Name = "GardenPlot" .. index
	plot.Parent = world
	makePart(plot, "Garden", Vector3.new(28, 0.5, 28), Vector3.new(x, 0, z), Color3.fromRGB(155, 221, 130), Enum.Material.Grass)
	makeLabel(plot, "YOUR GARDEN", Vector3.new(x, 3, z - 14), Color3.fromRGB(74, 120, 72))
end

local function createHammer(player)
	local backpack = player:WaitForChild("Backpack")
	if backpack:FindFirstChild("Bonk Hammer") or (player.Character and player.Character:FindFirstChild("Bonk Hammer")) then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Bonk Hammer"
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ToolTip = "Click near a blob to bonk it!"
	tool.Grip = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(90), 0, 0)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.45, 3, 0.45)
	handle.Color = Color3.fromRGB(139, 91, 56)
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	local head = Instance.new("Part")
	head.Name = "HammerHead"
	head.Size = Vector3.new(2.4, 1.1, 1.1)
	head.Color = Color3.fromRGB(255, 192, 83)
	head.Material = Enum.Material.SmoothPlastic
	head.CanCollide = false
	head.Massless = true
	head.CFrame = handle.CFrame * CFrame.new(0, 1.25, 0)
	head.Parent = tool

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = head
	weld.Parent = handle

	tool.Parent = backpack
	return tool
end

local function getOrCreateIntValue(parent, name)
	local value = parent:FindFirstChild(name)
	if not value then
		value = Instance.new("IntValue")
		value.Name = name
		value.Value = 0
		value.Parent = parent
	end
	return value
end

local function setupPlayer(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	getOrCreateIntValue(leaderstats, "Goo")
	getOrCreateIntValue(leaderstats, "Blobs")

	local collection = Instance.new("Folder")
	collection.Name = "BlobCollection"
	collection.Parent = player
	for _, entry in ipairs(species) do
		getOrCreateIntValue(collection, entry.name)
	end

	player.CharacterAdded:Connect(function()
		task.defer(createHammer, player)
	end)
	if player.Character then
		task.defer(createHammer, player)
	end
end

local function chooseSpecies()
	local totalWeight = 0
	for _, entry in ipairs(species) do
		totalWeight += entry.weight
	end
	local roll = math.random() * totalWeight
	for _, entry in ipairs(species) do
		roll -= entry.weight
		if roll <= 0 then
			return entry
		end
	end
	return species[1]
end

local function createBlob(station)
	local entry = chooseSpecies()
	local model = Instance.new("Model")
	model.Name = entry.name .. "Blob"
	model:SetAttribute("Species", entry.name)
	model:SetAttribute("Rarity", entry.rarity)
	model:SetAttribute("HoleIndex", station.index)
	model.Parent = world

	local base = station.position
	local body = makePart(model, "Body", Vector3.new(3.2, 2.8, 3.2), base - Vector3.new(0, 2, 0), entry.color, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	body.Anchored = true
	body.CanCollide = false
	model.PrimaryPart = body

	for _, eyeX in ipairs({ -0.55, 0.55 }) do
		local eye = makePart(model, "Eye", Vector3.new(0.28, 0.35, 0.16), body.Position + Vector3.new(eyeX, 0.1, -1.42), Color3.fromRGB(48, 55, 69), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		eye.Anchored = true
		eye.CanCollide = false
	end

	local nameTag = Instance.new("BillboardGui")
	nameTag.Name = "NameTag"
	nameTag.Size = UDim2.fromOffset(150, 42)
	nameTag.StudsOffset = Vector3.new(0, 2.3, 0)
	nameTag.AlwaysOnTop = true
	nameTag.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = entry.name .. "  •  " .. entry.rarity
	label.TextColor3 = rarityColors[entry.rarity]
	label.TextStrokeTransparency = 0.35
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = nameTag

	station.occupied = true
	local emerge = TweenService:Create(body, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = base + Vector3.new(0, 0.5, 0),
	})
	emerge:Play()

	task.delay(BLOB_LIFETIME, function()
		if model.Parent then
			model:Destroy()
			station.occupied = false
		end
	end)

	return model, entry
end

local lastBonk = {}

local function bonk(player, tool)
	if tool.Parent ~= player.Character then
		return
	end
	local now = os.clock()
	if lastBonk[player] and now - lastBonk[player] < BONK_COOLDOWN then
		return
	end
	lastBonk[player] = now

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end

	local nearestModel
	local nearestEntry
	local nearestDistance = BONK_RANGE
	for _, child in ipairs(world:GetChildren()) do
		if child:IsA("Model") and child:GetAttribute("Species") then
			local body = child.PrimaryPart
			if body then
				local distance = (root.Position - body.Position).Magnitude
				if distance < nearestDistance then
					nearestModel = child
					nearestDistance = distance
					for _, entry in ipairs(species) do
						if entry.name == child:GetAttribute("Species") then
							nearestEntry = entry
							break
						end
					end
				end
			end
		end
	end

	if not nearestModel or not nearestEntry then
		feedback:FireClient(player, "miss")
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	local collection = player:FindFirstChild("BlobCollection")
	if not leaderstats or not collection then
		return
	end
	local goo = leaderstats:FindFirstChild("Goo")
	local count = leaderstats:FindFirstChild("Blobs")
	local speciesCount = collection:FindFirstChild(nearestEntry.name)
	if not goo or not count or not speciesCount then
		return
	end

	local holeIndex = nearestModel:GetAttribute("HoleIndex")
	for _, station in ipairs(holes) do
		if station.index == holeIndex then
			station.occupied = false
			break
		end
	end
	nearestModel:Destroy()
	goo.Value += nearestEntry.reward
	count.Value += 1
	speciesCount.Value += 1
	feedback:FireClient(player, "hit", nearestEntry.name, nearestEntry.rarity, nearestEntry.reward)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	lastBonk[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

local function connectTool(player, character)
	local function connect(tool)
		if tool:IsA("Tool") and tool.Name == "Bonk Hammer" then
			tool.Activated:Connect(function()
				bonk(player, tool)
			end)
		end
	end
	for _, child in ipairs(character:GetChildren()) do
		connect(child)
	end
	character.ChildAdded:Connect(connect)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		connectTool(player, character)
	end)
	if player.Character then
		connectTool(player, player.Character)
	end
end)
for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then
		connectTool(player, player.Character)
	end
	player.CharacterAdded:Connect(function(character)
		connectTool(player, character)
	end)
end

task.spawn(function()
	while true do
		for _, station in ipairs(holes) do
			if not station.occupied and math.random() < 0.75 then
				createBlob(station)
			end
			task.wait(0.35)
		end
		task.wait(1.2)
	end
end)
