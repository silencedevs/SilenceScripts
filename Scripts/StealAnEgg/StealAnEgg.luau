local LINKS = {
    Root = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/",
    Discord = "https://discord.gg/9eFf93Kg8D",
    GitHub = "https://github.com/silencedevs/SilenceScripts",
}
local VERSION = "3.0.0"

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
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceStealAnEgg then
    Environment.SilenceStealAnEgg:Destroy()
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
    if Environment.SilenceStealAnEgg == self then
        Environment.SilenceStealAnEgg = nil
    end
end

Environment.SilenceStealAnEgg = Script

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

if _G.SilenceStealAnEggRuntime then
    pcall(_G.SilenceStealAnEggRuntime.Destroy, _G.SilenceStealAnEggRuntime)
end

local Areas = workspace:WaitForChild("World"):WaitForChild("Areas")
local Folders = {
    Guards = Areas:WaitForChild("GuardAreas"),
    Line = Areas:WaitForChild("SeparationLine"),
    Network = Services.ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Networking"),
}

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Control = {},
    Farm = {},
    Eggs = {},
    Pets = {},
    Fuse = {},
    Upgrades = {},
    Training = {},
    Rewards = {},
    Combat = {},
    Visuals = {},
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

function Modules.Character:Release(model)
    if self.Model == model then
        self.Model = nil
        self.Humanoid = nil
        self.Root = nil
    end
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
    clicked = clicked or pcall(function()
        local input = game:GetService("VirtualInputManager")
        input:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
        input:SendKeyEvent(false, Enum.KeyCode.F15, false, game)
    end)
    clicked = clicked or pcall(function()
        mousemoverel(1, 0)
        mousemoverel(-1, 0)
    end)
    if not clicked then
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceStealAnEgg then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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
    Save = loadModule("Shared/Save"),
    Eggs = loadModule("Client/EggState"),
    Plots = loadModule("Client/PlotState"),
    Areas = loadModule("Data/Areas"),
    Assets = loadModule("Data/Assets"),
    Rarities = loadModule("Data/Rarity"),
    Bases = loadModule("Data/Bases"),
    Treadmills = loadModule("Data/Treadmills"),
    Trails = loadModule("Data/Trails"),
    Records = loadModule("Shared/Util/EggRecords"),
    Items = loadModule("Shared/Util/AssetItems"),
    Earnings = loadModule("Shared/Util/AssetEarnings"),
    Slots = loadModule("Shared/Util/AreaEggSlotIdentity"),
    Cycle = loadModule("Shared/Util/AreaEggCycle"),
    Requirement = loadModule("Shared/Modules/GuardAreas/GuardEscapeRequirement"),
    Prediction = loadModule("Shared/Modules/GuardAreas/GuardEscapePrediction"),
    Speed = loadModule("Shared/Util/TreadmillUtil"),
    Fuse = findModule("Shared/Util/FuseKernel"),
    Passes = findModule("Data/Battlepasses"),
    PassState = findModule("Shared/Types/Battlepass"),
    Wall = findModule("Client/AreaEggResetWall"),
}
Game.IsSupported = true
for _, name in {"Save", "Eggs", "Plots", "Areas", "Assets", "Rarities", "Bases", "Treadmills", "Trails", "Records", "Items", "Earnings", "Slots", "Cycle", "Requirement", "Prediction", "Speed"} do
    Game.IsSupported = Game.IsSupported and Game[name] ~= nil
end

local LAG = {
    Owner = "Smart Anti Lag",
    HideDistance = 250,
    ShowDistance = 220,
    LargestDetail = 60,
    DetailsPerStep = 250,
    StepSeconds = 0.05,
    JumpDistance = 100,
    JumpSeconds = 0.5,
    LightingEffects = {
        BloomEffect = true,
        BlurEffect = true,
        Clouds = true,
        ColorCorrectionEffect = true,
        DepthOfFieldEffect = true,
        SunRaysEffect = true,
    },
    Water = {
        WaterReflectance = 0,
        WaterWaveSize = 0,
        WaterWaveSpeed = 0,
    },
}

Modules.AntiLag.Scope = Scope.new(Root)

function Modules.AntiLag:LowerGraphics()
    local rendering = select(2, pcall(function()
        return settings().Rendering
    end))
    pcall(function()
        local quality = rendering.QualityLevel
        rendering.QualityLevel = Enum.QualityLevel.Level01
        self.Scope:Add(function()
            rendering.QualityLevel = quality
        end)
    end)
    for property, value in LAG.Water do
        self.Scope:Override(workspace.Terrain, property, value)
    end
    for _, place in {Services.Lighting, workspace.Terrain} do
        local function simplify(instance)
            if LAG.LightingEffects[instance.ClassName] then
                self.Scope:Override(instance, "Enabled", false)
            elseif instance:IsA("Sky") then
                self.Scope:Override(instance, "CelestialBodiesShown", false)
                self.Scope:Override(instance, "StarCount", 0)
            end
        end
        self.Scope:Connect(place.DescendantAdded, simplify)
        for _, instance in place:GetDescendants() do
            simplify(instance)
        end
    end
end

function Modules.AntiLag:PartOf(instance)
    if instance:IsA("BasePart") then
        return instance
    end
    local holder = instance:IsA("BillboardGui") and instance.Adornee or instance.Parent
    return holder and holder:IsA("BasePart") and holder or nil
end

function Modules.AntiLag:IsDetail(instance)
    if instance:IsA("BasePart") then
        if instance.ClassName == "Terrain" or instance.Size.Magnitude > LAG.LargestDetail then
            return false
        end
    elseif instance:IsA("BillboardGui") and instance.AlwaysOnTop then
        return false
    elseif not instance:IsA("Decal") and not instance:IsA("SurfaceGui") and not instance:IsA("BillboardGui") then
        return false
    end
    local model = instance.Parent
    while model and model ~= workspace do
        if model:FindFirstChildOfClass("Humanoid") then
            return false
        end
        model = model.Parent
    end
    return model ~= nil
end

function Modules.AntiLag:SetDetailHidden(instance, hidden)
    local property, visible, invisible = "LocalTransparencyModifier", 0, 1
    if instance:IsA("LayerCollector") then
        property, visible, invisible = "Enabled", true, false
    end
    local before, after = visible, invisible
    if not hidden then
        before, after = invisible, visible
    end
    if instance[property] ~= before then
        return false
    end
    instance[property] = after
    return true
end

function Modules.AntiLag:CheckDetail(instance, eye)
    local isHidden = self.Hidden[instance] == true
    local part = instance:IsDescendantOf(workspace) and self:PartOf(instance)
    local shouldHide = false
    if part then
        local distance = (part.Position - eye).Magnitude - part.Size.Magnitude / 2
        shouldHide = distance > (isHidden and LAG.ShowDistance or LAG.HideDistance)
    end
    if shouldHide ~= isHidden then
        local hasChanged = self:SetDetailHidden(instance, shouldHide)
        self.Hidden[instance] = shouldHide and hasChanged or nil
    end
    return part ~= nil and part ~= false
end

function Modules.AntiLag:HideFarDetails()
    local details = {}
    local known = {}
    self.Hidden = {}
    local function add(instance)
        if not known[instance] and self:IsDetail(instance) then
            known[instance] = true
            table.insert(details, instance)
        end
    end
    self.Scope:Add(function()
        for instance in self.Hidden do
            self:SetDetailHidden(instance, false)
        end
        self.Hidden = {}
    end)
    self.Scope:Connect(workspace.DescendantAdded, add)
    self.Scope:Spawn(function()
        for index, instance in workspace:GetDescendants() do
            add(instance)
            if index % SCAN_PER_FRAME == 0 then
                task.wait()
            end
        end
    end)
    local index = 0
    local lastEye = Vector3.zero
    local jumpedAt = 0
    self.Scope:Loop("Far Details", LAG.StepSeconds, function()
        local eye = workspace.CurrentCamera.CFrame.Position
        if (eye - lastEye).Magnitude > LAG.JumpDistance and os.clock() - jumpedAt > LAG.JumpSeconds then
            lastEye = eye
            jumpedAt = os.clock()
            for instance in table.clone(self.Hidden) do
                self:CheckDetail(instance, eye)
            end
        end
        for _ = 1, math.min(LAG.DetailsPerStep, #details) do
            index = index % #details + 1
            local instance = details[index]
            if not self:CheckDetail(instance, eye) then
                known[instance] = nil
                details[index] = details[#details]
                details[#details] = nil
                if #details == 0 then
                    return
                end
            end
        end
    end)
end

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    Modules.Display:SetEffectsHidden(LAG.Owner, enabled)
    if enabled then
        self:LowerGraphics()
        self:HideFarDetails()
    end
end

local PET_CACHE_SECONDS = 1

local function ask(path, ...)
    local remote = assert(Folders.Network:FindFirstChild("RF/" .. path), `{path} is missing`)
    return remote:InvokeServer(...)
end

local function send(path, ...)
    local remote = assert(Folders.Network:FindFirstChild("RE/" .. path), `{path} is missing`)
    remote:FireServer(...)
end

local function pause()
    task.wait(0.15 + math.random() * 0.25)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

function Modules.Data:Save()
    return Game.Save.Peek() or {}
end

function Modules.Data:Number(name)
    local value = self:Save()[name]
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:Rarity(category)
    local config = Game.Assets.Directory[category]
    return config and config.Rarity._id or "Common", config and config.Rarity.Rank or 0
end

function Modules.Data:RarityTitles()
    local titles = {}
    for category in Game.Assets.Directory do
        local rarity = self:Rarity(category)
        if Game.Rarities.Rarities[rarity] and not table.find(titles, rarity) then
            table.insert(titles, rarity)
        end
    end
    table.sort(titles, function(a, b)
        return Game.Rarities.Rarities[a].Rank < Game.Rarities.Rarities[b].Rank
    end)
    return titles
end

function Modules.Data:Name(category)
    local config = Game.Assets.Directory[category]
    return config and config.DisplayName or category
end

function Modules.Data:Capacity()
    return Game.Bases.GetAssetEquipCapacity(self:Number("BaseUpgradeLevel"))
end

function Modules.Data:Pets()
    if self.PetList and os.clock() - self.PetsAt < PET_CACHE_SECONDS then
        return self.PetList
    end
    local save = self:Save()
    local equipped = {}
    for _, uid in save.EquippedAssets or {} do
        equipped[uid] = true
    end
    local pets = {}
    for uid, item in save.Inventory or {} do
        local success, rate = pcall(Game.Earnings.RatePerSecond, item)
        local rarity, rank = self:Rarity(item.Category)
        table.insert(pets, {
            Uid = uid,
            Item = item,
            Rate = success and rate or 0,
            Rarity = rarity,
            Rank = rank,
            Equipped = equipped[uid] == true,
        })
    end
    table.sort(pets, function(a, b)
        if a.Rate ~= b.Rate then
            return a.Rate > b.Rate
        end
        return a.Uid < b.Uid
    end)
    self.PetList = pets
    self.PetsAt = os.clock()
    return pets
end

function Modules.Data:Income()
    local income = 0
    for _, pet in self:Pets() do
        income += pet.Equipped and pet.Rate or 0
    end
    return income
end

function Modules.Data:EggRate(record)
    local success, rate = pcall(function()
        return Game.Earnings.RatePerSecond(Game.Records.ToAssetItemData(record))
    end)
    return success and rate or 0
end

function Modules.Data:OwnEggs()
    return Game.Eggs.ReadOwnerEggs(LocalPlayer.UserId) or {}
end

function Modules.Data:IsCarrying()
    return Game.Eggs.ReadCarryState().IsCarrying == true
end

function Modules.Character:IsStunned()
    return self.Humanoid.PlatformStand or self.Humanoid:GetState() == Enum.HumanoidStateType.Physics
end

local WALK = {
    Radius = 2.5,
    Height = 5,
    Spacing = 8,
    Touch = 2,
    TouchSeconds = 0.06,
    StuckSeconds = 0.8,
    Attempts = 10,
    FarStep = 1000,
    NearStep = 150,
    SideStep = 8,
    StraightDot = 0.995,
}

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk.Simplify(points)
    local corners = {points[1]}
    for index = 2, #points - 1 do
        local point = points[index]
        local before = flat(point.Position - corners[#corners].Position)
        local after = flat(points[index + 1].Position - point.Position)
        local isStraight = before.Magnitude > 0 and after.Magnitude > 0 and before.Unit:Dot(after.Unit) > WALK.StraightDot
        local isSpecial = point.Action == Enum.PathWaypointAction.Jump or points[index + 1].Action == Enum.PathWaypointAction.Jump
        if not isStraight or isSpecial then
            table.insert(corners, point)
        end
    end
    if #points > 1 then
        table.insert(corners, points[#points])
    end
    return corners
end

function Modules.Walk:Compute(goal, canJump)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = canJump,
        WaypointSpacing = WALK.Spacing,
    })
    local success = pcall(path.ComputeAsync, path, Modules.Character.Root.Position, goal)
    return success and path.Status == Enum.PathStatus.Success and self.Simplify(path:GetWaypoints()) or nil
end

function Modules.Walk:FindPath(goal, reach)
    local away = flat(Modules.Character.Root.Position - goal)
    if away.Magnitude > WALK.FarStep then
        return self:Compute(goal + away.Unit * (away.Magnitude - WALK.FarStep), false)
            or self:Compute(goal + away.Unit * (away.Magnitude - WALK.NearStep), true)
    end
    local front = away.Magnitude > 0 and away.Unit * reach * 0.7 or Vector3.zero
    local side = Vector3.new(-front.Z, 0, front.X)
    for _, offset in {front, Vector3.zero, side, -side, -front} do
        local points = self:Compute(goal + offset, false)
        if points then
            return points
        end
    end
    return self:Compute(goal, true)
end

function Modules.Walk:Follow(points, goal, reach, isCancelled)
    local character = Modules.Character
    for index = math.min(2, #points), #points do
        local point = points[index]
        local closest, movedAt = math.huge, os.clock()
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while true do
            if isCancelled and isCancelled() or not character:IsAlive() then
                return "Cancelled"
            end
            local touch = index == #points and 1 or WALK.Touch
            touch = math.max(touch, character.Humanoid.WalkSpeed * WALK.TouchSeconds)
            local distance = self:Distance(point.Position)
            if distance <= touch or self:Distance(goal) <= reach then
                break
            end
            if distance < closest - 0.3 or character:IsStunned() then
                closest, movedAt = math.min(distance, closest), os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return "Stuck"
            end
            character.Humanoid:MoveTo(point.Position)
            task.wait()
        end
    end
    return "Done"
end

function Modules.Walk:StepAside(attempt)
    local character = Modules.Character
    local angle = math.random() * math.pi * 2
    local goal = character.Root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep
    character.Humanoid.Sit = false
    if attempt % 2 == 0 then
        character.Humanoid.Jump = true
    end
    character.Humanoid:MoveTo(goal)
    task.wait(0.4)
end

function Modules.Walk:To(goal, reach, isCancelled)
    local failures = 0
    if Modules.Character:IsAlive() and self:Distance(goal) > reach then
        Modules.Training:Leave()
    end
    while Modules.Character:IsAlive() and self:Distance(goal) > reach do
        local before = self:Distance(goal)
        local points = self:FindPath(goal, reach)
        local result = points and self:Follow(points, goal, reach, isCancelled) or "Stuck"
        if result == "Cancelled" then
            self:Stop()
            return false
        end
        if not Modules.Character:IsAlive() then
            return false
        end
        local distance = self:Distance(goal)
        if result == "Done" and distance <= reach + 2 then
            break
        end
        if before - distance < 10 then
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

function Modules.Walk:Depth(position)
    return Folders.Line.CFrame.LookVector:Dot(position - Folders.Line.Position)
end

function Modules.Walk:InArena()
    return self:Depth(Modules.Character.Root.Position) > 0
end

function Modules.Walk:Plot()
    return Game.Plots.ResolvePlot()
end

function Modules.Walk:IsHome()
    return Game.Plots.ContainsLocalPoint(Modules.Character.Root.Position)
end

function Modules.Walk:Exit()
    local line = Folders.Line
    local position = Modules.Character.Root.Position
    return position - line.CFrame.LookVector * (self:Depth(position) + 6)
end

local CONTROL = {
    HangSeconds = 300,
    RetrySeconds = 4,
}

Modules.Control.Jobs = {}
Modules.Control.Switches = {}
Modules.Control.Session = Scope.new(Root)
Modules.Control.StartedAt = os.clock()

function Modules.Control:Add(job)
    job.RetryAt = 0
    table.insert(self.Jobs, job)
    return job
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

function Modules.Control:Halt()
    if self.Current then
        self.Current = nil
        self.Session:Clean()
        Modules.Walk:Stop()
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

function Modules.Control:Describe()
    if self.Shown then
        local detail = self.Shown.Detail and self.Shown:Detail()
        return detail and `{self.Shown.Name}  ·  {detail}` or self.Shown.Name
    end
    for _, job in self.Jobs do
        if self:IsOn(job.Key) then
            return "Waiting"
        end
    end
    return "Nothing"
end

local FARM = {
    Best = "Best",
    Reach = 6,
    TripSeconds = 4,
    SpareSeconds = 6,
    SpeedShare = 0.88,
    FailShare = 0.9,
    SecureSeconds = 5,
    BlockSeconds = 60,
    PickSeconds = 0.5,
    TeamSeconds = 1200,
    IndexSeconds = 180,
    TrainShare = 0.5,
    LaneDistance = 1000,
}

Modules.Farm.Area = FARM.Best
Modules.Farm.Rarities = {}
Modules.Farm.MutatedOnly = false
Modules.Farm.Blocked = {}
Modules.Farm.Shares = {}
Modules.Farm.Stolen = 0
Modules.Farm.PickedAt = 0

function Modules.Farm:Areas()
    local areas = {}
    for _, model in Folders.Guards:GetChildren() do
        local config = Game.Areas.Directory[model.Name]
        local bounds = model:FindFirstChild("Bounds")
        local isHidden = model:GetAttribute("ZoneHidden") == true
        if config and bounds and not isHidden and math.abs(bounds.Position.Z - Folders.Line.Position.Z) < FARM.LaneDistance then
            table.insert(areas, {
                Id = model.Name,
                Title = config.DisplayName or model.Name,
                Order = Game.Areas.GetProgressionOrder(config),
                Model = model,
            })
        end
    end
    table.sort(areas, function(a, b)
        return a.Order < b.Order
    end)
    return areas
end

function Modules.Farm:AreaTitles()
    local titles = {FARM.Best}
    for _, area in self:Areas() do
        table.insert(titles, area.Title)
    end
    return titles
end

function Modules.Farm:CanEscape(area, position)
    local guard = area.Model:FindFirstChild("Guard")
    if not guard then
        return false
    end
    local state = guard:GetAttribute("GuardState")
    if state ~= nil and state ~= "Sleeping" then
        return false
    end
    local path = Game.Requirement.BuildPathParameters(area.Model, guard:GetPivot().Position, Folders.Line)
    local bounds = area.Model.Bounds
    local success, distance = pcall(Game.Prediction.ResolveExitDistance, bounds.CFrame, bounds.Size, position, path.ExitDirection)
    if success then
        path.PlayerStartPosition = position
        path.ExitDistance = distance
    end
    path.PlayerWalkSpeed = Modules.Character.Humanoid.WalkSpeed * (self.Shares[area.Id] or FARM.SpeedShare)
    return Game.Prediction.Resolve(path).Outcome ~= "Caught"
end

function Modules.Farm:TimeLeft()
    local now = workspace:GetServerTimeNow()
    if Game.Cycle.IsNightPhase(now) or Game.Wall and Game.Wall.IsSealed() then
        return 0
    end
    return Game.Cycle.SecondsUntilReset(now) - Game.Cycle.NightLengthSeconds()
end

function Modules.Farm:IsWanted(record)
    local rarity = Modules.Data:Rarity(record.AssetCategory)
    if next(self.Rarities) and not self.Rarities[rarity] then
        return false
    end
    return not self.MutatedOnly or #(record.Mutations or {}) > 0
end

function Modules.Farm:WeakestRate()
    local rates = {}
    for _, pet in Modules.Data:Pets() do
        table.insert(rates, pet.Rate)
    end
    for _, egg in Modules.Data:OwnEggs() do
        table.insert(rates, Modules.Data:EggRate(egg))
    end
    table.sort(rates, function(a, b)
        return a > b
    end)
    return rates[Modules.Data:Capacity()] or 0
end

function Modules.Farm:Known()
    local known = {}
    for category, isFound in Modules.Data:Save().Index or {} do
        known[category] = isFound == true or nil
    end
    for _, egg in Modules.Data:OwnEggs() do
        known[egg.AssetCategory] = true
    end
    return known
end

function Modules.Farm:Value(record, weakest, known)
    local rate = Modules.Data:EggRate(record)
    local value = rate * 100 + math.max(rate - weakest, 0) * FARM.TeamSeconds
    if not known[record.AssetCategory] then
        value += math.max(rate, Modules.Data:Income() * 0.1) * FARM.IndexSeconds
    end
    return value
end

function Modules.Farm:Choose()
    local timeLeft = self:TimeLeft()
    if timeLeft <= 0 then
        return nil
    end
    local areas = {}
    for _, area in self:Areas() do
        if self.Area == FARM.Best or self.Area == area.Title then
            areas[area.Id] = area
        end
    end
    local speed = Modules.Character.Humanoid.WalkSpeed
    local weakest = self:WeakestRate()
    local known = self:Known()
    local best, bestScore
    for _, record in Game.Eggs.ReadFieldEggs().Records do
        local area = areas[record.AreaId]
        local isFree = record.State == "Slot" or record.State == "Dropped"
        if area and isFree and os.clock() >= (self.Blocked[record.Uid] or 0) and self:IsWanted(record) then
            local position = record.BottomCFrame.Position
            local trip = (Modules.Walk:Distance(position) + Modules.Walk:Depth(position)) / speed + FARM.TripSeconds
            local score = self:Value(record, weakest, known) / trip
            if trip + FARM.SpareSeconds < timeLeft and (not best or score > bestScore) and self:CanEscape(area, position) then
                best, bestScore = {
                    Uid = record.Uid,
                    Area = area,
                    Record = record,
                    Position = position,
                }, score
            end
        end
    end
    if best and Modules.Control:IsOn("Train") and Modules.Training:CanRun() and bestScore < Modules.Data:Income() * FARM.TrainShare then
        return nil
    end
    return best
end

function Modules.Farm:Target()
    if os.clock() - self.PickedAt > FARM.PickSeconds then
        self.PickedAt = os.clock()
        self.Goal = self:Choose()
    end
    return self.Goal
end

function Modules.Farm:IsFree(uid)
    local record = Game.Eggs.ReadFieldEgg(uid)
    return record ~= nil and (record.State == "Slot" or record.State == "Dropped")
end

function Modules.Farm:PickUp(target)
    local isQuick = workspace:GetAttribute("FastEggPickupTime")
    Modules.Character.Humanoid:UnequipTools()
    task.wait((isQuick and 0.25 or 1.2) + math.random() * 0.15)
    if not Modules.Character:IsAlive() or not self:IsFree(target.Uid) then
        return false
    end
    local record = target.Record
    local isPersonal = string.find(record.Uid, "FirstAreaEgg_", 1, true) == 1
    local slot = isPersonal and Game.Slots.SlotKey(record.AreaId, record.NestId) or nil
    return Game.Eggs.CarryFieldEgg(record.Uid, slot) == true
end

function Modules.Farm:Deliver(uid)
    Modules.Walk:To(Modules.Walk:Exit(), 3, function()
        return not Modules.Data:IsCarrying()
    end)
    return waitUntil(FARM.SecureSeconds, function()
        return not Modules.Data:IsCarrying() and (not uid or Modules.Data:OwnEggs()[uid] ~= nil)
    end)
end

function Modules.Farm:Steal(target)
    local function isGone()
        return not self:IsFree(target.Uid) or self:TimeLeft() <= 0
    end
    self.Blocked[target.Uid] = os.clock() + FARM.BlockSeconds
    self.PickedAt = 0
    if not Modules.Walk:To(target.Position, FARM.Reach, isGone) then
        return false
    end
    if not self:CanEscape(target.Area, target.Position) or not self:PickUp(target) then
        return false
    end
    local before = {}
    for uid in Modules.Data:OwnEggs() do
        before[uid] = true
    end
    waitUntil(1, function()
        return Modules.Data:IsCarrying()
    end)
    self:Deliver()
    for uid in Modules.Data:OwnEggs() do
        if not before[uid] then
            self.Stolen += 1
            return true
        end
    end
    self.Shares[target.Area.Id] = (self.Shares[target.Area.Id] or FARM.SpeedShare) * FARM.FailShare
    return false
end

Modules.Control:Add({
    Name = "Carrying Egg",
    Key = "Steal",
    Ready = function()
        return Modules.Data:IsCarrying()
    end,
    Run = function()
        return Modules.Farm:Deliver()
    end,
})

local EGGS = {
    Reach = 7,
    Spacing = 5,
    Margin = 4,
    MaxPlaced = 30,
    HatchSeconds = 1.2,
    Tries = 6,
}

Modules.Eggs.Hatched = 0
Modules.Eggs.Skipped = {}

function Modules.Eggs:Position(record)
    local plot = Modules.Walk:Plot()
    local placement = record.Placement
    local offset = placement and placement.LocalCFrame
    if type(offset) == "table" and offset.components then
        offset = CFrame.new(table.unpack(offset.components))
    end
    return plot and typeof(offset) == "CFrame" and plot.CenterPoint.CFrame:ToWorldSpace(offset).Position or nil
end

function Modules.Eggs:Ready()
    local best, bestDistance
    for uid, record in Modules.Data:OwnEggs() do
        local position = record.Placement and not record.Locked and os.clock() >= (self.Skipped[uid] or 0) and self:Position(record)
        if position and Game.Eggs.IsReadyToHatch(uid) then
            local distance = Modules.Walk:Distance(position)
            if not best or distance < bestDistance then
                best, bestDistance = {
                    Uid = uid,
                    Position = position,
                }, distance
            end
        end
    end
    return best
end

function Modules.Eggs:Unplaced()
    local best, bestRate
    local placed = 0
    for uid, record in Modules.Data:OwnEggs() do
        if record.Placement then
            placed += 1
        elseif os.clock() >= (self.Skipped[uid] or 0) then
            local rate = Modules.Data:EggRate(record)
            if not best or rate > bestRate then
                best, bestRate = uid, rate
            end
        end
    end
    return placed < EGGS.MaxPlaced and best or nil
end

function Modules.Eggs:Spots()
    local plot = Modules.Walk:Plot()
    if not plot then
        return {}
    end
    local taken = {}
    for _, record in Modules.Data:OwnEggs() do
        local position = record.Placement and self:Position(record)
        if position then
            table.insert(taken, position)
        end
    end
    local area = plot.PetArea
    local size = area.Size / 2 - Vector3.new(EGGS.Margin, 0, EGGS.Margin)
    local spots = {}
    for x = -size.X, size.X, EGGS.Spacing do
        for z = -size.Z, size.Z, EGGS.Spacing do
            local point = area.CFrame:PointToWorldSpace(Vector3.new(x, area.Size.Y / 2, z))
            local isFree = true
            for _, position in taken do
                isFree = isFree and flat(position - point).Magnitude >= EGGS.Spacing - 0.5
            end
            if isFree then
                table.insert(spots, point)
            end
        end
    end
    table.sort(spots, function(a, b)
        return Modules.Walk:Distance(a) < Modules.Walk:Distance(b)
    end)
    return spots
end

function Modules.Eggs:Place(uid)
    local plot = Modules.Walk:Plot()
    for rejected = 0, EGGS.Tries - 1 do
        local spot = self:Spots()[rejected * 2 + 1]
        if not spot or not Modules.Walk:To(spot, EGGS.Reach) then
            break
        end
        pcall(Game.Eggs.WearEggTool, uid)
        pause()
        local facing = CFrame.new(spot) * plot.CenterPoint.CFrame.Rotation
        if Game.Eggs.PlantEgg(uid, plot.CenterPoint.CFrame:ToObjectSpace(facing), rejected) == true then
            return true
        end
    end
    self.Skipped[uid] = os.clock() + FARM.BlockSeconds
    return false
end

function Modules.Eggs:Hatch(egg)
    if not Modules.Walk:To(egg.Position, EGGS.Reach) then
        return false
    end
    pause()
    local isOpening, message = Game.Eggs.BeginHatch(egg.Uid)
    if isOpening then
        task.wait(EGGS.HatchSeconds)
        isOpening, message = Game.Eggs.FinishHatch(egg.Uid)
    end
    if not isOpening then
        self.Skipped[egg.Uid] = os.clock() + FARM.BlockSeconds
        Modules.Errors:Report("Auto Hatch", message or "The egg did not open")
        return false
    end
    self.Hatched += 1
    Modules.Data.PetList = nil
    return true
end

Modules.Control:Add({
    Name = "Auto Hatch",
    Key = "Hatch",
    Ready = function()
        return not Modules.Data:IsCarrying() and Modules.Eggs:Ready() ~= nil
    end,
    Run = function()
        local egg = Modules.Eggs:Ready()
        return egg ~= nil and Modules.Eggs:Hatch(egg)
    end,
})
Modules.Control:Add({
    Name = "Auto Place",
    Key = "Place",
    Ready = function()
        return not Modules.Data:IsCarrying() and Modules.Eggs:Unplaced() ~= nil
    end,
    Run = function()
        local uid = Modules.Eggs:Unplaced()
        return uid ~= nil and Modules.Eggs:Place(uid)
    end,
})

local PETS = {
    SellRarities = 3,
    EquipSeconds = 8,
    SellSeconds = 10,
    Batch = 50,
    GiantScale = 3,
    FuseSpares = 30,
}

Modules.Pets.Selected = {}
Modules.Pets.KeepMutated = true
Modules.Pets.KeepGiant = true
Modules.Pets.EquippedAt = -math.huge
Modules.Pets.SoldAt = -math.huge

function Modules.Pets:EquipBest()
    if os.clock() - self.EquippedAt < PETS.EquipSeconds then
        return
    end
    local pets = Modules.Data:Pets()
    local weakest, strongest = math.huge, 0
    local equipped = 0
    for _, pet in pets do
        if pet.Equipped then
            equipped += 1
            weakest = math.min(weakest, pet.Rate)
        elseif not pet.Item.InFuse then
            strongest = math.max(strongest, pet.Rate)
        end
    end
    local hasRoom = equipped < Modules.Data:Capacity() and strongest > 0
    if hasRoom or strongest > weakest then
        self.EquippedAt = os.clock()
        pause()
        ask("Haul/WearBest")
        Modules.Data.PetList = nil
    end
end

function Modules.Pets:Spares()
    local spares = {}
    for index, pet in Modules.Data:Pets() do
        local item = pet.Item
        if index > Modules.Data:Capacity() and not pet.Equipped and not item.IsFavorite and not item.InFuse then
            table.insert(spares, pet)
        end
    end
    return spares
end

function Modules.Pets:Sell()
    if os.clock() - self.SoldAt < PETS.SellSeconds or Modules.Walk:InArena() then
        return
    end
    local spares = self:Spares()
    local keep = Modules.Control:IsOn("Fuse") and PETS.FuseSpares or 0
    local uids = {}
    for index = #spares, keep + 1, -1 do
        local pet = spares[index]
        local isKept = self.KeepMutated and #(pet.Item.Mutations or {}) > 0
        isKept = isKept or self.KeepGiant and (pet.Item.Scale or 1) >= PETS.GiantScale
        if self.Selected[pet.Rarity] and not isKept and #uids < PETS.Batch then
            table.insert(uids, pet.Uid)
        end
    end
    if #uids > 0 then
        self.SoldAt = os.clock()
        pause()
        send("PetSatchel/SellSelection", {
            Assets = uids,
            Eggs = {},
        })
        Modules.Data.PetList = nil
    end
end

local FUSE = {
    Inputs = 3,
    Reach = 9,
    MoneyShare = 0.5,
    RevealSeconds = 5,
}

function Modules.Fuse:Machine()
    local machines = workspace.World:FindFirstChild("Machines")
    return machines and machines:FindFirstChild("FuseMachine")
end

function Modules.Fuse:Group()
    local groups = {}
    for _, pet in Modules.Pets:Spares() do
        local category = pet.Item.Category
        local config = Game.Assets.Directory[category]
        if config and not config.CannotFuse then
            groups[category] = groups[category] or {}
            table.insert(groups[category], pet)
        end
    end
    local best, bestRate
    for _, group in groups do
        if #group >= FUSE.Inputs then
            local pets = {group[1], group[2], group[3]}
            local items = {pets[1].Item, pets[2].Item, pets[3].Item}
            local success, price = pcall(Game.Fuse.PriceFor, items)
            if success and price <= Modules.Data:Number("Money") * FUSE.MoneyShare and (not best or pets[1].Rate > bestRate) then
                best, bestRate = pets, pets[1].Rate
            end
        end
    end
    return best
end

function Modules.Fuse:IsReady()
    if not Game.Fuse or not self:Machine() then
        return false
    end
    local save = Modules.Data:Save()
    return save.FusionEggReward and true or not save.FusionLocked and self:Group() ~= nil
end

function Modules.Fuse:Run()
    if not Modules.Walk:To(self:Machine():GetPivot().Position, FUSE.Reach) then
        return false
    end
    pause()
    local save = Modules.Data:Save()
    if not save.FusionEggReward then
        if not save.FusionInfoAcknowledged then
            ask("Fusery/ConfirmBriefing")
        end
        for _, uid in save.FusionSlots or {} do
            ask("Fusery/EjectPet", uid)
        end
        local pets = self:Group()
        if not pets then
            return false
        end
        for _, pet in pets do
            local isLoaded, message = ask("Fusery/LoadPet", pet.Uid, false)
            assert(isLoaded, message or "The pet was not accepted")
            pause()
        end
        local isStarted, message = ask("Fusery/BeginFuse")
        assert(isStarted, message or "The fuse did not start")
        task.wait(FUSE.RevealSeconds)
    end
    Modules.Data.PetList = nil
    return ask("Fusery/FinishReveal") == true
end

Modules.Control:Add({
    Name = "Auto Fuse",
    Key = "Fuse",
    Ready = function()
        return not Modules.Data:IsCarrying() and Modules.Fuse:IsReady()
    end,
    Run = function()
        return Modules.Fuse:Run()
    end,
})
Modules.Control:Add({
    Name = "Auto Steal",
    Key = "Steal",
    Ready = function()
        return not Modules.Data:IsCarrying() and Modules.Farm:Target() ~= nil
    end,
    Run = function()
        local target = Modules.Farm.Goal
        return target ~= nil and Modules.Farm:Steal(target)
    end,
    Detail = function()
        local target = Modules.Farm.Goal
        return target and Modules.Data:Name(target.Record.AssetCategory)
    end,
})

local UPGRADES = {
    Titles = {"Treadmill", "Pen", "Trail"},
    Interval = 2,
    RetrySeconds = 10,
}

Modules.Upgrades.Selected = {}
Modules.Upgrades.Bought = 0
Modules.Upgrades.NextAt = 0

Modules.Upgrades.Offers = {
    Treadmill = function()
        local config = Game.Treadmills.GetByUpgradeLevel(Modules.Data:Number("TreadmillUpgradeLevel") + 1)
        if not config or config.DisplayInShop == false or Modules.Data:Number("BaseUpgradeLevel") < 1 then
            return nil
        end
        return config.Price, function()
            ask("Treadmill/AskTierRaise", config._id)
        end
    end,
    Pen = function()
        local level = Modules.Data:Number("BaseUpgradeLevel") + 1
        if level > Game.Bases.GetMaxBaseLevel() then
            return nil
        end
        return Game.Bases.GetCost(LocalPlayer, level), function()
            send("Homestead/AskBaseTierRaise")
        end
    end,
    Trail = function()
        local save = Modules.Data:Save()
        local owned = save.TrailInventory or {}
        local best = 0
        for id, trail in Game.Trails.Directory do
            best = owned[id] and math.max(best, trail.SpeedMultiplier) or best
        end
        local offer
        for _, trail in Game.Trails.Directory do
            local isBetter = trail.DisplayInShop ~= false and trail.Price and trail.SpeedMultiplier > best
            local isPaid = isBetter and trail.Price <= Modules.Data:Number("Money")
            if isPaid and (not offer or trail.SpeedMultiplier > offer.SpeedMultiplier) then
                offer = trail
            end
        end
        if not offer then
            return nil
        end
        return offer.Price, function()
            if ask("Trailwear/AskPurchase", offer._id) then
                pause()
                ask("Trailwear/AskChoose", offer._id)
            end
        end
    end,
}

function Modules.Upgrades:WearTrail()
    local save = Modules.Data:Save()
    local best
    for id, trail in Game.Trails.Directory do
        if (save.TrailInventory or {})[id] and (not best or trail.SpeedMultiplier > best.SpeedMultiplier) then
            best = trail
        end
    end
    if best and save.EquippedTrail ~= best._id then
        ask("Trailwear/AskChoose", best._id)
    end
end

function Modules.Upgrades:Level()
    local save = Modules.Data:Save()
    local trails = 0
    for _ in save.TrailInventory or {} do
        trails += 1
    end
    return Modules.Data:Number("BaseUpgradeLevel") + Modules.Data:Number("TreadmillUpgradeLevel") + trails
end

function Modules.Upgrades:Step()
    if os.clock() < self.NextAt or not Modules.Character:IsAlive() or Modules.Walk:InArena() then
        return
    end
    local bestPrice, bestBuy
    for _, title in UPGRADES.Titles do
        if self.Selected[title] then
            local price, buy = self.Offers[title]()
            if price and price <= Modules.Data:Number("Money") and (not bestPrice or price < bestPrice) then
                bestPrice, bestBuy = price, buy
            end
        end
    end
    if bestBuy then
        pause()
        local level = self:Level()
        bestBuy()
        local isBought = waitUntil(3, function()
            return self:Level() > level
        end)
        if isBought then
            self.Bought += 1
        else
            self.NextAt = os.clock() + UPGRADES.RetrySeconds
        end
    elseif self.Selected.Trail then
        self:WearTrail()
    end
end

local TRAINING = {
    Reach = 1.5,
    MountSeconds = 4,
    LeaveSeconds = 3,
    RateSeconds = 30,
}

Modules.Training.Gains = {}

function Modules.Training:CanRun()
    local plot = Modules.Walk:Plot()
    return Modules.Data:Number("BaseUpgradeLevel") >= 1 and plot ~= nil and plot.PlotFolder:FindFirstChild("TreadmillBottom") ~= nil
end

function Modules.Training:IsActive()
    return #Services.CollectionService:GetTagged("ActiveTreadmill") > 0
end

function Modules.Training:Leave()
    if not self:IsActive() then
        return
    end
    ask("Treadmill/AskDoff")
    waitUntil(TRAINING.LeaveSeconds, function()
        return not self:IsActive() and not Modules.Character.Root.Anchored
    end)
end

function Modules.Training:Mount()
    local belt = Modules.Walk:Plot().PlotFolder:FindFirstChild("TreadmillBottom")
    if not belt or not Modules.Walk:To(belt.Position, TRAINING.Reach) then
        return false
    end
    return waitUntil(TRAINING.MountSeconds, function()
        return self:IsActive()
    end)
end

function Modules.Training:Run(job)
    while self:IsActive() or self:Mount() do
        task.wait(0.5)
        if Modules.Control:Pick() ~= job then
            return true
        end
    end
    return false
end

function Modules.Training:Start()
    local gained = Folders.Network:FindFirstChild("RE/Treadmill/SpeedGained")
    if gained then
        Root:Connect(gained.OnClientEvent, function(amount)
            if type(amount) == "number" then
                table.insert(self.Gains, {
                    At = os.clock(),
                    Amount = amount,
                })
            end
        end)
    end
end

function Modules.Training:PerSecond()
    local now = os.clock()
    while self.Gains[1] and now - self.Gains[1].At > TRAINING.RateSeconds do
        table.remove(self.Gains, 1)
    end
    local total = 0
    for _, gain in self.Gains do
        total += gain.Amount
    end
    return self.Gains[1] and total / math.max(now - self.Gains[1].At, 1) or 0
end

Modules.Control:Add({
    Name = "Auto Train",
    Key = "Train",
    Ready = function()
        return not Modules.Data:IsCarrying() and Modules.Training:CanRun()
    end,
    Run = function(job)
        return Modules.Training:Run(job)
    end,
})

local REWARDS = {
    Titles = {"Pet Index", "Offline Cash", "Group Reward", "Battle Pass"},
    Interval = 5,
    Retry = 60,
    MinOffline = 5,
    Group = 825735094,
}

Modules.Rewards.Selected = {}
Modules.Rewards.Sent = {}

function Modules.Rewards:Once(key)
    if os.clock() - (self.Sent[key] or -math.huge) < REWARDS.Retry then
        return false
    end
    self.Sent[key] = os.clock()
    pause()
    return true
end

Modules.Rewards.Claims = {
    ["Pet Index"] = function(self)
        local save = Modules.Data:Save()
        for category, isFound in save.Index or {} do
            if isFound == true and not (save.IndexClaimedCategories or {})[category] then
                if self:Once("Index") then
                    ask("Codex/AskRedeemAll")
                end
                return
            end
        end
    end,
    ["Offline Cash"] = function(self)
        if Modules.Data:Number("PendingOfflineMoney") >= REWARDS.MinOffline and self:Once("Offline") then
            ask("AwayEarnings/AskCollect", {
                Kind = "Claim",
            })
        end
    end,
    ["Group Reward"] = function(self)
        if self.IsMember and Modules.Data:Save().ClaimedGroupReward ~= true and self:Once("Group") then
            ask("GroupPerk/RedeemPerk", true)
        end
    end,
    ["Battle Pass"] = function(self)
        for id, state in Modules.Data:Save().Battlepasses or {} do
            local pass = Game.Passes and Game.PassState and Game.Passes.Directory[id]
            local rewards = pass and Game.Passes.IsOpen(pass) and Game.Passes.Claimable(pass, Game.PassState.Copy(state), false) or {}
            for _, reward in rewards do
                if self:Once(`{id}{reward.Level}`) then
                    ask("Battlepass/AskClaim", id, reward.Level, reward.Track)
                end
            end
        end
    end,
}

function Modules.Rewards:Step()
    for _, title in REWARDS.Titles do
        if self.Selected[title] then
            Modules.Errors:Guard(title, self.Claims[title], self)
        end
    end
end

local COMBAT = {
    Range = 15,
    Interval = 0.2,
}

function Modules.Combat:Bat()
    for _, container in {Modules.Character.Model, LocalPlayer:FindFirstChildOfClass("Backpack") or false} do
        for _, tool in container and container:GetChildren() or {} do
            if tool:IsA("Tool") and tool:GetAttribute("IsBat") == true then
                return tool
            end
        end
    end
    return nil
end

function Modules.Combat:IsNear()
    for _, player in Services.Players:GetPlayers() do
        local root = player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and Modules.Walk:Depth(root.Position) > 0 and (root.Position - Modules.Character.Root.Position).Magnitude <= COMBAT.Range then
            return true
        end
    end
    return false
end

function Modules.Combat:Step()
    if not Modules.Character:IsAlive() or Modules.Data:IsCarrying() or not Modules.Walk:InArena() or not self:IsNear() then
        return
    end
    local bat = self:Bat()
    if not bat then
        return
    end
    if bat.Parent ~= Modules.Character.Model then
        Modules.Character.Humanoid:EquipTool(bat)
        task.wait(0.1)
    end
    bat:Activate()
end

local ESP = {
    Interval = 0.5,
    Size = UDim2.fromOffset(200, 36),
    TextSize = 13,
}

Modules.Visuals.Shown = {}
Modules.Visuals.Rarities = {}
Modules.Visuals.Labels = {}
Modules.Visuals.Scope = Scope.new(Root)

function Modules.Visuals:Mark(key, part, text, color, height)
    local label = self.Labels[key]
    if not label then
        local board = Instance.new("BillboardGui")
        board.Name = Services.HttpService:GenerateGUID(false)
        board.AlwaysOnTop = true
        board.LightInfluence = 0
        board.Size = ESP.Size
        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Size = UDim2.fromScale(1, 1)
        title.Font = Enum.Font.GothamBold
        title.TextSize = ESP.TextSize
        title.TextStrokeTransparency = 0.4
        title.Parent = board
        board.Parent = self.Holder
        label = {
            Board = board,
            Title = title,
        }
        self.Labels[key] = label
    end
    label.Board.Adornee = part
    label.Board.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
    label.Title.Text = text
    label.Title.TextColor3 = color
    label.Revision = self.Revision
end

function Modules.Visuals:MarkEggs()
    local folder = workspace:FindFirstChild("AreaEggSlotsClient")
    for _, record in Game.Eggs.ReadFieldEggs().Records do
        local rarity = Modules.Data:Rarity(record.AssetCategory)
        local model = folder and folder:FindFirstChild(record.Uid) or workspace:FindFirstChild(record.Uid)
        local part = model and (model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true))
        if part and (not next(self.Rarities) or self.Rarities[rarity]) then
            local config = Game.Rarities.Rarities[rarity]
            local words = table.clone(record.Mutations or {})
            table.insert(words, Modules.Data:Name(record.AssetCategory))
            local name = table.concat(words, " ")
            self:Mark(record.Uid, part, `{name}\n${Modules.Format.Number(Modules.Data:EggRate(record))}/s`, config.Color, 5)
        end
    end
end

function Modules.Visuals:MarkPlayers()
    for _, player in Services.Players:GetPlayers() do
        local root = player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            self:Mark(player, root, player.DisplayName, COLORS.Cyan, 4)
        end
    end
end

function Modules.Visuals:MarkGuards()
    for _, area in Modules.Farm:Areas() do
        local guard = area.Model:FindFirstChild("Guard")
        local root = guard and guard:FindFirstChild("HumanoidRootPart")
        if root then
            local isAwake = guard:GetAttribute("GuardState") ~= "Sleeping"
            self:Mark(area.Id, root, area.Title, isAwake and COLORS.Red or COLORS.Green, 8)
        end
    end
end

function Modules.Visuals:Step()
    self.Revision = (self.Revision or 0) + 1
    if self.Shown.Eggs then
        self:MarkEggs()
    end
    if self.Shown.Players then
        self:MarkPlayers()
    end
    if self.Shown.Guards then
        self:MarkGuards()
    end
    for key, label in self.Labels do
        if label.Revision ~= self.Revision then
            label.Board:Destroy()
            self.Labels[key] = nil
        end
    end
end

function Modules.Visuals:SetShown(kind, enabled)
    self.Shown[kind] = enabled or nil
    self.Scope:Clean()
    if not next(self.Shown) then
        return
    end
    local parent = type(gethui) == "function" and gethui() or PlayerData.Gui
    local holder = Instance.new("ScreenGui")
    holder.Name = Services.HttpService:GenerateGUID(false)
    holder.ResetOnSpawn = false
    holder.Parent = parent
    self.Holder = holder
    self.Scope:Add(function()
        holder:Destroy()
        self.Labels = {}
    end)
    self.Scope:Loop("ESP", ESP.Interval, function()
        self:Step()
    end)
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
    ["Auto Steal"] = "auto farm, egg, steal, grab, collect, afk",
    ["Area"] = "zone, forest, lake, place, best",
    ["Rarities"] = "common, rare, epic, legendary, secret, filter",
    ["Mutated Only"] = "mutation, silver, golden, filter",
    ["Auto Train"] = "treadmill, speed, run, speed power",
    ["Auto Hit"] = "bat, kill aura, pvp, fight, slap, combat",
    ["Auto Place"] = "egg, pen, plant, grow, base",
    ["Auto Hatch"] = "egg, open, pet",
    ["Auto Equip Best"] = "pets, best pets, income",
    ["Auto Fuse"] = "merge, combine, fuse machine, pets",
    ["Auto Sell"] = "pets, cash, money, inventory",
    ["Sell Rarities"] = "common, rare, epic, filter",
    ["Keep Mutated"] = "mutation, protect, lock",
    ["Keep Giant"] = "big, protect, lock",
    ["Auto Upgrade"] = "buy, shop, cash, level",
    ["Upgrades"] = "treadmill, pen, base, trail",
    ["Auto Claim"] = "rewards, collect, index, offline, free",
    ["Rewards"] = "index, offline, group, battle pass",
    ["Egg ESP"] = "wallhack, see, show, egg finder",
    ["Player ESP"] = "wallhack, see, show, names",
    ["Guard ESP"] = "wallhack, see, show, monster",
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
    Description = `Steal An Egg V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "StealAnEgg",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/StealAnEgg/Languages/{}.json",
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

Root:Connect(LocalPlayer.CharacterAdded, function(model)
    Modules.Character:Bind(model)
end)
Root:Connect(LocalPlayer.CharacterRemoving, function(model)
    Modules.Character:Release(model)
end)
if LocalPlayer.Character then
    Root:Spawn(Modules.Character.Bind, Modules.Character, LocalPlayer.Character)
end

Modules.Protection:StartAntiAfk()
Modules.Training:Start()
Root:Loop("Control", 0.1, function()
    Modules.Control:Step()
end)
Root:Spawn(function()
    local success, isMember = pcall(LocalPlayer.IsInGroup, LocalPlayer, REWARDS.Group)
    Modules.Rewards.IsMember = success and isMember
end)
Root:Loop("Auto Equip Best", 1, function()
    if Modules.Control:IsOn("Equip") then
        Modules.Pets:EquipBest()
    end
end)
Root:Loop("Auto Sell", 1, function()
    if Modules.Control:IsOn("Sell") and Modules.Character:IsAlive() then
        Modules.Pets:Sell()
    end
end)
Root:Loop("Auto Upgrade", UPGRADES.Interval, function()
    if Modules.Control:IsOn("Upgrade") then
        Modules.Upgrades:Step()
    end
end)
Root:Loop("Auto Claim", REWARDS.Interval, function()
    if Modules.Control:IsOn("Claim") then
        Modules.Rewards:Step()
    end
end)
Root:Loop("Auto Hit", COMBAT.Interval, function()
    if Modules.Control.Switches.Hit then
        Modules.Combat:Step()
    end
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
        Icon = "egg",
        Color = COLORS.Orange,
    },
    {
        Title = "Eggs & Pets",
        Icon = "paw-print",
        Color = COLORS.Yellow,
    },
    {
        Title = "Upgrades",
        Icon = "trending-up",
        Color = COLORS.Green,
    },
    {
        Title = "Rewards",
        Icon = "gift",
        Color = COLORS.Purple,
    },
    {
        Title = "ESP",
        Icon = "eye",
        Color = COLORS.Cyan,
    },
    {
        Title = "Stats",
        Icon = "chart-column",
        Color = COLORS.Blue,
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
            Modules.Farm.PickedAt = 0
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
            Modules.Farm.PickedAt = 0
        end,
    })
    local StatusLabel = AutoSection:Label({
        Title = "Status",
        Icon = "play",
        Color = COLORS.Green,
    })

    local EggsSection = Tabs.Farming:Section({
        Title = "Eggs",
    })
    addSwitch(EggsSection, "Auto Steal", "Steal", "egg", COLORS.Orange)
    EggsSection:Dropdown({
        Title = "Area",
        Icon = "map-pin",
        Color = COLORS.Green,
        Values = Modules.Farm:AreaTitles(),
        Default = FARM.Best,
        Callback = function(title)
            Modules.Farm.Area = title
            Modules.Farm.PickedAt = 0
        end,
    })
    local rarities = Modules.Data:RarityTitles()
    Modules.Farm.Rarities = selected(rarities)
    EggsSection:Dropdown({
        Title = "Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = table.clone(rarities),
        Default = table.clone(rarities),
        Multi = true,
        Callback = function(titles)
            Modules.Farm.Rarities = selected(titles)
            Modules.Farm.PickedAt = 0
        end,
    })
    EggsSection:Switch({
        Title = "Mutated Only",
        Icon = "flask-conical",
        Color = COLORS.Cyan,
        Callback = function(enabled)
            Modules.Farm.MutatedOnly = enabled
            Modules.Farm.PickedAt = 0
        end,
    })

    addSwitch(Tabs.Farming:Section({
        Title = "Training",
    }), "Auto Train", "Train", "footprints", COLORS.Red)

    addSwitch(Tabs.Farming:Section({
        Title = "Fighting",
    }), "Auto Hit", "Hit", "swords", COLORS.Blue)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local Tab = Tabs["Eggs & Pets"]
    local EggsSection = Tab:Section({
        Title = "Eggs",
    })
    addSwitch(EggsSection, "Auto Place", "Place", "fence", COLORS.Green)
    addSwitch(EggsSection, "Auto Hatch", "Hatch", "egg", COLORS.Yellow)

    local PetsSection = Tab:Section({
        Title = "Pets",
    })
    addSwitch(PetsSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    addSwitch(PetsSection, "Auto Fuse", "Fuse", "combine", COLORS.Purple)
    addSwitch(PetsSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    local all = Modules.Data:RarityTitles()
    local rarities = table.move(all, 1, PETS.SellRarities, 1, {})
    Modules.Pets.Selected = selected(rarities)
    PetsSection:Dropdown({
        Title = "Sell Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = all,
        Default = rarities,
        Multi = true,
        Callback = function(titles)
            Modules.Pets.Selected = selected(titles)
        end,
    })
    PetsSection:Switch({
        Title = "Keep Mutated",
        Icon = "flask-conical",
        Color = COLORS.Cyan,
        Default = true,
        Callback = function(enabled)
            Modules.Pets.KeepMutated = enabled
        end,
    })
    PetsSection:Switch({
        Title = "Keep Giant",
        Icon = "maximize-2",
        Color = COLORS.Blue,
        Default = true,
        Callback = function(enabled)
            Modules.Pets.KeepGiant = enabled
        end,
    })
end

do
    local Section = Tabs.Upgrades:Section({
        Title = "Upgrades",
    })
    addSwitch(Section, "Auto Upgrade", "Upgrade", "trending-up", COLORS.Green)
    Modules.Upgrades.Selected = selected(UPGRADES.Titles)
    Section:Dropdown({
        Title = "Upgrades",
        Icon = "list-checks",
        Color = COLORS.Blue,
        Values = table.clone(UPGRADES.Titles),
        Default = table.clone(UPGRADES.Titles),
        Multi = true,
        Callback = function(titles)
            Modules.Upgrades.Selected = selected(titles)
        end,
    })
end

do
    local Section = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(Section, "Auto Claim", "Claim", "gift", COLORS.Purple)
    Modules.Rewards.Selected = selected(REWARDS.Titles)
    Section:Dropdown({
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
end

do
    local EggsSection = Tabs.ESP:Section({
        Title = "Eggs",
    })
    local function addEsp(section, title, kind, icon, color)
        section:Switch({
            Title = title,
            Icon = icon,
            Color = color,
            Callback = function(enabled)
                Modules.Visuals:SetShown(kind, enabled)
            end,
        })
    end
    addEsp(EggsSection, "Egg ESP", "Eggs", "egg", COLORS.Orange)
    local rarities = Modules.Data:RarityTitles()
    Modules.Visuals.Rarities = selected(rarities)
    EggsSection:Dropdown({
        Title = "Rarities",
        Flag = "ESP Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = table.clone(rarities),
        Default = table.clone(rarities),
        Multi = true,
        Callback = function(titles)
            Modules.Visuals.Rarities = selected(titles)
        end,
    })
    local OthersSection = Tabs.ESP:Section({
        Title = "Others",
    })
    addEsp(OthersSection, "Player ESP", "Players", "users", COLORS.Cyan)
    addEsp(OthersSection, "Guard ESP", "Guards", "shield-alert", COLORS.Red)
end

do
    local number = Modules.Format.Number
    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Stolen", "egg", COLORS.Orange},
        {"Hatched", "paw-print", COLORS.Yellow},
        {"Upgrades", "trending-up", COLORS.Green},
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
        {"Speed Power", "footprints", COLORS.Orange},
        {"Speed per Second", "zap", COLORS.Yellow},
        {"Arena Closes In", "clock", COLORS.Cyan},
    } do
        labels[entry[1]] = StatsSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end

    refreshPage(Tabs.Stats, "Stats Page", 1, function()
        show(labels["Runtime"], Modules.Format.Duration(os.clock() - Modules.Control.StartedAt))
        show(labels["Stolen"], tostring(Modules.Farm.Stolen))
        show(labels["Hatched"], tostring(Modules.Eggs.Hatched))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Money"], number(Modules.Data:Number("Money")))
        show(labels["Money per Second"], number(Modules.Data:Income()))
        show(labels["Speed Power"], number(Modules.Data:Number("SpeedPower")))
        show(labels["Speed per Second"], number(Modules.Training:PerSecond()))
        local left = Modules.Farm:TimeLeft()
        show(labels["Arena Closes In"], left <= 0 and "Closed" or Modules.Format.Duration(left))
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
