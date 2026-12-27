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
    ["silenceui.luau"] = {"ae711b5b63", 201278},
    ["icons.luau"] = {"72d682f2a7", 92287},
    ["assets/brand-discord.png"] = {"fc7c8a0369", 1222},
    ["assets/brand-github.png"] = {"fa29921715", 1465},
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
-- Without working files everything is loaded from the web on every start.
if not canCache then
    return loadstring(game:HttpGet(ROOT .. "silenceui.luau"), "=SilenceUI")()
end

local RECORD = "SilenceUI/versions.json"
local installed = {}
if isfile(RECORD) then
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(RECORD)) end)
    if ok and type(data) == "table" then installed = data end
end

local waiting, changed = 0, false
for name, info in pairs(FILES) do
    local path, revision, size = "SilenceUI/" .. name, info[1], info[2]
    if installed[name] ~= revision or not isfile(path) then
        waiting += 1
        task.spawn(function()
            local ok, data = pcall(function() return game:HttpGet(ROOT .. name) end)
            -- GitHub may serve an older copy for a few minutes. The size gives that away: keep what is
            -- there and try again on the next start.
            if ok and #data == size then
                if pcall(writefile, path, data) then
                    installed[name] = revision
                    changed = true
                end
            elseif not isfile(path) and ok and not string.find(data, "^404") then
                pcall(writefile, path, data)
            end
            waiting -= 1
        end)
    end
end

local deadline = os.clock() + 20
while waiting > 0 and os.clock() < deadline do task.wait() end
if changed then pcall(function() writefile(RECORD, HttpService:JSONEncode(installed)) end) end

assert(isfile("SilenceUI/silenceui.luau"), "[SilenceUI] could not be downloaded, check your connection")
return assert(loadstring(readfile("SilenceUI/silenceui.luau"), "=SilenceUI"))()
