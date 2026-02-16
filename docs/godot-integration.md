# Godot Play Window 集成指南

## 概述

本项目使用 Godot 4.3+ 制作关卡探索的 play window，通过 HTML5 导出后以 iframe 嵌入到 Next.js 前端页面中。

## 架构

```
                    ┌─────────────────────┐
                    │    Next.js 前端       │
                    │  ┌───────────────┐   │
                    │  │ GodotEmbed    │   │
                    │  │ (iframe)       │   │
                    │  │  ┌──────────┐ │   │
                    │  │  │ Godot    │ │   │
                    │  │  │ HTML5    │ │   │ ← postMessage 双向通信
                    │  │  └──────────┘ │   │
                    │  └───────────────┘   │
                    │                      │
                    │  ┌───────────────┐   │
                    │  │ 主角面板/任务  │   │ ← 原有 React UI
                    │  └───────────────┘   │
                    └──────────┬───────────┘
                               │ fetch
                    ┌──────────▼───────────┐
                    │   Next.js API 路由    │
                    │  /api/game/*         │
                    └─────────────────────┘
```

## 通信协议 (postMessage)

### Next.js → Godot

| type | 数据 | 说明 |
|------|------|------|
| `state_sync` | `{ player, quests }` | 同步玩家状态和任务状态 |
| `battle_result` | `{ result: { win, log } }` | 战斗结果回传 |
| `reset` | `{}` | 游戏重置 |
| `load_level` | `{ levelId }` | 切换到指定关卡 |

### Godot → Next.js

| type | 数据 | 说明 |
|------|------|------|
| `godot_ready` | `{}` | Godot 场景加载完毕 |
| `request_state` | `{}` | 请求最新状态 |
| `trigger_fight` | `{ questId }` | 玩家触发战斗 |
| `enter_level` | `{ levelId }` | 玩家进入新关卡 |

## 关卡场景说明

| 关卡 | 场景名 | 主题 | 怪物 | 环境色调 |
|------|--------|------|------|---------|
| 1 | Level1 | 青石村 | 尸狼 | 深绿 |
| 2 | Level2 | 破庙 | 狐魅 | 暗紫 |
| 3 | Level3 | 黑风寨 | 黑风妖将 | 棕绿 |
| 4 | Level4 | 寒潭 | 寒潭蛟 | 深蓝 |
| 5 | Level5 | 幽都妖殿 | 幽都妖王 | 暗黑红 |

## 操作方式

- **WASD / 方向键**: 移动角色
- **E / Enter**: 与怪物或出口交互
- 击败怪物后，走向右侧出口进入下一关

## 安装 & 导出

### 1. 安装 Godot 4.3+

```bash
# Ubuntu/Debian (Flatpak)
flatpak install flathub org.godotengine.Godot

# 或直接下载
# https://godotengine.org/download
```

### 2. 用 Godot 编辑器打开项目

```bash
godot --path godot-game --editor
```

### 3. 安装 Web 导出模板

在 Godot 编辑器中: `Editor → Manage Export Templates → Download and Install`

### 4. 导出 HTML5

```bash
# 自动导出脚本
bash scripts/godot-export.sh

# 或手动: 在编辑器中 Project → Export → Web → Export Project
# 导出到 public/godot/index.html
```

### 5. 启动开发服务器

```bash
npm run dev
```

访问 http://localhost:3000，play window 将嵌入在页面中。

## 项目结构

```
godot-game/
├── project.godot          # Godot 项目配置
├── export_presets.cfg      # 导出预设
├── scenes/
│   ├── Main.tscn           # 主场景（关卡管理器）
│   ├── levels/
│   │   ├── Level1.tscn     # 青石村
│   │   ├── Level2.tscn     # 破庙
│   │   ├── Level3.tscn     # 黑风寨
│   │   ├── Level4.tscn     # 寒潭
│   │   └── Level5.tscn     # 幽都妖殿
│   ├── player/
│   │   └── Player.tscn     # 玩家角色
│   └── ui/
│       └── HUD.tscn        # 头部信息 + 任务弹窗
├── scripts/
│   ├── Main.gd             # 主控制器
│   ├── Player.gd           # 玩家移动 + 交互
│   ├── LevelBase.gd        # 关卡基类
│   ├── HUD.gd              # HUD 控制器
│   ├── WebBridge.gd        # JS 通信桥接 (Autoload)
│   └── GameState.gd        # 游戏状态管理 (Autoload)
└── assets/                 # 素材资源（待添加）
```

## 开发注意事项

- Godot 端**不做战斗计算**，战斗逻辑仍由 Next.js 的 `game-engine.js` 处理
- Godot 仅负责场景探索的可视化呈现和用户交互触发
- 状态的真实来源 (source of truth) 始终是 Next.js 后端
- 非 Web 环境运行 Godot 时，会使用 `WebBridge.gd` 中的 mock 数据
