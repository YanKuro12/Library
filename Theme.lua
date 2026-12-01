
local Theme = {}

Theme.List = {
    Nocturne = {
        name = "Nocturne",
        accent = Color3.fromRGB(130, 140, 248),
        surface = Color3.fromRGB(22, 25, 34),
        surfaceAlt = Color3.fromRGB(30, 35, 48),
        bg = Color3.fromRGB(15, 17, 24),
        border = Color3.fromRGB(46, 53, 72),
        text = Color3.fromRGB(232, 236, 244),
        textMuted = Color3.fromRGB(148, 158, 178)
    },

    Aurelia = {
        name = "Aurelia",
        accent = Color3.fromRGB(212, 175, 106),
        surface = Color3.fromRGB(26, 25, 29),
        surfaceAlt = Color3.fromRGB(36, 34, 40),
        bg = Color3.fromRGB(18, 17, 20),
        border = Color3.fromRGB(62, 57, 48),
        text = Color3.fromRGB(242, 239, 233),
        textMuted = Color3.fromRGB(168, 162, 152)
    },

    Glacier = {
        name = "Glacier",
        accent = Color3.fromRGB(115, 175, 230),
        surface = Color3.fromRGB(21, 26, 33),
        surfaceAlt = Color3.fromRGB(29, 36, 46),
        bg = Color3.fromRGB(14, 18, 23),
        border = Color3.fromRGB(45, 56, 70),
        text = Color3.fromRGB(232, 240, 248),
        textMuted = Color3.fromRGB(145, 162, 180)
    },

    Amethyst = {
        name = "Amethyst",
        accent = Color3.fromRGB(168, 125, 235),
        surface = Color3.fromRGB(25, 22, 34),
        surfaceAlt = Color3.fromRGB(35, 30, 48),
        bg = Color3.fromRGB(17, 15, 24),
        border = Color3.fromRGB(58, 48, 78),
        text = Color3.fromRGB(238, 234, 246),
        textMuted = Color3.fromRGB(160, 150, 180)
    },

    Crimson = {
        name = "Crimson",
        accent = Color3.fromRGB(220, 95, 110),
        surface = Color3.fromRGB(28, 22, 25),
        surfaceAlt = Color3.fromRGB(38, 30, 34),
        bg = Color3.fromRGB(19, 15, 17),
        border = Color3.fromRGB(68, 46, 52),
        text = Color3.fromRGB(244, 235, 237),
        textMuted = Color3.fromRGB(175, 152, 158)
    },

    Emerald = {
        name = "Emerald",
        accent = Color3.fromRGB(82, 190, 145),
        surface = Color3.fromRGB(20, 28, 25),
        surfaceAlt = Color3.fromRGB(28, 39, 35),
        bg = Color3.fromRGB(14, 19, 17),
        border = Color3.fromRGB(42, 66, 56),
        text = Color3.fromRGB(234, 244, 240),
        textMuted = Color3.fromRGB(146, 172, 162)
    },

    Abyssal = {
        name = "Abyssal",
        accent = Color3.fromRGB(80, 195, 205),
        surface = Color3.fromRGB(19, 27, 31),
        surfaceAlt = Color3.fromRGB(27, 38, 44),
        bg = Color3.fromRGB(13, 19, 22),
        border = Color3.fromRGB(40, 62, 70),
        text = Color3.fromRGB(232, 243, 245),
        textMuted = Color3.fromRGB(144, 168, 174)
    },

    Alabaster = {
        name = "Alabaster",
        accent = Color3.fromRGB(78, 98, 210),
        surface = Color3.fromRGB(240, 242, 246),
        surfaceAlt = Color3.fromRGB(228, 232, 238),
        bg = Color3.fromRGB(248, 249, 252),
        border = Color3.fromRGB(205, 210, 220),
        text = Color3.fromRGB(28, 32, 42),
        textMuted = Color3.fromRGB(100, 108, 124)
    },

    Champagne = {
        name = "Champagne",
        accent = Color3.fromRGB(198, 169, 117),
        surface = Color3.fromRGB(31, 32, 37),
        surfaceAlt = Color3.fromRGB(42, 43, 49),
        bg = Color3.fromRGB(23, 25, 30),
        border = Color3.fromRGB(72, 68, 59),
        text = Color3.fromRGB(237, 233, 224),
        textMuted = Color3.fromRGB(169, 163, 150)
    },

    Sage = {
        name = "Sage",
        accent = Color3.fromRGB(165, 181, 147),
        surface = Color3.fromRGB(29, 34, 30),
        surfaceAlt = Color3.fromRGB(39, 46, 40),
        bg = Color3.fromRGB(21, 25, 22),
        border = Color3.fromRGB(65, 76, 65),
        text = Color3.fromRGB(231, 236, 225),
        textMuted = Color3.fromRGB(160, 172, 153)
    },

    ["Lavender Mist"] = {
        name = "Lavender Mist",
        accent = Color3.fromRGB(173, 159, 207),
        surface = Color3.fromRGB(31, 30, 40),
        surfaceAlt = Color3.fromRGB(42, 40, 53),
        bg = Color3.fromRGB(23, 22, 31),
        border = Color3.fromRGB(69, 64, 85),
        text = Color3.fromRGB(237, 233, 244),
        textMuted = Color3.fromRGB(171, 163, 190)
    }
}

Theme.Current = Theme.List.Nocturne

Theme.Elements = {
    accent = {},
    surface = {},
    surfaceAlt = {},
    border = {},
    text = {},
    textMuted = {},
    bg = {}
}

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