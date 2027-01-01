local DISCORD = "https://discord.gg/9eFf93Kg8D"
local ROOT = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/"
local GAME_DETAILS = "https://games.roblox.com/v1/games?universeIds="
local GITHUB = "https://github.com/silencedevs/SilenceScripts"

local Content = game:GetService("ContentProvider")
local Http = game:GetService("HttpService")
local Marketplace = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Teleport = game:GetService("TeleportService")
local Texts = game:GetService("TextService")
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
local TITLE = 15
local SMALL_TITLE = 11
local LOGO = 40
local CONTROLS = {
    Left = 14,
    Closed = 22,
    Area = 200,
    Growth = 92 / 41,
    Gap = 12,
}
local FADE = 16
local BUTTON = Vector2.new(176, 50)
local JOIN_SECONDS = 20
local SEARCH = {
    Height = 38,
    Width = 220,
    Opened = 260,
    Smallest = 130,
    Edge = 16,
    Link = 46,
    Seconds = 0.4,
}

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

local function textWidth(label)
    local params = Instance.new("GetTextBoundsParams")
    params.Text = label.Text
    params.Font = label.FontFace
    params.Size = TITLE
    params.Width = 2000
    local found, bounds = pcall(Texts.GetTextBoundsAsync, Texts, params)
    return found and bounds.X or 0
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

local function initials(text)
    local letters = {}
    for word in string.gmatch(text, "%w+") do
        table.insert(letters, string.sub(word, 1, 1))
    end
    return table.concat(letters)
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
    local narrowest = CONTROLS.Closed + controls.Size.X.Scale * CONTROLS.Area + CONTROLS.Gap
    local widest = CONTROLS.Left + controls.Size.X.Scale * CONTROLS.Area * CONTROLS.Growth + CONTROLS.Gap
    if window.LogoImage then
        window.LogoImage.ImageTransparency = 0
        window.LogoImage.BackgroundTransparency = 0
    end
    function window:_header()
        local room = self.SizeX.value / 2 - TABS / 2 - widest - CONTROLS.Gap
        local place = self.Places[controls].X.Scale
        local start = self.RightToLeft and 1 - place or place
        local edge = (start + controls.Size.X.Scale) * CONTROLS.Area
        self:Put(self.TitleBlock, UDim2.new((edge + CONTROLS.Gap) / self.SizeX.value, 0, 0, 12))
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
        Size = UDim2.new(1, 0, 1, FADE - HEADER - MARGIN),
        Visible = false,
        ZIndex = 6,
    }, pages)
    for edge = 0, 1 do
        local fade = new("Frame", {
            AnchorPoint = Vector2.new(0.5, edge),
            Position = UDim2.fromScale(0.5, edge),
            Size = UDim2.new(1, -MARGIN * 2, 0, FADE),
            ZIndex = 2,
        }, shelf)
        window:_bind(fade, "BackgroundColor3", "Window")
        new("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new(edge, 1 - edge),
        }, fade)
    end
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

    local field = window:_glass({
        Name = "HeaderSearch",
        Size = UDim2.fromOffset(SEARCH.Height, SEARCH.Height),
        Visible = false,
        ZIndex = 9,
    }, nil, window.Detail, true)
    window:_icon("search", 18, window:_ink("Label"), {
        AnchorPoint = CENTER,
        Position = UDim2.new(0, SEARCH.Height / 2, 0.5, 0),
    }, field.Content)
    local box = new("TextBox", {
        BackgroundTransparency = 1,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        FontFace = font(Enum.FontWeight.Regular),
        Position = UDim2.fromOffset(SEARCH.Height, 0),
        Size = UDim2.new(1, -SEARCH.Height * 2 + 4, 1, 0),
        Text = "",
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
    }, field.Content)
    window:_bind(box, "TextColor3", window:_ink("Label"))
    window:_bind(box, "PlaceholderColor3", window:_ink("Secondary", 0.25))
    window:_say(box, "PlaceholderText", "Search")
    local clear = new("ImageButton", {
        BackgroundTransparency = 1,
        Image = Library:GetIcon("circle-x"),
        AnchorPoint = CENTER,
        Position = UDim2.new(1, -SEARCH.Height / 2, 0.5, 0),
        Size = UDim2.fromOffset(17, 17),
        ZIndex = 4,
    }, field.Content)
    window:_bind(clear, "ImageColor3", window:_ink("Secondary", 0.15))
    local opener = new("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        Size = FULL,
        ZIndex = 3,
    }, field.Content)
    local press = select(2, window:_elastic(field))
    window:_connect(opener.InputBegan, press)
    window:_connect(box.InputBegan, press)

    window.Places[tabs.Holder] = tabs.Holder.Position
    window.Places[field.Holder] = field.Holder.Position
    local opened = 0
    local isSearching = false
    local sliding
    local titles = {}
    local function placeSearch(seconds)
        local width = window.Detail.AbsoluteSize.X / math.max(window.Zoom.Scale, 0.01)
        local taken = SEARCH.Edge + SEARCH.Link + SEARCH.Height + CONTROLS.Gap
        local tabsWidth = math.min(TABS, width - taken - narrowest)
        local middle = math.min(width / 2, width - taken - tabsWidth / 2)
        local side = width - middle - tabsWidth / 2 - CONTROLS.Gap
        local links = SEARCH.Edge + #window.HeaderButtons * SEARCH.Link
        local room = side - links - CONTROLS.Gap
        local isWide = room >= SEARCH.Smallest
        local right = isWide and links or SEARCH.Edge + SEARCH.Link
        local isOpen = isWide or isSearching
        local size = isWide and math.min(room, SEARCH.Width)
            or isSearching and math.min(width - right - narrowest, SEARCH.Opened)
            or SEARCH.Height
        local isHere = opened == 1
        field.Holder.Visible = isHere
        box.Visible = isOpen
        opener.Visible = not isOpen
        clear.Visible = isOpen and (box.Text ~= "" or not isWide)
        tabs.Holder.Visible = isWide or not isSearching
        for index, link in ipairs(window.HeaderButtons) do
            local place = #window.HeaderButtons - index + 1
            link.Holder.Visible = place == 1 or isWide or not isHere and SEARCH.Edge + place * SEARCH.Link <= side
        end
        window:Put(tabs.Holder, UDim2.new(0.5, middle - width / 2, 0, 31))
        tabs.Holder.Size = UDim2.fromOffset(tabsWidth, 40)
        local longest = 1
        for _, length in pairs(titles) do
            longest = math.max(longest, length)
        end
        local textSize = math.clamp(math.floor(TITLE * (tabsWidth / 2 - 16) / longest), SMALL_TITLE, TITLE)
        for label in pairs(titles) do
            label.TextSize = textSize
        end
        if sliding then
            sliding:Cancel()
            sliding = nil
        end
        local goal = UDim2.new(1, -right - size / 2, 0, 31)
        local area = UDim2.fromOffset(size, SEARCH.Height)
        if seconds and not window.Crossing then
            goal = window:Flip(field.Holder, goal)
            window.Places[field.Holder] = goal
            sliding = animate(field.Holder, seconds, {
                Position = goal,
                Size = area,
            })
        else
            window:Put(field.Holder, goal)
            field.Holder.Size = area
        end
    end
    local function setSearching(isOn)
        if isSearching ~= isOn then
            isSearching = isOn
            placeSearch(SEARCH.Seconds)
        end
    end
    window:_connect(opener.Activated, function()
        setSearching(true)
        box:CaptureFocus()
    end)
    window:_connect(box.Focused, function()
        setSearching(true)
    end)
    window:_connect(box.FocusLost, function()
        if box.Text == "" then
            setSearching(false)
        end
    end)
    window:_connect(clear.Activated, function()
        box.Text = ""
        box:ReleaseFocus()
        setSearching(false)
    end)

    local function placePages(seconds)
        animate(marker, seconds, {Position = window:Flip(marker, UDim2.new(opened / 2, 3, 0, 3))})
        animate(current, seconds, {Position = window:Flip(current, UDim2.fromScale(-opened, 0))})
        return animate(shelf, seconds, {Position = window:Flip(shelf, UDim2.new(1 - opened, 0, 0, HEADER - FADE))})
    end
    local function openPage(index)
        if opened == index then
            return
        end
        opened = index
        box.Text = ""
        isSearching = false
        placeSearch()
        current.Visible = true
        shelf.Visible = true
        placePages(0.45).Completed:Connect(function()
            if opened == index then
                current.Visible = index == 0
                shelf.Visible = index == 1
            end
        end)
    end
    for index, title in ipairs({"Now Playing", "Games"}) do
        local label = window:_text({
            Text = title,
            TextSize = TITLE,
            FontFace = font(Enum.FontWeight.SemiBold),
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.new((index - 1) / 2, 8, 0, 0),
            Size = UDim2.new(0.5, -16, 1, 0),
            ZIndex = 2,
        }, "Label", tabs.Content)
        local function measure()
            titles[label] = textWidth(label)
            placeSearch()
        end
        window:_connect(label:GetPropertyChangedSignal("Text"), measure)
        task.spawn(measure)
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
            Name = "Play",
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
        return cell
    end
    local cells = {}
    for index, entry in ipairs(games) do
        cells[entry] = addTile(index, entry)
    end
    local nothing = new("Frame", {
        BackgroundTransparency = 1,
        Size = FULL,
        Visible = false,
    }, shelf)
    window:_text({
        Text = "No game found",
        TextSize = 20,
        FontFace = font(Enum.FontWeight.SemiBold),
        TextXAlignment = Enum.TextXAlignment.Center,
        AnchorPoint = CENTER,
        Position = UDim2.new(0.5, 0, 0.5, -46),
        Size = UDim2.new(1, -48, 0, 28),
    }, "Label", nothing)
    local request = button(nothing, "Request a game", "discord", function()
        window:_copyLink({
            Title = "Discord",
            Icon = "discord",
            Color = Color3.fromHex("5865F2"),
            Link = DISCORD,
        })
    end)
    request.Position = UDim2.new(0.5, 0, 0.5, 14)
    request.Size = UDim2.fromOffset(240, BUTTON.Y)
    local shown = #games

    local function arrange()
        local width = window.Detail.AbsoluteSize.X / math.max(window.Zoom.Scale, 0.01)
        if width <= 0 then
            return
        end
        local columns = width >= 840 and 3 or width >= 440 and 2 or 1
        local cell = math.floor((width - MARGIN * 2 - GAP * (columns - 1)) / columns)
        local height = math.floor(cell * 9 / 16) + CAPTION
        local rows = math.ceil(shown / columns)
        grid.CellSize = UDim2.fromOffset(cell, height)
        list.CanvasSize = UDim2.fromOffset(0, FADE + rows * (height + GAP))

        local isNarrow = width < 600
        window.TitleBlock.Visible = not isNarrow
        local bottom = isNarrow and BUTTON.Y + 44 or 24
        local right = isNarrow and 24 or BUTTON.X + 48
        window:Put(cover, UDim2.new(0, 24, 1, -bottom - 72))
        window:Put(name, UDim2.new(0, 114, 1, -bottom - 68))
        name.Size = UDim2.new(1, -114 - right, 0, 36)
        window:Put(notice, UDim2.new(0, 114, 1, -bottom - 30))
        notice.Size = UDim2.new(1, -114 - right, 0, 24)
        window:Put(viewGames, isNarrow and UDim2.new(0.5, 0, 1, -24 - BUTTON.Y / 2)
            or UDim2.new(1, -24 - BUTTON.X / 2, 1, -24 - 36))
        viewGames.Size = isNarrow and UDim2.new(1, -48, 0, BUTTON.Y) or UDim2.fromOffset(BUTTON.X, BUTTON.Y)
        placeSearch()
    end
    window:_connect(box:GetPropertyChangedSignal("Text"), function()
        local found = window:_find(games, box.Text, function(entry)
            return {entry.Name, initials(entry.Name)}
        end)
        for entry, cell in pairs(cells) do
            cell.Visible = table.find(found, entry) ~= nil
        end
        shown = #found
        nothing.Visible = shown == 0
        list.CanvasPosition = Vector2.zero
        arrange()
    end)
    window:_connect(window.Detail:GetPropertyChangedSignal("AbsoluteSize"), arrange)
    arrange()

    window:AddButton({
        Icon = "github",
        Title = "GitHub",
        Color = Color3.fromHex("24292F"),
        Link = GITHUB,
    })
    window:AddButton({
        Icon = "discord",
        Title = "Discord",
        Color = Color3.fromHex("5865F2"),
        Link = DISCORD,
    })
    window:_modeIcon(window:AddButton({
        Icon = "moon",
        Callback = function()
            window:_switchMode()
        end,
    }))
    placeSearch()
    window:Mirror(window.Root)
    function window.OnDirectionChanged()
        placePages(0)
        placeSearch()
    end
    return window
end

local function import(path)
    return loadstring(game:HttpGet(ROOT .. path))()
end

if ... then
    return open(...)
end
return open(import("libraries/silenceui/loader.luau"), import("Loader/Supported.luau"), import("Loader/Texts.luau"))
