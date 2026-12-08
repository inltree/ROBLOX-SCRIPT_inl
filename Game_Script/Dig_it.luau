--!nocheck
--[[
    Dig it · MiniBlock 重构版
    · 自动滑块 / 自动挖掘 / 自动创建堆
    · Ronk、坠落星、外星人、危险物清理
    · 全部 RemoteEvents / RemoteFunctions 按类别分窗口
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local okVirtual, VirtualInputManager = pcall(function()
    return game:GetService("VirtualInputManager")
end)

local function getEnv()
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then
            return value
        end
    end
    return _G
end

local env = getEnv()
if env and env.DigItState and type(env.DigItState.cleanup) == "function" then
    pcall(env.DigItState.cleanup)
end

--==========================================================================
-- MiniBlock
--==========================================================================
local MINIBLOCK_URL = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
local MINIBLOCK_LOCAL = { "MiniBlock/MiniBlock.lua", "MiniBlock/loader/MiniBlock.lua" }

local function loadMiniBlock()
    local env = getEnv()
    if env and type(env.MiniBlock) == "table" and type(env.MiniBlock.Menu) == "function" then
        return env.MiniBlock
    end

    local function run(source, label)
        if type(source) ~= "string" or source == "" or type(loadstring) ~= "function" then
            return nil
        end
        local ok, chunk = pcall(loadstring, source, "@" .. label)
        if not ok or type(chunk) ~= "function" then
            return nil
        end
        local ran, library = pcall(chunk)
        if ran and type(library) == "table" and type(library.Menu) == "function" then
            return library
        end
        return nil
    end

    if type(readfile) == "function" then
        for _, path in ipairs(MINIBLOCK_LOCAL) do
            local ok, source = pcall(readfile, path)
            if ok then
                local library = run(source, path)
                if library then
                    return library
                end
            end
        end
    end

    if type(game.HttpGet) == "function" then
        local ok, source = pcall(function()
            return game:HttpGet(MINIBLOCK_URL .. "?t=" .. tostring(os.time()))
        end)
        if ok then
            return run(source, "MiniBlock.luau")
        end
    end
    return nil
end

local MiniBlock = loadMiniBlock()
if not MiniBlock then
    warn("[DigIt] MiniBlock 加载失败")
    return
end

--==========================================================================
-- 基础
--==========================================================================
local okInfo, productInfo = pcall(function()
    return MarketplaceService:GetProductInfo(game.PlaceId)
end)
local gameName = okInfo and productInfo and productInfo.Name or "Dig it"

local function notify(message, good)
    print(("[DigIt] %s"):format(tostring(message)))
    if type(MiniBlock.Notify) == "function" then
        pcall(MiniBlock.Notify, MiniBlock, "挖掘它", tostring(message), good ~= false, {
            Icon = good == false and "lucide:warning" or "lucide:check",
        })
    end
end

local function findFolder(name)
    local direct = ReplicatedStorage:FindFirstChild(name)
    if direct then
        return direct
    end
    local ok, found = pcall(function()
        return ReplicatedStorage:WaitForChild(name, 8)
    end)
    if ok and found then
        return found
    end
    local source = ReplicatedStorage:FindFirstChild("Source")
    local network = source and source:FindFirstChild("Network")
    return network and network:FindFirstChild(name) or nil
end

local remoteEvents = findFolder("RemoteEvents")
local remoteFunctions = findFolder("RemoteFunctions")

-- 只保留客户端实际调用的远程，去掉服务端下行/UI 专用
local USEFUL_EVENTS = {
    ["AbandonQuest"] = true, ["Boat"] = true, ["BuyGacha"] = true, ["BuyTwelveIslandEnchantment"] = true,
    ["ClaimDailyQuest"] = true, ["ClaimDailyReward"] = true, ["ClaimLoyaltyReward"] = true, ["ClaimRetroactivePetReward"] = true,
    ["ClaimTutorialEgg"] = true, ["ClaimVoucher"] = true, ["ClaimWeeklyQuest"] = true, ["ClaimWeeklyReward"] = true,
    ["ClientFinishedLoading"] = true, ["DeleteItem"] = true, ["DepositGoo"] = true, ["DepositIngredients"] = true,
    ["DepositIntoGacha"] = true, ["DepositRocketPart"] = true, ["Developer"] = true, ["Dialog"] = true,
    ["DigRonk"] = true, ["Digging"] = true, ["DoShovelActionSpot"] = true, ["EquipEmote"] = true,
    ["EquipEquipment"] = true, ["EquipPet"] = true, ["EquipTitle"] = true, ["ExportPlayerData"] = true,
    ["GachaBoxWitnessed"] = true, ["Gandolf"] = true, ["GiveGift"] = true, ["GreekLabyrinth"] = true,
    ["Inventory"] = true, ["IsInWater"] = true, ["Kraken"] = true, ["Location"] = true,
    ["LocationAdorneeEntered"] = true, ["Magnetar"] = true, ["MarkChangelogAsSeen"] = true, ["Merchant"] = true,
    ["Mount"] = true, ["OpenGachaBox"] = true, ["OpenMagnetBox"] = true, ["PlayEmote"] = true,
    ["Player"] = true, ["PlayerRequest_ActivateQuestTrigger"] = true, ["PlayerRequest_ActivateSuspiciousBox"] = true, ["PlayerRequest_FinishGrapple"] = true,
    ["PlayerRequest_HitObjectWithSnowball"] = true, ["PlayerRequest_PlayMusicNote"] = true, ["PlayerRequest_TradeMagnetBoxToBalwin"] = true, ["ReportClientTime"] = true,
    ["RequestDailyReward"] = true, ["Ridley"] = true, ["RocketLaunched"] = true, ["RotateCavern"] = true,
    ["SeenShovelPurchasableNotification"] = true, ["SetLocatingQuest"] = true, ["SetSkippingTarget"] = true, ["ShovelProgressOpen"] = true,
    ["StartQuest"] = true, ["StompOn"] = true, ["SwapItems"] = true, ["SyncSettings"] = true,
    ["TogglePin"] = true, ["ToggleShovelFavorite"] = true, ["Treasure"] = true, ["TriggerDepositSpot"] = true,
    ["TryToBuyEgg"] = true, ["TryToBuyFromLimitedStockShop"] = true, ["TryToBuyGooGacha"] = true, ["TryToCraft"] = true,
    ["TryToDepositPetMilestone"] = true, ["TryToLevelUpPet"] = true, ["TryToRollPetAbility"] = true, ["Tutorial"] = true,
    ["TutorialEscapedDialog"] = true, ["UnequipEquipment"] = true, ["UpdateFriendCount"] = true, ["UpdateSheetValues"] = true,
    ["UseConsumableBoost"] = true, ["UseEventVoucher"] = true, ["UseLootPit"] = true, ["UsePetTreat"] = true,
    ["UseTeleportPrompt"] = true, ["UseTeleporterTool"] = true, ["UseWeatherVoucher"] = true, ["UseWhirlpool"] = true,
    ["WithdrawFromPet"] = true,
}

local USEFUL_FUNCS = {
    ["Codes"] = true, ["Dialog"] = true, ["Digging"] = true, ["GetCraftingRecipe"] = true,
    ["GetGachaLootTable"] = true, ["GetLimitedStock"] = true, ["GetWeekRewards"] = true, ["LootPit"] = true,
    ["Moderation"] = true, ["MolePit"] = true, ["Party"] = true, ["Player"] = true,
    ["Quest"] = true, ["Relica"] = true, ["RequestAsset"] = true, ["RequestProfileData"] = true,
    ["RequestServerTime"] = true, ["Ronks"] = true, ["Shop"] = true, ["ShowStarterPack"] = true,
    ["SolarShovel"] = true, ["Teleporting"] = true, ["TimeRewards"] = true, ["Trading"] = true,
    ["Treasure"] = true, ["Volkayno"] = true,
}

local function getRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function teleportTo(part, offsetY)
    local root = getRoot()
    if root and part then
        pcall(function()
            root.CFrame = part.CFrame + Vector3.new(0, offsetY or 0, 0)
        end)
    end
end

local function nearestPart(container, predicate)
    local root = getRoot()
    if not root or not container then
        return nil
    end
    local best, bestDistance = nil, math.huge
    for _, child in ipairs(container:GetChildren()) do
        if predicate(child) then
            local part = child:FindFirstChild("HumanoidRootPart")
                or child.PrimaryPart
                or child:FindFirstChild("Body")
                or child:FindFirstChildWhichIsA("BasePart", true)
            if part then
                local distance = (root.Position - part.Position).Magnitude
                if distance < bestDistance then
                    best, bestDistance = part, distance
                end
            end
        end
    end
    return best, bestDistance
end

--==========================================================================
-- 任务循环
--==========================================================================
local FLAGS = {}
local TASKS = {}
local DIG_RANGE = 15

local function stop(key)
    FLAGS[key] = false
    local thread = TASKS[key]
    if thread then
        pcall(task.cancel, thread)
    end
    TASKS[key] = nil
end

local function start(key, fn, interval)
    stop(key)
    FLAGS[key] = true
    TASKS[key] = task.spawn(function()
        while FLAGS[key] do
            local ok, err = pcall(fn)
            if not ok then
                warn(("[DigIt] %s: %s"):format(key, tostring(err)))
                FLAGS[key] = false
                break
            end
            task.wait(interval)
        end
    end)
end

local function stopAll()
    local keys = {}
    for key in pairs(TASKS) do
        keys[#keys + 1] = key
    end
    for _, key in ipairs(keys) do
        stop(key)
    end
end

--==========================================================================
-- 自动滑块
--==========================================================================
local sliderConnection

local function alignCursor(cursor, area)
    local areaCenter = area.AbsolutePosition.X + area.AbsoluteSize.X / 2
    local cursorCenter = cursor.AbsolutePosition.X + cursor.AbsoluteSize.X / 2
    local delta = areaCenter - cursorCenter
    if math.abs(delta) < 1 then
        return
    end
    cursor.Position = UDim2.new(
        cursor.Position.X.Scale,
        cursor.Position.X.Offset + delta,
        cursor.Position.Y.Scale,
        cursor.Position.Y.Offset
    )
end

local function setSlider(enabled)
    FLAGS.slider = enabled
    if sliderConnection then
        sliderConnection:Disconnect()
        sliderConnection = nil
    end
    if not enabled then
        return
    end
    sliderConnection = RunService.Heartbeat:Connect(function()
        if not FLAGS.slider then
            return
        end
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        local main = playerGui and playerGui:FindFirstChild("Main")
        local mini = main and main:FindFirstChild("DigMinigame")
        local cursor = mini and mini:FindFirstChild("Cursor")
        local area = mini and mini:FindFirstChild("Area")
        if cursor and area then
            pcall(alignCursor, cursor, area)
        end
    end)
end

--==========================================================================
-- 自动挖掘 / 创建矿堆
--==========================================================================
local function nearestPile()
    local root = getRoot()
    local folder = Workspace:FindFirstChild("TreasurePiles")
    if not root or not folder then
        return nil
    end
    local best, bestDistance = nil, DIG_RANGE
    for _, pile in ipairs(folder:GetChildren()) do
        if pile:IsA("Model") then
            local part = pile:FindFirstChild("DigTarget") or pile:FindFirstChild("Body")
                or pile:FindFirstChildWhichIsA("BasePart", true)
            if part then
                local distance = (root.Position - part.Position).Magnitude
                if distance < bestDistance then
                    best, bestDistance = pile, distance
                end
            end
        end
    end
    return best
end

local function digTick()
    local pile = nearestPile()
    local digging = remoteFunctions and remoteFunctions:FindFirstChild("Digging")
    if not (pile and digging) then
        return
    end
    local index = tonumber(pile.Name) or pile.Name
    pcall(function()
        digging:InvokeServer({ Command = "DigPile", TargetPileIndex = index })
    end)
end

local function pileTick()
    local digging = remoteFunctions and remoteFunctions:FindFirstChild("Digging")
    if not digging then
        return
    end
    pcall(function()
        digging:InvokeServer({ Command = "CreatePile" })
    end)
end

--==========================================================================
-- 狩猎
--==========================================================================
local function ronkTick()
    local folder = Workspace:FindFirstChild("_Ronks")
    local part = nearestPart(folder, function(child)
        return child:IsA("Model")
    end)
    if part then
        teleportTo(part, 3)
    end
end

local function starTick()
    local particles = Workspace:FindFirstChild("Particles")
    local star = particles and particles:FindFirstChild("StarLightEffect")
    if not star then
        return
    end
    local part = star:FindFirstChild("BeamBase") or star:FindFirstChildWhichIsA("BasePart", true)
    if part then
        teleportTo(part, 0)
    end
end

local lastGooCheck = 0

local function alienTick()
    local alien = Workspace:FindFirstChild("Alien", true)
    if alien and alien:IsA("Model") then
        local part = alien:FindFirstChild("HumanoidRootPart")
            or alien.PrimaryPart
            or alien:FindFirstChildWhichIsA("BasePart", true)
        if part then
            teleportTo(part, 9)
        end
    end

    if os.clock() - lastGooCheck > 5 then
        lastGooCheck = os.clock()
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local goo = backpack and backpack:FindFirstChild("Alien Goo")
        local deposit = remoteEvents and remoteEvents:FindFirstChild("DepositGoo")
        if goo and deposit then
            pcall(function()
                deposit:FireServer()
            end)
        end
    end
end

local lastClean = 0

local function cleanDanger()
    if os.clock() - lastClean < 2 then
        return
    end
    lastClean = os.clock()

    local map = Workspace:FindFirstChild("Map")
    local islands = map and map:FindFirstChild("Islands")
    local cave = islands and islands:FindFirstChild("Ridley's Cave")
    if cave then
        for _, child in ipairs(cave:GetChildren()) do
            local hasTouch, hasTexture = false, false
            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant.Name == "TouchInterest" then
                    hasTouch = true
                elseif descendant.Name == "Texture" then
                    hasTexture = true
                end
                if hasTouch and hasTexture then
                    break
                end
            end
            if hasTouch and hasTexture then
                pcall(function()
                    child:Destroy()
                end)
            end
        end
    end

    local camera = Workspace:FindFirstChild("Camera")
    local acid = camera and camera:FindFirstChild("AcidPool")
    if acid then
        pcall(function()
            acid:Destroy()
        end)
    end
end

--==========================================================================
-- 岛屿传送
--==========================================================================
local function findIslandPart(island)
    local waypoints = island:FindFirstChild("Waypoints")
    if waypoints then
        for _, point in ipairs(waypoints:GetChildren()) do
            local base = point:FindFirstChild("Base") or point:FindFirstChildWhichIsA("BasePart", true)
            if base then
                return base
            end
        end
    end
    local named = island:FindFirstChild(island.Name .. "Waypoint")
    if named then
        return named:FindFirstChild("Base") or named:FindFirstChildWhichIsA("BasePart", true)
    end
    for _, name in ipairs({ "LocationSpawn", "Spawn", "TutorialSpawn" }) do
        local spawn = island:FindFirstChild(name, true)
        if spawn then
            local part = spawn:IsA("BasePart") and spawn or spawn:FindFirstChildWhichIsA("BasePart", true)
            if part then
                return part
            end
        end
    end
    return island:FindFirstChildWhichIsA("BasePart", true)
end

local function teleportIsland(island)
    local part = findIslandPart(island)
    if not part then
        notify(("未找到 %s 传送点"):format(island.Name), false)
        return
    end
    teleportTo(part, 5)
    notify(("已传送 %s"):format(island.Name))
end

local function buildIslandOptions()
    local map = Workspace:FindFirstChild("Map")
    local islands = map and map:FindFirstChild("Islands")
    if not islands then
        return { { Name = "未找到岛屿", Type = "label" } }
    end
    local options = {}
    for _, island in ipairs(islands:GetChildren()) do
        if island:IsA("Folder") or island:IsA("Model") then
            options[#options + 1] = {
                Name = island.Name,
                Type = "button",
                Callback = function()
                    task.spawn(teleportIsland, island)
                end,
            }
        end
    end
    table.sort(options, function(a, b)
        return a.Name < b.Name
    end)
    return options
end

--==========================================================================
-- 远程商店
--==========================================================================
local SHOP_NAME = ""
local SHOP_TYPE = "Shovel"

local function shopRequest(payload)
    local shop = remoteFunctions and remoteFunctions:FindFirstChild("Shop")
    if not shop then
        notify("缺少 Shop 远程", false)
        return nil
    end
    local ok, result = pcall(function()
        return shop:InvokeServer(payload)
    end)
    if not ok then
        notify("Shop 调用失败", false)
        warn(result)
        return nil
    end
    return result
end

local function buyProduct(name, kind)
    if not name or name == "" then
        notify("商品名为空", false)
        return
    end
    local result = shopRequest({
        Command = "Buy",
        Product = name,
        Type = kind or "Shovel",
        Amount = 1,
    })
    if not result then
        return
    end
    local status = type(result) == "table" and result.Status
    notify(("%s %s"):format(name, status and "购买成功" or "购买失败"), status == true)
end

local function ownsProduct(name)
    if not name or name == "" then
        notify("商品名为空", false)
        return
    end
    local result = shopRequest({ Command = "OwnsProduct", Product = name })
    notify(("%s %s"):format(name, result and "已拥有" or "未拥有"), result == true)
end

local function buildShovelOptions()
    local settings = ReplicatedStorage:FindFirstChild("Settings")
    local items = settings and settings:FindFirstChild("Items")
    local folder = items and items:FindFirstChild("Shovels")
    if not folder then
        return { { Name = "未找到铲子列表", Type = "label" } }
    end
    local options = {}
    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("ModuleScript") then
            options[#options + 1] = {
                Name = child.Name,
                Type = "button",
                Callback = function()
                    task.spawn(buyProduct, child.Name, "Shovel")
                end,
            }
        end
    end
    table.sort(options, function(a, b)
        return a.Name < b.Name
    end)
    return options
end

--==========================================================================
-- 自动出售设置
--==========================================================================
local AUTO_SELL_KEYS = {
    "AutoSellMythicals",
    "AutoSellSpecials",
    "AutoSellLegendaries",
    "AutoSellContainers",
    "AutoSellMoles",
    "AutoSellRonks",
    "AutoSellArtifacts",
    "AutoSellExotics",
}

local function setSellSetting(key, state, quiet)
    local playerEvent = remoteEvents and remoteEvents:FindFirstChild("Player")
    if not playerEvent then
        notify("缺少 Player 远程", false)
        return
    end
    local ok, err = pcall(function()
        playerEvent:FireServer({
            Command = "SetSetting",
            Setting = key,
            State = state,
        })
    end)
    if not ok then
        notify("设置失败", false)
        warn(err)
        return
    end
    if not quiet then
        notify(("%s %s"):format(key, state and "开" or "关"))
    end
end

local sellOptions = {}
for _, key in ipairs(AUTO_SELL_KEYS) do
    sellOptions[#sellOptions + 1] = {
        Name = key,
        Type = "toggle",
        Default = false,
        Callback = function(value)
            setSellSetting(key, value)
        end,
    }
end

local BAG_SELL_KEYS = {
    "AutoSellContainers",
    "AutoSellMythicals",
    "AutoSellSpecials",
    "AutoSellLegendaries",
}

sellOptions[#sellOptions + 1] = {
    Name = "背包满自动卖",
    Type = "toggle",
    Default = false,
    Callback = function(value)
        FLAGS.bagsellFull = false
        if not value then
            stop("bagsell")
            return
        end
        start("bagsell", function()
            local size = tonumber(LocalPlayer:GetAttribute("InventorySize")) or 0
            local max = tonumber(LocalPlayer:GetAttribute("MaxInventorySize")) or 0
            if max > 0 and size >= max then
                if not FLAGS.bagsellFull then
                    FLAGS.bagsellFull = true
                    for _, key in ipairs(BAG_SELL_KEYS) do
                        setSellSetting(key, true, true)
                    end
                    notify("背包已满，已开启自动出售")
                end
            else
                FLAGS.bagsellFull = false
            end
        end, 2)
    end,
}

--==========================================================================
-- 远程面板
--==========================================================================
local REMOTE_ARGS = ""

local function shortValue(value)
    if type(value) == "table" then
        local ok, encoded = pcall(function()
            return HttpService:JSONEncode(value)
        end)
        if ok then
            return tostring(encoded):sub(1, 80)
        end
        return "{table}"
    end
    return tostring(value):sub(1, 80)
end

local function parseRemoteArgs()
    local text = REMOTE_ARGS:gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then
        return {}
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(text)
    end)
    if not ok then
        notify("参数格式错误", false)
        return nil
    end
    if type(data) ~= "table" then
        return { data }
    end
    if #data == 0 then
        return { data }
    end
    return data
end

local function callRemote(kind, name, args)
    local folder = kind == "func" and remoteFunctions or remoteEvents
    local remote = folder and folder:FindFirstChild(name)
    if not remote then
        notify(("缺少远程 %s"):format(name), false)
        return
    end
    local packed = args or {}
    local ok, result = pcall(function()
        if kind == "func" then
            return remote:InvokeServer(table.unpack(packed))
        end
        return remote:FireServer(table.unpack(packed))
    end)
    if not ok then
        notify(("%s 失败"):format(name), false)
        warn(result)
        return
    end
    if kind == "func" then
        notify(("%s 返回 %s"):format(name, shortValue(result)))
    else
        notify(("%s 已发送"):format(name))
    end
end

local function manualRemote(kind, name)
    return {
        Name = name,
        Type = "button",
        Callback = function()
            task.spawn(function()
                local args = parseRemoteArgs()
                if args then
                    callRemote(kind, name, args)
                end
            end)
        end,
    }
end

local CATEGORY_ORDER = { "宠物", "任务", "挖掘", "商店", "装备", "传送", "社交", "事件", "系统", "其他" }

local CATEGORY_RULES = {
    { name = "宠物", keys = { "pet", "egg", "hatch" } },
    { name = "任务", keys = { "quest", "reward", "claim", "daily", "weekly", "tutorial", "loyalty", "battlepass", "gus", "time" } },
    { name = "挖掘", keys = { "dig", "pile", "boulder", "shovel", "treasure", "cavern", "lootpit", "stomp", "sand", "mole", "ronk" } },
    { name = "商店", keys = { "shop", "buy", "gacha", "magnetbox", "limited", "craft", "voucher", "starterpack", "codes" } },
    { name = "装备", keys = { "equip", "inventory", "item", "swap", "pin", "title", "emote", "delete", "backpack" } },
    { name = "传送", keys = { "teleport", "whirlpool", "boat", "mount", "water", "grapple", "rocket", "sit" } },
    { name = "社交", keys = { "trade", "gift", "dialog", "party", "report", "friend" } },
    { name = "事件", keys = { "ridley", "kraken", "lightning", "gandolf", "magnetar", "greek", "volcano", "weather", "relica", "volkayno" } },
    { name = "系统", keys = { "developer", "notification", "sync", "replicate", "export", "import", "sheet", "setting", "moderation", "request", "clientfinished", "transition", "show", "play", "update", "set", "add", "remove", "mark", "seen", "override", "streak" } },
}

local function categorize(name)
    local lower = name:lower()
    for _, rule in ipairs(CATEGORY_RULES) do
        for _, key in ipairs(rule.keys) do
            if lower:find(key, 1, true) then
                return rule.name
            end
        end
    end
    return "其他"
end

local function buildRemoteGroups(kind, folder)
    if not folder then
        return { { Name = "未找到远程目录", Type = "label" } }
    end

    local allowed = kind == "func" and USEFUL_FUNCS or USEFUL_EVENTS
    local groups = {}
    for _, child in ipairs(folder:GetChildren()) do
        local isRemote
        if kind == "func" then
            isRemote = child:IsA("RemoteFunction")
        else
            isRemote = child:IsA("RemoteEvent") or child:IsA("UnreliableRemoteEvent")
        end
        if isRemote and allowed[child.Name] then
            local category = categorize(child.Name)
            groups[category] = groups[category] or {}
            table.insert(groups[category], child.Name)
        end
    end

    for _, names in pairs(groups) do
        table.sort(names)
    end

    local prefix = kind == "func" and "函数" or "事件"
    local options = {}
    for _, category in ipairs(CATEGORY_ORDER) do
        local names = groups[category]
        if names and #names > 0 then
            local buttons = {}
            for _, name in ipairs(names) do
                buttons[#buttons + 1] = manualRemote(kind, name)
            end
            options[#options + 1] = {
                Name = ("%s·%s"):format(prefix, category),
                Type = "submenu",
                Options = buttons,
            }
        end
    end
    return options
end

--==========================================================================
-- 常用远程
--==========================================================================
local PRESETS = {
    { label = "创建矿堆", kind = "func", remote = "Digging", args = { { Command = "CreatePile" } } },
    { label = "结束挖掘", kind = "event", remote = "Digging", args = { { Command = "EndDig" } } },
    { label = "领取每日", kind = "event", remote = "ClaimDailyReward", args = {} },
    { label = "开始任务", kind = "event", remote = "StartQuest", args = { "Lootpit Lover" } },
    { label = "传送 SKit", kind = "event", remote = "Developer", args = { { Command = "TPToSKit" } } },
    { label = "跳过一天", kind = "event", remote = "Developer", args = { { Command = "SkipDay" } } },
    { label = "停止事件", kind = "event", remote = "Developer", args = { { Command = "StopAllEvents" } } },
    { label = "存入 Goo", kind = "event", remote = "DepositGoo", args = {} },
}

local presetOptions = {}
for _, preset in ipairs(PRESETS) do
    presetOptions[#presetOptions + 1] = {
        Name = preset.label,
        Type = "button",
        Callback = function()
            task.spawn(function()
                callRemote(preset.kind, preset.remote, preset.args)
            end)
        end,
    }
end

--==========================================================================
-- 菜单
--==========================================================================
local function featureToggle(name, key, fn, interval)
    return {
        Name = name,
        Type = "toggle",
        Default = false,
        Callback = function(value)
            if value then
                start(key, fn, interval)
            else
                stop(key)
            end
            notify(("%s %s"):format(name, value and "开" or "关"))
        end,
    }
end

local remoteCount = (remoteEvents and #remoteEvents:GetChildren() or 0)
    + (remoteFunctions and #remoteFunctions:GetChildren() or 0)

pcall(function()
    MiniBlock:UseConfig("DigIt_" .. tostring(game.PlaceId))
end)

local menu = MiniBlock:Menu("挖掘它", {
    {
        Name = "自动",
        Type = "submenu",
        Icon = "lucide:pickaxe",
        Options = {
            {
                Name = "自动滑块",
                Type = "toggle",
                Default = false,
                Callback = function(value)
                    setSlider(value)
                    notify("自动滑块 " .. (value and "开" or "关"))
                end,
            },
            featureToggle("自动挖掘", "dig", digTick, 0.2),
            featureToggle("自动创建堆", "pile", pileTick, 0.25),
            {
                Name = "挖掘距离",
                Type = "input",
                Placeholder = "15",
                Default = "15",
                Callback = function(value)
                    DIG_RANGE = tonumber(value) or 15
                    notify(("挖掘距离 %s"):format(tostring(DIG_RANGE)))
                end,
            },
        },
    },
    {
        Name = "狩猎",
        Type = "submenu",
        Icon = "lucide:target",
        Options = {
            featureToggle("半自动 Ronk", "ronk", ronkTick, 0.3),
            featureToggle("半自动坠落星", "star", starTick, 0.3),
            featureToggle("半自动外星人", "alien", alienTick, 0.3),
            featureToggle("清理危险物", "clean", cleanDanger, 1),
        },
    },
    {
        Name = "岛屿",
        Type = "submenu",
        Icon = "lucide:map",
        Options = buildIslandOptions(),
    },
    {
        Name = "商店",
        Type = "submenu",
        Icon = "lucide:shopping-cart",
        Options = {
            {
                Name = "商品名称",
                Type = "input",
                Placeholder = "Ancient Shovel",
                Default = "",
                Callback = function(value)
                    SHOP_NAME = value
                end,
            },
            {
                Name = "商品类型",
                Type = "input",
                Placeholder = "Shovel",
                Default = "Shovel",
                Callback = function(value)
                    SHOP_TYPE = value ~= "" and value or "Shovel"
                end,
            },
            {
                Name = "查询拥有",
                Type = "button",
                Callback = function()
                    task.spawn(ownsProduct, SHOP_NAME)
                end,
            },
            {
                Name = "远程购买",
                Type = "button",
                Callback = function()
                    task.spawn(buyProduct, SHOP_NAME, SHOP_TYPE)
                end,
            },
            {
                Name = "铲子列表",
                Type = "submenu",
                Options = buildShovelOptions(),
            },
        },
    },
    {
        Name = "自动出售",
        Type = "submenu",
        Icon = "lucide:coins",
        Options = sellOptions,
    },
    {
        Name = "远程参数",
        Type = "input",
        Placeholder = 'JSON 数组或对象，如 ["Lootpit Lover"]',
        Default = "",
        Callback = function(value)
            REMOTE_ARGS = value
        end,
    },
    {
        Name = "常用远程",
        Type = "submenu",
        Icon = "lucide:star",
        Options = presetOptions,
    },
    {
        Name = "远程事件",
        Type = "submenu",
        Icon = "lucide:zap",
        Options = buildRemoteGroups("event", remoteEvents),
    },
    {
        Name = "远程函数",
        Type = "submenu",
        Icon = "lucide:terminal",
        Options = buildRemoteGroups("func", remoteFunctions),
    },
    {
        Name = "工具",
        Type = "submenu",
        Icon = "lucide:wrench",
        Options = {
            {
                Name = "打开控制台",
                Type = "button",
                Callback = function()
                    if VirtualInputManager then
                        pcall(function()
                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F9, false, game)
                        end)
                    end
                end,
            },
            {
                Name = "停止全部",
                Type = "button",
                Callback = function()
                    stopAll()
                    setSlider(false)
                    notify("已停止全部")
                end,
            },
            {
                Name = "关闭界面",
                Type = "button",
                Callback = function()
                    stopAll()
                    setSlider(false)
                    pcall(function()
                        menu:Destroy()
                    end)
                end,
            },
        },
    },
}, { Id = "dig-it-main", Icon = "lucide:pickaxe" })

if not menu then
    notify("菜单创建失败", false)
    return
end
menu:Toggle()

pcall(function()
    MiniBlock:SetToggleStatus({
        Time = false,
        Uptime = false,
        Errors = false,
        Fields = {
            { Name = "挖掘", Get = function()
                return FLAGS.dig and "自动" or "待机"
            end },
            { Name = "背包", Get = function()
                local size = tonumber(LocalPlayer:GetAttribute("InventorySize")) or 0
                local max = tonumber(LocalPlayer:GetAttribute("MaxInventorySize")) or 0
                return ("%d/%d"):format(size, max)
            end },
            { Name = "远程", Get = function()
                return tostring(remoteCount)
            end },
        },
    }, false)
end)

if env then
    env.DigItState = {
        cleanup = function()
            stopAll()
            setSlider(false)
            pcall(function()
                menu:Destroy()
            end)
        end,
    }
end

notify(("已就绪 · 远程 %d"):format(remoteCount))
warn(("[DigIt] %s · MiniBlock · 远程 %d"):format(gameName, remoteCount))
