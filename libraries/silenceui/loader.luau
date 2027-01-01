--[[
    SilenceUI loader

    local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/libraries/silenceui/loader.luau"))()

    Keeps SilenceUI in the executor workspace. Only this small file is fetched on every start; it lists
    the current revision of each file, and only files that changed are downloaded again.
    build.ps1 rewrites the list. Run it before committing changes to SilenceUI.
]]

local ROOT = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/libraries/silenceui/"

-- name = {revision, size in bytes}
local FILES = {
    -- files:start
    ["silenceui.luau"] = {"4295b42598", 265037},
    ["icons.luau"] = {"72d682f2a7", 92287},
    ["assets/brand-discord.png"] = {"fc7c8a0369", 1222},
    ["assets/brand-github.png"] = {"fa29921715", 1465},
    ["assets/glass-fillet.png"] = {"c88a3c0757", 423},
    ["assets/glass-ring.png"] = {"0ee3eecfac", 4115},
    ["assets/glass-round.png"] = {"64362fb131", 2533},
    ["assets/glass-shade.png"] = {"23f31d9450", 9171},
    ["assets/resize-handle.png"] = {"4f160f4a00", 826},
    ["assets/resize-handle-hover.png"] = {"be7e0ae838", 844},
    ["assets/squircle-large.png"] = {"f509492f16", 2502},
    ["assets/squircle-small.png"] = {"4bf2f18a78", 572},
    ["assets/window-close.png"] = {"93d64fa5ec", 518},
    ["assets/window-expand.png"] = {"98fc48ad94", 528},
    ["assets/window-minimize.png"] = {"1a9d8872a5", 345},
    ["assets/window-shrink.png"] = {"2aae2b694c", 475},
    -- files:end
}

local HttpService = game:GetService("HttpService")

local canCache = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    and type(isfolder) == "function" and type(makefolder) == "function"
if canCache then
    canCache = pcall(function()
        for _, folder in ipairs({"SilenceUI", "SilenceUI/assets"}) do
            if not isfolder(folder) then makefolder(folder) end
        end
        writefile("SilenceUI/test.txt", "ok")
        assert(readfile("SilenceUI/test.txt") == "ok")
    end)
end
-- Without working files everything is loaded from the web on every start, images when they are needed.
if not canCache then
    FILES = {["silenceui.luau"] = FILES["silenceui.luau"]}
end

local RECORD = "SilenceUI/versions.json"
local MAIN = "silenceui.luau"
local installed = {}
pcall(function()
    local data = HttpService:JSONDecode(readfile(RECORD))
    if type(data) == "table" then installed = data end
end)

-- Some executors cannot save .luau files. As .txt they stay in the workspace everywhere.
local function pathOf(name)
    return "SilenceUI/" .. string.gsub(name, "%.luau$", ".txt")
end

-- When GitHub is busy it answers with a short text instead of the file. That must never be kept as a picture.
local function isIntact(name, data)
    if type(data) ~= "string" then return false end
    if #data == FILES[name][2] then return true end
    if string.find(name, "%.png$") then return string.sub(data, 2, 4) == "PNG" and string.sub(data, -8, -5) == "IEND" end
    return #data > 1000 and loadstring(data) ~= nil
end

local function read(name)
    local ok, data = pcall(function()
        local path = pathOf(name)
        return isfile(path) and readfile(path)
    end)
    return ok and isIntact(name, data) and data or nil
end

-- SilenceUI saves files itself when they were missing here. Those have no revision yet, their size tells.
local function isInstalled(name)
    local data = read(name)
    if not data then return false end
    if installed[name] == nil then return #data == FILES[name][2] end
    return installed[name] == FILES[name][1]
end

local changed = false
local function saveRecord()
    if changed then pcall(function() writefile(RECORD, HttpService:JSONEncode(installed)) end) end
    changed = false
end

local function download(name, attempts)
    local problem
    for attempt = 1, attempts do
        local ok, data = pcall(function() return game:HttpGet(ROOT .. name) end)
        if ok and isIntact(name, data) then
            -- GitHub may serve an older copy for a few minutes. The size gives that away: keep what is
            -- there and try again on the next start.
            local isCurrent = #data == FILES[name][2]
            if (isCurrent or not read(name)) and pcall(writefile, pathOf(name), data) and isCurrent then
                installed[name] = FILES[name][1]
                changed = true
            end
            return data
        end
        problem = tostring(data)
        if attempt < attempts then task.wait(attempt) end
    end
    return nil, problem
end

-- One attempt each: what is still missing afterwards, SilenceUI loads by itself when it needs it.
local ASSET_SECONDS = 3
local waiting, isLate = 0, false
for name in pairs(FILES) do
    if name ~= MAIN and not isInstalled(name) then
        waiting += 1
        task.spawn(function()
            download(name, 1)
            waiting -= 1
            if isLate then saveRecord() end
        end)
    end
end

-- The library runs from memory and is downloaded here, because some executors cannot download in other
-- threads.
local main, problem = read(MAIN), nil
if not main or installed[MAIN] ~= FILES[MAIN][1] then
    local fresh
    fresh, problem = download(MAIN, 4)
    if fresh and (not main or #fresh == FILES[MAIN][2]) then main = fresh end
end

local deadline = os.clock() + ASSET_SECONDS
while waiting > 0 and os.clock() < deadline do task.wait() end
isLate = true
saveRecord()

local run = main and loadstring(main, "=SilenceUI")
if not run then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Silence", Text = "Download failed. Check your connection and execute again.", Duration = 10,
        })
    end)
    error("[SilenceUI] could not be downloaded: " .. string.sub(tostring(problem or main), 1, 200), 0)
end
return run()
