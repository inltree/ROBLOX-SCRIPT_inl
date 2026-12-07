# MiniBlock 12.3.11.1 预览与验收

## 加载报告

- [ ] 成功加载后控制台只有一条 `[MiniBlock] ...` 报告，包含版本、来源、模块数、缓存数和耗时。
- [ ] `MiniBlock.LoadStats.Modules == 8`、`Total == 8`，`Entry` 与实际 local/web 一致。
- [ ] 故意破坏一个模块后加载失败，错误报告自动出现在剪贴板。
- [ ] 文本分隔统一为 ` · `，没有多余双空格或缩进。

## 启动

把完整 MiniBlock 目录放在执行器可读取的工作区，运行 `MiniBlock/Demo.lua`。Demo 会按源码 `VERSION` 自动替换仍在运行的旧版本实例。

```lua
local environment = type(getgenv) == "function" and getgenv() or _G
if environment.MiniBlock then
    environment.MiniBlock:Destroy()
end
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

网页 Demo：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

Demo 只有三个顶层菜单：Showcase、Settings、Utilities。启动仅展开 Showcase；Settings 的 Behavior / Colors / Status bar 与 Utilities 的 Notifications / Diagnostics 按需在子菜单中创建。

## 控件

- [ ] 开关：点击整行或滑钮，圆形滑钮切换、轨道变色，只触发一次回调。
- [ ] 长按开关约半秒：创建快捷按钮，长按本身不切换状态。
- [ ] 复选框：勾选标记与回调同步，程序 `Set` 也能更新。
- [ ] 下拉：展开列表，点击具体项才提交；再次点击收起。
- [ ] 颜色：展开色块列表，回调返回 Color3；支持自定义颜色输入。
- [ ] 输入：回车提交；聚焦时切换主题/语言不替换正在编辑的草稿。
- [ ] 按钮与子菜单：按钮执行回调；子菜单可拖动、折叠、滚动。
- [ ] 第一次点击子菜单行创建并展开子窗口；第二次点击隐藏子窗口；第三次点击重新显示。
- [ ] 展开子菜单后折叠父菜单，子菜单立即隐藏且列表/详情关闭；重新展开父菜单后点击子菜单行可以恢复。
- [ ] 复选框勾号从左侧裁切展开，样式接近 Tora，不再是文字对勾。
- [ ] 详情滑块：实时、步进、松手提交三种都只按预期触发。

## 图标

- [ ] Showcase / Settings / Utilities 标题左侧显示图标。
- [ ] 各控件左侧显示对应图标，且不遮挡状态文字或按钮。
- [ ] 通知标题带 `lucide:bell` 图标。
- [ ] `MiniBlock:RegisterIcon("brand", "▰")` 后使用 `Icon = "brand"` 能显示自定义字形。
- [ ] 未知图标名不会显示乱码或问号。

## 布局与外观

- [ ] Settings → Layout 可调缩放、窗口/按钮圆角、宽高、行高、间距、字号；松手才应用。
- [ ] Settings → Surface 可调透明度、描边、文字滚动速度。
- [ ] Settings → Shortcut layout 可调列数、面板宽度和最大高度。
- [ ] 外观变化后菜单、详情、通知和顶部胶囊同步刷新。
- [ ] 窄屏下窗口不超出屏幕，详情入口自动换行。
- [ ] 首次启动时 Showcase、Settings、Utilities 的初始窗口互不重叠；已保存位置优先。

## 主题与行为

- [ ] Settings → Theme 切换内置主题；Mint 与自定义主题可用。
- [ ] Settings → Colors 修改单个颜色不会重置其他颜色；保存后重载仍在。
- [ ] Settings → Behavior 可开关状态面板、通知、描边、减少动态、按下反馈、自动复制错误。
- [ ] 关闭“按下反馈”后按钮不再闪烁。
- [ ] 切换中文/英文后，菜单标题、子菜单标题与控件文案同步更新。

## 顶部状态栏

- [ ] 顶部胶囊是一个整体：按钮和状态文字在同一圆角背景内，文字不在按钮外面。
- [ ] 胶囊默认在顶部居中；按住按钮或状态区拖动可移动，轻点不会误移，松手后位置保存。
- [ ] 状态区显示本地时间、运行时间和错误数，并每秒更新。
- [ ] 制造控制台错误后错误数增加；胶囊设置子窗口可清零。
- [ ] 点击胶囊状态区打开完整设置：语言、主题、保存/重载/默认配置、全部状态字段、复制玩家信息、重置位置和关闭都可用。
- [ ] 打开玩家、延迟、生命、坐标、账号年龄开关后，胶囊状态随之显示；复制玩家信息写入剪贴板。
- [ ] Settings → Status bar 可开关工作编号、地图编号、玩家数，并输入模板与自定义文字。
- [ ] 模板 `{time} · E{errors} · {job}` 优先于字段开关；清空模板恢复字段显示。
- [ ] 字段全关时保留细小设置入口；点“重置默认位置”回到顶部居中。

## 快捷、通知与生命周期

- [ ] Showcase 长按收藏后，Utilities → Pin examples 能创建同一快捷按钮。
- [ ] 快捷按钮与原开关同步；长按快捷按钮只移除收藏。
- [ ] 两个菜单的收藏汇总到同一快捷面板，按钮多时滚动、窄屏自动减列。
- [ ] 连续收藏超过一屏后，新快捷按钮自动滚到可见位置；收藏总数不受限制。
- [ ] 按钮、复选框、输入等非 toggle 控件不能收藏；同一个 toggle 只生成一个快捷按钮。
- [ ] Utilities → Notifications：四角、同一 Key 更新、容量、长文字预览正常。
- [ ] Utilities → Diagnostics：生成诊断错误、读取错误数、复制最近错误正常。
- [ ] 临时窗口可创建并销毁；隐藏两秒后自动恢复；销毁界面无残留窗口。

## GitHub 网页部署

- [ ] 入口 `loadstring(game:HttpGet(".../MiniBlock/loader/MiniBlock.luau"))()` 能正常出现界面。
- [ ] `Install.luau` 写入 `MiniBlock/MiniBlock.lua` 与 `MiniBlock/modules/*.lua`，断网可启动。
- [ ] 删除一个本地模块后，loader 忽略不完整本地集，整体从网络读取 8 个模块，不混用版本。
- [ ] 无完整本地模块且断网时报告 `MiniBlock-E1002`，不会混用部分本地模块。
- [ ] 网页 Demo 地址能打开完整演示。
- [ ] Demo 使用网络入口；修改本地 `Delta/Workspace/MiniBlock` 不影响本次运行。

## 自动检查

```sh
lua tests/regression.lua
```

在开发副本目录运行；网页部署目录不包含测试脚本。检查使用轻量 Roblox API 模型，不能证明真实执行器中的触控手感、字体回退和文件权限；上述真机步骤仍需在 Roblox 中验收。
