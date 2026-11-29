local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local Events = {}

local FruitRarity = {
    ["Rocket"] = "Common", ["Spin"] = "Common", ["Blade"] = "Common", ["Spring"] = "Common", 
    ["Bomb"] = "Common", ["Smoke"] = "Common", ["Spike"] = "Common", ["Flame"] = "Common", 
    ["Sand"] = "Common", ["Dark"] = "Uncommon", ["Diamond"] = "Uncommon", ["Light"] = "Rare",
    ["Rubber"] = "Rare", ["Ghost"] = "Rare", ["Magma"] = "Rare", ["Quake"] = "Legendary", 
    ["Love"] = "Legendary", ["Spider"] = "Legendary", ["Sound"] = "Legendary", ["Phoenix"] = "Legendary",
    ["Portal"] = "Legendary", ["Rumble"] = "Legendary", ["Pain"] = "Legendary", ["Blizzard"] = "Legendary",
    ["Gravity"] = "Mythical", ["Mammoth"] = "Mythical", ["T-Rex"] = "Mythical", ["Dough"] = "Mythical", 
    ["Shadow"] = "Mythical", ["Venom"] = "Mythical", ["Control"] = "Mythical", ["Gas"] = "Mythical",
    ["Spirit"] = "Mythical", ["Leopard"] = "Mythical", ["Yeti"] = "Mythical", ["Kitsune"] = "Mythical",
    ["Dragon"] = "Mythical", ["Dragon East"] = "Mythical"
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
        if string.find(fruitName, name) then return rarity end
    end
    return "Unknown"
end

function Events.Start(WebhookURL, WebhookModule)
    if not WebhookURL or WebhookURL == "" then return end

    LP.OnTeleport:Connect(function()
        WebhookModule.SendLog(WebhookURL, "KuroHub Notification", "Player terdeteksi keluar dari server atau teleport.", {}, 15158332)
    end)

    task.spawn(function()
        local RS = game:GetService("ReplicatedStorage")
        local CommE = RS:WaitForChild("Remotes"):WaitForChild("CommE", 10)
        if CommE then
            CommE.OnClientEvent:Connect(function(action, fruitName)
                if (action == "StoreFruit" or action == "FruitBought" or action == "GachaFruit") and type(fruitName) == "string" then
                    local rarity = GetRarity(fruitName)
                    WebhookModule.SendFruit(WebhookURL, action, fruitName, rarity)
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
            if not WebhookURL or WebhookURL == "" then break end
            pcall(function()
                local data = LP:FindFirstChild("Data")
                if data and data:FindFirstChild("Level") then
                    local currentLevel = data.Level.Value
                    if currentLevel > lastLevel and lastLevel > 0 then
                        WebhookModule.SendLevelUp(WebhookURL, lastLevel, currentLevel)
                    end
                    lastLevel = currentLevel
                end
            end)
        end
    end)

    task.spawn(function()
        local notifiedEvents = {}
        while task.wait(5) do
            if not WebhookURL or WebhookURL == "" then break end
            
            local currentEvents = {
                { Name = "Prehistoric Island", ID = "PrehistoricIsland" },
                { Name = "Mirage Island", ID = "MirageIsland" },
                { Name = "Kitsune Island", ID = "KitsuneIsland" },
                { Name = "Frozen Dimension", ID = "FrozenDimension" },
                { Name = "Terrorshark", ID = "Terrorshark" },
                { Name = "Sea Beast", ID = "SeaBeast" },
                { Name = "Rumbling Waters", ID = "RumblingWaters" },
                { Name = "Haunted Shipwreck", ID = "HauntedShipwreck" },
                { Name = "Treasure Island", ID = "TreasureIsland" }
            }

            for _, ev in ipairs(currentEvents) do
                local found = Workspace:FindFirstChild(ev.Name) or Workspace:FindFirstChild(ev.ID)
                if found and not notifiedEvents[ev.Name] then
                    notifiedEvents[ev.Name] = true
                    WebhookModule.SendIsland(WebhookURL, ev.Name, "Spawned")
                elseif not found and notifiedEvents[ev.Name] then
                    notifiedEvents[ev.Name] = false
                end
            end
        end
    end)

    task.spawn(function()
        local seenItems = {}
        task.wait(2)
        pcall(function()
            for _, item in pairs(LP.Backpack:GetChildren()) do
                seenItems[item.Name] = true
            end
        end)
        LP.Backpack.ChildAdded:Connect(function(item)
            if not WebhookURL or WebhookURL == "" then return end
            local itemName = item.Name
            if ImportantLoot[itemName] and not seenItems[itemName] then
                seenItems[itemName] = true
                local data = ImportantLoot[itemName]
                WebhookModule.SendLoot(WebhookURL, data.Source, itemName, data.Rarity)
            end
            item.AncestryChanged:Connect(function()
                if item.Parent ~= LP.Backpack then
                    seenItems[itemName] = nil
                end
            end)
        end)
    end)
end

return Events