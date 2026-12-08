--[[
    旧版加载器兼容层
    新版 SCRIPT_LOADER 直接读取 Config/Script_Info.json；这里只把同一份 JSON
    转成旧加载器需要的 placeId -> { Name, ScriptUrl } 结构。
]]
local HttpService = game:GetService("HttpService")
local INFO_URL = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Config/Script_Info.json"

local Config = {}
local ok, raw = pcall(function()
    return game:HttpGet(INFO_URL)
end)
if not ok or type(raw) ~= "string" or raw == "" then
    return Config
end

local decoded, data = pcall(function()
    return HttpService:JSONDecode(raw)
end)
if not decoded or type(data) ~= "table" then
    return Config
end

for _, entry in ipairs(data.maps or {}) do
    local placeId = tonumber(entry.placeId)
    if placeId then
        local channels = type(entry.channels) == "table" and entry.channels or {}
        local stable = type(channels.stable) == "table" and channels.stable or {}
        Config[placeId] = {
            Name = entry.scriptName or "Unknown",
            ScriptUrl = stable.url or entry.url or ""
        }
    end
end

return Config
