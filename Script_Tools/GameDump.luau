--!nocheck
-- GameDump v2：协作式分时采集；每次运行独立目录；从 README_AI.md 开始阅读导出物。
-- 配置：getgenv().GAMEDUMP_CONFIG = { timeBudgetMs = 4, captureScripts = true }
-- 执行器的原生 GetChildren / 文件 / 反编译调用不能抢占；预算限制两次让出之间的 Lua 工作。
local VERSION = "2.0.3"
local function log(text) pcall(print, "[GameDump] " .. text) end
local function shortText(value, limit)
    local text = tostring(value)
    if #text <= limit then return text end
    -- 截断 UTF-8 文本时回退到字符边界，避免 JSONEncode 接到半个中文字符。
    while limit > 0 do
        local nextByte = text:byte(limit + 1)
        if nextByte < 128 or nextByte >= 192 then break end
        limit = limit - 1
    end
    return text:sub(1, limit)
end
local function consoleText(value, limit)
    return shortText((tostring(value):gsub("[%c]", " ")), limit or 180)
end
local environment = (type(getgenv) == "function" and getgenv()) or _G
if environment.__GAMEDUMP_RUNNING then
    log("未启动 | 已有导出进行中，请等待完成")
    return
end

local CONFIG = {
    outputDir = "GameDump",
    timeBudgetMs = 4,
    checkpointInterval = 32,
    chunkSize = 64 * 1024,
    stringCacheLimit = 4096,
    stringCacheBytes = 512 * 1024,
    nodeLimit = 0,
    progressInterval = 5000,
    consoleIntervalSeconds = 2,
    captureAttributes = true,
    captureTags = true,
    captureScripts = true,
    decompileScripts = true,
    captureBytecode = true,
    emitPaths = false,
    emitBundle = false,
    maxErrorRecords = 1000,
    treeMaxIndent = 40,
    excludedServices = {
        CoreGui = true, CorePackages = true,
        RobloxReplicatedStorage = true, PluginGuiService = true,
    },
}
local overrides = environment.GAMEDUMP_CONFIG
if type(overrides) == "table" then
    for key, value in pairs(overrides) do
        if CONFIG[key] ~= nil and type(value) == type(CONFIG[key]) then
            CONFIG[key] = value
        end
    end
end
-- 所有外部配置先规范化，避免零预算、NaN 或负数破坏循环与缓冲区。
local function bounded(name, minimum, maximum)
    local value = CONFIG[name]
    if value ~= value or value == math.huge or value == -math.huge then value = minimum end
    CONFIG[name] = math.floor(math.max(minimum, math.min(maximum, value)))
end
bounded("timeBudgetMs", 1, 16)
bounded("checkpointInterval", 1, 256)
bounded("chunkSize", 4096, 262144)
bounded("stringCacheLimit", 0, 16384)
bounded("stringCacheBytes", 0, 4194304)
bounded("nodeLimit", 0, 1000000000)
bounded("progressInterval", 0, 1000000000)
bounded("consoleIntervalSeconds", 1, 60)
bounded("maxErrorRecords", 0, 10000)
bounded("treeMaxIndent", 0, 100)

local capabilities = {
    properties = getproperties or get_properties or get_prop_names,
    bytecode = getscriptbytecode, decompile = decompile,
    writeFile = writefile, appendFile = appendfile, makeFolder = makefolder,
    isFolder = isfolder, isFile = isfile,
}
for key, value in pairs(capabilities) do
    if type(value) ~= "function" then capabilities[key] = nil end
end
local waitForFrame = task and task.wait
if type(waitForFrame) ~= "function" or not capabilities.writeFile
    or not capabilities.appendFile or not capabilities.makeFolder then
    log("未启动 | GameDump v" .. VERSION .. " | 需要 task.wait、writefile、appendfile 和 makefolder")
    return
end

local startedAt = os.clock()
local sliceStart, operations, yieldCount, maxSliceSeconds = startedAt, 0, 0, 0
-- force 仅强制检查预算；文件调用很快时无需每次都额外等待一帧。
local function checkpoint(force)
    operations = operations + 1
    if not force and operations < CONFIG.checkpointInterval then return end
    operations = 0
    local elapsed = os.clock() - sliceStart
    if elapsed >= CONFIG.timeBudgetMs / 1000 then
        maxSliceSeconds = math.max(maxSliceSeconds, elapsed)
        waitForFrame()
        yieldCount = yieldCount + 1
        sliceStart = os.clock()
    end
end

local HttpService, CollectionService
local function json(value) return HttpService:JSONEncode(value) end
local function callFile(fn, path, content)
    local ok, result = pcall(fn, path, content)
    if not ok or result == false then
        error("文件操作失败：" .. path .. " | " .. tostring(result), 0)
    end
    checkpoint(true)
end

-- 场景采用流式 JSON；小型清单采用 Roblox JSONEncode。
local ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local stringCache, cacheEntries, cacheBytes = {}, 0, 0
local function encodeString(text)
    local cached = stringCache[text]
    if cached then return cached end
    local encoded = '"' .. text:gsub('[%c"\\]', function(char)
        return ESCAPES[char] or string.format("\\u%04x", char:byte())
    end) .. '"'
    if #text <= 256 and cacheEntries < CONFIG.stringCacheLimit
        and cacheBytes + #text + #encoded <= CONFIG.stringCacheBytes then
        stringCache[text] = encoded
        cacheEntries = cacheEntries + 1
        cacheBytes = cacheBytes + #text + #encoded
    end
    return encoded
end
local function encodeNumber(value)
    if value ~= value or value == math.huge or value == -math.huge then return "null" end
    return tostring(value)
end
local function encodeNumbers(values)
    for index, value in ipairs(values) do values[index] = encodeNumber(value) end
    return "[" .. table.concat(values, ",") .. "]"
end
local function encodeVector(value) return encodeNumbers({value.X, value.Y, value.Z}) end
local function encodeColor(value) return encodeNumbers({value.R, value.G, value.B}) end
local function pathSegmentsOf(instance)
    local segments, seen = {}, {}
    while instance and instance ~= game and not seen[instance] do
        seen[instance] = true
        segments[#segments + 1] = instance.Name
        instance = instance.Parent
        checkpoint()
    end
    for index = 1, math.floor(#segments / 2) do
        local other = #segments - index + 1
        segments[index], segments[other] = segments[other], segments[index]
    end
    return segments
end
local function encodeValue(value)
    local kind = typeof(value)
    if kind == "nil" then return "null" end
    if kind == "number" then return encodeNumber(value) end
    if kind == "string" then return encodeString(value) end
    if kind == "boolean" then return tostring(value) end
    if kind == "Vector3" then return encodeVector(value) end
    if kind == "Vector2" then return encodeNumbers({value.X, value.Y}) end
    if kind == "Color3" then return encodeColor(value) end
    if kind == "CFrame" then return encodeNumbers({value:GetComponents()}) end
    if kind == "BrickColor" then return encodeString(value.Name) end
    if kind == "EnumItem" then return encodeString(tostring(value)) end
    if kind == "Instance" then
        return '{"$type":"Instance","pathSegments":' .. json(pathSegmentsOf(value)) .. '}'
    end
    if kind == "UDim2" then return encodeNumbers({value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset}) end
    if kind == "UDim" then return encodeNumbers({value.Scale, value.Offset}) end
    if kind == "Rect" then return encodeNumbers({value.Min.X, value.Min.Y, value.Max.X, value.Max.Y}) end
    if kind == "NumberRange" then return encodeNumbers({value.Min, value.Max}) end
    if kind == "Ray" then return "[" .. encodeVector(value.Origin) .. "," .. encodeVector(value.Direction) .. "]" end
    if kind == "PhysicalProperties" then
        return encodeNumbers({value.Density, value.Friction, value.Elasticity, value.FrictionWeight, value.ElasticityWeight})
    end
    if kind == "Font" or kind == "FontFace" then
        return "[" .. encodeString(value.Family) .. "," .. encodeString(value.Weight.Name)
            .. "," .. encodeString(value.Style.Name) .. "]"
    end
    if kind == "NumberSequence" or kind == "ColorSequence" then
        local points = {}
        for index, point in ipairs(value.Keypoints) do
            if kind == "NumberSequence" then
                points[index] = encodeNumbers({point.Time, point.Value, point.Envelope})
            else
                points[index] = "[" .. encodeNumber(point.Time) .. "," .. encodeColor(point.Value) .. "]"
            end
            checkpoint()
        end
        return "[" .. table.concat(points, ",") .. "]"
    end
    return '{"$type":' .. encodeString(kind) .. ',"text":' .. encodeString(tostring(value)) .. '}'
end

local FALLBACK_PROPERTIES = {
    "Archivable", "Anchored", "CanCollide", "CanTouch", "CanQuery", "CastShadow",
    "Massless", "Reflectance", "Transparency", "Size", "Position", "Orientation",
    "CFrame", "Color", "Material", "Shape", "CollisionGroup", "AnchorPoint",
    "BackgroundColor3", "BackgroundTransparency", "BorderColor3", "BorderSizePixel",
    "ZIndex", "Visible", "Rotation", "ClipsDescendants", "LayoutOrder", "AutomaticSize",
    "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "TileSize",
    "Text", "TextSize", "TextColor3", "FontFace", "TextScaled", "TextWrapped",
    "TextXAlignment", "TextYAlignment", "RichText", "TextTransparency",
    "TextStrokeTransparency", "LineHeight", "MeshId", "TextureID", "MeshType", "Scale",
    "Offset", "Texture", "Color3", "SoundId", "Volume", "Looped", "PlaybackSpeed",
    "SoundGroup", "Brightness", "Range", "Enabled", "Shadows", "Angle", "Face",
    "FieldOfView", "CameraType", "Value", "MaxValue", "MinValue", "Disabled",
    "RequiresHandle", "ToolTip",
}
local propertyCache, classPool, classLookup, keyPool, keyLookup = {}, {}, {}, {}, {}
local function intern(pool, lookup, name)
    local id = lookup[name]
    if id ~= nil then return id end
    id = #pool
    pool[id + 1], lookup[name] = name, id
    return id
end

local outputDir, manifest, errorWriter, summary
local liveStats = {phase = "initializing", nodes = 0, scripts = 0, totalScripts = 0,
    written = 0, failed = 0, unavailable = 0}
local skippedPropertyReads = 0
local lastProgressAt = 0
local function updateProgress(phase, nodes, scripts, force, currentNodeId)
    liveStats.phase, liveStats.nodes, liveStats.scripts = phase, nodes, scripts
    local now = os.clock()
    if not force and now - lastProgressAt < 2 then return end
    manifest.progress = {phase = phase, nodes = nodes, scripts = scripts,
        currentNodeId = currentNodeId, updatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ")}
    callFile(capabilities.writeFile, outputDir .. "/manifest.json", json(manifest))
    lastProgressAt = os.clock()
end
local errorCount, errorRecords, suppressedErrors = 0, 0, 0
local errorKinds, errorSamples, writers = {}, {}, {}
local lastConsoleProgressAt = 0
local function printProgress(kind, force, nodeTrigger, detail)
    local now = os.clock()
    -- 节点数量触发也至少间隔 1 秒；时间触发使不足 5000 节点的慢场景仍有反馈。
    local interval = nodeTrigger and 1 or CONFIG.consoleIntervalSeconds
    if not force and now - lastConsoleProgressAt < interval then return end
    lastConsoleProgressAt = now
    if kind == "scan" then
        log("扫描中 | 节点 " .. liveStats.nodes .. " | 已发现脚本 " .. liveStats.totalScripts
            .. " | 错误 " .. errorCount .. " | 耗时 " .. string.format("%.2fs", now - startedAt))
    else
        log("脚本导出 | 已处理 " .. liveStats.scripts .. "/" .. liveStats.totalScripts
            .. " | 成功 " .. liveStats.written .. " | 失败 " .. liveStats.failed
            .. " | 不可获取 " .. liveStats.unavailable .. " | 错误 " .. errorCount
            .. " | 耗时 " .. string.format("%.2fs", now - startedAt)
            .. (detail and (" | " .. detail) or ""))
    end
end
local function printErrorSummary()
    local kinds = {}
    for kind in pairs(errorKinds) do kinds[#kinds + 1] = kind end
    table.sort(kinds)
    for index, kind in ipairs(kinds) do kinds[index] = kind .. "=" .. errorKinds[kind] end
    log("错误汇总 | 总计 " .. errorCount .. " | 已记录 " .. errorRecords .. " | 未逐条保存 " .. suppressedErrors
        .. (#kinds > 0 and (" | " .. table.concat(kinds, ", ")) or ""))
end
local function newWriter(relativePath)
    local writer = {path = outputDir .. "/" .. relativePath, relativePath = relativePath, chunks = {}, size = 0, bytes = 0}
    callFile(capabilities.writeFile, writer.path, "")
    function writer:flush()
        if self.size == 0 then return end
        -- 写成功后再清空缓冲；失败立即停止，不能继续伪造完整 JSON。
        callFile(capabilities.appendFile, self.path, table.concat(self.chunks))
        self.bytes = self.bytes + self.size
        self.chunks, self.size = {}, 0
    end
    function writer:append(text)
        self.chunks[#self.chunks + 1] = text
        self.size = self.size + #text
        if self.size >= CONFIG.chunkSize then self:flush() end
    end
    writers[#writers + 1] = writer
    return writer
end
local function recordError(stage, nodeId, message, property)
    errorCount = errorCount + 1
    errorKinds[stage] = (errorKinds[stage] or 0) + 1
    local messageText = shortText(message, 1024)
    -- 每类保留三个样例，独立于 JSONL 上限；扫描错误不能挤掉后续脚本失败诊断。
    local samples = errorSamples[stage]
    if not samples then samples = {}; errorSamples[stage] = samples end
    local record
    if #samples < 3 or errorRecords < CONFIG.maxErrorRecords then
        record = {stage = stage, nodeId = nodeId, message = messageText, property = property}
        if #samples < 3 then samples[#samples + 1] = record end
    end
    -- 控制台最多展示前三条样例；总数与分类始终在结束时汇总，独立于磁盘记录上限。
    if errorCount <= 3 then
        log("错误样例 | " .. stage .. " | 节点 " .. tostring(nodeId)
            .. (property and (" | 属性 " .. consoleText(property, 80)) or "")
            .. " | " .. consoleText(message))
    elseif errorCount == 4 then
        log("后续错误已合并，结束时打印分类汇总；详情见 reports/errors.jsonl")
    end
    if errorRecords >= CONFIG.maxErrorRecords then
        suppressedErrors = suppressedErrors + 1
        return
    end
    errorWriter:append(json(record) .. "\n")
    errorRecords = errorRecords + 1
end
local function isMissingProperty(message, name)
    -- 只缓存明确的成员不存在；权限/瞬时读取错误不能据此屏蔽整个类。
    local text = tostring(message)
    return text:find(name .. " is not a valid member of ", 1, true) ~= nil
end
local function propertyNamesOf(instance, className, nodeId)
    if propertyCache[className] and className ~= "UnknownInstance" then return propertyCache[className] end
    local names, seen, mode = {}, {}, "fallback"
    if capabilities.properties then
        local ok, reported = pcall(capabilities.properties, instance)
        if ok and type(reported) == "table" then
            for key, value in pairs(reported) do
                -- 同时兼容 {"Name", ...} 和 {Name = 值, ...}；值为字符串也不能当作属性名。
                local name = type(key) == "string" and key or (type(value) == "string" and value or nil)
                if name and name ~= "Name" and name ~= "ClassName" and name ~= "Parent"
                    and name ~= "Source" and not seen[name] then
                    seen[name], names[#names + 1] = true, name
                end
                checkpoint()
            end
            if next(reported) ~= nil then mode = "reported" end
        else
            recordError("property_discovery", nodeId, reported)
        end
    end
    if mode == "fallback" then
        -- 基础表按类探测一次，避免对每个 Part 重复触发几十次不存在属性异常。
        names = {}
        for _, name in ipairs(FALLBACK_PROPERTIES) do
            local ok = pcall(function() return instance[name] end)
            if ok then names[#names + 1] = name end
            checkpoint()
        end
    end
    table.sort(names)
    local entries = {}
    for index, name in ipairs(names) do
        entries[index] = {name = name, key = encodeString(tostring(intern(keyPool, keyLookup, name)))}
    end
    local cached = {entries = entries, mode = mode}
    propertyCache[className] = cached
    return cached
end

local function makeDirectory(path, mustCreate)
    if capabilities.isFolder then
        local ok, exists = pcall(capabilities.isFolder, path)
        if not ok then error("目录检查失败：" .. path .. " | " .. tostring(exists), 0) end
        if exists then return false end
    end
    local ok, result = pcall(capabilities.makeFolder, path)
    if not ok or result == false then
        -- 没有 isfolder 时，父目录可能已经存在且 makefolder 会把“已存在”报成错误；
        -- 已知父目录允许继续，真正的新运行目录必须创建成功，避免写入旧结果。
        if mustCreate then error("目录创建失败：" .. path .. " | " .. tostring(result), 0) end
        if capabilities.isFolder then error("目录创建失败：" .. path .. " | " .. tostring(result), 0) end
        return false
    end
    checkpoint(true)
    return true
end
local function prepareDirectory()
    local root = CONFIG.outputDir:gsub("\\", "/"):gsub("/+$", "")
    if root == "" or root:sub(1, 1) == "/" or root:find(":", 1, true) then
        error("outputDir 必须是执行器工作区内的相对目录", 0)
    end
    local current = ""
    for segment in root:gmatch("[^/]+") do
        if segment == "." or segment == ".." then error("outputDir 不允许 . 或 ..", 0) end
        current = current == "" and segment or current .. "/" .. segment
        makeDirectory(current)
    end
    root = current .. "/" .. tostring(game.PlaceId)
    makeDirectory(root)
    environment.__GAMEDUMP_SEQUENCE = (tonumber(environment.__GAMEDUMP_SEQUENCE) or 0) + 1
    local ok, guid = pcall(function() return HttpService:GenerateGUID(false) end)
    if not ok or type(guid) ~= "string" or guid == "" then
        -- 无 GUID 时依赖目录检查保证跨会话不覆盖；不能验证唯一性就停止。
        if not capabilities.isFolder then error("没有 GUID 或 isfolder，无法保证运行目录唯一", 0) end
        guid = tostring(environment.__GAMEDUMP_SEQUENCE) .. "_" .. tostring(math.floor(os.clock() * 1000000))
    end
    local base = os.date("!%Y%m%dT%H%M%SZ") .. "_" .. guid:gsub("[^%w_-]", "")
    local candidate, suffix = root .. "/" .. base, 0
    if capabilities.isFolder then
        while true do
            local checked, exists = pcall(capabilities.isFolder, candidate)
            if not checked then error("运行目录检查失败：" .. tostring(exists), 0) end
            if not exists then break end
            suffix = suffix + 1
            candidate = root .. "/" .. base .. "_" .. suffix
            checkpoint()
        end
    end
    outputDir = candidate
    makeDirectory(outputDir, true)
    makeDirectory(outputDir .. "/scene", true)
    makeDirectory(outputDir .. "/scripts", true)
    makeDirectory(outputDir .. "/reports", true)
end

local AI_DOCUMENT = [==[# GameDump v2 阅读入口

先读取 manifest.json，确认 schemaVersion=2 和 status，再读取 reports/summary.json。
status=complete 表示已完成所选采集范围且无已记录错误；partial 表示截断或采集/脚本错误；
running / failed 表示尚未完成或致命失败，不能把残留 JSON 当作完整数据。
complete 不代表服务器全部内容：仅包含客户端当时可见且未排除的实例。流式加载、运行中增删、
权限和执行器能力都会影响覆盖；这是一段时间内的遍历结果，不是原子快照。

## 目录与读取顺序
每次运行写入一个独立目录：`GameDump/<placeId>/<UTC时间戳>_<GUID>/`，
例如 `GameDump/123456/20261210T004746Z_a1b2c3/`。时间戳便于按时间排序，GUID 防止同秒运行互相覆盖；
目录创建或唯一性检查失败时应停止，不可改写旧运行结果。输出树：
```text
<运行目录>/
├── README_AI.md
├── manifest.json
├── scene/
│   ├── map.json
│   └── tree.txt
├── scripts/
│   ├── index.json
│   ├── node_00000001_ModuleScript_example.luau
│   └── bundle.txt (可选，仅源码文本)
└── reports/
    ├── summary.json
    └── errors.jsonl
```

## 文件与读取顺序
1. `manifest.json`：格式版本、运行 ID、状态、文件相对路径、实际配置和能力。
2. `reports/summary.json`：节点/脚本计数、截断、属性覆盖、错误数、计时和让出次数。
3. `scene/map.json`：机器解析的主数据；`scene/tree.txt` 用 ┏、┣━、┗━、┃ 显示结构，
   深层缩进有上限，超过上限用 ... 标记；原始名称保持 JSON 转义，一节点一行。
4. `scripts/index.json`：JSON 数组，每项含脚本节点、原始名称分段、状态与相对文件路径。
5. `reports/errors.jsonl`：每行一个 JSON 错误，含 stage/nodeId/property/message；超过上限的数量
   在 `summary.suppressedErrors` 中。2.0.3 的 `summary.errorSamples` 另外按 stage 各保留最多三条
   样例，不受 maxErrorRecords 限制（设为 0 时也保留）；样例与 JSONL 可重叠，不是额外错误数。
   脚本失败完整原因还保存在索引的 error 中，不能只凭 JSONL 为空判断没有错误。
6. `scripts/*.luau` 是文本源码；`*.luac` 是原始二进制字节码，不可按 UTF-8 阅读或直接当源码执行。
   可选 `scripts/bundle.txt` 只含文本，索引仍是权威来源；零脚本时索引为 `[]`。

## scene/map.json（v2，不能按 v1 解码）
顶层：schemaVersion、placeId、jobId、nodes、dict、truncated。
节点按深度优先前序输出：
- id：本次运行从 1 开始的唯一整数；parentId：父节点 ID，服务根为 0。
- d：深度，服务根为 0；c：类名字典的零基 ID；n：原始名称。
- o：属性对象，键为十进制字符串 ID，查 dict.k 的零基下标。
- pathSegments：仅 emitPaths=true 时输出的原始名称数组。
- dict.c / dict.k：类名与属性名字典。属性名 @ 前缀表示属性，#tags 表示标签。
  不要把 n 中的点号、斜杠或换行当作路径分隔符；同名兄弟用 id 区分。
  通过 parentId 还原父子关系；不再重复输出 v1 的 k 子对象名称列表。

值：数字/字符串/布尔保持原值，NaN/Infinity 变为 null。
Vector2=[x,y]，Vector3=[x,y,z]，Color3=[r,g,b]（0..1 浮点，不是 v1 的 0..255）。
CFrame=[x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22]，保留旋转。
UDim=[scale,offset]，UDim2=[xScale,xOffset,yScale,yOffset]；BrickColor 为名称；
EnumItem 为完整枚举字符串；Rect=[minX,minY,maxX,maxY]；NumberRange=[min,max]；
NumberSequence=[[time,value,envelope],...]；ColorSequence=[[time,[r,g,b]],...]；
PhysicalProperties=[density,friction,elasticity,frictionWeight,elasticityWeight]；
Font=[family,weight,style]；Ray=[[originX,originY,originZ],[dirX,dirY,dirZ]]。
Instance={"$type":"Instance","pathSegments":[...]}，仅是路径提示，可能在范围外或有同名歧义；
不能仅凭路径断言引用到了哪个节点。未知类型={"$type":"类型","text":"文本"}，不是可逆数据。
Name/ClassName 在 n/c 中，Parent 在 parentId 中，Source 单独导出，不重复作为属性读取。
getproperties 返回的属性也可能不可读；reported 表示使用执行器报告的列表，不保证全属性。
fallback 表示仅已知基础属性表；失败字段省略并记录错误，不能把省略理解为值不存在。
2.0.1：明确“不是有效成员”的字段按类记录一次，并在该类后续实例跳过；
summary.propertyCoverage[类名].unavailableProperties 列出名称与原因，skippedPropertyReads
记录省掉的读取次数。权限错误、瞬时错误和编码错误不据此屏蔽后续实例。
readablePropertyCount 表示未因成员不存在而禁用的候选数量，不保证每个实例都可读。
空 ClassName 用 UnknownInstance 保留，记录 node_metadata；不能据此断言原类名。

## 脚本索引
nodeId 精确关联 map.nodes；pathSegments 保存原始名称，file 是相对运行根目录的路径或 null。
status=source / decompiled / bytecode / failed / unavailable。
文件名为 node_<8位ID>_<类名>_<最长48字符安全名>.luau 或 .luac；ID 防止清洗后重名。
sourceMethod 表示来源，bytes 为实际写入的字节数。索引失败项不伪造空源码。
2.0.1 会拒绝反编译接口返回的短纯注释失败诊断（如 -- failed to get script bytecode），
然后尝试字节码；失败时 file=null、status=failed，错误消息在 errors.jsonl。
2.0.3 的 failed / unavailable 项还包含 error={stage,message}，独立于日志条数上限：
script_capture 保留 Source、反编译和字节码尝试的失败原因；script_write 保留写文件失败原因。
每条原因有长度上限，截断时保留完整 UTF-8 字符；成功项不附 error，失败项仍不生成伪源码。
这不意味着服务端 Script 或受保护 CoreScript 的内容一定能从客户端获取。

## Python 解码示例
```python
import json
from pathlib import Path
root = Path("本次运行目录")
m = json.loads((root / "manifest.json").read_text(encoding="utf-8"))
assert m["schemaVersion"] == 2 and m["status"] in ("complete", "partial")
data = json.loads((root / "scene/map.json").read_text(encoding="utf-8"))
assert data["schemaVersion"] == 2
nodes = {n["id"]: n for n in data["nodes"]}
for n in data["nodes"]:
    parent = nodes.get(n["parentId"])
    props = {data["dict"]["k"][int(k)]: v for k, v in n["o"].items()}
    print(n["id"], n["parentId"], n["n"], data["dict"]["c"][n["c"]], props)
```

## 控制台（2.0.2）
运行信息统一用 print 输出，前缀为 [GameDump]。启动显示版本、地图、配置、接口和保存目录；
扫描与脚本导出默认每 2 秒显示计数、错误和耗时，阶段切换与结束固定输出。
consoleIntervalSeconds 可设为 1..60；progressInterval 保留节点数触发，最多每秒额外输出一次，
设为 0 仅关闭节点数触发，时间进度和阶段汇总仍保留。脚本进度显示已处理/总数，
成功包括源码与字节码，失败和不可获取分别计数；反编译失败后字节码成功只算一次成功。
控制台仅展示前三条采集错误样例，结束给出分类总数；磁盘逐条记录仍受 maxErrorRecords 限制，
summary.errorSamples 和脚本索引 error 独立保留诊断。
若出现致命失败，控制台打印失败阶段、已处理数量、耗时、原因与残留目录。
日志只在脚本重新获得执行权后更新；原生调用阻塞时不能保证每 2 秒有输出。

## 性能与复现
2.0.1 的 manifest.progress 含 phase、nodes、scripts、currentNodeId、updatedAt，
扫描中约每 2 秒发布一次，并在开始反编译/字节码调用前记录节点。scripts 是已处理脚本数。
执行器被强制停止或游戏退出时，脚本无法补写 finished 状态；running 只是最后一次写入状态，
结合更新时间与当前游戏进程判断，不要直接当作完成。流式场景 JSON 在闭合前不能解析。
默认每 32 个检查点判断一次 4ms 预算。2.0.3 在文件调用后和脚本处理间立即检查预算，
达到预算才让出执行权；快速调用共享同一时间片，避免每次文件操作都额外等待一帧。
原生 GetChildren、字符串编码、文件写入、反编译和字节码调用无法中途抢占；
summary 的 maxSliceMs 包含这些调用，只是观测值，不是保证的帧耗时上限。
若执行器反编译卡住，设置 decompileScripts=false；可再设置 captureScripts=false 仅导场景。
用同一地图/设备/执行器和相同采集范围比较总耗时、节点数、错误和响应；不同可见场景不能
仅凭节点数或耗时判断性能回退。完整导出与 nodeLimit 截断不可混为一谈。
]==]

-- Delta 某些版本把失败诊断作为成功返回值；只识别短的纯注释诊断，
-- 不能把源码里的 error/failed 字符串或普通注释误当反编译失败。
local function decompileDiagnostic(text)
    if type(text) ~= "string" then return "未返回文本" end
    if text:match("^%s*$") then return "返回空文本" end
    if #text > 2048 then return nil end
    local commentOnly = true
    local diagnostic = false
    for line in text:gmatch("[^\r\n]+") do
        if not line:match("^%s*$") then
            local comment = line:match("^%s*%-%-%s*(.-)%s*$")
            if not comment then commentOnly = false; break end
            local lower = comment:lower()
            if lower:find("failed to get script bytecode", 1, true)
                or lower:find("failed to decompile", 1, true)
                or lower:find("decompilation failed", 1, true) then diagnostic = true end
        end
    end
    return commentOnly and diagnostic and shortText(text, 256) or nil
end

local function run()
    log("启动 | GameDump v" .. VERSION .. " | 地图 " .. tostring(game.PlaceId))
    log("配置 | 时间预算 " .. CONFIG.timeBudgetMs .. "ms | 检查间隔 " .. CONFIG.checkpointInterval
        .. " | 节点上限 " .. (CONFIG.nodeLimit == 0 and "无限制" or tostring(CONFIG.nodeLimit))
        .. " | 控制台间隔 " .. CONFIG.consoleIntervalSeconds .. "s")
    log("采集 | 属性=" .. tostring(CONFIG.captureAttributes) .. " | 标签=" .. tostring(CONFIG.captureTags)
        .. " | 脚本=" .. tostring(CONFIG.captureScripts) .. " | 反编译=" .. tostring(CONFIG.decompileScripts)
        .. " | 字节码=" .. tostring(CONFIG.captureBytecode))
    log("接口 | 属性列表=" .. tostring(capabilities.properties ~= nil)
        .. " | 反编译=" .. tostring(capabilities.decompile ~= nil)
        .. " | 字节码=" .. tostring(capabilities.bytecode ~= nil))
    HttpService = game:GetService("HttpService")
    CollectionService = game:GetService("CollectionService")
    prepareDirectory()
    environment.GAMEDUMP_LAST_OUTPUT = outputDir
    log("输出目录 | " .. consoleText(outputDir, 512))
    manifest = {
        schemaVersion = 2, tool = "GameDump", toolVersion = VERSION, status = "running",
        progress = {phase = "initializing", nodes = 0, scripts = 0,
            updatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ")},
        runId = outputDir:match("([^/]+)$"), startedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        placeId = game.PlaceId, jobId = tostring(game.JobId),
        files = {scene = "scene/map.json", tree = "scene/tree.txt", scripts = "scripts/index.json",
            summary = "reports/summary.json", errors = "reports/errors.jsonl", guide = "README_AI.md"},
        config = CONFIG,
        capabilities = {properties = capabilities.properties ~= nil, decompile = capabilities.decompile ~= nil,
            bytecode = capabilities.bytecode ~= nil, isfolder = capabilities.isFolder ~= nil},
    }
    callFile(capabilities.writeFile, outputDir .. "/manifest.json", json(manifest))
    callFile(capabilities.writeFile, outputDir .. "/README_AI.md", AI_DOCUMENT)
    errorWriter = newWriter("reports/errors.jsonl")
    local mapWriter, treeWriter, indexWriter = newWriter("scene/map.json"), newWriter("scene/tree.txt"), newWriter("scripts/index.json")
    local bundleWriter
    if CONFIG.emitBundle and CONFIG.captureScripts then
        bundleWriter = newWriter("scripts/bundle.txt")
        manifest.files.bundle = "scripts/bundle.txt"
    end
    mapWriter:append('{"schemaVersion":2,"placeId":' .. encodeNumber(game.PlaceId)
        .. ',"jobId":' .. encodeString(tostring(game.JobId)) .. ',"nodes":[')
    treeWriter:append("┏ GameDump v2 | nodeId [ClassName] name (JSON-escaped)\n")
    indexWriter:append("[")
    local nodeCount, maxDepth, truncated, firstNode = 0, 0, false, true
    local sourceContainers, histogram, path = {}, {}, {}
    local treeIndents = {[0] = ""}
    local rootOk, roots = pcall(function() return game:GetChildren() end)
    if not rootOk then error("无法枚举服务：" .. tostring(roots), 0) end
    local services = {}
    for _, service in ipairs(roots) do
        local ok, name = pcall(function() return service.Name end)
        if ok and not CONFIG.excludedServices[name] then services[#services + 1] = {instance = service, name = name} end
        if not ok then recordError("service", 0, name) end
        checkpoint()
    end
    table.sort(services, function(a, b) return a.name < b.name end)
    local scanStartedAt = os.clock()
    updateProgress("scanning", 0, 0, true)
    printProgress("scan", true)
    for serviceIndex, service in ipairs(services) do
        if truncated then break end
        -- 栈保存祖先的子数组与游标，不给每个待处理兄弟分配 frame 和完整路径。
        local stack = {{children = {service.instance}, next = 1, parentId = 0, depth = 0}}
        while #stack > 0 do
            local frame = stack[#stack]
            local instance = frame.children[frame.next]
            if not instance then
                stack[#stack] = nil
                path[frame.depth + 1] = nil
            else
                frame.next = frame.next + 1
                if CONFIG.nodeLimit > 0 and nodeCount >= CONFIG.nodeLimit then
                    truncated = true
                    break
                end
                local ok, name, className, isScript = pcall(function()
                    return instance.Name, instance.ClassName, instance:IsA("LuaSourceContainer")
                end)
                if not ok then
                    recordError("node", frame.parentId, name)
                else
                    local nodeId = nodeCount + 1
                    if type(className) ~= "string" or className == "" then
                        recordError("node_metadata", nodeId, "执行器未提供 ClassName，保留节点与子树为 UnknownInstance")
                        className = "UnknownInstance"
                    end
                    path[frame.depth + 1] = name
                    local childOk, children = pcall(function() return instance:GetChildren() end)
                    if not childOk then recordError("children", nodeId, children); children = {} end
                    local cached = propertyNamesOf(instance, className, nodeId)
                    local properties = {}
                    for _, entry in ipairs(cached.entries) do
                        if entry.disabled then
                            skippedPropertyReads = skippedPropertyReads + 1
                        else
                            -- 先区分读取与编码错误，避免编码期间的异常误屏蔽属性。
                            local readOk, value = pcall(function() return instance[entry.name] end)
                            if readOk then
                                if value ~= nil then
                                    local encodedOk, encoded = pcall(encodeValue, value)
                                    if encodedOk then properties[#properties + 1] = entry.key .. ":" .. encoded
                                    else recordError("property_encode", nodeId, encoded, entry.name) end
                                end
                            else
                                recordError("property", nodeId, value, entry.name)
                                if isMissingProperty(value, entry.name) then
                                    entry.disabled, entry.reason = true, shortText(value, 512)
                                end
                            end
                        end
                        checkpoint()
                    end
                    if CONFIG.captureAttributes then
                        local attrOk, attrs = pcall(function() return instance:GetAttributes() end)
                        if attrOk and type(attrs) == "table" then
                            for attrName, value in pairs(attrs) do
                                local encodedOk, encoded = pcall(encodeValue, value)
                                if encodedOk then
                                    properties[#properties + 1] = encodeString(tostring(intern(keyPool, keyLookup, "@" .. attrName))) .. ":" .. encoded
                                else recordError("attribute", nodeId, encoded, attrName) end
                                checkpoint()
                            end
                        else recordError("attributes", nodeId, attrs) end
                    end
                    if CONFIG.captureTags then
                        local tagsOk, tags = pcall(function() return CollectionService:GetTags(instance) end)
                        if tagsOk and type(tags) == "table" then
                            if #tags > 0 then
                                properties[#properties + 1] = encodeString(tostring(intern(keyPool, keyLookup, "#tags"))) .. ":" .. json(tags)
                            end
                        else recordError("tags", nodeId, tags) end
                    end
                    local segments
                    if CONFIG.emitPaths or (CONFIG.captureScripts and isScript) then
                        segments = {}
                        for index = 1, frame.depth + 1 do segments[index] = path[index]; checkpoint() end
                    end
                    local record = '{"id":' .. nodeId .. ',"parentId":' .. frame.parentId .. ',"d":' .. frame.depth
                        .. ',"c":' .. intern(classPool, classLookup, className) .. ',"n":' .. encodeString(name)
                        .. ',"o":{' .. table.concat(properties, ",") .. '}'
                    if CONFIG.emitPaths then record = record .. ',"pathSegments":' .. json(segments) end
                    mapWriter:append((firstNode and "" or ",") .. record .. "}")
                    firstNode = false
                    local lastSibling
                    if frame.depth == 0 then lastSibling = serviceIndex == #services
                    else lastSibling = frame.next > #frame.children end
                    local treeIndent = treeIndents[math.min(frame.depth, CONFIG.treeMaxIndent)]
                    if frame.depth < CONFIG.treeMaxIndent then
                        treeIndents[frame.depth + 1] = treeIndent .. (lastSibling and "   " or "┃  ")
                    end
                    treeWriter:append(treeIndent
                        .. (frame.depth > CONFIG.treeMaxIndent and "... " or "")
                        .. (lastSibling and "┗━ " or "┣━ ") .. nodeId .. " [" .. className .. "] " .. encodeString(name) .. "\n")
                    nodeCount, maxDepth = nodeId, math.max(maxDepth, frame.depth)
                    updateProgress("scanning", nodeCount, 0, false, nodeId)
                    histogram[className] = (histogram[className] or 0) + 1
                    if CONFIG.captureScripts and isScript then
                        sourceContainers[#sourceContainers + 1] = {instance = instance, nodeId = nodeId,
                            pathSegments = segments, name = name, className = className}
                    end
                    if #children > 0 then
                        stack[#stack + 1] = {children = children, next = 1, parentId = nodeId, depth = frame.depth + 1}
                    end
                    liveStats.totalScripts = #sourceContainers
                    printProgress("scan", false,
                        CONFIG.progressInterval > 0 and nodeCount % CONFIG.progressInterval == 0)
                end
                checkpoint()
            end
        end
    end
    local function encodeDictionary(pool)
        local entries = {}
        for index, value in ipairs(pool) do entries[index] = encodeString(value); checkpoint() end
        return "[" .. table.concat(entries, ",") .. "]"
    end
    mapWriter:append('],"dict":{"c":' .. encodeDictionary(classPool) .. ',"k":' .. encodeDictionary(keyPool)
        .. '},"truncated":' .. tostring(truncated) .. '}')
    mapWriter:flush()
    treeWriter:flush()
    local scanSeconds = os.clock() - scanStartedAt
    log("扫描结束 | 节点 " .. nodeCount .. " | 脚本 " .. #sourceContainers
        .. " | 截断=" .. tostring(truncated) .. " | 错误 " .. errorCount
        .. " | 阶段耗时 " .. string.format("%.2fs", scanSeconds))
    -- 释放场景字符串缓存；脚本内容不进入缓存或索引缓冲。
    stringCache = {}
    local scriptsStartedAt = os.clock()
    updateProgress("scripts", nodeCount, 0, true)
    printProgress("scripts", true, false, CONFIG.captureScripts and "开始导出" or "配置已关闭脚本采集")
    local writtenScripts, failedScripts, unavailableScripts, bytecodeScripts = 0, 0, 0, 0
    local slowestScriptSeconds = 0
    for position, source in ipairs(sourceContainers) do
        local scriptStartedAt = os.clock()
        local content, method, extension
        local attempts = {}
        local sourceFailure
        local readOk, raw = pcall(function() return source.instance.Source end)
        if readOk and type(raw) == "string" and #raw > 0 then content, method = raw, "source"
        elseif not readOk then sourceFailure = "source: " .. shortText(raw, 512)
        elseif type(raw) ~= "string" then sourceFailure = "source: 未返回文本 (" .. type(raw) .. ")"
        else sourceFailure = "source: 返回空文本" end
        if not content and CONFIG.decompileScripts and capabilities.decompile then
            updateProgress("decompile", nodeCount, position - 1, true, source.nodeId)
            printProgress("scripts", false, false, "准备反编译节点 " .. source.nodeId)
            local ok, result = pcall(capabilities.decompile, source.instance)
            checkpoint(true)
            local diagnostic
            if ok then diagnostic = decompileDiagnostic(result)
            else diagnostic = shortText(result, 256) end
            if not diagnostic then content, method = result, "decompiled"
            else attempts[#attempts + 1] = "decompile: " .. diagnostic end
        end
        if not content and #attempts == 0 and readOk and type(raw) == "string" then
            content, method = raw, "source"
        end
        if content then extension = ".luau" end
        if not content and CONFIG.captureBytecode and capabilities.bytecode then
            updateProgress("bytecode", nodeCount, position - 1, true, source.nodeId)
            printProgress("scripts", false, false, "准备读取字节码节点 " .. source.nodeId)
            local ok, result = pcall(capabilities.bytecode, source.instance)
            checkpoint(true)
            if ok and type(result) == "string" and #result > 0 then content, method, extension = result, "bytecode", ".luac"
            else attempts[#attempts + 1] = "bytecode: " .. shortText(result, 256) end
        end
        local item = {nodeId = source.nodeId, pathSegments = source.pathSegments,
            className = source.className, status = "unavailable", bytes = 0}
        if content then
            local safeName = source.name:gsub("[^%w_-]", "_"):sub(1, 48)
            if safeName == "" then safeName = "unnamed" end
            local file = "scripts/" .. string.format("node_%08d_", source.nodeId) .. source.className .. "_" .. safeName .. extension
            local written, failure = pcall(callFile, capabilities.writeFile, outputDir .. "/" .. file, content)
            if written then
                item.status, item.sourceMethod, item.file, item.bytes = method, method, file, #content
                writtenScripts = writtenScripts + 1
                if method == "bytecode" then bytecodeScripts = bytecodeScripts + 1 end
                if bundleWriter and method ~= "bytecode" then
                    bundleWriter:append("\n--- " .. json({nodeId = source.nodeId, file = file, pathSegments = source.pathSegments, bytes = #content}) .. "\n")
                    bundleWriter:append(content)
                    bundleWriter:append("\n--- END node " .. source.nodeId .. "\n")
                end
            else
                item.status = "failed"
                failedScripts = failedScripts + 1
                item.error = {stage = "script_write", message = shortText(failure, 2048)}
                recordError(item.error.stage, source.nodeId, item.error.message)
            end
        else
            if #attempts > 0 then
                item.status = "failed"
                failedScripts = failedScripts + 1
            else unavailableScripts = unavailableScripts + 1 end
            local reason = #attempts > 0 and table.concat(attempts, "; ")
                or "没有启用可用的反编译/字节码接口"
            if sourceFailure then reason = sourceFailure .. "; " .. reason end
            item.error = {stage = "script_capture", message = shortText(reason, 2048)}
            recordError(item.error.stage, source.nodeId, item.error.message)
        end
        -- 显式 null，避免 JSONEncode 将 nil 键省略。
        local encodedItem = json(item)
        if not item.file then encodedItem = encodedItem:sub(1, -2) .. ',"file":null}' end
        indexWriter:append((position == 1 and "" or ",") .. encodedItem)
        slowestScriptSeconds = math.max(slowestScriptSeconds, os.clock() - scriptStartedAt)
        source.instance = nil
        liveStats.written, liveStats.failed, liveStats.unavailable = writtenScripts, failedScripts, unavailableScripts
        updateProgress("scripts", nodeCount, position, false, source.nodeId)
        printProgress("scripts", false, false, "节点 " .. source.nodeId .. "=" .. item.status)
        checkpoint(true)
    end
    printProgress("scripts", true, false, "脚本阶段结束")
    updateProgress("finalizing", nodeCount, #sourceContainers, true)
    log("正在收尾 | 写入脚本索引、统计报告和最终清单")
    indexWriter:append("]")
    for _, writer in ipairs(writers) do writer:flush() end
    local propertyCoverage = {}
    for className, entry in pairs(propertyCache) do
        local unavailableProperties = {}
        local readablePropertyCount = 0
        for _, property in ipairs(entry.entries) do
            if property.disabled then
                unavailableProperties[#unavailableProperties + 1] = {name = property.name, reason = property.reason}
            else readablePropertyCount = readablePropertyCount + 1 end
        end
        propertyCoverage[className] = {mode = entry.mode, propertyCount = #entry.entries,
            readablePropertyCount = readablePropertyCount, unavailableProperties = unavailableProperties}
        checkpoint()
    end
    summary = {
        schemaVersion = 2, nodeCount = nodeCount, maxDepth = maxDepth, truncated = truncated,
        scriptCount = #sourceContainers, writtenScripts = writtenScripts, failedScripts = failedScripts,
        unavailableScripts = unavailableScripts, bytecodeScripts = bytecodeScripts,
        errorCount = errorCount, errorRecords = errorRecords, suppressedErrors = suppressedErrors,
        errorKinds = errorKinds, errorSamples = errorSamples, propertyCoverage = propertyCoverage, classHistogram = histogram,
        skippedPropertyReads = skippedPropertyReads,
        timings = {scanSeconds = scanSeconds, scriptsSeconds = os.clock() - scriptsStartedAt,
            elapsedSeconds = os.clock() - startedAt, yieldCount = yieldCount,
            maxSliceMs = maxSliceSeconds * 1000, slowestScriptSeconds = slowestScriptSeconds},
        files = {},
    }
    for _, writer in ipairs(writers) do summary.files[writer.relativePath] = {bytes = writer.bytes} end
    manifest.status = (truncated or errorCount > 0) and "partial" or "complete"
    summary.status = manifest.status
    manifest.finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ")
    manifest.progress = {phase = "finished", nodes = nodeCount, scripts = #sourceContainers,
        updatedAt = manifest.finishedAt}
    callFile(capabilities.writeFile, outputDir .. "/reports/summary.json", json(summary))
    callFile(capabilities.writeFile, outputDir .. "/manifest.json", json(manifest))
    local statusText = manifest.status == "complete" and "完整完成" or "部分完成"
    log("结束 | " .. statusText .. " (" .. manifest.status .. ") | 节点 " .. nodeCount
        .. " | 脚本 " .. writtenScripts .. "/" .. #sourceContainers
        .. " | 源码 " .. (writtenScripts - bytecodeScripts) .. " | 字节码 " .. bytecodeScripts
        .. " | 失败 " .. failedScripts .. " | 不可获取 " .. unavailableScripts
        .. " | 截断=" .. tostring(truncated) .. " | 总耗时 " .. string.format("%.2fs", os.clock() - startedAt))
    printErrorSummary()
    log("报告 | " .. consoleText(outputDir, 512) .. "/reports/summary.json | 错误详情 reports/errors.jsonl")
    log("保存位置 | " .. consoleText(outputDir, 512) .. " | AI 阅读入口 README_AI.md")
end

environment.__GAMEDUMP_RUNNING = true
local ok, failure = xpcall(run, function(message) return tostring(message) end)
if not ok then
    log("结束 | 失败 (failed) | 阶段 " .. liveStats.phase .. " | 节点 " .. liveStats.nodes
        .. " | 已处理脚本 " .. liveStats.scripts .. "/" .. liveStats.totalScripts
        .. " | 成功 " .. liveStats.written .. " | 失败 " .. liveStats.failed
        .. " | 不可获取 " .. liveStats.unavailable
        .. " | 总耗时 " .. string.format("%.2fs", os.clock() - startedAt)
        .. " | 原因 " .. consoleText(failure, 512))
    printErrorSummary()
    log("保存位置 | " .. (outputDir and consoleText(outputDir, 512) or "未创建运行目录")
        .. " | 导出未完成，请查看 manifest.json 的状态；残留场景文件可能不完整")
    -- 致命写入错误不继续拼接场景；尽力发布失败标记，原错误始终保留在控制台。
    if manifest and outputDir then
        manifest.status, manifest.failure = "failed", shortText(failure, 2048)
        manifest.finishedAt = os.date("!%Y-%m-%dT%H:%M:%SZ")
        if manifest.progress then manifest.progress.updatedAt = manifest.finishedAt end
        -- 尽力落盘已记录错误；失败不能覆盖最初的致命错误。
        if errorWriter then pcall(function() errorWriter:flush() end) end
        pcall(function() capabilities.writeFile(outputDir .. "/manifest.json", json(manifest)) end)
    end
end
environment.__GAMEDUMP_RUNNING = nil
