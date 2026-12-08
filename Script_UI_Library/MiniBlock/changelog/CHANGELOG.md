# Changelog

Notable changes to MiniBlock. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow semantic versioning.

## [Unreleased]

## [12.3.18.2] - 2026-12-08

### Fixed

- Restore status-bar helpers (`clockText`, `uptimeText`, `dataModelValue`, `playerCount`) inside the capsule module; `statusValues` called them as globals and aborted initialization with MiniBlock-E1007.

## [12.3.18.1] - 2026-12-08

### Fixed

- Restore player join/leave counters after the capsule module split: `Init` called an undefined `bindPlayerCounters`, aborting initialization with MiniBlock-E1007 and leaving the UI uncreated.

## [12.3.18.0] - 2026-12-08

### Added

- Checkboxes on single- and multi-select dropdown rows so selected values are obvious.

### Fixed

- Dropdown, color and submenu windows now use the tap point plus creator row to preview their final size, opening below/above/beside without covering the original button or shortcut panel.
- Child windows finish layout before positioning; oversized content scrolls instead of being clamped only while dragging.
- The color picker reserves separate space for the preview, RGB sliders and color list, removing overlap.
- Theme/appearance refreshes now update open submenus, dropdowns and color pickers, not only the parent menu.
- The capsule panel opens on long press, positions adaptively from the tap, and groups content into Appearance, Status fields and Actions.

- Default settings now use `MiniBlock/config/<game>_<PlaceId>.json` per game; added `SaveProfile`, `LoadProfile`, `SaveJSON` and `LoadJSON`.

- Moved the capsule bar, visibility switch and long-press settings panel into `capsule.lua`; `menu.lua` now keeps only menu/window logic. Language options show 🇬🇧 / 🇨🇳 flags.

- Dropdown/color row arrows now use ASCII, removing the missing-glyph square next to Theme/Language; language options show 🇬🇧 / 🇨🇳 and zh-cn text is Simplified Chinese.
- With `LanguageAuto=true`, the client LocalizationService/Player locale always selects en or zh-cn instead of being blocked by a saved language.
- MiniBlock source header comments are English; bilingual en / zh-cn strings remain in messages.

- Dropdown/color rows now load `lucide:chevron-down` / `chevron-up` image resources; ASCII `^`/`v` is only the offline fallback.

- UI and README expanded to nine languages: English, Simplified/Traditional Chinese, Japanese, Korean, French, German, Spanish and Russian, with localized README files.


## [12.3.17.2] - 2026-12-07

### Fixed

- Dropdown/color windows and submenus now compute placement from the current tap point and creator row: they open below/above the row (or beside it) instead of reusing the old position and covering the button.
- Reopening a hidden submenu repositions it at the new click point; row-created dropdowns pass the latest pointer to `SetOpen`.


## [12.3.17.2] - 2026-12-07

### Added

- Capsule info expanded from the Nameless Admin snapshot layout: username, team, map creator/genre/version, game ID, server uptime, platform, executor, device, input method, resolution, quality and locale; grouped into Player / Map & server / System.
- Custom capsule label and value colors via `SetCapsuleTextColor`, `SetCapsuleValueColor`, `SetCapsuleColors` and two color controls in the capsule menu.

### Fixed

- Missing translation keys (`copy`, `load_settings`, `reset_settings`, `defaults_preview`, `settings_loaded`) and camel-case status labels (`UserId`, `MapName`, `MaxPlayers`, `PlaceVersion`, `GameId`, `ServerTime`) now resolve correctly.


## [12.3.17.2] - 2026-12-07

### Added

- Capsule settings now include **Open console**, backed by `MiniBlock:OpenConsole()` (F9 via VirtualInputManager).
- Automatic UI language: `LanguageAuto` checks `LocalizationService.SystemLocaleId`, `RobloxLocaleId` and `Player.LocaleId`; `zh*` selects `zh-cn`. `SetLanguage("auto")` and `DetectLanguage()` are public.


## [12.3.17.2] - 2026-12-07

### Fixed

- `shortcutClick` referenced `hasDetailsOption` before its local definition, so button shortcuts raised `MiniBlock-E2002` with "attempt to call a nil value". The helper now precedes all callers, with a regression test for pinned button shortcuts.


## [12.3.17.2] - 2026-12-07

### Fixed

- Full audit pass: menu relayout no longer repositions floating dropdown/color pickers; friends lookup now really caches with a 10s window instead of leaking globals.
- Icon pack failures retry instead of caching permanently; `RichText=false` now escapes HTML instead of leaking raw tags; `ReportError` always releases its reentrancy lock; keyed notifications refresh their icon.
- Zero coordinates accepted everywhere; shortcut panel clamps restored positions; capsule button fits at creation; dialog messages wrap with measured height; copy button no longer covers the code scrollbar; `_OpenDetail` is guarded; confirm reports when the accept button is missing.
- WindUI-derived behaviors: multi-selection captions join up to two titles, option tables (`{ Title, Value }`) compare by title, and `AllowNone = false` cannot be bypassed via `Set({})`.

### Changed

- Status field lists collapsed into one `STATUS_FIELDS` source; dead code removed (gradientStrip, blend, choiceIndex, shortcutSimple, duplicate pickerHeight); `menu:Set` returns the control result; Dynamic option functions receive the control.


## [12.3.17.2] - 2026-12-07

### Added

- Dynamic dropdown options: `Menu:SetOptions(name, options)` refreshes a closed or open picker in place, `Menu:RefreshOptions(name)` re-runs an `Options = function()` source, and `Options` may be a function re-read on every open. Invalid selections fall back or are filtered.


## [12.3.17.2] - 2026-12-07

### Added

- Dropdown `Multi = true` support with a table value from `Get()`, table `Default`, per-option toggling and a selected-count caption; the Demo includes a multi-select example.

### Changed

- Choosing a dropdown option or a color swatch no longer closes its child window. Only clicking the creator row toggles it; parent collapse also keeps child windows open, while hiding/destroying the parent still closes them.
- Added `MiniBlock:EnableAllStatusFields` / `DisableAllStatusFields` and a Demo "Enable all fields" button.
- Added `scripts/check.sh` for syntax, version and regression automation.


## [12.3.17.2] - 2026-12-07

### Fixed

- Removed the `Activated` binding from the dialog close ImageLabel; it caused `MiniBlock-E2002` when opening Confirm/Dialog. The close TextButton remains the hit target.
- `Utilities.press` now ignores non-button objects instead of throwing on `Activated`.
- Collapsing a parent menu no longer hides or closes its submenu, dropdown and child windows; hiding/destroying the parent still closes them.


## [12.3.17.2] - 2026-12-07

### Added

- Capsule status categories opened as child submenus at the tap point: Basic fields, Player fields, Map & server and System fields.
- Player/session fields inspired by `Script_Tools/Player_Info.luau`: map name, User ID, membership, maximum players, joined/left totals, server contacts, FPS and memory. Join/leave counters start from the current player count.

### Changed

- Status fields still follow activation order across all four categories; adding a field from a category appends it to the capsule.
- New Chinese labels use four-character wording (`基础显示`, `玩家信息`, `地图服务`, `系统信息`, `同服好友`).


## [12.3.17.2] - 2026-12-07

### Fixed

- Code blocks copy only from the small copy icon; clicking the dialog or code body no longer copies automatically.
- Code blocks got an internal vertical scrollbar and inputs/code blocks have spacing; dialog close/buttons sit above the body layer and stale overlays are removed on open.
- Capsule status fields now follow activation order instead of a fixed sequence.


## [12.3.17.2] - 2026-12-07

### Added

- Optional executor-relative local install: `Install.luau` writes `MiniBlock/MiniBlock.lua` and `MiniBlock/modules/*.lua`; no absolute paths.

### Fixed

- Dropdown rows now receive positions and sizes after refresh, so options no longer stack at y=0, overlap or clip.
- Dialog has a close button, a vertically aligned title icon, a visible scrollbar and a refresh path for custom corner/border settings.
- Temporary Demo windows open at the tap position with an edge-aware offset.

### Changed

- The loader uses a complete local module set when available, otherwise the complete network set; partial local folders are ignored.
- Deprecated local/cache flags remain removed; only the relative local directory is supported.


## [12.3.10.1] - 2026-12-07

### Fixed

- Image icons no longer overlap row text, menu titles, input captions or dropdown headers; icon offsets now cancel the shared `UIPadding`.
- Dropdown/color child windows spawn at the tap point and flip left/right or above/below when near a screen edge, then clamp into the viewport.
- Parent menu visibility changes close attached pickers; external picker destruction cleans its scope.
- Removed built-in emoji/Unicode icons; dropdown checks and checkbox ticks now use the check asset.
- Added `MiniBlock:Confirm` and `MiniBlock:Dialog`: blocking overlay, danger styling, inputs, copyable code blocks, icon buttons, callbacks and handle methods.
- Demo reorganized into Basics → Choices → Advanced; Settings split into Appearance/Behavior; Utilities split into Shortcuts, Interaction, Notifications and Danger. It previews label/divider/keybind, Confirm/custom Dialog, all notification positions and an additional panel with `Id`/`DestroyMenu`.
- Lightweight Markdown in menu titles, option labels, notifications, dialogs and capsule status: bold, italic, strike, underline, code, custom/named colors and headings. Public `RichText`/`ColorText` helpers are available.

### Changed

- 


## [12.3.9.3] - 2026-12-07

### Fixed

- Dropdown windows no longer read the nonexistent `Frame.VisibleChanged` member; they use `GetPropertyChangedSignal("Visible")`, fixing `MiniBlock-E2002` when opening a dropdown.


## [12.3.9.2] - 2026-12-07

### Added

- Menu registry IDs and custom display titles: `Menu(..., { Id = "...", Title = "..." })`, plus `GetMenu`, `DestroyMenu` and `ListMenus`.
- Notification positions `center`, `top-center`, `bottom-center` and `custom` with `X` / `Y` offsets.
- Detached draggable dropdown windows; the dropdown row toggles the window and selecting an option closes it.
- Visual color picker with live preview, HEX input, RGB sliders and preset swatches.
- `label`, `divider` and `keybind` option types.
- Holds on toggle, checkbox, button, submenu, dropdown, color and keybind rows add shortcuts; dragging never pins.

### Changed

- Breaking: the root `MiniBlock.lua` compatibility shim is removed; load `loader/MiniBlock.lua` directly.
- Sliders lock to the horizontal axis: vertical scrolling no longer changes values.
- Load report now includes entry, module base, cache directory and per-module sources in `LoadStats`.
- Docs now default to English in `README.md`; Chinese docs use `README_ZH-CN.md`, `DEVELOPMENT_ZH-CN.md`, `TESTING_ZH-CN.md` and `CHANGELOG_ZH-CN.md`.
- The language code is canonical lowercase `zh-cn`; legacy `zh` is normalized/migrated. Chinese UI labels were shortened toward four-character wording.

## [20261207-11.2.1] - 2026-12-07

### Added

- `SetBrand` to change the brand name, capsule format (`{brand}` / `{state}`) and capsule settings title at runtime, with persistence.
- `SetMessage` to override any UI string in English/Chinese and refresh bound controls immediately.
- `LoadTheme` to load an external theme table from a URL, alongside `RegisterTheme`.

### Changed

- The capsule label is no longer hard-coded to `MiniBlock`; the default remains `MiniBlock · hide/restore`.
- Added a customization checklist explaining which values are dynamic and which are internal.

## [20261207-11.1.1] - 2026-12-07

### Changed

- Structure cleanup: the demo Settings menu now only contains appearance items (presets, Layout, Surface, shortcut layout, Behavior, Colors); language, theme, config and status live in the capsule settings submenu.
- Removed the dead color table, no-op `setStatus` and stale references left by the old TowerX floating UI.
- Removed unused files and old cache entries while keeping the compatibility entry and backups.

## [20261206-10.5.9] - 2026-12-06

### Changed

- Icons now use the same Footagesus/Icons assets as WindUI: `lucide:`/`geist:`/`craft:` names resolve to `rbxassetid` images instead of text glyphs.
- Common icons are bundled by asset ID and work offline; other names lazily load and cache a pack, with glyph fallback when unavailable.
- Menu titles, rows, toggles, shortcut buttons and notifications render image icons tinted by the theme text color.

### Added

- `ResolveIcon`, `CreateIcon` and `IconPrefix` APIs.

## [20261206-10.5.8] - 2026-12-06

### Added

- Capsule status fields for player, ping, health, position and account age.
- A “Copy player info” action that copies player, account, network, health, position and server data.

### Changed

- Clicking the capsule status now opens a full settings submenu: language, theme, save/reload/reset config, every status field, copy player info, reset position, clear errors and close.
- Settings are built with the normal MiniBlock menu, so scrolling, language switching and theme refresh work consistently.

## [20261206-10.5.7] - 2026-12-06

### Changed

- The top capsule is draggable again: hold the button or status area, with an 8 px dead zone so a tap still toggles or opens settings.
- Drag position persists in `ToggleOffsetX/Y`; periodic refresh pauses while dragging so the capsule no longer snaps back.
- “Reset default position” still restores the top center.

## [20261206-10.5.6] - 2026-12-06

### Added

- `MiniBlock:UseConfig(name, options)` for per-script or per-map settings, stored at `MiniBlock/config/<name>.json`; supports `Fresh`, `Load` and `Save`.

### Changed

- Documentation now explains that `MiniBlock/settings.json` is shared on a device and how profile switching behaves under the singleton.

## [20261206-10.5.5] - 2026-12-06

### Fixed

- Shortcut count was never capped, but a new pin below the visible area looked like it was not added; the panel now scrolls to the newest shortcut.

### Changed

- Docs clarify that only toggles can be pinned, each toggle has at most one shortcut, the total is unlimited, and the panel scrolls within `ShortcutMaxHeight`.

## [20261206-10.5.4] - 2026-12-06

### Added

- One compact console line after a successful load: version, source (local/web/mixed), module count, source/cache counts and elapsed time.
- `MiniBlock.LoadStats` exposes the same numbers to scripts.

### Changed

- Unified text separators to ` · ` for status, dropdown values, shortcut counts and settings rows; icons use one space and arrows use ` ▾` / ` ▴`.
- The console report stays on one line without indentation; runtime and bootstrap errors still copy to the clipboard automatically (runtime follows the auto-copy setting, enabled by default).

## [20261206-10.5.3] - 2026-12-06

### Fixed

- A submenu row now truly toggles its child window: the first click creates and expands it, the next click hides it, and the following click shows it again.
- Collapsing the parent still hides every child window; clicking the submenu row restores it instead of getting stuck in the old state.

## [20261206-10.5.2] - 2026-12-06

### Fixed

- Collapsing a parent menu now hides its submenus and closes their open lists/details; re-expanding the parent no longer reveals stale children.
- Checkboxes now use a Tora-style image tick that clips open from the left instead of a text glyph.

### Changed

- Initial menu placement is computed from the viewport and existing windows, preferring non-overlapping grid slots. The demo expands Showcase before creating the other menus so startup windows are not covered.
- CoreGui is preferred by default, with an automatic PlayerGui fallback when ScreenGui creation is rejected. Added the `GuiParent` setting and `SetGuiParent`; init also cleans stale windows in both parents.
- Documentation covers singleton use across scripts, CoreGui/PlayerGui and adaptive placement.

## [20261206-10.5.1] - 2026-12-06

### Added

- Date-based versioning `YYYYMMDD-total.today.minor`, for example `20261206-10.5.1`.
- Bilingual documentation: README, developer guide, testing checklist and changelog in Chinese and English.

### Changed

- Reorganized folders: `loader/` for the loader, `modules/` for modules, `docs/` for guides, `changelog/` for release notes and `tests/` for regression tests.
- The root `MiniBlock.lua` remains a compatibility entry so old local paths and web URLs keep working; the real loader moved to `loader/MiniBlock.lua`.
- The demo stays at the root and now resolves `loader/MiniBlock.lua` locally or `loader/MiniBlock.luau` on the web.
- Cache directory moved to `MiniBlock/cache/20261206-10.5.1/`.

### Fixed

- Documentation links now point at the reorganized folders.

## [20261206-5] - 2026-12-06

### Added

- Date-based versioning `YYYYMMDD-N`, where N is the nth update that day and resets on a new date.
- Bilingual documentation: README, developer guide, testing checklist and changelog in Chinese and English.

### Changed

- Reorganized folders: `loader/` for the loader, `modules/` for modules, `docs/` for guides, `changelog/` for release notes and `tests/` for regression tests.
- The root `MiniBlock.lua` remains a compatibility entry so old local paths and web URLs keep working; the real loader moved to `loader/MiniBlock.lua`.
- The demo stays at the root and now resolves `loader/MiniBlock.lua` locally or `loader/MiniBlock.luau` on the web.
- Cache directory moved to `MiniBlock/cache/20261206-5/`.

### Fixed

- Documentation links now point at the reorganized folders.

## [3.10.2] - 2026-12-06

### Added

- Text icon system: `Icon` on menu titles, options and notifications; accepts `lucide:`/`geist:`/`craft:` prefixes and bare names.
- `RegisterIcon`, `GetIcon` and `IconText` APIs with built-in glyph names; no image assets or network icon requests.
- Demo examples for built-in and custom icons.
- GitHub raw deployment: entry, loader and eight modules load from raw URLs with a versioned cache fallback.

### Changed

- Demo reduced from seven top-level menus to three: Showcase, Settings and Utilities. Colors, Status bar, Behavior, Notifications and Diagnostics live in lazily created submenus.
- Submenu headers inherit `NameKey` and refresh with language changes.
- Rewrote README and developer documentation; added English and Chinese editions.
- Consolidated versioned changelog files into one changelog per language.
- Version and cache directory moved to 3.10.2.

### Fixed

- Input captions keep their icon after a language refresh.
- Menu titles keep their icon after a language refresh.

## [3.10.1] - 2026-12-06

### Added

- Top status capsule: local time, runtime, console error count, Job ID, Place ID, player count, template and custom text.
- Status settings panel: field switches, reset position and clear error count.

### Changed

- The top toggle is now one capsule: button and status share a single background and outline.
- Capsule is fixed at the top center and no longer draggable; old drag offsets reset once.
- Local time uses `DateTime:ToLocalTime()`; dragging and click thresholds are aligned at 8 px.
- Status panel stays in sync with the Status bar menu switches.
- `SettingsVersion` bumped to 5; older settings load directly.
- Demo replaces a running older instance automatically.

### Fixed

- Press feedback no longer flashes when disabled.
- Mouse gesture edge cases could block later clicks.
- Control characters in custom status text could break the single-line capsule.

## [3.10.0] - 2026-12-06

### Added

- Top toggle information: local time, runtime, errors, Job ID, Place ID and players.
- Template tokens: `{time}`, `{uptime}`, `{errors}`, `{job}`, `{place}`, `{players}`, `{version}`, `{extra}`.

### Fixed

- Clicks were dropped on executors that emit `GuiButton.Activated` before the global `InputEnded`; both orders now click exactly once, with a release fallback.
- Long press, drag, scroll movement, cancellation, focus loss and multi-touch are isolated.
- Transparent buttons show press feedback via background and outline.

### Changed

- Added the top status menu and complete control gallery to the Demo.

## [3.9.0] - 2026-12-06

### Added

- Real capsule switches, checkboxes, expanded dropdown and color lists.
- `CommitOnRelease` and `Step` slider options with circular handles.
- Window/control radius, text size, spacing, opacity, outline and nine theme colors.
- Input captions, draft protection and cross-menu shortcut pins.

### Fixed

- Resource leaks after external menu/control/picker destruction.
- Multi-touch gesture isolation.

### Changed

- Source uses the MiniBlock prefix, `MiniBlock-E` error codes and StyLua formatting.
