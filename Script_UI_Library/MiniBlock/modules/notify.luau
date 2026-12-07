--[[ notify.lua · Bounded corner notifications with keyed updates and owned timers ]]

return function(MiniBlock)
    local Utilities = MiniBlock.Utilities
    local records, keyed = {}, {}
    local counter, refreshing, clearing = 0, false, false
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
    local defaults = {
        Position = "top-right",
        Width = 260,
        Height = 64,
        Duration = 3,
        X = 0,
        Y = 0,
    }
    local limits = {
        Width = { 120, 640 },
        Height = { 52, 320 },
        Duration = { 0.5, 60 },
        X = { -10000, 10000 },
        Y = { -10000, 10000 },
    }
    local configKeys = {
        Position = "NotificationPosition",
        Width = "NotificationWidth",
        Height = "NotificationHeight",
        Duration = "NotificationDuration",
        X = "NotificationX",
        Y = "NotificationY",
    }
    local margin, gap, maxVisible = 6, 4, 5
    local refresh, destroyRecord

    local function translate(key, fallback)
        if type(MiniBlock.T) == "function" then
            local ok, text = pcall(MiniBlock.T, MiniBlock, key)
            if ok and type(text) == "string" and text ~= "" and text ~= key then
                return text
            end
        end
        return fallback
    end

    local function finite(value)
        local number = tonumber(value)
        return number and number == number and number > -math.huge and number < math.huge and number
            or nil
    end

    local function validValue(key, value)
        if key == "Position" then
            return type(value) == "string" and positions[value] and value or nil
        end
        local number = finite(value)
        local range = limits[key]
        if number and number >= range[1] and number <= range[2] then
            return number
        end
        return nil
    end

    local function defaultValue(key)
        return validValue(key, MiniBlock.Config[configKeys[key]]) or defaults[key]
    end

    local function valueFor(record, key)
        return record.options[key] or defaultValue(key)
    end

    local function cancelTimer(record)
        local timer = record.timerScope
        record.timerScope = nil
        if timer then
            timer:Destroy()
        end
    end

    local function armTimer(record)
        cancelTimer(record)
        if record.destroyed then
            return
        end
        local timer = Utilities.Scope()
        record.timerScope = timer
        timer:Delay(valueFor(record, "Duration"), function()
            if record.destroyed or record.timerScope ~= timer then
                return
            end
            -- Scope:Delay removes the running thread before invoking this callback.
            -- Detach it before destroying the card, so no cleanup cancels itself.
            record.timerScope = nil
            timer:Destroy()
            destroyRecord(record)
            refresh()
        end)
    end

    destroyRecord = function(record, alreadyDestroying)
        if record.destroyed then
            return
        end
        record.destroyed = true
        cancelTimer(record)
        if record.key ~= nil and keyed[record.key] == record then
            keyed[record.key] = nil
        end
        for index, candidate in ipairs(records) do
            if candidate == record then
                table.remove(records, index)
                break
            end
        end
        record.scope:Destroy()
        if not alreadyDestroying and record.card.Parent then
            record.card:Destroy()
        end
    end

    local function paint(record)
        local theme = MiniBlock.Theme
        local accent = record.enabled == false and theme.danger or theme.accent
        record.card.BackgroundColor3 = theme.bg
        record.card.BackgroundTransparency = theme.panelTransparency or 0
        -- The card keeps its per-notice semantic accent after generic theme strokes.
        record.stroke.Color = accent
        record.title.Font, record.title.TextColor3 = theme.font, accent
        record.body.Font, record.body.TextColor3 = theme.fontSoft, theme.subtext
        record.close.Font, record.close.TextColor3 = theme.fontSoft, theme.text
        record.close.BackgroundColor3 = theme.bgSoft
        record.title.TextSize = MiniBlock.Config.TextSize
        record.body.TextSize = math.max(10, MiniBlock.Config.TextSize - 1)
        record.close.TextSize = math.max(10, MiniBlock.Config.TextSize - 2)
        record.close.Text = translate("close", "Close")
        if record.messageKey then
            record.body.Text = MiniBlock:T(record.messageKey)
        end
        record.card.Visible = MiniBlock.Config.ShowNotifications ~= false
    end

    local function sideOf(record)
        local position = valueFor(record, "Position")
        if
            position == "center"
            or position == "top-center"
            or position == "bottom-center"
            or position == "custom"
        then
            return "center"
        end
        return position:find("left", 1, true) and "left" or "right"
    end

    refresh = function()
        if refreshing or clearing then
            return
        end
        refreshing = true
        -- External destruction is pruned as well as normal expiry/close.
        for index = #records, 1, -1 do
            if not records[index].card.Parent then
                destroyRecord(records[index])
            end
        end
        while #records > maxVisible do
            destroyRecord(records[1])
        end
        local canvas = Utilities.canvasSize()
        local mx = math.min(margin, math.max(0, (canvas.X - 1) / 2))
        local my = math.min(margin, math.max(0, (canvas.Y - 1) / 2))
        local availableHeight = math.max(1, canvas.Y - my * 2)
        -- Top and bottom stacks on the same side share one height budget.
        -- Evict oldest records rather than clipping an inaccessible overflow pile.
        for _, side in ipairs({ "left", "right" }) do
            local used, count = 0, 0
            for _, record in ipairs(records) do
                if sideOf(record) == side then
                    used = used + math.min(valueFor(record, "Height"), availableHeight)
                    count = count + 1
                end
            end
            used = used + math.max(0, count - 1) * gap
            while used > availableHeight + 0.001 and count > 1 do
                for _, record in ipairs(records) do
                    if sideOf(record) == side then
                        used = used - math.min(valueFor(record, "Height"), availableHeight) - gap
                        count = count - 1
                        destroyRecord(record)
                        break
                    end
                end
            end
        end
        local activeSides = {}
        for _, record in ipairs(records) do
            activeSides[sideOf(record)] = true
        end
        local bothSides = activeSides.left and activeSides.right
        local availableWidth = math.max(1, canvas.X - mx * 2)
        if bothSides then
            availableWidth = math.max(1, (availableWidth - gap) / 2)
        end
        local cursors = {
            ["top-left"] = my,
            ["top-right"] = my,
            ["bottom-left"] = canvas.Y - my,
            ["bottom-right"] = canvas.Y - my,
            ["top-center"] = my,
            ["bottom-center"] = canvas.Y - my,
        }
        local centerHeight, centerCount = 0, 0
        for _, record in ipairs(records) do
            if valueFor(record, "Position") == "center" then
                centerHeight = centerHeight + math.min(valueFor(record, "Height"), availableHeight)
                centerCount = centerCount + 1
            end
        end
        centerHeight = centerHeight + math.max(0, centerCount - 1) * gap
        local centerCursor = math.max(my, (canvas.Y - centerHeight) / 2)
        for _, record in ipairs(records) do
            local position = valueFor(record, "Position")
            local width = math.min(valueFor(record, "Width"), availableWidth)
            local height = math.min(valueFor(record, "Height"), availableHeight)
            local x, y
            if position == "center" then
                x = (canvas.X - width) / 2
                y = centerCursor
                centerCursor = centerCursor + height + gap
            elseif position == "top-center" then
                x = (canvas.X - width) / 2
                y = cursors[position]
                cursors[position] = y + height + gap
            elseif position == "bottom-center" then
                x = (canvas.X - width) / 2
                y = cursors[position] - height
                cursors[position] = y - gap
            elseif position == "custom" then
                x = math.clamp(valueFor(record, "X"), mx, math.max(mx, canvas.X - mx - width))
                y = math.clamp(valueFor(record, "Y"), my, math.max(my, canvas.Y - my - height))
            else
                local bottom = position:find("bottom", 1, true) ~= nil
                local left = sideOf(record) == "left"
                x = left and mx or canvas.X - mx - width
                y = bottom and cursors[position] - height or cursors[position]
                cursors[position] = bottom and y - gap or y + height + gap
            end
            record.card.Size = UDim2.fromOffset(width, height)
            record.card.Position = UDim2.fromOffset(x, y)
            local padding = math.min(
                MiniBlock.Config.WindowPadding,
                math.max(0, (width - 1) / 8),
                math.max(0, (height - 1) / 8)
            )
            local closeWidth =
                math.min(math.max(48, MiniBlock.Config.TextSize * 3), math.max(1, width / 3))
            local lineHeight =
                math.min(MiniBlock.Config.TextSize + 8, math.max(1, (height - padding * 2) / 2))
            local spacing = math.min(
                MiniBlock.Config.ItemSpacing,
                math.max(0, (height - padding * 2 - lineHeight) / 4)
            )
            local bodyTop = padding + lineHeight + spacing
            record.close.Size = UDim2.fromOffset(closeWidth, lineHeight)
            record.close.Position = UDim2.new(1, -closeWidth - padding, 0, padding)
            local iconOffset = record.icon and 24 or 0
            if record.icon then
                record.icon.Position = UDim2.new(0, padding, 0.5, 0)
                record.icon.Size = UDim2.fromOffset(16, 16)
            end
            record.title.Position = UDim2.fromOffset(padding + iconOffset, padding)
            record.title.Size = UDim2.new(1, -closeWidth - padding * 3 - iconOffset, 0, lineHeight)
            record.body.Position = UDim2.fromOffset(padding + iconOffset, bodyTop)
            record.body.Size =
                UDim2.new(1, -padding * 2 - iconOffset, 0, math.max(1, height - bodyTop - padding))
            paint(record)
            Utilities.clampToViewport(record.card, 0)
        end
        refreshing = false
    end

    local function attachMarquee(object, scope)
        if type(Utilities.marquee) == "function" then
            pcall(Utilities.marquee, object, scope)
        end
    end

    function MiniBlock:Notify(title, message, enabled, options)
        if self._destroying or self._destroyed or self.Config.ShowNotifications == false then
            return nil
        end
        if not self._gui or not self._gui.Parent then
            if type(self.Init) ~= "function" or not self:Init() then
                return nil
            end
        end
        if not self._canvas or not self._canvas.Parent then
            return nil
        end
        options = type(options) == "table" and options or {}
        local overrides = {}
        for key in pairs(configKeys) do
            overrides[key] = validValue(key, options[key])
        end
        local key = options.Key
        if type(key) ~= "string" and type(key) ~= "number" then
            key = nil
        end
        if type(key) == "number" and not finite(key) then
            key = nil
        end
        local record = key ~= nil and keyed[key] or nil
        if record and (record.destroyed or not record.card.Parent) then
            destroyRecord(record)
            record = nil
        end
        if record then
            record.options, record.enabled, record.messageKey =
                overrides, enabled, options.MessageKey
            record.title.Text = Utilities.RichText(
                Utilities.IconPrefix(options.Icon, tostring(title or translate("notice", "Notice")))
            )
            record.body.Text = Utilities.RichText(tostring(message or ""):gsub("[\r\n]+", " "))
            if record.icon then
                Utilities.SetIconImage(record.icon, options.Icon)
            end
            -- A renewed keyed notice is newest for both capacity and stack ordering.
            for index, candidate in ipairs(records) do
                if candidate == record then
                    table.remove(records, index)
                    break
                end
            end
            records[#records + 1] = record
        else
            counter = counter + 1
            local scope = Utilities.Scope()
            local card = Utilities.create("Frame", {
                Name = "Notification_" .. counter,
                Size = UDim2.fromOffset(260, 64),
                BackgroundColor3 = self.Theme.bg,
                BorderSizePixel = 1,
                ClipsDescendants = true,
                Parent = self._canvas,
            })
            local iconView = Utilities.CreateIcon(card, options.Icon, 16)
            if iconView then
                iconView.Position = UDim2.new(0, 6, 0.5, 0)
            end
            local titleLabel = Utilities.create("TextLabel", {
                Name = "Title",
                Position = UDim2.fromOffset(iconView and 30 or 6, 4),
                Size = UDim2.new(1, iconView and -86 or -62, 0, 18),
                BackgroundTransparency = 1,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = Utilities.RichText(
                    Utilities.IconPrefix(
                        options.Icon,
                        tostring(title or translate("notice", "Notice"))
                    )
                ),
                RichText = true,
                Parent = card,
            })
            local body = Utilities.create("TextLabel", {
                Name = "Body",
                Position = UDim2.fromOffset(iconView and 30 or 6, 25),
                Size = UDim2.new(1, iconView and -36 or -12, 0, 25),
                BackgroundTransparency = 1,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextWrapped = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = Utilities.RichText(tostring(message or ""):gsub("[\r\n]+", " ")),
                RichText = true,
                Parent = card,
            })
            local close = Utilities.create("TextButton", {
                Name = "Close",
                Size = UDim2.fromOffset(48, 20),
                Position = UDim2.new(1, -51, 0, 3),
                AutoButtonColor = false,
                TextSize = 10,
                TextTruncate = Enum.TextTruncate.AtEnd,
                BorderSizePixel = 1,
                Text = translate("close", "Close"),
                Parent = card,
            })
            Utilities.surface(card)
            Utilities.surface(close, "control")
            Utilities.feedback(close, scope)
            record = {
                card = card,
                title = titleLabel,
                body = body,
                close = close,
                icon = iconView,
                stroke = card:FindFirstChildOfClass("UIStroke"),
                scope = scope,
                options = overrides,
                key = key,
                enabled = enabled,
                messageKey = options.MessageKey,
            }
            records[#records + 1] = record
            if key ~= nil then
                keyed[key] = record
            end
            scope:Connect(close.Activated, function()
                destroyRecord(record)
                refresh()
            end)
            scope:Connect(card.Destroying, function()
                destroyRecord(record, true)
                refresh()
            end)
            scope:AddCleanup(function()
                cancelTimer(record)
            end)
            attachMarquee(titleLabel, scope)
            attachMarquee(body, scope)
            attachMarquee(close, scope)
        end
        refresh()
        if record.destroyed then
            return nil
        end
        armTimer(record)
        return record.card
    end

    function MiniBlock:SetNotificationLayout(values, persist)
        if type(values) ~= "table" then
            return false, translate("invalid_layout", "Invalid notification layout")
        end
        local validated = {}
        for key, configKey in pairs(configKeys) do
            local value = values[key]
            if value == nil then
                value = values[configKey]
            end
            if value ~= nil then
                local valid = validValue(key, value)
                if valid == nil then
                    return false, translate("invalid_layout", "Invalid notification layout")
                end
                validated[key] = valid
            end
        end
        for key, value in pairs(validated) do
            self.Config[configKeys[key]] = value
        end
        refresh()
        if validated.Duration ~= nil then
            for _, record in ipairs(records) do
                if record.options.Duration == nil then
                    armTimer(record)
                end
            end
        end
        if persist ~= false and type(self.SaveSettings) == "function" then
            return self:SaveSettings()
        end
        return true
    end

    function MiniBlock:_RefreshNotifications()
        refresh()
    end

    function MiniBlock:_ClearNotifications()
        clearing = true
        while #records > 0 do
            destroyRecord(records[#records])
        end
        records, keyed, counter = {}, {}, 0
        clearing = false
    end
end
