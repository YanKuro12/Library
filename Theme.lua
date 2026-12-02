
local Theme = {}

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

Theme.List = {
    Nocturne = {
        name = "Nocturne",
        accent = color(142, 117, 255),
        surface = color(24, 25, 37),
        surfaceAlt = color(34, 35, 51),
        bg = color(13, 14, 23),
        border = color(57, 57, 82),
        text = color(245, 244, 255),
        textMuted = color(151, 151, 177)
    }
}

Theme.EventList = {
    Valentine = {
        name = "Valentine Edition",
        theme = {
            name = "Valentine",
            accent = color(255, 105, 145),
            surface = color(43, 25, 37),
            surfaceAlt = color(63, 34, 51),
            bg = color(22, 12, 20),
            border = color(117, 57, 83),
            text = color(255, 239, 246),
            textMuted = color(194, 151, 171)
        },
        dates = {
            {month = 2, day = 1},
            {month = 2, day = 14}
        }
    },

    Summer = {
        name = "Summer Edition",
        theme = {
            name = "Summer",
            accent = color(0, 220, 205),
            surface = color(20, 39, 46),
            surfaceAlt = color(29, 57, 65),
            bg = color(9, 21, 29),
            border = color(49, 112, 119),
            text = color(235, 255, 252),
            textMuted = color(143, 190, 190)
        },
        dates = {
            {month = 6, day = 1},
            {month = 6, day = 7}
        }
    },

    Halloween = {
        name = "Halloween Edition",
        theme = {
            name = "Halloween",
            accent = color(255, 132, 45),
            surface = color(36, 25, 39),
            surfaceAlt = color(54, 34, 57),
            bg = color(15, 11, 20),
            border = color(111, 65, 116),
            text = color(255, 241, 228),
            textMuted = color(184, 155, 175)
        },
        dates = {
            {month = 10, day = 25},
            {month = 10, day = 31}
        }
    },

    Christmas = {
        name = "Christmas Edition",
        theme = {
            name = "Christmas",
            accent = color(220, 190, 112),
            surface = color(24, 39, 34),
            surfaceAlt = color(35, 56, 46),
            bg = color(12, 20, 19),
            border = color(76, 105, 82),
            text = color(248, 248, 235),
            textMuted = color(164, 185, 165)
        },
        dates = {
            {month = 12, day = 15},
            {month = 12, day = 31}
        }
    },

    NewYear = {
        name = "New Year Edition",
        theme = {
            name = "New Year",
            accent = color(239, 204, 127),
            surface = color(31, 31, 39),
            surfaceAlt = color(47, 46, 58),
            bg = color(13, 13, 19),
            border = color(105, 91, 68),
            text = color(255, 249, 235),
            textMuted = color(176, 169, 151)
        },
        dates = {
            {month = 1, day = 1},
            {month = 1, day = 1}
        }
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

local function isDateInRange(date, startDate, endDate)
    local current = date.month * 100 + date.day
    local first = startDate.month * 100 + startDate.day
    local last = endDate.month * 100 + endDate.day

    return current >= first and current <= last
end

function Theme.GetActiveEvent()
    local date = os.date("*t")

    for eventName, eventData in pairs(Theme.EventList) do
        if isDateInRange(date, eventData.dates[1], eventData.dates[2]) then
            return eventName, eventData
        end
    end

    return nil, nil
end

function Theme.GetEventThemes()
    return Theme.EventList
end

function Theme.Register(instance, prop, themeKey, updateCallback)
    if not instance or not Theme.Elements[themeKey] then
        return false
    end

    table.insert(Theme.Elements[themeKey], {
        instance = instance,
        prop = prop,
        update = updateCallback
    })

    return true
end

function Theme.ApplyThemeData(themeData)
    if type(themeData) ~= "table" then
        return false
    end

    Theme.Current = themeData

    for key, elements in pairs(Theme.Elements) do
        local value = themeData[key]

        if value then
            for i = #elements, 1, -1 do
                local entry = elements[i]
                local instance = entry.instance

                if not instance or not instance.Parent then
                    table.remove(elements, i)
                else
                    pcall(function()
                        if entry.update then
                            entry.update(value, themeData)
                        else
                            instance[entry.prop] = value
                        end
                    end)
                end
            end
        end
    end

    return true
end

function Theme.Apply(themeName)
    local themeData = Theme.List[themeName]

    if not themeData then
        return false
    end

    return Theme.ApplyThemeData(themeData)
end

function Theme.ApplyActiveEvent()
    local eventName, eventData = Theme.GetActiveEvent()

    if not eventData then
        return false
    end

    return Theme.ApplyThemeData(eventData.theme)
end

return Theme
