class_name Player
extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: Vector2, range: float, damage: int)
signal stats_changed(stats: Dictionary)
signal died

var level_ref: Node = null

var base_move_speed: float = 175.0
var move_speed: float = 175.0
var max_hp: int = 100
var hp: int = 100
var attack_power: int = 18
var defense: int = 4
var level: int = 1
var exp: int = 0
var gear_attack_bonus: int = 0
var gear_defense_bonus: int = 0
var gear_speed_bonus: float = 0.0

var _attack_cooldown: float = 0.45
var _attack_timer: float = 0.0
var _invincible_timer: float = 0.0
var _last_face_dir := Vector2.RIGHT

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 2
	if get_child_count() == 0:
		_build_visual()
	emit_stats()

func _physics_process(delta: float) -> void:
	if GameState.game_over:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _invincible_timer > 0.0:
		_invincible_timer -= delta

	var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_vector.length() > 0.0:
		_last_face_dir = input_vector.normalized()
	velocity = input_vector * move_speed
	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		try_attack()

	if _invincible_timer > 0.0:
		modulate = Color(1.0, 0.5, 0.5, 0.75)
	else:
		modulate = Color.WHITE

func try_attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = _attack_cooldown
	attack_requested.emit(global_position, _last_face_dir, 42.0, attack_power + gear_attack_bonus)

func take_damage(raw_damage: int, source_pos: Vector2) -> int:
	if _invincible_timer > 0.0 or hp <= 0:
		return 0
	var actual_damage: int = maxi(1, raw_damage - (defense + gear_defense_bonus))
	hp -= actual_damage
	_invincible_timer = 0.55
	var knockback := (global_position - source_pos).normalized() * 120.0
	velocity = knockback
	emit_stats()
	if hp <= 0:
		hp = 0
		died.emit()
	return actual_damage

func gain_exp(amount: int) -> void:
	exp += amount
	while exp >= _exp_to_next(level):
		exp -= _exp_to_next(level)
		level += 1
		max_hp += 12
		attack_power += 4
		defense += 1
		hp = min(max_hp, hp + int(max_hp * 0.2))
		GameState.announce("升级！Lv.%d" % level)
	emit_stats()

func emit_stats() -> void:
	stats_changed.emit({
		"hp": hp,
		"max_hp": max_hp,
		"exp": exp,
		"exp_to_next": _exp_to_next(level),
		"level": level,
		"attack": attack_power + gear_attack_bonus,
		"defense": defense + gear_defense_bonus,
		"speed": move_speed
	})

func set_equipment_bonus(bonus: Dictionary) -> void:
	gear_attack_bonus = int(bonus.get("atk", 0))
	gear_defense_bonus = int(bonus.get("def", 0))
	gear_speed_bonus = float(bonus.get("speed", 0.0))
	move_speed = base_move_speed + gear_speed_bonus
	emit_stats()

func _exp_to_next(current_level: int) -> int:
	return int(floor(30.0 * pow(1.35, current_level - 1)))

func _build_visual() -> void:
	var body_shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 10
	capsule.height = 24
	body_shape.shape = capsule
	add_child(body_shape)

	var shadow := Polygon2D.new()
	shadow.color = Color(0, 0, 0, 0.25)
	shadow.polygon = PackedVector2Array([
		Vector2(-12, 14), Vector2(12, 14), Vector2(10, 18), Vector2(-10, 18)
	])
	add_child(shadow)

	var actor := Polygon2D.new()
	actor.color = Color("7dd3fc")
	actor.polygon = PackedVector2Array([
		Vector2(0, -14), Vector2(11, 8), Vector2(0, 14), Vector2(-11, 8)
	])
	add_child(actor)
