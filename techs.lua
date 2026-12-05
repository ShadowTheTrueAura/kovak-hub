-- Kovak HUB v17 - Techs
-- Todas as técnicas de dash com timing configurável, detecção de animação
-- e sistema de auto-tech. Inclui Oreo, King, Supa, Loop, Micro, Backdash,
-- Twisted, Uppercut, Kiba, Humbled, Instant Lee, Instant Lethal,
-- Shift Lock Loop, True M1 Reset e Tech Trainer.

local K = shared.Kovak
if not K then return {} end
local S = {}
local running = false

local function guard(fn)
    if running then return end
    running = true
    fn()
    running = false
end

-- ==================== TECHS BÁSICAS ====================
function S.Oreo()
    guard(function()
        for _ = 1, 3 do K.m1() K.techWait(K.CFG.OreoStart) end
        K.jump()
        K.techWait(0.05)
        K.m1()
        K.techWait(K.CFG.OreoWait)
        for _ = 1, 3 do K.fireQ() K.techWait(0.06) end
    end)
end

function S.King()
    guard(function()
        K.m1() K.techWait(K.CFG.KingDelay)
        K.m1() K.techWait(K.CFG.KingDelay)
        K.fireQ() K.techWait(0.08)
        K.m1() K.techWait(0.12)
    end)
end

function S.Supa()
    guard(function()
        K.m1() K.techWait(K.CFG.SupaDelay)
        K.m1() K.techWait(K.CFG.SupaDelay)
        K.fireQ() K.techWait(0.15)
        K.m1() K.techWait(0.15)
    end)
end

function S.LoopDash()
    guard(function()
        K.jump() K.techWait(0.05)
        K.m1() K.techWait(0.12)
        for _ = 1, K.CFG.LoopDashCount do K.fireQ() K.techWait(K.CFG.LoopDashDelay) end
    end)
end

function S.Micro()
    guard(function()
        K.dash("side") K.techWait(K.CFG.MicroDashDelay)
        K.m1() K.techWait(0.08)
    end)
end

function S.Backdash()
    guard(function()
        K.dash("back") K.techWait(K.CFG.BackdashDelay)
        K.m1() K.techWait(0.1)
    end)
end

function S.Twisted()
    guard(function()
        for _ = 1, 4 do K.m1() K.techWait(0.12) end
        K.techWait(0.08)
        K.fireQ() K.techWait(0.1)
        K.m1() K.techWait(0.1)
    end)
end

function S.Uppercut()
    guard(function()
        K.jump() K.techWait(0.04)
        K.m1() K.techWait(0.1)
        for _ = 1, 3 do K.fireQ() K.techWait(0.12) end
    end)
end

function S.Kiba()
    guard(function()
        K.m1() K.techWait(0.1)
        K.m1() K.techWait(0.1)
        K.fireQ() K.techWait(0.1)
        K.m1() K.techWait(0.1)
    end)
end

function S.Humbled()
    guard(function()
        K.jump() K.techWait(0.05)
        K.m1() K.techWait(0.1)
        K.fireQ() K.techWait(0.1)
        K.m1() K.techWait(0.1)
    end)
end

function S.InstantLee()
    guard(function()
        K.m1() K.techWait(0.05)
        K.fireQ() K.techWait(0.05)
        K.m1() K.techWait(0.05)
    end)
end

function S.InstantLethal()
    guard(function()
        K.jump() K.techWait(0.03)
        K.m1() K.techWait(0.05)
        K.key(Enum.KeyCode.G) K.techWait(0.1)
    end)
end

function S.ShiftLockLoop()
    guard(function()
        K.key(Enum.KeyCode.LeftShift) K.techWait(0.05)
        for _ = 1, 4 do K.fireQ() K.techWait(0.08) end
    end)
end

function S.TrueM1Reset()
    guard(function()
        K.dash("side") K.techWait(0.05)
        K.m1() K.techWait(0.1)
        K.dash("side") K.techWait(0.05)
        K.m1() K.techWait(0.1)
    end)
end

-- ==================== AUTO-TECH ====================
local autoTechConn = nil
function S.startAutoUppercutTech()
    if autoTechConn then autoTechConn:Disconnect() end
    autoTechConn = K.Services.RunService.Heartbeat:Connect(function()
        if not K.CFG.AutoTech then return end
        if K.didUppercut and not running then
            local enemy = K.closestEnemy(12)
            if enemy then
                task.delay(0.08, function()
                    K.fireQ()
                    S.Oreo()
                end)
            end
        end
    end)
end

function S.stopAutoUppercutTech()
    if autoTechConn then autoTechConn:Disconnect() autoTechConn = nil end
end

-- ==================== TECH TRAINER ====================
function S.setOreoStart(v) K.CFG.OreoStart = v end
function S.setOreoWait(v) K.CFG.OreoWait = v end
function S.setKingDelay(v) K.CFG.KingDelay = v end
function S.setSupaDelay(v) K.CFG.SupaDelay = v end
function S.setTechDelayMul(v) K.CFG.TechDelayMul = v end
function S.setLoopDashCount(v) K.CFG.LoopDashCount = v end
function S.setLoopDashDelay(v) K.CFG.LoopDashDelay = v end
function S.setMicroDashDelay(v) K.CFG.MicroDashDelay = v end
function S.setBackdashDelay(v) K.CFG.BackdashDelay = v end

return S
