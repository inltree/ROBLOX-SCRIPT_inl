--[[ MiniBlock · GitHub 部署入口
     入口设置 MiniBlockPreferWeb，然后加载 loader/MiniBlock.luau；
     加载器只从本仓库 Script_UI_Library/MiniBlock/modules/*.luau 读取模块。 ]]

local environment = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then
        environment = value
    end
end
if type(loadstring) ~= "function" then
    error("[MiniBlock][ERROR][MiniBlock-E1001] loadstring is unavailable", 0)
end
if type(game.HttpGet) ~= "function" then
    error("[MiniBlock][ERROR][MiniBlock-E1001] game:HttpGet is unavailable", 0)
end

local loaderUrl =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"
local okFetch, source = pcall(function()
    return game:HttpGet(loaderUrl)
end)
if not okFetch or type(source) ~= "string" or source == "" then
    error("[MiniBlock][ERROR][MiniBlock-E1002] loader/MiniBlock.luau could not be downloaded", 0)
end

local declared = source:match('local VERSION%s*=%s*"([^"]+)"')
local running = environment.MiniBlock
if
    type(running) == "table"
    and running.__alive
    and declared
    and running.Version ~= declared
    and type(running.Destroy) == "function"
then
    pcall(running.Destroy, running)
end

local previous = environment.MiniBlockPreferWeb
environment.MiniBlockPreferWeb = true
local ok, result = pcall(function()
    local chunk = loadstring(source, "@MiniBlock/loader/MiniBlock.luau")
    if type(chunk) ~= "function" then
        error("[MiniBlock][ERROR][MiniBlock-E1004] loader/MiniBlock.luau failed to compile", 0)
    end
    return chunk()
end)
environment.MiniBlockPreferWeb = previous
if not ok then
    error(result, 0)
end
return result
