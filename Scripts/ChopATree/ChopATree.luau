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
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceChopATree then
    Environment.SilenceChopATree:Destroy()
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
    if Environment.SilenceChopATree == self then
        Environment.SilenceChopATree = nil
    end
end

Environment.SilenceChopATree = Script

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
local PlayerData = {
    Gui = LocalPlayer:WaitForChild("PlayerGui"),
    Cash = LocalPlayer:WaitForChild("Wallet"):WaitForChild("Cash"),
}

local EggGame = Services.ReplicatedStorage:WaitForChild("EggGame")
local Events = EggGame:WaitForChild("Remotes")
local Remotes = {
    Travel = Events:WaitForChild("Travel"),
    Train = Events:WaitForChild("TrainUpgrade"),
    TrainPop = Events:WaitForChild("TrainPop"),
    Pen = Events:WaitForChild("UpgradePen"),
    Incubator = Events:WaitForChild("UpgradeIncubator"),
    Hatch = Events:WaitForChild("HatchEgg"),
    EquipBest = Events:WaitForChild("EquipBestPets"),
    Sell = Events:WaitForChild("SellPets"),
    Axe = Events:FindFirstChild("AxeShop"),
    Trail = Events:FindFirstChild("Trail"),
    Quest = Events:FindFirstChild("ClaimQuest"),
    Daily = Events:FindFirstChild("Daily"),
    Offline = Events:FindFirstChild("OfflineEarnings"),
    MoonEgg = Events:FindFirstChild("MoonEgg"),
    Index = Events:FindFirstChild("ClaimIndex"),
    BaseSkin = Events:FindFirstChild("BaseSkin"),
    Mount = Events:FindFirstChild("MountShop"),
    FreeGift = Events:FindFirstChild("FreeGift"),
}

local Folders = {
    Lobby = workspace:WaitForChild("Lobby"),
    Trees = EggGame:WaitForChild("Trees"),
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
    Upgrades = {},
    Training = {},
    Rewards = {},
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

function Modules.Protection:StartAntiAfk()
    Root:Connect(LocalPlayer.Idled, function()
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
local CULL_MARKS = {"FarCullOff", "FarCullFxOff", "FarLightOff"}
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
        local isHidden = instance.Enabled
        for _, mark in CULL_MARKS do
            if instance:GetAttribute(mark) then
                instance:SetAttribute(mark, nil)
                isHidden = true
            end
        end
        if isHidden then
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
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceChopATree then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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
    Config = loadModule("EggGame/Config"),
    Trees = loadModule("EggGame/Trees"),
    Zones = loadModule("EggGame/Zones"),
    Shared = loadModule("Shared/Config"),
    Layout = loadModule("Shared/BaseLayout"),
    Registry = findModule("EggGame/PetRegistry"),
    Limited = findModule("Shared/Limited"),
    Culling = findModule("Shared/FarCull"),
    Mounts = findModule("EggGame/Mounts"),
    Quests = findModule("EggGame/Quests"),
}
Game.IsSupported = Game.Config and Game.Trees and Game.Zones and Game.Shared and Game.Layout and true or false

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
    Attributes = {"MutationEffectsOff", "MountEffectsReduced"},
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

function Modules.AntiLag:SimplifyPets()
    for _, name in LAG.Attributes do
        local original = LocalPlayer:GetAttribute(name)
        LocalPlayer:SetAttribute(name, true)
        self.Scope:Add(function()
            LocalPlayer:SetAttribute(name, original)
        end)
    end
    if Game.Culling then
        Game.Culling.lowGraphics(true)
        Game.Culling.hideOthers(LocalPlayer.UserId)
        self.Scope:Add(function()
            Game.Culling.lowGraphics(LocalPlayer:GetAttribute("SettingLowGraphics") == true)
            Game.Culling.hideOthers(LocalPlayer:GetAttribute("SettingHideOthersPets") == true and LocalPlayer.UserId or nil)
        end)
    end
end

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    Modules.Display:SetEffectsHidden(LAG.Owner, enabled)
    if enabled then
        self:LowerGraphics()
        self:SimplifyPets()
        self:HideFarDetails()
    end
end

function Modules.Data:Number(name)
    local value = LocalPlayer:GetAttribute(name)
    return type(value) == "number" and value == value and value or 0
end

function Modules.Data:List(name)
    local text = LocalPlayer:GetAttribute(name)
    if type(text) ~= "string" or text == "" then
        return {}
    end
    local success, list = pcall(Services.HttpService.JSONDecode, Services.HttpService, text)
    return success and type(list) == "table" and list or {}
end

function Modules.Data:Set(name)
    local set = {}
    for _, value in self:List(name) do
        set[value] = true
    end
    return set
end

function Modules.Data:Step()
    return LocalPlayer:GetAttribute("TutorialStep")
end

function Modules.Data:IsCarrying()
    return LocalPlayer:GetAttribute("CarriedFruit") ~= nil or LocalPlayer:GetAttribute("CarriedGift") ~= nil
end

function Modules.Data:Tools(attribute)
    local tools = {}
    for _, container in {LocalPlayer.Character or false, LocalPlayer:FindFirstChildOfClass("Backpack") or false} do
        for _, tool in container and container:GetChildren() or {} do
            if tool:IsA("Tool") and tool:GetAttribute(attribute) ~= nil then
                table.insert(tools, tool)
            end
        end
    end
    return tools
end

function Modules.Data:Signs()
    local signs = {}
    for _, sign in Services.CollectionService:GetTagged("IncubatorSign") do
        if sign:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            table.insert(signs, sign)
        end
    end
    return signs
end

function Modules.Data:QuestTargets(kind, field)
    local targets = {}
    for _, quest in self:List("Quests") do
        local info = Game.Quests and Game.Quests.ById[quest.id]
        if info and info.Kind == kind and info[field] and quest.done ~= true then
            targets[info[field]] = true
        end
    end
    return targets
end

local function tap(button)
    return type(firesignal) == "function" and (pcall(firesignal, button.Activated))
end

local function pause()
    task.wait(0.15 + math.random() * 0.25)
end

local function flat(vector)
    return Vector3.new(vector.X, 0, vector.Z)
end

function Modules.Character:Equip(tool)
    if not self:IsAlive() or not tool.Parent then
        return false
    end
    if tool.Parent ~= self.Model then
        self.Humanoid:EquipTool(tool)
    end
    return waitUntil(1, function()
        return tool.Parent == self.Model
    end)
end

function Modules.Character:IsStunned()
    return self.Humanoid.PlatformStand or self.Model:GetAttribute("Trapped") ~= nil
end

function Modules.Character:Hold(prompt, text)
    local isReady = waitUntil(3, function()
        return prompt.Enabled and string.find(prompt.ActionText, text, 1, true) == 1
    end)
    if not isReady then
        return false
    end
    pause()
    local session = Modules.Control.Session
    local function release()
        prompt:InputHoldEnd()
    end
    session:Add(release)
    prompt:InputHoldBegin()
    task.wait(prompt.HoldDuration + 0.15)
    session:Remove(release)
    release()
    return true
end

local WALK = {
    Radius = 2,
    Height = 5,
    Spacing = 6,
    Touch = 2,
    StuckSeconds = 0.8,
    Attempts = 10,
    FarStep = 80,
    SideStep = 7,
    TravelSeconds = 1.5,
}

Modules.Walk.NextTravel = 0

function Modules.Walk:Distance(position)
    return flat(position - Modules.Character.Root.Position).Magnitude
end

function Modules.Walk:Stop()
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:MoveTo(Modules.Character.Root.Position)
    end
end

function Modules.Walk:Compute(goal, canJump)
    local path = Services.PathfindingService:CreatePath({
        AgentRadius = WALK.Radius,
        AgentHeight = WALK.Height,
        AgentCanJump = canJump,
        WaypointSpacing = WALK.Spacing,
    })
    local success = pcall(path.ComputeAsync, path, Modules.Character.Root.Position, goal)
    return success and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
end

function Modules.Walk:FindPath(goal, reach)
    local away = flat(Modules.Character.Root.Position - goal)
    if away.Magnitude > WALK.FarStep * 2 then
        local near = goal + away.Unit * (away.Magnitude - WALK.FarStep)
        return self:Compute(goal, false) or self:Compute(near, false)
    end
    local front = away.Magnitude > 0 and away.Unit * reach * 0.7 or Vector3.zero
    local side = Vector3.new(-front.Z, 0, front.X)
    for _, offset in {front, side, -side, Vector3.zero, -front} do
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
        local touch = index == #points and 1 or WALK.Touch
        local closest, movedAt = math.huge, os.clock()
        if point.Action == Enum.PathWaypointAction.Jump then
            character.Humanoid.Jump = true
        end
        while self:Distance(point.Position) > touch and self:Distance(goal) > reach do
            if isCancelled and isCancelled() then
                return "Cancelled"
            end
            character.Humanoid:MoveTo(point.Position)
            task.wait(0.05)
            if not character:IsAlive() then
                return "Cancelled"
            end
            local distance = self:Distance(point.Position)
            if distance < closest - 0.3 or character:IsStunned() then
                closest, movedAt = math.min(distance, closest), os.clock()
            elseif os.clock() - movedAt > WALK.StuckSeconds then
                return "Stuck"
            end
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

function Modules.Walk:InForest()
    return Game.Zones.isPvP(Modules.Character.Root.Position) == true
end

function Modules.Walk:Plot()
    return Game.Zones.plotOf(LocalPlayer)
end

function Modules.Walk:IsHome()
    local plot = self:Plot()
    return plot ~= nil and Game.Zones.plotAt(Modules.Character.Root.Position) == plot
end

function Modules.Walk:Exit()
    local curtain = Folders.Lobby:FindFirstChild("ForestCurtain")
    local position = flat(curtain and curtain:GetPivot().Position or Vector3.new(91, 0, 0))
    return position - position.Unit * 6
end

function Modules.Walk:Leave()
    return not self:InForest() or self:To(self:Exit(), 3)
end

function Modules.Walk:Travel(place)
    if Modules.Data:IsCarrying() or self:InForest() or Modules.Data:Step() == "Chop" then
        return false
    end
    task.wait(math.max(0, self.NextTravel - os.clock()))
    self.NextTravel = os.clock() + 1.5
    local from = Modules.Character.Root.Position
    Remotes.Travel:FireServer(place)
    local hasMoved = waitUntil(WALK.TravelSeconds, function()
        return not Modules.Character:IsAlive() or (Modules.Character.Root.Position - from).Magnitude > 20
    end)
    pause()
    return hasMoved and Modules.Character:IsAlive()
end

function Modules.Walk:Home()
    if self:IsHome() then
        return true
    end
    if not self:Leave() then
        return false
    end
    if self:Travel("Base") and self:IsHome() then
        return true
    end
    local plot = self:Plot()
    return plot ~= nil and self:To(plot:WaitForChild("Spawn", 5).Position, 6)
end

local CONTROL = {
    HangSeconds = 300,
    RetrySeconds = 4,
    PatienceSeconds = 90,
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

function Modules.Control:IsPatient(job, isReady)
    if not isReady then
        job.Since = nil
        return false
    end
    job.Since = job.Since or os.clock()
    return Modules.Walk:IsHome() or Modules.Farm:Choice() ~= "Chop" or os.clock() - job.Since > CONTROL.PatienceSeconds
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
    MaxChopSeconds = 60,
    MaxTrainSeconds = 3600,
    Handling = 6,
    Margin = 6,
    Horizon = 600,
    CacheSeconds = 1,
    BlockSeconds = 90,
    NoDamageSeconds = 4,
    DropSeconds = 8,
    LostSeconds = 40,
    CrowdRange = 14,
}

Modules.Farm.Zone = FARM.Best
Modules.Farm.Blocked = {}
Modules.Farm.Secured = 0
Modules.Farm.DecidedAt = 0
Modules.Farm.Rate = 0

function Modules.Farm:ZoneTitles()
    local titles = {FARM.Best}
    for _, zone in Game.Trees.Zones do
        table.insert(titles, zone.Name)
    end
    return titles
end

function Modules.Farm:Force()
    return math.max(Modules.Data:Number("Force"), Game.Trees.Damage or 1)
end

function Modules.Farm:ChopSeconds(zone, force)
    local info = Game.Trees.Zones[zone]
    local crit = 1 + (Game.Trees.CritChance or 0) * ((Game.Trees.CritMultiplier or 1) - 1)
    local hits = math.ceil(info.Health / (force * crit))
    return math.min(hits, info.MaxHits or math.huge) * (Game.Trees.HitCooldown + 0.05)
end

function Modules.Farm:IsEggEvent()
    local egg = Services.ReplicatedStorage:FindFirstChild("GiantEgg")
    local id = egg and egg:GetAttribute("Id")
    return type(id) == "string" and id ~= "" and egg:GetAttribute("Phase") == "Filling" and egg:GetAttribute("FruitId") == id
end

function Modules.Farm:Reward(fruit, mutation, giant)
    if self:IsEggEvent() then
        return 1
    end
    local info = Game.Config.fruit(fruit)
    return (info and info.XP or 0) * Game.Config.fruitXPMultiplier(mutation or "Normal") * Game.Config.giantScale(giant or 0)
end

function Modules.Farm:ZoneSpots()
    local spots, known = {}, {}
    for _, folder in Folders.Lobby.TreeZones:GetChildren() do
        local zone = tonumber(string.match(folder.Name, "%d+$"))
        local ground = folder:FindFirstChild("Ground")
        if zone and ground then
            spots[zone] = flat(ground.Position)
            table.insert(known, zone)
        end
    end
    table.sort(known)
    local last, previous = known[#known], known[#known - 1]
    if previous then
        local step = (spots[last] - spots[previous]) / (last - previous)
        for zone = last + 1, #Game.Trees.Zones do
            spots[zone] = spots[last] + step * (zone - last)
        end
    end
    return spots
end

function Modules.Farm:WalkSeconds(from, goal)
    return flat(from - goal).Magnitude / math.max(Modules.Character.Humanoid.WalkSpeed, 1)
end

function Modules.Farm:TripSeconds(position, zone, force)
    return self:WalkSeconds(Modules.Walk:Exit(), position) * 2.1 + self:ChopSeconds(zone, force) + FARM.Handling
end

function Modules.Farm:TimeLeft()
    if Modules.Data:Step() then
        return math.huge
    end
    if Folders.Trees:GetAttribute("CurtainClosed") == true then
        return 0
    end
    local closes = Folders.Trees:GetAttribute("CurtainNextClose")
    return type(closes) == "number" and closes - workspace:GetServerTimeNow() or math.huge
end

function Modules.Farm:IsStanding(tree)
    return tree:IsDescendantOf(workspace) and tree:GetAttribute("State") == "Standing"
end

function Modules.Farm:IsCrowded(position)
    for _, player in Services.Players:GetPlayers() do
        local root = player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and flat(root.Position - position).Magnitude < FARM.CrowdRange then
            return true
        end
    end
    return false
end

function Modules.Farm:AddFarTargets(targets, seen)
    local function add(zone, position, fruit, mutation, giant)
        if Game.Trees.Zones[zone] and not seen[zone] and os.clock() >= (self.Blocked[zone] or 0) then
            table.insert(targets, {
                Zone = zone,
                Fruit = fruit,
                Position = position,
                Reward = self:Reward(fruit, mutation, giant),
            })
        end
    end
    local text = Folders.Trees:GetAttribute("GuideTrees")
    local success, rows = pcall(Services.HttpService.JSONDecode, Services.HttpService, type(text) == "string" and text or "")
    if success and type(rows) == "table" then
        for _, row in rows do
            if type(row) == "table" and type(row[2]) == "number" and type(row[4]) == "number" and type(row[5]) == "string" then
                local mutation = type(row[6]) == "string" and row[6] or nil
                local giant = type(row[7]) == "number" and row[7] or nil
                add(row[1], Vector3.new(row[2], 0, row[4]), row[5], mutation, giant)
            end
        end
        return
    end
    for zone, spot in self:ZoneSpots() do
        local info = Game.Trees.Zones[zone]
        add(zone, spot, info and info.Fruit)
    end
end

function Modules.Farm:WantedZone(force)
    for zone, info in Game.Trees.Zones do
        if info.Name == self.Zone then
            if self:ChopSeconds(zone, force) <= FARM.MaxChopSeconds then
                return self.Zone
            end
            if Modules.Control:IsOn("Train") then
                local seconds = (Game.Trees.recommendedForce(zone) - force) / Modules.Training:PerSecond()
                return seconds <= FARM.MaxTrainSeconds and self.Zone or FARM.Best
            end
            local spot = self:ZoneSpots()[zone]
            local curtain = Game.Trees.Curtain
            local open = curtain.CycleSeconds - curtain.ClosedSeconds - FARM.Margin
            return spot and self:TripSeconds(spot, zone, force) < open and self.Zone or FARM.Best
        end
    end
    return FARM.Best
end

function Modules.Farm:Targets()
    local targets, seen = {}, {}
    local isTutorial = Modules.Data:Step() ~= nil
    for _, tree in Services.CollectionService:GetTagged("FruitTree") do
        local zone = tree:GetAttribute("Zone")
        if Game.Trees.Zones[zone] and tree:IsDescendantOf(workspace) then
            seen[zone] = true
            local owner = tree:GetAttribute("OnlyFor")
            local isOpen = owner == LocalPlayer.UserId or (owner == nil and not isTutorial)
            local isHidden = tree:GetAttribute("RescueHidden") or tree:GetAttribute("RescueIndex")
            if isOpen and not isHidden and self:IsStanding(tree) and os.clock() >= (self.Blocked[tree] or 0) then
                table.insert(targets, {
                    Tree = tree,
                    Zone = zone,
                    Fruit = tree:GetAttribute("Fruit"),
                    Position = flat(tree:GetPivot().Position),
                    Reward = self:Reward(tree:GetAttribute("Fruit"), tree:GetAttribute("Mutation"), tree:GetAttribute("Giant")),
                })
            end
        end
    end
    if not isTutorial then
        self:AddFarTargets(targets, seen)
    end
    return targets
end

function Modules.Farm:Pick()
    local timeLeft = self:TimeLeft()
    if timeLeft <= FARM.Margin then
        return nil
    end
    local force = self:Force()
    local from = Modules.Character.Root.Position
    local isInside = Modules.Walk:InForest()
    local wanted = self:WantedZone(force)
    local hasQuests = Modules.Control:IsOn("Feed") and not Modules.Data:Step()
    local questFruits = hasQuests and Modules.Data:QuestTargets("ZoneFruit", "Fruit") or {}
    local best, quest
    for _, target in self:Targets() do
        local isChosen = wanted == FARM.Best or wanted == Game.Trees.Zones[target.Zone].Name
        local chop = self:ChopSeconds(target.Zone, force)
        local isStrong = chop <= FARM.MaxChopSeconds or (wanted ~= FARM.Best and not Modules.Control:IsOn("Train"))
        if isChosen and isStrong or Modules.Data:Step() then
            local start = isInside and from or Modules.Walk:Exit()
            local wayIn = self:WalkSeconds(start, target.Position)
            local wayOut = self:WalkSeconds(target.Position, Modules.Walk:Exit()) * 1.15
            target.Score = target.Reward / self:TripSeconds(target.Position, target.Zone, force)
            target.Value = target.Reward / (wayIn + chop + wayOut + FARM.Handling)
            if target.Tree and self:IsCrowded(target.Position) then
                target.Value *= 0.4
            end
            local fits = wayIn + chop + wayOut + FARM.Handling + FARM.Margin < timeLeft
            if fits and (not best or target.Value > best.Value) then
                best = target
            end
            if fits and questFruits[target.Fruit] and (not quest or target.Value > quest.Value) then
                quest = target
            end
        end
    end
    if quest then
        quest.Score = best.Score
    end
    return quest or best
end

function Modules.Farm:TrainingGoal(rate)
    local force, gain = self:Force(), Modules.Training:PerSecond()
    local spots = self:ZoneSpots()
    local wanted = self:WantedZone(force)
    local goal, bestGain
    for zone, info in Game.Trees.Zones do
        local isChosen = wanted == FARM.Best or wanted == info.Name
        local needed = Game.Trees.recommendedForce(zone)
        if isChosen and force < needed and spots[zone] then
            local seconds = (needed - force) / gain
            local horizon = wanted == FARM.Best and FARM.Horizon or FARM.MaxTrainSeconds
            local nextRate = self:Reward(info.Fruit) / self:TripSeconds(spots[zone], zone, needed)
            local profit = (nextRate - rate) * horizon - seconds * rate
            if seconds <= horizon and profit > 0 and (not bestGain or profit > bestGain) then
                goal, bestGain = {Force = needed, Zone = info.Name}, profit
            end
        end
    end
    return goal
end

function Modules.Farm:Decide()
    local step = Modules.Data:Step()
    local canTrain = Modules.Control:IsOn("Train")
    local canChop = Modules.Control:IsOn("Chop")
    local hasRoom = step ~= nil or Game.Config.inventoryRoom(LocalPlayer, "Fruits") > 0
    self.Target = canChop and hasRoom and step ~= "Train" and step ~= "Upgrade" and self:Pick() or nil
    self.Rate = self.Target and self.Target.Score or self.Rate
    if not canChop then
        self.Rate = 0
    end
    if not canTrain or step then
        self.Goal = nil
        return self.Target and "Chop" or (canTrain and step == "Train" and "Train") or nil
    end
    if self.Goal and (self:IsEggEvent() or self:Force() >= self.Goal.Force) then
        self.Goal = nil
    end
    if canChop and not self.Goal and os.clock() >= (self.NoGoalUntil or 0) then
        self.Goal = self:TrainingGoal(self.Target and self.Target.Score or self.Rate)
    end
    return self.Target and not self.Goal and "Chop" or "Train"
end

function Modules.Farm:Choice()
    if os.clock() - self.DecidedAt > FARM.CacheSeconds then
        self.DecidedAt = os.clock()
        self.Decision = self:Decide()
    end
    return self.Decision
end

function Modules.Farm:Axe()
    for _, container in {LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")} do
        for _, tool in container:GetChildren() do
            if Services.CollectionService:HasTag(tool, "EggGameAxe") then
                return tool
            end
        end
    end
    return nil
end

function Modules.Farm:MustLeave()
    local wayOut = self:WalkSeconds(Modules.Character.Root.Position, Modules.Walk:Exit()) * 1.15
    return self:TimeLeft() < wayOut + FARM.Margin
end

function Modules.Farm:Block(tree)
    for key, blockedUntil in self.Blocked do
        if os.clock() > blockedUntil then
            self.Blocked[key] = nil
        end
    end
    self.Blocked[tree] = os.clock() + FARM.BlockSeconds
    return false
end

function Modules.Farm:Chop(tree)
    local position = flat(tree:GetPivot().Position)
    local reach = (tree:GetAttribute("TrunkRadius") or 2) + 5
    local function isCancelled()
        return not self:IsStanding(tree) or self:MustLeave()
    end
    if not Modules.Walk:To(position, reach, isCancelled) then
        return not isCancelled() and self:Block(tree)
    end
    local axe = self:Axe()
    if not axe or not Modules.Character:Equip(axe) then
        return false
    end
    local health, hurtAt = tree:GetAttribute("Health"), os.clock()
    while self:IsStanding(tree) do
        if not Modules.Character:IsAlive() or self:MustLeave() then
            return false
        end
        if Modules.Character:IsStunned() then
            hurtAt = os.clock()
            task.wait(0.1)
            continue
        end
        if Modules.Walk:Distance(position) > reach + 3 then
            if not Modules.Walk:To(position, reach, isCancelled) then
                return false
            end
            hurtAt = os.clock()
        end
        if axe.Parent ~= Modules.Character.Model and not Modules.Character:Equip(axe) then
            return false
        end
        axe:Activate()
        task.wait(Game.Trees.HitCooldown + 0.03 + math.random() * 0.03)
        if tree:GetAttribute("Health") ~= health then
            health, hurtAt = tree:GetAttribute("Health"), os.clock()
        elseif os.clock() - hurtAt > FARM.NoDamageSeconds then
            return self:Block(tree)
        elseif os.clock() - hurtAt > FARM.NoDamageSeconds / 2 then
            Modules.Character.Humanoid:MoveTo(position)
            task.wait(0.15)
            Modules.Walk:Stop()
        end
    end
    return true
end

function Modules.Farm:FindFruit(isMine)
    local folder = workspace:FindFirstChild("GroundFruits")
    local best, closest
    for _, fruit in folder and folder:GetChildren() or {} do
        local owner = fruit:GetAttribute("OnlyFor")
        if (owner == nil or owner == LocalPlayer.UserId) and isMine(fruit) then
            local distance = Modules.Walk:Distance(fruit:GetPivot().Position)
            if not closest or distance < closest then
                best, closest = fruit, distance
            end
        end
    end
    return best
end

function Modules.Farm:Lost()
    local isTutorial = Modules.Data:Step() ~= nil
    local drop = self.Drop
    local isRecent = drop and workspace:GetServerTimeNow() - drop.At < FARM.LostSeconds
    if Modules.Data:IsCarrying() or not (isTutorial or isRecent) then
        return nil
    end
    local fruit = self:FindFruit(function(item)
        if isTutorial then
            return item:GetAttribute("OnlyFor") == LocalPlayer.UserId
        end
        local from, droppedAt = item:GetAttribute("DropFrom"), item:GetAttribute("DropAt")
        local isMine = typeof(from) == "Vector3" and type(droppedAt) == "number" and droppedAt >= drop.At - 3
        return isMine and flat(from - drop.Position).Magnitude < 25
    end)
    if not fruit then
        return nil
    end
    local position = fruit:GetPivot().Position
    local wayIn = self:WalkSeconds(Modules.Character.Root.Position, position)
    local wayOut = self:WalkSeconds(position, Modules.Walk:Exit()) * 1.15
    return wayIn + wayOut + FARM.Margin < self:TimeLeft() and fruit or nil
end

function Modules.Farm:HasTrees(zone)
    for _, tree in Services.CollectionService:GetTagged("FruitTree") do
        if tree:GetAttribute("Zone") == zone and tree:IsDescendantOf(workspace) then
            return true
        end
    end
    return false
end

function Modules.Farm:Explore(target)
    local hasArrived = Modules.Walk:To(target.Position, 30, function()
        return self:MustLeave() or self:HasTrees(target.Zone)
    end)
    if not Modules.Character:IsAlive() or self:MustLeave() then
        return true
    end
    local hasTrees = waitUntil(hasArrived and 3 or 0, function()
        return self:HasTrees(target.Zone)
    end)
    self.DecidedAt = 0
    return hasTrees or self:Block(target.Zone)
end

function Modules.Farm:PickUp(fruit)
    for _ = 1, 3 do
        local prompt = fruit.Parent and fruit:FindFirstChild("BuyPrompt", true)
        if not prompt or not Modules.Walk:To(fruit:GetPivot().Position, 5) then
            return false
        end
        Modules.Character:Hold(prompt, "Pick up")
        if waitUntil(1, function()
            return Modules.Data:IsCarrying()
        end) then
            self.FruitUid = LocalPlayer:GetAttribute("CarriedUid")
            self.Drop = nil
            return true
        end
    end
    return false
end

function Modules.Farm:CarryOut()
    for _ = 1, 4 do
        Modules.Walk:To(Modules.Walk:Exit(), 3, function()
            return not Modules.Data:IsCarrying()
        end)
        if not Modules.Character:IsAlive() then
            return false
        end
        local isOut = waitUntil(1, function()
            return not Modules.Data:IsCarrying()
        end)
        if isOut and not Modules.Walk:InForest() then
            self.Secured += 1
            return true
        end
        if isOut then
            waitUntil(3, function()
                return not Modules.Character:IsStunned()
            end)
            local fruit = self:FindFruit(function(item)
                return item:GetAttribute("FruitUid") == self.FruitUid
            end)
            if not fruit or not self:PickUp(fruit) then
                return false
            end
        end
    end
    return false
end

function Modules.Farm:Harvest()
    local target = self.Target
    if not target then
        return Modules.Walk:Leave()
    end
    if not Modules.Walk:InForest() and Modules.Walk:Distance(Modules.Walk:Exit()) > 60 then
        Modules.Walk:Travel("Trees")
    end
    if not target.Tree then
        return self:Explore(target)
    end
    local startedAt = workspace:GetServerTimeNow()
    local position = target.Position
    if not self:Chop(target.Tree) then
        return true
    end
    self.Drop = {
        Position = position,
        At = workspace:GetServerTimeNow(),
    }
    local fruit
    waitUntil(FARM.DropSeconds, function()
        fruit = self:FindFruit(function(item)
            local from, droppedAt = item:GetAttribute("DropFrom"), item:GetAttribute("DropAt")
            local isFresh = type(droppedAt) ~= "number" or droppedAt >= startedAt
            return isFresh and flat((typeof(from) == "Vector3" and from or item:GetPivot().Position) - position).Magnitude < 25
        end)
        return fruit ~= nil
    end)
    return fruit ~= nil and self:PickUp(fruit) and self:CarryOut()
end

function Modules.Farm:Describe()
    return self.Target and Game.Trees.Zones[self.Target.Zone].Name
end

Modules.Control:Add({
    Name = "Carrying",
    Key = "Chop",
    Ready = function()
        return Modules.Data:IsCarrying()
    end,
    Run = function()
        return Modules.Farm:CarryOut()
    end,
})
Modules.Control:Add({
    Name = "Auto Chop",
    Key = "Chop",
    Ready = function()
        return Modules.Farm:Lost() ~= nil
    end,
    Run = function()
        local fruit = Modules.Farm:Lost()
        return fruit ~= nil and Modules.Farm:PickUp(fruit) and Modules.Farm:CarryOut()
    end,
})

local EGGS = {
    Smart = "Smart",
    Batch = 3,
    EarlySeconds = 60,
    GrowSeconds = 300,
    FeedRetry = 30,
    Reach = 7,
    PenDepth = 156,
    PenWidth = 12,
}

Modules.Eggs.TakeAt = EGGS.Smart
Modules.Eggs.FedAt = 0
Modules.Eggs.NoFeedUntil = 0

function Modules.Eggs:Titles()
    local titles = {EGGS.Smart}
    for _, key in Game.Config.EggKeys do
        table.insert(titles, Game.Config.eggName(key))
    end
    return titles
end

function Modules.Eggs:Incubators()
    local plot = Modules.Walk:Plot()
    local folder = plot and plot:FindFirstChild("Incubators")
    local list = {}
    for _, incubator in folder and folder:GetChildren() or {} do
        local isMine = incubator:GetAttribute("OwnerUserId") == LocalPlayer.UserId
        if isMine and incubator:GetAttribute("EggInside") == true and incubator:FindFirstChild("EggPrompt", true) then
            table.insert(list, incubator)
        end
    end
    return list
end

function Modules.Eggs:Rank(incubator)
    return Game.Config.eggIndex(incubator:GetAttribute("EggTier"))
end

function Modules.Eggs:Fruits()
    local fruits = {}
    for _, tool in Modules.Data:Tools("Fruit") do
        if tool:GetAttribute("GiantEggId") == nil then
            table.insert(fruits, tool)
        end
    end
    table.sort(fruits, function(first, second)
        return (first:GetAttribute("XP") or 0) > (second:GetAttribute("XP") or 0)
    end)
    return fruits
end

function Modules.Eggs:PassiveXP(incubator)
    for _, sign in Modules.Data:Signs() do
        if sign:GetAttribute("Slot") == incubator:GetAttribute("Slot") then
            return sign:GetAttribute("XPNow") or 0
        end
    end
    return 0
end

function Modules.Eggs:WantedRank(incubator, count)
    for index, key in Game.Config.EggKeys do
        if Game.Config.eggName(key) == self.TakeAt then
            return index
        end
    end
    local feeds = Modules.Control:IsOn("Feed") and Modules.Farm.Rate / count or 0
    local hasRoom = #Modules.Data:List("PenPets") < Modules.Data:Number("PenLimit")
    local budget = (self:PassiveXP(incubator) + feeds) * (hasRoom and EGGS.EarlySeconds or EGGS.GrowSeconds)
    local rank = 1
    for index, key in Game.Config.EggKeys do
        budget -= Game.Config.TierXP[key] or math.huge
        if budget < 0 then
            break
        end
        rank = index + 1
    end
    return math.min(rank, #Game.Config.EggKeys)
end

function Modules.Eggs:ToFeed()
    local incubators = self:Incubators()
    local best, bestRank
    for _, incubator in incubators do
        local rank = self:Rank(incubator) + Game.Config.eggProgress(incubator:GetAttribute("EggTier"), incubator:GetAttribute("EggXP"))
        if self:Rank(incubator) >= self:WantedRank(incubator, #incubators) and Modules.Control:IsOn("Take") then
            rank -= 1000
        end
        if not bestRank or rank > bestRank then
            best, bestRank = incubator, rank
        end
    end
    return best
end

function Modules.Eggs:ToTake()
    local stock = #Modules.Data:Tools("EggTier") + #Modules.Data:List("PenEggs")
    if stock >= Game.Config.PenEggsMax or Game.Config.inventoryRoom(LocalPlayer, "Eggs") <= 0 then
        return nil
    end
    local step = Modules.Data:Step()
    local incubators = self:Incubators()
    if step then
        return step == "Take" and incubators[1] or nil
    end
    for _, incubator in incubators do
        if self:Rank(incubator) >= self:WantedRank(incubator, #incubators) then
            return incubator
        end
    end
    return nil
end

function Modules.Eggs:Approach(incubator)
    local prompt = incubator:FindFirstChild("EggPrompt", true)
    local panel = incubator:FindFirstChild("ControlPanel")
    local position = panel and panel.Position or incubator:GetPivot().Position
    return prompt ~= nil and Modules.Walk:Home() and Modules.Walk:To(position, EGGS.Reach) and prompt
end

function Modules.Eggs:Feed()
    for _, fruit in self:Fruits() do
        local incubator = self:ToFeed()
        local prompt = incubator and self:Approach(incubator)
        if not prompt or not Modules.Character:Equip(fruit) or not Modules.Character:Hold(prompt, "Feed") then
            return false
        end
        local isFed = waitUntil(3, function()
            return not fruit:IsDescendantOf(game)
        end)
        if not isFed then
            return false
        end
        self.FedAt = os.clock()
    end
    return true
end

function Modules.Eggs:Take()
    local incubator = self:ToTake()
    local prompt = incubator and self:Approach(incubator)
    if not prompt then
        return false
    end
    Modules.Character.Humanoid:UnequipTools()
    task.wait(math.max(0.3, self.FedAt + Game.Config.TakeEggAfterFeed + 0.5 - os.clock()))
    local count = #Modules.Data:Tools("EggTier")
    return Modules.Character:Hold(prompt, "Take egg") and waitUntil(2, function()
        return #Modules.Data:Tools("EggTier") > count
    end)
end

function Modules.Eggs:ToPlace()
    if #Modules.Data:List("PenEggs") < Game.Config.PenEggsMax then
        local eggs = Modules.Data:Tools("EggTier")
        table.sort(eggs, function(first, second)
            return Game.Config.eggIndex(first:GetAttribute("EggTier")) > Game.Config.eggIndex(second:GetAttribute("EggTier"))
        end)
        if eggs[1] then
            return eggs[1], "PenEggs"
        end
    end
    if Modules.Data:Step() and #Modules.Data:List("PenPets") < Modules.Data:Number("PenLimit") then
        return Modules.Data:Tools("PetId")[1], "PenPets"
    end
    return nil
end

function Modules.Eggs:Place()
    local tool, list = self:ToPlace()
    if not tool or not Modules.Walk:Home() then
        return false
    end
    self.Spot = ((self.Spot or 0) + 1) % Game.Config.PenEggsMax
    local plot = Modules.Walk:Plot()
    local x = (self.Spot - (Game.Config.PenEggsMax - 1) / 2) * EGGS.PenWidth
    local spot = Game.Layout.point(Game.Zones.frameOf(plot), x, EGGS.PenDepth, 0)
    if not Modules.Walk:To(spot, 3) or not Game.Zones.isInPen(plot, Modules.Character.Root.Position) then
        return false
    end
    local count = #Modules.Data:List(list)
    if not Modules.Character:Equip(tool) then
        return false
    end
    pause()
    tool:Activate()
    return waitUntil(3, function()
        return #Modules.Data:List(list) > count
    end)
end

Modules.Control:Add({
    Name = "Auto Feed",
    Key = "Feed",
    Ready = function(job)
        local count = #Modules.Eggs:Fruits()
        if count == 0 or os.clock() < Modules.Eggs.NoFeedUntil or not Modules.Eggs:ToFeed() then
            job.Since = nil
            return false
        end
        return count >= EGGS.Batch or Modules.Control:IsPatient(job, true)
    end,
    Run = function()
        local isFed = Modules.Eggs:Feed()
        if not isFed and not Modules.Data:Step() then
            Modules.Eggs.NoFeedUntil = os.clock() + EGGS.FeedRetry
        end
        return isFed
    end,
})
Modules.Control:Add({
    Name = "Auto Take Eggs",
    Key = "Take",
    Ready = function(job)
        local isFeeding = Modules.Control:IsOn("Feed") and #Modules.Eggs:Fruits() > 0 and os.clock() >= Modules.Eggs.NoFeedUntil
        return Modules.Control:IsPatient(job, not isFeeding and Modules.Eggs:ToTake() ~= nil)
    end,
    Run = function()
        return Modules.Eggs:Take()
    end,
})
Modules.Control:Add({
    Name = "Auto Place Eggs",
    Key = "Place",
    Ready = function(job)
        return Modules.Control:IsPatient(job, Modules.Eggs:ToPlace() ~= nil)
    end,
    Run = function()
        return Modules.Eggs:Place()
    end,
})

local PETS = {
    HatchDelay = 0.5,
    EquipSeconds = 5,
    EquipRetry = 60,
    SellCount = 15,
    SellRoom = 10,
    SellRarities = 5,
    Reach = 4,
}

Modules.Pets.Selected = {}
Modules.Pets.KeepMutated = true
Modules.Pets.KeepGiant = true
Modules.Pets.Hatched = 0
Modules.Pets.NextEquip = 0
Modules.Pets.Sent = {}

function Modules.Pets:Hatch()
    local eggs = Modules.Data:List("PenEggs")
    if #eggs == 0 then
        table.clear(self.Sent)
    end
    for _, egg in eggs do
        local isReady = workspace:GetServerTimeNow() >= egg.ReadyAt + PETS.HatchDelay
        local isNew = os.clock() - (self.Sent[egg.Id] or -math.huge) > 10
        if isReady and isNew and Game.Config.inventoryRoom(LocalPlayer, "Pets") <= 0 then
            if not Modules.Control:IsOn("Sell") or #self:ToSell() == 0 then
                Modules.Errors:Report("Auto Hatch", "Your pet inventory is full, select more Sell Rarities")
            end
            return
        elseif isReady and isNew then
            self.Sent[egg.Id] = os.clock()
            Remotes.Hatch:FireServer(egg.Id)
            task.wait(1)
        end
    end
end

function Modules.Pets:Weakest()
    local pets = Modules.Data:List("PenPets")
    if #pets < Modules.Data:Number("PenLimit") then
        return 0
    end
    local weakest = math.huge
    for _, pet in pets do
        weakest = math.min(weakest, pet.Income or 0)
    end
    return weakest
end

function Modules.Pets:EquipBest()
    if os.clock() < self.NextEquip or Modules.Data:Step() or Modules.Data:IsCarrying() then
        return
    end
    local weakest = self:Weakest()
    for _, tool in Modules.Data:Tools("PetId") do
        if (tool:GetAttribute("PetIncome") or 0) > weakest then
            local before = LocalPlayer:GetAttribute("PenPets")
            Remotes.EquipBest:FireServer()
            local hasChanged = waitUntil(3, function()
                return LocalPlayer:GetAttribute("PenPets") ~= before
            end)
            self.NextEquip = os.clock() + (hasChanged and PETS.EquipSeconds or PETS.EquipRetry)
            return
        end
    end
end

function Modules.Pets:IsSpecial(species)
    local registry, limited, isGiantEggPet = Game.Registry, Game.Limited, Game.Shared.isGiantEggPet
    if not registry or not limited or not isGiantEggPet then
        return true
    end
    return limited.find(species) ~= nil or registry.isTitan(species) or isGiantEggPet(species) or false
end

function Modules.Pets:ToSell()
    local ids = {}
    local weakest = self:Weakest()
    for _, tool in Modules.Data:Tools("PetId") do
        local isMutated = (tool:GetAttribute("PetMutation") or "Normal") ~= "Normal"
        local isGiant = (tool:GetAttribute("PetGiant") or 0) > 0
        local isKept = (isMutated and self.KeepMutated) or (isGiant and self.KeepGiant) or tool:GetAttribute("Locked") == true
        local isWeak = (tool:GetAttribute("PetIncome") or math.huge) <= weakest
        if self.Selected[tool:GetAttribute("PetTier")] and isWeak and not isKept and not self:IsSpecial(tool:GetAttribute("PetSpecies")) then
            table.insert(ids, tool:GetAttribute("PetId"))
        end
    end
    return ids
end

function Modules.Pets:Sell()
    local pad = Folders.Lobby.SellShop:GetAttribute("Pad")
    if not Modules.Walk:Leave() or not Modules.Walk:To(pad, PETS.Reach) then
        return false
    end
    pause()
    local ids = self:ToSell()
    local count = #Modules.Data:Tools("PetId")
    if #ids == 0 then
        return true
    end
    for _, id in ids do
        if not Modules.Character:IsAlive() or Modules.Walk:Distance(pad) > PETS.Reach + 2 then
            return false
        end
        Remotes.Sell:FireServer({id})
        task.wait(0.5 + math.random() * 0.4)
    end
    return waitUntil(3, function()
        return #Modules.Data:Tools("PetId") < count
    end)
end

Modules.Control:Add({
    Name = "Auto Sell",
    Key = "Sell",
    Ready = function(job)
        local count = #Modules.Pets:ToSell()
        local isFull = Game.Config.inventoryRoom(LocalPlayer, "Pets") < PETS.SellRoom
        return Modules.Control:IsPatient(job, not Modules.Data:Step() and (count >= PETS.SellCount or (isFull and count > 0)))
    end,
    Run = function()
        return Modules.Pets:Sell()
    end,
})

local UPGRADES = {
    Titles = {"Training", "Incubators", "Pen", "Trails", "Axes", "Mounts"},
    Reach = 7,
    PadReach = 4,
    BlockSeconds = 60,
}

Modules.Upgrades.Selected = {}
Modules.Upgrades.Blocked = {}
Modules.Upgrades.Bought = 0

function Modules.Upgrades:SignOffers(offers)
    for _, sign in Modules.Data:Signs() do
        local kind = sign:GetAttribute("Kind")
        local slot = sign:GetAttribute("Slot")
        local board = sign:FindFirstChild("Board")
        local title = kind or (slot and "Incubator")
        local remote = title and Remotes[title == "Training" and "Train" or title]
        if remote and board then
            table.insert(offers, {
                Id = `{title}{slot or ""}`,
                Title = title == "Incubator" and "Incubators" or title,
                Price = sign:GetAttribute("Price"),
                Position = board.Position,
                Reach = UPGRADES.Reach,
                Buy = function()
                    if title == "Incubator" then
                        remote:FireServer(slot)
                    else
                        remote:FireServer()
                    end
                end,
                State = function()
                    return `{sign:GetAttribute("Level")} {sign:GetAttribute("Locked")} {sign:GetAttribute("Price")}`
                end,
            })
        end
    end
end

function Modules.Upgrades:TrailOffer(offers)
    local shop = workspace:FindFirstChild("TrailShop")
    local pad = shop and shop:GetAttribute("Pad")
    if not pad or not Remotes.Trail or type(Game.Shared.Trails) ~= "table" then
        return
    end
    local owned = Modules.Data:Set("Trails")
    local best = 0
    for index, trail in Game.Shared.Trails do
        best = owned[trail.Key] and index or best
    end
    local pick
    for index, trail in Game.Shared.Trails do
        if index > best and type(trail.Price) == "number" and (not pick or trail.Price <= PlayerData.Cash.Value) then
            pick = trail
        end
    end
    local wanted = Modules.Data:QuestTargets("Trail", "Key")
    for _, trail in Game.Shared.Trails do
        if wanted[trail.Key] and not owned[trail.Key] and type(trail.Price) == "number" and trail.Price <= PlayerData.Cash.Value then
            pick = trail
            break
        end
    end
    if pick then
        table.insert(offers, {
            Id = "Trail",
            Title = "Trails",
            Price = pick.Price,
            Position = pad,
            Reach = UPGRADES.PadReach,
            Buy = function()
                Remotes.Trail:FireServer("buy", pick.Key)
            end,
            State = function()
                return LocalPlayer:GetAttribute("Trails")
            end,
        })
    end
end

function Modules.Upgrades:AxeOffer(offers)
    local shop = Folders.Lobby:FindFirstChild("AxeShop")
    local pad = shop and shop:GetAttribute("Pad")
    local index = Modules.Data:Number("AxeLevel") + 1
    local axe = Game.Config.Axes and Game.Config.Axes.List[index]
    if pad and axe and Remotes.Axe then
        table.insert(offers, {
            Id = "Axe",
            Title = "Axes",
            Price = axe.Price,
            Wallet = Modules.Data:Number("TimePoints"),
            Position = pad,
            Reach = UPGRADES.PadReach,
            Buy = function()
                Remotes.Axe:InvokeServer("Buy", index)
            end,
            State = function()
                return LocalPlayer:GetAttribute("AxeLevel")
            end,
        })
    end
end

function Modules.Upgrades:MountsOnSale(shop)
    local now = workspace:GetServerTimeNow()
    for _, source in {shop, Remotes.Mount} do
        local keys, changesAt = source:GetAttribute("OnSale"), source:GetAttribute("NextChangeAt")
        if type(keys) == "string" and keys ~= "" and type(changesAt) == "number" and now < changesAt then
            return string.split(keys, ",")
        end
    end
    return Game.Mounts.currentShopSet(now)
end

function Modules.Upgrades:MountOffer(offers)
    local shop = Folders.Lobby:FindFirstChild("MountShop")
    local part = shop and shop:FindFirstChild("Pad")
    local pad = shop and (shop:GetAttribute("Pad") or (part and part:IsA("BasePart") and part.Position))
    if not pad or not Game.Mounts or not Remotes.Mount then
        return
    end
    local function owned()
        return string.split(LocalPlayer:GetAttribute("MountsOwned") or "", ",")
    end
    local function isRiding()
        return (LocalPlayer:GetAttribute("EquippedMount") or "") ~= ""
    end
    local best, bestOwned = 1, nil
    for _, key in owned() do
        if Game.Mounts.byKey[key] and Game.Mounts.bonusOf(key) > best then
            best, bestOwned = Game.Mounts.bonusOf(key), key
        end
    end
    local pick
    for _, key in self:MountsOnSale(shop) do
        local mount = Game.Mounts.byKey[key]
        local isBetter = mount and mount.Source == "Shop" and mount.Bonus > best and mount.Price <= PlayerData.Cash.Value
        if isBetter and (not pick or mount.Bonus > pick.Bonus) then
            pick = mount
        end
    end
    if not pick and (not bestOwned or isRiding()) then
        return
    end
    table.insert(offers, {
        Id = "Mount",
        Title = "Mounts",
        Price = pick and pick.Price or 0,
        Position = pad,
        Reach = UPGRADES.PadReach,
        Buy = function()
            if pick then
                Remotes.Mount:InvokeServer("Buy", pick.Key)
                task.wait(1)
            end
            local key = pick and pick.Key or bestOwned
            if not isRiding() and table.find(owned(), key) then
                Remotes.Mount:InvokeServer("Equip", key)
            end
        end,
        State = function()
            return `{LocalPlayer:GetAttribute("MountsOwned")} {LocalPlayer:GetAttribute("EquippedMount")}`
        end,
    })
end

function Modules.Upgrades:Next()
    local step = Modules.Data:Step()
    if step and step ~= "Upgrade" then
        return nil
    end
    local offers = {}
    self:SignOffers(offers)
    if not step then
        self:TrailOffer(offers)
        self:AxeOffer(offers)
        self:MountOffer(offers)
    end
    local best
    for _, offer in offers do
        local wallet = offer.Wallet or PlayerData.Cash.Value
        local canPay = type(offer.Price) == "number" and offer.Price >= 0 and offer.Price <= wallet
        local isOpen = self.Selected[offer.Title] and os.clock() >= (self.Blocked[offer.Id] or 0)
        if step then
            isOpen = offer.Title == "Training"
        end
        if canPay and isOpen and (not best or offer.Price < best.Price) then
            best = offer
        end
    end
    return best
end

function Modules.Upgrades:Run()
    local offer = self:Next()
    if not offer then
        return true
    end
    local isShop = offer.Reach == UPGRADES.PadReach
    local isThere = isShop and Modules.Walk:Leave() or not isShop and Modules.Walk:Home()
    if not isThere or not Modules.Walk:To(offer.Position, offer.Reach) then
        self.Blocked[offer.Id] = os.clock() + UPGRADES.BlockSeconds
        return false
    end
    pause()
    local before = offer.State()
    offer.Buy()
    local hasBought = waitUntil(3, function()
        return offer.State() ~= before
    end)
    if hasBought then
        self.Bought += 1
    else
        self.Blocked[offer.Id] = os.clock() + UPGRADES.BlockSeconds
    end
    return true
end

Modules.Control:Add({
    Name = "Auto Upgrade",
    Key = "Upgrade",
    Ready = function(job)
        return Modules.Control:IsPatient(job, Modules.Upgrades:Next() ~= nil)
    end,
    Run = function()
        return Modules.Upgrades:Run()
    end,
    Detail = function()
        local offer = Modules.Upgrades:Next()
        return offer and offer.Title
    end,
})
Modules.Control:Add({
    Name = "Auto Chop",
    Key = "Chop",
    Ready = function()
        return Modules.Farm:Choice() == "Chop" or Modules.Walk:InForest()
    end,
    Run = function()
        return Modules.Farm:Harvest()
    end,
    Detail = function()
        return Modules.Farm:Describe()
    end,
})

local TRAINING = {
    Reach = 5,
    TickSeconds = 1,
    GoalRetry = 120,
    Windows = {"WelcomeBack", "DailyGifts", "MoonEggCard", "GiftCard"},
}

function Modules.Training:PerSecond()
    local data = Modules.Data
    local config = Game.Config
    local trail = config.trailForce(LocalPlayer:GetAttribute("Trail"))
    local gain = config.trainingForcePerSecond(data:Number("TrainingLevel"), LocalPlayer:GetAttribute("ForceBoost"), trail)
    local axe, mount = data:Number("AxeBonus"), data:Number("MountBonus")
    return math.max(gain * (axe > 0 and axe or 1) * (mount > 0 and mount or 1), 1)
end

function Modules.Training:Spot()
    local plot = Modules.Walk:Plot()
    local base = plot and plot:FindFirstChild("Base")
    local training = base and base:FindFirstChild("Training")
    return training and training:FindFirstChild("TrainingSpot")
end

function Modules.Training:Run()
    if LocalPlayer:GetAttribute("Training") == true then
        task.wait(TRAINING.TickSeconds)
        return true
    end
    if not Modules.Walk:Home() then
        return false
    end
    local spot = self:Spot()
    if not spot or not Modules.Walk:To(spot.Position, TRAINING.Reach) then
        return false
    end
    return waitUntil(4, function()
        return LocalPlayer:GetAttribute("Training") == true
    end)
end

function Modules.Training:FindBubble(times)
    local gui = PlayerData.Gui:FindFirstChild("TrainPops")
    for _, bubble in gui and gui:GetChildren() or {} do
        local label = bubble:FindFirstChild("Times", true)
        local button = bubble:FindFirstChild("Button", true)
        local shown = label and tonumber(string.match(label.Text, "[%d%.]+"))
        if button and button.Interactable and shown and math.abs(shown - times) < 0.06 then
            return button
        end
    end
    return nil
end

function Modules.Training:Pop(id, times)
    task.wait(0.4 + math.random() * 0.8)
    if LocalPlayer:GetAttribute("Training") ~= true or Script.Destroyed then
        return
    end
    local button = type(times) == "number" and self:FindBubble(times)
    if not button or not tap(button) or button.Interactable then
        Remotes.TrainPop:FireServer(id)
    end
end

function Modules.Training:Start()
    Root:Connect(Remotes.TrainPop.OnClientEvent, function(kind, id, times, product)
        if kind == "Show" and product == nil and Modules.Control:IsOn("Train") then
            Modules.Errors:Guard("Auto Train", self.Pop, self, id, times)
        end
    end)
end

function Modules.Training:CloseWindows()
    if Modules.Data:Step() then
        return
    end
    for _, name in TRAINING.Windows do
        local gui = PlayerData.Gui:FindFirstChild(name)
        local window = gui and gui:IsA("ScreenGui") and gui.Enabled and gui:FindFirstChild("Window", true)
        local header = window and window.Visible and window:FindFirstChild("Header")
        local close = header and header:FindFirstChild("Close")
        local button = close and close:FindFirstChild("Button")
        if button then
            task.wait(1.5 + math.random())
            if gui.Enabled then
                tap(button)
            end
            return
        end
    end
end

Modules.Control:Add({
    Name = "Auto Train",
    Key = "Train",
    Ready = function()
        return Modules.Farm:Choice() == "Train"
    end,
    Run = function()
        local isTraining = Modules.Training:Run()
        if not isTraining then
            Modules.Farm.Goal = nil
            Modules.Farm.NoGoalUntil = os.clock() + TRAINING.GoalRetry
            Modules.Farm.DecidedAt = 0
        end
        return isTraining
    end,
    Detail = function()
        return Modules.Farm.Goal and Modules.Farm.Goal.Zone
    end,
})

local REWARDS = {
    Titles = {"Quests", "Daily Gift", "Offline Cash", "Pet Index", "Moon Egg", "Free Gift"},
    Interval = 5,
    Retry = 30,
    FullRetry = 600,
    GiftReach = 7,
    GiftTries = 3,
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
    ["Quests"] = function(self)
        for _, quest in Modules.Data:List("Quests") do
            if quest.done == true and Remotes.Quest and self:Once(`Quest{quest.id}`) then
                Remotes.Quest:FireServer(quest.id)
            end
        end
    end,
    ["Daily Gift"] = function(self)
        local opensAt = LocalPlayer:GetAttribute("DailyNext")
        if Remotes.Daily and type(opensAt) == "number" and opensAt <= workspace:GetServerTimeNow() and self:Once("Daily") then
            if Remotes.Daily:InvokeServer("claim") == "Full" then
                self.Sent.Daily = os.clock() + REWARDS.FullRetry
            end
        end
    end,
    ["Offline Cash"] = function(self)
        local window = PlayerData.Gui:FindFirstChild("WelcomeBack")
        if Remotes.Offline and window and window:IsA("ScreenGui") and window.Enabled and self:Once("Offline") then
            Remotes.Offline:FireServer("claim")
        end
    end,
    ["Pet Index"] = function(self)
        if not Remotes.Index or not Game.Registry then
            return
        end
        local found, claimed = Modules.Data:Set("IndexFound"), Modules.Data:Set("IndexClaimed")
        local bonuses = Game.Config.BaseSkins and Game.Config.BaseSkins.HatchBonus or {}
        local skins = Modules.Data:Set("BaseSkinsUnlocked")
        local function claim(key, pets)
            local isComplete = #pets > 0
            for _, species in pets do
                isComplete = isComplete and found[species] == true
            end
            local lacksSkin = bonuses[key] ~= nil and not skins[key] and self.Sent[`Index{key}`] == nil
            if isComplete and (not claimed[key] or lacksSkin) and self:Once(`Index{key}`) then
                Remotes.Index:FireServer(key)
            end
        end
        for _, tier in Game.Config.Tiers do
            claim(tier, Game.Config.PetPools[tier] or {})
        end
        for _, zone in Game.Registry.zones() do
            claim(Game.Registry.indexKey(zone), Game.Registry.zonePets(zone))
        end
        local best, bonus = nil, bonuses[LocalPlayer:GetAttribute("BaseSkin") or ""] or 0
        for skin in skins do
            if (bonuses[skin] or 0) > bonus then
                best, bonus = skin, bonuses[skin]
            end
        end
        if best and Remotes.BaseSkin and self:Once("BaseSkin") then
            Remotes.BaseSkin:FireServer("Wear", best)
        end
    end,
    ["Moon Egg"] = function(self)
        for _, egg in Services.CollectionService:GetTagged("MoonEgg") do
            local endsAt = egg:GetAttribute("Ends")
            local isReady = type(endsAt) == "number" and endsAt <= workspace:GetServerTimeNow()
            local isMine = egg:GetAttribute("Owner") == LocalPlayer.UserId
            if Remotes.MoonEgg and isMine and isReady and egg:GetAttribute("Opening") ~= true and Modules.Walk:IsHome() and self:Once("MoonEgg") then
                Remotes.MoonEgg:FireServer("open")
            end
        end
    end,
}

function Modules.Rewards:Step()
    if Modules.Data:Step() or not Modules.Character:IsAlive() then
        return
    end
    for _, title in REWARDS.Titles do
        if self.Selected[title] and self.Claims[title] then
            Modules.Errors:Guard(title, self.Claims[title], self)
        end
    end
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

Modules.Rewards.GiftJob = Modules.Control:Add({
    Name = "Free Gift",
    Key = "Claim",
    Tries = 0,
    Ready = function(job)
        local isOpen = Remotes.FreeGift and LocalPlayer:GetAttribute("FreeGiftClaimed") ~= true and EggGame:GetAttribute("GardenOn") ~= true
        local isFree = not Modules.Data:Step() and not Modules.Data:IsCarrying() and Modules.Walk:IsHome()
        return isOpen and isFree and job.IsMember == true and job.Tries < REWARDS.GiftTries and Modules.Rewards.Selected["Free Gift"] == true
    end,
    Run = function(job)
        local gift = Game.Shared.Layout.Gift
        local spot = Game.Layout.point(Game.Zones.frameOf(Modules.Walk:Plot()), gift.X, gift.Depth, 0)
        job.Tries += 1
        job.RetryAt = os.clock() + REWARDS.FullRetry
        if Modules.Walk:To(spot, REWARDS.GiftReach) then
            pause()
            Remotes.FreeGift:FireServer("claim")
            waitUntil(3, function()
                return LocalPlayer:GetAttribute("FreeGiftClaimed") == true
            end)
        end
        return true
    end,
})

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
    ["Auto Chop"] = "auto farm, tree, axe, wood, fruit, afk",
    ["Zone"] = "forest, tree, area, best",
    ["Auto Train"] = "force, strength, log, power",
    ["Auto Feed"] = "fruit, egg, incubator, xp",
    ["Auto Take Eggs"] = "collect, incubator, grow",
    ["Take Eggs At"] = "egg, tier, smart, rarity",
    ["Auto Place Eggs"] = "pen, put, incubate",
    ["Auto Hatch"] = "egg, open, pet",
    ["Auto Equip Best"] = "pets, best pets, income",
    ["Auto Sell"] = "pets, cash, money, inventory",
    ["Sell Rarities"] = "common, rare, epic, tier, filter",
    ["Keep Mutated"] = "mutation, protect, lock",
    ["Keep Giant"] = "big, protect, lock",
    ["Auto Upgrade"] = "buy, shop, cash, level",
    ["Upgrades"] = "training, incubator, pen, trail, axe, mount",
    ["Auto Claim"] = "rewards, collect, quests, daily, free",
    ["Rewards"] = "quests, daily, offline, index, gift",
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
    Description = `Chop a Tree V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "ChopATree",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/ChopATree/Languages/{}.json",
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
    local gift = Game.Shared.FreeGift
    local success, isMember = pcall(LocalPlayer.IsInGroup, LocalPlayer, gift and gift.GroupId)
    Modules.Rewards.GiftJob.IsMember = success and isMember
end)
Root:Loop("Windows", 3, function()
    if Modules.Control:IsOn("Train") then
        Modules.Training:CloseWindows()
    end
end)
Root:Loop("Auto Hatch", 1, function()
    if Modules.Control:IsOn("Hatch") then
        Modules.Pets:Hatch()
    end
end)
Root:Loop("Auto Equip Best", 1, function()
    if Modules.Control:IsOn("Equip") then
        Modules.Pets:EquipBest()
    end
end)
Root:Loop("Auto Claim", REWARDS.Interval, function()
    if Modules.Control:IsOn("Claim") then
        Modules.Rewards:Step()
    end
end)
Root:Connect(LocalPlayer:GetAttributeChangedSignal("Hatched"), function()
    Modules.Pets.Hatched += 1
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
        Icon = "axe",
        Color = COLORS.Orange,
    },
    {
        Title = "Eggs & Pets",
        Icon = "egg",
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
            Modules.Farm.DecidedAt = 0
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
            Modules.Farm.DecidedAt = 0
        end,
    })
    local StatusLabel = AutoSection:Label({
        Title = "Status",
        Icon = "play",
        Color = COLORS.Green,
    })

    local TreesSection = Tabs.Farming:Section({
        Title = "Trees",
    })
    addSwitch(TreesSection, "Auto Chop", "Chop", "axe", COLORS.Orange)
    TreesSection:Dropdown({
        Title = "Zone",
        Icon = "trees",
        Color = COLORS.Green,
        Values = Modules.Farm:ZoneTitles(),
        Default = FARM.Best,
        Callback = function(zone)
            Modules.Farm.Zone = zone
            Modules.Farm.Goal = nil
            Modules.Farm.DecidedAt = 0
        end,
    })

    local TrainingSection = Tabs.Farming:Section({
        Title = "Training",
    })
    addSwitch(TrainingSection, "Auto Train", "Train", "dumbbell", COLORS.Red)

    refreshPage(Tabs.Farming, "Farming Page", 0.5, function()
        show(StatusLabel, Modules.Control:Describe())
    end)
end

do
    local Tab = Tabs["Eggs & Pets"]
    local EggsSection = Tab:Section({
        Title = "Eggs",
    })
    addSwitch(EggsSection, "Auto Feed", "Feed", "apple", COLORS.Red)
    addSwitch(EggsSection, "Auto Take Eggs", "Take", "hand", COLORS.Orange)
    EggsSection:Dropdown({
        Title = "Take Eggs At",
        Icon = "egg",
        Color = COLORS.Yellow,
        Values = Modules.Eggs:Titles(),
        Default = EGGS.Smart,
        Callback = function(title)
            Modules.Eggs.TakeAt = title
        end,
    })
    addSwitch(EggsSection, "Auto Place Eggs", "Place", "fence", COLORS.Green)
    addSwitch(EggsSection, "Auto Hatch", "Hatch", "egg", COLORS.Cyan)

    local PetsSection = Tab:Section({
        Title = "Pets",
    })
    addSwitch(PetsSection, "Auto Equip Best", "Equip", "star", COLORS.Yellow)
    addSwitch(PetsSection, "Auto Sell", "Sell", "banknote", COLORS.Green)
    local rarities = table.move(Game.Config.Tiers, 1, PETS.SellRarities, 1, {})
    Modules.Pets.Selected = selected(rarities)
    PetsSection:Dropdown({
        Title = "Sell Rarities",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = table.clone(Game.Config.Tiers),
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
    local function number(value)
        return Game.Config.formatNumber(value)
    end

    local SessionSection = Tabs.Stats:Section({
        Title = "Session",
    })
    local labels = {}
    for _, entry in {
        {"Runtime", "timer", COLORS.Blue},
        {"Fruits", "apple", COLORS.Red},
        {"Hatched", "egg", COLORS.Yellow},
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
        {"Cash", "banknote", COLORS.Green},
        {"Cash per Second", "trending-up", COLORS.Green},
        {"Force", "dumbbell", COLORS.Orange},
        {"Force per Second", "zap", COLORS.Yellow},
        {"Forest Closes In", "clock", COLORS.Cyan},
    } do
        labels[entry[1]] = StatsSection:Label({
            Title = entry[1],
            Icon = entry[2],
            Color = entry[3],
        })
    end

    refreshPage(Tabs.Stats, "Stats Page", 1, function()
        show(labels["Runtime"], Modules.Format.Duration(os.clock() - Modules.Control.StartedAt))
        show(labels["Fruits"], tostring(Modules.Farm.Secured))
        show(labels["Hatched"], tostring(Modules.Pets.Hatched))
        show(labels["Upgrades"], tostring(Modules.Upgrades.Bought))
        show(ProblemLabel, Modules.Errors.Last or "None")
        show(labels["Cash"], number(PlayerData.Cash.Value))
        show(labels["Cash per Second"], number(Modules.Data:Number("IncomePerSecond")))
        show(labels["Force"], number(Modules.Data:Number("Force")))
        show(labels["Force per Second"], number(Modules.Training:PerSecond()))
        local left = Modules.Farm:TimeLeft()
        show(labels["Forest Closes In"], left <= 0 and "Closed" or left == math.huge and "Open" or Modules.Format.Duration(left))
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
