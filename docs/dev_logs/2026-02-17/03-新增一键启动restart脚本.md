# 开发日志：新增一键启动 restart 脚本

- 时间：2026-02-17 01:01:34 +0800
- 用户请求："我需要一个restart.sh, 一键启动"

## 对话与意图摘要
- 用户希望提供可直接使用的一键启动脚本。
- 仓库当前无 `restart.sh`，且处于清理后的轻量状态（无 `package.json`，有 `godot-game/project.godot`）。
- 目标是让脚本在不同仓库状态下都可启动：Web+Next 模式与纯 Godot 模式。

## 变更清单
- 新增：`restart.sh`
  - 自适应启动策略：
    - 存在 `package.json` 时：优先尝试 Godot Web 导出（可跳过），再启动 `npm run dev`。
    - 不存在 `package.json` 且存在 `godot-game/project.godot` 时：默认启动 Godot 编辑器。
    - 可选 `GODOT_WEB_PREVIEW=1`：导出 Web 后启动静态预览服务。
  - 支持端口清理、Godot 命令探测、导出增量判断。
  - 支持环境变量：`APP_PORT`、`GODOT_CMD`、`GODOT_DIR`、`EXPORT_DIR`、`FORCE_GODOT_EXPORT`、`GODOT_WEB_PREVIEW`。

## 方案与影响范围
- 方案：在单脚本内做运行环境探测，避免用户手动切换多命令。
- 影响范围：仅新增启动脚本，不改动现有业务代码与工程结构。
- 风险控制：
  - 若无 Godot 可执行文件，脚本会给出明确提示并退出。
  - 若无 Python3/NPX，静态预览会明确报错提示。

## 验证结果
- 执行：`chmod +x restart.sh`
- 执行：`bash scripts/check_errors.sh`
- 结果：通过（当前仓库为空仓模式，按预期跳过 npm/运行时检查）。

## Git 锚点
- 当前分支：`backup/pre-reset-2026-02-17`
- 基线提交：`6bd9746`
- 工作区状态：`?? restart.sh`（以及历史未提交项）
- 备注：本轮未提交 commit。
