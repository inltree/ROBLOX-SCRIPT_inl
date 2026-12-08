# MiniBlock

Bibliothèque d'interface flottante modulaire pour Roblox Luau. Version actuelle : **12.3.18.0**.

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## Fonctionnalités

- Menus flottants, sous-fenêtres, panneaux de détail, raccourcis, notifications et capsule d'état
- Interrupteurs, cases à cocher, boutons, champs, listes, couleurs, curseurs et raccourcis clavier
- Thèmes, apparence, arrondis, transparence, taille du texte et échelle
- 9 langues : English, 简体中文, 繁體中文, 日本語, 한국어, Français, Deutsch, Español, Русский
- Configuration par jeu, profils multiples et lecture/écriture JSON libre
- Icônes image, RichText, chargement local ou réseau

## Démarrage rapide

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## Licence

Conservez les crédits et les informations de licence d'origine.

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
