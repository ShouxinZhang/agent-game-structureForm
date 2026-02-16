## Player.gd - 玩家角色控制
## 2D 场景探索移动 + 交互检测
extends CharacterBody2D

const SPEED: float = 180.0

@onready var interact_area: Area2D = $InteractArea
@onready var sprite: Node2D = $Sprite

## 当前可交互的目标
var interactable_targets: Array = []

func _ready() -> void:
	interact_area.area_entered.connect(_on_interact_area_entered)
	interact_area.area_exited.connect(_on_interact_area_exited)


func _physics_process(_delta: float) -> void:
	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_axis("move_left", "move_right")
	input_dir.y = Input.get_axis("move_up", "move_down")

	if input_dir.length() > 0:
		input_dir = input_dir.normalized()
		# 简易翻转
		if input_dir.x < 0:
			sprite.scale.x = -1
		elif input_dir.x > 0:
			sprite.scale.x = 1

	velocity = input_dir * SPEED
	move_and_slide()

	# 限制在场景边界内
	position.x = clampf(position.x, 16.0, 784.0)
	position.y = clampf(position.y, 16.0, 464.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_try_interact()


func _try_interact() -> void:
	if interactable_targets.is_empty():
		return
	var target = interactable_targets[0]
	# 检查目标类型
	if target.is_in_group("monster_zone"):
		var level_node = target.get_parent()
		if level_node and level_node.has_method("on_monster_interact"):
			level_node.on_monster_interact()
	elif target.is_in_group("exit_zone"):
		var level_node = target.get_parent()
		if level_node and level_node.has_method("on_exit_interact"):
			level_node.on_exit_interact()


func _on_interact_area_entered(area: Area2D) -> void:
	if area.is_in_group("monster_zone") or area.is_in_group("exit_zone"):
		interactable_targets.append(area)
		# 显示交互提示
		_show_interact_hint(area)


func _on_interact_area_exited(area: Area2D) -> void:
	interactable_targets.erase(area)


func _show_interact_hint(area: Area2D) -> void:
	# 可以在此添加视觉提示（闪烁效果等）
	if area.is_in_group("monster_zone"):
		var label = area.get_node_or_null("MonsterLabel")
		if label:
			label.modulate = Color(1.0, 1.0, 0.0)  # 黄色高亮
	elif area.is_in_group("exit_zone"):
		var label = area.get_node_or_null("ExitLabel")
		if label:
			label.modulate = Color(0.0, 1.0, 0.0)  # 绿色高亮
