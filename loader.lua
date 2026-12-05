-- Kovak HUB v17 - Loader
-- GitHub: cidkagenoushadow705/kovak-hub

local BASE_URL = "https://raw.githubusercontent.com/ShadowTheTrueAura/kovak-hub/main/"

local MODULES = {
    "utils",
    "combat",
    "movement",
    "techs",
    "troll",
    "executor",
    "ui"
}

local loaded = {}

for _, mod in ipairs(MODULES) do
    local url = BASE_URL .. mod .. ".lua"
    local ok, src = pcall(game.HttpGet, game, url)
    if not ok or not src then
        warn("[Kovak HUB] Falha ao baixar módulo: " .. mod)
        continue
    end
    local fn = loadstring(src)
    if not fn then
        warn("[Kovak HUB] Erro de sintaxe em: " .. mod)
        continue
    end
    local result = fn()
    if result then loaded[mod] = result end
    print("[Kovak HUB] Carregado: " .. mod)
end

if shared.Kovak then
    shared.Kovak.modules = loaded
    if shared.Kovak.init then shared.Kovak.init() end
end

print("[Kovak HUB] v17 carregado | cidkagenoushadow705/kovak-hub")
