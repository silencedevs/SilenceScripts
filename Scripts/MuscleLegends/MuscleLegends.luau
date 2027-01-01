local LINKS = {
    Root = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/",
    Discord = "https://discord.gg/9eFf93Kg8D",
    GitHub = "https://github.com/silencedevs/SilenceScripts",
}
local VERSION = "5.2.1"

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
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    RunService = game:GetService("RunService"),
    SoundService = game:GetService("SoundService"),
    StarterGui = game:GetService("StarterGui"),
    Stats = game:GetService("Stats"),
    TeleportService = game:GetService("TeleportService"),
    VirtualUser = game:GetService("VirtualUser"),
}

local Environment = type(getgenv) == "function" and getgenv() or _G

if Environment.SilenceMuscleLegends then
    Environment.SilenceMuscleLegends:Destroy()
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
    if Environment.SilenceMuscleLegends == self then
        Environment.SilenceMuscleLegends = nil
    end
end

Environment.SilenceMuscleLegends = Script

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
    Leaderstats = LocalPlayer:WaitForChild("leaderstats"),
    MachineInUse = LocalPlayer:WaitForChild("machineInUse"),
    CurrentMap = LocalPlayer:WaitForChild("currentMap"),
    Quests = LocalPlayer:WaitForChild("Quests"),
    Consumables = LocalPlayer:WaitForChild("consumablesFolder"),
    BoostTimers = LocalPlayer:WaitForChild("boostTimersFolder"),
    Generators = LocalPlayer:WaitForChild("petConsumableGenerationFolder"),
}

local Shared = Services.ReplicatedStorage:WaitForChild("shared")
local World = {
    MuscleKing = Shared:WaitForChild("state"):WaitForChild("World"):WaitForChild("muscleKing"),
    Brawl = Shared:WaitForChild("state"):WaitForChild("Brawl"),
}

local Events = Services.ReplicatedStorage:WaitForChild("rEvents")
local Remotes = {
    Machine = Events:WaitForChild("machineInteractRemote"),
    Travel = Events:WaitForChild("areaTravelRemote"),
    SaveSetting = Events:WaitForChild("savePlayerSizeEvent"),
    ShowPets = Events:WaitForChild("showPetsEvent"),
    EquipPet = Events:WaitForChild("equipPetEvent"),
    Rebirth = Events:WaitForChild("rebirthRemote"),
    Ultimates = Events:WaitForChild("ultimatesRemote"),
    Brawl = Events:WaitForChild("brawlEvent"),
    Body = Events:WaitForChild("changeSpeedSizeRemote"),
    Quests = Events:WaitForChild("questsEvent"),
    Crystals = Events:WaitForChild("openCrystalRemote"),
    PetShop = Events:WaitForChild("cPetShopRemote"),
    EvolvePet = Events:WaitForChild("petEvolveEvent"),
    EvolveAura = Events:WaitForChild("evolvePowerUpEvent"),
    SellPet = Events:WaitForChild("sellPetEvent"),
    SellAura = Events:WaitForChild("sellPowerUpEvent"),
    Enchant = Events:WaitForChild("petEnchantRemote"),
    Trade = Events:WaitForChild("tradingEvent"),
    DailyReward = Events:WaitForChild("dailyRewardRemote"),
    FreeGift = Events:WaitForChild("freeGiftClaimRemote"),
    Chest = Events:WaitForChild("checkChestRemote"),
    Group = Events:WaitForChild("groupRemote"),
    Code = Events:WaitForChild("codeRemote"),
    Wheel = Events:WaitForChild("openFortuneWheelRemote"),
    Boost = Events:WaitForChild("consumeBoostEvent"),
    Gift = Events:WaitForChild("giftRemote"),
    ClanQuests = Events:FindFirstChild("clanQuestRemote"),
    Muscle = LocalPlayer:WaitForChild("muscleEvent"),
    EquipAura = LocalPlayer:WaitForChild("equipPowerUpEvent"),
}

local Animations = Shared:WaitForChild("assets"):WaitForChild("animations")
local Folders = {
    AttackMoves = Animations:WaitForChild("attackMoveAnims"),
    Punches = Animations:WaitForChild("gameAnims"):WaitForChild("Tools"):WaitForChild("Punch"):WaitForChild("attacks"),
    ToolAnimations = Animations:WaitForChild("gameAnims"):WaitForChild("Tools"),
    Machines = workspace:WaitForChild("machinesFolder"),
    Areas = workspace:WaitForChild("areaCircles"),
    MapCrystals = workspace:WaitForChild("mapCrystalsFolder"),
    Treadmills = workspace:WaitForChild("Treadmills"),
    Ultimates = Shared:WaitForChild("catalogs"):WaitForChild("gameUltimatesFolder"),
    Quests = Shared:WaitForChild("catalogs"):WaitForChild("Quests"),
    QuestCharacters = workspace:WaitForChild("questsNpcs"),
    Crystals = Shared:WaitForChild("catalogs"):WaitForChild("crystalChances"),
    CrystalPrices = Shared:WaitForChild("catalogs"):WaitForChild("crystalPrices"),
    PetShop = Shared:WaitForChild("runtime"):WaitForChild("cPetShopFolder"),
    TradeSessions = Shared:WaitForChild("runtime"):WaitForChild("tradeSessions"),
    FreeGifts = Shared:WaitForChild("catalogs"):WaitForChild("freeGiftsRewardList"),
    RewardTimers = Shared:WaitForChild("catalogs"):WaitForChild("neededTimers"),
    FortuneWheel = Shared:WaitForChild("catalogs"):WaitForChild("fortuneWheelChances"):WaitForChild("Fortune Wheel"),
    BoostEffects = Shared:WaitForChild("catalogs"):WaitForChild("boostDescs"),
}

local Modules = {
    Errors = {},
    Format = {},
    Character = {},
    Machines = {},
    Control = {},
    Tracker = {},
    Pets = {},
    Auras = {},
    Reps = {},
    Training = {},
    Farming = {},
    Shop = {},
    Combat = {},
    Brawl = {},
    Bosses = {},
    Quests = {},
    Crystals = {},
    PetShop = {},
    Evolve = {},
    Enchant = {},
    Trade = {},
    Boosts = {},
    Gifts = {},
    Rewards = {},
    Codes = {},
    Wheel = {},
    Teleport = {},
    Inspect = {},
    Aurora = {},
    CandyShop = {},
    Body = {},
    Webhook = {},
    Protection = {},
    Display = {},
    AntiLag = {},
    Reconnect = {},
    Servers = {},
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

function Modules.Format.Short(value)
    return (Modules.Format.Number(value):gsub("%.?0+(%a)$", "%1"))
end

function Modules.Format.FullNumber(value)
    local grouped = string.format("%.0f", value):reverse():gsub("%d%d%d", "%0,"):reverse()
    return (grouped:gsub("^(-?),", "%1"))
end

function Modules.Format.Parse(text)
    local compact = text:gsub("%s", "")
    local ungrouped = compact:gsub("[.,]%d%d%d", "")
    if ungrouped:match("^%d%d?%d?$") then
        compact = compact:gsub("[.,]", "")
    else
        compact = compact:gsub(",", ".")
    end
    local digits, letters = compact:match("^(%d+%.?%d*)(%a*)$")
    if not digits then
        return nil
    end
    if letters == "" then
        return math.round(tonumber(digits))
    end
    for _, suffix in NUMBER_SUFFIXES do
        if suffix[2]:lower() == letters:lower() then
            return math.round(tonumber(digits) * suffix[1])
        end
    end
    return nil
end

function Modules.Format.Duration(seconds)
    seconds = math.floor(seconds)
    local days = seconds // 86400
    local clock = string.format("%02d:%02d:%02d", seconds % 86400 // 3600, seconds % 3600 // 60, seconds % 60)
    return days > 0 and `{days}d {clock}` or clock
end

Modules.Character.Spawned = Instance.new("BindableEvent")
Root:Add(function()
    if Modules.Character.ToolWatch then
        Modules.Character.ToolWatch:Disconnect()
    end
    Modules.Character.Spawned:Destroy()
end)

function Modules.Character:StopPose(model, tool)
    task.wait(0.1)
    local poses = Folders.ToolAnimations:FindFirstChild(tool.Name)
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not poses or not animator or model:FindFirstChild(tool.Name) then
        return
    end
    local ids = {}
    for _, pose in poses:GetDescendants() do
        if pose:IsA("Animation") then
            ids[pose.AnimationId] = true
        end
    end
    for _, track in animator:GetPlayingAnimationTracks() do
        if track.Animation and ids[track.Animation.AnimationId] then
            track:Stop()
        end
    end
end

function Modules.Character:WatchTools(model)
    if self.ToolWatch then
        self.ToolWatch:Disconnect()
    end
    self.ToolWatch = model.ChildRemoved:Connect(function(tool)
        if tool:IsA("Tool") then
            self:StopPose(model, tool)
        end
    end)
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
    self:WatchTools(model)
    self.Spawned:Fire()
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

function Modules.Character:WaitForLife(seconds)
    return waitUntil(seconds, function()
        return self:Refresh()
    end)
end

function Modules.Character:MoveTo(cframe)
    if not self:IsAlive() then
        return false
    end
    Modules.Machines:Leave()
    if not self:IsAlive() then
        return false
    end
    self.Root.CFrame = cframe
    self.Root.AssemblyLinearVelocity = Vector3.zero
    self.Root.AssemblyAngularVelocity = Vector3.zero
    return true
end

local MOUNT = {
    Attempts = 4,
    ButtonAttempts = 2,
    Timeout = 1.5,
    Settle = 0.2,
}

function Modules.Machines:Current()
    local seat = PlayerData.MachineInUse.Value
    return seat and seat.Parent
end

function Modules.Machines:Leave()
    if not PlayerData.MachineInUse.Value then
        return
    end
    if Modules.Character:IsAlive() and Modules.Character.Humanoid.SeatPart then
        Modules.Character.Humanoid.Sit = false
        Modules.Character.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    else
        Remotes.Machine:InvokeServer("leaveMachine")
    end
    waitUntil(1, function()
        return PlayerData.MachineInUse.Value == nil
    end)
end

function Modules.Machines:IsOccupied(machine)
    local user = machine:GetAttribute("InUseUserId")
    return user ~= nil and user ~= 0 and user ~= LocalPlayer.UserId
end

function Modules.Machines:FindSeat(machine)
    local seat = machine:FindFirstChild("interactSeat")
    if seat then
        return seat
    end
    local position = machine:GetPivot().Position
    LocalPlayer:RequestStreamAroundAsync(position, 5)
    Modules.Character:MoveTo(CFrame.new(position + Vector3.yAxis * 10))
    return machine:WaitForChild("interactSeat", 5)
end

function Modules.Machines:PressButton(seat)
    if type(firesignal) ~= "function" or self.ButtonFails then
        return false
    end
    for _, gui in PlayerData.Gui:GetChildren() do
        if gui.Name == "machineGui" and gui:IsA("BillboardGui") and gui.Adornee == seat then
            local button = gui:FindFirstChild("interactButton")
            if button then
                return (pcall(firesignal, button.Activated))
            end
        end
    end
    return false
end

function Modules.Machines:Mount(machine)
    local buttonFailed = self.ButtonFails == true
    for attempt = 1, MOUNT.Attempts do
        if not Modules.Character:IsAlive() or not machine.Parent or self:IsOccupied(machine) then
            return false
        end
        local seat = self:FindSeat(machine)
        if not seat then
            return false
        end
        if PlayerData.MachineInUse.Value == seat then
            return true
        end
        Modules.Body:Shrink()
        Modules.Character:MoveTo(seat.CFrame + Vector3.yAxis * 3)
        task.wait(MOUNT.Settle + Modules.Reps:Ping() / 1000)
        local pressed = attempt <= MOUNT.ButtonAttempts and self:PressButton(seat)
        local accepted = pressed or Remotes.Machine:InvokeServer("useMachine", seat)
        local mounted = accepted and waitUntil(MOUNT.Timeout, function()
            return PlayerData.MachineInUse.Value == seat
        end)
        if mounted then
            self.ButtonFails = not pressed and buttonFailed
            return true
        end
        buttonFailed = buttonFailed or pressed
    end
    return false
end

Modules.Control.Priority = {
    Boss = 1,
    Event = 2,
    Kill = 3,
    Quest = 4,
    Training = 5,
    Home = 6,
}
Modules.Control.Jobs = {}
Modules.Control.Session = Scope.new(Root)
Modules.Control.Watcher = Scope.new(Root)

function Modules.Control:Add(job)
    job.Enabled = job.Enabled == true
    table.insert(self.Jobs, job)
    table.sort(self.Jobs, function(first, second)
        return first.Priority < second.Priority
    end)
    return job
end

function Modules.Control:IsReady(job)
    if not job.Enabled and not (job.IsWanted and job.IsWanted()) then
        return false
    end
    if not job.Ready then
        return true
    end
    local success, ready = Modules.Errors:Guard(job.Name, job.Ready, job)
    return success and ready == true
end

function Modules.Control:Pick()
    local inBrawl = Modules.Brawl:IsInside(Modules.Character.Model)
    for _, job in self.Jobs do
        local leavesBrawl = inBrawl and job.Priority > self.Priority.Quest and job ~= self.Homecoming
        if not leavesBrawl and self:IsReady(job) then
            local returnsFirst = job.NeedsPlace and job:NeedsPlace() and self:IsReady(self.Homecoming)
            return returnsFirst and self.Homecoming or job
        end
    end
    return nil
end

function Modules.Control:Halt()
    local job = self.Current
    self.Current = nil
    self.Run = nil
    self.Session:Clean()
    Modules.Training:PutPartBack()
    Modules.Training:HidePart(nil)
    if job and job.Stop then
        Modules.Errors:Guard(job.Name, job.Stop, job)
    end
    Modules.Body:Restore()
end

function Modules.Control:Start(job)
    self.Current = job
    if not job.TrainsOnMachine then
        Modules.Farming:DropMachinePets()
    end
    Modules.Protection:ReleaseHold()
    local run = {}
    self.Run = run
    self.Session:Spawn(function()
        while self.Run == run do
            local success = Modules.Errors:Guard(job.Name, job.Run, job, self.Session)
            task.wait(success and job.Interval or 1)
        end
    end)
end

local RETURN = {
    RespawnSeconds = 15,
    SettleSeconds = 0.5,
    Attempts = 3,
    HangSeconds = 60,
}

function Modules.Control:Here()
    return {
        CFrame = Modules.Character.Root.CFrame,
        Machine = Modules.Machines:Current(),
        Map = PlayerData.CurrentMap.Value,
        InBrawl = Modules.Brawl:IsInside(Modules.Character.Model),
    }
end

function Modules.Control:CanReturnTo(place)
    return place.InBrawl == Modules.Brawl:IsInside(Modules.Character.Model)
end

function Modules.Control:GoTo(place)
    local hasArrived = Modules.Machines:TravelTo(place.Map)
    Modules.Body:RestoreNow()
    if not hasArrived then
        return false
    end
    if not place.Machine or not Modules.Machines:Mount(place.Machine) then
        return Modules.Character:MoveTo(place.CFrame)
    end
    return true
end

function Modules.Control:IsAt(place)
    return Modules.Machines:IsInMap(place.Map) and Modules.Machines:Current() == place.Machine
end

function Modules.Control:ReturnToOrigin()
    local origin = self.Origin
    self.Origin = nil
    if not origin or not Modules.Character:WaitForLife(RETURN.RespawnSeconds) or not self:CanReturnTo(origin) then
        return
    end
    task.wait(RETURN.SettleSeconds)
    if origin.Machine and self:IsAt(origin) then
        return
    end
    self:GoTo(origin)
    task.wait(RETURN.SettleSeconds)
    if not self:IsAt(origin) then
        self:GoTo(origin)
    end
end

function Modules.Control:Step()
    if not Modules.Character:IsAlive() and not Modules.Character:Refresh() then
        if self.Current then
            self:Halt()
        end
        return
    end
    if self.Home and self.Home.InBrawl and not self:CanReturnTo(self.Home) then
        self.Home = nil
    end
    local job = self:Pick()
    if job == self.Current then
        return
    end
    if job and job.ReturnsHome and not self.Home then
        self.Home = self:Here()
    elseif job and job.Priority >= self.Priority.Training and job ~= self.Homecoming then
        self.Home = nil
    end
    local previous = self.Current
    self:Halt()
    if not job and previous.ReturnsHome then
        self.Origin = nil
    end
    if job then
        self.Origin = self.Origin or self:Here()
        self:Start(job)
    end
end

function Modules.Control:IsNeeded()
    if self.Current or self.Home then
        return true
    end
    for _, job in self.Jobs do
        if job.Enabled and job ~= self.Homecoming then
            return true
        end
    end
    return false
end

function Modules.Control:Wake()
    if self.Awake and os.clock() - self.SteppedAt < RETURN.HangSeconds then
        return
    end
    self.Awake = true
    self.SteppedAt = os.clock()
    self.Watcher:Clean()
    self.Watcher:Spawn(function()
        while self:IsNeeded() do
            self.SteppedAt = os.clock()
            Modules.Errors:Guard("Control", self.Step, self)
            task.wait(0.1)
        end
        self.Awake = false
        self.Origin = nil
    end)
end

function Modules.Control:SetEnabled(job, enabled)
    if job.Enabled == enabled then
        return
    end
    job.Enabled = enabled
    if enabled then
        self:Wake()
    elseif self.Current == job and not job.ReturnsHome then
        self.Home = nil
    end
end

function Modules.Control:Waiting()
    local names = {}
    for _, job in self.Jobs do
        if job.Enabled and job ~= self.Current and job ~= self.Homecoming then
            table.insert(names, job.Name)
        end
    end
    return names
end

Modules.Control.Homecoming = Modules.Control:Add({
    Name = "Returning",
    ReturnsHome = true,
    Priority = Modules.Control.Priority.Home,
    Enabled = true,
    Ready = function()
        return Modules.Control.Home ~= nil and Modules.Control:CanReturnTo(Modules.Control.Home)
    end,
    Run = function(job)
        local home = Modules.Control.Home
        if not home then
            return
        end
        if job.Goal ~= home then
            job.Goal = home
            job.Misses = 0
        end
        local hasArrived = Modules.Control:GoTo(home)
        if not Modules.Character:IsAlive() then
            return
        end
        if not hasArrived then
            job.Misses += 1
            if job.Misses < RETURN.Attempts then
                task.wait(1)
                return
            end
            Modules.Character:MoveTo(home.CFrame)
        end
        Modules.Control.Home = nil
    end,
})

local PACE = {
    Window = 300,
    Minimum = 5,
    Idle = 15,
    SampleInterval = 3,
}

Modules.Tracker.StartedAt = os.clock()
Modules.Tracker.Stats = {
    {
        Title = "Strength",
        Icon = "biceps-flexed",
        Color = COLORS.Yellow,
        Object = PlayerData.Leaderstats:WaitForChild("Strength"),
    },
    {
        Title = "Rebirths",
        Icon = "refresh-cw",
        Color = COLORS.Orange,
        Object = PlayerData.Leaderstats:WaitForChild("Rebirths"),
    },
    {
        Title = "Durability",
        Icon = "shield",
        Color = COLORS.Blue,
        Object = LocalPlayer:WaitForChild("Durability"),
    },
    {
        Title = "Agility",
        Icon = "zap",
        Color = COLORS.Green,
        Object = LocalPlayer:WaitForChild("Agility"),
    },
    {
        Title = "Gems",
        Icon = "gem",
        Color = COLORS.Cyan,
        Object = LocalPlayer:WaitForChild("Gems"),
    },
    {
        Title = "Kills",
        Icon = "swords",
        Color = COLORS.Purple,
        Object = PlayerData.Leaderstats:WaitForChild("Kills"),
    },
    {
        Title = "Good Karma",
        Icon = "hand-heart",
        Color = COLORS.Cyan,
        Object = LocalPlayer:WaitForChild("goodKarma"),
    },
    {
        Title = "Evil Karma",
        Icon = "skull",
        Color = COLORS.Red,
        Object = LocalPlayer:WaitForChild("evilKarma"),
    },
    {
        Title = "Brawls",
        Icon = "trophy",
        Color = COLORS.Yellow,
        Object = PlayerData.Leaderstats:WaitForChild("Brawls"),
    },
}

function Modules.Tracker:Reset()
    self.StartedAt = os.clock()
    for _, stat in self.Stats do
        stat.Value = stat.Object.Value
        stat.Gained = 0
        stat.Samples = {}
    end
end

function Modules.Tracker:RestartPace()
    for _, stat in self.Stats do
        stat.Samples = {}
    end
end

function Modules.Tracker:Start()
    self:Reset()
    for _, stat in self.Stats do
        Root:Connect(stat.Object.Changed, function(value)
            local gained = math.max(value - stat.Value, 0)
            stat.Value = value
            if gained > 0 then
                stat.Gained += gained
                self:Sample(stat)
            end
        end)
    end
end

function Modules.Tracker:Format(value)
    return self.FullNumbers and Modules.Format.FullNumber(value) or Modules.Format.Number(value)
end

function Modules.Tracker:Describe(stat)
    if stat.Gained == 0 then
        return self:Format(stat.Value)
    end
    local separator = self.FullNumbers and "\n" or "  "
    return `{self:Format(stat.Value)}{separator}(+{self:Format(stat.Gained)})`
end

function Modules.Tracker:Sample(stat)
    local now = os.clock()
    if stat.Job ~= Modules.Control.Current or stat.Machine ~= PlayerData.MachineInUse.Value then
        stat.Job = Modules.Control.Current
        stat.Machine = PlayerData.MachineInUse.Value
        stat.Samples = {}
    end
    local samples = stat.Samples
    local previous = samples[#samples - 1]
    if previous and now - previous.Time < PACE.SampleInterval then
        table.remove(samples)
    end
    table.insert(samples, {
        Time = now,
        Gained = stat.Gained,
    })
    while now - samples[1].Time > PACE.Window do
        table.remove(samples, 1)
    end
end

function Modules.Tracker:Pace(stat)
    local samples = stat.Samples
    local first = samples[1]
    local last = samples[#samples]
    if not first then
        return nil
    end
    local duration = last.Time - first.Time
    local usualGap = duration / math.max(#samples - 1, 1)
    if os.clock() - last.Time > math.max(PACE.Idle, usualGap * 3) then
        return nil
    end
    if duration < PACE.Minimum then
        return "Measuring"
    end
    local format = self.FullNumbers and Modules.Format.FullNumber or Modules.Format.Number
    local separator = self.FullNumbers and "\n" or "  ·  "
    local perSecond = (last.Gained - first.Gained) / duration
    return `{format(perSecond * 3600)} / hour{separator}{format(perSecond * 86400)} / day`
end

local FLING = {
    Spin = 60,
    Margin = 15,
    Pushers = {"BodyVelocity", "BodyForce", "BodyThrust", "LinearVelocity", "VectorForce"},
}

local HOLD_REACH = 25

Modules.Protection.FlingScope = Scope.new(Root)
Modules.Protection.PushScope = Scope.new(Root)
Modules.Protection.HoldScope = Scope.new(Root)
Modules.Protection.WaterScope = Scope.new(Root)

function Modules.Protection:StopFling()
    if not Modules.Character:IsAlive() or PlayerData.MachineInUse.Value then
        return
    end
    local root = Modules.Character.Root
    local humanoid = Modules.Character.Humanoid
    local velocity = root.AssemblyLinearVelocity
    local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
    local jumpSpeed = humanoid.UseJumpPower and humanoid.JumpPower or math.sqrt(2 * workspace.Gravity * humanoid.JumpHeight)
    local tooFast = horizontal.Magnitude > humanoid.WalkSpeed * 1.2 + FLING.Margin
    local tooHigh = velocity.Y > jumpSpeed * 1.2 + FLING.Margin
    if tooFast or tooHigh then
        root.AssemblyLinearVelocity = Vector3.new(
            tooFast and 0 or velocity.X,
            tooHigh and 0 or velocity.Y,
            tooFast and 0 or velocity.Z
        )
    end
    if root.AssemblyAngularVelocity.Magnitude > FLING.Spin then
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

function Modules.Protection:RemovePusher(pusher)
    local part = pusher.Parent
    local isOnBody = part and part:IsA("BasePart") and part.Parent == Modules.Character.Model
    if not isOnBody or not table.find(FLING.Pushers, pusher.ClassName) then
        return
    end
    pusher:Destroy()
    local root = Modules.Character.Root
    root.AssemblyLinearVelocity = Vector3.new(0, math.min(root.AssemblyLinearVelocity.Y, 0), 0)
end

function Modules.Protection:WatchPushers()
    self.PushScope:Clean()
    local model = Modules.Character.Model
    if not model then
        return
    end
    self.PushScope:Connect(model.DescendantAdded, function(object)
        if table.find(FLING.Pushers, object.ClassName) then
            task.defer(self.RemovePusher, self, object)
        end
    end)
    for _, object in model:GetDescendants() do
        self:RemovePusher(object)
    end
end

function Modules.Protection:SetAntiFling(enabled)
    self.FlingScope:Clean()
    self.PushScope:Clean()
    if enabled then
        self:WatchPushers()
        self.FlingScope:Connect(Modules.Character.Spawned.Event, function()
            self:WatchPushers()
        end)
        self.FlingScope:Connect(Services.RunService.Heartbeat, function()
            self:StopFling()
        end)
    end
end

function Modules.Protection:ReleaseHold()
    if self.HoldAlign then
        self.HoldAlign.Enabled = false
    end
end

function Modules.Protection:DetachHold()
    if self.HoldAlign then
        self.HoldAttachment:Destroy()
        self.HoldAlign:Destroy()
        self.HoldAttachment = nil
        self.HoldAlign = nil
    end
end

function Modules.Protection:AttachHold()
    self:DetachHold()
    local attachment = Instance.new("Attachment")
    attachment.Name = "SilenceHold"
    attachment.Parent = Modules.Character.Root
    local align = Instance.new("AlignPosition")
    align.Name = "SilenceHold"
    align.Mode = Enum.PositionAlignmentMode.OneAttachment
    align.Attachment0 = attachment
    align.MaxForce = math.huge
    align.Responsiveness = 200
    align.Position = self.HeldCFrame.Position
    align.Enabled = false
    align.Parent = Modules.Character.Root
    self.HoldAttachment = attachment
    self.HoldAlign = align
end

function Modules.Protection:MoveHold(move, ...)
    self.IsMoving = true
    self:DetachHold()
    local success, result = Modules.Errors:Guard("Teleport", move, ...)
    if self.HeldCFrame and Modules.Character:IsAlive() then
        self.HeldCFrame = Modules.Character.Root.CFrame
    end
    self.IsMoving = false
    return success and result
end

function Modules.Protection:IsAtHold()
    local held = self.HeldCFrame
    return not held or (held.Position - Modules.Character.Root.Position).Magnitude <= HOLD_REACH
end

function Modules.Protection:CanHold()
    if PlayerData.MachineInUse.Value then
        return false
    end
    local job = Modules.Control.Current
    return not job or job.StaysInPlace ~= nil and job.StaysInPlace() and self:IsAtHold()
end

function Modules.Protection:UpdateHold()
    if self.IsMoving or not Modules.Character:IsAlive() then
        return
    end
    local canHold = self:CanHold()
    if not self.HeldCFrame then
        local place = not canHold and ( Modules.Combat.FollowPlace or Modules.Combat.Place or Modules.Control.Home)
        self.HeldCFrame = place and place.CFrame or Modules.Character.Root.CFrame
    end
    if not self.HoldAlign or self.HoldAlign.Parent ~= Modules.Character.Root then
        self:AttachHold()
    end
    if canHold and not self.HoldAlign.Enabled then
        Modules.Character:MoveTo(self.HeldCFrame)
        self.HoldAlign.Position = self.HeldCFrame.Position
    end
    self.HoldAlign.Enabled = canHold
end

function Modules.Protection:SetHoldPosition(enabled)
    self.HoldScope:Clean()
    if not enabled then
        return
    end
    self.HoldScope:Add(function()
        self:DetachHold()
        self.HeldCFrame = nil
    end)
    self.HoldScope:Loop("Hold Position", 0.2, function()
        self:UpdateHold()
    end)
end

local WATER = {
    Size = 2048,
    Thickness = 4,
    Surface = -9,
}

function Modules.Protection:UpdateWater()
    if not Modules.Character:IsAlive() then
        return
    end
    local platform = self.WaterPlatform
    local position = Modules.Character.Root.Position
    local offset = position - platform.Position
    if math.max(math.abs(offset.X), math.abs(offset.Z)) > WATER.Size / 4 then
        platform.Position = Vector3.new(position.X, platform.Position.Y, position.Z)
    end
    platform.CanCollide = position.Y > WATER.Surface
end

function Modules.Protection:SetWalkOnWater(enabled)
    self.WaterScope:Clean()
    if not enabled then
        return
    end
    local platform = Instance.new("Part")
    platform.Name = "SilenceWater"
    platform.Anchored = true
    platform.CanQuery = false
    platform.CanTouch = false
    platform.CastShadow = false
    platform.Transparency = 1
    platform.Size = Vector3.new(WATER.Size, WATER.Thickness, WATER.Size)
    platform.Position = Vector3.new(1e5, WATER.Surface - WATER.Thickness / 2, 1e5)
    platform.Parent = workspace
    self.WaterPlatform = platform
    self.WaterScope:Add(function()
        platform:Destroy()
    end)
    self.WaterScope:Loop("Walk on Water", 0.2, function()
        self:UpdateWater()
    end)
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

local TIMES_OF_DAY = {
    Day = 13.5,
    Night = 0.5,
}
local BLACK_SKY = "rbxasset://textures/blackBkg_square.png"
local DARKNESS = {
    Lighting = {
        Ambient = Color3.fromRGB(58, 60, 78),
        Brightness = 1,
        ColorShift_Bottom = Color3.new(),
        ColorShift_Top = Color3.new(),
        ExposureCompensation = 0,
        FogColor = Color3.fromRGB(8, 10, 24),
        OutdoorAmbient = Color3.fromRGB(80, 84, 115),
    },
    Atmosphere = {
        Density = 0,
        Glare = 0,
        Haze = 0,
    },
    Sky = {
        SkyboxBk = BLACK_SKY,
        SkyboxDn = BLACK_SKY,
        SkyboxFt = BLACK_SKY,
        SkyboxLf = BLACK_SKY,
        SkyboxRt = BLACK_SKY,
        SkyboxUp = BLACK_SKY,
    },
}
local SCAN_PER_FRAME = 3000
local EFFECTS = {
    Classes = {
        Beam = true,
        Fire = true,
        ParticleEmitter = true,
        PointLight = true,
        Smoke = true,
        Sparkles = true,
        SpotLight = true,
        SurfaceLight = true,
        Trail = true,
    },
}
local ADS = {
    Folders = {
        RobloxAdBoards = true,
        UpdateNotifyModels = true,
    },
    Tags = {
        "BundleDisplay$",
        "MountPodium$",
    },
}
local TOGGLE = {
    Attempts = 4,
    Cooldown = 0.3,
}

Modules.Display.TimeScope = Scope.new(Root)
Modules.Display.TimeOfDay = "Original"
Modules.Display.NameScope = Scope.new(Root)
Modules.Display.StatsScope = Scope.new(Root)
Modules.Display.EffectsScope = Scope.new(Root)
Modules.Display.AdScope = Scope.new(Root)
Modules.Display.SoundScope = Scope.new(Root)
Modules.Display.OtherPetsScope = Scope.new(Root)
Modules.Display.RenderScope = Scope.new(Root)
Modules.Display.Wishes = {
    Effects = {},
    OtherPets = {},
}

function Modules.Display:Darken()
    local function darken(instance)
        for property, value in DARKNESS[instance.ClassName] or {} do
            self.TimeScope:Override(instance, property, value)
        end
    end
    self.TimeScope:Connect(Services.Lighting.ChildAdded, darken)
    darken(Services.Lighting)
    for _, instance in Services.Lighting:GetChildren() do
        darken(instance)
    end
end

function Modules.Display:RefreshTime()
    self.TimeScope:Clean()
    local isDark = self.IsDarkWanted and self.TimeOfDay ~= "Day"
    local clock = TIMES_OF_DAY[isDark and "Night" or self.TimeOfDay]
    if clock then
        self.TimeScope:Override(Services.Lighting, "ClockTime", clock)
    end
    if isDark then
        self:Darken()
    end
end

function Modules.Display:SetTimeOfDay(name)
    self.TimeOfDay = name
    self:RefreshTime()
end

function Modules.Display:SetDark(isWanted)
    self.IsDarkWanted = isWanted
    self:RefreshTime()
end

function Modules.Display:HideNameGui(scope)
    local model = Modules.Character.Model
    local head = model and model:WaitForChild("Head", 5)
    local gui = head and head:WaitForChild("nameGui", 5)
    if gui then
        scope:Override(gui, "Enabled", false)
    end
end

function Modules.Display:SetNameHidden(hidden)
    self.NameScope:Clean()
    if not hidden then
        return
    end
    local scope = Scope.new(self.NameScope)
    local function apply()
        scope:Clean()
        scope:Spawn(function()
            self:HideNameGui(scope)
        end)
    end
    self.NameScope:Connect(Modules.Character.Spawned.Event, apply)
    apply()
end

function Modules.Display:SetStatsHidden(hidden)
    self.StatsScope:Clean()
    if not hidden then
        return
    end
    self.StatsScope:Spawn(function()
        local gui = PlayerData.Gui:WaitForChild("gameGui", 10)
        local hud = gui and gui:WaitForChild("hudNewMenu", 10)
        local top = hud and hud:WaitForChild("Top", 10)
        local slots = top and top:WaitForChild("InfoSlots", 10)
        if slots then
            self.StatsScope:Override(slots, "Visible", false)
        end
    end)
    Services.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
    self.StatsScope:Add(function()
        Services.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
    end)
end

local GAME_OPTIONS = {
    Popups = {
        Attribute = "ShowPopups",
        Request = "showPopupsOption",
        Default = true,
    },
    SkipRebirth = {
        Attribute = "SkipRebirthAnimation",
        Request = "skipRebirthAnimationOption",
        Default = false,
    },
    ClanTag = {
        Attribute = "ShowClanTag",
        Request = "showClanTagOption",
        Default = true,
    },
}

function Modules.Display:GetPreferences()
    if not self.Preferences then
        self.Preferences = require(Services.ReplicatedStorage.client.controllers.PlayerPreferenceController)
    end
    return self.Preferences
end

function Modules.Display:Remember()
    self.Before = {
        OwnPets = self:AreOwnPetsHidden(),
        OtherPets = self:AreOtherPetsHidden(),
        Popups = self:IsOptionOn("Popups"),
        SkipRebirth = self:IsOptionOn("SkipRebirth"),
        ClanTag = self:IsOptionOn("ClanTag"),
    }
    self:Wish("OtherPets", "Hide Other Pets", self.Before.OtherPets)
end

function Modules.Display:Restore()
    self:SetOwnPetsHidden(self.Before.OwnPets)
    for key in GAME_OPTIONS do
        self:SetOption(key, self.Before[key])
    end
    self:ToggleOtherPets(self.Before.OtherPets)
end

function Modules.Display:AreOwnPetsHidden()
    return LocalPlayer:GetAttribute("PetsVisible") ~= true
end

function Modules.Display:SetOwnPetsHidden(hidden)
    self.Before.OwnPets = self.Before.OwnPets and hidden
    if self:AreOwnPetsHidden() ~= hidden then
        Remotes.ShowPets:FireServer(hidden and "hidePets" or "showPets")
    end
end

function Modules.Display:AreOtherPetsHidden()
    local success, shown = pcall(function()
        return self:GetPreferences():AreOtherPetsShown()
    end)
    return success and shown == false
end

function Modules.Display:ToggleOtherPets(hidden)
    for _ = 1, TOGGLE.Attempts do
        if self:AreOtherPetsHidden() == hidden then
            return
        end
        Modules.Errors:Guard("Hide Other Pets", function()
            local menu = PlayerData.Gui.gameGui.settingsNewMenu.Content.ListLayout.ScrollingFrame
            self:GetPreferences():TogglePetSetting(menu.OtherPets)
        end)
        task.wait(TOGGLE.Cooldown)
    end
end

function Modules.Display:Wish(feature, owner, isWanted)
    self.Wishes[feature][owner] = isWanted or nil
    return next(self.Wishes[feature]) ~= nil
end

function Modules.Display:SetOtherPetsHidden(owner, isWanted)
    local hidden = self:Wish("OtherPets", owner, isWanted)
    self.OtherPetsScope:Clean()
    self.OtherPetsScope:Spawn(function()
        self:ToggleOtherPets(hidden)
    end)
end

function Modules.Display:IsOptionOn(key)
    local option = GAME_OPTIONS[key]
    local value = LocalPlayer:GetAttribute(option.Attribute)
    if value == nil then
        return option.Default
    end
    return value
end

function Modules.Display:SetOption(key, enabled)
    local option = GAME_OPTIONS[key]
    if enabled == option.Default then
        self.Before[key] = enabled
    end
    if self:IsOptionOn(key) ~= enabled then
        LocalPlayer:SetAttribute(option.Attribute, enabled)
        Remotes.SaveSetting:FireServer(option.Request)
    end
end

function Modules.Display:SetEffectsHidden(owner, isWanted)
    local hidden = self:Wish("Effects", owner, isWanted)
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
        if EFFECTS.Classes[instance.ClassName] and instance.Enabled then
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

function Modules.Display:IsAd(instance)
    if ADS.Folders[instance.Name] then
        return true
    end
    for _, tag in Services.CollectionService:GetTags(instance) do
        for _, pattern in ADS.Tags do
            if string.find(tag, pattern) then
                return true
            end
        end
    end
    return false
end

function Modules.Display:SetAdsHidden(hidden)
    self.AdScope:Clean()
    if not hidden then
        return
    end
    local ads = {}
    local function hide(instance)
        if instance.Parent == workspace and self:IsAd(instance) then
            ads[instance] = true
            instance.Parent = nil
        end
    end
    self.AdScope:Add(function()
        for ad in ads do
            pcall(function()
                ad.Parent = workspace
            end)
        end
    end)
    self.AdScope:Connect(workspace.ChildAdded, function(instance)
        task.defer(function()
            if self.AreAdsHidden then
                hide(instance)
            end
        end)
    end)
    self.AreAdsHidden = true
    self.AdScope:Add(function()
        self.AreAdsHidden = false
    end)
    for _, instance in workspace:GetChildren() do
        hide(instance)
    end
    self.AdScope:Spawn(function()
        local gui = PlayerData.Gui:WaitForChild("gameGui", 10)
        local button = gui and gui:WaitForChild("HudButton", 10)
        if button then
            self.AdScope:Override(button, "Visible", false)
        end
    end)
end

function Modules.Display:SetSoundsMuted(muted)
    self.SoundScope:Clean()
    if not muted then
        return
    end
    local silent = Instance.new("SoundGroup")
    silent.Name = "Muted"
    silent.Volume = 0
    silent.Parent = Services.SoundService
    local groups = {}
    local function mute(instance)
        if instance.ClassName == "Sound" and not groups[instance] then
            groups[instance] = {
                Original = instance.SoundGroup ~= silent and instance.SoundGroup or nil,
            }
            instance.SoundGroup = silent
        end
    end
    local function restore(instance)
        local group = groups[instance]
        if group then
            groups[instance] = nil
            instance.SoundGroup = group.Original
        end
    end
    self.SoundScope:Add(function()
        for instance in table.clone(groups) do
            restore(instance)
        end
        silent.Volume = 1
        silent:Destroy()
    end)
    self.SoundScope:Connect(game.DescendantAdded, mute)
    self.SoundScope:Connect(game.DescendantRemoving, restore)
    self.SoundScope:Spawn(function()
        for index, instance in game:GetDescendants() do
            mute(instance)
            if index % SCAN_PER_FRAME == 0 then
                task.wait()
            end
        end
    end)
end

function Modules.Display:SetRenderingDisabled(disabled)
    self.RenderScope:Clean()
    if disabled then
        Services.RunService:Set3dRenderingEnabled(false)
        self.RenderScope:Add(function()
            Services.RunService:Set3dRenderingEnabled(true)
        end)
        local screen = Instance.new("ScreenGui")
        screen.Name = "Blackscreen"
        screen.DisplayOrder = -1000000
        screen.ScreenInsets = Enum.ScreenInsets.None
        screen.ResetOnSpawn = false
        local cover = Instance.new("Frame")
        cover.Size = UDim2.fromScale(1, 1)
        cover.BackgroundColor3 = Color3.new()
        cover.BorderSizePixel = 0
        cover.Parent = screen
        screen.Parent = PlayerData.Gui
        self.RenderScope:Add(function()
            screen:Destroy()
        end)
    end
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
    LoopSeconds = 3,
    LeakSeconds = 15,
    KeptModels = {
        SilenceCamera = true,
        SilenceWater = true,
        StrongbloxianGym = true,
        TradePlaza = true,
    },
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
    Signals = {"Heartbeat", "RenderStepped", "PreRender"},
    UselessLoops = {
        "%.ChristmasWeatherController$",
        "%.HalloweenWheelComponent$",
        "%.LimitedMountView$",
        "%.PlazaBookController$",
        "%.PlazaMerchantController$",
        "%.ZeroDegreesCrystalMotionController$",
    },
    PodiumField = "_swapElapsed",
    SkyEffects = {
        NorthernLightsScene = {"NorthernLightsSky", "GroundPools"},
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

function Modules.AntiLag:HideSkyEffects()
    local function hide(scene)
        for _, name in LAG.SkyEffects[scene.Name] or {} do
            local effect = scene:FindFirstChild(name)
            if effect then
                effect.Parent = nil
                self.Scope:Connect(scene.Destroying, function()
                    effect:Destroy()
                end)
                self.Scope:Add(function()
                    if scene.Parent then
                        effect.Parent = scene
                    end
                end)
            end
        end
    end
    self.Scope:Connect(workspace.ChildAdded, hide)
    for _, instance in workspace:GetChildren() do
        hide(instance)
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
        if LAG.KeptModels[model.Name] or model:FindFirstChildOfClass("Humanoid") then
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

function Modules.AntiLag:IsUselessLoop(callback)
    local source = debug.info(callback, "s")
    for _, pattern in LAG.UselessLoops do
        if source:find(pattern) then
            return true
        end
    end
    if source:find("%.packages%.Component$") then
        local component = debug.getupvalue(callback, 1)
        return type(component) == "table" and rawget(component, LAG.PodiumField) ~= nil
    end
    return false
end

function Modules.AntiLag:SetLoopsPaused(paused)
    local hasPaused = false
    for _, name in LAG.Signals do
        for _, connection in getconnections(Services.RunService[name]) do
            pcall(function()
                if connection.Enabled == paused and connection.Function and self:IsUselessLoop(connection.Function) then
                    connection[paused and "Disable" or "Enable"](connection)
                    hasPaused = paused and not connection.Enabled or hasPaused
                end
            end)
        end
    end
    local snow = PlayerData.Gui:FindFirstChild("christmasScreenSnow")
    if snow and hasPaused then
        snow.Enabled = false
    end
end

function Modules.AntiLag:PauseLoops()
    if type(getconnections) ~= "function" then
        return
    end
    self.Scope:Add(function()
        self:SetLoopsPaused(false)
    end)
    self.Scope:Loop("Useless Loops", LAG.LoopSeconds, function()
        self:SetLoopsPaused(true)
    end)
end

function Modules.AntiLag:DropTracks(animator, isWaste)
    self.Scope:Connect(animator.AnimationPlayed, function(track)
        if isWaste(track) then
            track.Ended:Once(function()
                track:Destroy()
            end)
        end
    end)
end

function Modules.AntiLag:WatchPunches(character)
    local humanoid = character and character:WaitForChild("Humanoid", 10)
    local animator = humanoid and humanoid:WaitForChild("Animator", 10)
    if animator then
        self:DropTracks(animator, function(track)
            local animation = track.Animation
            local isAttack = animation ~= nil and animation.Parent == Folders.AttackMoves
            return isAttack and not table.find(Modules.Training.PunchTracks or {}, track)
        end)
    end
end

function Modules.AntiLag:RemoveDeadHealthBars()
    local dead = {}
    for _, gui in PlayerData.Gui:GetChildren() do
        if gui.Name == "enemyHealthBar" and gui:IsA("BillboardGui") then
            if not gui.Adornee or not gui.Adornee.Parent then
                dead[gui] = true
                if self.DeadBars[gui] then
                    gui:Destroy()
                end
            end
        end
    end
    self.DeadBars = dead
end

function Modules.AntiLag:StopLeaks()
    self.DeadBars = {}
    self.Scope:Loop("Memory Leaks", LAG.LeakSeconds, function()
        self:RemoveDeadHealthBars()
    end)
    self.Scope:Connect(LocalPlayer.CharacterAdded, function(character)
        self:WatchPunches(character)
    end)
    self.Scope:Spawn(function()
        self:WatchPunches(LocalPlayer.Character)
    end)
    local characters = workspace:FindFirstChild("npcsFolder")
    for _, instance in characters and characters:GetDescendants() or {} do
        if instance:IsA("Animator") then
            self:DropTracks(instance, function(track)
                return track.Name == "waveAnim"
            end)
        end
    end
end

function Modules.AntiLag:SetEnabled(enabled)
    self.Scope:Clean()
    Modules.Display:SetEffectsHidden(LAG.Owner, enabled)
    Modules.Display:SetOtherPetsHidden(LAG.Owner, enabled)
    Modules.Display:SetDark(enabled)
    if enabled then
        self:LowerGraphics()
        self:HideSkyEffects()
        self:HideFarDetails()
        self:PauseLoops()
        self:StopLeaks()
    end
end

local RECONNECT = {
    Delay = 10,
    Retry = 30,
    DropSeconds = 2,
    ResumeSeconds = 180,
    Queued = `if not game:IsLoaded() then game.Loaded:Wait() end task.wait(5) if not getgenv().SilenceMuscleLegends then loadstring(game:HttpGet("{LINKS.Root}Loader/Loader.luau"))() end`,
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

do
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
    Functions = loadModule("shared/modules/GlobalFunctions"),
    PetEffects = loadModule("shared/modules/PetSpecialEffects"),
    Enchants = loadModule("shared/modules/PetEnchant"),
    Inventory = loadModule("shared/modules/InventoryCapacity"),
    Reservations = findModule("shared/modules/ItemReservation"),
    TradeAccess = findModule("shared/modules/TradeAccess"),
    DailyReward = loadModule("shared/modules/DailyReward"),
    MomentumBoosts = findModule("shared/config/MomentumBoostConfig"),
    RebirthAnimation = findModule("shared/config/SkipRebirthAnimationConfig"),
    Momentum = findModule("shared/config/PetMomentumConfig"),
    Synergies = findModule("shared/config/PetSynergyConfig"),
    AuraSlots = findModule("shared/modules/AuraSlots"),
    SingleBoosts = {
        findModule("shared/config/PetXpBoostConfig"),
        findModule("shared/config/TrickOrTreatBagConfig"),
    },
    Ascension = findModule("shared/config/AscensionConfig"),
    HouseKeys = findModule("shared/modules/ChristmasHouseKeys"),
    BoundBoosts = {
        findModule("shared/config/TrickOrTreatBagConfig"),
        findModule("shared/config/AlienBoostConfig"),
        findModule("shared/config/ThanksgivingBoostConfig"),
        findModule("shared/config/ChristmasBoostConfig"),
    },
    TimedEvents = findModule("shared/modules/TimedEvents"),
    Mutations = findModule("shared/modules/PetMutations"),
    CandyShop = findModule("shared/config/ChristmasShopConfig"),
    Upgrades = loadModule("shared/config/ZeroDegreesUpgradeConfig"),
    Mastery = loadModule("shared/config/GymMasteryConfig"),
    Bosses = loadModule("shared/config/BossEventConfig"),
    AlienBosses = findModule("shared/config/AlienBossConfig"),
    ChristmasBosses = findModule("shared/config/ChristmasBossConfig"),
    ChristmasStats = findModule("shared/config/ChristmasStatsConfig"),
    Replicator = loadModule("packages/ReplicatorClient"),
}

Game.IsLimited = not (Game.Functions and Game.Bosses and Game.Enchants and Game.Replicator)

local REBIRTH_COST = {
    Base = 10000,
    PerRebirth = 5000,
    PercentPerPet = 10,
    CountedPets = 9,
    LowestShare = 0.1,
}
local GYM_IDS = {"Frost", "Mythical", "Eternal", "Legends", "Jungle", "Industrial", "ZeroDegrees"}
local KNOWN_EFFECTS = {
    ["Tribal Overlord"] = "2x rebirth gain",
    ["Titanium Hydra"] = "2x rebirth gain",
    ["Eclipse Devourer"] = "2x rebirth gain",
    ["Celestial Polaris Kitsune"] = "2x rebirth gain",
    ["Swift Samurai"] = "+15% rep speed",
    ["Omega Overlord"] = "+20% rep speed",
    ["Omega Emperor"] = "+50% strength gain",
    ["Powercore Hound"] = "+25% strength gain, +15% durability gain",
    ["Prism Exchange Hydra"] = "+50% strength gain, +25% durability gain",
    ["Inferno Drake"] = "+40% strength gain, +40% rep speed",
}

local function wornPets()
    local pets = {}
    for _, slot in LocalPlayer.equippedPets:GetChildren() do
        local reference = slot:FindFirstChild("petReference")
        if reference and reference.Value then
            table.insert(pets, reference.Value)
        end
    end
    return pets
end

local function wornAuras()
    local auras = {}
    for _, name in {"equippedPowerUp", "equippedPowerUp2"} do
        local slot = LocalPlayer:FindFirstChild(name)
        if slot and slot.Value then
            table.insert(auras, slot.Value)
        end
    end
    return auras
end

local function perkOf(item, name)
    local perks = item and item:FindFirstChild("perksFolder")
    local perk = perks and perks:FindFirstChild(name)
    return perk and perk.Value or 0
end

local OwnFunctions = {}

function OwnFunctions.calculatePetRepTimeBoost()
    local percent = 0
    for _, pet in wornPets() do
        local effect = KNOWN_EFFECTS[pet.Name] or ""
        percent += math.max(perkOf(pet, "repTimeBoostPercent"), tonumber(effect:match("%+(%d+)%% rep speed")) or 0)
    end
    return percent / 100
end

function OwnFunctions.calculatePetRebirthGainMultiplier()
    local gain = 0
    for _, pet in wornPets() do
        gain += tonumber((KNOWN_EFFECTS[pet.Name] or ""):match("(%d+)x rebirth gain")) or 0
    end
    for _, aura in wornAuras() do
        gain += perkOf(aura, "rebirthGainMultiplier")
    end
    return gain
end

function OwnFunctions.calculateRequiredRebirthStrength(rebirths)
    local first = LocalPlayer:GetAttribute("OnboardingRebirthStrength")
    if rebirths == 0 and type(first) == "number" then
        return first
    end
    local cheaper = 0
    for _, pet in wornPets() do
        cheaper += pet.Name == "Speedy Sally" and 1 or 0
    end
    cheaper = math.min(cheaper, REBIRTH_COST.CountedPets) + (LocalPlayer:GetAttribute("UltimateGoldenRebirth") or 0)
    local share = math.max(1 - cheaper * REBIRTH_COST.PercentPerPet / 100, REBIRTH_COST.LowestShare)
    return (REBIRTH_COST.Base + rebirths * REBIRTH_COST.PerRebirth) * share
end

function OwnFunctions.findEmptyPetSlot(passes, slots)
    local limit = LocalPlayer.MembershipType == Enum.MembershipType.Premium and 3 or 2
    limit += passes:FindFirstChild("+2 Pet Slots") and 2 or 0
    limit += passes:FindFirstChild("+3 Pet Slots") and 3 or 0
    limit += LocalPlayer:GetAttribute("UltimatePetSlot") or 0
    for _, name in {"IndustrialPetSlot", "ZeroDegreesPetSlot"} do
        local value = LocalPlayer:GetAttribute(name)
        limit += (value == 1 or value == true) and 1 or 0
    end
    local used = 0
    local empty
    for index = 1, 13 do
        local slot = slots:FindFirstChild(`pet{index}`)
        if slot and slot.Value then
            used += 1
        elseif slot then
            empty = empty or slot
        end
    end
    return used < limit and empty or nil
end

function OwnFunctions.checkIfPlayerCanUseMachine(_, requirements)
    local needed = requirements:GetChildren()
    if #needed == 0 or requirements.Parent:GetAttribute("IsOvercharged") == true then
        return true
    end
    for _, requirement in needed do
        local stat = PlayerData.Leaderstats:FindFirstChild(requirement.Name) or LocalPlayer:FindFirstChild(requirement.Name)
        if stat and stat.Value >= requirement.Value then
            return true
        end
    end
    return false
end

function OwnFunctions.calculateUltimateRebirthCost()
    return math.huge
end

function OwnFunctions.checkForCompleteQuest(quest)
    local requirements = quest:FindFirstChild("requirements")
    for _, goal in requirements and requirements:GetChildren() or {} do
        local progress = goal:FindFirstChild("progress")
        if progress and progress.Value < goal.Value then
            return false
        end
    end
    return requirements ~= nil
end

function OwnFunctions.getNextQuestInOrder(_, line)
    local quests = line:FindFirstChild("Quests")
    if not quests then
        return nil, false, false
    end
    local active = PlayerData.Quests["Story Quests"]:FindFirstChild(line.Name)
    if active then
        local quest = active:GetChildren()[1]
        return quest and quests:FindFirstChild(quest.Name), false, true
    end
    local completed = PlayerData.Quests.completedQuests:FindFirstChild(line.Name)
    local count = #quests:GetChildren()
    for index = 1, count do
        local quest = quests:FindFirstChild(tostring(index))
        if quest and not (completed and completed:FindFirstChild(quest.Name)) then
            return quest, false, false
        end
    end
    return quests:FindFirstChild(tostring(count)), true, false
end

function OwnFunctions.isBulkCrystalOpenEnabled()
    return true
end

local function unlimited()
    return math.huge
end

local function nothing()
    return {}
end

Game.Functions = Game.Functions or OwnFunctions
Game.PetEffects = Game.PetEffects or {
    Get = function(name)
        return KNOWN_EFFECTS[name] and {
            Description = KNOWN_EFFECTS[name],
        }
    end,
}
Game.Enchants = Game.Enchants or {
    GetAll = nothing,
    GetEligible = nothing,
    Read = function() end,
    IsEnabled = function()
        return false
    end,
    IsEnchanted = function(item)
        return item:GetAttribute("Enchant") ~= nil
    end,
}
Game.Inventory = Game.Inventory or {
    GetPetsTabFree = unlimited,
    GetFreeForPetName = unlimited,
    GetMachineSkinsFree = unlimited,
}
Game.DailyReward = Game.DailyReward or {
    ReadSave = nothing,
    GetState = function()
        return {
            ClaimableAt = 0,
        }
    end,
    IsEnabled = function()
        return true
    end,
}
Game.Upgrades = Game.Upgrades or {
    ORDER = {},
}

function Game:Remote(kind, name)
    return Services.ReplicatedStorage.packages.Net:WaitForChild(`{kind}/{name}`, MODULE_TIMEOUT)
end

function Game:GymNames()
    local names = {}
    for _, id in self.Mastery and self.Mastery.ORDER or GYM_IDS do
        names[id] = self.Mastery and self.Mastery.GYMS[id].DisplayName or `{(id:gsub("(%l)(%u)", "%1 %2"))} Gym`
    end
    return names
end

function Game:Read(...)
    if not self.Replicator then
        return nil
    end
    self.Data = self.Data or self.Replicator.get("Data")
    return self.Data:TryIndex({...})
end

function Game:CanUse(station)
    local requirements = station:FindFirstChild("requirements")
    return requirements == nil or self.Functions.checkIfPlayerCanUseMachine(LocalPlayer, requirements)
end

function Game:RepSpeed()
    return self.Functions.calculatePetRepTimeBoost(LocalPlayer)
end

local PERKS = {
    Speed = {
        Value = "repTimeBoostPercent",
        Pattern = "%+(%d+)%% rep speed",
    },
    Strength = {
        Value = "strengthGainPercent",
        Pattern = "%+(%d+)%% strength gain",
    },
    Durability = {
        Value = "durabilityGainPercent",
        Pattern = "%+(%d+)%% durability gain",
    },
    Rebirth = {
        Pattern = "(%d+)x rebirth gain",
    },
    Boss = {
        Value = "bossDamagePercent",
        Pattern = "%+(%d+)%% boss damage",
    },
    Damage = {
        Pets = {
            ["Wild Wizard"] = 50,
            ["Chaos Sorcerer"] = 25,
        },
    },
    Health = {
        Pets = {
            ["Mighty Monster"] = 50,
            ["Small Fry"] = 25,
        },
    },
}
local PET_LIMITS = {
    EquipAttempts = 3,
    FullRepSpeed = 100,
    UnlimitedReps = 100,
}

Modules.Pets.EffectTexts = {}

function Modules.Pets:EffectText(name)
    local text = self.EffectTexts[name]
    if not text then
        local effect = Game.PetEffects.Get(name)
        text = effect and effect.Description:gsub("Part of .*", ""):lower() or ""
        self.EffectTexts[name] = text
    end
    return text
end

function Modules.Pets:Describe(pet)
    local folder = pet:FindFirstChild("perksFolder")
    local base = folder and folder:FindFirstChild("strength")
    local entry = {
        Pet = pet,
        Base = base and base.Value or 0,
    }
    for perk, source in PERKS do
        local value = source.Value and folder and folder:FindFirstChild(source.Value)
        local amount = value and value.Value or 0
        if source.Pets then
            amount = source.Pets[pet.Name] or 0
        elseif amount == 0 then
            amount = tonumber(self:EffectText(pet.Name):match(source.Pattern)) or 0
        end
        entry[perk] = amount
    end
    entry.Christmas = Game.ChristmasStats and Game.ChristmasStats.PetPowerMultiplier(pet.Name) - 1 or 0
    return entry
end

function Modules.Pets:Owned()
    local entries = {}
    for _, rarity in LocalPlayer.petsFolder:GetChildren() do
        for _, pet in rarity:GetChildren() do
            table.insert(entries, self:Describe(pet))
        end
    end
    return entries
end

function Modules.Pets:Equipped(player)
    local pets = {}
    for _, slot in (player or LocalPlayer).equippedPets:GetChildren() do
        local reference = slot:FindFirstChild("petReference")
        if reference and reference.Value then
            pets[reference.Value] = true
        end
    end
    return pets
end

function Modules.Pets:CountSlots()
    local folder = Instance.new("Folder")
    for _, slot in LocalPlayer.equippedPets:GetChildren() do
        local copy = Instance.new("ObjectValue")
        copy.Name = slot.Name
        copy.Parent = folder
    end
    local count = 0
    local slot = Game.Functions.findEmptyPetSlot(LocalPlayer.ownedGamepasses, folder)
    while slot do
        count += 1
        slot.Value = folder
        slot = Game.Functions.findEmptyPetSlot(LocalPlayer.ownedGamepasses, folder)
    end
    folder:Destroy()
    return count
end

function Modules.Pets:SortedBy(entries, ...)
    local perks = {...}
    local sorted = table.clone(entries)
    table.sort(sorted, function(first, second)
        for _, perk in perks do
            if first[perk] ~= second[perk] then
                return first[perk] > second[perk]
            end
        end
        return first.Base > second.Base
    end)
    return sorted
end

function Modules.Pets:FindSet(strongest, names)
    local set = {}
    for _, name in names do
        local match
        for _, entry in strongest do
            if entry.Pet.Name == name then
                match = entry
                break
            end
        end
        if not match then
            return nil
        end
        table.insert(set, match)
    end
    return set
end

function Modules.Pets:SetChoices(strongest, slots)
    local choices = {
        {
            Entries = {},
            Multiplier = 1,
        },
    }
    for _, synergy in Game.Synergies and Game.Synergies.SYNERGIES or {} do
        local set = self:FindSet(strongest, synergy.Pets)
        for _, choice in set and table.clone(choices) or {} do
            local entries = table.clone(choice.Entries)
            for _, entry in set do
                if not table.find(entries, entry) then
                    table.insert(entries, entry)
                end
            end
            if #entries <= slots then
                table.insert(choices, {
                    Entries = entries,
                    Multiplier = choice.Multiplier * synergy.StrengthMultiplier,
                })
            end
        end
    end
    return choices
end

function Modules.Pets:Combine(required, fastest, strongest, speedCount, slots)
    local chosen = {}
    local used = {}
    local speed = 0
    local strength = 0
    local function add(entry)
        used[entry] = true
        speed += entry.Speed
        strength += entry.Strength
        table.insert(chosen, entry.Pet)
    end
    local function fill(entries, limit)
        for _, entry in entries do
            if #chosen >= limit then
                break
            end
            if not used[entry] then
                add(entry)
            end
        end
    end
    fill(required, slots)
    fill(fastest, #required + speedCount)
    fill(strongest, slots)
    return chosen, speed, strength
end

function Modules.Pets:ForStrength(repTime)
    local entries = self:Owned()
    local fastest = self:SortedBy(entries, "Speed", "Strength", "Durability")
    local strongest = self:SortedBy(entries, "Strength", "Durability")
    local slots = self:CountSlots()
    local best, bestScore, bestSpeed
    for _, choice in self:SetChoices(strongest, slots) do
        for speedCount = 0, slots - #choice.Entries do
            local chosen, speed, strength = self:Combine(choice.Entries, fastest, strongest, speedCount, slots)
            local reps = PET_LIMITS.UnlimitedReps
            if speed < PET_LIMITS.FullRepSpeed then
                reps = math.min(reps, 1 / (repTime * (1 - speed / 100)))
            end
            local score = reps * (1 + strength / 100) * choice.Multiplier
            if not bestScore or score > bestScore then
                best = chosen
                bestScore = score
                bestSpeed = speed
            end
        end
    end
    return best, bestSpeed
end

function Modules.Pets:ForPerk(perk, limit)
    local chosen = {}
    local total = 0
    local slots = self:CountSlots()
    for _, entry in self:SortedBy(self:Owned(), perk) do
        if entry[perk] == 0 or #chosen >= slots then
            break
        end
        if not limit or total + entry[perk] <= limit then
            total += entry[perk]
            table.insert(chosen, entry.Pet)
        end
    end
    return chosen
end

function Modules.Pets:ForBoth(first, second)
    local chosen = {}
    local slots = self:CountSlots()
    local entries = self:Owned()
    local isUseful = false
    local function add(pet)
        if #chosen < slots and not table.find(chosen, pet) then
            table.insert(chosen, pet)
        end
    end
    for _, perk in {first, second} do
        for _, entry in self:SortedBy(entries, perk) do
            if entry[perk] > 0 then
                isUseful = true
                add(entry.Pet)
            end
        end
    end
    if not isUseful then
        return {}
    end
    for _, pet in Modules.Farming:OwnPets() do
        add(pet)
    end
    for _, entry in self:SortedBy(entries, "Strength", "Durability") do
        add(entry.Pet)
    end
    return chosen
end

function Modules.Pets:TotalOf(pets, perk)
    local total = 0
    for _, pet in pets do
        total += PERKS[perk].Pets[pet.Name] or 0
    end
    return total
end

function Modules.Pets:CountRebirth()
    local count = 0
    for _, entry in self:Owned() do
        if entry.Rebirth > 0 then
            count += 1
        end
    end
    return count
end

function Modules.Pets:RebirthGain()
    return math.max(Game.Functions.calculatePetRebirthGainMultiplier(LocalPlayer), 1)
end

function Modules.Pets:AuraRebirths()
    local total = Game.Functions.calculatePetRebirthGainMultiplier(LocalPlayer)
    for pet in self:Equipped() do
        total -= self:Describe(pet).Rebirth
    end
    return math.max(total, 0)
end

function Modules.Pets:ForRebirth(limit)
    return self:ForPerk("Rebirth", limit)
end

function Modules.Pets:IsEquipped(pets)
    local equipped = self:Equipped()
    for _, pet in pets do
        if not equipped[pet] then
            return false
        end
    end
    return true
end

function Modules.Pets:Matches(pets)
    local count = 0
    for pet in self:Equipped() do
        count += 1
        if not table.find(pets, pet) then
            return false
        end
    end
    return count == #pets
end

function Modules.Pets:Reset(worn, pets)
    for pet in self:Equipped() do
        worn[pet] = true
    end
    for pet in worn do
        if pet.Parent then
            Remotes.EquipPet:FireServer("unequipPet", pet)
        end
    end
    for _, pet in pets do
        Remotes.EquipPet:FireServer("equipPet", pet)
    end
end

function Modules.Pets:Swap(pets)
    local equipped = self:Equipped()
    for pet in equipped do
        if not table.find(pets, pet) then
            Remotes.EquipPet:FireServer("unequipPet", pet)
        end
    end
    for _, pet in pets do
        if not equipped[pet] then
            Remotes.EquipPet:FireServer("equipPet", pet)
        end
    end
end

function Modules.Pets:EquipOnly(pets)
    for _ = 1, PET_LIMITS.EquipAttempts do
        if self:Matches(pets) then
            return true
        end
        self:Swap(pets)
        waitUntil(1, function()
            return self:Matches(pets)
        end)
    end
    return self:Matches(pets)
end

function Modules.Pets:Equip(pets)
    if #pets == 0 then
        return false
    end
    for _ = 1, PET_LIMITS.EquipAttempts do
        if self:IsEquipped(pets) then
            return true
        end
        self:Swap(pets)
        waitUntil(1, function()
            return self:IsEquipped(pets)
        end)
    end
    return self:IsEquipped(pets)
end

local AURAS = {
    Perk = "rebirthGainMultiplier",
    Pass = "+1 Aura Slot",
    Unlock = "ExtraAuraSlot",
    EquipAttempts = 3,
}

function Modules.Auras:Slots()
    if Game.AuraSlots then
        return Game.AuraSlots.Capacity(LocalPlayer)
    end
    local hasSlot = LocalPlayer.ownedGamepasses:FindFirstChild(AURAS.Pass) or LocalPlayer:GetAttribute(AURAS.Unlock)
    return hasSlot and 2 or 1
end

function Modules.Auras:Rebirths(aura)
    return perkOf(aura, AURAS.Perk)
end

function Modules.Auras:Rebirthing()
    local auras = {}
    for _, rarity in LocalPlayer.powerUpsFolder:GetChildren() do
        for _, aura in rarity:GetChildren() do
            if self:Rebirths(aura) > 0 then
                table.insert(auras, aura)
            end
        end
    end
    table.sort(auras, function(first, second)
        return self:Rebirths(first) > self:Rebirths(second)
    end)
    return auras
end

function Modules.Auras:ForRebirth(limit)
    local chosen = {}
    local names = {}
    local total = 0
    local slots = self:Slots()
    for _, aura in self:Rebirthing() do
        local sum = total + self:Rebirths(aura)
        local fits = not limit or sum <= limit
        if #chosen < slots and fits and not names[aura.Name] and aura:GetAttribute("TradeLocked") ~= true then
            total = sum
            names[aura.Name] = true
            table.insert(chosen, aura)
        end
    end
    for _, aura in wornAuras() do
        if #chosen < slots and not names[aura.Name] and self:Rebirths(aura) == 0 then
            names[aura.Name] = true
            table.insert(chosen, aura)
        end
    end
    return chosen
end

function Modules.Auras:Matches(auras)
    local worn = wornAuras()
    for _, aura in worn do
        if not table.find(auras, aura) then
            return false
        end
    end
    return #worn == #auras
end

function Modules.Auras:Swap(auras)
    local worn = wornAuras()
    for _, aura in worn do
        if not table.find(auras, aura) then
            Remotes.EquipAura:FireServer("unequipPowerUp", aura)
        end
    end
    for _, aura in auras do
        if not table.find(worn, aura) then
            Remotes.EquipAura:FireServer("equipPowerUp", aura)
        end
    end
end

function Modules.Auras:Equip(auras)
    for _ = 1, AURAS.EquipAttempts do
        if self:Matches(auras) then
            return true
        end
        self:Swap(auras)
        waitUntil(1, function()
            return self:Matches(auras)
        end)
    end
    return self:Matches(auras)
end

local REP_ENGINE = {
    Rate = 600,
    RepsPerStep = 2,
    BurstSeconds = 0.25,
    PingInterval = 0.25,
    PingSmoothing = 0.2,
    PingDrift = 0.01,
    BrakedPingDrift = 0.001,
    CongestedPing = 50,
    CongestedShare = 0.4,
    ClearPing = 25,
    ClearShare = 0.2,
    BrakeShare = 0.3,
    SteadyInterval = 1 / 20,
    LowestRate = 20,
    TriesPerRep = 4,
}

Modules.Reps.Rate = REP_ENGINE.Rate
Modules.Reps.PerStep = REP_ENGINE.RepsPerStep
Modules.Reps.Share = 1
Modules.Reps.CheckedPingAt = 0

function Modules.Reps:Ping()
    local success, ping = pcall(function()
        return Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return success and ping or LocalPlayer:GetNetworkPing() * 1000
end

function Modules.Reps:Interval(repTime)
    return repTime * math.max(1 - Game:RepSpeed(), 0)
end

function Modules.Reps:PerSecond(repTime)
    local interval = self:Interval(repTime)
    if interval == 0 then
        return self.Rate
    end
    return math.min(self.Rate, math.max(REP_ENGINE.LowestRate, REP_ENGINE.TriesPerRep / interval))
end

function Modules.Reps:WatchPing()
    local now = os.clock()
    if now - self.CheckedPingAt < REP_ENGINE.PingInterval then
        return
    end
    self.CheckedPingAt = now
    local ping = self:Ping()
    self.SmoothPing = self.SmoothPing and self.SmoothPing + (ping - self.SmoothPing) * REP_ENGINE.PingSmoothing or ping
    local drift = self.Share < 1 and REP_ENGINE.BrakedPingDrift or REP_ENGINE.PingDrift
    self.NormalPing = math.min(self.NormalPing and self.NormalPing * (1 + drift) or ping, self.SmoothPing)
    local delay = self.SmoothPing - self.NormalPing
    if delay > math.max(REP_ENGINE.CongestedPing, self.NormalPing * REP_ENGINE.CongestedShare) then
        self.Share = REP_ENGINE.BrakeShare
    elseif delay <= math.max(REP_ENGINE.ClearPing, self.NormalPing * REP_ENGINE.ClearShare) then
        self.Share = 1
    end
end

function Modules.Reps:Fast(repTime, condition)
    local perSecond = 0
    local checkedAt = 0
    local pending = 0
    local elapsed = 0
    while condition() do
        if os.clock() - checkedAt >= 0.5 then
            checkedAt = os.clock()
            perSecond = self:PerSecond(repTime)
        end
        self:WatchPing()
        local rate = math.max(perSecond * self.Share, math.min(perSecond, REP_ENGINE.LowestRate))
        pending = math.min(pending + elapsed * rate, rate * REP_ENGINE.BurstSeconds + 1)
        while pending >= 1 do
            pending -= 1
            Remotes.Muscle:FireServer("rep")
        end
        elapsed = Services.RunService.Heartbeat:Wait()
    end
end

function Modules.Reps:Steady(condition)
    local nextAt = os.clock()
    while condition() do
        Remotes.Muscle:FireServer("rep")
        nextAt = math.max(nextAt + REP_ENGINE.SteadyInterval, os.clock())
        task.wait(nextAt - os.clock())
    end
end

local PLACES = {
    AnyGym = "Any Gym",
    ChristmasGym = "Christmas Gym",
    ChristmasMap = "ChristmasGym",
    AnyExercise = "Any Exercise",
    MainWorld = "Beach",
    TradePlaza = "Trade Plaza",
    MainIslandRadius = 1300,
}
Game.InPlaza = workspace:GetAttribute("PinnedMap") == PLACES.TradePlaza
local TRAVEL = {
    Attempts = 6,
    Pause = 5,
    SettleSeconds = 0.3,
    Timeout = 2,
    ArrivalSeconds = 0.5,
    StreamTimeout = 5,
    RefusedSeconds = 60,
    LongestRefusal = 900,
    ListSeconds = 10,
    WorthMoving = 1.5,
    CheckSeconds = 1,
}
local SPECIAL_GYMS = {
    King = "Muscle King",
    Christmas = "Christmas Gym",
}

Modules.Machines.Refused = setmetatable({}, {__mode = "k"})
Modules.Machines.Failures = setmetatable({}, {__mode = "k"})

local function splitWords(name)
    return (name:gsub("(%l)(%u)", "%1 %2"))
end

function Modules.Machines:GymOf(machine)
    self.GymNames = self.GymNames or Game:GymNames()
    for id, name in self.GymNames do
        if machine.Name:find(splitWords(id), 1, true) then
            return name
        end
    end
    for word, title in SPECIAL_GYMS do
        if machine.Name:find(word, 1, true) then
            return title
        end
    end
    local map = machine:GetAttribute("MapId")
    if map then
        return splitWords(map)
    end
    local position = machine:GetPivot().Position
    if Vector2.new(position.X, position.Z).Magnitude < PLACES.MainIslandRadius then
        return "Main Island"
    end
    return "Other Islands"
end

function Modules.Machines:Describe(machine)
    local gain = machine:FindFirstChild("strengthGain")
    local repTime = machine:FindFirstChild("repTime")
    local exercise = machine:FindFirstChild("machineType")
    if not gain or not repTime or not exercise then
        return nil
    end
    return {
        Model = machine,
        Gym = self:GymOf(machine),
        Exercise = exercise.Value,
        Gain = gain.Value,
        RepTime = repTime.Value,
    }
end

function Modules.Machines:All()
    if not self.Entries or os.clock() - self.ListedAt > TRAVEL.ListSeconds then
        self.Entries = {}
        self.ListedAt = os.clock()
        for _, machine in Game.InPlaza and {} or Folders.Machines:GetChildren() do
            table.insert(self.Entries, self:Describe(machine))
        end
    end
    return self.Entries
end

function Modules.Machines:Find(machine)
    for _, entry in self:All() do
        if entry.Model == machine then
            return entry
        end
    end
    return nil
end

function Modules.Machines:ListBy(property, first)
    local best = {}
    for _, entry in self:All() do
        best[entry[property]] = math.max(best[entry[property]] or 0, entry.Gain)
    end
    local names = {}
    for name in best do
        table.insert(names, name)
    end
    table.sort(names, function(left, right)
        if best[left] ~= best[right] then
            return best[left] > best[right]
        end
        return left < right
    end)
    table.insert(names, 1, first)
    return names
end

function Modules.Machines:AreaOf(name)
    for _, circle in Folders.Areas:GetChildren() do
        local area = circle:FindFirstChild("areaName")
        if area and splitWords(area.Value) == name then
            return circle
        end
    end
    return nil
end

function Modules.Machines:IsUnlocked(gym)
    local area = self:AreaOf(gym)
    if not area or area.areaType.Value ~= "Rebirths" then
        return true
    end
    return PlayerData.Leaderstats.Rebirths.Value >= area.requiredAmount.Value
end

function Modules.Machines:ExitOf(map)
    for _, circle in Folders.Areas:GetChildren() do
        local area = circle:FindFirstChild("areaName")
        if area and area.Value == PLACES.MainWorld and circle:GetAttribute("MapId") == map then
            return circle
        end
    end
    return nil
end

function Modules.Machines:WorldOf(player)
    local map = player.currentMap.Value
    return self:ExitOf(map) and map or PLACES.MainWorld
end

function Modules.Machines:IsMainWorld(map)
    return map == "" or map == PLACES.MainWorld
end

function Modules.Machines:IsInMap(map)
    return PlayerData.CurrentMap.Value == map or self:IsMainWorld(map) and self:IsMainWorld(PlayerData.CurrentMap.Value)
end

function Modules.Machines:CircleOf(area)
    local circle = area:FindFirstChild("circleInner")
    if circle then
        return circle
    end
    LocalPlayer:RequestStreamAroundAsync(area:GetPivot().Position, TRAVEL.StreamTimeout)
    return area:WaitForChild("circleInner", TRAVEL.StreamTimeout)
end

function Modules.Machines:TravelTo(map)
    for _ = 1, Game.InPlaza and 0 or TRAVEL.Attempts do
        if self:IsInMap(map) then
            return true
        end
        local area = self:IsMainWorld(map) and self:ExitOf(PlayerData.CurrentMap.Value) or self:AreaOf(splitWords(map))
        local circle = area and self:CircleOf(area)
        Modules.Body:Shrink()
        if not circle or not Modules.Character:MoveTo(CFrame.new(circle.Position + Vector3.yAxis * 4)) then
            return false
        end
        task.wait(TRAVEL.SettleSeconds + Modules.Reps:Ping() / 1000)
        Remotes.Travel:InvokeServer("travelToArea", area)
        local arrived = waitUntil(TRAVEL.Timeout, function()
            return self:IsInMap(map)
        end)
        if arrived then
            task.wait(TRAVEL.ArrivalSeconds)
        end
    end
    return self:IsInMap(map)
end

function Modules.Machines:Travel(entry)
    local map = entry.Model:GetAttribute("MapId")
    if not map and not self:ExitOf(PlayerData.CurrentMap.Value) then
        return true
    end
    return self:TravelTo(map or PLACES.MainWorld)
end

function Modules.Machines:IsForbidden(machine)
    return machine:GetAttribute("IsKingMachine") == true and tostring(World.MuscleKing.Value) ~= LocalPlayer.Name
end

function Modules.Machines:IsUsable(entry)
    if not entry.Model.Parent then
        return false
    end
    if entry.Model == self:Current() then
        return true
    end
    if not self:IsUnlocked(entry.Gym) or self:IsForbidden(entry.Model) then
        return false
    end
    if os.clock() < (self.Refused[entry.Model] or 0) or self:IsOccupied(entry.Model) then
        return false
    end
    return Game:CanUse(entry.Model)
end

function Modules.Machines:FitsGym(entry, gym)
    if gym == PLACES.AnyGym then
        return entry.Gym ~= PLACES.ChristmasGym
    end
    return entry.Gym == gym
end

function Modules.Machines:Best(gym, exercise)
    local kept = self:Current() or self.Boarded
    local unlimited = Game:RepSpeed() >= 1
    local best, bestScore, keptEntry, keptScore
    for _, entry in self:All() do
        local fitsExercise = exercise == PLACES.AnyExercise or entry.Exercise == exercise
        if fitsExercise and self:FitsGym(entry, gym) then
            local score = unlimited and entry.Gain or entry.Gain / entry.RepTime
            local isKept = entry.Model == kept
            local isBetter = not bestScore or score > bestScore
            if (isBetter or isKept) and self:IsUsable(entry) then
                if isKept then
                    keptEntry = entry
                    keptScore = score
                end
                if isBetter then
                    best = entry
                    bestScore = score
                end
            end
        end
    end
    if keptEntry and bestScore <= keptScore * TRAVEL.WorthMoving then
        return keptEntry
    end
    return best
end

function Modules.Machines:Reach(entry)
    if entry.Model == self:Current() then
        return entry
    end
    local arrived = self:Travel(entry)
    if arrived and self:Mount(entry.Model) then
        self.Boarded = entry.Model
        self.Failures[entry.Model] = nil
        return entry
    end
    if Modules.Character:IsAlive() then
        local failures = arrived and (self.Failures[entry.Model] or 0) or 0
        local pause = arrived and TRAVEL.RefusedSeconds * 2 ^ failures or TRAVEL.Pause
        self.Failures[entry.Model] = arrived and failures + 1 or nil
        self.Refused[entry.Model] = os.clock() + math.min(pause, TRAVEL.LongestRefusal)
        Modules.Errors:Report("Training", `Could not use {entry.Model.Name}`)
    end
    return nil
end

function Modules.Machines:Board(gym, exercise)
    local entry = self:Best(gym, exercise)
    if not entry then
        Modules.Errors:Report("Training", "No free machine you can use")
        task.wait(2)
        return nil
    end
    return self:Reach(entry)
end

local TRAINING = {
    BoardSeconds = 10,
    CheckInterval = 1,
    PunchInterval = 0.35,
    TreadmillDrift = 2,
    BestRock = "Best Rock",
    BestTool = "Best Tool",
}

Modules.Training.Checks = {}
Modules.Training.Gym = PLACES.AnyGym
Modules.Training.Exercise = PLACES.AnyExercise
Modules.Training.Rock = TRAINING.BestRock
Modules.Training.Tool = TRAINING.BestTool

function Modules.Training:OnMachine(entry, seconds)
    local deadline = os.clock() + seconds
    return function()
        return os.clock() < deadline and Modules.Machines:Current() == entry.Model
    end
end

function Modules.Training:HoldTool(name)
    if not Modules.Character:IsAlive() then
        return nil
    end
    local tool = Modules.Character.Model:FindFirstChild(name)
    if tool then
        return tool
    end
    tool = LocalPlayer.Backpack:FindFirstChild(name)
    if tool then
        Modules.Character.Humanoid:EquipTool(tool)
    end
    return tool
end

function Modules.Training:DropTools()
    if Modules.Character:IsAlive() then
        Modules.Character.Humanoid:UnequipTools()
    end
end

function Modules.Training:Rocks()
    local rocks = {}
    local seen = {}
    for _, model in Folders.Machines:GetChildren() do
        local needed = model:FindFirstChild("neededDurability")
        local gain = model:FindFirstChild("durabilityGain")
        if needed then
            local title = `{model.Name} ({Modules.Format.Short(needed.Value)})`
            if not seen[title] then
                seen[title] = true
                table.insert(rocks, {
                    Title = title,
                    Model = model,
                    Needed = needed.Value,
                    Gain = gain and gain.Value or 0,
                })
            end
        end
    end
    table.sort(rocks, function(first, second)
        if first.Needed ~= second.Needed then
            return first.Needed > second.Needed
        end
        return first.Title < second.Title
    end)
    return rocks
end

function Modules.Training:PickRock()
    local best
    for _, rock in self:Rocks() do
        local isWanted = self.Rock == TRAINING.BestRock or self.Rock == rock.Title
        local fits = rock.Needed <= LocalPlayer.Durability.Value
        if isWanted and fits and (not best or rock.Gain > best.Gain) then
            best = rock
        end
    end
    return best
end

function Modules.Training:FindRockPart(model)
    local part = model:FindFirstChild("Rock")
    if part then
        return part
    end
    local position = model:GetPivot().Position
    LocalPlayer:RequestStreamAroundAsync(position, 5)
    Modules.Character:MoveTo(CFrame.new(position + Vector3.new(0, 10, 20)))
    return model:WaitForChild("Rock", 5)
end

function Modules.Training:PunchAnimations()
    local equipped = LocalPlayer:FindFirstChild("equippedAttackAnim")
    local custom = equipped and equipped.Value ~= "" and Folders.AttackMoves:FindFirstChild(equipped.Value)
    return custom and {custom} or Folders.Punches:GetChildren()
end

function Modules.Training:LoadPunches()
    local animator = Modules.Character.Humanoid:FindFirstChildOfClass("Animator")
    local animations = self:PunchAnimations()
    if self.Animator == animator and self.PunchName == animations[1].Name then
        return
    end
    self.Animator = animator
    self.PunchName = animations[1].Name
    self.PunchIndex = 0
    self.PunchTracks = {}
    for _, animation in animator and animations or {} do
        table.insert(self.PunchTracks, animator:LoadAnimation(animation))
    end
end

local TOUCH_TEST_SECONDS = 0.5

function Modules.Training:AnimatePunch()
    self:LoadPunches()
    local current = self.PunchTracks[self.PunchIndex]
    if #self.PunchTracks == 0 or current and current.IsPlaying and not current.Looped then
        return
    end
    self.PunchIndex = self.PunchIndex % #self.PunchTracks + 1
    self.PunchTracks[self.PunchIndex].Looped = false
    self.PunchTracks[self.PunchIndex]:Play()
end

function Modules.Training:CanFireTouch()
    if self.FiresTouch == nil then
        local root = Modules.Character.Root
        if root.AssemblyRootPart.Anchored then
            return type(firetouchinterest) == "function"
        end
        local part = Instance.new("Part")
        local touched = false
        part.Anchored = true
        part.Transparency = 1
        part.CanCollide = false
        part.Position = root.Position + Vector3.yAxis * 300
        part.Parent = workspace
        part.Touched:Connect(function(other)
            touched = touched or other == root
        end)
        local firesTouch = pcall(function()
            firetouchinterest(part, root, 0)
            firetouchinterest(part, root, 1)
        end) and waitUntil(TOUCH_TEST_SECONDS, function()
            return touched
        end)
        part:Destroy()
        if not firesTouch and (Modules.Character.Root ~= root or root.AssemblyRootPart.Anchored) then
            return false
        end
        self.FiresTouch = firesTouch
    end
    return self.FiresTouch
end

function Modules.Training:Touch(part, hand)
    if self:CanFireTouch() then
        firetouchinterest(part, hand, 0)
        firetouchinterest(part, hand, 1)
        return
    end
    self:HidePart(part)
    self.MovedPart = {
        Part = part,
        CFrame = part.CFrame,
        CanCollide = part.CanCollide,
        CanTouch = part.CanTouch,
    }
    part.CanCollide = false
    part.CanTouch = false
    part.CFrame = hand.CFrame
    part.CanTouch = true
    Services.RunService.Heartbeat:Wait()
    Services.RunService.Heartbeat:Wait()
    self:PutPartBack()
end

function Modules.Training:HidePart(part)
    if self.HiddenPart == part then
        return
    end
    if self.HiddenPart then
        self.HiddenPart.LocalTransparencyModifier = 0
        for _, gui in self.HiddenGuis do
            gui.Enabled = true
        end
    end
    self.HiddenPart = part
    self.HiddenGuis = {}
    if part then
        part.LocalTransparencyModifier = 1
        for _, gui in part:GetDescendants() do
            if gui:IsA("LayerCollector") and gui.Enabled then
                gui.Enabled = false
                table.insert(self.HiddenGuis, gui)
            end
        end
    end
end

function Modules.Training:PutPartBack()
    local moved = self.MovedPart
    self.MovedPart = nil
    if moved then
        moved.Part.CFrame = moved.CFrame
        moved.Part.CanCollide = moved.CanCollide
        moved.Part.CanTouch = moved.CanTouch
    end
end

function Modules.Training:Punch(part)
    if not self:HoldTool("Punch") then
        return false
    end
    for _, name in {"RightHand", "LeftHand"} do
        local hand = Modules.Character.Model:FindFirstChild(name)
        if hand then
            self:Touch(part, hand)
        end
    end
    Remotes.Muscle:FireServer("punch", "rightHand")
    Remotes.Muscle:FireServer("punch", "leftHand")
    return true
end

function Modules.Training:DescribeTool(tool)
    local gain = tool:FindFirstChild("strengthGain")
    local repTime = tool:FindFirstChild("repTime")
    local needed = tool:FindFirstChild("requiredAmount")
    if not tool:IsA("Tool") or not gain or not repTime then
        return nil
    end
    return {
        Title = tool.Name,
        Gain = gain.Value,
        RepTime = repTime.Value,
        Needed = needed and needed.Value or 0,
    }
end

function Modules.Training:HeldTool()
    local tool = Modules.Character:IsAlive() and Modules.Character.Model:FindFirstChildOfClass("Tool")
    return tool and self:DescribeTool(tool) or nil
end

function Modules.Training:Tools()
    local tools = {}
    for _, container in {LocalPlayer.Backpack, LocalPlayer.Character} do
        for _, tool in container:GetChildren() do
            table.insert(tools, self:DescribeTool(tool))
        end
    end
    table.sort(tools, function(first, second)
        if first.Gain ~= second.Gain then
            return first.Gain > second.Gain
        end
        if first.Needed ~= second.Needed then
            return first.Needed < second.Needed
        end
        return first.Title < second.Title
    end)
    return tools
end

function Modules.Training:PickTool()
    for _, tool in self:Tools() do
        local isWanted = self.Tool == TRAINING.BestTool or self.Tool == tool.Title
        if isWanted and tool.Needed <= PlayerData.Leaderstats.Strength.Value then
            return tool
        end
    end
    return nil
end

function Modules.Training:PickTreadmill()
    local best, bestAmount
    for _, treadmill in Folders.Treadmills:GetChildren() do
        local amount = treadmill:FindFirstChild("agilityAmount")
        local isBetter = amount and (not bestAmount or amount.Value > bestAmount)
        if isBetter and not Modules.Machines:IsOccupied(treadmill) and Game:CanUse(treadmill) then
            best = treadmill
            bestAmount = amount.Value
        end
    end
    return best
end

function Modules.Training:TreadmillPlace(treadmill)
    local part = treadmill:FindFirstChild("treadmillPart")
    if not part then
        LocalPlayer:RequestStreamAroundAsync(treadmill:GetPivot().Position, 5)
        part = treadmill:WaitForChild("treadmillPart", 5)
    end
    if not part or not Modules.Character:IsAlive() then
        return nil
    end
    local look = part.CFrame.LookVector * Vector3.new(-1, 0, -1)
    local height = part.Size.Y / 2 + Modules.Character.Humanoid.HipHeight + Modules.Character.Root.Size.Y / 2
    local position = part.Position + Vector3.yAxis * height
    return CFrame.lookAt(position, position + look)
end

function Modules.Training:IsPossible(name, check)
    local known = self.Checks[name]
    if not known or os.clock() - known.CheckedAt > TRAINING.CheckInterval then
        known = {
            CheckedAt = os.clock(),
            Result = check(self) ~= nil,
        }
        self.Checks[name] = known
    end
    return known.Result
end

function Modules.Training:PickMachine()
    return Modules.Machines:Best(self.Gym, self.Exercise)
end

function Modules.Training:NextMasteryGym()
    if not Game.Mastery or not Game.Replicator then
        return nil
    end
    local progress = Game.Mastery.Normalize(Game:Read("gymMastery"))
    for _, id in Game.Mastery.ORDER do
        local gym = Game.Mastery.GYMS[id]
        if progress.Levels[id] < Game.Mastery.MAX_LEVEL and Modules.Machines:Best(gym.DisplayName, PLACES.AnyExercise) then
            return gym, progress.Levels[id], progress.Seconds[id]
        end
    end
    return nil
end

function Modules.Training:DescribeMastery()
    local gym, level, seconds = self:NextMasteryGym()
    if not gym then
        return "Nothing left"
    end
    local remaining = math.max(gym.Thresholds[level + 1] - seconds, 0)
    return `{gym.DisplayName}, level {level + 1} in {Modules.Format.Duration(remaining)}`
end

Modules.Training.MasteryJob = Modules.Control:Add({
    Name = "Gym Mastery",
    Priority = Modules.Control.Priority.Training + 0.2,
    Interval = 0,
    TrainsOnMachine = true,
    Ready = function()
        return Modules.Training:IsPossible("Gym Mastery", Modules.Training.NextMasteryGym)
    end,
    Run = function()
        local gym = Modules.Training:NextMasteryGym()
        if not gym then
            return
        end
        if not Modules.Machines:TravelTo(gym.MapName) then
            Modules.Errors:Report("Gym Mastery", `Could not enter the {gym.DisplayName}`)
            task.wait(TRAVEL.Pause)
            return
        end
        local entry = Modules.Machines:Board(gym.DisplayName, PLACES.AnyExercise)
        if entry then
            Modules.Reps:Steady(Modules.Training:OnMachine(entry, TRAINING.BoardSeconds))
        end
    end,
})

Modules.Training.MachineJob = Modules.Control:Add({
    Name = "Auto Training",
    Priority = Modules.Control.Priority.Training + 0.3,
    Interval = 0,
    TrainsOnMachine = true,
    Ready = function()
        return Modules.Training:IsPossible("Auto Training", Modules.Training.PickMachine)
    end,
    Run = function()
        local entry = Modules.Machines:Board(Modules.Training.Gym, Modules.Training.Exercise)
        if entry then
            Modules.Reps:Steady(Modules.Training:OnMachine(entry, TRAINING.BoardSeconds))
        end
    end,
})

Modules.Training.RockJob = Modules.Control:Add({
    Name = "Auto Rock",
    Priority = Modules.Control.Priority.Training + 0.4,
    Interval = 0,
    NeedsPlace = function()
        return true
    end,
    Ready = function()
        return Modules.Training:IsPossible("Auto Rock", Modules.Training.PickRock)
    end,
    Run = function()
        local rock = Modules.Training:PickRock()
        if not rock then
            return
        end
        Modules.Machines:Leave()
        local part = Modules.Training:FindRockPart(rock.Model)
        if not part then
            return
        end
        Modules.Training:Punch(part)
        task.wait(TRAINING.PunchInterval)
    end,
    Stop = function()
        Modules.Training:DropTools()
    end,
})

Modules.Training.TreadmillJob = Modules.Control:Add({
    Name = "Auto Treadmill",
    Priority = Modules.Control.Priority.Training + 0.5,
    Interval = 0,
    NeedsPlace = function()
        return true
    end,
    Ready = function()
        return Modules.Training:IsPossible("Auto Treadmill", Modules.Training.PickTreadmill)
    end,
    Run = function()
        local treadmill = Modules.Training:PickTreadmill()
        local place = treadmill and Modules.Training:TreadmillPlace(treadmill)
        if not place then
            return
        end
        Modules.Training:DropTools()
        local deadline = os.clock() + TRAINING.BoardSeconds
        while os.clock() < deadline and Modules.Character:IsAlive() do
            if (Modules.Character.Root.Position - place.Position).Magnitude > TRAINING.TreadmillDrift then
                Modules.Character:MoveTo(place)
            end
            task.wait(0.2)
        end
    end,
})

Modules.Training.ToolJob = Modules.Control:Add({
    Name = "Auto Tool",
    Priority = Modules.Control.Priority.Training + 0.6,
    Interval = 0,
    StaysInPlace = function()
        return true
    end,
    NeedsPlace = function()
        return true
    end,
    Ready = function()
        return Modules.Training:IsPossible("Auto Tool", Modules.Training.PickTool)
    end,
    Run = function()
        local tool = Modules.Training:PickTool()
        if not tool then
            return
        end
        Modules.Machines:Leave()
        if Modules.Training:HoldTool(tool.Title) then
            Modules.Reps:Steady(Modules.Farming:IsTrainingFor(tool, TRAINING.BoardSeconds))
        end
        task.wait(0.1)
    end,
    Stop = function()
        Modules.Training:DropTools()
    end,
})

local REBIRTH = {
    RefusedCost = 1.1,
    Cooldown = 6,
    Lead = 0.05,
    Burst = 0.5,
    Retry = 0.1,
    Timeout = 3,
    RestoreSeconds = 2,
    UsualRepTime = 1,
    PetCheckSeconds = 5,
}
local STALL = {
    Seconds = 6,
    LongestSeconds = 300,
    RepTimes = 4,
    PauseSeconds = 2,
    PetRetries = 2,
    PetRetrySeconds = 1,
    ToolSeconds = 5,
}

Modules.Farming.UseBestPets = true
Modules.Farming.NextRebirthAt = 0
Modules.Farming.MachineScope = Scope.new(Root)
Modules.Farming.AutoRebirthScope = Scope.new(Root)
Modules.Farming.BlockScope = Scope.new(Root)
Modules.Farming.HoldsRebirths = false

function Modules.Farming:OwnPets()
    local pets = {}
    if self.NormalPets then
        for _, pet in self.NormalPets do
            if pet.Parent then
                table.insert(pets, pet)
            end
        end
    else
        for pet in Modules.Pets:Equipped() do
            table.insert(pets, pet)
        end
    end
    return pets
end

function Modules.Farming:RememberPets()
    local restored = self.RestoredPets
    if restored and os.clock() - self.RestoredAt < REBIRTH.RestoreSeconds then
        waitUntil(REBIRTH.RestoreSeconds, function()
            return Modules.Pets:Matches(restored)
        end)
        self.NormalPets = restored
    else
        self.NormalPets = self:OwnPets()
    end
    self.WornPets = {}
end

function Modules.Farming:WearNormally(pets)
    if self.MachinePets then
        self.MachineScope:Clean()
        self.MachinePets = nil
        self.NormalPets = nil
    end
    if self.NormalPets then
        self.NormalPets = pets
        return
    end
    self.RestoredPets = pets
    self.RestoredAt = os.clock()
    Modules.Pets:EquipOnly(pets)
end

function Modules.Farming:EquipFor(first, second)
    local pets = Modules.Pets:ForBoth(first, second)
    if #pets > 0 then
        self:WearNormally(pets)
    end
end

function Modules.Farming:EquipBest()
    local pets = Modules.Pets:ForStrength(REBIRTH.UsualRepTime)
    if #pets > 0 then
        self:WearNormally(pets)
    end
end

function Modules.Farming:SwapPets(pets, exactly)
    if not self.NormalPets then
        self:RememberPets()
    end
    for _, pet in pets do
        self.WornPets[pet] = true
    end
    if exactly then
        return Modules.Pets:EquipOnly(pets)
    end
    return Modules.Pets:Equip(pets)
end

function Modules.Farming:SwapAuras(auras)
    self.NormalAuras = self.NormalAuras or wornAuras()
    return Modules.Auras:Equip(auras)
end

function Modules.Farming:RestoreAuras()
    local normal = self.NormalAuras
    if not normal then
        return
    end
    self.NormalAuras = nil
    local auras = {}
    for _, aura in normal do
        if aura.Parent then
            table.insert(auras, aura)
        end
    end
    Modules.Auras:Swap(auras)
end

function Modules.Farming:RestorePets()
    self:RestoreAuras()
    if not self.NormalPets then
        return
    end
    local pets = self:OwnPets()
    self.NormalPets = nil
    self.RestoredPets = pets
    self.RestoredAt = os.clock()
    Modules.Pets:Reset(self.WornPets, pets)
end

function Modules.Farming:PickStation()
    local gym = Modules.Training.Gym == PLACES.ChristmasGym and PLACES.AnyGym or Modules.Training.Gym
    if Modules.Machines:Best(gym, Modules.Training.Exercise) then
        return gym, Modules.Training.Exercise
    end
    if Modules.Machines:Best(gym, PLACES.AnyExercise) then
        return gym, PLACES.AnyExercise
    end
    return PLACES.AnyGym, PLACES.AnyExercise
end

function Modules.Farming:WearStrengthPets()
    self:RestoreAuras()
    self.StrengthPets = nil
    if not self.UseBestPets then
        self.PetMisses = 0
        self:RestorePets()
        return
    end
    Modules.Errors:Guard("Best Pets", function()
        local pets = Modules.Pets:ForStrength(REBIRTH.UsualRepTime)
        if self:SwapPets(pets, true) then
            self.StrengthPets = pets
        end
    end)
    self.PetMisses = self.StrengthPets and 0 or (self.PetMisses or 0) + 1
end

function Modules.Farming:HasLostPets()
    return self.StrengthPets ~= nil and not Modules.Pets:IsEquipped(self.StrengthPets)
end

function Modules.Farming:OwnsMachinePets()
    for _, pet in self.MachinePets.List do
        if not pet.Parent then
            return false
        end
    end
    return true
end

function Modules.Farming:DropMachinePets()
    self.MachineScope:Clean()
    self.CheckedMachine = nil
    self.NextPetCheck = nil
    local pets = self.MachinePets
    if not pets then
        return
    end
    local wasChanged = pets.WereWorn and self:OwnsMachinePets() and not Modules.Pets:Matches(pets.List)
    self.MachinePets = nil
    if wasChanged then
        self.NormalPets = nil
    else
        self:RestorePets()
    end
end

function Modules.Farming:TrainsAlone()
    local job = Modules.Control.Current
    if not self.UseBestPets or job and not job.TrainsOnMachine then
        return false
    end
    return not Modules.Control.Home and Modules.Machines:Current() ~= nil
end

function Modules.Farming:WatchMachine()
    if not self:TrainsAlone() then
        if self.CheckedMachine and (not Modules.Control.Current or Modules.Control.Current.TrainsOnMachine) then
            self:DropMachinePets()
        end
        return
    end
    if self.MachinePets and not self:OwnsMachinePets() then
        self:DropMachinePets()
    end
    if self.CheckedMachine or os.clock() < (self.NextPetCheck or 0) then
        return
    end
    local pets, speed = Modules.Pets:ForStrength(REBIRTH.UsualRepTime)
    if speed < PET_LIMITS.FullRepSpeed then
        self.NextPetCheck = os.clock() + REBIRTH.PetCheckSeconds
        return
    end
    self.CheckedMachine = true
    local worn = {
        List = pets,
    }
    self.MachinePets = worn
    self.MachineScope:Spawn(function()
        self:SwapPets(pets)
        worn.WereWorn = Modules.Pets:Matches(pets)
    end)
end

function Modules.Farming:FindPlazaStation()
    if self.Station or not Modules.Character:IsAlive() then
        return
    end
    local easiest
    for _, tool in Modules.Training:Tools() do
        if not easiest or tool.Needed < easiest.Needed then
            easiest = tool
        end
    end
    if easiest then
        easiest.Place = Modules.Control:Here()
        self.Station = easiest
    end
end

function Modules.Farming:UpdateStation()
    local machine = Modules.Machines:Current()
    local preference = `{Modules.Training.Gym}/{Modules.Training.Exercise}`
    if self.Preference and self.Preference ~= preference then
        self.Station = nil
        self.Filler = nil
        Modules.Machines.Boarded = machine
        Modules.Training:DropTools()
    end
    self.Preference = preference
    if machine then
        if machine ~= Modules.Machines.Boarded then
            Modules.Machines.Boarded = nil
            self.Station = Modules.Machines:Find(machine) or self.Station
            self.Filler = nil
        end
        return
    end
    local tool = Modules.Training:HeldTool()
    if tool and tool.Title ~= self.Filler then
        tool.Place = Modules.Control:Here()
        self.Station = tool
        self.Filler = nil
    end
    if Game.InPlaza then
        self:FindPlazaStation()
    end
end

function Modules.Farming:ForgetStation()
    if self.Filler and self:UsesTool() then
        Modules.Training:DropTools()
        Modules.Training:HoldTool(self.Station.Title)
    end
    self.Station = nil
    self.Filler = nil
    self.Preference = nil
    if not Modules.Control.Current then
        Modules.Machines.Boarded = nil
    end
end

function Modules.Farming:FindStation()
    local home = Modules.Control.Home
    if not home then
        if not Modules.Control.Current then
            self:UpdateStation()
        end
    elseif home.Machine then
        self.Station = Modules.Machines:Find(home.Machine)
    elseif Modules.Combat.HeldTool then
        self.Station = Modules.Training:DescribeTool(Modules.Combat.HeldTool)
        if self.Station then
            self.Station.Place = home
        end
    end
end

function Modules.Farming:HoldStationTool(station)
    if not Modules.Machines:IsInMap(station.Place.Map) then
        Modules.Control:GoTo(station.Place)
    end
    Modules.Machines:Leave()
    return Modules.Training:HoldTool(station.Title) and station
end

function Modules.Farming:CanLift(tool)
    return tool.Needed <= PlayerData.Leaderstats.Strength.Value
end

function Modules.Farming:PickStationTool(station)
    if self:CanLift(station) then
        self.Filler = nil
        return station
    end
    for _, tool in Modules.Training:Tools() do
        if self:CanLift(tool) then
            tool.Place = station.Place
            self.Filler = tool.Title
            return tool
        end
    end
    return nil
end

function Modules.Farming:ReachTool(station)
    local tool = self:PickStationTool(station)
    local held = tool and waitUntil(STALL.ToolSeconds, function()
        return not Modules.Character:IsAlive() or self:HoldStationTool(tool)
    end)
    return held and Modules.Character:IsAlive() and tool or nil
end

function Modules.Farming:ReachStation(takesBest)
    self:UpdateStation()
    local station = self.Station
    if station and station.Place then
        local tool = self:ReachTool(station)
        if tool or not Modules.Character:IsAlive() then
            return tool
        end
        self.Station = nil
        self.Filler = nil
        Modules.Training:DropTools()
    elseif station and not takesBest and Modules.Machines:IsUsable(station) then
        return Modules.Machines:Reach(station)
    end
    return Modules.Machines:Board(self:PickStation())
end

function Modules.Farming:IsRightTool()
    return not self:UsesTool() or self:CanLift(self.Station) == (self.Filler == nil)
end

function Modules.Farming:UsesTool()
    return self.Station ~= nil and self.Station.Place ~= nil
end

function Modules.Farming:StopTool()
    if self.IsLifting then
        self.IsLifting = false
        Modules.Protection:ReleaseHold()
    end
end

function Modules.Farming:IsTrainingFor(entry, seconds)
    if entry.Model then
        return Modules.Training:OnMachine(entry, seconds)
    end
    local deadline = os.clock() + seconds
    return function()
        return os.clock() < deadline and Modules.Character:IsAlive() and Modules.Character.Model:FindFirstChild(entry.Title) ~= nil
    end
end

function Modules.Farming:HasStalled(entry)
    local now = os.clock()
    local strength = PlayerData.Leaderstats.Strength.Value
    local pause = now - (self.TrainedAt or 0)
    if pause > STALL.PauseSeconds then
        self.GainedAt = math.min((self.GainedAt or now) + pause, now)
    end
    self.TrainedAt = now
    if strength ~= self.SeenStrength then
        self.SeenStrength = strength
        self.GainedAt = now
        self.StallSeconds = STALL.Seconds
    end
    return now - self.GainedAt > math.max(self.StallSeconds, entry.RepTime * STALL.RepTimes)
end

function Modules.Farming:StartOver(entry)
    local stalledBefore = self.StallSeconds > STALL.Seconds
    self.GainedAt = os.clock()
    self.StallSeconds = math.min(self.StallSeconds * 2, STALL.LongestSeconds)
    Modules.Errors:Report("Training", `No gains with {entry.Title or entry.Model.Name}, starting again`)
    if entry.Model then
        Modules.Machines:Leave()
        if stalledBefore then
            Modules.Machines.Refused[entry.Model] = os.clock() + TRAVEL.RefusedSeconds
            self.Station = nil
        end
    else
        Modules.Training:DropTools()
    end
end

function Modules.Farming:Train(entry, condition)
    local misses = self.PetMisses or 0
    local retriesSoon = misses > 0 and misses <= STALL.PetRetries
    local isTraining = self:IsTrainingFor(entry, retriesSoon and STALL.PetRetrySeconds or TRAINING.BoardSeconds)
    local stalled = false
    self.IsLifting = entry.Model == nil
    Modules.Reps:Fast(entry.RepTime, function()
        if not isTraining() or condition and not condition() or self:HasLostPets() then
            return false
        end
        stalled = self:HasStalled(entry)
        return not stalled
    end)
    self:StopTool()
    if stalled then
        self:StartOver(entry)
    end
end

function Modules.Farming:HasBetterMachine(entry)
    if os.clock() < (self.ComparedAt or 0) + TRAVEL.CheckSeconds then
        return false
    end
    self.ComparedAt = os.clock()
    local best = Modules.Machines:Best(self:PickStation())
    return best ~= nil and best.Model ~= entry.Model
end

function Modules.Farming:Grow(condition)
    self:WearStrengthPets()
    local entry = Modules.Machines:Board(self:PickStation())
    if entry then
        self:Train(entry, function()
            return (not condition or condition()) and not self:HasBetterMachine(entry)
        end)
    end
end

function Modules.Farming:GrowAtStation(condition)
    self:WearStrengthPets()
    local entry = self:ReachStation(true)
    if entry then
        self:Train(entry, function()
            if not condition() then
                return false
            end
            return entry.Model and not self:HasBetterMachine(entry) or not entry.Model and self:IsRightTool()
        end)
    end
end

function Modules.Farming:RebirthCost()
    local rebirths = PlayerData.Leaderstats.Rebirths.Value
    local cost = Game.Functions.calculateRequiredRebirthStrength(rebirths, LocalPlayer)
    if self.CheckedRebirths == rebirths then
        return math.max(cost, self.CheckedCost)
    end
    return cost
end

function Modules.Farming:HasEnoughStrength()
    local isAllowed = not self.BlocksRebirths and not self.HoldsRebirths
    return isAllowed and PlayerData.Leaderstats.Strength.Value >= self:RebirthCost()
end

function Modules.Farming:RequestRebirth()
    local rebirths = PlayerData.Leaderstats.Rebirths
    local before = rebirths.Value
    local startedAt = os.clock()
    local acceptedAt
    local function request()
        local sentAt = os.clock()
        if Remotes.Rebirth:InvokeServer("rebirthRequest") then
            acceptedAt = acceptedAt or sentAt
        end
    end
    while not acceptedAt and rebirths.Value == before do
        if self.HoldsRebirths then
            return false
        end
        local elapsed = os.clock() - startedAt
        if elapsed > REBIRTH.Timeout then
            self.CheckedRebirths = before
            self.CheckedCost = PlayerData.Leaderstats.Strength.Value * REBIRTH.RefusedCost
            return false
        end
        task.spawn(request)
        task.wait(elapsed < REBIRTH.Burst and 0 or REBIRTH.Retry)
    end
    waitUntil(1, function()
        return acceptedAt ~= nil
    end)
    self.NextRebirthAt = (acceptedAt or os.clock()) + REBIRTH.Cooldown - REBIRTH.Lead
    return true
end

function Modules.Farming:EquipRebirthPets()
    local remaining = self.Target and self.Target - PlayerData.Leaderstats.Rebirths.Value
    if self.UseBestPets then
        self:SwapAuras(Modules.Auras:ForRebirth(remaining))
        self:SwapPets(Modules.Pets:ForRebirth(remaining and remaining - Modules.Pets:AuraRebirths()))
    end
    if self:PassesTarget(Modules.Pets:RebirthGain()) then
        self:SwapAuras(Modules.Auras:ForRebirth(remaining))
        self:SwapPets(Modules.Pets:ForRebirth(remaining and remaining - Modules.Pets:AuraRebirths()), true)
    end
end

function Modules.Farming:PassesTarget(gain)
    return self.Target ~= nil and PlayerData.Leaderstats.Rebirths.Value + gain > self.Target
end

function Modules.Farming:Rebirth()
    self:EquipRebirthPets()
    if self:PassesTarget(Modules.Pets:RebirthGain()) then
        if self:PassesTarget(math.max(Modules.Pets:AuraRebirths(), 1)) then
            self.RebirthSwitch:Set(false)
            Modules.Errors:Report("Fast Rebirth", "Stopped, your aura would go past your target")
        end
        task.wait(1)
        return
    end
    local rebirths = PlayerData.Leaderstats.Rebirths.Value
    self.CheckedCost = self:RebirthCost()
    self.CheckedRebirths = rebirths
    waitUntil(REBIRTH.Cooldown, function()
        return os.clock() >= self.NextRebirthAt
    end)
    if self:PassesTarget(Modules.Pets:RebirthGain()) then
        return
    end
    if self:HasEnoughStrength() and self:RequestRebirth() then
        waitUntil(1, function()
            return not self:HasEnoughStrength()
        end)
    end
end

function Modules.Farming:AutoRebirth()
    if self.RebirthJob.Enabled or not Modules.Character:IsAlive() then
        return
    end
    local target = self.AutoTarget
    if target and PlayerData.Leaderstats.Rebirths.Value + Modules.Pets:RebirthGain() > target then
        self.AutoRebirthSwitch:Set(false)
        return
    end
    if os.clock() >= self.NextRebirthAt and self:HasEnoughStrength() then
        self:RequestRebirth()
    end
end

function Modules.Farming:SetAutoRebirth(enabled)
    self.AutoRebirthScope:Clean()
    if enabled then
        self.AutoRebirthScope:Loop("Auto Rebirth", 0.5, function()
            self:AutoRebirth()
        end)
    end
end

function Modules.Farming:SetGameRebirths(enabled)
    if (LocalPlayer:GetAttribute("AutoRebirthEnabled") == true) ~= enabled then
        LocalPlayer:SetAttribute("AutoRebirthEnabled", enabled)
        Remotes.SaveSetting:FireServer("autoRebirthOption", "RebirthMenu")
    end
end

function Modules.Farming:HoldRebirths(held)
    if self.HoldsRebirths == held then
        return
    end
    self.HoldsRebirths = held
    if held then
        self.ResumesGameRebirths = LocalPlayer:GetAttribute("AutoRebirthEnabled") == true
        self:SetGameRebirths(false)
    elseif self.ResumesGameRebirths and not self.BlocksRebirths then
        self:SetGameRebirths(true)
    end
end

function Modules.Farming:SetRebirthsBlocked(blocked)
    self.BlockScope:Clean()
    self.BlocksRebirths = blocked
    if not blocked then
        return
    end
    Modules.Errors:Guard("Block Rebirths", function()
        local controller = requireModule(Services.ReplicatedStorage.client.controllers.RebirthController)
        local request = controller.RequestRebirth
        controller.RequestRebirth = function() end
        self.BlockScope:Add(function()
            controller.RequestRebirth = request
        end)
    end)
    self.BlockScope:Loop("Block Rebirths", 1, function()
        self:SetGameRebirths(false)
    end)
end

Modules.Farming.RebirthJob = Modules.Control:Add({
    Name = "Fast Rebirth",
    Priority = Modules.Control.Priority.Training,
    Interval = 0,
    NeedsPlace = function()
        return Modules.Farming:UsesTool()
    end,
    StaysInPlace = function()
        return Modules.Farming.IsLifting == true
    end,
    Run = function()
        if Modules.Farming.Target and PlayerData.Leaderstats.Rebirths.Value >= Modules.Farming.Target then
            Modules.Farming.RebirthSwitch:Set(false)
            task.wait(1)
            return
        end
        Modules.Farming:GrowAtStation(function()
            return not Modules.Farming:HasEnoughStrength()
        end)
        if Modules.Farming:HasEnoughStrength() then
            Modules.Farming:Rebirth()
        end
    end,
    Stop = function()
        Modules.Farming:StopTool()
        Modules.Farming:RestorePets()
    end,
})

Modules.Farming.StrengthJob = Modules.Control:Add({
    Name = "Fast Strength",
    Priority = Modules.Control.Priority.Training + 0.1,
    Interval = 0,
    NeedsPlace = function()
        return Modules.Farming:UsesTool()
    end,
    StaysInPlace = function()
        return Modules.Farming.IsLifting == true
    end,
    Run = function()
        Modules.Farming:WearStrengthPets()
        local entry = Modules.Farming:ReachStation()
        if entry then
            Modules.Farming:Train(entry, function()
                return Modules.Farming:IsRightTool()
            end)
        end
    end,
    Stop = function()
        Modules.Farming:StopTool()
        Modules.Farming:RestorePets()
    end,
})

local PUNCH = {
    Reach = 18,
    Resend = 0.05,
    Damage = 1 / 15,
    DemonDamage = 0.1,
    Regeneration = 0.01,
    HitTimeout = 1.5,
}
local HUNT = {
    SafeDistance = 10,
    KillHeight = 1000,
    BrawlHeight = 12,
    DrawNearSeconds = 0.2,
    LingerSeconds = 6,
    SkipSeconds = 10,
    SkipLimit = 60,
    EquipSeconds = 1,
    FriendRetrySeconds = 5,
    ProtectionAttributes = {"SpawnProtectedUntil", "NewPlayerProtectedUntil"},
}
local PEACEFUL_MAPS = {
    [PLACES.ChristmasMap] = true,
    [PLACES.TradePlaza] = true,
}
local TARGET_GROUPS = {
    "Everyone",
    "Kill List",
    "Good Karma",
    "Bad Karma",
}

Modules.Combat.Group = TARGET_GROUPS[1]
Modules.Combat.Whitelist = {}
Modules.Combat.KillList = {}
Modules.Combat.Killable = setmetatable({}, {__mode = "k"})
Modules.Combat.MaxHits = 10
Modules.Combat.Radius = 50
Modules.Combat.ProtectFriends = true
Modules.Combat.WatchTargets = true
Modules.Combat.ShowRing = true
Modules.Combat.KilledAt = -math.huge
Modules.Combat.Friends = {}
Modules.Combat.Skipped = setmetatable({}, {__mode = "k"})
Modules.Combat.RingScope = Scope.new(Root)

function Modules.Combat:Label(player)
    return `{player.DisplayName} (@{player.Name})`
end

function Modules.Combat:NamesOf(labels)
    local names = {}
    for _, label in labels do
        local name = label:match("@([%w_]+)%)$")
        if name then
            names[name] = true
        end
    end
    return names
end

function Modules.Combat:CurrentLabels(labels)
    local current = {}
    for _, label in labels do
        local player = Services.Players:FindFirstChild(next(self:NamesOf({label})) or "")
        table.insert(current, player and self:Label(player) or label)
    end
    return current
end

function Modules.Combat:PlayerLabels(kept)
    local labels = {}
    for _, player in Services.Players:GetPlayers() do
        if player ~= LocalPlayer then
            table.insert(labels, self:Label(player))
        end
    end
    for _, label in kept do
        if not table.find(labels, label) then
            table.insert(labels, label)
        end
    end
    table.sort(labels, function(first, second)
        return first:lower() < second:lower()
    end)
    return labels
end

function Modules.Combat:CheckFriend(player)
    if player == LocalPlayer then
        return
    end
    while player.Parent do
        local success, isFriend = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, player.UserId)
        if success then
            self.Friends[player] = isFriend
            return
        end
        task.wait(HUNT.FriendRetrySeconds)
    end
end

function Modules.Combat:WatchFriends()
    local befriended, unfriended
    repeat
        local success = pcall(function()
            befriended = Services.StarterGui:GetCore("PlayerFriendedEvent")
            unfriended = Services.StarterGui:GetCore("PlayerUnfriendedEvent")
        end)
        if not success then
            task.wait(HUNT.FriendRetrySeconds)
        end
    until success
    Root:Connect(befriended.Event, function(player)
        self.Friends[player] = true
    end)
    Root:Connect(unfriended.Event, function(player)
        self.Friends[player] = false
    end)
end

function Modules.Combat:IsProtected(player)
    if self.Whitelist[player.Name] then
        return true
    end
    return self.ProtectFriends and self.Friends[player] ~= false
end

function Modules.Combat:FitsGroup(player)
    if self.Group == "Kill List" then
        return self.KillList[player.Name] == true
    end
    if self.Group == "Everyone" then
        return true
    end
    local good = player:FindFirstChild("goodKarma")
    local evil = player:FindFirstChild("evilKarma")
    if not good or not evil or good.Value == evil.Value then
        return false
    end
    return (good.Value > evil.Value) == (self.Group == "Good Karma")
end

function Modules.Combat:IsReachable(player, character)
    if character:GetAttribute("IsRebirthing") then
        return false
    end
    local map = player:FindFirstChild("currentMap")
    if map and PEACEFUL_MAPS[map.Value] or PEACEFUL_MAPS[PlayerData.CurrentMap.Value] then
        return false
    end
    if Modules.Brawl:IsInside(Modules.Character.Model) then
        return Modules.Brawl:IsFighting(Modules.Character.Model) and Modules.Brawl:IsFighting(character)
    end
    return not Modules.Brawl:IsInside(character)
end

function Modules.Combat:DamageOf(player, pets)
    local demon = player:GetAttribute("UltimateDemonDamage") or 0
    local bonus = 1 + demon * PUNCH.DemonDamage + Modules.Pets:TotalOf(pets, "Damage") / 100
    return player.leaderstats.Strength.Value * PUNCH.Damage * bonus
end

function Modules.Combat:UpdateDamage()
    self.Damage = self:DamageOf(LocalPlayer, Modules.Farming:OwnPets())
end

function Modules.Combat:HitsWith(damage, humanoid, wait)
    local regeneration = humanoid.MaxHealth * PUNCH.Regeneration
    local health = math.min(humanoid.Health + regeneration * wait, humanoid.MaxHealth)
    if damage <= 0 then
        return math.huge
    end
    if health <= damage then
        return 1
    end
    local progress = damage - regeneration * TRAINING.PunchInterval
    return progress > 0 and 1 + math.ceil((health - damage) / progress) or math.huge
end

function Modules.Combat:ProtectedSeconds(character)
    local protectedUntil = 0
    for _, attribute in HUNT.ProtectionAttributes do
        protectedUntil = math.max(protectedUntil, character:GetAttribute(attribute) or 0)
    end
    return math.max(protectedUntil - workspace:GetServerTimeNow(), 0)
end

function Modules.Combat:Assess(player)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if player == LocalPlayer or not humanoid or not root or humanoid.Health <= 0 then
        return nil
    end
    local skipped = self:SkipOf(player)
    if skipped and os.clock() < skipped.Until then
        return nil
    end
    if self:IsProtected(player) or not self:IsReachable(player, character) then
        return nil
    end
    local wait = self:ProtectedSeconds(character)
    return {
        Player = player,
        Humanoid = humanoid,
        Root = root,
        Hits = self:HitsWith(self.Damage, humanoid, wait),
        Wait = wait,
    }
end

function Modules.Combat:Pick(accepts)
    local best, bestScore
    if not Modules.Character:IsAlive() then
        return nil
    end
    self:UpdateDamage()
    for _, player in Services.Players:GetPlayers() do
        local target = self:Assess(player)
        if target and accepts(target) then
            local score = target.Wait + target.Hits * TRAINING.PunchInterval
            if not best or score < bestScore then
                best = target
                bestScore = score
            end
        end
    end
    return best
end

function Modules.Combat:IsOnlyTarget(player)
    if self.Group ~= "Kill List" or not self.KillList[player.Name] then
        return false
    end
    for _, other in Services.Players:GetPlayers() do
        if other ~= player and self.KillList[other.Name] then
            return false
        end
    end
    return true
end

function Modules.Combat:AcceptsHits(player, hits)
    return hits <= self.MaxHits or hits < math.huge and self:IsOnlyTarget(player)
end

function Modules.Combat:AcceptsKill(target)
    return self:FitsGroup(target.Player) and self:AcceptsHits(target.Player, target.Hits)
end

function Modules.Combat:Center()
    return self.Place and self.Place.CFrame.Position or Modules.Character.Root.Position
end

function Modules.Combat:AcceptsAura(target)
    local isWeak = target.Hits <= self.MaxHits and target.Wait <= HUNT.DrawNearSeconds
    return isWeak and (target.Root.Position - self:Center()).Magnitude <= self.Radius
end

function Modules.Combat:PickKill()
    return self:Pick(function(target)
        return self:AcceptsKill(target)
    end)
end

function Modules.Combat:PickAura()
    return self:Pick(function(target)
        return self:AcceptsAura(target)
    end)
end

function Modules.Combat:SkipOf(player)
    local skipped = self.Skipped[player]
    if skipped and skipped.Character ~= player.Character then
        self.Skipped[player] = nil
        return nil
    end
    return skipped
end

function Modules.Combat:Skip(player)
    local skipped = self:SkipOf(player)
    local seconds = skipped and math.min(skipped.Seconds * 2, HUNT.SkipLimit) or HUNT.SkipSeconds
    self.Skipped[player] = {
        Character = player.Character,
        Seconds = seconds,
        Until = os.clock() + seconds,
    }
end

function Modules.Combat:HomePlace()
    local home = Modules.Control.Home
    return home and self:CanMoveBack(home) and home or Modules.Control:Here()
end

function Modules.Combat:Depart(place)
    if self.Place and not Modules.Control:CanReturnTo(self.Place) then
        self.Place = nil
        self.HoverPosition = nil
        self:StopWatching()
    end
    self.Place = self.Place or place
    Modules.Protection:ReleaseHold()
end

function Modules.Combat:Watch(subject)
    workspace.CurrentCamera.CameraSubject = self.Spectated or subject
    self.IsWatching = true
end

function Modules.Combat:StopWatching()
    if self.IsWatching and not self.Spectated then
        self.IsWatching = false
        if Modules.Character:IsAlive() then
            workspace.CurrentCamera.CameraSubject = Modules.Character.Humanoid
        end
    end
    if self.CameraPart then
        self.CameraPart:Destroy()
        self.CameraPart = nil
    end
end

function Modules.Combat:WatchPlace()
    if not self.CameraPart then
        local part = Instance.new("Part")
        part.Name = "SilenceCamera"
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.Transparency = 1
        part.Size = Vector3.one
        part.Position = self.Place.CFrame.Position + Vector3.yAxis * 1.5
        part.Parent = workspace
        self.CameraPart = part
    end
    self:Watch(self.CameraPart)
end

function Modules.Combat:UpdateCamera(target)
    if self.WatchTargets then
        self:Watch(target.Humanoid)
    else
        self:StopWatching()
    end
end

function Modules.Combat:SetWatchTargets(enabled)
    self.WatchTargets = enabled
    if Modules.Control.Current ~= self.KillJob or not self.Place then
        return
    end
    if self.Target or not enabled then
        self:UpdateCamera(self.Target)
    end
end

function Modules.Combat:CanMoveBack(place)
    return Modules.Character:IsAlive() and Modules.Machines:IsInMap(place.Map) and Modules.Control:CanReturnTo(place)
end

function Modules.Combat:Return()
    local place = self.Place
    self.Place = nil
    self.HoverPosition = nil
    if place and self:CanMoveBack(place) then
        Modules.Character:MoveTo(place.CFrame)
    end
    self:StopWatching()
end

function Modules.Combat:HoverPlace(root)
    local height = Modules.Brawl:IsFighting(Modules.Character.Model) and HUNT.BrawlHeight or HUNT.KillHeight
    return root.Position + Vector3.yAxis * height
end

function Modules.Combat:Hover(position)
    self.HoverPosition = position
    Modules.Character.Root.CFrame = CFrame.new(position)
    Modules.Character.Root.AssemblyLinearVelocity = Vector3.zero
    Modules.Character.Root.AssemblyAngularVelocity = Vector3.zero
end

function Modules.Combat:IsInReach(root)
    local offset = root.Position - Modules.Character.Root.Position
    return Vector3.new(offset.X, 0, offset.Z).Magnitude <= PUNCH.Reach
end

function Modules.Combat:IsFightable(target)
    if not Modules.Character:IsAlive() or not target.Root.Parent or target.Humanoid.Health <= 0 then
        return false
    end
    return not self:IsProtected(target.Player) and self:IsReachable(target.Player, target.Humanoid.Parent)
end

function Modules.Combat:RememberTool()
    if self.HeldTool == nil and Modules.Character:IsAlive() then
        self.HeldTool = Modules.Character.Model:FindFirstChildOfClass("Tool") or false
    end
end

function Modules.Combat:RestoreTool()
    if self.HeldTool == nil then
        return
    end
    local tool = self.HeldTool
    self.HeldTool = nil
    Modules.Training:DropTools()
    if tool and tool.Parent == LocalPlayer.Backpack and Modules.Character:IsAlive() then
        Modules.Character.Humanoid:EquipTool(tool)
    end
end

function Modules.Combat:AllowWalking()
    local home = Modules.Control.Home
    if not home or home.Machine or self.Place or self.FollowPlace or not Modules.Machines:IsInMap(home.Map) then
        return
    end
    if (home.CFrame.Position - Modules.Character.Root.Position).Magnitude <= PUNCH.Reach then
        Modules.Control.Home = nil
    end
end

function Modules.Combat:IsNearProtected()
    for _, player in Services.Players:GetPlayers() do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if player ~= LocalPlayer and root and self:IsProtected(player) then
            if (root.Position - Modules.Character.Root.Position).Magnitude <= HUNT.SafeDistance then
                return true
            end
        end
    end
    return false
end

function Modules.Combat:CanStay(target)
    return self:IsInReach(target.Root) and not self:IsNearProtected()
end

function Modules.Combat:Fight(target, staysClose)
    Modules.Machines:Leave()
    self:RememberTool()
    self.Target = target
    if staysClose then
        self:AllowWalking()
    end
    local health = target.Humanoid.Health
    local fightSeconds = target.Hits * TRAINING.PunchInterval * 2
    local deadline = os.clock() + target.Wait + HUNT.EquipSeconds + PUNCH.HitTimeout
    local finalDeadline = deadline + fightSeconds
    local hasPunched = false
    local punchAt = 0
    while self:IsFightable(target) do
        local now = os.clock()
        if now > math.min(deadline, finalDeadline) then
            self:Skip(target.Player)
            break
        end
        if not staysClose then
            self:Hover(self:HoverPlace(target.Root))
        elseif not self:IsInReach(target.Root) then
            break
        end
        if now >= punchAt then
            punchAt = now + PUNCH.Resend
            local isPunching = Modules.Training:Punch(target.Root)
            if isPunching and not hasPunched then
                hasPunched = true
                deadline = os.clock() + target.Wait + PUNCH.HitTimeout
                finalDeadline = deadline + fightSeconds
            end
        end
        Services.RunService.Heartbeat:Wait()
        local current = target.Humanoid.Health
        if current < health then
            self.Skipped[target.Player] = nil
            deadline = os.clock() + PUNCH.HitTimeout
        end
        health = current
    end
    if target.Humanoid.Health <= 0 then
        self.KilledAt = os.clock()
    end
    self.Target = nil
end

function Modules.Combat:Stop()
    self.Target = nil
    self:RestoreTool()
    self:Return()
end

function Modules.Combat:Describe()
    if self.Target then
        return self:Label(self.Target.Player)
    end
    return "Nobody"
end

function Modules.Combat:IsSafe(player)
    local character = player.Character
    if not character or self:IsProtected(player) or not self:IsReachable(player, character) then
        return true
    end
    return self:ProtectedSeconds(character) > HUNT.LingerSeconds
end

function Modules.Combat:IsKillable(player)
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then
        self.Killable[player] = self:AcceptsHits(player, self:HitsWith(self.Damage, humanoid, 0))
    end
    return self.Killable[player] == true
end

function Modules.Combat:DescribeKillable()
    local killable = 0
    local total = 0
    self:UpdateDamage()
    for _, player in Services.Players:GetPlayers() do
        if player ~= LocalPlayer then
            total += 1
            if self:FitsGroup(player) and not self:IsSafe(player) and self:RootOf(player) and self:IsKillable(player) then
                killable += 1
            end
        end
    end
    if total == 0 then
        return "Nobody"
    end
    return `{killable} of {total} {total == 1 and "player" or "players"}`
end

function Modules.Combat:UpdateRing()
    local isShown = Modules.Character:IsAlive()
    self.Ring.Visible = isShown
    if not isShown then
        return
    end
    local height = Modules.Character.Humanoid.HipHeight + Modules.Character.Root.Size.Y / 2 - 0.2
    self.Ring.CFrame = CFrame.new(self:Center() - Vector3.yAxis * height) * CFrame.Angles(math.pi / 2, 0, 0)
    self.Ring.Radius = self.Radius
end

function Modules.Combat:SetRing(enabled)
    self.RingScope:Clean()
    if not enabled then
        return
    end
    local ring = Instance.new("CylinderHandleAdornment")
    ring.Name = "SilenceRing"
    ring.Adornee = workspace.Terrain
    ring.Color3 = COLORS.Red
    ring.Transparency = 0.35
    ring.Height = 0.1
    ring.Parent = PlayerData.Gui
    self.Ring = ring
    self.RingScope:Add(function()
        ring:Destroy()
    end)
    self.RingScope:Connect(Services.RunService.Heartbeat, function()
        self:UpdateRing()
    end)
end

function Modules.Combat:RefreshRing()
    self:SetRing(self.ShowRing and self.AuraJob.Enabled)
end

Root:Connect(Modules.Character.Spawned.Event, function()
    if not Modules.Combat.IsWatching then
        workspace.CurrentCamera.CameraSubject = Modules.Character.Humanoid
    end
end)

Modules.Combat.KillJob = Modules.Control:Add({
    Name = "Auto Kill",
    Priority = Modules.Control.Priority.Kill,
    Interval = 0,
    ReturnsHome = true,
    Ready = function()
        local target = Modules.Combat:PickKill()
        if target and target.Wait <= HUNT.LingerSeconds then
            return true
        end
        local canLinger = Modules.Combat.Place ~= nil and Modules.Control:CanReturnTo(Modules.Combat.Place)
        return canLinger and os.clock() - Modules.Combat.KilledAt < HUNT.LingerSeconds
    end,
    Run = function()
        local target = Modules.Combat:PickKill()
        if not target then
            if Modules.Combat.HoverPosition and Modules.Combat.Place and Modules.Control:CanReturnTo(Modules.Combat.Place) then
                Modules.Combat:Hover(Modules.Combat.HoverPosition)
            end
            return
        end
        Modules.Machines:Leave()
        Modules.Combat:Depart(Modules.Combat:HomePlace())
        Modules.Combat:UpdateCamera(target)
        if target.Wait > HUNT.DrawNearSeconds then
            Modules.Combat:Hover(Modules.Combat:HoverPlace(target.Root))
        else
            Modules.Combat:Fight(target)
        end
    end,
    Stop = function()
        Modules.Combat:Stop()
    end,
})

Modules.Combat.AuraJob = Modules.Control:Add({
    Name = "Kill Aura",
    Priority = Modules.Control.Priority.Kill + 0.1,
    Interval = 0,
    ReturnsHome = true,
    StaysInPlace = function()
        return Modules.Combat.Place == nil
    end,
    Ready = function()
        return Modules.Combat:PickAura() ~= nil
    end,
    Run = function()
        local target = Modules.Combat:PickAura()
        if not target then
            return
        end
        local staysClose = Modules.Combat:CanStay(target)
        if not staysClose then
            Modules.Machines:Leave()
            Modules.Combat:Depart(Modules.Control:Here())
            Modules.Combat:WatchPlace()
        end
        Modules.Combat:Fight(target, staysClose)
        if Modules.Combat.Place then
            Modules.Combat:Return()
        end
    end,
    Stop = function()
        Modules.Combat:Stop()
    end,
})

local REACH = {
    Height = Vector3.new(0, 4, 0),
    RetrySeconds = 5,
    StreamSeconds = 5,
    ArrivalSeconds = 3,
}

Modules.Combat.FollowJob = Modules.Control:Add({
    Name = "Follow Player",
    Priority = Modules.Control.Priority.Kill + 0.2,
    Interval = 0,
    ReturnsHome = true,
    Ready = function()
        return Modules.Combat:FollowedPlayer() ~= nil
    end,
    Run = function()
        local player = Modules.Combat:FollowedPlayer()
        if not player or not player.Character or not Modules.Character:IsAlive() then
            return
        end
        Modules.Combat.FollowPlace = Modules.Combat.FollowPlace or Modules.Control:Here()
        local root = Modules.Combat:ReachPlayer(player)
        if root and Modules.Character:IsAlive() then
            Modules.Machines:Leave()
            Modules.Character.Root.CFrame = root.CFrame
            Modules.Character.Root.AssemblyLinearVelocity = root.AssemblyLinearVelocity
        end
    end,
    Stop = function(job)
        if not job.Enabled or not Modules.Combat:FollowedPlayer() then
            Modules.Combat:EndFollow()
        end
    end,
})

function Modules.Combat:RootOf(player)
    return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

function Modules.Combat:ReachPlayer(player)
    local world = Modules.Machines:WorldOf(player)
    if world ~= Modules.Machines:WorldOf(LocalPlayer) and not Modules.Machines:TravelTo(world) then
        task.wait(REACH.RetrySeconds)
        return nil
    end
    local root = self:RootOf(player)
    if root or not player.Character then
        return root
    end
    local gym = Modules.Machines:AreaOf(splitWords(player.currentMap.Value))
    local entrance = gym and gym.teleportPartRef.Value
    for _, place in {player.Character:GetPivot(), entrance and entrance.CFrame + REACH.Height} do
        LocalPlayer:RequestStreamAroundAsync(place.Position, REACH.StreamSeconds)
        if not self:RootOf(player) then
            Modules.Character:MoveTo(CFrame.new(place.Position))
            waitUntil(REACH.ArrivalSeconds, function()
                return self:RootOf(player) ~= nil
            end)
        end
        if self:RootOf(player) then
            break
        end
    end
    return self:RootOf(player)
end

function Modules.Combat:FollowedPlayer()
    return self.Followed and Services.Players:FindFirstChild(self.Followed)
end

function Modules.Combat:EndFollow()
    local place = self.FollowPlace
    self.FollowPlace = nil
    if not place or not self:CanMoveBack(place) then
        return
    end
    if self.Place then
        self.Place = place
    else
        Modules.Character:MoveTo(place.CFrame)
    end
end

function Modules.Combat:CheckFollow()
    if self.FollowPlace and not self:FollowedPlayer() and Modules.Control.Current ~= self.FollowJob then
        self:EndFollow()
    end
end

function Modules.Combat:SetFollow(enabled)
    Modules.Control:SetEnabled(self.FollowJob, enabled)
    if not enabled and Modules.Control.Current ~= self.FollowJob then
        self:EndFollow()
    end
end

local BRAWL_JOIN_SECONDS = 5

function Modules.Brawl:IsFighting(character)
    return character ~= nil and character:GetAttribute("InBattle") == true
end

function Modules.Brawl:IsInside(character)
    return character ~= nil and character:GetAttribute("LastMapCFrame") ~= nil
end

function Modules.Brawl:CanJoin()
    local isOpen = World.Brawl:GetAttribute("BrawlInProgress") and not World.Brawl:GetAttribute("BrawlStarted")
    if not isOpen then
        self.WasRefused = false
        return false
    end
    return not self.WasRefused and not PEACEFUL_MAPS[PlayerData.CurrentMap.Value]
end

function Modules.Brawl:Join()
    Modules.Machines:Leave()
    Remotes.Brawl:FireServer("joinBrawl")
    self.WasRefused = not waitUntil(BRAWL_JOIN_SECONDS, function()
        return self:IsInside(Modules.Character.Model)
    end)
    if not self.WasRefused then
        table.clear(Modules.Combat.Skipped)
    end
end

function Modules.Brawl:PickOpponent()
    return Modules.Combat:Pick(function(target)
        return target.Wait <= HUNT.LingerSeconds
    end)
end

Modules.Brawl.Job = Modules.Control:Add({
    Name = "Auto Brawl",
    Priority = Modules.Control.Priority.Event,
    Interval = 0,
    ReturnsHome = true,
    Ready = function()
        return Modules.Brawl:IsInside(Modules.Character.Model) or Modules.Brawl:CanJoin()
    end,
    Run = function()
        if not Modules.Brawl:IsInside(Modules.Character.Model) then
            Modules.Brawl:Join()
            return
        end
        local target = Modules.Brawl:IsFighting(Modules.Character.Model) and Modules.Brawl:PickOpponent()
        if target then
            Modules.Combat:Depart(Modules.Combat:HomePlace())
            Modules.Combat:Fight(target)
        else
            task.wait(0.1)
        end
    end,
    Stop = function()
        Modules.Combat:Stop()
    end,
})

for _, player in Services.Players:GetPlayers() do
    Root:Spawn(Modules.Combat.CheckFriend, Modules.Combat, player)
end
Root:Spawn(Modules.Combat.WatchFriends, Modules.Combat)
Root:Connect(Services.Players.PlayerAdded, function(player)
    Root:Spawn(Modules.Combat.CheckFriend, Modules.Combat, player)
end)
Root:Connect(Services.Players.PlayerRemoving, function(player)
    Modules.Combat.Friends[player] = nil
    task.defer(Modules.Combat.CheckFollow, Modules.Combat)
end)

do
    local WEBHOOK = {
        Hosts = {
            ["discord.com"] = true,
            ["discordapp.com"] = true,
            ["canary.discord.com"] = true,
            ["ptb.discord.com"] = true,
        },
        Attempts = 3,
        Retry = 5,
        Limit = 20,
    }

    Modules.Webhook.Kinds = {
        "Boss Spawned",
        "Chest Rewards",
        "Boss Despawned",
    }
    Modules.Webhook.Queue = {}
    Modules.Webhook.Scope = Scope.new(Root)
    Modules.Webhook.Messages = table.clone(Modules.Webhook.Kinds)

    function Modules.Webhook:SetLink(text)
        local link = text:match("^%s*(.-)%s*$")
        local host, path = link:match("^https://([^/]+)(/api/webhooks/%d+/[%w_%-]+)$")
        self.Link = WEBHOOK.Hosts[host] and `https://{host}{path}` or nil
        return self.Link ~= nil or link == ""
    end

    function Modules.Webhook:SetEnabled(enabled)
        self.IsEnabled = enabled
        if not enabled then
            table.clear(self.Queue)
        end
    end

    function Modules.Webhook:Post(message)
        local send = request or http_request or type(http) == "table" and http.request or type(syn) == "table" and syn.request
        if type(send) ~= "function" then
            return nil
        end
        local success, response = pcall(function()
            return send({
                Url = self.Link,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                },
                Body = Services.HttpService:JSONEncode({
                    username = "Silence Notifications",
                    avatar_url = LINKS.Root .. "assets/silence-logo-round.png",
                    allowed_mentions = {
                        parse = {},
                    },
                    embeds = {
                        {
                            title = message.Title,
                            description = message.Text,
                            color = tonumber(message.Color:ToHex(), 16),
                            footer = {
                                text = message.Time,
                            },
                        },
                    },
                }),
            })
        end)
        return success and type(response) == "table" and tonumber(response.StatusCode) or nil
    end

    function Modules.Webhook:Deliver()
        while #self.Queue > 0 and self.Link do
            local message = table.remove(self.Queue, 1)
            for attempt = 1, WEBHOOK.Attempts do
                local status = self:Post(message)
                if status and status < 300 then
                    break
                end
                local isFinal = status and status >= 400 and status < 500 and status ~= 429
                if isFinal or attempt == WEBHOOK.Attempts then
                    Modules.Errors:Report("Discord", `Message not sent ({status or "no answer"})`)
                    break
                end
                task.wait(WEBHOOK.Retry * attempt)
            end
        end
        self.IsBusy = false
    end

    function Modules.Webhook:Send(kind, title, text, color)
        if not self.Link or #self.Queue >= WEBHOOK.Limit then
            return
        end
        if kind and not (self.IsEnabled and table.find(self.Messages, kind)) then
            return
        end
        table.insert(self.Queue, {
            Title = title,
            Text = text,
            Color = color,
            Time = Script.Window:GetTimeText(),
        })
        if not self.IsBusy then
            self.IsBusy = true
            self.Scope:Spawn(self.Deliver, self)
        end
    end
end

do
    local BODY = {
        WorkSize = 2,
        WorkLimit = 12,
        RestoreInterval = 0.5,
    }

    function Modules.Body:Setting(name)
        if LocalPlayer:GetAttribute(`UsingCustom{name}`) then
            return Game:Read(`custom{name}`) or math.huge
        end
        return math.huge
    end

    function Modules.Body:Apply(size, speed)
        local _, newSize = Remotes.Body:InvokeServer("changeSize", size)
        local newSpeed = 0
        if speed then
            _, newSpeed = Remotes.Body:InvokeServer("changeSpeed", speed)
        end
        return type(newSize) == "number" and type(newSpeed) == "number"
    end

    function Modules.Body:Set(size, speed)
        self.IsWanted = true
        self.Original = self.Original or {
            Size = self:Setting("Size"),
            Speed = self:Setting("Speed"),
        }
        Environment.SilenceMuscleLegendsBody = self.Original
        self:Apply(size, speed)
        task.wait(RETURN.SettleSeconds)
    end

    function Modules.Body:Shrink()
        if self.Original then
            self.IsWanted = true
        end
        local scale = Modules.Character:IsAlive() and Modules.Character.Humanoid:FindFirstChild("BodyHeightScale")
        if scale and scale.Value > BODY.WorkLimit then
            self:Set(BODY.WorkSize)
        end
    end

    function Modules.Body:CanRestore()
        return Modules.Character:IsAlive()
            and not Modules.Control.Home
            and not PlayerData.MachineInUse.Value
            and not Modules.Brawl:IsInside(Modules.Character.Model)
    end

    function Modules.Body:RestoreNow()
        if not self.Original then
            return
        end
        self.IsWanted = false
        Modules.Machines:Leave()
        if Modules.Character:IsAlive() then
            self:TryRestore()
            task.wait(RETURN.SettleSeconds)
        end
        self:Restore()
    end

    function Modules.Body:Adopt()
        self.Original = Environment.SilenceMuscleLegendsBody
        self:Restore()
    end

    function Modules.Body:HasSuccessor()
        local owner = Environment.SilenceMuscleLegends
        return owner ~= nil and owner ~= Script
    end

    function Modules.Body:TryRestore()
        local original = self.Original
        local success, accepted = Modules.Errors:Guard("Body", self.Apply, self, original.Size, original.Speed)
        if success and accepted and not self.IsWanted then
            self.Original = nil
            Environment.SilenceMuscleLegendsBody = nil
        end
    end

    function Modules.Body:Restore()
        self.IsWanted = false
        if not self.Original or self.IsRestoring then
            return
        end
        self.IsRestoring = true
        task.spawn(function()
            while self.Original and not self.IsWanted and not self:HasSuccessor() do
                if Script.Destroyed then
                    Modules.Character:WaitForLife(0)
                end
                if self:CanRestore() then
                    self:TryRestore()
                end
                task.wait(BODY.RestoreInterval)
            end
            self.IsRestoring = false
        end)
    end
end

do
    local DODGE = {
        ReachShare = 0.8,
        Share = 0.85,
        Margin = 14,
        Lead = 0.5,
        Linger = 0.15,
        Angles = 24,
        LatePenalty = 10000,
        DistancePenalty = 150,
    }
    local ARENA = {
        Share = 0.9,
        Height = 40,
        EntryShare = 0.8,
        Slack = 30,
        RefusedPause = 15,
        LongestPause = 240,
        EntryAttempts = 3,
        EntryHeight = 150,
        StreamSeconds = 5,
        LoadSeconds = 15,
        ChristmasHitSeconds = 1.2,
    }
    local WALK = {
        Tolerance = 6,
        StuckLimit = 3,
        StuckSeconds = 1,
        StuckDistance = 3,
        Limit = 500,
        Flat = Vector3.new(1, 0, 1),
        Slope = 0.6,
        DetourSeconds = 0.3,
    }
    local FLY = {
        Clearance = 10,
        ReachShare = 0.85,
        Orbit = 20,
        Turn = 0.6,
        Speed = 220,
        Jump = 400,
        Rise = 120,
        Lead = 0.4,
        HurtShare = 0.05,
        HurtSeconds = 1,
    }
    local STUCK = {
        Seconds = 8,
        RespawnSeconds = 15,
    }
    local CHEST = {
        Share = 0.6,
        WalkSeconds = 12,
        OpenSeconds = 3,
        Pause = 20,
        WaitSeconds = 12,
    }
    local READY = {
        Strength = 2000,
        Speed = 100,
        Attempts = 5,
        Seconds = 2,
        DamageShare = 0.75,
        GrowSeconds = 30,
        StallSeconds = 4,
    }

    Modules.Bosses.Methods = {"Walk", "Fly"}
    Modules.Bosses.Method = Modules.Bosses.Methods[1]
    Modules.Bosses.Hurts = {}
    Modules.Bosses.HitAt = 0
    Modules.Bosses.IdleSeconds = 0
    Modules.Bosses.Recoveries = 0
    Modules.Bosses.Respawned = setmetatable({}, {__mode = "k"})
    Modules.Bosses.UseBestPets = true
    Modules.Bosses.GrowsBody = true
    Modules.Bosses.OpensChests = true
    Modules.Bosses.LongestFight = 8
    Modules.Bosses.SkippedChests = {}
    Modules.Bosses.RefusedMaps = {}
    Modules.Bosses.Refused = setmetatable({}, {__mode = "k"})
    Modules.Bosses.GrowUntil = setmetatable({}, {__mode = "k"})
    Modules.Bosses.HoldScope = Scope.new(Root)
    Modules.Bosses.FlyScope = Scope.new(Root)

    function Modules.Bosses:Titles()
        local titles = {}
        for _, tier in Game.Bosses and Game.Bosses.RARITIES or {} do
            table.insert(titles, tier.DisplayName)
        end
        for _, config in {Game.AlienBosses, Game.ChristmasBosses} do
            for _, info in config.ENABLED and config.BOSSES or {} do
                table.insert(titles, info.DisplayName)
            end
        end
        return titles
    end

    function Modules.Bosses:FindTagged(tag, id)
        for _, instance in Services.CollectionService:GetTagged(tag) do
            local fits = id == nil or instance:GetAttribute("BossId") == id
            if fits and instance:IsDescendantOf(workspace) then
                return instance
            end
        end
        return nil
    end

    function Modules.Bosses:DescribeEvent(model)
        local index = model:GetAttribute("BossRarityIndex") or workspace:GetAttribute(Game.Bosses.ATTR_RARITY)
        local tier = Game.Bosses.RARITIES[index]
        return tier and {
            Model = model,
            Title = tier.DisplayName,
            Color = tier.Color,
            Tier = tier,
            Rank = 100 + index,
            Map = PLACES.MainWorld,
            SpawnTag = Game.Bosses.ARENA_SPAWN_TAG,
            Radius = tier.LeashRadius,
            Health = function()
                return workspace:GetAttribute(Game.Bosses.ATTR_HEALTH) or 0
            end,
            MaxHealth = workspace:GetAttribute(Game.Bosses.ATTR_MAX_HEALTH) or tier.MaxHealth,
        }
    end

    function Modules.Bosses:DescribeGymBoss(model, config, map, rank)
        local info = config.FindBoss(model:GetAttribute(config.BOSS_ID_ATTRIBUTE))
        if not info then
            return nil
        end
        return {
            Model = model,
            Title = info.DisplayName,
            Color = info.Color,
            Tier = config.GetTier(info),
            Rank = rank + config.GetTierIndex(info),
            Map = map,
            SpawnTag = config.SPAWN_TAG,
            SpawnId = info.Id,
            Radius = config.DEFAULT_ARENA_RADIUS,
            Info = info.PowerRequirement and info,
            Health = function()
                return model:GetAttribute("Health") or 0
            end,
            MaxHealth = model:GetAttribute("MaxHealth") or info.MaxHealth,
        }
    end

    function Modules.Bosses:All()
        local bosses = {}
        local function collect(config, describe)
            if not config or not config.ENABLED then
                return
            end
            for _, model in Services.CollectionService:GetTagged(config.BOSS_TAG) do
                local boss = model:IsDescendantOf(workspace) and describe(model)
                if boss and boss.Health() > 0 then
                    table.insert(bosses, boss)
                end
            end
        end
        collect(Game.Bosses, function(model)
            return self:DescribeEvent(model)
        end)
        collect(Game.AlienBosses, function(model)
            return self:DescribeGymBoss(model, Game.AlienBosses, Game.AlienBosses.GYM_NAME, 50)
        end)
        collect(Game.ChristmasBosses, function(model)
            return self:DescribeGymBoss(model, Game.ChristmasBosses, PLACES.ChristmasMap, 0)
        end)
        return bosses
    end

    function Modules.Bosses:Power()
        return LocalPlayer:GetAttribute("ChristmasPower") or 0
    end

    function Modules.Bosses:PowerFor(info)
        local quickEnough = info.MaxHealth * ARENA.ChristmasHitSeconds / (self.LongestFight * 60)
        return math.ceil(math.max(info.PowerRequirement, math.min(quickEnough, info.DamageCap)))
    end

    function Modules.Bosses:Refuse(list, key)
        local known = list[key]
        local pause = known and math.min(known.Pause * 2, ARENA.LongestPause) or ARENA.RefusedPause
        list[key] = {
            Pause = pause,
            Until = os.clock() + pause,
        }
    end

    function Modules.Bosses:IsRefused(list, key)
        local known = list[key]
        return known ~= nil and os.clock() < known.Until
    end

    function Modules.Bosses:CanEnter(map)
        if Modules.Machines:IsInMap(map) then
            return true
        end
        if self:IsRefused(self.RefusedMaps, map) then
            return false
        end
        if Modules.Machines:IsMainWorld(map) then
            return true
        end
        local area = Modules.Machines:AreaOf(splitWords(map))
        return area ~= nil and area:GetAttribute("Closed") ~= true and Modules.Machines:IsUnlocked(splitWords(map))
    end

    function Modules.Bosses:Travel(map)
        if Modules.Machines:TravelTo(map) then
            self.RefusedMaps[map] = nil
            return Modules.Character:IsAlive()
        end
        if Modules.Character:IsAlive() then
            self:Refuse(self.RefusedMaps, map)
            Modules.Errors:Report("Auto Boss", `Could not travel to {splitWords(map)}`)
        end
        return false
    end

    function Modules.Bosses:IsStarted(boss)
        return self.Started ~= nil and self.Started.Model == boss.Model
    end

    function Modules.Bosses:ForgetDefeated()
        local started = self.Started
        if started and (not started.Model:IsDescendantOf(workspace) or started.Health() <= 0) then
            self.Started = nil
        end
    end

    function Modules.Bosses:IsActive()
        return self.Job.Enabled or self.Job.IsWanted ~= nil and self.Job.IsWanted()
    end

    function Modules.Bosses:HoldRebirths(boss)
        if boss.Info or self.HeldFor == boss.Model then
            return
        end
        self.HoldScope:Clean()
        self.HeldFor = boss.Model
        self.HoldScope:Add(function()
            self.HeldFor = nil
            Modules.Farming:HoldRebirths(false)
        end)
        Modules.Farming:HoldRebirths(true)
        self.HoldScope:Spawn(function()
            while self:IsActive() and boss.Model:IsDescendantOf(workspace) and boss.Health() > 0 and self:IsWorth(boss) do
                task.wait(0.2)
            end
            self.HoldScope:Clean()
        end)
    end

    function Modules.Bosses:IsBusy()
        if not self:IsActive() then
            return false
        end
        if os.clock() < (self.ChestUntil or 0) or self.OpensChests and #self:Chests() > 0 then
            return true
        end
        local boss = self:Pick()
        return boss ~= nil and self:IsStarted(boss)
    end

    function Modules.Bosses:IsWorth(boss)
        if not self.Selected[boss.Title] or not self:CanEnter(boss.Map) then
            return false
        end
        if self:IsRefused(self.Refused, boss.Model) then
            return false
        end
        local info = boss.Info
        if not info then
            return true
        end
        local power = self:Power()
        if power < info.PowerRequirement then
            return false
        end
        if power >= self:PowerFor(info) or self:IsStarted(boss) then
            return true
        end
        local hits = boss.Health() / math.min(power, info.DamageCap)
        return hits * ARENA.ChristmasHitSeconds <= self.LongestFight * 60
    end

    function Modules.Bosses:Pick()
        self:ForgetDefeated()
        local best, bestRank
        for _, boss in self:All() do
            if self:IsWorth(boss) then
                if self:IsStarted(boss) then
                    return boss
                end
                if not best or boss.Rank > bestRank then
                    best = boss
                    bestRank = boss.Rank
                end
            end
        end
        return best
    end

    function Modules.Bosses:NextGoal()
        local config = Game.ChristmasBosses
        if not config or not config.ENABLED then
            return nil
        end
        local power = self:Power()
        local best, bestPower
        for _, info in config.BOSSES do
            local needed = self:PowerFor(info)
            if self.Selected[info.DisplayName] and needed > power and (not best or needed < bestPower) then
                best = info
                bestPower = needed
            end
        end
        return best, bestPower
    end

    function Modules.Bosses:DescribePower()
        local info, needed = self:NextGoal()
        local power = Modules.Format.Short(self:Power())
        return info and `{power} of {Modules.Format.Short(needed)} for {info.DisplayName}` or `{power}, enough for all`
    end

    function Modules.Bosses:DescribeNext()
        if not Game.Bosses then
            return "Unknown"
        end
        if workspace:GetAttribute(Game.Bosses.ATTR_ACTIVE) then
            return `{workspace:GetAttribute(Game.Bosses.ATTR_DISPLAY_NAME) or "Boss"} is here`
        end
        if workspace:GetAttribute(Game.Bosses.ATTR_PAUSED) then
            return "Paused"
        end
        local time = workspace:GetAttribute(Game.Bosses.ATTR_NEXT_TIME)
        return time and Modules.Format.Duration(math.max(time - workspace:GetServerTimeNow(), 0)) or "Unknown"
    end

    function Modules.Bosses:DescribeTarget()
        local boss = self.Target or self:Pick()
        if not boss then
            return "None", "None"
        end
        local health = boss.Health()
        local share = math.ceil(health / math.max(boss.MaxHealth, 1) * 100)
        return boss.Title, `{Modules.Format.Short(health)} of {Modules.Format.Short(boss.MaxHealth)} ({share}%)`
    end

    function Modules.Bosses:Ground(position, height)
        local ignored = {}
        for _, player in Services.Players:GetPlayers() do
            table.insert(ignored, player.Character)
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = ignored
        params.RespectCanCollide = true
        params.IgnoreWater = true
        local origin = Vector3.new(position.X, height + ARENA.Height, position.Z)
        local result = workspace:Raycast(origin, Vector3.yAxis * -ARENA.Height * 2, params)
        return result and result.Position
    end

    function Modules.Bosses:Feet()
        return Modules.Character.Root.Position.Y - Modules.Character.Humanoid.HipHeight - Modules.Character.Root.Size.Y / 2
    end

    function Modules.Bosses:IsClear(boss, spot)
        local root = Modules.Character.Root
        local ignored = {
            boss.Model,
        }
        for _, player in Services.Players:GetPlayers() do
            table.insert(ignored, player.Character)
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = ignored
        params.RespectCanCollide = true
        params.IgnoreWater = true
        params.CollisionGroup = root.CollisionGroup
        local way = (spot - root.Position) * WALK.Flat
        local result = workspace:Spherecast(root.Position, root.Size.X / 2, way, params)
        return not result or result.Normal.Y >= WALK.Slope
    end

    function Modules.Bosses:PlaceOn(ground)
        local height = Modules.Character.Humanoid.HipHeight + Modules.Character.Root.Size.Y / 2 + 1
        return Modules.Character:MoveTo(CFrame.new(ground + Vector3.yAxis * height))
    end

    function Modules.Bosses:DistanceTo(position)
        return ((position - Modules.Character.Root.Position) * WALK.Flat).Magnitude
    end

    function Modules.Bosses:Locate(boss)
        if boss.IsLocated then
            return
        end
        local marker = self:FindTagged(boss.SpawnTag, boss.SpawnId)
        if not boss.Center then
            local center = marker and marker.Position or boss.Model:GetPivot().Position
            LocalPlayer:RequestStreamAroundAsync(center, ARENA.StreamSeconds)
            marker = marker or self:FindTagged(boss.SpawnTag, boss.SpawnId)
        end
        boss.IsLocated = marker ~= nil
        boss.Center = marker and marker.Position or boss.Model:GetPivot().Position
        boss.ArenaRadius = marker and marker:GetAttribute("ArenaRadius") or boss.ArenaRadius or boss.Radius
        boss.Radius = boss.ArenaRadius * ARENA.Share
        boss.Limit = boss.Radius + ARENA.Slack
        boss.DodgeRange = boss.Tier.StompRadius + DODGE.Margin + ARENA.Slack
    end

    function Modules.Bosses:IsLevel(boss)
        return math.abs(self:Feet() - boss.Center.Y) <= ARENA.Height
    end

    function Modules.Bosses:IsInArena(boss)
        return self:DistanceTo(boss.Center) <= boss.Radius and self:IsLevel(boss)
    end

    function Modules.Bosses:IsNearFight(boss)
        local isClose = self:DistanceTo(boss.Center) <= boss.Limit
            or self:DistanceTo(boss.Model:GetPivot().Position) <= boss.DodgeRange
        return isClose and self:IsLevel(boss)
    end

    function Modules.Bosses:PlaceInArena(boss)
        local bossPosition = boss.Model:GetPivot().Position
        local best, bestDistance
        for index = 1, DODGE.Angles do
            local angle = index / DODGE.Angles * math.pi * 2
            local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * boss.Radius * ARENA.EntryShare
            local ground = self:Ground(boss.Center + offset, boss.Center.Y)
            local distance = ground and ((ground - bossPosition) * WALK.Flat).Magnitude
            if ground and (not best or distance > bestDistance) then
                best = ground
                bestDistance = distance
            end
        end
        return best ~= nil and self:PlaceOn(best)
    end

    function Modules.Bosses:HitboxOf(boss)
        return boss.Model:FindFirstChild(Game.Bosses.BOSS_DAMAGE_HITBOX_NAME)
    end

    function Modules.Bosses:IsThere(boss)
        return Modules.Character:IsAlive() and boss.Model:IsDescendantOf(workspace) and boss.Health() > 0
    end

    function Modules.Bosses:Float(position, center)
        local root = Modules.Character.Root
        local focus = Vector3.new(center.X, position.Y, center.Z)
        local isAbove = (focus - position).Magnitude < 1
        root.CFrame = isAbove and CFrame.new(position) or CFrame.lookAt(position, focus)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    function Modules.Bosses:Enter(boss)
        self:Locate(boss)
        local hasEntered = false
        waitUntil(ARENA.LoadSeconds, function()
            if not self:IsThere(boss) then
                return true
            end
            self:Locate(boss)
            if self.Method == "Fly" then
                hasEntered = self:HitboxOf(boss) ~= nil
            else
                hasEntered = self:IsInArena(boss) or self:PlaceInArena(boss)
            end
            if not hasEntered then
                self:Float(boss.Center + Vector3.yAxis * ARENA.EntryHeight, boss.Center)
            end
            return hasEntered
        end)
        return hasEntered
    end

    function Modules.Bosses:ReadAttack(boss)
        local model = boss.Model
        local impact = model:GetAttribute("BossAttackImpactTime")
        local frame = model:GetAttribute("BossAttackCFrame")
        local kind = model:GetAttribute("BossAttackKind")
        if not impact or not frame then
            return nil
        end
        local remaining = impact - workspace:GetServerTimeNow()
        if remaining < -DODGE.Linger then
            return nil
        end
        return {
            Sequence = model:GetAttribute("BossAttackSequence"),
            Frame = frame,
            Remaining = remaining,
            Radius = kind == "Stomp" and boss.Tier.StompRadius + DODGE.Margin,
            Side = boss.Tier.PunchWidth / 2 + DODGE.Margin,
            Length = boss.Tier.PunchLength + DODGE.Margin,
        }
    end

    function Modules.Bosses:IsHit(attack, position)
        local offset = attack.Frame:PointToObjectSpace(position)
        if attack.Radius then
            return Vector2.new(offset.X, offset.Z).Magnitude < attack.Radius
        end
        return math.abs(offset.X) < attack.Side and offset.Z < DODGE.Margin and offset.Z > -attack.Length
    end

    function Modules.Bosses:Exits(attack, center, reach)
        local spots = {}
        local own = attack.Frame:PointToObjectSpace(Modules.Character.Root.Position)
        local function add(x, z)
            table.insert(spots, attack.Frame:PointToWorldSpace(Vector3.new(x, 0, z)))
        end
        if attack.Radius then
            local offset = Vector2.new(own.X, own.Z)
            local direction = offset.Magnitude > 1 and offset.Unit or Vector2.yAxis
            add(direction.X * (attack.Radius + 1), direction.Y * (attack.Radius + 1))
        else
            add(attack.Side + 1, own.Z)
            add(-attack.Side - 1, own.Z)
            add(own.X, DODGE.Margin + 1)
        end
        local rings = {
            reach * 0.5,
            reach * DODGE.Share,
        }
        if attack.Radius then
            table.insert(rings, attack.Radius + 4)
        end
        for _, radius in rings do
            for index = 1, DODGE.Angles do
                local angle = index / DODGE.Angles * math.pi * 2
                table.insert(spots, center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius)
            end
        end
        return spots
    end

    function Modules.Bosses:FindExit(boss, attack, center)
        local reach = boss.Tier.MaxHitDistance
        local speed = math.max(Modules.Character.Humanoid.WalkSpeed, 1)
        local options = {}
        for _, spot in self:Exits(attack, center, reach) do
            if not self:IsHit(attack, spot) then
                local distance = self:DistanceTo(spot)
                local score = distance
                if distance / speed > attack.Remaining then
                    score += DODGE.LatePenalty
                end
                if ((spot - center) * WALK.Flat).Magnitude > reach then
                    score += DODGE.DistancePenalty
                end
                if ((spot - boss.Center) * WALK.Flat).Magnitude > boss.Radius then
                    score += DODGE.DistancePenalty
                end
                table.insert(options, {
                    Spot = spot,
                    Score = score,
                })
            end
        end
        table.sort(options, function(first, second)
            return first.Score < second.Score
        end)
        local blocked
        for _, option in options do
            if blocked and option.Score >= DODGE.LatePenalty then
                break
            end
            if self:Ground(option.Spot, self:Feet()) then
                if self:IsClear(boss, option.Spot) then
                    return option.Spot
                end
                blocked = blocked or option.Spot
            end
        end
        return blocked
    end

    function Modules.Bosses:DodgeSpot(boss, center)
        local attack = self:ReadAttack(boss)
        if not attack then
            return nil, false
        end
        local isHit = self:IsHit(attack, Modules.Character.Root.Position)
        if self.AttackSequence ~= attack.Sequence then
            self.AttackSequence = attack.Sequence
            self.IsLeaving = false
            self.Exit = isHit and self:FindExit(boss, attack, center)
        elseif isHit and not self.Exit then
            self.Exit = self:FindExit(boss, attack, center)
        end
        if not isHit then
            return nil, true
        end
        local distance = self.Exit and self:DistanceTo(self.Exit) or 0
        local isTime = attack.Remaining < distance / math.max(Modules.Character.Humanoid.WalkSpeed, 1) + DODGE.Lead
        if isTime and not self.IsLeaving then
            self.IsLeaving = true
            self.Exit = self:FindExit(boss, attack, center)
        end
        return isTime and self.Exit or nil, false
    end

    function Modules.Bosses:Detour(boss, center, wanted)
        if self.DetourSpot and os.clock() < self.DetourUntil then
            return self.DetourSpot
        end
        local best, bestDistance
        for index = 1, DODGE.Angles do
            local angle = index / DODGE.Angles * math.pi * 2
            local spot = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * wanted
            local distance = self:DistanceTo(spot)
            local isInside = ((spot - boss.Center) * WALK.Flat).Magnitude <= boss.Radius
            local isCloser = isInside and (not best or distance < bestDistance)
            if isCloser and self:Ground(spot, self:Feet()) and self:IsClear(boss, spot) then
                best = spot
                bestDistance = distance
            end
        end
        self.DetourSpot = best
        self.DetourUntil = os.clock() + WALK.DetourSeconds
        return best
    end

    function Modules.Bosses:FightSpot(boss, center)
        local wanted = boss.Tier.MaxHitDistance * DODGE.ReachShare
        local offset = (Modules.Character.Root.Position - center) * WALK.Flat
        if math.abs(offset.Magnitude - wanted) <= WALK.Tolerance then
            return nil
        end
        local direction = offset.Magnitude > 1 and offset.Unit or Vector3.xAxis
        local spot = center + direction * wanted
        local inward = (boss.Center - center) * WALK.Flat
        if ((spot - boss.Center) * WALK.Flat).Magnitude > boss.Radius and inward.Magnitude > 1 then
            spot = center + inward.Unit * wanted
        end
        if self:IsClear(boss, spot) then
            return spot
        end
        return self:Detour(boss, center, wanted) or spot
    end

    function Modules.Bosses:Walk(spot)
        local root = Modules.Character.Root
        self.IsWalking = true
        Modules.Character.Humanoid:MoveTo(Vector3.new(spot.X, root.Position.Y, spot.Z))
        if not self.StuckPosition or (root.Position - self.StuckPosition).Magnitude > WALK.StuckDistance then
            self.StuckPosition = root.Position
            self.StuckSince = os.clock()
            self.StuckCount = 0
        elseif os.clock() - self.StuckSince > WALK.StuckSeconds then
            self.StuckSince = os.clock()
            self.StuckCount += 1
            Modules.Character.Humanoid.Jump = true
        end
    end

    function Modules.Bosses:Stand(center)
        self.StuckPosition = nil
        self.StuckCount = 0
        if not self.IsWalking then
            return
        end
        self.IsWalking = false
        if not Modules.Character:IsAlive() then
            return
        end
        local position = Modules.Character.Root.Position
        Modules.Character.Humanoid:MoveTo(position)
        if center and self:DistanceTo(center) > 1 then
            Modules.Character.Root.CFrame = CFrame.lookAt(position, Vector3.new(center.X, position.Y, center.Z))
        end
    end

    function Modules.Bosses:IsFightable(boss)
        return Modules.Character:IsAlive()
            and boss.Model:IsDescendantOf(workspace)
            and boss.Health() > 0
            and Modules.Machines:IsInMap(boss.Map)
    end

    function Modules.Bosses:IsStrongEnough(boss)
        local config = Game.Bosses
        if boss.Info or not config.GetBossDamage or not config.BOSS_DAMAGE_STRENGTH_CAP then
            return true
        end
        local damage = config.GetBossDamage(PlayerData.Leaderstats.Strength.Value, boss.MaxHealth)
        local best = config.GetBossDamage(config.BOSS_DAMAGE_STRENGTH_CAP, boss.MaxHealth)
        return damage >= best * READY.DamageShare, damage
    end

    function Modules.Bosses:Grow(boss)
        if self:IsStrongEnough(boss) then
            return
        end
        self.GrowUntil[boss.Model] = self.GrowUntil[boss.Model] or os.clock() + READY.GrowSeconds
        local startStrength = PlayerData.Leaderstats.Strength.Value
        local lastDamage, improvedAt
        local function isWeak()
            local isStrong, damage = self:IsStrongEnough(boss)
            local hasStarted = PlayerData.Leaderstats.Strength.Value ~= startStrength
            if damage ~= lastDamage or not hasStarted then
                lastDamage = damage
                improvedAt = os.clock()
            elseif os.clock() - improvedAt > READY.StallSeconds then
                self.GrowUntil[boss.Model] = 0
            end
            return os.clock() < self.GrowUntil[boss.Model] and boss.Health() > 0 and not isStrong
        end
        Modules.Combat:RememberTool()
        while isWeak() and Modules.Character:IsAlive() do
            Modules.Farming:Grow(isWeak)
            task.wait(0.1)
        end
        Modules.Farming:RestorePets()
    end

    function Modules.Bosses:NeedsTraining()
        if self.TrainedAt == PlayerData.Leaderstats.Rebirths.Value then
            return false
        end
        if PlayerData.Leaderstats.Strength.Value < READY.Strength or LocalPlayer.Durability.Value == 0 then
            return true
        end
        return self.GrowsBody and Modules.Character.Humanoid.WalkSpeed < READY.Speed
    end

    function Modules.Bosses:Train()
        Modules.Machines:Leave()
        for _ = 1, READY.Attempts do
            if not Modules.Character:IsAlive() or not self:NeedsTraining() then
                break
            end
            local tool = PlayerData.Leaderstats.Strength.Value < READY.Strength and "Weight" or "Pushups"
            if not Modules.Training:HoldTool(tool) then
                break
            end
            local deadline = os.clock() + READY.Seconds
            Modules.Reps:Steady(function()
                return os.clock() < deadline
            end)
            Modules.Training:DropTools()
            task.wait(RETURN.SettleSeconds)
        end
        if Modules.Character:IsAlive() and PlayerData.Leaderstats.Strength.Value > 0 then
            self.TrainedAt = PlayerData.Leaderstats.Rebirths.Value
        end
    end

    function Modules.Bosses:Prepare(boss)
        if boss.Info then
            return
        end
        if self.GrowsBody then
            Modules.Body:Set(Game.Bosses.ARENA_PLAYER_SIZE_CAP, Game.Bosses.ARENA_PLAYER_SPEED_CAP)
        end
        if not Modules.Character:IsAlive() then
            return
        end
        if self:NeedsTraining() then
            self:Train()
        end
        local pets = self.UseBestPets and Modules.Pets:ForPerk("Boss") or {}
        if #pets > 0 then
            Modules.Farming:SwapPets(pets)
        end
    end

    function Modules.Bosses:FindHitbox(boss)
        self:Grow(boss)
        Modules.Machines:Leave()
        Modules.Combat:RememberTool()
        if not self:Travel(boss.Map) then
            return nil
        end
        self:Prepare(boss)
        local hitbox
        if self:IsThere(boss) and self:Enter(boss) then
            waitUntil(ARENA.LoadSeconds, function()
                hitbox = self:HitboxOf(boss)
                return hitbox ~= nil or not self:IsThere(boss)
            end)
        end
        if hitbox then
            self.Started = boss
            self.EntryMisses = 0
            self.Refused[boss.Model] = nil
        elseif self:IsThere(boss) then
            self.EntryMisses = self:IsStarted(boss) and self.EntryMisses + 1 or ARENA.EntryAttempts
            if self.EntryMisses >= ARENA.EntryAttempts then
                self:Refuse(self.Refused, boss.Model)
                Modules.Errors:Report("Auto Boss", `Could not reach {boss.Title}`)
            else
                task.wait(1)
            end
        end
        return hitbox
    end

    function Modules.Bosses:ShouldContinue(boss)
        if self.OpensChests and #self:Chests() > 0 then
            return false
        end
        local wanted = self:Pick()
        if not wanted or wanted.Model ~= boss.Model then
            return false
        end
        if self.Method == "Fly" then
            return true
        end
        if self.StuckCount >= WALK.StuckLimit or not self:IsNearFight(boss) then
            self.StuckCount = 0
            return self:PlaceInArena(boss)
        end
        return true
    end

    function Modules.Bosses:WalkAround(boss, center)
        local exit, isSafe = self:DodgeSpot(boss, center)
        local spot = exit or not isSafe and self:FightSpot(boss, center)
        if spot then
            self:Walk(spot)
        else
            self:Stand(center)
        end
    end

    function Modules.Bosses:FlySpot(boss, center)
        local tier = boss.Tier
        local own = Modules.Character.Root.Size.Y / 2
        local safe = boss.Center.Y + math.max(tier.PunchHeight, tier.StompHeight) + own + FLY.Clearance
        local reach = math.sqrt(math.max((tier.MaxHitDistance * FLY.ReachShare) ^ 2 - FLY.Orbit ^ 2, 0))
        local angle = os.clock() * FLY.Turn
        local spot = Vector3.new(
            center.X + math.cos(angle) * FLY.Orbit,
            math.min(safe, center.Y + reach),
            center.Z + math.sin(angle) * FLY.Orbit
        )
        local attack = self.Hurts[boss.Title] and self:ReadAttack(boss)
        if attack and attack.Remaining < FLY.Lead and self:IsHit(attack, spot) then
            return spot + Vector3.yAxis * FLY.Rise, true
        end
        return spot, false
    end

    function Modules.Bosses:Fly(boss, center, step)
        local position = Modules.Character.Root.Position
        local spot, isEscaping = self:FlySpot(boss, center)
        local way = spot - position
        local stride = FLY.Speed * step
        if not isEscaping and way.Magnitude > stride and way.Magnitude < FLY.Jump then
            spot = position + way.Unit * stride
        end
        self:Float(spot, center)
    end

    function Modules.Bosses:StartFlying(boss, hitbox)
        self.FlyScope:Clean()
        self.FlyScope:Connect(Services.RunService.Heartbeat, function(step)
            if self.Method ~= "Fly" or not hitbox.Parent or not Modules.Character:IsAlive() then
                return
            end
            local moved = Modules.Training.MovedPart
            local center = moved and moved.Part == hitbox and moved.CFrame.Position or hitbox.Position
            self:Fly(boss, center, step)
        end)
    end

    function Modules.Bosses:WatchHealth(boss)
        local humanoid = Modules.Character.Humanoid
        local health = humanoid and humanoid.Health or 0
        local lost = (self.OwnHealth or health) - health
        self.OwnHealth = health
        if self.Method == "Fly" and humanoid and lost > humanoid.MaxHealth * FLY.HurtShare and self:WasAttacked(boss) then
            self.Hurts[boss.Title] = true
        end
    end

    function Modules.Bosses:WatchDamage(boss, hitbox)
        local health = boss.Health()
        local hasHit = self.HitAt > (self.CheckedHitAt or 0) or not self.SeesHits and health < (self.SeenHealth or health)
        self.CheckedHitAt = os.clock()
        self.SeenHealth = health
        if hasHit then
            self.IdleSeconds = 0
            self.Recoveries = 0
            return true
        end
        local distance = (hitbox.Position - Modules.Character.Root.Position).Magnitude
        if distance <= boss.Tier.MaxHitDistance and not boss.Model:GetAttribute("BossEmerging") then
            self.IdleSeconds += 1
        end
        if self.IdleSeconds < STUCK.Seconds then
            return true
        end
        self.IdleSeconds = 0
        return self:Recover(boss)
    end

    function Modules.Bosses:ResetTouch()
        if self.ForcedTouchFor then
            self.ForcedTouchFor = nil
            Modules.Training.FiresTouch = nil
        end
    end

    function Modules.Bosses:WasAttacked(boss)
        local impact = boss.Model:GetAttribute("BossAttackImpactTime")
        local passed = impact and workspace:GetServerTimeNow() - impact
        return passed ~= nil and math.abs(passed) <= FLY.HurtSeconds
    end

    function Modules.Bosses:Recover(boss)
        self.Recoveries += 1
        Modules.Errors:Report("Auto Boss", `No damage on {boss.Title}, starting again`)
        Modules.Training:DropTools()
        Modules.Training.Animator = nil
        if self.Recoveries % 2 == 1 then
            Modules.Training.FiresTouch = nil
            return true
        end
        if self.Recoveries == 2 or self.Respawned[boss.Model] then
            self.ForcedTouchFor = boss.Model
            Modules.Training.FiresTouch = false
            return true
        end
        self.Respawned[boss.Model] = true
        Modules.Training.FiresTouch = nil
        Modules.Character.Humanoid.Health = 0
        Modules.Character:WaitForLife(STUCK.RespawnSeconds)
        return false
    end

    function Modules.Bosses:SetEnabled(enabled)
        if enabled then
            table.clear(self.Refused)
            table.clear(self.RefusedMaps)
            table.clear(self.SkippedChests)
            self.IdleSeconds = 0
            self.Recoveries = 0
            Modules.Training.FiresTouch = nil
            Modules.Training.Animator = nil
        end
        Modules.Control:SetEnabled(self.Job, enabled)
    end

    function Modules.Bosses:WatchHits()
        local event = Events:FindFirstChild("guiDamageEvent")
        if not event then
            return
        end
        Root:Connect(event.OnClientEvent, function(kind)
            if kind == "bossDamageShow" then
                self.HitAt = os.clock()
                self.SeesHits = true
            end
        end)
    end

    Modules.Bosses:WatchHits()

    function Modules.Bosses:Fight(boss)
        local hitbox = self:FindHitbox(boss)
        if not hitbox then
            return
        end
        self.AttackSequence = nil
        self.StuckCount = 0
        self.OwnHealth = nil
        self.SeenHealth = nil
        local punchAt = 0
        local checkAt = os.clock() + 1
        if self.ForcedTouchFor and self.ForcedTouchFor ~= boss.Model then
            self:ResetTouch()
        end
        self:StartFlying(boss, hitbox)
        while self:IsFightable(boss) and hitbox.Parent do
            local now = os.clock()
            if now >= checkAt then
                checkAt = now + 1
                self:Locate(boss)
                if not self:WatchDamage(boss, hitbox) or not self:ShouldContinue(boss) then
                    break
                end
            end
            self:WatchHealth(boss)
            if self.Method ~= "Fly" then
                self:WalkAround(boss, hitbox.Position)
            end
            if now >= punchAt then
                punchAt = now + PUNCH.Resend
                Modules.Training:Punch(hitbox)
                Modules.Errors:Guard("Punch Animation", Modules.Training.AnimatePunch, Modules.Training)
            end
            Services.RunService.Heartbeat:Wait()
        end
        self.FlyScope:Clean()
        self:WatchHealth(boss)
        self:Stand()
        if self.Method == "Fly" and Modules.Character:IsAlive() and Modules.Machines:IsInMap(boss.Map) then
            self:PlaceInArena(boss)
        end
        if boss.Health() <= 0 and Modules.Character:IsAlive() then
            self:AwaitChest()
        end
    end

    function Modules.Bosses:AwaitChest()
        if not self.OpensChests then
            return
        end
        self.ChestUntil = os.clock() + CHEST.WaitSeconds
        waitUntil(CHEST.WaitSeconds, function()
            return #self:Chests() > 0 or not Modules.Character:IsAlive()
        end)
        self.ChestUntil = nil
    end

    function Modules.Bosses:Chests()
        local chests = {}
        local function add(map, chest, prompt, attribute, find)
            local isSkipped = os.clock() < (self.SkippedChests[attribute] or 0)
            local isReady = chest and not isSkipped and self:CanEnter(map)
            if isReady and LocalPlayer:GetAttribute(attribute) == true then
                table.insert(chests, {
                    Model = chest,
                    Map = map,
                    Prompt = prompt,
                    Attribute = attribute,
                    Find = find,
                })
            end
        end
        local event = Game.Bosses
        if event and LocalPlayer:GetAttribute(event.CHEST_PENDING_ATTRIBUTE) then
            add(PLACES.MainWorld, self:FindTagged(event.CHEST_TAG), event.CHEST_PROMPT_NAME, event.CHEST_ELIGIBLE_ATTRIBUTE)
        end
        local alien = Game.AlienBosses
        if alien and alien.ENABLED then
            add(alien.GYM_NAME, self:FindTagged(alien.CHEST_TAG), alien.PROMPT_NAME, alien.CHEST_ELIGIBLE_ATTRIBUTE)
        end
        local christmas = Game.ChristmasBosses
        for _, info in christmas and christmas.ENABLED and christmas.BOSSES or {} do
            local attribute = christmas.EligibleAttribute(info.Id)
            if LocalPlayer:GetAttribute(attribute) then
                local function find()
                    return self:FindTagged(christmas.CHEST_SPOT_TAG, info.Id)
                end
                local chest = find() or self:FindTagged(christmas.CHEST_ART_TAG, info.Id)
                add(PLACES.ChristmasMap, chest, christmas.PROMPT_NAME, attribute, find)
            end
        end
        return chests
    end

    function Modules.Bosses:FindPrompt(chest)
        local prompt = chest.Model:FindFirstChild(chest.Prompt, true)
        return prompt and prompt.Enabled and prompt
    end

    function Modules.Bosses:Approach(position, distance)
        if self:DistanceTo(position) > WALK.Limit then
            local direction = (Modules.Character.Root.Position - position) * WALK.Flat
            local start = position + direction.Unit * distance
            local ground = self:Ground(start, position.Y) or self:Ground(position, position.Y)
            return self:PlaceOn(ground or position)
        end
        local arrived = waitUntil(CHEST.WalkSeconds, function()
            if not Modules.Character:IsAlive() then
                return true
            end
            if self:DistanceTo(position) <= distance then
                return true
            end
            self:Walk(position)
            return false
        end)
        self:Stand()
        if not arrived and Modules.Character:IsAlive() then
            self:PlaceOn(self:Ground(position, position.Y) or position)
        end
        return Modules.Character:IsAlive()
    end

    function Modules.Bosses:Collect(chest)
        Modules.Machines:Leave()
        if not self:Travel(chest.Map) then
            return
        end
        local position = chest.Model:GetPivot().Position
        LocalPlayer:RequestStreamAroundAsync(position, ARENA.StreamSeconds)
        local prompt
        waitUntil(CHEST.OpenSeconds, function()
            chest.Model = chest.Find and chest.Find() or chest.Model
            prompt = self:FindPrompt(chest)
            return prompt ~= nil and prompt ~= false
        end)
        position = chest.Model:GetPivot().Position
        if prompt and self:Approach(position, prompt.MaxActivationDistance * CHEST.Share) then
            task.wait(RETURN.SettleSeconds)
            local function hasOpened()
                return LocalPlayer:GetAttribute(chest.Attribute) ~= true
            end
            if pcall(fireproximityprompt, prompt) and waitUntil(CHEST.OpenSeconds, hasOpened) then
                return
            end
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration + 0.1)
            prompt:InputHoldEnd()
            if waitUntil(CHEST.OpenSeconds, hasOpened) then
                return
            end
        end
        if Modules.Character:IsAlive() then
            self.SkippedChests[chest.Attribute] = os.clock() + CHEST.Pause
        end
    end

    Modules.Bosses.Job = Modules.Control:Add({
        Name = "Auto Boss",
        Priority = Modules.Control.Priority.Boss,
        Interval = 0,
        ReturnsHome = true,
        Ready = function()
            if Modules.Brawl:IsInside(Modules.Character.Model) then
                return false
            end
            if os.clock() < (Modules.Bosses.ChestUntil or 0) then
                return true
            end
            return Modules.Bosses.OpensChests and #Modules.Bosses:Chests() > 0 or Modules.Bosses:Pick() ~= nil
        end,
        Run = function()
            local chest = Modules.Bosses.OpensChests and Modules.Bosses:Chests()[1]
            if chest then
                Modules.Bosses.Target = nil
                Modules.Bosses:Collect(chest)
                return
            end
            local boss = Modules.Bosses:Pick()
            if boss then
                Modules.Bosses.Target = boss
                Modules.Bosses:HoldRebirths(boss)
                Modules.Bosses:Fight(boss)
            end
            Modules.Bosses.Target = nil
        end,
        Stop = function()
            Modules.Bosses.FlyScope:Clean()
            Modules.Bosses:ResetTouch()
            Modules.Bosses.Target = nil
            Modules.Bosses.ChestUntil = nil
            Modules.Bosses:Stand()
            Modules.Farming:RestorePets()
            Modules.Combat:RestoreTool()
        end,
    })

    function Modules.Bosses.PickGym()
        return Modules.Machines:Best(PLACES.ChristmasGym, PLACES.AnyExercise)
    end

    Modules.Bosses.PowerJob = Modules.Control:Add({
        Name = "Christmas Power",
        Priority = Modules.Control.Priority.Training - 0.2,
        Interval = 0,
        Ready = function()
            return Modules.Bosses:NextGoal() ~= nil and Modules.Training:IsPossible("Christmas Power", Modules.Bosses.PickGym)
        end,
        Run = function()
            local pets = Modules.Bosses.UseBestPets and Modules.Pets:ForPerk("Christmas") or {}
            if #pets > 0 then
                Modules.Farming:SwapPets(pets)
            end
            local entry = Modules.Machines:Board(PLACES.ChristmasGym, PLACES.AnyExercise)
            if entry then
                Modules.Reps:Steady(Modules.Training:OnMachine(entry, TRAINING.BoardSeconds))
            end
        end,
        Stop = function()
            Modules.Farming:RestorePets()
        end,
    })

    function Modules.Bosses:AnnounceSpawn()
        local config = Game.Bosses
        if not workspace:GetAttribute(config.ATTR_ACTIVE) then
            return
        end
        local sequence = workspace:GetAttribute(config.ATTR_SPAWN_SEQUENCE)
        local tier = config.RARITIES[workspace:GetAttribute(config.ATTR_RARITY)]
        if self.AnnouncedSpawn == sequence or not tier then
            return
        end
        self.AnnouncedSpawn = sequence
        local health = workspace:GetAttribute(config.ATTR_MAX_HEALTH) or tier.MaxHealth
        Modules.Webhook:Send("Boss Spawned", `{tier.DisplayName} is here`, `It has {Modules.Format.Short(health)} health.`, tier.Color)
    end

    function Modules.Bosses:AnnounceResult()
        local config = Game.Bosses
        local tier = config.RARITIES[workspace:GetAttribute(config.ATTR_RESULT_RARITY)]
        if tier and workspace:GetAttribute(config.ATTR_RESULT_KIND) == config.BOSS_RESULT_SURVIVED then
            Modules.Webhook:Send("Boss Despawned", `{tier.DisplayName} left`, "Nobody beat it in time.", tier.Color)
        end
    end

    function Modules.Bosses:AnnounceRewards(title, color, rewards)
        if #rewards > 0 then
            Modules.Webhook:Send("Chest Rewards", `{title} beaten`, "You got:\n" .. table.concat(rewards, "\n"), color)
        end
    end

    function Modules.Bosses:OnEventChest(chest, rewards)
        local index = typeof(chest) == "Instance" and chest:GetAttribute(Game.Bosses.CHEST_RARITY_ATTRIBUTE)
        local tier = index and Game.Bosses.RARITIES[index]
        if not tier or type(rewards) ~= "table" then
            return
        end
        local lines = {}
        for _, reward in rewards do
            local amount = reward.Amount == 1 and "" or `{Modules.Format.Short(reward.Amount)} `
            table.insert(lines, `{amount}{reward.DisplayName}`)
        end
        self:AnnounceRewards(tier.DisplayName, tier.Color, lines)
    end

    function Modules.Bosses:OnChristmasChest(id, rewards)
        local info = Game.ChristmasBosses.FindBoss(id)
        if not info then
            return
        end
        local lines = {}
        for _, reward in type(rewards) == "table" and rewards or {} do
            table.insert(lines, tostring(reward))
        end
        self:AnnounceRewards(info.DisplayName, info.Color, lines)
    end

    function Modules.Bosses:OnAlienChest(reward, tokens)
        local info = Game.AlienBosses.BOSSES[1]
        local lines = {}
        if type(tokens) == "number" and tokens > 0 then
            table.insert(lines, `{Modules.Format.Short(tokens)} Alien Tokens`)
        end
        if type(reward) == "string" and reward ~= "" then
            table.insert(lines, reward)
        end
        self:AnnounceRewards(info.DisplayName, info.Color, lines)
    end

    function Modules.Bosses:Listen()
        local function onChest(config, callback)
            local event = config and Events:FindFirstChild(config.CHEST_OPENED_EVENT_NAME)
            if event then
                Root:Connect(event.OnClientEvent, callback)
            end
        end
        onChest(Game.Bosses, function(chest, rewards)
            self:OnEventChest(chest, rewards)
        end)
        onChest(Game.ChristmasBosses, function(id, _, rewards)
            self:OnChristmasChest(id, rewards)
        end)
        onChest(Game.AlienBosses, function(_, reward, _, _, tokens)
            self:OnAlienChest(reward, tokens)
        end)
        if not Game.Bosses then
            return
        end
        self.AnnouncedSpawn = workspace:GetAttribute(Game.Bosses.ATTR_SPAWN_SEQUENCE)
        for _, attribute in {Game.Bosses.ATTR_SPAWN_SEQUENCE, Game.Bosses.ATTR_ACTIVE, Game.Bosses.ATTR_RARITY} do
            Root:Connect(workspace:GetAttributeChangedSignal(attribute), function()
                self:AnnounceSpawn()
            end)
        end
        Root:Connect(workspace:GetAttributeChangedSignal(Game.Bosses.ATTR_RESULT_SEQUENCE), function()
            task.defer(self.AnnounceResult, self)
        end)
    end

    Modules.Bosses.Selected = {}
    for _, title in Modules.Bosses:Titles() do
        Modules.Bosses.Selected[title] = true
    end
    Modules.Bosses:Listen()
end

local BUY_INTERVAL = 1

Modules.Shop.UpgradeScope = Scope.new(Root)
Modules.Shop.UltimateScope = Scope.new(Root)
Modules.Shop.Upgrades = {}
Modules.Shop.Ultimates = {}
Modules.Shop.Reserve = 0

function Modules.Shop:CanPay(cost)
    return cost > 0 and cost < math.huge and PlayerData.Leaderstats.Rebirths.Value - cost >= self.Reserve
end

function Modules.Shop:UpgradeNames()
    local names = {}
    for _, id in Game.Upgrades and Game.Upgrades.ORDER or {} do
        table.insert(names, Game.Upgrades.UPGRADES[id].Name)
    end
    return names
end

function Modules.Shop:BuyUpgrades()
    if PlayerData.CurrentMap.Value ~= Game.Upgrades.GYM_NAME then
        return
    end
    for _, id in Game.Upgrades.ORDER do
        local upgrade = Game.Upgrades.UPGRADES[id]
        local cost = Game.Upgrades.Cost(id, Game.Upgrades.LevelFromPlayer(LocalPlayer, id))
        if table.find(self.Upgrades, upgrade.Name) and self:CanPay(cost) then
            Game:Remote("RF", Game.Upgrades.REMOTE):InvokeServer(id)
        end
    end
end

function Modules.Shop:UltimateNames()
    local names = {}
    for _, ultimate in Folders.Ultimates:GetChildren() do
        table.insert(names, ultimate.Name)
    end
    table.sort(names)
    return names
end

function Modules.Shop:BuyUltimates()
    for _, name in self.Ultimates do
        local ultimate = Folders.Ultimates:FindFirstChild(name)
        if ultimate then
            local level = Game:Read("ultimatesFolder", name) or 0
            local limit = ultimate:FindFirstChild("maxUpgrades")
            local isOpen = not limit or level < limit.Value
            if isOpen and self:CanPay(Game.Functions.calculateUltimateRebirthCost(ultimate, level)) then
                Remotes.Ultimates:InvokeServer("upgradeUltimate", name)
            end
        end
    end
end

function Modules.Shop:SetUpgrades(enabled)
    self.UpgradeScope:Clean()
    if enabled then
        self.UpgradeScope:Loop("Zero Degrees Upgrades", BUY_INTERVAL, function()
            self:BuyUpgrades()
        end)
    end
end

function Modules.Shop:SetUltimates(enabled)
    self.UltimateScope:Clean()
    if enabled then
        self.UltimateScope:Loop("Ultimates", BUY_INTERVAL, function()
            self:BuyUltimates()
        end)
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

local QUESTS = {
    RefreshSeconds = 1,
    RetrySeconds = 5,
    ClanSeconds = 60,
    ClanPause = 0.3,
    IndustrialSeconds = 86400,
}

Modules.Quests.Kinds = {
    {
        Title = "Daily",
        Folder = "Daily Quests",
    },
    {
        Title = "Weekly",
        Folder = "Weekly Quests",
    },
    {
        Title = "Story",
        Folder = "Story Quests",
    },
    {
        Title = "Industrial",
        Folder = "Industrial Daily",
    },
    {
        Title = "Enchant",
        Folder = "Enchant Quests",
    },
    {
        Title = "Clan",
    },
}
Modules.Quests.Selected = {}
Modules.Quests.Open = {}
Modules.Quests.List = {}
Modules.Quests.AskedAt = setmetatable({}, {__mode = "k"})
Modules.Quests.Collects = false
Modules.Quests.AllowsKills = false
Modules.Quests.AllowsRebirths = false
Modules.Quests.NextClanCheck = 0

for _, kind in Modules.Quests.Kinds do
    Modules.Quests.Selected[kind.Title] = true
end

local function trainStrength(isOpen)
    Modules.Farming:Grow(isOpen)
end

local function canTrainStrength(needsMachine)
    local strengthJob = Modules.Farming.StrengthJob
    local isEnabled = strengthJob.Enabled or Modules.Farming.RebirthJob.Enabled
    local isFarming = isEnabled and not (needsMachine and Modules.Farming:UsesTool())
    if isFarming or Modules.Control:IsReady(Modules.Training.MachineJob) then
        return false
    end
    return Modules.Training:IsPossible("Quest Strength", function()
        return Modules.Machines:Best(Modules.Farming:PickStation())
    end)
end

Modules.Quests.Tasks = {
    {
        Type = "Agility",
        CanRun = function()
            return Modules.Training:IsPossible("Quest Agility", Modules.Training.PickTreadmill)
        end,
        Run = function()
            Modules.Machines:Leave()
            Modules.Training.TreadmillJob.Run()
        end,
    },
    {
        Type = "Durability",
        CanRun = function()
            return Modules.Training:IsPossible("Quest Durability", Modules.Training.PickRock)
        end,
        Run = function()
            Modules.Training.RockJob.Run()
        end,
    },
    {
        Type = "Strength",
        CanRun = canTrainStrength,
        Run = trainStrength,
    },
    {
        Type = "Reps",
        CanRun = canTrainStrength,
        Run = trainStrength,
    },
    {
        Type = "Machine Reps",
        CanRun = function()
            return canTrainStrength(true)
        end,
        Run = trainStrength,
    },
    {
        Type = "Rebirths",
        CanRun = function()
            if not Modules.Quests.AllowsRebirths or Modules.Farming.BlocksRebirths or Modules.Farming.RebirthJob.Enabled then
                return false
            end
            return not Modules.Farming:PassesTarget(1)
        end,
        Run = function(isOpen)
            Modules.Farming:Grow(function()
                return isOpen() and not Modules.Farming:HasEnoughStrength()
            end)
            if isOpen() and Modules.Farming:HasEnoughStrength() then
                Modules.Farming:Rebirth()
            end
        end,
    },
}

function Modules.Quests:Describe(kind, quest)
    local entry = {
        Kind = kind.Title,
        Title = kind.Title == "Story" and quest.Parent.Name or quest.Name,
        Quest = quest,
        IsDone = Game.Functions.checkForCompleteQuest(quest),
        Goals = {},
    }
    for _, goal in quest.requirements:GetChildren() do
        local progress = goal:FindFirstChild("progress")
        if progress then
            table.insert(entry.Goals, {
                Type = goal.Name,
                Amount = goal,
                Progress = progress,
            })
        end
    end
    return entry
end

function Modules.Quests:Refresh()
    self.List = {}
    self.Open = {}
    for _, kind in self.Kinds do
        local folder = kind.Folder and PlayerData.Quests:FindFirstChild(kind.Folder)
        for _, instance in folder and folder:GetDescendants() or {} do
            if instance.Name == "requirements" then
                table.insert(self.List, self:Describe(kind, instance.Parent))
            end
        end
    end
    for _, entry in self.List do
        for _, goal in self.Selected[entry.Kind] and entry.Goals or {} do
            if self:IsOpen(goal) then
                self.Open[goal.Type] = self.Open[goal.Type] or {}
                table.insert(self.Open[goal.Type], {
                    Entry = entry,
                    Goal = goal,
                })
            end
        end
    end
end

function Modules.Quests:IsOpen(goal)
    return goal.Progress:IsDescendantOf(PlayerData.Quests) and goal.Progress.Value < goal.Amount.Value
end

function Modules.Quests:FindOpen(...)
    for _, name in {...} do
        for _, open in self.Open[name] or {} do
            if self:IsOpen(open.Goal) then
                return open
            end
        end
    end
    return nil
end

function Modules.Quests:WantsKills()
    return self.Job.Enabled and self.AllowsKills and self:FindOpen("Kills", "Player KOs") ~= nil
end

function Modules.Quests:WantsBrawl()
    if not self.Job.Enabled or not self.AllowsKills then
        return false
    end
    return Modules.Brawl:IsInside(Modules.Character.Model) or self:FindOpen("Brawls", "Brawls Joined") ~= nil
end

function Modules.Quests:WantsBoss()
    if not self.Job.Enabled then
        return false
    end
    if self:FindOpen("Bosses Defeated") or os.clock() < (Modules.Bosses.ChestUntil or 0) then
        return true
    end
    return Modules.Bosses.OpensChests and #Modules.Bosses:Chests() > 0
end

function Modules.Quests:PickTask()
    for _, work in self.Tasks do
        local open = self:FindOpen(work.Type)
        if open and work.CanRun() then
            return work, open
        end
    end
    return nil
end

function Modules.Quests:Ask(quest, ...)
    if os.clock() - (self.AskedAt[quest] or -math.huge) < QUESTS.RetrySeconds then
        return
    end
    self.AskedAt[quest] = os.clock()
    Remotes.Quests:FireServer(...)
end

function Modules.Quests:Collect()
    for _, entry in self.List do
        if self.Selected[entry.Kind] and entry.IsDone then
            self:Ask(entry.Quest, "collectQuest", entry.Quest)
        end
    end
end

function Modules.Quests:AcceptStory()
    local rebirths = PlayerData.Leaderstats.Rebirths.Value
    for _, character in Folders.QuestCharacters:GetChildren() do
        local link = character:FindFirstChild("questLink")
        local line = link and link.Value
        local needed = line and line:FindFirstChild("Rebirths")
        local isLocked = not line or line:GetAttribute("InactiveQuest") or line:GetAttribute("Season")
        if not isLocked and (not needed or rebirths >= needed.Value) then
            local quest, isFinished, isActive = Game.Functions.getNextQuestInOrder(LocalPlayer, line)
            if quest and not isFinished and not isActive then
                self:Ask(quest, "createNewStoryQuest", quest)
            end
        end
    end
end

function Modules.Quests:AcceptIndustrial()
    local line = Folders.Quests["Story Quests"]:FindFirstChild("Industrial Gains")
    local days = Folders.Quests:FindFirstChild("Industrial Daily")
    local active = PlayerData.Quests:FindFirstChild("Industrial Daily")
    if not line or not days or active and #active:GetChildren() > 0 then
        return
    end
    local _, isFinished = Game.Functions.getNextQuestInOrder(LocalPlayer, line)
    local lastTime = Game:Read("quests", "industrialDailyQuestTime") or 0
    if not isFinished or os.time() - lastTime < QUESTS.IndustrialSeconds then
        return
    end
    local day = days:FindFirstChild(os.date("!%A"))
    local quest = day and day:GetChildren()[1]
    if quest then
        self:Ask(quest, "createNewIndustrialDaily", quest)
    end
end

function Modules.Quests:Accept()
    if self.Selected.Story then
        self:AcceptStory()
    end
    if self.Selected.Industrial then
        self:AcceptIndustrial()
    end
end

function Modules.Quests:CollectClan()
    if not Remotes.ClanQuests or os.clock() < self.NextClanCheck then
        return
    end
    self.NextClanCheck = os.clock() + QUESTS.ClanSeconds
    local answer = Remotes.ClanQuests:InvokeServer("GetQuests", {})
    if type(answer) ~= "table" or not answer.Ok or not answer.Listing then
        return
    end
    for index, slot in answer.Listing.Slots do
        if not slot.Claimed and slot.Progress >= slot.Target then
            Remotes.ClanQuests:InvokeServer("Claim", {
                SlotIndex = index,
            })
            task.wait(QUESTS.ClanPause)
        end
    end
end

function Modules.Quests:Step()
    self:Refresh()
    if self.Job.Enabled then
        self:Accept()
    end
    if self.Job.Enabled or self.Collects then
        self:Collect()
        if self.Selected.Clan then
            task.spawn(Modules.Errors.Guard, Modules.Errors, "Clan Quests", self.CollectClan, self)
        end
    end
end

function Modules.Quests:DescribeKind(title)
    local total, done = 0, 0
    for _, entry in self.List do
        if entry.Kind == title then
            total += 1
            done += entry.IsDone and 1 or 0
        end
    end
    return total > 0 and `{done} of {total} done` or "None"
end

function Modules.Quests:DescribeCurrent()
    local _, open = self:PickTask()
    if not open then
        _, open = self:PickChore()
    end
    if not self.Job.Enabled or not open then
        return "None"
    end
    local progress = Modules.Format.Short(open.Goal.Progress.Value)
    return `{open.Entry.Title}: {progress} of {Modules.Format.Short(open.Goal.Amount.Value)} {open.Goal.Type}`
end

Modules.Quests.Job = Modules.Control:Add({
    Name = "Auto Quest",
    Priority = Modules.Control.Priority.Quest,
    Interval = 0,
    ReturnsHome = true,
    Ready = function()
        return not Modules.Brawl:IsInside(Modules.Character.Model) and Modules.Quests:PickTask() ~= nil
    end,
    Run = function()
        local work, open = Modules.Quests:PickTask()
        if work then
            Modules.Combat:RememberTool()
            work.Run(function()
                return Modules.Quests:IsOpen(open.Goal)
            end)
        end
    end,
    Stop = function()
        Modules.Farming:RestorePets()
        Modules.Combat:RestoreTool()
    end,
})
Modules.Combat.KillJob.IsWanted = function()
    return Modules.Quests:WantsKills()
end
Modules.Brawl.Job.IsWanted = function()
    return Modules.Quests:WantsBrawl()
end
if Modules.Bosses.Job then
    Modules.Bosses.Job.IsWanted = function()
        return Modules.Quests:WantsBoss()
    end
end

local CRYSTALS = {
    Amounts = {
        "1x",
        "3x",
        "10x",
    },
    RetrySeconds = 0.3,
    SilentSeconds = 8,
    Reasons = {
        NoCapacity = "No free slot",
        InsufficientCurrency = "Not enough currency",
        GrantFailed = "Could not auto sell",
    },
}

Modules.Crystals.Scope = Scope.new(Root)
Modules.Crystals.Amount = 1
Modules.Crystals.Opened = 0

function Modules.Pets:FreeSlots()
    return Game.Inventory.GetPetsTabFree(LocalPlayer)
end

function Modules.Pets:Copies(name)
    local copies = {}
    for _, folder in {LocalPlayer.petsFolder, LocalPlayer.powerUpsFolder} do
        for _, rarity in folder:GetChildren() do
            for _, item in rarity:GetChildren() do
                if item.Name == name then
                    table.insert(copies, item)
                end
            end
        end
    end
    return copies
end

function Modules.Pets:Balance(currency)
    local value = PlayerData.Leaderstats:FindFirstChild(currency)
        or LocalPlayer:FindFirstChild(currency)
        or LocalPlayer.GymCurrencies:FindFirstChild(currency)
    return value and value.Value
end

function Modules.Crystals:PriceOf(name)
    local entry = Folders.CrystalPrices:FindFirstChild(name)
    if not entry then
        return nil
    end
    return entry.price.Value, entry.priceType.Value
end

function Modules.Crystals:DescribePrice()
    local price, currency = self:PriceOf(self.Selected or "")
    if not price then
        return "None"
    end
    local balance = Modules.Format.Short(Modules.Pets:Balance(currency))
    return `{Modules.Format.Short(price)} {splitWords(currency)} (You have: {balance})`
end

function Modules.Crystals:Names()
    local names = {}
    for _, crystal in Folders.Crystals:GetChildren() do
        local price, currency = self:PriceOf(crystal.Name)
        if price and Modules.Pets:Balance(currency) then
            table.insert(names, crystal.Name)
        end
    end
    table.sort(names)
    return names
end

function Modules.Crystals:Cheapest()
    local best, bestPrice
    for _, name in self:Names() do
        local price, currency = self:PriceOf(name)
        if currency == "Gems" and (not best or price < bestPrice) then
            best = name
            bestPrice = price
        end
    end
    return best
end

function Modules.Crystals:Sellable(name)
    local kinds = {}
    local names = {}
    local crystal = name and Folders.Crystals:FindFirstChild(name)
    for _, item in crystal and crystal:GetChildren() or {} do
        local title = item:GetAttribute("ItemName")
        if title and item:GetAttribute("AutoSellEligible") and not item:GetAttribute("AutoSellProtected") then
            kinds[title] = item:GetAttribute("ItemKind") == "Aura" and "Auras" or "Pets"
            table.insert(names, title)
        end
    end
    table.sort(names)
    return names, kinds
end

function Modules.Crystals:Sold(name)
    local setting = name and Game:Read("crystalAutoSell", name)
    local sold = {}
    if setting and setting.Enabled then
        for _, title in self:Sellable(name) do
            if setting.Pets and setting.Pets[title] or setting.Auras and setting.Auras[title] then
                table.insert(sold, title)
            end
        end
    end
    return sold
end

function Modules.Crystals:SaveSold(name, titles)
    local _, kinds = self:Sellable(name)
    local setting = {
        Enabled = false,
        Pets = {},
        Auras = {},
    }
    for _, title in titles do
        if kinds[title] then
            setting.Enabled = true
            setting[kinds[title]][title] = true
        end
    end
    local answer = Remotes.Crystals:InvokeServer("saveAutoSell", name, setting)
    return type(answer) == "table" and answer.Ok == true
end

function Modules.Crystals:Open(name, amount)
    if amount > 1 and Game.Functions.isBulkCrystalOpenEnabled() then
        local answer = Remotes.Crystals:InvokeServer("openCrystalBulk", name, amount)
        local titles = {}
        local kept = {}
        for _, result in type(answer) == "table" and answer.Results or {} do
            table.insert(titles, result.itemName)
            if not result.autoSold then
                table.insert(kept, result.itemName)
            end
        end
        return titles, type(answer) == "table" and answer.StopReason or nil, kept
    end
    local title, _, _, _, wasSold, _, reason = Remotes.Crystals:InvokeServer("openCrystal", name)
    return {title}, reason, {not wasSold and title or nil}
end

function Modules.Crystals:Hatch()
    if not self.Selected or self.IsSaving then
        return
    end
    local titles, reason = self:Open(self.Selected, self.Amount)
    if #titles > 0 then
        self.Opened += #titles
        self.LastAnswer = os.clock()
    end
    if #titles > 0 or reason then
        self.Reason = CRYSTALS.Reasons[reason]
    elseif os.clock() - self.LastAnswer > CRYSTALS.SilentSeconds then
        self.Reason = "Not available right now"
    end
end

function Modules.Crystals:SetHatching(enabled)
    self.IsHatching = enabled
    self.LastAnswer = os.clock()
    self.Reason = nil
    self.Scope:Clean()
    if enabled then
        self.Scope:Loop("Auto Hatch", CRYSTALS.RetrySeconds, function()
            self:Hatch()
        end)
    end
end

function Modules.Crystals:Describe()
    if not self.IsHatching then
        return "Off"
    end
    if not self.Selected then
        return "Choose a Crystal"
    end
    return self.Reason or `{Modules.Format.Short(self.Opened)} hatched`
end

local PET_SHOP = {
    Interval = 0.5,
    AuraSuffix = " (Aura)",
    Currencies = {
        Gems = true,
        Strength = true,
    },
}

Modules.PetShop.Scope = Scope.new(Root)
Modules.PetShop.Selected = {}
Modules.PetShop.Bought = {}

function Modules.PetShop:TitleOf(name, isAura)
    if isAura and not name:find("Aura$") then
        return name .. PET_SHOP.AuraSuffix
    end
    return name
end

function Modules.PetShop:Items()
    if self.Entries then
        return self.Entries
    end
    local byTitle = {}
    self.Entries = {}
    for _, item in Folders.PetShop:GetChildren() do
        local price = item:GetAttribute("Price")
        local isAura = item:GetAttribute("IsPowerUp") == true
        local title = self:TitleOf(item.Name, isAura)
        local known = byTitle[title]
        if price and PET_SHOP.Currencies[item:GetAttribute("PriceType")] and (not known or price < known.Price) then
            known = known or {}
            known.Title = title
            known.Item = item
            known.Price = price
            known.Currency = item:GetAttribute("PriceType")
            known.IsAura = isAura
            if not byTitle[title] then
                byTitle[title] = known
                table.insert(self.Entries, known)
            end
        end
    end
    table.sort(self.Entries, function(first, second)
        return first.Title < second.Title
    end)
    return self.Entries
end

function Modules.PetShop:Titles()
    local titles = {}
    for _, entry in self:Items() do
        table.insert(titles, entry.Title)
    end
    return titles
end

function Modules.PetShop:Buy(entry)
    if Modules.Pets:FreeSlots() == 0 or Modules.Pets:Balance(entry.Currency) < entry.Price then
        return false
    end
    return Remotes.PetShop:InvokeServer(entry.Item) == true
end

function Modules.PetShop:Step()
    local isFinished = self.Limit ~= nil and next(self.Selected) ~= nil
    for _, entry in self:Items() do
        if self.Selected[entry.Title] then
            local bought = self.Bought[entry.Title] or 0
            while (not self.Limit or bought < self.Limit) and self:Buy(entry) do
                bought += 1
                self.Bought[entry.Title] = bought
            end
            isFinished = isFinished and bought >= self.Limit
        end
    end
    if isFinished then
        self.Switch:Set(false)
    end
end

function Modules.PetShop:SetBuying(enabled)
    self.IsBuying = enabled
    self.Bought = {}
    if enabled then
        self.Scope:Loop("Auto Buy", PET_SHOP.Interval, function()
            self:Step()
        end)
    else
        self.Scope:Clean()
    end
end

local EVOLVE = {
    Needed = 5,
    Interval = 0.5,
    Timeout = 2,
}

Modules.Evolve.Scope = Scope.new(Root)
Modules.Evolve.Selected = {}

function Modules.Evolve:TitleOf(item)
    return Modules.PetShop:TitleOf(item.Name, item:IsA("ParticleEmitter"))
end

function Modules.Evolve:Titles(kept)
    local titles = {}
    local known = {}
    local function add(title)
        if not known[title] then
            known[title] = true
            table.insert(titles, title)
        end
    end
    for _, folder in {LocalPlayer.petsFolder, LocalPlayer.powerUpsFolder} do
        for _, rarity in folder:GetChildren() do
            for _, item in rarity:GetChildren() do
                if not item:FindFirstChild("evolved") then
                    add(self:TitleOf(item))
                end
            end
        end
    end
    for _, title in kept do
        add(title)
    end
    table.sort(titles)
    return titles
end

function Modules.Evolve:IsProtected(item)
    return item:GetAttribute("Locked") == true
        or item:GetAttribute("TradeLocked") == true
        or (item:GetAttribute("PetMutation") or "") ~= ""
        or Game.Enchants.IsEnchanted(item)
end

function Modules.Evolve:Fodder(name, isAura)
    local fodder = {}
    for _, item in Modules.Pets:Copies(name) do
        if item:IsA("ParticleEmitter") == isAura and not item:FindFirstChild("evolved") then
            if self:IsProtected(item) then
                return {}
            end
            table.insert(fodder, item)
        end
    end
    return fodder
end

function Modules.Evolve:CanEvolve(item)
    local needed = item:FindFirstChild("requiredRebirths")
    return not needed or PlayerData.Leaderstats.Rebirths.Value >= needed.Value
end

function Modules.Evolve:Evolve(name, isAura)
    local fodder = self:Fodder(name, isAura)
    if #fodder < EVOLVE.Needed or not self:CanEvolve(fodder[1]) then
        return false
    end
    if isAura then
        Remotes.EvolveAura:FireServer("evolvePowerUp", fodder[1])
    else
        Remotes.EvolvePet:FireServer("evolvePet", name)
    end
    return waitUntil(EVOLVE.Timeout, function()
        return #self:Fodder(name, isAura) <= #fodder - EVOLVE.Needed
    end)
end

function Modules.Evolve:SetEvolving(enabled)
    self.Scope:Clean()
    if not enabled then
        return
    end
    self.Scope:Loop("Auto Evolve", EVOLVE.Interval, function()
        for title in table.clone(self.Selected) do
            local name = title:gsub("%s%(Aura%)$", "")
            local evolved
            repeat
                evolved = self.Selected[title] and self:Evolve(name, title:find("Aura%)?$") ~= nil)
            until not evolved
        end
    end)
end

local ENCHANT = {
    Offset = Vector3.new(0, 3, 14),
    Position = Vector3.new(71, 11, 420.6),
    Reach = 25,
    RetrySeconds = 30,
    PetRefusals = {
        hidden = true,
        noStats = true,
        notOwned = true,
        tradeLocked = true,
    },
    ShortRefusals = {
        busy = true,
        cooldown = true,
        rateLimited = true,
    },
    Tiers = {
        "I",
        "II",
        "III",
        "IV",
    },
}

Modules.Enchant.Pets = {}
Modules.Enchant.Wanted = {}
Modules.Enchant.MinimumTier = 3
Modules.Enchant.Refused = setmetatable({}, {__mode = "k"})
Modules.Enchant.RetryAt = 0

function Modules.Enchant:Names()
    local names = {}
    for _, definition in Game.Enchants.GetAll() do
        table.insert(names, definition.Key)
    end
    return names
end

function Modules.Enchant:PetNames(kept)
    local known = {}
    local names = {}
    for _, entry in Modules.Pets:Owned() do
        local name = entry.Pet.Name
        if not known[name] and #Game.Enchants.GetEligible(entry.Pet) > 0 then
            known[name] = true
            table.insert(names, name)
        end
    end
    for _, name in kept do
        if not known[name] then
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Modules.Enchant:IsHit(enchant)
    return enchant ~= nil and self.Wanted[enchant.Key] == true and enchant.Tier >= self.MinimumTier
end

function Modules.Enchant:Needs(pet)
    if not pet.Parent or not self.Pets[pet.Name] or self.Refused[pet] or pet:GetAttribute("TradeLocked") then
        return false
    end
    local current = Game.Enchants.Read(pet)
    if self:IsHit(current) or current and current.Tier == #ENCHANT.Tiers then
        return false
    end
    for _, definition in Game.Enchants.GetEligible(pet) do
        if self.Wanted[definition.Key] then
            return true
        end
    end
    return false
end

function Modules.Enchant:Pick()
    if self.Pet and self:Needs(self.Pet) then
        return self.Pet
    end
    self.Pet = nil
    local worn = Modules.Farming:OwnPets()
    for _, pet in worn do
        if self:Needs(pet) then
            self.Pet = pet
            return pet
        end
    end
    for _, entry in Modules.Pets:SortedBy(Modules.Pets:Owned(), "Strength") do
        if self:Needs(entry.Pet) then
            self.Pet = entry.Pet
            return entry.Pet
        end
    end
    return nil
end

function Modules.Enchant:FreeSpinIn()
    return math.max((Game:Read("petEnchant", "FreeSpinReadyAt") or 0) - workspace:GetServerTimeNow(), 0)
end

function Modules.Enchant:Spins()
    return Game:Read("petEnchant", "Spins") or 0
end

function Modules.Enchant:Machine()
    for _, machine in Services.CollectionService:GetTagged("PetEnchant") do
        if machine:IsDescendantOf(workspace) then
            return machine
        end
    end
    return nil
end

function Modules.Enchant:Spin()
    local pet = self:Pick()
    if not pet then
        return
    end
    if not Modules.Machines:TravelTo(PLACES.MainWorld) then
        self.RetryAt = os.clock() + ENCHANT.RetrySeconds
        return
    end
    local machine = self:Machine()
    local position = machine and machine:GetPivot().Position or ENCHANT.Position
    if (Modules.Character.Root.Position - position).Magnitude > ENCHANT.Reach then
        Modules.Character:MoveTo(CFrame.lookAt(position + ENCHANT.Offset, position + Vector3.yAxis * ENCHANT.Offset.Y))
        task.wait(0.5)
    end
    local answer = Remotes.Enchant:InvokeServer("spin", pet)
    if type(answer) ~= "table" then
        self.RetryAt = os.clock() + ENCHANT.RetrySeconds
        return
    end
    if answer.Ok and answer.Result then
        self.LastSpin = `{answer.Result.Key} {ENCHANT.Tiers[answer.Result.Tier]} on {pet.Name}`
    elseif ENCHANT.PetRefusals[answer.Reason] then
        self.Refused[pet] = true
    elseif not answer.Ok and not ENCHANT.ShortRefusals[answer.Reason] then
        self.RetryAt = os.clock() + ENCHANT.RetrySeconds
        return
    end
    task.wait(answer.RetryAfter or 1)
end

function Modules.Enchant:DescribeSpins()
    local remaining = self:FreeSpinIn()
    local free = remaining > 0 and `free one in {Modules.Format.Duration(remaining)}` or "free one ready"
    return `{self:Spins()}, {free}`
end

Modules.Enchant.Job = Modules.Control:Add({
    Name = "Auto Enchant",
    Priority = Modules.Control.Priority.Quest + 0.5,
    Interval = 0.1,
    ReturnsHome = true,
    Ready = function()
        local module = Modules.Enchant
        if os.clock() < module.RetryAt or not Game.Enchants.IsEnabled() then
            return false
        end
        if module:Spins() <= 0 and module:FreeSpinIn() > 0 then
            return false
        end
        return Modules.Training:IsPossible("Auto Enchant", function()
            return module:Pick()
        end)
    end,
    Run = function()
        Modules.Enchant:Spin()
    end,
})

local TRADE = {
    AcceptSeconds = 20,
    Timeout = 90,
    OfferLimit = 12,
    OfferTimeout = 1.5,
    RefusalLimit = 3,
    LeaveSeconds = 3,
    EvolvedSuffix = " (Evolved)",
    ActionPause = 1.1,
    LockMargin = 0.3,
}

Modules.Trade.Scope = Scope.new(Root)
Modules.Trade.Partners = {}
Modules.Trade.Pets = {}
Modules.Trade.Given = 0
Modules.Trade.Refused = {}

function Modules.Trade:Session(player)
    for _, session in Folders.TradeSessions:GetChildren() do
        local mine = session:FindFirstChild(LocalPlayer.Name)
        if mine then
            local other = session:FindFirstChild(player.Name)
            if other then
                return session, mine, other
            end
        end
    end
    return nil
end

function Modules.Trade:IsBusy(player)
    for _, session in Folders.TradeSessions:GetChildren() do
        if session:FindFirstChild(player.Name) then
            return true
        end
    end
    return false
end

function Modules.Trade:CanAsk(player)
    local cooldown = player:GetAttribute(`TradeCooldown_{LocalPlayer.UserId}`)
    return player.Parent ~= nil
        and player:GetAttribute("TradingEnabled") == true
        and LocalPlayer:GetAttribute("TradingEnabled") == true
        and not (cooldown and cooldown > workspace:GetServerTimeNow())
        and not self:IsBusy(player)
        and not self:IsBusy(LocalPlayer)
end

function Modules.Trade:TitleOf(pet)
    return pet:FindFirstChild("evolved") and pet.Name .. TRADE.EvolvedSuffix or pet.Name
end

function Modules.Trade:Titles(kept)
    local known = {}
    local titles = {}
    for _, entry in Modules.Pets:Owned() do
        known[self:TitleOf(entry.Pet)] = true
    end
    for _, title in kept do
        known[title] = true
    end
    for title in known do
        table.insert(titles, title)
    end
    table.sort(titles)
    return titles
end

function Modules.Trade:CanGive(pet)
    if self.Refused[pet] or Modules.Evolve:IsProtected(pet) then
        return false
    end
    if Game.Reservations and pet:GetAttribute(Game.Reservations.BoothAttribute) == true then
        return false
    end
    return not Game.TradeAccess or Game.TradeAccess.CanExchangeItem(LocalPlayer, pet) == true
end

function Modules.Trade:Tradeable()
    local worn = Modules.Pets:Equipped()
    for _, pet in Modules.Farming:OwnPets() do
        worn[pet] = true
    end
    local pets = {}
    local levels = {}
    for _, entry in Modules.Pets:Owned() do
        local pet = entry.Pet
        if self.Pets[self:TitleOf(pet)] and not worn[pet] and self:CanGive(pet) then
            local level = pet:FindFirstChild("level")
            levels[pet] = level and level.Value or 0
            table.insert(pets, pet)
        end
    end
    table.sort(pets, function(first, second)
        return levels[first] < levels[second]
    end)
    return pets
end

function Modules.Trade:Remaining()
    return self.Limit and math.max(self.Limit - self.Given, 0) or math.huge
end

function Modules.Trade:Offered(mine)
    local pets = {}
    for _, item in mine:GetChildren() do
        local reference = item:FindFirstChild("itemReference")
        if reference and reference.Value then
            table.insert(pets, reference.Value)
        end
    end
    return pets
end

function Modules.Trade:IsWanted(player, mine)
    local pets = self:Offered(mine)
    if not self.Partners[player.Name] or #pets == 0 or #pets > self:Remaining() or #pets ~= #mine:GetChildren() then
        return false
    end
    for _, pet in pets do
        if not self.Pets[self:TitleOf(pet)] then
            return false
        end
    end
    return true
end

function Modules.Trade:Offer(player, session, mine)
    local limit = math.min(TRADE.OfferLimit, self:Remaining())
    local refusals = 0
    for _, pet in self:Tradeable() do
        if #mine:GetChildren() >= limit or refusals >= TRADE.RefusalLimit or self:Session(player) ~= session then
            return
        end
        Remotes.Trade:FireServer("offerItem", pet)
        local accepted = waitUntil(TRADE.OfferTimeout, function()
            return table.find(self:Offered(mine), pet) ~= nil or self:Session(player) ~= session
        end)
        if not accepted then
            refusals += 1
            self.Refused[pet] = true
        end
    end
end

function Modules.Trade:Cancel(player, session)
    if self:Session(player) == session then
        Remotes.Trade:FireServer("cancelTrade")
    end
end

function Modules.Trade:CountGiven(pets)
    local function countGone()
        local gone = 0
        for _, pet in pets do
            gone += pet:IsDescendantOf(LocalPlayer) and 0 or 1
        end
        return gone
    end
    waitUntil(TRADE.LeaveSeconds, function()
        return countGone() == #pets
    end)
    return countGone()
end

function Modules.Trade:Confirm(player, session, mine, other)
    local deadline = os.clock() + TRADE.Timeout
    while os.clock() < deadline do
        if self:Session(player) ~= session then
            return
        end
        if not self:IsWanted(player, mine) then
            break
        end
        local now = workspace:GetServerTimeNow()
        local version = session:GetAttribute("OfferVersion") or 0
        local lockedUntil = (session:GetAttribute("AcceptLockedUntil") or 0) + TRADE.LockMargin
        local confirmFrom = session:GetAttribute("ConfirmFrom") or 0
        if not mine:GetAttribute("Ready") then
            if now >= lockedUntil then
                Remotes.Trade:FireServer("readyTrade", nil, version)
            end
        elseif other:GetAttribute("Ready") and not mine:GetAttribute("Confirmed") and now >= confirmFrom then
            Remotes.Trade:FireServer("confirmTrade", nil, version)
        end
        task.wait(TRADE.ActionPause)
    end
    self:Cancel(player, session)
end

function Modules.Trade:With(player)
    self.Status = `Asked {player.DisplayName}`
    Remotes.Trade:FireServer("sendTradeRequest", player)
    waitUntil(TRADE.AcceptSeconds, function()
        return self:Session(player) ~= nil or not player.Parent
    end)
    local session, mine, other = self:Session(player)
    if not session then
        return
    end
    self.Status = `Trading with {player.DisplayName}`
    self.Partner = player
    self:Offer(player, session, mine)
    local pets = self:Offered(mine)
    self:Confirm(player, session, mine, other)
    self.Given += self:CountGiven(pets)
    self.Partner = nil
end

function Modules.Trade:Step()
    self.Status = "Waiting"
    if #self:Tradeable() == 0 then
        self.Status = "No Pets to trade"
        return
    end
    for name in table.clone(self.Partners) do
        local player = Services.Players:FindFirstChild(name)
        if player and self:Remaining() > 0 and self:CanAsk(player) then
            self:With(player)
        end
    end
    if self:Remaining() == 0 then
        self.Switch:Set(false)
    end
end

function Modules.Trade:SetTrading(enabled)
    self.IsTrading = enabled
    if enabled then
        self.Given = 0
        self.Refused = {}
        self.Scope:Loop("Auto Trade", TRADE.ActionPause, function()
            self:Step()
        end)
        return
    end
    self.Scope:Clean()
    if self.Partner and self:Session(self.Partner) then
        Remotes.Trade:FireServer("cancelTrade")
    end
    self.Partner = nil
end

function Modules.Trade:Describe()
    if not self.IsTrading then
        return "Off"
    end
    return self.Given > 0 and `{self.Status}, {self.Given} given` or self.Status
end

Root:Add(function()
    Modules.Trade:SetTrading(false)
end)

local CHORES = {
    Interval = 0.5,
    Amounts = {
        10,
        3,
        1,
    },
    Timeout = 2,
}

Modules.Quests.AllowsGems = false
Modules.Quests.UselessSpares = {}

function Modules.Quests:SpareEntry()
    local spare
    for _, entry in Modules.PetShop:Items() do
        local isCheaper = not spare or entry.Price < spare.Price
        local isPet = not entry.IsAura and entry.Currency == "Gems" and not self.UselessSpares[entry.Title]
        if isPet and isCheaper and #Modules.Pets:Copies(entry.Item.Name) == 0 then
            spare = entry
        end
    end
    return spare
end

function Modules.Quests:Sell(items)
    local pets = {}
    for _, item in items do
        if item:IsA("StringValue") then
            table.insert(pets, item)
        else
            Remotes.SellAura:FireServer("sellPowerUp", item)
        end
    end
    if #pets > 0 then
        Remotes.SellPet:FireServer("sellPets", pets)
    end
    waitUntil(CHORES.Timeout, function()
        for _, item in items do
            if item.Parent then
                return false
            end
        end
        return true
    end)
end

function Modules.Quests:CanEvolveSpare()
    local entry = self:SpareEntry()
    return entry ~= nil
        and Modules.Pets:FreeSlots() >= EVOLVE.Needed
        and Modules.Pets:Balance(entry.Currency) >= entry.Price * EVOLVE.Needed
end

function Modules.Quests:EvolveSpare()
    local entry = self:SpareEntry()
    local name = entry.Item.Name
    for _ = 1, EVOLVE.Needed do
        if not Modules.PetShop:Buy(entry) then
            break
        end
    end
    waitUntil(CHORES.Timeout, function()
        return #Modules.Pets:Copies(name) >= EVOLVE.Needed
    end)
    if not Modules.Evolve:Evolve(name, false) then
        self.UselessSpares[entry.Title] = true
    end
    self:Sell(Modules.Pets:Copies(name))
end

function Modules.Quests:HatchSpare(open)
    local crystal = Modules.Crystals:Cheapest()
    local remaining = open.Goal.Amount.Value - open.Goal.Progress.Value
    local slots = Modules.Pets:FreeSlots()
    local known = {}
    for _, title in Modules.Crystals:Possible(crystal) do
        for _, item in Modules.Pets:Copies(title) do
            known[item] = true
        end
    end
    for _, amount in CHORES.Amounts do
        if amount <= slots and amount <= remaining then
            local _, _, kept = Modules.Crystals:Open(crystal, amount)
            waitUntil(CHORES.Timeout, function()
                return #self:NewItems(kept, known) == #kept
            end)
            self:Sell(self:NewItems(kept, known))
            return
        end
    end
end

function Modules.Quests:NewItems(titles, known)
    local items = {}
    for _, title in titles do
        for _, item in Modules.Pets:Copies(title) do
            if not known[item] and not table.find(items, item) and not item:FindFirstChild("evolved") then
                table.insert(items, item)
                break
            end
        end
    end
    return items
end

function Modules.Quests:PickChore()
    if not self.Job.Enabled or not self.AllowsGems then
        return nil
    end
    if Modules.Crystals.IsHatching or Modules.PetShop.IsBuying or Modules.Trade.IsTrading then
        return nil
    end
    local evolve = self:FindOpen("Evolves")
    if evolve and self:CanEvolveSpare() then
        return self.EvolveSpare, evolve
    end
    local hatch = self:FindOpen("Pets Hatched", "Pet Hatches")
    return hatch and self.HatchSpare, hatch
end

function Modules.Quests:DoChore()
    local chore, open = self:PickChore()
    if chore then
        chore(self, open)
    end
end

function Modules.Crystals:Possible(name)
    local titles = {}
    for _, item in Folders.Crystals[name]:GetChildren() do
        local title = item:GetAttribute("ItemName")
        if title then
            table.insert(titles, title)
        end
    end
    return titles
end

local BOOSTS = {
    Interval = 1,
    ActionPause = 0.6,
    AnswerSeconds = 2,
    RetrySeconds = 60,
    MomentumSlack = 900,
    Captain = "Jungle Captain",
    CaptainSeconds = 3600,
    Amounts = {
        10,
        5,
        1,
    },
}

Modules.Boosts.Scope = Scope.new(Root)
Modules.Boosts.Selected = {}
Modules.Boosts.NextAt = {}
Modules.Boosts.Amount = 1
Modules.Boosts.AllScope = Scope.new(Root)

function Modules.Boosts:EffectOf(name)
    local description = Folders.BoostEffects:FindFirstChild(name)
    local effect = description and description:FindFirstChild("effectValue")
    if not effect or name:find("Key$") then
        return nil
    end
    return effect.Value
end

function Modules.Boosts:Owned()
    local owned = {}
    for _, item in PlayerData.Consumables:GetChildren() do
        owned[item.Name] = owned[item.Name] or {}
        table.insert(owned[item.Name], item)
    end
    return owned
end

function Modules.Boosts:Names(kept, isAllowed)
    local known = {}
    local names = {}
    for name, items in self:Owned() do
        if isAllowed(name, items) then
            known[name] = true
            table.insert(names, name)
        end
    end
    for _, name in kept do
        if not known[name] then
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Modules.Boosts:Usable(kept)
    return self:Names(kept, function(name)
        return self:EffectOf(name) ~= nil
    end)
end

function Modules.Tracker:ActiveBoosts()
    local active = {}
    for _, timer in PlayerData.BoostTimers:GetChildren() do
        if timer.Value > 0 then
            table.insert(active, timer.Name)
        end
    end
    for _, stat in Game.TimedEvents and self.Stats or {} do
        table.insert(active, `{stat.Title} x{Game.TimedEvents.GetStatMultiplier(stat.Title)}`)
    end
    table.sort(active)
    return table.concat(active, ", ")
end

function Modules.Tracker:WatchBoosts()
    local boosts = self:ActiveBoosts()
    if self.Boosts and self.Boosts ~= boosts then
        self:RestartPace()
    end
    self.Boosts = boosts
end

function Modules.Boosts:TimeLeft(name)
    local timer = PlayerData.BoostTimers:FindFirstChild(name)
    return timer and timer.Value or 0
end

function Modules.Boosts:HasRoomFor(name, amount)
    local boost = Game.MomentumBoosts and Game.MomentumBoosts.ByName[name]
    if not boost or not Game.Momentum then
        return true
    end
    local highest
    for pet in Modules.Pets:Equipped() do
        highest = math.max(highest or 0, pet:GetAttribute(Game.Momentum.ATTRIBUTE) or 0)
    end
    local limit = Game.Momentum.TIERS[#Game.Momentum.TIERS].Seconds
    return highest ~= nil and highest + boost.Seconds * amount <= limit + BOOSTS.MomentumSlack
end

function Modules.Boosts:AmountFor(name, owned)
    local limit = math.min(self.Amount, owned)
    for _, boosts in Game.SingleBoosts do
        if boosts.ByName[name] then
            limit = math.min(limit, 1)
        end
    end
    for _, amount in BOOSTS.Amounts do
        if amount <= limit and self:HasRoomFor(name, amount) then
            return amount
        end
    end
    return nil
end

function Modules.Boosts:Use(name, items, amount)
    local left = #items
    Remotes.Boost:FireServer(items[1], amount)
    waitUntil(BOOSTS.AnswerSeconds, function()
        left = #(self:Owned()[name] or {})
        return left <= #items - amount
    end)
    return math.max(#items - left, 0)
end

function Modules.Boosts:Step()
    if self.IsUsingAll then
        return
    end
    for name, items in self:Owned() do
        local isDue = os.clock() >= (self.NextAt[name] or 0) and self:TimeLeft(name) <= 0
        local amount = self.Selected[name] and isDue and self:AmountFor(name, #items)
        if amount then
            if self:Use(name, items, amount) == 0 then
                self.NextAt[name] = os.clock() + BOOSTS.RetrySeconds
            end
            task.wait(BOOSTS.ActionPause)
        end
    end
end

function Modules.Boosts:UseNext()
    local startedAt = os.clock()
    for name, items in self:Owned() do
        local mayTry = self.Selected[name] and startedAt >= (self.NextAt[name] or 0)
        local amount = mayTry and self:AmountFor(name, #items)
        if amount then
            if self:Use(name, items, amount) == 0 then
                self.NextAt[name] = os.clock() + BOOSTS.RetrySeconds
            end
            break
        end
    end
    task.wait(math.max(BOOSTS.Interval - (os.clock() - startedAt), 0))
end

function Modules.Boosts:SetUsingAll(enabled)
    self.AllScope:Clean()
    self.IsUsingAll = enabled
    if enabled then
        self.NextAt = {}
        self.AllScope:Loop("Use All", 0, function()
            self:UseNext()
        end)
    end
end

function Modules.Boosts:SetUsing(enabled)
    self.Scope:Clean()
    if enabled then
        self.NextAt = {}
        self.Scope:Loop("Auto Use", BOOSTS.Interval, function()
            self:Step()
        end)
    end
end

function Modules.Boosts:Describe()
    local active = {}
    for _, timer in PlayerData.BoostTimers:GetChildren() do
        if timer.Value > 0 then
            table.insert(active, `{timer.Name} {Modules.Format.Duration(timer.Value)}`)
        end
    end
    table.sort(active)
    return #active > 0 and table.concat(active, ", ") or "None"
end

function Modules.Boosts:DescribeCaptains()
    local captains = #Modules.Pets:Copies(BOOSTS.Captain)
    local timer = PlayerData.Generators:FindFirstChild(BOOSTS.Captain)
    if captains == 0 or not timer then
        return tostring(captains)
    end
    local minutes = math.ceil(math.max(BOOSTS.CaptainSeconds - timer.Value, 0) / 60)
    return `{captains} (Next Boosts: {minutes} min)`
end

local GIFTS = {
    Interval = 0.3,
    RefusalLimit = 3,
    DefaultAmount = 1,
}

Modules.Gifts.Scope = Scope.new(Root)
Modules.Gifts.Items = {}
Modules.Gifts.Amount = GIFTS.DefaultAmount
Modules.Gifts.Status = "Off"

function Modules.Gifts:IsBound(name)
    for _, boosts in Game.BoundBoosts do
        if boosts.ByName[name] then
            return true
        end
    end
    return Game.Ascension and Game.Ascension.IsCoreName(name) or Game.HouseKeys and Game.HouseKeys.IsKeyName(name)
end

function Modules.Gifts:Giftable(name)
    local items = {}
    if self:IsBound(name) then
        return items
    end
    for _, item in PlayerData.Consumables:GetChildren() do
        if item.Name == name and not item:FindFirstChild("isGift") and not item:FindFirstChild("isFortune") then
            table.insert(items, item)
        end
    end
    return items
end

function Modules.Gifts:Names(kept)
    return Modules.Boosts:Names(kept, function(name)
        return #self:Giftable(name) > 0
    end)
end

function Modules.Gifts:Give(player, name)
    local refusals = 0
    local given = 0
    while given < self.Amount and refusals < GIFTS.RefusalLimit and player.Parent and self.Items[name] do
        local items = self:Giftable(name)
        local item = items[refusals + 1] or items[1]
        if not item then
            break
        end
        if Remotes.Gift:InvokeServer("giftRequest", player, item) then
            given += 1
            self.Given += 1
            self.Status = `{self.Given} given`
        else
            refusals += 1
        end
        task.wait(GIFTS.Interval)
    end
end

function Modules.Gifts:GiveAll()
    local player = self.Partner and Services.Players:FindFirstChild(self.Partner)
    if not player then
        self.Status = "Choose a player"
    elseif not next(self.Items) then
        self.Status = "Choose an item"
    else
        for name in table.clone(self.Items) do
            self:Give(player, name)
        end
        self.Status = `{self.Given} given to {player.DisplayName}`
    end
    self.Switch:Set(false)
end

function Modules.Gifts:SetGiving(enabled)
    self.Scope:Clean()
    if enabled then
        self.Given = 0
        self.Status = "Starting"
        self.Scope:Spawn(function()
            Modules.Errors:Guard("Gifts", self.GiveAll, self)
        end)
    end
end

local REWARDS = {
    Interval = 5,
    ActionPause = 0.5,
    RetrySeconds = 600,
    ChestRetrySeconds = 60,
    ChestListSeconds = 60,
    ClaimSeconds = 6,
    ChestHeight = 5,
    GroupChest = "Group Reward",
}

Modules.Rewards.Scope = Scope.new(Root)
Modules.Rewards.RetryAt = {}
Modules.Rewards.ChestMisses = {}

function Modules.Rewards:DailyIn()
    local save = Game.DailyReward.ReadSave(Game:Read("dailyRewards"))
    local now = workspace:GetServerTimeNow()
    return math.max(Game.DailyReward.GetState(save, now).ClaimableAt - now, 0)
end

function Modules.Rewards:Gifts()
    local claimed = Game:Read("freeGiftsClaimedFolder") or {}
    local playtime = Game:Read("freeGiftsTimer") or workspace.DistributedGameTime
    local gifts = {}
    for _, gift in Folders.FreeGifts:GetChildren() do
        local number = gift.Name:match("%d+$")
        table.insert(gifts, {
            Number = tonumber(number),
            IsClaimed = claimed[number] ~= nil,
            ReadyIn = math.max(gift.requiredPlaytime.Value * 60 - playtime, 0),
        })
    end
    table.sort(gifts, function(first, second)
        return first.ReadyIn < second.ReadyIn
    end)
    return gifts
end

function Modules.Rewards:Try(name, claim)
    if os.clock() < (self.RetryAt[name] or 0) then
        return
    end
    if not claim() then
        self.RetryAt[name] = os.clock() + REWARDS.RetrySeconds
    end
    task.wait(REWARDS.ActionPause)
end

function Modules.Rewards:Collect()
    if Game.DailyReward.IsEnabled() and self:DailyIn() == 0 then
        self:Try("Daily Reward", function()
            local answer = Remotes.DailyReward:InvokeServer("claim")
            return type(answer) == "table" and answer.Ok
        end)
    end
    for _, gift in self:Gifts() do
        if not gift.IsClaimed and gift.ReadyIn == 0 then
            self:Try(`Gift {gift.Number}`, function()
                return Remotes.FreeGift:InvokeServer("claimGift", gift.Number)
            end)
        end
    end
end

function Modules.Rewards:SetCollecting(enabled)
    self.Scope:Clean()
    if enabled then
        self.RetryAt = {}
        self.Scope:Loop("Auto Collect", REWARDS.Interval, function()
            self:Collect()
        end)
    end
end

function Modules.Rewards:DescribeDaily()
    local remaining = self:DailyIn()
    return remaining > 0 and `In {Modules.Format.Duration(remaining)}` or "Ready"
end

function Modules.Rewards:DescribeGifts()
    local ready = 0
    local nextIn
    for _, gift in self:Gifts() do
        if not gift.IsClaimed then
            if gift.ReadyIn == 0 then
                ready += 1
            else
                nextIn = nextIn or gift.ReadyIn
            end
        end
    end
    if ready > 0 then
        return `{ready} ready`
    end
    return nextIn and `Next in {Modules.Format.Duration(nextIn)}` or "All collected"
end

function Modules.Rewards:Chests()
    if self.ChestEntries and os.clock() - self.ChestsListedAt < REWARDS.ChestListSeconds then
        return self.ChestEntries
    end
    self.ChestsListedAt = os.clock()
    self.ChestEntries = {
        {
            Name = REWARDS.GroupChest,
            Object = workspace:FindFirstChild("groupRewardsCircle"),
            TimeKey = "groupRewardsTime",
            Seconds = Folders.RewardTimers.groupRewards.Value,
        },
    }
    for _, timer in Folders.RewardTimers:GetChildren() do
        local joined = timer.Name:gsub(" ", "")
        local key = joined:sub(1, 1):lower() .. joined:sub(2)
        local object = workspace:FindFirstChild(key, true) or workspace:FindFirstChild(joined, true)
        if timer.Name:find("Chest$") and object then
            table.insert(self.ChestEntries, {
                Name = timer.Name,
                Object = object,
                Map = object:GetAttribute("MapId"),
                TimeKey = `{key}Time`,
                Seconds = timer.Value,
            })
        end
    end
    return self.ChestEntries
end

function Modules.Rewards:ChestIn(chest)
    local openedAt = Game:Read(chest.TimeKey) or 0
    return math.max(openedAt + chest.Seconds - workspace:GetServerTimeNow(), 0)
end

function Modules.Rewards:IsAvailable(chest)
    if not chest.Object or not chest.Object.Parent then
        return false
    end
    if chest.Name == REWARDS.GroupChest then
        return LocalPlayer:GetAttribute("PlayerJoinedGroup") == true
    end
    return not chest.Map or Modules.Machines:IsUnlocked(splitWords(chest.Map))
end

function Modules.Rewards:NextChest()
    for _, chest in self:Chests() do
        local mayTry = os.clock() >= (self.RetryAt[chest.Name] or 0)
        if self:ChestIn(chest) > 0 then
            self.ChestMisses[chest.Name] = nil
        elseif mayTry and self:IsAvailable(chest) then
            return chest
        end
    end
    return nil
end

function Modules.Rewards:ClaimChest(chest)
    if (LocalPlayer:GetAttribute("ChestRequestCooldownUntil") or 0) > workspace:GetServerTimeNow() then
        return
    end
    if chest.Name == REWARDS.GroupChest then
        Remotes.Group:InvokeServer("groupRewards", "claim")
    else
        Remotes.Chest:InvokeServer(chest.Name)
    end
end

function Modules.Rewards:OpenChest(chest)
    local circle = Modules.Machines:TravelTo(chest.Map or PLACES.MainWorld) and Modules.Machines:CircleOf(chest.Object)
    if circle and Modules.Character:MoveTo(CFrame.new(circle.Position + Vector3.yAxis * REWARDS.ChestHeight)) then
        local deadline = os.clock() + REWARDS.ClaimSeconds
        while self:ChestIn(chest) == 0 and os.clock() < deadline do
            task.wait(REWARDS.ActionPause)
            self:ClaimChest(chest)
        end
    end
    if self:ChestIn(chest) > 0 then
        return
    end
    local misses = self.ChestMisses[chest.Name] or 0
    self.ChestMisses[chest.Name] = misses + 1
    self.RetryAt[chest.Name] = os.clock() + math.min(REWARDS.ChestRetrySeconds * 2 ^ misses, REWARDS.RetrySeconds)
end

function Modules.Rewards:MayOpenChests()
    if Modules.Brawl:IsInside(Modules.Character.Model) then
        return false
    end
    local job = Modules.Control.Current
    if job and job.Priority >= Modules.Control.Priority.Event and job.Priority < Modules.Control.Priority.Kill then
        return false
    end
    return not Modules.Bosses.Job or not Modules.Bosses:IsBusy()
end

function Modules.Rewards:DescribeChests()
    local ready = 0
    local nextIn = math.huge
    for _, chest in self:Chests() do
        if self:IsAvailable(chest) then
            local remaining = self:ChestIn(chest)
            nextIn = math.min(nextIn, remaining)
            ready += remaining == 0 and 1 or 0
        end
    end
    return ready > 0 and `{ready} ready` or `Next in {Modules.Format.Duration(nextIn)}`
end

Modules.Rewards.ChestJob = Modules.Control:Add({
    Name = "Auto Chests",
    Priority = Modules.Control.Priority.Boss - 0.5,
    Interval = 0.1,
    ReturnsHome = true,
    Ready = function()
        return Modules.Rewards:MayOpenChests() and Modules.Rewards:NextChest() ~= nil
    end,
    Run = function()
        local chest = Modules.Rewards:NextChest()
        if chest then
            Modules.Rewards:OpenChest(chest)
        end
    end,
})

local CODES = {
    "epicmuscle20",
    "junglegym500",
    "industrialgym500",
    "CHRISTMASBP",
    "CHRISTMASUPDATE",
    "FESTIVEGAINS",
    "ADVENT",
    "ASCENSION",
    "TRICKORTREAT",
    "MOMENTUM",
    "ENCHANTED",
    "bossstrike",
    "bossguard",
    "mightygems2500",
    "frostgems10",
    "skyagility50",
    "musclestorm50",
    "ultimate250",
    "megalift50",
    "spacegems50",
    "EpicReward500",
    "MillionWarriors",
    "speedy50",
}

Modules.Codes.Refused = {}

function Modules.Codes:Boards()
    local codes = {}
    local boards = workspace:FindFirstChild("codeBoards")
    for _, label in boards and boards:GetDescendants() or {} do
        if label:IsA("TextLabel") and label.Name == "rankTitle" and label.Text:match("^%w+$") then
            table.insert(codes, label.Text)
        end
    end
    return codes
end

function Modules.Codes:Open()
    local known = {}
    for _, code in Game:Read("usedCodes") or {} do
        known[code:lower()] = true
    end
    local open = {}
    for _, list in {CODES, self:Boards()} do
        for _, code in list do
            local key = code:lower()
            if not known[key] and not self.Refused[key] then
                known[key] = true
                table.insert(open, code)
            end
        end
    end
    return open
end

function Modules.Codes:Redeem()
    if self.IsRedeeming then
        return nil
    end
    self.IsRedeeming = true
    local redeemed = 0
    for _, code in self:Open() do
        local success, answer = Modules.Errors:Guard("Codes", Remotes.Code.InvokeServer, Remotes.Code, code)
        if success and answer == true then
            redeemed += 1
        elseif success then
            self.Refused[code:lower()] = true
        end
        task.wait(REWARDS.ActionPause)
    end
    self.IsRedeeming = false
    return redeemed
end

local WHEEL = {
    Interval = 2.2,
}

Modules.Wheel.Scope = Scope.new(Root)

function Modules.Wheel:Spins()
    return (Game:Read("freeWheelSpins") or 0) + (Game:Read("purchasedSpins") or 0)
end

function Modules.Wheel:Spin()
    if self:Spins() <= 0 then
        return
    end
    local reward = Remotes.Wheel:InvokeServer("openFortuneWheel", Folders.FortuneWheel)
    if type(reward) == "table" and reward.name then
        self.LastReward = reward.name
    end
end

function Modules.Wheel:SetSpinning(enabled)
    self.Scope:Clean()
    if enabled then
        self.Scope:Loop("Auto Spin", WHEEL.Interval, function()
            self:Spin()
        end)
    end
end

local GOTO = {
    GymHeight = Vector3.new(0, 4, 0),
    Front = CFrame.new(0, 3, -8),
    Behind = CFrame.new(0, 0, 5),
    StreamSeconds = 5,
    Islands = {
        {
            Title = "Main Island",
            Position = Vector3.new(16, 9, 133.8),
        },
        {
            Title = "Beach",
            Position = Vector3.new(-8, 9, -169),
        },
        {
            Title = "Tiny Island",
            Position = Vector3.new(-37, 9.2, 1919),
        },
    },
}

function Modules.Teleport:MapOf(position)
    local nearest, distance
    for _, circle in Folders.Areas:GetChildren() do
        local away = (circle:GetPivot().Position - position).Magnitude
        if not distance or away < distance then
            nearest = circle
            distance = away
        end
    end
    local isExit = nearest.areaName.Value == PLACES.MainWorld
    return isExit and nearest:GetAttribute("MapId") or PLACES.MainWorld
end

function Modules.Teleport:Settle()
    local place = Modules.Control:Here()
    local job = Modules.Control.Current
    Modules.Control.Home = job and job.ReturnsHome and place or nil
    Modules.Control.Origin = job and place or nil
    Modules.Combat.Place = Modules.Combat.Place and place
    Modules.Combat.FollowPlace = Modules.Combat.FollowPlace and place
    Modules.Combat.HoverPosition = nil
end

function Modules.Teleport:Move(cframe, map)
    local isSeparate = map ~= PLACES.MainWorld or Modules.Machines:ExitOf(PlayerData.CurrentMap.Value) ~= nil
    if not Modules.Machines:IsInMap(map) and not Modules.Machines:TravelTo(map) and isSeparate then
        Modules.Body:RestoreNow()
        return false
    end
    LocalPlayer:RequestStreamAroundAsync(cframe.Position, GOTO.StreamSeconds)
    local hasMoved = Modules.Character:MoveTo(cframe)
    Modules.Body:RestoreNow()
    self:Settle()
    return hasMoved
end

function Modules.Teleport:To(cframe, map)
    return Modules.Protection:MoveHold(self.Move, self, cframe, map or self:MapOf(cframe.Position))
end

function Modules.Teleport:InFrontOf(object)
    local place = object:GetPivot()
    local flat = CFrame.new(place.Position) * CFrame.Angles(0, select(2, place:ToOrientation()), 0)
    local spot = (flat * GOTO.Front).Position
    return self:To(CFrame.lookAt(spot, Vector3.new(place.Position.X, spot.Y, place.Position.Z)))
end

function Modules.Teleport:Gyms()
    local gyms = {}
    for _, area in Folders.Areas:GetChildren() do
        local name = area.areaName.Value
        if name ~= PLACES.MainWorld then
            table.insert(gyms, {
                Title = area:GetAttribute("DisplayName") or splitWords(name),
                Map = area:GetAttribute("MapId"),
                Name = name,
                Area = area,
                Needed = area.requiredAmount.Value,
            })
        end
    end
    table.sort(gyms, function(first, second)
        if first.Needed ~= second.Needed then
            return first.Needed < second.Needed
        end
        return first.Title < second.Title
    end)
    return gyms
end

function Modules.Teleport:ToGym(gym)
    local part = gym.Area.teleportPartRef.Value
    if part then
        return self:To(CFrame.new(part.Position + GOTO.GymHeight), gym.Map or PLACES.MainWorld)
    end
    Modules.Protection:MoveHold(Modules.Machines.TravelTo, Modules.Machines, gym.Name)
    Modules.Body:RestoreNow()
    return true
end

function Modules.Teleport:NamesIn(folder)
    local known = {}
    local names = {}
    for _, object in folder:GetChildren() do
        if object:IsA("PVInstance") and not known[object.Name] then
            known[object.Name] = true
            table.insert(names, object.Name)
        end
    end
    table.sort(names)
    return names
end

function Modules.Teleport:ToNamed(folder, name)
    local object = name and folder:FindFirstChild(name)
    return object ~= nil and self:InFrontOf(object)
end

function Modules.Teleport:ToPlayer(player)
    local root = Modules.Protection:MoveHold(Modules.Combat.ReachPlayer, Modules.Combat, player)
    Modules.Body:RestoreNow()
    return root and self:To(root.CFrame * GOTO.Behind, Modules.Machines:WorldOf(player))
end

local SPECTATE_INTERVAL = 0.5

Modules.Inspect.Scope = Scope.new(Root)

function Modules.Inspect:Player()
    return self.Name and Services.Players:FindFirstChild(self.Name)
end

function Modules.Inspect:PetsOf(player)
    local pets = {}
    for pet in Modules.Pets:Equipped(player) do
        table.insert(pets, pet)
    end
    return pets
end

function Modules.Inspect:StatOf(player, stat)
    local leaderstats = player:FindFirstChild("leaderstats")
    local name = stat.Object.Name
    local value = leaderstats and leaderstats:FindFirstChild(name) or player:FindFirstChild(name)
    return value and Modules.Tracker:Format(value.Value) or "Unknown"
end

function Modules.Inspect:DescribeHits(damage, humanoid)
    local hits = Modules.Combat:HitsWith(damage, humanoid, 0)
    return hits == math.huge and "Not possible" or Modules.Format.Short(hits)
end

function Modules.Inspect:Fight(player)
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    local hasData = player:FindFirstChild("equippedPets") and player:FindFirstChild("leaderstats")
    if not humanoid or not hasData or not Modules.Character:IsAlive() then
        return nil
    end
    local theirs = Modules.Combat:DamageOf(player, self:PetsOf(player))
    local mine = Modules.Combat:DamageOf(LocalPlayer, Modules.Farming:OwnPets())
    return {
        Health = `{Modules.Format.Short(humanoid.Health)} of {Modules.Format.Short(math.max(humanoid.Health, humanoid.MaxHealth))}`,
        Damage = Modules.Format.Short(theirs),
        Kill = self:DescribeHits(mine, humanoid),
        Die = self:DescribeHits(theirs, Modules.Character.Humanoid),
    }
end

function Modules.Inspect:Spectate()
    local player = self:Player()
    local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not player then
        self:GiveUp("Choose a player first.")
    elseif humanoid and Modules.Combat:RootOf(player) then
        Modules.Combat.Spectated = humanoid
        Modules.Combat:Watch(humanoid)
    elseif humanoid and self.Visited == player.Character then
        self:GiveUp("This player is too far away.")
    end
end

function Modules.Inspect:GiveUp(reason)
    self.Switch:Set(false)
    self.Explain(reason)
end

Modules.Inspect.VisitJob = Modules.Control:Add({
    Name = "Spectate",
    Priority = Modules.Control.Priority.Kill + 0.3,
    Interval = 0,
    ReturnsHome = true,
    Ready = function()
        local player = Modules.Inspect:Player()
        local character = player and player.Character
        local isLoaded = not character or Modules.Combat:RootOf(player) ~= nil
        return not isLoaded and character ~= Modules.Inspect.Visited and not Modules.Brawl:IsInside(Modules.Character.Model)
    end,
    Run = function()
        local player = Modules.Inspect:Player()
        local character = player and player.Character
        if character then
            Modules.Combat:ReachPlayer(player)
            Modules.Inspect.Visited = character
        end
    end,
})

function Modules.Inspect:SetSpectating(enabled)
    self.Scope:Clean()
    self.Visited = nil
    Modules.Control:SetEnabled(self.VisitJob, enabled)
    if enabled then
        self.Scope:Add(function()
            Modules.Combat.Spectated = nil
            Modules.Combat:StopWatching()
        end)
        self.Scope:Loop("Spectate", SPECTATE_INTERVAL, function()
            self:Spectate()
        end)
    end
end

local AURORA = {
    Id = "NorthernLights",
    BoardSeconds = 5,
    ExtraSeconds = 30,
}

Modules.Aurora.Event = Game.TimedEvents and Game.TimedEvents.Get(AURORA.Id)
Modules.Aurora.Trained = 0

function Modules.Aurora:Status()
    return Game.TimedEvents.GetStatus(self.Event, workspace:GetServerTimeNow())
end

function Modules.Aurora:HasPet()
    local mutation = Game.Mutations.Get(self.Event.MutationDraw.MutationId)
    for _, pet in mutation and Modules.Farming:OwnPets() or {} do
        if Game.Mutations.IsEligible(pet, mutation) then
            return true
        end
    end
    return false
end

function Modules.Aurora:PickMachine()
    local best
    for _, model in Services.CollectionService:GetTagged(Game.TimedEvents.MACHINE_TAG) do
        local isStar = model:GetAttribute(Game.TimedEvents.MACHINE_EVENT_ATTRIBUTE) == AURORA.Id
        local entry = isStar and Modules.Machines:Find(model)
        if entry and Modules.Machines:IsUsable(entry) then
            if entry.Model == Modules.Machines:Current() then
                return entry
            end
            if not best or entry.Gain > best.Gain then
                best = entry
            end
        end
    end
    return best
end

function Modules.Aurora:IsDue()
    local status = self:Status()
    return status.Phase == "Active" and status.Key ~= self.FinishedKey and self:HasPet()
end

function Modules.Aurora:Finish(result)
    local status = self:Status()
    self.FinishedKey = status.Phase == "Active" and status.Key or self.Key
    self.Result = result
end

function Modules.Aurora:Train()
    local key = self:Status().Key
    if key ~= self.Key then
        self.Key = key
        self.Trained = 0
    end
    local entry = self:PickMachine()
    entry = entry and Modules.Machines:Reach(entry)
    if not entry then
        return
    end
    local startedAt = os.clock()
    local isOnMachine = Modules.Training:OnMachine(entry, AURORA.BoardSeconds)
    Modules.Reps:Steady(function()
        return isOnMachine() and self:IsDue()
    end)
    self.Trained += os.clock() - startedAt
    if self.Trained > self.Event.MutationDraw.TrainingSeconds + AURORA.ExtraSeconds then
        self:Finish("No answer")
    end
end

function Modules.Aurora:Describe()
    local status = self:Status()
    if status.StartsAt == math.huge then
        return "Not planned"
    end
    local now = workspace:GetServerTimeNow()
    if status.Phase == "Active" then
        return `Active, {Modules.Format.Duration(status.EndsAt - now)} left`
    end
    return `In {Modules.Format.Duration(status.StartsAt - now)}`
end

if Modules.Aurora.Event then
    Modules.Aurora.Job = Modules.Control:Add({
        Name = "Auto Northern Lights",
        Priority = Modules.Control.Priority.Event + 0.1,
        Interval = 0,
        ReturnsHome = true,
        TrainsOnMachine = true,
        Ready = function()
            local isFree = not Modules.Brawl:IsInside(Modules.Character.Model)
            return isFree and Modules.Aurora:IsDue() and Modules.Training:IsPossible("Auto Northern Lights", function()
                return Modules.Aurora:PickMachine()
            end)
        end,
        Run = function()
            Modules.Aurora:Train()
        end,
    })
    local remote = Game:Remote("RE", Game.TimedEvents.REMOTE)
    if remote then
        Root:Connect(remote.OnClientEvent, function(id, _, _, result)
            if id == AURORA.Id and result ~= nil then
                Modules.Aurora:Finish(result == "Missed" and "No luck" or "Got it")
            end
        end)
    end
end

local CANDY = {
    RetrySeconds = 60,
    ActionPause = 1,
    Reasons = {
        Full = "No space",
        SkinsFull = "No space",
        AurasFull = "No space",
        Poor = "Too expensive",
        NotInStock = "Out of stock",
        SoldOut = "Already bought",
        OutOfStock = "Already bought",
    },
}

Modules.CandyShop.Selected = {}
Modules.CandyShop.RetryAt = {}
Modules.CandyShop.Refused = {}
Modules.CandyShop.State = Game.CandyShop and Shared.state:FindFirstChild(Game.CandyShop.STATE_NAME)

function Modules.CandyShop:TitleOf(offer)
    return `{offer.Name} ({Modules.Format.Short(offer.Cost)})`
end

function Modules.CandyShop:Titles()
    local titles = {}
    for _, id in Game.CandyShop.ORDER do
        table.insert(titles, self:TitleOf(Game.CandyShop.Get(id)))
    end
    table.sort(titles)
    return titles
end

function Modules.CandyShop:Balance()
    return Game:Read("GymCurrencies", Game.CandyShop.CURRENCY_ID) or 0
end

function Modules.CandyShop:IsInStock(id)
    local shop = Game.CandyShop
    if self.State:GetAttribute(shop.AvailableAttribute(id)) == false then
        return false
    end
    if not shop.IsRotating(shop.Get(id)) then
        return true
    end
    if (LocalPlayer:GetAttribute(shop.RESTOCKS_ATTRIBUTE) or 0) > 0 then
        return LocalPlayer:GetAttribute(shop.PlayerStockAttribute(id)) == true
    end
    return self.State:GetAttribute(shop.InStockAttribute(id)) == true
end

function Modules.CandyShop:StockKey()
    local shop = Game.CandyShop
    local restocks = LocalPlayer:GetAttribute(shop.RESTOCKS_ATTRIBUTE) or 0
    return `{self.State:GetAttribute(shop.ROTATION_KEY_ATTRIBUTE)}/{restocks}`
end

function Modules.CandyShop:HasRoomFor(offer)
    if offer.Kind == "Pet" then
        return Game.Inventory.GetFreeForPetName(LocalPlayer, offer.PetName) >= 1
    elseif offer.Kind == "MachineSkin" then
        return Game.Inventory.GetMachineSkinsFree(LocalPlayer) >= 1
    elseif offer.Kind == "Aura" then
        return Modules.Pets:FreeSlots() >= 1
    end
    return true
end

function Modules.CandyShop:Pick()
    for _, id in Game.CandyShop.ORDER do
        local offer = Game.CandyShop.Get(id)
        local bought = LocalPlayer:GetAttribute(Game.CandyShop.AttributeName(id)) or 0
        local mayTry = os.clock() >= (self.RetryAt[id] or 0) and self.Refused[id] ~= self:StockKey()
        local isWanted = self.Selected[self:TitleOf(offer)] and mayTry and bought < offer.Stock
        if isWanted and self:IsInStock(id) and self:Balance() >= offer.Cost then
            if self:HasRoomFor(offer) then
                return offer
            end
            self.Status = `{offer.Name}: {CANDY.Reasons.Full}`
        end
    end
    return nil
end

function Modules.CandyShop:Buy()
    local offer = self:Pick()
    if not offer then
        return
    end
    local answer = Modules.Machines:TravelTo(Game.CandyShop.GYM_NAME)
        and Game:Remote("RF", Game.CandyShop.REMOTE):InvokeServer(offer.Id)
    local reason = type(answer) == "table" and answer.Reason
    if type(answer) == "table" and answer.Ok then
        self.Status = offer.Name
    elseif CANDY.Reasons[reason] then
        self.Refused[offer.Id] = self:StockKey()
        self.Status = `{offer.Name}: {CANDY.Reasons[reason]}`
    else
        self.RetryAt[offer.Id] = os.clock() + CANDY.RetrySeconds
    end
    task.wait(CANDY.ActionPause)
end

function Modules.CandyShop:RestockIn()
    return math.max((self.State:GetAttribute(Game.CandyShop.RESTOCK_AT_ATTRIBUTE) or 0) - workspace:GetServerTimeNow(), 0)
end

if Modules.CandyShop.State then
    Modules.CandyShop.Job = Modules.Control:Add({
        Name = "Auto Candy Cane Shop",
        Priority = Modules.Control.Priority.Quest + 0.7,
        Interval = 0.1,
        ReturnsHome = true,
        Ready = function()
            return Modules.CandyShop:Pick() ~= nil
        end,
        Run = function()
            Modules.CandyShop:Buy()
        end,
    })
end

local KEYWORDS = {
    ["Stats"] = "start, home, main, overview, dashboard",
    ["Preferences"] = "settings, options, display, visual",
    ["Status"] = "running, active, info",
    ["Last Problem"] = "error, bug, issue, not working",
    ["Your Stats"] = "statistics, gains, progress, profile",
    ["Data Ping"] = "latency, lag, delay, connection, ms",
    ["Show Full Numbers"] = "exact, long numbers, digits, abbreviation",
    ["Show Calculations"] = "pace, per hour, per day, per second, speed, rate, calculator",
    ["Reset Gains"] = "clear, restart, session",
    ["Performance"] = "anti lag, no lag, lag, fps, boost, faster, smooth, optimize",
    ["Simple Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, potato, shadows, particles, optimize",
    ["Smart Anti Lag"] = "performance mode, anti lag, no lag, lag, fps boost, low graphics, culling, memory, ram, memory leak, sky, optimize",
    ["Blackscreen"] = "turn off 3d view, anti lag, lag, fps, black screen, white screen, disable rendering, afk, battery",
    ["Privacy"] = "hide, streamer mode, anonymous",
    ["Hide Name"] = "streamer mode, username, anonymous, name tag",
    ["Hide Stats"] = "streamer mode, leaderboard, player list",
    ["Time of Day"] = "day, night, sun, moon, dark, weather",
    ["Hide My Pets"] = "remove pets, invisible, lag, anti lag",
    ["Hide Other Pets"] = "remove pets, invisible, lag, anti lag",
    ["Hide Pop-ups"] = "numbers, notifications, effects, lag, anti lag",
    ["Show Clan Tag"] = "clan name, hide clan, overhead",
    ["Skip Rebirth Animation"] = "cutscene, faster rebirth, no animation",
    ["Block Rebirths"] = "stop rebirth, no rebirth, disable rebirth, prevent, accident",
    ["Remove Ads"] = "advertisement, limited stock, bundle, podium, billboard, update sign",
    ["Mute Sounds"] = "music, audio, volume, silent, quiet, noise",
    ["Farming"] = "automation, training, train, workout, lift, gym, auto farm",
    ["Machines"] = "equipment, bench press, squat, deadlift, pullup, boulder",
    ["Gym"] = "place, area, island, location",
    ["Exercise"] = "bench press, squat, deadlift, pullup, boulder, workout",
    ["Auto Training"] = "auto train, auto lift, auto gym, auto strength, auto farm, afk",
    ["Tool"] = "weight, pushups, situps, handstands, dumbbell",
    ["Auto Tool"] = "auto weight, auto lift, auto pushups, auto situps, auto handstands",
    ["Durability"] = "health, hp, defense, endurance",
    ["Rock"] = "stone, punch, durability",
    ["Auto Rock"] = "auto punch, auto durability, stone, rock farm, fast punch",
    ["Agility"] = "speed, run, running",
    ["Auto Treadmill"] = "auto agility, auto run, running, speed",
    ["Gym Mastery"] = "level, achievement, progress",
    ["Auto Mastery"] = "auto level, mastery farm",
    ["Upgrades"] = "shop, buy, purchase, store",
    ["Keep Rebirths"] = "reserve, save, minimum, limit",
    ["Zero Degrees Upgrades"] = "ice, snow, frost, shop",
    ["Buy Upgrades"] = "auto buy, auto upgrade, shop, purchase",
    ["Ultimates"] = "abilities, skills, perks",
    ["Buy Ultimates"] = "auto buy, auto ultimate, shop, purchase",
    ["Fast Farming (Perk Pets)"] = "farm, auto farm, grind, afk, packs",
    ["Rebirths"] = "rebirth, prestige, reset",
    ["Rebirth Pets"] = "pets, packs, tribal overlord, rebirth packs, slots",
    ["Rebirth Auras"] = "auras, omega ascension, mothership reactor, slots",
    ["Stop at Rebirths"] = "target, goal, limit, maximum",
    ["Auto Rebirth"] = "automatic rebirth, normal rebirth, prestige, auto farm",
    ["Fast Rebirth"] = "auto rebirth, quick rebirth, rebirth farm, rebirth packs, rebirth auras, prestige, auto farm",
    ["Strength"] = "power, muscle, damage",
    ["Pet Rep Speed"] = "swift samurai, boost",
    ["Rep Speed"] = "reps per second, rps, speed, fast rep, limit, lag",
    ["Best Pets"] = "equip best, auto equip, swift samurai, packs",
    ["Fast Strength"] = "strength farm, fast rep, auto farm, auto lift, grind",
    ["Equip Best Pets"] = "strongest pets, strength pets, rep speed, swift samurai, packs",
    ["Killing"] = "combat, fight, kill, pvp, attack",
    ["Auto Kill"] = "autokill, kill all, kill everyone, kill farm, auto punch, pvp, target kill",
    ["Fighting"] = "current target, enemy, victim",
    ["You Can Kill"] = "killable, weak players, one hit",
    ["Targets"] = "kill all, target, karma, good, evil, bad",
    ["Most Hits per Player"] = "one hit, one shot, punches, strong players, limit",
    ["Watch Targets"] = "camera, spectate, view",
    ["Player Lists"] = "whitelist, blacklist, kill list, friends",
    ["Whitelist"] = "protect, safe, ignore, friends, exclude",
    ["Kill List"] = "target kill, blacklist, enemies, hunt",
    ["Whitelist Friends"] = "protect friends, whitelist friends, ignore friends, safe",
    ["Kill Aura"] = "killaura, death ring, range, near, nearby, radius",
    ["Radius"] = "range, distance, size",
    ["Show Ring"] = "death ring, circle, range",
    ["Follow"] = "stick, attach, teleport, loop tp",
    ["Player"] = "target, user, choose",
    ["Teleport to Player"] = "stick to player, attach, loop teleport, goto, tp to player",
    ["Combat Pets"] = "equip, best pets",
    ["Equip Best Damage Pets"] = "wild wizard, chaos sorcerer, strongest pets, dmg",
    ["Equip Best Health Pets"] = "mighty monster, small fry, hp, tank, life",
    ["Brawl"] = "arena, event",
    ["Auto Brawl"] = "join brawl, brawl farm, win brawl, arena, event",
    ["Server Hop"] = "serverhop, change server, switch server, rejoin, new server",
    ["Join Random Server"] = "server hop, serverhop, change server, new server",
    ["Join Small Server"] = "server hop, serverhop, empty server, few players, low players",
    ["Protection"] = "safe, safety, defense, god mode",
    ["No Knockback"] = "anti push, anti knockback, throw",
    ["Lock Position"] = "freeze, lock, anchor, stay, lock position",
    ["Walk on Water"] = "jesus, sea, ocean, swim, float",
    ["Bosses"] = "boss, raid, boss farm",
    ["Auto Boss"] = "boss farm, kill boss, boss fight, raid, auto dodge, afk boss",
    ["Boss"] = "current boss, enemy, raid",
    ["Health"] = "hp, life, health bar",
    ["Next Boss"] = "timer, countdown, spawn, when",
    ["Max Size and Speed"] = "big, giant, fast, run, dodge, size 12",
    ["Kill Method"] = "walk, fly, hover, float, air, mode, style, dodge",
    ["Best Boss Pets"] = "equip best, boss damage, auto equip",
    ["Open Chests"] = "loot, rewards, collect, claim",
    ["Christmas Bosses"] = "cookie crusher, yeti, krampus, winter, event",
    ["Power"] = "christmas power, damage, candy",
    ["Longest Fight"] = "time, limit, minutes, duration",
    ["Train up required Christmas Power"] = "christmas gym, power farm, auto train, winter",
    ["Discord Messages"] = "webhook, alert, notification, log",
    ["Webhook Link"] = "discord, url, alert, notification",
    ["Messages"] = "alerts, notifications, log",
    ["Enabled"] = "discord, webhook, turn on, activate",
    ["Send Test Message"] = "try, check, webhook",
    ["Quests"] = "missions, tasks, daily, weekly, story, enchant, clan",
    ["Auto Quest"] = "quest farm, missions, tasks, story, daily, weekly",
    ["Auto Collect"] = "claim, quest rewards, loot, daily reward, free gifts",
    ["Kill Players"] = "kill quests, brawl quests, pvp",
    ["Rebirth"] = "rebirth quests",
    ["Spend Gems"] = "hatch quests, evolve quests, crystals",
    ["Pets"] = "eggs, crystals, hatch, evolve, auras",
    ["Crystals"] = "eggs, hatch, open, summon",
    ["Hatching"] = "eggs, status, opened",
    ["Price"] = "cost, gems",
    ["Crystal"] = "egg, blue, green, frost, mythical, inferno, legends, jungle, industrial",
    ["Auto Sell"] = "delete, trash, remove pets, filter",
    ["Auto Hatch"] = "auto egg, auto open, open crystals, triple hatch, hatch pets",
    ["Pet Shop"] = "buy, store, purchase, gems",
    ["Pets and Auras"] = "buy pets, buy auras, power ups",
    ["Auto Buy"] = "auto purchase, buy pets, buy auras, shop",
    ["Evolve"] = "merge, combine, upgrade pets, fuse",
    ["Evolve these"] = "merge, combine, pets, auras",
    ["Auto Evolve"] = "auto merge, combine, craft, upgrade pets, fuse",
    ["Enchant"] = "enchantment, reroll, machine",
    ["Spins"] = "free spin, enchant spins, reroll",
    ["Enchants"] = "might, fortitude, swiftness, ferocity, juggernaut, frenzy, endurance",
    ["Minimum Tier"] = "level, rarity, stop at",
    ["Auto Enchant"] = "auto spin, reroll, enchantment, free spin",
    ["Equip Best Boss Pets"] = "boss damage, raid",
    ["Trade"] = "give, gift, send pets, transfer",
    ["Give to"] = "player, partner, alt, friend",
    ["Give these"] = "pets, send, gift",
    ["Auto Trade"] = "give pets, transfer, send pets, alt account",
    ["Boosts"] = "eggs, shakes, bars, potions, protein egg, consumables, eat, drink",
    ["Jungle Captains"] = "jungle captain, protein egg, tropical shake, generator, egg farm",
    ["Use these"] = "boosts, eggs, shakes, bars, momentum, xp elixir",
    ["Amount at once"] = "1x, 5x, 10x, how many, bulk",
    ["Eat All"] = "eat all, drink all, spam, empty, consume everything",
    ["Auto Eat"] = "eat, drink, boost eater, protein egg, shakes, bars",
    ["Gift Boosts"] = "give eggs, give shakes, egg gifter, shake gifter, send",
    ["Gift to"] = "player, friend, alt",
    ["Gift these"] = "protein egg, tropical shake, boosts",
    ["Send Gifts"] = "give, egg gifter, shake gifter, start gifting",
    ["Rewards"] = "chests, gifts, codes, spin, free, daily",
    ["Free Rewards"] = "collect, claim, daily, gifts, chests",
    ["Daily Reward"] = "streak, login, every day, claim",
    ["Free Gifts"] = "playtime, claim, presents",
    ["Gym Chests"] = "golden chest, enchanted chest, jungle chest, gems, group reward",
    ["Auto Chests"] = "collect chests, open chests, gems, 6 hours, group reward",
    ["Codes"] = "promo, redeem, secret, free gems",
    ["Open Codes"] = "unused codes, new codes",
    ["Redeem All Codes"] = "use codes, promo, secret codes, free gems",
    ["Fortune Wheel"] = "spin, lucky wheel, luck",
    ["Wheel Spins"] = "free spins, luck",
    ["Auto Spin"] = "fortune wheel, lucky wheel, luck",
    ["Events"] = "brawl, christmas, halloween",
    ["Northern Lights"] = "aurora, mutation, star, hourly event",
    ["Next Event"] = "timer, countdown, when",
    ["Last Result"] = "aurora, mutation, luck",
    ["Auto Northern Lights"] = "aurora, mutation, star machine, event",
    ["Candy Cane Shop"] = "christmas shop, restock, winter",
    ["Candy Canes"] = "christmas currency, balance",
    ["Last Purchase"] = "christmas shop, bought, result",
    ["Next Restock"] = "timer, countdown, stock",
    ["Buy these"] = "christmas shop, offers, aura, pet, skin",
    ["Auto Candy Cane Shop"] = "auto buy, christmas shop, restock",
    ["Teleport"] = "tp, travel, islands, places, warp",
    ["Gyms"] = "tp, travel, warp, islands",
    ["Islands"] = "tp, spawn, start, warp",
    ["Crystals and NPCs"] = "tp, quest giver, eggs, hatch",
    ["Go to Crystal"] = "tp, teleport, egg",
    ["NPC"] = "quest giver, character",
    ["Go to NPC"] = "tp, teleport, quest giver",
    ["Go to Enchant Machine"] = "tp, teleport, enchantment",
    ["Spectate"] = "players, watch, camera, view, follow, stats, people",
    ["Go to Player"] = "tp, teleport",
    ["Fight"] = "hits, damage, health, kill",
    ["Damage"] = "strength, punch, attack",
    ["Hits to kill them"] = "punches, one shot, killable",
    ["Hits to kill you"] = "danger, strong, one shot",
    ["Their Stats"] = "inspect, view stats, strength, rebirths",
    ["Settings"] = "options, configuration",
    ["Connection"] = "internet, server, disconnect",
    ["Auto Reconnect"] = "rejoin, auto rejoin, disconnect, kicked, anti afk",
    ["Private Server Link"] = "vip server, ps link, rejoin",
    ["Info"] = "about, credits, help, support, discord, contact",
    ["Made by"] = "credits, creator, developer, owner, team",
    ["Version"] = "update, changelog",
    ["Copy Discord Invite"] = "support, help, ticket, server, contact",
    ["Copy GitHub Link"] = "source code, open source, repository",
}

local Window = Library:CreateWindow({
    Title = "Silence",
    Description = `Muscle Legends V{VERSION}`,
    Keywords = KEYWORDS,
    Folder = "MuscleLegends",
    ToggleKey = Enum.KeyCode.RightShift,
    Greetings = TextsLoaded and Texts.Greetings or nil,
    Translations = LINKS.Root .. "Scripts/MuscleLegends/Languages/{}.json",
})

if Script.Destroyed then
    Window:Destroy()
    return
end

for name, module in Modules do
    Script[name] = module
end
Script.Window = Window

Modules.Display:Remember()

local RESTORE_TIMEOUT = 5

function Script:Shutdown()
    Window:Destroy()
    Modules.Control.Watcher:Clean()
    Modules.Control:Halt()
    Root:Close()
    Modules.Errors:Guard("Cleanup", Modules.Display.Restore, Modules.Display)
    Modules.Errors:Guard("Cleanup", Modules.Control.ReturnToOrigin, Modules.Control)
    Modules.Control.Home = nil
    Modules.Body:Restore()
    waitUntil(RESTORE_TIMEOUT, function()
        return Modules.Body.Original == nil or not Modules.Body:CanRestore()
    end)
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
Modules.Body:Adopt()

Modules.Tracker:Start()
Modules.Protection:StartAntiAfk()
Root:Add(function()
    Modules.Farming:DropMachinePets()
end)
Root:Loop("Boost Changes", 0.25, function()
    Modules.Tracker:WatchBoosts()
end)
Root:Loop("Machine Pets", 0.5, function()
    Modules.Farming:WatchMachine()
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
        Title = "Stats",
        Icon = "chart-column",
        Color = COLORS.Blue,
    },
    {
        Title = "Preferences",
        Icon = "sliders-horizontal",
        Color = COLORS.Green,
    },
    {
        Title = "Farming",
        Flag = "Automation",
        Icon = "dumbbell",
        Color = COLORS.Orange,
    },
    {
        Title = "Fast Farming (Perk Pets)",
        Flag = "Fast Farming (Packs)",
        Icon = "zap",
        Color = COLORS.Yellow,
    },
    {
        Title = "Killing",
        Icon = "swords",
        Color = COLORS.Red,
    },
    {
        Title = "Bosses",
        Icon = "skull",
        Color = COLORS.Purple,
        NeedsWorld = true,
    },
    {
        Title = "Quests",
        Icon = "scroll-text",
        Color = COLORS.Orange,
        NeedsWorld = true,
    },
    {
        Title = "Pets",
        Icon = "paw-print",
        Color = COLORS.Cyan,
    },
    {
        Title = "Boosts",
        Icon = "cup-soda",
        Color = COLORS.Yellow,
    },
    {
        Title = "Rewards",
        Icon = "gift",
        Color = COLORS.Green,
    },
    {
        Title = "Events",
        Icon = "calendar-days",
        Color = COLORS.Purple,
        NeedsWorld = true,
    },
    {
        Title = "Teleport",
        Icon = "map-pin",
        Color = COLORS.Red,
        NeedsWorld = true,
    },
    {
        Title = "Spectate",
        Icon = "users",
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
        Flag = tab.Flag,
        Icon = tab.Icon,
        Color = tab.Color,
        Visible = not (tab.NeedsWorld and Game.InPlaza),
    })
end

if Game.IsLimited then
    Window:Notify({
        Title = "Silence",
        Text = "Your executor cannot use some features: bosses, enchants, gym mastery, upgrades and event shops.",
        Icon = "triangle-alert",
        Color = COLORS.Orange,
        Duration = 12,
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

local function keepFresh(dropdown, values)
    if table.concat(values, "\n") ~= table.concat(dropdown.Values, "\n") then
        dropdown:Refresh(values)
    end
end

local function setAmount(target, key, text, fallback)
    local amount = Modules.Format.Parse(text)
    if amount or text:match("^%s*$") then
        target[key] = amount or fallback
        return true
    end
    Window:Notify({
        Title = "Not a number",
        Text = "Write it like 5000, 10K or 1.5M.",
        Icon = "triangle-alert",
        Color = COLORS.Red,
    })
    return false
end

do
    local StatusSection = Tabs.Stats:Section({
        Title = "Status",
    })
    local RunningLabel = StatusSection:Label({
        Title = "Running",
        Icon = "play",
        Color = COLORS.Green,
    })
    local WaitingLabel = StatusSection:Label({
        Title = "Waiting",
        Icon = "clock",
        Color = COLORS.Orange,
    })
    local RuntimeLabel = StatusSection:Label({
        Title = "Runtime",
        Icon = "timer",
        Color = COLORS.Blue,
    })
    local ProblemLabel = StatusSection:Label({
        Title = "Last Problem",
        Description = "Click to copy it, then report it on Discord.",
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
    local PingLabel = StatsSection:Label({
        Title = "Data Ping",
        Icon = "activity",
        Color = COLORS.Cyan,
        Visible = false,
    })
    for _, stat in Modules.Tracker.Stats do
        stat.Label = StatsSection:Label({
            Title = stat.Title,
            Icon = stat.Icon,
            Color = stat.Color,
        })
        stat.PaceLabel = StatsSection:Label({
            Title = `{stat.Title} Pace`,
            Icon = "trending-up",
            Color = stat.Color,
            Visible = false,
        })
    end
    StatsSection:Switch({
        Title = "Show Full Numbers",
        Description = "Format: 1.28k -> 1280",
        Icon = "hash",
        Color = COLORS.Gray,
        Save = true,
        Callback = function(enabled)
            Modules.Tracker.FullNumbers = enabled
        end,
    })
    Modules.Tracker.PaceSwitch = StatsSection:Switch({
        Title = "Show Calculations",
        Icon = "calculator",
        Color = COLORS.Green,
        Save = true,
        Callback = function(enabled)
            Modules.Tracker.ShowPace = enabled
        end,
    })
    StatsSection:Button({
        Title = "Reset Gains",
        Callback = function()
            Modules.Tracker:Reset()
        end,
    })

    local function showStats()
        for _, stat in Modules.Tracker.Stats do
            show(stat.Label, Modules.Tracker:Describe(stat))
        end
    end
    Root:Connect(Services.RunService.Heartbeat, function()
        if Modules.Tracker.FullNumbers and isShown(Tabs.Stats) then
            showStats()
        end
    end)
    refreshPage(Tabs.Stats, "Start Page", 0.5, function()
        local waiting = Modules.Control:Waiting()
        show(RunningLabel, Modules.Control.Current and Modules.Control.Current.Name or "Nothing")
        show(WaitingLabel, #waiting > 0 and table.concat(waiting, ", ") or "Nothing")
        show(RuntimeLabel, Modules.Format.Duration(os.clock() - Modules.Tracker.StartedAt))
        show(ProblemLabel, Modules.Errors.Last or "None")
        local isFastFarming = Modules.Farming.StrengthJob.Enabled or Modules.Farming.RebirthJob.Enabled
        PingLabel:SetVisible(isFastFarming == true)
        if isFastFarming then
            show(PingLabel, `{math.round(Modules.Reps:Ping())} ms`)
        end
        showStats()
        for _, stat in Modules.Tracker.Stats do
            local pace = Modules.Tracker.ShowPace and Modules.Tracker:Pace(stat)
            stat.PaceLabel:SetVisible(pace ~= nil and pace ~= false)
            if pace then
                show(stat.PaceLabel, pace)
            end
        end
    end)
end

do
    local WorldSection = Tabs.Preferences:Section({
        Title = "World",
    })
    WorldSection:Dropdown({
        Title = "Time of Day",
        Icon = "sun-moon",
        Color = COLORS.Yellow,
        Default = "Original",
        Values = {
            "Original",
            "Day",
            "Night",
        },
        Save = true,
        Callback = function(name)
            Modules.Display:SetTimeOfDay(name)
        end,
    })
    local OwnPetsSwitch = WorldSection:Switch({
        Title = "Hide My Pets",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Default = Modules.Display:AreOwnPetsHidden(),
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetOwnPetsHidden(hidden)
        end,
    })
    WorldSection:Switch({
        Title = "Hide Other Pets",
        Icon = "paw-print",
        Color = COLORS.Purple,
        Default = Modules.Display:AreOtherPetsHidden(),
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetOtherPetsHidden("Hide Other Pets", hidden)
        end,
    })
    local PopupsSwitch = WorldSection:Switch({
        Title = "Hide Pop-ups",
        Icon = "message-circle",
        Color = COLORS.Blue,
        Default = not Modules.Display:IsOptionOn("Popups"),
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetOption("Popups", not hidden)
        end,
    })
    local ClanTagSwitch = WorldSection:Switch({
        Title = "Show Clan Tag",
        Icon = "tag",
        Color = COLORS.Orange,
        Default = Modules.Display:IsOptionOn("ClanTag"),
        Save = true,
        Callback = function(shown)
            Modules.Display:SetOption("ClanTag", shown)
        end,
    })
    local function followGame(switch, attribute, key, default, isInverted, read)
        if switch:GetSaved() ~= nil then
            Modules.Display.Before[key] = default
        end
        Root:Connect(LocalPlayer:GetAttributeChangedSignal(attribute), function()
            local value = read()
            if value ~= switch.Value then
                Modules.Display.Before[key] = value ~= isInverted
                switch:Set(value, true)
                switch:SaveNow()
            end
        end)
    end
    local function followOption(switch, key, isInverted)
        local option = GAME_OPTIONS[key]
        followGame(switch, option.Attribute, key, option.Default, isInverted, function()
            return Modules.Display:IsOptionOn(key) ~= isInverted
        end)
    end
    followGame(OwnPetsSwitch, "PetsVisible", "OwnPets", false, false, function()
        return Modules.Display:AreOwnPetsHidden()
    end)
    followOption(PopupsSwitch, "Popups", true)
    followOption(ClanTagSwitch, "ClanTag", false)
    if Game.RebirthAnimation and Game.RebirthAnimation.SettingEnabled then
        local AnimationSwitch = WorldSection:Switch({
            Title = "Skip Rebirth Animation",
            Icon = "fast-forward",
            Color = COLORS.Green,
            Default = Modules.Display:IsOptionOn("SkipRebirth"),
            Save = true,
            Callback = function(skipped)
                Modules.Display:SetOption("SkipRebirth", skipped)
            end,
        })
        followOption(AnimationSwitch, "SkipRebirth", false)
    end
    WorldSection:Switch({
        Title = "Block Rebirths",
        Icon = "ban",
        Color = COLORS.Red,
        Save = true,
        Callback = function(blocked)
            Modules.Farming:SetRebirthsBlocked(blocked)
        end,
    })

    local AdsSwitch = WorldSection:Switch({
        Title = "Remove Ads",
        Description = "Hides Limited Stock, bundles and ad boards",
        Icon = "megaphone-off",
        Color = COLORS.Orange,
        Default = true,
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetAdsHidden(hidden)
        end,
    })
    if AdsSwitch:GetSaved() ~= false then
        Modules.Display:SetAdsHidden(true)
    end
    WorldSection:Switch({
        Title = "Mute Sounds",
        Icon = "volume-x",
        Color = COLORS.Red,
        Save = true,
        Callback = function(muted)
            Modules.Display:SetSoundsMuted(muted)
        end,
    })

    local PerformanceSection = Tabs.Preferences:Section({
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
    PerformanceSection:Switch({
        Title = "Blackscreen",
        Description = "Disables 3D rendering",
        Icon = "monitor-off",
        Color = COLORS.Purple,
        Flag = false,
        Callback = function(disabled)
            Modules.Display:SetRenderingDisabled(disabled)
        end,
    })

    local PrivacySection = Tabs.Preferences:Section({
        Title = "Privacy",
        Description = "These features allow you to take screenshots/recs without leaking anything (avoid ban)",
    })
    PrivacySection:Switch({
        Title = "Hide Name",
        Icon = "eye-off",
        Color = COLORS.Gray,
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetNameHidden(hidden)
        end,
    })
    PrivacySection:Switch({
        Title = "Hide Stats",
        Icon = "chart-no-axes-column",
        Color = COLORS.Gray,
        Save = true,
        Callback = function(hidden)
            Modules.Display:SetStatsHidden(hidden)
        end,
    })
end

function Modules.Farming:WarnIfBlocked()
    if self.BlocksRebirths then
        Window:Notify({
            Title = "Block Rebirths",
            Text = "You will not rebirth while this is on. You can turn it off in Preferences.",
            Icon = "triangle-alert",
            Color = COLORS.Orange,
            Duration = 8,
        })
    end
end

do
    local RebirthSection = Tabs.Farming:Section({
        Title = "Rebirths",
    })
    RebirthSection:Textbox({
        Title = "Stop at Rebirths",
        Icon = "target",
        Color = COLORS.Red,
        Placeholder = "Never",
        Callback = function(text)
            setAmount(Modules.Farming, "AutoTarget", text)
        end,
    })
    Modules.Farming.AutoRebirthSwitch = RebirthSection:Switch({
        Title = "Auto Rebirth",
        Icon = "refresh-cw",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Farming:SetAutoRebirth(enabled)
            if enabled then
                Modules.Farming:WarnIfBlocked()
            end
        end,
    })

    local MachineSection = Tabs.Farming:Section({
        Title = "Machines",
        Visible = not Game.InPlaza,
    })
    MachineSection:Dropdown({
        Title = "Gym",
        Icon = "map-pin",
        Color = COLORS.Red,
        Values = Modules.Machines:ListBy("Gym", PLACES.AnyGym),
        Default = PLACES.AnyGym,
        Callback = function(gym)
            Modules.Training.Gym = gym
        end,
    })
    MachineSection:Dropdown({
        Title = "Exercise",
        Icon = "dumbbell",
        Color = COLORS.Orange,
        Values = Modules.Machines:ListBy("Exercise", PLACES.AnyExercise),
        Default = PLACES.AnyExercise,
        Callback = function(exercise)
            Modules.Training.Exercise = exercise
        end,
    })
    MachineSection:Switch({
        Title = "Auto Training",
        Icon = "biceps-flexed",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Training.MachineJob, enabled)
        end,
    })

    local ToolSection = Tabs.Farming:Section({
        Title = "Tools",
    })
    local ToolDropdown = ToolSection:Dropdown({
        Title = "Tool",
        Icon = "hand",
        Color = COLORS.Orange,
        Values = {TRAINING.BestTool},
        Default = TRAINING.BestTool,
        Callback = function(tool)
            Modules.Training.Tool = tool
        end,
    })
    ToolSection:Switch({
        Title = "Auto Tool",
        Icon = "repeat",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Training.ToolJob, enabled)
        end,
    })

    local function refreshTools()
        local names = {TRAINING.BestTool}
        for _, tool in Modules.Training:Tools() do
            table.insert(names, tool.Title)
        end
        ToolDropdown:Refresh(names)
    end

    Root:Spawn(function()
        task.wait(2)
        Modules.Errors:Guard("Tools", refreshTools)
    end)
    Root:Connect(Modules.Character.Spawned.Event, function()
        task.wait(2)
        Modules.Errors:Guard("Tools", refreshTools)
    end)

    local rockTitles = {TRAINING.BestRock}
    for _, rock in Modules.Training:Rocks() do
        table.insert(rockTitles, rock.Title)
    end

    local RockSection = Tabs.Farming:Section({
        Title = "Durability",
        Visible = not Game.InPlaza,
    })
    RockSection:Dropdown({
        Title = "Rock",
        Icon = "mountain",
        Color = COLORS.Gray,
        Values = rockTitles,
        Default = TRAINING.BestRock,
        Callback = function(rock)
            Modules.Training.Rock = rock
        end,
    })
    RockSection:Switch({
        Title = "Auto Rock",
        Icon = "shield",
        Color = COLORS.Blue,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Training.RockJob, enabled)
        end,
    })

    local AgilitySection = Tabs.Farming:Section({
        Title = "Agility",
        Visible = not Game.InPlaza,
    })
    AgilitySection:Switch({
        Title = "Auto Treadmill",
        Icon = "zap",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Training.TreadmillJob, enabled)
        end,
    })

    local MasterySection = Tabs.Farming:Section({
        Title = "Gym Mastery",
        Visible = not Game.InPlaza,
        Description = "All Masteries maxed: +50% Strength",
    })
    local MasteryLabel = MasterySection:Label({
        Title = "Next",
        Icon = "trophy",
        Color = COLORS.Yellow,
    })
    MasterySection:Switch({
        Title = "Auto Mastery",
        Icon = "trophy",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Training.MasteryJob, enabled)
        end,
    })

    local ShopSection = Tabs.Farming:Section({
        Title = "Upgrades",
    })
    ShopSection:Textbox({
        Title = "Keep Rebirths",
        Icon = "piggy-bank",
        Color = COLORS.Green,
        Placeholder = "0",
        Callback = function(text)
            setAmount(Modules.Shop, "Reserve", text, 0)
        end,
    })
    ShopSection:Dropdown({
        Title = "Zero Degrees Upgrades",
        Icon = "snowflake",
        Color = COLORS.Cyan,
        Values = Modules.Shop:UpgradeNames(),
        Multi = true,
        Callback = function(names)
            Modules.Shop.Upgrades = names
        end,
    })
    ShopSection:Switch({
        Title = "Buy Upgrades",
        Icon = "shopping-cart",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Shop:SetUpgrades(enabled)
        end,
    })
    ShopSection:Dropdown({
        Title = "Ultimates",
        Icon = "crown",
        Color = COLORS.Purple,
        Values = Modules.Shop:UltimateNames(),
        Multi = true,
        Callback = function(names)
            Modules.Shop.Ultimates = names
        end,
    })
    ShopSection:Switch({
        Title = "Buy Ultimates",
        Icon = "shopping-cart",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Shop:SetUltimates(enabled)
        end,
    })

    refreshPage(Tabs.Farming, "Training Page", 1, function()
        show(MasteryLabel, Modules.Training:DescribeMastery())
    end)
end

function Modules.Farming:SetJob(job, enabled)
    local other = job == self.StrengthJob and self.RebirthJob or self.StrengthJob
    if not other.Enabled then
        self:ForgetStation()
    end
    Modules.Control:SetEnabled(job, enabled)
    if enabled then
        Modules.Tracker:RestartPace()
    end
    if enabled and not other.Enabled then
        self:FindStation()
    end
    if enabled and Modules.Tracker.PaceSwitch:GetSaved() == nil then
        Modules.Tracker.PaceSwitch:Set(true)
    end
end

do
    local RebirthSection = Tabs["Fast Farming (Perk Pets)"]:Section({
        Title = "Rebirths",
        Description = "You need Perk Pets, fast Rebirth switches between Rebirth and Rep Packs",
    })
    local PetsLabel = RebirthSection:Label({
        Title = "Rebirth Pets",
        Icon = "paw-print",
        Color = COLORS.Orange,
    })
    local AurasLabel = RebirthSection:Label({
        Title = "Rebirth Auras",
        Icon = "sparkles",
        Color = COLORS.Purple,
    })
    RebirthSection:Textbox({
        Title = "Stop at Rebirths",
        Icon = "target",
        Color = COLORS.Red,
        Placeholder = "Never",
        Callback = function(text)
            setAmount(Modules.Farming, "Target", text)
        end,
    })
    Modules.Farming.RebirthSwitch = RebirthSection:Switch({
        Title = "Fast Rebirth",
        Icon = "refresh-cw",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Farming:SetJob(Modules.Farming.RebirthJob, enabled)
            if enabled then
                Modules.Farming:WarnIfBlocked()
            end
        end,
    })

    local FarmingSection = Tabs["Fast Farming (Perk Pets)"]:Section({
        Title = "Strength",
        Description = "You also need Perk Pets, minimum 100% Rep Speed in total",
    })
    local RepSpeedLabel = FarmingSection:Label({
        Title = "Pet Rep Speed",
        Icon = "paw-print",
        Color = COLORS.Cyan,
    })
    FarmingSection:Slider({
        Title = "Rep Speed",
        Description = "Recommended: 295 - 305",
        Icon = "gauge",
        Color = COLORS.Purple,
        Min = 10,
        Max = 350,
        Step = 10,
        Fine = {
            Min = 295,
            Max = 305,
            Step = 1,
        },
        Default = Modules.Reps.Rate / Modules.Reps.PerStep,
        Callback = function(rate)
            Modules.Reps.Rate = rate * Modules.Reps.PerStep
            Modules.Tracker:RestartPace()
        end,
    })
    FarmingSection:Switch({
        Title = "Best Pets",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Default = true,
        Callback = function(enabled)
            Modules.Farming.UseBestPets = enabled
        end,
    })
    FarmingSection:Switch({
        Title = "Fast Strength",
        Icon = "zap",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Farming:SetJob(Modules.Farming.StrengthJob, enabled)
        end,
    })
    FarmingSection:Button({
        Title = "Equip Best Pets",
        Flag = false,
        Callback = function()
            Modules.Farming:EquipBest()
        end,
    })

    refreshPage(Tabs["Fast Farming (Perk Pets)"], "Rebirth Items", 2, function()
        show(PetsLabel, `{Modules.Pets:CountRebirth()}/{Modules.Pets:CountSlots()}`)
        show(AurasLabel, `{#Modules.Auras:Rebirthing()}/{Modules.Auras:Slots()}`)
    end)
    refreshPage(Tabs["Fast Farming (Perk Pets)"], "Fast Farming Page", 1, function()
        show(RepSpeedLabel, `{math.round(Game:RepSpeed() * 100)}%`)
    end)
end

do
    local ProtectionSection = Tabs.Killing:Section({
        Title = "Protection",
    })
    ProtectionSection:Switch({
        Title = "No Knockback",
        Icon = "shield",
        Color = COLORS.Blue,
        Callback = function(enabled)
            Modules.Protection:SetAntiFling(enabled)
        end,
    })
    ProtectionSection:Switch({
        Title = "Lock Position",
        Icon = "anchor",
        Color = COLORS.Purple,
        Callback = function(enabled)
            Modules.Protection:SetHoldPosition(enabled)
        end,
    })
    ProtectionSection:Switch({
        Title = "Walk on Water",
        Icon = "waves",
        Color = COLORS.Cyan,
        Callback = function(enabled)
            Modules.Protection:SetWalkOnWater(enabled)
        end,
    })

    local PetSection = Tabs.Killing:Section({
        Title = "Combat Pets",
        Visible = not Game.InPlaza,
    })
    PetSection:Button({
        Title = "Equip Best Damage Pets",
        Flag = false,
        Callback = function()
            Modules.Farming:EquipFor("Damage", "Health")
        end,
    })
    PetSection:Button({
        Title = "Equip Best Health Pets",
        Flag = false,
        Callback = function()
            Modules.Farming:EquipFor("Health", "Damage")
        end,
    })

    local KillSection = Tabs.Killing:Section({
        Title = "Auto Kill",
        Visible = not Game.InPlaza,
    })
    local TargetLabel = KillSection:Label({
        Title = "Fighting",
        Icon = "crosshair",
        Color = COLORS.Red,
    })
    local KillableLabel = KillSection:Label({
        Title = "You Can Kill",
        Icon = "users",
        Color = COLORS.Orange,
    })
    KillSection:Dropdown({
        Title = "Targets",
        Icon = "target",
        Color = COLORS.Red,
        Values = TARGET_GROUPS,
        Default = Modules.Combat.Group,
        Callback = function(group)
            Modules.Combat.Group = group
        end,
    })
    KillSection:Slider({
        Title = "Most Hits per Player",
        Icon = "hand",
        Color = COLORS.Orange,
        Min = 1,
        Max = 50,
        Step = 1,
        Default = Modules.Combat.MaxHits,
        Callback = function(hits)
            Modules.Combat.MaxHits = hits
        end,
    })
    KillSection:Switch({
        Title = "Watch Targets",
        Icon = "eye",
        Color = COLORS.Blue,
        Default = Modules.Combat.WatchTargets,
        Callback = function(enabled)
            Modules.Combat:SetWatchTargets(enabled)
        end,
    })
    KillSection:Switch({
        Title = "Auto Kill",
        Icon = "swords",
        Color = COLORS.Red,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Combat.KillJob, enabled)
        end,
    })

    local shownPlayers = {}
    local refreshPlayers

    local function showPlayers(labels)
        for _, label in labels do
            if not shownPlayers[label] then
                task.defer(refreshPlayers)
                return
            end
        end
    end

    local ListSection = Tabs.Killing:Section({
        Title = "Player Lists",
        Visible = not Game.InPlaza,
    })
    local WhitelistDropdown = ListSection:Dropdown({
        Title = "Whitelist",
        Icon = "shield",
        Color = COLORS.Green,
        Multi = true,
        Callback = function(labels)
            Modules.Combat.Whitelist = Modules.Combat:NamesOf(labels)
            showPlayers(labels)
        end,
    })
    local KillListDropdown = ListSection:Dropdown({
        Title = "Kill List",
        Icon = "skull",
        Color = COLORS.Purple,
        Multi = true,
        Callback = function(labels)
            Modules.Combat.KillList = Modules.Combat:NamesOf(labels)
            showPlayers(labels)
        end,
    })
    ListSection:Switch({
        Title = "Whitelist Friends",
        Icon = "hand-heart",
        Color = COLORS.Green,
        Default = Modules.Combat.ProtectFriends,
        Callback = function(enabled)
            Modules.Combat.ProtectFriends = enabled
        end,
    })

    local AuraSection = Tabs.Killing:Section({
        Title = "Kill Aura",
        Visible = not Game.InPlaza,
    })
    AuraSection:Slider({
        Title = "Radius",
        Icon = "radius",
        Color = COLORS.Orange,
        Min = 10,
        Max = 500,
        Step = 10,
        Default = Modules.Combat.Radius,
        Callback = function(radius)
            Modules.Combat.Radius = radius
        end,
    })
    AuraSection:Switch({
        Title = "Show Ring",
        Icon = "circle",
        Color = COLORS.Red,
        Default = Modules.Combat.ShowRing,
        Callback = function(enabled)
            Modules.Combat.ShowRing = enabled
            Modules.Combat:RefreshRing()
        end,
    })
    AuraSection:Switch({
        Title = "Kill Aura",
        Icon = "swords",
        Color = COLORS.Red,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Combat.AuraJob, enabled)
            Modules.Combat:RefreshRing()
        end,
    })

    local FollowSection = Tabs.Killing:Section({
        Title = "Follow",
        Visible = not Game.InPlaza,
    })
    local FollowDropdown = FollowSection:Dropdown({
        Title = "Player",
        Icon = "user",
        Color = COLORS.Blue,
        Callback = function(label)
            Modules.Combat.Followed = next(Modules.Combat:NamesOf({label}))
            Modules.Combat:CheckFollow()
            showPlayers({label})
        end,
    })
    FollowSection:Switch({
        Title = "Teleport to Player",
        Icon = "user-check",
        Color = COLORS.Cyan,
        Callback = function(enabled)
            Modules.Combat:SetFollow(enabled)
        end,
    })

    local ArenaSection = Tabs.Killing:Section({
        Title = "Brawl",
        Visible = not Game.InPlaza,
    })
    ArenaSection:Switch({
        Title = "Auto Brawl",
        Icon = "trophy",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Brawl.Job, enabled)
        end,
    })

    local function refreshPlayerList(dropdown)
        local chosen = dropdown.Multi and dropdown.Value or {dropdown.Value}
        local current = Modules.Combat:CurrentLabels(chosen)
        if table.concat(chosen) ~= table.concat(current) then
            dropdown:Set(dropdown.Multi and current or current[1], true)
        end
        local labels = Modules.Combat:PlayerLabels(current)
        for _, label in labels do
            shownPlayers[label] = true
        end
        dropdown:Refresh(labels)
    end

    function refreshPlayers()
        table.clear(shownPlayers)
        refreshPlayerList(WhitelistDropdown)
        refreshPlayerList(KillListDropdown)
        refreshPlayerList(FollowDropdown)
    end

    refreshPlayers()
    Root:Connect(Services.Players.PlayerAdded, refreshPlayers)
    Root:Connect(Services.Players.PlayerRemoving, function()
        task.defer(refreshPlayers)
    end)

    refreshPage(Tabs.Killing, "Combat Page", 0.5, function()
        show(TargetLabel, Modules.Combat:Describe())
        show(KillableLabel, Modules.Combat:DescribeKillable())
    end)

    local ServerSection = Tabs.Killing:Section({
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
end

do
    local BossSection = Tabs.Bosses:Section({
        Title = "Auto Boss",
    })
    local BossLabel = BossSection:Label({
        Title = "Boss",
        Icon = "skull",
        Color = COLORS.Purple,
    })
    local HealthLabel = BossSection:Label({
        Title = "Health",
        Icon = "heart",
        Color = COLORS.Red,
    })
    local NextLabel = BossSection:Label({
        Title = "Next Boss",
        Icon = "clock",
        Color = COLORS.Orange,
    })
    BossSection:Dropdown({
        Title = "Bosses",
        Icon = "list-checks",
        Color = COLORS.Purple,
        Values = Modules.Bosses:Titles(),
        Default = Modules.Bosses:Titles(),
        Multi = true,
        Callback = function(titles)
            table.clear(Modules.Bosses.Selected)
            for _, title in titles do
                Modules.Bosses.Selected[title] = true
            end
        end,
    })
    BossSection:Switch({
        Title = "Max Size and Speed",
        Icon = "maximize-2",
        Color = COLORS.Orange,
        Default = Modules.Bosses.GrowsBody,
        Callback = function(enabled)
            Modules.Bosses.GrowsBody = enabled
        end,
    })
    BossSection:Dropdown({
        Title = "Kill Method",
        Icon = "swords",
        Color = COLORS.Blue,
        Values = Modules.Bosses.Methods,
        Default = Modules.Bosses.Method,
        Callback = function(method)
            Modules.Bosses.Method = method
        end,
    })
    BossSection:Switch({
        Title = "Best Boss Pets",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Default = Modules.Bosses.UseBestPets,
        Callback = function(enabled)
            Modules.Bosses.UseBestPets = enabled
        end,
    })
    BossSection:Button({
        Title = "Equip Best Boss Pets",
        Flag = false,
        Callback = function()
            Modules.Farming:EquipFor("Boss", "Strength")
        end,
    })
    BossSection:Switch({
        Title = "Open Chests",
        Icon = "package-open",
        Color = COLORS.Yellow,
        Default = Modules.Bosses.OpensChests,
        Callback = function(enabled)
            Modules.Bosses.OpensChests = enabled
        end,
    })
    BossSection:Switch({
        Title = "Auto Boss",
        Icon = "swords",
        Color = COLORS.Red,
        Callback = function(enabled)
            Modules.Bosses:SetEnabled(enabled)
        end,
    })
    refreshPage(Tabs.Bosses, "Bosses Page", 0.5, function()
        local title, health = Modules.Bosses:DescribeTarget()
        show(BossLabel, title)
        show(HealthLabel, health)
        show(NextLabel, Modules.Bosses:DescribeNext())
    end)

    if Game.ChristmasBosses and Game.ChristmasBosses.ENABLED then
        local ChristmasSection = Tabs.Bosses:Section({
            Title = "Christmas Bosses",
        })
        local PowerLabel = ChristmasSection:Label({
            Title = "Power",
            Icon = "snowflake",
            Color = COLORS.Cyan,
        })
        ChristmasSection:Slider({
            Title = "Longest Fight",
            Icon = "timer",
            Color = COLORS.Orange,
            Min = 1,
            Max = 30,
            Step = 1,
            Suffix = " min",
            Default = Modules.Bosses.LongestFight,
            Callback = function(minutes)
                Modules.Bosses.LongestFight = minutes
            end,
        })
        ChristmasSection:Switch({
            Title = "Train up required Christmas Power",
            Icon = "dumbbell",
            Color = COLORS.Green,
            Callback = function(enabled)
                Modules.Control:SetEnabled(Modules.Bosses.PowerJob, enabled)
            end,
        })
        refreshPage(Tabs.Bosses, "Christmas Page", 0.5, function()
            show(PowerLabel, Modules.Bosses:DescribePower())
        end)
    end

    local DiscordSection = Tabs.Bosses:Section({
        Title = "Discord Messages",
        Description = "Create a webhook in your Discord channel settings and paste its link here.",
    })
    DiscordSection:Textbox({
        Title = "Webhook Link",
        Icon = "link",
        Color = COLORS.Blue,
        Placeholder = "https://discord.com/api/webhooks/...",
        Save = true,
        Callback = function(text)
            if not Modules.Webhook:SetLink(text) then
                Window:Notify({
                    Title = "Not a webhook link",
                    Text = "It starts with https://discord.com/api/webhooks/",
                    Icon = "triangle-alert",
                    Color = COLORS.Red,
                })
            end
        end,
    })
    DiscordSection:Dropdown({
        Title = "Messages",
        Icon = "message-circle",
        Color = COLORS.Purple,
        Values = Modules.Webhook.Kinds,
        Default = Modules.Webhook.Kinds,
        Multi = true,
        Save = true,
        Callback = function(kinds)
            Modules.Webhook.Messages = kinds
        end,
    })
    DiscordSection:Switch({
        Title = "Enabled",
        Icon = "power",
        Color = COLORS.Green,
        Save = true,
        Callback = function(enabled)
            Modules.Webhook:SetEnabled(enabled)
        end,
    })
    DiscordSection:Button({
        Title = "Send Test Message",
        Flag = false,
        Callback = function()
            Modules.Webhook:Send(nil, "Works 👍", nil, COLORS.Green)
        end,
    })
end

do
    local QuestSection = Tabs.Quests:Section({
        Title = "Quests",
    })
    local CurrentLabel = QuestSection:Label({
        Title = "Doing",
        Icon = "play",
        Color = COLORS.Green,
    })
    local KIND_LOOKS = {
        Daily = {
            Icon = "sun",
            Color = COLORS.Yellow,
        },
        Weekly = {
            Icon = "calendar-days",
            Color = COLORS.Blue,
        },
        Story = {
            Icon = "book-open",
            Color = COLORS.Purple,
        },
        Industrial = {
            Icon = "factory",
            Color = COLORS.Gray,
        },
        Enchant = {
            Icon = "sparkles",
            Color = COLORS.Cyan,
        },
    }
    local titles = {}
    local kindLabels = {}
    for _, kind in Modules.Quests.Kinds do
        table.insert(titles, kind.Title)
        local look = KIND_LOOKS[kind.Title]
        if look then
            kindLabels[kind.Title] = QuestSection:Label({
                Title = kind.Title,
                Icon = look.Icon,
                Color = look.Color,
            })
        end
    end

    local AutoSection = Tabs.Quests:Section({
        Title = "Auto Quest",
    })
    AutoSection:Dropdown({
        Title = "Quests",
        Icon = "list-checks",
        Color = COLORS.Blue,
        Values = titles,
        Default = titles,
        Multi = true,
        Callback = function(chosen)
            table.clear(Modules.Quests.Selected)
            for _, title in chosen do
                Modules.Quests.Selected[title] = true
            end
        end,
    })
    AutoSection:Switch({
        Title = "Auto Collect",
        Icon = "gift",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Quests.Collects = enabled
        end,
    })
    AutoSection:Switch({
        Title = "Auto Quest",
        Icon = "scroll-text",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Quests.Job, enabled)
        end,
    })

    local AllowedSection = Tabs.Quests:Section({
        Title = "Allowed",
        Description = "Quests that need these are skipped otherwise",
    })
    AllowedSection:Switch({
        Title = "Kill Players",
        Icon = "swords",
        Color = COLORS.Red,
        Callback = function(enabled)
            Modules.Quests.AllowsKills = enabled
        end,
    })
    AllowedSection:Switch({
        Title = "Spend Gems",
        Icon = "gem",
        Color = COLORS.Cyan,
        Callback = function(enabled)
            Modules.Quests.AllowsGems = enabled
        end,
    })
    AllowedSection:Switch({
        Title = "Rebirth",
        Icon = "refresh-cw",
        Color = COLORS.Orange,
        Callback = function(enabled)
            Modules.Quests.AllowsRebirths = enabled
        end,
    })

    Root:Loop("Quests", QUESTS.RefreshSeconds, function()
        Modules.Quests:Step()
    end)
    refreshPage(Tabs.Quests, "Quests Page", QUESTS.RefreshSeconds, function()
        show(CurrentLabel, Modules.Quests:DescribeCurrent())
        for title, label in kindLabels do
            show(label, Modules.Quests:DescribeKind(title))
        end
    end)
end

do
    local HatchSection = Tabs.Pets:Section({
        Title = "Crystals",
    })
    local HatchLabel = HatchSection:Label({
        Title = "Hatching",
        Icon = "egg",
        Color = COLORS.Green,
    })
    local PriceLabel = HatchSection:Label({
        Title = "Price",
        Icon = "gem",
        Color = COLORS.Cyan,
    })
    local SellDropdown
    HatchSection:Dropdown({
        Title = "Crystal",
        Icon = "gem",
        Color = COLORS.Purple,
        Values = Modules.Crystals:Names(),
        Callback = function(name)
            Modules.Crystals.Selected = name
            SellDropdown:Refresh(Modules.Crystals:Sellable(name))
            SellDropdown:Set(Modules.Crystals:Sold(name), true)
        end,
    })
    HatchSection:Dropdown({
        Title = "Amount",
        Icon = "layers",
        Color = COLORS.Blue,
        Values = CRYSTALS.Amounts,
        Default = CRYSTALS.Amounts[1],
        Callback = function(amount)
            Modules.Crystals.Amount = tonumber(amount:match("%d+"))
        end,
    })
    SellDropdown = HatchSection:Dropdown({
        Title = "Auto Sell",
        Icon = "trash-2",
        Color = COLORS.Red,
        Multi = true,
        Callback = function(titles)
            local crystal = Modules.Crystals.Selected
            if not crystal then
                return
            end
            Modules.Crystals.IsSaving = true
            local _, saved = Modules.Errors:Guard("Auto Sell", Modules.Crystals.SaveSold, Modules.Crystals, crystal, titles)
            Modules.Crystals.IsSaving = false
            if saved ~= true and Modules.Crystals.Selected == crystal then
                SellDropdown:Set(Modules.Crystals:Sold(crystal), true)
            end
        end,
    })
    HatchSection:Switch({
        Title = "Auto Hatch",
        Icon = "egg",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Crystals:SetHatching(enabled)
        end,
    })

    local BuySection = Tabs.Pets:Section({
        Title = "Pet Shop",
    })
    BuySection:Dropdown({
        Title = "Pets and Auras",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Values = Modules.PetShop:Titles(),
        Multi = true,
        Callback = function(titles)
            Modules.PetShop.Selected = selected(titles)
        end,
    })
    BuySection:Textbox({
        Title = "Amount of each",
        Icon = "hash",
        Color = COLORS.Blue,
        Placeholder = "Unlimited",
        Callback = function(text)
            if not setAmount(Modules.PetShop, "Limit", text, nil) then
                Modules.PetShop.Limit = 0
            end
        end,
    })
    Modules.PetShop.Switch = BuySection:Switch({
        Title = "Auto Buy",
        Icon = "shopping-cart",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.PetShop:SetBuying(enabled)
        end,
    })

    local EvolveSection = Tabs.Pets:Section({
        Title = "Evolve",
    })
    local EvolveDropdown = EvolveSection:Dropdown({
        Title = "Evolve these",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Values = Modules.Evolve:Titles({}),
        Multi = true,
        Callback = function(titles)
            Modules.Evolve.Selected = selected(titles)
        end,
    })
    EvolveSection:Switch({
        Title = "Auto Evolve",
        Icon = "circle-arrow-up",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Evolve:SetEvolving(enabled)
        end,
    })

    local EnchantSection = Tabs.Pets:Section({
        Title = "Enchant",
        Visible = not Game.InPlaza,
    })
    local SpinLabel = EnchantSection:Label({
        Title = "Spins",
        Icon = "refresh-cw",
        Color = COLORS.Green,
    })
    local LastSpinLabel = EnchantSection:Label({
        Title = "Last Spin",
        Icon = "sparkles",
        Color = COLORS.Purple,
    })
    local EnchantDropdown = EnchantSection:Dropdown({
        Title = "Enchant these",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Values = Modules.Enchant:PetNames({}),
        Multi = true,
        Callback = function(names)
            Modules.Enchant.Pets = selected(names)
        end,
    })
    EnchantSection:Dropdown({
        Title = "Enchants",
        Icon = "wand-sparkles",
        Color = COLORS.Purple,
        Values = Modules.Enchant:Names(),
        Multi = true,
        Callback = function(names)
            Modules.Enchant.Wanted = selected(names)
        end,
    })
    EnchantSection:Dropdown({
        Title = "Minimum Tier",
        Icon = "star",
        Color = COLORS.Yellow,
        Values = ENCHANT.Tiers,
        Default = ENCHANT.Tiers[Modules.Enchant.MinimumTier],
        Callback = function(tier)
            Modules.Enchant.MinimumTier = table.find(ENCHANT.Tiers, tier)
        end,
    })
    EnchantSection:Switch({
        Title = "Auto Enchant",
        Icon = "wand-sparkles",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Enchant.Job, enabled)
        end,
    })

    local TradeSection = Tabs.Pets:Section({
        Title = "Trade",
    })
    local TradeLabel = TradeSection:Label({
        Title = "Trading",
        Icon = "handshake",
        Color = COLORS.Green,
    })
    local PartnerDropdown = TradeSection:Dropdown({
        Title = "Give to",
        Icon = "users",
        Color = COLORS.Blue,
        Multi = true,
        Callback = function(labels)
            Modules.Trade.Partners = Modules.Combat:NamesOf(labels)
        end,
    })
    local GiftDropdown = TradeSection:Dropdown({
        Title = "Give these",
        Icon = "paw-print",
        Color = COLORS.Cyan,
        Multi = true,
        Callback = function(names)
            Modules.Trade.Pets = selected(names)
        end,
    })
    TradeSection:Textbox({
        Title = "Amount",
        Icon = "hash",
        Color = COLORS.Orange,
        Placeholder = "Unlimited",
        Callback = function(text)
            if not setAmount(Modules.Trade, "Limit", text, nil) then
                Modules.Trade.Limit = 0
            end
        end,
    })
    Modules.Trade.Switch = TradeSection:Switch({
        Flag = false,
        Title = "Auto Trade",
        Icon = "handshake",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Trade:SetTrading(enabled)
        end,
    })

    refreshPage(Tabs.Pets, "Pets Page", 1, function()
        show(HatchLabel, Modules.Crystals:Describe())
        show(PriceLabel, Modules.Crystals:DescribePrice())
        show(SpinLabel, Modules.Enchant:DescribeSpins())
        show(LastSpinLabel, Modules.Enchant.LastSpin or "None")
        show(TradeLabel, Modules.Trade:Describe())
    end)
    refreshPage(Tabs.Pets, "Pet Lists", 3, function()
        keepFresh(EvolveDropdown, Modules.Evolve:Titles(EvolveDropdown.Value))
        keepFresh(EnchantDropdown, Modules.Enchant:PetNames(EnchantDropdown.Value))
        keepFresh(GiftDropdown, Modules.Trade:Titles(GiftDropdown.Value))
        keepFresh(PartnerDropdown, Modules.Combat:PlayerLabels(PartnerDropdown.Value))
    end)
    Root:Loop("Quest Pets", CHORES.Interval, function()
        Modules.Quests:DoChore()
    end)
end

do
    local BoostSection = Tabs.Boosts:Section({
        Title = "Boosts",
    })
    local CaptainLabel = BoostSection:Label({
        Title = "Jungle Captains",
        Icon = "egg",
        Color = COLORS.Orange,
    })
    local ActiveLabel = BoostSection:Label({
        Title = "Active",
        Icon = "timer",
        Color = COLORS.Green,
    })
    local BoostDropdown = BoostSection:Dropdown({
        Title = "Use these",
        Icon = "cup-soda",
        Color = COLORS.Cyan,
        Values = Modules.Boosts:Usable({}),
        Multi = true,
        Callback = function(names)
            Modules.Boosts.Selected = selected(names)
        end,
    })
    BoostSection:Dropdown({
        Title = "Amount at once",
        Icon = "hash",
        Color = COLORS.Orange,
        Values = {
            "1x",
            "5x",
            "10x",
        },
        Default = "1x",
        Callback = function(amount)
            Modules.Boosts.Amount = tonumber(amount:match("%d+"))
        end,
    })
    BoostSection:Switch({
        Title = "Auto Eat",
        Icon = "zap",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Boosts:SetUsing(enabled)
        end,
    })
    BoostSection:Switch({
        Title = "Eat All",
        Icon = "flame",
        Color = COLORS.Red,
        Callback = function(enabled)
            Modules.Boosts:SetUsingAll(enabled)
        end,
    })

    local GiftSection = Tabs.Boosts:Section({
        Title = "Gift Boosts",
    })
    local GiftLabel = GiftSection:Label({
        Title = "Gifting",
        Icon = "gift",
        Color = COLORS.Green,
    })
    local PlayerDropdown = GiftSection:Dropdown({
        Title = "Gift to",
        Icon = "user",
        Color = COLORS.Blue,
        Flag = false,
        Values = Modules.Combat:PlayerLabels({}),
        Callback = function(label)
            Modules.Gifts.Partner = next(Modules.Combat:NamesOf({label}))
        end,
    })
    local ItemDropdown = GiftSection:Dropdown({
        Title = "Gift these",
        Icon = "cup-soda",
        Color = COLORS.Cyan,
        Flag = false,
        Values = Modules.Gifts:Names({}),
        Multi = true,
        Callback = function(names)
            Modules.Gifts.Items = selected(names)
        end,
    })
    GiftSection:Textbox({
        Title = "Amount of each",
        Icon = "hash",
        Color = COLORS.Orange,
        Flag = false,
        Placeholder = tostring(GIFTS.DefaultAmount),
        Callback = function(text)
            if not setAmount(Modules.Gifts, "Amount", text, GIFTS.DefaultAmount) then
                Modules.Gifts.Amount = 0
            end
        end,
    })
    Modules.Gifts.Switch = GiftSection:Switch({
        Title = "Send Gifts",
        Icon = "gift",
        Color = COLORS.Red,
        Flag = false,
        Callback = function(enabled)
            Modules.Gifts:SetGiving(enabled)
        end,
    })

    refreshPage(Tabs.Boosts, "Boosts Page", 1, function()
        show(CaptainLabel, Modules.Boosts:DescribeCaptains())
        show(ActiveLabel, Modules.Boosts:Describe())
        show(GiftLabel, Modules.Gifts.Status)
    end)
    refreshPage(Tabs.Boosts, "Boost Lists", 3, function()
        keepFresh(BoostDropdown, Modules.Boosts:Usable(BoostDropdown.Value))
        keepFresh(ItemDropdown, Modules.Gifts:Names(ItemDropdown.Value))
        keepFresh(PlayerDropdown, Modules.Combat:PlayerLabels({PlayerDropdown.Value}))
    end)
end

do
    local FreeSection = Tabs.Rewards:Section({
        Title = "Free Rewards",
    })
    local DailyLabel = FreeSection:Label({
        Title = "Daily Reward",
        Icon = "calendar-check",
        Color = COLORS.Green,
    })
    local GiftsLabel = FreeSection:Label({
        Title = "Free Gifts",
        Icon = "gift",
        Color = COLORS.Red,
    })
    local ChestsLabel = FreeSection:Label({
        Title = "Gym Chests",
        Visible = not Game.InPlaza,
        Icon = "package-open",
        Color = COLORS.Yellow,
    })
    FreeSection:Switch({
        Title = "Auto Collect",
        Icon = "hand-coins",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Rewards:SetCollecting(enabled)
        end,
    })
    FreeSection:Switch({
        Title = "Auto Chests",
        Visible = not Game.InPlaza,
        Icon = "package-open",
        Color = COLORS.Yellow,
        Callback = function(enabled)
            Modules.Rewards.RetryAt = {}
            Modules.Rewards.ChestMisses = {}
            Modules.Control:SetEnabled(Modules.Rewards.ChestJob, enabled)
        end,
    })

    local CodeSection = Tabs.Rewards:Section({
        Title = "Codes",
    })
    local CodeLabel = CodeSection:Label({
        Title = "Open Codes",
        Icon = "ticket",
        Color = COLORS.Orange,
    })
    CodeSection:Button({
        Title = "Redeem All Codes",
        Flag = false,
        Callback = function()
            local redeemed = Modules.Codes:Redeem()
            if not redeemed then
                return
            end
            Window:Notify({
                Title = "Codes",
                Text = redeemed > 0 and `{redeemed} redeemed.` or "No new codes right now.",
                Icon = "ticket",
                Color = COLORS.Orange,
            })
        end,
    })

    local WheelSection = Tabs.Rewards:Section({
        Title = "Fortune Wheel",
    })
    local WheelSpinsLabel = WheelSection:Label({
        Title = "Wheel Spins",
        Icon = "refresh-cw",
        Color = COLORS.Green,
    })
    local LastRewardLabel = WheelSection:Label({
        Title = "Last Reward",
        Icon = "sparkles",
        Color = COLORS.Purple,
    })
    WheelSection:Switch({
        Title = "Auto Spin",
        Icon = "ferris-wheel",
        Color = COLORS.Orange,
        Callback = function(enabled)
            Modules.Wheel:SetSpinning(enabled)
        end,
    })

    refreshPage(Tabs.Rewards, "Rewards Page", 1, function()
        show(DailyLabel, Modules.Rewards:DescribeDaily())
        show(GiftsLabel, Modules.Rewards:DescribeGifts())
        show(ChestsLabel, Modules.Rewards:DescribeChests())
        show(CodeLabel, tostring(#Modules.Codes:Open()))
        show(WheelSpinsLabel, tostring(Modules.Wheel:Spins()))
        show(LastRewardLabel, Modules.Wheel.LastReward or "None")
    end)
end

if Modules.Aurora.Event then
    local AuroraSection = Tabs.Events:Section({
        Title = Modules.Aurora.Event.DisplayName,
        Description = "1% chance for a permanent x1.25 Pet Mutation",
    })
    local AuroraLabel = AuroraSection:Label({
        Title = "Next Event",
        Icon = "moon-star",
        Color = COLORS.Cyan,
    })
    local ResultLabel = AuroraSection:Label({
        Title = "Last Result",
        Icon = "sparkles",
        Color = COLORS.Purple,
    })
    AuroraSection:Switch({
        Title = "Auto Northern Lights",
        Icon = "star",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.Control:SetEnabled(Modules.Aurora.Job, enabled)
        end,
    })
    refreshPage(Tabs.Events, "Northern Lights Page", 1, function()
        show(AuroraLabel, Modules.Aurora:Describe())
        show(ResultLabel, Modules.Aurora.Result or "None")
    end)
end

if Modules.CandyShop.State then
    local CandySection = Tabs.Events:Section({
        Title = Game.CandyShop.NAME,
    })
    local CandyLabel = CandySection:Label({
        Title = "Candy Canes",
        Icon = "candy-cane",
        Color = COLORS.Red,
    })
    local RestockLabel = CandySection:Label({
        Title = "Next Restock",
        Icon = "clock",
        Color = COLORS.Blue,
    })
    local PurchaseLabel = CandySection:Label({
        Title = "Last Purchase",
        Icon = "shopping-cart",
        Color = COLORS.Purple,
    })
    CandySection:Dropdown({
        Title = "Buy these",
        Icon = "shopping-cart",
        Color = COLORS.Orange,
        Values = Modules.CandyShop:Titles(),
        Multi = true,
        Callback = function(titles)
            Modules.CandyShop.Selected = selected(titles)
        end,
    })
    CandySection:Switch({
        Title = "Auto Candy Cane Shop",
        Icon = "candy-cane",
        Color = COLORS.Green,
        Callback = function(enabled)
            Modules.CandyShop.RetryAt = {}
            Modules.CandyShop.Refused = {}
            Modules.Control:SetEnabled(Modules.CandyShop.Job, enabled)
        end,
    })
    refreshPage(Tabs.Events, "Candy Cane Page", 1, function()
        show(CandyLabel, Modules.Format.Short(Modules.CandyShop:Balance()))
        show(RestockLabel, Modules.Format.Duration(Modules.CandyShop:RestockIn()))
        show(PurchaseLabel, Modules.CandyShop.Status or "None")
    end)
end

local function goTo(...)
    local success, hasArrived = Modules.Errors:Guard("Teleport", ...)
    if not success or not hasArrived then
        Window:Notify({
            Title = "Teleport",
            Text = "You can't get there right now.",
            Icon = "map-pin",
            Color = COLORS.Red,
        })
    end
end

do
    local GymSection = Tabs.Teleport:Section({
        Title = "Gyms",
    })
    for _, gym in Modules.Teleport:Gyms() do
        GymSection:Button({
            Title = gym.Title,
            Flag = false,
            Callback = function()
                goTo(Modules.Teleport.ToGym, Modules.Teleport, gym)
            end,
        })
    end

    local IslandSection = Tabs.Teleport:Section({
        Title = "Islands",
    })
    for _, island in GOTO.Islands do
        IslandSection:Button({
            Title = island.Title,
            Flag = false,
            Callback = function()
                goTo(Modules.Teleport.To, Modules.Teleport, CFrame.new(island.Position))
            end,
        })
    end

    local PlaceSection = Tabs.Teleport:Section({
        Title = "Crystals and NPCs",
    })
    local places = {
        {
            Title = "Crystal",
            Icon = "gem",
            Color = COLORS.Cyan,
            Folder = Folders.MapCrystals,
        },
        {
            Title = "NPC",
            Icon = "user-round",
            Color = COLORS.Orange,
            Folder = Folders.QuestCharacters,
        },
    }
    for _, place in places do
        PlaceSection:Dropdown({
            Title = place.Title,
            Icon = place.Icon,
            Color = place.Color,
            Flag = false,
            Values = Modules.Teleport:NamesIn(place.Folder),
            Callback = function(name)
                place.Choice = name
            end,
        })
        PlaceSection:Button({
            Title = `Go to {place.Title}`,
            Flag = false,
            Callback = function()
                if place.Choice then
                    goTo(Modules.Teleport.ToNamed, Modules.Teleport, place.Folder, place.Choice)
                end
            end,
        })
    end
    PlaceSection:Button({
        Title = "Go to Enchant Machine",
        Flag = false,
        Callback = function()
            goTo(Modules.Teleport.To, Modules.Teleport, CFrame.new(ENCHANT.Position + ENCHANT.Offset))
        end,
    })
end

do
    local PlayerSection = Tabs.Spectate:Section({
        Title = "Player",
    })
    local PlayerDropdown = PlayerSection:Dropdown({
        Title = "Player",
        Icon = "user",
        Color = COLORS.Blue,
        Flag = false,
        Values = Modules.Combat:PlayerLabels({}),
        Callback = function(label)
            Modules.Inspect.Name = next(Modules.Combat:NamesOf({label}))
        end,
    })
    Modules.Inspect.Switch = PlayerSection:Switch({
        Title = "Spectate",
        Icon = "eye",
        Color = COLORS.Green,
        Flag = false,
        Callback = function(enabled)
            Modules.Inspect:SetSpectating(enabled)
        end,
    })
    Modules.Inspect.Explain = function(reason)
        Window:Notify({
            Title = "Spectate",
            Text = reason,
            Icon = "eye",
            Color = COLORS.Red,
        })
    end
    PlayerSection:Button({
        Title = "Go to Player",
        Flag = false,
        Callback = function()
            local player = Modules.Inspect:Player()
            if player then
                goTo(Modules.Teleport.ToPlayer, Modules.Teleport, player)
            end
        end,
    })

    local FightSection = Tabs.Spectate:Section({
        Title = "Fight",
        Visible = not Game.InPlaza,
    })
    local fight = {
        Health = FightSection:Label({
            Title = "Health",
            Icon = "heart",
            Color = COLORS.Red,
        }),
        Damage = FightSection:Label({
            Title = "Damage",
            Icon = "sword",
            Color = COLORS.Orange,
        }),
        Kill = FightSection:Label({
            Title = "Hits to kill them",
            Icon = "crosshair",
            Color = COLORS.Green,
        }),
        Die = FightSection:Label({
            Title = "Hits to kill you",
            Icon = "skull",
            Color = COLORS.Purple,
        }),
    }

    local TheirSection = Tabs.Spectate:Section({
        Title = "Their Stats",
    })
    local labels = {}
    for _, stat in Modules.Tracker.Stats do
        labels[stat] = TheirSection:Label({
            Title = stat.Title,
            Icon = stat.Icon,
            Color = stat.Color,
        })
    end

    refreshPage(Tabs.Spectate, "Spectate Page", 0.5, function()
        local player = Modules.Inspect:Player()
        local values = player and Modules.Inspect:Fight(player) or {}
        for key, label in fight do
            show(label, values[key] or "None")
        end
        for stat, label in labels do
            show(label, player and Modules.Inspect:StatOf(player, stat) or "None")
        end
    end)
    refreshPage(Tabs.Spectate, "Player List", 3, function()
        keepFresh(PlayerDropdown, Modules.Combat:PlayerLabels({PlayerDropdown.Value}))
    end)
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
        Description = "This only works on a FEW Executors! Madium works, Delta doesnt for example",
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
            Name = "Muki",
            Role = "Contributor, @mukimagdich",
            Image = "assets/muki.png",
            Icon = "user",
            Color = COLORS.Blue,
        },
        {
            Name = "HalisAnteo",
            Role = "Contributor, @xyzhalis",
            Image = "assets/halis.png",
            Icon = "user",
            Color = COLORS.Green,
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
        Description = "Thank you for using Silence!",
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
        Description = "Silence is open source. Something not working? Create a ticket on Discord.",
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
