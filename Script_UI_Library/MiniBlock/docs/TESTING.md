# MiniBlock 12.3.12.2 Testing Checklist

## Load report

- [ ] A successful load prints one compact `[MiniBlock] ...` line with version, entry (local/web), module count, local/web counts, base path and elapsed time.
- [ ] `MiniBlock.LoadStats.Modules == 8`, `Total == 8`, and `Entry` matches local/web.
- [ ] Breaking a module on purpose makes the bootstrap error appear in the clipboard automatically.
- [ ] Separators use ` · ` consistently, with no stray double spaces or indentation.

## Launch

Run `MiniBlock/Demo.lua` from the project root. The demo replaces a running older version automatically by comparing `VERSION`.

```lua
local environment = type(getgenv) == "function" and getgenv() or _G
if environment.MiniBlock then
    environment.MiniBlock:Destroy()
end
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

Web demo:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

The demo has three top-level menus: Showcase, Settings and Utilities. Only Showcase opens on startup. Behavior, Colors, Status bar, Notifications and Diagnostics are created lazily.

## Controls

- [ ] Toggle: row or thumb changes state; callback fires once.
- [ ] Hold a toggle for about 0.5 s: a shortcut is created without toggling.
- [ ] Checkbox: mark and callback stay in sync with programmatic `Set`.
- [ ] Dropdown: expands, commits only on a specific option, and collapses again.
- [ ] Color: expands swatches and returns a Color3.
- [ ] Input: Enter submits; switching theme/language does not replace a focused draft.
- [ ] Button and submenu: callback runs; submenu drags, folds and scrolls.
- [ ] The first submenu-row click creates and expands the child; the second hides it; the third shows it again.
- [ ] Collapsing the parent hides an open submenu and closes its list/details; clicking the row after re-expanding restores it.
- [ ] Checkbox tick clips open from the left (Tora-style), not a text glyph.
- [ ] Detail sliders: live, stepped and release-only modes fire as expected.

## Icons

- [ ] Showcase / Settings / Utilities titles show icons.
- [ ] Control icons do not overlap state text or buttons.
- [ ] Notification title shows the `lucide:bell` icon.
- [ ] `RegisterIcon("brand", "▰")` works with `Icon = "brand"`.
- [ ] Unknown icon names do not produce broken glyphs.

## Layout and appearance

- [ ] Settings → Layout adjusts scale, radii, sizes, row height, spacing and text size; changes apply on release.
- [ ] Settings → Surface adjusts opacity, outline and marquee speed.
- [ ] Settings → Shortcut layout adjusts columns, width and max height.
- [ ] Menus, details, notifications and the status capsule refresh after appearance changes.
- [ ] Narrow screens keep windows on screen and move detail buttons to a new row.
- [ ] On first launch Showcase, Settings and Utilities do not overlap; saved positions still win.

## Theme and behavior

- [ ] Settings → Theme switches built-in themes; Mint and custom themes work.
- [ ] Settings → Colors changes one color without resetting the others; saving persists them.
- [ ] Settings → Behavior toggles status panel, notifications, outline, reduced motion, press feedback and auto-copy.
- [ ] Disabling press feedback stops the flash.
- [ ] Switching Chinese/English refreshes menu titles, submenu titles and control labels.

## Status capsule

- [ ] The button and status text share one rounded background, with no text outside the capsule.
- [ ] The capsule starts centered; holding the button or status area drags it, a tap does not move it, and the position persists.
- [ ] Local time, runtime and error count update every second.
- [ ] Console errors increase the count; the capsule settings submenu can clear it.
- [ ] Clicking the status area opens the settings submenu with language, theme, save/reload/reset, four category submenus, copy player info, reset position and close.
- [ ] Player, ping, health, position and account-age toggles update the capsule; copying player info reaches the clipboard.
- [ ] Settings → Status bar toggles Job ID, Place ID and players, and accepts template/custom text.
- [ ] A template such as `{time} · E{errors} · {job}` overrides field switches; clearing it restores fields.
- [ ] With all fields off a small entry remains; reset position still centers the capsule.

## Shortcuts, notifications and lifecycle

- [ ] Showcase pins survive into the shared shortcut panel; Utilities → Pin examples creates a shortcut.
- [ ] Shortcut buttons stay in sync with their toggles; holding one only removes it.
- [ ] Shortcuts from two menus share one panel and scroll on small screens.
- [ ] After filling more than one screen, a new pin scrolls into view; the total is unlimited.
- [ ] Only toggles can be pinned; each toggle produces at most one shortcut.
- [ ] Utilities → Notifications: four corners, keyed update, capacity and long text work.
- [ ] Utilities → Diagnostics: generate, read and copy errors work.
- [ ] Temporary windows destroy cleanly; hide-for-two-seconds restores; destroy leaves no UI.

## Config profiles

- [ ] `UseConfig("Name", { Fresh = true })` then saving creates `MiniBlock/config/Name.json`.
- [ ] Switching to another profile does not overwrite appearance/menu positions; switching back restores each profile.
- [ ] Invalid names (with `..` or special characters) are rejected.
- [ ] The same profile name in two maps/sessions reads its own file.

## Customization and branding

- [ ] `SetBrand` changes the brand, capsule format and settings title immediately and persists.
- [ ] `SetMessage` overrides hide/restore or status labels immediately in the capsule and settings menu.
- [ ] `RegisterTheme`/`LoadTheme` external themes apply via `SetTheme` and persist.
- [ ] Menu titles, control NameKeys, icons, status templates and Config appearance fields can be changed at runtime.
- [ ] Two menus with different `Id`s and the same display title coexist; `GetMenu`/`ListMenus` find both and `DestroyMenu` removes only the target.
- [ ] Notifications support center, top-center, bottom-center and custom X/Y; multiple centered notices do not overlap.
- [ ] Dropdown opens a detached child window; the same row closes it, selecting an option commits and closes, and the header drags the window.
- [ ] Toggle, checkbox, button, submenu, dropdown, color and keybind rows pin on hold; dragging a row/window does not pin.
- [ ] A vertical swipe over a slider scrolls the menu without changing the slider; horizontal drag changes it once.
- [ ] Color controls open a visual picker with preview, HEX, RGB and presets.
- [ ] Label/divider render without interaction; keybind captures a keyboard key and calls back.
- [ ] `Confirm` shows an overlay and invokes exactly one of confirm/cancel; the other buttons are blocked.
- [ ] Advanced Dialog closes from its buttons and top-right X; the body scrollbar works with long content; changing corner radius updates the dialog border; the title icon is vertically centered with the title.
- [ ] Dropdown/checkbox checks and menu icons render as image assets; no emoji glyphs appear.

## Multiple scripts and UI parent

- [ ] The UI appears in CoreGui by default; if the executor rejects it, it falls back to PlayerGui without errors.
- [ ] Setting `GuiParent = "player"` places the next load in PlayerGui.
- [ ] Script A and script B share one instance; menus with different titles both appear.
- [ ] The same menu title replaces the earlier window; `Destroy` from either script clears the whole UI (expected for a singleton).

## GitHub deployment

- [ ] `loadstring(game:HttpGet(".../MiniBlock/loader/MiniBlock.luau"))()` initializes the UI.
- [ ] The loader and all eight modules come from raw.githubusercontent.com, never local files.
- [ ] With a complete local install, loading succeeds with network disabled; without a complete local set, it reports `MiniBlock-E1002`.
- [ ] The web demo URL opens the complete demo.
- [ ] Web loading is not affected by changing a local `Delta/Workspace/MiniBlock` folder.

## Automated checks

```sh
lua tests/regression.lua
```

Run from the development copy; the deployed web folder does not include tests. The harness uses a lightweight Roblox API model and cannot replace in-game touch, font fallback or file-permission testing.
