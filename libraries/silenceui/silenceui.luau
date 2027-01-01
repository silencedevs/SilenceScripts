--[[
    SilenceUI
    Lightweight Roblox UI library with Liquid Glass by xyzhenrik
    Icons: Lucide (ISC), uploaded by Footagesus/Icons (MIT). Brand logos: Simple Icons (CC0). Fallback squircle: WindUI by Footagesus (MIT).
]]

local cloneref = cloneref or function(value) return value end
local function service(name) return cloneref(game:GetService(name)) end

local Players = service("Players")
local RunService = service("RunService")
local UserInputService = service("UserInputService")
local HttpService = service("HttpService")
local GuiService = service("GuiService")
local TextService = service("TextService")
local ContentProvider = service("ContentProvider")
local LocalizationService = service("LocalizationService")

local Library = {Version = "1.1.0", Windows = {}, Icons = {}, Themes = {}}

---------------------------------------------------------------- helpers

-- On some executors a thread that called one of the game's functions is left with the game's rights,
-- which may not touch the window. Everything that changes the window takes the first rights back.
local setRights = setthreadidentity or setidentity or setthreadcontext
local known, RIGHTS = pcall(getthreadidentity or getidentity or getthreadcontext)
local canRegain = known and type(RIGHTS) == "number" and RIGHTS >= 3 and pcall(setRights, RIGHTS)
local function regainRights()
    if canRegain then setRights(RIGHTS) end
end

local function create(class, props, parent)
    regainRights()
    local object = Instance.new(class)
    if object:IsA("GuiObject") then object.BorderSizePixel = 0 end
    for key, value in pairs(props or {}) do object[key] = value end
    if parent then object.Parent = parent end
    return object
end

local function hex(value) return Color3.fromHex(value) end
local function lerp(a, b, t) return a + (b - a) * t end
local function even(value) return math.floor(value / 2 + 0.5) * 2 end
local function font(weight) return Font.new("rbxassetid://12187365364", weight or Enum.FontWeight.Regular) end
local REGULAR, MEDIUM, SEMIBOLD, BOLD = Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold

local function corner(parent, radius)
    return create("UICorner", {CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0)}, parent)
end

local function measureText(text, size, width, weight)
    local params = create("GetTextBoundsParams", {Text = text, Font = font(weight), Size = size, Width = width})
    local bounds = TextService:GetTextBoundsAsync(params)
    params:Destroy()
    return bounds
end

-- Unscaled text width, cached. May yield the first time a font is used.
local textWidths = {}
local function textWidth(text, size, weight)
    local key = size .. (weight and weight.Name or "") .. text
    if not textWidths[key] then
        local ok, bounds = pcall(function()
            return measureText(text, size, 2000, weight)
        end)
        if not ok then return (utf8.len(text) or #text) * size * 0.57 end
        textWidths[key] = bounds.X
    end
    return textWidths[key]
end

local function fire(callback, ...)
    if type(callback) ~= "function" then return end
    task.spawn(function(...)
        pcall(callback, ...)
    end, ...)
end

-- Touch also fires MouseEnter and MouseLeave, so hover effects have to ask first.
local function isTouch() return UserInputService:GetLastInputType() == Enum.UserInputType.Touch end

-- Everything is drawn at this size on a phone, compared to a desktop.
local PHONE_SCALE = 0.72

local function isPhone()
    local viewport = workspace.CurrentCamera.ViewportSize
    return math.min(viewport.X, viewport.Y) < 600
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- Continuous ("Apple") corners, drawn from Apple's published curve. The images are cached in the
-- executor workspace; without file access WindUI's uploaded squircle is used instead.
local ASSET_URL = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/libraries/silenceui/assets/"

local function isPicture(data)
    return string.sub(data, 2, 4) == "PNG" and string.sub(data, -8, -5) == "IEND" or string.sub(data, 1, 2) == "\255\216"
end

-- Downloads an image once into the executor workspace and returns its content id. A saved file that is
-- no picture, such as an error text from a failed download, is replaced.
local function cachedImage(url, file)
    for _, folder in ipairs({"SilenceUI", "SilenceUI/assets"}) do
        if not isfolder(folder) then makefolder(folder) end
    end
    local path = "SilenceUI/assets/" .. file
    if not isfile(path) or not isPicture(readfile(path)) then
        local data = game:HttpGet(url)
        assert(isPicture(data), "not a PNG or JPEG image")
        writefile(path, data)
    end
    return getcustomasset(path)
end

local function squircleShape(file, slice, radius)
    local ok, asset = pcall(cachedImage, ASSET_URL .. file, file)
    if ok and type(asset) == "string" then return {Image = asset, Slice = slice, Radius = radius} end
    return {Image = "rbxassetid://89641024074289", Slice = Rect.new(460, 460, 460, 460), Radius = 310}
end

local SQUIRCLE_SMALL = squircleShape("squircle-small.png", Rect.new(24, 24, 40, 40), 14)
local SQUIRCLE_LARGE = squircleShape("squircle-large.png", Rect.new(100, 100, 108, 108), 64)

local function squircle(radius, props, parent)
    local shape = radius <= 16 and SQUIRCLE_SMALL or SQUIRCLE_LARGE
    local image = create("ImageLabel", {
        Name = "Squircle", BackgroundTransparency = 1, Image = shape.Image,
        ScaleType = Enum.ScaleType.Slice, SliceCenter = shape.Slice, SliceScale = radius / shape.Radius,
    })
    image:SetAttribute("Radius", radius)
    for key, value in pairs(props) do image[key] = value end
    image.Parent = parent
    return image
end

-- Screen pixels per point (Windows display scaling). Roblox does not expose it, but real positions
-- are whole pixels: a window 1080.8 points high only makes sense at 125 %.
local pixelRatio = 1
local function updatePixelRatio()
    local view, mouse = workspace.CurrentCamera.ViewportSize, UserInputService:GetMouseLocation()
    local function fits(ratio)
        for _, value in ipairs({view.X, view.Y, mouse.X, mouse.Y}) do
            local pixels = value * ratio
            if math.abs(pixels - math.floor(pixels + 0.5)) > 0.02 then return false end
        end
        return true
    end
    if fits(pixelRatio) then return false end
    for _, ratio in ipairs({1, 1.25, 1.5, 1.75, 2, 2.25, 2.5, 3, 3.5}) do
        if fits(ratio) then
            pixelRatio = ratio
            return true
        end
    end
    return false
end
updatePixelRatio()


---------------------------------------------------------------- springs

-- Interruptible springs (SwiftUI's response/damping), which keep their velocity when retargeted.
local springs = {}
local stepper
local pendingLenses = {}

-- Frame times are only sampled while something animates. If a second's worth of them averages
-- below 40 fps, windows on automatic quality switch to reduced effects.
local slowFrames = {count = 0, time = 0, skip = false}
local active = {}
local function watchSpeed(dt)
    -- A frame in which rows were built says nothing about the effects.
    if slowFrames.skip then
        slowFrames.skip = false
        return
    end
    slowFrames.count += 1
    slowFrames.time += math.min(dt, 0.25)
    if slowFrames.count < 60 then return end
    local slow = slowFrames.time / slowFrames.count > 1 / 40
    slowFrames.count, slowFrames.time = 0, 0
    if not slow then return end
    for _, window in ipairs(Library.Windows) do
        if window.Quality == "Auto" and not window.Reduced then window:_reduce(true) end
    end
end

local function stepSprings(dt)
    watchSpeed(dt)
    dt = math.min(dt, 1 / 20)
    -- Updates may start or stop springs, so walk a snapshot.
    table.clear(active)
    for spring in pairs(springs) do table.insert(active, spring) end
    for _, spring in ipairs(active) do
        if not springs[spring] then continue end
        local steps = math.max(1, math.ceil(dt * 240))
        local h = dt / steps
        local omega = 2 * math.pi / spring.response
        for _ = 1, steps do
            spring.velocity += (omega * omega * (spring.target - spring.value) - 2 * spring.damping * omega * spring.velocity) * h
            spring.value += spring.velocity * h
        end
        if math.abs(spring.target - spring.value) < spring.epsilon and math.abs(spring.velocity) < spring.epsilon * 20 then
            spring.value, spring.velocity = spring.target, 0
            springs[spring] = nil
        end
        if not pcall(spring.update, spring.value, spring.velocity) then
            springs[spring] = nil
        elseif springs[spring] == nil and spring.done then
            local done = spring.done
            spring.done = nil
            done()
        end
    end
    for thumb in pairs(pendingLenses) do
        pendingLenses[thumb] = nil
        pcall(thumb.refract)
    end
    if next(springs) == nil and stepper then
        stepper:Disconnect()
        stepper = nil
        table.clear(active)
    end
end

local Spring = {}
Spring.__index = Spring

local function smooth(value)
    value = math.clamp(value, 0, 1)
    return value * value * (3 - 2 * value)
end

local function newSpring(value, response, damping, update, epsilon)
    return setmetatable({
        value = value, target = value, velocity = 0, response = response, damping = damping,
        update = update, epsilon = epsilon or 0.001,
    }, Spring)
end

function Spring:To(target, response, damping, done)
    regainRights()
    self.target = target
    self.response = response or self.response
    self.damping = damping or self.damping
    self.done = done
    springs[self] = true
    if not stepper then stepper = RunService.RenderStepped:Connect(stepSprings) end
end

-- Sets the value without running the update.
function Spring:Hold(value)
    self.value, self.target, self.velocity, self.done = value, value, 0, nil
    springs[self] = nil
end

function Spring:Snap(value)
    self:Hold(value)
    self.update(value, 0)
end

function Spring:Stop() springs[self] = nil end

---------------------------------------------------------------- themes

Library.Themes.Light = {
    Dark = false,
    Window = hex("F2F2F7"), Card = hex("FFFFFF"), Sidebar = hex("E6E6ED"), Glass = hex("F8F8FA"),
    Label = hex("000000"), Secondary = hex("85858B"), Tertiary = hex("BFBFC4"),
    Separator = hex("E3E3E6"), Fill = hex("DEDEE3"), Hover = hex("000000"),
    SwitchOff = hex("C5C5C9"), SwitchOn = hex("34C759"), Accent = hex("0088FF"),
}
Library.Themes.Dark = {
    Dark = true,
    Window = hex("1A1A1C"), Card = hex("272729"), Sidebar = hex("252528"), Glass = hex("303034"),
    Label = hex("FFFFFF"), Secondary = hex("96969C"), Tertiary = hex("68686E"),
    Separator = hex("38383A"), Fill = hex("39393C"), Hover = hex("FFFFFF"),
    SwitchOff = hex("59595D"), SwitchOn = hex("2CCB4F"), Accent = hex("0088FF"),
}
Library.Accents = {
    Blue = hex("0088FF"), Purple = hex("CB30E0"), Pink = hex("FF2D55"), Red = hex("FF383C"),
    Orange = hex("FF8D28"), Yellow = hex("FFCC00"), Green = hex("34C759"), Mint = hex("00C8B3"), Indigo = hex("6155F5"),
}
Library.GlassOpacity = 0.75

-- Library:AddTheme("Ocean", {Base = "Dark", Window = Color3..., Accent = Color3...})
function Library:AddTheme(name, tokens)
    assert(type(name) == "string" and type(tokens) == "table", "AddTheme(name, tokens)")
    local base = self.Themes[tokens.Base or "Light"] or self.Themes.Light
    self.Themes[name] = setmetatable(tokens, {__index = base})
end

function Library:AddAccent(name, color) self.Accents[name] = color end

local Window = {}
Window.__index = Window

local SIDEBAR, INSET, ROW, HEADER = 280, 8, 52, 60
local STAGE_SIZE = UDim2.new(0, SIDEBAR + INSET + 30, 1, 0)
local CONTROL_AREA = 200

---------------------------------------------------------------- languages

-- Scripts are written in one language and bring a dictionary for the others. The original text is the key:
--   Library:AddTranslations({de = {["Auto Farm"] = "Automatisch farmen"}, fr = {...}})
--   Library:AddTranslations("https://.../translations.json")      -- the same shape as JSON
--   Library:AddTranslations("https://.../{}.json")                -- one file per language: {"Auto Farm": "..."}
-- With one file per language, only the language in use is loaded. "{}" in the address is its code.
-- Texts without a translation stay as they are. "{}" stands for a value: window:Translate("Finished {} rounds", 20).
-- A finished text such as "Finished 20 rounds" is recognized by that entry as well, and lists are translated
-- piece by piece. A translation that needs another order writes "{1}" and "{2}".
Library.Translations = {}
Library._patterns, Library._finished = {}, {}

-- SilenceUI's own texts. A script's dictionary may override them or add them for another language.
local OWN_TEXTS = {
    de = {
        ["Search"] = "Suchen", ["No results for “{}”"] = "Keine Ergebnisse für „{}“", ["None"] = "Keine", ["now"] = "jetzt",
        ["Good Morning"] = "Guten Morgen", ["Good Afternoon"] = "Guten Tag", ["Good Evening"] = "Guten Abend", ["Good Night"] = "Gute Nacht",
        ["Mon"] = "Mo", ["Tue"] = "Di", ["Wed"] = "Mi", ["Thu"] = "Do", ["Fri"] = "Fr", ["Sat"] = "Sa", ["Sun"] = "So",
        ["Mar"] = "Mär", ["May"] = "Mai", ["Oct"] = "Okt", ["Dec"] = "Dez",
        ["Enter your key to continue."] = "Gib deinen Key ein, um fortzufahren.", ["Key"] = "Key", ["Continue"] = "Weiter", ["Get Key"] = "Key holen",
        ["Please enter a key."] = "Bitte gib einen Key ein.", ["Invalid key. Try again."] = "Ungültiger Key. Versuch es nochmal.",
        ["Too fast. Slow down."] = "Zu schnell. Warte kurz.", ["Checking…"] = "Wird geprüft …", ["Access Granted"] = "Zugriff gewährt",
        ["Link copied. Paste it into your browser."] = "Link kopiert. Füge ihn in deinem Browser ein.",
        ["Appearance"] = "Darstellung", ["Theme"] = "Design", ["Accent"] = "Akzentfarbe", ["Effects"] = "Effekte", ["Tinted Icons"] = "Getönte Icons", ["Tinted Glass"] = "Getöntes Glas", ["Tinted Elements"] = "Getönte Elemente", ["Tab Icons Only"] = "Icons nur bei Tabs", ["Language"] = "Sprache", ["Time Format"] = "Uhrzeit", ["12-Hour"] = "12 Stunden", ["24-Hour"] = "24 Stunden",
        ["Light"] = "Hell", ["Dark"] = "Dunkel", ["Auto"] = "Automatisch", ["High"] = "Hoch", ["Low"] = "Niedrig", ["Off"] = "Aus",
        ["Blue"] = "Blau", ["Purple"] = "Lila", ["Red"] = "Rot", ["Yellow"] = "Gelb", ["Green"] = "Grün",
        ["Configs & Macros"] = "Configs & Makros", ["Macros"] = "Makros", ["Macro"] = "Makro",
        ["This executor cannot save files."] = "Dieser Executor kann keine Dateien speichern.",
        ["My Config"] = "Meine Config", ["My Macro"] = "Mein Makro", ["Saved Config"] = "Gespeicherte Config", ["Saved Macro"] = "Gespeichertes Makro",
        ["Ready"] = "Bereit", ["Save"] = "Speichern", ["Delete"] = "Löschen", ["Deleted"] = "Gelöscht", ["Tap again to delete"] = "Zum Löschen nochmal tippen", ["Load"] = "Laden", ["Saved"] = "Gespeichert", ["Loaded"] = "Geladen", ["Not found"] = "Nicht gefunden",
        ["Enter a valid name"] = "Gültigen Namen eingeben", ["Load on Start"] = "Beim Start laden", ["Play on Start"] = "Beim Start abspielen",
        ["Repeat"] = "Wiederholen", ["Start Recording"] = "Aufnahme starten", ["Stop and Save"] = "Stoppen und speichern", ["Play"] = "Abspielen", ["Stop Playback"] = "Wiedergabe stoppen", ["Stop"] = "Stopp",
        ["Recording…"] = "Nimmt auf …", ["Playing…"] = "Läuft …", ["Finished"] = "Fertig", ["Stopped"] = "Gestoppt", ["Stop recording first"] = "Erst Aufnahme stoppen",
        ["Nothing recorded"] = "Nichts aufgenommen", ["{} steps saved"] = "{} Schritte gespeichert",
        ["{} loaded."] = "{} geladen.", ["{} was not found."] = "{} wurde nicht gefunden.", ["{} is playing."] = "{} läuft.",
    },
}

-- Hidden search words for SilenceUI's own controls, see the search section.
local OWN_KEYWORDS = {
    ["Appearance"] = "look, style, design, customize",
    ["Theme"] = "dark mode, light mode, design, color, colour, background",
    ["Accent"] = "color, colour, highlight",
    ["Effects"] = "blur, glass, lag, anti lag, fps, performance, quality, graphics",
    ["Liquid Glass"] = "flat, blur, transparent, lag, fps, performance, ios, apple",
    ["Tinted Icons"] = "color, colour, highlight",
    ["Tinted Glass"] = "color, colour, transparent",
    ["Tinted Elements"] = "color, colour, glass",
    ["Tab Icons Only"] = "hide icons, show icons, symbols, clean",
    ["Time Format"] = "clock, am pm, 24h, 12h",
    ["Language"] = "translate, translation, sprache, idioma, langue, lingua, taal, język, dil, язык, мова, bahasa, ngôn ngữ, ภาษา, 言語, 언어, 语言, 語言, اللغة, språk, sprog, kieli, keel, valoda, kalba, jazyk, nyelv, limbă, език, jezik, језик, gjuha, γλώσσα, भाषा, ভাষা, භාෂාව, ဘာသာစကား, ភាសា, ენა, тіл, lugha, wika",
    ["Configs"] = "save, load, settings, profile, preset, backup",
    ["Load on Start"] = "auto load, autoload, automatic",
    ["Macros"] = "record, recorder, replay, repeat, loop",
}

local LANGUAGE_NAMES = {
    en = "English", de = "Deutsch", fr = "Français", es = "Español", pt = "Português", it = "Italiano", nl = "Nederlands", pl = "Polski",
    tr = "Türkçe", ru = "Русский", uk = "Українська", id = "Bahasa Indonesia", vi = "Tiếng Việt", th = "ไทย", ja = "日本語", ko = "한국어", zh = "简体中文", ["zh-tw"] = "繁體中文", ar = "العربية",
    fil = "Filipino", sv = "Svenska", da = "Dansk", nb = "Norsk", fi = "Suomi", et = "Eesti", lv = "Latviešu", lt = "Lietuvių", cs = "Čeština",
    sk = "Slovenčina", hu = "Magyar", ro = "Română", bg = "Български", hr = "Hrvatski", bs = "Bosanski", sr = "Srpski", sl = "Slovenščina",
    sq = "Shqip", el = "Ελληνικά", ms = "Bahasa Melayu", hi = "हिन्दी", bn = "বাংলা", si = "සිංහල", my = "မြန်မာ", km = "ខ្មែរ", ka = "ქართული", kk = "Қазақша", sw = "Kiswahili",
}

-- Other names under which Roblox may report the same language.
local LANGUAGE_ALIASES = {tl = "fil", no = "nb", ["zh-hk"] = "zh-tw", ["zh-mo"] = "zh-tw", ["zh-hant"] = "zh-tw"}

-- Languages that cannot be chosen in Roblox. Players who speak them have Roblox set to English, so for
-- these the language of the device decides.
local DEVICE_LANGUAGES = {sw = true}

-- Languages that are read from right to left. Roblox orders the letters itself; the layout is up to us.
local RIGHT_TO_LEFT = {ar = true, he = true, fa = true, ur = true}

-- In those languages the whole window is turned around like on an iPad: the sidebar is on the right and
-- switches are on when they point to the left. All positions are still written for left to right:
--   window:Mirror(object)            once it is built, turns it and everything inside around when needed
--   window:Put(object, position)     for what moves later on
--   window:Flip(object, position)    the same position as the goal of a tween
-- window.RightToLeft tells the direction, and window.OnDirectionChanged runs when a new language changed it.
-- Each object remembers that it is turned, so nothing is turned twice and everything can go back.

-- These are placed by what is on the screen, or look the same in every language.
local FIXED = {Thumb = true, Backdrop = true, World = true, Play = true, Ghost = true}

local OPPOSITE = {
    [Enum.TextXAlignment.Left] = Enum.TextXAlignment.Right, [Enum.TextXAlignment.Right] = Enum.TextXAlignment.Left,
    [Enum.HorizontalAlignment.Left] = Enum.HorizontalAlignment.Right, [Enum.HorizontalAlignment.Right] = Enum.HorizontalAlignment.Left,
    [Enum.StartCorner.TopLeft] = Enum.StartCorner.TopRight, [Enum.StartCorner.TopRight] = Enum.StartCorner.TopLeft,
    [Enum.StartCorner.BottomLeft] = Enum.StartCorner.BottomRight, [Enum.StartCorner.BottomRight] = Enum.StartCorner.BottomLeft,
}

local function flipped(position)
    return UDim2.new(1 - position.X.Scale, -position.X.Offset, position.Y.Scale, position.Y.Offset)
end

local function turn(object)
    if object:IsA("GuiObject") then
        local anchor = object.AnchorPoint
        object.AnchorPoint, object.Position = Vector2.new(1 - anchor.X, anchor.Y), flipped(object.Position)
        if object:IsA("TextLabel") or object:IsA("TextBox") or object:IsA("TextButton") then
            object.TextXAlignment = OPPOSITE[object.TextXAlignment] or object.TextXAlignment
        end
        if object.LayoutOrder ~= 0 then
            local list = object.Parent and object.Parent:FindFirstChildOfClass("UIListLayout")
            if list and list.FillDirection == Enum.FillDirection.Horizontal then object.LayoutOrder = -object.LayoutOrder end
        end
    elseif object:IsA("UIPadding") then
        object.PaddingLeft, object.PaddingRight = object.PaddingRight, object.PaddingLeft
    elseif object:IsA("UIGridStyleLayout") then
        object.HorizontalAlignment = OPPOSITE[object.HorizontalAlignment] or object.HorizontalAlignment
        if object:IsA("UIGridLayout") then object.StartCorner = OPPOSITE[object.StartCorner] end
    elseif object:IsA("UICorner") then
        object.TopLeftRadius, object.TopRightRadius = object.TopRightRadius, object.TopLeftRadius
        object.BottomLeftRadius, object.BottomRightRadius = object.BottomRightRadius, object.BottomLeftRadius
    else
        return
    end
    object:SetAttribute("Turned", not object:GetAttribute("Turned") or nil)
end

local function align(object, rightToLeft)
    if FIXED[object.Name] then return end
    if (object:GetAttribute("Turned") == true) ~= rightToLeft then turn(object) end
    for _, child in ipairs(object:GetChildren()) do align(child, rightToLeft) end
end

function Window:Mirror(object)
    if self.RightToLeft then align(object, true) end
end

function Window:Flip(object, position)
    if not self.RightToLeft then return position end
    if not object:GetAttribute("Turned") then turn(object) end
    return flipped(position)
end

function Window:Put(object, position)
    position = self:Flip(object, position)
    if self.Places[object] then
        self.Places[object] = position
        if self.Crossing then return end -- _cross moves it there
    end
    object.Position = position
end

-- The way a finger has to move to get further: 1 is to the right, -1 to the left.
function Window:_forward() return self.RightToLeft and -1 or 1 end

-- What holds the window or a banner is placed on the screen and stays, only its content is turned.
function Window:_alignInside(holder)
    for _, object in ipairs(holder:GetChildren()) do align(object, self.RightToLeft) end
end

function Window:_setDirection(rightToLeft)
    if self.RightToLeft == rightToLeft then return end
    -- A window that is still being built is turned at the end.
    if not self.PageTitle then
        self.RightToLeft = rightToLeft
        return
    end
    local animated = self.Open.value > 0.5 and not (self.Reduced or self.Minimized or self.Morphing)
    if animated then self:_addGhost() else self:_endCrossing() end
    -- The value a closing menu shrinks back into would be on the other side.
    self:_closeMenu()
    self:_removeFadingMenu()
    self.RightToLeft = rightToLeft
    for object, place in pairs(self.Places) do object.Position = place end
    self:_alignInside(self.Holder)
    -- Minimised, the content lies in the icon.
    if self.Root.Parent ~= self.Holder then align(self.Root, rightToLeft) end
    for object in pairs(self.Places) do self.Places[object] = object.Position end
    self:_alignThumbs()
    if animated then self:_startCrossing() end
    self:_layout()
    for _, banner in ipairs(self.Banners) do self:_alignInside(banner.holder) end
    self:_stackBanners()
    self:_captureSoon()
    fire(self.OnDirectionChanged)
    self:_cross()
end

-- An open window turns around visibly: everything already has its new place, and what is in window.Places
-- glides there from the opposite one. Crossing is how much of that way is left. The content of these pieces
-- turns at once, so a picture of the old window, the ghost, lies above it, moves along and fades out.

-- What is hidden or scrolled out of sight is left out of the picture, as copying it would take too long.
-- Only what lies above keeps its frame and what gives it its height, because the rest of a list is placed below it.
local function leaveOut(object, picture)
    local from, to = picture.from, picture.to
    local function leave(child)
        if child.Archivable then
            child.Archivable = false
            table.insert(picture.left, child)
        end
    end
    local function isStretched(child)
        return child:IsA("GuiObject") and child.AutomaticSize ~= Enum.AutomaticSize.None and child.AbsoluteSize.Y > child.Size.Y.Offset * picture.scale + 0.5
    end
    for _, child in ipairs(object:GetChildren()) do
        if not child:IsA("GuiObject") then continue end
        local start = child.AbsolutePosition
        local stop = start + child.AbsoluteSize
        if not child.Visible or start.Y > to.Y then
            leave(child)
            continue
        end
        if child:IsA("ScrollingFrame") then table.insert(picture.scrolled, child) end
        local isOutside, stretched = start.X > to.X or stop.X < from.X or stop.Y < from.Y, isStretched(child)
        if isOutside and not (stretched and child:FindFirstChildOfClass("UIListLayout")) then
            for _, part in ipairs(child:GetChildren()) do
                if not (stretched and (part:IsA("UIPadding") or isStretched(part))) then leave(part) end
            end
        else
            leaveOut(child, picture)
        end
    end
end

function Window:_addGhost()
    slowFrames.skip = true
    local root = self.Root
    local picture = {from = root.AbsolutePosition, to = root.AbsolutePosition + root.AbsoluteSize, scale = self:_scale(), left = {}, scrolled = {}}
    leaveOut(root, picture)
    local copy = root:Clone()
    local ghost = {riders = {}}
    local function pair(from, to, deeper)
        local copies, index = to:GetChildren(), 0
        for _, object in ipairs(from:GetChildren()) do
            if not object.Archivable then continue end
            index += 1
            if self.Places[object] then table.insert(ghost.riders, {copy = copies[index], start = copies[index].Position, object = object}) end
            if deeper then pair(object, copies[index]) end
        end
    end
    pair(root, copy, true)
    for _, object in ipairs(picture.left) do object.Archivable = true end
    copy.Active = false
    -- An older ghost that is still fading stays above the new one.
    for _, other in ipairs(self.Ghosts) do other.group.ZIndex += 1 end
    ghost.group = create("CanvasGroup", {Name = "Ghost", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Interactable = false}, self.Holder)
    copy.Parent = ghost.group
    -- A copy forgets how far it was scrolled.
    local index = 0
    for _, object in ipairs(copy:GetDescendants()) do
        if object:IsA("ScrollingFrame") then
            index += 1
            if picture.scrolled[index] then object.CanvasPosition = picture.scrolled[index].CanvasPosition end
        end
    end
    self.ResizeArc:Clone().Parent = ghost.group
    ghost.fade = newSpring(0, 0.3, 1, function(value) ghost.group.GroupTransparency = math.clamp(value, 0, 1) end)
    table.insert(self.Ghosts, ghost)
    ghost.fade:To(1, nil, nil, function()
        ghost.group:Destroy()
        table.remove(self.Ghosts, table.find(self.Ghosts, ghost))
    end)
end

function Window:_startCrossing()
    local crossing = self.Crossing
    if crossing then
        -- Turned back on the way: the same spot, seen from the other side.
        crossing.value, crossing.velocity = 1 - crossing.value, -crossing.velocity
    else
        crossing = newSpring(1, 0.55, 1, function() self:_cross() end, 0.0005)
        self.Crossing = crossing
        self.SidebarStage.Size = UDim2.fromScale(1, 1)
    end
    crossing:To(0, nil, nil, function() self:_endCrossing() end)
end

function Window:_cross()
    if not self.Crossing then return end
    local value, width, lefts = self.Crossing.value, even(self.SizeX.value), {}
    for object, place in pairs(self.Places) do
        local room = object.Parent == self.Detail and self.DetailWidth or object.Parent == self.ControlArea and CONTROL_AREA or width
        local size = object.Size.X.Scale * room + object.Size.X.Offset
        local left = place.X.Scale * room + place.X.Offset - object.AnchorPoint.X * size
        -- A closed sidebar stays outside instead of flying across the window.
        local share = object == self.Sidebar and math.clamp(self.SidebarSpring.value, 0, 1) or 1
        local shift = math.floor(value * share * (room - 2 * left - size) + 0.5)
        object.Position = place + UDim2.fromOffset(shift, 0)
        lefts[object] = left + shift
    end
    for _, ghost in ipairs(self.Ghosts) do
        for _, rider in ipairs(ghost.riders) do
            rider.left = rider.left or lefts[rider.object]
            rider.copy.Position = rider.start + UDim2.fromOffset(lefts[rider.object] - rider.left, 0)
        end
    end
    self.ResizeArc.ImageTransparency = math.clamp(value, 0, 1)
    -- A pressed button is drawn somewhere else and has to come along.
    self.SidebarButton.follow()
    for _, button in ipairs(self.HeaderButtons) do button.follow() end
end

function Window:_endCrossing()
    if not self.Crossing then return end
    self.Crossing:Hold(0)
    self:_cross()
    self.Crossing = nil
    for _, ghost in ipairs(self.Ghosts) do
        ghost.fade:Stop()
        ghost.group:Destroy()
    end
    table.clear(self.Ghosts)
    self.SidebarStage.Size = STAGE_SIZE
    self:_captureSoon()
end

local function mergeTranslations(dictionaries)
    for language, texts in pairs(dictionaries) do
        if type(texts) == "table" then
            language = string.lower(language)
            local known = Library.Translations[language] or {}
            Library.Translations[language] = known
            for key, text in pairs(texts) do
                if type(text) == "string" and text ~= "" then known[key] = text end
            end
        end
    end
    Library._foreign, Library._patterns, Library._finished = {}, {}, {}
    for _, window in ipairs(Library.Windows) do
        if window.LanguagePicker then window.LanguagePicker:Refresh(window:_languageNames()) end
        window:SetLanguage(window.Language)
    end
end

-- A web address is read from the workspace copy and refreshed in the background, so only the very first
-- start has to wait for it. Hands every dictionary to `apply` and returns whether there was one.
local function fetchDictionary(source, apply)
    local function decode(text)
        local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
        return ok and type(data) == "table" and data or nil
    end
    local path = "SilenceUI/translations/" .. string.sub(string.gsub(source, "[^%w]", "_"), -80) .. ".json"
    local ok, cached = pcall(function() return isfile(path) and readfile(path) or nil end)
    cached = ok and cached or nil
    local function download()
        local loaded, text = pcall(function() return game:HttpGet(source) end)
        local data = loaded and text ~= cached and decode(text)
        if not data then return false end
        pcall(function()
            for _, folder in ipairs({"SilenceUI", "SilenceUI/translations"}) do
                if not isfolder(folder) then makefolder(folder) end
            end
            writefile(path, text)
        end)
        apply(data)
        return true
    end
    local data = cached and decode(cached)
    if not data then
        cached = nil
        return download()
    end
    apply(data)
    task.spawn(download)
    return true
end

-- Languages that were already fetched from a source with one file per language.
local fetchedLanguages = {}

function Library:AddTranslations(source)
    if type(source) == "table" then
        mergeTranslations(source)
        return true
    end
    if not string.find(source, "{}", 1, true) then return fetchDictionary(source, mergeTranslations) end
    self.LanguageFiles, fetchedLanguages = source, {}
    mergeTranslations({})
    return true
end

local function isAvailable(code)
    return Library.Translations[code] ~= nil or Library.LanguageFiles ~= nil and LANGUAGE_NAMES[code] ~= nil
end

local function fetchLanguage(code)
    if not Library.LanguageFiles or code == "en" or fetchedLanguages[code] or not LANGUAGE_NAMES[code] then return end
    fetchedLanguages[code] = true
    local source = string.gsub(Library.LanguageFiles, "{}", code)
    if not fetchDictionary(source, function(texts) mergeTranslations({[code] = texts}) end) then
        fetchedLanguages[code] = nil
    end
end

-- Fills each "{}" with the next value and "{2}" with the second one.
local function fill(text, ...)
    local values, index = {...}, 0
    if #values == 0 then return text end
    return (string.gsub(text, "{(%d*)}", function(number)
        index += 1
        return tostring(values[tonumber(number) or index])
    end))
end

local LIST_SEPARATORS = {"\n", "  ·  ", ", "}

-- The entries with "{}" as search patterns, the most specific one first.
local function patternsOf(language)
    local patterns = Library._patterns[language]
    if patterns then return patterns end
    patterns = {}
    for key, text in pairs(Library.Translations[language] or {}) do
        if string.find(key, "{}", 1, true) then
            local escaped = string.gsub(key, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
            table.insert(patterns, {Match = "^" .. string.gsub(escaped, "{}", "(.+)") .. "$", Text = text, Length = #string.gsub(key, "{}", "")})
        end
    end
    table.sort(patterns, function(a, b) return a.Length > b.Length end)
    Library._patterns[language] = patterns
    return patterns
end

-- Translates a text whose values are already filled in.
local function translateFinished(language, text)
    local known = Library.Translations[language]
    if not known then return text end
    if known[text] then return known[text] end
    for _, pattern in ipairs(patternsOf(language)) do
        local values = {string.match(text, pattern.Match)}
        if #values > 0 then
            for index, value in ipairs(values) do values[index] = translateFinished(language, value) end
            return fill(pattern.Text, table.unpack(values))
        end
    end
    for _, separator in ipairs(LIST_SEPARATORS) do
        if string.find(text, separator, 1, true) then
            local parts = string.split(text, separator)
            for index, part in ipairs(parts) do parts[index] = translateFinished(language, part) end
            return table.concat(parts, separator)
        end
    end
    return text
end

function Window:Translate(text, ...)
    text = tostring(text)
    local language = self.LanguageCode
    local script, own = Library.Translations[language], OWN_TEXTS[language]
    local known = script and script[text] or own and own[text]
    if known or not script or select("#", ...) > 0 or not string.find(text, "%a") then return fill(known or text, ...) end
    -- Texts with numbers keep changing, all others are worth remembering.
    local finished = Library._finished[language] or {}
    Library._finished[language] = finished
    if finished[text] then return finished[text] end
    local result = translateFinished(language, text)
    if not string.find(text, "%d") then finished[text] = result end
    return result
end

-- Shows a text on an object and keeps it translated when the language changes.
function Window:_say(object, property, text, ...)
    local values = {...}
    self:_bind(object, property, function() return self:Translate(text, table.unpack(values)) end)
end

-- "Auto" follows Roblox when the script has a dictionary for that language, and is English otherwise.
function Window:_resolveLanguage(language)
    if language ~= "Auto" then return string.lower(language) end
    -- Many languages can be chosen for experiences while Roblox's own menus stay English. Only the
    -- player's LocaleId knows about those, so it is asked first. It can also say English while Roblox
    -- itself is set to another language, which then counts.
    local locale = "en"
    for _, read in ipairs({
        function() return Players.LocalPlayer.LocaleId end,
        function() return LocalizationService.RobloxLocaleId end,
    }) do
        local ok, found = pcall(read)
        if ok and type(found) == "string" and found ~= "" and not string.match(string.lower(found), "^en") then
            locale = found
            break
        end
    end
    if string.match(string.lower(locale), "^en") then
        local read, device = pcall(function() return LocalizationService.SystemLocaleId end)
        device = read and string.match(string.lower(device), "^%a+")
        if device and DEVICE_LANGUAGES[device] and isAvailable(device) then return device end
    end
    locale = string.gsub(string.lower(locale), "_", "-")
    locale = LANGUAGE_ALIASES[locale] or locale
    if isAvailable(locale) then return locale end
    local short = string.match(locale, "^%a+") or "en"
    short = LANGUAGE_ALIASES[short] or short
    return isAvailable(short) and short or "en"
end

function Window:_languageName()
    if self.Language == "Auto" then return "Auto" end
    local code = string.lower(self.Language)
    return LANGUAGE_NAMES[code] or code
end

-- "Auto" or a code such as "de".
function Window:SetLanguage(language)
    self.Language = language
    local code = self:_resolveLanguage(language)
    self.LanguageCode = code
    if self.Destroyed then return end
    self:_setDirection(RIGHT_TO_LEFT[code] == true)
    -- A window that is still being built waits for its language, an open one changes as soon as it is there.
    if not self.PageTitle then return fetchLanguage(code) end
    task.spawn(fetchLanguage, code)
    if self.LanguagePicker then self.LanguagePicker:Set(self:_languageName(), true) end
    self:_closeMenu()
    self:_repaint()
    self:_setPageTitle(self.PageTitleText or "")
    if self._greet then self._greet() end
    if self.Searching then self:_filter(self.SearchBox.Text) end
end

---------------------------------------------------------------- icons

-- Icons the library itself needs. All other Lucide icons live in icons.luau.
Library.Icons = {
    ["search"] = "rbxassetid://121018724060431",
    ["x"] = "rbxassetid://110786993356448",
    ["minus"] = "rbxassetid://118026365011536",
    ["maximize-2"] = "rbxassetid://73085922906397",
    ["chevrons-up-down"] = "rbxassetid://131833120209646",
    ["check"] = "rbxassetid://93898873302694",
    ["panel-left"] = "rbxassetid://97419752870313",
    ["palette"] = "rbxassetid://86350350950064",
    ["folder"] = "rbxassetid://80846616596607",
    ["circle"] = "rbxassetid://130359823580534",
    ["circle-x"] = "rbxassetid://76821953846248",
    ["sparkles"] = "rbxassetid://138635884129147",
}

-- Symbols that point into the reading direction. They look the same upside down, so half a turn mirrors them.
local DIRECTED = {
    ["panel-left"] = true, ["panel-right"] = true, ["list"] = true,
    ["chevron-left"] = true, ["chevron-right"] = true, ["chevrons-left"] = true, ["chevrons-right"] = true,
    ["arrow-left"] = true, ["arrow-right"] = true, ["move-left"] = true, ["move-right"] = true,
    ["circle-arrow-left"] = true, ["circle-arrow-right"] = true, ["circle-chevron-left"] = true, ["circle-chevron-right"] = true,
    ["volume"] = true, ["volume-1"] = true, ["volume-2"] = true, ["volume-x"] = true,
}
-- These would stand on their head, so their picture is read backwards. That needs its size in pixels.
local MIRRORED = {["list-check"] = true, ["list-checks"] = true, ["list-todo"] = true}
local ICON_PIXELS = 1024
local directedImages, mirroredImages = {}, {}

local ICON_PACK = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/libraries/silenceui/icons.luau"
local iconPack

-- Library:AddIcon("my-icon", "rbxassetid://123")
function Library:AddIcon(name, image)
    if type(image) == "number" then image = "rbxassetid://" .. image end
    self.Icons[name] = image
end

function Library:AddIcons(icons)
    for name, image in pairs(icons) do self:AddIcon(name, image) end
end

local function readPack(source)
    local function load(read)
        return pcall(function() return loadstring(read(), "=SilenceUI.Icons")() end)
    end
    -- The loader keeps an up-to-date copy in the workspace.
    local ok, icons = load(function() return source or readfile("SilenceUI/icons.txt") end)
    if not source and (not ok or type(icons) ~= "table") then
        ok, icons = load(function()
            local text = game:HttpGet(ICON_PACK)
            if loadstring(text) then pcall(writefile, "SilenceUI/icons.txt", text) end
            return text
        end)
    end
    return ok and type(icons) == "table" and icons or nil
end

-- Adds the full Lucide set to Library.Icons. Without it, single icons are looked up when they are needed.
function Library:LoadIcons(source)
    local icons = readPack(source)
    for name, image in pairs(icons or {}) do
        if not self.Icons[name] then self.Icons[name] = image end
    end
    return icons ~= nil
end

-- Lucide has no brand logos, so these come from Simple Icons (CC0).
local BRANDS = {discord = "brand-discord.png", github = "brand-github.png"}

function Library:_findIcon(name)
    if BRANDS[name] then
        local ok, image = pcall(cachedImage, ASSET_URL .. BRANDS[name], BRANDS[name])
        BRANDS[name] = nil
        if ok then self.Icons[name] = image end
    end
    if not self.Icons[name] then
        -- The pack is large, so only the icons in use stay. Library:Clean() lets go of the rest.
        iconPack = iconPack or readPack() or {}
        -- The pack has no Discord logo, so a chat bubble stands in where images cannot be loaded.
        self.Icons[name] = iconPack[name] or name == "discord" and iconPack["message-circle"] or nil
    end
    local image = self.Icons[name]
    if image and DIRECTED[name] then directedImages[image] = true end
    if image and MIRRORED[name] then mirroredImages[image] = true end
    return image
end

-- Accepts "heart-pulse", "lucide:heart-pulse", "HeartPulse", an asset id or a content URL.
function Library:GetIcon(name)
    if name == nil or name == "" then return nil end
    if type(name) == "number" then return "rbxassetid://" .. name end
    if string.find(name, "://", 1, true) then return name end
    name = string.gsub(name, "^lucide:", "")
    local image = self:_findIcon(name)
    if not image then
        local kebab = string.gsub(name, "(%l)([%u%d])", "%1-%2")
        kebab = string.gsub(kebab, "(%d)(%u)", "%1-%2")
        image = self:_findIcon(string.lower(kebab))
    end
    return image
end

-- For logos: an asset id, a content URL, a web link to a PNG/JPEG, or a file in the workspace.
function Library:GetImage(source)
    if source == nil or source == "" then return nil end
    if type(source) == "number" then return "rbxassetid://" .. source end
    local ok, image = pcall(function()
        if string.find(source, "^https?://") then
            return cachedImage(source, string.sub(string.gsub(source, "[^%w%.]", "_"), -80))
        end
        if string.find(source, "://", 1, true) then return source end
        return getcustomasset(source)
    end)
    return ok and image or nil
end

local LOGOS = "https://raw.githubusercontent.com/silencedevs/SilenceScripts/refs/heads/main/assets/silence-logo-"
-- Holidays that move carry a year and need new dates every year.
local SEASONS = {
    {Logo = "new-year", From = "12-31", To = "12-31"},
    {Logo = "new-year", From = "01-01", To = "01-02"},
    {Logo = "valentines-day", From = "02-14", To = "02-14"},
    {Logo = "lunar-new-year", From = "2027-02-06", To = "2027-02-07"},
    {Logo = "ramadan", From = "2027-02-08", To = "2027-03-10"},
    {Logo = "st-patricks-day", From = "03-17", To = "03-17"},
    {Logo = "easter", From = "2027-03-26", To = "2027-03-29"},
    {Logo = "april-fools", From = "04-01", To = "04-01"},
    {Logo = "birthday", From = "05-28", To = "05-28"},
    {Logo = "pride", From = "06-01", To = "06-30"},
    {Logo = "independence-day", From = "07-04", To = "07-04"},
    {Logo = "diwali", From = "2027-10-29", To = "2027-10-29"},
    {Logo = "halloween", From = "10-01", To = "10-31"},
    {Logo = "thanksgiving", From = "2027-11-25", To = "2027-11-25"},
    {Logo = "christmas", From = "12-01", To = "12-30"},
}

-- The Silence logo of today. Windows and key prompts without a Logo use it, Logo = false shows none.
function Library:GetLogo()
    local today = os.date("%Y-%m-%d")
    for _, season in ipairs(SEASONS) do
        local day = string.sub(today, -#season.From)
        if day >= season.From and day <= season.To then return LOGOS .. season.Logo .. ".png" end
    end
    return LOGOS .. "square.png"
end

---------------------------------------------------------------- window

local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

local RADIUS = 32
local EDGE = 7 -- pages start this far down, so cards never reach the window's rounded corners
local MIN_SIZE, MAX_SIZE = Vector2.new(480, 360), Vector2.new(1300, 900)

function Window:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

-- Binds a property to a theme token or a function(theme). Library:Clean() forgets objects that are gone.
function Window:_bind(object, property, token)
    regainRights()
    local list = self.Bindings[object]
    if not list then
        list = {}
        self.Bindings[object] = list
    end
    list[property] = token
    object[property] = type(token) == "function" and token(self.Theme) or self.Theme[token]
    return object
end

function Window:_text(props, token, parent)
    local label = create("TextLabel", {
        Text = "", BackgroundTransparency = 1, FontFace = font(), TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    for key, value in pairs(props) do label[key] = value end
    if props.Text and props.Text ~= "" then self:_say(label, "Text", props.Text) end
    self:_bind(label, "TextColor3", token)
    label.Parent = parent
    return label
end

function Window:_directIcon(image)
    if directedImages[image.Image] then self:_bind(image, "Rotation", function() return self.RightToLeft and 180 or 0 end) end
    if not mirroredImages[image.Image] then return end
    self:_bind(image, "ImageRectOffset", function() return self.RightToLeft and Vector2.new(ICON_PIXELS, 0) or Vector2.zero end)
    self:_bind(image, "ImageRectSize", function() return self.RightToLeft and Vector2.new(-ICON_PIXELS, ICON_PIXELS) or Vector2.zero end)
end

function Window:_icon(name, size, token, props, parent)
    local image = create("ImageLabel", {
        BackgroundTransparency = 1, Image = Library:GetIcon(name) or "", Size = UDim2.fromOffset(size, size),
    })
    for key, value in pairs(props or {}) do image[key] = value end
    self:_bind(image, "ImageColor3", token)
    self:_directIcon(image)
    image.Parent = parent
    return image
end

-- Settings-style icon tile after iOS: the face darkens a little downwards, a fine light line runs along
-- the top and bottom edge, and the white symbol lets the tile shine through further down.
function Window:_tile(name, color, size, props, parent)
    local white = Color3.new(1, 1, 1)
    local edge = math.max(1, math.floor(size / 28 + 0.5))
    local tile = squircle(size * 0.25, {Size = UDim2.fromOffset(size, size), ImageColor3 = white})
    for key, value in pairs(props or {}) do tile[key] = value end
    local face = squircle(size * 0.25 - edge, {
        Position = UDim2.fromOffset(edge, edge), Size = UDim2.new(1, -edge * 2, 1, -edge * 2), ImageColor3 = white, ZIndex = 2,
    }, tile)
    -- Tinted Icons recolours every icon, like the tinted Home Screen.
    local function base(theme) return not self.TintedIcons and color or theme.Accent end
    self:_bind(create("UIGradient", {Rotation = 90}, tile), "Color", function(theme)
        local tone = base(theme)
        tile:SetAttribute("Tone", tone)
        face:SetAttribute("Tone", tone)
        if self.Flat then return ColorSequence.new(tone) end
        local bright, plain = tone:Lerp(white, 0.36), tone:Lerp(white, 0.05)
        local key = ColorSequenceKeypoint.new
        return ColorSequence.new({key(0, bright), key(0.25, plain), key(0.8, tone), key(1, tone:Lerp(white, 0.18))})
    end)
    self:_bind(create("UIGradient", {Rotation = 90}, face), "Color", function(theme)
        local tone = base(theme)
        if self.Flat then return ColorSequence.new(tone) end
        return ColorSequence.new(tone:Lerp(white, 0.05), tone:Lerp(Color3.new(), 0.04))
    end)
    local glyph = math.floor(size * 0.31 + 0.5) * 2
    local function symbol(offset, props)
        local image = create("ImageLabel", {
            BackgroundTransparency = 1, Image = Library:GetIcon(name) or "",
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, offset), Size = UDim2.fromOffset(glyph, glyph),
        }, tile)
        for key, value in pairs(props) do image[key] = value end
        self:_directIcon(image)
        return image
    end
    self:_bind(symbol(size / 28, {ImageColor3 = Color3.new(), ImageTransparency = 0.91, ZIndex = 3}), "Visible", function() return not self.Flat end)
    local shine = create("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(0, 0.24)}, symbol(0, {ZIndex = 4}))
    self:_bind(shine, "Enabled", function() return not self.Flat end)
    tile.Parent = parent
    return tile
end

---------------------------------------------------------------- regular glass

-- The edge of all glass after iOS: light catches the top and the bottom and fades into the rounded ends,
-- where a fine dark line takes over. `even` is for whole panels, their light runs all the way round.
local function edgeStroke(window, glass, shape, color, position, spec)
    local stroke = create("UIStroke", {Thickness = 0.6, Color = color, BorderStrokePosition = position}, shape)
    window:_bind(stroke, "Enabled", function() return not window.Flat end)
    window:_bind(create("UIGradient", {Rotation = 90}, stroke), "Transparency", function(theme)
        local colored = glass and glass.color(theme)
        local ends, middle = table.unpack(colored and spec.colored or theme.Dark and spec.dark or spec.light)
        stroke.Thickness = colored and 1 or 0.6
        local key = NumberSequenceKeypoint.new
        return NumberSequence.new({key(0, ends), key(0.3, middle), key(0.7, middle), key(1, ends)})
    end)
    return stroke
end

function Window:_edge(shape, even, glass)
    local place = Enum.BorderStrokePosition
    return {
        edgeStroke(self, glass, shape, Color3.new(1, 1, 1), place.Inner, {colored = {0.55, 0.8}, dark = {0.8, even and 0.86 or 0.97}, light = {0, even and 0.4 or 0.9}}),
        edgeStroke(self, glass, shape, Color3.new(), place.Outer, {colored = {0.8, 0.65}, dark = {even and 0.5 or 1, 0.5}, light = {0.89, even and 0.89 or 0.7}}),
    }
end

-- Without Liquid Glass everything is one plain colour. What floats above the page keeps its shadow and
-- looks like a card, and so does everything on light. On dark the rest is a little lighter than the window.
function Window:_glassColor(theme, floats)
    local color = theme.Glass
    if self.Flat then color = (floats or not theme.Dark) and theme.Card or theme.Window:Lerp(theme.Fill, 0.7) end
    return self.Tinted and color:Lerp(theme.Accent, theme.Dark and 0.22 or 0.14) or color
end

-- With Tinted Glass, buttons and the search field take on the full accent colour. Larger panels only get a
-- hint of it, so that text stays easy to read.
local COLORED = {Search = true, SidebarButton = true, HeaderButton = true}

-- Symbols and text on coloured glass: white, or black on very bright colours.
function Window:_ink(token, fade)
    return function(theme)
        if not self.Tinted then return theme[token] end
        local accent = theme.Accent
        local bright = accent.R * 0.299 + accent.G * 0.587 + accent.B * 0.114 > 0.72
        return (bright and Color3.new() or Color3.new(1, 1, 1)):Lerp(accent, fade or 0)
    end
end

-- Whether panels are opaque: on weak devices and without Liquid Glass.
function Window:_isSolid() return self.Reduced or self.Flat end

-- Frosted ("regular") glass. Roblox cannot sample what is behind a frame, so Capture()
-- redraws our own UI as blurred UIShadows inside the panel, under a 75 % tint.
-- `flat` skips the CanvasGroup, whose texture is rebuilt on every resize, where nothing lies behind.
-- Glass is brightest along its top and bottom edge. Colours can only be darkened by a gradient, so the
-- tint starts lighter on dark. `plain` leaves this out.
function Window:_glass(props, radius, parent, flat, plain)
    local glass = {}
    local holder = create("Frame", {BackgroundTransparency = 1})
    for key, value in pairs(props) do holder[key] = value end
    corner(holder, radius)
    glass.Shadow = create("UIShadow", {
        BlurRadius = UDim.new(0, 24), Offset = UDim2.fromOffset(0, 7), Color = Color3.new(), Transparency = 0.9,
    }, holder)

    local group = create(flat and "Frame" or "CanvasGroup", {Size = UDim2.fromScale(1, 1)}, holder)
    self:_bind(group, "BackgroundColor3", "Window")
    corner(group, radius)
    glass.Backdrop = create("Frame", {Name = "Backdrop", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, group)
    local tint = create("Frame", {Name = "Tint", Size = UDim2.fromScale(1, 1), ZIndex = 2}, group)
    local floats = props.Name == "Menu"
    local sheen = not floats and not plain
    -- The full colour of the glass, or nil for clear glass.
    function glass.color(theme) return self.Tinted and COLORED[props.Name] and theme.Accent or nil end
    -- Coloured glass lets a little shine through. The tint makes up for it, so the result is the exact
    -- colour, or `gain` times as strong while pressed.
    function glass.clear() return self:_isSolid() and 0 or 0.12 end
    function glass.tone(theme, gain)
        local color, clear = glass.color(theme), glass.clear()
        local function channel(value, behind) return math.clamp((math.min(value * gain, 1) - behind * clear) / (1 - clear), 0, 1) end
        return Color3.new(channel(color.R, theme.Window.R), channel(color.G, theme.Window.G), channel(color.B, theme.Window.B))
    end
    self:_bind(tint, "BackgroundColor3", function(theme)
        if glass.color(theme) then return glass.tone(theme, 1) end
        local color = self:_glassColor(theme, floats)
        return sheen and theme.Dark and not self.Flat and color:Lerp(Color3.new(1, 1, 1), 0.06) or color
    end)
    if sheen then
        local gradient = create("UIGradient", {Rotation = 90}, tint)
        self:_bind(gradient, "Enabled", function() return not self.Flat end)
        self:_bind(gradient, "Color", function(theme)
            local function key(position, value) return ColorSequenceKeypoint.new(position, Color3.new(value, value, value)) end
            if glass.color(theme) then return ColorSequence.new({key(0, 1), key(1, 0.96)}) end
            if theme.Dark then return ColorSequence.new({key(0, 1), key(0.13, 0.82), key(0.88, 0.82), key(1, 1)}) end
            return ColorSequence.new({key(0, 1), key(0.2, 0.975), key(0.5, 0.99), key(1, 1)})
        end)
    end
    if flat then corner(tint, radius) end
    self:_bind(tint, "BackgroundTransparency", function(theme)
        if glass.color(theme) then return glass.clear() end
        return self:_isSolid() and 0 or 1 - Library.GlassOpacity
    end)
    -- Text stays outside the CanvasGroup, which would soften it.
    local clip = create("Frame", {Name = "Clip", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 5}, holder)
    glass.Content = create("Frame", {Name = "Content", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, clip)

    local rim = create("Frame", {Name = "Rim", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4}, holder)
    corner(rim, radius)
    glass.Strokes = self:_edge(rim, floats, glass)
    glass.Shadow.Enabled = floats or not self:_isSolid()
    glass.Holder, glass.Group, glass.Tint, glass.Rim = holder, group, tint, rim
    holder.Parent = parent
    return glass
end

local IMAGE_COPIES, IMAGE_ALPHA, GOLDEN_ANGLE = 16, 0.17, 2.39996
local IMAGE_PROPERTIES = {"Image", "ImageColor3", "ImageRectOffset", "ImageRectSize", "ScaleType", "SliceCenter", "SliceScale", "TileSize", "Rotation"}
local FRAME_PROPERTIES = {"BackgroundColor3", "Rotation"}
-- Objects styled by a style sheet report this default colour although nothing is drawn.
local UNSTYLED = Color3.fromRGB(163, 162, 165)

-- Fills a glass backdrop with blurred copies of everything visible in `source` that touches the region.
function Window:_capture(backdrop, source, origin, size, blur, scale, foreign)
    backdrop:ClearAllChildren()
    if self:_isSolid() then return end
    scale = scale or self:_scale()
    local low, high = origin - Vector2.one * blur * 2, origin + size * scale + Vector2.one * blur * 2
    local order = 0

    local function shadow(target, color, transparency, mode)
        create("UIShadow", {
            BlurRadius = UDim.new(0, blur), Offset = UDim2.new(), Color = color, Transparency = transparency,
            ShowBehindParent = true, Mode = mode or Enum.ApplyShadowMode.Shape,
        }, target)
    end

    local function visit(object, clipLow, clipHigh)
        if not object:IsA("GuiObject") or not object.Visible or object.Name == "Lens" then return end
        local position, extent = object.AbsolutePosition, object.AbsoluteSize
        local far = position + extent
        local inside = far.X > clipLow.X and far.Y > clipLow.Y and position.X < clipHigh.X and position.Y < clipHigh.Y
        if inside and extent.X > 0 and extent.Y > 0 then
            local place = {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset((position.X - origin.X) / scale, (position.Y - origin.Y) / scale),
                Size = UDim2.fromOffset(extent.X / scale, extent.Y / scale),
            }
            local function proxy(class)
                order += 1
                local item = create(class, place, backdrop)
                item.ZIndex = order
                return item
            end
            -- Many faint copies around the original place add up to a blurred picture.
            local function smear(class, transparency, properties)
                local gradient = object:FindFirstChildOfClass("UIGradient")
                for copy = 1, IMAGE_COPIES do
                    local item = proxy(class)
                    for _, property in ipairs(properties) do item[property] = object[property] end
                    local distance, angle = blur * math.sqrt(copy / IMAGE_COPIES), copy * GOLDEN_ANGLE
                    item.Position += UDim2.fromOffset(math.cos(angle) * distance, math.sin(angle) * distance)
                    item[transparency] = 1 - (1 - object[transparency]) * IMAGE_ALPHA
                    if gradient then gradient:Clone().Parent = item end
                end
            end
            local ours = not foreign or object:IsDescendantOf(self.Root)
            if object.BackgroundTransparency < 0.85 and (ours or object.BackgroundColor3 ~= UNSTYLED) then
                if not ours and object:FindFirstChildOfClass("UIGradient") then
                    smear("Frame", "BackgroundTransparency", FRAME_PROPERTIES)
                else
                    local item = proxy("Frame")
                    local rounding = object:FindFirstChildOfClass("UICorner")
                    if rounding then rounding:Clone().Parent = item end
                    shadow(item, object.BackgroundColor3, object.BackgroundTransparency)
                end
            end
            local isImage = object:IsA("ImageLabel") or object:IsA("ImageButton")
            if not ours and isImage and object.Image ~= "" and object.ImageTransparency < 0.9 then
                smear("ImageLabel", "ImageTransparency", IMAGE_PROPERTIES)
            elseif ours and object:IsA("ImageLabel") and object.Image ~= "" and object.ImageTransparency < 0.9 then
                local item = proxy("Frame")
                local shaped = object.Name == "Squircle"
                corner(item, shaped and object:GetAttribute("Radius") or nil)
                shadow(item, object:GetAttribute("Tone") or object.ImageColor3, shaped and object.ImageTransparency or 0.6)
            elseif (object:IsA("TextLabel") or object:IsA("TextBox")) and object.Text ~= "" and object.TextTransparency < 0.9 then
                local item = proxy("TextLabel")
                item.Text, item.TextSize, item.FontFace = object.Text, object.TextSize, object.FontFace
                item.TextXAlignment, item.TextYAlignment = object.TextXAlignment, object.TextYAlignment
                item.TextWrapped, item.TextTransparency = object.TextWrapped, 1
                item.TextScaled, item.RichText = object.TextScaled, object.RichText
                shadow(item, object.TextColor3, 0.35, Enum.ApplyShadowMode.Text)
            end
        end
        if object.ClipsDescendants then
            clipLow = clipLow:Max(position)
            clipHigh = clipHigh:Min(far)
            if clipLow.X >= clipHigh.X or clipLow.Y >= clipHigh.Y then return end
        end
        local children = object:GetChildren()
        table.sort(children, function(a, b)
            return (a:IsA("GuiObject") and a.ZIndex or 0) < (b:IsA("GuiObject") and b.ZIndex or 0)
        end)
        for _, child in ipairs(children) do visit(child, clipLow, clipHigh) end
    end
    if typeof(source) == "Instance" then source = {source} end
    for _, object in ipairs(source) do visit(object, low, high) end
end

-- The top-level frames of the game's own interface and of the player list, lowest layer first.
function Window:_gameInterface()
    local layers = {}
    local function add(parent)
        for _, layer in ipairs(parent and parent:GetChildren() or {}) do
            if layer:IsA("ScreenGui") and layer.Enabled and layer ~= self.Gui then table.insert(layers, layer) end
        end
    end
    pcall(function() add(Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")) end)
    table.sort(layers, function(a, b) return a.DisplayOrder < b.DisplayOrder end)
    pcall(function()
        local list = service("CoreGui"):FindFirstChild("PlayerList")
        if list and list:IsA("ScreenGui") and list.Enabled then table.insert(layers, list) end
    end)
    local objects = {}
    for _, layer in ipairs(layers) do
        pcall(function() table.move(layer:GetChildren(), 1, #layer:GetChildren(), #objects + 1, objects) end)
    end
    return objects
end

local DAY_SKY, NIGHT_SKY = Color3.fromRGB(110, 195, 235), Color3.fromRGB(18, 24, 44)

local Lighting = service("Lighting")
local worldRay = RaycastParams.new()
worldRay.FilterType = Enum.RaycastFilterType.Exclude

-- The colour of the 3D world at a point of the screen. Invisible parts are looked through.
local function worldColor(x, y)
    local time = Lighting.ClockTime
    local night = time < 6 or time > 18
    local ray = workspace.CurrentCamera:ViewportPointToRay(x, y)
    worldRay.FilterDescendantsInstances = {}
    for _ = 1, 4 do
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, worldRay)
        if not hit then break end
        if hit.Instance:IsA("Terrain") or hit.Instance.Transparency < 0.7 then
            local ok, color = pcall(function()
                return hit.Instance:IsA("Terrain") and hit.Instance:GetMaterialColor(hit.Material) or hit.Instance.Color
            end)
            if not ok then break end
            return night and color:Lerp(Color3.new(), 0.6) or color
        end
        worldRay:AddToFilter(hit.Instance)
    end
    return night and NIGHT_SKY or DAY_SKY
end

local WORLD_COLUMNS, WORLD_ROWS = 6, 2

-- A soft picture of the 3D world for glass outside the window: a few blurred patches over their average.
-- Returns a function that follows the camera; `center` is the top centre of the glass on the screen.
function Window:_worldBlur(base, size, scale)
    local patches = {}
    local step = Vector2.new(size.X / WORLD_COLUMNS, size.Y / WORLD_ROWS)
    for row = 0, WORLD_ROWS - 1 do
        for column = 0, WORLD_COLUMNS - 1 do
            local patch = create("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(column * step.X, row * step.Y), Size = UDim2.fromOffset(step.X, step.Y)}, base)
            table.insert(patches, {
                shadow = create("UIShadow", {BlurRadius = UDim.new(0, 28), Offset = UDim2.new(), Transparency = 0.15, ShowBehindParent = true}, patch),
                middle = Vector2.new((column + 0.5) * step.X - size.X / 2, (row + 0.5) * step.Y) * scale,
            })
        end
    end
    return function(center, blend)
        local red, green, blue = 0, 0, 0
        for _, patch in ipairs(patches) do
            local color = patch.shadow.Color:Lerp(worldColor(center.X + patch.middle.X, center.Y + patch.middle.Y), blend)
            patch.shadow.Color = color
            red, green, blue = red + color.R, green + color.G, blue + color.B
        end
        base.BackgroundColor3 = Color3.new(red / #patches, green / #patches, blue / #patches)
    end
end

---------------------------------------------------------------- clear glass thumb

-- The white capsule used by switches and sliders, measured from iOS frame by frame. While pressed it
-- turns into a clear lens: a switch's track looks smaller behind it, a slider's stays the same, and
-- where the track leaves the glass it bends out to the rim. On a switch it runs on along the rim as a
-- thin line, so the card only shows inside a smaller round shape, the `wall`.
local THUMB_W, THUMB_H = 37, 24
local SWITCH_LENS = {width = 58, height = 39, zoomX = 0.88, zoomY = 0.8, wall = {near = 5.9, far = 7.3, top = 0.8, radius = 13}}
local SLIDER_LENS = {width = 60, height = 38, zoomX = 1, zoomY = 1, start = 0.5, curve = 5}

local FILLET_SIZE = Vector2.new(120, 96)

-- Our own files, loaded once when the first lens appears. Without them the glass is only a little plainer.
local glassFiles = {}

local function glassImage(file, props, parent)
    local image = create("ImageLabel", props, parent)
    image.BackgroundTransparency = 1
    local known = glassFiles[file]
    if not known then
        known = {waiting = {}}
        glassFiles[file] = known
        task.spawn(function()
            local ok, asset = pcall(cachedImage, ASSET_URL .. file, file)
            known.asset = ok and asset or ""
            for _, waiting in ipairs(known.waiting) do waiting.Image = known.asset end
            known.waiting = {}
        end)
    end
    if known.asset then image.Image = known.asset else table.insert(known.waiting, image) end
    return image
end

-- Past an end everything follows the finger less and less and never gets further than `limit`.
local function rubber(over, limit)
    return math.sign(over) * limit * (1 - 1 / (1 + 0.55 * math.abs(over) / limit))
end

-- A slider passes `describe`, which returns its track as {width, height, color, rest, first, fill, last}:
-- the track runs from first to last and is filled up to fill, `rest` is the colour behind that.
-- A switch passes `switch` = {track, low, high} instead.
-- All of these count from where the track begins, which is on the right in languages read from right to left.
function Window:_thumb(parent, describe, switch)
    describe = describe or function()
        return {width = switch.width, height = switch.height, color = switch.track.BackgroundColor3, first = 0, fill = switch.width, last = switch.width}
    end
    local shape = switch and SWITCH_LENS or SLIDER_LENS
    local thumb = {x = 0, stretch = 0}
    local restWidth, restHeight = THUMB_W, THUMB_H
    -- Whole screen pixels for the track, the gap and the thumb keep the gap equal on every side.
    local function measure()
        local scale = pixelRatio * self.BaseScale
        local function snap(value) return math.max(1, math.floor(value * scale + 0.5)) / scale end
        local gap = snap(2)
        switch.width, switch.height = snap(64), snap(28)
        restWidth, restHeight = snap(THUMB_W), switch.height - gap * 2
        switch.track.Size = UDim2.fromScale(switch.width / 64, switch.height / 28)
        thumb.x = gap + restWidth / 2 + thumb.progress * (switch.width - gap * 2 - restWidth)
    end
    local holder = create("Frame", {
        Name = "Thumb", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(THUMB_W, THUMB_H), ZIndex = 5,
    }, parent)
    corner(holder)
    -- Without its shadow a white thumb would vanish on a white card, so it stays on low quality.
    local shadow = create("UIShadow", {Name = "ThumbShadow", Color = Color3.new(), Transparency = 0.82}, holder)
    local solid = create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 10}, holder)
    corner(solid)
    local strokes, lens = nil, nil

    local function buildRim()
        strokes = {}
        local key = NumberSequenceKeypoint.new
        -- {inset, light thickness, colour, light rotation and transparency, dark rotation and transparency, dark thickness}
        -- The rim darkens what lies beneath it, most at both ends, with a bright line inside it at the
        -- top and bottom. On dark the rim is nearly black and the bright line fainter.
        for index, spec in ipairs({
            {0, 0.6, Color3.new(), 0, {key(0, 0.55), key(0.3, 0.8), key(0.7, 0.8), key(1, 0.55)}, 0, {key(0, 0.2), key(0.3, 0.35), key(0.7, 0.35), key(1, 0.2)}, 0.9},
            {0.6, 0.8, Color3.new(1, 1, 1), 90, {key(0, 0.4), key(0.1, 0.6), key(0.24, 1), key(0.76, 1), key(1, 0.4)}, 90, {key(0, 0.66), key(0.1, 0.86), key(0.24, 1), key(0.76, 1), key(1, 0.7)}, 0.5},
        }) do
            local frame = create("Frame", {
                Name = "Lens", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -spec[1] * 2, 1, -spec[1] * 2), ZIndex = 6,
            }, holder)
            corner(frame)
            local stroke = create("UIStroke", {Color = spec[3], BorderStrokePosition = Enum.BorderStrokePosition.Inner}, frame)
            self:_bind(stroke, "Thickness", function(theme) return theme.Dark and spec[8] or spec[2] end)
            local gradient = create("UIGradient", {}, stroke)
            self:_bind(gradient, "Rotation", function(theme) return theme.Dark and spec[6] or spec[4] end)
            self:_bind(gradient, "Transparency", function(theme)
                -- Along a switch's rim runs its own colour instead of the bright line.
                if index == 2 and switch and not theme.Dark then return NumberSequence.new(1) end
                return NumberSequence.new(theme.Dark and spec[7] or spec[5])
            end)
            table.insert(strokes, {stroke = stroke, frame = frame})
        end
    end

    local function buildLens()
        local group = create("CanvasGroup", {Name = "Lens", Size = UDim2.fromScale(1, 1), BackgroundColor3 = self.Theme.Card, ZIndex = 1}, holder)
        corner(group)
        lens = {group = group, funnels = {}}
        if not switch then
            lens.rest = create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 1}, group)
            corner(lens.rest)
        end
        lens.copy = create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2}, group)
        corner(lens.copy)
        -- While the white turns to glass the track behind it is still out of focus.
        lens.haze = create("UIShadow", {Name = "ThumbShadow", Offset = UDim2.new(), Enabled = false}, lens.copy)
        if switch then
            lens.outer = create("Frame", {Size = UDim2.fromScale(1, 1), ZIndex = 1}, group)
            lens.outerLight = create("UIGradient", {}, lens.outer)
            lens.wall = create("Frame", {ZIndex = 2}, group)
            corner(lens.wall, shape.wall.radius)
            lens.copy.ZIndex = 3
        end
        for side = -1, 1, 2 do
            local funnel = {side = side, bites = {}}
            if not switch then funnel.block = create("Frame", {ZIndex = 4}, group) end
            for index, edge in ipairs({"Bottom", "Top"}) do
                if switch then
                    -- Rounds off the sharp tip of the card between the wall and the track.
                    local offset, size = Vector2.zero, FILLET_SIZE
                    if side > 0 then offset, size = Vector2.new(FILLET_SIZE.X, 0), Vector2.new(-FILLET_SIZE.X, size.Y) end
                    if index == 2 then offset, size = Vector2.new(offset.X, FILLET_SIZE.Y), Vector2.new(size.X, -FILLET_SIZE.Y) end
                    funnel.bites[index] = {frame = glassImage("glass-fillet.png", {ZIndex = 4, ImageRectOffset = offset, ImageRectSize = size}, group)}
                else
                    local bite = create("Frame", {ZIndex = 5}, group)
                    funnel.bites[index] = {frame = bite, corner = corner(bite, 0), key = edge .. (side < 0 and "Left" or "Right") .. "Radius"}
                end
            end
            table.insert(lens.funnels, funnel)
        end
        -- Soft shade that follows the shape: strongest below the top edge, none at the bottom.
        local shade = glassImage("glass-shade.png", {Size = UDim2.fromScale(1, 1), ImageColor3 = Color3.new(), ZIndex = 6}, group)
        self:_bind(shade, "ImageTransparency", function(theme) return theme.Dark and 0.83 or 0.9 end)
    end

    -- Runs once per frame, after all springs have moved.
    function thumb.refract()
        if not holder.Parent or not lens then return end
        local track, turned = describe(), self.RightToLeft
        local press, glass = math.clamp(thumb.press.value, 0, 1), math.clamp(thumb.glass.value, 0, 1)
        local width, height = thumb.width, thumb.height
        local zoom = lerp(1, shape.zoomX, press)
        local white = Color3.new(1, 1, 1)
        -- On dark the glass itself is lighter than the card below it.
        local dark = self.Theme.Dark
        local _, strength = track.color:ToHSV()
        local lift = dark and lerp(0.1, 0.03, strength) or 0.05
        local color = track.color:Lerp(white, lift)
        local rest = not track.rest and color or dark and track.rest:Lerp(white, 0.075 * glass) or track.rest
        local trackHeight = track.height * lerp(1, shape.zoomY, press)
        -- Scale units keep fractions of a pixel, which offsets would drop.
        local function show(frame, from, to)
            local away = ((from + to) / 2 - thumb.x) * zoom / width
            frame.Position = UDim2.fromScale(turned and 0.5 - away or 0.5 + away, 0.5)
            frame.Size = UDim2.fromScale(math.max(to - from, 0) * zoom / width, trackHeight / height)
        end
        -- How far the real track reaches past each side of the glass. There a switch's copy runs on to the rim.
        local before, after = thumb.x - track.first - width / 2, track.last - thumb.x - width / 2
        local function beyond(reach) return switch and 5 * math.clamp(reach / 1.5, 0, 1) or 0 end
        show(lens.copy, track.first - beyond(before), track.fill + beyond(after))
        -- From here on left and right are those of the screen.
        local reaches = turned and {after, before} or {before, after}
        lens.copy.BackgroundColor3 = color
        local blurred = glass < 0.97 and track.fill > track.first
        lens.copy.BackgroundTransparency = blurred and 1 - glass * glass or 0
        lens.haze.Enabled = blurred
        if blurred then
            lens.haze.Color, lens.haze.Transparency = color, 0.3
            lens.haze.BlurRadius = UDim.new(0, 1 + 9 * (1 - glass))
        end
        if lens.rest then
            show(lens.rest, track.first, track.last)
            lens.rest.BackgroundColor3 = rest
        end
        local card = self.Theme.Card:Lerp(white, dark and 0.088 * glass or 0)
        local gap = (height - trackHeight) / 2
        local function put(funnel, object, from, to, top, bottom)
            if funnel.side > 0 then from, to = width - to, width - from end
            object.Position = UDim2.fromScale(from / width, top / height)
            object.Size = UDim2.fromScale((to - from) / width, (bottom - top) / height)
        end
        if switch then
            local wall = shape.wall
            local covered, sides = {}, {}
            for index, reach in ipairs(reaches) do
                covered[index] = math.clamp((reach + 7) / 3, 0, 1) * glass
                sides[index] = (wall.near * math.clamp((reach + 6) / 6, 0, 1) + (wall.far - wall.near) * math.clamp(reach / 12, 0, 1)) * glass
            end
            lens.outer.BackgroundColor3 = color
            -- Full where the track leaves the glass, fading along the top and bottom towards an open end.
            local key = NumberSequenceKeypoint.new
            lens.outerLight.Transparency = NumberSequence.new({
                key(0, 1 - covered[1]), key(0.27, 1 - covered[1]), key(0.42, 1 - math.max(covered[1], covered[2] * 0.7) * 0.6),
                key(0.58, 1 - math.max(covered[2], covered[1] * 0.7) * 0.6), key(0.73, 1 - covered[2]), key(1, 1 - covered[2]),
            })
            lens.wall.BackgroundColor3 = card
            lens.wall.Position = UDim2.fromScale(sides[1] / width, wall.top / height)
            lens.wall.Size = UDim2.fromScale((width - sides[1] - sides[2]) / width, 1 - wall.top * 2 / height)
            for index, funnel in ipairs(lens.funnels) do
                local transparency = 1 - math.clamp(reaches[index] / 1.5, 0, 1) * glass
                local from, size = sides[index] + 0.9, lerp(0.5, 1, math.clamp(reaches[index] / 12, 0, 1))
                for row, fillet in ipairs(funnel.bites) do
                    local image = fillet.frame
                    image.ImageColor3, image.ImageTransparency = color, transparency
                    if row == 1 then put(funnel, image, from, from + 5 * size, gap - 2.2 * size, gap + 1.8 * size) else put(funnel, image, from, from + 5 * size, height - gap - 1.8 * size, height - gap + 2.2 * size) end
                end
            end
        else
            local start, curve = shape.start, shape.curve * height / shape.height
            for index, funnel in ipairs(lens.funnels) do
                local amount = math.clamp((reaches[index] + 2) / 4, 0, 1) * glass
                funnel.block.BackgroundColor3 = index == (turned and 2 or 1) and track.fill > track.first and color or rest
                funnel.block.BackgroundTransparency = 1 - amount
                put(funnel, funnel.block, 0, start + curve, 0, height)
                -- Roblox limits a corner to half the side, so the small bite is made wider.
                local stop = start + curve * 2
                for row, bite in ipairs(funnel.bites) do
                    bite.frame.BackgroundColor3 = card
                    bite.corner[bite.key] = UDim.new(0, curve)
                    if row == 1 then put(funnel, bite.frame, start, stop, gap - 30, gap) else put(funnel, bite.frame, start, stop, height - gap, height - gap + 30) end
                end
            end
        end
        lens.group.BackgroundColor3 = card
    end

    function thumb.render()
        local press = thumb.press.value
        local glass = math.clamp(thumb.glass.value, 0, 1)
        if switch then measure() end
        thumb.width = lerp(restWidth, shape.width, press) * (1 + thumb.stretch)
        thumb.height = lerp(restHeight, shape.height, press) * (1 - thumb.stretch * 0.8)
        if switch then
            local x = thumb.x
            if self.Flat and press < 0.01 then
                -- A flat thumb never leaves the track: going too far presses it against the end.
                local half = restWidth / 2
                local left, right = math.max(x - half, 0), math.min(x + half, switch.width)
                x, thumb.width = (left + right) / 2, right - left
            end
            holder.Position = UDim2.fromScale(self.RightToLeft and 1 - x / 64 or x / 64, switch.height / 2 / 28)
            holder.Size = UDim2.fromScale(thumb.width / 64, thumb.height / 28)
        else
            local width, area = describe().width, 36
            holder.Position = UDim2.fromScale(self.RightToLeft and 1 - thumb.x / width or thumb.x / width, 0.5)
            holder.Size = UDim2.fromScale(thumb.width / width, thumb.height / area)
        end
        -- The lifted glass throws a wider shadow further down.
        shadow.BlurRadius = UDim.new(0, lerp(8, 12, glass))
        shadow.Offset = UDim2.fromOffset(0, lerp(switch and 0 or 1, 7, glass))
        solid.BackgroundTransparency = glass
        if glass > 0.01 then
            if not strokes then buildRim() end
            if not lens then buildLens() end
            for _, item in ipairs(strokes) do item.stroke.Transparency = 1 - glass end
            pendingLenses[thumb] = true
        elseif lens and thumb.glass.target == 0 then
            lens.group:Destroy()
            for _, item in ipairs(strokes) do item.frame:Destroy() end
            lens, strokes = nil, nil
        end
    end

    -- The shape swings, the change between white and glass is quicker and does not.
    thumb.press = newSpring(0, 0.27, 0.5, function() thumb.render() end)
    thumb.glass = newSpring(0, 0.12, 1, function() thumb.render() end)
    -- Jelly: driven by acceleration, so speeding up lengthens the lens and braking squashes it.
    local lastVelocity = 0
    thumb.jelly = newSpring(0, 2 * math.pi / 13.5, 0.45, function(value)
        thumb.stretch = math.clamp(value, -0.16, 0.12) * math.clamp(thumb.press.value, 0, 1)
        thumb.render()
    end)
    function thumb.move(x, velocity)
        if switch then thumb.progress = (x - switch.low) / (switch.high - switch.low) else thumb.x = x end
        if velocity and not self.Flat then
            thumb.jelly.velocity += math.clamp((math.abs(velocity) - math.abs(lastVelocity)) / 260, -1, 1)
            lastVelocity = velocity
            thumb.jelly:To(0)
        end
        thumb.render()
    end
    function thumb.down()
        if self.Flat then return end
        thumb.press:To(1, 0.27, 0.5)
        thumb.glass:To(1, 0.12)
    end
    function thumb.up()
        lastVelocity = 0
        if thumb.press.value == 0 and thumb.press.target == 0 then return end
        thumb.press:To(0, 0.44, 0.68)
        thumb.glass:To(0, 0.24)
    end
    thumb.Holder = holder
    return thumb
end

---------------------------------------------------------------- creating the window

-- A minimized game has almost no screen, so a window created then is placed once the game is opened again.
local function isTiny(size) return size.X < 50 or size.Y < 50 end

function Window:_scale() return self.Zoom.Scale end

-- Follows a pressed finger or mouse until it is let go, also outside of what was pressed.
local function follow(input, moved, ended)
    local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
    local moving, ending
    moving = UserInputService.InputChanged:Connect(function(changed)
        if changed == input or (mouse and changed.UserInputType == Enum.UserInputType.MouseMovement) then moved(changed) end
    end)
    ending = UserInputService.InputEnded:Connect(function(released)
        if released ~= input and not (mouse and released.UserInputType == input.UserInputType) then return end
        moving:Disconnect()
        ending:Disconnect()
        ended()
    end)
    return {moving, ending}
end

-- With sideways, a finger first has to move sideways or tap: moving up or down scrolls the page instead.
function Window:_drag(handle, begin, move, finish, sideways)
    self:_connect(handle.InputBegan, function(input)
        if not isPress(input) or self.ActiveInput then return end
        local start = input.Position
        local undecided = sideways and input.UserInputType == Enum.UserInputType.Touch
        local ignored = false
        if not undecided and begin(input) == false then return end
        self.ActiveInput = input
        self.DragConnections = follow(input, function(changed)
            if ignored or self.Destroyed then return end
            local delta = changed.Position - start
            if undecided then
                if math.max(math.abs(delta.X), math.abs(delta.Y)) < 8 then return end
                undecided = false
                ignored = math.abs(delta.Y) >= math.abs(delta.X)
                if ignored then return end
                start, delta = changed.Position, Vector3.zero
                begin(changed)
            end
            move(delta, changed)
        end, function()
            self.ActiveInput, self.DragConnections = nil, nil
            if ignored or self.Destroyed then return end
            if undecided then begin(input) end
            if finish then finish() end
        end)
    end)
end

function Window:_disconnect()
    for _, connection in ipairs(self.Connections) do connection:Disconnect() end
    for _, connection in ipairs(self.DragConnections or {}) do connection:Disconnect() end
    self.Connections, self.DragConnections = {}, nil
end

-- The "Auto" theme: light or dark as last chosen in a key prompt, otherwise like Roblox itself. Roblox has
-- no setting that scripts can read, but its own interface names the style sheet it uses.
local MODE_FILE = "SilenceUI/theme.txt"

local function robloxTheme()
    local found = "Light"
    pcall(function()
        for _, folder in ipairs(game:GetService("CoreGui"):GetChildren()) do
            if string.find(folder.Name, "^FoundationStyleSheets") then
                for _, sheet in ipairs(folder:GetChildren()) do
                    if string.find(sheet.Name, "Light", 1, true) then found = "Light" return end
                    if string.find(sheet.Name, "Dark", 1, true) then found = "Dark" end
                end
            end
        end
    end)
    return found
end

local function automaticTheme()
    local ok, saved = pcall(function() return isfile(MODE_FILE) and readfile(MODE_FILE) end)
    if ok and (saved == "Light" or saved == "Dark") then return saved end
    return robloxTheme()
end

-- Switching back to what Roblox uses means following Roblox again.
local function rememberMode(name)
    pcall(function()
        if name == robloxTheme() then
            if isfile(MODE_FILE) then delfile(MODE_FILE) end
            return
        end
        if not isfolder("SilenceUI") then makefolder("SilenceUI") end
        writefile(MODE_FILE, name)
    end)
end

-- What windows and key prompts have in common.
local function newBase(options)
    local base = setmetatable({
        Title = options.Title or "SilenceUI", Folder = options.Folder or "SilenceUI",
        Connections = {}, Bindings = {}, Places = {}, Ghosts = {}, RightToLeft = false, Flat = options.LiquidGlass == false,
        Accent = options.Accent, Tinted = false, TintedIcons = false, Greetings = options.Greetings, Banners = {},
        Quality = options.Quality or "Auto", Reduced = options.Quality == "Low",
        Logo = options.Logo ~= false and Library:GetImage(options.Logo or Library:GetLogo()) or nil, LogoColor = options.LogoBackground or Color3.new(),
    }, Window)
    base.Theme = setmetatable({}, {__index = function(_, token)
        if token == "Accent" and base.Accent then return base.Accent end
        return (Library.Themes[base.ThemeName] or Library.Themes.Light)[token]
    end})
    base:SetTheme(options.Theme or "Auto")
    if not base.ThemeName then base:SetTheme("Auto") end
    return base
end

-- Some executors fail at one of these places, so the next one is tried.
local GUI_PARENTS = {
    function() return gethui() end,
    function() return service("CoreGui") end,
    function() return Players.LocalPlayer:WaitForChild("PlayerGui", 10) end,
}

local function newGui()
    local gui = create("ScreenGui", {
        AutoLocalize = false,
        Name = HttpService:GenerateGUID(false), IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    for _, find in ipairs(GUI_PARENTS) do
        local placed = pcall(function() gui.Parent = find() end)
        if placed and gui.Parent then return gui end
    end
    error("[SilenceUI] this executor offers no place for the window")
end

function Library:CreateWindow(options)
    options = options or {}
    local window = newBase(options)
    window.Tabs, window.Flags, window.FlagOrder, window.HeaderButtons, window.Thumbs = {}, {}, {}, {}, {}
    window.SidebarOpen, window.PageTitleWidth = true, 0
    window.Keywords = options.Keywords or {}

    -- What the player chose under Appearance comes first, then the script's theme, then "Auto".
    local chosen = window:_savedValues()
    if chosen["SilenceUI/Theme"] then window:SetTheme(chosen["SilenceUI/Theme"]) end
    if chosen["SilenceUI/LiquidGlass"] ~= nil then window.Flat = chosen["SilenceUI/LiquidGlass"] == false end
    window.TabIconsOnly = chosen["SilenceUI/TabIconsOnly"] == true

    if options.Translations then Library:AddTranslations(options.Translations) end
    window.Clock = window:GetStart().clock or options.Clock or "Auto"
    window:SetLanguage(window:GetStart().language or options.Language or "Auto")

    window.Preferred, window.Scale = options.Size or Vector2.new(860, 580), options.Scale
    local size = window:_fit()
    window.Position = window:_inside(workspace.CurrentCamera.ViewportSize / 2, size)
    window.Size = size
    window.Unsized = isTiny(workspace.CurrentCamera.ViewportSize)

    local gui = newGui()
    window.Gui = gui

    local holder = create("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size.X, size.Y)}, gui)
    corner(holder, RADIUS * 1.4) -- rounder than the squircle, so the shadow never peeks out
    create("UIShadow", {BlurRadius = UDim.new(0, 50), Offset = UDim2.fromOffset(0, 18), Color = Color3.new(), Transparency = 0.6, Spread = UDim2.fromOffset(-4, -4), ShowBehindParent = true, ZIndex = -1}, holder)
    window.Holder = holder
    window.Zoom = create("UIScale", {}, holder)

    local root = create("Frame", {Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true}, holder)
    window.Root = root
    window:_bind(squircle(RADIUS, {Size = UDim2.fromScale(1, 1), ZIndex = 0}, root), "ImageColor3", "Window")

    window:_buildDetail()
    window:_buildSidebar(options)
    window:_buildControls()
    window:_buildResize()
    window:_buildHomeBar()
    window:_buildIcon(options)

    window:_showShadows()

    window.Overlay = create("Frame", {Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 80}, root)
    window:_alignInside(holder)
    for _, object in ipairs({window.Sidebar, window.Detail, window.ControlArea, window.Controls, window.TitleBlock, window.SidebarButton.Holder, window.PageTitle}) do
        window.Places[object] = object.Position
    end

    window.PositionX = newSpring(window.Position.X, 0.12, 1, function() window:_place() end, 0.05)
    window.PositionY = newSpring(window.Position.Y, 0.12, 1, function() window:_place() end, 0.05)
    window.SizeX = newSpring(size.X, 0.12, 1, function() window:_layout() end, 0.05)
    window.SizeY = newSpring(size.Y, 0.12, 1, function() window:_layout() end, 0.05)
    window.SidebarOpen = size.X >= 640
    window.SidebarSpring = newSpring(window.SidebarOpen and 1 or 0, 0.45, 1, function() window:_layout() end)
    window.Open = newSpring(0, 0.4, 0.85, function(value)
        window.Zoom.Scale = window.BaseScale * math.max(lerp(0.9, 1, value), 0.01)
    end)
    window:_place()
    window:_layout()
    window.Open.update(0)
    window.Open:To(1)

    window:_connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() window:_refit() end)
    window:_connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function() window:_refit() end)
    task.spawn(function() pcall(function() ContentProvider:PreloadAsync(gui:GetDescendants()) end) end)

    window:_connect(UserInputService.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and updatePixelRatio() then window:_alignThumbs() end
    end)

    if options.ToggleKey ~= false then
        local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
        window:_connect(UserInputService.InputBegan, function(input, processed)
            if not processed and input.KeyCode == toggleKey then window:Minimize(not window.Minimized) end
        end)
    end
    table.insert(Library.Windows, window)
    Library:_startCleaner()
    return window
end

-- Roblox draws its own bar over everything, so windows stay below it.
local function barHeight() return GuiService:GetGuiInset().Y end

-- Touch devices get smaller controls and a smaller window, phones even more than tablets.
-- Returns nil for desktops.
function Library:_compactSize(viewport)
    local phone = isPhone()
    if not phone and not (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) then return nil end
    local scale, share = phone and PHONE_SCALE or 0.85, phone and 0.3 or 0.33
    local width = math.min(math.sqrt(viewport.X * viewport.Y * share * 1.35), viewport.X - 24)
    local height = math.min(viewport.X * viewport.Y * share / width, viewport.Y - barHeight() - 24)
    -- Wide enough for the open sidebar and a page next to it, high enough for a few rows.
    width = math.min(math.max(width / scale, 700), (viewport.X - 16) / scale)
    height = math.min(math.max(height / scale, 330), (viewport.Y - barHeight() - 16) / scale)
    return Vector2.new(math.floor(width), math.floor(height)), scale
end

function Window:_fit()
    local viewport = workspace.CurrentCamera.ViewportSize
    local wanted = self.Preferred
    local compact, scale = Library:_compactSize(viewport)
    if compact and not self.Scale then
        self.BaseScale = scale
        if not self.Resized then return compact end
    else
        self.BaseScale = self.Scale or math.clamp(math.min(viewport.X / (wanted.X + 40), viewport.Y / (wanted.Y + 40)), 0.8, 1)
    end
    local room = (viewport - Vector2.new(24, barHeight() + 24)) / self.BaseScale
    return Vector2.new(math.min(wanted.X, room.X), math.min(wanted.Y, room.Y))
end

-- The closest position at which a window of this size is fully visible.
function Window:_inside(position, size)
    local viewport, bar = workspace.CurrentCamera.ViewportSize, barHeight()
    local half, middle = size * self.BaseScale / 2, (viewport.Y + bar) / 2
    return Vector2.new(
        math.clamp(position.X, math.min(half.X, viewport.X / 2), math.max(viewport.X - half.X, viewport.X / 2)),
        math.clamp(position.Y, math.min(bar + half.Y, middle), math.max(viewport.Y - half.Y, middle))
    )
end

function Window:_isMobile()
    return UserInputService.TouchEnabled and (isPhone() or not UserInputService.KeyboardEnabled)
end

function Window:_alignThumbs()
    for thumb in pairs(self.Thumbs) do thumb.render() end
end

function Window:_refit()
    if self.Destroyed then return end
    local viewport = workspace.CurrentCamera.ViewportSize
    if isTiny(viewport) or isTiny(self.Gui.AbsoluteSize) then return end
    local size = self:_fit()
    if self.Unsized then
        self.Unsized = false
        self.Position = viewport / 2
        self.IconSpot = Vector2.new(viewport.X / 2, barHeight() + 34)
        if size.X >= 640 then self:SetSidebar(true) end
    end
    if not self.Morphing and not self.Minimized then self.Zoom.Scale = self.BaseScale end
    self:_setRestore(nil)
    updatePixelRatio()
    self:_alignThumbs()
    self:_showHomeBar()
    self.Held = nil
    self.Size = size
    self.SizeX:Snap(size.X)
    self.SizeY:Snap(size.Y)
    local position = self:_inside(self.Position, size)
    self.PositionX:Snap(position.X)
    self.PositionY:Snap(position.Y)
    self.IconSpot = self:_partIcons(self:_clampIcon(self.IconSpot))
    self:_morph()
end

-- A dragged window may leave the screen on every side, as long as enough of its header stays to pull it back.
-- Left and Right are the edges of the screen; the header buttons take up more room than the window buttons.
local GRAB = {Left = 160, Right = 130, Height = 26}
local HOME_BAR = {Width = 130, Height = 4, Gap = 9, Touch = Vector2.new(240, 56)}

function Window:_reachable(left, top, width, height)
    local viewport, scale = workspace.CurrentCamera.ViewportSize, self.BaseScale
    local atLeft, atRight = GRAB.Left * scale, GRAB.Right * scale
    if self.RightToLeft then atLeft, atRight = atRight, atLeft end
    left = math.clamp(left, atLeft - width, viewport.X - atRight)
    -- Roblox's buttons in the corner would catch every touch, so the header must stick out next to or below them.
    local ok, buttons = pcall(function() return GuiService.TopbarInset.Min.X end)
    local isCovered = left + width < (ok and buttons or 0) + atLeft
    local highest = (isCovered and barHeight() or 0) + (GRAB.Height - HEADER) * scale
    -- With the bar below it, the whole window may leave at the top.
    local middle, reach = left + width / 2, HOME_BAR.Width * scale / 2
    if self.HomeBar.Visible and middle > reach and middle < viewport.X - reach then
        local isBarCovered = middle - reach < (ok and buttons or 0)
        highest = math.min(highest, (isBarCovered and barHeight() or 0) + 8 - height)
    end
    return left, math.clamp(top, highest, viewport.Y - GRAB.Height * scale)
end

-- Offsets drop fractions, so exact screen positions are given as a share of the screen.
function Window:_onScreen(x, y)
    local screen = self.Gui.AbsoluteSize
    return UDim2.fromScale(x / math.max(screen.X, 1), y / math.max(screen.Y, 1))
end

function Window:_place()
    if self.Held then
        -- The held spot stays under the pointer, even while the size is still changing.
        local width, height = self.SizeX.value * self.BaseScale, self.SizeY.value * self.BaseScale
        local left, top = self:_reachable(self.Held.X - width * self.Held.Share, self.Held.Top, width, height)
        self.PositionX:Hold(left + width / 2)
        self.PositionY:Hold(top + height / 2)
    end
    self.Position = Vector2.new(self.PositionX.value, self.PositionY.value)
    -- The window's corner must sit on a whole pixel, or children round unevenly and look off-centre.
    local half = Vector2.new(even(self.SizeX.value), even(self.SizeY.value)) * self.BaseScale / 2
    local left = math.floor((self.Position.X - half.X) * pixelRatio + 0.5) / pixelRatio
    local top = math.floor((self.Position.Y - half.Y) * pixelRatio + 0.5) / pixelRatio
    self.Holder.Position = self:_onScreen(left + half.X, top + half.Y)
end

function Window:_layout()
    local width, height = even(self.SizeX.value), even(self.SizeY.value)
    local open = self.SidebarSpring.value
    self.Holder.Size = UDim2.fromOffset(width, height)
    self:_place()
    self.Narrow = width < 640
    self.Scrim.Visible = self.Narrow and self.SidebarOpen
    self:Put(self.Sidebar, UDim2.fromOffset(lerp(-SIDEBAR - 24, INSET, open), INSET))
    local left = self.Narrow and 0 or math.floor((SIDEBAR + INSET) * math.max(open, 0) + 0.5)
    self:Put(self.Detail, UDim2.fromOffset(left, 0))
    self.DetailWidth = width - left
    self.Detail.Size = UDim2.new(1, -left, 1, 0)
    self:_header()
    self:_cross()
end

function Window:_setPageTitle(text)
    self.PageTitleText = text
    text = self:Translate(text)
    self.PageTitle.Text = text
    task.spawn(function()
        local width = textWidth(text, 17, SEMIBOLD)
        if self.Destroyed or self.PageTitle.Text ~= text then return end
        self.PageTitleWidth = width
        self:_header()
    end)
end

-- Phones shrink the whole window, so their window buttons are drawn larger to stay easy to hit.
local function controlScale() return isPhone() and 1.4 or 1 end
local function controlSize(grown) return lerp(41, 92, grown) * controlScale(), lerp(22, 36, grown) * controlScale() end

-- Header buttons are 46 apart, in the order they were added and the last one at the edge.
local function buttonPlace(index, count) return -35 - (count - index) * 46 end

-- A button needs 38 up to the next one. It starts to shrink when the sidebar button comes close and is gone
-- before they touch. Where both can stay side by side it keeps its size.
local function roomFor(distance, range) return math.clamp((distance - 38) / range, 0, 1) end

-- Logo and title sit in the sidebar and fade over to the window's header when it is collapsed.
function Window:_header()
    if not self.TitleBlock or not self.SidebarSpring then return end
    local open, grown = math.clamp(self.SidebarSpring.value, 0, 1), self.ControlSpring.value
    local closed = self.Narrow and 1 or 1 - open
    -- Where the window buttons end, with a gap behind them.
    local controls = lerp(39, 26, grown) + controlSize(grown)
    local button = lerp(16, controls, closed)
    -- In narrow windows the sidebar covers that place, so the button moves along to its right edge.
    local shift = self.Narrow and math.max(SIDEBAR + INSET + 4 - button, 0) or 0
    self:Put(self.SidebarButton.Holder, UDim2.fromOffset(button + shift * open + 19, 31))
    for index, glass in ipairs(self.HeaderButtons) do
        local distance = self.DetailWidth + buttonPlace(index, #self.HeaderButtons) - button - 19
        local size = math.max(roomFor(distance - shift, 4), roomFor(distance - shift * open, 46))
        glass.Zoom.Scale = math.max(size, 0.01)
        glass.Holder.Visible = size > 0
        glass.follow()
    end
    self.SidebarButton.follow()

    local inSidebar = open > 0.5
    local x, room
    if inSidebar then
        x = INSET + controls - lerp(4, 0, grown)
        room = SIDEBAR + INSET - x - 10
    else
        x = controls + 50
        room = self.SizeX.value / 2 - self.PageTitleWidth / 2 - x - 16
    end
    local block, gap = self.TitleBlock, self.LogoImage and 40 or 0
    self:Put(block, UDim2.fromOffset(x, 12))
    block.Size = UDim2.fromOffset(math.max(room, gap), 40)
    -- The page title is centred when that fits, and otherwise takes the space beside the header.
    local right = #self.HeaderButtons > 0 and #self.HeaderButtons * 46 + 16 or 14
    local left = button + 48 + (closed > 0.5 and self.LogoImage and 40 or 0)
    local inset = math.max(left, right)
    if (self.DetailWidth - self.PageTitleWidth) / 2 >= inset then
        left, right = inset, inset
    end
    self:Put(self.PageTitle, UDim2.fromOffset(left, 0))
    self.PageTitle.Size = UDim2.new(1, -left - right, 0, HEADER)
    self.PageTitle.TextTransparency = self.Narrow and math.min(open * 2, 1) or 0
    local hidden = 1 - math.clamp(math.abs(open - 0.5) * 2, 0, 1)
    for _, label in ipairs(self.TitleLabels) do label.TextTransparency = room - gap < 44 and 1 or hidden end
    if self.LogoImage then self.LogoImage.ImageTransparency, self.LogoImage.BackgroundTransparency = hidden, hidden end
end

---------------------------------------------------------------- detail pane

function Window:_buildDetail()
    local detail = create("Frame", {Name = "Detail", BackgroundTransparency = 1, ZIndex = 2}, self.Root)
    self.Detail = detail
    self.Pages = create("Frame", {Name = "Pages", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, EDGE), Size = UDim2.new(1, 0, 1, -EDGE - 4)}, detail)

    -- Scroll edge effect: content fades out under the title.
    local cover = create("Frame", {Name = "Cover", Position = UDim2.fromOffset(16, EDGE), Size = UDim2.new(1, -32, 0, HEADER + 14 - EDGE), ZIndex = 5}, detail)
    self:_bind(cover, "BackgroundColor3", "Window")
    create("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.02), NumberSequenceKeypoint.new(1, 1),
    })}, cover)

    self.PageTitle = self:_text({
        Name = "PageTitle", Text = "", FontFace = font(SEMIBOLD), TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.fromOffset(120, 0), Size = UDim2.new(1, -240, 0, HEADER), ZIndex = 7,
    }, "Label", detail)

    -- Own scroll indicator: Roblox's runs into the rounded corners.
    self.Indicator = create("Frame", {Name = "Lens", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(3, 40), BackgroundTransparency = 1, ZIndex = 4}, detail)
    corner(self.Indicator)
    self:_bind(self.Indicator, "BackgroundColor3", "Tertiary")
    self.IndicatorFade = newSpring(0, 0.3, 1, function(value) self.Indicator.BackgroundTransparency = 1 - math.clamp(value, 0, 1) end)

    local grip = create("Frame", {Name = "Grip", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEADER), ZIndex = 6, Active = true}, detail)
    self:_moveHandle(grip)

    local button = self:_glass({Name = "SidebarButton", Size = UDim2.fromOffset(38, 38), ZIndex = 8}, nil, detail, true)
    self:_icon("panel-left", 19, self:_ink("Label"), {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, button.Content)
    self.SidebarButton = button
    self:_pressable(button, function() self:SetSidebar(not self.SidebarOpen) end)
end

-- A maximised window returns to its former size as soon as it is dragged.
function Window:_moveHandle(handle, pressed)
    local pointer, share, top
    self:_drag(handle, function(input)
        self:_closeMenu()
        self:_removeFadingMenu()
        local size = Vector2.new(self.SizeX.value, self.SizeY.value) * self.BaseScale
        pointer = input.Position.X
        share = (pointer - self.Position.X) / size.X + 0.5
        top = self.Position.Y - size.Y / 2
        if pressed then pressed(true) end
    end, function(delta)
        if self.Restore then
            if delta.Magnitude < 6 then return end
            self.Size = self.Restore.size
            self:_setRestore(nil)
            self.SizeX:To(self.Size.X, 0.35, 1)
            self.SizeY:To(self.Size.Y, 0.35, 1)
        end
        self.Held = {X = pointer + delta.X, Share = share, Top = top + delta.Y}
        self:_place()
    end, function()
        if pressed then pressed(false) end
    end)
end

-- The bar and the arc in the corner look alike.
local function handleColor(theme) return theme.Dark and hex("C8C8CC") or hex("454545") end

-- On phones and tablets a bar below the window moves it as well, like the one at the bottom of an iPad.
function Window:_buildHomeBar()
    local touch = create("Frame", {
        Name = "HomeBar", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 1),
        Size = UDim2.fromOffset(HOME_BAR.Touch.X, HOME_BAR.Touch.Y), ZIndex = 90, Active = true,
    }, self.Holder)
    local bar = self:_bind(create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5)}, touch), "BackgroundColor3", handleColor)
    corner(bar)
    local swell = newSpring(0, 0.3, 0.7, function(value)
        bar.Size = UDim2.fromOffset(lerp(HOME_BAR.Width, HOME_BAR.Width + 12, value), lerp(HOME_BAR.Height, HOME_BAR.Height + 1, value))
        bar.Position = UDim2.new(0.5, 0, 0, HOME_BAR.Gap + HOME_BAR.Height / 2)
    end)
    swell.update(0)
    self.HomeBar = touch
    self:_moveHandle(touch, function(isPressed) swell:To(isPressed and 1 or 0) end)
    self:_showHomeBar()
end

-- A maximised window leaves no room for the bar.
function Window:_showHomeBar()
    self.HomeBar.Visible = self.Restore == nil and self:_isMobile()
end

-- How glass answers to a finger, measured on an iPad. Pressed it grows by the same amount whatever its size,
-- so a small button grows a lot and a long field hardly. Pulled it follows a little and gets longer in that
-- direction and thinner in the other, easily at first and then ever harder up to a limit. Let go it springs back past its size.
-- On dark it lights up, most where the finger is. On light the glass is white already, so only the symbol
-- turns greyer.
-- Movement is a share of the size, so sideways a long field would go much too far. `Sideways` limits that.
local PRESS = {
    Growth = 16, MaxGrowth = 0.36, Reach = 280, Shift = 0.24, Stretch = 0.165, Sideways = 1.6,
    Down = {0.2, 0.7}, Pull = {0.12, 1}, Release = {0.38, 0.375},
}

-- Stretched corners would turn a circle into a pill. While pressed, round glass is drawn with pictures of a
-- circle instead, which become a clean oval.
local function newOval(glass, body)
    local fill = glassImage("glass-round.png", {Name = "Lens", Size = UDim2.fromScale(1, 1), Visible = false}, body)
    local images = {fill}
    local sheen = glass.Tint:FindFirstChildOfClass("UIGradient")
    if sheen then sheen:Clone().Parent = fill end
    for index, stroke in ipairs(glass.Strokes) do
        -- The first line lies inside the edge, the second one outside.
        local grow = index == 1 and 0 or 1.2
        local ring = glassImage("glass-ring.png", {
            Name = "Lens", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, grow, 1, grow), ZIndex = 4, Visible = false,
        }, body)
        stroke:FindFirstChildOfClass("UIGradient"):Clone().Parent = ring
        table.insert(images, ring)
    end
    -- Shown only once the pictures are there, or the button would vanish for a moment.
    local oval = {shown = false, ready = false, fill = fill}
    task.spawn(function()
        local function loading()
            for _, file in ipairs({"glass-round.png", "glass-ring.png"}) do
                if not glassFiles[file].asset then return true end
            end
        end
        while loading() do task.wait() end
        for _, image in ipairs(images) do
            if image.Image == "" then return end
        end
        pcall(function() service("ContentProvider"):PreloadAsync(images) end)
        oval.ready = true
    end)
    function oval.show(shown)
        shown = shown and oval.ready
        -- Copied every time, because the theme can change while the button springs back.
        if shown then
            local tint = glass.Tint
            fill.ImageColor3 = glass.Group.BackgroundColor3:Lerp(tint.BackgroundColor3, 1 - tint.BackgroundTransparency)
            for index, stroke in ipairs(glass.Strokes) do
                images[index + 1].ImageColor3 = stroke.Color
                images[index + 1].UIGradient.Transparency = stroke:FindFirstChildOfClass("UIGradient").Transparency
            end
            local gradient = fill:FindFirstChildOfClass("UIGradient")
            if gradient then gradient.Color = sheen.Color end
        end
        if shown == oval.shown then return end
        oval.shown = shown
        for _, image in ipairs(images) do image.Visible = shown end
        glass.Group.Visible, glass.Rim.Visible = not shown, not shown
    end
    return oval
end

local function pulled(distance) return math.sign(distance) * (1 - math.exp(-math.abs(distance))) end

-- The holder keeps its place in the layout. What is drawn moves into a body, which can change its shape.
-- With `raised` the body is above everything else in the window while it moves.
-- Coloured glass does not turn white, its own colour gets stronger: blue becomes cyan.
function Window:_elastic(glass, raised)
    local holder = glass.Holder
    holder.AnchorPoint = Vector2.new(0.5, 0.5)
    local drawn = holder:GetChildren()
    local body = create("Frame", {
        Name = "Body", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
    }, holder)
    for _, object in ipairs(drawn) do object.Parent = body end
    local zoom = create("UIScale", {}, body)
    local light, direction, press, pullX, pullY
    local growth, slim, sideways, symbols = 0, 1, 1, {}
    local oval, sideX, sideY, strength, stage = nil, 0, 0, 1, nil
    local round, isLightRound = false, false

    -- Glass can change its size while it is pressed, like a search button that opens into a field.
    -- A header button that shrinks away keeps its shape and is scaled as a whole.
    local function measure()
        local size = holder.AbsoluteSize / self:_scale() / (glass.Zoom and glass.Zoom.Scale or 1)
        local long = math.max(size.X, size.Y, 1)
        slim = (math.min(size.X, size.Y) / long) ^ 0.4
        sideways = math.min(PRESS.Sideways * size.Y / math.max(size.X, 1), 1)
        growth = math.min(PRESS.Growth / long, PRESS.MaxGrowth)
        if self.Flat then growth = -growth / 5 end
        round = math.abs(size.X - size.Y) < 1
    end

    -- The stage lies exactly over the holder, also when the layout changes meanwhile.
    local function raise(active)
        if not active then
            if stage and not self.Destroyed then
                body.Parent = holder
                stage:Destroy()
                stage = nil
            end
            return
        end
        local root = holder:FindFirstAncestor("Root")
        if not root then return end
        -- While the window minimises, its content lies in a layer with another scale.
        local scale = root.AbsoluteSize.X / math.max(root.Parent.Size.X.Offset, 1)
        if scale <= 0 then return end
        local place = (holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition) / scale
        local shrunk = glass.Zoom and glass.Zoom.Scale or 1
        local size = holder.AbsoluteSize / scale / shrunk
        if not stage then
            stage = create("Frame", {Name = "Lens", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 45}, root)
            create("UIScale", {}, stage)
            body.Parent = stage
        end
        self:Put(stage, UDim2.fromOffset(self.RightToLeft and root.AbsoluteSize.X / scale - place.X or place.X, place.Y))
        stage.Size = UDim2.fromOffset(size.X, size.Y)
        stage.UIScale.Scale = shrunk
        stage.Visible = holder.Visible
    end
    function glass.follow() if stage then raise(true) end end

    local function draw()
        measure()
        zoom.Scale = 1 + growth * press.value
        local x, y = pullX.value * sideways, pullY.value
        local stretch = math.exp(PRESS.Stretch * math.sqrt(slim) * (x * sideX - y * sideY))
        local active = press.target == 1 or press.value ~= 0 or x ~= 0 or y ~= 0
        if raised then raise(active) end
        if oval then oval.show(active and round and not self.Flat) end
        if light then light.Visible = isLightRound == round end
        body.Size = UDim2.fromScale(stretch, 1 / stretch)
        body.Position = UDim2.fromScale(0.5 + PRESS.Shift * slim * x, 0.5 + PRESS.Shift * slim * y)
        for symbol, size in pairs(symbols) do symbol.Size = UDim2.fromOffset(size.X.Offset * stretch, size.Y.Offset / stretch) end
    end
    press, pullX, pullY = newSpring(0, 0.2, 0.7, draw, 0.004), newSpring(0, 0.12, 1, draw, 0.004), newSpring(0, 0.12, 1, draw, 0.004)

    local glow = newSpring(0, 0.18, 1, function(value)
        value = math.clamp(value, 0, 1)
        local color = glass.color(self.Theme)
        if color then
            local tone = glass.tone(self.Theme, 1 + 0.65 * strength * value)
            glass.Tint.BackgroundColor3 = tone
            if oval then oval.fill.ImageColor3 = self.Theme.Window:Lerp(tone, 1 - glass.clear()) end
        end
        if light then light[light:IsA("ImageLabel") and "ImageTransparency" or "BackgroundTransparency"] = color and 1 or 1 - value end
    end)
    local function aim(input)
        local offset = Vector2.new(input.Position.X, input.Position.Y) - body.AbsolutePosition - body.AbsoluteSize / 2
        -- Away from the glass the light gets weaker.
        local half = body.AbsoluteSize / 2
        local outside = Vector2.new(math.max(math.abs(offset.X) - half.X, 0), math.max(math.abs(offset.Y) - half.Y, 0)).Magnitude
        local away = math.clamp(outside / (150 * self:_scale()), 0, 1)
        if glass.color(self.Theme) then
            strength = 1 - 0.55 * away
            if glow.target == 1 then glow.update(glow.value) end
            return
        end
        if not direction then return end
        direction.Rotation = math.deg(math.atan2(offset.Y, offset.X))
        if not self.Theme.Dark then
            direction.Transparency = NumberSequence.new(0.55)
            return
        end
        -- In the middle both sides are equally bright.
        local lean = 0.06 * math.clamp(offset.Magnitude / half.Y, 0, 1)
        local middle = 0.71 + 0.12 * away
        direction.Transparency = NumberSequence.new(middle + lean, middle - lean)
    end

    local held
    return body, function(input)
        if not isPress(input) or held then return end
        held = true
        local start = input.Position
        measure()
        if next(symbols) == nil then
            for _, object in ipairs(body:GetDescendants()) do
                if object:IsA("ImageLabel") and object.Size.X.Offset > 0 and object.Size.X.Scale == 0 then symbols[object] = object.Size end
            end
        end
        press:To(1, table.unpack(PRESS.Down))
        if not self.Flat then
            if round and not oval then oval = newOval(glass, body) end
            -- Without the picture of a circle a plain round frame lights up.
            local missing = round and glassFiles["glass-round.png"].asset == ""
            if light and (isLightRound ~= round or missing and light:IsA("ImageLabel")) then
                light:Destroy()
                light = nil
            end
            if not light and not glass.color(self.Theme) then
                if round and not missing then
                    light = glassImage("glass-round.png", {Name = "Lens", ImageTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 15}, body)
                else
                    light = create("Frame", {Name = "Lens", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 15}, body)
                    corner(light)
                end
                isLightRound = round
                direction = create("UIGradient", {}, light)
            end
            aim(input)
            glow:To(1, 0.18)
        end
        follow(input, function(changed)
            if self.Destroyed or self.Flat then return end
            local delta = (changed.Position - start) / (PRESS.Reach * self:_scale())
            pullX:To(pulled(delta.X), table.unpack(PRESS.Pull))
            pullY:To(pulled(delta.Y), table.unpack(PRESS.Pull))
            sideX, sideY = pullX.value < 0 and -1 or 1, pullY.value < 0 and -1 or 1
            aim(changed)
        end, function()
            held = false
            if self.Destroyed then return end
            for _, spring in ipairs({press, pullX, pullY}) do spring:To(0, table.unpack(PRESS.Release)) end
            -- Kept from here on, so springing back past the middle also makes it a little thinner.
            sideX, sideY = pullX.value < 0 and -1 or 1, pullY.value < 0 and -1 or 1
            glow:To(0, 0.45)
        end)
    end
end

-- Pulled away and let go outside, a button does nothing.
function Window:_pressable(glass, callback)
    local _, down = self:_elastic(glass, true)
    local hit = create("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20}, glass.Holder)
    self:_connect(hit.InputBegan, down)
    self:_connect(hit.Activated, function() callback() end)
end

function Window:_copyLink(options)
    local copy = setclipboard or toclipboard
    local copied = type(copy) == "function" and pcall(copy, options.Link)
    self:Notify({
        Title = options.Title or "Link", Icon = options.Icon or "link", Color = options.Color,
        Text = copied and "Link copied. Paste it into your browser." or options.Link,
    })
end

-- Round glass button at the end of the header. With a Link it copies the address, because Roblox does not let
-- scripts open a browser:
--   window:AddButton({Icon = "discord", Title = "Discord", Link = "https://discord.gg/..."})
--   window:AddButton({Icon = "refresh-cw", Callback = function() ... end})
-- Light to dark and back, remembered for every script whose theme is "Auto".
function Window:_switchMode()
    local name = self.Theme.Dark and "Light" or "Dark"
    self:SetTheme(name)
    rememberMode(name)
end

function Window:_modeIcon(symbol)
    self:_bind(symbol, "Image", function(theme) return Library:GetIcon(theme.Dark and "sun" or "moon") or "" end)
end

function Window:AddButton(options)
    local glass = self:_glass({
        Name = "HeaderButton", Size = UDim2.fromOffset(38, 38), ZIndex = 8,
    }, nil, self.Detail, true)
    local symbol = self:_icon(options.Icon or "link", 19, self:_ink("Label"), {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, glass.Content)
    self:_pressable(glass, function()
        if options.Link then self:_copyLink(options) end
        fire(options.Callback)
    end)
    glass.Zoom = create("UIScale", {}, glass.Holder)
    table.insert(self.HeaderButtons, glass)
    for index, button in ipairs(self.HeaderButtons) do
        self:Put(button.Holder, UDim2.new(1, buttonPlace(index, #self.HeaderButtons), 0, 31))
    end
    self.Places[glass.Holder] = glass.Holder.Position
    self:_header()
    return symbol
end

function Window:SetSidebar(open)
    self.SidebarOpen = open
    self:_closeMenu()
    self.Scrim.Visible = self.Narrow and open
    -- Frames only clip to rectangles. A CanvasGroup follows the rounded corner but softens text,
    -- so the sidebar sits in one just while it moves.
    self.Sidebar.Parent = self.SidebarStage
    self.SidebarSpring:To(open and 1 or 0, nil, nil, function()
        self.Sidebar.Parent = self.Root
        self._refreshSearch()
    end)
end

---------------------------------------------------------------- window buttons

-- Drawn from Apple's proportions; each image covers the whole button. Falls back to Lucide.
local function windowGlyph(file, fallback)
    local ok, image = pcall(cachedImage, ASSET_URL .. file, file)
    return ok and image or Library:GetIcon(fallback)
end

-- While maximised, the green button shows the triangles pointing inwards.
function Window:_setRestore(restore)
    self.Restore = restore
    self:_showHomeBar()
    if self.ZoomGlyph then self.ZoomGlyph.Image = restore and self.ShrinkImage or self.ExpandImage end
end

function Window:_buildControls()
    local glass = self:_glass({Name = "Controls", ZIndex = 40}, nil, self.Root, true)
    local specs = {
        {soft = hex("E07365"), vivid = hex("FB0B18"), glyph = "x", file = "window-close.png", ink = hex("A10000"), run = function() self:Destroy() end},
        {soft = hex("EEC161"), vivid = hex("FDC800"), glyph = "minus", file = "window-minimize.png", ink = hex("A06C07"), run = function() self:Minimize(true) end},
        {soft = hex("79C360"), vivid = hex("01CA48"), glyph = "maximize-2", file = "window-expand.png", ink = hex("006E01"), run = function() self:ToggleMaximize() end},
    }
    for index, spec in ipairs(specs) do
        spec.dot = create("TextButton", {Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5)}, glass.Content)
        corner(spec.dot)
        -- Each button throws a little of its colour onto the glass.
        spec.glow = create("UIShadow", {BlurRadius = UDim.new(0, 12), Offset = UDim2.fromOffset(0, 6), Color = spec.vivid, Transparency = 1}, spec.dot)
        spec.icon = create("ImageLabel", {
            BackgroundTransparency = 1, Image = windowGlyph(spec.file, spec.glyph), ImageColor3 = spec.ink, ImageTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
        }, spec.dot)
        self:_connect(spec.dot.Activated, function()
            if self.ControlSpring.target == 1 and self.ControlSpring.value > 0.7 then spec.run() else self:_expandControls(true) end
        end)
    end

    self.ControlArea = create("Frame", {Name = "ControlArea", BackgroundTransparency = 1, Size = UDim2.fromOffset(CONTROL_AREA, CONTROL_AREA), ZIndex = 40}, self.Root)
    self.Controls, glass.Holder.Parent = glass.Holder, self.ControlArea
    local function place(object, x, y, width, height)
        self:Put(object, UDim2.fromScale(x / CONTROL_AREA, y / CONTROL_AREA))
        object.Size = UDim2.fromScale(width / CONTROL_AREA, height / CONTROL_AREA)
    end

    self.ZoomGlyph, self.ExpandImage = specs[3].icon, specs[3].icon.Image
    self.ShrinkImage = windowGlyph("window-shrink.png", "minimize-2")
    self.ControlSpring = newSpring(0, 0.35, 0.8, function(value)
        -- Shares of the parent keep fractions of a point, so the growth has no pixel steps.
        local scale, width, height = controlScale(), controlSize(value)
        place(glass.Holder, lerp(22, 14, value), 31 - height / 2, width, height)
        local dot = lerp(6, 20, value) * scale
        for index, spec in ipairs(specs) do
            self:Put(spec.dot, UDim2.fromScale(0.5 + (index - 2) * lerp(10, 28, value) * scale / width, 0.5))
            spec.dot.Size = UDim2.fromScale(dot / width, dot / height)
            spec.dot.BackgroundColor3 = spec.soft:Lerp(spec.vivid, math.clamp(value, 0, 1))
            spec.glow.Transparency = lerp(1, 0.78, math.clamp(value, 0, 1))
            spec.icon.ImageTransparency = 1 - math.clamp((value - 0.6) / 0.4, 0, 1)
        end
        self:_header()
    end)
    self.ControlSpring.update(0)

    -- A pointer expands the bubble on hover; touch expands it on tap, with a finger-sized target.
    local hit = create("TextButton", {Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(-12, -12), Size = UDim2.new(1, 24, 1, 24), ZIndex = 3}, glass.Holder)
    self:_connect(hit.Activated, function() self:_expandControls(true) end)
    self:_connect(glass.Holder.MouseEnter, function() if not isTouch() then self:_expandControls(true) end end)
    self:_connect(glass.Holder.MouseLeave, function() if not isTouch() then self:_expandControls(false) end end)
end

function Window:_expandControls(expanded)
    self.ControlToken = (self.ControlToken or 0) + 1
    local token = self.ControlToken
    if expanded then
        self.ControlSpring:To(1, 0.35, 0.8)
        if not isTouch() then return end
    end
    task.delay(expanded and 4 or 0.3, function()
        if not self.Destroyed and self.ControlToken == token then self.ControlSpring:To(0, 0.3, 1) end
    end)
end

function Window:ToggleMaximize()
    self:_closeMenu()
    local viewport = workspace.CurrentCamera.ViewportSize
    if self.Restore then
        local restore = self.Restore
        self:_setRestore(nil)
        self:_animateFrame(restore.position, restore.size)
    else
        self:_setRestore({position = self.Position, size = self.Size})
        local bar = barHeight()
        local margin = isPhone() and Vector2.new(24, 16) or Vector2.new(60, 42)
        local size = (viewport - margin - Vector2.new(0, bar)) / self.BaseScale
        self:_animateFrame(Vector2.new(viewport.X, viewport.Y + bar) / 2, size)
    end
end

function Window:_animateFrame(position, size)
    self.Size, self.Held = size, nil
    self.PositionX:To(position.X, 0.45, 0.9)
    self.PositionY:To(position.Y, 0.45, 0.9)
    self.SizeX:To(size.X, 0.45, 0.9)
    self.SizeY:To(size.Y, 0.45, 0.9)
end

---------------------------------------------------------------- resize

-- The iPadOS handle: a short arc inside the corner, concentric with it. It is an image because
-- Roblox draws curved paths with visible steps.
function Window:_buildResize()
    local handle = create("Frame", {
        Name = "ResizeHandle", Size = UDim2.fromOffset(60, 60), Position = UDim2.new(1, 14, 1, 14),
        AnchorPoint = Vector2.new(1, 1), BackgroundTransparency = 1, ZIndex = 99, Active = true,
    }, self.Holder)
    -- Both images start at the centre of the window's corner circle. Hovering fades in the thicker one.
    local arcs = {}
    for index, file in ipairs({"resize-handle.png", "resize-handle-hover.png"}) do
        local ok, image = pcall(cachedImage, ASSET_URL .. file, file)
        arcs[index] = self:_bind(create("ImageLabel", {
            Name = "ResizeArc", BackgroundTransparency = 1, Image = ok and image or "", ZIndex = 97 + index,
            Position = UDim2.new(1, -RADIUS, 1, -RADIUS), Size = UDim2.fromOffset(40, 40),
        }, self.Holder), "ImageColor3", handleColor)
        -- In the other corner a quarter turn makes it fit.
        self:_bind(arcs[index], "Rotation", function() return self.RightToLeft and 90 or 0 end)
    end
    self.ResizeArc = arcs[1]
    local grow = newSpring(0, 0.2, 1, function(value) arcs[2].ImageTransparency = 1 - math.clamp(value, 0, 1) end)
    grow.update(0)

    local from, top, bottom, resizing, hovering
    self:_drag(handle, function()
        self:_closeMenu()
        from, resizing, self.Held = self.Size, true, nil
        local half = self.Size.Y * self:_scale() / 2
        top, bottom = self.Position.Y - half, self.Position.Y + half
        self:_setRestore(nil)
        grow:To(1)
    end, function(delta)
        -- The window grows evenly to all sides; at Roblox's bar only the lower edge moves on.
        local scale = self:_scale()
        local height = (bottom + delta.Y - math.max(top - delta.Y, math.min(top, barHeight()))) / scale
        self.Size = Vector2.new(
            math.clamp(from.X + delta.X * self:_forward() * 2 / scale, math.min(MIN_SIZE.X, from.X), MAX_SIZE.X), math.clamp(height, math.min(MIN_SIZE.Y, from.Y), MAX_SIZE.Y))
        self.PositionY:Hold(math.max((top + bottom) / 2, math.min(top, barHeight()) + self.Size.Y * scale / 2))
        self.Preferred, self.Resized = self.Size, true
        self.SizeX:Hold(self.Size.X)
        self.SizeY:Hold(self.Size.Y)
        self:_layout()
    end, function()
        resizing = false
        if not (hovering and UserInputService.MouseEnabled) then grow:To(0) end
    end)
    self:_connect(handle.MouseEnter, function() if isTouch() then return end hovering = true grow:To(1) end)
    self:_connect(handle.MouseLeave, function() hovering = false if not resizing then grow:To(0) end end)
    self._resizeSpring = grow
end

---------------------------------------------------------------- minimise into an app icon

-- Like swiping an iPad app home: the live window shrinks, turns into a square and cross-fades to
-- the logo. The shell that does this stays on screen as the icon, so nothing is swapped at the end.
local function iconSize() return isPhone() and 41 or 58 end

-- Every script brings its own copy of SilenceUI, so the icons of all windows meet in the shared environment.
local shared = type(getgenv) == "function" and getgenv() or _G
shared.SilenceUIIcons = shared.SilenceUIIcons or {}
local NAME = {Height = 20, MaxWidth = 120, Gap = 6, Padding = 16}
local STACKED = 0.5 -- an icon covers at most this share of another one

-- The other icons on the screen.
function Window:_otherIcons()
    local others = {}
    for _, window in ipairs(shared.SilenceUIIcons) do
        if window ~= self and window.Minimized and not window.Destroyed then table.insert(others, window) end
    end
    return others
end

local function nameFits(spot)
    return spot.Y + iconSize() / 2 + NAME.Gap + NAME.Height <= workspace.CurrentCamera.ViewportSize.Y
end

local function isNear(window, other)
    local apart = window.IconSpot - other.IconSpot
    return math.abs(apart.X) < (window.NameWidth + other.NameWidth) / 2 + 2 and math.abs(apart.Y) < iconSize() + NAME.Height
end

-- With several icons on the screen each one gets a name. In a stack one name sits above and one below;
-- of names that would still overlap, the front one stays.
local function nameIcons()
    for index = #shared.SilenceUIIcons, 1, -1 do
        if shared.SilenceUIIcons[index].Destroyed then table.remove(shared.SilenceUIIcons, index) end
    end
    for _, window in ipairs(shared.SilenceUIIcons) do
        window.NameAbove = not nameFits(window.IconSpot)
        for _, other in ipairs(window:_otherIcons()) do
            local height = window.IconSpot.Y - other.IconSpot.Y
            if math.abs(height) < 4 then height = window.Gui.DisplayOrder - other.Gui.DisplayOrder end
            if height < 0 and isNear(window, other) then window.NameAbove = true end
        end
    end
    for _, window in ipairs(shared.SilenceUIIcons) do
        local others = window:_otherIcons()
        local shown = window.Minimized and #others > 0
        for _, other in ipairs(others) do
            local covered = window.NameAbove == other.NameAbove and other.Gui.DisplayOrder > window.Gui.DisplayOrder
            if covered and isNear(window, other) then shown = false end
        end
        window.NameFade:To(shown and 1 or 0)
        window:_morph()
    end
end

function Window:_clampIcon(spot)
    local viewport = workspace.CurrentCamera.ViewportSize
    return Vector2.new(math.clamp(spot.X, 40, math.max(viewport.X - 40, 40)), math.clamp(spot.Y, barHeight() + 34, math.max(viewport.Y - 40, barHeight() + 34)))
end

-- Until the player has moved it, an icon takes the nearest free place beside the others.
function Window:_findIconSpot()
    if self.IconMoved then
        self.IconSpot = self:_partIcons(self:_clampIcon(self.IconSpot))
        return
    end
    local others = self:_otherIcons()
    local function isFree(spot)
        for _, other in ipairs(others) do
            local apart = spot - other.IconSpot
            if math.abs(apart.X) < (self.NameWidth + other.NameWidth) / 2 + NAME.Gap and math.abs(apart.Y) < iconSize() + NAME.Height + NAME.Gap * 2 then return false end
        end
        return true
    end
    local home = self.IconSpot
    for step = 0, 400, 4 do
        for _, side in ipairs({1, -1}) do
            local spot = self:_clampIcon(home + Vector2.new(step * side * self:_forward(), 0))
            if isFree(spot) then
                self.IconSpot = spot
                return
            end
        end
    end
    self.IconSpot = self:_partIcons(home)
end

-- Keeps enough of every other icon visible.
function Window:_partIcons(spot)
    local distance = iconSize() * STACKED
    for _ = 1, 3 do
        for _, other in ipairs(self:_otherIcons()) do
            local apart = spot - other.IconSpot
            if apart.Magnitude < distance then
                local push = (apart.Magnitude > 0.01 and apart.Unit or Vector2.xAxis) * distance
                spot = self:_clampIcon(other.IconSpot + push)
                -- At the edge of the screen there is only room on the other side.
                if (spot - other.IconSpot).Magnitude < distance - 1 then spot = self:_clampIcon(other.IconSpot - push) end
            end
        end
    end
    return spot
end

-- An icon let go over another one settles into a tidy stack: beside, below or diagonal.
function Window:_stackIcon()
    local nearest
    for _, other in ipairs(self:_otherIcons()) do
        local distance = (self.IconSpot - other.IconSpot).Magnitude
        if distance < iconSize() * 0.9 and (not nearest or distance < (self.IconSpot - nearest.IconSpot).Magnitude) then nearest = other end
    end
    if not nearest then return end
    local apart = self.IconSpot - nearest.IconSpot
    local angle = math.round(math.atan2(apart.Y, apart.X) / (math.pi / 4)) * (math.pi / 4)
    local from, to = self.IconSpot, self:_partIcons(self:_clampIcon(nearest.IconSpot + Vector2.new(math.cos(angle), math.sin(angle)) * iconSize() * STACKED))
    self.StackSpring = newSpring(0, 0.3, 0.8, function(value)
        self.IconSpot = from:Lerp(to, value)
        self:_morph()
    end)
    self.StackSpring:To(1, nil, nil, nameIcons)
end

function Window:_hasOpenNeighbour()
    for _, window in ipairs(shared.SilenceUIIcons) do
        if window ~= self and not window.Minimized and not window.Destroyed then return true end
    end
    return false
end

-- Puts the window before or behind all others.
function Window:_order(front)
    local order
    for _, window in ipairs(shared.SilenceUIIcons) do
        if window ~= self and not window.Destroyed then
            local other = window.Gui.DisplayOrder
            order = order and (front and math.max(order, other) or not front and math.min(order, other)) or other
        end
    end
    if order then self.Gui.DisplayOrder = order + (front and 1 or -1) end
end

function Window:_buildIcon(options)
    self.IconSpot = Vector2.new(workspace.CurrentCamera.ViewportSize.X / 2, barHeight() + 34)
    local shell = create("Frame", {Name = "AppIcon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Active = true}, self.Gui)
    self.Shell, self.ShellCorner = shell, corner(shell, RADIUS)
    create("UIShadow", {BlurRadius = UDim.new(0, 22), Offset = UDim2.fromOffset(0, 8), Color = Color3.new(), Transparency = 0.6}, shell)
    self.ShellZoom = create("UIScale", {}, shell)
    local group = self:_bind(create("CanvasGroup", {Size = UDim2.fromScale(1, 1)}, shell), "BackgroundColor3", "Window")
    self.ShellGroup, self.ShellGroupCorner = group, corner(group, RADIUS)
    self.Canvas = create("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, group)
    self.CanvasZoom = create("UIScale", {}, self.Canvas)

    local face = create("CanvasGroup", {Name = "Face", Size = UDim2.fromScale(1, 1), GroupTransparency = 1, ZIndex = 100}, group)
    self.Face = face
    if self.Logo then
        face.BackgroundColor3 = self.LogoColor
        create("ImageLabel", {BackgroundTransparency = 1, Image = self.Logo, ScaleType = Enum.ScaleType.Crop, Size = UDim2.fromScale(1, 1)}, face)
    else
        self:_bind(face, "BackgroundColor3", "Accent")
        create("ImageLabel", {
            BackgroundTransparency = 1, Image = Library:GetIcon(options.Icon or "sparkles") or "", ScaleType = Enum.ScaleType.Fit,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6),
        }, face)
    end
    local rim = create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5}, shell)
    self.ShellRim = corner(rim, RADIUS)
    self.ShellStrokes = self:_edge(rim, true)
    for _, stroke in ipairs(self.ShellStrokes) do stroke.Transparency = 1 end

    -- Size runs ahead of position and both overshoot a little, which gives iPadOS's soft arc.
    self.MorphSize = newSpring(0, 0.42, 0.86, function() self:_morph() end)
    self.MorphMove = newSpring(0, 0.5, 0.84, function() self:_morph() end)
    self.IconSpring = newSpring(1, 0.3, 0.6, function(value) self.ShellZoom.Scale = value end)

    local name = string.gsub(options.Description or "", "%s+[Vv]%d.*$", "")
    if name == "" then name = self.Title end
    self.NameWidth = iconSize() + 14
    local tag = create("Frame", {Name = "Name", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0)}, shell)
    corner(tag)
    self:_bind(tag, "BackgroundColor3", "Window")
    local label = self:_text({
        Text = name, FontFace = font(SEMIBOLD), TextSize = 12, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.fromOffset(NAME.Padding / 2, 0), Size = UDim2.new(1, -NAME.Padding, 1, 0),
    }, "Label", tag)
    self.NameTag = tag
    self.NameFade = newSpring(0, 0.25, 1, function(value)
        value = math.clamp(value, 0, 1)
        tag.Visible = value > 0
        tag.BackgroundTransparency, label.TextTransparency = 1 - 0.9 * value, 1 - value
    end)
    self.NameFade:Snap(0)
    local function fitName()
        local width = math.min(textWidth(label.Text, 12, SEMIBOLD) + NAME.Padding + 2, NAME.MaxWidth)
        self.NameWidth = math.max(width, iconSize() + 14)
        tag.Size = UDim2.fromOffset(width, NAME.Height)
    end
    self:_connect(label:GetPropertyChangedSignal("Text"), fitName)
    task.spawn(fitName)
    table.insert(shared.SilenceUIIcons, self)
    self:_order(true)

    local from, moved
    self:_drag(shell, function()
        if not self.Minimized then return false end
        if self.StackSpring then self.StackSpring:Stop() end
        from, moved = self.IconSpot, false
        self.IconSpring:To(0.9, 0.2, 0.8)
    end, function(delta)
        if delta.Magnitude > 6 and not moved then
            moved, self.IconMoved = true, true
            self:_order(self:_hasOpenNeighbour())
        end
        if not moved then return end
        self.IconSpot = self:_partIcons(self:_clampIcon(from + Vector2.new(delta.X, delta.Y)))
        self:_morph()
        nameIcons()
    end, function()
        self.IconSpring:To(1, 0.35, 0.6)
        if moved then self:_stackIcon() else self:Minimize(false) end
    end)
end

function Window:_morph()
    if not self.Shell or not self.Shell.Visible then return end
    local size, move = self.MorphSize.value, self.MorphMove.value
    local full = self.Size * self.BaseScale
    -- Shrinking by a constant ratio looks even to the eye; a linear change would rush at the end.
    local icon = iconSize()
    local width, height = full.X * (icon / full.X) ^ size, full.Y * (icon / full.Y) ^ size
    self.Shell.Size = self:_onScreen(width, height)
    self.Shell.Position = self:_onScreen(lerp(self.Position.X, self.IconSpot.X, move), lerp(self.Position.Y, self.IconSpot.Y, move))
    self.CanvasZoom.Scale = math.max(width / self.Size.X, height / self.Size.Y)
    local radius = UDim.new(0, lerp(RADIUS * self.BaseScale, icon * 0.25, math.clamp(size, 0, 1)))
    self.NameTag.Position = self.NameAbove and UDim2.new(0.5, 0, 0, -NAME.Gap - NAME.Height) or UDim2.new(0.5, 0, 1, NAME.Gap)
    self.ShellCorner.CornerRadius, self.ShellGroupCorner.CornerRadius, self.ShellRim.CornerRadius = radius, radius, radius
    local fade = math.clamp((size - 0.35) / 0.4, 0, 1)
    fade = fade * fade * (3 - 2 * fade)
    self.Face.GroupTransparency = 1 - fade
    for _, stroke in ipairs(self.ShellStrokes) do stroke.Transparency = 1 - fade end
end

function Window:Minimize(minimized)
    minimized = minimized == true
    if self.Destroyed or (self.Minimized == true) == minimized then return end
    if minimized then self:_findIconSpot() else self:_order(true) end
    self.Minimized = minimized
    nameIcons()
    self:_closeMenu()
    -- The window moves into the shell once; a change of mind just turns the springs around.
    if self.Root.Parent ~= self.Canvas then
        self.Open:Snap(1)
        self.Canvas.Size = self.Holder.Size
        self.Root.Parent = self.Canvas
        self.Holder.Visible = false
        self.Shell.Visible = true
    end
    self.Root.Visible = true
    self.Root.Interactable = false
    self.Morphing = true
    local function done()
        if springs[self.MorphSize] or springs[self.MorphMove] then return end
        self.Morphing = false
        if minimized then
            self.Root.Visible = false
        else
            self.Root.Parent = self.Holder
            self.Root.Interactable = true
            self.Holder.Visible = true
            self.Shell.Visible = false
            self:_captureSoon()
        end
    end
    self.MorphSize:To(minimized and 1 or 0, minimized and 0.42 or 0.45, minimized and 0.86 or 0.9, done)
    self.MorphMove:To(minimized and 1 or 0, minimized and 0.5 or 0.42, minimized and 0.84 or 0.92, done)
    self:_morph()
end

---------------------------------------------------------------- sidebar

local WEEKDAYS = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"}

-- Roblox hides the clock switch of the device but not its region, and that decides between 2:35 PM and 14:35.
local function formatTime(clock)
    if clock == "24h" then return os.date("%H:%M") end
    if clock == "12h" then return (string.gsub(os.date("%I:%M %p"), "^0", "")) end
    local ok, locale = pcall(function() return LocalizationService.SystemLocaleId end)
    locale = ok and string.gsub(string.lower(locale), "_", "-") or "en-us"
    -- Languages without a region would all be formatted like American English.
    if not string.find(locale, "-", 1, true) and locale ~= "en" then return os.date("%H:%M") end
    local formatted, text = pcall(function() return DateTime.now():FormatLocalTime("LT", locale) end)
    return formatted and text or os.date("%H:%M")
end

-- A script may bring its own greetings. One is picked at random for each start, time of day and language:
--   Greetings = {
--       en = {Any = {"Welcome back, {name}"}, Night = {"Still up, {name}?"}, Friday = {"Happy Friday, {name}"}},
--       de = {...},
--   }
-- The lists are Any, Morning, Afternoon, Evening, Night and the days of the week. Missing languages fall
-- back to `en`. A function(hour, name) works too. `room` is the space in points; texts that fit are preferred.
function Window:_pickGreeting(name, room, size)
    local now = os.date("*t")
    local slot = now.hour < 5 and "Night" or now.hour < 12 and "Morning" or now.hour < 18 and "Afternoon" or now.hour < 22 and "Evening" or "Night"
    local custom = self.Greetings
    if type(custom) == "function" then return tostring(custom(now.hour, name)) end
    local key = slot .. self.LanguageCode
    if self.Greeting and self.GreetingKey == key then return self.Greeting end

    local lists = custom and (custom[self.LanguageCode] or custom.en or custom) or {}
    local texts, fitting = {}, {}
    for _, list in ipairs({lists.Any or {}, lists[slot] or {}, lists[WEEKDAYS[now.wday]] or {}}) do
        for _, text in ipairs(type(list) == "table" and list or {list}) do table.insert(texts, text) end
    end
    if #texts == 0 then texts = {self:Translate("Good " .. slot) .. ", {name}"} end
    local shortest, least = nil, math.huge
    for _, text in ipairs(texts) do
        text = string.gsub(text, "{name}", function() return name end)
        local width = textWidth(text, size, SEMIBOLD)
        if width <= room then table.insert(fitting, text) end
        if width < least then shortest, least = text, width end
    end
    self.Greeting, self.GreetingKey = #fitting > 0 and fitting[math.random(#fitting)] or shortest, key
    return self.Greeting
end

function Window:_buildSidebar(options)
    local bar = create("Frame", {Name = "Sidebar", BackgroundTransparency = 1, Size = UDim2.new(0, SIDEBAR, 1, -INSET * 2), ZIndex = 20, Active = true}, self.Root)
    corner(bar, (RADIUS - INSET) * 1.4)
    create("UIShadow", {BlurRadius = UDim.new(0, 18), Offset = UDim2.fromOffset(0, 4), Color = Color3.new(), Transparency = 0.92, Spread = UDim2.fromOffset(-4, -4), ShowBehindParent = true, ZIndex = -1}, bar)
    self.Sidebar = bar
    -- In narrow windows the sidebar covers the page; tapping beside it closes it.
    self.Scrim = create("TextButton", {Name = "Scrim", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 19, Visible = false}, self.Root)
    self:_connect(self.Scrim.Activated, function() self:SetSidebar(false) end)
    self.SidebarStage = create("CanvasGroup", {Name = "SidebarStage", BackgroundTransparency = 1, Size = STAGE_SIZE, ZIndex = 20}, self.Root)
    corner(self.SidebarStage, RADIUS)
    self:_bind(squircle(RADIUS - INSET, {Size = UDim2.fromScale(1, 1), ZIndex = 0}, bar), "ImageColor3", "Sidebar")

    local grip = create("Frame", {Name = "Grip", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Active = true, ZIndex = 6}, bar)
    self:_moveHandle(grip)

    local block = create("Frame", {Name = "TitleBlock", BackgroundTransparency = 1, ZIndex = 30}, self.Root)
    self.TitleBlock, self.TitleLabels = block, {}
    local indent = 0
    if self.Logo then
        indent = 40
        self.LogoImage = create("ImageLabel", {
            Name = "Logo", Image = self.Logo, ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = self.LogoColor,
            Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(0, 3),
        }, block)
        corner(self.LogoImage, 8)
    end
    local hasDescription = options.Description and options.Description ~= ""
    table.insert(self.TitleLabels, self:_text({
        Text = self.Title, FontFace = font(SEMIBOLD), TextSize = 16, Position = UDim2.fromOffset(indent, 0), Size = UDim2.new(1, -indent, 0, hasDescription and 20 or 38),
    }, "Label", block))
    if hasDescription then
        table.insert(self.TitleLabels, self:_text({
            Text = options.Description, TextSize = 12, Position = UDim2.fromOffset(indent, 20), Size = UDim2.new(1, -indent, 0, 16),
        }, "Secondary", block))
    end

    local searchTop, footer = 60, 74
    local list = create("ScrollingFrame", {
        Name = "TabList", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, searchTop - 4), Size = UDim2.new(1, 0, 1, -searchTop - footer + 4),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, bar)
    create("UIPadding", {PaddingTop = UDim.new(0, 56), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 8)}, list)
    create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}, list)
    self.TabList = list

    -- Scroll edge: rows blur and fade out behind and above the search field.
    local edge = create("CanvasGroup", {Name = "SearchEdge", Position = UDim2.fromOffset(4, searchTop - 6), Size = UDim2.new(1, -8, 0, 64), ZIndex = 4}, bar)
    self:_bind(edge, "BackgroundColor3", "Sidebar")
    create("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1),
    })}, edge)
    local edgeScene = create("Frame", {Name = "Backdrop", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, edge)
    local veil = self:_bind(create("Frame", {Size = UDim2.fromScale(1, 1), ZIndex = 2}, edge), "BackgroundColor3", "Sidebar")
    create("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.8, 0.65), NumberSequenceKeypoint.new(1, 1),
    })}, veil)

    -- Search floats above the list; the rows blur beneath it.
    local search = self:_glass({Name = "Search", Position = UDim2.new(0.5, 0, 0, searchTop + 21), Size = UDim2.new(1, -24, 0, 42), ZIndex = 5}, nil, bar)
    self:_icon("search", 17, self:_ink("Label"), {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 15, 0.5, 0)}, search.Content)
    local box = create("TextBox", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -76, 1, 0), FontFace = font(), TextSize = 16, ClipsDescendants = true,
        Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    }, search.Content)
    self:_bind(box, "TextColor3", self:_ink("Label"))
    self:_bind(box, "PlaceholderColor3", self:_ink("Secondary", 0.25))
    self:_say(box, "PlaceholderText", "Search")
    self:_connect(box:GetPropertyChangedSignal("Text"), function() self:_filter(box.Text) end)
    self.SearchBox = box
    local clear = create("ImageButton", {
        BackgroundTransparency = 1, Image = Library:GetIcon("circle-x"), Visible = false, Size = UDim2.fromOffset(17, 17),
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), ZIndex = 2,
    }, search.Content)
    self:_bind(clear, "ImageColor3", self:_ink("Secondary", 0.15))
    self:_connect(box:GetPropertyChangedSignal("Text"), function() clear.Visible = box.Text ~= "" end)
    self:_connect(clear.Activated, function() box.Text = "" end)
    local down = select(2, self:_elastic(search))
    self:_connect(search.Holder.InputBegan, down)
    self:_connect(box.InputBegan, down)

    local scene = create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, search.Backdrop)
    local captured = 0
    function self._refreshSearch()
        if self.Destroyed then return end
        captured = list.CanvasPosition.Y
        if self.Morphing or self.Minimized then return end
        for _, item in ipairs({{scene, search.Holder}, {edgeScene, edge}}) do
            item[1].Position = UDim2.new()
            self:_capture(item[1], list, item[2].AbsolutePosition, item[2].AbsoluteSize / self:_scale() + Vector2.new(0, 110), 8)
        end
    end
    self:_connect(list:GetPropertyChangedSignal("CanvasPosition"), function()
        local offset = list.CanvasPosition.Y - captured
        if math.abs(offset) > 90 then return self._refreshSearch() end
        local position = UDim2.fromOffset(0, -offset / self:_scale())
        scene.Position, edgeScene.Position = position, position
    end)

    -- Profile footer, outside the scroll area.
    local profile = create("Frame", {Name = "Profile", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, footer)}, bar)
    local line = create("Frame", {Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -40, 0, 1)}, profile)
    self:_bind(line, "BackgroundColor3", function(theme) return theme.Sidebar:Lerp(theme.Label, 0.1) end)
    local player = Players.LocalPlayer
    local avatar = create("ImageLabel", {
        Position = UDim2.fromOffset(18, 15), Size = UDim2.fromOffset(44, 44),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
    }, profile)
    corner(avatar)
    self:_bind(avatar, "BackgroundColor3", "Fill")
    local hello = self:_text({FontFace = font(SEMIBOLD), TextSize = 15, Position = UDim2.fromOffset(74, 17), Size = UDim2.new(1, -88, 0, 20)}, "Label", profile)
    local clock = self:_text({TextSize = 13, Position = UDim2.fromOffset(74, 38), Size = UDim2.new(1, -88, 0, 18)}, "Secondary", profile)
    function self._greet()
        task.spawn(function() hello.Text = self:_pickGreeting(player.DisplayName, SIDEBAR - 88, 15) end)
        clock.Text = self:GetTimeText("  ·  ")
    end
    self.ClockThread = task.spawn(function()
        while not self.Destroyed do
            self._greet()
            task.wait(60 - tonumber(os.date("%S")) + 0.05)
        end
    end)
end

-- The current time and date as shown in the sidebar, such as "13:40 · Sun, 27 Dec 2026".
function Window:GetTimeText(separator)
    local date = self:Translate(os.date("%a")) .. os.date(", %d ") .. self:Translate(os.date("%b")) .. os.date(" %Y")
    return formatTime(self.Clock) .. (separator or " · ") .. date
end

-- "Auto" follows the region of the device, "12h" and "24h" force one style.
function Window:SetClock(clock)
    self.Clock = clock
    if self._greet then self._greet() end
end

---------------------------------------------------------------- search

-- The search forgives typing errors and knows hidden words: CreateWindow({Keywords = {["Performance"] = "anti lag, fps"}})
-- finds everything titled "Performance" by those words too. Keywords can be translated like any other text.
-- It works in steps and stops at the first one that finds something, so a loose match never hides a good one:
-- the chosen language and the original text, then all other languages, then words with one, two or three mistakes.

-- Letters that stay whole when accents are taken off.
local PLAIN_LETTERS = {
    [0xDF] = "ss", [0xC6] = "ae", [0xE6] = "ae", [0xD8] = "o", [0xF8] = "o", [0x152] = "oe", [0x153] = "oe",
    [0x141] = "l", [0x142] = "l", [0x110] = "d", [0x111] = "d", [0xD0] = "d", [0xF0] = "d", [0xDE] = "th", [0xFE] = "th",
    [0x131] = "i", [0x3C2] = utf8.char(0x3C3), [0x27] = "", [0x2019] = "",
}

-- Lower case without accents, and a space for everything that is not part of a word. Commas are kept.
local function fold(text)
    local ok, plain = pcall(utf8.nfdnormalize, text)
    if not ok then return (string.gsub(string.lower(text), "[\128-\255]", " ")) end
    local letters = {}
    for _, code in utf8.codes(plain) do
        local letter = PLAIN_LETTERS[code]
        if not letter then
            if code < 128 then
                letter = string.lower(string.char(code))
                if not string.find(letter, "[%w,]") then letter = " " end
            elseif code >= 0x300 and code <= 0x36F or code >= 0x200B and code <= 0x200F then
                letter = ""
            elseif code >= 0x2000 and code <= 0x206F or code >= 0x3000 and code <= 0x303F or code == 0xB7 or code == 0xA0 then
                letter = " "
            else
                if code >= 0x391 and code <= 0x3A9 or code >= 0x410 and code <= 0x42F then code += 32
                elseif code >= 0x400 and code <= 0x40F then code += 80
                elseif (code >= 0x48A and code <= 0x4BF or code >= 0x4D0 and code <= 0x52F) and code % 2 == 0 then code += 1 end
                letter = utf8.char(code)
            end
        end
        table.insert(letters, letter)
    end
    return table.concat(letters)
end

local function codepoints(text)
    local codes = {}
    for _, code in utf8.codes(text) do table.insert(codes, code) end
    return codes
end

-- Every text is prepared once: its words, and each part between commas written together ("antilag").
local prepared = {}
local function prepare(text)
    local entry = prepared[text]
    if entry then return entry end
    local folded = fold(text)
    entry = {Words = {}, Phrases = {}, Text = " " .. string.gsub(folded, ",", " ")}
    for word in string.gmatch(entry.Text, "%S+") do table.insert(entry.Words, word) end
    for part in string.gmatch(folded, "[^,]+") do table.insert(entry.Phrases, (string.gsub(part, "%s", ""))) end
    prepared[text] = entry
    return entry
end

-- How many letters are wrong, missing, extra or swapped when `typed` is the beginning of `word`.
local function mistakes(typed, word, limit)
    local before, last, row = {}, {}, {}
    for column = 0, #word do last[column] = column end
    for index = 1, #typed do
        row = {[0] = index}
        local best = index
        for column = 1, #word do
            local same = typed[index] == word[column]
            local cost = math.min(last[column] + 1, row[column - 1] + 1, last[column - 1] + (same and 0 or 1))
            if index > 1 and column > 1 and typed[index] == word[column - 1] and typed[index - 1] == word[column] then
                cost = math.min(cost, before[column - 2] + 1)
            end
            row[column] = cost
            best = math.min(best, cost)
        end
        if best > limit then return math.huge end
        before, last = last, row
    end
    local least = math.huge
    for column = 0, #word do least = math.min(least, last[column]) end
    return least
end

-- Short words allow fewer mistakes, otherwise everything would match.
local function tolerance(length) return length < 4 and 0 or length < 6 and 1 or length < 9 and 2 or 3 end

local function term(text)
    local codes = codepoints(text)
    return {Text = text, Codes = codes, Limit = tolerance(#codes), Ascii = not string.find(text, "[\128-\255]"), Known = {}}
end

local function parseQuery(text)
    local folded = string.gsub(fold(text), ",", " ")
    local query = {Words = {}}
    for word in string.gmatch(folded, "%S+") do table.insert(query.Words, term(word)) end
    if #query.Words == 0 then return nil end
    query.Whole = term((string.gsub(folded, "%s", "")))
    return query
end

local wordCodes = {}
local function isClose(typed, word, limit)
    local found = typed.Known[word]
    if not found then
        local codes = wordCodes[word] or codepoints(word)
        wordCodes[word] = codes
        local possible = typed.Limit > 0 and #codes >= #typed.Codes - typed.Limit
        found = possible and mistakes(typed.Codes, codes, typed.Limit) or math.huge
        typed.Known[word] = found
    end
    return found <= limit
end

local function hasWord(entry, typed, step)
    -- In another language only the beginning of a word counts, or short words would match everywhere.
    local wanted = step.Foreign and typed.Ascii and " " .. typed.Text or typed.Text
    if string.find(entry.Text, wanted, 1, true) then return true end
    if step.Limit then
        for _, word in ipairs(entry.Words) do if isClose(typed, word, step.Limit) then return true end end
    end
    return false
end

local function hasPhrase(entry, whole, step)
    if #whole.Codes < 3 then return false end
    for _, phrase in ipairs(entry.Phrases) do
        if step.Limit then
            if #phrase <= 40 and isClose(whole, phrase, step.Limit) then return true end
        else
            local at = string.find(phrase, whole.Text, 1, true)
            if at and (at == 1 or not step.Foreign) then return true end
        end
    end
    return false
end

local SEARCH_STEPS = {
    {}, {Foreign = true},
    {Limit = 1}, {Limit = 1, Foreign = true},
    {Limit = 2}, {Limit = 2, Foreign = true},
    {Limit = 3}, {Limit = 3, Foreign = true},
}

-- A text in every language there is, kept until new translations arrive.
Library._foreign = {}
local function inAllLanguages(text)
    local list = Library._foreign[text]
    if list then return list end
    list = {}
    for _, source in ipairs({Library.Translations, OWN_TEXTS}) do
        for _, texts in pairs(source) do
            if texts[text] and not table.find(list, texts[text]) then table.insert(list, texts[text]) end
        end
    end
    Library._foreign[text] = list
    return list
end

-- `texts` is a title or a list that starts with it. Each word may be found in a different text.
function Window:_matches(texts, query, step)
    texts = type(texts) == "table" and texts or {texts}
    local entries = {}
    local function add(text)
        if not text or text == "" then return end
        if step.Foreign then
            for _, other in ipairs(inAllLanguages(text)) do table.insert(entries, prepare(other)) end
        else
            table.insert(entries, prepare(text))
            local shown = self:Translate(text)
            if shown ~= text then table.insert(entries, prepare(shown)) end
        end
    end
    for _, text in ipairs(texts) do add(text) end
    local title = texts[1]
    if title then
        add(self.Keywords[title])
        add(OWN_KEYWORDS[title])
    end

    for _, entry in ipairs(entries) do if hasPhrase(entry, query.Whole, step) then return true end end
    if step.Foreign and query.Whole.Ascii and #query.Whole.Codes < 3 then return false end
    for _, typed in ipairs(query.Words) do
        local found = false
        for _, entry in ipairs(entries) do
            if hasWord(entry, typed, step) then found = true break end
        end
        if not found then return false end
    end
    return true
end

-- The entries that fit best, for lists outside the tabs. `read` returns the texts of an entry.
function Window:_find(entries, text, read)
    local query = parseQuery(text)
    if not query then return entries end
    local most = query.Whole.Limit
    for _, typed in ipairs(query.Words) do most = math.max(most, typed.Limit) end
    for _, step in ipairs(SEARCH_STEPS) do
        if step.Foreign or step.Limit and step.Limit > most then continue end
        local found = {}
        for _, entry in ipairs(entries) do
            if self:_matches(read(entry), query, step) then table.insert(found, entry) end
        end
        if #found > 0 then return found end
    end
    return {}
end

-- Every tab, section and row that one step finds. `pause` is called in between and may stop the search.
function Window:_scan(query, step, pause)
    local hits = {}
    for _, tab in ipairs(self.Tabs) do
        if tab.Hidden then continue end
        if self:_matches(tab.Title, query, step) then hits[tab] = true end
        for _, section in ipairs(tab.Sections) do
            if section.Hidden then continue end
            local any = false
            for _, row in ipairs(section.Rows) do
                if not row.Hidden and self:_matches(row.Search, query, step) then hits[row], any = true, true end
                if pause and pause() then return nil end
            end
            -- A section only counts as a whole when none of its rows match on their own.
            if not any and self:_matches(section.Title, query, step) then hits[section] = true end
        end
    end
    return hits
end

-- The remaining steps can take long on a phone with many languages. They start once the typing pauses,
-- work in slices of a few milliseconds and stop as soon as something else is typed.
function Window:_searchFurther(query, text, keepScroll)
    local token = self.SearchToken
    task.delay(0.12, function()
        local most = query.Whole.Limit
        for _, typed in ipairs(query.Words) do most = math.max(most, typed.Limit) end
        local sliceStart = os.clock()
        local function pause()
            if os.clock() - sliceStart > 0.004 then
                task.wait()
                sliceStart = os.clock()
            end
            return self.Destroyed or self.SearchToken ~= token
        end
        if pause() then return end
        for index = 2, #SEARCH_STEPS do
            local step = SEARCH_STEPS[index]
            if not step.Limit or step.Limit <= most then
                local hits = self:_scan(query, step, pause)
                if not hits then return end
                if next(hits) then return self:_showResults(true, hits, text, keepScroll) end
            end
        end
        self:_showResults(true, {}, text, keepScroll)
    end)
end

-- Searches again without moving the page, for rows that appear or disappear meanwhile.
function Window:_refilter()
    if self.FilterPending then return end
    self.FilterPending = true
    task.defer(function()
        self.FilterPending = false
        if not self.Destroyed and self.Searching then self:_filter(self.SearchBox.Text, true) end
    end)
end

function Window:_newPage(name)
    local page = create("ScrollingFrame", {
        Name = name, BackgroundTransparency = 1, Size = UDim2.new(1, -6, 1, 0), Visible = false, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, self.Pages)
    create("UIPadding", {PaddingTop = UDim.new(0, HEADER + 10 - EDGE), PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 14), PaddingBottom = UDim.new(0, 34)}, page)
    create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 22), HorizontalAlignment = Enum.HorizontalAlignment.Center}, page)
    self:Mirror(page)
    self:_connect(page:GetPropertyChangedSignal("CanvasPosition"), function()
        if page:GetAttribute("Nudging") then return end
        self:_closeMenu()
        self:_indicate(page)
    end)
    return page
end

-- Shows the scroll position while scrolling and fades out shortly after.
function Window:_indicate(page)
    local view, content = page.AbsoluteWindowSize.Y, page.AbsoluteCanvasSize.Y
    if not page.Visible or content <= view + 1 then return end
    local rail = self.SizeY.value - HEADER - RADIUS - 14
    local length = math.max(rail * view / content, 30)
    self.Indicator.Size = UDim2.fromOffset(3, length)
    self:Put(self.Indicator, UDim2.new(1, -5, 0, HEADER + 6 + (rail - length) * math.clamp(page.CanvasPosition.Y / (content - view), 0, 1)))
    self.IndicatorFade:To(1)
    self.IndicatorToken = (self.IndicatorToken or 0) + 1
    local token = self.IndicatorToken
    task.delay(0.9, function()
        if not self.Destroyed and self.IndicatorToken == token then self.IndicatorFade:To(0, 0.45) end
    end)
end

-- Many tabs are added in one go, one redraw behind the search field is enough for all of them.
function Window:_captureSoon()
    if self.CapturePending then return end
    self.CapturePending = true
    task.defer(function()
        self.CapturePending = false
        self._refreshSearch()
    end)
end

function Window:_activePage() return self.Searching and self.SearchPage or self.Selected.Page end

-- Results are the real sections, moved to the search page with only the matching rows shown.
-- Each tab's name becomes the heading, and a section's description comes along with its rows.
function Window:_filter(text, keepScroll)
    local query = parseQuery(text)
    self.SearchToken = (self.SearchToken or 0) + 1
    local hits = query and self:_scan(query, SEARCH_STEPS[1]) or {}
    if query and not next(hits) then return self:_searchFurther(query, text, keepScroll) end
    self:_showResults(query ~= nil, hits, text, keepScroll)
end

function Window:_showResults(searching, hits, text, keepScroll)
    self:_closeMenu()
    if not self.SearchPage then
        self.SearchPage = self:_newPage("SearchPage")
        self.NoResults = self:_text({
            TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 80), LayoutOrder = 0, Visible = false,
        }, "Secondary", self.SearchPage)
    end
    self.Searching = searching
    if not keepScroll then self.SearchPage.CanvasPosition = Vector2.zero end

    local results = {}
    for _, tab in ipairs(self.Tabs) do
        local found = false
        for _, section in ipairs(tab.Sections) do
            local any = false
            for _, row in ipairs(section.Rows) do
                row.Found = searching and (hits[tab] or hits[section] or hits[row]) == true
                any = any or row.Found and not row.Hidden
            end
            if any then
                table.insert(results, {Section = section, Heading = tab.Title, IsFirst = not found})
                found = true
            elseif section.Frame then
                section:_update(true)
                section:_place(tab:_getPage(), section.Order, section.Title or "", section.Title ~= nil)
            end
        end
        tab.Row.Visible = not tab.Hidden and (not searching or found or hits[tab] == true)
        tab._paint()
    end
    local function place(result, order)
        result.Section:_place(self.SearchPage, order, result.Heading, result.IsFirst)
    end
    -- What exists already changes at once, so old and new results never mix.
    for order, result in ipairs(results) do
        if result.Section.Frame then
            result.Section:_update(true)
            place(result, order)
        end
    end
    self:_say(self.NoResults, "Text", "No results for “{}”", text)
    self.NoResults.Visible = searching and #results == 0
    self.SearchPage.Visible = searching
    if searching then
        self:_showSections(self.SearchPage, results, function(result, order)
            local count = result.Section:_update()
            place(result, order)
            return count
        end)
    elseif self.Selected then
        self:_openTab(self.Selected)
    end
    if self.Selected then
        self.Selected.Page.Visible = not searching
        self:_setPageTitle(searching and "Search" or self.Selected.Title)
    end
    self:_captureSoon()
end

---------------------------------------------------------------- tabs and sections

function Window:Tab(options)
    local tab = setmetatable({Window = self, Title = options.Title or "Tab", Flag = options.Flag or options.Title or "Tab", Hidden = options.Visible == false, Sections = {}}, Tab)
    local row = create("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 46), LayoutOrder = #self.Tabs, BackgroundTransparency = 1, Visible = not tab.Hidden}, self.TabList)
    corner(row)
    self:_bind(row, "BackgroundColor3", "Hover")
    self:_tile(options.Icon or "circle", options.Color, 28, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0)}, row)
    tab.Label = self:_text({Text = tab.Title, TextSize = 16, Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -62, 1, 0)}, "Label", row)
    tab.Row = row
    self:Mirror(row)
    tab.Highlight = newSpring(0, 0.22, 1, function(value) row.BackgroundTransparency = 1 - value end)

    local hovering, pressing = false, false
    function tab._paint()
        local selected = self.Selected == tab and not self.Searching
        tab.Highlight:To((selected and 0.1 or 0) + (pressing and 0.06 or hovering and not selected and 0.05 or 0))
        tab.Label.FontFace = font(selected and SEMIBOLD or REGULAR)
    end
    self:_connect(row.MouseEnter, function() hovering = not isTouch() tab._paint() end)
    self:_connect(row.MouseLeave, function() hovering, pressing = false, false tab._paint() end)
    self:_connect(row.InputBegan, function(input) if isPress(input) then pressing = true tab._paint() end end)
    self:_connect(row.InputEnded, function(input) if isPress(input) then pressing = false tab._paint() end end)
    self:_connect(row.Activated, function()
        self:SelectTab(tab)
        if self.Narrow then self:SetSidebar(false) end
    end)
    table.insert(self.Tabs, tab)
    if not self.Selected and not tab.Hidden then self:SelectTab(tab) end
    self:_captureSoon()
    return tab
end

-- Pages, sections and rows are only data until they are shown for the first time.
function Tab:_getPage()
    self.Page = self.Page or self.Window:_newPage("Page")
    return self.Page
end

function Window:_openTab(tab)
    tab.Opened = true
    tab:_getPage()
    self:_showSections(tab.Page, tab.Sections, function(section) return section:_update() end)
end

-- What fits into the window is there at once, the rest follows over the next frames. Whatever is shown
-- next stops this, and opening the tab again continues it. `show` returns the number of rows.
function Window:_showSections(page, sections, show)
    self.ShowToken = (self.ShowToken or 0) + 1
    local token, room, start = self.ShowToken, self.SizeY.value, os.clock()
    task.spawn(function()
        for index, section in ipairs(sections) do
            if room <= 0 and os.clock() - start > 0.008 then
                task.wait()
                if self.Destroyed or self.ShowToken ~= token then return end
                start = os.clock()
            end
            room -= show(section, index) * ROW
        end
        self:_nudge(page)
    end)
end

-- Roblox sometimes leaves out the background of a card until its page is scrolled. So a page is scrolled
-- by one pixel and back, once each time it is shown.
function Window:_nudge(page)
    if page:GetAttribute("Nudging") then return end
    page:SetAttribute("Nudging", true)
    task.spawn(function()
        RunService.RenderStepped:Wait()
        local before = page.CanvasPosition
        page.CanvasPosition = before + Vector2.new(0, before.Y >= 1 and -1 or 1)
        local nudged = page.CanvasPosition
        RunService.RenderStepped:Wait()
        RunService.RenderStepped:Wait()
        -- Whoever scrolled in the meantime stays where they are.
        if page.CanvasPosition == nudged then page.CanvasPosition = before end
        RunService.RenderStepped:Wait()
        page:SetAttribute("Nudging", nil)
    end)
end

function Window:SelectTab(tab)
    -- Opening a tab ends the search, which puts every section back first.
    if self.Searching then self.SearchBox.Text = "" if self.Searching then self:_filter("") end end
    local previous = self.Selected
    if previous == tab then return end
    self:_closeMenu()
    self.Selected = tab
    if previous then
        previous.Page.Visible = false
        previous._paint()
    end
    self:_openTab(tab)
    tab.Page.Visible = true
    tab._paint()
    self:_setPageTitle(tab.Title)
    task.delay(0.3, self._refreshSearch)
end

function Tab:Section(options)
    options = type(options) == "string" and {Title = options} or options or {}
    local section = setmetatable({
        Window = self.Window, Tab = self, Title = options.Title, Description = options.Description, Order = #self.Sections + 1, Rows = {},
        Hidden = self.Hidden or options.Visible == false,
    }, Section)
    table.insert(self.Sections, section)
    if self.Opened then section:_update() end
    return section
end

function Section:_build()
    local window = self.Window
    local frame = create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.Order}, self.Tab:_getPage())
    self.Frame = frame
    create("UISizeConstraint", {MaxSize = Vector2.new(800, math.huge)}, frame)
    create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7)}, frame)
    self.Heading = window:_text({Text = self.Title or "", Visible = self.Title ~= nil, FontFace = font(SEMIBOLD), TextSize = 16, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = 1}, "Secondary", frame)
    create("UIPadding", {PaddingLeft = UDim.new(0, 20)}, self.Heading)
    local card = create("Frame", {Name = "Card", Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2}, frame)
    corner(card, 26)
    window:_bind(card, "BackgroundColor3", "Card")
    create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, card)
    self.Card = card
    if self.Description then
        local text = window:_text({
            Text = self.Description, TextSize = 13, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 0), LayoutOrder = 3,
        }, "Secondary", frame)
        create("UIPadding", {PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20)}, text)
    end
    window:Mirror(frame)
end

-- Puts the section on its own page or among the search results.
function Section:_place(page, order, heading, isShown)
    self.Window:_say(self.Heading, "Text", heading)
    self.Heading.Visible = isShown
    self.Frame.LayoutOrder, self.Frame.Parent = order, page
end

-- Decides which rows are visible, builds those shown for the first time (unless `onlyBuilt`) and rounds
-- the outer ones. Returns how many are visible.
function Section:_update(onlyBuilt)
    if self.Hidden then return 0 end
    local window = self.Window
    local isOpen = window.Searching or self.Tab.Opened
    if not self.Frame then
        if onlyBuilt or not isOpen then return 0 end
        self:_build()
    end
    local visible, height = {}, 0
    for _, row in ipairs(self.Rows) do
        local shown = not row.Hidden and (not window.Searching or row.Found == true)
        if shown and not row.Frame and isOpen and not onlyBuilt then self:_buildRow(row) end
        if row.Frame then
            row.Frame.Visible = shown
            if shown then
                table.insert(visible, row)
                height += row.Height
            end
        end
    end
    -- The card has its height right away. Rows with a long description still make it taller.
    self.Card.Size = UDim2.new(1, 0, 0, height)
    for index, row in ipairs(visible) do
        if row.Rounding then
            local top, bottom = UDim.new(0, index == 1 and 26 or 0), UDim.new(0, index == #visible and 26 or 0)
            row.Rounding.TopLeftRadius, row.Rounding.TopRightRadius = top, top
            row.Rounding.BottomLeftRadius, row.Rounding.BottomRightRadius = bottom, bottom
        end
        if index > 1 and not row.Line then
            row.Line = create("Frame", {Position = UDim2.fromOffset(row.Left, 0), Size = UDim2.new(1, -row.Left - 20, 0, 1)}, row.Frame)
            window:_bind(row.Line, "BackgroundColor3", "Separator")
            window:Mirror(row.Line)
        end
        if row.Line then row.Line.Visible = index > 1 end
    end
    return #visible
end

-- Large scripts build over several frames instead of freezing a phone for a second.
local buildStart = 0
local function shareFrame()
    local now = os.clock()
    if now - buildStart > 0.1 then buildStart = now end -- a new batch
    if now - buildStart > 0.008 and coroutine.isyieldable() then
        task.wait()
        buildStart = os.clock()
    end
end

-- Without its icon a row moves over by the room the icon took. Pictures always stay, and so does an icon
-- with KeepIcon = true.
function Window:_showIcon(row)
    if not row.Icon or row.Options.Image or row.Options.KeepIcon then return end
    row.Icon.Visible = not self.TabIconsOnly
    if not row.Shift then
        if not self.TabIconsOnly then return end
        row.Shift = create("UIPadding", {}, row.Frame)
        self:Mirror(row.Shift)
    end
    row.Shift[self.RightToLeft and "PaddingRight" or "PaddingLeft"] = UDim.new(0, self.TabIconsOnly and 20 - row.Left or 0)
end

-- Rows are data at first. `build` adds what the element needs once the row is shown, so elements keep their
-- value themselves and must work without it.
function Section:_row(options, build, interactive, height)
    shareFrame()
    local row = {
        Options = options, Build = build, Interactive = interactive, Height = height or ROW, Order = #self.Rows + 1,
        Left = options.Icon and 56 or 20, Hidden = self.Hidden or options.Visible == false,
        -- Looked up now, because Library:Clean() lets go of the icon pack.
        IconId = options.Icon and (Library:GetIcon(options.Icon) or ""),
        Title = options.Title and table.pack(options.Title),
        Search = {options.Title or "", options.Description or ""},
    }
    if row.IconId then self.Window:_preload(row.IconId) end
    if options.Image then task.spawn(Library.GetImage, Library, options.Image) end
    table.insert(self.Rows, row)
    if self.Tab.Opened then self:_update() end
    return row
end

-- Loads the icons of all rows shortly after the start, so they are there when a tab opens.
function Window:_preload(image)
    if not self.Preloads then
        self.Preloads = {}
        task.delay(1, function()
            local images = {}
            for id in pairs(self.Preloads) do table.insert(images, id) end
            self.Preloads = nil
            pcall(function() ContentProvider:PreloadAsync(images) end)
        end)
    end
    if image ~= "" then self.Preloads[image] = true end
end

function Section:_buildRow(row)
    slowFrames.skip = true
    local window, options, left = self.Window, row.Options, row.Left
    local frame = create(row.Interactive and "TextButton" or "Frame", {Size = UDim2.new(1, 0, 0, row.Height), BackgroundTransparency = 1, LayoutOrder = row.Order}, self.Card)
    row.Frame = frame
    if row.Interactive then
        frame.Text, frame.AutoButtonColor = "", false
        window:_bind(frame, "BackgroundColor3", "Hover")
        row.Rounding = corner(frame, 0)
        local highlight = newSpring(0, 0.2, 1, function(value) frame.BackgroundTransparency = 1 - value end)
        window:_connect(frame.MouseLeave, function() highlight:To(0) end)
        window:_connect(frame.InputBegan, function(input) if isPress(input) then highlight:To(0.1) end end)
        window:_connect(frame.InputEnded, function(input) if isPress(input) then highlight:To(0) end end)
    end
    if row.IconId then
        local anchor, position = Vector2.new(0, 0.5), UDim2.new(0, 16, 0.5, 0)
        local tile = window:_tile(row.IconId, options.Color, 28, {AnchorPoint = anchor, Position = position}, frame)
        row.Icon = tile
        window:_showIcon(row)
        -- A picture replaces the icon once it is loaded. The icon stays when it cannot be loaded.
        if options.Image then
            task.spawn(function()
                local image = Library:GetImage(options.Image)
                if not image or not tile.Parent then return end
                local picture = create("ImageLabel", {BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Crop, AnchorPoint = anchor, Position = position, Size = tile.Size}, frame)
                corner(picture)
                window:Mirror(picture)
                tile.Visible, row.Icon = false, picture
                window:_showIcon(row)
            end)
        end
    end
    if row.Title then
        local tall = options.Description ~= nil
        row.Label = window:_text({
            TextSize = 16, Position = UDim2.fromOffset(left, tall and 7 or 0), Size = UDim2.new(1, -left - 90, 0, tall and 20 or ROW),
        }, "Label", frame)
        window:_say(row.Label, "Text", table.unpack(row.Title, 1, row.Title.n))
        if tall then
            -- A long description continues on the next line and the row grows with it.
            frame.AutomaticSize = Enum.AutomaticSize.Y
            local room = create("Frame", {
                BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(left, 27), Size = UDim2.new(1, -left - 90, 0, 0),
            }, frame)
            create("UIPadding", {PaddingBottom = UDim.new(0, 9)}, room)
            window:_text({
                Text = options.Description, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 16),
            }, "Secondary", room)
        end
    end
    -- One broken row must not keep the rest of the page from appearing.
    local build = row.Build
    row.Build = nil
    pcall(build, row)
    window:Mirror(frame)
end

-- Extra values fill "{}" in the text.
function Section:_setTitle(row, text, ...)
    row.Title, row.Search = table.pack(text, ...), {text, row.Search[2]}
    if row.Label then self.Window:_say(row.Label, "Text", text, ...) end
end

---------------------------------------------------------------- elements

-- Every element gets a flag, so configs and macros work without extra code. Flag = false opts out.
-- A tab that got a new title keeps its old one as Flag, so that saved configs still fit.
-- Save = true is for personal settings: what the player chooses is remembered by itself and comes back on
-- every start. Such elements are not part of configs.
function Section:_register(options, element, kind)
    element.Kind = kind
    self.Window.LastElement = os.clock()
    if options.Flag == false or self.Hidden then return element end
    local window = self.Window
    local base = options.Flag or table.concat({self.Tab.Flag, self.Title or "", options.Title or kind}, "/")
    local flag, index = base, 1
    while window.Flags[flag] do
        index += 1
        flag = base .. "#" .. index
    end
    element.Flag = flag
    window.Flags[flag] = element
    table.insert(window.FlagOrder, flag)
    if options.Save then
        element.Save = true
        -- What was remembered, or nil if the player never chose anything.
        function element:GetSaved() return window:_savedValues()[self.Flag] end
        -- For a value that changed outside the window. Until the start is over the remembered one counts.
        function element:SaveNow() if self.Restored then window:_saveValue(self) end end
        window:_restoreSoon()
    end
    return element
end

-- With a Link the button copies the address, like Window:AddButton.
function Section:Button(options)
    local window = self.Window
    local element = {}
    function element:Press(silent)
        if not silent then window:_record(element) end
        if options.Link then window:_copyLink(options) end
        fire(options.Callback)
    end
    self:_row(options, function(row)
        if options.Style ~= "Plain" then window:_bind(row.Label, "TextColor3", options.Destructive and function() return hex("FF383C") end or "Accent") end
        window:_connect(row.Frame.Activated, function() element:Press() end)
    end, true)
    return self:_register(options, element, "Button")
end

-- The value may use all the space the title leaves free, but always keeps enough to stay readable.
function Section:_share(row, value, right, inLine)
    local title = row.Label
    title.Size = UDim2.new(1, -row.Left - right - 106, title.Size.Y.Scale, title.Size.Y.Offset)
    create("UISizeConstraint", {MinSize = Vector2.new(90, 0)}, value)
    local function fit()
        local height = inLine and title.Size.Y or UDim.new(1, 0)
        value.Size = UDim2.new(1, -row.Left - math.ceil(textWidth(title.Text, 16)) - 16 - right, height.Scale, height.Offset)
    end
    self.Window:_connect(title:GetPropertyChangedSignal("Text"), fit)
    task.spawn(fit)
end

-- With a Callback the label can be clicked.
function Section:Label(options)
    options = type(options) == "string" and {Title = options} or options
    local window = self.Window
    local shown, value = table.pack(tostring(options.Value or "")), nil
    local row = self:_row({
        Title = options.Title, Description = options.Description, Icon = options.Icon, Color = options.Color, Image = options.Image, KeepIcon = options.KeepIcon, Visible = options.Visible,
    }, function(row)
        if options.Callback then window:_connect(row.Frame.Activated, function() fire(options.Callback) end) end
        value = window:_text({
            TextXAlignment = Enum.TextXAlignment.Right, TextSize = 16,
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, options.Description and 7 or 0), Size = UDim2.new(0.5, -20, 1, 0),
        }, "Secondary", row.Frame)
        window:_say(value, "Text", table.unpack(shown, 1, shown.n))
        self:_share(row, value, 20, options.Description ~= nil)
    end, options.Callback ~= nil)
    -- Extra values fill "{}" in the text: label:SetValue("{} steps saved", 8)
    return {
        SetTitle = function(_, text, ...) self:_setTitle(row, text, ...) end,
        SetValue = function(_, text, ...)
            shown = table.pack(text, ...)
            if value then window:_say(value, "Text", text, ...) end
        end,
        SetVisible = function(_, visible)
            if self.Hidden or row.Hidden == (visible ~= true) then return end
            regainRights()
            row.Hidden = visible ~= true
            if window.Searching then return window:_refilter() end
            self:_update()
        end,
    }
end

function Section:Paragraph(options)
    local window = self.Window
    local shown, label = table.pack(options.Text or ""), nil
    local row = self:_row({}, function(row)
        row.Frame.AutomaticSize = Enum.AutomaticSize.Y
        row.Frame.Size = UDim2.fromScale(1, 0)
        label = window:_text({
            TextSize = 15, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromScale(1, 0),
        }, "Label", row.Frame)
        window:_say(label, "Text", table.unpack(shown, 1, shown.n))
        create("UIPadding", {PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20), PaddingTop = UDim.new(0, 15), PaddingBottom = UDim.new(0, 15)}, label)
    end, false, 30)
    row.Search = options.Text
    return {Set = function(_, text, ...)
        shown, row.Search = table.pack(text, ...), text
        if label then window:_say(label, "Text", text, ...) end
    end}
end

function Section:Switch(options)
    local window = self.Window
    local element = {Value = options.Default == true}
    local show
    function element:Set(value, silent)
        value = value == true
        local changed = value ~= self.Value
        self.Value = value
        if show then show(value) end
        if changed and not silent then fire(options.Callback, value) end
    end
    self:_row(options, function(row)
        -- Even sizes, so the 2-point gap around the thumb is the same on every side.
        local SIZE, MIN_X, MAX_X = Vector2.new(64, 28), 20.5, 43.5

        local area = create("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(SIZE.X, SIZE.Y), Active = true}, row.Frame)
        local track = create("Frame", {Size = UDim2.fromScale(1, 1)}, area)
        corner(track)
        local on = newSpring(element.Value and 1 or 0, 0.33, 1, function(value)
            track.BackgroundColor3 = window.Theme.SwitchOff:Lerp(window.Theme.SwitchOn, math.clamp(value, 0, 1))
        end)
        -- Re-run on theme changes through a binding on the track itself.
        window:_bind(track, "BackgroundColor3", function(theme) return theme.SwitchOff:Lerp(theme.SwitchOn, math.clamp(on.target, 0, 1)) end)

        local thumb = window:_thumb(area, nil, {track = track, low = MIN_X, high = MAX_X})
        local travel = newSpring(element.Value and MAX_X or MIN_X, 0.42, 1, function(value, velocity) thumb.move(value, velocity) end, 0.02)
        thumb.move(travel.value)
        window.Thumbs[thumb] = true

        -- Without Liquid Glass the thumb goes a little too far and comes back.
        function show(value)
            on:To(value and 1 or 0)
            travel:To(value and MAX_X or MIN_X, window.Flat and 0.34 or 0.42, window.Flat and 0.5 or 1)
        end
        local function commit(value)
            if value == element.Value then return show(value) end
            element:Set(value)
            window:_record(element)
        end

        local from, moved, shown, began
        window:_drag(area, function()
            from, moved, shown, began = travel.value, false, element.Value, os.clock()
            window:_activePage().ScrollingEnabled = false
            thumb.down()
        end, function(delta)
            local x = delta.X * window:_forward() / window:_scale()
            if math.abs(x) > 4 then moved = true end
            if not moved then return end
            local wanted = from + x
            local over = wanted < MIN_X and wanted - MIN_X or wanted > MAX_X and wanted - MAX_X or 0
            if over ~= 0 then
                -- Rubber band past either end.
                wanted = math.clamp(wanted, MIN_X, MAX_X) + rubber(over, 16)
            end
            travel:To(wanted, 0.08, 1)
            shown = wanted > (MIN_X + MAX_X) / 2
            on:To(shown and 1 or 0)
        end, function()
            window:_activePage().ScrollingEnabled = true
            if moved then commit(shown) else commit(not element.Value) end
            -- A quick tap still shows the lens: grow, slide, shrink.
            task.delay(math.max(0, 0.16 - (os.clock() - began)), thumb.up)
        end, true)
    end)
    return self:_register(options, element, "Switch")
end

-- Fine = {Min = 450, Max = 460, Step = 1} counts in smaller steps between two values. That part gets
-- more room on the track (Share, 0.3 by default), so every step can be hit with a finger.
function Section:Slider(options)
    local window = self.Window
    local low, high, step = options.Min or 0, options.Max or 100, options.Step or 1
    local hasTitle = options.Title ~= nil
    local extra = hasTitle and options.Description and 16 or 0
    local fine = options.Fine
    if fine and fine.Min <= low and fine.Max >= high then step, fine = fine.Step or 1, nil end
    local share = fine and (fine.Share or 0.3) or 0
    -- Track length per unit outside the fine part, and where that part begins.
    local unit = high > low and (1 - share) / (high - low - (fine and fine.Max - fine.Min or 0)) or 0
    local fineStart = fine and (fine.Min - low) * unit or 1
    local function quantise(value)
        value = math.clamp(tonumber(value) or low, low, high)
        if fine and (value == fine.Min or value == fine.Max) then return value end
        local from, by = low, step
        if fine and value > fine.Min and value < fine.Max then from, by = fine.Min, fine.Step or 1 end
        value = from + math.floor((value - from) / by + 0.5) * by
        return math.clamp(tonumber(string.format("%.4f", value)), low, high)
    end
    local function toRatio(value)
        if not fine or value <= fine.Min then return (value - low) * unit end
        if value >= fine.Max then return 1 - (high - value) * unit end
        return fineStart + (value - fine.Min) / (fine.Max - fine.Min) * share
    end
    local function fromRatio(ratio)
        if unit == 0 then return low end
        if not fine or ratio <= fineStart then return low + ratio / unit end
        if ratio >= fineStart + share then return high - (1 - ratio) / unit end
        return fine.Min + (ratio - fineStart) / share * (fine.Max - fine.Min)
    end
    local suffix = options.Suffix or ""
    local element = {Value = quantise(options.Default or low)}
    local readout, slide
    local function write(value)
        element.Value = value
        if readout then window:_say(readout, "Text", tostring(value) .. suffix) end
    end
    function element:Set(value, silent)
        value = quantise(value)
        local changed = value ~= self.Value
        write(value)
        if slide then slide(toRatio(value), 0.35) end
        if changed and not silent then fire(options.Callback, value) end
    end
    -- Each end takes an icon name or a short text. Icons are looked up now like those of the rows.
    local ends = {[0] = options.Left and Library:_findIcon(options.Left), [1] = options.Right and Library:_findIcon(options.Right)}
    local row = self:_row({Icon = options.Icon, Color = options.Color}, function(row)
        if hasTitle then
            if options.Description then
                window:_text({Text = options.Description, TextSize = 12, Position = UDim2.fromOffset(row.Left, 30), Size = UDim2.new(1, -row.Left - 20, 0, 16)}, "Secondary", row.Frame)
            end
            window:_text({Text = options.Title, TextSize = 16, Position = UDim2.fromOffset(row.Left, 8), Size = UDim2.new(1, -row.Left - 110, 0, 24)}, "Label", row.Frame)
            readout = window:_text({
                TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 8), Size = UDim2.fromOffset(90, 24),
            }, "Secondary", row.Frame)
        end

        local left, right = row.Left, 20
        local centre = hasTitle and 54 + extra or ROW / 2
        local caps = {}
        local function cap(value, side)
            if not value then return 0 end
            local anchor = Vector2.new(side, 0.5)
            local position = UDim2.new(side, side == 0 and left or -right, 0, centre)
            if ends[side] then
                caps[side] = {icon = window:_icon(ends[side], 20, "Secondary", {AnchorPoint = anchor, Position = position}, row.Frame), position = position}
                return 30
            end
            window:_text({
                Text = tostring(value), TextSize = 14, AnchorPoint = anchor, Position = position, Size = UDim2.fromOffset(44, 20),
                TextXAlignment = side == 0 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
            }, "Secondary", row.Frame)
            return 52
        end
        left += cap(options.Left, 0)
        right += cap(options.Right, 1)

        local area = create("Frame", {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, left, 0, centre), Size = UDim2.new(1, -left - right, 0, 36), Active = true,
        }, row.Frame)
        local base = create("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6)}, area)
        corner(base)
        window:_bind(base, "BackgroundColor3", "Fill")
        local fill = create("Frame", {Size = UDim2.fromScale(0, 1)}, base)
        corner(fill)
        window:_bind(fill, "BackgroundColor3", "Accent")
        local function trackWidth() return math.max(area.AbsoluteSize.X / window:_scale(), THUMB_W + 1) end
        local thumb
        local first, filled, last = 0, 0, 0
        thumb = window:_thumb(area, function()
            return {width = trackWidth(), height = 6, color = fill.BackgroundColor3, rest = base.BackgroundColor3, first = first, fill = filled, last = last}
        end)
        window.Thumbs[thumb] = true
        local pulled = 0
        local function place(value, velocity)
            local width = trackWidth()
            local start, stop = THUMB_W / 2, width - THUMB_W / 2
            local x = start + value * (stop - start)
            -- Pulled past an end the track stretches: that end follows the most, the other one a little.
            local over = x - math.clamp(x, start, stop)
            first = over * (over < 0 and 0.72 or 0.29)
            last = width + over * (over < 0 and 0.29 or 0.72)
            -- The colour ends in the middle of the thumb, but close to an end it runs on to that end.
            local toEnd = math.clamp((x - stop) / 7 + 1, 0, 1) - math.clamp((start - x) / 7 + 1, 0, 1)
            filled = math.clamp(x + toEnd * THUMB_W / 2, first, last)
            window:Put(base, UDim2.new(0, first, 0.5, 0))
            base.Size = UDim2.new(1, last - first - width, 0, 6)
            fill.Size = UDim2.new(0, filled - first, 1, 0)
            if over ~= pulled then
                pulled = over
                for side, item in pairs(caps) do
                    local pull = (side == 0) == (over < 0) and over or 0
                    window:Put(item.icon, item.position + UDim2.fromOffset(pull * 0.46, 0))
                    item.icon.Size = UDim2.fromOffset(20 + math.abs(pull) * 0.28, 20 + math.abs(pull) * 0.28)
                end
            end
            thumb.move(x, velocity)
        end
        local travel = newSpring(0, 0.35, 1, function(value, velocity) place(value, velocity * trackWidth()) end, 0.0005)
        window:_connect(area:GetPropertyChangedSignal("AbsoluteSize"), function() place(travel.value) end)
        -- Without Liquid Glass the slider moves at once.
        function slide(ratio, response)
            if window.Flat then travel:Snap(ratio) else travel:To(ratio, response, 1) end
        end

        write(element.Value)
        travel:Snap(toRatio(element.Value))

        local from, before
        window:_drag(area, function(input)
            window:_activePage().ScrollingEnabled = false
            before = element.Value
            local x = (input.Position.X - area.AbsolutePosition.X) / window:_scale()
            if window.RightToLeft then x = trackWidth() - x end
            -- Grabbing the thumb keeps its offset; touching the track jumps there.
            from = math.abs(x - thumb.x) < 26 and math.clamp(travel.value, 0, 1) or math.clamp((x - THUMB_W / 2) / (trackWidth() - THUMB_W), 0, 1)
            thumb.down()
            slide(from, 0.12)
            local value = quantise(fromRatio(from))
            if value ~= element.Value then
                write(value)
                fire(options.Callback, value)
            end
        end, function(delta)
            local range = trackWidth() - THUMB_W
            local wanted = from + delta.X * window:_forward() / window:_scale() / range
            local position = math.clamp(wanted, 0, 1)
            slide(window.Flat and position or position + rubber((wanted - position) * range, 18) / range, 0.09)
            local value = quantise(fromRatio(position))
            if value ~= element.Value then
                write(value)
                fire(options.Callback, value)
            end
        end, function()
            window:_activePage().ScrollingEnabled = true
            slide(toRatio(element.Value), 0.3)
            thumb.up()
            if element.Value ~= before then window:_record(element) end
        end, true)
    end, false, hasTitle and 78 + extra or ROW)
    if hasTitle then row.Search = {options.Title, options.Description or ""} end
    return self:_register(options, element, "Slider")
end

function Section:Textbox(options)
    local window = self.Window
    local element = {Value = tostring(options.Default or "")}
    local box
    function element:Set(value, silent)
        value = tostring(value)
        local changed = value ~= self.Value
        self.Value = value
        if box then box.Text = value end
        if changed and not silent then fire(options.Callback, value) end
    end
    self:_row(options, function(row)
        box = create("TextBox", {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 0),
            Size = options.Title and UDim2.new(0.5, -20, 1, 0) or UDim2.new(1, -row.Left - 20, 1, 0),
            Text = element.Value, ClearTextOnFocus = false, ClipsDescendants = true,
            TextXAlignment = options.Title and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left, FontFace = font(), TextSize = 16,
        }, row.Frame)
        window:_bind(box, "TextColor3", "Label")
        window:_bind(box, "PlaceholderColor3", "Tertiary")
        window:_say(box, "PlaceholderText", options.Placeholder or "")
        if row.Label then self:_share(row, box, 20) end
        window:_connect(box.FocusLost, function()
            if box.Text ~= element.Value then
                element:Set(box.Text)
                window:_record(element)
            end
        end)
    end)
    return self:_register(options, element, "Textbox")
end

function Section:Dropdown(options)
    local window = self.Window
    local element = {Values = options.Values or {}, Multi = options.Multi == true}
    element.Value = options.Default or (element.Multi and {} or nil)
    local write
    function element:Set(value, silent)
        if self.Multi then value = type(value) == "table" and table.clone(value) or {value} end
        local changed = self.Multi or value ~= self.Value
        self.Value = value
        if write then write() end
        if changed and not silent then fire(options.Callback, self.Multi and table.clone(value) or value) end
    end
    function element:Refresh(values)
        self.Values = values
        if self._menu and window.Menu == self._menu then window:_closeMenu() end
    end
    function element:_isSelected(value)
        if self.Multi then return table.find(self.Value, value) ~= nil end
        return self.Value == value
    end
    function element:_choose(value)
        if self.Multi then
            local list = table.clone(self.Value)
            local index = table.find(list, value)
            if index then table.remove(list, index) else table.insert(list, value) end
            value = list
        end
        self:Set(value)
        window:_record(self)
    end
    self:_row(options, function(row)
        element._chevron = window:_icon("chevrons-up-down", 15, "Tertiary", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0)}, row.Frame)
        local label = window:_text({
            TextXAlignment = Enum.TextXAlignment.Right, TextSize = 16, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.new(0.5, -40, 1, 0),
        }, "Secondary", row.Frame)
        if row.Label then self:_share(row, label, 40) end
        element._label = label
        function write()
            window:_bind(label, "Text", function()
                local chosen = element.Multi and element.Value or {element.Value}
                local names = {}
                for _, value in ipairs(chosen) do table.insert(names, window:Translate(value)) end
                return #names > 0 and table.concat(names, ", ") or window:Translate(options.Placeholder or "None")
            end)
        end
        write()
        window:_connect(row.Frame.Activated, function() window:_openMenu(element, row.Frame) end)
    end, true)
    return self:_register(options, element, "Dropdown")
end

---------------------------------------------------------------- dropdown menu

function Window:_openMenu(element, anchor)
    if self.Menu then return self:_closeMenu() end
    local values = element.Values
    if #values == 0 or self.Morphing or self.Minimized or self.ActiveInput then return end
    -- As wide as the longest entry. Measuring may yield while the font loads.
    local widest = 0
    for _, value in ipairs(values) do
        widest = math.max(widest, textWidth(self:Translate(value), 14))
    end
    if self.Menu or self.Destroyed or self.ActiveInput then return end
    self:_endCrossing()
    local scale = self:_scale()
    local rootPosition = self.Root.AbsolutePosition
    local rootSize = self.Root.AbsoluteSize / scale
    local rowHeight, padding = 36, 7
    local width = math.clamp(math.ceil(widest) + 64, 120, math.max(math.min(320, rootSize.X - 24), 120))
    local height = #values * rowHeight + padding * 2
    local limit = math.min(330, rootSize.Y - 24)
    if height > limit then
        -- Cuts the last visible entry in half, which shows that the list goes on.
        local rows = math.max(math.floor((limit - padding * 2) / rowHeight - 0.5), 1) + 0.5
        height = rows * rowHeight + padding * 2
    end
    local origin = (anchor.AbsolutePosition - rootPosition) / scale
    local extent = anchor.AbsoluteSize / scale
    local x = math.max(origin.X + extent.X - width - 6, 12)
    if self.RightToLeft then x = math.min(origin.X + 6, rootSize.X - width - 12) end
    local y = math.clamp(origin.Y + extent.Y / 2 - 20, 12, math.max(rootSize.Y - height - 12, 12))
    -- The value text turns into a drop, which falls out of the row and swells into the menu. Closing, the
    -- menu shrinks back into the row and the value springs up again. Measured on an iPad.
    local function trigger()
        local textWidth = math.min(element._label.TextBounds.X, element._label.AbsoluteSize.X) / scale
        return self.RightToLeft and origin.X + 8 or origin.X + extent.X - 52 - textWidth, origin.Y + extent.Y / 2 - 16, textWidth + 44, 32
    end
    element._menu = nil

    local shield = create("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, self.Overlay)
    local glass = self:_glass({Name = "Menu", ZIndex = 2}, 24, self.Overlay)
    glass.Holder.Active = true
    local corners = {}
    for _, object in ipairs(glass.Holder:GetDescendants()) do
        if object:IsA("UICorner") then table.insert(corners, object) end
    end
    local menu = {glass = glass, shield = shield}
    self.Menu, element._menu = menu, menu

    -- The backdrop stays fixed in window space while the glass grows over it. The list moves with the glass.
    glass.Backdrop.Size = UDim2.fromOffset(width, height)
    self:_capture(glass.Backdrop, self.Detail, rootPosition + Vector2.new(x, y) * scale, Vector2.new(width, height), 12)
    glass.Content.AnchorPoint, glass.Content.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    glass.Content.Size = UDim2.fromOffset(width, height)
    local listZoom = create("UIScale", {}, glass.Content)
    local list = create("ScrollingFrame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, padding), Size = UDim2.new(1, 0, 1, -padding * 2), CanvasSize = UDim2.fromOffset(0, #values * rowHeight),
        ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, glass.Content)
    local fades, items = {}, {}
    local radius = 24
    -- The hover highlight fades with the menu instead of staying behind as a grey box.
    function menu.paint()
        local shown = menu.spring and math.clamp((menu.spring.value - 0.4) / 0.4, 0, 1) or 0
        for _, item in ipairs(items) do item.BackgroundTransparency = 1 - (item == menu.hovered and 0.08 * shown or 0) end
    end
    for index, value in ipairs(values) do
        local item = create("TextButton", {
            Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(7, (index - 1) * rowHeight), Size = UDim2.new(1, -14, 0, rowHeight),
        }, list)
        corner(item, 17)
        self:_bind(item, "BackgroundColor3", "Hover")
        local check = self:_icon("check", 15, "Label", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0)}, item)
        check.Visible = element:_isSelected(value)
        local caption = self:_text({Text = tostring(value), TextSize = 14, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -40, 1, 0)}, "Label", item)
        local middle = padding + (index - 0.5) * rowHeight - height / 2
        table.insert(fades, {check, "ImageTransparency", middle})
        table.insert(fades, {caption, "TextTransparency", middle})
        item.MouseEnter:Connect(function() if not isTouch() then menu.hovered = item menu.paint() end end)
        item.MouseLeave:Connect(function() if menu.hovered == item then menu.hovered = nil end menu.paint() end)
        table.insert(items, item)
        item.Activated:Connect(function()
            if menu.closing then return end
            element:_choose(value)
            if element.Multi then check.Visible = element:_isSelected(value) else self:_closeMenu() end
        end)
    end
    self:Mirror(list)

    -- The round drop only takes on the corners of the menu towards the end.
    -- The fall is quicker than the growing and glides back up a little, which gives the path its curve.
    local function redraw()
        if not springs[menu.spring] then menu.spring.update(menu.spring.value) end
    end
    menu.form, menu.fall = newSpring(0, 0.42, 1, redraw), newSpring(0, 0.22, 0.58, redraw)
    menu.spring = newSpring(0, 0.34, 0.75, function(value)
        local amount, settled = math.max(value, 0), math.clamp(menu.form.value, 0, 1)
        local tx, ty, tw, th = trigger()
        local w, h = lerp(tw, width, amount), lerp(th, height, amount)
        local fallen = menu.closing and menu.falling(amount) or menu.fall.value
        local middleX, middleY = lerp(tx + tw / 2, x + width / 2, amount), lerp(ty + th / 2, y + height / 2, fallen)
        local px, py = middleX - w / 2, middleY - h / 2
        glass.Holder.Position = UDim2.fromOffset(px, py)
        glass.Holder.Size = UDim2.fromOffset(w, h)
        glass.Backdrop.Position = UDim2.fromOffset(x - px, y - py)
        radius = lerp(math.min(w, h) / 2, math.min(24, h / 2), settled)
        for _, object in ipairs(corners) do object.CornerRadius = UDim.new(0, radius) end
        listZoom.Scale = 1 + 0.12 * (1 - settled)

        -- Closing, the glass fades early and only a hint of it goes back into the row.
        -- Closed early, it fades from what was visible at that moment.
        if not menu.closing then menu.shown, menu.visible = smooth(amount / 0.4), math.clamp((amount - 0.4) / 0.4, 0, 1) end
        local left = menu.closing and math.min(amount / menu.start, 1) or 1
        local shown = menu.closing and menu.shown * (0.3 * smooth(left / 0.25) + 0.7 * smooth((left - 0.4) / 0.55)) or menu.shown
        glass.Group.GroupTransparency = 1 - shown
        for _, stroke in ipairs(glass.Strokes) do stroke.Transparency = 1 - shown end
        glass.Shadow.Transparency = lerp(1, 0.8, shown)
        if element._menu == menu then
            local away = menu.closing and amount / 0.15 or menu.fall.value / 0.6
            local gone = smooth(away)
            -- Below zero the value rises above its place for a moment.
            local offset = menu.closing and value < 0 and value * 130 or math.clamp(away, 0, 1) * 12
            element._label.TextTransparency, element._chevron.ImageTransparency = gone, gone
            self:Put(element._label, UDim2.new(1, -40, 0.5, offset))
            self:Put(element._chevron, UDim2.new(1, -18, 0.5, offset))
        end

        -- Text that the round corners would not cover yet stays hidden.
        local visible = menu.closing and menu.visible * smooth((left - 0.45) / 0.45) or menu.visible
        local inset = radius - math.sqrt(math.max(radius ^ 2 - math.max(radius - 13, 0) ^ 2, 0))
        for _, item in ipairs(fades) do
            local covered = 1
            if settled < 0.98 then
                local room = h / 2 - inset - math.abs(item[3] - list.CanvasPosition.Y / scale) * listZoom.Scale - 4
                covered = math.max(math.clamp(room / 10, 0, 1), (settled - 0.8) / 0.18)
            end
            item[1][item[2]] = 1 - visible * covered
        end
        menu.paint()
    end)
    -- Going back in, the middle stays behind and then follows. It starts where the menu is at that moment.
    function menu.falling(amount)
        local path = amount + 1.6 * amount * math.max(1 - amount, 0)
        if not menu.offset then
            menu.from = math.max(amount, 0.01)
            menu.offset = menu.fall.value - path
        end
        return path + menu.offset * math.min(amount / menu.from, 1)
    end
    menu.spring.update(0)
    menu.fall:To(1)
    -- The drop forms first.
    task.delay(0.05, function()
        if menu.closing then return end
        menu.form:To(1)
        menu.spring:To(1)
    end)
    shield.Activated:Connect(function() self:_closeMenu() end)
end

function Window:_closeMenu()
    local menu = self.Menu
    if not menu then return end
    self.Menu = nil
    menu.closing, menu.start = true, math.max(menu.spring.value, 0.01)
    menu.shield:Destroy()
    -- Taps already reach what is below again.
    menu.glass.Holder.Active, menu.glass.Holder.Interactable = false, false
    for _, object in ipairs(menu.glass.Content:GetDescendants()) do
        if object:IsA("GuiButton") or object:IsA("ScrollingFrame") then object.Active, object.Interactable = false, false end
    end
    self:_removeFadingMenu()
    self.FadingMenu = menu
    menu.fall:Stop()
    menu.form:To(0, 0.36, 1)
    menu.spring:To(0, 0.36, 0.7, function() self:_removeFadingMenu() end)
end

-- A menu that is still fading out must not travel along with a dragged window.
function Window:_removeFadingMenu()
    local menu = self.FadingMenu
    if not menu then return end
    self.FadingMenu = nil
    menu.form:Stop()
    menu.fall:Stop()
    menu.spring:Snap(0)
    menu.glass.Holder:Destroy()
end

---------------------------------------------------------------- notifications

local BANNER, BANNER_GAP, MAX_BANNERS = 350, 10, 3
local BANNER_OPACITY = 0.6

-- window:Notify("Saved") or
-- window:Notify({
--     Title = "Auto Farm", Text = "Finished 20 rounds.", Icon = "zap", Color = ..., Duration = 5,
--     Callback = function() ... end,                       -- tapping the banner
--     Buttons = {{Title = "Undo", Callback = function() ... end}},
-- })
-- Banners slide in at the top right, in languages read from right to left at the top left and on phones at
-- the top centre. They can be swiped away, wait while the pointer rests on them, and also show while the
-- window is minimised. Duration = 0 keeps one open.
function Window:Notify(options)
    regainRights()
    if type(options) ~= "table" then options = {Text = tostring(options)} end
    local banner = {}
    function banner.Dismiss()
        if banner.closing then return end
        banner.closing = true
        local index = table.find(self.Banners, banner)
        if index then table.remove(self.Banners, index) end
        if not banner.holder then return end
        self:_stackBanners()
        banner.shown:To(0, 0.35, 1, function() banner.holder:Destroy() end)
    end
    if not self.Destroyed then task.spawn(function() self:_showBanner(banner, options) end) end
    return banner
end

function Library:Notify(options)
    local window = self.Windows[#self.Windows]
    if not window then return nil end
    return window:Notify(options)
end

function Window:_showBanner(banner, options)
    local viewport = workspace.CurrentCamera.ViewportSize
    local phone = isPhone()
    local scale = phone and PHONE_SCALE * 1.1 or 1
    local title, message = options.Title or self.Title, self:Translate(options.Text or "")
    local buttons = options.Buttons or {}
    local textLeft, textRoom = 66, BANNER - 66 - 18
    local lines = 0
    if message ~= "" then
        local ok, bounds = pcall(function()
            return measureText(message, 14, textRoom)
        end)
        lines = math.clamp(math.ceil((ok and bounds.Y or 17) / 17 - 0.2), 1, 4)
    end
    if self.Destroyed or banner.closing then return end
    local bodyHeight = math.max(64, 14 + 20 + lines * 17 + 13)
    local height = bodyHeight + (#buttons > 0 and 46 or 0)

    local holder = create("Frame", {
        Name = "Banner", Size = UDim2.fromOffset(BANNER, height), AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, ZIndex = 500, Active = true,
    }, self.Gui)
    banner.holder, banner.height, banner.scale, banner.phone = holder, height * scale, scale, phone
    corner(holder, 24)
    create("UIScale", {Scale = scale}, holder)
    -- Opaque glass: the world, the game's interface and our window are redrawn blurred inside it.
    local group = create("CanvasGroup", {Name = "Glass", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0}, holder)
    corner(group, 24)
    local world = create("Frame", {Name = "World", Size = UDim2.fromScale(1, 1), ZIndex = 0}, group)
    local backdrop = create("Frame", {Name = "Backdrop", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, group)
    local tint = create("Frame", {Name = "Tint", Size = UDim2.fromScale(1, 1), ZIndex = 2}, group)
    local paintWorld = self:_worldBlur(world, Vector2.new(BANNER, height), scale)
    self:_bind(tint, "BackgroundColor3", function(theme) return self:_glassColor(theme, true) end)
    self:_bind(tint, "BackgroundTransparency", function() return self:_isSolid() and 0 or 1 - BANNER_OPACITY end)
    create("UIShadow", {BlurRadius = UDim.new(0, 28), Offset = UDim2.fromOffset(0, 8), Color = Color3.new(), Transparency = 0.72}, holder)
    self:_edge(holder, true)

    local iconPlace = {Position = UDim2.fromOffset(15, bodyHeight / 2 - 19)}
    if options.Icon or not self.Logo then
        self:_tile(options.Icon or "bell", options.Color, 38, iconPlace, holder)
    else
        corner(create("ImageLabel", {
            Image = self.Logo, ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = self.LogoColor, Size = UDim2.fromOffset(38, 38), Position = iconPlace.Position,
        }, holder), 9.5)
    end
    local top = (bodyHeight - 20 - lines * 17) / 2
    self:_text({Text = title, FontFace = font(SEMIBOLD), TextSize = 15, Position = UDim2.fromOffset(textLeft, top), Size = UDim2.fromOffset(textRoom - 64, 20)}, "Label", holder)
    self:_text({
        Text = "now", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, top), Size = UDim2.fromOffset(64, 20),
    }, "Secondary", holder)
    if lines > 0 then
        self:_text({
            Text = message, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
            Position = UDim2.fromOffset(textLeft, top + 20), Size = UDim2.fromOffset(textRoom, lines * 17 + 2),
        }, "Label", holder)
    end
    for index, spec in ipairs(buttons) do
        local width = (BANNER - 30 - (#buttons - 1) * 8) / #buttons
        local button = create("TextButton", {
            AutoButtonColor = false, Text = self:Translate(spec.Title or "OK"), FontFace = font(MEDIUM), TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(15 + (index - 1) * (width + 8), bodyHeight - 2), Size = UDim2.fromOffset(width, 34), ZIndex = 3,
        }, holder)
        corner(button)
        self:_bind(button, "BackgroundColor3", function(theme) return self:_glassColor(theme, true):Lerp(theme.Label, 0.14) end)
        self:_bind(button, "TextColor3", "Label")
        button.Activated:Connect(function()
            banner.Dismiss()
            fire(spec.Callback)
        end)
    end

    self:_alignInside(holder)

    local drag, captured = 0, Vector2.zero
    local function restX()
        if phone then return viewport.X / 2 end
        local edge = BANNER * scale / 2 + 16
        return self.RightToLeft and edge or viewport.X - edge
    end
    function banner.capture(y)
        captured = Vector2.new(restX(), y)
        if self:_isSolid() then return backdrop:ClearAllChildren() end
        local origin = self.Gui.AbsolutePosition + captured - Vector2.new(BANNER * scale / 2, 0)
        local sources = self:_gameInterface()
        if not self.Minimized and not self.Morphing then table.insert(sources, self.Root) end
        self:_capture(backdrop, sources, origin, Vector2.new(BANNER, height), 10, scale, true)
        paintWorld(captured, 1)
    end
    local function place()
        local shown = banner.shown.value
        local x, y = restX(), banner.offset.value
        if phone then
            y = lerp(-banner.height - 30, y, shown) + drag
        else
            x += (1 - shown) * (BANNER * scale + 50) * self:_forward() + drag
        end
        holder.Position = self:_onScreen(x, y)
        backdrop.Position = UDim2.fromOffset((captured.X - x) / scale, (captured.Y - y) / scale)
    end
    banner.shown = newSpring(0, 0.45, 0.82, place)
    banner.offset = newSpring(0, 0.4, 0.9, place, 0.05)
    table.insert(self.Banners, 1, banner)
    self:_stackBanners(banner)
    place()
    banner.shown:To(1)
    while #self.Banners > MAX_BANNERS do self.Banners[#self.Banners].Dismiss() end

    task.spawn(function()
        while task.wait(0.1) and holder.Parent and not banner.closing and not self.Destroyed do
            if not self:_isSolid() then paintWorld(captured, 0.4) end
        end
    end)

    local hovering, moved = false, false
    holder.MouseEnter:Connect(function() hovering = not isTouch() end)
    holder.MouseLeave:Connect(function() hovering = false end)
    self:_drag(holder, function() moved = false end, function(delta)
        if delta.Magnitude > 6 then moved = true end
        -- Follows the finger towards the edge it came from and resists the other way.
        local pull = phone and -delta.Y or delta.X * self:_forward()
        pull = pull > 0 and pull or pull * 0.15
        drag = phone and -pull or pull * self:_forward()
        place()
    end, function()
        if banner.closing then return end
        if math.abs(drag) > 50 then return banner.Dismiss() end
        if moved then
            local from = drag
            newSpring(1, 0.35, 0.8, function(value) drag = from * value if holder.Parent then place() end end):To(0)
        else
            banner.Dismiss()
            fire(options.Callback)
        end
    end)

    local remaining = options.Duration or 5
    if remaining <= 0 then return end
    while remaining > 0 and not banner.closing and not self.Destroyed do
        local passed = task.wait(0.1)
        if not hovering and not self.ActiveInput then remaining -= passed end
    end
    if not self.Destroyed then banner.Dismiss() end
end

-- Newest on top; the others move down. A new banner starts in its place instead of sliding there.
function Window:_stackBanners(new)
    local y = GuiService:GetGuiInset().Y + 8
    for _, banner in ipairs(self.Banners) do
        if banner == new then banner.offset:Hold(y) else banner.offset:To(y) end
        banner.capture(y)
        y += banner.height + BANNER_GAP * banner.scale
    end
end

---------------------------------------------------------------- key prompt

local PROMPT_W, PROMPT_H = 380, 432

-- A sign-in card that is shown before a script starts:
--   Library:CreateKeyPrompt({
--       Title = "Silence", Description = "Enter your key to continue.", Logo = ..., Accent = ..., Greetings = ...,
--       Button = "Continue", Footer = "...", Link = {Title = "Get Key", Icon = "discord", Link = "https://..."},
--       Source = {Title = "GitHub", Icon = "github", Link = "https://..."},      -- small button beside the close button
--       Validate = function(key) return key == "..." end,
--       Callback = function(key) ... end,      -- after a valid key, once the card has closed
--   })
-- Returns the prompt; prompt:Destroy() closes it without calling anything.
function Library:CreateKeyPrompt(options)
    local prompt = newBase(options)
    if options.Translations then self:AddTranslations(options.Translations) end
    prompt:SetLanguage(options.Language or "Auto")
    local gui = newGui()
    prompt.Gui = gui

    local dim = create("Frame", {BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Active = true}, gui)
    local holder = create("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(PROMPT_W, PROMPT_H), ZIndex = 2}, gui)
    corner(holder, RADIUS * 1.4)
    create("UIShadow", {BlurRadius = UDim.new(0, 50), Offset = UDim2.fromOffset(0, 18), Color = Color3.new(), Transparency = 0.6, Spread = UDim2.fromOffset(-4, -4), ShowBehindParent = true, ZIndex = -1}, holder)
    prompt.Holder, prompt.Zoom = holder, create("UIScale", {}, holder)
    local root = create("Frame", {Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true}, holder)
    prompt.Root = root
    prompt:_bind(squircle(RADIUS, {Size = UDim2.fromScale(1, 1), ZIndex = 0}, root), "ImageColor3", "Window")

    -- Position: centred until it is dragged, pushed up by the on-screen keyboard, sideways by the shake.
    local offset = Vector2.zero
    local base, open, shake, lift = 1, nil, nil, nil
    local function place()
        local viewport = workspace.CurrentCamera.ViewportSize
        base = math.min(isPhone() and PHONE_SCALE * 1.3 or 1, (viewport.X - 24) / PROMPT_W, (viewport.Y - 24) / PROMPT_H)
        local half = Vector2.new(PROMPT_W, PROMPT_H) * base / 2
        -- The upper half of the card stays within reach, so it can always be pulled back.
        offset = Vector2.new(math.clamp(offset.X, -viewport.X / 2, viewport.X / 2), math.clamp(offset.Y, half.Y - viewport.Y / 2, viewport.Y / 2))
        local function snap(value) return math.floor(value * pixelRatio + 0.5) / pixelRatio end
        holder.Position = prompt:_onScreen(snap(viewport.X / 2 + offset.X + shake.value - half.X) + half.X, snap(viewport.Y / 2 + offset.Y - lift.value - half.Y) + half.Y)
        prompt.Zoom.Scale = math.max(base * lerp(0.9, 1, open.value), 0.01)
        dim.BackgroundTransparency = 1 - 0.45 * math.clamp(open.value, 0, 1)
    end
    open, shake, lift = newSpring(0, 0.4, 0.85, place), newSpring(0, 0.17, 0.28, place, 0.05), newSpring(0, 0.35, 1, place, 0.05)

    local from
    prompt:_drag(root, function() from = offset end, function(delta)
        offset = from + Vector2.new(delta.X, delta.Y)
        place()
    end)

    local function line(y, height, size, token, props)
        props.Position, props.Size, props.TextSize = UDim2.fromOffset(24, y), UDim2.new(1, -48, 0, height), size
        props.TextXAlignment = Enum.TextXAlignment.Center
        return prompt:_text(props, token, root)
    end
    if prompt.Logo then
        corner(create("ImageLabel", {
            Image = prompt.Logo, ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = prompt.LogoColor, AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 34), Size = UDim2.fromOffset(76, 76),
        }, root), 19)
    else
        prompt:_tile("key-round", options.Color, 76, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34)}, root)
    end
    local title = line(124, 32, 24, "Label", {Text = not options.Greetings and prompt.Title or nil, FontFace = font(SEMIBOLD)})
    if options.Greetings then
        task.spawn(function() title.Text = prompt:_pickGreeting(Players.LocalPlayer.DisplayName, PROMPT_W - 48, 24) end)
    end
    line(156, 20, 15, "Secondary", {Text = options.Description or "Enter your key to continue."})

    -- The same glass as the close button. `accent` tints it the way iOS does: one even colour, and an
    -- edge in a brighter shade of it.
    local function glassPanel(props, accent)
        local glass = prompt:_glass(props, nil, root, true, accent)
        if not accent then return glass end
        function glass.color(theme) return theme.Accent end
        function glass.clear() return 0 end
        for _, stroke in ipairs(glass.Strokes) do
            local gradient = stroke:FindFirstChildOfClass("UIGradient")
            prompt:_bind(gradient, "Transparency", prompt.Bindings[gradient].Transparency)
        end
        prompt:_bind(glass.Tint, "BackgroundColor3", "Accent")
        prompt:_bind(glass.Tint, "BackgroundTransparency", function() return 0 end)
        prompt:_bind(glass.Strokes[1], "Color", function(theme) return theme.Accent:Lerp(Color3.new(1, 1, 1), 0.6) end)
        return glass
    end

    local input = glassPanel({Name = "Field", Position = UDim2.new(0.5, 0, 0, 221), Size = UDim2.new(1, -48, 0, 50)})
    local field = input.Content
    prompt:_icon("key-round", 18, "Tertiary", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 19, 0.5, 0)}, field)
    local box = create("TextBox", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -68, 1, 0), FontFace = font(), TextSize = 16,
        Text = "", ClearTextOnFocus = false, ClipsDescendants = true, TextXAlignment = Enum.TextXAlignment.Left,
    }, field)
    prompt:_bind(box, "TextColor3", "Label")
    prompt:_bind(box, "PlaceholderColor3", "Tertiary")
    prompt:_say(box, "PlaceholderText", "Key")
    input.Holder.Active = true
    local down = select(2, prompt:_elastic(input))
    prompt:_connect(input.Holder.InputBegan, down)
    prompt:_connect(box.InputBegan, down)

    local status = line(252, 20, 13, "Secondary", {})
    local shown = 0
    local function say(text, failed)
        shown += 1
        local current = shown
        prompt:_say(status, "Text", text)
        prompt:_bind(status, "TextColor3", failed and function() return hex("FF383C") end or "Secondary")
        if not failed then return end
        shake.velocity = 900
        shake:To(0)
        task.delay(3, function() if shown == current and not prompt.Destroyed then prompt:_say(status, "Text", "") end end)
    end

    local function button(y, text, icon, filled, callback)
        local glass = glassPanel({Name = "Button", Position = UDim2.new(0.5, 0, 0, y + 25), Size = UDim2.new(1, -48, 0, 50)}, filled)
        local row = create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, glass.Content)
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9),
        }, row)
        local tone = filled and function() return Color3.new(1, 1, 1) end or "Label"
        if icon then prompt:_icon(icon, 20, tone, {LayoutOrder = 1}, row) end
        prompt:_text({Text = text, FontFace = font(SEMIBOLD), TextSize = 16, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), LayoutOrder = 2}, tone, row)
        prompt:_pressable(glass, callback)
    end

    local function close(finished)
        if prompt.Destroyed then return end
        prompt.Destroyed = true
        prompt:_disconnect()
        box:ReleaseFocus(false)
        for _, banner in ipairs(prompt.Banners) do banner.holder.Visible = false end
        local from = prompt.Zoom.Scale
        newSpring(1, 0.2, 1, function(value)
            prompt.Zoom.Scale = math.max(from * value, 0.01)
            dim.BackgroundTransparency = 1 - 0.45 * math.clamp(value, 0, 1)
        end):To(0, nil, nil, function()
            gui:Destroy()
            fire(finished)
        end)
    end

    -- A green check covers the card before it closes.
    local function succeed(key)
        local cover = squircle(RADIUS, {Size = UDim2.fromScale(1, 1), ImageTransparency = 1, ZIndex = 50, Active = true}, root)
        prompt:_bind(cover, "ImageColor3", "Window")
        local badge = create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -22), Size = UDim2.fromOffset(92, 92), ZIndex = 51}, root)
        corner(badge)
        prompt:_bind(badge, "BackgroundColor3", "SwitchOn")
        prompt:_icon("check", 50, function() return Color3.new(1, 1, 1) end, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, badge)
        local zoom = create("UIScale", {Scale = 0.01}, badge)
        local caption = prompt:_text({
            Text = "Access Granted", FontFace = font(SEMIBOLD), TextSize = 20, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.new(0, 24, 0.5, 42), Size = UDim2.new(1, -48, 0, 28), ZIndex = 51,
        }, "Label", root)
        newSpring(0, 0.3, 1, function(value) cover.ImageTransparency, caption.TextTransparency = 1 - value, 1 - value end):To(1)
        newSpring(0, 0.45, 0.6, function(value) zoom.Scale = math.max(value, 0.01) end):To(1)
        task.wait(1.3)
        close(function() fire(options.Callback, key) end)
    end

    local busy, last = false, -math.huge
    local function submit()
        if busy or prompt.Destroyed then return end
        if os.clock() - last < 1 then return say("Too fast. Slow down.", true) end
        last = os.clock()
        local key = string.match(box.Text, "^%s*(.-)%s*$")
        if key == "" then return say("Please enter a key.", true) end
        busy = true
        say("Checking…")
        local ok, valid = pcall(options.Validate, key)
        if prompt.Destroyed then return end
        if ok and valid then return succeed(key) end
        busy = false
        box.Text = ""
        say("Invalid key. Try again.", true)
    end
    button(280, options.Button or "Continue", nil, true, submit)
    if options.Link then
        button(340, options.Link.Title or "Get Key", options.Link.Icon, false, function() prompt:_copyLink(options.Link) end)
    end
    if options.Footer then line(401, 18, 12, "Tertiary", {Text = options.Footer}) end
    prompt:_connect(box.FocusLost, function(enter) if enter then submit() end end)

    -- Round buttons at the top right, placed from right to left.
    local count = 0
    local function round(name, icon, callback)
        local glass = prompt:_glass({Name = name, Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -33 - count * 42, 0, 33), ZIndex = 8}, nil, root, true)
        count += 1
        prompt:_pressable(glass, callback)
        return prompt:_icon(icon, 16, "Secondary", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}, glass.Content)
    end
    function prompt.Destroy() close(options.OnClose) end
    round("Close", "x", prompt.Destroy)
    if options.Source then
        round("Source", options.Source.Icon or "github", function() prompt:_copyLink(options.Source) end)
    end
    prompt:_modeIcon(round("Mode", "moon", function() prompt:_switchMode() end))

    prompt:Mirror(root)

    local function avoidKeyboard()
        local top = UserInputService.OnScreenKeyboardVisible and UserInputService.OnScreenKeyboardPosition.Y or math.huge
        local bottom = workspace.CurrentCamera.ViewportSize.Y / 2 + offset.Y + (262 - PROMPT_H / 2) * base
        lift:To(math.max(0, bottom - top))
    end
    prompt:_connect(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"), avoidKeyboard)
    prompt:_connect(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"), avoidKeyboard)
    prompt:_connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), place)
    place()
    open:To(1)
    return prompt
end

---------------------------------------------------------------- themes at runtime

-- All colours change together, driven by one spring.
function Window:_repaint()
    -- A newer theme change replaces a fade that is still running.
    if self.Fade then self.Fade:Stop() end
    local changes = {}
    for object, list in pairs(self.Bindings) do
        for property, token in pairs(list) do
            local value = type(token) == "function" and token(self.Theme) or self.Theme[token]
            local from = object[property]
            if typeof(value) == "Color3" and typeof(from) == "Color3" and from ~= value then
                table.insert(changes, {object, property, from, value, token})
            else
                object[property] = value
            end
        end
    end
    self.Fade = #changes > 0 and newSpring(0, 0.35, 1, function(amount)
        amount = math.clamp(amount, 0, 1)
        for _, change in ipairs(changes) do
            local object, property, from, value, token = table.unpack(change)
            -- Something that was destroyed or given another colour meanwhile is left alone.
            local list = self.Bindings[object]
            if list and list[property] == token then object[property] = from:Lerp(value, amount) end
        end
    end) or nil
    if self.Fade then self.Fade:To(1, nil, nil, function() self.Fade = nil end) end
    if self._refreshSearch then task.delay(0.5, self._refreshSearch) end
end

-- For weak devices: opaque panels instead of blur and no soft shadows inside the window. Everything still moves the same way.
function Window:_reduce(reduced)
    if self.Destroyed or self.Reduced == reduced then return end
    self.Reduced = reduced
    self:_closeMenu()
    self:_showShadows()
    self:_repaint()
end

function Window:_showShadows()
    local shown = not self:_isSolid()
    for _, object in ipairs(self.Root:GetDescendants()) do
        if object:IsA("UIShadow") and object.Name ~= "ThumbShadow" then object.Enabled = shown end
    end
end

-- Off makes everything flat: plain colours without blur, light edges and lenses.
function Window:SetLiquidGlass(on)
    local flat = on == false
    if self.Destroyed or self.Flat == flat then return end
    self.Flat = flat
    self:_closeMenu()
    self:_showShadows()
    if self._nameTint then self._nameTint() end
    self:_repaint()
    self:_stackBanners()
end

-- "Auto" (default) reduces effects by itself when animations run slowly, "High" and "Low" are fixed.
function Window:SetQuality(quality)
    assert(quality == "Auto" or quality == "High" or quality == "Low", "SetQuality(\"Auto\" | \"High\" | \"Low\")")
    self.Quality = quality
    self:_reduce(quality == "Low")
end

-- "Auto", "Light", "Dark" or the name of an added theme.
function Window:SetTheme(name)
    if name ~= "Auto" and not Library.Themes[name] then return false end
    self.ThemeChoice = name
    self.ThemeName = name == "Auto" and automaticTheme() or name
    self:_repaint()
    return true
end
function Window:SetAccent(color)
    if self.Accent == color then return end
    self.Accent = color
    self:_repaint()
end
-- On leaves the icons in the sidebar and hides those in front of the elements.
function Window:SetTabIconsOnly(on)
    if self.TabIconsOnly == (on == true) then return end
    self.TabIconsOnly = on == true
    for _, tab in ipairs(self.Tabs) do
        for _, section in ipairs(tab.Sections) do
            for _, row in ipairs(section.Rows) do self:_showIcon(row) end
        end
    end
end
-- Icons and glass take on the accent colour separately.
function Window:SetTintedIcons(tinted)
    if self.TintedIcons == (tinted == true) then return end
    self.TintedIcons = tinted == true
    self:_repaint()
end
function Window:SetTinted(tinted)
    if self.Tinted == (tinted == true) then return end
    self.Tinted = tinted == true
    self:_repaint()
end

---------------------------------------------------------------- files

local canSave = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    and type(isfolder) == "function" and type(makefolder) == "function" and type(listfiles) == "function"

local function safeName(name)
    name = string.gsub(tostring(name or ""), "[^%w%-_ ]", "")
    name = string.match(name, "^%s*(.-)%s*$")
    return name ~= "" and string.sub(name, 1, 40) or nil
end

function Window:_path(kind, name)
    local path = ""
    for _, part in ipairs({"SilenceUI", safeName(self.Folder) or "Default", kind}) do
        path = path == "" and part or path .. "/" .. part
        if not isfolder(path) then makefolder(path) end
    end
    return name and path .. "/" .. name .. ".json" or path
end

function Window:_write(kind, name, data)
    name = safeName(name)
    if not canSave or not name then return false end
    return (pcall(function() writefile(self:_path(kind, name), HttpService:JSONEncode(data)) end))
end

function Window:_read(kind, name)
    name = safeName(name)
    if not canSave or not name then return nil end
    local ok, data = pcall(function()
        local path = self:_path(kind, name)
        return isfile(path) and HttpService:JSONDecode(readfile(path)) or nil
    end)
    return ok and type(data) == "table" and data or nil
end

function Window:_delete(kind, name)
    name = safeName(name)
    if not canSave or type(delfile) ~= "function" or not name then return false end
    local ok, deleted = pcall(function()
        local path = self:_path(kind, name)
        if not isfile(path) then return false end
        delfile(path)
        return true
    end)
    return ok and deleted
end

function Window:_list(kind)
    local names = {}
    if canSave then
        pcall(function()
            for _, path in ipairs(listfiles(self:_path(kind))) do
                local name = string.match(path, "([^/\\]+)%.json$")
                if name then table.insert(names, name) end
            end
        end)
    end
    table.sort(names)
    return names
end

-- Sets every element that has a value and passes the filter. Switches come last, so whatever they start
-- already knows the other settings.
function Window:_apply(values, filter)
    for _, switches in ipairs({false, true}) do
        for _, flag in ipairs(self.FlagOrder) do
            local element, value = self.Flags[flag], values[flag]
            if value ~= nil and element.Set and (element.Kind == "Switch") == switches and filter(element) then element:Set(value) end
        end
    end
end

function Window:_configValues()
    local values = {}
    for flag, element in pairs(self.Flags) do
        if element.Kind ~= "Button" and not element.Save then values[flag] = element.Value end
    end
    return values
end

-- Values of elements that are hidden here stay in the file.
function Window:SaveConfig(name)
    local values, saved = self:_configValues(), self:_read("configs", name)
    for flag, value in pairs(saved and type(saved.values) == "table" and saved.values or {}) do
        if self.Flags[flag] == nil then values[flag] = value end
    end
    return self:_write("configs", name, {version = 1, values = values})
end

function Window:LoadConfig(name)
    local data = self:_read("configs", name)
    if not data or type(data.values) ~= "table" then return false end
    self:_apply(data.values, function(element) return not element.Save end)
    return true
end

function Window:DeleteConfig(name) return self:_delete("configs", name) end

function Window:ListConfigs() return self:_list("configs") end

---------------------------------------------------------------- session

-- Carries everything that is switched on over to the next server, for scripts that reconnect by themselves.
function Window:SaveSession()
    return self:_write("start", "session", {version = 1, user = Players.LocalPlayer.UserId, time = os.time(), values = self:_configValues()})
end

-- Only counts when it was saved within the given seconds, so a normal start stays a normal start.
function Window:RestoreSession(seconds)
    local data = self:_read("start", "session")
    self:_delete("start", "session")
    if not data or type(data.values) ~= "table" or data.user ~= Players.LocalPlayer.UserId then return false end
    if type(data.time) ~= "number" or os.time() - data.time > seconds then return false end
    task.spawn(function()
        if not self:_waitForStart() then return end
        -- A config that loads on start goes first.
        task.wait(0.5)
        self:_apply(data.values, function(element) return not element.Save end)
    end)
    return true
end

---------------------------------------------------------------- remembered settings

function Window:_savedValues()
    if not self.Saved then
        local data = self:_read("start", "settings")
        self.Saved = data and type(data.values) == "table" and data.values or {}
    end
    return self.Saved
end

function Window:_saveValue(element)
    -- Another window may have written to the file meanwhile.
    self.Saved = nil
    local values = self:_savedValues()
    values[element.Flag] = element.Value
    self:_write("start", "settings", {version = 1, values = values})
end

-- Runs once the script has stopped adding controls, because callbacks may need what is built after them.
function Window:_restoreSoon()
    if self.Restoring then return end
    self.Restoring = true
    task.spawn(function()
        repeat task.wait(0.1) until self.Destroyed or os.clock() - self.LastElement > 0.25
        self.Restoring = false
        if self.Destroyed then return end
        self:_apply(self:_savedValues(), function(element)
            local isNew = element.Save and not element.Restored
            element.Restored = true
            return isNew
        end)
    end)
end

---------------------------------------------------------------- macros

-- Macros store element actions, not mouse positions, so they work in any layout.
-- Called for everything the player changes by hand.
function Window:_record(element)
    if element.Save then
        element.Restored = true
        self:_saveValue(element)
    end
    local recording = self.Recording
    if not recording or not element.Flag then return end
    local now = os.clock()
    local value = element.Value
    if type(value) == "table" then value = table.clone(value) end
    table.insert(recording.steps, {flag = element.Flag, value = value, wait = math.floor((now - recording.last) * 1000) / 1000})
    recording.last = now
end

function Window:StartRecording()
    self:StopMacro()
    self.Recording = {steps = {}, last = os.clock()}
end

function Window:StopRecording(name)
    local recording = self.Recording
    self.Recording = nil
    if not recording or #recording.steps == 0 then return false, 0 end
    return self:_write("macros", name, {version = 1, steps = recording.steps}), #recording.steps
end

function Window:DeleteMacro(name) return self:_delete("macros", name) end

function Window:ListMacros() return self:_list("macros") end

function Window:PlayMacro(name, loop, finished)
    local data = self:_read("macros", name)
    if not data or type(data.steps) ~= "table" or #data.steps == 0 then return false end
    self:StopMacro()
    self.Recording = nil
    self.MacroThread = task.spawn(function()
        local started = false
        repeat
            for index, step in ipairs(data.steps) do
                -- The pause before the very first step is only the way from the record button to the control.
                task.wait(index == 1 and not started and 0.03 or math.clamp(tonumber(step.wait) or 0, 0.03, 600))
                started = true
                local element = self.Flags[step.flag]
                if element and element.Kind == "Button" then element:Press(true) elseif element then element:Set(step.value) end
            end
        until not loop or self.Destroyed
        self.MacroThread = nil
        fire(finished)
    end)
    return true
end

function Window:StopMacro()
    if self.MacroThread then
        pcall(task.cancel, self.MacroThread)
        self.MacroThread = nil
    end
end

---------------------------------------------------------------- start

-- What runs by itself when the script is executed: {config = name, macro = name, loop = boolean}.
function Window:GetStart() return self:_read("start", "start") or {} end

function Window:SetStart(key, value)
    local start = self:GetStart()
    start[key] = value
    return self:_write("start", "start", start)
end

-- Waits until the script has added its controls and the character is in the game.
function Window:_waitForStart()
    local deadline = os.clock() + 60
    if not game:IsLoaded() then game.Loaded:Wait() end
    while not self.Destroyed and os.clock() < deadline do
        local character = Players.LocalPlayer.Character
        if character and character:FindFirstChild("HumanoidRootPart") and os.clock() - (self.LastElement or 0) > 1 then break end
        task.wait(0.1)
    end
    return not self.Destroyed
end

---------------------------------------------------------------- built-in tabs

local function sortedKeys(map)
    local keys = {}
    for key in pairs(map) do table.insert(keys, key) end
    table.sort(keys)
    return keys
end

local function languageCodes()
    local codes = {Auto = "Auto", English = "en"}
    for _, source in ipairs({Library.Translations, OWN_TEXTS}) do
        for code in pairs(source) do codes[LANGUAGE_NAMES[code] or code] = code end
    end
    for code, name in pairs(Library.LanguageFiles and LANGUAGE_NAMES or {}) do codes[name] = code end
    return codes
end

function Window:_languageNames()
    local names = sortedKeys(languageCodes())
    table.remove(names, table.find(names, "Auto"))
    table.insert(names, 1, "Auto")
    return names
end

-- The choice of a language. Put it where it fits; without it the appearance tab has one.
-- Remembered by itself, so it applies on every start and is not part of configs and macros.
function Section:LanguagePicker(options)
    options = options or {}
    local window = self.Window
    window.LanguagePicker = self:Dropdown({
        Title = "Language", Icon = options.Icon, Color = options.Color, Values = window:_languageNames(), Default = window:_languageName(), Flag = false,
        Callback = function(name)
            local code = languageCodes()[name] or "Auto"
            window:SetLanguage(code)
            window:SetStart("language", code)
        end,
    })
    return window.LanguagePicker
end

function Window:AddAppearanceTab()
    local tab = self:Tab({Title = "Appearance", Icon = "palette", Color = hex("6155F5")})
    local look = tab:Section({Title = "Appearance"})
    local themes = sortedKeys(Library.Themes)
    table.insert(themes, 1, "Auto")
    look:Dropdown({Title = "Theme", Values = themes, Default = self.ThemeChoice, Flag = "SilenceUI/Theme", Save = true, Callback = function(name) self:SetTheme(name) end})
    look:Dropdown({Title = "Accent", Values = sortedKeys(Library.Accents), Default = "Blue", Flag = "SilenceUI/Accent", Save = true, Callback = function(name) self:SetAccent(Library.Accents[name]) end})
    if not self.LanguagePicker then look:LanguagePicker() end
    -- Remembered by itself like the language.
    local clocks = {Auto = "Auto", ["12-Hour"] = "12h", ["24-Hour"] = "24h"}
    local shown = "Auto"
    for name, clock in pairs(clocks) do if clock == self.Clock then shown = name end end
    look:Dropdown({Title = "Time Format", Values = {"Auto", "12-Hour", "24-Hour"}, Default = shown, Flag = false, Callback = function(name)
        self:SetClock(clocks[name])
        self:SetStart("clock", clocks[name])
    end})
    look:Dropdown({Title = "Effects", Values = {"Auto", "High", "Low"}, Default = self.Quality, Flag = "SilenceUI/Effects", Save = true, Callback = function(value) self:SetQuality(value) end})
    look:Switch({Title = "Liquid Glass", Default = not self.Flat, Flag = "SilenceUI/LiquidGlass", Save = true, Callback = function(value) self:SetLiquidGlass(value) end})
    look:Switch({Title = "Tinted Icons", Flag = "SilenceUI/TintedIcons", Save = true, Callback = function(value) self:SetTintedIcons(value) end})
    look:Switch({Title = "Tinted Glass", Flag = "SilenceUI/Tinted", Save = true, Callback = function(value) self:SetTinted(value) end})
    local tint = look.Rows[#look.Rows]
    function self._nameTint()
        look:_setTitle(tint, self.Flat and "Tinted Elements" or "Tinted Glass")
    end
    self._nameTint()
    look:Switch({Title = "Tab Icons Only", Default = self.TabIconsOnly, Flag = "SilenceUI/TabIconsOnly", Save = true, Callback = function(value) self:SetTabIconsOnly(value) end})
    return tab
end

function Window:AddConfigTab()
    local tab = self:Tab({Title = "Configs & Macros", Icon = "folder", Color = hex("0088FF")})

    local configs = tab:Section({Title = "Configs", Description = not canSave and "This executor cannot save files." or nil})
    local configName = configs:Textbox({Title = "Name", Placeholder = "My Config", Flag = false})
    local configNames = self:ListConfigs()
    local saved = configs:Dropdown({Title = "Saved Config", Values = configNames, Flag = false, Callback = function(name) configName:Set(name, true) end})
    local configStatus = configs:Label({Title = "Status", Value = "Ready"})
    -- "Off" plus every saved name.
    local function startChoices(names)
        table.insert(names, 1, "Off")
        return names
    end
    -- The first tap asks, a second one within three seconds deletes. `finish` updates the lists.
    local function deleteButton(section, nameBox, status, remove, finish)
        local asked, askedAt = nil, 0
        section:Button({Title = "Delete", Destructive = true, Flag = false, Callback = function()
            local name = safeName(nameBox.Value)
            if not name then return status:SetValue("Enter a valid name") end
            if asked ~= name or os.clock() - askedAt > 3 then
                asked, askedAt = name, os.clock()
                return status:SetValue("Tap again to delete")
            end
            asked = nil
            local deleted = remove(name)
            status:SetValue(deleted and "Deleted" or "Not found")
            if deleted then
                nameBox:Set("", true)
                finish(name)
            end
        end})
    end
    local start = self:GetStart()
    local configStart
    configs:Button({Title = "Save", Flag = false, Callback = function()
        configStatus:SetValue(self:SaveConfig(configName.Value) and "Saved" or "Enter a valid name")
        saved:Refresh(self:ListConfigs())
        configStart:Refresh(startChoices(self:ListConfigs()))
    end})
    configs:Button({Title = "Load", Flag = false, Callback = function()
        configStatus:SetValue(self:LoadConfig(configName.Value) and "Loaded" or "Not found")
    end})

    deleteButton(configs, configName, configStatus, function(name) return self:DeleteConfig(name) end, function(name)
        saved:Refresh(self:ListConfigs())
        saved:Set(nil, true)
        configStart:Refresh(startChoices(self:ListConfigs()))
        if configStart.Value == name then configStart:Set("Off") end
    end)
    configStart = configs:Dropdown({
        Title = "Load on Start", Values = startChoices(table.clone(configNames)), Default = start.config or "Off", Flag = false,
        Callback = function(name) self:SetStart("config", name ~= "Off" and name or nil) end,
    })

    local macros = tab:Section({Title = "Macros"})
    local macroName = macros:Textbox({Title = "Name", Placeholder = "My Macro", Flag = false})
    local macroNames = self:ListMacros()
    local savedMacros = macros:Dropdown({Title = "Saved Macro", Values = macroNames, Flag = false, Callback = function(name) macroName:Set(name, true) end})
    local loop = macros:Switch({Title = "Repeat", Default = start.loop, Flag = false, Callback = function(value) self:SetStart("loop", value) end})
    local macroStatus = macros:Label({Title = "Status", Value = "Ready"})
    local macroStart
    local function play(name)
        if self.Recording then return macroStatus:SetValue("Stop recording first") end
        local ok = self:PlayMacro(name, loop.Value, function() macroStatus:SetValue("Finished") end)
        macroStatus:SetValue(ok and "Playing…" or "Not found")
        return ok
    end
    local function stop()
        self:StopMacro()
        macroStatus:SetValue("Stopped")
    end
    macros:Button({Title = "Start Recording", Flag = false, Callback = function()
        self:StartRecording()
        macroStatus:SetValue("Recording…")
    end})
    macros:Button({Title = "Stop and Save", Flag = false, Callback = function()
        if not safeName(macroName.Value) then return macroStatus:SetValue("Enter a valid name") end
        local ok, count = self:StopRecording(macroName.Value)
        macroStatus:SetValue(ok and "{} steps saved" or "Nothing recorded", count)
        savedMacros:Refresh(self:ListMacros())
        macroStart:Refresh(startChoices(self:ListMacros()))
    end})
    macros:Button({Title = "Play", Flag = false, Callback = function() play(macroName.Value) end})
    macros:Button({Title = "Stop Playback", Destructive = true, Flag = false, Callback = stop})
    deleteButton(macros, macroName, macroStatus, function(name) return self:DeleteMacro(name) end, function(name)
        savedMacros:Refresh(self:ListMacros())
        savedMacros:Set(nil, true)
        macroStart:Refresh(startChoices(self:ListMacros()))
        if macroStart.Value == name then macroStart:Set("Off") end
    end)
    macroStart = macros:Dropdown({
        Title = "Play on Start", Values = startChoices(table.clone(macroNames)), Default = start.macro or "Off", Flag = false,
        Callback = function(name) self:SetStart("macro", name ~= "Off" and name or nil) end,
    })

    if start.config or start.macro then
        task.spawn(function()
            if not self:_waitForStart() then return end
            -- States first, then the macro's steps on top of them.
            if start.config then
                local ok = self:LoadConfig(start.config)
                configStatus:SetValue(ok and "Loaded" or "Not found")
                self:Notify({Title = "Config", Icon = "folder", Text = self:Translate(ok and "{} loaded." or "{} was not found.", start.config)})
            end
            if start.macro and not self.Recording and not self.MacroThread then
                local ok = play(start.macro)
                self:Notify({
                    Title = "Macro", Icon = "play", Text = self:Translate(ok and "{} is playing." or "{} was not found.", start.macro),
                    Buttons = ok and {{Title = "Stop", Callback = stop}} or nil,
                })
            end
        end)
    end
    return tab
end

---------------------------------------------------------------- cleanup

-- Lets go of everything that is only kept to be faster and can be made again: measured texts, translated
-- texts, prepared search words, unused icons and connections of controls that are gone.
-- It also forgets objects that were destroyed. Runs by itself every minute while a window is open. Lua frees the memory on its next collection.
local CLEAN_SECONDS = 60

function Library:Clean()
    iconPack = nil
    table.clear(textWidths)
    self._finished = {}
    local searching = false
    for _, window in ipairs(self.Windows) do
        searching = searching or window.Searching
        local kept = {}
        for _, connection in ipairs(window.Connections) do
            if connection.Connected then table.insert(kept, connection) end
        end
        window.Connections = kept
        for object in pairs(window.Bindings) do
            if not object:IsDescendantOf(window.Gui) then window.Bindings[object] = nil end
        end
    end
    if searching then return end
    table.clear(prepared)
    table.clear(wordCodes)
    self._foreign = {}
end

function Library:_startCleaner()
    if self.Cleaner then return end
    self.Cleaner = task.spawn(function()
        repeat
            task.wait(CLEAN_SECONDS)
            self:Clean()
        until #self.Windows == 0
        self.Cleaner = nil
    end)
end

function Window:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:StopMacro()
    self.Recording = nil
    self:_disconnect()
    pcall(task.cancel, self.ClockThread)
    local index = table.find(Library.Windows, self)
    if index then table.remove(Library.Windows, index) end
    nameIcons()
    self:_closeMenu()
    local gui = self.Gui
    local from = self.Zoom.Scale
    local closing = newSpring(1, 0.2, 1, function(value)
        self.Zoom.Scale = from * math.max(value, 0.01)
        self.ShellZoom.Scale = math.max(value, 0.01)
    end)
    closing:To(0, nil, nil, function() gui:Destroy() end)
    fire(self.OnDestroy)
end

return Library
