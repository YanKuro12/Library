
local TweenService = game:GetService("TweenService")
local Components = {}

local ActiveTweens = setmetatable({}, { __mode = "k" })

local function tween(obj, time, props, style)
    if not obj or not obj.Parent then
        return nil
    end

    local previous = ActiveTweens[obj]
    if previous then
        previous:Cancel()
    end

    local animation = TweenService:Create(
        obj,
        TweenInfo.new(
            time,
            style or Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        props
    )

    ActiveTweens[obj] = animation

    animation.Completed:Connect(function()
        if ActiveTweens[obj] == animation then
            ActiveTweens[obj] = nil
        end
    end)

    animation:Play()
    return animation
end

local function createCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = parent
    return corner
end

local function createStroke(parent, Theme, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Current.border
    stroke.Thickness = 1
    stroke.Transparency = transparency or 0.35
    stroke.Parent = parent

    Theme.Register(stroke, "Color", "border")
    return stroke
end

local function createLabel(parent, Theme, text, size, position, color, fontSize, font)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.Font = font or Enum.Font.Gotham
    label.TextSize = fontSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = false
    label.Parent = parent

    return label
end

function Components.CreateCard(parent, Theme, titleText)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -5, 0, 0)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundColor3 = Theme.Current.surface
    box.Parent = parent

    Theme.Register(box, "BackgroundColor3", "surface")

    createCorner(box, 10)
    createStroke(box, Theme, 0.4)

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 14)
    pad.PaddingBottom = UDim.new(0, 14)
    pad.PaddingLeft = UDim.new(0, 14)
    pad.PaddingRight = UDim.new(0, 14)
    pad.Parent = box

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = box

    local lbl = createLabel(
        box,
        Theme,
        string.upper(titleText),
        UDim2.new(1, 0, 0, 18),
        UDim2.new(),
        Theme.Current.accent,
        11,
        Enum.Font.GothamBold
    )

    Theme.Register(lbl, "TextColor3", "accent")

    return box
end

function Components.CreateStatCard(parent, Theme, titleText)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 68)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.Parent = parent

    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")

    createCorner(frame, 10)
    createStroke(frame, Theme, 0.55)

    local t = createLabel(
        frame,
        Theme,
        titleText,
        UDim2.new(1, -24, 0, 18),
        UDim2.fromOffset(12, 8),
        Theme.Current.textMuted,
        11
    )

    Theme.Register(t, "TextColor3", "textMuted")

    local v = createLabel(
        frame,
        Theme,
        "...",
        UDim2.new(1, -24, 0, 25),
        UDim2.fromOffset(12, 30),
        Theme.Current.text,
        14,
        Enum.Font.GothamSemibold
    )

    v.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(v, "TextColor3", "text")

    return {
        set = function(text)
            v.Text = tostring(text)
        end,
        card = frame
    }
end

function Components.CreateSearchBar(parent, Theme, placeholder, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.Parent = parent

    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")

    createCorner(frame, 9)
    createStroke(frame, Theme, 0.4)

    local icon = createLabel(
        frame,
        Theme,
        "⌕",
        UDim2.fromOffset(24, 30),
        UDim2.fromOffset(10, 4),
        Theme.Current.textMuted,
        20,
        Enum.Font.Gotham
    )

    Theme.Register(icon, "TextColor3", "textMuted")

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -48, 1, 0)
    box.Position = UDim2.fromOffset(38, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextColor3 = Theme.Current.text
    box.PlaceholderColor3 = Theme.Current.textMuted
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextWrapped = false
    box.ClearTextOnFocus = false
    box.Parent = frame

    Theme.Register(box, "TextColor3", "text")

    box:GetPropertyChangedSignal("Text"):Connect(function()
        if callback then
            callback(box.Text)
        end
    end)

    return frame
end

function Components.CreateTextbox(
    parent,
    Theme,
    titleText,
    descText,
    placeholder,
    initial,
    callback
)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 80)
    card.BackgroundColor3 = Theme.Current.surfaceAlt
    card.Parent = parent

    Theme.Register(card, "BackgroundColor3", "surfaceAlt")

    createCorner(card, 9)
    createStroke(card, Theme, 0.55)

    local t = createLabel(
        card,
        Theme,
        titleText,
        UDim2.new(1, -24, 0, 18),
        UDim2.fromOffset(12, 7),
        Theme.Current.text,
        12,
        Enum.Font.GothamSemibold
    )

    Theme.Register(t, "TextColor3", "text")

    local d = createLabel(
        card,
        Theme,
        descText,
        UDim2.new(1, -24, 0, 14),
        UDim2.fromOffset(12, 25),
        Theme.Current.textMuted,
        10
    )

    Theme.Register(d, "TextColor3", "textMuted")

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -24, 0, 26)
    box.Position = UDim2.fromOffset(12, 46)
    box.BackgroundColor3 = Theme.Current.bg
    box.PlaceholderText = placeholder
    box.Text = initial or ""
    box.TextColor3 = Theme.Current.text
    box.PlaceholderColor3 = Theme.Current.textMuted
    box.Font = Enum.Font.Gotham
    box.TextSize = 11
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.TextWrapped = false
    box.Parent = card

    Theme.Register(box, "BackgroundColor3", "bg")
    Theme.Register(box, "TextColor3", "text")

    createCorner(box, 6)
    createStroke(box, Theme, 0.65)

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = box

    box.FocusLost:Connect(function()
        if callback then
            callback(box.Text)
        end
    end)

    return box
end

function Components.CreateToggle(
    parent,
    Theme,
    titleText,
    descText,
    initial,
    callback
)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 56)
    card.BackgroundColor3 = Theme.Current.surfaceAlt
    card.Parent = parent

    Theme.Register(card, "BackgroundColor3", "surfaceAlt")

    createCorner(card, 9)
    createStroke(card, Theme, 0.6)

    local t = createLabel(
        card,
        Theme,
        titleText,
        UDim2.new(1, -85, 0, 18),
        UDim2.fromOffset(12, 9),
        Theme.Current.text,
        12,
        Enum.Font.GothamSemibold
    )

    Theme.Register(t, "TextColor3", "text")

    local d = createLabel(
        card,
        Theme,
        descText,
        UDim2.new(1, -85, 0, 14),
        UDim2.fromOffset(12, 29),
        Theme.Current.textMuted,
        10
    )

    Theme.Register(d, "TextColor3", "textMuted")

    local state = initial == true

    Theme.Register(toggle, "BackgroundColor3", "accent", function(_, currentTheme)
    toggle.BackgroundColor3 = state
        and currentTheme.accent
        or currentTheme.border
end)

    local toggle = Instance.new("TextButton")
    toggle.AnchorPoint = Vector2.new(1, 0.5)
    toggle.Position = UDim2.new(1, -12, 0.5, 0)
    toggle.Size = UDim2.fromOffset(40, 22)
    toggle.BackgroundColor3 = state and Theme.Current.accent or Theme.Current.border
    toggle.AutoButtonColor = false
    toggle.Text = ""
    toggle.Parent = card

    createCorner(toggle, 20)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = state
        and UDim2.new(1, -19, 0.5, -8)
        or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(245, 246, 250)
    knob.Parent = toggle

    createCorner(knob, 20)

    local function setState(newState)
        state = newState == true

        tween(
            knob,
            0.22,
            {
                Position = state
                    and UDim2.new(1, -19, 0.5, -8)
                    or UDim2.new(0, 3, 0.5, -8)
            }
        )

        tween(
            toggle,
            0.22,
            {
                BackgroundColor3 = state
                    and Theme.Current.accent
                    or Theme.Current.border
            }
        )

        if callback then
            callback(state)
        end
    end

    toggle.MouseButton1Click:Connect(function()
        setState(not state)
    end)

    return {
        get = function()
            return state
        end,

        set = setState
    }
end


function Components.CreateThemeCard(
    parent,
    Theme,
    themeName,
    currentThemeName,
    applyFunc
)
    local tData = Theme.List[themeName]
    local isActive = themeName == currentThemeName

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(90, 78)
    btn.BackgroundColor3 = tData.surfaceAlt
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.ClipsDescendants = true
    btn.Parent = parent

    createCorner(btn, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = isActive and tData.accent or tData.border
    stroke.Thickness = isActive and 2 or 1
    stroke.Transparency = isActive and 0 or 0.4
    stroke.Parent = btn

    local preview = Instance.new("Frame")
    preview.Size = UDim2.new(1, -12, 0, 32)
    preview.Position = UDim2.fromOffset(6, 6)
    preview.BackgroundColor3 = tData.surface
    preview.Parent = btn

    createCorner(preview, 5)

    local line1 = Instance.new("Frame")
    line1.Size = UDim2.new(0.4, 0, 0, 4)
    line1.Position = UDim2.fromOffset(5, 5)
    line1.BackgroundColor3 = tData.accent
    line1.Parent = preview

    createCorner(line1, 5)

    local line2 = Instance.new("Frame")
    line2.Size = UDim2.new(0.7, 0, 0, 4)
    line2.Position = UDim2.fromOffset(5, 14)
    line2.BackgroundColor3 = tData.text
    line2.Parent = preview

    createCorner(line2, 5)

    createLabel(
        btn,
        Theme,
        themeName,
        UDim2.new(1, -12, 0, 20),
        UDim2.new(0, 6, 1, -25),
        tData.text,
        10,
        Enum.Font.GothamSemibold
    )

    local check = Instance.new("TextLabel")
    check.Size = UDim2.fromOffset(15, 15)
    check.Position = UDim2.new(1, -19, 1, -20)
    check.BackgroundTransparency = 1
    check.Text = "✓"
    check.TextColor3 = tData.accent
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    check.Visible = isActive
    check.Parent = btn

    local cardState = {
        button = btn,
        stroke = stroke,
        check = check,
        theme = tData
    }

    if isActive then
        if activeThemeCard then
            activeThemeCard.check.Visible = false
            activeThemeCard.stroke.Color = activeThemeCard.theme.border
            activeThemeCard.stroke.Thickness = 1
            activeThemeCard.stroke.Transparency = 0.4
        end

        activeThemeCard = cardState
    end

    btn.MouseButton1Click:Connect(function()
        applyFunc(themeName)

        if activeThemeCard then
            activeThemeCard.check.Visible = false
            activeThemeCard.stroke.Color = activeThemeCard.theme.border
            activeThemeCard.stroke.Thickness = 1
            activeThemeCard.stroke.Transparency = 0.4
        end

        check.Visible = true
        stroke.Color = tData.accent
        stroke.Thickness = 2
        stroke.Transparency = 0

        activeThemeCard = cardState
    end)

    return btn
end


return Components
