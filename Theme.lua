local Theme = {}

Theme.List = {
    KuroDark = {
    name = "KuroDark",
    accent = Color3.fromRGB(139, 124, 246),
    surface = Color3.fromRGB(21, 26, 35),
    surfaceAlt = Color3.fromRGB(28, 36, 48),
    bg = Color3.fromRGB(13, 17, 23),
    border = Color3.fromRGB(42, 52, 66),
    text = Color3.fromRGB(230, 234, 240),
    textMuted = Color3.fromRGB(145, 157, 174)
},
    Gold = { name="Gold", accent=Color3.fromRGB(218,180,90), surface=Color3.fromRGB(24,24,28), surfaceAlt=Color3.fromRGB(34,34,40), bg=Color3.fromRGB(14,14,17), border=Color3.fromRGB(65,60,45), text=Color3.fromRGB(255,255,255), textMuted=Color3.fromRGB(170,168,160) },
    Obsidian = { name="Obsidian", accent=Color3.fromRGB(130,200,255), surface=Color3.fromRGB(20,22,28), surfaceAlt=Color3.fromRGB(28,30,38), bg=Color3.fromRGB(10,12,16), border=Color3.fromRGB(45,50,60), text=Color3.fromRGB(235,240,250), textMuted=Color3.fromRGB(150,160,180) },
    Neon = { name="Neon", accent=Color3.fromRGB(255,80,200), surface=Color3.fromRGB(18,15,25), surfaceAlt=Color3.fromRGB(28,22,38), bg=Color3.fromRGB(8,5,12), border=Color3.fromRGB(200,50,180), text=Color3.fromRGB(255,255,255), textMuted=Color3.fromRGB(200,190,230) },
    Light = { name="Light", accent=Color3.fromRGB(65,105,225), surface=Color3.fromRGB(245,245,250), surfaceAlt=Color3.fromRGB(230,230,240), bg=Color3.fromRGB(255,255,255), border=Color3.fromRGB(200,200,210), text=Color3.fromRGB(20,20,20), textMuted=Color3.fromRGB(80,80,90) },
    Aqua = { name="Aqua", accent=Color3.fromRGB(0,255,255), surface=Color3.fromRGB(10,30,40), surfaceAlt=Color3.fromRGB(15,45,60), bg=Color3.fromRGB(5,15,20), border=Color3.fromRGB(0,100,120), text=Color3.fromRGB(240,255,255), textMuted=Color3.fromRGB(140,200,220) },
    Violet = { name="Violet", accent=Color3.fromRGB(150,50,255), surface=Color3.fromRGB(25,15,35), surfaceAlt=Color3.fromRGB(35,20,50), bg=Color3.fromRGB(12,5,20), border=Color3.fromRGB(80,30,120), text=Color3.fromRGB(245,235,255), textMuted=Color3.fromRGB(180,150,210) }
}

Theme.Current = Theme.List.KuroDark
Theme.Elements = { accent = {}, surface = {}, surfaceAlt = {}, border = {}, text = {}, textMuted = {}, bg = {} }


function Theme.Register(instance, prop, themeKey, updateCallback)
    if not instance or not Theme.Elements[themeKey] then
        return
    end

    table.insert(Theme.Elements[themeKey], {
        instance = instance,
        prop = prop,
        update = updateCallback
    })
end

function Theme.Apply(themeName)
    local newTheme = Theme.List[themeName]
    if not newTheme then
        return false
    end

    Theme.Current = newTheme

    for key, list in pairs(Theme.Elements) do
        for i = #list, 1, -1 do
            local entry = list[i]
            local instance = entry.instance

            if not instance or not instance.Parent then
                table.remove(list, i)
            else
                local success, err = pcall(function()
                    if entry.update then
                        entry.update(newTheme[key], newTheme)
                    else
                        instance[entry.prop] = newTheme[key]
                    end
                end)

                if not success then
                    warn("[KuroTheme] Failed to update element:", err)
                end
            end
        end
    end

    return true
end

return Theme