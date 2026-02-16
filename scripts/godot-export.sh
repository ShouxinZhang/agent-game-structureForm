#!/bin/bash
# Godot HTML5 导出脚本
# 用法: bash scripts/godot-export.sh
# 前提: 已安装 Godot 4.3+ 并添加到 PATH

set -e

GODOT_CMD="${GODOT_CMD:-godot}"
PROJECT_DIR="godot-game"
EXPORT_DIR="public/godot"

echo "=== Godot HTML5 导出 ==="

# 检查 Godot 是否可用
if ! command -v "$GODOT_CMD" &> /dev/null; then
  echo "❌ 未找到 Godot 命令: $GODOT_CMD"
  echo ""
  echo "请安装 Godot 4.3+:"
  echo "  方式一: 从 https://godotengine.org/download 下载"
  echo "  方式二: flatpak install flathub org.godotengine.Godot"
  echo "  方式三: snap install godot-4 --edge"
  echo ""
  echo "安装后设置环境变量:"
  echo "  export GODOT_CMD=/path/to/godot"
  exit 1
fi

# 确保输出目录存在
mkdir -p "$EXPORT_DIR"

echo "→ Godot 版本: $($GODOT_CMD --version 2>&1 | head -1)"
echo "→ 项目目录: $PROJECT_DIR"
echo "→ 导出目标: $EXPORT_DIR"

# 导入项目资源（首次需要）
echo "→ 导入项目资源..."
$GODOT_CMD --headless --path "$PROJECT_DIR" --import 2>&1 || true

# 导出 HTML5
echo "→ 导出 Web 版本..."
$GODOT_CMD --headless --path "$PROJECT_DIR" --export-release "Web" "../$EXPORT_DIR/index.html"

echo ""
echo "✅ 导出完成！文件位于: $EXPORT_DIR/"
echo "   启动 Next.js 开发服务器后，Godot 游戏将通过 iframe 嵌入页面。"
ls -la "$EXPORT_DIR/"
