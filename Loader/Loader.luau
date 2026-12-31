local KEY = "SLNC"
local KEY_FILE = "Silence/SilenceKey.txt"
local DISCORD = "https://discord.gg/9eFf93Kg8D"
local GITHUB = "https://github.com/silencedevs/SilenceScripts"
local ROOT = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/"
local SCRIPTS = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/"
local SEASONS = {
    {Logo = "new-year", From = "12-31", To = "12-31"},
    {Logo = "new-year", From = "01-01", To = "01-02"},
    {Logo = "valentines-day", From = "02-14", To = "02-14"},
    {Logo = "lunar-new-year", From = "2027-02-06", To = "2027-02-07"},
    {Logo = "ramadan", From = "2027-02-08", To = "2027-03-10"},
    {Logo = "st-patricks-day", From = "03-17", To = "03-17"},
    {Logo = "easter", From = "2027-03-26", To = "2027-03-29"},
    {Logo = "april-fools", From = "04-01", To = "04-01"},
    {Logo = "birthday", From = "05-28", To = "05-28"},
    {Logo = "pride", From = "06-01", To = "06-30"},
    {Logo = "independence-day", From = "07-04", To = "07-04"},
    {Logo = "diwali", From = "2027-10-29", To = "2027-10-29"},
    {Logo = "halloween", From = "10-01", To = "10-31"},
    {Logo = "thanksgiving", From = "2027-11-25", To = "2027-11-25"},
    {Logo = "christmas", From = "12-01", To = "12-30"},
}

local environment = type(getgenv) == "function" and getgenv() or _G

local DOWNLOAD_SECONDS = 8
local FRESH_SECONDS = 0.5
local CACHE = "Silence/Cache/"
local SCRIPT_FILE = "Silence/Script" .. game.PlaceId .. ".txt"
local downloads = {}
environment.SilenceDownloads = downloads

local function save(file, text)
    pcall(function()
        local path = ""
        for folder in string.gmatch(file, "([^/]+)/") do
            path ..= folder
            if not isfolder(path) then
                makefolder(path)
            end
            path ..= "/"
        end
        writefile(file, text)
    end)
end

local function prepare(url)
    local file = CACHE .. string.sub(string.gsub(url, "[^%w]", "_"), -80) .. ".txt"
    local prepared = {StartedAt = os.clock()}
    downloads[url] = prepared
    pcall(function()
        prepared.Cached = isfile(file) and readfile(file) or nil
    end)
    task.spawn(function()
        local ok, source = pcall(function()
            return game:HttpGet(url)
        end)
        local isUsable = ok and type(source) == "string" and (source == prepared.Cached or loadstring(source) ~= nil)
        prepared.Source = isUsable and source or nil
        prepared.Finished = true
        if isUsable and source ~= prepared.Cached then
            save(file, source)
        end
    end)
end

local function takePrepared(url)
    local prepared = downloads[url]
    if not prepared then
        return nil
    end
    local deadline = prepared.StartedAt + (prepared.Cached and FRESH_SECONDS or DOWNLOAD_SECONDS)
    while not prepared.Finished and os.clock() < deadline do
        task.wait()
    end
    downloads[url] = nil
    return prepared.Source or prepared.Cached
end

local function download(url)
    local prepared = takePrepared(url)
    local ready = prepared and loadstring(prepared)
    if ready then
        return ready
    end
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

local function lastScript()
    local ok, url = pcall(function()
        return isfile(SCRIPT_FILE) and readfile(SCRIPT_FILE)
    end)
    return ok and type(url) == "string" and string.sub(url, 1, #SCRIPTS) == SCRIPTS and url or nil
end

local function seasonLogo()
    local date = os.date("*t")
    local today = string.format("%04d-%02d-%02d", date.year, date.month, date.day)
    for _, season in SEASONS do
        local day = string.sub(today, -#season.From)
        if day >= season.From and day <= season.To then
            return ROOT .. "assets/silence-logo-" .. season.Logo .. ".png"
        end
    end
    return ROOT .. "assets/silence-logo-square.png"
end

environment.SilenceLogo = seasonLogo()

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
    if url ~= lastScript() then
        save(SCRIPT_FILE, url)
    end
    download(url)()
end

prepare(ROOT .. "Loader/Supported.luau")
prepare(ROOT .. "libraries/silenceui/loader.luau")
prepare(ROOT .. "Loader/Texts.luau")

if isValid(readKey()) then
    local url = lastScript()
    if url then
        prepare(url)
    end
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
    Logo = environment.SilenceLogo,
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
        save(KEY_FILE, key)
        start()
    end,
})
