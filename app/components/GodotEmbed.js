'use client';

import { useEffect, useRef, useCallback, useState } from 'react';

/**
 * GodotEmbed - 嵌入 Godot HTML5 导出的 play window
 * 通过 postMessage 实现双向通信：
 *   Next.js → Godot: state_sync, battle_result, reset, load_level
 *   Godot → Next.js: godot_ready, request_state, trigger_fight, enter_level
 */
export default function GodotEmbed({ state, onFight, onLevelChange }) {
  const iframeRef = useRef(null);
  const godotReady = useRef(false);
  const [gameAvailable, setGameAvailable] = useState(true);
  const [loading, setLoading] = useState(true);

  // 向 Godot iframe 发送消息
  const postToGodot = useCallback((data) => {
    if (iframeRef.current && iframeRef.current.contentWindow) {
      iframeRef.current.contentWindow.postMessage(data, '*');
    }
  }, []);

  // 同步状态到 Godot
  const syncState = useCallback(() => {
    if (!state || !godotReady.current) return;
    postToGodot({
      type: 'state_sync',
      player: state.player,
      quests: state.quests
    });
  }, [state, postToGodot]);

  // 监听来自 Godot 的消息
  useEffect(() => {
    const handleMessage = (event) => {
      const data = event.data;
      if (!data || !data.type) return;

      switch (data.type) {
        case 'godot_ready':
          godotReady.current = true;
          syncState();
          break;

        case 'request_state':
          syncState();
          break;

        case 'trigger_fight':
          if (onFight && data.questId) {
            onFight(data.questId);
          }
          break;

        case 'enter_level':
          if (onLevelChange && data.levelId) {
            onLevelChange(data.levelId);
          }
          break;

        default:
          break;
      }
    };

    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [syncState, onFight, onLevelChange]);

  // 探测 Godot 导出文件是否存在，避免 iframe 直接显示 404
  useEffect(() => {
    let cancelled = false;

    async function probeGame() {
      try {
        const response = await fetch('/godot/index.html', {
          method: 'HEAD',
          cache: 'no-store'
        });
        if (!cancelled) {
          setGameAvailable(response.ok);
        }
      } catch (_err) {
        if (!cancelled) {
          setGameAvailable(false);
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    probeGame();
    return () => {
      cancelled = true;
    };
  }, []);

  // 状态变更时自动同步
  useEffect(() => {
    syncState();
  }, [syncState]);

  if (loading) {
    return <p className="godot-hint">关卡探索资源检测中...</p>;
  }

  if (!gameAvailable) {
    return (
      <div className="notice" style={{ marginTop: '8px' }}>
        关卡探索资源未就绪：`/public/godot/index.html` 不存在。请先执行 `bash scripts/godot-export.sh` 导出 Godot Web 版本。
      </div>
    );
  }

  return (
    <div className="godot-embed">
      <iframe
        ref={iframeRef}
        src="/godot/index.html"
        title="游戏关卡探索"
        width="800"
        height="480"
        style={{
          border: '2px solid #333',
          borderRadius: '8px',
          display: 'block',
          margin: '0 auto',
          background: '#000'
        }}
        allow="autoplay; fullscreen"
        sandbox="allow-scripts allow-same-origin"
        onError={() => setGameAvailable(false)}
      />
      <p className="godot-hint">
        WASD/方向键移动 | E/Enter 与怪物交互 | 击败怪物后走向出口进入下一关
      </p>
    </div>
  );
}
