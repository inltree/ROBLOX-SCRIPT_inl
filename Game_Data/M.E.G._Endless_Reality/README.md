# M.E.G. 数据分类

- `entities.json`：NPC / 实体名称（中英）
- `items.json`：可使用物品，例如作弊医疗箱、电源箱、派对客宣传
- `objectives.json`：地图固定任务目标，例如电源箱、板条箱、钥匙卡、提灯、精致箱、机关、收音机
- `puzzles.json`：按 GameDump 的 Puzzles 文件夹识别任务主题，并提供任务内物品名，例如 `Crates|Item` = 板条箱、`Camp|ItemL` = 营地提灯、`Keycard|PowerBox` = 钥匙电源

匹配规则：模型名会去除数字后缀，并做大小写、空格、符号和单复数归一化；找不到时显示模型原名。
