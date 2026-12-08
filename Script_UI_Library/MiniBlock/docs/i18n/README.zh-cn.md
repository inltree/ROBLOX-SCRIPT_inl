# MiniBlock

模块化 Roblox Luau 浮窗 UI 库，当前版本 **12.3.18.1**。

[English](../../README.md) · [简体中文](README.zh-cn.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md)

版本号规则：`累计.当日.小版本累计.修订`。例如 `12.3.18.0` 表示历史第 12 次更新、当天第 3 次、小版本累计第 17 次、修订 2。

- 菜单、子菜单、长按详情窗、快捷收藏、通知、独立下拉/取色子窗口和顶部状态栏
- 开关、复选框、按钮、输入框、下拉、颜色、滑块、文本、分隔线、按键绑定控件
- 独立的窗口/按钮圆角、字号、间距、缩放、透明度、描边和主题颜色
- 顶部胶囊按基础/玩家/地图/系统分类，可显示时间、运行、错误、玩家、编号、会员、地图名称、地图与工作编号、人数、加入退出、好友、延迟、生命、坐标、帧率与内存
- WindUI 同款图标：`lucide:` / `geist:` / `craft:` 名称映射到 Footagesus/Icons 资源，常用图标离线可用，已移除内置表情字形
- 默认优先 CoreGui，失败自动回退 PlayerGui；加载后打印一条精简控制台报告
- 可视化取色窗口、可拖动下拉子窗口，以及所有操作行的长按快捷收藏
- 轻量 Markdown：`**粗体**`、`*斜体*`、`~~删除线~~`、`__下划线__`、`[color=#RRGGBB]...[/color]` 与标题
- 中文 / English 界面、错误诊断、设置持久化
- 网络加载 + 可选本地安装：`MiniBlock/MiniBlock.lua`、`MiniBlock/modules/`（只用相对路径）

## 快速开始

网络加载（需要 `loadstring` + `game:HttpGet`）：

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock 加载失败")
```

本地安装（执行器相对路径）：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Install.luau"))()
-- 生成 MiniBlock/MiniBlock.lua 与 MiniBlock/modules/*.lua
```

之后本地加载：

```lua
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
```

只有 9 个模块全部存在时才使用本地版本；本地不完整会整体走网络，不会混用新旧模块。

完整Demo：

## 元数据与公告

`meta.json` 专门保存显示版本、更新公告和加载弹窗内容。本地安装读取 `MiniBlock/meta.json`，网络加载读取根目录的 `meta.json`。

```lua
getgenv().MiniBlockMetaUrl = "https://example.com/my-miniblock-meta.json"
```

在加载前设置 `MiniBlockMetaUrl` 即可替换成自己的 JSON，不用修改库代码。`meta.loading.show = false` 可关闭自动弹窗；`MiniBlock:ShowMetaNotice()` 可手动显示。

如果 `meta.json` 无法读取，`MiniBlock.Version` 保持 `nil`，加载报告显示 `unknown`，不再使用硬编码版本兜底。



```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

一次执行语法检查、版本一致性检查和完整回归测试。

## 最小示例

```lua
local menu = MiniBlock:Menu("示例", {
    {
        Name = "启用",
        Type = "toggle",
        Default = false,
        Icon = "lucide:zap",
        Callback = function(value)
            print("toggle", value)
        end,
    },
    {
        Name = "执行",
        Type = "button",
        Icon = "lucide:play",
        Callback = function()
            MiniBlock:Notify("提示", "已执行", true, { Icon = "lucide:check" })
        end,
    },
})

menu:Set("启用", true)
```

## 图标

图标与 WindUI 使用同一套 [Footagesus/Icons](https://github.com/Footagesus/Icons) 资源，内置表情/Unicode 图标已删除，只保留显式注册的自定义字形：

```lua
-- lucide / geist / craft 名称，映射到 rbxassetid 图片
local option = { Name = "主页", Type = "button", Icon = "lucide:home" }

-- 常用图标内置资源 ID，离线也能立即显示；其他名称会按需加载图标包
local settings = { Name = "设置", Type = "button", Icon = "lucide:settings" }

-- 只有显式注册的自定义字形仍可用
MiniBlock:RegisterIcon("brand", "▰")
local tag = { Name = "品牌", Type = "button", Icon = "brand" }
```

菜单标题和通知也支持 `Icon`：

```lua
local menu = MiniBlock:Menu("工具", {
    { Name = "设置", Type = "button", Icon = "lucide:settings" },
}, { TitleKey = "settings", Icon = "lucide:wrench" })

MiniBlock:Notify("完成", "操作成功", true, { Icon = "lucide:check" })
```

内置名称见[中文开发文档](docs/DEVELOPMENT_ZH-CN.md#图标)或 [English development guide](docs/DEVELOPMENT.md#icons)。

## 定制

```lua
MiniBlock:SetBrand({ Name = "塔 UI", CapsuleFormat = "{brand} · {state}" }, false)
MiniBlock:SetMessage("hide", "Hide panel", "隐藏面板")
MiniBlock:RegisterTheme("Mine", { accent = "#78DCB4", bg = "#121A1E" })
MiniBlock:LoadTheme("FriendTheme", "https://example.com/theme.lua")
MiniBlock:SetTheme("FriendTheme", false)
```

更多可改项见开发文档的“定制与品牌”。

## 结构

```text
MiniBlock/
├── Demo.lua
├── Install.luau           local downloader
├── loader/MiniBlock.lua  入口与模块加载器
├── modules/
├── docs/
├── changelog/
├── README.md             英文（默认）
└── README.zh-cn.md       简体中文
```

## 文档

- 中文：[开发文档](../DEVELOPMENT_ZH-CN.md)
- English: [Development](../DEVELOPMENT.md)
- 中文：[更新日志](changelog/CHANGELOG_ZH-CN.md)
- English: [README](README.md) · [Changelog](../../changelog/CHANGELOG.md)

GitHub 部署路径：`Script_UI_Library/MiniBlock/`。loader 先检查执行器相对目录 `MiniBlock/modules/`、`modules/`；只有 9 个模块全部存在才用本地，否则整体走网络。不使用任何设备绝对路径。
