## HUD.gd - 头部信息显示 + 任务弹窗
extends CanvasLayer

@onready var level_info: Label = $TopBar/HBox/LevelInfo
@onready var hp_bar: ProgressBar = $TopBar/HBox/HPBar
@onready var hp_label: Label = $TopBar/HBox/HPLabel
@onready var gold_label: Label = $TopBar/HBox/GoldLabel

@onready var quest_popup: PanelContainer = $QuestPopup
@onready var quest_title: Label = $QuestPopup/VBox/QuestTitle
@onready var quest_desc: Label = $QuestPopup/VBox/QuestDesc
@onready var monster_info: Label = $QuestPopup/VBox/MonsterInfo
@onready var reward_info: Label = $QuestPopup/VBox/RewardInfo
@onready var fight_button: Button = $QuestPopup/VBox/ButtonBox/FightButton
@onready var close_button: Button = $QuestPopup/VBox/ButtonBox/CloseButton

var _current_quest_id: int = -1

func _ready() -> void:
	fight_button.pressed.connect(_on_fight_pressed)
	close_button.pressed.connect(_on_close_pressed)
	quest_popup.visible = false
	update_display()


func update_display() -> void:
	var state = WebBridge.player_state
	if state.is_empty():
		return
	level_info.text = "Lv.%d %s" % [state.get("level", 1), state.get("name", "林玄")]
	var max_hp = state.get("maxHp", 120)
	hp_bar.max_value = max_hp
	hp_bar.value = max_hp  # 探索模式 HP 满值
	hp_label.text = "HP: %d/%d" % [max_hp, max_hp]
	gold_label.text = "金钱: %d" % state.get("gold", 0)


func show_quest_popup(level_data: Dictionary) -> void:
	_current_quest_id = level_data.get("id", -1)
	quest_title.text = level_data.get("quest_title", "未知任务")
	quest_desc.text = level_data.get("description", "")
	monster_info.text = "敌人: %s (气血 %d / 攻击 %d)" % [
		level_data.get("monster_name", "?"),
		level_data.get("monster_hp", 0),
		level_data.get("monster_attack", 0),
	]
	reward_info.text = "奖励: 经验 %d，金钱 %d" % [
		level_data.get("reward_exp", 0),
		level_data.get("reward_gold", 0),
	]
	quest_popup.visible = true


func _on_fight_pressed() -> void:
	if _current_quest_id > 0:
		WebBridge.trigger_fight(_current_quest_id)
	quest_popup.visible = false


func _on_close_pressed() -> void:
	quest_popup.visible = false
	_current_quest_id = -1
