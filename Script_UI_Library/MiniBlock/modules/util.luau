--[[ util.lua · shared utilities, theme bindings and resource lifecycle ]]

return function(MiniBlock)
    local TweenService = game:GetService("TweenService")
    local UserInput = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local activeTweens = setmetatable({}, { __mode = "k" })
    local feedbackBindings = setmetatable({}, { __mode = "k" })
    local Utilities = {}

    -- UI icons resolve to Footagesus/Icons image assets. Only explicitly
    -- registered custom glyphs are local; no built-in emoji/Unicode fallback.
    local customIcons = {}
    -- Frequently used assets from Footagesus/Icons (same IDs WindUI uses),
    -- so common icons work instantly and offline without fetching a pack.
    local COMMON_ICON_ASSETS = {
        home = "rbxassetid://98755624629571",
        settings = "rbxassetid://80758916183665",
        globe = "rbxassetid://114238209622913",
        moon = "rbxassetid://83380517901735",
        sparkles = "rbxassetid://138635884129147",
        grid = "rbxassetid://111491139579443",
        eye = "rbxassetid://100033680381365",
        sliders = "rbxassetid://122721161727239",
        toggle = "rbxassetid://85887872573050",
        palette = "rbxassetid://86350350950064",
        activity = "rbxassetid://94212016861936",
        zap = "rbxassetid://130551565616516",
        check = "rbxassetid://93898873302694",
        list = "rbxassetid://113179976918783",
        edit = "rbxassetid://137986121120732",
        folder = "rbxassetid://80846616596607",
        bell = "rbxassetid://97392696311902",
        star = "rbxassetid://136141469398409",
        trash = "rbxassetid://106723740584310",
        refresh = "rbxassetid://138133190015277",
        file = "rbxassetid://74748492079329",
        ["eye-off"] = "rbxassetid://135928786788378",
        bug = "rbxassetid://83626408925438",
        play = "rbxassetid://135609604299893",
        pause = "rbxassetid://74873705394436",
        shield = "rbxassetid://110987169760162",
        map = "rbxassetid://95107167260947",
        ["arrow-right"] = "rbxassetid://113692007244654",
        ["chevron-right"] = "rbxassetid://92473583511724",
        rocket = "rbxassetid://87412317685854",
        logout = "rbxassetid://84895399304975",
        save = "rbxassetid://126116963775616",
        copy = "rbxassetid://78979572434545",
        x = "rbxassetid://110786993356448",
        database = "rbxassetid://126791525623846",
        user = "rbxassetid://81589895647169",
        clock = "rbxassetid://121808839832144",
        warning = "rbxassetid://125920361880643",
        info = "rbxassetid://124560466474914",
        link = "rbxassetid://131607023382430",
        code = "rbxassetid://107380207681249",
        volume = "rbxassetid://103236289817396",
        wifi = "rbxassetid://104669375183960",
        server = "rbxassetid://92188766517878",
        calendar = "rbxassetid://114792700814035",
        camera = "rbxassetid://79950339943067",
        image = "rbxassetid://112751259236831",
        music = "rbxassetid://113343203848535",
        gamepad = "rbxassetid://121607283959010",
        wrench = "rbxassetid://112148279212860",
        plus = "rbxassetid://111774323017047",
        minus = "rbxassetid://118026365011536",
        search = "rbxassetid://121018724060431",
        heart = "rbxassetid://116559368303288",
        lock = "rbxassetid://134724289526879",
        unlock = "rbxassetid://93597915325122",
        download = "rbxassetid://134814648082393",
        upload = "rbxassetid://138212042425501",
        filter = "rbxassetid://108829540827529",
        sort = "rbxassetid://81019887641527",
        power = "rbxassetid://96479131758775",
        flag = "rbxassetid://78183383236196",
        key = "rbxassetid://96510194465420",
        tag = "rbxassetid://129104970103940",
        terminal = "rbxassetid://106783148545356",
        sun = "rbxassetid://110150589884127",
        bookmark = "rbxassetid://121093149326239",
        ["rotate-ccw"] = "rbxassetid://110116685948665",
        move = "rbxassetid://116138709011735",
    }

    -- Same icon packs WindUI loads from Footagesus/Icons. Each pack is a Lua
    -- table of name -> rbxassetid (or a spritesheet record).
    local ICON_PACK_URLS = {
        lucide = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
        geist = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/geist/dist/Icons.lua",
        craft = "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/craft/dist/Icons.lua",
    }
    local iconPacks, iconPackRequests = {}, {}

    local function httpGet()
        local ok, dataModel = pcall(function()
            return game
        end)
        if not ok or not dataModel then
            return nil
        end
        local okGetter, getter = pcall(function()
            return dataModel.HttpGet
        end)
        if not okGetter or type(getter) ~= "function" then
            return nil
        end
        return function(url)
            return dataModel:HttpGet(url)
        end
    end

    local function ensureIconPack(name)
        if iconPacks[name] ~= nil then
            return iconPacks[name]
        end
        if iconPackRequests[name] then
            return nil
        end
        local url = ICON_PACK_URLS[name]
        local get = httpGet()
        if not url or not get or type(loadstring) ~= "function" then
            return nil
        end
        iconPackRequests[name] = true
        local ok, source = pcall(get, url)
        if not ok or type(source) ~= "string" or source == "" then
            iconPackRequests[name] = nil
            return nil
        end
        local okCompile, chunk = pcall(loadstring, source, "@Icons/" .. name)
        if not okCompile or type(chunk) ~= "function" then
            iconPackRequests[name] = nil
            return nil
        end
        local okRun, pack = pcall(chunk)
        if not okRun or type(pack) ~= "table" then
            iconPackRequests[name] = nil
            return nil
        end
        iconPacks[name] = pack
        return pack
    end

    local function splitIcon(spec)
        local prefix, name = spec:match("^([%w_]+):(.+)$")
        if prefix then
            return prefix:lower(), name
        end
        return nil, spec
    end

    -- Returns { image = "rbxassetid://...", rectSize = Vector2, rectPosition = Vector2 }
    -- or { glyph = "..." } for custom/text icons.
    function Utilities.ResolveIcon(spec)
        if type(spec) ~= "string" or spec == "" then
            return nil
        end
        local prefix, name = splitIcon(spec)
        local custom = customIcons[name] or customIcons[name:lower()]
        if custom then
            return { glyph = custom }
        end
        local common = COMMON_ICON_ASSETS[name:lower()]
        if common then
            return { image = common }
        end
        local packName = prefix or "lucide"
        if ICON_PACK_URLS[packName] then
            local pack = ensureIconPack(packName)
            local entry = pack and (pack[name] or pack[name:lower()])
            if type(entry) == "number" then
                return { image = "rbxassetid://" .. tostring(entry) }
            end
            if type(entry) == "string" and entry:find("rbxassetid://", 1, true) then
                return { image = entry }
            end
            if type(entry) == "table" and entry.Image then
                local image = entry.Image
                if type(image) == "number" then
                    image = "rbxassetid://" .. tostring(image)
                end
                return {
                    image = tostring(image),
                    rectSize = entry.ImageRectSize,
                    rectPosition = entry.ImageRectPosition,
                }
            end
        end
        local glyph = Utilities.GetIcon and Utilities.GetIcon(spec) or nil
        if glyph then
            return { glyph = glyph }
        end
        return nil
    end

    -- Use an image icon when the pack resolves; otherwise fall back to a text
    -- prefix so custom RegisterIcon glyphs and offline mode still work.
    function Utilities.IconPrefix(spec, text)
        local icon = Utilities.ResolveIcon(spec)
        if icon and icon.image then
            return tostring(text or "")
        end
        return Utilities.IconText(spec, text)
    end

    function Utilities.CreateIcon(parent, spec, size, color)
        local icon = Utilities.ResolveIcon(spec)
        if not parent or not icon or not icon.image then
            return nil
        end
        size = math.max(10, tonumber(size) or 14)
        local image = Utilities.create("ImageLabel", {
            Name = "Icon",
            Size = UDim2.fromOffset(size, size),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = icon.image,
            ImageColor3 = color or MiniBlock.Theme.text,
            Parent = parent,
        })
        if icon.rectSize then
            image.ImageRectSize = icon.rectSize
        end
        if icon.rectPosition then
            image.ImageRectOffset = icon.rectPosition
        end
        Utilities.theme(image, "icon")
        return image
    end

    function Utilities.SetIconImage(image, spec)
        if not image then
            return false
        end
        local icon = Utilities.ResolveIcon(spec)
        if not icon or not icon.image then
            return false
        end
        image.Image = icon.image
        if icon.rectSize then
            image.ImageRectSize = icon.rectSize
        end
        if icon.rectPosition then
            image.ImageRectOffset = icon.rectPosition
        end
        return true
    end

    function Utilities.RegisterIcon(name, glyph)
        if type(name) ~= "string" or name == "" then
            return false
        end
        glyph = type(glyph) == "string" and glyph or nil
        if not glyph or glyph == "" then
            return false
        end
        customIcons[name] = glyph
        local suffix = name:match("^[%w_]+:(.+)$")
        if suffix then
            customIcons[suffix] = glyph
        end
        return true
    end

    function Utilities.GetIcon(name)
        if type(name) ~= "string" or name == "" then
            return nil
        end
        local suffix = name:match("^[%w_]+:(.+)$")
        return customIcons[name] or (suffix and customIcons[suffix]) or nil
    end

    function Utilities.IconText(name, text)
        text = tostring(text or "")
        if type(name) ~= "string" or name == "" then
            return text
        end
        local glyph = Utilities.GetIcon(name)
        if not glyph then
            -- A short literal that is not a plain word is already a glyph.
            if #name <= 4 and not name:match("^[%a][%w_-]*$") then
                glyph = name
            end
        end
        if not glyph then
            return text
        end
        return glyph .. " " .. text
    end

    local function report(label, err, code)
        if MiniBlock.ReportError then
            MiniBlock:ReportError(code or "MiniBlock-E2002", label, err)
        end
    end

    function Utilities.create(className, properties, parent)
        local object = Instance.new(className)
        for property, value in pairs(properties or {}) do
            local ok, err = pcall(function()
                object[property] = value
            end)
            if not ok then
                report(className .. "." .. tostring(property), err, "MiniBlock-E2001")
            end
        end
        if parent then
            object.Parent = parent
        end
        return object
    end

    function Utilities.theme(object, role)
        if MiniBlock.RegisterThemeObject then
            MiniBlock:RegisterThemeObject(object, role)
        end
        return object
    end

    function Utilities.Scope()
        MiniBlock._scopes = MiniBlock._scopes or {}
        local scope =
            { connections = {}, tweens = {}, tasks = {}, cleanups = {}, destroyed = false }
        MiniBlock._scopes[scope] = true

        function scope:Connect(signal, callback)
            if self.destroyed or not signal or type(callback) ~= "function" then
                return nil
            end
            local connection
            local ok, err = pcall(function()
                connection = signal:Connect(function(...)
                    if not self.destroyed then
                        local called, callError = MiniBlock:Capture(callback, ...)
                        if not called then
                            report("event.callback", callError)
                        end
                    end
                end)
            end)
            if not ok then
                report("event.connect", err, "MiniBlock-E2003")
                return nil
            end
            if connection then
                self.connections[connection] = true
            end
            return connection
        end

        function scope:Delay(seconds, callback)
            if self.destroyed or type(callback) ~= "function" then
                return nil
            end
            local thread
            thread = task.delay(math.max(0, tonumber(seconds) or 0), function()
                if thread then
                    self.tasks[thread] = nil
                end
                if not self.destroyed then
                    local ok, err = MiniBlock:Capture(callback)
                    if not ok then
                        report("task.delay", err, "MiniBlock-E2004")
                    end
                end
            end)
            if thread then
                self.tasks[thread] = true
            end
            return thread
        end

        function scope:AddCleanup(callback)
            if type(callback) ~= "function" then
                return
            end
            if self.destroyed then
                MiniBlock:Capture(callback)
            else
                table.insert(self.cleanups, callback)
            end
        end

        function scope:Destroy()
            if self.destroyed then
                return
            end
            self.destroyed = true
            for connection in pairs(self.connections) do
                pcall(function()
                    connection:Disconnect()
                end)
            end
            table.clear(self.connections)
            for thread in pairs(self.tasks) do
                if type(task.cancel) == "function" then
                    pcall(task.cancel, thread)
                end
            end
            table.clear(self.tasks)
            for animation, object in pairs(self.tweens) do
                if activeTweens[object] == animation then
                    activeTweens[object] = nil
                end
                pcall(function()
                    animation:Cancel()
                end)
            end
            table.clear(self.tweens)
            for index = #self.cleanups, 1, -1 do
                pcall(self.cleanups[index])
                self.cleanups[index] = nil
            end
            if MiniBlock._scopes then
                MiniBlock._scopes[self] = nil
            end
        end
        return scope
    end

    function Utilities.tween(scope, object, duration, properties, style, direction)
        if not object or not object.Parent or (scope and scope.destroyed) then
            return nil
        end
        local previous = activeTweens[object]
        if previous then
            pcall(function()
                previous:Cancel()
            end)
        end
        activeTweens[object] = nil
        if MiniBlock.Config and MiniBlock.Config.ReducedMotion then
            for property, value in pairs(properties or {}) do
                object[property] = value
            end
            return nil
        end
        local animation = TweenService:Create(
            object,
            TweenInfo.new(
                duration or 0.18,
                style or Enum.EasingStyle.Quad,
                direction or Enum.EasingDirection.Out
            ),
            properties
        )
        activeTweens[object] = animation
        if scope then
            scope.tweens[animation] = object
        end
        local completedConnection
        completedConnection = animation.Completed:Connect(function()
            if activeTweens[object] == animation then
                activeTweens[object] = nil
            end
            if scope then
                scope.tweens[animation] = nil
                scope.connections[completedConnection] = nil
            end
            pcall(function()
                completedConnection:Disconnect()
            end)
        end)
        if scope then
            scope.connections[completedConnection] = true
        end
        animation:Play()
        return animation
    end

    function Utilities.call(label, callback, ...)
        return MiniBlock:Run(label, callback, ...)
    end

    function Utilities.round(parent, radius)
        if not parent then
            return nil
        end
        local corner = parent:FindFirstChildOfClass("UICorner")
            or Utilities.create("UICorner", {}, parent)
        local roles = MiniBlock._themeObjects and MiniBlock._themeObjects[corner]
        if roles then
            roles.cornerWindow, roles.cornerControl = nil, nil
        end
        if radius == nil or radius == "window" then
            Utilities.theme(corner, "cornerWindow")
        elseif radius == "control" then
            Utilities.theme(corner, "cornerControl")
        else
            local value = tonumber(radius)
            if not value or value ~= value or value == math.huge or value == -math.huge then
                value = 0
            end
            corner.CornerRadius = UDim.new(0, math.clamp(value, 0, 24))
        end
        return corner
    end

    function Utilities.outline(parent, color, thickness, transparency)
        if not parent then
            return nil
        end
        local stroke = parent:FindFirstChildOfClass("UIStroke")
            or Utilities.create("UIStroke", {}, parent)
        stroke.Color = color or MiniBlock.Theme.stroke
        stroke.Thickness = thickness or MiniBlock.Theme.strokeThickness or 1.5
        stroke.Transparency = transparency == nil and (MiniBlock.Theme.strokeTransparency or 0.2)
            or transparency
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return Utilities.theme(stroke, "stroke")
    end

    function Utilities.surface(object, kind)
        if not object then
            return nil
        end
        object.BorderSizePixel = 0
        Utilities.round(object, kind == "control" and "control" or "window")
        -- Reuse the native border components so layout refreshes remain idempotent.
        local stroke = object:FindFirstChildOfClass("UIStroke")
        if not stroke then
            Utilities.outline(object)
        else
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            Utilities.theme(stroke, "stroke")
        end
        return object
    end

    -- A small press response uses the same input signals as normal button handling.
    -- Transparent surfaces fall back to the outline so tapping still looks responsive.

    local RICH_COLORS = {
        red = "FF5555",
        green = "55DD88",
        blue = "5599FF",
        yellow = "FFD866",
        orange = "FFAA55",
        purple = "BB88FF",
        white = "FFFFFF",
        black = "000000",
        gray = "AAAAAA",
        grey = "AAAAAA",
    }

    local function colorHex(value)
        if typeof(value) == "Color3" then
            return string.format(
                "%02X%02X%02X",
                math.floor(value.R * 255 + 0.5),
                math.floor(value.G * 255 + 0.5),
                math.floor(value.B * 255 + 0.5)
            )
        end
        if type(value) == "string" then
            local hex = value:match("^#?(%x%x%x%x%x%x)$")
            if hex then
                return hex:upper()
            end
            return RICH_COLORS[value:lower()]
        end
        return nil
    end

    function Utilities.ColorText(text, color)
        local hex = colorHex(color)
        text = tostring(text or "")
        if not hex then
            return text
        end
        text = text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
        return '<font color="#' .. hex .. '">' .. text .. "</font>"
    end

    -- Lightweight Markdown-like formatting for TextLabels/TextButtons:
    -- **bold**, *italic*, ~~strike~~, __underline__, `code`,
    -- [color=#RRGGBB]text[/color] and # heading lines. Raw HTML is escaped.
    function Utilities.RichText(text, options)
        text = tostring(text or "")
        if MiniBlock.Config and MiniBlock.Config.RichText == false then
            return text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
        end
        options = type(options) == "table" and options or {}
        local accent = colorHex(options.Accent)
            or colorHex(MiniBlock.Theme and MiniBlock.Theme.accent)
            or "FFFFFF"
        text = text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
        local protected = {}
        text = text:gsub("`([^`]*)`", function(code)
            protected[#protected + 1] = '<font color="#' .. accent .. '">' .. code .. "</font>"
            return "\1" .. tostring(#protected) .. "\2"
        end)
        local lines = {}
        for line in (text .. "\n"):gmatch("(.-)\n") do
            local _, content = line:match("^(#+)%s+(.+)$")
            if content then
                line = '<b><font color="#' .. accent .. '">' .. content .. "</font></b>"
            end
            lines[#lines + 1] = line
        end
        text = table.concat(lines, "\n")
        text = text:gsub("%[color=(#?%x%x%x%x%x%x)%](.-)%[/color%]", function(hex, body)
            return '<font color="#' .. hex:gsub("#", ""):upper() .. '">' .. body .. "</font>"
        end)
        text = text:gsub("%[color=(%a+)%](.-)%[/color%]", function(name, body)
            local hex = RICH_COLORS[name:lower()]
            return hex and ('<font color="#' .. hex .. '">' .. body .. "</font>") or body
        end)
        text = text:gsub("{color:(#?%x%x%x%x%x%x)}(.-){/color}", function(hex, body)
            return '<font color="#' .. hex:gsub("#", ""):upper() .. '">' .. body .. "</font>"
        end)
        text = text:gsub("%*%*(.-)%*%*", "<b>%1</b>")
        text = text:gsub("~~(.-)~~", "<s>%1</s>")
        text = text:gsub("__(.-)__", "<u>%1</u>")
        text = text:gsub("%*([^*]+)%*", "<i>%1</i>")
        text = text:gsub("\1(%d+)\2", function(index)
            return protected[tonumber(index)] or ""
        end)
        return text
    end

    function Utilities.PlainText(text)
        text = tostring(text or "")
        text = text:gsub("<[^>]*>", "")
        text = text:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
        return text
    end

    function Utilities.SetText(object, text, options)
        if not object then
            return
        end
        if object.RichText ~= nil then
            object.RichText = true
        end
        object.Text = Utilities.RichText(text, options)
    end

    function Utilities.LastPressPosition()
        return Utilities.lastPressPosition
    end

    function Utilities.feedback(button, scope)
        if not button or feedbackBindings[button] then
            return button
        end
        local owned = scope == nil
        scope = scope or Utilities.Scope()
        feedbackBindings[button] = scope
        local pointer, pressed = nil, false
        local baseline = tonumber(button.BackgroundTransparency) or 0
        local stroke = button:FindFirstChildOfClass("UIStroke")
        local strokeBase = stroke and tonumber(stroke.Transparency)
        local strokeThickness = stroke and tonumber(stroke.Thickness)
        local strokeColor = stroke and stroke.Color
        local painted = false
        local function enabled()
            return MiniBlock.Config.HoverEffects ~= false
        end
        local function instant()
            return scope.destroyed
        end
        local function revert()
            if not button.Parent then
                return
            end
            if instant() then
                button.BackgroundTransparency = baseline
                if stroke and strokeBase then
                    pcall(function()
                        stroke.Transparency = strokeBase
                        stroke.Thickness = strokeThickness
                        stroke.Color = strokeColor
                    end)
                end
                return
            end
            Utilities.tween(scope, button, 0.12, { BackgroundTransparency = baseline })
            if stroke and strokeBase then
                Utilities.tween(scope, stroke, 0.12, {
                    Transparency = strokeBase,
                    Thickness = strokeThickness,
                    Color = strokeColor,
                })
            end
        end
        local function release()
            if not pressed then
                return
            end
            pressed, pointer = false, nil
            if painted then
                painted = false
                revert()
            end
        end
        scope:Connect(button.InputBegan, function(input)
            local kind = input.UserInputType
            if pressed then
                return
            end
            if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
                return
            end
            pressed, pointer = true, input
            if not enabled() then
                return
            end
            -- Re-read the surface so theme or layout changes never restore stale values.
            baseline = tonumber(button.BackgroundTransparency) or 0
            stroke = stroke or button:FindFirstChildOfClass("UIStroke")
            strokeBase = stroke and tonumber(stroke.Transparency)
            strokeThickness = stroke and tonumber(stroke.Thickness)
            strokeColor = stroke and stroke.Color
            local target = math.clamp(baseline - 0.16, 0, 1)
            if instant() then
                button.BackgroundTransparency = target
            else
                Utilities.tween(scope, button, 0.08, { BackgroundTransparency = target })
            end
            if stroke and strokeBase and strokeBase < 1 then
                local outline = {
                    Transparency = math.max(0, strokeBase - 0.25),
                    Thickness = math.max(strokeThickness or 1, 1) + 0.8,
                }
                if instant() then
                    pcall(function()
                        stroke.Transparency = outline.Transparency
                        stroke.Thickness = outline.Thickness
                    end)
                else
                    Utilities.tween(scope, stroke, 0.08, outline)
                end
            end
            painted = true
        end)
        scope:Connect(UserInput.InputEnded, function(input)
            if not pointer then
                return
            end
            if
                input == pointer
                or (
                    pointer.UserInputType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseButton1
                )
            then
                release()
            end
        end)
        scope:Connect(UserInput.WindowFocusReleased, function()
            release()
        end)
        scope:AddCleanup(function()
            pressed, pointer = false, nil
            if button.Parent and painted then
                painted = false
                pcall(function()
                    button.BackgroundTransparency = baseline
                end)
                if stroke and strokeBase then
                    pcall(function()
                        stroke.Transparency = strokeBase
                        stroke.Thickness = strokeThickness
                        stroke.Color = strokeColor
                    end)
                end
            end
            if feedbackBindings[button] == scope then
                feedbackBindings[button] = nil
            end
        end)
        if owned then
            scope:Connect(button.Destroying, function()
                scope:Destroy()
            end)
        end
        return button
    end

    function Utilities.scale()
        return MiniBlock._globalScale and math.max(0.01, MiniBlock._globalScale.Scale) or 1
    end

    function Utilities.canvasSize()
        local viewport = Utilities.viewport()
        local scale = Utilities.scale()
        return Vector2.new(viewport.X / scale, viewport.Y / scale)
    end

    function Utilities.toCanvas(point)
        local scale = Utilities.scale()
        return Vector2.new(point.X / scale, point.Y / scale)
    end

    function Utilities.clampToViewport(target, margin)
        if not target or not target.Parent then
            return
        end
        margin = math.max(0, tonumber(margin) or 6)
        local viewport = Utilities.viewport()
        local scaled = MiniBlock._canvas and target:IsDescendantOf(MiniBlock._canvas)
        local factor = scaled and Utilities.scale() or 1
        local parentSize = scaled and Utilities.canvasSize() or viewport
        local width = math.max(0, target.Size.X.Scale * parentSize.X + target.Size.X.Offset)
            * factor
        local height = math.max(0, target.Size.Y.Scale * parentSize.Y + target.Size.Y.Offset)
            * factor
        local mx = math.min(margin, math.max(0, (viewport.X - width) / 2))
        local my = math.min(margin, math.max(0, (viewport.Y - height) / 2))
        local current = target.Position
        local ax, ay = target.AnchorPoint.X, target.AnchorPoint.Y
        local left = (current.X.Scale * parentSize.X + current.X.Offset) * factor - width * ax
        local top = (current.Y.Scale * parentSize.Y + current.Y.Offset) * factor - height * ay
        left = math.clamp(left, mx, math.max(mx, viewport.X - width - mx))
        top = math.clamp(top, my, math.max(my, viewport.Y - height - my))
        target.Position = UDim2.new(
            current.X.Scale,
            (left + width * ax) / factor - current.X.Scale * parentSize.X,
            current.Y.Scale,
            (top + height * ay) / factor - current.Y.Scale * parentSize.Y
        )
        return target.Position
    end

    -- Long holds create shortcuts; they never also run the ordinary click.
    -- Engines differ on whether GuiButton.Activated arrives before or after the global
    -- UserInputService.InputEnded signal, so both orders are accepted exactly once.
    function Utilities.press(button, scope, click, hold)
        if not button or not button.Parent then
            return false
        end
        if type(button.IsA) == "function" then
            local isButton = button:IsA("GuiButton")
                or button:IsA("TextButton")
                or button:IsA("ImageButton")
            if not isButton then
                return false
            end
        end
        local gesture
        local function pointerDown(token)
            if token.input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return true
            end
            local ok, down = pcall(function()
                return UserInput:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            end)
            return not ok or down
        end
        local function shifted(token)
            if not button.Parent then
                return true
            end
            local position = button.AbsolutePosition
            return math.abs(position.X - token.origin.X) + math.abs(position.Y - token.origin.Y) > 8
        end
        local function clickOnce()
            Utilities.call("input.click", click)
        end
        scope:Connect(button.InputBegan, function(input)
            local kind = input.UserInputType
            if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
                return
            end
            local active = gesture
            local stale = active
                and ((os.clock() - (active.started or 0)) >= 2 or not pointerDown(active))
            if
                active
                and not stale
                and not active.releasedInput
                and not active.fired
                and not active.held
                and not active.moved
            then
                -- Another finger or a duplicate press never steals the owned gesture.
                return
            end
            Utilities.lastPressPosition = input.Position
            gesture = {
                input = input,
                position = input.Position,
                origin = button.AbsolutePosition,
                started = os.clock(),
                moved = false,
                held = false,
                fired = false,
            }
            local token = gesture
            if hold then
                scope:Delay(0.5, function()
                    if
                        scope.destroyed
                        or gesture ~= token
                        or token.fired
                        or token.held
                        or token.moved
                        or not button.Parent
                        or shifted(token)
                    then
                        return
                    end
                    token.held = true
                    Utilities.call("input.hold", hold)
                end)
            end
        end)
        scope:Connect(UserInput.InputChanged, function(input)
            local token = gesture
            if not token or token.moved then
                return
            end
            local kind = input.UserInputType
            if
                (
                    kind == Enum.UserInputType.MouseMovement
                    and token.input.UserInputType == Enum.UserInputType.MouseButton1
                ) or input == token.input
            then
                local delta = input.Position - token.position
                if math.abs(delta.X) + math.abs(delta.Y) > 8 then
                    token.moved = true
                end
            end
        end)
        scope:Connect(UserInput.InputEnded, function(input)
            local token = gesture
            if not token then
                return
            end
            if
                not (
                    input == token.input
                    or (
                        token.input.UserInputType == Enum.UserInputType.MouseButton1
                        and input.UserInputType == Enum.UserInputType.MouseButton1
                    )
                )
            then
                return
            end
            token.releasedInput = input
            if input.UserInputState == Enum.UserInputState.Cancel then
                gesture = nil
                return
            end
            -- Keep the gesture alive briefly: Activated usually claims it first, but a
            -- missing Activated must still produce one click.
            scope:Delay(0.09, function()
                if gesture ~= token or token.fired then
                    return
                end
                gesture = nil
                if token.held or token.moved or shifted(token) then
                    return
                end
                token.fired = true
                clickOnce()
            end)
        end)
        scope:Connect(UserInput.WindowFocusReleased, function()
            gesture = nil
        end)
        scope:Connect(button.Activated, function(input)
            local token = gesture
            if input then
                local kind = input.UserInputType
                local pointerActivation = kind == Enum.UserInputType.MouseButton1
                    or kind == Enum.UserInputType.Touch
                if not pointerActivation then
                    clickOnce()
                    return
                end
                if not token then
                    return
                end
                local matches = input == token.input
                    or input == token.releasedInput
                    or (
                        kind == Enum.UserInputType.MouseButton1
                        and token.input.UserInputType == Enum.UserInputType.MouseButton1
                    )
                if not matches then
                    return
                end
                gesture = nil
                if token.fired or token.held or token.moved or shifted(token) then
                    return
                end
                token.fired = true
                clickOnce()
                return
            end
            if token then
                if token.fired or token.held or token.moved or shifted(token) then
                    gesture = nil
                    return
                end
                gesture = nil
                token.fired = true
            end
            clickOnce()
        end)
        scope:AddCleanup(function()
            gesture = nil
        end)
    end

    function Utilities.draggable(target, handle, scope, callbacks)
        scope = scope or Utilities.Scope()
        callbacks = type(callbacks) == "table" and callbacks or {}
        local dragging, dragInput, startPosition, startPoint = false, nil, nil, nil
        local state = { moved = false }

        scope:Connect(handle.InputBegan, function(input)
            local inputType = input.UserInputType
            if
                inputType ~= Enum.UserInputType.MouseButton1
                and inputType ~= Enum.UserInputType.Touch
            then
                return
            end
            dragging, dragInput, startPosition, startPoint =
                true, input, target.Position, input.Position
            state.moved = false
        end)
        scope:Connect(UserInput.InputChanged, function(input)
            if not dragging or not target.Parent then
                return
            end
            local inputType = input.UserInputType
            if
                not (
                    (
                        inputType == Enum.UserInputType.MouseMovement
                        and dragInput.UserInputType == Enum.UserInputType.MouseButton1
                    )
                    or (inputType == Enum.UserInputType.Touch and input == dragInput)
                )
            then
                return
            end
            local delta = input.Position - startPoint
            -- A short dead zone keeps taps and taps with jitter from nudging the panel.
            if not state.moved then
                if math.abs(delta.X) + math.abs(delta.Y) <= 8 then
                    return
                end
                state.moved = true
            end
            local scaleFactor = 1
            if
                MiniBlock._globalScale
                and MiniBlock._globalScale.Parent
                and MiniBlock._gui
                and target:IsDescendantOf(MiniBlock._gui)
            then
                scaleFactor = math.max(0.01, MiniBlock._globalScale.Scale)
            end
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X / scaleFactor,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y / scaleFactor
            )
            Utilities.clampToViewport(target)
            if type(callbacks.onMove) == "function" then
                Utilities.call("drag.move", callbacks.onMove, target.Position)
            end
        end)
        scope:Connect(UserInput.InputEnded, function(input)
            local inputType = input.UserInputType
            if
                dragging
                and (
                    (
                        inputType == Enum.UserInputType.MouseButton1
                        and dragInput.UserInputType == Enum.UserInputType.MouseButton1
                    )
                    or (inputType == Enum.UserInputType.Touch and input == dragInput)
                )
            then
                dragging, dragInput = false, nil
                if type(callbacks.onEnd) == "function" then
                    Utilities.call("drag.end", callbacks.onEnd, target.Position)
                end
            end
        end)
        scope:Connect(UserInput.WindowFocusReleased, function()
            if not dragging then
                return
            end
            dragging, dragInput = false, nil
            if type(callbacks.onEnd) == "function" then
                Utilities.call("drag.end", callbacks.onEnd, target.Position)
            end
        end)
        state.Destroy = function()
            dragging, dragInput = false, nil
            if not scope.destroyed then
                scope:Destroy()
            end
        end
        return state
    end

    local function playerGuiParent()
        local player = Players.LocalPlayer
        if player then
            return player:FindFirstChildOfClass("PlayerGui")
        end
        return nil
    end

    local function coreGuiParent(probe)
        local ok, coreGui = pcall(game.GetService, game, "CoreGui")
        if not ok or not coreGui then
            return nil
        end
        if not probe then
            return coreGui
        end
        -- Some anti-cheats reject ScreenGui creation under CoreGui even though the
        -- service exists; probe once so the caller can fall back to PlayerGui.
        local test = Instance.new("ScreenGui")
        local parented = pcall(function()
            test.Parent = coreGui
        end)
        local accepted = parented and test.Parent == coreGui
        pcall(function()
            test:Destroy()
        end)
        return accepted and coreGui or nil
    end

    function Utilities.uiParents()
        local list = {}
        local coreGui = coreGuiParent(false)
        local playerGui = playerGuiParent()
        if coreGui then
            list[#list + 1] = coreGui
        end
        if playerGui then
            list[#list + 1] = playerGui
        end
        return list
    end

    function Utilities.uiParent()
        local prefer = MiniBlock.Config and MiniBlock.Config.GuiParent or "core"
        local coreGui = coreGuiParent(true)
        local playerGui = playerGuiParent()
        if prefer == "player" then
            return playerGui or coreGui
        end
        return coreGui or playerGui
    end

    function MiniBlock:OpenConsole()
        local okService, inputManager = pcall(game.GetService, game, "VirtualInputManager")
        if okService and inputManager and type(inputManager.SendKeyEvent) == "function" then
            local sent = pcall(function()
                inputManager:SendKeyEvent(true, Enum.KeyCode.F9, false, game)
                task.wait(0.05)
                inputManager:SendKeyEvent(false, Enum.KeyCode.F9, false, game)
            end)
            if sent then
                return true
            end
        end
        return false
    end

    Utilities.ColorHex = colorHex

    Utilities.playerGui = Utilities.uiParent -- Compatibility with the previous helper name.

    function Utilities.viewport()
        local camera = workspace.CurrentCamera
        return camera and camera.ViewportSize or Vector2.new(800, 600)
    end

    MiniBlock.Utilities = Utilities
    MiniBlock.U = Utilities -- Compatibility for scripts using the previous utility alias.
    function MiniBlock:RegisterIcon(name, glyph)
        return Utilities.RegisterIcon(name, glyph)
    end
    function MiniBlock:GetIcon(name)
        return Utilities.GetIcon(name)
    end
    function MiniBlock:IconText(name, text)
        return Utilities.IconText(name, text)
    end
end
