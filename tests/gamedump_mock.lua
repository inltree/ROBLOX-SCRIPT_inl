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
local OUTPUT_DIR = "/tmp/gamedump-delta-tests"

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
        if utf8 then assert(utf8.len(value), "JSON string contains invalid UTF-8") end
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
    local propertyReads, missingPropertyReads, fileEvents = {}, {}, {}
    local printEvents, warnEvents = {}, {}
    local sourceCalls, decompileCalls, bytecodeCalls = 0, 0, 0
    local function captureConsole(events, ...)
        local parts = {}
        for position = 1, select("#", ...) do parts[position] = tostring(select(position, ...)) end
        events[#events + 1] = {time = clockValue, text = table.concat(parts, "\t")}
    end

    local instanceMethods = {}
    local InstanceMeta = {}
    InstanceMeta.__index = function(instance, key)
        local method = instanceMethods[key]
        if method then return method end
        local reads = propertyReads[key] or 0
        propertyReads[key] = reads + 1
        local getter = instance._getters[key]
        if getter ~= nil then
            if type(getter) == "function" then return getter(instance) end
            return getter
        end
        if key == "Source" and options.sourceProvider then
            sourceCalls = sourceCalls + 1
            return options.sourceProvider(instance, sourceCalls)
        end
        local value = instance._props[key]
        if value ~= nil then return value end
        if options.strictUnknownProperties then
            missingPropertyReads[key] = (missingPropertyReads[key] or 0) + 1
            error(tostring(key) .. " is not a valid member of " .. tostring(instance.ClassName), 0)
        end
        return nil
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
        if rawget(self, "_attributeError") then error("mock attribute getter failure") end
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
        fileEvents[#fileEvents + 1] = { operation = "write", path = path, content = tostring(data) }
        local injectedFailure = type(writeFailures) == "function" and writeFailures(path, data, fileEvents) or false
        if type(writeFailures) == "table" then injectedFailure = writeFailures[path] end
        if injectedFailure then error("injected write failure: " .. path) end
        assert(hasParentFolder(path), "parent directory missing for " .. path)
        files[path] = tostring(data)
        if options.onWrite then options.onWrite(path, data, files) end
    end
    local function appendFile(path, data)
        path = normalize(path)
        fileEvents[#fileEvents + 1] = { operation = "append", path = path, content = tostring(data) }
        local injectedFailure = type(appendFailures) == "function" and appendFailures(path, data, fileEvents) or false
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
        print = function(...)
            captureConsole(printEvents, ...)
            if options.printThrows then error("injected print failure", 0) end
        end,
        warn = function(...) captureConsole(warnEvents, ...) end,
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
            if options.onWait then options.onWait() end
            yieldCount = yieldCount + 1
            clockValue = clockValue + math.max(tonumber(seconds) or 0, 0.001)
            return 0.001
        end },
        os = {
            clock = function()
                clockValue = clockValue + (options.clockStep or 0.00005)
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
        propertyReads = propertyReads,
        missingPropertyReads = missingPropertyReads,
        fileEvents = fileEvents,
        printEvents = printEvents, warnEvents = warnEvents,
        advanceClock = function(seconds) clockValue = clockValue + seconds end,
        captureCalls = function()
            return { source = sourceCalls, decompile = decompileCalls, bytecode = bytecodeCalls }
        end,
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
    if options.decompile or options.decompileProvider then
        env.decompile = function(instance)
            decompileCalls = decompileCalls + 1
            if options.decompileProvider then return options.decompileProvider(instance, decompileCalls) end
            if instance._props.mockSource then return instance._props.mockSource end
            return nil
        end
    end
    if options.bytecode or options.bytecodeProvider then
        env.getscriptbytecode = function(instance)
            bytecodeCalls = bytecodeCalls + 1
            if options.bytecodeProvider then return options.bytecodeProvider(instance, bytecodeCalls) end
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

local function consoleMatches(mock, fragment)
    local matches = {}
    for _, event in ipairs(mock.printEvents) do
        assert(event.text:sub(1, 11) == "[GameDump] ", "console message must use the GameDump prefix")
        assert(not event.text:find("[%c]"), "console messages must stay on one line")
        if event.text:find(fragment, 1, true) then matches[#matches + 1] = event end
    end
    return matches
end

local function expectConsole(mock, fragment)
    return assert(consoleMatches(mock, fragment)[1], "missing print output: " .. fragment)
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

local function nodeNamed(map, name)
    for _, node in ipairs(map.nodes) do
        if node.n == name then return node end
    end
    error("node not exported: " .. name)
end

local function propertiesOf(map, node)
    local properties = {}
    for key, value in pairs(node.o) do properties[map.dict.k[tonumber(key) + 1]] = value end
    return properties
end

local function unavailableProperty(summary, className, name)
    local coverage = assert(summary.propertyCoverage[className], "class property coverage missing: " .. className)
    assert(type(coverage.unavailableProperties) == "table", "unavailableProperties array missing")
    for _, entry in ipairs(coverage.unavailableProperties) do
        if entry.name == name then return entry end
    end
end

case("Delta deterministic missing property is read once per class", function()
    local mock = makeMock({
        propertiesMode = "array", strictUnknownProperties = true,
        propertyProvider = function(instance)
            if instance.ClassName == "DeltaPart" then return { "MissingDelta", "Readable" } end
            return { "Name" }
        end,
    })
    for i = 1, 400 do
        mock.services.Workspace:AddChild(mock.makeInstance("DeltaPart" .. i, "DeltaPart", { Readable = i }))
    end
    mock.setConfig({ captureScripts = false, maxErrorRecords = 1000 })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-missing-property", mock)
    local map, summary = verifyCoreTree(root, mock, mock.serviceCount() + 400)
    assert(mock.missingPropertyReads.MissingDelta == 1,
        "deterministic missing getter must throw once, got " .. tostring(mock.missingPropertyReads.MissingDelta))
    assert(summary.skippedPropertyReads == 399, "expected 399 cached property skips")
    local unavailable = assert(unavailableProperty(summary, "DeltaPart", "MissingDelta"), "missing property absent from coverage")
    assert(type(unavailable.reason) == "string" and unavailable.reason:find("is not a valid member", 1, true),
        "unavailable property must retain the deterministic reason")
    local propertyErrors = 0
    for _, entry in ipairs(jsonLines(mock.files[root .. "/reports/errors.jsonl"])) do
        if entry.stage == "property" and entry.property == "MissingDelta" then propertyErrors = propertyErrors + 1 end
    end
    assert(propertyErrors == 1, "missing property must produce one diagnostic per class")
    assert(summary.errorCount == 1, "cached missing property must not inflate total errors")
    assert(propertiesOf(map, nodeNamed(map, "DeltaPart400")).Readable == 400,
        "later readable property must survive the disabled property")
end)

case("Delta transient property error does not disable later instances", function()
    local reads = 0
    local mock = makeMock({
        propertiesMode = "array",
        propertyProvider = function(instance)
            return instance.ClassName == "TransientPart" and { "Transient", "Readable" } or { "Name" }
        end,
    })
    for i = 1, 2 do
        local value = i
        mock.services.Workspace:AddChild(mock.makeInstance("Transient" .. i, "TransientPart", { Readable = i }, nil, {
            Transient = function()
                reads = reads + 1
                if value == 1 then error("temporary permission error; retry next instance", 0) end
                return "recovered"
            end,
        }))
    end
    mock.setConfig({ captureScripts = false })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-transient-property", mock)
    local map, summary = verifyCoreTree(root, mock, mock.serviceCount() + 2)
    assert(reads == 2, "transient property must be retried on the next instance")
    assert(propertiesOf(map, nodeNamed(map, "Transient2")).Transient == "recovered", "later instance must keep recovered value")
    assert(not unavailableProperty(summary, "TransientPart", "Transient"), "transient error must not be cached as unavailable")
    assert(summary.skippedPropertyReads == 0, "transient failure must not increase skippedPropertyReads")
    assert(summary.errorCount == 1, "only the actual transient failure should be reported")
end)

local function placeholderMock(bytecodeAvailable)
    return makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function() error("Source is protected", 0) end,
        decompileProvider = function() return " \t\r\n -- failed to get script bytecode\r\n" end,
        bytecodeProvider = function()
            if bytecodeAvailable then return "\0\255DELTA_BINARY" end
            error("bytecode extraction failed", 0)
        end,
    })
end

case("Delta decompiler comment diagnostic falls back to binary", function()
    local mock = placeholderMock(true)
    mock.services.Workspace:AddChild(mock.makeInstance("PlaceholderBinary", "LocalScript"))
    mock.setConfig({ emitBundle = true })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-placeholder-binary", mock)
    local _, _, indexValue = verifyCoreTree(root, mock, mock.serviceCount() + 1)
    assert(#indexValue == 1 and indexValue[1].status == "bytecode", "diagnostic must fall back to bytecode")
    assert(type(indexValue[1].file) == "string" and indexValue[1].file:match("%.luac$"), "binary fallback must use .luac")
    assert(mock.files[root .. "/" .. indexValue[1].file] == "\0\255DELTA_BINARY", "raw binary content changed")
    assert(mock.captureCalls().bytecode == 1, "placeholder must trigger bytecode provider exactly once")
    for path in pairs(filesUnder(mock, root .. "/scripts/")) do
        assert(not path:match("%.luau$"), "diagnostic must never be written as fake .luau source")
    end
    assert(not (mock.files[root .. "/scripts/bundle.txt"] or ""):find("failed to get script bytecode", 1, true),
        "diagnostic must not enter source bundle")
end)

case("Delta decompiler diagnostic and bytecode failure produce failed index", function()
    local mock = placeholderMock(false)
    mock.services.Workspace:AddChild(mock.makeInstance("PlaceholderFailed", "ModuleScript"))
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-placeholder-failed", mock)
    local _, summary, indexValue = verifyCoreTree(root, mock, mock.serviceCount() + 1)
    assert(#indexValue == 1 and indexValue[1].status == "failed", "both failed capture methods must produce failed")
    -- The tiny decoder maps JSON null to false; also check raw JSON to exclude an omitted field.
    assert(indexValue[1].file == false and mock.files[root .. "/scripts/index.json"]:find('"file":null', 1, true),
        "failed capture must carry explicit file:null")
    assert(summary.failedScripts == 1 and summary.writtenScripts == 0, "failed placeholder must not count as written")
    assert(readJson(mock, root .. "/manifest.json").status == "partial", "failed capture must mark partial")
    for path in pairs(filesUnder(mock, root .. "/scripts/")) do
        assert(not path:match("%.luau$") and not path:match("%.luac$"), "failed capture must not create a script file")
    end
end)

case("Delta diagnostic phrase inside real source and raw comments remain valid", function()
    local actualSource = '-- failed to get script bytecode\r\nreturn "valid source"'
    local rawComment = " \t-- failed to get script bytecode\r\n"
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function(instance)
            if instance.Name == "RawComment" then return rawComment end
            error("Source is protected", 0)
        end,
        decompileProvider = function() return actualSource end,
        bytecodeProvider = function() error("unexpected binary fallback", 0) end,
    })
    mock.services.Workspace:AddChild(mock.makeInstance("RealDecompiled", "ModuleScript"))
    mock.services.Workspace:AddChild(mock.makeInstance("RawComment", "LocalScript"))
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-valid-source-phrase", mock)
    local _, _, indexValue = verifyCoreTree(root, mock, mock.serviceCount() + 2)
    local indexed = {}
    for _, item in ipairs(indexValue) do indexed[item.pathSegments[#item.pathSegments]] = item end
    assert(indexed.RealDecompiled.status == "decompiled", "real source containing diagnostic phrase was rejected")
    assert(mock.files[root .. "/" .. indexed.RealDecompiled.file] == actualSource, "valid decompiled source changed")
    assert(indexed.RawComment.status == "source", "raw Source comments must not be subjected to decompiler diagnostic rejection")
    assert(mock.files[root .. "/" .. indexed.RawComment.file] == rawComment, "raw Source comment changed")
    assert(mock.captureCalls().bytecode == 0, "valid source must not attempt binary fallback")
end)

case("Delta empty ClassName maps to UnknownInstance and preserves descendants", function()
    local mock = makeMock({ propertiesMode = "array", propertyProvider = function() return { "Name" } end })
    local child = mock.makeInstance("VisibleChild", "Folder")
    mock.services.Workspace:AddChild(mock.makeInstance("InternalNode", "", {}, { child }))
    mock.setConfig({ captureScripts = false })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-empty-class", mock)
    local map = verifyCoreTree(root, mock, mock.serviceCount() + 2)
    local internal, descendant = nodeNamed(map, "InternalNode"), nodeNamed(map, "VisibleChild")
    assert(map.dict.c[internal.c + 1] == "UnknownInstance", "empty class must use UnknownInstance")
    assert(descendant.parentId == internal.id, "unknown internal node must preserve its child's parent relationship")
    local found = false
    for _, entry in ipairs(jsonLines(mock.files[root .. "/reports/errors.jsonl"])) do
        if entry.stage == "node_metadata" and entry.nodeId == internal.id then found = true end
    end
    assert(found, "unknown internal class must emit node_metadata error")
    assert(readJson(mock, root .. "/manifest.json").status == "partial", "unknown metadata must mark partial")
end)

case("Delta fatal append marks failed and clears guard for a fresh retry", function()
    local injectFailure = true
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        appendFailures = function(path)
            return injectFailure and path:match("/scene/map%.json$") ~= nil
        end,
    })
    mock.services.Workspace:AddChild(mock.makeInstance("RetryChild", "Folder"))
    mock.setConfig({ captureScripts = false, chunkSize = 4096 })
    runTarget(mock)
    local firstRoot = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-fatal-append-first", mock)
    local firstManifest = readJson(mock, firstRoot .. "/manifest.json")
    assert(firstManifest.status == "failed", "fatal map append must persist status failed")
    assert(type(firstManifest.failure) == "string" and firstManifest.failure:find("injected append failure", 1, true),
        "failed manifest must retain original append error")
    assert(not mock.env.__GAMEDUMP_RUNNING, "fatal error must clear execution guard")
    injectFailure = false
    runTarget(mock)
    writeScenarioOutput("delta-fatal-append-retry", mock)
    local roots = findRunRoots(mock)
    assert(#roots == 2, "fresh execution after fatal append must create a new run")
    local retryRoot = roots[1] == firstRoot and roots[2] or roots[1]
    verifyCoreTree(retryRoot, mock, mock.serviceCount() + 1)
    assert(readJson(mock, retryRoot .. "/manifest.json").status == "complete", "fresh retry must complete")
    assert(readJson(mock, firstRoot .. "/manifest.json").status == "failed", "retry must preserve failed run record")
    assert(not mock.env.__GAMEDUMP_RUNNING, "successful retry must also clear guard")
end)

case("Delta running manifests publish phase counters and timestamps during work", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        decompileProvider = function() return "return true" end,
    })
    for i = 1, 320 do mock.services.Workspace:AddChild(mock.makeInstance("Progress" .. i, "Folder")) end
    for i = 1, 6 do mock.services.Workspace:AddChild(mock.makeInstance("ProgressScript" .. i, "ModuleScript")) end
    mock.setConfig({ progressInterval = 25, timeBudgetMs = 1, checkpointInterval = 4 })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    writeScenarioOutput("delta-manifest-progress", mock)
    local snapshots, seenNodes, seenScripts, previousNodes, previousScripts = 0, false, false, 0, 0
    for _, event in ipairs(mock.fileEvents) do
        if event.operation == "write" and event.path == root .. "/manifest.json" then
            local snapshot = jsonDecode(event.content)
            if snapshot.status == "running" then
                local progress = assert(snapshot.progress, "running manifest must include progress")
                assert(type(progress.phase) == "string" and #progress.phase > 0, "progress phase missing")
                assert(type(progress.nodes) == "number" and type(progress.scripts) == "number", "progress counters missing")
                assert(type(progress.updatedAt or snapshot.updatedAt) == "string", "progress updatedAt missing")
                assert(progress.nodes >= previousNodes and progress.scripts >= previousScripts, "running counters must be monotonic")
                previousNodes, previousScripts = progress.nodes, progress.scripts
                seenNodes = seenNodes or progress.nodes > 0
                seenScripts = seenScripts or progress.scripts > 0
                snapshots = snapshots + 1
            end
        end
    end
    assert(snapshots >= 3 and seenNodes and seenScripts, "must persist intermediate scan and script progress before completion")
    verifyCoreTree(root, mock, mock.serviceCount() + 326)
end)

case("print lifecycle reports mixed script outcomes and intermediate counts", function()
    local mock
    mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        clockStep = 0,
        sourceProvider = function(instance)
            mock.advanceClock(2.1)
            if instance.Name == "Direct" or instance.Name == "WriteFails" then return "return true" end
            error("Source is protected", 0)
        end,
        decompileProvider = function(instance)
            if instance.Name == "Decompiled" then return "return 42" end
            return "-- failed to decompile"
        end,
        bytecodeProvider = function(instance)
            if instance.Name == "Binary" then return "\0BINARY" end
            error("bytecode unavailable", 0)
        end,
        writeFailures = function(path) return path:find("_WriteFails.luau", 1, true) ~= nil end,
    })
    for _, name in ipairs({"Direct", "Decompiled", "Binary", "CaptureFails", "WriteFails"}) do
        mock.services.Workspace:AddChild(mock.makeInstance(name, "ModuleScript"))
    end
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local _, summary = verifyCoreTree(root, mock, mock.serviceCount() + 5)
    assert(readJson(mock, root .. "/manifest.json").toolVersion == "2.0.3", "manifest version must match startup")
    expectConsole(mock, "启动 | GameDump v2.0.3")
    expectConsole(mock, "配置 | 时间预算")
    expectConsole(mock, "采集 | 属性=")
    expectConsole(mock, "接口 | 属性列表=")
    expectConsole(mock, "输出目录 | " .. root)
    expectConsole(mock, "扫描结束 | 节点 " .. summary.nodeCount .. " | 脚本 5")
    local intermediate = false
    for _, event in ipairs(consoleMatches(mock, "脚本导出 | 已处理 ")) do
        local processed, total, written, failed, unavailable = event.text:match(
            "已处理 (%d+)/(%d+) | 成功 (%d+) | 失败 (%d+) | 不可获取 (%d+)")
        assert(processed and tonumber(total) == 5, "script progress must include all outcome counters")
        assert(tonumber(processed) == tonumber(written) + tonumber(failed) + tonumber(unavailable),
            "attempts and fallback must not be counted as extra processed scripts")
        if tonumber(processed) > 0 and tonumber(processed) < 5 then intermediate = true end
    end
    assert(intermediate, "long script work must print intermediate completed counts")
    assert(summary.writtenScripts == 3 and summary.failedScripts == 2 and summary.bytecodeScripts == 1)
    expectConsole(mock, "已处理 5/5 | 成功 3 | 失败 2 | 不可获取 0")
    expectConsole(mock, "结束 | 部分完成 (partial)")
    expectConsole(mock, "源码 2 | 字节码 1 | 失败 2 | 不可获取 0")
    expectConsole(mock, "错误汇总 | 总计 2")
    expectConsole(mock, "script_capture=1, script_write=1")
    expectConsole(mock, "保存位置 | " .. root)
    assert(#consoleMatches(mock, "[GameDump] 结束 | ") == 1 and #mock.warnEvents == 0, "use print and exactly one terminal status")
    writeScenarioOutput("print-mixed-outcomes", mock)
end)

case("print scan heartbeat covers slow work below node threshold", function()
    local mock
    mock = makeMock({
        clockStep = 0, propertiesMode = "array",
        propertyProvider = function(instance)
            return instance.ClassName == "SlowPart" and { "Slow" } or { "Name" }
        end,
    })
    for i = 1, 4 do
        mock.services.Workspace:AddChild(mock.makeInstance("Slow" .. i, "SlowPart", {}, nil, {
            Slow = function() mock.advanceClock(1.05); return true end,
        }))
    end
    mock.setConfig({ captureScripts = false, progressInterval = 0, consoleIntervalSeconds = 2 })
    runTarget(mock)
    local messages = consoleMatches(mock, "扫描中 | ")
    assert(#messages == 3, "expect scan start and two timed heartbeats, including with node trigger disabled")
    for i = 2, #messages do
        assert(messages[i].time - messages[i - 1].time >= 2, "scan printed before the configured time interval")
    end
    local root = assert(findRunRoots(mock)[1])
    local summary = readJson(mock, root .. "/reports/summary.json")
    local middleCount = tonumber(messages[2].text:match("节点 (%d+)"))
    assert(middleCount > 0 and middleCount < summary.nodeCount, "heartbeat must occur while scan is unfinished")
    expectConsole(mock, "配置已关闭脚本采集")
    expectConsole(mock, "结束 | 完整完成 (complete)")
end)

case("print frequent node triggers stay limited to once per second", function()
    local mock = makeMock({
        clockStep = 0, propertiesMode = "array", propertyProvider = function() return { "Name" } end,
    })
    for i = 1, 400 do mock.services.Workspace:AddChild(mock.makeInstance("Fast" .. i, "Folder")) end
    mock.setConfig({ captureScripts = false, progressInterval = 1 })
    runTarget(mock)
    assert(#consoleMatches(mock, "扫描中 | ") == 1, "fast scans must not print per node")
    assert(#mock.printEvents < 25, "fast scans must have bounded lifecycle output")
end)

case("print error samples are bounded independently of disk record limit", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function(instance)
            return instance.ClassName == "FaultyPart" and { "Throw" } or { "Name" }
        end,
    })
    for i = 1, 30 do
        mock.services.Workspace:AddChild(mock.makeInstance("Faulty" .. i, "FaultyPart", {}, nil, {
            Throw = function() error("temporary\npermission\t" .. string.rep("x", 500), 0) end,
        }))
    end
    mock.setConfig({ captureScripts = false, maxErrorRecords = 0 })
    runTarget(mock)
    assert(#consoleMatches(mock, "错误样例 | ") == 3, "console must show only three samples")
    assert(#consoleMatches(mock, "后续错误已合并") == 1, "print suppression notice once")
    expectConsole(mock, "错误汇总 | 总计 30 | 已记录 0 | 未逐条保存 30 | property=30")
    for _, event in ipairs(consoleMatches(mock, "错误样例 | ")) do
        assert(#event.text < 400, "long errors must be abbreviated")
    end
    expectConsole(mock, "结束 | 部分完成 (partial)")
end)

case("print terminal failure includes stage counters reason and elapsed time", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        appendFailures = function(path) return path:match("/scene/map%.json$") ~= nil end,
    })
    mock.setConfig({ captureScripts = false })
    runTarget(mock)
    local terminal = expectConsole(mock, "结束 | 失败 (failed)").text
    assert(terminal:find("阶段 scanning", 1, true) and terminal:find("总耗时", 1, true)
        and terminal:find("injected append failure", 1, true), "failure must retain stage, elapsed time and original reason")
    assert(#consoleMatches(mock, "[GameDump] 结束 | ") == 1, "failure must not announce successful completion")
    expectConsole(mock, "导出未完成")
    assert(not mock.env.__GAMEDUMP_RUNNING, "logging must not leave the run guard set")
end)

case("print reports unavailable scripts and node truncation distinctly", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function() error("protected", 0) end,
    })
    mock.services.Workspace:AddChild(mock.makeInstance("Unavailable", "ModuleScript"))
    runTarget(mock)
    expectConsole(mock, "已处理 1/1 | 成功 0 | 失败 0 | 不可获取 1")
    expectConsole(mock, "结束 | 部分完成 (partial)")
    local limited = makeMock({propertiesMode = "array"})
    limited.setConfig({nodeLimit = 1, captureScripts = false})
    runTarget(limited)
    expectConsole(limited, "截断=true")
    expectConsole(limited, "结束 | 部分完成 (partial)")
end)

case("print explains missing capabilities duplicate runs and initialization failures", function()
    local missing = makeMock()
    missing.env.appendfile = nil
    runTarget(missing)
    expectConsole(missing, "未启动 | GameDump v2.0.3")
    assert(#missing.warnEvents == 0 and #findRunRoots(missing) == 0)
    local duplicate = makeMock()
    duplicate.env.__GAMEDUMP_RUNNING = true
    runTarget(duplicate)
    expectConsole(duplicate, "未启动 | 已有导出进行中")
    assert(#findRunRoots(duplicate) == 0 and duplicate.env.__GAMEDUMP_RUNNING)
    local broken = makeMock()
    broken.env.game.GetService = function() error("injected service error", 0) end
    runTarget(broken)
    expectConsole(broken, "结束 | 失败 (failed) | 阶段 initializing")
    expectConsole(broken, "原因 injected service error")
    expectConsole(broken, "未创建运行目录")
    assert(not broken.env.__GAMEDUMP_RUNNING)
end)

case("throwing print cannot interrupt export or leave run guard set", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end, printThrows = true,
    })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    verifyCoreTree(root, mock, mock.serviceCount())
    assert(readJson(mock, root .. "/manifest.json").status == "complete")
    assert(not mock.env.__GAMEDUMP_RUNNING)
end)

case("script diagnostics survive a saturated property error log", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function(instance)
            return instance.ClassName == "FaultyPart" and { "Throw" } or { "Name" }
        end,
        sourceProvider = function(instance)
            if instance.Name == "WriteFails" then return "return true" end
            error("Source is protected", 0)
        end,
        decompileProvider = function() return "-- failed to get script bytecode" end,
        bytecodeProvider = function() error("bytecode extraction failed", 0) end,
        writeFailures = function(path) return path:find("_WriteFails.luau", 1, true) ~= nil end,
    })
    for i = 1, 1010 do
        mock.services.Workspace:AddChild(mock.makeInstance("Faulty" .. i, "FaultyPart", {}, nil, {
            Throw = function() error("transient property failure", 0) end,
        }))
    end
    for i = 1, 5 do mock.services.Workspace:AddChild(mock.makeInstance("CaptureFails" .. i, "ModuleScript")) end
    mock.services.Workspace:AddChild(mock.makeInstance("WriteFails", "LocalScript"))
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local _, summary, items = verifyCoreTree(root, mock, mock.serviceCount() + 1016)
    local records = jsonLines(mock.files[root .. "/reports/errors.jsonl"])
    assert(#records == 1000 and summary.errorRecords == 1000 and summary.suppressedErrors == 16)
    for _, record in ipairs(records) do assert(record.stage == "property") end
    assert(summary.errorCount == 1016 and summary.failedScripts == 6)
    assert(#summary.errorSamples.property == 3 and #summary.errorSamples.script_capture == 3
        and #summary.errorSamples.script_write == 1, "each stage needs independent bounded samples")
    for _, item in ipairs(items) do
        assert(item.status == "failed" and item.file == false and item.bytes == 0)
        assert(type(item.error) == "table", "failed index must retain diagnosis beyond JSONL limit")
        if item.error.stage == "script_capture" then
            for _, reason in ipairs({"source: Source is protected", "decompile:", "bytecode: bytecode extraction failed"}) do
                assert(item.error.message:find(reason, 1, true), "capture lost method reason: " .. reason)
            end
        else
            assert(item.error.stage == "script_write" and item.error.message:find("injected write failure", 1, true))
        end
    end
    writeScenarioOutput("diagnostics-saturated", mock)
end)

case("zero JSONL limit retains unavailable script reasons and stage samples", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function() error("protected " .. string.rep("x", 5000), 0) end,
    })
    for i = 1, 6 do mock.services.Workspace:AddChild(mock.makeInstance("Unavailable" .. i, "Script")) end
    mock.setConfig({ maxErrorRecords = 0 })
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local _, summary, items = verifyCoreTree(root, mock, mock.serviceCount() + 6)
    assert(mock.files[root .. "/reports/errors.jsonl"] == "" and summary.errorRecords == 0)
    assert(summary.errorCount == 6 and summary.suppressedErrors == 6 and summary.unavailableScripts == 6)
    assert(#summary.errorSamples.script_capture == 3)
    for _, item in ipairs(items) do
        assert(item.status == "unavailable" and item.file == false and item.error.stage == "script_capture")
        assert(item.error.message:find("source: protected", 1, true) and #item.error.message <= 2048)
    end
    writeScenarioOutput("diagnostics-zero-limit", mock)
end)

case("empty raw source and recovered bytecode do not acquire failure metadata", function()
    local mock = makeMock({
        propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function(instance)
            if instance.Name == "EmptySource" then return "" end
            error("Source protected", 0)
        end,
        bytecodeProvider = function() return "\0RECOVERED" end,
    })
    mock.services.Workspace:AddChild(mock.makeInstance("EmptySource", "ModuleScript"))
    mock.services.Workspace:AddChild(mock.makeInstance("Recovered", "LocalScript"))
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local _, summary, items = verifyCoreTree(root, mock, mock.serviceCount() + 2)
    assert(items[1].status == "source" and items[1].bytes == 0 and items[2].status == "bytecode")
    assert(not items[1].error and not items[2].error and summary.errorCount == 0)
    writeScenarioOutput("diagnostics-recovered", mock)
end)

case("tree connectors preserve nested sibling structure and escaped names", function()
    local mock = makeMock({propertiesMode = "array", propertyProvider = function() return { "Name" } end})
    mock.services.Workspace:AddChild(mock.makeInstance("Branch", "Folder", {}, {
        mock.makeInstance("Leaf\nquoted\"", "Part"), mock.makeInstance("LastLeaf", "Part"),
    }))
    mock.services.Workspace:AddChild(mock.makeInstance("Tail", "Folder", {}, {mock.makeInstance("OnlyLeaf", "Part")}))
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local map = verifyCoreTree(root, mock, mock.serviceCount() + 5)
    local tree = mock.files[root .. "/scene/tree.txt"]
    local function line(prefix, name)
        local node = nodeNamed(map, name)
        return prefix .. node.id .. " [" .. map.dict.c[node.c + 1] .. "] " .. jsonEncode(name) .. "\n"
    end
    assert(tree:sub(1, #"┏ GameDump") == "┏ GameDump")
    assert(tree:find(line("┗━ ", "Workspace"), 1, true), "last service needs an end connector")
    assert(tree:find(line("   ┣━ ", "Branch"), 1, true))
    assert(tree:find(line("   ┃  ┣━ ", "Leaf\nquoted\""), 1, true))
    assert(tree:find(line("   ┃  ┗━ ", "LastLeaf"), 1, true))
    assert(tree:find(line("   ┗━ ", "Tail"), 1, true))
    assert(tree:find(line("      ┗━ ", "OnlyLeaf"), 1, true))
    local lines = 0
    for _ in tree:gmatch("\n") do lines = lines + 1 end
    assert(lines == #map.nodes + 1, "embedded newlines must not split a tree row")
    writeScenarioOutput("tree-connectors", mock)
end)

case("tree indent cap preserves every deep node with a continuation marker", function()
    for _, cap in ipairs({0, 2}) do
        local mock = makeMock({propertiesMode = "array", propertyProvider = function() return { "Name" } end})
        local cursor = mock.services.Workspace
        for depth = 1, 100 do
            cursor = cursor:AddChild(mock.makeInstance("Deep" .. depth, "Folder"))
        end
        mock.setConfig({treeMaxIndent = cap, captureScripts = false})
        runTarget(mock)
        local root = assert(findRunRoots(mock)[1])
        local map = verifyCoreTree(root, mock, mock.serviceCount() + 100)
        local tree = mock.files[root .. "/scene/tree.txt"]
        assert(tree:find("... ┗━ " .. nodeNamed(map, "Deep100").id, 1, true))
        local lines = 0
        for row in tree:gmatch("([^\n]+)\n") do
            lines = lines + 1
            assert(#row < 180, "depth cap must bound visual indentation")
        end
        assert(lines == #map.nodes + 1)
    end
end)

case("fast file calls batch within budget while slow native calls still yield", function()
    local mock
    mock = makeMock({
        clockStep = 0, propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function() mock.advanceClock(0.0005); return "return true" end,
        onWrite = function(path)
            if path:match("%.luau$") then mock.advanceClock(0.0005) end
        end,
    })
    for i = 1, 120 do mock.services.Workspace:AddChild(mock.makeInstance("Fast" .. i, "LocalScript")) end
    mock.setConfig({timeBudgetMs = 4})
    runTarget(mock)
    local root = assert(findRunRoots(mock)[1])
    local _, summary = verifyCoreTree(root, mock, mock.serviceCount() + 120)
    assert(summary.writtenScripts == 120 and summary.timings.yieldCount >= 20
        and summary.timings.yieldCount <= 35, "fast calls must share slices without a frame wait per file")
    writeScenarioOutput("budget-batched-files", mock)
    local slow, nativePending
    slow = makeMock({
        clockStep = 0, propertiesMode = "array", propertyProvider = function() return { "Name" } end,
        sourceProvider = function() error("protected", 0) end,
        decompileProvider = function()
            slow.advanceClock(0.050)
            nativePending = true
            return "return true"
        end,
        onWait = function() nativePending = false end,
        onWrite = function(path)
            if path:match("%.luau$") then
                assert(not nativePending, "must yield after slow decompile before writing the script")
            end
        end,
    })
    for i = 1, 4 do slow.services.Workspace:AddChild(slow.makeInstance("SlowNative" .. i, "ModuleScript")) end
    runTarget(slow)
    local slowRoot = assert(findRunRoots(slow)[1])
    local _, slowSummary = verifyCoreTree(slowRoot, slow, slow.serviceCount() + 4)
    assert(slowSummary.writtenScripts == 4 and slowSummary.failedScripts == 0,
        "every slow capture must yield before its successful write")
    assert(slowSummary.timings.yieldCount == 4 and slowSummary.timings.maxSliceMs >= 49.9,
        "over-budget native calls must yield immediately after returning")
end)

case("long Chinese diagnostics preserve UTF-8 in index summary coverage and failure manifest", function()
    for _, limit in ipairs({0, 1000}) do
        local mock = makeMock({
            propertiesMode = "array", propertyProvider = function(instance)
                return instance.ClassName == "ChinesePart" and { "Missing" } or { "Name" }
            end,
            sourceProvider = function() error(string.rep("中", 171), 0) end,
            decompileProvider = function() error(string.rep("文", 100), 0) end,
            bytecodeProvider = function() error(string.rep("字", 100), 0) end,
        })
        mock.services.Workspace:AddChild(mock.makeInstance("中文属性", "ChinesePart", {}, nil, {
            Missing = function() error("Missing is not a valid member of " .. string.rep("属", 500), 0) end,
        }))
        mock.services.Workspace:AddChild(mock.makeInstance("中文脚本", "ModuleScript"))
        mock.setConfig({ maxErrorRecords = limit })
        runTarget(mock)
        local root = assert(findRunRoots(mock)[1])
        local _, summary, items = verifyCoreTree(root, mock, mock.serviceCount() + 2)
        assert(summary.failedScripts == 1 and summary.errorCount == 2)
        assert(items[1].error.message:find("source: " .. string.rep("中", 170) .. "; decompile:", 1, true),
            "512-byte limit must preserve 170 complete Chinese characters")
        assert(#summary.errorSamples.property[1].message <= 1024)
        assert(#unavailableProperty(summary, "ChinesePart", "Missing").reason <= 512)
        assert(readJson(mock, root .. "/manifest.json").status == "partial")
        writeScenarioOutput("utf8-diagnostics-" .. limit, mock)
    end
    local fatal = makeMock()
    fatal.env.game.GetChildren = function() error(string.rep("错", 800), 0) end
    runTarget(fatal)
    local root = assert(findRunRoots(fatal)[1])
    local manifest = readJson(fatal, root .. "/manifest.json")
    assert(manifest.status == "failed" and type(manifest.failure) == "string" and #manifest.failure <= 2048)
    writeScenarioOutput("utf8-fatal", fatal)
end)

io.write(string.format("\n%d/%d mock regression scenarios passed.\n", totalAssertions, totalAssertions + #failures))
io.write("Raw outputs: " .. OUTPUT_DIR .. "\n")
local quote = string.char(34)
local pythonCheck = "python3 -c 'import json,pathlib; p=pathlib.Path(" .. string.format("%q", OUTPUT_DIR)
    .. "); manifests=list(p.rglob(" .. quote .. "manifest.json" .. quote .. ")); "
    .. "failed={f.parent for f in manifests if json.loads(f.read_text(encoding=" .. quote .. "utf-8" .. quote .. "))[" .. quote .. "status" .. quote .. "]==" .. quote .. "failed" .. quote .. "}; "
    .. "fs=[f for f in p.rglob(" .. quote .. "*.json" .. quote .. ") if f.name==" .. quote .. "manifest.json" .. quote .. " or not any(r in f.parents for r in failed)]; "
    .. "[json.loads(f.read_text(encoding=" .. quote .. "utf-8" .. quote .. ")) for f in fs]; "
    .. "[json.loads(line) for f in p.rglob(" .. quote .. "*.jsonl" .. quote .. ") "
    .. "for line in f.read_text(encoding=" .. quote .. "utf-8" .. quote .. ").splitlines() if line.strip()]; "
    .. "print(len(fs), " .. quote .. "JSON files valid; failed-run partial artifacts skipped" .. quote .. ")'"
io.write("Validate JSON with: " .. pythonCheck .. "\n")
if #failures > 0 then
    io.stderr:write("\nFailed scenarios:\n")
    for _, failure in ipairs(failures) do
        io.stderr:write("- " .. failure.name .. ": " .. failure.error .. "\n")
    end
    os.exit(1)
end
