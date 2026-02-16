#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

APP_PORT="${APP_PORT:-3010}"
GODOT_CMD="${GODOT_CMD:-godot}"
GODOT_DIR="${GODOT_DIR:-godot-game}"
EXPORT_DIR="${EXPORT_DIR:-public/godot}"
FORCE_GODOT_EXPORT="${FORCE_GODOT_EXPORT:-0}"
GODOT_WEB_PREVIEW="${GODOT_WEB_PREVIEW:-0}"

log() {
  echo "[restart] $*"
}

kill_port() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    local pids
    pids="$(lsof -ti tcp:"${port}" || true)"
    if [[ -n "$pids" ]]; then
      log "关闭占用 ${port} 端口的进程: ${pids}"
      kill ${pids} || true
      sleep 1
    fi
  elif command -v fuser >/dev/null 2>&1; then
    fuser -k "${port}/tcp" >/dev/null 2>&1 || true
  fi
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

should_export_godot() {
  if [[ "$FORCE_GODOT_EXPORT" == "1" ]]; then
    return 0
  fi

  if [[ ! -f "$EXPORT_DIR/index.html" || ! -f "$EXPORT_DIR/index.pck" ]]; then
    return 0
  fi

  local latest_source_ts
  latest_source_ts="$(find "$GODOT_DIR" -type f \( -name '*.gd' -o -name '*.tscn' -o -name '*.tres' -o -name '*.res' -o -name '*.import' -o -name '*.godot' -o -name '*.cfg' \) -printf '%T@\n' | sort -n | tail -1)"
  local export_ts
  export_ts="$(stat -c '%Y' "$EXPORT_DIR/index.pck")"

  local needs_update
  needs_update="$(awk -v src="$latest_source_ts" -v out="$export_ts" 'BEGIN { if (src > out) print 1; else print 0 }')"
  [[ "$needs_update" == "1" ]]
}

export_godot_web() {
  mkdir -p "$EXPORT_DIR"
  log "开始导出 Godot Web"
  "$GODOT_CMD" --headless --path "$GODOT_DIR" --import 2>/dev/null || true
  "$GODOT_CMD" --headless --path "$GODOT_DIR" --export-release "Web" "../$EXPORT_DIR/index.html"
  log "导出完成: $EXPORT_DIR/index.html"
}

start_web_preview() {
  kill_port "$APP_PORT"
  log "启动静态预览服务: http://127.0.0.1:${APP_PORT}"

  if has_cmd python3; then
    (cd "$EXPORT_DIR" && python3 -m http.server "$APP_PORT")
    return
  fi

  if has_cmd npx; then
    npx serve "$EXPORT_DIR" -l "$APP_PORT"
    return
  fi

  log "未找到 python3 或 npx，无法启动静态服务"
  exit 1
}

start_nextjs() {
  if [[ ! -d node_modules ]]; then
    log "未检测到 node_modules，开始安装依赖..."
    npm install
  fi

  kill_port "$APP_PORT"
  log "启动 Next.js 开发服务（端口 ${APP_PORT}）..."
  npm run dev
}

start_godot_editor() {
  if ! has_cmd "$GODOT_CMD"; then
    log "未检测到 Godot 命令: $GODOT_CMD"
    log "请安装 Godot 4.x，或设置 GODOT_CMD 指向可执行文件"
    exit 1
  fi

  log "启动 Godot 项目: ${GODOT_DIR}/project.godot"
  "$GODOT_CMD" --path "$GODOT_DIR"
}

main() {
  if [[ -f package.json ]]; then
    if [[ -f "$GODOT_DIR/project.godot" ]] && has_cmd "$GODOT_CMD"; then
      if should_export_godot; then
        export_godot_web || log "⚠ Godot Web 导出失败，继续启动 Next.js"
      else
        log "Godot Web 导出已是最新，跳过导出"
      fi
    fi
    start_nextjs
    return
  fi

  if [[ -f "$GODOT_DIR/project.godot" ]]; then
    if [[ "$GODOT_WEB_PREVIEW" == "1" ]]; then
      if ! has_cmd "$GODOT_CMD"; then
        log "GODOT_WEB_PREVIEW=1 需要可用的 Godot 命令"
        exit 1
      fi
      export_godot_web
      start_web_preview
      return
    fi
    start_godot_editor
    return
  fi

  log "未检测到可启动项目（缺少 package.json 与 ${GODOT_DIR}/project.godot）"
  exit 1
}

main "$@"
