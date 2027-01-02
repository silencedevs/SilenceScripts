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

if Environment.SilenceKnifeForAnimals then
    Environment.SilenceKnifeForAnimals:Destroy()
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
    if Environment.SilenceKnifeForAnimals == self then
        Environment.SilenceKnifeForAnimals = nil
    end
end

Environment.SilenceKnifeForAnimals = Script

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

if _G.SilenceKnifeForAnimalsRuntime then
    pcall(_G.SilenceKnifeForAnimalsRuntime.Destroy, _G.SilenceKnifeForAnimalsRuntime)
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
    Train = {},
    Shop = {},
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
    {1e48, "Qid"},
    {1e45, "Qad"},
    {1e42, "Td"},
    {1e39, "Dd"},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceKnifeForAnimals then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

local GAME_TIMEOUT = 20

local Shared = Services.ReplicatedStorage:WaitForChild("Shared", GAME_TIMEOUT)
local Controllers

local function gameModule(name)
    return loadModule(`Shared/Game/{name}`)
end

local function controller(name)
    local success, result = Modules.Errors:Guard("Game", function()
        Controllers = Controllers or LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client", GAME_TIMEOUT):WaitForChild("Controllers", GAME_TIMEOUT)
        return requireModule(assert(Controllers:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`))
    end)
    return success and result or nil
end

local Game = {
    Data = gameModule("Data"),
    Content = gameModule("ContentConfig"),
    Bait = gameModule("Bait"),
    Field = gameModule("KnifeField"),
    Power = gameModule("ThrowPower"),
    Circle = gameModule("TrainingCircle"),
    Tutorial = gameModule("TutorialSteps"),
    Rules = gameModule("AutoThrowRules"),
    Hold = gameModule("EventHold"),
    Stage = controller("KnifeStage"),
    Knife = controller("KnifeController"),
    Animals = controller("FieldController"),
    Look = controller("SmoothLook"),
    Zoom = controller("KnifeZoom"),
    Arc = controller("KnifeArcAim"),
    Hud = controller("HudVisibility"),
    Hop = controller("TreadmillHop"),
    Shop = controller("BaitShopController"),
    Limited = gameModule("LimitedAnimal"),
    Favorite = gameModule("Favorite"),
    Best = gameModule("BestShare"),
    Gifts = gameModule("GiftEgg"),
    Lucky = gameModule("LuckyCast"),
    Daily = gameModule("DailyRewards"),
    Playtime = gameModule("PlaytimeGifts"),
    Missions = gameModule("DailyMissions"),
    Likes = gameModule("LikeCodes"),
    WalkIns = gameModule("WalkIns"),
    Robux = gameModule("Shop"),
}
Game.IsSupported = type(firesignal) == "function" or type(getconnections) == "function"
for _, name in {"Data", "Content", "Bait", "Field", "Power", "Circle", "Tutorial", "Rules", "Hold", "Stage", "Knife", "Animals", "Look", "Zoom", "Hud", "Hop"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local function pause()
    task.wait(0.35 + math.random() * 0.35)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function remote(name)
    local folder = Services.ReplicatedStorage:WaitForChild("Remotes", MODULE_TIMEOUT)
    return assert(folder and folder:WaitForChild(name, MODULE_TIMEOUT), `{name} is missing`)
end

local function send(name, ...)
    Modules.Control:Mark()
    remote(name):FireServer(...)
end

local function ask(name, ...)
    Modules.Control:Mark()
    local answer = remote(name):InvokeServer(...)
    return type(answer) == "table" and answer or {}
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

function Modules.Data:Read(name)
    local success, value = pcall(function()
        return Game.Data.client[name]()
    end)
    return success and value or nil
end

function Modules.Data:All()
    return Game.Data.client()
end

function Modules.Data:Number(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:Cash()
    local cash = self:Read("coins")
    return type(cash) == "number" and cash or 0
end

function Modules.Data:Base()
    local map = workspace:FindFirstChild("Map")
    local bases = map and map:FindFirstChild("Bases")
    local name = LocalPlayer:GetAttribute("BaseName")
    return bases and type(name) == "string" and bases:FindFirstChild(name) or nil
end

function Modules.Data:IsReady()
    return self:Base() ~= nil and self:Read("settings") ~= nil and LocalPlayer:FindFirstChild("PetInventory") ~= nil and LocalPlayer:FindFirstChild("EquippedPets") ~= nil
end

function Modules.Data:Lesson()
    local step = LocalPlayer:GetAttribute(Game.Tutorial.STEP_ATTRIBUTE)
    if type(step) ~= "number" or step < 1 then
        return nil
    end
    return Game.Tutorial.id(LocalPlayer:GetAttribute(Game.Tutorial.FLOW_ATTRIBUTE), step)
end

function Modules.Data:IsTeaching()
    return self:Lesson() ~= nil
end

function Modules.Data:IsAway()
    return Game.Hold.now(LocalPlayer) and true or false
end

function Modules.Data:IsFull()
    return LocalPlayer:GetAttribute("BackpackFull") == true
end

function Modules.Data:Income()
    return self:Number("IncomeRate")
end

function Modules.Data:ZoneOf(level)
    local index = Game.Field.reachIndex(Game.Field.reach(level))
    return index, Game.Field.zoneOf(math.max(index, 1))
end

function Modules.Data:Area(order)
    for _, area in Game.Content.Areas do
        if area.Order == order then
            return area
        end
    end
    return nil
end

function Modules.Data:IncomeOf(pet)
    return tonumber(pet:GetAttribute("IncomePerSecond")) or 0
end

function Modules.Data:Weakest()
    local weakest, used = math.huge, 0
    for _, pet in LocalPlayer.EquippedPets:GetChildren() do
        used += 1
        weakest = math.min(weakest, self:IncomeOf(pet))
    end
    local slots = math.max(self:Number("PetCapacity"), 1)
    return used < slots and 0 or weakest, used, slots
end

function Modules.Data:Spares()
    return LocalPlayer.PetInventory:GetChildren()
end

function Modules.Data:RarityTitles()
    local titles = {}
    for name in Game.Content.Rarities do
        table.insert(titles, name)
    end
    table.sort(titles, function(first, second)
        return Game.Content.Rarities[first].Order < Game.Content.Rarities[second].Order
    end)
    return titles
end

function Modules.Data:SpeciesTitle(species)
    local animal = Game.Content.Animals[species]
    return animal and animal.DisplayName or species
end

local WALK = {
    Radius = 2.5,
    Height = 5,
    Spacing = 8,
    Touch = 2,
    TouchSeconds = 0.06,
    StuckSeconds = 0.8,
    Attempts = 8,
    SideStep = 8,
    Progress = 5,
}

local PADS = {
    Label = "SilencePad",
    Cost = 40,
    Height = 12,
    Margin = 2,
}

function Modules.Walk:WatchPads()
    if not Game.WalkIns then
        return
    end
    local success, pads = pcall(Game.WalkIns.list)
    local seen = {}
    for _, pad in success and pads or {} do
        local half = pad.Half or Vector2.one * (pad.Radius or 0)
        local key = `{pad.Name}/{math.round(pad.Frame.X)}/{math.round(pad.Frame.Z)}`
        if half.X > 0 and not seen[key] then
            seen[key] = true
            if not self.Pads[key] then
                local part = Instance.new("Part")
                part.Anchored = true
                part.CanCollide = false
                part.CanTouch = false
                part.Transparency = 1
                part.Size = Vector3.new((half.X + PADS.Margin) * 2, PADS.Height, (half.Y + PADS.Margin) * 2)
                part.CFrame = pad.Frame
                local modifier = Instance.new("PathfindingModifier")
                modifier.Label = PADS.Label
                modifier.Parent = part
                part.Parent = workspace
                self.Pads[key] = part
            end
        end
    end
    for key, part in self.Pads do
        if not seen[key] then
            part:Destroy()
            self.Pads[key] = nil
        end
    end
end

function Modules.Walk:Start()
    self.Pads = {}
    Root:Add(function()
        for _, part in self.Pads do
            part:Destroy()
        end
        self.Pads = {}
    end)
    Root:Loop("Walk", 10, function()
        self:WatchPads()
    end)
end

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() and not Modules.Character.Root.Anchored then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:FindPath(goal)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = true,
        WaypointSpacing = WALK.Spacing,
        Costs = {
            [PADS.Label] = PADS.Cost,
        },
    })
    local success = pcall(path.ComputeAsync, path, Modules.Character.Root.Position, goal)
    return success and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
end

function Modules.Walk:Follow(points, goal, reach, isThere)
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
            if isThere() then
                return true
            end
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

function Modules.Walk:To(goal, reach, isThere)
    if not Modules.Character:IsAlive() then
        return false
    end
    isThere = isThere or function()
        return false
    end
    local function isDone()
        return isThere() or self:Distance(goal) <= reach
    end
    if isDone() then
        return true
    end
    Modules.Train:Leave()
    if not Modules.Throw:Leave() then
        return false
    end
    local failures = 0
    while Modules.Character:IsAlive() and not isDone() do
        Modules.Train:Leave()
        local before = self:Distance(goal)
        local points = self:FindPath(goal)
        if not points then
            points = {
                {
                    Position = goal,
                    Action = Enum.PathWaypointAction.Walk,
                },
            }
        end
        self:Follow(points, goal, reach, isThere)
        if not isDone() and before - self:Distance(goal) < WALK.Progress then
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

function Modules.Control:Release()
    Modules.Shop:Cancel()
    if Game.Arc then
        Game.Arc.guide(false)
    end
end

function Modules.Control:Halt()
    local run = self.Current
    self.Current = nil
    self.Session:Clean()
    if not run and not Modules.Throw.IsOurs then
        return
    end
    self:Release()
    if not Modules.Character:IsAlive() then
        return
    end
    Modules.Walk:Stop()
    task.spawn(function()
        if run then
            Modules.Train:Leave()
        end
        if Modules.Throw.IsOurs and not self:IsOn("Throw") then
            Modules.Throw:Leave()
        end
    end)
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
            self:Release()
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
        local isDisturbed = run.Job.Key ~= "Throw" and (Modules.Throw:IsThrowing() or Modules.Data:IsAway())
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
        if os.clock() < math.max(self.SendAt, self.QuietUntil) or Modules.Throw:HidesHud() then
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
    if Modules.Data:IsReady() and Modules.Data:IsFull() and not Modules.Throw:IsBusy() and self:IsOn("Throw") and #Modules.Pets:Spare() == 0 then
        return "Backpack full"
    end
    if self.Shown then
        local detail = self.Shown.Detail and self.Shown:Detail()
        return detail and `{self.Shown.Name}  ·  {detail}` or self.Shown.Name
    end
    return self:HasWork() and "Waiting" or "Nothing"
end

local TRAIN = {
    StartSeconds = 4,
    Outside = 9,
    TapLowest = 0.35,
    TapRandom = 0.7,
    CheckSeconds = 0.15,
}

Modules.Train.Taps = 0
Modules.Train.Shown = 0

function Modules.Train:IsActive()
    return LocalPlayer:GetAttribute("OnTreadmill") == true
end

function Modules.Train:Station()
    local base = Modules.Data:Base()
    return base and (base:FindFirstChild("_Treadmill") or base:FindFirstChild("Treadmill"))
end

function Modules.Train:Leave()
    if not self:IsActive() then
        return
    end
    Game.Hop.leave()
    waitUntil(3, function()
        return not self:IsActive()
    end)
    task.wait(0.6)
end

function Modules.Train:IsMaxed()
    return Modules.Data:Number("ThrowLevel") >= Game.Power.maxLevel()
end

function Modules.Train:Rate()
    local config = Game.Content.Progression
    local measured = Modules.Stats:RangePerSecond()
    local level = config.TreadmillLevels[math.max(Modules.Data:Number("TreadmillLevel"), 1)]
    local planned = level and level.StepReward / config.StepInterval or 1
    return math.max(measured, planned, 1)
end

function Modules.Train:Goals()
    local goals = {}
    if self:IsMaxed() then
        return goals
    end
    local data = Modules.Data
    local level, xp = math.max(data:Number("ThrowLevel"), 1), data:Number("ThrowXp")
    local index, area = data:ZoneOf(level)
    local rate = self:Rate()
    local hasZone, hasArea = false, false
    for next = level + 1, Game.Power.maxLevel() do
        local nextIndex, nextArea = data:ZoneOf(next)
        local isZone = not hasZone and nextIndex > index
        local isArea = not hasArea and nextArea > area
        if isZone or isArea then
            hasZone = true
            hasArea = hasArea or isArea
            table.insert(goals, {
                Area = nextArea,
                Index = nextIndex,
                Seconds = math.max(Game.Power.xpForLevels(level, next - level) - xp, 0) / rate,
            })
        end
        if hasArea then
            break
        end
    end
    return goals
end

function Modules.Train:AreaGoal()
    local area = Modules.Throw:Reach()
    for _, goal in self:Goals() do
        if goal.Area > area then
            return goal
        end
    end
    return nil
end

function Modules.Train:SecondsToNext()
    local goal = self:Goals()[1]
    return goal and goal.Seconds or math.huge
end

function Modules.Train:Tap()
    local offer = LocalPlayer:GetAttribute("TreadmillTapOffer")
    if offer == nil or offer == self.LastOffer then
        return
    end
    self.LastOffer = offer
    self.Shown += 1
    task.wait(TRAIN.TapLowest + math.random() * TRAIN.TapRandom)
    local button = LocalPlayer.PlayerGui:FindFirstChild("TreadmillTap", true)
    if button and button.Visible and self:IsActive() and LocalPlayer:GetAttribute("TreadmillTapOffer") == offer and Modules.Control:IsOn("Tap") then
        self.Taps += 1
        press(button.Activated)
    end
end

function Modules.Train:Run()
    if not self:IsActive() then
        local station = assert(self:Station(), "Your dummy is missing")
        local goal = Game.Circle.frame(station).Position
        if Modules.Walk:Distance(goal) < TRAIN.Outside then
            local area = Modules.Data:Base():FindFirstChild("Base")
            local away = area and flat(area.Position - goal) or Vector3.zAxis
            Modules.Walk:To(goal + away.Unit * (TRAIN.Outside + 1), 2)
            task.wait(0.4)
        end
        Modules.Walk:To(goal, 1.5, function()
            return self:IsActive()
        end)
        if not waitUntil(TRAIN.StartSeconds, function()
            return self:IsActive()
        end) then
            return false
        end
    end
    while self:IsActive() and Modules.Plan:Wants("Train") and not Modules.Control:IsInterrupted("Train") do
        Modules.Control:Touch()
        task.wait(TRAIN.CheckSeconds)
    end
    self:Leave()
end

function Modules.Train:Start()
    Root:Loop("Auto Tap Boost", 0.1, function()
        if Modules.Control:IsOn("Tap") and self:IsActive() then
            self:Tap()
        end
    end)
end

local THROW = {
    EnterSeconds = 9,
    LeaveSeconds = 6,
    AimSeconds = 7,
    AimSpeed = 7,
    AimAngle = 1.4,
    AimLowest = 0.5,
    AimRandom = 0.6,
    SettleLowest = 0.12,
    SettleRandom = 0.3,
    EndSeconds = 60,
    SkipSeconds = 20,
    EmptySeconds = 6,
    DeckInset = 5,
    DeckDepth = 3,
    BlockSeconds = 30,
    LuckySeconds = 180,
    LuckyWait = 2,
    InputSeconds = 25,
    ManualSeconds = 60,
    PanelSeconds = 6,
    Ratios = 15,
    Ratio = 4,
}

Modules.Throw.Count = 0
Modules.Throw.Caught = 0
Modules.Throw.Ratios = {}
Modules.Throw.Tried = {}
Modules.Throw.InputAt = 0

function Modules.Throw:IsThrowing()
    return Game.Knife.isBusy() == true or Game.Stage.state() == "throwing"
end

function Modules.Throw:IsBusy()
    return self:IsThrowing() or Game.Hud.screenTaken() == true or LocalPlayer:GetAttribute("CinematicBusy") == true or Modules.Data:IsAway()
end

function Modules.Throw:HidesHud()
    return Game.Stage.state() ~= "idle" or self:IsBusy()
end

function Modules.Throw:IsPlaying()
    if Game.Stage.state() ~= "idle" and not self.IsOurs and os.clock() - self.InputAt < THROW.ManualSeconds then
        return true
    end
    return Game.Hud.blockingPanelOpen() and os.clock() - self.InputAt < THROW.InputSeconds
end

function Modules.Throw:TakeOver()
    if Modules.Control:IsOn("Throw") and Game.Stage.state() ~= "idle" then
        self.IsOurs = true
    end
end

function Modules.Throw:Leave()
    if Game.Stage.state() == "idle" then
        return true
    end
    waitUntil(THROW.EndSeconds, function()
        return Game.Stage.state() == "idle" or Game.Stage.isAiming()
    end)
    if Game.Stage.isAiming() then
        pause()
        Game.Stage.leave()
    end
    local hasLeft = waitUntil(THROW.LeaveSeconds, function()
        return Game.Stage.state() == "idle"
    end)
    self.IsOurs = false
    task.wait(0.3)
    return hasLeft
end

function Modules.Throw:Enter()
    if Game.Stage.state() ~= "idle" then
        return waitUntil(THROW.EnterSeconds, function()
            return Game.Stage.isAiming()
        end)
    end
    local deck = Game.Field.deck()
    if not deck or not Modules.Character:IsAlive() then
        return false
    end
    local position = Modules.Character.Root.Position
    if Game.Field.onDeck(position, 0) then
        if not Game.Stage.enterNow() then
            return false
        end
    else
        local goal = Vector3.new(
            math.clamp(position.X + math.random(-4, 4), deck.x0 + THROW.DeckInset, deck.x1 - THROW.DeckInset),
            deck.y,
            deck.z0 + THROW.DeckDepth
        )
        if not Modules.Walk:To(goal, 1, function()
            return Game.Stage.state() ~= "idle"
        end) then
            return false
        end
    end
    return waitUntil(THROW.EnterSeconds, function()
        return Game.Stage.isAiming()
    end)
end

function Modules.Throw:Reach()
    local index = Game.Field.reachIndex(Game.Field.myReach())
    return (Game.Field.zoneOf(math.max(1, index)))
end

function Modules.Throw:Find()
    local now = os.clock()
    for id, untilTime in self.Tried do
        if untilTime < now then
            self.Tried[id] = nil
        end
    end
    local best, other = Game.Rules.best(Game.Animals.list(), Modules.Character.Root.Position, self.Tried, now, self:Reach())
    return best or other
end

function Modules.Throw:Steer(animal, seconds)
    local camera = workspace.CurrentCamera
    Game.Zoom.frame(animal.root.Position.Z)
    local offset = Game.Animals.aimPoint(animal) - camera.CFrame.Position
    local look = camera.CFrame.LookVector
    local from, goal = flat(look), flat(offset)
    if from.Magnitude < 0.001 or goal.Magnitude < 0.001 then
        return false
    end
    offset = offset.Unit
    from, goal = from.Unit, goal.Unit
    local yaw = math.atan2(goal:Dot(from:Cross(Vector3.yAxis)), goal:Dot(from))
    local pitch = math.asin(math.clamp(look.Y, -1, 1)) - math.asin(math.clamp(offset.Y, -1, 1))
    Game.Look.turn(Vector2.new(yaw, pitch) * (1 - math.exp(-seconds * THROW.AimSpeed)))
    return math.deg(math.acos(math.clamp(look:Dot(offset), -1, 1))) <= THROW.AimAngle
end

function Modules.Throw:Aim(animal)
    local isArc = Game.Arc ~= nil and Game.Arc.inUse() == true
    local startedAt = os.clock()
    local patience = THROW.AimLowest + math.random() * THROW.AimRandom
    local steadyAt
    local settle = THROW.SettleLowest + math.random() * THROW.SettleRandom
    local isAimed = false
    while os.clock() - startedAt < THROW.AimSeconds and Game.Stage.isAiming() do
        local seconds = Services.RunService.RenderStepped:Wait()
        local current = Game.Animals.get(animal.id)
        if not current or not current.reachable or not current.model.Parent or not Modules.Control:IsOn("Throw") then
            break
        end
        local isOn
        if isArc then
            Game.Arc.guide(true, current)
            local target = Game.Arc.target()
            isOn = target ~= nil and target.id == current.id
        else
            isOn = self:Steer(current, seconds)
        end
        steadyAt = isOn and (steadyAt or os.clock()) or nil
        if steadyAt and os.clock() - startedAt >= patience and os.clock() - steadyAt >= settle and not Game.Zoom.settling() then
            isAimed = true
            break
        end
    end
    if isArc then
        Game.Arc.guide(false)
    end
    return isAimed
end

function Modules.Throw:WantsLucky()
    if not Game.Lucky or not Modules.Control:IsOn("Lucky") or Modules.Data:IsTeaching() then
        return false
    end
    if Modules.Data:Number(Game.Lucky.COUNT_ATTRIBUTE) < 1 or LocalPlayer:GetAttribute(Game.Lucky.ARMED_ATTRIBUTE) == true then
        return false
    end
    return not Modules.Control:IsOn("Train") or Modules.Train:SecondsToNext() > THROW.LuckySeconds
end

function Modules.Throw:UseLucky()
    pause()
    send("LuckyCast", Game.Lucky.USE)
    waitUntil(THROW.LuckyWait, function()
        return LocalPlayer:GetAttribute(Game.Lucky.ARMED_ATTRIBUTE) == true
    end)
end

function Modules.Throw:Once()
    local startedAt = os.clock()
    if not self:Enter() then
        return false
    end
    local animal
    if not waitUntil(THROW.EmptySeconds, function()
        animal = self:Find()
        return animal ~= nil or not Game.Stage.isAiming()
    end) or not animal then
        return false
    end
    if self:WantsLucky() then
        self:UseLucky()
    end
    local isAimed = self:Aim(animal)
    self.Tried[animal.id] = os.clock() + THROW.SkipSeconds
    local current = Game.Animals.get(animal.id)
    if not isAimed or not current or not Game.Stage.isAiming() then
        return Game.Stage.isAiming()
    end
    if not Game.Knife.throwAt(current) then
        return true
    end
    self.Count += 1
    waitUntil(1, function()
        return self:IsThrowing()
    end)
    local isOver = waitUntil(THROW.EndSeconds, function()
        return not self:IsThrowing() and (Game.Stage.state() == "idle" or Game.Stage.isAiming()) and not self:IsBusy()
    end)
    local seconds = os.clock() - startedAt
    self.Seconds = self.Seconds and self.Seconds * 0.7 + seconds * 0.3 or seconds
    return isOver
end

function Modules.Throw:Run()
    local misses = 0
    self.IsOurs = true
    while Modules.Plan:Wants("Throw") and not Modules.Control:IsInterrupted("Throw") do
        local caught = self.Caught
        if self:Once() then
            misses = 0
        else
            misses += 1
            if misses >= 3 then
                Modules.Plan.BlockedUntil = os.clock() + THROW.BlockSeconds
                self:Leave()
                return false
            end
            task.wait(1)
        end
        Modules.Control:Touch()
        if self.Caught > caught then
            Modules.Control:Rest()
        end
    end
    if not Modules.Plan:Wants("Throw") then
        self:Leave()
    end
end

function Modules.Throw:Learn(result)
    local animal = Game.Content.Animals[result.speciesId]
    local normal = animal and animal.IncomePerSecond
    if normal and normal > 0 and tonumber(result.income) then
        table.insert(self.Ratios, result.income / normal)
        if #self.Ratios > THROW.Ratios then
            table.remove(self.Ratios, 1)
        end
    end
end

function Modules.Throw:Gain(income, weakest)
    local sum = math.max(income * THROW.Ratio - weakest, 0)
    for _, ratio in self.Ratios do
        sum += math.max(income * ratio - weakest, 0)
    end
    return sum / (#self.Ratios + 1)
end

function Modules.Throw:Start()
    Root:Connect(Services.UserInputService.InputBegan, function(input)
        if input.KeyCode ~= Enum.KeyCode.F15 then
            self.InputAt = os.clock()
            if not Modules.Control:IsOn("Throw") then
                self.IsOurs = false
            end
        end
    end)
    Root:Connect(remote("CatchResult").OnClientEvent, function(result)
        if type(result) == "table" and result.caught == true and result.speciesId then
            self.Caught += 1
            self.Last = Modules.Data:SpeciesTitle(result.speciesId)
            self:Learn(result)
        end
    end)
    local openAt
    Root:Loop("Panels", 0.5, function()
        local isIdle = Modules.Control:HasWork() and not Modules.Shop.IsOpen and os.clock() - self.InputAt > THROW.InputSeconds
        if isIdle and Game.Hud.blockingPanelOpen() then
            openAt = openAt or os.clock()
            if os.clock() - openAt > THROW.PanelSeconds then
                openAt = nil
                Game.Hud.closeAll("Silence")
            end
        else
            openAt = nil
        end
    end)
end

local KEEP_FOLDER = "Silence"
local KEEP_SECONDS = 4
local SETTLE_SECONDS = 2

function Modules.Keeper:Path()
    return `{KEEP_FOLDER}/KnifeForAnimals-{LocalPlayer.UserId}.json`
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

Modules.Keeper.SentAt = {}
Modules.Keeper.Held = {}

function Modules.Keeper:Choose(name, value)
    local settings = Modules.Data:Read("settings")
    local current = settings and settings[name]
    if current == nil then
        return
    end
    if current ~= value then
        if type(self:Read()[name]) ~= "table" then
            self:Write(name, {
                Before = current,
                Ours = value,
            })
        end
        self.SentAt[name] = os.clock()
        remote("SettingsAction"):FireServer(name, value)
    end
end

function Modules.Keeper:Hold(scope, name, value)
    self.Held[name] = true
    scope:Loop("Settings", KEEP_SECONDS, function()
        self:Choose(name, value)
    end)
    scope:Add(function()
        self.Held[name] = nil
        self:Restore(name)
    end)
end

function Modules.Keeper:Restore(name)
    local settings = Modules.Data:Read("settings")
    local kept = self:Read()[name]
    if not settings or type(kept) ~= "table" then
        return
    end
    local wait = (self.SentAt[name] or 0) + SETTLE_SECONDS - os.clock()
    if wait > 0 then
        task.delay(wait, function()
            if not self.Held[name] then
                self:Restore(name)
            end
        end)
        return
    end
    if settings[name] == kept.Ours then
        remote("SettingsAction"):FireServer(name, kept.Before)
    end
    self:Write(name, nil)
end

local SKIP_SETTING = "skipFilms"

Modules.Skip.Scope = Scope.new(Root)

function Modules.Skip:SetEnabled(enabled)
    self.Scope:Clean()
    if enabled then
        Modules.Keeper:Hold(self.Scope, SKIP_SETTING, true)
    else
        Modules.Keeper:Restore(SKIP_SETTING)
    end
end

local PLAN = {
    HoldSeconds = 45,
    ThrowSeconds = 24,
    LowestGain = 1e-6,
    CacheSeconds = 4,
    Patience = 1.3,
    TrainSeconds = 300,
    NearSeconds = 120,
    Throws = 4,
}

Modules.Plan.ChangedAt = -math.huge
Modules.Plan.RatesAt = -math.huge
Modules.Plan.BlockedUntil = 0
Modules.Plan.TrainAt = 0
Modules.Plan.ThrowsTo = 0
Modules.Plan.Income = 0
Modules.Plan.Averages = {}

function Modules.Plan:AreaIncome(order)
    if self.Averages[order] then
        return self.Averages[order]
    end
    local area = Modules.Data:Area(order)
    local sum, weights = 0, 0
    for _, entry in area and area.eggs or {} do
        local egg = Game.Content.Hatching[entry.id]
        local animal = egg and Game.Content.Animals[egg.ResultSpeciesId]
        if animal and animal.IncomePerSecond then
            sum += animal.IncomePerSecond * entry.weight
            weights += entry.weight
        end
    end
    self.Averages[order] = weights > 0 and sum / weights or 0
    return self.Averages[order]
end

function Modules.Plan:BestIncome()
    local best = 0
    for _, animal in Game.Animals.list() do
        local species = animal.reachable and not animal.rock and Game.Content.Animals[animal.speciesId]
        if species then
            best = math.max(best, species.IncomePerSecond or 0)
        end
    end
    return best
end

function Modules.Plan:Rates(income)
    if os.clock() - self.RatesAt < PLAN.CacheSeconds then
        return self.ThrowRate, self.TrainRate
    end
    local area = Modules.Throw:Reach()
    local weakest = Modules.Data:Weakest()
    local average = self:AreaIncome(area)
    local best = math.max(self:BestIncome(), average)
    local gain = Modules.Throw:Gain(best, weakest)
    local train = 0
    for _, goal in Modules.Train:Goals() do
        local scale = goal.Area > area and average > 0 and self:AreaIncome(goal.Area) / average or 1
        local better = Modules.Throw:Gain(best * scale, weakest)
        if better > gain then
            train = math.max(train, math.log(better / math.max(gain, income * PLAN.LowestGain)) / math.max(goal.Seconds, 1))
        end
    end
    self.ThrowRate = gain / income / (Modules.Throw.Seconds or PLAN.ThrowSeconds)
    self.TrainRate = train
    self.RatesAt = os.clock()
    return self.ThrowRate, self.TrainRate
end

local LESSONS = {
    Throw = "Throw",
    PlaceAnimal = "Throw",
    GetOnBar = "Train",
    ReachLevel = "Train",
    PressStop = "Train",
    BuyBait = "Throw",
    ThrowAgain = "Throw",
    UpgradeBar = "Throw",
}

function Modules.Plan:EquippedIncome()
    local income = 0
    for _, pet in LocalPlayer.EquippedPets:GetChildren() do
        income += Modules.Data:IncomeOf(pet)
    end
    return income
end

function Modules.Plan:Prefer()
    local lesson = Modules.Data:Lesson()
    if lesson then
        return LESSONS[lesson] or "Throw"
    end
    if not Modules.Control:IsOn("Train") then
        return "Throw"
    end
    if Modules.Train:IsMaxed() then
        return "Throw"
    end
    local income = self:EquippedIncome()
    if income <= 0 then
        return "Throw"
    end
    local throw, train = self:Rates(income)
    if throw <= 0 and train <= 0 then
        return Modules.Train:AreaGoal() and "Train" or "Throw"
    end
    if self.Choice == "Throw" then
        throw *= PLAN.Patience
    elseif self.Choice == "Train" then
        train *= PLAN.Patience
    end
    return throw > train and "Throw" or "Train"
end

function Modules.Plan:Decide()
    local choice = self:Prefer()
    if Modules.Data:IsTeaching() then
        return choice
    end
    if Modules.Throw.Count < self.ThrowsTo then
        return "Throw"
    end
    local income = self:EquippedIncome()
    if choice ~= "Train" or self.Choice ~= "Train" or income > self.Income then
        self.Income = income
        self.TrainAt = os.clock()
    elseif os.clock() - self.TrainAt > PLAN.TrainSeconds then
        local goal = Modules.Train:AreaGoal()
        if not goal or goal.Seconds > PLAN.NearSeconds then
            self.ThrowsTo = Modules.Throw.Count + PLAN.Throws
            return "Throw"
        end
    end
    return choice
end

function Modules.Plan:Wants(key)
    if not Modules.Control:IsOn(key) or Modules.Data:IsAway() then
        return false
    end
    if Modules.Data:Lesson() == "PlaceAnimal" and Modules.Control:IsOn("Equip") and #Modules.Data:Spares() > 0 then
        return false
    end
    if key == "Throw" and (Modules.Data:IsFull() or os.clock() < self.BlockedUntil) then
        return false
    end
    local canTrain = Modules.Train:Station() ~= nil
    if key == "Train" and not canTrain then
        return false
    end
    local other = key == "Throw" and "Train" or "Throw"
    if not Modules.Control:IsOn(other) or other == "Train" and not canTrain then
        return true
    end
    if other == "Throw" and (Modules.Data:IsFull() or os.clock() < self.BlockedUntil) then
        return true
    end
    if Modules.Data:IsTeaching() or os.clock() - self.ChangedAt > PLAN.HoldSeconds then
        local choice = self:Decide()
        if choice ~= self.Choice then
            self.Choice = choice
            self.ChangedAt = os.clock()
        end
    end
    return self.Choice == key
end

local SHOP = {
    OpenSeconds = 5,
    AnswerSeconds = 4,
    Reach = 2,
    Outside = 5,
    FailSeconds = 45,
    SignReach = 4,
    PenShare = 0.25,
    PenSeconds = 900,
}

Modules.Shop.NextAt = 0
Modules.Shop.Bought = 0

function Modules.Shop:Save()
    return {
        foodsOwned = Modules.Data:Read("foodsOwned") or {},
        equippedFood = Modules.Data:Read("equippedFood"),
        coins = Modules.Data:Cash(),
    }
end

function Modules.Shop:BestOwned(save)
    local best
    for _, knife in Game.Bait.list() do
        if Game.Bait.owns(save, knife.Id) then
            best = knife.Id
        end
    end
    return best
end

function Modules.Shop:Wanted()
    local save = self:Save()
    local lesson = Game.Bait.tutorialOf(LocalPlayer)
    if Modules.Data:Lesson() == "BuyBait" then
        local free = Game.Bait.TUTORIAL_FREE
        if Game.Bait.canBuy(save, free, lesson) then
            return free
        end
    end
    local wanted = Game.Bait.bestToBuy(save)
    if wanted and Game.Bait.canBuy(save, wanted, lesson) then
        return wanted
    end
    local best = self:BestOwned(save)
    if best and Game.Bait.equipped(save) ~= best then
        return best
    end
    return nil
end

function Modules.Shop:Press(id)
    local button = Game.Shop.buyButton(id)
    if not button then
        return false
    end
    pause()
    press(button.Activated)
    return true
end

function Modules.Shop:Close()
    if Game.Shop.isOpen() then
        pause()
        local close = Game.Shop.closeButton()
        if close then
            press(close.Activated)
        end
    end
end

function Modules.Shop:Cancel()
    if self.IsOpen then
        self.IsOpen = false
        local close = Game.Shop.isOpen() and Game.Shop.closeButton()
        if close then
            press(close.Activated)
        end
    end
end

function Modules.Shop:IsInside(pad)
    local offset = pad.CFrame:PointToObjectSpace(Modules.Character.Root.Position)
    return math.abs(offset.X) < pad.Size.X / 2 + SHOP.Outside and math.abs(offset.Z) < pad.Size.Z / 2 + SHOP.Outside
end

function Modules.Shop:BuyKnife()
    local id = self:Wanted()
    local pad = Game.Shop.hitbox()
    self.NextAt = os.clock() + SHOP.FailSeconds
    if not id or not pad then
        return false
    end
    self.IsOpen = true
    local base = Modules.Data:Base():FindFirstChild("Base")
    if base and not Game.Shop.isOpen() and self:IsInside(pad) then
        Modules.Walk:To(base.Position, SHOP.Reach, function()
            return not self:IsInside(pad)
        end)
        task.wait(0.4)
    end
    local isThere = Modules.Walk:To(pad.Position, SHOP.Reach, Game.Shop.isOpen) and waitUntil(SHOP.OpenSeconds, Game.Shop.isOpen)
    if not isThere then
        self.IsOpen = false
        return false
    end
    task.wait(0.5 + math.random() * 0.5)
    local isOwned = Game.Bait.owns(self:Save(), id)
    if not isOwned then
        self:Press(id)
        isOwned = waitUntil(SHOP.AnswerSeconds, function()
            return Game.Bait.owns(self:Save(), id)
        end)
        self.Bought += isOwned and 1 or 0
    end
    if isOwned and not waitUntil(1, function()
        return Game.Bait.equipped(self:Save()) == id
    end) then
        self:Press(id)
        waitUntil(SHOP.AnswerSeconds, function()
            return Game.Bait.equipped(self:Save()) == id
        end)
    end
    self:Close()
    self.IsOpen = false
    if isOwned then
        self.NextAt = os.clock() + 2
    end
    return isOwned
end

Modules.Upgrades.Bought = 0
Modules.Upgrades.NextAt = 0

function Modules.Upgrades:Price()
    local level = Game.Content.Progression.TreadmillLevels[Modules.Data:Number("TreadmillLevel") + 1]
    return level and level.CashCost or math.huge
end

function Modules.Upgrades:Prompt()
    local base = Modules.Data:Base()
    local sign = base and base:FindFirstChild("TreadmillSign")
    local button = sign and sign:FindFirstChild("UpgradeButton")
    local prompt = button and button:FindFirstChild("UpgradePrompt", true)
    if not prompt or not prompt:IsA("ProximityPrompt") or not Game.Robux or prompt:GetAttribute(Game.Robux.PROMPT_ROBUX_ATTRIBUTE) ~= nil then
        return nil
    end
    return prompt
end

function Modules.Upgrades:UpgradeDummy()
    self.NextAt = os.clock() + SHOP.FailSeconds
    local prompt = self:Prompt()
    local button = prompt and prompt.Parent
    if not button or not Modules.Walk:To(button.Position, SHOP.SignReach) then
        return false
    end
    local hasBought = false
    while self:Price() <= Modules.Data:Cash() and Modules.Control:IsOn("Dummy") do
        prompt = self:Prompt()
        if not prompt or not waitUntil(3, function()
            return prompt.Enabled
        end) then
            break
        end
        pause()
        local level = Modules.Data:Number("TreadmillLevel")
        if type(fireproximityprompt) == "function" then
            fireproximityprompt(prompt)
        else
            send("ProgressionAction", "UpgradeTreadmill")
        end
        if not waitUntil(SHOP.AnswerSeconds, function()
            return Modules.Data:Number("TreadmillLevel") > level
        end) then
            break
        end
        self.Bought += 1
        hasBought = true
        Modules.Control:Touch()
    end
    if hasBought then
        self.NextAt = os.clock() + 1
        Modules.Plan.RatesAt = -math.huge
    end
    return hasBought
end

local function isFree()
    return not Modules.Throw:IsBusy() and not Modules.Throw:IsPlaying()
end

Modules.Control:Add({
    Key = "Dummy",
    Name = "Auto Upgrade Dummy",
    Ready = function()
        local upgrades = Modules.Upgrades
        if os.clock() < upgrades.NextAt or not isFree() then
            return false
        end
        local lesson = Modules.Data:Lesson()
        if lesson and lesson ~= "UpgradeBar" or not lesson and Modules.Train:IsMaxed() then
            return false
        end
        return Modules.Data:Cash() >= upgrades:Price() and upgrades:Prompt() ~= nil
    end,
    Run = function()
        return Modules.Upgrades:UpgradeDummy()
    end,
})

Modules.Control:Add({
    Key = "Knife",
    Name = "Auto Buy Knives",
    Ready = function()
        if not Game.Shop or os.clock() < Modules.Shop.NextAt or not isFree() then
            return false
        end
        return Modules.Shop:Wanted() ~= nil and Game.Shop.hitbox() ~= nil
    end,
    Run = function()
        return Modules.Shop:BuyKnife()
    end,
})

Modules.Control:Add({
    Key = "Throw",
    Name = "Auto Throw",
    Ready = function()
        return isFree() and Modules.Plan:Wants("Throw")
    end,
    Detail = function()
        return Modules.Throw.Last
    end,
    Run = function()
        return Modules.Throw:Run()
    end,
})

Modules.Control:Add({
    Key = "Train",
    Name = "Auto Train",
    Ready = function()
        return isFree() and Modules.Plan:Wants("Train")
    end,
    Detail = function()
        return Game.Content.Areas and Modules.Stats:AreaTitle()
    end,
    Run = function()
        return Modules.Train:Run()
    end,
})

local PETS = {
    EquipSeconds = 5,
    FailSeconds = 30,
    SellBatch = 12,
    SellLowest = 0.45,
    SellRandom = 0.5,
}

Modules.Pets.Rarities = nil
Modules.Pets.KeepMutated = false
Modules.Pets.Sold = 0

function Modules.Pets:IsBetter()
    local weakest, used, slots = Modules.Data:Weakest()
    for _, pet in Modules.Data:Spares() do
        if used < slots or Modules.Data:IncomeOf(pet) > weakest then
            return true
        end
    end
    return false
end

Modules.Control:AddTask({
    Key = "Equip",
    Name = "Auto Equip Best",
    Interval = 1,
    Run = function()
        if not Modules.Pets:IsBetter() then
            return
        end
        local lesson = Modules.Data:Lesson()
        if lesson == "Throw" then
            return
        end
        pause()
        if Modules.Throw:HidesHud() or not Modules.Pets:IsBetter() then
            return
        end
        send("PetEquipmentAction", "EquipBest")
        local isDone = waitUntil(4, function()
            return not Modules.Pets:IsBetter()
        end)
        Modules.Plan.RatesAt = -math.huge
        return isDone and PETS.EquipSeconds or PETS.FailSeconds
    end,
})

function Modules.Pets:IsKept(pet)
    local species = pet.Value
    if Game.Limited.is(species) or Game.Gifts and Game.Gifts.entry(species) ~= nil then
        return true
    end
    if Game.Favorite.on(pet) or pet:GetAttribute("Serial") ~= nil or Game.Best.has(pet) then
        return true
    end
    if (tonumber(pet:GetAttribute("SellValue")) or 0) <= 0 then
        return true
    end
    return self.KeepMutated and (pet:GetAttribute("MutationIds") or "") ~= ""
end

function Modules.Pets:KeepLast(pets)
    local counts = {}
    for _, folder in {LocalPlayer.PetInventory, LocalPlayer.EquippedPets} do
        for _, pet in folder:GetChildren() do
            counts[pet.Value] = (counts[pet.Value] or 0) + 1
        end
    end
    local spare = {}
    for _, pet in pets do
        if counts[pet.Value] > 1 then
            counts[pet.Value] -= 1
            table.insert(spare, pet)
        end
    end
    return spare
end

function Modules.Pets:Spare()
    local spare = {}
    if not Game.Limited or not Game.Favorite or not Game.Best or not self.Rarities then
        return spare
    end
    local weakest = math.huge
    for _, pet in LocalPlayer.EquippedPets:GetChildren() do
        weakest = math.min(weakest, Modules.Data:IncomeOf(pet))
    end
    local _, used, slots = Modules.Data:Weakest()
    local pets = Modules.Data:Spares()
    table.sort(pets, function(first, second)
        return Modules.Data:IncomeOf(first) > Modules.Data:IncomeOf(second)
    end)
    for index, pet in pets do
        local income = Modules.Data:IncomeOf(pet)
        if index <= slots - used then
            weakest = math.min(weakest, income)
        elseif income <= weakest and self.Rarities[pet:GetAttribute("Rarity")] and not self:IsKept(pet) then
            table.insert(spare, 1, pet)
        end
    end
    return self:KeepLast(spare)
end

Modules.Control:AddTask({
    Key = "Sell",
    Name = "Auto Sell",
    Interval = 6,
    Run = function()
        if Modules.Data:IsTeaching() then
            return
        end
        local spare = Modules.Pets:Spare()
        for index = 1, math.min(#spare, PETS.SellBatch) do
            local pet = spare[index]
            task.wait(PETS.SellLowest + math.random() * PETS.SellRandom)
            if Modules.Throw:HidesHud() or not Modules.Control:IsOn("Sell") then
                return 2
            end
            if pet.Parent == LocalPlayer.PetInventory and table.find(Modules.Pets:Spare(), pet) then
                send("PetEquipmentAction", "Sell", pet.Name)
                if not waitUntil(3, function()
                    return pet.Parent == nil
                end) then
                    return PETS.FailSeconds
                end
                Modules.Pets.Sold += 1
            end
        end
        return #spare > PETS.SellBatch and 1 or nil
    end,
})

Modules.Control:AddTask({
    Key = "Pen",
    Name = "Auto Upgrade Pen",
    Interval = 3,
    Run = function()
        local cost = LocalPlayer:GetAttribute("PetCapacityUpgradeCost")
        if type(cost) ~= "number" or cost <= 0 or Modules.Data:IsTeaching() then
            return
        end
        local _, used, slots = Modules.Data:Weakest()
        local cash = Modules.Data:Cash()
        if used < slots or cash < cost then
            return
        end
        if cost > cash * SHOP.PenShare and cost > Modules.Data:Income() / slots * SHOP.PenSeconds then
            return
        end
        pause()
        if Modules.Throw:HidesHud() then
            return
        end
        send("PetEquipmentAction", "Upgrade")
        if waitUntil(4, function()
            return Modules.Data:Number("PetCapacity") > slots
        end) then
            Modules.Upgrades.Bought += 1
            return 2
        end
        return SHOP.FailSeconds
    end,
})

local REWARDS = {
    RetrySeconds = 120,
}

Modules.Rewards.Claimed = 0
Modules.Rewards.Asked = {}

function Modules.Rewards:CanAsk(key)
    if Modules.Data:IsTeaching() or (self.Asked[key] or 0) > os.clock() then
        return false
    end
    self.Asked[key] = os.clock() + REWARDS.RetrySeconds
    return true
end

function Modules.Rewards:Invoke(key, name, ...)
    if not self:CanAsk(key) then
        return false
    end
    pause()
    if Modules.Throw:HidesHud() then
        self.Asked[key] = nil
        return false
    end
    local answer = ask(name, ...)
    if answer.ok == true then
        self.Claimed += 1
        self.Asked[key] = os.clock() + 5
    end
    return true
end

local function now()
    return workspace:GetServerTimeNow()
end

Modules.Control:AddTask({
    Key = "Daily",
    Name = "Auto Claim Daily Reward",
    Interval = 15,
    Run = function()
        if Game.Daily and not Modules.Data:IsTeaching() and Game.Daily.state(Modules.Data:Read("dailyRewards"), now()).ready then
            Modules.Rewards:Invoke("daily", "DailyRewardAction", "Claim")
        end
    end,
})

Modules.Control:AddTask({
    Key = "Playtime",
    Name = "Auto Claim Playtime Rewards",
    Interval = 10,
    Run = function()
        if not Game.Playtime or Modules.Data:IsTeaching() then
            return
        end
        for index, gift in Game.Playtime.state(Modules.Data:All(), now()).gifts do
            if gift.ready and not gift.claimed and Modules.Rewards:Invoke(`playtime{index}`, "PlaytimeAction", "Claim", index) then
                return 2 + math.random() * 2
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Missions",
    Name = "Auto Claim Missions",
    Interval = 8,
    Run = function()
        if not Game.Missions or Modules.Data:IsTeaching() then
            return
        end
        local record = Game.Missions.read(Modules.Data:All())
        if record.period ~= Game.Missions.period(now()) then
            return
        end
        for index in Game.Missions.Track do
            if Game.Missions.claimable(record, index) and Modules.Rewards:Invoke(`mission{index}`, "DailyMissionAction", "Claim", index) then
                return 2 + math.random() * 2
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Index",
    Name = "Auto Claim Index",
    Interval = 10,
    Run = function()
        local claimed = Modules.Data:Read("claimedIndexRewards") or {}
        for species, isFound in Modules.Data:Read("discoveredSpecies") or {} do
            local animal = Game.Content.Animals[species]
            if isFound and not claimed[species] and animal and animal.IndexReward then
                if Modules.Rewards:CanAsk("index") then
                    pause()
                    if Modules.Throw:HidesHud() then
                        Modules.Rewards.Asked.index = nil
                        return
                    end
                    send("IndexAction", "ClaimAll")
                    Modules.Rewards.Claimed += 1
                    Modules.Rewards.Asked.index = os.clock() + 20
                end
                return
            end
        end
    end,
})

Modules.Control:AddTask({
    Key = "Offline",
    Name = "Auto Claim Offline Cash",
    Interval = 5,
    Run = function()
        if (tonumber(Modules.Data:Read("offlineCash")) or 0) > 0 and Modules.Rewards:CanAsk("offline") then
            task.wait(1 + math.random())
            if Modules.Throw:HidesHud() then
                Modules.Rewards.Asked.offline = nil
                return
            end
            send("OfflineCashAction", "Claim")
            Modules.Rewards.Claimed += 1
        end
    end,
})

local CODES = {
    Rejected = {"CodeInvalid", "CodeUsed", "CodeExpired", "CodeUsedUp"},
    List = {},
    WaitSeconds = 4,
}

Modules.Codes.Tried = {}
Modules.Codes.Redeemed = 0

function Modules.Codes:List()
    local codes = table.clone(CODES.List)
    local first = Game.Content.Likes and Game.Content.Likes.FirstCode
    if type(first) == "string" and not table.find(codes, first) then
        table.insert(codes, first)
    end
    local board = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Shops") and workspace.Map.Shops:FindFirstChild("LikesBoard")
    for _, label in board and board:GetDescendants() or {} do
        if label:IsA("TextLabel") and Game.Likes then
            for word in string.gmatch(label.ContentText, "%w+") do
                if Game.Likes.parse(word) and not table.find(codes, word) then
                    table.insert(codes, word)
                end
            end
        end
    end
    return codes
end

Modules.Control:AddTask({
    Key = "Codes",
    Name = "Auto Redeem Codes",
    Interval = 60,
    Run = function()
        if Modules.Data:IsTeaching() then
            return 10
        end
        local redeemed = Modules.Data:Read("codesRedeemed") or {}
        local rejected = Modules.Keeper:Read().codes or {}
        for _, code in Modules.Codes:List() do
            if not Modules.Codes.Tried[code] and not rejected[code] and not redeemed[code] and not table.find(redeemed, code) then
                Modules.Codes.Tried[code] = true
                local answer = ask("RedeemCode", code)
                if answer.kind == "CodeRedeemed" then
                    Modules.Codes.Redeemed += 1
                elseif table.find(CODES.Rejected, answer.kind) then
                    rejected[code] = true
                    Modules.Keeper:Write("codes", rejected)
                end
                return CODES.WaitSeconds + math.random() * 2
            end
        end
    end,
})

local ADS = {
    Screens = {"LuckyDeal", "LuckyCastOffer", "TopOffers", "FlashSaleHud"},
    Parts = {"MoneyBoostOffer", "RainbowOffer", "TrainingBoostOffer", "PackButton", "PackPanel", "PackDim"},
}

Modules.Ads.Scope = Scope.new(Root)

function Modules.Ads:SetHidden(hidden)
    self.Scope:Clean()
    if not hidden then
        return
    end
    local gui = LocalPlayer.PlayerGui
    local function check(instance)
        if instance:IsA("ScreenGui") and table.find(ADS.Screens, instance.Name) then
            self.Scope:Override(instance, "Enabled", false)
        elseif instance:IsA("GuiObject") and table.find(ADS.Parts, instance.Name) then
            self.Scope:Override(instance, "Visible", false)
        end
    end
    self.Scope:Connect(gui.DescendantAdded, function(instance)
        task.defer(function()
            if instance.Parent then
                Modules.Errors:Guard("Remove Ads", check, instance)
            end
        end)
    end)
    for _, instance in gui:GetDescendants() do
        check(instance)
    end
end

local LAG = {
    BackgroundFps = 15,
    Setting = "viewOtherPets",
}

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    if not enabled then
        Modules.Keeper:Restore(LAG.Setting)
        return
    end
    Modules.Keeper:Hold(self.Scope, LAG.Setting, false)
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

function Modules.Stats:Total()
    return Game.Power.xpForLevels(1, Modules.Data:Number("ThrowLevel") - 1) + Modules.Data:Number("ThrowXp")
end

function Modules.Stats:Start()
    Root:Loop("Stats", STATS.Interval, function()
        if not Modules.Train:IsActive() then
            self.Samples = {}
            return
        end
        table.insert(self.Samples, {
            At = os.clock(),
            Total = self:Total(),
        })
        if #self.Samples > STATS.Samples then
            table.remove(self.Samples, 1)
        end
        local first, last = self.Samples[1], self.Samples[#self.Samples]
        if last.At > first.At then
            self.Rate = math.max((last.Total - first.Total) / (last.At - first.At), 0)
            self.RateLevel = Modules.Data:Number("TreadmillLevel")
        end
    end)
end

function Modules.Stats:RangePerSecond()
    return self.Rate and self.RateLevel == Modules.Data:Number("TreadmillLevel") and self.Rate or 0
end

function Modules.Stats:AreaTitle()
    local area = Modules.Data:Area(Modules.Throw:Reach())
    return area and area.DisplayName
end

function Modules.Stats:NextArea()
    for _, goal in Modules.Train:Goals() do
        if goal.Area > Modules.Throw:Reach() then
            return goal.Seconds
        end
    end
    return math.huge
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
    ["Auto Throw"] = "auto farm, knife, aim, catch, animals, hunt",
    ["Use Lucky Throws"] = "luck, lucky cast, clover, rainbow",
    ["Skip Animation"] = "fast, cutscene, film, camera, effects, no animation, instant",
    ["Remove Ads"] = "advertisement, robux, offers, lucky deal, popup",
    ["Auto Train"] = "range, dummy, treadmill, level, xp, afk",
    ["Auto Tap Boost"] = "2x, bubble, double, range",
    ["Auto Equip Best"] = "animals, place, income, pen",
    ["Auto Sell"] = "animals, cash, money, inventory, backpack",
    ["Rarities"] = "common, rare, epic, legendary, mythic, filter",
    ["Keep Mutated"] = "mutation, silver, golden, ruby, rainbow, protect, lock",
    ["Auto Upgrade Dummy"] = "training, range, treadmill, upgrade",
    ["Auto Buy Knives"] = "knife, shop, luck, equip, upgrade",
    ["Auto Upgrade Pen"] = "slot, space, unlock, animals, more, base",
    ["Auto Claim Daily Reward"] = "login, streak, gift, calendar",
    ["Auto Claim Playtime Rewards"] = "gifts, time, reward, free",
    ["Auto Claim Missions"] = "daily, quests, tasks, reward",
    ["Auto Claim Index"] = "collection, animals, reward, collect",
    ["Auto Claim Offline Cash"] = "welcome back, away, money",
    ["Auto Redeem Codes"] = "codes, promo, gift code, boost",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, culling, animals, optimize",
    ["Auto Reconnect"] = "rejoin, auto rejoin, disconnect, kicked, anti afk",
    ["Private Server Link"] = "vip server, ps link, rejoin",
    ["Last Problem"] = "error, bug, report",
    ["Made by"] = "credits, creator, developer, owner, team",
    ["Version"] = "update, changelog",
    ["Copy Discord Invite"] = "support, help, ticket, server, contact",
    ["Copy GitHub Link"] = "source code, open source, repository",
}

waitUntil(GAME_TIMEOUT, function()
    return Script.Destroyed or Modules.Data:IsReady()
end)

local Window = Library:CreateWindow({
    Title = "Silence",
    Description = `Knife For Animals V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "KnifeForAnimals",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/KnifeForAnimals/Languages/{}.json",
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
    Modules.Control.Auto = false
    table.clear(Modules.Control.Switches)
    Modules.Control:Halt()
    Root:Close()
end

Window.OnDestroy = function()
    Script:Destroy()
end

Modules.Protection:StartAntiAfk()
Modules.Throw:Start()
Modules.Train:Start()
Modules.Walk:Start()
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
            Modules.Throw:TakeOver()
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
            Modules.Throw:TakeOver()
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
    local AnimalSection = Tabs.Animals:Section({
        Title = "Animals",
    })
    addSwitch(AnimalSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)

    local SellSection = Tabs.Animals:Section({
        Title = "Sell",
    })
    addSwitch(SellSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    local titles = Modules.Data:RarityTitles()
    Modules.Pets.Rarities = selected(titles)
    SellSection:Dropdown({
        Title = "Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = titles,
        Default = table.clone(titles),
        Multi = true,
        Callback = function(chosen)
            Modules.Pets.Rarities = selected(chosen)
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
    addSwitch(UpgradeSection, "Auto Upgrade Dummy", "Dummy", "dumbbell", COLORS.Blue)
    addSwitch(UpgradeSection, "Auto Buy Knives", "Knife", "swords", COLORS.Orange)
    addSwitch(UpgradeSection, "Auto Upgrade Pen", "Pen", "fence", COLORS.Green)
end

do
    local RewardSection = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(RewardSection, "Auto Claim Daily Reward", "Daily", "calendar-check", COLORS.Blue)
    addSwitch(RewardSection, "Auto Claim Playtime Rewards", "Playtime", "timer", COLORS.Yellow)
    addSwitch(RewardSection, "Auto Claim Missions", "Missions", "scroll-text", COLORS.Orange)
    addSwitch(RewardSection, "Auto Claim Index", "Index", "book-open", COLORS.Purple)
    addSwitch(RewardSection, "Auto Claim Offline Cash", "Offline", "moon", COLORS.Cyan)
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
        {"Animals Caught", "paw-print", COLORS.Yellow},
        {"Animals Sold", "banknote", COLORS.Green},
        {"Upgrades", "trending-up", COLORS.Blue},
        {"Last Animal", "paw-print", COLORS.Yellow},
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
        {"Range", "ruler", COLORS.Blue},
        {"Range per Second", "zap", COLORS.Yellow},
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
        show(labels["Animals Caught"], tostring(Modules.Throw.Caught))
        show(labels["Animals Sold"], tostring(Modules.Pets.Sold))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought + Modules.Shop.Bought))
        show(labels["Last Animal"], Modules.Throw.Last or "None")
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(data:Cash()))
        show(labels["Money per Second"], number(data:Income()))
        show(labels["Range"], tostring(data:Number("ThrowPower")))
        show(labels["Range per Second"], number(Modules.Stats:RangePerSecond()))
        show(labels["Area"], Modules.Stats:AreaTitle() or "None")
        local seconds = Modules.Stats:NextArea()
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
