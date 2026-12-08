--!nocheck
--[[
    inltree｜Lin 脚本加载器
    版本号规则：YYYYMMDD-N（日期 + 该脚本累计更新次数）
    读取 Config/Script_Info.json：按 PlaceId 匹配脚本，打印版本与最近更新；
    存在多个通道时弹出正式版 / 测试版 / 开发版选择框。

    携带参数（可选）：
    loadstring(...)({ channel = "dev", version = "20261208-2", prompt = false })
    loadstring(...)("dev")            -- 简写，等价于 { channel = "dev" }
    loadstring(...)({ timeout = 10 }) -- 弹窗 10 秒后自动选择正式版
    loadstring(...)({ timeout = 0 })  -- 不弹窗，直接加载正式版
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local CHUNK_OPTIONS = ...

local virtualUser
do
    local ok, service = pcall(function()
        return game:GetService("VirtualUser")
    end)
    virtualUser = ok and service or nil
end

local LOADER = {
    VERSION = "20261208-2",
    AUTHOR = "inltree｜Lin",
}

local URLS = {
    info = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Config/Script_Info.json",
    default = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_Tools/Player_Info.luau",
    miniblock = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau",
}

local CHANNEL_META = {
    { key = "stable", label = "正式版", accent = Color3.fromRGB(92, 168, 255) },
    { key = "test", label = "测试版", accent = Color3.fromRGB(232, 176, 74) },
    { key = "dev", label = "开发版", accent = Color3.fromRGB(188, 128, 250) },
}

local CHANNEL_ALIASES = {
    stable = "stable",
    release = "stable",
    ["正式版"] = "stable",
    ["正式"] = "stable",
    test = "test",
    beta = "test",
    ["测试版"] = "test",
    ["测试"] = "test",
    dev = "dev",
    development = "dev",
    debug = "dev",
    ["开发版"] = "dev",
    ["开发"] = "dev",
}

local function getEnv()
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then
            return value
        end
    end
    return _G
end

local function resolveOptions(raw)
    if type(raw) == "string" then
        return { channel = raw }
    end
    if type(raw) == "table" then
        return raw
    end
    local env = getEnv()
    if type(env) == "table" and type(env.INL_LOADER_OPTIONS) == "table" then
        return env.INL_LOADER_OPTIONS
    end
    return {}
end

local function readOption(options, ...)
    for _, key in ipairs({ ... }) do
        if options[key] ~= nil then
            return options[key]
        end
    end
    return nil
end

local function normalizeChannel(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local key = value:lower():gsub("%s+", "")
    return CHANNEL_ALIASES[key] or CHANNEL_ALIASES[value]
end

local function normalizeVersion(value)
    if type(value) ~= "string" then
        return nil
    end
    local version = value:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^[vV]", "")
    return version ~= "" and version or nil
end

local OPTIONS = resolveOptions(CHUNK_OPTIONS)

local function nowSeconds()
    local ok, value = pcall(function()
        return tick()
    end)
    if ok and type(value) == "number" then
        return value
    end
    return os.clock()
end

local STARTED_AT = nowSeconds()
local SELECT_WAIT = 0

local function durationText(seconds)
    local ms = math.max(0, (tonumber(seconds) or 0) * 1000)
    if ms < 1000 then
        return ("%d ms"):format(math.floor(ms + 0.5))
    end
    return ("%.2f 秒"):format(ms / 1000)
end

local function elapsedText(startedAt)
    return durationText(nowSeconds() - startedAt)
end

--==========================================================================
-- 输出
--==========================================================================
local function log(message)
    print("[inltree] " .. tostring(message))
end

local function warnLog(message)
    warn("[inltree] " .. tostring(message))
end

local function notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = tostring(title),
            Text = tostring(text),
            Duration = duration or 3,
        })
    end)
end

local function logLine(label, value)
    print(("[inltree] %s %s"):format(label, tostring(value)))
end

--==========================================================================
-- 网络与版本
--==========================================================================
local function cacheBust(url, tag)
    if type(url) ~= "string" or url == "" then
        return url
    end
    local separator = url:find("?", 1, true) and "&" or "?"
    return ("%s%s_=%s"):format(url, separator, tostring(tag or os.time()))
end

local function fetch(url, tag)
    if type(url) ~= "string" or url == "" then
        return nil
    end
    local ok, body = pcall(function()
        return game:HttpGet(cacheBust(url, tag))
    end)
    if not ok or type(body) ~= "string" or body == "" then
        return nil
    end
    return body
end

local function decodeJson(raw)
    local ok, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    return ok and type(data) == "table" and data or nil
end

local function getGameName()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    return ok and type(info) == "table" and info.Name or "Unknown Game"
end

local function parseVersion(version)
    local date, count = tostring(version or ""):match("^(%d%d%d%d%d%d%d%d)%-(%d+)$")
    if not date then
        return nil
    end
    local year = tonumber(date:sub(1, 4))
    local month = tonumber(date:sub(5, 6))
    local day = tonumber(date:sub(7, 8))
    local total = tonumber(count)
    if not year or not month or not day or not total then
        return nil
    end
    if month < 1 or month > 12 or day < 1 or day > 31 then
        return nil
    end
    return {
        date = date,
        total = total,
    }
end

local function describeVersion(entry)
    if entry.version == nil or entry.version == "" then
        return "-", nil
    end
    local parsed = parseVersion(entry.version)
    if not parsed then
        warnLog(("版本格式 %s"):format(tostring(entry.version)))
        return tostring(entry.version), nil
    end
    if type(entry.updatedAt) == "string" and entry.updatedAt:gsub("-", "") ~= parsed.date then
        warnLog(("日期不符 %s"):format(parsed.date))
    end
    return tostring(entry.version), parsed
end

local function buildChannels(entry)
    local configured = type(entry.channels) == "table" and entry.channels or {}
    local channels = {}
    for _, meta in ipairs(CHANNEL_META) do
        local raw = configured[meta.key]
        local url
        if type(raw) == "table" then
            url = raw.url or entry.url
        elseif meta.key == "stable" then
            url = entry.url
        end
        if type(url) == "string" and url ~= "" then
            channels[#channels + 1] = {
                key = meta.key,
                label = meta.label,
                accent = meta.accent,
                url = url,
                version = (type(raw) == "table" and raw.version) or entry.version,
                update = (type(raw) == "table" and raw.update) or entry.update,
                note = type(raw) == "table" and raw.note or nil,
            }
        end
    end
    return channels
end

local function listSupported(maps)
    log(("支持地图 %d"):format(#maps))
    for _, item in ipairs(maps) do
        if type(item) == "table" then
            print(("%s  %s  %s"):format(
                tostring(item.placeId or "-"),
                tostring(item.version or "-"),
                tostring(item.scriptName or "-")
            ))
        end
    end
end

--==========================================================================
-- 加载
--==========================================================================
local function loadScript(url, tag)
    local source = fetch(url, tag or os.time())
    if not source then
        return false, "下载失败"
    end
    local compiled, chunk = pcall(loadstring, source, "@" .. url)
    if not compiled or type(chunk) ~= "function" then
        return false, "编译失败: " .. tostring(chunk)
    end
    local ran, err = pcall(chunk)
    if not ran then
        return false, "执行失败: " .. tostring(err)
    end
    return true
end

local function preloadMiniBlock()
    if type(loadstring) ~= "function" then
        return nil
    end
    local source = fetch(URLS.miniblock, os.time())
    if not source then
        return nil
    end
    local compiled, chunk = pcall(loadstring, source, "@MiniBlock.luau")
    if not compiled or type(chunk) ~= "function" then
        return nil
    end
    local ran, result = pcall(chunk)
    if ran and type(result) == "table" and type(result.Menu) == "function" then
        local env = getEnv()
        if env then
            env.MiniBlock = result
        end
        return result
    end
    return nil
end

local function loadDefault()
    logLine("默认脚本", "Player Info")
    local startedAt = nowSeconds()
    local ok, err = loadScript(URLS.default, os.time())
    logLine("默认耗时", elapsedText(startedAt))
    if not ok then
        warnLog(("默认脚本失败 %s"):format(tostring(err)))
        notify("加载失败", "默认脚本失败", 8)
    end
end

local function setupAntiAfk()
    local handled = false
    if type(getconnections) == "function" then
        handled = pcall(function()
            for _, connection in ipairs(getconnections(LocalPlayer.Idled)) do
                if type(connection) == "table" and connection.Disable then
                    connection:Disable()
                elseif type(connection) == "table" and connection.Disconnect then
                    connection:Disconnect()
                end
            end
        end)
    end
    if not handled and virtualUser then
        pcall(function()
            LocalPlayer.Idled:Connect(function()
                virtualUser:CaptureController()
                virtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end
    if handled then
        log("防挂机已启用")
    elseif virtualUser then
        log("防挂机已兜底")
    else
        log("防挂机不可用")
    end
end

--==========================================================================
-- 通道选择弹窗
--==========================================================================
local function showChannelPicker(gameName, entry, channels, preferredKey, timeoutSeconds)
    timeoutSeconds = math.max(1, math.floor(tonumber(timeoutSeconds) or 20))
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then
        local ok, value = pcall(function()
            return LocalPlayer:WaitForChild("PlayerGui", 5)
        end)
        playerGui = ok and value or nil
    end
    if not playerGui then
        return nil
    end

    local selection
    local gui = Instance.new("ScreenGui")
    gui.Name = "INL_ScriptChannelPicker"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 200
    gui.Parent = playerGui

    local viewport = Vector2.new(1280, 720)
    if workspace and workspace.CurrentCamera then
        viewport = workspace.CurrentCamera.ViewportSize
    end

    local rowHeight = 60
    local gap = 8
    local listHeight = #channels * rowHeight + (#channels - 1) * gap
    local width = math.clamp(viewport.X - 48, 280, 430)
    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(width, 180 + listHeight)
    frame.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(72, 76, 86)
    stroke.Thickness = 1
    stroke.Transparency = 0.2
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(18, 14)
    title.Size = UDim2.new(1, -36, 0, 22)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 17
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(240, 242, 246)
    title.Text = "选择脚本版本"
    title.Parent = frame

    local subtitle = Instance.new("TextLabel")
    subtitle.BackgroundTransparency = 1
    subtitle.Position = UDim2.fromOffset(18, 38)
    subtitle.Size = UDim2.new(1, -36, 0, 16)
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextSize = 12
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.TextColor3 = Color3.fromRGB(154, 158, 168)
    subtitle.Text = ("%s · %s"):format(tostring(gameName), tostring(entry.scriptName or "脚本"))
    subtitle.TextTruncate = Enum.TextTruncate.AtEnd
    subtitle.Parent = frame

    local info = Instance.new("TextLabel")
    info.Position = UDim2.fromOffset(18, 62)
    info.Size = UDim2.new(1, -36, 0, 62)
    info.BackgroundColor3 = Color3.fromRGB(36, 39, 46)
    info.BorderSizePixel = 0
    info.Font = Enum.Font.Gotham
    info.TextSize = 12
    info.TextWrapped = true
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.TextColor3 = Color3.fromRGB(196, 200, 210)
    info.Text = ("版本 %s（%s）\n%s"):format(
        tostring(entry.version or "-"),
        tostring(entry.updatedAt or "-"),
        tostring(entry.update or "暂无更新说明")
    )
    info.Parent = frame

    local infoCorner = Instance.new("UICorner")
    infoCorner.CornerRadius = UDim.new(0, 6)
    infoCorner.Parent = info

    local infoPadding = Instance.new("UIPadding")
    infoPadding.PaddingTop = UDim.new(0, 8)
    infoPadding.PaddingBottom = UDim.new(0, 8)
    infoPadding.PaddingLeft = UDim.new(0, 10)
    infoPadding.PaddingRight = UDim.new(0, 10)
    infoPadding.Parent = info

    local list = Instance.new("Frame")
    list.BackgroundTransparency = 1
    list.Position = UDim2.fromOffset(18, 138)
    list.Size = UDim2.new(1, -36, 0, listHeight)
    list.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, gap)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    local function choose(key)
        if selection then
            return
        end
        selection = key
        if gui.Parent then
            gui:Destroy()
        end
    end

    for index, channel in ipairs(channels) do
        local button = Instance.new("TextButton")
        button.LayoutOrder = index
        button.Size = UDim2.new(1, 0, 0, rowHeight)
        button.BackgroundColor3 = Color3.fromRGB(40, 43, 51)
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.Parent = list

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 8)
        buttonCorner.Parent = button

        local accent = Instance.new("Frame")
        accent.Size = UDim2.new(0, 3, 1, -16)
        accent.Position = UDim2.fromOffset(0, 8)
        accent.BackgroundColor3 = channel.accent
        accent.BorderSizePixel = 0
        accent.Parent = button

        local hasNote = type(channel.note) == "string" and channel.note ~= ""
        local textY = hasNote and 7 or 18

        local nameLabel = Instance.new("TextLabel")
        nameLabel.BackgroundTransparency = 1
        nameLabel.Position = UDim2.fromOffset(14, textY)
        nameLabel.Size = UDim2.new(0.6, -20, 0, 18)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 15
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.TextColor3 = Color3.fromRGB(238, 240, 244)
        nameLabel.Text = channel.label
        nameLabel.Parent = button

        local versionLabel = Instance.new("TextLabel")
        versionLabel.BackgroundTransparency = 1
        versionLabel.Position = UDim2.new(0.6, 0, 0, textY)
        versionLabel.Size = UDim2.new(0.4, -14, 0, 18)
        versionLabel.Font = Enum.Font.Gotham
        versionLabel.TextSize = 13
        versionLabel.TextXAlignment = Enum.TextXAlignment.Right
        versionLabel.TextColor3 = Color3.fromRGB(168, 172, 182)
        versionLabel.Text = tostring(channel.version or "-")
        versionLabel.Parent = button

        if hasNote then
            local note = Instance.new("TextLabel")
            note.BackgroundTransparency = 1
            note.Position = UDim2.fromOffset(14, 29)
            note.Size = UDim2.new(1, -28, 0, 16)
            note.Font = Enum.Font.Gotham
            note.TextSize = 11
            note.TextXAlignment = Enum.TextXAlignment.Left
            note.TextColor3 = Color3.fromRGB(150, 154, 164)
            note.Text = channel.note
            note.TextTruncate = Enum.TextTruncate.AtEnd
            note.Parent = button
        end

        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
        end)
        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(40, 43, 51)
        end)
        button.MouseButton1Click:Connect(function()
            choose(channel.key)
        end)
    end

    local footer = Instance.new("TextLabel")
    footer.BackgroundTransparency = 1
    footer.Position = UDim2.fromOffset(18, 148 + listHeight)
    footer.Size = UDim2.new(1, -36, 0, 16)
    footer.Font = Enum.Font.Gotham
    footer.TextSize = 11
    footer.TextXAlignment = Enum.TextXAlignment.Left
    footer.TextColor3 = Color3.fromRGB(140, 144, 154)
    footer.Parent = frame

    local initial = channels[1]
    for _, channel in ipairs(channels) do
        if channel.key == preferredKey then
            initial = channel
            break
        end
    end
    footer.Text = ("%d 秒后自动选择%s"):format(timeoutSeconds, initial.label)

    local defaultKey = initial.key
    task.spawn(function()
        for remaining = timeoutSeconds, 1, -1 do
            if selection or not gui.Parent then
                return
            end
            footer.Text = ("%d 秒后自动选择%s"):format(remaining, initial.label)
            task.wait(1)
        end
        choose(defaultKey)
    end)

    local deadline = os.clock() + timeoutSeconds + 2
    while not selection and os.clock() < deadline do
        task.wait(0.1)
    end
    if not selection then
        choose(defaultKey)
    end
    return selection
end

--==========================================================================
-- 主流程
--==========================================================================
local function main()
    if type(loadstring) ~= "function" then
        error("执行器缺少 loadstring，无法加载脚本")
    end

    local gameName = getGameName()
    log(("加载器 %s"):format(LOADER.VERSION))
    logLine("加载作者", LOADER.AUTHOR)
    logLine("当前地图", ("%s (%s)"):format(gameName, tostring(game.PlaceId)))
    notify(gameName, "配置读取", 3)

    local configStartedAt = nowSeconds()
    local raw = fetch(URLS.info, os.time())
    local data = raw and decodeJson(raw) or nil
    logLine("配置耗时", elapsedText(configStartedAt))
    if type(data) ~= "table" or type(data.maps) ~= "table" then
        warnLog("配置读取失败")
        notify("加载器", "配置读取失败", 5)
        loadDefault()
        return
    end

    local loaderInfo = type(data.loader) == "table" and data.loader or {}
    logLine("配置版本", ("%s · %s"):format(loaderInfo.version or "-", data.updatedAt or "-"))
    logLine("结构版本", tostring(data.schema or "-"))
    logLine("地图数量", tostring(#data.maps))
    logLine("加载更新", loaderInfo.update or "-")
    if type(loaderInfo.version) == "string" and loaderInfo.version ~= LOADER.VERSION then
        warnLog(("版本不同 %s / %s"):format(loaderInfo.version, LOADER.VERSION))
    end

    local placeId = tonumber(game.PlaceId)
    local entry
    for _, item in ipairs(data.maps) do
        if type(item) == "table" and tonumber(item.placeId) == placeId then
            entry = item
            break
        end
    end

    if not entry then
        warnLog("地图未登记")
        listSupported(data.maps)
        notify(gameName, "暂无脚本", 5)
        loadDefault()
        return
    end

    local version, parsed = describeVersion(entry)
    logLine("匹配脚本", entry.scriptName or "-")
    logLine("脚本描述", entry.description or "-")
    logLine("脚本作者", entry.author or "-")
    logLine("脚本版本", parsed and ("%s（累计 %d 次）"):format(version, parsed.total) or version)
    logLine("更新日期", entry.updatedAt or "-")
    logLine("最近更新", entry.update or "-")

    local channels = buildChannels(entry)
    if #channels == 0 then
        warnLog("暂无脚本")
        listSupported(data.maps)
        notify(gameName, "暂无脚本", 5)
        loadDefault()
        return
    end

    local labels = {}
    for _, channel in ipairs(channels) do
        labels[#labels + 1] = ("%s %s"):format(channel.label, tostring(channel.version or "-"))
    end
    logLine("可用通道", table.concat(labels, " / "))
    for _, channel in ipairs(channels) do
        if channel.note then
            logLine("通道备注", ("%s %s"):format(channel.label, channel.note))
        end
    end

    local requestedChannel = normalizeChannel(readOption(OPTIONS, "channel", "Channel"))
    local requestedVersion = normalizeVersion(readOption(OPTIONS, "version", "Version"))
    local requestedDefault = normalizeChannel(readOption(
        OPTIONS,
        "default",
        "Default",
        "fallback",
        "Fallback"
    ))
    local promptValue = readOption(OPTIONS, "prompt", "Prompt")
    local forcePrompt = promptValue == true
    local skipPrompt = promptValue == false

    local timeoutValue = tonumber(readOption(
        OPTIONS,
        "timeout",
        "Timeout",
        "popupTimeout",
        "PopupTimeout",
        "wait",
        "Wait"
    ))
    local popupTimeout = 20
    if timeoutValue then
        popupTimeout = math.clamp(math.floor(timeoutValue), 0, 120)
    end
    if forcePrompt and popupTimeout <= 0 then
        popupTimeout = 20
    end

    if requestedChannel or requestedVersion or requestedDefault or promptValue ~= nil or timeoutValue then
        logLine("参数载入", ("channel=%s version=%s default=%s prompt=%s timeout=%s"):format(
            tostring(requestedChannel or "-"),
            tostring(requestedVersion or "-"),
            tostring(requestedDefault or "-"),
            tostring(promptValue),
            tostring(popupTimeout)
        ))
    end

    local function findChannel(key)
        for _, channel in ipairs(channels) do
            if channel.key == key then
                return channel
            end
        end
        return nil
    end

    local stable = findChannel("stable") or channels[1]
    local selected
    local explicit = false

    if requestedChannel then
        selected = findChannel(requestedChannel)
        if selected then
            explicit = true
        else
            warnLog(("通道不存在 %s"):format(requestedChannel))
        end
    end

    if requestedVersion then
        local matched
        if selected and tostring(selected.version or "") == requestedVersion then
            matched = selected
        else
            for _, channel in ipairs(channels) do
                if tostring(channel.version or "") == requestedVersion then
                    matched = channel
                    break
                end
            end
        end
        if matched then
            if requestedChannel and selected and matched.key ~= selected.key then
                warnLog(("改用版本 %s"):format(matched.label))
            end
            selected = matched
            explicit = true
        else
            local versions = {}
            for _, channel in ipairs(channels) do
                versions[#versions + 1] = tostring(channel.version or "-")
            end
            warnLog(("版本不存在 %s"):format(requestedVersion))
        end
    end

    local fallback
    if requestedDefault then
        fallback = findChannel(requestedDefault)
        if not fallback then
            warnLog(("默认通道无效 %s"):format(requestedDefault))
        end
    end

    if not selected then
        selected = fallback or stable
    end
    fallback = fallback or selected or stable

    local shouldPrompt = #channels > 1 and popupTimeout > 0
    if skipPrompt or (explicit and not forcePrompt) then
        shouldPrompt = false
    end

    if shouldPrompt then
        logLine("通道选择", ("%d 秒后自动 %s"):format(popupTimeout, fallback.label))
        notify(gameName, "选择版本", 5)
        local promptStartedAt = nowSeconds()
        local pickOk, key = pcall(
            showChannelPicker,
            gameName,
            entry,
            channels,
            fallback.key,
            popupTimeout
        )
        SELECT_WAIT = SELECT_WAIT + (nowSeconds() - promptStartedAt)
        if pickOk and key then
            for _, channel in ipairs(channels) do
                if channel.key == key then
                    selected = channel
                    break
                end
            end
        else
            warnLog("弹窗创建失败")
        end
    elseif #channels > 1 then
        logLine("跳过弹窗", ("%s · %s"):format(selected.label, tostring(selected.version or "-")))
    end

    local env = getEnv()
    if env then
        env.INL_SCRIPT_INFO = {
            scriptName = entry.scriptName,
            channel = selected.key,
            channelLabel = selected.label,
            version = selected.version,
            placeId = placeId,
            loadedAt = os.time(),
        }
    end

    if entry.ui == "MiniBlock" then
        local preloadStartedAt = nowSeconds()
        logLine("界面预载", "MiniBlock")
        local preloadOk, preloaded = pcall(preloadMiniBlock)
        logLine("界面耗时", durationText(nowSeconds() - preloadStartedAt))
        if not preloadOk or not preloaded then
            warnLog("界面预载失败")
        end
    end

    logLine("开始加载", ("%s · %s"):format(selected.label, tostring(selected.version or "-")))
    logLine("加载地址", selected.url)
    if selected.note then
        logLine("通道说明", selected.note)
    end

    local scriptStartedAt = nowSeconds()
    local ok, err = loadScript(selected.url, selected.version or os.time())
    local loadElapsed = nowSeconds() - scriptStartedAt
    if not ok then
        warnLog(("加载失败 %s"):format(tostring(err)))
        logLine("脚本耗时", durationText(loadElapsed))
        notify("加载失败", "回退默认", 6)
        loadDefault()
        return
    end

    logLine("加载成功", ("%s · %s"):format(selected.label, tostring(selected.version or "")))
    logLine("脚本耗时", durationText(loadElapsed))
    notify(gameName, ("%s · %s"):format(selected.label, tostring(selected.version or "")), 4)
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
    warnLog("加载异常 " .. tostring(err))
    notify("加载异常", "查看控制台", 8)
end
setupAntiAfk()
if SELECT_WAIT > 0 then
    logLine("选择耗时", durationText(SELECT_WAIT))
end
logLine("加载耗时", durationText(nowSeconds() - STARTED_AT - SELECT_WAIT))
