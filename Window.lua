local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")

local Window = {}

local WINDOW_SIZE = UDim2.fromOffset(620, 365)
local PILL_SIZE = UDim2.fromOffset(178, 36)
local CARD_SIZE = UDim2.fromOffset(325, 194)
local CARD_EXPANDED_SIZE = UDim2.fromOffset(325, 320)

local function tween(obj, time, props, style)
    local animation = TweenService:Create(
        obj,
        TweenInfo.new(
            time,
            style or Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        props
    )
    animation:Play()
    return animation
end

local function createCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

local function getSeaLabel()
    local seaMap = {
        [2753915549] = "First Sea",
        [4442272183] = "Second Sea",
        [7449423635] = "Third Sea",
        [85211729168715] = "Third Sea"
    }
    return seaMap[game.PlaceId] or "Blox Fruits"
end

local function formatDuration(seconds)
    local mins = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    if mins >= 60 then
        local hrs = math.floor(mins / 60)
        mins = mins % 60
        return string.format("%dh %dm", hrs, mins)
    end
    return string.format("%dm %ds", mins, secs)
end

function Window.Create(Theme, Components)
    local self = {
        Tabs = {},
        CurrentTab = nil,
        IsMinimized = false,
        IsResized = false
    }

    local connections = {}
    local transitioning = false
    local destroyed = false
    local sessionStart = os.clock()
    local activeScripts = {}

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end

    local lp = Players.LocalPlayer
    local displayName = lp and lp.DisplayName or "Player"
    local userId = lp and lp.UserId or 1

    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroHubUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local parentOk = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)

    if not parentOk or not gui.Parent then
        if lp then
            gui.Parent = lp:WaitForChild("PlayerGui")
        end
    end

    connect(gui.Destroying, function()
        destroyed = true
        for _, connection in ipairs(connections) do
            if connection.Connected then
                connection:Disconnect()
            end
        end
        table.clear(connections)
    end)

    local ghostBox = Instance.new("Frame")
    ghostBox.Name = "DragGhostPreview"
    ghostBox.AnchorPoint = Vector2.new(0.5, 0.5)
    ghostBox.Position = UDim2.fromScale(0.5, 0.5)
    ghostBox.Size = WINDOW_SIZE
    ghostBox.BackgroundColor3 = Theme.Current.accent
    ghostBox.BackgroundTransparency = 0.88
    ghostBox.BorderSizePixel = 0
    ghostBox.Visible = false
    ghostBox.ZIndex = 25
    ghostBox.Parent = gui
    createCorner(ghostBox, 12)
    Theme.Register(ghostBox, "BackgroundColor3", "accent")

    local ghostStroke = Instance.new("UIStroke")
    ghostStroke.Color = Theme.Current.accent
    ghostStroke.Thickness = 2
    ghostStroke.Transparency = 0.15
    ghostStroke.Parent = ghostBox
    Theme.Register(ghostStroke, "Color", "accent")

    local ghostLabel = Instance.new("TextLabel")
    ghostLabel.Size = UDim2.fromScale(1, 1)
    ghostLabel.BackgroundTransparency = 1
    ghostLabel.Text = "Lepas untuk memindahkan menu ke area ini"
    ghostLabel.TextColor3 = Theme.Current.text
    ghostLabel.Font = Enum.Font.GothamBold
    ghostLabel.TextSize = 13
    ghostLabel.ZIndex = 26
    ghostLabel.Parent = ghostBox
    Theme.Register(ghostLabel, "TextColor3", "text")

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = WINDOW_SIZE
    main.BackgroundColor3 = Theme.Current.bg
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    main.Visible = true
    main.ZIndex = 2
    main.Parent = gui
    self.Main = main

    Theme.Register(main, "BackgroundColor3", "bg")
    createCorner(main, 12)

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Theme.Current.accent
    mainStroke.Thickness = 1.5
    mainStroke.Transparency = 0.35
    mainStroke.Parent = main
    Theme.Register(mainStroke, "Color", "accent")

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.Current.surface
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = main
    Theme.Register(header, "BackgroundColor3", "surface")
    createCorner(header, 12)

    local headerFix = Instance.new("Frame")
    headerFix.Size = UDim2.new(1, 0, 0, 12)
    headerFix.Position = UDim2.new(0, 0, 1, -12)
    headerFix.BackgroundColor3 = Theme.Current.surface
    headerFix.BorderSizePixel = 0
    headerFix.Parent = header
    Theme.Register(headerFix, "BackgroundColor3", "surface")

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -150, 1, 0)
    title.Position = UDim2.fromOffset(15, 0)
    title.BackgroundTransparency = 1
    title.Text = "KuroHub | Blox Fruit"
    title.TextColor3 = Theme.Current.text
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header
    Theme.Register(title, "TextColor3", "text")

    local function CreateHeaderBtn(iconId, customColor, positionX)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(25, 25)
        btn.Position = UDim2.new(1, positionX, 0.5, -12)
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = header

        Theme.Register(btn, "BackgroundColor3", "surfaceAlt")
        createCorner(btn, 6)

        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.Size = UDim2.fromOffset(14, 14)
        icon.BackgroundTransparency = 1
        icon.Image = iconId
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ImageColor3 = customColor or Theme.Current.text
        icon.Parent = btn

        if not customColor then
            Theme.Register(icon, "ImageColor3", "text")
        end

        connect(btn.MouseEnter, function()
            local activeColor = customColor or Theme.Current.text
            tween(btn, 0.12, { BackgroundColor3 = activeColor })
            tween(icon, 0.12, { ImageColor3 = Theme.Current.bg })
        end)

        connect(btn.MouseLeave, function()
            tween(btn, 0.12, { BackgroundColor3 = Theme.Current.surfaceAlt })
            tween(icon, 0.12, { ImageColor3 = customColor or Theme.Current.text })
        end)

        return btn
    end

    local searchBtn = CreateHeaderBtn("rbxassetid://10734943674", nil, -130)
    local settingsBtn = CreateHeaderBtn("rbxassetid://10734950309", nil, -100)
    local resizeBtn = CreateHeaderBtn("rbxassetid://10734896206", nil, -70)
    local closeBtn = CreateHeaderBtn("rbxassetid://10747384394", Color3.fromRGB(255, 85, 95), -40)

    local searchActive = false
    local searchBox = Instance.new("TextBox")
    searchBox.Name = "SearchBox"
    searchBox.Size = UDim2.fromOffset(160, 24)
    searchBox.Position = UDim2.new(1, -300, 0.5, -12)
    searchBox.BackgroundColor3 = Theme.Current.surfaceAlt
    searchBox.BorderSizePixel = 0
    searchBox.Text = ""
    searchBox.PlaceholderText = "Search feature..."
    searchBox.PlaceholderColor3 = Theme.Current.textMuted
    searchBox.TextColor3 = Theme.Current.text
    searchBox.Font = Enum.Font.Gotham
    searchBox.TextSize = 10
    searchBox.ClearTextOnFocus = false
    searchBox.Visible = false
    searchBox.Parent = header
    createCorner(searchBox, 6)

    connect(searchBtn.MouseButton1Click, function()
        searchActive = not searchActive
        searchBox.Visible = searchActive
        if searchActive then
            searchBox:CaptureFocus()
        else
            searchBox.Text = ""
        end
    end)

    local function filterFeatures(query)
        if query == "" then
            for _, tab in ipairs(self.Tabs) do
                for _, child in ipairs(tab.Scroll:GetChildren()) do
                    if child:IsA("GuiObject") then
                        child.Visible = true
                    end
                end
            end
            return
        end
        local q = query:lower()
        for _, tab in ipairs(self.Tabs) do
            local tabMatch = tab.Name:lower():find(q, 1, true) ~= nil
            for _, child in ipairs(tab.Scroll:GetChildren()) do
                if child:IsA("GuiObject") then
                    local match = tabMatch
                    if not match then
                        for _, d in ipairs(child:GetDescendants()) do
                            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                                local txt = (d.Text or d.PlaceholderText or ""):lower()
                                if txt:find(q, 1, true) then
                                    match = true
                                    break
                                end
                            end
                        end
                    end
                    child.Visible = match
                end
            end
        end
    end

    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        filterFeatures(searchBox.Text)
    end)

    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, -20, 0, 35)
    tabBar.Position = UDim2.fromOffset(10, 45)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = main

    local tabScroll = Instance.new("ScrollingFrame")
    tabScroll.Name = "TabScroll"
    tabScroll.Size = UDim2.fromScale(1, 1)
    tabScroll.BackgroundTransparency = 1
    tabScroll.BorderSizePixel = 0
    tabScroll.ScrollBarThickness = 0
    tabScroll.ScrollingDirection = Enum.ScrollingDirection.X
    tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabScroll.Parent = tabBar

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabScroll

    local contentArea = Instance.new("Frame")
    contentArea.Name = "ContentArea"
    contentArea.Size = UDim2.new(1, -20, 1, -95)
    contentArea.Position = UDim2.fromOffset(10, 85)
    contentArea.BackgroundColor3 = Theme.Current.surface
    contentArea.BorderSizePixel = 0
    contentArea.ClipsDescendants = true
    contentArea.Parent = main
    Theme.Register(contentArea, "BackgroundColor3", "surface")
    createCorner(contentArea, 9)

    local dismissBackdrop = Instance.new("TextButton")
    dismissBackdrop.Name = "IslandDismissBackdrop"
    dismissBackdrop.Size = UDim2.fromScale(1, 1)
    dismissBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
    dismissBackdrop.BackgroundTransparency = 0.72
    dismissBackdrop.BorderSizePixel = 0
    dismissBackdrop.Text = ""
    dismissBackdrop.AutoButtonColor = false
    dismissBackdrop.Visible = false
    dismissBackdrop.ZIndex = 14
    dismissBackdrop.Parent = gui

    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.Position = UDim2.new(0.5, 0, 0, 8)
    island.Size = PILL_SIZE
    island.BackgroundColor3 = Color3.fromRGB(9, 10, 14)
    island.BorderSizePixel = 0
    island.ClipsDescendants = true
    island.Active = true
    island.Visible = false
    island.ZIndex = 15
    island.Parent = gui

    local islandCorner = createCorner(island, 22)

    local islandStroke = Instance.new("UIStroke")
    islandStroke.Color = Theme.Current.accent
    islandStroke.Thickness = 1.2
    islandStroke.Transparency = 0.25
    islandStroke.Parent = island
    Theme.Register(islandStroke, "Color", "accent")

    local pillView = Instance.new("Frame")
    pillView.Name = "PillView"
    pillView.Size = UDim2.fromScale(1, 1)
    pillView.BackgroundTransparency = 1
    pillView.ZIndex = 16
    pillView.Parent = island

    local pillAvatar = Instance.new("ImageLabel")
    pillAvatar.Size = UDim2.fromOffset(22, 22)
    pillAvatar.Position = UDim2.new(0, 8, 0.5, -11)
    pillAvatar.BackgroundColor3 = Theme.Current.surfaceAlt
    pillAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
    pillAvatar.ZIndex = 17
    pillAvatar.Parent = pillView
    createCorner(pillAvatar, 11)

    local pillName = Instance.new("TextLabel")
    pillName.Size = UDim2.new(1, -86, 1, 0)
    pillName.Position = UDim2.fromOffset(36, 0)
    pillName.BackgroundTransparency = 1
    pillName.Text = displayName
    pillName.TextColor3 = Color3.fromRGB(240, 242, 248)
    pillName.Font = Enum.Font.GothamBold
    pillName.TextSize = 11
    pillName.TextXAlignment = Enum.TextXAlignment.Left
    pillName.TextTruncate = Enum.TextTruncate.AtEnd
    pillName.ZIndex = 17
    pillName.Parent = pillView

    local eqHolder = Instance.new("Frame")
    eqHolder.Size = UDim2.fromOffset(22, 14)
    eqHolder.Position = UDim2.new(1, -46, 0.5, -7)
    eqHolder.BackgroundTransparency = 1
    eqHolder.ZIndex = 17
    eqHolder.Parent = pillView

    local eqBars = {}
    for i = 1, 4 do
        local bar = Instance.new("Frame")
        bar.Size = UDim2.fromOffset(3, 6)
        bar.AnchorPoint = Vector2.new(0, 0.5)
        bar.Position = UDim2.new(0, (i - 1) * 5, 0.5, 0)
        bar.BackgroundColor3 = Theme.Current.accent
        bar.BorderSizePixel = 0
        bar.ZIndex = 18
        bar.Parent = eqHolder
        createCorner(bar, 2)
        Theme.Register(bar, "BackgroundColor3", "accent")
        table.insert(eqBars, bar)
    end

    local pillCount = Instance.new("TextLabel")
    pillCount.Size = UDim2.fromOffset(20, 20)
    pillCount.Position = UDim2.new(1, -23, 0.5, -10)
    pillCount.BackgroundTransparency = 1
    pillCount.Text = "0"
    pillCount.TextColor3 = Theme.Current.accent
    pillCount.Font = Enum.Font.GothamBold
    pillCount.TextSize = 11
    pillCount.ZIndex = 17
    pillCount.Parent = pillView
    Theme.Register(pillCount, "TextColor3", "accent")

    local cardView = Instance.new("Frame")
    cardView.Name = "CardView"
    cardView.Size = UDim2.fromScale(1, 1)
    cardView.BackgroundTransparency = 1
    cardView.Visible = false
    cardView.ZIndex = 16
    cardView.Parent = island

    local cardPad = Instance.new("UIPadding")
    cardPad.PaddingTop = UDim.new(0, 12)
    cardPad.PaddingBottom = UDim.new(0, 10)
    cardPad.PaddingLeft = UDim.new(0, 14)
    cardPad.PaddingRight = UDim.new(0, 14)
    cardPad.Parent = cardView

    local cardAvatar = Instance.new("ImageLabel")
    cardAvatar.Size = UDim2.fromOffset(38, 38)
    cardAvatar.Position = UDim2.fromOffset(0, 0)
    cardAvatar.BackgroundColor3 = Theme.Current.surfaceAlt
    cardAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
    cardAvatar.ZIndex = 17
    cardAvatar.Parent = cardView
    createCorner(cardAvatar, 9)

    local cardName = Instance.new("TextLabel")
    cardName.Size = UDim2.new(1, -115, 0, 18)
    cardName.Position = UDim2.fromOffset(48, 2)
    cardName.BackgroundTransparency = 1
    cardName.Text = displayName
    cardName.TextColor3 = Color3.fromRGB(245, 247, 252)
    cardName.Font = Enum.Font.GothamBold
    cardName.TextSize = 13
    cardName.TextXAlignment = Enum.TextXAlignment.Left
    cardName.TextTruncate = Enum.TextTruncate.AtEnd
    cardName.ZIndex = 17
    cardName.Parent = cardView

    local cardSub = Instance.new("TextLabel")
    cardSub.Size = UDim2.new(1, -115, 0, 15)
    cardSub.Position = UDim2.fromOffset(48, 21)
    cardSub.BackgroundTransparency = 1
    cardSub.Text = "Blox Fruits | " .. getSeaLabel()
    cardSub.TextColor3 = Color3.fromRGB(145, 150, 165)
    cardSub.Font = Enum.Font.Gotham
    cardSub.TextSize = 10
    cardSub.TextXAlignment = Enum.TextXAlignment.Left
    cardSub.ZIndex = 17
    cardSub.Parent = cardView

    local sessionVal = Instance.new("TextLabel")
    sessionVal.Size = UDim2.fromOffset(65, 18)
    sessionVal.Position = UDim2.new(1, -65, 0, 2)
    sessionVal.BackgroundTransparency = 1
    sessionVal.Text = "0m 0s"
    sessionVal.TextColor3 = Color3.fromRGB(245, 247, 252)
    sessionVal.Font = Enum.Font.GothamBold
    sessionVal.TextSize = 12
    sessionVal.TextXAlignment = Enum.TextXAlignment.Right
    sessionVal.ZIndex = 17
    sessionVal.Parent = cardView

    local sessionSub = Instance.new("TextLabel")
    sessionSub.Size = UDim2.fromOffset(65, 14)
    sessionSub.Position = UDim2.new(1, -65, 0, 21)
    sessionSub.BackgroundTransparency = 1
    sessionSub.Text = "session"
    sessionSub.TextColor3 = Color3.fromRGB(130, 135, 150)
    sessionSub.Font = Enum.Font.Gotham
    sessionSub.TextSize = 9
    sessionSub.TextXAlignment = Enum.TextXAlignment.Right
    sessionSub.ZIndex = 17
    sessionSub.Parent = cardView

    local function createGauge(posX, unitText, tagText)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0.5, -6, 0, 32)
        box.Position = UDim2.new(posX, posX > 0 and 6 or 0, 0, 48)
        box.BackgroundTransparency = 1
        box.ZIndex = 17
        box.Parent = cardView

        local numLbl = Instance.new("TextLabel")
        numLbl.Size = UDim2.fromOffset(65, 20)
        numLbl.BackgroundTransparency = 1
        numLbl.Text = "60 " .. unitText
        numLbl.TextColor3 = Color3.fromRGB(245, 247, 252)
        numLbl.Font = Enum.Font.GothamBold
        numLbl.TextSize = 14
        numLbl.TextXAlignment = Enum.TextXAlignment.Left
        numLbl.ZIndex = 18
        numLbl.Parent = box

        local tagLbl = Instance.new("TextLabel")
        tagLbl.Size = UDim2.fromOffset(68, 20)
        tagLbl.Position = UDim2.new(1, -68, 0, 0)
        tagLbl.BackgroundTransparency = 1
        tagLbl.Text = tagText
        tagLbl.TextColor3 = Color3.fromRGB(130, 135, 150)
        tagLbl.Font = Enum.Font.GothamBold
        tagLbl.TextSize = 8
        tagLbl.TextXAlignment = Enum.TextXAlignment.Right
        tagLbl.ZIndex = 18
        tagLbl.Parent = box

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, 0, 0, 4)
        track.Position = UDim2.fromOffset(0, 24)
        track.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
        track.BorderSizePixel = 0
        track.ZIndex = 18
        track.Parent = box
        createCorner(track, 2)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0.85, 1)
        fill.BackgroundColor3 = Theme.Current.accent
        fill.BorderSizePixel = 0
        fill.ZIndex = 19
        fill.Parent = track
        createCorner(fill, 2)
        Theme.Register(fill, "BackgroundColor3", "accent")

        return numLbl, fill
    end

    local fpsLabel, fpsFill = createGauge(0, "fps", "FRAME RATE")
    local pingLabel, pingFill = createGauge(0.5, "ms", "PING")

    local chipsRow = Instance.new("Frame")
    chipsRow.Size = UDim2.new(1, 0, 0, 24)
    chipsRow.Position = UDim2.fromOffset(0, 90)
    chipsRow.BackgroundTransparency = 1
    chipsRow.ZIndex = 17
    chipsRow.Parent = cardView

    local chipLayout = Instance.new("UIListLayout")
    chipLayout.FillDirection = Enum.FillDirection.Horizontal
    chipLayout.Padding = UDim.new(0, 6)
    chipLayout.Parent = chipsRow

    local function createChip(initialText)
        local chip = Instance.new("Frame")
        chip.Size = UDim2.new(0.333, -4, 1, 0)
        chip.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
        chip.BorderSizePixel = 0
        chip.ZIndex = 18
        chip.Parent = chipsRow
        createCorner(chip, 12)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Text = initialText
        lbl.TextColor3 = Color3.fromRGB(215, 220, 232)
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 10
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 19
        lbl.Parent = chip
        return lbl
    end

    local chipPlayers = createChip("Players 1/12")
    local chipRunning = createChip("Running 0")
    local chipTab = createChip("Tab Home")

    local runningSummary = Instance.new("TextButton")
    runningSummary.Size = UDim2.new(1, 0, 0, 18)
    runningSummary.Position = UDim2.fromOffset(0, 122)
    runningSummary.BackgroundTransparency = 1
    runningSummary.Text = "Running: None"
    runningSummary.TextColor3 = Color3.fromRGB(200, 205, 220)
    runningSummary.Font = Enum.Font.GothamMedium
    runningSummary.TextSize = 10
    runningSummary.TextXAlignment = Enum.TextXAlignment.Left
    runningSummary.TextTruncate = Enum.TextTruncate.AtEnd
    runningSummary.AutoButtonColor = false
    runningSummary.ZIndex = 17
    runningSummary.Parent = cardView

    local scriptListPanel = Instance.new("ScrollingFrame")
    scriptListPanel.Name = "ScriptListPanel"
    scriptListPanel.Size = UDim2.new(1, 0, 0, 110)
    scriptListPanel.Position = UDim2.fromOffset(0, 144)
    scriptListPanel.BackgroundTransparency = 1
    scriptListPanel.BorderSizePixel = 0
    scriptListPanel.ScrollBarThickness = 2
    scriptListPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scriptListPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
    scriptListPanel.Visible = false
    scriptListPanel.ZIndex = 20
    scriptListPanel.Parent = cardView

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scriptListPanel

    local cardHint = Instance.new("TextLabel")
    cardHint.Size = UDim2.new(1, 0, 0, 14)
    cardHint.Position = UDim2.fromOffset(0, 178)
    cardHint.BackgroundTransparency = 1
    cardHint.Text = "Tap pill untuk buka Hub • Tap luar kartu untuk tutup"
    cardHint.TextColor3 = Color3.fromRGB(115, 120, 135)
    cardHint.Font = Enum.Font.Gotham
    cardHint.TextSize = 9
    cardHint.TextXAlignment = Enum.TextXAlignment.Left
    cardHint.ZIndex = 17
    cardHint.Parent = cardView

    local function renderScriptList()
        for _, child in ipairs(scriptListPanel:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local activeMap = _G.KuroActiveScripts or {}
        local activeNames = {}
        for name in pairs(activeMap) do
            table.insert(activeNames, name)
        end

        if #activeNames == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 24)
            empty.BackgroundTransparency = 1
            empty.Text = "Tidak ada script aktif"
            empty.TextColor3 = Color3.fromRGB(130, 135, 150)
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 10
            empty.Parent = scriptListPanel
            return
        end

        for idx, name in ipairs(activeNames) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -8, 0, 24)
            row.Position = UDim2.fromOffset(4, 0)
            row.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
            row.BorderSizePixel = 0
            row.LayoutOrder = idx
            row.Parent = scriptListPanel
            createCorner(row, 6)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -36, 1, 0)
            lbl.Position = UDim2.fromOffset(8, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = name
            lbl.TextColor3 = Color3.fromRGB(220, 225, 235)
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 10
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.Parent = row

            local offBtn = Instance.new("TextButton")
            offBtn.Size = UDim2.fromOffset(26, 18)
            offBtn.Position = UDim2.new(1, -30, 0.5, -9)
            offBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
            offBtn.Text = "X"
            offBtn.TextColor3 = Color3.new(1, 1, 1)
            offBtn.Font = Enum.Font.GothamBold
            offBtn.TextSize = 10
            offBtn.AutoButtonColor = false
            offBtn.Parent = row
            createCorner(offBtn, 4)

            offBtn.MouseButton1Click:Connect(function()
                local disableFn = activeMap[name]
                if disableFn then
                    pcall(disableFn)
                end
                task.wait(0.1)
                renderScriptList()
            end)
        end
    end

    runningSummary.MouseButton1Click:Connect(function()
        local isOpen = scriptListPanel.Visible
        scriptListPanel.Visible = not isOpen
        if not isOpen then
            renderScriptList()
            tween(island, 0.2, { Size = CARD_EXPANDED_SIZE }, Enum.EasingStyle.Back)
        else
            tween(island, 0.2, { Size = CARD_SIZE }, Enum.EasingStyle.Quint)
        end
    end)

    local function refreshActiveInfo(list)
        activeScripts = type(list) == "table" and list or {}
        local count = #activeScripts
        pillCount.Text = tostring(count)
        chipRunning.Text = "Running " .. tostring(count)

        if count == 0 then
            runningSummary.Text = "Running: None"
        else
            runningSummary.Text = "Running: " .. tostring(count) .. " script(s)"
        end

        if scriptListPanel.Visible then
            renderScriptList()
        end
    end

    function self:BindHandler(handlerMod)
        if handlerMod and handlerMod.OnActiveChanged then
            handlerMod.OnActiveChanged(refreshActiveInfo)
            refreshActiveInfo(handlerMod.ActiveList)
        end
    end

    local currentFps = 60
    connect(RunService.RenderStepped, function(dt)
        if dt > 0 then
            currentFps = math.clamp(math.floor((1 / dt) + 0.5), 1, 240)
        end
    end)

    task.spawn(function()
        local step = 0
        while not destroyed and gui.Parent do
            step = step + 1
            if island.Visible then
                for idx, bar in ipairs(eqBars) do
                    local h = #activeScripts > 0
                        and math.random(4, 13)
                        or (idx % 2 == 0 and 5 or 7)
                    tween(bar, 0.25, { Size = UDim2.fromOffset(3, h) }, Enum.EasingStyle.Sine)
                end

                if step % 2 == 0 then
                    sessionVal.Text = formatDuration(os.clock() - sessionStart)
                    fpsLabel.Text = tostring(currentFps) .. " fps"
                    fpsFill.Size = UDim2.fromScale(math.clamp(currentFps / 60, 0.1, 1), 1)

                    local pingMs = 0
                    pcall(function()
                        pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                    end)
                    pingLabel.Text = tostring(pingMs) .. " ms"
                    pingFill.Size = UDim2.fromScale(math.clamp(1 - (pingMs / 300), 0.15, 1), 1)

                    chipPlayers.Text = string.format("Players %d/%d", #Players:GetPlayers(), Players.MaxPlayers)
                    if self.CurrentTab then
                        chipTab.Text = "Tab " .. tostring(self.CurrentTab.Name)
                    end
                end
            end
            task.wait(0.28)
        end
    end)

    local isExpanded = false
    local isPressing = false
    local holdTriggered = false
    local pressToken = 0

    local function expandCard()
        if isExpanded or destroyed then
            return
        end
        isExpanded = true
        dismissBackdrop.Visible = true
        pillView.Visible = false
        cardView.Visible = true
        islandCorner.CornerRadius = UDim.new(0, 18)
        tween(island, 0.32, { Size = CARD_SIZE }, Enum.EasingStyle.Back)
    end

    local function collapseCard()
        if not isExpanded or destroyed then
            return
        end
        isExpanded = false
        dismissBackdrop.Visible = false
        cardView.Visible = false
        pillView.Visible = true
        scriptListPanel.Visible = false
        islandCorner.CornerRadius = UDim.new(0, 22)
        tween(island, 0.26, { Size = PILL_SIZE }, Enum.EasingStyle.Quint)
    end

    local function toggleMainWindow()
        if transitioning or destroyed then
            return
        end
        transitioning = true

        if main.Visible then
            self.IsMinimized = true
            local hideTween = tween(main, 0.24, {
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1
            }, Enum.EasingStyle.Back)
            hideTween.Completed:Wait()
            if not destroyed then
                main.Visible = false
                collapseCard()
                island.Visible = true
                island.Size = UDim2.fromOffset(0, 30)
                tween(island, 0.35, { Size = PILL_SIZE }, Enum.EasingStyle.Back)
            end
        else
            self.IsMinimized = false
            collapseCard()
            local hideIslandTween = tween(island, 0.18, {
                Size = UDim2.fromOffset(0, 30)
            }, Enum.EasingStyle.Quint)
            hideIslandTween.Completed:Wait()
            if not destroyed then
                island.Visible = false
                main.Visible = true
                main.Size = UDim2.fromOffset(0, 0)
                main.BackgroundTransparency = 1
                local showTween = tween(main, 0.34, {
                    Size = WINDOW_SIZE,
                    BackgroundTransparency = 0
                }, Enum.EasingStyle.Back)
                showTween.Completed:Wait()
            end
        end

        transitioning = false
    end

    connect(dismissBackdrop.MouseButton1Click, function()
        collapseCard()
    end)

    connect(island.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            isPressing = true
            holdTriggered = false
            pressToken = pressToken + 1
            local token = pressToken

            task.delay(0.35, function()
                if isPressing and pressToken == token and not destroyed then
                    holdTriggered = true
                    expandCard()
                end
            end)
        end
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if isPressing then
                isPressing = false
                if not holdTriggered then
                    if isExpanded then
                        collapseCard()
                    end
                    toggleMainWindow()
                end
            end
        end
    end)

    connect(resizeBtn.MouseButton1Click, toggleMainWindow)

    connect(closeBtn.MouseButton1Click, function()
        if gui.Parent then
            gui:Destroy()
        end
    end)

    local function SelectTab(selectedTab)
        if not selectedTab then
            return
        end

        self.CurrentTab = selectedTab
        chipTab.Text = "Tab " .. tostring(selectedTab.Name)

        for _, tab in ipairs(self.Tabs) do
            local active = tab == selectedTab
            tab.Scroll.Visible = active

            tween(tab.Button, 0.18, {
                BackgroundColor3 = active
                    and Theme.Current.accent
                    or Theme.Current.surfaceAlt
            })

            tween(tab.Label, 0.18, {
                TextColor3 = active
                    and Theme.Current.bg
                    or Theme.Current.textMuted
            })

            if tab.Icon then
                tween(tab.Icon, 0.18, {
                    ImageColor3 = active
                        and Theme.Current.bg
                        or Theme.Current.textMuted
                })
            end
        end
    end

    connect(settingsBtn.MouseButton1Click, function()
        for _, tab in ipairs(self.Tabs) do
            if tab.Name == "Settings" then
                SelectTab(tab)
                break
            end
        end
    end)

    function self:AddTab(name, iconId)
        local btn = Instance.new("TextButton")
        btn.Name = "Tab_" .. tostring(name)
        btn.Size = UDim2.fromOffset(0, 32)
        btn.AutomaticSize = Enum.AutomaticSize.X
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = tabScroll
        createCorner(btn, 7)

        local btnLayout = Instance.new("UIListLayout")
        btnLayout.FillDirection = Enum.FillDirection.Horizontal
        btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        btnLayout.Padding = UDim.new(0, 6)
        btnLayout.SortOrder = Enum.SortOrder.LayoutOrder
        btnLayout.Parent = btn

        local tabPadding = Instance.new("UIPadding")
        tabPadding.PaddingLeft = UDim.new(0, 10)
        tabPadding.PaddingRight = UDim.new(0, 11)
        tabPadding.Parent = btn

        local tabIcon = nil
        if iconId then
            tabIcon = Instance.new("ImageLabel")
            tabIcon.Name = "TabIcon"
            tabIcon.Size = UDim2.fromOffset(13, 13)
            tabIcon.BackgroundTransparency = 1
            tabIcon.Image = iconId
            tabIcon.ImageColor3 = Theme.Current.textMuted
            tabIcon.ScaleType = Enum.ScaleType.Fit
            tabIcon.LayoutOrder = 0
            tabIcon.Parent = btn
        end

        local tabLabel = Instance.new("TextLabel")
        tabLabel.Name = "TabTitle"
        tabLabel.Size = UDim2.fromOffset(0, 32)
        tabLabel.AutomaticSize = Enum.AutomaticSize.X
        tabLabel.BackgroundTransparency = 1
        tabLabel.Text = tostring(name)
        tabLabel.TextColor3 = Theme.Current.textMuted
        tabLabel.Font = Enum.Font.GothamSemibold
        tabLabel.TextSize = 11
        tabLabel.LayoutOrder = 1
        tabLabel.Parent = btn

        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "Content_" .. tostring(name)
        scroll.Size = UDim2.fromScale(1, 1)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Theme.Current.border
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.ScrollingDirection = Enum.ScrollingDirection.Y
        scroll.Visible = false
        scroll.Parent = contentArea
        Theme.Register(scroll, "ScrollBarImageColor3", "border")

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 8)
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Parent = scroll

        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 10)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.Parent = scroll

        local tabData = {
            Button = btn,
            Label = tabLabel,
            Icon = tabIcon,
            Scroll = scroll,
            Name = name
        }

        Theme.Register(btn, "BackgroundColor3", "surfaceAlt", function(_, newTheme)
            local isActive = self.CurrentTab == tabData
            btn.BackgroundColor3 = isActive and newTheme.accent or newTheme.surfaceAlt
            tabLabel.TextColor3 = isActive and newTheme.bg or newTheme.textMuted
            if tabIcon then
                tabIcon.ImageColor3 = isActive and newTheme.bg or newTheme.textMuted
            end
        end)

        table.insert(self.Tabs, tabData)

        connect(btn.MouseButton1Click, function()
            SelectTab(tabData)
        end)

        if #self.Tabs == 1 then
            SelectTab(tabData)
        end

        return scroll
    end

    local dragging = false
    local dragStart = nil
    local startPosition = nil

    connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position

            ghostBox.Size = main.Size
            ghostBox.Position = main.Position
            ghostBox.Visible = true
            main.BackgroundTransparency = 0.35
        end
    end)

    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            ghostBox.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    connect(UserInputService.InputEnded, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            ghostBox.Visible = false
            tween(main, 0.22, {
                Position = ghostBox.Position,
                BackgroundTransparency = 0
            }, Enum.EasingStyle.Quint)
        end
    end)

    return self
end

return Window