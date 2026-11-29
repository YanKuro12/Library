local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Webhook = {}

local RARITY_COLORS = {
    Mythical = 16711680,
    Legendary = 16766720,
    Rare = 10181046,
    Uncommon = 3447003,
    Common = 9807270,
    Important = 15844367
}

function Webhook.SendLog(url, title, description, fields, color, footerText)
    if not url or url == "" then return end
    local lp = Players.LocalPlayer
    if not lp then return end
    local req = request or http_request or (syn and syn.request)
    if not req then return end

    local thumb = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. lp.UserId .. "&width=420&height=420&format=png"

    local embed = {
        ["author"] = { ["name"] = "KuroHub • Blox Fruits" },
        ["color"] = color or 3447003,
        ["thumbnail"] = { ["url"] = thumb },
        ["footer"] = { ["text"] = footerText or ("KuroHub • Notifications | " .. os.date("%I:%M %p")), ["icon_url"] = thumb },
        ["timestamp"] = DateTime.now():ToIsoDate()
    }

    if title and title ~= "" then embed["title"] = title end
    if description and description ~= "" then embed["description"] = description end
    if fields and #fields > 0 then embed["fields"] = fields end

    local payload = {
        ["username"] = "KuroHub",
        ["avatar_url"] = thumb,
        ["embeds"] = { embed }
    }

    task.spawn(function()
        pcall(function()
            req({
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode(payload)
            })
        end)
    end)
end

function Webhook.SendFruit(url, action, fruitName, rarity)
    local lp = Players.LocalPlayer
    if not lp then return end
    local sourceLabel = "Random Fruit"
    if action == "StoreFruit" then
        sourceLabel = "Stored to Inventory"
    elseif action == "FruitBought" then
        sourceLabel = "Fruit Dealer"
    end

    local fields = {
        { ["name"] = "🍈 Fruit Obtained", ["value"] = fruitName, ["inline"] = false },
        { ["name"] = "👤 Character", ["value"] = lp.Name, ["inline"] = false },
        { ["name"] = "📦 Obtained From", ["value"] = sourceLabel, ["inline"] = false },
        { ["name"] = "✨ Rarity", ["value"] = rarity or "Common", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, nil, fields, RARITY_COLORS[rarity] or 3447003, "KuroHub • Fruit Notifications")
end

function Webhook.SendLoot(url, source, itemName, rarity)
    local lp = Players.LocalPlayer
    if not lp then return end
    local fields = {
        { ["name"] = "🎁 Item Obtained", ["value"] = itemName, ["inline"] = false },
        { ["name"] = "👤 Character", ["value"] = lp.Name, ["inline"] = false },
        { ["name"] = "📦 Obtained From", ["value"] = source or "Drop", ["inline"] = false },
        { ["name"] = "✨ Rarity", ["value"] = rarity or "Rare", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, nil, fields, RARITY_COLORS[rarity] or 15844367, "KuroHub • Loot Notifications")
end

function Webhook.SendLevelUp(url, oldLv, newLv)
    local lp = Players.LocalPlayer
    if not lp then return end
    local fields = {
        { ["name"] = "⬆️ Level Progress", ["value"] = "Lv. " .. tostring(oldLv) .. " ➔ Lv. " .. tostring(newLv), ["inline"] = false },
        { ["name"] = "👤 Character", ["value"] = lp.Name, ["inline"] = false }
    }
    Webhook.SendLog(url, nil, nil, fields, 10181046, "KuroHub • Level Notifications")
end

function Webhook.SendIsland(url, islandName, detail)
    local lp = Players.LocalPlayer
    if not lp then return end
    local fields = {
        { ["name"] = "Event", ["value"] = islandName, ["inline"] = false },
        { ["name"] = "Status", ["value"] = detail, ["inline"] = false },
        { ["name"] = "Character", ["value"] = lp.Name, ["inline"] = false },
        { ["name"] = "JobId", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, nil, fields, 16776960, "KuroHub • Event Notifications")
end

function Webhook.SendConnection(url)
    local lp = Players.LocalPlayer
    if not lp then return end
    local fields = {
        { ["name"] = "👤 Character", ["value"] = lp.Name, ["inline"] = false },
        { ["name"] = "User ID", ["value"] = tostring(lp.UserId), ["inline"] = false },
        { ["name"] = "Job ID", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, "Webhook berhasil terhubung.", fields, 3066993, "KuroHub • System Notifications")
end

return Webhook
