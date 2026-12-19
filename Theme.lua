local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local Theme = {}

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function createTheme(name, accent, surface, surfaceAlt, bg, border, text, textMuted, effect)
    return {
        name = name,
        accent = accent,
        surface = surface,
        surfaceAlt = surfaceAlt,
        bg = bg,
        border = border,
        text = text,
        textMuted = textMuted,
        effect = effect or "None"
    }
end

Theme.List = {
    Midnight = createTheme("Midnight", color(130, 160, 255), color(22, 24, 34), color(32, 35, 48), color(12, 13, 20), color(48, 52, 72), color(240, 242, 250), color(150, 158, 180), "Stars"),
    Obsidian = createTheme("Obsidian", color(160, 170, 190), color(26, 27, 30), color(36, 38, 42), color(14, 15, 18), color(56, 58, 64), color(240, 240, 245), color(150, 150, 158), "Ash"),
    Ember    = createTheme("Ember", color(230, 160, 100), color(30, 24, 22), color(42, 34, 30), color(16, 13, 12), color(70, 52, 42), color(250, 240, 235), color(180, 160, 150), "Embers"),
    Forest   = createTheme("Forest", color(130, 200, 150), color(22, 30, 26), color(30, 42, 36), color(12, 18, 15), color(50, 70, 56), color(240, 250, 242), color(150, 180, 160), "Leaves"),
    Crimson  = createTheme("Crimson", color(220, 100, 120), color(30, 22, 26), color(44, 30, 36), color(16, 12, 14), color(80, 50, 60), color(250, 240, 245), color(180, 150, 160), "Blood"),
    Ocean    = createTheme("Ocean", color(100, 190, 220), color(20, 28, 36), color(28, 40, 50), color(10, 16, 22), color(48, 70, 88), color(235, 245, 250), color(140, 170, 190), "Bubbles"),
    Lavender = createTheme("Lavender", color(180, 160, 230), color(28, 26, 36), color(38, 36, 50), color(14, 13, 20), color(60, 56, 80), color(245, 242, 252), color(170, 160, 190), "Butterflies"),
    
    Valentine = createTheme("Valentine", color(240, 140, 160), color(32, 22, 28), color(48, 32, 40), color(18, 12, 16), color(80, 50, 60), color(255, 240, 245), color(190, 160, 170), "Valentine"),
    Summer    = createTheme("Summer", color(100, 220, 200), color(18, 34, 36), color(26, 48, 52), color(10, 20, 22), color(50, 90, 90), color(235, 255, 250), color(140, 180, 180), "Summer"),
    Halloween = createTheme("Halloween", color(240, 150, 80), color(32, 24, 32), color(48, 36, 48), color(16, 12, 18), color(80, 60, 90), color(255, 245, 235), color(180, 160, 170), "Halloween"),
    Christmas = createTheme("Christmas", color(200, 80, 80), color(24, 32, 28), color(36, 48, 42), color(12, 18, 16), color(60, 80, 70), color(245, 250, 245), color(160, 180, 170), "Christmas"),
    NewYear   = createTheme("NewYear", color(240, 200, 120), color(30, 30, 40), color(46, 46, 58), color(12, 12, 18), color(100, 90, 70), color(255, 250, 240), color(180, 170, 150), "NewYear"),
    Anniversary = createTheme("Anniversary", color(240, 200, 130), color(30, 30, 36), color(46, 46, 52), color(12, 12, 14), color(110, 90, 60), color(255, 250, 240), color(180, 170, 150), "Anniversary")
}

Theme.EventList = {
    Valentine = {
        name = "Valentine Edition",
        theme = Theme.List.Valentine,
        effect = "Valentine",
        dates = { {month = 2, day = 1}, {month = 2, day = 14} }
    },
    Summer = {
        name = "Summer Edition",
        theme = Theme.List.Summer,
        effect = "Summer",
        dates = { {month = 6, day = 1}, {month = 6, day = 7} }
    },
    Halloween = {
        name = "Halloween Edition",
        theme = Theme.List.Halloween,
        effect = "Halloween",
        dates = { {month = 10, day = 25}, {month = 10, day = 31} }
    },
    Christmas = {
        name = "Christmas Edition",
        theme = Theme.List.Christmas,
        effect = "Christmas",
        dates = { {month = 12, day = 15}, {month = 12, day = 31} }
    },
    NewYear = {
        name = "New Year Edition",
        theme = Theme.List.NewYear,
        effect = "NewYear",
        dates = { {month = 1, day = 1}, {month = 1, day = 7} }
    },
    Anniversary = {
        name = "KuroHub Anniversary",
        theme = Theme.List.Anniversary,
        effect = "Anniversary",
        dates = { {month = 8, day = 1}, {month = 8, day = 7} }
    }
}

Theme.Synonyms = {
    ["Malam"] = "Midnight", ["Dark Blue"] = "Midnight", ["Biru Gelap"] = "Midnight", ["Night"] = "Midnight",
    ["Hitam"] = "Obsidian", ["Black"] = "Obsidian", ["Silver"] = "Obsidian", ["Abu"] = "Obsidian",
    ["Oranye"] = "Ember", ["Orange"] = "Ember", ["Api"] = "Ember", ["Warm"] = "Ember",
    ["Hijau"] = "Forest", ["Green"] = "Forest", ["Alam"] = "Forest", ["Sage"] = "Forest",
    ["Merah"] = "Crimson", ["Red"] = "Crimson", ["Rose"] = "Crimson", ["Darah"] = "Crimson",
    ["Biru"] = "Ocean", ["Blue"] = "Ocean", ["Teal"] = "Ocean", ["Laut"] = "Ocean",
    ["Ungu"] = "Lavender", ["Purple"] = "Lavender", ["Pastel"] = "Lavender", ["Violet"] = "Lavender",
    ["Cinta"] = "Valentine", ["Love"] = "Valentine",
    ["Panas"] = "Summer", ["Hot"] = "Summer",
    ["Hantu"] = "Halloween", ["Spooky"] = "Halloween",
    ["Natal"] = "Christmas", ["Winter"] = "Christmas",
    ["Baru"] = "NewYear", ["Tahun Baru"] = "NewYear"
}

Theme.Opposites = {
    Midnight = "Crimson", Crimson = "Midnight",
    Obsidian = "Lavender", Lavender = "Obsidian",
    Ember = "Ocean", Ocean = "Ember",
    Forest = "Midnight",
    Valentine = "Halloween", Halloween = "Valentine",
    Summer = "Christmas", Christmas = "Summer",
    NewYear = "Anniversary", Anniversary = "NewYear"
}

Theme.Current = Theme.List.Midnight
Theme.CurrentName = "Midnight"
Theme.CurrentEvent = nil
Theme.Elements = { accent = {}, surface = {}, surfaceAlt = {}, border = {}, text = {}, textMuted = {}, bg = {} }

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
    if not instance or not instance.Parent then return false end
    local success = pcall(function()
        stopTween(instance, property)
        local tween = TweenService:Create(
            instance,
            TweenInfo.new(duration or TRANSITION_TIME, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { [property] = value }
        )
        activeTweens[instance] = activeTweens[instance] or {}
        activeTweens[instance][property] = tween
        tween:Play()
    end)
    return success
end

function Theme.ResolveName(input)
    if not input then return nil end
    if Theme.List[input] then return input end
    if Theme.EventList[input] then return input end
    if Theme.Synonyms[input] then return Theme.Synonyms[input] end
    for name in pairs(Theme.List) do if name:lower() == input:lower() then return name end end
    for name in pairs(Theme.EventList) do if name:lower() == input:lower() then return name end end
    for synonym, realName in pairs(Theme.Synonyms) do if synonym:lower() == input:lower() then return realName end end
    return nil
end

function Theme.GetOpposite(themeName)
    local resolved = Theme.ResolveName(themeName)
    if not resolved then return nil end
    return Theme.Opposites[resolved]
end

function Theme.Register(instance, prop, themeKey, updateCallback)
    if not instance or not Theme.Elements[themeKey] then return false end
    table.insert(Theme.Elements[themeKey], { instance = instance, prop = prop, update = updateCallback })
    return true
end

function Theme.Unregister(instance)
    if not instance then return false end
    for _, elements in pairs(Theme.Elements) do
        for i = #elements, 1, -1 do
            if elements[i].instance == instance then table.remove(elements, i) end
        end
    end
    local tweens = activeTweens[instance]
    if tweens then
        for _, tween in pairs(tweens) do tween:Cancel() end
        activeTweens[instance] = nil
    end
    Theme.StopAnimation(instance)
    Theme.StopEventEffect(instance)
    return true
end

function Theme.ApplyThemeData(themeData, themeName, eventName)
    if type(themeData) ~= "table" then return false end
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

    local effectName = themeData.effect or "None"
    local texture = EFFECT_TEXTURES[effectName]
    local effectColor = EFFECT_COLORS[effectName]
    if texture and effectColor then
        Theme.AttachPlayerParticle(texture, effectColor)
    else
        Theme.RemovePlayerParticle()
    end

    return true
end

function Theme.Apply(themeName)
    local resolved = Theme.ResolveName(themeName)
    if not resolved then return false end
    local themeData = Theme.List[resolved]
    if not themeData then return false end
    
    Theme.ApplyThemeData(themeData, resolved, nil)
    
    local mainGui = CoreGui:FindFirstChild("KuroHubUI")
    if mainGui and mainGui:FindFirstChild("Main") then
        Theme.ApplyThemeEffect(mainGui.Main, resolved)
    end
    
    return true
end

function Theme.ApplyOpposite(themeName)
    local opposite = Theme.GetOpposite(themeName)
    if not opposite then return false end
    return Theme.Apply(opposite)
end

function Theme.ApplyEvent(eventName)
    local resolved = Theme.ResolveName(eventName)
    if not resolved then return false end
    local eventData = Theme.EventList[resolved]
    if not eventData then return false end
    return Theme.ApplyThemeData(eventData.theme, eventData.theme.name, resolved)
end

function Theme.GetActiveEvent()
    local date = os.date("*t")
    local current = date.month * 100 + date.day
    for eventName, eventData in pairs(Theme.EventList) do
        local startDate = eventData.dates[1]
        local endDate = eventData.dates[2]
        local first = startDate.month * 100 + startDate.day
        local last = endDate.month * 100 + endDate.day
        if current >= first and current <= last then return eventName, eventData end
    end
    return nil, nil
end

function Theme.GetEventThemes() return Theme.EventList end
function Theme.GetRegularThemes() return Theme.List end
function Theme.GetCurrent() return Theme.Current end
function Theme.GetCurrentName() return Theme.CurrentName end
function Theme.GetCurrentEvent() return Theme.CurrentEvent end

function Theme.Pulse(instance, property, firstColor, secondColor, duration)
    if not instance or not instance.Parent then return nil end
    Theme.StopAnimation(instance)
    local state = { running = true }
    activeAnimations[instance] = state
    task.spawn(function()
        local currentColor = firstColor
        while state.running and instance.Parent do
            local targetColor = currentColor == firstColor and secondColor or firstColor
            local success, tween = pcall(function()
                return TweenService:Create(
                    instance,
                    TweenInfo.new(duration or 1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { [property] = targetColor }
                )
            end)
            if not success then break end
            state.tween = tween
            tween:Play()
            tween.Completed:Wait()
            currentColor = targetColor
        end
        if activeAnimations[instance] == state then activeAnimations[instance] = nil end
    end)
    return state
end

function Theme.StopAnimation(instance)
    local state = activeAnimations[instance]
    if not state then return false end
    state.running = false
    if state.tween then state.tween:Cancel() end
    activeAnimations[instance] = nil
    return true
end

local EFFECT_TEXTURES = {
    Stars = "rbxassetid://5860841663",
    Ash = "rbxassetid://5857892330",
    Leaves = "rbxassetid://6703369286",
    Blood = "rbxassetid://5857892330",
    Butterflies = "rbxassetid://5860841663",
    Embers = "rbxassetid://5833235272",
    Bubbles = "rbxassetid://5857892330",
    Hearts = "rbxassetid://5857851618",
    Valentine = "rbxassetid://5857851618",
    Summer = "rbxassetid://5857892330",
    Halloween = "rbxassetid://5833323391",
    Christmas = "rbxassetid://5860841663",
    NewYear = "rbxassetid://5833235272",
    Anniversary = "rbxassetid://6772783963",
    Snow = "rbxassetid://5860841663",
    Sparkles = "rbxassetid://6772783963",
    Golden = "rbxassetid://5860841663"
}

local EFFECT_COLORS = {
    Stars = color(200, 220, 255),
    Ash = color(180, 180, 190),
    Leaves = color(130, 200, 150),
    Blood = color(200, 80, 90),
    Butterflies = color(180, 160, 230),
    Embers = color(255, 139, 67),
    Bubbles = color(103, 225, 229),
    Hearts = color(255, 125, 165),
    Valentine = color(255, 140, 170),
    Summer = color(255, 220, 100),
    Halloween = color(200, 120, 255),
    Christmas = color(200, 230, 255),
    NewYear = color(255, 200, 100),
    Anniversary = color(255, 220, 130),
    Snow = color(238, 247, 255),
    Sparkles = color(255, 218, 139),
    Golden = color(242, 207, 133)
}

function Theme.AttachEventEffect(parent, eventName)
    if not parent or not parent:IsA("GuiObject") then return nil end
    local eventData = Theme.EventList[eventName]
    if not eventData then return nil end
    Theme.StopEventEffect(parent)
    local effectName = eventData.effect
    local texture = EFFECT_TEXTURES[effectName]
    local effectColor = EFFECT_COLORS[effectName]
    if not texture or not effectColor then return nil end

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

    local state = { running = true, overlay = overlay }
    activeEffects[parent] = state

    task.spawn(function()
        while state.running and overlay.Parent do
            local img = Instance.new("ImageLabel")
            local size = math.random(14, 26)
            img.Name = "EventParticle"
            img.BackgroundTransparency = 1
            img.BorderSizePixel = 0
            img.Image = texture
            img.ImageColor3 = effectColor
            img.ImageTransparency = 0.2
            img.Size = UDim2.fromOffset(size, size)
            img.Position = UDim2.new(math.random(), 0, -0.08, 0)
            img.AnchorPoint = Vector2.new(0.5, 0.5)
            img.Rotation = math.random(-25, 25)
            img.ZIndex = overlay.ZIndex + 1
            img.Parent = overlay

            local duration = math.random(35, 65) / 10
            local targetPosition = UDim2.new(
                math.clamp(img.Position.X.Scale + math.random(-15, 15) / 100, 0, 1),
                0, 1.1, 0
            )
            local tween = TweenService:Create(
                img,
                TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                { Position = targetPosition, ImageTransparency = 1, Rotation = img.Rotation + math.random(-90, 90) }
            )
            tween:Play()
            tween.Completed:Wait()
            img:Destroy()
            task.wait(math.random(2, 7) / 10)
        end
    end)
    return overlay
end

local playerParticles = {}

function Theme.AttachPlayerParticle(assetId, color)
    local lp = game:GetService("Players").LocalPlayer
    local char = lp.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    Theme.RemovePlayerParticle()

    local part = Instance.new("Part")
    part.Name = "KuroPlayerParticle"
    part.Size = Vector3.new(1, 1, 1)
    part.Transparency = 1
    part.Anchored = false
    part.CanCollide = false
    part.Parent = hrp

    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = assetId
    emitter.Color = ColorSequence.new(color)
    emitter.Rate = 5
    emitter.Lifetime = NumberRange.new(1, 2)
    emitter.Speed = NumberRange.new(1, 3)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.LightEmission = 1
    emitter.Parent = part

    playerParticles[char] = part
end

function Theme.RemovePlayerParticle()
    for char, part in pairs(playerParticles) do
        if part and part.Parent then
            part:Destroy()
        end
    end
    table.clear(playerParticles)
end

function Theme.StopEventEffect(parent)
    local state = activeEffects[parent]
    if not state then return false end
    state.running = false
    if state.overlay then state.overlay:Destroy() end
    activeEffects[parent] = nil
    return true
end

function Theme.ClearEventEffects()
    for parent in pairs(activeEffects) do
        Theme.StopEventEffect(parent)
    end
    Theme.RemovePlayerParticle()
end

function Theme.ApplyThemeEffect(parent, themeName)
    if not parent or not themeName then return nil end
    Theme.StopEventEffect(parent)
    local resolved = Theme.ResolveName(themeName)
    if not resolved then return nil end
    local eventData = Theme.EventList[resolved]
    if eventData and eventData.effect then
        return Theme.AttachEventEffect(parent, resolved)
    end
    local themeData = Theme.List[resolved]
    if themeData and themeData.effect and themeData.effect ~= "None" then
        Theme.EventList["__theme_" .. resolved] = {
            name = resolved .. " Effect",
            theme = themeData,
            effect = themeData.effect,
            dates = {}
        }
        return Theme.AttachEventEffect(parent, "__theme_" .. resolved)
    end
    return nil
end

function Theme.Shimmer(instance, duration, interval)
    if not instance or not instance.Parent then return nil end
    local state = { running = true, gui = instance }
    activeAnimations[instance] = state
    task.spawn(function()
        while state.running and instance.Parent do
            local shimmer = Instance.new("Frame")
            shimmer.Name = "KuroShimmer"
            shimmer.Size = UDim2.new(0, 60, 1, 0)
            shimmer.Position = UDim2.new(-0.2, 0, 0, 0)
            shimmer.BackgroundColor3 = Color3.new(1, 1, 1)
            shimmer.BackgroundTransparency = 0.85
            shimmer.BorderSizePixel = 0
            shimmer.ZIndex = instance.ZIndex + 1
            shimmer.Parent = instance
            local gradient = Instance.new("UIGradient")
            gradient.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
            }
            gradient.Transparency = NumberSequence.new{
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.4),
                NumberSequenceKeypoint.new(1, 1)
            }
            gradient.Rotation = 20
            gradient.Parent = shimmer
            local tween = TweenService:Create(
                shimmer,
                TweenInfo.new(duration or 1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
                { Position = UDim2.new(1, 0, 0, 0) }
            )
            tween:Play()
            tween.Completed:Wait()
            shimmer:Destroy()
            task.wait(interval or 3)
        end
        if activeAnimations[instance] == state then activeAnimations[instance] = nil end
    end)
    return state
end

function Theme.AttachHoverGlow(instance, stroke)
    if not instance or not stroke then return nil end
    local originalColor = stroke.Color
    local originalThickness = stroke.Thickness
    instance.MouseEnter:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
            Color = Theme.Current.accent,
            Thickness = originalThickness + 1
        }):Play()
    end)
    instance.MouseLeave:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
            Color = originalColor,
            Thickness = originalThickness
        }):Play()
    end)
end

return Theme