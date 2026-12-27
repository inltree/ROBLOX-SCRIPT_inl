--!nocheck
--[[
    Pixel Zombie Arena · 塔模式顺滑平移
    依赖 Client.Tower 与 Shared.TowerMap / Platformer；界面使用 MiniBlock。
    直接逐帧平移 body 到下一层平台，由游戏原逻辑发送 ClientState / TowerLand。
]]

local VERSION = "3.1.0"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    speed = 240, -- 平移速度 px/s（接近正常跑速）
    targetStep = 0, -- 目标楼层，0 = 塔顶
    calm = true, -- 屏蔽雪球与风
    suppressHaptics = true, -- 屏蔽游戏震动
    serverTimeout = 6, -- 长时间未收到服务端数据则回退
    serverGrace = 2, -- 超过服务端最佳后等待新成绩的宽限
}

local STATE = {
    tower = nil,
    menu = nil,
    running = false,
    paused = false,
    busy = false,
    smooth = nil,
    server = nil,
    warpSeq = 0,
    runId = 0,
    lastCalm = 0,
    leaderboards = {},
    personalBest = {},
    lastServerAt = 0,
    abortReason = nil,
}

local originalOnEvent
local buildUi

local CONFIG_NAME = "PixelZombie_" .. tostring(game.PlaceId)
local MENU_ID = "pixel-zombie-arena-tower"
local MINIBLOCK_URL =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
local MINIBLOCK_LOCAL = { "MiniBlock/MiniBlock.lua", "MiniBlock/loader/MiniBlock.lua" }

local MiniBlock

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
        local ok, source = pcall(function()
            return game:HttpGet(MINIBLOCK_URL)
        end)
        if ok then
            local library = runChunk(source, "MiniBlock.luau")
            if library then
                return library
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

if not Tower then
    notify("找不到 Client.Tower，请进塔后重试", false)
    return
end

local TILE = tonumber(Platformer and Platformer.TILE) or 33.333333333333336
local THIN = (Platformer and Platformer.THIN) or {
    ["="] = true, ["~"] = true, ["_"] = true, ["x"] = true, ["^"] = true,
}
local SOLID = (Platformer and Platformer.SOLID) or {
    ["#"] = true, ["<"] = true, [">"] = true,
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

local function towerTop(tower)
    local def = tower and tower.def
    if type(def) ~= "table" then
        return 0
    end
    local best = tonumber(def.topStep) or 0
    for _, milestone in ipairs(def.milestones or {}) do
        best = math.max(best, tonumber(milestone.step) or 0)
    end
    local goalStep = tonumber(tower and tower.topRows) or 0
    if goalStep <= 0 and type(def.rows) == "table" and #def.rows > 2 then
        goalStep = #def.rows - 2
    end
    best = math.max(best, goalStep, tonumber(tower.best) or 0)
    local boardKey = def.hard and "towerHard" or "tower"
    local board = tonumber(STATE.leaderboards[boardKey]) or 0
    if board <= 0 then
        board = tonumber(STATE.leaderboards[boardKey == "tower" and "towerHard" or "tower"]) or 0
    end
    return math.max(best, board)
end

local ensureServer, stopClimb, spotForStep

local function boardKeyOf(tower)
    local def = tower and tower.def
    return (def and def.hard) and "towerHard" or "tower"
end

local function readBoardData(tower, data, boardName)
    if type(data) ~= "table" or type(data.list) ~= "table" then
        return
    end
    boardName = boardName or boardKeyOf(tower)
    local maxStep, mine = 0, 0
    for _, row in ipairs(data.list) do
        if type(row) == "table" then
            local value = tonumber(row.value) or 0
            maxStep = math.max(maxStep, value)
            if row.id == LocalPlayer.UserId or row.userId == LocalPlayer.UserId then
                mine = math.max(mine, value)
            end
        end
    end
    if maxStep > 0 then
        STATE.leaderboards[boardName] = math.max(STATE.leaderboards[boardName] or 0, maxStep)
    end
    if mine > 0 then
        STATE.personalBest[boardName] = math.max(STATE.personalBest[boardName] or 0, mine)
        local point = ensureServer(tower)
        if point then
            point.best = math.max(tonumber(point.best) or 0, mine)
            point.personalBest = STATE.personalBest[boardName]
        end
    end
    STATE.lastServerAt = os.clock()
end

local function readLeaderboards(tower)
    local boards = tower and tower.lobby and tower.lobby.boards
    if type(boards) ~= "table" then
        return
    end
    for key, entry in pairs(boards) do
        local data = type(entry) == "table" and entry.data
        if type(data) == "table" and type(data.list) == "table" then
            local boardName = type(data.board) == "string" and data.board or tostring(key):match("^([^:]+)")
            if boardName == "tower" or boardName == "towerHard" then
                readBoardData(tower, data, boardName)
            end
        end
    end
end

local function serverBest(tower)
    local key = boardKeyOf(tower)
    local best = tonumber(tower and tower.best) or 0
    local point = STATE.server
    if point and point.tower == tower then
        best = math.max(best, tonumber(point.best) or 0)
    end
    best = math.max(best, tonumber(STATE.personalBest[key]) or 0)
    return best
end

local function requestBoard(tower)
    local lobby = tower and tower.lobby
    if lobby and type(lobby.requestLeaderboard) == "function" then
        pcall(lobby.requestLeaderboard, lobby, boardKeyOf(tower))
    end
end

local function rollbackTo(tower, target, reason)
    target = math.max(0, math.floor(tonumber(target) or 0))
    stopClimb()
    if STATE.smooth then
        STATE.smooth.active = false
    end
    local body = tower and tower.body
    if body then
        local okSpot, x, y = pcall(spotForStep, tower, target)
        if okSpot and type(x) == "number" and type(y) == "number" then
            body.x, body.y = x, y
            body.vx, body.vy = 0, 0
            body.grounded = true
            body.surfaceRow, body.mover = nil, nil
            body.stunUntil, body.windX = 0, 0
        end
        tower.step = target
    end
    STATE.abortReason = reason
    log(reason)
    notify(reason, false)
end

local function rollbackTarget(tower)
    local localStep = currentStep(tower)
    local best = serverBest(tower)
    if best > 0 and best < localStep then
        return best
    end
    return math.max(0, localStep - 1)
end

local function clearWind(tower)
    local wind = tower.map and tower.map.wind
    if type(wind) == "table" then
        for i = #wind, 1, -1 do
            wind[i] = nil
        end
    end
end

local function clearSnowballs(tower)
    local snowballs = tower.snowballs
    if type(snowballs) == "table" then
        for i = #snowballs, 1, -1 do
            local ball = snowballs[i]
            if type(ball) == "table" and ball.view then
                pcall(function()
                    ball.view:Destroy()
                end)
            end
            snowballs[i] = nil
        end
    end
end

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

spotForStep = function(tower, step)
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

ensureServer = function(tower)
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

local function zeroInput()
    return { x = 0, down = false, jumpHeld = false, jumpPressed = false }
end

local function installZeroInput(tower)
    if not tower or rawget(tower, "__pxZeroInput") then
        return
    end
    rawset(tower, "__pxOrigReadInput", rawget(tower, "readInput"))
    rawset(tower, "__pxZeroInput", true)
    tower.readInput = zeroInput
end

local function uninstallZeroInput(tower)
    if not tower or not rawget(tower, "__pxZeroInput") then
        return
    end
    rawset(tower, "__pxZeroInput", nil)
    rawset(tower, "readInput", rawget(tower, "__pxOrigReadInput"))
    rawset(tower, "__pxOrigReadInput", nil)
end

stopClimb = function()
    STATE.runId = STATE.runId + 1
    STATE.running = false
    STATE.paused = false
    if STATE.smooth then
        STATE.smooth.active = false
    end
end

local function waitIdle(timeout)
    local deadline = os.clock() + (timeout or 1)
    while STATE.busy and os.clock() < deadline do
        task.wait(0.05)
    end
end

local function smoothClimb(limit)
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
        notify("无法确定塔顶", false)
        return
    end
    local runId = STATE.runId + 1
    STATE.runId, STATE.running, STATE.paused, STATE.busy = runId, true, false, true
    setCalm(tower, CONFIG.calm)
    installZeroInput(tower)
    STATE.lastServerAt = os.clock()
    STATE.abortReason = nil
    pcall(readLeaderboards, tower)
    requestBoard(tower)
    local from = math.max(0, currentStep(tower))
    local steps = stepSequence(tower, from, top)
    log(("开始平滑移动 %d → %d（%d 层）"):format(from, top, #steps))
    local ok, err = xpcall(function()
        for _, step in ipairs(steps) do
            if not STATE.running or STATE.runId ~= runId then
                return
            end
            while STATE.paused and STATE.running and STATE.runId == runId do
                task.wait(0.1)
            end
            if not STATE.running or STATE.runId ~= runId then
                return
            end
            local active = STATE.tower
            if active and active ~= tower then
                uninstallZeroInput(tower)
                tower = active
                installZeroInput(tower)
            end
            if not (tower and tower.body) then
                return
            end
            if STATE.abortReason then
                notify(STATE.abortReason, false)
                return
            end
            local localStep = currentStep(tower)
            local best = serverBest(tower)
            local age = os.clock() - (STATE.lastServerAt or 0)
            if age >= CONFIG.serverTimeout or (best > 0 and localStep > best + 1 and age >= CONFIG.serverGrace) then
                local target = rollbackTarget(tower)
                rollbackTo(tower, target, ("服务端数据未更新，已回退到 %d 层"):format(target))
                return
            end
            local okSpot, targetX, targetY = pcall(spotForStep, tower, step)
            if okSpot and type(targetX) == "number" and type(targetY) == "number" then
                local body = tower.body
                local startX, startY = body.x, body.y
                local dist = math.sqrt((targetX - startX) ^ 2 + (targetY - startY) ^ 2)
                local duration = math.max(0.18, dist / (CONFIG.speed or 240))
                STATE.smooth = {
                    active = true,
                    tower = tower,
                    x1 = startX, y1 = startY,
                    x2 = targetX, y2 = targetY,
                    t0 = os.clock(), dur = duration,
                }
                while STATE.smooth.active and STATE.running and STATE.runId == runId do
                    task.wait()
                end
                if STATE.running and STATE.runId == runId then
                    waitFor(function()
                        local t = STATE.tower
                        return t ~= nil and t.body ~= nil and currentStep(t) == step
                    end, 0.35, 0.02)
                end
            end
            if STATE.paused and STATE.running and STATE.runId == runId then
                while STATE.paused and STATE.running and STATE.runId == runId do
                    task.wait(0.1)
                end
            end
            task.wait(0.02)
            if step % 25 == 0 then
                log(("step=%d 本地=%d 服务端=%d"):format(step, currentStep(STATE.tower), serverStep()))
            end
        end
        if STATE.running and STATE.runId == runId then
            notify(("完成：本地 %d 层"):format(currentStep(STATE.tower or tower)))
        end
    end, debug.traceback)
    STATE.smooth = nil
    local current = STATE.tower or tower
    if current and current.body then
        current.body.vx, current.body.vy = 0, 0
    end
    if current then
        uninstallZeroInput(current)
    end
    STATE.busy = false
    if STATE.runId == runId then
        STATE.running, STATE.paused = false, false
    end
    if not ok and STATE.runId == runId then
        notify("移动中断：" .. tostring(err):match("^[^\r\n]*"), false)
    end
end

local function toggle()
    if not STATE.running then
        task.spawn(smoothClimb)
        return
    end
    STATE.paused = not STATE.paused
    log(STATE.paused and "已暂停" or "继续")
end

local function slideTo(step)
    local target = tonumber(step)
    if not target or target <= 0 then
        notify("目标楼层无效", false)
        return false
    end
    stopClimb()
    waitIdle(1)
    task.spawn(smoothClimb, math.floor(target))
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

local function statusText()
    if STATE.paused then
        return "暂停"
    end
    if STATE.running then
        return "平移"
    end
    return "待机"
end

local function button(name, icon, callback)
    return { Name = name, Type = "button", Icon = icon, Callback = callback }
end

local function toggleItem(name, icon, value, callback)
    return { Name = name, Type = "toggle", Icon = icon, Default = value, Status = false, Callback = callback }
end

local function leaveTower()
    stopClimb()
    local tower = STATE.tower
    if tower and type(tower.requestLeave) == "function" then
        pcall(function()
            tower:requestLeave()
        end)
    end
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
        button("停止", "lucide:pause", function()
            stopClimb()
            notify("已停止")
        end),
        toggleItem("屏蔽雪球与风", "lucide:shield", CONFIG.calm, function(value)
            CONFIG.calm = value == true
            setCalm(STATE.tower, CONFIG.calm)
        end),
        toggleItem("屏蔽震动", "lucide:vibrate-off", CONFIG.suppressHaptics, function(value)
            CONFIG.suppressHaptics = value == true
            applyHaptics()
        end),
        {
            Name = "目标楼层",
            Type = "input",
            Icon = "lucide:map",
            Placeholder = "0 = 塔顶",
            Default = tostring(CONFIG.targetStep),
            Callback = function(value)
                CONFIG.targetStep = math.max(0, math.floor(tonumber(value) or 0))
            end,
        },
        button("平滑到目标", "lucide:arrow-right", function()
            if CONFIG.targetStep <= 0 then
                notify("请先输入目标楼层", false)
                return
            end
            slideTo(CONFIG.targetStep)
        end),
        button("下一个检查点", "lucide:chevron-right", function()
            local checkpoint = nextCheckpoint()
            if checkpoint then
                slideTo(checkpoint)
            else
                notify("没有更上层的检查点", false)
            end
        end),
        button("直接到顶", "lucide:rocket", function()
            stopClimb()
            task.spawn(smoothClimb, 0)
        end),
        button("离开塔", "lucide:logout", leaveTower),
    }, { Id = MENU_ID, Icon = "lucide:gamepad" })
    if not menu then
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
                { Name = "本地", Get = function()
                    local tower = STATE.tower
                    return tower and tostring(currentStep(tower)) or "-"
                end },
                { Name = "服务端", Get = function()
                    return STATE.server and tostring(STATE.server.step or "-") or "-"
                end },
                { Name = "塔顶", Get = function()
                    local top = towerTop(STATE.tower)
                    return top > 0 and tostring(top) or "-"
                end },
                { Name = "状态", Get = statusText },
            },
        }, false)
    end)
end

local originalUpdate = Tower.update
local hookedUpdate = function(self, dt)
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
            }
        end
    end
    STATE.tower = self
    if STATE.boardReadFor ~= self then
        STATE.boardReadFor = self
        pcall(readLeaderboards, self)
    end
    if CONFIG.calm then
        local now = os.clock()
        if now - STATE.lastCalm >= 0.5 then
            STATE.lastCalm = now
            setCalm(self, true)
        end
    end
    local smooth = STATE.smooth
    if smooth and smooth.active and smooth.tower == self and self.body then
        local body = self.body
        local alpha = math.clamp((os.clock() - smooth.t0) / smooth.dur, 0, 1)
        local k = alpha * alpha * (3 - 2 * alpha)
        body.x = smooth.x1 + (smooth.x2 - smooth.x1) * k
        body.y = smooth.y1 + (smooth.y2 - smooth.y1) * k
        body.vx, body.vy = 0, 0
        body.jumping, body.pushed = false, false
        body.stunUntil, body.windX = 0, 0
        body.surfaceRow, body.mover = nil, nil
        if alpha >= 1 then
            body.x, body.y = smooth.x2, smooth.y2
            body.grounded = true
            smooth.active = false
        else
            body.grounded = false
        end
    end
    if type(originalUpdate) ~= "function" then
        return
    end
    local ok, err = xpcall(originalUpdate, debug.traceback, self, dt)
    if not ok then
        if not STATE.errorLogged then
            STATE.errorLogged = true
            notify("Tower.update 报错：" .. tostring(err):match("^[^\r\n]*"), false)
        end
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
                    warpAt = os.clock(),
                }
                STATE.warpSeq = STATE.warpSeq + 1
                STATE.lastServerAt = os.clock()
                if STATE.running then
                    stopClimb()
                    notify(("服务端纠正到 %s 层，已回退"):format(
                        tostring(STATE.server.step or 0)
                    ), false)
                end
                log(("服务端纠正 step=%s x=%s y=%s"):format(
                    tostring(STATE.server.step), tostring(STATE.server.x), tostring(STATE.server.y)
                ))
            elseif name == "TowerBest" and point then
                STATE.lastServerAt = os.clock()
                point.best = math.max(tonumber(point.best) or 0, tonumber(payload.best) or 0)
                if point.best > (tonumber(point.step) or 0) then
                    point.step = math.min(currentStep(self), point.best)
                    point.x, point.y = nil, nil
                end
                log(("服务端 best=%d"):format(point.best))
            elseif name == "TowerGift" and point then
                STATE.lastServerAt = os.clock()
                log(("服务端奖励 step=%s"):format(tostring(payload.step)))
            elseif name == "TowerLost" then
                STATE.lastServerAt = os.clock()
                log(("服务端请求补路径 since=%s"):format(tostring(payload.since)))
            end
        end
        return originalOnEvent(self, name, payload)
    end
    Tower.onEvent = hookedOnEvent
end

local originalSetBoardData = Tower.setBoardData
local hookedSetBoardData
if type(originalSetBoardData) == "function" then
    hookedSetBoardData = function(self, data, boardId)
        pcall(readBoardData, self, data, boardId)
        return originalSetBoardData(self, data, boardId)
    end
    Tower.setBoardData = hookedSetBoardData
end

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
    uninstallZeroInput(STATE.tower)
    setCalm(STATE.tower, false)
    if Haptics and type(originalHapticsPlay) == "function" then
        Haptics.play = originalHapticsPlay
    end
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
    tower = function() return STATE.tower end,
    body = function() return STATE.tower and STATE.tower.body end,
    server = function() return STATE.server end,
    personalBest = function()
        local tower = STATE.tower
        return tower and STATE.personalBest[boardKeyOf(tower)] or nil
    end,
    go = function(step)
        stopClimb()
        task.spawn(smoothClimb, tonumber(step))
    end,
    jumpTo = slideTo,
    nextCheckpoint = nextCheckpoint,
    setTarget = function(value)
        CONFIG.targetStep = math.max(0, math.floor(tonumber(value) or 0))
    end,
    pause = function()
        if STATE.running then STATE.paused = true end
    end,
    resume = function() STATE.paused = false end,
    stop = stopClimb,
    calm = function(value)
        CONFIG.calm = value ~= false
        setCalm(STATE.tower, CONFIG.calm)
    end,
    vibration = function(value)
        CONFIG.suppressHaptics = value ~= false
        applyHaptics()
    end,
    leave = leaveTower,
    stat = function()
        local tower = STATE.tower
        return tower and tower.best, tower and tower.gifts, tower and tower.step
    end,
}

env.TowerX = api
env.__TowerXState = { stop = stopClimb, cleanup = cleanup }

local uiOk, uiErr = pcall(buildUi)
if not uiOk then
    log("界面加载失败: " .. tostring(uiErr))
end

log(("就绪 v%s"):format(VERSION))
