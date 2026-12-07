--[[ Demo.lua · MiniBlock 12.3.17.1 · complete interactive control and appearance gallery ]]

local function loadMiniBlock()
    local networkUrl =
        "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
    local localCandidates = {
        "MiniBlock/MiniBlock.lua",
        "MiniBlock/loader/MiniBlock.lua",
    }
    local httpGet
    local okGame, dataModel = pcall(function()
        return game
    end)
    if okGame and dataModel then
        local okGetter, getter = pcall(function()
            return dataModel.HttpGet
        end)
        if okGetter and type(getter) == "function" then
            httpGet = function(target)
                return dataModel:HttpGet(target)
            end
        end
    end
    local function fail(code, context, detail)
        local report = "[MiniBlock][ERROR]["
            .. code
            .. "] "
            .. context
            .. "\nDetails: "
            .. tostring(detail)
        if type(warn) == "function" then
            pcall(warn, report)
        end
        if type(setclipboard) == "function" then
            pcall(setclipboard, report)
        end
    end
    if type(loadstring) ~= "function" then
        fail("MiniBlock-E1001", "Demo.bootstrap: loadstring is unavailable.", "")
        return nil
    end

    local source, sourceLabel
    if type(readfile) == "function" then
        for _, path in ipairs(localCandidates) do
            local ok, value = pcall(readfile, path)
            if ok and type(value) == "string" and value ~= "" then
                source, sourceLabel = value, path
                break
            end
        end
    end
    if not source then
        if not httpGet then
            fail(
                "MiniBlock-E1001",
                "Demo.bootstrap: local files are missing and HttpGet is unavailable.",
                table.concat(localCandidates, ", ")
            )
            return nil
        end
        local ok, value = pcall(httpGet, networkUrl)
        if not ok or type(value) ~= "string" or value == "" then
            fail("MiniBlock-E1002", "Demo.bootstrap: loader download failed.", networkUrl)
            return nil
        end
        source, sourceLabel = value, networkUrl
    end

    local compiled, chunk = pcall(loadstring, source, "@" .. sourceLabel)
    if not compiled or type(chunk) ~= "function" then
        fail("MiniBlock-E1003", "Demo.bootstrap: loader compilation failed.", chunk)
        return nil
    end

    local declared = source:match('local VERSION%s*=%s*"([^"]+)"')
    local environment = _G
    if type(getgenv) == "function" then
        local okEnv, value = pcall(getgenv)
        if okEnv and type(value) == "table" then
            environment = value
        end
    end
    local running = environment.MiniBlock
    if
        type(running) == "table"
        and running.__alive
        and type(declared) == "string"
        and running.Version ~= declared
        and type(running.Destroy) == "function"
    then
        pcall(running.Destroy, running)
    end

    local okRun, result = pcall(chunk)
    if okRun and type(result) == "table" then
        return result
    end
    fail("MiniBlock-E1004", "Demo.bootstrap: loader initialization failed.", result)
    return nil
end

local MiniBlock = loadMiniBlock()
if not MiniBlock then
    return
end

-- Demo-only translations keep application examples out of the library catalog.
local translations = {
    gallery_help = { en = "How to test", ["zh-cn"] = "使用说明" },
    gallery_instructions = {
        en = "Tap each control; hold a switch to pin. Appearance sliders apply on release. Save explicitly.",
        ["zh-cn"] = "逐项点击测试；长按开关收藏。外观滑块松手才应用，满意后保存设置。",
    },
    checkbox_sample = { en = "Checkbox example", ["zh-cn"] = "复选示例" },
    mode_sample = { en = "Select a mode", ["zh-cn"] = "下拉示例" },
    color_sample = { en = "Choose a color", ["zh-cn"] = "颜色示例" },
    nested_sample = { en = "Nested menu", ["zh-cn"] = "子菜单项" },
    nested_action = { en = "Nested action", ["zh-cn"] = "子项按钮" },
    slider_gallery = { en = "Slider examples", ["zh-cn"] = "滑块示例" },
    continuous_slider = { en = "Live value", ["zh-cn"] = "实时滑块" },
    stepped_slider = { en = "Step of five", ["zh-cn"] = "步进滑块" },
    release_slider = { en = "Apply on release", ["zh-cn"] = "松手提交" },
    show_notifications = { en = "Show notifications", ["zh-cn"] = "显示通知" },
    hover_effects = { en = "Press feedback", ["zh-cn"] = "按钮按下反馈" },
    marquee_speed = { en = "Text scroll speed", ["zh-cn"] = "滚动速度" },
    theme_colors = { en = "Edit theme colors", ["zh-cn"] = "主题颜色" },
    color_hint = {
        en = "Enter six hexadecimal digits",
        ["zh-cn"] = "输入六位十六进制颜色",
    },
    accent_color = { en = "Accent color", ["zh-cn"] = "强调颜色" },
    warm_color = { en = "Secondary accent", ["zh-cn"] = "辅助颜色" },
    background_color = { en = "Window background", ["zh-cn"] = "窗口底色" },
    control_color = { en = "Control background", ["zh-cn"] = "控件底色" },
    panel_color = { en = "Panel background", ["zh-cn"] = "面板底色" },
    outline_color = { en = "Outline color", ["zh-cn"] = "描边颜色" },
    text_color = { en = "Text color", ["zh-cn"] = "文字颜色" },
    secondary_text_color = { en = "Secondary text", ["zh-cn"] = "次要文字颜色" },
    danger_color = { en = "Error color", ["zh-cn"] = "错误提示色" },
    invalid_color = {
        en = "Use six hexadecimal digits, for example 7DBEFF.",
        ["zh-cn"] = "请输入六位颜色值，例如 7DBEFF。",
    },
    diagnostics = { en = "Diagnostics and previews", ["zh-cn"] = "诊断与预览" },
    notification_corners = { en = "Preview four corners", ["zh-cn"] = "预览四角通知" },
    notification_update = { en = "Update one notification", ["zh-cn"] = "同一通知更新示例" },
    notification_capacity = { en = "Notification capacity", ["zh-cn"] = "通知容量测试" },
    long_text = { en = "Long text preview", ["zh-cn"] = "长文字滚动预览" },
    long_text_content = {
        en = "This intentionally long notification demonstrates horizontal text scrolling, clipping boundaries, and reduced motion preferences.",
        ["zh-cn"] = "这是一段用于检查长文字横向滚动、边界裁切和减少动态效果设置的较长示例文字，请在不同字号和窗口宽度下预览。",
    },
    diagnostic_error = { en = "Generate a test error", ["zh-cn"] = "手动生成诊断错误" },
    error_history = { en = "Read error count", ["zh-cn"] = "查看错误记录数量" },
    load_settings = { en = "Reload saved settings", ["zh-cn"] = "重新加载已保存设置" },
    reset_settings = { en = "Preview default settings", ["zh-cn"] = "临时预览默认设置" },
    settings_loaded = {
        en = "Saved settings reloaded.",
        ["zh-cn"] = "已重新加载保存的设置。",
    },
    defaults_preview = {
        en = "Defaults applied temporarily; reload saved settings to restore, or save to keep.",
        ["zh-cn"] = "已临时应用默认值；重新加载可恢复已保存设置，点击保存才会持久化。",
    },
    programmatic_toggle = { en = "Set a switch by code", ["zh-cn"] = "代码切换开关示例" },
    pin_examples = { en = "Pin example switches", ["zh-cn"] = "收藏示例开关" },
    clear_shortcuts = { en = "Remove all shortcuts", ["zh-cn"] = "移除所有快捷按钮" },
    temporary_window = { en = "Create temporary window", ["zh-cn"] = "创建临时窗口" },
    close_temporary = { en = "Destroy this window", ["zh-cn"] = "销毁此临时窗口" },
    temporary_visibility = { en = "Hide for two seconds", ["zh-cn"] = "隐藏两秒后恢复" },
    destroy_interface = { en = "Destroy MiniBlock", ["zh-cn"] = "销毁 MiniBlock 界面" },
    corners_group = { en = "Window and control corners", ["zh-cn"] = "窗口与按钮圆角" },
    status_bar = { en = "Top status bar", ["zh-cn"] = "顶部状态栏" },
    showcase = { en = "Showcase", ["zh-cn"] = "组件展示" },
    layout = { en = "Layout", ["zh-cn"] = "布局与尺寸" },
    surface = { en = "Surface", ["zh-cn"] = "表面效果" },
    behavior = { en = "Behavior", ["zh-cn"] = "行为开关" },
    notifications = { en = "Notifications", ["zh-cn"] = "通知测试" },
}
for key, value in pairs(translations) do
    MiniBlock.Messages[key] = value
end

MiniBlock:RegisterTheme("Mint", {
    accent = Color3.fromRGB(94, 210, 190),
    accentWarm = Color3.fromRGB(125, 180, 220),
    bg = Color3.fromRGB(18, 26, 30),
    bgSoft = Color3.fromRGB(38, 50, 54),
    panel = Color3.fromRGB(26, 38, 42),
    stroke = Color3.fromRGB(82, 120, 118),
    text = Color3.fromRGB(238, 246, 244),
    subtext = Color3.fromRGB(170, 192, 188),
    danger = Color3.fromRGB(230, 100, 105),
})

-- WindUI-style icons are text glyphs here, so no image assets are required.

local function notifyValue(key, value)
    MiniBlock:Notify(MiniBlock:T(key), tostring(value), true, { Key = "demo-" .. key })
end

-- Geometry changes are committed after release, keeping the touched track fixed.
local function appearanceSlider(name, key, field, minimum, maximum, step, multiplier)
    multiplier = multiplier or 1
    return {
        Name = name,
        NameKey = key,
        Min = minimum,
        Max = maximum,
        Step = step,
        Default = MiniBlock.Config[field] * multiplier,
        CommitOnRelease = true,
        GetValue = function()
            return MiniBlock.Config[field] * multiplier
        end,
        Format = function(value)
            if multiplier == 100 then
                return string.format("%.0f%%", value)
            end
            return string.format(step >= 1 and "%.0f" or "%.2f", value)
        end,
        Callback = function(value)
            MiniBlock:SetAppearance({ [field] = value / multiplier }, false)
        end,
    }
end

local function appearanceSwitch(name, key, field, controlType)
    return {
        Name = name,
        NameKey = key,
        Type = controlType or "toggle",
        Status = false,
        Default = MiniBlock.Config[field],
        GetValue = function()
            return MiniBlock.Config[field]
        end,
        Callback = function(value)
            MiniBlock:SetAppearance({ [field] = value }, false)
        end,
    }
end

local corners = { "top-left", "top-right", "bottom-left", "bottom-right" }

-- One showcase menu keeps the control examples easy to scan.
local showcase = MiniBlock:Menu("Showcase", {
    { Name = "Section basics", NameKey = "section_basic", Type = "label" },
    {
        Name = "Instructions",
        NameKey = "gallery_help",
        Icon = "lucide:info",
        Type = "button",
        Callback = function()
            MiniBlock:Notify(
                "MiniBlock 12.3.17.1",
                MiniBlock:T("gallery_instructions"),
                true,
                { Key = "instructions", Duration = 12 }
            )
        end,
    },
    {
        Name = "Sample button",
        NameKey = "button_sample",
        Icon = "lucide:play",
        Type = "button",
        Callback = function()
            notifyValue("button_sample", "MiniBlock")
        end,
    },
    {
        Name = "Sample feature",
        NameKey = "sample_feature",
        Icon = "lucide:zap",
        Type = "toggle",
        Default = false,
        Details = {
            {
                Name = "Strength",
                NameKey = "strength",
                Min = 0,
                Max = 100,
                Step = 1,
                Default = 60,
                Callback = function(value)
                    notifyValue("strength", value)
                end,
            },
        },
        Callback = function(active)
            notifyValue("sample_feature", MiniBlock:T(active and "on" or "off"))
        end,
    },
    {
        Name = "Checkbox",
        NameKey = "checkbox_sample",
        Icon = "lucide:check",
        Type = "checkbox",
        Default = false,
        Callback = function(checked)
            notifyValue("checkbox_sample", MiniBlock:T(checked and "on" or "off"))
        end,
    },
    {
        Name = "Note",
        NameKey = "note",
        Icon = "lucide:edit",
        Type = "input",
        PlaceholderKey = "input_hint",
        Callback = function(value)
            notifyValue("note", value)
        end,
    },
    { Name = "Section choices", NameKey = "section_choice", Type = "label" },
    {
        Name = "Mode",
        NameKey = "mode_sample",
        Icon = "lucide:list",
        Type = "dropdown",
        Options = { "Light", "Standard", "Detailed" },
        Default = "Standard",
        Callback = function(value)
            notifyValue("mode_sample", value)
        end,
    },
    {
        Name = "Multi select",
        NameKey = "multi_dropdown",
        Icon = "lucide:list-checks",
        Type = "dropdown",
        Multi = true,
        Options = { "Alpha", "Beta", "Gamma" },
        Default = { "Alpha" },
        Callback = function(values)
            notifyValue("multi_dropdown", table.concat(values, ", "))
        end,
    },
    {
        Name = "Color",
        NameKey = "color_sample",
        Icon = "lucide:palette",
        Type = "color",
        Default = MiniBlock.Theme.accent,
        Options = {
            Color3.fromRGB(125, 190, 255),
            Color3.fromRGB(94, 210, 190),
            Color3.fromRGB(255, 113, 170),
            Color3.fromRGB(255, 174, 113),
        },
        Callback = function(value)
            notifyValue(
                "color_sample",
                string.format(
                    "#%02X%02X%02X",
                    math.floor(value.R * 255 + 0.5),
                    math.floor(value.G * 255 + 0.5),
                    math.floor(value.B * 255 + 0.5)
                )
            )
        end,
    },
    {
        Name = "Keybind",
        NameKey = "keybind_sample",
        Icon = "lucide:key",
        Type = "keybind",
        Default = "F",
    },
    { Name = "Section advanced", NameKey = "section_advanced", Type = "label" },
    {
        Name = "Slider gallery",
        NameKey = "slider_gallery",
        Icon = "lucide:sliders",
        Type = "button",
        Details = {
            {
                Name = "Continuous",
                NameKey = "continuous_slider",
                Min = 0,
                Max = 1,
                Default = 0.5,
                Format = function(value)
                    return string.format("%.2f", value)
                end,
                Callback = function(value)
                    print("[MiniBlock Demo] live value:", value)
                end,
            },
            {
                Name = "Stepped",
                NameKey = "stepped_slider",
                Min = 0,
                Max = 100,
                Step = 5,
                Default = 50,
                Callback = function(value)
                    print("[MiniBlock Demo] stepped value:", value)
                end,
            },
            {
                Name = "Released",
                NameKey = "release_slider",
                Min = -50,
                Max = 50,
                Step = 1,
                Default = 0,
                CommitOnRelease = true,
                Callback = function(value)
                    notifyValue("release_slider", value)
                end,
            },
        },
    },
    {
        Name = "Nested",
        NameKey = "nested_sample",
        Icon = "lucide:folder",
        Type = "submenu",
        Options = {
            { Name = "Nested switch", NameKey = "second_feature", Type = "toggle", Default = true },
            {
                Name = "Nested checkbox",
                NameKey = "checkbox_sample",
                Type = "checkbox",
                Default = true,
            },
            {
                Name = "Nested action",
                NameKey = "nested_action",
                Type = "button",
                Callback = function()
                    notifyValue("nested_action", "MiniBlock")
                end,
            },
        },
    },
    {
        Name = "Rich text",
        NameKey = "rich_text_demo",
        Icon = "lucide:edit",
        Type = "label",
    },
    { Name = "Divider", NameKey = "divider_preview", Type = "divider" },
}, { TitleKey = "showcase", Icon = "lucide:grid" })

showcase:Toggle()

local themeNames = {}
for name in pairs(MiniBlock.Themes) do
    themeNames[#themeNames + 1] = name
end
table.sort(themeNames)

-- Every theme color can be changed without editing the library source.
local colorFields = {
    { "accent", "accent_color" },
    { "accentWarm", "warm_color" },
    { "bg", "background_color" },
    { "bgSoft", "control_color" },
    { "panel", "panel_color" },
    { "stroke", "outline_color" },
    { "text", "text_color" },
    { "subtext", "secondary_text_color" },
    { "danger", "danger_color" },
}
local function colorHex(color)
    return string.format(
        "%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5)
    )
end
local colorOptions = {}
for _, entry in ipairs(colorFields) do
    local field, key = entry[1], entry[2]
    colorOptions[#colorOptions + 1] = {
        Name = field,
        NameKey = key,
        Type = "input",
        PlaceholderKey = "color_hint",
        Default = colorHex(MiniBlock.Theme[field]),
        GetValue = function()
            return colorHex(MiniBlock.Theme[field])
        end,
        Callback = function(value)
            local hexadecimal = value:match("^%s*#?(%x%x%x%x%x%x)%s*$")
            if not hexadecimal then
                MiniBlock:Notify(
                    MiniBlock:T("theme_colors"),
                    MiniBlock:T("invalid_color"),
                    false,
                    { Key = "invalid-color" }
                )
                return
            end
            local definition = {}
            for _, colorEntry in ipairs(colorFields) do
                definition[colorEntry[1]] = MiniBlock.Theme[colorEntry[1]]
            end
            definition[field] = hexadecimal
            MiniBlock:RegisterTheme("Custom", definition)
            local customListed = false
            for _, name in ipairs(themeNames) do
                if name == "Custom" then
                    customListed = true
                    break
                end
            end
            if not customListed then
                themeNames[#themeNames + 1] = "Custom"
            end
            MiniBlock:SetTheme("Custom", false)
        end,
    }
end

-- Settings groups deep options into submenus so the top level stays short.
local settings = MiniBlock:Menu("Settings", {
    { Name = "Section appearance", NameKey = "section_appearance", Type = "label" },
    {
        Name = "Style preset",
        NameKey = "style_preset",
        Icon = "lucide:sparkles",
        Type = "dropdown",
        Options = { "Custom", "Soft", "Compact", "Square" },
        Default = "Custom",
        Callback = function(value)
            if value ~= "Custom" then
                MiniBlock:SetStylePreset(value, false)
            end
        end,
    },
    {
        Name = "Layout",
        NameKey = "layout",
        Icon = "lucide:grid",
        Type = "button",
        Details = {
            appearanceSlider("Scale", "scale", "UIScale", 65, 150, 1, 100),
            appearanceSlider("Width", "window_width", "WindowWidth", 120, 280, 1),
            appearanceSlider("Height", "window_height", "WindowMaxHeight", 180, 640, 1),
            appearanceSlider("Window radius", "corner_radius", "CornerRadius", 0, 24, 1),
            appearanceSlider("Control radius", "control_radius", "ControlRadius", 0, 20, 1),
            appearanceSlider("Button height", "row_height", "ItemHeight", 24, 48, 1),
            appearanceSlider("Button gap", "item_spacing", "ItemSpacing", 2, 14, 1),
            appearanceSlider("Padding", "window_padding", "WindowPadding", 4, 16, 1),
            appearanceSlider("Header height", "header_height", "HeaderHeight", 28, 56, 1),
            appearanceSlider("Text size", "text_size", "TextSize", 10, 18, 1),
        },
    },
    {
        Name = "Surface",
        NameKey = "surface",
        Icon = "lucide:eye",
        Type = "button",
        Details = {
            appearanceSlider("Transparency", "opacity", "Opacity", 0, 0.6, 0.01),
            appearanceSlider("Outline width", "stroke_width", "StrokeThickness", 0, 3, 0.1),
            appearanceSlider("Text scrolling", "marquee_speed", "MarqueeSpeed", 10, 80, 1),
        },
    },
    {
        Name = "Colors",
        NameKey = "theme_colors",
        Icon = "lucide:palette",
        Type = "submenu",
        Options = colorOptions,
    },
    { Name = "Section behavior", NameKey = "section_behavior", Type = "label" },
    {
        Name = "Shortcut layout",
        NameKey = "shortcut_layout",
        Icon = "lucide:sliders",
        Type = "button",
        Details = {
            appearanceSlider("Columns", "shortcut_columns", "ShortcutColumns", 1, 4, 1),
            appearanceSlider("Panel width", "shortcut_width", "ShortcutWidth", 160, 560, 1),
            appearanceSlider("Maximum height", "shortcut_height", "ShortcutMaxHeight", 100, 640, 1),
        },
    },
    {
        Name = "Behavior",
        NameKey = "behavior",
        Icon = "lucide:toggle",
        Type = "submenu",
        Options = {
            appearanceSwitch("Status panel", "hud", "ShowStatus"),
            appearanceSwitch("Show notifications", "show_notifications", "ShowNotifications"),
            appearanceSwitch("Outline", "use_stroke", "UseStroke"),
            appearanceSwitch("Reduced motion", "reduced_motion", "ReducedMotion"),
            appearanceSwitch("Press feedback", "hover_effects", "HoverEffects"),
            appearanceSwitch("Auto-copy errors", "auto_copy", "AutoCopyErrors", "checkbox"),
            {
                Name = "UI parent",
                NameKey = "ui_parent",
                Type = "dropdown",
                Options = { "core", "player" },
                Default = MiniBlock.Config.GuiParent,
                GetValue = function()
                    return MiniBlock.Config.GuiParent
                end,
                Callback = function(value)
                    MiniBlock:SetGuiParent(value, false)
                    notifyValue("ui_parent", value .. " · reload")
                end,
            },
        },
    },
}, { TitleKey = "settings", Icon = "lucide:settings" })

local notificationSequence = 0

-- Utilities keeps shortcuts, notifications and diagnostics out of the gallery.
MiniBlock:Menu("Utilities", {
    { Name = "Section shortcuts", NameKey = "section_shortcuts", Type = "label" },
    {
        Name = "Pin examples",
        NameKey = "pin_examples",
        Icon = "lucide:star",
        Type = "button",
        Callback = function()
            showcase:Pin("Sample feature")
        end,
    },
    {
        Name = "Clear shortcuts",
        NameKey = "clear_shortcuts",
        Icon = "lucide:trash",
        Type = "button",
        Callback = function()
            MiniBlock:ClearShortcuts()
        end,
    },
    {
        Name = "Reload",
        NameKey = "load_settings",
        Icon = "lucide:refresh",
        Type = "button",
        Callback = function()
            MiniBlock:LoadSettings()
            notifyValue("settings", MiniBlock:T("settings_loaded"))
        end,
    },
    {
        Name = "Defaults",
        NameKey = "reset_settings",
        Icon = "lucide:refresh",
        Type = "button",
        Callback = function()
            MiniBlock:ResetSettings(false)
            notifyValue("settings", MiniBlock:T("defaults_preview"))
        end,
    },
    { Name = "Section interaction", NameKey = "section_interaction", Type = "label" },
    {
        Name = "Temporary window",
        NameKey = "temporary_window",
        Icon = "lucide:file",
        Type = "button",
        Callback = function()
            local temporary
            temporary = MiniBlock:Menu("Temporary window", {
                { Name = "Temporary toggle", NameKey = "sample_feature", Type = "toggle" },
                {
                    Name = "Close",
                    NameKey = "close_temporary",
                    Type = "button",
                    Callback = function()
                        temporary:Destroy()
                    end,
                },
            }, { TitleKey = "temporary_window", isPopup = true })
            temporary:Toggle()
            local point = MiniBlock.U.LastPressPosition()
            if point then
                local canvas = MiniBlock.U.canvasSize()
                local target = MiniBlock.U.toCanvas(point)
                local width = temporary.frame.Size.X.Offset
                local height = temporary.frame.Size.Y.Offset
                local x, y = target.X + 14, target.Y + 14
                if x + width > canvas.X - 6 then
                    x = target.X - width - 14
                end
                if y + height > canvas.Y - 6 then
                    y = target.Y - height - 14
                end
                temporary:SetPosition(x, y)
            end
        end,
    },
    {
        Name = "Hide temporarily",
        NameKey = "temporary_visibility",
        Icon = "lucide:eye-off",
        Type = "button",
        Callback = function()
            MiniBlock:SetVisible(false)
            MiniBlock._rootScope:Delay(2, function()
                MiniBlock:SetVisible(true)
            end)
        end,
    },
    {
        Name = "Confirm dialog",
        NameKey = "confirm_dialog",
        Icon = "lucide:warning",
        Type = "button",
        Callback = function()
            MiniBlock:Confirm({
                Title = MiniBlock:T("danger_action"),
                Message = MiniBlock:T("confirm_message"),
                Icon = "lucide:warning",
                ConfirmText = MiniBlock:T("confirm_action"),
                CancelText = MiniBlock:T("cancel"),
                OnConfirm = function()
                    MiniBlock:Notify(
                        MiniBlock:T("confirm_dialog"),
                        MiniBlock:T("confirm_done"),
                        true,
                        { Icon = "lucide:check" }
                    )
                end,
            })
        end,
    },
    {
        Name = "Custom dialog",
        NameKey = "custom_dialog",
        Icon = "lucide:edit",
        Type = "button",
        Callback = function()
            MiniBlock:Dialog({
                Title = MiniBlock:T("custom_dialog"),
                Icon = "lucide:file",
                Message = MiniBlock:T("confirm_message"),
                Inputs = {
                    { Name = "name", Label = "名称", Default = "MiniBlock" },
                    { Name = "notes", Label = "备注", Multiline = true },
                },
                Code = {
                    Text = "print('MiniBlock dialog')",
                    Copyable = true,
                    Height = 84,
                },
                Buttons = {
                    {
                        Name = "DialogSave",
                        Text = MiniBlock:T("save"),
                        Icon = "lucide:save",
                        Style = "primary",
                        Callback = function(values)
                            MiniBlock:Notify(
                                MiniBlock:T("custom_dialog"),
                                tostring(values.name or ""),
                                true,
                                { Icon = "lucide:check" }
                            )
                        end,
                    },
                    {
                        Name = "DialogCancel",
                        Text = MiniBlock:T("cancel"),
                        Icon = "lucide:x",
                        Style = "secondary",
                    },
                },
            })
        end,
    },
    {
        Name = "Additional panel",
        NameKey = "second_panel",
        Icon = "lucide:grid",
        Type = "button",
        Callback = function()
            local panel = MiniBlock:GetMenu("demo-secondary")
            if not panel then
                panel = MiniBlock:Menu("Second panel", {
                    { Name = "Second toggle", Type = "toggle", Default = false },
                    {
                        Name = "Close",
                        Type = "button",
                        Callback = function()
                            MiniBlock:DestroyMenu("demo-secondary")
                        end,
                    },
                }, { Id = "demo-secondary", Title = MiniBlock:T("second_panel") })
            end
            if panel then
                panel:Show(true)
                if not panel.expanded then
                    panel:Toggle()
                end
            end
        end,
    },
    {
        Name = "Destroy panel",
        NameKey = "destroy_panel",
        Icon = "lucide:x",
        Type = "button",
        Callback = function()
            MiniBlock:DestroyMenu("demo-secondary")
        end,
    },
    { Name = "Section notifications", NameKey = "section_notifications", Type = "label" },
    {
        Name = "Notifications",
        NameKey = "notifications",
        Icon = "lucide:bell",
        Type = "submenu",
        Options = {
            {
                Name = "Four corners",
                NameKey = "notification_corners",
                Type = "button",
                Callback = function()
                    for _, position in ipairs(corners) do
                        MiniBlock:Notify(
                            "MiniBlock · " .. position,
                            MiniBlock:T("test_notice"),
                            true,
                            {
                                Position = position,
                                Width = 160,
                                Height = 64,
                                Duration = 6,
                                Key = "corner-" .. position,
                            }
                        )
                    end
                end,
            },
            {
                Name = "Center",
                NameKey = "notification_center",
                Type = "button",
                Icon = "lucide:activity",
                Callback = function()
                    MiniBlock:_ClearNotifications()
                    MiniBlock:Notify("Center", MiniBlock:T("test_notice"), true, {
                        Position = "center",
                        Width = 200,
                        Height = 64,
                        Duration = 6,
                        Key = "center-preview",
                    })
                end,
            },
            {
                Name = "Top center",
                NameKey = "notification_top_center",
                Type = "button",
                Icon = "lucide:arrow-right",
                Callback = function()
                    MiniBlock:_ClearNotifications()
                    MiniBlock:Notify("Top center", MiniBlock:T("test_notice"), true, {
                        Position = "top-center",
                        Width = 200,
                        Height = 64,
                        Duration = 6,
                        Key = "top-center-preview",
                    })
                end,
            },
            {
                Name = "Bottom center",
                NameKey = "notification_bottom_center",
                Type = "button",
                Icon = "lucide:arrow-right",
                Callback = function()
                    MiniBlock:_ClearNotifications()
                    MiniBlock:Notify("Bottom center", MiniBlock:T("test_notice"), true, {
                        Position = "bottom-center",
                        Width = 200,
                        Height = 64,
                        Duration = 6,
                        Key = "bottom-center-preview",
                    })
                end,
            },
            {
                Name = "Custom position",
                NameKey = "notification_custom",
                Type = "button",
                Icon = "lucide:move",
                Callback = function()
                    MiniBlock:_ClearNotifications()
                    MiniBlock:Notify("Custom", MiniBlock:T("test_notice"), true, {
                        Position = "custom",
                        X = 48,
                        Y = 140,
                        Width = 200,
                        Height = 64,
                        Duration = 6,
                        Key = "custom-preview",
                    })
                end,
            },
            {
                Name = "Keyed update",
                NameKey = "notification_update",
                Type = "button",
                Callback = function()
                    notificationSequence = notificationSequence + 1
                    MiniBlock:Notify(
                        "MiniBlock",
                        tostring(notificationSequence),
                        true,
                        { Key = "update-preview" }
                    )
                end,
            },
            {
                Name = "Capacity",
                NameKey = "notification_capacity",
                Type = "button",
                Callback = function()
                    for index = 1, 8 do
                        MiniBlock:Notify("MiniBlock " .. index, MiniBlock:T("test_notice"), true)
                    end
                end,
            },
            {
                Name = "Long text",
                NameKey = "long_text",
                Type = "button",
                Callback = function()
                    MiniBlock:Notify(
                        MiniBlock:T("long_text"),
                        MiniBlock:T("long_text_content"),
                        true,
                        { Key = "long-text", Duration = 12 }
                    )
                end,
            },
        },
    },
    {
        Name = "Diagnostics",
        NameKey = "diagnostics",
        Icon = "lucide:bug",
        Type = "submenu",
        Options = {
            {
                Name = "Enable all fields",
                NameKey = "enable_all",
                Type = "button",
                Icon = "lucide:list-checks",
                Callback = function()
                    MiniBlock:EnableAllStatusFields()
                    MiniBlock:Notify(
                        MiniBlock:T("enable_all"),
                        MiniBlock:T("all_enabled"),
                        true,
                        { Icon = "lucide:list-checks", Key = "enable-all-fields" }
                    )
                end,
            },
            {
                Name = "Generate diagnostic",
                NameKey = "diagnostic_error",
                Type = "button",
                Callback = function()
                    MiniBlock:ReportError(
                        "MiniBlock-E9001",
                        "Demo.manualDiagnostic",
                        "User-requested diagnostic example; not an unexpected failure."
                    )
                end,
            },
            {
                Name = "Error history",
                NameKey = "error_history",
                Type = "button",
                Callback = function()
                    notifyValue("error_history", #MiniBlock:GetErrors())
                end,
            },
            {
                Name = "Copy last error",
                NameKey = "copy_error",
                Type = "button",
                Callback = function()
                    local copied, message = MiniBlock:CopyError()
                    MiniBlock:Notify(
                        MiniBlock:T("copy_error"),
                        message,
                        copied,
                        { Key = "copy-result" }
                    )
                end,
            },
        },
    },
    { Name = "Section danger", NameKey = "section_danger", Type = "label" },
    {
        Name = "Destroy interface",
        NameKey = "destroy_interface",
        Type = "button",
        Callback = function()
            MiniBlock:Confirm({
                Title = MiniBlock:T("destroy_interface"),
                Message = MiniBlock:T("confirm_message"),
                OnConfirm = function()
                    MiniBlock:Destroy()
                end,
            })
        end,
    },
}, { TitleKey = "utilities", Icon = "lucide:wrench" })

MiniBlock:Notify(
    "MiniBlock 12.3.17.1",
    MiniBlock:T("gallery_instructions"),
    true,
    { Key = "startup", Duration = 8 }
)
