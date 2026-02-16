export const WORLD_SETTING = {
  title: '武侠妖怪世界',
  intro: '你重生在群妖乱世，必须靠任务、战斗和升级系统，扫平妖王势力。'
};

export const INITIAL_PLAYER = {
  key: 'hero',
  name: '林玄',
  level: 1,
  exp: 0,
  max_hp: 120,
  attack: 24,
  defense: 10,
  gold: 0,
  cheat_enabled: 1,
  cheat_multiplier: 3,
  cleared: 0
};

export const QUESTS = [
  {
    id: 1,
    title: '青石村夜巡',
    description: '村外尸狼作乱，先稳住民心。',
    monster_name: '尸狼',
    monster_hp: 72,
    monster_attack: 16,
    monster_defense: 4,
    reward_exp: 45,
    reward_gold: 30,
    required_level: 1,
    stage_order: 1
  },
  {
    id: 2,
    title: '破庙斩魅',
    description: '破庙狐魅摄魂，必须斩其妖核。',
    monster_name: '狐魅',
    monster_hp: 120,
    monster_attack: 22,
    monster_defense: 8,
    reward_exp: 70,
    reward_gold: 55,
    required_level: 2,
    stage_order: 2
  },
  {
    id: 3,
    title: '黑风寨除妖',
    description: '山寨与妖族勾结，扫清据点。',
    monster_name: '黑风妖将',
    monster_hp: 190,
    monster_attack: 28,
    monster_defense: 12,
    reward_exp: 110,
    reward_gold: 90,
    required_level: 3,
    stage_order: 3
  },
  {
    id: 4,
    title: '寒潭镇蛟',
    description: '寒潭蛟妖吞船掠人，必须镇压。',
    monster_name: '寒潭蛟',
    monster_hp: 260,
    monster_attack: 34,
    monster_defense: 16,
    reward_exp: 150,
    reward_gold: 130,
    required_level: 4,
    stage_order: 4
  },
  {
    id: 5,
    title: '妖王终战',
    description: '直入幽都，击败妖王完成主线通关。',
    monster_name: '幽都妖王',
    monster_hp: 360,
    monster_attack: 42,
    monster_defense: 22,
    reward_exp: 220,
    reward_gold: 220,
    required_level: 5,
    stage_order: 5
  }
];
