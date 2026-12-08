--[[ MiniBlock local installer
     Downloads the loader and every module into executor-relative paths:
       MiniBlock/MiniBlock.lua
       MiniBlock/modules/*.lua
     Run once, then load with loadstring(readfile("MiniBlock/MiniBlock.lua"))().
]]

local BASE =
    "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/"
local MODULES = { "messages", "theme", "util", "text", "status", "notify", "capsule", "detail", "menu" }

local function fail(message)
    if type(warn) == "function" then
        pcall(warn, "[MiniBlock][INSTALL] " .. message)
    end
    local copy = setclipboard or toclipboard
    if type(copy) == "function" then
        pcall(copy, message)
    end
end

local writeFile = writefile
local makeFolder = makefolder
local httpGet
pcall(function()
    if game and type(game.HttpGet) == "function" then
        httpGet = game.HttpGet
    end
end)
if type(writeFile) ~= "function" or type(makeFolder) ~= "function" then
    fail("writefile/makefolder is unavailable.")
    return false
end
if type(httpGet) ~= "function" then
    fail("game:HttpGet is unavailable.")
    return false
end

local function download(relative)
    local ok, source = pcall(function()
        return game:HttpGet(BASE .. relative)
    end)
    if not ok or type(source) ~= "string" or source == "" then
        error("download failed: " .. relative, 0)
    end
    return source
end

pcall(makeFolder, "MiniBlock")
pcall(makeFolder, "MiniBlock/modules")
local ok, err = pcall(function()
    writeFile("MiniBlock/MiniBlock.lua", download("loader/MiniBlock.luau"))
    for _, moduleName in ipairs(MODULES) do
        writeFile(
            "MiniBlock/modules/" .. moduleName .. ".lua",
            download("modules/" .. moduleName .. ".luau")
        )
    end
end)
if not ok then
    fail("install failed: " .. tostring(err))
    return false
end

local message =
    'MiniBlock installed to MiniBlock/MiniBlock.lua. Load with loadstring(readfile("MiniBlock/MiniBlock.lua"))().'
if type(print) == "function" then
    pcall(print, "[MiniBlock][INSTALL] " .. message)
end
return true
