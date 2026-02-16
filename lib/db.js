import fs from 'node:fs';
import path from 'node:path';
import Database from 'better-sqlite3';
import { INITIAL_PLAYER, QUESTS } from '@/lib/game-data';

let db;

function ensureDbFile() {
  const dataDir = path.join(process.cwd(), 'data');
  if (!fs.existsSync(dataDir)) {
    fs.mkdirSync(dataDir, { recursive: true });
  }
  return path.join(dataDir, 'game.sqlite');
}

function createSchema(database) {
  database.exec(`
    CREATE TABLE IF NOT EXISTS players (
      key TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      level INTEGER NOT NULL,
      exp INTEGER NOT NULL,
      max_hp INTEGER NOT NULL,
      attack INTEGER NOT NULL,
      defense INTEGER NOT NULL,
      gold INTEGER NOT NULL,
      cheat_enabled INTEGER NOT NULL DEFAULT 1,
      cheat_multiplier REAL NOT NULL DEFAULT 3,
      cleared INTEGER NOT NULL DEFAULT 0
    );

    CREATE TABLE IF NOT EXISTS quests (
      id INTEGER PRIMARY KEY,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      monster_name TEXT NOT NULL,
      monster_hp INTEGER NOT NULL,
      monster_attack INTEGER NOT NULL,
      monster_defense INTEGER NOT NULL,
      reward_exp INTEGER NOT NULL,
      reward_gold INTEGER NOT NULL,
      required_level INTEGER NOT NULL,
      stage_order INTEGER NOT NULL
    );

    CREATE TABLE IF NOT EXISTS progress (
      quest_id INTEGER PRIMARY KEY,
      status TEXT NOT NULL,
      FOREIGN KEY (quest_id) REFERENCES quests(id)
    );
  `);
}

function seedData(database) {
  const playerExists = database.prepare('SELECT key FROM players WHERE key = ?').get('hero');
  if (!playerExists) {
    database
      .prepare(
        `INSERT INTO players
        (key, name, level, exp, max_hp, attack, defense, gold, cheat_enabled, cheat_multiplier, cleared)
        VALUES (@key, @name, @level, @exp, @max_hp, @attack, @defense, @gold, @cheat_enabled, @cheat_multiplier, @cleared)`
      )
      .run(INITIAL_PLAYER);
  }

  const hasQuest = database.prepare('SELECT id FROM quests LIMIT 1').get();
  if (!hasQuest) {
    const insertQuest = database.prepare(
      `INSERT INTO quests
      (id, title, description, monster_name, monster_hp, monster_attack, monster_defense, reward_exp, reward_gold, required_level, stage_order)
      VALUES (@id, @title, @description, @monster_name, @monster_hp, @monster_attack, @monster_defense, @reward_exp, @reward_gold, @required_level, @stage_order)`
    );
    const insertProgress = database.prepare('INSERT INTO progress (quest_id, status) VALUES (?, ?)');

    const transaction = database.transaction(() => {
      for (const quest of QUESTS) {
        insertQuest.run(quest);
        insertProgress.run(quest.id, 'todo');
      }
    });
    transaction();
  }
}

export function getDb() {
  if (!db) {
    const dbPath = ensureDbFile();
    db = new Database(dbPath);
    createSchema(db);
    seedData(db);
  }
  return db;
}

export function resetData() {
  const database = getDb();
  const transaction = database.transaction(() => {
    database.prepare('DELETE FROM progress').run();
    database.prepare('DELETE FROM quests').run();
    database.prepare('DELETE FROM players').run();
  });
  transaction();
  seedData(database);
}
