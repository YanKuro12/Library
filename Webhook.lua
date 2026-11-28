local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Webhook = {}

function Webhook.SendLog(url, title, description, fields, color)
    if not url or url == "" then return end
    local lp = Players.LocalPlayer
    if not lp then return end
    local thumb = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. lp.UserId .. "&width=420&height=420&format=png"
    
    local embed = {
        ["title"] = title,
        ["description"] = description,
        ["color"] = color or 3447003,
        ["thumbnail"] = { ["url"] = thumb },
        ["footer"] = { ["text"] = "KuroHub | " .. os.date("%I:%M %p"), ["icon_url"] = thumb },
        ["timestamp"] = DateTime.now():ToIsoDate()
    }

    if fields and #fields > 0 then embed["fields"] = fields end

    local payload = { 
        ["username"] = "KuroHub", 
        ["avatar_url"] = "https://i.imgur.com/8Q9Z4X7.png",
        ["embeds"] = { embed } 
    }

    task.spawn(function()
        pcall(function()
            request({
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode(payload)
            })
        end)
    end)
end

function Webhook.SendIsland(url, islandName, detail)
    local lp = Players.LocalPlayer
    local fields = {
        { ["name"] = "Event", ["value"] = "`" .. islandName .. "`", ["inline"] = false },
        { ["name"] = "Detail", ["value"] = "`" .. detail .. "`", ["inline"] = false },
        { ["name"] = "Username", ["value"] = "`" .. lp.Name .. "`", ["inline"] = false },
        { ["name"] = "PlaceId", ["value"] = "`" .. tostring(game.PlaceId) .. "`", ["inline"] = false },
        { ["name"] = "JobId", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, "KuroHub Notification", "Island Event Terdeteksi", fields, 16776960)
end

function Webhook.SendFruit(url, action, fruitName, rarity)
    local color = 3447003
    if rarity == "Mythical" then color = 16711680
    elseif rarity == "Legendary" then color = 16766720
    elseif rarity == "Rare" then color = 10181046
    end
    local fields = {
        { ["name"] = "Action", ["value"] = "`" .. action .. "`", ["inline"] = true },
        { ["name"] = "Rarity", ["value"] = "`" .. rarity .. "`", ["inline"] = true },
        { ["name"] = "Fruit Name", ["value"] = "**" .. fruitName .. "**", ["inline"] = false }
    }
    Webhook.SendLog(url, "KuroHub Notification", "Player mendapatkan fruit baru.", fields, color)
end

function Webhook.SendConnection(url)
    local lp = Players.LocalPlayer
    local fields = {
        { ["name"] = "Username", ["value"] = "`" .. lp.Name .. "`", ["inline"] = true },
        { ["name"] = "User ID", ["value"] = "`" .. tostring(lp.UserId) .. "`", ["inline"] = true },
        { ["name"] = "Job ID", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, "KuroHub Notification", "Script berhasil dijalankan.", fields, 3066993)
end

return Webhook