local MaterialData = {}

MaterialData.List = {
    ["Leather"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [1] = { "Pirate", "Brute", "Toga Warrior", "Gladiator" },
            [2] = { "Marine Captain" },
            [3] = { "Forest Pirate", "Jungle Pirate" }
        }
    },
    ["Scrap Metal"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [1] = { "Brute", "Pirate" },
            [2] = { "Mercenary", "Swan Pirate", "Lab Subordinate" },
            [3] = { "Pirate Millionaire", "Pistol Billionaire" }
        }
    },
    ["Angel Wings"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [1] = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier" }
        }
    },
    ["Magma Ore"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [1] = { "Military Soldier", "Military Spy" },
            [2] = { "Magma Ninja", "Lava Pirate" }
        }
    },
    ["Fish Tail"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [1] = { "Fishman Warrior", "Fishman Commando" },
            [3] = { "Fishman Raider", "Fishman Captain" }
        }
    },
    ["Gunpowder"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [3] = { "Pistol Billionaire" }
        }
    },
    ["Radioactive Material"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [2] = { "Factory Staff" }
        }
    },
    ["Vampire Fang"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [2] = { "Vampire" }
        }
    },
    ["Mystic Droplet"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [2] = { "Sea Soldier", "Water Fighter" }
        }
    },
    ["Demonic Wisp"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [3] = { "Demonic Soul" }
        }
    },
    ["Dragon Scale"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [3] = { "Dragon Crew Warrior", "Dragon Crew Archer" }
        }
    },
    ["Conjured Cocoa"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [3] = { "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel" }
        }
    },
    ["Mini Tusk"] = {
        Type = "Mob",
        MaxCap = 99,
        Drops = {
            [3] = { "Mythological Pirate" }
        }
    },
    ["Yeti Fur"] = {
        Type = "Boss",
        MaxCap = 99,
        Drops = {
            [1] = { "Yeti" }
        }
    },
    ["Meteorite"] = {
        Type = "Boss",
        MaxCap = 99,
        Drops = {
            [2] = { "Fajita" }
        }
    }
}

function MaterialData.GetList(filterType)
    local names = {}
    for matName, info in pairs(MaterialData.List) do
        if not filterType or info.Type == filterType then
            table.insert(names, matName)
        end
    end
    table.sort(names)
    return names
end

function MaterialData.Find(matName, sea)
    local entry = MaterialData.List[matName]
    if not entry then return nil end
    return {
        Type = entry.Type,
        MaxCap = entry.MaxCap,
        Targets = entry.Drops[sea or 1]
    }
end

return MaterialData
