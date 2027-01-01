local DISCORD = "https://discord.gg/9eFf93Kg8D"
local ROOT = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/"
local GAME_DETAILS = "https://games.roblox.com/v1/games?universeIds="
local GITHUB = "https://github.com/silencedevs/SilenceScripts"

local Content = game:GetService("ContentProvider")
local Http = game:GetService("HttpService")
local Marketplace = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Teleport = game:GetService("TeleportService")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")

local environment = type(getgenv) == "function" and getgenv() or _G

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local RED = Color3.fromHex("E5242A")
local CENTER = Vector2.new(0.5, 0.5)
local PLAY_CENTER = Vector2.new(0.457, 0.499)
local MIDDLE = UDim2.fromScale(0.5, 0.5)
local FULL = UDim2.fromScale(1, 1)
local HEADER = 64
local MARGIN = 14
local GAP = 14
local CAPTION = 66
local TABS = 250
local LOGO = 40
local CONTROLS = {
    Left = 14,
    Area = 200,
    Growth = 92 / 41,
    Gap = 12,
}
local FADE = 16
local BUTTON = Vector2.new(176, 50)
local JOIN_SECONDS = 20

local function new(class, props, parent)
    local object = Instance.new(class)
    if object:IsA("GuiObject") then
        object.BorderSizePixel = 0
    end
    for name, value in pairs(props) do
        object[name] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    return new("UICorner", {CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0)}, object)
end

local function font(weight)
    return Font.new("rbxassetid://12187365364", weight)
end

local function animate(object, seconds, props)
    local tween = Tween:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

local function white()
    return WHITE
end

local function cardColor(theme)
    return theme.Dark and theme.Card:Lerp(WHITE, 0.04) or theme.Card
end

local function thumbnail(place)
    return "rbxthumb://type=GameThumbnail&id=" .. place .. "&w=768&h=432"
end

local function placeName()
    local found, place = pcall(Marketplace.GetProductInfo, Marketplace, game.PlaceId)
    return found and place.Name or game.Name
end

local function gameDetails()
    local found, details = pcall(function()
        return Http:JSONDecode(game:HttpGet(GAME_DETAILS .. game.GameId)).data[1]
    end)
    return found and details or {rootPlaceId = game.PlaceId}
end

local function preload(url)
    local image = Instance.new("ImageLabel")
    image.Image = url
    pcall(Content.PreloadAsync, Content, {image})
end

local function gameIcon(universe)
    return "rbxthumb://type=GameIcon&id=" .. universe .. "&w=150&h=150"
end

local function open(Library, games, texts)
    local details
    task.spawn(preload, thumbnail(game.PlaceId))
    task.spawn(function()
        details = gameDetails()
    end)

    if environment.SilenceGames then
        pcall(environment.SilenceGames.Destroy, environment.SilenceGames)
    end

    local window = Library:CreateWindow({
        Title = "Silence",
        Description = "Script Hub",
        Accent = RED,
        Folder = "Loader",
        Size = Vector2.new(960, 620),
        ToggleKey = Enum.KeyCode.RightShift,
        Translations = texts.Translations,
    })
    environment.SilenceGames = window

    window.SetSidebar = function() end
    window._refreshSearch = function() end
    window.SidebarOpen = false
    window.Sidebar.Visible = false
    window.SidebarButton.Holder.Visible = false
    local controls = window.Root.ControlArea.Controls
    local widest = CONTROLS.Left + controls.Size.X.Scale * CONTROLS.Area * CONTROLS.Growth + CONTROLS.Gap
    if window.LogoImage then
        window.LogoImage.ImageTransparency = 0
        window.LogoImage.BackgroundTransparency = 0
    end
    function window:_header()
        local room = self.SizeX.value / 2 - TABS / 2 - widest - CONTROLS.Gap
        local edge = (controls.Position.X.Scale + controls.Size.X.Scale) * CONTROLS.Area
        self.TitleBlock.Position = UDim2.new((edge + CONTROLS.Gap) / self.SizeX.value, 0, 0, 12)
        self.TitleBlock.Size = UDim2.fromOffset(math.max(room, LOGO), 40)
        for _, label in ipairs(self.TitleLabels) do
            label.TextTransparency = room < LOGO * 2 and 1 or 0
        end
    end
    window.SidebarSpring:Snap(0)
    window:_layout()

    local function button(parent, text, icon, callback)
        local glass = window:_glass({
            Name = "Button",
            Size = UDim2.fromOffset(BUTTON.X, BUTTON.Y),
            ZIndex = 4,
        }, nil, parent, true, true)
        function glass.color()
            return RED
        end
        function glass.clear()
            return 0
        end
        window:_bind(glass.Tint, "BackgroundColor3", glass.color)
        window:_bind(glass.Tint, "BackgroundTransparency", glass.clear)
        for _, stroke in ipairs(glass.Strokes) do
            local gradient = stroke:FindFirstChildOfClass("UIGradient")
            window:_bind(gradient, "Transparency", window.Bindings[gradient].Transparency)
        end
        window:_bind(glass.Strokes[1], "Color", function()
            return RED:Lerp(WHITE, 0.6)
        end)
        local row = new("Frame", {
            BackgroundTransparency = 1,
            Size = FULL,
        }, glass.Content)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 9),
        }, row)
        window:_icon(icon, 20, white, {LayoutOrder = 1}, row)
        window:_text({
            Text = text,
            TextSize = 16,
            FontFace = font(Enum.FontWeight.SemiBold),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            LayoutOrder = 2,
        }, white, row)
        window:_pressable(glass, callback)
        return glass.Holder
    end

    local function picture(props, parent)
        local image = new("ImageLabel", props, parent)
        image.ScaleType = Enum.ScaleType.Crop
        image.ImageTransparency = 1
        window:_bind(image, "BackgroundColor3", "Fill")
        local function show()
            if image.Image == "" then
                return
            end
            pcall(Content.PreloadAsync, Content, {image})
            animate(image, 0.25, {ImageTransparency = 0})
        end
        window:_connect(image:GetPropertyChangedSignal("Image"), show)
        task.spawn(show)
        return image
    end

    local pages = new("Frame", {
        BackgroundTransparency = 1,
        Size = FULL,
        ClipsDescendants = true,
    }, window.Detail)

    local current = new("Frame", {
        BackgroundTransparency = 1,
        Size = FULL,
        ZIndex = 6,
    }, pages)
    local stage = picture({
        Position = UDim2.fromOffset(MARGIN, HEADER),
        Size = UDim2.new(1, -MARGIN * 2, 1, -HEADER - MARGIN),
    }, current)
    round(stage, 24)
    local shade = new("Frame", {
        BackgroundColor3 = BLACK,
        Size = FULL,
    }, stage)
    round(shade, 24)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.45, 0.7),
            NumberSequenceKeypoint.new(1, 0.08),
        }),
    }, shade)

    local cover = picture({
        Image = gameIcon(game.GameId),
        Size = UDim2.fromOffset(72, 72),
        ZIndex = 2,
    }, stage)
    round(cover, 18)
    local name = window:_text({
        TextSize = 28,
        FontFace = font(Enum.FontWeight.Bold),
        ZIndex = 2,
    }, white, stage)
    local notice = window:_text({
        TextSize = 17,
        TextTransparency = 0.2,
        ZIndex = 2,
    }, white, stage)
    task.spawn(function()
        while not details do
            task.wait()
        end
        local place = details.rootPlaceId
        stage.Image = thumbnail(place)
        name.Text = details.name or placeName()
        if environment.supported[game.PlaceId] then
            window:_say(notice, "Text", "This game is supported.")
        elseif environment.supported[place] then
            window:_say(notice, "Text", "{} is not supported, the main game is.", placeName())
        else
            window:_say(notice, "Text", "This game is not supported.")
        end
    end)

    local shelf = new("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 0, HEADER - FADE),
        Size = UDim2.new(1, 0, 1, FADE - HEADER - 4),
        Visible = false,
        ZIndex = 6,
    }, pages)
    local fade = new("Frame", {
        Size = UDim2.new(1, 0, 0, FADE),
        ZIndex = 2,
    }, shelf)
    window:_bind(fade, "BackgroundColor3", "Window")
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new(0, 1),
    }, fade)
    local list = new("ScrollingFrame", {
        BackgroundTransparency = 1,
        Size = FULL,
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, shelf)
    local grid = new("UIGridLayout", {
        CellPadding = UDim2.fromOffset(GAP, GAP),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, list)
    new("UIPadding", {
        PaddingTop = UDim.new(0, FADE),
        PaddingLeft = UDim.new(0, MARGIN),
        PaddingRight = UDim.new(0, MARGIN),
    }, list)

    local tabs = window:_glass({
        Name = "Tabs",
        AnchorPoint = CENTER,
        Position = UDim2.new(0.5, 0, 0, 31),
        Size = UDim2.fromOffset(TABS, 40),
        ZIndex = 8,
    }, nil, window.Detail, true)
    local marker = new("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.new(0.5, -6, 1, -6),
    }, tabs.Content)
    window:_bind(marker, "BackgroundColor3", function(theme)
        return theme.Dark and theme.Card:Lerp(WHITE, 0.2) or theme.Fill
    end)
    round(marker)

    local opened = 0
    local function openPage(index)
        if opened == index then
            return
        end
        opened = index
        current.Visible = true
        shelf.Visible = true
        animate(marker, 0.45, {Position = UDim2.new(index / 2, 3, 0, 3)})
        animate(current, 0.45, {Position = UDim2.fromScale(-index, 0)})
        animate(shelf, 0.45, {Position = UDim2.new(1 - index, 0, 0, HEADER - FADE)}).Completed:Connect(function()
            if opened == index then
                current.Visible = index == 0
                shelf.Visible = index == 1
            end
        end)
    end
    for index, title in ipairs({"Now Playing", "Games"}) do
        local label = window:_text({
            Text = title,
            TextSize = 15,
            FontFace = font(Enum.FontWeight.SemiBold),
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.new((index - 1) / 2, 8, 0, 0),
            Size = UDim2.new(0.5, -16, 1, 0),
            ZIndex = 2,
        }, "Label", tabs.Content)
        local hit = new("TextButton", {
            BackgroundTransparency = 1,
            Text = "",
            Position = UDim2.fromScale((index - 1) / 2, 0),
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = 3,
        }, tabs.Content)
        window:_connect(hit.Activated, function()
            openPage(index - 1)
        end)
    end

    local viewGames = button(stage, "View Games", "layout-grid", function()
        openPage(1)
    end)

    local joining
    local function stopJoining(failed)
        if not joining then
            return
        end
        local entry = joining
        joining = nil
        entry.Veil.Visible = false
        if failed then
            window:Notify({
                Title = entry.Name,
                Text = "Could not join. Try again.",
                Icon = "triangle-alert",
                Color = RED,
            })
        end
    end
    window:_connect(Teleport.TeleportInitFailed, function(player)
        if player == Players.LocalPlayer then
            stopJoining(true)
        end
    end)
    local function join(entry, veil)
        if joining then
            return
        end
        local attempt = {
            Name = entry.Name,
            Veil = veil,
        }
        joining = attempt
        veil.Visible = true
        if not pcall(Teleport.Teleport, Teleport, entry.Places[1]) then
            return stopJoining(true)
        end
        task.wait(JOIN_SECONDS)
        if joining == attempt then
            stopJoining(false)
        end
    end

    local isTouch = Input.TouchEnabled and not Input.MouseEnabled
    local function addPlay(parent, size, position)
        local circle = new("Frame", {
            BackgroundColor3 = RED,
            AnchorPoint = CENTER,
            Position = position,
            Size = UDim2.fromOffset(size, size),
        }, parent)
        round(circle)
        local icon = window:_icon("play", size / 2, white, {
            AnchorPoint = PLAY_CENTER,
            Position = MIDDLE,
        }, circle)
        return circle, icon
    end

    local function addTile(index, entry)
        local cell = new("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = index,
        }, list)
        local tile = new("TextButton", {
            Text = "",
            AutoButtonColor = false,
            AnchorPoint = CENTER,
            Position = MIDDLE,
            Size = FULL,
        }, cell)
        window:_bind(tile, "BackgroundColor3", cardColor)
        round(tile, 22)
        local zoom = new("UIScale", {}, tile)
        local image = picture({
            Image = thumbnail(entry.Places[1]),
            Size = UDim2.new(1, 0, 1, -CAPTION),
        }, tile)
        local function roundTop(object)
            local corner = round(object, 22)
            corner.BottomLeftRadius = UDim.new()
            corner.BottomRightRadius = UDim.new()
        end
        roundTop(image)
        if entry.Outdated then
            local overlay = new("Frame", {
                BackgroundColor3 = BLACK,
                BackgroundTransparency = 0.42,
                Size = FULL,
            }, image)
            roundTop(overlay)
            local label = window:_text({
                Text = "OUTDATED",
                TextScaled = true,
                FontFace = font(Enum.FontWeight.Heavy),
                TextXAlignment = Enum.TextXAlignment.Center,
                AnchorPoint = CENTER,
                Position = MIDDLE,
                Size = UDim2.fromScale(0.8, 0.3),
                Rotation = -8,
            }, function()
                return Color3.fromHex("FF2B32")
            end, overlay)
            new("UITextSizeConstraint", {MaxTextSize = 44}, label)
        end
        round(picture({
            Image = gameIcon(entry.Universe),
            Position = UDim2.new(0, 12, 1, -CAPTION + 12),
            Size = UDim2.fromOffset(42, 42),
        }, tile), 11)
        local title = window:_text({
            TextSize = 16,
            FontFace = font(Enum.FontWeight.SemiBold),
            TextWrapped = true,
            Position = UDim2.new(0, 66, 1, -CAPTION),
            Size = UDim2.new(1, isTouch and -122 or -78, 0, CAPTION),
        }, "Label", tile)
        title.Text = entry.Name
        if isTouch then
            addPlay(tile, 36, UDim2.new(1, -30, 1, -CAPTION / 2))
        end
        local dim = new("Frame", {
            BackgroundColor3 = BLACK,
            BackgroundTransparency = 1,
            Size = FULL,
            ZIndex = 3,
        }, image)
        roundTop(dim)
        local play, icon = addPlay(dim, 60, MIDDLE)
        play.BackgroundTransparency = 1
        icon.ImageTransparency = 1
        local function hover(isOver)
            if isOver and (joining or isTouch or Input:GetLastInputType() == Enum.UserInputType.Touch) then
                return
            end
            animate(dim, 0.3, {BackgroundTransparency = isOver and 0.5 or 1})
            animate(play, 0.3, {BackgroundTransparency = isOver and 0 or 1})
            animate(icon, 0.3, {ImageTransparency = isOver and 0 or 1})
            animate(zoom, 0.35, {Scale = isOver and 1.015 or 1})
        end
        local veil = new("Frame", {
            BackgroundColor3 = BLACK,
            BackgroundTransparency = 0.35,
            Size = FULL,
            Visible = false,
            ZIndex = 5,
        }, tile)
        round(veil, 22)
        window:_text({
            Text = "Joining…",
            TextSize = 18,
            FontFace = font(Enum.FontWeight.SemiBold),
            TextXAlignment = Enum.TextXAlignment.Center,
            Size = FULL,
        }, white, veil)
        local function scale(value)
            return function()
                animate(zoom, 0.35, {Scale = value})
            end
        end
        window:_connect(tile.MouseEnter, function()
            hover(true)
        end)
        window:_connect(tile.MouseLeave, function()
            hover(false)
        end)
        window:_connect(tile.MouseButton1Down, scale(0.975))
        window:_connect(tile.MouseButton1Up, scale(1))
        window:_connect(tile.Activated, function()
            hover(false)
            join(entry, veil)
        end)
    end
    for index, entry in ipairs(games) do
        addTile(index, entry)
    end

    local function arrange()
        local width = window.Detail.AbsoluteSize.X / math.max(window.Zoom.Scale, 0.01)
        if width <= 0 then
            return
        end
        local columns = width >= 840 and 3 or width >= 440 and 2 or 1
        local cell = math.floor((width - MARGIN * 2 - GAP * (columns - 1)) / columns)
        local height = math.floor(cell * 9 / 16) + CAPTION
        local rows = math.ceil(#games / columns)
        grid.CellSize = UDim2.fromOffset(cell, height)
        list.CanvasSize = UDim2.fromOffset(0, FADE + rows * (height + GAP))

        local isNarrow = width < 600
        window.TitleBlock.Visible = not isNarrow
        local bottom = isNarrow and BUTTON.Y + 44 or 24
        local right = isNarrow and 24 or BUTTON.X + 48
        cover.Position = UDim2.new(0, 24, 1, -bottom - 72)
        name.Position = UDim2.new(0, 114, 1, -bottom - 68)
        name.Size = UDim2.new(1, -114 - right, 0, 36)
        notice.Position = UDim2.new(0, 114, 1, -bottom - 30)
        notice.Size = UDim2.new(1, -114 - right, 0, 24)
        viewGames.Position = isNarrow and UDim2.new(0.5, 0, 1, -24 - BUTTON.Y / 2)
            or UDim2.new(1, -24 - BUTTON.X / 2, 1, -24 - 36)
        viewGames.Size = isNarrow and UDim2.new(1, -48, 0, BUTTON.Y) or UDim2.fromOffset(BUTTON.X, BUTTON.Y)
    end
    window:_connect(window.Detail:GetPropertyChangedSignal("AbsoluteSize"), arrange)
    arrange()

    window:AddButton({
        Icon = "discord",
        Title = "Discord",
        Color = Color3.fromHex("5865F2"),
        Link = DISCORD,
    })
    window:AddButton({
        Icon = "github",
        Title = "GitHub",
        Color = Color3.fromHex("24292F"),
        Link = GITHUB,
    })
    return window
end

local function import(path)
    return loadstring(game:HttpGet(ROOT .. path))()
end

if ... then
    return open(...)
end
return open(import("libraries/silenceui/loader.luau"), import("Loader/Supported.luau"), import("Loader/Texts.luau"))
