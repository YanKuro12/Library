local Library = {}

local BASE_URL = "https://raw.githubusercontent.com/YanKuro12/Library/main/"

local function fetch(fileName)
    local url = BASE_URL .. fileName

    -- Download source
    local success, source = pcall(function()
        return game:HttpGet(url)
    end)

    if not success then
        error(
            "[KuroHub] Gagal mengunduh " ..
            fileName .. ": " .. tostring(source),
            2
        )
    end

    if type(source) ~= "string" or source == "" then
        error(
            "[KuroHub] Source kosong atau tidak valid: " .. fileName,
            2
        )
    end

    -- Compile source
    local compileSuccess, chunk = pcall(function()
        return loadstring(source)
    end)

    if not compileSuccess then
        error(
            "[KuroHub] Gagal compile " ..
            fileName .. ": " .. tostring(chunk),
            2
        )
    end

    if type(chunk) ~= "function" then
        error(
            "[KuroHub] Source tidak menghasilkan function: " ..
            fileName,
            2
        )
    end

    -- Execute module
    local executeSuccess, result = pcall(chunk)

    if not executeSuccess then
        error(
            "[KuroHub] Gagal menjalankan " ..
            fileName .. ": " .. tostring(result),
            2
        )
    end

    if type(result) ~= "table" then
        error(
            "[KuroHub] Module harus mengembalikan table: " ..
            fileName,
            2
        )
    end

    return result
end

Library.Theme = fetch("Theme.lua")
Library.Components = fetch("Components.lua")
Library.Window = fetch("Window.lua")
Library.Webhook = fetch("Webhook.lua")
Library.Events = fetch("Events.lua")
Library.Quest = fetch("Quest.lua")
Library.Status = fetch("Status.lua")
Library.Material = fetch("Material.lua")
Library.Npc = fetch("Npc.lua")
Library.Boss = fetch("Boss.lua")
Library.SaveSystem = fetch("SaveSystem.lua")
Library.Handler = fetch("Handler.lua")

return Library
