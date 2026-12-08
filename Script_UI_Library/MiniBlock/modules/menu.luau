--[[ menu.lua · customizable windows, shortcut panel and viewport fitting ]]

return function(MiniBlock)
    local Utilities = MiniBlock.Utilities or MiniBlock.U
    local UserInputService = game:GetService("UserInputService")
    local PlayersService = game:GetService("Players")
    local menuCounter = 0

    local function safeTitle(text)
        return tostring(text or "Menu"):gsub("[%c]", " ")
    end

    local function fitScale()
        local viewport = Utilities.viewport()
        local requested = tonumber(MiniBlock.Config.UIScale) or 1
        local width = tonumber(MiniBlock.Config.WindowWidth) or 156
        local height = tonumber(MiniBlock.Config.WindowMaxHeight) or 360
        local fitW = viewport.X / math.max(width + 16, 120)
        local fitH = viewport.Y / math.max(height + 24, 120)
        return math.max(0.01, math.min(requested, fitW, fitH))
    end

    local function dimensions()
        local viewport = Utilities.viewport()
        local scale = fitScale()
        local width = math.max(
            1,
            math.min(tonumber(MiniBlock.Config.WindowWidth) or 156, viewport.X / scale - 16)
        )
        local maxHeight = math.max(
            1,
            math.min(tonumber(MiniBlock.Config.WindowMaxHeight) or 360, viewport.Y / scale - 24)
        )
        local rowHeight =
            math.max(22, math.min(tonumber(MiniBlock.Config.ItemHeight) or 30, maxHeight - 1))
        return viewport, scale, width, maxHeight, rowHeight
    end

    local TOGGLE_HEIGHT = 28
    local TOGGLE_GAP = 6
    local TOGGLE_MARGIN = 6
    local TOGGLE_PAD = 6
    local TOGGLE_TOP = 8
    local COLOR_BODY_HEIGHT = 108
    local COLOR_LIST_TOP = 116
    local floatingPosition

    local function measureText(text, size, font)
        if text == nil or text == "" then
            return 0
        end
        local ok, width = pcall(function()
            local service = game:GetService("TextService")
            local result = service:GetTextSize(text, size, font, Vector2.new(4096, size * 4))
            return result and result.X or 0
        end)
        if ok and type(width) == "number" and width == width then
            return width
        end
        return #text * size * 0.62
    end

    local function clockText()
        -- Roblox's os.date follows the process zone (usually UTC); DateTime:ToLocalTime
        -- is the phone's own local time on the client.
        local okClock, localTime = pcall(function()
            return DateTime.now():ToLocalTime()
        end)
        if okClock and localTime then
            local okFormat, formatted = pcall(
                string.format,
                "%02d:%02d:%02d",
                localTime.Hour,
                localTime.Minute,
                localTime.Second
            )
            if okFormat and type(formatted) == "string" then
                return formatted
            end
        end
        local ok, value = pcall(os.date, "%H:%M:%S")
        if ok and type(value) == "string" and value ~= "" then
            return value
        end
        return "--:--:--"
    end

    local function nowSeconds()
        local ok, value = pcall(os.time)
        value = ok and tonumber(value) or nil
        return value and value == value and math.abs(value) ~= math.huge and value or nil
    end

    local function dataModelValue(name)
        local ok, value = pcall(function()
            return game[name]
        end)
        return ok and value ~= nil and tostring(value) or ""
    end

    local function uptimeText()
        local started = MiniBlock._toggleStartedAt
        local now = nowSeconds()
        local elapsed = 0
        if started and now and now >= started then
            elapsed = math.floor(now - started)
        end
        local hours = math.floor(elapsed / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = elapsed % 60
        if hours > 0 then
            return string.format("%d:%02d:%02d", hours, minutes, seconds)
        end
        return string.format("%02d:%02d", minutes, seconds)
    end

    local function playerCount()
        local ok, players = pcall(game.GetService, game, "Players")
        if not ok or not players then
            return 0
        end
        local listed, list = pcall(function()
            return players:GetPlayers()
        end)
        return listed and type(list) == "table" and #list or 0
    end

    local function refreshViewport(self)
        local viewport, scale = Utilities.viewport(), fitScale()
        if self._globalScale then
            self._globalScale.Scale = scale
        end
        if self._canvas then
            self._canvas.Size = UDim2.fromOffset(viewport.X / scale, viewport.Y / scale)
        end
        if self._RefreshMenus then
            self:Run("layout.menus", self._RefreshMenus, self)
        end
        if self._RefreshStatus then
            self:Run("layout.status", self._RefreshStatus, self)
        end
        if self._RefreshDetails then
            self:Run("layout.details", self._RefreshDetails, self)
        end
        if self._RefreshNotifications then
            self:Run("layout.notifications", self._RefreshNotifications, self)
        end
        if self._RefreshText then
            self:_RefreshText()
        end
        if self._toggleButton and self._toggleButton.Parent then
            self:RefreshToggleStatus()
        end
    end

    function MiniBlock:Init()
        if self._gui and self._gui.Parent then
            self:BindCapsule(self._gui.Parent)
            return self
        end
        if self._destroying then
            return nil
        end
        local parent = Utilities.uiParent()
        if not parent then
            self:ReportError(
                "MiniBlock-E1007",
                "ui.init",
                "CoreGui and PlayerGui are unavailable",
                { Popup = false }
            )
            return nil
        end
        for _, target in ipairs(Utilities.uiParents()) do
            local okChildren, children = pcall(function()
                return target:GetChildren()
            end)
            if okChildren and type(children) == "table" then
                for _, child in ipairs(children) do
                    if child.Name == "MiniBlock" or child.Name == "MiniBlockVisibilityToggle" then
                        child:Destroy()
                    end
                end
            end
        end
        local gui = Utilities.create("ScreenGui", {
            Name = "MiniBlock",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 2147483000,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Parent = parent,
        })
        if not gui.Parent then
            return nil
        end
        self._gui, self._destroyed, self._visible = gui, false, true
        local viewport, scale = Utilities.viewport(), fitScale()
        self._canvas = Utilities.create("Frame", {
            Name = "Canvas",
            Size = UDim2.fromOffset(viewport.X / scale, viewport.Y / scale),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = gui,
        })
        self._globalScale = Utilities.create("UIScale", { Scale = scale, Parent = self._canvas })
        menuCounter = 0
        local scope = Utilities.Scope()
        self._rootScope = scope
        if type(self._BindPlayerCounters) == "function" then
            self:_BindPlayerCounters(scope)
        end
        scope:Connect(gui.Destroying, function()
            if not self._destroying then
                self:Destroy()
            end
        end)
        local currentCameraConnection
        local function bindCamera()
            if currentCameraConnection then
                pcall(function()
                    currentCameraConnection:Disconnect()
                end)
                scope.connections[currentCameraConnection] = nil
                currentCameraConnection = nil
            end
            local camera = workspace.CurrentCamera
            if camera then
                currentCameraConnection = scope:Connect(
                    camera:GetPropertyChangedSignal("ViewportSize"),
                    function()
                        refreshViewport(self)
                    end
                )
            end
            refreshViewport(self)
        end
        scope:Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)
        bindCamera()
        self:BindCapsule(parent)
        self:SetVisible(true)
        refreshViewport(self)
        return self
    end

    function MiniBlock:SetBrand(values, persist)
        if type(values) ~= "table" then
            return false, self:T("MiniBlock-E3005")
        end
        if values.Name ~= nil then
            local name = tostring(values.Name or "")
            self.Config.BrandName = name ~= "" and name or "MiniBlock"
        end
        if values.CapsuleFormat ~= nil then
            self.Config.CapsuleFormat = tostring(values.CapsuleFormat or "")
        end
        if values.SettingsTitle ~= nil then
            self.Config.SettingsTitle = tostring(values.SettingsTitle or "")
        end
        if self._statusMenu then
            pcall(self._statusMenu.Destroy, self._statusMenu)
            self._statusMenu = nil
        end
        if self._toggleButton and self._toggleButton.Parent then
            self._toggleButton.Text = self:CapsuleLabel(self._visible and "hide" or "restore")
            self:RefreshToggleStatus()
        end
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:SetMessage(key, en, zh)
        if type(key) ~= "string" or key == "" then
            return false
        end
        local current = self.Messages[key] or {}
        self.Messages[key] = {
            en = type(en) == "string" and en or current.en or key,
            ["zh-cn"] = type(zh) == "string" and zh or current["zh-cn"] or current.en or key,
        }
        if self.ApplyTheme then
            self:ApplyTheme()
        end
        if self._toggleButton and self._toggleButton.Parent then
            self._toggleButton.Text = self:CapsuleLabel(self._visible and "hide" or "restore")
            self:RefreshToggleStatus()
        end
        return true
    end

    function MiniBlock:SetGuiParent(value, persist)
        if value ~= "core" and value ~= "player" then
            return false, self:T("MiniBlock-E3005")
        end
        self.Config.GuiParent = value
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:Destroy()
        if self._destroying then
            return
        end
        self._destroying = true
        if self._ClearDetails then
            pcall(self._ClearDetails)
        end
        if self._ClearNotifications then
            pcall(self._ClearNotifications)
        end
        local menus = {}
        for _, menu in pairs(self.menus) do
            menus[#menus + 1] = menu
        end
        for _, menu in ipairs(menus) do
            pcall(function()
                menu:Destroy()
            end)
        end
        if self._ClearStatus then
            pcall(self._ClearStatus)
        end
        local scopes = {}
        for scope in pairs(self._scopes or {}) do
            scopes[#scopes + 1] = scope
        end
        for _, scope in ipairs(scopes) do
            pcall(function()
                scope:Destroy()
            end)
        end
        if self._toggleGui then
            pcall(function()
                self._toggleGui:Destroy()
            end)
        end
        if self._gui then
            pcall(function()
                self._gui:Destroy()
            end)
        end
        self._toggleGui, self._toggleButton, self._gui, self._globalScale = nil, nil, nil, nil
        self._toggleBar, self._toggleStatusLabel, self._toggleStatusText = nil, nil, nil
        self._statusMenu, self._toggleStartedAt = nil, nil
        self._toggleDragging, self._consoleErrors = nil, nil
        self._canvas = nil
        self._visible, self.__alive, self._destroyed = false, false, true
        self.menus = {}
        table.clear(self._themeObjects)
        table.clear(self._localizedObjects)
        if self._ClearText then
            self:_ClearText()
        end
        local environment = _G
        if type(getgenv) == "function" then
            local ok, result = pcall(getgenv)
            if ok and type(result) == "table" then
                environment = result
            end
        end
        if environment.MiniBlock == self then
            environment.MiniBlock = nil
        end
        self._destroying = false
    end

    function MiniBlock:SetVisible(value)
        value = value ~= false
        if not self._gui or not self._gui.Parent then
            if not value then
                return false
            end
            if not self:Init() then
                return false
            end
        end
        self._visible = value
        self._gui.Enabled = value
        if self._toggleButton and self._toggleButton.Parent then
            self._toggleButton.Text = self:CapsuleLabel(value and "hide" or "restore")
            self._toggleButton.TextColor3 = value and MiniBlock.Theme.text or MiniBlock.Theme.accent
            self:RefreshToggleStatus()
        end
        if not value then
            self:CloseStatusPanel()
        end
        return value
    end

    function MiniBlock:ToggleVisible()
        return self:SetVisible(not (self._gui and self._gui.Enabled == true))
    end

    local function toggleFace(button, scope, subtitle, checkbox, iconSpec, simple)
        button.TextTransparency = 1
        local label = Utilities.create("TextLabel", {
            Name = "Caption",
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = MiniBlock.Theme.text,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = MiniBlock.Config.TextSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            RichText = true,
            Parent = button,
        })
        local badge = Utilities.create("TextLabel", {
            Name = "State",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            Font = MiniBlock.Theme.font,
            TextSize = math.max(10, MiniBlock.Config.TextSize - 1),
            Parent = button,
        })
        local iconSize = math.max(12, MiniBlock.Config.TextSize + 2)
        local icon = Utilities.CreateIcon(button, iconSpec, iconSize)
        local iconOffset = icon and (iconSize + 6) or 0
        if icon then
            icon.Position = UDim2.new(0, 8, 0.5, 0)
        end
        local track, knob
        if not simple then
            track = Utilities.create("Frame", {
                Name = checkbox and "Checkbox" or "SwitchTrack",
                BorderSizePixel = 0,
                Parent = button,
            })
            -- Shape geometry is independent of the theme's configurable control corners.
            local trackCorner = Utilities.round(track, checkbox and 3 or 24)
            if not checkbox then
                trackCorner.CornerRadius = UDim.new(1, 0)
            end
        end
        if not simple and checkbox then
            -- Tora-style check: a clipped image that grows in from the left.
            knob = Utilities.create("Frame", {
                Name = "Checkmark",
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Parent = track,
            })
            Utilities.create("ImageLabel", {
                Name = "Tick",
                Size = UDim2.new(1, 0, 1, 0),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                BackgroundTransparency = 1,
                Image = "rbxassetid://93898873302694",
                ImageColor3 = MiniBlock.Theme.bg,
                Parent = knob,
            })
            Utilities.outline(track)
        elseif not simple then
            knob = Utilities.create(
                "Frame",
                { Name = "SwitchThumb", BorderSizePixel = 0, Parent = track }
            )
            Utilities.round(knob, 24).CornerRadius = UDim.new(1, 0)
        end
        Utilities.marquee(label, scope)
        local source
        if subtitle then
            source = Utilities.create("TextLabel", {
                Name = "Source",
                BackgroundTransparency = 1,
                Text = "",
                TextColor3 = MiniBlock.Theme.subtext,
                Font = MiniBlock.Theme.fontSoft,
                TextSize = math.max(10, MiniBlock.Config.TextSize - 2),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                RichText = true,
                Parent = button,
            })
            Utilities.marquee(source, scope)
        end
        return {
            row = button,
            label = label,
            badge = badge,
            source = source,
            track = track,
            knob = knob,
            checkbox = checkbox == true,
            icon = icon,
            iconOffset = iconOffset,
            simple = simple == true,
            scope = scope,
        }
    end

    local function paintToggle(control, face, animate)
        face = face or control.face
        local active, theme = control.value == true, MiniBlock.Theme
        local title = Utilities.IconPrefix(
            control.option.Icon,
            control.option.NameKey and MiniBlock:T(control.option.NameKey) or control.name
        )
        local row = face and face.row or control.row
        row.BackgroundColor3 = theme.bgSoft
        row.TextColor3 = theme.text
        if face and face.simple then
            row.Text = title
            face.badge.Visible = false
            local iconOffset = face.iconOffset or 0
            face.label.Text = Utilities.RichText(title)
            face.label.TextColor3 = theme.text
            face.label.TextSize = MiniBlock.Config.TextSize
            face.label.Font = theme.fontSoft
            face.label.Position = UDim2.fromOffset(8 + iconOffset, 0)
            face.label.Size = UDim2.new(
                1,
                -(8 + iconOffset),
                face.source and 0 or 1,
                face.source and math.floor(row.Size.Y.Offset * 0.58) or 0
            )
            if face.source then
                face.source.Text = Utilities.RichText(
                    control.menu.config.TitleKey and MiniBlock:T(control.menu.config.TitleKey)
                        or control.menu.title
                )
                face.source.TextColor3 = theme.subtext
                face.source.TextSize = math.max(10, MiniBlock.Config.TextSize - 2)
                face.source.Position =
                    UDim2.fromOffset(8 + iconOffset, math.floor(row.Size.Y.Offset * 0.58))
                face.source.Font = theme.fontSoft
                face.source.Size =
                    UDim2.new(1, -(8 + iconOffset), 0, math.floor(row.Size.Y.Offset * 0.38))
            end
            return
        end
        row.Text = title .. " · " .. MiniBlock:T(active and "on" or "off")
        if not face then
            return
        end
        local fontSize = MiniBlock.Config.TextSize
        local height = row.Size.Y.Offset
        local trackHeight = math.max(16, math.min(height - 10, fontSize + 8))
        local trackWidth = face.checkbox and trackHeight or math.floor(trackHeight * 1.85)
        local badgeWidth = math.max(26, fontSize * 2.1)
        local showState = row.AbsoluteSize.X / Utilities.scale() >= trackWidth + badgeWidth + 64
        local reserved = trackWidth + (showState and badgeWidth + 26 or 24)
        face.badge.Visible = showState
        face.label.Text = Utilities.RichText(title)
        face.label.TextColor3, face.label.TextSize = theme.text, fontSize
        face.label.Font, face.badge.Font = theme.fontSoft, theme.font
        local iconOffset = face.iconOffset or 0
        face.label.Position = UDim2.fromOffset(8 + iconOffset, 0)
        face.label.Size = UDim2.new(
            1,
            -(reserved + iconOffset),
            face.source and 0 or 1,
            face.source and math.floor(height * 0.58) or 0
        )
        face.badge.Text = MiniBlock:T(active and "on" or "off")
        face.badge.TextSize = math.max(10, fontSize - 2)
        face.badge.TextColor3 = active and theme.accent or theme.subtext
        face.badge.Size = UDim2.fromOffset(badgeWidth, trackHeight)
        face.badge.AnchorPoint = Vector2.new(1, 0.5)
        face.badge.Position = UDim2.new(1, -trackWidth - 12, 0.5, 0)
        face.track.Size = UDim2.fromOffset(trackWidth, trackHeight)
        face.track.AnchorPoint = Vector2.new(1, 0.5)
        face.track.Position = UDim2.new(1, -8, 0.5, 0)
        local trackProperties = { BackgroundColor3 = active and theme.accent or theme.panel }
        local knobProperties
        local checkboxSize
        if face.checkbox then
            local tick = face.knob:FindFirstChild("Tick")
            if tick then
                tick.ImageColor3 = theme.bg
            end
            checkboxSize = UDim2.new(active and 1 or 0, 0, 1, 0)
        else
            local diameter = trackHeight - 6
            face.knob.Size = UDim2.fromOffset(diameter, diameter)
            face.knob.AnchorPoint = Vector2.new(0, 0.5)
            face.knob.BackgroundColor3 = active and theme.bg or theme.subtext
            knobProperties =
                { Position = UDim2.new(0, active and trackWidth - diameter - 3 or 3, 0.5, 0) }
        end
        if animate or face.hasAnimation then
            -- A layout/theme refresh cancels an in-flight target based on old dimensions.
            Utilities.tween(face.scope, face.track, animate and 0.14 or 0, trackProperties)
            if face.checkbox then
                Utilities.tween(face.scope, face.knob, animate and 0.14 or 0, {
                    Size = checkboxSize,
                })
            elseif knobProperties then
                Utilities.tween(face.scope, face.knob, animate and 0.14 or 0, knobProperties)
            end
        else
            for property, value in pairs(trackProperties) do
                face.track[property] = value
            end
            if face.checkbox then
                face.knob.Size = checkboxSize
            elseif knobProperties then
                for property, value in pairs(knobProperties) do
                    face.knob[property] = value
                end
            end
        end
        face.hasAnimation = animate == true
        if face.source then
            local menu = control.menu
            face.source.Text = Utilities.RichText(
                menu.config.TitleKey and MiniBlock:T(menu.config.TitleKey) or menu.title
            )
            face.source.TextColor3, face.source.TextSize = theme.subtext, math.max(10, fontSize - 2)
            face.source.Position = UDim2.fromOffset(8 + iconOffset, math.floor(height * 0.58))
            face.source.Font = theme.fontSoft
            face.source.Size = UDim2.new(1, -(reserved + iconOffset), 0, math.floor(height * 0.38))
        end
    end

    local function syncFeatureStatus(control, active)
        if control.option.Status == false then
            return
        end
        local enabled = active == true and not control.menu.destroyed
        local displayKey = control.option.NameKey
        -- The public status panel is keyed by feature name. Keep a shared name enabled
        -- while any live source menu still owns an enabled control of that name.
        for _, menu in pairs(MiniBlock.menus) do
            local other = not menu.destroyed and menu.controls[control.name]
            if
                other
                and other.option.Type == "toggle"
                and other.value == true
                and other.option.Status ~= false
            then
                enabled, displayKey = true, other.option.NameKey or displayKey
            end
        end
        MiniBlock:SetFeatureStatus(control.name, enabled, displayKey)
    end

    local function updateToggle(control, value, fireCallback)
        control.value = value == true
        paintToggle(control, nil, fireCallback)
        if control.option.Type == "toggle" then
            syncFeatureStatus(control, control.value)
        end
        if control.shortcut then
            paintToggle(control, control.shortcutFace, fireCallback)
        end
        if fireCallback then
            Utilities.call(
                (control.option.Type or "toggle") .. "." .. control.name,
                control.option.Callback,
                control.value
            )
        end
    end

    -- All source menus share one root-owned panel; individual menus own only their pins.
    local function refreshShortcuts()
        local panel = MiniBlock._shortcutPanel
        if not panel or not panel.Parent then
            return
        end
        local bounds, config, theme = Utilities.canvasSize(), MiniBlock.Config, MiniBlock.Theme
        local padding, gap = config.WindowPadding, config.ItemSpacing
        local width = math.max(1, math.min(config.ShortcutWidth, bounds.X - 12))
        local headerHeight = config.HeaderHeight
        local columns = math.max(
            1,
            math.min(config.ShortcutColumns, math.floor((width - 2 * padding + gap) / (116 + gap)))
        )
        local cellWidth = math.max(1, (width - 2 * padding - (columns - 1) * gap) / columns)
        local cellHeight = math.max(config.ItemHeight + 16, config.TextSize * 2 + 20)
        local controls = MiniBlock._shortcutControls or {}
        local count = #controls
        local rows = math.ceil(count / columns)
        local contentHeight = padding * 2 + rows * (cellHeight + gap) - (rows > 0 and gap or 0)
        local footerHeight = math.max(20, config.TextSize + 6)
        local maxHeight = math.max(
            headerHeight + footerHeight + 1,
            math.min(config.ShortcutMaxHeight, bounds.Y - 12)
        )
        local visibleHeight =
            math.min(contentHeight, math.max(1, maxHeight - headerHeight - footerHeight))
        local collapsed = config.ShortcutCollapsed
        panel.Size = UDim2.fromOffset(
            width,
            collapsed and headerHeight or headerHeight + visibleHeight + footerHeight
        )
        panel.Visible = count > 0
        panel.BackgroundColor3, panel.BackgroundTransparency = theme.bg, theme.panelTransparency
        MiniBlock._shortcutHeader.TextColor3, MiniBlock._shortcutHeader.TextSize =
            theme.text, config.TextSize + 1
        MiniBlock._shortcutHeader.Text = MiniBlock:T("shortcuts") .. " · " .. count
        MiniBlock._shortcutHeader.Size = UDim2.new(1, -padding * 2 - 36, 0, headerHeight)
        MiniBlock._shortcutHeader.Position = UDim2.fromOffset(padding, 0)
        MiniBlock._shortcutFold.Size = UDim2.fromOffset(30, math.max(22, headerHeight - 10))
        MiniBlock._shortcutFold.Position = UDim2.new(1, -padding - 30, 0, 5)
        MiniBlock._shortcutFold.BackgroundColor3, MiniBlock._shortcutFold.TextColor3 =
            theme.panel, theme.text
        MiniBlock._shortcutFold.Text = collapsed and "+" or "−"
        local content = MiniBlock._shortcutContent
        content.Position = UDim2.fromOffset(0, headerHeight)
        content.Size = UDim2.new(1, 0, 0, visibleHeight)
        content.CanvasSize = UDim2.fromOffset(0, contentHeight)
        content.ScrollBarImageColor3, content.Visible = theme.accent, not collapsed
        MiniBlock._shortcutHint.Text, MiniBlock._shortcutHint.TextColor3 =
            MiniBlock:T("shortcut_hint"), theme.subtext
        MiniBlock._shortcutHint.TextSize = math.max(10, config.TextSize - 2)
        MiniBlock._shortcutHint.Position = UDim2.fromOffset(padding, headerHeight + visibleHeight)
        MiniBlock._shortcutHint.Size = UDim2.new(1, -padding * 2, 0, footerHeight)
        MiniBlock._shortcutHint.Visible = not collapsed
        for index, control in ipairs(controls) do
            local row, col = math.floor((index - 1) / columns), (index - 1) % columns
            control.shortcut.Position = UDim2.fromOffset(
                padding + col * (cellWidth + gap),
                padding + row * (cellHeight + gap)
            )
            control.shortcut.Size = UDim2.fromOffset(cellWidth, cellHeight)
            paintToggle(control, control.shortcutFace)
        end
        MiniBlock._shortcutColumns = columns
        Utilities.clampToViewport(panel)
    end

    function MiniBlock:SetShortcutsCollapsed(value, persist)
        self.Config.ShortcutCollapsed = value == true
        refreshShortcuts()
        if persist ~= false then
            self:SaveSettings()
        end
        return self.Config.ShortcutCollapsed
    end

    function MiniBlock:SetShortcutPosition(x, y, persist)
        x, y = tonumber(x), tonumber(y)
        if
            x == nil
            or y == nil
            or x ~= x
            or y ~= y
            or math.abs(x) == math.huge
            or math.abs(y) == math.huge
        then
            return false
        end
        self.Config.ShortcutPosition = { x = x, y = y }
        if self._shortcutPanel and self._shortcutPanel.Parent then
            self._shortcutPanel.Position = UDim2.fromOffset(x, y)
            Utilities.clampToViewport(self._shortcutPanel)
            local point = self._shortcutPanel.Position
            self.Config.ShortcutPosition = { x = point.X.Offset, y = point.Y.Offset }
        end
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    local unpinControl
    local function ensureShortcutPanel(menu)
        if MiniBlock._shortcutPanel and MiniBlock._shortcutPanel.Parent then
            return
        end
        local scope = Utilities.Scope()
        local panel = Utilities.create("Frame", {
            Name = "MiniBlockShortcuts",
            Size = UDim2.fromOffset(MiniBlock.Config.ShortcutWidth, 100),
            Position = UDim2.fromOffset(
                menu.frame.Position.X.Offset + 24,
                menu.frame.Position.Y.Offset + 40
            ),
            BackgroundColor3 = MiniBlock.Theme.bg,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = MiniBlock._canvas,
        })
        Utilities.surface(panel, "window")
        local saved = MiniBlock.Config.ShortcutPosition
        if type(saved) == "table" then
            local x, y = tonumber(saved.x), tonumber(saved.y)
            if
                x ~= nil
                and y ~= nil
                and x == x
                and y == y
                and math.abs(x) < math.huge
                and math.abs(y) < math.huge
            then
                panel.Position = UDim2.fromOffset(x, y)
            end
        end
        Utilities.clampToViewport(panel, 6)
        local header = Utilities.create("TextLabel", {
            Name = "ShortcutHeader",
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.font,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Active = true,
            Parent = panel,
        })
        local fold = Utilities.create("TextButton", {
            Name = "Collapse",
            Text = "−",
            TextSize = 18,
            Font = MiniBlock.Theme.font,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Parent = panel,
        })
        Utilities.surface(fold, "control")
        local content = Utilities.create("ScrollingFrame", {
            Name = "ShortcutContent",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
            Parent = panel,
        })
        local hint = Utilities.create("TextLabel", {
            Name = "Hint",
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.fontSoft,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = panel,
        })
        MiniBlock._shortcutPanel, MiniBlock._shortcutHeader, MiniBlock._shortcutFold =
            panel, header, fold
        MiniBlock._shortcutContent, MiniBlock._shortcutHint, MiniBlock._shortcutScope =
            content, hint, scope
        MiniBlock._shortcutControls = MiniBlock._shortcutControls or {}
        Utilities.marquee(header, scope)
        Utilities.marquee(hint, scope)
        Utilities.feedback(fold, scope)
        scope:Connect(fold.Activated, function()
            MiniBlock:SetShortcutsCollapsed(not MiniBlock.Config.ShortcutCollapsed)
        end)
        Utilities.draggable(panel, header, scope, {
            onEnd = function()
                local point = panel.Position
                MiniBlock.Config.ShortcutPosition = { x = point.X.Offset, y = point.Y.Offset }
                MiniBlock:SaveSettings()
            end,
        })
        scope:Connect(panel.Destroying, function()
            if MiniBlock._shortcutPanel ~= panel then
                return
            end
            MiniBlock._shortcutPanel, MiniBlock._shortcutHeader, MiniBlock._shortcutFold =
                nil, nil, nil
            MiniBlock._shortcutContent, MiniBlock._shortcutHint, MiniBlock._shortcutScope =
                nil, nil, nil
            local controls = MiniBlock._shortcutControls
            MiniBlock._shortcutControls = {}
            for _, control in ipairs(controls) do
                unpinControl(control)
            end
            scope:Destroy()
        end)
        if not MiniBlock._shortcutRootCleanup then
            MiniBlock._shortcutRootCleanup = true
            MiniBlock._rootScope:AddCleanup(function()
                if MiniBlock._shortcutPanel and MiniBlock._shortcutPanel.Parent then
                    MiniBlock._shortcutPanel:Destroy()
                end
                MiniBlock._shortcutRootCleanup = nil
            end)
        end
    end

    unpinControl = function(control)
        if not control.shortcut then
            return false
        end
        local button, scope = control.shortcut, control.shortcutScope
        control.shortcut, control.shortcutScope, control.shortcutFace = nil, nil, nil
        for index, item in ipairs(MiniBlock._shortcutControls or {}) do
            if item == control then
                table.remove(MiniBlock._shortcutControls, index)
                break
            end
        end
        if scope then
            scope:Destroy()
        end
        if button.Parent then
            button:Destroy()
        end
        refreshShortcuts()
        return true
    end

    function MiniBlock:ClearShortcuts()
        local controls = {}
        for _, control in ipairs(self._shortcutControls or {}) do
            controls[#controls + 1] = control
        end
        for _, control in ipairs(controls) do
            unpinControl(control)
        end
    end

    local PINNABLE = {
        toggle = true,
        checkbox = true,
        button = true,
        dropdown = true,
        color = true,
        submenu = true,
        keybind = true,
    }

    function floatingPosition(creator, point, width, height, obstacle)
        local canvas = Utilities.canvasSize()
        local scale = Utilities.scale()
        local topLeft = creator and Utilities.toCanvas(creator.AbsolutePosition)
            or Vector2.new(0, 0)
        local rowWidth = creator and creator.AbsoluteSize.X / scale or 0
        local rowHeight = creator and creator.AbsoluteSize.Y / scale or 0
        local target = point and Utilities.toCanvas(point) or nil
        local gap = 10
        local anchor = target or Vector2.new(topLeft.X + rowWidth / 2, topLeft.Y + rowHeight / 2)
        local function clampX(value)
            return math.clamp(value, 6, math.max(6, canvas.X - width - 6))
        end
        local function clampY(value)
            return math.clamp(value, 6, math.max(6, canvas.Y - height - 6))
        end
        local function overlap(ax, ay, aw, ah, bx, by, bw, bh)
            local w = math.min(ax + aw, bx + bw) - math.max(ax, bx)
            local h = math.min(ay + ah, by + bh) - math.max(ay, by)
            return w > 0 and h > 0 and w * h or 0
        end

        local candidates = {}
        local function add(x, y, priority)
            local cx, cy = clampX(x), clampY(y)
            local creatorOverlap = creator
                    and overlap(cx, cy, width, height, topLeft.X, topLeft.Y, rowWidth, rowHeight)
                or 0
            local obstacleOverlap = 0
            if obstacle then
                obstacleOverlap =
                    overlap(cx, cy, width, height, obstacle.X, obstacle.Y, obstacle.Width, obstacle.Height)
            end
            local moved = (cx ~= x or cy ~= y) and 1 or 0
            local distance = (cx - anchor.X) ^ 2 + (cy - anchor.Y) ^ 2
            candidates[#candidates + 1] = {
                x = cx,
                y = cy,
                score = creatorOverlap * 1000000
                    + obstacleOverlap * 100000
                    + moved * 600
                    + priority * 40
                    + distance / 10000,
            }
        end

        -- Prefer the side of the pressed row first, but slide horizontally
        -- toward the finger. This keeps the original button visible while
        -- still making the popup follow the tap.
        if creator then
            local rowX = target and target.X or topLeft.X
            add(rowX, topLeft.Y + rowHeight + gap, 0)
            add(rowX, topLeft.Y - height - gap, 1)
            add(topLeft.X + rowWidth + gap, topLeft.Y, 2)
            add(topLeft.X - width - gap, topLeft.Y, 3)
        end
        -- Point-led offsets cover a creator that is pinned in the shortcut
        -- panel or otherwise too close to a screen edge.
        if target then
            add(target.X + 14, target.Y + 14, 4)
            add(target.X - width - 14, target.Y + 14, 5)
            add(target.X + 14, target.Y - height - 14, 6)
            add(target.X - width - 14, target.Y - height - 14, 7)
            add(target.X - width / 2, target.Y + 14, 8)
            add(target.X - width / 2, target.Y - height - 14, 9)
        end
        if #candidates == 0 then
            add(anchor.X, anchor.Y, 0)
        end
        table.sort(candidates, function(a, b)
            return a.score < b.score
        end)
        return candidates[1].x, candidates[1].y
    end

    local function creatorObstacle(creator)
        local panel = MiniBlock._shortcutPanel
        if not creator or not panel or not panel.Parent then
            return nil
        end
        if not creator:IsDescendantOf(panel) then
            return nil
        end
        local scale = Utilities.scale()
        local position = Utilities.toCanvas(panel.AbsolutePosition)
        return {
            X = position.X,
            Y = position.Y,
            Width = panel.AbsoluteSize.X / scale,
            Height = panel.AbsoluteSize.Y / scale,
        }
    end

    local function activateSubmenu(control)
        local menu, name = control.menu, control.name
        local anchor = control.shortcut or control.row
        local obstacle = creatorObstacle(anchor)
        local child = menu.children[name]
        if child and not child.destroyed then
            -- The parent row is a show/hide switch for the child window,
            -- not just an expand/collapse control for its header.
            if child.frame.Visible == false then
                child:Show(true)
                if child.Layout then
                    child:Layout()
                end
                if child.SetPosition then
                    local x, y = floatingPosition(
                        anchor,
                        control.lastPointer,
                        child.frame.Size.X.Offset,
                        child.frame.Size.Y.Offset,
                        obstacle
                    )
                    child:SetPosition(x, y)
                end
            else
                child:Show(false)
            end
        else
            child = MiniBlock:Menu(
                name,
                type(control.option.Options) == "table" and control.option.Options or {},
                {
                    anchor = control.row,
                    parentMenu = menu,
                    TitleKey = control.option.NameKey,
                    Icon = control.option.Icon,
                }
            )
            if child then
                menu.children[name] = child
                child:Toggle()
                if child.Layout then
                    child:Layout()
                end
                if child.SetPosition then
                    local x, y = floatingPosition(
                        anchor,
                        control.lastPointer,
                        child.frame.Size.X.Offset,
                        child.frame.Size.Y.Offset,
                        obstacle
                    )
                    child:SetPosition(x, y)
                end
            end
        end
    end

    local function hasDetailsOption(candidate)
        return type(candidate) == "table"
            and type(candidate.Details) == "table"
            and #candidate.Details > 0
    end

    local function shortcutClick(control)
        local kind = control.option.Type
        if kind == "toggle" or kind == "checkbox" then
            updateToggle(control, not control.value, true)
        elseif kind == "button" then
            if hasDetailsOption(control.option) and type(control.option.Callback) ~= "function" then
                if MiniBlock._OpenDetail then
                    MiniBlock._OpenDetail(control.option, control.detailButton)
                end
            else
                task.spawn(function()
                    Utilities.call("shortcut.button." .. control.name, control.option.Callback)
                end)
            end
        elseif kind == "dropdown" or kind == "color" then
            control.openAnchor = control.shortcut or control.row
            control:SetOpen(not control.open, control.lastPointer)
        elseif kind == "submenu" then
            activateSubmenu(control)
        elseif kind == "keybind" then
            control:Listen()
        end
    end

    local function pinControl(menu, control)
        if not PINNABLE[control.option.Type] or menu.destroyed then
            return false
        end
        if control.shortcut and control.shortcut.Parent then
            return true
        end
        ensureShortcutPanel(menu)
        local scope = Utilities.Scope()
        local button = Utilities.create("TextButton", {
            Name = "Shortcut_" .. control.name,
            Size = UDim2.fromOffset(120, 50),
            BorderSizePixel = 0,
            BackgroundTransparency = 0.04,
            AutoButtonColor = false,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = MiniBlock.Config.TextSize,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = MiniBlock._shortcutContent,
        })
        Utilities.surface(button, "control")
        Utilities.feedback(button, scope)
        control.shortcut, control.shortcutScope = button, scope
        control.shortcutFace = toggleFace(
            button,
            scope,
            true,
            control.option.Type == "checkbox",
            control.option.Icon,
            not (control.option.Type == "toggle" or control.option.Type == "checkbox")
        )
        MiniBlock._shortcutControls[#MiniBlock._shortcutControls + 1] = control
        scope:Connect(button.InputBegan, function(input)
            local kind = input.UserInputType
            if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
                control.lastPointer = input.Position
            end
        end)
        Utilities.press(button, scope, function()
            shortcutClick(control)
        end, function()
            unpinControl(control)
        end)
        scope:Connect(button.Destroying, function()
            if control.shortcut == button then
                unpinControl(control)
            end
        end)
        refreshShortcuts()
        -- Keep the newest pin visible even when the panel is already full.
        local content = MiniBlock._shortcutContent
        if content and content.Parent and not MiniBlock.Config.ShortcutCollapsed then
            content.CanvasPosition =
                Vector2.new(0, math.max(0, content.CanvasSize.Y.Offset - content.Size.Y.Offset))
        end
        return true
    end

    local layoutMenu

    local function colorValue(value)
        if typeof(value) == "Color3" then
            return value
        end
        if type(value) == "string" then
            local hex = value:match("^#?(%x%x%x%x%x%x)$")
            if hex then
                return Color3.fromRGB(
                    tonumber(hex:sub(1, 2), 16),
                    tonumber(hex:sub(3, 4), 16),
                    tonumber(hex:sub(5, 6), 16)
                )
            end
        end
    end

    local function colorCaption(value)
        return string.format(
            "#%02X%02X%02X",
            math.floor(value.R * 255 + 0.5),
            math.floor(value.G * 255 + 0.5),
            math.floor(value.B * 255 + 0.5)
        )
    end

    local function buildOption(menu, option, index, parent)
        local scope = Utilities.Scope()
        menu.scope:AddCleanup(function()
            scope:Destroy()
        end)
        local name = safeTitle(option.Name or ("Option" .. index))
        local optionType = option.Type or "button"
        local _, _, _, _, itemHeight = dimensions()
        local y = (index - 1) * (itemHeight + 4)
        local hasDetails = hasDetailsOption(option)
        local rowClass = optionType == "input" and "TextBox" or "TextButton"
        local rowProperties = {
            Name = "Option_" .. index,
            Size = UDim2.new(1, hasDetails and -58 or -12, 0, itemHeight),
            Position = UDim2.new(0, 6, 0, y),
            BackgroundColor3 = MiniBlock.Theme.bgSoft,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 1,
            BorderColor3 = MiniBlock.Theme.stroke,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = math.clamp(itemHeight * 0.4, 10, 14),
            TextColor3 = MiniBlock.Theme.text,
            Text = optionType ~= "input" and Utilities.RichText(name) or name,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = parent,
        }
        if optionType == "label" then
            rowProperties.Text = Utilities.IconPrefix(
                option.Icon,
                option.NameKey and MiniBlock:T(option.NameKey) or name
            )
            rowProperties.TextWrapped = option.Wrap == true
            rowProperties.BackgroundTransparency = 1
        elseif optionType == "divider" then
            rowProperties.Text = ""
            rowProperties.BackgroundTransparency = 1
        elseif optionType == "input" then
            rowProperties.ClearTextOnFocus = false
            rowProperties.PlaceholderText =
                tostring(option.Placeholder or MiniBlock:T("input_hint"))
            rowProperties.Text = tostring(option.Default or "")
        else
            rowProperties.AutoButtonColor = false
        end
        local row = Utilities.create(rowClass, rowProperties)
        if optionType ~= "input" then
            row.RichText = true
        end
        Utilities.create(
            "UIPadding",
            { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6), Parent = row }
        )
        if optionType == "divider" then
            Utilities.create("Frame", {
                Name = "DividerLine",
                Size = UDim2.new(1, 0, 0, 1),
                Position = UDim2.new(0, 0, 0.5, 0),
                BackgroundColor3 = MiniBlock.Theme.stroke,
                BorderSizePixel = 0,
                Parent = row,
            })
        else
            Utilities.theme(row, "bgSoft")
            Utilities.theme(row, "text")
            Utilities.surface(row, "control")
        end
        if optionType ~= "input" and optionType ~= "label" and optionType ~= "divider" then
            Utilities.feedback(row, scope)
        end
        if optionType ~= "input" and optionType ~= "toggle" and optionType ~= "checkbox" then
            Utilities.marquee(row, scope)
        elseif optionType == "input" and option.PlaceholderKey then
            MiniBlock:BindText(row, option.PlaceholderKey, "PlaceholderText")
        end
        local control = {
            value = option.Default,
            row = row,
            name = name,
            option = option,
            optionsSource = option.Options,
            menu = menu,
            scope = scope,
        }
        local lastPointer
        scope:Connect(row.InputBegan, function(input)
            local kind = input.UserInputType
            if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
                lastPointer = input.Position
                control.lastPointer = lastPointer
            end
        end)
        if optionType == "input" then
            control.inputLabel = Utilities.create("TextLabel", {
                Name = "InputCaption_" .. index,
                BackgroundTransparency = 1,
                Text = Utilities.RichText(
                    Utilities.IconPrefix(
                        option.Icon,
                        option.NameKey and MiniBlock:T(option.NameKey) or name
                    )
                ),
                RichText = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Font = MiniBlock.Theme.fontSoft,
                TextSize = MiniBlock.Config.TextSize,
                TextColor3 = MiniBlock.Theme.subtext,
                Parent = parent,
            })
            Utilities.theme(control.inputLabel, "subtext")
            if option.NameKey then
                MiniBlock:BindText(control.inputLabel, option.NameKey, "Text", option.Icon)
            end
            local inputIconSize = math.max(12, MiniBlock.Config.TextSize + 2)
            local inputIcon = Utilities.CreateIcon(control.inputLabel, option.Icon, inputIconSize)
            if inputIcon then
                local inset = inputIconSize + 6
                Utilities.create("UIPadding", {
                    PaddingLeft = UDim.new(0, inset),
                    PaddingRight = UDim.new(0, 0),
                    Parent = control.inputLabel,
                })
                inputIcon.Position = UDim2.new(0, -inset, 0.5, 0)
            end
            Utilities.marquee(control.inputLabel, scope)
        end
        local booleanControl = optionType == "toggle" or optionType == "checkbox"
        if not booleanControl and optionType ~= "input" then
            local iconSize = math.max(12, MiniBlock.Config.TextSize + 2)
            local icon = Utilities.CreateIcon(row, option.Icon, iconSize)
            if icon then
                local padding = row:FindFirstChildOfClass("UIPadding")
                local paddingLeft = 8 + iconSize + 6
                if padding then
                    padding.PaddingLeft = UDim.new(0, paddingLeft)
                end
                -- UIPadding shifts every child; cancel it for the icon so it sits
                -- before the text inset instead of on top of the caption.
                icon.Position = UDim2.new(0, 8 - paddingLeft, 0.5, 0)
            end
        end
        if optionType == "dropdown" or optionType == "color" then
            local padding = row:FindFirstChildOfClass("UIPadding")
            if padding then
                padding.PaddingRight = UDim.new(0, optionType == "color" and 42 or 26)
            end
            local chevron = Utilities.CreateIcon(row, "lucide:chevron-down", 12, MiniBlock.Theme.subtext)
            if chevron then
                chevron.Name = "Chevron"
                chevron.AnchorPoint = Vector2.new(1, 0.5)
                chevron.Position = UDim2.new(1, -8, 0.5, 0)
                chevron.ZIndex = 2
                control.chevron = chevron
            end
        end
        if booleanControl then
            control.face = toggleFace(row, scope, false, optionType == "checkbox", option.Icon)
            -- Caption and geometric indicator supply their own insets.
            local padding = row:FindFirstChildOfClass("UIPadding")
            if padding then
                padding:Destroy()
            end
        end
        local function readChoices()
            local source = option.Options
            if type(source) == "function" then
                local ok, result = pcall(source)
                return ok and type(result) == "table" and result or {}
            end
            return type(source) == "table" and source or {}
        end
        control.choices = readChoices()
        control.allowNone = option.AllowNone ~= false
        local function choiceLabel(value)
            if type(value) == "table" then
                return tostring(value.Title or value.Name or value[1] or "")
            end
            return tostring(value)
        end
        local function choiceKey(value)
            if type(value) == "table" then
                return tostring(value.Title or value.Name or value[1] or tostring(value))
            end
            return value
        end
        control.multi = optionType == "dropdown"
            and (option.Multi == true or option.Multiple == true)
        if control.multi then
            local selected = {}
            if type(control.value) == "table" then
                for _, value in ipairs(control.value) do
                    selected[#selected + 1] = value
                end
            elseif control.value ~= nil then
                selected[1] = control.value
            end
            control.value = selected
        end
        local function choiceSelected(value)
            if not control.multi then
                return choiceKey(value) == choiceKey(control.value)
            end
            for _, selected in ipairs(control.value or {}) do
                if choiceKey(selected) == choiceKey(value) then
                    return true
                end
            end
            return false
        end
        local function paintValue()
            if control.chevron then
                Utilities.SetIconImage(
                    control.chevron,
                    control.open and "lucide:chevron-up" or "lucide:chevron-down"
                )
                control.chevron.ImageColor3 = MiniBlock.Theme.subtext
            end
            local title = Utilities.IconPrefix(
                option.Icon,
                option.NameKey and MiniBlock:T(option.NameKey) or name
            )
            if optionType == "dropdown" then
                local caption
                if control.multi then
                    local count = #(control.value or {})
                    if count == 0 then
                        caption = "—"
                    elseif count <= 2 then
                        local labels = {}
                        for _, value in ipairs(control.value) do
                            labels[#labels + 1] = choiceLabel(value)
                        end
                        caption = table.concat(labels, ", ")
                    else
                        caption = MiniBlock:T("selected_count") .. " " .. tostring(count)
                    end
                else
                    caption = control.value == nil and "—" or choiceLabel(control.value)
                end
                local arrow = control.chevron and "" or (control.open and "  ^" or "  v")
                row.Text = Utilities.RichText(title .. " · " .. caption .. arrow)
            elseif optionType == "color" then
                local arrow = control.chevron and "" or (control.open and "  ^" or "  v")
                row.Text = Utilities.RichText(
                    title .. " · " .. colorCaption(control.value) .. arrow
                )
                -- Keep the caption readable; the swatch carries the chosen color.
                row.BackgroundColor3 = MiniBlock.Theme.bgSoft
                if control.swatch then
                    control.swatch.BackgroundColor3 = control.value
                end
                if control.colorSync then
                    control.colorSync()
                end
            elseif optionType == "input" then
                row.Text = tostring(control.value == nil and "" or control.value)
            elseif optionType == "label" then
                row.Text = title
            elseif optionType == "divider" then
                row.Text = ""
            elseif optionType == "keybind" then
                row.Text = title
                    .. " · "
                    .. tostring(control.value or "—")
                    .. (control.listening and " …" or "")
            end
        end
        local function applyValue(value, fireCallback)
            if menu.destroyed or control.destroyed then
                return false
            end
            if booleanControl then
                updateToggle(control, value, fireCallback)
            else
                if optionType == "color" then
                    value = colorValue(value)
                    if not value then
                        return false
                    end
                end
                if control.multi then
                    local selected, seen = {}, {}
                    if type(value) == "table" then
                        for _, item in ipairs(value) do
                            local key = choiceKey(item)
                            if item ~= nil and not seen[key] then
                                selected[#selected + 1] = item
                                seen[key] = true
                            end
                        end
                    elseif value ~= nil then
                        selected[1] = value
                    end
                    if #selected == 0 and not control.allowNone and #(control.value or {}) > 0 then
                        return false
                    end
                    control.value = selected
                else
                    control.value = value
                end
                paintValue()
                if fireCallback then
                    Utilities.call(optionType .. "." .. name, option.Callback, control.value)
                end
            end
            if control.paintChoices then
                control.paintChoices()
            end
            return true
        end
        function control:Get()
            return self.value
        end
        function control:Set(value)
            return applyValue(value, true)
        end
        function control:ToggleChoice(value)
            if not self.multi then
                return self:Set(value)
            end
            local nextValues, removed = {}, false
            for _, selected in ipairs(self.value or {}) do
                if choiceKey(selected) == choiceKey(value) then
                    removed = true
                else
                    nextValues[#nextValues + 1] = selected
                end
            end
            if removed and not self.allowNone and #nextValues == 0 then
                return false
            end
            if not removed then
                nextValues[#nextValues + 1] = value
            end
            return self:Set(nextValues)
        end
        function control:Listen()
            if menu.destroyed or self.destroyed or self.listening then
                return false
            end
            self.listening = true
            paintValue()
            local connection
            connection = scope:Connect(UserInputService.InputBegan, function(input)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then
                    return
                end
                local key = tostring(input.KeyCode or ""):gsub("Enum%.KeyCode%.", "")
                if key == "" then
                    return
                end
                self.listening = false
                if connection and connection.Disconnect then
                    pcall(connection.Disconnect, connection)
                end
                self:Set(key)
            end)
            return true
        end

        function control:Refresh()
            if menu.destroyed or self.destroyed or self.editing then
                return false
            end
            if type(option.GetValue) == "function" then
                local ok, value = Utilities.call("control.get." .. name, option.GetValue)
                if ok then
                    return applyValue(value, false)
                end
            end
            if booleanControl then
                paintToggle(self)
            else
                paintValue()
            end
            return true
        end
        local initial = option.Default
        if optionType == "dropdown" then
            if control.multi then
                initial = option.Default or {}
            else
                initial = control.choices[1]
                for _, value in ipairs(control.choices) do
                    if value == option.Default then
                        initial = value
                        break
                    end
                end
            end
        elseif optionType == "color" then
            initial = colorValue(initial) or MiniBlock.Theme.accent
        end
        applyValue(initial, false)
        control:Refresh()
        if optionType == "input" then
            scope:Connect(row.Focused, function()
                control.editing = true
            end)
            scope:Connect(row.FocusLost, function(enter)
                control.editing = false
                if enter then
                    control:Set(row.Text)
                end
            end)
        elseif optionType == "color" then
            control.swatch = Utilities.create("Frame", {
                Name = "ColorSwatch",
                BorderSizePixel = 0,
                BackgroundColor3 = control.value,
                Size = UDim2.fromOffset(14, 14),
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -26, 0.5, 0),
                Parent = row,
            })
            Utilities.round(control.swatch, 3)
            local padding = row:FindFirstChildOfClass("UIPadding")
            if padding then
                padding.PaddingRight = UDim.new(0, 42)
            end
        end
        control.paintValue = paintValue

        if hasDetails then
            local detailButton = Utilities.create("TextButton", {
                Name = "Details_" .. index,
                Size = UDim2.new(0, 48, 0, itemHeight),
                Position = UDim2.new(1, -54, 0, y),
                BackgroundColor3 = MiniBlock.Theme.panel,
                BorderSizePixel = 1,
                BorderColor3 = MiniBlock.Theme.stroke,
                AutoButtonColor = false,
                Font = MiniBlock.Theme.fontSoft,
                TextSize = 11,
                TextColor3 = MiniBlock.Theme.text,
                Text = MiniBlock:T("settings"),
                Parent = parent,
            })
            control.detailButton = detailButton
            Utilities.surface(detailButton, "control")
            Utilities.feedback(detailButton, scope)
            Utilities.marquee(detailButton, scope)
            scope:Connect(detailButton.Activated, function()
                if not MiniBlock._OpenDetail then
                    return
                end
                local detail = MiniBlock._OpenDetail(option, detailButton)
                if detail and detailButton.Parent then
                    detailButton.Text = MiniBlock:T(detail.Visible and "hide" or "settings")
                end
            end)
        end

        if optionType == "dropdown" then
            local function containsChoice(value)
                for _, candidate in ipairs(control.choices) do
                    if choiceKey(candidate) == choiceKey(value) then
                        return true
                    end
                end
                return false
            end
            function control:SetOptions(options, source)
                if type(options) ~= "table" then
                    return false
                end
                local wasOpen, point = control.open, control.openPoint
                if wasOpen then
                    control:SetOpen(false)
                end
                control.optionsSource = source or options
                control.option.Options = source or options
                control.choices = options
                if control.multi then
                    local kept = {}
                    for _, value in ipairs(control.value or {}) do
                        if containsChoice(value) then
                            kept[#kept + 1] = value
                        end
                    end
                    control.value = kept
                elseif not containsChoice(control.value) then
                    control.value = options[1]
                end
                paintValue()
                if wasOpen then
                    control.refreshingOptions = true
                    control:SetOpen(true, point)
                    control.refreshingOptions = false
                end
                return true
            end
            function control:RefreshOptions()
                local source = control.optionsSource
                if type(source) ~= "function" then
                    return false
                end
                local ok, options = pcall(source, control)
                if not ok or type(options) ~= "table" then
                    return false
                end
                return control:SetOptions(options, source)
            end
        end

        if optionType == "dropdown" or optionType == "color" then
            function control:SetOpen(value, openPoint)
                if self.destroyed or menu.destroyed then
                    return false
                end
                value = value == true
                if
                    value
                    and not self.open
                    and not self.refreshingOptions
                    and type(control.optionsSource) == "function"
                then
                    self:RefreshOptions()
                end
                if value then
                    self.openPoint = openPoint
                end
                if self.open == value then
                    return value
                end
                if value and menu.openControl and menu.openControl ~= self then
                    menu.openControl:SetOpen(false)
                end
                self.open = value
                if not value then
                    local picker = self.picker
                    self.picker = nil
                    self.pickerItems = nil
                    self.colorSync = nil
                    self.pickerContent = nil
                    self.pickerHeader = nil
                    if self.pickerScope then
                        self.pickerScope:Destroy()
                        self.pickerScope = nil
                    end
                    if picker and picker.Parent then
                        picker:Destroy()
                    end
                    if menu.openControl == self then
                        menu.openControl = nil
                    end
                    if self.paintValue then
                        self.paintValue()
                    end
                    return false
                end

                menu.openControl = self
                self.pickerScope = Utilities.Scope()
                local choices = self.choices
                if optionType == "color" and #choices == 0 then
                    choices = {
                        MiniBlock.Theme.accent,
                        MiniBlock.Theme.accentWarm,
                        MiniBlock.Theme.danger,
                        MiniBlock.Theme.text,
                    }
                end
                local itemHeight =
                    math.max(MiniBlock.Config.ItemHeight, MiniBlock.Config.TextSize + 12)
                local width = math.clamp(row.AbsoluteSize.X, 160, 280)
                local visibleRows = math.min(#choices, 6)
                local listTop = optionType == "color" and COLOR_LIST_TOP or 0
                local contentHeight =
                    math.max(itemHeight + 8, listTop + visibleRows * (itemHeight + 2) + 8)
                local headerHeight = 28
                local panelHeight = headerHeight + contentHeight + 6
                local creator = self.openAnchor
                if not creator or not creator.Parent then
                    creator = row
                end
                local obstacle = creatorObstacle(creator)
                local x, y = floatingPosition(creator, openPoint, width, panelHeight, obstacle)
                local panel = Utilities.create("Frame", {
                    Name = "ChoicesWindow_" .. index,
                    Size = UDim2.fromOffset(width, panelHeight),
                    Position = UDim2.fromOffset(x, y),
                    BackgroundColor3 = MiniBlock.Theme.bg,
                    BackgroundTransparency = MiniBlock.Theme.panelTransparency,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    ZIndex = 80,
                    Parent = menu.frame.Parent,
                })
                Utilities.surface(panel, "window")
                local header = Utilities.create("TextButton", {
                    Name = "ChoicesHeader",
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundColor3 = MiniBlock.Theme.panel,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Font = MiniBlock.Theme.font,
                    TextSize = MiniBlock.Config.TextSize,
                    TextColor3 = MiniBlock.Theme.text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = Utilities.RichText(
                        Utilities.IconPrefix(
                            option.Icon,
                            option.NameKey and MiniBlock:T(option.NameKey) or name
                        )
                    ),
                    RichText = true,
                    Parent = panel,
                })
                local headerInset = 8
                local headerIcon = Utilities.CreateIcon(
                    header,
                    option.Icon,
                    math.max(12, MiniBlock.Config.TextSize + 2)
                )
                if headerIcon then
                    headerInset = 8 + math.max(12, MiniBlock.Config.TextSize + 2) + 6
                    headerIcon.Position = UDim2.new(0, 8 - headerInset, 0.5, 0)
                end
                Utilities.create("UIPadding", {
                    PaddingLeft = UDim.new(0, headerInset),
                    PaddingRight = UDim.new(0, 8),
                    Parent = header,
                })
                local content = Utilities.create("ScrollingFrame", {
                    Name = "ChoicesContent",
                    Size = UDim2.new(1, -8, 0, contentHeight),
                    Position = UDim2.fromOffset(4, headerHeight),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 3,
                    CanvasSize = UDim2.new(),
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    ClipsDescendants = true,
                    Parent = panel,
                })
                Utilities.draggable(panel, header, self.pickerScope)
                self.picker = panel
                self.pickerItems = {}
                self.pickerContent = content
                self.pickerHeader = header
                self.pickerListTop = 0
                if optionType == "color" then
                    self.pickerListTop = COLOR_LIST_TOP
                    local body = Utilities.create("Frame", {
                        Name = "ColorPickerBody",
                        Size = UDim2.new(1, -8, 0, COLOR_BODY_HEIGHT),
                        Position = UDim2.fromOffset(4, 4),
                        BackgroundTransparency = 1,
                        Parent = content,
                    })
                    local preview = Utilities.create("Frame", {
                        Name = "ColorPreview",
                        Size = UDim2.fromOffset(42, 42),
                        Position = UDim2.fromOffset(4, 4),
                        BackgroundColor3 = self.value,
                        BorderSizePixel = 0,
                        Parent = body,
                    })
                    Utilities.round(preview, 4)
                    Utilities.outline(preview)
                    local hex = Utilities.create("TextBox", {
                        Name = "HexInput",
                        Size = UDim2.fromOffset(102, 24),
                        Position = UDim2.fromOffset(56, 4),
                        BackgroundColor3 = MiniBlock.Theme.bgSoft,
                        BorderSizePixel = 0,
                        Font = MiniBlock.Theme.fontSoft,
                        TextSize = MiniBlock.Config.TextSize,
                        TextColor3 = MiniBlock.Theme.text,
                        Text = colorCaption(self.value),
                        PlaceholderText = "#RRGGBB",
                        ClearTextOnFocus = false,
                        Parent = body,
                    })
                    Utilities.round(hex, "control")
                    Utilities.surface(hex, "control")
                    local channels = {}
                    local function paintColor()
                        local color = self.value
                        preview.BackgroundColor3 = color
                        hex.Text = colorCaption(color)
                        for _, item in ipairs(channels) do
                            local component = color[item.channel]
                            item.fill.Size = UDim2.new(component, 0, 1, 0)
                            item.marker.Position = UDim2.new(component, 0, 0.5, 0)
                            item.value.Text = tostring(math.floor(component * 255 + 0.5))
                        end
                    end
                    self.colorSync = paintColor
                    local function setComponent(channel, component)
                        local color = self.value
                        local values = { R = color.R, G = color.G, B = color.B }
                        values[channel] = math.clamp(component, 0, 1)
                        local nextColor = Color3.fromRGB(
                            math.floor(values.R * 255 + 0.5),
                            math.floor(values.G * 255 + 0.5),
                            math.floor(values.B * 255 + 0.5)
                        )
                        self:Set(nextColor)
                    end
                    for index, channel in ipairs({ "R", "G", "B" }) do
                        local y = 40 + (index - 1) * 22
                        local label = Utilities.create("TextLabel", {
                            Name = channel .. "Label",
                            Size = UDim2.fromOffset(14, 14),
                            Position = UDim2.fromOffset(4, y),
                            BackgroundTransparency = 1,
                            Font = MiniBlock.Theme.fontSoft,
                            TextSize = 10,
                            TextColor3 = MiniBlock.Theme.subtext,
                            Text = channel,
                            Parent = body,
                        })
                        local track = Utilities.create("Frame", {
                            Name = channel .. "Track",
                            Size = UDim2.new(1, -70, 0, 12),
                            Position = UDim2.fromOffset(20, y + 2),
                            BackgroundColor3 = MiniBlock.Theme.bgSoft,
                            BorderSizePixel = 0,
                            Active = true,
                            Parent = body,
                        })
                        Utilities.round(track, "control")
                        local fill = Utilities.create("Frame", {
                            Name = "Fill",
                            Size = UDim2.new(0, 0, 1, 0),
                            BackgroundColor3 = MiniBlock.Theme.accent,
                            BorderSizePixel = 0,
                            Active = true,
                            Parent = track,
                        })
                        Utilities.round(fill, "control")
                        local marker = Utilities.create("Frame", {
                            Name = "Marker",
                            Size = UDim2.fromOffset(14, 14),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(0, 0, 0.5, 0),
                            BackgroundColor3 = MiniBlock.Theme.text,
                            BorderSizePixel = 0,
                            Parent = track,
                        })
                        Utilities.round(marker, 99)
                        Utilities.outline(marker)
                        local valueLabel = Utilities.create("TextLabel", {
                            Name = "Value",
                            Size = UDim2.fromOffset(28, 14),
                            Position = UDim2.new(1, -30, 0, y),
                            BackgroundTransparency = 1,
                            Font = MiniBlock.Theme.fontSoft,
                            TextSize = 10,
                            TextColor3 = MiniBlock.Theme.subtext,
                            TextXAlignment = Enum.TextXAlignment.Right,
                            Parent = body,
                        })
                        channels[#channels + 1] = {
                            channel = channel,
                            fill = fill,
                            marker = marker,
                            value = valueLabel,
                        }
                        local activeInput
                        local function apply(input)
                            if not track.Parent then
                                return
                            end
                            local x = input.Position.X - track.AbsolutePosition.X
                            setComponent(channel, x / math.max(1, track.AbsoluteSize.X))
                        end
                        self.pickerScope:Connect(track.InputBegan, function(input)
                            local kind = input.UserInputType
                            if
                                kind ~= Enum.UserInputType.MouseButton1
                                and kind ~= Enum.UserInputType.Touch
                            then
                                return
                            end
                            activeInput = input
                            apply(input)
                        end)
                        self.pickerScope:Connect(UserInputService.InputChanged, function(input)
                            if not activeInput then
                                return
                            end
                            if
                                input ~= activeInput
                                and not (
                                    activeInput.UserInputType == Enum.UserInputType.MouseButton1
                                    and input.UserInputType == Enum.UserInputType.MouseMovement
                                )
                            then
                                return
                            end
                            apply(input)
                        end)
                        self.pickerScope:Connect(UserInputService.InputEnded, function(input)
                            if not activeInput then
                                return
                            end
                            if
                                input == activeInput
                                or (
                                    activeInput.UserInputType == Enum.UserInputType.MouseButton1
                                    and input.UserInputType == Enum.UserInputType.MouseButton1
                                )
                            then
                                activeInput = nil
                            end
                        end)
                    end
                    self.pickerScope:Connect(hex.FocusLost, function(enter)
                        if not enter then
                            return
                        end
                        local parsed = colorValue(hex.Text)
                        if parsed then
                            self:Set(parsed)
                        else
                            hex.Text = colorCaption(self.value)
                        end
                    end)
                    paintColor()
                end
                for _, candidate in ipairs(choices) do
                    local chosen = candidate
                    if optionType == "color" then
                        chosen = colorValue(candidate)
                    end
                    if optionType ~= "color" or chosen then
                        local entry = Utilities.create("TextButton", {
                            Name = "Choice_" .. (#self.pickerItems + 1),
                            AutoButtonColor = false,
                            BorderSizePixel = 0,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            RichText = true,
                            Parent = content,
                        })
                        Utilities.create("UIPadding", {
                            PaddingLeft = UDim.new(0, 8),
                            PaddingRight = UDim.new(0, optionType == "color" and 30 or 28),
                            Parent = entry,
                        })
                        local item = { row = entry, value = chosen }
                        if optionType == "color" then
                            item.swatch = Utilities.create("Frame", {
                                Name = "Swatch",
                                BorderSizePixel = 0,
                                BackgroundColor3 = chosen,
                                Size = UDim2.fromOffset(16, 16),
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -8, 0.5, 0),
                                Parent = entry,
                            })
                            Utilities.round(item.swatch, 3)
                        else
                            item.checkBox = Utilities.create("Frame", {
                                Name = "Checkbox",
                                Size = UDim2.fromOffset(14, 14),
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -8, 0.5, 0),
                                BackgroundColor3 = MiniBlock.Theme.bgSoft,
                                BorderSizePixel = 0,
                                ZIndex = 2,
                                Parent = entry,
                            })
                            Utilities.round(item.checkBox, 3)
                            Utilities.outline(item.checkBox, MiniBlock.Theme.stroke)
                            item.check = Utilities.create("ImageLabel", {
                                Name = "Check",
                                Size = UDim2.fromOffset(10, 10),
                                AnchorPoint = Vector2.new(0.5, 0.5),
                                Position = UDim2.new(0.5, 0, 0.5, 0),
                                BackgroundTransparency = 1,
                                Image = "rbxassetid://93898873302694",
                                ImageColor3 = MiniBlock.Theme.text,
                                Visible = false,
                                ZIndex = 3,
                                Parent = item.checkBox,
                            })
                        end
                        self.pickerItems[#self.pickerItems + 1] = item
                        Utilities.round(entry, "control")
                        Utilities.feedback(entry, self.pickerScope)
                        Utilities.marquee(entry, self.pickerScope)
                        Utilities.press(entry, self.pickerScope, function()
                            if self.multi then
                                self:ToggleChoice(chosen)
                            else
                                self:Set(chosen)
                            end
                        end)
                    end
                end
                self.pickerScope:Connect(menu.frame:GetPropertyChangedSignal("Visible"), function()
                    if not menu.frame.Visible then
                        self:SetOpen(false)
                    end
                end)
                self.pickerScope:Connect(panel.Destroying, function()
                    if self.picker == panel then
                        local pickerScope = self.pickerScope
                        self.picker = nil
                        self.pickerItems = nil
                        self.pickerScope = nil
                        self.open = false
                        if pickerScope then
                            pcall(pickerScope.Destroy, pickerScope)
                        end
                        if menu.openControl == self then
                            menu.openControl = nil
                        end
                        if self.paintValue then
                            self.paintValue()
                        end
                    end
                end)
                self.paintChoices()
                Utilities.clampToViewport(panel)
                if self.paintValue then
                    self.paintValue()
                end
                return true
            end
            function control.paintChoices()
                if not control.picker then
                    return
                end
                local theme = MiniBlock.Theme
                local height = math.max(MiniBlock.Config.ItemHeight, MiniBlock.Config.TextSize + 12)
                local listTop = control.pickerListTop or 0
                Utilities.surface(control.picker, "window")
                control.picker.BackgroundColor3 = theme.bg
                control.picker.BackgroundTransparency = theme.panelTransparency
                control.pickerHeader.TextColor3, control.pickerHeader.Font = theme.text, theme.font
                control.pickerHeader.BackgroundColor3 = theme.panel
                for pos, item in ipairs(control.pickerItems) do
                    local selected = choiceSelected(item.value)
                    if optionType == "color" then
                        selected = item.value.R == control.value.R
                            and item.value.G == control.value.G
                            and item.value.B == control.value.B
                    end
                    item.row.Size = UDim2.new(1, -8, 0, height)
                    item.row.Position = UDim2.fromOffset(4, listTop + 4 + (pos - 1) * (height + 2))
                    item.row.BackgroundColor3 = selected and theme.bgSoft or theme.panel
                    item.row.TextColor3, item.row.Font, item.row.TextSize =
                        selected and theme.accent or theme.text,
                        theme.fontSoft,
                        MiniBlock.Config.TextSize
                    if item.check then
                        item.checkBox.BackgroundColor3 = selected and theme.accent or theme.bgSoft
                        local checkboxStroke = item.checkBox:FindFirstChildOfClass("UIStroke")
                        if checkboxStroke then
                            checkboxStroke.Color = selected and theme.accent or theme.stroke
                        end
                        item.check.Visible = selected
                        item.check.ImageColor3 = selected and theme.text or theme.accent
                    end
                    item.row.Text = Utilities.RichText(
                        optionType == "color" and colorCaption(item.value)
                            or choiceLabel(item.value)
                    )
                end
                local contentHeight =
                    math.max(height + 8, listTop + 8 + #control.pickerItems * (height + 2))
                local maxVisible = optionType == "color" and 300 or 240
                local visibleContent = math.min(contentHeight, maxVisible)
                control.pickerContent.CanvasSize = UDim2.fromOffset(0, contentHeight)
                control.picker.Size =
                    UDim2.fromOffset(control.picker.Size.X.Offset, 28 + visibleContent + 6)
                control.pickerContent.Size = UDim2.new(1, -8, 0, visibleContent)
                Utilities.clampToViewport(control.picker)
            end
            scope:AddCleanup(function()
                if control.pickerScope then
                    control.pickerScope:Destroy()
                    control.pickerScope = nil
                end
                if control.picker then
                    control.picker:Destroy()
                    control.picker = nil
                end
                if menu.openControl == control then
                    menu.openControl = nil
                end
                control.open = false
            end)
        end

        if optionType ~= "input" and optionType ~= "label" and optionType ~= "divider" then
            Utilities.press(row, scope, function()
                if booleanControl then
                    updateToggle(control, not control.value, true)
                elseif optionType == "button" then
                    if
                        hasDetails
                        and type(option.Callback) ~= "function"
                        and MiniBlock._OpenDetail
                    then
                        MiniBlock._OpenDetail(option, control.detailButton)
                    else
                        task.spawn(function()
                            Utilities.call("button." .. name, option.Callback)
                        end)
                    end
                elseif optionType == "submenu" then
                    activateSubmenu(control)
                elseif optionType == "dropdown" or optionType == "color" then
                    control.openAnchor = row
                    control:SetOpen(not control.open, control.lastPointer)
                elseif optionType == "keybind" then
                    control:Listen()
                end
            end, PINNABLE[optionType] and function()
                pinControl(menu, control)
            end or nil)
        end
        function control:Destroy()
            if self.destroyed then
                return
            end
            self.destroyed = true
            unpinControl(self)
            if MiniBlock._CloseDetail then
                pcall(MiniBlock._CloseDetail, option)
            end
            if menu.controls[name] == self then
                menu.controls[name] = nil
                for pos, item in ipairs(menu.optionRefs) do
                    if item.name == name then
                        table.remove(menu.optionRefs, pos)
                        break
                    end
                end
                menu.optionCount = math.max(0, menu.optionCount - 1)
            end
            if optionType == "toggle" then
                syncFeatureStatus(self, false)
            end
            scope:Destroy()
            if self.detailButton and self.detailButton.Parent then
                self.detailButton:Destroy()
            end
            if self.inputLabel and self.inputLabel.Parent then
                self.inputLabel:Destroy()
            end
            if row.Parent then
                row:Destroy()
            end
            if not menu.destroyed then
                layoutMenu(menu)
            end
        end
        scope:Connect(row.Destroying, function()
            control:Destroy()
        end)
        control.index = index
        return control, name
    end

    layoutMenu = function(menu)
        if not menu.frame or not menu.frame.Parent then
            return
        end
        local viewport, scale, width, maxHeight, rowHeight = dimensions()
        local headerHeight = MiniBlock.Config.HeaderHeight
        local padding, gap = MiniBlock.Config.WindowPadding, MiniBlock.Config.ItemSpacing
        -- Large type grows a row instead of clipping its caption or state badge.
        rowHeight = math.max(rowHeight, MiniBlock.Config.TextSize + 16)
        width = math.min(width, math.max(1, viewport.X / scale - 12))
        local detailHeight = math.max(24, MiniBlock.Config.TextSize + 10)
        local detailWidth = math.max(48, MiniBlock.Config.TextSize * 3.8)
        local function needsStack(control)
            return control
                and control.detailButton
                and width - padding * 2 - detailWidth - gap
                    < math.max(112, MiniBlock.Config.TextSize * 8)
        end
        local contentHeight = padding * 2
        for _, item in ipairs(menu.optionRefs) do
            local control = menu.controls[item.name]
            if control then
                control:Refresh()
            end
            contentHeight = contentHeight + rowHeight + gap
            if control and control.inputLabel then
                contentHeight = contentHeight + MiniBlock.Config.TextSize + 8
            end
            if needsStack(control) then
                contentHeight = contentHeight + detailHeight + gap
            end
        end
        if menu.optionCount > 0 then
            contentHeight = contentHeight - gap
        end
        -- UICorner does not mask descendants. End the scrolling rectangle
        -- above the curved bottom edge rather than letting tiles bleed through.
        local bottomInset = MiniBlock.Config.CornerRadius
        local visibleHeight =
            math.min(contentHeight, math.max(1, maxHeight - headerHeight - bottomInset))
        local height = menu.expanded and headerHeight + visibleHeight + bottomInset or headerHeight
        menu.frame.Size = UDim2.fromOffset(width, height)
        menu.frame.BackgroundTransparency = MiniBlock.Theme.panelTransparency
        menu.frame.BackgroundColor3, menu.frame.BorderColor3 =
            MiniBlock.Theme.bg, MiniBlock.Theme.stroke
        menu.header.BackgroundColor3 = MiniBlock.Theme.panel
        menu.header.BackgroundTransparency = 1
        local baseTitle = menu.config.TitleKey and MiniBlock:T(menu.config.TitleKey) or menu.title
        local headerIconData = Utilities.ResolveIcon(menu.config.Icon)
        local headerIconSize = math.max(12, headerHeight - 12)
        if headerIconData and headerIconData.image then
            menu.headerIcon.Visible = true
            menu.headerIcon.Image = headerIconData.image
            if headerIconData.rectSize then
                menu.headerIcon.ImageRectSize = headerIconData.rectSize
            end
            if headerIconData.rectPosition then
                menu.headerIcon.ImageRectOffset = headerIconData.rectPosition
            end
            menu.headerIcon.Size = UDim2.fromOffset(headerIconSize, headerIconSize)
            local headerPaddingLeft = padding + 2 + headerIconSize + 6
            menu.headerPadding.PaddingLeft = UDim.new(0, headerPaddingLeft)
            menu.headerIcon.Position = UDim2.fromOffset(
                padding + 2 - headerPaddingLeft,
                math.floor((headerHeight - headerIconSize) / 2)
            )
            menu.header.Text = baseTitle
        else
            menu.headerIcon.Visible = false
            menu.header.Text = Utilities.RichText(Utilities.IconText(menu.config.Icon, baseTitle))
            menu.headerPadding.PaddingLeft = UDim.new(0, padding + 2)
        end
        menu.header.TextSize = MiniBlock.Config.TextSize + 1
        menu.headerPadding.PaddingRight = UDim.new(0, padding + 24)
        menu.collapseMark.Text = menu.expanded and "−" or "+"
        menu.collapseMark.TextColor3, menu.collapseMark.TextSize =
            MiniBlock.Theme.subtext, MiniBlock.Config.TextSize + 3
        menu.collapseMark.Position = UDim2.new(1, -padding - 18, 0, 0)
        menu.collapseMark.Size = UDim2.fromOffset(18, headerHeight)
        menu.content.ScrollBarImageColor3 = MiniBlock.Theme.accent
        menu.header.Size = UDim2.new(1, 0, 0, headerHeight)
        menu.content.Position = UDim2.new(0, 0, 0, headerHeight)
        menu.content.Size = UDim2.new(1, 0, 0, menu.expanded and visibleHeight or 0)
        menu.content.CanvasSize = UDim2.new(0, 0, 0, contentHeight)
        local cursor = padding
        for _, item in ipairs(menu.optionRefs) do
            local control = menu.controls[item.name]
            local y = cursor
            if control and control.inputLabel and control.inputLabel.Parent then
                local labelHeight = MiniBlock.Config.TextSize + 4
                control.inputLabel.Position = UDim2.fromOffset(padding, y)
                control.inputLabel.Size = UDim2.new(1, -padding * 2, 0, labelHeight)
                control.inputLabel.TextSize = MiniBlock.Config.TextSize
                control.inputLabel.Font = MiniBlock.Theme.fontSoft
                y = y + labelHeight + 4
            end
            -- Let narrow windows devote the whole row to the name. A small
            -- details row below avoids squeezing a state badge into the caption.
            local stacked = needsStack(control)
            if control and control.row and control.row.Parent then
                control.row.Size = UDim2.new(
                    1,
                    -padding * 2 - (control.detailButton and not stacked and detailWidth + gap or 0),
                    0,
                    rowHeight
                )
                control.row.Position = UDim2.new(0, padding, 0, y)
                control.row.TextSize = MiniBlock.Config.TextSize
                control.row.BorderColor3 = MiniBlock.Theme.stroke
                if control.option.Type == "toggle" or control.option.Type == "checkbox" then
                    paintToggle(control)
                elseif control.option.Type == "color" or control.option.Type == "dropdown" then
                    control.paintValue()
                elseif control.option.Type ~= "input" then
                    control.row.Text = Utilities.RichText(
                        Utilities.IconPrefix(
                            control.option.Icon,
                            control.option.NameKey and MiniBlock:T(control.option.NameKey)
                                or control.name
                        )
                    )
                end
            end
            if control and control.detailButton and control.detailButton.Parent then
                control.detailButton.BackgroundColor3, control.detailButton.BorderColor3 =
                    MiniBlock.Theme.panel, MiniBlock.Theme.stroke
                control.detailButton.TextColor3 = MiniBlock.Theme.text
                control.detailButton.TextSize = math.max(10, MiniBlock.Config.TextSize - 1)
                control.detailButton.Size = stacked and UDim2.new(1, -padding * 2, 0, detailHeight)
                    or UDim2.fromOffset(detailWidth, rowHeight)
                control.detailButton.Position = stacked
                        and UDim2.fromOffset(padding, y + rowHeight + gap)
                    or UDim2.new(1, -padding - detailWidth, 0, y)
            end
            cursor = y + rowHeight + gap + (stacked and detailHeight + gap or 0)
        end
        Utilities.clampToViewport(menu.frame)
    end

    local function overlapArea(ax, ay, aw, ah, bx, by, bw, bh)
        local width = math.min(ax + aw, bx + bw) - math.max(ax, bx)
        local height = math.min(ay + ah, by + bh) - math.max(ay, by)
        if width <= 0 or height <= 0 then
            return 0
        end
        return width * height
    end

    local function adaptiveMenuPosition(width, rowHeight)
        local viewport = Utilities.canvasSize()
        local margin, gap, top = 8, 8, 52
        local height = rowHeight + 2
        local columns =
            math.max(1, math.min(4, math.floor((viewport.X - margin * 2 + gap) / (width + gap))))
        local rows = math.max(1, math.floor((viewport.Y - top - margin) / (height + gap)))
        local existing = {}
        for _, other in pairs(MiniBlock.menus or {}) do
            local frame = not other.destroyed and other.frame
            if frame and frame.Parent and frame.Visible ~= false then
                existing[#existing + 1] = {
                    x = frame.Position.X.Offset,
                    y = frame.Position.Y.Offset,
                    w = frame.Size.X.Offset,
                    h = frame.Size.Y.Offset,
                }
            end
        end
        local bestX, bestY, bestArea = margin, top, math.huge
        for row = 0, rows - 1 do
            for column = 0, columns - 1 do
                local x = margin + column * (width + gap)
                local y = top + row * (height + gap)
                local area = 0
                for _, rect in ipairs(existing) do
                    area = area + overlapArea(x, y, width, height, rect.x, rect.y, rect.w, rect.h)
                end
                if area == 0 then
                    return x, y
                end
                if area < bestArea then
                    bestX, bestY, bestArea = x, y, area
                end
            end
        end
        return bestX, bestY
    end

    function MiniBlock:Menu(title, options, config)
        if self._destroying or self._destroyed then
            return nil
        end
        if not self._gui or not self._gui.Parent then
            if not self:Init() then
                return nil
            end
        end
        if type(options) ~= "table" then
            return nil
        end
        config = type(config) == "table" and config or {}
        local menuTitle = safeTitle(title)
        local menuId = safeTitle(config.Id or menuTitle)
        if type(config.Title) == "string" and config.Title ~= "" then
            menuTitle = safeTitle(config.Title)
        end
        if self.menus[menuId] then
            self.menus[menuId]:Destroy()
        end
        menuCounter = menuCounter + 1
        local _, _, width, _, rowHeight = dimensions()
        local viewport = Utilities.canvasSize()
        local positions = self.Config.MenuPositions or {}
        local saved = positions[menuId]
        local x = type(saved) == "table" and tonumber(saved.x) or nil
        local y = type(saved) == "table" and tonumber(saved.y) or nil
        if x == nil or y == nil or x ~= x or y ~= y then
            x, y = adaptiveMenuPosition(width, rowHeight)
        end
        x = x or (12 + ((menuCounter - 1) % 3) * 14)
        y = y or (54 + ((menuCounter - 1) % 5) * 34)
        if config.anchor and config.anchor.Parent then
            local point = Utilities.toCanvas(
                config.anchor.AbsolutePosition + Vector2.new(config.anchor.AbsoluteSize.X, 0)
            )
            x, y = point.X + 8, point.Y
        end
        x = math.clamp(x or 12, 4, math.max(4, viewport.X - width - 4))
        y = math.clamp(y or 54, 40, math.max(40, viewport.Y - rowHeight - 6))
        local frame = Utilities.create("Frame", {
            Name = "MiniBlockWindow_" .. menuId,
            Size = UDim2.fromOffset(width, rowHeight + 2),
            Position = UDim2.fromOffset(x, y),
            BackgroundColor3 = MiniBlock.Theme.bg,
            BackgroundTransparency = MiniBlock.Theme.panelTransparency,
            BorderSizePixel = 1,
            BorderColor3 = MiniBlock.Theme.stroke,
            ClipsDescendants = true,
            Parent = self._canvas,
        })
        local header = Utilities.create("TextButton", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, rowHeight + 2),
            BackgroundColor3 = MiniBlock.Theme.panel,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = MiniBlock.Theme.font,
            TextSize = math.clamp(rowHeight * 0.42, 11, 15),
            TextColor3 = MiniBlock.Theme.text,
            Text = Utilities.IconText(config.Icon, menuTitle),
            RichText = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = frame,
        })
        Utilities.surface(frame, "window")
        Utilities.round(header, "window")
        Utilities.theme(header, "text")
        local headerPadding = Utilities.create(
            "UIPadding",
            { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 32), Parent = header }
        )
        local headerIcon = Utilities.create("ImageLabel", {
            Name = "HeaderIcon",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = false,
            Parent = header,
        })
        Utilities.theme(headerIcon, "icon")
        local collapseMark = Utilities.create("TextLabel", {
            Name = "CollapseMark",
            BackgroundTransparency = 1,
            Text = "+",
            TextColor3 = MiniBlock.Theme.subtext,
            Font = MiniBlock.Theme.font,
            TextSize = 16,
            Parent = frame,
        })
        local content = Utilities.create("ScrollingFrame", {
            Name = "Content",
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.new(0, 0, 0, rowHeight + 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = false,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = MiniBlock.Theme.accent,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = frame,
        })
        local scope = Utilities.Scope()
        Utilities.marquee(header, scope)
        local menu = {
            id = menuId,
            title = menuTitle,
            frame = frame,
            header = header,
            content = content,
            headerPadding = headerPadding,
            headerIcon = headerIcon,
            collapseMark = collapseMark,
            children = {},
            controls = {},
            optionRefs = {},
            optionCount = 0,
            expanded = false,
            destroyed = false,
            scope = scope,
            config = config,
        }
        for index, option in ipairs(options) do
            if type(option) == "table" then
                local name = safeTitle(option.Name or ("Option" .. index))
                if not menu.controls[name] then
                    local control = buildOption(menu, option, index, content)
                    menu.controls[name] = control
                    menu.optionRefs[#menu.optionRefs + 1] = { option = option, name = name }
                    menu.optionCount = menu.optionCount + 1
                end
            end
        end
        function menu:Pin(name)
            local control = self.controls[name]
            return control and pinControl(self, control) or false
        end
        function menu:Unpin(name)
            local control = self.controls[name]
            return control and unpinControl(control) or false
        end
        local function hideDescendants(target)
            for _, child in pairs(target.children) do
                if not child.destroyed then
                    child:Show(false)
                end
            end
        end

        function menu:Toggle()
            if self.destroyed then
                return
            end
            local previous = self.frame.Size
            self.expanded = not self.expanded
            -- Collapsing only folds the parent content. Child windows opened
            -- from its buttons stay where the user placed them.
            self.content.Visible = self.expanded
            layoutMenu(self)
            local target = self.frame.Size
            self.frame.Size = previous
            Utilities.tween(self.scope, self.frame, MiniBlock.Theme.glideIn, { Size = target })
        end
        function menu:Layout()
            if self.destroyed then
                return
            end
            layoutMenu(self)
        end
        function menu:Show(value)
            if self.destroyed then
                return
            end
            if value == false then
                if self.openControl then
                    self.openControl:SetOpen(false)
                end
                if MiniBlock._CloseDetail then
                    for _, item in ipairs(self.optionRefs) do
                        pcall(MiniBlock._CloseDetail, item.option)
                    end
                end
                hideDescendants(self)
            end
            self.frame.Visible = value ~= false
        end
        function menu:SetPosition(px, py)
            if self.destroyed then
                return
            end
            self.frame.Position = UDim2.fromOffset(tonumber(px) or 4, tonumber(py) or 40)
            Utilities.clampToViewport(self.frame)
            if MiniBlock.SaveSettings and not config.isPopup then
                MiniBlock.Config.MenuPositions = MiniBlock.Config.MenuPositions or {}
                MiniBlock.Config.MenuPositions[menuId] =
                    { x = self.frame.Position.X.Offset, y = self.frame.Position.Y.Offset }
                MiniBlock:SaveSettings()
            end
        end
        function menu:Get(name)
            local control = self.controls[name]
            return control and control:Get()
        end
        function menu:Set(name, value)
            local control = self.controls[name]
            return control and control:Set(value) or false
        end
        function menu:SetOptions(name, options)
            local control = self.controls[name]
            return control ~= nil and control.SetOptions ~= nil and control:SetOptions(options)
                or false
        end
        function menu:RefreshOptions(name)
            local control = self.controls[name]
            return control ~= nil and control.RefreshOptions ~= nil and control:RefreshOptions()
                or false
        end
        function menu:Destroy(alreadyDestroying)
            if self.destroyed then
                return
            end
            self.destroyed = true
            for _, child in pairs(self.children) do
                pcall(function()
                    child:Destroy()
                end)
            end
            for _, item in ipairs(self.optionRefs) do
                if MiniBlock._CloseDetail then
                    pcall(MiniBlock._CloseDetail, item.option)
                end
                local control = self.controls[item.name]
                if control then
                    unpinControl(control)
                end
                if control and control.option.Type == "toggle" then
                    syncFeatureStatus(control, false)
                end
            end
            self.scope:Destroy()
            if MiniBlock.menus[self.id] == self then
                MiniBlock.menus[self.id] = nil
            end
            if config.parentMenu and config.parentMenu.children[self.title] == self then
                config.parentMenu.children[self.title] = nil
            end
            if not alreadyDestroying and frame.Parent then
                frame:Destroy()
            end
        end
        scope:Connect(frame.Destroying, function()
            menu:Destroy(true)
        end)
        scope:Connect(header.Activated, function()
            if menu.dragState and menu.dragState.moved then
                menu.dragState.moved = false
                return
            end
            menu:Toggle()
        end)
        menu.dragState = Utilities.draggable(frame, header, scope, {
            onEnd = function(position)
                Utilities.clampToViewport(frame)
                if config.isPopup then
                    return
                end
                MiniBlock.Config.MenuPositions = MiniBlock.Config.MenuPositions or {}
                MiniBlock.Config.MenuPositions[menuId] =
                    { x = position.X.Offset, y = position.Y.Offset }
                if MiniBlock.SaveSettings then
                    MiniBlock:SaveSettings()
                end
            end,
        })
        self.menus[menuId] = menu
        layoutMenu(menu)
        return menu
    end

    function MiniBlock:GetMenu(idOrTitle)
        local key = safeTitle(idOrTitle)
        local menu = self.menus[key]
        if menu and not menu.destroyed then
            return menu
        end
        for _, candidate in pairs(self.menus) do
            if not candidate.destroyed and candidate.title == key then
                return candidate
            end
        end
        return nil
    end

    function MiniBlock:DestroyMenu(idOrTitle)
        local menu = self:GetMenu(idOrTitle)
        if not menu then
            return false
        end
        menu:Destroy()
        return true
    end

    function MiniBlock:RichText(text, options)
        return self.U.RichText(text, options)
    end

    function MiniBlock:ColorText(text, color)
        return self.U.ColorText(text, color)
    end

    function MiniBlock:ListMenus()
        local list = {}
        for _, menu in pairs(self.menus) do
            if not menu.destroyed then
                list[#list + 1] = menu
            end
        end
        table.sort(list, function(left, right)
            return tostring(left.id) < tostring(right.id)
        end)
        return list
    end

    function MiniBlock:Dialog(spec)
        spec = type(spec) == "table" and spec or {}
        if not self._gui or not self._gui.Parent then
            if not self:Init() then
                return nil
            end
        end
        if self._dialog then
            self._dialog:Close()
        end
        if self._confirmDialog then
            self._confirmDialog:Close()
        end
        if self._canvas then
            for _, child in ipairs(self._canvas:GetChildren()) do
                if child.Name == "DialogOverlay" then
                    child:Destroy()
                end
            end
        end
        local canvas = Utilities.canvasSize()
        local width = math.clamp(
            tonumber(spec.Width) or 360,
            math.min(240, canvas.X - 24),
            math.min(460, canvas.X - 24)
        )
        local messageText = tostring(spec.Message or "")
        local inputSpecs = type(spec.Inputs) == "table" and spec.Inputs or {}
        local codeSpec = type(spec.Code) == "table" and spec.Code or nil
        local codeText = type(spec.Code) == "string" and spec.Code
            or (codeSpec and tostring(codeSpec.Text or ""))
        local hasCode = codeText ~= nil and codeText ~= ""
        local codeHeight = hasCode
                and math.clamp(tonumber(codeSpec and codeSpec.Height) or 82, 52, 180)
            or 0
        local inputHeight = 0
        for _, input in ipairs(inputSpecs) do
            inputHeight = inputHeight + (input.Multiline and 74 or 48)
        end
        local messageHeight = 0
        if messageText ~= "" then
            local messageWidth = measureText(
                Utilities.PlainText(messageText),
                self.Config.TextSize,
                self.Theme.fontSoft
            )
            local wrapWidth = math.max(1, width - 28)
            local messageLines = math.max(1, math.ceil(messageWidth / wrapWidth))
            messageHeight = math.clamp(messageLines * (self.Config.TextSize + 4) + 8, 42, 96)
        end
        local bodyContent = messageHeight + inputHeight + (hasCode and codeHeight + 8 or 0)
        local panelHeight = math.clamp(
            tonumber(spec.Height) or (54 + bodyContent + 50),
            180,
            math.max(180, canvas.Y - 24)
        )
        local overlay = Utilities.create("Frame", {
            Name = "DialogOverlay",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Active = true,
            ZIndex = 900,
            Parent = self._canvas,
        })
        local panel = Utilities.create("Frame", {
            Name = spec.Name or "DialogPanel",
            Size = UDim2.fromOffset(width, panelHeight),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BackgroundColor3 = self.Theme.bg,
            BackgroundTransparency = self.Theme.panelTransparency,
            BorderSizePixel = 0,
            ZIndex = 901,
            Parent = overlay,
        })
        Utilities.surface(panel, "window")
        local icon = Utilities.CreateIcon(
            panel,
            spec.Icon or "lucide:warning",
            math.max(16, self.Config.TextSize + 8)
        )
        if icon then
            icon.Position = UDim2.fromOffset(14, 22)
        end
        local title = Utilities.create("TextLabel", {
            Name = "DialogTitle",
            Size = UDim2.new(1, icon and -92 or -52, 0, 24),
            Position = UDim2.fromOffset(icon and 44 or 14, 10),
            BackgroundTransparency = 1,
            Font = self.Theme.font,
            TextSize = self.Config.TextSize + 2,
            TextColor3 = self.Theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            RichText = true,
            Text = Utilities.RichText(tostring(spec.Title or self:T("confirm_title"))),
            ZIndex = 902,
            Parent = panel,
        })
        local bodyHeight = math.max(1, panelHeight - 54 - 46)
        local dialogScope = Utilities.Scope()
        local closeDialog
        local closeButton = Utilities.create("TextButton", {
            Name = "DialogClose",
            Size = UDim2.fromOffset(28, 28),
            Position = UDim2.new(1, -38, 0, 8),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Active = true,
            ZIndex = 1000,
            Parent = panel,
        })
        local closeIcon = Utilities.CreateIcon(closeButton, "lucide:x", 16)
        if closeIcon then
            closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
            closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
            closeIcon.ZIndex = 1001
            closeIcon.Active = false
            closeIcon.Selectable = false
        end
        Utilities.press(closeButton, dialogScope, function()
            if closeDialog then
                closeDialog()
            end
        end)
        local body = Utilities.create("ScrollingFrame", {
            Name = "DialogBody",
            Size = UDim2.new(1, -20, 0, bodyHeight),
            Position = UDim2.fromOffset(10, 48),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 8,
            ScrollBarImageColor3 = self.Theme.accent,
            ScrollingEnabled = true,
            Active = true,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true,
            ZIndex = 902,
            Parent = panel,
        })
        local y = 0
        local messageLabel
        if messageText ~= "" then
            messageLabel = Utilities.create("TextLabel", {
                Name = "DialogMessage",
                Size = UDim2.new(1, -4, 0, messageHeight - 6),
                Position = UDim2.fromOffset(2, y),
                BackgroundTransparency = 1,
                Font = self.Theme.fontSoft,
                TextSize = self.Config.TextSize,
                TextColor3 = self.Theme.subtext,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                RichText = true,
                Text = Utilities.RichText(messageText),
                ZIndex = 903,
                Parent = body,
            })
            y = y + messageHeight
        end
        local inputs, inputLabels = {}, {}
        for index, input in ipairs(inputSpecs) do
            local name = tostring(input.Name or ("Input" .. index))
            local label = Utilities.create("TextLabel", {
                Name = "DialogInputLabel_" .. index,
                Size = UDim2.new(1, -4, 0, 16),
                Position = UDim2.fromOffset(2, y),
                BackgroundTransparency = 1,
                Font = self.Theme.fontSoft,
                TextSize = self.Config.TextSize,
                TextColor3 = self.Theme.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = Utilities.RichText(
                    tostring(input.Label or input.Name or ("Input " .. index))
                ),
                RichText = true,
                ZIndex = 903,
                Parent = body,
            })
            local inputHeightValue = input.Multiline and 54 or 26
            local box = Utilities.create("TextBox", {
                Name = "DialogInput_" .. index,
                Size = UDim2.new(1, -4, 0, inputHeightValue),
                Position = UDim2.fromOffset(2, y + 18),
                BackgroundColor3 = self.Theme.bgSoft,
                BorderSizePixel = 0,
                Font = self.Theme.fontSoft,
                TextSize = self.Config.TextSize,
                TextColor3 = self.Theme.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = input.Multiline and Enum.TextYAlignment.Top
                    or Enum.TextYAlignment.Center,
                TextWrapped = input.Multiline == true,
                MultiLine = input.Multiline == true,
                ClearTextOnFocus = false,
                PlaceholderText = tostring(input.Placeholder or ""),
                Text = tostring(input.Default or ""),
                ZIndex = 903,
                Parent = body,
            })
            Utilities.create("UIPadding", {
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                Parent = box,
            })
            Utilities.round(box, "control")
            Utilities.surface(box, "control")
            inputs[name] = box
            inputLabels[name] = label
            y = y + (input.Multiline and 74 or 48) + 8
        end
        if hasCode then
            local codeBox = Utilities.create("Frame", {
                Name = "DialogCode",
                Size = UDim2.new(1, -4, 0, codeHeight),
                Position = UDim2.fromOffset(2, y),
                BackgroundColor3 = self.Theme.bgSoft,
                BorderSizePixel = 0,
                ZIndex = 903,
                Parent = body,
            })
            Utilities.round(codeBox, "control")
            Utilities.surface(codeBox, "control")
            local codeTextSize = math.max(10, self.Config.TextSize - 1)
            local codeLines = 1
            for _ in codeText:gmatch("\n") do
                codeLines = codeLines + 1
            end
            codeLines = codeLines + math.floor(#codeText / 42)
            local codeScroll = Utilities.create("ScrollingFrame", {
                Name = "CodeScroll",
                Size = UDim2.new(1, -36, 1, -10),
                Position = UDim2.fromOffset(4, 5),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = self.Theme.accent,
                CanvasSize = UDim2.fromOffset(0, codeLines * (codeTextSize + 4) + 8),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                ClipsDescendants = true,
                ZIndex = 904,
                Parent = codeBox,
            })
            local codeLabel = Utilities.create("TextLabel", {
                Name = "CodeText",
                Size = UDim2.new(1, -8, 0, codeLines * (codeTextSize + 4) + 8),
                Position = UDim2.fromOffset(2, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Code,
                TextSize = codeTextSize,
                TextColor3 = self.Theme.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Text = codeText,
                ZIndex = 905,
                Parent = codeScroll,
            })
            if codeSpec and codeSpec.Copyable == false then
                codeLabel.Size = UDim2.new(1, -14, 1, -10)
            else
                local copyIcon = Utilities.CreateIcon(codeBox, "lucide:copy", 14)
                if copyIcon then
                    copyIcon.Position = UDim2.new(1, -21, 0, 6)
                end
                local copyButton = Utilities.create("TextButton", {
                    Name = "CopyCode",
                    Size = UDim2.fromOffset(28, 28),
                    Position = UDim2.new(1, -32, 0, 2),
                    BackgroundTransparency = 1,
                    Text = "",
                    Active = true,
                    ZIndex = 906,
                    Parent = codeBox,
                })
                local copyScope = dialogScope
                Utilities.press(copyButton, copyScope, function()
                    local copy = setclipboard or toclipboard
                    if type(copy) == "function" then
                        pcall(copy, codeText)
                    end
                    self:Notify(self:T("copy"), self:T("copied"), true, {
                        Key = "dialog-code-copied",
                        Icon = "lucide:copy",
                    })
                end)
            end
            y = y + codeHeight + 12
        end
        body.CanvasSize = UDim2.fromOffset(0, math.max(y, bodyHeight))
        local buttons = type(spec.Buttons) == "table" and spec.Buttons or {}
        local handle = { Frame = panel, Overlay = overlay, Values = inputs, Body = body }
        local function values()
            local result = {}
            for name, box in pairs(inputs) do
                result[name] = box.Text
            end
            return result
        end
        local closed = false
        local function close()
            if closed then
                return
            end
            closed = true
            if self._dialog == handle then
                self._dialog = nil
            end
            if self._confirmDialog == handle then
                self._confirmDialog = nil
            end
            if overlay.Parent then
                overlay:Destroy()
            end
        end
        closeDialog = function()
            close()
        end
        local buttonMap = {}
        local function buttonAction(buttonSpec)
            local ok, result = Utilities.call("dialog.button", buttonSpec.Callback, values())
            if (not ok or result ~= false) and buttonSpec.Close ~= false then
                close()
            end
        end
        local buttonWidth =
            math.min(96, math.floor((width - 28 - (#buttons - 1) * 8) / math.max(1, #buttons)))
        local buttonHeight = 30
        for index, buttonSpec in ipairs(buttons) do
            local button = Utilities.create("TextButton", {
                Name = buttonSpec.Name or ("DialogButton_" .. index),
                Size = UDim2.fromOffset(buttonWidth, buttonHeight),
                Position = UDim2.new(
                    1,
                    -14 - (#buttons - index + 1) * (buttonWidth + 8) + 8,
                    1,
                    -40
                ),
                BackgroundColor3 = buttonSpec.Style == "danger" and self.Theme.danger
                    or buttonSpec.Style == "primary" and self.Theme.accent
                    or self.Theme.bgSoft,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Font = self.Theme.fontSoft,
                TextSize = self.Config.TextSize,
                TextColor3 = self.Theme.text,
                Text = "",
                ZIndex = 1000,
                Parent = panel,
            })
            Utilities.surface(button, "control")
            local buttonIcon = Utilities.CreateIcon(button, buttonSpec.Icon, 14)
            if buttonIcon then
                buttonIcon.AnchorPoint = Vector2.new(0, 0.5)
                buttonIcon.Position = UDim2.new(0, 8, 0.5, 0)
                buttonIcon.ZIndex = 1001
            end
            local label = Utilities.create("TextLabel", {
                Name = "ButtonLabel",
                Size = UDim2.new(1, buttonIcon and -32 or -12, 1, 0),
                Position = UDim2.fromOffset(buttonIcon and 26 or 6, 0),
                BackgroundTransparency = 1,
                Font = self.Theme.fontSoft,
                TextSize = self.Config.TextSize,
                TextColor3 = self.Theme.text,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(
                    buttonSpec.Text or buttonSpec.NameKey and self:T(buttonSpec.NameKey) or ""
                ),
                ZIndex = 904,
                Parent = button,
            })
            Utilities.feedback(button, dialogScope)
            Utilities.marquee(label, dialogScope)
            Utilities.press(button, dialogScope, function()
                buttonAction(buttonSpec)
            end)
            local name = tostring(buttonSpec.Name or ("DialogButton_" .. index))
            buttonMap[name] = {
                button = button,
                label = label,
                action = buttonAction,
                spec = buttonSpec,
            }
        end
        function handle:Refresh()
            if closed then
                return
            end
            Utilities.surface(panel, "window")
            panel.BackgroundColor3 = MiniBlock.Theme.bg
            panel.BackgroundTransparency = MiniBlock.Theme.panelTransparency
            title.TextColor3 = MiniBlock.Theme.text
            title.Font = MiniBlock.Theme.font
            if messageLabel then
                messageLabel.TextColor3 = MiniBlock.Theme.subtext
                messageLabel.Font = MiniBlock.Theme.fontSoft
            end
            body.ScrollBarImageColor3 = MiniBlock.Theme.accent
            for _, entry in pairs(buttonMap) do
                local style = entry.spec.Style
                entry.button.BackgroundColor3 = style == "danger" and MiniBlock.Theme.danger
                    or style == "primary" and MiniBlock.Theme.accent
                    or MiniBlock.Theme.bgSoft
                Utilities.surface(entry.button, "control")
                if entry.label then
                    entry.label.TextColor3 = MiniBlock.Theme.text
                    entry.label.Font = MiniBlock.Theme.fontSoft
                end
            end
        end
        function handle:GetValues()
            return values()
        end
        function handle:SetValue(name, value)
            if inputs[name] then
                inputs[name].Text = tostring(value)
                return true
            end
            return false
        end
        function handle:Activate(name)
            local entry = buttonMap[tostring(name)]
            if not entry then
                return false
            end
            entry.action(entry.spec)
            return true
        end
        function handle:Close()
            close()
        end
        dialogScope:Connect(overlay.Destroying, function()
            if not closed then
                closed = true
                if self._dialog == handle then
                    self._dialog = nil
                end
                if self._confirmDialog == handle then
                    self._confirmDialog = nil
                end
            end
            dialogScope:Destroy()
        end)
        self._dialog = handle
        return handle
    end

    function MiniBlock:Confirm(spec)
        spec = type(spec) == "table" and spec or {}
        local buttons = spec.Buttons
        if type(buttons) ~= "table" then
            local danger = spec.Danger ~= false
            buttons = {
                {
                    Name = "ConfirmCancel",
                    Text = tostring(spec.CancelText or self:T("cancel")),
                    Icon = "lucide:x",
                    Style = "secondary",
                    Callback = spec.OnCancel,
                },
                {
                    Name = "ConfirmAccept",
                    Text = tostring(spec.ConfirmText or self:T("confirm_action")),
                    Icon = "lucide:check",
                    Style = danger and "danger" or "primary",
                    Callback = spec.OnConfirm,
                },
            }
        end
        local dialogSpec = {}
        for key, value in pairs(spec) do
            dialogSpec[key] = value
        end
        dialogSpec.Buttons = buttons
        local handle = self:Dialog(dialogSpec)
        if not handle then
            return nil
        end
        self._confirmDialog = handle
        function handle:Confirm()
            local ok = self:Activate("ConfirmAccept")
            if not ok then
                self:Close()
            end
            return ok
        end
        function handle:Cancel()
            local ok = self:Activate("ConfirmCancel")
            if not ok then
                self:Close()
            end
            return ok
        end
        return handle
    end

    function MiniBlock:_RefreshMenus()
        local viewport, scale = Utilities.viewport(), fitScale()
        if self._globalScale then
            self._globalScale.Scale = scale
        end
        if self._canvas then
            self._canvas.Size = UDim2.fromOffset(viewport.X / scale, viewport.Y / scale)
        end
        for _, menu in pairs(self.menus) do
            layoutMenu(menu)
        end
        -- Detached dropdown/color windows are not layout children of a menu;
        -- repaint their rows and swatches when the theme changes while open.
        for _, menu in pairs(self.menus) do
            for _, control in pairs(menu.controls or {}) do
                if control.picker then
                    if type(control.paintChoices) == "function" then
                        pcall(control.paintChoices)
                    end
                    if type(control.colorSync) == "function" then
                        pcall(control.colorSync)
                    end
                end
            end
        end
        refreshShortcuts()
    end
end
