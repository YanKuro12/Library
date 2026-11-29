local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local LP = Players.LocalPlayer
local Events = {}

local FruitRarity = {
    ["Rocket"] = "Common", ["Spin"] = "Common", ["Blade"] = "Common", ["Spring"] = "Common",
    ["Bomb"] = "Common", ["Smoke"] = "Common", ["Spike"] = "Common", ["Flame"] = "Uncommon",
    ["Falcon"] = "Uncommon", ["Ice"] = "Uncommon", ["Sand"] = "Uncommon", ["Dark"] = "Uncommon",
    ["Diamond"] = "Uncommon", ["Light"] = "Rare", ["Rubber"] = "Rare", ["Barrier"] = "Rare",
    ["Ghost"] = "Rare", ["Magma"] = "Rare", ["Quake"] = "Legendary", ["Buddha"] = "Legendary",
    ["Love"] = "Legendary", ["Spider"] = "Legendary", ["Sound"] = "Legendary", ["Phoenix"] = "Legendary",
    ["Portal"] = "Legendary", ["Rumble"] = "Legendary", ["Pain"] = "Legendary", ["Blizzard"] = "Legendary",
    ["Gravity"] = "Mythical", ["Mammoth"] = "Mythical", ["T-Rex"] = "Mythical", ["Dough"] = "Mythical",
    ["Shadow"] = "Mythical", ["Venom"] = "Mythical", ["Control"] = "Mythical", ["Gas"] = "Mythical",
    ["Spirit"] = "Mythical", ["Leopard"] = "Mythical", ["Yeti"] = "Mythical", ["Kitsune"] = "Mythical",
    ["Dragon"] = "Mythical", ["Dragon East"] = "Mythical", ["Dragon West"] = "Mythical"
}

local ImportantLoot = {
    ["Fist of Darkness"] = { Rarity = "Mythical", Source = "Chest" },
    ["God's Chalice"] = { Rarity = "Important", Source = "Chest" },
    ["Shark Tooth"] = { Rarity = "Rare", Source = "Sea Event" },
    ["Terror Eye"] = { Rarity = "Rare", Source = "Sea Event" },
    ["Shark Fin"] = { Rarity = "Rare", Source = "Sea Event" },
    ["Monster Magnet"] = { Rarity = "Rare", Source = "Sea Event" },
    ["Leviathan Heart"] = { Rarity = "Mythical", Source = "Leviathan Boss" },
    ["Leviathan Scale"] = { Rarity = "Legendary", Source = "Leviathan Boss" },
    ["Sunken Chest"] = { Rarity = "Important", Source = "Fishing" },
    ["Note in a Bottle"] = { Rarity = "Rare", Source = "Fishing" }
}

local function GetRarity(fruitName)
    for name, rarity in pairs(FruitRarity) do
        if string.find(fruitName, name, 1, true) then
            return rarity
        end
    end
    return "Common"
end

local function getUrl()
    local url = tostring(_G.KuroWebhook or "")
    if url ~= "" and string.find(url, "discord.com/api/webhooks/", 1, true) then
        return url
    end
    return nil
end

function Events.Start(WebhookModule)
    if not WebhookModule then return end

    local kickSent = false
    GuiService.ErrorMessageChanged:Connect(function()
        local url = getUrl()
        local cfg = _G.KuroWebhookConfig or {}
        if url and cfg.KickDisconnect and not kickSent then
            local msg = GuiService:GetErrorMessage()
            if msg and msg ~= "" then
                kickSent = true
                WebhookModule.SendLog(url, "KuroHub Notification", "Terputus dari server: `" .. tostring(msg) .. "`", {}, 15158332)
            end
        end
    end)

    LP.OnTeleport:Connect(function()
        local url = getUrl()
        local cfg = _G.KuroWebhookConfig or {}
        if url and cfg.KickDisconnect then
            WebhookModule.SendLog(url, "KuroHub Notification", "Player keluar dari server atau berpindah tempat.", {}, 15158332)
        end
    end)

    task.spawn(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
        local commE = remotes and remotes:WaitForChild("CommE", 10)
        if commE then
            commE.OnClientEvent:Connect(function(action, fruitName)
                local url = getUrl()
                local cfg = _G.KuroWebhookConfig or {}
                if not url or type(fruitName) ~= "string" then return end

                if (action == "FruitBought" or action == "GachaFruit") and cfg.RandomFruit then
                    WebhookModule.SendFruit(url, action, fruitName, GetRarity(fruitName))
                elseif action == "StoreFruit" and cfg.FruitStorage then
                    WebhookModule.SendFruit(url, action, fruitName, GetRarity(fruitName))
                end
            end)
        end
    end)

    task.spawn(function()
        local lastLevel = 0
        task.wait(3)
        pcall(function()
            if LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Level") then
                lastLevel = LP.Data.Level.Value
            end
        end)
        while task.wait(3) do
            pcall(function()
                local data = LP:FindFirstChild("Data")
                if data and data:FindFirstChild("Level") then
                    local currentLevel = data.Level.Value
                    if currentLevel > lastLevel and lastLevel > 0 then
                        local url = getUrl()
                        local cfg = _G.KuroWebhookConfig or {}
                        if url and cfg.LevelUp then
                            WebhookModule.SendLevelUp(url, lastLevel, currentLevel)
                        end
                    end
                    lastLevel = currentLevel
                end
            end)
        end
    end)

    task.spawn(function()
        local notifiedEvents = {}
        local currentEvents = {
            { Name = "Prehistoric Island", ID = "PrehistoricIsland" },
            { Name = "Mirage Island", ID = "MysticIsland" },
            { Name = "Kitsune Island", ID = "KitsuneIsland" },
            { Name = "Frozen Dimension", ID = "FrozenDimension" },
            { Name = "Terrorshark", ID = "Terrorshark" },
            { Name = "Sea Beast", ID = "SeaBeast" },
            { Name = "Rumbling Waters", ID = "RumblingWaters" },
            { Name = "Haunted Shipwreck", ID = "HauntedShipwreck" },
            { Name = "Treasure Island", ID = "TreasureIsland" }
        }

        while task.wait(5) do
            local url = getUrl()
            local cfg = _G.KuroWebhookConfig or {}
            if url and cfg.EventSpawn then
                local map = Workspace:FindFirstChild("Map")
                for _, ev in ipairs(currentEvents) do
                    local found = Workspace:FindFirstChild(ev.Name)
                        or Workspace:FindFirstChild(ev.ID)
                        or (map and map:FindFirstChild(ev.ID))
                    if found and not notifiedEvents[ev.Name] then
                        notifiedEvents[ev.Name] = true
                        WebhookModule.SendIsland(url, ev.Name, "Spawned")
                    elseif not found and notifiedEvents[ev.Name] then
                        notifiedEvents[ev.Name] = false
                    end
                end
            end
        end
    end)

    task.spawn(function()
        local seenItems = {}
        local function watchBackpack(bp)
            if not bp then return end
            for _, item in ipairs(bp:GetChildren()) do
                seenItems[item.Name] = true
            end
            bp.ChildAdded:Connect(function(item)
                local itemName = item.Name
                local url = getUrl()
                local cfg = _G.KuroWebhookConfig or {}
                if url and cfg.RandomFruit and ImportantLoot[itemName] and not seenItems[itemName] then
                    seenItems[itemName] = true
                    local data = ImportantLoot[itemName]
                    WebhookModule.SendLoot(url, data.Source, itemName, data.Rarity)
                end
                item.AncestryChanged:Connect(function()
                    if item.Parent ~= bp then
                        seenItems[itemName] = nil
                    end
                end)
            end)
        end

        if LP:FindFirstChild("Backpack") then
            watchBackpack(LP.Backpack)
        end
        LP.ChildAdded:Connect(function(child)
            if child.Name == "Backpack" then
                watchBackpack(child)
            end
        end)
    end)
end

return Events
