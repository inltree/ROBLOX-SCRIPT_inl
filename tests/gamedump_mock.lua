-- Standalone regression mock for Script_Tools/GameDump.luau (schema v2).
-- Run from the repository root with: lua tests/gamedump_mock.lua [--output-dir PATH]
-- The mock keeps a virtual filesystem in memory; output-dir receives a disk copy
-- solely for independent JSON validation (for example with Python).

local function scriptDirectory()
    local source = debug.getinfo(1, "S").source
    if source:sub(1, 1) == "@" then source = source:sub(2) end
    local directory = source:match("^(.*)[/\\][^/\\]+$") or "."
    return directory:gsub("\\", "/")
end

local TEST_DIR = scriptDirectory()
local REPO_ROOT = TEST_DIR:match("^(.*)/tests$") or "."
local TARGET_SCRIPT = REPO_ROOT .. "/Script_Tools/GameDump.luau"
local OUTPUT_DIR = "/tmp/gamedump-tests"

local index = 1
while index <= #arg do
    if arg[index] == "--output-dir" then
        assert(arg[index + 1], "--output-dir requires a path")
        OUTPUT_DIR = arg[index + 1]
        index = index + 2
    else
        error("unknown argument: " .. tostring(arg[index]))
    end
end

-- Small JSON encoder/decoder; intentionally self-contained and dependency-free.
local function jsonEncode(value)
    local kind = type(value)
    if kind == "nil" then return "null" end
    if kind == "boolean" or kind == "number" then return tostring(value) end
    if kind == "string" then
        return '"' .. value:gsub('[%z\1-\31\\"]', function(char)
            local escapes = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b',
                ['\f'] = '\\f', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
            return escapes[char] or string.format("\\u%04x", char:byte())
        end) .. '"'
    end
    assert(kind == "table", "unsupported JSON value: " .. kind)
    local array, count = true, 0
    for key in pairs(value) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then array = false; break end
        if key > count then count = key end
    end
    if array then
        for i = 1, count do if value[i] == nil then array = false; break end end
    end
    local pieces = {}
    if array then
        for i = 1, count do pieces[i] = jsonEncode(value[i]) end
        return "[" .. table.concat(pieces, ",") .. "]"
    end
    for key, item in pairs(value) do
        pieces[#pieces + 1] = jsonEncode(tostring(key)) .. ":" .. jsonEncode(item)
    end
    table.sort(pieces)
    return "{" .. table.concat(pieces, ",") .. "}"
end

local function jsonDecode(text)
    local position = 1
    local function skipSpace()
        while text:sub(position, position):match("%s") do position = position + 1 end
    end
    local parseValue
    local function parseString()
        assert(text:sub(position, position) == '"', "expected JSON string at " .. position)
        position = position + 1
        local out = {}
        while position <= #text do
            local char = text:sub(position, position)
            position = position + 1
            if char == '"' then return table.concat(out) end
            if char == "\\" then
                local escaped = text:sub(position, position)
                position = position + 1
                local map = { ['"'] = '"', ['\\'] = '\\', ['/'] = '/',
                    b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
                if escaped == "u" then
                    local hex = text:sub(position, position + 3)
                    assert(hex:match("^%x%x%x%x$"), "bad JSON unicode escape")
                    position = position + 4
                    local code = tonumber(hex, 16)
                    if code < 0x80 then out[#out + 1] = string.char(code)
                    elseif code < 0x800 then
                        out[#out + 1] = string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64)
                    else
                        out[#out + 1] = string.char(0xE0 + math.floor(code / 4096),
                            0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
                    end
                else
                    assert(map[escaped], "bad JSON escape: " .. tostring(escaped))
                    out[#out + 1] = map[escaped]
                end
            else
                out[#out + 1] = char
            end
        end
        error("unterminated JSON string")
    end
    parseValue = function()
        skipSpace()
        local char = text:sub(position, position)
        if char == '"' then return parseString() end
        if char == "{" then
            position = position + 1
            local result = {}
            skipSpace()
            if text:sub(position, position) == "}" then position = position + 1; return result end
            while true do
                skipSpace()
                local key = parseString()
                skipSpace()
                assert(text:sub(position, position) == ":", "expected colon")
                position = position + 1
                result[key] = parseValue()
                skipSpace()
                local separator = text:sub(position, position)
                position = position + 1
                if separator == "}" then return result end
                assert(separator == ",", "expected comma in object")
            end
        end
        if char == "[" then
            position = position + 1
            local result = {}
            skipSpace()
            if text:sub(position, position) == "]" then position = position + 1; return result end
            while true do
                result[#result + 1] = parseValue()
                skipSpace()
                local separator = text:sub(position, position)
                position = position + 1
                if separator == "]" then return result end
                assert(separator == ",", "expected comma in array")
            end
        end
        for literal, value in pairs({ ["true"] = true, ["false"] = false, ["null"] = false }) do
            if text:sub(position, position + #literal - 1) == literal then
                position = position + #literal
                return value
            end
        end
        local number = text:sub(position):match("^-?%d+%.?%d*[eE]?[+-]?%d*")
        assert(number and number ~= "", "bad JSON value at " .. position)
        position = position + #number
        return assert(tonumber(number), "bad JSON number")
    end
    local result = parseValue()
    skipSpace()
    assert(position > #text, "trailing JSON data at " .. position)
    return result
end

local function shellQuote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function mkdir(path)
    local ok, reason = os.execute("mkdir -p " .. shellQuote(path))
    assert(ok == true or ok == 0, "mkdir failed: " .. tostring(reason))
end

local function writeDiskFile(path, content)
    local parent = path:match("^(.*)/[^/]+$")
    if parent then mkdir(parent) end
    local file, reason = assert(io.open(path, "wb"), "cannot create " .. path .. ": " .. tostring(reason))
    assert(file:write(content))
    assert(file:close())
end

local function normalize(path)
    return tostring(path):gsub("\\", "/"):gsub("/+$", "")
end

local function makeMock(options)
    options = options or {}
    local files, folders = {}, {}
    local writeFailures = options.writeFailures or {}
    local appendFailures = options.appendFailures or {}
    local guidCounter, clockValue, yieldCount = 0, 0, 0
    local services, serviceList = {}, {}

    local instanceMethods = {}
    local InstanceMeta = {}
    InstanceMeta.__index = function(instance, key)
        local method = instanceMethods[key]
        if method then return method end
        local getter = instance._getters[key]
        if getter ~= nil then
            if type(getter) == "function" then return getter(instance) end
            return getter
        end
        return instance._props[key]
    end
    InstanceMeta.__newindex = function(instance, key, value)
        if key:sub(1, 1) == "_" then rawset(instance, key, value)
        else instance._props[key] = value end
    end

    local function newInstance(name, className, props, children, getters)
        local instance = setmetatable({
            _props = props or {}, _getters = getters or {}, _children = {},
            Name = name, ClassName = className or "Folder", Parent = nil,
            _attributes = {}, _tags = {},
        }, InstanceMeta)
        for _, child in ipairs(children or {}) do
            instance:AddChild(child)
        end
        return instance
    end
    function instanceMethods:AddChild(child)
        child.Parent = self
        self._children[#self._children + 1] = child
        return child
    end
    function instanceMethods:GetChildren()
        local copy = {}
        for i, child in ipairs(self._children) do copy[i] = child end
        return copy
    end
    function instanceMethods:GetAttributes()
        if self._attributeError then error("mock attribute getter failure") end
        return self._attributes
    end
    function instanceMethods:IsA(className)
        if className == "Instance" then return true end
        if className == "LuaSourceContainer" then
            return self.ClassName == "Script" or self.ClassName == "LocalScript"
                or self.ClassName == "ModuleScript"
        end
        if className == "ValueBase" then return self.ClassName:match("Value$") ~= nil end
        return self.ClassName == className
    end

    local gameMock = { PlaceId = options.placeId or 424242, JobId = "mock-job" }
    function gameMock:GetService(name)
        if services[name] then return services[name] end
        local service = newInstance(name, name)
        services[name] = service
        serviceList[#serviceList + 1] = service
        if name == "HttpService" then
            function service:GenerateGUID(_wrap)
                guidCounter = guidCounter + 1
                return string.format("mock-guid-%06d", guidCounter)
            end
            function service:JSONEncode(value) return jsonEncode(value) end
        end
        return service
    end
    function gameMock:GetChildren()
        local copy = {}
        for i, service in ipairs(serviceList) do copy[i] = service end
        return copy
    end
    local serviceNames = {
        "Workspace", "Players", "Lighting", "ReplicatedStorage", "ReplicatedFirst",
        "ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer",
        "SoundService", "Teams", "Chat", "TextChatService", "CollectionService", "HttpService",
        "RunService", "UserInputService", "TweenService", "Debris", "PhysicsService", "GuiService",
    }
    for _, serviceName in ipairs(serviceNames) do gameMock:GetService(serviceName) end
    local collection = services.CollectionService
    function collection:GetTags(instance) return instance._tags end

    local function hasParentFolder(path)
        local normalized = normalize(path)
        local parent = normalized:match("^(.*)/[^/]+$")
        return parent == nil or folders[parent] == true
    end
    local function writeFile(path, data)
        path = normalize(path)
        local injectedFailure = type(writeFailures) == "function" and writeFailures(path) or false
        if type(writeFailures) == "table" then injectedFailure = writeFailures[path] end
        if injectedFailure then error("injected write failure: " .. path) end
        assert(hasParentFolder(path), "parent directory missing for " .. path)
        files[path] = tostring(data)
    end
    local function appendFile(path, data)
        path = normalize(path)
        local injectedFailure = type(appendFailures) == "function" and appendFailures(path) or false
        if type(appendFailures) == "table" then injectedFailure = appendFailures[path] end
        if injectedFailure then error("injected append failure: " .. path) end
        assert(hasParentFolder(path), "parent directory missing for " .. path)
        files[path] = (files[path] or "") .. tostring(data)
    end
    local function makeFolder(path)
        path = normalize(path)
        if folders[path] then return end
        local parent = path:match("^(.*)/[^/]+$")
        assert(parent == nil or folders[parent], "parent directory missing for " .. path)
        folders[path] = true
    end

    local env = {
        game = gameMock,
        Players = services.Players,
        CollectionService = collection,
        math = math,
        string = string,
        table = table,
        tonumber = tonumber,
        tostring = tostring,
        type = type,
        pairs = pairs,
        ipairs = ipairs,
        next = next,
        select = select,
        pcall = pcall,
        xpcall = xpcall,
        assert = assert,
        error = error,
        print = function() end,
        warn = function() end,
        utf8 = utf8,
        typeof = function(value)
            if type(value) == "table" and getmetatable(value) == InstanceMeta then return "Instance" end
            if type(value) == "table" and rawget(value, "__type") then return rawget(value, "__type") end
            return type(value)
        end,
        writefile = writeFile,
        appendfile = appendFile,
        makefolder = makeFolder,
        isfolder = function(path) return folders[normalize(path)] == true end,
        isfile = function(path) return files[normalize(path)] ~= nil end,
        getgenv = function() return env end,
        task = { wait = function(seconds)
            yieldCount = yieldCount + 1
            clockValue = clockValue + math.max(tonumber(seconds) or 0, 0.001)
            return 0.001
        end },
        os = {
            clock = function()
                clockValue = clockValue + 0.00005
                return clockValue
            end,
            date = function(format, timestamp)
                if format == "!*t" then
                    return { year = 2026, month = 12, day = 10, hour = 0, min = 47, sec = 46, wday = 5, yday = 344, isdst = false }
                end
                format = format or "!%c"
                if format:sub(1, 1) ~= "!" then format = "!" .. format end
                return os.date(format, timestamp or 1796863666)
            end,
        },
    }
    env._G = env

    local state = {
        env = env, files = files, folders = folders, services = services,
        yieldCount = function() return yieldCount end,
        serviceCount = function() return #serviceList end,
        makeInstance = newInstance,
        addServiceChild = function(serviceName, child)
            gameMock:GetService(serviceName):AddChild(child)
        end,
        setConfig = function(config) env.GAMEDUMP_CONFIG = config end,
    }

    if options.propertiesMode == "array" then
        env.getproperties = function(instance)
            if options.propertyProvider then return options.propertyProvider(instance) end
            return { "Name", "Anchored", "CanCollide", "AfterFault", "customMarker" }
        end
    elseif options.propertiesMode == "dictionary" then
        env.getproperties = function(instance)
            if options.propertyProvider then return options.propertyProvider(instance) end
            return { Name = true, Anchored = false, customMarker = "value" }
        end
    end
    if options.decompile then
        env.decompile = function(instance)
            if instance._props.mockSource then return instance._props.mockSource end
            return nil
        end
    end
    if options.bytecode then
        env.getscriptbytecode = function(instance)
            if instance._props.mockBytecode then return instance._props.mockBytecode end
            return nil
        end
    end
    state.writeFailures = writeFailures
    return state
end

local function runTarget(mock)
    local chunk
    if _VERSION == "Lua 5.1" then
        chunk = assert(loadfile(TARGET_SCRIPT))
        setfenv(chunk, mock.env)
    else
        chunk = assert(loadfile(TARGET_SCRIPT, "t", mock.env))
    end
    local ok, err = pcall(chunk)
    assert(ok, "GameDump crashed under mock: " .. tostring(err))
    return mock
end

local function filesUnder(mock, prefix)
    local result = {}
    for path, content in pairs(mock.files) do
        if path:sub(1, #prefix) == prefix then result[path] = content end
    end
    return result
end

local function findRunRoots(mock)
    local roots = {}
    for path in pairs(mock.files) do
        local runRoot = path:match("^(GameDump/[^/]+/[^/]+)/")
        if runRoot then roots[runRoot] = true end
    end
    local result = {}
    for path in pairs(roots) do result[#result + 1] = path end
    table.sort(result)
    return result
end

local function readJson(mock, path)
    local content = assert(mock.files[path], "expected output file: " .. path)
    return jsonDecode(content)
end

local function jsonLines(text)
    local results = {}
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line:match("%S") then results[#results + 1] = jsonDecode(line) end
    end
    return results
end

local function verifyCoreTree(runRoot, mock, expectCount)
    local map = readJson(mock, runRoot .. "/scene/map.json")
    assert(map.schemaVersion == 2, "map schemaVersion must be 2")
    assert(type(map.nodes) == "table" and type(map.dict) == "table", "map must preserve nodes/dict")
    assert(#map.nodes == expectCount, "expected " .. expectCount .. " nodes, got " .. #map.nodes)
    for index, node in ipairs(map.nodes) do
        assert(node.id == index, "node id must be one-based preorder index at " .. index)
        assert(type(node.parentId) == "number", "node parentId missing at " .. index)
        if node.d == 0 then assert(node.parentId == 0, "root parentId must be zero") end
        if node.parentId > 0 then assert(node.parentId < node.id, "parentId must precede child") end
    end
    local manifest = readJson(mock, runRoot .. "/manifest.json")
    assert(manifest.schemaVersion == 2, "manifest schemaVersion must be 2")
    assert(manifest.status == "complete" or manifest.status == "partial", "manifest must finish as complete/partial")
    assert(manifest.files and manifest.files.scene == "scene/map.json"
        and manifest.files.tree == "scene/tree.txt" and manifest.files.scripts == "scripts/index.json"
        and manifest.files.errors == "reports/errors.jsonl" and manifest.files.summary == "reports/summary.json",
        "manifest file paths must match the v2 layout")
    assert(runRoot:match("^GameDump/[^/]+/[^/]+$") ~= nil, "run output must be grouped by place and run ID")
    assert(mock.files[runRoot .. "/scene/tree.txt"], "scene/tree.txt missing")
    assert(mock.files[runRoot .. "/README_AI.md"], "README_AI.md missing")
    assert(mock.files[runRoot .. "/reports/errors.jsonl"] ~= nil, "reports/errors.jsonl missing")
    local summary = readJson(mock, runRoot .. "/reports/summary.json")
    assert(type(summary) == "table", "summary JSON invalid")
    local indexValue = readJson(mock, runRoot .. "/scripts/index.json")
    assert(type(indexValue) == "table", "scripts/index.json must be a JSON array")
    return map, summary, indexValue
end

local totalAssertions, failures = 0, {}
local function case(name, fn)
    io.write("[TEST] " .. name .. " ... ")
    local ok, err = pcall(fn)
    if not ok then
        failures[#failures + 1] = { name = name, error = tostring(err) }
        io.write("FAIL\n  " .. tostring(err) .. "\n")
    else
        totalAssertions = totalAssertions + 1
        io.write("ok\n")
    end
end

local function writeScenarioOutput(name, mock)
    local root = OUTPUT_DIR .. "/" .. name
    for virtualPath, content in pairs(mock.files) do
        local relative = virtualPath:gsub("^GameDump/", "")
        writeDiskFile(root .. "/" .. relative, content)
    end
end

case("deep tree, many siblings, errors isolated per property", function()
    local mock = makeMock({
        propertiesMode = "array",
        decompile = true,
        bytecode = true,
        propertyProvider = function()
            return { "Name", "A_Explodes", "Z_AfterFault", "Anchored" }
        end,
    })
    local workspace = mock.services.Workspace
    local branch = mock.makeInstance("DeepRoot", "Folder")
    workspace:AddChild(branch)
    local cursor = branch
    for depth = 1, 80 do
        local child = mock.makeInstance("Depth" .. depth, "Folder")
        cursor:AddChild(child)
        cursor = child
    end
    for sibling = 1, 240 do
        local getters = {}
        if sibling == 1 then
            getters.A_Explodes = function() error("injected property getter failure") end
            getters.Z_AfterFault = "survived"
            getters.Anchored = true
        end
        cursor:AddChild(mock.makeInstance("Sibling" .. sibling, "Part", {}, nil, getters))
    end
    cursor:AddChild(mock.makeInstance("DirectSource", "Script", {
        Source = "return 'direct-source'",
    }))
    cursor:AddChild(mock.makeInstance("SourceModule", "ModuleScript", {
        mockSource = "return 'decompiled-source'",
    }))
    cursor:AddChild(mock.makeInstance("BinaryScript", "LocalScript", {
        mockBytecode = "\0\1\255BYTECODE",
    }))

    mock.setConfig({ chunkSize = 4096, timeBudgetMs = 1, checkpointInterval = 4, nodeLimit = 0, emitBundle = true })
    runTarget(mock)
    local roots = findRunRoots(mock)
    assert(#roots == 1, "expected one run directory")
    local runRoot = roots[1]
    local nodeCount = mock.serviceCount() + 1 + 80 + 240 + 3 -- service roots plus the constructed Workspace descendants
    local map, summary, scriptIndex = verifyCoreTree(runRoot, mock, nodeCount)
    assert(mock.yieldCount() > 0 and summary.timings.yieldCount > 0, "large scan must yield via task.wait")
    assert(#scriptIndex >= 3, "expected direct source, decompiled source, and bytecode rows")
    local hasDirectSource, hasDecompiled, hasBytecode = false, false, false
    for _, item in ipairs(scriptIndex) do
        assert(type(item.nodeId) == "number" and type(item.pathSegments) == "table", "index row lacks nodeId/pathSegments")
        local scriptNode = map.nodes[item.nodeId]
        assert(scriptNode and scriptNode.id == item.nodeId, "index nodeId must point to the matching map node")
        assert(item.pathSegments[#item.pathSegments] == scriptNode.n, "index pathSegments must retain the script name")
        assert(item.status == "source" or item.status == "decompiled" or item.status == "bytecode"
            or item.status == "failed" or item.status == "unavailable", "unexpected script status")
        if item.status == "source" and type(item.file) == "string" and item.file:match("%.luau$") then hasDirectSource = true end
        if item.status == "decompiled" and type(item.file) == "string" and item.file:match("%.luau$") then hasDecompiled = true end
        if item.status == "bytecode" and type(item.file) == "string" and item.file:match("%.luac$") then hasBytecode = true end
        if type(item.file) == "string" then
            assert(not item.file:match("%.lua$"), "v2 source files must use .luau")
        end
    end
    assert(hasDirectSource and hasDecompiled and hasBytecode,
        "expected .luau source, decompiled source, and .luac bytecode outputs")
    for path, content in pairs(filesUnder(mock, runRoot .. "/")) do
        if path:match("/reports/summary%.json$") then
            local summary = jsonDecode(content)
            assert(summary.nodeCount == nodeCount or summary.nodes == nodeCount,
                "summary node count must match map")
        end
        if path:match("/scripts/[^/]+%.luac$") then
            assert(content:find("\0", 1, true), ".luac file must preserve binary bytes")
        end
        if not path:match("%.luac$") then
            assert(not content:find("BYTECODE", 1, true), "binary bytecode must not be included in text artifacts")
        end
    end
    local hasAfterFault = false
    for _, node in ipairs(map.nodes) do
        if node.o then
            local keyId
            for encodedId in pairs(node.o) do
                local id = tonumber(encodedId)
                if id then
                    local name = map.dict.k[id + 1]
                    if name == "Z_AfterFault" and node.o[encodedId] == "survived" then hasAfterFault = true end
                end
            end
        end
    end
    assert(hasAfterFault, "a property after the throwing getter must still serialize")
    local errors = jsonLines(assert(mock.files[runRoot .. "/reports/errors.jsonl"], "errors.jsonl missing"))
    assert(#errors >= 1, "property getter failure must be recorded")
    writeScenarioOutput("deep-tree", mock)
end)

case("getproperties missing uses fallback properties", function()
    local mock = makeMock({ propertiesMode = "missing" })
    mock.services.Workspace:AddChild(mock.makeInstance("FallbackPart", "Part", { Anchored = true }))
    mock.setConfig({ nodeLimit = 0 })
    runTarget(mock)
    local runRoot = assert(findRunRoots(mock)[1], "run root missing")
    local map = readJson(mock, runRoot .. "/scene/map.json")
    local found = false
    for _, node in ipairs(map.nodes) do
        if node.n == "FallbackPart" and node.o then
            for key, value in pairs(node.o) do
                local name = map.dict.k[tonumber(key) + 1]
                if name == "Anchored" and value == true then found = true end
            end
        end
    end
    assert(found, "fallback property list must include readable Anchored")
    writeScenarioOutput("fallback-properties", mock)
end)

case("getproperties name-to-value dictionary is supported", function()
    local mock = makeMock({ propertiesMode = "dictionary" })
    mock.services.Workspace:AddChild(mock.makeInstance("DictionaryPart", "Part", {
        Anchored = false, customMarker = "dictionary-value",
    }))
    mock.setConfig({ nodeLimit = 0 })
    runTarget(mock)
    local runRoot = assert(findRunRoots(mock)[1], "run root missing")
    local map = readJson(mock, runRoot .. "/scene/map.json")
    local foundFalse, foundCustom = false, false
    for _, node in ipairs(map.nodes) do
        if node.n == "DictionaryPart" and node.o then
            for key, value in pairs(node.o) do
                local name = map.dict.k[tonumber(key) + 1]
                if name == "Anchored" and value == false then foundFalse = true end
                if name == "customMarker" and value == "dictionary-value" then foundCustom = true end
            end
        end
    end
    assert(foundFalse and foundCustom, "dictionary keys must be treated as property names")
    writeScenarioOutput("dictionary-properties", mock)
end)

case("same-second repeated runs use unique GUID run directories", function()
    local mock = makeMock({ propertiesMode = "array" })
    mock.services.Workspace:AddChild(mock.makeInstance("RepeatNode", "Folder"))
    mock.setConfig({ nodeLimit = 0 })
    runTarget(mock)
    runTarget(mock)
    local roots = findRunRoots(mock)
    assert(#roots == 2, "same-second runs must not overwrite each other")
    assert(roots[1] ~= roots[2], "run identifiers must differ")
    for _, root in ipairs(roots) do
        assert(mock.files[root .. "/manifest.json"], "each run needs its own manifest")
        assert(mock.files[root .. "/scene/map.json"], "each run needs its own map")
    end
    writeScenarioOutput("same-second-runs", mock)
end)

case("bad write is surfaced and run status is partial", function()
    local mock = makeMock({
        propertiesMode = "array",
        decompile = true,
        writeFailures = function(path) return path:match("/scripts/.*%.luau$") ~= nil end,
    })
    mock.services.Workspace:AddChild(mock.makeInstance("BrokenExport", "ModuleScript", {
        mockSource = "return true",
    }))
    mock.setConfig({ nodeLimit = 0 })
    runTarget(mock)
    local runRoot = assert(findRunRoots(mock)[1], "run root missing")
    local manifest = readJson(mock, runRoot .. "/manifest.json")
    assert(manifest.status == "partial", "write failure must mark manifest partial")
    local errors = jsonLines(assert(mock.files[runRoot .. "/reports/errors.jsonl"], "errors.jsonl missing"))
    assert(#errors >= 1, "write failure must be in errors.jsonl")
    writeScenarioOutput("bad-write", mock)
end)

case("node limit truncates safely and marks partial", function()
    local mock = makeMock({ propertiesMode = "array" })
    local workspace = mock.services.Workspace
    for i = 1, 100 do workspace:AddChild(mock.makeInstance("LimitNode" .. i, "Folder")) end
    mock.setConfig({ nodeLimit = 17, timeBudgetMs = 1, checkpointInterval = 4 })
    runTarget(mock)
    local runRoot = assert(findRunRoots(mock)[1], "run root missing")
    local map = readJson(mock, runRoot .. "/scene/map.json")
    local manifest = readJson(mock, runRoot .. "/manifest.json")
    assert(#map.nodes <= 17, "nodeLimit must cap serialized nodes")
    assert(manifest.status == "partial", "node limit must mark run partial")
    writeScenarioOutput("node-limit", mock)
end)

io.write(string.format("\n%d/%d mock regression scenarios passed.\n", totalAssertions, totalAssertions + #failures))
io.write("Raw outputs: " .. OUTPUT_DIR .. "\n")
local quote = string.char(34)
local pythonCheck = "python3 -c 'import json,pathlib; p=pathlib.Path(" .. string.format("%q", OUTPUT_DIR)
    .. "); fs=list(p.rglob(" .. quote .. "*.json" .. quote .. ")); "
    .. "[json.loads(f.read_text(encoding=" .. quote .. "utf-8" .. quote .. ")) for f in fs]; "
    .. "[json.loads(line) for f in p.rglob(" .. quote .. "*.jsonl" .. quote .. ") "
    .. "for line in f.read_text(encoding=" .. quote .. "utf-8" .. quote .. ").splitlines() if line.strip()]; "
    .. "print(len(fs), " .. quote .. "JSON files valid" .. quote .. ")'"
io.write("Validate JSON with: " .. pythonCheck .. "\n")
if #failures > 0 then
    io.stderr:write("\nFailed scenarios:\n")
    for _, failure in ipairs(failures) do
        io.stderr:write("- " .. failure.name .. ": " .. failure.error .. "\n")
    end
    os.exit(1)
end
