--[[ MiniBlock.lua · 入口与模块加载器 ]]

local MODULE_ORDER = { "messages", "theme", "util", "text", "status", "notify", "detail", "menu" }
local LOCAL_BASE_CANDIDATES = {
    "MiniBlock/modules/",
    "modules/",
    "/storage/emulated/0/Delta/Workspace/MiniBlock/modules/",
    "Download/DSH-Go/MiniBlock/modules/",
    "/sdcard/Download/DSH-Go/MiniBlock/modules/",
}
-- Deployment entry sets MiniBlockPreferWeb so these are read before local copies.
local WEB_BASE_CANDIDATES = {
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/modules/",
}
local VERSION = "20261207-12.3.2"
local CACHE_DIR = "MiniBlock/cache/" .. VERSION .. "/"
local LOCAL_EXTENSIONS = { ".lua", ".luau" }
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
local loadStats = { modules = 0, localCount = 0, webCount = 0, cacheCount = 0, sources = {} }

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

local running = environment.MiniBlock
if type(running) == "table" and running.__alive then
    return running
end

local readFile = readfile
local writeFile = writefile
local makeFolder = makefolder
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
if type(readFile) ~= "function" and not httpGet then
    logError("MiniBlock-E1001", "bootstrap", "readfile and HttpGet are unavailable")
    return nil
end

local preferWeb = environment.MiniBlockPreferWeb == true
local BASE_CANDIDATES = {}
local function addBases(list)
    for _, base in ipairs(list) do
        BASE_CANDIDATES[#BASE_CANDIDATES + 1] = base
    end
end
if preferWeb then
    -- Web deployment must stay on the published modules; the versioned cache
    -- remains the only offline fallback, so mixed local versions cannot load.
    addBases(WEB_BASE_CANDIDATES)
else
    addBases(LOCAL_BASE_CANDIDATES)
    addBases(WEB_BASE_CANDIDATES)
end

local function isWeb(path)
    return type(path) == "string" and path:match("^https?://") ~= nil
end

local function readSource(path)
    if isWeb(path) then
        if not httpGet then
            return nil
        end
        local ok, source = pcall(httpGet, path)
        if ok and type(source) == "string" and source ~= "" then
            return source
        end
        return nil
    end
    if type(readFile) ~= "function" then
        return nil
    end
    local ok, source = pcall(readFile, path)
    if ok and type(source) == "string" and source ~= "" then
        return source
    end
    return nil
end

local function inspectDirectory(directory)
    local sources, paths, count = {}, {}, 0
    local extensions = isWeb(directory) and WEB_EXTENSIONS or LOCAL_EXTENSIONS
    for _, moduleName in ipairs(MODULE_ORDER) do
        for _, extension in ipairs(extensions) do
            local path = directory .. moduleName .. extension
            local source = readSource(path)
            if source then
                sources[moduleName] = source
                paths[moduleName] = path
                count = count + 1
                break
            end
        end
    end
    return sources, paths, count
end

local baseDirectory, localSources, localPaths, bestCount = BASE_CANDIDATES[1], {}, {}, -1
for _, directory in ipairs(BASE_CANDIDATES) do
    local sources, paths, count = inspectDirectory(directory)
    if count > bestCount then
        baseDirectory, localSources, localPaths, bestCount = directory, sources, paths, count
    end
    if count == #MODULE_ORDER then
        break
    end
end

MiniBlock = {
    Name = "MiniBlock",
    Version = VERSION,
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

local function readCache(moduleName)
    local path = CACHE_DIR .. moduleName .. ".lua"
    if type(readFile) ~= "function" then
        return nil, path
    end
    local ok, source = pcall(readFile, path)
    if ok and type(source) == "string" and source ~= "" then
        return source, path
    end
    return nil, path
end

local function saveCache(moduleName, source)
    if type(writeFile) ~= "function" then
        return
    end
    if type(makeFolder) == "function" then
        pcall(makeFolder, "MiniBlock/cache")
        pcall(makeFolder, "MiniBlock/cache/" .. VERSION)
    end
    pcall(writeFile, CACHE_DIR .. moduleName .. ".lua", source)
end

local function loadModule(moduleName)
    local source = localSources[moduleName]
    local sourcePath = localPaths[moduleName] or (baseDirectory .. moduleName .. ".lua")
    local chunk, loadError
    local hadSource = source ~= nil
    local usedCache = false

    if source then
        chunk, loadError = compileSource(source, sourcePath)
        if chunk then
            -- 只缓存通过编译检查的源码；写缓存失败不影响启动。
            saveCache(moduleName, source)
        end
    else
        loadError = "Module source missing: " .. sourcePath
    end

    if not chunk then
        local cachedSource, cachePath = readCache(moduleName)
        if cachedSource then
            hadSource = true
            usedCache = true
            chunk, loadError = compileSource(cachedSource, cachePath)
            if chunk then
                source = cachedSource
                sourcePath = cachePath
            end
        else
            loadError = tostring(loadError) .. "; cache unavailable: " .. cachePath
        end
    end

    if not chunk then
        return false, hadSource and "MiniBlock-E1003" or "MiniBlock-E1002", tostring(loadError)
    end

    local sourceKind = usedCache and "cache" or (isWeb(baseDirectory) and "web" or "local")
    loadStats.sources[moduleName] = { path = sourcePath, kind = sourceKind }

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
    if usedCache then
        loadStats.cacheCount = loadStats.cacheCount + 1
    elseif isWeb(baseDirectory) then
        loadStats.webCount = loadStats.webCount + 1
    else
        loadStats.localCount = loadStats.localCount + 1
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
local sourceLabel = "local"
if loadStats.webCount > 0 and loadStats.localCount == 0 and loadStats.cacheCount == 0 then
    sourceLabel = "web"
elseif loadStats.cacheCount > 0 or (loadStats.webCount > 0 and loadStats.localCount > 0) then
    sourceLabel = "mixed"
end
local baseDisplay = tostring(baseDirectory):gsub(
    "^https://raw.githubusercontent%.com/inltree/ROBLOX%-SCRIPT_inl/main/",
    ""
)
local entryDisplay = isWeb(baseDirectory) and "web" or "local"
MiniBlock.LoadStats = {
    Version = VERSION,
    Entry = entryDisplay,
    Source = sourceLabel,
    Base = baseDirectory,
    CacheDir = CACHE_DIR,
    Modules = loadStats.modules,
    Total = #MODULE_ORDER,
    Local = loadStats.localCount,
    Web = loadStats.webCount,
    Cache = loadStats.cacheCount,
    ModuleSources = loadStats.sources,
    ElapsedMs = elapsed,
}
local report = string.format(
    "[MiniBlock] %s | entry %s | modules %d/%d | local %d | web %d | cache %d | base %s | cache %s | %d ms",
    VERSION,
    entryDisplay,
    loadStats.modules,
    #MODULE_ORDER,
    loadStats.localCount,
    loadStats.webCount,
    loadStats.cacheCount,
    baseDisplay,
    CACHE_DIR,
    elapsed
)
if type(print) == "function" then
    pcall(print, report)
end

return MiniBlock
