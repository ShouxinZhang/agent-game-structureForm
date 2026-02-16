#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ ! -f "package.json" ]; then
	echo "[check] package.json 不存在，当前为清理后的空仓状态，跳过 npm/运行时检查"
	exit 0
fi

SMOKE_PORT="${SMOKE_PORT:-3110}"
SMOKE_HOST="${SMOKE_HOST:-127.0.0.1}"
SMOKE_BASE_URL="http://${SMOKE_HOST}:${SMOKE_PORT}"
SERVER_PID=""

cleanup() {
	if [ -n "$SERVER_PID" ] && kill -0 "$SERVER_PID" >/dev/null 2>&1; then
		kill "$SERVER_PID" >/dev/null 2>&1 || true
		wait "$SERVER_PID" 2>/dev/null || true
	fi
}
trap cleanup EXIT

echo "[check] npm test"
npm test

echo "[check] npm run build"
npm run build

if [ ! -d "app" ]; then
	echo "[check] app 目录不存在，跳过 Next.js 运行时烟雾检查"
	exit 0
fi

if command -v fuser >/dev/null 2>&1; then
	fuser -k "${SMOKE_PORT}/tcp" >/dev/null 2>&1 || true
fi

echo "[check] runtime smoke: start next on ${SMOKE_BASE_URL}"
npx next start -p "$SMOKE_PORT" > /tmp/agent_game_check_start.log 2>&1 &
SERVER_PID="$!"

for i in $(seq 1 30); do
	if curl -fsS "$SMOKE_BASE_URL" >/dev/null 2>&1; then
		break
	fi
	if ! kill -0 "$SERVER_PID" >/dev/null 2>&1; then
		echo "[check] ❌ next start 进程提前退出"
		cat /tmp/agent_game_check_start.log || true
		exit 1
	fi
	sleep 1
	if [ "$i" -eq 30 ]; then
		echo "[check] ❌ 等待服务启动超时: $SMOKE_BASE_URL"
		cat /tmp/agent_game_check_start.log || true
		exit 1
	fi
done

echo "[check] runtime smoke: GET /"
curl -fsS "$SMOKE_BASE_URL" >/dev/null

echo "[check] runtime smoke: GET /api/game/state"
STATE_JSON="$(curl -fsS "$SMOKE_BASE_URL/api/game/state")"
if ! grep -q '"player"' <<< "$STATE_JSON"; then
	echo "[check] ❌ /api/game/state 返回异常（缺少 player 字段）"
	echo "$STATE_JSON"
	exit 1
fi

echo "[check] runtime smoke: HEAD /godot/index.html"
curl -fsSI "$SMOKE_BASE_URL/godot/index.html" >/dev/null

echo "[check] runtime smoke: HEAD /godot/index.pck"
curl -fsSI "$SMOKE_BASE_URL/godot/index.pck" >/dev/null

echo "[check] ✅ all checks passed"
