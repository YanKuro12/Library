local Library = {}

local BASE_URL = "https://raw.githubusercontent.com/YanKuro12/Library/main/"

local function fetch(fileName)
    local url = BASE_URL .. fileName

    local success, source = pcall(function()
        return game:HttpGet(url)
    end)

    if not success then
        error("[KuroHub] Gagal mengunduh " .. fileName .. ": " .. tostring(source), 2)
    end

    if type(source) ~= "string" or source == "" then
        error("[KuroHub] Source kosong atau tidak valid: " .. fileName, 2)
    end

    local compileSuccess, chunk = pcall(function()
        return loadstring(source)
    end)

    if not compileSuccess or type(chunk) ~= "function" then
        error("[KuroHub] Gagal compile " .. fileName .. ": " .. tostring(chunk), 2)
    end

    local executeSuccess, result = pcall(chunk)

    if not executeSuccess then
        error("[KuroHub] Gagal menjalankan " .. fileName .. ": " .. tostring(result), 2)
    end

    if type(result) ~= "table" then
        error("[KuroHub] Module harus mengembalikan table: " .. fileName, 2)
    end

    return result
end

local modules = {
    "Theme", "Components", "Window", "Webhook",
    "Events", "Quest", "Status", "Material",
    "Recipes", "Npc", "Boss", "SaveSystem", "Handler"
}

for _, name in ipairs(modules) do
    Library[name] = fetch(name .. ".lua")
end

return Library