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

if Environment.SilenceThrowAnEgg then
    Environment.SilenceThrowAnEgg:Destroy()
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
    if Environment.SilenceThrowAnEgg == self then
        Environment.SilenceThrowAnEgg = nil
    end
end

Environment.SilenceThrowAnEgg = Script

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

if _G.SilenceThrowAnEggRuntime then
    pcall(_G.SilenceThrowAnEggRuntime.Destroy, _G.SilenceThrowAnEggRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Control = {},
    Plan = {},
    Throw = {},
    Skip = {},
    Keeper = {},
    Ads = {},
    Lift = {},
    FreeEgg = {},
    Quests = {},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceThrowAnEgg then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

local Client = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("TossClient")

local function clientModule(name)
    local success, result = Modules.Errors:Guard("Game", function()
        return requireModule(assert(Client:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`))
    end)
    return success and result or nil
end

local Game = {
    Config = loadModule("Shared/Config"),
    Net = loadModule("Shared/Net"),
    Quests = loadModule("Shared/Quests"),
    Trails = loadModule("Shared/Trails"),
    SellPlan = loadModule("Shared/SellPlan"),
    State = clientModule("State"),
    Toss = clientModule("Toss"),
    Meter = clientModule("ThrowMeter"),
    Runs = clientModule("Runs"),
    SellWarn = clientModule("SellWarn"),
    Reveal = clientModule("Reveal"),
    Presents = clientModule("Presents"),
    SkipRules = findModule("Shared/SkipRules"),
    Fmt = findModule("Shared/Fmt"),
    Treasure = findModule("Shared/Treasure"),
    Exists = findModule("Shared/Exists"),
    Daily = findModule("Shared/Daily"),
    Week = findModule("Shared/QuestWeek"),
    Goals = findModule("Shared/Goals"),
    Forever = findModule("Shared/Forever"),
    FreeEgg = findModule("Shared/FreeEgg"),
}
Game.IsSupported = type(firesignal) == "function" or type(getconnections) == "function"
for _, name in {"Config", "Net", "Quests", "Trails", "SellPlan", "State", "Toss", "Meter", "Runs", "SellWarn"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function send(name, ...)
    Modules.Control:Mark()
    Game.Net.Act:FireServer(name, ...)
end

local function press(signal, ...)
    if type(firesignal) == "function" then
        firesignal(signal, ...)
        return
    end
    for _, connection in getconnections(signal) do
        connection:Fire(...)
    end
end

function Modules.Data:Get()
    return Game.State.data or {}
end

function Modules.Data:Number(name)
    local value = self:Get()[name]
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:IsReady()
    return Game.State.data ~= nil and self:Plot() ~= nil
end

function Modules.Data:Plot()
    local map = workspace:FindFirstChild("Map")
    local plots = map and map:FindFirstChild("Plots")
    local plot = plots and plots:FindFirstChild(`Plot{LocalPlayer:GetAttribute("Plot")}`)
    return plot and plot:GetAttribute("Owner") == LocalPlayer.UserId and plot or nil
end

function Modules.Data:IsTeaching()
    return Game.Config.teaching(self:Get()) == true
end

function Modules.Data:Reach()
    return Game.Config.perfectReach(self:Get())
end

function Modules.Data:Area(height)
    local zone = Game.Config.zoneAt(height or self:Reach())
    return zone, Game.Config.Zones[zone]
end

function Modules.Data:Income()
    return Game.Config.baseRate(self:Get()) * Game.State.payMult()
end

function Modules.Data:Weakest()
    local data = self:Get()
    local weakest, used = math.huge, 0
    for line = 1, Game.Config.LINES do
        if (data.Eggs[line] or 0) > 0 then
            used += 1
            weakest = math.min(weakest, Game.Config.lineIncome(data, line))
        end
    end
    local slots = data.Slots or Game.Config.START_SLOTS
    return used < slots and 0 or weakest, used, slots
end

function Modules.Data:BagPets()
    local pets = {}
    for _, item in self:Get().Bag or {} do
        if type(item) == "table" and item.t == "pet" then
            table.insert(pets, item)
        end
    end
    return pets
end

function Modules.Data:Strength()
    return Game.Config.strengthShown(Game.Config.strengthKg(self:Get()))
end

function Modules.Data:PetTitle(item)
    local pet = Game.Config.petDef(item.e, item.k)
    if not pet then
        return nil
    end
    local mutation = Game.Config.Mutations[item.m or 0]
    local name = pet.petName or pet.pet
    return mutation and mutation.name and `{mutation.name} {name}` or name
end

function Modules.Data:RarityTitles()
    return table.clone(Game.SellPlan.AUTO)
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
            if distance <= touch or self:Distance(goal) <= reach then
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

function Modules.Walk:To(goal, reach)
    if not Modules.Character:IsAlive() then
        return false
    end
    if self:Distance(goal) <= reach then
        return true
    end
    Modules.Lift:Leave()
    local failures = 0
    while Modules.Character:IsAlive() and self:Distance(goal) > reach do
        local before = self:Distance(goal)
        local points = self:FindPath(goal)
        if not points or not self:Follow(points, goal, reach) then
            if not Modules.Character:IsAlive() then
                return false
            end
        end
        if before - self:Distance(goal) < 5 and self:Distance(goal) > reach then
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
    GapLowest = 0.5,
    GapRandom = 0.7,
    RestSeconds = 4,
    QuietSeconds = 1,
}

Modules.Control.Jobs = {}
Modules.Control.Tasks = {}
Modules.Control.Switches = {}
Modules.Control.Session = Scope.new(Root)
Modules.Control.StartedAt = os.clock()
Modules.Control.SendAt = 0
Modules.Control.QuietUntil = 0
Modules.Control.IdleAt = 0

function Modules.Control:Mark()
    self.SendAt = os.clock() + CONTROL.GapLowest + math.random() * CONTROL.GapRandom
end

function Modules.Control:Touch()
    if self.Current then
        self.Current.StartedAt = os.clock()
    end
end

function Modules.Control:Rest()
    local from = os.clock()
    waitUntil(CONTROL.RestSeconds, function()
        return self.IdleAt > from
    end)
    self.QuietUntil = os.clock() + CONTROL.QuietSeconds
end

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
                Modules.Lift:Leave()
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
    local run = self.Current
    if run then
        local isDisturbed = run.Job.Key ~= "Throw" and Modules.Throw:IsThrowing()
        if isDisturbed or not self:IsOn(run.Job.Key) or os.clock() - run.StartedAt > CONTROL.HangSeconds then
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
    local due = {}
    for _, entry in self.Tasks do
        if self:IsOn(entry.Key) and os.clock() >= entry.NextAt then
            table.insert(due, entry)
        end
    end
    table.sort(due, function(first, second)
        return first.NextAt < second.NextAt
    end)
    for _, entry in due do
        if os.clock() < math.max(self.SendAt, self.QuietUntil) or Modules.Throw:IsBusy() then
            return
        end
        local success, wait = Modules.Errors:Guard(entry.Name, entry.Run, entry)
        entry.NextAt = os.clock() + (success and type(wait) == "number" and wait or entry.Interval)
    end
    if os.clock() >= self.SendAt then
        self.IdleAt = os.clock()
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

local LIFT = {
    StartSeconds = 5,
    Outside = 8.5,
    TapLowest = 0.35,
    TapRandom = 0.8,
}

Modules.Lift.Taps = 0
Modules.Lift.Shown = 0

function Modules.Lift:IsActive()
    return LocalPlayer:GetAttribute("Benching") == true
end

function Modules.Lift:Station()
    local plot = Modules.Data:Plot()
    return plot and plot:FindFirstChild("Curl")
end

function Modules.Lift:Hud()
    return LocalPlayer.PlayerGui:FindFirstChild("CurlHud")
end

function Modules.Lift:Leave()
    if not self:IsActive() then
        return
    end
    local hud = self:Hud()
    local stop = hud and hud:FindFirstChild("Stop")
    if stop then
        press(stop.Activated)
    end
    if not stop or not waitUntil(1.5, function()
        return not self:IsActive()
    end) then
        send("bench", false)
        waitUntil(2, function()
            return not self:IsActive()
        end)
    end
    task.wait(0.3)
end

function Modules.Lift:IsCapped()
    return Game.Config.atCap(Modules.Data:Get()) == true
end

function Modules.Lift:Goals()
    local goals = {}
    if self:IsCapped() then
        return goals
    end
    local config, data = Game.Config, Modules.Data:Get()
    local zone, sub = config.subAreaOfHeight(Modules.Data:Reach())
    local strength = config.strengthShown(config.strengthKg(data))
    local function add(level)
        local height = config.heightAt(config.levelStart(level))
        local needed = config.perfectNeed(height) - strength
        table.insert(goals, {
            Height = height,
            Seconds = needed > 0 and config.liftSeconds(data, needed) or 0,
        })
    end
    if sub < 3 then
        add(config.subLevel(zone, sub + 1))
    end
    if zone < config.openZones() then
        add(config.subLevel(zone + 1, 1))
    end
    return goals
end

function Modules.Lift:SecondsToNext()
    local goal = self:Goals()[1]
    return goal and goal.Seconds or math.huge
end

function Modules.Lift:Tap()
    local hud = self:Hud()
    local bubble = hud and hud:FindFirstChild("Lift")
    local button = bubble and bubble:FindFirstChild("Button")
    if not button or button == self.LastTap then
        return
    end
    self.LastTap = button
    self.Shown += 1
    task.wait(LIFT.TapLowest + math.random() * LIFT.TapRandom)
    if button.Parent and self:IsActive() and Modules.Control:IsOn("Tap") then
        self.Taps += 1
        press(button.MouseButton1Down)
    end
end

function Modules.Lift:Run()
    if not self:IsActive() then
        local station = assert(self:Station(), "Your curl bar is missing")
        local goal = station:GetPivot().Position
        if Modules.Walk:Distance(goal) < LIFT.Outside then
            local area = Modules.Data:Plot():FindFirstChild("Area")
            local away = area and flat(area.Position - goal) or Vector3.zAxis
            Modules.Walk:To(goal + away.Unit * (LIFT.Outside + 2), 2)
            task.wait(0.9)
        end
        if not Modules.Walk:To(goal, 1.5) then
            return false
        end
        if not waitUntil(LIFT.StartSeconds, function()
            return self:IsActive()
        end) then
            return false
        end
    end
    while self:IsActive() and Modules.Plan:Wants("Lift") and not Modules.Control:IsInterrupted("Lift") do
        Modules.Control:Touch()
        task.wait(0.15)
    end
    self:Leave()
end

function Modules.Lift:Start()
    Root:Loop("Auto Tap Boost", 0.1, function()
        if Modules.Control:IsOn("Tap") and self:IsActive() then
            self:Tap()
        end
    end)
end

local THROW = {
    LuckyWait = 2,
    LuckyPause = 2.4,
    MenuSeconds = 25,
    ReadySeconds = 25,
    MeterSeconds = 9,
    EndSeconds = 60,
    Aims = {
        {0.78, 0.93, 0.985},
        {0.96, 0.76, 0.91},
        {1, 0.5, 0.7},
    },
    GiftLowest = 0.25,
    GiftRandom = 0.4,
    GraceSeconds = 3,
    BlockSeconds = 45,
    LuckySeconds = 240,
}

Modules.Throw.Count = 0
Modules.Throw.Perfect = 0
Modules.Throw.Gifts = 0
Modules.Throw.GiftsShown = 0
Modules.Throw.Seen = {}

function Modules.Throw:IsThrowing()
    return Game.State.run ~= nil or Modules.Skip:IsFlying() or LocalPlayer:GetAttribute("Tossing") == true
end

function Modules.Throw:IsBusy()
    return self:IsThrowing() or Game.State.hatching == true
end

function Modules.Throw:CanStart()
    return Game.Toss.canStart() == true
end

function Modules.Throw:Value()
    local view = Game.Runs.views[LocalPlayer.UserId]
    return view and view.meterM
end

function Modules.Throw:Aim()
    local roll = math.random()
    for _, aim in THROW.Aims do
        if roll <= aim[1] then
            return aim[2] + math.random() * (aim[3] - aim[2])
        end
    end
end

function Modules.Throw:WantsLucky()
    if not Modules.Control:IsOn("Lucky") or Modules.Data:Number("LuckyThrows") < 1 then
        return false
    end
    return not Modules.Control:IsOn("Lift") or Modules.Lift:SecondsToNext() > THROW.LuckySeconds
end

function Modules.Throw:UseLucky()
    for _, button in LocalPlayer.PlayerGui:GetDescendants() do
        if button.Name == "SuperTossButton" then
            local body = button:FindFirstChild("Body")
            local target = body and body:FindFirstChild("HitArea")
            if target and Modules.Data:Number("LuckyThrows") >= 1 then
                press(target.Activated)
                return waitUntil(THROW.LuckyWait, function()
                    return Game.State.run ~= nil and Game.State.run.lucky == true
                end)
            end
        end
    end
    return false
end

function Modules.Throw:Stop()
    local isLucky = false
    if self:WantsLucky() then
        task.wait(0.7 + math.random() * 0.4)
        isLucky = self:UseLucky()
    end
    if isLucky then
        task.wait(THROW.LuckyPause + math.random() * 0.6)
        Game.Meter.stopNow()
        return
    end
    local target = self:Aim()
    local waits = Game.Config.meterHalf() * 2 * math.random(0, 1) + 0.4
    local startedAt = os.clock()
    local last = self:Value() or 0
    while Game.Meter.isOpen() and os.clock() - startedAt < THROW.MeterSeconds do
        task.wait()
        local value = self:Value() or last
        if os.clock() - startedAt >= waits and value > last and value >= target then
            Game.Meter.stopNow()
            return
        end
        last = value
    end
    Game.Meter.stopNow()
end

function Modules.Throw:TapGift()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("TossPresents")
    for _, button in gui and gui:GetDescendants() or {} do
        if button.Name == "Button" and button:IsA("TextButton") then
            local holder = button.Parent
            local gift = button:FindFirstAncestorWhichIsA("Frame")
            while gift and gift.Parent ~= gui do
                gift = gift.Parent
            end
            while holder and holder ~= gui and (not holder:IsA("GuiObject") or holder.Visible) do
                holder = holder.Parent
            end
            local name = gift and gift.Name
            if holder == gui and name and not self.Seen[name] then
                self.Seen[name] = true
                self.GiftsShown += 1
                task.wait(THROW.GiftLowest + math.random() * THROW.GiftRandom)
                if button.Parent and gift.Visible and gift.Name == name and Modules.Control:IsOn("Gifts") then
                    local center = button.AbsolutePosition + button.AbsoluteSize / 2
                    self.Gifts += 1
                    press(button.InputBegan, {
                        UserInputType = Enum.UserInputType.MouseButton1,
                        UserInputState = Enum.UserInputState.Begin,
                        Position = Vector3.new(center.X, center.Y, 0),
                    })
                end
                return
            end
        end
    end
end

function Modules.Throw:IsFree()
    local quietAt = os.clock()
    while Modules.Control:IsOn("Throw") and Modules.Character:IsAlive() do
        if self:CanStart() then
            return true
        end
        if self:IsBusy() then
            quietAt = os.clock()
            Modules.Control:Touch()
        elseif os.clock() - quietAt > THROW.ReadySeconds then
            Modules.Plan.BlockedUntil = os.clock() + THROW.BlockSeconds
            return false
        end
        task.wait(0.05)
    end
    return false
end

function Modules.Throw:Follow(before)
    local deadline = os.clock() + THROW.EndSeconds
    local quietAt
    while os.clock() < deadline and Modules.Character:IsAlive() do
        local isCounted = Modules.Data:Number("Tosses") > before
        if self:IsBusy() then
            quietAt = nil
        elseif isCounted then
            return true
        else
            quietAt = quietAt or os.clock()
            if os.clock() - quietAt > THROW.GraceSeconds then
                return false
            end
        end
        task.wait(0.05)
    end
    return false
end

function Modules.Throw:Once()
    local isOpen = Game.State.run ~= nil and Game.Meter.isOpen()
    local before = Modules.Data:Number("Tosses")
    if not isOpen then
        Modules.Lift:Leave()
        if not self:IsFree() then
            return false
        end
        Modules.Control:Rest()
        pause()
        before = Modules.Data:Number("Tosses")
        if not self:CanStart() or not Game.Toss.begin() then
            return false
        end
    end
    if not waitUntil(3, Game.Meter.isOpen) then
        return false
    end
    self:Stop()
    return self:Follow(before)
end

function Modules.Throw:Run()
    while Modules.Plan:Wants("Throw") and not Modules.Control:IsInterrupted("Throw") do
        if not self:Once() then
            return false
        end
        Modules.Control:Touch()
    end
end

function Modules.Throw:Start()
    self.InputAt = os.clock()
    Root:Connect(Services.UserInputService.InputBegan, function()
        self.InputAt = os.clock()
    end)
    Root:Loop("Auto Tap Presents", 0.05, function()
        if Modules.Control:IsOn("Gifts") and (Game.State.run or Modules.Skip:IsFlying()) then
            self:TapGift()
        end
    end)
    Root:Connect(Game.Net.Note.OnClientEvent, function(kind, info)
        if kind == "tossed" then
            self.Seen = {}
        end
        if kind == "tossed" and type(info) == "table" and info.h then
            self.Count += 1
            self.Flight = tonumber(info.flight) or self.Flight
            self.Height = info.h
            if (info.m or 0) >= 0.92 then
                self.Perfect += 1
            end
        elseif kind == "placed" and type(info) == "table" and info.egg then
            self.Last = Modules.Data:PetTitle({
                e = info.egg,
                k = info.kind,
                m = info.mut,
            })
        end
    end)
end

local KEEP_FOLDER = "Silence"

function Modules.Keeper:Path()
    return `{KEEP_FOLDER}/ThrowAnEgg-{LocalPlayer.UserId}.json`
end

function Modules.Keeper:Read()
    if not self.Values then
        local success, values = pcall(function()
            return isfile(self:Path()) and Services.HttpService:JSONDecode(readfile(self:Path()))
        end)
        self.Values = success and type(values) == "table" and values or {}
    end
    return self.Values
end

function Modules.Keeper:Write(name, value)
    local values = self:Read()
    values[name] = value
    pcall(function()
        if next(values) == nil then
            if isfile(self:Path()) then
                delfile(self:Path())
            end
            return
        end
        if not isfolder(KEEP_FOLDER) then
            makefolder(KEEP_FOLDER)
        end
        writefile(self:Path(), Services.HttpService:JSONEncode(values))
    end)
end

function Modules.Keeper:Choose(name, value)
    local settings = Game.State.settings
    local current = settings and settings.get(name)
    if current == nil then
        return
    end
    if current ~= value then
        self:Write(name, {
            Before = current,
            Ours = value,
        })
        settings.choose(name, value)
    end
end

function Modules.Keeper:Restore(name)
    local settings = Game.State.settings
    local kept = self:Read()[name]
    if not settings or type(kept) ~= "table" then
        return
    end
    if settings.get(name) == kept.Ours then
        settings.choose(name, kept.Before)
    end
    self:Write(name, nil)
end

local SKIP = {
    HoldSeconds = 45,
    GiftLife = 1.8,
    GiftSlack = 0.6,
    Setting = "SkipWeakHatch",
    Delay = 0.65,
}

Modules.Skip.Scope = Scope.new(Root)
Modules.Skip.View = { state = "air" }

function Modules.Skip:Upvalues()
    local read = debug.getupvalues or getupvalues
    if type(read) ~= "function" or type(Game.Toss.replayEnd) ~= "function" then
        return nil
    end
    for _, value in read(Game.Toss.replayEnd) do
        if type(value) == "function" and debug.info(value, "n") == "endRun" then
            return value, read(value)
        end
    end
    return nil
end

function Modules.Skip:IsFlying()
    return self.HoldUntil ~= nil and os.clock() < self.HoldUntil
end

function Modules.Skip:Hold(seconds)
    self.HoldUntil = os.clock() + seconds
    Game.State.againHold = self.HoldUntil
end

function Modules.Skip:Release()
    if self.HoldUntil then
        if Game.State.againHold == self.HoldUntil then
            Game.State.againHold = nil
        end
        self.HoldUntil = nil
    end
end

function Modules.Skip:FreeCamera()
    local _, values = self:Upvalues()
    for _, value in values or {} do
        if type(value) == "table" and rawget(value, "startCF") and rawget(value, "occluders") and not value.exitT then
            value.exitFrom = workspace.CurrentCamera.CFrame
            value.exitT = os.clock()
        end
    end
    Game.Reveal.letterbox(false)
end

function Modules.Skip:ShowGifts(info)
    local gifts = info.presents
    local plan = type(gifts) == "table" and gifts.plan
    if type(plan) ~= "table" or #plan == 0 or not tonumber(info.at) then
        return
    end
    self.GiftsUntil = info.at + math.max(table.unpack(plan)) + (tonumber(gifts.life) or SKIP.GiftLife) + SKIP.GiftSlack
    Game.Presents.begin(info)
end

function Modules.Skip:ShowView()
    if self.GiftsUntil and self:IsFlying() and workspace:GetServerTimeNow() < self.GiftsUntil then
        if not Game.Runs.views[LocalPlayer.UserId] then
            Game.Runs.views[LocalPlayer.UserId] = self.View
        end
    else
        self.GiftsUntil = nil
    end
end

function Modules.Skip:HideView()
    if Game.Runs.views[LocalPlayer.UserId] == self.View then
        Game.Runs.views[LocalPlayer.UserId] = nil
    end
end

function Modules.Skip:Finish(info)
    local finish = self:Upvalues()
    if finish then
        self:Hold(SKIP.HoldSeconds)
        finish("cashout")
        self:ShowGifts(info)
    end
end

function Modules.Skip:Step()
    local run = Game.State.run
    if not run or run.auto or Modules.Data:IsTeaching() then
        self.Seen = nil
        return
    end
    if run ~= self.Seen then
        self.Seen = run
        self:FreeCamera()
    end
end

function Modules.Skip:Answer(kind, info)
    if type(info) ~= "table" then
        return
    end
    if kind == "tossed" then
        local run = Game.State.run
        if run and run == self.Seen and not run.auto then
            self.LandAt = info.at and info.flight and info.at + info.flight or nil
            task.wait()
            self:Finish(info)
        end
        return
    end
    if not self:IsFlying() then
        return
    end
    if kind == "runEnd" then
        self:Release()
    elseif kind == "opened" then
        task.wait(math.max((self.LandAt or 0) - workspace:GetServerTimeNow(), 0.1))
        Game.Reveal.unveil()
        if not Game.SkipRules or not Game.SkipRules.quiet(info, Game.SkipRules.ALL) then
            return
        end
        task.wait(SKIP.Delay)
        if self:IsFlying() then
            send("skipShow")
        end
    end
end

function Modules.Skip:SetEnabled(enabled)
    self.Scope:Clean()
    self.Enabled = enabled
    if not enabled then
        Modules.Keeper:Restore(SKIP.Setting)
        return
    end
    if not self:Upvalues() then
        Modules.Errors:Report("Skip Animation", "Your executor does not allow it")
        return
    end
    if Game.SkipRules then
        Modules.Keeper:Choose(SKIP.Setting, Game.SkipRules.ALL)
        self.Scope:Add(function()
            Modules.Keeper:Restore(SKIP.Setting)
        end)
    end
    local showName, hideName = "SilenceThrowAnEggShow", "SilenceThrowAnEggHide"
    Services.RunService:BindToRenderStep(showName, Enum.RenderPriority.Last.Value, function()
        self:ShowView()
    end)
    Services.RunService:BindToRenderStep(hideName, Enum.RenderPriority.First.Value, function()
        self:HideView()
    end)
    self.Scope:Add(function()
        Services.RunService:UnbindFromRenderStep(showName)
        Services.RunService:UnbindFromRenderStep(hideName)
        self.GiftsUntil = nil
        self:HideView()
        self:Release()
    end)
    self.Scope:Connect(Services.RunService.Heartbeat, function()
        Modules.Errors:Guard("Skip Animation", self.Step, self)
    end)
    self.Scope:Connect(Game.Net.Note.OnClientEvent, function(...)
        Modules.Errors:Guard("Skip Animation", self.Answer, self, ...)
    end)
    self.Scope:Connect(Game.Net.Fx.OnClientEvent, function(kind, user)
        if kind == "end" and user == LocalPlayer.UserId then
            self:Release()
        end
    end)
end

local ADS = {
    Screens = {
        "TossOffers",
        "TossLastChance",
        "TossCashBanner",
        "TossPairOut",
        "TossRainbow",
        "TossLikeReminder",
    },
    Parts = {
        TossAdBoost = "Spot",
    },
    World = "RowShow",
    Stand = "DropStandLocal",
}

Modules.Ads.Scope = Scope.new(Root)

function Modules.Ads:SetHidden(hidden)
    self.Scope:Clean()
    if not hidden then
        return
    end
    local gui = LocalPlayer.PlayerGui
    local taken = {}
    local isActive = true
    local function take(instance)
        if taken[instance] == nil then
            taken[instance] = instance.Parent
        end
        instance.Parent = nil
    end
    self.Scope:Add(function()
        isActive = false
        for instance, parent in taken do
            pcall(function()
                if parent.Parent or parent == workspace then
                    instance.Parent = parent
                end
            end)
        end
    end)
    local function later(callback)
        return function(instance)
            task.defer(function()
                if isActive then
                    Modules.Errors:Guard("Remove Ads", callback, instance)
                end
            end)
        end
    end
    local function checkScreen(screen)
        if table.find(ADS.Screens, screen.Name) then
            self.Scope:Override(screen, "Enabled", false)
        end
        local part = ADS.Parts[screen.Name] and screen:WaitForChild(ADS.Parts[screen.Name], 5)
        if part and isActive then
            take(part)
        end
    end
    local function checkWorld(instance)
        if instance.Parent ~= workspace then
            return
        end
        if instance.Name == ADS.World then
            take(instance)
        elseif instance.Name == ADS.Stand then
            self.Scope:Connect(instance.ChildAdded, later(take))
            for _, child in instance:GetChildren() do
                take(child)
            end
        end
    end
    self.Scope:Connect(gui.ChildAdded, later(checkScreen))
    self.Scope:Connect(workspace.ChildAdded, later(checkWorld))
    for _, screen in gui:GetChildren() do
        later(checkScreen)(screen)
    end
    for _, instance in workspace:GetChildren() do
        later(checkWorld)(instance)
    end
end

local PLAN = {
    HoldSeconds = 40,
    FlightSeconds = 8,
    RestSeconds = 6,
    EventFactor = 1.5,
    LowestGain = 1e-6,
    CacheSeconds = 5,
}

Modules.Plan.ChangedAt = -math.huge
Modules.Plan.RatesAt = -math.huge

Modules.Plan.BlockedUntil = 0

function Modules.Plan:IsEventRunning()
    local config = Game.Config
    return config.meteorShower() == true or config.blizzardStorm() == true
end

function Modules.Plan:Mutations(luck)
    local config = Game.Config
    local list, rest = {}, 1
    for index = math.min(config.tierTop(), #config.Mutations), 1, -1 do
        local mutation = config.Mutations[index]
        if luck >= (mutation.minLuck or 0) then
            local chance = math.min(mutation.weight * luck ^ config.MUT_LUCK_POWER / 1000, rest)
            rest -= chance
            table.insert(list, {
                Chance = chance,
                Factor = config.mutationMult(index),
            })
        end
    end
    table.insert(list, {
        Chance = rest,
        Factor = 1,
    })
    return list
end

function Modules.Plan:ThrowGain(reach)
    local config, data = Game.Config, Modules.Data:Get()
    local egg = config.eggIndexForHeight(reach)
    local weakest = Modules.Data:Weakest()
    local luck = math.max(Game.Quests.typicalLuck(data), 1)
    local odds = config.trueOdds(egg, luck, config.tossSub(egg, reach))
    local mutations = self:Mutations(luck)
    local gain = 0
    for kind in config.Eggs[egg].pets do
        local income = config.petIncome(data, egg, kind)
        for _, mutation in mutations do
            gain += (odds[kind] or 0) * mutation.Chance * math.max(income * mutation.Factor - weakest, 0)
        end
    end
    return gain
end

function Modules.Plan:Rates(income)
    if os.clock() - self.RatesAt < PLAN.CacheSeconds then
        return self.ThrowRate, self.LiftRate
    end
    local gain = self:ThrowGain(Modules.Data:Reach())
    local lift = 0
    for _, goal in Modules.Lift:Goals() do
        local better = self:ThrowGain(goal.Height)
        if better > gain then
            lift = math.max(lift, math.log(better / math.max(gain, income * PLAN.LowestGain)) / math.max(goal.Seconds, 1))
        end
    end
    self.ThrowRate = gain / income / ((Modules.Throw.Flight or PLAN.FlightSeconds) + PLAN.RestSeconds)
    self.LiftRate = lift
    self.RatesAt = os.clock()
    return self.ThrowRate, self.LiftRate
end

function Modules.Plan:Prefer()
    local data = Modules.Data
    if data:IsTeaching() then
        local _, used = data:Weakest()
        return used > 0 and data:Number("Strength") <= Game.Config.START_STRENGTH and "Lift" or "Throw"
    end
    if Modules.Lift:IsCapped() then
        return "Throw"
    end
    local income = Game.Config.baseRate(data:Get())
    if income <= 0 then
        return "Throw"
    end
    local throw, lift = self:Rates(income)
    if self:IsEventRunning() then
        throw *= PLAN.EventFactor
    end
    return throw > lift and "Throw" or "Lift"
end

function Modules.Plan:Wants(key)
    if not Modules.Control:IsOn(key) then
        return false
    end
    if key == "Throw" and Game.Config.bagFull(Modules.Data:Get()) then
        return false
    end
    local canLift = Modules.Lift:Station() ~= nil
    if key == "Lift" and not canLift then
        return false
    end
    local other = key == "Throw" and "Lift" or "Throw"
    if not Modules.Control:IsOn(other) or other == "Lift" and not canLift then
        return true
    end
    if os.clock() < self.BlockedUntil and not Modules.Data:IsTeaching() then
        return key == "Lift"
    end
    if other == "Throw" and Game.Config.bagFull(Modules.Data:Get()) then
        return true
    end
    if Modules.Data:IsTeaching() or os.clock() - self.ChangedAt > PLAN.HoldSeconds then
        local choice = self:Prefer()
        if choice ~= self.Choice then
            self.Choice = choice
            self.ChangedAt = os.clock()
        end
    end
    return self.Choice == key
end

local PLACE = {
    Reach = 12,
    HoldSeconds = 4,
}

Modules.Control:Add({
    Key = "Equip",
    Name = "Auto Equip Best",
    Ready = function()
        if not Modules.Data:IsTeaching() or Modules.Throw:IsBusy() then
            return false
        end
        local _, used = Modules.Data:Weakest()
        return used == 0 and #Modules.Data:BagPets() > 0
    end,
    Run = function()
        local pet = Modules.Data:BagPets()[1]
        local area = Modules.Data:Plot():FindFirstChild("Area")
        if not area or not Modules.Walk:To(area.Position, PLACE.Reach) then
            return false
        end
        local function held()
            return Modules.Character.Model:FindFirstChildWhichIsA("Tool")
        end
        if not held() then
            send("hold", pet.id)
            if not waitUntil(PLACE.HoldSeconds, held) then
                return false
            end
        end
        pause()
        held():Activate()
        return waitUntil(PLACE.HoldSeconds, function()
            local _, used = Modules.Data:Weakest()
            return used > 0
        end)
    end,
})

local STAND = {
    PopSeconds = 10,
    RetrySeconds = 60,
    Reach = 5,
}

Modules.FreeEgg.Opened = 0
Modules.FreeEgg.NextAt = 0

function Modules.FreeEgg:Prompt()
    local folder = workspace:FindFirstChild("FreeEggs")
    local prompt = folder and folder:FindFirstChild("OpenFreeEgg", true)
    return prompt
end

Modules.Control:Add({
    Key = "FreeEgg",
    Name = "Auto Open Free Egg",
    Ready = function()
        if not Game.FreeEgg or os.clock() < Modules.FreeEgg.NextAt or Modules.Data:IsTeaching() or Modules.Throw:IsBusy() then
            return false
        end
        if Game.Config.bagFull(Modules.Data:Get()) then
            return false
        end
        return Game.FreeEgg.state(Modules.Data:Get().FreeEgg, workspace:GetServerTimeNow()) == "ready" and Modules.FreeEgg:Prompt() ~= nil
    end,
    Run = function()
        Modules.FreeEgg.NextAt = os.clock() + STAND.RetrySeconds
        local prompt = Modules.FreeEgg:Prompt()
        local before = Modules.Data:Get().FreeEgg.Due
        if not prompt or not Modules.Walk:To(prompt.Parent.Position, STAND.Reach) then
            return false
        end
        if not waitUntil(STAND.PopSeconds, function()
            return prompt.Enabled
        end) then
            return false
        end
        pause()
        if type(fireproximityprompt) == "function" then
            fireproximityprompt(prompt)
        else
            send("freeEgg")
        end
        if not waitUntil(6, function()
            local state = Modules.Data:Get().FreeEgg
            return state and state.Due ~= before
        end) then
            return false
        end
        Modules.FreeEgg.Opened += 1
        task.wait(1)
        waitUntil(20, function()
            return not Game.State.hatching
        end)
    end,
})

Modules.Control:Add({
    Key = "Throw",
    Name = "Auto Throw",
    Ready = function()
        return Modules.Plan:Wants("Throw")
    end,
    Detail = function()
        return Modules.Throw.Last
    end,
    Run = function()
        return Modules.Throw:Run()
    end,
})

Modules.Control:Add({
    Key = "Lift",
    Name = "Auto Lift",
    Ready = function()
        return not Modules.Throw:IsBusy() and Modules.Plan:Wants("Lift")
    end,
    Run = function()
        return Modules.Lift:Run()
    end,
})

Modules.Control:AddTask({
    Key = "Throw",
    Name = "Auto Throw",
    Interval = 3,
    Run = function()
        local screen = LocalPlayer.PlayerGui:FindFirstChild("TossWelcome")
        local window = screen and screen:FindFirstChild("Welcome")
        local button = window and window.Visible and window:FindFirstChild("Claim")
        if button then
            pause()
            press(button.Activated)
        elseif Game.State.menuOpen and os.clock() - Modules.Throw.InputAt > THROW.MenuSeconds and Game.State.closeWindows then
            Game.State.closeWindows()
        end
    end,
})

local PETS = {
    EquipSeconds = 6,
    FailSeconds = 60,
    Numbered = 10000,
    Few = 10,
    Common = {
        gold = true,
        diamond = true,
    },
}

Modules.Pets.Rarities = nil
Modules.Pets.KeepMutated = false
Modules.Pets.Sold = 0

function Modules.Pets:IsBusy()
    return Modules.Throw:IsBusy() or Game.State.trading == true or Modules.Data:IsTeaching()
end

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 2,
    Run = function()
        if Modules.Pets:IsBusy() or #Modules.Data:BagPets() == 0 then
            return
        end
        for _, entry in Game.SellPlan.make(Modules.Data:Get(), Game.State.bagVeil).pets do
            if entry.keep == "best" or entry.keep == "heart" and entry.best and not entry.line then
                local before = #Modules.Data:BagPets()
                local income = Game.Config.baseRate(Modules.Data:Get())
                pause()
                if Modules.Pets:IsBusy() then
                    return
                end
                send("equipBest")
                local isDone = waitUntil(3, function()
                    return #Modules.Data:BagPets() ~= before or Game.Config.baseRate(Modules.Data:Get()) ~= income
                end)
                Modules.Plan.RatesAt = -math.huge
                return isDone and PETS.EquipSeconds or PETS.FailSeconds
            end
        end
    end,
})

function Modules.Pets:IsUnique(item)
    local exists = Game.Exists
    local number = tonumber(item.n)
    if number and number >= 1 and number < (exists.NUMBERED or PETS.Numbered) then
        return true
    end
    local left = exists.count(exists.key(item))
    return left ~= nil and left <= (Game.Treasure and Game.Treasure.FEW or PETS.Few)
end

function Modules.Pets:Spare()
    if not Game.Exists then
        return {}
    end
    local data = Modules.Data:Get()
    local plan = Game.SellPlan.make(data, Game.State.bagVeil)
    local ids, found = {}, {}
    for _, entry in plan.pets do
        local pet = not entry.keep and not entry.line and not entry.bought and Game.Config.petDef(entry.it.e, entry.it.k)
        local mutation = pet and Game.Config.Mutations[Game.Config.mutBase(entry.it.m)]
        local isCoated = pet and Game.Config.coat(entry.it.m) > 0
        local isMutated = mutation ~= nil or isCoated
        local isKept = isMutated and (self.KeepMutated or mutation and not PETS.Common[mutation.id])
        if pet and not isKept and not self:IsUnique(entry.it) and (self.Rarities == nil or self.Rarities[pet.rarity]) and table.find(Game.SellPlan.AUTO, pet.rarity) then
            table.insert(ids, entry.it.id)
        end
    end
    if Game.Treasure and #ids > 0 then
        for _, entry in Game.Treasure.find(data, ids, {}) do
            found[entry.id] = true
        end
    end
    for index = #ids, 1, -1 do
        if found[ids[index]] then
            table.remove(ids, index)
        end
    end
    return ids
end

Modules.Control:AddTask({
    Key = "Sell",
    Name = "Auto Sell",
    Interval = 8,
    Run = function()
        if Modules.Pets:IsBusy() then
            return 2
        end
        if #Modules.Pets:Spare() == 0 then
            return
        end
        task.wait(1 + math.random())
        local ids = Modules.Pets:IsBusy() and {} or Modules.Pets:Spare()
        if #ids == 0 then
            return 2
        end
        Modules.Control:Mark()
        local before = #Modules.Data:BagPets()
        Game.SellWarn.send({
            ids = ids,
        })
        if waitUntil(4, function()
            return #Modules.Data:BagPets() < before
        end) then
            Modules.Pets.Sold += before - #Modules.Data:BagPets()
            return 15 + math.random() * 10
        end
        return 60
    end,
})

local UPGRADES = {
    SlotShare = 0.25,
    SlotSeconds = 900,
    FailSeconds = 30,
}

Modules.Upgrades.Bought = 0

function Modules.Upgrades:Buy(before, count, ...)
    send(...)
    if waitUntil(3, function()
        return count() ~= before
    end) then
        self.Bought += 1
        return 1 + math.random()
    end
    return UPGRADES.FailSeconds
end

Modules.Control:AddTask({
    Key = "Bar",
    Name = "Auto Buy Curl Bar",
    Interval = 2,
    Run = function()
        local data = Modules.Data:Get()
        if Modules.Data:IsTeaching() then
            return
        end
        local tier = Game.Config.benchTier(data)
        local bar = Game.Config.nextBar(tier)
        if not bar or Game.Config.barLocked(data, tier + 1) or (data.Cash or 0) < (bar.cost or math.huge) then
            return
        end
        return Modules.Upgrades:Buy(tier, function()
            return Game.Config.benchTier(Modules.Data:Get())
        end, "upgrade", "Bench")
    end,
})

Modules.Control:AddTask({
    Key = "Trail",
    Name = "Auto Buy Trail",
    Interval = 2,
    Run = function()
        local data, trails = Modules.Data:Get(), Game.Trails
        if Modules.Data:IsTeaching() then
            return
        end
        local trail = trails.nextToBuy(data)
        if trail and (trail.cost or 0) > 0 and not trail.pass then
            return Modules.Upgrades:Buy(false, function()
                return trails.owns(Modules.Data:Get(), trail.id) == true
            end, "trail", {
                id = trail.id,
            })
        end
        local best = trails.best(data)
        if best and not best.pass and trails.mult(data) < trails.multOf(data, best) then
            send("trail", {
                id = best.id,
            })
            return 20
        end
    end,
})

Modules.Control:AddTask({
    Key = "Slot",
    Name = "Auto Buy Pen Slot",
    Interval = 3,
    Run = function()
        local data, config = Modules.Data:Get(), Game.Config
        local slots = data.Slots or config.START_SLOTS
        if slots >= config.CASH_SLOTS or Modules.Lift:IsActive() or Modules.Data:IsTeaching() then
            return
        end
        local _, used = Modules.Data:Weakest()
        local cost = config.slotCost(slots + 1)
        if used < slots or (data.Cash or 0) < cost then
            return
        end
        local average = config.baseRate(data) / math.max(used, 1)
        if cost > data.Cash * UPGRADES.SlotShare and cost > average * UPGRADES.SlotSeconds then
            return
        end
        return Modules.Upgrades:Buy(slots, function()
            return Modules.Data:Get().Slots or config.START_SLOTS
        end, "unlock")
    end,
})

Modules.Rewards.Claimed = 0
Modules.Rewards.Asked = {}

function Modules.Rewards:Claim(key, ...)
    if (self.Asked[key] or 0) > os.clock() then
        return false
    end
    self.Asked[key] = os.clock() + 120
    send(...)
    self.Claimed += 1
    return true
end

local function timezone()
    return Game.Daily.tzOf(Modules.Data:Get(), os.time() - os.time(os.date("!*t")))
end

Modules.Control:AddTask({
    Key = "Daily",
    Name = "Auto Claim Daily Reward",
    Interval = 15,
    Run = function()
        if not Game.Daily or Modules.Data:IsTeaching() then
            return
        end
        local _, isReady = Game.Daily.state(Modules.Data:Get(), workspace:GetServerTimeNow(), timezone())
        if isReady then
            Modules.Rewards:Claim("daily", "daily")
        end
    end,
})

Modules.Control:AddTask({
    Key = "Quests",
    Name = "Auto Claim Quests",
    Interval = 5,
    Run = function()
        local data, rewards = Modules.Data:Get(), Modules.Rewards
        if Modules.Data:IsTeaching() then
            return
        end
        local wait = 2 + math.random()
        local daily = data.DailyQuest
        if type(daily) == "table" and daily.V == Game.Quests.V then
            for index = 1, Game.Quests.SLOTS do
                if Game.Quests.canClaim(daily, index) and rewards:Claim(`daily{daily.On}/{index}`, "dailyQuest", {
                    cmd = "claim",
                    i = index,
                    on = daily.On,
                    id = daily.Ids[index],
                }) then
                    return wait
                end
            end
        end
        local week = data.QuestWeek
        if Game.Week and type(week) == "table" and week.V == Game.Week.V then
            for index = 1, Game.Week.COUNT do
                if Game.Week.canClaim(week, index) and rewards:Claim(`week{week.W}/{index}`, "questWeek", {
                    cmd = "week",
                    i = index,
                    w = week.W,
                }) then
                    return wait
                end
            end
            for index in Game.Week.Gifts do
                if Game.Week.canTake(week, index) and rewards:Claim(`gift{week.W}/{index}`, "questWeek", {
                    cmd = "gift",
                    i = index,
                    w = week.W,
                }) then
                    return wait
                end
            end
        end
        for _, row in Game.Goals and Game.Goals.Rows or {} do
            local goal = Game.Goals.look(data, row)
            if goal.done and goal.i and rewards:Claim(`goal{row.id}/{goal.i}`, "questWeek", {
                cmd = "goal",
                id = row.id,
                n = goal.i,
            }) then
                return wait
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Index",
    Name = "Auto Claim Index",
    Interval = 10,
    Run = function()
        if Modules.Data:IsTeaching() or Modules.Pets:IsBusy() then
            return
        end
        if Game.Config.indexWaiting(Modules.Data:Get()) > 0 then
            send("indexClaim", "all")
            Modules.Rewards.Claimed += 1
            return 30
        end
    end,
})

Modules.Control:AddTask({
    Key = "Pack",
    Name = "Auto Claim Free Pack",
    Interval = 20,
    Run = function()
        local pack = Modules.Data:Get().Forever
        if not Game.Forever or type(pack) ~= "table" or Modules.Data:IsTeaching() then
            return
        end
        if Game.Forever.claimable(pack, workspace:GetServerTimeNow()) then
            Modules.Rewards:Claim(`pack{pack.Step}`, "forever", "claim")
        end
    end,
})

local CODES = {
    List = {"YINYANG", "130KLIKES"},
    WaitSeconds = 4,
}

Modules.Codes.Tried = {}
Modules.Codes.Redeemed = 0

function Modules.Codes:List()
    local codes = table.clone(CODES.List)
    for _, text in {LocalPlayer:GetAttribute("NewCodes"), workspace:GetAttribute("LiveCode")} do
        for code in string.gmatch(tostring(text), "[%w_]+") do
            if not table.find(codes, code) then
                table.insert(codes, code)
            end
        end
    end
    return codes
end

function Modules.Codes:Start()
    Root:Connect(Game.Net.Note.OnClientEvent, function(kind, answer)
        if kind == "code" then
            self.Redeemed += answer == "ok" and 1 or 0
        end
    end)
end

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if Modules.Data:IsTeaching() then
            return 10
        end
        for _, code in Modules.Codes:List() do
            if not Modules.Codes.Tried[code] then
                Modules.Codes.Tried[code] = true
                send("code", code)
                return CODES.WaitSeconds + math.random() * 2
            end
        end
    end,
})

local LAG = {
    BackgroundFps = 15,
    Setting = "ShowOtherPets",
}

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        Modules.Keeper:Restore(LAG.Setting)
        return
    end
    Modules.Keeper:Choose(LAG.Setting, false)
    self.Scope:Add(function()
        Modules.Keeper:Restore(LAG.Setting)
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
            Strength = Modules.Data:Strength(),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:StrengthPerSecond()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At == first.At then
        return 0
    end
    return math.max((last.Strength - first.Strength) / (last.At - first.At), 0)
end

function Modules.Stats:NextArena()
    local config, zone = Game.Config, Modules.Data:Area()
    local rate = self:StrengthPerSecond()
    if zone >= config.openZones() or rate <= 0 then
        return math.huge
    end
    local needed = config.perfectNeed(config.heightAt(config.levelStart(config.subLevel(zone + 1, 1))))
    return math.max(needed - config.strengthShown(config.strengthKg(Modules.Data:Get())), 0) / rate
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
    ["Auto Throw"] = "auto farm, toss, egg, perfect, meter, hatch, space",
    ["Auto Tap Presents"] = "gifts, luck, x2, multiplier, flight",
    ["Use Lucky Throws"] = "luck, lucky toss, clover, super",
    ["Skip Animation"] = "fast, cutscene, camera, effects, no animation, instant, hatch",
    ["Remove Ads"] = "advertisement, robux, offers, starter pack, shop stands, popup",
    ["Auto Lift"] = "strength, curl, bench, gym, train, muscle, afk",
    ["Auto Tap Boost"] = "2x, bubble, double, strength",
    ["Auto Equip Best"] = "pets, place, income, pen",
    ["Auto Sell"] = "pets, cash, money, inventory, bag",
    ["Rarities"] = "common, rare, epic, legendary, mythic, filter",
    ["Keep Mutated"] = "mutation, gold, diamond, frozen, meteor, protect, lock",
    ["Auto Buy Curl Bar"] = "bench, weight, strength, upgrade",
    ["Auto Buy Trail"] = "strength, multiplier, boost, shop",
    ["Auto Buy Pen Slot"] = "plot, space, unlock, pets, more",
    ["Auto Open Free Egg"] = "stardust, stand, gift",
    ["Auto Claim Daily Reward"] = "login, streak, gift, calendar",
    ["Auto Claim Quests"] = "daily, weekly, goals, missions, reward",
    ["Auto Claim Index"] = "collection, pets, reward, collect",
    ["Auto Claim Free Pack"] = "forever pack, gift, reward",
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
    Description = `Throw An Egg V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "ThrowAnEgg",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/ThrowAnEgg/Languages/{}.json",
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
Modules.Throw:Start()
Modules.Lift:Start()
Modules.Codes:Start()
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
        Icon = "rocket",
        Color = COLORS.Orange,
    },
    {
        Title = "Pets",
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
    addSwitch(ThrowSection, "Auto Throw", "Throw", "egg", COLORS.Orange)
    addSwitch(ThrowSection, "Auto Tap Presents", "Gifts", "gift", COLORS.Red)
    addSwitch(ThrowSection, "Use Lucky Throws", "Lucky", "clover", COLORS.Green)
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
    Modules.Skip:SetEnabled(SkipSwitch:GetSaved() ~= false)

    local LiftSection = Tabs.Farming:Section({
        Title = "Lifting",
    })
    addSwitch(LiftSection, "Auto Lift", "Lift", "dumbbell", COLORS.Blue)
    addSwitch(LiftSection, "Auto Tap Boost", "Tap", "pointer", COLORS.Yellow)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local PetSection = Tabs.Pets:Section({
        Title = "Pets",
    })
    addSwitch(PetSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)

    local SellSection = Tabs.Pets:Section({
        Title = "Sell",
    })
    addSwitch(SellSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    SellSection:Dropdown({
        Title = "Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = Modules.Data:RarityTitles(),
        Default = Modules.Data:RarityTitles(),
        Multi = true,
        Callback = function(titles)
            Modules.Pets.Rarities = selected(titles)
        end,
    })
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
    addSwitch(UpgradeSection, "Auto Buy Curl Bar", "Bar", "dumbbell", COLORS.Blue)
    addSwitch(UpgradeSection, "Auto Buy Trail", "Trail", "footprints", COLORS.Purple)
    addSwitch(UpgradeSection, "Auto Buy Pen Slot", "Slot", "fence", COLORS.Green)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Open Free Egg", "FreeEgg", "egg", COLORS.Yellow)
    addSwitch(RewardSection, "Auto Claim Daily Reward", "Daily", "calendar-check", COLORS.Blue)
    addSwitch(RewardSection, "Auto Claim Quests", "Quests", "scroll-text", COLORS.Orange)
    addSwitch(RewardSection, "Auto Claim Index", "Index", "book-open", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Free Pack", "Pack", "package-open", COLORS.Cyan)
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
        {"Throws", "egg", COLORS.Orange},
        {"Perfect Throws", "target", COLORS.Green},
        {"Pets Sold", "banknote", COLORS.Green},
        {"Upgrades", "trending-up", COLORS.Blue},
        {"Last Pet", "paw-print", COLORS.Yellow},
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
        {"Strength", "dumbbell", COLORS.Blue},
        {"Strength per Second", "zap", COLORS.Yellow},
        {"Best Throw", "rocket", COLORS.Orange},
        {"Arena", "map", COLORS.Purple},
        {"Next Arena In", "clock", COLORS.Cyan},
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
        show(labels["Throws"], tostring(Modules.Throw.Count))
        show(labels["Perfect Throws"], tostring(Modules.Throw.Perfect))
        show(labels["Pets Sold"], tostring(Modules.Pets.Sold))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(labels["Last Pet"], Modules.Throw.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(data:Number("Cash")))
        show(labels["Money per Second"], number(data:Income()))
        show(labels["Strength"], number(data:Strength()))
        show(labels["Strength per Second"], number(Modules.Stats:StrengthPerSecond()))
        show(labels["Best Throw"], Game.Fmt.m(data:Number("Best")))
        local _, area = data:Area()
        show(labels["Arena"], area and area.name or "None")
        local seconds = Modules.Stats:NextArena()
        show(labels["Next Arena In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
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
    local LagSwitch = PerformanceSection:Switch({
        Title = "Smart Anti Lag",
        Icon = "cpu",
        Color = COLORS.Orange,
        Save = true,
        Callback = function(enabled)
            Modules.AntiLag:SetEnabled(enabled)
        end,
    })
    if not LagSwitch:GetSaved() then
        Modules.AntiLag:SetEnabled(false)
    end
    local AdsSwitch = PerformanceSection:Switch({
        Title = "Remove Ads",
        Icon = "megaphone-off",
        Color = COLORS.Red,
        Default = true,
        Save = true,
        Callback = function(hidden)
            Modules.Ads:SetHidden(hidden)
        end,
    })
    if AdsSwitch:GetSaved() ~= false then
        Modules.Ads:SetHidden(true)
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
