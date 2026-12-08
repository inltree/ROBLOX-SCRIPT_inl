# MiniBlock 开发文档

版本：12.3.18.0

版本号规则：`累计.当日.小版本累计.修订`。例如 `12.3.18.0` 表示历史第 12 次更新、当天第 3 次、小版本累计第 17 次、修订 2。

MiniBlock 是面向 Roblox Luau 执行器的模块化浮窗 UI 库。图标使用 WindUI 同款的 Footagesus/Icons 资源；常用图标内置资源 ID，已移除内置表情字形。3.10 版修复了部分执行器上按钮“点了没反应”的事件顺序问题；3.10.1 把顶部开关改成固定居中的单一胶囊；12.3.18.0 加入可定制弹窗、纯图片图标、独立下拉/取色窗口和布局修复。

## 特性

- 菜单、可拖动的子菜单、长按详情窗和统一快捷面板
- 开关、复选框、按钮、输入框、下拉、颜色、滑块、标签、分隔线、按键绑定控件
- 外观可调：整体缩放、窗口/按钮圆角、尺寸、字号、间距、内边距、透明度、描边、文字滚动速度
- 九项主题颜色编辑与自定义主题
- 顶部状态栏：本地时间、运行时间、控制台报错数、工作编号、地图编号、玩家数、模板与自定义文字
- WindUI 同款图标：`lucide:`/`geist:`/`craft:` 名称、常用图标内置、按需加载图标包、无内置表情字形
- 中文 / English 界面、错误诊断、设置持久化、独立通知
- GitHub raw 网络加载 + 可选执行器相对路径本地安装（`MiniBlock/`），不使用绝对路径或缓存

## 快速开始

网络加载（需要 `loadstring` + `game:HttpGet`）：

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock 加载失败")
```

可选本地安装（只用执行器相对路径）：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Install.luau"))()
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
```

`Install.luau` 会写入 `MiniBlock/MiniBlock.lua` 和 `MiniBlock/modules/*.lua`。loader 只检查 `MiniBlock/modules/` 和 `modules/`；9 个模块全部存在才使用本地，否则整体走网络，不使用绝对设备路径。

Demo：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

Demo 优先使用同一相对路径的本地入口，缺失时回退网络，并自动替换旧版本实例。

## 目录与模块

```text
MiniBlock/
├── Demo.lua
├── Install.luau           本地下载器（相对路径）
├── loader/MiniBlock.lua  入口与模块加载器
├── modules/
│   ├── messages.lua      文案、错误目录、语言
│   ├── theme.lua         主题、外观配置、持久化
│   ├── util.lua          工具、手势、图标、生命周期
│   ├── text.lua          文字滚动
│   ├── status.lua        功能状态面板
│   ├── notify.lua        通知
│   ├── detail.lua        详情窗与滑块
│   └── menu.lua          菜单、控件、快捷面板、顶部胶囊
├── docs/
│   ├── DEVELOPMENT.md
│   ├── DEVELOPMENT_ZH-CN.md
│   ├── TESTING.md
│   └── TESTING_ZH-CN.md
├── changelog/
│   ├── CHANGELOG.md
│   └── CHANGELOG_ZH-CN.md
├── tests/regression.lua
├── README.md             英文（默认）
└── README_ZH-CN.md       简体中文
```

`loader/MiniBlock.lua` 是唯一入口。执行器需要 `loadstring`；网络模式需要 `game:HttpGet`，本地安装/设置需要 `readfile`、`writefile`。

## 加载报告

加载成功后控制台只打印一行：

```text
[MiniBlock] 12.3.18.0 | entry web | modules 9/9 | local 0 | web 9 | base Script_UI_Library/MiniBlock/modules/ | 32 ms
```

依次是版本、入口、已加载/总模块、本地/网络数量、模块基址和耗时。`MiniBlock.LoadStats` 提供 `Entry`、`Base`、`Local`、`Web`、`ModuleSources[name] = { path, kind }` 和 `ElapsedMs`：

```lua
print(MiniBlock.LoadStats.Entry, MiniBlock.LoadStats.Base)
print(MiniBlock.LoadStats.ModuleSources.menu.path)
print(MiniBlock.LoadStats.ModuleSources.menu.kind) -- local / web
```

## 菜单

```lua
local menu = MiniBlock:Menu("玩家", {
    {
        Name = "启用示例",
        Type = "toggle",
        Default = false,
        Icon = "lucide:zap",
        Callback = function(enabled)
            print(enabled)
        end,
    },
    { Name = "模式", Type = "dropdown", Options = { "轻量", "标准" } },
    { Name = "备注", Type = "input", Placeholder = "输入后回车" },
    {
        Name = "执行",
        Type = "button",
        Icon = "lucide:play",
        Callback = function()
            MiniBlock:Notify("提示", "已点击", true)
        end,
    },
}, { TitleKey = "features", Icon = "lucide:home" })

menu:Set("启用示例", true)
print(menu:Get("启用示例"))
menu:Pin("启用示例")
menu:Unpin("启用示例")
menu:SetPosition(24, 90)
menu:Show(false)
```

菜单配置支持 `TitleKey`（语言目录键）、`Icon`（标题图标）、`Id`（注册键）和 `Title`（显示名）。复用同一个 `Id` 会销毁旧窗口；不同 `Id` 可以使用相同显示名，从而同时存在多个面板。同名选项只创建第一项。

```lua
local menu = MiniBlock:Menu("玩家", {
    { Name = "启用示例", Type = "toggle" },
}, { Id = "player-panel", Title = "玩家面板", Icon = "lucide:user" })

MiniBlock:GetMenu("player-panel")
MiniBlock:ListMenus()
MiniBlock:DestroyMenu("player-panel")
```子菜单行是子窗口的显示/隐藏开关：第一次点击创建并展开，第二次点击隐藏，第三次点击重新显示；父菜单折叠时子窗口保持原位，不随折叠关闭；真正隐藏或销毁父菜单时才会关闭子窗口。

菜单方法：

| 方法 | 说明 |
|---|---|
| `menu:Show(value)` | 显示或隐藏窗口 |
| `menu:Toggle()` | 展开或收起 |
| `menu:Set(name, value)` | 设置控件值并触发回调 |
| `menu:Get(name)` | 读取当前值 |
| `menu:Pin(name)` | 收藏开关到快捷面板，仅 toggle |
| `menu:Unpin(name)` | 移除快捷按钮 |
| `menu:SetPosition(x, y)` | 设置窗口位置并保存 |
| `menu:Destroy()` | 销毁窗口、子菜单、详情和快捷按钮 |

`GetMenu(idOrTitle)` 同时接受注册 ID 和显示标题；`DestroyMenu` 未找到时返回 `false`；`ListMenus` 返回按 ID 排序的存活菜单。

## 控件

| Type | 交互与参数 |
|---|---|
| toggle | 胶囊轨道与圆形滑钮；支持长按收藏、Details、Icon |
| checkbox | 方形复选框，Tora 风格图片勾选从左侧裁开；Default 为布尔值；支持收藏，但不进入功能状态 |
| button | 执行 Callback；只有 Details 时点击主按钮也能打开详情；支持收藏 |
| submenu | 点击创建可拖动、折叠和滚动的独立子菜单；标题按 NameKey 本地化；支持收藏 |
| dropdown | 打开独立可拖动的选择子窗口，默认在创建行下方/上方弹出，空间不足时移到两侧，避免遮挡创建它的行；`Multi = true` 可多选，`Get()` 返回表，否则返回字符串；选择后不关闭，只有点击创建行才开关 |
| input | 可编辑文本，回车提交；`Placeholder`/`PlaceholderKey` |
| color | 打开可拖动的可视化取色窗口：实时预览、HEX 输入、RGB 滑条和预设色块；选色后保持打开，只有创建行能关闭 |
| keybind | 点击后监听键盘按键，保存键名并触发 Callback |
| label | 只读文本行；`Wrap = true` 可换行 |
| divider | 只读分隔线 |

```lua
{ Name = "标签", Type = "dropdown", Multi = true, AllowNone = false, Options = { "甲", "乙", "丙" }, Default = { "甲" } }
-- 选项也支持 { Title = "名称", Value = 1 } 表格；标题显示 Title。
-- 选择“丙”后 Menu:Get("标签") -> { "甲", "丙" }
Menu:SetOptions("标签", { "甲", "乙", "丁" }) -- 打开状态下也会原地刷新
Menu:RefreshOptions("标签")

-- 也可以每次打开时重新取值：
{ Name = "动态", Type = "dropdown", Options = function() return 当前列表 end }
```

控件公共字段：`Name`（稳定标识）、`NameKey`（翻译键）、`Type`、`Default`、`Status`、`Icon`、`GetValue`、`Callback`、`Details`。`Status = false` 表示不进入功能状态面板，适合界面设置。

`GetValue` 在初始化、语言切换和外观刷新时读取外部值，不触发 Callback。程序 `Set` 与用户操作会触发 Callback；toggle/checkbox 初始值不触发。

所有操作行（toggle、checkbox、button、submenu、dropdown、color、keybind）都可长按收藏。拖动窗口或行不会创建快捷方式；只有指针保持在 8px 死区内长按才生效。快捷按钮使用紧凑动作面，不显示开关。

### Details 滑块

```lua
Details = {
    {
        Name = "界面缩放",
        NameKey = "scale",
        Min = 65,
        Max = 150,
        Step = 1,
        Default = 100,
        CommitOnRelease = true,
        GetValue = function()
            return MiniBlock.Config.UIScale * 100
        end,
        Format = function(value)
            return string.format("%.0f%%", value)
        end,
        Callback = function(value)
            MiniBlock:SetAppearance({ UIScale = value / 100 }, false)
        end,
    },
}
```

支持 `Min`、`Max`、`Default`、`Step`、`Format`、`Callback`、`GetValue`、`CommitOnRelease`。`Step > 0` 从 Min 起按步进量化并保留两端点；`CommitOnRelease = true` 时拖动只预览，匹配的鼠标/触摸释放后提交一次。滑块带横向轴锁定：按下不立即改值，横向位移占优才进入拖动；纵向滑动让给外层滚动条，不会误触其他滑块。取消手势、隐藏、切换主题或销毁详情都不会提交待定值。

## 图标

图标与 WindUI 使用同一套 [Footagesus/Icons](https://github.com/Footagesus/Icons) 资源。常用图标内置资源 ID，其他名称按需加载对应图标包。内置表情/Unicode 图标已删除；下拉选中勾、复选框勾、菜单和弹窗图标都使用图片资源。`Icon` 可用于菜单标题、控件、下拉标题、通知和弹窗：

```lua
local menu = MiniBlock:Menu("工具", {
    { Name = "主页", Type = "button", Icon = "lucide:home" },
    { Name = "设置", Type = "button", Icon = "lucide:settings" },
}, { TitleKey = "utilities", Icon = "lucide:wrench" })

MiniBlock:Notify("完成", "操作成功", true, { Icon = "lucide:check" })

-- 只有显式注册的自定义字形会回退为文本
MiniBlock:RegisterIcon("brand", "B")
local button = { Name = "品牌", Type = "button", Icon = "brand" }
```

名称可以带 `lucide:`、`geist:`、`craft:` 前缀，匹配时只看冒号后的名称；也接受裸名称。未知名称会被省略，不再显示 emoji。内置常用名称包括：home、settings、globe、moon、sparkles、grid、eye、eye-off、sliders、toggle、palette、activity、zap、check、list、edit、folder、bell、star、trash、refresh、file、bug、play、pause、shield、map、arrow-right、chevron-right、rocket、logout、save、copy、x、database、user、clock、warning、info、link、code、volume、wifi、server、calendar、camera、image、music、gamepad、wrench、plus、minus、search、heart、lock、unlock、download、upload、filter、sort、power、flag、key、tag、terminal、sun、bookmark、rotate-ccw、move。

| 方法 | 说明 |
|---|---|
| `MiniBlock:RegisterIcon(name, glyph)` | 注册显式自定义字形 |
| `MiniBlock:ResolveIcon(name)` | 解析图片资源或自定义字形 |
| `MiniBlock:CreateIcon(parent, name, size)` | 创建 UI 使用的 ImageLabel |
| `MiniBlock:IconText(name, text)` | 旧版文本前缀；图片图标不经过文本 |
| `MiniBlock:GetIcon(name)` | 返回显式注册的自定义字形 |

图片图标会跟随主题文字颜色；行/标题图标会抵消共享 `UIPadding`，不会压住文字；下拉和复选框的勾选使用 check 图片资源。

## 富文本

文本标签、菜单标题/选项名、通知、弹窗和胶囊状态文本支持轻量 Markdown；`Config.RichText = false` 可关闭解析。

```lua
MiniBlock:Notify("**完成**", "~~旧~~ [color=#55DD88]新[/color]", true)
MiniBlock:SetMessage("custom", "**Bold** *italic*", "**粗体** *斜体*")
print(MiniBlock.U.RichText("**粗体** ~~删除线~~ [color=#FF5555]红色[/color]"))
print(MiniBlock.U.ColorText("绿色", "#55DD88"))
MiniBlock.U.SetText(someLabel, "### 标题")
print(MiniBlock:RichText("**粗体** [color=red]红色[/color]"))
print(MiniBlock:ColorText("绿色", "#55DD88"))
```

支持：`**粗体**`、`*斜体*`、`~~删除线~~`、`__下划线__`、`` `代码` ``、`[color=#RRGGBB]文本[/color]`、命名颜色（red、green、blue、yellow、orange、purple、white、gray）和行首 `#`/`##`/`###` 标题（粗体 + 强调色）。原始 `<`/`>` 会被转义；输入框和代码块保持原文。自定义标签可用 `Utilities.RichText` / `Utilities.ColorText` / `Utilities.SetText`。

## 顶部状态栏

顶部胶囊默认在顶部居中，左侧是隐藏/恢复按钮，右侧是状态区，二者共用同一背景和描边；可拖动并保存位置。状态区每秒钟刷新一次。字段按首次启用顺序显示；关闭后移除，重新开启会排到末尾。模板、自定义字段和追加文字仍按固定顺序排在普通字段之后。

```lua
MiniBlock:SetToggleStatus({
    Time = true,       -- 本地时间 HH:MM:SS
    Uptime = true,     -- 本次加载起算的运行时间
    Errors = true,     -- 启动后控制台 MessageError 累计数
    Job = true,        -- 工作编号
    Place = true,      -- 地图编号
    Players = false,   -- 玩家数
    Player = false,    -- 玩家名
    Ping = false,      -- 延迟
    Health = false,    -- 生命
    Position = false,  -- 坐标
    Account = false,   -- 账号年龄
    MapName = false,   -- 地图名称
    UserId = false,    -- 用户编号
    Member = false,    -- 会员状态
    MaxPlayers = false, -- 最大玩家
    Joined = false,    -- 累计加入
    Left = false,      -- 累计退出
    Friends = false,   -- 同服好友
    FPS = false,       -- 帧率数值
    Memory = false,    -- 内存占用
    Extra = "",        -- 追加文字
    -- Fields = { {Name = "帧率", Get = function() return 60 end} },
}, false)

MiniBlock:SetToggleStatus({
    Template = "{time} · {uptime} · E{errors} · {job} · {place}",
}, false)

MiniBlock:SetCapsuleTextColor("#FFD166") -- 标签颜色
MiniBlock:SetCapsuleValueColor("#7DBEFF") -- 数值颜色
MiniBlock:SetCapsuleColors({ Text = "#FFD166", Value = "#7DBEFF" })
MiniBlock:ResetTogglePosition()
MiniBlock:SetTogglePosition(24, 6)
MiniBlock:GetToggleStatus()
MiniBlock:RefreshToggleStatus()
MiniBlock:ToggleStatusPanel()
MiniBlock:EnableAllStatusFields()   -- 一键全开，并显示胶囊
MiniBlock:DisableAllStatusFields()
MiniBlock:SetAllStatusFields(true, false)
```

占位符：`{time}`、`{uptime}`、`{errors}`、`{job}`、`{place}`、`{mapname}`、`{players}`、`{maxplayers}`、`{joined}`、`{left}`、`{friends}`、`{player}`、`{userid}`、`{member}`、`{ping}`、`{health}`、`{position}`、`{account}`、`{fps}`、`{memory}`、`{version}`、`{extra}`。模板非空时优先使用模板，`Fields` 不参与；模板为空时 `Fields` 按“名称 值”追加。`Fields.Get` 抛错时跳过该条。

点击状态区打开设置窗口，状态开关按四类子窗口分组，并跟随点击位置弹出：**基础显示**（时间/运行/错误）、**玩家信息**（玩家/账号/队伍/编号/年龄/会员/生命/坐标）、**地图服务**（地图名称/作者/类型/版本/地图与游戏及工作编号/当前与最大玩家/累计加入退出/同服好友/开服时长）、**系统信息**（延迟/帧率/内存/运行平台/执行器/设备/输入/分辨率/画质/语言）。同一窗口可改文本颜色和数值颜色。语言、主题、保存/重载/恢复、复制玩家信息、打开控制台、重置位置、清零报错和关闭仍在主列表。玩家信息复制包含名称、编号、年龄、会员、地图、人数、加入退出、好友、延迟、生命、坐标、帧率、内存与运行时间。状态字段全关时胶囊内保留一个很小的设置入口。从 3.10.0 升级时旧拖动偏移会一次性归零。

## 定制与品牌

公开的可动态修改项：

```lua
-- 品牌名、顶部胶囊格式、胶囊设置窗口标题
MiniBlock:SetBrand({
    Name = "塔 UI",
    CapsuleFormat = "{brand} · {state}", -- 也可以是 "{brand}" 或任意文本
    SettingsTitle = "塔 UI 设置",
}, false)

-- 覆盖任意界面文案（key 来自 modules/messages.lua）
MiniBlock:SetMessage("hide", "Hide panel", "隐藏面板")
MiniBlock:SetMessage("toggle_ping", "Latency", "网络延迟")

-- 外部/自制主题：直接注册表，或从 URL 加载
MiniBlock:RegisterTheme("Mine", {
    accent = Color3.fromRGB(120, 220, 180),
    bg = "#121A1E",
})
MiniBlock:LoadTheme("FriendTheme", "https://example.com/theme.lua")
MiniBlock:SetTheme("FriendTheme", false)

-- 状态字段、模板、外观、菜单标题、控件名、图标
MiniBlock:SetToggleStatus({
    Template = "{player} · {ping} · {health}",
    Fields = { { Name = "工作", Get = function() return game.JobId end } },
}, false)
MiniBlock:SetAppearance({ CornerRadius = 14, TextSize = 13 }, false)
```

可动态修改：品牌/胶囊格式/设置标题、主题、主题颜色、外观数值、状态字段与模板、所有 `Messages` 文案、菜单标题、控件 `NameKey`、控件图标、通知内容、配置档案路径、界面父级。

菜单标题用 `Menu` 的第一个参数或 `TitleKey`；控件名称用 `Name`/`NameKey`；图标用 `Icon`。`SetMessage` 只改当前运行，不写入设置；需要持久化时在脚本启动时重新调用。`RegisterTheme`/`LoadTheme` 的颜色支持 Color3 或六位十六进制。

内部实现（布局常量、错误码、模块加载顺序）不建议直接修改；请通过上面的 API 或 `Config` 中的公开字段调整。

## 快捷面板与通知

长按开关约 0.5 秒创建快捷按钮，长按动作不会切换功能；长按快捷按钮只移除收藏。只有 toggle 可以收藏，每个 toggle 最多一个快捷按钮；收藏总数没有上限，面板在 `ShortcutMaxHeight` 内滚动，新增后会自动滚到最新按钮。所有菜单的收藏汇总到同一个快捷面板，按首次收藏顺序排列，可拖动、折叠，列数受宽度限制。

```lua
MiniBlock:SetShortcutsCollapsed(false, false)
MiniBlock:SetShortcutPosition(24, 200, false)
MiniBlock:ClearShortcuts()
```

通知：

```lua
MiniBlock:Notify("标题", "内容", true, {
    Key = "unique-key",     -- 相同 Key 更新同一条
    Position = "center",    -- 四角 + center / top-center / bottom-center / custom
    Width = 260,
    Height = 64,
    Duration = 3,
    Icon = "lucide:bell",
})

MiniBlock:SetNotificationLayout({
    Position = "custom",
    X = 40,
    Y = 80,
    Width = 280,
    Height = 64,
}, false)
```

通知最多保留五条，空间不足时移除最旧；隐藏主界面只暂停滚动，不丢状态。`center` 形成居中列；`top-center` / `bottom-center` 从顶部/底部中间堆叠；`custom` 使用 `X` / `Y` 画布偏移。

## 确认弹窗

```lua
local dialog = MiniBlock:Confirm({
    Title = "删除存档？",
    Message = "此操作不可撤销。",
    ConfirmText = "删除",
    CancelText = "取消",
    Danger = true, -- 确认按钮使用危险色
    Icon = "lucide:warning",
    OnConfirm = function()
        -- 危险操作
    end,
    OnCancel = function() end,
})

dialog:Confirm()
dialog:Cancel()
dialog:Close()
```

确认弹窗带全屏遮罩和居中面板，同一时间只保留一个；打开新的会关闭旧的。`handle.Frame` 和 `handle.Overlay` 可继续自定义位置。

需要任意内容时使用 `Dialog`，按钮回调会收到输入值表：

```lua
local dialog = MiniBlock:Dialog({
    Title = "编辑预设",
    Icon = "lucide:edit",
    Message = "可选说明文字。",
    Inputs = {
        { Name = "name", Label = "预设名称", Default = "Default" },
        { Name = "notes", Label = "备注", Multiline = true },
    },
    Code = {
        Text = "print('点击复制')",
        Copyable = true,
        Height = 90,
    },
    Buttons = {
        {
            Name = "Save",
            Text = "保存",
            Icon = "lucide:save",
            Style = "primary",
            Callback = function(values)
                print(values.name, values.notes)
            end,
        },
        { Name = "Cancel", Text = "取消", Icon = "lucide:x" },
    },
})

dialog:SetValue("name", "新预设")
print(dialog:GetValues().name)
dialog:Activate("Save")
dialog:Close()
```

`Confirm` 同样接受 `Inputs`、`Code`、`Buttons`；默认确认按钮会把 `{ name = value }` 传给 `OnConfirm`。代码块在 `Copyable` 不为 false 时点击复制，按钮图标使用同一套图片资源。

## 外观、主题与配置

```lua
MiniBlock:SetTheme("Ocean")
MiniBlock:SetStylePreset("Soft") -- Soft / Compact / Square
MiniBlock:SetAppearance({
    UIScale = 1.05,
    WindowWidth = 200,
    WindowMaxHeight = 420,
    ItemHeight = 34,
    Opacity = 0.08,
}, false)
MiniBlock:SaveSettings()
```

默认窗口宽 196、行高 34、窗口圆角 10、按钮圆角 6、内边距 8、间距 6、字号 12、标题高 36、缩放 1、透明度 0.08。

| 配置字段 | 范围 / 作用 |
|---|---|
| UIScale | 0.65–1.5 |
| WindowWidth / WindowMaxHeight | 120–280 / 180–640 |
| CornerRadius / ControlRadius | 0–24 / 0–20，0 为直角 |
| ItemHeight / HeaderHeight | 24–48 / 28–56 |
| WindowPadding / ItemSpacing | 4–16 / 2–14 |
| TextSize | 10–18 |
| StrokeThickness / UseStroke | 0–3 / 是否显示描边 |
| Opacity | 0–0.6 |
| MarqueeSpeed | 10–80 |
| ShortcutColumns / ShortcutWidth / ShortcutMaxHeight | 1–4 / 160–560 / 100–640 |
| HoverEffects / ReducedMotion | 按下反馈 / 减少动画 |
| ShowStatus / ShowNotifications | 状态面板 / 通知开关 |
| ToggleShowTime / ToggleShowUptime / ToggleShowErrors | 顶部状态字段 |
| ToggleShowJob / ToggleShowPlace / ToggleShowPlayers | 服务器标识字段 |
| ToggleShowPlayer / ToggleShowPing / ToggleShowHealth | 玩家 / 延迟 / 生命 |
| ToggleShowPosition / ToggleShowAccount / ToggleShowUserId / ToggleShowMember | 坐标 / 年龄 / 编号 / 会员 |
| ToggleShowMapName / ToggleShowMaxPlayers | 地图名称 / 最大玩家 |
| ToggleShowJoined / ToggleShowLeft / ToggleShowFriends | 累计加入 / 累计退出 / 同服好友 |
| ToggleShowFPS / ToggleShowMemory | 帧率 / 内存 |
| ToggleFieldOrder | 胶囊字段启用顺序 |
| ToggleShowPosition / ToggleShowAccount | 坐标 / 账号年龄 |
| ToggleTemplate / ToggleExtra | 模板 / 自定义文字 |
| ToggleOffsetX / ToggleOffsetY | 顶部胶囊偏移 |
| BrandName / CapsuleFormat / SettingsTitle | 品牌名、胶囊格式、设置标题 |
| GuiParent | `core` 优先 CoreGui（默认）或 `player` 优先 PlayerGui |

`SetAppearance` 会校验数值范围；非法值整批拒绝，不会部分写入。`LoadSettings` 默认读取 `MiniBlock/config/<游戏名>_<PlaceId>.json`（可用 `SetConfigPath` 更换）；`ResetSettings` 恢复默认并保留路径；`SaveSettings` 返回成功与错误。

### 配置档案

默认按游戏名和 PlaceId 隔离配置；需要按脚本或地图进一步隔离时，在创建菜单前调用：

```lua
MiniBlock:UseConfig("GrowAGarden", { Fresh = true })
-- 实际文件：MiniBlock/config/GrowAGarden.json
MiniBlock:UseConfig("Place_" .. game.PlaceId .. "_MyScript", { Fresh = true })
MiniBlock:UseConfig("MyScript", { Fresh = false, Load = true, Save = true })
MiniBlock:SetConfigPath("MiniBlock/config/custom.json", false)
MiniBlock:SaveProfile("backup") -- 保存当前配置到 MiniBlock/config/backup.json
MiniBlock:LoadProfile("backup") -- 切换并读取备份
```

`SaveProfile` 只写指定档案，不会把当前活动路径永久切走；`LoadProfile` 会切换活动档案。MiniBlock 是单例，多个脚本同时运行时仍共享当前活动配置，建议每个脚本使用自己的 `UseConfig` 名称。

`UseConfig` 的 `Fresh = true` 先恢复默认值，再读取同名文件；`Load = false` 只切换路径不读取；`Save = true` 立即写入。名字只能是字母、数字、下划线和短横线；也接受带 `/` 的 `.json` 路径。`SaveJSON(path, data)` / `LoadJSON(path)` 可直接读写其他 `.json` 数据文件。MiniBlock 是单例：同一会话里脚本 A/B 共用实例，切换配置档案会影响双方；不同地图/不同会话使用不同档案即可互不覆盖。

主题：

```lua
MiniBlock:RegisterTheme("Mint", {
    accent = "#5ED2BE",
    accentWarm = "#7DB4DC",
    bg = "#121A1E",
    bgSoft = "#263236",
    panel = "#1A262A",
    stroke = "#527876",
    text = "#EEF6F4",
    subtext = "#AAC0BC",
    danger = "#E66469",
})
MiniBlock:SetTheme("Mint", false)
```

颜色字段支持 Color3 或六位十六进制字符串。自定义主题保存到 `Config.CustomThemes`。

## 生命周期与自适应

```lua
MiniBlock:SetFeatureStatus("示例", true)
MiniBlock:SetStatusVisible(true)
MiniBlock:SetStatusPosition("bottom-right")
MiniBlock:SetVisible(false)
MiniBlock:ToggleVisible()
MiniBlock:Destroy()
```

状态面板按首次启用顺序排列，支持四角位置；同名功能只要任一来源仍启用就保留。隐藏保留控件状态，`Destroy` 清理 GUI、Scope、延迟任务、事件和快捷键。

主界面使用 Frame + UIScale，按屏幕宽高和请求尺寸计算有效缩放；横竖屏、摄像机或外观变化后重新布局并限制位置。新菜单的初始位置由视口尺寸、菜单宽度和现有窗口矩形计算，优先选择不重叠的网格槽位；已保存的位置仍然优先。菜单、详情、状态面板和快捷面板的溢出内容使用滚动区。

## 文本滚动与语言

超出宽度的标题、按钮、状态行、详情标签和通知会水平循环滚动；短文本保持静止。所有溢出标签共享一个 Heartbeat 连接，隐藏或销毁后移除。`MarqueeSpeed` 控制速度，`ReducedMotion` 关闭过渡和自动滚动。

```lua
MiniBlock:SetLanguage("auto")     -- 按 Roblox 语言自动选择
MiniBlock:SetLanguage("zh-cn")    -- 强制中文
MiniBlock:SetLanguage("en", false)
```

`LanguageAuto` 默认开启：依次读取 `LocalizationService.SystemLocaleId`、`RobloxLocaleId` 和 `Player.LocaleId`，`zh*` 选择 `zh-cn`，否则 `en`。调用 `SetLanguage("en")`/`SetLanguage("zh-cn")` 会关闭自动模式；`SetLanguage("auto")` 重新开启。`DetectLanguage()` 可读取检测结果。`MiniBlock:OpenConsole()` 用 F9 打开 Roblox 开发者控制台。旧值 `zh` 会自动迁移为 `zh-cn`。文案集中在 `modules/messages.lua`，可用 `MiniBlock.Messages[key] = { en = "...", ["zh-cn"] = "..." }` 扩展，再用 `MiniBlock:T(key)` 读取。控件 `NameKey`、详情 `NameKey`、菜单 `TitleKey` 都会随语言刷新；子菜单标题在创建时继承 `NameKey`。

## 错误与诊断

错误分组：`MiniBlock-E1xxx` 启动/模块，`E2xxx` 界面/回调，`E3xxx` 配置，`E9001` 诊断示例，`E9999` 未分类。报告格式：

```text
[MiniBlock][ERROR][MiniBlock-E2002] Callback execution failed.
Version: 12.3.18.0
Time: 2026-12-06T00:00:00Z
Context: toggle.Sample
Details: original executor exception
Traceback: original call stack
```

`ReportError` 记录历史、发出警告并按设置复制到剪贴板；相同错误两秒内合并计数，历史最多 50 条。`GetErrors` 返回副本，`CopyError` 复制最近一条。顶部状态栏的报错数统计 `LogService` 启动后的所有 `MessageError`，与库内错误历史不是同一个计数。

## Demo

Demo 由三个顶层菜单组成，深层选项收进子菜单：

| 菜单 | 内容 |
|---|---|
| Showcase | 基础控件（说明/按钮/开关/复选框/输入）→ 选择控件（下拉/颜色/按键绑定）→ 高级组件（滑块/子菜单/富文本/分隔线） |
| Settings | 外观设置（预设/Layout/Surface/Colors）→ 行为设置（快捷排版/Behavior）；语言、主题、配置、状态在胶囊设置 |
| Utilities | 快捷配置（收藏/重载/默认值）→ 交互弹窗（临时窗口/隐藏/确认弹窗/高级弹窗/附加面板/销毁面板）→ 通知演示 → Diagnostics → 危险操作 |

Settings 的 Behavior、Colors 和 Utilities 的 Notifications、Diagnostics 都是按需创建的子菜单。启动只展开 Showcase；Notifications 里可切换四角、居中、上/下居中和自由位置。

## 多脚本与界面父级

MiniBlock 采用单例：脚本 A 加载后，脚本 B 再次加载会拿到同一个实例。B 可以继续 `MiniBlock:Menu` 创建自己的菜单；只要标题不同，就不会影响 A 的窗口。若两个脚本使用相同菜单标题，后创建者会销毁先前的同名窗口；任一脚本调用 `Destroy` 会清理整个界面，这是共享单例的预期行为。

默认优先把界面放在 CoreGui；初始化时会探测能否创建 ScreenGui，被反作弊拒绝时自动回退 PlayerGui。初始化还会清理两个父级下遗留的旧 MiniBlock 窗口。设置持久化字段为 `GuiParent = "core" | "player"`，也可调用 `MiniBlock:SetGuiParent("player", false)`；该设置在下一次 `Init` 时生效，运行时切换可先 `Destroy` 再 `Init`，但会丢失现有菜单。

## 兼容与限制

- 执行器需要 `loadstring`；网络模式需要 `game:HttpGet`，本地模式需要 `readfile`。
- 网络加载首次约 9 个请求；完整本地安装可避免请求。只有本地模块不完整时才走网络，网络也失败会报告 `MiniBlock-E1002`。
- 图标资源来自 Footagesus/Icons（MIT，WindUI 同款）；常用图标已内置，其他名称首次使用时会联网加载图标包。无网络或资源被拦截时，未内置名称不显示图标；只有显式注册的自定义字形会回退为文本。
- 真实触控时序、字体渲染和安全区域仍需在目标执行器中验收。
- 自动检查使用轻量 Roblox API 模型，不能替代真机测试。

## API 索引

| 分类 | 方法 |
|---|---|
| 入口 | `Init`、`Destroy`、`Menu`、`Notify` |
| 可见性 | `SetVisible`、`ToggleVisible` |
| 界面父级 | `SetGuiParent` |
| 状态面板 | `SetFeatureStatus`、`SetStatusVisible`、`SetStatusPosition` |
| 顶部胶囊 | `SetToggleStatus`、`GetToggleStatus`、`SetTogglePosition`、`ResetTogglePosition`、`RefreshToggleStatus`、`ToggleStatusPanel`、`CloseStatusPanel` |
| 主题外观 | `SetTheme`、`RegisterTheme`、`SetAppearance`、`SetStylePreset` |
| 图标 | `RegisterIcon`、`GetIcon`、`IconText`、`ResolveIcon`、`CreateIcon` |
| 品牌文案 | `SetBrand`、`SetMessage` |
| 外部主题 | `LoadTheme`、`RegisterTheme` |
| 快捷 | `SetShortcutsCollapsed`、`SetShortcutPosition`、`ClearShortcuts` |
| 通知 | `SetNotificationLayout`、`Notify` |
| 弹窗 | `Confirm`、`Dialog` |
| 配置 | `SaveSettings`、`LoadSettings`、`ResetSettings`、`SetConfigPath`、`UseConfig`、`SaveProfile`、`LoadProfile`、`SaveJSON`、`LoadJSON` |
| 语言 | `SetLanguage`、`DetectLanguage`、`T`、`BindText` |
| 控制台 | `OpenConsole` |
| 富文本 | `RichText`、`ColorText`、`U.RichText`、`U.ColorText`、`U.SetText` |
| 诊断 | `ReportError`、`GetErrors`、`CopyError` |
