--!strict

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local atlas = Workspace:FindFirstChild("Atlas dos Oito Aneis")
local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
if not atlas or not atlas:FindFirstChild("B01") or not atlas:FindFirstChild("B02") or not spawn then
	return
end

local stageAttribute = "AtlasExpeditionStage"
local distance = 11
local gold = Color3.fromRGB(244, 197, 100)
local teal = Color3.fromRGB(96, 220, 203)

local world = Instance.new("Folder")
world.Name = "Expedição do Atlas"

local function marker(name: string, position: Vector3, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = world
	return part
end

local function station(title: string, position: Vector3, color: Color3): Part
	local post = marker(title, position + Vector3.new(0, 1.4, 0), Vector3.new(0.65, 2.8, 0.65), color)
	local sign = Instance.new("BillboardGui")
	sign.Adornee = post
	sign.Size = UDim2.fromOffset(220, 38)
	sign.StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0)
	sign.MaxDistance = 80
	sign.Parent = post

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(25, 35, 38)
	label.BackgroundTransparency = 0.1
	label.TextColor3 = color
	label.TextSize = 15
	label.Font = Enum.Font.GothamMedium
	label.Text = title
	label.Parent = sign

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label
	return post
end

local function interact(
	post: Part,
	action: string,
	firstStage: number,
	lastStage: number,
	activate: (Player, Model) -> (),
	shortcut: boolean?
)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = post.Name
	prompt.MaxActivationDistance = distance
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0.3
	prompt:SetAttribute("FirstStage", firstStage)
	prompt:SetAttribute("LastStage", lastStage)
	prompt:AddTag("AtlasExpeditionPrompt")
	if shortcut then
		prompt.KeyboardKeyCode = Enum.KeyCode.R
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
		prompt.UIOffset = Vector2.new(0, 76)

	end
	prompt.Triggered:Connect(function(player)
		local stage = player:GetAttribute(stageAttribute)
		if typeof(stage) ~= "number" or stage < firstStage or stage > lastStage then
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0
			and (root.Position - post.Position).Magnitude <= distance + 1 then
			activate(player, character)
		end
	end)
	prompt.Parent = post
end

-- Waypoints skirt the gardens, the lagoon and the steeper terraces.
local route = {
	Vector3.new(-9, 0, -65),
	Vector3.new(-13.36, 0, -67.02),
	Vector3.new(-7.79, 0, -73.39),
	Vector3.new(-72.99, 0, -162.18),
	Vector3.new(-126.43, 0, -255.32),
	Vector3.new(-124.22, 0, -272.37),
	Vector3.new(-119.2, 0, -278.72),
	Vector3.new(-114.43, 0, -281.19),
	Vector3.new(-109.2, 0, -283.29),
	Vector3.new(-82.89, 0, -284.68),
	Vector3.new(-67.12, 0, -290.05),
	Vector3.new(-52, 0, -311),
	Vector3.new(-110.46, 0, -326.82),
	Vector3.new(-122.05, 0, -334.28),
	Vector3.new(-122.46, 0, -340.52),
	Vector3.new(-114.21, 0, -367.4),
	Vector3.new(-69, 0, -439),
}
local lakeIndex = 12

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
groundParams.FilterDescendantsInstances = { atlas }
groundParams.RespectCanCollide = true

local function ground(point: Vector3): Vector3?
	local hit = Workspace:Raycast(point + Vector3.new(0, 24, 0), Vector3.new(0, -14, 0), groundParams)
	return hit and hit.Position
end

local sanctuaryGround = ground(route[1])
local lakeGround = ground(route[lakeIndex])
local springGround = ground(route[#route])
local spawnGround = ground(Vector3.new(0, 0, -43))
if not sanctuaryGround or not lakeGround or not springGround or not spawnGround then
	warn("[Atlas] Expedição indisponível. Confira o piso do santuário e dos dois marcos.")
	world:Destroy()
	return
end

local spawnPosition = spawnGround + Vector3.new(0, spawn.Size.Y / 2 + 0.03, 0)
local spawnFacing = CFrame.lookAt(spawnPosition, spawnPosition - Vector3.zAxis)
spawn.CFrame = spawnFacing

local function trailStone(point: Vector3, color: Color3, size: number)
	local floor = ground(point)
	if floor then
		marker("Marca da rota", floor + Vector3.new(0, 0.07, 0), Vector3.new(size, 0.16, size), color)
	end
end

for index = 1, #route - 1 do
	local from = route[index]
	local to = route[index + 1]
	local segments = math.ceil((to - from).Magnitude / 9)
	local color = if index < lakeIndex then gold else teal
	for step = 0, segments - 1 do
		trailStone(from:Lerp(to, step / segments), color, if step == 0 then 1.8 else 1.15)
	end
end

local sanctuary = station("Santuário · Mesa de expedição", sanctuaryGround, gold)
local lake = station("Lago das Vitórias-Régias", lakeGround, gold)
local spring = station("Nascente de Turquesa", springGround, teal)
station("Santuário", spawnGround + Vector3.new(6, 0, -2), gold)

interact(sanctuary, "Iniciar expedição", -1, -1, function(player)
	player:SetAttribute(stageAttribute, 0)
end)

interact(lake, "Registrar lago", 0, 0, function(player)
	player:SetAttribute(stageAttribute, 1)
end)

interact(spring, "Registrar nascente", 1, 1, function(player)
	player:SetAttribute(stageAttribute, 2)
end)

interact(sanctuary, "Concluir expedição", 2, 2, function(player)
	player:SetAttribute(stageAttribute, 3)
end)

interact(spring, "Retornar ao santuário", 2, 3, function(_, character)
	character:PivotTo(spawnFacing + Vector3.new(0, 4, 0))
end, true)

local function preparePlayer(player: Player)
	if player:GetAttribute(stageAttribute) == nil then
		player:SetAttribute(stageAttribute, -1)
	end
end

world.Parent = Workspace
Players.PlayerAdded:Connect(preparePlayer)
for _, player in Players:GetPlayers() do
	preparePlayer(player)
end