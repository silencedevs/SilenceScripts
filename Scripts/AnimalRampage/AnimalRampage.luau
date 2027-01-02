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

if Environment.SilenceAnimalRampage then
    Environment.SilenceAnimalRampage:Destroy()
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
    if Environment.SilenceAnimalRampage == self then
        Environment.SilenceAnimalRampage = nil
    end
end

Environment.SilenceAnimalRampage = Script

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

if _G.SilenceAnimalRampageRuntime then
    pcall(_G.SilenceAnimalRampageRuntime.Destroy, _G.SilenceAnimalRampageRuntime)
end

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Beast = {},
    Guard = {},
    Walk = {},
    Control = {},
    Smash = {},
    Evolve = {},
    Fight = {},
    Mutations = {},
    Skip = {},
    Ads = {},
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
    return self.Root ~= nil and self.Model == LocalPlayer.Character and self.Root.Parent ~= nil and self.Humanoid.Health > 0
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceAnimalRampage then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

local Client = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("RampageClient")
local Remotes = Services.ReplicatedStorage:WaitForChild("Rampage")

local function clientModule(name)
    local success, result = Modules.Errors:Guard("Game", function()
        return requireModule(assert(Client:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`))
    end)
    return success and result or nil
end

local function context(module, key)
    local read = debug.getupvalues or getupvalues
    if type(read) ~= "function" or type(module) ~= "table" or type(module.init) ~= "function" then
        return nil
    end
    local _, found = Modules.Errors:Guard("Game", function()
        for _, value in read(module.init) do
            if type(value) == "table" and type(rawget(value, key)) == "function" then
                return value
            end
        end
        return nil
    end)
    return type(found) == "table" and found or nil
end

local START_SECONDS = 20

local Game = {
    Config = loadModule("Rampage/Config"),
    Evolve = clientModule("EvolveUI"),
    Rebirth = clientModule("RebirthUI"),
    EvolveFx = clientModule("EvolveFx"),
    Juice = clientModule("Juice"),
    Mutations = clientModule("MutationsUI"),
    Shop = clientModule("ShopUI"),
    Animals = clientModule("AnimalsUI"),
    Leaderboards = clientModule("LeaderboardsUI"),
}
do
    local action, smash = clientModule("ActionUI"), clientModule("AutoSmash")
    waitUntil(START_SECONDS, function()
        Game.Action = context(action, "attack")
        Game.Beast = context(smash, "current")
        return Script.Destroyed or Game.Action ~= nil and Game.Beast ~= nil
    end)
end
Game.IsSupported = type(firesignal) == "function" or type(getconnections) == "function"
for _, name in {"Config", "Evolve", "Rebirth", "Action", "Beast"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function send(remote, ...)
    Modules.Control:Mark()
    Remotes[remote]:FireServer(...)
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

function Modules.Data:Number(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:Text(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "string" and value or ""
end

function Modules.Data:IsReady()
    return LocalPlayer:GetAttribute("EvoStage") ~= nil and Game.Beast.current() ~= nil
end

function Modules.Data:IsLast()
    return self:Number("EvoStage") >= Game.Config.Evolution.Stages
end

function Modules.Data:IsFull()
    return self:Number("EvoPower") >= math.max(self:Number("EvoTarget"), 1)
end

function Modules.Data:Screen(name)
    local screen = LocalPlayer.PlayerGui:FindFirstChild(name)
    return screen and screen.Enabled and screen or nil
end

function Modules.Data:Progress()
    return self:Number("EvoPower") + self:Number("StatDestroyed")
end

local BEAST = {
    Cooldown = 0.6,
    DelayLowest = 0.03,
    DelayRandom = 0.09,
    SpecialRest = 0.6,
    SpecialLeast = 3,
    SpecialReach = 60,
    SpecialUnknown = 300,
    SpecialMargin = 30,
    BusySeconds = 0.15,
    ThrowShare = 5,
    SpecialRange = 1.5,
    Touch = 0.4,
    ArcSteps = 6,
    Aimed = 0.94,
}

local REACHES = {"Reach", "Distance", "Range", "Length", "Forward", "Start", "Spread", "Wide", "Side", "Sway", "Branch"}
local REPEATED = {
    Hunt = true,
    Chomp = true,
    Bounce = true,
    Blink = true,
    Chain = true,
    Shadowstep = true,
}

Modules.Beast.Shapes = setmetatable({}, { __mode = "k" })
Modules.Beast.NextAt = 0
Modules.Beast.SpecialAt = 0
Modules.Beast.Attacks = 0
Modules.Beast.Specials = 0

function Modules.Beast:State()
    local state = Game.Beast.current()
    return state and state.def and state.root and state.root.Parent and state or nil
end

function Modules.Beast:Hits(def)
    local list = {}
    local kit = def.Kit and def.Kit.Basic
    for _, step in kit and kit.Steps or def.Attacks do
        local hit = kit and step.Hit or step
        if hit then
            table.insert(list, hit)
        end
    end
    return list
end

function Modules.Beast:Shape(def)
    if self.Shapes[def] then
        return self.Shapes[def]
    end
    local half = def.RootSize.Z / 2
    local shape = {
        Spheres = {},
        Far = half,
        Near = math.huge,
        Top = 0,
        Edge = half,
    }
    local function add(x, y, z, radius)
        table.insert(shape.Spheres, {
            X = x,
            Y = y,
            Z = z,
            Radius = radius,
        })
        shape.Top = math.max(shape.Top, y + radius)
        shape.Edge = math.max(shape.Edge, math.sqrt(x ^ 2 + z ^ 2) + radius)
    end
    local function follow(hit, parent)
        local away = parent
        if not hit.Same then
            if hit.From and hit.To and hit.Reach then
                away = hit.Reach
            elseif hit.Length then
                away = half + (hit.Start or 0) + hit.Length
            else
                away = math.sqrt((half + math.abs(hit.Distance or hit.Forward or 0)) ^ 2 + (hit.Side or 0) ^ 2)
            end
            away += (hit.Jumps or 0) * (hit.Reach or 0)
        end
        shape.Edge = math.max(shape.Edge, away + (hit.Radius or hit.Width or 0))
        if type(hit.Then) == "table" then
            follow(hit.Then, away)
        end
    end
    for _, hit in self:Hits(def) do
        follow(hit, half)
        if hit.Offset then
            add(hit.Offset.X, hit.Offset.Y + def.RootSize.Y / 2 + def.HipHeight, -hit.Offset.Z, hit.Radius)
        elseif hit.Length and hit.Width then
            local count = math.clamp(math.ceil(hit.Length / (hit.Width * 2)), 1, 6)
            for index = 1, count do
                add(0, hit.Height or hit.Width * 0.8, half + (hit.Start or 0) + hit.Length * (index - 0.5) / count, hit.Width)
            end
        elseif hit.From and hit.To and hit.Reach then
            for index = 0, BEAST.ArcSteps do
                local angle = math.rad(hit.From + (hit.To - hit.From) * index / BEAST.ArcSteps)
                add(math.sin(angle) * hit.Reach, hit.Height or 0, math.cos(angle) * hit.Reach, hit.Radius)
            end
        elseif hit.Step and hit.Count then
            for index = 0, math.min(hit.Count, 3) - 1 do
                add(0, hit.Height or 0, half + (hit.Start or 0) + hit.Step * index, hit.Radius)
            end
        elseif hit.Radius then
            add(hit.Side or 0, hit.Height or 0, half + (hit.Distance or hit.Forward or 0), hit.Radius)
        end
    end
    local straightest
    local spheres = shape.Spheres
    for index, sphere in spheres do
        local away = math.sqrt(sphere.X ^ 2 + sphere.Z ^ 2)
        local miss = sphere.Z > 0 and math.abs(sphere.X) <= sphere.Radius * BEAST.Touch and 0 or math.abs(math.atan2(sphere.X, sphere.Z))
        if not straightest or miss < straightest - 0.01 or math.abs(miss - straightest) <= 0.01 and away + sphere.Radius * BEAST.Touch > shape.Far then
            straightest = miss
            local inner = index == 1 and spheres[2] or index == #spheres and spheres[index - 1] or sphere
            shape.Angle = miss > 0 and math.atan2(inner.X, inner.Z) or 0
            shape.Far = math.max(half, away + sphere.Radius * BEAST.Touch)
            shape.Near = math.max(away - sphere.Radius, 0)
        end
    end
    local lunge = 0
    for _, step in def.Kit and def.Kit.Basic and def.Kit.Basic.Steps or {} do
        lunge = math.max(lunge, tonumber(step.Lunge) or 0)
    end
    shape.Edge += lunge
    shape.Angle = shape.Angle or 0
    shape.Near = shape.Near == math.huge and 0 or shape.Near
    self.Shapes[def] = shape
    return shape
end

function Modules.Beast:SpecialReach(def, speed)
    local move = def.Kit and def.Kit.Signature or def.Special
    if not move then
        return BEAST.SpecialUnknown
    end
    speed = math.max(speed or 0, def.WalkSpeed)
    local function most(value)
        if type(value) == "table" then
            local best = 0
            for _, entry in value do
                best = math.max(best, type(entry) == "number" and math.abs(entry) or 0)
            end
            return best
        end
        return type(value) == "number" and math.abs(value) or 0
    end
    local distance, radius, isKnown = 0, 0, false
    local function read(values, isMain)
        local own = most(values.Step) * math.max(most(values.Count), 1)
        for _, name in REACHES do
            own += most(values[name])
        end
        local time = math.max(most(values.Time), most(values.Run))
        if most(values.Speed) > 0 then
            own += most(values.Speed) * math.max(time, 1)
        elseif isMain then
            own += math.max(most(values.SpeedMul), most(values.Boost), 1) * speed * time
        end
        if values.Fall then
            own += most(values.Tall)
        end
        if isMain and REPEATED[values.Type] then
            own *= math.max(most(values.Count), most(values.Beats) > 0 and #values.Beats or 1)
        end
        isKnown = isKnown or isMain == true and own > 0
        distance += own
        radius = math.max(radius, most(values.Radius), most(values.Width))
        for _, value in values do
            if type(value) == "table" then
                read(value)
            end
        end
    end
    read(move, true)
    if not isKnown then
        return BEAST.SpecialUnknown
    end
    return math.max(distance + radius + def.RootSize.Z / 2, BEAST.SpecialReach)
end

function Modules.Beast:Read()
    local state = self:State()
    if not state then
        return nil
    end
    local def = state.def
    local shape = self:Shape(def)
    local hit = self:Hits(def)[1]
    local feet = state.root.Position.Y - def.RootSize.Y / 2 - def.HipHeight
    return {
        State = state,
        Def = def,
        Shape = shape,
        Root = state.root,
        Feet = feet,
        Top = feet + shape.Top,
        Might = hit and hit.Might or def.AttackMight or def.Might or 0,
        BreaksAll = Game.Config.breaksAnything(def),
        Speed = math.max(state.hum.WalkSpeed, 8),
        Size = def.Height or def.RootSize.Y + def.HipHeight,
    }
end

function Modules.Beast:Look(root)
    local look = flat(root.CFrame.LookVector)
    return look.Magnitude > 0.01 and look.Unit or -Vector3.zAxis
end

function Modules.Beast:Aim(beast, offset)
    local angle = beast.Shape.Angle
    local aim = offset.Magnitude > 0.1 and CFrame.Angles(0, angle, 0):VectorToWorldSpace(offset.Unit) or self:Look(beast.Root)
    if self:Look(beast.Root):Dot(aim) < BEAST.Aimed then
        beast.State.hum:MoveTo(beast.Root.Position + aim)
        return false
    end
    return true
end

function Modules.Beast:Count(beast, factor)
    local look = self:Look(beast.Root)
    local side = look:Cross(Vector3.yAxis)
    local ground = Vector3.new(beast.Root.Position.X, beast.Feet, beast.Root.Position.Z)
    local seen, count = {}, 0
    for _, sphere in beast.Shape.Spheres do
        local center = ground + side * sphere.X + Vector3.yAxis * sphere.Y + look * sphere.Z
        for _, part in workspace:GetPartBoundsInRadius(center, sphere.Radius * (factor or 1), Modules.Smash:Params()) do
            if not seen[part] and Modules.Smash:IsBreakable(part, beast) then
                seen[part] = true
                count += 1
            end
        end
    end
    return count
end

function Modules.Beast:Rank(name)
    local def = Game.Config.Animals[name or ""]
    local tier = def and Game.Config.Tiers[def.Tier]
    return tier and tier.Rank
end

function Modules.Beast:Cooldown(state)
    local kit = state.def.Kit and state.def.Kit.Basic
    local step = kit and kit.Steps[state.combo or 1] or state.def.Attacks[state.turn or 1]
    return step and step.Cooldown or BEAST.Cooldown
end

function Modules.Beast:Attack(beast)
    if os.clock() < self.NextAt then
        return false
    end
    if Modules.Guard:IsTouching(self:Block(beast)) then
        return false
    end
    local state = beast.State
    local combo, turn, isHolding = state.comboAt, state.turn, self:IsHolding(beast)
    Game.Action.attack()
    if not isHolding and state.comboAt == combo and state.turn == turn then
        self.NextAt = os.clock() + BEAST.BusySeconds
        return false
    end
    self.Attacks += 1
    self.NextAt = os.clock() + self:Cooldown(beast.State) + BEAST.DelayLowest + math.random() * BEAST.DelayRandom
    return true
end

function Modules.Beast:UseSpecial(beast)
    if os.clock() < math.max(self.SpecialAt, self.NextAt) or not beast.State.grounded then
        return false
    end
    local reach = self:SpecialReach(beast.Def, beast.Speed) * (1 + Modules.Mutations:Bonus("Reach"))
    if Modules.Guard:IsTouching(math.max(reach + BEAST.SpecialMargin, self:Block(beast))) then
        return false
    end
    local move = beast.Def.Kit and beast.Def.Kit.Signature or beast.Def.Special
    if not move then
        return false
    end
    Game.Action.special()
    self.Specials += 1
    self.SpecialAt = os.clock() + (move.Cooldown or 8) + 0.3 + math.random()
    self.NextAt = os.clock() + BEAST.SpecialRest
    return true
end

local GUARD = {
    Margin = 16,
    Peaceful = 70,
    Hostile = 240,
    HostileSeconds = 120,
    Suspect = 160,
    Officer = 125,
    Boss = 150,
    HurtSeconds = 7,
    LowHealth = 0.6,
    Turns = 16,
    Step = 150,
}

local FIGHT = {
    OfficerRank = 2,
    BossRank = 3,
    Range = 230,
    BossRange = 400,
    StartHealth = 0.7,
    LeaveHealth = 0.35,
    PathRange = 40,
    OfficerSize = 1.2,
    BossSize = 12,
    Share = 0.8,
    DodgeMargin = 5,
    Drift = 15,
    DriftShare = 0.3,
    RestSeconds = 15,
    LeaveSeconds = 45,
    BlockSeconds = 5,
    StallSeconds = 15,
    Seconds = 120,
}

Modules.Guard.Hostiles = {}
Modules.Guard.HurtAt = -math.huge
Modules.Guard.Flights = 0
Modules.Guard.Deaths = 0
Modules.Guard.Life = Scope.new(Root)

function Modules.Beast:IsHolding(beast)
    local held = beast.State.char:GetAttribute("ApeHeld")
    return held == 1 or held == 2
end

function Modules.Beast:Block(beast)
    local edge = beast.Shape.Edge * (1 + Modules.Mutations:Bonus("Reach"))
    if self:IsHolding(beast) then
        edge = math.max(edge, beast.Size * BEAST.ThrowShare)
    end
    return edge + beast.Size + GUARD.Margin
end

function Modules.Guard:Others()
    local list = {}
    for _, player in Services.Players:GetPlayers() do
        local model = player ~= LocalPlayer and player.Character
        local root = model and model:FindFirstChild("HumanoidRootPart")
        local humanoid = model and model:FindFirstChildOfClass("Humanoid")
        if root and humanoid and humanoid.Health > 0 then
            table.insert(list, {
                Player = player,
                Position = root.Position,
                Size = math.max(root.Size.X, root.Size.Z) / 2,
                Rank = Modules.Beast:Rank(model:GetAttribute("RampageAnimal")),
            })
        end
    end
    return list
end

function Modules.Guard:IsTouching(reach, position)
    position = position or Modules.Character.Root.Position
    for _, other in self:Others() do
        if flat(other.Position - position).Magnitude < reach + other.Size then
            return true
        end
    end
    return false
end

function Modules.Guard:CanHurt(other)
    local state = Modules.Beast:State()
    local rank = state and Modules.Beast:Rank(state.name)
    return not rank or not other.Rank or math.abs(rank - other.Rank) <= Game.Config.Pvp.TierGap
end

function Modules.Guard:IsHostile(player)
    return (self.Hostiles[player] or 0) > os.clock()
end

function Modules.Guard:Dangers()
    local list = {}
    local beast = Modules.Beast:Read()
    local block = beast and Modules.Beast:Block(beast) + beast.Shape.Far or 0
    for _, other in self:Others() do
        local isHostile = self:IsHostile(other.Player)
        local canHurt = self:CanHurt(other)
        table.insert(list, {
            Position = other.Position,
            Radius = math.max(canHurt and (isHostile and GUARD.Hostile or GUARD.Peaceful) or 0, block + other.Size),
            IsHostile = isHostile and canHurt,
        })
    end
    if not Modules.Fight:IsFighting() then
        local willFight = Modules.Control:IsOn("Officers") and Modules.Fight:CanFight(Modules.Fight:Nearest(), FIGHT.OfficerRank, FIGHT.Range)
        for _, officer in Modules.Fight:Officers() do
            table.insert(list, {
                Position = officer:GetPivot().Position,
                Radius = GUARD.Officer,
                IsHostile = not willFight,
            })
        end
        local boss = Modules.Fight:Boss()
        if boss then
            table.insert(list, {
                Position = boss:GetPivot().Position,
                Radius = GUARD.Boss,
                IsHostile = true,
            })
        end
    end
    return list
end

function Modules.Guard:IsSafe(position, dangers)
    for _, danger in dangers do
        if flat(danger.Position - position).Magnitude < danger.Radius then
            return false
        end
    end
    return true
end

function Modules.Guard:IsHurt()
    return os.clock() - self.HurtAt < GUARD.HurtSeconds
end

function Modules.Guard:Health()
    local humanoid = Modules.Character.Humanoid
    return humanoid and humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 0
end

function Modules.Guard:Near()
    if not self:IsHurt() and self:Health() >= GUARD.LowHealth then
        return nil
    end
    local nearest, distance
    for _, danger in self:Dangers() do
        local away = Modules.Walk:Distance(danger.Position)
        if danger.IsHostile and away < danger.Radius * 0.7 and (not distance or away < distance) then
            nearest, distance = danger, away
        end
    end
    return nearest
end

function Modules.Guard:Escape(dangers)
    local origin = Modules.Character.Root.Position
    local best, most
    for index = 1, GUARD.Turns do
        local angle = index / GUARD.Turns * math.pi * 2
        local point = origin + Vector3.new(math.cos(angle), 0, math.sin(angle)) * GUARD.Step
        local room = math.huge
        for _, danger in dangers do
            room = math.min(room, flat(danger.Position - point).Magnitude - danger.Radius)
        end
        if (not most or room > most) and Modules.Walk:HasGround(point) then
            best, most = point, room
        end
    end
    return best
end

function Modules.Guard:Watch(humanoid)
    self.Life:Clean()
    local last = humanoid.Health
    self.Life:Connect(humanoid.HealthChanged, function(health)
        if health < last - 0.01 then
            self.HurtAt = os.clock()
            local suspect, distance
            for _, other in self:Others() do
                local away = Modules.Walk:Distance(other.Position)
                if self:CanHurt(other) and away < GUARD.Suspect and (not distance or away < distance) then
                    suspect, distance = other.Player, away
                end
            end
            if suspect and os.clock() - Modules.Fight.HitAt > 1 then
                self.Hostiles[suspect] = os.clock() + GUARD.HostileSeconds
            end
        end
        if health <= 0 and last > 0 then
            self.Deaths += 1
        end
        last = health
    end)
end

local WALK = {
    Spacing = 8,
    Touch = 2,
    TouchSeconds = 0.08,
    StuckSeconds = 0.9,
    Attempts = 5,
    SideStep = 10,
    Slim = 2,
    Wide = 8,
    Leg = 500,
    Direct = 8,
    LockSeconds = 12,
    BreakMargin = 3,
    BreakSeconds = 4,
    JumpSeconds = 0.35,
    Misses = 3,
}

Modules.Walk.Sides = 0

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:HasGround(point)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {Modules.Character.Model}
    local result = workspace:Raycast(point + Vector3.yAxis * 300, -Vector3.yAxis * 600, params)
    return result ~= nil and result.Material ~= Enum.Material.Water and result.Instance.Name ~= "Water"
end

function Modules.Walk:IsLocked()
    local humanoid = Modules.Character.Humanoid
    return humanoid.PlatformStand or humanoid.Sit or humanoid.WalkSpeed <= 0
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:FindPath(goal)
    local origin = Modules.Character.Root.Position
    local offset = flat(goal - origin)
    if offset.Magnitude > WALK.Leg * 1.3 then
        goal = origin + offset.Unit * WALK.Leg
    end
    local beast = Modules.Beast:Read()
    local wide = beast and math.clamp(beast.Def.RootSize.X / 2, WALK.Slim, WALK.Wide) or WALK.Slim
    for _, radius in wide > WALK.Slim and {wide, WALK.Slim} or {wide} do
        local path = Services.PathfindingService:CreatePath({
            AgentRadius = radius,
            AgentHeight = beast and radius > WALK.Slim and math.clamp(beast.Size, 2, 16) or 5,
            AgentCanJump = true,
            WaypointSpacing = WALK.Spacing,
        })
        local success = pcall(path.ComputeAsync, path, origin, goal)
        if success and path.Status == Enum.PathStatus.Success then
            return path:GetWaypoints()
        end
    end
    return nil
end

function Modules.Walk:Follow(points, goal, reach, isValid)
    local character = Modules.Character
    for index = math.min(2, #points), #points do
        local point = points[index]
        local heading = flat(point.Position - (index > 1 and points[index - 1].Position or character.Root.Position))
        local closest, movedAt = math.huge, os.clock()
        local hasJumped = false
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while true do
            if not character:IsAlive() or isValid and not isValid() then
                return false
            end
            if self:IsLocked() then
                if not waitUntil(WALK.LockSeconds, function()
                    return not character:IsAlive() or not self:IsLocked()
                end) then
                    return false
                end
                movedAt = os.clock()
                continue
            end
            local distance = self:Distance(point.Position)
            local touch = math.max(WALK.Touch, character.Humanoid.WalkSpeed * WALK.TouchSeconds)
            local isPassed = index < #points and flat(character.Root.Position - point.Position):Dot(heading) >= 0
            if distance <= (index == #points and 1 or touch) or isPassed or self:Distance(goal) <= reach then
                break
            end
            if distance < closest - 0.3 then
                closest, movedAt = distance, os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return false
            elseif not hasJumped and os.clock() - movedAt > WALK.JumpSeconds then
                hasJumped = true
                character.Humanoid.Jump = true
            end
            character.Humanoid:MoveTo(point.Position)
            task.wait()
        end
    end
    return true
end

function Modules.Walk:Break(goal)
    local beast = Modules.Beast:Read()
    local offset = flat(goal - Modules.Character.Root.Position)
    if not beast or offset.Magnitude < 0.1 or not (Modules.Control:IsOn("Smash") or Modules.Fight:IsFighting()) then
        return false
    end
    local reach = math.max(beast.Shape.Far, beast.Def.RootSize.X) + WALK.BreakMargin
    local origin = Vector3.new(beast.Root.Position.X, beast.Feet + beast.Shape.Top / 2, beast.Root.Position.Z)
    local nearest, distance
    for _, part in workspace:GetPartBoundsInRadius(origin, reach, Modules.Smash:Params()) do
        if part.CanCollide and Modules.Smash:IsBreakable(part, beast) then
            local gap = flat(Modules.Smash:Surface(part, origin) - origin)
            if gap:Dot(offset.Unit) > gap.Magnitude * 0.4 and (not distance or gap.Magnitude < distance) then
                nearest, distance = part, gap.Magnitude
            end
        end
    end
    local progress = Modules.Data:Progress()
    if nearest then
        local run = Modules.Control.Current
        Modules.Smash:Hit({
            Part = nearest,
        }, run and run.Job.Key or "Smash", WALK.BreakSeconds)
    end
    return Modules.Data:Progress() > progress
end

function Modules.Walk:StepAside(attempt)
    local character = Modules.Character
    local angle = math.random() * math.pi * 2
    self.Sides += 1
    character.Humanoid.Sit = false
    character.Humanoid.Jump = attempt % 2 == 0
    character.Humanoid:MoveTo(character.Root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep)
    task.wait(0.45)
end

function Modules.Walk:To(goal, reach, isValid, attempts)
    local failures, misses = 0, 0
    while Modules.Character:IsAlive() and self:Distance(goal) > reach do
        if isValid and not isValid() then
            return false
        end
        local before = self:Distance(goal)
        local points = before - reach > WALK.Direct and self:FindPath(goal)
        if not points then
            misses += before - reach > WALK.Direct and 1 or 0
            points = {{
                Position = goal,
                Action = Enum.PathWaypointAction.Walk,
            }}
        end
        if misses > WALK.Misses then
            break
        end
        self:Follow(points, goal, reach, isValid)
        if not Modules.Character:IsAlive() or isValid and not isValid() then
            return false
        end
        if before - self:Distance(goal) < 4 and self:Distance(goal) > reach then
            if not self:Break(goal) then
                failures += 1
                if failures >= (attempts or WALK.Attempts) then
                    break
                end
                self:StepAside(failures)
            end
        end
    end
    return Modules.Character:IsAlive() and self:Distance(goal) <= reach
end

local CONTROL = {
    HangSeconds = 60,
    RetrySeconds = 4,
    GapLowest = 0.5,
    GapRandom = 0.7,
}

Modules.Control.Jobs = {}
Modules.Control.Tasks = {}
Modules.Control.Switches = {}
Modules.Control.Session = Scope.new(Root)
Modules.Control.StartedAt = os.clock()
Modules.Control.SendAt = 0

function Modules.Control:Mark()
    self.SendAt = os.clock() + CONTROL.GapLowest + math.random() * CONTROL.GapRandom
end

function Modules.Control:Touch()
    if self.Current then
        self.Current.StartedAt = os.clock()
    end
end

function Modules.Control:IsBusy()
    for _, name in {"Rebirth", "Mutations", "Shop", "Animals", "Leaderboards"} do
        local panel = Game[name]
        if panel and panel.isOpen and panel.isOpen() then
            return true
        end
    end
    return not Modules.Character:IsAlive() or Modules.Fight:IsFighting() or Modules.Guard:Near() ~= nil
end

function Modules.Control:Halt()
    if self.Current then
        self.Current = nil
        Modules.Fight.Target = nil
        self.Session:Clean()
        Modules.Walk:Stop()
    end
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
    return self.Switches[key] == true or self.Auto == true and key ~= "Boss"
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
    if Modules.Guard.Watched ~= Modules.Character.Humanoid then
        Modules.Guard.Watched = Modules.Character.Humanoid
        Modules.Guard:Watch(Modules.Character.Humanoid)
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
        if os.clock() < self.SendAt then
            return
        end
        local success, wait = Modules.Errors:Guard(entry.Name, entry.Run, entry)
        entry.NextAt = os.clock() + (success and type(wait) == "number" and wait or entry.Interval)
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

local SMASH = {
    Radii = {40, 110, 260, 600, 1400},
    PerFrame = 1200,
    ParamSeconds = 10,
    ValuePower = 0.8,
    HardShare = 0.3,
    Hits = 3,
    CellLowest = 4,
    FlatTop = 1.6,
    FlatSize = 2,
    Debris = "RampageDebris",
    Tries = 4,
    WalkTries = 2,
    BlockedMost = 4,
    SwingSeconds = 0.15,
    BackTries = 2,
    BackSeconds = 0.5,
    HeightMargin = 0.5,
    StallSeconds = 4,
    SkipSeconds = 45,
    WorkSeconds = 25,
    HuddleShare = 0.5,
    TurnShare = 0.6,
    Ignored = {
        Lawn = true,
        Edging = true,
        Walkway = true,
        Driveway = true,
        Foundation = true,
        PorchBase = true,
        Water = true,
        IslandGrass = true,
        Kerb = true,
        HangarFloor = true,
        DepotPad = true,
        PadFill = true,
        PadRing = true,
        ParkingPad = true,
        BayLine = true,
    },
    Folders = {
        Ground = true,
        Roads = true,
        Markers = true,
        Pond = true,
    },
}

Modules.Smash.Skips = {}
Modules.Smash.Targets = 0
Modules.Smash.Failed = 0
Modules.Smash.Blocked = 0
Modules.Smash.ParamsAt = -math.huge

function Modules.Smash:AreaTitles()
    local titles = {}
    for _, name in Game.Config.MapFolders do
        table.insert(titles, (string.gsub(name, "(%l)(%u)", "%1 %2")))
    end
    return titles
end

function Modules.Smash:SetAreas(areas)
    self.Areas = areas
    self.ParamsAt = -math.huge
end

function Modules.Smash:Params()
    if os.clock() - self.ParamsAt < SMASH.ParamSeconds then
        return self.Filter
    end
    local folders = {}
    local titles = self:AreaTitles()
    for index, name in Game.Config.MapFolders do
        local map = workspace:FindFirstChild(name)
        if map and (self.Areas == nil or self.Areas[titles[index]]) then
            for _, folder in map:GetChildren() do
                if not SMASH.Folders[folder.Name] then
                    table.insert(folders, folder)
                end
            end
        end
    end
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = folders
    self.Filter = params
    self.ParamsAt = os.clock()
    return params
end

function Modules.Smash:IsBreakable(part, beast)
    if not part.Parent or not part.Anchored or SMASH.Ignored[part.Name] or part.CollisionGroup == SMASH.Debris then
        return false
    end
    local size = part.Size
    if not beast.BreaksAll and math.max(size.X, size.Y, size.Z) > beast.Might then
        return false
    end
    return not (size.Y <= SMASH.FlatSize and part.Position.Y + size.Y / 2 <= SMASH.FlatTop)
end

function Modules.Smash:Surface(part, position)
    local half = part.Size / 2
    local point = part.CFrame:PointToObjectSpace(position)
    return part.CFrame:PointToWorldSpace(Vector3.new(
        math.clamp(point.X, -half.X, half.X),
        math.clamp(point.Y, -half.Y, half.Y),
        math.clamp(point.Z, -half.Z, half.Z)
    ))
end

function Modules.Smash:Skip(position, radius)
    self.Failed += 1
    table.insert(self.Skips, {
        Position = position,
        Radius = radius,
        Until = os.clock() + SMASH.SkipSeconds,
    })
end

function Modules.Smash:IsSkipped(position)
    for index = #self.Skips, 1, -1 do
        local skip = self.Skips[index]
        if os.clock() > skip.Until then
            table.remove(self.Skips, index)
        elseif (skip.Position - position).Magnitude < skip.Radius then
            return true
        end
    end
    return false
end

function Modules.Smash:Search(beast, radius, dangers)
    local origin = Vector3.new(beast.Root.Position.X, beast.Feet + math.min(beast.Shape.Top, beast.Size) / 2, beast.Root.Position.Z)
    local size = math.max(beast.Shape.Far - beast.Shape.Near, SMASH.CellLowest)
    local cells = {}
    for index, part in workspace:GetPartBoundsInRadius(origin, radius, self:Params()) do
        if index % SMASH.PerFrame == 0 then
            task.wait()
        end
        if self:IsBreakable(part, beast) then
            local extents = part.ExtentsSize
            local height = part.Position.Y
            if height - extents.Y / 2 < beast.Top - SMASH.HeightMargin and height + extents.Y / 2 > beast.Feet then
                local surface = self:Surface(part, origin)
                local key = Vector3.new(surface.X // size, 0, surface.Z // size)
                local volume = part.Size.X * part.Size.Y * part.Size.Z
                local value = volume ^ SMASH.ValuePower
                if math.max(part.Size.X, part.Size.Y, part.Size.Z) > beast.Might then
                    value *= SMASH.HardShare
                end
                local distance = flat(surface - origin).Magnitude
                local cell = cells[key]
                if not cell then
                    cell = {
                        Value = 0,
                        Distance = math.huge,
                    }
                    cells[key] = cell
                end
                cell.Value += value
                if distance < cell.Distance then
                    cell.Distance, cell.Part, cell.Point = distance, part, surface
                end
            end
        end
    end
    local best, most
    local hitting = SMASH.Hits * Modules.Beast:Cooldown(beast.State)
    for _, cell in cells do
        if not self:IsSkipped(cell.Point) and Modules.Guard:IsSafe(cell.Point, dangers) then
            local score = cell.Value / (math.max(cell.Distance - beast.Shape.Far, 0) / beast.Speed + hitting)
            if not most or score > most then
                best, most = cell, score
            end
        end
    end
    return best
end

function Modules.Smash:Find()
    local dangers = Modules.Guard:Dangers()
    for _, radius in SMASH.Radii do
        local beast = Modules.Beast:Read()
        if not beast or not Modules.Character:IsAlive() then
            return nil
        end
        local cell = radius > beast.Shape.Far * 1.5 and self:Search(beast, radius, dangers)
        if cell then
            return cell
        end
    end
    return nil
end

function Modules.Smash:Wants()
    return Modules.Control:IsOn("Smash") and Modules.Character:IsAlive()
end

function Modules.Smash:Swing()
    local beast = Modules.Beast:Read()
    if beast and Modules.Beast:Count(beast) > 0 then
        Modules.Beast:Attack(beast)
    end
end

function Modules.Smash:Hit(target, key, seconds)
    key = key or "Smash"
    local startedAt, progressAt = os.clock(), os.clock()
    local progress, tries, isTurning = Modules.Data:Progress(), 0, false
    while Modules.Character:IsAlive() and Modules.Control:IsOn(key) and not Modules.Control:IsInterrupted(key) do
        local beast = Modules.Beast:Read()
        if not beast or not self:IsBreakable(target.Part, beast) then
            return true
        end
        if Modules.Data:Progress() > progress then
            progress, tries, progressAt = Modules.Data:Progress(), 0, os.clock()
            Modules.Control:Touch()
        end
        if tries >= SMASH.Tries or os.clock() - progressAt > SMASH.StallSeconds then
            return false
        end
        if os.clock() - startedAt > (seconds or SMASH.WorkSeconds) then
            return true
        end
        if Modules.Guard:IsTouching(Modules.Beast:Block(beast)) then
            return true
        end
        local point = self:Surface(target.Part, beast.Root.Position)
        local offset = flat(point - beast.Root.Position)
        local humanoid = beast.State.hum
        if offset.Magnitude < beast.Shape.Far * SMASH.TurnShare then
            isTurning = true
        elseif offset.Magnitude > beast.Shape.Far then
            isTurning = false
        end
        if offset.Magnitude > beast.Shape.Far * SMASH.HuddleShare and not (isTurning and beast.Shape.Angle ~= 0) then
            humanoid:MoveTo(point)
        else
            Modules.Beast:Aim(beast, offset)
        end
        local count = Modules.Beast:Count(beast)
        if count > 0 then
            if Modules.Control:IsOn("Special") and Modules.Beast:Count(beast, BEAST.SpecialRange) >= BEAST.SpecialLeast then
                Modules.Beast:UseSpecial(beast)
            end
            if Modules.Beast:Attack(beast) then
                tries += 1
                if tries == SMASH.BackTries and offset.Magnitude > 0.1 then
                    humanoid:MoveTo(beast.Root.Position - offset.Unit * beast.Shape.Far)
                    task.wait(SMASH.BackSeconds)
                end
            end
        end
        task.wait(0.05)
    end
    return true
end

function Modules.Smash:Run()
    while self:Wants() and not Modules.Control:IsInterrupted("Smash") do
        local target = self:Find()
        if not target then
            Modules.Walk:Stop()
            return false
        end
        self.Targets += 1
        local beast = Modules.Beast:Read()
        if not beast then
            return
        end
        local checkedAt, swungAt = os.clock(), os.clock()
        local isReached = Modules.Walk:To(target.Point, beast.Shape.Far, function()
            if os.clock() - checkedAt > 0.5 then
                checkedAt = os.clock()
                local now = Modules.Beast:Read()
                return now ~= nil and now.Def == beast.Def and self:IsBreakable(target.Part, now)
                    and Modules.Guard:IsSafe(target.Point, Modules.Guard:Dangers())
                    and not Modules.Control:IsInterrupted("Smash")
            end
            if os.clock() - swungAt > SMASH.SwingSeconds and os.clock() >= Modules.Beast.NextAt then
                swungAt = os.clock()
                self:Swing()
            end
            return self:Wants()
        end, SMASH.WalkTries)
        if isReached then
            self.Blocked = 0
            Modules.Control:Touch()
            if not self:Hit(target) then
                self:Skip(target.Point, math.max(beast.Shape.Far - beast.Shape.Near, 2))
            end
        elseif Modules.Character:IsAlive() and target.Part.Parent and self:IsBreakable(target.Part, beast) then
            self.Blocked += 1
            self:Skip(target.Point, math.max(beast.Shape.Far, SMASH.CellLowest) * math.min(self.Blocked, SMASH.BlockedMost))
        end
        Modules.Control:Touch()
        task.wait(0.03 + math.random() * 0.12)
    end
end

Modules.Control:AddTask({
    Key = "Special",
    Name = "Auto Use Special",
    Interval = 0.5,
    Run = function()
        local beast = not Modules.Control.Current and Modules.Character:IsAlive() and Modules.Beast:Read()
        if beast and Modules.Beast:Count(beast, BEAST.SpecialRange) >= BEAST.SpecialLeast then
            Modules.Beast:UseSpecial(beast)
        end
    end,
})

local EVOLVE = {
    Seconds = 6,
    PanelSeconds = 3,
    ReadSeconds = 1.6,
    DeathWait = 2,
}

Modules.Evolve.Count = 0
Modules.Evolve.Rebirths = 0

function Modules.Evolve:MayRebirth()
    return not Script.Destroyed and Modules.Control:IsOn("Rebirth") and Modules.Character:IsAlive()
        and Game.Rebirth.isOpen() and Game.Rebirth.ready()
        and not Modules.Fight:IsFighting() and Modules.Guard:Near() == nil
end

function Modules.Evolve:ClosePanel()
    if self.HasPanel then
        self.HasPanel = false
        Game.Rebirth.close()
    end
end

Root:Add(function()
    Modules.Evolve:ClosePanel()
end)

function Modules.Evolve:Wait(name, before)
    return waitUntil(EVOLVE.Seconds, function()
        return Modules.Data:Number(name) ~= before
    end)
end

Modules.Control:AddTask({
    Key = "Evolve",
    Name = "Auto Evolve",
    Interval = 0.4,
    Run = function()
        local data = Modules.Data
        if data:IsLast() or not data:IsFull() or not Modules.Character:IsAlive() then
            return
        end
        pause()
        local before = data:Number("EvoStage")
        if not data:IsFull() or data:IsLast() or not Modules.Control:IsOn("Evolve") then
            return
        end
        Modules.Control:Mark()
        Game.Evolve.request()
        if Modules.Evolve:Wait("EvoStage", before) then
            Modules.Evolve.Count += 1
            return 1
        end
        return 2
    end,
})

Modules.Control:AddTask({
    Key = "Rebirth",
    Name = "Auto Rebirth",
    Interval = 1,
    Run = function()
        local data = Modules.Data
        if not data:IsLast() or not data:IsFull() or not Game.Rebirth.ready() or Modules.Control:IsBusy() then
            return
        end
        pause()
        if not Modules.Control:IsOn("Rebirth") or Modules.Control:IsBusy() then
            return
        end
        local before = data:Number("EvoRebirths")
        Modules.Evolve.HasPanel = true
        Game.Evolve.request()
        if not waitUntil(EVOLVE.PanelSeconds, Game.Rebirth.isOpen) then
            Modules.Evolve.HasPanel = false
            return 5
        end
        waitUntil(EVOLVE.ReadSeconds + math.random(), function()
            return not Modules.Evolve:MayRebirth()
        end)
        local mayRebirth = Modules.Evolve:MayRebirth()
        if mayRebirth then
            Modules.Control:Mark()
            Game.Evolve.rebirth()
        end
        Modules.Evolve:ClosePanel()
        if not mayRebirth then
            return 5
        end
        if Modules.Evolve:Wait("EvoRebirths", before) then
            Modules.Evolve.Rebirths += 1
            return 3
        end
        return 10
    end,
})

Modules.Control:AddTask({
    Key = "Respawn",
    Name = "Auto Respawn",
    Interval = 0.5,
    Run = function()
        local screen = Modules.Data:Screen("Death")
        if not screen then
            return
        end
        local holder = screen:FindFirstChild("Respawn", true)
        local button = holder and holder:FindFirstChildWhichIsA("ImageButton", true)
        task.wait(EVOLVE.DeathWait + math.random())
        if button and screen.Enabled then
            press(button.Activated)
            waitUntil(EVOLVE.Seconds, function()
                return not screen.Enabled
            end)
        end
    end,
})

Modules.Fight.Zones = {}
Modules.Fight.HitAt = -math.huge
Modules.Fight.Officer = 0
Modules.Fight.Bosses = 0
Modules.Fight.RestUntil = 0

function Modules.Fight:IsFighting()
    return self.Target ~= nil
end

function Modules.Fight:Officers()
    local folder = workspace:FindFirstChild("RampageEvents")
    local list = {}
    for _, model in folder and folder:GetChildren() or {} do
        if model.Name == "Officer" and model:IsA("Model") and (tonumber(model:GetAttribute("Hp")) or 0) > 0 then
            table.insert(list, model)
        end
    end
    return list
end

function Modules.Fight:Boss()
    local folder = workspace:FindFirstChild("RampageEvents")
    local boss = folder and folder:FindFirstChild("Boss")
    return boss and boss:GetAttribute("Up") == true and (tonumber(boss:GetAttribute("Hp")) or 0) > 0 and boss or nil
end

function Modules.Fight:Nearest()
    local nearest, distance
    for _, officer in self:Officers() do
        local away = Modules.Walk:Distance(officer:GetPivot().Position)
        if away < FIGHT.Range and (not distance or away < distance) then
            nearest, distance = officer, away
        end
    end
    return nearest
end

function Modules.Fight:HasPlayers(position)
    local beast = Modules.Beast:Read()
    return not beast or Modules.Guard:IsTouching(math.max(Modules.Beast:Block(beast) + beast.Shape.Far, GUARD.Peaceful), position)
end

function Modules.Fight:CanFight(target, rank, range)
    local state = Modules.Beast:State()
    if not target or not state or os.clock() < self.RestUntil then
        return false
    end
    local position = target:GetPivot().Position
    local least = self:IsFighting() and FIGHT.LeaveHealth or FIGHT.StartHealth
    return (Modules.Beast:Rank(state.name) or 0) >= rank and Modules.Walk:Distance(position) < range
        and Modules.Guard:Health() >= least and not self:HasPlayers(position)
end

function Modules.Fight:Dodge()
    local now = workspace:GetServerTimeNow()
    local root = Modules.Character.Root
    local origin = root.Position
    local margin = math.max(root.Size.X, root.Size.Z) / 2 + FIGHT.DodgeMargin
    for index = #self.Zones, 1, -1 do
        local zone = self.Zones[index]
        local offset = flat(origin - zone.Position)
        if now > zone.Until then
            table.remove(self.Zones, index)
        elseif zone.Radius then
            local reach = zone.Radius + margin
            if offset.Magnitude < reach then
                local away = offset.Magnitude > 0.1 and offset.Unit or Vector3.xAxis
                return zone.Position + away * (reach + 2)
            end
        else
            local along = offset:Dot(zone.Direction)
            local side = zone.Direction:Cross(Vector3.yAxis)
            local across = offset:Dot(side)
            if along > -margin and along < zone.Length and math.abs(across) < zone.Width / 2 + margin then
                return origin + side * ((across >= 0 and 1 or -1) * (zone.Width / 2 + margin + 2 - math.abs(across)))
            end
        end
    end
    return nil
end

function Modules.Fight:Battle(target, size, isOn)
    self.Target = target
    local startedAt, progressAt, clearAt = os.clock(), os.clock(), os.clock()
    local least, closest = math.huge, math.huge
    while Modules.Character:IsAlive() and isOn() and os.clock() - startedAt < FIGHT.Seconds do
        local beast = Modules.Beast:Read()
        if not beast then
            break
        end
        if not Modules.Guard:IsTouching(Modules.Beast:Block(beast)) then
            clearAt = os.clock()
        end
        local position = target:GetPivot().Position
        local offset = flat(position - beast.Root.Position)
        local gap = math.max(offset.Magnitude - size, 0)
        local health = tonumber(target:GetAttribute("Hp")) or 0
        if health < least or gap < closest - 1 then
            least, closest, progressAt = math.min(health, least), math.min(gap, closest), os.clock()
            Modules.Control:Touch()
        end
        if os.clock() - progressAt > FIGHT.StallSeconds or os.clock() - clearAt > FIGHT.BlockSeconds then
            self.RestUntil = os.clock() + FIGHT.LeaveSeconds
            break
        end
        local escape = self:Dodge()
        if escape then
            beast.State.hum:MoveTo(escape)
        elseif gap > FIGHT.PathRange then
            Modules.Walk:To(position, FIGHT.PathRange * 0.6 + size, function()
                return isOn() and flat(target:GetPivot().Position - position).Magnitude < FIGHT.Drift + gap * FIGHT.DriftShare and not self:Dodge()
            end)
            clearAt = os.clock()
        else
            local reach = beast.Shape.Far * FIGHT.Share
            if gap > reach then
                beast.State.hum:MoveTo(position)
            elseif gap < beast.Shape.Near then
                beast.State.hum:MoveTo(beast.Root.Position - offset.Unit * 3)
            end
            if gap <= beast.Shape.Far and gap >= beast.Shape.Near and Modules.Beast:Aim(beast, offset) then
                if Modules.Control:IsOn("Special") then
                    Modules.Beast:UseSpecial(beast)
                end
                Modules.Beast:Attack(beast)
            end
        end
        task.wait(0.05)
    end
    self.Target = nil
    Modules.Walk:Stop()
    if Modules.Guard:Health() < FIGHT.LeaveHealth or os.clock() - startedAt >= FIGHT.Seconds then
        self.RestUntil = math.max(self.RestUntil, os.clock() + FIGHT.RestSeconds)
    end
end

function Modules.Fight:Start()
    Root:Connect(Remotes:WaitForChild("Events").OnClientEvent, function(kind, action, ...)
        Modules.Errors:Guard("Events", self.Hear, self, kind, action, ...)
    end)
end

function Modules.Fight:Hear(kind, action, first, second, third, fourth, fifth, sixth)
    if kind == "AnimalControl" then
        if action == "Tased" then
            self.HitAt = os.clock()
        elseif action == "Reward" then
            self.Officer += 1
        end
    elseif kind == "Boss" then
        if action == "Round" then
            self.HitAt = os.clock() + third
            table.insert(self.Zones, {
                Position = first,
                Radius = second,
                Until = fourth + third + 0.25,
            })
        elseif action == "Lanes" then
            for index, direction in second do
                self.HitAt = os.clock() + fifth[index]
                table.insert(self.Zones, {
                    Position = first,
                    Direction = direction,
                    Width = third,
                    Length = fourth,
                    Until = sixth + fifth[index] + 0.25,
                })
            end
        elseif action == "Won" then
            self.Bosses += 1
        end
    end
end

Modules.Control:Add({
    Key = "Avoid",
    Name = "Keep Distance",
    Ready = function()
        return not Modules.Fight:IsFighting() and Modules.Guard:Near() ~= nil
    end,
    Run = function()
        Modules.Guard.Flights += 1
        local isNew = true
        while isNew or Modules.Guard:Near() do
            isNew = false
            local point = Modules.Guard:Escape(Modules.Guard:Dangers())
            if not point or not Modules.Character:IsAlive() then
                return false
            end
            Modules.Walk:To(point, 12)
            Modules.Control:Touch()
            task.wait(0.1)
        end
    end,
})

Modules.Control:Add({
    Key = "Boss",
    Name = "Auto Fight Boss",
    Ready = function()
        return Modules.Fight:CanFight(Modules.Fight:Boss(), FIGHT.BossRank, FIGHT.BossRange)
    end,
    Run = function()
        local boss = Modules.Fight:Boss()
        Modules.Fight:Battle(boss, FIGHT.BossSize, function()
            return Modules.Fight:Boss() == boss and Modules.Fight:CanFight(boss, FIGHT.BossRank, FIGHT.BossRange)
        end)
    end,
})

Modules.Control:Add({
    Key = "Officers",
    Name = "Auto Fight Animal Control",
    Ready = function()
        return Modules.Fight:CanFight(Modules.Fight:Nearest(), FIGHT.OfficerRank, FIGHT.Range)
    end,
    Run = function()
        local officer = Modules.Fight:Nearest()
        Modules.Fight:Battle(officer, FIGHT.OfficerSize, function()
            return officer.Parent ~= nil and (tonumber(officer:GetAttribute("Hp")) or 0) > 0
                and Modules.Fight:CanFight(officer, FIGHT.OfficerRank, FIGHT.Range)
        end)
    end,
})

Modules.Control:Add({
    Key = "Smash",
    Name = "Auto Smash",
    Ready = function()
        return true
    end,
    Detail = function()
        local state = Modules.Beast:State()
        return state and (state.def.Base or state.name)
    end,
    Run = function()
        return Modules.Smash:Run()
    end,
})

local MUTATIONS = {
    Weights = {
        Points = 10,
        Reach = 6,
        Speed = 4,
        Charge = 4,
        Luck = 1,
        Health = 1.5,
        Armor = 1.5,
        Heal = 0.3,
        Steady = 0.3,
        Kills = 0.2,
    },
    Proc = 0.6,
    Seconds = 4,
    FailSeconds = 60,
}

Modules.Mutations.Rolled = 0

function Modules.Mutations:Owned()
    local owned = {}
    for id, stars in string.gmatch(Modules.Data:Text("MutOwn"), "(%w+):(%d+)") do
        owned[id] = tonumber(stars)
    end
    return owned
end

function Modules.Mutations:Worn()
    local worn = {}
    for id in string.gmatch(Modules.Data:Text("MutEq"), "%w+") do
        table.insert(worn, id)
    end
    return worn
end

function Modules.Mutations:Entry(id)
    for _, entry in Game.Config.Mutations.List do
        if entry.Id == id then
            return entry
        end
    end
    return nil
end

function Modules.Mutations:Bonus(name)
    local config, owned, total = Game.Config.Mutations, self:Owned(), 0
    for _, id in self:Worn() do
        local entry = self:Entry(id)
        if entry and type(entry[name]) == "number" then
            total += entry[name] * (1 + config.StarStep * (math.clamp(owned[id] or 1, 1, config.MaxStars) - 1))
        end
    end
    return math.min(total, config.Caps[name] or math.huge)
end

function Modules.Mutations:Score(id, stars)
    local entry = self:Entry(id)
    if not entry then
        return 0
    end
    local config = Game.Config.Mutations
    local factor = 1 + config.StarStep * (math.clamp(stars or 1, 1, config.MaxStars) - 1)
    local score = entry.Rarity * 0.01
    for name, weight in MUTATIONS.Weights do
        if type(entry[name]) == "number" then
            score += math.min(entry[name] * factor, config.Caps[name] or math.huge) * weight
        end
    end
    if entry.Proc then
        score += MUTATIONS.Proc * factor * entry.Rarity / 6
    end
    return score
end

function Modules.Mutations:Titles()
    local titles = {}
    for _, id in self:Worn() do
        local entry = self:Entry(id)
        table.insert(titles, entry and entry.Name or id)
    end
    return #titles > 0 and table.concat(titles, ", ") or "None"
end

Modules.Control:AddTask({
    Key = "Roll",
    Name = "Auto Roll Mutations",
    Interval = 3,
    Run = function()
        local rolls = Modules.Data:Number("MutRolls")
        if rolls < 1 or Modules.Control:IsBusy() then
            return
        end
        pause()
        if not Modules.Control:IsOn("Roll") or Modules.Control:IsBusy() then
            return
        end
        send("Mutations", "Roll")
        if waitUntil(MUTATIONS.Seconds, function()
            return Modules.Data:Number("MutRolls") < rolls
        end) then
            Modules.Mutations.Rolled += 1
            return 2.5 + math.random() * 1.5
        end
        return MUTATIONS.FailSeconds
    end,
})

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 3,
    Run = function()
        local mutations = Modules.Mutations
        if Modules.Control:IsBusy() then
            return
        end
        pause()
        if not Modules.Control:IsOn("Equip") or Modules.Control:IsBusy() then
            return
        end
        local owned, worn = mutations:Owned(), mutations:Worn()
        local best, most
        for id, stars in owned do
            local score = mutations:Score(id, stars)
            if not table.find(worn, id) and (not most or score > most) then
                best, most = id, score
            end
        end
        if not best then
            return
        end
        local before = Modules.Data:Text("MutEq")
        local function isChanged()
            return Modules.Data:Text("MutEq") ~= before
        end
        if #worn >= math.max(Modules.Data:Number("MutSlots"), 1) then
            local weakest, least
            for _, id in worn do
                local score = mutations:Score(id, owned[id])
                if not least or score < least then
                    weakest, least = id, score
                end
            end
            if least >= most - 0.001 then
                return
            end
            send("Mutations", "Unequip", weakest)
            if not waitUntil(MUTATIONS.Seconds, isChanged) then
                return MUTATIONS.FailSeconds
            end
            before = Modules.Data:Text("MutEq")
            pause()
        end
        send("Mutations", "Equip", best)
        return waitUntil(MUTATIONS.Seconds, isChanged) and 2 or MUTATIONS.FailSeconds
    end,
})

local SKIP = {
    Kinds = {
        EvolveCharge = true,
        Evolve = true,
    },
    Effects = {"flash", "wash", "edge", "fov", "fovHold"},
    Cuts = {"AnimalControlCut", "BossCut"},
    CutSeconds = 10,
}

Modules.Skip.Scope = Scope.new(Root)
Modules.Skip.Skipped = 0

function Modules.Skip:Replace(module, name, build)
    local original = module and module[name]
    if type(original) ~= "function" then
        return
    end
    local replacement = build(original)
    module[name] = replacement
    self.Scope:Add(function()
        if module[name] == replacement then
            module[name] = original
        end
    end)
end

function Modules.Skip:FreeCamera()
    local camera = workspace.CurrentCamera
    if os.clock() > (self.CutUntil or 0) or not camera or camera.CameraType ~= Enum.CameraType.Scriptable then
        return
    end
    for _, name in SKIP.Cuts do
        pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, name)
    end
    camera.CameraType = Enum.CameraType.Custom
    local state = Modules.Beast:State()
    if state then
        camera.CameraSubject = state.hum
    end
    self.Skipped += 1
end

function Modules.Skip:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    self:Replace(Game.EvolveFx, "fx", function(original)
        return function(kind, ...)
            if SKIP.Kinds[kind] then
                self.Skipped += 1
                return true
            end
            return original(kind, ...)
        end
    end)
    for _, name in SKIP.Effects do
        self:Replace(Game.Juice, name, function()
            return function() end
        end)
    end
    self.Scope:Connect(Remotes:WaitForChild("Events").OnClientEvent, function(_, action)
        if action == "Arrive" then
            self.CutUntil = os.clock() + SKIP.CutSeconds
        end
    end)
    self.Scope:Connect(Services.RunService.Heartbeat, function()
        Modules.Errors:Guard("Skip Animation", self.FreeCamera, self)
    end)
end

Modules.Ads.Scope = Scope.new(Root)

function Modules.Ads:SetHidden(hidden)
    self.Scope:Clean()
    if not hidden then
        return
    end
    local gui = LocalPlayer.PlayerGui
    local function check(screen)
        if screen.Name == "Evolution" then
            local slot = screen:FindFirstChild("SkipSlot", true)
            local offer = type(Game.Evolve.skipOffer) == "function" and Game.Evolve.skipOffer()
            if slot and not (offer and offer.free) then
                self.Scope:Override(slot, "Visible", false)
            end
        elseif screen.Name == "Death" then
            for _, name in {"Revive", "Pitch"} do
                local offer = screen:FindFirstChild(name, true)
                if offer and Modules.Data:Number("EvoRevives") == 0 then
                    self.Scope:Override(offer, "Visible", false)
                end
            end
        end
    end
    for _, name in {"EvoRevives", "EvoSkips", "EvoStage"} do
        self.Scope:Connect(LocalPlayer:GetAttributeChangedSignal(name), function()
            task.defer(function()
                if Modules.Control.Hidden then
                    Modules.Errors:Guard("Remove Ads", self.SetHidden, self, true)
                end
            end)
        end)
    end
    Modules.Control.Hidden = true
    self.Scope:Add(function()
        Modules.Control.Hidden = false
    end)
    for _, screen in gui:GetChildren() do
        Modules.Errors:Guard("Remove Ads", check, screen)
    end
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
    Modules.Display:SetEffectsHidden("Smart Anti Lag", true)
    self.Scope:Add(function()
        Modules.Display:SetEffectsHidden("Smart Anti Lag", false)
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
    Samples = 25,
}

Modules.Stats.Samples = {}
Modules.Stats.Points = 0

function Modules.Stats:Start()
    local stage, power, target = nil, 0, 0
    Root:Loop("Stats", STATS.Interval / 5, function()
        local data = Modules.Data
        local nowStage, nowPower = data:Number("EvoStage"), data:Number("EvoPower")
        if stage == nowStage then
            self.Points += math.max(nowPower - power, 0)
        elseif stage and nowStage == stage + 1 then
            self.Points += math.max(target - power, 0) + nowPower
        end
        stage, power, target = nowStage, nowPower, data:Number("EvoTarget")
    end)
    Root:Loop("Stats", STATS.Interval, function()
        table.insert(self.Samples, {
            At = os.clock(),
            Points = self.Points,
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:PerSecond()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At == first.At then
        return 0
    end
    return (last.Points - first.Points) / (last.At - first.At)
end

function Modules.Stats:NextSeconds()
    local rate = self:PerSecond()
    local left = Modules.Data:Number("EvoTarget") - Modules.Data:Number("EvoPower")
    return rate > 0 and math.max(left, 0) / rate or math.huge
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
    ["Auto Smash"] = "auto farm, attack, click, destroy, break, buildings, points, power, auto clicker",
    ["Auto Use Special"] = "e, ability, skill, signature, super attack",
    ["Auto Evolve"] = "r, next animal, stage, level up, grow",
    ["Auto Rebirth"] = "prestige, reset, bonus, points, multiplier",
    ["Areas"] = "map, town, downtown, airport, park, uptown, military base, zone",
    ["Skip Animation"] = "fast, cutscene, camera, effects, no animation, instant, evolve, flash",
    ["Keep Distance"] = "players, pvp, safe, flee, run away, escape, avoid, protection",
    ["Auto Respawn"] = "death, revive, dead, killed",
    ["Auto Fight Animal Control"] = "police, officers, taser, event, npc",
    ["Auto Fight Boss"] = "cerberus, hellfire, event, raid, npc",
    ["Auto Roll Mutations"] = "spin, luck, free rolls, gacha",
    ["Auto Equip Best"] = "mutations, slots, wear, best",
    ["Remove Ads"] = "advertisement, robux, offers, skip button, revive, popup",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, background, optimize",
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
    Description = `+1 Animal Rampage V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "AnimalRampage",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/AnimalRampage/Languages/{}.json",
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
Modules.Fight:Start()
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
        Title = "Safety",
        Icon = "shield",
        Color = COLORS.Blue,
    },
    {
        Title = "Mutations",
        Icon = "dna",
        Color = COLORS.Purple,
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

    local SmashSection = Tabs.Farming:Section({
        Title = "Smashing",
    })
    addSwitch(SmashSection, "Auto Smash", "Smash", "hammer", COLORS.Orange)
    addSwitch(SmashSection, "Auto Use Special", "Special", "zap", COLORS.Yellow)
    SmashSection:Dropdown({
        Title = "Areas",
        Icon = "map",
        Color = COLORS.Green,
        Values = Modules.Smash:AreaTitles(),
        Default = Modules.Smash:AreaTitles(),
        Multi = true,
        Callback = function(titles)
            Modules.Smash:SetAreas(selected(titles))
        end,
    })
    local SkipSwitch = SmashSection:Switch({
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

    local EvolveSection = Tabs.Farming:Section({
        Title = "Evolution",
    })
    addSwitch(EvolveSection, "Auto Evolve", "Evolve", "trending-up", COLORS.Green)
    addSwitch(EvolveSection, "Auto Rebirth", "Rebirth", "refresh-cw", COLORS.Purple)

    local EventSection = Tabs.Farming:Section({
        Title = "Events",
    })
    addSwitch(EventSection, "Auto Fight Animal Control", "Officers", "siren", COLORS.Blue)
    addSwitch(EventSection, "Auto Fight Boss", "Boss", "skull", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local SafetySection = Tabs.Safety:Section({
        Title = "Safety",
    })
    addSwitch(SafetySection, "Keep Distance", "Avoid", "footprints", COLORS.Blue)
    addSwitch(SafetySection, "Auto Respawn", "Respawn", "heart-pulse", COLORS.Red)
end

do
    local MutationSection = Tabs.Mutations:Section({
        Title = "Mutations",
    })
    addSwitch(MutationSection, "Auto Roll Mutations", "Roll", "dices", COLORS.Purple)
    addSwitch(MutationSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
end

do
    local number = Modules.Format.Number
    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Evolutions", "trending-up", COLORS.Green},
        {"Rebirths", "refresh-cw", COLORS.Purple},
        {"Officers Beaten", "siren", COLORS.Blue},
        {"Mutations Rolled", "dices", COLORS.Yellow},
        {"Deaths", "skull", COLORS.Red},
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
        {"Animal", "paw-print", COLORS.Orange},
        {"Stage", "layers", COLORS.Blue},
        {"Points", "zap", COLORS.Yellow},
        {"Points per Second", "gauge", COLORS.Green},
        {"Next Evolution In", "clock", COLORS.Cyan},
        {"Total Rebirths", "refresh-cw", COLORS.Purple},
        {"Destroyed", "hammer", COLORS.Orange},
        {"Equipped", "dna", COLORS.Purple},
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
        show(labels["Evolutions"], tostring(Modules.Evolve.Count))
        show(labels["Rebirths"], tostring(Modules.Evolve.Rebirths))
        show(labels["Officers Beaten"], tostring(Modules.Fight.Officer))
        show(labels["Mutations Rolled"], tostring(Modules.Mutations.Rolled))
        show(labels["Deaths"], tostring(Modules.Guard.Deaths))
        show(ProblemLabel, Modules.Errors.Last or "None")
        local animal = data:Text("EvoAnimal")
        show(labels["Animal"], animal ~= "" and animal or "None")
        show(labels["Stage"], `{data:Number("EvoStage")} / {Game.Config.Evolution.Stages}`)
        show(labels["Points"], `{number(data:Number("EvoPower"))} / {number(data:Number("EvoTarget"))}`)
        show(labels["Points per Second"], number(Modules.Stats:PerSecond()))
        local seconds = Modules.Stats:NextSeconds()
        show(labels["Next Evolution In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
        show(labels["Total Rebirths"], tostring(data:Number("EvoRebirths")))
        show(labels["Destroyed"], number(data:Number("StatDestroyed")))
        show(labels["Equipped"], Modules.Mutations:Titles())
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
