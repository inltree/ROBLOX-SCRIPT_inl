# MiniBlock UI 开发文档

版本：3.10.1

MiniBlock 是 Roblox Luau 模块化浮窗 UI。3.10 版修复了部分执行器上按钮“点了没反应”的事件顺序问题，并在顶部全局开关上提供本地时间、运行时间、控制台报错计数与工作编号/地图编号等自定义信息。3.10.1 把顶部开关改成单一胶囊并固定在顶部居中，不再响应拖动。界面继续使用胶囊开关、复选框、展开式选项列表和带圆形手柄的滑块；外观滑块松手后才应用。不加载网络图标。支持独立窗口/按钮圆角、字号、间距、主题颜色与统一快捷面板。长按开关收藏快捷按钮，右侧“设置”打开详情。

## 操作

- 单击菜单标题：展开或收起。拖动标题：移动窗口。
- 单击开关项：切换功能。
- 长按开关项约 0.5 秒：创建对应快捷按钮，创建动作不会切换功能。每个功能最多创建一个快捷按钮。
- 单击快捷按钮：切换同一个功能，原菜单、快捷按钮与 状态面板 同步；业务回调只执行一次。
- 长按快捷按钮：移除快捷按钮，不改变功能开关状态。
- 所有菜单的快捷按钮集中在同一个“快捷”浮窗中，按首次收藏顺序排成网格；按钮下方显示来源菜单，同名按钮仍操作各自功能。
- 拖动快捷标题移动；点右上角 − / + 折叠或展开。位置与折叠状态可保存；按钮过多时滚动。
- 最大列数可设 1–4；实际列数会按面板宽度自动减少，避免挤压。
- 带 Details 的项目：点击右侧“设置”显示详情，再点“隐藏”收起；详情内“关闭”释放面板。长按不会打开详情。
- 顶部胶囊：左侧按钮统一隐藏/恢复主界面与快捷窗口，右侧状态区显示本地时间、运行时间、报错数或自定义内容；两部分在同一背景内，整体固定在顶部居中。
- 单击顶部状态区：展开状态栏设置（各字段开关、重置位置、清零报错计数）。
- 顶部胶囊不响应拖动；需要偏移时调用 SetTogglePosition，点设置面板“重置默认位置”或调用 ResetTogglePosition 回到顶部居中。

快捷按钮目前只在本次运行中保留；重载后可重新长按创建。普通窗口、状态面板 位置和外观设置可保存。

## 加载与模块

```lua
local MiniBlock = loadstring(readfile("MiniBlock/MiniBlock.lua"))()
assert(MiniBlock, "MiniBlock 加载失败")
```

模块顺序为 messages、theme、util、text、status、notify、detail、menu。入口优先本地文件，编译成功后写入 MiniBlock/cache/3.10.1/，缺失或编译失败时尝试同版本缓存。没有图标模块、PNG 缓存、SVG 转换或网络图标请求。

执行器必须提供 readfile、loadstring；writefile、makefolder 用于设置与缓存。写入能力缺失时仍可用默认配置运行。已有活动单例会被入口复用；Demo 会读取源文件中的 VERSION，发现存活实例版本不同时先调用其 Destroy 再加载，避免更新后仍运行旧界面。业务脚本自行加载入口时仍应先销毁旧实例。

## GitHub 网页部署

仓库内路径：`Script_UI_Library/MiniBlock/`。入口地址：

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/MiniBlock.luau"))()
```

入口只做两件事：在 `getgenv()` 上设置一次性的 `MiniBlockPreferWeb` 标记，然后从 `core/MiniBlock.luau` 加载核心。核心在标记存在时**只从** `modules/*.luau` 的网站地址读取 8 个模块，不再读取本地 `MiniBlock` 目录，避免旧版本模块混用；通过编译的模块会写入 `MiniBlock/cache/3.10.1/`，网络失败时可回退缓存。入口、核心与模块合计约 9 个 HTTP 请求，需要执行器提供 `loadstring` 与 `game:HttpGet`。

Demo 地址：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

本地开发仍按本地优先加载：入口会先找 `MiniBlock/modules/`、手机项目目录，最后才尝试网站地址；只有网页入口会强制使用网站模块。修改源码后需要同时更新仓库中的 `core/MiniBlock.luau` 与 `modules/*.luau`，或直接重新运行部署复制步骤。

## 控件 API

```lua
local menu = MiniBlock:Menu("玩家", {
    {
        Name = "启用示例", Type = "toggle", Default = false,
        Callback = function(enabled) print(enabled) end,
        Details = {
            {Name = "强度", Min = 0, Max = 100, Default = 50,
             Callback = function(value) print(value) end},
        },
    },
    {Name = "模式", Type = "dropdown", Options = {"轻量", "标准"}},
    {Name = "备注", Type = "input", Placeholder = "输入后回车"},
    {Name = "提示", Type = "button", Callback = function() MiniBlock:Notify("提示", "已点击", true) end},
}, {})

menu:Set("启用示例", true)
print(menu:Get("启用示例"))
menu:Pin("启用示例")
menu:Unpin("启用示例")
menu:SetPosition(24, 90)
menu:Show(false)
```

toggle 初始值不会调用业务回调；Set 会更新状态并调用回调。Pin 仅支持 toggle，重复调用复用原按钮。Unpin 只移除快捷按钮。

| Type | 交互与参数 |
|---|---|
| toggle | 胶囊轨道与圆形滑钮，开关状态通过位置和颜色同时反馈；支持长按收藏 |
| checkbox | 方形复选框与勾选标记；Default 为布尔值，Get/Set/Callback 与 toggle 一致；不加入功能状态列表或快捷收藏 |
| button | 执行 Callback；只有 Details 而没有 Callback 时，点击主按钮也能打开详情 |
| submenu | 使用 Options 创建可拖动、折叠和滚动的独立子菜单 |
| dropdown | 点击展开选项列表，点击具体选项才提交，不再逐次循环切换 |
| input | 可编辑文本，按回车提交；GetValue 同步配置时保护正在编辑的草稿 |
| color | 点击展开带色块的颜色列表；Options 可提供 Color3 或六位十六进制字符串，回调返回 Color3 |

控件可选 GetValue()，在初始化及外观刷新时读取外部值，不触发 Callback。程序 Set 和用户操作会调用 Callback；toggle/checkbox 初始值不调用 Callback。

Details 是滑块数组，支持 Min、Max、Default、Step、Format、Callback、GetValue、CommitOnRelease。Step > 0 时从 Min 起按步进量化，并保留两端点；省略 Step 为连续值。省略 CommitOnRelease 保留实时回调；设为 true 时，拖动只预览数值、进度和手柄位置，匹配的鼠标/触摸释放后提交一次。拖动期间冻结轨道坐标；外部 GetValue 不覆盖拖动预览。取消手势、隐藏或销毁详情不会提交待定值。程序 setter 会取消待定手势，再立即设值。

```lua
Details = {
    {
        Name = "界面缩放", Min = 65, Max = 150, Step = 1,
        Default = MiniBlock.Config.UIScale * 100,
        CommitOnRelease = true,
        GetValue = function() return MiniBlock.Config.UIScale * 100 end,
        Format = function(value) return string.format("%.0f%%", value) end,
        Callback = function(value)
            MiniBlock:SetAppearance({ UIScale = value / 100 }, false)
        end,
    },
}
```

Demo 的全部外观设置均使用松手提交，包括缩放、尺寸、字号、间距和圆角。普通业务滑块仍可实时工作。

同一菜单内同名项只创建第一项，后续重复项不注册事件、不改变 状态面板。相同标题再次创建菜单会销毁旧窗口及其详情、快捷按钮。Destroy 清理窗口连接与任务；业务功能的撤销由调用方负责。

## 自适应与屏幕边界

主界面使用 Frame 容器上的 UIScale。按屏幕宽高和请求尺寸计算有效缩放，屏幕不足时可低于用户设置的缩放下限；所有窗口以同一逻辑坐标布局。切换横竖屏、摄像机或外观设置时重新计算尺寸并限制位置。

菜单、详情、状态面板、快捷面板的长内容使用滚动区。通知在四角按可用空间排列，全局最多保留五条；空间不足时移除最旧通知，避免堆叠遮挡或跑出屏幕。拖动、设置位置、展开窗口、视口改变后都会重新约束位置。顶部总开关使用独立 ScreenGui，主界面隐藏后仍可恢复。

## 顶部状态栏与自定义信息

顶部居中胶囊由可见性按钮和状态区组成。状态区每秒钟刷新一次，可显示本地时间、从本次加载起计算的运行时间、`LogService` 中启动后出现的控制台错误数量，以及工作编号（JobId）、地图编号（PlaceId）和玩家数。所有字段都可关闭，字段全关时胶囊内保留一个很小的设置入口。

```lua
MiniBlock:SetToggleStatus({
    Time = true,       -- 本地时间 HH:MM:SS
    Uptime = true,     -- 运行时间
    Errors = true,     -- 控制台错误数（启动后累计，可清零）
    Job = true,        -- 工作编号
    Place = true,      -- 地图编号
    Players = false,   -- 玩家数
    Extra = "",        -- 追加的自定义文字
    -- Fields = { {Name = "帧率", Get = function() return 60 end} }, -- 仅本次运行有效
}, false)

-- 自定义模板优先于上面的字段开关；未知占位符会被移除。
MiniBlock:SetToggleStatus({
    Template = "{time} · {uptime} · E{errors} · {job} · {place} · {extra}",
}, false)

MiniBlock:ResetTogglePosition()        -- 回到顶部居中，默认保存
MiniBlock:SetTogglePosition(24, 6)     -- 相对顶部居中位置的偏移
MiniBlock:GetToggleStatus()            -- 读取当前字段、模板、偏移和渲染文本
MiniBlock:RefreshToggleStatus()        -- 立即重绘（例如修改了自定义文字）
MiniBlock:ToggleStatusPanel()          -- 打开或关闭状态栏设置面板
```

占位符有 `{time}` `{uptime}` `{errors}` `{job}` `{place}` `{players}` `{version}` `{extra}`。模板为空时，`Fields` 中的条目按顺序追加为“名称 值”；模板非空时以模板为准，`Fields` 不参与。`Get` 抛错时跳过该条，不中断整条状态栏。字段开关、模板、自定义文字与位置都会保存到 settings.json；`Fields` 里的函数不能序列化，只在本次运行生效。

顶部栏是一个完整的胶囊：可见性按钮和状态区都在同一圆角背景与描边内，状态文本不会再浮在按钮外面。胶囊固定在顶部居中，不响应拖动；轻点状态区打开设置面板。设置面板包含六个字段开关、重置位置、清零报错计数和关闭；面板与状态栏一起销毁，切换语言或外观时自动关闭并在下次打开时使用新样式。从 3.10.0 或更早版本升级时，旧版拖动产生的偏移会一次性归零；之后通过 SetTogglePosition 设置的偏移会正常保留。

## 主题和配置

内置 Midnight、Ocean、Rose、Graphite；Demo 另注册 Mint。

```lua
MiniBlock:SetTheme("Ocean")
MiniBlock:SetAppearance({
    UIScale = 1.05,
    WindowWidth = 200,
    WindowMaxHeight = 420,
    ItemHeight = 34,
    Opacity = 0.08,
}, false)
local ok, err = MiniBlock:SaveSettings()
```

默认窗口宽 196、行高 34、窗口圆角 10、按钮圆角 6、内边距 8、间距 6、字号 12、标题高 36。旧配置中的窗口尺寸保留；1–3 版强制写入的 CornerRadius=0 迁移为 10。第 4 版配置中手动选择的 0 会保留。

| 配置字段 | 范围 / 作用 |
|---|---|
| UIScale | 0.65–1.5，请求缩放 |
| WindowWidth / WindowMaxHeight | 120–280 / 180–640 |
| CornerRadius / ControlRadius | 0–24 / 0–20，0 为直角 |
| ItemHeight / HeaderHeight | 24–48 / 28–56；大字号时按钮自动留足高度 |
| WindowPadding / ItemSpacing | 4–16 / 2–14 |
| TextSize | 10–18 |
| StrokeThickness / UseStroke | 0–3 / 是否显示描边 |
| Opacity | 0–0.6，背景透明度 |
| ShortcutColumns | 1–4，向下取整，实际列数受可用宽度限制 |
| ShortcutWidth / ShortcutMaxHeight | 160–560 / 100–640 |
| HoverEffects | 是否启用轻微按下反馈 |
| ReducedMotion | 关闭过渡动画与自动跑马灯 |

以上尺寸均为缩放前逻辑像素。SetAppearance 会限制有限数值到支持范围；遇到非数值、NaN、无穷大时返回 false，不部分写入同批数值配置。历史 Icon 字段不再使用。

```lua
MiniBlock:SetStylePreset("Soft") -- Soft / Compact / Square
MiniBlock:SetAppearance({
    CornerRadius=14, ControlRadius=8,
    WindowPadding=10, ItemSpacing=8, TextSize=13,
    ShortcutColumns=2, ShortcutWidth=300,
}, false)
MiniBlock:SetShortcutsCollapsed(false, false)
MiniBlock:SetShortcutPosition(24, 200, false)
MiniBlock:SaveSettings()
-- MiniBlock:ClearShortcuts() 只移除收藏，不切换功能。
```

预设只修改圆角、按钮高度、内边距、间距、字号、标题高度；不修改主题、语言、窗口位置。Demo 的 Settings / 设置 → Appearance / 外观自定义 可打开外观窗口，也可直接展开外观菜单。窗口与按钮圆角可分别通过滑块设置；拖动时预览数值，松手后应用，点击“保存设置”持久化。切换预设、重新加载或临时重置会同步配置控件。窄窗口的详情入口自动排到下一行。胶囊轨道与圆形滑钮保持其几何形状，不被直角预设压平。

主题颜色菜单提供九种颜色的六位十六进制输入：强调色、辅助强调色、窗口底色、控件底色、面板底色、描边、文字、次要文字和错误色。编辑任一颜色时保留当前其他颜色，保存为 Custom 自定义主题，点击保存设置后持久化。

RegisterTheme(name, definition) 支持 Color3 或六位 RGB 十六进制字符串；颜色字段为 accent、accentWarm、bg、bgSoft、panel、stroke、text、subtext、danger。自定义主题保存到 Config.CustomThemes。

默认配置为 MiniBlock/settings.json。LoadSettings 读取配置；SaveSettings 返回成功与错误；SetConfigPath 更换路径并创建可支持的父目录；ResetSettings 恢复默认值并保留当前路径。SetTheme、SetAppearance、SetStatusVisible、SetStatusPosition 的最后一个参数 false 表示不立即保存。临时全局显隐不持久化。

## 状态面板、通知与生命周期

```lua
MiniBlock:SetFeatureStatus("示例", true)
MiniBlock:SetStatusVisible(true)
MiniBlock:SetStatusPosition("bottom-right")
MiniBlock:Notify("提示", "操作完成", true)
MiniBlock:SetVisible(false)
MiniBlock:ToggleVisible()
MiniBlock:Destroy()
```

状态面板 按首次启用顺序排列，支持 top-left、top-right、bottom-left、bottom-right；标题可拖动。同名功能共用一条 状态面板 行；只要任一来源仍启用，该行就会保留。快捷按钮则按来源独立维护。隐藏保留控件状态，Destroy 清理全部 GUI、Scope、延迟任务和事件。

## 小尺寸文本循环滚动

当标题、功能按钮、快捷按钮、状态面板、详情标签或通知文本超出可用宽度时，自动从左向右阅读区域移动文本；起点和终点各停留约一秒，然后重复。短文本保持静止。输入框继续使用正常文本编辑，不强制滚动播放。

所有溢出标签共享一个 Heartbeat 动画连接；隐藏窗口时暂停位移，标签或所属 Scope 销毁后移除记录；没有溢出文本时断开共享连接。MarqueeSpeed 默认 28，支持通过 SetAppearance({MarqueeSpeed=28}, false) 调整到 10–80 逻辑像素/秒。

## 英文/中文面板与错误目录

默认语言 en。设置面板的 Language 项可切换 en / zh，设置随 SaveSettings 保存；历史版本配置会补齐默认值。

```lua
MiniBlock:SetLanguage("zh")
MiniBlock:SetLanguage("en", false)
```

messages 模块集中维护 UI 文案、英文/中文错误摘要与稳定错误编号。控件 NameKey、详情滑条 NameKey、菜单配置 TitleKey 引用 UI 文案键；Name 保留为 Get/Set 的稳定标识。自定义业务文字不会自动翻译，可扩展 MiniBlock.Messages[key]={en="...",zh="..."}，再用 MiniBlock:T(key) 取当前语言。

```lua
local menu = MiniBlock:Menu("Settings", {
    {Name="状态面板", NameKey="hud", Type="toggle", Status=false},
}, {TitleKey="settings"})
```

Status=false 表示该开关不加入“已启用功能”状态面板，适用于界面设置。Demo 中 状态面板 开关和自动复制开关采用该选项，避免把设置显示成功能。

错误目录分组：MiniBlock-E1xxx 为启动/模块错误，MiniBlock-E2xxx 为界面与回调错误，MiniBlock-E3xxx 为配置错误，MiniBlock-E9001 为诊断测试，MiniBlock-E9999 为未分类错误。规范格式如下，摘要跟随面板语言；Version/Time/Context/Details/Traceback 字段名固定为英文，原始异常及调用栈原样保留用于定位。

```text
[MiniBlock][ERROR][MiniBlock-E2002] Callback execution failed.
Version: 3.10.1
Time: 2026-12-06T03:00:00Z
Context: toggle.Sample
Details: original executor exception
Traceback: original call stack
```

上面的时间和异常为格式示例。消息目录本身尚未加载、或执行器缺少 readfile/loadstring 时，启动阶段使用固定英文兜底报告。

MiniBlock 捕获的控件回调、事件、延迟任务、布局和配置错误会记录历史、发出警告，默认尝试通过 setclipboard 或 toclipboard 自动复制最新报告。相同的连续错误在两秒内合并计数，防止刷屏与重复复制；历史最多保留 50 条，不自动写入磁盘。自动复制开关可在设置面板修改。未提供剪贴板接口或复制失败时保留报告，可用 GetErrors 读取；不会把复制失败再次作为错误递归报告。

```lua
MiniBlock:ReportError("MiniBlock-E9001", "my-module", "diagnostic test")
local history = MiniBlock:GetErrors() -- returns copies, formatted in current language
local ok, message = MiniBlock:CopyError() -- copy latest; false when unavailable
MiniBlock:SetAppearance({AutoCopyErrors=false})
```

该机制负责 MiniBlock 自身捕获的错误；顶部状态栏的“报错数”另外统计 LogService 中启动后出现的所有 MessageError（包括其他脚本），两者不是同一个计数，也不会互相回写。

## 可配置弹窗

设置面板可配置 Popup position、Popup size and duration。位置支持 top-left、top-right、bottom-left、bottom-right，底部弹窗向上排列。尺寸是缩放前逻辑像素；实际尺寸还会按可用屏幕空间限幅。

```lua
MiniBlock:SetNotificationLayout({
    Position="bottom-right", Width=300, Height=80, Duration=5,
})
MiniBlock:Notify("Example", "Message", true, {
    Position="top-left", Width=240, Height=64, Duration=4,
    Key="example-status",
})
```

SetNotificationLayout 接受 Position/Width/Height/Duration，也接受对应 Notification 前缀配置字段。默认右上角、宽 260、高 64、3 秒；宽支持 120–640，高支持 52–320，时长支持 0.5–60 秒。错误位置或超出范围的布局设置返回 false，整批不应用；逐条 Notify 的无效覆盖参数忽略并回退到默认配置。

Notify 第四参数可覆盖单条布局；未覆盖的通知跟随默认布局变化。相同 Key 更新现有卡片并重新计时，重复错误按错误编号复用卡片。错误通知默认使用同一套四角与尺寸配置。卡片提供关闭按钮；空间不足时移除最旧卡片；左右两侧同时有弹窗时会约束宽度，避免相互覆盖。自动复制错误报告不受通知显示开关影响。

## 代码规范与版本迁移

活动源码统一使用 MiniBlock 完整标识；诊断错误编号改为 MiniBlock-E1001 等完整前缀。业务脚本若硬编码旧缩写错误编号，应同步调整。内部工具表使用 MiniBlock.Utilities，MiniBlock.U 暂时作为兼容别名保留；新的业务示例使用完整名称。Roblox 官方 API 名称如 UIScale、Color3、UDim2 保持原样。

格式由根目录 .stylua.toml 固定：四空格缩进、双引号优先、Unix 换行、100 列目标、不压缩简单控制语句。公共 API 和配置字段保留 PascalCase，局部变量/内部函数使用 camelCase；按职责拆分模块，事件、延迟任务与动画由 Scope 管理。开发可运行：

```sh
npm exec --yes --package @johnnymorganz/stylua-bin@2.6.0 -- stylua --check MiniBlock.lua Demo.lua modules/messages.lua modules/theme.lua modules/util.lua modules/text.lua modules/status.lua modules/notify.lua modules/detail.lua modules/menu.lua tests/regression.lua
```

本版保留 SettingsVersion=4，与 3.8 已保存外观兼容。发布包不包含个人 settings.json；升级过程也不覆盖该文件。首次运行改过的源码前应销毁旧实例，防止入口返回旧版单例。

## 验证范围

入口、Demo、八个活动模块和 regression.lua 通过 luac -p 语法检查。轻量 Roblox API 模型覆盖旧版的通知四角/尺寸/容量/Key/关闭、跑马灯、切换语言、错误格式与自动复制、入口降级和 Demo 装配；同时覆盖跨菜单收藏到单窗、同名快捷按钮独立状态、重复收藏去重、折叠/展开、自适应网格与滚动、位置限幅、来源销毁保留其他收藏、外部销毁与反复重建不积累 Scope/root cleanup、同名 状态面板 所有权、实时圆角和字体、窄屏详情换行、外观预设、非法数值原子拒绝、v3 迁移和 v4 保存、详情 GetValue 同步、减少动画关闭跑马灯等检查。

3.9 回归另外覆盖：胶囊轨道/圆形手柄及直角预设保形、复选框勾选与程序设置、实际展开选择及颜色回调、单菜单只开一个列表、重复开关列表不泄漏、外部销毁列表/行/菜单释放资源、输入框标签与编辑草稿保护、GetValue 静默同步、多指按钮手势隔离、键盘激活、滑块按下/移动不提交缩放、鼠标释放及触摸身份匹配、冻结轨道几何、拖动中刷新不覆盖预览、程序 setter 取消手势、隐藏/取消/销毁不提交、连续/步进滑块、完整 Demo 装配及跨菜单收藏、主题颜色编辑保留其他字段。

模型视口为 390×844、844×390、240×320、1920×1080、100×100。模型验证不替代真实 Roblox：仍需在目标执行器运行 Demo，检查触控事件顺序、真实字体渲染、系统安全区域、嵌套滚动与文件读写。尚未完成现场运行验证。TESTING_ZH.md 提供逐项真机验收清单。
