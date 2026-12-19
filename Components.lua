local TweenService = game:GetService("TweenService")

local Components = {}

local ActiveTweens = setmetatable({}, { __mode = "k" })
local activeThemeCard = nil

_G.KuroActiveScripts = _G.KuroActiveScripts or {}
local ActiveListeners = {}

function Components.NotifyActiveChanged()
    for _, listener in ipairs(ActiveListeners) do
        task.spawn(listener)
    end
end


local function tween(obj, duration, properties, style)
    if not obj or not obj.Parent then
        return nil
    end

    local previous = ActiveTweens[obj]
    if previous then
        previous:Cancel()
    end

    local success, animation = pcall(function()
        return TweenService:Create(
            obj,
            TweenInfo.new(
                duration,
                style or Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out
            ),
            properties
        )
    end)

    if not success then
        return nil
    end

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
    label.Text = tostring(text or "")
    label.TextColor3 = color
    label.Font = font or Enum.Font.Gotham
    label.TextSize = fontSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextWrapped = false
    label.Parent = parent
    return label
end

local function addDividerIfNeeded(parent, Theme)
    if not parent or parent.Name ~= "SectionBox" then
        return
    end

    local hasItem = false
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "RowDivider" then
            hasItem = true
            break
        end
    end

    if hasItem then
        local div = Instance.new("Frame")
        div.Name = "RowDivider"
        div.Size = UDim2.new(1, 0, 0, 1)
        div.BackgroundColor3 = Theme.Current.border
        div.BackgroundTransparency = 0.55
        div.BorderSizePixel = 0
        div.Parent = parent

        Theme.Register(div, "BackgroundColor3", "border")
    end
end

local function attachInfoTooltip(row, titleLabel, Theme, descText)
    if not descText or descText == "" then
        return
    end

    local infoBtn = Instance.new("TextButton")
    infoBtn.Name = "InfoBadge"
    infoBtn.Size = UDim2.fromOffset(14, 14)
    infoBtn.BackgroundColor3 = Theme.Current.bg
    infoBtn.BorderSizePixel = 0
    infoBtn.Text = "?"
    infoBtn.TextColor3 = Theme.Current.textMuted
    infoBtn.Font = Enum.Font.GothamBold
    infoBtn.TextSize = 9
    infoBtn.AutoButtonColor = false
    infoBtn.Parent = row

    createCorner(infoBtn, 10)
    createStroke(infoBtn, Theme, 0.4)
    Theme.Register(infoBtn, "BackgroundColor3", "bg")
    Theme.Register(infoBtn, "TextColor3", "textMuted")

    local function syncBadgePos()
        local textWidth = math.min(titleLabel.TextBounds.X, titleLabel.AbsoluteSize.X)
        infoBtn.Position = UDim2.new(0, 12 + textWidth + 6, 0, 12)
    end

    titleLabel:GetPropertyChangedSignal("TextBounds"):Connect(syncBadgePos)
    task.defer(syncBadgePos)

    local descLabel = Instance.new("TextLabel")
    descLabel.Name = "TooltipDesc"
    descLabel.Size = UDim2.new(1, -24, 0, 14)
    descLabel.Position = UDim2.fromOffset(12, 33)
    descLabel.BackgroundTransparency = 1
    descLabel.Text = tostring(descText)
    descLabel.TextColor3 = Theme.Current.textMuted
    descLabel.Font = Enum.Font.Gotham
    descLabel.TextSize = 10
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.TextTruncate = Enum.TextTruncate.AtEnd
    descLabel.Visible = false
    descLabel.Parent = row

    Theme.Register(descLabel, "TextColor3", "textMuted")

    local expanded = false
    infoBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        descLabel.Visible = expanded
        tween(row, 0.18, {
            Size = UDim2.new(1, 0, 0, expanded and 52 or 38)
        })
    end)
end

function Components.CreateColumns(parent)
    local container = Instance.new("Frame")
    container.Name = "ColumnsContainer"
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Parent = parent

    local left = Instance.new("Frame")
    left.Name = "LeftColumn"
    left.Size = UDim2.new(0.5, -4, 0, 0)
    left.Position = UDim2.fromScale(0, 0)
    left.AutomaticSize = Enum.AutomaticSize.Y
    left.BackgroundTransparency = 1
    left.BorderSizePixel = 0
    left.Parent = container

    local leftLayout = Instance.new("UIListLayout")
    leftLayout.Padding = UDim.new(0, 10)
    leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
    leftLayout.Parent = left

    local right = Instance.new("Frame")
    right.Name = "RightColumn"
    right.Size = UDim2.new(0.5, -4, 0, 0)
    right.Position = UDim2.new(0.5, 4, 0, 0)
    right.AutomaticSize = Enum.AutomaticSize.Y
    right.BackgroundTransparency = 1
    right.BorderSizePixel = 0
    right.Parent = container

    local rightLayout = Instance.new("UIListLayout")
    rightLayout.Padding = UDim.new(0, 10)
    rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rightLayout.Parent = right

    return left, right
end

function Components.CreateSection(parent, Theme, titleText)
    local wrapper = Instance.new("Frame")
    wrapper.Name = "Section_" .. tostring(titleText)
    wrapper.Size = UDim2.new(1, 0, 0, 0)
    wrapper.AutomaticSize = Enum.AutomaticSize.Y
    wrapper.BackgroundTransparency = 1
    wrapper.BorderSizePixel = 0
    wrapper.Parent = parent

    local wrapperLayout = Instance.new("UIListLayout")
    wrapperLayout.Padding = UDim.new(0, 5)
    wrapperLayout.SortOrder = Enum.SortOrder.LayoutOrder
    wrapperLayout.Parent = wrapper

    local headerLabel = createLabel(
        wrapper,
        Theme,
        titleText,
        UDim2.new(1, -4, 0, 16),
        UDim2.new(),
        Theme.Current.textMuted,
        11,
        Enum.Font.GothamSemibold
    )
    headerLabel.LayoutOrder = 0
    Theme.Register(headerLabel, "TextColor3", "textMuted")

    local box = Instance.new("Frame")
    box.Name = "SectionBox"
    box.Size = UDim2.new(1, 0, 0, 0)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundColor3 = Theme.Current.surfaceAlt
    box.BorderSizePixel = 0
    box.ClipsDescendants = true
    box.LayoutOrder = 1
    box.Parent = wrapper

    Theme.Register(box, "BackgroundColor3", "surfaceAlt")
    createCorner(box, 9)
    createStroke(box, Theme, 0.5)

    local boxLayout = Instance.new("UIListLayout")
    boxLayout.Padding = UDim.new(0, 0)
    boxLayout.SortOrder = Enum.SortOrder.LayoutOrder
    boxLayout.Parent = box

    return box
end

function Components.CreateCard(parent, Theme, titleText)
    local box = Instance.new("Frame")
    box.Name = "KuroCard"
    box.Size = UDim2.new(1, -5, 0, 0)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundColor3 = Theme.Current.surface
    box.BorderSizePixel = 0
    box.Parent = parent

    Theme.Register(box, "BackgroundColor3", "surface")
    createCorner(box, 10)
    createStroke(box, Theme, 0.4)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 14)
    padding.PaddingBottom = UDim.new(0, 14)
    padding.PaddingLeft = UDim.new(0, 14)
    padding.PaddingRight = UDim.new(0, 14)
    padding.Parent = box

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = box

    local label = createLabel(
        box,
        Theme,
        string.upper(titleText),
        UDim2.new(1, 0, 0, 18),
        UDim2.new(),
        Theme.Current.accent,
        11,
        Enum.Font.GothamBold
    )
    label.LayoutOrder = 0
    Theme.Register(label, "TextColor3", "accent")

    return box
end

function Components.CreateStatCard(parent, Theme, titleText)
    local frame = Instance.new("Frame")
    frame.Name = "KuroStatCard"
    frame.Size = UDim2.new(1, 0, 0, 68)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.BorderSizePixel = 0
    frame.Parent = parent

    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")
    createCorner(frame, 10)
    createStroke(frame, Theme, 0.55)

    local title = createLabel(
        frame,
        Theme,
        titleText,
        UDim2.new(1, -24, 0, 18),
        UDim2.fromOffset(12, 8),
        Theme.Current.textMuted,
        11
    )
    Theme.Register(title, "TextColor3", "textMuted")

    local value = createLabel(
        frame,
        Theme,
        "...",
        UDim2.new(1, -24, 0, 25),
        UDim2.fromOffset(12, 30),
        Theme.Current.text,
        14,
        Enum.Font.GothamSemibold
    )
    value.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(value, "TextColor3", "text")

    return {
        set = function(text)
            if value.Parent then
                value.Text = tostring(text)
            end
        end,
        card = frame
    }
end

function Components.CreateToggle(parent, Theme, titleText, descText, initial, callback)
    local inSection = parent and parent.Name == "SectionBox"
    addDividerIfNeeded(parent, Theme)

    local row = Instance.new("Frame")
    row.Name = "KuroToggleRow"
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Theme.Current.surfaceAlt
    row.BackgroundTransparency = inSection and 1 or 0
    row.BorderSizePixel = 0
    row.Parent = parent

    if not inSection then
        Theme.Register(row, "BackgroundColor3", "surfaceAlt")
        createCorner(row, 9)
        createStroke(row, Theme, 0.55)
    end

    local title = createLabel(
        row,
        Theme,
        titleText,
        UDim2.new(1, -82, 0, 38),
        UDim2.fromOffset(12, 0),
        Theme.Current.text,
        11,
        Enum.Font.GothamSemibold
    )
    title.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(title, "TextColor3", "text")

    attachInfoTooltip(row, title, Theme, descText)

    local state = initial == true

    local toggle = Instance.new("TextButton")
    toggle.Name = "ToggleButton"
    toggle.AnchorPoint = Vector2.new(1, 0)
    toggle.Position = UDim2.new(1, -12, 0, 9)
    toggle.Size = UDim2.fromOffset(36, 20)
    toggle.BackgroundColor3 = state and Theme.Current.accent or Theme.Current.border
    toggle.BorderSizePixel = 0
    toggle.AutoButtonColor = false
    toggle.Text = ""
    toggle.Parent = row

    createCorner(toggle, 20)

    local knob = Instance.new("Frame")
    knob.Name = "ToggleKnob"
    knob.Size = UDim2.fromOffset(14, 14)
    knob.Position = state
        and UDim2.new(1, -17, 0.5, -7)
        or UDim2.new(0, 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(245, 246, 250)
    knob.BorderSizePixel = 0
    knob.Parent = toggle

    createCorner(knob, 20)

    Theme.Register(
        toggle,
        "BackgroundColor3",
        "accent",
        function(_, currentTheme)
            toggle.BackgroundColor3 = state
                and currentTheme.accent
                or currentTheme.border
        end
    )

    local setState

    local function syncActive(isActive)
        if isActive then
            _G.KuroActiveScripts[titleText] = function()
                setState(false)
            end
        else
            _G.KuroActiveScripts[titleText] = nil
        end
        Components.NotifyActiveChanged()
    end

    setState = function(newState)
        state = newState == true

        tween(knob, 0.2, {
            Position = state
                and UDim2.new(1, -17, 0.5, -7)
                or UDim2.new(0, 3, 0.5, -7)
        })

        tween(toggle, 0.2, {
            BackgroundColor3 = state
                and Theme.Current.accent
                or Theme.Current.border
        })

        if callback then
            callback(state)
        end

        syncActive(state)
    end

    if state then
        syncActive(true)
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

function Components.CreateActiveList(parent, Theme)
    local container = Instance.new("Frame")
    container.Name = "KuroActiveList"
    container.Size = UDim2.new(1, 0, 0, 44)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundColor3 = Theme.Current.surfaceAlt
    container.BorderSizePixel = 0
    container.Parent = parent

    Theme.Register(container, "BackgroundColor3", "surfaceAlt")
    createCorner(container, 9)
    createStroke(container, Theme, 0.55)

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = container

    local emptyLabel = createLabel(
        container,
        Theme,
        "Tidak ada script aktif",
        UDim2.new(1, 0, 0, 24),
        UDim2.new(),
        Theme.Current.textMuted,
        11,
        Enum.Font.Gotham
    )
    emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
    Theme.Register(emptyLabel, "TextColor3", "textMuted")

    local chipsHolder = Instance.new("Frame")
    chipsHolder.Name = "ChipsHolder"
    chipsHolder.Size = UDim2.new(1, 0, 0, 0)
    chipsHolder.AutomaticSize = Enum.AutomaticSize.Y
    chipsHolder.BackgroundTransparency = 1
    chipsHolder.Visible = false
    chipsHolder.Parent = container

    local flow = Instance.new("UIListLayout")
    flow.FillDirection = Enum.FillDirection.Horizontal
    flow.Wraps = true
    flow.Padding = UDim.new(0, 6)
    flow.SortOrder = Enum.SortOrder.Name
    flow.Parent = chipsHolder

    local function rebuild()
        if not container.Parent then
            return
        end

        for _, child in ipairs(chipsHolder:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local count = 0
        for name, disableFn in pairs(_G.KuroActiveScripts) do
            count += 1
            local chip = Instance.new("TextButton")
            chip.Name = name
            chip.Size = UDim2.fromOffset(0, 22)
            chip.AutomaticSize = Enum.AutomaticSize.X
            chip.BackgroundColor3 = Theme.Current.accent
            chip.BackgroundTransparency = 0.85
            chip.BorderSizePixel = 0
            chip.Text = name .. "  ×"
            chip.TextColor3 = Theme.Current.text
            chip.Font = Enum.Font.GothamSemibold
            chip.TextSize = 10
            chip.AutoButtonColor = false
            chip.Parent = chipsHolder

            createCorner(chip, 6)
            local stroke = createStroke(chip, Theme, 0.35)
            stroke.Color = Theme.Current.accent

            local cPad = Instance.new("UIPadding")
            cPad.PaddingLeft = UDim.new(0, 8)
            cPad.PaddingRight = UDim.new(0, 8)
            cPad.Parent = chip

            chip.MouseButton1Click:Connect(function()
                if disableFn then
                    disableFn()
                end
            end)
        end

        emptyLabel.Visible = count == 0
        chipsHolder.Visible = count > 0
    end

    table.insert(ActiveListeners, rebuild)
    rebuild()

    return container
end

function Components.CreateDropdown(parent, Theme, titleText, descText, options, initial, callback)
    local inSection = parent and parent.Name == "SectionBox"
    addDividerIfNeeded(parent, Theme)

    options = options or {}
    local selected = initial or options[1] or "None"
    local isOpen = false

    local wrapper = Instance.new("Frame")
    wrapper.Name = "KuroDropdownWrapper"
    wrapper.Size = UDim2.new(1, 0, 0, 38)
    wrapper.AutomaticSize = Enum.AutomaticSize.Y
    wrapper.BackgroundColor3 = Theme.Current.surfaceAlt
    wrapper.BackgroundTransparency = inSection and 1 or 0
    wrapper.BorderSizePixel = 0
    wrapper.Parent = parent

    if not inSection then
        Theme.Register(wrapper, "BackgroundColor3", "surfaceAlt")
        createCorner(wrapper, 9)
        createStroke(wrapper, Theme, 0.55)
    end

    local wrapLayout = Instance.new("UIListLayout")
    wrapLayout.Padding = UDim.new(0, 0)
    wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
    wrapLayout.Parent = wrapper

    local topRow = Instance.new("Frame")
    topRow.Name = "TopRow"
    topRow.Size = UDim2.new(1, 0, 0, 38)
    topRow.BackgroundTransparency = 1
    topRow.LayoutOrder = 0
    topRow.Parent = wrapper

    local title = createLabel(
        topRow,
        Theme,
        titleText,
        UDim2.new(0.52, -12, 0, 38),
        UDim2.fromOffset(12, 0),
        Theme.Current.text,
        11,
        Enum.Font.GothamSemibold
    )
    title.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(title, "TextColor3", "text")

    attachInfoTooltip(topRow, title, Theme, descText)

    local dropBtn = Instance.new("TextButton")
    dropBtn.Name = "DropPill"
    dropBtn.AnchorPoint = Vector2.new(1, 0)
    dropBtn.Position = UDim2.new(1, -10, 0, 7)
    dropBtn.Size = UDim2.new(0.45, 0, 0, 24)
    dropBtn.BackgroundColor3 = Theme.Current.bg
    dropBtn.BorderSizePixel = 0
    dropBtn.Text = ""
    dropBtn.AutoButtonColor = false
    dropBtn.Parent = topRow

    createCorner(dropBtn, 6)
    createStroke(dropBtn, Theme, 0.45)
    Theme.Register(dropBtn, "BackgroundColor3", "bg")

    local valLabel = createLabel(
        dropBtn,
        Theme,
        tostring(selected),
        UDim2.new(1, -22, 1, 0),
        UDim2.fromOffset(8, 0),
        Theme.Current.text,
        10,
        Enum.Font.GothamSemibold
    )
    valLabel.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(valLabel, "TextColor3", "text")

    local arrow = Instance.new("ImageLabel")
    arrow.Name = "Arrow"
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -6, 0.5, 0)
    arrow.Size = UDim2.fromOffset(11, 11)
    arrow.BackgroundTransparency = 1
    arrow.Image = "rbxassetid://10709790948"
    arrow.ImageColor3 = Theme.Current.textMuted
    arrow.ScaleType = Enum.ScaleType.Fit
    arrow.Parent = dropBtn

    Theme.Register(arrow, "ImageColor3", "textMuted")

    local listHolder = Instance.new("Frame")
    listHolder.Name = "OptionsHolder"
    listHolder.Size = UDim2.new(1, 0, 0, 0)
    listHolder.AutomaticSize = Enum.AutomaticSize.Y
    listHolder.BackgroundTransparency = 1
    listHolder.Visible = false
    listHolder.LayoutOrder = 1
    listHolder.Parent = wrapper

    local listPad = Instance.new("UIPadding")
    listPad.PaddingLeft = UDim.new(0, 10)
    listPad.PaddingRight = UDim.new(0, 10)
    listPad.PaddingBottom = UDim.new(0, 8)
    listPad.Parent = listHolder

    local optBox = Instance.new("Frame")
    optBox.Size = UDim2.new(1, 0, 0, 0)
    optBox.AutomaticSize = Enum.AutomaticSize.Y
    optBox.BackgroundColor3 = Theme.Current.bg
    optBox.BorderSizePixel = 0
    optBox.Parent = listHolder

    createCorner(optBox, 6)
    createStroke(optBox, Theme, 0.5)
    Theme.Register(optBox, "BackgroundColor3", "bg")

    local optLayout = Instance.new("UIListLayout")
    optLayout.Padding = UDim.new(0, 2)
    optLayout.SortOrder = Enum.SortOrder.LayoutOrder
    optLayout.Parent = optBox

    local optPad = Instance.new("UIPadding")
    optPad.PaddingTop = UDim.new(0, 4)
    optPad.PaddingBottom = UDim.new(0, 4)
    optPad.PaddingLeft = UDim.new(0, 4)
    optPad.PaddingRight = UDim.new(0, 4)
    optPad.Parent = optBox

    local function setSelected(choice)
        selected = choice
        valLabel.Text = tostring(choice)
        isOpen = false
        listHolder.Visible = false
        tween(arrow, 0.18, { Rotation = 0 })

        if callback then
            callback(choice)
        end
    end

    for _, opt in ipairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Name = "Opt_" .. tostring(opt)
        optBtn.Size = UDim2.new(1, 0, 0, 24)
        optBtn.BackgroundColor3 = Theme.Current.surfaceAlt
        optBtn.BackgroundTransparency = 1
        optBtn.BorderSizePixel = 0
        optBtn.Text = "  " .. tostring(opt)
        optBtn.TextColor3 = Theme.Current.text
        optBtn.Font = Enum.Font.Gotham
        optBtn.TextSize = 10
        optBtn.TextXAlignment = Enum.TextXAlignment.Left
        optBtn.AutoButtonColor = false
        optBtn.Parent = optBox

        createCorner(optBtn, 5)
        Theme.Register(optBtn, "TextColor3", "text")

        optBtn.MouseEnter:Connect(function()
            optBtn.BackgroundTransparency = 0.2
        end)
        optBtn.MouseLeave:Connect(function()
            optBtn.BackgroundTransparency = 1
        end)
        optBtn.MouseButton1Click:Connect(function()
            setSelected(opt)
        end)
    end

    dropBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        listHolder.Visible = isOpen
        tween(arrow, 0.18, { Rotation = isOpen and 180 or 0 })
    end)

    return {
        get = function()
            return selected
        end,
        set = setSelected
    }
end

function Components.CreateSearchBar(parent, Theme, placeholder, callback)
    local frame = Instance.new("Frame")
    frame.Name = "KuroSearchBar"
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.BorderSizePixel = 0
    frame.Parent = parent

    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")
    createCorner(frame, 9)
    createStroke(frame, Theme, 0.4)

    local icon = Instance.new("ImageLabel")
    icon.Name = "SearchIcon"
    icon.AnchorPoint = Vector2.new(0, 0.5)
    icon.Size = UDim2.fromOffset(15, 15)
    icon.Position = UDim2.new(0, 12, 0.5, 0)
    icon.BackgroundTransparency = 1
    icon.Image = "rbxassetid://10734943674"
    icon.ImageColor3 = Theme.Current.textMuted
    icon.ScaleType = Enum.ScaleType.Fit
    icon.Parent = frame

    Theme.Register(icon, "ImageColor3", "textMuted")

    local box = Instance.new("TextBox")
    box.Name = "SearchInput"
    box.Size = UDim2.new(1, -46, 1, 0)
    box.Position = UDim2.fromOffset(36, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder or "Search..."
    box.Text = ""
    box.TextColor3 = Theme.Current.text
    box.PlaceholderColor3 = Theme.Current.textMuted
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextXAlignment = Enum.TextXAlignment.Left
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

function Components.CreateTextbox(parent, Theme, titleText, descText, placeholder, initial, callback)
    local card = Instance.new("Frame")
    card.Name = "KuroTextboxCard"
    card.Size = UDim2.new(1, 0, 0, 80)
    card.BackgroundColor3 = Theme.Current.surfaceAlt
    card.BorderSizePixel = 0
    card.Parent = parent

    Theme.Register(card, "BackgroundColor3", "surfaceAlt")
    createCorner(card, 9)
    createStroke(card, Theme, 0.55)

    local title = createLabel(
        card,
        Theme,
        titleText,
        UDim2.new(1, -24, 0, 18),
        UDim2.fromOffset(12, 7),
        Theme.Current.text,
        12,
        Enum.Font.GothamSemibold
    )
    Theme.Register(title, "TextColor3", "text")

    local description = createLabel(
        card,
        Theme,
        descText,
        UDim2.new(1, -24, 0, 14),
        UDim2.fromOffset(12, 25),
        Theme.Current.textMuted,
        10
    )
    Theme.Register(description, "TextColor3", "textMuted")

    local box = Instance.new("TextBox")
    box.Name = "KuroInput"
    box.Size = UDim2.new(1, -24, 0, 26)
    box.Position = UDim2.fromOffset(12, 46)
    box.BackgroundColor3 = Theme.Current.bg
    box.BorderSizePixel = 0
    box.PlaceholderText = placeholder or ""
    box.Text = tostring(initial or "")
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

    box.FocusLost:Connect(function(enterPressed)
        if callback then
            callback(box.Text, enterPressed)
        end
    end)

    return box
end

function Components.CreateThemeCard(parent, Theme, themeName, currentThemeName, applyFunc, themeType)
    themeType = themeType or "regular"

    local themeData
    if themeType == "event" then
        themeData = Theme.EventList and Theme.EventList[themeName]
    else
        themeData = Theme.List and Theme.List[themeName]
    end

    if not themeData then
        warn("[KuroComponents] Unknown theme:", themeName)
        return nil
    end

    local isActive = themeName == currentThemeName

    local btn = Instance.new("TextButton")
    btn.Name = (themeType == "event" and "EventTheme_" or "Theme_") .. themeName
    btn.Size = UDim2.fromOffset(90, 86)
    btn.BackgroundColor3 = themeData.surfaceAlt
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.ClipsDescendants = true
    btn.Parent = parent
    createCorner(btn, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = isActive and themeData.accent or themeData.border
    stroke.Thickness = isActive and 2 or 1
    stroke.Transparency = isActive and 0 or 0.4
    stroke.Parent = btn

    local preview = Instance.new("Frame")
    preview.Name = "Preview"
    preview.Size = UDim2.new(1, -12, 0, 38)
    preview.Position = UDim2.fromOffset(6, 6)
    preview.BackgroundColor3 = themeData.surface
    preview.BorderSizePixel = 0
    preview.ClipsDescendants = true
    preview.Parent = btn
    createCorner(preview, 5)

    local line1 = Instance.new("Frame")
    line1.Size = UDim2.new(0.4, 0, 0, 4)
    line1.Position = UDim2.fromOffset(5, 5)
    line1.BackgroundColor3 = themeData.accent
    line1.BorderSizePixel = 0
    line1.Parent = preview
    createCorner(line1, 5)

    local line2 = Instance.new("Frame")
    line2.Size = UDim2.new(0.7, 0, 0, 4)
    line2.Position = UDim2.fromOffset(5, 14)
    line2.BackgroundColor3 = themeData.text
    line2.BorderSizePixel = 0
    line2.Parent = preview
    createCorner(line2, 5)

    local line3 = Instance.new("Frame")
    line3.Size = UDim2.new(0.5, 0, 0, 4)
    line3.Position = UDim2.fromOffset(5, 23)
    line3.BackgroundColor3 = themeData.textMuted
    line3.BorderSizePixel = 0
    line3.Parent = preview
    createCorner(line3, 5)

    local symbolMap = {
        Midnight = "★",
        Obsidian = "◆",
        Ember = "✦",
        Forest = "❦",
        Crimson = "♦",
        Ocean = "○",
        Lavender = "✿",
        Valentine = "♥",
        Summer = "☀",
        Halloween = "☾",
        Christmas = "❄",
        NewYear = "✺",
        Anniversary = "✧"
    }

    local symbol = symbolMap[themeName] or "●"

    local symbolLbl = Instance.new("TextLabel")
    symbolLbl.Size = UDim2.fromOffset(18, 18)
    symbolLbl.Position = UDim2.new(1, -22, 0, 4)
    symbolLbl.BackgroundTransparency = 1
    symbolLbl.Text = symbol
    symbolLbl.TextColor3 = themeData.accent
    symbolLbl.Font = Enum.Font.GothamBold
    symbolLbl.TextSize = 14
    symbolLbl.Parent = preview

    local label = createLabel(
        btn,
        Theme,
        themeName,
        UDim2.new(1, -12, 0, 18),
        UDim2.new(0, 6, 1, -22),
        themeData.text,
        10,
        Enum.Font.GothamSemibold
    )
    label.TextTruncate = Enum.TextTruncate.AtEnd

    local check = Instance.new("TextLabel")
    check.Name = "SelectedIndicator"
    check.Size = UDim2.fromOffset(15, 15)
    check.Position = UDim2.new(1, -19, 1, -19)
    check.BackgroundTransparency = 1
    check.Text = "✓"
    check.TextColor3 = themeData.accent
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    check.Visible = isActive
    check.Parent = btn

    if isActive then
        local pulseState = { running = true }
        task.spawn(function()
            while pulseState.running and btn.Parent do
                local tween1 = TweenService:Create(
                    stroke,
                    TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Transparency = 0, Thickness = 2.5 }
                )
                tween1:Play()
                tween1.Completed:Wait()
                if not pulseState.running or not btn.Parent then break end
                local tween2 = TweenService:Create(
                    stroke,
                    TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Transparency = 0.3, Thickness = 1.5 }
                )
                tween2:Play()
                tween2.Completed:Wait()
            end
        end)
        btn.Destroying:Connect(function()
            pulseState.running = false
        end)
    end

    local shimmerState = { running = true }
    task.spawn(function()
        while shimmerState.running and preview.Parent do
            local shimmer = Instance.new("Frame")
            shimmer.Size = UDim2.new(0, 30, 1, 0)
            shimmer.Position = UDim2.new(-0.3, 0, 0, 0)
            shimmer.BackgroundColor3 = Color3.new(1, 1, 1)
            shimmer.BackgroundTransparency = 0.85
            shimmer.BorderSizePixel = 0
            shimmer.ZIndex = 10
            shimmer.Parent = preview

            local grad = Instance.new("UIGradient")
            grad.Transparency = NumberSequence.new{
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.3),
                NumberSequenceKeypoint.new(1, 1)
            }
            grad.Rotation = 20
            grad.Parent = shimmer

            local tw = TweenService:Create(
                shimmer,
                TweenInfo.new(1.5, Enum.EasingStyle.Linear),
                { Position = UDim2.new(1.2, 0, 0, 0) }
            )
            tw:Play()
            tw.Completed:Wait()
            shimmer:Destroy()
            task.wait(4)
        end
    end)
    btn.Destroying:Connect(function()
        shimmerState.running = false
    end)

    local cardState = {
        button = btn,
        stroke = stroke,
        check = check,
        theme = themeData
    }

    if isActive then
        activeThemeCard = cardState
    end

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = themeData.surface
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {
            Color = themeData.accent,
            Thickness = 2
        }):Play()
        TweenService:Create(symbolLbl, TweenInfo.new(0.15), {
            TextSize = 18
        }):Play()
    end)

    btn.MouseLeave:Connect(function()
        if activeThemeCard ~= cardState then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = themeData.surfaceAlt
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.15), {
                Color = themeData.border,
                Thickness = 1
            }):Play()
        end
        TweenService:Create(symbolLbl, TweenInfo.new(0.15), {
            TextSize = 14
        }):Play()
    end)

    btn.MouseButton1Click:Connect(function()
        if applyFunc then
            local success, err = pcall(applyFunc, themeName)
            if not success then
                warn("[KuroComponents] Theme apply failed:", err)
                return
            end
        end

        if activeThemeCard then
            activeThemeCard.check.Visible = false
            activeThemeCard.stroke.Color = activeThemeCard.theme.border
            activeThemeCard.stroke.Thickness = 1
            activeThemeCard.stroke.Transparency = 0.4
        end

        check.Visible = true
        stroke.Color = themeData.accent
        stroke.Thickness = 2
        stroke.Transparency = 0

        activeThemeCard = cardState
    end)

    return btn
end

function Components.CreateSlider(parent, Theme, titleText, descText, min, max, step, initial, callback)
    local UserInputService = game:GetService("UserInputService")
    local inSection = parent and parent.Name == "SectionBox"
    addDividerIfNeeded(parent, Theme)

    step = step or 1
    local currentVal = math.clamp(initial or min, min, max)
    local dragging = false

    local row = Instance.new("Frame")
    row.Name = "KuroSliderRow"
    row.Size = UDim2.new(1, 0, 0, 50)
    row.BackgroundColor3 = Theme.Current.surfaceAlt
    row.BackgroundTransparency = inSection and 1 or 0
    row.BorderSizePixel = 0
    row.Parent = parent

    if not inSection then
        Theme.Register(row, "BackgroundColor3", "surfaceAlt")
        createCorner(row, 9)
        createStroke(row, Theme, 0.55)
    end

    local title = createLabel(
        row,
        Theme,
        titleText,
        UDim2.new(1, -70, 0, 24),
        UDim2.fromOffset(12, 4),
        Theme.Current.text,
        11,
        Enum.Font.GothamSemibold
    )
    Theme.Register(title, "TextColor3", "text")
    attachInfoTooltip(row, title, Theme, descText)

    local valLabel = createLabel(
        row,
        Theme,
        tostring(currentVal),
        UDim2.fromOffset(45, 24),
        UDim2.new(1, -57, 0, 4),
        Theme.Current.accent,
        11,
        Enum.Font.GothamBold
    )
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    Theme.Register(valLabel, "TextColor3", "accent")

    local track = Instance.new("TextButton")
    track.Name = "SliderTrack"
    track.Size = UDim2.new(1, -24, 0, 5)
    track.Position = UDim2.fromOffset(12, 35)
    track.BackgroundColor3 = Theme.Current.bg
    track.BorderSizePixel = 0
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = row
    createCorner(track, 5)
    Theme.Register(track, "BackgroundColor3", "bg")

    local fill = Instance.new("Frame")
    fill.Name = "SliderFill"
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Current.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    createCorner(fill, 5)
    Theme.Register(fill, "BackgroundColor3", "accent")

    local knob = Instance.new("Frame")
    knob.Name = "SliderKnob"
    knob.Size = UDim2.fromOffset(12, 12)
    knob.Position = UDim2.new(0, -6, 0.5, -6)
    knob.BackgroundColor3 = Color3.fromRGB(245, 246, 250)
    knob.BorderSizePixel = 0
    knob.Parent = track
    createCorner(knob, 12)

    local function setValue(val)
        val = math.clamp(val, min, max)
        local snapped = math.floor((val - min) / step + 0.5) * step + min
        snapped = math.clamp(snapped, min, max)
        local decimals = step < 1 and 1 or 0
        currentVal = tonumber(string.format("%." .. decimals .. "f", snapped))

        local ratio = (currentVal - min) / (max - min)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        knob.Position = UDim2.new(ratio, -6, 0.5, -6)
        valLabel.Text = tostring(currentVal)

        if callback then
            callback(currentVal)
        end
    end

    local function updateFromInput(inputX)
        local ratio = math.clamp((inputX - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        setValue(min + ratio * (max - min))
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    setValue(currentVal)
    return { get = function() return currentVal end, set = setValue }
end

function Components.CreateButton(parent, Theme, titleText, descText, actionText, callback, iconId)
    local inSection = parent and parent.Name == "SectionBox"
    addDividerIfNeeded(parent, Theme)

    local row = Instance.new("TextButton")
    row.Name = "KuroButtonRow"
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = inSection and Theme.Current.accent or Theme.Current.surfaceAlt
    row.BackgroundTransparency = inSection and 1 or 0
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent

    if not inSection then
        Theme.Register(row, "BackgroundColor3", "surfaceAlt")
        createCorner(row, 9)
        createStroke(row, Theme, 0.55)
    else
        Theme.Register(row, "BackgroundColor3", "accent")
    end

    local contentLeft = 12
    if iconId then
        local iconLbl = Instance.new("ImageLabel")
        iconLbl.Name = "BtnIcon"
        iconLbl.Size = UDim2.fromOffset(14, 14)
        iconLbl.Position = UDim2.new(0, 12, 0.5, -7)
        iconLbl.BackgroundTransparency = 1
        iconLbl.Image = iconId
        iconLbl.ImageColor3 = Theme.Current.accent
        iconLbl.ScaleType = Enum.ScaleType.Fit
        iconLbl.Parent = row
        Theme.Register(iconLbl, "ImageColor3", "accent")
        contentLeft = 32
    end

    local title = createLabel(
        row,
        Theme,
        titleText,
        UDim2.new(1, -(contentLeft + 38), 1, 0),
        UDim2.fromOffset(contentLeft, 0),
        Theme.Current.text,
        11,
        Enum.Font.GothamSemibold
    )
    title.TextTruncate = Enum.TextTruncate.AtEnd
    Theme.Register(title, "TextColor3", "text")

    local hint = createLabel(
        row,
        Theme,
        ">",
        UDim2.fromOffset(32, 36),
        UDim2.new(1, -38, 0, 0),
        Theme.Current.accent,
        14,
        Enum.Font.GothamBold
    )
    hint.TextXAlignment = Enum.TextXAlignment.Right
    hint.TextTransparency = 0.15
    Theme.Register(hint, "TextColor3", "accent")

    local originalPos = title.Position
    local hoverTween = nil

    row.MouseEnter:Connect(function()
        if hoverTween then hoverTween:Cancel() end
        hoverTween = TweenService:Create(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
            BackgroundTransparency = inSection and 0.92 or 0.15
        })
        hoverTween:Play()
        TweenService:Create(hint, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
        TweenService:Create(title, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
            Position = originalPos + UDim2.fromOffset(4, 0)
        }):Play()
    end)

    row.MouseLeave:Connect(function()
        if hoverTween then hoverTween:Cancel() end
        hoverTween = TweenService:Create(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
            BackgroundTransparency = inSection and 1 or 0
        })
        hoverTween:Play()
        TweenService:Create(hint, TweenInfo.new(0.15), { TextTransparency = 0.15 }):Play()
        TweenService:Create(title, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
            Position = originalPos
        }):Play()
    end)

    local busy = false
    row.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true

        TweenService:Create(row, TweenInfo.new(0.08), {
            BackgroundTransparency = inSection and 0.84 or 0.3
        }):Play()
        TweenService:Create(title, TweenInfo.new(0.08), {
            Position = originalPos + UDim2.fromOffset(2, 0)
        }):Play()

        task.delay(0.1, function()
            TweenService:Create(row, TweenInfo.new(0.14), {
                BackgroundTransparency = inSection and 0.92 or 0
            }):Play()
            TweenService:Create(title, TweenInfo.new(0.14), {
                Position = originalPos
            }):Play()
        end)

        if callback then
            callback()
        end

        task.delay(0.6, function()
            busy = false
        end)
    end)

    return row
end

return Components
