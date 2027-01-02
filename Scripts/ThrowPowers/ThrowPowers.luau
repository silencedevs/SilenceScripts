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
    TeleportService = game:GetService("TeleportService"),
    UserInputService = game:GetService("UserInputService"),
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceThrowPowers then
    Environment.SilenceThrowPowers:Destroy()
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
    if Environment.SilenceThrowPowers == self then
        Environment.SilenceThrowPowers = nil
    end
end

Environment.SilenceThrowPowers = Script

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

if _G.SilenceThrowPowersRuntime then
    pcall(_G.SilenceThrowPowersRuntime.Destroy, _G.SilenceThrowPowersRuntime)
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
    Ads = {},
    Train = {},
    Quests = {},
    Heroes = {},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceThrowPowers then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

local Controllers = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")

local function controller(name)
    local success, result = Modules.Errors:Guard("Game", function()
        return requireModule(assert(Controllers:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`))
    end)
    return success and result or nil
end

local function findController(name, folder)
    local parent = folder and Controllers:FindFirstChild(folder) or Controllers
    local module = parent:FindFirstChild(name)
    if not module then
        return nil
    end
    local success, result = Modules.Errors:Guard("Game", requireModule, module)
    return success and result or nil
end

local Game = {
    Remotes = loadModule("Shared/Remotes"),
    Areas = loadModule("Shared/AreaUtil"),
    Roll = loadModule("Shared/AnimalRoll"),
    Balance = loadModule("Shared/BalanceCurve"),
    Mutations = loadModule("Shared/Mutations"),
    Boosts = loadModule("Shared/Boosts"),
    Config = loadModule("Config/GameConfig"),
    AreaList = loadModule("Config/AreasConfig"),
    Heroes = loadModule("AnimalsData"),
    Economy = loadModule("Config/AnimalEconomy"),
    Powers = loadModule("Config/FoodsConfig"),
    Bars = loadModule("Config/StandsConfig"),
    Levels = loadModule("Config/LevelConfig"),
    Fences = loadModule("Config/FenceConfig"),
    Rarities = loadModule("Config/RarityConfig"),
    MutationList = loadModule("Config/MutationsConfig"),
    Rewards = findModule("Config/RewardsConfig"),
    Quests = findModule("Config/QuestConfig"),
    Index = findModule("Config/IndexConfig"),
    Fuse = findModule("Config/FuseConfig"),
    Data = controller("DataController"),
    State = controller("ClientState"),
    Input = controller("InputActions"),
    Training = controller("TrainingController"),
    Throw = controller("ThrowController"),
    Reveal = findController("RevealSequence"),
    Cinematic = findController("ThrowCinematic"),
    Strike = findController("DoomStrike"),
    Arrivals = findController("Arrivals"),
    SkyDrop = findController("SkyDrop"),
    Camera = findController("CameraRig"),
    Screen = findController("ScreenFX"),
    Movement = findController("Movement"),
    Eggs = findController("EggController"),
    EggList = findModule("Config/EggsConfig"),
    Ring = findController("RingRushFlight", "RingRush"),
    Window = findController("RewardsController"),
    Graphics = findController("GraphicsMode"),
    Settings = findController("GameSettings"),
    Offline = findController("OfflineEarnings"),
}
Game.IsSupported = type(firesignal) == "function" or type(getconnections) == "function"
for _, name in {
    "Remotes", "Areas", "Roll", "Balance", "Mutations", "Boosts", "Config", "AreaList", "Heroes", "Economy", "Powers",
    "Bars", "Levels", "Fences", "Rarities", "MutationList", "Data", "State", "Input", "Training", "Throw",
} do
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
    local result = Game.Remotes.Invoke(name, ...)
    return type(result) == "table" and result or {}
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

local function confirm()
    local action = Game.Input.GetAction("Confirm")
    action:Fire(true)
    task.wait(0.05 + math.random() * 0.04)
    action:Fire(false)
end

local function trigger(prompt)
    if type(fireproximityprompt) == "function" then
        fireproximityprompt(prompt)
        return
    end
    prompt:InputHoldBegin()
    task.wait(prompt.HoldDuration + 0.05)
    prompt:InputHoldEnd()
end

function Modules.Data:Get(key)
    return Game.Data:Get(key)
end

function Modules.Data:Number(key)
    local value = self:Get(key)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:Table(key)
    local value = self:Get(key)
    return type(value) == "table" and value or {}
end

function Modules.Data:IsReady()
    return Game.Data:IsReady() and self:Plot() ~= nil
end

function Modules.Data:Plot()
    local plots = workspace:FindFirstChild("Plots")
    local index = LocalPlayer:GetAttribute("PlotIndex")
    return plots and index and plots:FindFirstChild(tostring(index)) or nil
end

function Modules.Data:IsTeaching()
    return Game.State.TutorialActive == true
end

function Modules.Data:Level()
    return math.max(self:Number("Level"), 1)
end

function Modules.Data:Power(level)
    return Game.Levels.EffectiveThrowPower(level or self:Level(), level and 0 or self:Number("ThrowPower"))
end

function Modules.Data:Land(power)
    local position, area = Game.Areas.ComputeLanding(power + Game.Config.Throw.MeterBonusStuds * 0.85, 0)
    return area, Game.Areas.DepthInArea(area, position.Z)
end

function Modules.Data:Area()
    return Game.AreaList.Get((self:Land(self:Power())))
end

function Modules.Data:Slots()
    return Game.Fences.SlotsFor(self:Number("FenceLevel"))
end

function Modules.Data:Heroes()
    local animals = self:Table("Animals")
    local best = Game.Mutations.BestIncome(animals)
    local placed, bag = {}, {}
    for id, entry in animals do
        if type(entry) == "table" and entry.ModelName then
            table.insert(entry.Placed and placed or bag, {
                Id = id,
                Entry = entry,
                Income = Game.Mutations.IncomeOf(entry, best),
            })
        end
    end
    local function rank(first, second)
        return first.Income > second.Income
    end
    table.sort(placed, rank)
    table.sort(bag, rank)
    return placed, bag
end

function Modules.Data:Weakest()
    local placed = self:Heroes()
    return #placed < self:Slots() and 0 or placed[#placed].Income, #placed
end

function Modules.Data:BaseIncome()
    local total = 0
    for _, hero in (self:Heroes()) do
        total += hero.Income
    end
    return total
end

function Modules.Data:HeroTitle(result)
    local hero = Game.Economy.Get(result.ModelName)
    local name = result.DisplayName or hero and hero.DisplayName or result.ModelName
    return result.Mutation and `{result.Mutation} {name}` or name
end

function Modules.Data:RarityTitles()
    local titles = {}
    for _, rarity in Game.Rarities.List do
        table.insert(titles, rarity.Name)
    end
    return titles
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
    FreeAfter = 2,
    MissSeconds = 0.25,
}

local PADS = {
    Tag = "UIZonePad",
    Margin = 3,
    Around = 5,
    Turns = 12,
    Tries = 3,
    Interval = 2,
}

Modules.Walk.Pads = {}

function Modules.Walk:SetPad(source)
    self.Pads[source] = {
        Position = source.Position,
        Radius = math.max(source.Size.Y, source.Size.Z) * 0.5,
    }
end

function Modules.Walk:WatchPads()
    table.clear(self.Pads)
    for _, source in Services.CollectionService:GetTagged(PADS.Tag) do
        if source:IsA("BasePart") and source:IsDescendantOf(workspace) then
            self:SetPad(source)
        end
    end
    local bar = self:Bar()
    if bar then
        self:SetPad(bar)
    end
end

function Modules.Walk:Bar()
    local props = workspace:FindFirstChild("LocalPlotProps")
    local area = props and props:FindFirstChild("TrainingArea")
    return area and area:FindFirstChild("TrainingSpot")
end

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
        local isLeaving = center.Magnitude < reach and flat(pad.Position - to).Magnitude > center.Magnitude
        if not isGoal and not isLeaving and (center - offset * share).Magnitude < reach then
            return true
        end
    end
    return false
end

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() and not Modules.Character.Root.Anchored then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:Compute(from, goal)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = true,
        WaypointSpacing = WALK.Spacing,
    })
    local success = pcall(path.ComputeAsync, path, from, goal)
    return success and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
end

function Modules.Walk:IsClear(points, goal)
    for index = 2, #points do
        if self:IsCrossing(points[index - 1].Position, points[index].Position, goal) then
            return false
        end
    end
    return true
end

function Modules.Walk:FindPath(goal)
    local from = Modules.Character.Root.Position
    local points = self:Compute(from, goal)
    if not points or self:IsClear(points, goal) then
        return points
    end
    local detours = {}
    for _, pad in self.Pads do
        for turn = 1, PADS.Turns do
            local angle = turn / PADS.Turns * math.pi * 2
            local via = pad.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (pad.Radius + PADS.Around)
            if not self:IsCrossing(from, via) and not self:IsCrossing(via, goal, goal) then
                table.insert(detours, {
                    Via = via,
                    Length = flat(via - from).Magnitude + flat(goal - via).Magnitude,
                })
            end
        end
    end
    table.sort(detours, function(first, second)
        return first.Length < second.Length
    end)
    for index = 1, math.min(PADS.Tries, #detours) do
        local via = detours[index].Via
        local first, second = self:Compute(from, via), self:Compute(via, goal)
        if first and second then
            table.move(second, 2, #second, #first + 1, first)
            if self:IsClear(first, goal) then
                return first
            end
        end
    end
    return points
end

function Modules.Walk:Follow(points, goal, reach, isValid)
    local character = Modules.Character
    for index = math.min(2, #points), #points do
        local point = points[index]
        local heading = flat(point.Position - points[math.max(index - 1, 1)].Position)
        local closest, movedAt = math.huge, os.clock()
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while true do
            if not character:IsAlive() or Modules.Train:IsActive() or isValid and not isValid() then
                return false
            end
            local touch = math.max(index == #points and 1 or WALK.Touch, character.Humanoid.WalkSpeed * WALK.TouchSeconds)
            local distance = self:Distance(point.Position)
            local isPassed = index < #points and heading.Magnitude > 0.1
                and flat(character.Root.Position - point.Position):Dot(heading) >= 0
            if distance <= touch or isPassed or self:Distance(goal) <= reach then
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
    local origin = character.Root.Position
    local side
    for _ = 1, PADS.Turns do
        local angle = math.random() * math.pi * 2
        side = origin + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep
        if not self:IsCrossing(origin, side) then
            break
        end
    end
    character.Humanoid.Sit = false
    character.Humanoid.Jump = attempt % 2 == 0
    character.Humanoid:MoveTo(side)
    task.wait(0.4)
end

function Modules.Walk:To(goal, reach, isValid)
    if not Modules.Character:IsAlive() then
        return false
    end
    if self:Distance(goal) <= reach then
        return true
    end
    Modules.Train:Leave()
    local failures = 0
    self.IgnoresPads = false
    while self:Distance(goal) > reach do
        local before = self:Distance(goal)
        local points = self:FindPath(goal)
        if points then
            self:Follow(points, goal, reach, isValid)
        else
            task.wait(WALK.MissSeconds)
        end
        if not Modules.Character:IsAlive() or isValid and not isValid() then
            self:Stop()
            return false
        end
        if Modules.Train:IsActive() then
            Modules.Train:Leave()
            continue
        end
        if before - self:Distance(goal) < 5 and self:Distance(goal) > reach then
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
        Modules.Throw:Release()
        Modules.Upgrades:CloseWindow()
        Modules.Walk:Stop()
        if Modules.Character:IsAlive() then
            task.spawn(function()
                Modules.Train:Leave()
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

function Modules.Control:HasWork()
    for _, list in {self.Jobs, self.Tasks} do
        for _, entry in list do
            if self:IsOn(entry.Key) then
                return true
            end
        end
    end
    return false
end

function Modules.Control:IsBlocked()
    local state = Game.State
    return Modules.Throw:IsBusy() or state.OfflineOpen == true or state.ShopOpen == true or state.SellOpen == true
        or state.FuseOpen == true
end

function Modules.Control:Work()
    if not Modules.Data:IsReady() then
        return
    end
    local due = {}
    for _, entry in self.Tasks do
        if (self:IsOn(entry.Key) or entry.IsNeeded and self:HasWork()) and os.clock() >= entry.NextAt then
            table.insert(due, entry)
        end
    end
    table.sort(due, function(first, second)
        return first.NextAt < second.NextAt
    end)
    for _, entry in due do
        if os.clock() < math.max(self.SendAt, self.QuietUntil) then
            return
        end
        if entry.Key ~= "Offline" and self:IsBlocked() then
            continue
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
    if self:IsOn("Throw") and Modules.Plan:IsRinging() then
        return "Waiting  ·  Ring Rush"
    end
    return self:HasWork() and "Waiting" or "Nothing"
end

local TRAIN = {
    StartSeconds = 4,
    LeaveSeconds = 5,
    LessonSeconds = 12,
    RepSeconds = 0.5,
    TapLowest = 0.35,
    TapRandom = 0.7,
    Steps = {1, 2, 4, 8, 16, 32, 64, 128},
}

Modules.Train.Shown = 0
Modules.Train.Taken = 0

function Modules.Train:IsActive()
    return Game.State.Busy == "Training"
end

function Modules.Train:IsRunning()
    return self:IsActive() or Game.Training.IsRunning()
end

function Modules.Train:HasBar()
    return Modules.Data:Number("Stand") >= 1 and Modules.Walk:Bar() ~= nil
end

function Modules.Train:IsCapped()
    return Modules.Data:Level() >= (Game.Levels.MaxLevel or math.huge)
end

function Modules.Train:Leave()
    if not self:IsRunning() then
        return true
    end
    pause()
    if self:IsRunning() then
        Game.Training.Stop()
    end
    return waitUntil(TRAIN.LeaveSeconds, function()
        return not self:IsRunning()
    end)
end

function Modules.Train:Speed()
    local bar = Game.Bars.Get(Modules.Data:Number("Stand"))
    return bar and bar.XpPerRep * Game.Boosts.Xp(LocalPlayer) / TRAIN.RepSeconds or 0
end

function Modules.Train:Goals()
    local speed, level = self:Speed(), Modules.Data:Level()
    local goals = {}
    if speed <= 0 then
        return goals
    end
    local needed, reached = -Modules.Data:Number("Xp"), level
    for _, step in TRAIN.Steps do
        local goal = math.min(level + step, Game.Levels.MaxLevel or math.huge)
        while reached < goal do
            needed += Game.Balance.GetXpForLevel(LocalPlayer, reached)
            reached += 1
        end
        table.insert(goals, {
            Power = Modules.Data:Power(goal),
            Seconds = math.max(needed / speed, 1),
        })
    end
    return goals
end

function Modules.Train:SecondsToNext()
    local area = Modules.Data:Land(Modules.Data:Power())
    for _, goal in self:Goals() do
        if Modules.Data:Land(goal.Power) > area then
            return goal.Seconds
        end
    end
    return math.huge
end

function Modules.Train:Tap()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("TrainingSequence")
    local layer = gui and gui:FindFirstChild("TapBonusLayer")
    local button = layer and layer:FindFirstChild("TapBonus")
    if not button or button == self.Button then
        return
    end
    self.Button = button
    self.Shown += 1
    task.wait(TRAIN.TapLowest + math.random() * TRAIN.TapRandom)
    if button.Parent and self:IsActive() and Modules.Control:IsOn("Tap") then
        press(button.Activated)
        self.Taken += 1
    end
end

function Modules.Train:Run()
    if not self:IsRunning() then
        local bar = Modules.Walk:Bar()
        Modules.Upgrades:StepOff(bar)
        Modules.Walk:To(bar.Position, 1, function()
            return not self:IsRunning()
        end)
        if not waitUntil(TRAIN.StartSeconds, function()
            return self:IsRunning()
        end) then
            return false
        end
    end
    local startedAt = os.clock()
    while self:IsRunning() and Modules.Plan:Wants("Train") and not Modules.Codes:IsWaiting()
        and not Modules.Control:IsInterrupted("Train")
    do
        if Modules.Data:IsTeaching() and os.clock() - startedAt > TRAIN.LessonSeconds then
            break
        end
        Modules.Control:Touch()
        task.wait(0.25)
    end
    return self:Leave()
end

function Modules.Train:Start()
    Root:Loop("Auto Tap Boost", 0.1, function()
        if Modules.Control:IsOn("Tap") and self:IsActive() then
            self:Tap()
        end
    end)
end

local THROW = {
    Inside = 3,
    Side = 30,
    StartSeconds = 3,
    MeterSeconds = 12,
    IgnoreSeconds = 0.4,
    Aims = {
        {0.72, 0.93, 0.985},
        {0.95, 0.78, 0.91},
        {1, 0.55, 0.7},
    },
    Perfect = 0.92,
    Top = 0.999,
    HeldSeconds = 0.3,
    AnswerSeconds = 0.6,
    ReleaseSeconds = 10,
    LuckyWait = 2.5,
    LuckyPause = 1.6,
    LuckySeconds = 240,
    EndSeconds = 90,
    TapLowest = 0.4,
    TapRandom = 0.6,
}

Modules.Throw.Count = 0
Modules.Throw.Perfect = 0
Modules.Throw.Lucky = 0

function Modules.Throw:IsThrowing()
    return Game.State.Busy == "Throw"
end

function Modules.Throw:IsBusy()
    local state = Game.State
    return state.Busy ~= nil and state.Busy ~= "Training" or state.TradeOpen == true or state.ReleaseShow == true
end

function Modules.Throw:CanStart()
    return not self:IsBusy() and Game.State.OfflineOpen ~= true
end

function Modules.Throw:Gui()
    return LocalPlayer.PlayerGui:FindFirstChild("ThrowSequence")
end

function Modules.Throw:Marker()
    local gui = self:Gui()
    local marker = gui and gui:FindFirstChild("Marker", true)
    return marker and marker:IsA("GuiObject") and marker or nil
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
    if not Modules.Control:IsOn("Lucky") or Modules.Data:Number("SuperThrows") < 1 or Modules.Data:IsTeaching()
        or Modules.Plan:IsRinging()
    then
        return false
    end
    return not Modules.Control:IsOn("Train") or Modules.Train:SecondsToNext() > THROW.LuckySeconds
end

function Modules.Throw:UseLucky()
    local hud = LocalPlayer.PlayerGui:FindFirstChild("SuperThrowHUD")
    local target = hud and hud:FindFirstChild("HitArea", true)
    local before = Modules.Data:Number("SuperThrows")
    if not target or before < 1 then
        return false
    end
    press(target.Activated)
    local isUsed = waitUntil(THROW.LuckyWait, function()
        return Modules.Data:Number("SuperThrows") < before
    end)
    self.Lucky += isUsed and 1 or 0
    return isUsed
end

function Modules.Throw:Stop()
    local marker
    if not waitUntil(THROW.StartSeconds, function()
        marker = self:Marker()
        return marker ~= nil
    end) then
        return false
    end
    task.wait(THROW.IgnoreSeconds + math.random() * 0.4)
    if self:WantsLucky() then
        task.wait(0.4 + math.random() * 0.4)
        if self:UseLucky() then
            task.wait(THROW.LuckyPause + math.random() * 0.6)
            confirm()
            return true
        end
    end
    local target = self:Aim()
    local startedAt = os.clock()
    local function value()
        return 1 - marker.Position.Y.Scale
    end
    local last, movedAt, isSent = value(), os.clock(), false
    while marker.Parent and self:IsThrowing() do
        if os.clock() - startedAt > THROW.MeterSeconds then
            target = 0
        end
        task.wait()
        local now = value()
        movedAt = now == last and movedAt or os.clock()
        local isHeld = now >= THROW.Top and os.clock() - movedAt > THROW.HeldSeconds
        if isHeld or now > last and now >= target then
            confirm()
            task.wait(THROW.AnswerSeconds)
            local stopped = value()
            task.wait(0.1)
            isSent = stopped >= THROW.Top
            if not marker.Parent or not isSent and math.abs(value() - stopped) < 1e-4 then
                self.Perfect += stopped >= THROW.Perfect and 1 or 0
                return true
            end
            now = value()
        end
        last = now
    end
    self.Perfect += isSent and 1 or 0
    return isSent or not self:IsThrowing()
end

function Modules.Throw:Release()
    if not self.IsAiming then
        return
    end
    self.IsAiming = false
    task.spawn(function()
        task.wait(THROW.IgnoreSeconds)
        local isSent = false
        waitUntil(THROW.ReleaseSeconds, function()
            local isOpen = self:Marker() ~= nil
            if not self:IsThrowing() or isSent and not isOpen then
                return true
            end
            if isOpen then
                task.wait(THROW.IgnoreSeconds)
                confirm()
                isSent = true
                task.wait(THROW.AnswerSeconds)
            end
            return false
        end)
    end)
end

function Modules.Throw:Answer()
    local gui = self:Gui()
    for _, label in gui and gui:GetChildren() or {} do
        if label:IsA("TextLabel") and label.Visible and label ~= self.Answered then
            if string.find(label.Text, "^tap to ") then
                self.Answered = label
                task.wait(THROW.TapLowest + math.random() * THROW.TapRandom)
                if label.Parent and self:IsThrowing() then
                    confirm()
                end
                return
            end
        end
    end
end

function Modules.Throw:Once()
    self.IsAiming = true
    if not self:IsThrowing() then
        local area = workspace:FindFirstChild("StarterArea")
        local line = area and area:FindFirstChild("CrossLine")
        if not line or not self:CanStart() then
            return false
        end
        local side = math.clamp(Modules.Character.Root.Position.X, -THROW.Side, THROW.Side)
        Modules.Walk:To(Vector3.new(side, area.Position.Y, line.Position.Z - THROW.Inside), 1, function()
            return not self:IsThrowing()
        end)
        if not waitUntil(THROW.StartSeconds, function()
            return self:IsThrowing()
        end) then
            return false
        end
    end
    local startedAt = os.clock()
    local isStopped = self:Stop()
    self.IsAiming = false
    if not isStopped then
        return false
    end
    local isDone = waitUntil(THROW.EndSeconds, function()
        if not self:IsThrowing() then
            return true
        end
        self:Answer()
        return false
    end)
    if isDone then
        self.Seconds = os.clock() - startedAt
        Modules.Plan.RatesAt = -math.huge
    end
    return isDone
end

function Modules.Throw:Run()
    while Modules.Plan:Wants("Throw") and not Modules.Control:IsInterrupted("Throw") do
        local isDone = self:Once()
        self.IsAiming = false
        if not isDone then
            return false
        end
        Modules.Control:Touch()
        Modules.Control:Rest()
        pause()
    end
end

function Modules.Throw:Start()
    Root:Connect(Game.Throw.Finished, function(result)
        self.Count += 1
        if type(result) == "table" and result.ModelName then
            self.Last = Modules.Data:HeroTitle(result)
        end
    end)
end

local SKIP = {
    PerfectSeconds = 2.25,
    HatchSeconds = 1.4,
    TapLowest = 0.4,
    TapRandom = 0.5,
}

Modules.Skip.Scope = Scope.new(Root)

function Modules.Skip:Replace(module, name, callback)
    if not module or type(module[name]) ~= "function" or table.isfrozen(module) then
        return
    end
    local original = module[name]
    local function replacement(...)
        return callback(original, ...)
    end
    module[name] = replacement
    self.Scope:Add(function()
        if module[name] == replacement then
            module[name] = original
        end
    end)
end

function Modules.Skip:Tap()
    return SKIP.TapLowest + math.random() * SKIP.TapRandom
end

function Modules.Skip:RevealSeconds(info)
    local result, sequence, catch = info.Result, Game.Config.Sequence, Game.Config.LuckyCatch
    local entry = Game.Arrivals.EntryFor(result.ModelName)
    local style = entry and Game.Arrivals.Styles[entry.Style]
    local times = style and style.Config or Game.SkyDrop.Config
    local isLucky = type(result.Lucky) == "table"
    local seconds = times.Gaze + times.RiseTime + self:Tap()
        + (isLucky and math.max(catch.Pause, times.LandHold) + catch.ContinueDelay or times.LandHold + sequence.SkipAfterRevealDelay)
    if info.CanSkip and not isLucky then
        return seconds + self:Tap() * 2
    end
    if isLucky then
        return seconds + times.FallLucky + sequence.RevealZoomDramatic + catch.ExtraZoom
    end
    if result.IsNew or result.Mutation ~= nil or Game.Rarities.IndexOf(result.Rarity) >= sequence.DramaticRarityIndex then
        return seconds + times.FallDramatic + sequence.RevealZoomDramatic
    end
    return seconds + times.FallNormal + sequence.RevealZoomNormal
end

function Modules.Skip:Hatch()
    waitUntil(3, function()
        return Game.State.Busy == nil
    end)
    if Game.State.Busy ~= nil then
        return
    end
    local hatch = Game.EggList.Hatch
    Game.State.Busy = "Hatch"
    Game.Movement.Lock()
    task.wait(hatch.Duration + hatch.SkipDelay + SKIP.HatchSeconds + self:Tap())
    Game.Movement.Unlock()
    Game.State.Busy = nil
end

function Modules.Skip:SetEnabled(enabled)
    self.Scope:Clean()
    self.Enabled = enabled
    if not enabled then
        return
    end
    self:Replace(Game.Cinematic, "Play", function(original, info, ...)
        if info.Perfect and not Modules.Data:IsTeaching() then
            info.Perfect = false
            task.wait(SKIP.PerfectSeconds)
        end
        return original(info, ...)
    end)
    if Game.Arrivals and Game.SkyDrop and Game.Camera and Game.Screen then
        self:Replace(Game.Reveal, "Run", function(original, info, ...)
            if info.RerollSlot ~= "Extra" then
                self.IsShown = Modules.Data:IsTeaching() or Game.Strike ~= nil and Game.Strike.CanRun(info.Result)
            end
            if self.IsShown then
                return original(info, ...)
            end
            local finishAt = os.clock() + self:RevealSeconds(info)
            Game.Camera.Release()
            Game.Screen.FadeIn(0.35)
            task.wait(finishAt - os.clock())
            return Instance.new("Model")
        end)
    end
    if Game.EggList and Game.Movement then
        self:Replace(Game.Eggs, "RunCinematics", function()
            task.spawn(self.Hatch, self)
        end)
    end
end

local ADS = {
    Screens = {"PackOffer"},
    Names = {"DealButton", "StrengthOffer", "SkipBillboard"},
}

Modules.Ads.Scope = Scope.new(Root)

function Modules.Ads:SetHidden(hidden)
    self.Scope:Clean()
    if not hidden then
        return
    end
    local taken = {}
    local isActive = true
    self.Scope:Add(function()
        isActive = false
        for instance, parent in taken do
            pcall(function()
                if parent.Parent then
                    instance.Parent = parent
                end
            end)
        end
    end)
    local function check(instance)
        if not table.find(ADS.Names, instance.Name) and not table.find(ADS.Screens, instance.Name) then
            return
        end
        task.defer(function()
            if not isActive or not instance.Parent then
                return
            end
            if instance:IsA("ScreenGui") then
                self.Scope:Override(instance, "Enabled", false)
            else
                taken[instance] = taken[instance] or instance.Parent
                instance.Parent = nil
            end
        end)
    end
    local function watch(container)
        self.Scope:Connect(container.DescendantAdded, check)
        for _, instance in container:GetDescendants() do
            check(instance)
        end
    end
    self.Scope:Spawn(function()
        watch(LocalPlayer.PlayerGui)
        local props = workspace:FindFirstChild("LocalPlotProps") or workspace:WaitForChild("LocalPlotProps", 30)
        if props and isActive then
            watch(props)
        end
    end)
end

local PLAN = {
    HoldSeconds = 40,
    ThrowSeconds = 12,
    WalkSeconds = 5,
    LowestGain = 1e-6,
    CacheSeconds = 5,
    StaleSeconds = 300,
    NearSeconds = 120,
    ForcedThrows = 4,
    ForcedSeconds = 240,
}

Modules.Plan.ChangedAt = -math.huge
Modules.Plan.RatesAt = -math.huge
Modules.Plan.Income = 0

function Modules.Plan:ThrowGain(power, food)
    local area, depth = Modules.Data:Land(power)
    local item = Game.Powers.Get(food or math.max(Modules.Data:Number("EquippedFood"), 1))
    local heroes = Game.Heroes[Game.AreaList.Get(area).Key]
    if not item or not heroes then
        return 0
    end
    local weights = Game.Roll.Weights(item.Bait, area, depth)
    local weakest = Modules.Data:Weakest()
    local mutations = Game.Mutations.MutationChances(LocalPlayer:GetAttribute("LuckMultiplier") or 1)
    local gain = 0
    for rank, hero in heroes do
        local chance = weights[rank] or 0
        if chance > 0 then
            for _, mutation in mutations do
                local income = Game.Mutations.Income(hero.ModelName, mutation.Name, 1)
                gain += chance * mutation.Chance * math.max(income - weakest, 0)
            end
        end
    end
    return gain
end

function Modules.Plan:Rates(income)
    if os.clock() - self.RatesAt < PLAN.CacheSeconds then
        return self.ThrowRate, self.TrainRate
    end
    local gain = self:ThrowGain(Modules.Data:Power())
    local train = 0
    for _, goal in Modules.Train:Goals() do
        local better = self:ThrowGain(goal.Power)
        if better > gain then
            train = math.max(train, math.log(better / math.max(gain, income * PLAN.LowestGain)) / goal.Seconds)
        end
    end
    self.ThrowRate = gain / income / ((Modules.Throw.Seconds or PLAN.ThrowSeconds) + PLAN.WalkSeconds)
    self.TrainRate = train
    self.RatesAt = os.clock()
    return self.ThrowRate, self.TrainRate
end

function Modules.Plan:IsForced(income)
    local now = os.clock()
    if now < (self.ForcedUntil or 0) and Modules.Throw.Count < self.ForcedCount then
        return true
    end
    if self.Choice ~= "Train" or income > self.Income then
        self.Income, self.RisenAt = income, now
    end
    if now - self.RisenAt < PLAN.StaleSeconds or Modules.Train:SecondsToNext() < PLAN.NearSeconds then
        return false
    end
    self.ForcedUntil = now + PLAN.ForcedSeconds
    self.ForcedCount = Modules.Throw.Count + PLAN.ForcedThrows
    return true
end

function Modules.Plan:Prefer()
    local data = Modules.Data
    if data:IsTeaching() then
        local tutorial = data:Table("Tutorial")
        return next(data:Table("Animals")) ~= nil and not tutorial.Trained and "Train" or "Throw"
    end
    local income = data:BaseIncome()
    if Modules.Train:IsCapped() or income <= 0 or self:IsForced(income) then
        return "Throw"
    end
    local throw, train = self:Rates(income)
    return train > throw and "Train" or "Throw"
end

function Modules.Plan:IsRinging()
    return Game.Ring ~= nil and Game.Ring.GetIsActive() and not Modules.Data:IsTeaching()
end

function Modules.Plan:Wants(key)
    local isRinging = self:IsRinging()
    if not Modules.Control:IsOn(key) or key == "Throw" and isRinging then
        return false
    end
    local canTrain = Modules.Train:HasBar()
    if key == "Train" and not canTrain then
        return false
    end
    local other = key == "Throw" and "Train" or "Throw"
    if isRinging or not Modules.Control:IsOn(other) or other == "Train" and not canTrain then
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

local EGGS = {
    Reach = 8,
    StartSeconds = 4,
    HatchSeconds = 45,
    PromptSeconds = 3,
}

function Modules.Quests:IsOpen()
    return workspace:GetAttribute("QuestsOpen") == true and not Modules.Data:IsTeaching()
        and (tonumber(Modules.Data:Table("Quests").Day) or -1) >= 0
end

function Modules.Quests:ReadyEgg()
    if not Game.Quests or not self:IsOpen() then
        return nil
    end
    for _, egg in Services.CollectionService:GetTagged("QuestEgg") do
        local isOwn = egg:GetAttribute("OwnerUserId") == LocalPlayer.UserId
        if isOwn and (egg:GetAttribute("Ready") or math.huge) <= Game.Quests.Now() then
            local ground = egg:GetAttribute("Ground") or egg:GetPivot().Position
            for _, base in workspace:GetChildren() do
                local prompt = base.Name == "QuestEggBase" and base:FindFirstChild("HatchPrompt")
                if prompt and flat(base.Position - ground).Magnitude < 1 then
                    return prompt
                end
            end
        end
    end
    return nil
end

Modules.Control:Add({
    Key = "Eggs",
    Name = "Auto Hatch Eggs",
    Ready = function(self)
        if os.clock() < (self.CheckAt or 0) then
            return self.Prompt ~= nil and self.Prompt.Parent ~= nil
        end
        self.CheckAt = os.clock() + 5
        self.Prompt = not Modules.Throw:IsBusy() and Modules.Quests:ReadyEgg() or nil
        return self.Prompt ~= nil
    end,
    Run = function(self)
        local prompt = self.Prompt
        self.Prompt = nil
        Modules.Train:Leave()
        if not prompt or not prompt.Parent or not Modules.Walk:To(prompt.Parent.Position, EGGS.Reach) then
            return false
        end
        pause()
        if not waitUntil(EGGS.PromptSeconds, function()
            return prompt.Enabled
        end) then
            return false
        end
        trigger(prompt)
        if not waitUntil(EGGS.StartSeconds, function()
            return Game.State.Busy == "Hatch" or not prompt:IsDescendantOf(workspace)
        end) then
            return false
        end
        Modules.Rewards.Claimed += 1
        return waitUntil(EGGS.HatchSeconds, function()
            return Game.State.Busy ~= "Hatch"
        end)
    end,
})

local UPGRADES = {
    Gain = 1.1,
    SlotShare = 0.5,
    PromptReach = 6,
    PromptStep = 4,
    PromptNear = 2,
    PadReach = 2,
    OpenSeconds = 2,
    CloseSeconds = 5,
    AnswerSeconds = 3,
    Step = 12,
}

Modules.Upgrades.Bought = 0

function Modules.Upgrades:Price(item)
    return item and Game.Balance.GetItemPrice(LocalPlayer, item) or math.huge
end

function Modules.Upgrades:NextBar()
    return Game.Bars.Get(Modules.Data:Number("Stand") + 1)
end

function Modules.Upgrades:Finish(key, before)
    local isBought = waitUntil(UPGRADES.AnswerSeconds, function()
        return Modules.Data:Number(key) ~= before
    end)
    self.Bought += isBought and 1 or 0
    Modules.Plan.RatesAt = -math.huge
    return isBought
end

function Modules.Upgrades:IsFree()
    return not Modules.Throw:IsBusy() and Game.State.OfflineOpen ~= true
end

Modules.Control:Add({
    Key = "Bar",
    Name = "Auto Buy Bar",
    Ready = function()
        if not Modules.Upgrades:IsFree() or Modules.Data:IsTeaching() and next(Modules.Data:Table("Animals")) == nil then
            return false
        end
        return Modules.Data:Number("Money") >= Modules.Upgrades:Price(Modules.Upgrades:NextBar())
    end,
    Run = function()
        local bar = Modules.Walk:Bar()
        local button = bar and bar:FindFirstChild("UpgradeButton")
        local prompt = button and button:FindFirstChildWhichIsA("ProximityPrompt")
        if not prompt then
            return false
        end
        local away = flat(button.Position - bar.Position).Unit
        if not Modules.Walk:To(button.Position + away * UPGRADES.PromptStep, UPGRADES.PromptNear) then
            return false
        end
        while Modules.Control:IsOn("Bar") and Modules.Data:Number("Money") >= Modules.Upgrades:Price(Modules.Upgrades:NextBar()) do
            pause()
            local before = Modules.Data:Number("Stand")
            Modules.Control:Mark()
            trigger(prompt)
            if not Modules.Upgrades:Finish("Stand", before) then
                return false
            end
            Modules.Control:Touch()
        end
    end,
})

function Modules.Upgrades:BestPower()
    local owned = Modules.Data:Table("OwnedFoods")
    local money, power = Modules.Data:Number("Money"), Modules.Data:Power()
    local equipped = math.max(Modules.Data:Number("EquippedFood"), 1)
    local best, gain = nil, math.max(Modules.Plan:ThrowGain(power, equipped), 1e-9) * UPGRADES.Gain
    local bait = Game.Powers.Get(equipped).Bait
    for index = 1, Game.Powers.Count() do
        local item = Game.Powers.Get(index)
        local isOwned = owned[index] == true or owned[tostring(index)] == true
        if item.Bait > bait and (isOwned or money >= self:Price(item)) then
            local value = Modules.Plan:ThrowGain(power, index)
            if value > gain then
                best, gain = index, value
            end
        end
    end
    return best, best and (owned[best] == true or owned[tostring(best)] == true)
end

function Modules.Upgrades:Pad(name)
    for source in Modules.Walk.Pads do
        if source:GetAttribute("UIController") == name then
            return source
        end
    end
    return nil
end

function Modules.Upgrades:StepOff(pad)
    local entry = Modules.Walk.Pads[pad]
    if entry and Modules.Character:IsAlive() and Modules.Walk:Distance(pad.Position) <= entry.Radius + PADS.Margin then
        Modules.Walk:To(flat(self:Exit(pad)), 2)
    end
end

function Modules.Upgrades:CloseWindow()
    local opened = self.Opened
    self.Opened = nil
    local window = opened and Game.State[opened.State] == true and findController(opened.Name)
    if window then
        task.spawn(waitUntil, UPGRADES.CloseSeconds, function()
            if Game.State[opened.State] ~= true then
                return true
            end
            window.Close()
            task.wait(0.5)
            return false
        end)
    end
end

function Modules.Upgrades:Visit(name, state, callback)
    local pad = self:Pad(name)
    self.Opened = nil
    if pad and Game.State[state] ~= true then
        self:StepOff(pad)
        self.Opened = {
            Name = name,
            State = state,
        }
    end
    if not pad or not Modules.Walk:To(pad.Position, UPGRADES.PadReach) then
        return false
    end
    if not waitUntil(UPGRADES.OpenSeconds, function()
        return Game.State[state] == true
    end) then
        return false
    end
    task.wait(0.8 + math.random() * 0.6)
    local result = Game.State[state] == true and callback()
    pause()
    self:StepOff(pad)
    self.Opened = nil
    return result
end

function Modules.Upgrades:Exit(pad)
    local heading = flat(Modules.Data:Plot().Position - Vector3.new(0, 0, Modules.Data:Plot().Size.Z * 0.5) - pad.Position)
    if heading.Magnitude < 1 then
        heading = Vector3.new(0, 0, 1)
    end
    return pad.Position + heading.Unit * UPGRADES.Step
end

Modules.Control:Add({
    Key = "Power",
    Name = "Auto Buy Power",
    Ready = function(self)
        if not Modules.Upgrades:IsFree() or next(Modules.Data:Table("Animals")) == nil then
            return false
        end
        if Modules.Data:IsTeaching() and not Modules.Data:Table("Tutorial").Trained then
            return false
        end
        if os.clock() >= (self.CheckAt or 0) then
            self.CheckAt = os.clock() + 2
            self.Best = Modules.Upgrades:BestPower()
        end
        return self.Best ~= nil
    end,
    Run = function(self)
        self.CheckAt = 0
        return Modules.Upgrades:Visit("ShopController", "ShopOpen", function()
            local best, isOwned = Modules.Upgrades:BestPower()
            if not best then
                return true
            end
            local before = Modules.Data:Number("EquippedFood")
            if not isOwned then
                if send("Shop_Buy", best).Ok ~= true then
                    return false
                end
                Modules.Upgrades.Bought += 1
                if waitUntil(1.5, function()
                    return Modules.Data:Number("EquippedFood") == best
                end) then
                    return true
                end
                pause()
            end
            send("Shop_Equip", best)
            return waitUntil(UPGRADES.AnswerSeconds, function()
                return Modules.Data:Number("EquippedFood") ~= before
            end)
        end)
    end,
})

Modules.Control:Add({
    Key = "Slot",
    Name = "Auto Upgrade Plot",
    Ready = function()
        if not Modules.Upgrades:IsFree() or Modules.Data:IsTeaching() then
            return false
        end
        local level = Modules.Data:Number("FenceLevel")
        local upgrade = Game.Fences.Upgrades[level + 1]
        local _, used = Modules.Data:Weakest()
        return upgrade ~= nil and level < Game.Fences.MaxLevel() and used >= Modules.Data:Slots()
            and Modules.Data:Number("Money") * UPGRADES.SlotShare >= upgrade.Price
    end,
    Run = function()
        local sign = Modules.Data:Plot().Position + Game.Fences.SignOffset
        if not Modules.Walk:To(sign, UPGRADES.PromptReach) then
            return false
        end
        Modules.Train:Leave()
        pause()
        if Game.State.Busy ~= nil then
            return false
        end
        local before = Modules.Data:Number("FenceLevel")
        send("Plot_UpgradeFence")
        return Modules.Upgrades:Finish("FenceLevel", before)
    end,
})

local HEROES = {
    EquipSeconds = 6,
    FailSeconds = 60,
    Fewest = 8,
    FuseHorizon = 900,
    PickLowest = 2.5,
    PickRandom = 1.5,
}

Modules.Heroes.Rarities = nil
Modules.Heroes.KeepMutated = false
Modules.Heroes.Sold = 0
Modules.Heroes.Fused = 0

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 2,
    Run = function()
        if Modules.Throw:IsBusy() then
            return
        end
        local _, bag = Modules.Data:Heroes()
        local weakest = Modules.Data:Weakest()
        if not bag[1] or bag[1].Income <= weakest then
            return
        end
        pause()
        if Modules.Throw:IsBusy() then
            return
        end
        local result = send("Plot_EquipBest")
        Modules.Plan.RatesAt = -math.huge
        return result.Ok and HEROES.EquipSeconds or HEROES.FailSeconds
    end,
})

function Modules.Heroes:Spare()
    local _, bag = Modules.Data:Heroes()
    local weakest = Modules.Data:Weakest()
    local spare = {}
    for _, hero in bag do
        local entry = hero.Entry
        local info = Game.Economy.Get(entry.ModelName)
        local mutation = entry.Mutation and Game.MutationList.Get(entry.Mutation)
        local isKept = entry.Locked or entry.Bought or entry.Free or entry.OfBest or entry.Grade or entry.LockFuse
            or entry.Mutation and (self.KeepMutated or not mutation or mutation.Rollable == false)
        if info and not isKept and (info.Income or 0) > 0 and info.Area ~= "Shop" and hero.Income <= weakest
            and (self.Rarities == nil or self.Rarities[info.Rarity])
        then
            table.insert(spare, hero)
        end
    end
    return spare
end

function Modules.Heroes:FusePick()
    if not Game.Fuse then
        return nil
    end
    local spare = self:Spare()
    if #spare < Game.Fuse.Inputs then
        return nil
    end
    local entries, ids, value = {}, {}, 0
    for index = 1, Game.Fuse.Inputs do
        entries[index] = spare[index].Entry
        ids[index] = spare[index].Id
        value += spare[index].Income * Game.Config.Economy.SellMultiplier
    end
    local result = Game.Fuse.Outcomes(entries)
    if not result.Ok then
        return nil
    end
    local weakest, gain = Modules.Data:Weakest(), 0
    for _, outcome in result.Outcomes do
        gain += outcome.Chance * math.max(outcome.Income - weakest, 0)
    end
    return gain * HEROES.FuseHorizon > result.Fee + value and ids or nil, result.Fee
end

Modules.Control:Add({
    Key = "Fuse",
    Name = "Auto Fuse",
    Ready = function(self)
        if not Modules.Upgrades:IsFree() or Modules.Data:IsTeaching() then
            return false
        end
        if os.clock() >= (self.CheckAt or 0) then
            self.CheckAt = os.clock() + 3
            local ids, fee = Modules.Heroes:FusePick()
            self.CanFuse = ids ~= nil and Modules.Data:Number("Money") >= fee
        end
        return self.CanFuse == true
    end,
    Run = function(self)
        self.CheckAt = 0
        return Modules.Upgrades:Visit("FuseMachine", "FuseOpen", function()
            local isFused = false
            while Modules.Heroes:FusePick() do
                task.wait(HEROES.PickLowest + math.random() * HEROES.PickRandom)
                local ids, fee = Modules.Heroes:FusePick()
                if not ids or Modules.Data:Number("Money") < fee or not Game.State.FuseOpen then
                    break
                end
                if send("Fuse_Do", ids).Ok ~= true then
                    return isFused
                end
                isFused = true
                Modules.Heroes.Fused += 1
                Modules.Control:Touch()
                task.wait(Game.Fuse.Cooldown + 2 + math.random())
            end
            return true
        end)
    end,
})

Modules.Control:Add({
    Key = "Sell",
    Name = "Auto Sell",
    Ready = function(self)
        if not Modules.Upgrades:IsFree() or Modules.Data:IsTeaching() then
            return false
        end
        if os.clock() >= (self.CheckAt or 0) then
            self.CheckAt = os.clock() + 3
            self.CanSell = #Modules.Heroes:Spare() >= HEROES.Fewest
                and not (Modules.Control:IsOn("Fuse") and Modules.Heroes:FusePick() ~= nil)
        end
        return self.CanSell == true
    end,
    Run = function(self)
        self.CheckAt = 0
        return Modules.Upgrades:Visit("SellShop", "SellOpen", function()
            local ids = {}
            for _, hero in Modules.Heroes:Spare() do
                table.insert(ids, tostring(hero.Id))
            end
            if #ids == 0 then
                return true
            end
            local result = send("Plot_SellMany", ids)
            Modules.Heroes.Sold += result.Ok and (result.Count or #ids) or 0
            return result.Ok == true
        end)
    end,
})

Modules.Throw.Job = {
    Key = "Throw",
    Name = "Auto Throw",
    Ready = function()
        return (Modules.Throw:CanStart() or Modules.Throw:IsThrowing()) and Modules.Plan:Wants("Throw")
    end,
    Run = function()
        return Modules.Throw:Run()
    end,
}
Modules.Control:Add(Modules.Throw.Job)

Modules.Control:Add({
    Key = "Train",
    Name = "Auto Train",
    Ready = function()
        return Modules.Upgrades:IsFree() and not Modules.Codes:IsWaiting() and Modules.Plan:Wants("Train")
    end,
    Run = function()
        return Modules.Train:Run()
    end,
})

Modules.Rewards.Claimed = 0
Modules.Rewards.Asked = {}

function Modules.Rewards:Claim(key, ...)
    if (self.Asked[key] or 0) > os.clock() then
        return false
    end
    self.Asked[key] = os.clock() + 120
    if send(...).Ok == true then
        self.Claimed += 1
        return true
    end
    return false
end

Modules.Control:AddTask({
    Key = "Offline",
    Name = "Auto Claim Offline Cash",
    Interval = 2,
    IsNeeded = true,
    Run = function()
        if Game.Offline and Game.Offline.IsOpen() then
            task.wait(1 + math.random())
            Modules.Control:Mark()
            Game.Offline.Claim()
            Modules.Rewards.Claimed += 1
            return 10
        end
    end,
})

Modules.Control:AddTask({
    Key = "Playtime",
    Name = "Auto Claim Playtime",
    Interval = 3,
    Run = function()
        local startedAt = LocalPlayer:GetAttribute("PlaytimeStart")
        if not Game.Rewards or type(startedAt) ~= "number" then
            return
        end
        local claimed = LocalPlayer:GetAttribute("PlaytimeClaimed") or 0
        local played = workspace:GetServerTimeNow() - startedAt
        for index, entry in Game.Rewards.Playtime do
            if bit32.band(claimed, bit32.lshift(1, index - 1)) == 0 and played >= entry.Time + 2 then
                if Modules.Rewards:Claim(`playtime{index}`, "Rewards_Claim", "Playtime", index) then
                    return 2 + math.random()
                end
            end
        end
    end,
})

function Modules.Rewards:CloseDaily()
    if self.IsDailyClosed or not Game.Window or not Game.Window.IsOpen() then
        return
    end
    self.IsDailyClosed = true
    task.wait(1 + math.random())
    if Game.Window.IsOpen() then
        Game.Window.Close()
    end
end

Modules.Control:AddTask({
    Key = "Daily",
    Name = "Auto Claim Daily Reward",
    Interval = 10,
    IsNeeded = true,
    Run = function()
        if not Game.Rewards or Modules.Data:IsTeaching() then
            return
        end
        local now = math.floor(workspace:GetServerTimeNow())
        if Game.Rewards.DailyState(Modules.Data:Get("Daily"), now).CanClaim then
            if Modules.Control:IsOn("Daily") then
                Modules.Rewards:Claim("daily", "Rewards_Claim", "Daily")
            end
            Modules.Rewards:CloseDaily()
        end
    end,
})

Modules.Control:AddTask({
    Key = "Quests",
    Name = "Auto Claim Quests",
    Interval = 5,
    Run = function()
        if not Modules.Quests:IsOpen() then
            return
        end
        local quests = Modules.Data:Table("Quests")
        for slot, quest in quests.List or {} do
            if not quest.Claimed and (quest.Have or 0) >= (quest.Goal or math.huge) then
                if Modules.Rewards:Claim(`quest{quests.Day}/{slot}`, "Quests_Claim", slot) then
                    return 3 + math.random() * 2
                end
            end
        end
    end,
})

function Modules.Rewards:IndexWaiting(mutation)
    local found = mutation and self:Of("IndexMut", mutation) or Modules.Data:Table("Index")
    local claimed = mutation and self:Of("IndexMutClaimed", mutation) or Modules.Data:Table("IndexClaimed")
    for name, isFound in found do
        if isFound == true and claimed[name] ~= true and Game.Index.RewardFor(name, mutation) then
            return true
        end
    end
    return false
end

function Modules.Rewards:Of(key, mutation)
    local entry = Modules.Data:Table(key)[mutation]
    return type(entry) == "table" and entry or {}
end

Modules.Control:AddTask({
    Key = "Index",
    Name = "Auto Claim Index",
    Interval = 8,
    Run = function()
        if not Game.Index or Modules.Data:IsTeaching() then
            return
        end
        if Modules.Rewards:IndexWaiting() and Modules.Rewards:Claim("index", "Rewards_Claim", "IndexAll") then
            return 5 + math.random() * 3
        end
        for _, mutation in Game.MutationList.List do
            if Modules.Rewards:IndexWaiting(mutation.Name) then
                if Modules.Rewards:Claim(`index{mutation.Name}`, "Rewards_Claim", "IndexAll", nil, mutation.Name) then
                    return 5 + math.random() * 3
                end
            end
        end
        local index, trails = Modules.Data:Table("Index"), Modules.Data:Table("TrailsClaimed")
        for _, area in Game.AreaList.List do
            local heroes = Game.Heroes[area.Key]
            local isComplete = heroes ~= nil and #heroes > 0 and trails[area.Key] ~= true
            for _, hero in heroes or {} do
                isComplete = isComplete and index[hero.ModelName] == true
            end
            if isComplete and Modules.Rewards:Claim(`trail{area.Key}`, "Rewards_Claim", "Trail", area.Key) then
                return 5 + math.random() * 3
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Free",
    Name = "Auto Claim Free Hero",
    Interval = 15,
    Run = function()
        if not Modules.Data:IsTeaching() and Modules.Data:Get("FreeAnimalClaimed") ~= true then
            Modules.Rewards:Claim("free", "Shop_ClaimFree")
        end
    end,
})

local CODES = {
    List = {"INVASION2", "LANTERNxSYMBIOTE", "DUNGEONISCOMING"},
    WaitSeconds = 5,
}

Modules.Codes.Tried = {}
Modules.Codes.Redeemed = 0

function Modules.Codes:IsUsed(code)
    if self.Tried[code] then
        return true
    end
    for name, value in Modules.Data:Table("Codes") do
        if string.lower(tostring(name)) == string.lower(code) or string.lower(tostring(value)) == string.lower(code) then
            return true
        end
    end
    return false
end

function Modules.Codes:IsWaiting()
    if Modules.Control:IsOn("Codes") and not Modules.Data:IsTeaching() then
        for _, code in CODES.List do
            if not self:IsUsed(code) then
                return true
            end
        end
    end
    return false
end

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if Modules.Data:IsTeaching() then
            return 10
        end
        if Game.State.Busy ~= nil then
            return 1
        end
        for _, code in CODES.List do
            if not Modules.Codes:IsUsed(code) then
                Modules.Codes.Tried[code] = true
                if send("Codes_Redeem", code).Ok == true then
                    Modules.Codes.Redeemed += 1
                end
                return CODES.WaitSeconds + math.random() * 3
            end
        end
    end,
})

local LAG = {
    BackgroundFps = 15,
}

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:SetFast(isFast)
    if not Game.Graphics then
        return
    end
    local get = Game.Settings and Game.Settings.Get
    local display = Modules.Display
    local owner = next(display.Owners)
    if owner then
        display:SetEffectsHidden(owner, false)
    end
    Game.Graphics.Apply(isFast or get and get("FastMode") == true, get and get("PotatoMode") == true)
    if owner then
        task.defer(task.defer, function()
            if not Script.Destroyed then
                display:SetEffectsHidden(owner, true)
            end
        end)
    end
end

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    if Game.Graphics and Game.Graphics.StopAuto then
        Game.Graphics.StopAuto()
    end
    self:SetFast(true)
    self.Scope:Add(function()
        self:SetFast(false)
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
        if not Modules.Data:IsReady() then
            return
        end
        table.insert(self.Samples, {
            At = os.clock(),
            Level = Modules.Data:Level(),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
    end)
end

function Modules.Stats:LevelsPerMinute()
    local first, last = self.Samples[1], self.Samples[#self.Samples]
    if not first or last.At == first.At then
        return 0
    end
    return math.max((last.Level - first.Level) / (last.At - first.At) * 60, 0)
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
    ["Auto Throw"] = "auto farm, toss, hero, perfect, meter, food, space",
    ["Use Lucky Throws"] = "luck, super throw, clover, rare",
    ["Skip Animation"] = "fast, cutscene, camera, effects, no animation, instant, reveal",
    ["Remove Ads"] = "advertisement, robux, offers, starter pack, deal, popup",
    ["Auto Train"] = "level, xp, pull up, bar, gym, strength, throw power, afk",
    ["Auto Tap Boost"] = "2x, bubble, double, xp, circle",
    ["Auto Equip Best"] = "heroes, place, income, plot",
    ["Auto Fuse"] = "fuse machine, merge, combine, heroes",
    ["Auto Sell"] = "heroes, cash, money, inventory, backpack",
    ["Rarities"] = "common, rare, epic, legendary, mythic, filter",
    ["Keep Mutated"] = "mutation, gold, diamond, emerald, ruby, rainbow, protect, lock",
    ["Auto Buy Bar"] = "training, pull up, xp, level, upgrade",
    ["Auto Buy Power"] = "shop, food, throw, weapon, upgrade, equip",
    ["Auto Upgrade Plot"] = "fence, slots, space, base, more",
    ["Auto Claim Playtime"] = "time, gift, cash, reward",
    ["Auto Claim Daily Reward"] = "login, streak, gift, calendar",
    ["Auto Claim Quests"] = "daily, missions, stamps, reward",
    ["Auto Hatch Eggs"] = "quest egg, hero egg, night egg, big egg, open",
    ["Auto Claim Index"] = "collection, heroes, trail, reward, collect",
    ["Auto Claim Free Hero"] = "robin, shop, gift",
    ["Auto Claim Offline Cash"] = "away, money, welcome back",
    ["Auto Redeem Codes"] = "codes, promo, gift code, boost",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, fast mode, textures, optimize",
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
    Description = `Throw Powers V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "ThrowPowers",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/ThrowPowers/Languages/{}.json",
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
Modules.Train:Start()
Modules.Stats:Start()
Root:Loop("Pads", PADS.Interval, function()
    Modules.Walk:WatchPads()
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
for _, tab in {
    {"Farming", "rocket", COLORS.Orange},
    {"Heroes", "users", COLORS.Yellow},
    {"Upgrades", "trending-up", COLORS.Blue},
    {"Rewards", "gift", COLORS.Green},
    {"Stats", "chart-column", COLORS.Cyan},
    {"Settings", "settings", COLORS.Gray},
} do
    Tabs[tab[1]] = Window:Tab({
        Title = tab[1],
        Icon = tab[2],
        Color = tab[3],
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
    addSwitch(ThrowSection, "Auto Throw", "Throw", "rocket", COLORS.Orange)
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

    local TrainSection = Tabs.Farming:Section({
        Title = "Training",
    })
    addSwitch(TrainSection, "Auto Train", "Train", "dumbbell", COLORS.Blue)
    addSwitch(TrainSection, "Auto Tap Boost", "Tap", "pointer", COLORS.Yellow)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local HeroSection = Tabs.Heroes:Section({
        Title = "Heroes",
    })
    addSwitch(HeroSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    addSwitch(HeroSection, "Auto Fuse", "Fuse", "merge", COLORS.Purple)

    local SellSection = Tabs.Heroes:Section({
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
            Modules.Heroes.Rarities = selected(titles)
        end,
    })
    SellSection:Switch({
        Title = "Keep Mutated",
        Icon = "lock",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Heroes.KeepMutated = enabled
        end,
    })
end

do
    local UpgradeSection = Tabs.Upgrades:Section({
        Title = "Upgrades",
    })
    addSwitch(UpgradeSection, "Auto Buy Bar", "Bar", "dumbbell", COLORS.Blue)
    addSwitch(UpgradeSection, "Auto Buy Power", "Power", "zap", COLORS.Orange)
    addSwitch(UpgradeSection, "Auto Upgrade Plot", "Slot", "fence", COLORS.Green)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim Playtime", "Playtime", "clock", COLORS.Cyan)
    addSwitch(RewardSection, "Auto Claim Daily Reward", "Daily", "calendar-check", COLORS.Blue)
    addSwitch(RewardSection, "Auto Claim Quests", "Quests", "scroll-text", COLORS.Orange)
    addSwitch(RewardSection, "Auto Hatch Eggs", "Eggs", "egg", COLORS.Yellow)
    addSwitch(RewardSection, "Auto Claim Index", "Index", "book-open", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Free Hero", "Free", "gift", COLORS.Red)
    addSwitch(RewardSection, "Auto Claim Offline Cash", "Offline", "moon", COLORS.Purple)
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
        {"Throws", "rocket", COLORS.Orange},
        {"Perfect Throws", "target", COLORS.Green},
        {"Heroes Sold", "banknote", COLORS.Green},
        {"Heroes Fused", "merge", COLORS.Purple},
        {"Upgrades", "trending-up", COLORS.Blue},
        {"Last Hero", "user", COLORS.Yellow},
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
        {"Level", "dumbbell", COLORS.Blue},
        {"Levels per Minute", "zap", COLORS.Yellow},
        {"Throw Power", "rocket", COLORS.Orange},
        {"Area", "map", COLORS.Purple},
        {"Next Area In", "clock", COLORS.Cyan},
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
        show(labels["Heroes Sold"], tostring(Modules.Heroes.Sold))
        show(labels["Heroes Fused"], tostring(Modules.Heroes.Fused))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(labels["Last Hero"], Modules.Throw.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        if not data:IsReady() then
            return
        end
        show(labels["Money"], number(data:Number("Money")))
        show(labels["Money per Second"], number(tonumber(LocalPlayer:GetAttribute("IncomeRate")) or 0))
        show(labels["Level"], tostring(data:Level()))
        show(labels["Levels per Minute"], string.format("%.1f", Modules.Stats:LevelsPerMinute()))
        show(labels["Throw Power"], number(data:Power()))
        local area = data:Area()
        show(labels["Area"], area and area.Name or "None")
        local seconds = Modules.Train:SecondsToNext()
        show(labels["Next Area In"], seconds == math.huge and "None" or Modules.Format.Duration(seconds))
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
