local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GROW_SECONDS = 8
local COINS_PER_HARVEST = 10
local XP_PER_HARVEST = 5
local INTERACTION_DISTANCE = 12
local PREVIEW = RunService:IsStudio() and game.GameId == 0

local atlas = workspace:FindFirstChild("Atlas dos Oito Aneis")
local base = atlas and atlas:FindFirstChild("Base")
local gardens = base and base:FindFirstChild("Seis jardins")
if not gardens then
	return
end

local store
if PREVIEW then
	print("[AtlasFarm] Prévia local: moedas e XP duram até o fim da sessão.")
else
	store = DataStoreService:GetDataStore("AtlasFarmProgress_v1", RunService:IsStudio() and "studio" or "live")
end

local profiles = {}
local activePlots = {}
local closing = false

local function withRetry(operation)
	for attempt = 1, 3 do
		local ok, value = pcall(operation)
		if ok then
			return true, value
		end
		if attempt == 3 then
			return false, value
		end
		task.wait(2 ^ (attempt - 1))
	end
end

local function save(profile)
	if PREVIEW or profile.savedHarvests == profile.harvests then
		return true
	end
	if profile.saving then
		return false
	end

	profile.saving = true
	local harvests = profile.harvests
	local savedHarvests = profile.savedHarvests
	local now = os.time()
	local ok, err = withRetry(function()
		return store:UpdateAsync(profile.key, function(data)
			data = data or { coins = 0, xp = 0, sessions = {} }
			local previous = data.sessions[profile.sessionId]
			local delta = math.max(0, harvests - math.max(savedHarvests, previous and previous.harvests or 0))
			data.coins += delta * COINS_PER_HARVEST
			data.xp += delta * XP_PER_HARVEST
			data.sessions[profile.sessionId] = { harvests = harvests, updatedAt = now }
			-- Keep recent saves idempotent while bounding per-player storage.
			for id, session in pairs(data.sessions) do
				if now - session.updatedAt > 7 * 24 * 60 * 60 then
					data.sessions[id] = nil
				end
			end
			return data, { profile.userId }
		end)
	end)
	profile.saving = false
	if ok then
		profile.savedHarvests = harvests
	else
		warn("[AtlasFarm] Falha ao salvar progresso:", profile.userId, err)
	end
	return ok
end

local function load(player)
	local key = "User_" .. player.UserId
	local data
	if not PREVIEW then
		local ok, result = withRetry(function()
			return store:GetAsync(key)
		end)
		if not ok then
			warn("[AtlasFarm] Falha ao carregar progresso:", player.UserId, result)
			if player.Parent == Players then
				player:Kick("O progresso do farm está indisponível. Entre novamente em instantes.")
			end
			return
		end
		data = result
	end
	if closing or player.Parent ~= Players then
		return
	end

	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "leaderstats"
		stats.Parent = player
	end
	local coins = Instance.new("IntValue")
	coins.Name = "Moedas"
	coins.Value = data and data.coins or 0
	coins.Parent = stats

	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Value = data and data.xp or 0
	xp.Parent = stats

	profiles[player] = {
		key = key,
		userId = player.UserId,
		sessionId = HttpService:GenerateGUID(false),
		coins = coins,
		xp = xp,
		harvests = 0,
		savedHarvests = 0,
		nextInteraction = 0,
	}
end

local function clearPlot(plot)
	activePlots[plot.owner] = nil
	plot.owner = nil
	plot.readyAt = nil
	plot.crop.Transparency = 1
	plot.prompt.ActionText = "Plantar"
	plot.prompt.Enabled = true
end

local function interact(plot, player)
	local profile = profiles[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local now = time()
	if closing or not profile or profile.leaving or now < profile.nextInteraction
		or not root or not humanoid or humanoid.Health <= 0
		or (root.Position - plot.marker.Position).Magnitude > INTERACTION_DISTANCE then
		return
	end
	profile.nextInteraction = now + 0.25

	if not plot.owner then
		if activePlots[player] then
			return
		end
		plot.owner = player
		activePlots[player] = plot
		local readyAt = now + GROW_SECONDS
		plot.readyAt = readyAt
		plot.prompt.Enabled = false
		plot.crop.Color = Color3.fromRGB(115, 173, 94)
		plot.crop.Size = Vector3.new(1.1, 0.7, 1.1)
		plot.crop.Position = plot.marker.Position - Vector3.new(0, 1.5, 0)
		plot.crop.Transparency = 0

		task.delay(GROW_SECONDS, function()
			if plot.owner == player and plot.readyAt == readyAt then
				plot.crop.Color = Color3.fromRGB(247, 194, 74)
				plot.crop.Size = Vector3.new(1.7, 1.4, 1.7)
				plot.crop.Position = plot.marker.Position - Vector3.new(0, 1.15, 0)
				plot.prompt.ActionText = "Colher"
				plot.prompt.Enabled = true
			end
		end)
	elseif plot.owner == player and now >= plot.readyAt then
		clearPlot(plot)
		profile.harvests += 1
		profile.coins.Value += COINS_PER_HARVEST
		profile.xp.Value += XP_PER_HARVEST
	end
end

local function newDecoration(name, position, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one
	part.Position = position
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Transparency = 1
	part.Parent = parent
	return part
end

for _, garden in gardens:GetChildren() do
	local beds = garden:FindFirstChild("Canteiros")
	if not beds then
		continue
	end
	for _, bed in beds:GetChildren() do
		if not bed:IsA("Model") or not bed.Name:match("^Canteiro %d+$") then
			continue
		end
		local center = bed:GetPivot().Position
		local marker = newDecoration("Interação do farm", center + Vector3.new(0, 2.3, 0), bed)
		local crop = newDecoration("Plantação", center + Vector3.new(0, 1.1, 0), marker)
		crop.Shape = Enum.PartType.Ball
		crop.Material = Enum.Material.Grass

		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "FarmPrompt"
		prompt.ObjectText = bed.Name
		prompt.ActionText = "Plantar"
		prompt.HoldDuration = 0.35
		prompt.MaxActivationDistance = INTERACTION_DISTANCE
		prompt.RequiresLineOfSight = false
		prompt.Parent = marker

		local plot = { marker = marker, crop = crop, prompt = prompt }
		prompt.Triggered:Connect(function(player)
			interact(plot, player)
		end)
	end
end

local function flush(profile)
	while profile.saving do
		task.wait()
	end
	save(profile)
end

Players.PlayerAdded:Connect(load)
Players.PlayerRemoving:Connect(function(player)
	local plot = activePlots[player]
	if plot then
		clearPlot(plot)
	end
	local profile = profiles[player]
	if profile then
		profile.leaving = true
		flush(profile)
		profiles[player] = nil
	end
end)

for _, player in Players:GetPlayers() do
	task.spawn(load, player)
end

if not PREVIEW then
	task.spawn(function()
		while not closing do
			task.wait(30)
			for _, profile in pairs(profiles) do
				if not profile.leaving and not closing then
					task.spawn(save, profile)
				end
			end
		end
	end)

	game:BindToClose(function()
		closing = true
		local pending = 0
		for _, profile in pairs(profiles) do
			pending += 1
			task.spawn(function()
				flush(profile)
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
	end)
end
