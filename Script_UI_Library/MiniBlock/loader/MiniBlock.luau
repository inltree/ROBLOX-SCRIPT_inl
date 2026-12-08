--[[ MiniBlock.lua · entry point and module loader ]]

local MODULE_ORDER = { "messages", "theme", "util", "text", "status", "notify", "capsule", "detail", "menu" }
local LOCAL_BASE_CANDIDATES = { "MiniBlock/modules/", "modules/" }
local WEB_BASE_CANDIDATES = {
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/modules/",
}
local WEB_EXTENSIONS = { ".luau", ".lua" }

local function wallClock()
    local ok, value = pcall(function()
        return tick()
    end)
    if ok and type(value) == "number" then
        return value
    end
    return os.clock()
end

local startedAt = wallClock()
local loadStats = { modules = 0, localCount = 0, webCount = 0, sources = {} }

local MiniBlock
local function logError(code, context, detail)
    if MiniBlock and MiniBlock.ReportError then
        return MiniBlock:ReportError(code, context, detail, { Popup = false })
    end
    -- A fixed English bootstrap fallback is necessary before messages.lua can load.
    local text = "[MiniBlock][ERROR]["
        .. tostring(code)
        .. "] Bootstrap initialization failed.\nContext: "
        .. tostring(context)
        .. "\nDetails: "
        .. tostring(detail)
    if type(warn) == "function" then
        pcall(warn, text)
    end
    local copy = setclipboard or toclipboard
    if type(copy) == "function" then
        pcall(copy, text)
    end
end

local environment
if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
        environment = result
    end
end
environment = environment or _G
local HttpService = game:GetService("HttpService")

local running = environment.MiniBlock
if type(running) == "table" and running.__alive then
    return running
end

local readFile = readfile
local loadString = loadstring
local httpGet
do
    local ok, dataModel = pcall(function()
        return game
    end)
    if ok and dataModel then
        local okGetter, getter = pcall(function()
            return dataModel.HttpGet
        end)
        if okGetter and type(getter) == "function" then
            httpGet = function(url)
                return dataModel:HttpGet(url)
            end
        end
    end
end
if type(loadString) ~= "function" then
    logError("MiniBlock-E1001", "bootstrap", "loadstring is unavailable")
    return nil
end
if not httpGet and type(readFile) ~= "function" then
    logError("MiniBlock-E1001", "bootstrap", "HttpGet and readfile are unavailable")
    return nil
end

-- Local loading uses only executor-relative paths. A partial local set is ignored
-- as a whole, so old and new modules can never be mixed.
local localBase, localSources, localPaths, localCount = nil, {}, {}, 0
if type(readFile) == "function" then
    for _, directory in ipairs(LOCAL_BASE_CANDIDATES) do
        local sources, paths, count = {}, {}, 0
        for _, moduleName in ipairs(MODULE_ORDER) do
            for _, extension in ipairs({ ".lua", ".luau" }) do
                local path = directory .. moduleName .. extension
                local ok, source = pcall(readFile, path)
                if ok and type(source) == "string" and source ~= "" then
                    sources[moduleName] = source
                    paths[moduleName] = path
                    count = count + 1
                    break
                end
            end
        end
        if count > localCount then
            localBase, localSources, localPaths, localCount = directory, sources, paths, count
        end
        if count == #MODULE_ORDER then
            break
        end
    end
end
local useLocal = localCount == #MODULE_ORDER
local baseDirectory = useLocal and localBase or WEB_BASE_CANDIDATES[1]

local function decodeJson(raw)
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    return ok and type(decoded) == "table" and decoded or nil
end

local function cacheBust(url)
    if type(url) ~= "string" or url == "" or type(os.time) ~= "function" then
        return url
    end
    local separator = url:find("?", 1, true) and "&" or "?"
    return url .. separator .. "t=" .. tostring(os.time())
end

local meta
local metaUrl = environment.MiniBlockMetaUrl
if type(metaUrl) == "string" and metaUrl ~= "" and httpGet then
    local ok, raw = pcall(httpGet, cacheBust(metaUrl))
    if ok then
        meta = decodeJson(raw)
    end
end
if not meta and type(readFile) == "function" then
    local candidates = { "MiniBlock/meta.json", "meta.json" }
    if localBase then
        candidates[#candidates + 1] = tostring(localBase):gsub("modules/$", "") .. "meta.json"
    end
    for _, path in ipairs(candidates) do
        local ok, raw = pcall(readFile, path)
        if ok then
            meta = decodeJson(raw)
            if meta then
                break
            end
        end
    end
end
if not meta and httpGet then
    local root = tostring(baseDirectory):gsub("modules/$", "")
    local ok, raw = pcall(httpGet, cacheBust(root .. "meta.json"))
    if ok then
        meta = decodeJson(raw)
    end
end

local version = meta and type(meta.version) == "string" and meta.version ~= "" and meta.version or nil

MiniBlock = {
    Name = "MiniBlock",
    Version = version,
    Meta = meta or {},
    __alive = false,
    Theme = {},
    Utilities = {},
    menus = {},
    errors = {},
    _scopes = {},
}

local function compileSource(source, label)
    if type(source) ~= "string" or source == "" then
        return nil, "Empty source"
    end
    local ok, chunk, compileError = pcall(loadString, source, "@" .. label)
    if not ok then
        return nil, tostring(chunk)
    end
    if type(chunk) ~= "function" then
        return nil, tostring(compileError)
    end
    return chunk
end

local function loadModule(moduleName)
    local source, sourcePath
    if useLocal then
        source, sourcePath = localSources[moduleName], localPaths[moduleName]
    else
        for _, extension in ipairs(WEB_EXTENSIONS) do
            local path = baseDirectory .. moduleName .. extension
            if version then
                path = path .. "?v=" .. tostring(version)
            end
            local ok, response = pcall(httpGet, path)
            if ok and type(response) == "string" and response ~= "" then
                source, sourcePath = response, path
                break
            end
        end
    end
    if not source then
        return false, "MiniBlock-E1002", "Module source missing: " .. baseDirectory .. moduleName
    end
    local chunk, loadError = compileSource(source, sourcePath)
    if not chunk then
        return false, "MiniBlock-E1003", tostring(loadError)
    end
    loadStats.sources[moduleName] = {
        path = sourcePath,
        kind = useLocal and "local" or "web",
    }

    local capture = MiniBlock.Capture
            and function(callback, ...)
                return MiniBlock:Capture(callback, ...)
            end
        or pcall
    local okRun, factory = capture(chunk)
    if not okRun then
        return false, "MiniBlock-E1004", factory
    end
    if type(factory) ~= "function" then
        return false, "MiniBlock-E1005", "Expected an initialization function"
    end

    local okApply, applyError = capture(factory, MiniBlock)
    if not okApply then
        return false, "MiniBlock-E1004", applyError
    end
    loadStats.modules = loadStats.modules + 1
    if useLocal then
        loadStats.localCount = loadStats.localCount + 1
    else
        loadStats.webCount = loadStats.webCount + 1
    end
    return true
end

local function cleanupPartial()
    local scopes = {}
    for scope in pairs(MiniBlock._scopes) do
        scopes[#scopes + 1] = scope
    end
    for _, scope in ipairs(scopes) do
        pcall(function()
            scope:Destroy()
        end)
    end
    if MiniBlock._gui then
        pcall(function()
            MiniBlock._gui:Destroy()
        end)
    end
    MiniBlock._gui = nil
end

for _, moduleName in ipairs(MODULE_ORDER) do
    local ok, code, detail = loadModule(moduleName)
    if not ok then
        logError(code, moduleName, detail)
        cleanupPartial()
        return nil
    end
end

local requiredApi = {
    "Init",
    "Menu",
    "Notify",
    "Destroy",
    "SetFeatureStatus",
    "SetStatusVisible",
    "SetStatusPosition",
    "SetVisible",
    "ToggleVisible",
    "SetTheme",
    "SetAppearance",
    "SaveSettings",
    "LoadSettings",
}
for _, apiName in ipairs(requiredApi) do
    if type(MiniBlock[apiName]) ~= "function" then
        logError("MiniBlock-E1006", "bootstrap", apiName)
        cleanupPartial()
        return nil
    end
end

local initOk, initResult = MiniBlock:Capture(MiniBlock.Init, MiniBlock)
if not initOk or not MiniBlock._gui or not MiniBlock._gui.Parent then
    logError("MiniBlock-E1007", "bootstrap", initResult)
    cleanupPartial()
    return nil
end

MiniBlock.__alive = true
local registerOk, registerError = MiniBlock:Capture(function()
    environment.MiniBlock = MiniBlock
end)
if not registerOk then
    MiniBlock.__alive = false
    cleanupPartial()
    logError("MiniBlock-E1008", "bootstrap", registerError)
    return nil
end

local elapsed = math.max(0, math.floor((wallClock() - startedAt) * 1000 + 0.5))
local sourceLabel = useLocal and "local" or "web"
local baseDisplay = tostring(baseDirectory):gsub(
    "^https://raw.githubusercontent%.com/inltree/ROBLOX%-SCRIPT_inl/main/",
    ""
)
MiniBlock.LoadStats = {
    Version = MiniBlock.Version,
    Entry = sourceLabel,
    Source = sourceLabel,
    Base = baseDirectory,
    Modules = loadStats.modules,
    Total = #MODULE_ORDER,
    Local = loadStats.localCount,
    Web = loadStats.webCount,
    ModuleSources = loadStats.sources,
    ElapsedMs = elapsed,
}
local report = string.format(
    "[MiniBlock] %s | entry %s | modules %d/%d | local %d | web %d | base %s | %d ms",
    MiniBlock.Version or "unknown",
    sourceLabel,
    loadStats.modules,
    #MODULE_ORDER,
    loadStats.localCount,
    loadStats.webCount,
    baseDisplay,
    elapsed
)
if type(print) == "function" then
    pcall(print, report)
end

local function localizedMeta(value)
    if type(value) == "table" then
        local language = tostring(MiniBlock.Config and MiniBlock.Config.Language or "en")
        return value[language] or value["zh-cn"] or value.en or ""
    end
    return tostring(value or "")
end

function MiniBlock:ShowMetaNotice()
    local source = self.Meta and (self.Meta.announcement or self.Meta.loading) or nil
    if type(source) ~= "table" or source.show == false then
        return false
    end
    local text = localizedMeta(source.text or source.message)
    if text == "" then
        return false
    end
    local title = localizedMeta(source.title)
    if title == "" then
        title = "MiniBlock" .. (self.Version and (" " .. tostring(self.Version)) or "")
    end
    self:Notify(title, text, true, { Key = "miniblock-meta", Duration = source.duration })
    return true
end

if meta and type(meta.loading) == "table" and meta.loading.show ~= false then
    task.defer(function()
        if MiniBlock and MiniBlock.Notify then
            pcall(function()
                MiniBlock:ShowMetaNotice()
            end)
        end
    end)
end

return MiniBlock
