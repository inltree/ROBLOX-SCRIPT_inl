# MiniBlock

Modulare schwebende UI-Bibliothek für Roblox Luau. Aktuelle Version: **12.3.18.0**.

[English](../../README.md) · [简体中文](README.zh-cn.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## Funktionen

- Schwebende Menüs, Unterfenster, Detailpanels, Kurzaktionen, Benachrichtigungen und Statuskapsel
- Schalter, Checkboxen, Buttons, Eingaben, Dropdowns, Farben, Slider und Tastenbelegung
- Designs, Aussehen, Ecken, Transparenz, Textgröße und Skalierung
- 9 Sprachen: English, 简体中文, 日本語, 한국어, Français, Deutsch, Español, Русский
- Konfiguration pro Spiel, mehrere Profile und freies JSON-Lesen/Schreiben
- Bildsymbole, RichText, lokaler oder Netzwerk-Loader

## Schnellstart

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## Lizenz

Ursprüngliche Credits und Lizenzinformationen beibehalten.

- [Development](../DEVELOPMENT.md)
- [Changelog](../../changelog/CHANGELOG.md)
- [简体中文](README.zh-cn.md)
