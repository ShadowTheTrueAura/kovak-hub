-- Kovak HUB v18 - Troll
-- Hierarquia: EXECUTOR > ADMIN > VIP > PREMIUM > FREE
-- Cada classe só trolla classes MENORES que ela.

local K = shared.Kovak
if not K then return {} end
local S = {}

-- ==================== VERIFICAÇÃO DE HIERARQUIA ====================
local function canTroll(target)
    if not target then return false end
    local myTier = K.KEY_CLASS or "FREE"
    local targetTier = K.DETECTED_TIERS[target.Name] or "FREE"
    local myLevel = K.ClassOrder[myTier] or 0
    local targetLevel = K.ClassOrder[targetTier] or 0
    -- Só pode trollar se for ESTRITAMENTE maior
    return myLevel > targetLevel
end

-- Helper para notificação de erro
local function noPerm()
    K.notify("Kovak HUB", "Sem permissão - classe alvo é maior ou igual", 3)
end

-- ==================== EXPLODE ====================
function S.explodePlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    local hum = char:FindFirstChild("Humanoid")
    if hrp and hum then
        hum.Health = 0
        hrp.AssemblyLinearVelocity = Vector3.new(0, 5000, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(5000, 5000, 5000)
    end
end

-- ==================== KILL ====================
function S.killPlayer(target)
    if not canTroll(target) then noPerm() return end
    local hum = target.Character and target.Character:FindFirstChild("Humanoid")
    if hum then hum.Health = 0 end
end

-- ==================== JUMPSCARE ====================
function S.jumpscarePlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    if not hrp then return end
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 800, 0, 800)
    bb.StudsOffset = Vector3.new(0, 5, 0)
    bb.AlwaysOnTop = true
    bb.Parent = hrp
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, 0, 1, 0)
    img.BackgroundTransparency = 1
    img.Image = "rbxassetid://114892148816182"
    img.Parent = bb
    task.delay(2, function() bb:Destroy() end)
end

-- ==================== BRING ====================
function S.bringPlayer(target)
    if not canTroll(target) then noPerm() return end
    local my = K.getHRP()
    local thrp = target.Character and K.getRoot(target.Character)
    if my and thrp then
        thrp.CFrame = my.CFrame + Vector3.new(0, 3, 0)
    end
end

-- ==================== FREEZE ====================
function S.freezePlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    if hrp then
        hrp.Anchored = true
        task.delay(3, function() if hrp then hrp.Anchored = false end end)
    end
end

-- ==================== ORBIT ====================
function S.orbitPlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    if hrp then
        task.spawn(function()
            local start = tick()
            while tick() - start < 5 do
                hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(30), 0)
                task.wait(0.05)
            end
        end)
    end
end

-- ==================== TRASHCAN ====================
function S.trashcanPlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    local hum = char:FindFirstChild("Humanoid")
    if hrp and hum then
        hrp.CFrame = CFrame.new(0, 500, 0)
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        local bp = Instance.new("BodyPosition")
        bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bp.Position = Vector3.new(0, 500, 0)
        bp.Parent = hrp
        task.delay(5, function()
            bp:Destroy()
            if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
        end)
    end
end

-- ==================== RAINBOW ====================
function S.rainbowPlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if not hum then return end
    local bc = hum:FindFirstChildOfClass("BodyColors")
    if not bc then return end
    task.spawn(function()
        local start = tick()
        while tick() - start < 8 do
            local t = tick()
            local c = Color3.new((math.sin(t) + 1) / 2, (math.sin(t + 2) + 1) / 2, (math.sin(t + 4) + 1) / 2)
            bc.HeadColor3 = c bc.TorsoColor3 = c
            bc.LeftArmColor3 = c bc.RightArmColor3 = c
            bc.LeftLegColor3 = c bc.RightLegColor3 = c
            task.wait(0.1)
        end
    end)
end

-- ==================== SPINBOT ====================
function S.spinbotPlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    if hrp then
        task.spawn(function()
            local start = tick()
            while tick() - start < 5 do
                hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(45), 0)
                task.wait(0.02)
            end
        end)
    end
end

-- ==================== SIT ON HEAD ====================
function S.sitOnHead(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    local my = K.getHRP()
    if hrp and my then
        my.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 5, 0))
    end
end

-- ==================== FLING ====================
function S.flingPlayer(target)
    if not canTroll(target) then noPerm() return end
    local char = target.Character
    if not char then return end
    local hrp = K.getRoot(char)
    if hrp then
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.new(1e5, 1e5, 1e5)
        bv.Parent = hrp
        task.delay(1, function() bv:Destroy() end)
    end
end

-- ==================== HELPER: LISTAR QUEM PODE TROLLAR ====================
function S.getTrollablePlayers()
    local list = {}
    local myLevel = K.ClassOrder[K.KEY_CLASS] or 0
    for _, p in ipairs(K.Services.Players:GetPlayers()) do
        if p ~= K.LocalPlayer then
            local tier = K.DETECTED_TIERS[p.Name] or "FREE"
            if myLevel > (K.ClassOrder[tier] or 0) then
                table.insert(list, {plr = p, tier = tier})
            end
        end
    end
    return list
end

return S
