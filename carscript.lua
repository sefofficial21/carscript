-- ═══════════════════════════════════════════
-- AUTO SPAWNER GUI v48 — Echte seat + fallback lock
-- ═══════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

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
local huidigeSeat = nil
local isInAuto = false
local autoWeld = nil
local lockConnection = nil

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
        p.Anchored = false
        p.CanCollide = true
        p.Massless = false
        p.Parent = car
        return p
    end

    local function weld(a, b)
        local w = Instance.new("WeldConstraint")
        w.Part0 = a
        w.Part1 = b
        w.Parent = a
    end

    local WIEL_HOOGTE = 1.8
    local WIEL_BREEDTE = 1.2
    local BODY_HOOGTE = 1.2
    local BALLAST_HOOGTE = 0.4

    local wielY = (WIEL_HOOGTE / 2) + 0.5
    local bodyY = wielY + 1.3
    local ballastY = bodyY - 0.8

    local basisPos = Vector3.new(spawnPos.X, bodyY, spawnPos.Z)

    local body = maakPart("Body", Vector3.new(5, BODY_HOOGTE, 8), CFrame.new(basisPos), Color3.fromRGB(30, 30, 80))
    body.CustomPhysicalProperties = PhysicalProperties.new(3, 0.5, 0.5, 1, 1)
    huidigeBody = body

    local ballast = maakPart("Ballast", Vector3.new(4.5, BALLAST_HOOGTE, 7), CFrame.new(Vector3.new(spawnPos.X, ballastY, spawnPos.Z)), Color3.fromRGB(20, 20, 60))
    ballast.CustomPhysicalProperties = PhysicalProperties.new(15, 0.5, 0.5, 1, 1)
    weld(body, ballast)

    local wielSize = Vector3.new(WIEL_BREEDTE, WIEL_HOOGTE, WIEL_HOOGTE)
    local wielKleur = Color3.fromRGB(15, 15, 15)

    local wielPosities = {
        FL = Vector3.new(spawnPos.X - 2.6, wielY, spawnPos.Z - 2.8),
        FR = Vector3.new(spawnPos.X + 2.6, wielY, spawnPos.Z - 2.8),
        BL = Vector3.new(spawnPos.X - 2.6, wielY, spawnPos.Z + 2.8),
        BR = Vector3.new(spawnPos.X + 2.6, wielY, spawnPos.Z + 2.8),
    }

    for naam, pos in pairs(wielPosities) do
        local w = maakPart("Wheel_" .. naam, wielSize, CFrame.new(pos), wielKleur)
        w.CanCollide = false
        w.Massless = true
        weld(body, w)
    end

    local voorLampKleur = Color3.fromRGB(255, 255, 200)
    local achterLampKleur = Color3.fromRGB(200, 0, 0)

    local lampSize = Vector3.new(1.2, 0.4, 0.2)
    local lampY = basisPos.Y
    local lampZVoor = spawnPos.Z - 4.0
    local lampZAchter = spawnPos.Z + 4.0

    local koplampL = maakPart("Koplamp_L", lampSize, CFrame.new(Vector3.new(spawnPos.X - 1.5, lampY, lampZVoor)), voorLampKleur)
    local koplampR = maakPart("Koplamp_R", lampSize, CFrame.new(Vector3.new(spawnPos.X + 1.5, lampY, lampZVoor)), voorLampKleur)
    local achterlampL = maakPart("Achterlamp_L", lampSize, CFrame.new(Vector3.new(spawnPos.X - 1.5, lampY, lampZAchter)), achterlampKleur)
    local achterlampR = maakPart("Achterlamp_R", lampSize, CFrame.new(Vector3.new(spawnPos.X + 1.5, lampY, lampZAchter)), achterlampKleur)

    for _, lamp in ipairs({koplampL, koplampR, achterlampL, achterlampR}) do
        lamp.Material = Enum.Material.Neon
        lamp.CanCollide = false
        lamp.Massless = true
        weld(body, lamp)
    end

    -- ECHTE VehicleSeat
    local seat = Instance.new("VehicleSeat")
    seat.Name = "VehicleSeat"
    seat.Size = Vector3.new(2.4, 0.5, 2.4)
    seat.CFrame = CFrame.new(basisPos + Vector3.new(0, BODY_HOOGTE/2 + 0.25, 0))
    seat.Color = Color3.fromRGB(0, 200, 0)
    seat.Anchored = false
    seat.CanCollide = true
    seat.Massless = false
    seat.Parent = car
    weld(body, seat)
    huidigeSeat = seat

    local att = Instance.new("Attachment")
    att.Parent = body
    att.WorldPosition = body.Position

    local linearVel = Instance.new("LinearVelocity")
    linearVel.Attachment0 = att
    linearVel.Parent = body
    linearVel.MaxForce = 100000
    linearVel.VectorVelocity = Vector3.new(0, 0, 0)
    linearVel.RelativeTo = Enum.ActuatorRelativeTo.World

    local angularVel = Instance.new("AngularVelocity")
    angularVel.Attachment0 = att
    angularVel.Parent = body
    angularVel.MaxTorque = 100000
    angularVel.AngularVelocity = Vector3.new(0, 0, 0)
    angularVel.RelativeTo = Enum.ActuatorRelativeTo.World

    local MAX_SPEED = 80
    local MAX_STEER = 2.5

    RunService.Heartbeat:Connect(function()
        if not body or not body.Parent then return end
        if not seat or not seat.Parent then return end

        local throttle = seat.ThrottleFloat
        local steer = seat.SteerFloat

        local forward = body.CFrame.LookVector
        local vel = forward * throttle * MAX_SPEED
        vel = Vector3.new(vel.X, 0, vel.Z)
        linearVel.VectorVelocity = vel

        if math.abs(throttle) > 0.1 then
            angularVel.AngularVelocity = Vector3.new(0, -steer * MAX_STEER, 0)
        else
            angularVel.AngularVelocity = Vector3.new(0, 0, 0)
        end

        if seat.Occupant then
            koplampL.Color = voorLampKleur
            koplampR.Color = voorLampKleur
            if throttle < -0.1 or math.abs(throttle) < 0.1 then
                achterlampL.Color = Color3.fromRGB(255, 0, 0)
                achterlampR.Color = Color3.fromRGB(255, 0, 0)
            else
                achterlampL.Color = Color3.fromRGB(180, 0, 0)
                achterlampR.Color = Color3.fromRGB(180, 0, 0)
            end
        else
            koplampL.Color = Color3.fromRGB(30, 30, 30)
            koplampR.Color = Color3.fromRGB(30, 30, 30)
            achterlampL.Color = Color3.fromRGB(40, 0, 0)
            achterlampR.Color = Color3.fromRGB(40, 0, 0)
        end
    end)

    return car
end

-- ═══════════════════════════════════════════
-- 3. FALLBACK LOCK (als Sit faalt)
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
        humanoid.PlatformStand = true

        hrp.CFrame = huidigeBody.CFrame * CFrame.new(0, BODY_HOOGTE/2 + 1.0, 0)
    end)
end

local function stopLock()
    if lockConnection then
        lockConnection:Disconnect()
        lockConnection = nil
    end
    if autoWeld then
        autoWeld:Destroy()
        autoWeld = nil
    end

    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
            humanoid.JumpPower = 50
            humanoid.JumpHeight = 7.2
            humanoid.AutoRotate = true
            humanoid.PlatformStand = false
        end
    end
end

-- ═══════════════════════════════════════════
-- 4. KNOP ACTIES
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
    if not huidigeAuto or not huidigeSeat then
        sitButton.Text = "❌ Geen auto!"
        task.wait(1)
        sitButton.Text = "Instappen"
        return
    end

    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    if not isInAuto then
        -- Probeer eerst de echte Seat
        huidigeSeat:Sit(humanoid)
        -- En start altijd de fallback lock
        isInAuto = true
        startLock()
        sitButton.Text = "✅ Ingestapt!"
    else
        huidigeSeat:Sit(nil)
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
        if huidigeSeat then
            pcall(function()
                huidigeSeat:Sit(nil)
            end)
        end
        huidigeAuto:Destroy()
        huidigeAuto = nil
        huidigeBody = nil
        huidigeSeat = nil
        deleteButton.Text = "✅ Verwijderd!"
        task.wait(1)
        deleteButton.Text = "Auto Verwijderen"
    else
        deleteButton.Text = "❌ Geen auto!"
        task.wait(1)
        deleteButton.Text = "Auto Verwijderen"
    end
end)

print("✅ Auto Spawner v48 geladen! Instappen + fallback lock + verwijderen.")
