--[[
   Natural Disaster Survival · MiniBlock UI
   作者: inltree｜Lin × GPT-5
   UI 优先使用执行器相对目录的 MiniBlock，缺失时回退 GitHub。
]]

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- 清理旧版脚本留下的独立按钮/灾害窗口。
for _, legacyName in ipairs({ "inltree_Lin_UniversalUI", "DisasterDisplay" }) do
    local legacy = PlayerGui:FindFirstChild(legacyName)
    if legacy then
        legacy:Destroy()
    end
end

local okName, productInfo = pcall(function()
    return MarketplaceService:GetProductInfo(game.PlaceId)
end)
local gameName = okName and productInfo and productInfo.Name or "Natural Disaster Survival"

--==========================================================================
-- MiniBlock 加载：本地优先，GitHub 回退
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

local function coreNotify(message, good)
    if MiniBlock and type(MiniBlock.Notify) == "function" then
        pcall(MiniBlock.Notify, MiniBlock, gameName, tostring(message), good ~= false, {
            Icon = good == false and "lucide:triangle-alert" or "lucide:shield-check",
            Key = "natural-disaster",
        })
    else
        pcall(StarterGui.SetCore, StarterGui, "SendNotification", {
            Title = gameName,
            Text = tostring(message),
            Duration = 2,
        })
    end
end

local function notify(message)
    coreNotify(message, true)
end

if not MiniBlock then
    coreNotify("MiniBlock 加载失败，脚本仍会继续运行但无界面", false)
end

--==========================================================================
-- 核心状态与功能
--==========================================================================
local noFall = false
local noFallConnection = nil

local function startNoFall(character)
    if noFallConnection then
        noFallConnection:Disconnect()
        noFallConnection = nil
    end
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return
    end
    noFallConnection = RunService.Heartbeat:Connect(function()
        if noFall and hrp and hrp.Parent then
            local velocity = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.zero
            RunService.RenderStepped:Wait()
            hrp.AssemblyLinearVelocity = velocity
        end
    end)
end

local function stopNoFall()
    if noFallConnection then
        noFallConnection:Disconnect()
        noFallConnection = nil
    end
end

local autoWin = false
local autoWinConnection = nil
local winPos = Vector3.new(-280.551, 166.5, 341.019)

local function setupAutoWin()
    if autoWinConnection then
        autoWinConnection:Disconnect()
        autoWinConnection = nil
    end
    autoWinConnection = RunService.Heartbeat:Connect(function()
        if autoWin and LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = CFrame.new(winPos)
            end
        end
    end)
end

local function stopAutoWin()
    if autoWinConnection then
        autoWinConnection:Disconnect()
        autoWinConnection = nil
    end
end

local function launchRocket()
    local function tryFireClickDetector(getObject)
        pcall(function()
            local object = getObject()
            if object and object:FindFirstChild("ClickDetector") then
                fireclickdetector(object.ClickDetector)
            end
        end)
    end
    pcall(function()
        tryFireClickDetector(function()
            return Workspace.Structure["Launch Land"]["SPACESHIP!!"].Shuttle.IgnitionButton
        end)
        tryFireClickDetector(function()
            return Workspace.Structure["Launch Land"].RocketStand.ConsoleLower.ReleaseButtonLower
        end)
        tryFireClickDetector(function()
            return Workspace.Structure["Launch Land"].RocketStand.ConsoleUpper.ReleaseButtonUpper
        end)
        tryFireClickDetector(function()
            return Workspace.Structure["Launch Land"].LoadingTower.Console.ReleaseEntryBridge
        end)
    end)
end

--==========================================================================
-- 灾害检测
--==========================================================================
local disasterAlert = false
local disasterDisplayGUI = false
local disasterDetectionConnection = nil
local lastDisaster = ""

local function currentDisaster()
    local character = LocalPlayer.Character
    local tag = character and character:FindFirstChild("SurvivalTag")
    if tag and tag.Value ~= "" then
        return tostring(tag.Value)
    end
    return "None"
end

local function sendDisasterAlert(disasterName)
    local success = pcall(function()
        game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(disasterName .. "!")
    end)
    if success then
        notify("已打印灾害: " .. disasterName)
    else
        notify("灾害: " .. disasterName)
    end
end

local function updateDisasterAlert()
    local name = currentDisaster()
    if disasterAlert and name ~= "None" and name ~= lastDisaster then
        sendDisasterAlert(name)
        lastDisaster = name
    elseif name == "None" then
        lastDisaster = ""
    end
end

local function startDisasterDetection()
    if disasterDetectionConnection then
        disasterDetectionConnection:Disconnect()
        disasterDetectionConnection = nil
    end
    disasterDetectionConnection = RunService.Heartbeat:Connect(updateDisasterAlert)
    lastDisaster = ""
end

local function stopDisasterDetection()
    if disasterDetectionConnection then
        disasterDetectionConnection:Disconnect()
        disasterDetectionConnection = nil
    end
    lastDisaster = ""
end

--==========================================================================
-- 天气清理
--==========================================================================
local weatherCleanup = false
local weatherCleanupConnection = nil

local function startWeatherCleanup()
    if weatherCleanupConnection then
        weatherCleanupConnection:Disconnect()
        weatherCleanupConnection = nil
    end
    weatherCleanupConnection = RunService.Heartbeat:Connect(function()
        for _, uiName in ipairs({ "SandStormGui", "BlizzardGui" }) do
            local gui = PlayerGui:FindFirstChild(uiName)
            if gui then
                gui:Destroy()
            end
        end
        for _, adName in ipairs({ "BillboardAd", "ForwardPortal" }) do
            local ad = Workspace:FindFirstChild(adName)
            if ad then
                ad:Destroy()
            end
        end
    end)
end

local function stopWeatherCleanup()
    if weatherCleanupConnection then
        weatherCleanupConnection:Disconnect()
        weatherCleanupConnection = nil
    end
end

--==========================================================================
-- 胶囊状态
--==========================================================================
local function modeText()
    if autoWin then
        return "胜利"
    end
    if noFall then
        return "无摔"
    end
    return "待机"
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
                { Name = "灾害", Get = currentDisaster },
                { Name = "模式", Get = modeText },
            },
        }, false)
        if type(MiniBlock.SetStatusVisible) == "function" then
            MiniBlock:SetStatusVisible(disasterDisplayGUI, false)
        end
    end)
end

--==========================================================================
-- MiniBlock 菜单
--==========================================================================
local menu
local function buildUi()
    if not MiniBlock then
        return
    end
    pcall(function()
        MiniBlock:UseConfig("NaturalDisaster_" .. tostring(game.PlaceId), { Load = true, Save = true })
    end)

    menu = MiniBlock:Menu("自然灾害", {
        { Name = "核心功能", Type = "label" },
        {
            Name = "自动胜利",
            Type = "toggle",
            Status = false,
            Default = autoWin,
            Icon = "lucide:trophy",
            Callback = function(value)
                autoWin = value == true
                if autoWin then
                    setupAutoWin()
                else
                    stopAutoWin()
                end
                syncCapsule()
                notify("自动胜利: " .. (autoWin and "开启" or "关闭"))
            end,
        },
        {
            Name = "无坠落伤害",
            Type = "toggle",
            Status = false,
            Default = noFall,
            Icon = "lucide:feather",
            Callback = function(value)
                noFall = value == true
                if noFall and LocalPlayer.Character then
                    startNoFall(LocalPlayer.Character)
                elseif not noFall then
                    stopNoFall()
                end
                syncCapsule()
                notify("无坠落伤害: " .. (noFall and "开启" or "关闭"))
            end,
        },
        { Name = "灾害监测", Type = "label" },
        {
            Name = "灾害打印",
            Type = "toggle",
            Status = false,
            Default = disasterAlert,
            Icon = "lucide:megaphone",
            Callback = function(value)
                disasterAlert = value == true
                if disasterAlert then
                    startDisasterDetection()
                    updateDisasterAlert()
                else
                    stopDisasterDetection()
                end
                notify("灾害打印: " .. (disasterAlert and "开启" or "关闭"))
            end,
        },
        {
            Name = "灾害显示",
            Type = "toggle",
            Status = false,
            Default = disasterDisplayGUI,
            Icon = "lucide:cloud-lightning",
            Callback = function(value)
                disasterDisplayGUI = value == true
                syncCapsule()
                notify("灾害显示: " .. (disasterDisplayGUI and "开启" or "关闭"))
            end,
        },
        { Name = "工具", Type = "label" },
        {
            Name = "一键发射火箭",
            Type = "button",
            Icon = "lucide:rocket",
            Callback = launchRocket,
        },
        {
            Name = "移除天气效果",
            Type = "toggle",
            Status = false,
            Default = weatherCleanup,
            Icon = "lucide:wind",
            Callback = function(value)
                weatherCleanup = value == true
                if weatherCleanup then
                    startWeatherCleanup()
                else
                    stopWeatherCleanup()
                end
                notify("移除天气: " .. (weatherCleanup and "开启" or "关闭"))
            end,
        },
        {
            Name = "打开控制台",
            Type = "button",
            Icon = "lucide:terminal",
            Callback = function()
                game:GetService("VirtualInputManager"):SendKeyEvent(
                    true,
                    Enum.KeyCode.F9,
                    false,
                    game
                )
            end,
        },
        {
            Name = "关闭界面",
            Type = "button",
            Icon = "lucide:x",
            Callback = function()
                stopNoFall()
                stopAutoWin()
                stopDisasterDetection()
                stopWeatherCleanup()
                if MiniBlock then
                    pcall(MiniBlock.Destroy, MiniBlock)
                end
            end,
        },
    }, { Icon = "lucide:cloud-lightning" })

    if menu then
        menu:Toggle()
    end
    syncCapsule()
end

pcall(buildUi)

--==========================================================================
-- 角色与启动
--==========================================================================
LocalPlayer.CharacterAdded:Connect(function(character)
    if noFall then
        task.wait(3)
        startNoFall(character)
    end
end)

notify("加载成功")
