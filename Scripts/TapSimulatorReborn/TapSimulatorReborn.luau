local LINKS = {
    Root = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/",
    Discord = "https://discord.gg/9eFf93Kg8D",
    GitHub = "https://github.com/silencedevs/SilenceScripts",
}
local VERSION = "2.0.0"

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

if Environment.SilenceTapReborn then
    Environment.SilenceTapReborn:Destroy()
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
    if Environment.SilenceTapReborn == self then
        Environment.SilenceTapReborn = nil
    end
end

Environment.SilenceTapReborn = Script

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

if _G.SilenceTapRebornRuntime then
    pcall(_G.SilenceTapRebornRuntime.Destroy, _G.SilenceTapRebornRuntime)
end

local Folders = {
    Remotes = Services.ReplicatedStorage:WaitForChild("RemoteServices"),
}

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Data = {},
    Walk = {},
    Travel = {},
    Control = {},
    Tap = {},
    Rebirth = {},
    Skills = {},
    Jumps = {},
    Islands = {},
    Hatch = {},
    Pets = {},
    Craft = {},
    Enchant = {},
    Boosts = {},
    Games = {},
    Rewards = {},
    Webhook = {},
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceTapReborn then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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
    Data = loadModule("Controllers/Core/DataController"),
    Worlds = loadModule("Shared/Progression/WorldConfig"),
    Islands = loadModule("Shared/Progression/IslandConfig"),
    Regions = findModule("Shared/Progression/IslandRegions"),
    RiftIslands = findModule("Shared/Progression/RiftIslandConfig"),
    Travel = loadModule("Controllers/Game/IslandController"),
    Dialog = loadModule("Modules/Client/Dialog/Dialog"),
    AirJumps = loadModule("Controllers/Game/DoubleJumpController"),
    Upgrades = findModule("Shared/Progression/PhysicalUpgradeConfig"),
    Taps = loadModule("Controllers/Game/TapController"),
    Rebirths = loadModule("Shared/Progression/RebirthConfig"),
    RebirthButtons = loadModule("Shared/Progression/RebirthButtonConfig"),
    SkillBoard = loadModule("Shared/Progression/SkillBoard"),
    SkillTree = loadModule("Shared/Progression/SkillTreeFormula"),
    Intro = loadModule("Shared/Progression/OnboardingFlow"),
    Steps = loadModule("Shared/Progression/OnboardingConfig"),
    Bridge = loadModule("Shared/Progression/BridgeFightZone"),
    Eggs = loadModule("Shared/Pets/LaunchEggConfig"),
    Pets = loadModule("Shared/Pets/LaunchPetConfig"),
    EggPrices = loadModule("Shared/Pets/EggPricing"),
    EggTimer = loadModule("Shared/Pets/EggTimer"),
    EggPlace = loadModule("Modules/Client/Pets/EggIdleAnimation"),
    HatchRules = loadModule("Shared/Pets/HatchRulesConfig"),
    Reveal = loadModule("Shared/Pets/HatchAnimationConfig"),
    Perks = loadModule("Shared/Monetization/GamepassPerks"),
    Boosts = loadModule("Shared/Items/BoostConfig"),
    BoostValue = loadModule("Shared/Items/BoostFormula"),
    Settings = loadModule("Controllers/UI/SettingsController"),
    Menus = loadModule("Controllers/UI/MenuController"),
    SkillMenu = loadModule("Controllers/Game/SkillTreeController"),
    Stats = findModule("Modules/Client/Game/ProfileStats"),
    Popup = findModule("Controllers/UI/RewardPopupController"),
    Machines = findModule("Shared/Pets/MachineConfig"),
    Spare = findModule("Shared/Pets/CraftAllPlan"),
    Pods = findModule("Shared/Pets/RainbowPods"),
    Levels = findModule("Shared/Pets/PetLevelConfig"),
    TreatXP = findModule("Shared/Items/TreatXP"),
    Items = findModule("Shared/Items/ItemCatalog"),
    Gifts = findModule("Shared/Items/GiftConfig"),
    Enchants = findModule("Shared/Pets/EnchantConfig"),
    EnchantValue = findModule("Shared/Pets/EnchantFormula"),
    Relics = findModule("Shared/Progression/RelicConfig"),
    Shrine = findModule("Shared/Game/ShrineConfig"),
    Totems = findModule("Shared/Items/TotemConfig"),
    Dig = findModule("Shared/Minigames/DigConfig"),
    DigPlace = findModule("Shared/Minigames/DigWorld"),
    Arena = findModule("Shared/Minigames/ColosseumWorld"),
    Quests = findModule("Shared/Quests/QuestConfig"),
    QuestRules = findModule("Shared/Quests/QuestVisibility"),
    IndexRewards = findModule("Shared/Pets/PetIndexRewardConfig"),
    Offline = findModule("Shared/Progression/OfflineRewardsConfig"),
    Pass = findModule("Shared/Game/SeasonPassConfig"),
    Updates = findModule("Shared/Game/UpdateLogConfig"),
    Chests = findModule("Shared/Game/TapChestConfig"),
    Stars = findModule("Shared/Game/ShinyStarConfig"),
}
Game.IsSupported = true
for _, name in {"Data", "Worlds", "Islands", "Travel", "Taps", "Rebirths", "RebirthButtons", "SkillBoard", "SkillTree", "Intro", "Steps", "Bridge", "Eggs", "Pets", "EggPrices", "EggTimer", "EggPlace", "HatchRules", "Reveal", "Perks", "Boosts", "BoostValue", "Settings", "Menus", "SkillMenu", "Dialog"} do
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

local function remoteOf(service, kind, name)
    local folder = Folders.Remotes:FindFirstChild(service .. "Service")
    local group = folder and folder:FindFirstChild(kind)
    return assert(group and group:FindFirstChild(name), `{service} {name} is missing`)
end

local function ask(service, name, ...)
    return remoteOf(service, "RF", name):InvokeServer(...)
end

local function send(service, name, ...)
    remoteOf(service, "RE", name):FireServer(...)
end

local function listen(service, name, callback)
    Modules.Errors:Guard(name, function()
        Root:Connect(remoteOf(service, "RE", name).OnClientEvent, function(...)
            Modules.Errors:Guard(name, callback, ...)
        end)
    end)
end

local function pause()
    task.wait(0.15 + math.random() * 0.25)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

local function now()
    return workspace:GetServerTimeNow()
end

local function positionOf(instance)
    if instance:IsA("BasePart") then
        return instance.Position
    end
    if instance:IsA("Model") then
        return instance:GetPivot().Position
    end
    local part = instance:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position
end

local function selected(titles)
    local set = {}
    for _, title in titles do
        set[title] = true
    end
    return set
end

local INCOME = {
    Share = 0.15,
    Gap = 1,
}

Modules.Data.Income = 0

function Modules.Data:Save()
    return Game.Data:GetReplica().Data
end

function Modules.Data:World()
    return Game.Worlds.Get(self:Save())
end

function Modules.Data:Coins()
    return Game.Worlds.GetCoins(self:Save(), self:World())
end

function Modules.Data:Gems()
    return Game.Worlds.GetGems(self:Save(), self:World())
end

function Modules.Data:Rebirths()
    return Game.Worlds.GetRebirths(self:Save(), self:World())
end

function Modules.Data:HasIsland(name)
    return name == nil or name == "Spawn" or self:Save().Progression.UnlockedIslands[name] == true
end

function Modules.Data:HasBridge()
    return self:Save().Progression.BridgeLowered == true
end

function Modules.Data:Owned(name)
    local count = self:Save().Items.Owned[name]
    return type(count) == "number" and count or 0
end

function Modules.Data:PetCount()
    local count = 0
    for _ in self:Save().Pets.Owned do
        count += 1
    end
    return count
end

function Modules.Data:Room()
    return self:Save().Pets.StorageLimit - self:PetCount()
end

function Modules.Data:MeasureIncome()
    local world, coins = self:World().Key, self:Coins()
    if self.LastWorld ~= world then
        self.Income = 0
    elseif coins >= self.LastCoins then
        self.Income += (coins - self.LastCoins - self.Income) * INCOME.Share
    end
    self.LastWorld, self.LastCoins = world, coins
end

function Modules.Data:SecondsUntil(price)
    local missing = price - self:Coins()
    return missing <= 0 and 0 or self.Income > 0 and missing / self.Income or math.huge
end

function Modules.Data:RarityTitles(highest)
    local titles = {}
    for rarity, rank in Game.HatchRules.RarityRank do
        if rarity ~= "Basic" and rank <= highest then
            table.insert(titles, rarity)
        end
    end
    table.sort(titles, function(a, b)
        local first, second = Game.HatchRules.GetRank(a), Game.HatchRules.GetRank(b)
        return first == second and a < b or first < second
    end)
    return titles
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
    Attempts = 8,
    Close = 45,
    Detour = 2.2,
    Level = 14,
    Step = 3,
    Climb = 1.8,
    SideStep = 8,
    SafeInterval = 0.25,
    LandSeconds = 3,
    StraightDot = 0.995,
    Body = Vector3.new(2.4, 2.6, 2.4),
    Hole = 6,
    ClipAfter = 3,
    Walls = 12,
    Drop = 200,
    FallSpeed = -10,
    CastRange = 1000,
    Feet = {Vector3.new(2.5, 0, 0), Vector3.new(-2.5, 0, 0), Vector3.new(0, 0, 2.5), Vector3.new(0, 0, -2.5)},
}

local FLIGHT = {
    Bind = "SilenceTapFlight",
    Priority = Enum.RenderPriority.Character.Value + 1,
    Column = Vector3.new(4, 4, 4),
    Width = 5,
    Rise = 60,
    Lift = 50,
    Span = 80,
    Brake = 150,
    Heights = {6, 15, 25, 40, 55, 75, 100, 130},
    Launches = {10, 20, 30},
    Rings = {8, 14, 20, 28, 36},
    FarRings = {45, 55, 65, 80, 95, 110},
    Angles = 12,
    FarAngles = 36,
    Detours = 14,
    ExitLength = 250,
    Spots = 8,
    Seconds = 25,
    StuckSeconds = 1.5,
    Close = 1.5,
}

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:IsThere(goal, reach)
    return self:Distance(goal) <= reach and math.abs(goal.Y - Modules.Character.Root.Position.Y) <= WALK.Level
end

function Modules.Walk:IsGrounded()
    return Modules.Character.Humanoid.FloorMaterial ~= Enum.Material.Air
end

function Modules.Walk:Stop()
    pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, FLIGHT.Bind)
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:Filter()
    local params = RaycastParams.new()
    params.RespectCanCollide = true
    for _, player in Services.Players:GetPlayers() do
        if player.Character then
            params:AddToFilter(player.Character)
        end
    end
    self.Params = params
end

function Modules.Walk:Stand()
    return Modules.Character.Humanoid.HipHeight + Modules.Character.Root.Size.Y / 2
end

function Modules.Walk:Ground(position, above, below)
    local result = workspace:Raycast(position + Vector3.yAxis * above, Vector3.yAxis * -(above + below), self.Params)
    return result and result.Normal.Y > 0.7 and result.Position or nil
end

function Modules.Walk:HasGround()
    self:Filter()
    return self:IsGrounded() or self:Ground(Modules.Character.Root.Position, 0, WALK.Drop) ~= nil
end

function Modules.Walk:IsClear(from, to, size)
    local offset = to - from
    return offset.Magnitude < WALK.CastRange and workspace:Blockcast(CFrame.new(from), size, offset, self.Params) == nil
end

function Modules.Walk:Spot(position, above, below)
    local ground = self:Ground(position, above, below)
    for _, offset in ground and WALK.Feet or {} do
        local edge = self:Ground(ground + offset, 2, 2)
        if not edge or math.abs(edge.Y - ground.Y) > 1.2 then
            return nil
        end
    end
    return ground and ground + Vector3.yAxis * self:Stand()
end

function Modules.Walk:IsOpen(from, goal, reach)
    local offset = flat(goal - from)
    local length = math.max(offset.Magnitude - reach * 0.95, 0)
    local stand = self:Stand()
    local last = from
    for distance = WALK.Step, length + WALK.Step, WALK.Step do
        local point = from + offset.Unit * math.min(distance, length)
        local ground = self:Ground(Vector3.new(point.X, last.Y, point.Z), 0, stand + WALK.Climb)
        local spot = ground and ground + Vector3.yAxis * stand
        if not spot or math.abs(spot.Y - last.Y) > WALK.Climb or not self:IsClear(last, spot, WALK.Body) then
            return false
        end
        last = spot
    end
    return math.abs(last.Y - goal.Y) <= WALK.Level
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

function Modules.Walk:Compute(from, goal, canJump)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = canJump,
        WaypointSpacing = WALK.Spacing,
    })
    local success = pcall(path.ComputeAsync, path, from, goal)
    if not success or path.Status ~= Enum.PathStatus.Success then
        return nil
    end
    local points, length = path:GetWaypoints(), 0
    for index = 2, #points do
        length += (points[index].Position - points[index - 1].Position).Magnitude
    end
    return self.Simplify(points), length
end

function Modules.Walk:FindPath(from, goal, reach, limit, canJump)
    local away = flat(from - goal)
    local front = away.Magnitude > 0 and away.Unit * reach * 0.7 or Vector3.zero
    local side = Vector3.new(-front.Z, 0, front.X)
    for _, offset in {front, Vector3.zero, side, -side} do
        local points, length = self:Compute(from, goal + offset, canJump)
        if points and length <= limit and math.abs(points[#points].Position.Y - goal.Y) <= WALK.Level then
            return points
        end
    end
    return nil
end

function Modules.Walk:CloseMenus()
    if Game.SkillMenu.IsOpen() then
        Game.SkillMenu.Close()
    end
    if Game.Dialog.IsOpen() then
        Game.Dialog.close()
    end
    local menu = Game.Menus:GetOpen()
    if menu then
        Game.Menus:Close(menu)
    end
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
            if distance <= touch or self:IsThere(goal, reach) then
                break
            end
            if self:IsFalling() then
                return "Falling"
            end
            if distance < closest - 0.3 or character:IsStunned() then
                closest, movedAt = math.min(distance, closest), os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return "Stuck"
            end
            self:CloseMenus()
            character.Humanoid:MoveTo(point.Position)
            task.wait()
        end
    end
    return "Done"
end

function Modules.Walk:StepAside(attempt)
    local character = Modules.Character
    self:Filter()
    for _ = 1, 10 do
        local angle = math.random() * math.pi * 2
        local goal = character.Root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * WALK.SideStep
        if self:IsOpen(character.Root.Position, goal, 0) then
            character.Humanoid.Sit = false
            character.Humanoid.Jump = attempt % 2 == 0
            character.Humanoid:MoveTo(goal)
            break
        end
    end
    task.wait(0.4)
end

function Modules.Walk:HasFloor(from, goal)
    local offset = flat(goal - from)
    local last, hole = from.Y, 0
    for distance = WALK.Step, offset.Magnitude, WALK.Step do
        local point = from + offset.Unit * distance
        local ground = self:Ground(Vector3.new(point.X, last, point.Z), 0, self:Stand() + WALK.Climb)
        hole = ground and 0 or hole + WALK.Step
        last = ground and ground.Y + self:Stand() or last
        if hole > WALK.Hole then
            return false
        end
    end
    return math.abs(last - goal.Y) <= WALK.Level
end

function Modules.Walk:Ring(goal, reach, ring, count, canClip, spots)
    local away = flat(Modules.Character.Root.Position - goal)
    local start = math.atan2(away.Z, away.X)
    for index = 1, ring > 0 and count or 1 do
        local turn = index // 2 * (index % 2 == 0 and 1 or -1)
        local angle = start + turn * math.pi * 2 / count
        local spot = self:Spot(goal + Vector3.new(math.cos(angle), 0, math.sin(angle)) * ring, 8, WALK.Level)
        if spot and self:HasSky(spot) then
            local isOpen = ring < reach or self:IsOpen(spot, goal, reach) or canClip and self:HasFloor(spot, goal)
            table.insert(isOpen and spots or self.Detours, spot)
        end
    end
end

function Modules.Walk:HasSky(spot)
    return self:IsClear(spot + Vector3.yAxis, spot + Vector3.yAxis * FLIGHT.Rise, FLIGHT.Column)
end

function Modules.Walk:FindExit()
    local root = Modules.Character.Root.Position
    local spots = {}
    self.Detours = {}
    for _, ring in FLIGHT.FarRings do
        self:Ring(root, 0, ring, FLIGHT.Angles, false, spots)
    end
    table.move(self.Detours, 1, #self.Detours, #spots + 1, spots)
    for index = 1, #spots, math.max(#spots // FLIGHT.Detours, 1) do
        local points, length = self:Compute(root, spots[index], true)
        if points and math.abs(points[#points].Position.Y - spots[index].Y) <= WALK.Level and length <= FLIGHT.ExitLength then
            return spots[index], points
        end
    end
    return nil
end

function Modules.Walk:FindEntrance(goal, reach)
    for index = 1, #self.Detours, math.max(#self.Detours // FLIGHT.Detours, 1) do
        local spot = self.Detours[index]
        local points, length = self:Compute(spot, goal, true)
        if points and math.abs(points[#points].Position.Y - goal.Y) <= WALK.Level and length <= flat(spot - goal).Magnitude * WALK.Detour + 15 then
            return {spot}
        end
    end
    return {}
end

function Modules.Walk:Landings(goal, reach, canClip)
    local spots = {}
    self.Detours = {}
    for _, ring in {0, reach * 0.7} do
        self:Ring(goal, reach, ring, FLIGHT.Angles, canClip, spots)
    end
    for _, ring in FLIGHT.Rings do
        if #spots >= FLIGHT.Spots then
            return spots
        end
        self:Ring(goal, reach, ring, FLIGHT.Angles, canClip, spots)
    end
    for _, ring in FLIGHT.FarRings do
        if #spots >= FLIGHT.Spots then
            return spots
        end
        self:Ring(goal, reach, ring, FLIGHT.FarAngles, canClip, spots)
    end
    for _, spot in self:FindEntrance(goal, reach) do
        table.insert(spots, 1, spot)
    end
    return spots
end

function Modules.Walk:Launches()
    local root = Modules.Character.Root.Position
    local spots = {root}
    for _, ring in FLIGHT.Launches do
        for index = 1, 8 do
            local angle = index * math.pi / 4
            local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * ring
            local spot = self:Spot(root + offset, 4, 8)
            if spot and self:IsOpen(root, spot, 0) then
                table.insert(spots, spot)
            end
        end
    end
    return spots
end

function Modules.Walk:CanFly(from, to, height)
    local jumps = math.ceil(math.max(height - from.Y, 0) / FLIGHT.Lift) + math.ceil(flat(to - from).Magnitude / FLIGHT.Span)
    if jumps >= Game.AirJumps:GetState().Maximum then
        return false
    end
    local top = height + FLIGHT.Rise
    local middle = height + FLIGHT.Rise / 2
    local function at(point, y)
        return Vector3.new(point.X, y, point.Z)
    end
    return self:IsClear(from + Vector3.yAxis, at(from, top), FLIGHT.Column)
        and self:IsClear(at(to, top), to + Vector3.yAxis, FLIGHT.Column)
        and self:IsClear(at(from, middle), at(to, middle), Vector3.new(FLIGHT.Width, FLIGHT.Rise, FLIGHT.Width))
end

function Modules.Walk:PlanFlight(goal, reach, canClip)
    if Game.AirJumps:GetState().Maximum < 2 then
        return nil
    end
    self:Filter()
    local landings = self:Landings(goal, reach, canClip)
    for _, from in #landings > 0 and self:Launches() or {} do
        for _, to in landings do
            for _, lift in FLIGHT.Heights do
                local height = math.max(from.Y, to.Y) + lift
                if self:CanFly(from, to, height) then
                    return {
                        From = from,
                        To = to,
                        Height = height,
                    }
                end
            end
        end
        task.wait()
    end
    return nil
end

function Modules.Walk:Steer(target)
    local root = Modules.Character.Root
    local offset = flat(target - root.Position)
    local speed = flat(root.AssemblyLinearVelocity)
    local braking = speed.Magnitude ^ 2 / (2 * FLIGHT.Brake)
    if offset.Magnitude < FLIGHT.Close or speed.Magnitude > 20 and offset.Magnitude < braking + FLIGHT.Close then
        return Vector3.zero
    end
    return offset.Unit * math.clamp(offset.Magnitude / 12, 0.25, 1)
end

function Modules.Walk:AirJump()
    local jumps = Game.AirJumps:GetState()
    if jumps.CanJump and jumps.Current < jumps.Maximum then
        firesignal(Services.UserInputService.JumpRequest)
        return true
    end
    return false
end

function Modules.Walk:Fly(plan, isCancelled)
    local character = Modules.Character
    local root, humanoid = character.Root, character.Humanoid
    local isCruising = false
    self:CloseMenus()
    self:Stop()
    Services.RunService:BindToRenderStep(FLIGHT.Bind, FLIGHT.Priority, function()
        isCruising = isCruising or root.Position.Y >= plan.Height
        humanoid:Move(isCruising and self:Steer(plan.To) or Vector3.zero)
    end)
    if self:IsGrounded() then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
    local startAt = os.clock()
    local last, movedAt = root.Position, startAt
    while character:IsAlive() and os.clock() - startAt < FLIGHT.Seconds do
        if (root.Position - last).Magnitude > 2 then
            last, movedAt = root.Position, os.clock()
        elseif os.clock() - movedAt > FLIGHT.StuckSeconds then
            break
        end
        if isCancelled and isCancelled() then
            break
        end
        local isOver = self:Distance(plan.To) <= FLIGHT.Close * 2
        local floor = isOver and plan.To.Y - 4 or plan.Height
        if root.Position.Y < floor and root.AssemblyLinearVelocity.Y < 30 then
            self:AirJump()
        end
        if os.clock() - startAt > 0.6 and self:IsGrounded() then
            break
        end
        task.wait()
    end
    self:Stop()
    return character:IsAlive() and self:Distance(plan.To) <= FLIGHT.Close * 3
end

function Modules.Walk:Rescue()
    local jumps = Game.AirJumps:GetState()
    if not self.Safe or jumps.Current >= jumps.Maximum or (self.Safe - Modules.Character.Root.Position).Magnitude > FLIGHT.Rise * 3 then
        return false
    end
    self:Fly({
        From = Modules.Character.Root.Position,
        To = self.Safe,
        Height = self.Safe.Y + FLIGHT.Heights[1],
    })
    return Modules.Character:IsAlive() and self:IsGrounded()
end

function Modules.Walk:IsFalling()
    return Modules.Character.Root.AssemblyLinearVelocity.Y < WALK.FallSpeed and not self:HasGround()
end

function Modules.Walk:Settle()
    if self:IsGrounded() then
        return true
    end
    if not self:HasGround() then
        return not self:IsFalling() or self:Rescue()
    end
    return waitUntil(WALK.LandSeconds, function()
        return not Modules.Character:IsAlive() or self:IsGrounded()
    end)
end

function Modules.Walk:Walls(from, goal)
    local walls, floors = {}, {}
    local params = RaycastParams.new()
    params.RespectCanCollide = true
    params.FilterDescendantsInstances = self.Params.FilterDescendantsInstances
    local offset = flat(goal - from)
    for distance = 0, offset.Magnitude, WALK.Step do
        local result = workspace:Raycast(from + offset.Unit * distance, Vector3.yAxis * -WALK.Level, self.Params)
        if result then
            floors[result.Instance] = true
        end
    end
    for _ = 1, WALK.Walls do
        local result = workspace:Blockcast(CFrame.new(from), WALK.Body, offset, params)
        if not result then
            return walls
        end
        params:AddToFilter(result.Instance)
        if not floors[result.Instance] then
            table.insert(walls, result.Instance)
        end
    end
    return walls
end

function Modules.Walk:PassThrough(goal, reach, isCancelled)
    local walls = self:Walls(Modules.Character.Root.Position, goal)
    for _, wall in walls do
        wall.CanCollide = false
    end
    local function restore()
        for _, wall in walls do
            wall.CanCollide = true
        end
        table.clear(walls)
    end
    Modules.Control.Session:Add(restore)
    local result = self:Follow({{
        Position = goal,
        Action = Enum.PathWaypointAction.Walk,
    }}, goal, reach, isCancelled)
    Modules.Control.Session:Remove(restore)
    restore()
    return result
end

function Modules.Walk:Approach(goal, reach, isCancelled, canClip)
    local character = Modules.Character
    self:Filter()
    local root = character.Root.Position
    local distance = self:Distance(goal)
    local isLevel = math.abs(goal.Y - root.Y) <= WALK.Level
    local isAtEntrance = self.EntranceOf == goal and (self.Entrance - root).Magnitude < WALK.Close / 2
    local isNear = isLevel and (distance <= WALK.Close or isAtEntrance)
    if isNear and distance > 0 and self:IsOpen(root, goal, reach) then
        return self:Follow({{
            Position = goal,
            Action = Enum.PathWaypointAction.Walk,
        }}, goal, reach, isCancelled)
    end
    local limit = distance * WALK.Detour + 15
    local points = isNear and (self:FindPath(root, goal, reach, limit, false) or self:FindPath(root, goal, reach, limit, true))
    if points then
        return self:Follow(points, goal, reach, isCancelled)
    end
    if canClip and isLevel and distance <= FLIGHT.FarRings[#FLIGHT.FarRings] and self:HasFloor(root, goal) then
        return self:PassThrough(goal, reach, isCancelled)
    end
    local plan = self:PlanFlight(goal, reach, canClip)
    if not plan and not self:HasSky(root) then
        local exit, way = self:FindExit()
        if exit then
            return self:Follow(way, exit, WALK.Touch, isCancelled)
        end
    end
    if plan then
        self.Entrance = plan.To
        self.EntranceOf = goal
        if self:Distance(plan.From) > WALK.Touch then
            local result = self:Follow({{
                Position = plan.From,
                Action = Enum.PathWaypointAction.Walk,
            }}, plan.From, WALK.Touch, isCancelled)
            if result ~= "Done" then
                return result
            end
        end
        return self:Fly(plan, isCancelled) and "Done" or "Stuck"
    end
    points = self:FindPath(root, goal, reach, math.huge, false) or self:FindPath(root, goal, reach, math.huge, true)
    return points and self:Follow(points, goal, reach, isCancelled) or "Stuck"
end

function Modules.Walk:To(goal, reach, isCancelled)
    for attempt = 1, WALK.Attempts do
        if not Modules.Character:IsAlive() or not self:Settle() then
            break
        end
        if self:IsThere(goal, reach) then
            break
        end
        local result = self:Approach(goal, reach, isCancelled, attempt > WALK.ClipAfter)
        if result == "Cancelled" or isCancelled and isCancelled() then
            self:Stop()
            return false
        end
        if result == "Stuck" and Modules.Character:IsAlive() then
            self:StepAside(attempt)
        end
    end
    self:Stop()
    return Modules.Character:IsAlive() and self:IsThere(goal, reach + 2)
end

function Modules.Walk:Leap(goal, reach)
    self:Fly({
        From = Modules.Character.Root.Position,
        To = goal,
        Height = goal.Y + FLIGHT.Heights[1],
    }, function()
        return self:IsThere(goal, reach)
    end)
    return Modules.Character:IsAlive() and self:IsThere(goal, reach * 2)
end

function Modules.Walk:Start()
    Root:Loop("Safe Spot", WALK.SafeInterval, function()
        if Modules.Character:IsAlive() and self:IsGrounded() then
            self:Filter()
            self.Safe = self:Spot(Modules.Character.Root.Position, 0, 6) or self.Safe
        end
    end)
end

local TRAVEL = {
    Seconds = 15,
    Settle = 0.5,
    Retry = 3,
    PadSeconds = 6,
    PadRange = 700,
    EggRange = 90,
    EggSeconds = 4,
    Event = "Christmas",
    Rift = "TimeRift",
    Home = "Spawn",
    RiftHome = "World 2 Spawn",
}

function Modules.Travel:IsRift(island)
    return Game.RiftIslands ~= nil and (island == TRAVEL.RiftHome or Game.RiftIslands.Islands[island] ~= nil)
end

function Modules.Travel:HomeOf(world)
    return world == TRAVEL.Event and TRAVEL.Event or world == TRAVEL.Rift and TRAVEL.RiftHome or TRAVEL.Home
end

function Modules.Travel:Home()
    return self:HomeOf(Modules.Data:World().Key)
end

function Modules.Travel:Current()
    local world = Modules.Data:World().Key
    if world == TRAVEL.Event then
        return TRAVEL.Event
    end
    if world == TRAVEL.Rift then
        return Game.RiftIslands.AreaAt(Modules.Character.Root.Position) or TRAVEL.RiftHome
    end
    return LocalPlayer:GetAttribute("CurrentIsland") or TRAVEL.Home
end

function Modules.Travel:HasArrived(island, egg)
    if not Modules.Character:Refresh() or Modules.Character.Root.Anchored or self:Current() ~= island or not Modules.Walk:HasGround() then
        return false
    end
    local model = egg and workspace.Eggs:FindFirstChild(egg)
    return not egg or model ~= nil and (positionOf(model) - Modules.Character.Root.Position).Magnitude < TRAVEL.EggRange
end

function Modules.Travel:To(island, egg)
    if self:HasArrived(island, egg) then
        return true
    end
    local wait = TRAVEL.Retry - (os.clock() - (self.SentAt or -math.huge))
    task.wait(math.max(wait, 0))
    self.SentAt = os.clock()
    Modules.Walk:Stop()
    local isRift = self:IsRift(island)
    local target = isRift and island == TRAVEL.RiftHome and TRAVEL.Home or island
    if Game.Travel:TravelFromMenu(target, nil, egg, isRift) == false then
        return false
    end
    local arrived = waitUntil(TRAVEL.Seconds, function()
        local isLate = os.clock() - self.SentAt > TRAVEL.EggSeconds
        return self:HasArrived(island, not isLate and egg or nil)
    end)
    task.wait(TRAVEL.Settle)
    return arrived
end

function Modules.Travel:Titles(world)
    local isRift = world == TRAVEL.Rift
    if isRift and not (Game.RiftIslands and Game.Worlds.IsUnlocked(Modules.Data:Save(), Game.Worlds.GetByKey(world))) then
        return {}
    end
    local open = {}
    for name, island in isRift and Game.RiftIslands.Islands or Game.Islands.Islands do
        if Modules.Data:HasIsland(name) then
            table.insert(open, {
                Name = name,
                Order = island.Order,
            })
        end
    end
    table.sort(open, function(a, b)
        return a.Order < b.Order
    end)
    local titles = {self:HomeOf(world)}
    for _, island in open do
        table.insert(titles, island.Name)
    end
    return titles
end

function Modules.Travel:IslandAt(position)
    local world = Modules.Data:World().Key
    if world == TRAVEL.Rift then
        return Game.RiftIslands.AreaAt(position) or TRAVEL.RiftHome
    end
    return world == "Main" and Game.Regions and Game.Regions.Resolve(position) or self:Current()
end

function Modules.Travel:NearPad(name)
    local best, closest = nil, TRAVEL.PadRange
    for _, part in Services.CollectionService:GetTagged("InteractionPoint") do
        if part.Name == name and part:IsDescendantOf(workspace) and self:IslandAt(positionOf(part)) == self:Current() then
            local distance = (positionOf(part) - Modules.Character.Root.Position).Magnitude
            if distance < closest then
                best, closest = part, distance
            end
        end
    end
    return best
end

function Modules.Travel:ToPad(name, island, reach)
    local pad = self:NearPad(name)
    if not pad then
        if not self:To(island) then
            return false
        end
        waitUntil(TRAVEL.PadSeconds, function()
            pad = self:NearPad(name)
            return pad ~= nil
        end)
    end
    return pad ~= nil and Modules.Walk:To(positionOf(pad), reach)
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

function Modules.Control:IsActive(job)
    return self.Switches[job.Key] == true or self.Auto == true and not job.Manual
end

function Modules.Control:Pick()
    for _, job in self.Jobs do
        if self:IsActive(job) and os.clock() >= job.RetryAt then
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
        if not self:IsActive(run.Job) or os.clock() - run.StartedAt > (run.Job.Seconds or CONTROL.HangSeconds) then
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
        if self:IsActive(job) then
            return "Waiting"
        end
    end
    return "Nothing"
end

local TAP = {
    Gap = 0.115,
    NativeRetry = 30,
    Blocks = {"MiningActive", "WorkshopMachine", "AtDigsite", "AtTreasureSpot", "DiggingActive", "ColosseumActive"},
}

Modules.Tap.Count = 0
Modules.Tap.Sequence = 0
Modules.Tap.NativeAt = -math.huge

local tapCounter = Game.IsSupported and Game.Taps.GetManualTapCount
local sharesCounter = tapCounter and pcall(function()
    assert(debug.getupvalues(tapCounter)[1] == Game.Taps:GetManualTapCount())
    debug.setupvalue(tapCounter, 1, Game.Taps:GetManualTapCount())
end)

function Modules.Tap:IsBlocked()
    if Game.Intro.IsPending(Modules.Data:Save()) then
        return true
    end
    for _, name in TAP.Blocks do
        if LocalPlayer:GetAttribute(name) then
            return true
        end
    end
    return false
end

function Modules.Tap:Step()
    if self:IsBlocked() then
        return
    end
    self.Sequence = math.max(self.Sequence, Game.Taps:GetManualTapCount()) + 1
    if sharesCounter then
        debug.setupvalue(tapCounter, 1, self.Sequence)
    end
    send("Tap", "TapRequested", {
        Auto = false,
        Source = "button",
        ClientSequence = self.Sequence,
    })
    self.Count += 1
end

function Modules.Tap:UseNative()
    local save = Modules.Data:Save()
    if save.Settings.AutoClickerEnabled == true or os.clock() - self.NativeAt < TAP.NativeRetry then
        return
    end
    if Game.SkillTree.HasAutoClicker(save) then
        self.NativeAt = os.clock()
        send("AutoClick", "AutoClickRequested", {
            Enabled = true,
        })
    end
end

function Modules.Tap:SetHidden(hidden)
    if hidden or self.IsHidden then
        self.IsHidden = hidden
        Modules.Errors:Guard("Hide Taps", Game.Settings.Set, Game.Settings, "HideClicks", hidden)
    end
end

local REBIRTH = {
    Best = "Best",
    Interval = 0.5,
    Gap = 1.5,
    NextSeconds = 20,
    IslandSeconds = 120,
    MinShare = 0.05,
}

Modules.Rebirth.Amount = REBIRTH.Best
Modules.Rebirth.SentAt = -math.huge
Modules.Rebirth.Done = 0

function Modules.Rebirth:Price(index)
    local world = Modules.Data:World()
    return Game.Rebirths.GetPrice(Game.Rebirths.GetAmountFromIndex(index), Modules.Data:Rebirths(), LocalPlayer, world.Key ~= "Main" and world.Key or nil)
end

function Modules.Rebirth:Options()
    local save, world = Modules.Data:Save(), Modules.Data:World()
    return Game.RebirthButtons.GetOptionCount(Game.Worlds.GetRebirthButtons(save, world), Game.RebirthButtons.KeyFor(save, world.Key))
end

function Modules.Rebirth:Titles()
    local titles = {REBIRTH.Best}
    for index = 1, Game.RebirthButtons.GetMaximumOptions() do
        table.insert(titles, Modules.Format.Number(Game.Rebirths.GetAmountFromIndex(index)))
    end
    return titles
end

function Modules.Rebirth:Choose()
    local options, coins = self:Options(), Modules.Data:Coins()
    if self.Amount ~= REBIRTH.Best then
        for index = 1, options do
            if Modules.Format.Number(Game.Rebirths.GetAmountFromIndex(index)) == self.Amount then
                return self:Price(index) <= coins and index or nil
            end
        end
        return nil
    end
    if Modules.Islands:IsSaving() then
        return nil
    end
    for index = options, 1, -1 do
        if self:Price(index) <= coins then
            local isClose = index < options and Modules.Data:SecondsUntil(self:Price(index + 1)) < REBIRTH.NextSeconds
            local isSmall = index < options and Game.Rebirths.GetAmountFromIndex(index) < Modules.Data:Rebirths() * REBIRTH.MinShare
            return not isClose and not isSmall and index or nil
        end
    end
    return nil
end

function Modules.Rebirth:Step()
    if os.clock() - self.SentAt < REBIRTH.Gap or Game.Intro.IsPending(Modules.Data:Save()) then
        return
    end
    local index = self:Choose()
    if index then
        self.SentAt = os.clock()
        send("Rebirth", "RebirthRequested", {
            Index = index,
        })
    end
end

local SKILLS = {
    Interval = 2,
    Retry = 60,
}

Modules.Skills.Failed = {}
Modules.Skills.Bought = 0

function Modules.Skills:Step()
    local board = Game.SkillBoard.Build(Modules.Data:Save())
    local cheapest
    for _, id in board.Order do
        local stack = board.Stacks[id]
        local isWaiting = os.clock() - (self.Failed[stack.NextNode] or -math.huge) < SKILLS.Retry
        if stack.CanBuy and not isWaiting and (not cheapest or stack.Price < cheapest.Price) then
            cheapest = stack
        end
    end
    if not cheapest then
        return
    end
    pause()
    local result = ask("SkillTree", "Unlock", {
        Name = cheapest.NextNode,
    })
    if result and result.Success then
        self.Bought += 1
    else
        self.Failed[cheapest.NextNode] = os.clock()
    end
end

local JUMPS = {
    Reach = 6,
    Range = 700,
    Seconds = 6,
    Gap = 0.6,
    Lines = {
        Main = "+1 Jump",
        TimeRift = "Rift +1 Jump",
    },
}

function Modules.Jumps:Next()
    local world = Modules.Data:World()
    local name = JUMPS.Lines[world.Key]
    local line = name and Game.Upgrades and Game.Upgrades.Get(name)
    if not line then
        return nil
    end
    local save = Modules.Data:Save()
    local index = Game.Upgrades.GetOwned(save, line) + 1
    local price = line.Prices[index]
    if not price or price > Modules.Data:Gems() or Game.Upgrades.GetLockedIsland(save, line, index) then
        return nil
    end
    return {
        Name = name,
        Index = index,
        Tag = line.Machine,
    }
end

function Modules.Jumps:Machine(tag)
    local best, closest = nil, JUMPS.Range
    for _, machine in Services.CollectionService:GetTagged(tag) do
        local distance = (positionOf(machine) - Modules.Character.Root.Position).Magnitude
        if distance < closest then
            best, closest = machine, distance
        end
    end
    return best
end

function Modules.Jumps:Buy()
    local step = self:Next()
    if not Modules.Travel:To(Modules.Travel:Home()) then
        return false
    end
    local machine
    waitUntil(JUMPS.Seconds, function()
        machine = self:Machine(step.Tag)
        return machine ~= nil
    end)
    if not machine or not Modules.Walk:To(positionOf(machine:FindFirstChild(Game.Upgrades.MachinePad) or machine), JUMPS.Reach) then
        return false
    end
    while step do
        pause()
        local result = ask("PhysicalUpgrade", "Purchase", {
            Upgrade = step.Name,
            Index = step.Index,
        })
        if not result or not result.Success then
            return false
        end
        task.wait(JUMPS.Gap)
        step = self:Next()
    end
    return true
end

local ISLANDS = {
    BridgeReach = 4,
    BridgeSeconds = 90,
    PortalReach = 2,
    GateReach = 5,
    GateFront = 10,
    GateJumps = 5,
    UnlockSeconds = 15,
}

function Modules.Islands:List()
    local world = Modules.Data:World().Key
    return world == "Main" and Game.Islands.Islands or world == TRAVEL.Rift and Game.RiftIslands.Islands or {}
end

function Modules.Islands:Next()
    local best
    for name, island in self:List() do
        if not Modules.Data:HasIsland(name) and (not best or island.Order < best.Order) then
            best = {
                Name = name,
                Order = island.Order,
                Price = island.Price,
                Portal = island.PortalName,
            }
        end
    end
    return best
end

function Modules.Islands:Before(order)
    for name, island in self:List() do
        if island.Order == order - 1 then
            return name
        end
    end
    return Modules.Travel:Home()
end

function Modules.Islands:IsSaving()
    if not Modules.Control:IsOn("Islands") or not Modules.Data:HasBridge() then
        return false
    end
    local island = self:Next()
    return island ~= nil and Modules.Data:SecondsUntil(island.Price) < REBIRTH.IslandSeconds
end

function Modules.Islands:CanOpenRift()
    local rift = Game.Worlds.GetByKey(TRAVEL.Rift)
    local save = Modules.Data:Save()
    if not Game.RiftIslands or not rift.Unlock or Game.AirJumps:GetState().Maximum < ISLANDS.GateJumps or Modules.Data:World().Key ~= "Main" or Game.Worlds.IsUnlocked(save, rift) then
        return false
    end
    return Modules.Data:HasIsland(rift.Unlock.Island) and Modules.Data:Coins() >= rift.Unlock.Price
end

function Modules.Islands:OpenRift()
    if not Modules.Travel:To(TRAVEL.Home) then
        return false
    end
    local gate = workspace:WaitForChild("World2Portal", ISLANDS.UnlockSeconds)
    if not gate then
        return false
    end
    local front = flat(Modules.Character.Root.Position - positionOf(gate)).Unit * ISLANDS.GateFront
    if not Modules.Walk:Leap(positionOf(gate) + front, ISLANDS.GateReach) then
        return false
    end
    send("TimeRift", "UnlockRequested")
    return waitUntil(ISLANDS.UnlockSeconds, function()
        return Game.Worlds.IsUnlocked(Modules.Data:Save(), Game.Worlds.GetByKey(TRAVEL.Rift))
    end)
end

function Modules.Islands:CanFight()
    local save = Modules.Data:Save()
    return not Modules.Data:HasBridge() and Modules.Data:World().Key == "Main" and not Game.Intro.IsEarly(save) and Game.Steps.BridgeChallengeReady(save)
end

function Modules.Islands:Fight()
    if not Modules.Travel:To(TRAVEL.Home) then
        return false
    end
    local deadline = os.clock() + ISLANDS.BridgeSeconds
    while not Modules.Data:HasBridge() and os.clock() < deadline do
        local center = Game.Bridge.GetCenter()
        if Modules.Walk:Distance(center) > ISLANDS.BridgeReach + 2 and not Modules.Walk:To(center, ISLANDS.BridgeReach) then
            return false
        end
        if not Modules.Control:IsOn("Tap") then
            Modules.Tap:Step()
        end
        task.wait(TAP.Gap)
    end
    return Modules.Data:HasBridge()
end

function Modules.Islands:Portal(island)
    local isRift = Modules.Travel:IsRift(island.Name)
    local model
    if island.Order > 1 then
        local folder = isRift and workspace.World2 or workspace
        model = folder.NextPortals:FindFirstChild(island.Name)
    elseif isRift then
        local hub = Game.RiftIslands.Find(Game.RiftIslands.HubPath)
        model = hub and hub:FindFirstChild(island.Portal)
    else
        model = workspace.Portals.Portals:FindFirstChild(island.Portal)
    end
    return model and (model:FindFirstChild("Portal") or model)
end

function Modules.Islands:Buy()
    local island = self:Next()
    if not Modules.Travel:To(self:Before(island.Order)) then
        return false
    end
    local portal
    waitUntil(ISLANDS.UnlockSeconds, function()
        portal = self:Portal(island)
        return portal ~= nil and positionOf(portal) ~= nil
    end)
    if not portal or not Modules.Walk:To(positionOf(portal), ISLANDS.PortalReach) then
        return false
    end
    pause()
    send(Modules.Travel:IsRift(island.Name) and "TimeRiftIsland" or "Island", "IslandUnlockRequested", {
        Action = "Purchase",
        Island = island.Name,
    })
    return waitUntil(ISLANDS.UnlockSeconds, function()
        return Modules.Data:HasIsland(island.Name)
    end)
end

local HATCH = {
    Best = "Best",
    Range = 9.6,
    Reach = 7,
    MinReach = 4,
    CoinShare = 0.1,
    IncomeSeconds = 2,
    KeepFactor = 10,
    KeepSeconds = 15,
    EventPower = 1e9,
    AwaySeconds = 1800,
    Gap = 0.3,
    ResultSeconds = 12,
    DeleteRetry = 10,
    Amounts = {"1", "3", "8"},
    SecretRank = 7,
    Renderers = {
        {"HatchRenderer", "Play"},
        {"SecretHatchRenderer", "Play"},
        {"SecretHatchRenderer", "PlayReveal"},
    },
    Waits = {
        NeedsHatch8 = 5,
        NotEnoughCoins = 0.5,
        RateLimited = 0.5,
        Cancelled = 0.2,
    },
}

Modules.Hatch.Egg = HATCH.Best
Modules.Hatch.Amount = 3
Modules.Hatch.Deletes = {}
Modules.Hatch.SwitchedAt = os.clock()
Modules.Hatch.Sequence = 0
Modules.Hatch.NextAt = 0
Modules.Hatch.Speed = 1
Modules.Hatch.Opened = 0
Modules.Hatch.Answers = {}
Modules.Hatch.DeleteAt = -math.huge
Modules.Hatch.HideScope = Scope.new(Root)

function Modules.Hatch:IsUsable(name, egg)
    if name == "Test" or egg.Retired or egg.ShowcaseOnly or egg.Currency or type(egg.Price) ~= "number" or (egg.Zone or "Spawn") ~= "Spawn" then
        return false
    end
    if Game.EggTimer.GetRemaining(name) == 0 then
        return false
    end
    return egg.Island ~= nil or Game.Worlds.ForEgg(egg).Key ~= "Main" or workspace.Eggs:FindFirstChild(name) ~= nil
end

function Modules.Hatch:IsOpen(name)
    local egg = Game.Eggs[name]
    return self:IsUsable(name, egg) and Game.Worlds.ForEgg(egg).Key == Modules.Data:World().Key and Modules.Data:HasIsland(egg.Island)
end

function Modules.Hatch:Titles()
    local eggs = {}
    for name, egg in Game.Eggs do
        if type(egg) == "table" and self:IsUsable(name, egg) then
            table.insert(eggs, {
                Name = name,
                World = Game.Worlds.ForEgg(egg).Key,
                Price = egg.Price,
            })
        end
    end
    table.sort(eggs, function(a, b)
        if a.World ~= b.World then
            return a.World == "Main" or b.World ~= "Main" and a.World < b.World
        end
        return a.Price < b.Price
    end)
    local titles = {HATCH.Best}
    for _, egg in eggs do
        table.insert(titles, egg.Name)
    end
    return titles
end

function Modules.Hatch:Price(name)
    return Game.EggPrices.GetUnitPrice(Modules.Data:Save(), name, Game.Eggs[name].Price, LocalPlayer)
end

function Modules.Hatch:Limit()
    local save = Modules.Data:Save()
    local hasEight = Game.Perks.Has(save, "x8Egg") or Game.BoostValue.HasType(save, "OctoHatch") or workspace:GetAttribute("Event_OctoHatch_Active") == true
    return math.min(hasEight and self.Amount or math.min(self.Amount, 3), Modules.Data:Room())
end

function Modules.Hatch:Afford(name, budget)
    local save = Modules.Data:Save()
    for count = self:Limit(), 1, -1 do
        if Game.EggPrices.GetTotal(save, name, Game.Eggs[name].Price, count, LocalPlayer) <= budget then
            return count
        end
    end
    return 0
end

function Modules.Hatch:Budget()
    return math.max(Modules.Data:Coins() * HATCH.CoinShare, Modules.Data.Income * HATCH.IncomeSeconds)
end

function Modules.Hatch:BestEgg()
    local budget = self:Budget()
    local best = self.Kept
    if best and (not self:IsOpen(best) or self:Price(best) > budget * HATCH.KeepFactor or Modules.Data:SecondsUntil(self:Price(best)) > HATCH.KeepSeconds) then
        best = nil
    end
    for name, egg in Game.Eggs do
        local isBetter = type(egg) == "table" and self:IsOpen(name) and (not best or egg.Price > Game.Eggs[best].Price)
        if isBetter and self:Price(name) <= budget then
            best = name
        end
    end
    self.Kept = best
    return best
end

function Modules.Hatch:Choose()
    local coins = Modules.Data:Coins()
    if self.Egg ~= HATCH.Best then
        if Game.Eggs[self.Egg] and self:IsOpen(self.Egg) then
            return self.Egg, self:Afford(self.Egg, coins)
        end
        return nil, 0
    end
    local best = self:BestEgg()
    if not best then
        return nil, 0
    end
    return best, self:Afford(best, math.min(coins, math.max(self:Budget(), self:Price(best))))
end

function Modules.Hatch:Reach(name)
    if not Modules.Travel:To(Game.Eggs[name].Island or Modules.Travel:Home(), name) then
        return false
    end
    local model = workspace.Eggs:FindFirstChild(name)
    local center = Game.EggPlace.GetPosition(model) or positionOf(model)
    for _, reach in {HATCH.Reach, HATCH.MinReach} do
        if Modules.Walk:To(center, reach) and (center - Modules.Character.Root.Position).Magnitude <= HATCH.Range then
            return true
        end
    end
    return (center - Modules.Character.Root.Position).Magnitude <= HATCH.Range
end

function Modules.Hatch:HasEventTeam()
    local strong = 0
    for _, pet in Modules.Data:Save().Pets.Owned do
        strong += Modules.Pets:Worth(pet) >= HATCH.EventPower and 1 or 0
    end
    return strong >= Modules.Data:Save().Pets.EquipLimit
end

function Modules.Hatch:NeedsEvent()
    local isFree = Modules.Control.Auto and self.Egg == HATCH.Best and Modules.Data:World().Key == "Main"
    return isFree == true and Game.Steps.EventWorldOpen(Modules.Data:Save()) and not self:HasEventTeam()
end

function Modules.Hatch:IsEventDone()
    return (self.IsAway or Modules.Control.Auto and self.Egg == HATCH.Best) and Modules.Data:World().Key == TRAVEL.Event and self:HasEventTeam()
end

function Modules.Hatch:SwitchWorld()
    self.IsAway = Modules.Data:World().Key ~= TRAVEL.Event
    return Modules.Travel:To(self.IsAway and TRAVEL.Event or TRAVEL.Home)
end

function Modules.Hatch:TargetWorld()
    local save = Modules.Data:Save()
    local current = Modules.Data:World().Key
    local world
    if self.Egg ~= HATCH.Best then
        world = Game.Worlds.ForEgg(Game.Eggs[self.Egg])
    elseif Modules.Control.Auto and current ~= TRAVEL.Event then
        if current == TRAVEL.Rift and os.clock() - self.SwitchedAt > HATCH.AwaySeconds then
            return "Main"
        end
        world = Game.RiftIslands and Game.Worlds.GetByKey(TRAVEL.Rift)
    end
    if not world or not Game.Worlds.IsUnlocked(save, world) or world.Event and not Game.Steps.EventWorldOpen(save) then
        return current
    end
    return world.Key
end

function Modules.Hatch:EnterWorld()
    local world = self:TargetWorld()
    if not Modules.Travel:To(Modules.Travel:HomeOf(world)) then
        return false
    end
    self.SwitchedAt = os.clock()
    return true
end

function Modules.Hatch:Shown()
    return self.Egg ~= HATCH.Best and self.Egg or self:BestEgg() or self.LastShown
end

function Modules.Hatch:PetsOf(name)
    local pets = {}
    for pet, chance in Game.Eggs[name] and Game.Eggs[name].Pets or {} do
        local rarity = Game.Pets[pet] and Game.Pets[pet].Rarity or "Common"
        if Game.HatchRules.GetRank(rarity) < HATCH.SecretRank then
            table.insert(pets, {
                Name = pet,
                Title = `{pet}  ·  {rarity}`,
                Rank = Game.HatchRules.GetRank(rarity),
                Chance = chance,
            })
        end
    end
    table.sort(pets, function(a, b)
        if a.Rank ~= b.Rank then
            return a.Rank < b.Rank
        end
        return a.Chance > b.Chance
    end)
    return pets
end

function Modules.Hatch:IsDeleted(egg, pet)
    local chosen = self.Deletes[pet]
    if chosen == nil then
        local entries = (Modules.Data:Save().Eggs.AutoDelete or {})[egg] or {}
        return table.find(entries, pet) ~= nil
    end
    return chosen
end

function Modules.Hatch:ChooseDeletes(egg, titles)
    for _, pet in self:PetsOf(egg) do
        self.Deletes[pet.Name] = table.find(titles, pet.Title) ~= nil
    end
    for _, title in titles do
        local pet = string.match(title, "^(.-)  ·  ")
        if pet then
            self.Deletes[pet] = true
        end
    end
end

function Modules.Hatch:ApplyDeletes(name)
    local save = Modules.Data:Save()
    if os.clock() - self.DeleteAt < HATCH.DeleteRetry or Game.Intro.ProtectBasicHatch(save, name) then
        return
    end
    local entries = table.clone((save.Eggs.AutoDelete or {})[name] or {})
    local hasChanged = false
    for _, pet in self:PetsOf(name) do
        local index = table.find(entries, pet.Name)
        local isWanted = self:IsDeleted(name, pet.Name)
        if isWanted and not index then
            table.insert(entries, pet.Name)
            hasChanged = true
        elseif index and not isWanted then
            table.remove(entries, index)
            hasChanged = true
        end
    end
    if not hasChanged then
        return
    end
    self.DeleteAt = os.clock()
    send("Egg", "AutoDeleteRequested", {
        Egg = name,
        Entries = entries,
        Below = (save.Eggs.AutoDeleteBelow or {})[name] or 0,
    })
end

function Modules.Hatch:Open()
    local name, count = self:Choose()
    if not name or count < 1 then
        return false
    end
    if not self:Reach(name) then
        return false
    end
    self:ApplyDeletes(name)
    local wait = math.max(self.NextAt - os.clock(), (workspace:GetAttribute("TS2AutoOpenHeldUntil") or 0) - now())
    task.wait(math.clamp(wait, 0, HATCH.ResultSeconds))
    self.Sequence += 1
    local sequence = self.Sequence
    local sentAt = os.clock()
    send("Egg", "EggHatchRequested", {
        Egg = name,
        Count = count,
        Auto = true,
        Seq = sequence,
    })
    waitUntil(HATCH.ResultSeconds, function()
        return self.Answers[sequence] ~= nil
    end)
    local answer = self.Answers[sequence]
    table.clear(self.Answers)
    if not answer then
        return false
    end
    if answer.Success then
        self.Speed = answer.Speed or self.Speed
        self.NextAt = sentAt + Game.Reveal.ShortestReveal(self.Speed, #answer.Pets) + HATCH.Gap
        return true
    end
    self.NextAt = os.clock() + (HATCH.Waits[answer.Error] or 2)
    return HATCH.Waits[answer.Error] ~= nil
end

function Modules.Hatch:SetHidden(hidden)
    self.HideScope:Clean()
    if not hidden then
        return
    end
    for _, entry in HATCH.Renderers do
        local renderer = loadModule("Modules/Client/Pets/" .. entry[1])
        local original = renderer and renderer[entry[2]]
        if original then
            renderer[entry[2]] = function(...)
                local done = select(select("#", ...), ...)
                if type(done) == "function" then
                    task.defer(done)
                end
            end
            self.HideScope:Add(function()
                renderer[entry[2]] = original
            end)
        end
    end
    local cutscenes = loadModule("Modules/Client/Pets/SecretHatchCutscenes")
    if cutscenes then
        local original = cutscenes.Has
        cutscenes.Has = function()
            return false
        end
        self.HideScope:Add(function()
            cutscenes.Has = original
        end)
    end
end

local PETS = {
    EquipGap = 15,
    FullShare = 0.8,
    GoalShare = 0.6,
    Batch = 100,
    DeleteGap = 5,
    SafeRank = 4,
    Team = {
        Coins = "Clicks",
        Gems = "Gems",
        Luck = "Luck",
    },
    TeamTitles = {"Coins", "Gems", "Luck"},
    FeedInterval = 3,
}

Modules.Pets.Team = "Coins"
Modules.Pets.Selected = {}
Modules.Pets.EquipAt = -math.huge
Modules.Pets.DeleteAt = -math.huge

function Modules.Pets:EquipBest()
    local save = Modules.Data:Save()
    local state = `{Modules.Data:World().Key}{self.Team}{Modules.Hatch.Opened}{Modules.Craft.Made}{save.Pets.EquipLimit}`
    if state == self.EquipState or os.clock() - self.EquipAt < PETS.EquipGap or Game.Intro.IsPending(save) then
        return
    end
    self.EquipState = state
    self.EquipAt = os.clock()
    send("Pet", "PetActionRequested", {
        Action = "EquipBest",
        Mode = PETS.Team[self.Team],
    })
end

function Modules.Pets:Worth(pet)
    return tonumber(pet.Power) or 0
end

function Modules.Pets:Delete()
    local save = Modules.Data:Save()
    local count, limit = Modules.Data:PetCount(), save.Pets.StorageLimit
    if count < limit * PETS.FullShare or os.clock() - self.DeleteAt < PETS.DeleteGap then
        return
    end
    self.DeleteAt = os.clock()
    local kept = Game.Spare.Kept(save)
    local spare = {}
    for id, pet in save.Pets.Owned do
        if self.Selected[pet.Rarity] and Game.Spare.IsSpare(id, pet, "Normal", kept, false) then
            table.insert(spare, {
                Id = id,
                Rank = Game.HatchRules.GetRank(pet.Rarity),
                Worth = self:Worth(pet),
            })
        end
    end
    table.sort(spare, function(a, b)
        if a.Rank ~= b.Rank then
            return a.Rank < b.Rank
        end
        return a.Worth < b.Worth
    end)
    local ids = {}
    for index = 1, math.min(#spare, PETS.Batch, math.ceil(count - limit * PETS.GoalShare)) do
        table.insert(ids, spare[index].Id)
    end
    if #ids > 0 then
        send("Pet", "PetActionRequested", {
            Action = "Delete",
            PetIds = ids,
            Batch = 1,
        })
    end
end

function Modules.Pets:Feed()
    local save = Modules.Data:Save()
    if not Game.Levels or not Game.TreatXP or not Game.Levels.LevelingUnlocked(save) then
        return
    end
    for item, count in save.Items.Owned do
        local treat = type(count) == "number" and count > 0 and Game.Items.Get(item)
        if treat and type(treat.XP) == "number" then
            local best, bestBonus = nil, 0
            for _, id in save.Pets.Equipped do
                local pet = save.Pets.Owned[id]
                if pet and (pet.Level or 1) < Game.Levels.GetMaxLevel(pet.Rarity) then
                    local bonus = Game.TreatXP.GetModifier(treat, pet)
                    if bonus > bestBonus then
                        best, bestBonus = id, bonus
                    end
                end
            end
            if best then
                local pet = save.Pets.Owned[best]
                local missing = Game.TreatXP.GetXPToLevel(pet, Game.Levels.GetMaxLevel(pet.Rarity))
                pause()
                ask("Item", "UseOnPet", {
                    Item = item,
                    PetId = best,
                    Amount = math.clamp(Game.TreatXP.GetAmountFor(treat, pet, missing), 1, count),
                })
                return
            end
        end
    end
end

local CRAFT = {
    Interval = 60,
    Gap = 1.1,
    Reach = 3,
    Burst = 20,
    Kinds = {
        {
            Title = "Golden",
            Machine = "Golden",
            Pad = "Golden",
        },
        {
            Title = "Diamond",
            Machine = "Diamond",
            Pad = "Diamond",
            Island = "Crystal Cave",
        },
        {
            Title = "Rainbow",
            Machine = "Shiny",
            Pad = "Rainbow",
            Island = "Shadow Realm",
        },
    },
    Titles = {"Golden", "Diamond", "Rainbow"},
}

Modules.Craft.Selected = {}
Modules.Craft.Made = 0
Modules.Craft.NextAt = {}

function Modules.Craft:Needed(kind)
    local config = Game.Machines[kind.Machine]
    if not config.Chances then
        return #config.Durations + 1
    end
    local save = Modules.Data:Save()
    for count, chance in config.Chances do
        if Game.EnchantValue.ApplyCraftChance(save, chance) >= 100 then
            return count
        end
    end
    return #config.Chances
end

function Modules.Craft:Groups(kind)
    local save = Modules.Data:Save()
    local kept, source = Game.Spare.Kept(save), Game.Machines[kind.Machine].SourceTier
    local needed = self:Needed(kind)
    local names, groups = {}, {}
    for id, pet in save.Pets.Owned do
        if Game.Spare.IsSpare(id, pet, source, kept, false) then
            local list = names[pet.Name] or {}
            names[pet.Name] = list
            table.insert(list, id)
            if #list == needed then
                table.insert(groups, list)
                names[pet.Name] = nil
            end
        end
    end
    return groups
end

function Modules.Craft:Finished()
    local done = {}
    for id, craft in (Modules.Data:Save().Machines.Shiny or {}).Queue or {} do
        if (craft.EndTime or math.huge) <= now() then
            table.insert(done, craft.Id or id)
        end
    end
    return done
end

function Modules.Craft:FreePods()
    local used = 0
    for _ in (Modules.Data:Save().Machines.Shiny or {}).Queue or {} do
        used += 1
    end
    return Game.Pods.Count(Modules.Data:Save()) - used
end

function Modules.Craft:Pick()
    if not Game.Machines or not Game.Spare or not Game.EnchantValue or Modules.Data:World().Key ~= "Main" then
        return nil
    end
    for _, kind in CRAFT.Kinds do
        if self.Selected[kind.Title] and Modules.Data:HasIsland(kind.Island) and os.clock() >= (self.NextAt[kind.Title] or 0) then
            local isShiny = kind.Machine == "Shiny"
            if isShiny and #self:Finished() > 0 or #self:Groups(kind) > 0 and (not isShiny or self:FreePods() > 0) then
                return kind
            end
        end
    end
    return nil
end

function Modules.Craft:Run()
    local kind = self:Pick()
    if not kind then
        return false
    end
    self.NextAt[kind.Title] = os.clock() + CRAFT.Interval
    if not Modules.Travel:ToPad(kind.Pad, kind.Island or TRAVEL.Home, CRAFT.Reach) then
        return false
    end
    if kind.Machine == "Shiny" then
        for _, id in self:Finished() do
            send("Machine", "MachineCraftRequested", {
                Machine = "Shiny",
                Action = "Claim",
                CraftId = id,
            })
            task.wait(CRAFT.Gap)
        end
    end
    for index, ids in self:Groups(kind) do
        if index > CRAFT.Burst or kind.Machine == "Shiny" and self:FreePods() < 1 then
            break
        end
        send("Machine", "MachineCraftRequested", {
            Machine = kind.Machine,
            Action = kind.Machine == "Shiny" and "Start" or "Craft",
            PetIds = ids,
        })
        task.wait(CRAFT.Gap)
    end
    Modules.Walk:CloseMenus()
    return true
end

local ENCHANT = {
    Island = "Shadow Realm",
    Pad = "Enchant",
    Reach = 3,
    Retry = 20,
}

Modules.Enchant.Selected = {}
Modules.Enchant.NextAt = 0

function Modules.Enchant:Titles()
    local titles = {}
    for name in Game.Enchants and Game.Enchants.Enchants or {} do
        if Game.Enchants.IsFilterable(name) then
            table.insert(titles, name)
        end
    end
    table.sort(titles)
    return titles
end

function Modules.Enchant:Target()
    local save = Modules.Data:Save()
    for _, id in save.Pets.Equipped do
        local pet = save.Pets.Owned[id]
        if pet and not Game.Enchants.AutoMatch(self.Selected, pet.Enchant, pet.Enchant2) and not Game.Enchants.IsProtected(pet.Enchant) then
            if Game.Enchants.WithinAutoShare(Game.Enchants.GetRollPrice(pet), save.Currencies.Gems) then
                return id, pet
            end
        end
    end
    return nil
end

function Modules.Enchant:IsReady()
    if not Game.Enchants or not next(self.Selected) or os.clock() < self.NextAt or not Modules.Data:HasIsland(ENCHANT.Island) then
        return false
    end
    if LocalPlayer:GetAttribute("EnchantHeldState") == "Done" then
        return true
    end
    return LocalPlayer:GetAttribute("EnchantAutoPet") == nil and self:Target() ~= nil
end

function Modules.Enchant:Run()
    self.NextAt = os.clock() + ENCHANT.Retry
    if not Modules.Travel:ToPad(ENCHANT.Pad, ENCHANT.Island, ENCHANT.Reach) then
        return false
    end
    if LocalPlayer:GetAttribute("EnchantHeldState") == "Done" then
        ask("Enchant", "Claim")
        pause()
    end
    local id, pet = self:Target()
    if not id then
        return true
    end
    local filters = {}
    for name in self.Selected do
        table.insert(filters, name)
    end
    ask("Enchant", "SetFilters", filters)
    pause()
    local result = ask("Enchant", "AutoStart", {
        PetId = id,
        Slot = 1,
        Replace = pet.Enchant,
    })
    if not result or not result.Success then
        return false
    end
    waitUntil(ENCHANT.Retry * 6, function()
        return LocalPlayer:GetAttribute("EnchantAutoPet") == nil or not Modules.Control.Switches.Enchant
    end)
    if LocalPlayer:GetAttribute("EnchantAutoPet") ~= nil then
        ask("Enchant", "AutoStop")
        pause()
    end
    ask("Enchant", "Claim")
    return true
end

local BOOSTS = {
    Interval = 5,
    MinSeconds = 5,
    Retry = 60,
    TotemInterval = 15,
    TotemLimit = 5,
    TotemAhead = 4,
    Granted = {
        FriendBoost = true,
        LuckyEggs = true,
        MidasTouch = true,
        Speed = true,
        SugarRush = true,
    },
    GrantedNames = {
        ["Click Storm"] = true,
        ["Ducky Frenzy"] = true,
        ["Golden Rush"] = true,
    },
    HatchOnly = {
        GoldenHatch = true,
        HatchLevel = true,
        HatchSpeed = true,
        Luck = true,
        OctoHatch = true,
        SecretLuck = true,
        ShinyMutation = true,
        Gingerbread = true,
    },
    Blessings = {
        Luck = "Luck",
        Golden = "Golden",
        Coins = "AutoClicker",
    },
    BlessingTitles = {"Luck", "Golden", "Coins"},
    ShrineReach = 12,
}

Modules.Boosts.Selected = {}
Modules.Boosts.Blessing = "Luck"
Modules.Boosts.UsedAt = {}
Modules.Boosts.TotemAt = -math.huge

function Modules.Boosts:IsUsable(name, boost)
    return not BOOSTS.Granted[boost.Type] and not BOOSTS.GrantedNames[name] and boost.Type ~= "EnchantAnimSpeed"
end

function Modules.Boosts:Titles()
    local titles = {}
    for name, boost in Game.Boosts.Definitions do
        if self:IsUsable(name, boost) then
            table.insert(titles, name)
        end
    end
    table.sort(titles)
    return titles
end

function Modules.Boosts:Drink()
    local save = Modules.Data:Save()
    for name, count in save.Boosts do
        local boost = Game.Boosts.Definitions[name]
        local left = (save.ActiveBoosts or {})[name]
        local isActive = type(left) == "number" and left > BOOSTS.MinSeconds
        local isWanted = boost and self.Selected[name] and count > 0 and self:IsUsable(name, boost)
        if isWanted and BOOSTS.HatchOnly[boost.Type] then
            isWanted = Modules.Control:IsOn("Hatch") and (boost.Type ~= "HatchLevel" or Modules.Data:HasBridge())
        end
        if isWanted and not isActive and os.clock() - (self.UsedAt[name] or -math.huge) > BOOSTS.Retry then
            self.UsedAt[name] = os.clock()
            pause()
            ask("Boost", "Use", name)
            return
        end
    end
end

function Modules.Boosts:PlaceTotem()
    if not Game.Totems or os.clock() - self.TotemAt < BOOSTS.TotemInterval or not Modules.Character:IsAlive() then
        return
    end
    local owned = {}
    for name in Game.Totems do
        if Modules.Data:Owned(name) > 0 then
            table.insert(owned, name)
        end
    end
    if #owned == 0 then
        return
    end
    self.TotemAt = os.clock()
    local placed, count = {}, 0
    for _, totem in ask("Item", "GetActiveTotems") or {} do
        if type(totem) == "table" and (totem.ExpiresAt or math.huge) > now() then
            local range = Game.Totems[totem.TotemName] and Game.Totems[totem.TotemName].Range or 0
            local isNear = typeof(totem.Position) == "Vector3" and (totem.Position - Modules.Character.Root.Position).Magnitude < range
            placed[totem.TotemName] = placed[totem.TotemName] or isNear
            count += totem.OwnerId == LocalPlayer.UserId and 1 or 0
        end
    end
    for _, name in owned do
        if not placed[name] and count < BOOSTS.TotemLimit then
            local root = Modules.Character.Root
            local spot = root.Position + flat(root.CFrame.LookVector) * BOOSTS.TotemAhead
            ask("Item", "PlaceTotem", {
                TotemName = name,
                Position = Vector3.new(spot.X, root.Position.Y - 3, spot.Z),
            })
            return
        end
    end
end

function Modules.Boosts:EquipRing()
    local mastery = Modules.Data:Save().Mastery
    if not Game.Relics or not mastery then
        return
    end
    local best
    for _, name in Game.Relics.Order do
        if mastery.RelicInventory and mastery.RelicInventory[name] then
            local isWanted = not best or name == "HolyGrail" or name == (Modules.Control:IsOn("Hatch") and "HatchRing" or "TapRing")
            best = isWanted and name or best
        end
    end
    if best and best ~= mastery.EquippedRelic then
        ask("Mastery", "EquipRelic", {
            Name = best,
        })
    end
end

function Modules.Boosts:ShrineSpot()
    for _, place in Game.Shrine and Game.Shrine.Locations or {} do
        if Modules.Data:HasIsland(place.Island) and Game.Islands.Islands[place.Island] then
            return place.Island
        end
    end
    return nil
end

function Modules.Boosts:NeedsBlessing()
    return Modules.Data:World().Key == "Main" and LocalPlayer:GetAttribute("ShrineBlessing") == nil and self:ShrineSpot() ~= nil
end

function Modules.Boosts:Bless()
    if not Modules.Travel:To(self:ShrineSpot()) then
        return false
    end
    local shrine = Game.Shrine.FindShrine(Modules.Character.Root.Position)
    if not shrine or not Modules.Walk:To(positionOf(shrine), BOOSTS.ShrineReach) then
        return false
    end
    pause()
    local result = ask("Shrine", "Choose", BOOSTS.Blessings[self.Blessing])
    return result ~= nil and result.Success == true
end

local GAMES = {
    DigReach = 3,
    DigLead = 0.25,
    ArenaCooldown = 1800,
    ArenaSeconds = 1200,
    ArenaIsland = "Mushroom",
    ArenaReach = 2,
    AttackGap = 0.16,
    CriticalGap = 6,
    DropSeconds = 1.2,
    LeaveSeconds = 2,
}

Modules.Games.DigAt = 0
Modules.Games.ArenaAt = 0
Modules.Games.Opponents = {}
Modules.Games.Drops = {}

function Modules.Games:IsDigReady()
    if not Game.Dig or not Game.DigPlace or not Modules.Data:HasIsland("Autumn") or Modules.Data:World().Key ~= "Main" or os.clock() < self.DigAt then
        return false
    end
    return Game.Dig.Allowance(Modules.Data:Save().Digging, now()) > 0
end

function Modules.Games:PlayDig()
    self.DigAt = os.clock() + 10
    if not Modules.Travel:To("Autumn") then
        return false
    end
    local site = Game.DigPlace.GetSite()
    local zone = site and site:FindFirstChild("DigZone")
    if not zone or not Modules.Walk:To(positionOf(zone), GAMES.DigReach) then
        return false
    end
    pause()
    local state = ask("Dig", "Begin")
    local deadline = os.clock() + Game.Dig.SessionTimeout
    while state and state.Round and not state.Complete and os.clock() < deadline do
        local round = state.Round
        local startAt = math.max(now() + GAMES.DigLead, round.Epoch)
        local target, closest = startAt, math.huge
        for step = 0, 400 do
            local distance = math.abs(Game.Dig.Cursor(round, startAt + step * 0.005) - round.Center)
            if distance < closest then
                target, closest = startAt + step * 0.005, distance
            end
        end
        task.wait(math.max(0, target - now()))
        state = ask("Dig", "Hit", state.Id, round.Sequence, now())
    end
    if state and not state.Complete and state.Id then
        ask("Dig", "Cancel", state.Id)
    end
    self.DigAt = 0
    return state ~= nil and state.Complete == true
end

function Modules.Games:IsArenaReady()
    if not Game.Arena or not Modules.Data:HasIsland(GAMES.ArenaIsland) or Modules.Data:World().Key ~= "Main" or os.clock() < self.ArenaAt then
        return false
    end
    local save = Modules.Data:Save().Colosseum
    return save ~= nil and (save.PendingReward ~= nil or (save.Cooldown or 0) + GAMES.ArenaCooldown <= now())
end

function Modules.Games:ClaimRing()
    local save = Modules.Data:Save().Colosseum
    local pending = save.PendingReward
    if not pending then
        return
    end
    local function worth(ring)
        local total = 0
        for _, boost in ring and ring.Boosts or {} do
            total += tonumber(boost.Value) or 0
        end
        return total
    end
    ask("Colosseum", "ClaimMinigameReward", worth(pending.NewRelic) > worth(save.Relic) and "replace" or "keep")
end

function Modules.Games:Urgent()
    local best
    for id, opponent in self.Opponents do
        if not opponent.Golden and (not best or opponent.ArrivalTime < self.Opponents[best].ArrivalTime) then
            best = id
        end
    end
    return best
end

function Modules.Games:Strike(id, name)
    local result = ask("Colosseum", name, id)
    local opponent = self.Opponents[id]
    if type(result) ~= "table" then
        self.Opponents[id] = nil
        return
    end
    if result.Drop then
        self:AddDrop(result.Drop)
    end
    if opponent and result.NewArrivalTime then
        opponent.ArrivalTime = result.NewArrivalTime
    end
    if result.Defeated or result.Error or (result.Health or 1) <= 0 then
        self.Opponents[id] = nil
    end
end

function Modules.Games:AddDrop(drop)
    if type(drop) == "table" and drop.Id then
        self.Drops[drop.Id] = os.clock() + GAMES.DropSeconds + math.random() * 0.5
    end
end

function Modules.Games:CollectDrops()
    for id, readyAt in self.Drops do
        if os.clock() >= readyAt then
            self.Drops[id] = nil
            local result = ask("Colosseum", "CollectDrop", id)
            for _, opponent in self.Opponents do
                opponent.ArrivalTime += type(result) == "table" and result.Shift or 0
            end
            return
        end
    end
end

function Modules.Games:PlayArena()
    self.ArenaAt = os.clock() + 60
    self:ClaimRing()
    if not Modules.Travel:To(GAMES.ArenaIsland) then
        return false
    end
    local entrance = Game.Arena.GetEntrance()
    if not entrance or not Modules.Walk:To(entrance.Position, GAMES.ArenaReach) then
        return false
    end
    table.clear(self.Opponents)
    table.clear(self.Drops)
    self.IsArenaOver = false
    pause()
    local result = ask("Colosseum", "StartWaveDefense")
    if type(result) ~= "table" or result.OnCooldown or result.Error then
        return false
    end
    Modules.Control.Session:Add(function()
        if not self.IsArenaOver then
            self.IsArenaOver = true
            task.spawn(pcall, ask, "Colosseum", "EndWaveDefense")
        end
    end)
    local deadline, criticalAt = os.clock() + GAMES.ArenaSeconds, os.clock() + GAMES.CriticalGap
    while not self.IsArenaOver and os.clock() < deadline do
        local target = self:Urgent()
        if target then
            local isCritical = os.clock() >= criticalAt
            if isCritical then
                criticalAt = os.clock() + GAMES.CriticalGap + math.random() * 2
            end
            self:Strike(target, isCritical and "CriticalAttackOpponent" or "AttackOpponent")
        end
        self:CollectDrops()
        task.wait(GAMES.AttackGap)
    end
    if not self.IsArenaOver then
        self.IsArenaOver = true
        ask("Colosseum", "EndWaveDefense")
    end
    task.wait(GAMES.LeaveSeconds)
    ask("Colosseum", "ReturnFromArena")
    self:ClaimRing()
    return true
end

function Modules.Games:Start()
    listen("Colosseum", "WaveDefenseOpponentSpawned", function(opponent)
        opponent.ArrivalTime = opponent.ArrivalTime or math.huge
        self.Opponents[opponent.Id] = opponent
    end)
    listen("Colosseum", "WaveDefenseOpponentDefeated", function(result)
        self.Opponents[result.OpponentId] = nil
        self:AddDrop(result.Drop)
    end)
    listen("Colosseum", "WaveDefensePetShot", function(result)
        self:AddDrop(result.Drop)
        if result.Defeated then
            self.Opponents[result.Id] = nil
        end
    end)
    listen("Colosseum", "WaveDefenseHeartLost", function(result)
        self.Opponents[result.OpponentId] = nil
    end)
    listen("Colosseum", "WaveDefenseGameOver", function()
        self.IsArenaOver = true
    end)
end

local REWARDS = {
    Codes = {"SLEIGH", "MERRYCHRISTMAS", "STEAM", "PIRATE"},
    Titles = {"Quests", "Pet Index", "Offline Earnings", "Winter Pass", "Leaderboard", "Gifts", "Codes", "Lucky Ducky", "Tap Chests", "Shiny Stars"},
    Interval = 5,
    Retry = 60,
    CodeGap = 8,
    LeaderboardGap = 600,
    ChestReach = 4,
    ChestDepth = 10,
    ChestGap = 5,
    ChestSeconds = 4,
    StarReach = 4,
    StarHeight = 15,
    Tiers = {"Normal", "Golden", "Diamond", "Shiny"},
}

Modules.Rewards.Selected = {}
Modules.Rewards.Sent = {}
Modules.Rewards.Lost = {}
Modules.Rewards.Tried = {}

function Modules.Rewards:Once(key, seconds)
    if os.clock() - (self.Sent[key] or -math.huge) < (seconds or REWARDS.Retry) then
        return false
    end
    self.Sent[key] = os.clock()
    pause()
    return true
end

function Modules.Rewards:Codes()
    if self.CodeList then
        return self.CodeList
    end
    local codes, known = table.clone(REWARDS.Codes), selected(REWARDS.Codes)
    local function read(text)
        if type(text) == "string" and string.find(string.lower(text), "code", 1, true) then
            for code in string.gmatch(text, "%f[%w]([%u%d]+)%f[%W]") do
                if #code >= 4 and string.find(code, "%u") and not known[code] then
                    known[code] = true
                    table.insert(codes, code)
                end
            end
        end
    end
    for _, update in Game.Updates.Updates do
        for _, entry in update.List or {} do
            read(entry.Text)
        end
        for _, entry in update.Features or {} do
            read(entry.Name)
        end
    end
    self.CodeList = codes
    return codes
end

function Modules.Rewards:HasTier(egg, tier)
    local index = Modules.Data:Save().Pets
    for name in egg.Pets do
        local isFound = tier == "Normal" and (index.Index or {})[name] or (index.IndexTiers or {})[`{name}_{tier}`]
        if not isFound then
            return false
        end
    end
    return true
end

Modules.Rewards.Claims = {
    ["Quests"] = function(self)
        local save = Modules.Data:Save()
        local ready = {}
        for id, quest in save.Quests do
            local config = Game.Quests.Definitions[id]
            if config and config.AutoClaim ~= true and type(quest) == "table" and quest.Claimed ~= true then
                local isDone = quest.Completed or (quest.Amount or 0) >= config.Goal
                if isDone and Game.QuestRules.IsShown(save, id) then
                    table.insert(ready, id)
                end
            end
        end
        if #ready > 0 and self:Once("Quests", 20) then
            ask("Quest", "ClaimAllQuests", {
                Quests = ready,
            })
        end
    end,
    ["Pet Index"] = function(self)
        local claimed = Modules.Data:Save().Pets.IndexRewards or {}
        for name, rewards in Game.IndexRewards do
            local egg = Game.Eggs[name]
            for _, tier in egg and egg.Pets and REWARDS.Tiers or {} do
                local isOpen = type(rewards[tier]) == "number" and not (claimed[name] or {})[tier]
                if isOpen and self:HasTier(egg, tier) and self:Once("Index" .. name) then
                    send("PetIndex", "RewardClaimRequested", name)
                    return
                end
            end
        end
    end,
    ["Offline Earnings"] = function(self)
        if Game.Offline.IsGrant(Modules.Data:Save().Offline.Pending) and self:Once("Offline") then
            ask("OfflineRewards", "Claim")
        end
    end,
    ["Winter Pass"] = function(self)
        if not Game.Pass.IsActive(now()) then
            return
        end
        local state = Game.Pass.State(Modules.Data:Save())
        for level = 1, math.min(Game.Pass.Level(state.XP), Game.Pass.MaxLevel) do
            if #Game.Pass.Claimable(state, level) > 0 and self:Once("Pass" .. level) then
                ask("SeasonPass", "Claim", level)
                return
            end
        end
    end,
    ["Leaderboard"] = function(self)
        if not self:Once("Leaderboard", REWARDS.LeaderboardGap) then
            return
        end
        for _, reward in ask("Leaderboard", "GetPendingRewards") or {} do
            if type(reward) == "table" and reward.LeaderboardId then
                pause()
                ask("Leaderboard", "ClaimReward", reward.LeaderboardId)
            end
        end
    end,
    ["Gifts"] = function(self)
        for name in Game.Gifts.Pools do
            if Modules.Data:Owned(name) > 0 and self:Once("Gifts", 10) then
                ask("Gift", "OpenGift", {
                    Gift = name,
                    Amount = 1,
                })
                return
            end
        end
    end,
    ["Codes"] = function(self)
        for _, code in self:Codes() do
            if not self.Tried[code] and self:Once("Codes", REWARDS.CodeGap) then
                self.Tried[code] = true
                ask("Code", "Redeem", code)
                return
            end
        end
    end,
}

function Modules.Rewards:Step()
    if Game.Intro.IsPending(Modules.Data:Save()) then
        return
    end
    for title, claim in self.Claims do
        if self.Selected[title] then
            Modules.Errors:Guard(title, claim, self)
        end
    end
end

function Modules.Rewards:Chest()
    if not Game.Chests or not self.Selected["Tap Chests"] then
        return nil
    end
    local save = Modules.Data:Save()
    for id, chest in Game.Chests.Chests do
        local isHere = chest.Island and (chest.World or "Main") == Modules.Data:World().Key and Modules.Data:HasIsland(chest.Island)
        if isHere and Game.Chests.GetReadyAt(save, id) <= now() and os.clock() >= (self.Lost[id] or 0) then
            return id, chest
        end
    end
    return nil
end

function Modules.Rewards:OpenChest()
    local id, chest = self:Chest()
    if not id then
        return false
    end
    self.Lost[id] = os.clock() + REWARDS.Retry * 5
    if not Modules.Travel:To(chest.Island) then
        return false
    end
    local model
    waitUntil(REWARDS.CodeGap, function()
        for _, instance in Services.CollectionService:GetTagged("TapChest") do
            if instance:GetAttribute("TapChestId") == id and instance:IsDescendantOf(workspace) then
                model = instance
            end
        end
        return model ~= nil
    end)
    local front = model and model:GetAttribute("TapChestFront")
    local size = model and model:GetAttribute("TapChestSize")
    local depth = typeof(size) == "Vector3" and size.Z / 2 or REWARDS.ChestDepth
    local goal = typeof(front) == "CFrame" and front.Position + front.LookVector * (depth + REWARDS.ChestGap) or model and positionOf(model)
    if not goal or not Modules.Walk:To(goal, REWARDS.ChestReach) then
        return false
    end
    task.wait(REWARDS.ChestSeconds)
    local result = ask("TapChest", "Claim", id)
    return result ~= nil and result.Success == true
end

function Modules.Rewards:Star()
    if not Game.Stars or not self.Selected["Shiny Stars"] or Modules.Data:World().Key ~= "Main" then
        return nil
    end
    local found = (Modules.Data:Save().ShinyStars or {}).Found or {}
    for _, star in Game.Stars.Stars do
        local isHere = star.Island == "Spawn" or Game.Islands.Islands[star.Island] ~= nil and Modules.Data:HasIsland(star.Island)
        if not found[star.Id] and isHere and not self.Lost[star.Id] then
            return star
        end
    end
    return nil
end

function Modules.Rewards:TakeStar()
    local star = self:Star()
    if not star then
        return false
    end
    self.Lost[star.Id] = math.huge
    if not Modules.Travel:To(star.Island) then
        self.Lost[star.Id] = nil
        return false
    end
    local model = workspace.ShinyStars:WaitForChild(star.Id, REWARDS.CodeGap)
    local center = model and (model:GetAttribute("ShinyStarCenter") or positionOf(model))
    if not center or math.abs(center.Y - Modules.Character.Root.Position.Y) > REWARDS.StarHeight then
        return false
    end
    if not Modules.Walk:To(center, REWARDS.StarReach) then
        return false
    end
    local result = ask("ShinyStar", "Collect", star.Id)
    return result ~= nil and result.Success == true
end

function Modules.Rewards:Start()
    listen("LuckyDucky", "Spawn", function(duck)
        if Modules.Control:IsOn("Claim") and self.Selected["Lucky Ducky"] then
            task.wait(1 + math.random() * 2)
            ask("LuckyDucky", "Claim", duck.Id)
        end
    end)
end

local WEBHOOK = {
    Interval = 2,
    Limit = 30,
    Retry = 5,
    Colors = {
        Common = 0xFFFFFF,
        Rare = 0x3498DB,
        Epic = 0x9B59B6,
        Legendary = 0xF1C40F,
        Mythical = 0xE74C3C,
    },
}

Modules.Webhook.Url = ""
Modules.Webhook.UserId = ""
Modules.Webhook.Selected = {}
Modules.Webhook.Queue = {}
Modules.Webhook.NextAt = 0

function Modules.Webhook:IsValid()
    return string.match(self.Url, "^https://discord%.com/api/webhooks/%d+/[%w_%-]+$") ~= nil
        or string.match(self.Url, "^https://discordapp%.com/api/webhooks/%d+/[%w_%-]+$") ~= nil
end

function Modules.Webhook:Push(embed)
    embed.footer = {
        text = "Sent by Silence",
    }
    embed.timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
    local hasUser = self.UserId ~= ""
    if #self.Queue >= WEBHOOK.Limit then
        table.remove(self.Queue, 1)
    end
    table.insert(self.Queue, {
        content = hasUser and `<@{self.UserId}>` or "",
        allowed_mentions = {
            parse = {},
            users = hasUser and {self.UserId} or {},
        },
        embeds = {embed},
    })
end

function Modules.Webhook:Report(egg, pets)
    local fields, color = {}, nil
    for _, pet in pets do
        if self.Selected[pet.Rarity] then
            color = color or WEBHOOK.Colors[pet.Rarity] or WEBHOOK.Colors.Mythical
            local tier = pet.Tier == "Shiny" and "Rainbow" or pet.Tier or "Normal"
            table.insert(fields, {
                name = pet.Name,
                value = `{tier}, {pet.Rarity}, 1 in {Modules.Format.Number(pet.OneIn or 1)}`,
                inline = true,
            })
        end
    end
    if #fields > 0 then
        self:Push({
            title = `Hatched from the {egg} Egg`,
            color = color,
            fields = fields,
        })
    end
end

function Modules.Webhook:Step()
    if #self.Queue == 0 or os.clock() < self.NextAt or not self:IsValid() then
        return
    end
    local send = request or http_request or syn and syn.request
    assert(send, "Your executor cannot send webhooks")
    local response = send({
        Url = self.Url,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json",
        },
        Body = Services.HttpService:JSONEncode(self.Queue[1]),
    })
    local status = response and tonumber(response.StatusCode) or 0
    if status == 429 then
        self.NextAt = os.clock() + WEBHOOK.Retry
        return
    end
    table.remove(self.Queue, 1)
    assert(status >= 200 and status < 300, `Webhook answered {status}`)
end

function Modules.Hatch:Start()
    listen("Egg", "EggHatchResult", function(result)
        if result.Seq then
            self.Answers[result.Seq] = result
        end
        if result.Success then
            self.Opened += #result.Pets
            if Modules.Control.Switches.Webhook then
                Modules.Webhook:Report(result.Egg, result.Pets)
            end
        end
    end)
    listen("Machine", "MachineCraftResult", function(result)
        Modules.Craft.Made += result.Success and result.Crafted and (tonumber(result.Crafted) or 1) or 0
    end)
    listen("Rebirth", "RebirthResult", function(result)
        if result.Success then
            Modules.Rebirth.Done += result.Amount or 0
        end
    end)
end

Modules.Control:Add({
    Name = "Fighting for the Bridge",
    Key = "Islands",
    Ready = function()
        return Modules.Islands:CanFight()
    end,
    Run = function()
        return Modules.Islands:Fight()
    end,
})
Modules.Control:Add({
    Name = "Unlocking Island",
    Key = "Islands",
    Ready = function()
        local island = Modules.Islands:Next()
        return island ~= nil and Modules.Data:HasBridge() and Modules.Data:Coins() >= island.Price
    end,
    Run = function()
        return Modules.Islands:Buy()
    end,
})
Modules.Control:Add({
    Name = "Buying Jumps",
    Key = "Jumps",
    Ready = function()
        return Modules.Jumps:Next() ~= nil
    end,
    Run = function()
        return Modules.Jumps:Buy()
    end,
})
Modules.Control:Add({
    Name = "Opening Time Rift",
    Key = "Islands",
    Ready = function()
        return Modules.Islands:CanOpenRift()
    end,
    Run = function()
        return Modules.Islands:OpenRift()
    end,
})
Modules.Control:Add({
    Name = "Getting Christmas Pets",
    Key = "Hatch",
    Ready = function()
        return Modules.Hatch:NeedsEvent() or Modules.Hatch:IsEventDone()
    end,
    Run = function()
        return Modules.Hatch:SwitchWorld()
    end,
})
Modules.Control:Add({
    Name = "Playing Colosseum",
    Key = "Arena",
    Manual = true,
    Seconds = GAMES.ArenaSeconds + 120,
    Ready = function()
        return Modules.Games:IsArenaReady()
    end,
    Run = function()
        return Modules.Games:PlayArena()
    end,
})
Modules.Control:Add({
    Name = "Opening Chest",
    Key = "Claim",
    Ready = function()
        return Modules.Rewards:Chest() ~= nil
    end,
    Run = function()
        return Modules.Rewards:OpenChest()
    end,
})
Modules.Control:Add({
    Name = "Collecting Star",
    Key = "Claim",
    Ready = function()
        return Modules.Rewards:Star() ~= nil
    end,
    Run = function()
        return Modules.Rewards:TakeStar()
    end,
})
Modules.Control:Add({
    Name = "Visiting Shrine",
    Key = "Shrine",
    Ready = function()
        return Modules.Boosts:NeedsBlessing()
    end,
    Run = function()
        return Modules.Boosts:Bless()
    end,
})
Modules.Control:Add({
    Name = "Crafting Pets",
    Key = "Craft",
    Ready = function()
        return Modules.Craft:Pick() ~= nil
    end,
    Run = function()
        return Modules.Craft:Run()
    end,
})
Modules.Control:Add({
    Name = "Enchanting Pets",
    Key = "Enchant",
    Manual = true,
    Ready = function()
        return Modules.Enchant:IsReady()
    end,
    Run = function()
        return Modules.Enchant:Run()
    end,
})
Modules.Control:Add({
    Name = "Digging",
    Key = "Dig",
    Manual = true,
    Ready = function()
        return Modules.Games:IsDigReady()
    end,
    Run = function()
        return Modules.Games:PlayDig()
    end,
})
Modules.Control:Add({
    Name = "Switching World",
    Key = "Hatch",
    Ready = function()
        return Modules.Hatch:TargetWorld() ~= Modules.Data:World().Key
    end,
    Run = function()
        return Modules.Hatch:EnterWorld()
    end,
})
Modules.Control:Add({
    Name = "Hatching",
    Key = "Hatch",
    Ready = function()
        return not Game.Intro.IsPending(Modules.Data:Save()) and select(2, Modules.Hatch:Choose()) > 0
    end,
    Run = function()
        return Modules.Hatch:Open()
    end,
    Detail = function()
        return Modules.Hatch:Choose()
    end,
})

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
    ["Auto Tap"] = "auto click, clicker, clicks, coins, fast click",
    ["Auto Rebirth"] = "rebirths, gems, prestige",
    ["Rebirth Amount"] = "rebirths, max, best",
    ["Auto Skill Tree"] = "upgrades, gems, buy, skills",
    ["Auto Buy Jumps"] = "double jump, machine, upgrades",
    ["Auto Unlock Islands"] = "bridge, portal, worlds, progress, buy",
    ["Auto Close Rewards"] = "popup, reward screen, skip",
    ["Auto Hatch"] = "eggs, open, pets, luck",
    ["Egg"] = "best egg, select egg",
    ["Hatch Amount"] = "triple, 3x, 8x, octo",
    ["Delete While Hatching"] = "auto delete, auto sell, trash, filter",
    ["Hide Hatch Animation"] = "skip animation, no animation, fast hatch",
    ["Auto Equip Best"] = "pets, best pets, team",
    ["Team"] = "pets, coins, gems, luck",
    ["Auto Feed"] = "treats, xp, level, fruit",
    ["Auto Delete"] = "sell pets, storage full, inventory, clean",
    ["Delete Rarities"] = "common, rare, epic, filter",
    ["Auto Craft"] = "golden, diamond, rainbow, machine, merge, fuse",
    ["Variants"] = "golden, diamond, rainbow",
    ["Auto Enchant"] = "enchants, traits, reroll, gems",
    ["Auto Potions"] = "boosts, drink, luck potion, coins potion",
    ["Auto Totems"] = "totem of luck, boosts",
    ["Auto Equip Ring"] = "relic, mastery, rings",
    ["Auto Shrine"] = "blessing, boost",
    ["Auto Colosseum"] = "pet defense, arena, waves, ring",
    ["Auto Dig"] = "minigame, dig site, treats",
    ["Auto Claim"] = "rewards, collect, quests, index, offline, free, codes",
    ["Rewards"] = "quests, index, offline, winter pass, codes, gifts, chests, stars",
    ["Island"] = "teleport, tp, travel, world, christmas",
    ["Teleport"] = "tp, travel, island, world",
    ["Webhook URL"] = "discord, log, notify",
    ["Send Hatched Pets"] = "discord, webhook, log, notify",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Hide Taps"] = "click effects, numbers, popups, hide clicks, lag",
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
    Description = `Tap Simulator Reborn V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "TapSimulatorReborn",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/TapSimulatorReborn/Languages/{}.json",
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
Modules.Walk:Start()
Modules.Hatch:Start()
Modules.Games:Start()
Modules.Rewards:Start()
Root:Loop("Control", 0.1, function()
    Modules.Control:Step()
end)
Root:Loop("Income", INCOME.Gap, function()
    Modules.Data:MeasureIncome()
end)

local function runWhile(title, key, interval, callback)
    Root:Loop(title, interval, function()
        if Modules.Control:IsOn(key) then
            callback()
        end
    end)
end

runWhile("Auto Tap", "Tap", TAP.Gap, function()
    Modules.Tap:Step()
end)
runWhile("Auto Clicker", "Tap", 5, function()
    Modules.Tap:UseNative()
end)
runWhile("Auto Rebirth", "Rebirth", REBIRTH.Interval, function()
    Modules.Rebirth:Step()
end)
runWhile("Auto Skill Tree", "Skills", SKILLS.Interval, function()
    Modules.Skills:Step()
end)
runWhile("Auto Equip Best", "Equip", 1, function()
    Modules.Pets:EquipBest()
end)
runWhile("Auto Feed", "Feed", PETS.FeedInterval, function()
    Modules.Pets:Feed()
end)
runWhile("Auto Delete", "Delete", 1, function()
    Modules.Pets:Delete()
end)
runWhile("Auto Potions", "Potions", BOOSTS.Interval, function()
    Modules.Boosts:Drink()
end)
runWhile("Auto Totems", "Totems", BOOSTS.Interval, function()
    Modules.Boosts:PlaceTotem()
end)
runWhile("Auto Equip Ring", "Ring", 30, function()
    Modules.Boosts:EquipRing()
end)
runWhile("Auto Claim", "Claim", REWARDS.Interval, function()
    Modules.Rewards:Step()
end)
runWhile("Auto Close Rewards", "Popups", 0.3, function()
    if Game.Popup and Game.Popup:IsOpen() then
        Game.Popup:Close()
    end
end)
Root:Loop("Webhook", WEBHOOK.Interval, function()
    Modules.Webhook:Step()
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
        Icon = "mouse-pointer-click",
        Color = COLORS.Blue,
    },
    {
        Title = "Hatching",
        Icon = "egg",
        Color = COLORS.Yellow,
    },
    {
        Title = "Pets",
        Icon = "paw-print",
        Color = COLORS.Orange,
    },
    {
        Title = "Boosts",
        Icon = "flask-conical",
        Color = COLORS.Purple,
    },
    {
        Title = "Minigames",
        Icon = "gamepad-2",
        Color = COLORS.Red,
    },
    {
        Title = "Rewards",
        Icon = "gift",
        Color = COLORS.Green,
    },
    {
        Title = "Teleport",
        Icon = "map-pin",
        Color = COLORS.Cyan,
    },
    {
        Title = "Webhook",
        Icon = "send",
        Color = COLORS.Purple,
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

local function addChoices(section, title, icon, color, values, default, callback)
    callback(selected(default))
    return section:Dropdown({
        Title = title,
        Icon = icon,
        Color = color,
        Values = values,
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

    local TapSection = Tabs.Farming:Section({
        Title = "Coins",
    })
    addSwitch(TapSection, "Auto Tap", "Tap", "mouse-pointer-click", COLORS.Blue)
    addSwitch(TapSection, "Auto Rebirth", "Rebirth", "refresh-cw", COLORS.Orange)
    TapSection:Dropdown({
        Title = "Rebirth Amount",
        Icon = "hash",
        Color = COLORS.Yellow,
        Values = Modules.Rebirth:Titles(),
        Default = REBIRTH.Best,
        Callback = function(title)
            Modules.Rebirth.Amount = title
        end,
    })

    local ProgressSection = Tabs.Farming:Section({
        Title = "Progress",
    })
    addSwitch(ProgressSection, "Auto Skill Tree", "Skills", "git-fork", COLORS.Green)
    addSwitch(ProgressSection, "Auto Buy Jumps", "Jumps", "chevrons-up", COLORS.Orange)
    addSwitch(ProgressSection, "Auto Unlock Islands", "Islands", "tree-palm", COLORS.Cyan)
    addSwitch(ProgressSection, "Auto Close Rewards", "Popups", "x", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local Section = Tabs.Hatching:Section({
        Title = "Eggs",
    })
    addSwitch(Section, "Auto Hatch", "Hatch", "egg", COLORS.Yellow)
    local eggs = Modules.Hatch:Titles()
    local EggDropdown = Section:Dropdown({
        Title = "Egg",
        Icon = "list",
        Color = COLORS.Orange,
        Values = eggs,
        Default = HATCH.Best,
        Callback = function(title)
            Modules.Hatch.Egg = Game.Eggs[title] and title or HATCH.Best
        end,
    })
    Section:Dropdown({
        Title = "Hatch Amount",
        Icon = "hash",
        Color = COLORS.Blue,
        Values = HATCH.Amounts,
        Default = "3",
        Callback = function(title)
            Modules.Hatch.Amount = tonumber(title)
        end,
    })
    local shownEgg
    local DeleteDropdown = Section:Dropdown({
        Title = "Delete While Hatching",
        Icon = "trash-2",
        Color = COLORS.Red,
        Values = {},
        Default = {},
        Multi = true,
        Callback = function(titles)
            Modules.Hatch:ChooseDeletes(shownEgg, titles)
        end,
    })
    Root:Loop("Best Egg", 1, function()
        local best = Modules.Hatch:BestEgg()
        local title = Window:Translate(HATCH.Best)
        title = best and `{title} ({best})` or title
        if eggs[1] ~= title then
            eggs = table.clone(eggs)
            eggs[1] = title
            EggDropdown:Refresh(eggs)
        end
        if Modules.Hatch.Egg == HATCH.Best and EggDropdown.Value ~= title then
            EggDropdown:Set(title, true)
        end
    end)
    Root:Loop("Delete List", 1, function()
        local egg = Modules.Hatch:Shown()
        if not egg or egg == shownEgg then
            return
        end
        shownEgg = egg
        Modules.Hatch.LastShown = egg
        local titles, chosen = {}, {}
        for _, pet in Modules.Hatch:PetsOf(egg) do
            table.insert(titles, pet.Title)
            if Modules.Hatch:IsDeleted(egg, pet.Name) then
                table.insert(chosen, pet.Title)
            end
        end
        DeleteDropdown:Refresh(titles)
        DeleteDropdown:Set(chosen, true)
    end)
    Section:Switch({
        Title = "Hide Hatch Animation",
        Icon = "eye-off",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Hatch:SetHidden(enabled)
        end,
    })
end

do
    local TeamSection = Tabs.Pets:Section({
        Title = "Team",
    })
    addSwitch(TeamSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    TeamSection:Dropdown({
        Title = "Team",
        Icon = "users",
        Color = COLORS.Blue,
        Values = PETS.TeamTitles,
        Default = PETS.TeamTitles[1],
        Callback = function(title)
            Modules.Pets.Team = title
        end,
    })
    addSwitch(TeamSection, "Auto Feed", "Feed", "cookie", COLORS.Orange)

    local CraftSection = Tabs.Pets:Section({
        Title = "Crafting",
    })
    addSwitch(CraftSection, "Auto Craft", "Craft", "gem", COLORS.Cyan)
    addChoices(CraftSection, "Variants", "list-checks", COLORS.Yellow, table.clone(CRAFT.Titles), table.clone(CRAFT.Titles), function(set)
        Modules.Craft.Selected = set
    end)

    local StorageSection = Tabs.Pets:Section({
        Title = "Storage",
    })
    addSwitch(StorageSection, "Auto Delete", "Delete", "trash-2", COLORS.Red)
    addChoices(StorageSection, "Delete Rarities", "gem", COLORS.Purple, Modules.Data:RarityTitles(5), Modules.Data:RarityTitles(3), function(set)
        Modules.Pets.Selected = set
    end)

    local enchants = Modules.Enchant:Titles()
    if #enchants > 0 then
        local EnchantSection = Tabs.Pets:Section({
            Title = "Enchanting",
        })
        addSwitch(EnchantSection, "Auto Enchant", "Enchant", "wand-sparkles", COLORS.Purple)
        addChoices(EnchantSection, "Enchants", "list-checks", COLORS.Blue, enchants, {}, function(set)
            Modules.Enchant.Selected = set
        end)
    end
end

do
    local PotionSection = Tabs.Boosts:Section({
        Title = "Potions",
    })
    addSwitch(PotionSection, "Auto Potions", "Potions", "flask-conical", COLORS.Purple)
    local potions = Modules.Boosts:Titles()
    addChoices(PotionSection, "Potions", "list-checks", COLORS.Blue, potions, table.clone(potions), function(set)
        Modules.Boosts.Selected = set
    end)

    local OthersSection = Tabs.Boosts:Section({
        Title = "Others",
    })
    addSwitch(OthersSection, "Auto Totems", "Totems", "flame", COLORS.Orange)
    addSwitch(OthersSection, "Auto Equip Ring", "Ring", "circle-dot", COLORS.Yellow)
    addSwitch(OthersSection, "Auto Shrine", "Shrine", "landmark", COLORS.Cyan)
    OthersSection:Dropdown({
        Title = "Blessing",
        Icon = "sparkles",
        Color = COLORS.Green,
        Values = BOOSTS.BlessingTitles,
        Default = BOOSTS.BlessingTitles[1],
        Callback = function(title)
            Modules.Boosts.Blessing = title
        end,
    })
end

do
    local Section = Tabs.Minigames:Section({
        Title = "Minigames",
    })
    addSwitch(Section, "Auto Colosseum", "Arena", "swords", COLORS.Red)
    addSwitch(Section, "Auto Dig", "Dig", "shovel", COLORS.Orange)
end

do
    local Section = Tabs.Rewards:Section({
        Title = "Rewards",
    })
    addSwitch(Section, "Auto Claim", "Claim", "gift", COLORS.Green)
    addChoices(Section, "Rewards", "list-checks", COLORS.Blue, table.clone(REWARDS.Titles), table.clone(REWARDS.Titles), function(set)
        Modules.Rewards.Selected = set
    end)
end

do
    local function addWorld(title, world)
        local Section = Tabs.Teleport:Section({
            Title = title,
        })
        local target
        local titles = Modules.Travel:Titles(world)
        target = titles[#titles]
        local IslandDropdown = Section:Dropdown({
            Title = "Island",
            Icon = "tree-palm",
            Color = COLORS.Green,
            Values = titles,
            Default = target,
            Save = false,
            Callback = function(island)
                target = island
            end,
        })
        Section:Button({
            Title = "Teleport",
            Flag = false,
            Callback = function()
                if target then
                    Modules.Errors:Guard("Teleport", Modules.Travel.To, Modules.Travel, target)
                end
            end,
        })
        refreshPage(Tabs.Teleport, title, 5, function()
            local current = Modules.Travel:Titles(world)
            if #current ~= #titles then
                titles = current
                IslandDropdown:Refresh(table.clone(titles))
                IslandDropdown:Set(titles[#titles])
            end
        end)
    end
    addWorld("World 1", "Main")
    addWorld("World 2", TRAVEL.Rift)
    if Game.Steps.EventWorldOpen(Modules.Data:Save()) and Game.Islands.EventIslands[TRAVEL.Event] then
        Tabs.Teleport:Section({
            Title = "Christmas World",
        }):Button({
            Title = "Teleport",
            Flag = false,
            Callback = function()
                Modules.Errors:Guard("Teleport", Modules.Travel.To, Modules.Travel, TRAVEL.Event)
            end,
        })
    end
end

do
    local Section = Tabs.Webhook:Section({
        Title = "Discord",
    })
    Section:Textbox({
        Title = "Webhook URL",
        Icon = "link",
        Color = COLORS.Purple,
        Placeholder = "https://discord.com/api/webhooks/...",
        Save = true,
        Callback = function(text)
            Modules.Webhook.Url = string.match(text, "^%s*(.-)%s*$")
        end,
    })
    Section:Textbox({
        Title = "Discord User ID",
        Icon = "at-sign",
        Color = COLORS.Gray,
        Placeholder = "Optional",
        Save = true,
        Callback = function(text)
            Modules.Webhook.UserId = string.match(text, "^%s*(%d+)%s*$") or ""
        end,
    })
    addSwitch(Section, "Send Hatched Pets", "Webhook", "send", COLORS.Blue)
    local rarities = Modules.Data:RarityTitles(math.huge)
    local wanted = {}
    for _, rarity in rarities do
        if Game.HatchRules.GetRank(rarity) >= PETS.SafeRank then
            table.insert(wanted, rarity)
        end
    end
    addChoices(Section, "Rarities", "gem", COLORS.Yellow, rarities, wanted, function(set)
        Modules.Webhook.Selected = set
    end)
    Section:Button({
        Title = "Send Test Message",
        Flag = false,
        Callback = function()
            local isValid = Modules.Webhook:IsValid()
            if isValid then
                Modules.Webhook:Push({
                    title = "Webhook Test",
                    description = "Your webhook is working.",
                    color = WEBHOOK.Colors.Rare,
                })
            end
            Window:Notify({
                Title = "Webhook",
                Text = isValid and "Test message sent." or "Enter a Discord webhook URL first.",
                Icon = isValid and "send" or "triangle-alert",
                Color = isValid and COLORS.Blue or COLORS.Red,
            })
        end,
    })
end

do
    local number = Modules.Format.Number
    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Taps", "mouse-pointer-click", COLORS.Cyan},
        {"New Rebirths", "refresh-cw", COLORS.Orange},
        {"Hatched", "egg", COLORS.Yellow},
        {"Crafted", "gem", COLORS.Purple},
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
        {"Coins", "coins", COLORS.Yellow},
        {"Coins per Second", "trending-up", COLORS.Green},
        {"Gems", "gem", COLORS.Cyan},
        {"Rebirths", "refresh-cw", COLORS.Orange},
        {"Pet Power", "paw-print", COLORS.Red},
        {"Eggs Hatched", "egg", COLORS.Yellow},
        {"Rarest Hatch", "crown", COLORS.Purple},
    } do
        labels[entry[1]] = StatsSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end

    refreshPage(Tabs.Stats, "Stats Page", 1, function()
        local save = Modules.Data:Save()
        local rarest = save.Statistics.RarestHatch
        show(labels["Runtime"], Modules.Format.Duration(os.clock() - Modules.Control.StartedAt))
        show(labels["Taps"], number(Modules.Tap.Count))
        show(labels["New Rebirths"], number(Modules.Rebirth.Done))
        show(labels["Hatched"], number(Modules.Hatch.Opened))
        show(labels["Crafted"], number(Modules.Craft.Made))
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Coins"], number(Modules.Data:Coins()))
        show(labels["Coins per Second"], number(Modules.Data.Income))
        show(labels["Gems"], number(Modules.Data:Gems()))
        show(labels["Rebirths"], number(Modules.Data:Rebirths()))
        show(labels["Pet Power"], Game.Stats and number(Game.Stats.TotalPetPower(save)) or "?")
        show(labels["Eggs Hatched"], number(save.Statistics.EggsOpened or 0))
        show(labels["Rarest Hatch"], type(rarest) == "table" and `{rarest.Name}, 1 in {number(rarest.OneIn or 1)}` or "None")
    end)
end

do
    local PerformanceSection = Tabs.Settings:Section({
        Title = "Performance",
    })
    PerformanceSection:Switch({
        Title = "Hide Taps",
        Icon = "eye-off",
        Color = COLORS.Blue,
        Save = true,
        Callback = function(enabled)
            Modules.Tap:SetHidden(enabled)
        end,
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
