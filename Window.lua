local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Window = {}

local WINDOW_SIZE = UDim2.fromOffset(500, 350)
local ISLAND_SIZE = UDim2.fromOffset(142, 38)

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

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroHubUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local parentOk = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)

    if not parentOk or not gui.Parent then
        local lp = Players.LocalPlayer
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

    -- Main Window

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = WINDOW_SIZE
    main.BackgroundColor3 = Theme.Current.bg
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui

    Theme.Register(main, "BackgroundColor3", "bg")
    createCorner(main, 12)

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Theme.Current.accent
    mainStroke.Thickness = 1.5
    mainStroke.Transparency = 0.35
    mainStroke.Parent = main

    Theme.Register(mainStroke, "Color", "accent")

    -- Header

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.Current.surface
    header.BorderSizePixel = 0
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

    -- Header Buttons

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
            tween(btn, 0.12, {
                BackgroundColor3 = activeColor
            })
            tween(icon, 0.12, {
                ImageColor3 = Theme.Current.bg
            })
        end)

        connect(btn.MouseLeave, function()
            tween(btn, 0.12, {
                BackgroundColor3 = Theme.Current.surfaceAlt
            })
            tween(icon, 0.12, {
                ImageColor3 = customColor or Theme.Current.text
            })
        end)

        return btn
    end

    local searchBtn = CreateHeaderBtn("rbxassetid://10734943674", nil, -130)
    local settingsBtn = CreateHeaderBtn("rbxassetid://10734950309", nil, -100)
    local resizeBtn = CreateHeaderBtn("rbxassetid://10734896206", nil, -70)
    local closeBtn = CreateHeaderBtn(
        "rbxassetid://10747384394",
        Color3.fromRGB(255, 85, 95),
        -40
    )

    -- Tab Bar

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

    -- Content Area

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

    -- Dynamic Island

    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.Position = UDim2.new(0.5, 0, 0, 7)
    island.Size = ISLAND_SIZE
    island.BackgroundColor3 = Color3.fromRGB(5, 6, 9)
    island.BorderSizePixel = 0
    island.Visible = false
    island.Active = true
    island.Parent = gui
    island.ZIndex = 10

    createCorner(island, 30)

    local islandStroke = Instance.new("UIStroke")
    islandStroke.Color = Theme.Current.accent
    islandStroke.Thickness = 1
    islandStroke.Transparency = 0.3
    islandStroke.Parent = island

    Theme.Register(islandStroke, "Color", "accent")

    -- Island Status Indicator

    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.fromOffset(7, 7)
    indicator.Position = UDim2.fromOffset(14, 15)
    indicator.BackgroundColor3 = Theme.Current.accent
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 11
    indicator.Parent = island

    createCorner(indicator, 10)

    Theme.Register(indicator, "BackgroundColor3", "accent")

    local indicatorGlow = Instance.new("UIStroke")
    indicatorGlow.Color = Theme.Current.accent
    indicatorGlow.Thickness = 2
    indicatorGlow.Transparency = 0.45
    indicatorGlow.Parent = indicator

    Theme.Register(indicatorGlow, "Color", "accent")

    local islandText = Instance.new("TextLabel")
    islandText.Name = "IslandText"
    islandText.Size = UDim2.new(1, -48, 1, 0)
    islandText.Position = UDim2.fromOffset(29, 0)
    islandText.BackgroundTransparency = 1
    islandText.Text = "KuroHub"
    islandText.TextColor3 = Color3.fromRGB(235, 237, 245)
    islandText.Font = Enum.Font.GothamSemibold
    islandText.TextSize = 11
    islandText.TextXAlignment = Enum.TextXAlignment.Left
    islandText.ZIndex = 11
    islandText.Parent = island

    local islandStatus = Instance.new("TextLabel")
    islandStatus.Name = "IslandStatus"
    islandStatus.Size = UDim2.fromOffset(30, 20)
    islandStatus.Position = UDim2.new(1, -36, 0.5, -10)
    islandStatus.BackgroundTransparency = 1
    islandStatus.Text = "LIVE"
    islandStatus.TextColor3 = Theme.Current.accent
    islandStatus.Font = Enum.Font.GothamBold
    islandStatus.TextSize = 8
    islandStatus.ZIndex = 11
    islandStatus.Parent = island

    Theme.Register(islandStatus, "TextColor3", "accent")

    -- Island Indicator Animation

    task.spawn(function()
        while not destroyed and gui.Parent do
            if island.Visible then
                tween(indicator, 0.8, {
                    BackgroundTransparency = 0.45
                }, Enum.EasingStyle.Sine)

                tween(indicatorGlow, 0.8, {
                    Transparency = 0.8
                }, Enum.EasingStyle.Sine)

                task.wait(0.8)

                if destroyed or not gui.Parent then
                    break
                end

                tween(indicator, 0.8, {
                    BackgroundTransparency = 0
                }, Enum.EasingStyle.Sine)

                tween(indicatorGlow, 0.8, {
                    Transparency = 0.45
                }, Enum.EasingStyle.Sine)

                task.wait(0.8)
            else
                task.wait(0.3)
            end
        end
    end)

        -- Tab Selection

    local function SelectTab(selectedTab)
        if not selectedTab then
            return
        end

        self.CurrentTab = selectedTab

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

    local function toggleIsland()
        if transitioning or destroyed then
            return
        end

        transitioning = true

        if not self.IsMinimized then
            self.IsMinimized = true
            self.IsResized = true

            local hideTween = tween(main, 0.28, {
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1
            }, Enum.EasingStyle.Back)

            hideTween.Completed:Wait()

            if destroyed or not gui.Parent then
                return
            end

            main.Visible = false
            island.Visible = true
            island.Size = UDim2.fromOffset(0, 30)

            tween(island, 0.45, {
                Size = ISLAND_SIZE
            }, Enum.EasingStyle.Back).Completed:Wait()
        else
            local expandTween = tween(island, 0.3, {
                Size = UDim2.fromOffset(175, 42)
            }, Enum.EasingStyle.Back)

            expandTween.Completed:Wait()

            if destroyed or not gui.Parent then
                return
            end

            island.Visible = false
            main.Visible = true
            main.Size = UDim2.fromOffset(0, 0)
            main.BackgroundTransparency = 1

            tween(main, 0.45, {
                Size = WINDOW_SIZE,
                BackgroundTransparency = 0
            }, Enum.EasingStyle.Back):Play()

            self.IsMinimized = false
            self.IsResized = false
        end

        transitioning = false
    end

    connect(resizeBtn.MouseButton1Click, toggleIsland)

    connect(island.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            toggleIsland()
        end
    end)

    -- Close Button

    connect(closeBtn.MouseButton1Click, function()
        if gui.Parent then
            gui:Destroy()
        end
    end)

    -- Drag Window

    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPosition = nil

    connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = main.Position

            connect(input.Changed, function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    connect(header.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            dragInput = input
        end
    end)

    connect(UserInputService.InputChanged, function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart

            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    return self
end

return Window
