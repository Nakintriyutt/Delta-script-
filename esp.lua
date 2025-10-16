-- Simple Roblox ESP (BillboardGui)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local ESP_ENABLED = true
local SHOW_HEALTHBAR = true
local UPDATE_INTERVAL = 0.1

local espTable = {}

local function createESPForCharacter(player, character)
    if not character then return end
    local head = character:FindFirstChild("Head")
    if not head then return end
    if espTable[player] and espTable[player].Gui then
        espTable[player].Gui:Destroy()
        espTable[player] = nil
    end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SimpleESP"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.2, 0)
    billboard.AlwaysOnTop = true
    billboard.ResetOnSpawn = false

    local frame = Instance.new("Frame", billboard)
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1

    local nameLabel = Instance.new("TextLabel", frame)
    nameLabel.Size = UDim2.new(0, 200, 0, 24)
    nameLabel.Position = UDim2.new(0.5, -100, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextScaled = false
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.TextColor3 = Color3.new(1,1,1)
    nameLabel.Text = player.Name

    local distanceLabel = Instance.new("TextLabel", frame)
    distanceLabel.Size = UDim2.new(0, 200, 0, 18)
    distanceLabel.Position = UDim2.new(0.5, -100, 0, 20)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.TextSize = 12
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.TextColor3 = Color3.new(0.9,0.9,0.9)
    distanceLabel.Text = ""

    local healthBarBack, healthBarFill
    if SHOW_HEALTHBAR then
        healthBarBack = Instance.new("Frame", frame)
        healthBarBack.Size = UDim2.new(0, 120, 0, 8)
        healthBarBack.Position = UDim2.new(0.5, -60, 0, 36)
        healthBarBack.BackgroundColor3 = Color3.fromRGB(30,30,30)
        healthBarBack.BorderSizePixel = 0
        healthBarBack.BackgroundTransparency = 0.2

        healthBarFill = Instance.new("Frame", healthBarBack)
        healthBarFill.Size = UDim2.new(1, 0, 1, 0)
        healthBarFill.Position = UDim2.new(0,0,0,0)
        healthBarFill.BorderSizePixel = 0
        healthBarFill.BackgroundColor3 = Color3.fromRGB(0, 200, 120)
    end

    billboard.Parent = Camera
    espTable[player] = {
        Gui = billboard,
        NameLabel = nameLabel,
        DistanceLabel = distanceLabel,
        HealthBack = healthBarBack,
        HealthFill = healthBarFill
    }
end

local function removeESP(player)
    if espTable[player] and espTable[player].Gui then
        espTable[player].Gui:Destroy()
    end
    espTable[player] = nil
end

local function updateESPForPlayer(player)
    local data = espTable[player]
    if not data then return end
    local char = player.Character
    if not char then
        removeESP(player)
        return
    end
    local head = char:FindFirstChild("Head")
    if not head then
        removeESP(player)
        return
    end
    local dist = (Camera.CFrame.p - head.Position).Magnitude
    data.DistanceLabel.Text = string.format("%.1f studs", dist)
    if SHOW_HEALTHBAR and data.HealthFill then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            local ratio = math.clamp(hum.Health / (hum.MaxHealth > 0 and hum.MaxHealth or 1), 0, 1)
            data.HealthFill.Size = UDim2.new(ratio, 0, 1, 0)
            if ratio > 0.6 then
                data.HealthFill.BackgroundColor3 = Color3.fromRGB(0,200,120)
            elseif ratio > 0.3 then
                data.HealthFill.BackgroundColor3 = Color3.fromRGB(255,200,0)
            else
                data.HealthFill.BackgroundColor3 = Color3.fromRGB(255,60,60)
            end
        end
    end
end

for _, pl in ipairs(Players:GetPlayers()) do
    if pl ~= LocalPlayer then
        if pl.Character and pl.Character:FindFirstChild("Head") then
            createESPForCharacter(pl, pl.Character)
        end
    end
end

Players.PlayerAdded:Connect(function(pl)
    pl.CharacterAdded:Connect(function(char)
        if pl ~= LocalPlayer then
            wait(0.1)
            createESPForCharacter(pl, char)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(pl)
    removeESP(pl)
end)

local acc = 0
RunService.RenderStepped:Connect(function(dt)
    acc = acc + dt
    if acc < UPDATE_INTERVAL then return end
    acc = 0
    if not ESP_ENABLED then
        for pl, _ in pairs(espTable) do
            removeESP(pl)
        end
        return
    end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LocalPlayer and pl.Character and pl.Character:FindFirstChild("Head") then
            if not espTable[pl] then
                createESPForCharacter(pl, pl.Character)
            end
            updateESPForPlayer(pl)
        end
    end
end)

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightControl then
        ESP_ENABLED = not ESP_ENABLED
        if not ESP_ENABLED then
            for p,_ in pairs(espTable) do removeESP(p) end
        end
    end
end)

game:BindToClose(function()
    for pl,_ in pairs(espTable) do
        removeESP(pl)
    end
end)

print("ESP loaded. Toggle with RightControl.")
