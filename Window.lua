local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local Window = {}

local function tween(obj, time, props, style)
    return TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
end

function Window.Create(Theme, Components)
    local self = { Tabs = {}, CurrentTab = nil, IsMinimized = false, SaveSize = UDim2.fromOffset(600, 400) }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroLibraryUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = game:GetService("CoreGui")
    
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = self.SaveSize
    main.BackgroundColor3 = Theme.Current.bg
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui
    Theme.Register(main, "BackgroundColor3", "bg")
    
    local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 10) mc.Parent = main
    local ms = Instance.new("UIStroke") ms.Color = Theme.Current.border ms.Thickness = 1 ms.Parent = main
    Theme.Register(ms, "Color", "border")
    
    local uis = Instance.new("UIScale") uis.Parent = main
    local function updateScale()
        local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
        local scaleX = (vp.X * 0.92) / 600
        local scaleY = (vp.Y * 0.92) / 400
        uis.Scale = math.clamp(math.min(scaleX, scaleY), 0.4, 1.1)
        if vp.Y > vp.X then main.Size = UDim2.fromOffset(450, 500) else main.Size = self.SaveSize end
    end
    updateScale()
    if Camera then Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 150, 1, -20)
    sidebar.Position = UDim2.fromOffset(10, 10)
    sidebar.BackgroundColor3 = Theme.Current.surface
    sidebar.Parent = main
    Theme.Register(sidebar, "BackgroundColor3", "surface")
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)
    
    local sideLayout = Instance.new("UIListLayout") 
    sideLayout.Padding = UDim.new(0, 5) 
    sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sideLayout.Parent = sidebar
    
    local sidePad = Instance.new("UIPadding") 
    sidePad.PaddingTop = UDim.new(0, 15) 
    sidePad.PaddingLeft = UDim.new(0, 8)
    sidePad.PaddingRight = UDim.new(0, 8)
    sidePad.Parent = sidebar

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -170, 1, -20)
    contentArea.Position = UDim2.fromOffset(170, 10)
    contentArea.BackgroundTransparency = 1
    contentArea.Parent = main

    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundTransparency = 1
    header.Text = "Good Evening" 
    header.TextColor3 = Theme.Current.text
    header.Font = Enum.Font.GothamBold
    header.TextSize = 20
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = contentArea
    Theme.Register(header, "TextColor3", "text")

    -- DYNAMIC ISLAND MENTOK KE ATAS
    local island = Instance.new("Frame")
    island.Name = "DynamicIsland"
    island.Size = UDim2.fromOffset(0, 30)
    island.Position = UDim2.new(0.5, 0, 0, 0) -- Posisi mentok atas
    island.AnchorPoint = Vector2.new(0.5, 0)
    island.BackgroundColor3 = Theme.Current.surface
    island.Visible = true
    island.Active = true
    island.Parent = gui
    Theme.Register(island, "BackgroundColor3", "surface")
    
    local ic = Instance.new("UICorner") 
    ic.CornerRadius = UDim.new(0, 0, 0, 15) -- Bawah melengkung, atas rata
    ic.Parent = island
    
    local is = Instance.new("UIStroke") is.Color = Theme.Current.border is.Parent = island
    Theme.Register(is, "Color", "border")
    
    local islandText = Instance.new("TextLabel")
    islandText.Size = UDim2.fromScale(1, 1)
    islandText.BackgroundTransparency = 1
    islandText.Text = "KURO HUB"
    islandText.TextColor3 = Theme.Current.accent
    islandText.Font = Enum.Font.GothamBold
    islandText.TextSize = 11
    islandText.TextTransparency = 1
    islandText.Parent = island
    Theme.Register(islandText, "TextColor3", "accent")
    
    task.spawn(function()
        task.wait(0.5)
        tween(island, 0.6, {Size = UDim2.fromOffset(140, 30)}, Enum.EasingStyle.Elastic):Play()
        task.wait(0.3)
        tween(islandText, 0.4, {TextTransparency = 0}):Play()
    end)

    function self:AddTab(name)
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(1, 0, 0, 35)
        tabBtn.BackgroundColor3 = Theme.Current.bg
        tabBtn.BackgroundTransparency = 1 
        tabBtn.Text = "  " .. name 
        tabBtn.TextXAlignment = Enum.TextXAlignment.Left
        tabBtn.TextColor3 = Theme.Current.textMuted
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.TextSize = 12
        tabBtn.TextWrapped = false -- Biar teks gak turun ke bawah
        tabBtn.TextTruncate = Enum.TextTruncate.AtEnd
        tabBtn.Parent = sidebar
        Theme.Register(tabBtn, "TextColor3", "textMuted")
        Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)
        
        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, -40)
        scroll.Position = UDim2.fromOffset(0, 40) 
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 2
        scroll.ScrollBarImageColor3 = Theme.Current.border
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Visible = false
        scroll.Parent = contentArea
        local layout = Instance.new("UIListLayout") 
        layout.Padding = UDim.new(0, 8) 
        layout.Parent = scroll
        local pad = Instance.new("UIPadding") pad.PaddingRight = UDim.new(0, 5) pad.Parent = scroll

        tabBtn.MouseButton1Click:Connect(function()
            for _, s in pairs(contentArea:GetChildren()) do
                if s:IsA("ScrollingFrame") then s.Visible = false end
            end
            for _, b in pairs(sidebar:GetChildren()) do
                if b:IsA("TextButton") then 
                    tween(b, 0.2, {TextColor3 = Theme.Current.textMuted, BackgroundTransparency = 1}):Play()
                end
            end
            scroll.Visible = true
            tween(tabBtn, 0.2, {TextColor3 = Theme.Current.text, BackgroundTransparency = 0.8}):Play()
        end)
        return scroll
    end

    local function toggleMinimize()
        if main.Visible then
            self.SaveSize = main.Size
            tween(main, 0.4, {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1}, Enum.EasingStyle.Back):Play()
            task.wait(0.4)
            main.Visible = false
            island.Visible = true
            island.Size = UDim2.fromOffset(0, 30)
            islandText.TextTransparency = 1
            tween(island, 0.5, {Size = UDim2.fromOffset(140, 30)}, Enum.EasingStyle.Elastic):Play()
            task.wait(0.3)
            tween(islandText, 0.3, {TextTransparency = 0}):Play()
        else
            tween(island, 0.3, {Size = UDim2.fromOffset(0, 30)}, Enum.EasingStyle.Back):Play()
            tween(islandText, 0.2, {TextTransparency = 1}):Play()
            task.wait(0.3)
            island.Visible = false
            main.Visible = true
            main.BackgroundTransparency = 1
            main.Size = UDim2.fromOffset(0, 0)
            tween(main, 0.5, {Size = self.SaveSize, BackgroundTransparency = 0}, Enum.EasingStyle.Elastic):Play()
        end
    end

    island.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            toggleMinimize()
        end
    end)

    local dragging, dragInput, dragStart, startPos
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 40)
    topBar.BackgroundTransparency = 1
    topBar.Parent = main

    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    
    topBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging and not self.IsMinimized then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.fromOffset(30, 30)
    minBtn.Position = UDim2.new(1, -40, 0, 5)
    minBtn.BackgroundColor3 = Theme.Current.surfaceAlt
    minBtn.Text = "-"
    minBtn.TextColor3 = Theme.Current.text
    minBtn.Font = Enum.Font.GothamBold
    minBtn.Parent = topBar
    Theme.Register(minBtn, "BackgroundColor3", "surfaceAlt")
    Theme.Register(minBtn, "TextColor3", "text")
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)
    minBtn.MouseButton1Click:Connect(toggleMinimize)

    return self
end

return Window