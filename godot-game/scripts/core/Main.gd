extends Node2D

const PLAYER_SCRIPT := preload("res://scripts/player/Player.gd")
const LEVEL1_SCRIPT := preload("res://scripts/levels/Level1.gd")
const HUD_SCRIPT := preload("res://scripts/ui/HUD.gd")

var _player: CharacterBody2D
var _level: Node2D
var _hud: CanvasLayer
var _enemies: Array[Node2D] = []

func _ready() -> void:
	randomize()
	_start_new_run()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("open_inventory") and not GameState.game_over:
		_hud.toggle_inventory()
	if Input.is_action_just_pressed("open_character") and not GameState.game_over:
		_hud.toggle_character()
	if Input.is_action_just_pressed("skill") and not GameState.game_over:
		GameState.announce("你使出【追风剑诀】（演示技能）")
	if Input.is_action_just_pressed("interact") and not GameState.game_over:
		_try_interact_door()
	if Input.is_action_just_pressed("restart") and GameState.game_over:
		reload_current_scene()

func _start_new_run() -> void:
	_connect_once(GameState.keys_changed, _on_keys_changed)
	_connect_once(GameState.message_changed, _on_message_changed)
	_connect_once(GameState.result_changed, _on_result_changed)
	_connect_once(GameState.inventory_changed, _on_inventory_changed)
	_connect_once(GameState.equipment_changed, _on_equipment_changed)
	_connect_once(GameState.combat_bonus_changed, _on_combat_bonus_changed)

	GameState.reset_run()

	_level = LEVEL1_SCRIPT.new()
	add_child(_level)
	_level.portal_entered.connect(_on_portal_entered)

	_player = PLAYER_SCRIPT.new()
	_player.global_position = _level.player_spawn
	add_child(_player)
	_player.attack_requested.connect(_on_player_attack)
	_player.stats_changed.connect(_on_player_stats_changed)
	_player.died.connect(_on_player_died)
	_player.set_equipment_bonus(GameState.get_combat_bonus())

	var camera := Camera2D.new()
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(_level.world_size.x)
	camera.limit_bottom = int(_level.world_size.y)
	_player.add_child(camera)

	_spawn_enemies()

	_hud = HUD_SCRIPT.new()
	add_child(_hud)
	_hud.update_stats({
		"hp": _player.hp,
		"max_hp": _player.max_hp,
		"exp": _player.exp,
		"exp_to_next": 30,
		"level": _player.level,
		"attack": _player.attack_power,
		"defense": _player.defense
	})
	_hud.set_keys(GameState.keys)
	_hud.set_message("武侠闯关：J挥剑，K技能，L交互，I背包，C角色")
	_hud.set_inventory(GameState.inventory)
	_hud.set_equipment(GameState.equipment)
	_hud.set_combat_stats({
		"attack": _player.attack_power,
		"defense": _player.defense,
		"speed": _player.move_speed
	})

func reload_current_scene() -> void:
	get_tree().reload_current_scene()

func _spawn_enemies() -> void:
	for spawn in _level.get_enemy_spawns():
		var enemy := preload("res://scripts/enemies/Enemy.gd").new()
		enemy.global_position = spawn["pos"]
		enemy.setup(spawn["kind"], spawn["key"])
		enemy.target = _player
		enemy.died.connect(_on_enemy_died)
		add_child(enemy)
		_enemies.append(enemy)

func _on_player_attack(origin: Vector2, direction: Vector2, range: float, damage: int) -> void:
	for enemy in _enemies:
		if not is_instance_valid(enemy):
			continue
		var to_enemy := enemy.global_position - origin
		if to_enemy.length() > range:
			continue
		if direction.normalized().dot(to_enemy.normalized()) < 0.05:
			continue
		var value = enemy.take_damage(damage, to_enemy)
		if value > 0:
			_spawn_floating_text(enemy.global_position + Vector2(-8, -22), "-%d" % value, Color("fca5a5"))

func _on_enemy_died(enemy: Node2D, exp_reward: int, drop_key: bool) -> void:
	_player.gain_exp(exp_reward)
	_spawn_floating_text(enemy.global_position + Vector2(-12, -30), "+%d EXP" % exp_reward, Color("67e8f9"))
	GameState.add_random_loot()
	if drop_key:
		GameState.add_key(1)
		_spawn_floating_text(enemy.global_position + Vector2(-12, -46), "钥匙+1", Color("fcd34d"))
		GameState.announce("拿到钥匙，去右侧门口按 E 开门")

func _on_player_stats_changed(stats: Dictionary) -> void:
	if _hud == null:
		return
	_hud.update_stats(stats)
	_hud.set_combat_stats(stats)

func _on_player_died() -> void:
	GameState.set_result(false, "你倒下了")

func _on_portal_entered() -> void:
	GameState.set_result(true, "通关成功")

func _try_interact_door() -> void:
	if _player.global_position.distance_to(_level.door_center) > 72.0:
		return
	if _level.is_door_open:
		GameState.announce("大门已开启，进入传送门")
		return
	if GameState.consume_key(_level.required_keys):
		if _level.try_open_door(999):
			GameState.announce("大门已开启，前往传送门")
	else:
		GameState.announce("还没有钥匙，先去清怪")

func _spawn_floating_text(world_pos: Vector2, text_value: String, color_value: Color) -> void:
	var text := Label.new()
	text.set_script(preload("res://scripts/effects/FloatingText.gd"))
	text.global_position = world_pos
	text.add_theme_color_override("font_color", color_value)
	text.text = text_value
	add_child(text)
	text.call("setup", text_value, color_value)

func _on_keys_changed(value: int) -> void:
	if _hud:
		_hud.set_keys(value)

func _on_message_changed(text: String) -> void:
	if _hud:
		_hud.set_message(text)

func _on_result_changed(win: bool, text: String) -> void:
	if _hud:
		_hud.show_result(win, text)

func _on_inventory_changed(items: Array) -> void:
	if _hud:
		_hud.set_inventory(items)

func _on_equipment_changed(equipment: Dictionary) -> void:
	if _hud:
		_hud.set_equipment(equipment)

func _on_combat_bonus_changed(bonus: Dictionary) -> void:
	if _player:
		_player.set_equipment_bonus(bonus)

func _connect_once(signal_ref: Signal, target: Callable) -> void:
	if signal_ref.is_connected(target):
		return
	signal_ref.connect(target)
