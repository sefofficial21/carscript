-- ═══════════════════════════════════════════
-- AUTO SPAWNER GUI v57 — Delta-based groep beweging
-- ═══════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oudeGui = playerGui:FindFirstChild("AutoSpawnerGui")
if oudeGui then oudeGui:Destroy() end

-- ═══════════════════════════════════════════
-- 1. GUI
-- ═══════════════════════════════════════════

local gui = Instance.new("ScreenGui")
gui.Name = "AutoSpawnerGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 160)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "🚗 Auto Spawner"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local spawnButton = Instance.new("TextButton")
spawnButton.Size = UDim2.new(0.9, 0, 0, 35)
spawnButton.Position = UDim2.new(0.05, 0, 0.25, 0)
spawnButton.BackgroundColor3 = Color3.fromRGB(0, 170, 80)
spawnButton.BorderSizePixel = 0
spawnButton.Text = "Auto Spawnen"
spawnButton.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnButton.TextScaled = true
spawnButton.Font = Enum.Font.GothamBold
spawnButton.Parent = frame

local sitButton = Instance.new("TextButton")
sitButton.Size = UDim2.new(0.9, 0, 0, 35)
sitButton.Position = UDim2.new(0.05, 0, 0.48, 0)
sitButton.BackgroundColor3 = Color3.fromRGB(50, 120, 200)
sitButton.BorderSizePixel = 0
sitButton.Text = "Instappen"
sitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
sitButton.TextScaled = true
sitButton.Font = Enum.Font.GothamBold
sitButton.Parent = frame

local deleteButton = Instance.new("TextButton")
deleteButton.Size = UDim2.new(0.9, 0, 0, 30)
deleteButton.Position = UDim2.new(0.05, 0, 0.72, 0)
deleteButton.BackgroundColor3 = Color3.fromRGB(170, 40, 40)
deleteButton.BorderSizePixel = 0
deleteButton.Text = "Auto Verwijderen"
deleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteButton.TextScaled = true
deleteButton.Font = Enum.Font.GothamBold
deleteButton.Parent = frame

-- ═══════════════════════════════════════════
-- 2. AUTO BOUWEN
-- ═══════════════════════════════════════════

local huidigeAuto = nil
local huidigeBody = nil
local isInAuto = false
local lockConnection = nil
local autoCF = CFrame.new()
local autoParts = {}  -- {part = Part, offset = CFrame}

local function bouwAuto(spawnPos)
    if huidigeAuto then huidigeAuto:Destroy() end

    local car = Instance.new("Model")
    car.Name = "AutoVanScript"
    car.Parent = workspace
    huidigeAuto = car

    local function maakPart(naam, size, cframe, kleur)
        local p = Instance.new("Part")
        p.Name = naam
        p.Size = size
        p.CFrame = cframe
        p.Color = kleur or Color3.fromRGB(50, 50, 50)
        p.Material = Enum.Material.SmoothPlastic
        p.Anchored = true
        p.CanCollide = true
        p.Massless = true
        p.Parent = car
        return p
    end

    local WIEL_HOOGTE = 1.8
    local WIEL_BREEDTE = 1.2
    local BODY_HOOGTE = 1.2

    local wielY = (WIEL_HOOGTE / 2) + 0.5
    local bodyY = wielY + 1.3
    local basisPos = Vector3.new(spawnPos.X, bodyY, spawnPos.Z)

    local body = maakPart("Body", Vector3.new(5, BODY_HOOGTE, 8), CFrame.new(basisPos), Color3.fromRGB(30, 30, 80))
    huidigeBody = body
    autoCF = CFrame.new(basisPos)

    local wielSize = Vector3.new(WIEL_BREEDTE, WIEL_HOOGTE, WIEL_HOOGTE)
    local wielPosities = {
        FL = Vector3.new(spawnPos.X - 2.6, wielY, spawnPos.Z - 2.8),
        FR = Vector3.new(spawnPos.X + 2.6, wielY, spawnPos.Z - 2.8),
        BL = Vector3.new(spawnPos.X - 2.6, wielY, spawnPos.Z + 2.8),
        BR = Vector3.new(spawnPos.X + 2.6, wielY, spawnPos.Z + 2.8),
    }

    for naam, pos in pairs(wielPosities) do
        local w = maakPart("Wheel_" .. naam, wielSize, CFrame.new(pos), Color3.fromRGB(15, 15, 15))
        w.CanCollide = false
    end

    local lampSize = Vector3.new(1.2, 0.4, 0.2)
    local lampY = basisPos.Y
    local kL = maakPart("Koplamp_L", lampSize, CFrame.new(Vector3.new(spawnPos.X - 1.5, lampY, spawnPos.Z - 4.0)), Color3.fromRGB(255, 255, 200))
    local kR = maakPart("Koplamp_R", lampSize, CFrame.new(Vector3.new(spawnPos.X + 1.5, lampY, spawnPos.Z - 4.0)), Color3.fromRGB(255, 255, 200))
    local aL = maakPart("Achterlamp_L", lampSize, CFrame.new(Vector3.new(spawnPos.X - 1.5, lampY, spawnPos.Z + 4.0)), Color3.fromRGB(200, 0, 0))
    local aR = maakPart("Achterlamp_R", lampSize, CFrame.new(Vector3.new(spawnPos.X + 1.5, lampY, spawnPos.Z + 4.0)), Color3.fromRGB(200, 0, 0))
    kL.Material = Enum.Material.Neon
    kR.Material = Enum.Material.Neon
    aL.Material = Enum.Material.Neon
    aR.Material = Enum.Material.Neon
    kL.CanCollide = false
    kR.CanCollide = false
    aL.CanCollide = false
    aR.CanCollide = false

    local seatBlok = maakPart("SeatBlok", Vector3.new(2.0, 0.4, 2.0), CFrame.new(basisPos + Vector3.new(0, BODY_HOOGTE/2 + 0.2, 0)), Color3.fromRGB(0, 200, 0))
    seatBlok.CanCollide = false

    -- Sla offsets op als CFrame (relatief t.o.v. body)
    autoParts = {}
    local bodyCF = body.CFrame
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("BasePart") and d ~= body then
            table.insert(autoParts, {
                part = d,
                offset = bodyCF:ToObjectSpace(d.CFrame),
            })
        end
    end

    return car
end

-- ═══════════════════════════════════════════
-- 3. BEWEGING — alle onderdelen samen via offset
-- ═══════════════════════════════════════════

local MAX_SPEED = 80
local MAX_STEER = 2.5

RunService.Heartbeat:Connect(function(dt)
    if not huidigeAuto or not huidigeBody or not huidigeBody.Parent then return end

    if isInAuto then
        local throttle = 0
        local steer = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then throttle = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then throttle = -1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then steer = -1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then steer = 1 end

        local forward = autoCF.LookVector
        local move = forward * throttle * MAX_SPEED * dt
        move = Vector3.new(move.X, 0, move.Z)

        local newPos = autoCF.Position + move
        local newCF = CFrame.new(newPos) * (autoCF - autoCF.Position)

        if math.abs(throttle) > 0.1 then
            newCF = newCF * CFrame.Angles(0, -steer * MAX_STEER * dt, 0)
        end

        autoCF = newCF
        huidigeBody.CFrame = autoCF

        -- Verplaats elk onderdeel met dezelfde relatieve offset
        for _, item in ipairs(autoParts) do
            if item.part and item.part.Parent then
                item.part.CFrame = autoCF * item.offset
            end
        end
    end
end)

-- ═══════════════════════════════════════════
-- 4. INSTAP LOCK
-- ═══════════════════════════════════════════

local function startLock()
    if lockConnection then lockConnection:Disconnect() end

    lockConnection = RunService.RenderStepped:Connect(function()
        if not isInAuto or not huidigeBody or not huidigeBody.Parent then return end

        local character = player.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end

        humanoid.WalkSpeed = 0
        humanoid.JumpPower = 0
        humanoid.JumpHeight = 0
        humanoid.AutoRotate = false

        hrp.CFrame = autoCF * CFrame.new(0, BODY_HOOGTE/2 + 1.2, 0)
    end)
end

local function stopLock()
    if lockConnection then
        lockConnection:Disconnect()
        lockConnection = nil
    end

    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
            humanoid.JumpHeight = 7.2
            humanoid.AutoRotate = true
        end
    end
end

-- ═══════════════════════════════════════════
-- 5. KNOP ACTIES
-- ═══════════════════════════════════════════

spawnButton.MouseButton1Click:Connect(function()
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local spawnPos = hrp.Position + hrp.CFrame.LookVector * 10
    bouwAuto(spawnPos)

    spawnButton.Text = "✅ Gespawnd!"
    task.wait(1)
    spawnButton.Text = "Auto Spawnen"
end)

sitButton.MouseButton1Click:Connect(function()
    if not huidigeAuto or not huidigeBody then
        sitButton.Text = "❌ Geen auto!"
        task.wait(1)
        sitButton.Text = "Instappen"
        return
    end

    if not isInAuto then
        isInAuto = true
        startLock()
        sitButton.Text = "✅ Ingestapt!"
    else
        isInAuto = false
        stopLock()
        sitButton.Text = "✅ Uitgestapt!"
    end

    task.wait(1)
    sitButton.Text = "Instappen"
end)

deleteButton.MouseButton1Click:Connect(function()
    if huidigeAuto then
        isInAuto = false
        stopLock()
        huidigeAuto:Destroy()
        huidigeAuto = nil
        huidigeBody = nil
        autoParts = {}
        deleteButton.Text = "✅ Verwijderd!"
        task.wait(1)
        deleteButton.Text = "Auto Verwijderen"
    else
        deleteButton.Text = "❌ Geen auto!"
        task.wait(1)
        deleteButton.Text = "Auto Verwijderen"
    end
end)

print("✅ Auto Spawner v57 geladen! Delta-based groep beweging.")
