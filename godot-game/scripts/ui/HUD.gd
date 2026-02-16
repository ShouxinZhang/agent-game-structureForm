class_name HUD
extends CanvasLayer

var _hp_bar: ColorRect
var _exp_bar: ColorRect
var _level_label: Label
var _key_label: Label
var _message_label: Label
var _result_panel: PanelContainer
var _result_label: Label
var _inventory_panel: PanelContainer
var _inventory_label: Label
var _character_panel: PanelContainer
var _character_label: Label

var _last_stats: Dictionary = {}
var _last_equipment: Dictionary = {}

func _ready() -> void:
	_build_ui()

func update_stats(stats: Dictionary) -> void:
	var hp_ratio := 0.0
	if stats.get("max_hp", 0) > 0:
		hp_ratio = float(stats.get("hp", 0)) / float(stats.get("max_hp", 1))
	_hp_bar.size.x = 260.0 * clamp(hp_ratio, 0.0, 1.0)

	var exp_ratio := 0.0
	if stats.get("exp_to_next", 0) > 0:
		exp_ratio = float(stats.get("exp", 0)) / float(stats.get("exp_to_next", 1))
	_exp_bar.size.x = 260.0 * clamp(exp_ratio, 0.0, 1.0)

	_level_label.text = "Lv.%d  ATK:%d  DEF:%d" % [
		stats.get("level", 1),
		stats.get("attack", 0),
		stats.get("defense", 0)
	]

func set_keys(value: int) -> void:
	_key_label.text = "钥匙: %d" % value

func set_message(text: String) -> void:
	_message_label.text = text

func show_result(win: bool, text: String) -> void:
	_result_panel.visible = true
	_result_label.text = text + "\n按 R 重新开始"
	if win:
		_result_panel.modulate = Color("22d3ee")
	else:
		_result_panel.modulate = Color("fb7185")

func set_inventory(items: Array) -> void:
	var lines: Array[String] = ["【背包（无限）】"]
	for item in items:
		lines.append("- %s  [%s]" % [str(item.get("name", "未知物品")), str(item.get("slot", "-"))])
	_inventory_label.text = "\n".join(lines)

func set_equipment(equipment: Dictionary) -> void:
	_last_equipment = equipment
	_refresh_character_text()

func set_combat_stats(stats: Dictionary) -> void:
	_last_stats = stats
	_refresh_character_text()

func toggle_inventory() -> void:
	_inventory_panel.visible = not _inventory_panel.visible

func toggle_character() -> void:
	_character_panel.visible = not _character_panel.visible

func _refresh_character_text() -> void:
	var weapon_name := _item_name(_last_equipment.get("weapon", null))
	var armor_name := _item_name(_last_equipment.get("armor", null))
	var accessory_name := _item_name(_last_equipment.get("accessory", null))
	var boots_name := _item_name(_last_equipment.get("boots", null))

	_character_label.text = "\n".join([
		"【角色面板】",
		"武器: %s" % weapon_name,
		"护甲: %s" % armor_name,
		"饰品: %s" % accessory_name,
		"鞋子: %s" % boots_name,
		"",
		"攻击: %s" % str(_last_stats.get("attack", "-")),
		"防御: %s" % str(_last_stats.get("defense", "-")),
		"移速: %s" % str(_last_stats.get("speed", "-"))
	])

func _item_name(item) -> String:
	if item == null:
		return "无"
	return str(item.get("name", "无"))

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var hp_bg := ColorRect.new()
	hp_bg.position = Vector2(20, 20)
	hp_bg.size = Vector2(260, 18)
	hp_bg.color = Color("1f2937")
	root.add_child(hp_bg)

	_hp_bar = ColorRect.new()
	_hp_bar.position = hp_bg.position
	_hp_bar.size = hp_bg.size
	_hp_bar.color = Color("ef4444")
	root.add_child(_hp_bar)

	var exp_bg := ColorRect.new()
	exp_bg.position = Vector2(20, 46)
	exp_bg.size = Vector2(260, 12)
	exp_bg.color = Color("1f2937")
	root.add_child(exp_bg)

	_exp_bar = ColorRect.new()
	_exp_bar.position = exp_bg.position
	_exp_bar.size = exp_bg.size
	_exp_bar.color = Color("22d3ee")
	root.add_child(_exp_bar)

	_level_label = Label.new()
	_level_label.position = Vector2(20, 64)
	_level_label.add_theme_color_override("font_color", Color("e2e8f0"))
	root.add_child(_level_label)

	_key_label = Label.new()
	_key_label.position = Vector2(20, 88)
	_key_label.add_theme_color_override("font_color", Color("fbbf24"))
	root.add_child(_key_label)

	_message_label = Label.new()
	_message_label.position = Vector2(20, 114)
	_message_label.size = Vector2(700, 24)
	_message_label.add_theme_color_override("font_color", Color("93c5fd"))
	root.add_child(_message_label)

	_result_panel = PanelContainer.new()
	_result_panel.visible = false
	_result_panel.position = Vector2(300, 190)
	_result_panel.size = Vector2(360, 140)
	root.add_child(_result_panel)

	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_result_panel.add_child(_result_label)

	_inventory_panel = PanelContainer.new()
	_inventory_panel.visible = false
	_inventory_panel.position = Vector2(620, 18)
	_inventory_panel.size = Vector2(320, 230)
	root.add_child(_inventory_panel)

	_inventory_label = Label.new()
	_inventory_label.position = Vector2(8, 8)
	_inventory_label.size = Vector2(304, 214)
	_inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inventory_panel.add_child(_inventory_label)

	_character_panel = PanelContainer.new()
	_character_panel.visible = false
	_character_panel.position = Vector2(620, 262)
	_character_panel.size = Vector2(320, 220)
	root.add_child(_character_panel)

	_character_label = Label.new()
	_character_label.position = Vector2(8, 8)
	_character_label.size = Vector2(304, 204)
	_character_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_character_panel.add_child(_character_label)
