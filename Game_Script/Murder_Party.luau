--[[
   Murder Party · MiniBlock UI
   自动收集 MatchCurrency 金币；保留原版时间触发与角色重生触发。
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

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

local function notify(message, good)
    if MiniBlock and type(MiniBlock.Notify) == "function" then
        pcall(MiniBlock.Notify, MiniBlock, "谋杀派对", tostring(message), good ~= false, {
            Icon = good == false and "lucide:triangle-alert" or "lucide:coins",
            Key = "murder-party-coins",
        })
    else
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "谋杀派对",
                Text = tostring(message),
                Duration = 2,
            })
        end)
    end
end

--==========================================================================
-- 金币收集
--==========================================================================
local TARGET_COINS = 15
local isCollecting = false
local autoCollect = true
local closed = false
local completedThisRound = false

local function matchCurrency()
    return LocalPlayer:FindFirstChild("MatchCurrency")
end

local function currentCoins()
    local currency = matchCurrency()
    return currency and tonumber(currency.Value) or 0
end

local function humanoidRoot()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function collectCoins(silent)
    if closed then
        return
    end
    local currency = matchCurrency()
    if not currency then
        if not silent then
            notify("等待 MatchCurrency 出现", false)
        end
        return
    end
    if isCollecting then
        return
    end
    if currency.Value >= TARGET_COINS then
        if not silent then
            notify("金币已达标: " .. tostring(currency.Value))
        end
        return
    end

    local hrp = humanoidRoot()
    if not hrp then
        if not silent then
            notify("角色尚未加载", false)
        end
        return
    end

    isCollecting = true
    completedThisRound = false
    if not silent then
        notify("开始收集金币，目标 " .. tostring(TARGET_COINS))
    end

    while isCollecting and currency.Parent and currency.Value < TARGET_COINS do
        local gems = Workspace:FindFirstChild("Gems")
        if not gems then
            break
        end
        for _, descendant in ipairs(gems:GetDescendants()) do
            if not isCollecting or currency.Value >= TARGET_COINS then
                break
            end
            if descendant.Name == "TouchInterest" and descendant.Parent
                and descendant.Parent:IsA("BasePart")
            then
                pcall(firetouchinterest, hrp, descendant.Parent, 0)
                task.wait(0.02)
                pcall(firetouchinterest, hrp, descendant.Parent, 1)
            end
        end
        task.wait(0.1)
    end

    isCollecting = false
    if currency.Parent and currency.Value >= TARGET_COINS and not completedThisRound then
        completedThisRound = true
        notify("金币收集完成: " .. tostring(currency.Value))
    end
end

local function stopCollecting()
    isCollecting = false
    notify("已停止收金币")
end

--==========================================================================
-- 胶囊状态与菜单
--==========================================================================
local function collectStatus()
    if isCollecting then
        return "收集中"
    end
    if currentCoins() >= TARGET_COINS then
        return "已完成"
    end
    return autoCollect and "自动" or "待机"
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
                {
                    Name = "金币",
                    Get = function()
                        local currency = matchCurrency()
                        return currency and tostring(currency.Value) or "-"
                    end,
                },
                { Name = "状态", Get = collectStatus },
            },
        }, false)
        if type(MiniBlock.SetStatusVisible) == "function" then
            MiniBlock:SetStatusVisible(true, false)
        end
    end)
end

local function buildUi()
    if not MiniBlock then
        return
    end
    pcall(function()
        MiniBlock:UseConfig("MurderParty_" .. tostring(game.PlaceId), { Load = true, Save = true })
    end)

    MiniBlock:Menu("谋杀派对", {
        { Name = "金币收集", Type = "label" },
        {
            Name = "自动收金币",
            Type = "toggle",
            Status = false,
            Default = autoCollect,
            Icon = "lucide:coins",
            Callback = function(value)
                autoCollect = value == true
                syncCapsule()
                notify("自动收金币: " .. (autoCollect and "开启" or "关闭"))
                if autoCollect and not isCollecting then
                    task.spawn(collectCoins, true)
                end
            end,
        },
        {
            Name = "目标金币",
            Type = "input",
            Icon = "lucide:target",
            Placeholder = "默认 15",
            Default = tostring(TARGET_COINS),
            Callback = function(value)
                local target = tonumber(value)
                if target then
                    TARGET_COINS = math.clamp(math.floor(target), 1, 9999)
                end
                syncCapsule()
            end,
        },
        {
            Name = "立即收集",
            Type = "button",
            Icon = "lucide:play",
            Callback = function()
                task.spawn(collectCoins, false)
            end,
        },
        {
            Name = "停止收集",
            Type = "button",
            Icon = "lucide:pause",
            Callback = stopCollecting,
        },
        { Name = "界面", Type = "label" },
        {
            Name = "关闭界面",
            Type = "button",
            Icon = "lucide:x",
            Callback = function()
                closed = true
                isCollecting = false
                if MiniBlock then
                    pcall(MiniBlock.Destroy, MiniBlock)
                end
            end,
        },
    }, { Icon = "lucide:party-popper" })

    syncCapsule()
end

if MiniBlock then
    pcall(buildUi)
else
    notify("MiniBlock 加载失败，脚本仍会继续运行但无界面", false)
end

--==========================================================================
-- 原版触发逻辑
--==========================================================================
pcall(function()
    Workspace.Time.Changed:Connect(function(currentTime)
        if closed or not autoCollect then
            return
        end
        if currentTime == 119 then
            task.spawn(collectCoins, true)
        elseif currentTime < 10 then
            isCollecting = false
            completedThisRound = false
        end
    end)
end)

LocalPlayer.CharacterAdded:Connect(function()
    if autoCollect and not closed then
        task.wait(1)
        task.spawn(collectCoins, true)
    end
end)

if autoCollect then
    task.spawn(collectCoins, true)
end
