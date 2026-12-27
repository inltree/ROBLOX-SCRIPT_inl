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

**脚本简介:** 读取 [Config/Script_Config.json](Config/Script_Config.json)，按 placeIds / universeId 匹配脚本并打印版本与更新；同宇宙子地图自动复用主脚本，匹配不到时回退通用脚本；默认正式版。

**版本:** 20261208-6

**更新记录:**

> 2025-05-06 - 支持自动加载对应脚本，控制台查看支持地图  
> 2025-06-14 - 更改命名  
> 2026-03-26 - 更改链接和命名  
> 2026-12-08 - 改为读取 Config/Script_Config.json，打印版本与更新，支持通道选择与调用传参；版本号统一为 YYYYMMDD-N
> 2026-12-08 - 加载前预载 MiniBlock，绕过旧模块缓存；输出界面/脚本/加载耗时
> 2026-12-08 - 移除自建通道选择框，默认正式版，通道由启动参数指定
> 2026-12-08 - 合并为单一 Config/Script_Config.json，移除旧 Script_Config.luau 兼容
> 2026-12-08 - 支持 placeIds 多地图、universeId 同宇宙子地图与通用回退匹配
> 2026-12-08 - 未匹配地图先列出支持列表，再加载通用脚本

**使用方法:** 执行后自动检测；控制台输出配置、脚本与加载耗时；默认加载正式版，测试/开发版用参数指定

**携带参数:** 在最后的括号里传入表，指定通道或版本：

```lua
local url = "https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/SCRIPT_LOADER.lua"

loadstring(game:HttpGet(url))()                            -- 自动检测，默认正式版
loadstring(game:HttpGet(url))({ channel = "dev" })         -- 开发版
loadstring(game:HttpGet(url))({ channel = "test" })        -- 测试版
loadstring(game:HttpGet(url))({ version = "20261208-2" })  -- 按版本匹配
loadstring(game:HttpGet(url))("stable")                    -- 简写：只传通道
```

`channel` 支持 `stable` / `test` / `dev`，也支持 `正式版` / `测试版` / `开发版`；`version` 按 `Script_Config.json` 中登记的版本匹配。不传参数时直接加载正式版，不再弹选择框。加载完成后会把实际使用的通道和版本写入 `getgenv().INL_SCRIPT_INFO`。

**注意事项:** 版本号 `YYYYMMDD-N` 表示“日期 + 累计更新次数”，例如 `20261208-2` 代表 2026-12-08 累计第 2 次更新；JSON 里的 `update` 只保留最近一次

**配置:** `Config/Script_Config.json` 是唯一的脚本登记表，包含 `placeIds`、`universeId`、版本、最近更新、作者与通道地址。匹配优先级：`placeIds` 精确匹配（专用条目优先）> `universeId` 同宇宙 > 未写 ID 的通用条目 > 默认脚本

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

**脚本简介:** MiniBlock 界面；自动滑块/挖掘/矿堆、岛屿传送、远程商店购买铲子、自动出售，远程事件与函数分类并剔除无用项

**更新记录:**

> 2025-05-03 - 添加半自动朗克斯功能  
> 2025-06-14 - 更改脚本名称，新增自动挖掘堆、自动创建堆和自动滑块功能
> 2026-12-08 - 改用 MiniBlock，新增岛屿传送/远程商店/自动出售，远程分类并剔除无用项

**使用方法:** 执行即用；远程面板可先在“远程参数”填入 JSON 再点对应按钮

**注意事项:** 远程调用多为服务端校验，失败会在通知和控制台显示；自动功能建议先在低风险场景测试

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

### 像素僵尸竞技场 (Pixel Zombie Arena) · 隐藏更新预览

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Pixel_Zombie_Arena_Hidden_Preview.luau"))()
```

**脚本简介:** 本地客户端提前预览 23-12 隐藏更新内容：Season 4 Wolf Moon、Wolf Crate、狼星蛋、Werewolf / Voidweaver、Nyx 公会 Boss 与 Void 公会商店、Save the Sheep! 牧场、ShelterDecor 庇护所装饰、圣诞礼塔与节日箱；支持时间线切换、打开原版隐藏界面、DevPanel 辅助和直接调用地图共享源码模块。

**界面:** MiniBlock 12.3.18.2，自动从 GitHub 网络拉取。

**更新记录:**

> 2026-12-24 - 新增隐藏更新内容预览脚本，MiniBlock 改由 GitHub 网络拉取

**使用方法:** 在营地执行；点击「一键显示全部（12/25 虚空周+圣诞礼塔）」或展开时间线 / 原版界面 / 数据预览 / 地图共享源码调用

**注意事项:** 仅影响本地客户端显示与模块调用；购买、开箱发奖、进入未开放副本等仍由服务端校验

---

### 像素僵尸竞技场 (Pixel Zombie Arena) · 塔

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Game_Script/Pixel_Zombie_Arena.luau"))()
```

**脚本简介:** 自动爬塔、逐格传送、检查点/里程碑、无限跳和屏蔽雪球与风；适配 26-12 Jump Playground 行式地图与无尽/困难塔，捕捉服务端 TowerWarp/TowerBest/TowerGift/TowerLost 与客户端上传 TowerLand/ClientState/TowerPath/TowerCheckpoint，按服务端状态校对；MiniBlock 网络优先界面，界面配置按地图保存，关键事件用通知提示。

**更新记录:**

> 2026-12-06 - 使用 MiniBlock 链接菜单，保留 TowerX 爬塔逻辑
> 2026-12-08 - 重构代码并统一 4 空格缩进，适配 MiniBlock 12.3.18，修复完成格数、补领与重入问题
> 2026-12-08 - 服务端 TowerWarp 原生应用与持续校验，异常时以服务端位置为准
> 2026-12-08 - 塔顶改用排行榜最高层与地图行数推断，移除 400 兜底
> 2026-12-08 - 修正塔顶误读其它排行榜，仅使用 tower/towerHard 数据
> 2026-12-08 - 按无尽跑酷处理，topStep 不再作为硬上限
> 2026-12-28 - 适配 26-12：Jump Playground 行式地图、Platformer.stickX 输入改动；捕捉服务端下发与客户端上传并持续校对；MiniBlock 改为 GitHub 网络优先
> 2026-12-28 - 逐步确认 TowerLand/ClientState 落地状态，补充移动平台落点
> 2026-12-28 - 新增屏蔽游戏震动（碎冰平台 crack / 里程碑 notify），MiniBlock 仅保留 GitHub 重试
> 2026-12-28 - 进入塔时读取服务端初始 step/best/gifts，按落点坐标严格确认每层 TowerLand，TowerBest/Gift 确认服务端进度
> 2026-12-28 - 服务端 TowerWarp 纠正时立即回退到服务端位置并停止，手动同步按钮强制回退服务端坐标
> 2026-12-28 - 按源码保留 TowerLost 自动回 TowerPath，不再拦截或替换远程对象；改用只读 namecall 捕捉上传
> 2026-12-28 - 默认改为真实按键移动（Platformer 物理正常速度跳跃），替代逐格瞬移；瞬移仅保留给手动传送
> 2026-12-28 - 自动爬塔改为顺滑平移：按 240px/s 逐帧移动到下一层，落地由游戏原逻辑上传 TowerLand
> 2026-12-28 - 界面创建失败时自动在游戏主线程重试，修复缺少 Instance/Plugin capability 报错

**使用方法:** 进塔后执行；单击“开始 / 暂停”开始或暂停爬塔，长按开关可收藏到快捷面板，顶部胶囊显示本地/服务端/偏差/上传/状态

**注意事项:** 传送类操作可能被服务端纠正，脚本会以 TowerWarp 等下发数据为准并自动对齐；先确认目标楼层再传送

**战斗地图:** PlaceId `134888121143501` 加载 [Pixel_Zombie_Arena_Battle.luau](Game_Script/Pixel_Zombie_Arena_Battle.luau)，提供墙体无碰撞、镜头越过边界跟随；碰撞与位置仍可能被服务端纠正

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
