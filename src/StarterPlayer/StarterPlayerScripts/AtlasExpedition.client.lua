--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local attribute = "AtlasExpeditionStage"

local instructions = {
	[-1] = "Conheça a rota na mesa de expedição dentro do Santuário.",
	[0] = "0/2 · Siga as pedras douradas até o Lago das Vitórias-Régias.",
	[1] = "1/2 · Siga as pedras turquesa até a nascente.",
	[2] = "2/2 · Conclua na mesa do Santuário. Use o retorno na nascente ou siga as pedras de volta.",
	[3] = "2/2 · Expedição concluída. Os dois marcos foram registrados.",
}

local gui = Instance.new("ScreenGui")
gui.Name = "Expedição do Atlas"
gui.ResetOnSpawn = false

local panel = Instance.new("TextLabel")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 56)
panel.Size = UDim2.new(0.9, 0, 0, 62)
panel.BackgroundColor3 = Color3.fromRGB(25, 35, 38)
panel.BackgroundTransparency = 0.1
panel.TextColor3 = Color3.fromRGB(251, 244, 224)
panel.TextSize = 17
panel.Font = Enum.Font.GothamMedium
panel.TextWrapped = true
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = panel

local limits = Instance.new("UISizeConstraint")
limits.MaxSize = Vector2.new(460, 62)
limits.Parent = panel

local promptTag = "AtlasExpeditionPrompt"

local function updatePrompt(instance: Instance)
	if instance:IsA("ProximityPrompt") then
		local stage = player:GetAttribute(attribute)
		local firstStage = instance:GetAttribute("FirstStage")
		local lastStage = instance:GetAttribute("LastStage")
		instance.Enabled = typeof(stage) == "number"
			and typeof(firstStage) == "number"
			and typeof(lastStage) == "number"
			and stage >= firstStage
			and stage <= lastStage
	end
end

local function update()
	local stage = player:GetAttribute(attribute)
	gui.Enabled = typeof(stage) == "number" and instructions[stage] ~= nil
	panel.Text = if typeof(stage) == "number" then instructions[stage] or "" else ""
	for _, instance in CollectionService:GetTagged(promptTag) do
		updatePrompt(instance)
	end
end

CollectionService:GetInstanceAddedSignal(promptTag):Connect(updatePrompt)
player:GetAttributeChangedSignal(attribute):Connect(update)
update()
gui.Parent = player:WaitForChild("PlayerGui")