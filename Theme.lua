local TweenService = game:GetService("TweenService")

local Theme = {}

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function createTheme(name, accent, surface, surfaceAlt, bg, border, text, textMuted)
    return {
        name = name,
        accent = accent,
        surface = surface,
        surfaceAlt = surfaceAlt,
        bg = bg,
        border = border,
        text = text,
        textMuted = textMuted
    }
end

Theme.List = {
    Nocturne = createTheme(
        "Nocturne",
        color(142, 117, 255),
        color(24, 25, 37),
        color(34, 35, 51),
        color(13, 14, 23),
        color(57, 57, 82),
        color(245, 244, 255),
        color(151, 151, 177)
    ),

    Aurelia = createTheme(
        "Aurelia",
        color(232, 183, 111),
        color(35, 29, 28),
        color(49, 39, 36),
        color(19, 16, 17),
        color(88, 68, 54),
        color(250, 241, 226),
        color(181, 158, 136)
    ),

    Glacier = createTheme(
        "Glacier",
        color(91, 194, 255),
        color(22, 34, 47),
        color(30, 48, 65),
        color(11, 19, 29),
        color(54, 91, 116),
        color(237, 248, 255),
        color(146, 179, 199)
    ),

    Amethyst = createTheme(
        "Amethyst",
        color(196, 132, 255),
        color(34, 25, 45),
        color(48, 35, 63),
        color(19, 13, 28),
        color(91, 65, 116),
        color(250, 242, 255),
        color(179, 153, 199)
    ),

    Crimson = createTheme(
        "Crimson",
        color(255, 91, 112),
        color(39, 23, 30),
        color(57, 32, 41),
        color(21, 12, 18),
        color(105, 51, 65),
        color(255, 240, 243),
        color(190, 145, 157)
    ),

    Emerald = createTheme(
        "Emerald",
        color(67, 214, 153),
        color(21, 35, 32),
        color(29, 49, 43),
        color(12, 21, 19),
        color(53, 96, 78),
        color(235, 255, 246),
        color(143, 183, 163)
    ),

    Abyssal = createTheme(
        "Abyssal",
        color(0, 210, 220),
        color(16, 31, 39),
        color(23, 43, 54),
        color(7, 16, 23),
        color(39, 91, 103),
        color(229, 251, 255),
        color(128, 174, 185)
    ),

    Alabaster = createTheme(
        "Alabaster",
        color(104, 112, 139),
        color(246, 245, 241),
        color(232, 231, 226),
        color(255, 254, 250),
        color(210, 208, 200),
        color(35, 38, 48),
        color(112, 113, 119)
    ),

    Champagne = createTheme(
        "Champagne",
        color(218, 181, 119),
        color(35, 32, 29),
        color(51, 45, 39),
        color(19, 18, 17),
        color(99, 78, 54),
        color(255, 247, 233),
        color(185, 164, 137)
    ),

    Sage = createTheme(
        "Sage",
        color(165, 190, 143),
        color(29, 36, 31),
        color(42, 53, 44),
        color(17, 23, 19),
        color(76, 99, 77),
        color(241, 248, 235),
        color(165, 183, 155)
    ),

    ["Lavender Mist"] = createTheme(
        "Lavender Mist",
        color(190, 164, 255),
        color(35, 31, 47),
        color(51, 44, 67),
        color(19, 16, 29),
        color(91, 76, 119),
        color(249, 244, 255),
        color(179, 165, 204)
    )
}

Theme.EventList = {
    Valentine = {
        name = "Valentine Edition",
        theme = createTheme(
            "Valentine",
            color(255, 105, 145),
            color(43, 25, 37),
            color(63, 34, 51),
            color(22, 12, 20),
            color(117, 57, 83),
            color(255, 239, 246),
            color(194, 151, 171)
        ),
        effect = "Hearts",
        dates = {
            {month = 2, day = 1},
            {month = 2, day = 14}
        }
    },

    Summer = {
        name = "Summer Edition",
        theme = createTheme(
            "Summer",
            color(0, 220, 205),
            color(20, 39, 46),
            color(29, 57, 65),
            color(9, 21, 29),
            color(49, 112, 119),
            color(235, 255, 252),
            color(143, 190, 190)
        ),
        effect = "Bubbles",
        dates = {
            {month = 6, day = 1},
            {month = 6, day = 7}
        }
    },

    Halloween = {
        name = "Halloween Edition",
        theme = createTheme(
            "Halloween",
            color(255, 132, 45),
            color(36, 25, 39),
            color(54, 34, 57),
            color(15, 11, 20),
            color(111, 65, 116),
            color(255, 241, 228),
            color(184, 155, 175)
        ),
        effect = "Embers",
        dates = {
            {month = 10, day = 25},
            {month = 10, day = 31}
        }
    },

    Christmas = {
        name = "Christmas Edition",
        theme = createTheme(
            "Christmas",
            color(220, 190, 112),
            color(24, 39, 34),
            color(35, 56, 46),
            color(12, 20, 19),
            color(76, 105, 82),
            color(248, 248, 235),
            color(164, 185, 165)
        ),
        effect = "Snow",
        dates = {
            {month = 12, day = 15},
            {month = 12, day = 31}
        }
    },

    NewYear = {
        name = "New Year Edition",
        theme = createTheme(
            "New Year",
            color(239, 204, 127),
            color(31, 31, 39),
            color(47, 46, 58),
            color(13, 13, 19),
            color(105, 91, 68),
            color(255, 249, 235),
            color(176, 169, 151)
        ),
        effect = "Sparkles",
        dates = {
            {month = 1, day = 1},
            {month = 1, day = 7}
        }
    },

    Anniversary = {
        name = "KuroHub Anniversary",
        theme = createTheme(
            "Anniversary",
            color(236, 198, 116),
            color(29, 29, 34),
            color(45, 44, 51),
            color(10, 10, 13),
            color(112, 91, 56),
            color(255, 250, 239),
            color(177, 166, 143)
        ),
        effect = "Golden",
        dates = {
            {month = 8, day = 1},
            {month = 8, day = 7}
        }
    }
}

Theme.Current = Theme.List.Nocturne
Theme.CurrentName = "Nocturne"
Theme.CurrentEvent = nil

Theme.Elements = {
    accent = {},
    surface = {},
    surfaceAlt = {},
    border = {},
    text = {},
    textMuted = {},
    bg = {}
}

local activeTweens = setmetatable({}, {__mode = "k"})
local activeAnimations = setmetatable({}, {__mode = "k"})
local activeEffects = setmetatable({}, {__mode = "k"})

local TRANSITION_TIME = 0.35

local function stopTween(instance, property)
    local properties = activeTweens[instance]

    if properties and properties[property] then
        properties[property]:Cancel()
        properties[property] = nil
    end
end

local function tweenProperty(instance, property, value, duration)
    if not instance or not instance.Parent then
        return false
    end

    local success = pcall(function()
        stopTween(instance, property)

        local tween = TweenService:Create(
            instance,
            TweenInfo.new(
                duration or TRANSITION_TIME,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out
            ),
            {
                [property] = value
            }
        )

        activeTweens[instance] = activeTweens[instance] or {}
        activeTweens[instance][property] = tween

        tween:Play()
    end)

    return success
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

function Theme.Unregister(instance)
    if not instance then
        return false
    end

    for _, elements in pairs(Theme.Elements) do
        for i = #elements, 1, -1 do
            if elements[i].instance == instance then
                table.remove(elements, i)
            end
        end
    end

    local tweens = activeTweens[instance]

    if tweens then
        for _, tween in pairs(tweens) do
            tween:Cancel()
        end

        activeTweens[instance] = nil
    end

    Theme.StopAnimation(instance)
    Theme.StopEventEffect(instance)

    return true
end

function Theme.ApplyThemeData(themeData, themeName, eventName)
    if type(themeData) ~= "table" then
        return false
    end

    Theme.Current = themeData
    Theme.CurrentName = themeName or themeData.name or "Custom"
    Theme.CurrentEvent = eventName

    for key, elements in pairs(Theme.Elements) do
        local value = themeData[key]

        if value then
            for i = #elements, 1, -1 do
                local entry = elements[i]
                local instance = entry.instance

                if not instance or not instance.Parent then
                    table.remove(elements, i)
                else
                    if entry.update then
                        pcall(entry.update, value, themeData)
                    else
                        tweenProperty(instance, entry.prop, value)
                    end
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

    return Theme.ApplyThemeData(themeData, themeName, nil)
end

function Theme.ApplyEvent(eventName)
    local eventData = Theme.EventList[eventName]

    if not eventData then
        return false
    end

    return Theme.ApplyThemeData(
        eventData.theme,
        eventData.theme.name,
        eventName
    )
end

function Theme.GetActiveEvent()
    local date = os.date("*t")
    local current = date.month * 100 + date.day

    for eventName, eventData in pairs(Theme.EventList) do
        local startDate = eventData.dates[1]
        local endDate = eventData.dates[2]

        local first = startDate.month * 100 + startDate.day
        local last = endDate.month * 100 + endDate.day

        if current >= first and current <= last then
            return eventName, eventData
        end
    end

    return nil, nil
end

function Theme.GetEventThemes()
    return Theme.EventList
end

function Theme.GetRegularThemes()
    return Theme.List
end

function Theme.ApplyActiveEvent()
    local eventName = Theme.GetActiveEvent()

    if not eventName then
        return false
    end

    return Theme.ApplyEvent(eventName)
end

function Theme.Pulse(instance, property, firstColor, secondColor, duration)
    if not instance or not instance.Parent then
        return nil
    end

    Theme.StopAnimation(instance)

    local state = {
        running = true
    }

    activeAnimations[instance] = state

    task.spawn(function()
        local currentColor = firstColor

        while state.running and instance.Parent do
            local targetColor =
                currentColor == firstColor and secondColor or firstColor

            local success, tween = pcall(function()
                return TweenService:Create(
                    instance,
                    TweenInfo.new(
                        duration or 1.5,
                        Enum.EasingStyle.Sine,
                        Enum.EasingDirection.InOut
                    ),
                    {
                        [property] = targetColor
                    }
                )
            end)

            if not success then
                break
            end

            state.tween = tween
            tween:Play()
            tween.Completed:Wait()

            currentColor = targetColor
        end

        if activeAnimations[instance] == state then
            activeAnimations[instance] = nil
        end
    end)

    return state
end

function Theme.StopAnimation(instance)
    local state = activeAnimations[instance]

    if not state then
        return false
    end

    state.running = false

    if state.tween then
        state.tween:Cancel()
    end

    activeAnimations[instance] = nil

    return true
end

local EFFECTS = {
    Hearts = {"♥", "♡"},
    Bubbles = {"○", "◦", "°"},
    Embers = {"✦", "◆", "•"},
    Snow = {"❄", "❅", "✧"},
    Sparkles = {"✦", "✧", "✺"},
    Golden = {"✦", "✧", "◆"}
}

local EFFECT_COLORS = {
    Hearts = color(255, 125, 165),
    Bubbles = color(103, 225, 229),
    Embers = color(255, 139, 67),
    Snow = color(238, 247, 255),
    Sparkles = color(255, 218, 139),
    Golden = color(242, 207, 133)
}

function Theme.AttachEventEffect(parent, eventName)
    if not parent or not parent:IsA("GuiObject") then
        return nil
    end

    local eventData = Theme.EventList[eventName]

    if not eventData then
        return nil
    end

    Theme.StopEventEffect(parent)

    local effectName = eventData.effect
    local symbols = EFFECTS[effectName]
    local effectColor = EFFECT_COLORS[effectName]

    if not symbols or not effectColor then
        return nil
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "KuroEventEffects"
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.Position = UDim2.fromScale(0, 0)
    overlay.ClipsDescendants = true
    overlay.Active = false
    overlay.Selectable = false
    overlay.ZIndex = parent.ZIndex + 5
    overlay.Parent = parent

    local state = {
        running = true,
        overlay = overlay
    }

    activeEffects[parent] = state

    task.spawn(function()
        while state.running and overlay.Parent do
            local label = Instance.new("TextLabel")
            local symbol = symbols[math.random(1, #symbols)]
            local size = math.random(12, 23)

            label.Name = "EventParticle"
            label.BackgroundTransparency = 1
            label.BorderSizePixel = 0
            label.Text = symbol
            label.TextColor3 = effectColor
            label.TextTransparency = 0.2
            label.TextSize = size
            label.Font = Enum.Font.GothamBold
            label.Size = UDim2.fromOffset(size + 8, size + 8)
            label.Position = UDim2.new(math.random(), 0, -0.08, 0)
            label.AnchorPoint = Vector2.new(0.5, 0.5)
            label.Rotation = math.random(-25, 25)
            label.ZIndex = overlay.ZIndex + 1
            label.Parent = overlay

            local duration = math.random(35, 65) / 10
            local targetPosition = UDim2.new(
                math.clamp(label.Position.X.Scale + math.random(-15, 15) / 100, 0, 1),
                0,
                1.1,
                0
            )

            local tween = TweenService:Create(
                label,
                TweenInfo.new(
                    duration,
                    Enum.EasingStyle.Linear,
                    Enum.EasingDirection.Out
                ),
                {
                    Position = targetPosition,
                    TextTransparency = 1,
                    Rotation = label.Rotation + math.random(-90, 90)
                }
            )

            tween:Play()
            tween.Completed:Wait()
            label:Destroy()

            task.wait(math.random(2, 7) / 10)
        end
    end)

    return overlay
end

function Theme.StopEventEffect(parent)
    local state = activeEffects[parent]

    if not state then
        return false
    end

    state.running = false

    if state.overlay then
        state.overlay:Destroy()
    end

    activeEffects[parent] = nil

    return true
end

function Theme.ClearEventEffects()
    for parent in pairs(activeEffects) do
        Theme.StopEventEffect(parent)
    end
end

function Theme.GetCurrent()
    return Theme.Current
end

function Theme.GetCurrentName()
    return Theme.CurrentName
end

function Theme.GetCurrentEvent()
    return Theme.CurrentEvent
end

return Theme