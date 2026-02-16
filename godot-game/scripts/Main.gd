## Main.gd - 主场景控制器
## 管理关卡加载、玩家实例化、HUD 管理
extends Node2D

const PLAYER_SCENE = preload("res://scenes/player/Player.tscn")
const HUD_SCENE = preload("res://scenes/ui/HUD.tscn")

@onready var level_container: Node2D = $LevelContainer
@onready var level_label: Label = $CanvasLayer/LevelLabel

var current_level: Node2D = null
var player: CharacterBody2D = null
var hud: CanvasLayer = null

func _ready() -> void:
	add_to_group("main_controller")
	# 加载 HUD
	hud = HUD_SCENE.instantiate()
	add_child(hud)
	# 连接信号
	WebBridge.player_state_updated.connect(_on_player_state_updated)
	WebBridge.battle_result_received.connect(_on_battle_result)
	WebBridge.game_reset.connect(_on_game_reset)
	# 加载第一关
	load_level(GameState.current_level_id)


func load_level(level_id: int) -> void:
	# 清理旧关卡
	if current_level:
		current_level.queue_free()
		current_level = null
	if player:
		player.queue_free()
		player = null
	# 加载新场景
	var scene_path = GameState.get_level_scene_path(level_id)
	if scene_path.is_empty():
		level_label.text = "关卡数据不存在: %d" % level_id
		return
	var scene = load(scene_path)
	if not scene:
		level_label.text = "无法加载场景: %s" % scene_path
		return
	current_level = scene.instantiate()
	level_container.add_child(current_level)
	GameState.current_level_id = level_id
	# 获取关卡数据
	var level_data = GameState.get_level_data(level_id)
	level_label.text = "第%d关: %s - %s" % [level_id, level_data.get("name", ""), level_data.get("quest_title", "")]
	# 实例化玩家
	player = PLAYER_SCENE.instantiate()
	var spawn = current_level.get_node_or_null("PlayerSpawn")
	if spawn:
		player.position = spawn.position
	else:
		player.position = Vector2(100, 300)
	current_level.add_child(player)
	# 连接关卡信号
	if current_level.has_signal("monster_triggered"):
		current_level.monster_triggered.connect(_on_monster_triggered)
	if current_level.has_signal("exit_triggered"):
		current_level.exit_triggered.connect(_on_exit_triggered)
	# 通知 Web 端
	WebBridge.enter_level(level_id)
	# 更新 HUD
	if hud and hud.has_method("update_display"):
		hud.update_display()


func _on_monster_triggered(quest_id: int) -> void:
	if GameState.is_monster_defeated(GameState.current_level_id):
		# 怪物已被击败
		return
	# 展示任务弹窗
	var level_data = GameState.get_level_data(quest_id)
	if hud and hud.has_method("show_quest_popup"):
		hud.show_quest_popup(level_data)


func _on_exit_triggered(next_level_id: int) -> void:
	if next_level_id > 0 and next_level_id <= 5:
		load_level(next_level_id)


func _on_player_state_updated(state: Dictionary) -> void:
	if hud and hud.has_method("update_display"):
		hud.update_display()


func _on_battle_result(result: Dictionary) -> void:
	var win = result.get("win", false)
	if win:
		GameState.set_monster_defeated(GameState.current_level_id)
		# 隐藏怪物精灵
		if current_level:
			var monster_zone = current_level.get_node_or_null("MonsterZone")
			if monster_zone:
				var sprite = monster_zone.get_node_or_null("MonsterSprite")
				if sprite:
					sprite.visible = false
				var label = monster_zone.get_node_or_null("MonsterLabel")
				if label:
					label.text = "已击败"
	# 请求最新状态
	WebBridge.request_state_sync()
	if hud and hud.has_method("update_display"):
		hud.update_display()


func _on_game_reset() -> void:
	GameState.monster_defeated.clear()
	GameState.current_level_id = 1
	load_level(1)
