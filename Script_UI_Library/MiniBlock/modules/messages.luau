-- Central UI translations, stable error codes and diagnostic reports.
return function(MiniBlock)
    local catalog = {
        notice = { en = "Notification", ["zh-cn"] = "系统通知" },
        close = { en = "Close", ["zh-cn"] = "关闭界面" },
        show = { en = "Show", ["zh-cn"] = "显示界面" },
        hide = { en = "Hide", ["zh-cn"] = "隐藏界面" },
        restore = { en = "Restore", ["zh-cn"] = "恢复界面" },
        settings = { en = "Settings", ["zh-cn"] = "界面设置" },
        shortcuts = { en = "Shortcuts", ["zh-cn"] = "快捷功能" },
        on = { en = "ON", ["zh-cn"] = "开启状态" },
        off = { en = "OFF", ["zh-cn"] = "关闭状态" },
        enabled_features = { en = "Enabled features", ["zh-cn"] = "启用功能" },
        features = { en = "Features", ["zh-cn"] = "快捷功能" },
        sample_feature = { en = "Sample feature", ["zh-cn"] = "示例功能" },
        strength = { en = "Strength", ["zh-cn"] = "功能强度" },
        note = { en = "Note", ["zh-cn"] = "备注说明" },
        input_hint = { en = "Type and press Enter", ["zh-cn"] = "输入回车" },
        test_notice = { en = "Test notification", ["zh-cn"] = "测试通知" },
        ready = {
            en = "Hold a toggle to pin a shortcut. Tap Settings for details.",
            ["zh-cn"] = "长按收藏 · 点开设置",
        },
        theme = { en = "Theme", ["zh-cn"] = "主题样式" },
        language = { en = "Language", ["zh-cn"] = "界面语言" },
        hud = { en = "Feature status panel", ["zh-cn"] = "功能面板" },
        hud_position = { en = "Status panel position", ["zh-cn"] = "面板位置" },
        display = { en = "Display", ["zh-cn"] = "屏幕适配" },
        scale = { en = "UI scale", ["zh-cn"] = "界面缩放" },
        window_width = { en = "Window width", ["zh-cn"] = "窗口宽度" },
        window_height = { en = "Window height", ["zh-cn"] = "窗口高度" },
        popup_position = { en = "Popup position", ["zh-cn"] = "弹窗位置" },
        popup_size = { en = "Popup size and duration", ["zh-cn"] = "弹窗尺寸" },
        popup_width = { en = "Popup width", ["zh-cn"] = "弹窗宽度" },
        popup_height = { en = "Popup height", ["zh-cn"] = "弹窗高度" },
        popup_duration = { en = "Duration (seconds)", ["zh-cn"] = "显示时长" },
        auto_copy = { en = "Auto-copy errors", ["zh-cn"] = "自动复制" },
        copy_error = { en = "Copy last error", ["zh-cn"] = "复制错误" },
        no_errors = { en = "No errors recorded.", ["zh-cn"] = "暂无错误" },
        copied = { en = "Error report copied.", ["zh-cn"] = "复制成功" },
        clipboard_unavailable = {
            en = "Clipboard API unavailable. The report remains in GetErrors().",
            ["zh-cn"] = "剪贴板不可用，报告仍在 GetErrors()。",
        },
        save = { en = "Save settings", ["zh-cn"] = "保存设置" },
        saved = { en = "Settings saved.", ["zh-cn"] = "保存成功" },
        invalid_layout = {
            en = "Invalid notification layout.",
            ["zh-cn"] = "布局无效",
        },
        shortcut_hint = {
            en = "Tap to switch · Hold to remove",
            ["zh-cn"] = "轻点切换 · 长按移除",
        },
        style_preset = { en = "Style preset", ["zh-cn"] = "外观预设" },
        appearance = { en = "Appearance", ["zh-cn"] = "外观设置" },
        corner_radius = { en = "Window radius", ["zh-cn"] = "窗口圆角" },
        control_radius = { en = "Control radius", ["zh-cn"] = "按钮圆角" },
        row_height = { en = "Row height", ["zh-cn"] = "按钮高度" },
        item_spacing = { en = "Button gap", ["zh-cn"] = "按钮间距" },
        window_padding = { en = "Inner padding", ["zh-cn"] = "窗口边距" },
        text_size = { en = "Text size", ["zh-cn"] = "文字大小" },
        header_height = { en = "Header height", ["zh-cn"] = "标题高度" },
        opacity = { en = "Transparency", ["zh-cn"] = "透明程度" },
        use_stroke = { en = "Show outlines", ["zh-cn"] = "显示描边" },
        stroke_width = { en = "Outline width", ["zh-cn"] = "描边粗细" },
        reduced_motion = { en = "Reduce motion", ["zh-cn"] = "减少动画" },
        shortcut_layout = { en = "Shortcut layout", ["zh-cn"] = "快捷排版" },
        shortcut_columns = { en = "Maximum columns", ["zh-cn"] = "最多列数" },
        shortcut_width = { en = "Panel width", ["zh-cn"] = "面板宽度" },
        shortcut_height = { en = "Maximum height", ["zh-cn"] = "面板高度" },
        shortcut_fold = { en = "Fold shortcuts", ["zh-cn"] = "折叠面板" },
        second_feature = { en = "Another feature", ["zh-cn"] = "第二功能" },
        utilities = { en = "Utilities", ["zh-cn"] = "工具示例" },
        toggle_panel = { en = "Top status bar", ["zh-cn"] = "顶部状态" },
        toggle_time = { en = "Local time", ["zh-cn"] = "本地时间" },
        toggle_uptime = { en = "Runtime", ["zh-cn"] = "运行时间" },
        toggle_errors = { en = "Errors", ["zh-cn"] = "错误数量" },
        toggle_job = { en = "Job ID", ["zh-cn"] = "工作编号" },
        toggle_place = { en = "Place ID", ["zh-cn"] = "地图编号" },
        toggle_players = { en = "Players", ["zh-cn"] = "玩家数量" },
        toggle_template = { en = "Display template", ["zh-cn"] = "显示模板" },
        toggle_template_hint = {
            en = "Template tokens: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            ["zh-cn"] = "模板占位符：{time} {uptime} {errors} {job} {place} {players} {version} {extra}",
        },
        toggle_extra = { en = "Custom text", ["zh-cn"] = "附加文本" },
        toggle_reset_position = { en = "Reset position", ["zh-cn"] = "重置位置" },
        toggle_clear_errors = { en = "Clear error count", ["zh-cn"] = "清零报错" },
        toggle_options = { en = "Status bar settings", ["zh-cn"] = "状态设置" },
        toggle_hint = {
            en = "Tap the right side for status settings.",
            ["zh-cn"] = "右侧打开设置",
        },
        toggle_reset_done = {
            en = "Position reset to top center.",
            ["zh-cn"] = "重置完成",
        },
        ui_parent = { en = "UI parent", ["zh-cn"] = "界面父级" },
        capsule_settings = { en = "MiniBlock settings", ["zh-cn"] = "胶囊设置" },
        toggle_player = { en = "Player", ["zh-cn"] = "玩家名称" },
        toggle_ping = { en = "Ping", ["zh-cn"] = "网络延迟" },
        toggle_health = { en = "Health", ["zh-cn"] = "生命状态" },
        toggle_position = { en = "Position", ["zh-cn"] = "坐标位置" },
        toggle_account = { en = "Account age", ["zh-cn"] = "账号年龄" },
        toggle_user_id = { en = "User ID", ["zh-cn"] = "用户编号" },
        toggle_member = { en = "Membership", ["zh-cn"] = "会员状态" },
        toggle_map_name = { en = "Map name", ["zh-cn"] = "地图名称" },
        toggle_max_players = { en = "Max players", ["zh-cn"] = "最大玩家" },
        toggle_joined = { en = "Joined", ["zh-cn"] = "累计加入" },
        toggle_left = { en = "Left", ["zh-cn"] = "累计退出" },
        toggle_friends = { en = "Server contacts", ["zh-cn"] = "同服好友" },
        toggle_fps = { en = "FPS", ["zh-cn"] = "帧率数值" },
        toggle_memory = { en = "Memory", ["zh-cn"] = "内存占用" },
        toggle_username = { en = "Username", ["zh-cn"] = "玩家账号" },
        toggle_team = { en = "Team", ["zh-cn"] = "队伍名称" },
        toggle_creator = { en = "Creator", ["zh-cn"] = "地图作者" },
        toggle_genre = { en = "Genre", ["zh-cn"] = "地图类型" },
        toggle_place_version = { en = "Place Version", ["zh-cn"] = "地图版本" },
        toggle_game_id = { en = "Game Id", ["zh-cn"] = "游戏编号" },
        toggle_server_time = { en = "Server Time", ["zh-cn"] = "开服时长" },
        toggle_platform = { en = "Platform", ["zh-cn"] = "运行平台" },
        toggle_executor = { en = "Executor", ["zh-cn"] = "执行器名" },
        toggle_device = { en = "Device", ["zh-cn"] = "设备类型" },
        toggle_input = { en = "Input", ["zh-cn"] = "输入方式" },
        toggle_resolution = { en = "Resolution", ["zh-cn"] = "屏幕尺寸" },
        toggle_quality = { en = "Quality", ["zh-cn"] = "画质等级" },
        toggle_locale = { en = "Locale", ["zh-cn"] = "系统语言" },
        capsule_text_color = { en = "Text color", ["zh-cn"] = "文本颜色" },
        capsule_value_color = { en = "Value color", ["zh-cn"] = "数值颜色" },
        selected_count = { en = "Selected", ["zh-cn"] = "已选数量" },
        multi_dropdown = { en = "Multi dropdown", ["zh-cn"] = "多选下拉" },
        enable_all = { en = "Enable all fields", ["zh-cn"] = "一键全开" },
        open_console = { en = "Open console", ["zh-cn"] = "打开控制台" },
        console_opened = { en = "Console opened", ["zh-cn"] = "控制台已开" },
        console_unavailable = { en = "Console unavailable", ["zh-cn"] = "控制台不可" },
        all_enabled = { en = "All capsule fields enabled", ["zh-cn"] = "状态全开" },
        appearance_settings = { en = "Appearance", ["zh-cn"] = "外观设置" },
        status_fields = { en = "Status fields", ["zh-cn"] = "状态字段" },
        action_settings = { en = "Actions", ["zh-cn"] = "操作管理" },
        status_basic = { en = "Basic fields", ["zh-cn"] = "基础显示" },
        status_player = { en = "Player fields", ["zh-cn"] = "玩家信息" },
        status_map = { en = "Map & server", ["zh-cn"] = "地图服务" },
        status_system = { en = "System fields", ["zh-cn"] = "系统信息" },
        copy = { en = "Copy", ["zh-cn"] = "复制" },
        load_settings = { en = "Load settings", ["zh-cn"] = "加载设置" },
        reset_settings = { en = "Reset defaults", ["zh-cn"] = "恢复默认" },
        defaults_preview = { en = "Defaults applied", ["zh-cn"] = "默认已用" },
        settings_loaded = { en = "Settings loaded", ["zh-cn"] = "设置载入" },
        copy_player_info = { en = "Copy player info", ["zh-cn"] = "复制资料" },
        player_info_copied = { en = "Player info copied.", ["zh-cn"] = "复制成功" },
        confirm_title = { en = "Confirm action", ["zh-cn"] = "确认操作" },
        confirm_message = {
            en = "This action cannot be undone.",
            ["zh-cn"] = "此操作不可撤销。",
        },
        confirm_action = { en = "Confirm", ["zh-cn"] = "确认执行" },
        cancel = { en = "Cancel", ["zh-cn"] = "取消操作" },
        danger_action = { en = "Danger action", ["zh-cn"] = "危险操作" },
        confirm_done = { en = "Confirmed.", ["zh-cn"] = "确认完成" },
        label_preview = { en = "Label preview", ["zh-cn"] = "标签预览" },
        section_basic = { en = "### Basics", ["zh-cn"] = "### 基础控件" },
        section_choice = { en = "### Choices", ["zh-cn"] = "### 选择控件" },
        section_advanced = { en = "### Advanced", ["zh-cn"] = "### 高级组件" },
        section_appearance = { en = "### Appearance", ["zh-cn"] = "### 外观设置" },
        section_behavior = { en = "### Behavior", ["zh-cn"] = "### 行为设置" },
        section_shortcuts = { en = "### Shortcuts & config", ["zh-cn"] = "### 快捷配置" },
        section_interaction = { en = "### Interaction", ["zh-cn"] = "### 交互弹窗" },
        section_notifications = { en = "### Notifications", ["zh-cn"] = "### 通知演示" },
        section_danger = { en = "### Danger zone", ["zh-cn"] = "### 危险操作" },
        button_sample = { en = "Sample button", ["zh-cn"] = "示例按钮" },
        rich_text_demo = {
            en = "**Bold** · ~~Strike~~ · [color=#FF5555]Color[/color]",
            ["zh-cn"] = "**粗体** · ~~删除线~~ · [color=#FF5555]彩色[/color]",
        },
        divider_preview = { en = "Divider", ["zh-cn"] = "分隔线条" },
        keybind_sample = { en = "Keybind", ["zh-cn"] = "按键绑定" },
        confirm_dialog = { en = "Confirm dialog", ["zh-cn"] = "确认弹窗" },
        custom_dialog = { en = "Custom dialog", ["zh-cn"] = "高级弹窗" },
        second_panel = { en = "Additional panel", ["zh-cn"] = "附加面板" },
        destroy_panel = { en = "Destroy panel", ["zh-cn"] = "销毁面板" },
        notification_center = { en = "Center", ["zh-cn"] = "居中显示" },
        notification_top_center = { en = "Top center", ["zh-cn"] = "上方居中" },
        notification_bottom_center = { en = "Bottom center", ["zh-cn"] = "下方居中" },
        notification_custom = { en = "Custom position", ["zh-cn"] = "自由位置" },
    }
    local errors = {
        ["MiniBlock-E1001"] = {
            en = "Required executor API is unavailable.",
            ["zh-cn"] = "缺少接口",
        },
        ["MiniBlock-E1002"] = {
            en = "Module source is empty or missing.",
            ["zh-cn"] = "模块缺失",
        },
        ["MiniBlock-E1003"] = {
            en = "Module compilation failed.",
            ["zh-cn"] = "编译失败",
        },
        ["MiniBlock-E1004"] = {
            en = "Module initialization failed.",
            ["zh-cn"] = "初始失败",
        },
        ["MiniBlock-E1005"] = {
            en = "Module must return an initialization function.",
            ["zh-cn"] = "模块无效",
        },
        ["MiniBlock-E1006"] = {
            en = "Required MiniBlock API is missing.",
            ["zh-cn"] = "接口缺失",
        },
        ["MiniBlock-E1007"] = {
            en = "UI initialization failed.",
            ["zh-cn"] = "界面错误",
        },
        ["MiniBlock-E1008"] = {
            en = "Singleton registration failed.",
            ["zh-cn"] = "注册失败",
        },
        ["MiniBlock-E2001"] = {
            en = "UI property assignment failed.",
            ["zh-cn"] = "属性失败",
        },
        ["MiniBlock-E2002"] = {
            en = "Callback execution failed.",
            ["zh-cn"] = "回调失败",
        },
        ["MiniBlock-E2003"] = {
            en = "Event connection failed.",
            ["zh-cn"] = "连接失败",
        },
        ["MiniBlock-E2004"] = {
            en = "Scheduled task failed.",
            ["zh-cn"] = "任务失败",
        },
        ["MiniBlock-E3001"] = {
            en = "Settings file is invalid or incompatible.",
            ["zh-cn"] = "设置无效",
        },
        ["MiniBlock-E3002"] = {
            en = "Settings encoding failed.",
            ["zh-cn"] = "编码失败",
        },
        ["MiniBlock-E3003"] = {
            en = "Settings could not be saved.",
            ["zh-cn"] = "保存失败",
        },
        ["MiniBlock-E3004"] = { en = "Unknown theme.", ["zh-cn"] = "主题无效" },
        ["MiniBlock-E3005"] = {
            en = "Invalid configuration value.",
            ["zh-cn"] = "参数无效",
        },
        ["MiniBlock-E9001"] = { en = "Diagnostic test error.", ["zh-cn"] = "诊断错误" },
        ["MiniBlock-E9999"] = {
            en = "An unexpected error occurred.",
            ["zh-cn"] = "未知错误",
        },
    }
    MiniBlock.Messages, MiniBlock.ErrorMessages = catalog, errors
    MiniBlock.errors = MiniBlock.errors or {}
    MiniBlock._localizedObjects = setmetatable({}, { __mode = "k" })
    local lastCopies = {}
    local function language()
        return MiniBlock.Config and MiniBlock.Config.Language == "zh-cn" and "zh-cn" or "en"
    end
    function MiniBlock:T(key)
        local item = catalog[key] or errors[key]
        return item and (item[language()] or item.en) or tostring(key)
    end
    local function localizedValue(self, object, property, key, icon)
        local value = self:IconText(icon, self:T(key))
        if
            property == "Text"
            and object.RichText ~= nil
            and self.Utilities
            and self.Utilities.RichText
        then
            object.RichText = true
            value = self.Utilities.RichText(value)
        end
        return value
    end

    function MiniBlock:BindText(object, key, property, icon)
        if not object then
            return
        end
        property = property or "Text"
        self._localizedObjects[object] = self._localizedObjects[object] or {}
        self._localizedObjects[object][property] = { key = key, icon = icon }
        object[property] = localizedValue(self, object, property, key, icon)
    end
    function MiniBlock:_RefreshLanguage()
        for object, bindings in pairs(self._localizedObjects) do
            if object.Parent then
                for property, binding in pairs(bindings) do
                    if type(binding) == "table" then
                        object[property] =
                            localizedValue(self, object, property, binding.key, binding.icon)
                    else
                        object[property] = self:T(binding)
                    end
                end
            else
                self._localizedObjects[object] = nil
            end
        end
    end
    function MiniBlock:DetectLanguage()
        local locales = {}
        local okService, service = pcall(game.GetService, game, "LocalizationService")
        if okService and service then
            pcall(function()
                locales[#locales + 1] = service.SystemLocaleId
            end)
            pcall(function()
                locales[#locales + 1] = service.RobloxLocaleId
            end)
        end
        local okPlayers, players = pcall(game.GetService, game, "Players")
        if okPlayers and players and players.LocalPlayer then
            pcall(function()
                locales[#locales + 1] = players.LocalPlayer.LocaleId
            end)
        end
        for _, locale in ipairs(locales) do
            local value = tostring(locale or ""):lower():gsub("_", "-")
            if value:match("^zh") or value:find("chinese", 1, true) then
                return "zh-cn"
            end
        end
        return "en"
    end

    function MiniBlock:SetLanguage(value, persist)
        value = tostring(value or ""):lower():gsub("_", "-")
        local auto = value == "auto"
        if auto then
            value = self:DetectLanguage()
        elseif value == "zh" or value == "zh-hans" then
            value = "zh-cn"
        end
        if value ~= "en" and value ~= "zh-cn" then
            return false, self:T("MiniBlock-E3005")
        end
        self.Config.LanguageAuto = auto
        self.Config.Language = value
        self:_RefreshLanguage()
        if self.ApplyTheme then
            self:ApplyTheme()
        end
        if self.SetVisible and self._gui then
            self:SetVisible(self._visible)
        end
        if persist ~= false and self.SaveSettings then
            self:SaveSettings()
        end
        return true
    end
    function MiniBlock:FormatError(record)
        local code = errors[record.code] and record.code or "MiniBlock-E9999"
        return table.concat({
            "[MiniBlock][ERROR][" .. code .. "] " .. self:T(code),
            "Version: " .. tostring(self.Version or "unknown"),
            "Time: " .. tostring(record.time),
            "Context: " .. tostring(record.context),
            "Count: " .. tostring(record.count or 1),
            "Details: " .. tostring(record.detail),
            "Traceback: " .. tostring(record.trace or "unavailable"),
        }, "\n")
    end
    function MiniBlock:CopyError(record)
        record = record or self.errors[#self.errors]
        if not record then
            return false, self:T("no_errors")
        end
        local copy = type(setclipboard) == "function" and setclipboard or toclipboard
        if type(copy) ~= "function" then
            return false, self:T("clipboard_unavailable")
        end
        local ok, result = pcall(copy, self:FormatError(record))
        ok = ok and result ~= false
        return ok, self:T(ok and "copied" or "clipboard_unavailable")
    end
    function MiniBlock:GetErrors()
        local result = {}
        for i, record in ipairs(self.errors) do
            result[i] = {}
            for k, v in pairs(record) do
                result[i][k] = v
            end
            result[i].text = self:FormatError(record)
        end
        return result
    end
    function MiniBlock:ReportError(code, context, detail, options)
        if self._reporting then
            return nil
        end
        self._reporting = true
        local ok, record = pcall(function()
            return MiniBlock:_BuildErrorReport(code, context, detail, options)
        end)
        self._reporting = false
        return ok and record or nil
    end
    function MiniBlock:_BuildErrorReport(code, context, detail, options)
        options = type(options) == "table" and options or {}
        code = errors[code] and code or "MiniBlock-E9999"
        local raw = type(detail) == "table" and detail.message or detail
        local trace = type(detail) == "table" and detail.trace or nil
        local timestamp = os.date and os.date("!%Y-%m-%dT%H:%M:%SZ") or tostring(os.clock())
        local record = {
            code = code,
            context = tostring(context or "runtime"),
            detail = tostring(raw or "unavailable"),
            trace = trace,
            time = timestamp,
            count = 1,
        }
        local previous = self.errors[#self.errors]
        local now = os.clock()
        local duplicate = previous
            and previous.code == code
            and previous.context == record.context
            and previous.detail == record.detail
            and now - (previous.clock or 0) < 2
        if duplicate then
            previous.count = previous.count + 1
            record = previous
        else
            record.clock = now
            self.errors[#self.errors + 1] = record
            if #self.errors > 50 then
                table.remove(self.errors, 1)
            end
        end
        record.text = self:FormatError(record)
        if not duplicate and type(warn) == "function" then
            pcall(warn, record.text)
        end
        local signature = code .. "\0" .. record.context .. "\0" .. record.detail
        if
            (not self.Config or self.Config.AutoCopyErrors ~= false)
            and now - (lastCopies[signature] or -math.huge) >= 2
        then
            record.copied = self:CopyError(record)
            lastCopies[signature] = now
        end
        if
            not duplicate
            and options.Popup ~= false
            and self.Notify
            and self._gui
            and not self._destroying
        then
            pcall(self.Notify, self, code, self:T(code), false, { Key = code, MessageKey = code })
        end
        return record
    end
    function MiniBlock:Run(context, callback, ...)
        if type(callback) ~= "function" then
            return true
        end
        local result = table.pack(self:Capture(callback, ...))
        if not result[1] then
            self:ReportError("MiniBlock-E2002", context, result[2])
        end
        return table.unpack(result, 1, result.n)
    end
    function MiniBlock:Capture(callback, ...)
        local args = table.pack(...)
        return xpcall(function()
            return callback(table.unpack(args, 1, args.n))
        end, function(err)
            local message = tostring(err)
            return {
                message = message,
                trace = debug and type(debug.traceback) == "function" and debug.traceback(
                    message,
                    2
                ) or message,
            }
        end)
    end
end
