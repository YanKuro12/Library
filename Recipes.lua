local Recipes = {}

Recipes.Craft = {
    ["Leviathan Crown"] = {
        NPC = "Beast Hunter",
        Materials = { ["Dark Fragment"] = 1, ["Leviathan Scale"] = 10, ["Electric Wing"] = 5 }
    },
    ["Leviathan Shield"] = {
        NPC = "Beast Hunter",
        Materials = { ["Mirror Fractal"] = 1, ["Leviathan Scale"] = 30, ["Electric Wing"] = 10, ["Fool's Gold"] = 20 }
    },
    ["Beast Hunter"] = {
        NPC = "Beast Hunter",
        IsBoat = true,
        Materials = { ["Leviathan Scale"] = 20, ["Electric Wing"] = 6, ["Mutant Tooth"] = 2, ["Fool's Gold"] = 30, ["Shark Tooth"] = 6 }
    },
    ["Dragonheart"] = {
        NPC = "Dragon Hunter",
        Requirement = "Red Belt",
        Materials = { ["Dragon Egg"] = 1, ["Dinosaur Bones"] = 6, ["Blaze Ember"] = 15 }
    },
    ["Dragonstorm"] = {
        NPC = "Dragon Hunter",
        Requirement = "Red Belt",
        Materials = { ["Dragon Egg"] = 2, ["Dinosaur Bones"] = 10, ["Dragon Scale"] = 5, ["Blaze Ember"] = 30 }
    },
    ["Volcanic Magnet"] = {
        NPC = "Dragon Hunter",
        Materials = { ["Blaze Ember"] = 15, ["Scrap Metal"] = 10 }
    },
    ["Shark Tooth Necklace"] = {
        NPC = "Shark Hunter",
        Materials = { ["Mutant Tooth"] = 1, ["Shark Tooth"] = 5 }
    },
    ["Terror Jaw"] = {
        NPC = "Shark Hunter",
        Materials = { ["Terror Eyes"] = 1, ["Mutant Tooth"] = 2, ["Fool's Gold"] = 10, ["Shark Tooth"] = 5 }
    },
    ["Monster Magnet"] = {
        NPC = "Shark Hunter",
        Materials = { ["Terror Eyes"] = 2, ["Electric Wing"] = 8, ["Fool's Gold"] = 20, ["Shark Tooth"] = 10 }
    }
}

Recipes.Upgrade = {
    ["Cutlass"] = { Materials = { ["Leather"] = 5, ["Angel Wings"] = 5 } },
    ["Dual Katana"] = { Materials = { ["Angel Wings"] = 12, ["Leather"] = 10 } },
    ["Katana"] = { Materials = { ["Leather"] = 5, ["Angel Wings"] = 5 } },
    ["Slingshot"] = { Materials = { ["Leather"] = 5, ["Angel Wings"] = 5 } },
    ["Flintlock"] = { Materials = { ["Magma Ore"] = 5, ["Leather"] = 5 } },
    ["Iron Mace"] = { Materials = { ["Leather"] = 10, ["Angel Wings"] = 10 } },
    ["Musket"] = { Materials = { ["Fish Tail"] = 5, ["Leather"] = 5 } },
    ["Shark Saw"] = { Materials = { ["Leather"] = 12 } },
    ["Triple Katana"] = { Materials = { ["Scrap Metal"] = 15, ["Leather"] = 15 } },
    ["Twin Hooks"] = { Materials = { ["Fish Tail"] = 10, ["Mini Tusk"] = 8, ["Leather"] = 20 } },
    ["Acidum Rifle"] = { Materials = { ["Vampire Fang"] = 8, ["Leather"] = 10 } },
    ["Bizarre Revolver"] = { Materials = { ["Leather"] = 20, ["Angel Wings"] = 10, ["Magma Ore"] = 5 } },
    ["Cannon"] = { Materials = { ["Fish Tail"] = 5, ["Magma Ore"] = 5, ["Leather"] = 5 } },
    ["Dragon Trident"] = { Materials = { ["Dragon Scale"] = 10, ["Leather"] = 10 } },
    ["Dual Flintlock"] = { Materials = { ["Scrap Metal"] = 10, ["Magma Ore"] = 10 } },
    ["Dual-Headed Blade"] = { Materials = { ["Fish Tail"] = 12, ["Scrap Metal"] = 10 } },
    ["Flail"] = { Materials = { ["Vampire Fang"] = 10, ["Scrap Metal"] = 15 } },
    ["Gravity Blade"] = { Materials = { ["Meteorite"] = 3, ["Scrap Metal"] = 10 } },
    ["Longsword"] = { Materials = { ["Radioactive Material"] = 10, ["Scrap Metal"] = 10 } },
    ["Magma Blaster"] = { Materials = { ["Fish Tail"] = 10, ["Scrap Metal"] = 10 } },
    ["Pipe"] = { Materials = { ["Fish Tail"] = 12, ["Scrap Metal"] = 10 } },
    ["Refined Slingshot"] = { Materials = { ["Scrap Metal"] = 10, ["Angel Wings"] = 10 } },
    ["Soul Cane"] = { Materials = { ["Radioactive Material"] = 5, ["Leather"] = 20 } },
    ["Trident"] = { Materials = { ["Scrap Metal"] = 20, ["Magma Ore"] = 12 } },
    ["Wardens Sword"] = { Materials = { ["Magma Ore"] = 12, ["Leather"] = 10 } },
    ["Bazooka"] = { Materials = { ["Dark Fragment"] = 1, ["Dragon Scale"] = 15, ["Magma Ore"] = 10 } },
    ["Bisento"] = { Materials = { ["Scrap Metal"] = 15, ["Angel Wings"] = 12, ["Magma Ore"] = 10 } },
    ["Buddy Sword"] = { Materials = { ["Conjured Cocoa"] = 8, ["Mystic Droplet"] = 5, ["Leather"] = 25 } },
    ["Canvander"] = { Materials = { ["Dragon Scale"] = 6, ["Leather"] = 20 } },
    ["Dark Dagger"] = { Materials = { ["Dark Fragment"] = 1, ["Dragon Scale"] = 8, ["Scrap Metal"] = 10 } },
    ["Dragonheart"] = { Materials = { ["Blaze Ember"] = 10, ["Scrap Metal"] = 15, ["Magma Ore"] = 10 } },
    ["Dragonstorm"] = { Materials = { ["Dark Fragment"] = 1, ["Dragon Scale"] = 15, ["Magma Ore"] = 10 } },
    ["Fox Lamp"] = { Materials = { ["Azure Ember"] = 10, ["Scrap Metal"] = 15, ["Magma Ore"] = 10 } },
    ["Kabucha"] = { Materials = { ["Dragon Scale"] = 15, ["Vampire Fang"] = 3, ["Leather"] = 50 } },
    ["Koko"] = { Materials = { ["Vampire Fang"] = 10, ["Scrap Metal"] = 15 } },
    ["Midnight Blade"] = { Materials = { ["Ectoplasm"] = 40, ["Scrap Metal"] = 15 } },
    ["Oroshi"] = { Materials = { ["Mystic Droplet"] = 8, ["Leather"] = 10 } },
    ["Pole (1st Form)"] = { Materials = { ["Radioactive Material"] = 10, ["Scrap Metal"] = 20, ["Angel Wings"] = 10 } },
    ["Pole (2nd Form)"] = { Materials = { ["Fish Tail"] = 15, ["Mystic Droplet"] = 10, ["Scrap Metal"] = 12 } },
    ["Rengoku"] = { Materials = { ["Vampire Fang"] = 8, ["Magma Ore"] = 20, ["Scrap Metal"] = 15 } },
    ["Saber"] = { Materials = { ["Radioactive Material"] = 5, ["Scrap Metal"] = 10, ["Magma Ore"] = 10 } },
    ["Saishi"] = { Materials = { ["Mystic Droplet"] = 8, ["Leather"] = 10 } },
    ["Shark Anchor"] = { Materials = { ["Fish Tail"] = 10, ["Mystic Droplet"] = 5, ["Scrap Metal"] = 50 } },
    ["Shizu"] = { Materials = { ["Mystic Droplet"] = 8, ["Leather"] = 10 } },
    ["Spikey Trident"] = { Materials = { ["Conjured Cocoa"] = 8, ["Mystic Droplet"] = 5, ["Scrap Metal"] = 25 } },
    ["Tushita"] = { Materials = { ["Mini Tusk"] = 20, ["Leather"] = 6 } },
    ["Venom Bow"] = { Materials = { ["Meteorite"] = 1, ["Vampire Fang"] = 10, ["Scrap Metal"] = 10 } },
    ["Yama"] = { Materials = { ["Mini Tusk"] = 20, ["Leather"] = 6 } },
    ["Cursed Dual Katana"] = { Materials = { ["Demonic Wisp"] = 10, ["Mini Tusk"] = 10, ["Scrap Metal"] = 60 } },
    ["Dark Blade"] = { Materials = { ["Dark Fragment"] = 1, ["Dragon Scale"] = 15, ["Magma Ore"] = 10 } },
    ["Hallow Scythe"] = { Materials = { ["Demonic Wisp"] = 8, ["Bones"] = 800, ["Scrap Metal"] = 25 } },
    ["Skull Guitar"] = { Materials = { ["Dark Fragment"] = 1, ["Dragon Scale"] = 15, ["Magma Ore"] = 10 } },
    ["True Triple Katana"] = { Materials = { ["Dragon Scale"] = 5, ["Mystic Droplet"] = 20, ["Leather"] = 50 } }
}

function Recipes.GetInfo(itemName, category)
    if category == "Craft" then
        return Recipes.Craft[itemName]
    elseif category == "Upgrade" then
        return Recipes.Upgrade[itemName]
    end
    return Recipes.Craft[itemName] or Recipes.Upgrade[itemName]
end

function Recipes.GetList(category)
    local names = {}
    local target = category == "Upgrade" and Recipes.Upgrade or Recipes.Craft
    for name in pairs(target) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

function Recipes.GetMissing(itemName, getCountFn, category)
    local info = Recipes.GetInfo(itemName, category)
    if not info or not info.Materials then
        return nil, 0
    end
    for matName, reqAmount in pairs(info.Materials) do
        local owned = getCountFn and getCountFn(matName) or 0
        if owned < reqAmount then
            return matName, reqAmount - owned
        end
    end
    return nil, 0
end

return Recipes