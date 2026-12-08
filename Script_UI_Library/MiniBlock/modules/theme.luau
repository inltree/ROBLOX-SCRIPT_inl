--[[ theme.lua · YC-style themes, appearance config and safe persistence ]]

return function(MiniBlock)
    local HttpService = game:GetService("HttpService")
    local function clone(source)
        local result = {}
        for key, value in pairs(source) do
            result[key] = type(value) == "table" and clone(value) or value
        end
        return result
    end

    local function defaultConfigPath()
        local placeId = tostring(game.PlaceId or "unknown")
        local gameName = tostring(game.Name or "Game"):gsub("[^%w_%-]", "_"):sub(1, 40)
        if gameName == "" then
            gameName = "Game"
        end
        return "MiniBlock/config/" .. gameName .. "_" .. placeId .. ".json"
    end

    local defaults = {
        SettingsVersion = 5,
        ConfigPath = defaultConfigPath(),
        MenuPositions = {},
        StatusOffset = {},
        CustomThemes = {},
        Theme = "Midnight",
        Language = "en",
        LanguageAuto = true,
        CapsuleTextColor = "",
        CapsuleValueColor = "",
        AutoCopyErrors = true,
        NotificationPosition = "top-right",
        NotificationWidth = 260,
        NotificationHeight = 64,
        NotificationX = 0,
        NotificationY = 0,
        MarqueeSpeed = 28,
        UIScale = 1,
        WindowWidth = 196,
        WindowMaxHeight = 360,
        ItemHeight = 34,
        CornerRadius = 10,
        ControlRadius = 6,
        WindowPadding = 8,
        ItemSpacing = 6,
        TextSize = 12,
        HeaderHeight = 36,
        ShortcutColumns = 2,
        ShortcutWidth = 280,
        ShortcutMaxHeight = 300,
        ShortcutPosition = {},
        ShortcutCollapsed = false,
        ReducedMotion = false,
        HoverEffects = true,
        UseStroke = true,
        StrokeThickness = 1.4,
        Opacity = 0.08,
        ShowStatus = true,
        ShowNotifications = true,
        StatusPosition = "top-left",
        NotificationDuration = 3,
        ToggleShowTime = true,
        ToggleShowUptime = true,
        ToggleShowErrors = true,
        ToggleShowJob = false,
        ToggleShowPlace = false,
        ToggleShowPlayers = false,
        ToggleShowPlayer = false,
        ToggleShowPing = false,
        ToggleShowHealth = false,
        ToggleShowPosition = false,
        ToggleShowAccount = false,
        ToggleShowUserId = false,
        ToggleShowMember = false,
        ToggleShowMapName = false,
        ToggleShowMaxPlayers = false,
        ToggleShowJoined = false,
        ToggleShowLeft = false,
        ToggleShowFriends = false,
        ToggleShowFPS = false,
        ToggleShowMemory = false,
        ToggleShowPlatform = false,
        ToggleShowExecutor = false,
        ToggleShowTeam = false,
        ToggleShowResolution = false,
        ToggleShowUsername = false,
        ToggleShowLocale = false,
        ToggleShowInput = false,
        ToggleShowGenre = false,
        ToggleShowServerTime = false,
        ToggleShowQuality = false,
        ToggleShowCreator = false,
        ToggleShowPlaceVersion = false,
        ToggleShowDevice = false,
        ToggleShowGameId = false,
        ToggleFieldOrder = {},
        ToggleTemplate = "",
        ToggleExtra = "",
        ToggleOffsetX = 0,
        ToggleOffsetY = 0,
        GuiParent = "core",
        RichText = true,
        BrandName = "MiniBlock",
        CapsuleFormat = "{brand} · {state}",
        SettingsTitle = "",
    }

    local themes = {
        Midnight = {
            Name = "深夜蓝",
            accent = Color3.fromRGB(125, 190, 255),
            accentWarm = Color3.fromRGB(189, 130, 255),
            bg = Color3.fromRGB(19, 24, 36),
            bgSoft = Color3.fromRGB(38, 46, 64),
            panel = Color3.fromRGB(26, 33, 49),
            stroke = Color3.fromRGB(103, 127, 169),
            text = Color3.fromRGB(246, 249, 255),
            subtext = Color3.fromRGB(171, 185, 210),
            danger = Color3.fromRGB(245, 111, 124),
        },
        Ocean = {
            Name = "深海蓝",
            accent = Color3.fromRGB(52, 211, 196),
            accentWarm = Color3.fromRGB(67, 153, 255),
            bg = Color3.fromRGB(13, 29, 39),
            bgSoft = Color3.fromRGB(26, 57, 69),
            panel = Color3.fromRGB(18, 43, 55),
            stroke = Color3.fromRGB(64, 137, 153),
            text = Color3.fromRGB(235, 255, 253),
            subtext = Color3.fromRGB(157, 200, 202),
            danger = Color3.fromRGB(255, 125, 129),
        },
        Rose = {
            Name = "暗玫瑰",
            accent = Color3.fromRGB(255, 113, 170),
            accentWarm = Color3.fromRGB(255, 174, 113),
            bg = Color3.fromRGB(38, 21, 34),
            bgSoft = Color3.fromRGB(71, 34, 56),
            panel = Color3.fromRGB(52, 27, 46),
            stroke = Color3.fromRGB(160, 83, 125),
            text = Color3.fromRGB(255, 241, 248),
            subtext = Color3.fromRGB(211, 162, 188),
            danger = Color3.fromRGB(255, 117, 117),
        },
        Graphite = {
            Name = "石墨灰",
            accent = Color3.fromRGB(210, 220, 232),
            accentWarm = Color3.fromRGB(133, 181, 255),
            bg = Color3.fromRGB(27, 29, 33),
            bgSoft = Color3.fromRGB(52, 56, 63),
            panel = Color3.fromRGB(37, 40, 46),
            stroke = Color3.fromRGB(111, 120, 133),
            text = Color3.fromRGB(248, 249, 251),
            subtext = Color3.fromRGB(179, 185, 195),
            danger = Color3.fromRGB(246, 116, 116),
        },
    }

    MiniBlock.Themes = themes
    MiniBlock.Config = clone(defaults)
    MiniBlock._themeObjects = setmetatable({}, { __mode = "k" })

    -- One schema is shared by persisted settings and runtime appearance changes.
    local numeric = {
        UIScale = { 0.65, 1.5 },
        WindowWidth = { 120, 280 },
        WindowMaxHeight = { 180, 640 },
        ItemHeight = { 24, 48 },
        StrokeThickness = { 0, 3 },
        Opacity = { 0, 0.6 },
        NotificationDuration = { 0.5, 60 },
        NotificationWidth = { 120, 640 },
        NotificationHeight = { 52, 320 },
        MarqueeSpeed = { 10, 80 },
        CornerRadius = { 0, 24 },
        ControlRadius = { 0, 20 },
        WindowPadding = { 4, 16 },
        ItemSpacing = { 2, 14 },
        TextSize = { 10, 18 },
        HeaderHeight = { 28, 56 },
        ShortcutColumns = { 1, 4, integer = true },
        ShortcutWidth = { 160, 560 },
        ShortcutMaxHeight = { 100, 640 },
    }
    local positions = {
        ["top-left"] = true,
        ["top-right"] = true,
        ["bottom-left"] = true,
        ["bottom-right"] = true,
        ["center"] = true,
        ["top-center"] = true,
        ["bottom-center"] = true,
        ["custom"] = true,
    }

    local function validNumber(value, minimum, maximum, integer)
        value = tonumber(value)
        if not value or value ~= value or value == math.huge or value == -math.huge then
            return nil
        end
        if minimum then
            value = math.max(minimum, value)
        end
        if maximum then
            value = math.min(maximum, value)
        end
        if integer then
            value = math.floor(value)
        end
        return value
    end

    local function safeRead(path)
        if type(readfile) ~= "function" then
            return nil
        end
        local ok, value = pcall(readfile, path)
        return ok and type(value) == "string" and value or nil
    end

    local function ensureFolder(path)
        if type(makefolder) ~= "function" then
            return
        end
        local current = ""
        for segment in tostring(path):gmatch("[^/]+") do
            current = current == "" and segment or current .. "/" .. segment
            pcall(makefolder, current)
        end
    end

    local function refreshDerivedTheme()
        local selected = themes[MiniBlock.Config.Theme] or themes.Midnight
        local theme = clone(selected)
        theme.font = Enum.Font.GothamBold
        theme.fontSoft = Enum.Font.GothamMedium
        theme.corner = MiniBlock.Config.CornerRadius
        theme.controlRadius = MiniBlock.Config.ControlRadius
        theme.windowPadding = MiniBlock.Config.WindowPadding
        theme.itemSpacing = MiniBlock.Config.ItemSpacing
        theme.textSize = MiniBlock.Config.TextSize
        theme.headerHeight = MiniBlock.Config.HeaderHeight
        theme.menuWidth = MiniBlock.Config.WindowWidth
        theme.maxHeight = MiniBlock.Config.WindowMaxHeight
        theme.rowHeight = MiniBlock.Config.ItemHeight
        theme.glideIn = 0.18
        theme.panelTransparency = math.clamp(MiniBlock.Config.Opacity, 0, 0.75)
        theme.strokeTransparency = MiniBlock.Config.UseStroke and 0.2 or 1
        theme.strokeThickness = MiniBlock.Config.StrokeThickness
        theme.uiScale = MiniBlock.Config.UIScale
        MiniBlock.Theme = theme
    end

    local function applyObject(object, role)
        if not object or not object.Parent then
            return
        end
        local theme = MiniBlock.Theme
        if role == "bg" then
            object.BackgroundColor3 = theme.bg
            object.BackgroundTransparency = theme.panelTransparency
            if object:IsA("GuiObject") and object.BorderSizePixel > 0 then
                object.BorderColor3 = theme.stroke
            end
        elseif role == "bgSoft" then
            object.BackgroundColor3 = theme.bgSoft
        elseif role == "panel" then
            object.BackgroundColor3 = theme.panel
            object.BackgroundTransparency = theme.panelTransparency
        elseif role == "cornerWindow" then
            object.CornerRadius = UDim.new(0, MiniBlock.Config.CornerRadius)
        elseif role == "cornerControl" then
            object.CornerRadius = UDim.new(0, MiniBlock.Config.ControlRadius)
        elseif role == "textSize" then
            object.TextSize = MiniBlock.Config.TextSize
        elseif role == "smallTextSize" then
            object.TextSize = math.max(10, MiniBlock.Config.TextSize - 1)
        elseif role == "headerTextSize" then
            object.TextSize = MiniBlock.Config.TextSize + 1
        elseif role == "accent" then
            object.BackgroundColor3 = theme.accent
        elseif role == "accentText" then
            object.TextColor3 = theme.accent
        elseif role == "icon" then
            object.ImageColor3 = theme.text
        elseif role == "text" then
            object.TextColor3 = theme.text
        elseif role == "subtext" then
            object.TextColor3 = theme.subtext
        elseif role == "stroke" then
            object.Color = theme.stroke
            object.Thickness = theme.strokeThickness
            object.Transparency = theme.strokeTransparency
        elseif role == "scroll" then
            object.ScrollBarImageColor3 = theme.accent
        elseif role == "gradient" then
            object.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.accentWarm),
                ColorSequenceKeypoint.new(1, theme.accent),
            })
        end
    end

    function MiniBlock:RegisterThemeObject(object, role)
        if not object then
            return object
        end
        self._themeObjects[object] = self._themeObjects[object] or {}
        self._themeObjects[object][role] = true
        self:Run("theme." .. tostring(role), applyObject, object, role)
        return object
    end

    function MiniBlock:ApplyTheme()
        refreshDerivedTheme()
        self:_RefreshLanguage()
        for object, roles in pairs(self._themeObjects) do
            if object and object.Parent then
                for role in pairs(roles) do
                    self:Run("theme." .. tostring(role), applyObject, object, role)
                end
            else
                self._themeObjects[object] = nil
            end
        end
        if self._RefreshMenus then
            self:Run("layout.menus", self._RefreshMenus, self)
        end
        if self._dialog and type(self._dialog.Refresh) == "function" then
            self:Run("layout.dialog", self._dialog.Refresh, self._dialog)
        end
        if self._RefreshStatus then
            self:Run("layout.status", self._RefreshStatus, self)
        end
        if self._RefreshNotifications then
            self:Run("layout.notifications", self._RefreshNotifications, self)
        end
        if self._RefreshDetails then
            self:Run("layout.details", self._RefreshDetails, self)
        end
        if self._toggleBar and self._toggleBar.Parent then
            self._toggleBar.BackgroundColor3 = self.Theme.bg
            self._toggleBar.BackgroundTransparency = self.Theme.panelTransparency
        end
        if self._toggleButton and self._toggleButton.Parent then
            self._toggleButton.BackgroundColor3 = self.Theme.accent
            self._toggleButton.TextColor3 = self._visible and self.Theme.text or self.Theme.accent
        end
        if self._toggleStatusLabel and self._toggleStatusLabel.Parent then
            self._toggleStatusLabel.TextColor3 = self.Theme.subtext
            self._toggleStatusLabel.Font = self.Theme.fontSoft
        end
        if self._toggleBar and self.RefreshToggleStatus then
            self:Run("layout.toggle", self.RefreshToggleStatus, self)
        end
        if self._RefreshText then
            self:_RefreshText()
        end
        return self.Theme
    end

    function MiniBlock:RegisterTheme(name, definition)
        if type(name) ~= "string" or name == "" or type(definition) ~= "table" then
            return false
        end
        local base = clone(themes.Midnight)
        local saved = {}
        local colorKeys = {
            accent = true,
            accentWarm = true,
            bg = true,
            bgSoft = true,
            panel = true,
            stroke = true,
            text = true,
            subtext = true,
            danger = true,
        }
        for key, value in pairs(definition) do
            if colorKeys[key] and typeof(value) == "Color3" then
                base[key] = value
                saved[key] = string.format(
                    "%02X%02X%02X",
                    math.floor(value.R * 255 + 0.5),
                    math.floor(value.G * 255 + 0.5),
                    math.floor(value.B * 255 + 0.5)
                )
            elseif type(value) == "string" and colorKeys[key] and value:match("^%x%x%x%x%x%x$") then
                base[key] = Color3.fromRGB(
                    tonumber(value:sub(1, 2), 16),
                    tonumber(value:sub(3, 4), 16),
                    tonumber(value:sub(5, 6), 16)
                )
                saved[key] = value
            end
        end
        themes[name] = base
        local builtIn = name == "Midnight"
            or name == "Ocean"
            or name == "Rose"
            or name == "Graphite"
        if not builtIn then
            self.Config.CustomThemes = self.Config.CustomThemes or {}
            self.Config.CustomThemes[name] = saved
        end
        if name == self.Config.Theme then
            self:ApplyTheme()
        end
        return true
    end

    function MiniBlock:LoadTheme(name, url)
        if type(name) ~= "string" or name == "" or type(url) ~= "string" then
            return false, self:T("MiniBlock-E3005")
        end
        local ok, dataModel = pcall(function()
            return game
        end)
        if not ok or not dataModel then
            return false, self:T("MiniBlock-E3005")
        end
        local okGetter, getter = pcall(function()
            return dataModel.HttpGet
        end)
        if not okGetter or type(getter) ~= "function" then
            return false, self:T("MiniBlock-E3005")
        end
        local okFetch, source = pcall(function()
            return dataModel:HttpGet(url)
        end)
        if not okFetch or type(source) ~= "string" or source == "" then
            return false, self:T("MiniBlock-E3005")
        end
        local okCompile, chunk = pcall(loadstring, source, "@" .. url)
        if not okCompile or type(chunk) ~= "function" then
            return false, self:T("MiniBlock-E3005")
        end
        local okRun, definition = pcall(chunk)
        if not okRun or type(definition) ~= "table" then
            return false, self:T("MiniBlock-E3005")
        end
        if not self:RegisterTheme(name, definition) then
            return false, self:T("MiniBlock-E3005")
        end
        return true
    end

    function MiniBlock:SetTheme(name, persist)
        if type(name) ~= "string" or not themes[name] then
            return false, self:T("MiniBlock-E3004")
        end
        self.Config.Theme = name
        self:ApplyTheme()
        if persist ~= false then
            self:SaveSettings()
        end
        return true, name
    end

    function MiniBlock:SetAppearance(values, persist)
        if type(values) ~= "table" then
            return false, self:T("MiniBlock-E3005")
        end
        local validated = {}
        for key, range in pairs(numeric) do
            if values[key] ~= nil then
                local value = validNumber(values[key], range[1], range[2], range.integer)
                if value == nil then
                    return false, self:T("MiniBlock-E3005")
                end
                validated[key] = value
            end
        end
        for key, value in pairs(validated) do
            self.Config[key] = value
        end
        for _, key in ipairs({ "ReducedMotion", "HoverEffects", "ShortcutCollapsed" }) do
            if values[key] ~= nil then
                self.Config[key] = values[key] == true
            end
        end
        if values.AutoCopyErrors ~= nil then
            self.Config.AutoCopyErrors = values.AutoCopyErrors ~= false
        end
        if
            type(values.NotificationPosition) == "string"
            and positions[values.NotificationPosition]
        then
            self.Config.NotificationPosition = values.NotificationPosition
        end
        if values.UseStroke ~= nil then
            self.Config.UseStroke = values.UseStroke == true
        end
        if values.ShowStatus ~= nil then
            self.Config.ShowStatus = values.ShowStatus ~= false
        end
        if values.ShowNotifications ~= nil then
            self.Config.ShowNotifications = values.ShowNotifications ~= false
        end
        if
            type(values.StatusPosition) == "string"
            and ({
                ["top-left"] = true,
                ["top-right"] = true,
                ["bottom-left"] = true,
                ["bottom-right"] = true,
            })[values.StatusPosition]
        then
            self.Config.StatusPosition = values.StatusPosition
        end
        self:ApplyTheme()
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    local presets = {
        Soft = {
            CornerRadius = 10,
            ControlRadius = 6,
            ItemHeight = 34,
            WindowPadding = 8,
            ItemSpacing = 6,
            TextSize = 12,
            HeaderHeight = 36,
        },
        Compact = {
            CornerRadius = 6,
            ControlRadius = 4,
            ItemHeight = 28,
            WindowPadding = 6,
            ItemSpacing = 4,
            TextSize = 11,
            HeaderHeight = 30,
        },
        Square = {
            CornerRadius = 0,
            ControlRadius = 0,
            ItemHeight = 34,
            WindowPadding = 8,
            ItemSpacing = 6,
            TextSize = 12,
            HeaderHeight = 36,
        },
    }

    function MiniBlock:SetStylePreset(name, persist)
        local preset = type(name) == "string" and presets[name] or nil
        if not preset then
            return false, self:T("MiniBlock-E3005")
        end
        return self:SetAppearance(preset, persist)
    end

    function MiniBlock:SetConfigPath(path, persist)
        if type(path) ~= "string" or path == "" or path:find("..", 1, true) then
            return false
        end
        self.Config.ConfigPath = path
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:UseConfig(name, options)
        options = type(options) == "table" and options or {}
        local path
        if type(name) == "string" then
            if name:match("^[%w_%-]+$") then
                path = "MiniBlock/config/" .. name .. ".json"
            elseif
                name:match("^[%w_%-/]+%.json$")
                and name:find("/", 1, true)
                and not name:find("..", 1, true)
            then
                path = name
            end
        end
        if not path then
            return false, self:T("MiniBlock-E3005")
        end
        self.Config.ConfigPath = path
        if options.Fresh == true then
            self:ResetSettings(false)
            self.Config.ConfigPath = path
        end
        if options.Load ~= false then
            self:LoadSettings()
        end
        if options.Save == true then
            self:SaveSettings()
        end
        return true, self.Config.ConfigPath
    end

    function MiniBlock:SaveProfile(name)
        local previous = self.Config.ConfigPath
        local ok, path = self:UseConfig(name, { Load = false, Save = false })
        if not ok then
            return false, path
        end
        local saved, saveError = self:SaveSettings()
        self.Config.ConfigPath = previous
        return saved, saveError
    end

    function MiniBlock:LoadProfile(name)
        return self:UseConfig(name, { Load = true, Save = false })
    end

    function MiniBlock:SaveJSON(path, data)
        if type(path) ~= "string" or not path:match("%.json$") or path:find("..", 1, true) then
            return false, "invalid json path"
        end
        if type(data) ~= "table" or type(writefile) ~= "function" then
            return false, "invalid data or writefile"
        end
        local encoded
        local ok, result = pcall(HttpService.JSONEncode, HttpService, data)
        if ok then
            encoded = result
        end
        if type(encoded) ~= "string" then
            return false, "encode failed"
        end
        local parent = path:match("^(.*)/[^/]+$")
        if parent then
            ensureFolder(parent)
        end
        local wrote, writeError = pcall(writefile, path, encoded)
        return wrote == true, writeError
    end

    function MiniBlock:LoadJSON(path)
        if type(path) ~= "string" or not path:match("%.json$") or path:find("..", 1, true) then
            return nil, "invalid json path"
        end
        local raw = safeRead(path)
        if not raw then
            return nil, "read failed"
        end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if not ok or type(decoded) ~= "table" then
            return nil, "decode failed"
        end
        return decoded
    end

    function MiniBlock:LoadSettings()
        local raw = safeRead(self.Config.ConfigPath)
        if raw then
            local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
            local savedVersion = ok
                    and type(decoded) == "table"
                    and validNumber(decoded.SettingsVersion or 1)
                or nil
            if
                ok
                and type(decoded) == "table"
                and savedVersion
                and savedVersion <= defaults.SettingsVersion
            then
                for key, defaultValue in pairs(defaults) do
                    if decoded[key] ~= nil and type(decoded[key]) == type(defaultValue) then
                        self.Config[key] = decoded[key]
                    end
                end
                -- Versions 1–3 forced zero and never offered a working radius setting.
                if savedVersion <= 3 and decoded.CornerRadius == 0 then
                    self.Config.CornerRadius = defaults.CornerRadius
                end
                -- 3.10 allowed dragging the top capsule; it is fixed again in 3.10.1.
                if savedVersion <= 4 then
                    self.Config.ToggleOffsetX = 0
                    self.Config.ToggleOffsetY = 0
                end
            else
                self:ReportError(
                    "MiniBlock-E3001",
                    "settings.load",
                    "Invalid JSON or unsupported SettingsVersion",
                    { Popup = false }
                )
            end
        end
        for key, range in pairs(numeric) do
            self.Config[key] = validNumber(self.Config[key], range[1], range[2], range.integer)
                or defaults[key]
        end
        for name, saved in pairs(self.Config.CustomThemes or {}) do
            if type(name) == "string" and type(saved) == "table" then
                self:RegisterTheme(name, saved)
            end
        end
        if not themes[self.Config.Theme] then
            self.Config.Theme = defaults.Theme
        end
        local language = tostring(self.Config.Language or "en"):lower():gsub("_", "-")
        if language == "zh" or language == "zh-hans" then
            language = "zh-cn"
        elseif language == "zh-hant" or language == "zh-hk" or language == "zh-mo" then
            language = "zh-tw"
        end
        if not (self.Languages and self.Languages[language]) then
            language = "en"
        end
        self.Config.Language = language
        if self.Config.LanguageAuto ~= false then
            local detected = self:DetectLanguage()
            if detected then
                self.Config.Language = detected
            end
        end
        self.Config.GuiParent = self.Config.GuiParent == "player" and "player" or "core"
        if type(self.Config.BrandName) ~= "string" or self.Config.BrandName == "" then
            self.Config.BrandName = defaults.BrandName
        end
        if type(self.Config.CapsuleFormat) ~= "string" then
            self.Config.CapsuleFormat = defaults.CapsuleFormat
        end
        if type(self.Config.SettingsTitle) ~= "string" then
            self.Config.SettingsTitle = defaults.SettingsTitle
        end
        self.Config.SettingsVersion = defaults.SettingsVersion
        if not positions[self.Config.NotificationPosition] then
            self.Config.NotificationPosition = defaults.NotificationPosition
        end
        self.Config.NotificationX =
            math.clamp(tonumber(self.Config.NotificationX) or defaults.NotificationX, -10000, 10000)
        self.Config.NotificationY =
            math.clamp(tonumber(self.Config.NotificationY) or defaults.NotificationY, -10000, 10000)
        if not positions[self.Config.StatusPosition] then
            self.Config.StatusPosition = defaults.StatusPosition
        end
        self:ApplyTheme()
        return self.Config
    end

    function MiniBlock:SaveSettings()
        if type(writefile) ~= "function" then
            local record =
                self:ReportError("MiniBlock-E1001", "settings.save", "writefile is unavailable")
            return false, record and record.text or self:T("MiniBlock-E1001")
        end
        local payload = {}
        for key, value in pairs(self.Config) do
            if key ~= "UIVisible" then
                payload[key] = value
            end
        end
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
        if not okEncode then
            local record = self:ReportError("MiniBlock-E3002", "settings.save", encoded)
            return false, record and record.text or self:T("MiniBlock-E3002")
        end
        local parent = self.Config.ConfigPath:match("^(.*)/[^/]+$")
        if parent then
            ensureFolder(parent)
        end
        local okWrite, writeError = pcall(writefile, self.Config.ConfigPath, encoded)
        if not okWrite then
            local record = self:ReportError("MiniBlock-E3003", "settings.save", writeError)
            return false, record and record.text or self:T("MiniBlock-E3003")
        end
        return true
    end

    function MiniBlock:ResetSettings(persist)
        local path = self.Config.ConfigPath
        self.Config = clone(defaults)
        self.Config.ConfigPath = path
        self:ApplyTheme()
        if persist ~= false then
            self:SaveSettings()
        end
        return self.Config
    end

    refreshDerivedTheme()
    MiniBlock:LoadSettings()
end
