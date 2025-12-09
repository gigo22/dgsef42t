-- FunPay Bustut

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local players = game:GetService("Players")
local runService = game:GetService("RunService")
local coreGui = game:GetService("CoreGui")
local workspace = game:GetService("Workspace")

local localPlayer = players.LocalPlayer
local camera = workspace.CurrentCamera

local espObjects = {}
local npcCache = {}

-- Имя NPC, для которого нужно показывать ESP
local TARGET_NPC_NAME = 'Sion "V - The Vanguard" Hofverberg'

local function createEspOutline(character, isNPC)
    local highlight = Instance.new("Highlight")
    highlight.Parent = coreGui
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 1
    highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
    highlight.OutlineTransparency = 0
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Parent = highlight
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    textLabel.TextStrokeTransparency = 0
    textLabel.Size = UDim2.new(0, 200, 0, 50)
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 14
    textLabel.Visible = false
    
    espObjects[character] = {
        highlight = highlight,
        label = textLabel,
        isNPC = isNPC
    }
end

local function updateNpcList()
    npcCache = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
            local humanoid = obj.Humanoid
            if humanoid.Health > 0 and not players:GetPlayerFromCharacter(obj) then
                -- Проверяем, совпадает ли имя NPC с целевым
                if obj.Name == TARGET_NPC_NAME then
                    table.insert(npcCache, obj)
                    if not espObjects[obj] then
                        createEspOutline(obj, true)
                    end
                else
                    -- Если это NPC, но не целевой, удаляем ESP если он был создан
                    if espObjects[obj] then
                        espObjects[obj].highlight:Destroy()
                        espObjects[obj] = nil
                    end
                end
            end
        end
    end
end

local function updateEsp()
    for character, espData in pairs(espObjects) do
        if not character or not character.Parent or not character:FindFirstChild("Humanoid") or not character:FindFirstChild("HumanoidRootPart") then
            if espData.highlight then
                espData.highlight:Destroy()
            end
            espObjects[character] = nil
        else
            local humanoid = character.Humanoid
            local hrp = character.HumanoidRootPart
            
            if humanoid.Health <= 0 then
                espData.highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                espData.label.Text = "[DEAD]"
            else
                local healthPercent = humanoid.Health / humanoid.MaxHealth
                local color = Color3.new(1 - healthPercent, healthPercent, 0)
                
                espData.highlight.OutlineColor = color
                
                local text = ""
                if espData.isNPC then
                    text = "[NPC]\nHP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                else
                    text = "HP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                end
                espData.label.Text = text
            end
            
            local vector, onScreen = camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                espData.label.Position = UDim2.new(0, vector.X, 0, vector.Y)
                espData.label.Visible = true
            else
                espData.label.Visible = false
            end
        end
    end
end

-- Удаляем функции для игроков, так как нам нужны только NPC
local function playerAdded(player)
    -- Для игроков ничего не делаем
end

-- Очищаем ESP для всех существующих игроков
for _, player in pairs(players:GetPlayers()) do
    if player.Character and espObjects[player.Character] then
        espObjects[player.Character].highlight:Destroy()
        espObjects[player.Character] = nil
    end
end

-- Отключаем обработку игроков
players.PlayerAdded:Connect(playerAdded)
players.PlayerRemoving:Connect(function(player)
    local character = player.Character
    if character and espObjects[character] then
        espObjects[character].highlight:Destroy()
        espObjects[character] = nil
    end
end)

runService.RenderStepped:Connect(function()
    updateNpcList()
    updateEsp()
end)

-- Первоначальное сканирование для NPC
updateNpcList()
