-- Kovak HUB v17 - Executor
-- Pacote de animações divinas (walk, fly, idle), aura, trail,
-- invisibilidade real, instinto permanente e custom animation IDs.

local K = shared.Kovak
if not K then return {} end
local S = {}

-- ==================== CARREGAMENTO DE ANIMAÇÕES ====================
local function playAnim(id, priority)
    local c = K.LocalPlayer.Character
    if not c then return end
    local h = c:FindFirstChild("Humanoid")
    if not h then return end
    local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
    local anim = Instance.new("Animation")
    anim.AnimationId = id
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if ok and track then
        track.Priority = priority or Enum.AnimationPriority.Movement
        track.Looped = true
        pcall(function() track:Play() end)
        return track
    end
end

-- ==================== PACOTE DE ANIMAÇÕES ====================
local walkTrack = nil
local flyTrack = nil
local idleTrack = nil
local flyConn = nil

function S.startExecutorAnims()
    if not K.canUse("EXECUTOR") then return end
    walkTrack = playAnim(K.CFG.ExecWalkId, Enum.AnimationPriority.Movement)
    idleTrack = playAnim(K.CFG.ExecIdleId, Enum.AnimationPriority.Idle)
    flyConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Fly then
            if flyTrack then flyTrack:Stop() flyTrack = nil end
            return
        end
        local h = K.getHum()
        if h and h.MoveDirection.Magnitude > 0.5 then
            if not flyTrack or not flyTrack.IsPlaying then
                flyTrack = playAnim(K.CFG.ExecFlyId, Enum.AnimationPriority.Action)
            end
        else
            if flyTrack and flyTrack.IsPlaying then
                flyTrack:Stop()
                flyTrack = nil
            end
        end
    end)
end

function S.stopExecutorAnims()
    if walkTrack then walkTrack:Stop() walkTrack = nil end
    if flyTrack then flyTrack:Stop() flyTrack = nil end
    if idleTrack then idleTrack:Stop() idleTrack = nil end
    if flyConn then flyConn:Disconnect() flyConn = nil end
end

-- ==================== CUSTOM ANIMATION IDs ====================
function S.setWalkId(id) K.CFG.ExecWalkId = id end
function S.setFlyId(id) K.CFG.ExecFlyId = id end
function S.setIdleId(id) K.CFG.ExecIdleId = id end

-- ==================== AURA ====================
local execHL = nil
function S.createAura()
    if not K.canUse("EXECUTOR") then return end
    local c = K.LocalPlayer.Character
    if not c then return end
    if execHL then execHL:Destroy() end
    execHL = Instance.new("Highlight")
    execHL.FillColor = K.ClassColors.EXECUTOR
    execHL.FillTransparency = 0.5
    execHL.OutlineColor = Color3.new(1, 1, 1)
    execHL.OutlineTransparency = 0.2
    execHL.Parent = c
end

-- ==================== TRAIL ====================
local trailAtt = nil
local trail = nil
function S.createTrail()
    if not K.canUse("EXECUTOR") then return end
    local my = K.getHRP()
    if not my then return end
    trailAtt = Instance.new("Attachment")
    trailAtt.Parent = my
    trail = Instance.new("Trail")
    trail.Attachment0 = trailAtt
    trail.Attachment1 = trailAtt
    trail.Color = ColorSequence.new(K.ClassColors.EXECUTOR)
    trail.Lifetime = 0.5
    trail.Parent = my
end

-- ==================== INVISIBILIDADE REAL ====================
local invisConn = nil
local invisHL = nil
function S.startRealInvis(on)
    if not K.canUse("EXECUTOR") then return end
    if not on then
        local c = K.LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Transparency = 0
                    p.CanCollide = true
                end
            end
        end
        if invisHL then invisHL:Destroy() invisHL = nil end
        if invisConn then invisConn:Disconnect() invisConn = nil end
        return
    end
    invisConn = K.Services.RunService.Heartbeat:Connect(function()
        local c = K.LocalPlayer.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Transparency = 1
                p.CanCollide = false
                p.CanQuery = false
                p.CanTouch = false
            end
        end
        if not invisHL then
            invisHL = Instance.new("Highlight")
            invisHL.Name = "KovakInvis"
            invisHL.FillTransparency = 1
            invisHL.OutlineTransparency = 1
            invisHL.Parent = c
        end
        local h = K.getHum()
        if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
    end)
end

-- ==================== INSTINTO PERMANENTE ====================
function S.enablePermanentInstinct()
    if not K.canUse("EXECUTOR") then return end
    K.CFG.Instinct = true
    shared.Kovak.modules.combat.startInstinct()
end

-- ==================== INIT ====================
task.spawn(function()
    task.wait(1)
    S.createAura()
    S.createTrail()
end)

return S
