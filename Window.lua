local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Window = {}

local function tween(obj, time, props, style)
    return TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
end

function Window.Create(Theme, Components)
    local self = { Tabs = {}, CurrentTab = nil, IsMinimized = false }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroHubUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.DisplayOrder = 999
    
    local successCore = pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not successCore then 
        gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") 
    end
    
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = UDim2.fromOffset(520, 360)
    main.BackgroundColor3 = Theme.Current.bg
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui
    Theme.Register(main, "BackgroundColor3", "bg")
    
    local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 10) mc.Parent = main
    local ms = Instance.new("UIStroke") ms.Color = Theme.Current.accent ms.Thickness = 1.5 ms.Transparency = 0.5 ms.Parent = main
    Theme.Register(ms, "Color", "accent")

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 45)
    header.BackgroundColor3 = Theme.Current.surface
    header.Parent = main
    Theme.Register(header, "BackgroundColor3", "surface")
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)
    
    local headerFix = Instance.new("Frame") 
    headerFix.Size = UDim2.new(1, 0, 0, 10) 
    headerFix.Position = UDim2.new(0, 0, 1, -10) 
    headerFix.BackgroundColor3 = Theme.Current.surface 
    headerFix.BorderSizePixel = 0 
    headerFix.Parent = header
    Theme.Register(headerFix, "BackgroundColor3", "surface")

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -180, 1, 0)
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
        btn.AnchorPoint = Vector2.new(1, 0.5)
        btn.Position = UDim2.new(1, positionX, 0.5, 0)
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

    local searchBtn = CreateHeaderBtn("🔍", Theme.Current.text, -105)
    local settingsBtn = CreateHeaderBtn("⚙️", Theme.Current.text, -75)
    local resizeBtn = CreateHeaderBtn("⛶", Theme.Current.text, -45)
    local closeBtn = CreateHeaderBtn("✖", Color3.fromRGB(255, 80, 80), -15)

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 110, 1, -45)
    sidebar.Position = UDim2.new(0, 0, 0, 45)
    sidebar.BackgroundColor3 = Theme.Current.surface
    sidebar.Parent = main
    Theme.Register(sidebar, "BackgroundColor3", "surface")
    
    local sidebarScroll = Instance.new("ScrollingFrame")
    sidebarScroll.Size = UDim2.fromScale(1, 1)
    sidebarScroll.BackgroundTransparency = 1
    sidebarScroll.ScrollBarThickness = 0
    sidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebarScroll.Parent = sidebar
    
    local sidebarLayout = Instance.new("UIListLayout")
    sidebarLayout.FillDirection = Enum.FillDirection.Vertical
    sidebarLayout.Padding = UDim.new(0, 4)
    sidebarLayout.Parent = sidebarScroll
    
    local sidebarPad = Instance.new("UIPadding")
    sidebarPad.PaddingTop = UDim.new(0, 8)
    sidebarPad.PaddingLeft = UDim.new(0, 6)
    sidebarPad.PaddingRight = UDim.new(0, 6)
    sidebarPad.Parent = sidebarScroll

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -120, 1, -55)
    contentArea.Position = UDim2.fromOffset(115, 50)
    contentArea.BackgroundColor3 = Theme.Current.surface
    contentArea.Parent = main
    Theme.Register(contentArea, "BackgroundColor3", "surface")
    Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 8)

    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.Size = UDim2.fromOffset(130, 32)
    island.Position = UDim2.new(0.5, 0, 0, 10)
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.BackgroundColor3 = Theme.Current.surface
    island.Visible = false
    island.Active = true
    island.ClipsDescendants = true
    island.Parent = gui
    Theme.Register(island, "BackgroundColor3", "surface")
    
    local ic = Instance.new("UICorner") 
    ic.CornerRadius = UDim.new(1, 0) 
    ic.Parent = island
    
    local is = Instance.new("UIStroke") 
    is.Color = Theme.Current.accent 
    is.Thickness = 1.5 
    is.Parent = island
    Theme.Register(is, "Color", "accent")
    
    local ig = Instance.new("UIGradient")
    ig.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Current.surface),
        ColorSequenceKeypoint.new(0.5, Theme.Current.surfaceAlt),
        ColorSequenceKeypoint.new(1, Theme.Current.surface)
    })
    ig.Rotation = 45
    ig.Offset = Vector2.new(-1, 0)
    ig.Parent = island
    Theme.Register(ig, "Color", "surface")

    local liveDot = Instance.new("Frame")
    liveDot.Size = UDim2.fromOffset(6, 6)
    liveDot.Position = UDim2.new(0, 12, 0.5, -3)
    liveDot.BackgroundColor3 = Color3.fromRGB(50, 255, 100)
    liveDot.Parent = island
    Instance.new("UICorner", liveDot).CornerRadius = UDim.new(1, 0)
    
    local islandText = Instance.new("TextLabel")
    islandText.Size = UDim2.new(1, -24, 1, 0)
    islandText.Position = UDim2.fromOffset(24, 0)
    islandText.BackgroundTransparency = 1
    islandText.Text = "KuroHub"
    islandText.TextColor3 = Theme.Current.text
    islandText.Font = Enum.Font.GothamBold
    islandText.TextSize = 11
    islandText.TextXAlignment = Enum.TextXAlignment.Left
    islandText.Parent = island
    Theme.Register(islandText, "TextColor3", "text")

    task.spawn(function()
        while island.Parent do
            tween(is, 1.2, {Transparency = 0.2, Thickness = 2.5}, Enum.EasingStyle.Sine):Play()
            task.wait(1.2)
            tween(is, 1.2, {Transparency = 0.7, Thickness = 1}, Enum.EasingStyle.Sine):Play()
            task.wait(1.2)
        end
    end)

    task.spawn(function()
        while island.Parent do
            ig.Offset = Vector2.new(-1, 0)
            tween(ig, 1.5, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Linear):Play()
            task.wait(3)
        end
    end)

    task.spawn(function()
        while island.Parent do
            liveDot.BackgroundTransparency = 1
            task.wait(0.5)
            liveDot.BackgroundTransparency = 0
            task.wait(1)
        end
    end)

    function self:AddTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.Text = name
        btn.TextColor3 = Theme.Current.textMuted
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 10
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = sidebarScroll
        Theme.Register(btn, "BackgroundColor3", "surfaceAlt")
        Theme.Register(btn, "TextColor3", "textMuted")
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local pad = Instance.new("UIPadding") pad.PaddingLeft = UDim.new(0, 10) pad.Parent = btn

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.fromScale(1, 1)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 2
        scroll.ScrollBarImageColor3 = Theme.Current.border
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Visible = false
        scroll.Parent = contentArea
        Theme.Register(scroll, "ScrollBarImageColor3", "border")

        local grid = Instance.new("UIGridLayout")
        grid.CellSize = UDim2.fromOffset(185, 65)
        grid.CellPadding = UDim2.fromOffset(8, 8)
        grid.Parent = scroll
        
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 8)
        pad.PaddingLeft = UDim.new(0, 8)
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
            island.Size = UDim2.fromOffset(0, 32)
            tween(island, 0.5, {Size = UDim2.fromOffset(130, 32)}, Enum.EasingStyle.Elastic):Play()
        else
            tween(island, 0.3, {Size = UDim2.fromOffset(0, 32)}, Enum.EasingStyle.Back):Play()
            task.wait(0.3)
            island.Visible = false
            main.Visible = true
            main.BackgroundTransparency = 1
            main.Size = UDim2.fromOffset(0, 0)
            tween(main, 0.5, {Size = UDim2.fromOffset(520, 360), BackgroundTransparency = 0}, Enum.EasingStyle.Elastic):Play()
        end
    end

    resizeBtn.MouseButton1Click:Connect(toggleIsland)
    island.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then 
            toggleIsland() 
        end
    end)

    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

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
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            local vp = workspace.CurrentCamera.ViewportSize
            local mainSize = main.AbsoluteSize
            
            newX = math.clamp(newX, 0, vp.X - mainSize.X)
            newY = math.clamp(newY, 0, vp.Y - mainSize.Y)
            
            main.Position = UDim2.fromOffset(newX, newY)
        end
    end)

    return self
end

return Window