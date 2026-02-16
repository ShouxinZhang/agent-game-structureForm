class_name Enemy
extends CharacterBody2D

signal died(enemy: Enemy, exp_reward: int, drop_key: bool)

var target: Node2D
var kind: String = "slime"
var max_hp: int = 30
var hp: int = 30
var attack_power: int = 8
var move_speed: float = 92.0
var exp_reward: int = 10
var drop_key: bool = false
var defense: int = 1

var _attack_cd := 0.9
var _attack_timer := 0.0
var _flash_timer := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	if get_child_count() == 0:
		_build_visual()

func setup(enemy_kind: String, has_key: bool = false) -> void:
	kind = enemy_kind
	drop_key = has_key
	if kind == "bat":
		max_hp = 25
		hp = 25
		attack_power = 10
		move_speed = 132.0
		exp_reward = 14
		defense = 0
	elif kind == "guard":
		max_hp = 90
		hp = 90
		attack_power = 16
		move_speed = 86.0
		exp_reward = 40
		defense = 3
	else:
		max_hp = 35
		hp = 35
		attack_power = 8
		move_speed = 95.0
		exp_reward = 12
		defense = 1
	_update_color()

func _physics_process(delta: float) -> void:
	if GameState.game_over:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _flash_timer > 0.0:
		_flash_timer -= delta
		modulate = Color(1.0, 0.5, 0.5)
	else:
		modulate = Color.WHITE

	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var to_player := target.global_position - global_position
	var distance := to_player.length()
	if distance > 220.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if distance > 26.0:
		velocity = to_player.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
		if _attack_timer <= 0.0:
			_attack_timer = _attack_cd
			target.take_damage(attack_power, global_position)
	move_and_slide()

func take_damage(raw_damage: int, hit_dir: Vector2) -> int:
	if hp <= 0:
		return 0
	var actual_damage: int = maxi(1, raw_damage - defense)
	hp -= actual_damage
	_flash_timer = 0.12
	velocity = hit_dir.normalized() * 130.0
	if hp <= 0:
		hp = 0
		died.emit(self, exp_reward, drop_key)
		queue_free()
	return actual_damage

func _build_visual() -> void:
	var collider := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9
	collider.shape = circle
	add_child(collider)

	var glow := Polygon2D.new()
	glow.color = Color(1.0, 0.0, 0.8, 0.25)
	glow.polygon = PackedVector2Array([
		Vector2(0, -12), Vector2(12, 0), Vector2(0, 12), Vector2(-12, 0)
	])
	add_child(glow)

	var body := Polygon2D.new()
	body.name = "Body"
	body.color = Color("f43f5e")
	body.polygon = PackedVector2Array([
		Vector2(0, -9), Vector2(9, 0), Vector2(0, 9), Vector2(-9, 0)
	])
	add_child(body)

func _update_color() -> void:
	var body := get_node_or_null("Body") as Polygon2D
	if body == null:
		return
	if kind == "bat":
		body.color = Color("f59e0b")
	elif kind == "guard":
		body.color = Color("a78bfa")
	else:
		body.color = Color("f43f5e")
