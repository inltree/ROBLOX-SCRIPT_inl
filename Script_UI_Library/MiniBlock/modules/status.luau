--[[ status.lua · theme-bound scrolling status panel ]]

return function(MiniBlock)
    local Utilities = MiniBlock.Utilities
    local rows, order, displayKeys = {}, {}, {}
    local frame, header, content, statusScope = nil, nil, nil, nil
    local visible, orderCounter = true, 0

    local positions = {
        ["top-left"] = { anchor = Vector2.new(0, 0), position = UDim2.new(0, 8, 0, 42) },
        ["top-right"] = { anchor = Vector2.new(1, 0), position = UDim2.new(1, -8, 0, 42) },
        ["bottom-left"] = { anchor = Vector2.new(0, 1), position = UDim2.new(0, 8, 1, -8) },
        ["bottom-right"] = { anchor = Vector2.new(1, 1), position = UDim2.new(1, -8, 1, -8) },
    }

    local function sortedNames()
        local result = {}
        for name in pairs(rows) do
            result[#result + 1] = name
        end
        table.sort(result, function(a, b)
            return (order[a] or 0) < (order[b] or 0)
        end)
        return result
    end

    local function setPosition()
        if not frame then
            return
        end
        local selected = positions[MiniBlock.Config.StatusPosition] or positions["top-left"]
        frame.AnchorPoint = selected.anchor
        local custom = MiniBlock.Config.StatusOffset
        if type(custom) == "table" and tonumber(custom.x) and tonumber(custom.y) then
            frame.Position = UDim2.new(
                selected.position.X.Scale,
                tonumber(custom.x),
                selected.position.Y.Scale,
                tonumber(custom.y)
            )
        else
            frame.Position = selected.position
        end
        Utilities.clampToViewport(frame, 6)
    end

    local function refresh()
        if not frame then
            return
        end
        local names = sortedNames()
        local viewport = Utilities.canvasSize()
        local padding, headerHeight = MiniBlock.Config.WindowPadding, MiniBlock.Config.HeaderHeight
        local rowHeight = math.max(MiniBlock.Config.TextSize + 8, MiniBlock.Config.ItemHeight - 10)
        local step = rowHeight + MiniBlock.Config.ItemSpacing
        local listHeight = math.max(0, #names * step - MiniBlock.Config.ItemSpacing)
        local width =
            math.max(1, math.min(math.max(204, MiniBlock.Config.WindowWidth), viewport.X - 12))
        local height =
            math.max(1, math.min(headerHeight + listHeight + padding * 2, viewport.Y - 12))
        frame.Size = UDim2.fromOffset(width, height)
        header.Size = UDim2.new(1, -padding * 2, 0, headerHeight)
        header.Position = UDim2.fromOffset(padding, 0)
        header.Font = MiniBlock.Theme.font
        content.Position = UDim2.fromOffset(padding, headerHeight)
        content.Size = UDim2.new(1, -padding * 2, 1, -headerHeight - padding)
        content.CanvasSize = UDim2.new(0, 0, 0, listHeight + padding)
        frame.Visible = visible and MiniBlock.Config.ShowStatus ~= false and #names > 0
        for index, name in ipairs(names) do
            local row = rows[name]
            row.Position = UDim2.new(0, 0, 0, padding + (index - 1) * step)
            row.Size = UDim2.new(1, -8, 0, rowHeight)
            row.Font = MiniBlock.Theme.fontSoft
            row.Text = displayKeys[name] and MiniBlock:T(displayKeys[name]) or name
        end
        setPosition()
    end

    local function ensureFrame()
        if frame and frame.Parent then
            return
        end
        if not MiniBlock._gui or not MiniBlock._gui.Parent then
            return
        end
        frame = Utilities.create("Frame", {
            Name = "MiniBlockStatus",
            Size = UDim2.fromOffset(204, 32),
            BackgroundColor3 = MiniBlock.Theme.bg,
            BackgroundTransparency = MiniBlock.Theme.panelTransparency,
            BorderSizePixel = 1,
            BorderColor3 = MiniBlock.Theme.stroke,
            ClipsDescendants = true,
            Parent = MiniBlock._canvas,
        })
        Utilities.surface(frame)
        Utilities.theme(frame, "bg")
        header = Utilities.create("TextLabel", {
            Name = "Header",
            Size = UDim2.new(1, -16, 0, 26),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Font = MiniBlock.Theme.font,
            TextSize = 11,
            TextColor3 = MiniBlock.Theme.accent,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "已启用功能",
            Active = true,
            Parent = frame,
        })
        Utilities.theme(header, "accentText")
        Utilities.theme(header, "textSize")
        MiniBlock:BindText(header, "enabled_features")
        content = Utilities.create("ScrollingFrame", {
            Name = "Items",
            Size = UDim2.new(1, -8, 1, -29),
            Position = UDim2.new(0, 4, 0, 28),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Parent = frame,
        })
        Utilities.theme(content, "scroll")
        statusScope = Utilities.Scope()
        Utilities.marquee(header, statusScope)
        Utilities.draggable(frame, header, statusScope, {
            onEnd = function(position)
                MiniBlock.Config.StatusOffset = { x = position.X.Offset, y = position.Y.Offset }
                if MiniBlock.SaveSettings then
                    MiniBlock:SaveSettings()
                end
            end,
        })
        setPosition()
    end

    function MiniBlock:SetFeatureStatus(name, active, displayKey)
        if type(name) ~= "string" or name == "" then
            return
        end
        displayKeys[name] = displayKey or displayKeys[name]
        if not self._gui or not self._gui.Parent then
            if not self:Init() then
                return
            end
        end
        local row = rows[name]
        if active then
            ensureFrame()
        end
        if not frame and not row then
            return
        end
        if active and not row then
            orderCounter = orderCounter + 1
            order[name] = orderCounter
            row = Utilities.create("TextLabel", {
                Name = "Status_" .. name,
                Size = UDim2.new(1, -8, 0, 23),
                BackgroundTransparency = 1,
                Font = MiniBlock.Theme.fontSoft,
                TextSize = 11,
                TextColor3 = MiniBlock.Theme.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "•  " .. name,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = content,
            })
            Utilities.theme(row, "text")
            Utilities.theme(row, "textSize")
            rows[name] = row
            Utilities.marquee(row, statusScope)
        elseif not active and row then
            row:Destroy()
            rows[name] = nil
            order[name] = nil
            displayKeys[name] = nil
        end
        refresh()
    end

    function MiniBlock:SetStatusVisible(value, persist)
        visible = value ~= false
        self.Config.ShowStatus = visible
        refresh()
        if persist ~= false and self.SaveSettings then
            self:SaveSettings()
        end
        return visible
    end

    function MiniBlock:SetStatusPosition(position, persist)
        if type(position) ~= "string" or not positions[position] then
            return false
        end
        self.Config.StatusPosition = position
        self.Config.StatusOffset = {}
        refresh()
        if persist ~= false and self.SaveSettings then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:GetFeatureStatuses()
        local result = {}
        for _, name in ipairs(sortedNames()) do
            result[#result + 1] = name
        end
        return result
    end

    function MiniBlock:_RefreshStatus()
        visible = self.Config.ShowStatus ~= false
        refresh()
    end

    function MiniBlock:_ClearStatus()
        for name, row in pairs(rows) do
            if row then
                row:Destroy()
            end
            rows[name] = nil
            order[name] = nil
            displayKeys[name] = nil
        end
        if statusScope then
            statusScope:Destroy()
            statusScope = nil
        end
        if frame then
            frame:Destroy()
        end
        frame, header, content = nil, nil, nil
    end

    MiniBlock._statusRows = rows
end
