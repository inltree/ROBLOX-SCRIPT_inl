--[[ MiniBlock · GitHub 部署入口
     入口先设置 MiniBlockPreferWeb，再加载 core/MiniBlock.luau；
     模块只从本仓库 Script_UI_Library/MiniBlock/modules/*.luau 读取。 ]]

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

local previous = environment.MiniBlockPreferWeb
environment.MiniBlockPreferWeb = true
local ok, result = pcall(function()
    local source = game:HttpGet(
        "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/core/MiniBlock.luau"
    )
    local chunk = loadstring(source, "@MiniBlock/core/MiniBlock.luau")
    if type(chunk) ~= "function" then
        error("[MiniBlock][ERROR][MiniBlock-E1004] core/MiniBlock.luau failed to compile", 0)
    end
    return chunk()
end)
environment.MiniBlockPreferWeb = previous
if not ok then
    error(result, 0)
end
return result
