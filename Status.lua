local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer

local Status = {}

Status.Data = {
    Level = "Unavailable",
    Beli = "Unavailable",
    Fragments = "Unavailable",
    Bounty = "Unavailable",
    Race = "Unavailable",
    RaceTier = "Tier: 0",
    PullLever = "Pull Lever: ❌",
    Elite = "Elite Progress: 0",
    Ken = "Unavailable",
    CakePrince = "Unavailable",
    Mirage = "Mirage Island: ❌",
    Kitsune = "Kitsune Island: ❌",
    Prehistoric = "Prehistoric Island: ❌",
    FrozenDimension = "Frozen Dimension: ❌",
    FruitSpawned = "Fruit Spawned: ❌",
    Moon = "Unavailable",
    Spy = "Unavailable",
    Awakened = "Auto Awakened Bosses: OFF",
    Sea = "Unavailable",
    PlayerCount = "Unavailable",
    ServerAge = "00:00:00",
    FPS = "60",
    Ping = "0 ms",
    LastUpdate = "Never",
    Automation = {},
    Errors = {}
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

local PLACE_SEAS = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3,
    [79091703265657] = 2,
    [85211729168715] = 3
}

local running = false
local generation = 0
local cards = {}
local startTime = os.clock()
local fpsConnection = nil
local currentFps = 60

local LOCAL_INTERVAL = 1
local REMOTE_INTERVAL = 5
local UI_INTERVAL = 0.5

local function safeCall(callback, ...)
    local ok, res = pcall(callback, ...)
    return ok, res
end

local function formatNumber(value)
    local num = tonumber(value)
    if not num then
        return "Unavailable"
    end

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

local function formatDuration(seconds)
    seconds = math.max(0, math.floor(seconds))
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local remaining = seconds % 60
    return string.format("%02d:%02d:%02d", hours, minutes, remaining)
end

local function getSea()
    return PLACE_SEAS[game.PlaceId] or "Unknown"
end

local function findLocation(locationName, mapModelName)
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if locations and locations:FindFirstChild(locationName) then
        return true
    end

    local map = Workspace:FindFirstChild("Map")
    if map and mapModelName and map:FindFirstChild(mapModelName) then
        return true
    end

    return Workspace:FindFirstChild(locationName) ~= nil
        or (mapModelName ~= nil and Workspace:FindFirstChild(mapModelName) ~= nil)
end

local function hasSpawnedFruit()
    for _, obj in ipairs(Workspace:GetChildren()) do
        if string.find(obj.Name, "Fruit", 1, true) and (obj:IsA("Tool") or obj:IsA("Model")) then
            return true
        end
    end
    return false
end

local function getMoonStatus()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then
        return "Unavailable"
    end

    local moonId = string.match(tostring(sky.MoonTextureId or ""), "%d+")
    local phaseText = MOON_PHASES[moonId] or "Phase Unknown"

    local clock = Lighting.ClockTime
    local secondsLeft = 0
    if clock >= 18 then
        secondsLeft = math.floor(((24 - clock) + 5) * 60)
    elseif clock < 5 then
        secondsLeft = math.floor((5 - clock) * 60)
    end

    return phaseText .. " " .. tostring(math.max(0, secondsLeft)) .. " Sec"
end

local function getPingMs()
    local ok, ping = pcall(function()
        local network = Stats:FindFirstChild("Network")
        local serverStats = network and network:FindFirstChild("ServerStatsItem")
        local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
        if dataPing then
            return math.floor(dataPing:GetValue())
        end
        return math.floor(LP:GetNetworkPing() * 1000)
    end)
    return ok and tostring(ping) .. " ms" or "0 ms"
end

local function getCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local commF = remotes and remotes:FindFirstChild("CommF_")
    if commF and commF:IsA("RemoteFunction") then
        return commF
    end
    return nil
end

local function invokeRemote(commF, ...)
    if not commF then
        return false, "Remote unavailable"
    end

    local packed = { pcall(commF.InvokeServer, commF, ...) }
    if not packed[1] then
        return false, packed[2]
    end

    return true, packed
end

local function setError(name, message)
    Status.Data.Errors[name] = tostring(message)
end

local function clearError(name)
    Status.Data.Errors[name] = nil
end

local function updateLocalData()
    local data = LP:FindFirstChild("Data")
    if data then
        local level = data:FindFirstChild("Level")
        local beli = data:FindFirstChild("Beli")
        local fragments = data:FindFirstChild("Fragments")
        local race = data:FindFirstChild("Race")

        if level then Status.Data.Level = tostring(level.Value) end
        if beli then Status.Data.Beli = "$" .. formatNumber(beli.Value) end
        if fragments then Status.Data.Fragments = formatNumber(fragments.Value) end
        if race then Status.Data.Race = tostring(race.Value) end
    end

    local leaderstats = LP:FindFirstChild("leaderstats")
    local bountyObj = leaderstats and (leaderstats:FindFirstChild("Bounty/Honor") or leaderstats:FindFirstChild("Bounty"))
    local honorObj = leaderstats and (leaderstats:FindFirstChild("Honor"))

    if not bountyObj and data then
        bountyObj = data:FindFirstChild("Bounty") or data:FindFirstChild("Bounty/Honor")
    end
    if not honorObj and data then
        honorObj = data:FindFirstChild("Honor") or data:FindFirstChild("Bounty/Honor")
    end

    if bountyObj then
        Status.Data.Bounty = formatNumber(bountyObj.Value)
        if honorObj and honorObj ~= bountyObj then
            Status.Data.Bounty = Status.Data.Bounty .. " / " .. formatNumber(honorObj.Value)
        end
    else
        Status.Data.Bounty = "N/A"
    end

    Status.Data.Sea = getSea()
    Status.Data.Mirage = "Mirage Island: " .. (findLocation("Mirage Island", "MysticIsland") and "✅" or "❌")
    Status.Data.Kitsune = "Kitsune Island: " .. (findLocation("Kitsune Island", "KitsuneIsland") and "✅" or "❌")
    Status.Data.Prehistoric = "Prehistoric Island: " .. (findLocation("Prehistoric Island", "PrehistoricIsland") and "✅" or "❌")
    Status.Data.FrozenDimension = "Frozen Dimension: " .. (findLocation("Frozen Dimension", "FrozenDimension") and "✅" or "❌")
    Status.Data.FruitSpawned = "Fruit Spawned: " .. (hasSpawnedFruit() and "✅" or "❌")
    Status.Data.Moon = getMoonStatus()

    local enemies = Workspace:FindFirstChild("Enemies")
    local doughKing = (enemies and enemies:FindFirstChild("Dough King")) or ReplicatedStorage:FindFirstChild("Dough King")
    local cakePrince = (enemies and enemies:FindFirstChild("Cake Prince")) or ReplicatedStorage:FindFirstChild("Cake Prince")

    if doughKing then
        Status.Data.CakePrince = "Dough King Spawned"
    elseif cakePrince then
        Status.Data.CakePrince = "Cake Prince Spawned"
    end

    Status.Data.PlayerCount = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
    Status.Data.ServerAge = formatDuration(os.clock() - startTime)
    Status.Data.FPS = tostring(math.floor(currentFps))
    Status.Data.Ping = getPingMs()

    Status.Data.Automation = {
        AutoFarm = _G.KuroAutoFarm == true,
        AutoMastery = _G.KuroAutoMastery == true,
        AutoBuso = _G.KuroAutoBuso == true,
        AutoKen = _G.KuroAutoKen == true,
        BringMob = _G.KuroBringMob == true,
        AutoRaid = _G.KuroAutoRaid == true,
        InstantKill = _G.KuroInstantKill == true,
        AutoDungeon = _G.KuroAutoDungeon == true,
        AutoAwakened = _G.KuroAutoAwakened == true
    }

    Status.Data.Awakened = "Auto Awakened Bosses: " .. (Status.Data.Automation.AutoAwakened and "ON" or "OFF")
end

local function updateCakePrince(commF)
    local ok, res = invokeRemote(commF, "CakePrinceSpawner")
    if not ok then
        setError("CakePrince", res)
        return
    end

    clearError("CakePrince")
    local val = res[2]
    if type(val) == "number" then
        Status.Data.CakePrince = "Killed: " .. tostring(math.max(0, 500 - val)) .. " / 500"
    elseif type(val) == "string" then
        local left = string.match(val, "%d+")
        if left then
            Status.Data.CakePrince = "Killed: " .. tostring(math.max(0, 500 - tonumber(left))) .. " / 500"
        elseif string.find(string.lower(val), "open", 1, true) then
            Status.Data.CakePrince = "Portal Ready"
        end
    end
end

local function updateElite(commF)
    local ok, res = invokeRemote(commF, "EliteHunter", "Progress")
    if not ok then
        setError("Elite", res)
        return
    end

    clearError("Elite")
    local val = res[2]
    if type(val) == "number" then
        Status.Data.Elite = "Elite Progress: " .. tostring(val)
    elseif type(val) == "string" then
        local count = string.match(val, "%d+")
        if count then
            Status.Data.Elite = "Elite Progress: " .. count
        end
    end
end

local function updateKen(commF)
    local kenExp = LP:GetAttribute("KenExp") or LP:GetAttribute("ObservationExp")
    local maxKen = 5000
    local data = LP:FindFirstChild("Data")

    if not kenExp and data then
        local obj = data:FindFirstChild("KenExp") or data:FindFirstChild("ObservationExp") or data:FindFirstChild("KenLevel")
        if obj then
            kenExp = obj.Value
        end
    end

    if not kenExp or tonumber(kenExp) == 0 then
        local ok, res = invokeRemote(commF, "KenTalk", "Check")
        if ok then
            if type(res[3]) == "number" and res[3] > 0 then
                kenExp = res[3]
                if type(res[4]) == "number" and res[4] > 0 then
                    maxKen = res[4]
                end
            elseif type(res[2]) == "number" and res[2] > 0 then
                kenExp = res[2]
            elseif type(res[2]) == "string" then
                kenExp = string.match(res[2], "%d+")
            end
        end
    end

    if kenExp and tonumber(kenExp) then
        Status.Data.Ken = tostring(math.floor(tonumber(kenExp))) .. " / " .. tostring(maxKen)
    end
end

local function updateSpy(commF)
    if findLocation("Frozen Dimension", "FrozenDimension") then
        clearError("Spy")
        Status.Data.Spy = "Frozen Dimension: ✅"
        return
    end

    local ok, res = invokeRemote(commF, "InfoLeviathan", "1")
    if not ok then
        setError("Spy", res)
        return
    end

    clearError("Spy")
    local val = res[2]
    if type(val) == "number" then
        if val < 0 then
            Status.Data.Spy = "Spy On Cooldown"
        elseif val == 0 then
            Status.Data.Spy = "Ready To Bribe Spy"
        else
            Status.Data.Spy = "Leviathan Clues Active"
        end
    elseif type(val) == "string" then
        local lower = string.lower(val)
        if string.find(lower, "cool", 1, true) or string.find(lower, "wait", 1, true) then
            Status.Data.Spy = "Spy On Cooldown"
        elseif string.find(lower, "out", 1, true) or string.find(lower, "leviathan", 1, true) then
            Status.Data.Spy = "Leviathan Clues Active"
        else
            Status.Data.Spy = "Ready To Bribe Spy"
        end
    end
end

local function updateLever(commF)
    local ok, res = invokeRemote(commF, "CheckTempleDoor")
    if not ok then
        setError("PullLever", res)
        return
    end

    clearError("PullLever")
    local val = res[2]
    local isOpen = val == true
        or val == 1
        or (type(val) == "string" and (string.find(string.lower(val), "open", 1, true) or string.find(string.lower(val), "true", 1, true)))

    Status.Data.PullLever = "Pull Lever: " .. (isOpen and "✅" or "❌")
end

local function updateRaceTier(commF)
    local ok, res = invokeRemote(commF, "UpgradeRace", "Check")
    if not ok then
        setError("RaceTier", res)
        return
    end

    clearError("RaceTier")
    local tier = nil

    if type(res[3]) == "number" and res[3] > 0 then
        tier = res[3]
    elseif type(res[2]) == "number" and res[2] > 0 then
        tier = res[2]
    elseif type(res[2]) == "table" then
        tier = res[2].Tier or res[2][1]
    elseif type(res[2]) == "string" then
        tier = string.match(res[2], "%d+")
    end

    if not tier then
        local fbOk, fbRes = invokeRemote(commF, "Wenlocktoad", "1")
        if fbOk then
            if type(fbRes[2]) == "number" and fbRes[2] > 0 then
                tier = fbRes[2]
            elseif type(fbRes[2]) == "string" then
                tier = string.match(fbRes[2], "%d+")
            end
        end
    end

    if tier then
        Status.Data.RaceTier = "Tier: " .. tostring(tier)
    else
        local backpack = LP:FindFirstChild("Backpack")
        local char = LP.Character
        local hasV4 = (backpack and backpack:FindFirstChild("Awakening")) or (char and char:FindFirstChild("Awakening"))
        Status.Data.RaceTier = hasV4 and "Tier: V4 Unlocked" or "Tier: 0"
    end
end

local function updateRemoteData()
    local commF = getCommF()
    if not commF then
        setError("Remote", "CommF_ unavailable")
        return
    end

    clearError("Remote")
    updateCakePrince(commF)
    updateElite(commF)
    updateKen(commF)
    updateSpy(commF)
    updateLever(commF)
    updateRaceTier(commF)
    Status.Data.LastUpdate = os.date("%H:%M:%S")
end

local function safeSet(card, value)
    if not card then
        return
    end
    if type(card) == "table" and type(card.set) == "function" then
        pcall(card.set, tostring(value))
    end
end

local function updateUI()
    for key, value in pairs(Status.Data) do
        if key ~= "Automation" and key ~= "Errors" then
            safeSet(cards[key], value)
        end
    end

    local automationCards = cards.Automation
    if type(automationCards) == "table" then
        for name, enabled in pairs(Status.Data.Automation) do
            safeSet(automationCards[name], name .. ": " .. (enabled and "ON" or "OFF"))
        end
    end
end

function Status.GetData()
    return Status.Data
end

function Status.GetAutomation()
    return Status.Data.Automation
end

function Status.GetErrors()
    return Status.Data.Errors
end

function Status.Start(newCards)
    if running then
        if type(newCards) == "table" then
            cards = newCards
        end
        return false
    end

    cards = type(newCards) == "table" and newCards or {}
    running = true
    generation += 1

    local currentGeneration = generation

    if fpsConnection then
        fpsConnection:Disconnect()
    end
    fpsConnection = RunService.RenderStepped:Connect(function(dt)
        if dt > 0 then
            currentFps = currentFps * 0.9 + (1 / dt) * 0.1
        end
    end)

    task.spawn(function()
        while running and generation == currentGeneration do
            safeCall(updateLocalData)
            task.wait(LOCAL_INTERVAL)
        end
    end)

    task.spawn(function()
        while running and generation == currentGeneration do
            safeCall(updateRemoteData)
            task.wait(REMOTE_INTERVAL)
        end
    end)

    task.spawn(function()
        while running and generation == currentGeneration do
            safeCall(updateUI)
            task.wait(UI_INTERVAL)
        end
    end)

    return true
end

function Status.Stop()
    if not running then
        return false
    end

    running = false
    generation += 1

    if fpsConnection then
        fpsConnection:Disconnect()
        fpsConnection = nil
    end

    return true
end

function Status.IsRunning()
    return running
end

return Status