'use client';

import { useEffect, useState } from 'react';
import GodotEmbed from './components/GodotEmbed';

async function request(path, options = {}) {
  const response = await fetch(path, {
    method: options.method ?? 'GET',
    headers: {
      'Content-Type': 'application/json'
    },
    body: options.body ? JSON.stringify(options.body) : undefined
  });

  const payload = await response.json();
  if (!response.ok) {
    throw new Error(payload.error ?? '请求失败');
  }
  return payload;
}

export default function HomePage() {
  const [state, setState] = useState(null);
  const [logs, setLogs] = useState([]);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const loadState = async () => {
    try {
      setError('');
      const payload = await request('/api/game/state');
      setState(payload);
    } catch (err) {
      setError(err.message);
    }
  };

  useEffect(() => {
    loadState();
  }, []);

  const handleFight = async (questId) => {
    try {
      setBusy(true);
      setError('');
      const payload = await request('/api/game/fight', {
        method: 'POST',
        body: { questId }
      });
      setState(payload.state);
      setLogs(payload.battle.log);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleToggleCheat = async () => {
    if (!state) {
      return;
    }
    try {
      setBusy(true);
      setError('');
      const payload = await request('/api/game/cheat', {
        method: 'POST',
        body: {
          enabled: !state.player.cheatEnabled
        }
      });
      setState(payload.state);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleReset = async () => {
    try {
      setBusy(true);
      setError('');
      const payload = await request('/api/game/reset', {
        method: 'POST'
      });
      setState(payload.state);
      setLogs([]);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  if (!state) {
    return (
      <main>
        <div className="header">
          <h1>重生游戏世界：我有升级系统</h1>
          <p>正在连接江湖天机阁...</p>
        </div>
        {error ? <p className="notice">{error}</p> : null}
      </main>
    );
  }

  const { player, quests, world } = state;

  return (
    <main>
      <div className="header">
        <h1>重生游戏世界：我有升级系统</h1>
        <p>{world.intro}</p>
      </div>

      <section className="card" style={{ marginBottom: '16px' }}>
        <h2>关卡探索</h2>
        <GodotEmbed
          state={state}
          onFight={handleFight}
          onLevelChange={(levelId) => {
            console.log('进入关卡:', levelId);
          }}
        />
      </section>

      <div className="grid">
        <section className="card">
          <h2>主角面板</h2>
          <dl className="kv">
            <dt>姓名</dt>
            <dd>{player.name}</dd>
            <dt>等级</dt>
            <dd>{player.level}</dd>
            <dt>经验</dt>
            <dd>
              {player.exp}/{player.nextLevelExp}
            </dd>
            <dt>生命</dt>
            <dd>{player.maxHp}</dd>
            <dt>攻击</dt>
            <dd>{player.attack}</dd>
            <dt>防御</dt>
            <dd>{player.defense}</dd>
            <dt>金钱</dt>
            <dd>{player.gold}</dd>
            <dt>作弊系统</dt>
            <dd>{player.cheatEnabled ? `已激活 x${player.cheatMultiplier}` : '已关闭'}</dd>
          </dl>

          <div style={{ display: 'flex', gap: '8px', marginTop: '12px' }}>
            <button className="btn-sub" disabled={busy} onClick={handleToggleCheat}>
              {player.cheatEnabled ? '关闭作弊系统' : '开启作弊系统'}
            </button>
            <button className="btn-main" disabled={busy} onClick={handleReset}>
              重开轮回
            </button>
          </div>

          {state.cleared ? <p className="success">你已通关妖王线，江湖已定！</p> : null}
          {error ? <p className="notice">{error}</p> : null}
        </section>

        <section className="card">
          <h2>任务与妖怪</h2>
          {quests.map((quest) => (
            <article className="quest" key={quest.id}>
              <h3>{quest.title}</h3>
              <p>{quest.description}</p>
              <p>
                敌人：{quest.monsterName}（气血 {quest.monsterHp} / 攻击 {quest.monsterAttack}）
              </p>
              <p>
                奖励：经验 {quest.rewardExp}，金钱 {quest.rewardGold}
              </p>
              <p className={`status ${quest.status}`}>状态：{quest.statusLabel}</p>
              <button
                className="btn-main"
                disabled={busy || quest.status !== 'available'}
                onClick={() => handleFight(quest.id)}
              >
                挑战
              </button>
            </article>
          ))}

          <div className="log">
            <div>战斗记录：</div>
            {logs.length === 0 ? <div>暂无战斗，先去接一单悬赏。</div> : null}
            {logs.map((line, index) => (
              <div key={index}>{line}</div>
            ))}
          </div>
        </section>
      </div>
    </main>
  );
}
