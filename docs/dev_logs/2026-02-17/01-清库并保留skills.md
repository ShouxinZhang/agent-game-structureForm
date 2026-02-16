# 开发日志：清库并保留 Skills

- 时间：2026-02-17 00:48:20 +0800
- 用户请求："我已经git了目前的仓库，我打算clear仓库代码，从头开始写一个godot 2.5d 游戏，但是希望保留Skills"

## 对话与意图摘要
- 用户希望清空现有项目代码，准备从零开始重建 Godot 2.5D 游戏。
- 用户确认保留项：`skills`、`AGENTS.md`、`check_errors.sh`。
- 用户确认清理前创建本地备份分支。

## 变更清单
- 删除：除保留集外的历史项目文件与目录（Next.js/Godot 旧实现、文档、测试、配置等）。
- 保留：`.agents/skills/**`、`AGENTS.md`、`scripts/check_errors.sh`。
- 修改：`scripts/check_errors.sh`
  - 增加空仓保护：当不存在 `package.json` 时直接提示并退出 0。
  - 增加目录保护：当不存在 `app` 目录时跳过 Next.js 运行时烟雾检查。

## 风险与控制
- 风险：误删保留集。
- 控制：先创建备份分支；执行后核对并恢复了误删的 `.agents/skills` 文件。

## 验证结果
- 执行：`bash scripts/check_errors.sh`
- 结果：通过（空仓模式跳过 npm/运行时检查，退出码 0）。

## Git 锚点
- 当前分支：`backup/pre-reset-2026-02-17`
- 基线提交：`f4075e2`
- 备注：未提交本次清理变更，保留为工作区改动态。
