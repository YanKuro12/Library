local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Webhook = {}

local RARITY_COLORS = {
    Mythical = 16711680,
    Legendary = 16766720,
    Rare = 10181046,
    Uncommon = 3447003,
    Common = 9807270
}

local FRUIT_RARITY = {
    ["Rocket Fruit"] = "Common", ["Spin Fruit"] = "Common", ["Blade Fruit"] = "Common",
    ["Spring Fruit"] = "Common", ["Bomb Fruit"] = "Common", ["Smoke Fruit"] = "Common",
    ["Spike Fruit"] = "Common", ["Flame Fruit"] = "Uncommon", ["Falcon Fruit"] = "Uncommon",
    ["Ice Fruit"] = "Uncommon", ["Sand Fruit"] = "Uncommon", ["Dark Fruit"] = "Uncommon",
    ["Diamond Fruit"] = "Uncommon", ["Light Fruit"] = "Rare", ["Rubber Fruit"] = "Rare",
    ["Barrier Fruit"] = "Rare", ["Ghost Fruit"] = "Rare", ["Magma Fruit"] = "Rare",
    ["Quake Fruit"] = "Legendary", ["Buddha Fruit"] = "Legendary", ["Love Fruit"] = "Legendary",
    ["Spider Fruit"] = "Legendary", ["Sound Fruit"] = "Legendary", ["Phoenix Fruit"] = "Legendary",
    ["Portal Fruit"] = "Legendary", ["Rumble Fruit"] = "Legendary", ["Pain Fruit"] = "Legendary",
    ["Blizzard Fruit"] = "Legendary", ["Gravity Fruit"] = "Mythical", ["Mammoth Fruit"] = "Mythical",
    ["T-Rex Fruit"] = "Mythical", ["Dough Fruit"] = "Mythical", ["Shadow Fruit"] = "Mythical",
    ["Venom Fruit"] = "Mythical", ["Control Fruit"] = "Mythical", ["Gas Fruit"] = "Mythical",
    ["Spirit Fruit"] = "Mythical", ["Leopard Fruit"] = "Mythical", ["Yeti Fruit"] = "Mythical",
    ["Kitsune Fruit"] = "Mythical", ["Dragon Fruit"] = "Mythical"
}

function Webhook.SendLog(url, title, description, fields, color, footerText)
    if not url or url == "" then return end
    local lp = Players.LocalPlayer
    if not lp then return end
    local thumb = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. lp.UserId .. "&width=420&height=420&format=png"

    local embed = {
        ["author"] = { ["name"] = "KuroHub • Blox Fruits" },
        ["title"] = title,
        ["description"] = description,
        ["color"] = color or 3447003,
        ["thumbnail"] = { ["url"] = thumb },
        ["footer"] = { ["text"] = footerText or "KuroHub • Notifications", ["icon_url"] = thumb },
        ["timestamp"] = DateTime.now():ToIsoDate()
    }

    if fields and #fields > 0 then embed["fields"] = fields end

    local payload = {
        ["username"] = "KuroHub",
        ["avatar_url"] = thumb,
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

function Webhook.SendFruit(url, fruitName, source)
    local lp = Players.LocalPlayer
    if not lp then return end
    local rarity = FRUIT_RARITY[fruitName] or "Common"
    local color = RARITY_COLORS[rarity] or 3447003
    local cleanName = string.gsub(fruitName, " Fruit", "")

    local fields = {
        { ["name"] = "🍈 Fruit Obtained", ["value"] = cleanName, ["inline"] = false },
        { ["name"] = "👤 Character", ["value"] = lp.Name, ["inline"] = false },
        { ["name"] = "📦 Obtained From", ["value"] = source or "Random Fruit", ["inline"] = false },
        { ["name"] = "✨ Rarity", ["value"] = rarity, ["inline"] = false }
    }

    Webhook.SendLog(url, nil, nil, fields, color, "KuroHub • Fruit Notifications")
end

function Webhook.SendIsland(url, islandName, detail)
    local lp = Players.LocalPlayer
    local fields = {
        { ["name"] = "Event", ["value"] = "`" .. islandName .. "`", ["inline"] = false },
        { ["name"] = "Detail", ["value"] = "`" .. detail .. "`", ["inline"] = false },
        { ["name"] = "Character", ["value"] = "`" .. lp.Name .. "`", ["inline"] = false },
        { ["name"] = "JobId", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, nil, fields, 16776960, "KuroHub • Island Notifications")
end

function Webhook.SendConnection(url)
    local lp = Players.LocalPlayer
    local fields = {
        { ["name"] = "Character", ["value"] = "`" .. lp.Name .. "`", ["inline"] = true },
        { ["name"] = "User ID", ["value"] = "`" .. tostring(lp.UserId) .. "`", ["inline"] = true },
        { ["name"] = "Job ID", ["value"] = "`" .. game.JobId .. "`", ["inline"] = false }
    }
    Webhook.SendLog(url, nil, "Script berhasil terhubung.", fields, 3066993, "KuroHub • System Notifications")
end

return Webhook
