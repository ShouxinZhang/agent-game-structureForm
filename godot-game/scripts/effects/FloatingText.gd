extends Label

var _velocity := Vector2(0, -42)
var _lifetime := 0.7

func setup(text_value: String, color_value: Color) -> void:
	text = text_value
	modulate = color_value
	scale = Vector2(1, 1)

func _process(delta: float) -> void:
	position += _velocity * delta
	_lifetime -= delta
	modulate.a = clamp(_lifetime / 0.7, 0.0, 1.0)
	scale += Vector2.ONE * delta * 0.15
	if _lifetime <= 0.0:
		queue_free()
