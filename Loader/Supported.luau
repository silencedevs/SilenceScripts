--[[
    Silence - Our Games
]]

local environment = type(getgenv) == "function" and getgenv() or _G
local SCRIPTS = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/Scripts/"

local GAMES = {
    {
        Name = "Muscle Legends",
        Universe = 1268927906,
        Places = {3623096087, 128961042655020},
        Script = "MuscleLegends/MuscleLegends.luau",
    },
    {
        Name = "Steal An Egg",
        Universe = 10563114921,
        Places = {107778070777162},
        Script = "StealAnEgg/StealAnEgg.luau",
    },
    {
        Name = "Snipe For Animals",
        Universe = 10776692342,
        Places = {134649509355224},
        Script = "SnipeForAnimals/SnipeForAnimals.luau",
    },
    {
        Name = "Anime Pixel Legends",
        Universe = 10774764208,
        Places = {127888232241302},
        Script = "AnimePixelLegends/AnimePixelLegends.luau",
    },
    {
        Name = "Chop a Tree and Grow an Egg",
        Universe = 10774649708,
        Places = {86473586185495},
        Script = "ChopATree/ChopATree.luau",
    },
    {
        Name = "Tap Simulator Reborn",
        Universe = 10629695169,
        Places = {72858262610964},
        Script = "TapSimulatorReborn/TapSimulatorReborn.luau",
    },
    {
        Name = "Tap Simulator",
        Universe = 8779464785,
        Places = {75992362647444},
        Script = "TapSimulator/Main.luau",
        Outdated = true,
    },
}

environment.supported = {}
for _, entry in ipairs(GAMES) do
    for _, place in ipairs(entry.Places) do
        environment.supported[place] = SCRIPTS .. entry.Script
    end
end

return GAMES
