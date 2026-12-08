# MiniBlock

Biblioteca modular de interfaz flotante para Roblox Luau. Versión actual: **12.3.18.0**.

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## Características

- Menús flotantes, subventanas, paneles de detalle, atajos, notificaciones y cápsula de estado
- Interruptores, casillas, botones, entradas, desplegables, colores, controles y atajos de teclado
- Temas, apariencia, bordes, transparencia, tamaño de texto y escala
- 9 idiomas: English, 简体中文, 繁體中文, 日本語, 한국어, Français, Deutsch, Español, Русский
- Configuración por juego, perfiles múltiples y lectura/escritura JSON libre
- Iconos de imagen, RichText, cargador local o de red

## Inicio rápido

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## Licencia

Conserva los créditos y la información de licencia originales.

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
