# 03 - Godot Play Window 关卡探索集成

- **用户提示**: 目前的关卡还缺乏具体的play window, 能否用godot制作呢？
- **时间戳**: 2026-02-16T12:00:00Z
- **方案选择**: Godot HTML5 + iframe 嵌入（保留 Next.js 架构）

## 修改文件清单

### 新增文件

| 文件 | 说明 |
|------|------|
| `godot-game/project.godot` | Godot 4.3 项目配置（800x480, GL Compatibility, 输入映射） |
| `godot-game/export_presets.cfg` | Web HTML5 导出预设 |
| `godot-game/scenes/Main.tscn` | 主场景：关卡容器 + 摄像机 + UI 层 |
| `godot-game/scenes/player/Player.tscn` | 玩家角色：CharacterBody2D + 碰撞 + 交互区域 |
| `godot-game/scenes/ui/HUD.tscn` | HUD：角色信息栏 + 任务弹窗 |
| `godot-game/scenes/levels/Level1.tscn` | 关卡1：青石村（尸狼） |
| `godot-game/scenes/levels/Level2.tscn` | 关卡2：破庙（狐魅） |
| `godot-game/scenes/levels/Level3.tscn` | 关卡3：黑风寨（黑风妖将） |
| `godot-game/scenes/levels/Level4.tscn` | 关卡4：寒潭（寒潭蛟） |
| `godot-game/scenes/levels/Level5.tscn` | 关卡5：幽都妖殿（幽都妖王） |
| `godot-game/scripts/WebBridge.gd` | Autoload: Godot ↔ JS postMessage 双向通信 |
| `godot-game/scripts/GameState.gd` | Autoload: 关卡数据管理 |
| `godot-game/scripts/Main.gd` | 主控制器：关卡加载、玩家实例化 |
| `godot-game/scripts/Player.gd` | 玩家移动 + 交互检测 |
| `godot-game/scripts/LevelBase.gd` | 关卡基类：怪物/出口交互 |
| `godot-game/scripts/HUD.gd` | HUD 控制：状态显示 + 任务弹窗 |
| `app/components/GodotEmbed.js` | React 组件：iframe 嵌入 + postMessage 桥接 |
| `scripts/godot-export.sh` | Godot HTML5 一键导出脚本 |
| `docs/godot-integration.md` | 集成架构文档 |
| `public/godot/.gitkeep` | 导出目标目录占位 |

### 修改文件

| 文件 | 变更 |
|------|------|
| `app/page.js` | 引入 GodotEmbed 组件，在主角面板上方添加关卡探索区域 |
| `app/globals.css` | 添加 `.godot-embed` 和 `.godot-hint` 样式 |
| `.gitignore` | 添加 Godot 构建产物忽略规则 |

## 技术架构

```
Next.js 前端
  ├── GodotEmbed (iframe)
  │     └── Godot HTML5 (WebAssembly)
  │           ├── 关卡场景探索（WASD 移动）
  │           ├── 怪物交互触发 → postMessage → Next.js
  │           └── Web Bridge (Autoload) 管理通信
  └── 原有 React UI（主角面板、任务列表、战斗日志）
```

- Godot 只负责可视化探索，不做战斗计算
- 战斗逻辑 source of truth 仍在 Next.js `game-engine.js`

## 验证结果

- `npm test`: 3/3 通过
- `npm run build`: 编译成功，无错误
- Godot 项目为纯文件结构，需安装 Godot 4.3+ 后导出 HTML5
