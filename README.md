# ROBLOX_SCRIPT

> 脚本团队: [[北海团队 (BeiHai Team)]](https://www.yhchat.com/group/homepage/711682688?userId=9237086) × [[筱菘工作室（Song Studio）]](https://www.yhchat.com/group/homepage/905604733?userId=5377447)  
> 脚本作者: inltree｜Lin  
> **[[云湖社群｜交流社群【点我加入】]](https://www.yhchat.com/group/homepage/730197213?userId=5377447)** **[[内置访问]](yunhu://chat-add?id=730197213&type=group)**  
> **[[云湖社群｜BeiHai Team【点我加入】]](https://www.yhchat.com/group/homepage/711682688?userId=9237086)** **[[内置访问]](yunhu://chat-add?id=711682688&type=group)**  
> **[[云湖社群｜Song Studio【点我加入】]](https://www.yhchat.com/group/homepage/905604733?userId=5377447)** **[[内置访问]](yunhu://chat-add?id=905604733&type=group)**

---

### 脚本加载器 (Script Loader)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/SCRIPT_LOADER.lua"))()
```

**脚本简介:** 读取 [Config/Script_Info.json](Config/Script_Info.json)，按 PlaceId 匹配脚本并在控制台打印版本、最近更新和支持列表；存在多个通道时弹出正式版 / 测试版 / 开发版选择框。

**版本:** 20261208-2

**更新记录:**

> 2025-05-06 - 支持自动加载对应脚本，控制台查看支持地图  
> 2025-06-14 - 更改命名  
> 2026-03-26 - 更改链接和命名  
> 2026-12-08 - 改为读取 Config/Script_Info.json，打印版本与更新，支持通道选择与调用传参；版本号统一为 YYYYMMDD-N
> 2026-12-08 - 加载前预载 MiniBlock，绕过旧模块缓存；输出界面/脚本/选择/加载耗时

**使用方法:** 执行后自动检测；控制台输出配置、脚本与加载耗时；出现多个通道时选择版本，20 秒未选择自动使用正式版

**携带参数:** 在最后的括号里传入表，可跳过弹窗直接指定通道或版本：

```lua
local url = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/SCRIPT_LOADER.lua"

loadstring(game:HttpGet(url))()                                   -- 自动检测，默认等 20 秒
loadstring(game:HttpGet(url))({ timeout = 10 })                   -- 弹窗 10 秒，超时正式版
loadstring(game:HttpGet(url))({ timeout = 0 })                    -- 不弹窗，直接正式版
loadstring(game:HttpGet(url))({ channel = "dev" })                -- 直接开发版
loadstring(game:HttpGet(url))({ channel = "test" })               -- 直接测试版
loadstring(game:HttpGet(url))({ version = "20261208-2" })         -- 指定版本
loadstring(game:HttpGet(url))({ default = "test", timeout = 10 }) -- 超时自动测试版
loadstring(game:HttpGet(url))({ channel = "dev", prompt = true })  -- 指定后仍弹窗
loadstring(game:HttpGet(url))("stable")                           -- 简写：只传通道
```

`channel` 支持 `stable` / `test` / `dev`，也支持 `正式版` / `测试版` / `开发版`；`version` 按 `Script_Info.json` 中登记的版本匹配；`timeout` 是弹窗等待秒数（`0` 表示不弹窗）；`default` 是超时或跳过弹窗时使用的通道；`prompt = false` 直接跳过弹窗，`prompt = true` 强制弹窗。加载完成后会把实际使用的通道和版本写入 `getgenv().INL_SCRIPT_INFO`。

**注意事项:** 版本号 `YYYYMMDD-N` 表示“日期 + 累计更新次数”，例如 `20261208-2` 代表 2026-12-08 累计第 2 次更新；JSON 里的 `update` 只保留最近一次

**配置:** `Config/Script_Info.json` 为脚本登记表；`Config/Script_Config.luau` 是旧版加载器兼容层，读取同一份 JSON

---

### M.E.G. 无尽现实 (M.E.G. Endless Reality)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/M.E.G._Endless_Reality.luau"))()
```

**脚本简介:** 高亮任务目标、实体显示和电梯传送功能

**更新记录:**

> 2025-05-06 - 更改脚本命名（未恢复更新）  
> 2025-06-14 - 更改脚本命名  
> 2025-09-13 - 恢复更新，修复错误

**使用方法:** 执行即用，配合飞行功能效果更佳

**注意事项:** 无

---

### 种植花园 (Grow a Garden)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Grow_a_Garden.luau"))()
```

**脚本简介:** 自动购买所有种子、工具、宠物和移除植物部件

**更新记录:**

> 2025-05-04 - 添加自动购买宠物和移除植物部件功能  
> 2025-05-06 - 优化自动购买功能，支持新种子和工具  
> 2025-06-14 - 更改脚本名称及内容

**使用方法:** 执行即用

**注意事项:** 无

---

### 挖掘它 (Dig it)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Dig_it.luau"))()
```

**脚本简介:** 包含复活节活动、蛋狩猎、半自动外星人、半自动里德利、危险对象移除和自动朗克斯功能

**更新记录:**

> 2025-05-03 - 添加半自动朗克斯功能  
> 2025-06-14 - 更改脚本名称，新增自动挖掘堆、自动创建堆和自动滑块功能

**使用方法:** 执行即用

**注意事项:** 无

---

### 不要按这个按钮 四 (Don't Press The Button 4)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Don't_Press_The_Button_4.luau"))()
```

**脚本简介:** 半自动化按钮！自动胜利（部分）移除伤害方块（部分）

**更新记录:**

> 2026-03-26 - 暂无更新内容！

**使用方法:** 执行即用，如何进行刷金币当刷出修玻璃地图时，使用另一个脚本多线程自动按钮！

**注意事项:** 无

---

### 自然灾害生存 (Natural Disaster Survival)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Natural_Disaster_Survival.luau"))()
```

**脚本简介:** 自动化！灾害预测！

**更新记录:**

> 2026-03-26 - 暂无更新记录（我忘记了）

**使用方法:** 执行即用

**注意事项:** 无

---

### 像素僵尸竞技场 (Pixel Zombie Arena) · 塔

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Pixel_Zombie_Arena.luau"))()
```

**脚本简介:** 自动爬塔、逐格传送、检查点/里程碑、无限跳和屏蔽雪球与风；MiniBlock 12.3.18 界面，界面配置按地图保存，关键事件用通知提示。

**更新记录:**

> 2026-12-06 - 使用 MiniBlock 链接菜单，保留 TowerX 爬塔逻辑
> 2026-12-08 - 重构代码并统一 4 空格缩进，适配 MiniBlock 12.3.18，修复完成格数、补领与重入问题

**使用方法:** 进塔后执行；单击“开始 / 暂停”开始或暂停爬塔，长按开关可收藏到快捷面板，顶部胶囊显示楼层和状态

**注意事项:** 传送类操作可能被服务端纠正，脚本收尾会自动对齐；先确认目标楼层再传送

---

### MiniBlock UI 库 (MiniBlock UI Library)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/loader/MiniBlock.luau"))()
```

**脚本简介:** 模块化浮窗 UI 库，支持开关、复选框、按钮、下拉子窗口、可视化取色、输入、滑块、标签、分隔线、按键绑定、快捷收藏、通知、确认弹窗、顶部状态栏（时间/运行时间/报错/玩家/延迟/生命/坐标/服务器信息）、WindUI 同款图片图标等。

**版本:** 12.3.18.2

**更新记录:**

> 2026-12-07 - 直连 loader、中英文文档规范命名、zh-cn、多面板与弹窗位置
> 2026-12-08 - 胶囊模块、八国语言、独立下拉/取色窗口、按游戏保存配置档案
> 2026-12-08 - 修复胶囊拆分后初始化调用空函数导致界面加载失败
> 2026-12-08 - 补齐胶囊状态栏依赖函数，修复 statusValues 空调用

**使用方法:** 加载后调用 `MiniBlock:Menu` 创建菜单；完整示例见 Demo

**注意事项:** 网页加载需要 `loadstring` 与 `game:HttpGet`；首次约 9 个请求

**文档:** [Script_UI_Library/MiniBlock](Script_UI_Library/MiniBlock/README.md)

---

**仓库简介:**
> ROBLOX-SCRIPT_inl
