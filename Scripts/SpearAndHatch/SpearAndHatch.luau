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

if Environment.SilenceSpearAndHatch then
    Environment.SilenceSpearAndHatch:Destroy()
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
    if Environment.SilenceSpearAndHatch == self then
        Environment.SilenceSpearAndHatch = nil
    end
end

Environment.SilenceSpearAndHatch = Script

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

if _G.SilenceSpearAndHatchRuntime then
    pcall(_G.SilenceSpearAndHatchRuntime.Destroy, _G.SilenceSpearAndHatchRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Control = {},
    Plan = {},
    Training = {},
    Throwing = {},
    Skip = {},
    Pets = {},
    Upgrades = {},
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
    {1e36, "Ud"},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceSpearAndHatch then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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
    Controllers = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Controllers"),
}

local Game = {
    Zones = loadModule("Shared/ZoneConfig"),
    Targeting = loadModule("Shared/ThrowTargeting"),
    Math = loadModule("Shared/ThrowMath"),
    Throw = loadModule("Shared/ThrowConfig"),
    Economy = loadModule("Shared/EconomyConfig"),
    Power = loadModule("Shared/PowerConfig"),
    Pets = loadModule("Shared/PetConfig"),
    Plot = loadModule("Shared/PlotConfig"),
    Spears = loadModule("Shared/SpearCatalog"),
    Guild = findModule("Shared/HunterGuildConfig"),
    Daily = findModule("Shared/DailyRewardConfig"),
    Updates = findModule("Shared/UpdateLogConfig"),
}
Modules.Errors:Guard("Game", function()
    local throw = assert(Folders.Controllers:WaitForChild("ThrowModules", MODULE_TIMEOUT), "ThrowModules is missing")
    Game.Meter = requireModule(assert(throw:WaitForChild("PowerMeter", MODULE_TIMEOUT), "PowerMeter is missing"))
end)
Game.IsSupported = true
for _, name in {"Zones", "Targeting", "Math", "Throw", "Economy", "Power", "Pets", "Plot", "Spears", "Meter"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local REMOTES = {
    Animals = "BeaconTundra",
    Machine = "LinenAsh",
    Plot = "RowanTeapot",
    Spears = "CottonBison",
    Daily = "CoconutLark",
    Spin = "RowanFalcon",
    Index = "KelpMango",
    Time = "PecanBamboo",
    Offline = "OfflineIncome",
    Guild = "HunterGuild",
    Codes = "RedeemCode",
    Setting = "SetSetting",
    StopTraining = "TrainingStop",
}

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function remoteOf(key)
    return assert(Folders.Remotes:FindFirstChild(REMOTES[key]), `{key} is missing`)
end

local function send(key, ...)
    remoteOf(key):FireServer(...)
end

local function ask(key, ...)
    local remote = remoteOf(key)
    local result = remote:InvokeServer(...)
    return type(result) == "table" and result or {}
end

local function findIn(instance, path)
    for name in string.gmatch(path, "[^/]+") do
        instance = instance and instance:FindFirstChild(name)
    end
    return instance
end

local function serverTime()
    return workspace:GetServerTimeNow()
end

function Modules.Data:Number(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:IsReady()
    return LocalPlayer:GetAttribute("DataLoaded") == true
end

function Modules.Data:IsAsked()
    return LocalPlayer:GetAttribute("EggAsk") == true
end

function Modules.Data:IsQuestionShown()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("EggAskGui")
    return gui ~= nil and gui.Enabled
end

function Modules.Data:Tutorial()
    return self:Number("TutorialStep")
end

function Modules.Data:Plot()
    local plots = workspace:FindFirstChild("PetPlots")
    for _, plot in plots and plots:GetChildren() or {} do
        if plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            return plot
        end
    end
    return nil
end

function Modules.Data:Slots()
    return Game.Plot.Tier(math.max(self:Number("PlotLevel"), 1)).Slots
end

function Modules.Data:Animals()
    local placed = {}
    for uid in string.gmatch(LocalPlayer:GetAttribute("PlacedPets") or "", "[^,]+") do
        placed[uid] = true
    end
    local animals = {}
    local folder = LocalPlayer:FindFirstChild("PetInventory")
    for _, value in folder and folder:GetChildren() or {} do
        local pet = Game.Pets.Get(value.Value)
        if pet then
            local size, visual = value:GetAttribute("Size"), value:GetAttribute("Visual")
            table.insert(animals, {
                Uid = value.Name,
                Pet = pet,
                Name = pet.DisplayName or pet.Name or value.Value,
                Tier = Game.Pets.TierOf(pet),
                Size = size,
                Visual = visual,
                IsPlaced = placed[value.Name] == true,
                IsLocked = value:GetAttribute("Locked") == true,
                IsLimited = Game.Pets.IsLimited(pet),
                Income = Game.Pets.GetInstanceDisplayMoneyPerSecond(pet, size, visual, nil, value:GetAttribute("Bonus")) or 0,
            })
        end
    end
    return animals
end

function Modules.Data:Weakest(animals)
    local weakest, used = math.huge, 0
    for _, animal in animals do
        if animal.IsPlaced then
            used += 1
            weakest = math.min(weakest, animal.Income)
        end
    end
    return used < self:Slots() and 0 or weakest, used
end

function Modules.Data:Carried()
    local folder = LocalPlayer:FindFirstChild("PetInventory")
    local cap = self:Number("BackpackCap")
    return folder and #folder:GetChildren() or 0, cap > 0 and cap or math.huge
end

function Modules.Data:RarityTitles()
    local titles = {}
    for _, list in {Game.Pets.RARITIES, Game.Pets.EXTRA_RARITIES or {}} do
        for _, rarity in list do
            table.insert(titles, rarity.Id)
        end
    end
    return titles
end

function Modules.Data:World()
    return Game.Targeting.ReachOrder(self:Number("Power"))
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
}

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:HasArrived(goal, reach)
    return self:Distance(goal) <= reach or self.IsDone ~= nil and self.IsDone()
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:FindPath(goal)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = true,
        WaypointSpacing = WALK.Spacing,
    })
    local success = pcall(path.ComputeAsync, path, Modules.Character.Root.Position, goal)
    return success and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
end

function Modules.Walk:Follow(points, goal, reach)
    local character = Modules.Character
    for index = math.min(2, #points), #points do
        local point = points[index]
        local closest, movedAt = math.huge, os.clock()
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while true do
            if not character:IsAlive() then
                return false
            end
            local touch = math.max(index == #points and 1 or WALK.Touch, character.Humanoid.WalkSpeed * WALK.TouchSeconds)
            local distance = self:Distance(point.Position)
            if distance <= touch or self:HasArrived(goal, reach) then
                break
            end
            if distance < closest - 0.3 then
                closest, movedAt = distance, os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return false
            end
            character.Humanoid:MoveTo(point.Position)
            task.wait()
        end
    end
    return true
end

function Modules.Walk:StepAside(attempt)
    local character = Modules.Character
    local angle = math.random() * math.pi * 2
    character.Humanoid.Sit = false
    character.Humanoid.Jump = attempt % 2 == 0
    character.Humanoid:MoveTo(character.Root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep)
    task.wait(0.4)
end

function Modules.Walk:To(goal, reach, isDone)
    self.IsDone = isDone
    if not Modules.Character:IsAlive() then
        return false
    end
    if self:HasArrived(goal, reach) then
        return true
    end
    Modules.Training:Leave()
    local failures = 0
    while Modules.Character:IsAlive() and not self:HasArrived(goal, reach) do
        local before = self:Distance(goal)
        local points = self:FindPath(goal)
        if not points or not self:Follow(points, goal, reach) then
            if not Modules.Character:IsAlive() then
                return false
            end
        end
        if before - self:Distance(goal) < 5 and not self:HasArrived(goal, reach) then
            failures += 1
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
    local throwing = Modules.Throwing
    local isAsked, isBusy = Modules.Data:IsAsked(), throwing:IsBusy()
    throwing.IsOwn = throwing.IsOwn and isBusy
    if isAsked and Modules.Data:IsQuestionShown() then
        self:WarnAsked()
    elseif not isAsked then
        self.IsWarned = false
    end
    if not Modules.Character:IsAlive() and not Modules.Character:Refresh() then
        self:Halt()
        return
    end
    local run = self.Current
    if run then
        local key = run.Job.Key
        if key == "Train" and Modules.Training:IsActive() then
            run.StartedAt = os.clock()
        end
        local isEnding = key == "Throw" and isBusy
        local isUnwanted = isAsked or not self:IsOn(key)
        if os.clock() - run.StartedAt > CONTROL.HangSeconds or isUnwanted and not isEnding then
            self:Halt()
        end
        return
    end
    if throwing.IsOwn then
        if os.clock() >= throwing.Job.RetryAt then
            self:Start(throwing.Job)
        end
        return
    end
    local job = not isAsked and self:Pick()
    if job then
        self:Start(job)
    else
        self.Shown = nil
    end
end

function Modules.Control:IsWorking()
    for _, list in {self.Jobs, self.Tasks} do
        for _, entry in list do
            if self:IsOn(entry.Key) then
                return true
            end
        end
    end
    return false
end

function Modules.Control:WarnAsked()
    if self.IsWarned or not self:IsWorking() then
        return
    end
    self.IsWarned = true
    self.Window:Notify({
        Title = "Your turn",
        Text = "The game asks you to tap an egg. The script waits for you.",
        Icon = "egg",
        Color = COLORS.Orange,
    })
end

local REST = {
    Seconds = 150,
    TaskSeconds = 15,
}

Modules.Control.RestedAt = os.clock()
Modules.Control.TaskAt = -math.huge

function Modules.Control:Work()
    local throwing = Modules.Throwing
    if not Modules.Data:IsReady() or Modules.Data:IsAsked() or not throwing:IsResting() then
        return
    end
    self.RestedAt = os.clock()
    for _, entry in self.Tasks do
        if self:IsOn(entry.Key) and os.clock() >= entry.NextAt and throwing:IsResting() then
            self.TaskAt = os.clock()
            local success, wait = Modules.Errors:Guard(entry.Name, entry.Run, entry)
            entry.NextAt = os.clock() + (success and type(wait) == "number" and wait or entry.Interval)
        end
    end
    self.TaskAt = -math.huge
end

function Modules.Control:IsInTask()
    return os.clock() - self.TaskAt < REST.TaskSeconds
end

function Modules.Control:NeedsRest()
    if self:IsOn("Equip") and Modules.Pets:HasNewBest() then
        return true
    end
    if os.clock() - self.RestedAt < REST.Seconds then
        return false
    end
    for _, entry in self.Tasks do
        if self:IsOn(entry.Key) then
            return true
        end
    end
    return false
end

function Modules.Control:Describe()
    if not self:IsWorking() then
        return "Nothing"
    end
    if Modules.Data:IsQuestionShown() then
        return "Your turn"
    end
    if self:IsOn("Throw") and not (self.Shown and self.Shown.Key == "Sell") and Modules.Pets:IsStuck() then
        return "Backpack full"
    end
    if self.Shown then
        local detail = self.Shown.Detail and self.Shown:Detail()
        return detail and `{self.Shown.Name}  ·  {detail}` or self.Shown.Name
    end
    return "Waiting"
end

local PLAN = {
    Throws = 12,
    QuickThrows = 3,
    QuickSeconds = 120,
    TrainSeconds = 300,
}

Modules.Plan.Throws = 0
Modules.Plan.World = 0
Modules.Plan.TrainedAt = 0
Modules.Plan.IsTraining = false

function Modules.Plan:Update()
    local data = Modules.Data
    local step = data:Tutorial()
    if step > 0 then
        self.IsTraining = step == 5
        return
    end
    local world = data:World()
    if world > self.World then
        self.World = world
        self.Throws = 0
        self.IsTraining = false
    end
    if self.IsTraining then
        if os.clock() - self.TrainedAt > PLAN.TrainSeconds then
            self.IsTraining = false
            self.Throws = 0
        end
    elseif self.Throws >= PLAN.Throws or self.Throws >= PLAN.QuickThrows and Modules.Training:SecondsToNext() < PLAN.QuickSeconds then
        self.IsTraining = true
        self.TrainedAt = os.clock()
    end
end

function Modules.Plan:Wants(key)
    self:Update()
    local control = Modules.Control
    local both = control.Auto or control.Switches.Throw and control.Switches.Train
    if not both then
        return true
    end
    local carried, cap = Modules.Data:Carried()
    if carried >= cap or Modules.Throwing:IsClosed() and Modules.Data:Tutorial() == 0 then
        return key == "Train"
    end
    return (key == "Train") == self.IsTraining
end

function Modules.Training:IsActive()
    return LocalPlayer:GetAttribute("IsTraining") == true
end

function Modules.Training:Leave()
    if not self:IsActive() then
        return
    end
    send("StopTraining")
    waitUntil(3, function()
        return not self:IsActive()
    end)
    pause()
end

function Modules.Training:Rate()
    return Modules.Data:Number("TrainPerHit") / Game.Economy.Machine.ThrowInterval
end

function Modules.Training:SecondsToNext()
    local power = Modules.Data:Number("Power")
    local world, needed = Game.Power.NextWorld(power)
    local rate = math.max(self:Rate(), Modules.Stats:PowerPerSecond())
    if not world or rate <= 0 then
        return math.huge
    end
    return math.max(needed - power, 0) / rate
end

local TRAIN = {
    Reach = 1.5,
    StartSeconds = 4,
    CheckSeconds = 0.5,
}

function Modules.Training:Run()
    if not self:IsActive() then
        local plot = Modules.Data:Plot()
        local spot = plot and plot:FindFirstChild("ThrowSpot", true)
        if not spot or not Modules.Walk:To(spot.Position, TRAIN.Reach) then
            return false
        end
        if not waitUntil(TRAIN.StartSeconds, function()
            return self:IsActive()
        end) then
            Modules.Walk:StepAside(1)
            return false
        end
    end
    while self:IsActive() do
        task.wait(TRAIN.CheckSeconds)
        if not Modules.Plan:Wants("Train") or Modules.Control:IsInterrupted("Train") then
            break
        end
    end
    self:Leave()
end

local THROW = {
    Reach = 0.9,
    Side = 38,
    PromptSeconds = 100,
    AimSeconds = 8,
    Spread = 0.07,
    Passes = 2,
    LandSeconds = 90,
    AnswerSeconds = 6,
    SkipSeconds = 1.2,
}

Modules.Throwing.Thrown = 0
Modules.Throwing.Perfect = 0
Modules.Throwing.World = 0

function Modules.Throwing:Start()
    Root:Spawn(function()
        local folder = LocalPlayer:WaitForChild("PetInventory", 60)
        if folder then
            Root:Connect(folder.ChildAdded, function(value)
                task.wait(1)
                local pet = value.Parent and self:Mode() ~= "idle" and Game.Pets.Get(value.Value)
                if pet then
                    self.Last = pet.DisplayName or pet.Name or value.Value
                end
            end)
        end
    end)
end

function Modules.Throwing:Mode()
    return LocalPlayer:GetAttribute("ThrowMode")
end

function Modules.Throwing:IsFree()
    return self.IsAnswering == true or self:Mode() == "idle"
end

function Modules.Throwing:IsBusy()
    local mode = self:Mode()
    return mode ~= nil and mode ~= "idle"
end

function Modules.Throwing:IsResting()
    return self:Mode() == "idle"
        and LocalPlayer:GetAttribute("IsThrowing") ~= true
        and LocalPlayer:GetAttribute("InThrowCinematic") ~= true
end

function Modules.Throwing:Rest()
    pause()
    return self:IsResting()
end

function Modules.Throwing:Zone()
    return findIn(workspace, "Map/Field/ThrowLine/ThrowZone")
end

function Modules.Throwing:Spot()
    local zone = self:Zone()
    if not zone then
        return nil
    end
    if not self.Lane then
        local plot = Modules.Data:Plot()
        local x = plot and plot:FindFirstChild("OwnerSpawn") and plot.OwnerSpawn.Position.X or 0
        self.Lane = math.clamp(x / 2 + math.random(-6, 6), -THROW.Side, THROW.Side)
    end
    return Vector3.new(zone.Position.X + self.Lane, Modules.Character.Root.Position.Y, zone.Position.Z)
end

function Modules.Throwing:IsClosed()
    return Services.ReplicatedStorage:GetAttribute("EventThrowLock") ~= nil
        and Services.ReplicatedStorage:GetAttribute("EventThrowLock") ~= false
end

function Modules.Throwing:Target()
    local wanted = self.World
    if wanted > 0 and not Game.Targeting.IsValidTarget(Modules.Data:Number("Power"), wanted) then
        wanted = 0
    end
    if Modules.Data:Number("ThrowTarget") ~= wanted then
        LocalPlayer:SetAttribute("ThrowTarget", wanted)
        send("Setting", "ThrowTarget", wanted)
        pause()
    end
end

function Modules.Throwing:IsPrompted()
    return LocalPlayer:GetAttribute("EngagementPromptOpen") == true
end

function Modules.Throwing:PressKey(key)
    if self:IsPrompted() or Modules.Data:IsQuestionShown() then
        return
    end
    local input = game:GetService("VirtualInputManager")
    input:SendKeyEvent(true, key, false, game)
    task.wait(0.05 + math.random() * 0.05)
    input:SendKeyEvent(false, key, false, game)
end

function Modules.Throwing:Aim()
    waitUntil(THROW.PromptSeconds, function()
        return not self:IsPrompted()
    end)
    if not waitUntil(THROW.AimSeconds, function()
        return self:Mode() == "aiming" and Game.Meter.IsActive()
    end) then
        return false
    end
    local shownAt = os.clock()
    local half = Game.Throw.MeterHalfPeriod
    local offset = (math.random() + math.random() - 1) * THROW.Spread
    local pressAt = shownAt + half * (2 * math.random(0, THROW.Passes - 1) + 1) + offset
    while os.clock() < pressAt do
        task.wait()
    end
    if self:Mode() ~= "aiming" then
        return false
    end
    self:PressKey(Enum.KeyCode.Space)
    return waitUntil(2, function()
        return self:Mode() == "throwing"
    end)
end

function Modules.Throwing:Prompt()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("ClaimPrompt")
    local button = gui and gui.Enabled and gui:FindFirstChild("ContinueButton")
    return button and button.Visible and button or nil
end

function Modules.Throwing:WantsMore()
    local carried, cap = Modules.Data:Carried()
    return Modules.Control:IsOn("Throw")
        and not Modules.Data:IsAsked()
        and carried < cap
        and Modules.Data:Tutorial() == 0
        and Modules.Plan:Wants("Throw")
        and not self:IsClosed()
        and not Modules.Control:IsInterrupted("Throw")
        and not Modules.Control:NeedsRest()
end

function Modules.Throwing:Answer()
    task.wait(0.7 + math.random() * 0.6)
    self.IsAnswering = true
    local success, more = Modules.Errors:Guard("Auto Throw", self.WantsMore, self)
    self.IsAnswering = false
    more = success and more
    local deadline = os.clock() + THROW.AnswerSeconds
    while self:Prompt() and os.clock() < deadline do
        self:PressKey(more and Enum.KeyCode.ButtonR2 or Enum.KeyCode.ButtonB)
        task.wait(0.6)
    end
    return self:Prompt() == nil
end

function Modules.Throwing:Watch()
    local deadline = os.clock() + THROW.LandSeconds
    while os.clock() < deadline do
        if self:Prompt() then
            return self:Answer()
        end
        if self:Mode() == "idle" or self:Mode() == "aiming" then
            return true
        end
        task.wait(0.1)
    end
    return false
end

function Modules.Throwing:Run()
    if self:Prompt() then
        self.IsOwn = true
        return self:Answer()
    end
    if self:Mode() == "throwing" or self:Mode() == "returning" then
        return self:Watch()
    end
    if self:Mode() == "idle" then
        self:Target()
        local spot = self:Spot()
        if not spot or not Modules.Walk:To(spot, THROW.Reach, function()
            return self:Mode() ~= "idle"
        end) then
            return false
        end
    end
    self.IsOwn = self:IsBusy()
    if not self:Aim() then
        return false
    end
    if (Game.Meter.Value() or 0) >= Game.Throw.MeterMax then
        self.Perfect += 1
    end
    self.Thrown += 1
    Modules.Plan.Throws += 1
    return self:Watch()
end

Modules.Upgrades.Bought = 0

local SHOP = {
    Reach = 7,
    SignReach = 48,
    AnswerSeconds = 4,
    RetrySeconds = 60,
}

Modules.Upgrades.BlockedUntil = {}

function Modules.Upgrades:IsBlocked(key)
    return os.clock() < (self.BlockedUntil[key] or 0)
end

function Modules.Upgrades:Finish(key, isBought)
    if isBought then
        self.Bought += 1
    else
        self.BlockedUntil[key] = os.clock() + SHOP.RetrySeconds
    end
    return isBought
end

function Modules.Upgrades:MachineCost()
    local level = Modules.Data:Number("MachineLevel")
    if level >= Game.Economy.Machine.MaxLevel then
        return math.huge
    end
    return Game.Economy.MachineCost(level + 1)
end

function Modules.Upgrades:PlotCost()
    local level = math.max(Modules.Data:Number("PlotLevel"), 1)
    if level >= Game.Plot.ReleasedMax() then
        return math.huge
    end
    return Game.Plot.Tier(level + 1).Cost
end

function Modules.Upgrades:Spear()
    local owned = LocalPlayer:FindFirstChild("OwnedSpears")
    if not owned then
        return nil, math.huge
    end
    local money, luck = Modules.Data:Number("Money"), 0
    for _, spear in Game.Spears.List do
        if owned:FindFirstChild(spear.Id) then
            luck = math.max(luck, spear.Luck)
        end
    end
    local best, cheapest = nil, math.huge
    for _, spear in Game.Spears.List do
        if spear.Luck > luck and not owned:FindFirstChild(spear.Id) then
            cheapest = math.min(cheapest, spear.Price)
            if spear.Price <= money and (not best or spear.Luck > best.Luck) then
                best = spear
            end
        end
    end
    return best, cheapest
end

function Modules.Upgrades:BestSpear()
    local owned = LocalPlayer:FindFirstChild("OwnedSpears")
    local function owns(id)
        return owned ~= nil and owned:FindFirstChild(id) ~= nil
    end
    local best, bestLuck, bestBonus = nil, 0, 0
    for _, list in {Game.Spears.List, Game.Spears.LimitedList or {}} do
        for _, spear in list do
            if owns(spear.Id) then
                local luck, bonus = Game.Spears.LuckFor(spear, owns), tonumber(spear.TrainingPowerBonus) or 0
                if luck > bestLuck or luck == bestLuck and bonus > bestBonus then
                    best, bestLuck, bestBonus = spear, luck, bonus
                end
            end
        end
    end
    return best
end

function Modules.Upgrades:EquipSpear(bought, equipped)
    local owned = LocalPlayer:FindFirstChild("OwnedSpears")
    waitUntil(SHOP.AnswerSeconds, function()
        return owned ~= nil and owned:FindFirstChild(bought) ~= nil
    end)
    pause()
    local best = self:BestSpear()
    if best and best.Id ~= (LocalPlayer:GetAttribute("EquippedSpearId") or equipped) then
        ask("Spears", "Equip", best.Id)
    end
end

function Modules.Upgrades:NextCost()
    local costs = {
        Machine = self:MachineCost(),
        Plot = self:PlotCost(),
        Spears = select(2, self:Spear()),
    }
    local cheapest = math.huge
    for key, cost in costs do
        if Modules.Control:IsOn(key) then
            cheapest = math.min(cheapest, cost)
        end
    end
    return cheapest
end

function Modules.Upgrades:CanBuy(key, cost)
    return not self:IsBlocked(key) and Modules.Data:Number("Money") >= cost
end

function Modules.Upgrades:WalkToSign(name)
    local plot = Modules.Data:Plot()
    local sign = plot and plot:FindFirstChild(name, true)
    return sign ~= nil and Modules.Walk:To(sign:GetPivot().Position, SHOP.Reach)
end

local PLACE = {
    Reach = 4,
    Seconds = 4,
}

Modules.Control:Add({
    Key = "Equip",
    Name = "Auto Equip Best",
    Ready = function()
        local uid = LocalPlayer:GetAttribute("CarriedPetUid")
        return Modules.Data:Tutorial() == 3 and type(uid) == "string" and uid ~= "" and Modules.Throwing:IsFree()
    end,
    Run = function()
        local plot = Modules.Data:Plot()
        local pen = plot and plot:FindFirstChild("PetRoamArea", true)
        if not pen or not Modules.Walk:To(pen.Position, PLACE.Reach) then
            return false
        end
        pause()
        ask("Animals", "Place", LocalPlayer:GetAttribute("CarriedPetUid"))
        return waitUntil(PLACE.Seconds, function()
            return Modules.Data:Tutorial() ~= 3
        end)
    end,
})

Modules.Control:Add({
    Key = "Machine",
    Name = "Auto Upgrade Machine",
    Ready = function()
        return Modules.Throwing:IsFree() and Modules.Upgrades:CanBuy("Machine", Modules.Upgrades:MachineCost())
    end,
    Run = function()
        local upgrades = Modules.Upgrades
        if not upgrades:WalkToSign("MachineUpgradeSign") and not upgrades:WalkToSign("MachineSignAnchor") then
            return false
        end
        pause()
        return upgrades:Finish("Machine", ask("Machine", "Buy").ok == true)
    end,
})

Modules.Control:Add({
    Key = "Plot",
    Name = "Auto Upgrade Pen",
    Ready = function()
        return Modules.Data:Tutorial() == 0
            and Modules.Throwing:IsFree()
            and Modules.Upgrades:CanBuy("Plot", Modules.Upgrades:PlotCost())
    end,
    Run = function()
        local upgrades = Modules.Upgrades
        local plot = Modules.Data:Plot()
        local spawn = plot and plot:FindFirstChild("OwnerSpawn", true)
        if not spawn or not Modules.Walk:To(spawn.Position, SHOP.Reach) then
            return false
        end
        pause()
        local face = findIn(plot:FindFirstChild("UpgradeSign", true), "Face")
        if not face or Modules.Walk:Distance(face.Position) > SHOP.SignReach then
            return false
        end
        local level = math.max(Modules.Data:Number("PlotLevel"), 1)
        send("Plot", "buy", level)
        return upgrades:Finish("Plot", waitUntil(SHOP.AnswerSeconds, function()
            return Modules.Data:Number("PlotLevel") > level
        end))
    end,
})

Modules.Control:Add({
    Key = "Spears",
    Name = "Auto Buy Spears",
    Ready = function()
        return Modules.Throwing:IsFree()
            and not Modules.Upgrades:IsBlocked("Spears")
            and (Modules.Upgrades:Spear()) ~= nil
    end,
    Run = function()
        local upgrades = Modules.Upgrades
        local pad = findIn(workspace, "Map/SpearShop/ShopPad")
        if not pad or not Modules.Walk:To(pad.Position, SHOP.Reach) then
            return false
        end
        pause()
        local spear = upgrades:Spear()
        if not spear then
            return
        end
        local result = ask("Spears", "Buy", spear.Id)
        if result.ok then
            upgrades:EquipSpear(spear.Id, result.equipped)
        end
        return upgrades:Finish("Spears", result.ok == true)
    end,
})

local PETS = {
    Batch = 8,
    FreeSlots = 2,
    LookSeconds = 0.8,
    PickSeconds = 0.15,
    ConfirmSeconds = 1,
    Default = {"Common", "Rare", "Epic", "Legendary"},
}

Modules.Pets.Rarities = nil
Modules.Pets.KeepMutated = false
Modules.Pets.Sold = 0
Modules.Pets.BlockedUntil = 0

function Modules.Pets:Spare()
    local animals = Modules.Data:Animals()
    local weakest = Modules.Data:Weakest(animals)
    local held = LocalPlayer:GetAttribute("CarriedPetUid")
    local uids, total = {}, 0
    for _, animal in animals do
        local isMutated = animal.Visual ~= nil and animal.Visual ~= "" and animal.Visual ~= "Normal"
        local isWanted = self.Rarities == nil and table.find(PETS.Default, animal.Tier) ~= nil
            or self.Rarities ~= nil and self.Rarities[animal.Tier] == true
        local isKept = animal.IsPlaced or animal.IsLocked or animal.IsLimited or animal.Uid == held
        if isWanted and not isKept and animal.Income <= weakest and not (isMutated and self.KeepMutated) then
            table.insert(uids, animal.Uid)
            total += Game.Economy.SellPrice(animal.Income)
        end
    end
    return uids, total
end

function Modules.Pets:HasBest()
    local animals = Modules.Data:Animals()
    local weakest = Modules.Data:Weakest(animals)
    for _, animal in animals do
        if not animal.IsPlaced and animal.Income > weakest then
            return true
        end
    end
    return false
end

function Modules.Pets:HasNewBest()
    return self.EquippedAt ~= (Modules.Data:Carried()) and self:HasBest()
end

function Modules.Pets:IsStuck()
    local carried, cap = Modules.Data:Carried()
    return carried >= cap and (not Modules.Control:IsOn("Sell") or #self:Spare() == 0)
end

function Modules.Pets:WarnFull()
    local isStuck = self:IsStuck()
    if isStuck and not self.IsWarned then
        Modules.Control.Window:Notify({
            Title = "Backpack full",
            Text = "Sell or unlock animals to keep throwing.",
            Icon = "backpack",
            Color = COLORS.Orange,
        })
    end
    self.IsWarned = isStuck
end

Modules.Control:Add({
    Key = "Sell",
    Name = "Auto Sell",
    Ready = function()
        if Modules.Data:Tutorial() > 0 or not Modules.Throwing:IsFree() or os.clock() < Modules.Pets.BlockedUntil then
            return false
        end
        local uids, total = Modules.Pets:Spare()
        if #uids == 0 then
            return false
        end
        local carried, cap = Modules.Data:Carried()
        local money, cost = Modules.Data:Number("Money"), Modules.Upgrades:NextCost()
        return #uids >= PETS.Batch or cap - carried <= PETS.FreeSlots or money < cost and money + total >= cost
    end,
    Run = function()
        local pad = findIn(workspace, "Map/SellStall/SellPad")
        if not pad or not Modules.Walk:To(pad.Position, 2) then
            return false
        end
        local picked = Modules.Pets:Spare()
        task.wait(PETS.LookSeconds)
        for _ in picked do
            task.wait(PETS.PickSeconds + math.random() * 0.1)
        end
        local uids = {}
        for _, uid in Modules.Pets:Spare() do
            if table.find(picked, uid) then
                table.insert(uids, uid)
            end
        end
        if #uids == 0 or Modules.Walk:Distance(pad.Position) > SHOP.Reach then
            return false
        end
        local result = ask("Animals", "SellMany", uids, false)
        if result.needConfirm then
            task.wait(PETS.ConfirmSeconds + math.random() * 0.4)
            result = ask("Animals", "SellMany", uids, true, result.count)
        end
        if not result.ok then
            Modules.Pets.BlockedUntil = os.clock() + SHOP.RetrySeconds
            return false
        end
        Modules.Pets.Sold += #uids
        pause()
    end,
})

Modules.Throwing.Job = {
    Key = "Throw",
    Name = "Auto Throw",
    Ready = function()
        if Modules.Throwing:IsBusy() then
            return true
        end
        if Modules.Throwing:IsClosed() or Modules.Control:IsInTask() then
            return false
        end
        local carried, cap = Modules.Data:Carried()
        return carried < cap and Modules.Plan:Wants("Throw")
    end,
    Detail = function()
        return Modules.Throwing.Last
    end,
    Run = function()
        return Modules.Throwing:Run()
    end,
}
Modules.Control:Add(Modules.Throwing.Job)

Modules.Control:Add({
    Key = "Train",
    Name = "Auto Train",
    Ready = function()
        return Modules.Plan:Wants("Train") and Modules.Throwing:IsFree()
    end,
    Detail = function()
        local seconds = Modules.Training:SecondsToNext()
        return seconds ~= math.huge and Modules.Format.Duration(seconds) or nil
    end,
    Run = function()
        return Modules.Training:Run()
    end,
})

Modules.Control:AddTask({
    Key = "Throw",
    Name = "Auto Throw",
    Interval = 5,
    Run = function()
        Modules.Pets:WarnFull()
    end,
})

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 3,
    Run = function()
        if Modules.Data:Tutorial() > 0 or not Modules.Pets:HasBest() then
            return
        end
        if not Modules.Throwing:Rest() then
            return 3
        end
        ask("Animals", "EquipBest")
        Modules.Pets.EquippedAt = Modules.Data:Carried()
        return 8
    end,
})

Modules.Control:AddTask({
    Key = "Daily",
    Name = "Auto Claim Daily",
    Interval = 20,
    Run = function()
        local data = Modules.Data
        if data:Tutorial() > 0 or data:Number("DailyNextAt") > serverTime() + data:Number("DailyClockOffset") then
            return
        end
        local day = data:Number("DailyClaimed") + 1
        if Game.Daily and not Game.Daily.IsReady(day) then
            return 600
        end
        if not Modules.Throwing:Rest() then
            return 3
        end
        return Modules.Rewards:Count(ask("Daily", "Claim", day).ok) and 60 or 600
    end,
})

Modules.Rewards.Claimed = 0

function Modules.Rewards:Count(isClaimed)
    if isClaimed then
        self.Claimed += 1
    end
    return isClaimed == true
end

Modules.Control:AddTask({
    Key = "Time",
    Name = "Auto Claim Time Rewards",
    Interval = 60,
    Run = function()
        if LocalPlayer:GetAttribute("TimeRewardsOn") ~= true or Modules.Data:Tutorial() > 0 then
            return
        end
        local state = ask("Time", "State")
        if state.rewardsOn == false then
            return 600
        end
        for index, reward in state.rewards or {} do
            if reward.claimed ~= true and (state.seconds or 0) >= reward.minutes * 60 then
                if not Modules.Throwing:Rest() then
                    return 3
                end
                return Modules.Rewards:Count(ask("Time", "Claim", index, state.day).ok) and 3 or 300
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Spin",
    Name = "Auto Spin",
    Interval = 20,
    Run = function()
        local data = Modules.Data
        if data:Tutorial() > 0 then
            return
        end
        if data:Number("SpinFreeAt") > serverTime() and data:Number("SpinTickets") <= 0 then
            return
        end
        if ask("Spin", "State").SpinsEnabled ~= true then
            return 600
        end
        if not Modules.Throwing:Rest() then
            return 3
        end
        return Modules.Rewards:Count(ask("Spin", "Spin").Index ~= nil) and 15 or 600
    end,
})

Modules.Control:AddTask({
    Key = "Index",
    Name = "Auto Claim Index",
    Interval = 15,
    Run = function()
        if Modules.Data:Number("IndexClaimable") <= 0 or Modules.Data:Tutorial() > 0 then
            return
        end
        if not Modules.Throwing:Rest() then
            return 3
        end
        return Modules.Rewards:Count(ask("Index", "*").ok) and 15 or 300
    end,
})

function Modules.Rewards:OfflineButton()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("OfflineCashGui")
    if not gui or not gui.Enabled then
        return nil
    end
    for _, label in gui:GetDescendants() do
        if label:IsA("TextLabel") and (label.Text == "CLAIM" or label.Text == "CLAIM 2X") then
            local holder = label.Parent
            while holder and holder ~= gui and not holder:FindFirstChild("Hit") do
                holder = holder.Parent
            end
            local button = holder and holder ~= gui and holder.Hit
            if button and button:IsA("GuiButton") and not holder:GetAttribute("Locked") then
                return button
            end
        end
    end
    return nil
end

Modules.Control:AddTask({
    Key = "Offline",
    Name = "Auto Claim Offline Cash",
    Interval = 2,
    Run = function()
        if Modules.Data:Tutorial() > 0 or not Modules.Rewards:OfflineButton() then
            return
        end
        task.wait(1)
        local button = Modules.Rewards:OfflineButton()
        if not button or not Modules.Throwing:Rest() then
            return
        end
        Modules.Skip:Click(button)
        Modules.Rewards:Count(waitUntil(SHOP.AnswerSeconds, function()
            return type(LocalPlayer:GetAttribute("OfflinePending")) ~= "string"
        end))
        return 10
    end,
})

Modules.Control:AddTask({
    Key = "Guild",
    Name = "Auto Claim Quests",
    Interval = 45,
    Run = function()
        if not Game.Guild or LocalPlayer:GetAttribute("HunterGuildOn") ~= true or Modules.Data:Tutorial() > 0 then
            return
        end
        for _, contract in ask("Guild", "State").contracts or {} do
            if contract.s and (contract.p or 0) >= (contract.n or math.huge) then
                if not Modules.Throwing:Rest() then
                    return 3
                end
                return Modules.Rewards:Count(ask("Guild", "Claim", contract.d, contract.s).ok) and 3 or 300
            end
        end
    end,
})

local CODES = {
    Extra = {"REALM", "ASCEND"},
    WaitSeconds = 5,
}

Modules.Codes.Tried = {}

function Modules.Codes:List()
    local list = table.clone(CODES.Extra)
    local function search(value, depth)
        for key, entry in value do
            if key == "Codes" and type(entry) == "table" then
                for _, item in entry do
                    if type(item) == "table" and type(item.Code) == "string" and not table.find(list, item.Code) then
                        table.insert(list, item.Code)
                    end
                end
            elseif type(entry) == "table" and depth < 4 then
                search(entry, depth + 1)
            end
        end
    end
    if Game.Updates then
        search(Game.Updates, 1)
    end
    return list
end

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if Modules.Data:Tutorial() > 0 then
            return
        end
        for _, code in Modules.Codes:List() do
            if not Modules.Codes.Tried[code] then
                local result = ask("Codes", code)
                Modules.Codes.Tried[code] = result.ok and "Redeemed" or result.code or result.msg or "Error"
                Modules.Rewards:Count(result.ok)
                return CODES.WaitSeconds + math.random() * 2
            end
        end
    end,
})

local SKIP = {
    Interval = 0.1,
    FreshSeconds = 0.75,
    RetrySeconds = 1,
    CardSeconds = 2,
    Name = "^Skip",
    Cards = {
        Faster = "Reward",
        Ok = "Reward",
        Collect = "LuckySpinGui",
        Continue = "RiftResultsGui",
        Stage = "RewardShowcaseGui",
        TextButton = "CodeRewardPopup",
    },
}

Modules.Skip.Scope = Scope.new(Root)
Modules.Skip.Skipped = 0

function Modules.Skip:Click(button)
    if type(firesignal) == "function" and pcall(firesignal, button.Activated) then
        return
    end
    Services.GuiService.SelectedObject = button
    Modules.Throwing:PressKey(Enum.KeyCode.ButtonA)
    if Services.GuiService.SelectedObject == button then
        Services.GuiService.SelectedObject = nil
    end
end

function Modules.Skip:IsCard(button)
    local name = button.Name == "Hit" and button.Parent and button.Parent.Name or button.Name
    local inside = SKIP.Cards[name]
    return inside ~= nil and button:FindFirstAncestor(inside) ~= nil
end

function Modules.Skip:Watch(button)
    if not button:IsA("TextButton") then
        return
    end
    local isCard = self:IsCard(button)
    if isCard or string.find(button.Name, SKIP.Name) then
        self.Buttons[button] = {
            PressAt = math.huge,
            Seconds = isCard and SKIP.CardSeconds or SKIP.FreshSeconds,
            IsCard = isCard,
        }
    end
end

function Modules.Skip:IsOpen(button, isCard)
    if not button.Visible or not isCard and not button:FindFirstChild("Pill") then
        return false
    end
    local parent = button.Parent
    while parent and parent:IsA("GuiObject") do
        if not parent.Visible then
            return false
        end
        parent = parent.Parent
    end
    return parent ~= nil and parent:IsA("ScreenGui") and parent.Enabled and parent:IsDescendantOf(LocalPlayer.PlayerGui)
end

function Modules.Skip:Step()
    for button, state in self.Buttons do
        if not button.Parent then
            self.Buttons[button] = nil
        elseif not self:IsOpen(button, state.IsCard) then
            state.PressAt = math.huge
        elseif state.PressAt == math.huge then
            state.PressAt = os.clock() + state.Seconds + math.random() * 0.3
        elseif os.clock() >= state.PressAt then
            state.PressAt = os.clock() + SKIP.RetrySeconds
            self.Skipped += 1
            self:Click(button)
        end
    end
end

function Modules.Skip:SetEnabled(enabled)
    self.Scope:Clean()
    self.Buttons = {}
    if not enabled then
        return
    end
    local gui = LocalPlayer:WaitForChild("PlayerGui")
    self.Scope:Connect(gui.DescendantAdded, function(instance)
        if instance:IsA("TextButton") then
            task.defer(function()
                self:Watch(instance)
            end)
        end
    end)
    for _, instance in gui:GetDescendants() do
        self:Watch(instance)
    end
    self.Scope:Loop("Skip Animation", SKIP.Interval, function()
        self:Step()
    end)
end

local ADS = {
    Interval = 1,
    Shrine = "RiftShrine",
    Elements = {
        {"MainHUD", "StarterPack"},
        {"LevelHUD", "AutoTrain", "Pass_AutoTrain"},
        {"TrainingBubbles", "PaidBubbleFloat"},
    },
}

Modules.Display.AdScope = Scope.new(Root)

function Modules.Display:HideAds(seen)
    for _, entry in ADS.Elements do
        local gui = LocalPlayer.PlayerGui:FindFirstChild(entry[1])
        local element = gui and gui:FindFirstChild(entry[2], true)
        local isOwned = entry[3] and LocalPlayer:GetAttribute(entry[3]) == true
        if element and not isOwned and not seen[element] then
            seen[element] = true
            self.AdScope:Override(element, "Visible", false)
        end
    end
    for _, shrine in Services.CollectionService:GetTagged(ADS.Shrine) do
        if not seen[shrine] and shrine:IsDescendantOf(workspace) then
            seen[shrine] = true
            local parent = shrine.Parent
            self.AdScope:Add(function()
                shrine.Parent = parent
            end)
            shrine.Parent = nil
        end
    end
end

function Modules.Display:SetAdsHidden(hidden)
    self.AdScope:Clean()
    if not hidden then
        return
    end
    for _, entry in ADS.Elements do
        if entry[3] then
            self.AdScope:Connect(LocalPlayer:GetAttributeChangedSignal(entry[3]), function()
                task.defer(self.SetAdsHidden, self, true)
            end)
        end
    end
    local seen = {}
    self.AdScope:Loop("Remove Ads", ADS.Interval, function()
        self:HideAds(seen)
    end)
end

local LAG = {
    BackgroundFps = 15,
}

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    local before = LocalPlayer:GetAttribute("ShowOtherPets")
    LocalPlayer:SetAttribute("ShowOtherPets", false)
    self.Scope:Add(function()
        LocalPlayer:SetAttribute("ShowOtherPets", before)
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
}

Modules.Stats.Samples = {}

function Modules.Stats:Start()
    Root:Loop("Stats", STATS.Interval, function()
        table.insert(self.Samples, {
            At = os.clock(),
            Power = Modules.Data:Number("Power"),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:PowerPerSecond()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At == first.At then
        return 0
    end
    return math.max((last.Power - first.Power) / (last.At - first.At), 0)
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
    ["Auto Throw"] = "auto farm, spear, hatch, egg, perfect, meter, afk",
    ["World"] = "area, zone, biome, map, target, distance",
    ["Skip Animation"] = "fast, cutscene, camera, effects, no animation, hatch",
    ["Remove Ads"] = "advertisement, offers, starter pack, robux, shop, popup",
    ["Auto Train"] = "power, strength, machine, afk, level",
    ["Auto Equip Best"] = "pets, best animals, income, pen, place",
    ["Auto Sell"] = "pets, animals, cash, money, inventory, backpack",
    ["Rarities"] = "common, rare, epic, legendary, secret, filter",
    ["Keep Mutated"] = "mutation, golden, rainbow, void, protect, lock",
    ["Auto Upgrade Machine"] = "training, power, buy, level",
    ["Auto Buy Spears"] = "weapon, luck, shop, best spear",
    ["Auto Upgrade Pen"] = "plot, slots, farm, buy, level",
    ["Auto Claim Daily"] = "day, login, reward, streak",
    ["Auto Claim Time Rewards"] = "playtime, gifts, free, reward",
    ["Auto Spin"] = "lucky wheel, free spin, tickets",
    ["Auto Claim Index"] = "collection, discover, luck, reward",
    ["Auto Claim Quests"] = "hunter guild, contracts, tokens, missions",
    ["Auto Claim Offline Cash"] = "welcome back, money, reward",
    ["Auto Redeem Codes"] = "codes, promo, gift code, boost",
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
    Description = `Spear and Hatch V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "SpearAndHatch",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/SpearAndHatch/Languages/{}.json",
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

Modules.Control.Window = Window
Modules.Throwing:Start()
Modules.Protection:StartAntiAfk()
Modules.Stats:Start()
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
        Icon = "target",
        Color = COLORS.Orange,
    },
    {
        Title = "Animals",
        Icon = "paw-print",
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

    local ThrowSection = Tabs.Farming:Section({
        Title = "Throwing",
    })
    addSwitch(ThrowSection, "Auto Throw", "Throw", "target", COLORS.Orange)
    local worlds, orders = {"Best"}, {Best = 0}
    for order, zone in Game.Zones.Zones do
        table.insert(worlds, zone.DisplayName)
        orders[zone.DisplayName] = order
    end
    ThrowSection:Dropdown({
        Title = "World",
        Icon = "map",
        Color = COLORS.Blue,
        Values = worlds,
        Default = "Best",
        Callback = function(title)
            Modules.Throwing.World = orders[title] or 0
        end,
    })

    local SkipSwitch = ThrowSection:Switch({
        Title = "Skip Animation",
        Icon = "fast-forward",
        Color = COLORS.Cyan,
        Default = true,
        Save = true,
        Callback = function(enabled)
            Modules.Skip:SetEnabled(enabled)
        end,
    })
    if SkipSwitch:GetSaved() ~= false then
        Modules.Skip:SetEnabled(true)
    end

    addSwitch(Tabs.Farming:Section({
        Title = "Training",
    }), "Auto Train", "Train", "dumbbell", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    addSwitch(Tabs.Animals:Section({
        Title = "Animals",
    }), "Auto Equip Best", "Equip", "star", COLORS.Yellow)

    local SellSection = Tabs.Animals:Section({
        Title = "Sell",
    })
    addSwitch(SellSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    addRarities(SellSection, PETS.Default, function(set)
        Modules.Pets.Rarities = set
    end)
    SellSection:Switch({
        Title = "Keep Mutated",
        Icon = "lock",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Pets.KeepMutated = enabled
        end,
    })
end

do
    local UpgradeSection = Tabs.Upgrades:Section({
        Title = "Upgrades",
    })
    addSwitch(UpgradeSection, "Auto Upgrade Machine", "Machine", "dumbbell", COLORS.Red)
    addSwitch(UpgradeSection, "Auto Buy Spears", "Spears", "swords", COLORS.Orange)
    addSwitch(UpgradeSection, "Auto Upgrade Pen", "Plot", "fence", COLORS.Green)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim Daily", "Daily", "calendar", COLORS.Red)
    addSwitch(RewardSection, "Auto Claim Time Rewards", "Time", "clock", COLORS.Cyan)
    addSwitch(RewardSection, "Auto Spin", "Spin", "ferris-wheel", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Index", "Index", "book-open", COLORS.Yellow)
    addSwitch(RewardSection, "Auto Claim Quests", "Guild", "scroll-text", COLORS.Orange)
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
        {"Throws", "target", COLORS.Orange},
        {"Perfect Throws", "star", COLORS.Yellow},
        {"Animals Sold", "banknote", COLORS.Green},
        {"Upgrades", "trending-up", COLORS.Green},
        {"Rewards", "gift", COLORS.Purple},
        {"Last Catch", "paw-print", COLORS.Yellow},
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
        {"Power", "dumbbell", COLORS.Red},
        {"Power per Second", "zap", COLORS.Yellow},
        {"World", "map", COLORS.Blue},
        {"Next World In", "clock", COLORS.Cyan},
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
        show(labels["Throws"], tostring(Modules.Throwing.Thrown))
        show(labels["Perfect Throws"], tostring(Modules.Throwing.Perfect))
        show(labels["Animals Sold"], tostring(Modules.Pets.Sold))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(labels["Rewards"], tostring(Modules.Rewards.Claimed))
        show(labels["Last Catch"], Modules.Throwing.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(data:Number("Money")))
        show(labels["Money per Second"], number(data:Number("MoneyPerSecond")))
        show(labels["Power"], number(data:Number("Power")))
        show(labels["Power per Second"], number(Modules.Stats:PowerPerSecond()))
        show(labels["World"], Game.Zones.Zones[data:World()].DisplayName)
        local seconds = Modules.Training:SecondsToNext()
        show(labels["Next World In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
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
            Modules.Display:SetEffectsHidden("Simple Anti Lag", enabled)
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
    local AdsSwitch = PerformanceSection:Switch({
        Title = "Remove Ads",
        Icon = "megaphone-off",
        Color = COLORS.Red,
        Default = true,
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetAdsHidden(hidden)
        end,
    })
    if AdsSwitch:GetSaved() ~= false then
        Modules.Display:SetAdsHidden(true)
    end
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
