# 开发日志：修复 Godot 黑屏启动错误

- 时间：2026-02-17 01:05:41 +0800
- 用户请求："为什么一片黑屏呢？"

## 对话与意图摘要
- 用户反馈运行窗口灰黑屏，游戏内容未显示。
- 目标是定位根因并修复可运行性，而非仅解释原因。

## 诊断过程
1. 读取主场景与主脚本，确认 `Main.tscn` 仅挂载 `Main.gd`。
2. 使用命令：`godot --headless --path godot-game --quit --verbose` 抓取启动错误。
3. 日志显示核心错误：
   - `Could not find type "Player"/"Level1"/"HUD"/"Enemy"`
   - 以及 `Warning treated as error` 导致脚本编译失败。
4. 结论：主脚本编译失败后场景空跑，表现为黑屏。

## 变更清单
- 修改：`godot-game/scripts/core/Main.gd`
  - 去除对脚本类注册顺序的强依赖（改为 `preload` 脚本并实例化）。
  - 将自定义强类型引用替换为基础节点类型，避免类型解析失败。
  - 修复 `value` 的类型推断问题。
- 修改：`godot-game/scripts/enemies/Enemy.gd`
  - `target` 类型改为 `Node2D`，降低编译时耦合。
  - 伤害计算改为显式 `int`（`maxi`），避免 Variant 推断警告升级为错误。
- 修改：`godot-game/scripts/levels/Level1.gd`
  - 传送门玩家判断改为 `group` 识别，避免直接引用 `Player` 类型。
- 修改：`godot-game/scripts/player/Player.gd`
  - 玩家加入 `player` group。
  - 伤害计算改为显式 `int`（`maxi`）。

## 验证结果
- 启动日志复测：`godot --headless --path godot-game --quit --verbose`
  - 结果：无 SCRIPT ERROR，编译通过。
- 质量门禁：`bash scripts/check_errors.sh`
  - 结果：通过（空仓模式按预期跳过 npm/运行时检查）。

## Git 锚点
- 当前分支：`backup/pre-reset-2026-02-17`
- 基线提交：`6bd9746`
- 工作区状态：包含本次脚本修复与历史未提交项
- 备注：本轮未提交 commit。
