import { getDb, resetData } from '@/lib/db';
import { WORLD_SETTING } from '@/lib/game-data';
import { applyLevelUps, getRequiredExp, simulateBattle } from '@/lib/game-engine';

function mapQuestStatus(quest, player, completedQuestIds, previousQuestCompleted) {
  if (completedQuestIds.has(quest.id)) {
    return {
      status: 'completed',
      statusLabel: '已完成'
    };
  }

  if (player.level < quest.required_level || !previousQuestCompleted) {
    return {
      status: 'locked',
      statusLabel: `未解锁（需要等级 ${quest.required_level}）`
    };
  }

  return {
    status: 'available',
    statusLabel: '可挑战'
  };
}

function getPlayerRaw(database) {
  return database.prepare('SELECT * FROM players WHERE key = ?').get('hero');
}

function getQuestsRaw(database) {
  return database.prepare('SELECT * FROM quests ORDER BY stage_order ASC').all();
}

function getCompletedQuestSet(database) {
  const completedRows = database.prepare("SELECT quest_id FROM progress WHERE status = 'completed'").all();
  return new Set(completedRows.map((item) => item.quest_id));
}

function formatState(database) {
  const player = getPlayerRaw(database);
  const quests = getQuestsRaw(database);
  const completedQuestIds = getCompletedQuestSet(database);

  const formattedQuests = quests.map((quest, index) => {
    const previousQuest = quests[index - 1];
    const previousQuestCompleted = index === 0 || completedQuestIds.has(previousQuest.id);
    const status = mapQuestStatus(quest, player, completedQuestIds, previousQuestCompleted);

    return {
      id: quest.id,
      title: quest.title,
      description: quest.description,
      monsterName: quest.monster_name,
      monsterHp: quest.monster_hp,
      monsterAttack: quest.monster_attack,
      rewardExp: quest.reward_exp,
      rewardGold: quest.reward_gold,
      requiredLevel: quest.required_level,
      status: status.status,
      statusLabel: status.statusLabel
    };
  });

  return {
    world: WORLD_SETTING,
    player: {
      name: player.name,
      level: player.level,
      exp: player.exp,
      nextLevelExp: getRequiredExp(player.level),
      maxHp: player.max_hp,
      attack: player.attack,
      defense: player.defense,
      gold: player.gold,
      cheatEnabled: player.cheat_enabled === 1,
      cheatMultiplier: player.cheat_multiplier
    },
    quests: formattedQuests,
    cleared: player.cleared === 1
  };
}

export function getGameState() {
  const database = getDb();
  return formatState(database);
}

export function toggleCheat(enabled) {
  const database = getDb();
  database.prepare('UPDATE players SET cheat_enabled = ? WHERE key = ?').run(enabled ? 1 : 0, 'hero');
  return formatState(database);
}

export function fightQuest(questId) {
  const database = getDb();
  const player = getPlayerRaw(database);
  const quest = database.prepare('SELECT * FROM quests WHERE id = ?').get(questId);

  if (!quest) {
    throw new Error('任务不存在');
  }

  const isCompleted = database
    .prepare("SELECT 1 FROM progress WHERE quest_id = ? AND status = 'completed'")
    .get(questId);
  if (isCompleted) {
    throw new Error('该任务已完成');
  }

  const previousQuest = database
    .prepare('SELECT id FROM quests WHERE stage_order = (SELECT stage_order FROM quests WHERE id = ?) - 1')
    .get(questId);
  if (previousQuest) {
    const prevCompleted = database
      .prepare("SELECT 1 FROM progress WHERE quest_id = ? AND status = 'completed'")
      .get(previousQuest.id);
    if (!prevCompleted) {
      throw new Error('请先完成前置任务');
    }
  }

  if (player.level < quest.required_level) {
    throw new Error(`等级不足，需要达到 ${quest.required_level} 级`);
  }

  const battle = simulateBattle(player, quest, player.cheat_enabled === 1);

  let gainedExp = 0;
  let gainedGold = 0;
  let updatedPlayer = {
    ...player
  };

  if (battle.win) {
    gainedExp = Math.round(quest.reward_exp * (player.cheat_enabled === 1 ? player.cheat_multiplier : 1));
    gainedGold = quest.reward_gold;
    updatedPlayer.exp += gainedExp;
    updatedPlayer.gold += gainedGold;

    const levelResult = applyLevelUps(updatedPlayer);
    updatedPlayer = levelResult.player;
    database.prepare("UPDATE progress SET status = 'completed' WHERE quest_id = ?").run(quest.id);

    if (levelResult.leveledUp > 0) {
      battle.log.push(`升级系统触发：连升 ${levelResult.leveledUp} 级。`);
    }
  } else {
    gainedExp = Math.max(8, Math.round(quest.reward_exp * 0.15));
    updatedPlayer.exp += gainedExp;
    const levelResult = applyLevelUps(updatedPlayer);
    updatedPlayer = levelResult.player;
    battle.log.push(`战败补偿：获得 ${gainedExp} 点经验。`);
  }

  const allDone = database.prepare("SELECT COUNT(*) AS count FROM progress WHERE status <> 'completed'").get();
  updatedPlayer.cleared = allDone.count === 0 ? 1 : 0;

  database
    .prepare(
      `UPDATE players
      SET level = @level,
          exp = @exp,
          max_hp = @max_hp,
          attack = @attack,
          defense = @defense,
          gold = @gold,
          cleared = @cleared
      WHERE key = @key`
    )
    .run({
      key: 'hero',
      level: updatedPlayer.level,
      exp: updatedPlayer.exp,
      max_hp: updatedPlayer.max_hp,
      attack: updatedPlayer.attack,
      defense: updatedPlayer.defense,
      gold: updatedPlayer.gold,
      cleared: updatedPlayer.cleared
    });

  if (updatedPlayer.cleared === 1) {
    battle.log.push('主线通关：你已终结妖王时代。');
  }

  return {
    battle: {
      ...battle,
      gainedExp,
      gainedGold
    },
    state: formatState(database)
  };
}

export function resetGame() {
  resetData();
  const database = getDb();
  return formatState(database);
}
