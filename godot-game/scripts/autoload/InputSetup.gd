extends Node

func _ready() -> void:
	_ensure_actions()

func _ensure_actions() -> void:
	_bind_key("ui_left", KEY_A)
	_bind_key("ui_left", KEY_LEFT)
	_bind_key("ui_right", KEY_D)
	_bind_key("ui_right", KEY_RIGHT)
	_bind_key("ui_up", KEY_W)
	_bind_key("ui_up", KEY_UP)
	_bind_key("ui_down", KEY_S)
	_bind_key("ui_down", KEY_DOWN)

	_bind_key("attack", KEY_J)
	_bind_mouse("attack", MOUSE_BUTTON_LEFT)

	_bind_key("interact", KEY_E)
	_bind_key("interact", KEY_F)
	_bind_key("interact", KEY_L)

	_bind_key("skill", KEY_K)
	_bind_key("open_inventory", KEY_I)
	_bind_key("open_character", KEY_C)

	_bind_key("restart", KEY_R)

func _bind_key(action: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.keycode == keycode:
			return
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	InputMap.action_add_event(action, key_event)

func _bind_mouse(action: StringName, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventMouseButton and event.button_index == button:
			return
	var mouse_event := InputEventMouseButton.new()
	mouse_event.button_index = button
	InputMap.action_add_event(action, mouse_event)
