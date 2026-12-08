--[[ detail.lua · detail panel controlled by separate settings/hide buttons ]]

return function(MiniBlock)
    local Utilities = MiniBlock.U
    local UserInput = game:GetService("UserInputService")
    local windows = {}

    local function number(value, fallback)
        value = tonumber(value)
        return value and value == value and value > -math.huge and value < math.huge and value
            or fallback
    end

    local function metrics()
        local config = MiniBlock.Config
        local labelHeight = config.TextSize + 6
        local rowHeight = math.max(config.ItemHeight, labelHeight + 22)
        return config.WindowPadding, labelHeight, rowHeight, rowHeight + config.ItemSpacing
    end

    local function dimensions(controlCount)
        local viewport = Utilities.canvasSize()
        local padding, _, _, step = metrics()
        local width = math.max(1, math.min(264, viewport.X - 16))
        local wantedHeight = MiniBlock.Config.HeaderHeight
            + padding * 2
            + math.max(controlCount, 1) * step
            - MiniBlock.Config.ItemSpacing
        local height = math.max(1, math.min(wantedHeight, viewport.Y - 16))
        return viewport, width, height
    end

    -- CommitOnRelease previews locally and publishes once after the matching release.
    -- Optional positive Step quantizes values relative to Min; omitted/invalid Step is continuous.
    local function createSlider(scope, parent, control, top)
        local minimum = number(control.Min, 0)
        local maximum = number(control.Max, 100)
        if maximum < minimum then
            minimum, maximum = maximum, minimum
        end
        local step = number(control.Step, 0)
        local function normalize(nextValue, fallback)
            nextValue = math.clamp(number(nextValue, fallback), minimum, maximum)
            if step > 0 and nextValue > minimum and nextValue < maximum then
                nextValue = math.clamp(
                    minimum + math.floor((nextValue - minimum) / step + 0.5) * step,
                    minimum,
                    maximum
                )
            end
            return nextValue
        end
        local value = normalize(control.Default, minimum)
        local committedValue = value
        local dragging, activeInput, gesture = false, nil, nil
        local row = Utilities.create("Frame", {
            Name = "MiniBlockSlider_" .. tostring(control.Name or "Value"),
            Size = UDim2.new(1, -16, 0, 40),
            Position = UDim2.new(0, 8, 0, top),
            BackgroundTransparency = 1,
            Parent = parent,
        })
        local label = Utilities.create("TextLabel", {
            Name = "Label",
            Size = UDim2.new(1, -52, 0, 16),
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = 12,
            TextColor3 = MiniBlock.Theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = Utilities.RichText(tostring(control.Name or "Value")),
            RichText = true,
            Parent = row,
        })
        Utilities.theme(label, "text")
        if control.NameKey then
            MiniBlock:BindText(label, control.NameKey)
        end
        Utilities.marquee(label, scope)
        local valueLabel = Utilities.create("TextLabel", {
            Name = "ValueLabel",
            Size = UDim2.fromOffset(48, 16),
            Position = UDim2.new(1, -48, 0, 0),
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = 11,
            TextColor3 = MiniBlock.Theme.subtext,
            TextXAlignment = Enum.TextXAlignment.Right,
            RichText = true,
            Parent = row,
        })
        Utilities.theme(valueLabel, "subtext")
        local track = Utilities.create("Frame", {
            Name = "Track",
            Active = true,
            Size = UDim2.new(1, 0, 0, 16),
            Position = UDim2.new(0, 0, 0, 26),
            BackgroundColor3 = MiniBlock.Theme.bgSoft,
            BorderSizePixel = 0,
            Parent = row,
        })
        Utilities.theme(track, "bgSoft")
        local fill = Utilities.create("Frame", {
            Name = "Fill",
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = MiniBlock.Theme.accent,
            BorderSizePixel = 0,
            Active = true,
            Parent = track,
        })
        local thumb = Utilities.create("Frame", {
            Name = "Thumb",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = MiniBlock.Theme.accent,
            BorderSizePixel = 0,
            Active = true,
            Parent = track,
        })
        Utilities.theme(fill, "accent")
        Utilities.theme(thumb, "accent")
        -- The thumb stays circular even under square control style presets.
        Utilities.create(
            "UICorner",
            { Name = "ThumbCorner", CornerRadius = UDim.new(0.5, 0), Parent = thumb }
        )
        Utilities.outline(thumb)
        Utilities.round(track, "control")
        Utilities.round(fill, "control")
        Utilities.theme(label, "textSize")
        Utilities.theme(valueLabel, "smallTextSize")
        local function layout(nextTop)
            local padding, labelHeight, rowHeight = metrics()
            local valueWidth = math.max(48, MiniBlock.Config.TextSize * 4)
            row.Position = UDim2.fromOffset(padding, nextTop)
            row.Size = UDim2.new(1, -padding * 2, 0, rowHeight)
            label.Size = UDim2.new(1, -valueWidth - 4, 0, labelHeight)
            valueLabel.Size = UDim2.fromOffset(valueWidth, labelHeight)
            valueLabel.Position = UDim2.new(1, -valueWidth, 0, 0)
            track.Position = UDim2.fromOffset(0, labelHeight + 6)
            label.Font, valueLabel.Font = MiniBlock.Theme.fontSoft, MiniBlock.Theme.fontSoft
        end
        layout(top)

        local function formatValue()
            if type(control.Format) == "function" then
                local ok, result = Utilities.call("slider.format", control.Format, value)
                if ok then
                    return tostring(result)
                end
            end
            return tostring(math.floor(value * 100 + 0.5) / 100)
        end
        local function paint()
            if not row.Parent then
                return
            end
            local range = math.max(maximum - minimum, 1e-6)
            local ratio = math.clamp((value - minimum) / range, 0, 1)
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
            valueLabel.Text = Utilities.RichText(formatValue())
        end
        local function refreshValue()
            -- Appearance and layout refreshes must not replace an in-flight preview.
            if not dragging and type(control.GetValue) == "function" then
                local ok, current = Utilities.call("slider.getValue", control.GetValue)
                if ok then
                    value = normalize(current, value)
                    committedValue, control.Default = value, value
                end
            end
            paint()
        end
        local function cancelDrag(skipPaint)
            if not dragging then
                return
            end
            dragging, activeInput, gesture = false, nil, nil
            value = committedValue
            if not skipPaint then
                paint()
            end
        end
        local function available()
            if scope.destroyed or not track.Parent or not row.Parent then
                return false
            end
            local ancestor = row
            while ancestor do
                if ancestor:IsA("GuiObject") and not ancestor.Visible then
                    return false
                end
                if ancestor:IsA("ScreenGui") and not ancestor.Enabled then
                    return false
                end
                ancestor = ancestor.Parent
            end
            return true
        end
        local function pointerPosition(input)
            local position = input and input.Position
            if not position then
                return nil
            end
            local x, y = number(position.X), number(position.Y)
            if x and y then
                return { X = x, Y = y }
            end
        end
        local function mousePosition(input, ending)
            -- Real mouse-button InputObjects may retain the press position or (0, 0).
            -- GetMouseLocation is authoritative when available; simple models omit it.
            local ok, position = pcall(function()
                return UserInput:GetMouseLocation()
            end)
            if ok and position and number(position.X) and number(position.Y) then
                return { X = position.X, Y = position.Y }
            end
            position = pointerPosition(input)
            if ending and gesture and gesture.last then
                if
                    not position
                    or (position.X == 0 and position.Y == 0)
                    or (position.X == gesture.start.X and position.Y == gesture.start.Y)
                then
                    return gesture.last
                end
            end
            return position
        end
        local function preview(position)
            if not gesture or not position then
                return
            end
            gesture.last = position
            value = normalize(
                minimum
                    + (maximum - minimum)
                        * math.clamp((position.X - gesture.left) / gesture.width, 0, 1),
                value
            )
            paint()
        end
        local function publish(fireCallback)
            committedValue, control.Default = value, value
            if fireCallback then
                Utilities.call("slider." .. tostring(control.Name), control.Callback, value)
            end
        end
        local function beginDrag(input)
            if dragging or not available() then
                return
            end
            local kind = input.UserInputType
            if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
                return
            end
            local position = kind == Enum.UserInputType.MouseButton1 and mousePosition(input)
                or pointerPosition(input)
            if not position then
                return
            end
            -- Freeze screen-space geometry before callbacks can change scale or layout.
            gesture = {
                left = track.AbsolutePosition.X,
                width = math.max(track.AbsoluteSize.X, 1),
                start = position,
                last = position,
                mouse = kind == Enum.UserInputType.MouseButton1,
                deferred = control.CommitOnRelease == true,
            }
            dragging, activeInput = true, input
            -- Do not commit on touch-down: a vertical swipe over a slider belongs
            -- to the surrounding scrolling frame. Wait for horizontal intent.
        end
        scope:Connect(track.InputBegan, beginDrag)
        scope:Connect(fill.InputBegan, beginDrag)
        scope:Connect(thumb.InputBegan, beginDrag)
        scope:Connect(UserInput.InputChanged, function(input)
            if not dragging then
                return
            end
            if not available() then
                cancelDrag()
                return
            end
            local kind = input.UserInputType
            if
                input == activeInput or (gesture.mouse and kind == Enum.UserInputType.MouseMovement)
            then
                if input.UserInputState == Enum.UserInputState.Cancel then
                    cancelDrag()
                    return
                end
                local position = pointerPosition(input)
                if not gesture.axis then
                    if not position then
                        return
                    end
                    local dx = math.abs(position.X - gesture.start.X)
                    local dy = math.abs(position.Y - gesture.start.Y)
                    if dx + dy <= 6 then
                        return
                    end
                    if dy >= dx then
                        -- Vertical scroll wins; leave the value untouched.
                        cancelDrag(true)
                        return
                    end
                    gesture.axis = "x"
                    preview(position)
                    if dragging and gesture and not gesture.deferred then
                        publish(true)
                    end
                    return
                end
                preview(position)
                if dragging and gesture and not gesture.deferred then
                    publish(true)
                end
            end
        end)
        scope:Connect(UserInput.InputEnded, function(input)
            if not dragging then
                return
            end
            -- Mouse release is paired by button type; touches require object identity.
            -- In particular, a mouse release must never terminate a touch gesture.
            if
                not (
                    input == activeInput
                    or (gesture.mouse and input.UserInputType == Enum.UserInputType.MouseButton1)
                )
            then
                return
            end
            if input.UserInputState == Enum.UserInputState.Cancel or not available() then
                cancelDrag()
                return
            end
            local deferred = gesture.deferred
            local wasAxis = gesture.axis == "x"
            local releasePosition = gesture.mouse and mousePosition(input, true)
                or pointerPosition(input)
            if not wasAxis then
                -- A tap still seeks, while a cancelled vertical scroll does not.
                preview(releasePosition)
            else
                preview(releasePosition)
            end
            if not dragging then
                return
            end
            dragging, activeInput, gesture = false, nil, nil
            -- Clear the gesture before invoking a callback that can rebuild or close UI.
            if deferred or value ~= committedValue or not wasAxis then
                publish(true)
            end
        end)
        scope:Connect(UserInput.WindowFocusReleased, cancelDrag)
        scope:Connect(row.Destroying, function()
            cancelDrag(true)
        end)
        scope:AddCleanup(function()
            cancelDrag(true)
        end)
        refreshValue()
        return function(nextValue, fireCallback)
            if scope.destroyed or not row.Parent then
                return
            end
            -- Explicit setters supersede pending gestures and remain immediate.
            local fallback = value
            cancelDrag()
            value = normalize(nextValue, fallback)
            publish(false)
            paint()
            if fireCallback then
                Utilities.call("slider." .. tostring(control.Name), control.Callback, value)
            end
        end,
            function(nextTop)
                layout(nextTop)
                refreshValue()
            end,
            cancelDrag
    end

    local function setButtonLabel(option, text)
        local button = option and option.__detailButton
        if button and button.Parent then
            button.Text = text
        end
    end

    local function cancelRecord(record)
        for _, cancel in pairs(record.cancelers or {}) do
            cancel()
        end
    end

    local function destroyRecord(option, record)
        if windows[option] == record then
            windows[option] = nil
        end
        option.__setters = nil
        if option.__detailButton then
            setButtonLabel(option, MiniBlock:T("settings"))
        end
        if record.frame and record.frame.Parent then
            record.frame:Destroy()
        end
    end

    local function layoutRecord(record)
        local padding, _, _, step = metrics()
        local headerHeight = MiniBlock.Config.HeaderHeight
        local count = #(record.option.Details or {})
        local _, width, height = dimensions(count)
        local closeWidth, closeHeight =
            math.max(42, MiniBlock.Config.TextSize * 4),
            math.min(headerHeight - 4, MiniBlock.Config.TextSize + 12)
        record.frame.Size = UDim2.fromOffset(width, height)
        record.header.Size = UDim2.new(1, -closeWidth - padding * 3, 0, headerHeight)
        record.header.Position = UDim2.fromOffset(padding, 0)
        record.header.Font = MiniBlock.Theme.font
        record.close.Size = UDim2.fromOffset(closeWidth, closeHeight)
        record.close.Position =
            UDim2.new(1, -closeWidth - padding, 0, (headerHeight - closeHeight) / 2)
        record.close.Font = MiniBlock.Theme.fontSoft
        record.content.Position = UDim2.fromOffset(0, headerHeight)
        record.content.Size = UDim2.new(1, 0, 1, -headerHeight)
        record.content.CanvasSize = UDim2.new(
            0,
            0,
            0,
            padding * 2 + math.max(0, count * step - MiniBlock.Config.ItemSpacing)
        )
        for index, layout in pairs(record.layouts) do
            layout(padding + (index - 1) * step)
        end
    end

    function MiniBlock._OpenDetail(option, anchor)
        if type(option) ~= "table" or not anchor or not anchor.Parent or not MiniBlock._gui then
            return nil
        end
        option.__detailButton = anchor
        local existing = windows[option]
        if existing and existing.frame.Parent then
            existing.frame.Visible = not existing.frame.Visible
            if not existing.frame.Visible then
                cancelRecord(existing)
            end
            setButtonLabel(option, MiniBlock:T(existing.frame.Visible and "hide" or "settings"))
            return existing.frame
        end

        local controls = type(option.Details) == "table" and option.Details or {}
        local viewport, width, height = dimensions(#controls)
        local point =
            Utilities.toCanvas(anchor.AbsolutePosition + Vector2.new(anchor.AbsoluteSize.X, 0))
        local x = math.min(point.X + 6, viewport.X - width - 6)
        local y = math.min(point.Y, viewport.Y - height - 6)
        local scope = Utilities.Scope()
        local window = Utilities.create("Frame", {
            Name = "MiniBlockDetail_" .. tostring(option.Name or "详情"),
            Size = UDim2.fromOffset(width, height),
            Position = UDim2.fromOffset(math.max(4, x), math.max(4, y)),
            BackgroundColor3 = MiniBlock.Theme.bg,
            BackgroundTransparency = MiniBlock.Theme.panelTransparency,
            BorderSizePixel = 1,
            BorderColor3 = MiniBlock.Theme.stroke,
            ClipsDescendants = true,
            Parent = MiniBlock._canvas,
        })
        local header = Utilities.create("TextLabel", {
            Name = "Header",
            Size = UDim2.new(1, -54, 0, 28),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.font,
            TextSize = 13,
            TextColor3 = MiniBlock.Theme.text,
            Text = tostring(option.Name or "设置"),
            TextXAlignment = Enum.TextXAlignment.Left,
            Active = true,
            Parent = window,
        })
        Utilities.theme(header, "text")
        if option.NameKey then
            MiniBlock:BindText(header, option.NameKey)
        end
        Utilities.marquee(header, scope)
        local closeButton = Utilities.create("TextButton", {
            Name = "Close",
            Size = UDim2.fromOffset(42, 24),
            Position = UDim2.new(1, -46, 0, 2),
            BackgroundColor3 = MiniBlock.Theme.bgSoft,
            BorderSizePixel = 1,
            BorderColor3 = MiniBlock.Theme.stroke,
            AutoButtonColor = false,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = 11,
            TextColor3 = MiniBlock.Theme.text,
            Text = "关闭",
            Parent = window,
        })
        MiniBlock:BindText(closeButton, "close")
        Utilities.marquee(closeButton, scope)
        Utilities.theme(window, "bg")
        Utilities.theme(closeButton, "bgSoft")
        Utilities.theme(closeButton, "text")
        local content = Utilities.create("ScrollingFrame", {
            Name = "Controls",
            Size = UDim2.new(1, 0, 1, -30),
            Position = UDim2.new(0, 0, 0, 30),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(0, 0, 0, #controls * 44),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = window,
        })
        Utilities.draggable(window, header, scope)
        Utilities.surface(window)
        Utilities.surface(closeButton, "control")
        Utilities.feedback(closeButton, scope)
        Utilities.theme(header, "headerTextSize")
        Utilities.theme(closeButton, "smallTextSize")
        Utilities.theme(content, "scroll")
        local padding, _, _, step = metrics()
        local setters, layouts, cancelers = {}, {}, {}
        for index, control in ipairs(controls) do
            if type(control) == "table" then
                local setter, layout, cancel =
                    createSlider(scope, content, control, (index - 1) * step + padding)
                setters[control.Name or index], layouts[index], cancelers[index] =
                    setter, layout, cancel
            end
        end
        local record = {
            frame = window,
            option = option,
            scope = scope,
            setters = setters,
            content = content,
            header = header,
            close = closeButton,
            layouts = layouts,
            cancelers = cancelers,
        }
        windows[option] = record
        layoutRecord(record)
        option.__setters = setters
        setButtonLabel(option, MiniBlock:T("hide"))
        scope:Connect(closeButton.Activated, function()
            destroyRecord(option, record)
            scope:Destroy()
        end)
        scope:AddCleanup(function()
            destroyRecord(option, record)
        end)
        scope:Connect(window.Destroying, function()
            record.frame = nil
            scope:Destroy()
        end)
        scope:Connect(window:GetPropertyChangedSignal("Visible"), function()
            if not window.Visible then
                cancelRecord(record)
            end
        end)
        local gui = MiniBlock._gui
        scope:Connect(gui:GetPropertyChangedSignal("Enabled"), function()
            if not gui.Enabled then
                cancelRecord(record)
            end
        end)
        Utilities.clampToViewport(window, 4)
        return window
    end

    function MiniBlock._CloseDetail(option)
        local record = windows[option]
        if record then
            record.scope:Destroy()
        end
        setButtonLabel(option, MiniBlock:T("settings"))
    end

    function MiniBlock._RefreshDetails()
        for option, record in pairs(windows) do
            if record.frame and record.frame.Parent then
                setButtonLabel(option, MiniBlock:T(record.frame.Visible and "hide" or "settings"))
                layoutRecord(record)
                Utilities.clampToViewport(record.frame, 4)
            else
                windows[option] = nil
            end
        end
    end

    function MiniBlock._ClearDetails()
        local records = {}
        for _, record in pairs(windows) do
            records[#records + 1] = record
        end
        for _, record in ipairs(records) do
            record.scope:Destroy()
        end
        table.clear(windows)
    end
end
