local HttpService = game:GetService("HttpService")

local SaveSystem = {
    Folder = "KuroHub",
    File = "KuroHub/config.json",
    AutoSave = true,
    Bindings = {},
    Defaults = {}
}

local GlobalKeys = {
    "KuroWebhook", "KuroWebhookConfig", "KuroFarm", "KuroBoss",
    "KuroPriority", "KuroMisc", "KuroQuests", "KuroItems",
    "KuroRaid", "KuroDungeon", "KuroSea", "KuroPH",
    "KuroEvents", "KuroRace", "KuroFruit", "KuroPvp",
    "KuroSelectWeapon", "KuroAutoEquip", "KuroBasicAttack",
    "KuroUseSkills", "KuroDistX", "KuroDistY", "KuroDistZ",
    "KuroAutoBuso", "KuroAutoKen", "KuroAutoRaceV3",
    "KuroAutoRaceV4", "KuroBringMob", "KuroTweenSpeed",
    "KuroHold", "KuroSelectedIslandEvent", "KuroAutoIslandEvent",
    "KuroAntiAFK"
}

local function canUseFiles()
    return writefile and readfile and isfile and isfolder and makefolder
end

local function deepCopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[k] = deepCopy(v)
    end
    return copy
end

local function mergeTable(target, source)
    for k, v in pairs(source) do
        if type(v) == "table" and type(target[k]) == "table" then
            mergeTable(target[k], v)
        elseif target[k] ~= nil then
            target[k] = v
        end
    end
end

function SaveSystem.CaptureDefaults()
    for _, key in ipairs(GlobalKeys) do
        if _G[key] ~= nil then
            SaveSystem.Defaults[key] = deepCopy(_G[key])
        end
    end
end

function SaveSystem.Bind(tbl, key, uiObj)
    if tbl and key and uiObj then
        table.insert(SaveSystem.Bindings, { tbl = tbl, key = key, ui = uiObj })
    end
    return uiObj
end

function SaveSystem.SyncUI()
    for _, item in ipairs(SaveSystem.Bindings) do
        local val = item.tbl[item.key]
        if item.ui and item.ui.set and val ~= nil then
            pcall(item.ui.set, val)
        end
    end
end

function SaveSystem.Save(Theme)
    if not canUseFiles() then return false end
    local ok = pcall(function()
        if not isfolder(SaveSystem.Folder) then
            makefolder(SaveSystem.Folder)
        end
        local payload = {
            AutoSave = SaveSystem.AutoSave,
            Theme = Theme and Theme.Current and Theme.Current.name or nil,
            Globals = {}
        }
        for _, key in ipairs(GlobalKeys) do
            if _G[key] ~= nil then
                payload.Globals[key] = _G[key]
            end
        end
        writefile(SaveSystem.File, HttpService:JSONEncode(payload))
    end)
    return ok
end

function SaveSystem.Load(Theme)
    if not canUseFiles() or not isfile(SaveSystem.File) then return false end
    local ok = pcall(function()
        local decoded = HttpService:JSONDecode(readfile(SaveSystem.File))
        if type(decoded) ~= "table" then return end

        if decoded.AutoSave ~= nil then
            SaveSystem.AutoSave = decoded.AutoSave
        end
        if decoded.Theme and Theme and Theme.Apply then
            Theme.Apply(decoded.Theme)
        end
        if type(decoded.Globals) == "table" then
            for _, key in ipairs(GlobalKeys) do
                local savedVal = decoded.Globals[key]
                if savedVal ~= nil then
                    if type(savedVal) == "table" and type(_G[key]) == "table" then
                        mergeTable(_G[key], savedVal)
                    else
                        _G[key] = savedVal
                    end
                end
            end
        end
        SaveSystem.SyncUI()
    end)
    return ok
end

function SaveSystem.Reset(Theme)
    if canUseFiles() and isfile(SaveSystem.File) and delfile then
        pcall(function() delfile(SaveSystem.File) end)
    end
    for key, defVal in pairs(SaveSystem.Defaults) do
        if type(defVal) == "table" and type(_G[key]) == "table" then
            mergeTable(_G[key], deepCopy(defVal))
        else
            _G[key] = deepCopy(defVal)
        end
    end
    SaveSystem.SyncUI()
end

function SaveSystem.StartAutoSave(Theme)
    task.spawn(function()
        while task.wait(5) do
            if SaveSystem.AutoSave then
                SaveSystem.Save(Theme)
            end
        end
    end)
end

return SaveSystem