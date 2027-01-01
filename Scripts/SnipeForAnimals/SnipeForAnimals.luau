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
    ContextActionService = game:GetService("ContextActionService"),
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

if Environment.SilenceSnipeForAnimals then
    Environment.SilenceSnipeForAnimals:Destroy()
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
    if Environment.SilenceSnipeForAnimals == self then
        Environment.SilenceSnipeForAnimals = nil
    end
end

Environment.SilenceSnipeForAnimals = Script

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

if _G.SilenceSnipeForAnimalsRuntime then
    pcall(_G.SilenceSnipeForAnimalsRuntime.Destroy, _G.SilenceSnipeForAnimalsRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Control = {},
    Plan = {},
    Hunt = {},
    Shots = {},
    Pointer = {},
    Training = {},
    Guns = {},
    Eggs = {},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceSnipeForAnimals then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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
    Client = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client"),
}

local function clientModule(name)
    local success, result = Modules.Errors:Guard("Game", function()
        return requireModule(assert(Folders.Client:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`))
    end)
    return success and result or nil
end

local Game = {
    Clock = loadModule("Shared/Clock"),
    Reach = loadModule("Shared/ScopeReach"),
    Eggs = loadModule("Shared/Eggs"),
    Pets = loadModule("Shared/Pets"),
    Herd = loadModule("Shared/Herd"),
    Guns = loadModule("Shared/GunShop"),
    Dice = loadModule("Shared/Dice"),
    Station = loadModule("Shared/AfkStation"),
    Farm = loadModule("Shared/Farm"),
    Index = loadModule("Shared/AnimalIndex"),
    Inventory = clientModule("Inventory"),
    Scope = clientModule("Scope"),
    Shot = clientModule("ScopeShot"),
    Quests = findModule("Shared/Quests"),
}
Game.IsSupported = true
for _, name in {"Clock", "Reach", "Eggs", "Pets", "Herd", "Guns", "Dice", "Station", "Farm", "Index", "Inventory", "Scope"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local DICE = {
    normal = 3.5,
    gold = 4,
    rainbow = 4.5,
    void = 5,
    glitch = 5.5,
    christmas = 7,
}

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function send(name, ...)
    local remote = assert(Folders.Remotes:FindFirstChild(name), `{name} is missing`)
    remote:FireServer(...)
end

local function changed(name, seconds)
    local before = LocalPlayer:GetAttribute(name)
    return function()
        return waitUntil(seconds or 3, function()
            return LocalPlayer:GetAttribute(name) ~= before
        end)
    end
end

function Modules.Data:Number(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:IsReady()
    return LocalPlayer:GetAttribute("DataLoaded") == true and LocalPlayer:GetAttribute("Tutorial") ~= nil
end

function Modules.Data:Tutorial()
    return self:Number("Tutorial")
end

function Modules.Data:Pets()
    return Game.Inventory.state.Pets or {}
end

function Modules.Data:Stage()
    return Game.Reach.reached(self:Number("ScopePoints"))
end

function Modules.Data:Income()
    local success, boost = pcall(Game.Eggs.cashBoost, LocalPlayer, true)
    return self:Number("PetIncome") * (success and type(boost) == "number" and boost or 1)
end

function Modules.Data:Weakest()
    local weakest, used = math.huge, 0
    for _, pet in self:Pets() do
        if pet.Equipped then
            used += 1
            weakest = math.min(weakest, pet.Cash or 0)
        end
    end
    local limit = Game.Inventory.state.MaxEquipped or Game.Eggs.maxEquipped(LocalPlayer)
    return used < limit and 0 or weakest, used, limit
end

function Modules.Data:RarityTitles()
    local titles = {}
    for _, tier in Game.Eggs.TierOrder do
        if tier ~= "Event" and tier ~= "Scaled" then
            table.insert(titles, tier)
        end
    end
    return titles
end

function Modules.Data:IsEventRunning()
    return Services.ReplicatedStorage:GetAttribute("WorldEventActive") == true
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
    Modules.Training:Leave()
    Modules.Hunt:Leave()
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
                Modules.Hunt:Leave()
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

local HUNT = {
    LineSeconds = 8,
    AnswerSeconds = 2,
    SideLimit = 36,
    Margin = 3,
    SeenSeconds = 0.6,
    PatienceSeconds = 4,
    GoodSlot = 4,
    TopSlot = 7,
    NewBonus = 2,
    QuestBonus = 1.5,
    WaitSeconds = 0.6,
}

Modules.Hunt.Rarities = nil
Modules.Hunt.OnlyMutated = false
Modules.Hunt.Caught = 0
Modules.Hunt.LockedUntil = 0
Modules.Hunt.Skipped = {}
Modules.Hunt.Seen = setmetatable({}, {__mode = "k"})

function Modules.Hunt:Counter()
    Environment.SilenceSnipeShots = (Environment.SilenceSnipeShots or 0) + 1
    return Environment.SilenceSnipeShots
end

function Modules.Hunt:Line()
    for _, part in Services.CollectionService:GetTagged("ScopeZone") do
        if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
            return part
        end
    end
    return nil
end

function Modules.Hunt:IsOnLine()
    return LocalPlayer:GetAttribute("OnScopeLine") == true and Game.Scope.isActive() == true
end

function Modules.Hunt:Leave()
    if Game.Scope.isActive() then
        pcall(Game.Scope.exit)
        waitUntil(2, function()
            return not Modules.Character:IsAlive() or Modules.Character.Humanoid.WalkSpeed > 0
        end)
    end
end

function Modules.Hunt:Enter()
    if self:IsOnLine() then
        return true
    end
    local line = assert(self:Line(), "The shooting line is missing")
    Modules.Training:Leave()
    self:Leave()
    if LocalPlayer:GetAttribute("HeldPet") or LocalPlayer:GetAttribute("HeldEgg") then
        Game.Inventory.send("Hold", nil)
        pause()
    end
    local side = math.clamp(Modules.Character.Root.Position.X, line.Position.X - line.Size.X * 0.4, line.Position.X + line.Size.X * 0.4)
    local spot = Vector3.new(side, line.Position.Y, line.Position.Z)
    if LocalPlayer:GetAttribute("OnScopeLine") then
        Modules.Walk:To(spot + Vector3.new(0, 0, -line.Size.Z - 6), 2)
        waitUntil(2, function()
            return not LocalPlayer:GetAttribute("OnScopeLine")
        end)
    end
    Modules.Walk:To(spot, 2)
    return waitUntil(HUNT.LineSeconds, function()
        return self:IsOnLine() and not Game.Scope.inScene()
    end)
end

function Modules.Hunt:Value(name, mutation)
    self.Known = self.Known or {}
    local known = self.Known[name]
    if not known then
        local stage = Game.Eggs.stageOf(name)
        local place = Game.Eggs.place(name)
        known = {
            Cash = Game.Eggs.petCash(name) or 0,
            Stage = stage or 0,
            Place = type(place) == "number" and place or 0,
            Tier = Game.Eggs.tierOf(name),
        }
        self.Known[name] = known
    end
    return known.Cash * Game.Pets.multiplier(mutation), known
end

function Modules.Hunt:IsWanted(name, mutation)
    if self.OnlyMutated and not mutation then
        return false
    end
    local _, known = self:Value(name, mutation)
    return self.Rarities == nil or self.Rarities[known.Tier] == true
end

function Modules.Hunt:QuestMatches(name, mutation)
    local slots = Modules.Quests:Open()
    local _, known = self:Value(name, mutation)
    for _, slot in slots do
        local success, counts = pcall(Game.Quests.counts, slot, {
            animal = name,
            mutation = mutation,
            scale = 1,
            stage = Game.Reach.stageName(known.Stage),
        })
        if success and type(counts) == "number" and counts > 0 then
            return true
        end
    end
    return false
end

function Modules.Hunt:Choose()
    local isFirst = Modules.Data:Tutorial() <= 1
    local unlocked = Game.Index.unlocked(LocalPlayer)
    local best, bestScore, bestKnown
    for _, model in workspace.HerdView:GetChildren() do
        local id = model:GetAttribute("HerdId")
        if id and not self.Skipped[id] then
            self.Seen[model] = self.Seen[model] or os.clock()
            local position = model:GetPivot().Position
            local isVisible = math.abs(position.X) < HUNT.SideLimit and os.clock() - self.Seen[model] > HUNT.SeenSeconds
            if isVisible and Game.Reach.canShoot(LocalPlayer, position.Z + HUNT.Margin) then
                local mutation = model:GetAttribute("Mutation")
                if isFirst or self:IsWanted(model.Name, mutation) then
                    local score, known = self:Value(model.Name, mutation)
                    if isFirst then
                        score = -score
                    else
                        score *= unlocked[model.Name] and 1 or HUNT.NewBonus
                        score *= self:QuestMatches(model.Name, mutation) and HUNT.QuestBonus or 1
                    end
                    if not best or score > bestScore then
                        best, bestScore, bestKnown = model, score, known
                    end
                end
            end
        end
    end
    return best, bestScore, bestKnown
end

function Modules.Hunt:IsGood(score)
    local stage = Modules.Data:Stage()
    local base = Game.Eggs.StageCash[stage] or Game.Eggs.StageCash[#Game.Eggs.StageCash]
    return score >= base * Game.Eggs.Position[HUNT.GoodSlot]
end

function Modules.Hunt:LockSeconds(kill)
    local success, seconds = pcall(function()
        return Game.Herd.killLockFor(false, kill.Dice, kill.IsLucky, kill.Scale, kill.Mutation, false)
    end)
    return success and type(seconds) == "number" and seconds or 8
end

local SHOTS = {
    Rate = 9,
    Zoom = -12,
    AimSeconds = 0.5,
    HitSeconds = 0.5,
    BackSeconds = 0.25,
}

function Modules.Shots:Begin(model)
    if not self.Enabled or not Game.Shot then
        return nil
    end
    local shot = Game.Shot.new()
    local scene = Game.Scope.scene("Shot", shot.drive)
    if not scene then
        return nil
    end
    local state = shot.s
    scene.onEnd(function()
        state.aborted = true
    end)
    state.mode = "aim"
    state.rate = SHOTS.Rate
    state.fovGoal = SHOTS.Zoom
    waitUntil(SHOTS.AimSeconds, function()
        if state.home and model.Parent then
            state.goal = CFrame.lookAt(state.home.Position, model:GetPivot().Position)
        end
        return scene.ended or not model.Parent
    end)
    return {
        Shot = shot,
        Scene = scene,
    }
end

function Modules.Shots:Copy(model)
    local archivable = model.Archivable
    model.Archivable = true
    local copy = model:Clone()
    model.Archivable = archivable
    for _, part in copy:GetDescendants() do
        if part:IsA("BasePart") then
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.CanTouch = false
        elseif part:IsA("BaseScript") then
            part:Destroy()
        end
    end
    copy:SetAttribute("HerdId", nil)
    return copy
end

function Modules.Shots:Play(view, copy)
    local state = view.Shot.s
    local target = copy:GetPivot().Position
    copy.Parent = workspace
    state.fovGoal = 0
    state.mode = "script"
    local direction = view.Shot.shot(target)
    if view.Scene.ended then
        return
    end
    state.goal = state.smooth
    state.mode = "aim"
    view.Shot.hit(target, direction or state.home.LookVector)
    copy:Destroy()
    task.wait(SHOTS.HitSeconds)
end

function Modules.Shots:Finish(view, copy, isHit)
    if isHit and not view.Scene.ended then
        Modules.Errors:Guard("Show Shots", self.Play, self, view, copy)
    end
    copy:Destroy()
    if not view.Scene.ended then
        view.Scene.finish(SHOTS.BackSeconds)
        waitUntil(SHOTS.BackSeconds + 0.5, function()
            return view.Scene.ended
        end)
    end
    view.Shot.finish()
end

function Modules.Hunt:Shoot(model, known)
    local id = model:GetAttribute("HerdId")
    local isLucky = LocalPlayer:GetAttribute("LuckySnipeOff") ~= true
    if Modules.Control:IsOn("Lucky") and Modules.Data:Number("LuckySnipes") > 0 then
        local isTop = known.Place >= HUNT.TopSlot or known.Tier == "Mystery"
        if isTop ~= isLucky then
            isLucky = isTop
            send("LuckySnipeSwitch", isTop)
            task.wait(0.4)
        end
    end
    if not model.Parent then
        return
    end
    self.Shown = Game.Eggs.shown(model.Name)
    local view = Modules.Shots:Begin(model)
    local copy = view and Modules.Shots:Copy(model)
    self.Answer = nil
    self.Waiting = id
    send("ShotFx", (model:FindFirstChild("Hitbox") or model):GetPivot().Position)
    send("HerdShoot", id, isLucky, {self:Counter()})
    waitUntil(HUNT.AnswerSeconds, function()
        return self.Answer ~= nil
    end)
    self.Waiting = nil
    local answer = self.Answer
    self:Settle(id, answer)
    if view then
        Modules.Shots:Finish(view, copy, answer ~= nil and answer.Kill ~= nil)
    end
end

function Modules.Hunt:Settle(id, answer)
    if not answer then
        self.Skipped[id] = true
        return
    end
    if answer.Kill then
        self.Caught += 1
        self.LockedUntil = os.clock() + self:LockSeconds(answer.Kill) + 0.2 + math.random() * 0.8
    elseif answer.Reason == "Line" then
        self:Leave()
    elseif answer.Reason == "Wait" or answer.Reason == "Loading" or answer.Reason == "Event" then
        self.LockedUntil = os.clock() + HUNT.WaitSeconds + math.random() * 0.5
    else
        self.Skipped[id] = true
        self.LockedUntil = os.clock() + 0.4 + math.random() * 0.4
    end
end

function Modules.Hunt:Start()
    Root:Connect(Folders.Remotes.HerdKill.OnClientEvent, function(id, userId, animal, scale, mutation, _, _, dice, isLucky)
        self.Skipped[id] = nil
        if userId == LocalPlayer.UserId then
            self.Answer = {
                Kill = {
                    Scale = type(scale) == "number" and scale or 1,
                    Mutation = type(mutation) == "string" and mutation or nil,
                    Dice = type(dice) == "table" and #dice or 1,
                    IsLucky = isLucky == true,
                },
            }
            self.Last = Game.Eggs.shown(animal)
        end
    end)
    Root:Connect(Folders.Remotes.HerdRefused.OnClientEvent, function(id, reason)
        if id == self.Waiting then
            self.Answer = {
                Reason = reason,
            }
        end
    end)
end

function Modules.Hunt:Run()
    if not self:Enter() then
        return false
    end
    local readyAt
    while Modules.Plan:Wants("Hunt") and not Modules.Control:IsInterrupted("Hunt") do
        if not self:IsOnLine() then
            return
        end
        if os.clock() >= self.LockedUntil and not Modules.Data:IsEventRunning() then
            readyAt = readyAt or os.clock()
            local model, score, known = self:Choose()
            if model and (self:IsGood(score) or os.clock() - readyAt > HUNT.PatienceSeconds or Modules.Data:Tutorial() < 8) then
                self:Shoot(model, known)
                readyAt = nil
            end
        end
        task.wait(0.1)
    end
    if not Modules.Control:IsOn("Hunt") then
        self:Leave()
    end
end

local TRAINING = {
    StartSeconds = 6,
    Outside = 12,
    TapLowest = 0.3,
    TapRandom = 0.6,
}

Modules.Training.Taps = 0

function Modules.Training:IsActive()
    return LocalPlayer:GetAttribute("AfkTraining") == true
end

function Modules.Training:Station()
    local folder = workspace:FindFirstChild("AfkStations")
    return folder and folder:FindFirstChild(tostring(LocalPlayer.UserId))
end

function Modules.Training:Level()
    return Modules.Data:Number("AfkTargetLevel")
end

function Modules.Training:Leave()
    if not self:IsActive() then
        return
    end
    send("AfkLeave")
    waitUntil(3, function()
        return not self:IsActive()
    end)
    task.wait(0.3)
end

function Modules.Training:PerSecond(level)
    local entry = Game.Station.Levels[level or self:Level()]
    if not entry then
        return 0
    end
    return Game.Station.gain(LocalPlayer, entry.Points) / (Game.Station.ShotSeconds or 0.5)
end

function Modules.Training:SecondsToNext()
    local stage = Modules.Data:Stage()
    local needed = stage < Game.Reach.lastOpen() and Game.Reach.StageRange[stage + 1]
    local rate = self:PerSecond()
    if not needed or rate <= 0 then
        return math.huge
    end
    return math.max(needed - Modules.Data:Number("ScopePoints"), 0) / rate
end

function Modules.Training:FindTap()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("AfkStation")
    for _, tap in gui and gui:GetChildren() or {} do
        local button = tap.Name == "Tap" and tap:FindFirstChild("Button", true)
        if button and button.Active and button ~= self.LastTap then
            return button
        end
    end
    return nil
end

function Modules.Training:Tap()
    local button = self:FindTap()
    if not button then
        return
    end
    task.wait(TRAINING.TapLowest + math.random() * TRAINING.TapRandom)
    self.LastTap = button
    if button.Parent and button.Active and self:IsActive() and Modules.Control:IsOn("Train") then
        self.Taps += 1
        if type(firesignal) == "function" then
            firesignal(button.Activated)
        else
            for _, connection in getconnections(button.Activated) do
                connection:Fire()
            end
        end
    end
end

function Modules.Training:Run()
    if not self:IsActive() then
        local station = assert(self:Station(), "Your dummy is missing")
        local origin = station:GetAttribute("Origin")
        if not origin then
            return false
        end
        if Modules.Walk:Distance(origin.Position) < TRAINING.Outside then
            Modules.Walk:To(origin.Position - flat(origin.LookVector).Unit * (TRAINING.Outside + 2), 2)
            task.wait(0.3)
        end
        if not Modules.Walk:To(origin.Position, 1.5) then
            return false
        end
        if not waitUntil(TRAINING.StartSeconds, function()
            return self:IsActive()
        end) then
            return false
        end
    end
    while self:IsActive() and Modules.Plan:Wants("Train") and not Modules.Control:IsInterrupted("Train") do
        pcall(self.Tap, self)
        task.wait(0.2)
    end
    self:Leave()
end

local PLAN = {
    HoldSeconds = 45,
    Steps = {
        {90, 0},
        {600, 3},
        {3600, 5},
        {math.huge, 6},
    },
    Luck = 2.5,
}

Modules.Plan.ChangedAt = -math.huge

function Modules.Plan:Prefer()
    local tutorial = Modules.Data:Tutorial()
    if tutorial < 8 then
        if tutorial == 4 or tutorial == 3 then
            return "Train"
        end
        return "Hunt"
    end
    if Modules.Training:Level() < 1 then
        return "Hunt"
    end
    local seconds = Modules.Training:SecondsToNext()
    local weakest = Modules.Data:Weakest()
    if weakest <= 0 then
        return seconds < PLAN.Steps[1][1] and "Train" or "Hunt"
    end
    if seconds == math.huge then
        return "Hunt"
    end
    local base = Game.Eggs.StageCash[Modules.Data:Stage()] or 0
    for _, step in PLAN.Steps do
        if seconds <= step[1] then
            local goal = (Game.Eggs.Position[step[2]] or 0) * base * PLAN.Luck
            return weakest < goal and "Hunt" or "Train"
        end
    end
    return "Train"
end

function Modules.Plan:Wants(key)
    if not Modules.Control:IsOn(key) then
        return false
    end
    local canTrain = Modules.Training:Level() >= 1 and Modules.Training:Station() ~= nil
    if key == "Train" and not canTrain then
        return false
    end
    local other = key == "Hunt" and "Train" or "Hunt"
    if not Modules.Control:IsOn(other) or other == "Train" and not canTrain then
        return true
    end
    if Modules.Data:IsEventRunning() then
        return key == "Train"
    end
    if Modules.Data:Tutorial() < 8 or os.clock() - self.ChangedAt > PLAN.HoldSeconds then
        local choice = self:Prefer()
        if choice ~= self.Choice then
            self.Choice = choice
            self.ChangedAt = os.clock()
        end
    end
    return self.Choice == key
end

local GUNS = {
    Reach = 3,
    Seconds = 20,
    SmallSeconds = 180,
    BigStep = 2,
    SmallShare = 0.2,
}

Modules.Guns.NextAt = 0
Modules.Guns.BoughtAt = -math.huge

function Modules.Guns:Pad()
    for _, part in Services.CollectionService:GetTagged("GunShopPad") do
        if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
            return part
        end
    end
    return nil
end

function Modules.Guns:Luck(gun)
    local luck = 1
    for _, kind in gun.Dice do
        luck *= DICE[kind] or 3.5
    end
    return luck
end

function Modules.Guns:Next()
    local money = Modules.Data:Number("Money")
    local current = Game.Guns.best(LocalPlayer)
    local luck = current and self:Luck(current) or 0
    local best
    for _, gun in Game.Guns.ById do
        local isBetter = not current or gun.Order > current.Order
        if isBetter and Game.Guns.onSale(gun) and Game.Guns.price(LocalPlayer, gun) <= money then
            if not best or gun.Order > best.Order then
                best = gun
            end
        end
    end
    if not best then
        return nil
    end
    local isBig = self:Luck(best) >= luck * GUNS.BigStep
    local isCheap = best.Price <= money * GUNS.SmallShare and os.clock() - self.BoughtAt > GUNS.SmallSeconds
    if isBig or isCheap or Modules.Data:Tutorial() == 6 then
        return best
    end
    return nil
end

Modules.Control:Add({
    Key = "Guns",
    Name = "Auto Buy Gun",
    Ready = function()
        return os.clock() >= Modules.Guns.NextAt and Modules.Guns:Next() ~= nil
    end,
    Run = function()
        local guns = Modules.Guns
        guns.NextAt = os.clock() + GUNS.Seconds
        local pad = assert(guns:Pad(), "The gun shop is missing")
        if not Modules.Walk:To(pad.Position, GUNS.Reach) then
            return false
        end
        task.wait(0.6 + math.random() * 0.8)
        local gun = guns:Next()
        if not gun then
            return
        end
        local wait = changed("OwnedGuns")
        send("GunShopBuy", gun.Id)
        if not wait() then
            return false
        end
        guns.BoughtAt = os.clock()
        Modules.Upgrades.Bought += 1
        pause()
        if LocalPlayer:GetAttribute("GunId") ~= gun.Id then
            send("GunShopEquip", gun.Id)
            pause()
        end
    end,
})

local EGGS = {
    Reach = 8,
    HoldSeconds = 3,
    HatchSeconds = 20,
}

Modules.Eggs.Hatched = 0

function Modules.Eggs:Next()
    for key, count in Game.Inventory.state.Eggs or {} do
        if type(count) == "number" and count > 0 then
            return key
        end
    end
    return nil
end

function Modules.Eggs:Spot()
    local plot = Game.Farm.plotOf(LocalPlayer.UserId)
    local area = plot and plot:GetAttribute("Area")
    local size = plot and plot:GetAttribute("AreaSize")
    if not area or not size then
        return nil
    end
    local front = Game.Farm.frontOf(LocalPlayer.UserId).Position
    local spot = area.Position + flat(front - area.Position).Unit * math.max(size.Z / 2 - 6, 0)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = Services.CollectionService:GetTagged("EggArea")
    local hit = workspace:Raycast(spot + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0), params)
    return hit and hit.Position, front
end

Modules.Control:Add({
    Key = "Hatch",
    Name = "Auto Hatch",
    Ready = function()
        return Modules.Eggs:Next() ~= nil
    end,
    Run = function()
        local key = Modules.Eggs:Next()
        local spot, front = Modules.Eggs:Spot()
        if not spot or not Modules.Walk:To(front, EGGS.Reach) then
            return false
        end
        Game.Inventory.send("HoldEgg", key)
        if not waitUntil(EGGS.HoldSeconds, function()
            return LocalPlayer:GetAttribute("HeldEgg") == key
        end) then
            return false
        end
        pause()
        local before = Game.Inventory.state.Eggs[key] or 0
        Game.Inventory.send("PlaceEgg", spot)
        local isPlaced = waitUntil(EGGS.HatchSeconds, function()
            return (Game.Inventory.state.Eggs[key] or 0) < before
        end)
        if not isPlaced then
            return false
        end
        Modules.Eggs.Hatched += 1
        task.wait(3)
        Game.Inventory.send("Hold", nil)
    end,
})

Modules.Quests.NextAt = 0

function Modules.Quests:Open()
    local text = LocalPlayer:GetAttribute("DailyQuests")
    if text ~= self.Text then
        self.Text = text
        local success, state = pcall(Services.HttpService.JSONDecode, Services.HttpService, text or "")
        self.State = success and type(state) == "table" and state or nil
    end
    local state = self.State
    if not state or not Game.Quests or state.Day ~= Game.Quests.day(Game.Clock.now()) then
        return {}, 0
    end
    local open, done = {}, 0
    for _, slot in state.Slots or {} do
        if (slot.Got or 0) >= (slot.Goal or math.huge) then
            done += 1
        else
            table.insert(open, slot)
        end
    end
    return open, done - (state.Claimed or 0), state
end

function Modules.Quests:Hunter()
    local spawn = workspace:FindFirstChild("Spawn")
    return spawn and spawn:FindFirstChild("Bounty Hunter")
end

Modules.Control:Add({
    Key = "Quests",
    Name = "Auto Claim Quests",
    Ready = function()
        if os.clock() < Modules.Quests.NextAt or Services.ReplicatedStorage:GetAttribute("Released_DailyQuests") ~= true then
            return false
        end
        local _, ready, state = Modules.Quests:Open()
        return state ~= nil and (ready > 0 or not state.Intro) and Modules.Quests:Hunter() ~= nil
    end,
    Run = function()
        local quests = Modules.Quests
        quests.NextAt = os.clock() + 60
        if not Modules.Walk:To(quests:Hunter():GetPivot().Position, 9) then
            return false
        end
        pause()
        local _, ready, state = quests:Open()
        if not state.Intro then
            send("Bounty", "Intro")
            task.wait(1.5)
        end
        for index = 1, ready do
            send("Bounty", "Reward", (state.Claimed or 0) + index)
            quests.Claimed = (quests.Claimed or 0) + 1
            task.wait(1.5 + math.random())
        end
    end,
})

Modules.Control:Add({
    Key = "Hunt",
    Name = "Auto Hunt",
    Ready = function()
        return not Modules.Data:IsEventRunning() and Modules.Plan:Wants("Hunt")
    end,
    Detail = function()
        return Modules.Hunt.Shown
    end,
    Run = function()
        return Modules.Hunt:Run()
    end,
})

Modules.Control:Add({
    Key = "Train",
    Name = "Auto Train",
    Ready = function()
        return Modules.Plan:Wants("Train")
    end,
    Detail = function()
        local seconds = Modules.Training:SecondsToNext()
        return seconds ~= math.huge and Modules.Format.Duration(seconds) or nil
    end,
    Run = function()
        return Modules.Training:Run()
    end,
})

Modules.Upgrades.Bought = 0

Modules.Control:AddTask({
    Key = "Dummy",
    Name = "Auto Upgrade Dummy",
    Interval = 2,
    Run = function()
        local level = Modules.Training:Level()
        local entry = Game.Station.after(level)
        if not entry or level >= Game.Station.top() or Modules.Data:Number("Money") < entry.Price then
            return
        end
        local wait = changed("AfkTargetLevel")
        send("AfkUpgrade", level + 1)
        if wait() then
            Modules.Upgrades.Bought += 1
            return 1
        end
        return 15
    end,
})

Modules.Control:AddTask({
    Key = "Farm",
    Name = "Auto Upgrade Farm",
    Interval = 3,
    Run = function()
        local plot = Game.Farm.plotOf(LocalPlayer.UserId)
        local level = Modules.Data:Number("FarmLevel")
        if not plot or level >= (plot:GetAttribute("MaxLevel") or 0) then
            return 30
        end
        local price = Game.Farm.Prices[level + 1]
        if not price or Modules.Data:Number("Money") < price then
            return
        end
        local wait = changed("FarmLevel")
        send("FarmUpgrade")
        if wait() then
            Modules.Upgrades.Bought += 1
            return
        end
        return 30
    end,
})

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 1.5,
    Run = function()
        local weakest = Modules.Data:Weakest()
        for _, pet in Modules.Data:Pets() do
            if not pet.Equipped and (pet.Cash or 0) > weakest then
                pause()
                Game.Inventory.send("EquipBest")
                return 4
            end
        end
    end,
})

local PETS = {
    Common = {
        Silver = true,
        Gold = true,
    },
}

Modules.Pets.Rarities = nil
Modules.Pets.KeepMutated = false
Modules.Pets.Sold = 0

function Modules.Pets:IsSpare(pet, weakest)
    if pet.Equipped or pet.Favorite or pet.Kept or pet.Limited or pet.Boost or pet.Hat or pet.Legacy then
        return false
    end
    if pet.Mutation and (self.KeepMutated or not PETS.Common[pet.Mutation]) then
        return false
    end
    if (pet.Cash or 0) > weakest then
        return false
    end
    return self.Rarities == nil or self.Rarities[Game.Eggs.tierOf(pet.Animal)] == true
end

Modules.Control:AddTask({
    Key = "Sell",
    Name = "Auto Sell",
    Interval = 5,
    Run = function()
        local weakest = Modules.Data:Weakest()
        for _, pet in Modules.Data:Pets() do
            if Modules.Pets:IsSpare(pet, weakest) then
                Game.Inventory.send("Sell", pet.Id)
                Modules.Pets.Sold += 1
                return 1 + math.random()
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Trails",
    Name = "Auto Claim Trails",
    Interval = 10,
    Run = function()
        for stage in Game.Index.claimable(LocalPlayer) do
            send("ClaimTrail", stage)
            return 2
        end
    end,
})

Modules.Control:AddTask({
    Key = "Offline",
    Name = "Auto Claim Offline Cash",
    Interval = 3,
    Run = function()
        local gui = LocalPlayer.PlayerGui:FindFirstChild("OfflineHud")
        if gui and gui.Enabled and not Modules.Rewards.OfflineDone then
            Modules.Rewards.OfflineDone = true
            pause()
            send("OfflineEarnings", "claim")
        end
    end,
})

local CODES = {
    List = {"TIMELESS", "NEWYEAR", "GOLDENWEEK", "CANDYCANES", "GUNDRIP", "KING", "NEWZONE", "GOBLINS12", "WINTERISCOMING", "CRIMSON"},
    WaitSeconds = 4,
    SlowSeconds = 30,
}

Modules.Codes.Tried = {}
Modules.Codes.Redeemed = 0

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if Modules.Data:Tutorial() < 8 then
            return 10
        end
        for _, code in CODES.List do
            if not Modules.Codes.Tried[code] then
                local success, result = pcall(Folders.Remotes.RedeemCode.InvokeServer, Folders.Remotes.RedeemCode, code)
                if success and result == "Slow" then
                    return CODES.SlowSeconds
                end
                Modules.Codes.Tried[code] = success and result or "Error"
                Modules.Codes.Redeemed += result == "Redeemed" and 1 or 0
                return CODES.WaitSeconds + math.random() * 2
            end
        end
    end,
})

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
            Range = Modules.Data:Number("ScopePoints"),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:RangePerSecond()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At == first.At then
        return 0
    end
    return math.max((last.Range - first.Range) / (last.At - first.At), 0)
end

function Modules.Stats:NextStage()
    local stage = Modules.Data:Stage()
    local needed = stage < Game.Reach.lastOpen() and Game.Reach.StageRange[stage + 1]
    local rate = self:RangePerSecond()
    if not needed or rate <= 0 then
        return math.huge
    end
    return math.max(needed - Modules.Data:Number("ScopePoints"), 0) / rate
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
    ["Auto Hunt"] = "auto farm, shoot, snipe, kill, aimbot, animals, afk",
    ["Rarities"] = "common, rare, epic, legendary, secret, filter",
    ["Mutated Only"] = "mutation, silver, gold, ruby, rainbow, filter",
    ["Save Lucky Snipes"] = "luck, lucky snipe, keep, mystery",
    ["Show Shots"] = "animation, camera, aim, bullet, view, scope",
    ["Auto Train"] = "range, scope, dummy, afk, tap",
    ["Auto Equip Best"] = "pets, best animals, income, pen",
    ["Auto Hatch"] = "egg, open, place",
    ["Auto Sell"] = "pets, animals, cash, money, inventory",
    ["Keep Mutated"] = "mutation, protect, lock",
    ["Auto Upgrade Dummy"] = "training, range, buy, level",
    ["Auto Buy Gun"] = "sniper, weapon, dice, luck, shop",
    ["Auto Upgrade Farm"] = "pen, slots, buy, level",
    ["Auto Claim Trails"] = "index, reward, collect, boost",
    ["Auto Claim Quests"] = "bounty, daily, missions, reward",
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
    Description = `Snipe For Animals V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "SnipeForAnimals",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/SnipeForAnimals/Languages/{}.json",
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

local POINTER = {
    Bind = "SilenceSnipePointer",
    Key = Enum.KeyCode.M,
    Open = "OPEN SILENCE",
    Minimize = "MINIMIZE SILENCE",
    Gap = 16,
}

function Modules.Pointer:FindRail()
    if not self.Rail or not self.Rail.Parent then
        local hud = LocalPlayer.PlayerGui:FindFirstChild("Hunt")
        local slot = hud and hud:FindFirstChild("ZoomSlot")
        self.Rail = slot and slot:FindFirstChild("Zoom")
    end
    return self.Rail
end

function Modules.Pointer:Build(rail)
    local key = rail:FindFirstChild("KeyS")
    local label = rail:FindFirstChild("LabelS")
    local scale = rail:FindFirstChildOfClass("UIScale")
    if not key or not label or not scale then
        return nil
    end
    local hint = Instance.new("Frame")
    hint.BackgroundTransparency = 1
    hint.Size = rail.Size
    local hintScale = scale:Clone()
    hintScale.Parent = hint
    local offset = UDim2.fromOffset(0, key.Size.Y.Offset + POINTER.Gap)
    local hintKey, hintLabel = key:Clone(), label:Clone()
    hintKey.Position += offset
    hintKey.Visible = true
    hintKey.BackgroundColor3 = Color3.new(1, 1, 1)
    hintKey:FindFirstChildOfClass("TextLabel").Text = POINTER.Key.Name
    hintLabel.Position += offset
    hintLabel.Visible = true
    hintLabel.TextTransparency = 0
    local stroke = hintLabel:FindFirstChildOfClass("UIStroke")
    if stroke then
        stroke.Transparency = 0
    end
    hintKey.Parent = hint
    hintLabel.Parent = hint
    hint.Parent = Window.Gui
    return {
        Frame = hint,
        Scale = hintScale,
        Source = scale,
        Key = key,
        Label = hintLabel,
    }
end

function Modules.Pointer:SetBound(isBound)
    if self.IsBound == isBound then
        return
    end
    self.IsBound = isBound
    if not isBound then
        Services.ContextActionService:UnbindAction(POINTER.Bind)
        return
    end
    Services.ContextActionService:BindActionAtPriority(POINTER.Bind, function(_, state)
        if Services.UserInputService:GetFocusedTextBox() then
            return Enum.ContextActionResult.Pass
        end
        if state == Enum.UserInputState.Begin then
            Window:Minimize(not Window.Minimized)
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.ContextActionPriority.High.Value, POINTER.Key)
end

function Modules.Pointer:Update()
    local isScoped = Game.Scope.isActive()
    if isScoped and not Window.Minimized then
        Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        Services.UserInputService.MouseIconEnabled = true
    end
    local rail = isScoped and self:FindRail()
    if rail and not self.Hint then
        self.Hint = self:Build(rail)
    end
    local hint = self.Hint
    local isShown = hint ~= nil and isScoped and rail ~= nil and rail.Visible and hint.Key.Visible
    if hint then
        hint.Frame.Visible = isShown
        if isShown then
            local position = rail.AbsolutePosition - Window.Gui.AbsolutePosition
            hint.Frame.Position = UDim2.fromOffset(position.X, position.Y)
            hint.Scale.Scale = hint.Source.Scale
            hint.Label.Text = Window.Minimized and POINTER.Open or POINTER.Minimize
        end
    end
    self:SetBound(isShown)
end

function Modules.Pointer:Start()
    Services.RunService:BindToRenderStep(POINTER.Bind, Enum.RenderPriority.Camera.Value + 2, function()
        Modules.Errors:Guard("Pointer", self.Update, self)
    end)
    Root:Add(function()
        Services.RunService:UnbindFromRenderStep(POINTER.Bind)
        self:SetBound(false)
        if self.Hint then
            self.Hint.Frame:Destroy()
        end
    end)
end

Modules.Protection:StartAntiAfk()
Modules.Pointer:Start()
Modules.Hunt:Start()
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
        Icon = "crosshair",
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

    local HuntSection = Tabs.Farming:Section({
        Title = "Hunting",
    })
    addSwitch(HuntSection, "Auto Hunt", "Hunt", "crosshair", COLORS.Orange)
    addRarities(HuntSection, Modules.Data:RarityTitles(), function(set)
        Modules.Hunt.Rarities = set
    end)
    HuntSection:Switch({
        Title = "Mutated Only",
        Icon = "sparkles",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Hunt.OnlyMutated = enabled
        end,
    })
    addSwitch(HuntSection, "Save Lucky Snipes", "Lucky", "clover", COLORS.Green)
    HuntSection:Switch({
        Title = "Show Shots",
        Icon = "eye",
        Color = COLORS.Blue,
        Callback = function(enabled)
            Modules.Shots.Enabled = enabled
        end,
    })

    addSwitch(Tabs.Farming:Section({
        Title = "Training",
    }), "Auto Train", "Train", "target", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local AnimalSection = Tabs.Animals:Section({
        Title = "Animals",
    })
    addSwitch(AnimalSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    addSwitch(AnimalSection, "Auto Hatch", "Hatch", "egg", COLORS.Orange)

    local SellSection = Tabs.Animals:Section({
        Title = "Sell",
    })
    addSwitch(SellSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    addRarities(SellSection, Modules.Data:RarityTitles(), function(set)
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
    addSwitch(UpgradeSection, "Auto Upgrade Dummy", "Dummy", "target", COLORS.Red)
    addSwitch(UpgradeSection, "Auto Buy Gun", "Guns", "crosshair", COLORS.Orange)
    addSwitch(UpgradeSection, "Auto Upgrade Farm", "Farm", "fence", COLORS.Green)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim Trails", "Trails", "footprints", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Quests", "Quests", "scroll-text", COLORS.Orange)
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
        {"Animals Caught", "crosshair", COLORS.Orange},
        {"Animals Sold", "banknote", COLORS.Green},
        {"Upgrades", "trending-up", COLORS.Green},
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
        {"Range", "crosshair", COLORS.Orange},
        {"Range per Second", "zap", COLORS.Yellow},
        {"Stage", "map", COLORS.Blue},
        {"Next Stage In", "clock", COLORS.Cyan},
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
        show(labels["Animals Caught"], tostring(Modules.Hunt.Caught))
        show(labels["Animals Sold"], tostring(Modules.Pets.Sold))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(labels["Last Catch"], Modules.Hunt.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(data:Number("Money")))
        show(labels["Money per Second"], number(data:Income()))
        show(labels["Range"], number(data:Number("ScopePoints")))
        show(labels["Range per Second"], number(Modules.Stats:RangePerSecond()))
        show(labels["Stage"], Game.Reach.stageName(data:Stage()))
        local seconds = Modules.Stats:NextStage()
        show(labels["Next Stage In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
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
