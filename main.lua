local Library = {}

local function fetch(fileName)
    local url = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/Library/" .. fileName
    local success, result = pcall(function()
        return loadstring(game:HttpGet(url))()
    end)
    if success then
        return result
    else
        error("Gagal memuat " .. fileName .. ": " .. tostring(result))
    end
end

Library.Theme = fetch("Theme.lua")
Library.Components = fetch("Components.lua")
Library.Window = fetch("Window.lua")
Library.Webhook = fetch("Webhook.lua")
Library.Events = fetch("Events.lua")
Library.Quest = fetch("Quest.lua")

return Library