# MiniBlock

Roblox Luau 向けのモジュール式フローティング UI ライブラリ。現在のバージョンは **12.3.18.0** です。

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## 特徴

- フローティングメニュー、サブウィンドウ、詳細パネル、ショートカット、通知、ステータスカプセル
- トグル、チェックボックス、ボタン、入力、ドロップダウン、カラー、スライダー、キーバインド
- テーマ、外観、角丸、透明度、文字サイズ、スケール
- 9 言語：English、简体中文、繁體中文、日本語、한국어、Français、Deutsch、Español、Русский
- ゲームごとの設定ファイル、複数プロファイル、任意の JSON 読み書き
- 画像アイコン、RichText、ローカル／ネットワークローダー

## クイックスタート

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## ライセンス

元のクレジットとライセンス情報を保持してください。

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
