local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Window = {}

local function tween(obj, time, props, style)
    return TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
end

function Window.Create(Theme, Components)
    local self = { Tabs = {}, CurrentTab = nil, IsMinimized = false, IsResized = false }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroHubUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true 
    gui.Parent = game:GetService("CoreGui")
    
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = UDim2.fromOffset(500, 350)
    main.BackgroundColor3 = Theme.Current.bg
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui
    Theme.Register(main, "BackgroundColor3", "bg")
    
    local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 10) mc.Parent = main
    
    local ms = Instance.new("UIStroke") 
    ms.Color = Theme.Current.accent 
    ms.Thickness = 1.5 
    ms.Transparency = 0.5
    ms.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ms.Parent = main
    
    local msGradient = Instance.new("UIGradient")
    msGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Current.accent),
        ColorSequenceKeypoint.new(0.5, Theme.Current.border),
        ColorSequenceKeypoint.new(1, Theme.Current.accent)
    })
    msGradient.Rotation = 45
    msGradient.Parent = ms

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.Current.surface
    header.Parent = main
    Theme.Register(header, "BackgroundColor3", "surface")
    
    local headerCorner = Instance.new("UICorner") 
    headerCorner.CornerRadius = UDim.new(0, 10) 
    headerCorner.Parent = header
    
    local headerFix = Instance.new("Frame") 
    headerFix.Size = UDim2.new(1, 0, 0, 10) 
    headerFix.Position = UDim2.new(0, 0, 1, -10) 
    headerFix.BackgroundColor3 = Theme.Current.surface 
    headerFix.BorderSizePixel = 0 
    headerFix.Parent = header
    
    local title = Instance.new("TextLabel")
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

    local function CreateHeaderBtn(icon, color, positionX)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(25, 25)
        btn.Position = UDim2.new(1, positionX, 0.5, -12)
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.Text = icon
        btn.TextColor3 = color
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.Parent = header
        Theme.Register(btn, "BackgroundColor3", "surfaceAlt")
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        
        btn.MouseEnter:Connect(function() tween(btn, 0.1, {BackgroundColor3 = color, TextColor3 = Theme.Current.bg}):Play() end)
        btn.MouseLeave:Connect(function() tween(btn, 0.1, {BackgroundColor3 = Theme.Current.surfaceAlt, TextColor3 = color}):Play() end)
        return btn
    end

    local searchBtn = CreateHeaderBtn("🔍", Theme.Current.text, -130)
    local settingsBtn = CreateHeaderBtn("⚙️", Theme.Current.text, -100)
    local resizeBtn = CreateHeaderBtn("⛶", Theme.Current.text, -70)
    local closeBtn = CreateHeaderBtn("✖", Color3.fromRGB(255, 80, 80), -40)

    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, -20, 0, 35)
    tabBar.Position = UDim2.fromOffset(10, 45)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = main
    
    local tabScroll = Instance.new("ScrollingFrame")
    tabScroll.Size = UDim2.fromScale(1, 1)
    tabScroll.BackgroundTransparency = 1
    tabScroll.ScrollBarThickness = 0
    tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabScroll.Parent = tabBar
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.Parent = tabScroll

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -20, 1, -95)
    contentArea.Position = UDim2.fromOffset(10, 85)
    contentArea.BackgroundColor3 = Theme.Current.surface
    contentArea.Parent = main
    Theme.Register(contentArea, "BackgroundColor3", "surface")
    Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 8)

    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.Size = UDim2.fromOffset(120, 30)
    island.Position = UDim2.new(0.5, -60, 0, 5)
    island.BackgroundColor3 = Theme.Current.surface
    island.Visible = false
    island.Active = true
    island.Parent = gui
    Theme.Register(island, "BackgroundColor3", "surface")
    
    local ic = Instance.new("UICorner") 
    ic.CornerRadius = UDim.new(1, 0) 
    ic.Parent = island
    
    local is = Instance.new("UIStroke") 
    is.Color = Theme.Current.accent 
    is.Thickness = 1.5 
    is.Parent = island
    
    local particles = Instance.new("ParticleEmitter")
    particles.Texture = "rbxassetid://2430984905"
    particles.Color = ColorSequence.new(Theme.Current.accent)
    particles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(1, 0)})
    particles.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.5), NumberSequenceKeypoint.new(1, 1)})
    particles.Lifetime = NumberRange.new(0.5, 1)
    particles.Rate = 15
    particles.Speed = NumberRange.new(0.5, 1)
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Parent = island
    
    local islandText = Instance.new("TextLabel")
    islandText.Size = UDim2.fromScale(1, 1)
    islandText.BackgroundTransparency = 1
    islandText.Text = "KuroHub"
    islandText.TextColor3 = Theme.Current.accent
    islandText.Font = Enum.Font.GothamBold
    islandText.TextSize = 11
    islandText.Parent = island
    Theme.Register(islandText, "TextColor3", "accent")

    task.spawn(function()
        while gui.Parent do
            task.wait(0.5)
            if island.Visible then
                local sizeTween = tween(island, 1.5, {
                    Size = UDim2.fromOffset(125, 32),
                    Position = UDim2.new(0.5, -62.5, 0, 5)
                }, Enum.EasingStyle.Sine)
                sizeTween:Play()
                sizeTween.Completed:Wait()
                
                local sizeTween2 = tween(island, 1.5, {
                    Size = UDim2.fromOffset(120, 30),
                    Position = UDim2.new(0.5, -60, 0, 5)
                }, Enum.EasingStyle.Sine)
                sizeTween2:Play()
                sizeTween2.Completed:Wait()
            end
        end
    end)

    task.spawn(function()
        while gui.Parent do
            task.wait(4)
            if island.Visible then
                for i = 1, 3 do
                    tween(island, 0.1, {Rotation = 2}):Play()
                    task.wait(0.1)
                    tween(island, 0.1, {Rotation = -2}):Play()
                    task.wait(0.1)
                end
                tween(island, 0.1, {Rotation = 0}):Play()
            end
        end
    end)

    function self:AddTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(80, 35)
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.Text = name
        btn.TextColor3 = Theme.Current.textMuted
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 10
        btn.TextScaled = true 
        btn.TextWrapped = false
        btn.TextTruncate = Enum.TextTruncate.AtEnd
        btn.Parent = tabScroll
        Theme.Register(btn, "BackgroundColor3", "surfaceAlt")
        Theme.Register(btn, "TextColor3", "textMuted")
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.fromScale(1, 1)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 2
        scroll.ScrollBarImageColor3 = Theme.Current.border
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Visible = false
        scroll.Parent = contentArea

        local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 8)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scroll
    
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = scroll

        table.insert(self.Tabs, { Button = btn, Scroll = scroll })

        btn.MouseButton1Click:Connect(function()
            for _, t in pairs(self.Tabs) do
                t.Scroll.Visible = false
                tween(t.Button, 0.2, {BackgroundColor3 = Theme.Current.surfaceAlt, TextColor3 = Theme.Current.textMuted}):Play()
            end
            scroll.Visible = true
            tween(btn, 0.2, {BackgroundColor3 = Theme.Current.accent, TextColor3 = Theme.Current.bg}):Play()
        end)

        if #self.Tabs == 1 then
            btn:GetPropertyChangedSignal("BackgroundColor3"):Wait()
            scroll.Visible = true
            btn.BackgroundColor3 = Theme.Current.accent
            btn.TextColor3 = Theme.Current.bg
        end
        
        return scroll
    end

    local function toggleIsland()
        if main.Visible then
            tween(main, 0.3, {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1}, Enum.EasingStyle.Back):Play()
            task.wait(0.3)
            main.Visible = false
            island.Visible = true
            island.Size = UDim2.fromOffset(0, 30)
            tween(island, 0.5, {Size = UDim2.fromOffset(120, 30)}, Enum.EasingStyle.Elastic):Play()
        else
            tween(island, 0.3, {Size = UDim2.fromOffset(0, 30)}, Enum.EasingStyle.Back):Play()
            task.wait(0.3)
            island.Visible = false
            main.Visible = true
            main.BackgroundTransparency = 1
            main.Size = UDim2.fromOffset(0, 0)
            tween(main, 0.5, {Size = UDim2.fromOffset(500, 350), BackgroundTransparency = 0}, Enum.EasingStyle.Elastic):Play()
        end
    end

    resizeBtn.MouseButton1Click:Connect(toggleIsland)
    island.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then toggleIsland() end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    local dragging, dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    
    header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    return self
end

return Window