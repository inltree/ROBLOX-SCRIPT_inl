# MiniBlock

模組化 Roblox Luau 浮動 UI 庫，目前版本 **12.3.18.0**。

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## 特色

- 浮動選單、子視窗、詳情面板、快捷按鈕、通知與狀態膠囊
- Toggle、Checkbox、按鈕、輸入框、下拉、顏色、滑桿與按鍵綁定
- 主題、外觀、圓角、透明度、文字大小與縮放
- 九種語言：English、简体中文、繁體中文、日本語、한국어、Français、Deutsch、Español、Русский
- 每個遊戲獨立設定檔，支援多個設定檔與任意 JSON 讀寫
- 圖片圖示、RichText、本地／網路載入器

## 快速開始

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## 授權

請保留原始出處與授權資訊。

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
