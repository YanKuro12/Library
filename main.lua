local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/Library/"
local Theme = loadstring(game:HttpGet(LibraryURL .. "Theme.lua"))()
local Components = loadstring(game:HttpGet(LibraryURL .. "Components.lua"))()
local Window = loadstring(game:HttpGet(LibraryURL .. "Window.lua"))()

local KuroWindow = Window.Create(Theme, Components)

local HomeTab = KuroWindow:AddTab("Home")
local MainTab = KuroWindow:AddTab("Auto Farm")
local SettingsTab = KuroWindow:AddTab("Settings")

HomeTab:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 10)

local SearchBar = Components.CreateSearchBar(HomeTab, Theme, "Search stats...", function(text)
    print("Searching for:", text)
end)

local StatsFrame = Instance.new("Frame")
StatsFrame.Size = UDim2.new(1, 0, 0, 0)
StatsFrame.AutomaticSize = Enum.AutomaticSize.Y
StatsFrame.BackgroundTransparency = 1
StatsFrame.Parent = HomeTab

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.new(0.48, 0, 0, 45)
Grid.CellPadding = UDim2.fromOffset(5, 5)
Grid.Parent = StatsFrame

local LevelStat = Components.CreateStatCard(StatsFrame, Theme, "Level")
local BeliStat = Components.CreateStatCard(StatsFrame, Theme, "Beli")
local FragStat = Components.CreateStatCard(StatsFrame, Theme, "Fragments")
local RaceStat = Components.CreateStatCard(StatsFrame, Theme, "Race")

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local LP = game:GetService("Players").LocalPlayer
            local data = LP:FindFirstChild("Data")
            if data then
                if data:FindFirstChild("Level") then LevelStat.set(tostring(data.Level.Value)) end
                if data:FindFirstChild("Beli") then BeliStat.set(tostring(data.Beli.Value)) end
                if data:FindFirstChild("Fragments") then FragStat.set(tostring(data.Fragments.Value)) end
                if data:FindFirstChild("Race") then RaceStat.set(tostring(data.Race.Value)) end
            end
        end)
    end
end)

local FarmCard = Components.CreateCard(MainTab, Theme, "Main Features")
Components.CreateToggle(FarmCard, Theme, "Auto Farm Level", "Farms mobs to max level", false, function(state)
    _G.KuroAutoFarm = state
end)
Components.CreateToggle(FarmCard, Theme, "Auto Secret", "Completes Secret Quests", false, function(state)
    _G.KuroAutoSecret = state
end)

local ThemeCard = Components.CreateCard(SettingsTab, Theme, "Theme Selector")
local ThemeGrid = Instance.new("Frame")
ThemeGrid.Size = UDim2.new(1, 0, 0, 0)
ThemeGrid.AutomaticSize = Enum.AutomaticSize.Y
ThemeGrid.BackgroundTransparency = 1
ThemeGrid.Parent = ThemeCard

local TGrid = Instance.new("UIGridLayout")
TGrid.CellSize = UDim2.fromOffset(80, 70)
TGrid.CellPadding = UDim2.fromOffset(8, 8)
TGrid.Parent = ThemeGrid

local function RefreshThemes()
    for _, child in ipairs(ThemeGrid:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local current = Theme.Current.name
    for themeName, _ in pairs(Theme.List) do
        Components.CreateThemeCard(ThemeGrid, Theme, themeName, current, function(selectedTheme)
            Theme.Apply(selectedTheme)
            RefreshThemes()
        end)
    end
end
RefreshThemes()