--!nocheck
--[[ Pixel Zombie Arena · 塔模式自动爬塔 / 逐格传送
  界面由 GitHub MiniBlock 链接加载，核心 TowerX hook 保持不变。
  update 与 onEvent 包一层即可拿到实例并捕获 TowerWarp，无需 getgc。
  传送用 TowerMap.stepSpot + 真实落地，服务端纠正时以它的位置继续。 ]]

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RS         = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp         = Players.LocalPlayer

local CFG = {
	dropThen = 8,      -- 先抬到平台上方多少 px 再落下
	stepDelay = 0.14,  -- 落地后停顿
	waitLand = 0.35,   -- 等落地超时
	landTries = 2,     -- 同一层重试次数
	giftWait = 1.2,    -- 里程碑等奖励时间
	settle = 1.5,      -- 收尾等待
	calm = true,       -- 屏蔽雪球与风
	targetStep = 0,    -- 目标层，0 = 塔顶
	maxStep = 0,       -- 安全上限，0 = 不限
	serverRetry = 6,   -- 被服务端纠正后重来次数
}

local RT = { tower = nil, running = false, paused = false, jump = false, server = nil, warpSeq = 0 }

local setClipboard = setclipboard or toclipboard or set_clipboard
local function clip(fmt, ...)
	local text = select("#", ...) > 0 and string.format(fmt, ...) or fmt
	pcall(function() if setClipboard then setClipboard(text) end end)
	pcall(function() print("[TowerX] " .. text) end)
end

-- 塔 UI 使用 GitHub 上的 MiniBlock，而不是本地旧目录。
local MINIBLOCK_URL =
	"https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/MiniBlock.luau"
local MiniBlock
do
	local ok, result = pcall(function()
		local source = game:HttpGet(MINIBLOCK_URL)
		local chunk = loadstring(source, "@MiniBlock.luau")
		return chunk and chunk()
	end)
	if ok and type(result) == "table" and result.Menu then
		MiniBlock = result
	else
		clip("MiniBlock 加载失败，塔脚本继续无界面运行")
	end
end

-- 覆盖式加载：重复执行时先收掉上一份（球、连接、hook），避免叠出多个
local env = nil
pcall(function() env = getgenv() end)
local connections = {}

do
	local previous = env and env.__TowerXState
	if previous then
		pcall(function() previous.stop() end)
		pcall(function() previous.cleanup() end)
		env.__TowerXState = nil
	end
	local containers = {}
	local playerGui = lp:FindFirstChild("PlayerGui")
	if playerGui then table.insert(containers, playerGui) end
	pcall(function() table.insert(containers, game:GetService("CoreGui")) end)
	for _, container in ipairs(containers) do
		if container then
			for _, child in ipairs(container:GetChildren()) do
				if child.Name == "TowerXUi" then
					pcall(function() child:Destroy() end)
				end
			end
		end
	end
end

--==========================================================================
-- 界面
--==========================================================================
local C = {
	idle  = Color3.fromRGB(38, 150, 92),
	run   = Color3.fromRGB(228, 132, 52),
	pause = Color3.fromRGB(180, 160, 64),
	jump  = Color3.fromRGB(150, 92, 200),
	done  = Color3.fromRGB(52, 132, 210),
	panel = Color3.fromRGB(66, 76, 96),
	deep  = Color3.fromRGB(40, 46, 60),
	blue  = Color3.fromRGB(66, 128, 208),
	teal  = Color3.fromRGB(52, 148, 150),
	green = Color3.fromRGB(44, 158, 100),
	gray  = Color3.fromRGB(96, 104, 120),
	text  = Color3.fromRGB(240, 244, 250),
	muted = Color3.fromRGB(176, 186, 202),
	edge  = Color3.fromRGB(126, 140, 166),
}

local function setStatus() end
local climb, toggle, jumpTo

--==========================================================================
-- 模块 hook
--==========================================================================
local TowerMap
pcall(function()
	local ok, m = pcall(require, RS:WaitForChild("Shared"):WaitForChild("TowerMap"))
	if ok then TowerMap = m end
end)

local Tower
do
	local ps = lp:FindFirstChild("PlayerScripts")
	local client = ps and ps:FindFirstChild("Client")
	local ok, m = pcall(require, client and client:FindFirstChild("Tower"))
	Tower = (ok and type(m) == "table") and m or nil
end

if not Tower then
	setStatus("塔\n✗", C.idle)
	clip("require Client.Tower 失败")
	return
end

local originalUpdate = Tower.update
Tower.update = function(self, dt)
	RT.tower = self
	if RT.jump then
		local body = self.body
		if body and not body.grounded then
			local p = self.params or {}
			local speed = math.sqrt(2 * (p.gravity or 1700) * (p.jumpHeight or 100))
			if (body.vy or 0) > -speed * 0.5 then body.vy = -speed end
		end
	end
	-- 游戏 update 出错不向外抛，只记一次堆栈
	local ok, err = xpcall(function() return originalUpdate(self, dt) end, debug.traceback)
	if not ok and not RT.errLogged then
		RT.errLogged = true
		clip("⚠ Tower.update 报错:\n" .. tostring(err))
	end
end

local originalOnEvent = Tower.onEvent
if type(originalOnEvent) == "function" then
	Tower.onEvent = function(self, name, payload)
		if name == "TowerWarp" and type(payload) == "table" then
			RT.server = { step = tonumber(payload.step), x = tonumber(payload.x), y = tonumber(payload.y) }
			RT.warpSeq = RT.warpSeq + 1
		end
		return originalOnEvent(self, name, payload)
	end
end

--==========================================================================
-- 工具
--==========================================================================
local function towerTop(tower)
	local def = (tower and tower.def) or {}
	if type(def.topStep) == "number" and def.topStep > 0 then return def.topStep end
	local highest = 0
	for _, m in ipairs(def.milestones or {}) do
		if type(m.step) == "number" and m.step > highest then highest = m.step end
	end
	return highest > 0 and highest or 400
end

-- 精灵不能删：updateElves 会按 chunk 的 elfFrom/elfTo 下标反查，置空就 nil.y
local function calm(tower)
	if CFG.calm then
		if not rawget(tower, "__txThrow") then
			rawset(tower, "__txThrow", tower.throwSnowball)
			tower.throwSnowball = function() end
		end
	elseif rawget(tower, "__txThrow") then
		tower.throwSnowball = tower.__txThrow
		rawset(tower, "__txThrow", nil)
	end
	if not CFG.calm then return end

	local wind = tower.map and tower.map.wind
	if type(wind) == "table" then
		for i = #wind, 1, -1 do wind[i] = nil end
	end
	local snowballs = tower.snowballs
	if type(snowballs) == "table" then
		for i = #snowballs, 1, -1 do
			pcall(function()
				if snowballs[i].view then snowballs[i].view:Destroy() end
			end)
			snowballs[i] = nil
		end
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
	if not (TowerMap and tower.map and tower.body) then return false end
	local x, y = TowerMap.stepSpot(tower.map, step)
	if not x then return false end
	resetBody(tower.body, x, y - CFG.dropThen)
	return true
end

local function warpToServer(tower)
	if not RT.server or not tower.body then return false end
	local point = RT.server
	if type(point.x) == "number" and type(point.y) == "number" then
		resetBody(tower.body, point.x, point.y)
		return true
	end
	return type(point.step) == "number" and teleportStep(tower, math.floor(point.step))
end

local function milestoneBit(tower, step)
	if not bit32 then return nil end
	for i, m in ipairs((tower.def or {}).milestones or {}) do
		if m.step == step then return bit32.lshift(1, i - 1) end
	end
	return nil
end

local function hasGift(tower, step)
	local bit = milestoneBit(tower, step)
	return not bit or bit32.band(tower.gifts or 0, bit) ~= 0
end

-- 落到指定层并校验本地 step；没落住重试一次
local function landAt(tower, step)
	for _ = 1, CFG.landTries do
		if not teleportStep(tower, step) then return false end
		local deadline = os.clock() + CFG.waitLand
		while os.clock() < deadline do
			if tower.body and tower.body.grounded then break end
			task.wait()
		end
		if tower.body and tower.body.surface == "^" then task.wait(0.05) end
		if math.floor(tower.step or 0) == step then return true end
		task.wait(0.03)
	end
	return math.floor(tower.step or 0) == step
end

local function pauseGate()
	while RT.paused and RT.running do task.wait(0.1) end
	return RT.running
end

--==========================================================================
-- 爬升
--==========================================================================
local function runSegment(tower, from, top, token)
	local placed, skipped = 0, 0
	for step = from + 1, top do
		if not pauseGate() then break end
		if RT.warpSeq ~= token then break end

		placed = placed + 1
		local landed = landAt(tower, step)

		if landed and milestoneBit(tower, step) then
			local deadline = os.clock() + CFG.giftWait
			while os.clock() < deadline and not hasGift(tower, step) do task.wait(0.1) end
			clip(hasGift(tower, step) and ("  ✓ 第 %d 层奖励已到"):format(step)
				or ("  · 第 %d 层奖励未到，稍后补领"):format(step))
		end

		if not landed then
			skipped = skipped + 1
			if skipped <= 5 or skipped % 25 == 0 then
				clip("  ⚠ 第 %d 层没落住（当前 %s）", step, tostring(tower.step))
			end
		end

		if placed % 25 == 0 then
			setStatus("传\n" .. step, C.run)
			clip("  step=%d 本地=%s 服务端=%s 跳过=%d", step, tostring(tower.step),
				RT.server and tostring(RT.server.step) or "-", skipped)
		end
		task.wait(CFG.stepDelay)
	end
	return placed
end

climb = function(limit)
	if RT.running then return end
	local tower = RT.tower
	if not (tower and tower.body and TowerMap) then
		clip("还没进塔")
		return
	end

	RT.running, RT.paused = true, false
	calm(tower)

	local top = tonumber(limit) or CFG.targetStep or 0
	if top <= 0 then top = towerTop(tower) end
	if CFG.maxStep > 0 then top = math.min(top, CFG.maxStep) end

	local from = math.max(0, math.floor(tower.step or 0))
	local bestBefore, giftsBefore = tower.best or 0, tower.gifts or 0
	clip(("开始 %d → %d%s"):format(from, top, tower.def and tower.def.hard and "（困难塔）" or ""))

	local placed, attempts = 0, 0
	while RT.running and attempts < CFG.serverRetry do
		attempts = attempts + 1
		local token = RT.warpSeq
		placed = placed + runSegment(tower, from, top, token)
		if not RT.running or RT.warpSeq == token then break end

		local serverStep = math.floor((RT.server and RT.server.step) or 0)
		clip(("服务端纠正到 %d 层，继续"):format(serverStep))
		from = math.max(from, serverStep)
		if from >= top then break end
	end

	-- 收尾：本地与服务端不一致则以服务端为准
	if RT.server and type(RT.server.step) == "number"
		and math.floor(tower.step or 0) ~= math.floor(RT.server.step) then
		clip(("对齐：本地 %d → 服务端 %d"):format(math.floor(tower.step or 0), RT.server.step))
		warpToServer(tower)
		task.wait(CFG.waitLand + CFG.stepDelay)
	end

	task.wait(CFG.settle)

	-- 补领：楼层到过但奖励位没置上的
	local recovered = 0
	if bit32 then
		for i, m in ipairs((tower.def or {}).milestones or {}) do
			local bit = bit32.lshift(1, i - 1)
			if bit32.band(tower.gifts or 0, bit) == 0
				and math.floor(tower.step or 0) >= m.step then
				clip(("补领第 %d 层…"):format(m.step))
				landAt(tower, m.step)
				local deadline = os.clock() + CFG.giftWait
				while os.clock() < deadline and bit32.band(tower.gifts or 0, bit) == 0 do
					task.wait(0.1)
				end
				if bit32.band(tower.gifts or 0, bit) ~= 0 then recovered = recovered + 1 end
			end
		end
	end

	RT.running = false
	setStatus("传\n✓", C.done)
	clip("完成 %d 格，本地 %s，补领 %d", placed, tostring(tower.step), recovered)
	clip("服务端 best %d → %d   gifts %d → %d", bestBefore, tower.best or 0,
		giftsBefore, tower.gifts or 0)
end

toggle = function()
	if RT.running then
		RT.paused = not RT.paused
		clip(RT.paused and "已暂停" or "继续")
	else
		task.spawn(climb)
	end
end

jumpTo = function(step)
	step = tonumber(step)
	local tower = RT.tower
	if not (tower and tower.body and TowerMap and step) then return clip("还没进塔") end
	RT.running, RT.paused = false, false
	calm(tower)
	if teleportStep(tower, step) then
		task.wait(0.5)
		clip(("已传送到 %d 层（本地 %s）"):format(step, tostring(tower.step)))
	else
		clip(("第 %d 层不存在"):format(step))
	end
end

local function nextCheckpoint()
	local tower = RT.tower
	if not tower then return nil end
	local current, found = math.floor(tower.step or 0), nil
	for _, m in ipairs((tower.def or {}).milestones or {}) do
		if m.step > current and (not found or m.step < found) then found = m.step end
	end
	return found
end

local function buildUi()
	if not MiniBlock then
		return
	end
	pcall(function()
		MiniBlock:UseConfig("TowerX_" .. tostring(game.PlaceId), { Fresh = true })
	end)
	local menu = MiniBlock:Menu("塔", {
		{
			Name = "开始 / 暂停",
			Type = "button",
			Icon = "lucide:play",
			Callback = function()
				toggle()
			end,
		},
		{
			Name = "停止",
			Type = "button",
			Icon = "lucide:pause",
			Callback = function()
				RT.running, RT.paused = false, false
				clip("已停止")
			end,
		},
		{
			Name = "无限跳",
			Type = "toggle",
			Status = false,
			Default = RT.jump,
			Icon = "lucide:zap",
			Callback = function(value)
				RT.jump = value == true
				clip("无限跳: %s", tostring(RT.jump))
			end,
		},
		{
			Name = "屏蔽雪球与风",
			Type = "toggle",
			Status = false,
			Default = CFG.calm,
			Icon = "lucide:shield",
			Callback = function(value)
				CFG.calm = value == true
				local tower = RT.tower
				if tower then
					calm(tower)
				end
			end,
		},
		{
			Name = "目标楼层",
			Type = "input",
			Icon = "lucide:map",
			Placeholder = "0 = 塔顶",
			Default = tostring(CFG.targetStep or 0),
			Callback = function(value)
				CFG.targetStep = tonumber(value) or 0
				clip("目标楼层: %d", CFG.targetStep)
			end,
		},
		{
			Name = "传送到目标",
			Type = "button",
			Icon = "lucide:arrow-right",
			Callback = function()
				local target = tonumber(CFG.targetStep)
				if target and target > 0 then
					jumpTo(target)
				else
					clip("请先输入目标楼层")
				end
			end,
		},
		{
			Name = "下一个检查点",
			Type = "button",
			Icon = "lucide:chevron-right",
			Callback = function()
				local checkpoint = nextCheckpoint()
				if checkpoint then
					jumpTo(checkpoint)
				else
					clip("没有更上层的检查点")
				end
			end,
		},
		{
			Name = "直接到顶",
			Type = "button",
			Icon = "lucide:rocket",
			Callback = function()
				RT.running, RT.paused = false, false
				task.spawn(climb, 0)
			end,
		},
		{
			Name = "同步服务端",
			Type = "button",
			Icon = "lucide:refresh",
			Callback = function()
				local tower = RT.tower
				if tower then
					warpToServer(tower)
				end
			end,
		},
		{
			Name = "离开塔",
			Type = "button",
			Icon = "lucide:logout",
			Callback = function()
				local tower = RT.tower
				if tower and tower.requestLeave then
					tower:requestLeave()
				end
			end,
		},
	}, { Icon = "lucide:gamepad" })
	if menu then
		menu:Toggle()
	end
	pcall(function()
		MiniBlock:SetToggleStatus({
			Time = false,
			Uptime = false,
			Errors = false,
			Fields = {
				{
					Name = "塔",
					Get = function()
						local tower = RT.tower
						return tower and tostring(math.floor(tonumber(tower.step) or 0)) or "-"
					end,
				},
				{
					Name = "状态",
					Get = function()
						if RT.paused then
							return "暂停"
						end
						if RT.running then
							return "运行"
						end
						return RT.jump and "跳" or "待机"
					end,
				},
			},
		}, false)
	end)
end

pcall(buildUi)

--==========================================================================
-- 状态与接口
--==========================================================================
pcall(function()
	local env = getgenv()
	if not env then return end
	env.TowerX = {
		config = CFG,
		tower = function() return RT.tower end,
		body = function() return RT.tower and RT.tower.body end,
		server = function() return RT.server end,
		go = function(step) RT.running = false; task.spawn(climb, step) end,
		jumpTo = jumpTo,
		nextCheckpoint = nextCheckpoint,
		setTarget = function(v) CFG.targetStep = tonumber(v) or 0 end,
		pause = function() if RT.running then RT.paused = true end end,
		resume = function() RT.paused = false end,
		stop = function() RT.running = false; RT.paused = false end,
		jump = function(v) RT.jump = (v ~= false) end,
		calm = function(v) CFG.calm = (v ~= false); if RT.tower then calm(RT.tower) end end,
		step = function(n) if RT.tower then return teleportStep(RT.tower, n) end end,
		sync = function() if RT.tower then return warpToServer(RT.tower) end end,
		leave = function() local t = RT.tower; if t and t.requestLeave then t:requestLeave() end end,
		stat = function() local t = RT.tower; return t and t.best, t and t.gifts, t and t.step end,
	}
end)

if env then
	env.__TowerXState = {
		stop = function()
			RT.running, RT.paused = false, false
		end,
		cleanup = function()
			for _, connection in ipairs(connections) do
				pcall(function() connection:Disconnect() end)
			end
			if MiniBlock and MiniBlock.Destroy then
				pcall(MiniBlock.Destroy, MiniBlock)
			end
			if originalUpdate then Tower.update = originalUpdate end
			if originalOnEvent then Tower.onEvent = originalOnEvent end
			local tower = RT.tower
			if tower and rawget(tower, "__txThrow") then
				tower.throwSnowball = tower.__txThrow
				rawset(tower, "__txThrow", nil)
			end
		end,
	}
end

clip("已就绪：MiniBlock 塔菜单（链接加载）")
