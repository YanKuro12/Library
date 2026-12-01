local BossData = {}

BossData.Sea1 = {
    { Name = "The Gorilla King", Island = "Jungle", QuestName = "JungleQuest", QuestID = 3 },
    { Name = "Saber Expert", Island = "Jungle", QuestName = nil, QuestID = nil },
    { Name = "Bobby", Island = "Pirate Village", QuestName = "BuggyQuest1", QuestID = 3 },
    { Name = "Mob Leader", Island = "Pirate Village", QuestName = nil, QuestID = nil },
    { Name = "The Saw", Island = "Middle Town", QuestName = nil, QuestID = nil },
    { Name = "Yeti", Island = "Frozen Village", QuestName = "SnowQuest", QuestID = 3 },
    { Name = "Vice Admiral", Island = "Marine Fortress", QuestName = "MarineQuest2", QuestID = 2 },
    { Name = "Warden", Island = "Prison", QuestName = "ImpelQuest", QuestID = 1 },
    { Name = "Chief Warden", Island = "Prison", QuestName = "ImpelQuest", QuestID = 2 },
    { Name = "Swan", Island = "Prison", QuestName = "ImpelQuest", QuestID = 3 },
    { Name = "Magma Admiral", Island = "Magma Village", QuestName = "MagmaQuest", QuestID = 3 },
    { Name = "Fishman Lord", Island = "Underwater City", QuestName = "FishmanQuest", QuestID = 3 },
    { Name = "Wysper", Island = "Upper Skylands", QuestName = "SkyExp1Quest", QuestID = 3 },
    { Name = "Thunder God", Island = "Upper Skylands", QuestName = "SkyExp2Quest", QuestID = 3 },
    { Name = "Cyborg", Island = "Fountain City", QuestName = "FountainQuest", QuestID = 3 }
}

BossData.Sea2 = {
    { Name = "Diamond", Island = "Kingdom of Rose", QuestName = "Area1Quest", QuestID = 3 },
    { Name = "Jeremy", Island = "Kingdom of Rose", QuestName = "Area2Quest", QuestID = 3 },
    { Name = "Fajita", Island = "Green Zone", QuestName = "MarineQuest3", QuestID = 3 },
    { Name = "Smoke Admiral", Island = "Hot and Cold", QuestName = "IceSideQuest", QuestID = 3 },
    { Name = "Awakened Ice Admiral", Island = "Ice Castle", QuestName = "FrostQuest", QuestID = 3 },
    { Name = "Tide Keeper", Island = "Forgotten Island", QuestName = "ForgottenQuest", QuestID = 3 }
}

BossData.Sea3 = {
    { Name = "Stone", Island = "Port Town", QuestName = "PiratePortQuest", QuestID = 3 },
    { Name = "Island Empress", Island = "Hydra Island", QuestName = "AmazonQuest2", QuestID = 3 },
    { Name = "Kilo Admiral", Island = "Great Tree", QuestName = "MarineTreeIsland", QuestID = 3 },
    { Name = "Captain Elephant", Island = "Floating Turtle", QuestName = "DeepForestIsland", QuestID = 3 },
    { Name = "Beautiful Pirate", Island = "Floating Turtle", QuestName = "DeepForestIsland2", QuestID = 3 },
    { Name = "Longma", Island = "Floating Turtle", QuestName = nil, QuestID = nil },
    { Name = "Cake Queen", Island = "Sea of Treats", QuestName = "IceCreamIslandQuest", QuestID = 3 }
}

function BossData.GetList(sea)
    local key = "Sea" .. tostring(sea or 1)
    local list = {}
    for _, boss in ipairs(BossData[key] or {}) do
        table.insert(list, boss.Name)
    end
    return list
end

function BossData.Find(bossName, sea)
    if not bossName or bossName == "" then return nil end
    local query = string.lower(bossName)
    local key = "Sea" .. tostring(sea or 1)
    for _, boss in ipairs(BossData[key] or {}) do
        if string.find(string.lower(boss.Name), query, 1, true) then
            return boss
        end
    end
    return nil
end

return BossData
