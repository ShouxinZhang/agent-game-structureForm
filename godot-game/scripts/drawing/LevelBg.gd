extends Node2D

var cell_size: float = 32.0
var major_step: int = 4
var world_size := Vector2(1400, 900)

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var bg_rect := Rect2(Vector2.ZERO, world_size)
	draw_rect(bg_rect, Color("0b1020"), true)

	for x in range(0, int(world_size.x) + 1, int(cell_size)):
		var color := Color("12203b")
		if int(x / cell_size) % major_step == 0:
			color = Color("1f3156")
		draw_line(Vector2(x, 0), Vector2(x, world_size.y), color, 1.0)

	for y in range(0, int(world_size.y) + 1, int(cell_size)):
		var color := Color("12203b")
		if int(y / cell_size) % major_step == 0:
			color = Color("1f3156")
		draw_line(Vector2(0, y), Vector2(world_size.x, y), color, 1.0)

	for _i in 24:
		var px := randf_range(30.0, world_size.x - 30.0)
		var py := randf_range(30.0, world_size.y - 30.0)
		draw_circle(Vector2(px, py), randf_range(1.0, 2.5), Color(0.3, 0.8, 1.0, 0.35))
