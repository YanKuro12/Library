local Handler = {}

local Theme
local Components
local SaveSystem

function Handler.Init(themeMod, compMod, saveMod)
    Theme = themeMod
    Components = compMod
    SaveSystem = saveMod
end

function Handler.Section(parent, title)
    local sec = Components.CreateSection(parent, Theme, title)
    local api = { Raw = sec }

    function api:Toggle(label, desc, tbl, key, extraFn)
        local ui = Components.CreateToggle(sec, Theme, label, desc, tbl[key], function(s)
            tbl[key] = s
            if extraFn then
                extraFn(s)
            end
        end)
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