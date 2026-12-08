--[[ capsule.lua · top status capsule, visibility switch, and long-press settings panel ]]

return function(MiniBlock)
    local Utilities = MiniBlock.Utilities or MiniBlock.U
    local UserInputService = game:GetService("UserInputService")
    local PlayersService = game:GetService("Players")

    local TOGGLE_HEIGHT = 28
    local TOGGLE_GAP = 6
    local TOGGLE_MARGIN = 6
    local TOGGLE_PAD = 6
    local TOGGLE_TOP = 8

    local function nowSeconds()
        return os.clock()
    end

    local function wallSeconds()
        local ok, value = pcall(os.time)
        value = ok and tonumber(value) or nil
        if value and value == value and math.abs(value) ~= math.huge then
            return value
        end
        return 0
    end

    local function measureText(text, size, font)
        if text == nil or text == "" then
            return 0
        end
        local ok, width = pcall(function()
            local service = game:GetService("TextService")
            local result = service:GetTextSize(text, size, font, Vector2.new(4096, size * 4))
            return result and result.X or 0
        end)
        if ok and type(width) == "number" and width == width then
            return width
        end
        return #text * size * 0.62
    end

    local function floatingPosition(creator, point, width, height, obstacle)
        local canvas = Utilities.canvasSize()
        local scale = Utilities.scale()
        local topLeft = creator and Utilities.toCanvas(creator.AbsolutePosition)
            or Vector2.new(0, 0)
        local rowWidth = creator and creator.AbsoluteSize.X / scale or 0
        local rowHeight = creator and creator.AbsoluteSize.Y / scale or 0
        local target = point and Utilities.toCanvas(point) or nil
        local gap = 10
        local anchor = target or Vector2.new(topLeft.X + rowWidth / 2, topLeft.Y + rowHeight / 2)
        local function clampX(value)
            return math.clamp(value, 6, math.max(6, canvas.X - width - 6))
        end
        local function clampY(value)
            return math.clamp(value, 6, math.max(6, canvas.Y - height - 6))
        end
        local function overlap(ax, ay, aw, ah, bx, by, bw, bh)
            local w = math.min(ax + aw, bx + bw) - math.max(ax, bx)
            local h = math.min(ay + ah, by + bh) - math.max(ay, by)
            return w > 0 and h > 0 and w * h or 0
        end

        local candidates = {}
        local function add(x, y, priority)
            local cx, cy = clampX(x), clampY(y)
            local creatorOverlap = creator
                    and overlap(cx, cy, width, height, topLeft.X, topLeft.Y, rowWidth, rowHeight)
                or 0
            local obstacleOverlap = 0
            if obstacle then
                obstacleOverlap =
                    overlap(cx, cy, width, height, obstacle.X, obstacle.Y, obstacle.Width, obstacle.Height)
            end
            local moved = (cx ~= x or cy ~= y) and 1 or 0
            local distance = (cx - anchor.X) ^ 2 + (cy - anchor.Y) ^ 2
            candidates[#candidates + 1] = {
                x = cx,
                y = cy,
                score = creatorOverlap * 1000000
                    + obstacleOverlap * 100000
                    + moved * 600
                    + priority * 40
                    + distance / 10000,
            }
        end

        -- Prefer the side of the pressed row first, but slide horizontally
        -- toward the finger. This keeps the original button visible while
        -- still making the popup follow the tap.
        if creator then
            local rowX = target and target.X or topLeft.X
            add(rowX, topLeft.Y + rowHeight + gap, 0)
            add(rowX, topLeft.Y - height - gap, 1)
            add(topLeft.X + rowWidth + gap, topLeft.Y, 2)
            add(topLeft.X - width - gap, topLeft.Y, 3)
        end
        -- Point-led offsets cover a creator that is pinned in the shortcut
        -- panel or otherwise too close to a screen edge.
        if target then
            add(target.X + 14, target.Y + 14, 4)
            add(target.X - width - 14, target.Y + 14, 5)
            add(target.X + 14, target.Y - height - 14, 6)
            add(target.X - width - 14, target.Y - height - 14, 7)
            add(target.X - width / 2, target.Y + 14, 8)
            add(target.X - width / 2, target.Y - height - 14, 9)
        end
        if #candidates == 0 then
            add(anchor.X, anchor.Y, 0)
        end
        table.sort(candidates, function(a, b)
            return a.score < b.score
        end)
        return candidates[1].x, candidates[1].y
    end


    local function localPlayer()
        return PlayersService and PlayersService.LocalPlayer or nil
    end

    local function playerLabel()
        local player = localPlayer()
        if not player then
            return "-"
        end
        return tostring(player.DisplayName or player.Name or "-")
    end

    local function pingValue()
        local ok, stats = pcall(game.GetService, game, "Stats")
        if not ok or not stats then
            return "-"
        end
        local okValue, value = pcall(function()
            return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        return okValue and string.format("%d ms", math.floor(tonumber(value) or 0)) or "-"
    end

    local function healthValue()
        local player = localPlayer()
        local character = player and player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return "-"
        end
        return string.format(
            "%d/%d",
            math.floor(tonumber(humanoid.Health) or 0),
            math.floor(tonumber(humanoid.MaxHealth) or 0)
        )
    end

    local function positionValue()
        local player = localPlayer()
        local character = player and player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then
            return "-"
        end
        local position = root.Position
        return string.format("%d,%d,%d", position.X, position.Y, position.Z)
    end

    local function accountValue()
        local player = localPlayer()
        if not player or not player.AccountAge then
            return "-"
        end
        return string.format("%dd", math.floor(tonumber(player.AccountAge) or 0))
    end

    local STATUS_FIELDS = {
        { key = "Time", config = "ToggleShowTime", value = "time", default = true, raw = true },
        { key = "Uptime", config = "ToggleShowUptime", value = "uptime", default = true },
        { key = "Errors", config = "ToggleShowErrors", value = "errors", default = true },
        { key = "Job", config = "ToggleShowJob", value = "job" },
        { key = "Place", config = "ToggleShowPlace", value = "place" },
        { key = "Players", config = "ToggleShowPlayers", value = "players" },
        { key = "Player", config = "ToggleShowPlayer", value = "player" },
        { key = "Username", config = "ToggleShowUsername", value = "username" },
        { key = "Team", config = "ToggleShowTeam", value = "team" },
        { key = "Ping", config = "ToggleShowPing", value = "ping" },
        { key = "Health", config = "ToggleShowHealth", value = "health" },
        { key = "Position", config = "ToggleShowPosition", value = "position" },
        { key = "Account", config = "ToggleShowAccount", value = "account" },
        { key = "UserId", config = "ToggleShowUserId", value = "userid", label = "toggle_user_id" },
        { key = "Member", config = "ToggleShowMember", value = "member" },
        {
            key = "MapName",
            config = "ToggleShowMapName",
            value = "mapname",
            label = "toggle_map_name",
        },
        { key = "Creator", config = "ToggleShowCreator", value = "creator" },
        { key = "Genre", config = "ToggleShowGenre", value = "genre" },
        {
            key = "PlaceVersion",
            config = "ToggleShowPlaceVersion",
            value = "placeversion",
            label = "toggle_place_version",
        },
        { key = "GameId", config = "ToggleShowGameId", value = "gameid", label = "toggle_game_id" },
        {
            key = "MaxPlayers",
            config = "ToggleShowMaxPlayers",
            value = "maxplayers",
            label = "toggle_max_players",
        },
        { key = "Joined", config = "ToggleShowJoined", value = "joined" },
        { key = "Left", config = "ToggleShowLeft", value = "left" },
        { key = "Friends", config = "ToggleShowFriends", value = "friends" },
        {
            key = "ServerTime",
            config = "ToggleShowServerTime",
            value = "servertime",
            label = "toggle_server_time",
        },
        { key = "FPS", config = "ToggleShowFPS", value = "fps" },
        { key = "Memory", config = "ToggleShowMemory", value = "memory" },
        { key = "Platform", config = "ToggleShowPlatform", value = "platform" },
        { key = "Executor", config = "ToggleShowExecutor", value = "executor" },
        { key = "Device", config = "ToggleShowDevice", value = "device" },
        { key = "Input", config = "ToggleShowInput", value = "input" },
        { key = "Resolution", config = "ToggleShowResolution", value = "resolution" },
        { key = "Quality", config = "ToggleShowQuality", value = "quality" },
        { key = "Locale", config = "ToggleShowLocale", value = "locale" },
    }
    local function findStatusField(key)
        for _, entry in ipairs(STATUS_FIELDS) do
            if entry.key == key then
                return entry
            end
        end
        return nil
    end
    local function statusFieldValue(entry, values)
        local value = entry and values[entry.value]
        if value == nil or tostring(value) == "" then
            return nil
        end
        return value
    end

    local function toggleStatusConfig()
        local config = MiniBlock.Config
        local result = {
            Template = type(config.ToggleTemplate) == "string" and config.ToggleTemplate or "",
            Extra = type(config.ToggleExtra) == "string" and config.ToggleExtra or "",
        }
        for _, entry in ipairs(STATUS_FIELDS) do
            result[entry.key] = entry.default and config[entry.config] ~= false
                or config[entry.config] == true
        end
        return result
    end

    local function renderTemplate(template, values)
        local text = template:gsub("{(%w+)}", function(token)
            local value = values[token:lower()]
            return value ~= nil and tostring(value) or ""
        end)
        text = text:gsub("%s+", " ")
        return (text:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local placeInfoCache
    local function placeInfo()
        if placeInfoCache then
            return placeInfoCache
        end
        local info = {}
        local ok, marketplace = pcall(game.GetService, game, "MarketplaceService")
        if ok and marketplace then
            local fetched, product = pcall(function()
                return marketplace:GetProductInfo(game.PlaceId)
            end)
            if fetched and type(product) == "table" then
                info.name = product.Name
                info.creator = product.Creator and product.Creator.Name
                info.genre = product.AssetGenre or product.Genre
            end
        end
        info.name = info.name or game.Name or "-"
        placeInfoCache = info
        return info
    end
    local function placeNameValue()
        return tostring(placeInfo().name or "-")
    end
    local function creatorValue()
        return tostring(placeInfo().creator or "-")
    end
    local function genreValue()
        return tostring(placeInfo().genre or "-")
    end
    local function usernameValue()
        local player = localPlayer()
        return player and tostring(player.Name) or "-"
    end
    local function teamValue()
        local player = localPlayer()
        local ok, team = pcall(function()
            return player and player.Team
        end)
        return ok and team and tostring(team.Name) or "None"
    end
    local function placeVersionValue()
        local ok, value = pcall(function()
            return game.PlaceVersion
        end)
        return ok and value ~= nil and tostring(value) or "-"
    end
    local function gameIdValue()
        local ok, value = pcall(function()
            return game.GameId
        end)
        return ok and value ~= nil and tostring(value) or "-"
    end
    local function durationText(seconds)
        local value = math.max(0, math.floor(tonumber(seconds) or 0))
        local hours = math.floor(value / 3600)
        local minutes = math.floor((value % 3600) / 60)
        local secs = value % 60
        if hours > 0 then
            return string.format("%d:%02d:%02d", hours, minutes, secs)
        end
        return string.format("%02d:%02d", minutes, secs)
    end
    local function serverTimeValue()
        local ok, value = pcall(function()
            return workspace.DistributedGameTime
        end)
        return ok and durationText(value) or "-"
    end
    local function platformValue()
        local ok, input = pcall(game.GetService, game, "UserInputService")
        if not ok or not input then
            return "-"
        end
        local fetched, platform = pcall(function()
            return input:GetPlatform()
        end)
        return fetched and tostring(platform.Name or platform) or "-"
    end
    local function executorValue()
        local environment = _G
        if type(getgenv) == "function" then
            local ok, value = pcall(getgenv)
            if ok and type(value) == "table" then
                environment = value
            end
        end
        for _, name in ipairs({ "identifyexecutor", "getexecutorname" }) do
            local fn = rawget(environment, name) or rawget(_G, name)
            if type(fn) == "function" then
                local ok, value = pcall(fn)
                if ok and value ~= nil and tostring(value) ~= "" then
                    return tostring(value)
                end
            end
        end
        return "-"
    end
    local function deviceValue()
        local ok, input = pcall(game.GetService, game, "UserInputService")
        if not ok or not input then
            return "-"
        end
        if input.TouchEnabled then
            return "Mobile"
        end
        if input.GamepadEnabled and not input.KeyboardEnabled then
            return "Console"
        end
        return "Desktop"
    end
    local function inputValue()
        local ok, input = pcall(game.GetService, game, "UserInputService")
        if not ok or not input then
            return "-"
        end
        local parts = {}
        if input.TouchEnabled then
            parts[#parts + 1] = "Touch"
        end
        if input.GamepadEnabled then
            parts[#parts + 1] = "Gamepad"
        end
        if input.KeyboardEnabled or input.MouseEnabled then
            parts[#parts + 1] = "KB/M"
        end
        return #parts > 0 and table.concat(parts, ", ") or "-"
    end
    local function resolutionValue()
        local ok, camera = pcall(function()
            return workspace.CurrentCamera
        end)
        if ok and camera and camera.ViewportSize then
            return string.format(
                "%dx%d",
                math.floor(camera.ViewportSize.X),
                math.floor(camera.ViewportSize.Y)
            )
        end
        return "-"
    end
    local function qualityValue()
        local ok, settings = pcall(function()
            return UserSettings():GetService("UserGameSettings")
        end)
        if not ok or not settings then
            return "-"
        end
        local quality = settings.SavedQualityLevel
        return quality and tostring(quality.Name or quality) or "-"
    end
    local function localeValue()
        local ok, service = pcall(game.GetService, game, "LocalizationService")
        if not ok or not service then
            return "-"
        end
        return tostring(service.RobloxLocaleId or service.SystemLocaleId or "-")
    end
    local function userIdValue()
        local player = localPlayer()
        return player and tostring(player.UserId) or "-"
    end
    local function memberValue()
        local player = localPlayer()
        return player and player.MembershipType == Enum.MembershipType.Premium and "Premium"
            or "None"
    end
    local function maxPlayersValue()
        local ok, players = pcall(game.GetService, game, "Players")
        if ok and players and players.MaxPlayers then
            return tostring(players.MaxPlayers)
        end
        return "-"
    end
    local function friendsValue()
        local player = localPlayer()
        if not player then
            return "0"
        end
        local ok, list = pcall(function()
            return PlayersService:GetPlayers()
        end)
        if not ok or type(list) ~= "table" then
            return "0"
        end
        local count = 0
        for _, other in ipairs(list) do
            if other ~= player then
                local friendOk, isFriend = pcall(function()
                    return player:IsFriendsWith(other.UserId)
                end)
                if friendOk and isFriend then
                    count = count + 1
                end
            end
        end
        friendsCache = tostring(count)
        friendsCacheAt = now
        return friendsCache
    end
    local function fpsValue()
        local ok, value = pcall(function()
            return workspace:GetRealPhysicsFPS()
        end)
        return ok and string.format("%.0f", tonumber(value) or 0) or "-"
    end
    local function memoryValue()
        local ok, stats = pcall(game.GetService, game, "Stats")
        if not ok or not stats then
            return "-"
        end
        local fetched, value = pcall(function()
            return stats:GetTotalMemoryUsageMb()
        end)
        return fetched and string.format("%.0f MB", tonumber(value) or 0) or "-"
    end

    function MiniBlock:_BindPlayerCounters(scope)
        local ok, players = pcall(game.GetService, game, "Players")
        if not ok or not players then
            return
        end
        local listed, list = pcall(function()
            return players:GetPlayers()
        end)
        self._playerJoined = listed and type(list) == "table" and #list or 0
        self._playerLeft = 0
        if players.PlayerAdded then
            scope:Connect(players.PlayerAdded, function()
                self._playerJoined = (self._playerJoined or 0) + 1
                if type(self.RefreshToggleStatus) == "function" then
                    self:RefreshToggleStatus()
                end
            end)
        end
        if players.PlayerRemoving then
            scope:Connect(players.PlayerRemoving, function()
                self._playerLeft = (self._playerLeft or 0) + 1
                if type(self.RefreshToggleStatus) == "function" then
                    self:RefreshToggleStatus()
                end
            end)
        end
    end

    local function clockText()
        -- Roblox's os.date follows the process zone (usually UTC); DateTime:ToLocalTime
        -- is the phone's own local time on the client.
        local okClock, localTime = pcall(function()
            return DateTime.now():ToLocalTime()
        end)
        if okClock and localTime then
            local okFormat, formatted = pcall(
                string.format,
                "%02d:%02d:%02d",
                localTime.Hour,
                localTime.Minute,
                localTime.Second
            )
            if okFormat and type(formatted) == "string" then
                return formatted
            end
        end
        local ok, value = pcall(os.date, "%H:%M:%S")
        if ok and type(value) == "string" and value ~= "" then
            return value
        end
        return "--:--:--"
    end

    local function dataModelValue(name)
        local ok, value = pcall(function()
            return game[name]
        end)
        return ok and value ~= nil and tostring(value) or ""
    end

    local function uptimeText()
        local started = MiniBlock._toggleStartedAt
        local now = wallSeconds()
        local elapsed = 0
        if started and now and now >= started then
            elapsed = math.floor(now - started)
        end
        local hours = math.floor(elapsed / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = elapsed % 60
        if hours > 0 then
            return string.format("%d:%02d:%02d", hours, minutes, seconds)
        end
        return string.format("%02d:%02d", minutes, seconds)
    end

    local function playerCount()
        local ok, players = pcall(game.GetService, game, "Players")
        if not ok or not players then
            return 0
        end
        local listed, list = pcall(function()
            return players:GetPlayers()
        end)
        return listed and type(list) == "table" and #list or 0
    end

    local function statusValues()
        return {
            time = clockText(),
            uptime = uptimeText(),
            errors = tostring(MiniBlock._consoleErrors or 0),
            job = dataModelValue("JobId"),
            place = dataModelValue("PlaceId"),
            players = tostring(playerCount()),
            player = playerLabel(),
            username = usernameValue(),
            team = teamValue(),
            ping = pingValue(),
            health = healthValue(),
            position = positionValue(),
            account = accountValue(),
            userid = userIdValue(),
            member = memberValue(),
            mapname = placeNameValue(),
            creator = creatorValue(),
            genre = genreValue(),
            placeversion = placeVersionValue(),
            gameid = gameIdValue(),
            servertime = serverTimeValue(),
            maxplayers = maxPlayersValue(),
            joined = tostring(MiniBlock._playerJoined or 0),
            left = tostring(MiniBlock._playerLeft or 0),
            friends = friendsValue(),
            fps = fpsValue(),
            memory = memoryValue(),
            platform = platformValue(),
            executor = executorValue(),
            device = deviceValue(),
            input = inputValue(),
            resolution = resolutionValue(),
            quality = qualityValue(),
            locale = localeValue(),
            version = tostring(MiniBlock.Version or ""),
            extra = toggleStatusConfig().Extra,
        }
    end

    local function ensureToggleOrder(owner)
        local order = type(owner.Config.ToggleFieldOrder) == "table"
                and owner.Config.ToggleFieldOrder
            or {}
        local cleaned, seen = {}, {}
        local function enabled(entry)
            return entry.default and owner.Config[entry.config] ~= false
                or owner.Config[entry.config] == true
        end
        for _, key in ipairs(order) do
            local entry = findStatusField(key)
            if entry and enabled(entry) and not seen[key] then
                cleaned[#cleaned + 1] = key
                seen[key] = true
            end
        end
        for _, entry in ipairs(STATUS_FIELDS) do
            if enabled(entry) and not seen[entry.key] then
                cleaned[#cleaned + 1] = entry.key
                seen[entry.key] = true
            end
        end
        owner.Config.ToggleFieldOrder = cleaned
        return cleaned
    end

    local function moveToggleOrder(owner, key, enabled)
        local order = {}
        for _, value in ipairs(ensureToggleOrder(owner)) do
            if value ~= key then
                order[#order + 1] = value
            end
        end
        if enabled then
            order[#order + 1] = key
        end
        owner.Config.ToggleFieldOrder = order
    end

    local function paintCapsule(value, color)
        local text = tostring(value)
        if type(color) == "string" and color ~= "" then
            return "[color=#" .. color .. "]" .. text .. "[/color]"
        end
        return text
    end

    local function appendToggleValue(parts, key, values, config, labelColor, valueColor)
        local entry = findStatusField(key)
        if not entry or not config[entry.key] then
            return
        end
        local value = statusFieldValue(entry, values)
        if value == nil then
            return
        end
        if entry.raw then
            parts[#parts + 1] = paintCapsule(value, valueColor)
        else
            parts[#parts + 1] = paintCapsule(
                MiniBlock:T(entry.label or ("toggle_" .. key:lower())),
                labelColor
            ) .. " " .. paintCapsule(value, valueColor)
        end
    end

    local function statusText()
        local config, values = toggleStatusConfig(), statusValues()
        local labelColor = type(MiniBlock.Config.CapsuleTextColor) == "string"
                and MiniBlock.Config.CapsuleTextColor
            or ""
        local valueColor = type(MiniBlock.Config.CapsuleValueColor) == "string"
                and MiniBlock.Config.CapsuleValueColor
            or ""
        local parts = {}
        if config.Template ~= "" then
            local rendered = renderTemplate(config.Template, values)
            if rendered ~= "" then
                parts[#parts + 1] = paintCapsule(rendered, valueColor)
            end
        else
            for _, key in ipairs(ensureToggleOrder(MiniBlock)) do
                appendToggleValue(parts, key, values, config, labelColor, valueColor)
            end
            for _, field in ipairs(MiniBlock._toggleFields or {}) do
                local value = field.Value
                if type(field.Get) == "function" then
                    local ok, result = pcall(field.Get)
                    value = ok and result or nil
                end
                if value ~= nil and tostring(value) ~= "" then
                    local name = type(field.Name) == "string" and field.Name or ""
                    local color = type(field.Color) == "string" and field.Color or labelColor
                    local colorValue = type(field.ValueColor) == "string" and field.ValueColor
                        or valueColor
                    parts[#parts + 1] = name ~= ""
                            and (paintCapsule(name, color) .. " " .. paintCapsule(value, colorValue))
                        or paintCapsule(value, colorValue)
                end
            end
            if config.Extra ~= "" then
                parts[#parts + 1] = paintCapsule(config.Extra, labelColor)
            end
        end
        return (table.concat(parts, " · "):gsub("[%c]", " "))
    end

    function MiniBlock:RefreshToggleStatus()
        local bar, button, status = self._toggleBar, self._toggleButton, self._toggleStatusLabel
        if not bar or not bar.Parent or not button or not status or not button.Parent then
            return false
        end
        if self._toggleDragging then
            return false
        end
        local viewport = Utilities.viewport()
        local textSize = tonumber(self.Config.TextSize) or 12
        local text = statusText()
        local placeholder = text == ""
        local maxWidth = math.max(48, viewport.X - 12)
        local naturalButton = measureText(button.Text, textSize, self.Theme.font) + 20
        local buttonWidth = math.min(
            math.max(naturalButton, 84),
            math.max(84, math.min(150, maxWidth - TOGGLE_PAD * 2))
        )
        local available = math.max(0, maxWidth - TOGGLE_PAD * 2 - buttonWidth - TOGGLE_GAP)
        local infoWidth = placeholder and 24
            or math.min(
                math.max(
                    0,
                    measureText(
                        Utilities.PlainText(Utilities.RichText(text)),
                        textSize,
                        self.Theme.fontSoft
                    )
                ),
                available
            )
        local height = math.max(TOGGLE_HEIGHT, textSize + 14)
        local width = math.min(maxWidth, TOGGLE_PAD * 2 + buttonWidth + TOGGLE_GAP + infoWidth)
        bar.Size = UDim2.fromOffset(width, height)
        button.Size = UDim2.fromOffset(buttonWidth, height)
        button.Position = UDim2.fromOffset(TOGGLE_PAD, 0)
        button.TextSize = textSize
        status.Size = UDim2.fromOffset(infoWidth, height)
        status.Position = UDim2.fromOffset(TOGGLE_PAD + buttonWidth + TOGGLE_GAP, 0)
        status.TextSize = textSize
        status.Text = placeholder and "..." or Utilities.RichText(text)
        status.TextTransparency = placeholder and 0.5 or 0
        status.Visible = true
        local offsetX = tonumber(self.Config.ToggleOffsetX) or 0
        local offsetY = tonumber(self.Config.ToggleOffsetY) or 0
        if offsetX ~= offsetX or offsetY ~= offsetY then
            offsetX, offsetY = 0, 0
        end
        bar.Position = UDim2.new(0.5, offsetX, 0, TOGGLE_TOP + offsetY)
        Utilities.clampToViewport(bar, TOGGLE_MARGIN)
        self._toggleStatusText = text
        return true
    end

    local function normalizeCapsuleColor(value)
        if value == nil or value == false or value == "" or value == "default" then
            return ""
        end
        return Utilities.ColorHex(value)
    end

    function MiniBlock:SetCapsuleTextColor(value, persist)
        local hex = normalizeCapsuleColor(value)
        if hex == nil then
            return false
        end
        self.Config.CapsuleTextColor = hex
        self:RefreshToggleStatus()
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:SetCapsuleValueColor(value, persist)
        local hex = normalizeCapsuleColor(value)
        if hex == nil then
            return false
        end
        self.Config.CapsuleValueColor = hex
        self:RefreshToggleStatus()
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:SetCapsuleColors(colors, persist)
        if type(colors) ~= "table" then
            return false
        end
        local changed = false
        if colors.Text ~= nil then
            local hex = normalizeCapsuleColor(colors.Text)
            if hex == nil then
                return false
            end
            self.Config.CapsuleTextColor = hex
            changed = true
        end
        if colors.Value ~= nil then
            local hex = normalizeCapsuleColor(colors.Value)
            if hex == nil then
                return false
            end
            self.Config.CapsuleValueColor = hex
            changed = true
        end
        if changed then
            self:RefreshToggleStatus()
            if persist ~= false then
                self:SaveSettings()
            end
        end
        return changed
    end

    function MiniBlock:SetAllStatusFields(enabled, persist)
        local values = {}
        for _, entry in ipairs(STATUS_FIELDS) do
            values[entry.key] = enabled == true
        end
        local ok, err = self:SetToggleStatus(values, false)
        if not ok then
            return false, err
        end
        if enabled then
            self.Config.ShowStatus = true
            if self.SetStatusVisible then
                self:SetStatusVisible(true, false)
            end
        end
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:EnableAllStatusFields(persist)
        return self:SetAllStatusFields(true, persist)
    end

    function MiniBlock:DisableAllStatusFields(persist)
        return self:SetAllStatusFields(false, persist)
    end

    function MiniBlock:SetToggleStatus(values, persist)
        if type(values) ~= "table" then
            return false, self:T("MiniBlock-E3005")
        end
        local mapping = {}
        for _, entry in ipairs(STATUS_FIELDS) do
            mapping[entry.key] = entry.config
        end
        local previous = {}
        for key, field in pairs(mapping) do
            previous[key] = self.Config[field] == true
            if values[key] ~= nil then
                self.Config[field] = values[key] == true
            end
        end
        for key, field in pairs(mapping) do
            local enabled = self.Config[field] == true
            if previous[key] ~= enabled then
                moveToggleOrder(self, key, enabled)
            end
        end
        if values.Template ~= nil then
            self.Config.ToggleTemplate = type(values.Template) == "string" and values.Template or ""
        end
        if values.Extra ~= nil then
            self.Config.ToggleExtra = type(values.Extra) == "string" and values.Extra or ""
        end
        if type(values.Fields) == "table" then
            local fields = {}
            for _, field in ipairs(values.Fields) do
                if type(field) == "table" then
                    fields[#fields + 1] = {
                        Name = type(field.Name) == "string" and field.Name or "",
                        Get = type(field.Get) == "function" and field.Get or nil,
                        Value = field.Value,
                    }
                end
            end
            self._toggleFields = fields
        end
        self:RefreshToggleStatus()
        if self._RefreshMenus then
            self:Run("layout.menus", self._RefreshMenus, self)
        end
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:GetToggleStatus()
        local config = toggleStatusConfig()
        config.OffsetX = tonumber(self.Config.ToggleOffsetX) or 0
        config.OffsetY = tonumber(self.Config.ToggleOffsetY) or 0
        config.Text = self._toggleStatusText or statusText()
        return config
    end

    function MiniBlock:SetTogglePosition(x, y, persist)
        x, y = tonumber(x), tonumber(y)
        if
            x == nil
            or y == nil
            or x ~= x
            or y ~= y
            or math.abs(x) == math.huge
            or math.abs(y) == math.huge
        then
            return false, self:T("MiniBlock-E3005")
        end
        self.Config.ToggleOffsetX = x
        self.Config.ToggleOffsetY = y
        self:RefreshToggleStatus()
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:ResetTogglePosition(persist)
        self.Config.ToggleOffsetX = 0
        self.Config.ToggleOffsetY = 0
        self:RefreshToggleStatus()
        if persist ~= false then
            self:SaveSettings()
        end
        return true
    end

    function MiniBlock:CapsuleLabel(stateKey)
        local brand = tostring(self.Config.BrandName or "MiniBlock")
        local format = tostring(self.Config.CapsuleFormat or "{brand} · {state}")
        local state = self:T(stateKey or "show")
        local text = format
            :gsub("{brand}", function()
                return brand
            end)
            :gsub("{state}", function()
                return state
            end)
        text = text:gsub("[%c]", " ")
        if text == "" then
            return brand .. " · " .. state
        end
        return text
    end

    local function createVisibilityToggle(parent)
        local old = parent:FindFirstChild("MiniBlockVisibilityToggle")
        if old then
            old:Destroy()
        end
        local gui = Utilities.create("ScreenGui", {
            Name = "MiniBlockVisibilityToggle",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 2147483001,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Parent = parent,
        })
        local viewport = Utilities.viewport()
        local width = math.max(1, math.min(120, viewport.X - 12))
        local bar = Utilities.create("Frame", {
            Name = "Bar",
            Size = UDim2.fromOffset(width, TOGGLE_HEIGHT),
            Position = UDim2.new(0.5, 0, 0, TOGGLE_TOP),
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = MiniBlock.Theme.bg,
            BackgroundTransparency = MiniBlock.Theme.panelTransparency,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = gui,
        })
        Utilities.surface(bar, "control")
        Utilities.theme(bar, "bg")
        local button = Utilities.create("TextButton", {
            Name = "VisibilityButton",
            Size = UDim2.fromOffset(math.max(1, width - TOGGLE_PAD * 2), TOGGLE_HEIGHT),
            Position = UDim2.fromOffset(TOGGLE_PAD, 0),
            BackgroundColor3 = MiniBlock.Theme.accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = MiniBlock.Theme.font,
            TextSize = 12,
            TextColor3 = MiniBlock.Theme.text,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClipsDescendants = true,
            Text = MiniBlock:CapsuleLabel("show"),
            ZIndex = 10,
            Parent = bar,
        })
        local status = Utilities.create("TextButton", {
            Name = "StatusInfo",
            Size = UDim2.fromOffset(0, TOGGLE_HEIGHT),
            Position = UDim2.fromOffset(TOGGLE_PAD + width + TOGGLE_GAP, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Font = MiniBlock.Theme.fontSoft,
            TextSize = MiniBlock.Config.TextSize,
            TextColor3 = MiniBlock.Theme.subtext,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
            RichText = true,
            Visible = false,
            ClipsDescendants = true,
            ZIndex = 11,
            Parent = bar,
        })
        return gui, button, bar, status
    end

    local function closeStatusPanel(owner)
        local menu = owner._statusMenu
        if menu and not menu.destroyed and menu.frame and menu.frame.Parent then
            menu:Show(false)
        end
    end

    local function placeStatusPanel(owner, menu)
        if not owner._toggleBar or not menu or not menu.frame then
            return
        end
        if menu.Layout then
            menu:Layout()
        end
        local x, y = floatingPosition(
            owner._toggleBar,
            Utilities.lastPressPosition,
            menu.frame.Size.X.Offset,
            menu.frame.Size.Y.Offset
        )
        menu:SetPosition(x, y)
    end

    function MiniBlock:_ToggleStatusPanel()
        local existing = self._statusMenu
        if existing and not existing.destroyed and existing.frame and existing.frame.Parent then
            if existing.frame.Visible then
                existing:Show(false)
            else
                existing:Show(true)
                if not existing.expanded then
                    existing:Toggle()
                end
                placeStatusPanel(self, existing)
            end
            return
        end
        if not self._toggleGui or not self._toggleBar then
            return
        end

        local themeNames = {}
        for name in pairs(self.Themes) do
            themeNames[#themeNames + 1] = name
        end
        table.sort(themeNames)

        local player = localPlayer()
        local function statusToggle(name, key, apiKey)
            return {
                Name = name,
                NameKey = key,
                Type = "toggle",
                Status = false,
                Icon = "lucide:activity",
                GetValue = function()
                    return self:GetToggleStatus()[apiKey] == true
                end,
                Callback = function(value)
                    self:SetToggleStatus({ [apiKey] = value }, false)
                    self:SaveSettings()
                end,
            }
        end
        local function capsuleColor3(key, fallback)
            local raw = self.Config[key]
            if type(raw) == "string" and raw ~= "" then
                local ok, color = pcall(Color3.fromHex, raw)
                if ok and typeof(color) == "Color3" then
                    return color
                end
            end
            return fallback or self.Theme.text
        end
        local function copyPlayerInfo()
            local values = statusValues()
            local account = player and string.format("%dd", tonumber(player.AccountAge) or 0) or "-"
            local membership = player
                    and player.MembershipType == Enum.MembershipType.Premium
                    and "Premium"
                or "None"
            local text = table.concat({
                "Name: " .. tostring(player and player.Name or "-"),
                "Display: " .. values.player,
                "User ID: " .. tostring(player and player.UserId or "-"),
                "Account age: " .. account,
                "Membership: " .. membership,
                "Map: " .. values.mapname,
                "Ping: " .. values.ping,
                "Health: " .. values.health,
                "Position: " .. values.position,
                "Players: " .. values.players,
                "Max players: " .. values.maxplayers,
                "Joined: " .. values.joined,
                "Left: " .. values.left,
                "Server contacts: " .. values.friends,
                "Place ID: " .. values.place,
                "Job ID: " .. values.job,
                "FPS: " .. values.fps,
                "Memory: " .. values.memory,
                "Runtime: " .. values.uptime,
            }, "\n")
            local copy = setclipboard or toclipboard
            if type(copy) == "function" then
                pcall(copy, text)
            end
            self:Notify(
                self:T("copy_player_info"),
                self:T("player_info_copied"),
                true,
                { Icon = "lucide:copy" }
            )
        end

        local customTitle = type(self.Config.SettingsTitle) == "string"
                and self.Config.SettingsTitle
            or ""
        local menuTitle = customTitle ~= "" and customTitle or "Status settings"
        local menuConfig = { isPopup = true, Icon = "lucide:settings" }
        if customTitle == "" then
            menuConfig.TitleKey = "capsule_settings"
        end
        local languageOptions, languageCodes = {}, {}
        for _, code in ipairs(self.LanguageOrder or { "en", "zh-cn" }) do
            local info = self.Languages and self.Languages[code]
            if info then
                local label = tostring(info.flag or "") .. " " .. tostring(info.label or code)
                languageOptions[#languageOptions + 1] = label
                languageCodes[label] = code
            end
        end
        local function currentLanguageLabel()
            for label, code in pairs(languageCodes) do
                if code == self.Config.Language then
                    return label
                end
            end
            return languageOptions[1]
        end
        local statusOptions = {
            {
                Name = "Language",
                NameKey = "language",
                Type = "dropdown",
                Icon = "lucide:globe",
                Options = languageOptions,
                Default = currentLanguageLabel(),
                GetValue = currentLanguageLabel,
                Callback = function(value)
                    self:SetLanguage(languageCodes[value] or "en", false)
                    self:SaveSettings()
                end,
            },
            {
                Name = "Theme",
                NameKey = "theme",
                Type = "dropdown",
                Icon = "lucide:moon",
                Options = themeNames,
                Default = self.Config.Theme,
                GetValue = function()
                    return self.Config.Theme
                end,
                Callback = function(value)
                    self:SetTheme(value, false)
                    self:SaveSettings()
                end,
            },
            {
                Name = "Text color",
                NameKey = "capsule_text_color",
                Type = "color",
                Icon = "lucide:type",
                Default = capsuleColor3("CapsuleTextColor", self.Theme.text),
                Callback = function(value)
                    self:SetCapsuleTextColor(value, false)
                    self:SaveSettings()
                end,
            },
            {
                Name = "Value color",
                NameKey = "capsule_value_color",
                Type = "color",
                Icon = "lucide:palette",
                Default = capsuleColor3("CapsuleValueColor", self.Theme.accent),
                Callback = function(value)
                    self:SetCapsuleValueColor(value, false)
                    self:SaveSettings()
                end,
            },
            {
                Name = "Basic fields",
                NameKey = "status_basic",
                Type = "submenu",
                Icon = "lucide:clock",
                Options = {
                    statusToggle("Local time", "toggle_time", "Time"),
                    statusToggle("Runtime", "toggle_uptime", "Uptime"),
                    statusToggle("Console errors", "toggle_errors", "Errors"),
                },
            },
            {
                Name = "Player fields",
                NameKey = "status_player",
                Type = "submenu",
                Icon = "lucide:user",
                Options = {
                    statusToggle("Player", "toggle_player", "Player"),
                    statusToggle("Username", "toggle_username", "Username"),
                    statusToggle("Team", "toggle_team", "Team"),
                    statusToggle("User ID", "toggle_user_id", "UserId"),
                    statusToggle("Account age", "toggle_account", "Account"),
                    statusToggle("Membership", "toggle_member", "Member"),
                    statusToggle("Health", "toggle_health", "Health"),
                    statusToggle("Position", "toggle_position", "Position"),
                },
            },
            {
                Name = "Map & server",
                NameKey = "status_map",
                Type = "submenu",
                Icon = "lucide:map",
                Options = {
                    statusToggle("Map name", "toggle_map_name", "MapName"),
                    statusToggle("Creator", "toggle_creator", "Creator"),
                    statusToggle("Genre", "toggle_genre", "Genre"),
                    statusToggle("Place version", "toggle_place_version", "PlaceVersion"),
                    statusToggle("Game ID", "toggle_game_id", "GameId"),
                    statusToggle("Place ID", "toggle_place", "Place"),
                    statusToggle("Job ID", "toggle_job", "Job"),
                    statusToggle("Players", "toggle_players", "Players"),
                    statusToggle("Max players", "toggle_max_players", "MaxPlayers"),
                    statusToggle("Joined", "toggle_joined", "Joined"),
                    statusToggle("Left", "toggle_left", "Left"),
                    statusToggle("Server time", "toggle_server_time", "ServerTime"),
                    statusToggle("Server contacts", "toggle_friends", "Friends"),
                },
            },
            {
                Name = "System fields",
                NameKey = "status_system",
                Type = "submenu",
                Icon = "lucide:activity",
                Options = {
                    statusToggle("Ping", "toggle_ping", "Ping"),
                    statusToggle("FPS", "toggle_fps", "FPS"),
                    statusToggle("Memory", "toggle_memory", "Memory"),
                    statusToggle("Platform", "toggle_platform", "Platform"),
                    statusToggle("Executor", "toggle_executor", "Executor"),
                    statusToggle("Device", "toggle_device", "Device"),
                    statusToggle("Input", "toggle_input", "Input"),
                    statusToggle("Resolution", "toggle_resolution", "Resolution"),
                    statusToggle("Quality", "toggle_quality", "Quality"),
                    statusToggle("Locale", "toggle_locale", "Locale"),
                },
            },
            {
                Name = "Save settings",
                NameKey = "save",
                Type = "button",
                Icon = "lucide:save",
                Callback = function()
                    if self:SaveSettings() then
                        self:Notify(
                            self:T("settings"),
                            self:T("saved"),
                            true,
                            { Key = "capsule-save" }
                        )
                    end
                end,
            },
            {
                Name = "Reload settings",
                NameKey = "load_settings",
                Type = "button",
                Icon = "lucide:refresh",
                Callback = function()
                    self:LoadSettings()
                    self:RefreshToggleStatus()
                    self:Notify(
                        self:T("settings"),
                        self:T("settings_loaded"),
                        true,
                        { Key = "capsule-reload" }
                    )
                end,
            },
            {
                Name = "Reset defaults",
                NameKey = "reset_settings",
                Type = "button",
                Icon = "lucide:refresh",
                Callback = function()
                    self:Confirm({
                        Title = self:T("reset_settings"),
                        Message = self:T("confirm_message"),
                        OnConfirm = function()
                            self:ResetSettings(false)
                            self:RefreshToggleStatus()
                            self:Notify(
                                self:T("settings"),
                                self:T("defaults_preview"),
                                true,
                                { Key = "capsule-defaults" }
                            )
                        end,
                    })
                end,
            },
            {
                Name = "Copy player info",
                NameKey = "copy_player_info",
                Type = "button",
                Icon = "lucide:copy",
                Callback = copyPlayerInfo,
            },
            {
                Name = "Reset position",
                NameKey = "toggle_reset_position",
                Type = "button",
                Icon = "lucide:arrow-right",
                Callback = function()
                    self:ResetTogglePosition()
                    self:RefreshToggleStatus()
                end,
            },
            {
                Name = "Clear errors",
                NameKey = "toggle_clear_errors",
                Type = "button",
                Icon = "lucide:trash",
                Callback = function()
                    self._consoleErrors = 0
                    self:RefreshToggleStatus()
                end,
            },
            {
                Name = "Open console",
                NameKey = "open_console",
                Type = "button",
                Icon = "lucide:terminal",
                Callback = function()
                    local opened = self:OpenConsole()
                    self:Notify(
                        self:T("open_console"),
                        self:T(opened and "console_opened" or "console_unavailable"),
                        opened,
                        { Key = "capsule-console" }
                    )
                end,
            },
            {
                Name = "Close",
                NameKey = "close",
                Type = "button",
                Icon = "lucide:x",
                Callback = function()
                    self:CloseStatusPanel()
                end,
            },
        }
        local appearance, fields, actions = {}, {}, {}
        for _, option in ipairs(statusOptions) do
            local name = option.Name
            if name == "Language"
                or name == "Theme"
                or name == "Text color"
                or name == "Value color"
            then
                appearance[#appearance + 1] = option
            elseif option.Type == "submenu" then
                fields[#fields + 1] = option
            else
                actions[#actions + 1] = option
            end
        end
        local menu = self:Menu(menuTitle, {
            {
                Name = "Appearance",
                NameKey = "appearance_settings",
                Type = "submenu",
                Icon = "lucide:palette",
                Options = appearance,
            },
            {
                Name = "Status fields",
                NameKey = "status_fields",
                Type = "submenu",
                Icon = "lucide:sliders-horizontal",
                Options = fields,
            },
            {
                Name = "Actions",
                NameKey = "action_settings",
                Type = "submenu",
                Icon = "lucide:wrench",
                Options = actions,
            },
        }, menuConfig)

        if not menu then
            return
        end
        self._statusMenu = menu
        menu:Show(true)
        if not menu.expanded then
            menu:Toggle()
        end
        placeStatusPanel(self, menu)
    end

    function MiniBlock:CloseStatusPanel()
        closeStatusPanel(self)
    end

    function MiniBlock:ToggleStatusPanel()
        return self:_ToggleStatusPanel()
    end

    local function bindVisibilityToggle(owner, parent)
        if owner._toggleGui and owner._toggleGui.Parent then
            return
        end
        if owner._toggleScope then
            owner._toggleScope:Destroy()
            owner._toggleScope = nil
        end
        closeStatusPanel(owner)
        local gui, button, bar, status = createVisibilityToggle(parent)
        owner._toggleGui, owner._toggleButton = gui, button
        owner._toggleBar, owner._toggleStatusLabel = bar, status
        owner._toggleStartedAt = owner._toggleStartedAt or wallSeconds()
        owner._consoleErrors = tonumber(owner._consoleErrors) or 0
        local scope = Utilities.Scope()
        owner._toggleScope = scope
        Utilities.marquee(button, scope)
        Utilities.feedback(button, scope)
        Utilities.press(button, scope, function()
            owner:ToggleVisible()
        end, function()
            owner:_ToggleStatusPanel()
        end)
        Utilities.press(status, scope, function() end, function()
            owner:_ToggleStatusPanel()
        end)
        local dragPointer, dragStartPosition, dragStartPoint, dragMoved
        local function finishDrag()
            if not dragPointer then
                return
            end
            local moved = dragMoved
            dragPointer, dragMoved = nil, false
            owner._toggleDragging = false
            if moved and bar.Parent then
                local point = bar.Position
                owner.Config.ToggleOffsetX = point.X.Offset
                owner.Config.ToggleOffsetY = point.Y.Offset - TOGGLE_TOP
                owner:SaveSettings()
                owner:RefreshToggleStatus()
            end
        end
        local function beginDrag(input)
            local kind = input.UserInputType
            if dragPointer then
                return
            end
            if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then
                return
            end
            dragPointer, dragStartPosition, dragStartPoint, dragMoved =
                input, bar.Position, input.Position, false
        end
        scope:Connect(button.InputBegan, beginDrag)
        scope:Connect(status.InputBegan, beginDrag)
        scope:Connect(UserInputService.InputChanged, function(input)
            if not dragPointer or not bar.Parent then
                return
            end
            local kind = input.UserInputType
            local mouse = kind == Enum.UserInputType.MouseMovement
                and dragPointer.UserInputType == Enum.UserInputType.MouseButton1
            if not (input == dragPointer or mouse) then
                return
            end
            local delta = input.Position - dragStartPoint
            if not dragMoved then
                if math.abs(delta.X) + math.abs(delta.Y) <= 8 then
                    return
                end
                dragMoved = true
                owner._toggleDragging = true
                closeStatusPanel(owner)
            end
            bar.Position = UDim2.new(
                0.5,
                dragStartPosition.X.Offset + delta.X,
                0,
                dragStartPosition.Y.Offset + delta.Y
            )
            Utilities.clampToViewport(bar, TOGGLE_MARGIN)
        end)
        scope:Connect(UserInputService.InputEnded, function(input)
            if not dragPointer then
                return
            end
            local mouse = dragPointer.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseButton1
            if input == dragPointer or mouse then
                finishDrag()
            end
        end)
        scope:Connect(UserInputService.WindowFocusReleased, finishDrag)
        local okLog, logService = pcall(game.GetService, game, "LogService")
        if okLog and logService and logService.MessageOut then
            scope:Connect(logService.MessageOut, function(_, messageType)
                if messageType == Enum.MessageType.MessageError then
                    owner._consoleErrors = (owner._consoleErrors or 0) + 1
                end
            end)
        end
        local okRun, runService = pcall(game.GetService, game, "RunService")
        if okRun and runService and runService.Heartbeat then
            local elapsed = 0
            scope:Connect(runService.Heartbeat, function(delta)
                elapsed = elapsed + (tonumber(delta) or 0)
                if elapsed < 1 then
                    return
                end
                elapsed = 0
                owner:RefreshToggleStatus()
            end)
        end
        owner:RefreshToggleStatus()
        scope:AddCleanup(function()
            owner._toggleDragging = false
            closeStatusPanel(owner)
            if gui.Parent then
                gui:Destroy()
            end
            if owner._toggleGui == gui then
                owner._toggleGui = nil
            end
            if owner._toggleButton == button then
                owner._toggleButton = nil
            end
            if owner._toggleBar == bar then
                owner._toggleBar = nil
            end
            if owner._toggleStatusLabel == status then
                owner._toggleStatusLabel = nil
            end
        end)
    end


    function MiniBlock:BindCapsule(parent)
        if self._toggleGui and self._toggleGui.Parent then
            return self._toggleGui
        end
        bindVisibilityToggle(self, parent)
        return self._toggleGui
    end
end
