--!nocheck
--[[
    Pixel Zombie Arena · 塔模式自动爬塔
    依赖 Client.Tower 与 Shared.TowerMap / Platformer；界面使用 MiniBlock，GitHub 优先，失败回退本地。

    2026-12-28
    · 适配 26-12：Jump Playground 行式地图、无尽/困难塔，兼容 Platformer.stickX 输入改动
    · 捕捉服务端下发 TowerWarp / TowerBest / TowerGift / TowerLost 与客户端上传
      TowerLand / TowerCheckpoint / TowerPath / TowerLeave / ClientState，持续校对服务端状态
    · 逐步确认 TowerLand 与 ClientState 落地状态，补充移动平台落点
    · MiniBlock GitHub 重试，网络失败回退本地；新增屏蔽游戏震动
]]

local VERSION = "2.5.3"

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
    suppressHaptics = true, -- 屏蔽游戏震动（碎冰平台/里程碑奖励）
    stopOnServerWarp = true, -- 服务端纠正时回退并停止，避免再次冲过服务端
    realMove = true, -- 真实输入移动，按正常物理速度爬塔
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
    lostSeq = 0,
    runId = 0,
    errorLogged = false,
    lastCalm = 0,
    leaderboards = {},
    abortReason = nil,
    uploads = {
        count = 0,
        last = nil,
        land = nil,
        path = nil,
        checkpoint = nil,
        leave = nil,
        client = nil,
        landAt = 0,
        landCount = 0,
        landRow = nil,
        landStep = nil,
        clientSeq = 0,
        clientAt = 0,
        missed = 0,
        capture = false,
    },
    events = {
        warp = 0,
        best = 0,
        gift = 0,
        lost = 0,
        peers = 0,
    },
    wrapped = {},
    uiBuilt = false,
}

local originalOnEvent
local buildUi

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
    if env and type(env.MiniBlock) == "table" and type(env.MiniBlock.Menu) == "function" then
        return env.MiniBlock
    end
    if type(game.HttpGet) == "function" then
        for attempt = 1, 2 do
            local ok, source = pcall(function()
                return game:HttpGet(MINIBLOCK_URL)
            end)
            if ok then
                local library = runChunk(source, "MiniBlock.luau")
                if library then
                    return library
                end
            end
            if attempt == 1 and type(task) == "table" and type(task.wait) == "function" then
                task.wait(0.2)
            end
        end
    end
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

local Shared = findChild(ReplicatedStorage, "Shared")
local TowerMap = requireModule(Shared, "TowerMap")
local Platformer = requireModule(Shared, "Platformer")
local TowerChunks = requireModule(findChild(Shared, "Defs"), "TowerChunks")
local Client = findChild(findChild(LocalPlayer, "PlayerScripts"), "Client")
local Tower = requireModule(Client, "Tower")
local Haptics = requireModule(Client, "Haptics")
local originalHapticsPlay = Haptics and Haptics.play

local function applyHaptics()
    if Haptics and type(originalHapticsPlay) == "function" then
        Haptics.play = CONFIG.suppressHaptics and function() end or originalHapticsPlay
    end
end
applyHaptics()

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
local TILE = tonumber(Platformer and Platformer.TILE) or 20
local THIN = (Platformer and Platformer.THIN) or {
    ["="] = true,
    ["~"] = true,
    ["_"] = true,
    ["x"] = true,
    ["^"] = true,
}
local SOLID = (Platformer and Platformer.SOLID) or {
    ["#"] = true,
    ["<"] = true,
    [">"] = true,
}

local function currentStep(tower)
    if tower and tower.stacked == false then
        local map, body = tower.map, tower.body
        if map and body and type(map.startY) == "number" and type(body.y) == "number" then
            return math.max(0, math.floor((map.startY - body.y) / TILE + 0.5))
        end
    end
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

    -- 无尽塔没有真正的顶：topStep 只代表奖励终点，不能当硬上限
    local best = tonumber(def.topStep) or 0
    for _, milestone in ipairs(def.milestones or {}) do
        best = math.max(best, tonumber(milestone.step) or 0)
    end

    -- 行式塔用游戏计算的终点层，取不到时再按行数推断
    local goalStep = tonumber(tower and tower.topRows) or 0
    if goalStep <= 0 and type(def.rows) == "table" and #def.rows > 2 then
        goalStep = #def.rows - 2
    end
    if goalStep > 0 then
        best = math.max(best, goalStep)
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

-- 行式地图（Jump Playground）：按平台行生成 step -> 落点，代替只支持无尽塔的 stepSpot
local function compiledSpots(tower)
    local map = tower and tower.map
    if not (map and type(map.cells) == "table") then
        return nil
    end
    local cached = rawget(tower, "__pxSpots")
    if cached then
        return cached
    end
    local spots = {}
    local rows = tonumber(map.rows) or #map.cells
    local cols = tonumber(map.cols) or #(map.cells[1] or {})
    local startY = tonumber(map.startY) or 0
    for row = 1, rows do
        local cells = map.cells[row]
        if type(cells) == "table" then
            local col = 2
            while col <= cols - 1 do
                local char = cells[col]
                if char ~= "." and char ~= "#" and (THIN[char] or SOLID[char]) then
                    local left = col
                    while col + 1 <= cols - 1 and cells[col + 1] == char do
                        col = col + 1
                    end
                    local right = col
                    local x = (left - 1 + right) / 2 * TILE
                    local y = (row - 1) * TILE
                    local step = math.floor((startY - y) / TILE + 0.5)
                    if step > 0 and spots[step] == nil then
                        spots[step] = { x = x, y = y, row = row }
                    end
                end
                col = col + 1
            end
        end
    end
    for index, mover in ipairs(map.movers or {}) do
        local row = tonumber(mover.row)
        if row then
            local y = (row - 1) * TILE
            local step = math.floor((startY - y) / TILE + 0.5)
            if step > 0 and spots[step] == nil then
                spots[step] = { y = y, row = row, mover = index }
            end
        end
    end
    rawset(tower, "__pxSpots", spots)
    return spots
end

local function spotForStep(tower, step)
    if not (tower and tower.map) then
        return nil
    end
    if tower.stacked ~= false and TowerMap and type(TowerMap.stepSpot) == "function" then
        local ok, x, y = pcall(TowerMap.stepSpot, tower.map, step)
        if ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
    end
    local spots = compiledSpots(tower)
    local spot = spots and spots[step]
    if spot then
        if spot.mover and Platformer and type(Platformer.moverAt) == "function"
            and tower.body and type(tower.map.movers) == "table" then
            local mover = tower.map.movers[spot.mover]
            local ok, x = pcall(Platformer.moverAt, mover, (tonumber(tower.body.time) or 0) + 0.12)
            if ok and type(x) == "number" and type(mover.width) == "number" then
                return x + mover.width * TILE / 2, spot.y
            end
        end
        if type(spot.x) ~= "number" then
            return nil
        end
        return spot.x, spot.y
    end
    return nil
end

local function stepSequence(tower, from, top)
    local list = {}
    if tower and tower.stacked == false then
        local spots = compiledSpots(tower)
        if spots then
            for step in pairs(spots) do
                local value = tonumber(step)
                if value and value > from and value <= top then
                    list[#list + 1] = value
                end
            end
            table.sort(list)
            return list
        end
    end
    for step = from + 1, top do
        list[#list + 1] = step
    end
    return list
end

local function teleportStep(tower, step)
    if not (tower and tower.map and tower.body) then
        return false
    end
    local ok, x, y = pcall(spotForStep, tower, step)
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
    if not (point and tower) or tower.stacked == false then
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
    local fresh = point.warpAt and os.clock() - point.warpAt <= 1.5
    if fresh and body and type(point.x) == "number" and type(body.x) == "number"
        and math.abs(body.x - point.x) > 48 then
        return true
    end
    if fresh and body and type(point.y) == "number" and type(body.y) == "number"
        and math.abs(body.y - point.y) > 48 then
        return true
    end
    return false
end

local function serverFresh(point, window)
    return point ~= nil
        and type(point.warpAt) == "number"
        and os.clock() - point.warpAt <= (window or 2)
end

local function warpToServer(tower)
    return applyServerWarp(tower, false)
end

--==========================================================================
-- 服务端同步捕捉：接收事件与客户端上传
--==========================================================================
local function ensureServer(tower)
    if not (tower and tower.stacked ~= false) then
        return nil
    end
    local point = STATE.server
    if not point or point.tower ~= tower then
        point = { tower = tower }
        STATE.server = point
    end
    return point
end

local function recordUpload(kind, data)
    local uploads = STATE.uploads
    uploads.count = uploads.count + 1
    uploads.at = os.clock()
    data = data or {}
    data.kind = kind
    uploads.last = data
    if kind == "TowerLand" then
        uploads.land = data
        uploads.landAt = os.clock()
        uploads.landCount = uploads.landCount + 1
        uploads.landRow = tonumber(data.row)
        local tower = STATE.tower
        local rowStep = tower and tower.map and tower.map.rowStep
        uploads.landStep = rowStep and tonumber(rowStep[uploads.landRow]) or nil
    elseif kind == "TowerPath" then
        uploads.path = data
    elseif kind == "TowerCheckpoint" then
        uploads.checkpoint = data
    elseif kind == "TowerLeave" then
        uploads.leave = data
    elseif kind == "ClientState" then
        uploads.client = data
        uploads.clientSeq = tonumber(data.seq) or uploads.clientSeq
        uploads.clientAt = os.clock()
    end
end

local requestRemote, clientStateRemote
do
    local netOk, netModule = pcall(require, findChild(Shared, "Net"))
    if netOk and type(netModule) == "table" and type(netModule.get) == "function" then
        pcall(function()
            local req = netModule.get("Request")
            requestRemote = type(req) == "table" and (req.remote or req) or req
        end)
        pcall(function()
            clientStateRemote = netModule.get("ClientState")
        end)
    end
end

local originalNamecall
local function captureUpload(self, ...)
    if not self then
        return
    end
    if self == requestRemote then
        local command = ...
        local payload = select(2, ...)
        if command == "TowerLand" and type(payload) == "table" then
            recordUpload("TowerLand", {
                x = payload.x, y = payload.y, row = payload.row, seq = payload.seq,
            })
        elseif command == "TowerCheckpoint" then
            recordUpload("TowerCheckpoint", { step = payload })
        elseif command == "TowerPath" then
            recordUpload("TowerPath", {
                points = type(payload) == "table" and #payload or 0,
            })
        elseif command == "TowerLeave" then
            recordUpload("TowerLeave", {})
        else
            recordUpload(tostring(command), {})
        end
    elseif self == clientStateRemote then
        local x, y, _, grounded, row, seq = ...
        recordUpload("ClientState", {
            x = x, y = y, grounded = grounded, row = row, seq = seq,
        })
    end
end

local function installUploadHook()
    if originalNamecall or type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
        return
    end
    local ok, result = pcall(function()
        return hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() == "FireServer" and (self == requestRemote or self == clientStateRemote) then
                pcall(captureUpload, self, ...)
            end
            return originalNamecall(self, ...)
        end)
    end)
    if ok then
        originalNamecall = result
        STATE.uploads.capture = true
    end
end

local function hookTowerUploads(_)
    installUploadHook()
end

local function waitLostSettle(timeout)
    local point = STATE.server
    if not (point and point.lostSince) then
        return true
    end
    waitFor(function()
        local current = STATE.server
        return not (current and current.lostSince)
    end, timeout or 0.6, 0.05)
    local current = STATE.server
    if current and current.lostSince then
        current.lostSince = nil
    end
    return false
end

local function landAt(step, token)
    for _ = 1, CONFIG.landRetries do
        if token and STATE.warpSeq ~= token then
            return false
        end
        local tower = STATE.tower
        if not (tower and tower.body and tower.map) then
            return false
        end
        local okSpot, spotX, spotY = pcall(spotForStep, tower, step)
        if not okSpot or type(spotX) ~= "number" or type(spotY) ~= "number" then
            return false
        end
        if not teleportStep(tower, step) then
            return false
        end
        local uploads = STATE.uploads
        local beforeLand = uploads.landCount
        local beforeSeq = uploads.clientSeq
        waitFor(function()
            local body = STATE.tower and STATE.tower.body
            return body ~= nil and body.grounded == true
        end, CONFIG.landTimeout, 0.03)
        if token and STATE.warpSeq ~= token then
            return false
        end
        tower = STATE.tower
        if tower and tower.body and tower.body.surface == "^" then
            task.wait(0.05)
        end
        if currentStep(tower) == step then
            if tower.stacked ~= false and uploads.capture then
                local landedUpload = waitFor(function()
                    local land = uploads.land
                    return uploads.landCount > beforeLand and land ~= nil
                        and type(land.x) == "number" and type(land.y) == "number"
                        and math.abs(land.x - spotX) <= 2
                        and math.abs(land.y - spotY) <= 2
                end, 0.5, 0.02)
                local sentState = waitFor(function()
                    local client = uploads.client
                    return uploads.clientSeq > beforeSeq and client ~= nil
                        and client.grounded == true
                end, 0.25, 0.02)
                if not landedUpload or not sentState then
                    uploads.missed = uploads.missed + 1
                    uploads.unconfirmed = step
                    log(("第 %d 层上传未确认（Land=%s 状态=%s）"):format(
                        step, tostring(landedUpload), tostring(sentState)
                    ))
                    return false
                end
                uploads.unconfirmed = nil
            end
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
    local towerAtStart = STATE.tower
    local steps = stepSequence(towerAtStart, from, top)
    for _, step in ipairs(steps) do
        if not waitWhilePaused(runId) or STATE.warpSeq ~= token then
            break
        end
        local tower = STATE.tower
        if not (tower and tower.body) then
            break
        end
        if tower.stacked ~= false and STATE.server and STATE.server.lostSince then
            waitLostSettle(0.6)
            if STATE.warpSeq ~= token then
                break
            end
            tower = STATE.tower
            if not (tower and tower.body) then
                break
            end
        end
        if serverFresh(STATE.server, 1.5) and serverMismatch(tower) then
            log(("服务端校验 本地=%d 服务端=%d"):format(currentStep(tower), serverStep()))
            applyServerWarp(tower, true)
            break
        end
        if landAt(step, token) then
            landed = landed + 1
            if STATE.warpSeq ~= token then
                break
            end
            if serverFresh(STATE.server, 1.5) and serverMismatch(tower) then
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
            if STATE.warpSeq ~= token then
                break
            end
            if STATE.uploads.unconfirmed == step then
                STATE.abortReason = ("第 %d 层未确认上传，已停止"):format(step)
                log(STATE.abortReason)
                break
            end
            missed = missed + 1
            if missed <= 5 or missed % 25 == 0 then
                log(("第 %s 层没落住（本地 %d）"):format(tostring(step), currentStep(tower)))
            end
        end
        if type(step) == "number" and step % 25 == 0 then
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


--==========================================================================
-- 真实移动：模拟正常按键跳跃（角色物理与服务端同步）
--==========================================================================
local STEP = tonumber(Platformer and Platformer.STEP) or (1 / 120)
local MOVE_CFG = {
    maxSimSteps = 220,
    simBudget = 0.012,
    fallLimit = 5 * TILE,
    maxAirTime = 2.6,
    lookUpRows = 6,
    preOpts = { 0, 8, 16, 24, 40, 60 },
    switchOpts = { 10, 18, 28, 40 },
}

local function isSolidCell(char)
    if char == nil then
        return false
    end
    return SOLID[char] == true or THIN[char] == true
end

local function colOfX(x)
    return math.floor(x / TILE) + 1
end

local function rowOfY(y)
    return math.floor(y / TILE) + 1
end

local function cellAtMap(map, col, row)
    local ok, value = pcall(Platformer.cell, map, col, row)
    return ok and value or "."
end

local function mapColsOf(map)
    if type(map.cols) == "number" then
        return map.cols
    end
    if map.cells and map.cells[1] then
        return #map.cells[1]
    end
    return 200
end

local function runBoundsAt(map, col, row)
    if not isSolidCell(cellAtMap(map, col, row)) then
        return nil
    end
    local cols = mapColsOf(map)
    local left = col
    while left > 1 and isSolidCell(cellAtMap(map, left - 1, row)) do
        left = left - 1
    end
    local right = col
    while right < cols and isSolidCell(cellAtMap(map, right + 1, row)) do
        right = right + 1
    end
    return left, right
end

local function simMapFor(tower)
    if STATE.simTower == tower and STATE.simMap then
        return STATE.simMap
    end
    local def, params = rawget(tower, "def"), rawget(tower, "params") or {}
    if not def then
        return nil
    end
    local map
    if rawget(tower, "stacked") == false then
        local ok, result = pcall(Platformer.compile, def)
        if ok then
            map = result
        end
    else
        local ok, result = pcall(TowerMap.build, def, TowerChunks, params)
        if ok then
            map = result
        end
    end
    if type(map) ~= "table" then
        return nil
    end
    STATE.simMap, STATE.simTower = map, tower
    return map
end

local function cloneBody(body, map)
    local ok, clone = pcall(Platformer.newBody, map, body.time)
    if not ok or type(clone) ~= "table" then
        return nil
    end
    for key, value in pairs(body) do
        local kind = type(value)
        if kind == "number" or kind == "boolean" or kind == "string" then
            clone[key] = value
        end
    end
    return clone
end

local function runPolicy(body, map, params, preDir, preSteps, dirA, switchStep, dirB)
    local clone = cloneBody(body, map)
    if not clone then
        return nil, false
    end
    local input = { x = 0, down = false, jumpHeld = false, jumpPressed = false }
    for _ = 1, preSteps do
        input.x = preDir
        input.jumpPressed, input.jumpHeld = false, false
        Platformer.step(clone, input, map, params, STEP)
    end
    for i = 1, MOVE_CFG.maxSimSteps do
        input.jumpPressed = i == 1
        input.jumpHeld = (i <= 2) or ((clone.vy or 0) > 0)
        input.x = i <= switchStep and dirA or dirB
        Platformer.step(clone, input, map, params, STEP)
        if i > 4 and clone.grounded then
            return clone, true
        end
        if clone.y > body.y + MOVE_CFG.fallLimit then
            return clone, false
        end
    end
    return clone, false
end

local function scoreLanding(map, startX, startY, body)
    if not body or not body.grounded then
        return 0
    end
    local up = (startY - body.y) / TILE
    if up < 0.75 then
        return 0
    end
    local score = up * 40 - math.abs(body.x - startX) * 1.5
    local col, row = colOfX(body.x), rowOfY(body.y)
    for r = row - 1, row + 2 do
        if isSolidCell(cellAtMap(map, col, r)) and not isSolidCell(cellAtMap(map, col, r - 1)) then
            local left, right = runBoundsAt(map, col, r)
            if left then
                local lx, rx = (left - 1) * TILE, right * TILE
                local margin = math.min(body.x - lx, rx - body.x)
                if margin > 0 then
                    score = score + math.min(margin, 3 * TILE) / TILE * 6
                end
            end
            break
        end
    end
    return score
end

local function preferDirection(map, x, y)
    local row, cols = rowOfY(y), mapColsOf(map)
    for r = row - 1, row - MOVE_CFG.lookUpRows, -1 do
        local bestX, bestD, bestEdge = nil, nil, nil
        local c = 1
        while c <= cols do
            if not isSolidCell(cellAtMap(map, c, r)) then
                c = c + 1
            else
                local left = c
                while c < cols and isSolidCell(cellAtMap(map, c + 1, r)) do
                    c = c + 1
                end
                local lx, rx = (left - 1) * TILE, c * TILE
                local cx = (lx + rx) / 2
                local dist = math.abs(cx - x)
                if bestD == nil or dist < bestD then
                    bestD, bestX = dist, cx
                    if x < lx then
                        bestEdge = lx - x
                    elseif x > rx then
                        bestEdge = x - rx
                    else
                        bestEdge = 0
                    end
                end
                c = c + 1
            end
        end
        if bestX then
            local gap = bestEdge / TILE
            if math.abs(bestX - x) < 0.5 * TILE then
                return 0, gap
            end
            return bestX > x and 1 or -1, gap
        end
    end
    return 0, 0
end

local function searchPlan(tower, st)
    local body, map = rawget(tower, "body"), simMapFor(tower)
    if not (body and map) then
        return nil
    end
    local params = rawget(tower, "params") or {}
    local startX, startY = body.x, body.y
    pcall(TowerMap.ensure, map, rowOfY(startY) - 40)
    if (st.fails or 0) >= 3 then
        local dir = ((st.fails or 0) % 2 == 0) and 1 or -1
        st.fails = 0
        return { state = "runup", preDir = dir, preSteps = 0, dirA = dir, switchStep = 99, dirB = dir }
    end
    local prefDir, prefDist = preferDirection(map, startX, startY)
    local order = prefDir < 0 and { -1, 1 } or { 1, -1 }
    local preOpts = {}
    for i, value in ipairs(MOVE_CFG.preOpts) do
        preOpts[i] = value
    end
    local walkSpeed = params.run or 200
    local est = math.min(80, (prefDist or 0) / (walkSpeed * STEP))
    table.sort(preOpts, function(a, b)
        return math.abs(a - est) < math.abs(b - est)
    end)
    local best, bestScore, t0 = nil, 0, os.clock()
    local stop = false
    for _, preSteps in ipairs(preOpts) do
        local preDirs = preSteps == 0 and { 0 } or order
        for _, preDir in ipairs(preDirs) do
            for _, dirA in ipairs(order) do
                if preSteps == 0 or dirA == preDir then
                    for _, sw in ipairs(MOVE_CFG.switchOpts) do
                        for _, keep in ipairs({ 1, 0 }) do
                            local dirB = keep == 1 and dirA or 0
                            local landedBody, landed = runPolicy(body, map, params, preDir, preSteps, dirA, sw, dirB)
                            if landed then
                                local score = scoreLanding(map, startX, startY, landedBody)
                                if score > bestScore then
                                    bestScore = score
                                    best = { state = "runup", preDir = preDir, preSteps = preSteps,
                                        dirA = dirA, switchStep = sw, dirB = dirB, score = score }
                                end
                            end
                            if os.clock() - t0 > MOVE_CFG.simBudget then
                                stop = true
                                break
                            end
                        end
                        if stop then break end
                    end
                end
                if stop then break end
            end
            if stop then break end
        end
        if stop then break end
    end
    if not best then
        local dir = prefDir ~= 0 and prefDir or 1
        return { state = "runup", preDir = dir, preSteps = 20, dirA = dir, switchStep = 18, dirB = 0 }
    end
    return best
end

local function finishPlan(tower, st, plan)
    local body = tower.body
    local up = body and plan.startY and ((plan.startY - body.y) / TILE) or 0
    st.plan = nil
    st.fails = up > 0.75 and 0 or ((st.fails or 0) + 1)
end

local function moveInput(tower, st)
    local out = { x = 0, down = false, jumpHeld = false, jumpPressed = false }
    local body = rawget(tower, "body")
    if not body or rawget(tower, "leaving") or STATE.paused or not STATE.running then
        st.plan = nil
        return out
    end
    local lobby = rawget(tower, "lobby")
    if lobby and type(lobby.getOpenMenu) == "function" then
        local ok, menu = pcall(lobby.getOpenMenu, lobby)
        if ok and menu ~= nil then
            st.plan = nil
            return out
        end
    end
    local now, plan = os.clock(), st.plan
    if not plan then
        if body.grounded then
            plan = searchPlan(tower, st)
            if plan then
                plan.t0, plan.startX, plan.startY = now, body.x, body.y
                st.plan = plan
            end
        end
        return out
    end
    if plan.state == "runup" then
        if not body.grounded then
            plan.state, plan.t0 = "air", now
        elseif now - plan.t0 >= plan.preSteps * STEP then
            plan.state, plan.jumpAt = "jump", now
            out.jumpPressed, out.jumpHeld = true, true
            return out
        else
            out.x = plan.preDir
            return out
        end
    end
    if plan.state == "jump" then
        out.jumpPressed, out.jumpHeld, out.x = true, true, plan.dirA
        if not body.grounded then
            plan.state, plan.t0 = "air", now
        elseif now - (plan.jumpAt or now) > 0.25 then
            st.plan = nil
            st.fails = (st.fails or 0) + 1
        end
        return out
    end
    local elapsed = now - (plan.t0 or now)
    out.x = elapsed / STEP < plan.switchStep and plan.dirA or plan.dirB
    out.jumpHeld = (body.vy or 0) > 0
    if body.grounded and elapsed > 0.12 then
        finishPlan(tower, st, plan)
    elseif elapsed > MOVE_CFG.maxAirTime then
        st.plan = nil
        st.fails = (st.fails or 0) + 1
    end
    return out
end

local function installMoveInput(tower)
    if not tower or rawget(tower, "__pxMoveInstalled") then
        return
    end
    local state = { plan = nil, fails = 0 }
    rawset(tower, "__pxMoveState", state)
    rawset(tower, "__pxMoveInstalled", true)
    rawset(tower, "__pxOrigReadInput", rawget(tower, "readInput"))
    tower.readInput = function(self)
        local current = rawget(self, "__pxMoveState")
        if not current then
            return { x = 0, down = false, jumpHeld = false, jumpPressed = false }
        end
        local ok, result = pcall(moveInput, self, current)
        if ok and type(result) == "table" then
            return result
        end
        return { x = 0, down = false, jumpHeld = false, jumpPressed = false }
    end
end

local function uninstallMoveInput(tower)
    if not tower or not rawget(tower, "__pxMoveInstalled") then
        return
    end
    rawset(tower, "__pxMoveInstalled", nil)
    rawset(tower, "__pxMoveState", nil)
    rawset(tower, "readInput", rawget(tower, "__pxOrigReadInput"))
    rawset(tower, "__pxOrigReadInput", nil)
end

local function realMoveClimb(limit)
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
    STATE.abortReason = nil
    setCalm(tower, CONFIG.calm)
    installMoveInput(tower)
    log(("开始移动 %d → %d"):format(currentStep(tower), top))
    local ok, err = xpcall(function()
        while STATE.running and STATE.runId == runId do
            local active = STATE.tower
            if active and active ~= tower then
                uninstallMoveInput(tower)
                tower = active
                installMoveInput(tower)
            end
            if STATE.abortReason then
                notify(STATE.abortReason, false)
                return
            end
            if currentStep(tower) >= top then
                break
            end
            task.wait(0.1)
        end
        if STATE.running and STATE.runId == runId and not STATE.abortReason then
            notify(("完成：本地 %d 层"):format(currentStep(STATE.tower or tower)))
        end
    end, debug.traceback)
    uninstallMoveInput(STATE.tower or tower)
    STATE.busy = false
    if STATE.runId == runId then
        STATE.running, STATE.paused = false, false
    end
    if not ok and STATE.runId == runId then
        notify("移动中断：" .. tostring(err):match("^[^\r\n]*"), false)
    end
end

local function teleportClimb(limit)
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
    if not (TowerMap or (tower.stacked == false and compiledSpots(tower))) then
        notify("落点数据未加载，无法传送", false)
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
    STATE.abortReason = nil
    setCalm(tower, CONFIG.calm)
    if serverFresh(STATE.server, 2) and serverMismatch(tower) then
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
            if STATE.abortReason then
                if STATE.server and (STATE.server.step ~= nil or STATE.server.x ~= nil) then
                    warpToServer(STATE.tower)
                    log(("已回退到服务端 %s 层"):format(tostring(serverStep())))
                end
                notify(STATE.abortReason, false)
                return
            end
            attempts = attempts + 1
            local token = STATE.warpSeq
            landed = landed + runSegment(from, top, token, runId)
            if STATE.abortReason then
                if STATE.server and (STATE.server.step ~= nil or STATE.server.x ~= nil) then
                    warpToServer(STATE.tower)
                    log(("已回退到服务端 %s 层"):format(tostring(serverStep())))
                end
                notify(STATE.abortReason, false)
                return
            end
            if not (STATE.running and STATE.runId == runId) then
                return
            end
            if STATE.warpSeq == token then
                break
            end
            local corrected = serverStep()
            notify(("服务端纠正到 %d 层，继续"):format(corrected), false)
            task.wait(0.25)
            from = math.max(currentStep(STATE.tower), corrected)
            if from >= top then
                break
            end
        end

        local active = STATE.tower or tower
        if active and serverFresh(STATE.server, 2) and type(STATE.server.step) == "number"
            and currentStep(active) ~= serverStep() then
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

local function climb(limit)
    if CONFIG.realMove then
        return realMoveClimb(limit)
    end
    return teleportClimb(limit)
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
    if not (TowerMap or (tower.stacked == false and compiledSpots(tower))) then
        notify("落点数据未加载，无法传送", false)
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
    if STATE.tower ~= self then
        STATE.server = nil
        if self and self.stacked ~= false then
            STATE.server = {
                tower = self,
                step = currentStep(self),
                x = self.body and self.body.x or 0,
                y = self.body and self.body.y or 0,
                best = tonumber(self.best) or 0,
                gifts = {},
                giftMask = tonumber(self.gifts) or 0,
                init = true,
            }
        end
    end
    STATE.tower = self
    if not STATE.uiBuilt and buildUi then
        local now = os.clock()
        if now >= (STATE.uiRetryAt or 0) then
            STATE.uiRetryAt = now + 1
            local uiOk, uiErr = pcall(buildUi)
            if uiOk then
                STATE.uiBuilt = true
            elseif not STATE.uiErrLogged then
                STATE.uiErrLogged = true
                log("界面加载失败: " .. tostring(uiErr))
            end
        end
    end
    hookTowerUploads(self)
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
        if type(payload) == "table" and type(name) == "string" then
            local tracked = name == "TowerWarp" or name == "TowerBest" or name == "TowerGift" or name == "TowerLost"
            local point = tracked and ensureServer(self) or nil
            if name == "TowerWarp" then
                STATE.server = {
                    tower = self,
                    step = tonumber(payload.step),
                    x = tonumber(payload.x),
                    y = tonumber(payload.y),
                    best = point and point.best,
                    gifts = point and point.gifts,
                    giftMask = point and point.giftMask,
                    at = os.clock(),
                    warpAt = os.clock(),
                }
                STATE.events.warp = STATE.events.warp + 1
                STATE.warpSeq = STATE.warpSeq + 1
                if STATE.running and CONFIG.stopOnServerWarp then
                    STATE.abortReason = ("服务端纠正到 %s 层，已回退并停止"):format(
                        tostring(STATE.server.step or 0)
                    )
                end
                log(("服务端数据 step=%s x=%s y=%s"):format(
                    tostring(STATE.server.step),
                    tostring(STATE.server.x),
                    tostring(STATE.server.y)
                ))
            elseif name == "TowerBest" and point then
                point.best = math.max(tonumber(point.best) or 0, tonumber(payload.best) or 0)
                if point.best > (tonumber(point.step) or 0) then
                    point.step = math.min(currentStep(self), point.best)
                    point.x, point.y = nil, nil
                end
                STATE.events.best = STATE.events.best + 1
                log(("服务端 best=%d"):format(point.best))
            elseif name == "TowerGift" and point then
                local step = tonumber(payload.step)
                point.gifts = point.gifts or {}
                point.gifts[step or 0] = true
                if step and step > (tonumber(point.step) or 0) then
                    point.step = step
                    point.x, point.y = nil, nil
                end
                STATE.events.gift = STATE.events.gift + 1
                log(("服务端奖励 step=%s"):format(tostring(step)))
            elseif name == "TowerLost" and point then
                point.lostSince = tonumber(payload.since) or 0
                point.lostAt = os.clock()
                STATE.events.lost = STATE.events.lost + 1
                STATE.lostSeq = STATE.lostSeq + 1
                log(("服务端请求补路径 since=%s"):format(tostring(payload.since)))
            elseif name == "TowerPeers" then
                STATE.events.peers = STATE.events.peers + 1
            end
        end
        return originalOnEvent(self, name, payload)
    end
    Tower.onEvent = hookedOnEvent
end

local originalGoCheckpoint = Tower.goCheckpoint
local hookedGoCheckpoint
if type(originalGoCheckpoint) == "function" then
    hookedGoCheckpoint = function(self, step)
        recordUpload("TowerCheckpoint", { step = step })
        return originalGoCheckpoint(self, step)
    end
    Tower.goCheckpoint = hookedGoCheckpoint
end

local originalRequestLeave = Tower.requestLeave
local hookedRequestLeave
if type(originalRequestLeave) == "function" then
    hookedRequestLeave = function(self, ...)
        recordUpload("TowerLeave", {})
        return originalRequestLeave(self, ...)
    end
    Tower.requestLeave = hookedRequestLeave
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
        if STATE.server and STATE.server.lostSince then
            return "同步"
        end
        if serverMismatch(STATE.tower) then
            return "校验"
        end
        return "运行"
    end
    return STATE.infiniteJump and "跳" or "待机"
end

local function uploadText()
    local uploads = STATE.uploads
    local tower = STATE.tower
    if tower and tower.stacked == false then
        return "本地"
    end
    if uploads.unconfirmed then
        return ("漏传#%d"):format(uploads.unconfirmed)
    end
    local last = uploads.last
    if not last then
        return "-"
    end
    local seq = tonumber(last.seq)
    return seq and ("%s#%d"):format(last.kind, seq) or tostring(last.kind)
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
    if tower.stacked == false then
        notify("普通塔无服务端同步", false)
        return
    end
    stopClimb()
    waitIdle(1)
    if STATE.server and type(STATE.server.step) == "number"
        and (serverMismatch(tower) or STATE.server.step ~= currentStep(tower)) then
        notify(warpToServer(tower) and "已同步到服务端位置" or "同步失败", false)
        return
    end
    local requested = requestServerCheck(tower)
    if requested then
        notify("已请求服务端校验", true)
    elseif STATE.server and type(STATE.server.step) == "number" then
        notify("本地与服务端一致", true)
    else
        notify("没有可用检查点", false)
    end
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

buildUi = function()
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
        toggleItem("屏蔽震动", "lucide:vibrate-off", CONFIG.suppressHaptics, function(value)
            CONFIG.suppressHaptics = value == true
            applyHaptics()
            log("屏蔽震动: " .. tostring(CONFIG.suppressHaptics))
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
                { Name = "上传", Get = uploadText },
                { Name = "状态", Get = statusText },
            },
        }, false)
    end)
end

-- 界面延迟到游戏主线程（首次 Tower.update）创建，避免执行器线程缺少 Instance capability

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
    if hookedGoCheckpoint and Tower.goCheckpoint == hookedGoCheckpoint then
        Tower.goCheckpoint = originalGoCheckpoint
    end
    if hookedRequestLeave and Tower.requestLeave == hookedRequestLeave then
        Tower.requestLeave = originalRequestLeave
    end
    if originalNamecall and type(hookmetamethod) == "function" then
        pcall(function()
            hookmetamethod(game, "__namecall", originalNamecall)
        end)
    end
    STATE.wrapped = {}
    uninstallMoveInput(STATE.tower)
    if Haptics and type(originalHapticsPlay) == "function" then
        Haptics.play = originalHapticsPlay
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
    uploads = function()
        return STATE.uploads
    end,
    events = function()
        return STATE.events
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
    vibration = function(value)
        CONFIG.suppressHaptics = value ~= false
        applyHaptics()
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
