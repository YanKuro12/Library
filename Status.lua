
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local Status = {}

Status.Data = {
    Level = "Unavailable",
    Beli = "Unavailable",
    Fragments = "Unavailable",
    Race = "Unavailable",
    Elite = "Elite Progress: Unavailable",
    Ken = "Unavailable",
    CakePrince = "Unavailable",
    Mirage = "Mirage Island: ❌",
    Moon = "Unavailable",
    Prehistoric = "Prehistoric Island: ❌",
    Spy = "Unavailable",
    Awakened = "Auto Awakened Bosses: OFF",
    RaceTier = "Tier: Unavailable",
    PullLever = "Pull Lever: Unavailable",
    Sea = "Unavailable",
    PlayerCount = "Unavailable",
    ServerAge = "Unavailable",
    FPS = "Unavailable",
    Ping = "Unavailable",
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
    [2753915549] = "Sea 1",
    [4442272183] = "Sea 2",
    [7449423635] = "Sea 3",
    [85211729168715] = "Sea 3"
}

local running = false
local generation = 0
local cards = {}
local startTime = os.clock()

local LOCAL_INTERVAL = 1
local REMOTE_INTERVAL = 6
local UI_INTERVAL = 0.5

local function safeCall(callback, ...)
    local success, result = pcall(callback, ...)
    if success then
        return true, result
    end

    return false, result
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
        or (
            mapModelName ~= nil
            and Workspace:FindFirstChild(mapModelName) ~= nil
        )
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

    return safeCall(function(...)
        return commF:InvokeServer(...)
    end, ...)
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

        if level then
            Status.Data.Level = tostring(level.Value)
        end

        if beli then
            Status.Data.Beli = "$" .. formatNumber(beli.Value)
        end

        if fragments then
            Status.Data.Fragments = formatNumber(fragments.Value)
        end

        if race then
            Status.Data.Race = tostring(race.Value)
        end
    end

    Status.Data.Sea = getSea()

    Status.Data.Mirage =
        "Mirage Island: "
        .. (findLocation("Mirage Island", "MysticIsland") and "✅" or "❌")

    Status.Data.Prehistoric =
        "Prehistoric Island: "
        .. (findLocation("Prehistoric Island", "PrehistoricIsland") and "✅" or "❌")

    Status.Data.Moon = getMoonStatus()

    local enemies = Workspace:FindFirstChild("Enemies")

    local doughKing =
        (enemies and enemies:FindFirstChild("Dough King"))
        or ReplicatedStorage:FindFirstChild("Dough King")

    local cakePrince =
        (enemies and enemies:FindFirstChild("Cake Prince"))
        or ReplicatedStorage:FindFirstChild("Cake Prince")

    if doughKing then
        Status.Data.CakePrince = "Dough King Spawned"
    elseif cakePrince then
        Status.Data.CakePrince = "Cake Prince Spawned"
    end

    Status.Data.PlayerCount =
        tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)

    Status.Data.ServerAge = formatDuration(os.clock() - startTime)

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

    Status.Data.Awakened =
        "Auto Awakened Bosses: "
        .. (Status.Data.Automation.AutoAwakened and "ON" or "OFF")
end

local function updateCakePrince(commF)
    local success, result = invokeRemote(commF, "CakePrinceSpawner")

    if not success then
        setError("CakePrince", result)
        return
    end

    clearError("CakePrince")

    if type(result) == "number" then
        Status.Data.CakePrince =
            "Killed: " .. tostring(math.max(0, 500 - result)) .. " / 500"

    elseif type(result) == "string" then
        local left = string.match(result, "%d+")

        if left then
            Status.Data.CakePrince =
                "Killed: " .. tostring(math.max(0, 500 - tonumber(left))) .. " / 500"

        elseif string.find(string.lower(result), "open", 1, true) then
            Status.Data.CakePrince = "Portal Ready"
        end
    end
end

local function updateElite(commF)
    local success, result = invokeRemote(commF, "EliteHunter", "Progress")

    if not success then
        setError("Elite", result)
        return
    end

    clearError("Elite")

    if type(result) == "number" then
        Status.Data.Elite = "Elite Progress: " .. tostring(result)

    elseif type(result) == "string" then
        local count = string.match(result, "%d+")

        if count then
            Status.Data.Elite = "Elite Progress: " .. count
        end
    end
end

local function updateKen(commF)
    local kenExp =
        LP:GetAttribute("KenExp")
        or LP:GetAttribute("ObservationExp")

    local data = LP:FindFirstChild("Data")

    if not kenExp and data then
        local object =
            data:FindFirstChild("KenExp")
            or data:FindFirstChild("ObservationExp")
            or data:FindFirstChild("KenLevel")

        if object then
            kenExp = object.Value
        end
    end

    if not kenExp or tonumber(kenExp) == 0 then
        local success, result = invokeRemote(commF, "KenTalk", "Check")

        if success then
            if type(result) == "number" and result > 0 then
                kenExp = result
            elseif type(result) == "string" then
                kenExp = string.match(result, "%d+")
            end
        end
    end

    if kenExp and tonumber(kenExp) then
        Status.Data.Ken = tostring(kenExp) .. " / 5000"
    end
end

local function updateSpy(commF)
    local success, result = invokeRemote(commF, "InfoLeviathan", "1")

    if not success then
        setError("Spy", result)
        return
    end

    clearError("Spy")

    if type(result) == "number" then
        Status.Data.Spy =
            result <= 0
            and "Ready To Bribe Spy"
            or ("Cooldown: " .. tostring(math.floor(result)) .. "s")

    elseif type(result) == "string" then
        local lower = string.lower(result)

        if string.find(lower, "cool", 1, true)
            or string.find(lower, "wait", 1, true) then
            Status.Data.Spy = "Spy On Cooldown"
        else
            Status.Data.Spy = "Ready To Bribe Spy"
        end
    end
end

local function updateLever(commF)
    local success, result = invokeRemote(commF, "CheckTempleDoor")

    if not success then
        setError("PullLever", result)
        return
    end

    clearError("PullLever")

    local isOpen =
        result == true
        or result == 1
        or (
            type(result) == "string"
            and (
                string.find(string.lower(result), "open", 1, true)
                or string.find(string.lower(result), "true", 1, true)
            )
        )

    Status.Data.PullLever =
        "Pull Lever: " .. (isOpen and "✅" or "❌")
end

local function updateRaceTier(commF)
    local success, result = invokeRemote(commF, "UpgradeRace", "Check")

    if not success then
        setError("RaceTier", result)
        return
    end

    clearError("RaceTier")

    if type(result) == "table" then
        local tier = result.Tier or result[1]

        if tier then
            Status.Data.RaceTier = "Tier: " .. tostring(tier)
        end

    elseif type(result) == "number" then
        Status.Data.RaceTier = "Tier: " .. tostring(result)

    elseif type(result) == "string" then
        local tier = string.match(result, "%d+")

        if tier then
            Status.Data.RaceTier = "Tier: " .. tier
        end
    else
        local fallbackSuccess, fallback = invokeRemote(commF, "Wenlocktoad", "1")

        if fallbackSuccess then
            if type(fallback) == "number" then
                Status.Data.RaceTier = "Tier: " .. tostring(fallback)
            elseif type(fallback) == "string" then
                local tier = string.match(fallback, "%d+")

                if tier then
                    Status.Data.RaceTier = "Tier: " .. tier
                end
            end
        end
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
            safeSet(
                automationCards[name],
                name .. ": " .. (enabled and "ON" or "OFF")
            )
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

    if type(newCards) == "table" then
        cards = newCards
    else
        cards = {}
    end

    running = true
    generation += 1

    local currentGeneration = generation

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

    return true
end

function Status.IsRunning()
    return running
end

return Status
