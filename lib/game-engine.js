export function getRequiredExp(level) {
  return 80 + level * 40;
}

export function applyLevelUps(player) {
  const updated = { ...player };
  let leveledUp = 0;

  while (updated.exp >= getRequiredExp(updated.level)) {
    updated.exp -= getRequiredExp(updated.level);
    updated.level += 1;
    updated.max_hp += 24;
    updated.attack += 7;
    updated.defense += 4;
    leveledUp += 1;
  }

  return {
    player: updated,
    leveledUp
  };
}

export function simulateBattle(player, quest, cheatEnabled, rng = Math.random) {
  const battleLog = [];
  let playerHp = player.max_hp;
  let monsterHp = quest.monster_hp;

  const playerAtkBuff = cheatEnabled ? 1.8 : 1;
  const playerDefBuff = cheatEnabled ? 1.25 : 1;

  for (let round = 1; round <= 20; round += 1) {
    const playerDamage = Math.max(
      1,
      Math.round(player.attack * playerAtkBuff + Math.floor(rng() * 7) - quest.monster_defense)
    );
    monsterHp -= playerDamage;
    battleLog.push(`第${round}回合：你对${quest.monster_name}造成 ${playerDamage} 点伤害。`);

    if (monsterHp <= 0) {
      battleLog.push(`你击败了 ${quest.monster_name}。`);
      return {
        win: true,
        log: battleLog,
        rounds: round,
        remainingPlayerHp: Math.max(0, playerHp),
        remainingMonsterHp: 0
      };
    }

    const monsterDamage = Math.max(
      1,
      Math.round(quest.monster_attack + Math.floor(rng() * 5) - player.defense * playerDefBuff)
    );
    playerHp -= monsterDamage;
    battleLog.push(`${quest.monster_name}反击造成 ${monsterDamage} 点伤害。`);

    if (playerHp <= 0) {
      battleLog.push('你暂时落败，系统保底回收战斗数据。');
      return {
        win: false,
        log: battleLog,
        rounds: round,
        remainingPlayerHp: 0,
        remainingMonsterHp: Math.max(0, monsterHp)
      };
    }
  }

  battleLog.push('战斗超时，你选择战略撤退。');
  return {
    win: false,
    log: battleLog,
    rounds: 20,
    remainingPlayerHp: Math.max(1, playerHp),
    remainingMonsterHp: Math.max(1, monsterHp)
  };
}
