-- Central UI translations, stable error codes and diagnostic reports.
return function(MiniBlock)
    local catalog = {
        notice = { en = "Notification", zh = "通知" },
        close = { en = "Close", zh = "关闭" },
        show = { en = "Show", zh = "显示" },
        hide = { en = "Hide", zh = "隐藏" },
        restore = { en = "Restore", zh = "恢复" },
        settings = { en = "Settings", zh = "设置" },
        shortcuts = { en = "Shortcuts", zh = "快捷" },
        on = { en = "ON", zh = "开" },
        off = { en = "OFF", zh = "关" },
        enabled_features = { en = "Enabled features", zh = "已启用功能" },
        features = { en = "Features", zh = "快捷功能" },
        sample_feature = { en = "Sample feature", zh = "示例功能" },
        strength = { en = "Strength", zh = "强度" },
        note = { en = "Note", zh = "备注" },
        input_hint = { en = "Type and press Enter", zh = "输入后回车" },
        test_notice = { en = "Test notification", zh = "测试通知" },
        ready = {
            en = "Hold a toggle to pin a shortcut. Tap Settings for details.",
            zh = "长按开关创建快捷按钮；点设置查看详情。",
        },
        theme = { en = "Theme", zh = "主题" },
        language = { en = "Language", zh = "语言" },
        hud = { en = "Feature status panel", zh = "功能状态面板" },
        hud_position = { en = "Status panel position", zh = "状态面板位置" },
        display = { en = "Display", zh = "屏幕适配" },
        scale = { en = "UI scale", zh = "界面缩放" },
        window_width = { en = "Window width", zh = "窗口宽度" },
        window_height = { en = "Window height", zh = "窗口高度" },
        popup_position = { en = "Popup position", zh = "弹窗位置" },
        popup_size = { en = "Popup size and duration", zh = "弹窗大小与时长" },
        popup_width = { en = "Popup width", zh = "弹窗宽度" },
        popup_height = { en = "Popup height", zh = "弹窗高度" },
        popup_duration = { en = "Duration (seconds)", zh = "显示时长（秒）" },
        auto_copy = { en = "Auto-copy errors", zh = "自动复制错误" },
        copy_error = { en = "Copy last error", zh = "复制最近错误" },
        no_errors = { en = "No errors recorded.", zh = "尚未记录错误。" },
        copied = { en = "Error report copied.", zh = "错误报告已复制。" },
        clipboard_unavailable = {
            en = "Clipboard API unavailable. The report remains in GetErrors().",
            zh = "剪贴板接口不可用，报告仍保留在 GetErrors()。",
        },
        save = { en = "Save settings", zh = "保存设置" },
        saved = { en = "Settings saved.", zh = "设置已保存。" },
        invalid_layout = { en = "Invalid notification layout.", zh = "弹窗布局参数无效。" },
        shortcut_hint = {
            en = "Tap to switch · Hold to remove",
            zh = "轻点切换 · 长按移除",
        },
        style_preset = { en = "Style preset", zh = "外观预设" },
        appearance = { en = "Appearance", zh = "外观自定义" },
        corner_radius = { en = "Window radius", zh = "窗口圆角" },
        control_radius = { en = "Control radius", zh = "按钮圆角" },
        row_height = { en = "Row height", zh = "按钮高度" },
        item_spacing = { en = "Button gap", zh = "按钮间距" },
        window_padding = { en = "Inner padding", zh = "窗口内边距" },
        text_size = { en = "Text size", zh = "文字大小" },
        header_height = { en = "Header height", zh = "标题栏高度" },
        opacity = { en = "Transparency", zh = "窗口透明度" },
        use_stroke = { en = "Show outlines", zh = "显示描边" },
        stroke_width = { en = "Outline width", zh = "描边粗细" },
        reduced_motion = { en = "Reduce motion", zh = "减少动态效果" },
        shortcut_layout = { en = "Shortcut layout", zh = "快捷面板排版" },
        shortcut_columns = { en = "Maximum columns", zh = "最多列数" },
        shortcut_width = { en = "Panel width", zh = "面板宽度" },
        shortcut_height = { en = "Maximum height", zh = "面板最大高度" },
        shortcut_fold = { en = "Fold shortcuts", zh = "折叠快捷面板" },
        second_feature = { en = "Another feature", zh = "第二个功能" },
        utilities = { en = "Utilities", zh = "工具示例" },
        toggle_panel = { en = "Top status bar", zh = "顶部状态栏" },
        toggle_time = { en = "Local time", zh = "本地时间" },
        toggle_uptime = { en = "Runtime", zh = "运行时间" },
        toggle_errors = { en = "Errors", zh = "错误" },
        toggle_job = { en = "Job ID", zh = "工作编号" },
        toggle_place = { en = "Place ID", zh = "地图编号" },
        toggle_players = { en = "Players", zh = "玩家数" },
        toggle_template = { en = "Display template", zh = "显示模板" },
        toggle_template_hint = {
            en = "Template tokens: {time} {uptime} {errors} {job} {place} {players} {version} {extra}",
            zh = "模板占位符：{time} {uptime} {errors} {job} {place} {players} {version} {extra}",
        },
        toggle_extra = { en = "Custom text", zh = "自定义文字" },
        toggle_reset_position = { en = "Reset position", zh = "重置默认位置" },
        toggle_clear_errors = { en = "Clear error count", zh = "清零报错计数" },
        toggle_options = { en = "Status bar settings", zh = "状态栏设置" },
        toggle_hint = {
            en = "Tap the right side for status settings.",
            zh = "点右侧打开状态设置。",
        },
        toggle_reset_done = {
            en = "Position reset to top center.",
            zh = "已重置到顶部居中。",
        },
        ui_parent = { en = "UI parent", zh = "界面父级" },
        capsule_settings = { en = "MiniBlock settings", zh = "MiniBlock 设置" },
        toggle_player = { en = "Player", zh = "玩家" },
        toggle_ping = { en = "Ping", zh = "延迟" },
        toggle_health = { en = "Health", zh = "生命" },
        toggle_position = { en = "Position", zh = "坐标" },
        toggle_account = { en = "Account age", zh = "账号年龄" },
        copy_player_info = { en = "Copy player info", zh = "复制玩家信息" },
        player_info_copied = { en = "Player info copied.", zh = "玩家信息已复制。" },
    }
    local errors = {
        ["MiniBlock-E1001"] = {
            en = "Required executor API is unavailable.",
            zh = "执行器缺少必需接口。",
        },
        ["MiniBlock-E1002"] = {
            en = "Module source is empty or missing.",
            zh = "模块源码为空或缺失。",
        },
        ["MiniBlock-E1003"] = { en = "Module compilation failed.", zh = "模块编译失败。" },
        ["MiniBlock-E1004"] = {
            en = "Module initialization failed.",
            zh = "模块初始化失败。",
        },
        ["MiniBlock-E1005"] = {
            en = "Module must return an initialization function.",
            zh = "模块必须返回初始化函数。",
        },
        ["MiniBlock-E1006"] = {
            en = "Required MiniBlock API is missing.",
            zh = "MiniBlock 必需接口缺失。",
        },
        ["MiniBlock-E1007"] = { en = "UI initialization failed.", zh = "界面初始化失败。" },
        ["MiniBlock-E1008"] = {
            en = "Singleton registration failed.",
            zh = "单例注册失败。",
        },
        ["MiniBlock-E2001"] = {
            en = "UI property assignment failed.",
            zh = "界面属性赋值失败。",
        },
        ["MiniBlock-E2002"] = { en = "Callback execution failed.", zh = "回调执行失败。" },
        ["MiniBlock-E2003"] = { en = "Event connection failed.", zh = "事件连接失败。" },
        ["MiniBlock-E2004"] = { en = "Scheduled task failed.", zh = "延迟任务执行失败。" },
        ["MiniBlock-E3001"] = {
            en = "Settings file is invalid or incompatible.",
            zh = "设置文件无效或不兼容。",
        },
        ["MiniBlock-E3002"] = { en = "Settings encoding failed.", zh = "设置编码失败。" },
        ["MiniBlock-E3003"] = { en = "Settings could not be saved.", zh = "设置保存失败。" },
        ["MiniBlock-E3004"] = { en = "Unknown theme.", zh = "主题不存在。" },
        ["MiniBlock-E3005"] = { en = "Invalid configuration value.", zh = "配置参数无效。" },
        ["MiniBlock-E9001"] = { en = "Diagnostic test error.", zh = "诊断测试错误。" },
        ["MiniBlock-E9999"] = {
            en = "An unexpected error occurred.",
            zh = "发生未预期错误。",
        },
    }
    MiniBlock.Messages, MiniBlock.ErrorMessages = catalog, errors
    MiniBlock.errors = MiniBlock.errors or {}
    MiniBlock._localizedObjects = setmetatable({}, { __mode = "k" })
    local lastCopies = {}
    local function language()
        return MiniBlock.Config and MiniBlock.Config.Language == "zh" and "zh" or "en"
    end
    function MiniBlock:T(key)
        local item = catalog[key] or errors[key]
        return item and (item[language()] or item.en) or tostring(key)
    end
    function MiniBlock:BindText(object, key, property, icon)
        if not object then
            return
        end
        property = property or "Text"
        self._localizedObjects[object] = self._localizedObjects[object] or {}
        self._localizedObjects[object][property] = { key = key, icon = icon }
        object[property] = self:IconText(icon, self:T(key))
    end
    function MiniBlock:_RefreshLanguage()
        for object, bindings in pairs(self._localizedObjects) do
            if object.Parent then
                for property, binding in pairs(bindings) do
                    if type(binding) == "table" then
                        object[property] = self:IconText(binding.icon, self:T(binding.key))
                    else
                        object[property] = self:T(binding)
                    end
                end
            else
                self._localizedObjects[object] = nil
            end
        end
    end
    function MiniBlock:SetLanguage(value, persist)
        if value ~= "en" and value ~= "zh" then
            return false, self:T("MiniBlock-E3005")
        end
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
            lastCopies = { [signature] = now }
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
        self._reporting = false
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
