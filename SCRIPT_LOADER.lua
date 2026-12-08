--!nocheck
--[[
    inltree｜Lin 脚本加载器
    版本号规则：YYYYMMDD-N（日期 + 该脚本累计更新次数）
    读取 Config/Script_Config.json：按 PlaceId 匹配脚本，打印版本与最近更新；
    存在多个通道时弹出正式版 / 测试版 / 开发版选择框。

    携带参数（可选）：
    loadstring(...)({ channel = "dev", version = "20261208-2" })
    loadstring(...)("dev")  -- 简写，等价于 { channel = "dev" }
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
    VERSION = "20261208-6",
    AUTHOR = "inltree｜Lin",
}

local URLS = {
    config = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Config/Script_Config.json",
    default = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_Tools/Player_Info.luau",
    miniblock = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau",
}

local CHANNEL_META = {
    { key = "stable", label = "正式版" },
    { key = "test", label = "测试版" },
    { key = "dev", label = "开发版" },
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
                url = url,
                version = (type(raw) == "table" and raw.version) or entry.version,
                update = (type(raw) == "table" and raw.update) or entry.update,
                note = type(raw) == "table" and raw.note or nil,
            }
        end
    end
    return channels
end

local function entryPlaceIds(entry)
    local ids = {}
    if type(entry.placeIds) == "table" then
        for _, value in ipairs(entry.placeIds) do
            local id = tonumber(value)
            if id then
                ids[#ids + 1] = id
            end
        end
    end
    return ids
end

local function entryIsFallback(entry)
    if entry.fallback == true then
        return true
    end
    return #entryPlaceIds(entry) == 0 and tonumber(entry.universeId) == nil
end

local function placeLabel(entry)
    local ids = entryPlaceIds(entry)
    if #ids == 0 then
        return "通用"
    end
    local parts = {}
    for _, id in ipairs(ids) do
        parts[#parts + 1] = tostring(id)
    end
    return table.concat(parts, ",")
end

local function listSupported(maps)
    local count = 0
    for _, item in ipairs(maps) do
        if type(item) == "table" and not entryIsFallback(item) then
            count = count + 1
        end
    end
    log(("支持地图 %d"):format(count))
    for _, item in ipairs(maps) do
        if type(item) == "table" and not entryIsFallback(item) then
            print(("%s  %s  %s"):format(
                placeLabel(item),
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
    local raw = fetch(URLS.config, os.time())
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
    local universeId
    local okUniverse, universeValue = pcall(function()
        return game.UniverseId
    end)
    if okUniverse then
        universeId = tonumber(universeValue)
    end

    -- game.UniverseId 覆盖同宇宙子地图，等价于 Viewer 遍历 GetGamePlacesAsync
    local function findPlaceEntry(broad)
        if not placeId then
            return nil
        end
        for _, item in ipairs(data.maps) do
            if type(item) == "table" then
                local hasUniverse = tonumber(item.universeId) ~= nil
                if hasUniverse == broad then
                    for _, id in ipairs(entryPlaceIds(item)) do
                        if id == placeId then
                            return item
                        end
                    end
                end
            end
        end
        return nil
    end

    local entry, matchLabel
    if placeId then
        -- 专用 placeIds 条目优先，含 universeId 的广域条目其次
        entry = findPlaceEntry(false) or findPlaceEntry(true)
        if entry then
            matchLabel = "地图匹配"
        end
    end

    if not entry and universeId and universeId > 0 then
        for _, item in ipairs(data.maps) do
            if type(item) == "table" and tonumber(item.universeId) == universeId then
                entry, matchLabel = item, "宇宙匹配"
                break
            end
        end
    end

    if not entry then
        for _, item in ipairs(data.maps) do
            if type(item) == "table" and entryIsFallback(item) then
                entry, matchLabel = item, "通用匹配"
                break
            end
        end
    end

    if not entry then
        warnLog("地图未登记")
        listSupported(data.maps)
        notify(gameName, "暂无脚本", 5)
        loadDefault()
        return
    end

    if matchLabel == "通用匹配" then
        warnLog("地图未登记")
        listSupported(data.maps)
        notify(gameName, "通用脚本", 5)
    end

    logLine("匹配方式", matchLabel)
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
    if requestedChannel or requestedVersion then
        logLine("参数载入", ("channel=%s version=%s"):format(
            tostring(requestedChannel or "-"),
            tostring(requestedVersion or "-")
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

    if requestedChannel then
        selected = findChannel(requestedChannel)
        if not selected then
            warnLog(("通道不存在 %s"):format(requestedChannel))
        end
    end

    if requestedVersion then
        local previous = selected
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
            if previous and matched.key ~= previous.key then
                warnLog(("改用版本 %s"):format(matched.label))
            end
            selected = matched
        else
            warnLog(("版本不存在 %s"):format(requestedVersion))
        end
    end

    if not selected then
        selected = stable
    end

    local sourceLabel = (requestedChannel or requestedVersion) and "指定通道" or "默认通道"
    logLine(sourceLabel, ("%s · %s"):format(selected.label, tostring(selected.version or "-")))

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
logLine("加载耗时", durationText(nowSeconds() - STARTED_AT))
