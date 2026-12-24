--!nocheck
--[[
  像素僵尸竞技场 · 隐藏更新内容本地预览 / 客户端调用脚本
  适用：手机 Delta 执行器（线上游戏客户端本地）；不修改服务端数据
  功能：
    1. 一键切换虚拟时间（12/25 虚空周+圣诞 / 01/01 第4赛季+牧场 / 01/15 / 01/30 / 恢复）
    2. 本地伪造 Studio/时间属性，让客户端已更新的 Defs/界面提前显示隐藏内容
    3. 直接 require 地图共享源码，展示并调用 Season/Crates/Pets/ClanBoss/ClanShop/Ranch/XmasTree 等
    4. 定位正在运行的大厅实例，尝试打开原版隐藏菜单（角色、箱子、公会商店、牧场、圣诞礼塔等）
    5. 解锁并启动原版 DevPanel（F2），仅作本地预览辅助
  说明：服务端校验的购买、开箱发奖、真正进入新副本等操作仍可能被服务器拒绝；
        本脚本的目标是“本地客户端显示与调用”，不会改你的账号存档。
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
if not game:IsLoaded() then game.Loaded:Wait() end

local function missing(t, f, fallback)
    if type(f) == t then return f end
    return fallback
end
local getgenvFn = missing("function", getgenv or get_expgenv or getgenv, function() return _G end)
local genv = getgenvFn()
local gethuiFn = missing("function", gethui or get_hidden_gui, function() return LocalPlayer:FindFirstChild("PlayerGui") or game:GetService("CoreGui") end)
local getgcFn = missing("function", getgc or get_gc_objects)
local hookmetamethodFn = missing("function", hookmetamethod)
local getnamecallmethodFn = missing("function", getnamecallmethod or get_namecall_method)
local hookfunctionFn = missing("function", hookfunction)

if genv.__PZA_PREVIEW_CLEANUP then
    pcall(genv.__PZA_PREVIEW_CLEANUP)
end

local SHARED = ReplicatedStorage:FindFirstChild("Shared")
local DEFS = SHARED and SHARED:FindFirstChild("Defs")

local function reqDef(name)
    if not DEFS then return nil end
    local mod = DEFS:FindFirstChild(name)
    if not mod then return nil end
    local ok, res = pcall(require, mod)
    if ok then return res end
    return nil
end
local function reqChild(parent, name)
    if not parent then return nil end
    local mod = parent:FindFirstChild(name)
    if not mod then return nil end
    local ok, res = pcall(require, mod)
    if ok then return res end
    return nil
end

local Season = reqDef("Season")
local Crates = reqDef("Crates")
local Pets = reqDef("Pets")
local Classes = reqDef("Classes")
local Gear = reqDef("Gear")
local Guns = reqDef("Guns")
local Enemies = reqDef("Enemies")
local Costumes = reqDef("Costumes")
local ClanShop = reqDef("ClanShop")
local ClanBoss = reqDef("ClanBoss")
local Ranch = reqDef("Ranch")
local ShelterDecor = reqDef("ShelterDecor")
local XmasTree = reqDef("XmasTree")
local Store = reqDef("Store")
local Ultimates = reqDef("Ultimates")
local CampEvent = reqDef("CampEvent")
local Holiday = reqDef("Holiday")
local Admins = reqDef("Admins")
local Looks = reqChild(SHARED, "Looks")

local ATTR_KEYS = {
    "LeaderboardTimeShift", "QuestTimeShift", "ClanShopTimeShift",
    "HolidayOpen", "CampEventForce", "CampWinter",
    "ClanReveal", "ClansOff", "ClanRotationOff", "ClanBossKind",
    "DevPreview"
}
local origWorkspaceAttrs = {}
local origPlayerPreview = nil

local State = {
    hookActive = false,
    target = nil,
    attrs = {},
    eventName = "",
    tab = "home",
    log = "就绪：点击「一键显示全部隐藏内容」开始。",
    lobby = nil,
}

local function captureOriginal()
    if next(origWorkspaceAttrs) == nil then
        for _, k in ipairs(ATTR_KEYS) do
            origWorkspaceAttrs[k] = workspace:GetAttribute(k)
        end
        if LocalPlayer then
            local ok, v = pcall(function() return LocalPlayer:GetAttribute("PreviewSeasonItems") end)
            if ok then origPlayerPreview = v end
        end
    end
end

local function setPlayerPreview(on)
    captureOriginal()
    if LocalPlayer then
        pcall(function() LocalPlayer:SetAttribute("PreviewSeasonItems", on and true or origPlayerPreview) end)
    end
end

local function setAttr(key, value)
    State.attrs[key] = value
    pcall(function() workspace:SetAttribute(key, value) end)
end

local function installHooks()
    if genv.__PZA_PREVIEW_HOOKED then return true end
    local ok = false
    if hookmetamethodFn and getnamecallmethodFn then
        local okHook = pcall(function()
            local old
            old = hookmetamethodFn(game, "__namecall", function(self, ...)
                local method = getnamecallmethodFn()
                local st = genv.__PZA_PREVIEW_STATE
                if st and st.hookActive then
                    if method == "IsStudio" and (self == RunService or self == game) then
                        return true
                    end
                    if method == "GetAttribute" and self == workspace then
                        local arg = ...
                        if type(arg) == "string" and st.attrs[arg] ~= nil then
                            return st.attrs[arg]
                        end
                    end
                end
                return old(self, ...)
            end)
        end)
        if okHook then ok = true end
    end
    if not ok and hookfunctionFn then
        pcall(function()
            local oldIsStudio = RunService.IsStudio
            hookfunctionFn(oldIsStudio, function(self)
                local st = genv.__PZA_PREVIEW_STATE
                if st and st.hookActive then return true end
                return oldIsStudio(self)
            end)
            ok = true
        end)
    end
    if ok then
        genv.__PZA_PREVIEW_HOOKED = true
    end
    return ok
end

local HOOKS_OK = installHooks()
genv.__PZA_PREVIEW_STATE = State

local function fmtTime(ts)
    if type(ts) ~= "number" then return "—" end
    local ok, s = pcall(function() return os.date("!%Y-%m-%d %H:%M", math.floor(ts) + 8 * 3600) end)
    if ok then return s .. " (UTC+8)" end
    return tostring(ts)
end

local function nowShown()
    if State.hookActive and State.target then return State.target end
    local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
    if ok and type(t) == "number" then return t end
    return os.time()
end

local function setPreviewTime(target, opts)
    opts = opts or {}
    captureOriginal()
    local realNow = workspace:GetServerTimeNow()
    local shift = target - realNow
    State.hookActive = true
    State.target = target
    State.eventName = opts.event or ""
    setAttr("LeaderboardTimeShift", shift / 86400)
    setAttr("QuestTimeShift", shift / 86400)
    setAttr("ClanShopTimeShift", shift)
    setAttr("HolidayOpen", true)
    setAttr("CampEventForce", opts.event)
    setAttr("CampWinter", opts.winter)
    setAttr("ClanReveal", true)
    setAttr("ClansOff", false)
    setAttr("ClanRotationOff", false)
    setAttr("ClanBossKind", opts.clanBoss)
    setAttr("DevPreview", opts.badge or "")
    setPlayerPreview(true)
    State.log = "已切换本地预览时间：" .. fmtTime(target) .. (opts.event and (" · 事件强制：" .. opts.event) or "")
end

local function clearPreview()
    State.hookActive = false
    State.target = nil
    State.attrs = {}
    State.eventName = ""
    for k, v in pairs(origWorkspaceAttrs) do
        pcall(function() workspace:SetAttribute(k, v) end)
    end
    if LocalPlayer then
        pcall(function() LocalPlayer:SetAttribute("PreviewSeasonItems", origPlayerPreview) end)
    end
    State.log = "已恢复真实时间与客户端属性。"
end

-- 时间预设（北京时间 UTC+8 对应 UTC 时间戳）
local PRESETS = {
    dec25 = { target = 1798164000, event = "Xmas2026", winter = true, badge = "Dec 25", label = "12/25 虚空周 + 圣诞礼塔 + 姜饼双倍" },
    jan01 = { target = 1798768800, event = "Ranch2027", winter = false, badge = "Jan 1", label = "01/01 Season 4 + 牧场活动" },
    jan15 = { target = 1799978400, event = "Ranch2027", winter = false, badge = "Jan 15", label = "01/15 Season 4 赛季中期" },
    jan30 = { target = 1801274400, event = nil, winter = false, badge = "Jan 30", label = "01/30 赛季结束（狼箱入宝箱历史池）" },
}

----------------------------------------------------------------------
-- 原版大厅实例定位与菜单打开
----------------------------------------------------------------------
local function findLobby()
    if State.lobby then return State.lobby end
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local client = ps and ps:FindFirstChild("Client")
    local LobbyMod = client and client:FindFirstChild("Lobby")
    if not LobbyMod then return nil end
    local okReq, Lobby = pcall(require, LobbyMod)
    if not okReq or type(Lobby) ~= "table" then return nil end
    local function consider(o)
        if type(o) ~= "table" then return false end
        local okMt = pcall(function() return getmetatable(o) == Lobby end)
        if not okMt then return false end
        local okFn = pcall(function() return type(o.openMenu) == "function" end)
        if not okFn then return false end
        local okField = pcall(function() return o.profile ~= nil or o.menuGui ~= nil end)
        if not okField then return false end
        State.lobby = o
        return true
    end
    if getgcFn then
        pcall(function()
            for _, v in getgcFn(true) do
                if consider(v) then break end
            end
        end)
        if not State.lobby then
            pcall(function()
                for _, v in getgcFn() do
                    if consider(v) then break end
                end
            end)
        end
    end
    return State.lobby
end

local function openOriginalMenu(name, ...)
    local args = { ... }
    local argCount = select("#", ...)
    local unpackFn = table.unpack or unpack
    local lobby = findLobby()
    if not lobby then
        State.log = "未定位到大厅实例：请回到营地后再试，或直接点击游戏内对应入口。"
        return false
    end
    local ok, err = pcall(function()
        lobby:openMenu(name, unpackFn(args, 1, argCount))
    end)
    if ok then
        State.log = "已请求打开原版界面：" .. tostring(name)
        return true
    end
    State.log = "打开界面失败：" .. tostring(err)
    return false
end

local devStarted = false
local function startDevPanel()
    if devStarted then
        State.log = "DevPanel 已启动，按 F2 开关。"
        return true
    end
    captureOriginal()
    if Admins then
        pcall(function() Admins.canCheat = function() return true end end)
    end
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local client = ps and ps:FindFirstChild("Client")
    local devFolder = client and client:FindFirstChild("Dev")
    local devMod = devFolder and devFolder:FindFirstChild("DevPanel")
    if not devMod then
        State.log = "客户端未找到 DevPanel 模块。"
        return false
    end
    local ok, dev = pcall(require, devMod)
    if not ok or type(dev) ~= "table" then
        State.log = "加载 DevPanel 失败：" .. tostring(dev)
        return false
    end
    local okStart = pcall(function()
        if dev.start then dev.start() end
        if dev.setMode then dev.setMode("Lobby") end
    end)
    devStarted = okStart
    State.log = okStart and "原版 DevPanel 已启动（F2 开关）；服务器 Dev 命令仍受服务端校验。" or "DevPanel 启动失败。"
    return okStart
end

----------------------------------------------------------------------
-- 工具
----------------------------------------------------------------------
local function hasValue(list, v)
    for _, x in ipairs(list or {}) do
        if x == v then return true end
    end
    return false
end
local function pct(part, total)
    if not total or total == 0 then return 0 end
    return part / total * 100
end
local function findGun(id)
    if Guns and type(Guns.byId) == "table" and Guns.byId[id] then return Guns.byId[id] end
    if Guns and type(Guns.list) == "table" then
        for _, g in ipairs(Guns.list) do
            if g.id == id then return g end
        end
    end
    return nil
end
local function petSkillName(pet)
    if not pet or not pet.skill then return "—" end
    if type(pet.skill) == "string" then return pet.skill end
    return pet.skill.name or pet.skill.id or "—"
end
local function costumeName(id)
    local name = id
    pcall(function()
        if Looks then
            if Looks.PARTS and Looks.PARTS[id] and Looks.PARTS[id].name then
                name = Looks.PARTS[id].name
            elseif Looks.items and Looks.items[id] and Looks.items[id].name then
                name = Looks.items[id].name
            elseif Looks.byId and Looks.byId[id] and Looks.byId[id].name then
                name = Looks.byId[id].name
            end
        end
        if name == id and Costumes and Costumes.items and Costumes.items[id] and Costumes.items[id].name then
            name = Costumes.items[id].name
        end
    end)
    return name
end

----------------------------------------------------------------------
-- MiniBlock 加载（优先本地 / Delta 工作区，缺失时从本地 DSH-Go 备份自动安装）
----------------------------------------------------------------------
local function readTextFile(path)
    if type(readfile) ~= "function" then return nil end
    local ok, data = pcall(readfile, path)
    if ok and type(data) == "string" and data ~= "" then return data end
    return nil
end

local MINIBLOCK_GITHUB_LOADER =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"

local function loadMiniBlock()
    local running = genv.MiniBlock
    if type(running) == "table" and running.__alive then return running end
    local compile = missing("function", loadstring)
    if not compile then return nil end
    local function trySource(source, label)
        if type(source) ~= "string" or source == "" then return nil end
        local fn = compile(source, "@" .. tostring(label or "MiniBlock"))
        if not fn then return nil end
        local ok, result = pcall(fn)
        if ok and type(result) == "table" then return result end
        return nil
    end

    -- 优先从 GitHub 网络拉取 MiniBlock 12.3.18.2（修复版）
    if type(game.HttpGet) == "function" then
        local sep = MINIBLOCK_GITHUB_LOADER:find("?", 1, true) and "&" or "?"
        local url = MINIBLOCK_GITHUB_LOADER .. sep .. "t=" .. tostring(os.time())
        local ok, source = pcall(function() return game:HttpGet(url) end)
        if ok then
            local mb = trySource(source, "MiniBlockGitHub")
            if mb then return mb end
        end
        print("[PZA预览] GitHub 拉取 MiniBlock 失败，尝试本地回退。")
    end

    -- 本地 Workspace 回退（需为修复后的 12.3.18.2）
    local localPaths = {
        "MiniBlock/MiniBlock.lua",
        "MiniBlock/loader/MiniBlock.lua",
    }
    for _, path in ipairs(localPaths) do
        local mb = trySource(readTextFile(path), path)
        if mb then return mb end
    end
    return nil
end

local MiniBlock = loadMiniBlock()
if not MiniBlock then
    warn("[PZA预览] 未加载到 MiniBlock：请检查网络访问 GitHub raw，或使用修复后的本地 MiniBlock 12.3.18.2。")
    return
end

local function mbNotify(title, text, ok)
    pcall(function()
        MiniBlock:Notify(tostring(title or "PZA 预览"), tostring(text or ""), ok ~= false, {
            Duration = 4,
            Icon = ok == false and "lucide:triangle-alert" or "lucide:check",
        })
    end)
end

local function mbSafe(label, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            State.log = tostring(label) .. " 失败：" .. tostring(err)
            mbNotify("PZA 预览 · 错误", State.log, false)
            print("[PZA预览]", State.log)
        end
    end
end

local createdDataMenus = {}
local function splitTextForMenu(text, width)
    local limit = width or 26
    local out = {}
    text = tostring(text or "")
    local data = text .. "\n"
    for rawLine in data:gmatch("(.-)\n") do
        if rawLine == "" then
            out[#out + 1] = " "
        else
            local chars = {}
            for _, code in utf8.codes(rawLine) do
                chars[#chars + 1] = utf8.char(code)
            end
            local i = 1
            while i <= #chars do
                local chunk = {}
                local last = math.min(i + limit - 1, #chars)
                for j = i, last do chunk[#chunk + 1] = chars[j] end
                out[#out + 1] = table.concat(chunk)
                i = last + 1
            end
        end
    end
    return out
end

local function showDataMenu(id, title, text, icon)
    local menuId = "pza_" .. tostring(id)
    pcall(function() MiniBlock:DestroyMenu(menuId) end)
    local lines = splitTextForMenu(text, 26)
    local items = {}
    local seen = {}
    local zwsp = string.char(226, 128, 139)
    for _, line in ipairs(lines) do
        local count = (seen[line] or 0) + 1
        seen[line] = count
        local name = line
        if count > 1 then name = line .. string.rep(zwsp, count - 1) end
        items[#items + 1] = { Name = name, Type = "label" }
    end
    if #items == 0 then items[1] = { Name = "（无数据）", Type = "label" } end
    createdDataMenus[#createdDataMenus + 1] = menuId
    local ok, menu = pcall(function()
        return MiniBlock:Menu(title, items, { Id = menuId, Title = title, Icon = icon or "lucide:list" })
    end)
    if not ok then
        mbNotify("数据窗口失败", tostring(menu), false)
    elseif menu and menu.Show then
        pcall(function() menu:Show(true) end)
    end
end

local function showDataById(key, title, icon)
    local fn = ({
        season = formatSeason,
        crate = formatCrate,
        class = formatClasses,
        gun = formatGuns,
        pet = formatPets,
        clan = formatClan,
        ranch = formatRanch,
        xmas = formatXmas,
        cos = formatCostumes,
    })[key]
    if not fn then
        mbNotify("数据预览", "未知数据页：" .. tostring(key), false)
        return
    end
    local ok, text = pcall(fn)
    if not ok then
        mbNotify("数据读取失败", tostring(text), false)
        return
    end
    showDataMenu(key, title, text, icon)
end

local function presetAction(preset)
    return mbSafe("切换时间线", function()
        setPreviewTime(preset.target, preset)
        mbNotify("时间线已切换", preset.label .. "（本地客户端）", true)
    end)
end

local function resetAction()
    return mbSafe("恢复真实时间", function()
        clearPreview()
        mbNotify("已恢复", "真实时间与客户端属性已恢复。", true)
    end)
end

local function openMenuAction(name, ...)
    local args = { ... }
    local argCount = select("#", ...)
    return mbSafe("打开界面", function()
        local ok = openOriginalMenu(name, (table.unpack or unpack)(args, 1, argCount))
        mbNotify("原版界面", State.log, ok)
    end)
end

local function callAction(label, fn)
    return mbSafe(label, function()
        local result = fn()
        State.log = label .. " -> " .. tostring(result)
        print("[PZA预览]", State.log)
        showDataMenu("call_result", "模块调用结果", State.log, "lucide:terminal")
        mbNotify("调用结果", State.log, true)
    end)
end

local cleanup

local function buildMainMenu()
    local mainId = "pza_hidden_preview"
    pcall(function() MiniBlock:DestroyMenu(mainId) end)
    local items = {
        {
            Name = "一键显示全部（12/25 虚空周+圣诞礼塔）",
            Type = "button",
            Icon = "lucide:sparkles",
            Callback = presetAction(PRESETS.dec25),
        },
        {
            Name = "一键切到 01/01 第4赛季 + 牧场",
            Type = "button",
            Icon = "lucide:calendar",
            Callback = presetAction(PRESETS.jan01),
        },
        {
            Name = "恢复真实时间 / 关闭预览",
            Type = "button",
            Icon = "lucide:rotate-ccw",
            Callback = resetAction,
        },
        {
            Name = "时间线",
            Type = "submenu",
            Icon = "lucide:clock",
            Options = {
                { Name = "12/25 虚空周 + 圣诞礼塔 + 姜饼双倍", Type = "button", Callback = presetAction(PRESETS.dec25) },
                { Name = "01/01 Season 4 + 牧场", Type = "button", Callback = presetAction(PRESETS.jan01) },
                { Name = "01/15 Season 4 赛季中期", Type = "button", Callback = presetAction(PRESETS.jan15) },
                { Name = "01/30 赛季结束（狼箱入历史池）", Type = "button", Callback = presetAction(PRESETS.jan30) },
                { Name = "强制 Void 周", Type = "button", Callback = mbSafe("锁定Void", function()
                    setAttr("ClanBossKind", "Void")
                    State.log = "已锁定 ClanBossKind = Void"
                    mbNotify("公会 Boss", State.log, true)
                end) },
                { Name = "强制 Dragon 周", Type = "button", Callback = mbSafe("锁定Dragon", function()
                    setAttr("ClanBossKind", "Dragon")
                    State.log = "已锁定 ClanBossKind = Dragon"
                    mbNotify("公会 Boss", State.log, true)
                end) },
            },
        },
        {
            Name = "打开原版隐藏界面",
            Type = "submenu",
            Icon = "lucide:layout-grid",
            Options = {
                { Name = "活动 / 赛季通行证", Type = "button", Icon = "lucide:calendar-days", Callback = openMenuAction("Events") },
                { Name = "Wolf Crate 狼宝箱", Type = "button", Icon = "lucide:package", Callback = openMenuAction("Crates", "Wolf", 1) },
                { Name = "Wolf Star Egg 狼星蛋", Type = "button", Icon = "lucide:egg", Callback = openMenuAction("Eggs") },
                { Name = "新职业 Werewolf / Voidweaver", Type = "button", Icon = "lucide:users", Callback = openMenuAction("ClassShop") },
                { Name = "新枪械 Wolf / Void", Type = "button", Icon = "lucide:crosshair", Callback = openMenuAction("Armory") },
                { Name = "公会商店 Void 周", Type = "button", Icon = "lucide:store", Callback = openMenuAction("ClanShop") },
                { Name = "牧场商店 Ranch", Type = "button", Icon = "lucide:shopping-cart", Callback = openMenuAction("RanchShop") },
                { Name = "圣诞礼塔 XmasTree", Type = "button", Icon = "lucide:gift", Callback = openMenuAction("XmasTree") },
                { Name = "衣柜 / 新服饰", Type = "button", Icon = "lucide:shirt", Callback = openMenuAction("Wardrobe") },
                { Name = "启动原版 DevPanel（F2）", Type = "button", Icon = "lucide:wrench", Callback = mbSafe("启动DevPanel", function()
                    local ok = startDevPanel()
                    mbNotify("DevPanel", State.log, ok)
                end) },
            },
        },
        {
            Name = "隐藏内容数据预览",
            Type = "submenu",
            Icon = "lucide:database",
            Options = {
                { Name = "Season 4 · Wolf Moon", Type = "button", Icon = "lucide:flag", Callback = mbSafe("赛季", function() showDataById("season", "Season 4 · Wolf Moon", "lucide:flag") end) },
                { Name = "Wolf Crate / 狼星蛋", Type = "button", Icon = "lucide:package", Callback = mbSafe("箱子", function() showDataById("crate", "Wolf Crate / 狼星蛋", "lucide:package") end) },
                { Name = "新职业与技能", Type = "button", Icon = "lucide:users", Callback = mbSafe("职业", function() showDataById("class", "Werewolf / Voidweaver", "lucide:users") end) },
                { Name = "新枪械与敌人", Type = "button", Icon = "lucide:crosshair", Callback = mbSafe("枪械", function() showDataById("gun", "新枪械与敌人", "lucide:crosshair") end) },
                { Name = "新宠物与技能", Type = "button", Icon = "lucide:paw-print", Callback = mbSafe("宠物", function() showDataById("pet", "新宠物与技能", "lucide:paw-print") end) },
                { Name = "Nyx Boss / 公会商店", Type = "button", Icon = "lucide:skull", Callback = mbSafe("公会", function() showDataById("clan", "Nyx Boss / 公会商店", "lucide:skull") end) },
                { Name = "牧场 / 庇护所装饰", Type = "button", Icon = "lucide:home", Callback = mbSafe("牧场", function() showDataById("ranch", "牧场 / 庇护所装饰", "lucide:home") end) },
                { Name = "圣诞活动 / 礼塔 / 节日箱", Type = "button", Icon = "lucide:gift", Callback = mbSafe("圣诞", function() showDataById("xmas", "圣诞活动 / 礼塔 / 节日箱", "lucide:gift") end) },
                { Name = "新增服饰", Type = "button", Icon = "lucide:shirt", Callback = mbSafe("服饰", function() showDataById("cos", "新增服饰", "lucide:shirt") end) },
            },
        },
        {
            Name = "地图共享源码调用",
            Type = "submenu",
            Icon = "lucide:code",
            Options = {
                { Name = "Season.current(t)", Type = "button", Callback = callAction("Season.current", function()
                    local ok, s, st = pcall(function() return Season.current(nowShown()) end)
                    if not ok then error(s) end
                    return "id=" .. tostring(s and s.id) .. " title=" .. tostring(s and s.title) .. " status=" .. tostring(st)
                end) },
                { Name = "Crates.isOpen(Wolf,t)", Type = "button", Callback = callAction("Crates.isOpen(Wolf)", function()
                    return tostring(Crates.isOpen(Crates.series.Wolf, nowShown()))
                end) },
                { Name = "ClanBoss.weekBoss", Type = "button", Callback = callAction("ClanBoss.weekBoss", function()
                    local wk = ClanBoss.weekAt(nowShown())
                    return "week=" .. tostring(wk) .. " boss=" .. tostring(ClanBoss.weekBoss(wk))
                end) },
                { Name = "ClanShop.weekItems", Type = "button", Callback = callAction("ClanShop.weekItems", function()
                    local items = ClanShop.weekItems(nowShown())
                    local names = {}
                    for _, it in ipairs(items or {}) do names[#names + 1] = tostring(it.cn or it.name or it.id) end
                    return table.concat(names, " / ")
                end) },
                { Name = "ClanShop.pool", Type = "button", Callback = callAction("ClanShop.pool", function()
                    local items = ClanShop.pool(nowShown())
                    local names = {}
                    for _, it in ipairs(items or {}) do names[#names + 1] = tostring(it.id) end
                    return table.concat(names, " / ")
                end) },
                { Name = "ClanShop.rotation", Type = "button", Callback = callAction("ClanShop.rotation", function()
                    local row = ClanShop.rotation(LocalPlayer.UserId, nowShown(), nil, 4)
                    local names = {}
                    for _, it in ipairs(row or {}) do
                        if type(it) == "table" then names[#names + 1] = tostring(it.cn or it.name or it.id) end
                    end
                    return table.concat(names, " / ")
                end) },
                { Name = "Pets.eggOf(Star:4)", Type = "button", Callback = callAction("Pets.eggOf(Star:4)", function()
                    local egg = Pets.eggOf("Star:4")
                    return tostring(egg and egg.name) .. " · items=" .. tostring(egg and #(egg.items or {}))
                end) },
                { Name = "Ranch.on(t)", Type = "button", Callback = callAction("Ranch.on", function()
                    return tostring(Ranch.on(nowShown()))
                end) },
                { Name = "XmasTree.phase", Type = "button", Callback = callAction("XmasTree.phase", function()
                    return tostring(XmasTree.phase(XmasTree.clock(nowShown())))
                end) },
                { Name = "输出全部调用结果到控制台", Type = "button", Icon = "lucide:terminal", Callback = callAction("全部调用", function()
                    local parts = {}
                    if Season then local ok, s = pcall(function() return Season.current(nowShown()) end) parts[#parts + 1] = "Season=" .. (ok and tostring(s and s.id) or "ERR") end
                    if Crates then local ok, v = pcall(function() return Crates.isOpen(Crates.series.Wolf, nowShown()) end) parts[#parts + 1] = "WolfOpen=" .. (ok and tostring(v) or "ERR") end
                    if ClanBoss then local ok, v = pcall(function() return ClanBoss.weekBoss(ClanBoss.weekAt(nowShown())) end) parts[#parts + 1] = "Boss=" .. (ok and tostring(v) or "ERR") end
                    if ClanShop then local ok, v = pcall(function() return #ClanShop.weekItems(nowShown()) end) parts[#parts + 1] = "ClanItems=" .. (ok and tostring(v) or "ERR") end
                    if Ranch then local ok, v = pcall(function() return Ranch.on(nowShown()) end) parts[#parts + 1] = "Ranch=" .. (ok and tostring(v) or "ERR") end
                    if XmasTree then local ok, v = pcall(function() return XmasTree.phase(XmasTree.clock(nowShown())) end) parts[#parts + 1] = "Xmas=" .. (ok and tostring(v) or "ERR") end
                    return table.concat(parts, " · ")
                end) },
            },
        },
        {
            Name = "卸载并恢复本地属性",
            Type = "button",
            Icon = "lucide:trash-2",
            Callback = mbSafe("卸载", function()
                cleanup()
                mbNotify("PZA 预览", "已卸载预览并恢复本地属性。", true)
            end),
        },
    }
    local ok, menu = pcall(function()
        return MiniBlock:Menu("PZA 隐藏更新预览", items, {
            Id = mainId,
            Title = "PZA 隐藏更新预览",
            Icon = "lucide:sparkles",
        })
    end)
    if not ok then
        warn("[PZA预览] MiniBlock 菜单创建失败：" .. tostring(menu))
        return nil
    end
    if menu and menu.Show then pcall(function() menu:Show(true) end) end
    return menu
end

cleanup = function()
    State.hookActive = false
    State.attrs = {}
    for k, v in pairs(origWorkspaceAttrs) do
        pcall(function() workspace:SetAttribute(k, v) end)
    end
    if LocalPlayer then
        pcall(function() LocalPlayer:SetAttribute("PreviewSeasonItems", origPlayerPreview) end)
    end
    pcall(function() MiniBlock:DestroyMenu("pza_hidden_preview") end)
    for _, id in ipairs(createdDataMenus) do
        pcall(function() MiniBlock:DestroyMenu(id) end)
    end
    createdDataMenus = {}
    genv.__PZA_PREVIEW_CLEANUP = nil
end
genv.__PZA_PREVIEW_CLEANUP = cleanup
genv.PZA_PREVIEW_STATE = State

local mainMenu = buildMainMenu()
print("[PZA预览] MiniBlock " .. tostring(MiniBlock.Version) .. " 已加载；Hook=" .. tostring(HOOKS_OK) .. "；数据模块：" .. table.concat({
    "Season=" .. tostring(Season ~= nil), "Crates=" .. tostring(Crates ~= nil), "Pets=" .. tostring(Pets ~= nil),
    "Classes=" .. tostring(Classes ~= nil), "ClanShop=" .. tostring(ClanShop ~= nil), "ClanBoss=" .. tostring(ClanBoss ~= nil),
    "Ranch=" .. tostring(Ranch ~= nil), "XmasTree=" .. tostring(XmasTree ~= nil), "ShelterDecor=" .. tostring(ShelterDecor ~= nil),
}, " "))
if mainMenu then
    mbNotify("PZA 隐藏更新预览", "MiniBlock 面板已就绪：可切换时间线、打开原版界面、查看数据与调用模块。", true)
end
