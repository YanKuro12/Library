local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Window = {}

local function tween(obj, time, props)
    return TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quint), props)
end

function Window.Create(Theme, Components)
    local self = { Tabs = {}, Buttons = {} }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroHubUI"
    gui.ResetOnSpawn = false
    gui.Parent = game:GetService("CoreGui")
    
    local main = Instance.new("Frame")
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.Size = UDim2.fromOffset(500, 350)
    main.BackgroundColor3 = Theme.Current.bg
    main.Parent = gui
    Theme.Register(main, "BackgroundColor3", "bg")
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    
    local stroke = Instance.new("UIStroke") 
    stroke.Color = Theme.Current.border 
    stroke.Parent = main
    Theme.Register(stroke, "Color", "border")

    -- HEADER & CLOSE BUTTON
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.Current.surface
    header.Parent = main
    Theme.Register(header, "BackgroundColor3", "surface")
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.Position = UDim2.fromOffset(15, 0)
    title.BackgroundTransparency = 1
    title.Text = "KURO HUB"
    title.TextColor3 = Theme.Current.text
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header
    Theme.Register(title, "TextColor3", "text")

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(30, 30)
    closeBtn.Position = UDim2.new(1, -40, 0.5, -15)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = header
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
    
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    -- TAB BAR
    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, -20, 0, 30)
    tabBar.Position = UDim2.fromOffset(10, 45)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = main
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.Parent = tabBar

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -20, 1, -85)
    contentArea.Position = UDim2.fromOffset(10, 80)
    contentArea.BackgroundColor3 = Theme.Current.surface
    contentArea.Parent = main
    Theme.Register(contentArea, "BackgroundColor3", "surface")
    Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 6)

    function self:AddTab(name)
        -- Tombol Tab
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(80, 30)
        btn.BackgroundColor3 = Theme.Current.surfaceAlt
        btn.Text = name
        btn.TextColor3 = Theme.Current.textMuted
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 11
        btn.Parent = tabBar
        Theme.Register(btn, "BackgroundColor3", "surfaceAlt")
        Theme.Register(btn, "TextColor3", "textMuted")
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        -- Konten Tab (Scrolling)
        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.fromScale(1, 1)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = Theme.Current.border
        scroll.Visible = false
        scroll.Parent = contentArea

        table.insert(self.Tabs, { Button = btn, Scroll = scroll })

        btn.MouseButton1Click:Connect(function()
            for _, t in pairs(self.Tabs) do
                t.Scroll.Visible = false
                t.Button.BackgroundColor3 = Theme.Current.surfaceAlt
                t.Button.TextColor3 = Theme.Current.textMuted
            end
            scroll.Visible = true
            btn.BackgroundColor3 = Theme.Current.accent
            btn.TextColor3 = Theme.Current.bg
        end)

        -- Tampilkan tab pertama secara otomatis
        if #self.Tabs == 1 then
            btn:GetPropertyChangedSignal("BackgroundColor3"):Wait()
            scroll.Visible = true
            btn.BackgroundColor3 = Theme.Current.accent
            btn.TextColor3 = Theme.Current.bg
        end
        
        return scroll
    end

    -- DRAG SYSTEM (Biar bisa dipindah)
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