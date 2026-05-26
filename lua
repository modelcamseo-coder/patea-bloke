--====================================================
-- 💎 AUTO COLLECT SHARDS - Modo Inteligente (Nearest)
--====================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local enabled = false
local lastCollectTime = 0
local COLLECT_COOLDOWN = 0.25  -- Ajusta si es necesario

--------------------------------------------------
-- GUI (sin cambios)
--------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "AutoShardCollector"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Parent = gui
button.Size = UDim2.new(0, 220, 0, 60)
button.Position = UDim2.new(0, 100, 0, 250)
button.Text = "💎 AUTO SHARDS OFF"
button.TextScaled = true
button.Font = Enum.Font.GothamBold
button.BackgroundColor3 = Color3.fromRGB(0,170,255)
button.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", button)

-- Botón movible (mismo código de antes)
local dragging = false
local dragStart, startPos

button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = button.Position
    end
end)

button.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        button.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

button.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        button.Text = "💎 AUTO SHARDS ON"
        button.BackgroundColor3 = Color3.fromRGB(0,200,100)
    else
        button.Text = "💎 AUTO SHARDS OFF"
        button.BackgroundColor3 = Color3.fromRGB(0,170,255)
    end
end)

--------------------------------------------------
-- BUSCAR SHARD MÁS CERCANA
--------------------------------------------------
local function getNearestShard()
    local debrisFolder = workspace:FindFirstChild("Debris")
    if not debrisFolder then return nil end

    local character = player.Character
    if not character then return nil end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local nearest = nil
    local shortestDistance = math.huge

    for _, shard in ipairs(debrisFolder:GetChildren()) do
        local hitbox = shard:FindFirstChild("Hitbox")
        if hitbox and hitbox:IsA("BasePart") then
            local dist = (hitbox.Position - hrp.Position).Magnitude
            if dist < shortestDistance then
                shortestDistance = dist
                nearest = hitbox
            end
        end
    end
    return nearest
end

--------------------------------------------------
-- LOOP PRINCIPAL (Mejorado)
--------------------------------------------------
RunService.Heartbeat:Connect(function()
    if not enabled then return end

    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local now = tick()
    if now - lastCollectTime < COLLECT_COOLDOWN then
        return
    end

    local nearestShard = getNearestShard()

    if nearestShard then
        -- Ir hacia la shard más cercana
        hrp.CFrame = nearestShard.CFrame + Vector3.new(0, 3, 0)
        lastCollectTime = now
    end
end)

print("💎 AUTO SHARD COLLECTOR - Modo Inteligente Activado")
