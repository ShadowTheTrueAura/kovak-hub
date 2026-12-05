-- Kovak HUB v17 - Combat
-- Sistema completo de combate com targeting, kill aura, aimbot,
-- defesa automática, instinto, combo, hitbox, desync, under enemy,
-- underground, autofarm, autokill e dezenas de funções auxiliares.

local K = shared.Kovak
if not K then return {} end
local S = {}

-- ==================== TARGETING ====================
local function getBestTarget(mode, range)
    if mode == "Lowest HP" then
        return K.getLowestHpEnemy(range)
    elseif mode == "Highest HP" then
        return K.getHighestHpEnemy(range)
    elseif mode == "Farthest" then
        return K.getFarthestEnemy(range)
    elseif mode == "Priority" then
        return K.getPriorityTarget(range)
    end
    return K.closestEnemy(range)
end

-- ==================== KILL AURA ====================
local auraConn = nil
function S.startKillAura()
    if auraConn then auraConn:Disconnect() end
    auraConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.KillAura then return end
        local my = K.getHRP()
        if not my then return end
        local enemies = K.getEnemiesInRange(K.CFG.AuraRange)
        if #enemies == 0 then return end
        local t = enemies[1]
        local targetPos = t.hrp.Position
        my.CFrame = CFrame.new(targetPos + (targetPos - my.Position).Unit * 2, targetPos)
        task.wait(0.02)
        K.m1()
    end)
end

function S.stopKillAura()
    if auraConn then auraConn:Disconnect() auraConn = nil end
end

-- ==================== AIMBOT ====================
local aimConn = nil
function S.startAimbot()
    if aimConn then aimConn:Disconnect() end
    aimConn = K.Services.RunService.RenderStepped:Connect(function()
        if not K.CFG.Aimbot then return end
        local cam = K.Services.Workspace.CurrentCamera
        if not cam then return end
        local target = getBestTarget(K.CFG.AimbotMode or "Closest", K.CFG.AimbotFOV or 360)
        if target then
            cam.CFrame = CFrame.new(cam.CFrame.Position, target.hrp.Position)
        end
    end)
end

function S.stopAimbot()
    if aimConn then aimConn:Disconnect() aimConn = nil end
end

-- ==================== AUTO PARRY / BLOCK / COUNTER ====================
local parryConn = nil
local blockConn = nil
local counterConn = nil

function S.startAutoParry()
    if parryConn then parryConn:Disconnect() end
    parryConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoParry then return end
        for _, e in ipairs(K.getEnemiesInRange(12)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("punch") or n:find("m1") or n:find("attack") then
                        K.key(Enum.KeyCode.F)
                        task.wait(0.05)
                        break
                    end
                end
            end
        end
    end)
end

function S.startAutoBlock()
    if blockConn then blockConn:Disconnect() end
    blockConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoBlock then return end
        if K.closestEnemy(15) then
            pcall(function()
                K.Services.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
            end)
        end
    end)
end

function S.startAutoCounter()
    if counterConn then counterConn:Disconnect() end
    counterConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoCounter then return end
        if K.closestEnemy(10) then
            K.m1()
            task.wait(0.1)
        end
    end)
end

function S.stopAutoParry()
    if parryConn then parryConn:Disconnect() parryConn = nil end
end

function S.stopAutoBlock()
    if blockConn then blockConn:Disconnect() blockConn = nil end
end

function S.stopAutoCounter()
    if counterConn then counterConn:Disconnect() counterConn = nil end
end

-- ==================== AUTO EVADE ====================
local evadeConn = nil
function S.startAutoEvade()
    if evadeConn then evadeConn:Disconnect() end
    evadeConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoEvade then return end
        for _, e in ipairs(K.getEnemiesInRange(K.CFG.EvadeRange or 8)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("punch") or n:find("m1") or n:find("attack") then
                        K.key(Enum.KeyCode.Q)
                        task.wait(0.15)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopAutoEvade()
    if evadeConn then evadeConn:Disconnect() evadeConn = nil end
end

-- ==================== INSTINTO SUPERIOR ====================
local instinctConn = nil
function S.startInstinct()
    if instinctConn then instinctConn:Disconnect() end
    instinctConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Instinct then return end
        for _, e in ipairs(K.getEnemiesInRange(20)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("punch") or n:find("m1") or n:find("attack") or n:find("ultimate") then
                        local my = K.getHRP()
                        if my then
                            local dir = (my.Position - e.hrp.Position).Unit
                            local perp = dir:Cross(Vector3.new(0, 1, 0)).Unit
                            my.CFrame = my.CFrame + perp * 8
                            K.key(Enum.KeyCode.Q)
                            task.wait(0.08)
                        end
                        break
                    end
                end
            end
        end
    end)
end

function S.stopInstinct()
    if instinctConn then instinctConn:Disconnect() instinctConn = nil end
end

-- ==================== AUTO COMBO ====================
local comboConn = nil
function S.startAutoCombo()
    if comboConn then comboConn:Disconnect() end
    comboConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoCombo then return end
        local my = K.getHRP()
        local e = K.closestEnemy(9)
        if not my or not e then return end
        my.CFrame = CFrame.new(e.hrp.Position - e.hrp.CFrame.LookVector * 3 + Vector3.new(0, 2, 0), e.hrp.Position)
        task.wait(0.04)
        for _ = 1, 3 do K.m1() task.wait(0.18) end
        K.holdM1(0.3)
        task.wait(0.2)
    end)
end

function S.stopAutoCombo()
    if comboConn then comboConn:Disconnect() comboConn = nil end
end

-- ==================== HITBOX EXPANDER ====================
local hitboxConn = nil
function S.toggleHitbox(on)
    if hitboxConn then hitboxConn:Disconnect() hitboxConn = nil end
    if not on then return end
    hitboxConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Hitbox then return end
        for _, e in ipairs(K.getEnemiesInRange(500)) do
            for _, p in ipairs(e.char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                    p.Size = Vector3.new(K.CFG.HitboxSize, K.CFG.HitboxSize, K.CFG.HitboxSize)
                    p.Transparency = 0.4
                    p.CanCollide = false
                end
            end
        end
    end)
end

-- ==================== DESYNC ====================
local desyncConn = nil
function S.toggleDesync(on)
    if desyncConn then desyncConn:Disconnect() desyncConn = nil end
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
        return
    end
    desyncConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Desync then return end
        local c = K.LocalPlayer.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Transparency = 1
                p.CanCollide = false
            end
        end
    end)
end

-- ==================== UNDER ENEMY (DUELO) ====================
local underBP = nil
local underConn = nil
function S.startUnderEnemy()
    if underBP then underBP:Destroy() end
    if underConn then underConn:Disconnect() end
    local my = K.getHRP()
    if not my then return end
    underBP = Instance.new("BodyPosition")
    underBP.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    underBP.D = 900
    underBP.P = 15000
    underBP.Parent = my
    underConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.UnderEnemy then
            if underBP then underBP:Destroy() underBP = nil end
            if underConn then underConn:Disconnect() underConn = nil end
            return
        end
        local e = K.closestEnemy(70)
        if not e then return end
        local base = e.hrp.Position
        if K.CFG.UnderBehind then base = base - e.hrp.CFrame.LookVector * 3 end
        underBP.Position = Vector3.new(base.X, base.Y - K.CFG.UnderDist, base.Z)
    end)
end

function S.stopUnderEnemy()
    if underBP then underBP:Destroy() underBP = nil end
    if underConn then underConn:Disconnect() underConn = nil end
end

-- ==================== UNDERGROUND ====================
local undergroundBP = nil
local undergroundConn = nil
function S.startUnderground()
    if undergroundBP then undergroundBP:Destroy() end
    if undergroundConn then undergroundConn:Disconnect() end
    K.disableVoid()
    local my = K.getHRP()
    if not my then return end
    undergroundBP = Instance.new("BodyPosition")
    undergroundBP.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    undergroundBP.D = 900
    undergroundBP.P = 15000
    undergroundBP.Parent = my
    undergroundConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Underground then
            if undergroundBP then undergroundBP:Destroy() undergroundBP = nil end
            if undergroundConn then undergroundConn:Disconnect() undergroundConn = nil end
            K.enableVoid()
            return
        end
        local e = K.closestEnemy(70)
        if not e then return end
        local base = e.hrp.Position
        undergroundBP.Position = Vector3.new(base.X, base.Y - K.CFG.UndergroundDepth, base.Z)
    end)
end

function S.stopUnderground()
    if undergroundBP then undergroundBP:Destroy() undergroundBP = nil end
    if undergroundConn then undergroundConn:Disconnect() undergroundConn = nil end
    K.enableVoid()
end

-- ==================== AUTO FARM ====================
local farmConn = nil
function S.startAutoFarm()
    if farmConn then farmConn:Disconnect() end
    farmConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoFarm then return end
        local my = K.getHRP()
        if not my then return end
        local target
        if K.CFG.AutoFarmMode == "Lowest HP" then
            target = K.getLowestHpEnemy(100)
        else
            target = K.closestEnemy(100)
        end
        if not target then return end
        local base = target.hrp.Position
        if K.CFG.AutoFarmBehind then base = base - target.hrp.CFrame.LookVector * 3 end
        my.CFrame = CFrame.new(Vector3.new(base.X, base.Y - K.CFG.AutoFarmDepth, base.Z), base)
        if K.CFG.AutoFarmInvis then
            for _, p in ipairs(K.LocalPlayer.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.Transparency = 1 end
            end
        end
        task.wait(0.05)
        K.m1()
    end)
end

function S.stopAutoFarm()
    if farmConn then farmConn:Disconnect() farmConn = nil end
end

-- ==================== AUTO KILL ====================
local autoKillConn = nil
function S.startAutoKill()
    if autoKillConn then autoKillConn:Disconnect() end
    autoKillConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoKill then return end
        local my = K.getHRP()
        if not my then return end
        local target = K.closestEnemy(K.CFG.AutoKillRange)
        if target then
            my.CFrame = CFrame.new(target.hrp.Position + Vector3.new(0, 2, 0), target.hrp.Position)
            task.wait(0.05)
            K.m1()
            task.wait(0.15)
        end
    end)
end

function S.stopAutoKill()
    if autoKillConn then autoKillConn:Disconnect() autoKillConn = nil end
end

-- ==================== DASH TP ====================
local dashTPConn = nil
function S.startDashTP()
    if dashTPConn then dashTPConn:Disconnect() end
    dashTPConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.DashTP then return end
        local target = K.closestEnemy(100)
        if target then
            local bp = Instance.new("BodyPosition")
            bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bp.Position = target.hrp.Position
            bp.Parent = K.getHRP()
            task.delay(0.1, function() bp:Destroy() end)
        end
    end)
end

function S.stopDashTP()
    if dashTPConn then dashTPConn:Disconnect() dashTPConn = nil end
end

-- ==================== AUTO ULT ====================
local ultConn = nil
function S.startAutoUlt()
    if ultConn then ultConn:Disconnect() end
    ultConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoUlt then return end
        if K.closestEnemy(20) then K.key(Enum.KeyCode.G) task.wait(1) end
    end)
end

function S.stopAutoUlt()
    if ultConn then ultConn:Disconnect() ultConn = nil end
end

-- ==================== AUTO AWAKENING ====================
local awakenConn = nil
function S.startAutoAwakening()
    if awakenConn then awakenConn:Disconnect() end
    awakenConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoAwakening then return end
        if K.closestEnemy(15) then K.key(Enum.KeyCode.Y) task.wait(1.5) end
    end)
end

function S.stopAutoAwakening()
    if awakenConn then awakenConn:Disconnect() awakenConn = nil end
end

-- ==================== INSTANT DOWNSLAM ====================
local downslamConn = nil
function S.startInstantDownslam()
    if downslamConn then downslamConn:Disconnect() end
    downslamConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.InstantDownslam then return end
        for _, e in ipairs(K.getEnemiesInRange(15)) do
            local h = e.hum
            if h and (h:GetState() == Enum.HumanoidStateType.Ragdoll or h:GetState() == Enum.HumanoidStateType.FallingDown) then
                K.key(Enum.KeyCode.G)
                task.wait(0.1)
            end
        end
    end)
end

function S.stopInstantDownslam()
    if downslamConn then downslamConn:Disconnect() downslamConn = nil end
end

-- ==================== AERIAL UPPERCUT ====================
local uppercutConn = nil
function S.startAerialUppercut()
    if uppercutConn then uppercutConn:Disconnect() end
    uppercutConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AerialUppercut then return end
        local enemy = K.closestEnemy(10)
        if enemy and enemy.hum:GetState() == Enum.HumanoidStateType.Freefall then
            K.m1()
            task.wait(0.1)
        end
    end)
end

function S.stopAerialUppercut()
    if uppercutConn then uppercutConn:Disconnect() uppercutConn = nil end
end

-- ==================== M1 PUNISH ====================
local punishConn = nil
function S.startM1Punish()
    if punishConn then punishConn:Disconnect() end
    punishConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.M1Punish then return end
        local enemy = K.closestEnemy(10)
        if enemy and enemy.hum:GetState() == Enum.HumanoidStateType.Ragdoll then
            K.m1()
            task.wait(0.1)
        end
    end)
end

function S.stopM1Punish()
    if punishConn then punishConn:Disconnect() punishConn = nil end
end

-- ==================== M1 HOLD ====================
local m1holdConn = nil
function S.startM1Hold()
    if m1holdConn then m1holdConn:Disconnect() end
    m1holdConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.M1Hold then return end
        if K.closestEnemy(10) then
            K.holdM1(0.5)
            task.wait(0.2)
        end
    end)
end

function S.stopM1Hold()
    if m1holdConn then m1holdConn:Disconnect() m1holdConn = nil end
end

-- ==================== AUTO ROTATION ====================
local rotationConn = nil
function S.startAutoRotation()
    if rotationConn then rotationConn:Disconnect() end
    rotationConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoRotation then return end
        local my = K.getHRP()
        local enemy = K.closestEnemy(10)
        if my and enemy then
            my.CFrame = CFrame.new(my.Position, enemy.hrp.Position)
        end
    end)
end

function S.stopAutoRotation()
    if rotationConn then rotationConn:Disconnect() rotationConn = nil end
end

-- ==================== AUTO DODGE ====================
local dodgeConn = nil
function S.startAutoDodge()
    if dodgeConn then dodgeConn:Disconnect() end
    dodgeConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoDodge then return end
        for _, e in ipairs(K.getEnemiesInRange(15)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("attack") or n:find("ultimate") then
                        K.key(Enum.KeyCode.Q)
                        task.wait(0.1)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopAutoDodge()
    if dodgeConn then dodgeConn:Disconnect() dodgeConn = nil end
end

-- ==================== AUTO SKILL ====================
local skillConn = nil
function S.startAutoSkill()
    if skillConn then skillConn:Disconnect() end
    skillConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoSkill then return end
        if K.closestEnemy(15) then
            K.key(Enum.KeyCode.E)
            task.wait(0.5)
        end
    end)
end

function S.stopAutoSkill()
    if skillConn then skillConn:Disconnect() skillConn = nil end
end

-- ==================== ANTI-COUNTER ====================
local antiCounterConn = nil
function S.startAntiCounter()
    if antiCounterConn then antiCounterConn:Disconnect() end
    antiCounterConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AntiCounter then return end
        for _, e in ipairs(K.getEnemiesInRange(10)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("counter") then
                        K.key(Enum.KeyCode.Q)
                        task.wait(0.15)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopAntiCounter()
    if antiCounterConn then antiCounterConn:Disconnect() antiCounterConn = nil end
end

-- ==================== AUTO FEINT ====================
local feintConn = nil
function S.startAutoFeint()
    if feintConn then feintConn:Disconnect() end
    feintConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoFeint then return end
        if K.closestEnemy(10) then
            K.m1()
            task.wait(0.1)
            K.key(Enum.KeyCode.Q)
            task.wait(0.2)
        end
    end)
end

function S.stopAutoFeint()
    if feintConn then feintConn:Disconnect() feintConn = nil end
end

-- ==================== AUTO BAIT ====================
local baitConn = nil
function S.startAutoBait()
    if baitConn then baitConn:Disconnect() end
    baitConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoBait then return end
        local enemy = K.closestEnemy(15)
        if enemy then
            local my = K.getHRP()
            if my then
                my.CFrame = my.CFrame + (my.Position - enemy.hrp.Position).Unit * 3
            end
        end
    end)
end

function S.stopAutoBait()
    if baitConn then baitConn:Disconnect() baitConn = nil end
end

-- ==================== AUTO WHIFF PUNISH ====================
local whiffConn = nil
function S.startAutoWhiffPunish()
    if whiffConn then whiffConn:Disconnect() end
    whiffConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoWhiffPunish then return end
        for _, e in ipairs(K.getEnemiesInRange(12)) do
            local animator = e.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    if tr.TimePosition > tr.Length - 0.1 then
                        K.m1()
                        task.wait(0.1)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopAutoWhiffPunish()
    if whiffConn then whiffConn:Disconnect() whiffConn = nil end
end

-- ==================== AUTO FRAME TRAP ====================
local frameTrapConn = nil
function S.startAutoFrameTrap()
    if frameTrapConn then frameTrapConn:Disconnect() end
    frameTrapConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoFrameTrap then return end
        local enemy = K.closestEnemy(10)
        if enemy and enemy.hum:GetState() == Enum.HumanoidStateType.Ragdoll then
            for _ = 1, 3 do
                K.m1()
                task.wait(0.1)
            end
        end
    end)
end

function S.stopAutoFrameTrap()
    if frameTrapConn then frameTrapConn:Disconnect() frameTrapConn = nil end
end

-- ==================== AUTO TECH ====================
local autoTechConn = nil
function S.startAutoTech()
    if autoTechConn then autoTechConn:Disconnect() end
    autoTechConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoTech then return end
        if K.didUppercut then
            local enemy = K.closestEnemy(12)
            if enemy then
                task.delay(0.08, function()
                    shared.Kovak.modules.techs.Oreo()
                end)
            end
        end
    end)
end

function S.stopAutoTech()
    if autoTechConn then autoTechConn:Disconnect() autoTechConn = nil end
end

-- ==================== ANTI-AIR ====================
local antiAirConn = nil
function S.startAntiAir()
    if antiAirConn then antiAirConn:Disconnect() end
    antiAirConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AntiAir then return end
        for _, e in ipairs(K.getEnemiesInRange(15)) do
            if e.hum:GetState() == Enum.HumanoidStateType.Freefall then
                K.m1()
                task.wait(0.1)
                break
            end
        end
    end)
end

function S.stopAntiAir()
    if antiAirConn then antiAirConn:Disconnect() antiAirConn = nil end
end

-- ==================== EDGE GUARD ====================
local edgeGuardConn = nil
function S.startEdgeGuard()
    if edgeGuardConn then edgeGuardConn:Disconnect() end
    edgeGuardConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.EdgeGuard then return end
        local enemy = K.closestEnemy(20)
        if enemy then
            local my = K.getHRP()
            if my then
                local dir = (enemy.hrp.Position - my.Position).Unit
                my.CFrame = CFrame.new(my.Position, my.Position + dir)
            end
        end
    end)
end

function S.stopEdgeGuard()
    if edgeGuardConn then edgeGuardConn:Disconnect() edgeGuardConn = nil end
end

-- ==================== LEDGE TRAP ====================
local ledgeTrapConn = nil
function S.startLedgeTrap()
    if ledgeTrapConn then ledgeTrapConn:Disconnect() end
    ledgeTrapConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.LedgeTrap then return end
        local enemy = K.closestEnemy(15)
        if enemy then
            local my = K.getHRP()
            if my then
                my.CFrame = CFrame.new(enemy.hrp.Position + Vector3.new(0, 0, 3))
            end
        end
    end)
end

function S.stopLedgeTrap()
    if ledgeTrapConn then ledgeTrapConn:Disconnect() ledgeTrapConn = nil end
end

-- ==================== WALL COMBO ====================
local wallComboConn = nil
function S.startWallCombo()
    if wallComboConn then wallComboConn:Disconnect() end
    wallComboConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.WallCombo then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local my = K.getHRP()
            if my then
                my.CFrame = CFrame.new(enemy.hrp.Position + enemy.hrp.CFrame.LookVector * 3)
                K.m1()
                task.wait(0.15)
            end
        end
    end)
end

function S.stopWallCombo()
    if wallComboConn then wallComboConn:Disconnect() wallComboConn = nil end
end

-- ==================== CORNER CARRY ====================
local cornerCarryConn = nil
function S.startCornerCarry()
    if cornerCarryConn then cornerCarryConn:Disconnect() end
    cornerCarryConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.CornerCarry then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local my = K.getHRP()
            if my then
                local dir = (enemy.hrp.Position - my.Position).Unit
                my.CFrame = my.CFrame + dir * 2
                K.m1()
                task.wait(0.1)
            end
        end
    end)
end

function S.stopCornerCarry()
    if cornerCarryConn then cornerCarryConn:Disconnect() cornerCarryConn = nil end
end

-- ==================== AUTO RESET ====================
local resetConn = nil
function S.startAutoReset()
    if resetConn then resetConn:Disconnect() end
    resetConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoReset then return end
        K.key(Enum.KeyCode.R)
        task.wait(0.5)
    end)
end

function S.stopAutoReset()
    if resetConn then resetConn:Disconnect() resetConn = nil end
end

-- ==================== MIXUP ====================
local mixupConn = nil
function S.startMixup()
    if mixupConn then mixupConn:Disconnect() end
    mixupConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Mixup then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            if math.random() > 0.5 then
                K.m1()
            else
                K.key(Enum.KeyCode.Q)
            end
            task.wait(0.2)
        end
    end)
end

function S.stopMixup()
    if mixupConn then mixupConn:Disconnect() mixupConn = nil end
end

-- ==================== 50/50 ====================
local fiftyConn = nil
function S.startFiftyFifty()
    if fiftyConn then fiftyConn:Disconnect() end
    fiftyConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.FiftyFifty then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            if math.random() > 0.5 then
                K.dash("side")
            else
                K.dash("back")
            end
            task.wait(0.2)
        end
    end)
end

function S.stopFiftyFifty()
    if fiftyConn then fiftyConn:Disconnect() fiftyConn = nil end
end

-- ==================== VORTEX ====================
local vortexConn = nil
function S.startVortex()
    if vortexConn then vortexConn:Disconnect() end
    vortexConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Vortex then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local my = K.getHRP()
            if my then
                local dir = (enemy.hrp.Position - my.Position).Unit
                my.CFrame = my.CFrame + dir * 1
                K.m1()
                task.wait(0.1)
            end
        end
    end)
end

function S.stopVortex()
    if vortexConn then vortexConn:Disconnect() vortexConn = nil end
end

-- ==================== LOOP ====================
local loopConn = nil
function S.startLoop()
    if loopConn then loopConn:Disconnect() end
    loopConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Loop then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            K.m1()
            task.wait(0.15)
            K.m1()
            task.wait(0.15)
            K.key(Enum.KeyCode.Q)
            task.wait(0.1)
        end
    end)
end

function S.stopLoop()
    if loopConn then loopConn:Disconnect() loopConn = nil end
end

-- ==================== TRAP ====================
local trapConn = nil
function S.startTrap()
    if trapConn then trapConn:Disconnect() end
    trapConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Trap then return end
        local enemy = K.closestEnemy(8)
        if enemy then
            K.m1()
            task.wait(0.2)
        end
    end)
end

function S.stopTrap()
    if trapConn then trapConn:Disconnect() trapConn = nil end
end

-- ==================== SETUP ====================
local setupConn = nil
function S.startSetup()
    if setupConn then setupConn:Disconnect() end
    setupConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Setup then return end
        local enemy = K.closestEnemy(8)
        if enemy then
            K.m1()
            task.wait(0.1)
            K.m1()
            task.wait(0.1)
            K.holdM1(0.3)
            task.wait(0.2)
        end
    end)
end

function S.stopSetup()
    if setupConn then setupConn:Disconnect() setupConn = nil end
end

-- ==================== PUNISH ====================
local punish2Conn = nil
function S.startPunish()
    if punish2Conn then punish2Conn:Disconnect() end
    punish2Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Punish then return end
        local enemy = K.closestEnemy(10)
        if enemy and enemy.hum:GetState() == Enum.HumanoidStateType.Ragdoll then
            K.m1()
            task.wait(0.1)
        end
    end)
end

function S.stopPunish()
    if punish2Conn then punish2Conn:Disconnect() punish2Conn = nil end
end

-- ==================== ADAPT ====================
local adaptConn = nil
function S.startAdapt()
    if adaptConn then adaptConn:Disconnect() end
    adaptConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Adapt then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local my = K.getHRP()
            if my then
                local dist = K.distance(my.Position, enemy.hrp.Position)
                if dist > 10 then
                    my.CFrame = my.CFrame + (enemy.hrp.Position - my.Position).Unit * 3
                end
            end
        end
    end)
end

function S.stopAdapt()
    if adaptConn then adaptConn:Disconnect() adaptConn = nil end
end

-- ==================== READ ====================
local readConn = nil
function S.startRead()
    if readConn then readConn:Disconnect() end
    readConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Read then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local animator = enemy.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("m1") then
                        K.m1()
                        task.wait(0.1)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopRead()
    if readConn then readConn:Disconnect() readConn = nil end
end

-- ==================== DOWNLOAD ====================
local downloadConn = nil
function S.startDownload()
    if downloadConn then downloadConn:Disconnect() end
    downloadConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Download then return end
        local enemy = K.closestEnemy(10)
        if enemy then
            local animator = enemy.char:FindFirstChild("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local n = tr.Animation.Name:lower()
                    if n:find("dash") then
                        K.key(Enum.KeyCode.Q)
                        task.wait(0.1)
                        break
                    end
                end
            end
        end
    end)
end

function S.stopDownload()
    if downloadConn then downloadConn:Disconnect() downloadConn = nil end
end

-- ==================== PREDICT ====================
local predictConn = nil
function S.startPredict()
    if predictConn then predictConn:Disconnect() end
    predictConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Predict then return end
        local enemy = K.closestEnemy(15)
        if enemy then
            local pred = K.predictPosition(enemy, 100, 196.2)
            local my = K.getHRP()
            if my then
                my.CFrame = CFrame.new(my.Position, pred)
                K.m1()
                task.wait(0.1)
            end
        end
    end)
end

function S.stopPredict()
    if predictConn then predictConn:Disconnect() predictConn = nil end
end

-- ==================== INTERCEPT ====================
local interceptConn = nil
function S.startIntercept()
    if interceptConn then interceptConn:Disconnect() end
    interceptConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Intercept then return end
        local enemy = K.closestEnemy(15)
        if enemy then
            local pred = K.predictPosition(enemy, 100, 0)
            local my = K.getHRP()
            if my then
                my.CFrame = my.CFrame + (pred - my.Position).Unit * 5
                K.m1()
                task.wait(0.1)
            end
        end
    end)
end

function S.stopIntercept()
    if interceptConn then interceptConn:Disconnect() interceptConn = nil end
end

-- ==================== CHASE ====================
local chaseConn = nil
function S.startChase()
    if chaseConn then chaseConn:Disconnect() end
    chaseConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Chase then return end
        local enemy = K.closestEnemy(50)
        if enemy then
            local my = K.getHRP()
            if my then
                my.CFrame = my.CFrame + (enemy.hrp.Position - my.Position).Unit * 3
            end
        end
    end)
end

function S.stopChase()
    if chaseConn then chaseConn:Disconnect() chaseConn = nil end
end

-- ==================== ESCAPE ====================
local escapeConn = nil
function S.startEscape()
    if escapeConn then escapeConn:Disconnect() end
    escapeConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Escape then return end
        local enemy = K.closestEnemy(20)
        if enemy then
            local my = K.getHRP()
            if my then
                my.CFrame = my.CFrame + (my.Position - enemy.hrp.Position).Unit * 4
            end
        end
    end)
end

function S.stopEscape()
    if escapeConn then escapeConn:Disconnect() escapeConn = nil end
end

-- ==================== HEAL ====================
local healConn = nil
function S.startHeal()
    if healConn then healConn:Disconnect() end
    healConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Heal then return end
        local hum = K.getHum()
        if hum and hum.Health < hum.MaxHealth * 0.5 then
            K.key(Enum.KeyCode.H)
            task.wait(1)
        end
    end)
end

function S.stopHeal()
    if healConn then healConn:Disconnect() healConn = nil end
end

-- ==================== SHIELD ====================
local shieldConn = nil
function S.startShield()
    if shieldConn then shieldConn:Disconnect() end
    shieldConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Shield then return end
        if K.closestEnemy(15) then
            K.key(Enum.KeyCode.B)
            task.wait(0.5)
        end
    end)
end

function S.stopShield()
    if shieldConn then shieldConn:Disconnect() shieldConn = nil end
end

-- ==================== BUFF ====================
local buffConn = nil
function S.startBuff()
    if buffConn then buffConn:Disconnect() end
    buffConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Buff then return end
        K.key(Enum.KeyCode.T)
        task.wait(2)
    end)
end

function S.stopBuff()
    if buffConn then buffConn:Disconnect() buffConn = nil end
end

-- ==================== DEBUFF ====================
local debuffConn = nil
function S.startDebuff()
    if debuffConn then debuffConn:Disconnect() end
    debuffConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Debuff then return end
        if K.closestEnemy(15) then
            K.key(Enum.KeyCode.R)
            task.wait(1)
        end
    end)
end

function S.stopDebuff()
    if debuffConn then debuffConn:Disconnect() debuffConn = nil end
end

-- ==================== SUMMON ====================
local summonConn = nil
function S.startSummon()
    if summonConn then summonConn:Disconnect() end
    summonConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Summon then return end
        K.key(Enum.KeyCode.F)
        task.wait(2)
    end)
end

function S.stopSummon()
    if summonConn then summonConn:Disconnect() summonConn = nil end
end

-- ==================== TRANSFORM ====================
local transformConn = nil
function S.startTransform()
    if transformConn then transformConn:Disconnect() end
    transformConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Transform then return end
        K.key(Enum.KeyCode.G)
        task.wait(3)
    end)
end

function S.stopTransform()
    if transformConn then transformConn:Disconnect() transformConn = nil end
end

-- ==================== AWAKEN ====================
local awaken2Conn = nil
function S.startAwaken()
    if awaken2Conn then awaken2Conn:Disconnect() end
    awaken2Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Awaken then return end
        K.key(Enum.KeyCode.Y)
        task.wait(3)
    end)
end

function S.stopAwaken()
    if awaken2Conn then awaken2Conn:Disconnect() awaken2Conn = nil end
end

-- ==================== ULTIMATE ====================
local ultimateConn = nil
function S.startUltimate()
    if ultimateConn then ultimateConn:Disconnect() end
    ultimateConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Ultimate then return end
        if K.closestEnemy(20) then
            K.key(Enum.KeyCode.G)
            task.wait(2)
        end
    end)
end

function S.stopUltimate()
    if ultimateConn then ultimateConn:Disconnect() ultimateConn = nil end
end

-- ==================== SKILL 1-4 ====================
local skill1Conn, skill2Conn, skill3Conn, skill4Conn = nil, nil, nil, nil

function S.startSkill1()
    if skill1Conn then skill1Conn:Disconnect() end
    skill1Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Skill1 then return end
        K.key(Enum.KeyCode.One)
        task.wait(1)
    end)
end

function S.stopSkill1()
    if skill1Conn then skill1Conn:Disconnect() skill1Conn = nil end
end

function S.startSkill2()
    if skill2Conn then skill2Conn:Disconnect() end
    skill2Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Skill2 then return end
        K.key(Enum.KeyCode.Two)
        task.wait(1)
    end)
end

function S.stopSkill2()
    if skill2Conn then skill2Conn:Disconnect() skill2Conn = nil end
end

function S.startSkill3()
    if skill3Conn then skill3Conn:Disconnect() end
    skill3Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Skill3 then return end
        K.key(Enum.KeyCode.Three)
        task.wait(1)
    end)
end

function S.stopSkill3()
    if skill3Conn then skill3Conn:Disconnect() skill3Conn = nil end
end

function S.startSkill4()
    if skill4Conn then skill4Conn:Disconnect() end
    skill4Conn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.Skill4 then return end
        K.key(Enum.KeyCode.Four)
        task.wait(1)
    end)
end

function S.stopSkill4()
    if skill4Conn then skill4Conn:Disconnect() skill4Conn = nil end
end

return S
