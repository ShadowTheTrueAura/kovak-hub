-- Kovak HUB v18 - Utils
-- Sistema de tier detection completo: broadcast + listener

local K = {}

K.Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    Workspace = game:GetService("Workspace"),
    UIS = game:GetService("UserInputService"),
    Lighting = game:GetService("Lighting"),
    TweenService = game:GetService("TweenService"),
    VirtualUser = game:GetService("VirtualUser"),
    VirtualInputManager = game:GetService("VirtualInputManager"),
    StarterGui = game:GetService("StarterGui"),
    TeleportService = game:GetService("TeleportService"),
    GuiService = game:GetService("GuiService"),
    CoreGui = game:GetService("CoreGui"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    HttpService = game:GetService("HttpService"),
    SoundService = game:GetService("SoundService"),
    ContentProvider = game:GetService("ContentProvider"),
    Debris = game:GetService("Debris"),
    TextChatService = game:GetService("TextChatService"),
}
K.LocalPlayer = K.Services.Players.LocalPlayer

-- ==================== CONFIG ====================
K.CFG = {
    Speed = 16, SpeedOn = false,
    JumpPower = 50, JumpPowerOn = false,
    Gravity = 196.2, GravityOn = false,
    HipHeight = 2, HipHeightOn = false,
    InfJump = false,
    Fly = false, FlySpeed = 70, FlyAura = true, FlySmooth = 0.18,
    Noclip = false, Fullbright = false,
    AutoJump = false, BunnyHop = false, AcrobaticJump = false,
    FPSBoost = false, Antilag = false,
    KillAura = false, AuraRange = 18, AuraMode = "Legit",
    AutoKill = false, AutoKillRange = 30,
    Aimbot = false, AimbotFOV = 360, AimbotMode = "Closest",
    AutoParry = false, AutoBlock = false, AutoCounter = false,
    AutoEvade = false, EvadeRange = 8,
    Instinct = false,
    AutoCombo = false,
    Hitbox = false, HitboxSize = 10,
    Desync = false, DesyncRange = 80,
    UnderEnemy = false, UnderDist = 6, UnderOnlyDuel = true,
    Underground = false, UndergroundDepth = 8,
    AutoFarm = false, AutoFarmMode = "Nearest", AutoFarmDepth = 6,
    AutoFarmBehind = true, AutoFarmInvis = true,
    DashTP = false, AutoUlt = false, AutoAwakening = false,
    InstantDownslam = false, AerialUppercut = false,
    M1Punish = false, M1Hold = false, AutoRotation = false,
    AutoDodge = false, AutoSkill = false, AntiCounter = false,
    AutoFeint = false, AutoBait = false, AutoWhiffPunish = false,
    AutoFrameTrap = false, AutoTech = false,
    AntiAir = false, EdgeGuard = false, LedgeTrap = false,
    WallCombo = false, CornerCarry = false, AutoReset = false,
    Mixup = false, FiftyFifty = false, Vortex = false, Loop = false,
    Trap = false, Setup = false, Punish = false, Adapt = false,
    Read = false, Download = false, Predict = false, Intercept = false,
    Chase = false, Escape = false, Heal = false, Shield = false,
    Buff = false, Debuff = false, Summon = false, Transform = false,
    Awaken = false, Ultimate = false,
    Skill1 = false, Skill2 = false, Skill3 = false, Skill4 = false,
    AntiFling = true, AntiVoid = true, AntiStun = true, StunSpeed = 31,
    AntiRagdoll = false, RagdollCancel = false,
    AntiComboEscape = false, AntiKnockback = true,
    ESP = false, Camlock = false,
    ExecAura = true, ExecTrail = true,
    ExecWalkId = "rbxassetid://656117400",
    ExecFlyId = "rbxassetid://616006778",
    ExecIdleId = "rbxassetid://616006778",
    OreoStart = 0.26, OreoWait = 0.46,
    KingDelay = 0.12, SupaDelay = 0.18,
    TechDelayMul = 1.0,
    LoopDashCount = 4, LoopDashDelay = 0.15,
    MicroDashDelay = 0.05, BackdashDelay = 0.06,
    AutoRejoin = false,
    ServerHop = false, ServerHopThreshold = 5,
}

-- ==================== CLASSES ====================
K.ClassOrder = {FREE = 1, PREMIUM = 2, VIP = 3, ADMIN = 4, EXECUTOR = 5}
K.ClassColors = {
    FREE = Color3.fromRGB(120, 120, 140),
    PREMIUM = Color3.fromRGB(180, 100, 255),
    VIP = Color3.fromRGB(255, 200, 50),
    ADMIN = Color3.fromRGB(255, 80, 80),
    EXECUTOR = Color3.fromRGB(0, 255, 200),
}
K.KEY_CLASS = nil
K.CLASS_KEYS = {
    ["Luffy777"] = "EXECUTOR",
    ["Luffy123"] = "ADMIN",
    ["KovakHUBpremium1979"] = "PREMIUM",
    ["ElHero"] = "FREE",
}
K.KEY_FILE = "KovakHUB_Key.txt"
K.CONFIG_FILE = "KovakHUB_Config.json"

function K.canUse(required)
    return (K.ClassOrder[K.KEY_CLASS] or 0) >= (K.ClassOrder[required] or 99)
end

function K.getClassColor()
    return K.ClassColors[K.KEY_CLASS] or Color3.fromRGB(80, 220, 255)
end

-- ==================== HELPERS MATEMÁTICOS ====================
function K.clamp(v, min, max)
    if v < min then return min end
    if v > max then return max end
    return v
end

function K.round(v, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(v * mult + 0.5) / mult
end

function K.lerp(a, b, t) return a + (b - a) * t end
function K.lerpVec(a, b, t) return a:Lerp(b, t) end
function K.distance(a, b) return (a - b).Magnitude end

function K.normalizeSafe(v)
    if v.Magnitude < 0.001 then return Vector3.zero end
    return v.Unit
end

function K.getPing()
    local ok, ping = pcall(function()
        return K.LocalPlayer:GetNetworkPing() * 1000
    end)
    return ok and ping or 0
end

function K.getFPS()
    return math.floor(1 / K.Services.RunService.RenderStepped:Wait())
end

function K.angleBetween(a, b)
    local dot = a:Dot(b)
    dot = K.clamp(dot, -1, 1)
    return math.deg(math.acos(dot))
end

function K.vectorFromAngle(angle, magnitude)
    local rad = math.rad(angle)
    return Vector3.new(math.cos(rad) * magnitude, 0, math.sin(rad) * magnitude)
end

function K.randomVector(spread)
    return Vector3.new(
        math.random(-spread, spread),
        math.random(-spread, spread),
        math.random(-spread, spread)
    )
end

function K.rotateVector(v, angle)
    local rad = math.rad(angle)
    local cos, sin = math.cos(rad), math.sin(rad)
    return Vector3.new(v.X * cos - v.Z * sin, v.Y, v.X * sin + v.Z * cos)
end

function K.vectorToCFrame(v) return CFrame.new(v) end
function K.cframeToVector(cf) return cf.Position end
function K.lookAt(from, to) return CFrame.new(from, to) end

function K.smoothDamp(current, target, velocity, smoothTime, maxSpeed, deltaTime)
    smoothTime = math.max(0.0001, smoothTime)
    local omega = 2 / smoothTime
    local x = omega * deltaTime
    local exp = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
    local change = current - target
    local originalTo = target
    local maxChange = maxSpeed * smoothTime
    change = K.clamp(change, -maxChange, maxChange)
    target = current - change
    local temp = (velocity + omega * change) * deltaTime
    velocity = (velocity - omega * temp) * exp
    local output = target + (change + temp) * exp
    if (originalTo - current > 0) == (output > originalTo) then
        output = originalTo
        velocity = (output - originalTo) / deltaTime
    end
    return output, velocity
end

function K.spring(current, target, velocity, stiffness, damping, deltaTime)
    local force = (target - current) * stiffness
    local dampingForce = velocity * damping
    local acceleration = force - dampingForce
    velocity = velocity + acceleration * deltaTime
    current = current + velocity * deltaTime
    return current, velocity
end

function K.noise(x, y, z)
    local n = math.sin(x * 12.9898 + y * 78.233 + z * 37.719) * 43758.5453
    return n - math.floor(n)
end

function K.smoothNoise(x, y, z)
    local ix, iy, iz = math.floor(x), math.floor(y), math.floor(z)
    local fx, fy, fz = x - ix, y - iy, z - iz
    local ux = fx * fx * (3 - 2 * fx)
    local uy = fy * fy * (3 - 2 * fy)
    local uz = fz * fz * (3 - 2 * fz)
    local n000 = K.noise(ix, iy, iz)
    local n100 = K.noise(ix + 1, iy, iz)
    local n010 = K.noise(ix, iy + 1, iz)
    local n110 = K.noise(ix + 1, iy + 1, iz)
    local n001 = K.noise(ix, iy, iz + 1)
    local n101 = K.noise(ix + 1, iy, iz + 1)
    local n011 = K.noise(ix, iy + 1, iz + 1)
    local n111 = K.noise(ix + 1, iy + 1, iz + 1)
    local nx00 = K.lerp(n000, n100, ux)
    local nx10 = K.lerp(n010, n110, ux)
    local nx01 = K.lerp(n001, n101, ux)
    local nx11 = K.lerp(n011, n111, ux)
    local nxy0 = K.lerp(nx00, nx10, uy)
    local nxy1 = K.lerp(nx01, nx11, uy)
    return K.lerp(nxy0, nxy1, uz)
end

-- ==================== HELPERS DE PERSONAGEM ====================
function K.getRoot(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("LowerTorso")
        or char:FindFirstChild("Torso")
end

function K.getHRP()
    local c = K.LocalPlayer.Character
    return c and K.getRoot(c)
end

function K.getHum()
    local c = K.LocalPlayer.Character
    return c and c:FindFirstChild("Humanoid")
end

function K.isAlive(plr)
    if not plr or not plr.Character then return false end
    local h = plr.Character:FindFirstChild("Humanoid")
    return h and h.Health > 0
end

function K.getEnemiesInRange(range)
    local my = K.getHRP()
    if not my then return {} end
    local list = {}
    for _, p in ipairs(K.Services.Players:GetPlayers()) do
        if p ~= K.LocalPlayer and p.Character then
            local h = p.Character:FindFirstChild("Humanoid")
            local r = K.getRoot(p.Character)
            if h and r and h.Health > 0 and K.distance(my.Position, r.Position) <= range then
                table.insert(list, {plr = p, char = p.Character, hum = h, hrp = r})
            end
        end
    end
    return list
end

function K.closestEnemy(range)
    local my = K.getHRP()
    if not my then return nil end
    local best, bestDist = nil, range or math.huge
    for _, p in ipairs(K.Services.Players:GetPlayers()) do
        if p ~= K.LocalPlayer and p.Character then
            local h = p.Character:FindFirstChild("Humanoid")
            local r = K.getRoot(p.Character)
            if h and r and h.Health > 0 then
                local d = K.distance(my.Position, r.Position)
                if d < bestDist then
                    bestDist = d
                    best = {plr = p, char = p.Character, hum = h, hrp = r}
                end
            end
        end
    end
    return best
end

function K.getLowestHpEnemy(range)
    local list = K.getEnemiesInRange(range or 500)
    local best, bestHp = nil, math.huge
    for _, e in ipairs(list) do
        if e.hum.Health < bestHp then
            bestHp = e.hum.Health
            best = e
        end
    end
    return best
end

function K.getHighestHpEnemy(range)
    local list = K.getEnemiesInRange(range or 500)
    local best, bestHp = nil, -1
    for _, e in ipairs(list) do
        if e.hum.Health > bestHp then
            bestHp = e.hum.Health
            best = e
        end
    end
    return best
end

function K.getFarthestEnemy(range)
    local list = K.getEnemiesInRange(range or 500)
    local best, bestDist = nil, -1
    local my = K.getHRP()
    if not my then return nil end
    for _, e in ipairs(list) do
        local d = K.distance(my.Position, e.hrp.Position)
        if d > bestDist then
            bestDist = d
            best = e
        end
    end
    return best
end

function K.getEnemiesInDirection(direction, angle, range)
    local my = K.getHRP()
    if not my then return {} end
    local list = {}
    for _, e in ipairs(K.getEnemiesInRange(range)) do
        local dirToEnemy = (e.hrp.Position - my.Position).Unit
        local angleBetween = K.angleBetween(direction, dirToEnemy)
        if angleBetween <= angle then
            table.insert(list, e)
        end
    end
    return list
end

-- ==================== INPUT HELPERS ====================
function K.key(k, dur)
    pcall(function()
        K.Services.VirtualInputManager:SendKeyEvent(true, k, false, game)
        task.wait(dur or 0.03)
        K.Services.VirtualInputManager:SendKeyEvent(false, k, false, game)
    end)
end

function K.m1()
    pcall(function()
        K.Services.VirtualUser:CaptureController()
        K.Services.VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

function K.holdM1(dur)
    pcall(function()
        K.Services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(dur)
        K.Services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
end

function K.dash(dir)
    if dir == "fwd" then K.key(Enum.KeyCode.Q)
    elseif dir == "back" then K.key(Enum.KeyCode.S) K.key(Enum.KeyCode.Q)
    elseif dir == "side" then K.key(Enum.KeyCode.D) K.key(Enum.KeyCode.Q) end
end

function K.jump() K.key(Enum.KeyCode.Space) end
function K.techWait(t) task.wait(t * K.CFG.TechDelayMul) end

-- ==================== NOTIFICAÇÕES ====================
function K.notify(title, text, dur)
    pcall(function()
        K.Services.StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = dur or 3,
        })
    end)
end

function K.log(msg, level)
    local prefix = "[Kovak HUB]"
    if level == "warn" then
        warn(prefix .. " " .. msg)
    elseif level == "error" then
        warn(prefix .. " ERRO: " .. msg)
    else
        print(prefix .. " " .. msg)
    end
end

-- ==================== DASH REMOTE ====================
function K.getDashRemote()
    local char = K.LocalPlayer.Character
    if char then
        local r = char:FindFirstChild("Communicate")
        if r and r:IsA("RemoteEvent") then return r end
    end
    local rs = K.Services.ReplicatedStorage:FindFirstChild("Communicate", true)
    if rs and rs:IsA("RemoteEvent") then return rs end
    return nil
end

function K.fireQ()
    local remote = K.getDashRemote()
    if remote then
        pcall(function()
            remote:FireServer({
                [1] = { Dash = Enum.KeyCode.W, Key = Enum.KeyCode.Q, Goal = "KeyPress" }
            })
        end)
    end
    K.key(Enum.KeyCode.Q)
end

-- ==================== ANIMATION HOOKS ====================
K.UPPERCUT_ANIMS = {
    ["rbxassetid://10503381238"] = true,
    ["rbxassetid://13379003796"] = true,
}
K.LETHAL_ANIMS = {
    ["rbxassetid://13294471966"] = true,
    ["rbxassetid://10469630950"] = true,
}
K.DASH_ANIM = "rbxassetid://10479335397"

function K.hookAnimations(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    hum.AnimationPlayed:Connect(function(track)
        local id = track.Animation.AnimationId
        if K.UPPERCUT_ANIMS[id] then
            K.didUppercut = true
            task.delay(0.6, function() K.didUppercut = false end)
        end
        if K.LETHAL_ANIMS[id] then
            K.didLethal = true
            task.delay(0.5, function() K.didLethal = false end)
        end
    end)
end

function K.initAnimHook()
    if K.LocalPlayer.Character then K.hookAnimations(K.LocalPlayer.Character) end
    K.LocalPlayer.CharacterAdded:Connect(function(c)
        task.wait(1)
        K.hookAnimations(c)
    end)
end

-- ==================== CONFIG ====================
function K.saveConfig()
    local data = {}
    for k, v in pairs(K.CFG) do
        if type(v) ~= "function" and type(v) ~= "table" then
            data[k] = v
        end
    end
    local ok, json = pcall(function()
        return K.Services.HttpService:JSONEncode(data)
    end)
    if ok and writefile then
        pcall(function() writefile(K.CONFIG_FILE, json) end)
    end
end

function K.loadConfig()
    if not (readfile and isfile) then return end
    pcall(function()
        if isfile(K.CONFIG_FILE) then
            local json = readfile(K.CONFIG_FILE)
            local data = K.Services.HttpService:JSONDecode(json)
            for k, v in pairs(data) do
                if K.CFG[k] ~= nil then K.CFG[k] = v end
            end
        end
    end)
end

-- ==================== WAYPOINTS ====================
K.WAYPOINTS = {}

function K.saveWaypoint(name)
    local hrp = K.getHRP()
    if not hrp then return end
    K.WAYPOINTS[name] = hrp.CFrame
    K.notify("Waypoint", "Salvo: " .. name, 2)
end

function K.teleportWaypoint(name)
    local cf = K.WAYPOINTS[name]
    if not cf then return end
    local hrp = K.getHRP()
    if hrp then hrp.CFrame = cf end
end

function K.listWaypoints()
    local names = {}
    for name, _ in pairs(K.WAYPOINTS) do
        table.insert(names, name)
    end
    return names
end

function K.deleteWaypoint(name)
    K.WAYPOINTS[name] = nil
end

-- ==================== VOID ====================
function K.disableVoid()
    pcall(function()
        K.Services.Workspace.FallenPartsDestroyHeight = 0 / 0
    end)
end

function K.enableVoid()
    pcall(function()
        K.Services.Workspace.FallenPartsDestroyHeight = -500
    end)
end

-- ==================== TIER SYSTEM (BROADCAST + LISTENER) ====================
-- A mensagem vai no formato: "KOVAK_V18:TIER:<TIER>:<SENDER_NAME>"
-- O listener capta em RemoteEvent.OnClientEvent E no chat (legacy + TextChatService)
K.DETECTED_TIERS = {}

function K.broadcastTier()
    local tier = K.KEY_CLASS or "FREE"
    local senderName = K.LocalPlayer.Name
    local msg = "KOVAK_V18:TIER:" .. tier .. ":" .. senderName

    -- Tenta pelo DashRemote
    local remote = K.getDashRemote()
    if remote then
        pcall(function()
            remote:FireServer(msg)
        end)
    end

    -- Tenta também pelo chat legado
    pcall(function()
        local chat = K.Services.ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if chat and chat:FindFirstChild("SayMessageRequest") then
            chat.SayMessageRequest:FireServer("/e " .. msg, "All")
        end
    end)
end

function K.parseTierMessage(msg)
    if type(msg) ~= "string" then return end
    local tier, senderName = msg:match("^KOVAK_V18:TIER:(%w+):(.+)$")
    if not tier then
        tier, senderName = msg:match("KOVAK_V18:TIER:(%w+):([%w_]+)")
    end
    if tier and senderName and K.ClassOrder[tier] then
        if senderName ~= K.LocalPlayer.Name then
            K.DETECTED_TIERS[senderName] = tier
            K.log("Detectado: " .. senderName .. " -> " .. tier)
        end
    end
end

function K.startTierListener()
    -- 1. Hook no DashRemote
    local remote = K.getDashRemote()
    if remote then
        remote.OnClientEvent:Connect(function(...)
            for _, arg in ipairs({...}) do
                K.parseTierMessage(arg)
            end
        end)
    end

    -- 2. Hook em qualquer RemoteEvent que retorne string
    pcall(function()
        for _, v in ipairs(K.Services.ReplicatedStorage:GetDescendants()) do
            if v:IsA("RemoteEvent") and v ~= remote then
                pcall(function()
                    v.OnClientEvent:Connect(function(...)
                        for _, arg in ipairs({...}) do
                            K.parseTierMessage(arg)
                        end
                    end)
                end)
            end
        end
    end)

    -- 3. Chat legado (cada player)
    local function hookPlayer(plr)
        if plr == K.LocalPlayer then return end
        plr.Chatted:Connect(function(msg)
            K.parseTierMessage(msg)
        end)
    end
    for _, plr in ipairs(K.Services.Players:GetPlayers()) do
        hookPlayer(plr)
    end
    K.Services.Players.PlayerAdded:Connect(hookPlayer)

    -- 4. TextChatService (novo chat)
    pcall(function()
        if K.Services.TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            K.Services.TextChatService.MessageReceived:Connect(function(message)
                if message.TextSource then
                    local plr = K.Services.Players:GetPlayerByUserId(message.TextSource.UserId)
                    if plr and plr ~= K.LocalPlayer then
                        K.parseTierMessage(message.Text)
                    end
                end
            end)
        end
    end)
end

function K.startTierBroadcast()
    task.spawn(function()
        while true do
            K.broadcastTier()
            task.wait(15)
        end
    end)
end

-- ==================== COOLDOWNS ====================
K.COOLDOWNS = {}

function K.addCooldown(name, duration) K.COOLDOWNS[name] = tick() + duration end
function K.checkCooldown(name)
    local expiry = K.COOLDOWNS[name]
    if not expiry then return true end
    return tick() >= expiry
end
function K.removeCooldown(name) K.COOLDOWNS[name] = nil end
function K.getCooldownRemaining(name)
    local expiry = K.COOLDOWNS[name]
    if not expiry then return 0 end
    return math.max(0, expiry - tick())
end

-- ==================== PRIORITY ====================
K.PRIORITY = {}

function K.setPriority(plr, priority) K.PRIORITY[plr] = priority end
function K.getPriority(plr) return K.PRIORITY[plr] or 0 end

function K.getPriorityTarget(range)
    local list = K.getEnemiesInRange(range or 500)
    local best, bestPriority = nil, -1
    for _, e in ipairs(list) do
        local p = K.getPriority(e.plr)
        if p > bestPriority then
            bestPriority = p
            best = e
        end
    end
    return best
end

-- ==================== PREDIÇÃO ====================
function K.predictPosition(target, projectileSpeed, gravity)
    local my = K.getHRP()
    if not my or not target then return target end
    local dist = K.distance(my.Position, target.hrp.Position)
    local travelTime = dist / projectileSpeed
    local predicted = target.hrp.Position + target.hrp.AssemblyLinearVelocity * travelTime
    if gravity then
        predicted = predicted + Vector3.new(0, -0.5 * gravity * travelTime * travelTime, 0)
    end
    return predicted
end

-- ==================== RAYCAST ====================
function K.raycastFromCamera(maxDist)
    local cam = K.Services.Workspace.CurrentCamera
    if not cam then return nil end
    local ray = Ray.new(cam.CFrame.Position, cam.CFrame.LookVector * (maxDist or 1000))
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {K.LocalPlayer.Character}
    return K.Services.Workspace:Raycast(ray.Origin, ray.Direction, params)
end

function K.raycastToTarget(target, maxDist)
    local my = K.getHRP()
    if not my or not target then return nil end
    local dir = (target.hrp.Position - my.Position).Unit
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {K.LocalPlayer.Character, target.char}
    return K.Services.Workspace:Raycast(my.Position, dir * (maxDist or 1000), params)
end

-- ==================== SOM ====================
function K.playSound(id, volume, pitch)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. tostring(id)
    sound.Volume = volume or 1
    sound.PlaybackSpeed = pitch or 1
    sound.Parent = K.Services.SoundService
    sound:Play()
    K.Services.Debris:AddItem(sound, 5)
end

-- ==================== PARTÍCULAS ====================
function K.createParticle(parent, texture, color, size, lifetime, rate)
    local pe = Instance.new("ParticleEmitter")
    pe.Texture = texture
    pe.Color = color or ColorSequence.new(Color3.new(1, 1, 1))
    pe.Size = size or NumberSequence.new(1, 0)
    pe.Lifetime = lifetime or NumberRange.new(0.5, 1)
    pe.Rate = rate or 60
    pe.Parent = parent
    return pe
end

function K.removeParticle(pe) if pe then pe:Destroy() end end

-- ==================== HIGHLIGHT ====================
function K.createHighlight(parent, fillColor, outlineColor, fillTransparency, outlineTransparency)
    local hl = Instance.new("Highlight")
    hl.FillColor = fillColor or Color3.new(1, 1, 1)
    hl.OutlineColor = outlineColor or Color3.new(1, 1, 1)
    hl.FillTransparency = fillTransparency or 0.5
    hl.OutlineTransparency = outlineTransparency or 0
    hl.Parent = parent
    return hl
end

function K.removeHighlight(hl) if hl then hl:Destroy() end end

-- ==================== UI HELPERS ====================
function K.createFrame(parent, size, position, color)
    local f = Instance.new("Frame")
    f.Size = size
    f.Position = position
    f.BackgroundColor3 = color or Color3.new(1, 1, 1)
    f.BorderSizePixel = 0
    f.Parent = parent
    return f
end

function K.createLabel(parent, size, position, text, color, textSize, font)
    local l = Instance.new("TextLabel")
    l.Size = size
    l.Position = position
    l.BackgroundTransparency = 1
    l.Text = text or ""
    l.TextColor3 = color or Color3.new(1, 1, 1)
    l.TextSize = textSize or 14
    l.Font = font or Enum.Font.Gotham
    l.Parent = parent
    return l
end

function K.createButton(parent, size, position, text, color, callback)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = color or Color3.new(0.3, 0.3, 0.4)
    b.BorderSizePixel = 0
    b.Text = text or ""
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    if callback then b.MouseButton1Click:Connect(callback) end
    return b
end

function K.createImage(parent, size, position, image)
    local i = Instance.new("ImageLabel")
    i.Size = size
    i.Position = position
    i.BackgroundTransparency = 1
    i.Image = image or ""
    i.Parent = parent
    return i
end

-- ==================== TELEPORTE SEGURO ====================
function K.safeTeleport(position)
    K.disableVoid()
    local hrp = K.getHRP()
    if hrp then
        hrp.CFrame = CFrame.new(position)
        task.wait(0.3)
    end
    K.enableVoid()
end

-- ==================== WAIT ====================
function K.waitForCharacter(timeout)
    local start = tick()
    while not K.LocalPlayer.Character do
        if tick() - start > (timeout or 10) then return nil end
        task.wait(0.1)
    end
    return K.LocalPlayer.Character
end

-- ==================== CONTADORES ====================
K.COUNTERS = {}

function K.incrementCounter(name, amount) K.COUNTERS[name] = (K.COUNTERS[name] or 0) + (amount or 1) end
function K.getCounter(name) return K.COUNTERS[name] or 0 end
function K.resetCounter(name) K.COUNTERS[name] = 0 end

-- ==================== FILAS ====================
K.QUEUES = {}

function K.enqueue(queueName, item)
    K.QUEUES[queueName] = K.QUEUES[queueName] or {}
    table.insert(K.QUEUES[queueName], item)
end

function K.dequeue(queueName)
    local q = K.QUEUES[queueName]
    if not q or #q == 0 then return nil end
    return table.remove(q, 1)
end

function K.queueSize(queueName)
    local q = K.QUEUES[queueName]
    return q and #q or 0
end

-- ==================== EVENTOS ====================
K.EVENTS = {}

function K.on(event, callback)
    K.EVENTS[event] = K.EVENTS[event] or {}
    table.insert(K.EVENTS[event], callback)
end

function K.off(event, callback)
    local list = K.EVENTS[event]
    if not list then return end
    for i, cb in ipairs(list) do
        if cb == callback then
            table.remove(list, i)
            return
        end
    end
end

function K.fire(event, ...)
    local list = K.EVENTS[event]
    if not list then return end
    for _, cb in ipairs(list) do
        pcall(cb, ...)
    end
end

-- ==================== DEBUG ====================
K.DEBUG = false

function K.debugPrint(...)
    if K.DEBUG then print("[Kovak DEBUG]", ...) end
end

function K.setDebug(on) K.DEBUG = on end

-- ==================== INIT ====================
K.loadConfig()
K.initAnimHook()
K.startTierListener()  -- listener PRIMEIRO
K.startTierBroadcast() -- depois começa a transmitir

shared.Kovak = K
return K
