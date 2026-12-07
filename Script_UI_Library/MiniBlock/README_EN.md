# MiniBlock

Modular floating UI library for Roblox Luau. Current version: **20261207-11.2.1**.

Versioning: `YYYYMMDD-total.today.minor`. Example: `20261207-11.2.1` = 2026-12-06, 10th update overall, 5th update that day, minor revision 1.

- Menus, submenus, detail windows, pinned shortcuts, notifications and a top status capsule
- Toggle, checkbox, button, input, dropdown, color and slider controls
- Adjustable scale, radii, sizes, spacing, opacity, outline and theme colors
- Status capsule: time, runtime, errors, player, ping, health, position, server info and custom text
- WindUI-compatible icons: `lucide:` / `geist:` / `craft:` names backed by Footagesus/Icons assets, common icons offline, glyph fallback
- CoreGui first with PlayerGui fallback; one compact console line after loading
- Chinese / English UI, diagnostics and persistent settings
- Local module loading and GitHub raw loading

## Quick start

Web:

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock failed to load")
```

Local:

```lua
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
```

Demo:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

## Minimal example

```lua
local menu = MiniBlock:Menu("Example", {
    {
        Name = "Enabled",
        Type = "toggle",
        Default = false,
        Icon = "lucide:zap",
        Callback = function(value)
            print("toggle", value)
        end,
    },
    {
        Name = "Run",
        Type = "button",
        Icon = "lucide:play",
        Callback = function()
            MiniBlock:Notify("Done", "Action completed", true, { Icon = "lucide:check" })
        end,
    },
})

menu:Set("Enabled", true)
```

## Icons

Icons are text glyphs, so no ImageLabel or sprite sheet is required:

```lua
local home = { Name = "Home", Type = "button", Icon = "lucide:home" }

MiniBlock:RegisterIcon("brand", "▰")
local custom = { Name = "Brand", Type = "button", Icon = "brand" }

local star = { Name = "Favorite", Type = "button", Icon = "★" }
```

Menu titles and notifications also accept `Icon`:

```lua
local menu = MiniBlock:Menu("Tools", {
    { Name = "Settings", Type = "button", Icon = "lucide:settings" },
}, { TitleKey = "settings", Icon = "lucide:wrench" })

MiniBlock:Notify("Done", "Saved", true, { Icon = "lucide:check" })
```

## Customization

```lua
MiniBlock:SetBrand({ Name = "Tower UI", CapsuleFormat = "{brand} · {state}" }, false)
MiniBlock:SetMessage("hide", "Hide panel", "隐藏面板")
MiniBlock:RegisterTheme("Mine", { accent = "#78DCB4", bg = "#121A1E" })
MiniBlock:LoadTheme("FriendTheme", "https://example.com/theme.lua")
MiniBlock:SetTheme("FriendTheme", false)
```

See the development guide's customization section for the full list.

## Documentation

- [Development guide](docs/DEVELOPMENT.md)
- [Testing checklist](docs/TESTING.md)
- [Changelog](changelog/CHANGELOG.md)
- [中文说明](README.md)

## Structure

```text
MiniBlock/
├── MiniBlock.lua        compatibility entry
├── Demo.lua
├── loader/MiniBlock.lua real loader
├── modules/
├── docs/
├── changelog/
├── tests/
└── README.md / README_EN.md
```

Web deployment lives in `Script_UI_Library/MiniBlock/`. The web entry loads the loader and modules only from the repository, with a versioned cache when `writefile` is available.
