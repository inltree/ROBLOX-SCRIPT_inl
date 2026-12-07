--[[ MiniBlock.lua · 入口与模块加载器 ]]

local MODULE_ORDER = { "messages", "theme", "util", "text", "status", "notify", "detail", "menu" }
local WEB_BASE_CANDIDATES = {
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/modules/",
}
local VERSION = "12.3.10.1"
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
local loadStats = { modules = 0, webCount = 0, sources = {} }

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
if not httpGet then
    logError("MiniBlock-E1001", "bootstrap", "HttpGet is unavailable")
    return nil
end

local baseDirectory = WEB_BASE_CANDIDATES[1]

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

local function loadModule(moduleName)
    local source, sourcePath
    for _, extension in ipairs(WEB_EXTENSIONS) do
        local path = baseDirectory .. moduleName .. extension
        local ok, response = pcall(httpGet, path)
        if ok and type(response) == "string" and response ~= "" then
            source, sourcePath = response, path
            break
        end
    end
    if not source then
        return false,
            "MiniBlock-E1002",
            "Module source missing: " .. baseDirectory .. moduleName .. ".luau"
    end
    local chunk, loadError = compileSource(source, sourcePath)
    if not chunk then
        return false, "MiniBlock-E1003", tostring(loadError)
    end
    loadStats.sources[moduleName] = { path = sourcePath, kind = "web" }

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
    loadStats.webCount = loadStats.webCount + 1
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
local baseDisplay = tostring(baseDirectory):gsub(
    "^https://raw.githubusercontent%.com/inltree/ROBLOX%-SCRIPT_inl/main/",
    ""
)
MiniBlock.LoadStats = {
    Version = VERSION,
    Entry = "web",
    Source = "web",
    Base = baseDirectory,
    Modules = loadStats.modules,
    Total = #MODULE_ORDER,
    Web = loadStats.webCount,
    ModuleSources = loadStats.sources,
    ElapsedMs = elapsed,
}
local report = string.format(
    "[MiniBlock] %s | entry web | modules %d/%d | base %s | %d ms",
    VERSION,
    loadStats.modules,
    #MODULE_ORDER,
    baseDisplay,
    elapsed
)
if type(print) == "function" then
    pcall(print, report)
end

return MiniBlock
