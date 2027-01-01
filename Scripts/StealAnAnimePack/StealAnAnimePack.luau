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
    CollectionService = game:GetService("CollectionService"),
    GuiService = game:GetService("GuiService"),
    HttpService = game:GetService("HttpService"),
    Lighting = game:GetService("Lighting"),
    LinkingService = game:GetService("LinkingService"),
    NetworkClient = game:GetService("NetworkClient"),
    PathfindingService = game:GetService("PathfindingService"),
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    RunService = game:GetService("RunService"),
    TeleportService = game:GetService("TeleportService"),
    UserInputService = game:GetService("UserInputService"),
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceStealAnAnimePack then
    Environment.SilenceStealAnAnimePack:Destroy()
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
    if Environment.SilenceStealAnAnimePack == self then
        Environment.SilenceStealAnAnimePack = nil
    end
end

Environment.SilenceStealAnAnimePack = Script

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

if _G.SilenceStealAnAnimePackRuntime then
    pcall(_G.SilenceStealAnAnimePackRuntime.Destroy, _G.SilenceStealAnAnimePackRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Control = {},
    Plan = {},
    Steal = {},
    Base = {},
    Training = {},
    Upgrades = {},
    Units = {},
    Rewards = {},
    Codes = {},
    Stats = {},
    Servers = {},
    Protection = {},
    Display = {},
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

function Modules.Character:Bind(model)
    local humanoid = model:WaitForChild("Humanoid", 15)
    local root = model:WaitForChild("HumanoidRootPart", 15)
    if not humanoid or not root or LocalPlayer.Character ~= model then
        return
    end
    self.Model = model
    self.Humanoid = humanoid
    self.Root = root
end

function Modules.Character:IsAlive()
    return self.Root ~= nil and self.Root.Parent ~= nil and self.Humanoid.Health > 0
end

function Modules.Character:Refresh()
    local model = LocalPlayer.Character
    local humanoid = model and model:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or not model:FindFirstChild("HumanoidRootPart") then
        return false
    end
    if self.Model ~= model or not self:IsAlive() then
        self:Bind(model)
    end
    return self:IsAlive()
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

local SCAN_PER_FRAME = 3000
local EFFECTS = {
    Beam = true,
    Fire = true,
    ParticleEmitter = true,
    PointLight = true,
    Smoke = true,
    Sparkles = true,
    SpotLight = true,
    SurfaceLight = true,
    Trail = true,
}
Modules.Display.EffectsScope = Scope.new(Root)
Modules.Display.Owners = {}

function Modules.Display:SetEffectsHidden(owner, isWanted)
    self.Owners[owner] = isWanted or nil
    local hidden = next(self.Owners) ~= nil
    if hidden == self.AreEffectsHidden then
        return
    end
    self.AreEffectsHidden = hidden
    self.EffectsScope:Clean()
    if not hidden then
        return
    end
    local changed = {}
    local function hide(instance)
        if not EFFECTS[instance.ClassName] then
            return
        end
        if instance.Enabled then
            changed[instance] = true
            instance.Enabled = false
        end
    end
    self.EffectsScope:Add(function()
        for instance in changed do
            instance.Enabled = true
        end
    end)
    self.EffectsScope:Override(Services.Lighting, "GlobalShadows", false)
    self.EffectsScope:Connect(workspace.DescendantAdded, hide)
    self.EffectsScope:Connect(workspace.DescendantRemoving, function(instance)
        if changed[instance] then
            changed[instance] = nil
            instance.Enabled = true
        end
    end)
    self.EffectsScope:Spawn(function()
        for index, instance in workspace:GetDescendants() do
            hide(instance)
            if index % SCAN_PER_FRAME == 0 then
                task.wait()
            end
        end
    end)
end

local RECONNECT = {
    Delay = 10,
    Retry = 30,
    DropSeconds = 2,
    ResumeSeconds = 180,
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceStealAnAnimePack then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

local Game = {
    Remotes = loadModule("Shared/Modules/Remotes"),
    Player = loadModule("Shared/Modules/DataReceiver/PlayerData"),
    Server = loadModule("Shared/Modules/DataReceiver/ServerData"),
    Clock = loadModule("Shared/Modules/ServerClock"),
    Packs = loadModule("Shared/Configs/PacksConfig"),
    Characters = loadModule("Shared/Configs/CharacterConfig"),
    Stages = loadModule("Shared/Configs/StageConfig"),
    StageParts = loadModule("Shared/Utilities/StageUtil"),
    Plots = loadModule("Shared/Utilities/PlotUtil"),
    Placement = loadModule("Shared/Utilities/PlacementUtil"),
    HatcheryParts = loadModule("Shared/Utilities/HatcheryUtil"),
    SafeZone = loadModule("Shared/Utilities/SafeZoneUtil"),
    Speed = loadModule("Shared/Configs/SpeedConfig"),
    Treadmill = loadModule("Shared/Configs/TreadmillConfig"),
    TreadmillParts = loadModule("Shared/Utilities/TreadmillUtil"),
    Base = loadModule("Shared/Configs/BaseUpgradeConfig"),
    Luck = loadModule("Shared/Configs/LuckMachineConfig"),
    Auras = loadModule("Shared/Configs/AurasConfig"),
    Coaches = loadModule("Shared/Utilities/CoachUtil"),
    Rebirth = loadModule("Shared/Utilities/RebirthUtil"),
    Mutate = loadModule("Shared/Configs/MutateConfig"),
    Mutations = loadModule("Shared/Configs/MutationConfig"),
    Index = loadModule("Shared/Configs/IndexConfig"),
    Daily = loadModule("Shared/Utilities/DailyRewardsUtil"),
    Night = loadModule("Shared/Utilities/NightUtil"),
    Tutorial = findModule("Shared/Configs/TutorialConfig"),
    Events = findModule("Shared/Configs/AdminAbuseConfig"),
    Trap = findModule("Shared/Configs/TrapConfig"),
    Awakened = findModule("Shared/Configs/AwakenedForms"),
    Camera = findModule("Shared/Modules/ClientFX"),
    Performance = findModule("Shared/Modules/PerformanceMode"),
    Interface = findModule("UI/Controller"),
}
Game.IsSupported = true
for _, name in {
    "Remotes", "Player", "Server", "Clock", "Packs", "Characters", "Stages", "StageParts", "Plots", "Placement",
    "HatcheryParts", "SafeZone", "Speed", "Treadmill", "TreadmillParts", "Base", "Luck", "Auras", "Coaches",
    "Rebirth", "Mutate", "Mutations", "Index", "Daily", "Night",
} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local STEPS = {
    Treadmill = 6,
    Base = 7,
    Train = 8,
    SecondPack = 9,
    SecondPlace = 11,
    Luck = 12,
    Aura = 14,
    Gift = 15,
}

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function invoke(namespace, name, ...)
    local result = Game.Remotes.Get(namespace, name):Invoke(...)
    local isTable = type(result) == "table"
    return isTable and result.Success == true, isTable and result or {}
end

local function press(prompt, seconds)
    local session = Modules.Control.Session
    local function release()
        prompt:InputHoldEnd()
    end
    session:Add(release)
    prompt:InputHoldBegin()
    task.wait(seconds)
    session:Remove(release)
    release()
end

function Modules.Data:Get(key)
    return Game.Player.Get(key)
end

function Modules.Data:Number(key)
    local value = tonumber(Game.Player.Get(key))
    return value and value == value and value or 0
end

function Modules.Data:IsReady()
    return Game.Player.Get("Inventory") ~= nil and self:Plot() ~= nil
end

function Modules.Data:Step()
    if Game.Player.Get("TutorialComplete") == true then
        return nil
    end
    return tonumber(Game.Player.Get("TutorialStep"))
end

function Modules.Data:Plot()
    return Game.Plots.GetPlotByUserId(LocalPlayer.UserId)
end

function Modules.Data:Area()
    local plot = self:Plot()
    return plot and Game.Plots.GetAnimeArea(plot.Name)
end

function Modules.Data:Records(name)
    local inventory = Game.Player.Get("Inventory")
    local packs = type(inventory) == "table" and inventory.Packs
    return type(packs) == "table" and packs[name] or {}
end

function Modules.Data:Units()
    local units = {}
    for _, name in {"Backpack", "Placed"} do
        for _, record in self:Records(name) do
            if Game.Packs.IsCharacter(record) and record.CharacterName then
                table.insert(units, {
                    Record = record,
                    Income = Game.Characters.Income(record),
                    IsPlaced = name == "Placed",
                })
            end
        end
    end
    return units
end

function Modules.Data:Capacity()
    return Game.Base.GetUnitCapacity(Game.Packs.Placement.MaxEquippedOnPlot, self:Number("BaseUpgradeLevel"))
end

function Modules.Data:Weakest()
    local weakest, used = math.huge, 0
    for _, unit in self:Units() do
        if unit.IsPlaced then
            used += 1
            weakest = math.min(weakest, unit.Income)
        end
    end
    local capacity = self:Capacity()
    return used < capacity and 0 or weakest, used, capacity
end

function Modules.Data:Income()
    local total = 0
    for _, unit in self:Units() do
        total += unit.IsPlaced and unit.Income or 0
    end
    return total * Game.Rebirth.GetCashMultiplier(self:Number("Rebirths"))
end

function Modules.Data:RarityTitles()
    local found, titles = {}, {}
    for _, stage in Game.Stages.GetRuntimeStageNames() do
        for _, pack in Game.Packs.GetPacksForStage(stage) do
            local character = Game.Characters.Get(pack.PackName)
            if character and not found[character.Rarity] then
                found[character.Rarity] = true
                table.insert(titles, character.Rarity)
            end
        end
    end
    table.sort(titles, function(first, second)
        return (Game.Packs.RarityRank[first] or 0) < (Game.Packs.RarityRank[second] or 0)
    end)
    return titles
end

function Modules.Data:NightIn()
    if Game.Night.IsActive() then
        return 0
    end
    local folder = Game.Night.GetFolder()
    local endsAt = folder and tonumber(folder:GetAttribute("NightPhaseEndsAt"))
    return endsAt and endsAt - Game.Clock.Now() or math.huge
end

local WALK = {
    Radius = 2.5,
    Height = 5,
    Spacing = 8,
    Touch = 2,
    TouchSeconds = 0.06,
    StuckSeconds = 0.8,
    Attempts = 10,
    SideStep = 8,
    Progress = 15,
    FreeAfter = 2,
    StepOffSeconds = 1.5,
    Misses = 4,
    MissSeconds = 0.25,
    TurnDegrees = 35,
    TurnSpeed = 45,
    TurnBrake = 8,
    Leg = 600,
    LockSeconds = 12,
    GapSeconds = 0.5,
}

local PADS = {
    Label = "WindowPad",
    Cost = 100,
    Margin = 6,
    Height = 1,
    LegStep = 30,
    Turns = 12,
    Interval = 1,
    Paths = {
        {"FriendBoost", "Hitbox"},
        {"Game", "Stands", "AuraShop"},
        {"Game", "Stands", "AnimeSell"},
        {"Game", "Stands", "CoachShop"},
        {"Game", "Stands", "CraftMachine"},
        {"Game", "Stands", "Grade"},
        {"Game", "Stands", "Rayleigh", "Radius"},
        {"Game", "Stands", "Tower"},
        {"SummonSite", "Site", "Pad", "Ring"},
        {"dungeon portal", "DungeonPad", "Ring"},
        {"KrampusPortal", "Ring"},
    },
}

Modules.Walk.Pads = {}

function Modules.Walk:SetPad(key, source, radius)
    source = source and source:IsA("BasePart") and source or nil
    local pad = self.Pads[key]
    if pad and (pad.Source ~= source or pad.Position ~= source.Position) then
        pad.Part:Destroy()
        self.Pads[key] = nil
        pad = nil
    end
    if not source or pad then
        return
    end
    radius = radius or math.max(source.Size.X, source.Size.Z) * 0.5
    local width = (radius + PADS.Margin) * 2
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.Transparency = 1
    part.Size = Vector3.new(width, PADS.Height, width)
    part.Position = source.Position
    local modifier = Instance.new("PathfindingModifier")
    modifier.Label = PADS.Label
    modifier.Parent = part
    part.Parent = workspace
    self.Pads[key] = {
        Source = source,
        Position = source.Position,
        Radius = radius,
        Part = part,
    }
end

function Modules.Walk:WatchPads()
    local function find(path)
        local source = workspace
        for _, name in path do
            source = source and source:FindFirstChild(name)
        end
        return source
    end
    for key, path in PADS.Paths do
        self:SetPad(key, find(path))
    end
    self:SetPad("Machine", find(Game.Mutate.Machine.Pad), Game.Mutate.Machine.Radius)
    local treadmill = Game.TreadmillParts.GetMachine(LocalPlayer.UserId)
    self:SetPad("Treadmill", treadmill and Game.TreadmillParts.GetPrimary(treadmill))
end

Root:Add(function()
    for _, pad in Modules.Walk.Pads do
        pad.Part:Destroy()
    end
    table.clear(Modules.Walk.Pads)
end)

function Modules.Walk:IsCrossing(from, to, goal)
    if self.IgnoresPads then
        return false
    end
    local offset = flat(to - from)
    local length = offset.Magnitude
    for _, pad in self.Pads do
        local reach = pad.Radius + PADS.Margin * 0.5
        local center = flat(pad.Position - from)
        local share = length > 0 and math.clamp(center:Dot(offset) / (length * length), 0, 1) or 0
        local isGoal = goal ~= nil and flat(goal - pad.Position).Magnitude <= reach
        if not isGoal and (center - offset * share).Magnitude < reach then
            return true
        end
    end
    return false
end

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:IsLocked()
    local character = Modules.Character
    local humanoid = character.Humanoid
    return humanoid.PlatformStand or humanoid.Sit or humanoid.WalkSpeed <= 0 or Modules.Training:IsActive()
        or character.Model:GetAttribute("Ragdolled") == true
        or Game.Trap ~= nil and character.Model:GetAttribute(Game.Trap.TrappedAttribute) == true
end

function Modules.Walk:Stop()
    self.MovingAt = nil
    if Modules.Character:IsAlive() then
        local humanoid = Modules.Character.Humanoid
        humanoid:MoveTo(Modules.Character.Root.Position)
        if not self:IsLocked() then
            humanoid.WalkSpeed = Game.Speed.MinimumWalkSpeed
        end
    end
end

function Modules.Walk:Pace()
    local pace = Game.Speed.ToWalkSpeed(Modules.Data:Number("Speed"), Modules.Data:Get("SlowMode") == true)
    local carried = Modules.Steal:Carried()
    if carried and carried.Heavy and Game.Events then
        pace = math.max(pace * Game.Events.GetCarrySpeedMultiplier(carried.Weight), Game.Events.Rocket.CarrySpeed.MinimumWalkSpeed)
    end
    return pace
end

function Modules.Walk:TurnPace(point, following)
    if not following then
        return math.huge
    end
    local offset = flat(point.Position - Modules.Character.Root.Position)
    local ahead = flat(following.Position - point.Position)
    if offset.Magnitude < 0.1 or ahead.Magnitude < 0.1 or math.deg(offset:Angle(ahead)) < WALK.TurnDegrees then
        return math.huge
    end
    return math.max(WALK.TurnSpeed, offset.Magnitude * WALK.TurnBrake)
end

function Modules.Walk:KeepPace(limit)
    if self:IsLocked() then
        self.MovingAt = nil
        return
    end
    local now = os.clock()
    if not self.MovingAt or now - self.PacedAt > WALK.GapSeconds then
        self.MovingAt = now
    end
    self.PacedAt = now
    local isRunning = now - self.MovingAt >= Game.Speed.AccelerationDelaySeconds
    local pace = isRunning and math.min(self:Pace(), limit or math.huge) or Game.Speed.MinimumWalkSpeed
    local humanoid = Modules.Character.Humanoid
    if math.abs(humanoid.WalkSpeed - pace) > 0.1 then
        humanoid.WalkSpeed = pace
    end
end

function Modules.Walk:WaitForLock(isValid)
    Modules.Training:Leave()
    if not Modules.Character:IsAlive() then
        return false
    end
    Modules.Character.Humanoid.Sit = false
    return waitUntil(WALK.LockSeconds, function()
        return not Modules.Character:IsAlive() or not self:IsLocked() or isValid ~= nil and not isValid()
    end)
end

function Modules.Walk:FindPath(goal, leg)
    local origin = Modules.Character.Root.Position
    local offset = flat(goal - origin)
    if offset.Magnitude > leg * 1.3 then
        local length = leg
        while length > PADS.LegStep and self:IsCrossing(origin + offset.Unit * length, origin + offset.Unit * length) do
            length -= PADS.LegStep
        end
        goal = origin + offset.Unit * length
    end
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = true,
        WaypointSpacing = WALK.Spacing,
        Costs = {
            [PADS.Label] = self.IgnoresPads and 1 or PADS.Cost,
        },
    })
    local success = pcall(path.ComputeAsync, path, origin, goal)
    return success and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
end

function Modules.Walk:Follow(points, goal, reach, isValid)
    local character = Modules.Character
    for index = math.min(2, #points), #points do
        local point = points[index]
        local heading = flat(point.Position - (index > 1 and points[index - 1].Position or character.Root.Position))
        local closest, movedAt = math.huge, os.clock()
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while true do
            if not character:IsAlive() or isValid and not isValid() then
                return false
            end
            if self:IsLocked() then
                if not self:WaitForLock(isValid) then
                    return false
                end
                movedAt = os.clock()
                continue
            end
            local touch = math.max(WALK.Touch, character.Humanoid.WalkSpeed * WALK.TouchSeconds)
            if index == #points and flat(goal - point.Position).Magnitude <= touch then
                touch = 1
            end
            local distance = self:Distance(point.Position)
            local following = points[index + 1]
            local isPassed = flat(character.Root.Position - point.Position):Dot(heading) >= 0
            if distance > WALK.Touch and not isPassed and following and self:IsCrossing(character.Root.Position, following.Position, goal) then
                touch = WALK.Touch
            end
            if distance <= touch or self:Distance(goal) <= reach then
                break
            end
            if distance < closest - 0.3 then
                closest, movedAt = distance, os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return false
            end
            self:KeepPace(self:TurnPace(point, following))
            character.Humanoid:MoveTo(point.Position)
            task.wait()
        end
    end
    return true
end

function Modules.Walk:StepAside(attempt)
    local character = Modules.Character
    local origin = character.Root.Position
    local side
    for _ = 1, PADS.Turns do
        local angle = math.random() * math.pi * 2
        side = origin + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep
        if not self:IsCrossing(origin, side) then
            break
        end
    end
    if self:IsLocked() and not self:WaitForLock() or not character:IsAlive() then
        return
    end
    character.Humanoid.Jump = attempt % 2 == 0
    self:KeepPace()
    character.Humanoid:MoveTo(side)
    task.wait(0.4)
end

function Modules.Walk:StepOff()
    local character = Modules.Character
    local pad = self.Pads.Treadmill
    if not pad or self:Distance(pad.Position) > pad.Radius then
        return false
    end
    local side = pad.Position + flat(Modules.Steal:Home() - pad.Position).Unit * (pad.Radius + PADS.Margin)
    character.Humanoid.Jump = true
    return waitUntil(WALK.StepOffSeconds, function()
        if not character:IsAlive() or self:Distance(pad.Position) > pad.Radius + 1 then
            return true
        end
        self:KeepPace(WALK.TurnSpeed)
        character.Humanoid:MoveTo(side)
        return false
    end)
end

function Modules.Walk:To(goal, reach, isValid)
    if not Modules.Character:IsAlive() then
        return false
    end
    if self:Distance(goal) <= reach then
        return true
    end
    Modules.Training:Leave()
    local failures, misses = 0, 0
    self.IgnoresPads = false
    while self:Distance(goal) > reach do
        local before = self:Distance(goal)
        local origin = Modules.Character.Root.Position
        local points = self:FindPath(goal, WALK.Leg * 0.5 ^ misses)
        if points then
            misses = 0
            self:Follow(points, goal, reach, isValid)
        elseif misses < WALK.Misses and Modules.Character:IsAlive() and (not isValid or isValid()) then
            misses += 1
            if not self:StepOff() then
                task.wait(WALK.MissSeconds)
            end
            continue
        end
        if not Modules.Character:IsAlive() or isValid and not isValid() then
            self:Stop()
            return false
        end
        local hasMoved = before - self:Distance(goal) >= 5 or self:Distance(origin) >= WALK.Progress
        if hasMoved then
            self.IgnoresPads = false
        elseif self:Distance(goal) > reach then
            failures += 1
            self.IgnoresPads = failures >= WALK.FreeAfter
            if failures >= WALK.Attempts then
                self:Stop()
                return false
            end
            self:StepAside(failures)
        end
    end
    self:Stop()
    return Modules.Character:IsAlive()
end

local CONTROL = {
    HangSeconds = 300,
    Arena = "KrampusArena",
    RetrySeconds = 4,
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

function Modules.Control:AddTask(entry)
    entry.NextAt = 0
    table.insert(self.Tasks, entry)
end

function Modules.Control:IsOn(key)
    return self.Auto == true or self.Switches[key] == true
end

function Modules.Control:Pick()
    for _, job in self.Jobs do
        if self:IsOn(job.Key) and os.clock() >= job.RetryAt then
            local success, isReady = Modules.Errors:Guard(job.Name, job.Ready, job)
            if success and isReady then
                return job
            end
        end
    end
    return nil
end

function Modules.Control:IsInterrupted(key)
    for _, job in self.Jobs do
        if job.Key == key then
            return false
        end
        if self:IsOn(job.Key) and os.clock() >= job.RetryAt then
            local success, isReady = Modules.Errors:Guard(job.Name, job.Ready, job)
            if success and isReady then
                return true
            end
        end
    end
    return false
end

function Modules.Control:Halt()
    if self.Current then
        self.Current = nil
        self.Session:Clean()
        Modules.Walk:Stop()
        if Modules.Character:IsAlive() then
            task.spawn(function()
                Modules.Training:Leave()
            end)
        end
    end
end

function Modules.Control:Start(job)
    local run = {
        Job = job,
        StartedAt = os.clock(),
    }
    self.Current = run
    self.Shown = job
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
    if not Modules.Data:IsReady() then
        return
    end
    if not Modules.Character:IsAlive() and not Modules.Character:Refresh() then
        self:Halt()
        return
    end
    if LocalPlayer:GetAttribute(CONTROL.Arena) then
        self:Halt()
        self.Shown = nil
        return
    end
    local run = self.Current
    if run then
        if not self:IsOn(run.Job.Key) or os.clock() - run.StartedAt > CONTROL.HangSeconds then
            self:Halt()
        end
        return
    end
    local job = self:Pick()
    if job then
        self:Start(job)
    else
        self.Shown = nil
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
    if self.Shown then
        local detail = self.Shown.Detail and self.Shown:Detail()
        return detail and `{self.Shown.Name}  ·  {detail}` or self.Shown.Name
    end
    for _, list in {self.Jobs, self.Tasks} do
        for _, entry in list do
            if self:IsOn(entry.Key) then
                return "Waiting"
            end
        end
    end
    return "Nothing"
end

local STEAL = {
    Reach = 6,
    HoldExtra = 0.35,
    AnswerSeconds = 1.5,
    SettleSeconds = 3,
    NightMargin = 4,
    SpeedMargin = 1.03,
    PathParts = 12,
    StartDelay = 0.3,
    GuardReach = 10,
    GuardWait = 5,
    EmptySeconds = 30,
    FailLimit = 2,
    ForgetFactor = 1.06,
    TripSeconds = 8,
    NewBonus = 1.5,
    StageLength = 250,
    ScoutReach = 20,
    ScoutSeconds = 6,
}

Modules.Steal.Rarities = nil
Modules.Steal.Stolen = 0
Modules.Steal.Failures = {}
Modules.Steal.Expected = {}
Modules.Steal.Areas = {}
Modules.Steal.EmptyUntil = {}

function Modules.Steal:Carried()
    local stealing = Game.Server.Get("Stealing")
    return type(stealing) == "table" and stealing[tostring(LocalPlayer.UserId)] or nil
end

function Modules.Steal:Home()
    local area = assert(Modules.Data:Area(), "Your base is missing")
    local spawn = Game.Plots.GetSpawn(Modules.Data:Plot().Name)
    local inside = area.CFrame:PointToObjectSpace(spawn and spawn.Position or area.Position)
    local half = area.Size * 0.5
    local point = Vector3.new(
        math.clamp(inside.X, -half.X * 0.7, half.X * 0.7),
        0,
        math.clamp(inside.Z, -half.Z * 0.7, half.Z * 0.7)
    )
    return area.CFrame:PointToWorldSpace(point)
end

function Modules.Steal:SafeEdge(position)
    local zone = Game.SafeZone.Get()
    if not zone or not zone:IsA("BasePart") then
        return self:Home()
    end
    local inside = zone.CFrame:PointToObjectSpace(position)
    local half = zone.Size * 0.5
    return zone.CFrame:PointToWorldSpace(Vector3.new(math.clamp(inside.X, -half.X, half.X), 0, math.clamp(inside.Z, -half.Z, half.Z)))
end

function Modules.Steal:ToSafety(position)
    return flat(self:SafeEdge(position) - position).Magnitude
end

function Modules.Steal:PackIncome(name)
    local known = self.Expected[name]
    if known then
        return known
    end
    local pack = Game.Packs.Get(name)
    local income = Game.Characters.Income({CharacterName = name})
    local success, average = pcall(function()
        local total, weight = 0, 0
        for _, entry in Game.Packs.GetSharedCharacterWeights(pack, Game.Packs.GetDisplayLuck(pack), 1) do
            total += Game.Characters.Income({CharacterName = entry.Name}) * entry.Weight
            weight += entry.Weight
        end
        return total / weight
    end)
    if success and average == average and average > 0 then
        income = math.min(math.max(income, average), income * 5)
    end
    self.Expected[name] = income
    return income
end

function Modules.Steal:Value(model)
    local income = self:PackIncome(model.Name)
    local success, factor = pcall(function()
        local scale = model:GetScale() / model:GetAttribute("AuthoredModelScale")
        return Game.Characters.GetSizeMultiplier({Weight = Game.Packs.ScaleToWeight(scale)})
    end)
    return income * (success and factor == factor and factor or 1)
end

function Modules.Steal:IsWanted(name)
    local character = Game.Characters.Get(name)
    return character ~= nil and (self.Rarities == nil or self.Rarities[character.Rarity] == true)
end

function Modules.Steal:IsSafe(stage, position)
    local speed = Modules.Walk:Pace()
    local step = Modules.Data:Step()
    if step and Game.Tutorial and Game.Tutorial.IsChaseAssisted(stage, step) then
        return true
    end
    local failure = self.Failures[stage]
    if failure and failure.Count >= STEAL.FailLimit and speed < failure.Speed * STEAL.ForgetFactor ^ (failure.Count - 1) then
        return false
    end
    local guardSpeed = (Game.Stages.GetEnemyWalkSpeed(stage) or math.huge) * STEAL.SpeedMargin
    local folder = Game.StageParts.GetStageFolder(stage)
    local guard = folder and folder:FindFirstChild("Enemy")
    local root = guard and guard:FindFirstChild("HumanoidRootPart")
    if speed < guardSpeed then
        return false
    end
    if not root then
        return true
    end
    local way = flat(self:SafeEdge(position) - position)
    for part = 0, STEAL.PathParts do
        local share = part / STEAL.PathParts
        local seconds = way.Magnitude / speed * share + STEAL.StartDelay
        local reach = STEAL.GuardReach + guardSpeed * math.max(seconds - Game.Stages.EnemyNotice.Seconds, 0)
        if flat(position + way * share - root.Position).Magnitude < reach then
            return false
        end
    end
    return true
end

function Modules.Steal:StageFor(step)
    if not step then
        return nil
    end
    return step >= STEPS.SecondPack and step <= STEPS.SecondPlace and "Stage2" or "Stage1"
end

function Modules.Steal:Visible(stage)
    local models = {}
    local folder = Game.StageParts.GetSpawnedPacksFolder(stage)
    for _, model in folder and folder:GetChildren() or {} do
        if Services.CollectionService:HasTag(model, Game.Packs.SpawnedPackTag) and Game.Packs.Get(model.Name) then
            table.insert(models, model)
        end
    end
    return models
end

function Modules.Steal:AreaOf(stage)
    local area = Game.StageParts.GetAreaParts(stage)[1]
    if area then
        self.Areas[stage] = area.Position
    end
    return self.Areas[stage]
end

function Modules.Steal:AverageOf(stage)
    local total, weight = 0, 0
    for name, chance in Game.Packs.GetPackSpawnChances(stage) do
        if self:IsWanted(name) then
            total += self:PackIncome(name) * chance
            weight += chance
        end
    end
    return weight > 0 and total / weight or 0
end

function Modules.Steal:Choose(only)
    local forced = only or self:StageFor(Modules.Data:Step())
    local speed = Modules.Walk:Pace()
    local index = Modules.Data:Get("Index")
    local nightIn = Modules.Data:NightIn()
    local best, bestScore
    local function offer(stage, position, value, model)
        local way = Modules.Walk:Distance(position) + self:ToSafety(position)
        local seconds = way / speed + STEAL.TripSeconds
        local score = value / seconds
        if seconds * 1.1 + STEAL.NightMargin < nightIn and (not best or score > bestScore) then
            best = {
                Model = model,
                Stage = stage,
                Value = value,
                Position = position,
                Name = model and model.Name or Game.Stages.Get(stage).Text,
            }
            bestScore = score
        end
    end
    local lastArea = self:Home()
    for order, stage in Game.Stages.GetRuntimeStageNames() do
        local models = self:Visible(stage)
        local isOpen = not forced or forced == stage
        lastArea = self:AreaOf(stage) or lastArea + Vector3.new(STEAL.StageLength, 0, 0)
        for _, model in isOpen and models or {} do
            local position = model:GetPivot().Position
            if (Modules.Data:Step() or self:IsWanted(model.Name)) and self:IsSafe(stage, position) then
                local entry = Game.Index.GetEntry(stage, model.Name)
                local isNew = entry and index and not Game.Index.IsEntryFlagged(index.Unlocked, entry)
                offer(stage, position, self:Value(model) * (isNew and STEAL.NewBonus or 1), model)
            end
        end
        local isKnownEmpty = os.clock() < (self.EmptyUntil[stage] or 0)
        local average = self:AverageOf(stage)
        local isUseful = average > 0 or Modules.Data:Step() ~= nil
        if isOpen and isUseful and not isKnownEmpty and not models[1] and not only and self:IsSafe(stage, lastArea) then
            offer(stage, lastArea, math.max(average, order * 1e-3))
        end
    end
    return best
end

function Modules.Steal:Scout(target)
    while not self:Visible(target.Stage)[1] do
        local isLast = self:AreaOf(target.Stage) ~= nil
        local goal = self:AreaOf(target.Stage) or target.Position
        local arrived = Modules.Walk:To(goal, STEAL.ScoutReach, function()
            return not self:Visible(target.Stage)[1] and (isLast or not self:AreaOf(target.Stage)) and Modules.Control:IsOn("Steal")
        end)
        if arrived then
            waitUntil(STEAL.ScoutSeconds, function()
                return self:Visible(target.Stage)[1] ~= nil
            end)
            break
        end
        if not Modules.Character:IsAlive() or not Modules.Control:IsOn("Steal") or Modules.Data:NightIn() < STEAL.NightMargin then
            break
        end
    end
    task.wait(0.3)
    local choice = self:Choose(target.Stage)
    if not choice then
        self.EmptyUntil[target.Stage] = os.clock() + STEAL.EmptySeconds
    end
    return choice
end

function Modules.Steal:Peek()
    if not self.PeekedAt or os.clock() - self.PeekedAt > 1 then
        self.Peeked = self:Choose()
        self.PeekedAt = os.clock()
    end
    return self.Peeked
end

function Modules.Steal:Grab(target)
    local prompt = target.Model:FindFirstChild("StealPrompt", true)
    if not prompt or not prompt.Enabled then
        return false
    end
    press(prompt, prompt.HoldDuration + STEAL.HoldExtra * (0.5 + math.random() * 0.5))
    return waitUntil(STEAL.AnswerSeconds, function()
        return self:Carried() ~= nil
    end)
end

function Modules.Steal:Return()
    local carried = self:Carried()
    local name = carried and carried.PackName
    local before = #Modules.Base:Waiting()
    Modules.Walk:To(self:Home(), 3, function()
        return self:Carried() ~= nil
    end)
    local isSaved = waitUntil(STEAL.SettleSeconds, function()
        return #Modules.Base:Waiting() > before
    end)
    if isSaved then
        self.Stolen += 1
        self.Last = name
        return true
    end
    return false
end

function Modules.Steal:Run()
    local target = self:Choose()
    if not target then
        return false
    end
    self.Target = target
    Modules.Base:Unequip()
    if not target.Model then
        target = self:Scout(target)
        if not target then
            return false
        end
        self.Target = target
    end
    local arrived = Modules.Walk:To(target.Position, STEAL.Reach, function()
        return target.Model.Parent ~= nil
    end)
    if not arrived then
        return target.Model.Parent == nil
    end
    task.wait(0.1 + math.random() * 0.2)
    local isClear = waitUntil(STEAL.GuardWait, function()
        return target.Model.Parent == nil or self:IsSafe(target.Stage, target.Position)
    end)
    if not isClear or not self:Grab(target) then
        return false
    end
    if self:Return() then
        self.Failures[target.Stage] = nil
        return true
    end
    local failure = self.Failures[target.Stage] or {Count = 0}
    failure.Count += 1
    failure.Speed = Modules.Walk:Pace()
    self.Failures[target.Stage] = failure
    waitUntil(5, function()
        return not Modules.Character:IsAlive() or not LocalPlayer.Character:GetAttribute("Ragdolled")
    end)
    return true
end

local BASE = {
    GridStep = 2,
    EquipSeconds = 2,
    FullSeconds = 90,
}

Modules.Base.FullUntil = 0
Modules.Base.Opened = 0

function Modules.Base:Unequip()
    if Modules.Character.Model:FindFirstChildOfClass("Tool") then
        Modules.Character.Humanoid:UnequipTools()
        task.wait(0.2)
    end
end

function Modules.Base:Waiting()
    local packs = {}
    for _, record in Modules.Data:Records("Backpack") do
        if not Game.Packs.IsCharacter(record) and record.PackName and not record.OpeningCommittedAt then
            table.insert(packs, record)
        end
    end
    table.sort(packs, function(first, second)
        return Modules.Steal:PackIncome(first.PackName) > Modules.Steal:PackIncome(second.PackName)
    end)
    return packs
end

function Modules.Base:Tool(id)
    for _, container in {LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")} do
        for _, tool in container:GetChildren() do
            if tool:IsA("Tool") and tool:GetAttribute("PackId") == id then
                return tool
            end
        end
    end
    return nil
end

function Modules.Base:FindSpot(record)
    local area = assert(Modules.Data:Area(), "Your base is missing")
    local filter = RaycastParams.new()
    filter.FilterType = Enum.RaycastFilterType.Include
    filter.FilterDescendantsInstances = {area}
    local hit = workspace:Raycast(area.Position + Vector3.new(0, 50, 0), Vector3.new(0, -100, 0), filter)
    local ground = hit and hit.Position.Y or area.Position.Y + area.Size.Y * 0.5
    local center = Vector3.new(area.Position.X, ground, area.Position.Z)
    local footprint = Game.HatcheryParts.GetPlacementFootprint(record)
    local rotation = area.CFrame.Rotation * Game.Packs.PackFacing
    if not footprint then
        return nil
    end
    local spots = {}
    for x = -area.Size.X * 0.5, area.Size.X * 0.5, BASE.GridStep do
        for z = -area.Size.Z * 0.5, area.Size.Z * 0.5, BASE.GridStep do
            table.insert(spots, flat(area.CFrame:VectorToWorldSpace(Vector3.new(x, 0, z))))
        end
    end
    table.sort(spots, function(first, second)
        return Modules.Walk:Distance(center + first) < Modules.Walk:Distance(center + second)
    end)
    for _, offset in spots do
        local spot = center + offset
        local box, size = Game.HatcheryParts.GetPlacementBox(footprint, spot, rotation)
        if Game.Placement.IsInOwnedPlot(LocalPlayer, spot) and not Game.HatcheryParts.OverlapsPlacedModels(box, size, LocalPlayer.UserId) then
            return spot
        end
    end
    return nil
end

function Modules.Base:HasRoom()
    local smallest
    for _, record in self:Waiting() do
        if not smallest or (record.Weight or 0) < (smallest.Weight or 0) then
            smallest = record
        end
    end
    if not smallest then
        return false
    end
    if self:FindSpot(smallest) then
        return true
    end
    self.FullUntil = os.clock() + BASE.FullSeconds
    return false
end

function Modules.Base:Place(record)
    local tool = self:Tool(record.Id)
    local spot = tool and self:FindSpot(record)
    if not spot then
        return false
    end
    if tool.Parent ~= LocalPlayer.Character then
        Modules.Character.Humanoid:EquipTool(tool)
        waitUntil(BASE.EquipSeconds, function()
            return tool.Parent == LocalPlayer.Character
        end)
        pause()
    end
    return (invoke("Packs", "PlaceOwned", {
        PackId = record.Id,
        Position = spot,
    }))
end

function Modules.Base:EnterArea()
    if Game.Placement.IsPlayerInOwnedPlot(LocalPlayer) then
        return true
    end
    return Modules.Walk:To(Modules.Steal:Home(), 3)
end

function Modules.Base:ReadyPack()
    local now = Game.Clock.Now()
    for _, record in Modules.Data:Records("Placed") do
        local placement = record.Placement
        local endsAt = record.GrowthEndsAt or placement and placement.GrowthEndsAt
        if not Game.Packs.IsCharacter(record) and not record.OpeningCommittedAt and endsAt and now >= endsAt then
            return record
        end
    end
    return nil
end

local TRAINING = {
    StartSeconds = 4,
    Popup = "TAPTreadmillBoost",
    PopupSeconds = 1,
    TapLowest = 0.35,
    TapRandom = 0.55,
    UpgradeReach = 12,
    StepOff = 10,
    Tries = 3,
}

Modules.Training.Taps = 0
Modules.Training.LeftAt = -math.huge
Modules.Training.PopupScope = Scope.new(Root)
Modules.Training.PopupCount = 0

function Modules.Training:IsActive()
    return LocalPlayer:GetAttribute(Game.Treadmill.Training.PlayerAttributeName) ~= nil
end

function Modules.Training:Level()
    return Modules.Data:Get("TreadmillLevel") or Game.Treadmill.LockedLevel
end

function Modules.Training:CanTrain()
    return self:Level() ~= Game.Treadmill.LockedLevel and Game.TreadmillParts.GetMachine(LocalPlayer.UserId) ~= nil
end

function Modules.Training:Leave()
    if not self:IsActive() then
        return
    end
    Game.Remotes.Get("Treadmill", "ExitRequest"):Fire()
    waitUntil(3, function()
        return not self:IsActive()
    end)
    self.LeftAt = os.clock()
    task.wait(Game.Treadmill.Training.ReentryCooldownSeconds)
end

function Modules.Training:Enter()
    local machine = Game.TreadmillParts.GetPrimary(Game.TreadmillParts.GetMachine(LocalPlayer.UserId))
    assert(machine, "Your treadmill is missing")
    local function isOutside()
        return not self:IsActive()
    end
    for _ = 1, TRAINING.Tries do
        if Modules.Walk:Distance(machine.Position) < TRAINING.StepOff - 2 then
            local away = flat(Modules.Steal:Home() - machine.Position).Unit
            Modules.Walk:To(machine.Position + away * TRAINING.StepOff, 2, isOutside)
        end
        waitUntil(Game.Treadmill.Training.ExitCooldownSeconds + 0.2 - (os.clock() - self.LeftAt), function()
            return self:IsActive()
        end)
        Modules.Walk:To(machine.Position, 1.5, isOutside)
        if waitUntil(TRAINING.StartSeconds, function()
            return self:IsActive()
        end) then
            return true
        end
        if not Modules.Character:IsAlive() or not Modules.Control:IsOn("Train") then
            break
        end
    end
    return false
end

function Modules.Training:CanTap()
    local auto = Game.Treadmill.AutoTap
    local isOwned = auto and LocalPlayer:GetAttribute(auto.OwnedAttribute) == true and LocalPlayer:GetAttribute(auto.OnAttribute) == true
    return not isOwned and self:IsActive() and Modules.Control:IsOn("Train")
end

function Modules.Training:Tap(gui, button)
    self.PopupCount += 1
    local count = self.PopupCount
    task.wait(TRAINING.TapLowest + math.random() * TRAINING.TapRandom)
    if count ~= self.PopupCount or not gui.Enabled or not self:CanTap() then
        return
    end
    self.Taps += 1
    if type(firesignal) == "function" then
        firesignal(button.Activated)
    else
        for _, connection in getconnections(button.Activated) do
            connection:Fire()
        end
    end
end

function Modules.Training:WatchPopup()
    if self.Holder and self.Holder:IsDescendantOf(LocalPlayer.PlayerGui) then
        return
    end
    self.PopupScope:Clean()
    self.Holder = nil
    local holder = LocalPlayer.PlayerGui:FindFirstChild(TRAINING.Popup, true)
    local gui = holder and holder:FindFirstAncestorOfClass("ScreenGui")
    local button = holder and holder:FindFirstChild("Detector")
    local ring = holder and holder:FindFirstChild("TimerRing")
    local timer = ring and ring:FindFirstChildOfClass("UIScale")
    if not gui or not button or not timer then
        return
    end
    self.Holder = holder
    local last = timer.Scale
    self.PopupScope:Connect(timer:GetPropertyChangedSignal("Scale"), function()
        local scale = timer.Scale
        if scale > last then
            self.PopupScope:Spawn(function()
                Modules.Errors:Guard("Training", self.Tap, self, gui, button)
            end)
        end
        last = scale
    end)
    if gui.Enabled then
        self.PopupScope:Spawn(function()
            Modules.Errors:Guard("Training", self.Tap, self, gui, button)
        end)
    end
end

function Modules.Training:Run()
    if not self:IsActive() then
        Modules.Base:Unequip()
        if not self:Enter() then
            return false
        end
    end
    while self:IsActive() and Modules.Plan:Wants("Train") and not Modules.Control:IsInterrupted("Train") do
        local run = Modules.Control.Current
        if run then
            run.StartedAt = os.clock()
        end
        task.wait(0.1)
    end
    self:Leave()
    return true
end

local PLAN = {
    HoldSeconds = 40,
    NearSeconds = 90,
    LeastGain = 0.03,
    StockLimit = 4,
}

Modules.Plan.ChangedAt = -math.huge

function Modules.Plan:SecondsToNext()
    local speed = Modules.Data:Number("Speed")
    local rate = Modules.Stats:SpeedPerSecond()
    for _, stage in Game.Stages.GetRuntimeStageNames() do
        local needed = Game.Stages.Get(stage).RecommendedSpeed
        if needed and needed > speed then
            return rate > 0 and (needed - speed) / rate or math.huge, stage
        end
    end
    return math.huge
end

function Modules.Plan:Prefer()
    local step = Modules.Data:Step()
    local target = Modules.Steal:Peek()
    if not target or step == STEPS.Train then
        return "Train"
    end
    local weakest = Modules.Data:Weakest()
    if step or weakest <= 0 then
        return "Steal"
    end
    if self:SecondsToNext() < PLAN.NearSeconds then
        return "Train"
    end
    local waiting = Modules.Base:Waiting()
    if os.clock() < Modules.Base.FullUntil and #waiting >= PLAN.StockLimit and target.Value <= Modules.Steal:PackIncome(waiting[1].PackName) then
        return "Train"
    end
    return target.Value - weakest > Modules.Data:Income() * PLAN.LeastGain and "Steal" or "Train"
end

function Modules.Plan:Wants(key)
    if not Modules.Control:IsOn(key) then
        return false
    end
    local canTrain = Modules.Training:CanTrain()
    if key == "Train" and not canTrain or key == "Steal" and not Modules.Steal:Peek() then
        return false
    end
    local other = key == "Steal" and "Train" or "Steal"
    if not Modules.Control:IsOn(other) or other == "Train" and not canTrain then
        return true
    end
    if Modules.Data:Step() or not Modules.Steal:Peek() or os.clock() - self.ChangedAt > PLAN.HoldSeconds then
        local choice = self:Prefer()
        if choice ~= self.Choice then
            self.Choice = choice
            self.ChangedAt = os.clock()
        end
    end
    return self.Choice == key
end

function Modules.Plan:Allows(step)
    local current = Modules.Data:Step()
    return current == nil or step ~= nil and current >= step
end

Modules.Control:Add({
    Key = "Steal",
    Name = "Bringing Home",
    Ready = function()
        return Modules.Steal:Carried() ~= nil
    end,
    Run = function()
        return Modules.Steal:Return()
    end,
    Detail = function()
        local carried = Modules.Steal:Carried()
        return carried and carried.PackName
    end,
})

Modules.Control:AddTask({
    Key = "Open",
    Name = "Auto Open",
    Interval = 1,
    Run = function()
        local record = Modules.Base:ReadyPack()
        if not record or Modules.Steal:Carried() then
            return
        end
        pause()
        if invoke("Packs", "OpenOwned", record.Id) then
            Modules.Base.Opened += 1
            Modules.Base.FullUntil = 0
            return 1.5 + math.random()
        end
        return 3
    end,
})

Modules.Control:Add({
    Key = "Place",
    Name = "Placing",
    Ready = function()
        return os.clock() >= Modules.Base.FullUntil and Modules.Base:HasRoom()
    end,
    Run = function()
        if not Modules.Base:EnterArea() then
            return false
        end
        local tooBig = math.huge
        for _, record in Modules.Base:Waiting() do
            if not Modules.Control:IsOn("Place") then
                break
            end
            local weight = record.Weight or 0
            if weight < tooBig then
                if Modules.Base:Place(record) then
                    pause()
                else
                    tooBig = weight
                    Modules.Base.FullUntil = os.clock() + BASE.FullSeconds
                    task.wait()
                end
            end
        end
        Modules.Base:Unequip()
        return true
    end,
})

local SHOP = {
    Reach = 3,
    LuckReach = 14,
    LuckShare = 0.03,
    LuckBatch = 10,
    LuckSeconds = 240,
    FailSeconds = 30,
    BaseShare = 0.25,
}

Modules.Upgrades.Bought = 0
Modules.Upgrades.BlockedUntil = {}

function Modules.Upgrades:IsOpen(key)
    return os.clock() >= (self.BlockedUntil[key] or 0)
end

function Modules.Upgrades:Finish(key, success)
    if success then
        self.Bought += 1
    else
        self.BlockedUntil[key] = os.clock() + SHOP.FailSeconds
    end
    return success
end

function Modules.Upgrades:Ring(name)
    local folder = workspace:FindFirstChild("Game")
    local stands = folder and folder:FindFirstChild("Stands")
    return assert(stands and stands:FindFirstChild(name), `{name} is missing`)
end

function Modules.Upgrades:NextAura()
    local auras = Modules.Data:Get("Auras") or {}
    local owned = auras.Owned or {}
    local cash = Modules.Data:Number("Cash")
    local current = 1
    for _, aura in Game.Auras.Ordered do
        if auras.Equipped == aura.Id then
            current = aura.SpeedMultiplier or 1
        end
    end
    local best
    for _, aura in Game.Auras.Ordered do
        local isOwned = owned[aura.Id] ~= nil or table.find(owned, aura.Id) ~= nil
        local canHave = isOwned or type(aura.CashPrice) == "number" and aura.CashPrice <= cash
        if canHave and (aura.SpeedMultiplier or 1) > current then
            best = {
                Aura = aura,
                IsOwned = isOwned,
            }
            current = aura.SpeedMultiplier
        end
    end
    return best
end

function Modules.Upgrades:NextCoach()
    local data = Modules.Data:Get("Coaches") or {}
    local equipped, mutation = Game.Coaches.GetEquipped(data)
    local current = equipped and Game.Coaches.GetEntryMultiplier(equipped, mutation) or 1
    local window = Game.Coaches.GetWindow(Game.Clock.Now())
    local cash = Modules.Data:Number("Cash")
    local best
    for _, coach in Game.Coaches.GetAll() do
        local isOwned = type(data.Owned) == "table" and data.Owned[coach.Id] ~= nil and data.Owned[coach.Id] ~= 0
        local isSold = type(coach.Price) == "number" and coach.Price <= cash and Game.Coaches.GetRemaining(data, coach, window) > 0
        local multiplier = Game.Coaches.GetEntryMultiplier(coach)
        if (isOwned or isSold) and multiplier > current then
            best = {
                Coach = coach,
                IsOwned = isOwned,
            }
            current = multiplier
        end
    end
    return best
end

Modules.Control:Add({
    Key = "Treadmill",
    Name = "Upgrading Treadmill",
    Ready = function()
        local price = Game.Treadmill.GetPriceForNextLevel(Modules.Training:Level())
        return Modules.Upgrades:IsOpen("Treadmill") and Modules.Plan:Allows(STEPS.Treadmill)
            and price ~= nil and Modules.Data:Number("Cash") >= price
    end,
    Run = function()
        local _, _, part = Game.TreadmillParts.GetUpgradeTarget(LocalPlayer.UserId)
        if not part or not Modules.Walk:To(part.Position, TRAINING.UpgradeReach) then
            return Modules.Upgrades:Finish("Treadmill", false)
        end
        pause()
        return Modules.Upgrades:Finish("Treadmill", (invoke("Treadmill", "Upgrade", {})))
    end,
})

Modules.Control:Add({
    Key = "Auras",
    Name = "Buying Aura",
    Ready = function()
        return Modules.Upgrades:IsOpen("Auras") and Modules.Plan:Allows(STEPS.Aura) and Modules.Upgrades:NextAura() ~= nil
    end,
    Run = function()
        local choice = Modules.Upgrades:NextAura()
        if not choice or not Modules.Walk:To(Modules.Upgrades:Ring("AuraShop").Position, SHOP.Reach) then
            return Modules.Upgrades:Finish("Auras", false)
        end
        pause()
        local success = choice.IsOwned or invoke("Auras", "Purchase", choice.Aura.Id)
        if success then
            pause()
            local auras = Modules.Data:Get("Auras") or {}
            success = auras.Equipped == choice.Aura.Id or invoke("Auras", "Equip", choice.Aura.Id)
        end
        return Modules.Upgrades:Finish("Auras", success)
    end,
})

Modules.Control:Add({
    Key = "Coaches",
    Name = "Buying Coach",
    Ready = function()
        return Modules.Upgrades:IsOpen("Coaches") and Modules.Plan:Allows() and Modules.Upgrades:NextCoach() ~= nil
    end,
    Run = function()
        local choice = Modules.Upgrades:NextCoach()
        if not choice or not Modules.Walk:To(Modules.Upgrades:Ring("CoachShop").Position, SHOP.Reach) then
            return Modules.Upgrades:Finish("Coaches", false)
        end
        pause()
        local success = choice.IsOwned or invoke("Coaches", "Purchase", choice.Coach.Id)
        if success then
            pause()
            local equipped = Game.Coaches.GetEquipped(Modules.Data:Get("Coaches"))
            success = equipped ~= nil and equipped.Id == choice.Coach.Id or invoke("Coaches", "Equip", choice.Coach.Id)
        end
        return Modules.Upgrades:Finish("Coaches", success)
    end,
})

Modules.Control:Add({
    Key = "Luck",
    Name = "Upgrading Hatch Luck",
    Ready = function()
        if not Modules.Upgrades:IsOpen("Luck") then
            return false
        end
        local cash = Modules.Data:Number("Cash")
        local level = Modules.Data:Number("HatchLuckLevel")
        local step = Modules.Data:Step()
        if step then
            return step == STEPS.Luck and level == 0 and cash >= Game.Luck.GetPrice(level)
        end
        return Game.Luck.GetMaxPurchase(level, cash * SHOP.LuckShare) >= 5
    end,
    Run = function()
        local machine = Game.Plots.GetModel(Modules.Data:Plot().Name):FindFirstChild(Game.Luck.ModelName)
        local board = machine and machine:FindFirstChild(Game.Luck.BoardName)
        if not board or not Modules.Base:EnterArea() then
            return Modules.Upgrades:Finish("Luck", false)
        end
        Modules.Walk:To(board.Position, SHOP.LuckReach)
        pause()
        local count = Game.Luck.GetMaxPurchase(Modules.Data:Number("HatchLuckLevel"), Modules.Data:Number("Cash") * SHOP.LuckShare)
        count = Modules.Data:Step() and 1 or math.min(count, SHOP.LuckBatch)
        local success = false
        for _ = 1, count do
            success = invoke("LuckMachine", "Upgrade", "One")
            if not success or not Modules.Control:IsOn("Luck") then
                break
            end
            task.wait(0.6 + math.random() * 0.4)
        end
        Modules.Upgrades:Finish("Luck", success)
        Modules.Upgrades.BlockedUntil.Luck = os.clock() + SHOP.LuckSeconds
        return success
    end,
})

Modules.Control:AddTask({
    Key = "Base",
    Name = "Auto Upgrade Base",
    Interval = 2,
    Run = function()
        local price = Game.Base.GetPriceForNextLevel(Modules.Data:Number("BaseUpgradeLevel"))
        local cash = Modules.Data:Number("Cash")
        if not price or cash < price or not Modules.Plan:Allows(STEPS.Base) then
            return
        end
        local isNeeded = #Modules.Data:Units() > Modules.Data:Capacity() or price <= cash * SHOP.BaseShare
        if not isNeeded and not Modules.Data:Step() then
            return
        end
        pause()
        if invoke("BaseUpgrade", "Purchase", {}) then
            Modules.Upgrades.Bought += 1
            return 1
        end
        return SHOP.FailSeconds
    end,
})

Modules.Control:AddTask({
    Key = "Rebirth",
    Name = "Auto Rebirth",
    Interval = 3,
    Run = function()
        local needed = Game.Rebirth.GetRequirement(Modules.Data:Number("Rebirths"))
        if not Modules.Plan:Allows() or not needed or Modules.Data:Number("Speed") < needed then
            return
        end
        pause()
        return invoke("Rebirth", "Request") and 5 or SHOP.FailSeconds
    end,
})

local UNITS = {
    MachineSeconds = 45,
    MachineReach = 3,
    MachineLimit = 20,
    SellCount = 15,
    SellReach = 4,
    SellBatch = 100,
    SellPause = 45,
}

Modules.Units.Rarities = nil
Modules.Units.Sold = 0
Modules.Units.Mutated = 0
Modules.Units.Merged = 0
Modules.Units.MachineAt = -math.huge
Modules.Units.SellAt = 0

function Modules.Units:IsFree(record)
    return not record.Locked and not record.Favorite and not record.OpeningCommittedAt
end

function Modules.Units:IsPlain(record)
    return not record.Trait and not record.Grade and not record.Mutation2
end

function Modules.Units:BestIncome(units)
    local incomes = {}
    for _, unit in units do
        table.insert(incomes, unit.Income)
    end
    table.sort(incomes, function(first, second)
        return first > second
    end)
    local total = 0
    for index = 1, math.min(#incomes, Modules.Data:Capacity()) do
        total += incomes[index]
    end
    return total
end

function Modules.Units:NextMutation(mutation)
    if mutation then
        return Game.Mutate.Upgrades[mutation]
    end
    local lowest, multiplier
    for _, chance in Game.Mutate.Chances do
        local entry = Game.Mutations.Mutations[chance.Mutation]
        if entry and (not multiplier or entry.CashMult < multiplier) then
            lowest, multiplier = chance.Mutation, entry.CashMult
        end
    end
    return lowest
end

function Modules.Units:IsWorthFusing(units, picked)
    local heaviest = picked[1]
    local used = {}
    for _, unit in picked do
        used[unit] = true
        if (unit.Record.Weight or 0) > (heaviest.Record.Weight or 0) then
            heaviest = unit
        end
    end
    if not Modules.Control:IsOn("Equip") then
        for _, unit in picked do
            if unit.IsPlaced then
                return false
            end
        end
        return true
    end
    local result = table.clone(heaviest.Record)
    result.Mutation = self:NextMutation(result.Mutation)
    local after = {{Income = Game.Characters.Income(result)}}
    for _, unit in units do
        if not used[unit] then
            table.insert(after, unit)
        end
    end
    return self:BestIncome(after) >= self:BestIncome(units)
end

function Modules.Units:FindTriple()
    local groups = {}
    local all = Modules.Data:Units()
    for _, unit in all do
        local record = unit.Record
        if self:NextMutation(record.Mutation) and self:IsFree(record) and self:IsPlain(record) and not Game.Characters.IsLimited(record) then
            local key = `{record.CharacterName}|{record.Mutation or ""}`
            groups[key] = groups[key] or {}
            table.insert(groups[key], unit)
        end
    end
    local best, bestIncome
    for _, units in groups do
        if #units >= Game.Mutate.Slots then
            table.sort(units, function(first, second)
                return first.Income > second.Income
            end)
            local options = {{units[1], units[#units], units[#units - 1]}, {units[#units - 2], units[#units], units[#units - 1]}}
            for _, picked in options do
                if (not best or picked[1].Income > bestIncome) and self:IsWorthFusing(all, picked) then
                    best, bestIncome = {picked[1].Record.Id, picked[2].Record.Id, picked[3].Record.Id}, picked[1].Income
                end
            end
        end
    end
    return best
end

function Modules.Units:FindPair()
    if Modules.Control:IsOn("Place") and os.clock() >= Modules.Base.FullUntil then
        return nil
    end
    local seen = {}
    for _, record in Modules.Base:Waiting() do
        if self:IsFree(record) and not Game.Packs.IsPathPack(record) then
            local key = `{record.PackName}|{record.Mutation or ""}`
            seen[key] = seen[key] or {}
            for _, other in seen[key] do
                if Game.Packs.CanMerge(other, record) then
                    return {other.Id, record.Id}
                end
            end
            table.insert(seen[key], record)
        end
    end
    return nil
end

function Modules.Units:UseMachine(key, remote, find)
    local pad = workspace
    for _, name in Game.Mutate.Machine.Pad do
        pad = pad and pad:FindFirstChild(name)
    end
    assert(pad, "The mutation machine is missing")
    Modules.Base:Unequip()
    local count = 0
    if Modules.Walk:To(pad.Position, UNITS.MachineReach) then
        for _ = 1, UNITS.MachineLimit do
            local ids = find(self)
            if not ids or not Modules.Control:IsOn(key) then
                break
            end
            task.wait(Game.Mutate.RateLimit + 0.1 + math.random() * 0.5)
            if not invoke("Mutate", remote, ids) then
                break
            end
            count += 1
        end
    end
    self.MachineAt = os.clock()
    return count
end

function Modules.Units:IsMachineOpen()
    return Modules.Plan:Allows() and os.clock() - self.MachineAt > UNITS.MachineSeconds
end

Modules.Control:Add({
    Key = "Mutate",
    Name = "Mutating",
    Ready = function()
        return Modules.Units:IsMachineOpen() and Modules.Units:FindTriple() ~= nil
    end,
    Run = function()
        local count = Modules.Units:UseMachine("Mutate", "Fuse", Modules.Units.FindTriple)
        Modules.Units.Mutated += count
        return count > 0
    end,
})

Modules.Control:Add({
    Key = "Merge",
    Name = "Merging",
    Ready = function()
        return Modules.Units:IsMachineOpen() and Modules.Units:FindPair() ~= nil
    end,
    Run = function()
        local count = Modules.Units:UseMachine("Merge", "Merge", Modules.Units.FindPair)
        Modules.Units.Merged += count
        return count > 0
    end,
})

function Modules.Units:Spares()
    local weakest = Modules.Data:Weakest()
    local gold = Game.Mutations.Mutations.Gold
    local ids = {}
    for _, unit in Modules.Data:Units() do
        local record = unit.Record
        local character = Game.Characters.Get(record.CharacterName)
        local isWanted = self.Rarities == nil or character ~= nil and self.Rarities[character.Rarity] == true
        local best = unit.Income * (record.Mutation and 1 or gold and gold.CashMult or 1)
        local isSpecial = Game.Characters.IsLimited(record) or Game.Characters.GetSellValue(record) <= 0
            or character ~= nil and character.Awakened ~= nil
            or Game.Awakened ~= nil and Game.Awakened.Of(record.CharacterName) ~= nil
        if not unit.IsPlaced and isWanted and not isSpecial and best < weakest and self:IsFree(record) and self:IsPlain(record) then
            table.insert(ids, record.Id)
        end
    end
    return ids
end

Modules.Control:Add({
    Key = "Sell",
    Name = "Selling",
    Ready = function()
        if os.clock() < Modules.Units.SellAt then
            return false
        end
        local count = Modules.Plan:Allows() and #Modules.Units:Spares() or 0
        return count >= (Modules.Control.Switches.Sell and 1 or UNITS.SellCount)
    end,
    Run = function()
        Modules.Base:Unequip()
        if not Modules.Walk:To(Modules.Upgrades:Ring("AnimeSell").Position, UNITS.SellReach) then
            return false
        end
        pause()
        local ids = Modules.Units:Spares()
        local batch = table.move(ids, 1, math.min(#ids, UNITS.SellBatch), 1, {})
        local success, result = invoke("Economy", "SellItems", batch)
        local isGone = success and waitUntil(3, function()
            return #Modules.Units:Spares() < #ids
        end)
        if isGone then
            Modules.Units.Sold += type(result.SoldIds) == "table" and #result.SoldIds or #batch
        else
            Modules.Units.SellAt = os.clock() + UNITS.SellPause
        end
        return isGone
    end,
})

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 2,
    Run = function()
        local weakest = Modules.Data:Weakest()
        for _, unit in Modules.Data:Units() do
            if not unit.IsPlaced and unit.Income > weakest then
                pause()
                return invoke("Packs", "EquipBest", {}) and 4 or 20
            end
        end
    end,
})

Modules.Control:Add({
    Key = "Steal",
    Name = "Stealing",
    Ready = function()
        return Modules.Plan:Wants("Steal")
    end,
    Run = function()
        return Modules.Steal:Run()
    end,
    Detail = function()
        local target = Modules.Steal.Target
        return target and target.Name
    end,
})

Modules.Control:Add({
    Key = "Train",
    Name = "Training",
    Ready = function()
        return Modules.Plan:Wants("Train")
    end,
    Run = function()
        return Modules.Training:Run()
    end,
})

Modules.Rewards.Claimed = 0

Modules.Control:AddTask({
    Key = "Index",
    Name = "Auto Claim Index",
    Interval = 5,
    Run = function()
        local index = Modules.Data:Get("Index")
        if type(index) ~= "table" or not Modules.Plan:Allows() then
            return
        end
        local entries = Game.Index.GetEntries()
        local kinds = table.clone(Game.Mutations.Order)
        table.insert(kinds, 1, false)
        for _, mutation in kinds do
            for _, entry in entries do
                if Game.Index.IsClaimable(index, entry, mutation or nil) then
                    pause()
                    local claimed, _, count = Game.Remotes.Get("Index", "ClaimReward"):Invoke(nil, nil, mutation or nil)
                    Modules.Rewards.Claimed += claimed and (tonumber(count) or 1) or 0
                    return claimed and 5 or 60
                end
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Daily",
    Name = "Auto Claim Daily Reward",
    Interval = 30,
    Run = function()
        if not Modules.Plan:Allows() then
            return
        end
        if Game.Daily.GetState(Modules.Data:Get("DailyRewards"), Game.Clock.Now()).CanClaim then
            pause()
            return invoke("Daily", "Claim") and 30 or 120
        end
    end,
})

Modules.Control:AddTask({
    Key = "Offline",
    Name = "Auto Claim Offline Cash",
    Interval = 10,
    Run = function()
        if Game.Characters.GetPendingOfflineCash(Modules.Data:Get("PendingEarnings")) > 0 then
            pause()
            Game.Remotes.Get("Offline", "Claim"):Invoke()
            return 20
        end
    end,
})

Modules.Control:AddTask({
    Key = "Tutorial",
    Name = "Tutorial",
    Interval = 3,
    Run = function()
        if Modules.Data:Step() == STEPS.Gift and Game.Interface then
            pause()
            Game.Interface.Show("FreeGift")
            task.wait(1.5)
            Game.Interface.Hide("FreeGift")
            return 10
        end
    end,
})

local CODES = {
    List = {
        "MerryChristmas", "ShinyGems", "LetItSnow", "SantaGifts", "DragonBolls", "BoundlessCraft", "IceGrades",
        "FrozenTraits", "AwakenMe", "KrampusIsHere", "UPDATE65",
    },
    WaitSeconds = 4,
}

Modules.Codes.Tried = {}
Modules.Codes.Redeemed = 0

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if not Modules.Plan:Allows() then
            return 10
        end
        local redeemed = Modules.Data:Get("RedeemedCodes") or {}
        for _, code in CODES.List do
            if not Modules.Codes.Tried[code] and not redeemed[string.upper(code)] then
                Modules.Codes.Tried[code] = true
                if invoke("Codes", "Redeem", code) then
                    Modules.Codes.Redeemed += 1
                end
                return CODES.WaitSeconds + math.random() * 2
            end
        end
    end,
})

local LAG = {
    BackgroundFps = 15,
}

Modules.Display.SkipScope = Scope.new(Root)
Modules.Display.AdScope = Scope.new(Root)

local DISCOVER = {
    Name = "Discover",
    Source = "Modules.Discover",
    Constant = "ButtonA",
    Click = {
        UserInputType = Enum.UserInputType.MouseButton1,
        KeyCode = Enum.KeyCode.Unknown,
    },
}

function Modules.Display:FindDiscoverClick()
    local function isSource(callback)
        return type(callback) == "function" and string.find(debug.info(callback, "s") or "", DISCOVER.Source, 1, true) ~= nil
    end
    if getconnections then
        for _, connection in getconnections(Services.UserInputService.InputBegan) do
            local success, callback = pcall(function()
                return connection.Function
            end)
            if success and isSource(callback) then
                return callback
            end
        end
    end
    if not getgc or not debug.getconstants then
        return nil
    end
    for _, callback in getgc(false) do
        if isSource(callback) and debug.info(callback, "a") == 1 then
            local success, constants = pcall(debug.getconstants, callback)
            for _, constant in success and constants or {} do
                if constant == DISCOVER.Constant then
                    return callback
                end
            end
        end
    end
    return nil
end

function Modules.Display:SkipDiscover()
    local scope = self.SkipScope
    local gui = Game.Interface.GetUI(DISCOVER.Name, 30)
    local message = gui and gui:FindFirstChild("ClickAnywhereMSG", true)
    if not message then
        return
    end
    local isOpen, isClicking = false, false
    local click
    local function hide()
        if isClicking or not gui.Enabled then
            return
        end
        isOpen = true
        gui.Enabled = false
        if Game.Camera then
            Game.Camera.TweenCameraFOV(false, nil, nil, 0, 0, DISCOVER.Name)
        end
    end
    scope:Connect(gui:GetPropertyChangedSignal("Enabled"), hide)
    scope:Add(function()
        if isOpen then
            gui.Enabled = true
        end
    end)
    hide()
    scope:Loop("Skip Animation", 0.1, function()
        if not isOpen or not message.Visible or message.TextTransparency > 0 then
            return
        end
        click = click or self:FindDiscoverClick()
        if not click then
            return
        end
        isClicking = true
        gui.Enabled = true
        local success, problem = pcall(click, DISCOVER.Click)
        gui.Enabled = false
        isOpen = message.Visible
        task.wait()
        isClicking = false
        hide()
        assert(success, problem)
    end)
end

function Modules.Display:SetAnimationsSkipped(isSkipped)
    self.SkipScope:Clean()
    if not isSkipped or not Game.Interface then
        return
    end
    self.SkipScope:Spawn(function()
        Modules.Errors:Guard("Skip Animation", self.SkipDiscover, self)
    end)
    self.SkipScope:Spawn(function()
        local gui = Game.Interface.GetUI("Rolling", 30)
        if not gui then
            return
        end
        local function skip()
            if gui.Enabled then
                gui.Enabled = false
            end
        end
        self.SkipScope:Connect(gui:GetPropertyChangedSignal("Enabled"), skip)
        skip()
    end)
end

local ADS = {
    Training = "Xspeed",
}

function Modules.Display:SetAdsHidden(isHidden)
    self.AdScope:Clean()
    if not isHidden then
        return
    end
    local names = {
        [ADS.Training] = true,
    }
    for _, tier in Game.Treadmill.SpeedProducts.Tiers do
        names[tier.UiName] = true
    end
    local function hide(instance)
        if names[instance.Name] and instance:IsA("GuiObject") and instance.Parent
            and (instance.Parent.Name == "RightButtons" or instance.Parent.Name == "LeftButtons") then
            if instance.Name == ADS.Training then
                self.AdScope:Add(function()
                    instance.Visible = Modules.Training:IsActive()
                end)
            end
            self.AdScope:Override(instance, "Visible", false)
        end
    end
    for _, instance in LocalPlayer.PlayerGui:GetDescendants() do
        hide(instance)
    end
    self.AdScope:Connect(LocalPlayer.PlayerGui.DescendantAdded, hide)
    self.AdScope:Spawn(function()
        waitUntil(30, function()
            return Modules.Data:Plot() ~= nil
        end)
        local plot = Modules.Data:Plot()
        local base = plot and Game.Plots.GetModel(plot.Name)
        local sign = base and base.Parent:FindFirstChild(Game.Treadmill.SkipUpgrade.ModelName, true)
        for _, part in sign and sign:GetDescendants() or {} do
            if part:IsA("BasePart") or part:IsA("Decal") then
                self.AdScope:Override(part, "Transparency", 1)
            elseif part:IsA("BillboardGui") or part:IsA("SurfaceGui") or part:IsA("ProximityPrompt") then
                self.AdScope:Override(part, "Enabled", false)
            end
        end
    end)
end

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:Hold()
    local performance = Game.Performance
    if not performance or performance.IsEnabled() then
        return
    end
    self.Shadows = Services.Lighting.GlobalShadows
    self.IsHolding = true
    performance.Set(true)
end

function Modules.AntiLag:Release()
    if self.IsHolding then
        self.IsHolding = false
        Game.Performance.Set(false)
        Services.Lighting.GlobalShadows = self.Shadows
    end
end

function Modules.AntiLag:SetSimple(enabled)
    local wasHolding = self.IsHolding
    self:Release()
    Modules.Display:SetEffectsHidden("Simple Anti Lag", enabled)
    if wasHolding then
        self:Hold()
    end
end

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    self:Hold()
    self.Scope:Add(function()
        self:Release()
    end)
    if type(setfpscap) ~= "function" then
        return
    end
    local known, cap = pcall(getfpscap)
    cap = known and type(cap) == "number" and cap or 240
    local function setHidden(isHidden)
        pcall(setfpscap, isHidden and LAG.BackgroundFps or cap)
    end
    self.Scope:Add(function()
        setHidden(false)
    end)
    self.Scope:Connect(Services.UserInputService.WindowFocusReleased, function()
        setHidden(true)
    end)
    self.Scope:Connect(Services.UserInputService.WindowFocused, function()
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
    Interval = 5,
    Samples = 13,
    Needed = 4,
}

Modules.Stats.Samples = {}

function Modules.Stats:Start()
    Root:Loop("Stats", STATS.Interval, function()
        if not Modules.Training:IsActive() then
            self.Samples = {}
            return
        end
        table.insert(self.Samples, {
            At = os.clock(),
            Speed = Modules.Data:Number("Speed"),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
        local first, last = self.Samples[1], self.Samples[#self.Samples]
        if last.At > first.At and (#self.Samples >= STATS.Needed or not self.Rate) then
            self.Rate = math.max((last.Speed - first.Speed) / (last.At - first.At), 0)
        end
    end)
end

function Modules.Stats:SpeedPerSecond()
    return self.Rate or 0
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
    ["Auto Steal"] = "auto farm, packs, grab, collect, zone, guard, afk",
    ["Rarities"] = "common, rare, epic, legendary, mythical, divine, filter",
    ["Auto Place"] = "packs, base, grow, hatch, put down",
    ["Auto Open"] = "packs, hatch, roll, ready, characters",
    ["Auto Train"] = "speed, treadmill, walk speed, tap, boost, afk",
    ["Auto Equip Best"] = "characters, units, income, base",
    ["Auto Mutate"] = "mutation, gold, emerald, diamond, machine, fuse",
    ["Auto Merge"] = "packs, bigger, size, machine, combine",
    ["Auto Sell"] = "characters, units, cash, money, inventory",
    ["Auto Upgrade Treadmill"] = "training, speed, buy, level",
    ["Auto Buy Auras"] = "speed, multiplier, shop, equip",
    ["Auto Buy Coaches"] = "training, boost, shop, equip",
    ["Auto Upgrade Base"] = "plot, slots, units, buy, level",
    ["Auto Upgrade Hatch Luck"] = "luck, clover, machine, buy, level",
    ["Auto Rebirth"] = "prestige, reset, multiplier, cash",
    ["Auto Claim Index"] = "collection, reward, collect, boost",
    ["Auto Claim Daily Reward"] = "login, streak, day, reward",
    ["Auto Claim Offline Cash"] = "welcome back, money, reward",
    ["Auto Redeem Codes"] = "codes, promo, gift code, boost",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Skip Animation"] = "fast, cutscene, effects, no animation, instant, pack opening, roll",
    ["Remove Ads"] = "advertisement, robux, offer, shop buttons, clean screen",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, culling, optimize",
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
    Description = `Steal an Anime Pack V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "StealAnAnimePack",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/StealAnAnimePack/Languages/{}.json",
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
Modules.Stats:Start()
Root:Loop("Pads", PADS.Interval, function()
    Modules.Walk:WatchPads()
end)
Root:Loop("Training", TRAINING.PopupSeconds, function()
    Modules.Training:WatchPopup()
end)
Root:Loop("Control", 0.2, function()
    Modules.Control:Step()
end)
Root:Loop("Tasks", 0.25, function()
    Modules.Control:Work()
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
        Icon = "package",
        Color = COLORS.Orange,
    },
    {
        Title = "Units",
        Icon = "users",
        Color = COLORS.Yellow,
    },
    {
        Title = "Upgrades",
        Icon = "trending-up",
        Color = COLORS.Blue,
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

local function selected(titles)
    local set = {}
    for _, title in titles do
        set[title] = true
    end
    return set
end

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

local function addRarities(section, default, callback)
    callback(selected(default))
    section:Dropdown({
        Title = "Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = Modules.Data:RarityTitles(),
        Default = default,
        Multi = true,
        Callback = function(titles)
            callback(selected(titles))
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

    local PackSection = Tabs.Farming:Section({
        Title = "Packs",
    })
    addSwitch(PackSection, "Auto Steal", "Steal", "package", COLORS.Orange)
    addRarities(PackSection, Modules.Data:RarityTitles(), function(set)
        Modules.Steal.Rarities = set
        Modules.Steal.PeekedAt = nil
    end)
    addSwitch(PackSection, "Auto Place", "Place", "house", COLORS.Blue)
    addSwitch(PackSection, "Auto Open", "Open", "package-open", COLORS.Yellow)

    addSwitch(Tabs.Farming:Section({
        Title = "Training",
    }), "Auto Train", "Train", "footprints", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local UnitSection = Tabs.Units:Section({
        Title = "Units",
    })
    addSwitch(UnitSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    addSwitch(UnitSection, "Auto Mutate", "Mutate", "dna", COLORS.Purple)
    addSwitch(UnitSection, "Auto Merge", "Merge", "merge", COLORS.Blue)

    local SellSection = Tabs.Units:Section({
        Title = "Sell",
    })
    addSwitch(SellSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    addRarities(SellSection, Modules.Data:RarityTitles(), function(set)
        Modules.Units.Rarities = set
    end)
end

do
    local SpeedSection = Tabs.Upgrades:Section({
        Title = "Speed",
    })
    addSwitch(SpeedSection, "Auto Upgrade Treadmill", "Treadmill", "footprints", COLORS.Red)
    addSwitch(SpeedSection, "Auto Buy Auras", "Auras", "flame", COLORS.Orange)
    addSwitch(SpeedSection, "Auto Buy Coaches", "Coaches", "dumbbell", COLORS.Blue)

    local BaseSection = Tabs.Upgrades:Section({
        Title = "Base",
    })
    addSwitch(BaseSection, "Auto Upgrade Base", "Base", "house", COLORS.Yellow)
    addSwitch(BaseSection, "Auto Upgrade Hatch Luck", "Luck", "clover", COLORS.Green)
    addSwitch(BaseSection, "Auto Rebirth", "Rebirth", "refresh-cw", COLORS.Purple)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim Index", "Index", "book-open", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Daily Reward", "Daily", "calendar", COLORS.Orange)
    addSwitch(RewardSection, "Auto Claim Offline Cash", "Offline", "moon", COLORS.Blue)
    addSwitch(RewardSection, "Auto Redeem Codes", "Codes", "ticket", COLORS.Green)
end

do
    local number = Modules.Format.Number
    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Packs Stolen", "package", COLORS.Orange},
        {"Packs Opened", "package-open", COLORS.Yellow},
        {"Units Sold", "banknote", COLORS.Green},
        {"Upgrades", "trending-up", COLORS.Green},
        {"Last Pack", "history", COLORS.Purple},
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
        {"Money", "banknote", COLORS.Green},
        {"Money per Second", "trending-up", COLORS.Green},
        {"Speed", "footprints", COLORS.Orange},
        {"Speed per Second", "zap", COLORS.Yellow},
        {"Next Zone", "map", COLORS.Blue},
        {"Next Zone In", "clock", COLORS.Cyan},
    } do
        labels[entry[1]] = StatsSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end

    refreshPage(Tabs.Stats, "Stats Page", 1, function()
        local data = Modules.Data
        show(labels["Runtime"], Modules.Format.Duration(os.clock() - Modules.Control.StartedAt))
        show(labels["Packs Stolen"], tostring(Modules.Steal.Stolen))
        show(labels["Packs Opened"], tostring(Modules.Base.Opened))
        show(labels["Units Sold"], tostring(Modules.Units.Sold))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(labels["Last Pack"], Modules.Steal.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(data:Number("Cash")))
        show(labels["Money per Second"], number(data:Income()))
        show(labels["Speed"], number(data:Number("Speed")))
        show(labels["Speed per Second"], number(Modules.Stats:SpeedPerSecond()))
        local seconds, stage = Modules.Plan:SecondsToNext()
        show(labels["Next Zone"], stage and Game.Stages.Get(stage).Text or "None")
        show(labels["Next Zone In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
    end)
end

do
    local PerformanceSection = Tabs.Settings:Section({
        Title = "Performance",
    })
    local SkipSwitch = PerformanceSection:Switch({
        Title = "Skip Animation",
        Icon = "fast-forward",
        Color = COLORS.Yellow,
        Default = true,
        Save = true,
        Callback = function(enabled)
            Modules.Display:SetAnimationsSkipped(enabled)
        end,
    })
    if SkipSwitch:GetSaved() ~= false then
        Modules.Display:SetAnimationsSkipped(true)
    end
    local AdsSwitch = PerformanceSection:Switch({
        Title = "Remove Ads",
        Icon = "megaphone-off",
        Color = COLORS.Orange,
        Default = true,
        Save = true,
        Callback = function(enabled)
            Modules.Display:SetAdsHidden(enabled)
        end,
    })
    if AdsSwitch:GetSaved() ~= false then
        Modules.Display:SetAdsHidden(true)
    end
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
            Modules.AntiLag:SetEnabled(enabled)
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
