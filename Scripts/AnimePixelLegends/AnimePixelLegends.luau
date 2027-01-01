local LINKS = {
    Root = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/",
    Discord = "https://discord.gg/9eFf93Kg8D",
    GitHub = "https://github.com/silencedevs/SilenceScripts",
}
local VERSION = "1.0.0"

local COLORS = {
    Blue = Color3.fromHex("0088FF"),
    Cyan = Color3.fromHex("00C0E8"),
    Green = Color3.fromHex("34C759"),
    Yellow = Color3.fromHex("FFB800"),
    Orange = Color3.fromHex("FF8D28"),
    Red = Color3.fromHex("FF383C"),
    Purple = Color3.fromHex("6155F5"),
    Gray = Color3.fromHex("8E8E93"),
}

local Services = {
    GuiService = game:GetService("GuiService"),
    HttpService = game:GetService("HttpService"),
    LinkingService = game:GetService("LinkingService"),
    NetworkClient = game:GetService("NetworkClient"),
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    TeleportService = game:GetService("TeleportService"),
    UserInputService = game:GetService("UserInputService"),
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceAnimePixelLegends then
    Environment.SilenceAnimePixelLegends:Destroy()
end

local CLEANUP_SECONDS = 30
local Script = {}

function Script:WaitForCleanup()
    local deadline = os.clock() + CLEANUP_SECONDS
    while not self.Finished and os.clock() < deadline do
        task.wait()
    end
end

function Script:Destroy()
    if self.Destroyed then
        self:WaitForCleanup()
        return
    end
    self.Destroyed = true
    if self.Shutdown then
        pcall(self.Shutdown, self)
    end
    self.Finished = true
    if Environment.SilenceAnimePixelLegends == self then
        Environment.SilenceAnimePixelLegends = nil
    end
end

Environment.SilenceAnimePixelLegends = Script

local Downloads = Environment.SilenceDownloads or {}
Environment.SilenceDownloads = nil
for _, path in {"libraries/silenceui/loader.luau", "Loader/Texts.luau"} do
    local url = LINKS.Root .. path
    if not Downloads[url] then
        local download = {}
        Downloads[url] = download
        task.spawn(function()
            local success, source = pcall(game.HttpGet, game, url)
            download.Source = success and source or nil
            download.Finished = true
        end)
    end
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local LocalPlayer = Services.Players.LocalPlayer

if _G.SilenceAnimePixelLegendsRuntime then
    pcall(_G.SilenceAnimePixelLegendsRuntime.Destroy, _G.SilenceAnimePixelLegendsRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Data = {},
    Modes = {},
    Control = {},
    WorldBoss = {},
    Arena = {},
    Rush = {},
    Elements = {},
    Story = {},
    Raids = {},
    Summon = {},
    Heroes = {},
    Gear = {},
    Crests = {},
    Pets = {},
    Food = {},
    Rewards = {},
    Codes = {},
    Guild = {},
    Tavern = {},
    Stats = {},
    Servers = {},
    Protection = {},
    AntiLag = {},
    Reconnect = {},
}

local function waitUntil(seconds, condition)
    local deadline = os.clock() + seconds
    while not condition() do
        if os.clock() >= deadline then
            return false
        end
        task.wait()
    end
    return true
end

function Modules.Errors:Report(name, message)
    self.Last = `{name}: {message}`
end

function Modules.Errors:Describe()
    local known, executor = pcall(identifyexecutor)
    return `{self.Last}\nSilence {VERSION}, {known and executor or "unknown executor"}`
end

local setIdentity = setthreadidentity or setidentity or setthreadcontext
local hasIdentity, IDENTITY = pcall(getthreadidentity or getidentity or getthreadcontext)
hasIdentity = hasIdentity and type(IDENTITY) == "number" and IDENTITY >= 3 and pcall(setIdentity, IDENTITY)

function Modules.Errors:Guard(name, callback, ...)
    if hasIdentity then
        setIdentity(IDENTITY)
    end
    local success, result = pcall(callback, ...)
    if not success then
        self:Report(name, result)
    end
    return success, result
end

local Scope = {}
Scope.__index = Scope

function Scope.new(parent)
    local scope = setmetatable({Items = {}}, Scope)
    if parent then
        parent:Add(function()
            scope:Clean()
        end)
    end
    return scope
end

function Scope:Add(cleanup)
    if self.Closed then
        cleanup()
    else
        table.insert(self.Items, cleanup)
    end
end

function Scope:Remove(cleanup)
    local index = table.find(self.Items, cleanup)
    if index then
        table.remove(self.Items, index)
    end
end

function Scope:Connect(signal, callback)
    local connection = signal:Connect(callback)
    self:Add(function()
        connection:Disconnect()
    end)
    return connection
end

function Scope:Spawn(callback, ...)
    local thread
    local isFinished = false
    local function stop()
        if thread ~= coroutine.running() then
            pcall(task.cancel, thread)
        end
    end
    thread = task.spawn(function(...)
        callback(...)
        isFinished = true
        self:Remove(stop)
    end, ...)
    if not isFinished then
        self:Add(stop)
    end
    return thread
end

function Scope:Loop(name, interval, callback)
    local isActive = true
    self:Add(function()
        isActive = false
    end)
    return self:Spawn(function()
        while isActive do
            Modules.Errors:Guard(name, callback)
            task.wait(interval)
        end
    end)
end

function Scope:Override(instance, property, value)
    local original = instance[property]
    local function apply()
        local current = instance[property]
        if current ~= value then
            original = current
            instance[property] = value
        end
    end
    local connection = instance:GetPropertyChangedSignal(property):Connect(apply)
    apply()
    self:Add(function()
        connection:Disconnect()
        instance[property] = original
    end)
end

function Scope:Clean()
    local items = self.Items
    self.Items = {}
    for index = #items, 1, -1 do
        Modules.Errors:Guard("Cleanup", items[index])
    end
end

function Scope:Close()
    self.Closed = true
    self:Clean()
end

local Root = Scope.new()

local NUMBER_SUFFIXES = {
    {1e33, "Dc"},
    {1e30, "No"},
    {1e27, "Oc"},
    {1e24, "Sp"},
    {1e21, "Sx"},
    {1e18, "Qi"},
    {1e15, "Qa"},
    {1e12, "T"},
    {1e9, "B"},
    {1e6, "M"},
    {1e3, "K"},
}

function Modules.Format.Number(value)
    local size = math.abs(value)
    for _, suffix in NUMBER_SUFFIXES do
        if size >= suffix[1] then
            return string.format("%.2f%s", value / suffix[1], suffix[2])
        end
    end
    return tostring(math.floor(value))
end

function Modules.Format.Duration(seconds)
    seconds = math.floor(seconds)
    local days = seconds // 86400
    local clock = string.format("%02d:%02d:%02d", seconds % 86400 // 3600, seconds % 3600 // 60, seconds % 60)
    return days > 0 and `{days}d {clock}` or clock
end

local AFK_SECONDS = 300

function Modules.Protection:StayAwake()
    local clicked = pcall(function()
        Services.VirtualUser:CaptureController()
        Services.VirtualUser:ClickButton2(Vector2.zero)
    end)
    local pressed = pcall(function()
        local input = game:GetService("VirtualInputManager")
        input:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
        input:SendKeyEvent(false, Enum.KeyCode.F15, false, game)
    end)
    pressed = pressed or pcall(function()
        mousemoverel(1, 0)
        mousemoverel(-1, 0)
    end)
    if not clicked and not pressed then
        Modules.Errors:Report("Anti AFK", "Your executor does not allow it, use its own anti AFK")
    end
end

function Modules.Protection:StartAntiAfk()
    Root:Connect(LocalPlayer.Idled, function()
        self:StayAwake()
    end)
    Root:Spawn(function()
        while true do
            task.wait(AFK_SECONDS)
            self:StayAwake()
        end
    end)
end

local RECONNECT = {
    Delay = 10,
    Retry = 30,
    DropSeconds = 2,
    ResumeSeconds = 180,
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceAnimePixelLegends then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
}

Modules.Reconnect.Scope = Scope.new(Root)
Modules.Reconnect.Link = ""

function Modules.Reconnect:ParseLink()
    local link = string.match(self.Link, "^%s*(.-)%s*$")
    if link == "" then
        return nil, true
    end
    local path = string.match(link, "^https?://www%.roblox%.com(/.+)$") or string.match(link, "^https?://roblox%.com(/.+)$")
    if not path then
        return nil, false
    end
    local linkCode = string.match(path, "[?&]privateServerLinkCode=([%w_-]+)")
    if linkCode then
        return `roblox://placeId={game.PlaceId}&linkCode={linkCode}`, true
    end
    local shareCode = string.match(path, "[?&]code=([%w_-]+)")
    if shareCode and string.find(path, "type=Server", 1, true) then
        return `roblox://navigation/share_links?code={shareCode}&type=Server`, true
    end
    return nil, false
end

function Modules.Reconnect:Queue()
    local queue = queue_on_teleport or queueonteleport
    if not self.IsQueued and type(queue) == "function" then
        self.IsQueued = pcall(queue, RECONNECT.Queued)
    end
end

function Modules.Reconnect:Join()
    self:Remember()
    self:Queue()
    local url = self:ParseLink()
    if url and Modules.Errors:Guard("Private Server Link", Services.LinkingService.OpenUrl, Services.LinkingService, url) then
        return
    end
    Services.TeleportService:Teleport(game.PlaceId, LocalPlayer)
end

function Modules.Reconnect:IsDisconnected(message)
    local success, kind = pcall(Services.GuiService.GetErrorType, Services.GuiService)
    if success then
        return kind == Enum.ConnectionError.DisconnectErrors
    end
    return type(message) == "string" and message ~= ""
end

function Modules.Reconnect:Check(message)
    if self.Active or not self:IsDisconnected(message) then
        return
    end
    self.Active = true
    self.Scope:Spawn(function()
        task.wait(RECONNECT.Delay)
        while true do
            Modules.Errors:Guard("Auto Reconnect", self.Join, self)
            task.wait(RECONNECT.Retry)
        end
    end)
end

function Modules.Reconnect:SetEnabled(enabled)
    self.Scope:Clean()
    self.Active = false
    if enabled then
        self.Scope:Connect(LocalPlayer.OnTeleport, function(state)
            if state == Enum.TeleportState.Started then
                self:Remember()
                self:Queue()
            end
        end)
        pcall(function()
            self.Scope:Connect(Services.GuiService.ErrorMessageChanged, function(message)
                Modules.Errors:Guard("Auto Reconnect", self.Check, self, message)
            end)
        end)
        Modules.Errors:Guard("Auto Reconnect", function()
            self.Scope:Connect(Services.NetworkClient.ChildRemoved, function()
                task.wait(RECONNECT.DropSeconds)
                Modules.Errors:Guard("Auto Reconnect", self.Check, self, "Disconnected")
            end)
        end)
        Modules.Errors:Guard("Auto Reconnect", self.Check, self)
    end
end

local HOP = {
    ServerList = `https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?excludeFullGames=true&limit=100&sortOrder=`,
    Attempts = 5,
    Timeout = 20,
}

function Modules.Servers:Read(order, found)
    local success, body = pcall(game.HttpGet, game, HOP.ServerList .. order)
    local list = success and Services.HttpService:JSONDecode(body)
    for _, server in list and list.data or {} do
        local isOpen = server.playing and server.playing < server.maxPlayers
        if isOpen and server.id ~= game.JobId then
            found[server.id] = server
        end
    end
end

function Modules.Servers:List()
    local found = {}
    self:Read("Asc", found)
    self:Read("Desc", found)
    local servers = {}
    for _, server in found do
        table.insert(servers, server)
    end
    return servers
end

function Modules.Servers.PickRandom(servers)
    return math.random(#servers)
end

function Modules.Servers.PickSmallest(servers)
    local best = 1
    for index, server in servers do
        local current = servers[best]
        local isCloser = server.playing == current.playing and (server.ping or math.huge) < (current.ping or math.huge)
        if server.playing < current.playing or isCloser then
            best = index
        end
    end
    return best
end

function Modules.Servers:Join(server)
    local failed = false
    local connection = Services.TeleportService.TeleportInitFailed:Connect(function(player)
        failed = failed or player == LocalPlayer
    end)
    local success = pcall(Services.TeleportService.TeleportToPlaceInstance, Services.TeleportService, game.PlaceId, server.id, LocalPlayer)
    if success then
        waitUntil(HOP.Timeout, function()
            return failed
        end)
    end
    connection:Disconnect()
    return success and not failed
end

function Modules.Servers:TryServers(choose)
    local servers = self:List()
    for _ = 1, math.min(HOP.Attempts, #servers) do
        if self:Join(table.remove(servers, choose(servers))) then
            return true
        end
    end
    return false
end

function Modules.Servers:Hop(choose)
    self.IsHopping = true
    local success, joined = pcall(self.TryServers, self, choose)
    self.IsHopping = false
    return success and joined
end

local MODULE_TIMEOUT = 10

local function requireModule(module)
    local success, result = pcall(require, module)
    if not success and hasIdentity then
        pcall(setIdentity, 2)
        success, result = pcall(require, module)
        pcall(setIdentity, IDENTITY)
    end
    return assert(success and result, result)
end

local function loadModule(path)
    local success, result = Modules.Errors:Guard("Game", function()
        local instance = Services.ReplicatedStorage
        for name in string.gmatch(path, "[^/]+") do
            instance = assert(instance:WaitForChild(name, MODULE_TIMEOUT), `{path} is missing`)
        end
        return requireModule(instance)
    end)
    return success and result or nil
end

local function findModule(path)
    local instance = Services.ReplicatedStorage
    for name in string.gmatch(path, "[^/]+") do
        instance = instance and instance:FindFirstChild(name)
    end
    return instance and loadModule(path)
end

local Folders = {
    Remotes = Services.ReplicatedStorage:WaitForChild("Remotes"),
}

local Game = {
    Data = loadModule("Client/PlayerData"),
    Clock = loadModule("Shared/ServerClock"),
    Meta = loadModule("Shared/Meta"),
    Defs = loadModule("Shared/Defs"),
    Balance = loadModule("Shared/Balance"),
    Story = loadModule("Shared/Story"),
    Raid = loadModule("Shared/Raid"),
    Equip = loadModule("Shared/Equip"),
    Crests = loadModule("Shared/Crests"),
    Pets = loadModule("Shared/Pets"),
    Rush = findModule("Shared/BossRush"),
    Elements = findModule("Shared/Elements"),
    ElemRush = findModule("Shared/ElemRush"),
    WorldBoss = findModule("Shared/WorldBoss"),
    Arena = findModule("Shared/ArenaSeason"),
    Ramen = findModule("Shared/Ramen"),
    Tavern = findModule("Shared/Tavern"),
    Guild = findModule("Shared/Guild"),
    Index = findModule("Shared/ItemIndex"),
    Mail = findModule("Shared/Mail"),
    Crown = findModule("Shared/CrownTrack"),
}
Game.IsSupported = true
for _, name in {"Data", "Clock", "Meta", "Defs", "Balance", "Story", "Raid", "Equip", "Crests", "Pets"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local ASK_SECONDS = 15
local POWER_SECONDS = 2
local LEVEL_SHARE = 0.7

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function ask(name, ...)
    local remote = assert(Folders.Remotes:FindFirstChild(name), `{name} is missing`)
    local arguments = table.pack(...)
    local results
    task.spawn(function()
        results = table.pack(pcall(remote.InvokeServer, remote, table.unpack(arguments, 1, arguments.n)))
    end)
    waitUntil(ASK_SECONDS, function()
        return results ~= nil
    end)
    if not results or not results[1] then
        return nil
    end
    return results[2], results[3], results[4]
end

local function request(name, ...)
    local reply = ask(name, ...)
    pause()
    if type(reply) == "table" and reply.ok then
        return reply
    end
    return nil, type(reply) == "table" and reply.msg or nil
end

local function send(name, ...)
    local remote = assert(Folders.Remotes:FindFirstChild(name), `{name} is missing`)
    remote:FireServer(...)
end

local function shadow(data, changes)
    return setmetatable(changes, {__index = data})
end

local function replaced(list, key, value)
    local copy = table.clone(list or {})
    copy[key] = value
    return copy
end

local function selected(titles)
    local set = {}
    for _, title in titles do
        set[title] = true
    end
    return set
end

function Modules.Data:Save()
    return Game.Data.Get()
end

function Modules.Data:Now()
    return Game.Clock.Now()
end

function Modules.Data:Day()
    return self:Now() // 86400
end

function Modules.Data:IsReady()
    local data = self:Save()
    return Game.Data.IsLoaded() and data.tut == 2 and #(data.team or {}) > 0
end

function Modules.Data:Number(name)
    local value = self:Save()[name]
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:Power()
    if os.clock() - (self.PowerAt or -math.huge) > POWER_SECONDS then
        self.PowerAt = os.clock()
        self.LastPower = Game.Meta.TeamPower(self:Save()) or 0
    end
    return self.LastPower
end

function Modules.Data:HeroPower(key, data)
    local success, power = pcall(function()
        return Game.Meta.Power(Game.Meta.FighterStats(data or self:Save(), key))
    end)
    return success and power or 0
end

function Modules.Data:Team()
    local team = table.clone(self:Save().team or {})
    local powers = {}
    for _, key in team do
        powers[key] = self:HeroPower(key)
    end
    table.sort(team, function(a, b)
        return powers[a] > powers[b]
    end)
    return team
end

function Modules.Data:Option(name, value)
    local options = self:Save().opts or {}
    if options[name] ~= value then
        send("Setting", "opt", {name, value})
        pause()
    end
end

function Modules.Data:HeroName(key)
    local form = key and Game.Defs.Form(key, false)
    return form and form.name or key
end

local MODES = {
    StartSeconds = 15,
    FightSeconds = 900,
    LeaveSeconds = 12,
    KnownSeconds = 45,
    Courage = 0.85,
    Growth = 1.08,
    Keys = {"raid", "duel", "gboss", "arena", "rush", "story", "erush", "dg", "secret"},
    Ends = {
        storyend = "story",
        raidend = "raid",
        rushend = "rush",
        erushend = "erush",
        arenaend = "arena",
        gbossend = "gboss",
    },
}

Modules.Modes.Losses = {}
Modules.Modes.Times = {}
Modules.Modes.Wins = {}
Modules.Modes.StartedAt = os.clock()

function Modules.Modes:Read(payload)
    local current
    for _, key in MODES.Keys do
        if payload[key] then
            current = key
            break
        end
    end
    self.Current = current
    self.IsKnown = true
    if current ~= "secret" then
        self.HasOffer = false
    end
end

function Modules.Modes:OnEvent(kind, payload)
    if type(payload) ~= "table" then
        payload = {}
    end
    if kind == "state" or kind == "wave" then
        self:Read(payload)
    elseif MODES.Ends[kind] then
        self.Ended = {
            Key = MODES.Ends[kind],
            Payload = payload,
        }
    elseif kind == "secret" then
        self.HasOffer = payload.op == "offer"
    elseif kind == "secretend" then
        self.HasOffer = false
        if payload.win then
            self.Wins.Secret = (self.Wins.Secret or 0) + 1
        end
    elseif kind == "rvoffer" and payload.op == "offer" and self.IsPlaying then
        Root:Spawn(function()
            pause()
            ask("Revive", "giveup")
        end)
    elseif kind == "rushwin" and self.IsPlaying then
        Root:Spawn(function()
            Modules.Errors:Guard("Auto Boss Rush", Modules.Rush.Decide, Modules.Rush, payload)
        end)
    end
end

function Modules.Modes:Start()
    Root:Connect(Folders.Remotes:WaitForChild("Battle").OnClientEvent, function(kind, payload)
        Modules.Errors:Guard("Battle", self.OnEvent, self, kind, payload)
    end)
    Root:Loop("Mode Time", 1, function()
        local key = self.Current or "waves"
        self.Times[key] = (self.Times[key] or 0) + 1
    end)
end

function Modules.Modes:IsFree(key)
    if not Modules.Data:IsReady() or self.HasOffer then
        return false
    end
    if not self.IsKnown then
        return os.clock() - self.StartedAt > MODES.KnownSeconds
    end
    return self.Current == nil or self.Pending ~= nil
end

function Modules.Modes:CanBeat(target, needed, courage)
    local power = Modules.Data:Power()
    local lost = self.Losses[target]
    if lost then
        return power >= lost * MODES.Growth
    end
    return power >= (needed or 0) * (courage or MODES.Courage)
end

function Modules.Modes:Remember(target, isWin)
    self.Losses[target] = not isWin and Modules.Data:Power() or nil
end

function Modules.Modes:Leave()
    local pending = self.Pending
    self.Pending = nil
    if not pending then
        return
    end
    ask(table.unpack(pending.Leave))
    waitUntil(MODES.LeaveSeconds, function()
        return self.Current ~= pending.Key
    end)
    if pending.Key == "raid" then
        ask("Raid", "leave")
    end
end

function Modules.Modes:Play(key, leave, start)
    if self.Pending and self.Pending.Key ~= key then
        self:Leave()
        pause()
    end
    self.Ended = nil
    if not start() then
        self:Leave()
        return nil
    end
    self.Pending = nil
    self.IsPlaying = true
    waitUntil(MODES.StartSeconds, function()
        return self.Current == key or self.Ended ~= nil
    end)
    waitUntil(MODES.FightSeconds, function()
        return self.Ended ~= nil or self.Current ~= key
    end)
    self.IsPlaying = false
    local ended = self.Ended
    if not ended or ended.Key ~= key then
        return nil
    end
    self.Pending = {
        Key = key,
        Leave = leave,
    }
    task.wait(1 + math.random())
    return ended.Payload
end

local CONTROL = {
    HangSeconds = 1200,
    RetrySeconds = 20,
}

Modules.Control.Jobs = {}
Modules.Control.Tasks = {}
Modules.Control.Switches = {}
Modules.Control.Session = Scope.new(Root)
Modules.Control.StartedAt = os.clock()

function Modules.Control:Add(job)
    job.RetryAt = 0
    table.insert(self.Jobs, job)
end

function Modules.Control:AddFirst(job)
    job.RetryAt = 0
    table.insert(self.Jobs, 1, job)
end

function Modules.Control:AddTask(entry)
    entry.NextAt = 0
    table.insert(self.Tasks, entry)
end

function Modules.Control:IsOn(key)
    return self.Auto == true or self.Switches[key] == true
end

function Modules.Control:Pick()
    for _, job in self.Jobs do
        if self:IsOn(job.Key) and os.clock() >= job.RetryAt and Modules.Modes:IsFree() then
            local success, isReady = Modules.Errors:Guard(job.Name, job.Ready, job)
            if success and isReady then
                return job
            end
        end
    end
    return nil
end

function Modules.Control:Halt()
    self.Current = nil
    self.Session:Clean()
    Modules.Modes.IsPlaying = false
end

function Modules.Control:Start(job)
    local run = {
        Job = job,
        StartedAt = os.clock(),
    }
    self.Current = run
    self.Session:Spawn(function()
        local success, result = Modules.Errors:Guard(job.Name, job.Run, job)
        if not success or result == false then
            job.RetryAt = os.clock() + CONTROL.RetrySeconds
        end
        if self.Current == run then
            self.Current = nil
        end
    end)
end

function Modules.Control:Step()
    local run = self.Current
    if run then
        if os.clock() - run.StartedAt > CONTROL.HangSeconds then
            self:Halt()
        end
        return
    end
    local job = self:Pick()
    if job then
        self:Start(job)
    elseif Modules.Modes.Pending then
        Modules.Modes:Leave()
    end
end

function Modules.Control:Work()
    if not Modules.Data:IsReady() then
        return
    end
    for _, entry in self.Tasks do
        if self:IsOn(entry.Key) and os.clock() >= entry.NextAt then
            local success, wait = Modules.Errors:Guard(entry.Name, entry.Run, entry)
            entry.NextAt = os.clock() + (success and type(wait) == "number" and wait or entry.Interval)
        end
    end
end

function Modules.Control:Describe()
    if self.Current then
        local job = self.Current.Job
        local detail = job.Detail and job:Detail()
        return detail and `{job.Name}  ·  {detail}` or job.Name
    end
    for _, list in {self.Jobs, self.Tasks} do
        for _, entry in list do
            if self:IsOn(entry.Key) then
                return Modules.Modes.Current and "Waiting" or "Waves"
            end
        end
    end
    return "Nothing"
end

local BOSS = {
    PollSeconds = 75,
    KnownAgain = 20,
}

Modules.WorldBoss.NextView = 0

function Modules.WorldBoss:IsOpen()
    return Game.WorldBoss ~= nil and Game.WorldBoss.Up(Modules.Data:Now()) == true
end

function Modules.WorldBoss:View()
    self.NextView = os.clock() + BOSS.PollSeconds
    local view = ask("WorldBoss", "view")
    pause()
    return type(view) == "table" and view.ok and view or nil
end

function Modules.WorldBoss:IsWanted(view)
    local steps = Game.WorldBoss.BagAt or {}
    local goal = steps[#steps] or math.huge
    return view ~= nil and not view.dead and (view.hp == nil or view.hp > 0) and (view.mine or 0) < goal
end

Modules.Control:Add({
    Key = "WorldBoss",
    Name = "Auto World Boss",
    Ready = function()
        return os.clock() >= Modules.WorldBoss.NextView and Modules.WorldBoss:IsOpen()
    end,
    Run = function()
        if not Modules.WorldBoss:IsWanted(Modules.WorldBoss:View()) then
            return false
        end
        local result = Modules.Modes:Play("gboss", {"WorldBoss", "quit"}, function()
            return request("WorldBoss", "fight")
        end)
        if result then
            Modules.Modes.Wins.WorldBoss = (Modules.Modes.Wins.WorldBoss or 0) + 1
            Modules.WorldBoss.NextView = os.clock() + BOSS.KnownAgain
        end
        return result ~= nil
    end,
})

local ARENA = {
    Lead = 0.97,
    WaitSeconds = 600,
}

Modules.Arena.NextAt = 0

function Modules.Arena:Tickets()
    local data, now = Modules.Data:Save(), Modules.Data:Now()
    local state = Game.Arena.Of(data, now)
    local free = Game.Arena.Tickets(state, now) or 0
    local bonus = math.min(data.arenaTickets or 0, Game.Arena.BonusLeft(state, now) or 0)
    return free + bonus, state
end

function Modules.Arena:Best(reply, state)
    local best
    for _, opponent in reply.list or {} do
        local isBlocked = not opponent.bot and Game.Arena.FightsAgainst(state, opponent.userId, Modules.Data:Now()) >= Game.Arena.SamePlayerFights
        if not isBlocked and (opponent.power or math.huge) <= (reply.power or 0) * ARENA.Lead and (not best or (opponent.win or 0) > (best.win or 0)) then
            best = opponent
        end
    end
    return best
end

function Modules.Arena:Find()
    local _, state = self:Tickets()
    local reply = request("ArenaSeason", "find")
    local best = reply and self:Best(reply, state)
    while reply and not best and (Game.Arena.Refreshes(state, Modules.Data:Now()) or 0) > 0 do
        reply = request("ArenaSeason", "refresh")
        _, state = self:Tickets()
        best = reply and self:Best(reply, state)
    end
    return best
end

Modules.Control:Add({
    Key = "Arena",
    Name = "Auto Arena",
    Ready = function()
        local arena = Game.Arena
        return arena ~= nil and os.clock() >= Modules.Arena.NextAt and arena.IsOn() and arena.LevelOk(Modules.Data:Save()) and Modules.Arena:Tickets() > 0
    end,
    Run = function()
        local arena = Modules.Arena
        if arena.OpenedOn ~= Modules.Data:Day() then
            arena.OpenedOn = Modules.Data:Day()
            request("ArenaSeason", "open")
        end
        local opponent = arena:Find()
        if not opponent then
            arena.NextAt = os.clock() + ARENA.WaitSeconds
            return true
        end
        local result = Modules.Modes:Play("arena", {"ArenaSeason", "leave"}, function()
            return request("ArenaSeason", "fight", opponent.userId)
        end)
        if result and result.result == "win" then
            Modules.Modes.Wins.Arena = (Modules.Modes.Wins.Arena or 0) + 1
        end
        return result ~= nil
    end,
})

local RUSH = {
    FirstGoal = 3,
    RetrySeconds = 3600,
}

Modules.Rush.NextAt = {}

function Modules.Rush:Find(id)
    for _, rush in Game.Rush.Rushes do
        if rush.id == id then
            return rush
        end
    end
    return nil
end

function Modules.Rush:Choose()
    if not Game.Rush or Game.Rush.Locked or Game.Rush.RestLeft(Modules.Data:Number("rushClearAt"), Modules.Data:Now()) > 0 then
        return nil
    end
    for index = #Game.Rush.Rushes, 1, -1 do
        local rush = Game.Rush.Rushes[index]
        local goal = math.min(RUSH.FirstGoal, #rush.bosses)
        if os.clock() >= (self.NextAt[rush.id] or 0) and Modules.Modes:CanBeat(`rush {rush.id}`, Game.Rush.RecPower(rush, goal)) then
            return rush
        end
    end
    return nil
end

function Modules.Rush:Decide(payload)
    local rush = self.Active
    if not rush or not payload.idx or payload.idx >= (payload.of or #rush.bosses) then
        return
    end
    pause()
    local needed = Game.Rush.RecPower(rush, payload.idx + 1)
    if Modules.Data:Power() < needed * MODES.Courage then
        ask("Rush", "quit")
    elseif (Modules.Data:Save().opts or {}).rushAuto == false then
        ask("Rush", "continue")
    end
end

Modules.Control:Add({
    Key = "Rush",
    Name = "Auto Boss Rush",
    Ready = function()
        return Modules.Rush:Choose() ~= nil
    end,
    Run = function()
        local rush = Modules.Rush:Choose()
        Modules.Rush.Active = rush
        local result = Modules.Modes:Play("rush", {"Rush", "leave"}, function()
            return request("Rush", "start", rush.id)
        end)
        if not result then
            return false
        end
        Modules.Rush.NextAt[rush.id] = os.clock() + RUSH.RetrySeconds
        Modules.Modes.Wins.Rush = (Modules.Modes.Wins.Rush or 0) + (result.reached or 0)
        return true
    end,
})

local ELEMENTS = {
    TeamSize = 4,
}

function Modules.Elements:Party(boss)
    local data = Modules.Data:Save()
    local heroes = {}
    for key in data.owned do
        if Game.ElemRush.Allowed(boss, key, Game.Elements) and not (Game.Tavern and Game.Tavern.IsAway(data, key)) then
            table.insert(heroes, {
                Key = key,
                Power = Modules.Data:HeroPower(key),
            })
        end
    end
    table.sort(heroes, function(a, b)
        return a.Power > b.Power
    end)
    local team, power = {}, 0
    for index = 1, math.min(ELEMENTS.TeamSize, #heroes) do
        table.insert(team, heroes[index].Key)
        power += heroes[index].Power
    end
    return team, power
end

function Modules.Elements:Slot(boss)
    local data = Modules.Data:Save()
    for slot = Game.Defs.TeamSlots, 1, -1 do
        local team = (data.teams or {})[slot] or {}
        local isOurs = self.Used == slot or #team == 0
        if slot ~= data.teamSlot and slot ~= Game.Defs.PvpSlot and isOurs then
            return slot, team
        end
    end
    return nil
end

function Modules.Elements:Choose()
    if not Game.ElemRush or not Game.Elements then
        return nil
    end
    local data = Modules.Data:Save()
    for _, boss in Game.ElemRush.List do
        if (Game.ElemRush.WinsLeft(data, boss, data.day) or 0) > 0 then
            local team, power = self:Party(boss)
            local target = `element {boss}`
            local lost = Modules.Modes.Losses[target]
            local needed = lost and lost * MODES.Growth or Game.ElemRush.Rec * MODES.Courage
            if #team > 0 and power >= needed and self:Slot(boss) then
                return boss, team, power
            end
        end
    end
    return nil
end

Modules.Control:Add({
    Key = "Elements",
    Name = "Auto Elemental Rush",
    Ready = function()
        return Modules.Elements:Choose() ~= nil
    end,
    Run = function()
        local boss, team, power = Modules.Elements:Choose()
        local slot = Modules.Elements:Slot(boss)
        Modules.Elements.Used = slot
        send("TeamSave", slot, team)
        task.wait(1)
        local result = Modules.Modes:Play("erush", {"Elem", "leave"}, function()
            return request("Elem", "slot", boss, slot) and request("Elem", "start", boss)
        end)
        if not result then
            return false
        end
        local isWin = result.result == "win"
        Modules.Modes.Losses[`element {boss}`] = not isWin and power or nil
        Modules.Modes.Wins.Elements = (Modules.Modes.Wins.Elements or 0) + (isWin and 1 or 0)
        return true
    end,
})

local STORY = {
    StarCourage = 1.3,
    FullStars = 3,
}

function Modules.Story:Choose()
    local data = Modules.Data:Save()
    local story = Game.Story
    local difficulty, stage = story.Continue(data)
    local modes = Modules.Modes
    if difficulty and stage then
        local stars = (data[story.Diffs[difficulty].key] or {})[stage] or 0
        if stars == 0 and modes:CanBeat(`story {difficulty} {stage}`, story.RecPower(stage, difficulty)) then
            return difficulty, stage
        end
    end
    for index = 1, #story.Diffs do
        if story.DiffUnlocked(data, index) then
            local progress = story.Prog(data, index)
            for number = 1, story.Count do
                local stars = progress[number] or 0
                if stars > 0 and stars < STORY.FullStars and modes:CanBeat(`stars {index} {number}`, story.RecPower(number, index), STORY.StarCourage) then
                    return index, number
                end
            end
        end
    end
    return nil
end

Modules.Control:Add({
    Key = "Story",
    Name = "Auto Story",
    Ready = function()
        return Modules.Story:Choose() ~= nil
    end,
    Detail = function()
        return Modules.Story.Title
    end,
    Run = function()
        local difficulty, stage = Modules.Story:Choose()
        local perChapter = Game.Story.PerChapter
        Modules.Story.Title = `{(stage - 1) // perChapter + 1}-{(stage - 1) % perChapter + 1} {Game.Story.Diffs[difficulty].name or ""}`
        local result = Modules.Modes:Play("story", {"Story", "leave"}, function()
            return request("Story", "start", stage, difficulty)
        end)
        if not result then
            return false
        end
        Modules.Modes:Remember(`story {difficulty} {stage}`, result.win)
        Modules.Modes:Remember(`stars {difficulty} {stage}`, result.win and (result.stars or 0) >= STORY.FullStars)
        Modules.Modes.Wins.Story = (Modules.Modes.Wins.Story or 0) + (result.win and 1 or 0)
        return true
    end,
})

local RAIDS = {
    Best = "Best",
    GapSeconds = 1,
}

Modules.Raids.Boss = RAIDS.Best
Modules.Raids.Difficulty = RAIDS.Best
Modules.Raids.StartedAt = -math.huge

function Modules.Raids:Bosses()
    local bosses = {}
    for _, key in Game.Raid.Refresh() do
        table.insert(bosses, key)
    end
    return bosses
end

function Modules.Raids:BossTitles()
    local titles = {RAIDS.Best}
    for key, boss in Game.Raid.Bosses do
        if boss.name and not table.find(titles, boss.name) and table.find(self:Bosses(), key) then
            table.insert(titles, boss.name)
        end
    end
    return titles
end

function Modules.Raids:DifficultyTitles()
    local titles = {RAIDS.Best}
    for _, difficulty in Game.Raid.Diffs do
        table.insert(titles, difficulty.name)
    end
    return titles
end

function Modules.Raids:NeedsMedal(boss)
    local data = Modules.Data:Save()
    for key in data.owned do
        if Game.Raid.MedalBoss(key) == boss and not (data.evo or {})[key] and ((data.medals or {})[key] or 0) == 0 then
            return true
        end
    end
    return false
end

function Modules.Raids:Choose()
    for difficulty = #Game.Raid.Diffs, 1, -1 do
        local found
        if self.Difficulty == RAIDS.Best or self.Difficulty == Game.Raid.Diffs[difficulty].name then
            for _, boss in self:Bosses() do
                local isWanted = self.Boss == RAIDS.Best or self.Boss == Game.Raid.Bosses[boss].name
                if isWanted and Modules.Modes:CanBeat(`raid {boss} {difficulty}`, Game.Raid.Rec(boss, difficulty)) then
                    if self:NeedsMedal(boss) then
                        return boss, difficulty
                    end
                    found = found or boss
                end
            end
        end
        if found then
            return found, difficulty
        end
    end
    return nil
end

function Modules.Raids:IsTurn()
    if Modules.Control.Switches.Raids then
        return true
    end
    local times = Modules.Modes.Times
    return (times.raid or 0) <= (times.waves or 0)
end

Modules.Control:Add({
    Key = "Raids",
    Name = "Auto Raid",
    Ready = function()
        local raids = Modules.Raids
        return os.clock() - raids.StartedAt > Game.Raid.StartGap + RAIDS.GapSeconds and raids:IsTurn() and raids:Choose() ~= nil
    end,
    Detail = function()
        return Modules.Raids.Title
    end,
    Run = function()
        local raids = Modules.Raids
        local boss, difficulty = raids:Choose()
        raids.Title = `{Game.Raid.Bosses[boss].name} {Game.Raid.Diffs[difficulty].name}`
        raids.StartedAt = os.clock()
        if Modules.Modes.Pending then
            Modules.Modes:Leave()
            pause()
        end
        local result = Modules.Modes:Play("raid", {"Raid", "back"}, function()
            if not request("Raid", "create", difficulty, boss) then
                ask("Raid", "leave")
                return nil
            end
            local started = request("Raid", "start")
            if not started then
                ask("Raid", "leave")
            end
            return started
        end)
        if not result then
            return false
        end
        local isWin = result.result == "win"
        Modules.Modes:Remember(`raid {boss} {difficulty}`, isWin)
        Modules.Modes.Wins.Raid = (Modules.Modes.Wins.Raid or 0) + (isWin and 1 or 0)
        return true
    end,
})

Modules.Control:AddTask({
    Key = "Skills",
    Name = "Auto Skills",
    Interval = 5,
    Run = function()
        if Modules.Data:Save().auto == false then
            send("Setting", "auto", true)
        end
    end,
})

Modules.Control:AddTask({
    Key = "Speed",
    Name = "Max Speed",
    Interval = 5,
    Run = function()
        local data = Modules.Data:Save()
        local speed = Game.Defs.MaxSpeed(data)
        if data.speed ~= speed then
            send("Setting", "speed", speed)
        end
    end,
})

Modules.Control:AddTask({
    Key = "Secret",
    Name = "Auto Secret Boss",
    Interval = 10,
    Run = function()
        Modules.Data:Option("sbAuto", true)
    end,
})

local SUMMON = {
    Standard = "Standard",
    Counts = {Game.Defs and Game.Defs.BigPulls or 50, 10, 1},
    AutoCount = 10,
    ExtraSeconds = 0.5,
    IdleSeconds = 5,
}

Modules.Summon.Banner = SUMMON.Standard
Modules.Summon.Keep = 0
Modules.Summon.Done = 0

function Modules.Summon:Banners()
    local titles, ids = {SUMMON.Standard}, {}
    for _, banner in Game.Defs.Banners do
        if Game.Defs.BannerLive(banner, Modules.Data:Now()) then
            table.insert(titles, banner.name)
            ids[banner.name] = banner.id
        end
    end
    return titles, ids
end

function Modules.Summon:Featured()
    local featured = Services.ReplicatedStorage:GetAttribute("FeaturedMythic")
    return featured or Game.Defs.FeaturedPool.keys[1]
end

function Modules.Summon:Reserve()
    local data = Modules.Data:Save()
    local reserve = self.Keep
    for _, key in data.team do
        local level, cap = Game.Defs.LevelOf(data, key)
        if Modules.Control:IsOn("Awaken") and not (data.evo or {})[key] and level >= cap then
            reserve += Game.Defs.AwakenReq(key).gems or 0
        end
    end
    return reserve
end

function Modules.Summon:Spendable()
    return Modules.Data:Number("gems") - self:Reserve()
end

function Modules.Summon:Roll(count, banner, mode)
    local reply, message = request("Roll", count, banner, mode, not banner and self:Featured() or nil, not mode and "normal" or nil)
    if reply then
        self.Done += count
        Modules.Heroes.TeamAt = 0
    end
    return reply, message
end

Modules.Control:AddTask({
    Key = "Free",
    Name = "Free Summon",
    Interval = 30,
    Run = function()
        if Game.Defs.FreeLeft(Modules.Data:Save(), Modules.Data:Now()) <= 0 then
            Modules.Summon:Roll(10, nil, "free")
        end
    end,
})

Modules.Control:AddTask({
    Key = "Summon",
    Name = "Auto Summon",
    Interval = SUMMON.IdleSeconds,
    Run = function()
        local summon = Modules.Summon
        local _, ids = summon:Banners()
        local id = ids[summon.Banner]
        if summon.Banner ~= SUMMON.Standard and not id then
            return SUMMON.IdleSeconds
        end
        local data = Modules.Data:Save()
        local banner = id and Game.Defs.BannerById[id] or nil
        for _, count in SUMMON.Counts do
            local isAllowed = Modules.Control.Switches.Summon or count >= SUMMON.AutoCount
            if isAllowed and Game.Defs.SummonCost(data, count, nil, nil, banner) <= summon:Spendable() then
                summon:Roll(count, id, nil)
                return Game.Defs.SummonWait(count) + SUMMON.ExtraSeconds
            end
        end
        return SUMMON.IdleSeconds
    end,
})

local HEROES = {
    Candidates = 9,
    BetterTeam = 1.03,
    FutureTeam = 1.15,
    LowestStart = 0.7,
    TeamSeconds = 60,
    PerFrame = 12,
}

Modules.Heroes.TeamAt = 0

Modules.Control:AddTask({
    Key = "Dupes",
    Name = "Auto Star Up",
    Interval = 5,
    Run = function()
        for key, amount in table.clone(Modules.Data:Save().dupes or {}) do
            local stars = Modules.Data:Save().owned[key]
            for _ = 1, math.min(amount, Game.Defs.MaxStars - (stars or Game.Defs.MaxStars)) do
                if not request("Level", "dupe", key) then
                    break
                end
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Mythics",
    Name = "Auto Craft Mythic",
    Interval = 30,
    Run = function()
        local data = Modules.Data:Save()
        if (data.mythicTokens or 0) < Game.Defs.MythicCraftCost then
            return
        end
        local best, lowest
        for _, key in Game.Defs.MythicList() do
            local copies = data.owned[key] and data.owned[key] + ((data.dupes or {})[key] or 0) or -1
            if copies < Game.Defs.MaxStars and (not lowest or copies < lowest) then
                best, lowest = key, copies
            end
        end
        if best then
            request("Gear", "mythic", best)
        end
    end,
})

function Modules.Heroes:UseScroll(key)
    local data = Modules.Data:Save()
    local level, cap = Game.Defs.LevelOf(data, key)
    if level >= cap then
        return false
    end
    local needed = -((data.cxp or {})[key] or 0)
    for step = level, cap - 1 do
        needed += Game.Balance.XpToNext(step)
    end
    local scrolls = table.clone(Game.Balance.Scrolls)
    table.sort(scrolls, function(a, b)
        return a.xp > b.xp
    end)
    for index, scroll in scrolls do
        local owned = (data.scrolls or {})[scroll.id] or 0
        if owned > 0 and (scroll.xp <= needed or index == #scrolls) then
            local count = owned >= 10 and scroll.xp * 10 <= needed and 10 or 1
            return request("Level", "scroll", key, scroll.id, count) ~= nil
        end
    end
    return false
end

Modules.Control:AddTask({
    Key = "Level",
    Name = "Auto Level Up",
    Interval = 5,
    Run = function()
        local data = Modules.Data:Save()
        local team = table.clone(data.team)
        table.sort(team, function(a, b)
            return ((data.lv or {})[a] or 1) < ((data.lv or {})[b] or 1)
        end)
        for _, key in team do
            if Modules.Heroes:UseScroll(key) then
                return 0.5
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Awaken",
    Name = "Auto Awaken",
    Interval = 10,
    Run = function()
        for _, key in Modules.Data:Team() do
            local data = Modules.Data:Save()
            if not (data.evo or {})[key] then
                local level, cap = Game.Defs.LevelOf(data, key)
                local needed = level >= cap and Game.Defs.AwakenReq(key)
                local ore = needed and needed.medal and Game.Defs.MedalCraftCost(key)
                if ore and ((data.medals or {})[key] or 0) < needed.medal and (data.ore or 0) >= ore then
                    request("Evolve", key, "craftmedal")
                end
                if Game.Defs.CanAwaken(Modules.Data:Save(), key) == true then
                    request("Evolve", key)
                end
            end
        end
    end,
})

function Modules.Heroes:Pool()
    local data = Modules.Data:Save()
    local top = 1
    for _, level in data.lv or {} do
        top = math.max(top, level)
    end
    local levels = table.clone(data.lv or {})
    for key in data.owned do
        local _, cap = Game.Defs.LevelOf(data, key)
        levels[key] = math.max(levels[key] or 1, math.min(math.floor(top * LEVEL_SHARE), cap))
    end
    local view = shadow(data, {
        lv = levels,
        equip = {},
    })
    local heroes = {}
    for key in data.owned do
        local isAway = Game.Tavern and Game.Tavern.IsAway(data, key)
        if not isAway and not Game.Defs.Chars[key].test then
            table.insert(heroes, {
                Key = key,
                Power = Modules.Data:HeroPower(key, view),
            })
        end
    end
    table.sort(heroes, function(a, b)
        return a.Power > b.Power
    end)
    return heroes, view
end

function Modules.Heroes:Combine(heroes, size, callback)
    local limit = math.min(HEROES.Candidates, #heroes)
    local team = {}
    local count = 0
    local function add(first)
        if #team == size then
            count += 1
            if count % HEROES.PerFrame == 0 then
                task.wait()
            end
            callback(team)
            return
        end
        for index = first, limit do
            table.insert(team, heroes[index].Key)
            add(index + 1)
            table.remove(team)
        end
    end
    add(1)
end

function Modules.Heroes:BestTeam()
    local heroes, view = self:Pool()
    local size = math.min(Game.Defs.TeamSize or 4, #heroes)
    local best, bestPower = nil, -1
    self:Combine(heroes, size, function(team)
        local power = Game.Meta.TeamPower(shadow(view, {team = team})) or 0
        if power > bestPower then
            best, bestPower = table.clone(team), power
        end
    end)
    local powers = {}
    for _, hero in heroes do
        powers[hero.Key] = hero.Power
    end
    if best then
        table.sort(best, function(a, b)
            local first, second = Game.Defs.Role(a) == "tank", Game.Defs.Role(b) == "tank"
            if first ~= second then
                return first
            end
            return powers[a] > powers[b]
        end)
    end
    return best, bestPower, Game.Meta.TeamPower(view) or 0
end

function Modules.Heroes:IsWorth(team, power, current)
    local data = Modules.Data:Save()
    if #team > #data.team then
        return true
    end
    local now = (Game.Meta.TeamPower(shadow(data, {team = team})) or 0) / math.max(Modules.Data:Power(), 1)
    if now > HEROES.BetterTeam then
        return power > current
    end
    return power > current * HEROES.FutureTeam and now > HEROES.LowestStart
end

Modules.Control:AddFirst({
    Key = "Team",
    Name = "Auto Best Team",
    Ready = function()
        return os.clock() >= Modules.Heroes.TeamAt
    end,
    Run = function()
        local heroes = Modules.Heroes
        heroes.TeamAt = os.clock() + HEROES.TeamSeconds
        local team, power, current = heroes:BestTeam()
        if not team or not heroes:IsWorth(team, power, current) then
            return
        end
        Modules.Modes:Leave()
        if Modules.Modes.Current then
            return
        end
        send("SetTeam", team)
        Modules.Gear.NextAt = 0
        task.wait(2)
    end,
})

local GEAR = {
    Candidates = 12,
    Better = 1.01,
    Seconds = 30,
    UpgradeRarity = 3,
    UpgradeShare = 0.25,
    Chunk = 40,
    CraftRarity = 4,
}

Modules.Gear.NextAt = 0
Modules.Gear.Salvage = {}
Modules.Gear.KeepGrade = "A"

function Modules.Gear:Worn()
    local worn = {}
    for hero, slots in Modules.Data:Save().equip or {} do
        for _, id in slots do
            if id ~= "" then
                worn[id] = hero
            end
        end
    end
    return worn
end

function Modules.Gear:Pool(done)
    local data = Modules.Data:Save()
    local worn = self:Worn()
    local pool = {}
    for id, piece in data.gear or {} do
        if Game.Equip.Is(piece) and not done[worn[id] or ""] then
            table.insert(pool, {
                Id = id,
                Name = Game.Meta.GearName(piece),
                Score = piece.r * 10 + (piece.l or 0) * 0.5 + (Game.Equip.Quality(piece) or 0) * 4,
            })
        end
    end
    table.sort(pool, function(a, b)
        return a.Score > b.Score
    end)
    return pool
end

function Modules.Gear:BestPair(hero, pool)
    local data = Modules.Data:Save()
    local current = (data.equip or {})[hero] or {"", ""}
    local function power(first, second)
        return Modules.Data:HeroPower(hero, shadow(data, {
            equip = replaced(data.equip, hero, {first, second}),
        }))
    end
    local best, bestPower = nil, power(current[1] or "", current[2] or "") * GEAR.Better
    local limit = math.min(GEAR.Candidates, #pool)
    for first = 1, limit do
        for second = first + 1, limit + 1 do
            local other = second <= limit and pool[second] or nil
            if not other or other.Name ~= pool[first].Name then
                local value = power(pool[first].Id, other and other.Id or "")
                if value > bestPower then
                    best, bestPower = {pool[first].Id, other and other.Id or ""}, value
                end
            end
        end
        task.wait()
    end
    return best, current
end

function Modules.Gear:Wear(hero, pair, current)
    for index, id in pair do
        if id ~= "" and id ~= current[1] and id ~= current[2] then
            local slot = Game.Meta.SameNameSlot(Modules.Data:Save(), hero, id)
            if not slot then
                slot = table.find(pair, current[1] or "") and current[1] ~= "" and 2 or table.find(pair, current[2] or "") and current[2] ~= "" and 1 or index
            end
            request("Gear", "equip", hero, slot, id)
            current = (Modules.Data:Save().equip or {})[hero] or {"", ""}
        end
    end
end

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 5,
    Run = function()
        local gear = Modules.Gear
        if os.clock() < gear.NextAt then
            return
        end
        gear.NextAt = os.clock() + GEAR.Seconds
        local done = {}
        for _, hero in Modules.Data:Team() do
            local pair, current = gear:BestPair(hero, gear:Pool(done))
            if pair then
                gear:Wear(hero, pair, current)
            end
            done[hero] = true
        end
    end,
})

Modules.Control:AddTask({
    Key = "Upgrade",
    Name = "Auto Upgrade",
    Interval = 5,
    Run = function()
        local team = selected(Modules.Data:Save().team)
        for id, hero in Modules.Gear:Worn() do
            local data = Modules.Data:Save()
            local piece = data.gear[id]
            if piece and team[hero] and piece.r >= GEAR.UpgradeRarity then
                if piece.l < Game.Meta.GearMaxLevel then
                    if Game.Meta.UpgradeCost(piece) <= Modules.Summon:Spendable() * GEAR.UpgradeShare then
                        request("Gear", "upgrade", id)
                        return 0.5
                    end
                elseif Game.Meta.BreakStep(piece) then
                    local copies = Game.Meta.BreakDupes(data, id) or {}
                    local needed = Game.Meta.BreakNeed(piece)
                    if #copies >= needed and (Game.Meta.BreakCost(piece) or 0) <= Modules.Summon:Spendable() then
                        local fodder = {}
                        for index = 1, needed do
                            local copy = copies[index]
                            table.insert(fodder, type(copy) == "table" and copy.id or copy)
                        end
                        request("Gear", "limit", id, fodder)
                    end
                end
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "CraftGear",
    Name = "Auto Craft Gear",
    Interval = 30,
    Run = function()
        local data = Modules.Data:Save()
        local owned = 0
        for _ in data.gear or {} do
            owned += 1
        end
        if owned >= Game.Meta.BagWarn(data) then
            return
        end
        local best, bestTier, fewest
        for map, byRarity in Game.Equip.ByMap do
            if Game.Meta.MapReached(data, map) then
                for _, id in byRarity[GEAR.CraftRarity] or {} do
                    local cost = Game.Meta.CraftCostOf(id)
                    if cost and Game.Meta.Frags(data, cost.map) >= cost.frags then
                        local tier = Game.Equip.Maps[map].tier or 0
                        local copies = 0
                        for _, piece in data.gear do
                            copies += piece.t == id and 1 or 0
                        end
                        if not best or tier > bestTier or tier == bestTier and copies < fewest then
                            best, bestTier, fewest = id, tier, copies
                        end
                    end
                end
            end
        end
        if best then
            request("Gear", "craft", best)
            Modules.Gear.NextAt = 0
        end
    end,
})

function Modules.Gear:SalvageRows()
    local titles, rows = {}, {}
    for _, row in Game.Meta.AutoSellRows do
        local title = Game.Meta.GearRarities[row.r].name
        table.insert(titles, title)
        rows[title] = row
    end
    return titles, rows
end

function Modules.Gear:HasEmptySlot()
    local data = Modules.Data:Save()
    for _, hero in data.team do
        local slots = (data.equip or {})[hero] or {}
        for slot = 1, Game.Meta.GearSlots do
            if (slots[slot] or "") == "" then
                return true
            end
        end
    end
    return false
end

function Modules.Gear:IsJunk(id, piece, worn)
    local _, rows = self:SalvageRows()
    local row = rows[Game.Meta.GearRarities[piece.r].name]
    if not row or not self.Salvage[Game.Meta.GearRarities[piece.r].name] or worn[id] or piece.lk or (piece.l or 0) > 0 then
        return false
    end
    local pending = Modules.Data:Save().smithPending
    local target = Game.Equip.GradeById(self.KeepGrade)
    local grade = Game.Equip.Grade(piece)
    return (not pending or pending.id ~= id) and not (grade and target and Game.Equip.GradeReached(grade, target))
end

Modules.Control:AddTask({
    Key = "Salvage",
    Name = "Auto Salvage",
    Interval = 20,
    Run = function()
        if Modules.Gear:HasEmptySlot() then
            return
        end
        local worn = Modules.Gear:Worn()
        local ids = {}
        for id, piece in Modules.Data:Save().gear or {} do
            if #ids < GEAR.Chunk and Game.Equip.Is(piece) and Modules.Gear:IsJunk(id, piece, worn) then
                table.insert(ids, id)
            end
        end
        if #ids > 0 then
            request("Gear", "salvagemany", ids)
        end
    end,
})

local REFORGE = {
    Rarity = 4,
    Steps = 15,
    StepSeconds = 0.4,
}

Modules.Gear.ReforgeGrade = "S"

Modules.Control:AddTask({
    Key = "Reforge",
    Name = "Auto Reforge",
    Interval = 10,
    Run = function()
        local data = Modules.Data:Save()
        local pending = data.smithPending
        if pending then
            local piece = data.gear[pending.id]
            local isBetter = piece and Game.Equip.Quality({t = piece.t, r = piece.r, l = piece.l, s = pending.s}) > Game.Equip.Quality(piece)
            request("Gear", isBetter and "take" or "keep")
            return
        end
        local target = Game.Equip.GradeById(Modules.Gear.ReforgeGrade)
        local team = selected(data.team)
        for id, hero in Modules.Gear:Worn() do
            local piece = data.gear[id]
            if piece and team[hero] and piece.r >= REFORGE.Rarity and not Game.Equip.GradeReached(Game.Equip.Grade(piece), target) then
                for _ = 1, REFORGE.Steps do
                    if Game.Meta.ReforgeCostOf(piece).ore > Modules.Data:Number("ore") then
                        break
                    end
                    local reply = request("Gear", "autoreforge", {id, Modules.Gear.ReforgeGrade})
                    local extra = reply and reply.extra
                    if not extra or extra.hit or extra.out then
                        return
                    end
                    task.wait(REFORGE.StepSeconds)
                end
                return
            end
        end
    end,
})

local CRESTS = {
    Default = "Legendary",
    Steps = 5,
    WaitSeconds = 2.5,
}

Modules.Crests.Target = CRESTS.Default

function Modules.Crests:Titles()
    local titles = {}
    for _, rarity in Game.Crests.Rarities do
        table.insert(titles, rarity.name)
    end
    return titles
end

function Modules.Crests:Rank(id)
    local crest = id and Game.Crests.Defs[id]
    return crest and crest.r or 0
end

function Modules.Crests:IsBetter(hero, crest, old)
    local first, second = self:Rank(crest), self:Rank(old)
    if first ~= second then
        return first > second
    end
    local data = Modules.Data:Save()
    local function power(id)
        return Modules.Data:HeroPower(hero, shadow(data, {
            crests = replaced(data.crests, hero, id),
        }))
    end
    return power(crest) > power(old)
end

function Modules.Crests:Settle()
    local data = Modules.Data:Save()
    local pending = data.crestPending
    if not pending then
        return true
    end
    local isBetter = self:IsBetter(pending.k, pending.c, (data.crests or {})[pending.k])
    return request("Crest", isBetter and "replace" or "keep") ~= nil
end

Modules.Control:AddTask({
    Key = "Crests",
    Name = "Auto Crest",
    Interval = 10,
    Run = function()
        local crests = Modules.Crests
        local target = table.find(crests:Titles(), crests.Target) or #Game.Crests.Rarities
        for _, hero in Modules.Data:Team() do
            for _ = 1, CRESTS.Steps do
                if not crests:Settle() then
                    return
                end
                local data = Modules.Data:Save()
                if crests:Rank((data.crests or {})[hero]) >= target then
                    break
                end
                if (data.crestTokens or 0) < Game.Crests.RollCost or not request("Crest", "roll", hero) then
                    return
                end
                crests:Settle()
                task.wait(CRESTS.WaitSeconds)
            end
            if crests:Rank((Modules.Data:Save().crests or {})[hero]) < target then
                crests:Settle()
                return 1
            end
        end
    end,
})

local PETS = {
    Kinds = {
        {"egg", "hatch"},
        {"beast", "beast"},
    },
    BetterPet = 1.01,
}

Modules.Pets.Hatched = 0

Modules.Control:AddTask({
    Key = "Hatch",
    Name = "Auto Hatch",
    Interval = 5,
    Run = function()
        for _, kind in PETS.Kinds do
            local data = Modules.Data:Save()
            local count = math.min(Game.Pets.Eggs(data, kind[1]) or 0, Game.Pets.Room(data) or 0, Game.Pets.HatchMany)
            if count > 0 and request("Pet", kind[2], count) then
                Modules.Pets.Hatched += count
                return 2
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Fuse",
    Name = "Auto Fuse",
    Interval = 10,
    Run = function()
        local data = Modules.Data:Save()
        local best = {}
        for id, pet in data.petBag or {} do
            local score = (pet.st or 0) * 10 + (Game.Pets.Quality(pet.k, pet.s) or 0) + (id == data.petId and 100 or 0) + (pet.sh and 50 or 0)
            if (pet.st or 0) < Game.Pets.MaxStars and (not best[pet.k] or score > best[pet.k].Score) then
                best[pet.k] = {
                    Id = id,
                    Score = score,
                }
            end
        end
        for _, pet in best do
            local fodder = Game.Pets.Fodder(Modules.Data:Save(), pet.Id)
            fodder = type(fodder) == "table" and fodder.id or fodder
            local copy = fodder and (Modules.Data:Save().petBag or {})[fodder]
            if copy and not copy.sh and request("Pet", "fuse", pet.Id, fodder) then
                return 1
            end
        end
    end,
})

function Modules.Pets:Score(id)
    local data = Modules.Data:Save()
    local success, power = pcall(function()
        return Game.Meta.TeamPower(shadow(data, {petId = id})) or 0
    end)
    local pet = data.petBag[id]
    local definition = Game.Pets.Def(pet.k)
    return success and power or 0, (definition and definition.rarity or 0) * 10 + (pet.st or 0) + (Game.Pets.Quality(pet.k, pet.s) or 0)
end

Modules.Control:AddTask({
    Key = "EquipPet",
    Name = "Auto Equip Pet",
    Interval = 15,
    Run = function()
        local data = Modules.Data:Save()
        local best, bestPower, bestRank
        for id in data.petBag or {} do
            local power, rank = Modules.Pets:Score(id)
            local isCloser = best and math.abs(power - bestPower) <= bestPower * (PETS.BetterPet - 1) and rank > bestRank
            if not best or power > bestPower * PETS.BetterPet or isCloser then
                best, bestPower, bestRank = id, power, rank
            end
        end
        if best and best ~= data.petId then
            local isWorn = data.petId and data.petBag[data.petId]
            local power, rank = 0, 0
            if isWorn then
                power, rank = Modules.Pets:Score(data.petId)
            end
            if bestPower > power * PETS.BetterPet or bestRank > rank then
                request("Pet", "equip", best)
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "SellPets",
    Name = "Auto Sell",
    Interval = 60,
    Run = function()
        local extras = Game.Pets.Extras(Modules.Data:Save())
        local count = type(extras) == "table" and #extras or extras or 0
        if count > 0 then
            request("Pet", "extras")
        end
    end,
})

local FOOD = {
    Best = "Best",
}

Modules.Food.Meal = FOOD.Best

function Modules.Food:Titles()
    local titles = {FOOD.Best}
    for _, meal in Game.Ramen and Game.Ramen.Meals or {} do
        table.insert(titles, meal.name)
    end
    return titles
end

function Modules.Food:Eat(meal)
    local data = Modules.Data:Save()
    if Game.Ramen.Food(data, meal.id) < 1 then
        if Game.Ramen.MaxCook(data, meal.id) < 1 or not request("Ramen", "cook", meal.id, 1) then
            return false
        end
    end
    return request("Ramen", "eat", meal.id, false) ~= nil
end

Modules.Control:AddTask({
    Key = "Food",
    Name = "Auto Eat",
    Interval = 20,
    Run = function()
        if not Game.Ramen then
            return
        end
        local active, left = Game.Ramen.Meal(Modules.Data:Save(), Modules.Data:Now())
        if active and (left or 0) + Game.Ramen.Duration > Game.Ramen.MaxTime then
            return
        end
        for index = #Game.Ramen.Meals, 1, -1 do
            local meal = Game.Ramen.Meals[index]
            local isWanted = Modules.Food.Meal == FOOD.Best or Modules.Food.Meal == meal.name
            local isActive = not active or active == meal or active.id == meal.id
            if isWanted and isActive and Modules.Food:Eat(meal) then
                return
            end
        end
    end,
})

local REWARDS = {
    Titles = {"Daily", "Missions", "Index", "Offline", "Mail", "Group", "VIP", "Chests"},
}

Modules.Rewards.Selected = {}
Modules.Rewards.Blocked = {}

function Modules.Rewards:Claim(key, ...)
    if os.clock() < (self.Blocked[key] or 0) then
        return nil
    end
    local reply = request(...)
    self.Blocked[key] = os.clock() + (reply and 5 or 300)
    return reply
end

Modules.Rewards.Claims = {
    Daily = function(self, ready)
        if ready.daily then
            self:Claim("Daily", "Claim", "daily")
        end
    end,
    Missions = function(self, ready)
        if ready.missions or ready.milestones then
            self:Claim("All", "Claim", "all")
        end
        local quest = Modules.Data:Save().quest
        if quest and not quest.bonus and quest.day == Modules.Data:Day() then
            for _, mission in Game.Meta.Missions do
                if not (quest.done or {})[mission.id] then
                    return
                end
            end
            self:Claim("Bonus", "Claim", "bonus")
        end
    end,
    Index = function(self)
        for _, reward in Game.Meta.IndexRewards do
            local data = Modules.Data:Save()
            if not data.ms[reward.id] and (Game.Meta.MilestoneProgress(data, reward) or 0) >= reward.goal then
                self:Claim(reward.id, "Claim", "milestone", reward.id)
            end
        end
        if not Game.Index or not Game.Index.IsReady() then
            return
        end
        for kind, slots in Game.Index.Rewards do
            if Game.Index.IsEnabled(kind) then
                for _, slot in slots do
                    local data = Modules.Data:Save()
                    local goal = slot.Get()
                    if goal and not Game.Index.IsClaimed(data, slot.Id) and Game.Index.CountSeen(data, kind) >= goal.Goal then
                        self:Claim(slot.Id, "Claim", "index", slot.Id)
                    end
                end
            end
        end
    end,
    Offline = function(self)
        if Modules.Data:Save().offline then
            self:Claim("Offline", "Claim", "offline")
        end
    end,
    Mail = function(self)
        if Game.Mail and (Game.Mail.Count(Modules.Data:Save()) or 0) > 0 then
            local reply = self:Claim("Mail", "Auction", "claim", "all")
            if reply and (reply.full or 0) > 0 then
                self.Blocked.Mail = os.clock() + 600
            end
        end
    end,
    Group = function(self)
        if self.IsMember and not Modules.Data:Save().groupGift then
            self:Claim("Group", "Claim", "group")
        end
    end,
    VIP = function(self)
        local data = Modules.Data:Save()
        if not Game.Crown or os.clock() < (self.Blocked.VIP or 0) or (Game.Crown.DailyAmount(data.crownXP, data.passOwn, data.crownClaimDay, data.day) or 0) <= 0 then
            return
        end
        self.Blocked.VIP = os.clock() + 300
        ask("ClaimDailyVipXP")
        pause()
    end,
    Chests = function(self)
        local data = Modules.Data:Save()
        local pieces = 0
        for _ in data.gear or {} do
            pieces += 1
        end
        if pieces >= Game.Meta.BagWarn(data) then
            return
        end
        if (data.wbBags or 0) > 0 then
            self:Claim("World Bags", "WorldBoss", "openbag")
        end
        if Game.Guild and Game.Guild.ChestOpen() and (Game.Pets.Eggs(data, "lootbag") or 0) > 0 then
            self:Claim("Loot Bags", "Guild", "openbag")
        end
    end,
}

Modules.Control:AddTask({
    Key = "Claim",
    Name = "Auto Claim",
    Interval = 8,
    Run = function()
        local rewards = Modules.Rewards
        local success, ready = pcall(Game.Meta.Claimable, Modules.Data:Save())
        for _, title in REWARDS.Titles do
            if rewards.Selected[title] then
                Modules.Errors:Guard(`Auto Claim {title}`, rewards.Claims[title], rewards, success and ready or {})
            end
        end
    end,
})

local CODES = {
    List = {"MASKSANDREAPERS", "MERRYCHRISTMAS", "PIXELMAS", "CONTRACTQUEEN"},
    LevelStep = 5,
    WaitSeconds = 3,
}

Modules.Codes.Tried = {}

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 30,
    Run = function()
        local codes = Modules.Codes
        local level = Modules.Data:Number("level")
        for _, code in CODES.List do
            local tried = codes.Tried[code]
            if not tried or level >= tried + CODES.LevelStep then
                local reply, message = request("Code", code)
                local text = type(message) == "string" and string.lower(message) or ""
                if not string.find(text, "slow down", 1, true) then
                    codes.Tried[code] = (reply or string.find(text, "already", 1, true)) and math.huge or level
                end
                task.wait(CODES.WaitSeconds)
            end
        end
    end,
})

local GUILD = {
    ViewSeconds = 300,
}

Modules.Guild.NextAt = 0

function Modules.Guild:Claim(...)
    return request("Guild", ...)
end

function Modules.Guild:Collect(view)
    local guild = view.guild or {}
    if not view.checked then
        self:Claim("checkin")
    end
    if guild.chest and guild.chest.claim then
        self:Claim("claim")
    end
    if guild.boss and guild.boss.claim then
        self:Claim("bossclaim")
    end
    for _, quest in guild.quests and guild.quests.list or {} do
        if (quest.have or 0) >= (quest.goal or math.huge) and not quest.got and (not quest.part or (quest.mine or 0) >= quest.part) then
            self:Claim("quest", quest.id)
        end
    end
    for _, milestone in guild.milestones or {} do
        if (milestone.have or 0) >= (milestone.goal or math.huge) and not milestone.got then
            self:Claim("milestone", milestone.id)
        end
    end
    local pass = guild.pass
    if pass and not pass.paused then
        for _, quest in pass.daily or {} do
            if (quest.have or 0) >= (quest.goal or math.huge) and not quest.got then
                self:Claim("pass", "daily", quest.id)
            end
        end
        if Game.Guild.PassViewClaims and Game.Guild.PassViewClaims(pass) then
            self:Claim("pass", "claim", 0, false)
        end
    end
end

Modules.Control:AddTask({
    Key = "Guild",
    Name = "Auto Guild Rewards",
    Interval = 10,
    Run = function()
        local guild = Modules.Guild
        if not Game.Guild or (Modules.Data:Save().guild or "") == "" or os.clock() < guild.NextAt then
            return
        end
        guild.NextAt = os.clock() + GUILD.ViewSeconds
        local reply = request("Guild", "view")
        if reply then
            guild:Collect(reply.view or reply)
        end
    end,
})

local TAVERN = {
    Bonus = 0.5,
    Candidates = 14,
    Size = 1000,
}

function Modules.Tavern:Free()
    local data, now = Modules.Data:Save(), Modules.Data:Now()
    local team = selected(data.team)
    local heroes = {}
    for key in data.owned do
        if not team[key] and not Game.Tavern.IsAway(data, key) and not Game.Defs.Chars[key].test then
            table.insert(heroes, {
                Key = key,
                Power = Modules.Data:HeroPower(key),
            })
        end
    end
    table.sort(heroes, function(a, b)
        return a.Power > b.Power
    end)
    return heroes, now
end

function Modules.Tavern:Party(mission)
    local data = Modules.Data:Save()
    local heroes = self:Free()
    if #heroes < mission.size then
        return nil
    end
    local best, bestScore
    Modules.Heroes:Combine(heroes, mission.size, function(party)
        local met = Game.Tavern.Met(data, mission, party)
        if met and met.full and met.all then
            local score = (met.mult or 0) + (met.bonus and TAVERN.Bonus or 0)
            if not best or score > bestScore then
                best, bestScore = table.clone(party), score
            end
        end
    end)
    return best
end

function Modules.Tavern:Collect()
    local data = Modules.Data:Save()
    for slot, run in data.tav and data.tav.run or {} do
        if type(run) == "table" and run.at and run.at + run.h * 3600 <= Modules.Data:Now() then
            request("Tavern", "collect", slot)
        end
    end
end

Modules.Control:AddTask({
    Key = "Tavern",
    Name = "Auto Tavern",
    Interval = 60,
    Run = function()
        local tavern = Modules.Tavern
        if not Game.Tavern then
            return
        end
        tavern:Collect()
        local data, now = Modules.Data:Save(), Modules.Data:Now()
        if (data.guild or "") == "" then
            return
        end
        local day, rerolls, took = Game.Tavern.Today(data, now)
        local board = Game.Tavern.Board(LocalPlayer.UserId, day, rerolls)
        for index = math.min(Game.Tavern.Count(data), #board), 1, -1 do
            data = Modules.Data:Save()
            if #Game.Tavern.Runs(data, now) >= Game.Tavern.SlotCount(data) then
                return
            end
            if not (took or {})[tostring(index)] then
                local party = tavern:Party(board[index])
                if party then
                    request("Tavern", "send", index, party)
                end
            end
        end
    end,
})

local LAG = {
    Options = {
        fx = 1,
        flash = false,
        cutin = false,
        shake = false,
        nums = false,
    },
    BackgroundFps = 15,
}

Modules.AntiLag.Scope = Scope.new(Root)
Modules.AntiLag.SmartScope = Scope.new(Root)

function Modules.AntiLag:SetSimple(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    self.Scope:Spawn(function()
        waitUntil(60, function()
            return Game.Data.IsLoaded()
        end)
        local before = {}
        for name, value in LAG.Options do
            local current = (Modules.Data:Save().opts or {})[name]
            if current ~= value and current ~= nil then
                before[name] = current
                Modules.Data:Option(name, value)
            end
        end
        self.Scope:Add(function()
            for name, value in before do
                send("Setting", "opt", {name, value})
            end
        end)
    end)
end

function Modules.AntiLag:SetSmart(enabled)
    self.SmartScope:Clean()
    if not enabled then
        return
    end
    local screen = LocalPlayer.PlayerGui:FindFirstChild("RollBrawl")
    local hidden = {}
    local function setHidden(isHidden)
        for instance in hidden do
            instance.Visible = true
        end
        hidden = {}
        if isHidden and screen then
            for _, name in {"Stage", "Backdrop"} do
                local instance = screen:FindFirstChild(name)
                if instance and instance:IsA("GuiObject") and instance.Visible then
                    hidden[instance] = true
                    instance.Visible = false
                end
            end
        end
        if type(setfpscap) == "function" then
            pcall(setfpscap, isHidden and LAG.BackgroundFps or self.Cap)
        end
    end
    local known, cap = pcall(getfpscap)
    self.Cap = known and type(cap) == "number" and cap or 240
    self.SmartScope:Add(function()
        setHidden(false)
    end)
    self.SmartScope:Connect(Services.UserInputService.WindowFocusReleased, function()
        setHidden(true)
    end)
    self.SmartScope:Connect(Services.UserInputService.WindowFocused, function()
        setHidden(false)
    end)
    local checked, isActive = pcall(function()
        return isrbxactive()
    end)
    if checked and isActive == false then
        setHidden(true)
    end
end

local STATS = {
    Window = 600,
    Interval = 10,
}

Modules.Stats.Samples = {}

function Modules.Stats:Start()
    Root:Loop("Stats", STATS.Interval, function()
        if not Game.Data.IsLoaded() then
            return
        end
        local gems = Modules.Data:Number("gems")
        local gained = math.max(gems - (self.LastGems or gems), 0)
        self.LastGems = gems
        self.Gained = (self.Gained or 0) + gained
        table.insert(self.Samples, {
            At = os.clock(),
            Gems = self.Gained,
        })
        while os.clock() - self.Samples[1].At > STATS.Window do
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:GemsPerHour()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At - first.At < STATS.Interval then
        return 0
    end
    return (last.Gems - first.Gems) / (last.At - first.At) * 3600
end

local DOWNLOAD_SECONDS = 8
local FRESH_SECONDS = 0.5

local function import(path)
    local url = LINKS.Root .. path
    local download = Downloads[url]
    local patience = download.Cached and FRESH_SECONDS or DOWNLOAD_SECONDS
    waitUntil(patience - (os.clock() - (download.StartedAt or os.clock())), function()
        return download.Finished
    end)
    local source = download.Source or download.Cached
    local run = source and loadstring(source)
    for attempt = 1, 4 do
        if run then
            break
        end
        task.wait(attempt - 1)
        local success, result = pcall(game.HttpGet, game, url)
        source = success and result or tostring(result)
        run = loadstring(source)
    end
    Downloads[url] = nil
    return assert(run, `[Silence] Download failed: {source}`)()
end

local Library = import("libraries/silenceui/loader.luau")
local TextsLoaded, Texts = pcall(function()
    return import("Loader/Texts.luau")
end)

if Script.Destroyed then
    return
end

if not Game.IsSupported then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Silence",
            Text = "Your executor cannot run this script.",
            Duration = 12,
        })
    end)
    Script:Destroy()
    return
end

local KEYWORDS = {
    ["Full Auto"] = "auto farm, everything, afk, autofarm, all",
    ["Auto Skills"] = "ultimate, special, abilities, auto battle",
    ["Max Speed"] = "battle speed, fast, 2x, 3x",
    ["Auto Secret Boss"] = "secret, fight, treasure",
    ["Auto Story"] = "chapter, stage, campaign, farm, stars",
    ["Auto Raid"] = "raid boss, farm, gear, medal",
    ["Boss"] = "raid boss, select, target",
    ["Difficulty"] = "normal, nightmare, abyss, hard",
    ["Auto Boss Rush"] = "bijuu, rush, beast egg",
    ["Auto Elemental Rush"] = "element, fire, water, nature, light, dark, daily",
    ["Auto World Boss"] = "world boss, bags, damage",
    ["Auto Arena"] = "pvp, ranked, season, tickets",
    ["Auto Summon"] = "roll, gacha, spin, pull, hero, unit",
    ["Banner"] = "limited, standard, gacha, event",
    ["Keep Gems"] = "save gems, reserve, minimum",
    ["Free Summon"] = "daily, free x10, roll",
    ["Auto Best Team"] = "equip best, lineup, units, strongest",
    ["Auto Level Up"] = "scroll, xp, experience, units",
    ["Auto Star Up"] = "duplicates, dupes, grade, stars",
    ["Auto Awaken"] = "evolve, evolution, ascend",
    ["Auto Craft Mythic"] = "mythic token, blacksmith",
    ["Auto Crest"] = "roll, reroll, trait, crest token",
    ["Target Crest"] = "rarity, legendary, mythic, secret, stop at",
    ["Auto Equip Best"] = "items, weapons, equipment, strongest",
    ["Auto Upgrade"] = "enhance, level, gear, items",
    ["Auto Craft Gear"] = "blacksmith, fragments, legendary",
    ["Auto Reforge"] = "reroll, ore, quality, stats",
    ["Target Grade"] = "quality, stop at, tier",
    ["Auto Salvage"] = "sell, delete, trash, bag full, inventory",
    ["Rarities"] = "common, epic, legendary, mythic, filter",
    ["Keep From Grade"] = "protect, lock, quality, filter",
    ["Auto Hatch"] = "egg, open, beast egg",
    ["Auto Equip Pet"] = "best pet, strongest",
    ["Auto Fuse"] = "merge, combine, stars, pets",
    ["Auto Sell"] = "pets, extras, inventory, gems",
    ["Auto Eat"] = "ramen, cook, food, buff, boost",
    ["Meal"] = "ramen, cook, food, buff",
    ["Auto Claim"] = "rewards, collect, daily, quests, free",
    ["Rewards"] = "daily, missions, index, offline, mail, group",
    ["Auto Redeem Codes"] = "codes, promo, gift code, free gems",
    ["Auto Guild Rewards"] = "check in, chest, pass, clan",
    ["Auto Tavern"] = "expedition, missions, send heroes",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, culling, pets, optimize",
    ["Auto Reconnect"] = "rejoin, auto rejoin, disconnect, kicked, anti afk",
    ["Private Server Link"] = "vip server, ps link, rejoin",
    ["Last Problem"] = "error, bug, report",
    ["Made by"] = "credits, creator, developer, owner, team",
    ["Version"] = "update, changelog",
    ["Copy Discord Invite"] = "support, help, ticket, server, contact",
    ["Copy GitHub Link"] = "source code, open source, repository",
}

local Window = Library:CreateWindow({
    Title = "Silence",
    Description = `Anime Pixel Legends V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "AnimePixelLegends",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/AnimePixelLegends/Languages/{}.json",
})

if Script.Destroyed then
    Window:Destroy()
    return
end

for name, module in Modules do
    Script[name] = module
end
Script.Window = Window

function Script:Shutdown()
    Window:Destroy()
    Modules.Control:Halt()
    Root:Close()
end

Window.OnDestroy = function()
    Script:Destroy()
end

Modules.Protection:StartAntiAfk()
Modules.Modes:Start()
Modules.Stats:Start()
Root:Loop("Control", 0.25, function()
    Modules.Control:Step()
end)
Root:Loop("Tasks", 0.25, function()
    Modules.Control:Work()
end)
Root:Spawn(function()
    local success, isMember = pcall(LocalPlayer.IsInGroup, LocalPlayer, Game.Defs.Group.id)
    Modules.Rewards.IsMember = success and isMember
end)

Window:AddButton({
    Icon = "discord",
    Title = "Discord",
    Color = COLORS.Purple,
    Link = LINKS.Discord,
})
Window:AddButton({
    Icon = "github",
    Title = "GitHub",
    Color = COLORS.Gray,
    Link = LINKS.GitHub,
})

function Modules.Reconnect:Remember()
    if Window.SaveSession then
        Window:SaveSession()
    end
end

local Tabs = {}
local TAB_LIST = {
    {
        Title = "Farming",
        Icon = "swords",
        Color = COLORS.Orange,
    },
    {
        Title = "Heroes",
        Icon = "users",
        Color = COLORS.Purple,
    },
    {
        Title = "Gear",
        Icon = "shield",
        Color = COLORS.Blue,
    },
    {
        Title = "Pets & Food",
        Icon = "paw-print",
        Color = COLORS.Yellow,
    },
    {
        Title = "Rewards",
        Icon = "gift",
        Color = COLORS.Green,
    },
    {
        Title = "Stats",
        Icon = "chart-column",
        Color = COLORS.Cyan,
    },
    {
        Title = "Settings",
        Icon = "settings",
        Color = COLORS.Gray,
    },
}

for _, tab in TAB_LIST do
    Tabs[tab.Title] = Window:Tab({
        Title = tab.Title,
        Icon = tab.Icon,
        Color = tab.Color,
    })
end

local shownTexts = {}
local function show(label, text)
    if shownTexts[label] ~= text then
        shownTexts[label] = text
        label:SetValue(text)
    end
end

local PAGE_CHECK_SECONDS = 0.1
local pageUpdates = {}

local function isShown(tab)
    return not Window.Minimized and (Window.Searching or Window.Selected == tab)
end

local function refreshPage(tab, name, interval, callback)
    table.insert(pageUpdates, {
        Tab = tab,
        Name = name,
        Interval = interval,
        Callback = callback,
        NextAt = 0,
    })
    Modules.Errors:Guard(name, callback)
end

Root:Loop("Pages", PAGE_CHECK_SECONDS, function()
    for _, update in pageUpdates do
        if not isShown(update.Tab) then
            update.NextAt = 0
        elseif os.clock() >= update.NextAt then
            update.NextAt = os.clock() + update.Interval
            Modules.Errors:Guard(update.Name, update.Callback)
        end
    end
end)

local function addSwitch(section, title, key, icon, color)
    return section:Switch({
        Title = title,
        Icon = icon,
        Color = color,
        Callback = function(enabled)
            Modules.Control.Switches[key] = enabled
        end,
    })
end

do
    local AutoSection = Tabs.Farming:Section({
        Title = "Full Auto",
    })
    AutoSection:Switch({
        Title = "Full Auto",
        Icon = "sparkles",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Control.Auto = enabled
        end,
    })
    local StatusLabel = AutoSection:Label({
        Title = "Status",
        Icon = "play",
        Color = COLORS.Green,
    })

    local WavesSection = Tabs.Farming:Section({
        Title = "Waves",
    })
    addSwitch(WavesSection, "Auto Skills", "Skills", "zap", COLORS.Yellow)
    addSwitch(WavesSection, "Max Speed", "Speed", "fast-forward", COLORS.Blue)
    addSwitch(WavesSection, "Auto Secret Boss", "Secret", "skull", COLORS.Red)

    addSwitch(Tabs.Farming:Section({
        Title = "Story",
    }), "Auto Story", "Story", "book-open", COLORS.Green)

    local RaidSection = Tabs.Farming:Section({
        Title = "Raids",
    })
    addSwitch(RaidSection, "Auto Raid", "Raids", "swords", COLORS.Orange)
    RaidSection:Dropdown({
        Title = "Boss",
        Icon = "skull",
        Color = COLORS.Red,
        Values = Modules.Raids:BossTitles(),
        Default = RAIDS.Best,
        Callback = function(title)
            Modules.Raids.Boss = title
        end,
    })
    RaidSection:Dropdown({
        Title = "Difficulty",
        Icon = "flame",
        Color = COLORS.Orange,
        Values = Modules.Raids:DifficultyTitles(),
        Default = RAIDS.Best,
        Callback = function(title)
            Modules.Raids.Difficulty = title
        end,
    })

    local ModesSection = Tabs.Farming:Section({
        Title = "More Modes",
    })
    addSwitch(ModesSection, "Auto Boss Rush", "Rush", "flame", COLORS.Red)
    addSwitch(ModesSection, "Auto Elemental Rush", "Elements", "droplets", COLORS.Cyan)
    addSwitch(ModesSection, "Auto World Boss", "WorldBoss", "globe", COLORS.Green)
    addSwitch(ModesSection, "Auto Arena", "Arena", "trophy", COLORS.Yellow)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local SummonSection = Tabs.Heroes:Section({
        Title = "Summon",
    })
    addSwitch(SummonSection, "Auto Summon", "Summon", "sparkles", COLORS.Purple)
    SummonSection:Dropdown({
        Title = "Banner",
        Icon = "flag",
        Color = COLORS.Blue,
        Values = (Modules.Summon:Banners()),
        Default = SUMMON.Standard,
        Callback = function(title)
            Modules.Summon.Banner = title
        end,
    })
    SummonSection:Textbox({
        Title = "Keep Gems",
        Icon = "gem",
        Color = COLORS.Cyan,
        Placeholder = "0",
        Callback = function(text)
            Modules.Summon.Keep = math.max(tonumber(text) or 0, 0)
        end,
    })
    addSwitch(SummonSection, "Free Summon", "Free", "ticket", COLORS.Green)

    local HeroSection = Tabs.Heroes:Section({
        Title = "Heroes",
    })
    addSwitch(HeroSection, "Auto Best Team", "Team", "users", COLORS.Blue)
    addSwitch(HeroSection, "Auto Level Up", "Level", "trending-up", COLORS.Green)
    addSwitch(HeroSection, "Auto Star Up", "Dupes", "star", COLORS.Yellow)
    addSwitch(HeroSection, "Auto Awaken", "Awaken", "sun", COLORS.Orange)
    addSwitch(HeroSection, "Auto Craft Mythic", "Mythics", "hammer", COLORS.Red)

    local CrestSection = Tabs.Heroes:Section({
        Title = "Crests",
    })
    addSwitch(CrestSection, "Auto Crest", "Crests", "badge", COLORS.Purple)
    CrestSection:Dropdown({
        Title = "Target Crest",
        Icon = "target",
        Color = COLORS.Yellow,
        Values = Modules.Crests:Titles(),
        Default = CRESTS.Default,
        Callback = function(title)
            Modules.Crests.Target = title
        end,
    })
end

do
    local GearSection = Tabs.Gear:Section({
        Title = "Gear",
    })
    addSwitch(GearSection, "Auto Equip Best", "Equip", "shield", COLORS.Blue)
    addSwitch(GearSection, "Auto Upgrade", "Upgrade", "trending-up", COLORS.Green)
    addSwitch(GearSection, "Auto Craft Gear", "CraftGear", "hammer", COLORS.Orange)

    local grades = {}
    for _, grade in Game.Equip.Grades do
        if not grade.x then
            table.insert(grades, grade.id)
        end
    end
    local ReforgeSection = Tabs.Gear:Section({
        Title = "Reforge",
    })
    addSwitch(ReforgeSection, "Auto Reforge", "Reforge", "anvil", COLORS.Purple)
    ReforgeSection:Dropdown({
        Title = "Target Grade",
        Icon = "target",
        Color = COLORS.Yellow,
        Values = table.clone(grades),
        Default = Modules.Gear.ReforgeGrade,
        Callback = function(title)
            Modules.Gear.ReforgeGrade = title
        end,
    })

    local SalvageSection = Tabs.Gear:Section({
        Title = "Salvage",
    })
    addSwitch(SalvageSection, "Auto Salvage", "Salvage", "recycle", COLORS.Red)
    local rows = Modules.Gear:SalvageRows()
    Modules.Gear.Salvage = selected({rows[1]})
    SalvageSection:Dropdown({
        Title = "Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = rows,
        Default = {rows[1]},
        Multi = true,
        Callback = function(titles)
            Modules.Gear.Salvage = selected(titles)
        end,
    })
    SalvageSection:Dropdown({
        Title = "Keep From Grade",
        Icon = "lock",
        Color = COLORS.Green,
        Values = table.clone(grades),
        Default = Modules.Gear.KeepGrade,
        Callback = function(title)
            Modules.Gear.KeepGrade = title
        end,
    })
end

do
    local Tab = Tabs["Pets & Food"]
    local PetsSection = Tab:Section({
        Title = "Pets",
    })
    addSwitch(PetsSection, "Auto Hatch", "Hatch", "egg", COLORS.Yellow)
    addSwitch(PetsSection, "Auto Equip Pet", "EquipPet", "star", COLORS.Orange)
    addSwitch(PetsSection, "Auto Fuse", "Fuse", "combine", COLORS.Purple)
    addSwitch(PetsSection, "Auto Sell", "SellPets", "banknote", COLORS.Green)

    local FoodSection = Tab:Section({
        Title = "Food",
    })
    addSwitch(FoodSection, "Auto Eat", "Food", "soup", COLORS.Red)
    FoodSection:Dropdown({
        Title = "Meal",
        Icon = "utensils",
        Color = COLORS.Orange,
        Values = Modules.Food:Titles(),
        Default = FOOD.Best,
        Callback = function(title)
            Modules.Food.Meal = title
        end,
    })
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim", "Claim", "gift", COLORS.Purple)
    Modules.Rewards.Selected = selected(REWARDS.Titles)
    RewardSection:Dropdown({
        Title = "Rewards",
        Icon = "list-checks",
        Color = COLORS.Blue,
        Values = table.clone(REWARDS.Titles),
        Default = table.clone(REWARDS.Titles),
        Multi = true,
        Callback = function(titles)
            Modules.Rewards.Selected = selected(titles)
        end,
    })
    addSwitch(RewardSection, "Auto Redeem Codes", "Codes", "ticket", COLORS.Green)

    local GuildSection = Tabs.Rewards:Section({
        Title = "Guild",
    })
    addSwitch(GuildSection, "Auto Guild Rewards", "Guild", "castle", COLORS.Yellow)
    addSwitch(GuildSection, "Auto Tavern", "Tavern", "beer", COLORS.Orange)
end

do
    local number = Modules.Format.Number
    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Gems per Hour", "trending-up", COLORS.Green},
        {"Summons", "sparkles", COLORS.Purple},
        {"Story Wins", "book-open", COLORS.Green},
        {"Raid Wins", "swords", COLORS.Orange},
        {"Secret Bosses", "skull", COLORS.Red},
        {"Pets Hatched", "egg", COLORS.Yellow},
    } do
        labels[entry[1]] = SessionSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end
    local ProblemLabel = SessionSection:Label({
        Title = "Last Problem",
        Icon = "triangle-alert",
        Color = COLORS.Red,
        Callback = function()
            if not Modules.Errors.Last then
                return
            end
            local copied = pcall(setclipboard or toclipboard, Modules.Errors:Describe())
            Window:Notify({
                Title = "Last Problem",
                Text = copied and "Copied. Please report it on Discord." or Modules.Errors:Describe(),
                Icon = "triangle-alert",
                Color = COLORS.Red,
            })
        end,
    })

    local StatsSection = Tabs.Stats:Section({
        Title = "Your Stats",
    })
    for _, entry in {
        {"Level", "star", COLORS.Yellow},
        {"Power", "zap", COLORS.Orange},
        {"Gems", "gem", COLORS.Cyan},
        {"Wave", "waves", COLORS.Blue},
        {"Best Wave", "trophy", COLORS.Yellow},
        {"Ore", "pickaxe", COLORS.Gray},
    } do
        labels[entry[1]] = StatsSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end

    refreshPage(Tabs.Stats, "Stats Page", 1, function()
        local data, wins = Modules.Data, Modules.Modes.Wins
        show(labels["Runtime"], Modules.Format.Duration(os.clock() - Modules.Control.StartedAt))
        show(labels["Gems per Hour"], number(Modules.Stats:GemsPerHour()))
        show(labels["Summons"], tostring(Modules.Summon.Done))
        show(labels["Story Wins"], tostring(wins.Story or 0))
        show(labels["Raid Wins"], tostring(wins.Raid or 0))
        show(labels["Secret Bosses"], tostring(wins.Secret or 0))
        show(labels["Pets Hatched"], tostring(Modules.Pets.Hatched))
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Level"], tostring(data:Number("level")))
        show(labels["Power"], number(data:Power()))
        show(labels["Gems"], number(data:Number("gems")))
        show(labels["Wave"], tostring(data:Number("wave")))
        show(labels["Best Wave"], tostring(data:Number("best")))
        show(labels["Ore"], number(data:Number("ore")))
    end)
end

do
    local PerformanceSection = Tabs.Settings:Section({
        Title = "Performance",
    })
    PerformanceSection:Switch({
        Title = "Simple Anti Lag",
        Icon = "gauge",
        Color = COLORS.Green,
        Save = true,
        Callback = function(enabled)
            Modules.AntiLag:SetSimple(enabled)
        end,
    })
    PerformanceSection:Switch({
        Title = "Smart Anti Lag",
        Icon = "cpu",
        Color = COLORS.Orange,
        Save = true,
        Callback = function(enabled)
            Modules.AntiLag:SetSmart(enabled)
        end,
    })
end

do
    Tabs.Settings:Section({
        Title = "Language",
    }):LanguagePicker({
        Icon = "languages",
        Color = COLORS.Blue,
    })

    local ConnectionSection = Tabs.Settings:Section({
        Title = "Connection",
    })
    ConnectionSection:Switch({
        Title = "Auto Reconnect",
        Icon = "wifi",
        Color = COLORS.Green,
        Save = true,
        Callback = function(enabled)
            Modules.Reconnect:SetEnabled(enabled)
        end,
    })
    ConnectionSection:Textbox({
        Title = "Private Server Link",
        Icon = "link",
        Color = COLORS.Gray,
        Placeholder = "Optional",
        Save = true,
        Callback = function(link)
            Modules.Reconnect.Link = link
            local _, valid = Modules.Reconnect:ParseLink()
            if not valid then
                Window:Notify({
                    Title = "Private Server Link",
                    Text = "This is not a Roblox private server link.",
                    Icon = "link",
                    Color = COLORS.Red,
                })
            end
        end,
    })

    local ServerSection = Tabs.Settings:Section({
        Title = "Server Hop",
    })
    local function hop(choose)
        if Modules.Servers.IsHopping then
            return
        end
        Window:Notify({
            Title = "Server Hop",
            Text = "Looking for a server.",
            Icon = "server",
            Color = COLORS.Blue,
        })
        local _, joined = Modules.Errors:Guard("Server Hop", Modules.Servers.Hop, Modules.Servers, choose)
        if joined ~= true then
            Window:Notify({
                Title = "Server Hop",
                Text = "No server could be joined. Try again in a moment.",
                Icon = "triangle-alert",
                Color = COLORS.Red,
            })
        end
    end
    ServerSection:Button({
        Title = "Join Random Server",
        Flag = false,
        Callback = function()
            hop(Modules.Servers.PickRandom)
        end,
    })
    ServerSection:Button({
        Title = "Join Small Server",
        Flag = false,
        Callback = function()
            hop(Modules.Servers.PickSmallest)
        end,
    })

    Window:AddConfigTab()
    Window:AddAppearanceTab()
end

do
    local TEAM = {
        {
            Name = "Henrik",
            Role = "Creator, @xyzhenrik",
            Image = "assets/henrik.png",
            Icon = "crown",
            Color = COLORS.Yellow,
        },
        {
            Name = "Claude",
            Role = "Best AI, here since day one",
            Icon = "sparkles",
            Color = COLORS.Orange,
        },
    }

    local InfoTab = Window:Tab({
        Title = "Info",
        Icon = "info",
        Color = COLORS.Gray,
    })
    local TeamSection = InfoTab:Section({
        Title = "Made by",
    })
    for _, member in TEAM do
        TeamSection:Label({
            Title = member.Name,
            Value = member.Role,
            Icon = member.Icon,
            Image = member.Image and LINKS.Root .. member.Image,
            KeepIcon = true,
            Color = member.Color,
        })
    end

    local AboutSection = InfoTab:Section({
        Title = "Silence",
    })
    AboutSection:Label({
        Title = "Version",
        Value = VERSION,
        Icon = "tag",
        Color = COLORS.Purple,
    })
    AboutSection:Button({
        Title = "Copy Discord Invite",
        Flag = false,
        Link = LINKS.Discord,
    })
    AboutSection:Button({
        Title = "Copy GitHub Link",
        Flag = false,
        Link = LINKS.GitHub,
    })
end

if Window.RestoreSession then
    Window:RestoreSession(RECONNECT.ResumeSeconds)
end
