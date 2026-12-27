-- SilenceUI example. Nothing in here touches the game.
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/libraries/silenceui/loader.luau"))()

-- Running the example again replaces the old window.
local shared = (type(getgenv) == "function" and getgenv()) or _G
if shared.SilenceUIDemo then
    pcall(function() shared.SilenceUIDemo:Destroy() end)
end

---------------------------------------------------------------- your own theme

Library:AddTheme("Midnight", {
    Base = "Dark",
    Window = Color3.fromHex("10131F"),
    Sidebar = Color3.fromHex("171B2B"),
    Card = Color3.fromHex("1B2033"),
    Glass = Color3.fromHex("1D2338"),
    Separator = Color3.fromHex("2C334C"),
    Fill = Color3.fromHex("353D59"),
    SwitchOff = Color3.fromHex("475070"),
})

---------------------------------------------------------------- translations

-- The script itself is written in English; the original text is the key. Texts that are missing here
-- stay English. Instead of a table, AddTranslations also takes the address of a JSON file.
Library:AddTranslations({
    de = {
        ["Automation"] = "Automatik",
        ["Auto Farm"] = "Automatisch farmen",
        ["Auto Rebirth"] = "Automatische Wiedergeburt",
        ["Rock"] = "Stein",
        ["Tiny Rock"] = "Kleiner Stein",
        ["Punching Rock"] = "Schlagstein",
        ["Large Rock"] = "Großer Stein",
        ["Golden Rock"] = "Goldener Stein",
        ["Frozen Rock"] = "Gefrorener Stein",
        ["Mystic Rock"] = "Mystischer Stein",
        ["Collect Chests"] = "Truhen einsammeln",
        ["Example only: nothing here touches the game."] = "Nur ein Beispiel: Hier wird nichts im Spiel verändert.",
        ["This is a notification. Swipe it away or tap a button."] = "Das ist eine Mitteilung. Wisch sie weg oder tippe auf einen Button.",
        ["Later"] = "Später",
        ["Show Pets"] = "Pets zeigen",
        ["Tuning"] = "Einstellungen",
        ["Walk Speed"] = "Laufgeschwindigkeit",
        ["Volume"] = "Lautstärke",
        ["Delay"] = "Verzögerung",
        ["Fast"] = "Schnell",
        ["Slow"] = "Langsam",
        ["Player Name"] = "Spielername",
        ["Username"] = "Benutzername",
        ["Eggs"] = "Eier",
        ["Blue Crystal"] = "Blauer Kristall",
        ["Green Crystal"] = "Grüner Kristall",
        ["Frost Crystal"] = "Frostkristall",
        ["Mythical Crystal"] = "Mythischer Kristall",
        ["Auto Open"] = "Automatisch öffnen",
        ["Opens the selected eggs"] = "Öffnet die ausgewählten Eier",
        ["Icons are Lucide names. Find one on lucide.dev and paste its name."] = "Icons sind Namen von Lucide. Such dir auf lucide.dev eins aus und füge den Namen ein.",
    },
})

---------------------------------------------------------------- window

local window = Library:CreateWindow({
    Title = "Silence",
    Description = "SilenceUI Example",
    Folder = "Example",
    Logo = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/assets/silence-logo-square.png",
    ToggleKey = Enum.KeyCode.RightShift,
    -- Hidden search words by title. The search also forgives typing errors and knows every translation.
    Keywords = {
        ["Auto Farm"] = "grind, afk, automatic",
        ["Walk Speed"] = "run, fast, movement",
    },
    -- One of these is picked at random. Without a list for the player's language, "en" is used.
    Greetings = {
        en = {
            Any = {
                "Welcome back, {name}",
                "Ready, {name}?",
            },
            Night = {
                "Still up, {name}?",
                "One more round, {name}?",
            },
            Friday = "Happy Friday, {name}",
        },
        de = {
            Any = {
                "Willkommen zurück, {name}",
                "Bereit, {name}?",
            },
            Night = {
                "Noch wach, {name}?",
                "Noch eine Runde, {name}?",
            },
            Friday = "Endlich Freitag, {name}",
        },
    },
})
shared.SilenceUIDemo = window

-- Buttons at the top right. A link is copied, since Roblox cannot open a browser.
window:AddButton({
    Icon = "discord",
    Title = "Discord",
    Color = Color3.fromHex("5865F2"),
    Link = "https://discord.gg/9eFf93Kg8D",
})

window:AddButton({
    Icon = "github",
    Title = "GitHub",
    Color = Color3.fromHex("24292F"),
    Link = "https://github.com/silencedevs/SilenceScripts",
})

---------------------------------------------------------------- farming

local farming = window:Tab({
    Title = "Farming",
    Icon = "dumbbell",
    Color = Color3.fromHex("FF8D28"),
})

local automation = farming:Section({
    Title = "Automation",
    Description = "Example only: nothing here touches the game.",
})

automation:Switch({
    Title = "Auto Farm",
    Icon = "zap",
    Color = Color3.fromHex("FFB800"),
    Default = true,
    Callback = function(enabled)
        print("Auto Farm:", enabled)
    end,
})

automation:Switch({
    Title = "Auto Rebirth",
    Icon = "refresh-cw",
    Color = Color3.fromHex("34C759"),
})

automation:Dropdown({
    Title = "Rock",
    Icon = "gem",
    Color = Color3.fromHex("00C0E8"),
    Default = "Golden Rock",
    Values = {
        "Tiny Rock",
        "Punching Rock",
        "Large Rock",
        "Golden Rock",
        "Frozen Rock",
        "Mystic Rock",
    },
    Callback = function(rock)
        print("Rock:", rock)
    end,
})

automation:Button({
    Title = "Collect Chests",
    Callback = function()
        window:Notify({
            Title = "Collect Chests",
            Text = "This is a notification. Swipe it away or tap a button.",
            Icon = "gift",
            Color = Color3.fromHex("FF8D28"),
            Duration = 6,
            Buttons = {
                {
                    Title = "Later",
                },
                {
                    Title = "Show Pets",
                    Callback = function()
                        window:SelectTab(window.Tabs[2])
                    end,
                },
            },
        })
    end,
})

local tuning = farming:Section({
    Title = "Tuning",
})

tuning:Slider({
    Title = "Walk Speed",
    Min = 16,
    Max = 200,
    Default = 80,
    Left = "turtle",
    Right = "rabbit",
    Callback = function(speed)
        print("Walk Speed:", speed)
    end,
})

tuning:Slider({
    Title = "Volume",
    Min = 0,
    Max = 100,
    Default = 40,
    Suffix = "%",
    Left = "volume-1",
    Right = "volume-2",
})

tuning:Slider({
    Title = "Delay",
    Min = 0,
    Max = 5,
    Step = 0.1,
    Default = 1,
    Suffix = " s",
    Left = "Fast",
    Right = "Slow",
})

tuning:Textbox({
    Title = "Player Name",
    Placeholder = "Username",
    Callback = function(name)
        print("Player Name:", name)
    end,
})

---------------------------------------------------------------- pets

local pets = window:Tab({
    Title = "Pets",
    Icon = "paw-print",
    Color = Color3.fromHex("FF2D55"),
})

local eggs = pets:Section({
    Title = "Eggs",
})

eggs:Dropdown({
    Title = "Eggs",
    Multi = true,
    Values = {
        "Blue Crystal",
        "Green Crystal",
        "Frost Crystal",
        "Mythical Crystal",
    },
})

eggs:Switch({
    Title = "Auto Open",
    Description = "Opens the selected eggs",
})

---------------------------------------------------------------- teleport

local teleport = window:Tab({
    Title = "Teleport",
    Icon = "map-pin",
    Color = Color3.fromHex("34C759"),
})

teleport:Section({}):Paragraph({
    Text = "Icons are Lucide names. Find one on lucide.dev and paste its name.",
})

---------------------------------------------------------------- built-in tabs

window:AddConfigTab()
window:AddAppearanceTab()
