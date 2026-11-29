local TweenService = game:GetService("TweenService")
local Components = {}

local function tween(obj, time, props, style)
    return TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
end

function Components.CreateCard(parent, Theme, titleText)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -5, 0, 0)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundColor3 = Theme.Current.surface
    box.Parent = parent
    Theme.Register(box, "BackgroundColor3", "surface")
    
    local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 10) bc.Parent = box
    local bs = Instance.new("UIStroke") bs.Color = Theme.Current.border bs.Thickness = 1 bs.Transparency = 0.5 bs.Parent = box
    Theme.Register(bs, "Color", "border")
    
    local pad = Instance.new("UIPadding") 
    pad.PaddingTop = UDim.new(0, 12) pad.PaddingBottom = UDim.new(0, 12) 
    pad.PaddingLeft = UDim.new(0, 12) pad.PaddingRight = UDim.new(0, 12) pad.Parent = box
    
    local layout = Instance.new("UIListLayout") layout.Padding = UDim.new(0, 8) layout.Parent = box
    
    local lbl = Instance.new("TextLabel") 
    lbl.Size = UDim2.new(1, 0, 0, 15) lbl.BackgroundTransparency = 1 
    lbl.Text = string.upper(titleText) lbl.TextColor3 = Theme.Current.accent 
    lbl.Font = Enum.Font.GothamBold lbl.TextSize = 11 lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Parent = box
    Theme.Register(lbl, "TextColor3", "accent")
    
    return box
end

function Components.CreateToggle(parent, Theme, titleText, descText, initial, callback)
    local card = Instance.new("Frame") 
    card.Size = UDim2.new(1, 0, 0, 52) 
    card.BackgroundColor3 = Theme.Current.surfaceAlt 
    card.Parent = parent
    Theme.Register(card, "BackgroundColor3", "surfaceAlt")
    
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = card
    
    local t = Instance.new("TextLabel") 
    t.Size = UDim2.new(1, -80, 0, 18) t.Position = UDim2.fromOffset(12, 8) 
    t.BackgroundTransparency = 1 t.Text = titleText t.TextColor3 = Theme.Current.text 
    t.Font = Enum.Font.GothamSemibold t.TextSize = 12 t.TextXAlignment = Enum.TextXAlignment.Left t.Parent = card
    Theme.Register(t, "TextColor3", "text")
    
    local d = Instance.new("TextLabel") 
    d.Size = UDim2.new(1, -80, 0, 14) d.Position = UDim2.fromOffset(12, 26) 
    d.BackgroundTransparency = 1 d.Text = descText d.TextColor3 = Theme.Current.textMuted 
    d.Font = Enum.Font.Gotham d.TextSize = 10 d.TextXAlignment = Enum.TextXAlignment.Left d.Parent = card
    Theme.Register(d, "TextColor3", "textMuted")
    
    local toggle = Instance.new("TextButton") 
    toggle.AnchorPoint = Vector2.new(1, 0.5) toggle.Position = UDim2.new(1, -12, 0.5, 0) 
    toggle.Size = UDim2.fromOffset(38, 20) 
    toggle.BackgroundColor3 = initial and Theme.Current.accent or Theme.Current.border 
    toggle.AutoButtonColor = false toggle.Text = "" toggle.Parent = card
    
    local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(1, 0) tc.Parent = toggle
    
    local knob = Instance.new("Frame") 
    knob.Size = UDim2.fromOffset(14, 14) 
    knob.Position = initial and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) 
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255) 
    knob.Parent = toggle
    
    local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(1, 0) kc.Parent = knob
    
    local state = initial
    local function setState(newState)
        state = newState
        tween(knob, 0.2, {Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)}):Play()
        tween(toggle, 0.2, {BackgroundColor3 = state and Theme.Current.accent or Theme.Current.border}):Play()
        if callback then callback(state) end
    end
    
    toggle.MouseButton1Click:Connect(function() setState(not state) end)
    return { get = function() return state end, set = setState }
end

function Components.CreateStatCard(parent, Theme, titleText)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -5, 0, 55)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.Parent = parent
    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")
    
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = frame
    local stroke = Instance.new("UIStroke") stroke.Color = Theme.Current.border stroke.Thickness = 1 stroke.Transparency = 0.7 stroke.Parent = frame
    Theme.Register(stroke, "Color", "border")
    
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 0, 18)
    t.Position = UDim2.fromOffset(12, 6)
    t.BackgroundTransparency = 1
    t.Text = titleText
    t.TextColor3 = Theme.Current.textMuted
    t.Font = Enum.Font.GothamSemibold
    t.TextSize = 11
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = frame
    Theme.Register(t, "TextColor3", "textMuted")
    
    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, -20, 0, 24)
    v.Position = UDim2.fromOffset(12, 24)
    v.BackgroundTransparency = 1
    v.Text = "..."
    v.TextColor3 = Theme.Current.accent
    v.Font = Enum.Font.GothamBold
    v.TextSize = 16
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.Parent = frame
    Theme.Register(v, "TextColor3", "accent")
    
    return { set = function(text) v.Text = text end }
end

function Components.CreateSearchBar(parent, Theme, placeholder, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -5, 0, 35)
    frame.BackgroundColor3 = Theme.Current.surfaceAlt
    frame.Parent = parent
    Theme.Register(frame, "BackgroundColor3", "surfaceAlt")
    
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = frame
    local stroke = Instance.new("UIStroke") stroke.Color = Theme.Current.border stroke.Thickness = 1 stroke.Parent = frame
    Theme.Register(stroke, "Color", "border")
    
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -40, 1, 0)
    box.Position = UDim2.fromOffset(12, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextColor3 = Theme.Current.text
    box.PlaceholderColor3 = Theme.Current.textMuted
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.Parent = frame
    Theme.Register(box, "TextColor3", "text")
    
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.fromOffset(20, 20)
    icon.Position = UDim2.new(1, -25, 0.5, 0)
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.BackgroundTransparency = 1
    icon.Text = "🔍"
    icon.TextColor3 = Theme.Current.textMuted
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 14
    icon.Parent = frame
    Theme.Register(icon, "TextColor3", "textMuted")
    
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if callback then callback(box.Text) end
    end)
    
    return frame
end

return Components