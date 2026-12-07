-- Overflow-only marquee; all labels share one animation connection.
return function(MiniBlock)
    local Utilities = MiniBlock.Utilities
    local RunService = game:GetService("RunService")
    local TextService = game:GetService("TextService")
    local records, active = {}, {}
    local connection
    local function visible(object)
        while object do
            if
                object:IsA("GuiObject")
                and not object:IsA("ScreenGui")
                and object.Visible == false
            then
                return false
            end
            if object:IsA("ScreenGui") and object.Enabled == false then
                return false
            end
            object = object.Parent
        end
        return true
    end
    local function disconnectIdle()
        if not next(active) and connection then
            connection:Disconnect()
            connection = nil
        end
    end
    local function start()
        if connection or not next(active) then
            return
        end
        connection = RunService.Heartbeat:Connect(function(dt)
            for object, record in pairs(active) do
                if object.Parent and not record.scope.destroyed and visible(object) then
                    record.elapsed = record.elapsed + math.min(dt, 0.1)
                    local speed = MiniBlock.Config.MarqueeSpeed or 28
                    local travel = record.overflow / speed
                    local cycle = 1 + travel + 1
                    local phase = record.elapsed % cycle
                    local offset = math.clamp((phase - 1) * speed, 0, record.overflow)
                    record.label.Position = UDim2.fromOffset(-offset, 0)
                end
            end
        end)
    end
    function Utilities.marquee(object, scope)
        if not object or object:IsA("TextBox") or records[object] then
            return
        end
        scope = scope or Utilities.Scope()
        local originalTransparency = object.TextTransparency
        local viewport = Utilities.create("Frame", {
            Name = "TextViewport",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            Active = false,
            Parent = object,
        })
        local label = Utilities.create("TextLabel", {
            Name = "MarqueeText",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = false,
            TextTruncate = Enum.TextTruncate.None,
            Active = false,
            Parent = viewport,
        })
        local record = { scope = scope, label = label, viewport = viewport, elapsed = 0 }
        records[object] = record
        local function refresh()
            if not object.Parent or scope.destroyed then
                return
            end
            label.Text, label.Font, label.TextSize = object.Text, object.Font, object.TextSize
            label.TextColor3 = object.TextColor3
            label.TextTransparency = originalTransparency or 0
            local factor = object:IsDescendantOf(MiniBlock._canvas) and Utilities.scale() or 1
            local width = math.max(0, object.AbsoluteSize.X / factor)
            local inset = 0
            for _, child in ipairs(object:GetChildren()) do
                if child:IsA("UIPadding") then
                    inset = child.PaddingLeft.Offset
                        + child.PaddingRight.Offset
                        + width * (child.PaddingLeft.Scale + child.PaddingRight.Scale)
                end
            end
            width = math.max(0, width - inset - 2)
            local ok, measured = pcall(
                TextService.GetTextSize,
                TextService,
                tostring(object.ContentText or object.Text or ""),
                object.TextSize,
                object.Font,
                Vector2.new(100000, 100000)
            )
            local textWidth = ok and measured.X or 0
            record.overflow = math.max(0, textWidth - width)
            record.elapsed = 0
            label.Size, label.Position = UDim2.new(0, textWidth + 2, 1, 0), UDim2.fromOffset(0, 0)
            local overflowing = record.overflow > 1
                and width > 0
                and not MiniBlock.Config.ReducedMotion
            viewport.Visible = overflowing
            object.TextTransparency = overflowing and 1 or (originalTransparency or 0)
            active[object] = overflowing and record or nil
            if overflowing then
                start()
            else
                disconnectIdle()
            end
        end
        for _, property in ipairs({ "Text", "AbsoluteSize", "Font", "TextSize", "TextColor3" }) do
            scope:Connect(object:GetPropertyChangedSignal(property), refresh)
        end
        local cleaned = false
        local function cleanup()
            if cleaned then
                return
            end
            cleaned = true
            records[object], active[object] = nil, nil
            if object.Parent then
                object.TextTransparency = originalTransparency or 0
            end
            if viewport.Parent then
                viewport:Destroy()
            end
            disconnectIdle()
        end
        scope:Connect(object.Destroying, cleanup)
        scope:AddCleanup(cleanup)
        record.refresh = refresh
        refresh()
        return record
    end
    function MiniBlock:_RefreshText()
        for _, record in pairs(records) do
            record.refresh()
        end
    end
    function MiniBlock:_ClearText()
        if connection then
            connection:Disconnect()
            connection = nil
        end
        table.clear(active)
        table.clear(records)
    end
end
