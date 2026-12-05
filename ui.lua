-- Kovak HUB v17 - UI (WindUI + KeySystem nativo com KeyValidator)
-- Interface completa com abas, seções, sliders, toggles, inputs, botões,
-- HUD dinâmica e sistema de key por classe. Inclui todos os controles
-- para as funções de combate, movimento, techs, troll e executor.

local K = shared.Kovak
if not K then return {} end

-- ==================== WINDUI ====================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not WindUI then
    K.notify("Kovak HUB", "Falha ao carregar UI", 3)
    return {}
end

-- ==================== KEY SYSTEM ====================
local function keyValidator(enteredKey)
    if K.CLASS_KEYS[enteredKey] then
        K.KEY_CLASS = K.CLASS_KEYS[enteredKey]
        pcall(function()
            if writefile then writefile(K.KEY_FILE, enteredKey) end
        end)
        return true
    end
    return false
end

pcall(function()
    if readfile and isfile and isfile(K.KEY_FILE) then
        local saved = readfile(K.KEY_FILE)
        if K.CLASS_KEYS[saved] then K.KEY_CLASS = K.CLASS_KEYS[saved] end
    end
end)

local Window = WindUI:CreateWindow({
    Title = "Kovak HUB",
    Icon = "crown",
    Author = "by [K]vk | v17",
    Folder = "KovakHUB",
    Size = UDim2.fromOffset(880, 740),
    Theme = "Dark",
    Transparent = true,
    Resizable = true,
    Background = "rbxassetid://134927494800983",
    BackgroundImageTransparency = 0.18,
    SideBarWidth = 230,
    HideSearchBar = true,
    ScrollBarEnabled = false,
    KeySystem = {
        KeyValidator = keyValidator,
        Note = "Insira sua key de acesso",
        Thumbnail = {
            Image = "rbxassetid://114892148816182",
            Title = "Kovak HUB",
        },
        URL = "https://discord.gg/324ZRneWac",
        SaveKey = true,
    },
})

Window:SetToggleKey(Enum.KeyCode.RightShift)

-- ==================== POPUP ====================
WindUI:Popup({
    Title = "Kovak HUB",
    Icon = "crown",
    Content = "Classe: " .. (K.KEY_CLASS or "FREE") .. " | v17 | Aproveite!",
    Image = "rbxassetid://114892148816182",
    Buttons = {
        {
            Title = "Copiar Discord",
            Icon = "copy",
            Variant = "Primary",
            Callback = function()
                pcall(function()
                    local c = setclipboard or toclipboard
                    if c then c("https://discord.gg/324ZRneWac") end
                end)
                WindUI:Notify({ Title = "Copiado", Content = "Link do Discord copiado!", Duration = 3, Icon = "check" })
            end,
        },
        {
            Title = "Fechar",
            Variant = "Secondary",
            Callback = function() end,
        },
    },
})

-- ==================== HUD ====================
local hud = Instance.new("ScreenGui")
hud.Name = "KovakHUD"
hud.ResetOnSpawn = false
hud.IgnoreGuiInset = true
hud.DisplayOrder = 10
hud.Parent = K.Services.CoreGui

local box = Instance.new("Frame")
box.Size = UDim2.new(0, 220, 0, 58)
box.Position = UDim2.new(1, -240, 0, 20)
box.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
box.BackgroundTransparency = 0.1
box.BorderSizePixel = 0
box.Parent = hud
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
local bs = Instance.new("UIStroke", box)
bs.Color = K.ClassColors[K.KEY_CLASS] or Color3.fromRGB(80, 220, 255)
bs.Thickness = 2
bs.Transparency = 0.1
K.Services.TweenService:Create(bs, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.5 }):Play()

local hudIcon = Instance.new("ImageLabel", box)
hudIcon.Size = UDim2.new(0, 28, 0, 28)
hudIcon.Position = UDim2.new(0, 12, 0, 15)
hudIcon.BackgroundTransparency = 1
hudIcon.Image = "rbxassetid://90176824669806"

local logo = Instance.new("TextLabel", box)
logo.Size = UDim2.new(1, -56, 0, 20)
logo.Position = UDim2.new(0, 46, 0, 6)
logo.BackgroundTransparency = 1
logo.Text = "Kovak HUB"
logo.TextColor3 = Color3.fromRGB(80, 220, 255)
logo.TextSize = 15
logo.Font = Enum.Font.GothamBold
logo.TextXAlignment = Enum.TextXAlignment.Left

local badge = Instance.new("TextLabel", box)
badge.Name = "Badge"
badge.Size = UDim2.new(0, 110, 0, 18)
badge.Position = UDim2.new(0, 46, 0, 32)
badge.BackgroundColor3 = K.ClassColors[K.KEY_CLASS] or Color3.fromRGB(80, 220, 255)
badge.BackgroundTransparency = 0.7
badge.BorderSizePixel = 0
badge.Text = K.KEY_CLASS or "FREE"
badge.TextColor3 = K.ClassColors[K.KEY_CLASS] or Color3.fromRGB(80, 220, 255)
badge.TextSize = 11
badge.Font = Enum.Font.GothamBold
Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 5)

-- ==================== ABAS ====================
local MainTab = Window:Tab({ Title = "Principal", Icon = "home" })
local CombatTab = Window:Tab({ Title = "Combate", Icon = "sword" })
local TechsTab = Window:Tab({ Title = "Techs", Icon = "zap" })
local TrollTab = Window:Tab({ Title = "Troll", Icon = "skull" })
local ExecTab = Window:Tab({ Title = "Executor", Icon = "star" })

-- ==================== MAIN ====================
local MoveSection = MainTab:Section({ Title = "Movimento", Opened = true })
MoveSection:Slider({ Title = "Speed", Value = { Min = 0, Max = 1000, Default = 16 }, Callback = function(v) K.CFG.Speed = v end })
MoveSection:Toggle({ Title = "Enable Speed", Value = false, Callback = function(v) K.CFG.SpeedOn = v shared.Kovak.modules.movement.applySpeed() end })
MoveSection:Slider({ Title = "Jump Power", Value = { Min = 50, Max = 500, Default = 50 }, Callback = function(v) K.CFG.JumpPower = v end })
MoveSection:Toggle({ Title = "Enable Jump Power", Value = false, Callback = function(v) K.CFG.JumpPowerOn = v shared.Kovak.modules.movement.applyJumpPower() end })
MoveSection:Slider({ Title = "Gravity", Value = { Min = 0, Max = 500, Default = 196.2 }, Callback = function(v) K.CFG.Gravity = v end })
MoveSection:Toggle({ Title = "Enable Gravity", Value = false, Callback = function(v) K.CFG.GravityOn = v shared.Kovak.modules.movement.applyGravity() end })
MoveSection:Toggle({ Title = "Infinite Jump", Value = false, Callback = function(v) K.CFG.InfJump = v shared.Kovak.modules.movement.toggleInfJump(v) end })
MoveSection:Toggle({ Title = "Fly (joystick)", Value = false, Callback = function(v) K.CFG.Fly = v if v then shared.Kovak.modules.movement.startFly() else shared.Kovak.modules.movement.stopFly() end end })
MoveSection:Slider({ Title = "Fly Speed", Value = { Min = 10, Max = 400, Default = 70 }, Callback = function(v) K.CFG.FlySpeed = v end })
MoveSection:Toggle({ Title = "Noclip", Value = false, Callback = function(v) K.CFG.Noclip = v shared.Kovak.modules.movement.toggleNoclip(v) end })
MoveSection:Toggle({ Title = "Fullbright", Value = false, Callback = function(v) shared.Kovak.modules.movement.toggleFullbright(v) end })
MoveSection:Toggle({ Title = "Auto Jump", Value = false, Callback = function(v) K.CFG.AutoJump = v shared.Kovak.modules.movement.toggleAutoJump(v) end })
MoveSection:Toggle({ Title = "Bunny Hop", Value = false, Callback = function(v) K.CFG.BunnyHop = v shared.Kovak.modules.movement.toggleBunnyHop(v) end })
MoveSection:Toggle({ Title = "Acrobatic Jump", Value = false, Callback = function(v) K.CFG.AcrobaticJump = v shared.Kovak.modules.movement.toggleAcrobaticJump(v) end })
MoveSection:Toggle({ Title = "FPS Boost", Value = false, Callback = function(v) shared.Kovak.modules.movement.toggleFPSBoost(v) end })
MoveSection:Toggle({ Title = "Antilag", Value = false, Callback = function(v) shared.Kovak.modules.movement.toggleAntilag(v) end })

local TP = MainTab:Section({ Title = "Teleporte Secreto", Opened = false })
TP:Button({ Title = "Black Box (Death Counter / Atomic Slash)", Icon = "map-pin", Callback = function() shared.Kovak.modules.movement.tpSecret("Black Box (Death Counter / Atomic Slash)") end })
TP:Button({ Title = "Destructive Cyborg Arms (East Void)", Icon = "map-pin", Callback = function() shared.Kovak.modules.movement.tpSecret("Destructive Cyborg Arms (East Void)") end })
TP:Button({ Title = "Mountain Opening (North Boundary)", Icon = "map-pin", Callback = function() shared.Kovak.modules.movement.tpSecret("Mountain Opening (North Boundary)") end })
TP:Button({ Title = "Under Map (Tunnels)", Icon = "map-pin", Callback = function() shared.Kovak.modules.movement.tpSecret("Under Map (Tunnels)") end })

-- ==================== COMBAT ====================
local AimSection = CombatTab:Section({ Title = "Mira / Matar", Opened = true })
AimSection:Toggle({ Title = "Kill Aura", Value = false, Callback = function(v) K.CFG.KillAura = v if v then shared.Kovak.modules.combat.startKillAura() else shared.Kovak.modules.combat.stopKillAura() end end })
AimSection:Slider({ Title = "Aura Range", Value = { Min = 5, Max = 40, Default = 18 }, Callback = function(v) K.CFG.AuraRange = v end })
AimSection:Toggle({ Title = "Aimbot", Value = false, Callback = function(v) K.CFG.Aimbot = v if v then shared.Kovak.modules.combat.startAimbot() else shared.Kovak.modules.combat.stopAimbot() end end })
AimSection:Slider({ Title = "Aimbot FOV", Value = { Min = 30, Max = 360, Default = 360 }, Callback = function(v) K.CFG.AimbotFOV = v end })

local DefenseSection = CombatTab:Section({ Title = "Defesa", Opened = true })
DefenseSection:Toggle({ Title = "Auto Parry", Value = false, Callback = function(v) K.CFG.AutoParry = v if v then shared.Kovak.modules.combat.startAutoParry() else shared.Kovak.modules.combat.stopAutoParry() end end })
DefenseSection:Toggle({ Title = "Auto Block", Value = false, Callback = function(v) K.CFG.AutoBlock = v if v then shared.Kovak.modules.combat.startAutoBlock() else shared.Kovak.modules.combat.stopAutoBlock() end end })
DefenseSection:Toggle({ Title = "Auto Counter", Value = false, Callback = function(v) K.CFG.AutoCounter = v if v then shared.Kovak.modules.combat.startAutoCounter() else shared.Kovak.modules.combat.stopAutoCounter() end end })
DefenseSection:Toggle({ Title = "Auto Evade", Value = false, Callback = function(v) K.CFG.AutoEvade = v if v then shared.Kovak.modules.combat.startAutoEvade() else shared.Kovak.modules.combat.stopAutoEvade() end end })
DefenseSection:Toggle({ Title = "Instinto Superior (VIP+)", Value = false, Callback = function(v) K.CFG.Instinct = v if v then shared.Kovak.modules.combat.startInstinct() else shared.Kovak.modules.combat.stopInstinct() end end })
DefenseSection:Toggle({ Title = "Auto Dodge", Value = false, Callback = function(v) K.CFG.AutoDodge = v if v then shared.Kovak.modules.combat.startAutoDodge() else shared.Kovak.modules.combat.stopAutoDodge() end end })
DefenseSection:Toggle({ Title = "Anti-Counter", Value = false, Callback = function(v) K.CFG.AntiCounter = v if v then shared.Kovak.modules.combat.startAntiCounter() else shared.Kovak.modules.combat.stopAntiCounter() end end })

local OffenseSection = CombatTab:Section({ Title = "Ataque", Opened = true })
OffenseSection:Toggle({ Title = "Auto Combo", Value = false, Callback = function(v) K.CFG.AutoCombo = v if v then shared.Kovak.modules.combat.startAutoCombo() else shared.Kovak.modules.combat.stopAutoCombo() end end })
OffenseSection:Toggle({ Title = "Hitbox Expander", Value = false, Callback = function(v) K.CFG.Hitbox = v shared.Kovak.modules.combat.toggleHitbox(v) end })
OffenseSection:Slider({ Title = "Hitbox Size", Value = { Min = 2, Max = 30, Default = 10 }, Callback = function(v) K.CFG.HitboxSize = v end })
OffenseSection:Toggle({ Title = "Underground (debaixo do mapa)", Value = false, Callback = function(v) K.CFG.Underground = v if v then shared.Kovak.modules.combat.startUnderground() else shared.Kovak.modules.combat.stopUnderground() end end })
OffenseSection:Slider({ Title = "Underground Depth", Value = { Min = 5, Max = 20, Default = 8 }, Callback = function(v) K.CFG.UndergroundDepth = v end })
OffenseSection:Toggle({ Title = "Auto Kill", Value = false, Callback = function(v) K.CFG.AutoKill = v if v then shared.Kovak.modules.combat.startAutoKill() else shared.Kovak.modules.combat.stopAutoKill() end end })
OffenseSection:Toggle({ Title = "Dash TP", Value = false, Callback = function(v) K.CFG.DashTP = v if v then shared.Kovak.modules.combat.startDashTP() else shared.Kovak.modules.combat.stopDashTP() end end })
OffenseSection:Toggle({ Title = "Auto Ult", Value = false, Callback = function(v) K.CFG.AutoUlt = v if v then shared.Kovak.modules.combat.startAutoUlt() else shared.Kovak.modules.combat.stopAutoUlt() end end })
OffenseSection:Toggle({ Title = "Instant Downslam", Value = false, Callback = function(v) K.CFG.InstantDownslam = v if v then shared.Kovak.modules.combat.startInstantDownslam() else shared.Kovak.modules.combat.stopInstantDownslam() end end })
OffenseSection:Toggle({ Title = "Aerial Uppercut", Value = false, Callback = function(v) K.CFG.AerialUppercut = v if v then shared.Kovak.modules.combat.startAerialUppercut() else shared.Kovak.modules.combat.stopAerialUppercut() end end })
OffenseSection:Toggle({ Title = "M1 Punish", Value = false, Callback = function(v) K.CFG.M1Punish = v if v then shared.Kovak.modules.combat.startM1Punish() else shared.Kovak.modules.combat.stopM1Punish() end end })
OffenseSection:Toggle({ Title = "M1 Hold", Value = false, Callback = function(v) K.CFG.M1Hold = v if v then shared.Kovak.modules.combat.startM1Hold() else shared.Kovak.modules.combat.stopM1Hold() end end })
OffenseSection:Toggle({ Title = "Auto Rotation", Value = false, Callback = function(v) K.CFG.AutoRotation = v if v then shared.Kovak.modules.combat.startAutoRotation() else shared.Kovak.modules.combat.stopAutoRotation() end end })

-- ==================== TECHS ====================
local TechsSection = TechsTab:Section({ Title = "Técnicas de Dash", Opened = true })
TechsSection:Button({ Title = "Oreo", Icon = "zap", Callback = function() shared.Kovak.modules.techs.Oreo() end })
TechsSection:Button({ Title = "K1NG", Icon = "crown", Callback = function() shared.Kovak.modules.techs.King() end })
TechsSection:Button({ Title = "Supa", Icon = "wind", Callback = function() shared.Kovak.modules.techs.Supa() end })
TechsSection:Button({ Title = "Loop Dash", Icon = "repeat", Callback = function() shared.Kovak.modules.techs.LoopDash() end })
TechsSection:Button({ Title = "Micro Dash", Icon = "wind", Callback = function() shared.Kovak.modules.techs.Micro() end })
TechsSection:Button({ Title = "Backdash Cancel", Icon = "undo", Callback = function() shared.Kovak.modules.techs.Backdash() end })
TechsSection:Button({ Title = "Twisted Dash", Icon = "tornado", Callback = function() shared.Kovak.modules.techs.Twisted() end })
TechsSection:Button({ Title = "Uppercut Dash", Icon = "arrow-up", Callback = function() shared.Kovak.modules.techs.Uppercut() end })
TechsSection:Button({ Title = "Kiba Tech", Icon = "flame", Callback = function() shared.Kovak.modules.techs.Kiba() end })
TechsSection:Button({ Title = "Humbled Tech", Icon = "fist", Callback = function() shared.Kovak.modules.techs.Humbled() end })
TechsSection:Button({ Title = "Instant Lee", Icon = "zap", Callback = function() shared.Kovak.modules.techs.InstantLee() end })
TechsSection:Button({ Title = "Instant Lethal", Icon = "skull", Callback = function() shared.Kovak.modules.techs.InstantLethal() end })
TechsSection:Button({ Title = "Shift Lock Loop v2", Icon = "lock", Callback = function() shared.Kovak.modules.techs.ShiftLockLoop() end })
TechsSection:Button({ Title = "True M1 Reset", Icon = "refresh-cw", Callback = function() shared.Kovak.modules.techs.TrueM1Reset() end })
TechsSection:Toggle({ Title = "Auto Tech (Uppercut)", Value = false, Callback = function(v) K.CFG.AutoTech = v if v then shared.Kovak.modules.techs.startAutoUppercutTech() else shared.Kovak.modules.techs.stopAutoUppercutTech() end end })

-- ==================== TROLL ====================
if K.canUse("PREMIUM") then
    local TrollSection = TrollTab:Section({ Title = "Controle de Jogadores", Opened = true })
    local targetInput
    TrollSection:Input({ Title = "Alvo (nome)", Placeholder = "Nome do jogador", Callback = function(txt) targetInput = txt end })
    TrollSection:Button({ Title = "Explode Alvo", Icon = "bomb", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.explodePlayer(p) end end })
    TrollSection:Button({ Title = "Kill Alvo", Icon = "skull", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.killPlayer(p) end end })
    TrollSection:Button({ Title = "Jumpscare Alvo", Icon = "ghost", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.jumpscarePlayer(p) end end })
    TrollSection:Button({ Title = "Bring Alvo", Icon = "magnet", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.bringPlayer(p) end end })
    TrollSection:Button({ Title = "Freeze Alvo", Icon = "snowflake", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.freezePlayer(p) end end })
    TrollSection:Button({ Title = "Spinbot Alvo", Icon = "rotate-cw", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.spinbotPlayer(p) end end })
    TrollSection:Button({ Title = "Fling Alvo", Icon = "arrow-up", Callback = function() local p = K.Services.Players:FindFirstChild(targetInput) if p then shared.Kovak.modules.troll.flingPlayer(p) end end })
end

if K.canUse("ADMIN") then
    local AdminSection = TrollTab:Section({ Title = "Admin", Opened = true })
    local adminTarget
    AdminSection:Input({ Title = "Alvo (nome)", Placeholder = "Nome", Callback = function(txt) adminTarget = txt end })
    AdminSection:Button({ Title = "Orbit Alvo", Icon = "rotate-cw", Callback = function() local p = K.Services.Players:FindFirstChild(adminTarget) if p then shared.Kovak.modules.troll.orbitPlayer(p) end end })
    AdminSection:Button({ Title = "Trashcan Alvo", Icon = "trash-2", Callback = function() local p = K.Services.Players:FindFirstChild(adminTarget) if p then shared.Kovak.modules.troll.trashcanPlayer(p) end end })
end

-- ==================== EXECUTOR ====================
if K.canUse("EXECUTOR") then
    local ExecSection = ExecTab:Section({ Title = "Poderes Divinos", Opened = true })
    ExecSection:Button({ Title = "Aplicar Animações Divinas", Icon = "sparkles", Callback = function() shared.Kovak.modules.executor.startExecutorAnims() end })
    ExecSection:Button({ Title = "Invisibilidade Real", Icon = "eye-off", Callback = function() shared.Kovak.modules.executor.startRealInvis(true) end })
    ExecSection:Button({ Title = "Instinto Superior Permanente", Icon = "shield", Callback = function() shared.Kovak.modules.executor.enablePermanentInstinct() end })
    local execTarget
    ExecSection:Input({ Title = "Alvo (nome)", Placeholder = "Nome", Callback = function(txt) execTarget = txt end })
    ExecSection:Button({ Title = "Rainbow Alvo", Icon = "palette", Callback = function() local p = K.Services.Players:FindFirstChild(execTarget) if p then shared.Kovak.modules.troll.rainbowPlayer(p) end end })
end

K.notify("Kovak HUB", "UI carregada | " .. (K.KEY_CLASS or "FREE"), 5)
