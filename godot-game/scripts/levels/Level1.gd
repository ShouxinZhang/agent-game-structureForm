class_name Level1
extends Node2D

signal portal_entered

var world_size := Vector2(1400, 900)
var player_spawn := Vector2(120, 150)
var door_center := Vector2(1120, 450)
var required_keys := 1
var is_door_open := false

var _door_body: StaticBody2D
var _door_visual: Polygon2D
var _portal_area: Area2D

func _ready() -> void:
	_build_level()

func get_enemy_spawns() -> Array[Dictionary]:
	return [
		{"kind": "slime", "pos": Vector2(360, 260), "key": false},
		{"kind": "slime", "pos": Vector2(520, 220), "key": false},
		{"kind": "bat", "pos": Vector2(620, 420), "key": false},
		{"kind": "bat", "pos": Vector2(760, 320), "key": false},
		{"kind": "slime", "pos": Vector2(500, 650), "key": false},
		{"kind": "bat", "pos": Vector2(700, 650), "key": false},
		{"kind": "guard", "pos": Vector2(930, 450), "key": true}
	]

func try_open_door(current_keys: int) -> bool:
	if is_door_open:
		return true
	if current_keys < required_keys:
		return false
	is_door_open = true
	_door_body.collision_layer = 0
	_door_body.collision_mask = 0
	if _door_visual:
		_door_visual.color = Color("22d3ee")
	return true

func _build_level() -> void:
	var bg := preload("res://scripts/drawing/LevelBg.gd").new()
	add_child(bg)

	_build_outer_walls()
	_build_inner_walls()
	_build_door()
	_build_portal()

func _build_outer_walls() -> void:
	_create_wall(Rect2(0, 0, world_size.x, 20), Color("1e293b"))
	_create_wall(Rect2(0, world_size.y - 20, world_size.x, 20), Color("1e293b"))
	_create_wall(Rect2(0, 20, 20, world_size.y - 40), Color("1e293b"))
	_create_wall(Rect2(world_size.x - 20, 20, 20, world_size.y - 40), Color("1e293b"))

func _build_inner_walls() -> void:
	_create_wall(Rect2(260, 120, 24, 400), Color("334155"))
	_create_wall(Rect2(260, 560, 300, 24), Color("334155"))
	_create_wall(Rect2(560, 120, 24, 220), Color("334155"))
	_create_wall(Rect2(780, 260, 24, 320), Color("334155"))
	_create_wall(Rect2(980, 120, 24, 240), Color("334155"))

func _build_door() -> void:
	_door_body = StaticBody2D.new()
	_door_body.collision_layer = 2
	_door_body.collision_mask = 0
	add_child(_door_body)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26, 150)
	shape.shape = rect
	shape.position = door_center
	_door_body.add_child(shape)

	_door_visual = Polygon2D.new()
	_door_visual.color = Color("fb7185")
	_door_visual.polygon = PackedVector2Array([
		door_center + Vector2(-13, -75),
		door_center + Vector2(13, -75),
		door_center + Vector2(13, 75),
		door_center + Vector2(-13, 75)
	])
	add_child(_door_visual)

func _build_portal() -> void:
	_portal_area = Area2D.new()
	_portal_area.position = Vector2(1270, 450)
	add_child(_portal_area)

	var portal_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 32
	portal_shape.shape = circle
	_portal_area.add_child(portal_shape)
	_portal_area.body_entered.connect(_on_portal_body_entered)

	var portal_visual := Polygon2D.new()
	portal_visual.color = Color(0.2, 0.95, 1.0, 0.45)
	portal_visual.polygon = PackedVector2Array([
		Vector2(0, -30), Vector2(20, -18), Vector2(30, 0), Vector2(20, 18),
		Vector2(0, 30), Vector2(-20, 18), Vector2(-30, 0), Vector2(-20, -18)
	])
	_portal_area.add_child(portal_visual)

func _on_portal_body_entered(body: Node) -> void:
	if body.is_in_group("player") and is_door_open:
		portal_entered.emit()

func _create_wall(rect: Rect2, color: Color) -> void:
	var wall := StaticBody2D.new()
	wall.collision_layer = 2
	wall.collision_mask = 0
	add_child(wall)

	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.position + rect.size / 2.0
	wall.add_child(shape)

	var visual := Polygon2D.new()
	visual.color = color
	visual.polygon = PackedVector2Array([
		rect.position,
		rect.position + Vector2(rect.size.x, 0),
		rect.position + rect.size,
		rect.position + Vector2(0, rect.size.y)
	])
	add_child(visual)
