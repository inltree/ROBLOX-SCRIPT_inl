# MiniBlock

Roblox Luau용 모듈식 플로팅 UI 라이브러리입니다. 현재 버전 **12.3.18.0**.

[English](README.md) · [简体中文](README_ZH-CN.md) · [繁體中文](README_ZH-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

## 기능

- 플로팅 메뉴, 하위 창, 상세 패널, 단축키, 알림, 상태 캡슐
- 토글, 체크박스, 버튼, 입력, 드롭다운, 색상, 슬라이더, 키 바인딩
- 테마, 모양, 모서리, 투명도, 글자 크기, 배율
- 9개 언어: English, 简体中文, 繁體中文, 日本語, 한국어, Français, Deutsch, Español, Русский
- 게임별 설정 파일, 다중 프로필, 임의 JSON 읽기/쓰기
- 이미지 아이콘, RichText, 로컬/네트워크 로더

## 빠른 시작

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
MiniBlock:UseConfig("MyGame_" .. game.PlaceId, { Load = true, Save = true })
```

## 라이선스

원저작자 표시와 라이선스 정보를 유지하세요.

- [Development](docs/DEVELOPMENT.md)
- [Changelog](changelog/CHANGELOG.md)
- [简体中文](README_ZH-CN.md)
