# MiniBlock Developer Guide

Version: 12.3.18.2

Versioning: `total.today.minor.patch`. Example: `12.3.18.0` = 12th update overall, 3rd that day, 17th cumulative minor release, patch 2.

MiniBlock is a modular floating UI library for Roblox Luau executors. Icons use the same Footagesus/Icons assets as WindUI; common icons are bundled by asset ID. Built-in emoji glyphs were removed; only explicit custom glyphs remain. The 3.10 line fixed dropped button clicks on executors that emit `Activated` before the global `InputEnded`; 3.10.1 made the top toggle a fixed capsule; 12.3.18.0 adds customizable dialogs, image-only built-in icons, detached dropdown/color windows and layout fixes.

## Features

- Menus, draggable submenus, detail windows and a shared shortcut panel
- Toggle, checkbox, button, input, dropdown, color, slider, label, divider and keybind controls
- Adjustable scale, radii, sizes, text size, spacing, opacity, outline and scroll speed
- Nine editable theme colors plus custom themes
- Top status capsule with local time, runtime, console errors, Job ID, Place ID, players, templates and custom text
- WindUI-compatible image icons: `lucide:`/`geist:`/`craft:` names, bundled common assets, lazy pack loading; no built-in emoji fallback
- Nine UI languages (English, Simplified/Traditional Chinese, Japanese, Korean, French, German, Spanish, Russian), diagnostics, persistent settings and independent notifications
- GitHub raw network loading plus optional executor-relative local install (`MiniBlock/`), no absolute paths or cache

## Quick start

Network (`loadstring` + `game:HttpGet`):

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock failed to load")
```

Optional local install (relative executor paths only):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Install.luau"))()
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
```

`Install.luau` writes `MiniBlock/MiniBlock.lua` and `MiniBlock/modules/*.lua`. The loader checks `MiniBlock/modules/` and `modules/`; a local install is used only when all nine modules exist. Otherwise it loads the complete set from GitHub raw. No absolute device paths are used.

Demo:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

The Demo uses the same relative local entry when present and falls back to the network.

## Structure

```text
MiniBlock/
├── Demo.lua
├── Install.luau            local downloader (relative paths)
├── loader/MiniBlock.lua   entry and module resolution
├── modules/
│   ├── messages.lua       text, errors, localization
│   ├── theme.lua          themes, appearance, persistence
│   ├── util.lua           utilities, gestures, icons, scopes
│   ├── text.lua           marquee
│   ├── status.lua         feature status panel
│   ├── notify.lua         notifications
│   ├── detail.lua         detail windows and sliders
│   └── menu.lua           menus, controls, shortcuts, status capsule
├── docs/
│   ├── DEVELOPMENT.md
│   ├── DEVELOPMENT_ZH-CN.md
├── changelog/
│   ├── CHANGELOG.md
│   └── CHANGELOG_ZH-CN.md
├── README.md              English (default)
└── README.zh-cn.md        Simplified Chinese
```

The loader is the only entry point. Required APIs: `loadstring`; `game:HttpGet` for network mode; `readfile`/`writefile` for local install and settings.

## Load report

After a successful load the console prints one compact line without indentation:

```text
[MiniBlock] 12.3.18.0 | entry web | modules 9/9 | local 0 | web 9 | base Script_UI_Library/MiniBlock/modules/ | 32 ms
```

The fields are version, entry, loaded/total modules, local/web counts, the resolved base and elapsed time. `MiniBlock.LoadStats` exposes `Entry`, `Base`, `Local`, `Web`, `ModuleSources[name] = { path, kind }` and `ElapsedMs`:

```lua
print(MiniBlock.LoadStats.Entry, MiniBlock.LoadStats.Base)
print(MiniBlock.LoadStats.ModuleSources.menu.path)
print(MiniBlock.LoadStats.ModuleSources.menu.kind) -- local / web
```

A failed load prints no success report; the error report is written to the console and copied to the clipboard. Runtime errors also auto-copy by default and can be disabled in settings.

## Menus

```lua
local menu = MiniBlock:Menu("Players", {
    {
        Name = "Enabled",
        Type = "toggle",
        Default = false,
        Icon = "lucide:zap",
        Callback = function(value)
            print(value)
        end,
    },
    { Name = "Mode", Type = "dropdown", Options = { "Light", "Standard" } },
    { Name = "Note", Type = "input", Placeholder = "Press Enter" },
    {
        Name = "Run",
        Type = "button",
        Icon = "lucide:play",
        Callback = function()
            MiniBlock:Notify("Done", "Clicked", true)
        end,
    },
}, { TitleKey = "features", Icon = "lucide:home" })

menu:Set("Enabled", true)
print(menu:Get("Enabled"))
menu:Pin("Enabled")
menu:Unpin("Enabled")
menu:SetPosition(24, 90)
menu:Show(false)
```

Menu config accepts `TitleKey`, `Icon`, `Id` and `Title`. `Id` is the registry key; `Title` overrides the display name. Reusing an `Id` destroys the old window, while the same display title with different IDs can coexist. Duplicate option names register only the first.

```lua
local menu = MiniBlock:Menu("Players", {
    { Name = "Enabled", Type = "toggle" },
}, { Id = "player-panel", Title = "Player panel", Icon = "lucide:user" })

MiniBlock:GetMenu("player-panel")
MiniBlock:ListMenus()
MiniBlock:DestroyMenu("player-panel")
``` A submenu row toggles its child window: the first click creates and expands it, the second hides it, and the third shows it again. Collapsing the parent keeps every child window open at its current position; hiding or destroying the parent still closes its children.

| Method | Description |
|---|---|
| `menu:Show(value)` | Show or hide the window |
| `menu:Toggle()` | Expand or collapse |
| `menu:Set(name, value)` | Set a value and fire its callback |
| `menu:Get(name)` | Read the current value |
| `menu:Pin(name)` | Pin a toggle to the shortcut panel |
| `menu:Unpin(name)` | Remove a shortcut |
| `menu:SetPosition(x, y)` | Move and persist the window |
| `menu:Destroy()` | Destroy window, submenus, details and shortcuts |

`GetMenu(idOrTitle)` accepts either the registry ID or display title; `DestroyMenu` returns `false` when no live menu matches; `ListMenus` returns live menus sorted by ID.

## Controls

| Type | Behavior |
|---|---|
| toggle | Capsule track and round thumb; supports pin, Details and Icon |
| checkbox | Square checkbox with a Tora-style image tick clipped open from the left; boolean Default; supports pin, but never enters feature status |
| button | Runs Callback; with Details only, clicking the row also opens details; supports pin |
| submenu | Creates a draggable, collapsible, scrollable child menu; supports pin |
| dropdown | Opens a detached, draggable choices window placed below/above the creator row (or beside it when space is tight), so it never covers the clicked row. `Multi = true` toggles several values; `Get()` returns a table, otherwise a string. Selecting never closes it; only clicking the creator row toggles it. |
| input | Text field, Enter submits; `Placeholder` / `PlaceholderKey` |
| color | Opens a draggable visual picker with live preview, HEX input, RGB sliders and preset swatches. Choosing a color keeps it open; only the creator row closes it. |
| keybind | Click to listen for a keyboard key; stores the key name and fires Callback |
| label | Non-interactive text row; `Wrap = true` enables wrapping |
| divider | Non-interactive separator line |

```lua
{ Name = "Tags", Type = "dropdown", Multi = true, AllowNone = false, Options = { "A", "B", "C" }, Default = { "A" } }
-- Options may also be { Title = "Label", Value = 1 } tables; the caption shows Title.
-- Menu:Get("Tags") -> { "A", "C" } after selecting C
Menu:SetOptions("Tags", { "A", "B", "D" }) -- refresh in place, even while open
Menu:RefreshOptions("Tags")

-- Or resolve options on every open:
{ Name = "Live", Type = "dropdown", Options = function() return CurrentList end }
```

Shared fields: `Name`, `NameKey`, `Type`, `Default`, `Status`, `Icon`, `GetValue`, `Callback`, `Details`. `Status = false` keeps a toggle out of the feature status panel.

`GetValue` is read during init, language changes and appearance refreshes without firing Callback. Programmatic `Set` and user actions fire Callback; initial toggle/checkbox values do not.

All action rows (toggle, checkbox, button, submenu, dropdown, color and keybind) can be pinned with a hold. Dragging the window or row does not create a shortcut; a hold is only accepted when the pointer stays within the 8 px dead zone. Shortcut buttons use a compact action face instead of a switch.

### Details sliders

```lua
Details = {
    {
        Name = "Scale",
        NameKey = "scale",
        Min = 65,
        Max = 150,
        Step = 1,
        Default = 100,
        CommitOnRelease = true,
        GetValue = function()
            return MiniBlock.Config.UIScale * 100
        end,
        Format = function(value)
            return string.format("%.0f%%", value)
        end,
        Callback = function(value)
            MiniBlock:SetAppearance({ UIScale = value / 100 }, false)
        end,
    },
}
```

`Step > 0` quantizes from Min and keeps both endpoints. `CommitOnRelease = true` previews while dragging and commits once on the matching mouse/touch release. Cancellation, hiding, theme changes or destroying details never commit a pending value.

## Icons

Icons use the same [Footagesus/Icons](https://github.com/Footagesus/Icons) assets as WindUI. Common icons are bundled by asset ID; other names lazily load the matching pack. Built-in emoji/Unicode icons were removed. `Icon` works on menu titles, options, dropdown headers, notifications and dialog icons:

```lua
local menu = MiniBlock:Menu("Tools", {
    { Name = "Home", Type = "button", Icon = "lucide:home" },
    { Name = "Settings", Type = "button", Icon = "lucide:settings" },
}, { TitleKey = "utilities", Icon = "lucide:wrench" })

MiniBlock:Notify("Done", "Saved", true, { Icon = "lucide:check" })

-- Explicit custom glyphs are opt-in; built-in UI icons are image assets.
MiniBlock:RegisterIcon("brand", "B")
local custom = { Name = "Brand", Type = "button", Icon = "brand" }
```

Names may carry `lucide:`, `geist:` or `craft:` prefixes; only the suffix is matched. Bare names work too. Unknown names are omitted rather than replaced with an emoji. Common bundled names include: home, settings, globe, moon, sparkles, grid, eye, eye-off, sliders, toggle, palette, activity, zap, check, list, edit, folder, bell, star, trash, refresh, file, bug, play, pause, shield, map, arrow-right, chevron-right, rocket, logout, save, copy, x, database, user, clock, warning, info, link, code, volume, wifi, server, calendar, camera, image, music, gamepad, wrench, plus, minus, search, heart, lock, unlock, download, upload, filter, sort, power, flag, key, tag, terminal, sun, bookmark, rotate-ccw and move.

| Method | Description |
|---|---|
| `MiniBlock:RegisterIcon(name, glyph)` | Register an explicit custom glyph fallback |
| `MiniBlock:ResolveIcon(name)` | Resolve an image asset or custom glyph |
| `MiniBlock:CreateIcon(parent, name, size)` | Create the ImageLabel used by the UI |
| `MiniBlock:IconText(name, text)` | Legacy text prefix; image icons are added as separate ImageLabels |
| `MiniBlock:GetIcon(name)` | Return an explicitly registered custom glyph |

Image icons are tinted by the theme text color and never overlap captions: row/header icons cancel the shared `UIPadding`, and dropdown/checkbox checks use the check asset.

## Rich text

Text labels, menu titles/option names, notifications, dialogs and the capsule status text support lightweight Markdown. `RichText = false` in `Config` turns parsing off.

```lua
MiniBlock:Notify("**Done**", "~~Old~~ [color=#55DD88]New[/color]", true)
MiniBlock:SetMessage("custom", "**Bold** *italic*", "**粗体** *斜体*")
print(MiniBlock.U.RichText("**Bold** ~~Strike~~ [color=#FF5555]Red[/color]"))
print(MiniBlock.U.ColorText("Green", "#55DD88"))
MiniBlock.U.SetText(someLabel, "### Heading")
print(MiniBlock:RichText("**Bold** [color=red]Red[/color]"))
print(MiniBlock:ColorText("Green", "#55DD88"))
```

Supported: `**bold**`, `*italic*`, `~~strike~~`, `__underline__`, `` `code` ``, `[color=#RRGGBB]text[/color]`, named colors (`red`, `green`, `blue`, `yellow`, `orange`, `purple`, `white`, `gray`) and leading `#`/`##`/`###` headings (bold + accent color). Raw `<`/`>` are escaped. Input boxes and code blocks stay raw. Use `Utilities.RichText` / `Utilities.ColorText` / `Utilities.SetText` for your own labels.

## Status capsule

The capsule starts at the top center. Its left segment hides/restores the UI and its right segment shows status; both share one background and outline. Hold either segment to drag it; the position is saved. Status refreshes once per second. Fields appear in the order they were first enabled; disabling removes a field and re-enabling puts it at the end. The template/custom fields/extra text stay after the normal fields in their fixed order.

```lua
MiniBlock:SetToggleStatus({
    Time = true,
    Uptime = true,
    Errors = true,
    Job = true,
    Place = true,
    Players = false,
    Player = false,    -- player name
    Ping = false,      -- latency
    Health = false,    -- health
    Position = false,  -- coordinates
    Account = false,   -- account age
    MapName = false,   -- marketplace place name
    UserId = false,    -- local player User ID
    Member = false,    -- Premium / None
    MaxPlayers = false,
    Joined = false,    -- players joined this session
    Left = false,      -- players left this session
    Friends = false,   -- server contacts
    FPS = false,
    Memory = false,
    Extra = "",
}, false)

MiniBlock:SetToggleStatus({
    Template = "{time} · {uptime} · E{errors} · {job} · {place}",
}, false)

MiniBlock:SetCapsuleTextColor("#FFD166") -- label color
MiniBlock:SetCapsuleValueColor("#7DBEFF") -- value color
MiniBlock:SetCapsuleColors({ Text = "#FFD166", Value = "#7DBEFF" })
MiniBlock:ResetTogglePosition()
MiniBlock:SetTogglePosition(24, 6)
MiniBlock:GetToggleStatus()
MiniBlock:RefreshToggleStatus()
MiniBlock:ToggleStatusPanel()
MiniBlock:EnableAllStatusFields()   -- one-click: all fields on, capsule visible
MiniBlock:DisableAllStatusFields()
MiniBlock:SetAllStatusFields(true, false)
```

Tokens: `{time}`, `{uptime}`, `{errors}`, `{job}`, `{place}`, `{mapname}`, `{players}`, `{maxplayers}`, `{joined}`, `{left}`, `{friends}`, `{player}`, `{userid}`, `{member}`, `{ping}`, `{health}`, `{position}`, `{account}`, `{fps}`, `{memory}`, `{version}`, `{extra}`. A non-empty template takes precedence over field switches; otherwise `Fields` are appended as `Name value`. A failing `Fields.Get` is skipped.

Clicking the status area opens a settings submenu. Status switches are grouped into four child submenus opened at the tap position: **Basic fields** (time/runtime/errors), **Player fields** (player, username, team, User ID, account, membership, health, position), **Map & server** (map name, creator, genre, place version, place/game/job IDs, current/max players, joined/left totals, server contacts, server uptime) and **System fields** (ping, FPS, memory, platform, executor, device, input, resolution, quality, locale). Text and value colors are editable in the same menu. Language, theme, save/reload/reset, copy player info, open console, reset position, clear errors and close stay in the main list. Copied player info includes name, User ID, account age, membership, ping, health, position, place/server and runtime. When every field is off, a tiny entry remains inside the capsule. Offsets from 3.10.0 are reset once on upgrade to 3.10.1.

## Customization and branding

Public runtime customizations:

```lua
MiniBlock:SetBrand({
    Name = "Tower UI",
    CapsuleFormat = "{brand} · {state}",
    SettingsTitle = "Tower UI settings",
}, false)

MiniBlock:SetMessage("hide", "Hide panel", "隐藏面板")
MiniBlock:SetMessage("toggle_ping", "Latency", "网络延迟")

MiniBlock:RegisterTheme("Mine", {
    accent = Color3.fromRGB(120, 220, 180),
    bg = "#121A1E",
})
MiniBlock:LoadTheme("FriendTheme", "https://example.com/theme.lua")
MiniBlock:SetTheme("FriendTheme", false)

MiniBlock:SetToggleStatus({
    Template = "{player} · {ping} · {health}",
    Fields = { { Name = "Job", Get = function() return game.JobId end } },
}, false)
MiniBlock:SetAppearance({ CornerRadius = 14, TextSize = 13 }, false)
```

Dynamic: brand/capsule format/settings title, themes and colors, appearance values, status fields/templates, all `Messages` strings, menu titles, control `NameKey`, icons, notification content, config profile and UI parent.

Use the `Menu` title or `TitleKey` for menu titles, `Name`/`NameKey` for controls and `Icon` for icons. `SetMessage` changes the current run only; call it on startup if you need it again. `RegisterTheme`/`LoadTheme` accept Color3 or six-digit hex.

Internal constants (layout defaults, error codes and module order) should not be edited directly; use the public APIs or `Config`.

## Shortcuts and notifications

Hold a toggle for about 0.5 s to pin it; the hold itself never toggles. Hold a shortcut to remove it. Only toggles can be pinned, each toggle has at most one shortcut, and the total is unlimited; the panel scrolls within `ShortcutMaxHeight` and scrolls to the newest pin automatically. All menus share one ordered, draggable, collapsible shortcut panel.

```lua
MiniBlock:SetShortcutsCollapsed(false, false)
MiniBlock:SetShortcutPosition(24, 200, false)
MiniBlock:ClearShortcuts()
```

```lua
MiniBlock:Notify("Title", "Body", true, {
    Key = "unique-key",
    Position = "center", -- top-left / top-right / bottom-left / bottom-right
                         -- center / top-center / bottom-center / custom
    Width = 260,
    Height = 64,
    Duration = 3,
    Icon = "lucide:bell",
})

MiniBlock:SetNotificationLayout({
    Position = "custom",
    X = 40,
    Y = 80,
    Width = 280,
    Height = 64,
}, false)
```

At most five notifications are kept; the oldest is removed when space is short. Hiding the UI only pauses marquees. `center` stacks as a centered column; `top-center` / `bottom-center` stack from the top/bottom middle; `custom` uses `X` / `Y` canvas offsets.

## Confirmation dialog

```lua
local dialog = MiniBlock:Confirm({
    Title = "Delete save?",
    Message = "This cannot be undone.",
    ConfirmText = "Delete",
    CancelText = "Cancel",
    Danger = true, -- red confirm button
    Icon = "lucide:warning",
    OnConfirm = function()
        -- destructive action
    end,
    OnCancel = function() end,
})

dialog:Confirm()
dialog:Cancel()
dialog:Close()
```

The dialog adds a blocking dark overlay and a centered panel. Only one confirmation is open at a time; opening another closes the previous one. `handle.Frame` and `handle.Overlay` are exposed if a script needs custom positioning.

For arbitrary content use `Dialog`; callbacks receive an input-value table:

```lua
local dialog = MiniBlock:Dialog({
    Title = "Edit preset",
    Icon = "lucide:edit",
    Message = "Optional description above the fields.",
    Inputs = {
        { Name = "name", Label = "Preset name", Default = "Default" },
        { Name = "notes", Label = "Notes", Multiline = true },
    },
    Code = {
        Text = "print('copy me')",
        Copyable = true,
        Height = 90,
    },
    Buttons = {
        {
            Name = "Save",
            Text = "Save",
            Icon = "lucide:save",
            Style = "primary",
            Callback = function(values)
                print(values.name, values.notes)
            end,
        },
        { Name = "Cancel", Text = "Cancel", Icon = "lucide:x" },
    },
})

dialog:SetValue("name", "New preset")
print(dialog:GetValues().name)
dialog:Activate("Save")
dialog:Close()
```

`Confirm` also accepts `Inputs`, `Code` and `Buttons`; its default buttons pass `{ name = value }` to `OnConfirm`. Code blocks are copied on click when `Copyable` is not false, and button icons use the same image asset system.

## Appearance, themes and settings

```lua
MiniBlock:SetTheme("Ocean")
MiniBlock:SetStylePreset("Soft") -- Soft / Compact / Square
MiniBlock:SetAppearance({
    UIScale = 1.05,
    WindowWidth = 200,
    WindowMaxHeight = 420,
    ItemHeight = 34,
    Opacity = 0.08,
}, false)
MiniBlock:SaveSettings()
```

Defaults: width 196, row height 34, window radius 10, control radius 6, padding 8, spacing 6, text size 12, header 36, scale 1, opacity 0.08.

| Field | Range / meaning |
|---|---|
| UIScale | 0.65–1.5 |
| WindowWidth / WindowMaxHeight | 120–280 / 180–640 |
| CornerRadius / ControlRadius | 0–24 / 0–20; 0 is square |
| ItemHeight / HeaderHeight | 24–48 / 28–56 |
| WindowPadding / ItemSpacing | 4–16 / 2–14 |
| TextSize | 10–18 |
| StrokeThickness / UseStroke | 0–3 / show outline |
| Opacity | 0–0.6 |
| MarqueeSpeed | 10–80 |
| ShortcutColumns / ShortcutWidth / ShortcutMaxHeight | 1–4 / 160–560 / 100–640 |
| HoverEffects / ReducedMotion | press feedback / reduced animation |
| ShowStatus / ShowNotifications | status panel / notifications |
| ToggleShowTime / ToggleShowUptime / ToggleShowErrors | status fields |
| ToggleShowJob / ToggleShowPlace / ToggleShowPlayers | server identifier fields |
| ToggleShowPlayer / ToggleShowPing / ToggleShowHealth | player / ping / health |
| ToggleShowPosition / ToggleShowAccount / ToggleShowUserId / ToggleShowMember | position / account / user ID / membership |
| ToggleShowMapName / ToggleShowMaxPlayers | map name / maximum players |
| ToggleShowJoined / ToggleShowLeft / ToggleShowFriends | joined / left totals / server contacts |
| ToggleShowFPS / ToggleShowMemory | FPS / memory |
| ToggleFieldOrder | activation order of capsule fields |
| ToggleTemplate / ToggleExtra | template / custom text |
| LanguageAuto | auto-detect UI language from Roblox locale |
| ToggleOffsetX / ToggleOffsetY | capsule offset |
| BrandName / CapsuleFormat / SettingsTitle | brand, capsule format, settings title |
| GuiParent | `core` prefers CoreGui (default); `player` prefers PlayerGui |

`SetAppearance` validates the whole numeric batch and rejects invalid values without partial writes. `LoadSettings` reads `MiniBlock/config/<game>_<PlaceId>.json` (change with `SetConfigPath`); `ResetSettings` restores defaults while keeping the path; `SaveSettings` returns success and an error.

```lua
MiniBlock:RegisterTheme("Mint", {
    accent = "#5ED2BE",
    accentWarm = "#7DB4DC",
    bg = "#121A1E",
    bgSoft = "#263236",
    panel = "#1A262A",
    stroke = "#527876",
    text = "#EEF6F4",
    subtext = "#AAC0BC",
    danger = "#E66469",
})
MiniBlock:SetTheme("Mint", false)
```

Colors accept Color3 or six-digit hex strings. Custom themes persist in `Config.CustomThemes`.

## Lifecycle and layout

```lua
MiniBlock:SetFeatureStatus("Example", true)
MiniBlock:SetStatusVisible(true)
MiniBlock:SetStatusPosition("bottom-right")
MiniBlock:SetVisible(false)
MiniBlock:ToggleVisible()
MiniBlock:Destroy()
```

The feature status panel keeps first-enable order and supports four corners; a name stays visible while any source still enables it. Hiding keeps control state; `Destroy` clears GUI, scopes, delayed tasks, events and shortcuts.

The main UI uses a Frame with UIScale. Effective scale is computed from the viewport and requested size; orientation, camera and appearance changes trigger relayout and clamping. New menus choose their initial slot from the viewport, menu width and existing window rectangles, preferring non-overlapping positions; saved positions still win. Menus, details, status and shortcut panels scroll when content overflows.

## Text and language

Overflowing titles, buttons, status rows, detail labels and notifications scroll horizontally; short text stays still. All overflowing labels share one Heartbeat connection, removed on hide or destroy. `MarqueeSpeed` controls speed and `ReducedMotion` disables transitions and automatic marquee.

```lua
MiniBlock:SetLanguage("auto")     -- detect from Roblox locale
MiniBlock:SetLanguage("zh-cn")    -- force Chinese
MiniBlock:SetLanguage("en", false)
```

`LanguageAuto` defaults to true: `LocalizationService.SystemLocaleId`, `RobloxLocaleId` and `Player.LocaleId` are checked, and a `zh*` locale selects `zh-cn`, otherwise `en`. Calling `SetLanguage` with `en`/`zh-cn` disables auto mode; `SetLanguage("auto")` re-enables it. `DetectLanguage()` exposes the detected value. `zh` is accepted as a legacy alias. `MiniBlock:OpenConsole()` opens the Roblox developer console with F9. Strings live in `modules/messages.lua`; extend with `MiniBlock.Messages[key] = { en = "...", ["zh-cn"] = "..." }` and read with `MiniBlock:T(key)`. `NameKey`, detail `NameKey` and menu `TitleKey` refresh with language changes; lazily created submenus inherit `NameKey`.

## Errors and diagnostics

Groups: `MiniBlock-E1xxx` bootstrap/module, `E2xxx` UI/callback, `E3xxx` settings, `E9001` diagnostic example, `E9999` uncategorized.

```text
[MiniBlock][ERROR][MiniBlock-E2002] Callback execution failed.
Version: 12.3.18.2

Versioning: `total.today.minor.patch`. Example: `12.3.18.0` = 12th update overall, 3rd that day, 17th cumulative minor release, patch 2.
Time: 2026-12-06T00:00:00Z
Context: toggle.Sample
Details: original executor exception
Traceback: original call stack
```

`ReportError` records history, warns and copies according to settings; identical errors merge within two seconds and history keeps at most 50 entries. `GetErrors` returns copies; `CopyError` copies the latest. The status capsule error count listens to every `LogService` `MessageError` after startup; it is separate from the library history.

## Demo

The demo has three top-level menus:

| Menu | Contents |
|---|---|
| Showcase | Basics (instructions/button/toggle/checkbox/input) → Choices (dropdown/color/keybind) → Advanced (sliders/submenu/rich text/divider) |
| Settings | Appearance (presets/Layout/Surface/Colors) → Behavior (shortcut layout/Behavior); language/theme/config/status live in the capsule settings |
| Utilities | Shortcuts & config (pin/clear/reload/defaults) → Interaction (temporary window/hide/Confirm/custom Dialog/additional panel/destroy panel) → Notifications → Diagnostics → Danger |

Behavior, Colors, Notifications and Diagnostics are lazily created submenus. Only Showcase opens on startup; Notifications previews four corners, center, top/bottom center and custom positions.

## Multiple scripts and UI parent

MiniBlock is a singleton: when script A loads it and script B loads it again, B receives the same instance. B can call `MiniBlock:Menu` for its own windows; different titles do not affect A. If both use the same menu title, the later one destroys the earlier window. Any script calling `Destroy` clears the whole UI, which is expected for a shared singleton.

The UI prefers CoreGui by default. Initialization probes whether a ScreenGui can be parented there and falls back to PlayerGui when an anti-cheat rejects it. Init also removes stale MiniBlock windows from both parents. The persistent setting is `GuiParent = "core" | "player"`; `MiniBlock:SetGuiParent("player", false)` changes it. The setting applies on the next `Init`; to switch at runtime, call `Destroy` then `Init`, which discards existing menus.

## Limitations

- Executors must provide `loadstring`; network loading needs `game:HttpGet`, local loading needs `readfile`.
- Network loading makes about nine requests on first load. A local install avoids them; a network failure reports `MiniBlock-E1002` only when no complete local module set exists.
- Icon assets come from Footagesus/Icons (MIT, the same packs WindUI uses). Common icons are bundled; other names load a pack on first use. If the network or assets are blocked, unknown names are omitted; only explicitly registered custom glyphs are used.
- Real touch timing, font rendering and safe-area behavior still need device verification.
- The regression harness uses a lightweight Roblox API model; it does not replace in-game testing.

## API index

| Area | Methods |
|---|---|
| Entry | `Init`, `Destroy`, `Menu`, `Notify` |
| Visibility | `SetVisible`, `ToggleVisible` |
| UI parent | `SetGuiParent` |
| Status panel | `SetFeatureStatus`, `SetStatusVisible`, `SetStatusPosition` |
| Top capsule | `SetToggleStatus`, `GetToggleStatus`, `SetTogglePosition`, `ResetTogglePosition`, `RefreshToggleStatus`, `ToggleStatusPanel`, `CloseStatusPanel` |
| Appearance | `SetTheme`, `RegisterTheme`, `SetAppearance`, `SetStylePreset` |
| Icons | `RegisterIcon`, `GetIcon`, `IconText`, `ResolveIcon`, `CreateIcon` |
| Branding | `SetBrand`, `SetMessage` |
| External themes | `LoadTheme`, `RegisterTheme` |
| Shortcuts | `SetShortcutsCollapsed`, `SetShortcutPosition`, `ClearShortcuts` |
| Notifications | `SetNotificationLayout`, `Notify` |
| Dialogs | `Confirm`, `Dialog` |
| Settings | `SaveSettings`, `LoadSettings`, `ResetSettings`, `SetConfigPath`, `UseConfig`, `SaveProfile`, `LoadProfile`, `SaveJSON`, `LoadJSON` |
| Language | `SetLanguage`, `DetectLanguage`, `T`, `BindText` |
| Console | `OpenConsole` |
| Rich text | `RichText`, `ColorText`, `U.RichText`, `U.ColorText`, `U.SetText` |
| Diagnostics | `ReportError`, `GetErrors`, `CopyError` |
