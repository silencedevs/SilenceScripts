local KEY = "SOT"
local KEY_FILE = "Silence/SilenceKey.txt"
local DISCORD = "https://discord.gg/9eFf93Kg8D"
local GITHUB = "https://github.com/silencedevs/SilenceScripts"
local ROOT = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/"
local IS_CHRISTMAS = os.time() < os.time({year = 2026, month = 12, day = 31, hour = 0})

local environment = type(getgenv) == "function" and getgenv() or _G

local function download(url)
    local problem
    for attempt = 1, 4 do
        local ok, source = pcall(function()
            return game:HttpGet(url)
        end)
        local run = ok and type(source) == "string" and loadstring(source)
        if run then
            return run
        end
        problem = source
        task.wait(attempt)
    end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Silence",
            Text = "Download failed. Check your connection and execute again.",
            Duration = 10,
        })
    end)
    error("[Silence]: Download failed: " .. string.sub(tostring(problem), 1, 200), 0)
end

local function import(path)
    return download(ROOT .. path)()
end

local function isValid(key)
    return type(key) == "string" and string.lower(key) == string.lower(KEY)
end

local function readKey()
    local ok, key = pcall(function()
        return isfile(KEY_FILE) and readfile(KEY_FILE)
    end)
    return ok and key or nil
end

local function saveKey(key)
    pcall(function()
        local folder = string.match(KEY_FILE, "^(.*)/")
        if not isfolder(folder) then
            makefolder(folder)
        end
        writefile(KEY_FILE, key)
    end)
end

local function start()
    import("Loader/Supported.luau")

    environment.Get = setmetatable({}, {
        __index = function(_, name)
            return game:GetService(name)
        end,
    })

    local url = environment.supported[game.PlaceId]
    if not url then
        return warn("[Silence]: Game not supported.")
    end
    download(url)()
end

if isValid(readKey()) then
    return start()
end

if environment.SilencePrompt then
    pcall(environment.SilencePrompt.Destroy)
end

local Library = import("libraries/silenceui/loader.luau")
local loaded, texts = pcall(import, "Loader/Texts.luau")
texts = loaded and texts or {}

environment.SilencePrompt = Library:CreateKeyPrompt({
    Title = "Silence",
    Description = "Enter the key to use Silence.",
    Logo = ROOT .. (IS_CHRISTMAS and "assets/silence-logo-christmas.png" or "assets/silence-logo-square.png"),
    Accent = Color3.fromHex("E5242A"),
    Greetings = texts.Greetings,
    Translations = texts.Translations,
    Button = "Execute Silence",
    Footer = "Made with ♥ by the Silence Team",
    Link = {
        Title = "Get Key",
        Icon = "discord",
        Color = Color3.fromHex("5865F2"),
        Link = DISCORD,
    },
    Source = {
        Title = "GitHub",
        Icon = "github",
        Color = Color3.fromHex("24292F"),
        Link = GITHUB,
    },
    Validate = isValid,
    Callback = function(key)
        saveKey(key)
        start()
    end,
})
