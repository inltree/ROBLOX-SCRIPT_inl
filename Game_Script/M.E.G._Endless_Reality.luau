--[[
    M.E.G. Endless Reality · MiniBlock UI
    UI 优先执行器本地 MiniBlock，缺失时回退 GitHub。
    GameDump 已确认 Workspace.NPCS / Puzzle / PowerBox / Party 与 Elevators 结构。
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

--==========================================================================
-- 重复执行清理
--==========================================================================
local Environment = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then
        Environment = value
    end
end
if Environment.__MEGEndlessState then
    pcall(function()
        Environment.__MEGEndlessState.stop()
    end)
    Environment.__MEGEndlessState = nil
end
local Stopped = false

--==========================================================================
-- MiniBlock 加载
--==========================================================================
local MINIBLOCK_URL =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
local MINIBLOCK_LOCAL = { "MiniBlock/MiniBlock.lua", "MiniBlock/loader/MiniBlock.lua" }
local MiniBlock
do
    local function trySource(source, label)
        if type(source) ~= "string" or source == "" or type(loadstring) ~= "function" then
            return nil
        end
        local ok, result = pcall(function()
            local chunk = loadstring(source, "@" .. tostring(label))
            return chunk and chunk()
        end)
        if ok and type(result) == "table" and result.Menu then
            return result
        end
        return nil
    end

    if type(readfile) == "function" then
        for _, path in ipairs(MINIBLOCK_LOCAL) do
            local ok, source = pcall(readfile, path)
            if ok then
                MiniBlock = trySource(source, path)
                if MiniBlock then
                    break
                end
            end
        end
    end
    if not MiniBlock and game and type(game.HttpGet) == "function" then
        local ok, source = pcall(function()
            return game:HttpGet(MINIBLOCK_URL)
        end)
        if ok then
            MiniBlock = trySource(source, "MiniBlock.luau")
        end
    end
end

local function notify(message, good)
    if MiniBlock and type(MiniBlock.Notify) == "function" then
        pcall(MiniBlock.Notify, MiniBlock, "M.E.G. 无尽现实", tostring(message), good ~= false, {
            Icon = good == false and "lucide:triangle-alert" or "lucide:info",
            Key = "meg-endless",
        })
    else
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "M.E.G. 无尽现实",
                Text = tostring(message),
                Duration = 2,
            })
        end)
    end
end

--==========================================================================
-- 状态
--==========================================================================
local NightVision = false
local FreeCamera = false
local CameraZoom = 32
local DefaultCamera = nil
local WalkSpeed = 16
local PromptHoldDisabled = false
local EntityDisplay = false
local ItemDisplay = false
local NightVisionEffect = Lighting:FindFirstChild("NightVision")
local ManualGamma = false
local GammaValue = 0.8
local GammaEffect = nil
local DefaultLighting = {
    Ambient = Lighting.Ambient,
    Brightness = Lighting.Brightness,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    NightVisionEnabled = NightVisionEffect and NightVisionEffect.Enabled or false,
}

local DataCache = {
    entityMappings = {},
    entityMappingsEn = {},
    itemMappings = {},
    itemMappingsEn = {},
    objectiveMappings = {},
    objectiveMappingsEn = {},
    puzzleMappings = {},
    puzzleMappingsEn = {},
    puzzleObjects = {},
}
local DisplayRecords = {}
local DisplayThread = nil
local NameCache = {}

local function currentCharacter()
    return LocalPlayer.Character
end

local function currentRoot()
    local character = currentCharacter()
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function currentHumanoid()
    local character = currentCharacter()
    return character and character:FindFirstChild("Humanoid")
end

local function currentFloor()
    local ok, map = pcall(function()
        return ReplicatedStorage.SelectedMap
    end)
    if ok and map then
        local name = map.Value
        local number = map:FindFirstChild("SelectedNum")
        if number and number.Value ~= nil then
            return tostring(name) .. " #" .. tostring(number.Value)
        end
        return tostring(name or "-")
    end
    return "-"
end

local taskSummary
local nearestSummary
local targetPart

local function displayStatus()
    if EntityDisplay and ItemDisplay then
        return "实体+物品"
    end
    if EntityDisplay then
        return "实体"
    end
    if ItemDisplay then
        return "物品"
    end
    return "关闭"
end

local function syncCapsule()
    if not MiniBlock then
        return
    end
    pcall(function()
        MiniBlock:SetToggleStatus({
            Template = "",
            Time = false,
            Uptime = false,
            Errors = false,
            Fields = {
                { Name = "楼层", Get = currentFloor },
                { Name = "速度", Get = function()
                    return tostring(WalkSpeed)
                end },
                { Name = "显示", Get = displayStatus },
                { Name = "镜头", Get = function()
                    return FreeCamera and ("自由 " .. tostring(CameraZoom)) or "锁定"
                end },
                { Name = "任务", Get = taskSummary },
                { Name = "靠近", Get = nearestSummary },
            },
        }, false)
        if type(MiniBlock.SetStatusVisible) == "function" then
            MiniBlock:SetStatusVisible(true, false)
        end
    end)
end

--==========================================================================
-- 夜视 / 速度
--==========================================================================
local function applyNightVision()
    if NightVisionEffect and NightVisionEffect:IsA("ColorCorrectionEffect") then
        NightVisionEffect.Enabled = NightVision
        return
    end
    if NightVision then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 1
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        Lighting.Ambient = DefaultLighting.Ambient
        Lighting.Brightness = DefaultLighting.Brightness
        Lighting.OutdoorAmbient = DefaultLighting.OutdoorAmbient
    end
end

local function setWalkSpeed(value)
    WalkSpeed = math.clamp(tonumber(value) or 16, 0, 1000)
    local humanoid = currentHumanoid()
    if humanoid then
        pcall(function()
            humanoid.WalkSpeed = WalkSpeed
        end)
    end
end

--==========================================================================
-- 手动伽马
--==========================================================================
local function applyManualGamma()
    if not ManualGamma then
        if GammaEffect then
            GammaEffect.Enabled = false
        end
        return
    end
    if not GammaEffect or not GammaEffect.Parent then
        GammaEffect = Instance.new("ColorCorrectionEffect")
        GammaEffect.Name = "MiniBlock_Gamma"
        GammaEffect.Parent = Lighting
    end
    GammaEffect.Brightness = math.clamp(GammaValue, -1, 1)
    GammaEffect.Contrast = 0.05
    GammaEffect.Saturation = 0.1
    GammaEffect.TintColor = Color3.new(1, 1, 1)
    GammaEffect.Enabled = true
end

--==========================================================================
-- 自由镜头
--==========================================================================
local function applyFreeCamera()
    if not FreeCamera then
        return
    end
    pcall(function()
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = 0.5
        LocalPlayer.CameraMaxZoomDistance = math.clamp(CameraZoom, 4, 400)
        local camera = Workspace.CurrentCamera
        if camera then
            camera.CameraType = Enum.CameraType.Custom
        end
    end)
end

local function setFreeCamera(enabled)
    if enabled and not DefaultCamera then
        local camera = Workspace.CurrentCamera
        DefaultCamera = {
            mode = LocalPlayer.CameraMode,
            cameraType = camera and camera.CameraType or Enum.CameraType.Custom,
            minZoom = LocalPlayer.CameraMinZoomDistance,
            maxZoom = LocalPlayer.CameraMaxZoomDistance,
        }
    end
    FreeCamera = enabled == true
    if FreeCamera then
        applyFreeCamera()
        return
    end
    if DefaultCamera then
        pcall(function()
            LocalPlayer.CameraMode = DefaultCamera.mode
            LocalPlayer.CameraMinZoomDistance = DefaultCamera.minZoom
            LocalPlayer.CameraMaxZoomDistance = DefaultCamera.maxZoom
            local camera = Workspace.CurrentCamera
            if camera then
                camera.CameraType = DefaultCamera.cameraType
            end
        end)
        DefaultCamera = nil
    end
end

--==========================================================================
-- 长按提示
--==========================================================================
local PromptOriginals = {}
local PromptAddedConnection
local PromptHoldConnection

local function applyPrompt(prompt)
    if not PromptHoldDisabled or not prompt or not prompt:IsA("ProximityPrompt") then
        return
    end
    if PromptOriginals[prompt] == nil then
        PromptOriginals[prompt] = prompt.HoldDuration
    end
    pcall(function()
        prompt.HoldDuration = 0
    end)
end

local function refreshPrompts()
    if not PromptHoldDisabled then
        return
    end
    pcall(function()
        for _, descendant in ipairs(Workspace:GetDescendants()) do
            if descendant:IsA("ProximityPrompt") then
                applyPrompt(descendant)
            end
        end
    end)
end

local function restorePrompts()
    for prompt, duration in pairs(PromptOriginals) do
        if prompt and prompt.Parent then
            pcall(function()
                prompt.HoldDuration = duration
            end)
        end
    end
    PromptOriginals = {}
end

PromptHoldConnection = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
    if PromptHoldDisabled then
        applyPrompt(prompt)
    end
end)

PromptAddedConnection = Workspace.DescendantAdded:Connect(function(descendant)
    if PromptHoldDisabled and descendant:IsA("ProximityPrompt") then
        applyPrompt(descendant)
    end
end)

--==========================================================================
-- 距离显示
--==========================================================================
local function normalizedName(value)
    return tostring(value):lower():gsub("[^%w]", "")
end

local function resolveName(names, raw)
    if not names then
        return nil
    end
    local direct = names[raw]
    if direct then
        return direct
    end
    local normalized = normalizedName(raw)
    for key, value in pairs(names) do
        if normalizedName(key) == normalized then
            return value
        end
    end
    local singular = normalized:gsub("s$", "")
    for key, value in pairs(names) do
        if normalizedName(key):gsub("s$", "") == singular then
            return value
        end
    end
    return nil
end

local function displayName(model, kind)
    local name = model.Name
    local base = name:gsub("%d+$", "")
    local chinese = MiniBlock and MiniBlock.Config and MiniBlock.Config.Language == "zh-cn"
    local cacheKey = name .. "|" .. kind .. "|" .. (chinese and "zh" or "en")
    local cached = NameCache[cacheKey]
    if cached then
        return cached
    end
    local names, namesEn
    if kind == "entity" then
        names, namesEn = DataCache.entityMappings, DataCache.entityMappingsEn
    else
        names, namesEn = DataCache.itemMappings, DataCache.itemMappingsEn
    end
    local result
    if chinese then
        result = resolveName(names, name)
            or resolveName(names, base)
            or resolveName(namesEn, name)
            or resolveName(namesEn, base)
    else
        result = resolveName(namesEn, name) or resolveName(namesEn, base)
    end
    result = result or name
    NameCache[cacheKey] = result
    return result
end

local function createDisplay(model, kind)
    if not model:IsA("Model") or DisplayRecords[model] then
        return
    end
    if model.Parent and model.Parent:IsA("Model") then
        return
    end
    local basePart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not basePart then
        return
    end
    local stale = basePart:FindFirstChild("Distance_Billboard")
    if stale then
        stale:Destroy()
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Distance_Billboard"
    billboard.Size = UDim2.new(0, 220, 0, 46)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.ResetOnSpawn = false
    billboard.Parent = basePart

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = kind == "entity" and Color3.new(1, 0.25, 0.25)
        or Color3.new(0.35, 1, 0.35)
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 18
    label.Text = displayName(model, kind)
    label.Parent = billboard

    DisplayRecords[model] = {
        kind = kind,
        base = basePart,
        billboard = billboard,
        label = label,
    }
end

local function clearDisplays(kind)
    for model, record in pairs(DisplayRecords) do
        if not kind or record.kind == kind then
            if record.billboard and record.billboard.Parent then
                record.billboard:Destroy()
            end
            DisplayRecords[model] = nil
        end
    end
end

local function scanFolder(folder, kind)
    if not folder then
        return
    end
    for _, descendant in ipairs(folder:GetDescendants()) do
        if descendant:IsA("Model") then
            createDisplay(descendant, kind)
        end
    end
end

local function scanDisplays()
    if EntityDisplay then
        scanFolder(Workspace:FindFirstChild("NPCS"), "entity")
    end
    if ItemDisplay then
        for _, folderName in ipairs({ "Puzzle", "PowerBox", "Party" }) do
            scanFolder(Workspace:FindFirstChild(folderName), "item")
        end
    end
end

local function updateDisplays()
    local root = currentRoot()
    if not root then
        return
    end
    for model, record in pairs(DisplayRecords) do
        if not model.Parent or not record.base.Parent or not record.billboard.Parent then
            if record.billboard and record.billboard.Parent then
                record.billboard:Destroy()
            end
            DisplayRecords[model] = nil
        else
            local distance = (root.Position - record.base.Position).Magnitude
            record.label.Text = string.format(
                "%s\n%.1f米",
                displayName(model, record.kind),
                distance
            )
        end
    end
end

local function startDisplayThread()
    if DisplayThread then
        return
    end
    DisplayThread = task.spawn(function()
        while not Stopped and (EntityDisplay or ItemDisplay) do
            scanDisplays()
            updateDisplays()
            task.wait(0.35)
        end
        DisplayThread = nil
    end)
end

--==========================================================================
-- 数据映射（实体 / 物品 / 任务目标分文件）
--==========================================================================
local DATA_BASE = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Data/M.E.G._Endless_Reality/"

local function fetchJson(name)
    local ok, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(DATA_BASE .. name, true))
    end)
    return ok and type(result) == "table" and result or nil
end

local function applyData(entities, items, objectives, puzzles)
    NameCache = {}
    if entities then
        DataCache.entityMappings = entities.entityMappings or {}
        DataCache.entityMappingsEn = entities.entityMappingsEn or {}
    end
    if items then
        DataCache.itemMappings = items.itemMappings or {}
        DataCache.itemMappingsEn = items.itemMappingsEn or {}
    end
    if objectives then
        DataCache.objectiveMappings = objectives.objectiveMappings or {}
        DataCache.objectiveMappingsEn = objectives.objectiveMappingsEn or {}
    end
    if puzzles then
        DataCache.puzzleMappings = puzzles.puzzleMappings or {}
        DataCache.puzzleMappingsEn = puzzles.puzzleMappingsEn or {}
        DataCache.puzzleObjects = puzzles.puzzleObjects or {}
    end
end

local function loadData()
    local entities = fetchJson("entities.json")
    local items = fetchJson("items.json")
    local objectives = fetchJson("objectives.json")
    local puzzles = fetchJson("puzzles.json")
    if entities or items or objectives or puzzles then
        applyData(entities, items, objectives, puzzles)
        return true
    end
    return false
end

local function taskTargetName(target)
    if not target then
        return nil
    end
    local source = target
    if target:IsA("ProximityPrompt") or target:IsA("ClickDetector") then
        source = target.Parent or target
    end
    if source:IsA("BasePart") and source.Parent and source.Parent:IsA("Model") then
        source = source.Parent
    end
    local chinese = MiniBlock and MiniBlock.Config and MiniBlock.Config.Language == "zh-cn"
    local puzzleMap = chinese and DataCache.puzzleMappings or DataCache.puzzleMappingsEn
    local node = source
    local themeKey = nil
    for _ = 1, 6 do
        if not node or node == Workspace then
            break
        end
        if resolveName(puzzleMap, node.Name) then
            themeKey = node.Name
            break
        end
        node = node.Parent
    end
    local name = source.Name
    local base = name:gsub("%d+$", "")
    if themeKey then
        local entry = DataCache.puzzleObjects[themeKey .. "|" .. name]
            or DataCache.puzzleObjects[themeKey .. "|" .. base]
        if not entry then
            for key, value in pairs(DataCache.puzzleObjects) do
                local theme, object = key:match("^(.-)|(.+)$")
                if theme and object
                    and normalizedName(theme) == normalizedName(themeKey)
                    and normalizedName(object) == normalizedName(name)
                then
                    entry = value
                    break
                end
            end
        end
        if entry then
            return chinese and entry["zh-cn"] or entry.en
        end
    end
    local maps = chinese
            and { DataCache.objectiveMappings, DataCache.itemMappings, DataCache.entityMappings }
        or { DataCache.objectiveMappingsEn, DataCache.itemMappingsEn, DataCache.entityMappingsEn }
    for _, map in ipairs(maps) do
        local resolved = resolveName(map, name) or resolveName(map, base)
        if resolved then
            return resolved
        end
    end
    return name
end

task.spawn(function()
    if not loadData() then
        notify("映射表加载失败，使用模型原名", false)
    end
end)

--==========================================================================
-- 传送
--==========================================================================
local function moveTo(position)
    local character = currentCharacter()
    if character and position then
        pcall(function()
            character:MoveTo(position + Vector3.new(0, 2, 0))
        end)
    end
end

local function teleportElevator()
    local elevators = Workspace:FindFirstChild("Elevators")
    local elevator = elevators and elevators:FindFirstChild("Level0Elevator")
    if not elevator then
        notify("电梯缺失", false)
        return
    end
    local targets = {
        elevator:FindFirstChild("SpawnPart"),
        elevator:FindFirstChild("SpawnLocation"),
        Workspace:FindFirstChild("SpawnLocation"),
    }
    local valid = {}
    for _, part in ipairs(targets) do
        if part and part:IsA("BasePart") then
            valid[#valid + 1] = part
        end
    end
    if #valid == 0 then
        notify("电梯缺失", false)
        return
    end
    local target = valid[math.random(1, #valid)]
    moveTo(target.Position)
    notify("已传送到电梯")
end

local function pressElevator()
    local elevators = Workspace:FindFirstChild("Elevators")
    local elevator = elevators and elevators:FindFirstChild("Level0Elevator")
    if elevator then
        for _, descendant in ipairs(elevator:GetDescendants()) do
            if descendant:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
                pcall(fireproximityprompt, descendant)
            elseif descendant:IsA("ClickDetector") and type(fireclickdetector) == "function" then
                pcall(fireclickdetector, descendant)
            end
        end
    end
    local open = ReplicatedStorage:FindFirstChild("OpenElevator")
    if open and open:IsA("RemoteEvent") then
        pcall(function()
            open:FireServer()
        end)
    end
    local root = currentRoot()
    local spawn = elevator and (elevator:FindFirstChild("SpawnPart") or elevator:FindFirstChild("SpawnLocation"))
    if root and spawn and type(firetouchinterest) == "function" then
        pcall(firetouchinterest, root, spawn, 0)
        task.wait(0.03)
        pcall(firetouchinterest, root, spawn, 1)
    end
end

local function finishTaskReturn()
    teleportElevator()
    task.wait(0.8)
    pressElevator()
    task.wait(0.8)
    notify("任务完成，已回梯")
end

local TargetRooms = {
    ["出口传送"] = "ExitTeleport",
    ["摊位桌子"] = "BoothTables",
    ["摊位本体"] = "Booths",
    ["电视目标"] = "tv",
    ["钥匙抓取"] = "KeyGrabber",
    ["恐龙玩偶"] = "DinosaurPlush",
    ["任务交付"] = "DropOffPoint",
    ["钥匙读卡"] = "KeycardScanner",
}

local TargetAliases = {
    ExitTeleport = { "ExitTeleport", "ExitTeleportPoint", "Exit" },
    BoothTables = { "BoothTables", "BoothTable", "Tables" },
    Booths = { "Booths", "Booth" },
    tv = { "tv", "TV", "Television" },
    KeyGrabber = { "KeyGrabber", "KeyGrab" },
    DinosaurPlush = { "DinosaurPlush", "PlushDino", "DinoPlush" },
    DropOffPoint = { "DropOffPoint", "DropOff", "TaskPoint" },
    KeycardScanner = { "KeycardScanner", "CardScanner", "Scanner" },
}

local function targetMatches(name, targetName)
    local normalized = normalizedName(name)
    for _, alias in ipairs(TargetAliases[targetName] or { targetName }) do
        if normalized == normalizedName(alias) then
            return true
        end
    end
    return false
end

local function targetPartPosition(target)
    local part = targetPart(target)
    return part and part.Position or nil
end

local function findInRoot(root, targetName)
    if not root then
        return {}
    end
    local found = {}
    for _, descendant in ipairs(root:GetDescendants()) do
        if targetMatches(descendant.Name, targetName) then
            found[#found + 1] = descendant
        end
    end
    if #found == 0 then
        for _, descendant in ipairs(root:GetDescendants()) do
            local normalized = normalizedName(descendant.Name)
            for _, alias in ipairs(TargetAliases[targetName] or { targetName }) do
                if normalized:find(normalizedName(alias), 1, true) then
                    found[#found + 1] = descendant
                    break
                end
            end
        end
    end
    return found
end

local function findRoomTarget(targetName)
    local rooms = Workspace:FindFirstChild("Rooms")
    local found = findInRoot(rooms, targetName)
    if #found == 0 then
        found = findInRoot(Workspace, targetName)
    end
    return found[math.random(1, #found)], #found
end

local function teleportTarget(targetName)
    local target, count = findRoomTarget(targetName)
    if not target then
        notify("目标缺失: " .. targetName, false)
        return
    end
    local position = targetPartPosition(target)
    if not position then
        notify("位置缺失: " .. targetName, false)
        return
    end
    moveTo(position)
    notify("已传送: " .. targetName .. " (" .. tostring(count) .. ")")
end

--==========================================================================
-- 层级事件
--==========================================================================
local SelectCooldown = 0

local function fireEvent(name)
    local events = ReplicatedStorage:FindFirstChild("Events")
    local event = events and events:FindFirstChild(name)
    if event and event:IsA("RemoteEvent") then
        event:FireServer()
        return true
    end
    return false
end

local function chooseOption(index)
    if os.clock() < SelectCooldown then
        notify("操作太快，请稍等", false)
        return
    end
    SelectCooldown = os.clock() + 2
    fireEvent("GradeStuff")
    fireEvent("LevelPickEvent")
    fireEvent("LevelOpt" .. tostring(index) .. "Picked")
    notify("方案" .. tostring(index))
end

local function chooseRandom()
    chooseOption(math.random(1, 3))
end

--==========================================================================
-- 实体靠近提示
--==========================================================================
local EntityAlert = false
local AlertDistance = 30
local NearestEntity = nil
local NearestDistance = nil
local LastAlertModel = nil
local LastAlertAt = 0
local NextAlertScan = 0

local function nearestEntity()
    local root = currentRoot()
    local folder = Workspace:FindFirstChild("NPCS")
    if not root or not folder then
        return nil, nil
    end
    local best, bestDistance
    for _, descendant in ipairs(folder:GetDescendants()) do
        if descendant:IsA("Model") and not (descendant.Parent and descendant.Parent:IsA("Model")) then
            local part = targetPart(descendant)
            if part then
                local distance = (root.Position - part.Position).Magnitude
                if not bestDistance or distance < bestDistance then
                    best, bestDistance = descendant, distance
                end
            end
        end
    end
    return best, bestDistance
end

function nearestSummary()
    if not EntityAlert then
        return "-"
    end
    if NearestEntity and NearestDistance then
        return string.format("%s %.0f米", displayName(NearestEntity, "entity"), NearestDistance)
    end
    return "安全"
end

local function updateEntityAlert()
    if not EntityAlert or Stopped then
        NearestEntity, NearestDistance = nil, nil
        return
    end
    local now = os.clock()
    if now < NextAlertScan then
        return
    end
    NextAlertScan = now + 0.4
    local model, distance = nearestEntity()
    NearestEntity, NearestDistance = model, distance
    if model and distance and distance <= AlertDistance then
        if model ~= LastAlertModel or now - LastAlertAt > 6 then
            LastAlertModel = model
            LastAlertAt = now
            notify(string.format("实体靠近: %s (%.0f米)", displayName(model, "entity"), distance), false)
        end
    elseif LastAlertModel and (not model or (distance and distance > AlertDistance + 8)) then
        LastAlertModel = nil
    end
end

--==========================================================================
-- 自动任务辅助
--==========================================================================
local AutoTask = false
local AutoReturn = true
local MainMenu = nil

local function findControl(name)
    if not MainMenu then
        return nil
    end
    if MainMenu.controls and MainMenu.controls[name] then
        return MainMenu.controls[name]
    end
    for _, child in pairs(MainMenu.children or {}) do
        if child.controls and child.controls[name] then
            return child.controls[name]
        end
    end
    return nil
end
local TaskThread = nil

local function taskData()
    local objectives = ReplicatedStorage:FindFirstChild("Objectives")
    local task = objectives and objectives:FindFirstChild("TaskText1")
    if not task then
        return nil
    end
    local object = task:FindFirstChild("Obj1")
    local value = task:FindFirstChild("Val1")
    local complete = task:FindFirstChild("Complete")
    local definition = object and object.Value or nil
    local target = definition
    local finalValue = nil
    if definition then
        local final = definition:FindFirstChild("FinalVal")
        finalValue = final and final.Value or nil
        local nested = definition:FindFirstChild("Obj1")
        if nested and nested:IsA("ObjectValue") and nested.Value then
            target = nested.Value
        end
    end
    if target and finalValue == nil then
        local final = target:FindFirstChild("FinalVal")
        finalValue = final and final.Value or nil
    end
    local progress = value and tostring(value.Value) or "?"
    if finalValue ~= nil then
        progress = progress .. "/" .. tostring(finalValue)
    end
    return {
        task = task,
        text = tostring(task.Value or ""),
        target = target,
        targetName = taskTargetName(target),
        progress = progress,
        complete = complete and complete.Value == true,
    }
end

function taskSummary()
    local data = taskData()
    if not data then
        return "-"
    end
    return data.text
        .. " "
        .. data.progress
        .. (data.targetName and (" → " .. data.targetName) or "")
end

function targetPart(target)
    if not target then
        return nil
    end
    if target:IsA("BasePart") then
        return target
    end
    if target:IsA("Model") then
        return target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
    end
    if target:IsA("Attachment") and target.Parent and target.Parent:IsA("BasePart") then
        return target.Parent
    end
    if target:IsA("ProximityPrompt") or target:IsA("ClickDetector") then
        return target.Parent and target.Parent:IsA("BasePart") and target.Parent or nil
    end
    return target:FindFirstChildWhichIsA("BasePart", true)
end

local function triggerTarget(target)
    if not target then
        return
    end
    local root = currentRoot()
    local firePrompt = fireproximityprompt
    local fireTouch = firetouchinterest
    local fireClick = fireclickdetector
    if target:IsA("ProximityPrompt") and type(firePrompt) == "function" then
        pcall(firePrompt, target)
    elseif target:IsA("ClickDetector") and type(fireClick) == "function" then
        pcall(fireClick, target)
    end
    local directPart = targetPart(target)
    if directPart and root and type(fireTouch) == "function" then
        pcall(fireTouch, root, directPart, 0)
        task.wait(0.03)
        pcall(fireTouch, root, directPart, 1)
    end
    for _, descendant in ipairs(target:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") and type(firePrompt) == "function" then
            pcall(firePrompt, descendant)
        elseif descendant:IsA("BasePart") and root and type(fireTouch) == "function" then
            pcall(fireTouch, root, descendant, 0)
            task.wait(0.03)
            pcall(fireTouch, root, descendant, 1)
        end
    end
end

local function startAutoTask()
    if TaskThread then
        return
    end
    TaskThread = task.spawn(function()
        local announced = false
        while AutoTask and not Stopped do
            local data = taskData()
            if not data then
                notify("未找到任务数据", false)
                break
            end
            if data.complete then
                notify("任务已完成: " .. data.text)
                if AutoReturn then
                    finishTaskReturn()
                end
                break
            end
            local part = targetPart(data.target)
            local root = currentRoot()
            if part and root then
                local distance = (root.Position - part.Position).Magnitude
                if distance > 10 then
                    local character = currentCharacter()
                    if character then
                        pcall(function()
                            character:MoveTo(part.Position + Vector3.new(0, 3, 0))
                        end)
                    end
                    announced = false
                else
                    triggerTarget(data.target)
                    if not announced then
                        notify("任务辅助: " .. data.text)
                        announced = true
                    end
                end
            elseif not announced then
                notify("目标缺失", false)
                announced = true
            end
            task.wait(0.65)
        end
        AutoTask = false
        TaskThread = nil
        local control = findControl("自动任务辅助")
        if control then
            pcall(control.Set, control, false)
        end
        syncCapsule()
    end)
end

--==========================================================================
-- 任务目标下拉
--==========================================================================
local TargetOptionEntries = {}

local TargetScanCache, TargetScanAt = nil, 0

local function scanTargetCounts(root, counts)
    if not root then
        return
    end
    for _, descendant in ipairs(root:GetDescendants()) do
        for _, targetName in pairs(TargetRooms) do
            if targetMatches(descendant.Name, targetName) then
                counts[targetName] = (counts[targetName] or 0) + 1
            end
        end
    end
end

local function targetCounts()
    local now = os.clock()
    if TargetScanCache and now - TargetScanAt < 3 then
        return TargetScanCache
    end
    local counts = {}
    local rooms = Workspace:FindFirstChild("Rooms")
    scanTargetCounts(rooms, counts)
    if not next(counts) then
        scanTargetCounts(Workspace, counts)
    end
    TargetScanCache, TargetScanAt = counts, now
    return counts
end

local function currentTargetOptions()
    TargetOptionEntries = {}
    local options = {}
    local counts = targetCounts()
    for label, targetName in pairs(TargetRooms) do
        if (counts[targetName] or 0) > 0 then
            options[#options + 1] = label
            TargetOptionEntries[label] = { targetName = targetName }
        end
    end
    local data = taskData()
    if data and data.target then
        options[#options + 1] = "任务目标"
        TargetOptionEntries["任务目标"] = { object = data.target }
    end
    if #options == 0 then
        options[1] = "暂无目标"
    end
    return options
end

local function teleportSelected(label)
    local entry = TargetOptionEntries[label]
    if not entry then
        notify("目标缺失", false)
        return
    end
    if entry.object then
        local position = targetPartPosition(entry.object)
        if position then
            moveTo(position)
            notify("已传送: " .. (taskTargetName(entry.object) or "任务目标"))
        else
            notify("位置缺失", false)
        end
        return
    end
    teleportTarget(entry.targetName)
end

--==========================================================================
-- UI
--==========================================================================
local function buildUi()
    if not MiniBlock then
        return
    end
    pcall(function()
        MiniBlock:UseConfig("MEGEndless_" .. tostring(game.PlaceId), { Load = true, Save = true })
    end)

    local options = {
        { Name = "通用功能", Type = "label" },
        {
            Name = "夜视功能",
            Type = "toggle",
            Status = false,
            Default = NightVision,
            Icon = "lucide:moon",
            Callback = function(value)
                NightVision = value == true
                applyNightVision()
                notify("夜视: " .. (NightVision and "开启" or "关闭"))
            end,
        },
        {
            Name = "手动伽马",
            Type = "toggle",
            Status = false,
            Default = ManualGamma,
            Icon = "lucide:sun-medium",
            Callback = function(value)
                ManualGamma = value == true
                applyManualGamma()
                notify("手动伽马: " .. (ManualGamma and "开启" or "关闭"))
            end,
        },
        {
            Name = "伽马数值",
            Type = "input",
            Icon = "lucide:sliders-horizontal",
            Placeholder = "-1 到 1",
            Default = tostring(GammaValue),
            Callback = function(value)
                GammaValue = math.clamp(tonumber(value) or 0.8, -1, 1)
                applyManualGamma()
                notify("伽马数值: " .. tostring(GammaValue))
            end,
        },
        {
            Name = "自由镜头",
            Type = "toggle",
            Status = false,
            Default = FreeCamera,
            Icon = "lucide:camera",
            Callback = function(value)
                setFreeCamera(value == true)
                notify("自由镜头: " .. (FreeCamera and "开启" or "关闭"))
            end,
        },
        {
            Name = "镜头距离",
            Type = "input",
            Icon = "lucide:zoom-in",
            Placeholder = "默认 32",
            Default = tostring(CameraZoom),
            Callback = function(value)
                CameraZoom = math.clamp(tonumber(value) or 32, 4, 400)
                applyFreeCamera()
                notify("镜头距离: " .. tostring(CameraZoom))
            end,
        },
        {
            Name = "移动速度",
            Type = "input",
            Icon = "lucide:gauge",
            Placeholder = "0 - 1000",
            Default = tostring(WalkSpeed),
            Callback = function(value)
                setWalkSpeed(value)
                syncCapsule()
                notify("移动速度: " .. tostring(WalkSpeed))
            end,
        },
        {
            Name = "取消长按交互",
            Type = "toggle",
            Status = false,
            Default = PromptHoldDisabled,
            Icon = "lucide:hand",
            Callback = function(value)
                PromptHoldDisabled = value == true
                if PromptHoldDisabled then
                    refreshPrompts()
                else
                    restorePrompts()
                end
                notify("长按交互: " .. (PromptHoldDisabled and "取消" or "恢复"))
            end,
        },
        { Name = "显示功能", Type = "label" },
        {
            Name = "实体显示",
            Type = "toggle",
            Status = false,
            Default = EntityDisplay,
            Icon = "lucide:eye",
            Callback = function(value)
                EntityDisplay = value == true
                if EntityDisplay then
                    startDisplayThread()
                else
                    clearDisplays("entity")
                end
                syncCapsule()
            end,
        },
        {
            Name = "实体靠近提示",
            Type = "toggle",
            Status = false,
            Default = EntityAlert,
            Icon = "lucide:radar",
            Callback = function(value)
                EntityAlert = value == true
                LastAlertModel, LastAlertAt = nil, 0
                NextAlertScan = 0
                syncCapsule()
                notify("靠近提示: " .. (EntityAlert and "开启" or "关闭"))
            end,
        },
        {
            Name = "提示距离",
            Type = "input",
            Icon = "lucide:ruler",
            Placeholder = "默认 30",
            Default = tostring(AlertDistance),
            Callback = function(value)
                AlertDistance = math.clamp(tonumber(value) or 30, 5, 200)
                notify("提示距离: " .. tostring(AlertDistance))
            end,
        },
        {
            Name = "目标显示",
            Type = "toggle",
            Status = false,
            Default = ItemDisplay,
            Icon = "lucide:target",
            Callback = function(value)
                ItemDisplay = value == true
                if ItemDisplay then
                    startDisplayThread()
                else
                    clearDisplays("item")
                end
                syncCapsule()
            end,
        },
        {
            Name = "清除显示",
            Type = "button",
            Icon = "lucide:eraser",
            Callback = function()
                EntityDisplay, ItemDisplay = false, false
                clearDisplays(nil)
                syncCapsule()
                notify("已清除显示")
            end,
        },
        { Name = "层级功能", Type = "label" },
        {
            Name = "完成回梯",
            Type = "toggle",
            Status = false,
            Default = AutoReturn,
            Icon = "lucide:elevator",
            Callback = function(value)
                AutoReturn = value == true
                notify("完成回梯: " .. (AutoReturn and "开启" or "关闭"))
            end,
        },
        {
            Name = "自动任务辅助",
            Type = "toggle",
            Status = false,
            Default = AutoTask,
            Icon = "lucide:bot",
            Callback = function(value)
                AutoTask = value == true
                if AutoTask then
                    startAutoTask()
                end
                syncCapsule()
                notify("自动任务: " .. (AutoTask and "开启" or "关闭"))
            end,
        },
        {
            Name = "刷新任务",
            Type = "button",
            Icon = "lucide:check",
            Callback = function()
                fireEvent("GradeStuff")
                fireEvent("LevelPickEvent")
                notify("任务刷新")
            end,
        },
        {
            Name = "自动选层",
            Type = "button",
            Icon = "lucide:dice-5",
            Callback = chooseRandom,
        },
        {
            Name = "方案一",
            Type = "button",
            Icon = "lucide:door-open",
            Callback = function()
                chooseOption(1)
            end,
        },
        {
            Name = "方案二",
            Type = "button",
            Icon = "lucide:door-open",
            Callback = function()
                chooseOption(2)
            end,
        },
        {
            Name = "方案三",
            Type = "button",
            Icon = "lucide:door-open",
            Callback = function()
                chooseOption(3)
            end,
        },
        {
            Name = "死亡测试",
            Type = "button",
            Icon = "lucide:skull",
            Callback = function()
                local character = currentCharacter()
                local deathEvent = character and character:FindFirstChild("DeathEvent")
                if deathEvent and deathEvent:IsA("RemoteEvent") then
                    deathEvent:FireServer()
                else
                    notify("DeathEvent 不可用", false)
                end
            end,
        },
        { Name = "传送功能", Type = "label" },
        {
            Name = "传送电梯",
            Type = "button",
            Icon = "lucide:elevator",
            Callback = teleportElevator,
        },
        {
            Name = "目标选择",
            Type = "dropdown",
            Icon = "lucide:map-pin",
            Options = function()
                return currentTargetOptions()
            end,
            Callback = teleportSelected,
        },
        {
            Name = "回梯结束",
            Type = "button",
            Icon = "lucide:door-closed",
            Callback = finishTaskReturn,
        },
        {
            Name = "刷新目标",
            Type = "button",
            Icon = "lucide:refresh",
            Callback = function()
                TargetScanCache, TargetScanAt = nil, 0
                local control = findControl("目标选择")
                if control and control.RefreshOptions then
                    control:RefreshOptions()
                end
                notify("目标已刷新")
            end,
        },
    }

    options[#options + 1] = { Name = "数据提示", Type = "label" }
    options[#options + 1] = {
        Name = "重载映射",
        Type = "button",
        Icon = "lucide:refresh",
        Callback = function()
            task.spawn(function()
                if loadData() then
                    notify("映射表已更新")
                else
                    notify("映射表加载失败", false)
                end
            end)
        end,
    }

    local groupInfo = {
        ["通用功能"] = { "通用设置", "lucide:settings-2" },
        ["显示功能"] = { "显示设置", "lucide:eye" },
        ["层级功能"] = { "任务设置", "lucide:list-checks" },
        ["传送功能"] = { "传送设置", "lucide:map-pin" },
        ["数据提示"] = { "数据设置", "lucide:database" },
    }
    local groups = {}
    local current
    for _, option in ipairs(options) do
        if option.Type == "label" then
            local info = groupInfo[option.Name] or { "其他设置", "lucide:folder" }
            current = {
                Name = info[1],
                Type = "submenu",
                Icon = info[2],
                Options = {},
            }
            groups[#groups + 1] = current
        elseif current then
            current.Options[#current.Options + 1] = option
        end
    end
    options = groups

    local menu = MiniBlock:Menu("M.E.G. 无尽现实", options, { Icon = "lucide:building-2" })
    MainMenu = menu
    syncCapsule()
end

pcall(buildUi)

--==========================================================================
-- 主循环
--==========================================================================
task.spawn(function()
    while not Stopped do
        if NightVision then
            applyNightVision()
        end
        if ManualGamma then
            applyManualGamma()
        end
        if FreeCamera then
            applyFreeCamera()
        end
        updateEntityAlert()
        local humanoid = currentHumanoid()
        if humanoid then
            pcall(function()
                humanoid.WalkSpeed = WalkSpeed
            end)
        end
        task.wait(0.2)
    end
end)

Environment.__MEGEndlessState = {
    stop = function()
        Stopped = true
        NightVision = false
        applyNightVision()
        ManualGamma = false
        applyManualGamma()
        if GammaEffect then
            GammaEffect:Destroy()
            GammaEffect = nil
        end
        setFreeCamera(false)
        WalkSpeed = 16
        setWalkSpeed(16)
        PromptHoldDisabled = false
        restorePrompts()
        if PromptAddedConnection then
            PromptAddedConnection:Disconnect()
            PromptAddedConnection = nil
        end
        if PromptHoldConnection then
            PromptHoldConnection:Disconnect()
            PromptHoldConnection = nil
        end
        AutoTask = false
        EntityAlert = false
        NearestEntity, NearestDistance = nil, nil
        EntityDisplay, ItemDisplay = false, false
        clearDisplays(nil)
        if MiniBlock then
            pcall(MiniBlock.Destroy, MiniBlock)
        end
    end,
}

if type(MiniBlock) == "table" and type(MiniBlock.Notify) == "function" then
    notify("脚本已加载")
else
    notify("MiniBlock 加载失败，核心功能仍会运行", false)
end
