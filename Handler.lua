local Handler = {}

Handler.ActiveList = {}

local Theme
local Components
local SaveSystem
local listeners = {}

local function notifyListeners()
    _G.KuroActiveScripts = _G.KuroActiveScripts or {}
    for name, _ in pairs(_G.KuroActiveScripts) do
        _G.KuroActiveScripts[name] = nil
    end
    for _, item in ipairs(Handler.ActiveList) do
        _G.KuroActiveScripts[item.name] = item.disable
    end
    for _, fn in ipairs(listeners) do
        task.spawn(fn, Handler.ActiveList)
    end
end

local function setFeatureActive(label, isActive, disableFn)
    local foundIndex = nil
    for i, item in ipairs(Handler.ActiveList) do
        if item.name == label then
            foundIndex = i
            break
        end
    end

    if isActive and not foundIndex then
        table.insert(Handler.ActiveList, { name = label, disable = disableFn })
        notifyListeners()
    elseif not isActive and foundIndex then
        table.remove(Handler.ActiveList, foundIndex)
        notifyListeners()
    end
end

function Handler.OnActiveChanged(fn)
    if type(fn) == "function" then
        table.insert(listeners, fn)
    end
end

function Handler.Init(themeMod, compMod, saveMod)
    Theme = themeMod
    Components = compMod
    SaveSystem = saveMod
end

function Handler.Section(parent, title)
    local sec = Components.CreateSection(parent, Theme, title)
    local api = { Raw = sec }

    function api:Toggle(label, desc, tbl, key, extraFn, noTrack)
        local ui

        local function disable()
            tbl[key] = false
            if ui and ui.set then
                pcall(ui.set, false)
            end
        end

        ui = Components.CreateToggle(sec, Theme, label, desc, tbl[key], function(s)
            tbl[key] = s
            if not noTrack then
                setFeatureActive(label, s, disable)
            end
            if extraFn then
                extraFn(s)
            end
        end)

        if not noTrack and tbl[key] == true then
            setFeatureActive(label, true, disable)
        end

        if SaveSystem then
            SaveSystem.Bind(tbl, key, ui)
        end
        return ui
    end

    function api:Slider(label, desc, tbl, key, min, max, step, extraFn)
        local ui = Components.CreateSlider(sec, Theme, label, desc, min, max, step, tbl[key], function(v)
            tbl[key] = v
            if extraFn then
                extraFn(v)
            end
        end)
        if SaveSystem then
            SaveSystem.Bind(tbl, key, ui)
        end
        return ui
    end

    function api:Dropdown(label, desc, list, tbl, key, extraFn, noSave)
        local ui = Components.CreateDropdown(sec, Theme, label, desc, list, tbl[key], function(v)
            tbl[key] = v
            if extraFn then
                extraFn(v)
            end
        end)
        if SaveSystem and not noSave then
            SaveSystem.Bind(tbl, key, ui)
        end
        return ui
    end

    function api:Button(label, desc, btnText, callback)
        return Components.CreateButton(sec, Theme, label, desc, btnText, callback)
    end

    function api:Textbox(label, desc, placeholder, initial, callback)
        return Components.CreateTextbox(sec, Theme, label, desc, placeholder, initial, callback)
    end

    return api
end

return Handler