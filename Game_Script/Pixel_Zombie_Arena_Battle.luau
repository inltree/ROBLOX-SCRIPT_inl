--[[
    Pixel Zombie Arena · 战斗地图
    墙体无碰撞 + 镜头越过地图边界跟随
    getgc 不可用时回退 require(Shared.MapGeometry) 处理碰撞
]]

if type(getgenv) == "function" then
    local env = getgenv()
    if env.PZA_Battle_Noclip then
        return warn("[battle] 已运行")
    end
    env.PZA_Battle_Noclip = true
end

local RS = game:GetService("ReplicatedStorage")
local RUN = game:GetService("RunService")

local STATUS = { geom = false, view = false, ground = false }

local function scan(matchFn)
    if type(getgc) ~= "function" then
        return nil
    end
    local ok, list = pcall(getgc, true)
    if not ok or type(list) ~= "table" then
        return nil
    end
    for _, value in ipairs(list) do
        if type(value) == "table" then
            local matched, result = pcall(matchFn, value)
            if matched and result then
                return value
            end
        end
    end
    return nil
end

local function patchGeom(geom)
    if type(geom) ~= "table" then
        return false
    end
    geom.isWalkable = function()
        return true
    end
    geom.resolvePlayer = function(_, x, y)
        return x, y
    end
    return true
end

local function findGeom()
    local found = scan(function(value)
        return type(rawget(value, "isWalkable")) == "function"
            and type(rawget(value, "resolvePlayer")) == "function"
            and type(rawget(value, "walkTo")) == "function"
    end)
    if found then
        return found
    end
    local shared = RS:FindFirstChild("Shared")
    local module = shared and shared:FindFirstChild("MapGeometry")
    if not module then
        return nil
    end
    local ok, geom = pcall(require, module)
    if ok and type(geom) == "table" then
        return geom
    end
    return nil
end

local view, ctrl, match

local function findView()
    return scan(function(value)
        return type(rawget(value, "setCamera")) == "function"
            and type(rawget(value, "cameraX")) == "number"
    end)
end

local function findCtrl()
    local best, bestRadius = nil, -1
    scan(function(value)
        local x, y = rawget(value, "x"), rawget(value, "y")
        local radius, sendTimer = rawget(value, "radius"), rawget(value, "sendTimer")
        if type(x) == "number" and type(y) == "number"
            and type(radius) == "number" and type(sendTimer) == "number"
            and radius > bestRadius then
            best, bestRadius = value, radius
        end
        return false
    end)
    return best
end

local function armView(target)
    if not target or rawget(target, "_battleView") then
        return
    end
    local original = target.setCamera
    if type(original) ~= "function" then
        return
    end
    rawset(target, "_battleView", true)
    target.setCamera = function(self, x, y)
        if ctrl then
            x, y = ctrl.x, ctrl.y
        end
        return original(self, x, y)
    end
    STATUS.view = true
end

local function armGround(target)
    if not target or rawget(target, "_battleGround") then
        return
    end
    local ground = rawget(target, "ground")
    if type(ground) ~= "table" or type(ground.update) ~= "function" then
        return
    end
    local original = ground.update
    rawset(target, "_battleGround", true)
    ground.update = function(self, x, y, width, height)
        if ctrl then
            x, y = ctrl.x, ctrl.y
        end
        return original(self, x, y, width, height)
    end
    STATUS.ground = true
end

local nextScan = 0
local announced = false

RUN.RenderStepped:Connect(function()
    local now = os.clock()
    if now < nextScan then
        return
    end
    nextScan = now + 0.5

    if not STATUS.geom then
        local geom = findGeom()
        if geom then
            STATUS.geom = patchGeom(geom)
        end
    end

    if not ctrl or type(rawget(ctrl, "x")) ~= "number" then
        ctrl = findCtrl()
    end

    if not view or rawget(view, "cameraX") == nil then
        view = findView()
        armView(view)
    end

    if not match or rawget(match, "ground") == nil then
        match = scan(function(value)
            return type(rawget(value, "focusX")) == "number" and rawget(value, "ground") ~= nil
        end)
        armGround(match)
    end

    if not announced and STATUS.geom and STATUS.view and STATUS.ground then
        announced = true
        print("[battle] 已就绪：碰撞/镜头/地面")
    end
end)

task.delay(3, function()
    if not announced then
        print(("[battle] 状态 碰撞=%s 镜头=%s 地面=%s"):format(
            tostring(STATUS.geom),
            tostring(STATUS.view),
            tostring(STATUS.ground)
        ))
    end
end)

return "[battle] 已加载"
