# MiniBlock

Модульная библиотека плавающего UI для Roblox Luau. Текущая версия: **12.3.18.0**.

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## Возможности

- Плавающие меню, дочерние окна, панели деталей, быстрые действия, уведомления и статус-капсула
- Переключатели, чекбоксы, кнопки, поля ввода, списки, цвета, слайдеры и горячие клавиши
- Темы, внешний вид, скругления, прозрачность, размер текста и масштаб
- 9 языков: English, 简体中文, 繁體中文, 日本語, 한국어, Français, Deutsch, Español, Русский
- Настройки для каждой игры, несколько профилей и произвольный JSON
- Графические иконки, RichText, локальный или сетевой загрузчик

## Быстрый старт

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## Лицензия

Сохраняйте исходные кредиты и информацию о лицензии.

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
