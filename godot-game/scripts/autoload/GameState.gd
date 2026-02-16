extends Node

signal keys_changed(value: int)
signal message_changed(text: String)
signal result_changed(win: bool, text: String)
signal inventory_changed(items: Array)
signal equipment_changed(equipment: Dictionary)
signal combat_bonus_changed(bonus: Dictionary)

var keys: int = 0
var game_over: bool = false
var inventory: Array = []
var equipment := {
	"weapon": null,
	"armor": null,
	"accessory": null,
	"boots": null
}

func _ready() -> void:
	randomize()

func reset_run() -> void:
	keys = 0
	game_over = false
	inventory = [
		{ "name": "青锋剑", "slot": "weapon", "atk": 8, "def": 0, "speed": 0 },
		{ "name": "布衣", "slot": "armor", "atk": 0, "def": 3, "speed": 0 },
		{ "name": "玉佩", "slot": "accessory", "atk": 2, "def": 1, "speed": 0 },
		{ "name": "轻身靴", "slot": "boots", "atk": 0, "def": 0, "speed": 24 }
	]
	equipment["weapon"] = inventory[0]
	equipment["armor"] = inventory[1]
	equipment["accessory"] = inventory[2]
	equipment["boots"] = inventory[3]
	keys_changed.emit(keys)
	inventory_changed.emit(inventory)
	equipment_changed.emit(equipment)
	combat_bonus_changed.emit(get_combat_bonus())
	message_changed.emit("武侠闯关：J挥剑，K技能，L交互，I背包，C角色")

func add_key(amount: int = 1) -> void:
	keys += amount
	keys_changed.emit(keys)

func consume_key(amount: int = 1) -> bool:
	if keys < amount:
		return false
	keys -= amount
	keys_changed.emit(keys)
	return true

func announce(text: String) -> void:
	message_changed.emit(text)

func set_result(win: bool, text: String) -> void:
	game_over = true
	result_changed.emit(win, text)

func get_combat_bonus() -> Dictionary:
	var atk_bonus: int = 0
	var def_bonus: int = 0
	var speed_bonus: float = 0.0
	for slot in equipment.keys():
		var item = equipment[slot]
		if item == null:
			continue
		atk_bonus += int(item.get("atk", 0))
		def_bonus += int(item.get("def", 0))
		speed_bonus += float(item.get("speed", 0.0))
	return {
		"atk": atk_bonus,
		"def": def_bonus,
		"speed": speed_bonus
	}

func add_random_loot() -> void:
	if randf() > 0.42:
		return
	var loot_pool := [
		{ "name": "精钢刀", "slot": "weapon", "atk": 10, "def": 0, "speed": 0 },
		{ "name": "护心甲", "slot": "armor", "atk": 0, "def": 5, "speed": -6 },
		{ "name": "扳指", "slot": "accessory", "atk": 4, "def": 1, "speed": 0 },
		{ "name": "云步履", "slot": "boots", "atk": 0, "def": 0, "speed": 32 }
	]
	var index: int = randi_range(0, loot_pool.size() - 1)
	var item = loot_pool[index]
	inventory.append(item)
	inventory_changed.emit(inventory)
	announce("掉落：%s（已入背包）" % item["name"])
	_try_auto_equip(item)

func _try_auto_equip(item: Dictionary) -> void:
	var slot: String = str(item.get("slot", ""))
	if slot == "":
		return
	var current = equipment.get(slot, null)
	if current == null:
		equipment[slot] = item
		equipment_changed.emit(equipment)
		combat_bonus_changed.emit(get_combat_bonus())
		announce("装备更新：%s" % item["name"])
		return
	var current_score: int = int(current.get("atk", 0)) + int(current.get("def", 0)) + int(current.get("speed", 0) / 8)
	var new_score: int = int(item.get("atk", 0)) + int(item.get("def", 0)) + int(item.get("speed", 0) / 8)
	if new_score > current_score:
		equipment[slot] = item
		equipment_changed.emit(equipment)
		combat_bonus_changed.emit(get_combat_bonus())
		announce("自动换装：%s" % item["name"])
