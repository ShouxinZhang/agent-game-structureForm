# 06-本地安装godot并修复导出与启动异常

## 1. 用户原始请求
> help me do these

## 2. 轮次对话记录（背景/意图/LLM 思考摘要）
- 背景：页面提示 `关卡探索资源未就绪`，原因是 `public/godot/index.html` 不存在且系统缺少 Godot。
- 意图：由代理代执行安装 Godot、导出 Web 资源、重启并恢复可访问。
- 思考摘要：
  - 先在用户目录安装 Godot 4.3 与导出模板，避免系统级侵入。
  - 导出时发现场景文件 `.tscn` 子资源声明顺序导致解析错误，需要最小修复场景文件。
  - 同步清理旧的损坏 Next 进程（`Cannot find module './331.js'`）并冷启动，确保 `3010` 稳定可用。

## 3. 修改时间（精确到秒）
- 开始实施：2026-02-16 14:41:00 +0800
- 完成验证：2026-02-16 14:50:19 +0800

## 4. 文件清单（路径/操作/时间/说明）
- `godot-game/scenes/player/Player.tscn` | 修改 | 2026-02-16 14:44:59 +0800
  - `load_steps` 校正为 3。
  - 将 `sub_resource` 声明移到节点定义前，消除 SubResource 解析失败。
- `godot-game/scenes/levels/Level1.tscn` | 修改 | 2026-02-16 14:45:07 +0800
  - `load_steps` 校正为 3。
  - 将 `sub_resource` 声明提前。
- `godot-game/scenes/levels/Level2.tscn` | 修改 | 2026-02-16 14:45:16 +0800
  - `load_steps` 校正为 3。
  - 将 `sub_resource` 声明提前。
- `godot-game/scenes/levels/Level3.tscn` | 修改 | 2026-02-16 14:45:24 +0800
  - `load_steps` 校正为 3。
  - 将 `sub_resource` 声明提前。
- `godot-game/scenes/levels/Level4.tscn` | 修改 | 2026-02-16 14:45:35 +0800
  - `load_steps` 校正为 3。
  - 将 `sub_resource` 声明提前。
- `godot-game/scenes/levels/Level5.tscn` | 修改 | 2026-02-16 14:45:43 +0800
  - 将 `sub_resource` 声明提前。
- `public/godot/index.html`（及同目录导出产物）| 生成 | 2026-02-16 14:45:55 +0800
  - 成功导出 Godot Web 版本。

## 5. 变更说明（方案、影响范围、风险控制）
- 方案：
  - 用户目录安装 Godot 4.3：`~/.local/opt/godot/4.3-stable/godot`，并链接 `~/.local/bin/godot`。
  - 安装导出模板到 `~/.local/share/godot/export_templates/4.3.stable/`。
  - 修复场景文本格式后重新导出。
  - 清理损坏缓存进程与 `.next`，重新启动 `3010`。
- 影响范围：
  - 仅影响 Godot 场景文件声明顺序与本地导出产物；不影响主业务 API/战斗数值逻辑。
- 风险控制：
  - 执行质量门禁 `bash scripts/check_errors.sh`。
  - 使用 HTTP 冒烟双探测验证：`/` 与 `/godot/index.html` 均返回 200。

## 6. 验证结果（check/test/build）
- `bash scripts/check_errors.sh`：通过
  - `npm test`：3/3 通过
  - `npm run build`：通过
- Godot 导出：`bash scripts/godot-export.sh` 成功，`public/godot/index.html` 已生成。
- 启动验证：`npm run dev` 后 `http://localhost:3010/` 与 `http://localhost:3010/godot/index.html` 均返回 `200`。

## 7. Git 锚点（branch/commit/tag）
- branch: `main`
- 基线 commit: `3e9cdb4`
- tag: 无
