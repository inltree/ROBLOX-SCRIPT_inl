# MiniBlock

Modular floating UI library for Roblox Luau. Current version: **12.3.18.1**.

[English](README.md) · [简体中文](docs/i18n/README.zh-cn.md) · [日本語](docs/i18n/README.ja.md) · [한국어](docs/i18n/README.ko.md) · [Français](docs/i18n/README.fr.md) · [Deutsch](docs/i18n/README.de.md) · [Español](docs/i18n/README.es.md) · [Русский](docs/i18n/README.ru.md)

Versioning: `total.today.minor.patch`. Example: `12.3.18.0` = 12th update overall, 3rd that day, 17th cumulative minor release, patch 2.

- Menus, submenus, detail windows, pinned shortcuts, notifications, detached dropdown/color windows and a top status capsule
- Toggle, checkbox, button, input, dropdown, color, slider, label, divider and keybind controls
- Adjustable scale, radii, sizes, spacing, opacity, outline and theme colors
- Status capsule with Basic / Player / Map & server / System submenus: time, runtime, errors, player, User ID, membership, map name, place/job, players, joined/left totals, contacts, ping, health, position, FPS and memory
- Visual color picker, draggable dropdown windows and long-press shortcuts for action rows
- Markdown-like text: `**bold**`, `*italic*`, `~~strike~~`, `__underline__`, `[color=#RRGGBB]...[/color]` and headings
- WindUI-compatible icons: `lucide:` / `geist:` / `craft:` names backed by Footagesus/Icons assets; no built-in emoji fallback
- CoreGui first with PlayerGui fallback; one compact console line after loading
- Eight UI languages: English, Simplified Chinese, Japanese, Korean, French, German, Spanish and Russian, plus diagnostics and persistent settings
- Network loader with optional local install at `MiniBlock/MiniBlock.lua` + `MiniBlock/modules/` (relative paths only)

## Quick start

Network (`loadstring` + `game:HttpGet`):

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock failed to load")
```

Local install (executor-relative paths):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Install.luau"))()
-- creates MiniBlock/MiniBlock.lua and MiniBlock/modules/*.lua
```

Then load locally:

```lua
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
```

The loader uses the local set only when all nine modules exist; otherwise it loads the complete set from the network. A partial local folder never mixes versions.

## Metadata and announcements

`meta.json` stores the display version, update announcement and loading notice. The loader reads it from `MiniBlock/meta.json` for local installs or `<root>/meta.json` for network installs.

```lua
getgenv().MiniBlockMetaUrl = "https://example.com/my-miniblock-meta.json"
```

Set `MiniBlockMetaUrl` before loading to replace the metadata without changing library code. `meta.loading.show = false` disables the popup; `MiniBlock:ShowMetaNotice()` opens it manually.

If `meta.json` cannot be read, `MiniBlock.Version` stays `nil` and the load report prints `unknown`; there is no hardcoded version fallback.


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

Icons use the same [Footagesus/Icons](https://github.com/Footagesus/Icons) assets as WindUI. Common icons are bundled by asset ID and work offline; other names lazily load a pack. Built-in emoji/Unicode icons were removed; only explicitly registered custom glyphs remain.

```lua
local home = { Name = "Home", Type = "button", Icon = "lucide:home" }

MiniBlock:RegisterIcon("brand", "▰")
local custom = { Name = "Brand", Type = "button", Icon = "brand" }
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
MiniBlock:SetMessage("hide", "Hide panel", "隐藏界面")
MiniBlock:RegisterTheme("Mine", { accent = "#78DCB4", bg = "#121A1E" })
MiniBlock:LoadTheme("FriendTheme", "https://example.com/theme.lua")
MiniBlock:SetTheme("FriendTheme", false)
```

See the development guide's customization section for the full list.

## Documentation

- [Development guide](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](docs/i18n/README.zh-cn.md)

## Structure

```text
MiniBlock/
├── Demo.lua
├── Install.luau           local downloader
├── loader/MiniBlock.lua  entry and module loader
├── modules/
├── docs/
├── changelog/
├── README.md             English (default)
└── docs/i18n/            seven localized READMEs
```

The loader first checks executor-relative `MiniBlock/modules/` and `modules/`; a local install is used only when all nine modules are present. Otherwise it fetches the complete set from `Script_UI_Library/MiniBlock/modules/` on GitHub raw. No absolute device paths are used.
