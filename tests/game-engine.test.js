import test from 'node:test';
import assert from 'node:assert/strict';
import { applyLevelUps, getRequiredExp, simulateBattle } from '../lib/game-engine.js';

test('getRequiredExp 按等级递增', () => {
  assert.equal(getRequiredExp(1), 120);
  assert.equal(getRequiredExp(3), 200);
});

test('applyLevelUps 可处理连续升级', () => {
  const input = {
    level: 1,
    exp: 400,
    max_hp: 120,
    attack: 20,
    defense: 10
  };

  const result = applyLevelUps(input);
  assert.equal(result.player.level >= 2, true);
  assert.equal(result.player.exp < getRequiredExp(result.player.level), true);
  assert.equal(result.player.max_hp > input.max_hp, true);
});

test('simulateBattle 输出可用战斗结果', () => {
  const player = {
    max_hp: 120,
    attack: 25,
    defense: 10
  };
  const quest = {
    monster_name: '尸狼',
    monster_hp: 80,
    monster_attack: 14,
    monster_defense: 4
  };

  const result = simulateBattle(player, quest, true, () => 0.4);
  assert.equal(Array.isArray(result.log), true);
  assert.equal(typeof result.win, 'boolean');
  assert.equal(result.log.length > 0, true);
});
