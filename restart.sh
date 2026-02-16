#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"
APP_PORT="${APP_PORT:-3010}"

if [ ! -d "node_modules" ]; then
  echo "[restart] 未检测到 node_modules，开始安装依赖..."
  npm install
fi

# Godot HTML5 导出（如果已安装 Godot）
GODOT_CMD="${GODOT_CMD:-godot}"
if command -v "$GODOT_CMD" >/dev/null 2>&1; then
  if [ -f "godot-game/project.godot" ]; then
    EXPORT_DIR="public/godot"
    FORCE_GODOT_EXPORT="${FORCE_GODOT_EXPORT:-0}"
    mkdir -p "$EXPORT_DIR"

    should_export=0
    if [ "$FORCE_GODOT_EXPORT" = "1" ]; then
      should_export=1
      echo "[restart] 检测到 FORCE_GODOT_EXPORT=1，强制导出 Godot Web"
    elif [ ! -f "$EXPORT_DIR/index.html" ] || [ ! -f "$EXPORT_DIR/index.pck" ]; then
      should_export=1
      echo "[restart] 未检测到完整 Godot Web 导出文件，执行导出"
    else
      latest_source_ts="$(find godot-game -type f \( -name '*.gd' -o -name '*.tscn' -o -name '*.tres' -o -name '*.res' -o -name '*.import' -o -name '*.godot' -o -name '*.cfg' \) -printf '%T@\n' | sort -n | tail -1)"
      export_ts="$(stat -c '%Y' "$EXPORT_DIR/index.pck")"
      needs_update="$(awk -v src="$latest_source_ts" -v out="$export_ts" 'BEGIN { if (src > out) print 1; else print 0 }')"
      if [ "$needs_update" = "1" ]; then
        should_export=1
        echo "[restart] 检测到 Godot 源码有更新，重新导出 Web"
      else
        echo "[restart] Godot 导出已是最新，跳过导出"
      fi
    fi

    if [ "$should_export" = "1" ]; then
      "$GODOT_CMD" --headless --path godot-game --import 2>/dev/null || true
      "$GODOT_CMD" --headless --path godot-game --export-release "Web" "../$EXPORT_DIR/index.html" 2>&1 || {
        echo "[restart] ⚠ Godot 导出失败，跳过（可能缺少导出模板）"
      }
    fi
  fi
else
  echo "[restart] 未检测到 Godot，跳过 play window 导出（关卡探索功能需要 Godot 4.3+）"
fi

if command -v lsof >/dev/null 2>&1; then
  PIDS="$(lsof -ti tcp:${APP_PORT} || true)"
  if [ -n "${PIDS}" ]; then
    echo "[restart] 关闭占用 ${APP_PORT} 端口的进程: ${PIDS}"
    kill ${PIDS} || true
    sleep 1
  fi
fi

echo "[restart] 启动 Next.js 开发服务（端口 ${APP_PORT}）..."
npm run dev
