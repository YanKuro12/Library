local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local Status = {}

Status.Data = {
    Level = "Unavailable",
    Beli = "Unavailable",
    Fragments = "Unavailable",
    Race = "Unavailable",
    Elite = "Elite Progress: 0",
    Ken = "0 / 5000",
    CakePrince = "Killed: 0 / 500",
    Mirage = "Mirage Island: ❌",
    Moon = "Phase 🌑 : 0/8 0 Sec",
    Prehistoric = "Prehistoric Island: ❌",
    Spy = "Checking...",
    Awakened = "Auto Awakened Bosses is off",
    RaceTier = "Tier: 1",
    PullLever = "Pull Lever: ❌"
}

local MOON_PHASES = {
    ["9709149431"] = "Phase 🌕 : 8/8",
    ["9709149052"] = "Phase 🌔 : 7/8",
    ["9709143733"] = "Phase 🌓 : 6/8",
    ["9709135895"] = "Phase 🌒 : 5/8",
    ["9709150086"] = "Phase 🌑 : 4/8",
    ["9709139597"] = "Phase 🌘 : 3/8",
    ["9709149680"] = "Phase 🌗 : 2/8",
    ["9709150401"] = "Phase 🌖 : 1/8"
}

local function formatNumber(value)
    local num = tonumber(value)
    if not num then return "Unavailable" end
    local absNum = math.abs(num)
    if absNum >= 1e12 then
        return string.format("%.2fT", num / 1e12)
    elseif absNum >= 1e9 then
        return string.format("%.2fB", num / 1e9)
    elseif absNum >= 1e6 then
        return string.format("%.2fM", num / 1e6)
    elseif absNum >= 1e3 then
        return string.format("%.2fK", num / 1e3)
    end
    return tostring(math.floor(num))
end

local function findLocation(locationName, mapModelName)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if locations and locations:FindFirstChild(locationName) then return true end

    local map = Workspace:FindFirstChild("Map")
    if map and mapModelName and map:FindFirstChild(mapModelName) then return true end

    return Workspace:FindFirstChild(locationName) ~= nil
        or (mapModelName ~= nil and Workspace:FindFirstChild(mapModelName) ~= nil)
end

local function getMoonStatus()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then return "Phase 🌑 : 0/8 0 Sec" end

    local moonId = string.match(tostring(sky.MoonTextureId or ""), "%d+")
    local phaseText = MOON_PHASES[moonId] or "Phase 🌑 : 0/8"
    local clock = Lighting.ClockTime
    local secsLeft = 0

    if clock >= 18 then
        secsLeft = math.floor(((24 - clock) + 5) * 60)
    elseif clock < 5 then
        secsLeft = math.floor((5 - clock) * 60)
    end

    return phaseText .. " " .. tostring(math.max(0, secsLeft)) .. " Sec"
end

local function safeSet(card, value)
    if card and card.set then
        pcall(function()
            card.set(tostring(value))
        end)
    end
end

function Status.Start(cards)
    cards = cards or {}

    task.spawn(function()
        while true do
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local commF = remotes and remotes:FindFirstChild("CommF_")
                if not commF or not LP.Character then return end

                local cakeRes = commF:InvokeServer("CakePrinceSpawner")
                if type(cakeRes) == "number" then
                    Status.Data.CakePrince = "Killed: " .. tostring(math.max(0, 500 - cakeRes)) .. " / 500"
                elseif type(cakeRes) == "string" then
                    local left = string.match(cakeRes, "%d+")
                    if left then
                        Status.Data.CakePrince = "Killed: " .. tostring(math.max(0, 500 - tonumber(left))) .. " / 500"
                    elseif string.find(string.lower(cakeRes), "open", 1, true) then
                        Status.Data.CakePrince = "Portal Ready"
                    end
                end

                local eliteRes = commF:InvokeServer("EliteHunter", "Progress")
                if type(eliteRes) == "number" then
                    Status.Data.Elite = "Elite Progress: " .. tostring(eliteRes)
                elseif type(eliteRes) == "string" then
                    local count = string.match(eliteRes, "%d+")
                    if count then Status.Data.Elite = "Elite Progress: " .. tostring(count) end
                end

                local kenExp = LP:GetAttribute("KenExp") or LP:GetAttribute("ObservationExp")
                if not kenExp and LP:FindFirstChild("Data") then
                    local kObj = LP.Data:FindFirstChild("KenExp") or LP.Data:FindFirstChild("ObservationExp") or LP.Data:FindFirstChild("KenLevel")
                    if kObj then kenExp = kObj.Value end
                end
                if not kenExp or tonumber(kenExp) == 0 then
                    local kenRes = commF:InvokeServer("KenTalk", "Check")
                    if type(kenRes) == "number" and kenRes > 0 then
                        kenExp = kenRes
                    elseif type(kenRes) == "string" then
                        kenExp = string.match(kenRes, "%d+") or kenRes
                    end
                end
                if kenExp then
                    Status.Data.Ken = tostring(kenExp) .. " / 5000"
                end

                local spyRes = commF:InvokeServer("InfoLeviathan", "1")
                if type(spyRes) == "number" then
                    Status.Data.Spy = spyRes <= 0 and "Ready To Bribe Spy" or ("Cooldown: " .. tostring(math.floor(spyRes)) .. "s")
                elseif type(spyRes) == "string" then
                    local lowerSpy = string.lower(spyRes)
                    if string.find(lowerSpy, "cool", 1, true) or string.find(lowerSpy, "wait", 1, true) then
                        Status.Data.Spy = "Spy On Cooldown"
                    else
                        Status.Data.Spy = "Ready To Bribe Spy"
                    end
                end

                local leverRes = commF:InvokeServer("CheckTempleDoor")
                if leverRes == true or leverRes == 1 or (type(leverRes) == "string" and (string.find(string.lower(leverRes), "open", 1, true) or string.find(string.lower(leverRes), "true", 1, true))) then
                    Status.Data.PullLever = "Pull Lever: ✅"
                else
                    Status.Data.PullLever = "Pull Lever: ❌"
                end

                local tierRes = commF:InvokeServer("UpgradeRace", "Check")
                if type(tierRes) == "table" then
                    local t = tierRes.Tier or tierRes[1]
                    if t then Status.Data.RaceTier = "Tier: " .. tostring(t) end
                elseif type(tierRes) == "number" then
                    Status.Data.RaceTier = "Tier: " .. tostring(tierRes)
                elseif type(tierRes) == "string" then
                    local t = string.match(tierRes, "%d+")
                    if t then Status.Data.RaceTier = "Tier: " .. tostring(t) end
                else
                    local wRes = commF:InvokeServer("Wenlocktoad", "1")
                    if type(wRes) == "number" then
                        Status.Data.RaceTier = "Tier: " .. tostring(wRes)
                    elseif type(wRes) == "string" then
                        local t = string.match(wRes, "%d+")
                        if t then Status.Data.RaceTier = "Tier: " .. tostring(t) end
                    end
                end
            end)
            task.wait(6)
        end
    end)

    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                local data = LP:FindFirstChild("Data")
                if data then
                    local level = data:FindFirstChild("Level")
                    local beli = data:FindFirstChild("Beli")
                    local fragments = data:FindFirstChild("Fragments")
                    local race = data:FindFirstChild("Race")

                    Status.Data.Level = level and tostring(level.Value) or "Unavailable"
                    Status.Data.Beli = beli and ("$" .. formatNumber(beli.Value)) or "Unavailable"
                    Status.Data.Fragments = fragments and formatNumber(fragments.Value) or "Unavailable"
                    Status.Data.Race = race and tostring(race.Value) or "Unavailable"
                end

                local enemies = Workspace:FindFirstChild("Enemies")
                local doughKing = (enemies and enemies:FindFirstChild("Dough King")) or ReplicatedStorage:FindFirstChild("Dough King")
                local cakePrince = (enemies and enemies:FindFirstChild("Cake Prince")) or ReplicatedStorage:FindFirstChild("Cake Prince")

                local cakeDisplay = Status.Data.CakePrince
                if doughKing then
                    cakeDisplay = "Dough King Spawned"
                elseif cakePrince then
                    cakeDisplay = "Cake Prince Spawned"
                end

                Status.Data.Mirage = "Mirage Island: " .. (findLocation("Mirage Island", "MysticIsland") and "✅" or "❌")
                Status.Data.Moon = getMoonStatus()
                Status.Data.Prehistoric = "Prehistoric Island: " .. (findLocation("Prehistoric Island", "PrehistoricIsland") and "✅" or "❌")
                Status.Data.Awakened = "Auto Awakened Bosses is " .. (_G.KuroAutoAwakened and "on" or "off")

                safeSet(cards.Level, Status.Data.Level)
                safeSet(cards.Beli, Status.Data.Beli)
                safeSet(cards.Fragments, Status.Data.Fragments)
                safeSet(cards.Race, Status.Data.Race)
                safeSet(cards.Elite, Status.Data.Elite)
                safeSet(cards.Ken, Status.Data.Ken)
                safeSet(cards.CakePrince, cakeDisplay)
                safeSet(cards.Mirage, Status.Data.Mirage)
                safeSet(cards.Moon, Status.Data.Moon)
                safeSet(cards.Prehistoric, Status.Data.Prehistoric)
                safeSet(cards.Spy, Status.Data.Spy)
                safeSet(cards.Awakened, Status.Data.Awakened)
                safeSet(cards.RaceTier, Status.Data.RaceTier)
                safeSet(cards.PullLever, Status.Data.PullLever)
            end)
        end
    end)
end

return Status
