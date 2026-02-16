## GameState - Autoload 单例
## 管理游戏内状态，与 WebBridge 协同
extends Node

## 关卡数据定义（与 Next.js 端 game-data.js 同步）
const LEVEL_DATA: Array = [
	{
		"id": 1,
		"scene": "res://scenes/levels/Level1.tscn",
		"name": "青石村",
		"quest_title": "青石村夜巡",
		"monster_name": "尸狼",
		"description": "村外尸狼作乱，先稳住民心。",
		"monster_hp": 72, "monster_attack": 16,
		"reward_exp": 45, "reward_gold": 30,
		"required_level": 1
	},
	{
		"id": 2,
		"scene": "res://scenes/levels/Level2.tscn",
		"name": "破庙",
		"quest_title": "破庙斩魅",
		"monster_name": "狐魅",
		"description": "破庙狐魅摄魂，必须斩其妖核。",
		"monster_hp": 120, "monster_attack": 22,
		"reward_exp": 70, "reward_gold": 55,
		"required_level": 2
	},
	{
		"id": 3,
		"scene": "res://scenes/levels/Level3.tscn",
		"name": "黑风寨",
		"quest_title": "黑风寨除妖",
		"monster_name": "黑风妖将",
		"description": "山寨与妖族勾结，扫清据点。",
		"monster_hp": 190, "monster_attack": 28,
		"reward_exp": 110, "reward_gold": 90,
		"required_level": 3
	},
	{
		"id": 4,
		"scene": "res://scenes/levels/Level4.tscn",
		"name": "寒潭",
		"quest_title": "寒潭镇蛟",
		"monster_name": "寒潭蛟",
		"description": "寒潭蛟妖吞船掠人，必须镇压。",
		"monster_hp": 260, "monster_attack": 34,
		"reward_exp": 150, "reward_gold": 130,
		"required_level": 4
	},
	{
		"id": 5,
		"scene": "res://scenes/levels/Level5.tscn",
		"name": "幽都",
		"quest_title": "妖王终战",
		"monster_name": "幽都妖王",
		"description": "直入幽都，击败妖王完成主线通关。",
		"monster_hp": 360, "monster_attack": 42,
		"reward_exp": 220, "reward_gold": 220,
		"required_level": 5
	},
]

var current_level_id: int = 1
var monster_defeated: Dictionary = {}  # level_id -> bool


func get_level_data(level_id: int) -> Dictionary:
	for data in LEVEL_DATA:
		if data["id"] == level_id:
			return data
	return {}


func get_level_scene_path(level_id: int) -> String:
	var data = get_level_data(level_id)
	return data.get("scene", "")


func is_quest_available(quest_id: int) -> bool:
	for q in WebBridge.quest_states:
		if q.get("id") == quest_id:
			return q.get("status") == "available"
	return false


func is_monster_defeated(level_id: int) -> bool:
	return monster_defeated.get(level_id, false)


func set_monster_defeated(level_id: int) -> void:
	monster_defeated[level_id] = true
