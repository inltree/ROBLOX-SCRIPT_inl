-- MiniBlock regression harness: lightweight Roblox API model, not an executor test.
local failures = {}
warn = function(message)
    failures[#failures + 1] = tostring(message)
end
math.clamp = function(v, a, b)
    assert(a <= b)
    return math.max(a, math.min(b, v))
end
table.clear = function(t)
    for k in pairs(t) do
        t[k] = nil
    end
end
local function signal()
    local s = { listeners = {} }
    function s:Connect(fn)
        local c = { fn = fn, live = true }
        function c:Disconnect()
            self.live = false
        end
        self.listeners[#self.listeners + 1] = c
        return c
    end
    function s:Fire(...)
        local copy = { table.unpack(self.listeners) }
        for _, c in ipairs(copy) do
            if c.live then
                c.fn(...)
            end
        end
    end
    return s
end
local delayed = {}
task = {
    delay = function(seconds, fn)
        local t = { fn = fn, seconds = tonumber(seconds) or 0 }
        delayed[#delayed + 1] = t
        return t
    end,
    cancel = function(t)
        t.cancelled = true
    end,
    spawn = function(fn)
        fn()
    end,
}
local function flush()
    local pending = delayed
    delayed = {}
    table.sort(pending, function(left, right)
        return (left.seconds or 0) < (right.seconds or 0)
    end)
    for _, t in ipairs(pending) do
        if not t.cancelled then
            t.fn()
        end
    end
end
local vec = {}
vec.__index = vec
function vec.__add(a, b)
    return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y }, vec)
end
function vec.__sub(a, b)
    return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y }, vec)
end
Vector2 = {
    new = function(x, y)
        return setmetatable({ X = x, Y = y }, vec)
    end,
}
UDim = {
    new = function(s, o)
        return { Scale = s, Offset = o }
    end,
}
UDim2 = {
    new = function(xs, xo, ys, yo)
        return { X = UDim.new(xs or 0, xo or 0), Y = UDim.new(ys or 0, yo or 0) }
    end,
}
UDim2.fromOffset = function(x, y)
    return UDim2.new(0, x, 0, y)
end
Color3 = {
    new = function(r, g, b)
        return { R = r, G = g, B = b, _kind = "Color3" }
    end,
}
Color3.fromRGB = function(r, g, b)
    return Color3.new(r / 255, g / 255, b / 255)
end
typeof = function(v)
    return type(v) == "table" and v._kind or type(v)
end
Enum = setmetatable({}, {
    __index = function(t, k)
        local sub = setmetatable({}, {
            __index = function(_, v)
                return k .. "." .. v
            end,
        })
        rawset(t, k, sub)
        return sub
    end,
})
TweenInfo = {
    new = function()
        return {}
    end,
}
local camera = { ViewportSize = Vector2.new(390, 844), changed = signal() }
function camera:GetPropertyChangedSignal()
    return self.changed
end
workspace = { CurrentCamera = camera, changed = signal() }
function workspace:GetPropertyChangedSignal()
    return self.changed
end
local objects = {}
local methods = {}
function methods:GetPropertyChangedSignal(property)
    self.signals = self.signals or {}
    self.signals[property] = self.signals[property] or signal()
    return self.signals[property]
end
local function totalScale(o)
    local n = 1
    while o do
        for _, v in ipairs(objects) do
            if v.Parent == o and v.ClassName == "UIScale" then
                n = n * v.Scale
            end
        end
        o = o.Parent
    end
    return n
end
function methods:IsA(c)
    return c == "GuiObject" and self.ClassName ~= "ScreenGui" or self.ClassName == c
end
function methods:IsDescendantOf(p)
    local o = self.Parent
    while o do
        if o == p then
            return true
        end
        o = o.Parent
    end
    return false
end
function methods:GetChildren()
    local a = {}
    for _, o in ipairs(objects) do
        if o.Parent == self then
            a[#a + 1] = o
        end
    end
    return a
end
function methods:FindFirstChild(name)
    for _, o in ipairs(self:GetChildren()) do
        if o.Name == name then
            return o
        end
    end
end
function methods:FindFirstChildOfClass(class)
    for _, o in ipairs(self:GetChildren()) do
        if o.ClassName == class then
            return o
        end
    end
end
function methods:Destroy()
    if self.dead then
        return
    end
    self.dead = true
    self.Destroying:Fire()
    for _, o in ipairs(self:GetChildren()) do
        o:Destroy()
    end
    self.Parent = nil
end
local mt = {
    __index = function(o, k)
        if methods[k] then
            return methods[k]
        end
        if k == "AbsoluteSize" then
            if o.ClassName == "ScreenGui" or o.ClassName == "PlayerGui" then
                return camera.ViewportSize
            end
            local p = o.Parent
            local ps = p and p.AbsoluteSize or camera.ViewportSize
            local factor = totalScale(p)
            local own = totalScale(o) / factor
            return Vector2.new(
                (o.Size.X.Scale * ps.X + o.Size.X.Offset * factor) * own,
                (o.Size.Y.Scale * ps.Y + o.Size.Y.Offset * factor) * own
            )
        elseif k == "AbsolutePosition" then
            local p = o.Parent
            local ps = p and p.AbsoluteSize or camera.ViewportSize
            local pp = p and p.AbsolutePosition or Vector2.new(0, 0)
            local factor = totalScale(p)
            local sz = o.AbsoluteSize
            return Vector2.new(
                pp.X
                    + o.Position.X.Scale * ps.X
                    + o.Position.X.Offset * factor
                    - sz.X * o.AnchorPoint.X,
                pp.Y
                    + o.Position.Y.Scale * ps.Y
                    + o.Position.Y.Offset * factor
                    - sz.Y * o.AnchorPoint.Y
            )
        end
    end,
}
Instance = {
    new = function(c)
        local o = setmetatable({
            ClassName = c,
            Name = c,
            Size = UDim2.new(),
            Position = UDim2.new(),
            AnchorPoint = Vector2.new(0, 0),
            BorderSizePixel = 0,
            Text = "",
            TextSize = 12,
            TextTransparency = 0,
            Visible = true,
            Enabled = true,
            Scale = 1,
        }, mt)
        for _, k in ipairs({
            "InputBegan",
            "InputEnded",
            "InputChanged",
            "Activated",
            "Focused",
            "FocusLost",
            "Destroying",
        }) do
            o[k] = signal()
        end
        objects[#objects + 1] = o
        return o
    end,
}
local playerGui = Instance.new("PlayerGui")
local input = {
    InputChanged = signal(),
    InputEnded = signal(),
    WindowFocusReleased = signal(),
}
local heartbeat = signal()
local clipboard, copies = nil, 0
setclipboard = function(text)
    clipboard = text
    copies = copies + 1
end
local services = {
    RunService = { Heartbeat = heartbeat },
    TextService = {
        GetTextSize = function(_, text, size)
            return Vector2.new(utf8.len(text) * size * 0.6, size)
        end,
    },
    UserInputService = input,
    Players = {
        LocalPlayer = {
            FindFirstChildOfClass = function()
                return playerGui
            end,
        },
    },
    HttpService = {
        JSONEncode = function()
            return "{}"
        end,
    },
    LogService = { MessageOut = signal() },
    TweenService = {
        Create = function(_, obj, _, props)
            return {
                Completed = signal(),
                Cancel = function() end,
                Play = function()
                    for k, v in pairs(props) do
                        obj[k] = v
                    end
                end,
            }
        end,
    },
}
game = {
    GetService = function(_, name)
        assert(services[name], name)
        return services[name]
    end,
}
writefile = function() end
makefolder = function() end
local MiniBlock = { menus = {}, _scopes = {} }
for _, name in ipairs({ "messages", "theme", "util", "text", "status", "notify", "capsule", "detail", "menu" }) do
    assert(loadfile("modules/" .. name .. ".lua"))()(MiniBlock)
end
assert(MiniBlock:Init())
local calls = 0
local details = { { Name = "Level", Min = 0, Max = 10, Default = 2 } }
local m = MiniBlock:Menu("Test", {
    {
        Name = "A",
        Type = "toggle",
        Details = details,
        Callback = function()
            calls = calls + 1
        end,
    },
    { Name = "A", Type = "toggle", Default = true },
    { Name = "B", Type = "button" },
})
assert(
    m.optionCount == 2 and #MiniBlock:GetFeatureStatuses() == 0,
    "duplicate option changed status"
)
local function press(button, hold)
    local p = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(25, 25) }
    button.InputBegan:Fire(p)
    if hold then
        flush()
    end
    input.InputEnded:Fire(p)
    button.Activated:Fire()
end
local c = m.controls.A
press(c.row, true)
assert(c.shortcut and calls == 0 and c.value == false, "hold must create without toggling")
local first = c.shortcut
press(c.row, true)
assert(c.shortcut == first, "duplicate shortcut")
press(c.shortcut, false)
assert(c.value == true and calls == 1, "shortcut toggle callback")
m:Set("A", false)
assert(c.value == false and calls == 2 and c.shortcut.Text:match("OFF"), "state sync")
press(c.shortcut, true)
assert(not c.shortcut and calls == 2, "long shortcut removes without toggling")
-- Pins are unlimited and the panel scrolls to the newest one.
local manyOptions = {}
for index = 1, 12 do
    manyOptions[index] = { Name = "S" .. index, Type = "toggle", Status = false }
end
local many = MiniBlock:Menu("Many shortcuts", manyOptions)
for index = 1, 12 do
    assert(many:Pin("S" .. index), "shortcut pin failed at " .. index)
end
assert(#MiniBlock._shortcutControls == 12, "shortcut count was capped")
assert(
    MiniBlock._shortcutContent.CanvasSize.Y.Offset > MiniBlock._shortcutContent.Size.Y.Offset,
    "shortcut canvas did not grow"
)
assert(
    MiniBlock._shortcutContent.CanvasPosition.Y > 0,
    "newest shortcut was not scrolled into view"
)
many:Destroy()
assert(#MiniBlock._shortcutControls == 0, "destroying the menu left shortcuts behind")
assert(m:Pin("A"))
assert(m:Pin("B"), "button pin was rejected")
assert(m.controls.B.shortcut and m.controls.B.shortcutFace.simple, "button shortcut face missing")
m:Unpin("B")
assert(not m.controls.B.shortcut, "button shortcut did not unpin")

do
    -- Every action row can be pinned by a hold, but dragging must not pin it.
    local pinMenu = MiniBlock:Menu("Pin types", {
        { Name = "Pin button", Type = "button" },
        { Name = "Pin check", Type = "checkbox" },
        { Name = "Pin mode", Type = "dropdown", Options = { "One", "Two" } },
        { Name = "Pin label", Type = "label" },
        { Name = "Pin divider", Type = "divider" },
    })
    local pinButton = pinMenu.controls["Pin button"]
    local pinCheck = pinMenu.controls["Pin check"]
    local pinMode = pinMenu.controls["Pin mode"]
    assert(pinMenu.controls["Pin label"].row.Text == "Pin label", "label component missing")
    assert(
        pinMenu.controls["Pin divider"].row:FindFirstChild("DividerLine"),
        "divider component missing"
    )
    local dragPress = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(25, 25) }
    pinButton.row.InputBegan:Fire(dragPress)
    dragPress.Position = Vector2.new(80, 25)
    input.InputChanged:Fire(dragPress)
    flush()
    input.InputEnded:Fire(dragPress)
    assert(not pinButton.shortcut, "dragging a row pinned it")
    press(pinButton.row, true)
    assert(pinButton.shortcut and pinButton.shortcutFace.simple, "button hold did not pin")
    pinMenu:Unpin("Pin button")
    press(pinCheck.row, true)
    assert(pinCheck.shortcut and pinCheck.shortcutFace.checkbox, "checkbox hold did not pin")
    pinMenu:Unpin("Pin check")
    assert(pinMode:SetOpen(true), "dropdown child window did not open")
    local dropdownHeader = pinMode.picker:FindFirstChild("ChoicesHeader")
    assert(
        pinMode.picker.Parent == pinMenu.frame.Parent and dropdownHeader,
        "dropdown did not create a detached draggable child window"
    )
    local pickerX = pinMode.picker.Position.X.Offset
    local pickerDrag = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(30, 30) }
    dropdownHeader.InputBegan:Fire(pickerDrag)
    pickerDrag.Position = Vector2.new(60, 60)
    input.InputChanged:Fire(pickerDrag)
    input.InputEnded:Fire(pickerDrag)
    assert(pinMode.picker.Position.X.Offset ~= pickerX, "dropdown child window is not draggable")
    pinMode:SetOpen(false)
    pinMenu:Destroy()
end

-- Parent collapse must keep its open submenu, and initial placement must not overlap.
local nestedParent = MiniBlock:Menu("Nested parent test", {
    {
        Name = "Open child",
        Type = "submenu",
        Options = { { Name = "Child action", Type = "button" } },
    },
})
nestedParent:Toggle()
press(nestedParent.controls["Open child"].row, false)
local nestedChild = nestedParent.children["Open child"]
assert(nestedChild and nestedChild.frame.Visible, "submenu failed to open")
nestedParent:Toggle()
assert(nestedChild.frame.Visible, "parent collapse closed the submenu")
nestedParent:Toggle()
assert(nestedChild.frame.Visible, "parent expand changed the child visibility")
press(nestedParent.controls["Open child"].row, false)
assert(not nestedChild.frame.Visible, "submenu row did not hide the child")
press(nestedParent.controls["Open child"].row, false)
assert(nestedChild.frame.Visible, "submenu row did not restore the child")
nestedParent:Destroy()
local placementA = MiniBlock:Menu("Placement A", { { Name = "A", Type = "button" } })
local placementB = MiniBlock:Menu("Placement B", { { Name = "B", Type = "button" } })
local function menuRect(menu)
    return {
        x = menu.frame.Position.X.Offset,
        y = menu.frame.Position.Y.Offset,
        w = menu.frame.Size.X.Offset,
        h = menu.frame.Size.Y.Offset,
    }
end
local function rectOverlap(a, b)
    return a.x < b.x + b.w and a.x + a.w > b.x and a.y < b.y + b.h and a.y + a.h > b.y
end
assert(not rectOverlap(menuRect(placementA), menuRect(placementB)), "initial menus overlap")
for _, otherMenu in pairs(MiniBlock.menus) do
    if
        otherMenu ~= placementA
        and otherMenu ~= placementB
        and not otherMenu.destroyed
        and otherMenu.frame.Visible ~= false
    then
        assert(
            not rectOverlap(menuRect(placementA), menuRect(otherMenu)),
            "new menu overlaps an existing menu"
        )
    end
end
placementA:Destroy()
placementB:Destroy()
-- Pins from different menus share one root-owned, ordered grid.
local otherCalls = 0
local other = MiniBlock:Menu("Other", {
    {
        Name = "A",
        Type = "toggle",
        Status = false,
        Callback = function()
            otherCalls = otherCalls + 1
        end,
    },
})
assert(other:Pin("A"))
local shared = MiniBlock._shortcutPanel
assert(
    c.shortcut.Parent == other.controls.A.shortcut.Parent
        and c.shortcut.Parent == MiniBlock._shortcutContent,
    "pins split across panels"
)
local panelCount = 0
for _, o in ipairs(MiniBlock._canvas:GetChildren()) do
    if o.Name == "MiniBlockShortcuts" then
        panelCount = panelCount + 1
    end
end
assert(panelCount == 1 and #MiniBlock._shortcutControls == 2, "duplicate global shortcut panels")
assert(
    MiniBlock._shortcutColumns == 2
        and c.shortcut.Position.Y.Offset == other.controls.A.shortcut.Position.Y.Offset,
    "two-column grid missing"
)
assert(
    c.shortcutFace.source.Text == "Test" and other.controls.A.shortcutFace.source.Text == "Other",
    "source labels missing"
)
press(other.controls.A.shortcut, false)
assert(otherCalls == 1 and other:Get("A") and not c.value, "same-named pins mixed state")
MiniBlock:SetShortcutsCollapsed(true, false)
assert(
    shared.Size.Y.Offset == MiniBlock.Config.HeaderHeight and not MiniBlock._shortcutContent.Visible,
    "fold did not hide grid"
)
MiniBlock:SetShortcutsCollapsed(false, false)
assert(MiniBlock._shortcutContent.Visible, "unfold failed")
local function scopeCount()
    local n = 0
    for _ in pairs(MiniBlock._scopes) do
        n = n + 1
    end
    return n
end
local stableScopes = scopeCount()
for _ = 1, 20 do
    other:Unpin("A")
    other:Pin("A")
end
assert(scopeCount() == stableScopes, "repeated pinning leaked scopes")
other:Destroy()
assert(
    shared.Parent and #MiniBlock._shortcutControls == 1 and c.shortcut.Parent,
    "destroying one source removed unrelated pins"
)
local more = {}
for i = 1, 12 do
    more[#more + 1] = { Name = "Pin" .. i, Type = "toggle", Status = false }
end
local grid = MiniBlock:Menu("Grid", more)
for i = 1, 12 do
    grid:Pin("Pin" .. i)
end
MiniBlock:SetAppearance(
    { ShortcutColumns = 4, ShortcutWidth = 560, ShortcutMaxHeight = 150 },
    false
)
assert(
    MiniBlock._shortcutContent.CanvasSize.Y.Offset > MiniBlock._shortcutContent.Size.Y.Offset,
    "overflow grid does not scroll"
)
assert(MiniBlock._shortcutColumns < 4, "narrow viewport did not reduce columns")
grid:Destroy()
assert(#MiniBlock._shortcutControls == 1, "source cleanup left stale pins")
MiniBlock:SetAppearance(
    { ShortcutColumns = 2, ShortcutWidth = 280, ShortcutMaxHeight = 300 },
    false
)
local rootCleanups = #MiniBlock._rootScope.cleanups
local beforeRecreate = scopeCount()
for _ = 1, 5 do
    MiniBlock._shortcutPanel:Destroy()
    assert(
        not c.shortcut and not MiniBlock._shortcutScope,
        "external panel destroy left owned resources"
    )
    assert(m:Pin("A"))
    assert(
        scopeCount() == beforeRecreate and #MiniBlock._rootScope.cleanups == rootCleanups,
        "panel recreation leaked scopes or root cleanups"
    )
end
local hudOne = MiniBlock:Menu("HudOne", { { Name = "SharedHud", Type = "toggle", Default = true } })
local hudTwo =
    MiniBlock:Menu("HudTwo", { { Name = "SharedHud", Type = "toggle", Default = false } })
assert(
    MiniBlock._statusRows.SharedHud,
    "initializing inactive same-named control removed active status panel"
)
hudTwo:Set("SharedHud", true)
hudOne:Set("SharedHud", false)
assert(MiniBlock._statusRows.SharedHud, "one source removed another active status panel")
hudOne:Destroy()
assert(MiniBlock._statusRows.SharedHud, "destroyed source removed another active status panel")
hudTwo:Destroy()
assert(not MiniBlock._statusRows.SharedHud, "last source left stale status panel")
local ptr = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(0, 0) }
c.row.InputBegan:Fire(ptr)
ptr.Position = Vector2.new(20, 0)
input.InputChanged:Fire(ptr)
flush()
input.InputEnded:Fire(ptr)
c.row.Activated:Fire()
assert(calls == 2, "scroll became toggle")
local d = MiniBlock._OpenDetail(c.option, c.detailButton)
assert(d and d.Visible)
MiniBlock._OpenDetail(c.option, c.detailButton)
assert(not d.Visible)
MiniBlock._OpenDetail(c.option, c.detailButton)
assert(d.Visible)
MiniBlock:Notify("Test", "Message", true)
m:Toggle()
local function bounds()
    for _, o in ipairs(objects) do
        if o.Parent == MiniBlock._canvas or o == MiniBlock._toggleButton then
            local p, z = o.AbsolutePosition, o.AbsoluteSize
            assert(
                p.X >= -0.001
                    and p.Y >= -0.001
                    and p.X + z.X <= camera.ViewportSize.X + 0.001
                    and p.Y + z.Y <= camera.ViewportSize.Y + 0.001,
                o.Name .. " outside viewport"
            )
        end
    end
end
for _, v in ipairs({ { 390, 844 }, { 844, 390 }, { 240, 320 }, { 1920, 1080 }, { 100, 100 } }) do
    camera.ViewportSize = Vector2.new(v[1], v[2])
    camera.changed:Fire()
    MiniBlock:SetAppearance({
        UIScale = 1.5,
        WindowWidth = 280,
        WindowMaxHeight = 640,
        ShortcutColumns = 4,
        ShortcutWidth = 560,
    }, false)
    MiniBlock:SetShortcutPosition(99999, -99999, false)
    bounds()
    MiniBlock:SetShortcutPosition(-99999, 99999, false)
    bounds()
    m:SetPosition(9999, -9999)
    bounds()
    m:SetPosition(-9999, 9999)
    bounds()
    local touch = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(20, 20) }
    m.header.InputBegan:Fire(touch)
    touch.Position = Vector2.new(100000, -100000)
    input.InputChanged:Fire(touch)
    bounds()
    touch.Position = Vector2.new(-100000, 100000)
    input.InputChanged:Fire(touch)
    bounds()
    input.InputEnded:Fire(touch)
end
local oldCamera = camera
camera = {
    ViewportSize = Vector2.new(620, 300),
    changed = signal(),
    GetPropertyChangedSignal = oldCamera.GetPropertyChangedSignal,
}
workspace.CurrentCamera = camera
workspace.changed:Fire()
assert(
    math.abs(MiniBlock._canvas.Size.X.Offset * MiniBlock._globalScale.Scale - 620) < 0.001,
    "camera replacement did not resize canvas"
)
bounds()
local frame = m.frame
local position = frame.Position
local ended = 0
local scope = MiniBlock.Utilities.Scope()
MiniBlock.Utilities.draggable(frame, m.header, scope, {
    onEnd = function()
        ended = ended + 1
    end,
})
input.InputEnded:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
assert(ended == 0, "unrelated release saved position")
MiniBlock:SetVisible(false)
assert(not MiniBlock._gui.Enabled and MiniBlock._toggleGui.Enabled)
MiniBlock:SetVisible(true)
assert(MiniBlock._gui.Enabled)
MiniBlock.Config.MenuPositions.foo = { x = 5, y = 5 }
MiniBlock:ResetSettings(false)
assert(not MiniBlock.Config.MenuPositions.foo, "reset defaults aliased")
MiniBlock:SetTheme("Ocean", false)
assert(c.row.TextColor3 == MiniBlock.Theme.text, "toggle theme stale")
-- Every visible surface follows independent live window/control radii.
local function corner(object)
    return assert(object:FindFirstChildOfClass("UICorner"), "missing rounded surface")
end
MiniBlock:SetAppearance(
    { CornerRadius = 18, ControlRadius = 9, TextSize = 16, ItemSpacing = 10, WindowPadding = 12 },
    false
)
assert(
    corner(m.frame).CornerRadius.Offset == 18 and corner(c.row).CornerRadius.Offset == 9,
    "live corners stale"
)
assert(
    corner(MiniBlock._shortcutPanel).CornerRadius.Offset == 18
        and corner(c.shortcut).CornerRadius.Offset == 9,
    "shortcut corners stale"
)
assert(c.face.label.TextSize == 16 and c.row.Size.Y.Offset >= 32, "live typography stale")
local beforeWidth = MiniBlock.Config.WindowWidth
local valid = MiniBlock:SetAppearance({ WindowWidth = 210, CornerRadius = 0 / 0 }, false)
assert(
    not valid and MiniBlock.Config.WindowWidth == beforeWidth,
    "invalid appearance partially applied"
)
assert(
    not MiniBlock:SetAppearance({ CornerRadius = math.huge }, false),
    "infinite appearance accepted"
)
MiniBlock:SetAppearance({ ShortcutColumns = 2.8 }, false)
assert(
    MiniBlock.Config.ShortcutColumns == math.floor(MiniBlock.Config.ShortcutColumns),
    "fractional column count"
)
local themeName, language = MiniBlock.Config.Theme, MiniBlock.Config.Language
assert(MiniBlock:SetStylePreset("Square", false))
assert(
    corner(m.frame).CornerRadius.Offset == 0 and corner(c.row).CornerRadius.Offset == 0,
    "square preset not applied"
)
assert(MiniBlock:SetStylePreset("Soft", false))
assert(
    MiniBlock.Config.CornerRadius > 0
        and MiniBlock.Config.Theme == themeName
        and MiniBlock.Config.Language == language,
    "preset changed nonappearance settings"
)
assert(not MiniBlock:SetStylePreset("Unknown", false), "unknown preset accepted")
MiniBlock:SetAppearance({ WindowWidth = 120, TextSize = 18 }, false)
assert(
    c.detailButton.Position.Y.Offset >= c.row.Position.Y.Offset + c.row.Size.Y.Offset,
    "narrow details overlap main row"
)
assert(
    c.face.label.Size.X.Offset < 0 and c.row.Size.X.Offset == -MiniBlock.Config.WindowPadding * 2,
    "narrow row did not reclaim space"
)
MiniBlock:ResetSettings(false)
-- New popup options, stable updates, capacity and all corner bounds.
MiniBlock:_ClearNotifications()
local function cards()
    local result = {}
    for _, o in ipairs(MiniBlock._canvas:GetChildren()) do
        if o.Name:match("^Notification_") then
            result[#result + 1] = o
        end
    end
    return result
end
for _, corner in ipairs({ "top-left", "top-right", "bottom-left", "bottom-right" }) do
    MiniBlock:_ClearNotifications()
    local card = MiniBlock:Notify(
        "Long title for narrow screens",
        "Long body that must remain fully readable by horizontal scrolling",
        false,
        { Position = corner, Width = 640, Height = 320, Key = "same" }
    )
    assert(card)
    assert(
        MiniBlock:Notify(
            "Updated",
            "Body",
            true,
            { Position = corner, Width = 120, Height = 52, Key = "same" }
        ) == card,
        "key did not reuse card"
    )
    assert(#cards() == 1, "key duplicated notification")
    bounds()
    card:FindFirstChild("Close").Activated:Fire()
    assert(#cards() == 0, "close left notification")
end
MiniBlock:SetNotificationLayout(
    { Position = "bottom-left", Width = 200, Height = 52, Duration = 5 },
    false
)
local defaultCard = MiniBlock:Notify("Defaults", "Body", true, { Key = "default" })
assert(
    defaultCard.Position.X.Offset <= 7 and defaultCard.Position.Y.Offset > 0,
    "default corner not applied"
)
local configured = MiniBlock.Config.NotificationWidth
local ok = MiniBlock:SetNotificationLayout({ Width = 300, Height = 0 }, false)
assert(
    not ok and MiniBlock.Config.NotificationWidth == configured,
    "layout validation partially applied"
)
assert(
    MiniBlock:SetNotificationLayout({ Position = "center", Width = 200, Height = 52 }, false),
    "center notification position rejected"
)
local centerCard = MiniBlock:Notify("Center", "body", true)
local canvas = MiniBlock.U.canvasSize()
assert(
    math.abs(centerCard.Position.X.Offset - (canvas.X - 200) / 2) < 1,
    "center notification was not centered"
)
MiniBlock:_ClearNotifications()
assert(
    MiniBlock:SetNotificationLayout(
        { Position = "custom", X = 40, Y = 50, Width = 200, Height = 52 },
        false
    ),
    "custom notification position rejected"
)
local customCard = MiniBlock:Notify("Custom", "body", true)
assert(
    customCard.Position.X.Offset == 40 and customCard.Position.Y.Offset == 50,
    "custom notification position was not applied"
)
MiniBlock:_ClearNotifications()
assert(
    MiniBlock:SetNotificationLayout({ Position = "top-center", Width = 200, Height = 52 }, false),
    "top-center notification position rejected"
)
local topCenter = MiniBlock:Notify("Top center", "body", true)
assert(
    math.abs(topCenter.Position.X.Offset - (canvas.X - 200) / 2) < 1
        and topCenter.Position.Y.Offset == 6,
    "top-center notification was not placed"
)
MiniBlock:_ClearNotifications()
MiniBlock:SetNotificationLayout(
    { Position = "bottom-left", Width = 200, Height = 52, Duration = 5 },
    false
)
for i = 1, 12 do
    MiniBlock:Notify(
        "Capacity " .. i,
        "body",
        true,
        { Position = i % 2 == 0 and "top-left" or "bottom-right", Width = 640, Height = 200 }
    )
end
assert(#cards() <= 5, "unbounded popup count")
bounds()
local currentCards = cards()
for i, a in ipairs(currentCards) do
    for j, b in ipairs(currentCards) do
        if i < j then
            local ap, az, bp, bz =
                a.AbsolutePosition, a.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
            local overlaps = ap.X < bp.X + bz.X - 0.01
                and bp.X < ap.X + az.X - 0.01
                and ap.Y < bp.Y + bz.Y - 0.01
                and bp.Y < ap.Y + az.Y - 0.01
            assert(not overlaps, "popups overlap")
        end
    end
end
MiniBlock:_ClearNotifications()
local external = MiniBlock:Notify("External", "destroy", true)
external:Destroy()
assert(#cards() == 0, "external destroy not cleaned")
-- Overflow-only marquee, motion pause, text changes and owned cleanup.
local textScope = MiniBlock.Utilities.Scope()
local long = MiniBlock.Utilities.create("TextButton", {
    Text = string.rep("Wide text ", 12),
    TextSize = 12,
    Size = UDim2.fromOffset(100, 30),
    Parent = MiniBlock._canvas,
})
local marquee = MiniBlock.Utilities.marquee(long, textScope)
assert(marquee and marquee.overflow > 0 and marquee.viewport.Visible)
for i = 1, 25 do
    heartbeat:Fire(0.1)
end
assert(marquee.label.Position.X.Offset < 0, "marquee did not advance")
MiniBlock:SetAppearance({ ReducedMotion = true }, false)
assert(
    not marquee.viewport.Visible and long.TextTransparency == 0,
    "reduced motion did not stop marquee"
)
local tweensBefore = scopeCount()
assert(
    MiniBlock.Utilities.tween(textScope, long, 1, { BackgroundTransparency = 0.25 }) == nil
        and long.BackgroundTransparency == 0.25,
    "reduced motion did not apply final value"
)
MiniBlock:SetAppearance({ ReducedMotion = false }, false)
assert(marquee.viewport.Visible, "marquee did not resume")
for i = 1, 25 do
    heartbeat:Fire(0.1)
end
MiniBlock:SetVisible(false)
local offset = marquee.label.Position.X.Offset
for i = 1, 20 do
    heartbeat:Fire(0.1)
end
assert(marquee.label.Position.X.Offset == offset, "hidden marquee still moving")
MiniBlock:SetVisible(true)
long.Text = "OK"
long:GetPropertyChangedSignal("Text"):Fire()
assert(not marquee.viewport.Visible and long.TextTransparency == 0, "short text still scrolling")
textScope:Destroy()
long:Destroy()
-- Live panel language, selected-language error summary, raw trace and automatic copy.
local translated = MiniBlock:Menu("Localized", {
    {
        Name = "Sample",
        NameKey = "sample_feature",
        Type = "toggle",
        Details = { { Name = "Strength", NameKey = "strength", Min = 0, Max = 10 } },
    },
}, { TitleKey = "settings" })
translated:Toggle()
translated:Pin("Sample")
MiniBlock:SetLanguage("zh-cn", false)
assert(
    translated.header.Text == "界面设置"
        and translated.controls.Sample.row.Text:match("示例功能"),
    "Chinese panel not applied"
)
MiniBlock:SetLanguage("en", false)
assert(
    translated.header.Text == "Settings"
        and translated.controls.Sample.shortcut.Text:match("Sample feature"),
    "English shortcut not applied"
)
-- Native-looking indicators, expanded choices and controlled values.
local switchCalls, checkboxCalls, choiceCalls, colorCalls, inputCalls = 0, 0, 0, 0, 0
local externalValue, externalNote = false, "saved"
local gallery = MiniBlock:Menu("Control regression", {
    {
        Name = "Switch",
        Type = "toggle",
        Status = false,
        Callback = function()
            switchCalls = switchCalls + 1
        end,
    },
    {
        Name = "Checked",
        Type = "checkbox",
        Default = true,
        Callback = function()
            checkboxCalls = checkboxCalls + 1
        end,
    },
    {
        Name = "Choices",
        Type = "dropdown",
        Default = "Two",
        Options = { "One", "Two", "Three" },
        Callback = function()
            choiceCalls = choiceCalls + 1
        end,
    },
    {
        Name = "Palette",
        Type = "color",
        Options = { "#FF0000", "00FF00", "not-a-color" },
        Callback = function()
            colorCalls = colorCalls + 1
        end,
    },
    {
        Name = "Editor",
        Type = "input",
        Default = "saved",
        GetValue = function()
            return externalNote
        end,
        Callback = function(value)
            inputCalls = inputCalls + 1
            externalNote = value
        end,
    },
    {
        Name = "External",
        Type = "toggle",
        Status = false,
        GetValue = function()
            return externalValue
        end,
    },
    { Name = "Nested", Type = "submenu", Options = { { Name = "Child", Type = "checkbox" } } },
})
gallery:Toggle()
local switch = gallery.controls.Switch
local checkbox = gallery.controls.Checked
assert(
    switch.face.track.Name == "SwitchTrack" and switch.face.knob.Name == "SwitchThumb",
    "geometric switch missing"
)
local offPosition = switch.face.knob.Position.X.Offset
press(switch.row, false)
assert(
    gallery:Get("Switch") == true
        and switchCalls == 1
        and switch.face.knob.Position.X.Offset > offPosition,
    "switch click did not move thumb once"
)
local primaryPress = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(25, 25) }
local secondaryPress = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(26, 25) }
switch.row.InputBegan:Fire(primaryPress)
switch.row.InputBegan:Fire(secondaryPress)
input.InputEnded:Fire(secondaryPress)
switch.row.Activated:Fire(secondaryPress)
assert(switchCalls == 1, "secondary press stole button gesture")
input.InputEnded:Fire(primaryPress)
switch.row.Activated:Fire(primaryPress)
switch.row.Activated:Fire(primaryPress)
assert(switchCalls == 2, "primary press was lost or activated twice")
switch.row.Activated:Fire({ UserInputType = Enum.UserInputType.Keyboard })
assert(switchCalls == 3, "keyboard activation stopped working")
local mousePress =
    { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(25, 25) }
local mouseRelease =
    { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(25, 25) }
switch.row.InputBegan:Fire(mousePress)
input.InputEnded:Fire(mouseRelease)
switch.row.Activated:Fire(mousePress)
switch.row.Activated:Fire(mouseRelease)
assert(switchCalls == 4, "mouse button objects lost or duplicated activation")
-- Real mobile engines report Activated before the global release; the click must survive.
local gestureCalls = 0
local gestureMenu = MiniBlock:Menu("Gestures", {
    {
        Name = "Tap",
        Type = "button",
        Callback = function()
            gestureCalls = gestureCalls + 1
        end,
    },
})
local tapRow = gestureMenu.controls.Tap.row
local function tapTouch(x, y)
    return { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(x, y) }
end
local earlyTouch = tapTouch(20, 20)
tapRow.InputBegan:Fire(earlyTouch)
tapRow.Activated:Fire(earlyTouch)
input.InputEnded:Fire(earlyTouch)
assert(gestureCalls == 1, "Activated before InputEnded lost the click")
flush()
assert(gestureCalls == 1, "early activation clicked twice")
local earlyMouseDown =
    { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(20, 20) }
local earlyMouseUp =
    { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(20, 20) }
tapRow.InputBegan:Fire(earlyMouseDown)
tapRow.Activated:Fire(earlyMouseDown)
input.InputEnded:Fire(earlyMouseUp)
flush()
assert(gestureCalls == 2, "mouse release object blocked early activation")
local silentTouch = tapTouch(20, 20)
tapRow.InputBegan:Fire(silentTouch)
input.InputEnded:Fire(silentTouch)
assert(gestureCalls == 2, "release clicked inside the activation window")
flush()
assert(gestureCalls == 3, "missing Activated never fell back to the release")
local draggedTouch = tapTouch(20, 20)
tapRow.InputBegan:Fire(draggedTouch)
draggedTouch.Position = Vector2.new(70, 20)
input.InputChanged:Fire(draggedTouch)
input.InputEnded:Fire(draggedTouch)
tapRow.Activated:Fire(draggedTouch)
flush()
assert(gestureCalls == 3, "drag also activated a click")
local cancelledTouch = tapTouch(20, 20)
tapRow.InputBegan:Fire(cancelledTouch)
cancelledTouch.UserInputState = Enum.UserInputState.Cancel
input.InputEnded:Fire(cancelledTouch)
tapRow.Activated:Fire(cancelledTouch)
flush()
assert(gestureCalls == 3, "cancelled press activated a click")
local focusTouch = tapTouch(20, 20)
tapRow.InputBegan:Fire(focusTouch)
input.WindowFocusReleased:Fire()
tapRow.Activated:Fire(focusTouch)
flush()
assert(gestureCalls == 3, "focus loss activated a click")
-- Long holds suppress the click in either event order.
local holdCalls = 0
local holdMenu = MiniBlock:Menu("Hold order", {
    {
        Name = "Hold",
        Type = "toggle",
        Status = false,
        Callback = function()
            holdCalls = holdCalls + 1
        end,
    },
})
local holdRow = holdMenu.controls.Hold.row
local holdTouch = tapTouch(20, 20)
holdRow.InputBegan:Fire(holdTouch)
flush()
holdRow.Activated:Fire(holdTouch)
input.InputEnded:Fire(holdTouch)
flush()
assert(holdCalls == 0 and holdMenu.controls.Hold.shortcut, "hold clicked before release")
local shortTouch = tapTouch(20, 20)
holdRow.InputBegan:Fire(shortTouch)
input.InputEnded:Fire(shortTouch)
holdRow.Activated:Fire(shortTouch)
assert(holdCalls == 1, "short tap after hold was lost")
local earlyToggle = tapTouch(20, 20)
holdRow.InputBegan:Fire(earlyToggle)
holdRow.Activated:Fire(earlyToggle)
input.InputEnded:Fire(earlyToggle)
assert(holdCalls == 2, "early activation lost on a toggle")
-- Transparent surfaces still show press feedback through their outline.
local feedbackButton = Instance.new("TextButton")
feedbackButton.BackgroundTransparency = 1
feedbackButton.Parent = playerGui
local feedbackScope = MiniBlock.U.Scope()
MiniBlock.U.feedback(feedbackButton, feedbackScope)
feedbackButton.InputBegan:Fire(tapTouch(4, 4))
assert(feedbackButton.BackgroundTransparency < 1, "transparent press feedback invisible")
input.InputEnded:Fire(tapTouch(4, 4))
feedbackScope:Destroy()
local quietButton = Instance.new("TextButton")
quietButton.BackgroundTransparency = 1
quietButton.Parent = playerGui
local quietScope = MiniBlock.U.Scope()
MiniBlock.Config.HoverEffects = false
MiniBlock.U.feedback(quietButton, quietScope)
quietButton.InputBegan:Fire(tapTouch(2, 2))
assert(quietButton.BackgroundTransparency == 1, "feedback ignored the disabled preference")
input.InputEnded:Fire(tapTouch(2, 2))
quietScope:Destroy()
MiniBlock.Config.HoverEffects = true
assert(
    checkbox.face.track.Name == "Checkbox"
        and checkbox.face.knob.Name == "Checkmark"
        and checkbox.face.knob.Size.X.Scale == 1
        and checkbox.face.knob:FindFirstChild("Tick").Image == "rbxassetid://93898873302694",
    "checkbox mark missing"
)
assert(
    not MiniBlock._statusRows.Checked and gallery:Pin("Checked"),
    "checkbox feature status or shortcut is wrong"
)
gallery:Unpin("Checked")
press(checkbox.row, false)
assert(
    gallery:Get("Checked") == false and checkboxCalls == 1 and checkbox.face.knob.Size.X.Scale == 0,
    "checkbox click failed"
)
gallery:Set("Checked", true)
assert(
    checkboxCalls == 2 and checkbox.face.knob.Size.X.Scale == 1,
    "checkbox Set callback/state failed"
)
externalValue = true
MiniBlock:_RefreshMenus()
assert(gallery:Get("External") == true, "controlled switch did not refresh")
MiniBlock:SetStylePreset("Square", false)
assert(
    corner(switch.face.track).CornerRadius.Scale == 1
        and corner(switch.face.knob).CornerRadius.Scale == 1,
    "square preset flattened switch geometry"
)
local choices = gallery.controls.Choices
local palette = gallery.controls.Palette
local beforePickerScopes = scopeCount()
press(choices.row, false)
assert(
    choices.open
        and #choices.pickerItems == 3
        and gallery:Get("Choices") == "Two"
        and choiceCalls == 0,
    "dropdown cycled instead of opening"
)
do
    local picker, content = choices.picker, choices.pickerContent
    assert(
        picker
            and content
            and content.Position.Y.Offset + content.Size.Y.Offset <= picker.Size.Y.Offset,
        "dropdown content is clipped by its window"
    )
    for index = 2, #choices.pickerItems do
        local previous = choices.pickerItems[index - 1].row
        local current = choices.pickerItems[index].row
        assert(
            previous.Position.Y.Offset + previous.Size.Y.Offset <= current.Position.Y.Offset,
            "dropdown rows overlap"
        )
    end
end
assert(
    choices.picker.Position.Y.Offset >= choices.row.Position.Y.Offset + choices.row.Size.Y.Offset,
    "choice list overlaps caption"
)
press(choices.pickerItems[3].row, false)
assert(
    choices.open and gallery:Get("Choices") == "Three" and choiceCalls == 1,
    "single dropdown closed early or lost the value"
)
choices:SetOpen(false)
__mbScCalls = 0
__mbScMenu = MiniBlock:Menu("Shortcut button test", {
    {
        Name = "Run shortcut",
        Type = "button",
        Callback = function()
            __mbScCalls = __mbScCalls + 1
        end,
    },
})
assert(__mbScMenu:Pin("Run shortcut"), "button shortcut pin failed")
press(__mbScMenu.controls["Run shortcut"].shortcut, false)
assert(__mbScCalls == 1, "button shortcut callback failed")
__mbScMenu:Destroy()

__mbMultiMenu = MiniBlock:Menu("Multi test", {
    {
        Name = "Multi choices",
        Type = "dropdown",
        Multi = true,
        Options = { "A", "B", "C" },
    },
})
__mbMulti = __mbMultiMenu.controls["Multi choices"]
__mbMulti:SetOpen(true)
press(__mbMulti.pickerItems[1].row, false)
press(__mbMulti.pickerItems[3].row, false)
assert(
    __mbMulti.open
        and type(__mbMulti:Get()) == "table"
        and #__mbMulti:Get() == 2
        and __mbMulti:Get()[1] == "A"
        and __mbMulti:Get()[2] == "C",
    "multi dropdown selection failed"
)
assert(
    __mbMulti.pickerItems[1].checkBox
        and __mbMulti.pickerItems[1].check.Visible
        and not __mbMulti.pickerItems[2].check.Visible,
    "multi dropdown checkboxes do not show selected state"
)
__mbMulti:SetOptions({ "A", "B", "D" })
assert(
    __mbMulti.open
        and #__mbMulti:Get() == 1
        and __mbMulti:Get()[1] == "A"
        and #__mbMulti.pickerItems == 3,
    "open multi dropdown did not refresh dynamic options"
)
press(__mbMulti.row, false)
assert(
    not __mbMulti.open and #__mbMulti:Get() == 1,
    "multi dropdown did not close from its creator row"
)
__mbMultiMenu:Destroy()

__mbStrictMenu = MiniBlock:Menu("Strict multi test", {
    {
        Name = "Strict choices",
        Type = "dropdown",
        Multi = true,
        AllowNone = false,
        Options = { "A", "B" },
    },
})
__mbStrict = __mbStrictMenu.controls["Strict choices"]
__mbStrict:Set({ "A" })
assert(__mbStrict:ToggleChoice("A") == false, "AllowNone=false allowed clearing")
assert(#__mbStrict:Get() == 1 and __mbStrict:Get()[1] == "A", "last choice was removed")
__mbStrict:Set({})
assert(#__mbStrict:Get() == 1, "Set({}) bypassed AllowNone")
__mbStrictMenu:Destroy()

__mbDynValues = { "X", "Y" }
__mbDynMenu = MiniBlock:Menu("Dynamic options test", {
    {
        Name = "Dynamic choices",
        Type = "dropdown",
        Options = function()
            return __mbDynValues
        end,
    },
})
__mbDyn = __mbDynMenu.controls["Dynamic choices"]
__mbDyn:SetOpen(true)
assert(#__mbDyn.pickerItems == 2, "dynamic option function was not read")
__mbDynValues = { "Z" }
__mbDyn:RefreshOptions()
assert(__mbDyn.open and #__mbDyn.pickerItems == 1, "dynamic option refresh failed while open")
press(__mbDyn.row, false)
__mbDynMenu:Destroy()

for _ = 1, 8 do
    choices:SetOpen(true)
    choices:SetOpen(false)
end
if scopeCount() ~= beforePickerScopes then
    print("LEAK DELTA", scopeCount() - beforePickerScopes)
end
assert(scopeCount() == beforePickerScopes, "picker open/close leaked scopes")
choices:SetOpen(true)
__mbAnchorX = choices.picker.Position.X.Offset
__mbAnchorY = choices.picker.Position.Y.Offset
MiniBlock:_RefreshMenus()
assert(
    choices.picker
        and choices.picker.Position.X.Offset == __mbAnchorX
        and choices.picker.Position.Y.Offset == __mbAnchorY,
    "menu relayout moved the floating picker"
)
choices:SetOpen(false)
do
    local function clickAt(button, point)
        local event = { UserInputType = Enum.UserInputType.Touch, Position = point }
        button.InputBegan:Fire(event)
        input.InputEnded:Fire(event)
        button.Activated:Fire()
    end
    choices:SetOpen(false)
    clickAt(choices.row, Vector2.new(120, 160))
    assert(choices.open, "row-created dropdown did not open")
    __mbPickerX = choices.picker.Position.X.Offset
    __mbPickerY = choices.picker.Position.Y.Offset
    choices:SetOpen(false)
    clickAt(choices.row, Vector2.new(360, 240))
    assert(
        choices.open
            and (
                choices.picker.Position.X.Offset ~= __mbPickerX
                or choices.picker.Position.Y.Offset ~= __mbPickerY
            ),
        "reopened dropdown reused the old row anchor"
    )
    choices:SetOpen(false)
end
choices:SetOpen(true)
local edgeCanvas = MiniBlock.U.canvasSize()
choices:SetOpen(false)
choices:SetOpen(true, Vector2.new(edgeCanvas.X - 4, 120))
assert(
    choices.picker.Position.X.Offset + choices.picker.Size.X.Offset <= edgeCanvas.X,
    "edge dropdown did not flip into the viewport"
)
choices:SetOpen(false)
choices:SetOpen(true)
choices.picker:Destroy()
assert(
    not choices.open and not choices.pickerScope and scopeCount() == beforePickerScopes,
    "external picker destruction leaked state"
)
choices:SetOpen(true)
palette:SetOpen(true)
assert(
    not choices.open and palette.open and #palette.pickerItems == 2,
    "multiple pickers or invalid palette item"
)
local colorBody = palette.pickerContent:FindFirstChild("ColorPickerBody")
assert(
    colorBody
        and colorBody:FindFirstChild("ColorPreview")
        and colorBody:FindFirstChild("HexInput")
        and colorBody:FindFirstChild("RTrack")
        and colorBody:FindFirstChild("GTrack")
        and colorBody:FindFirstChild("BTrack"),
    "visual color picker UI missing"
)
assert(
    colorBody.Position.Y.Offset + colorBody.Size.Y.Offset <= palette.pickerListTop,
    "color picker body overlaps the color list"
)
press(palette.pickerItems[2].row, false)
local selected = gallery:Get("Palette")
assert(
    typeof(selected) == "Color3" and selected.G == 1 and selected.R == 0 and colorCalls == 1,
    "palette did not return selected Color3"
)
local editor = gallery.controls.Editor
assert(
    editor.inputLabel
        and editor.inputLabel.Text == "Editor"
        and editor.row.Position.Y.Offset
            >= editor.inputLabel.Position.Y.Offset + editor.inputLabel.Size.Y.Offset,
    "input caption missing or overlaps value"
)
editor.row.Focused:Fire()
editor.row.Text = "draft"
externalNote = "updated externally"
MiniBlock:SetTheme("Rose", false)
assert(editor.row.Text == "draft", "theme refresh replaced focused draft")
editor.row.FocusLost:Fire(true)
assert(
    gallery:Get("Editor") == "draft" and externalNote == "draft" and inputCalls == 1,
    "input submit failed"
)
externalNote = "synced"
MiniBlock:_RefreshMenus()
assert(editor.row.Text == "synced", "unfocused input did not refresh")
choices:SetOpen(true)
gallery:Toggle()
assert(choices.open, "collapse closed the picker")
gallery:Toggle()
choices:SetOpen(false)
press(gallery.controls.Nested.row, false)
assert(
    gallery.children.Nested and gallery.children.Nested.controls.Child,
    "nested controls missing"
)
choices:SetOpen(true)
gallery.controls.Choices.row:Destroy()
assert(
    not gallery.controls.Choices and not choices.pickerScope,
    "external row destruction leaked picker"
)
gallery:Destroy()
assert(not MiniBlock.menus["Control regression"], "control gallery not destroyed")
local beforeExternalMenu = scopeCount()
local externalMenu = MiniBlock:Menu(
    "External menu",
    { { Name = "Picker", Type = "dropdown", Options = { "A", "B" } } }
)
externalMenu.controls.Picker:SetOpen(true)
externalMenu.frame:Destroy()
assert(
    not MiniBlock.menus["External menu"] and scopeCount() == beforeExternalMenu,
    "external menu destruction leaked resources"
)
MiniBlock:ResetSettings(false)
-- Deferred slider gestures keep configuration stable until their own release.
local sliderCommits, liveCalls, scaleValue = 0, 0, MiniBlock.Config.UIScale
local deferredOption = {
    Name = "Deferred sliders",
    Type = "button",
    Details = {
        {
            Name = "Scale",
            Min = 65,
            Max = 150,
            Step = 1,
            Default = scaleValue * 100,
            CommitOnRelease = true,
            GetValue = function()
                return scaleValue * 100
            end,
            Callback = function(value)
                sliderCommits = sliderCommits + 1
                scaleValue = value / 100
                MiniBlock:SetAppearance({ UIScale = scaleValue }, false)
            end,
        },
        {
            Name = "Live",
            Min = 0,
            Max = 100,
            Step = 5,
            Default = 0,
            Callback = function()
                liveCalls = liveCalls + 1
            end,
        },
    },
}
local sliders = MiniBlock:Menu("Slider regression", { deferredOption })
local sliderControl = sliders.controls["Deferred sliders"]
local sliderWindow = MiniBlock._OpenDetail(deferredOption, sliderControl.detailButton)
local sliderRows = sliderWindow:FindFirstChild("Controls")
local scaleRow = sliderRows:FindFirstChild("MiniBlockSlider_Scale")
local scaleTrack = scaleRow:FindFirstChild("Track")
assert(scaleTrack:FindFirstChild("Thumb"), "slider thumb missing")
local function sliderTouch(track, ratio, kind)
    return {
        UserInputType = kind or Enum.UserInputType.Touch,
        Position = Vector2.new(
            track.AbsolutePosition.X + track.AbsoluteSize.X * ratio,
            track.AbsolutePosition.Y + 3
        ),
    }
end
local beforeScale = MiniBlock._globalScale.Scale
local firstTouch = sliderTouch(scaleTrack, 0.2)
scaleTrack.InputBegan:Fire(firstTouch)
assert(sliderCommits == 0 and MiniBlock._globalScale.Scale == beforeScale, "scale applied on press")
local secondTouch = sliderTouch(scaleTrack, 1)
scaleTrack.InputBegan:Fire(secondTouch)
input.InputChanged:Fire(secondTouch)
input.InputEnded:Fire(secondTouch)
input.InputEnded:Fire({
    UserInputType = Enum.UserInputType.MouseButton1,
    Position = secondTouch.Position,
})
assert(sliderCommits == 0, "unrelated pointer committed scale")
firstTouch.Position = sliderTouch(scaleTrack, 0.8).Position
input.InputChanged:Fire(firstTouch)
assert(
    sliderCommits == 0 and MiniBlock._globalScale.Scale == beforeScale,
    "scale applied before release"
)
local previewText = scaleRow:FindFirstChild("ValueLabel").Text
MiniBlock:SetAppearance({ CornerRadius = 19 }, false)
assert(
    scaleRow:FindFirstChild("ValueLabel").Text == previewText,
    "GetValue overwrote active preview"
)
input.InputEnded:Fire(firstTouch)
assert(
    sliderCommits == 1 and math.abs(scaleValue - 1.33) < 0.001,
    "touch release did not commit final stepped value once"
)
input.InputEnded:Fire(firstTouch)
assert(sliderCommits == 1, "duplicate release committed twice")
-- Mouse movement is paired with the initiating button, not the touch stream.
local mouseDown = sliderTouch(scaleTrack, 0.1, Enum.UserInputType.MouseButton1)
scaleTrack.InputBegan:Fire(mouseDown)
local movement = sliderTouch(scaleTrack, 0.4, Enum.UserInputType.MouseMovement)
input.InputChanged:Fire(movement)
input.InputEnded:Fire(sliderTouch(scaleTrack, 0.95))
assert(sliderCommits == 1, "touch ended a mouse gesture")
input.InputEnded:Fire({
    UserInputType = Enum.UserInputType.MouseButton1,
    Position = Vector2.new(0, 0),
})
assert(
    sliderCommits == 2 and math.abs(scaleValue - 0.99) < 0.001,
    "mouse release lost last movement"
)
-- A refresh during the drag must not change the coordinate mapping.
local frozenLeft, frozenWidth = scaleTrack.AbsolutePosition.X, scaleTrack.AbsoluteSize.X
local frozenTouch = sliderTouch(scaleTrack, 0.2)
scaleTrack.InputBegan:Fire(frozenTouch)
MiniBlock:SetAppearance({ WindowPadding = 16 }, false)
frozenTouch.Position = Vector2.new(frozenLeft + frozenWidth * 0.6, scaleTrack.AbsolutePosition.Y)
input.InputChanged:Fire(frozenTouch)
input.InputEnded:Fire(frozenTouch)
assert(
    sliderCommits == 3 and math.abs(scaleValue - 1.16) < 0.001,
    "layout refresh changed gesture coordinates"
)
-- Programmatic setters supersede pending gestures without firing by default.
local cancelledTouch = sliderTouch(scaleTrack, 0.9)
scaleTrack.InputBegan:Fire(cancelledTouch)
deferredOption.__setters.Scale(100, false)
input.InputEnded:Fire(cancelledTouch)
assert(
    sliderCommits == 3 and deferredOption.Details[1].Default == 100,
    "setter did not cancel pending gesture"
)
local cancelTouch = sliderTouch(scaleTrack, 0.7)
scaleTrack.InputBegan:Fire(cancelTouch)
cancelTouch.UserInputState = Enum.UserInputState.Cancel
input.InputEnded:Fire(cancelTouch)
assert(sliderCommits == 3, "cancelled input committed")
local hiddenTouch = sliderTouch(scaleTrack, 0.8)
scaleTrack.InputBegan:Fire(hiddenTouch)
MiniBlock._OpenDetail(deferredOption, sliderControl.detailButton)
input.InputEnded:Fire(hiddenTouch)
assert(sliderCommits == 3, "hidden detail committed pending gesture")
MiniBlock._OpenDetail(deferredOption, sliderControl.detailButton)
local rootHiddenTouch = sliderTouch(scaleTrack, 0.6)
scaleTrack.InputBegan:Fire(rootHiddenTouch)
MiniBlock:SetVisible(false)
input.InputEnded:Fire(rootHiddenTouch)
MiniBlock:SetVisible(true)
assert(sliderCommits == 3, "hidden root committed pending gesture")
local liveTrack = sliderRows:FindFirstChild("MiniBlockSlider_Live"):FindFirstChild("Track")
local liveBefore = liveCalls
local liveTouch = sliderTouch(liveTrack, 0.32)
liveTrack.InputBegan:Fire(liveTouch)
assert(liveCalls == liveBefore, "slider committed on touch-down")
liveTouch.Position = sliderTouch(liveTrack, 0.62).Position
input.InputChanged:Fire(liveTouch)
assert(
    liveCalls == liveBefore + 1 and deferredOption.Details[2].Default == 60,
    "live slider or step rounding changed"
)
liveTouch.Position = sliderTouch(liveTrack, 1).Position
input.InputChanged:Fire(liveTouch)
input.InputEnded:Fire(liveTouch)
assert(
    liveCalls == liveBefore + 2 and deferredOption.Details[2].Default == 100,
    "live release duplicated callback"
)
-- A vertical swipe belongs to the scrolling frame, not the slider.
local vertical = sliderTouch(liveTrack, 0.4)
local verticalCalls, verticalValue = liveCalls, deferredOption.Details[2].Default
liveTrack.InputBegan:Fire(vertical)
vertical.Position = Vector2.new(vertical.Position.X, vertical.Position.Y + 36)
input.InputChanged:Fire(vertical)
input.InputEnded:Fire(vertical)
assert(
    liveCalls == verticalCalls and deferredOption.Details[2].Default == verticalValue,
    "vertical scroll changed a slider"
)
local destroyTouch = sliderTouch(scaleTrack, 0.9)
scaleTrack.InputBegan:Fire(destroyTouch)
sliders:Destroy()
input.InputEnded:Fire(destroyTouch)
assert(sliderCommits == 3, "destroyed slider committed pending gesture")
-- Text icons: built-in lucide-style names, custom glyphs, menus, rows and notices.
assert(MiniBlock:RegisterIcon("test-star", "★"), "custom icon registration failed")
assert(MiniBlock:IconText("lucide:home", "Home") == "Home", "built-in icon missing")
assert(MiniBlock:IconText("test-star", "X") == "★ X", "custom icon missing")
assert(MiniBlock:IconText("unknown-name", "X") == "X", "unknown icon should be omitted")
assert(MiniBlock:IconText("★", "X") == "★ X", "literal glyph missing")
do
    local rich = MiniBlock.U.RichText(
        "**Bold** *Italic* ~~Strike~~ __Under__ `code` "
            .. "[color=#FF0000]Red[/color] [color=red]Named[/color]"
    )
    assert(
        rich:find("<b>Bold</b>", 1, true)
            and rich:find("<i>Italic</i>", 1, true)
            and rich:find("<s>Strike</s>", 1, true)
            and rich:find("<u>Under</u>", 1, true)
            and rich:find('<font color="#FF0000">Red</font>', 1, true)
            and rich:find('<font color="#FF5555">Named</font>', 1, true),
        "rich text markdown failed: " .. rich
    )
    assert(
        MiniBlock.U.RichText("### Heading"):find("<b><font", 1, true),
        "rich text heading failed"
    )
    assert(
        MiniBlock.U.ColorText("X", "#00FF00") == '<font color="#00FF00">X</font>',
        "custom text color failed"
    )
    local richMenu = MiniBlock:Menu("**Rich**", {
        { Name = "**Option**", Type = "button" },
    })
    assert(
        richMenu.header.RichText and richMenu.header.Text:find("<b>Rich</b>", 1, true),
        "menu title did not use rich text"
    )
    assert(
        richMenu.controls["**Option**"].row.RichText
            and richMenu.controls["**Option**"].row.Text:find("<b>Option</b>", 1, true),
        "option label did not use rich text"
    )
    richMenu:Destroy()
end
local iconMenu = MiniBlock:Menu("Icon menu", {
    { Name = "Icon button", Type = "button", Icon = "lucide:bell" },
    { Name = "Icon switch", Type = "toggle", Icon = "lucide:zap" },
}, { Icon = "lucide:home" })
assert(
    iconMenu.headerIcon.Visible and iconMenu.headerIcon.Image == "rbxassetid://98755624629571",
    "menu header image icon missing"
)
local buttonIcon = iconMenu.controls["Icon button"].row:FindFirstChild("Icon")
assert(
    buttonIcon and buttonIcon.Image == "rbxassetid://97392696311902",
    "button row image icon missing"
)
local buttonPadding = iconMenu.controls["Icon button"].row:FindFirstChildOfClass("UIPadding")
assert(
    buttonPadding and buttonPadding.PaddingLeft.Offset > 0 and buttonIcon.Position.X.Offset < 0,
    "image icon still overlaps row text"
)
assert(iconMenu.headerIcon.Position.X.Offset < 0, "menu icon still overlaps the title")
local switchIcon = iconMenu.controls["Icon switch"].face.icon
assert(
    switchIcon and switchIcon.Image == "rbxassetid://130551565616516",
    "toggle image icon missing"
)
local iconNotice = MiniBlock:Notify("Icon notice", "Body", true, { Icon = "lucide:bell" })
assert(
    iconNotice
        and iconNotice:FindFirstChild("Icon")
        and iconNotice:FindFirstChild("Icon").Image == "rbxassetid://97392696311902",
    "notification image icon missing"
)
MiniBlock:_ClearNotifications()
iconMenu:Destroy()
-- Non-common names are fetched from the same Footagesus/Icons packs as WindUI.
local oldHttpGet = game.HttpGet
local oldLoadstring = loadstring
loadstring = loadstring or load
game.HttpGet = function(_, url)
    assert(url:find("/lucide/", 1, true), "unexpected icon pack URL")
    return "return {['a-arrow-down']='rbxassetid://999'}"
end
local fetchedIcon = MiniBlock.U.ResolveIcon("lucide:a-arrow-down")
assert(fetchedIcon and fetchedIcon.image == "rbxassetid://999", "remote icon pack was not loaded")
game.HttpGet = oldHttpGet
loadstring = oldLoadstring
services.CoreGui = Instance.new("ScreenGui")
MiniBlock.Config.GuiParent = "core"
assert(MiniBlock.U.uiParent() == services.CoreGui, "CoreGui was not preferred")
MiniBlock.Config.GuiParent = "player"
assert(MiniBlock.U.uiParent() == playerGui, "PlayerGui preference was ignored")
assert(MiniBlock:SetGuiParent("core", false) and MiniBlock.Config.GuiParent == "core")
assert(not MiniBlock:SetGuiParent("invalid", false), "invalid GuiParent accepted")
services.CoreGui = nil
local profileOk, profilePath = MiniBlock:UseConfig("test_profile", { Fresh = true, Load = true })
assert(profileOk and profilePath == "MiniBlock/config/test_profile.json", "config profile failed")
assert(MiniBlock.Config.ConfigPath == profilePath, "config profile path not stored")
assert(not MiniBlock:UseConfig("bad..name", { Load = false }), "invalid profile accepted")
MiniBlock:SetConfigPath("MiniBlock/settings.json", false)
MiniBlock:ResetSettings(false)
assert(#failures == 0, table.concat(failures, "\n"))
local expectedWarnings = #failures
local beforeCopies = copies
MiniBlock.Utilities.call("regression.callback", function()
    error("intentional regression failure")
end)
assert(
    copies == beforeCopies + 1
        and clipboard:match("MiniBlock%-E2002")
        and clipboard:match("Callback execution failed")
        and clipboard:match("Traceback:"),
    "English automatic report missing"
)
local report = MiniBlock:GetErrors()[#MiniBlock:GetErrors()]
assert(
    report.trace:match("regression.lua") and report.context == "regression.callback",
    "trace/context missing"
)
MiniBlock:ReportError(
    report.code,
    report.context,
    { message = report.detail, trace = report.trace }
)
assert(
    copies == beforeCopies + 1 and MiniBlock.errors[#MiniBlock.errors].count == 2,
    "duplicate copied repeatedly"
)
MiniBlock:SetLanguage("zh-cn", false)
MiniBlock:ReportError("MiniBlock-E9001", "regression.chinese", "test", { Popup = false })
assert(clipboard:match("诊断错误"), "Chinese error missing")
MiniBlock.Config.AutoCopyErrors = false
local previousCopies = copies
MiniBlock:ReportError("MiniBlock-E9001", "regression.disabled", "test", { Popup = false })
assert(copies == previousCopies, "disabled auto-copy ignored")
MiniBlock.Config.AutoCopyErrors = true
local copyAPI = setclipboard
setclipboard = nil
MiniBlock:ReportError("MiniBlock-E9001", "regression.unsupported", "test", { Popup = false })
local supported = MiniBlock:CopyError()
assert(not supported and #MiniBlock:GetErrors() > 0, "missing clipboard lost history")
setclipboard = copyAPI
assert(#failures == expectedWarnings + 4, "unexpected error/warning recursion")
failures = {}
MiniBlock:Destroy()
assert(next(MiniBlock._scopes) == nil and next(MiniBlock.menus) == nil, "resource leak")
for _, listener in ipairs(heartbeat.listeners) do
    assert(not listener.live, "marquee connection leaked")
end
-- Exercise real entry loader and Demo wiring with the same model.
loadstring = load
__mbNormalGet = game.HttpGet
game.HttpGet = function(_, url)
    if url:match("/loader/MiniBlock%.luau$") then
        local file = assert(io.open("loader/MiniBlock.lua", "r"))
        local source = file:read("*a")
        file:close()
        return source
    end
    local moduleName = url:match("/([%w_]+)%.luau$")
    assert(moduleName, "unexpected loader URL " .. tostring(url))
    local file = assert(io.open("modules/" .. moduleName .. ".lua", "r"))
    local source = file:read("*a")
    file:close()
    return source
end
local loaded = assert(loadfile("loader/MiniBlock.lua"))()
assert(
    loaded and loaded.Version == "12.3.18.0" and loaded.ReportError and loaded.SetNotificationLayout
)
assert(loadfile("Demo.lua"))()
assert(
    loaded.menus.Showcase and loaded.menus.Settings and loaded.menus.Utilities,
    "Demo menus missing"
)
local panelA = loaded:Menu("Shared title", {
    { Name = "A", Type = "button" },
}, { Id = "panel-a", Title = "Panel A" })
local panelB = loaded:Menu("Shared title", {
    { Name = "B", Type = "button" },
}, { Id = "panel-b", Title = "Panel B" })
assert(
    panelA and panelB and loaded.menus["panel-a"] == panelA and loaded.menus["panel-b"] == panelB,
    "multiple panels with independent ids failed"
)
assert(loaded:GetMenu("panel-a") == panelA, "menu lookup by id failed")
assert(#loaded:ListMenus() >= 2, "menu list did not include panels")
assert(loaded:DestroyMenu("panel-a"), "menu destroy by id failed")
assert(
    not loaded.menus["panel-a"] and loaded.menus["panel-b"] == panelB,
    "destroy removed the wrong panel"
)
panelB:Destroy()
do
    local confirmed, cancelled = false, false
    local dialog = loaded:Confirm({
        Title = "Danger",
        Message = "Proceed?",
        OnConfirm = function()
            confirmed = true
        end,
        OnCancel = function()
            cancelled = true
        end,
    })
    assert(dialog and dialog.Frame and loaded._confirmDialog == dialog, "confirm dialog missing")
    assert(dialog.Frame:FindFirstChild("ConfirmCancel"), "confirm cancel button missing")
    dialog:Confirm()
    assert(confirmed and not loaded._confirmDialog, "confirm callback failed")
    local fallbackConfirm = loaded:Confirm({
        Title = "Fallback",
        Buttons = { { Name = "OnlyClose", Text = "OK" } },
    })
    assert(
        fallbackConfirm:Confirm() == false and not loaded._confirmDialog,
        "confirm fallback wrong"
    )
    local second = loaded:Confirm({
        Message = "Cancel me",
        OnCancel = function()
            cancelled = true
        end,
    })
    second:Cancel()
    assert(cancelled and not loaded._confirmDialog, "cancel callback failed")
    local received
    local custom = loaded:Dialog({
        Title = "Edit",
        Inputs = {
            { Name = "note", Label = "Note", Default = "initial" },
        },
        Code = { Text = "print('hello')", Copyable = true },
        Buttons = {
            {
                Name = "DialogSave",
                Text = "Save",
                Icon = "lucide:save",
                Style = "primary",
                Callback = function(values)
                    received = values.note
                end,
            },
            { Name = "DialogCancel", Text = "Cancel", Icon = "lucide:x" },
        },
    })
    assert(custom and custom.Frame:FindFirstChild("DialogBody"), "custom dialog missing")
    assert(custom:SetValue("note", "changed"), "dialog input setter failed")
    local body = custom.Frame:FindFirstChild("DialogBody")
    assert(
        body:FindFirstChild("DialogInput_1") and body:FindFirstChild("DialogCode"),
        "dialog content missing"
    )
    __mbCopyControl = body:FindFirstChild("DialogCode"):FindFirstChild("CopyCode")
    assert(__mbCopyControl, "dialog copy control missing")
    local copiesBefore = copies
    press(body:FindFirstChild("DialogCode"), false)
    assert(copies == copiesBefore, "clicking the code body copied automatically")
    press(__mbCopyControl, false)
    assert(copies == copiesBefore + 1, "copy icon did not copy")
    custom:Activate("DialogSave")
    assert(received == "changed" and not loaded._dialog, "custom dialog callback failed")
    local closeTest = loaded:Dialog({
        Title = "Close test",
        Buttons = { { Name = "CloseOnly", Text = "Close" } },
    })
    local closeButton = closeTest.Frame:FindFirstChild("DialogClose")
    assert(closeButton, "dialog close button missing")
    press(closeButton, false)
    assert(not loaded._dialog, "dialog close button failed")
    local styleDialog = loaded:Dialog({
        Title = "Border test",
        Inputs = {
            { Name = "one", Label = "One" },
            { Name = "two", Label = "Two" },
            { Name = "three", Label = "Three" },
            { Name = "four", Label = "Four" },
            { Name = "five", Label = "Five" },
            { Name = "six", Label = "Six" },
        },
        Buttons = { { Name = "CloseStyle", Text = "Close" } },
    })
    local dialogBody = styleDialog.Frame:FindFirstChild("DialogBody")
    assert(
        dialogBody.ScrollingEnabled == true
            and dialogBody.CanvasSize.Y.Offset > dialogBody.Size.Y.Offset,
        "dialog long content is not scrollable"
    )
    loaded:SetAppearance({ CornerRadius = 0 }, false)
    local dialogCorner = styleDialog.Frame:FindFirstChildOfClass("UICorner")
    assert(
        dialogCorner and dialogCorner.CornerRadius.Offset == 0,
        "dialog border did not follow appearance"
    )
    loaded:SetAppearance({ CornerRadius = 10 }, false)
    styleDialog:Close()
end
for key, entry in pairs(loaded.Messages) do
    assert(
        type(entry) == "table" and type(entry.en) == "string" and type(entry["zh-cn"]) == "string",
        "translation missing: " .. tostring(key)
    )
end
for code, entry in pairs(loaded.ErrorMessages) do
    assert(
        type(entry) == "table" and type(entry.en) == "string" and type(entry["zh-cn"]) == "string",
        "error translation missing: " .. tostring(code)
    )
end
assert(
    loaded:DetectLanguage() == "en" or loaded:DetectLanguage() == "zh-cn",
    "auto language detection failed"
)
assert(loaded:SetLanguage("auto", false), "auto language mode failed")
loaded:SetLanguage("zh-CN", false)
assert(
    loaded.Config.Language == "zh-cn" and loaded.menus.Showcase.header.Text:find("组件展示"),
    "Chinese language tag was not normalized"
)
assert(loaded.menus.Settings.header.Text:find("设置"), "Chinese settings title missing")
loaded:SetLanguage("en", false)
assert(loaded.menus.Showcase.header.Text:find("Showcase"), "English menu title missing")
assert(
    loaded.menus.Showcase.headerIcon.Visible
        and loaded.menus.Showcase.headerIcon.Image == "rbxassetid://111491139579443",
    "Demo menu icon missing"
)
assert(
    loaded.menus.Showcase.controls["Sample feature"].face.icon
        and loaded.menus.Showcase.controls["Sample feature"].face.icon.Image
            == "rbxassetid://130551565616516",
    "Demo option icon missing"
)
local settings = loaded.menus.Settings
press(settings.controls.Behavior.row, false)
loaded:SetLanguage("zh-cn", false)
assert(settings.children.Behavior.header.Text:find("行为"), "submenu language refresh failed")
loaded:SetLanguage("en", false)
local layout = settings.controls.Layout
loaded._OpenDetail(layout.option, layout.detailButton)
loaded:SetAppearance({ CornerRadius = 21, ControlRadius = 7 }, false)
assert(
    layout.option.Details[4].Default == 21 and layout.option.Details[5].Default == 7,
    "appearance slider did not sync external settings"
)
assert(
    settings.controls.Colors and loaded.menus.Utilities.controls.Diagnostics,
    "complete Demo gallery missing"
)
local observedTypes = {}
local function scanOptions(options)
    for _, option in ipairs(options) do
        observedTypes[option.Type] = true
        if option.Type == "submenu" then
            scanOptions(option.Options)
        end
    end
end
for _, menu in pairs(loaded.menus) do
    local options = {}
    for _, item in ipairs(menu.optionRefs) do
        options[#options + 1] = item.option
    end
    scanOptions(options)
end
for _, kind in ipairs({ "toggle", "checkbox", "button", "input", "dropdown", "color", "submenu" }) do
    assert(observedTypes[kind], "Demo omits " .. kind)
end
for _, slider in ipairs(layout.option.Details) do
    assert(slider.CommitOnRelease == true, "Demo geometry still changes while dragging")
end
local showcaseMenu = loaded.menus.Showcase
press(showcaseMenu.controls.Mode.row, false)
press(showcaseMenu.controls.Mode.pickerItems[3].row, false)
assert(
    showcaseMenu:Get("Mode") == "Detailed" and showcaseMenu.controls.Mode.open,
    "Demo dropdown callback failed or closed early"
)
press(showcaseMenu.controls.Mode.row, false)
press(showcaseMenu.controls["Multi select"].row, false)
press(showcaseMenu.controls["Multi select"].pickerItems[2].row, false)
assert(
    showcaseMenu.controls["Multi select"].open and #showcaseMenu:Get("Multi select") == 2,
    "Demo multi dropdown failed: open="
        .. tostring(showcaseMenu.controls["Multi select"].open)
        .. " multi="
        .. tostring(showcaseMenu.controls["Multi select"].multi)
        .. " type="
        .. type(showcaseMenu:Get("Multi select"))
        .. " count="
        .. tostring(#showcaseMenu:Get("Multi select"))
)
press(showcaseMenu.controls["Multi select"].row, false)
press(showcaseMenu.controls.Color.row, false)
press(showcaseMenu.controls.Color.pickerItems[2].row, false)
assert(showcaseMenu.controls.Color.open, "color picker closed after choosing a color")
press(showcaseMenu.controls.Color.row, false)
press(showcaseMenu.controls.Checkbox.row, false)
press(settings.controls.Colors.row, false)
local themeEditor = settings.children.Colors.controls.accent
local previousBackground = loaded.Theme.bg
local previousAccent = loaded.Theme.accent
themeEditor.row.Focused:Fire()
themeEditor.row.Text = "#12ABCD"
themeEditor.row.FocusLost:Fire(true)
assert(
    loaded.Config.Theme == "Custom"
        and loaded.Theme.bg.R == previousBackground.R
        and math.abs(loaded.Theme.accent.R - 18 / 255) < 0.001,
    "theme editor reset unrelated colors or failed"
)
assert(loaded.Config.Theme == "Custom", "theme selector did not refresh")
press(loaded.menus.Utilities.controls["Pin examples"].row, false)
assert(#loaded._shortcutControls == 1, "Demo pin action failed")
press(loaded.menus.Utilities.controls["Clear shortcuts"].row, false)
assert(#loaded._shortcutControls == 0, "Demo clear action failed")
press(loaded.menus.Utilities.controls["Temporary window"].row, false)
assert(loaded.menus["Temporary window"], "Demo temporary window missing")
press(loaded.menus["Temporary window"].controls.Close.row, false)
assert(not loaded.menus["Temporary window"], "Demo temporary window not destroyed")
press(loaded.menus.Utilities.controls.Notifications.row, false)
local notificationDemo = loaded.menus.Utilities.children.Notifications
for _, name in ipairs({ "Four corners", "Keyed update", "Capacity", "Long text" }) do
    press(notificationDemo.controls[name].row, false)
end
press(loaded.menus.Utilities.controls.Diagnostics.row, false)
local diagnosticsDemo = loaded.menus.Utilities.children.Diagnostics
for _, name in ipairs({ "Error history", "Copy last error" }) do
    press(diagnosticsDemo.controls[name].row, false)
end
-- Top status bar: local clock, runtime, console errors, identifiers and reset.
local bar, info = loaded._toggleBar, loaded._toggleStatusLabel
assert(bar and bar.Parent and info and info.Parent, "status bar missing")
loaded:SetTogglePosition(0, 0, false)
assert(
    loaded.Config.ToggleOffsetX == 0 and loaded.Config.ToggleOffsetY == 0,
    "zero capsule offset was rejected"
)
loaded:ResetTogglePosition()
assert(info.Text:match("%d%d:%d%d:%d%d"), "local clock missing")
assert(info.Text:match(loaded:T("toggle_uptime")), "runtime label missing")
assert(info.Text:match(loaded:T("toggle_errors")), "error label missing")
loaded:SetCapsuleTextColor("#FF0000", false)
loaded:SetCapsuleValueColor("00FF00", false)
assert(
    info.Text:find('color="#FF0000"', 1, true) and info.Text:find('color="#00FF00"', 1, true),
    "capsule custom colors missing"
)
loaded:SetCapsuleColors({ Text = "default", Value = "default" }, false)
assert(
    loaded.Config.CapsuleTextColor == "" and loaded.Config.CapsuleValueColor == "",
    "capsule colors did not reset"
)
loaded:EnableAllStatusFields(false)
for _, key in ipairs({
    "toggle_username",
    "toggle_team",
    "toggle_creator",
    "toggle_genre",
    "toggle_place_version",
    "toggle_game_id",
    "toggle_server_time",
    "toggle_platform",
    "toggle_executor",
    "toggle_device",
    "toggle_input",
    "toggle_resolution",
    "toggle_quality",
    "toggle_locale",
}) do
    assert(info.Text:find(loaded:T(key), 1, true), "NA info field missing: " .. key)
end
loaded:DisableAllStatusFields(false)
do
    loaded:SetToggleStatus({
        Template = "",
        Time = false,
        Uptime = false,
        Errors = false,
        Job = false,
        Place = false,
        Players = false,
        Player = false,
        Ping = false,
        Health = false,
        Position = false,
        Account = false,
    }, false)
    loaded:SetToggleStatus({ Account = true }, false)
    loaded:SetToggleStatus({ Ping = true }, false)
    assert(
        info.Text:find(loaded:T("toggle_account"), 1, true)
            < info.Text:find(loaded:T("toggle_ping"), 1, true),
        "capsule fields do not follow activation order"
    )
    loaded:SetToggleStatus({
        Template = "",
        Time = true,
        Uptime = true,
        Errors = true,
        Job = false,
        Place = false,
        Players = false,
        Player = false,
        Ping = false,
        Health = false,
        Position = false,
        Account = false,
    }, false)
end
game.JobId, game.PlaceId = "job-42", 987
loaded:SetToggleStatus({ Job = true, Place = true, Extra = "custom" }, false)
assert(
    info.Text:match("job%-42") and info.Text:match("987") and info.Text:match("custom"),
    "custom status fields missing: " .. tostring(info.Text)
)
loaded:SetToggleStatus(
    { Template = "{job}@{place}", Job = false, Place = false, Extra = "" },
    false
)
assert(info.Text == "job-42@987", "template tokens failed: " .. tostring(info.Text))
local failingField = function()
    error("field failed")
end
loaded:SetToggleStatus({
    Template = "",
    Time = false,
    Uptime = false,
    Errors = false,
    Extra = "",
    Fields = {
        {
            Name = "Work",
            Get = function()
                return "A1"
            end,
        },
        { Name = "Broken", Get = failingField },
    },
}, false)
assert(
    info.Text:match("Work A1") and not info.Text:match("Broken"),
    "custom runtime fields failed: " .. tostring(info.Text)
)
loaded:SetToggleStatus({ Fields = {} }, false)
services.LogService.MessageOut:Fire("boom", Enum.MessageType.MessageError)
heartbeat:Fire(1.1)
assert((loaded._consoleErrors or 0) == 1, "console error counter missed an error")
loaded._toggleStartedAt = os.time() - 65
loaded:SetToggleStatus({ Template = "", Time = false, Uptime = true, Errors = true }, false)
heartbeat:Fire(1.1)
assert(info.Text:match("01:0%d"), "runtime text wrong: " .. tostring(info.Text))
assert(info.Text:match(loaded:T("toggle_errors") .. " 1"), "error count not rendered")
loaded:_ToggleStatusPanel()
local statusMenu = loaded._statusMenu
assert(
    statusMenu and statusMenu.frame and statusMenu.frame.Parent and statusMenu.frame.Visible,
    "status settings menu missing"
)
press(statusMenu.controls["Basic fields"].row, false)
__mbBasicFields = statusMenu.children["Basic fields"]
assert(__mbBasicFields, "basic field submenu missing")
local timeControl = __mbBasicFields.controls["Local time"]
assert(timeControl and timeControl:Get() == false, "status menu time state wrong")
press(timeControl.row, false)
assert(
    loaded.Config.ToggleShowTime == true and timeControl:Get() == true,
    "status menu toggle failed"
)
assert(
    statusMenu.controls["Language"]
        and statusMenu.controls["Theme"]
        and statusMenu.controls["Save settings"]
        and statusMenu.controls["Reload settings"]
        and statusMenu.controls["Reset defaults"]
        and statusMenu.controls["Copy player info"]
        and statusMenu.controls["Map & server"]
        and statusMenu.controls["System fields"]
        and statusMenu.controls["Open console"]
        and statusMenu.controls["Text color"]
        and statusMenu.controls["Value color"],
    "built-in settings are missing from the capsule menu"
)
press(statusMenu.controls["Player fields"].row, false)
__mbPlayerFields = statusMenu.children["Player fields"]
assert(__mbPlayerFields and __mbPlayerFields.controls["User ID"], "player field submenu missing")
local playerControl = __mbPlayerFields.controls["Player"]
press(playerControl.row, false)
assert(loaded.Config.ToggleShowPlayer == true, "player status toggle failed")
press(playerControl.row, false)
press(statusMenu.controls["Close"].row, false)
assert(not statusMenu.frame.Visible, "status settings menu did not close")
loaded:_ToggleStatusPanel()
assert(statusMenu.frame.Visible, "status settings menu did not reopen")
bar.Position = UDim2.new(0.5, 40, 0, 120)
loaded.Config.ToggleOffsetX, loaded.Config.ToggleOffsetY = 40, 112
press(statusMenu.controls["Reset position"].row, false)
assert(
    loaded.Config.ToggleOffsetX == 0
        and loaded.Config.ToggleOffsetY == 0
        and bar.Position.X.Offset == 0
        and bar.Position.Y.Offset == 8,
    "status bar did not reset to top center"
)
services.LogService.MessageOut:Fire("boom2", Enum.MessageType.MessageError)
heartbeat:Fire(1.1)
press(statusMenu.controls["Clear errors"].row, false)
assert((loaded._consoleErrors or 0) == 0, "error count did not clear")
press(statusMenu.controls["Close"].row, false)
assert(not statusMenu.frame.Visible, "status settings close failed")
-- Branding, settings title, message overrides and external themes.
assert(
    loaded:SetBrand({
        Name = "塔UI",
        CapsuleFormat = "{brand} | {state}",
        SettingsTitle = "塔UI 设置",
    }, false),
    "brand update failed"
)
assert(loaded._toggleButton.Text:find("塔UI |", 1, true), "brand was not applied to the capsule")
loaded:_ToggleStatusPanel()
assert(
    loaded._statusMenu and loaded._statusMenu.title == "塔UI 设置",
    "custom settings title was not applied"
)
press(loaded._statusMenu.controls["Close"].row, false)
local oldHide = loaded.Messages.hide
assert(loaded:SetMessage("hide", "Custom hide", "自定义隐藏"), "message override failed")
assert(
    loaded._toggleButton.Text:find("Custom hide", 1, true),
    "message override did not refresh the capsule"
)
loaded:SetMessage("hide", oldHide.en, oldHide["zh-cn"])
loaded:SetBrand({
    Name = "MiniBlock",
    CapsuleFormat = "{brand} · {state}",
    SettingsTitle = "",
}, false)
local oldHttpGetTheme = game.HttpGet
game.HttpGet = function()
    return "return {accent = Color3.fromRGB(1, 2, 3)}"
end
assert(
    loaded:LoadTheme("ExternalTheme", "https://example.invalid/theme.lua"),
    "external theme load failed"
)
assert(
    loaded.Themes.ExternalTheme and loaded.Themes.ExternalTheme.accent.R > 0,
    "external theme missing"
)
game.HttpGet = oldHttpGetTheme
-- One capsule: both segments live inside the same rounded, non-draggable bar.
assert(bar:FindFirstChildOfClass("UICorner"), "status capsule has no rounded corners")
assert(bar:FindFirstChildOfClass("UIStroke"), "status capsule has no outline")
assert(
    loaded._toggleButton.Parent == bar
        and info.Parent == bar
        and loaded._toggleButton.BackgroundTransparency == 1,
    "status segments are not inside the capsule"
)
assert(
    info.Position.X.Offset >= loaded._toggleButton.Size.X.Offset,
    "status text overlaps the visibility button"
)
local dragTouch = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(30, 30) }
loaded._toggleStatusLabel.InputBegan:Fire(dragTouch)
dragTouch.Position = Vector2.new(90, 60)
input.InputChanged:Fire(dragTouch)
input.InputEnded:Fire(dragTouch)
assert(
    loaded._toggleBar.Position.X.Offset > 0
        and loaded._toggleBar.Position.Y.Offset > 8
        and loaded.Config.ToggleOffsetX > 0
        and loaded._toggleDragging ~= true,
    "status capsule did not drag or save its position"
)
bar.Position = UDim2.new(0.5, 40, 0, 120)
loaded.Config.ToggleOffsetX, loaded.Config.ToggleOffsetY = 40, 112
loaded:ResetTogglePosition(false)
loaded:ToggleStatusPanel()
assert(loaded._statusMenu and loaded._statusMenu.frame.Visible, "settings menu did not open")
loaded:SetAppearance({ TextSize = 16 }, false)
assert(loaded._toggleBar.Size.Y.Offset == 30, "status bar did not follow text size")
assert(loaded._statusMenu.frame.Visible, "appearance change closed the settings menu")
press(loaded._statusMenu.controls["Close"].row, false)
loaded:SetAppearance({ TextSize = 12 }, false)
-- The global visibility button uses the same repaired gesture path.
local toggleTouch = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(30, 30) }
loaded._toggleButton.InputBegan:Fire(toggleTouch)
loaded._toggleButton.Activated:Fire(toggleTouch)
input.InputEnded:Fire(toggleTouch)
assert(loaded._visible == false, "visibility button lost an early activation")
local restoreTouch = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(30, 30) }
loaded._toggleButton.InputBegan:Fire(restoreTouch)
input.InputEnded:Fire(restoreTouch)
loaded._toggleButton.Activated:Fire(restoreTouch)
assert(loaded._visible == true, "visibility button lost a late activation")
assert(#failures == 0, table.concat(failures, "\n"))
loaded:Destroy()
__mbModuleGet = game.HttpGet
game.HttpGet = function(_, url)
    if url:match("/status%.luau$") then
        return nil
    end
    return __mbModuleGet(_, url)
end
assert(assert(loadfile("loader/MiniBlock.lua"))() == nil)
assert(clipboard:match("MiniBlock%-E1002"), "missing module mislabeled as compilation error")
game.HttpGet = function(_, url)
    if url:match("/util%.luau$") then
        return "error('startup regression failure')"
    end
    return __mbModuleGet(_, url)
end
assert(assert(loadfile("loader/MiniBlock.lua"))() == nil)
assert(
    clipboard:match("MiniBlock%-E1004") and not clipboard:match("Traceback: unavailable"),
    "startup traceback missing"
)
game.HttpGet = __mbModuleGet
assert(#failures == 2, "unexpected bootstrap error count")
failures = {}
assert(#failures == 0, table.concat(failures, "\n"))
-- Persisted v3 migration, v4 explicit square preference and new option round-trip.
local settingsRead = readfile
local snapshot = {
    SettingsVersion = 3,
    CornerRadius = 0,
    WindowWidth = 156,
    Language = "zh",
    MenuPositions = { kept = { x = 20, y = 30 } },
    StrokeThickness = math.huge,
    ShortcutColumns = 9,
    ToggleShowTime = false,
    ToggleOffsetY = 14,
    ToggleTemplate = "{job}",
}
readfile = function()
    return "{}"
end
services.HttpService.JSONDecode = function()
    return snapshot
end
local migration = { menus = {} }
assert(loadfile("modules/messages.lua"))()(migration)
assert(loadfile("modules/theme.lua"))()(migration)
assert(
    migration.Config.CornerRadius == 10
        and migration.Config.WindowWidth == 156
        and migration.Config.Language == "zh-cn",
    "v3 migration lost saved preferences"
)
assert(
    migration.Config.StrokeThickness == 1.4 and migration.Config.ShortcutColumns == 4,
    "saved numeric validation missing"
)
assert(
    migration.Config.MenuPositions.kept.x == 20 and migration.Config.ControlRadius == 6,
    "new defaults replaced old positions"
)
assert(
    migration.Config.ToggleShowTime == false
        and migration.Config.ToggleOffsetY == 0
        and migration.Config.ToggleTemplate == "{job}",
    "status bar settings did not migrate"
)
snapshot = {
    SettingsVersion = 4,
    CornerRadius = 0,
    ControlRadius = 0,
    ShortcutCollapsed = true,
    ShortcutPosition = { x = 10, y = 20 },
    ItemSpacing = 9,
}
migration:LoadSettings()
assert(
    migration.Config.CornerRadius == 0
        and migration.Config.ShortcutCollapsed
        and migration.Config.ItemSpacing == 9,
    "v4 explicit square settings lost"
)
snapshot = {
    SettingsVersion = 5,
    ToggleOffsetX = 30,
    ToggleOffsetY = 18,
    ToggleShowErrors = false,
}
migration:LoadSettings()
assert(
    migration.Config.ToggleOffsetX == 30
        and migration.Config.ToggleOffsetY == 18
        and migration.Config.ToggleShowErrors == false,
    "v5 status bar offset was reset"
)
local encoded
local normalEncode = services.HttpService.JSONEncode
services.HttpService.JSONEncode = function(_, payload)
    encoded = payload
    return "{}"
end
assert(migration:SaveSettings())
assert(
    encoded.SettingsVersion == 5
        and encoded.ShortcutPosition.x == 10
        and encoded.CornerRadius == 0
        and encoded.ToggleTemplate == "{job}",
    "new options not persisted"
)
services.HttpService.JSONEncode = normalEncode
services.HttpService.JSONDecode = nil
readfile = settingsRead
-- Web deployment fetches .luau modules from raw GitHub and ignores local copies.
local webFetches = 0
local webBase =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/modules/"
game.HttpGet = function(_, url)
    webFetches = webFetches + 1
    assert(url:sub(1, #webBase) == webBase, "unexpected web URL " .. url)
    local moduleName = url:match("/([%w_]+)%.luau$")
    assert(moduleName, "web module URL has no module name")
    local file = assert(io.open("modules/" .. moduleName .. ".lua", "r"))
    local source = file:read("*a")
    file:close()
    return source
end
local webLoaded = assert(loadfile("loader/MiniBlock.lua"))()
assert(
    webLoaded and webLoaded.Version == "12.3.18.0" and webFetches >= 8,
    "web deployment did not fetch every module"
)
webLoaded:Destroy()
-- Successful loads print one compact line and expose the same numbers.
local captured = {}
local originalPrint = print
print = function(line)
    captured[#captured + 1] = tostring(line)
end
local statsInstance = assert(loadfile("loader/MiniBlock.lua"))()
print = originalPrint
assert(
    statsInstance.LoadStats
        and statsInstance.LoadStats.Modules == 9
        and statsInstance.LoadStats.Total == 9
        and statsInstance.LoadStats.Web == 9
        and statsInstance.LoadStats.Entry == "web"
        and statsInstance.LoadStats.ModuleSources
        and statsInstance.LoadStats.ModuleSources.menu
        and statsInstance.LoadStats.ElapsedMs >= 0,
    "load statistics missing"
)
assert(
    captured[1]
        and captured[1]:match("^%[MiniBlock%] 12%.3%.18%.0")
        and captured[1]:match("modules 9/9")
        and captured[1]:match("entry web")
        and captured[1]:match("base Script_UI_Library/MiniBlock/modules/"),
    "load report missing or malformed"
)
statsInstance:Destroy()
do
    __mbRealRead = readfile
    __mbRealGet = game.HttpGet
    readfile = function(path)
        local relative = path:gsub("^MiniBlock/", "")
        local file = io.open(relative, "r")
        if not file then
            return nil
        end
        local source = file:read("*a")
        file:close()
        return source
    end
    game.HttpGet = nil
    __mbLocalInstance = assert(loadfile("loader/MiniBlock.lua"))()
    assert(
        __mbLocalInstance.LoadStats.Entry == "local"
            and __mbLocalInstance.LoadStats.Local == 8
            and __mbLocalInstance.LoadStats.Web == 0,
        "complete local install was not preferred"
    )
    __mbLocalInstance:Destroy()
    readfile = __mbRealRead
    game.HttpGet = __mbRealGet
end
assert(#failures == 0, table.concat(failures, "\n"))
print(
    "PASS: release-only sliders, touch/mouse pairing/cancellation/frozen geometry, stepped/live values, visual switches/checkboxes, expanded dropdowns/color palettes, input draft protection, external destruction, complete Demo/theme editor; existing shortcuts/status/appearance/settings/popups/loader regressions"
)
