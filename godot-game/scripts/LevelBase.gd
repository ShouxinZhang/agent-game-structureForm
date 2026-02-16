## LevelBase.gd - 关卡基类脚本
## 所有关卡场景都挂载此脚本
extends Node2D

signal monster_triggered(quest_id: int)
signal exit_triggered(next_level_id: int)

@export var level_id: int = 1
@export var level_name: String = ""
@export var next_level_id: int = 0

func _ready() -> void:
	# 设置怪物区域分组
	var monster_zone = get_node_or_null("MonsterZone")
	if monster_zone:
		monster_zone.add_to_group("monster_zone")
		# 如果怪物已击败，隐藏精灵
		if GameState.is_monster_defeated(level_id):
			var sprite = monster_zone.get_node_or_null("MonsterSprite")
			if sprite:
				sprite.visible = false
			var label = monster_zone.get_node_or_null("MonsterLabel")
			if label:
				label.text = "已击败"
				label.modulate = Color(0.5, 0.5, 0.5)
	# 设置出口区域分组
	var exit_zone = get_node_or_null("ExitZone")
	if exit_zone:
		exit_zone.add_to_group("exit_zone")


func on_monster_interact() -> void:
	if GameState.is_monster_defeated(level_id):
		return
	monster_triggered.emit(level_id)
	# 同时通知 Web 端发起战斗
	WebBridge.trigger_fight(level_id)


func on_exit_interact() -> void:
	if next_level_id <= 0:
		return
	# 检查是否需要击败怪物才能前进
	if not GameState.is_monster_defeated(level_id):
		# 显示提示：需要先击败怪物
		return
	exit_triggered.emit(next_level_id)
