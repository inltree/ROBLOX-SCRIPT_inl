--!nocheck
--[[==========================================================================
    GameDump — 场景快照导出器
    产物：map.json（数字字典压缩）/ tree.txt / format.txt / summary.txt / scripts/
============================================================================]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local CONFIG = {
    -- 产物
    title = "GameDump",
    outputDir = "GameDump",        -- 根目录，每次导出在里面再建一层
    datedFolders = true,           -- true：写到 <根目录>/<地图编号>_<日期_时间>/
    folderDateFormat = "%Y-%m-%d_%H-%M",  -- 只要日期就改成 "%Y-%m-%d"
    logPrefix = "[Dump] ",
    timestampFormat = "%Y-%m-%d %H:%M:%S",
    mapFileName = "map.json",
    treeFileName = "tree.txt",
    summaryFileName = "summary.txt",
    formatFileName = "format.txt",
    scriptsDirName = "scripts",
    scriptIndexName = "index.txt",
    bundleFileName = "File_Organization.txt",
    bannerWidth = 80,
    separatorChar = "=",

    -- 吞吐
    chunkSize = 256 * 1024,
    stringCacheLimit = 8192,
    progressInterval = 5000,
    nodeLimit = 0,  -- 0 = 不设上限

    -- 版式
    dividerWidth = 52,
    dividerChar = "-",
    treeIndent = 4,
    instanceNameWidth = 40,
    classTagWidth = 20,
    headerLabelWidth = 12,
    fieldLabelWidth = 10,
    artifactLabelWidth = 14,
    histogramWidth = 24,
    topClassCount = 12,
    scriptIndexWidth = 3,
    decimalPlaces = 2,

    -- 行为
    emitPaths = false,  -- true 时每个节点额外输出 "p" 完整路径
    captureAttributes = true,
    captureTags = true,
    captureScripts = true,
    emitBundle = true,
    excludedServices = {
        CoreGui = true,
        CorePackages = true,
        RobloxReplicatedStorage = true,
        PluginGuiService = true,
    },
}

local DIVIDER = string.rep(CONFIG.dividerChar, CONFIG.dividerWidth)
local BANNER = string.rep(CONFIG.separatorChar, CONFIG.bannerWidth)

-- 实例类名 -> 图标
local CLASS_ICONS = {
    folder = "📁", model = "📁", configuration = "📁",
    screengui = "🖥️", surfacegui = "🖥️", billboardgui = "🖥️", playergui = "🖥️",
    frame = "🧩", scrollingframe = "🧩", viewportframe = "🧩", canvasgroup = "🧩",
    imagelabel = "🖼️", imagebutton = "🖼️", decal = "🖼️", texture = "🖼️", sky = "🖼️",
    textlabel = "📝", textbox = "📝", textbutton = "🎮",
    modulescript = "⚙️", localscript = "⚙️", script = "⚙️",
    players = "👥", workspace = "🌍", lighting = "💡", teams = "👥",
    replicatedstorage = "🗄️", replicatedfirst = "🗄️", startergui = "🖥️",
    starterpack = "🎒", starterplayer = "🎒", soundservice = "🔊",
    chat = "💬", materialservice = "🎨", player = "🧑",
    sound = "🔊", soundgroup = "🔊",
    part = "🧱", meshpart = "🧱", wedgepart = "🧱", unionoperation = "🧱",
    trusspart = "🧱", seat = "🪑",
    particleemitter = "✨", beam = "✨", trail = "✨", highlight = "✨",
    pointlight = "💡", spotlight = "💡", surfacelight = "💡",
    animation = "🎬", animationcontroller = "🎬", animator = "🎬", humanoid = "🧍",
    attachment = "📌", motor6d = "📌", weld = "📌", weldconstraint = "📌",
    remotevent = "📦", remotefunction = "📦", bindableevent = "📦",
    bindablefunction = "📦", unreliableRemoteEvent = "📦",
}

local function iconFor(instance)
    if instance:IsA("LuaSourceContainer") then
        return "⚙️"
    end
    if instance:IsA("ValueBase") then
        return "🔒"
    end
    return CLASS_ICONS[string.lower(instance.ClassName)] or "❔"
end

local function fieldLine(label, value)
    return "【" .. label .. "】：" .. tostring(value)
end

--==========================================================================
-- 执行器能力
--==========================================================================
local capabilities = {
    properties = getproperties or get_properties or get_prop_names,
    bytecode = getscriptbytecode,
    decompile = decompile,
    writeFile = writefile,
    appendFile = appendfile,
    makeFolder = makefolder,
    clipboard = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set),
}

local function logLine(text)
    pcall(print, CONFIG.logPrefix .. text)
end

local function copyToClipboard(text)
    if capabilities.clipboard then
        pcall(capabilities.clipboard, text)
    end
end

if not capabilities.writeFile or not capabilities.appendFile then
    logLine("error | writefile and appendfile are required")
    return
end

--==========================================================================
-- 文本格式化
--==========================================================================
local paddingCache = {}

-- 中日韩字符按 2 列计算，避免中文标签把表格挤歪
local function visualWidth(text)
    if not text:find("[^\0-\127]") then
        return #text
    end
    if not utf8 or not utf8.codes then
        return #text
    end
    local width = 0
    for _, code in utf8.codes(text) do
        if code ~= 0xFE0F and code ~= 0x200D then
            width = width + ((code >= 0x1100) and 2 or 1)
        end
    end
    return width
end

local function padRight(text, width)
    local current = visualWidth(text)
    -- 至少留一列间隔，避免超长名字和后面的值粘在一起
    local missing = math.max(width, current + 1) - current
    local padding = paddingCache[missing]
    if not padding then
        padding = string.rep(" ", missing)
        paddingCache[missing] = padding
    end
    return text .. padding
end

local function formatCount(value)
    local digits = tostring(math.floor(value))
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return grouped:sub(1, 1) == "," and grouped:sub(2) or grouped
end

local DECIMAL_FORMAT = "%." .. CONFIG.decimalPlaces .. "f"

local function formatBytes(byteCount)
    if byteCount < 1024 then
        return byteCount .. " B"
    end
    if byteCount < 1048576 then
        return string.format(DECIMAL_FORMAT .. " KB", byteCount / 1024)
    end
    return string.format(DECIMAL_FORMAT .. " MB", byteCount / 1048576)
end

local function formatDuration(seconds)
    if seconds < 60 then
        return string.format(DECIMAL_FORMAT .. "s", seconds)
    end
    return string.format("%dm%02ds", math.floor(seconds / 60), math.floor(seconds % 60))
end

--==========================================================================
-- JSON 编码
--==========================================================================
local ESCAPE_SEQUENCES = {
    ['"'] = '\\"',
    ["\\"] = "\\\\",
    ["\n"] = "\\n",
    ["\r"] = "\\r",
    ["\t"] = "\\t",
}

local stringCache, stringCacheSize = {}, 0

local function encodeString(text)
    local cached = stringCache[text]
    if cached then
        return cached
    end

    local encoded
    if text:find('[%c"\\]') then
        encoded = '"' .. text:gsub('[%c"\\]', function(char)
            return ESCAPE_SEQUENCES[char] or string.format("\\u%04x", char:byte())
        end) .. '"'
    else
        encoded = '"' .. text .. '"'
    end

    if stringCacheSize < CONFIG.stringCacheLimit then
        stringCache[text] = encoded
        stringCacheSize = stringCacheSize + 1
    end
    return encoded
end

local function encodeNumber(value)
    if value ~= value or value == math.huge or value == -math.huge then
        return "null"
    end
    return tostring(value)
end

local function encodeVector2(vector)
    return "[" .. encodeNumber(vector.X) .. "," .. encodeNumber(vector.Y) .. "]"
end

local function encodeVector3(vector)
    return "[" .. encodeNumber(vector.X) .. ","
        .. encodeNumber(vector.Y) .. ","
        .. encodeNumber(vector.Z) .. "]"
end

local function encodeColor(color)
    return "[" .. math.floor(color.R * 255 + 0.5) .. ","
        .. math.floor(color.G * 255 + 0.5) .. ","
        .. math.floor(color.B * 255 + 0.5) .. "]"
end

-- NumberSequence 与 ColorSequence 的键点结构不同，用 hasEnvelope 区分
local function encodeSequence(sequence, hasEnvelope)
    local points = {}
    for _, keypoint in ipairs(sequence.Keypoints) do
        if hasEnvelope then
            points[#points + 1] = "[" .. encodeNumber(keypoint.Time) .. ","
                .. encodeNumber(keypoint.Value) .. ","
                .. encodeNumber(keypoint.Envelope) .. "]"
        else
            points[#points + 1] = "[" .. encodeNumber(keypoint.Time) .. ","
                .. encodeColor(keypoint.Value) .. "]"
        end
    end
    return "[" .. table.concat(points, ",") .. "]"
end

-- 未知类型退化为字符串，保证不丢字段
local function encodeValue(value)
    local valueType = typeof(value)

    if valueType == "number" then return encodeNumber(value) end
    if valueType == "string" then return encodeString(value) end
    if valueType == "boolean" then return tostring(value) end
    if valueType == "Vector2" then return encodeVector2(value) end
    if valueType == "Vector3" then return encodeVector3(value) end
    if valueType == "Color3" then return encodeColor(value) end
    if valueType == "BrickColor" then return encodeString(value.Name) end
    if valueType == "EnumItem" then return encodeString(value.Name) end
    if valueType == "CFrame" then return encodeVector3(value.Position) end
    if valueType == "NumberSequence" then return encodeSequence(value, true) end
    if valueType == "ColorSequence" then return encodeSequence(value, false) end

    if valueType == "UDim2" then
        return "[" .. encodeNumber(value.X.Scale) .. "," .. encodeNumber(value.X.Offset) .. ","
            .. encodeNumber(value.Y.Scale) .. "," .. encodeNumber(value.Y.Offset) .. "]"
    end
    if valueType == "UDim" then
        return "[" .. encodeNumber(value.Scale) .. "," .. encodeNumber(value.Offset) .. "]"
    end
    if valueType == "Rect" then
        return "[" .. encodeNumber(value.Min.X) .. "," .. encodeNumber(value.Min.Y) .. ","
            .. encodeNumber(value.Max.X) .. "," .. encodeNumber(value.Max.Y) .. "]"
    end
    if valueType == "NumberRange" then
        return "[" .. encodeNumber(value.Min) .. "," .. encodeNumber(value.Max) .. "]"
    end
    if valueType == "PhysicalProperties" then
        return "[" .. encodeNumber(value.Density) .. "," .. encodeNumber(value.Friction) .. ","
            .. encodeNumber(value.Elasticity) .. "," .. encodeNumber(value.FrictionWeight) .. ","
            .. encodeNumber(value.ElasticityWeight) .. "]"
    end
    if valueType == "FontFace" then
        local weight = value.Weight and tostring(value.Weight.Name) or ""
        local style = value.Style and tostring(value.Style.Name) or ""
        return "[" .. encodeString(value.Family) .. ","
            .. encodeString(weight) .. "," .. encodeString(style) .. "]"
    end
    if valueType == "Ray" then
        return "[" .. encodeVector3(value.Origin) .. "," .. encodeVector3(value.Direction) .. "]"
    end

    local ok, text = pcall(tostring, value)
    return ok and text and encodeString(text) or "null"
end

--==========================================================================
-- 字符串驻留：类名 / 属性名 -> 数字 ID
--==========================================================================
local classPool, classLookup = {}, {}
local keyPool, keyLookup = {}, {}

local function intern(pool, lookup, value)
    local id = lookup[value]
    if id then
        return id
    end
    id = #pool
    pool[id + 1] = value
    lookup[value] = id
    return id
end

--==========================================================================
-- 属性名
--==========================================================================
-- 执行器没有 getproperties 时的兜底属性集合
local FALLBACK_PROPERTY_NAMES = {
    "Name", "Archivable", "Parent", "Anchored", "CanCollide", "CanTouch",
    "CastShadow", "Massless", "Reflectance", "Transparency", "Size", "Position",
    "Orientation", "CFrame", "Color", "Material", "Shape", "TopSurface",
    "BottomSurface", "CollisionGroupId", "AnchorPoint", "BackgroundColor3",
    "BackgroundTransparency", "BorderColor3", "BorderSizePixel", "ZIndex",
    "Visible", "Rotation", "ClipsDescendants", "LayoutOrder", "AutomaticSize",
    "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter",
    "TileSize", "Text", "TextSize", "TextColor3", "Font", "TextScaled",
    "TextWrapped", "TextXAlignment", "TextYAlignment", "RichText",
    "TextTransparency", "TextStrokeTransparency", "LineHeight", "MeshId",
    "TextureID", "MeshType", "Scale", "Offset", "Texture", "Color3", "SoundId",
    "Volume", "Looped", "PlaybackSpeed", "SoundGroup", "Brightness", "Range",
    "Enabled", "Shadows", "Angle", "Face", "FieldOfView", "CameraType", "Value",
    "MaxValue", "MinValue", "Disabled", "RequiresHandle", "ToolTip",
}

-- 属性集合是类级信息，按 ClassName 缓存即可
local propertyCache = {}

local function propertyNamesOf(instance)
    local className = instance.ClassName
    local cached = propertyCache[className]
    if cached then
        return cached.names, cached.isComplete
    end

    if capabilities.properties then
        local ok, reported = pcall(capabilities.properties, instance)
        if ok and type(reported) == "table" then
            local names = {}
            for key, value in pairs(reported) do
                if type(value) == "string" then
                    names[#names + 1] = value
                elseif type(key) == "number" then
                    names[#names + 1] = tostring(value)
                end
            end
            if #names > 0 then
                propertyCache[className] = { names = names, isComplete = true }
                return names, true
            end
        end
    end

    propertyCache[className] = { names = FALLBACK_PROPERTY_NAMES, isComplete = false }
    return FALLBACK_PROPERTY_NAMES, false
end

--==========================================================================
-- 输出目录：GameDump/<地图编号>_<日期_时间>
--==========================================================================
local placeId = tostring(game.PlaceId)
local rootDir = CONFIG.outputDir
local folderStamp = os.date(CONFIG.folderDateFormat) or os.date("%Y-%m-%d")
local runFolder = placeId .. "_" .. folderStamp

if CONFIG.datedFolders ~= false then
    CONFIG.outputDir = rootDir .. "/" .. runFolder
    -- 先建根目录再建子目录，执行器不支持递归 mkdir 也不会失败
    pcall(capabilities.makeFolder, rootDir)
    pcall(capabilities.makeFolder, CONFIG.outputDir)
else
    runFolder = rootDir
end

--==========================================================================
-- 流式输出
--==========================================================================
local mapPath = CONFIG.outputDir .. "/" .. CONFIG.mapFileName
local treePath = CONFIG.outputDir .. "/" .. CONFIG.treeFileName

local jsonBuffer, jsonBufferSize, jsonByteCount = {}, 0, 0
local treeBuffer, treeBufferSize, treeByteCount = {}, 0, 0
local bundleBuffer, bundleBufferSize, bundleByteCount = {}, 0, 0

local function flushJsonBuffer()
    if jsonBufferSize == 0 then
        return
    end
    local chunk = table.concat(jsonBuffer)
    jsonBuffer, jsonBufferSize = {}, 0
    pcall(capabilities.appendFile, mapPath, chunk)
end

local function flushTreeBuffer()
    if treeBufferSize == 0 then
        return
    end
    local chunk = table.concat(treeBuffer)
    treeBuffer, treeBufferSize = {}, 0
    pcall(capabilities.appendFile, treePath, chunk)
end

local function flushBundleBuffer()
    if bundleBufferSize == 0 then
        return
    end
    local chunk = table.concat(bundleBuffer)
    bundleBuffer, bundleBufferSize = {}, 0
    pcall(capabilities.appendFile, CONFIG.outputDir .. "/" .. CONFIG.bundleFileName, chunk)
end

local function appendBundle(text)
    text = text .. "\n"
    bundleByteCount = bundleByteCount + #text
    bundleBuffer[#bundleBuffer + 1] = text
    bundleBufferSize = bundleBufferSize + #text
    if bundleBufferSize >= CONFIG.chunkSize then
        flushBundleBuffer()
    end
end

local function appendJson(text)
    jsonByteCount = jsonByteCount + #text
    jsonBuffer[#jsonBuffer + 1] = text
    jsonBufferSize = jsonBufferSize + #text
    if jsonBufferSize >= CONFIG.chunkSize then
        flushJsonBuffer()
    end
end

local function appendTree(text)
    treeByteCount = treeByteCount + #text
    treeBuffer[#treeBuffer + 1] = text
    treeBufferSize = treeBufferSize + #text
    if treeBufferSize >= CONFIG.chunkSize then
        flushTreeBuffer()
    end
end

--==========================================================================
-- 采集
--==========================================================================
local startedAt = os.clock()
local jobId = tostring(game.JobId)
local timestamp = os.date(CONFIG.timestampFormat)

pcall(capabilities.makeFolder, CONFIG.outputDir)
pcall(capabilities.writeFile, mapPath, "")
pcall(capabilities.writeFile, treePath, "")

logLine(("place %s | job %s | %s | dir %s"):format(placeId, jobId, timestamp, runFolder))

appendJson('{"placeId":' .. encodeNumber(game.PlaceId)
    .. ',"jobId":' .. encodeString(jobId) .. ',"nodes":[')

appendTree(BANNER .. "\n")
appendTree(fieldLine("目录树状结构", timestamp) .. "\n")
appendTree(fieldLine("场景标识", placeId) .. "\n")
appendTree(fieldLine("会话标识", jobId) .. "\n")
appendTree(BANNER .. "\n\n")

local sourceContainers = {}
local classHistogram = {}
local nodeCount, maxDepth = 0, 0
local firstNode, firstRoot = true, true
local truncated = false
local fullPropertyMode = false

local function serializeNode(instance, instancePath, children, depth)
    local parts = {
        '{"d":' .. depth,
        ',"c":' .. intern(classPool, classLookup, instance.ClassName),
        ',"n":' .. encodeString(instance.Name),
        ',"o":{',
    }
    local separator = ""

    local propertyNames, isComplete = propertyNamesOf(instance)
    if isComplete then
        fullPropertyMode = true
    end

    pcall(function()
        for _, propertyName in ipairs(propertyNames) do
            local value = instance[propertyName]
            if value ~= nil then
                parts[#parts + 1] = separator .. '"'
                    .. intern(keyPool, keyLookup, propertyName) .. '":'
                    .. encodeValue(value)
                separator = ","
            end
        end
    end)

    if CONFIG.captureAttributes then
        local ok, attributes = pcall(function() return instance:GetAttributes() end)
        if ok and type(attributes) == "table" then
            for attributeName, attributeValue in pairs(attributes) do
                parts[#parts + 1] = separator .. '"'
                    .. intern(keyPool, keyLookup, "@" .. tostring(attributeName)) .. '":'
                    .. encodeValue(attributeValue)
                separator = ","
            end
        end
    end

    if CONFIG.captureTags then
        local ok, tags = pcall(function() return CollectionService:GetTags(instance) end)
        if ok and type(tags) == "table" and #tags > 0 then
            local encoded = {}
            for index, tag in ipairs(tags) do
                encoded[index] = encodeString(tag)
            end
            parts[#parts + 1] = separator .. '"'
                .. intern(keyPool, keyLookup, "#tags") .. '":[' .. table.concat(encoded, ",") .. "]"
        end
    end

    if CONFIG.emitPaths then
        parts[#parts + 1] = ',"p":' .. encodeString(instancePath)
    end

    parts[#parts + 1] = "}"

    if #children > 0 then
        local childNames = {}
        for index, child in ipairs(children) do
            childNames[index] = encodeString(child.Name)
        end
        parts[#parts + 1] = ',"k":[' .. table.concat(childNames, ",") .. "]"
    end

    parts[#parts + 1] = "}"
    appendJson(table.concat(parts))
end

local function traverse(rootInstance)
    local stack = { { instance = rootInstance, path = rootInstance.Name, depth = 0 } }

    while #stack > 0 do
        local frame = table.remove(stack)
        local instance = frame.instance
        nodeCount = nodeCount + 1

        if CONFIG.nodeLimit > 0 and nodeCount > CONFIG.nodeLimit then
            truncated = true
            return
        end

        if CONFIG.progressInterval > 0 and nodeCount % CONFIG.progressInterval == 0 then
            local elapsed = os.clock() - startedAt
            logLine(("%s nodes | %s | %s nodes/s"):format(
                formatCount(nodeCount),
                formatDuration(elapsed),
                formatCount(nodeCount / math.max(elapsed, 0.001))))
        end

        local children = instance:GetChildren()

        if frame.depth > maxDepth then
            maxDepth = frame.depth
        end
        classHistogram[instance.ClassName] = (classHistogram[instance.ClassName] or 0) + 1

        if frame.depth == 0 then
            if not firstRoot then
                appendTree("\n")
            end
            firstRoot = false
        end

        local classTag = "[" .. instance.ClassName .. "]"
        if #children > 0 then
            classTag = padRight(classTag, CONFIG.classTagWidth) .. "(" .. #children .. ")"
        end

        appendTree(padRight(string.rep(" ", frame.depth * CONFIG.treeIndent)
            .. iconFor(instance) .. " " .. instance.Name, CONFIG.instanceNameWidth)
            .. classTag .. "\n")

        if not firstNode then
            appendJson(",")
        end
        firstNode = false
        serializeNode(instance, frame.path, children, frame.depth)

        if CONFIG.captureScripts and instance:IsA("LuaSourceContainer") then
            sourceContainers[#sourceContainers + 1] = {
                instance = instance,
                path = frame.path,
            }
        end

        for index = #children, 1, -1 do
            stack[#stack + 1] = {
                instance = children[index],
                path = frame.path .. "." .. children[index].Name,
                depth = frame.depth + 1,
            }
        end
    end
end

-- 服务列表动态枚举，按名称排序保证输出稳定
local services = {}
for _, service in ipairs(game:GetChildren()) do
    if not CONFIG.excludedServices[service.Name] then
        services[#services + 1] = service
    end
end
table.sort(services, function(left, right) return left.Name < right.Name end)

for _, service in ipairs(services) do
    pcall(traverse, service)
end

local classJson, keyJson = {}, {}
for index, value in ipairs(classPool) do classJson[index] = encodeString(value) end
for index, value in ipairs(keyPool) do keyJson[index] = encodeString(value) end

appendJson('],"dict":{"c":[' .. table.concat(classJson, ",")
    .. '],"k":[' .. table.concat(keyJson, ",") .. ']}}')

flushJsonBuffer()

local elapsedSoFar = os.clock() - startedAt
appendTree("\n" .. BANNER .. "\n")
appendTree(fieldLine("结构结束", timestamp) .. "\n")
appendTree(fieldLine("总耗时", string.format("%d MS", math.floor(elapsedSoFar * 1000))) .. "\n")
appendTree(fieldLine("总实例数", formatCount(nodeCount)) .. "\n")
appendTree(fieldLine("总类数", formatCount(#classPool)) .. "\n")
appendTree(fieldLine("最大深度", maxDepth) .. "\n")
appendTree(fieldLine("脚本数", formatCount(#sourceContainers)) .. "\n")
appendTree(BANNER .. "\n")
flushTreeBuffer()

--==========================================================================
-- 脚本源码
--==========================================================================
local writtenScripts, failedScripts = 0, 0

if CONFIG.captureScripts and #sourceContainers > 0 then
    local scriptsDir = CONFIG.outputDir .. "/" .. CONFIG.scriptsDirName
    pcall(capabilities.makeFolder, scriptsDir)

    if CONFIG.emitBundle then
        pcall(capabilities.writeFile, CONFIG.outputDir .. "/" .. CONFIG.bundleFileName, "")
        appendBundle(BANNER)
        appendBundle(fieldLine("文件整合", CONFIG.title))
        appendBundle(fieldLine("扫描时间", timestamp))
        appendBundle(fieldLine("脚本数量", formatCount(#sourceContainers)))
        appendBundle(BANNER)
        appendBundle("")
    end

    local indexLines = {}

    for position, source in ipairs(sourceContainers) do
        local safeName = source.path:gsub("[^%w%_%-%.]", "_")
        local fileName = string.format("%0" .. CONFIG.scriptIndexWidth .. "d_%s",
            position, safeName)

        local extension, content
        if capabilities.decompile then
            local ok, decompiled = pcall(capabilities.decompile, source.instance)
            if ok and type(decompiled) == "string" and #decompiled > 0 then
                extension, content = "lua", decompiled
            end
        end
        if not extension and capabilities.bytecode then
            local ok, bytecode = pcall(capabilities.bytecode, source.instance)
            if ok and type(bytecode) == "string" and #bytecode > 0 then
                extension, content = "luac", bytecode
            end
        end

        if extension then
            local fullName = fileName .. "." .. extension
            if pcall(capabilities.writeFile, scriptsDir .. "/" .. fullName, content) then
                writtenScripts = writtenScripts + 1
                indexLines[#indexLines + 1] = fullName .. "\t" .. source.path

                if CONFIG.emitBundle then
                    appendBundle("【文件信息】")
                    appendBundle(fieldLine("完整路径", source.path))
                    appendBundle(fieldLine("相对路径", "/" .. source.path:gsub("%.", "/")))
                    appendBundle(fieldLine("文件名", source.instance.Name))
                    appendBundle(fieldLine("文件大小",
                        formatCount(#content) .. " B (" .. formatBytes(#content) .. ")"))
                    appendBundle(BANNER)
                    appendBundle("【文件内容】：")
                    appendBundle(content)
                    appendBundle("【该文件结束】")
                    appendBundle(BANNER)
                    appendBundle("")
                end
            else
                failedScripts = failedScripts + 1
            end
        else
            failedScripts = failedScripts + 1
        end
    end

    pcall(capabilities.writeFile, scriptsDir .. "/" .. CONFIG.scriptIndexName,
        table.concat(indexLines, "\n"))

    if CONFIG.emitBundle then
        flushBundleBuffer()
    end
end

--==========================================================================
-- 格式说明
--==========================================================================
local FORMAT_DOCUMENT = [==[
GameDump 压缩格式 v1
====================

map.json
  { "placeId": 数字, "jobId": "字符串", "nodes": [节点...],
    "dict": { "c": [类名...], "k": [属性名...] } }

节点（数组顺序 = 深度优先前序，与 tree.txt 一致）
  d  深度，0 = 服务根
  c  类名 ID   -> dict.c[c]
  n  实例名
  o  属性表    { "属性ID": 值 } -> dict.k[属性ID]
  k  子对象名数组（原始顺序）
  p  可选，完整路径（仅 emitPaths = true）

值编码
  数字 / 布尔        原样
  Vector2 / Vector3  [x, y(, z)]
  Color3             [r, g, b]（0-255）
  UDim2              [xScale, xOffset, yScale, yOffset]
  UDim               [scale, offset]
  CFrame             [x, y, z]
  EnumItem           字符串
  Rect               [minX, minY, maxX, maxY]
  NumberRange        [min, max]
  NumberSequence     [[time, value, envelope], ...]
  ColorSequence      [[time, [r,g,b]], ...]
  PhysicalProperties [density, friction, elasticity, fw, ew]
  FontFace           [family, weight, style]
  其他               字符串（tostring）

还原（Python）
  import json
  d = json.load(open("map.json", encoding="utf-8"))
  cls, key = d["dict"]["c"], d["dict"]["k"]
  stack = []
  for n in d["nodes"]:
      del stack[n["d"]:]
      path = ".".join(stack + [n["n"]])
      stack.append(n["n"])
      props = {key[int(k)]: v for k, v in n["o"].items()}
      print(path, cls[n["c"]], props)

对 AI 说：按 format.txt 解析 map.json，dict.c / dict.k 是映射表，
节点 o 的键是 dict.k 的下标。
]==]

FORMAT_DOCUMENT = FORMAT_DOCUMENT:gsub("map%.json", CONFIG.mapFileName)
    :gsub("tree%.txt", CONFIG.treeFileName)
pcall(capabilities.writeFile, CONFIG.outputDir .. "/" .. CONFIG.formatFileName, FORMAT_DOCUMENT)

--==========================================================================
-- 报告
--==========================================================================
local elapsed = os.clock() - startedAt

local histogram = {}
for className, count in pairs(classHistogram) do
    histogram[#histogram + 1] = { name = className, count = count }
end
table.sort(histogram, function(left, right) return left.count > right.count end)

local rows = {
    DIVIDER,
    "  " .. CONFIG.title .. " · 导出报告",
    DIVIDER,
    "  " .. padRight("place", CONFIG.fieldLabelWidth) .. placeId,
    "  " .. padRight("目录", CONFIG.fieldLabelWidth) .. runFolder,
    "  " .. padRight("job", CONFIG.fieldLabelWidth) .. jobId,
    "  " .. padRight("节点", CONFIG.fieldLabelWidth) .. formatCount(nodeCount)
        .. (truncated and "  （已截断）" or "  （完整）"),
    "  " .. padRight("最大深度", CONFIG.fieldLabelWidth) .. tostring(maxDepth),
    "  " .. padRight("脚本", CONFIG.fieldLabelWidth) .. formatCount(#sourceContainers)
        .. "  成功 " .. formatCount(writtenScripts)
        .. " / 失败 " .. formatCount(failedScripts),
    "  " .. padRight("属性模式", CONFIG.fieldLabelWidth)
        .. (fullPropertyMode and "getproperties（全属性）" or "基础属性表（无 getproperties）"),
    "  " .. padRight("耗时", CONFIG.fieldLabelWidth) .. formatDuration(elapsed),
    DIVIDER,
    "  产物",
    "    " .. padRight(CONFIG.mapFileName, CONFIG.artifactLabelWidth) .. formatBytes(jsonByteCount),
    "    " .. padRight(CONFIG.treeFileName, CONFIG.artifactLabelWidth) .. formatBytes(treeByteCount),
    "    " .. padRight(CONFIG.formatFileName, CONFIG.artifactLabelWidth) .. formatBytes(#FORMAT_DOCUMENT),
    "    " .. padRight(CONFIG.scriptsDirName .. "/", CONFIG.artifactLabelWidth)
        .. formatCount(#sourceContainers) .. " 个文件",
    "    " .. padRight(CONFIG.bundleFileName, CONFIG.artifactLabelWidth)
        .. formatBytes(bundleByteCount),
    DIVIDER,
    "  类名分布 top " .. math.min(CONFIG.topClassCount, #histogram),
}

for index = 1, math.min(CONFIG.topClassCount, #histogram) do
    local entry = histogram[index]
    rows[#rows + 1] = "  " .. padRight(entry.name, CONFIG.histogramWidth) .. formatCount(entry.count)
end
rows[#rows + 1] = DIVIDER

local report = table.concat(rows, "\n")
pcall(capabilities.writeFile, CONFIG.outputDir .. "/" .. CONFIG.summaryFileName, report)

logLine(("done | nodes %s%s | depth %s | scripts %s (ok %s, fail %s) | %s"):format(
    formatCount(nodeCount),
    truncated and " (truncated)" or "",
    tostring(maxDepth),
    formatCount(#sourceContainers),
    formatCount(writtenScripts),
    formatCount(failedScripts),
    formatDuration(elapsed)))
logLine(("out | map %s | tree %s | scripts %s | summary %s"):format(
    formatBytes(jsonByteCount),
    formatBytes(treeByteCount),
    formatCount(#sourceContainers),
    CONFIG.summaryFileName))
copyToClipboard(report)
