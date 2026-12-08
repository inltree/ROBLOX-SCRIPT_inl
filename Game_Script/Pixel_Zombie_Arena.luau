--!nocheck
--[[
    Pixel Zombie Arena · 塔模式自动爬塔
    依赖 Client.Tower 与 Shared.TowerMap；界面使用 MiniBlock，本地优先，缺失时回退 GitHub。

    2026-12-08
    · 适配 MiniBlock 12.3.18：通知代替剪贴板，菜单固定 Id，共享实例只销毁自己的菜单
    · 修复完成格数虚高、补领只处理第一层、重入竞态和重生后仍持有旧 tower
    · 整理状态、工具函数与菜单构建，移除未使用的服务与死代码
]]

local VERSION = "2.2.1"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    dropOffset = 8, -- 传送时先抬到平台上方多少 px，再自由落体
    stepDelay = 0.14, -- 每格之间的停顿
    landTimeout = 0.35, -- 单次落地等待上限
    landRetries = 2, -- 同一层最多尝试次数
    rewardTimeout = 1.2, -- 里程碑奖励等待上限
    settleDelay = 1.5, -- 收尾等待
    serverRetries = 6, -- 被服务端纠正后的重来次数
    calmInterval = 0.5, -- 清理雪球与风的间隔
    targetStep = 0, -- 目标楼层，0 = 塔顶
    calm = true, -- 屏蔽雪球与风
}

local STATE = {
    tower = nil,
    menu = nil,
    running = false,
    paused = false,
    busy = false,
    infiniteJump = false,
    server = nil,
    warpSeq = 0,
    runId = 0,
    errorLogged = false,
    lastCalm = 0,
    leaderboards = {},
}

local originalOnEvent

local CONFIG_NAME = "PixelZombie_" .. tostring(game.PlaceId)
local MENU_ID = "pixel-zombie-arena-tower"
local MINIBLOCK_URL =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
local MINIBLOCK_LOCAL = { "MiniBlock/MiniBlock.lua", "MiniBlock/loader/MiniBlock.lua" }

local MiniBlock

--==========================================================================
-- 输出
--==========================================================================
local function log(message)
    print(("[塔] %s"):format(message))
end

local function notify(message, success)
    log(message)
    if MiniBlock and type(MiniBlock.Notify) == "function" then
        pcall(MiniBlock.Notify, MiniBlock, "塔", message, success ~= false, {
            Icon = success == false and "lucide:warning" or "lucide:check",
        })
    end
end

--==========================================================================
-- 重入清理：先收掉旧实例，再加载 MiniBlock
--==========================================================================
local env
do
    local ok, value = pcall(function()
        return getgenv and getgenv() or nil
    end)
    env = (ok and type(value) == "table") and value or _G
end

if env.__TowerXState then
    pcall(env.__TowerXState.stop)
    pcall(env.__TowerXState.cleanup)
    env.__TowerXState = nil
end

--==========================================================================
-- MiniBlock
--==========================================================================
local function runChunk(source, label)
    if type(source) ~= "string" or source == "" or type(loadstring) ~= "function" then
        return nil
    end
    local ok, chunk = pcall(loadstring, source, "@" .. label)
    if not ok or type(chunk) ~= "function" then
        return nil
    end
    local ran, library = pcall(chunk)
    return ran and type(library) == "table" and type(library.Menu) == "function" and library or nil
end

local function loadMiniBlock()
    if type(readfile) == "function" then
        for _, path in ipairs(MINIBLOCK_LOCAL) do
            local ok, source = pcall(readfile, path)
            if ok then
                local library = runChunk(source, path)
                if library then
                    return library
                end
            end
        end
    end
    if type(game.HttpGet) == "function" then
        local ok, source = pcall(function()
            return game:HttpGet(MINIBLOCK_URL)
        end)
        if ok then
            return runChunk(source, "MiniBlock.luau")
        end
    end
    return nil
end

MiniBlock = loadMiniBlock()
if not MiniBlock then
    log("MiniBlock 加载失败，塔脚本无界面运行")
end

--==========================================================================
-- 游戏模块
--==========================================================================
local function findChild(parent, name, timeout)
    if not parent then
        return nil
    end
    local child = parent:FindFirstChild(name)
    if child then
        return child
    end
    local ok, value = pcall(function()
        return parent:WaitForChild(name, timeout or 3)
    end)
    return ok and value or nil
end

local function requireModule(parent, name)
    local module = findChild(parent, name)
    if not module then
        return nil
    end
    local ok, value = pcall(require, module)
    return ok and type(value) == "table" and value or nil
end

local TowerMap = requireModule(findChild(ReplicatedStorage, "Shared"), "TowerMap")
local Tower = requireModule(findChild(findChild(LocalPlayer, "PlayerScripts"), "Client"), "Tower")

if not TowerMap then
    log("TowerMap 未加载，传送功能不可用")
end
if not Tower then
    notify("找不到 Client.Tower，请进塔后重试", false)
    return
end

--==========================================================================
-- 状态与落点
--==========================================================================
local function currentStep(tower)
    return math.floor(tonumber(tower and tower.step) or 0)
end

local function serverStep()
    return math.floor(tonumber(STATE.server and STATE.server.step) or 0)
end

local function waitFor(predicate, timeout, interval)
    local deadline = os.clock() + timeout
    while os.clock() < deadline do
        if predicate() then
            return true
        end
        task.wait(interval or 0.05)
    end
    return predicate() == true
end

local function milestones(tower)
    local def = tower and tower.def
    return type(def) == "table" and def.milestones or nil
end

local function milestoneBit(tower, step)
    if type(bit32) ~= "table" then
        return nil
    end
    for index, milestone in ipairs(milestones(tower) or {}) do
        if tonumber(milestone.step) == step then
            return bit32.lshift(1, index - 1)
        end
    end
    return nil
end

local function hasReward(tower, step)
    local bit = milestoneBit(tower, step)
    return bit == nil or bit32.band(tonumber(tower.gifts) or 0, bit) ~= 0
end

local function towerTop(tower)
    local def = tower and tower.def
    if type(def) ~= "table" then
        return 0
    end

    local top = tonumber(def.topStep)
    if top and top > 0 then
        return top
    end

    local best = 0
    for _, milestone in ipairs(def.milestones or {}) do
        best = math.max(best, tonumber(milestone.step) or 0)
    end

    -- 行式塔没有 topStep：顶部两行是边界/装饰，可站层约为 #rows-2
    if type(def.rows) == "table" and #def.rows > 2 then
        best = math.max(best, #def.rows - 2)
    end

    best = math.max(best, tonumber(tower.best) or 0)
    local boardKey = def.hard and "towerHard" or "tower"
    local board = tonumber(STATE.leaderboards[boardKey]) or 0
    if board <= 0 then
        board = tonumber(STATE.leaderboards[boardKey == "tower" and "towerHard" or "tower"]) or 0
    end
    best = math.max(best, board)
    return best
end

-- 脚本中途执行时排行榜可能已经加载，直接从 Lobby.boards 补读一次
local function readLeaderboards(tower)
    local lobby = tower and tower.lobby
    local boards = lobby and lobby.boards
    if type(boards) ~= "table" then
        return
    end
    for key, entry in pairs(boards) do
        local data = type(entry) == "table" and entry.data
        if type(data) == "table" and type(data.list) == "table" then
            local boardName = type(data.board) == "string" and data.board
                or tostring(key):match("^([^:]+)")
            if boardName == "tower" or boardName == "towerHard" then
                local maxStep = 0
                for _, row in ipairs(data.list) do
                    if type(row) == "table" then
                        maxStep = math.max(maxStep, tonumber(row.value) or 0)
                    end
                end
                if maxStep > 0 then
                    STATE.leaderboards[boardName] =
                        math.max(STATE.leaderboards[boardName] or 0, maxStep)
                end
            end
        end
    end
end

--==========================================================================
-- 雪球与风
--==========================================================================
local function clearWind(tower)
    local wind = tower.map and tower.map.wind
    if type(wind) ~= "table" then
        return
    end
    for index = #wind, 1, -1 do
        wind[index] = nil
    end
end

local function clearSnowballs(tower)
    local snowballs = tower.snowballs
    if type(snowballs) ~= "table" then
        return
    end
    for index = #snowballs, 1, -1 do
        local snowball = snowballs[index]
        if type(snowball) == "table" and snowball.view then
            pcall(function()
                snowball.view:Destroy()
            end)
        end
        snowballs[index] = nil
    end
end

-- 精灵不能删：updateElves 会按 chunk 的 elfFrom/elfTo 下标反查，置空就 nil.y
local function setCalm(tower, enabled)
    if not tower then
        return
    end
    if enabled then
        if rawget(tower, "__calmHooked") ~= true then
            rawset(tower, "__calmSnowball", tower.throwSnowball)
            rawset(tower, "__calmHooked", true)
            tower.throwSnowball = function() end
        end
        clearWind(tower)
        clearSnowballs(tower)
    elseif rawget(tower, "__calmHooked") == true then
        tower.throwSnowball = rawget(tower, "__calmSnowball")
        rawset(tower, "__calmSnowball", nil)
        rawset(tower, "__calmHooked", nil)
    end
end

local function resetBody(body, x, y)
    body.x, body.y = x, y
    body.vx, body.vy = 0, 0
    body.grounded, body.jumping, body.pushed = false, false, false
    body.stunUntil, body.windX = 0, 0
    body.surfaceRow, body.mover = nil, nil
end

local function teleportStep(tower, step)
    if not (TowerMap and tower and tower.map and tower.body) then
        return false
    end
    local ok, x, y = pcall(TowerMap.stepSpot, tower.map, step)
    if not ok or type(x) ~= "number" or type(y) ~= "number" then
        return false
    end
    resetBody(tower.body, x, y - CONFIG.dropOffset)
    return true
end

local function applyServerWarp(tower, bumpSeq)
    local point = STATE.server
    if not (point and tower and tower.body) then
        return false
    end
    if point.tower and point.tower ~= tower then
        return false
    end

    -- 优先交给游戏自己的 TowerWarp 处理：同步 body/step/camera/hud
    if type(originalOnEvent) == "function"
        and type(point.x) == "number"
        and type(point.y) == "number" then
        local ok = pcall(originalOnEvent, tower, "TowerWarp", point)
        if ok then
            if bumpSeq then
                STATE.warpSeq = STATE.warpSeq + 1
            end
            return true
        end
    end

    -- 游戏处理失败时退回手动写入
    if type(point.x) == "number" and type(point.y) == "number" then
        resetBody(tower.body, point.x, point.y)
        if type(point.step) == "number" then
            tower.step = point.step
        end
        if bumpSeq then
            STATE.warpSeq = STATE.warpSeq + 1
        end
        return true
    end
    local step = tonumber(point.step)
    if step then
        local ok = teleportStep(tower, math.floor(step))
        if ok and bumpSeq then
            STATE.warpSeq = STATE.warpSeq + 1
        end
        return ok
    end
    return false
end

local function serverMismatch(tower)
    local point = STATE.server
    if not (point and tower) then
        return false
    end
    if point.tower and point.tower ~= tower then
        return false
    end
    local target = tonumber(point.step)
    if target and math.abs(currentStep(tower) - math.floor(target)) >= 2 then
        return true
    end
    local body = tower.body
    if body and type(point.x) == "number" and type(body.x) == "number"
        and math.abs(body.x - point.x) > 48 then
        return true
    end
    if body and type(point.y) == "number" and type(body.y) == "number"
        and math.abs(body.y - point.y) > 48 then
        return true
    end
    return false
end

local function warpToServer(tower)
    return applyServerWarp(tower, false)
end

local function landAt(step)
    for _ = 1, CONFIG.landRetries do
        local tower = STATE.tower
        if not (tower and tower.body) or not teleportStep(tower, step) then
            return false
        end
        waitFor(function()
            local body = STATE.tower and STATE.tower.body
            return body ~= nil and body.grounded == true
        end, CONFIG.landTimeout, 0.03)
        tower = STATE.tower
        if tower and tower.body and tower.body.surface == "^" then
            task.wait(0.05)
        end
        if currentStep(tower) == step then
            return true
        end
        task.wait(0.03)
    end
    return currentStep(STATE.tower) == step
end

--==========================================================================
-- 爬升
--==========================================================================
local function stopClimb()
    STATE.runId = STATE.runId + 1
    STATE.running = false
    STATE.paused = false
end

-- 等上一轮爬塔退出，避免两轮同时传送
local function waitIdle(timeout)
    local deadline = os.clock() + (timeout or 1)
    while STATE.busy and os.clock() < deadline do
        task.wait(0.05)
    end
end

local function waitWhilePaused(runId)
    while STATE.paused and STATE.running and STATE.runId == runId do
        task.wait(0.1)
    end
    return STATE.running and STATE.runId == runId
end

local function runSegment(from, top, token, runId)
    local landed, missed = 0, 0
    for step = from + 1, top do
        if not waitWhilePaused(runId) or STATE.warpSeq ~= token then
            break
        end
        local tower = STATE.tower
        if not (tower and tower.body) then
            break
        end
        if serverMismatch(tower) then
            log(("服务端校验 本地=%d 服务端=%d"):format(currentStep(tower), serverStep()))
            applyServerWarp(tower, true)
            break
        end
        if landAt(step) then
            landed = landed + 1
            if STATE.warpSeq ~= token then
                break
            end
            if serverMismatch(tower) then
                log(("服务端校验 本地=%d 服务端=%d"):format(currentStep(tower), serverStep()))
                applyServerWarp(tower, true)
                break
            end
            if milestoneBit(tower, step) then
                local received = waitFor(function()
                    return hasReward(tower, step)
                end, CONFIG.rewardTimeout, 0.1)
                log(received and ("第 %d 层奖励已到"):format(step)
                    or ("第 %d 层奖励未到，收尾补领"):format(step))
            end
        else
            missed = missed + 1
            if missed <= 5 or missed % 25 == 0 then
                log(("第 %d 层没落住（本地 %d）"):format(step, currentStep(tower)))
            end
        end
        if step % 25 == 0 then
            log(("step=%d 本地=%d 服务端=%d 漏=%d"):format(step, currentStep(tower), serverStep(), missed))
        end
        task.wait(CONFIG.stepDelay)
    end
    return landed, missed
end

local function claimRewards(tower, reached, runId)
    if not (tower and type(bit32) == "table") then
        return 0
    end
    local recovered = 0
    for _, milestone in ipairs(milestones(tower) or {}) do
        if STATE.runId ~= runId then
            break
        end
        local step = tonumber(milestone.step)
        local bit = step and milestoneBit(tower, step)
        if bit and step <= reached and bit32.band(tonumber(tower.gifts) or 0, bit) == 0 then
            log(("补领第 %d 层奖励"):format(step))
            landAt(step)
            if waitFor(function()
                return bit32.band(tonumber(tower.gifts) or 0, bit) ~= 0
            end, CONFIG.rewardTimeout, 0.1) then
                recovered = recovered + 1
            end
        end
    end

    -- 补领会往下走，收尾回到本次到达的最高层
    local knownTop = towerTop(tower)
    local destination = knownTop > 0 and math.min(reached, knownTop) or reached
    if STATE.runId == runId and destination > currentStep(STATE.tower) then
        landAt(destination)
    end
    return recovered
end

local function climb(limit)
    if STATE.running then
        return
    end
    waitIdle(1)
    if STATE.busy then
        notify("上一轮还在收尾，请稍后再试", false)
        return
    end
    local tower = STATE.tower
    if not (tower and tower.body) then
        notify("还没进塔", false)
        return
    end
    if not TowerMap then
        notify("TowerMap 未加载，无法传送", false)
        return
    end

    local top = tonumber(limit) or CONFIG.targetStep or 0
    if top <= 0 then
        top = towerTop(tower)
    end
    if top <= 0 then
        notify("无法确定塔顶，请先记录排行榜", false)
        return
    end

    local runId = STATE.runId + 1
    STATE.runId, STATE.running, STATE.paused, STATE.busy = runId, true, false, true
    setCalm(tower, CONFIG.calm)
    if serverMismatch(tower) then
        log(("开局对齐 本地=%d 服务端=%d"):format(currentStep(tower), serverStep()))
        warpToServer(tower)
        task.wait(CONFIG.landTimeout)
    end
    local from = math.max(0, currentStep(tower))
    local bestBefore, giftsBefore = tonumber(tower.best) or 0, tonumber(tower.gifts) or 0
    log(("开始 %d → %d%s"):format(from, top, tower.def and tower.def.hard and "（困难塔）" or ""))

    local landed, recovered = 0, 0
    local ok, err = xpcall(function()
        local attempts = 0
        while STATE.running and STATE.runId == runId and attempts < CONFIG.serverRetries do
            attempts = attempts + 1
            local token = STATE.warpSeq
            landed = landed + runSegment(from, top, token, runId)
            if not (STATE.running and STATE.runId == runId) then
                return
            end
            if STATE.warpSeq == token then
                break
            end
            local corrected = serverStep()
            notify(("服务端纠正到 %d 层，继续"):format(corrected), false)
            from = math.max(currentStep(STATE.tower), corrected)
            if from >= top then
                break
            end
        end

        local active = STATE.tower or tower
        if active and STATE.server and type(STATE.server.step) == "number" and currentStep(active) ~= serverStep() then
            log(("对齐：本地 %d → 服务端 %d"):format(currentStep(active), serverStep()))
            warpToServer(active)
            task.wait(CONFIG.landTimeout + CONFIG.stepDelay)
        end
        if STATE.runId ~= runId then
            return
        end
        task.wait(CONFIG.settleDelay)
        if STATE.runId ~= runId then
            return
        end

        active = STATE.tower or active
        recovered = claimRewards(active, top, runId)
        if STATE.runId ~= runId then
            return
        end
        notify(("完成：%d 格 · 本地 %d 层%s"):format(
            landed,
            currentStep(active),
            recovered > 0 and (" · 补领 %d"):format(recovered) or ""
        ))
        if active then
            log(("best %d → %d · gifts %d → %d"):format(
                bestBefore,
                tonumber(active.best) or 0,
                giftsBefore,
                tonumber(active.gifts) or 0
            ))
        end
    end, debug.traceback)

    STATE.busy = false
    if STATE.runId == runId then
        STATE.running, STATE.paused = false, false
    end
    if not ok and STATE.runId == runId then
        notify("爬塔中断：" .. tostring(err):match("^[^\r\n]*"), false)
    end
end

local function toggle()
    if not STATE.running then
        task.spawn(climb)
        return
    end
    STATE.paused = not STATE.paused
    log(STATE.paused and "已暂停" or "继续")
end

local function jumpTo(step)
    local target = tonumber(step)
    local tower = STATE.tower
    if not (tower and tower.body) then
        notify("还没进塔", false)
        return false
    end
    if not target or target <= 0 then
        notify("目标楼层无效", false)
        return false
    end
    if not TowerMap then
        notify("TowerMap 未加载，无法传送", false)
        return false
    end
    stopClimb()
    waitIdle(1)
    setCalm(tower, CONFIG.calm)
    if not teleportStep(tower, math.floor(target)) then
        notify(("第 %d 层不存在"):format(target), false)
        return false
    end
    task.wait(0.5)
    notify(("已传送到 %d 层（本地 %d）"):format(target, currentStep(STATE.tower)))
    return true
end

local function nextCheckpoint()
    local tower = STATE.tower
    local current, found = currentStep(tower), nil
    for _, milestone in ipairs(milestones(tower) or {}) do
        local step = tonumber(milestone.step)
        if step and step > current and (not found or step < found) then
            found = step
        end
    end
    return found
end

--==========================================================================
-- Tower hook
--==========================================================================
local function applyInfiniteJump(tower)
    local body = tower and tower.body
    if not body or body.grounded then
        return
    end
    local params = type(tower.params) == "table" and tower.params or {}
    local speed = math.sqrt(
        2 * (tonumber(params.gravity) or 1700) * (tonumber(params.jumpHeight) or 100)
    )
    if (tonumber(body.vy) or 0) > -speed * 0.5 then
        body.vy = -speed
    end
end

local originalUpdate = Tower.update
local hookedUpdate
hookedUpdate = function(self, dt)
    if STATE.tower ~= self and STATE.server and STATE.server.tower ~= self then
        STATE.server = nil
    end
    STATE.tower = self
    if STATE.boardReadFor ~= self then
        STATE.boardReadFor = self
        pcall(readLeaderboards, self)
    end
    if STATE.infiniteJump then
        applyInfiniteJump(self)
    end
    if CONFIG.calm then
        local now = os.clock()
        if now - STATE.lastCalm >= CONFIG.calmInterval then
            STATE.lastCalm = now
            setCalm(self, true)
        end
    end
    if type(originalUpdate) ~= "function" then
        return
    end
    -- 游戏 update 出错不向外抛，只记一次堆栈
    local ok, err = xpcall(originalUpdate, debug.traceback, self, dt)
    if not ok and not STATE.errorLogged then
        STATE.errorLogged = true
        notify("Tower.update 报错：" .. tostring(err):match("^[^\r\n]*"), false)
    end
end
Tower.update = hookedUpdate

originalOnEvent = Tower.onEvent
local hookedOnEvent
if type(originalOnEvent) == "function" then
    hookedOnEvent = function(self, name, payload)
        if name == "TowerWarp" and type(payload) == "table" then
            STATE.server = {
                tower = self,
                step = tonumber(payload.step),
                x = tonumber(payload.x),
                y = tonumber(payload.y),
            }
            STATE.warpSeq = STATE.warpSeq + 1
            log(("服务端数据 step=%s x=%s y=%s"):format(
                tostring(STATE.server.step),
                tostring(STATE.server.x),
                tostring(STATE.server.y)
            ))
        end
        return originalOnEvent(self, name, payload)
    end
    Tower.onEvent = hookedOnEvent
end

-- 排行榜数据：用真实最高层辅助判断塔顶
local originalSetBoardData = Tower.setBoardData
local hookedSetBoardData
if type(originalSetBoardData) == "function" then
    hookedSetBoardData = function(self, data, boardId)
        if type(data) == "table" and type(data.list) == "table" then
            local maxStep = 0
            for _, entry in ipairs(data.list) do
                if type(entry) == "table" then
                    maxStep = math.max(maxStep, tonumber(entry.value) or 0)
                end
            end
            if maxStep > 0 then
                local key = boardId or (self.def and self.def.hard and "towerHard" or "tower")
                STATE.leaderboards[key] = math.max(STATE.leaderboards[key] or 0, maxStep)
                log(("排行榜最高 %d（%s）"):format(maxStep, tostring(key)))
            end
        end
        return originalSetBoardData(self, data, boardId)
    end
    Tower.setBoardData = hookedSetBoardData
end

--==========================================================================
-- 界面
--==========================================================================
local function statusText()
    if STATE.paused then
        return "暂停"
    end
    if STATE.running then
        if serverMismatch(STATE.tower) then
            return "校验"
        end
        return "运行"
    end
    return STATE.infiniteJump and "跳" or "待机"
end

local function button(name, icon, callback)
    return { Name = name, Type = "button", Icon = icon, Callback = callback }
end

local function toggleItem(name, icon, value, callback)
    return { Name = name, Type = "toggle", Icon = icon, Default = value, Status = false, Callback = callback }
end

local function stopAction()
    stopClimb()
    notify("已停止")
end

local function teleportToTarget()
    if CONFIG.targetStep <= 0 then
        notify("请先输入目标楼层", false)
        return
    end
    jumpTo(CONFIG.targetStep)
end

local function teleportToCheckpoint()
    local checkpoint = nextCheckpoint()
    if checkpoint then
        jumpTo(checkpoint)
    else
        notify("没有更上层的检查点", false)
    end
end

local function climbToTop()
    stopClimb()
    task.spawn(climb, 0)
end

local function requestServerCheck(tower)
    local request = tower and tower.request
    if not (request and type(request.FireServer) == "function") then
        return false
    end
    local current = currentStep(tower)
    local checkpoint = 0
    for _, milestone in ipairs(milestones(tower) or {}) do
        local step = tonumber(milestone.step)
        if step and step <= current and step > checkpoint then
            checkpoint = step
        end
    end
    if checkpoint <= 0 then
        return false
    end
    return pcall(function()
        request:FireServer("TowerCheckpoint", checkpoint)
    end)
end

local function syncToServer()
    local tower = STATE.tower
    if not tower then
        notify("还没进塔", false)
        return
    end
    stopClimb()
    waitIdle(1)
    if STATE.server then
        notify(warpToServer(tower) and "已同步到服务端位置" or "同步失败", false)
        return
    end
    local requested = requestServerCheck(tower)
    notify(requested and "已请求服务端校验" or "没有可用检查点", requested)
end

local function leaveTower()
    stopClimb()
    local tower = STATE.tower
    if not (tower and type(tower.requestLeave) == "function") then
        return
    end
    pcall(function()
        tower:requestLeave()
    end)
    notify("已请求离开")
end

local function buildUi()
    if not MiniBlock then
        return
    end
    pcall(function()
        MiniBlock:UseConfig(CONFIG_NAME)
    end)

    local menu = MiniBlock:Menu("塔", {
        button("开始 / 暂停", "lucide:play", toggle),
        button("停止", "lucide:pause", stopAction),
        toggleItem("无限跳", "lucide:zap", STATE.infiniteJump, function(value)
            STATE.infiniteJump = value == true
            log("无限跳: " .. tostring(STATE.infiniteJump))
        end),
        toggleItem("屏蔽雪球与风", "lucide:shield", CONFIG.calm, function(value)
            CONFIG.calm = value == true
            setCalm(STATE.tower, CONFIG.calm)
            log("屏蔽雪球与风: " .. tostring(CONFIG.calm))
        end),
        {
            Name = "目标楼层",
            Type = "input",
            Icon = "lucide:map",
            Placeholder = "0 = 塔顶",
            Default = tostring(CONFIG.targetStep),
            Callback = function(value)
                CONFIG.targetStep = math.max(0, math.floor(tonumber(value) or 0))
                log(("目标楼层: %d"):format(CONFIG.targetStep))
            end,
        },
        button("传送到目标", "lucide:arrow-right", teleportToTarget),
        button("下一个检查点", "lucide:chevron-right", teleportToCheckpoint),
        button("直接到顶", "lucide:rocket", climbToTop),
        button("同步服务端", "lucide:refresh", syncToServer),
        button("离开塔", "lucide:logout", leaveTower),
    }, { Id = MENU_ID, Icon = "lucide:gamepad" })

    if not menu then
        log("菜单创建失败")
        return
    end
    STATE.menu = menu
    menu:Toggle()

    pcall(function()
        MiniBlock:SetToggleStatus({
            Time = false,
            Uptime = false,
            Errors = false,
            Fields = {
                {
                    Name = "本地",
                    Get = function()
                        local tower = STATE.tower
                        return tower and tostring(currentStep(tower)) or "-"
                    end,
                },
                {
                    Name = "服务端",
                    Get = function()
                        if not STATE.server then
                            return "-"
                        end
                        return tostring(STATE.server.step or "-")
                    end,
                },
                {
                    Name = "偏差",
                    Get = function()
                        if not (STATE.server and STATE.tower) then
                            return "-"
                        end
                        return tostring(currentStep(STATE.tower) - serverStep())
                    end,
                },
                {
                    Name = "塔顶",
                    Get = function()
                        local top = towerTop(STATE.tower)
                        return top > 0 and tostring(top) or "-"
                    end,
                },
                { Name = "状态", Get = statusText },
            },
        }, false)
    end)
end

local uiOk, uiErr = pcall(buildUi)
if not uiOk then
    log("界面加载失败: " .. tostring(uiErr))
end

--==========================================================================
-- 清理与外部接口
--==========================================================================
local function cleanup()
    stopClimb()
    waitIdle(1)
    if Tower.update == hookedUpdate then
        Tower.update = originalUpdate
    end
    if hookedOnEvent and Tower.onEvent == hookedOnEvent then
        Tower.onEvent = originalOnEvent
    end
    if hookedSetBoardData and Tower.setBoardData == hookedSetBoardData then
        Tower.setBoardData = originalSetBoardData
    end
    setCalm(STATE.tower, false)

    if STATE.menu and type(STATE.menu.Destroy) == "function" then
        pcall(function()
            STATE.menu:Destroy()
        end)
    elseif MiniBlock and type(MiniBlock.DestroyMenu) == "function" then
        pcall(function()
            MiniBlock:DestroyMenu(MENU_ID)
        end)
    end
    STATE.menu = nil
end

local api = {
    version = VERSION,
    config = CONFIG,
    tower = function()
        return STATE.tower
    end,
    body = function()
        return STATE.tower and STATE.tower.body
    end,
    server = function()
        return STATE.server
    end,
    go = function(step)
        stopClimb()
        task.spawn(climb, tonumber(step))
    end,
    jumpTo = jumpTo,
    nextCheckpoint = nextCheckpoint,
    setTarget = function(value)
        CONFIG.targetStep = math.max(0, math.floor(tonumber(value) or 0))
    end,
    pause = function()
        if STATE.running then
            STATE.paused = true
        end
    end,
    resume = function()
        STATE.paused = false
    end,
    stop = stopClimb,
    jump = function(value)
        STATE.infiniteJump = value ~= false
    end,
    calm = function(value)
        CONFIG.calm = value ~= false
        setCalm(STATE.tower, CONFIG.calm)
    end,
    step = function(value)
        local tower, target = STATE.tower, tonumber(value)
        return tower ~= nil and target ~= nil and teleportStep(tower, math.floor(target))
    end,
    sync = function()
        local tower = STATE.tower
        return tower ~= nil and warpToServer(tower)
    end,
    leave = function()
        local tower = STATE.tower
        if tower and type(tower.requestLeave) == "function" then
            pcall(function()
                tower:requestLeave()
            end)
        end
    end,
    stat = function()
        local tower = STATE.tower
        return tower and tower.best, tower and tower.gifts, tower and tower.step
    end,
}

env.TowerX = api
env.__TowerXState = { stop = stopClimb, cleanup = cleanup }

log(("就绪 v%s · %s"):format(VERSION, TowerMap and "传送可用" or "缺少 TowerMap"))
