-- Kovak HUB v17 - Movement
-- Speed, fly, noclip, infinite jump, teleportes, waypoints, bunny hop,
-- dash, auto jump, fullbright, anti-void, acrobatic jump, FPS boost,
-- antilag, custom walkspeed, custom jump power, custom gravity.

local K = shared.Kovak
if not K then return {} end
local S = {}

-- ==================== SPEED ====================
local speedConn = nil
function S.applySpeed()
    if speedConn then speedConn:Disconnect() end
    if not K.CFG.SpeedOn then
        local h = K.getHum()
        if h then h.WalkSpeed = 16 end
        return
    end
    speedConn = K.Services.RunService.Heartbeat:Connect(function()
        local h = K.getHum()
        if not h or not K.CFG.SpeedOn then return end
        if math.abs(h.WalkSpeed - K.CFG.Speed) > 0.5 then
            h.WalkSpeed = K.CFG.Speed
        end
    end)
end

-- ==================== JUMP POWER ====================
local jumpConn = nil
function S.applyJumpPower()
    if jumpConn then jumpConn:Disconnect() end
    if not K.CFG.JumpPowerOn then return end
    jumpConn = K.Services.RunService.Heartbeat:Connect(function()
        local h = K.getHum()
        if h and K.CFG.JumpPowerOn then
            h.JumpPower = K.CFG.JumpPower
        end
    end)
end

-- ==================== GRAVITY ====================
local gravityConn = nil
function S.applyGravity()
    if gravityConn then gravityConn:Disconnect() end
    if not K.CFG.GravityOn then return end
    gravityConn = K.Services.RunService.Heartbeat:Connect(function()
        if K.CFG.GravityOn then
            K.Services.Workspace.Gravity = K.CFG.Gravity
        end
    end)
end

-- ==================== HIP HEIGHT ====================
local hipConn = nil
function S.applyHipHeight()
    if hipConn then hipConn:Disconnect() end
    if not K.CFG.HipHeightOn then return end
    hipConn = K.Services.RunService.Heartbeat:Connect(function()
        local h = K.getHum()
        if h and K.CFG.HipHeightOn then
            h.HipHeight = K.CFG.HipHeight
        end
    end)
end

-- ==================== INFINITE JUMP ====================
local ijConn = nil
function S.toggleInfJump(on)
    if ijConn then ijConn:Disconnect() ijConn = nil end
    if not on then return end
    ijConn = K.Services.UIS.JumpRequest:Connect(function()
        local h = K.getHum()
        if h and K.CFG.InfJump then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

-- ==================== FLY ====================
local flyBV = nil
local flyBG = nil
local flyConn = nil
local flyVel = Vector3.zero

function S.startFly()
    local my = K.getHRP()
    if not my then return end
    flyVel = Vector3.zero
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = my
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 2000
    flyBG.D = 100
    flyBG.Parent = my
    flyConn = K.Services.RunService.RenderStepped:Connect(function()
        if not K.CFG.Fly then return end
        local h = K.getHRP()
        if not h then return end
        local cam = K.Services.Workspace.CurrentCamera
        local hm = K.getHum()
        if not cam or not hm then return end
        local tv = Vector3.zero
        if hm.MoveDirection.Magnitude > 0.08 then
            local cl = cam.CFrame:VectorToObjectSpace(hm.MoveDirection)
            local fw = -cl.Z
            local st = cl.X
            if math.abs(fw) > 0.05 or math.abs(st) > 0.05 then
                tv = (cam.CFrame.LookVector * fw + cam.CFrame.RightVector * st).Unit * K.CFG.FlySpeed * math.min(hm.MoveDirection.Magnitude, 1)
            end
        end
        if not K.Services.UIS.TouchEnabled then
            if K.Services.UIS:IsKeyDown(Enum.KeyCode.Space) then
                tv += Vector3.new(0, K.CFG.FlySpeed, 0)
            end
            if K.Services.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                tv -= Vector3.new(0, K.CFG.FlySpeed, 0)
            end
        end
        if tv.Magnitude < 0.5 then tv = Vector3.zero end
        flyVel = flyVel:Lerp(tv, K.CFG.FlySmooth)
        if flyVel.Magnitude < 0.1 then flyVel = Vector3.zero end
        flyBV.Velocity = flyVel
        flyBG.CFrame = CFrame.new(h.Position, h.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z))
    end)
end

function S.stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    if flyConn then flyConn:Disconnect() flyConn = nil end
    flyVel = Vector3.zero
end

-- ==================== NOCLIP ====================
local noclipConn = nil
function S.toggleNoclip(on)
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if not on then return end
    noclipConn = K.Services.RunService.Stepped:Connect(function()
        if not K.CFG.Noclip then return end
        local c = K.LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end)
end

-- ==================== FULLBRIGHT ====================
local fbRestore = nil
function S.toggleFullbright(on)
    if on then
        fbRestore = {
            Ambient = K.Services.Lighting.Ambient,
            OutdoorAmbient = K.Services.Lighting.OutdoorAmbient,
            Brightness = K.Services.Lighting.Brightness,
            ClockTime = K.Services.Lighting.ClockTime,
        }
        K.Services.Lighting.Ambient = Color3.fromRGB(180, 180, 180)
        K.Services.Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
        K.Services.Lighting.Brightness = 3
        K.Services.Lighting.ClockTime = 14
    else
        if fbRestore then
            for k, v in pairs(fbRestore) do
                K.Services.Lighting[k] = v
            end
            fbRestore = nil
        end
    end
end

-- ==================== AUTO JUMP ====================
local autoJumpConn = nil
function S.toggleAutoJump(on)
    if autoJumpConn then autoJumpConn:Disconnect() autoJumpConn = nil end
    if not on then return end
    autoJumpConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoJump then return end
        local h = K.getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
end

-- ==================== BUNNY HOP ====================
local bunnyConn = nil
function S.toggleBunnyHop(on)
    if bunnyConn then bunnyConn:Disconnect() bunnyConn = nil end
    if not on then return end
    bunnyConn = K.Services.UIS.JumpRequest:Connect(function()
        if K.CFG.BunnyHop then
            local h = K.getHum()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)
end

-- ==================== ACROBATIC JUMP ====================
local acroConn = nil
function S.toggleAcrobaticJump(on)
    if acroConn then acroConn:Disconnect() acroConn = nil end
    if not on then return end
    acroConn = K.Services.UIS.JumpRequest:Connect(function()
        if K.CFG.AcrobaticJump then
            local h = K.getHum()
            if h then
                h:ChangeState(Enum.HumanoidStateType.Jumping)
                local hrp = K.getHRP()
                if hrp then
                    local bv = Instance.new("BodyAngularVelocity")
                    bv.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                    bv.AngularVelocity = Vector3.new(0, 20, 0)
                    bv.Parent = hrp
                    task.delay(1, function() bv:Destroy() end)
                end
            end
        end
    end)
end

-- ==================== FPS BOOST ====================
local fpsRestore = nil
function S.toggleFPSBoost(on)
    if on then
        fpsRestore = {
            QualityLevel = settings().Rendering.QualityLevel,
            GlobalShadows = K.Services.Lighting.GlobalShadows,
            FogEnd = K.Services.Lighting.FogEnd,
        }
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            K.Services.Lighting.GlobalShadows = false
            K.Services.Lighting.FogEnd = 9e9
        end)
        for _, v in ipairs(K.Services.Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                pcall(function() v.Enabled = false end)
            end
        end
    else
        if fpsRestore then
            pcall(function()
                settings().Rendering.QualityLevel = fpsRestore.QualityLevel
                K.Services.Lighting.GlobalShadows = fpsRestore.GlobalShadows
                K.Services.Lighting.FogEnd = fpsRestore.FogEnd
            end)
            fpsRestore = nil
        end
    end
end

-- ==================== ANTILAG ====================
function S.toggleAntilag(on)
    if on then
        pcall(function()
            K.Services.Lighting.GlobalShadows = false
            K.Services.Lighting.FogEnd = 9e9
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    end
end

-- ==================== TELEPORTES ====================
local SECRET_LOCATIONS = {
    ["Black Box (Death Counter / Atomic Slash)"] = Vector3.new(0, 150, 0),
    ["Destructive Cyborg Arms (East Void)"] = Vector3.new(800, 50, 0),
    ["Mountain Opening (North Boundary)"] = Vector3.new(0, 300, -800),
    ["Under Map (Tunnels)"] = Vector3.new(0, -50, 0),
}

function S.tpSecret(name)
    local pos = SECRET_LOCATIONS[name]
    if pos then
        K.safeTeleport(pos)
        K.notify("Kovak HUB", "TP: " .. name, 2)
    end
end

function S.tpToPlayer(targetName)
    local target = K.Services.Players:FindFirstChild(targetName)
    if target and target.Character then
        local thrp = K.getRoot(target.Character)
        local my = K.getHRP()
        if thrp and my then
            my.CFrame = thrp.CFrame + Vector3.new(0, 3, 0)
        end
    end
end

-- ==================== WAYPOINTS ====================
function S.saveWaypoint(name)
    K.saveWaypoint(name)
end

function S.teleportWaypoint(name)
    K.teleportWaypoint(name)
end

function S.listWaypoints()
    return K.listWaypoints()
end

function S.deleteWaypoint(name)
    K.deleteWaypoint(name)
end

-- ==================== DASH ====================
function S.dashFwd() K.fireQ() end
function S.dashBack() K.dash("back") end
function S.dashSide() K.dash("side") end

-- ==================== AFK SAFE ZONE ====================
local afkSafeConn = nil
local afkPlatform = nil
function S.toggleAFKSafeZone(on)
    if afkSafeConn then afkSafeConn:Disconnect() afkSafeConn = nil end
    if afkPlatform then afkPlatform:Destroy() afkPlatform = nil end
    if not on then return end
    afkPlatform = Instance.new("Part")
    afkPlatform.Size = Vector3.new(20, 1, 20)
    afkPlatform.Position = Vector3.new(0, 500, 0)
    afkPlatform.Anchored = true
    afkPlatform.Transparency = 1
    afkPlatform.CanCollide = true
    afkPlatform.Parent = K.Services.Workspace
    afkSafeConn = K.Services.RunService.Heartbeat:Connect(function()
        local hrp = K.getHRP()
        if hrp then hrp.CFrame = CFrame.new(0, 505, 0) end
    end)
end

-- ==================== INIT ====================
K.Services.UIS.JumpRequest:Connect(function()
    if K.CFG.InfJump then
        local h = K.getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

return S
