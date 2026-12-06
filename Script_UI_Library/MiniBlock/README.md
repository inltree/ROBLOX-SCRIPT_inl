# MiniBlock UI Library

模块化 Roblox Luau 浮窗 UI 库。当前版本：**3.10.1**。

## 加载

```lua
local MiniBlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/MiniBlock.luau"))()
assert(MiniBlock, "MiniBlock 加载失败")
```

完整示例（Demo）：

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/inltree/ROBLOX-SCRIPT_inl/main/Script_UI_Library/MiniBlock/Demo.luau"))()
```

## 网站路径说明

- `MiniBlock.luau` 是部署入口，只做一件事：标记使用网站模块，然后加载同目录下的 `core/MiniBlock.luau`。
- 核心加载器和 8 个模块全部位于本文件夹，入口与模块都使用 `raw.githubusercontent.com` 地址，不读取本地 `MiniBlock` 目录，避免本地旧版本混用。
- 首次加载约 9 个 HTTP 请求。执行器支持 `writefile` 时，通过编译的模块会缓存到 `MiniBlock/cache/3.10.1/`；之后网络失败可回退缓存。
- 需要 `loadstring` 与 `game:HttpGet`。没有 `writefile` 时设置不会保存，但界面仍可使用。

## 快速示例

```lua
local menu = MiniBlock:Menu("示例", {
    {
        Name = "开关",
        Type = "toggle",
        Default = false,
        Callback = function(value)
            print("toggle", value)
        end,
    },
    {
        Name = "按钮",
        Type = "button",
        Callback = function()
            MiniBlock:Notify("提示", "已点击", true)
        end,
    },
})

menu:Set("开关", true)
```

顶部状态栏可显示本地时间、运行时间、控制台报错数、工作编号和地图编号：

```lua
MiniBlock:SetToggleStatus({
    Time = true,
    Uptime = true,
    Errors = true,
    Job = true,
    Place = true,
    Extra = "",
}, false)
```

## 文件结构

```text
MiniBlock/
├── MiniBlock.luau        # 网站入口
├── core/MiniBlock.luau   # 加载器
├── modules/*.luau        # messages/theme/util/text/status/notify/detail/menu
├── Demo.luau             # 完整演示
├── README.md
├── DEVELOPMENT_ZH.md
├── TESTING_ZH.md
└── CHANGELOG_3.10.1.md
```

## 相关文档

- [开发文档](DEVELOPMENT_ZH.md)
- [验收清单](TESTING_ZH.md)
- [3.10.1 变更](CHANGELOG_3.10.1.md)
