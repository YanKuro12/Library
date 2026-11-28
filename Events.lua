local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

local Events = {}

function Events.Start(WebhookURL, WebhookModule)
    if not WebhookURL or WebhookURL == "" then return end

    LP.OnTeleport:Connect(function()
        WebhookModule.SendLog(WebhookURL, "Player Teleport/Kick", "Player terdeteksi keluar dari server atau teleport.", {}, 15158332)
    end)

    task.spawn(function()
        local RS = game:GetService("ReplicatedStorage")
        local CommE = RS:WaitForChild("Remotes"):WaitForChild("CommE", 10)
        if CommE then
            CommE.OnClientEvent:Connect(function(action, fruitName)
                if action == "StoreFruit" or action == "FruitBought" then
                    local fields = {
                        { ["name"] = "Fruit Name", ["value"] = "`" .. tostring(fruitName) .. "`", ["inline"] = true },
                        { ["name"] = "Action", ["value"] = action, ["inline"] = true }
                    }
                    WebhookModule.SendLog(WebhookURL, "Store Fruit Berhasil", "Sistem mendeteksi transaksi fruit.", fields, 16766720)
                end
            end)
        end
    end)

    task.spawn(function()
        local RS = game:GetService("ReplicatedStorage")
        local CommE = RS:WaitForChild("Remotes"):WaitForChild("CommE", 10)
        if CommE then
            CommE.OnClientEvent:Connect(function(action, data)
                if action == "GachaFruit" or action == "RandomFruit" then
                    local fields = {
                        { ["name"] = "Result", ["value"] = "`" .. tostring(data) .. "`", ["inline"] = false }
                    }
                    WebhookModule.SendLog(WebhookURL, "Gacha Berhasil", "Player mendapatkan fruit dari gacha.", fields, 10181046)
                end
            end)
        end
    end)

    task.spawn(function()
        local notifiedIslands = {}
        while task.wait(5) do
            if not WebhookURL or WebhookURL == "" then break end
            
            local islands = {
                { Name = "Prehistoric Island", ID = "PrehistoricIsland" },
                { Name = "Mirage Island", ID = "MirageIsland" },
                { Name = "Sea Beast", ID = "SeaBeast" }
            }

            for _, island in ipairs(islands) do
                local found = Workspace:FindFirstChild(island.Name) or Workspace:FindFirstChild(island.ID)
                if found and not notifiedIslands[island.Name] then
                    notifiedIslands[island.Name] = true
                    local fields = {
                        { ["name"] = "Island/Event", ["value"] = island.Name, ["inline"] = true },
                        { ["name"] = "Status", ["value"] = "Spawned/Active", ["inline"] = true }
                    }
                    WebhookModule.SendLog(WebhookURL, "Island Event Terdeteksi", "Event muncul saat player AFK.", fields, 3447003)
                elseif not found and notifiedIslands[island.Name] then
                    notifiedIslands[island.Name] = false
                end
            end
        end
    end)
end

return Events